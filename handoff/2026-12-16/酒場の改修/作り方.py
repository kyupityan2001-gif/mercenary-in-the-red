from PIL import Image, ImageDraw, ImageFont, ImageFilter
SRC='/mnt/user-data/uploads/39425aa7-image.png'
B="/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc"; R="/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc"
GOLD=(214,168,74); CREAM=(246,236,214)
def f(sz,b=True): return ImageFont.truetype(B if b else R,sz)
base=Image.open(SRC).convert('RGBA').crop((151,121,1769,1032))  # game area only
W,H=base.size
# ---- 1: menu with new button
m=base.copy(); d=ImageDraw.Draw(m,'RGBA')
x0,x1=1327-151,1740-151
top=470-121
# cover old rows area
strip=m.crop((x0,top,x1,top+60))
ov=Image.new('RGBA',(x1-x0,4*71+10),(0,0,0,0))
bg=m.crop((x0,top,x1,top+4*71+10)).filter(ImageFilter.GaussianBlur(14))
m.paste(bg,(x0,top))
d=ImageDraw.Draw(m,'RGBA')
rows=["掲示板","酒場の賭け試合","酒場の改修","砦へ"]
for i,t in enumerate(rows):
    y=top+i*71
    hl= t=="酒場の改修"
    d.rectangle((x0,y,x1,y+60),fill=(60,40,22,215) if hl else (30,20,14,150))
    d.line((x0,y,x1,y),fill=GOLD+(255,),width=2); d.line((x0,y+60,x1,y+60),fill=GOLD+(255,),width=2)
    ft=f(22); w=d.textlength(t,font=ft); d.text((x0+(x1-x0-w)/2,y+16),t,font=ft,fill=(255,224,140) if hl else CREAM)
    if hl:
        d.text((x1-60,y+12),"NEW",font=f(16),fill=(255,120,90))
m.convert('RGB').save('/tmp/mock/1_施設タブに酒場の改修.png')
# ---- 2: renovation panel
p=base.copy(); dark=Image.new('RGBA',(W,H),(0,0,0,150)); p=Image.alpha_composite(p,dark); d=ImageDraw.Draw(p,'RGBA')
px0,py0,px1,py1=210,70,W-210,H-60
d.rounded_rectangle((px0,py0,px1,py1),18,fill=(38,26,18,245),outline=GOLD+(255,),width=4)
d.rounded_rectangle((px0+10,py0+10,px1-10,py1-10),12,outline=(120,90,50,255),width=2)
d.text((px0+40,py0+28),"酒場の改修",font=f(38),fill=(255,224,140))
d.text((px1-330,py0+36),"所持金 1610",font=f(28),fill=GOLD)
d.text((px0+42,py0+86),"お金を払って、酒場の設備を広げます。",font=f(20,False),fill=(220,205,180))
cards=[("金庫","持てるお金の上限",["Lv1  1,000金","Lv2  2,500金","Lv3  6,000金"],0,"300金","（金額は案）"),
       ("待機所","勧誘した傭兵を置いておける数",["Lv1  5人","Lv2  10人","Lv3  15人"],0,"50金","")]
cw=(px1-px0-120)//2
for i,(name,desc,levels,cur,cost,note) in enumerate(cards):
    cx=px0+40+i*(cw+40); cy=py0+140; ch=py1-cy-40
    d.rounded_rectangle((cx,cy,cx+cw,cy+ch),12,fill=(56,40,26,255),outline=(150,112,60,255),width=3)
    d.text((cx+28,cy+20),name,font=f(34),fill=CREAM)
    d.text((cx+28,cy+70),desc,font=f(20,False),fill=(210,195,170))
    for j,lv in enumerate(levels):
        y=cy+120+j*52; on=j==cur; nxt=j==cur+1
        d.rounded_rectangle((cx+28,y,cx+cw-28,y+42),8,fill=(90,66,36,255) if on else ((70,52,30,255) if nxt else (46,34,22,255)),outline=GOLD+(255,) if on else (110,84,50,255),width=2)
        d.text((cx+44,y+7),lv,font=f(22),fill=(255,224,140) if on else ((240,228,205) if nxt else (150,135,115)))
        tag="いまここ" if on else ("次" if nxt else "")
        if tag: d.text((cx+cw-44-d.textlength(tag,font=f(18)),y+10),tag,font=f(18),fill=(255,224,140) if on else (200,185,160))
    d.text((cx+28,cy+290),"ベータ版はLv3まで",font=f(17,False),fill=(170,150,120))
    by=cy+ch-80
    d.rounded_rectangle((cx+28,by,cx+cw-28,by+56),10,fill=(150,100,36,255),outline=(255,214,120,255),width=3)
    t=f"広げる　{cost}"; w=d.textlength(t,font=f(26)); d.text((cx+(cw-w)/2,by+10),t,font=f(26),fill=(255,246,220))
    if note: d.text((cx+cw-28-d.textlength(note,font=f(16,False)),by-26),note,font=f(16,False),fill=(170,150,120))
d.rounded_rectangle((px1-170,py1-6-0,px1-30,py1+40),10,fill=(60,44,28,255),outline=GOLD+(255,),width=2)
d.text((px1-128,py1+2),"戻る",font=f(24),fill=CREAM)
p.convert('RGB').save('/tmp/mock/2_酒場の改修の画面.png')
