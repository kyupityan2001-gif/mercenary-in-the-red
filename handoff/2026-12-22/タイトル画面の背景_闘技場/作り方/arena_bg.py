import math, random, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

S = 2
W, H = 2560, 1440
INK = (42, 34, 38, 255)
OW = int(4.5 * S)
random.seed(11)
def c(h, a=255):
    h = h.lstrip('#'); return (int(h[0:2],16), int(h[2:4],16), int(h[4:6],16), a)
def P(pts): return [(x*S, y*S) for x, y in pts]
q = 4

# ---------- morning sky ----------
stops = [(0, '#5a98d2'), (0.25, '#86b6e0'), (0.42, '#b6d6ea'), (0.55, '#f2e2c4')]
ys = np.linspace(0, 1, H*S); sky = np.zeros((H*S, 3))
for ch in range(3):
    sky[:, ch] = np.interp(ys, [s for s, _ in stops], [c(col)[ch] for _, col in stops])
img = np.repeat(sky[:, None, :], W*S, axis=1)
SX, SY = 1980, 330
gy, gx = np.mgrid[0:H*S//q, 0:W*S//q].astype(np.float32)
d = np.sqrt((gx*q/S - SX)**2 + ((gy*q/S - SY)*1.2)**2)
g = np.exp(-(d/480)**2)*0.6 + np.exp(-(d/150)**2)*0.4
g = np.asarray(Image.fromarray((np.clip(g, 0, 1)*255).astype(np.uint8)).resize((W*S, H*S), Image.BILINEAR)).astype(np.float32)[..., None]/255
img = img*(1-g) + np.array([255, 240, 200])*g
img = Image.fromarray(img.astype(np.uint8)).convert('RGBA')
dr = ImageDraw.Draw(img)
# rays
rays = Image.new('L', (W*S//q, H*S//q), 0); rd = ImageDraw.Draw(rays)
for ang in np.arange(0, 360, 12):
    t, t2 = math.radians(ang), math.radians(ang+5); L = 1800*S/q; cx_, cy_ = SX*S/q, SY*S/q
    rd.polygon([(cx_, cy_), (cx_+L*math.cos(t), cy_+L*math.sin(t)), (cx_+L*math.cos(t2), cy_+L*math.sin(t2))], fill=255)
fall = np.exp(-(d/650)**2)
ra = (np.asarray(rays).astype(np.float32)/255*fall*55).astype(np.uint8)
ri = Image.new('RGBA', img.size, (255, 244, 210, 0)); ri.putalpha(Image.fromarray(ra).resize(img.size, Image.BILINEAR))
img.alpha_composite(ri); dr = ImageDraw.Draw(img)
dr.ellipse(P([(SX-96, SY-96), (SX+96, SY+96)]), fill=c('#ffefb8'))
dr.ellipse(P([(SX-80, SY-80), (SX+80, SY+80)]), fill=c('#fffae6'))

def cloud(cx, cy, w, h, top, lit, seed=0):
    rnd = random.Random(seed)
    m = Image.new('L', img.size, 0); md = ImageDraw.Draw(m)
    n = max(3, int(w/110))
    md.rounded_rectangle(P([(cx-w/2, cy-h*0.35), (cx+w/2, cy+h*0.35)]), radius=h*0.35*S, fill=255)
    for i in range(n):
        t = (i+0.5)/n; bx = cx - w/2 + w*t + rnd.uniform(-20, 20)
        rr = h*(0.7 + 0.9*math.sin(math.pi*t))*rnd.uniform(0.75, 1.15)
        md.ellipse(P([(bx-rr, cy-rr*0.95), (bx+rr, cy+rr*0.6)]), fill=255)
    md.rectangle(P([(cx-w, cy+h*0.35), (cx+w, cy+h*3)]), fill=0)
    sh = Image.new('L', img.size, 0); sh.paste(m, (0, -int(h*0.38*S)))
    b = Image.new('RGBA', img.size, lit[:3]+(0,)); b.putalpha(m); img.alpha_composite(b)
    t = Image.new('RGBA', img.size, top[:3]+(0,)); t.putalpha(Image.fromarray(np.minimum(np.asarray(m), np.asarray(sh)))); img.alpha_composite(t)
cloud(330, 150, 600, 66, c('#f4f6f8'), c('#f0d6b0'), 1)
cloud(1250, 110, 360, 40, c('#eef2f6'), c('#d8dce6'), 5)
cloud(640, 400, 460, 44, c('#fbf8f2'), c('#ffd99a'), 3)
dr = ImageDraw.Draw(img)
for bx, by, s in [(1500, 230, 1.0), (1552, 262, 0.8), (1450, 270, 0.7)]:
    dr.line(P([(bx-16*s, by-5*s), (bx-7*s, by-9*s), (bx, by), (bx+7*s, by-9*s), (bx+16*s, by-5*s)]), fill=c('#3a3a48'), width=int(3.5*S), joint='curve')
# distant peaks + town towers behind the back gallery
for px, py, wl in [(760, 470, 260), (1120, 430, 300), (1500, 455, 280), (1820, 480, 240)]:
    dr.polygon(P([(px-wl, 640), (px, py), (px+wl, 640)]), fill=c('#9fb3ca'))
    dr.polygon(P([(px, py), (px+wl, 640), (px+wl*0.2, 640)]), fill=c('#879db8'))
    dr.polygon(P([(px-wl*0.22, py+40), (px, py), (px+wl*0.22, py+40), (px+wl*0.06, py+30), (px-wl*0.05, py+44)]), fill=c('#ffffff'))
for tx, th in [(900, 120), (1640, 150)]:
    col = c('#7d8aa0')
    dr.rectangle(P([(tx, 600-th), (tx+40, 600)]), fill=col)
    dr.polygon(P([(tx-6, 600-th), (tx+20, 600-th-46), (tx+46, 600-th)]), fill=col)
    dr.line(P([(tx+20, 600-th-46), (tx+20, 600-th-80)]), fill=col, width=int(3*S))
    dr.polygon(P([(tx+20, 600-th-80), (tx+44, 600-th-73), (tx+20, 600-th-66)]), fill=c('#b0383a'))

def outlined_poly(pts, fill, w=OW):
    dr.polygon(P(pts), fill=fill); dr.line(P(pts + [pts[0], pts[1]]), fill=INK, width=w, joint='curve')
def outlined_ell(cx, cy, rx, ry, fill, w=OW):
    dr.ellipse(P([(cx-rx, cy-ry), (cx+rx, cy+ry)]), fill=fill, outline=INK, width=w)

PLASTER, BEAM, DARK = c('#ecdcb8'), c('#5a3826'), c('#3c2a20')
ROOF, MORTAR = c('#a85c3c'), c('#6e3626')
def mapq(Q, u, v):
    TL, TR, BR, BL = Q
    x = (1-v)*((1-u)*TL[0]+u*TR[0]) + v*((1-u)*BL[0]+u*BR[0])
    y = (1-v)*((1-u)*TL[1]+u*TR[1]) + v*((1-u)*BL[1]+u*BR[1])
    return (x, y)
def hgt(Q, u):
    return mapq(Q, u, 1)[1] - mapq(Q, u, 0)[1]

walls = {
 'back':  [(560, 600), (2000, 600), (2000, 905), (560, 905)],
 'left':  [(-60, 400), (560, 600), (560, 905), (-60, 1150)],
 'right': [(2000, 600), (2620, 400), (2620, 1150), (2000, 905)],
}
bays = {'back': 8, 'left': 3, 'right': 3}
SPLIT = 0.46
crowd_slots = []
def wall(name):
    Q = walls[name]; n = bays[name]
    dr.polygon(P(Q), fill=PLASTER)
    # lower storey: open stand in shadow
    dr.polygon(P([mapq(Q, 0, SPLIT), mapq(Q, 1, SPLIT), mapq(Q, 1, 1), mapq(Q, 0, 1)]), fill=DARK)
    bw = lambda u: max(2, hgt(Q, u)*0.03)
    for i in range(n+1):
        u = i/n
        a, b = mapq(Q, u, 0), mapq(Q, u, 1)
        dr.line(P([a, b]), fill=BEAM, width=int(bw(u)*S))
    for v in (0, SPLIT):
        dr.line(P([mapq(Q, k/20, v) for k in range(21)]), fill=BEAM, width=int(bw(0.5)*1.1*S))
    for i in range(n):
        u0, u1 = i/n, (i+1)/n; um = (u0+u1)/2
        # V braces and a window per bay (like the game arena)
        dr.line(P([mapq(Q, u0+0.02/n*n*0.02, SPLIT), mapq(Q, u0+(u1-u0)*0.25, 0.04), mapq(Q, um, SPLIT)]), fill=BEAM, width=int(bw(um)*S))
        dr.line(P([mapq(Q, um, SPLIT), mapq(Q, u0+(u1-u0)*0.75, 0.04), mapq(Q, u1, SPLIT)]), fill=BEAM, width=int(bw(um)*S))
        wq = [mapq(Q, u0+(u1-u0)*0.38, 0.12), mapq(Q, u0+(u1-u0)*0.62, 0.12), mapq(Q, u0+(u1-u0)*0.62, 0.34), mapq(Q, u0+(u1-u0)*0.38, 0.34)]
        dr.polygon(P(wq), fill=c('#2c221c'), outline=BEAM, width=int(bw(um)*0.8*S))
        if random.random() < 0.6:
            crowd_slots.append(('win', Q, (u0+u1)/2, 0.34, hgt(Q, um)))
        # banner on some bays
    for k in range(int(n*5)):
        u = (k+0.5)/(n*5)
        crowd_slots.append(('stand', Q, u + random.uniform(-0.3, 0.3)/(n*5), 1.0, hgt(Q, u)))
    # roof band
    th = lambda u: hgt(Q, u)*0.13
    top = [mapq(Q, k/20, 0) for k in range(21)]
    roof = [(x, y - th(k/20)) for k, (x, y) in enumerate(top)]
    outlined_poly(roof + top[::-1], ROOF, int(4*S))
    for r in (0.33, 0.66):
        dr.line(P([(x, y - th(k/20)*r) for k, (x, y) in enumerate(top)]), fill=MORTAR, width=int(2*S))
    dr.line(P(Q + [Q[0]]), fill=INK, width=OW)
    return roof

roofs = {}
for nm in ('back', 'left', 'right'):
    roofs[nm] = wall(nm)
dr = ImageDraw.Draw(img)

# ---------- crowd ----------
SKIN = [c('#f0c8a0'), c('#e2b08a'), c('#c48a60'), c('#9a6a48')]
CLOTH = [c('#a6302a'), c('#3f5f86'), c('#6c5a3e'), c('#5a6a46'), c('#7a4a7a'), c('#c08a3a'), c('#4a6a70'), c('#8a3a3a')]
HAIR = [c('#3a2a20'), c('#6a4a2a'), c('#c09a50'), c('#888080'), None]
def person(x, y, s, window=False):
    body = random.choice(CLOTH); skin = random.choice(SKIN)
    w4 = max(2, 4*s/1.0)
    lw = int(max(2.5, 3.5*s)*S)
    arm = random.random() < 0.45
    if arm:
        side = random.choice([-1, 1])
        mug = random.random() < 0.35
        hx, hy = x + side*32*s, y - 80*s
        dr.line(P([(x + side*18*s, y-38*s), (hx, hy)]), fill=INK, width=int(max(4, 12*s)*S))
        dr.line(P([(x + side*18*s, y-38*s), (hx, hy)]), fill=body, width=int(max(2, 7*s)*S))
        if mug:
            outlined_poly([(hx-8*s, hy-20*s), (hx+8*s, hy-20*s), (hx+8*s, hy+2*s), (hx-8*s, hy+2*s)], c('#e8b04a'), lw)
            dr.rectangle(P([(hx-8*s, hy-24*s), (hx+8*s, hy-17*s)]), fill=c('#fbf4e0'))
        else:
            outlined_ell(hx, hy, 7*s, 7*s, skin, lw)
    outlined_poly([(x-24*s, y), (x-24*s, y-30*s), (x-14*s, y-48*s), (x+14*s, y-48*s), (x+24*s, y-30*s), (x+24*s, y)], body, lw)
    outlined_ell(x, y-66*s, 16*s, 17*s, skin, lw)
    hair = random.choice(HAIR)
    if random.random() < 0.25:
        dr.chord(P([(x-18*s, y-88*s), (x+18*s, y-60*s)]), 180, 360, fill=random.choice([c('#5a4a3a'), c('#7a2e2a'), c('#3f4a5a')]), outline=INK, width=lw)
        dr.line(P([(x-26*s, y-74*s), (x+26*s, y-74*s)]), fill=INK, width=lw)
    elif hair:
        dr.chord(P([(x-17*s, y-84*s), (x+17*s, y-52*s)]), 180, 360, fill=hair, outline=INK, width=lw)
    # face: open mouth cheering
    dr.ellipse(P([(x-6*s, y-68*s), (x-3*s, y-65*s)]), fill=INK); dr.ellipse(P([(x+3*s, y-68*s), (x+6*s, y-65*s)]), fill=INK)
    if s > 0.5:
        dr.ellipse(P([(x-4*s, y-60*s), (x+4*s, y-54*s)]), fill=c('#6a2a2a'))

slots = []
for kind, Q, u, v, h in crowd_slots:
    x, y = mapq(Q, u, v)
    if kind == 'win':
        s = h/300*0.42; slots.append((y, x, y + 4*s, s))
    else:
        s = h/300*0.95
        for row in range(2):
            if row == 0 and random.random() < 0.3: continue
            off = (-14 if row == 0 else 0)*s
            slots.append((y - 20*s + off + (0 if row else -26*s), x + random.uniform(-10, 10)*s + (18*s if row == 0 else 0), y - 20*s + off + (0 if row else -26*s), s))
slots.sort()
for _, x, y, s in slots:
    if 560 < x < 2000 or True:
        person(x, y, s)
dr = ImageDraw.Draw(img)

# fences along the wall bases
def fence(Q):
    for i in range(0, 25):
        u = i/24
        a = mapq(Q, u, 1); h = hgt(Q, u)*0.24
        outlined_poly([(a[0]-h*0.09, a[1]), (a[0]-h*0.09, a[1]-h), (a[0], a[1]-h*1.08), (a[0]+h*0.09, a[1]-h), (a[0]+h*0.09, a[1])], c('#9a6a42'), int(3*S))
    for r in (0.35, 0.75):
        pts = [mapq(Q, k/24, 1) for k in range(25)]
        top = [(x, y - hgt(Q, k/24)*0.24*r) for k, (x, y) in enumerate(pts)]
        bot = [(x, y - hgt(Q, k/24)*0.24*(r-0.12)) for k, (x, y) in enumerate(pts)]
        outlined_poly(top + bot[::-1], c('#b07c4e'), int(3*S))
for nm in ('back', 'left', 'right'):
    fence(walls[nm])

# hanging banners (red with gold coin, like the game) on bay posts
def banner(Q, u):
    a = mapq(Q, u, SPLIT+0.02); h = hgt(Q, u)
    w, l = h*0.07, h*0.26
    outlined_poly([(a[0]-w, a[1]), (a[0]+w, a[1]), (a[0]+w, a[1]+l), (a[0], a[1]+l*0.85), (a[0]-w, a[1]+l)], c('#a6302a'), int(3*S))
    outlined_ell(a[0], a[1]+l*0.4, w*0.55, w*0.55, c('#e8b84a'), int(2.5*S))
for nm, us in [('back', [1/8, 7/8]), ('left', [2/3]), ('right', [1/3])]:
    for u in us: banner(walls[nm], u)

# bunting between roof corners
def bunting(pts_from, pts_to, sag, n, size):
    cols = [c('#a6302a'), c('#e0b048'), c('#3f5f86'), c('#5a7a46')]
    (x0, y0), (x1, y1) = pts_from, pts_to
    line = []
    for k in range(n+1):
        t = k/n; x = x0 + (x1-x0)*t; y = y0 + (y1-y0)*t + sag*4*t*(1-t)
        line.append((x, y))
    dr.line(P(line), fill=INK, width=int(3*S))
    for k in range(n):
        (ax, ay), (bx, by) = line[k], line[k+1]
        mx, my = (ax+bx)/2, (ay+by)/2
        outlined_poly([(ax, ay), (bx, by), (mx, my + size)], cols[k % 4], int(2.5*S))
bunting((560, 548), (1280, 560), 60, 10, 34)
bunting((1280, 560), (2000, 548), 60, 10, 34)
bunting((-40, 330), (560, 548), 90, 8, 52)
bunting((2000, 548), (2600, 330), 90, 8, 52)

# ---------- sand floor ----------
dr = ImageDraw.Draw(img)
floor = [(-60, 1150), (560, 905), (2000, 905), (2620, 1150), (2620, 1440), (-60, 1440)]
# floor drawn behind fence? draw under everything below base lines: mask below wall bases
fl = Image.new('RGBA', img.size, (0,0,0,0)); fd = ImageDraw.Draw(fl)
fd.polygon(P(floor), fill=c('#d0ac74'))
# depth shading: farther = lighter, nearer = warmer
fa = np.zeros((H*S//q, W*S//q), np.uint8)
yy = np.arange(H*S//q)*q/S
fa[:] = (np.clip((yy-900)/540, 0, 1)*70).astype(np.uint8)[:, None]
sh = Image.new('RGBA', img.size, (150, 100, 60, 0)); sh.putalpha(Image.fromarray(fa).resize(img.size, Image.BILINEAR))
fl2 = Image.new('RGBA', img.size, (0,0,0,0)); fl2.alpha_composite(fl); 
mask = fl.getchannel('A')
sh.putalpha(Image.fromarray(np.minimum(np.asarray(sh.getchannel('A')), np.asarray(mask))))
fl2.alpha_composite(sh)
# draw floor UNDER the fence: composite floor below, then re-draw fences? simpler: paste floor where alpha, then fences again
img.alpha_composite(fl2)
dr = ImageDraw.Draw(img)
for nm in ('back', 'left', 'right'):
    fence(walls[nm])
# chalk ring + grass tufts + coins + footprints
def dashed_ellipse(cx, cy, rx, ry, col, w, n=70):
    for k in range(n):
        if k % 2: continue
        t0, t1 = 2*math.pi*k/n, 2*math.pi*(k+1)/n
        dr.line(P([(cx+rx*math.cos(t), cy+ry*math.sin(t)) for t in np.linspace(t0, t1, 5)]), fill=col, width=int(w*S))
dashed_ellipse(1280, 1150, 860, 170, c('#a88452'), 6)
for _ in range(120):
    x = random.uniform(0, W); y = random.uniform(960, 1420)
    if y < 905 + (abs(x-1280)-720)*0.4: continue
    s = random.uniform(4, 9)*(0.6 + (y-900)/600)
    col = c('#7e9a4a')
    dr.line(P([(x-s, y), (x-s*0.3, y-s*1.6)]), fill=col, width=int(2.5*S))
    dr.line(P([(x+s*0.2, y), (x+s*0.6, y-s*1.9)]), fill=col, width=int(2.5*S))
for _ in range(26):
    x = random.uniform(500, 2100); y = random.uniform(1020, 1300)
    sc = 0.6 + (y-900)/500
    outlined_ell(x, y, 10*sc, 6*sc, c('#f0c040'), int(2.5*S))
# a dropped wooden sword and shield (sparring gear)
outlined_poly([(1950, 1300), (1970, 1284), (2180, 1250), (2186, 1266)], c('#c49a64'), int(4*S))
outlined_poly([(2176, 1226), (2196, 1290), (2210, 1286), (2190, 1222)], c('#7a5236'), int(4*S))
outlined_poly([(2200, 1250), (2250, 1240), (2252, 1254), (2203, 1264)], c('#5a3826'), int(4*S))
outlined_ell(2258, 1246, 9, 9, c('#e0b060'), int(3*S))
outlined_ell(380, 1290, 70, 34, c('#8a5e3a'))
outlined_ell(380, 1286, 20, 10, c('#c8ccd4'), int(3*S))

# ---------- soft vignette + slight bottom shade for small text ----------
vy, vx = np.mgrid[0:H*S//q, 0:W*S//q].astype(np.float32)
vd = np.sqrt(((vx*q/S-1280)/1500)**2 + ((vy*q/S-700)/950)**2)
va = (np.clip(vd-0.7, 0, 1)**1.5*60).astype(np.uint8)
v = Image.new('RGBA', img.size, (40, 30, 20, 0)); v.putalpha(Image.fromarray(va).resize(img.size, Image.BILINEAR)); img.alpha_composite(v)
bot = np.zeros((H*S//q, W*S//q), np.uint8)
bot[:] = (np.clip((yy-1240)/200, 0, 1)*40).astype(np.uint8)[:, None]
b = Image.new('RGBA', img.size, (40, 28, 18, 0)); b.putalpha(Image.fromarray(bot).resize(img.size, Image.BILINEAR)); img.alpha_composite(b)

img.resize((W, H), Image.LANCZOS).convert('RGB').save(sys.argv[1])
