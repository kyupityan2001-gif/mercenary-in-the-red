import sys
from PIL import Image, ImageDraw, ImageFont, ImageEnhance, ImageFilter
SRC='/mnt/user-data/uploads/39425aa7-image.png'
B="/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc"; Rg="/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc"
def f(sz,b=True): return ImageFont.truetype(B if b else Rg,sz)
GOLD=(214,168,74); CREAM=(246,236,214)
base=Image.open(SRC).convert('RGBA').crop((151,121,1769,1032)); W,H=base.size
im=ImageEnhance.Brightness(base).enhance(.35).filter(ImageFilter.GaussianBlur(4)); d=ImageDraw.Draw(im,'RGBA')
px0,py0,px1,py1=60,40,W-60,H-40
d.rounded_rectangle((px0,py0,px1,py1),18,fill=(38,26,18,248),outline=GOLD+(255,),width=4)
d.text((px0+36,py0+22),"待機所",font=f(40),fill=(255,224,140))
d.text((px0+210,py0+36),"12 / 15人",font=f(26),fill=CREAM)
d.text((px0+360,py0+40),"戦役が始まったら、ここから連れていけます",font=f(20,False),fill=(200,185,160))
# sort tabs
tabs=[("★の高い順",True),("職ごと",False),("来た順",False)]
x=px1-560
d.text((x-90,py0+36),"並べ替え",font=f(20),fill=(200,185,160))
for t,on in tabs:
    w=d.textlength(t,font=f(22))+36
    d.rounded_rectangle((x,py0+28,x+w,py0+70),10,fill=(150,100,36,255) if on else (60,44,28,255),outline=GOLD+(255,),width=2)
    d.text((x+18,py0+35),t,font=f(22),fill=(255,246,220) if on else CREAM); x+=w+12
# job filter chips
jobs=["すべて","盾","槍","弓","斥候","技師","魔法"]; x=px0+36; y=py0+92
for i,j in enumerate(jobs):
    w=d.textlength(j,font=f(20))+30
    d.rounded_rectangle((x,y,x+w,y+36),18,fill=(90,66,36,255) if i==0 else (50,36,24,255),outline=(150,112,60,255),width=2)
    d.text((x+15,y+5),j,font=f(20),fill=CREAM); x+=w+10
roster=[("kasimir",5,"夜更かし伯爵カジミール","吸血鬼・斥候"),("irene",5,"「赤い風」のイレーネ","人間・槍"),("laszlo",4,"傷顔のラースロー","人間・槍"),("quiet",4,"無口なおじさん","人間・盾"),("zik",4,"すばしこいズィク","ゴブリン・斥候"),("timo",3,"ティーモ","人間・弓"),
        ("else",3,"エルゼ","人間・技師"),("klara",3,"クラーラ","人間・盾"),("gunter",2,"グンター","人間・盾"),("zaza",2,"ザザ","人間・斥候"),("ida",2,"イダ","人間・弓"),("pippin",1,"ピピン","人間・斥候")]
cols=6; cw=(px1-px0-72-(cols-1)*16)//cols; chh=300
edge={1:(120,92,58),2:(120,92,58),3:(200,206,214),4:(232,190,90),5:(255,214,110)}
fill={1:(64,48,32),2:(64,48,32),3:(70,62,56),4:(80,58,30),5:(96,34,26)}
import math
def star(cx,cy,R,col):
    r=R*.42; pts=[(cx+(R if j%2==0 else r)*math.sin(j*math.pi/5),cy-(R if j%2==0 else r)*math.cos(j*math.pi/5)) for j in range(10)]
    d.polygon(pts,fill=col,outline=(90,60,20,255))
for i,(k,st,n,sub) in enumerate(roster):
    cx=px0+36+(i%cols)*(cw+16); cy=py0+148+(i//cols)*(chh+16)
    sel=i==1
    d.rounded_rectangle((cx,cy,cx+cw,cy+chh),12,fill=fill[st]+(255,),outline=(255,240,180,255) if sel else edge[st]+(255,),width=5 if sel else 3)
    p=Image.open(f'/tmp/races/all/{k}.png').convert('RGBA'); p=p.resize((int(cw*.9),int(cw*.9*1.2)))
    im.alpha_composite(p,(cx+(cw-p.width)//2,cy+6)); d=ImageDraw.Draw(im,'RGBA')
    for s in range(st): star(cx+cw/2+(s-(st-1)/2)*24,cy+chh-74,10,(255,220,120,255) if st>=3 else (190,165,120,255))
    fn=f(18); 
    while d.textlength(n,font=fn)>cw-12: fn=f(fn.size-1)
    d.text((cx+(cw-d.textlength(n,font=fn))/2,cy+chh-58),n,font=fn,fill=CREAM)
    d.text((cx+(cw-d.textlength(sub,font=f(15,False)))/2,cy+chh-32),sub,font=f(15,False),fill=(200,185,160))
# empty slots note
d.text((px0+36,py1-46),"空き 3人ぶん　｜　能力の数値はまだ決めていないので表示しない",font=f(18,False),fill=(170,150,120))
d.rounded_rectangle((px1-170,py1-58,px1-30,py1-14),10,fill=(60,44,28,255),outline=GOLD+(255,),width=2); d.text((px1-128,py1-52),"戻る",font=f(24),fill=CREAM)
im.convert('RGB').save('/tmp/mock/3_待機所の画面.png'); im.resize((W//2,H//2)).convert('RGB').save('/tmp/mock/s3.png')
