#!/usr/bin/env python3
"""作者が決めた「使わない言葉」が、画面の文に残っていないか調べる（決めたこと.md の「言葉」）。
あれば行を出して 1 で終わる。build_web.sh から毎回呼ばれる。"""
import csv
import glob
import os
import re
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
RULES = [
    (r"[0-9０-９一二三四五六七八九]割", "割は使わない。% で書く"),
    (r"ならず者", "短剣 と書く"),
    (r"前金", "前金の仕組みは無くした"),
    (r"名声の蓄え", "名声の蓄えは無くした"),
    (r"焼き[0-9０-９]", "炎上 と書く"),
]


def main() -> int:
    bad = []
    for path in sorted(glob.glob(os.path.join(ROOT, "lang", "*.csv"))):
        with open(path, encoding="utf-8", newline="") as f:
            for row in csv.reader(f):
                if len(row) < 2:
                    continue
                for pattern, why in RULES:
                    if re.search(pattern, row[1]):
                        bad.append("%s %s: %s → %s" % (os.path.basename(path), row[0], row[1][:60], why))
    print("\n".join(bad) if bad else "言葉の決まり: OK")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
