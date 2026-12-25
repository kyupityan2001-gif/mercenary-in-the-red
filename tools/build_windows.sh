#!/usr/bin/env bash
# Windows 版（exe 1つ）を書き出して zip にする。
#   tools/build_windows.sh [版の名前（例: B1.6）]
# 韓国語・中国語も本体に入れる（PC 版は追加の塊を使わない）。
# 書き出しのテンプレート（windows_release_x86_64.exe）が ~/.local/share/godot/export_templates/<版>/ に要る。
set -euo pipefail
cd "$(dirname "$0")/.."
VERSION="${1:-B1.6}"
OUT=build/windows
mkdir -p "$OUT"
[ -f export_presets.cfg ] || cp tools/export_presets.web.cfg export_presets.cfg
# Windows の書き出し設定が無ければ、控えから足す
grep -q '^name="Windows"' export_presets.cfg || { echo; cat tools/export_presets.windows.cfg; } >> export_presets.cfg
TZ=Asia/Tokyo date +%m%d-%H%M > build_stamp.txt
godot --headless --path . --import >/dev/null 2>&1 || true
# 書き出しのときに、ブラウザ版の追加の塊の印は要らない
mv -f lang_packs.cfg /tmp/lang_packs.cfg.keep 2>/dev/null || true
EXE="mercenary-$VERSION.exe"
rm -f "$OUT/$EXE"
# 出す前に、台本の書き間違いが無いか確かめる（あると、その画面が灰色になって進めなくなる）
godot --headless --path . --import >/dev/null 2>&1 || true
if ! godot --headless --path . -s tools/check_scripts.gd; then
	echo "台本に書き間違いがあるので、書き出しをやめた" >&2
	exit 1
fi
godot --headless --path . --export-release "Windows" "$OUT/$EXE" || true
mv -f /tmp/lang_packs.cfg.keep lang_packs.cfg 2>/dev/null || true
[ -f "$OUT/$EXE" ] || { echo "書き出しに失敗した"; exit 1; }
rm -f "build/mercenary-windows-$VERSION.zip"
(cd "$OUT" && zip -q -9 "../mercenary-windows-$VERSION.zip" "$EXE")
ls -la "$OUT/$EXE" "build/mercenary-windows-$VERSION.zip"
