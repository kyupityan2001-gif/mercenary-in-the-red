import math, random, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

S = 2
W, H = 2560, 1440
INK = (42, 34, 38, 255)
OW = int(4.5 * S)
random.seed(7)

def c(h, a=255):
    h = h.lstrip('#'); return (int(h[0:2],16), int(h[2:4],16), int(h[4:6],16), a)
def P(pts): return [(x*S, y*S) for x, y in pts]

# ---------- sky ----------
stops = [(0, '#5a98d2'), (0.25, '#86b6e0'), (0.42, '#b6d2e6'), (0.50, '#e8dccc'), (0.56, '#fbd2a0'), (0.62, '#ffc88a'), (0.68, '#ffdca0')]
ys = np.linspace(0, 1, H*S)
sky = np.zeros((H*S, 3))
for ch in range(3):
    sky[:, ch] = np.interp(ys, [s for s, _ in stops], [c(col)[ch] for _, col in stops])
img = np.repeat(sky[:, None, :], W*S, axis=1)

# sun glow (quarter res)
q = 4
gy, gx = np.mgrid[0:H*S//q, 0:W*S//q].astype(np.float32)
SX, SY = 1280, 770
d = np.sqrt(((gx*q/S - SX)/1.0)**2 + ((gy*q/S - SY)*1.7)**2)
glow = np.exp(-(d/520)**2) * 0.75 + np.exp(-(d/170)**2) * 0.35
glow_img = Image.fromarray((np.clip(glow, 0, 1)*255).astype(np.uint8)).resize((W*S, H*S), Image.BILINEAR)
g = np.asarray(glow_img).astype(np.float32)[..., None] / 255
img = img*(1-g*0.85) + np.array([255, 226, 160])*(g*0.85)
img = Image.fromarray(img.astype(np.uint8)).convert('RGBA')
dr = ImageDraw.Draw(img)

# stars
for _ in range(0):
    x = random.uniform(0, W); y = random.uniform(0, 380)
    a = int(255*max(0, 1 - y/400)*random.uniform(0.3, 0.9))
    r = random.choice([1.2, 1.5, 2.0, 2.6])
    star = Image.new('RGBA', img.size, (0,0,0,0))
    ImageDraw.Draw(star).ellipse([(x-r)*S, (y-r)*S, (x+r)*S, (y+r)*S], fill=(255, 244, 220, a))
    img.alpha_composite(star) if False else dr.ellipse([(x-r)*S, (y-r)*S, (x+r)*S, (y+r)*S], fill=tuple(int(v) for v in (255*a/255*0.9+40*(1-a/255), 240*a/255+50*(1-a/255), 215*a/255+80*(1-a/255))) + (255,))

# sun
dr.ellipse(P([(SX-118, SY-118), (SX+118, SY+118)]), fill=c('#ffe6a0'))
dr.ellipse(P([(SX-100, SY-100), (SX+100, SY+100)]), fill=c('#fff6d6'))
rays = Image.new('L', (W*S//q, H*S//q), 0); rd = ImageDraw.Draw(rays)
for ang in np.arange(-170, 0, 11):
    t = math.radians(ang); t2 = math.radians(ang + 4.5)
    cx_, cy_ = SX*S/q, SY*S/q; L = 1800*S/q
    rd.polygon([(cx_, cy_), (cx_ + L*math.cos(t), cy_ + L*math.sin(t)), (cx_ + L*math.cos(t2), cy_ + L*math.sin(t2))], fill=255)
ry, rx = np.mgrid[0:H*S//q, 0:W*S//q].astype(np.float32)
fall = np.exp(-(np.sqrt((rx*q/S-SX)**2 + ((ry*q/S-SY)*1.4)**2)/700)**2)
ra = (np.asarray(rays).astype(np.float32)/255*fall*60).astype(np.uint8)
ray_img = Image.new('RGBA', img.size, (255, 240, 200, 0)); ray_img.putalpha(Image.fromarray(ra).resize(img.size, Image.BILINEAR).filter(ImageFilter.GaussianBlur(3*S)))
img.alpha_composite(ray_img); dr = ImageDraw.Draw(img)

def layer():
    L = Image.new('RGBA', img.size, (0,0,0,0)); return L, ImageDraw.Draw(L)

# ---------- clouds ----------
def cloud(cx, cy, w, h, top, lit, alpha=255, seed=0):
    rnd = random.Random(seed)
    m = Image.new('L', img.size, 0); md = ImageDraw.Draw(m)
    n = max(3, int(w/110))
    md.rounded_rectangle(P([(cx-w/2, cy-h*0.35), (cx+w/2, cy+h*0.35)]), radius=h*0.35*S, fill=255)
    for i in range(n):
        t = (i+0.5)/n
        bx = cx - w/2 + w*t + rnd.uniform(-20, 20)
        rr = h*(0.7 + 0.9*math.sin(math.pi*t))*rnd.uniform(0.75, 1.15)
        md.ellipse(P([(bx-rr, cy-rr*0.95), (bx+rr, cy+rr*0.6)]), fill=255)
    md.rectangle(P([(cx-w, cy+h*0.35), (cx+w, cy+h*3)]), fill=0)
    shift = Image.new('L', img.size, 0); shift.paste(m, (0, -int(h*0.38*S)))
    base = Image.new('RGBA', img.size, lit[:3]+(0,)); base.putalpha(m.point(lambda v: v*alpha//255))
    img.alpha_composite(base)
    topm = Image.fromarray(np.minimum(np.asarray(m), np.asarray(shift)))
    t = Image.new('RGBA', img.size, top[:3]+(0,)); t.putalpha(topm.point(lambda v: v*alpha//255))
    img.alpha_composite(t)

cloud(330, 170, 620, 70, c('#f4f6f8'), c('#f0d6b0'), seed=1)
cloud(2150, 300, 700, 64, c('#f6f6f6'), c('#f6d8a8'), seed=2)
cloud(560, 470, 520, 46, c('#fbf8f2'), c('#ffd99a'), seed=3)
cloud(1980, 540, 460, 40, c('#fdfaf2'), c('#ffdc9c'), seed=4)
cloud(1290, 120, 380, 40, c('#eef2f6'), c('#d8dce6'), 220, seed=5)

# birds
for bx, by, s in [(760, 300, 1.0), (812, 330, 0.8), (700, 340, 0.7)]:
    dr.line(P([(bx-16*s, by-5*s), (bx-7*s, by-9*s), (bx, by), (bx+7*s, by-9*s), (bx+16*s, by-5*s)]), fill=c('#3a3a48'), width=int(3.5*S), joint='curve')

# ---------- far mountains ----------
def mountain(px, py, base, wl, wr, col, shade, snow, snowk=0.22):
    dr.polygon(P([(px-wl, base), (px, py), (px+wr, base)]), fill=col)
    dr.polygon(P([(px, py), (px+wr, base), (px+wr*0.25, base)]), fill=shade)
    sh = (base-py)*snowk
    l = px - wl*snowk; r = px + wr*snowk
    dr.polygon(P([(l, py+sh), (px, py), (r, py+sh), (px+wr*snowk*0.45, py+sh*0.72), (px+wr*0.05, py+sh*1.05), (px-wl*snowk*0.4, py+sh*0.75)]), fill=snow)

M1, M1s = c('#8ea4bf'), c('#7890ae')
mountain(150, 470, 900, 520, 480, M1, M1s, c('#f6f8fb'))
mountain(600, 600, 900, 330, 360, c('#9fb3ca'), c('#879db8'), c('#ffffff'))
mountain(2380, 440, 900, 520, 560, M1, M1s, c('#f6f8fb'))
mountain(1960, 590, 900, 360, 330, c('#9fb3ca'), c('#879db8'), c('#ffffff'))
# haze band over mountain feet
haze = Image.new('RGBA', img.size, (0,0,0,0)); hz = np.zeros((H*S, W*S, 4), np.uint8)
yy = np.arange(H*S)/S
a = np.clip((yy-640)/200, 0, 1)*np.clip((900-yy)/60, 0, 1)*150
hz[..., 0], hz[..., 1], hz[..., 2] = 246, 236, 220
hz[..., 3] = a[:, None].astype(np.uint8)
img.alpha_composite(Image.fromarray(hz)); del hz
dr = ImageDraw.Draw(img)

# ---------- hills ----------
def hill(fn, col, x0=0, x1=W, bottom=H):
    pts = [(x, fn(x)) for x in np.linspace(x0, x1, 260)]
    dr.polygon(P(pts + [(x1, bottom), (x0, bottom)]), fill=col)
    return pts

def pine(x, y, h, col):
    w = h*0.42
    dr.polygon(P([(x, y-h), (x+w*0.55, y-h*0.45), (x+w*0.3, y-h*0.45), (x+w*0.62, y), (x-w*0.62, y), (x-w*0.3, y-h*0.45), (x-w*0.55, y-h*0.45)]), fill=col)
    dr.rectangle(P([(x-3, y), (x+3, y+8)]), fill=col)

far = lambda x: 805 - 40*math.sin(x/420+0.6) - 22*math.sin(x/170) + 60*math.exp(-((x-1280)/300)**2)
hill(far, c('#a9b9b4'))
# castle town on right hill
def castle(x0, base, sc=0.62):
    global P
    _P = P
    P = lambda pts: [((x0 + (x-x0)*sc)*S, (base + (y-base)*sc)*S) for x, y in pts]
    col = c('#6e7c92'); win = c('#ffe6a8')
    dr.polygon(P([(x0-70, base+40), (x0-10, base-20), (x0+250, base-24), (x0+330, base+40)]), fill=c('#a9b9b4'))
    walls = [(x0, base-70, x0+240, base-20)]
    for (a1, b1, a2, b2) in walls:
        dr.rectangle(P([(a1, b1), (a2, b2)]), fill=col)
        for k in range(int((a2-a1)/20)):
            dr.rectangle(P([(a1+k*20, b1-10), (a1+k*20+11, b1)]), fill=col)
    for tx, tw, th, roof in [(20, 34, 130, True), (95, 46, 190, True), (170, 30, 110, True), (210, 26, 90, False)]:
        X = x0+tx; top = base-20-th
        dr.rectangle(P([(X, top), (X+tw, base-20)]), fill=col)
        if roof:
            dr.polygon(P([(X-6, top), (X+tw/2, top-tw*1.1), (X+tw+6, top)]), fill=col)
        else:
            for k in range(3):
                dr.rectangle(P([(X+k*10, top-9), (X+k*10+6, top)]), fill=col)
        for wy in range(int(top+18), int(base-40), 34):
            if random.random() < 0.6:
                dr.rectangle(P([(X+tw/2-3, wy), (X+tw/2+3, wy+9)]), fill=win)
    # flag
    fx = x0+95+23; fy = base-20-190-46*1.1
    dr.line(P([(fx, fy), (fx, fy-34)]), fill=col, width=int(3*S))
    dr.polygon(P([(fx, fy-34), (fx+26, fy-28), (fx, fy-21)]), fill=c('#8e2f2a'))
    for k in range(9):
        wx = x0+10+k*26
        if random.random() < 0.55:
            dr.rectangle(P([(wx, base-52), (wx+5, base-44)]), fill=win)
    P = _P
castle(1660, far(1760)+22)

mid = lambda x: 905 - 50*math.sin(x/380+2.0) - 18*math.sin(x/130+1) + 20*math.exp(-((x-1280)/400)**2)
hill(mid, c('#8ea06a'))
for x in list(np.arange(10, 760, 23)) + list(np.arange(1880, 2560, 25)):
    h = random.uniform(48, 80)
    pine(x+random.uniform(-6, 6), mid(x)+6, h, c('#5a7650'))

near = lambda x: 1010 - 70*math.sin(x/520+0.2) - 25*math.sin(x/210+2) + (90 if x < 0 else 0)
hill(near, c('#84a250'))

# ---------- road ----------
def road_pts():
    # centreline from right edge toward tavern door (left)
    ctrl = [(2600, 1250), (2300, 1130), (1900, 1060), (1500, 1040), (1000, 1050), (620, 1080), (330, 1105), (230, 1110)]
    return ctrl
def catmull(ps, n=24):
    out = []
    ps = [ps[0]] + ps + [ps[-1]]
    for i in range(1, len(ps)-2):
        p0, p1, p2, p3 = ps[i-1], ps[i], ps[i+1], ps[i+2]
        for t in np.linspace(0, 1, n, endpoint=False):
            t2, t3 = t*t, t*t*t
            out.append(tuple(0.5*((2*p1[k]) + (-p0[k]+p2[k])*t + (2*p0[k]-5*p1[k]+4*p2[k]-p3[k])*t2 + (-p0[k]+3*p1[k]-3*p2[k]+p3[k])*t3) for k in range(2)))
    out.append(ps[-2]); return out
cl = catmull(road_pts())
def width_at(x): return 18 + 120*max(0, (x-300)/2300)**1.4 + 20
up, dn = [], []
for i, (x, y) in enumerate(cl):
    w = width_at(x)
    up.append((x, y - w*0.45)); dn.append((x, y + w*0.55))
dr.polygon(P(up + dn[::-1]), fill=c('#b48e62'))
# lit edge
dr.line(P(up), fill=c('#d8ab72'), width=int(5*S))

# foreground grass band
fg = lambda x: 1300 - 40*math.sin(x/300) - 20*math.sin(x/90+1)
hill(fg, c('#6c8c42'))
# grass tufts
for _ in range(260):
    x = random.uniform(0, W); y = random.uniform(1030, 1430)
    if y < fg(x): col = c('#6c8a40')
    else: col = c('#5a7838')
    s = random.uniform(5, 10)
    dr.line(P([(x-s, y), (x-s*0.3, y-s*1.6)]), fill=col, width=int(2.5*S))
    dr.line(P([(x+s*0.2, y), (x+s*0.6, y-s*1.9)]), fill=col, width=int(2.5*S))

def outlined_poly(pts, fill, w=OW):
    dr.polygon(P(pts), fill=fill)
    dr.line(P(pts + [pts[0], pts[1]]), fill=INK, width=w, joint='curve')
def outlined_rect(x0, y0, x1, y1, fill, w=OW):
    outlined_poly([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], fill, w)
def outlined_ell(cx, cy, rx, ry, fill, w=OW):
    dr.ellipse(P([(cx-rx, cy-ry), (cx+rx, cy+ry)]), fill=fill, outline=INK, width=w)

# ---------- tavern (left): matches the in-game tavern (brick, stone arch, dark wood, mug sign) ----------
TX, TB = 10, 1120
brick, brick_s, mortar = c('#8e5a3c'), c('#74472f'), c('#5e3a26')
stone, stone_s = c('#a29484'), c('#857565')
wood, wood_d = c('#5e3d28'), c('#3f2819')
roof, roof_s = c('#4e3424'), c('#3a2418')
win = c('#ffcd6a')
def bricks(x0, y0, x1, y1, base, shade_from=None):
    dr.rectangle(P([(x0, y0), (x1, y1)]), fill=base)
    if shade_from: dr.rectangle(P([(shade_from, y0), (x1, y1)]), fill=brick_s)
    row = 0; y = y0 + 22
    while y < y1:
        dr.line(P([(x0, y), (x1, y)]), fill=mortar, width=int(2.5*S))
        off = 0 if row % 2 else 24
        for bx in np.arange(x0 + off, x1, 48):
            dr.line(P([(bx, y-22), (bx, y)]), fill=mortar, width=int(2.5*S))
        y += 22; row += 1
# chimney (brick)
bricks(TX+220, 600, TX+266, 720, brick)
dr.rectangle(P([(TX+220, 600), (TX+266, 720)]), outline=INK, width=OW)
outlined_rect(TX+212, 588, TX+274, 606, stone)
# walls
bricks(TX-10, 740, TX+340, TB, brick, shade_from=TX+268)
dr.rectangle(P([(TX-10, 740), (TX+340, TB)]), outline=INK, width=OW)
# timber band between floors
outlined_rect(TX-16, 900, TX+346, 918, wood)
# roof: dark wooden shingles, one lighter patch (still in the red)
outlined_poly([(TX-46, 752), (TX+44, 618), (TX+300, 618), (TX+388, 752)], roof)
dr.polygon(P([(TX+300, 618), (TX+388, 752), (TX+310, 752)]), fill=roof_s)
dr.line(P([(TX-46, 752), (TX+44, 618), (TX+300, 618), (TX+388, 752), (TX-46, 752)]), fill=INK, width=OW, joint='curve')
for k in range(1, 4):
    yy_ = 618 + k*34
    dr.line(P([(TX+44-k*23, yy_), (TX+300+k*22, yy_)]), fill=roof_s, width=int(3*S))
outlined_rect(TX+120, 660, TX+172, 690, c('#7a5a3c'), int(3*S))
dr.line(P([(TX+146, 660), (TX+146, 690)]), fill=INK, width=int(2*S))
def glow(x, y, rx, ry, a=80):
    gl = Image.new('RGBA', img.size, (0,0,0,0)); gd = ImageDraw.Draw(gl)
    gd.ellipse(P([(x-rx, y-ry), (x+rx, y+ry)]), fill=(255, 190, 90, a))
    img.alpha_composite(gl.filter(ImageFilter.GaussianBlur(16*S)))
def window(x, y, w, h):
    glow(x+w/2, y+h/2, w*1.3, h*1.2)
    outlined_rect(x-6, y-6, x+w+6, y+h+6, stone)
    outlined_rect(x, y, x+w, y+h, win)
    dr.line(P([(x+w/2, y), (x+w/2, y+h)]), fill=wood_d, width=int(4*S))
    dr.line(P([(x, y+h/2), (x+w, y+h/2)]), fill=wood_d, width=int(4*S))
glow(TX+180, 990, 200, 140, 50)
window(TX+28, 790, 50, 50)
# boarded-up upstairs window (like the hole in the Lv1 tavern wall)
outlined_rect(TX+188, 786, TX+250, 846, c('#241f1c'))
for k, (y0, y1) in enumerate([(790, 800), (812, 806), (828, 834)]):
    outlined_poly([(TX+180, y0), (TX+258, y1), (TX+258, y1+14), (TX+180, y0+14)], c('#8a6a48'), int(3*S))
window(TX+232, 960, 62, 60)
# stone arched door, as the arch behind the counter
def arch(cx, top, half, base, col, w=OW):
    pts = [(cx-half, base), (cx-half, top+half)]
    for t in np.linspace(math.pi, 2*math.pi, 20):
        pts.append((cx + half*math.cos(t), top+half + half*math.sin(t)))
    pts.append((cx+half, base))
    outlined_poly(pts, col, w)
arch(TX+70, 980, 52, TB, stone)
for t in np.linspace(math.pi*1.1, math.pi*1.9, 5):
    x1_, y1_ = TX+70 + 52*math.cos(t), 980+52 + 52*math.sin(t)
    x2_, y2_ = TX+70 + 36*math.cos(t), 980+52 + 36*math.sin(t)
    dr.line(P([(x1_, y1_), (x2_, y2_)]), fill=INK, width=int(3*S))
arch(TX+70, 996, 36, TB, c('#6a4630'))
for dx in (-14, 14):
    dr.line(P([(TX+70+dx*0.85, 1010), (TX+70+dx*0.85, TB)]), fill=wood_d, width=int(3*S))
dr.ellipse(P([(TX+84, 1062), (TX+92, 1070)]), fill=c('#e0b060'))
# lantern by the door
glow(TX+170, 1035, 40, 40, 120)
dr.line(P([(TX+158, 1018), (TX+170, 1018), (TX+170, 1026)]), fill=INK, width=int(3*S))
outlined_rect(TX+160, 1026, TX+180, 1052, win, int(3*S))
# sign with the game's tavern mug, hanging from the timber band (kept clear of the left bust)
dr.line(P([(TX+136, 918), (TX+138, 934)]), fill=INK, width=int(3*S))
dr.line(P([(TX+186, 918), (TX+190, 930)]), fill=INK, width=int(3*S))
outlined_poly([(TX+124, 934), (TX+200, 928), (TX+204, 990), (TX+128, 996)], c('#7a5236'))
mug = Image.open('/home/user/repo/images/ui/tavern.png').convert('RGBA').resize((int(52*S), int(52*S)), Image.LANCZOS).rotate(4, resample=Image.BICUBIC, expand=True)
img.alpha_composite(mug, (int((TX+136)*S), int(934*S)))
dr = ImageDraw.Draw(img)
# barrels and a crate
for bx in [TX+200, TX+246]:
    outlined_rect(bx, 1066, bx+42, TB+2, c('#8a5e3a'))
    dr.line(P([(bx, 1080), (bx+42, 1080)]), fill=INK, width=int(3*S))
    dr.line(P([(bx, 1104), (bx+42, 1104)]), fill=INK, width=int(3*S))
outlined_rect(TX+292, 1080, TX+336, TB+2, c('#a07a4e'))
dr.line(P([(TX+292, 1080), (TX+336, TB+2)]), fill=INK, width=int(3*S))
# smoke
for i, (sx, sy, r) in enumerate([(252, 562, 22), (270, 522, 28), (294, 474, 34), (328, 420, 40), (372, 364, 44), (424, 312, 46)]):
    sm = Image.new('RGBA', img.size, (0,0,0,0))
    ImageDraw.Draw(sm).ellipse(P([(sx-r, sy-r), (sx+r, sy+r)]), fill=(214, 214, 220, max(50, 170-i*22)))
    img.alpha_composite(sm)
dr = ImageDraw.Draw(img)

# ---------- company walking to the tavern ----------
def merc(x, y, body, helm=c('#9aa0aa'), spear=False, banner=False, sc=1.0):
    s = sc
    # legs
    for dx, ph in [(-10, 0), (10, 1)]:
        lx = x + dx*s + (6 if ph else -6)*s
        dr.line(P([(x+dx*s, y-30*s), (lx, y)]), fill=INK, width=int(6*S*s))
    # body dome
    outlined_poly([(x-26*s, y-28*s), (x-26*s, y-60*s), (x-18*s, y-78*s), (x, y-84*s), (x+18*s, y-78*s), (x+26*s, y-60*s), (x+26*s, y-28*s)], body, int(4*S))
    dr.polygon(P([(x+8*s, y-80*s), (x+18*s, y-78*s), (x+26*s, y-60*s), (x+26*s, y-30*s), (x+12*s, y-30*s)]), fill=tuple(int(v*0.8) for v in body[:3])+(255,))
    dr.line(P([(x+26*s, y-28*s), (x+26*s, y-60*s), (x+18*s, y-78*s)]), fill=INK, width=int(4*S))
    # head
    outlined_ell(x, y-102*s, 17*s, 18*s, c('#e2b08a'), int(4*S))
    # helmet
    dr.chord(P([(x-20*s, y-126*s), (x+20*s, y-92*s)]), 180, 360, fill=helm, outline=INK, width=int(4*S))
    dr.line(P([(x-24*s, y-109*s), (x+24*s, y-109*s)]), fill=INK, width=int(4*S))
    if spear:
        dr.line(P([(x-30*s, y-20*s), (x-38*s, y-180*s)]), fill=c('#6a4a30'), width=int(5*S))
        dr.polygon(P([(x-38*s, y-180*s), (x-44*s, y-200*s), (x-34*s, y-218*s), (x-32*s, y-198*s)]), fill=c('#c8ccd4'), outline=INK)
    if banner:
        dr.line(P([(x-30*s, y-20*s), (x-30*s, y-230*s)]), fill=c('#6a4a30'), width=int(5*S))
        outlined_poly([(x-30*s, y-228*s), (x-110*s, y-218*s), (x-90*s, y-196*s), (x-112*s, y-172*s), (x-30*s, y-180*s)], c('#a6302a'), int(3.5*S))
    outlined_ell(x-26*s, y-48*s, 7*s, 7*s, c('#e2b08a'), int(3*S))

def road_y(x):
    best = min(cl, key=lambda p: abs(p[0]-x)); return best[1]

# cart (leaking coins) at the back, people ahead toward left
cx0 = 2360; cy0 = road_y(cx0) + 30
# coins trail behind cart (to the right, toward edge)
for k, (dx, dy) in enumerate([(70, 22), (120, 40), (165, 56), (205, 74), (238, 96)]):
    outlined_ell(cx0+dx+40, cy0+dy-6, 9, 6, c('#f0c040'), int(2.5*S))
# cart
outlined_poly([(cx0-90, cy0-50), (cx0+90, cy0-50), (cx0+80, cy0-6), (cx0-80, cy0-6)], c('#8a5e3a'))
dr.chord(P([(cx0-80, cy0-120), (cx0+80, cy0-20)]), 180, 360, fill=c('#d9c79a'), outline=INK, width=OW)
dr.line(P([(cx0-80, cy0-70), (cx0+80, cy0-70)]), fill=INK, width=OW)
dr.line(P([(cx0-90, cy0-30), (cx0-170, cy0-40)]), fill=INK, width=int(6*S))
for wx in [cx0-50, cx0+50]:
    outlined_ell(wx, cy0-4, 30, 30, c('#7a5236'))
    outlined_ell(wx, cy0-4, 8, 8, c('#5b3e2c'), int(3*S))
# a tiny crack with coin falling
dr.line(P([(cx0+70, cy0-20), (cx0+60, cy0-10), (cx0+72, cy0-4)]), fill=INK, width=int(3*S))

people = [(1960, c('#7a2e2a'), False, True), (2060, c('#3f5f86'), True, False), (2150, c('#6c5a3e'), False, False), (2240, c('#5a6a46'), True, False)]
for i, (px, body, sp, bn) in enumerate(people):
    merc(px, road_y(px)+22, body, spear=sp, banner=bn, sc=0.95)

# ---------- vignette ----------
vy, vx = np.mgrid[0:H*S//q, 0:W*S//q].astype(np.float32)
vd = np.sqrt(((vx*q/S-1280)/1500)**2 + ((vy*q/S-700)/950)**2)
va = (np.clip(vd-0.7, 0, 1)**1.5*60).astype(np.uint8)
v = Image.new('RGBA', img.size, (30, 40, 30, 0)); v.putalpha(Image.fromarray(va).resize(img.size, Image.BILINEAR))
img.alpha_composite(v)
# darker bottom for credits text
bot = np.zeros((H*S//q, W*S//q), np.uint8)
yyq = np.arange(H*S//q)*q/S
bot[:] = (np.clip((yyq-1240)/200, 0, 1)*40).astype(np.uint8)[:, None]
b = Image.new('RGBA', img.size, (16, 14, 18, 0)); b.putalpha(Image.fromarray(bot).resize(img.size, Image.BILINEAR))
img.alpha_composite(b)

out = img.resize((W, H), Image.LANCZOS)
out.convert('RGB').save(sys.argv[1])
