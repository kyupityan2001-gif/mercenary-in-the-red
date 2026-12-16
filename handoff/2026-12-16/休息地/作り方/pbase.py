from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageEnhance
U='/mnt/user-data/uploads/'
O=Image.open(U+'687f4779-image.png').convert('RGB')
IM='/tmp/dev/images/'
F='/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc'; R='/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc'
MIN='/tmp/dev/fonts/shipporimincho/ShipporiMincho-Bold.ttf'
def f(s,p=F): return ImageFont.truetype(p,s,index=0) if p!=MIN else ImageFont.truetype(p,s)
W=(240,234,220); GOLD=(226,184,84); DIM=(170,165,150); ORANGE=(236,140,60); RED=(225,85,75); INK=(22,18,16)
GRADE={'並':W,'上質':(120,170,240),'名品':(190,130,230)}
class P:
    pass
def make(SEL,BGP,dark=0.8,tabs=('酒場','店','治療','修練場','鍛冶屋'),top_title=None):
    p=P(); im=O.copy().convert('RGBA'); p.im=im
    X0,Y0,X1,Y1=152,180,1768,1032
    bg=Image.open(BGP).convert('RGBA'); bw=X1-X0; bh=int(bg.height*bw/bg.width); bg=bg.resize((bw,bh),Image.LANCZOS)
    bg=bg.crop((0,bh-(Y1-Y0),bw,bh))
    a=bg.getchannel('A'); bg=ImageEnhance.Brightness(bg.convert('RGB')).enhance(dark).convert('RGBA')
    im.paste(bg,(X0,Y0))
    d=ImageDraw.Draw(im); p.d=d
    # top bar: 緑肌 -> 帳簿
    d.rectangle((1180,128,1345,172),fill=(17,20,28))
    im.paste(Image.open(U+'f388e8aa-image.png').convert('RGB').crop((1397,364,1421,394)).resize((28,35)),(1200,134))
    d.text((1242,132),'帳簿',font=f(28,R),fill=(235,235,235))
    if top_title:
        d.rectangle((715,128,820,174),fill=(17,20,28)); d.text((725,132),top_title,font=f(30,R),fill=(235,235,235))
    def sh(xy,t,ft,fill=W,anchor='la'):
        x,y=xy; dd=ImageDraw.Draw(im)
        for ox,oy in ((2,2),(0,2),(2,0)): dd.text((x+ox,y+oy),t,font=ft,fill=(0,0,0,210),anchor=anchor)
        dd.text((x,y),t,font=ft,fill=fill,anchor=anchor)
        return dd.textlength(t,font=ft)
    p.sh=sh
    def icon(path,x,y,sz):
        m=Image.open(path).convert('RGBA').resize((sz,sz),Image.LANCZOS); im.alpha_composite(m,(int(x),int(y)))
    p.icon=icon
    # tabs
    x=250
    for t in tabs:
        sel=t==SEL
        w=sh((x,196),t,f(32),W if sel else DIM)
        if sel: ImageDraw.Draw(im).line((x-6,244,x+w+6,244),fill=GOLD,width=3)
        if t=='鍛冶屋': ImageDraw.Draw(im).ellipse((x+w+2,192,x+w+18,208),fill=(200,60,50))
        x+=w+60
    ImageDraw.Draw(im).line((240,250,1100,250),fill=(226,184,84,90),width=1)
    # supplies top-left
    IC=IM+'icons/'
    sup=[('bandage_roll',3),('fire_liquor',2),('flint',2),('grindstone',1),('fishing_net',1),('gambling_tiles',1)]
    xx=240; icon(IC+'big_pack.png',xx,262,42); xx+=58
    for n,c in sup:
        icon(IC+n+'.png',xx,264,38)
        if c>1: sh((xx+34,278),str(c),f(18),W)
        xx+=58
    # pouch top-right
    px0=1740-3*62
    sh((px0-96,206),'道具袋',f(22,R),DIM)
    for k,n in enumerate(['goblin_dart','firebrand',None]):
        bx=px0+k*62
        ImageDraw.Draw(im).rounded_rectangle((bx,196,bx+52,248),6,fill=(24,24,30,220),outline=GOLD if n else (80,80,95),width=2)
        if n: icon(IC+n+'.png',bx+6,202,40)
    COIN=Image.open(IC+'old_coin.png').convert('RGBA')
    def price(x,y,v,sz=24,col=W,anchor='l'):
        c=COIN.resize((sz,sz),Image.LANCZOS)
        ft=f(sz+2); w=ImageDraw.Draw(im).textlength(str(v),font=ft)
        if anchor=='m': x=x-(sz+6+w)/2
        im.alpha_composite(c,(int(x),int(y+4))); sh((x+sz+6,y-2),str(v),ft,col)
    p.price=price
    def band(x0,x1,y,label):
        dd=ImageDraw.Draw(im); dd.line((x0,y,x1,y),fill=GOLD,width=2); dd.line((x0,y+66,x1,y+66),fill=GOLD,width=2)
        sh(((x0+x1)//2,y+8),label,f(36),W,anchor='ma')
    p.band=band
    def back(): band(1340,1740,950,'戻る')
    p.back=back
    def glow(box,col=(255,200,90,140),r=16):
        gl=Image.new('RGBA',im.size,(0,0,0,0)); g=ImageDraw.Draw(gl); g.rounded_rectangle(box,30,fill=col); im.alpha_composite(gl.filter(ImageFilter.GaussianBlur(r)))
    p.glow=glow
    return p
