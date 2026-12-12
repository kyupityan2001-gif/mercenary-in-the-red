class_name AdminConfig
extends RefCounted

# 管理者モードの新要素の数値（すべて仮）。調整はこのファイルだけで行う。

# (1) モード名
const MODE_NAME:= "遠征"

# (2) 名声: 遠征中に依頼をこなしたときに入る名声
const QUEST_FAME:= 15

# 依頼の種類ごとの名声（ここに無い種類は QUEST_FAME）。遠征に失敗しても、入った名声は残る。
const QUEST_FAME_BY_KIND:= { "courier": 10, "escort": 15, "bounty": 20, "hunt": 20, "capture": 25, "defend": 25, "rescue": 25, "duel": 30, "raid": 30 }

# 遠征をクリアしたとき、残った金のうち砦の金庫に入る割合（%）
const CLEAR_GOLD_TO_VAULT_PERCENT:= 100

# 遠征をクリアしたとき、砦の金庫に入る金（固定ぶん）
const CLEAR_GOLD_BONUS:= 300

# (3) 酒場と砦の施設。fame = 開放に必要な名声、cost = 建設に使う金（砦の金庫から）
const FACILITIES:= {
	# 酒場（遠征の選択肢を増やす。強さは上げない）
	"inn": { "group": "tavern", "name": "宿屋", "fame": 0, "cost": 200, "text": "遠征の始めに、泊まり客の傭兵が候補に 1人増える（仮・遠征への反映は未実装）" },
	"board": { "group": "tavern", "name": "掲示板", "fame": 50, "cost": 250, "text": "町の依頼の貼り紙が 1枚増える（仮・遠征への反映は未実装）" },
	"library": { "group": "tavern", "name": "書庫", "fame": 100, "cost": 300, "text": "遠征の始めに選べる出自が 1つ増える（仮・遠征への反映は未実装）" },
	"kitchen": { "group": "tavern", "name": "厨房", "fame": 150, "cost": 300, "text": "戦役の出撃前に、その 1戦だけ効く料理を選べる" },
	# 傭兵団の砦（戦役でだけ効く）
	"barracks": { "group": "fort", "name": "兵舎", "fame": 0, "cost": 300, "text": "戦役で、団の最大HP +10%" },
	"smithy": { "group": "fort", "name": "鍛冶場", "fame": 50, "cost": 300, "text": "戦役で、毎ターン始めにブロック +3" },
	"watchtower": { "group": "fort", "name": "見張り台", "fame": 100, "cost": 350, "text": "戦役で、戦いの始めに敵全員に弱体 2" },
	"walls": { "group": "fort", "name": "城壁・柵", "fame": 150, "cost": 400, "text": "戦役で、戦いの始めにブロック +10" },
	"training": { "group": "fort", "name": "訓練場", "fame": 200, "cost": 400, "text": "戦役で、戦いの始めに筋力 +1" },
	"memorial": { "group": "fort", "name": "慰霊碑", "fame": 250, "cost": 300, "text": "戦役で倒れた傭兵が死亡する確率 50% → 25%" },
}

# (4) 戦役
const CAMPAIGN_INTRO:= "知らん奴らが攻めてきた！！領主の兵たちが迎え撃ってるから、応戦しろ！！"

# 1つの団が出撃できる回数
const SORTIES_PER_BAND:= 2

# 戦役の 1回の戦いの最大ターン数（超えたら撤退あつかい）
const CAMPAIGN_MAX_TURNS:= 30

# 倒れた傭兵が死亡する確率（%）。死亡でなければ引退。
const FALLEN_DEATH_PERCENT:= 50

const FALLEN_DEATH_PERCENT_MEMORIAL:= 25

# デバフの引き継ぎ（次の戦いへ）: keep = 残る / half = 半分 / clear = 消える
const DEBUFF_CARRY:= { "poison": "half", "weak": "clear", "vulnerable": "keep", "bleed": "half", "burn": "clear" }

# 防衛戦（"defense": true の戦い）で負けたとき、砦の施設が 1つ壊れる確率（%）。壊れた施設は建て直すまで効かない。
const DEFENSE_BREAK_PERCENT:= 50

# 厨房の料理（戦役の出撃前に 1つ選ぶ。その 1戦だけ）
const FOODS:= [
	{ "id": "stew", "name": "猪肉の煮込み", "text": "団の最大HP +8%", "hp_percent": 8 },
	{ "id": "bread", "name": "黒パンと火酒", "text": "戦いの始めに筋力 +1", "strength": 1 },
	{ "id": "porridge", "name": "麦がゆ", "text": "戦いの始めにブロック +6", "block": 6 },
]

# 撤退の目安（団の残りHPの割合がこれを下回ったら撤退）。戦いの前に選ぶ。
const RETREAT_CHOICES:= [0, 30, 50]

# 戦いの一覧（仮）。enemies: name / hp / atk（毎ターンの攻撃）/ block（毎ターン得るブロック）
const CAMPAIGN_BATTLES:= [
	# carry: その敵だけ DEBUFF_CARRY を上書きする。defense: 負けると砦の施設が壊れることがある防衛戦。
	{ "id": "gate", "name": "北の門の防衛", "defense": true, "cond": "敵を全員倒す。団の残りHPが撤退の目安を下回ったら撤退する。",
		"enemies": [{ "name": "見知らぬ重装兵", "hp": 900, "atk": 14, "block": 6 }, { "name": "見知らぬ槍兵", "hp": 700, "atk": 18, "block": 0 }],
		"reward_fame": 60, "reward_gold": 300 },
	{ "id": "bridge", "name": "川の橋の奪還", "cond": "敵を全員倒す。敵は毎ターン少しずつ守りを固める。",
		"enemies": [{ "name": "見知らぬ弓兵", "hp": 600, "atk": 22, "block": 0 }, { "name": "見知らぬ盾兵", "hp": 1100, "atk": 10, "block": 12, "carry": { "poison": "clear" } }, { "name": "見知らぬ弓兵", "hp": 600, "atk": 22, "block": 0 }],
		"reward_fame": 80, "reward_gold": 400 },
	{ "id": "lord_line", "name": "領主の兵の後詰め", "defense": true, "cond": "先に領主の兵が戦う。領主の兵が全員倒れたら、傭兵団が引き継ぐ。",
		"lord_troops": [{ "name": "領主の兵", "hp": 60, "atk": 8, "block": 4 }, { "name": "領主の兵", "hp": 60, "atk": 8, "block": 4 }, { "name": "領主の騎士", "hp": 120, "atk": 14, "block": 8 }],
		"enemies": [{ "name": "見知らぬ将", "hp": 1500, "atk": 26, "block": 10 }],
		"reward_fame": 120, "reward_gold": 600 },
]

# (5) 難易度ボーナス（遠征をクリアした難易度 1ごと）
const DIFFICULTY_MAX:= 20

const CAMPAIGN_BONUS_PER_LEVEL:= 5.0

const BET_BONUS_PER_LEVEL:= 2.5

# (6) 酒場の斡旋（ガチャ）
const GACHA_COST:= 100

# レア度: weight = 出やすさ
const RARITIES:= [
	{ "id": "guest", "name": "ただの客", "weight": 60 },
	{ "id": "skilled", "name": "腕利き", "weight": 28 },
	{ "id": "known", "name": "名の知れた", "weight": 10 },
	{ "id": "legend", "name": "伝説", "weight": 2 },
]

# 中身（戦役でだけ使える使い切り）。kind: unit（助っ人）/ gear（装備: 団の最大HP%）/ device（設備: 開始時に敵全員へダメージ）
#   unit の特技（任意）: fizzle（何も起きない・ハズレ）/ kill（戦いの始めに敵 1人を即死）/
#   confuse（戦いの始めから N ターン、敵が味方どうしで殴り合う）/ blast（毎ターン敵全員に N）
# 伝説は「ごくまれ」。本物の魔法使いは伝説の中でも出にくい（weight）。
const GACHA_ITEMS:= [
	{ "id": "drunk", "rarity": "guest", "kind": "unit", "name": "酔いどれの剣士", "hp": 30, "atk": 6 },
	{ "id": "fake_mage", "rarity": "guest", "kind": "unit", "name": "自称魔法使い", "hp": 15, "atk": 2, "fizzle": true, "text": "呪文を唱えるが、何も起きない" },
	{ "id": "old_shield", "rarity": "guest", "kind": "gear", "name": "古い大盾", "hp_percent": 5 },
	{ "id": "stones", "rarity": "guest", "kind": "device", "name": "投石の山", "damage": 40 },
	{ "id": "veteran", "rarity": "skilled", "kind": "unit", "name": "古参の斧兵", "hp": 60, "atk": 12 },
	{ "id": "fine_mail", "rarity": "skilled", "kind": "gear", "name": "上等な鎖帷子", "hp_percent": 12 },
	{ "id": "ballista", "rarity": "known", "kind": "device", "name": "据え置きの大弩", "damage": 200 },
	{ "id": "captain", "rarity": "known", "kind": "unit", "name": "名の知れた隊長", "hp": 120, "atk": 20 },
	{ "id": "dragon_slayer", "rarity": "legend", "kind": "unit", "name": "竜殺しの伝説", "hp": 250, "atk": 40, "weight": 3 },
	{ "id": "assassin", "rarity": "legend", "kind": "unit", "name": "影の刺客", "hp": 40, "atk": 10, "kill": 1, "weight": 3, "text": "戦いの始めに、敵 1人（残りHPがいちばん多い敵）を問答無用で即死させる" },
	{ "id": "witch", "rarity": "legend", "kind": "unit", "name": "惑わしの魔女", "hp": 50, "atk": 8, "confuse": 3, "weight": 3, "text": "はじめの 3ターン、敵どうしを同士討ちさせる" },
	{ "id": "true_mage", "rarity": "legend", "kind": "unit", "name": "本物の魔法使い", "hp": 60, "atk": 0, "blast": 60, "weight": 1, "text": "毎ターン、敵全員に 60 の炎" },
]

# (7) 賭け試合
const BET_FEE:= 150

# 互角の相手に 1勝したときの稼ぎ
const BET_WIN_BASE:= 50

const BET_MAX_WINS:= 12

const BET_MAX_LOSSES:= 3

# 対戦中だけ、両者の HP を何倍にするか
const BET_HP_MULT:= 3.0

const BET_MAX_TURNS:= 40

const BET_CHOICES:= 3

# 相手の強さ。mult = 相手の強さ（HPと攻撃）、pay = 稼ぎの倍率
const BET_STRENGTHS:= [
	{ "id": "weak", "name": "よわい", "mult": 0.7, "pay": 0.6 },
	{ "id": "soft", "name": "ややよわい", "mult": 0.85, "pay": 0.8 },
	{ "id": "even", "name": "ふつう", "mult": 1.0, "pay": 1.0 },
	{ "id": "tough", "name": "つよい", "mult": 1.2, "pay": 1.4 },
	{ "id": "fierce", "name": "とてもつよい", "mult": 1.45, "pay": 1.8 },
]

# この勝ち数をかけた試合（3・6・9・12勝目）は、ふつう以上の相手だけ
const BET_GATE_WINS:= [2, 5, 8, 11]

# 勝つたびに選ぶ強化（その賭け試合の中だけ）。tier: small / medium / change
const BET_UPGRADES:= [
	{ "id": "hp_s", "tier": "small", "name": "体力 +10%", "hp_percent": 10 },
	{ "id": "str_s", "tier": "small", "name": "開始時の筋力 +1", "strength": 1 },
	{ "id": "block_s", "tier": "small", "name": "開始時のブロック +6", "block": 6 },
	{ "id": "hp_m", "tier": "medium", "name": "体力 +25%", "hp_percent": 25 },
	{ "id": "str_m", "tier": "medium", "name": "開始時の筋力 +2", "strength": 2 },
	{ "id": "block_m", "tier": "medium", "name": "開始時のブロック +15", "block": 15 },
	{ "id": "swap", "tier": "change", "name": "変化: 1人の札 1枚を、強い攻撃の札に替える", "swap_card": "res://cards/heavy_slash.tres" },
	{ "id": "order", "tier": "change", "name": "変化: 行動の順番を逆にする", "reverse_order": true },
]

# 賭け試合のレリック（始める前に 3つまで選ぶ。12戦の間は固定）
const BET_RELIC_LIMIT:= 3

const BET_RELICS:= [
	{ "id": "banner", "name": "古い軍旗", "text": "開始時の筋力 +1", "strength": 1 },
	{ "id": "pavise", "name": "大きな置き盾", "text": "開始時のブロック +10", "block": 10 },
	{ "id": "salve", "name": "傷薬の壺", "text": "毎ターン、いちばん弱った味方の HP +3", "regen": 3 },
	{ "id": "venom", "name": "毒の小瓶", "text": "開始時に敵全員に毒 3", "start_poison": 3 },
	{ "id": "horn", "name": "角笛", "text": "開始時に敵全員に弱体 1", "start_weak": 1 },
]

# 賭け試合のランキングの仮想の 1位（難易度20相当のかなり強い団）
const BET_TOP_GHOST:= { "name": "鉄血の百人隊（難易度20）", "earn": 1500 }

# ランキング上位の団は、終盤の三択に「格上」として高い倍率で出てくる（仮想の団）。
const BET_RANKED_FROM_WINS:= 8

const BET_RANKED_CHANCE:= 35

const BET_RANKED_GHOSTS:= [
	{ "name": "鉄血の百人隊", "difficulty": 20, "mult": 1.7, "pay": 3.0 },
	{ "name": "北壁の槍衾", "difficulty": 17, "mult": 1.55, "pay": 2.4 },
]

# 上位の称号（仮の名前）: 順位がこの数以内ならこの称号
const BET_TITLES:= [[1, "王者"], [10, "十傑"]]

# (8) ゴーストのAI
const AI_STRENGTH_BUFF_CAP:= 5

# ドローの札の代わりに使う「味方全体への筋力バフ」の量
const AI_DRAW_BUFF:= 1

# 候補になる札が 1枚もない傭兵の、基本の攻撃
const AI_BASIC_ATTACK:= 5

# 登録者が選ぶ方針。own = 自分側（HP・ブロック）の重み、foe = 相手を削る重み
const AI_POLICIES:= {
	"balanced": { "name": "バランス", "own": 1.0, "foe": 1.0 },
	"aggressive": { "name": "攻撃的", "own": 0.7, "foe": 1.3 },
	"cautious": { "name": "慎重", "own": 1.3, "foe": 0.8 },
}
