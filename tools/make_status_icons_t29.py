# T2.9 で足した状態のアイコン「殻」「散り身」（96×96、ほかの状態と同じ平たい絵・黒い縁）
#   python3 tools/make_status_icons_t29.py
from PIL import Image, ImageDraw
import math
S = 4
INK = (30, 30, 30, 255)

def canvas():
    im = Image.new("RGBA", (96 * S, 96 * S), (0, 0, 0, 0))
    return im, ImageDraw.Draw(im)

def P(pts):
    return [(x * S, y * S) for x, y in pts]

def poly(d, pts, fill, w=4):
    d.polygon(P(pts), fill=fill)
    d.line(P(pts + [pts[0], pts[1]]), fill=INK, width=w * S, joint="curve")

def save(im, name):
    im.resize((96, 96), Image.LANCZOS).save("images/icons/%s.png" % name)

# 殻：こうらの丸屋根（六角の板の並び）
im, d = canvas()
dome = [(10, 70)] + [(48 + 38 * math.cos(math.pi + math.pi * k / 24), 68 + 52 * math.sin(math.pi + math.pi * k / 24)) for k in range(25)] + [(86, 70), (80, 80), (16, 80)]
poly(d, dome, (224, 158, 70, 255), 5)
poly(d, [(36, 34), (60, 34), (70, 50), (60, 66), (36, 66), (26, 50)], (250, 200, 110, 255), 4)
for a, b in [((36, 34), (28, 24)), ((60, 34), (68, 24)), ((26, 50), (11, 52)), ((70, 50), (85, 52)), ((36, 66), (30, 79)), ((60, 66), (66, 79))]:
    d.line(P([a, b]), fill=INK, width=4 * S)
save(im, "shell")

# 散り身：3体が、たがいに離れて立つ（小さく出しても読めるように、太い形だけで）
im, d = canvas()
for cx, top in ((48, 4), (20, 46), (76, 46)):
    body = [(cx - 17, top + 44), (cx - 13, top + 28), (cx - 6, top + 23), (cx + 6, top + 23), (cx + 13, top + 28), (cx + 17, top + 44)]
    poly(d, body, (214, 172, 255, 255), 3)
    d.ellipse([c * S for c in (cx - 11, top, cx + 11, top + 22)], fill=(242, 228, 255, 255), outline=INK, width=3 * S)
save(im, "scatter")
