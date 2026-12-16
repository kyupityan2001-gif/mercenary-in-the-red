import sys; sys.path.insert(0,'/tmp/epic'); from common import *
VB=(-150,-120,700,910); CW,CH=1000,1300
WS="#e8d0b6"; HAIR="#c8c4be"
ch=(
 '<path d="M20 790 C20 560 60 330 140 262 C170 250 230 250 260 262 C340 330 380 560 380 790 Z" fill="#3e3834"/>'
 '<path d="M80 300 C130 270 270 270 320 300 L330 350 C270 320 130 320 70 350 Z" fill="#5a524a"/>'
 '<path d="M-20 790 C10 620 40 460 80 340 L120 790 Z M420 790 C390 620 360 460 320 340 L280 790 Z" fill="#2e2a26"/>'
 '<path d="M150 262 L200 330 L250 262" fill="#d8cfc4"/>'
 '<g fill="#a89a8a" stroke-width="2"><path d="M188 238 l6 -5 6 5 -6 5z"/><path d="M200 248 l6 -5 6 5 -6 5z"/><path d="M210 234 l6 -5 6 5 -6 5z"/></g>'
 '<circle cx="300" cy="560" r="26" fill="'+WS+'"/><path d="M284 540 L276 524 M298 534 L296 516 M312 538 L318 522" stroke="#2a2420" stroke-width="5"/>'
 '<rect x="182" y="218" width="36" height="46" rx="6" fill="'+WS+'"/>'
 '<ellipse cx="200" cy="148" rx="76" ry="90" fill="'+WS+'"/>'
 '<path d="M108 160 C90 70 150 36 200 36 C250 36 310 70 292 160 C286 112 254 92 200 94 C146 92 114 112 108 160 Z" fill="'+HAIR+'"/>'
 '<path d="M110 150 C96 230 100 300 120 380 L150 300 C140 250 136 200 130 170 Z M290 150 C304 230 300 300 280 380 L250 300 C260 250 264 200 270 170 Z" fill="'+HAIR+'"/>'
 '<path d="M150 158 C158 146 182 146 190 158 C182 168 158 168 150 158 Z" fill="#ffb030"/><path d="M210 158 C218 146 242 146 250 158 C242 168 218 168 210 158 Z" fill="#ffb030"/>'
 '<rect x="168" y="147" width="4" height="22" fill="#241f1c" stroke="none"/><rect x="228" y="147" width="4" height="22" fill="#241f1c" stroke="none"/>'
 '<path d="M146 138 L188 146 M254 138 L212 146" stroke="#8a8680" stroke-width="6"/>'
 '<path d="M200 170 Q194 186 202 188" fill="none" stroke-width="4"/><path d="M186 210 Q200 204 214 210" fill="none" stroke-width="4"/>'
 '<g fill="#a89a8a" stroke-width="1.8"><path d="M136 186 l6 -5 6 5 -6 5z"/><path d="M144 198 l6 -5 6 5 -6 5z"/><path d="M256 190 l6 -5 6 5 -6 5z"/></g>'
)
# giant dragon head and wings silhouette behind (in its own big viewbox = card coords)
dr=('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1080 1440"><g stroke="none">'
 # wings
 '<path d="M540 640 C420 520 260 300 20 240 C110 330 140 380 150 440 C90 420 40 440 0 480 C120 500 180 540 220 600 C160 600 110 630 80 670 C220 660 340 690 470 760 Z" fill="#140c0a"/>'
 '<path d="M540 640 C660 520 820 300 1060 240 C970 330 940 380 930 440 C990 420 1040 440 1080 480 C960 500 900 540 860 600 C920 600 970 630 1000 670 C860 660 740 690 610 760 Z" fill="#140c0a"/>'
 # neck + head looking down
 '<path d="M400 900 C380 700 420 520 470 420 L610 420 C660 520 700 700 680 900 Z" fill="#140c0a"/>'
 '<path d="M360 300 C380 200 450 150 540 150 C630 150 700 200 720 300 C730 360 700 420 660 470 C640 560 600 640 540 660 C480 640 440 560 420 470 C380 420 350 360 360 300 Z" fill="#140c0a"/>'
 '<path d="M400 210 C360 140 330 90 300 40 C370 80 420 120 450 170 Z M680 210 C720 140 750 90 780 40 C710 80 660 120 630 170 Z" fill="#140c0a"/>'
 '<path d="M470 490 L520 560 L560 560 L610 490 Z" fill="#140c0a"/>'
 '</g></svg>')
eyes=('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1080 1440"><g stroke="none">'
 '<path d="M500 610 l8 22 8 -22z M564 610 l-8 22 -8 -22z" fill="#ffd9a0"/><ellipse cx="520" cy="590" rx="6" ry="4" fill="#ff8030"/><ellipse cx="560" cy="590" rx="6" ry="4" fill="#ff8030"/>'
 '<path d="M410 330 C440 300 490 300 500 330 C480 350 430 350 410 330 Z" fill="#ffc040"/><path d="M580 330 C590 300 640 300 670 330 C650 350 600 350 580 330 Z" fill="#ffc040"/>'
 '<rect x="451" y="308" width="8" height="40" fill="#2a0a00"/><rect x="621" y="308" width="8" height="40" fill="#2a0a00"/></g></svg>')
img=radial((200,80,20),(20,6,4),cy=H*0.55,r=1000)
img=add(img,rays((255,150,60),24,cy=H*0.3,alpha=55,seed=11))
D=raw(dr,W,H); E=raw(eyes,W,H)
img=add(img,glow(D,40,4,(255,110,30)))
img=add(img,D)
img=add(img,glow(E,30,4,(255,180,40)))
img=add(img,E)
# fire embers rising + flame tongues at bottom
fl=Image.new("RGBA",(W,H),(0,0,0,0)); fd=ImageDraw.Draw(fl); random.seed(4)
for i in range(26):
    x=random.uniform(0,W); h=random.uniform(150,420); w=random.uniform(50,110)
    fd.polygon([(x-w,H),(x+random.uniform(-30,30),H-h),(x+w,H)],fill=(255,random.randint(90,170),30,200))
fl=fl.filter(ImageFilter.GaussianBlur(14))
C=svg(ch,CW,CH,VB); c=Image.new("RGBA",(W,H),(0,0,0,0)); c.paste(C,((W-CW)//2,230),C)
img=add(img,fl)
img=add(img,glow(c,50,2,(255,140,40)))
img=add(img,c)
img=add(img,particles((255,170,60),140,seed=12,size=(3,8)))
img=add(img,vignette(170))
img=frame(img,"人の姿をした、最古の竜","ヴルム",accent=(240,170,90))
img.convert("RGB").save("/tmp/epic/wurm.png")
