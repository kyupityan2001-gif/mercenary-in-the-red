import sys; sys.path.insert(0,'/tmp/epic'); from common import *
VB=(-150,-120,700,910); CW,CH=1000,1300
WS="#e8d0b6"; HAIR="#c8c4be"
ch=(
 '<path d="M20 790 C20 560 60 330 140 262 C170 250 230 250 260 262 C340 330 380 560 380 790 Z" fill="#3e3834"/>'
 '<path d="M80 300 C130 270 270 270 320 300 L330 350 C270 320 130 320 70 350 Z" fill="#5a524a"/>'
 '<path d="M-20 790 C10 620 40 460 80 340 L120 790 Z M420 790 C390 620 360 460 320 340 L280 790 Z" fill="#2e2a26"/>'
 '<path d="M150 262 L200 330 L250 262" fill="#d8cfc4"/>'
'<path d="M70 330 L90 300 L104 326 L120 292 L136 322 L150 290 L166 318 L182 292 L200 320 L218 292 L234 318 L250 290 L264 322 L280 292 L296 326 L310 300 L330 330 C270 350 130 350 70 330 Z" fill="#7a6a5a"/>'
 '<path d="M120 400 C110 500 100 620 96 760 M280 400 C290 500 300 620 304 760 M160 560 C170 640 168 700 160 780 M240 560 C230 640 232 700 240 780" fill="none" stroke="#2a2420" stroke-width="3"/>'
 '<path d="M60 540 L340 540" stroke="#1a1614" stroke-width="20"/><path d="M178 524 C190 516 210 516 222 524 L226 556 C210 566 190 566 174 556 Z" fill="#b08a3a"/><path d="M190 534 C196 528 206 530 210 538 C204 544 196 546 190 534 Z" fill="#5a3a1a" stroke-width="2"/>'
 '<path d="M200 330 L200 380" stroke="#8a7a6a" stroke-width="3"/><path d="M192 380 L200 420 L208 380 Z" fill="#f0e6d0" stroke-width="3"/>'
 '<g fill="#a89a8a" stroke-width="2"><path d="M188 238 l6 -5 6 5 -6 5z"/><path d="M200 248 l6 -5 6 5 -6 5z"/><path d="M210 234 l6 -5 6 5 -6 5z"/></g>'
 '<circle cx="300" cy="560" r="26" fill="'+WS+'"/><path d="M284 540 L276 524 M298 534 L296 516 M312 538 L318 522" stroke="#2a2420" stroke-width="5"/>'
 '<rect x="182" y="218" width="36" height="46" rx="6" fill="'+WS+'"/>'
 '<ellipse cx="200" cy="148" rx="76" ry="90" fill="'+WS+'"/>'
 '<path d="M108 160 C90 70 150 36 200 36 C250 36 310 70 292 160 C286 112 254 92 200 94 C146 92 114 112 108 160 Z" fill="'+HAIR+'"/>'
 '<path d="M110 150 C96 230 100 300 120 380 L150 300 C140 250 136 200 130 170 Z M290 150 C304 230 300 300 280 380 L250 300 C260 250 264 200 270 170 Z" fill="'+HAIR+'"/>'
 '<path d="M140 60 C130 90 124 120 120 150 M170 46 C162 70 158 90 156 104 M230 46 C238 70 242 90 244 104 M260 60 C270 90 276 120 280 150 M120 200 C118 260 122 320 132 370 M280 200 C282 260 278 320 268 370" fill="none" stroke="#8e8a84" stroke-width="3"/>'
 '<g fill="#a89a8a" stroke-width="1.8"><path d="M262 170 l6 -5 6 5 -6 5z"/><path d="M268 184 l6 -5 6 5 -6 5z"/><path d="M126 176 l5 -4 5 4 -5 4z"/><path d="M180 228 l5 -4 5 4 -5 4z"/><path d="M216 226 l5 -4 5 4 -5 4z"/></g>'
 '<path d="M150 136 C160 132 178 132 188 138" fill="none" stroke="#7a766e" stroke-width="3"/>'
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
det=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1080 1440"><g fill="none" stroke="#c0501a" stroke-linecap="round">', '<path d="M540 640 Q800.0 400.0 1060 240" stroke-width="5" opacity=".75"/>', '<path d="M540 640 Q735.0 500.0 930 440" stroke-width="5" opacity=".75"/>', '<path d="M540 640 Q810.0 520.0 1080 480" stroke-width="5" opacity=".75"/>', '<path d="M540 640 Q700.0 580.0 860 600" stroke-width="5" opacity=".75"/>', '<path d="M540 640 Q770.0 615.0 1000 670" stroke-width="5" opacity=".75"/>', '<path d="M540 640 Q280.0 400.0 20 240" stroke-width="5" opacity=".75"/>', '<path d="M540 640 Q345.0 500.0 150 440" stroke-width="5" opacity=".75"/>', '<path d="M540 640 Q270.0 520.0 0 480" stroke-width="5" opacity=".75"/>', '<path d="M540 640 Q380.0 580.0 220 600" stroke-width="5" opacity=".75"/>', '<path d="M540 640 Q310.0 615.0 80 670" stroke-width="5" opacity=".75"/>', '<path d="M416 200 Q430 216 444 200" stroke-width="3" opacity=".7"/>', '<path d="M452 200 Q466 216 480 200" stroke-width="3" opacity=".7"/>', '<path d="M488 200 Q502 216 516 200" stroke-width="3" opacity=".7"/>', '<path d="M524 200 Q538 216 552 200" stroke-width="3" opacity=".7"/>', '<path d="M560 200 Q574 216 588 200" stroke-width="3" opacity=".7"/>', '<path d="M596 200 Q610 216 624 200" stroke-width="3" opacity=".7"/>', '<path d="M632 200 Q646 216 660 200" stroke-width="3" opacity=".7"/>', '<path d="M434 234 Q448 250 462 234" stroke-width="3" opacity=".7"/>', '<path d="M470 234 Q484 250 498 234" stroke-width="3" opacity=".7"/>', '<path d="M506 234 Q520 250 534 234" stroke-width="3" opacity=".7"/>', '<path d="M542 234 Q556 250 570 234" stroke-width="3" opacity=".7"/>', '<path d="M578 234 Q592 250 606 234" stroke-width="3" opacity=".7"/>', '<path d="M614 234 Q628 250 642 234" stroke-width="3" opacity=".7"/>', '<path d="M650 234 Q664 250 678 234" stroke-width="3" opacity=".7"/>', '<path d="M416 268 Q430 284 444 268" stroke-width="3" opacity=".7"/>', '<path d="M452 268 Q466 284 480 268" stroke-width="3" opacity=".7"/>', '<path d="M488 268 Q502 284 516 268" stroke-width="3" opacity=".7"/>', '<path d="M524 268 Q538 284 552 268" stroke-width="3" opacity=".7"/>', '<path d="M560 268 Q574 284 588 268" stroke-width="3" opacity=".7"/>', '<path d="M596 268 Q610 284 624 268" stroke-width="3" opacity=".7"/>', '<path d="M632 268 Q646 284 660 268" stroke-width="3" opacity=".7"/>', '<path d="M434 302 Q448 318 462 302" stroke-width="3" opacity=".7"/>', '<path d="M470 302 Q484 318 498 302" stroke-width="3" opacity=".7"/>', '<path d="M506 302 Q520 318 534 302" stroke-width="3" opacity=".7"/>', '<path d="M542 302 Q556 318 570 302" stroke-width="3" opacity=".7"/>', '<path d="M578 302 Q592 318 606 302" stroke-width="3" opacity=".7"/>', '<path d="M614 302 Q628 318 642 302" stroke-width="3" opacity=".7"/>', '<path d="M650 302 Q664 318 678 302" stroke-width="3" opacity=".7"/>', '<path d="M416 336 Q430 352 444 336" stroke-width="3" opacity=".7"/>', '<path d="M452 336 Q466 352 480 336" stroke-width="3" opacity=".7"/>', '<path d="M488 336 Q502 352 516 336" stroke-width="3" opacity=".7"/>', '<path d="M524 336 Q538 352 552 336" stroke-width="3" opacity=".7"/>', '<path d="M560 336 Q574 352 588 336" stroke-width="3" opacity=".7"/>', '<path d="M596 336 Q610 352 624 336" stroke-width="3" opacity=".7"/>', '<path d="M632 336 Q646 352 660 336" stroke-width="3" opacity=".7"/>', '<path d="M400 290 C430 270 480 272 505 300 M575 300 C600 272 650 270 680 290" stroke="#e06a20" stroke-width="6"/>', '<path d="M330 70 L360 100 M350 110 L380 135 M370 150 L400 170 M750 70 L720 100 M730 110 L700 135 M710 150 L680 170" stroke-width="4"/>', '<path d="M430 560 Q540 590 650 560" stroke-width="4" opacity=".6"/>', '<path d="M433 604 Q540 634 647 604" stroke-width="4" opacity=".6"/>', '<path d="M436 648 Q540 678 644 648" stroke-width="4" opacity=".6"/>', '<path d="M439 692 Q540 722 641 692" stroke-width="4" opacity=".6"/>', '<path d="M442 736 Q540 766 638 736" stroke-width="4" opacity=".6"/>', '<path d="M445 780 Q540 810 635 780" stroke-width="4" opacity=".6"/>', '<path d="M448 824 Q540 854 632 824" stroke-width="4" opacity=".6"/>', '<path d="M451 868 Q540 898 629 868" stroke-width="4" opacity=".6"/>', '</g></svg>']
img=radial((200,80,20),(20,6,4),cy=H*0.55,r=1000)
img=add(img,rays((255,150,60),24,cy=H*0.3,alpha=55,seed=11))
D=raw(dr,W,H); E=raw(eyes,W,H)
img=add(img,glow(D,40,4,(255,110,30)))
img=add(img,D)
DT=raw(''.join(det),W,H)
img=add(img,glow(DT,10,2,(255,120,40)))
img=add(img,DT)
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
img.convert("RGB").save("/tmp/epic/wurm2.png")
