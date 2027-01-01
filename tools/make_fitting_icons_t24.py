# T2.4 で足した仕込み 10個のアイコンを描く（96×96、ほかの仕込みと同じ平たい絵・黒い縁）
#   python3 tools/make_fitting_icons_t24.py  → images/icons/<id>.png
from PIL import Image, ImageDraw
import math
S = 4
W = 96 * S
OUT = "images/icons/%s.png"
INK = (30, 30, 30, 255)
LW = 4 * S

def canvas():
    im = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    return im, ImageDraw.Draw(im)

def save(im, name):
    im.resize((96, 96), Image.LANCZOS).save(OUT % name)

def P(*pts):
    return [(x * S, y * S) for x, y in pts]

def poly(d, pts, fill):
    d.polygon(P(*pts), fill=fill, outline=INK, width=LW)

def ell(d, box, fill, width=LW):
    x0, y0, x1, y1 = box
    d.ellipse((x0 * S, y0 * S, x1 * S, y1 * S), fill=fill, outline=INK, width=width)

def rrect(d, box, r, fill):
    x0, y0, x1, y1 = box
    d.rounded_rectangle((x0 * S, y0 * S, x1 * S, y1 * S), r * S, fill=fill, outline=INK, width=LW)

def line(d, pts, w=4, color=INK):
    d.line(P(*pts), fill=color, width=w * S, joint="curve")

# 錆びた釘
im, d = canvas()
poly(d, [(26, 66), (62, 22), (74, 32), (38, 76)], (176, 104, 62, 255))
poly(d, [(54, 10), (86, 34), (78, 44), (46, 20)], (150, 86, 52, 255))
poly(d, [(26, 66), (38, 76), (16, 90)], (140, 80, 48, 255))
for x, y in [(44, 54), (56, 40), (36, 66)]:
    ell(d, (x - 3, y - 3, x + 3, y + 3), (122, 58, 30, 255), width=2 * S)
save(im, "rusty_nail")

# 包み布
im, d = canvas()
rrect(d, (16, 34, 72, 66), 6, (234, 222, 196, 255))
ell(d, (60, 30, 84, 70), (222, 208, 178, 255))
ell(d, (66, 42, 78, 58), (196, 180, 150, 255), width=3 * S)
line(d, [(30, 34), (30, 66)], 3, (190, 70, 60, 255))
line(d, [(44, 34), (44, 66)], 3, (190, 70, 60, 255))
save(im, "wrap_cloth")

# 砂の袋
im, d = canvas()
poly(d, [(20, 84), (76, 84), (82, 60), (66, 34), (30, 34), (14, 60)], (204, 172, 120, 255))
poly(d, [(36, 34), (60, 34), (64, 22), (32, 22)], (190, 156, 104, 255))
line(d, [(30, 34), (66, 34)], 4, (120, 80, 50, 255))
for x, y in [(36, 62), (50, 70), (60, 56), (44, 52)]:
    ell(d, (x - 2, y - 2, x + 2, y + 2), (150, 120, 80, 255), width=1 * S)
save(im, "sand_bag")

# 割れた鏡
im, d = canvas()
rrect(d, (42, 66, 54, 90), 3, (140, 96, 60, 255))
ell(d, (20, 8, 76, 70), (200, 160, 80, 255))
ell(d, (27, 15, 69, 63), (170, 214, 236, 255), width=3 * S)
line(d, [(48, 18), (44, 36), (54, 42), (46, 60)], 2)
line(d, [(44, 36), (32, 40)], 2)
line(d, [(54, 42), (64, 34)], 2)
save(im, "broken_mirror")

# 革の鞘
im, d = canvas()
poly(d, [(18, 70), (56, 28), (72, 42), (32, 86)], (150, 96, 54, 255))
poly(d, [(18, 70), (32, 86), (12, 92)], (196, 196, 206, 255))
line(d, [(30, 64), (42, 76)], 3, (90, 56, 30, 255))
line(d, [(44, 48), (56, 60)], 3, (90, 56, 30, 255))
poly(d, [(52, 20), (82, 46), (76, 52), (46, 26)], (210, 180, 70, 255))
poly(d, [(66, 22), (82, 6), (92, 16), (76, 32)], (110, 76, 46, 255))
save(im, "leather_sheath")

# 狐の尾
im, d = canvas()
pts = []
for i in range(0, 21):
    t = i / 20
    pts.append((18 + 60 * t, 82 - 66 * t + 18 * math.sin(t * math.pi)))
top = [(x - 18 * math.sin(i / 20 * math.pi + 0.25), y - 12 * math.sin(i / 20 * math.pi + 0.25)) for i, (x, y) in enumerate(pts)]
bot = [(x + 12 * math.sin(i / 20 * math.pi + 0.25), y + 14 * math.sin(i / 20 * math.pi + 0.25)) for i, (x, y) in enumerate(pts)]
poly(d, top + bot[::-1], (226, 120, 44, 255))
tip = [(62, 16), (82, 8), (88, 24), (74, 34)]
poly(d, tip, (244, 240, 230, 255))
save(im, "fox_tail")

# 罠師の油
im, d = canvas()
rrect(d, (38, 12, 58, 26), 3, (130, 90, 60, 255))
poly(d, [(40, 26), (56, 26), (56, 38), (74, 58), (74, 84), (22, 84), (22, 58), (40, 38)], (220, 214, 190, 255))
poly(d, [(25, 62), (71, 62), (71, 81), (25, 81)], (128, 140, 52, 255))
poly(d, [(78, 40), (84, 52), (78, 56), (72, 52)], (128, 140, 52, 255))
save(im, "trapper_oil")

# 戦士の帯
im, d = canvas()
rrect(d, (8, 38, 88, 60), 4, (178, 52, 44, 255))
line(d, [(14, 44), (82, 44)], 2, (130, 36, 30, 255))
rrect(d, (34, 30, 62, 68), 4, (226, 186, 72, 255))
rrect(d, (41, 38, 55, 60), 2, (178, 52, 44, 255))
line(d, [(48, 36), (48, 49)], 4, (120, 96, 40, 255))
save(im, "warrior_belt")

# 薬師の包み
im, d = canvas()
poly(d, [(14, 52), (48, 30), (82, 52), (76, 82), (20, 82)], (120, 168, 92, 255))
poly(d, [(34, 40), (48, 18), (62, 40), (48, 48)], (106, 150, 80, 255))
line(d, [(30, 46), (66, 46)], 4, (150, 100, 60, 255))
poly(d, [(48, 54), (60, 62), (48, 76), (36, 62)], (230, 80, 70, 255))
line(d, [(48, 58), (48, 72)], 2, (255, 255, 255, 255))
line(d, [(41, 65), (55, 65)], 2, (255, 255, 255, 255))
save(im, "herb_pack")

# 盗人の指
im, d = canvas()
ell(d, (50, 50, 84, 84), (234, 192, 64, 255))
ell(d, (58, 58, 76, 76), (214, 166, 46, 255), width=2 * S)
poly(d, [(12, 40), (44, 30), (60, 34), (66, 46), (56, 52), (44, 46), (20, 56)], (90, 84, 96, 255))
poly(d, [(56, 34), (70, 40), (70, 52), (60, 50)], (210, 170, 140, 255))
save(im, "thief_finger")
print("made 10 icons")

# 革の札入れ（1/1 に足した仕込み）
im, d = canvas()
poly(d, [(30, 10), (60, 6), (66, 44), (34, 48)], (236, 226, 200, 255))
poly(d, [(50, 12), (78, 20), (68, 56), (42, 46)], (214, 200, 168, 255))
rrect(d, (14, 38, 82, 86), 8, (150, 96, 54, 255))
poly(d, [(14, 44), (82, 44), (68, 64), (28, 64)], (118, 72, 40, 255))
ell(d, (41, 56, 55, 70), (226, 186, 72, 255), width=3 * S)
save(im, "card_case")
