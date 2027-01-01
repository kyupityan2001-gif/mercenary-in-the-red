class_name Transfer
extends RefCounted
# 記録の引き継ぎコード（スマホのブラウザ ⇔ PC）。サーバーは使わない。
# - 移すもの: 団の記録（records.dat）、途中の遠征（savegame.dat と、戦闘の途中ならその乱数と手の記録）、
#   管理者モードなら賭け試合の記録（admin_bet.dat）。設定（settings.cfg）は移さない。
# - 管理者モードのときは、管理者モード用のファイルを読み書きする（パスは Admin が切り替えている）。
# - コードの形（T1.5 から形式2）: 「MITR2:」（管理者モードは「MITR2A:」）＋ Base64（IV 16バイト ＋ 暗号文）＋「.」＋ 署名（16進32桁）。
#   中身は圧縮してから AES-256-CBC で暗号にし、頭から暗号文までに HMAC-SHA256 の署名を付ける。
#   コードを書き換えると署名が合わなくなり、取り込めない（数値をいじったコードは通らない）。
#   ただし鍵はゲームの中にあるので、ゲームを分解して鍵を取り出す人までは止められない（サーバーが無いため）。
# - 形式1（MITR1、CRC32 だけで誰でも作り直せた）は取り込まない。
# - 取り込む前に、今の記録を「記録の控え」に1つ残す。取り込んだらタイトル画面から読み込み直す。

const MARK:= "MITR"
const FORMAT:= 2
# 鍵の元（そのまま文字で置かないよう、2つの列の排他的論理和で持つ）
const _K1:= [15, 41, 65, 181, 156, 166, 162, 116, 158, 185, 235, 147, 132, 238, 128, 11, 83, 92, 69, 12, 58, 47, 224, 90, 144, 234, 117, 76, 18, 195, 237, 202]
const _K2:= [143, 122, 228, 196, 253, 37, 28, 10, 235, 210, 239, 125, 134, 93, 191, 236, 211, 15, 25, 225, 182, 82, 28, 179, 208, 1, 182, 56, 201, 69, 240, 107]
const IV_SIZE:= 16
const SIGN_SIZE:= 16
const ADMIN_TAG:= "A"
const FILE_NAME:= "mercenary_records.txt"
const MAX_SIZE:= 64 * 1024 * 1024
const SUB_COLOR:= Color(0.75, 0.8, 0.9)
const WARN_COLOR:= Color(1.0, 0.5, 0.45)
const OK_COLOR:= Color(0.55, 0.9, 0.55)

# ブラウザの JavaScript から呼び返してもらうための関数（消えないように持っておく）
static var _js_callbacks: Array = []


# ---------------------------------------------------------------- コードを作る・読む

static func game_version() -> String:
	return String(ProjectSettings.get_setting("application/config/version", ""))


# T2.0 から：ベータ版（B）で決めた遊び方（新しい画面・改修の上限）をそのまま使い、ベータ版の記録も受け取る
static func is_v2() -> bool:
	var v:= game_version()
	return v.begins_with("T") and v.substr(1).to_float() >= 2.0


# 今の記録（ファイルに書いてあるもの）をまとめる。開発者モードで一時的に開けたものは入れない。
static func gather() -> Dictionary:
	var payload:= {
		"format": FORMAT,
		"game": game_version(),
		"made": int(Time.get_unix_time_from_system()),
		"admin": Admin.on,
		"records": Vault.read(_home("records", Records.path)),
	}
	var state = Vault.read(_home("save", SaveGame.path))
	if state is Dictionary:
		payload["save"] = state
		for key in ["seed", "moves"]:
			var file_path: String = _home("seed", BattleSeed.path) if key == "seed" else _home("moves", BattleSeed.moves_path)
			if FileAccess.file_exists(file_path):
				payload[key] = FileAccess.get_file_as_bytes(file_path)
	if Admin.new_ui() and FileAccess.file_exists(BetData.PATH):
		var file:= FileAccess.open(BetData.PATH, FileAccess.READ)
		if file != null:
			payload["bet"] = file.get_var()
	return payload


static func make_code() -> String:
	return encode(gather())


static func encode(payload: Dictionary) -> String:
	var raw:= var_to_bytes(payload)
	var packed:= raw.compress(FileAccess.COMPRESSION_DEFLATE)
	var head:= "%s%d%s:" % [MARK, FORMAT, ADMIN_TAG if payload.get("admin", false) else ""]
	var iv:= Crypto.new().generate_random_bytes(IV_SIZE)
	var sealed:= iv + _cipher(packed, iv, true)
	var body:= head + Marshalls.raw_to_base64(sealed)
	return "%s.%s" % [body, _sign(body)]


# 鍵（暗号用と署名用を、元の鍵から別々に作る）
static func _key(purpose: String) -> PackedByteArray:
	var base:= PackedByteArray()
	for i in _K1.size():
		base.append(int(_K1[i]) ^ int(_K2[i]))
	var ctx:= HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(base)
	ctx.update(purpose.to_utf8_buffer())
	return ctx.finish()


static func _sign(body: String) -> String:
	var digest:= Crypto.new().hmac_digest(HashingContext.HASH_SHA256, _key("sign"), body.to_utf8_buffer())
	return digest.slice(0, SIGN_SIZE).hex_encode()


# AES-256-CBC（PKCS#7 で詰め物をする）。戻せなかったら空を返す。
static func _cipher(data: PackedByteArray, iv: PackedByteArray, forward: bool) -> PackedByteArray:
	var input:= data
	if forward:
		var pad:= 16 - input.size() % 16
		for i in pad:
			input.append(pad)
	elif input.is_empty() or input.size() % 16 != 0:
		return PackedByteArray()
	var aes:= AESContext.new()
	if aes.start(AESContext.MODE_CBC_ENCRYPT if forward else AESContext.MODE_CBC_DECRYPT, _key("seal"), iv) != OK:
		return PackedByteArray()
	var out:= aes.update(input)
	aes.finish()
	if forward:
		return out
	var pad_size:= int(out[out.size() - 1]) if not out.is_empty() else 0
	if pad_size < 1 or pad_size > 16 or pad_size > out.size():
		return PackedByteArray()
	for i in pad_size:
		if int(out[out.size() - 1 - i]) != pad_size:
			return PackedByteArray()
	return out.slice(0, out.size() - pad_size)


# 定数時間で比べる（署名の比べ方から当て推量されないように）
static func _same(a: String, b: String) -> bool:
	if a.length() != b.length():
		return false
	var diff:= 0
	for i in a.length():
		diff |= a.unicode_at(i) ^ b.unicode_at(i)
	return diff == 0


# 読めたら { "ok": true, "payload": {...} }、読めなければ { "ok": false, "error": 文 }。
static func decode(text: String) -> Dictionary:
	var code:= ""
	for c in text:
		if c not in [" ", "\n", "\r", "\t", "　"]:
			code += c
	if code.is_empty():
		return _fail("transfer.error.empty")
	if not code.begins_with(MARK):
		return _fail("transfer.error.broken")
	var colon:= code.find(":")
	var dot:= code.rfind(".")
	if colon < 0 or dot < colon:
		return _fail("transfer.error.broken")
	var head:= code.substr(MARK.length(), colon - MARK.length())
	var admin_code:= head.ends_with(ADMIN_TAG)
	var number:= head.trim_suffix(ADMIN_TAG)
	if not number.is_valid_int():
		return _fail("transfer.error.broken")
	if int(number) > FORMAT:
		return _fail("transfer.error.newer")
	if int(number) < FORMAT:
		return _fail("transfer.error.old_format")
	var body:= code.substr(0, dot)
	var check:= code.substr(dot + 1).to_lower()
	if check.length() != SIGN_SIZE * 2 or not _same(check, _sign(body)):
		return _fail("transfer.error.tampered")
	if admin_code and not Admin.on:
		return _fail("transfer.error.admin")
	var sealed:= Marshalls.base64_to_raw(code.substr(colon + 1, dot - colon - 1))
	if sealed.size() <= IV_SIZE:
		return _fail("transfer.error.broken")
	var packed:= _cipher(sealed.slice(IV_SIZE), sealed.slice(0, IV_SIZE), false)
	if packed.is_empty():
		return _fail("transfer.error.broken")
	var raw:= packed.decompress_dynamic(MAX_SIZE, FileAccess.COMPRESSION_DEFLATE)
	if raw.is_empty():
		return _fail("transfer.error.broken")
	var payload = bytes_to_var(raw)
	if not payload is Dictionary:
		return _fail("transfer.error.broken")
	payload = _upgrade(payload)
	# テスト版（T）→ベータ版（B）へは移せるが、ベータ版のデータをテスト版には戻せない
	if String(payload.get("game", "")).begins_with("B") and game_version().begins_with("T") and not is_v2():
		return _fail("transfer.error.beta_to_test")
	if bool(payload.get("admin", false)) and not Admin.on:
		return _fail("transfer.error.admin")
	var records = payload.get("records", null)
	if records is Dictionary and int(records.get("version", 0)) > Records.VERSION:
		return _fail("transfer.error.newer")
	var state = payload.get("save", null)
	if state is Dictionary and int(state.get("version", 0)) > SaveGame.VERSION:
		return _fail("transfer.error.newer")
	if records != null and not Records.valid(records):
		return _fail("transfer.error.broken")
	return { "ok": true, "payload": payload }


# 古い形式のコードを今の形に直す（形式を変えたら、ここに直し方を足す）。
# 記録やセーブの中身が古い版のときは、取り込んだあと、ふだんの読み込みと同じ方法で直る。
static func _upgrade(payload: Dictionary) -> Dictionary:
	return payload


static func _fail(key: String) -> Dictionary:
	return { "ok": false, "error": L.t(key) }


# ---------------------------------------------------------------- 要約と取り込み

static func summary(records, state, made: int = 0) -> String:
	var parts: PackedStringArray = []
	if records is Dictionary:
		parts.append(L.t("transfer.sum.records", { "medals": Array(records.get("medals", [])).size(), "fame": _comma(int(records.get("fame", 0))), "runs": int(records.get("runs", 0)) }))
	else:
		parts.append(L.t("transfer.sum.no_records"))
	parts.append(L.t("transfer.sum.run") if state is Dictionary else L.t("transfer.sum.no_run"))
	if made > 0:
		var when:= Time.get_datetime_dict_from_unix_time(made + _zone_seconds())
		parts.append(L.t("transfer.sum.made", { "date": "%04d/%02d/%02d %02d:%02d" % [when["year"], when["month"], when["day"], when["hour"], when["minute"]] }))
	return "\n".join(parts)


static func _zone_seconds() -> int:
	return int(Time.get_time_zone_from_system().get("bias", 0)) * 60


static func _comma(n: int) -> String:
	var text:= str(absi(n))
	var out:= ""
	while text.length() > 3:
		out = "," + text.right(3) + out
		text = text.left(text.length() - 3)
	return ("-" if n < 0 else "") + text + out


# 今の記録が、取り込む記録より進んでいるか（名声か遠征回数が多い）
static func ahead(now, incoming) -> bool:
	if not now is Dictionary:
		return false
	if not incoming is Dictionary:
		return true
	return int(now.get("fame", 0)) > int(incoming.get("fame", 0)) or int(now.get("runs", 0)) > int(incoming.get("runs", 0))


static func current_summary() -> String:
	return summary(Vault.read(_home("records", Records.path)), Vault.read(_home("save", SaveGame.path)))


# 今の記録を控えに残してから、コードの中身に置き換える。
static func apply(payload: Dictionary) -> void:
	Daily.leave()
	Records.keep_backup()
	Vault.keep_named(_home("save", SaveGame.path), "before_import")
	var records = payload.get("records", null)
	if records is Dictionary:
		Vault.write(_home("records", Records.path), records, 3)
	if payload.get("save", null) is Dictionary:
		Vault.write(_home("save", SaveGame.path), payload["save"], 1)
		for key in ["seed", "moves"]:
			var file_path: String = _home("seed", BattleSeed.path) if key == "seed" else _home("moves", BattleSeed.moves_path)
			if payload.get(key, null) is PackedByteArray:
				var file:= FileAccess.open(file_path, FileAccess.WRITE)
				if file != null:
					file.store_buffer(payload[key])
			elif FileAccess.file_exists(file_path):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(file_path))
	else:
		SaveGame.erase()
	if Admin.new_ui() and payload.get("bet", null) is Dictionary:
		var file:= FileAccess.open(BetData.PATH, FileAccess.WRITE)
		if file != null:
			file.store_var(payload["bet"])
			file.close()
		BetData.data = {}
	Records.dev_dirty = false
	Records.load_records()
	SaveGame.recovery_note = ""


# ---------------------------------------------------------------- クリップボードとファイル

# ブラウザ版のコピーと貼り付けは、HTML の側で行う。
# itch.io の埋め込みページ（iframe）では、Godot のクリップボードと navigator.clipboard が許されないことが多い。
# - コピー: 隠した textarea を選んで document.execCommand('copy')（iframe でも、押した直後なら効く）。navigator.clipboard も試す。
#   それでもだめなら、コードを選んだ状態の HTML の欄を出して、長押しでコピーしてもらう。
# - 貼り付け: まず navigator.clipboard.readText() を試す。だめなら HTML の欄を出す（スマホの長押しの「貼り付け」が効く）。
#   引き継ぎコードが貼られた時点で、すぐ読み込む（「読む」ボタンを押さなくてよい）。
const JS_HELPER:= """
(function() {
	if (window.mitrReady) { return; }
	window.mitrReady = true;
	function canvasFocus() { var c = document.querySelector('canvas'); if (c) { c.focus(); } }
	function overlay() {
		var wrap = document.createElement('div');
		wrap.style.cssText = 'position:fixed;left:0;top:0;right:0;bottom:0;z-index:2147483647;background:rgba(0,0,0,0.85);display:flex;align-items:flex-start;justify-content:center;padding-top:4vh;';
		var box = document.createElement('div');
		box.style.cssText = 'background:#292b36;color:#fff;border:2px solid #ffcc66;border-radius:10px;padding:16px;width:min(92vw,720px);font-family:sans-serif;box-sizing:border-box;';
		wrap.appendChild(box);
		return [wrap, box];
	}
	function text(el, t, size, color) {
		var p = document.createElement('div');
		p.textContent = t;
		p.style.cssText = 'font-size:' + size + 'px;line-height:1.5;margin:0 0 10px 0;color:' + color + ';';
		el.appendChild(p);
		return p;
	}
	function button(el, t, onClick) {
		var b = document.createElement('button');
		b.textContent = t;
		b.style.cssText = 'font-size:18px;padding:12px 22px;margin:6px;border-radius:8px;border:1px solid #ffcc66;background:#1d1e26;color:#ffe08a;';
		b.addEventListener('click', onClick);
		el.appendChild(b);
		return b;
	}
	window.mitrCopy = function(code) {
		var ok = false;
		try {
			var ta = document.createElement('textarea');
			ta.value = code;
			ta.setAttribute('readonly', '');
			ta.style.cssText = 'position:fixed;left:0;top:0;width:1px;height:1px;opacity:0;font-size:16px;';
			document.body.appendChild(ta);
			ta.focus();
			ta.select();
			ta.setSelectionRange(0, code.length);
			ok = document.execCommand('copy');
			document.body.removeChild(ta);
		} catch (e) { ok = false; }
		try {
			if (navigator.clipboard && navigator.clipboard.writeText) {
				navigator.clipboard.writeText(code).then(function() {}, function() {});
			}
		} catch (e) {}
		canvasFocus();
		return ok;
	};
	// コードを選んだ状態で見せる。HTML のボタンを押した処理の中でコピーするので、ゲームのボタンより確実
	function fill(t, vars) { return t.replace('{n}', String(vars.n)).replace('{head}', vars.head || ''); }
	window.mitrShowCode = function(code, title, hint, copyLabel, closeLabel, copiedLabel, shareLabel, shareFailed) {
		var parts = overlay(); var wrap = parts[0]; var box = parts[1];
		wrap.style.paddingTop = '8px';
		wrap.style.overflowY = 'auto';
		text(box, title, 20, '#ffffff');
		text(box, fill(hint, { n: code.length.toLocaleString() }), 15, '#c0c8e0');
		var ta = document.createElement('textarea');
		ta.value = code;
		ta.setAttribute('readonly', '');
		ta.style.cssText = 'width:100%;height:18vh;min-height:60px;font-size:16px;box-sizing:border-box;background:#fff;color:#000;';
		box.appendChild(ta);
		var row = document.createElement('div'); row.style.cssText = 'text-align:center;margin-top:6px;';
		box.appendChild(row);
		var note = text(box, '', 15, '#8ce68c');
		button(row, copyLabel, function() {
			var ok = false;
			ta.removeAttribute('readonly');
			ta.focus(); ta.select(); ta.setSelectionRange(0, code.length);
			try { ok = document.execCommand('copy'); } catch (e) {}
			ta.setAttribute('readonly', '');
			try {
				if (navigator.clipboard && navigator.clipboard.writeText) {
					navigator.clipboard.writeText(code).then(function() { note.style.color = '#8ce68c'; note.textContent = fill(copiedLabel, { n: code.length.toLocaleString() }); }, function() {});
				}
			} catch (e) {}
			note.style.color = ok ? '#8ce68c' : '#ff9a8a';
			note.textContent = ok ? fill(copiedLabel, { n: code.length.toLocaleString() }) : shareFailed;
		});
		if (navigator.share) {
			button(row, shareLabel, function() {
				try {
					navigator.share({ text: code }).then(function() {}, function(e) {
						if (e && e.name === 'AbortError') { return; }
						note.style.color = '#ff9a8a'; note.textContent = shareFailed;
					});
				} catch (e) { note.style.color = '#ff9a8a'; note.textContent = shareFailed; }
			});
		}
		button(row, closeLabel, function() { if (wrap.parentNode) { wrap.parentNode.removeChild(wrap); } canvasFocus(); });
		shield(wrap);
		root().appendChild(wrap);
	};
	// 全画面のときは、全画面の要素の中に出さないと見えない（canvas が全画面なら、全画面をやめる）
	function root() {
		var fs = document.fullscreenElement || document.webkitFullscreenElement;
		if (fs && fs.tagName === 'CANVAS') {
			try { (document.exitFullscreen || document.webkitExitFullscreen).call(document); } catch (e) {}
			return document.body;
		}
		return fs || document.body;
	}
	// ゲームの側にタッチやキーが届かないようにする
	function shield(el) {
		['touchstart', 'touchend', 'touchmove', 'mousedown', 'mouseup', 'pointerdown', 'pointerup', 'keydown', 'keyup', 'wheel'].forEach(function(n) {
			el.addEventListener(n, function(e) { e.stopPropagation(); }, false);
		});
	}
	window.mitrPaste = function(cb, title, hint, placeholder, okLabel, cancelLabel, pasteLabel, promptLabel, promptText, notCode, emptyText) {
		var done = false;
		var parts = overlay(); var wrap = parts[0]; var box = parts[1];
		wrap.style.paddingTop = '8px';
		wrap.style.overflowY = 'auto';
		shield(wrap);
		function finish(t) {
			if (done) { return; }
			done = true;
			if (wrap.parentNode) { wrap.parentNode.removeChild(wrap); }
			canvasFocus();
			cb(t);
		}
		function looksLikeCode(t) { return t && /MITR[0-9]/.test(t) && t.replace(/\\s/g, '').length > 40; }
		function wrong(t) {
			var flat = (t || '').replace(/\\s+/g, ' ');
			note.textContent = flat.length ? fill(notCode, { n: flat.length.toLocaleString(), head: flat.substring(0, 24) }) : emptyText;
		}
		function check() { if (looksLikeCode(ta.value)) { finish(ta.value); } else if (ta.value.length) { wrong(ta.value); } }
		text(box, title, 20, '#ffffff');
		text(box, hint, 15, '#c0c8e0');
		var ta = document.createElement('textarea');
		ta.placeholder = placeholder;
		ta.setAttribute('autocomplete', 'off');
		ta.setAttribute('autocorrect', 'off');
		ta.setAttribute('autocapitalize', 'off');
		ta.setAttribute('spellcheck', 'false');
		ta.style.cssText = 'width:100%;height:22vh;min-height:70px;font-size:16px;box-sizing:border-box;background:#fff;color:#000;-webkit-user-select:text;user-select:text;';
		ta.addEventListener('input', check);
		ta.addEventListener('change', check);
		ta.addEventListener('keyup', check);
		ta.addEventListener('paste', function(e) {
			var t = '';
			try { t = (e.clipboardData || window.clipboardData).getData('text'); } catch (err) {}
			if (looksLikeCode(t)) { e.preventDefault(); finish(t); return; }
			if (t) { wrong(t); }
			setTimeout(check, 0);
			setTimeout(check, 300);
		});
		box.appendChild(ta);
		var row = document.createElement('div'); row.style.cssText = 'text-align:center;margin-top:6px;';
		box.appendChild(row);
		var note = text(box, '', 15, '#ff9a8a');
		// HTML のボタンを押したときなら、クリップボードを読ませてくれるブラウザがある
		button(row, pasteLabel, function() {
			try {
				if (navigator.clipboard && navigator.clipboard.readText) {
					navigator.clipboard.readText().then(function(t) {
						if (looksLikeCode(t)) { finish(t); } else { wrong(t); ta.focus(); }
					}, function() { ta.focus(); note.textContent = hint; });
					return;
				}
			} catch (e) {}
			ta.focus();
			note.textContent = hint;
		});
		// ブラウザの入力窓（いちばん確実に長押しで貼れる）
		button(row, promptLabel, function() {
			var t = null;
			try { t = window.prompt(promptText, ''); } catch (e) { t = null; }
			if (t === null) { return; }
			if (looksLikeCode(t)) { finish(t); } else { wrong(t); }
		});
		button(row, okLabel, function() { if (looksLikeCode(ta.value)) { finish(ta.value); } else { wrong(ta.value); } });
		button(row, cancelLabel, function() { finish(''); });
		root().appendChild(wrap);
		try {
			if (navigator.clipboard && navigator.clipboard.readText) {
				navigator.clipboard.readText().then(function(t) { if (looksLikeCode(t)) { finish(t); } }, function() {});
			}
		} catch (e) {}
		// Godot が後から canvas に戻さないよう、少し遅らせても欄を選ぶ
		ta.focus();
		setTimeout(function() { if (!done) { ta.focus(); } }, 200);
	};
})();
"""


static func _js_window():
	if not OS.has_feature("web"):
		return null
	JavaScriptBridge.eval(JS_HELPER, true)
	return JavaScriptBridge.get_interface("window")


# クリップボードに入れる（ボタンを押した処理の中から直接呼ぶこと）。入れられたら true。
# ブラウザ版で入れられなかったときは、コードを選んだ状態の欄を出す（長押しでコピーしてもらう）。
static func copy_text(text: String, show_box:= true) -> bool:
	DisplayServer.clipboard_set(text)
	var window = _js_window()
	if window == null:
		return true
	var ok = window.mitrCopy(text)
	# スマホのブラウザでは「コピーできた」と返っても中身が入っていないことがあるので、
	# コードを見せる窓も出して、窓のボタン（押した処理の中で確実にコピーできる）や「共有」でも渡せるようにする
	if show_box or ok != true:
		window.mitrShowCode(text, L.t("transfer.web.show_title"), L.t("transfer.web.show_hint" if ok != true else "transfer.web.copied_auto"), L.t("transfer.web.copy_again"), L.t("backups.close"), L.t("storage.copied_code"), L.t("transfer.web.share"), L.t("transfer.web.share_failed"))
	return ok == true


# クリップボードの文字を受け取る。ブラウザ版で読めなければ、貼り付け用の欄を出す（貼った時点で受け取る）。
static func paste_text(on_text: Callable) -> void:
	var window = _js_window()
	if window == null:
		on_text.call(DisplayServer.clipboard_get())
		return
	var callback:= JavaScriptBridge.create_callback(func(args: Array):
		on_text.call(String(args[0]) if not args.is_empty() and args[0] != null else ""))
	_js_callbacks.append(callback)
	window.mitrPaste(callback, L.t("transfer.web.paste_title"), L.t("transfer.web.paste_hint"), L.t("transfer.import.placeholder"), L.t("transfer.web.read"), L.t("transfer.cancel"), L.t("transfer.web.paste_btn"), L.t("transfer.web.prompt_btn"), L.t("transfer.web.prompt_text"), L.t("transfer.web.not_code"), L.t("transfer.web.empty"))


static func save_file(host: Node, text: String, on_done: Callable) -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(text.to_utf8_buffer(), FILE_NAME, "text/plain")
		on_done.call(true)
		return
	var dialog:= _dialog(host, FileDialog.FILE_MODE_SAVE_FILE)
	dialog.current_file = FILE_NAME
	dialog.file_selected.connect(func(chosen: String):
		var file:= FileAccess.open(chosen, FileAccess.WRITE)
		var ok:= file != null
		if ok:
			file.store_string(text)
			file.close()
		on_done.call(ok)
		dialog.queue_free())
	dialog.popup_centered_ratio(0.7)


static func open_file(host: Node, on_text: Callable) -> void:
	if OS.has_feature("web"):
		var callback:= JavaScriptBridge.create_callback(func(args: Array):
			on_text.call(String(args[0]) if not args.is_empty() else ""))
		_js_callbacks.append(callback)
		var window = JavaScriptBridge.get_interface("window")
		window.__mitrPicked = callback
		JavaScriptBridge.eval("""
			(function() {
				var input = document.createElement('input');
				input.type = 'file';
				input.accept = '.txt,text/plain';
				input.onchange = function() {
					var f = input.files && input.files[0];
					if (!f) { return; }
					var reader = new FileReader();
					reader.onload = function() { window.__mitrPicked(String(reader.result)); };
					reader.readAsText(f);
				};
				input.click();
			})();
		""", true)
		return
	var dialog:= _dialog(host, FileDialog.FILE_MODE_OPEN_FILE)
	dialog.file_selected.connect(func(chosen: String):
		on_text.call(FileAccess.get_file_as_string(chosen))
		dialog.queue_free())
	dialog.popup_centered_ratio(0.7)


static func _dialog(host: Node, mode: int) -> FileDialog:
	var dialog:= FileDialog.new()
	dialog.access = FileDialog.ACCESS_FILESYSTEM
	dialog.file_mode = mode
	dialog.filters = PackedStringArray(["*.txt"])
	dialog.use_native_dialog = true
	dialog.canceled.connect(dialog.queue_free)
	host.add_child(dialog)
	return dialog


# ---------------------------------------------------------------- 画面

static func _overlay(host: Control, overlay_name: String) -> VBoxContainer:
	Sfx.play("open")
	var overlay:= ColorRect.new()
	overlay.name = overlay_name
	overlay.color = Color(0, 0, 0, 0.88)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 70
	host.add_child(overlay)
	var center:= CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel:= PanelContainer.new()
	var style:= StyleBoxFlat.new()
	style.bg_color = Color(0.18, 0.141, 0.11)
	style.border_color = Color(0.6, 0.6, 0.7)
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(22)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box:= VBoxContainer.new()
	box.name = "Box"
	box.add_theme_constant_override("separation", 10)
	box.custom_minimum_size.x = 760
	panel.add_child(box)
	return box


static func _note(text: String, size: int = 16, color: Color = SUB_COLOR) -> Label:
	var label:= UI.make_label(text, size)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.add_theme_color_override("font_color", color)
	return label


static func _code_box(editable: bool) -> TextEdit:
	var edit:= TextEdit.new()
	edit.name = "Code"
	edit.custom_minimum_size = Vector2(760, 150)
	edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	edit.editable = editable
	edit.add_theme_font_size_override("font_size", 14)
	edit.set_meta(UI.SMALL_OK, true)
	return edit


static func _row(box: Control) -> HBoxContainer:
	var row:= HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	box.add_child(row)
	return row


# 「記録を持ち出す」
static func open_export(host: Control, hover_sound: AudioStreamPlayer) -> ColorRect:
	var box:= _overlay(host, "TransferExport")
	var overlay: ColorRect = box.get_parent().get_parent().get_parent()
	var code:= make_code()
	box.add_child(UI.make_label(L.t("transfer.export.title"), 28))
	box.add_child(_note(L.t("transfer.export.about")))
	box.add_child(_note(current_summary(), 16, Color(1, 1, 1)))
	box.add_child(_note(L.t("transfer.export.length", { "n": _comma(code.length()) }), 16))
	var status:= _note("", 16, OK_COLOR)
	status.name = "Status"
	box.add_child(status)
	var row:= _row(box)
	var copy:= UI.make_button(L.t("transfer.copy"), hover_sound)
	copy.name = "Copy"
	copy.pressed.connect(func():
		var ok:= copy_text(code)
		Settings.transfer_copied_runs = int(Records.data.get("runs", 0))
		Settings.save()
		status.text = L.t("storage.copied_code", { "n": _comma(code.length()) }) if ok else L.t("transfer.web.copy_manual"))
	row.add_child(copy)
	var save:= UI.make_button(L.t("transfer.save_file"), hover_sound)
	save.name = "SaveFile"
	save.pressed.connect(func():
		save_file(host, code, func(ok: bool):
			if is_instance_valid(status):
				status.text = L.t("transfer.saved") if ok else L.t("transfer.save_failed")))
	row.add_child(save)
	var close:= UI.make_button(L.t("backups.close"), hover_sound)
	close.pressed.connect(overlay.queue_free)
	row.add_child(close)
	return overlay


# 「記録を取り込む」。貼る欄は出さない（スマホでは長いコードを貼りにくいため）。
# 「貼り付ける」でクリップボードから読む。pasted を渡すと、その文字をすぐ読む。
static func open_import(host: Control, hover_sound: AudioStreamPlayer, pasted: String = "") -> ColorRect:
	var box:= _overlay(host, "TransferImport")
	var overlay: ColorRect = box.get_parent().get_parent().get_parent()
	var state:= { "payload": {}, "armed": false }
	box.add_child(UI.make_label(L.t("transfer.import.title"), 28))
	box.add_child(_note(L.t("transfer.import.about")))
	var top_row:= _row(box)
	var paste:= UI.make_button(L.t("transfer.paste"), hover_sound)
	paste.name = "Paste"
	top_row.add_child(paste)
	var pick:= UI.make_button(L.t("transfer.pick_file"), hover_sound)
	pick.name = "PickFile"
	top_row.add_child(pick)

	var message:= _note(L.t("transfer.import.press_paste"), 16, SUB_COLOR)
	message.name = "Message"
	box.add_child(message)
	var compare:= HBoxContainer.new()
	compare.name = "Compare"
	compare.add_theme_constant_override("separation", 24)
	compare.hide()
	box.add_child(compare)
	var incoming:= VBoxContainer.new()
	incoming.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	compare.add_child(incoming)
	var current:= VBoxContainer.new()
	current.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	compare.add_child(current)

	var row:= _row(box)
	var replace:= UI.make_button(L.t("transfer.replace"), hover_sound)
	replace.name = "Replace"
	replace.disabled = true
	row.add_child(replace)
	var cancel:= UI.make_button(L.t("transfer.cancel"), hover_sound)
	cancel.pressed.connect(overlay.queue_free)
	row.add_child(cancel)

	var read_code:= func(text: String):
		if not is_instance_valid(overlay):
			return
		state["armed"] = false
		state["payload"] = {}
		replace.text = L.t("transfer.replace")
		replace.remove_theme_color_override("font_color")
		replace.disabled = true
		compare.hide()
		message.add_theme_color_override("font_color", SUB_COLOR)
		message.text = L.t("transfer.import.press_paste")
		if text.strip_edges().is_empty():
			return
		var result:= decode(text)
		if not result["ok"]:
			message.add_theme_color_override("font_color", WARN_COLOR)
			message.text = result["error"]
			return
		var payload: Dictionary = result["payload"]
		state["payload"] = payload
		for child in incoming.get_children() + current.get_children():
			child.queue_free()
		incoming.add_child(_note(L.t("transfer.import.incoming"), 16, Color(1, 0.85, 0.4)))
		incoming.add_child(_note(summary(payload.get("records"), payload.get("save"), int(payload.get("made", 0))), 16, Color(1, 1, 1)))
		current.add_child(_note(L.t("transfer.import.current"), 16, Color(1, 0.85, 0.4)))
		current.add_child(_note(current_summary(), 16, Color(1, 1, 1)))
		compare.show()
		message.text = L.t("transfer.import.replace_note")
		# 今の記録のほうが進んでいたら（名声や遠征回数が多ければ）、その旨を警告する
		if ahead(Vault.read(_home("records", Records.path)), payload.get("records")):
			message.add_theme_color_override("font_color", WARN_COLOR)
			message.text = L.t("transfer.import.current_ahead") + "\n" + L.t("transfer.import.replace_note")
		replace.disabled = false
	paste.pressed.connect(func():
		# ブラウザ版では HTML の貼り付け欄が上に出る。出たかどうか分かるよう、ここにも書いておく
		if OS.has_feature("web"):
			message.add_theme_color_override("font_color", SUB_COLOR)
			message.text = L.t("transfer.web.box_opened")
		paste_text(read_code))
	pick.pressed.connect(func(): open_file(host, read_code))
	replace.pressed.connect(func():
		if (state["payload"] as Dictionary).is_empty():
			return
		if not state["armed"]:
			state["armed"] = true
			replace.text = L.t("transfer.replace_confirm")
			replace.add_theme_color_override("font_color", WARN_COLOR)
			return
		apply(state["payload"])
		Sfx.play("choice")
		var tree:= host.get_tree()
		overlay.queue_free()
		SceneSwap.go(tree, UI.TITLE_SCENE))
	if pasted != "":
		read_code.call(pasted)
	return overlay


# 「貼り付けて戻す」: クリップボードから読んで、確かめる画面を出す
static func paste_and_import(host: Control, hover_sound: AudioStreamPlayer) -> void:
	paste_text(func(text: String):
		if is_instance_valid(host) and text.strip_edges() != "":
			open_import(host, hover_sound, text))


# タイトル画面の「データ移行」
static func open_hub(host: Control, hover_sound: AudioStreamPlayer) -> ColorRect:
	var box:= _overlay(host, "TransferHub")
	var overlay: ColorRect = box.get_parent().get_parent().get_parent()
	box.add_child(UI.make_label(L.t("transfer.hub.title"), 28))
	box.add_child(_note(L.t("transfer.hub.about")))
	box.add_child(_note(current_summary(), 16, Color(1, 1, 1)))
	var status:= _note("", 16, OK_COLOR)
	status.name = "Status"
	var row:= _row(box)
	var copy:= UI.make_button(L.t("transfer.copy_code"), hover_sound)
	copy.name = "CopyCode"
	copy.add_theme_color_override("font_color", Color(1.0, 0.88, 0.5))
	copy.pressed.connect(func():
		# ブラウザ版のクリップボードは、押した瞬間の処理の中でしか書けないので、ここで直接コピーする
		var code:= make_code()
		var ok:= copy_text(code)
		Settings.transfer_copied_runs = int(Records.data.get("runs", 0))
		Settings.save()
		status.text = L.t("storage.copied_code", { "n": _comma(code.length()) }) if ok else L.t("transfer.web.copy_manual"))
	row.add_child(copy)
	var paste:= UI.make_button(L.t("transfer.paste_restore"), hover_sound)
	paste.name = "PasteRestore"
	paste.add_theme_color_override("font_color", Color(1.0, 0.88, 0.5))
	paste.pressed.connect(func(): paste_and_import(host, hover_sound))
	row.add_child(paste)
	box.add_child(status)
	var file_row:= _row(box)
	var save:= UI.make_button(L.t("transfer.save_file"), hover_sound)
	save.name = "SaveFile"
	save.pressed.connect(func():
		save_file(host, make_code(), func(ok: bool):
			if is_instance_valid(status):
				status.text = L.t("transfer.saved") if ok else L.t("transfer.save_failed")))
	file_row.add_child(save)
	var pick:= UI.make_button(L.t("transfer.pick_file"), hover_sound)
	pick.name = "PickFile"
	pick.pressed.connect(func():
		open_file(host, func(text: String):
			if is_instance_valid(host) and text.strip_edges() != "":
				open_import(host, hover_sound, text)))
	file_row.add_child(pick)
	var close:= UI.make_button(L.t("backups.close"), hover_sound)
	close.pressed.connect(overlay.queue_free)
	file_row.add_child(close)
	return overlay


# デイリーの途中でも、引き継ぎコードにはふつうの遠征の記録を入れる
static func _home(key: String, now: String) -> String:
	return String((Admin.ADMIN_PATHS if Admin.on else Admin.NORMAL_PATHS)[key]) if Daily.using else now
