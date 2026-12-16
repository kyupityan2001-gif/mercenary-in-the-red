# draws a new town background at 2560x1440
import sys; sys.path.insert(0,'/tmp/mk'); import props as PR
from PIL import Image, ImageDraw, ImageFilter, ImageEnhance
K=2560/1616  # screen->bg scale ; screen game area x152..1768, y180..1032 ; bg crop: bottom aligned
bg=Image.open('/tmp/dev/images/backgrounds/bg_town_1.png').convert('RGBA')
# erase near houses: rebuild from sky + distant silhouettes strip and cobbles
orig=bg.copy()
strip=orig.crop((860,0,1100,700))
for xx in range(0,2560,240): bg.paste(strip if (xx//240)%2==0 else strip.transpose(Image.FLIP_LEFT_RIGHT),(xx,0))
tw=orig.crop((1300,0,1500,600)); mk=Image.new('L',tw.size,0); ImageDraw.Draw(mk).rectangle((30,0,170,560),fill=255); mk=mk.filter(ImageFilter.GaussianBlur(14)); bg.paste(tw,(1180,0),mk)
cob=bg.crop((0,760,2560,1100)).resize((2560,740)); bg.paste(cob,(0,700))
INK=(22,18,16,255)
def S(v): return int(v*K)
def scr2bg(x,y):  # screen to bg
    bh=1440; crop_top=bh-int((1032-180)*K)
    return (int((x-152)*K), int((y-180)*K)+crop_top)
d=ImageDraw.Draw(bg)
def poly(pts,fill,w=6): d.polygon(pts,fill=fill); d.line(pts+[pts[0]],fill=INK,width=w,joint='curve')
def rect(b,fill,w=6): d.rectangle(b,fill=fill,outline=INK,width=w)
def house(cx,base,w,h,roof,wall=(214,198,160),lit=False,storeys=2,roofh=None):
    x0,x1=cx-w//2,cx+w//2; top=base-h; rh=roofh or int(w*0.42)
    rect((x0,top,x1,base),wall)
    d.rectangle((x1-int(w*0.22),top+6,x1-6,base-6),fill=tuple(int(c*0.82) for c in wall))
    # timbers
    for k in range(1,storeys): yy=top+h*k//storeys; d.line((x0,yy,x1,yy),fill=(70,50,34),width=10)
    for xx in (x0+w//3,x0+2*w//3): d.line((xx,top,xx,base),fill=(70,50,34),width=8)
    d.line((x0,top,x1,top),fill=INK,width=6)
    poly([(x0-30,top),(cx,top-rh),(x1+30,top)],roof)
    d.polygon([(cx,top-rh),(x1+30,top),(cx+int(w*0.15),top)],fill=tuple(int(c*0.8) for c in roof))
    d.line([(x0-30,top),(cx,top-rh),(x1+30,top)],fill=INK,width=7)
    win=(250,200,110) if lit else (60,54,48)
    for k in range(storeys):
        yy=top+h*k//storeys+h//(storeys*3)
        for xx in (x0+w//6,x1-w//6-60):
            if k==storeys-1 and abs(xx+30-cx)<90: continue
            rect((xx,yy,xx+60,yy+70),win,5); d.line((xx+30,yy,xx+30,yy+70),fill=INK,width=4); d.line((xx,yy+35,xx+60,yy+35),fill=INK,width=4)
    return x0,x1,top
G=scr2bg(0,770)[1]
# glow layer later
# 酒場 (left, big, lit)
x0,x1,top=house(S(330-152),G,S(300),S(330),(120,56,44),lit=True)
rect((S(330-152)-S(45),G-S(120),S(330-152)+S(45),G),(60,38,24)); d.ellipse((S(330-152)-S(45),G-S(160),S(330-152)+S(45),G-S(80)),fill=(60,38,24),outline=INK,width=6)
bg.alpha_composite(PR.barrel(S(55),S(70)),(S(330-152)+S(70),G-S(70)))
d=ImageDraw.Draw(bg)
# 治療 (white walls, blue-grey roof)
house(S(640-152),G,S(230),S(280),(78,88,110),wall=(226,222,208))
rect((S(640-152)-S(35),G-S(110),S(640-152)+S(35),G),(70,60,52))
for k in range(2): 
    px=S(640-152)+S(60)+k*S(40); d.ellipse((px,G-S(40),px+S(30),G),fill=(120,80,50),outline=INK,width=4); d.ellipse((px+S(2),G-S(62),px+S(28),G-S(34)),fill=(90,150,80),outline=INK,width=4)
# 店 (stall with awning, center-left)
cx=S(960-152); w=S(300)
rect((cx-w//2,G-S(110),cx+w//2,G),(120,84,52))
for i in range(6):
    xa=cx-w//2-S(20)+i*(w+S(40))//6; col=(160,40,40) if i%2==0 else (226,220,206)
    poly([(xa,G-S(230)),(xa+(w+S(40))//6,G-S(230)),(xa+(w+S(40))//6,G-S(180)),(xa,G-S(180))],col,4)
    d.pieslice((xa,G-S(205),xa+(w+S(40))//6,G-S(155)),0,180,fill=col,outline=INK,width=4)
for px in (cx-w//2+S(8),cx+w//2-S(14)): d.line((px,G-S(230),px,G),fill=INK,width=8)
for i,c in enumerate([(200,150,70),(150,170,80),(190,90,60),(210,190,120)]):
    gx=cx-w//2+S(40)+i*S(60); d.ellipse((gx,G-S(150),gx+S(46),G-S(110)),fill=c,outline=INK,width=4)
# 鍛冶屋 (dark wood, forge glow, chimney)
x0,x1,top=house(S(1290-152),G,S(260),S(260),(70,64,64),wall=(120,104,88),storeys=1)
d=ImageDraw.Draw(bg)
rect((x1-S(70),top-S(150),x1-S(30),top-S(40)),(110,100,96),5)
rect((S(1290-152)-S(80),G-S(150),S(1290-152)+S(80),G),(40,26,20))
fg=Image.new('RGBA',bg.size,(0,0,0,0)); fd=ImageDraw.Draw(fg); fd.ellipse((S(1290-152)-S(70),G-S(130),S(1290-152)+S(70),G-S(10)),fill=(255,130,40,200))
bg.alpha_composite(fg.filter(ImageFilter.GaussianBlur(S(18)))); d=ImageDraw.Draw(bg)
# 修練場 (fence + dummy + rack, small shed)
house(S(1640-152)+S(40),G-S(10),S(170),S(170),(110,70,48),storeys=1)
d=ImageDraw.Draw(bg)
fx0=S(1490-152); 
for i in range(7):
    px=fx0+i*S(40); d.rectangle((px,G-S(80),px+S(14),G),fill=(130,96,60),outline=INK,width=4)
d.rectangle((fx0-S(10),G-S(66),fx0+S(260),G-S(54)),fill=(130,96,60),outline=INK,width=4)
dx=S(1540-152); d.line((dx,G-S(170),dx,G),fill=(110,80,50),width=S(10)); d.line((dx-S(45),G-S(130),dx+S(45),G-S(130)),fill=(110,80,50),width=S(9))
d.ellipse((dx-S(30),G-S(175),dx+S(30),G-S(115)),fill=(196,168,110),outline=INK,width=5); d.ellipse((dx-S(36),G-S(120),dx+S(36),G-S(50)),fill=(196,168,110),outline=INK,width=5)
# darken a bit (dusk)
a=bg.getchannel('A'); bg=ImageEnhance.Brightness(bg.convert('RGB')).enhance(0.85).convert('RGBA')
# lit windows glow
gl=Image.new('RGBA',bg.size,(0,0,0,0)); gd=ImageDraw.Draw(gl); gd.ellipse((S(330-152)-S(220),G-S(380),S(330-152)+S(220),G+S(40)),fill=(255,190,90,60))
bg.alpha_composite(gl.filter(ImageFilter.GaussianBlur(S(40))))
bg.convert('RGB').save('/tmp/mk/bg_town_作り直し.png')
