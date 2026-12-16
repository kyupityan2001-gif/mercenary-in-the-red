import sys; sys.path.insert(0,'/tmp/mk')
from pbase import f,R,W,GOLD
from PIL import Image, ImageDraw
U='/mnt/user-data/uploads/'
def tl(d,t,ft): return d.textlength(t,font=ft)
# ---- カードを選ぶ
A=Image.open(U+'1028b54e-image.png').convert('RGBA'); src=A.copy(); d=ImageDraw.Draw(A)
BG=(31,33,43); Y=(250,200,70)
d.rectangle((0,20,1920,112),fill=BG); d.rectangle((0,118,1640,200),fill=BG)
x=120; ft=f(52)
for t,c in [('コルネリウス  ',Y),('★1 → ★2',Y),('　夜警 → 民兵',Y)]:
    d.text((x,30),t,font=ft,fill=c); x+=tl(d,t,ft)
d.text((1800,40),'2枚目のカード　2／2',font=f(40),fill=(235,235,235),anchor='ra')
ic=[src.crop((196,676,234,714)),src.crop((196,676,234,714)),src.crop((986,673,1028,715)),src.crop((1383,676,1415,708))]
tags=['槍の系統','槍の系統','レア','盾と組む']
for i in range(4):
    x0=179+i*396
    d.rectangle((x0+6,668,x0+368,866),fill=(51,46,31))
    g=ic[i].resize((44,44),Image.LANCZOS); ft=f(32); tw=tl(d,tags[i],ft); gx=int(x0+187-(tw+54)/2)
    A.alpha_composite(g,(gx,684)); d.text((gx+54,680),tags[i],font=ft,fill=Y)
    d.rectangle((x0+15,750,x0+359,846),fill=(30,30,32))
    d.text((x0+187,798),'これを加える',font=f(46),fill=(235,235,235),anchor='mm')
A.convert('RGB').save('/tmp/mk/promo_o/昇進_カードを選ぶ.png')
# ---- 昇進した
B=Image.open(U+'cd8fe8db-image.png').convert('RGBA'); d=ImageDraw.Draw(B)
d.rectangle((560,755,1360,815),fill=BG)
for cx,t in [(534,'5 → 6'),(1386,'8 → 9')]:
    d.text((cx,772),t,font=f(34),fill=(90,210,110),anchor='mt')
B.convert('RGB').save('/tmp/mk/promo_o/昇進した.png')
# ---- 勝利
V=Image.open(U+'01eb6692-image.png').convert('RGBA'); d=ImageDraw.Draw(V)
items=[(4,'錆びた戦斧','（並）',(235,235,235)),(5,'黒い羽根','（良品）',(110,220,120)),(6,'古い護符','（上質）',(110,170,250)),(7,'古い護符','（上質）',(110,170,250))]
for k,n,q,c in items:
    x0=265+(k-1)*201; cx=x0+93
    fill=V.getpixel((x0+20,620))
    d.rectangle((x0+8,578,x0+178,648),fill=fill)
    d.text((cx,578),n,font=f(30),fill=c,anchor='mt'); d.text((cx,616),q,font=f(24),fill=c,anchor='mt')
fill=V.getpixel((240,770)); d.rectangle((240,740,1700,800),fill=fill)
d.text((960,748),'仕込みを3つ手に入れた（黒い羽根・古い護符×2）',font=f(32),fill=(235,235,235),anchor='mt')
V.convert('RGB').save('/tmp/mk/promo_o/勝利.png')
