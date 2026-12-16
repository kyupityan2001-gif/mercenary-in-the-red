import sys; sys.path.insert(0,'/tmp/mk')
from pbase import f,R,MIN,GOLD,W
from PIL import Image, ImageDraw, ImageFilter, ImageEnhance
IMG='/tmp/dev/images/'
A=Image.open('/mnt/user-data/uploads/1028b54e-image.png').convert('RGBA')
B=Image.open('/mnt/user-data/uploads/cd8fe8db-image.png').convert('RGBA')
WARM=(255,222,150); SOFT=(225,218,205)
def base(path=IMG+'backgrounds/bg_interior.png',br=.38):
    bg=Image.open(path).convert('RGB'); bg=bg.resize((1920,int(bg.height*1920/bg.width))).crop((0,0,1920,1080))
    return ImageEnhance.Brightness(bg).enhance(br).convert('RGBA')
def glow(im,box,col=(255,200,90,110),r=20):
    g=Image.new('RGBA',im.size); ImageDraw.Draw(g).rounded_rectangle(box,30,fill=col); im.alpha_composite(g.filter(ImageFilter.GaussianBlur(r)))
def sh(im,xy,t,ft,fill=W,anchor='la'):
    x,y=xy; d=ImageDraw.Draw(im)
    for ox,oy in ((3,3),(0,3),(3,0)): d.text((x+ox,y+oy),t,font=ft,fill=(0,0,0,220),anchor=anchor)
    d.text((x,y),t,font=ft,fill=fill,anchor=anchor); return d.textlength(t,font=ft)
def ico(name,s):
    p=IMG+name if '/' in name else IMG+'icons/'+name+'.png'
    return Image.open(p).convert('RGBA').resize((s,s),Image.LANCZOS)
def put(im,c,xy,rot=0,shadow=True):
    r=c.rotate(rot,resample=Image.BICUBIC,expand=True) if rot else c
    if shadow:
        s_=Image.new('RGBA',r.size); s_.paste((0,0,0,150),(0,0),r.getchannel('A'))
        im.alpha_composite(s_.filter(ImageFilter.GaussianBlur(6)),(xy[0]+6,xy[1]+8))
    im.alpha_composite(r,xy)
def ground(im,cx,y,w):
    sd=Image.new('RGBA',im.size); ImageDraw.Draw(sd).ellipse((cx-w//2,y-12,cx+w//2,y+12),fill=(0,0,0,120)); im.alpha_composite(sd.filter(ImageFilter.GaussianBlur(5)))
def band(im,cx,y,t,hot=False,w=200,size=36):
    d=ImageDraw.Draw(im); d.line((cx-w,y,cx+w,y),fill=GOLD,width=2); d.line((cx-w,y+66,cx+w,y+66),fill=GOLD,width=2)
    sh(im,(cx,y+12),t,f(size),WARM if hot else W,anchor='ma')
def head(im,extra=None):
    w=sh(im,(120,48),'コルネリウス',f(48,MIN)); sh(im,(120+w+30,58),'★ → ★★',f(36),GOLD); sh(im,(120+w+30+190,62),'夜警 → 民兵',f(30,R),(200,195,185))
    if extra: sh(im,(1800,66),extra,f(26,R),(150,145,135),anchor='ra')
    ImageDraw.Draw(im).line((120,130,1800,130),fill=GOLD,width=2)
    sh(im,(1800,148),'デッキを見る ›',f(24,R),(150,145,135),anchor='ra')
def fixcard(c,badge):
    if not badge: return c
    c=c.copy(); d=ImageDraw.Draw(c); w,h=c.size
    inner=c.getpixel((w-40,60)); edge=c.getpixel((60,2))
    d.rectangle((w-90,0,w,40),fill=inner); d.line((w-95,1,w-4,1),fill=edge,width=3); d.line((w-2,0,w-2,40),fill=edge,width=3)
    d.rounded_rectangle((0,0,w-1,h-1),8,outline=edge,width=3)
    return c

# ---- 1. カードを選ぶ
im=base(); head(im,'2枚目のカード　2 ／ 2'); glow(im,(270+460-220,190,270+460+220,850))
d=ImageDraw.Draw(im)
xs=[248,643,1039,1435]
TAG=[('path_spear','槍の系統'),('path_spear','槍の系統'),(None,'レア'),('path_shield','盾と組む')]
hov=1
for i,x in enumerate(xs):
    cx=270+i*460
    c=A.crop((x,333,x+238,661)).resize((300,413),Image.LANCZOS)
    y=210
    put(im,c,(cx-150,y),(-2,1.5,-1.5,2)[i])
    ic,t=TAG[i]; ft=f(30); tw=d.textlength(t,font=ft)
    if ic:
        try: g=ico(ic,44)
        except Exception: g=A.crop((1385,678,1412,706)).resize((40,40))
    else: g=A.crop((986,673,1028,715)).resize((44,44),Image.LANCZOS)
    gx=int(cx-(tw+54)/2); im.alpha_composite(g,(gx,670)); sh(im,(gx+54,674),t,ft,SOFT)
    band(im,cx,760,'これを加える',i==hov,170)
    if i==hov: sh(im,(cx,760+12),'これを加える',f(36),GOLD,anchor='ma')
    if i<3:
        for yy in range(240,840,2): pass
        d.line((cx+230,250,cx+230,830),fill=(200,165,80,110),width=1)
g=ico('wage',48); im.alpha_composite(g,(650,935))
w=sh(im,(710,938),'日当　8 → 13',f(36)); sh(im,(710+w+70,944),'団の日当　18 → 23',f(30,R),SOFT)
im.convert('RGB').save('/tmp/mk/promo/昇進_カードを選ぶ.png')

# ---- 2. 昇進した
im=base(); glow(im,(700,130,1220,520),(255,200,90,70),40)
sh(im,(960,40),'昇進！',f(84,MIN),WARM,anchor='ma')
b=Image.open(IMG+'militia.png').convert('RGBA')
ground(im,960,494,200); im.alpha_composite(b,(810,145))
sh(im,(1130,270),'「偉くなったら、',f(36,MIN)); sh(im,(1160,322),'取り分も増やせ」',f(36,MIN))
w1=f(48,MIN); y=520
parts=[('コルネリウス',f(44,MIN),W),('　夜警 ',f(40,MIN),W),('★',f(36),(205,130,70)),(' → 民兵 ',f(40,MIN),W),('★★',f(36),(220,220,230))]
tot=sum(d.textlength(t,font=ft) for t,ft,_ in parts); x=960-tot/2
for t,ft,c in parts: x+=sh(im,(x,y+(6 if '★' in t else 0)),t,ft,c)
st=[('hp','11 → 17'),('armor','7 → 9'),('wage','8 → 13')]
x=960-3*230/2+20
for n,t in st:
    im.alpha_composite(ico(n,44),(int(x),592)); sh(im,(x+54,592),t,f(36)); x+=240
CB=[(440,'up','5 → 6'),(653,'new',''),(866,'new',''),(1079,'new',''),(1292,'up','8 → 9')]
for i,(x,k,t) in enumerate(CB):
    c=fixcard(B.crop((x,482,x+189,743)),True).resize((170,235),Image.LANCZOS)
    cx=960+(i-2)*210
    put(im,c,(cx-85,695),(-2,1,-1,2,-1.5)[i])
    lab='新しく' if k=='new' else '強く　'+t
    sh(im,(cx,654),lab,f(26),WARM if k=='new' else (170,225,160),anchor='ma')
band(im,960,965,'閉じる',False,160)
im.convert('RGB').save('/tmp/mk/promo/昇進した.png')

# ---- 3. 勝利
im=base(IMG+'backgrounds/bg_battle_undead_1.png',.45)
sh(im,(960,40),'勝利！',f(96,MIN),WARM,anchor='ma')
M=[('ゲルト','spearman.png','4／3'),('コルネリウス','watchman.png','5／7'),('ニコ','hunter.png','2／3')]
for i,(n,p,m) in enumerate(M):
    cx=660+i*300; b=Image.open(IMG+p).convert('RGBA').resize((180,216),Image.LANCZOS)
    ground(im,cx,388,130); im.alpha_composite(b,(cx-90,176))
    sh(im,(cx,400),n,f(30),anchor='ma')
    g=ico('merit',34); w=ImageDraw.Draw(im).textlength(m,font=f(28)); gx=int(cx-(w+42)/2); im.alpha_composite(g,(gx,442)); sh(im,(gx+42,442),m,f(28))
    sh(im,(cx,482),'昇進できる',f(26),WARM,anchor='ma')
d=ImageDraw.Draw(im); d.line((360,548,1560,548),fill=GOLD,width=1)
R7=[('wage','＋60','契約金',W),('merit','3','配れる戦功',W),('wage','＋30','副葬品',W),
    ('items/rusted_axe.png','錆びた戦斧','装備　並',W),('black_feather','黒い羽根','仕込み　良品',(150,225,140)),
    ('old_charm','古い護符','仕込み　上質',(140,185,255)),('old_charm','古い護符','仕込み　上質',(140,185,255))]
for i,(ic,t,sub,col) in enumerate(R7):
    cx=300+i*220
    g=ico(ic,88); ground(im,cx,676,80); im.alpha_composite(g,(cx-44,580))
    big=t.startswith('＋') or t.isdigit()
    sh(im,(cx,690),t,f(40 if big else 28),col,anchor='ma'); sh(im,(cx,742),sub,f(22,R),SOFT,anchor='ma')
    if i<6: d.line((cx+110,590,cx+110,770),fill=(200,165,80,110),width=1)
g=ico('merit',40); t='勲章　死霊祓い'; w=d.textlength(t,font=f(32)); gx=int(960-(w+50)/2); im.alpha_composite(g,(gx,808)); sh(im,(gx+50,810),t,f(32),WARM)
sh(im,(960,858),'仕込みを3つ手に入れた',f(24,R),SOFT,anchor='ma')
band(im,960,950,'野営へ',False,170)
sh(im,(1830,976),'戦闘の記録',f(28,R),SOFT,anchor='ra')
im.convert('RGB').save('/tmp/mk/promo/勝利.png')
