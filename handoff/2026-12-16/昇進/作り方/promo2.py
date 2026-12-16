import sys; sys.path.insert(0,'/tmp/mk')
from pbase import f,R,MIN,GOLD,W,DIM,IM,INK
from PIL import Image, ImageDraw, ImageFilter, ImageEnhance
S=Image.open('/mnt/user-data/uploads/a394f242-image.png').convert('RGBA')
def key(c,bg=(51,46,31),t=16):
    px=c.load()
    for y in range(c.height):
        for x in range(c.width):
            r,g,b,a=px[x,y]
            if abs(r-bg[0])<t and abs(g-bg[1])<t and abs(b-bg[2])<t: px[x,y]=(0,0,0,0)
    return c
bg=Image.open('/tmp/mk/bg_camp_焚き火.png').convert('RGB').resize((1920,1080))
im=ImageEnhance.Brightness(bg).enhance(0.62).convert('RGBA')
dk=Image.new('RGBA',im.size,(0,0,0,0)); dd=ImageDraw.Draw(dk)
for y in range(1080): dd.line((0,y,1920,y),fill=(8,6,6,int(120*(1-y/1080)+40)))
im.alpha_composite(dk)
def sh(xy,t,ft,fill=W,anchor='la'):
    x,y=xy; d=ImageDraw.Draw(im)
    for ox,oy in ((3,3),(0,3),(3,0)): d.text((x+ox,y+oy),t,font=ft,fill=(0,0,0,220),anchor=anchor)
    d.text((x,y),t,font=ft,fill=fill,anchor=anchor); return d.textlength(t,font=ft)
ICON={'槍の道':'path_spear','旗の道':'path_banner','騎兵の道':'path_lance'}
def sign(cx,y,text,hot):
    d=ImageDraw.Draw(im)
    d.line((cx-150,y-22,cx+150,y-22),fill=INK,width=8)
    for x in (cx-110,cx+110): d.line((x,y-22,x,y-4),fill=(70,60,50),width=4)
    d.rounded_rectangle((cx-185,y-6,cx+185,y+84),12,fill=(132,92,54) if hot else (112,78,46),outline=INK,width=5)
    d.rectangle((cx+135,y+2,cx+177,y+76),fill=(94,64,38) if not hot else (112,78,46))
    ft=f(50,MIN); tw=d.textlength(text,font=ft); ic=Image.open('/tmp/dev/images/icons/'+ICON[text]+'.png').convert('RGBA').resize((64,64),Image.LANCZOS)
    gx=int(cx-(tw+76)/2); im.alpha_composite(ic,(gx-4,y+7))
    sh((gx+72,y+10),text,ft,(255,236,190) if hot else W)
w=sh((90,40),'コルネリウス',f(44,MIN),W); sh((90+w+28,50),'★ → ★★',f(32),GOLD); sh((90+w+28+170,54),'夜警 → 民兵',f(28,R),(220,214,200))
P=[('槍の道',['敵を動かし、動かされた敵を突く。','2番目から届く。'],[('槍兵',3),('斧槍兵',4),('近衛兵',5)],(257,368),(207,363,519)),
   ('旗の道',['支え。旗を立てて、','団の全員を強くし続ける。'],[('旗持ち',3),('軍旗兵',4),('旗頭',5)],(848,959),(797,953,1109)),
   ('騎兵の道',['後ろに控えて、前へ突っ込む。','進んだマスの数だけ強く突く。'],[('軽槍兵',3),('突撃兵',4),('槍騎士',5)],(1439,1550),(1389,1545,1701))]
SC={3:(240,200,80),4:(140,220,200),5:(130,175,255)}
hov=1
for i,(nm,desc,ranks,cx_,bx) in enumerate(P):
    cx=360+i*600
    sign(cx,150,nm,i==hov)
    for k,l in enumerate(desc): sh((cx,262+k*38),l,f(26,R),W,anchor='ma')
    for k,x in enumerate(cx_):
        c=S.crop((x,529,x+100,666)).resize((150,206),Image.LANCZOS)
        r=c.rotate((-4,4)[k],resample=Image.BICUBIC,expand=True)
        s_=Image.new('RGBA',r.size,(0,0,0,0)); s_.paste((0,0,0,150),(0,0),r.getchannel('A')); px=cx-170+k*170
        im.alpha_composite(s_.filter(ImageFilter.GaussianBlur(5)),(px+5,356)); im.alpha_composite(r,(px,348))
    for k,(rn,st) in enumerate(ranks):
        b=key(S.crop((bx[k]-78,676,bx[k]+78,815)).copy()).resize((187,167),Image.LANCZOS); bxp=cx-280+k*186
        sd=Image.new('RGBA',im.size,(0,0,0,0)); ImageDraw.Draw(sd).ellipse((bxp+30,754,bxp+157,776),fill=(0,0,0,110)); im.alpha_composite(sd.filter(ImageFilter.GaussianBlur(4)))
        im.alpha_composite(b,(bxp,600))
        sh((bxp+93,782),'★'*st,f(22),SC[st],anchor='ma'); sh((bxp+93,810),rn,f(26),W,anchor='ma')
    d=ImageDraw.Draw(im); d.line((cx-200,930,cx+200,930),fill=GOLD,width=2); d.line((cx-200,996,cx+200,996),fill=GOLD,width=2)
    sh((cx,938),nm+'を進む',f(36),(255,220,140) if i==hov else W,anchor='ma')
im.convert('RGB').save('/tmp/mk/promo/昇進_道を選ぶ.png')
