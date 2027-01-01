#!/usr/bin/env bash
# ブラウザ版を書き出して zip にする。
#   tools/build_web.sh [版の名前（例: T1.8）]
# 1) 韓国語・中国語の追加の塊を作る（lang_ko.pck・lang_zh.pck と、その印 lang_packs.cfg）
# 2) 本体を書き出す（追加の塊に入れた物は、本体から外す）
# 3) zip にまとめる
set -euo pipefail
cd "$(dirname "$0")/.."
VERSION="${1:-B1.6}"
OUT=build/web
mkdir -p "$OUT"
# 書き出し設定は git に入れていないので、無ければ控えから作る
[ -f export_presets.cfg ] || cp tools/export_presets.web.cfg export_presets.cfg
FILTER='exclude_filter="tools/*, lang/ko/*, lang/zh/*, fonts/notosanskr/*, fonts/notosanssc/*"'
if ! grep -qF "$FILTER" export_presets.cfg; then
	sed -i "0,/^exclude_filter=.*/s##${FILTER//\//\\/}#" export_presets.cfg
fi
# 書き出した日時を、タイトル画面の版の横に出す（日本時間）
# タイトル画面の「更新のお知らせ」に、いちばん新しいパッチノートを入れる
python3 tools/patch_notes.py
# 作者が使わないと決めた言葉が、画面の文に残っていないか確かめる
python3 tools/check_words.py
# 専用の演出が無い札・状態・道具・敵の行動・出自が無いか確かめる
python3 tools/check_fx.py
# 出す前に、台本の書き間違いが無いか確かめる（あると、その画面が灰色になって進めなくなる）
godot --headless --path . --import >/dev/null 2>&1 || true
if ! godot --headless --path . -s tools/check_scripts.gd; then
	echo "台本に書き間違いがあるので、書き出しをやめた" >&2
	exit 1
fi
TZ=Asia/Tokyo date +%m%d-%H%M > build_stamp.txt
godot --headless --path . --import >/dev/null 2>&1 || true
godot --headless --path . -s tools/build_lang_packs.gd -- "$OUT"
godot --headless --path . --export-release "Web" "$OUT/index.html"
rm -f "build/mercenary-web-$VERSION.zip"
(cd "$OUT" && zip -q -9 "../mercenary-web-$VERSION.zip" index.html index.js index.wasm index.pck index.png \
	index.icon.png index.apple-touch-icon.png index.audio.worklet.js index.audio.position.worklet.js lang_ko.pck lang_zh.pck)
ls -la "$OUT"/index.pck "$OUT"/lang_*.pck "build/mercenary-web-$VERSION.zip"
