from PIL import Image, ImageDraw, ImageFilter
INK=(22,18,16,255)
def _canvas(w,h): return Image.new('RGBA',(w*2,h*2),(0,0,0,0))
def tent(w,h,dim=1.0):
    S=2; im=_canvas(w,h+20); d=ImageDraw.Draw(im)
    def c(rgb): return tuple(int(v*dim) for v in rgb)+(255,)
    W,H=w*S,h*S; top=(W//2,30); bl=(20,H); br=(W-20,H)
    d.line((W//2,0,W//2,40),fill=c((90,66,40)),width=10)
    d.polygon([top,bl,(W//2,H)],fill=c((150,124,84)))
    d.polygon([top,(W//2,H),br],fill=c((112,90,62)))
    d.polygon([top,(W//2-W//7,H),(W//2+W//9,H)],fill=c((38,30,24)))
    d.polygon([top,(W//2+W//9,H),(W//2+W//5,H-8)],fill=c((170,142,98)))
    d.line([top,bl],fill=INK,width=9); d.line([top,br],fill=INK,width=9); d.line([bl,br],fill=INK,width=9)
    d.line([top,(W//2-W//7,H)],fill=INK,width=6); d.line([top,(W//2+W//5,H-8)],fill=INK,width=6)
    d.line((bl[0],H,bl[0]-50,H+30),fill=c((80,60,40)),width=8); d.line((br[0],H,br[0]+50,H+30),fill=c((80,60,40)),width=8)
    return im.resize((w,h+20),Image.LANCZOS)
def fire(w,h):
    S=2; im=_canvas(w,h); d=ImageDraw.Draw(im); W,H=w*S,h*S
    # logs
    d.line((W*0.18,H*0.9,W*0.82,H*0.7),fill=(96,62,36),width=int(W*0.09)); d.line((W*0.18,H*0.7,W*0.82,H*0.9),fill=(80,52,30),width=int(W*0.09))
    # flame
    cx=W/2
    outer=[(cx,H*0.02),(cx+W*0.2,H*0.35),(cx+W*0.28,H*0.62),(cx+W*0.18,H*0.82),(cx,H*0.86),(cx-W*0.18,H*0.82),(cx-W*0.28,H*0.6),(cx-W*0.14,H*0.42),(cx-W*0.06,H*0.3)]
    d.polygon(outer,fill=(206,96,40),outline=INK); d.line(outer+[outer[0]],fill=INK,width=8)
    inner=[(cx+W*0.02,H*0.3),(cx+W*0.14,H*0.6),(cx+W*0.08,H*0.8),(cx-W*0.08,H*0.8),(cx-W*0.14,H*0.62)]
    d.polygon(inner,fill=(240,170,66))
    core=[(cx,H*0.52),(cx+W*0.07,H*0.7),(cx,H*0.8),(cx-W*0.07,H*0.7)]
    d.polygon(core,fill=(252,226,150))
    # stones
    for i,x in enumerate([0.1,0.27,0.45,0.63,0.8]):
        sx=W*x; sy=H*0.9 if i%2==0 else H*0.88
        d.ellipse((sx-W*0.08,sy-H*0.05,sx+W*0.08,sy+H*0.06),fill=(98,96,100),outline=INK,width=6)
    return im.resize((w,h),Image.LANCZOS)
def glow(size,center,r,col=(255,150,60),a=110):
    g=Image.new('RGBA',(size[0]//4,size[1]//4),(0,0,0,0)); d=ImageDraw.Draw(g)
    cx,cy=center[0]//4,center[1]//4; rr=r//4
    d.ellipse((cx-rr,cy-rr*0.55,cx+rr,cy+rr*0.55),fill=col+(a,))
    return g.filter(ImageFilter.GaussianBlur(rr*0.45)).resize(size,Image.BILINEAR)
def barrel(w,h):
    S=2; im=_canvas(w,h); d=ImageDraw.Draw(im); W,H=w*S,h*S
    d.rounded_rectangle((8,14,W-8,H-6),24,fill=(110,74,44),outline=INK,width=8)
    d.rectangle((W*0.55,20,W-14,H-12),fill=(86,58,34))
    for y in (0.3,0.72): d.line((10,H*y,W-10,H*y),fill=(70,70,76),width=10)
    d.ellipse((8,4,W-8,34),fill=(132,92,56),outline=INK,width=7)
    return im.resize((w,h),Image.LANCZOS)
def logseat(w,h):
    S=2; im=_canvas(w,h); d=ImageDraw.Draw(im); W,H=w*S,h*S
    d.rounded_rectangle((H//2,6,W-6,H-6),H//2-6,fill=(100,66,38),outline=INK,width=7)
    d.ellipse((6,6,H,H-6),fill=(170,124,78),outline=INK,width=7)
    d.ellipse((H*0.35,H*0.35,H*0.65,H*0.65),outline=(120,84,50),width=5)
    return im.resize((w,h),Image.LANCZOS)
