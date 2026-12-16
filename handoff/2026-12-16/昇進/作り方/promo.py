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
bg=ImageEnhance.Brightness(bg).enhance(0.38).convert('RGBA'); im=bg
d=ImageDraw.Draw(im)
def sh(xy,t,ft,fill=W,anchor='la'):
    x,y=xy
    for ox,oy in ((2,2),(0,2),(2,0)): d.text((x+ox,y+oy),t,font=ft,fill=(0,0,0,210),anchor=anchor)
    d.text((x,y),t,font=ft,fill=fill,anchor=anchor); return d.textlength(t,font=ft)
def glow(box,col=(255,200,90,110),r=20):
    g=Image.new('RGBA',im.size,(0,0,0,0)); ImageDraw.Draw(g).rounded_rectangle(box,30,fill=col); im.alpha_composite(g.filter(ImageFilter.GaussianBlur(r)))
# title
w=sh((120,48),'コルネリウス',f(48,MIN),W)
sh((120+w+30,58),'★ → ★★',f(36),GOLD)
w2=d.textlength('★ → ★★',font=f(36))
sh((120+w+30+w2+30,62),'夜警 → 民兵',f(30,R),(200,195,185))
sh((1800,66),'1つ目の道　1 ／ 2',f(26,R),DIM,anchor='ra')
d.line((120,130,1800,130),fill=GOLD,width=2)
sh((1800,148),'デッキを見る ›',f(24,R),DIM,anchor='ra')
P=[('槍の道','敵を動かし、動かされた敵を突く。|2番目から届く。',['足払い','穂先で突く'],[('槍兵',3),('斧槍兵',4),('近衛兵',5)],(241,250),(257,368),(207,363,519)),
   ('旗の道','支え。旗を立てて、|団の全員を強くし続ける。',['号令','声を張る'],[('旗持ち',3),('軍旗兵',4),('旗頭',5)],(832,250),(848,959),(797,953,1109)),
   ('騎兵の道','後ろに控えて、前へ突っ込む。|進んだマスの数だけ強く突く。',['馬首を返す','駆け寄り突き'],[('軽槍兵',3),('突撃兵',4),('槍騎士',5)],(1398,250),(1439,1550),(1389,1545,1701))]
SC={3:(240,200,80),4:(140,220,200),5:(120,170,255)}
hov=1
for i,(nm,desc,cards,ranks,ic,cx_,bx) in enumerate(P):
    cx=360+i*600
    if i==hov: glow((cx-260,190,cx+260,1010),(255,200,90,40),40)
    icn=key(S.crop((ic[0]+6,ic[1]+6,ic[0]+68,ic[1]+68)).resize((80,80),Image.LANCZOS))
    tw=d.textlength(nm,font=f(52,MIN)); x0=cx-(90+tw)/2
    im.alpha_composite(icn,(int(x0),200)); sh((x0+92,204),nm,f(52,MIN),GOLD if i==hov else W)
    # desc wrap
    lines=desc.split('|')
    for k,l in enumerate(lines): sh((cx,306+k*38),l,f(26,R),W,anchor='ma')
    sh((cx,400),'攻撃の基本 2枚が変わる',f(22,R),DIM,anchor='ma')
    for k,x in enumerate(cx_):
        c=S.crop((x,529,x+100,666)).resize((150,206),Image.LANCZOS); px=cx-158+k*166
        im.alpha_composite(c,(px,438))
    for k,(rn,st) in enumerate(ranks):
        b=key(S.crop((bx[k]-78,676,bx[k]+78,815)).copy()); bxp=cx-240+k*160
        im.alpha_composite(b,(bxp,690))
        sh((bxp+78,832),rn,f(26),W,anchor='ma')
        sh((bxp+78,866),'★'*st,f(22),SC[st],anchor='ma')
        if k<2: sh((bxp+158,836),'›',f(26),DIM,anchor='ma')
    sh((cx,918),'詳しく ›',f(22,R),DIM,anchor='ma')
    d.line((cx-230,952,cx+230,952),fill=GOLD,width=2); d.line((cx-230,1018,cx+230,1018),fill=GOLD,width=2)
    sh((cx,960),nm+'を進む',f(36),GOLD if i==hov else W,anchor='ma')
sep=Image.new('RGBA',im.size,(0,0,0,0)); sd=ImageDraw.Draw(sep)
for x in (660,1260): sd.line((x,200,x,1010),fill=(226,184,84,110),width=2)
im.alpha_composite(sep)
im.convert('RGB').save('/tmp/mk/promo/昇進_道を選ぶ.png')
