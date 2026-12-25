#!/usr/bin/env bash
# Android 版（apk）を書き出して、署名する。
#   tools/build_android.sh <署名の鍵.p12> <鍵のパスワード>
# Android の開発道具（SDK）は使わない。署名は Maven Central の apksig（2.3.0）で行う（新しい方式 v2 の署名だけ）。
# 署名の鍵は、毎回同じものを使うこと（違う鍵だと、前の版の上に入れ直せない）。鍵はリポジトリに入れない。
set -euo pipefail
cd "$(dirname "$0")/.."
KEY="$1"; PASS="$2"
VERSION="$(grep -m1 '^config/version=' project.godot | cut -d'"' -f2)"
OUT=build/android
mkdir -p "$OUT" build/android_sign
grep -q '^name="Android"' export_presets.cfg || cat tools/export_presets.android.cfg >> export_presets.cfg
JAR=build/android_sign/apksig-2.3.0.jar
[ -s "$JAR" ] && unzip -tq "$JAR" >/dev/null 2>&1 || curl -sf -o "$JAR" https://repo1.maven.org/maven2/com/android/tools/build/apksig/2.3.0/apksig-2.3.0.jar
javac -cp "$JAR" -d build/android_sign tools/android_sign/Sign.java tools/android_sign/Verify.java
mv -f lang_packs.cfg /tmp/lang_packs.cfg.keep 2>/dev/null || true
# タイトル画面の「更新のお知らせ」に、いちばん新しいパッチノートを入れる
python3 tools/patch_notes.py
# 出す前に、台本の書き間違いが無いか確かめる（あると、その画面が灰色になって進めなくなる）
godot --headless --path . --import >/dev/null 2>&1 || true
if ! godot --headless --path . -s tools/check_scripts.gd; then
	echo "台本に書き間違いがあるので、書き出しをやめた" >&2
	exit 1
fi
godot --headless --path . --export-release "Android" "$OUT/unsigned.apk" || true
mv -f /tmp/lang_packs.cfg.keep lang_packs.cfg 2>/dev/null || true
JOPT="--add-exports java.base/sun.security.x509=ALL-UNNAMED --add-exports java.base/sun.security.pkcs=ALL-UNNAMED --add-exports java.base/sun.security.util=ALL-UNNAMED"
java $JOPT -cp "$JAR:build/android_sign" Sign "$KEY" "$PASS" mercenary "$OUT/unsigned.apk" "$OUT/mercenary-$VERSION.apk"
java $JOPT -cp "$JAR:build/android_sign" Verify "$OUT/mercenary-$VERSION.apk"
rm -f "$OUT/unsigned.apk"
ls -la "$OUT/mercenary-$VERSION.apk"
