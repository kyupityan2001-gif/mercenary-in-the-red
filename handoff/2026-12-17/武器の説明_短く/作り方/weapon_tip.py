import sys; sys.path.insert(0,'/tmp/mk')
from pbase import f
from PIL import Image, ImageDraw
S=Image.open('/mnt/user-data/uploads/f157c53e-image.png').convert('RGB')
def make(kw_hover, out):
    im=S.copy(); d=ImageDraw.Draw(im)
    px=im.load()
    for x in range(470,1260):
        a=S.getpixel((x,736)); b=S.getpixel((x,925))
        for y in range(737,925):
            t=(y-736)/189; px[x,y]=tuple(int(a[i]*(1-t)+b[i]*t) for i in range(3))
    for x in range(424,470):
        a=S.getpixel((x,760)); b=S.getpixel((x,925))
        for y in range(823,925):
            t=(y-760)/165; px[x,y]=tuple(int(a[i]*(1-t)+b[i]*t) for i in range(3))
    im.paste(S.crop((622,925,640,1032)).resize((18,189)),(622,736))
    im.paste(S.crop((620,736,700,792)),(620,736))
    d.rectangle((424,818,472,826),fill=S.getpixel((410,832)))
    # list row: right part was cut "［盾］ ダメージ…"
    d.rectangle((300,774,466,819),fill=S.getpixel((300,796)))
    d.text((322,782),'［盾］ 斧 ＋1',font=f(26,'/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc'),fill=(190,190,190))
    # new tooltip
    x0,y0=432,838; t1='【斧】'; t2=' ダメージ ＋1'; ft=f(34)
    w=d.textlength(t1+t2,font=ft)
    d.rounded_rectangle((x0,y0,x0+w+40,y0+64),6,fill=(13,14,20),outline=(201,171,84),width=3)
    d.text((x0+20,y0+10),t1,font=ft,fill=(250,200,70)); d.text((x0+20+d.textlength(t1,font=ft),y0+10),t2,font=ft,fill=(240,240,240))
    if kw_hover:
        kx=x0+20; tt='斧の得意：装甲かブロックが残る敵に ＋2'; ft2=f(28); w2=d.textlength(tt,font=ft2)
        d.rounded_rectangle((kx,y0-70,kx+w2+32,y0-14),6,fill=(13,14,20),outline=(201,171,84),width=2)
        d.text((kx+16,y0-62),tt,font=ft2,fill=(240,240,240))
        # cursor
        cx,cy=kx+60,y0+40
        d.polygon([(cx,cy),(cx,cy+30),(cx+8,cy+23),(cx+14,cy+36),(cx+19,cy+34),(cx+13,cy+21),(cx+23,cy+21)],fill=(255,255,255),outline=(0,0,0))
    im.save(out)
make(False,'/tmp/mk/promo_o/武器_説明_短く.png'); make(True,'/tmp/mk/promo_o/武器_説明_得意にカーソル.png')
