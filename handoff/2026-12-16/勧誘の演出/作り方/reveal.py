import math, random, sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageEnhance
sys.path.insert(0,'/tmp/races'); 
SRC='/mnt/user-data/uploads/39425aa7-image.png'
B="/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc"; S="/usr/share/fonts/opentype/noto/NotoSerifCJK-Bold.ttc"
def f(sz,font=B): return ImageFont.truetype(font,sz)
base=Image.open(SRC).convert('RGBA').crop((151,121,1769,1032)); W,H=base.size
A='/tmp/races/all/'
def star(d,cx,cy,R,fill,outline=(90,60,20,255),w=3):
    r=R*.42; pts=[(cx+(R if j%2==0 else r)*math.sin(j*math.pi/5),cy-(R if j%2==0 else r)*math.cos(j*math.pi/5)) for j in range(10)]
    d.polygon(pts,fill=fill,outline=outline,width=w)
def glow(L,rad,col,k=2):
    a=L.split()[3]; g=Image.new('RGBA',L.size,col+(0,)); g.putalpha(a)
    s=g.resize((W//4,H//4)).filter(ImageFilter.GaussianBlur(rad/4)).resize((W,H)); out=Image.new('RGBA',(W,H))
    for _ in range(k): out=Image.alpha_composite(out,s)
    return out
def rays(cx,cy,col,n=20,alpha=60,seed=1):
    random.seed(seed); L=Image.new('RGBA',(W,H)); d=ImageDraw.Draw(L)
    for i in range(n):
        a=i/n*2*math.pi; w=random.uniform(.03,.07)
        d.polygon([(cx,cy),(cx+2000*math.cos(a-w),cy+2000*math.sin(a-w)),(cx+2000*math.cos(a+w),cy+2000*math.sin(a+w))],fill=col+(random.randint(alpha//2,alpha),))
    return L.filter(ImageFilter.GaussianBlur(5))
def particles(col,n,seed,size=(3,8),area=None):
    random.seed(seed); L=Image.new('RGBA',(W,H)); d=ImageDraw.Draw(L); x0,y0,x1,y1=area or (0,0,W,H)
    for _ in range(n):
        x=random.uniform(x0,x1); y=random.uniform(y0,y1); s=random.uniform(*size)
        d.polygon([(x,y-s*1.6),(x+s*.6,y),(x,y+s*1.6),(x-s*.6,y)],fill=col+(random.randint(150,255),))
    return Image.alpha_composite(L.filter(ImageFilter.GaussianBlur(3)),L)
def dialog(img,who,text,face=None):
    d=ImageDraw.Draw(img,'RGBA')
    d.rounded_rectangle((40,H-200,W-40,H-30),10,fill=(24,16,12,235),outline=(214,168,74,255),width=4)
    d.rectangle((68,H-222,190,H-186),fill=(200,150,50,255)); d.text((98,H-220),who,font=f(24),fill=(40,24,10))
    y=H-160
    for line in text.split('\n'): d.text((84,y),line,font=f(30),fill=(246,236,214)); y+=46
    if face:
        lf=Image.open(f'/tmp/lotte/lotte_{face}.png').convert('RGBA'); lf=lf.resize((int(lf.width*.34),int(lf.height*.34)))
        img.alpha_composite(lf,(W-lf.width-60,H-200-lf.height+30))
    return img
def frame_card(img,ch,stars,name,sub,style):
    # style: colors
    cw,chh=420,504; cx=(W-cw)//2-120; cy=70
    fr=Image.new('RGBA',(W,H)); d=ImageDraw.Draw(fr)
    d.rounded_rectangle((cx,cy,cx+cw,cy+chh),18,fill=style['card'],outline=style['edge'],width=style['ew'])
    img.alpha_composite(fr)
    if style.get('cardglow'): img.alpha_composite(glow(fr,style['cardglow'],style['edge'][:3],3)); img.alpha_composite(fr)
    p=Image.open(A+ch+'.png').convert('RGBA').resize((420,504)); img.alpha_composite(p,(cx,cy))
    d=ImageDraw.Draw(img,'RGBA')
    # stars
    st=Image.new('RGBA',(W,H)); sd=ImageDraw.Draw(st); R=style['sr']; gap=R*2.3
    x0=cx+cw/2-(stars-1)*gap/2
    for k in range(stars): star(sd,x0+k*gap,cy+chh+44,R,style['star'])
    if style.get('starglow'): img.alpha_composite(glow(st,style['starglow'],style['star'][:3],2))
    img.alpha_composite(st)
    d=ImageDraw.Draw(img,'RGBA')
    nx=cx+cw+50
    d.text((nx,cy+150),sub,font=f(28),fill=style['sub'])
    fn=f(style['nsz'],S); d.text((nx,cy+196),name,font=fn,fill=style['name'],stroke_width=style.get('nstroke',0),stroke_fill=(60,30,10))
    return img
def dim(b,k): return ImageEnhance.Brightness(b).enhance(k)
out={}; pre={}
# ★1-2
im=dim(base,.6).filter(ImageFilter.GaussianBlur(3))
im=frame_card(im,"pippin",1,"ピピン","人間・斥候",dict(card=(70,52,34,255),edge=(120,92,58,255),ew=5,sr=20,star=(176,150,110,255),sub=(200,185,160),name=(246,236,214),nsz=56))
d=ImageDraw.Draw(im,'RGBA')
for (x,y,r) in [(250,560,26),(290,575,18),(210,570,20)]: d.ellipse((x-r,y-r*.6,x+r,y+r*.6),fill=(200,190,170,120))
pre["★1と★2"]=im.copy(); out["★1と★2"]=dialog(im,"ロッテ","えっと……この子！\n逃げ足ならだれにも負けないって！","smile")
# ★3
im=dim(base,.5).filter(ImageFilter.GaussianBlur(4))
cg=Image.new('RGBA',(W,H)); ImageDraw.Draw(cg).ellipse((330-300,320-300,330+300,320+300),fill=(255,190,100,90)); im.alpha_composite(cg.filter(ImageFilter.GaussianBlur(60)))
im=frame_card(im,"timo",3,"ティーモ","人間・弓",dict(card=(70,62,56,255),edge=(200,206,214,255),ew=7,sr=26,star=(226,232,240,255),starglow=20,sub=(210,215,225),name=(250,250,255),nsz=60))
im.alpha_composite(particles((255,240,200),30,3,(3,6),(200,60,700,640)))
pre["★3"]=im.copy(); out["★3"]=dialog(im,"ロッテ","お、いい感じじゃない？\n山の猟師さんと、わんちゃん！","smile")
# ★4
im=dim(base,.42).filter(ImageFilter.GaussianBlur(5))
im.alpha_composite(rays(330,320,(255,220,140),18,55,4))
im=frame_card(im,"laszlo",4,"傷顔のラースロー","人間・槍",dict(card=(80,58,30,255),edge=(232,190,90,255),ew=9,cardglow=40,sr=32,star=(255,214,110,255),starglow=36,sub=(240,215,160),name=(255,232,160),nsz=62,nstroke=2))
d=ImageDraw.Draw(im,'RGBA'); random.seed(9)
for _ in range(26):
    x=random.uniform(80,W-80); y=random.uniform(40,H-260); r=random.uniform(8,14)
    d.ellipse((x-r,y-r*.5,x+r,y+r*.5),fill=(240,196,80,230),outline=(140,100,30,255),width=2)
pre["★4"]=im.copy(); out["★4"]=dialog(im,"ロッテ","ほらね！！\nわたしの目に狂いはないんだから！","proud")
# ★5
im=dim(base,.16).filter(ImageFilter.GaussianBlur(6))
# red velvet banners hanging behind
bn=Image.new('RGBA',(W,H)); bd=ImageDraw.Draw(bn)
for x in (90,1380):
    bd.polygon([(x,0),(x+150,0),(x+150,560),(x+75,610),(x,560)],fill=(130,20,28,235),outline=(220,170,70,255))
    bd.line((x+14,0,x+14,556),fill=(220,170,70,255),width=4); bd.line((x+136,0,x+136,556),fill=(220,170,70,255),width=4)
    star(bd,x+75,300,34,(240,200,90,255),(110,70,20,255),3)
im.alpha_composite(bn)
sp=Image.new('RGBA',(W,H)); ImageDraw.Draw(sp).polygon([(560,-20),(760,-20),(1080,700),(240,700)],fill=(255,236,190,95)); im.alpha_composite(sp.filter(ImageFilter.GaussianBlur(35)))
im.alpha_composite(rays(660,330,(255,200,90),30,95,5))
# big ornate card, centered
cw,chh=480,576; cx=(W-cw)//2; cy=30
fr=Image.new('RGBA',(W,H)); d=ImageDraw.Draw(fr)
d.rounded_rectangle((cx-14,cy-14,cx+cw+14,cy+chh+14),24,fill=(70,14,18,255),outline=(255,214,110,255),width=8)
d.rounded_rectangle((cx,cy,cx+cw,cy+chh),16,fill=(110,26,24,255),outline=(255,236,170,255),width=3)
for (x,y) in [(cx-14,cy-14),(cx+cw+14,cy-14),(cx-14,cy+chh+14),(cx+cw+14,cy+chh+14)]:
    d.polygon([(x,y-30),(x+30,y),(x,y+30),(x-30,y)],fill=(255,214,110,255),outline=(110,70,20,255)); d.ellipse((x-9,y-9,x+9,y+9),fill=(190,30,40,255),outline=(110,70,20,255),width=2)
for (x,y) in [(cx+cw//2,cy-14),(cx+cw//2,cy+chh+14)]:
    d.polygon([(x-44,y),(x,y-22),(x+44,y),(x,y+22)],fill=(255,214,110,255),outline=(110,70,20,255))
im.alpha_composite(glow(fr,90,(255,190,80),3)); im.alpha_composite(fr)
p=Image.open(A+'irene.png').convert('RGBA').resize((cw,chh)); im.alpha_composite(p,(cx,cy))
# laurel + stars under card
L=Image.new('RGBA',(W,H)); ld=ImageDraw.Draw(L); sy=cy+chh+62
for side in (-1,1):
    for i in range(7):
        x=W/2+side*(150+i*22); y=sy+4-i*6
        ld.ellipse((x-14,y-7,x+14,y+7),fill=(230,190,80,255),outline=(110,70,20,255),width=2)
for k in range(5): star(ld,W/2+(k-2)*58,sy,26,(255,230,130,255),(110,70,20,255),3)
im.alpha_composite(glow(L,40,(255,210,100),3)); im.alpha_composite(L)
# ribbon with title above
d=ImageDraw.Draw(im,'RGBA')
rx0,rx1,ry=cx-120,cx+cw+120,cy+chh-20
im.alpha_composite(particles((255,200,100),150,6,(3,9)))
pet=Image.new('RGBA',(W,H)); pd=ImageDraw.Draw(pet); random.seed(15)
for _ in range(40):
    x=random.uniform(0,W); y=random.uniform(0,H-240); r=random.uniform(6,11)
    pd.ellipse((x-r,y-r*.55,x+r,y+r*.55),fill=(200,30,50,220))
im.alpha_composite(pet)
d=ImageDraw.Draw(im,'RGBA')
d.polygon([(rx0-40,ry+10),(rx0,ry-6),(rx0,ry+56),(rx0-40,ry+40)],fill=(120,16,24,255)); d.polygon([(rx1+40,ry+10),(rx1,ry-6),(rx1,ry+56),(rx1+40,ry+40)],fill=(120,16,24,255))
d.rectangle((rx0,ry-6,rx1,ry+56),fill=(170,26,36,255),outline=(255,214,110,255),width=3)
t="「赤い風」のイレーネ"; fn=f(42,S); d.text((W/2-d.textlength(t,font=fn)/2,ry-2),t,font=fn,fill=(255,240,200),stroke_width=2,stroke_fill=(90,20,10))
t2="── 伝説の傭兵 ──"; d.text((W/2-d.textlength(t2,font=f(30,S))/2,cy+chh+100-10+0),"",font=f(10))
d.text((1170,40),"伝説の傭兵",font=f(40,S),fill=(255,226,150)); d.text((1170,96),"人間・槍",font=f(26),fill=(240,210,160))
pre["★5"]=im.copy(); out["★5"]=dialog(im,"ロッテ","う、うそ……本物だ……！\nおやじさん！ おやじさーん！！","surprised")
# ★6
im=Image.new('RGBA',(W,H),(6,6,10,255))
cr=dim(base,.25).filter(ImageFilter.GaussianBlur(2)); 
# cracked shards of the tavern
mask=Image.new('L',(W,H),0); md=ImageDraw.Draw(mask); random.seed(2)
for i in range(9):
    x=random.uniform(0,W); y=random.uniform(0,H); md.polygon([(x,y),(x+random.uniform(80,260),y+random.uniform(-60,60)),(x+random.uniform(-60,60),y+random.uniform(80,240))],fill=120)
im.paste(cr,(0,0),mask)
card=Image.open('/mnt/project-files/art/2026-12-16/ロッテの口利き/登場の一枚/★6_イルザ_登場_2.png').convert('RGBA')
card=card.resize((int(card.width*(H-230)/card.height),H-230))
cx=(W-card.width)//2; L=Image.new('RGBA',(W,H)); L.alpha_composite(card,(cx,14))
im.alpha_composite(glow(L,80,(140,255,220),3)); im.alpha_composite(L)
d=ImageDraw.Draw(im,'RGBA')
for k,(x,y) in enumerate([(120,140),(250,90),(1360,110),(1480,170),(1400,300),(160,300)]):
    d.line((x-40,y,x+40,y),fill=(150,255,220,140),width=2)
d.text((60,40),"？",font=f(120,S),fill=(150,255,220,200)); d.text((W-150,520),"？",font=f(90,S),fill=(150,255,220,160))
pre["★6"]=im.copy(); out["★6"]=dialog(im,"ロッテ","……え？\nわたし、こんな人……紹介したっけ……？","worried")

G={"★1と★2":("ピピン","よ、よろしく！\n危なくなったら、いちばんに逃げ道を教えるよ！","pippin"),
   "★3":("ティーモ","山の猟師、ティーモだ。こいつは相棒の犬。\n獲物の気配なら任せてくれ。","timo"),
   "★4":("ラースロー","闘技場仕込みの槍さばき、見せてやるよ！\n見物人が多いほど燃えるんだ。","laszlo"),
   "★5":("イレーネ","……イレーネ。\n走れる場所さえくれれば、騎兵はひとりも残さない。","irene"),
   "★6":("イルザ","……「鱗の手」と呼ばれている。\nあなたが呼んだんじゃない。わたしが来たの。",None)}
def greet(img,who,text,key):
    d=ImageDraw.Draw(img,'RGBA')
    d.rounded_rectangle((40,H-200,W-40,H-30),10,fill=(24,16,12,235),outline=(214,168,74,255),width=4)
    tw=d.textlength(who,font=f(24))+40
    d.rectangle((68,H-222,68+tw,H-186),fill=(120,150,190,255)); d.text((88,H-220),who,font=f(24),fill=(20,24,36))
    y=H-160
    for line in text.split('\n'): d.text((84,y),line,font=f(30),fill=(246,236,214)); y+=46
    return img
for k,(who,t,key) in G.items(): out[k+"_2あいさつ"]=greet(pre[k].copy(),who,t,key)
import os; os.makedirs('/tmp/mock/rev',exist_ok=True)
for k,v in out.items(): v.convert('RGB').save(f'/tmp/mock/rev/{k}_出た瞬間.png'); v.resize((W//2,H//2)).convert('RGB').save(f'/tmp/mock/rev/s_{k}.png')
