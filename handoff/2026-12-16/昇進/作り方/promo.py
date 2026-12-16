import sys; sys.path.insert(0,'/tmp/mk')
from pbase import f,R,MIN,GOLD,W,DIM,IM
from PIL import Image, ImageDraw, ImageFilter, ImageEnhance
S=Image.open('/mnt/user-data/uploads/a394f242-image.png').convert('RGBA')
def key(c,bg=(51,46,31),t=16):
    px=c.load()
    for y in range(c.height):
        for x in range(c.width):
            r,g,b,a=px[x,y]
            if abs(r-bg[0])<t and abs(g-bg[1])<t and abs(b-bg[2])<t: px[x,y]=(0,0,0,0)
    return c
bg=Image.open(IM+'backgrounds/bg_interior.png').convert('RGB')
bg=bg.resize((1920,int(bg.height*1920/bg.width))).crop((0,0,1920,1080))
bg=ImageEnhance.Brightness(bg).enhance(0.55).convert('RGBA'); im=bg
import random
pap=Image.new('RGBA',(1760,1010),(214,196,156,255)); pd=ImageDraw.Draw(pap)
random.seed(3)
for _ in range(9000):
    x=random.randrange(1760); y=random.randrange(1010); c=random.randint(-14,8); pd.point((x,y),fill=(214+c,196+c,156+c))
pap=pap.filter(ImageFilter.GaussianBlur(0.8))
edge=Image.new('L',pap.size,0); ImageDraw.Draw(edge).rectangle((0,0,1759,1009),outline=255,width=26); edge=edge.filter(ImageFilter.GaussianBlur(22))
pap=Image.composite(Image.new('RGBA',pap.size,(170,140,98,255)),pap,edge)
ImageDraw.Draw(pap).rectangle((0,0,1759,1009),outline=(50,36,24),width=4)
shd=Image.new('RGBA',im.size,(0,0,0,0)); ImageDraw.Draw(shd).rectangle((88,38,1848,1048),fill=(0,0,0,170)); im.alpha_composite(shd.filter(ImageFilter.GaussianBlur(10)))
im.alpha_composite(pap,(80,28))
d=ImageDraw.Draw(im)
INK=(50,36,24); INK2=(110,88,62); RED=(150,40,30)
def sh(xy,t,ft,fill=None,anchor='la'):
    x,y=xy; d=ImageDraw.Draw(im)
    d.text((x,y),t,font=ft,fill=fill or INK,anchor=anchor); return d.textlength(t,font=ft)
def glow(box,col=(255,200,90,110),r=20):
    g=Image.new('RGBA',im.size,(0,0,0,0)); ImageDraw.Draw(g).rounded_rectangle(box,30,fill=col); im.alpha_composite(g.filter(ImageFilter.GaussianBlur(r)))
# title
d=ImageDraw.Draw(im)
w=sh((140,62),'コルネリウス',f(48,MIN),INK)
sh((140+w+30,72),'★ → ★★',f(36),(170,120,20))
w2=d.textlength('★ → ★★',font=f(36))
sh((140+w+30+w2+30,76),'夜警 → 民兵',f(30,R),INK2)
ImageDraw.Draw(im).line((140,144,1780,144),fill=INK,width=2)
P=[('槍の道','敵を動かし、動かされた敵を突く。|2番目から届く。',['足払い','穂先で突く'],[('槍兵',3),('斧槍兵',4),('近衛兵',5)],(241,250),(257,368),(207,363,519)),
   ('旗の道','支え。旗を立てて、|団の全員を強くし続ける。',['号令','声を張る'],[('旗持ち',3),('軍旗兵',4),('旗頭',5)],(832,250),(848,959),(797,953,1109)),
   ('騎兵の道','後ろに控えて、前へ突っ込む。|進んだマスの数だけ強く突く。',['馬首を返す','駆け寄り突き'],[('軽槍兵',3),('突撃兵',4),('槍騎士',5)],(1398,250),(1439,1550),(1389,1545,1701))]
SC={3:(170,120,20),4:(30,120,110),5:(40,70,160)}
hov=1
for i,(nm,desc,cards,ranks,ic,cx_,bx) in enumerate(P):
    cx=360+i*600
    icn=key(S.crop((ic[0]+6,ic[1]+6,ic[0]+68,ic[1]+68)).resize((80,80),Image.LANCZOS))
    sh((cx,204),nm,f(52,MIN),RED if i==hov else INK,anchor='ma')
    # desc wrap
    lines=desc.split('|')
    for k,l in enumerate(lines): sh((cx,296+k*38),l,f(26,R),INK,anchor='ma')
    for k,x in enumerate(cx_):
        c=S.crop((x,529,x+100,666)).resize((150,206),Image.LANCZOS); px=cx-158+k*166
        im.alpha_composite(c,(px,420))
    for k,(rn,st) in enumerate(ranks):
        b=key(S.crop((bx[k]-78,676,bx[k]+78,815)).copy()); bxp=cx-240+k*160
        im.alpha_composite(b,(bxp,690))
        sh((bxp+78,832),rn,f(26),INK,anchor='ma')
        sh((bxp+78,866),'★'*st,f(22),SC[st],anchor='ma')
    dd=ImageDraw.Draw(im); dd.line((cx-200,946,cx+200,946),fill=INK,width=2); dd.line((cx-200,1004,cx+200,1004),fill=INK,width=2)
    sh((cx,952),nm+'を進む',f(34),RED if i==hov else INK,anchor='ma')
sep=Image.new('RGBA',im.size,(0,0,0,0)); sd=ImageDraw.Draw(sep)
for x in (660,1260): sd.line((x,190,x,1000),fill=(50,36,24,140),width=2)
im.alpha_composite(sep)
im.convert('RGB').save('/tmp/mk/promo/昇進_道を選ぶ.png')
