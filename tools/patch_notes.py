#!/usr/bin/env python3
# タイトル画面の「更新のお知らせ」に入れるパッチノートを、data/patch_notes/ に集める。
#   リポジトリの一番上の「パッチノート_<版>.txt」（なければ「パッチノート_<版>_プレイヤー向け.md」か「パッチノート_<版>.md」）を、
#   版ごとに data/patch_notes/<版>.txt にし、新しい順の並びを data/patch_notes/index.json に書く。
import glob, json, os, re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "data", "patch_notes")


def from_md(text):
    lines = []
    for line in text.split("\n"):
        if line.startswith("### "):
            line = "◆ " + line[4:]
        elif line.startswith("## "):
            line = "\n【" + line[3:].strip() + "】"
        elif line.startswith("# "):
            line = "■ " + line[2:]
        elif line.strip() == "---":
            line = "――――――――――――――――――――"
        line = line.replace("**", "").replace("`", "")
        line = re.sub(r"^(\s*)- ", r"\1・", line)
        lines.append(line)
    return re.sub(r"\n{3,}", "\n\n", "\n".join(lines)).strip() + "\n"


def main():
    found = {}
    for path in glob.glob(os.path.join(ROOT, "パッチノート_*")):
        name = os.path.basename(path)
        m = re.match(r"パッチノート_([A-Z]\d+\.\d+)(_プレイヤー向け)?\.(txt|md)$", name)
        if not m:
            continue
        version, player, ext = m.group(1), bool(m.group(2)), m.group(3)
        rank = 3 if ext == "txt" else (2 if player else 1)
        if found.get(version, (0, ""))[0] < rank:
            found[version] = (rank, path)
    os.makedirs(OUT, exist_ok=True)
    for old in glob.glob(os.path.join(OUT, "*.txt")):
        os.remove(old)
    order = sorted(found, key=lambda v: tuple(int(n) for n in v[1:].split(".")), reverse=True)
    for version in order:
        path = found[version][1]
        text = open(path, encoding="utf-8").read()
        if path.endswith(".md"):
            text = from_md(text)
        open(os.path.join(OUT, version + ".txt"), "w", encoding="utf-8").write(text)
    json.dump(order, open(os.path.join(OUT, "index.json"), "w", encoding="utf-8"), ensure_ascii=False)
    print("patch notes:", ", ".join(order))


main()
