import sys; sys.path.insert(0,'/tmp/mk')
from pbase import f,R,MIN,GOLD,W,DIM
from PIL import Image, ImageDraw, ImageFilter, ImageEnhance
IMG='/tmp/dev/images/'
A=Image.open('/mnt/user-data/uploads/1028b54e-image.png').convert('RGBA')
B=Image.open('/mnt/user-data/uploads/cd8fe8db-image.png').convert('RGBA')
S=Image.open('/mnt/user-data/uploads/a394f242-image.png').convert('RGBA')
SOFT=(200,195,185); SEP=(226,184,84,110); MAROON=(120,64,64)
def base(path=IMG+'backgrounds/bg_interior.png',br=.38):
    bg=Image.open(path).convert('RGB'); bg=bg.resize((1920,int(bg.height*1920/bg.width))).crop((0,0,1920,1080))
    return ImageEnhance.Brightness(bg).enhance(br).convert('RGBA')
def glow(im,box,col=(255,200,90,40),r=40):
    g=Image.new('RGBA',im.size); ImageDraw.Draw(g).rounded_rectangle(box,30,fill=col); im.alpha_composite(g.filter(ImageFilter.GaussianBlur(r)))
def sh(im,xy,t,ft,fill=W,anchor='la'):
    x,y=xy; d=ImageDraw.Draw(im)
    for ox,oy in ((2,2),(0,2),(2,0)): d.text((x+ox,y+oy),t,font=ft,fill=(0,0,0,210),anchor=anchor)
    d.text((x,y),t,font=ft,fill=fill,anchor=anchor); return d.textlength(t,font=ft)
def tl(t,ft): return ImageDraw.Draw(Image.new('L',(1,1))).textlength(t,font=ft)
def ico(name,s):
    p=IMG+name if '/' in name else IMG+'icons/'+name+'.png'
    return Image.open(p).convert('RGBA').resize((s,s),Image.LANCZOS)
def sq(icon,s=80):  # icon on the maroon square, like the path headings
    q=Image.new('RGBA',(s,s),MAROON+(255,)); i=icon.resize((int(s*.8),int(s*.8)),Image.LANCZOS); q.alpha_composite(i,(int(s*.1),int(s*.1))); return q
def seps(im,xs,y0=200,y1=1010):
    s=Image.new('RGBA',im.size); d=ImageDraw.Draw(s)
    for x in xs: d.line((x,y0,x,y1),fill=SEP,width=2)
    im.alpha_composite(s)
def band(im,cx,t,hot=False,w=230,y=952):
    d=ImageDraw.Draw(im); d.line((cx-w,y,cx+w,y),fill=GOLD,width=2); d.line((cx-w,y+66,cx+w,y+66),fill=GOLD,width=2)
    sh(im,(cx,y+8),t,f(36),GOLD if hot else W,anchor='ma')
def head(im,right=None,rightbig=None):
    w=sh(im,(120,48),'コルネリウス',f(48,MIN)); sh(im,(120+w+30,58),'★ → ★★',f(36),GOLD)
    w2=tl('★ → ★★',f(36)); sh(im,(120+w+30+w2+30,62),'夜警 → 民兵',f(30,R),SOFT)
    if right: sh(im,(1800,66),right,f(26,R),DIM,anchor='ra')
    if rightbig: sh(im,(1800,44),rightbig,f(52,MIN),GOLD,anchor='ra')
    ImageDraw.Draw(im).line((120,130,1800,130),fill=GOLD,width=2)
    sh(im,(1800,148),'デッキを見る ›',f(24,R),DIM,anchor='ra')
def fixcard(c):
    c=c.copy(); d=ImageDraw.Draw(c); w,h=c.size
    inner=c.getpixel((w-40,60)); edge=c.getpixel((60,2))
    d.rectangle((w-90,0,w,40),fill=inner); d.rounded_rectangle((0,0,w-1,h-1),8,outline=edge,width=3); return c

# ---- 1. カードを選ぶ
im=base(); head(im,'2枚目のカード　2 ／ 2')
w0=tl('日当 8 → 13',f(26,R)); im.alpha_composite(ico('wage',34),(120,146)); x=sh(im,(162,148),'日当 8 → 13',f(26,R),SOFT); sh(im,(162+x+30,150),'団の日当 18 → 23',f(24,R),DIM)
spear=S.crop((247,256,309,318)); rare=A.crop((986,673,1028,715)); shield=A.crop((1383,676,1414,707))
TAG=[(spear,'槍の系統',True),(spear,'槍の系統',True),(sq(rare),'レア',False),(sq(shield),'盾と組む',False)]
hov=1; xs=[248,643,1039,1435]
for i,x in enumerate(xs):
    cx=330+i*420
    if i==hov: glow(im,(cx-205,190,cx+205,1010))
    g,t,_=TAG[i]; g=g.resize((72,72),Image.LANCZOS); ft=f(44,MIN); tw=tl(t,ft); x0=cx-(84+tw)/2
    im.alpha_composite(g,(int(x0),210)); sh(im,(x0+84,214),t,ft,GOLD if i==hov else W)
    c=A.crop((x,333,x+238,661)).resize((340,468),Image.LANCZOS); im.alpha_composite(c,(cx-170,340))
    sh(im,(cx,918),'詳しく ›',f(22,R),DIM,anchor='ma')
    band(im,cx,'これを加える',i==hov,170)
seps(im,[540,960,1380])
im.convert('RGB').save('/tmp/mk/promo/昇進_カードを選ぶ.png')

# ---- 2. 昇進した
im=base(); head(im,rightbig='昇進！')
glow(im,(560,190,1360,1010))
b=Image.open(IMG+'militia.png').convert('RGBA'); im.alpha_composite(b,(810,150))
sh(im,(1140,300),'「偉くなったら、',f(34,MIN)); sh(im,(1170,348),'取り分も増やせ」',f(34,MIN))
ft=f(52,MIN); w=tl('民兵',ft); sh(im,(960-w/2-60,516),'民兵',ft,GOLD); sh(im,(960+w/2-40,530),'★★',f(36),(230,230,240))
x=960-3*240/2+10
for n,t in [('hp','11 → 17'),('armor','7 → 9'),('wage','8 → 13')]:
    im.alpha_composite(ico(n,40),(int(x),604)); sh(im,(x+50,602),t,f(32)); x+=240
sh(im,(960,668),'カードが変わる',f(22,R),DIM,anchor='ma')
CB=[(440,'up','5 → 6'),(653,'new',''),(866,'new',''),(1079,'new',''),(1292,'up','8 → 9')]
for i,(x,k,t) in enumerate(CB):
    c=fixcard(B.crop((x,482,x+189,743))).resize((150,207),Image.LANCZOS); cx=960+(i-2)*166
    im.alpha_composite(c,(cx-75,708))
    sh(im,(cx,922),'新しく' if k=='new' else '強く '+t,f(22,R),GOLD if k=='new' else SOFT,anchor='ma')
band(im,960,'閉じる',False,230,960)
im.convert('RGB').save('/tmp/mk/promo/昇進した.png')

# ---- 3. 勝利
im=base(IMG+'backgrounds/bg_battle_undead_1.png',.34)
sh(im,(120,40),'勝利！',f(56,MIN),GOLD); sh(im,(1800,66),'1枚目　2戦目',f(26,R),DIM,anchor='ra')
d=ImageDraw.Draw(im); d.line((120,130,1800,130),fill=GOLD,width=2)
sh(im,(960,160),'団',f(22,R),DIM,anchor='ma')
M=[('ゲルト','spearman.png','4／3'),('コルネリウス','watchman.png','5／7'),('ニコ','hunter.png','2／3')]
for i,(n,p,m) in enumerate(M):
    cx=660+i*300; b=Image.open(IMG+p).convert('RGBA').resize((170,204),Image.LANCZOS); im.alpha_composite(b,(cx-85,196))
    sh(im,(cx,404),n,f(28),anchor='ma')
    w=tl(m,f(24)); gx=int(cx-(w+38)/2); im.alpha_composite(ico('merit',30),(gx,440)); sh(im,(gx+38,440),m,f(24))
    sh(im,(cx,476),'昇進できる',f(24),GOLD,anchor='ma')
seps(im,[810,1110],200,500)
sh(im,(960,540),'手に入れた物',f(22,R),DIM,anchor='ma')
R7=[('wage','＋60','契約金',W),('merit','3','配れる戦功',W),('wage','＋30','副葬品',W),
    ('items/rusted_axe.png','錆びた戦斧','装備　並',W),('black_feather','黒い羽根','仕込み　良品',(150,225,140)),
    ('old_charm','古い護符','仕込み　上質',(140,185,255)),('old_charm','古い護符','仕込み　上質',(140,185,255))]
for i,(ic,t,sub,col) in enumerate(R7):
    cx=300+i*220; im.alpha_composite(ico(ic,80),(cx-40,584))
    big=t.startswith('＋') or t.isdigit()
    sh(im,(cx,680),t,f(38 if big else 26),col,anchor='ma'); sh(im,(cx,730),sub,f(20,R),DIM,anchor='ma')
seps(im,[410+i*220 for i in range(6)],590,760)
w=tl('勲章　死霊祓い',f(30,MIN)); gx=int(960-(w+48)/2); im.alpha_composite(ico('ui/medal.png',40),(gx,800)); sh(im,(gx+48,802),'勲章　死霊祓い',f(30,MIN),GOLD)
sh(im,(960,850),'死霊術師を倒す',f(22,R),DIM,anchor='ma')
band(im,960,'野営へ',False,230)
sh(im,(1800,976),'戦闘の記録 ›',f(24,R),DIM,anchor='ra')
im.convert('RGB').save('/tmp/mk/promo/勝利.png')
