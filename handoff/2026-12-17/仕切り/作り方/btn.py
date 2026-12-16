import sys; sys.path.insert(0,'/tmp/mk')
from pbase import f
from PIL import Image, ImageDraw, ImageFilter
im=Image.open('/tmp/mk/sikiri/地図_仕切り.png').convert('RGBA')
px=im.load()
for x in range(1236,1765):
    c=px[x,882]
    for y in range(884,1032): px[x,y]=c
def btn(y0,y1,t,main):
    g=Image.new('RGBA',im.size); gd=ImageDraw.Draw(g)
    if main:
        gd.rounded_rectangle((1252,y0-6,1748,y1+6),12,fill=(255,190,70,90)); im.alpha_composite(g.filter(ImageFilter.GaussianBlur(10)))
    b=Image.new('RGBA',(490,y1-y0)); bd=ImageDraw.Draw(b)
    for y in range(y1-y0):
        k=y/(y1-y0)
        c=(int(178-60*k),int(130-45*k),int(50-18*k)) if main else (int(52-14*k),int(44-12*k),int(34-10*k))
        bd.line((0,y,490,y),fill=c+(255,))
    m=Image.new('L',b.size,0); ImageDraw.Draw(m).rounded_rectangle((0,0,489,y1-y0-1),8,fill=255)
    im.paste(b,(1255,y0),m)
    d=ImageDraw.Draw(im); d.rounded_rectangle((1255,y0,1744,y1),8,outline=(240,200,100) if main else (200,165,80),width=3 if main else 2)
    ft=f(44 if main else 38); cx=1500; cy=(y0+y1)//2
    d.text((cx+2,cy+3),t,font=ft,fill=(0,0,0,200),anchor='mm'); d.text((cx,cy),t,font=ft,fill=(255,248,230) if main else (230,225,210),anchor='mm')
btn(896,968,'ここへ向かう',True)
btn(982,1030,'休息地に戻る',False)
im.convert('RGB').save('/tmp/mk/sikiri/地図_ボタン強調.png')
