#!/usr/bin/env python3
# 演出の漏れを調べる（1/1「漏れがないかきちんと調べて」）。書き出し（build_web.sh）のたびに走る。
# - 名のある傭兵の札（nb_）・必殺技（tech_）：専用の演出（Effects.TRICKS）か、部品の組み合わせ（MoreFx.CARDS）があるか
# - 状態：MoreFx.STATUS か、もとからある物（STATUS_HAVE）か
# - 道具袋の品：MoreFx.POUCH / 敵の行動：MoreFx.ACTS か、ふつうの行動（下の PLAIN）か / 出自：MoreFx.EVENTS などに場面があるか
import glob, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
# 攻撃・守り・状態を付けるだけの行動と、付け足しの細かい指定（それぞれ攻撃・守り・状態の演出が出る）
PLAIN = set("""label damage damage_all hits block allies_block neighbor_block player_statuses all_statuses allies_statuses self_statuses windup target_back target_front
target_tough front_n back_n sweep daze dodge thorns reach strength weak frail vulnerable poison aim focus brace steady bleed burn call_count pierce charm dull bind
knock hide berserk resolve taunt spring shroud rally all sly magic once_if times""".split())
# 戦闘の中に特別な仕組みが無い出自（始まり方や団の中身が違うだけ）
QUIET = {"survivors", "old_pair", "hand_picked", "lottery", "debtors"}
ORIGIN_KEYS = {"militia": "militia_shoulder", "archers": "archers_volley", "lone_wolf": "lone_wolf_howl", "thieves": "pilfer", "miners": "miners_fence", "named_band": "named_enter",
               "greenskin": "swarm", "deserters": "deserters_drill", "dead_band": "raise_dead", "heretics": "lullaby", "egg_bearers": "egg_hatch", "cursed_blade": "blade_drink"}


def read(name):
    return open(os.path.join(ROOT, name), encoding="utf-8").read()


def table(text, name):
    at = text.index("const %s:= {" % name)
    return set(re.findall(r'"(\w+)":', text[at:text.index("\n}", at)]))


def main():
    more, fx = read("scripts/more_fx.gd"), read("scripts/effects.gd")
    cards, tricks, missing = table(more, "CARDS"), table(fx, "TRICKS"), []
    for path in sorted(glob.glob(os.path.join(ROOT, "cards", "*.tres"))):
        key = os.path.basename(path)[:-5]
        if not key.startswith(("nb_", "tech_")):
            continue
        if key.startswith("tech_"):
            key = re.sub(r"_\d+$", "", key[5:])
        if key not in cards and "c_" + key not in tricks:
            missing.append("札 " + key)
    status = read("scripts/status.gd")
    at = status.index("const INFO")
    have = set(re.findall(r'"(\w+)"', re.search(r"const STATUS_HAVE:= \[(.*?)\]", more).group(1)))
    for key in re.findall(r'^\t"(\w+)": \{', status[at:status.index("\n}", at)], re.M):
        if key not in table(more, "STATUS") | have:
            missing.append("状態 " + key)
    for key in re.findall(r'^\t"(pc_\w+)": \{', read("scripts/pouch.gd"), re.M):
        if key not in table(more, "POUCH"):
            missing.append("道具袋 " + key)
    acts = table(more, "ACTS")
    for body in re.findall(r'"pattern": \[(.*?)\n\t+\]', read("scripts/enemy_types.gd"), re.S):
        for key in re.findall(r'"(\w+)":', body):
            if key not in acts | PLAIN and "敵の行動 " + key not in missing:
                missing.append("敵の行動 " + key)
    origins = read("scripts/origins.gd")
    at = origins.index("const ORIGINS")
    for key in re.findall(r'^\t"(\w+)": \{', origins[at:origins.index("\n}", at)], re.M):
        if key not in QUIET and ORIGIN_KEYS.get(key, "") not in table(more, "EVENTS") | table(more, "OUTSIDE"):
            missing.append("出自 " + key)
    for one in missing:
        print("演出が無い:", one)
    print("演出の漏れ: %s" % ("OK" if not missing else "%d個" % len(missing)))
    return 1 if missing else 0


if __name__ == "__main__":
    sys.exit(main())
