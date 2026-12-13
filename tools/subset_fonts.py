#!/usr/bin/env python3
"""ゲームで使う字だけを残して、フォントを小さくする。

元のフォントは tools/font_sources/ に置いてある（書き出しには入らない）。
ここから fonts/ のフォントを作り直す。文章（lang/）やスクリプトの字を足したら、もう一度走らせる。

    python3 tools/subset_fonts.py

- 本文（Noto Sans JP）: 使っている字 ＋ JIS 第1・第2水準（名前の入力に備える）。太さ 500 に固定する。
- 題字（しっぽり明朝・Zen Antique・解星 特ミン）: 使っている字だけ（無い字は本文の字で出る）。
- 韓国語（Noto Sans KR）: 使っているハングル ＋ KS X 1001 のハングル 2350字（名前の入力に備える）。
- 中国語（Noto Sans SC）: 字はそのまま、太さ 500 に固定する。
"""
import glob
import os
import sys

from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "tools", "font_sources")
BODY_WEIGHT = 500


def used_chars(skip_zh: bool = False) -> set:
    chars = set()
    patterns = ["lang/**/*.csv", "data/**/*.json", "scripts/**/*.gd", "**/*.tscn", "**/*.tres", "project.godot"]
    for pattern in patterns:
        for path in glob.glob(os.path.join(ROOT, pattern), recursive=True):
            if "/.godot/" in path or "/tools/" in path or "/build/" in path:
                continue
            if skip_zh and "/lang/zh/" in path:
                continue
            with open(path, encoding="utf-8", errors="ignore") as f:
                chars.update(f.read())
    return chars


def ranges(*pairs) -> set:
    out = set()
    for start, end in pairs:
        out.update(chr(c) for c in range(start, end + 1))
    return out


def encodable(codec: str, candidates) -> set:
    out = set()
    for ch in candidates:
        try:
            ch.encode(codec)
            out.add(ch)
        except UnicodeEncodeError:
            pass
    return out


BASIC = ranges((0x20, 0x7E), (0xA0, 0x17F), (0x2000, 0x206F), (0x2100, 0x21FF), (0x2460, 0x24FF),
               (0x2500, 0x25FF), (0x3000, 0x30FF), (0xFF00, 0xFFEF))


def build(src_dir: str, out_path: str, chars: set, weight: int = 0) -> None:
    src = glob.glob(os.path.join(SRC, src_dir, "*.ttf"))[0]
    font = TTFont(src)
    if weight and "fvar" in font:
        font = instancer.instantiateVariableFont(font, {"wght": weight})
    options = subset.Options()
    options.layout_features = ["*"]
    options.name_IDs = ["*"]
    options.name_languages = ["*"]
    options.notdef_outline = True
    options.glyph_names = False
    options.hinting = False
    sub = subset.Subsetter(options)
    cmap = font.getBestCmap()
    keep = [c for c in chars if ord(c) in cmap]
    sub.populate(unicodes=[ord(c) for c in keep])
    sub.subset(font)
    font.save(out_path)
    before = os.path.getsize(src)
    after = os.path.getsize(out_path)
    print(f"{os.path.relpath(out_path, ROOT)}: {before / 1e6:.2f}MB -> {after / 1e6:.2f}MB ({len(keep)} chars)")


def main() -> int:
    used = used_chars()
    cjk = ranges((0x4E00, 0x9FFF), (0x3400, 0x4DBF), (0xF900, 0xFAFF))
    jis = encodable("shift_jis", cjk | ranges((0x3000, 0x30FF), (0xFF00, 0xFFEF)))
    # KS X 1001 のハングル 2350字（EUC-KR の B0A1〜C8FE）。euc_kr で文字を符号化できるかでは
    # 全部の字が通ってしまうので、表の側から読み出す。
    hangul = set()
    for lead in range(0xB0, 0xC9):
        for trail in range(0xA1, 0xFF):
            try:
                hangul.add(bytes([lead, trail]).decode("euc_kr"))
            except UnicodeDecodeError:
                pass
    hangul |= ranges((0x3131, 0x318E))
    fonts = os.path.join(ROOT, "fonts")
    # 中国語の文章の字は中国語の字（Noto Sans SC）がすべて持っているので、本文の字には入れない。
    build("notosansjp", os.path.join(fonts, "notosansjp", "NotoSansJP-wght.ttf"), used_chars(True) | BASIC | jis, BODY_WEIGHT)
    for name, file in [("shipporimincho", "ShipporiMincho-Bold.ttf"), ("zenantique", "ZenAntique-Regular.ttf"),
                       ("kaiseitokumin", "KaiseiTokumin-Bold.ttf")]:
        build(name, os.path.join(fonts, name, file), used | ranges((0x20, 0x7E), (0x3000, 0x30FF), (0xFF00, 0xFF5E)))
    # 韓国語の字は、本文（日本語）と中国語の字に無いハングルだけを受け持つ（漢字や記号はそちらで出る）。
    hangul_all = ranges((0xAC00, 0xD7A3), (0x1100, 0x11FF), (0x3130, 0x318F))
    build("notosanskr", os.path.join(fonts, "notosanskr", "NotoSansKR-Hangul.ttf"), (used & hangul_all) | hangul)
    sc_src = TTFont(glob.glob(os.path.join(SRC, "notosanssc", "*.ttf"))[0])
    sc_chars = {chr(c) for c in sc_src.getBestCmap()}
    build("notosanssc", os.path.join(fonts, "notosanssc", "NotoSansSC-Subset.ttf"), sc_chars, BODY_WEIGHT)
    # 言葉を選ぶボタン（한국어・简体中文）の字だけを持つ小さな字。韓国語・中国語の字は
    # ブラウザ版では後から読み込むので、それまではこれで言葉の名前を出す。
    names = os.path.join(fonts, "langnames")
    os.makedirs(names, exist_ok=True)
    build("notosanskr", os.path.join(names, "NotoSansKR-Names.ttf"), set("한국어"))
    build("notosanssc", os.path.join(names, "NotoSansSC-Names.ttf"), set("简体中文"), BODY_WEIGHT)
    return 0


if __name__ == "__main__":
    sys.exit(main())
