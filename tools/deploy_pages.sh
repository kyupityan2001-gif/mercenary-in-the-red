#!/usr/bin/env bash
# 書き出したブラウザ版（build/web）を、GitHub Pages 用の gh-pages ブランチに置く。
#   tools/build_web.sh T1.5 && tools/deploy_pages.sh
# gh-pages は毎回1つのコミットだけにして置き換える（リポジトリが大きくならないように）。
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT="$(pwd)"
STAMP="$(cat build_stamp.txt 2>/dev/null || echo '')"
VERSION="$(grep -m1 '^config/version=' project.godot | cut -d'"' -f2)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
cd "$WORK"
git init -q -b gh-pages
for f in index.html index.js index.wasm index.pck index.png index.icon.png index.apple-touch-icon.png \
		index.audio.worklet.js index.audio.position.worklet.js lang_ko.pck lang_zh.pck; do
	cp "$ROOT/build/web/$f" .
done
touch .nojekyll
git add -A
git -c user.name="Claude" -c user.email="noreply@anthropic.com" commit -q -m "ブラウザ版 $VERSION（$STAMP）"
git remote add origin "$(git -C "$ROOT" remote get-url origin)"
for i in 1 2 3 4; do
	git push -q --force origin gh-pages && break
	sleep $((2 ** i))
done
echo "gh-pages に置いた: $VERSION（$STAMP）"
