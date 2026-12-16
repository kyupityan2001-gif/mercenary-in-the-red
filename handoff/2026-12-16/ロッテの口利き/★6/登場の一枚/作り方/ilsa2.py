import sys; sys.path.insert(0,'/tmp/epic'); from common import *
VB=(-150,-120,700,910); CW,CH=1000,1300
P="#efe2d2"; HAIR="#16161c"; G="#8ff0d8"
ch=(
 # floating hair behind
 '<path d="M110 160 C60 60 120 -40 200 -40 C280 -40 340 60 290 160 C340 220 380 300 360 380 C330 330 300 300 280 280 L120 280 C100 300 70 330 40 380 C20 300 60 220 110 160 Z" fill="'+HAIR+'"/>'
 # robe
 '<path d="M30 790 C30 560 60 330 140 262 C170 248 230 248 260 262 C340 330 370 560 370 790 Z" fill="#1e3434"/>'
 '<path d="M150 262 L200 340 L250 262" fill="#0e1c1c"/>'
 '<path d="M100 330 C80 500 90 640 110 790 M300 330 C320 500 310 640 290 790" fill="none" stroke="'+G+'" stroke-width="4"/>'
 '<path d="M200 340 L200 790" stroke="'+G+'" stroke-width="3"/>'
'<path d="M150 262 L120 360 L200 340 L280 360 L250 262" fill="#24403e"/>'
'<path d="M120 360 L200 340 L280 360" fill="none" stroke="'+G+'" stroke-width="3"/>'
'<path d="M92 380 l8 -8 8 8 -8 8z M300 380 l8 -8 8 8 -8 8z" fill="#2e5450" stroke="'+G+'" stroke-width="1.5"/>'
'<path d="M93 414 l8 -8 8 8 -8 8z M299 414 l8 -8 8 8 -8 8z" fill="#2e5450" stroke="'+G+'" stroke-width="1.5"/>'
'<path d="M94 448 l8 -8 8 8 -8 8z M298 448 l8 -8 8 8 -8 8z" fill="#2e5450" stroke="'+G+'" stroke-width="1.5"/>'
'<path d="M96 482 l8 -8 8 8 -8 8z M297 482 l8 -8 8 8 -8 8z" fill="#2e5450" stroke="'+G+'" stroke-width="1.5"/>'
'<path d="M97 516 l8 -8 8 8 -8 8z M296 516 l8 -8 8 8 -8 8z" fill="#2e5450" stroke="'+G+'" stroke-width="1.5"/>'
'<path d="M98 550 l8 -8 8 8 -8 8z M295 550 l8 -8 8 8 -8 8z" fill="#2e5450" stroke="'+G+'" stroke-width="1.5"/>'
'<path d="M99 584 l8 -8 8 8 -8 8z M294 584 l8 -8 8 8 -8 8z" fill="#2e5450" stroke="'+G+'" stroke-width="1.5"/>'
'<path d="M100 618 l8 -8 8 8 -8 8z M293 618 l8 -8 8 8 -8 8z" fill="#2e5450" stroke="'+G+'" stroke-width="1.5"/>'
'<path d="M102 652 l8 -8 8 8 -8 8z M292 652 l8 -8 8 8 -8 8z" fill="#2e5450" stroke="'+G+'" stroke-width="1.5"/>'
'<path d="M103 686 l8 -8 8 8 -8 8z M291 686 l8 -8 8 8 -8 8z" fill="#2e5450" stroke="'+G+'" stroke-width="1.5"/>'
'<path d="M104 720 l8 -8 8 8 -8 8z M290 720 l8 -8 8 8 -8 8z" fill="#2e5450" stroke="'+G+'" stroke-width="1.5"/>'
'<path d="M105 754 l8 -8 8 8 -8 8z M289 754 l8 -8 8 8 -8 8z" fill="#2e5450" stroke="'+G+'" stroke-width="1.5"/>'
'<path d="M70 520 C150 540 250 540 330 520 L334 556 C250 576 150 576 66 556 Z" fill="#1a2a2a"/>'
'<path d="M186 526 l14 18 -14 18 -14 -18z" fill="'+G+'"/>'
'<path d="M200 562 C196 600 190 640 186 690 M204 562 C210 610 214 650 220 700" fill="none" stroke="#1a2a2a" stroke-width="8"/>'
 # left gloved hand at chest
 '<path d="M100 330 C80 400 120 440 170 436 L176 408 C140 404 130 384 140 344 Z" fill="#1e3434"/>'
 '<path d="M140 400 L176 396 L178 420 L140 424 Z" fill="#2e5450" stroke-width="3"/><circle cx="184" cy="420" r="22" fill="#3a2a3a"/><path d="M176 410 L198 408 M176 420 L200 420 M178 430 L198 432" stroke="#5a4a5a" stroke-width="3"/>'
 # raised right arm and open palm
 '<path d="M296 320 C330 260 350 200 356 150 L392 160 C392 220 370 290 330 350 Z" fill="#1e3434"/>'
 '<path d="M350 150 C340 120 344 80 358 74 C360 56 374 54 378 70 C382 52 396 54 398 72 C404 60 418 64 414 84 C430 80 436 92 424 110 C416 130 404 150 392 160 Z" fill="'+P+'"/>'
 '<path d="M368 92 L370 74 M380 90 L384 64 M394 92 L400 70 M404 104 L416 88" stroke="#c8b8a4" stroke-width="2.5"/><path d="M340 158 L398 166" stroke="'+G+'" stroke-width="5"/>'
 '<g fill="'+G+'" stroke-width="1.8"><path d="M366 120 l6 -5 6 5 -6 5z"/><path d="M380 132 l6 -5 6 5 -6 5z"/><path d="M370 140 l6 -5 6 5 -6 5z"/><path d="M392 114 l6 -5 6 5 -6 5z"/><path d="M356 104 l6 -5 6 5 -6 5z"/></g>'
 # head
 '<rect x="182" y="218" width="36" height="46" rx="6" fill="'+P+'"/><ellipse cx="200" cy="150" rx="80" ry="88" fill="'+P+'"/>'
 '<path d="M120 150 C110 70 150 50 200 50 C250 50 290 70 280 150 C270 120 240 104 200 104 C160 104 130 120 120 150 Z" fill="'+HAIR+'"/>'
 '<path d="M150 76 C140 100 132 120 128 140 M176 64 C168 90 164 106 160 118 M250 76 C262 100 268 120 272 140 M224 64 C232 90 236 106 240 118" fill="none" stroke="#3a3a48" stroke-width="3"/><path d="M156 66 C180 56 220 56 244 66" fill="none" stroke="#4a4a5c" stroke-width="6"/>'
 '<path d="M60 200 C50 260 52 320 64 380 M340 200 C350 260 348 320 336 380 M84 180 C76 240 80 300 90 340 M316 180 C324 240 320 300 310 340" fill="none" stroke="#3a3a48" stroke-width="3"/>'
 '<path d="M140 70 L200 50 L260 70" fill="none" stroke="'+G+'" stroke-width="5"/><path d="M200 34 l12 16 -12 16 -12 -16z" fill="'+G+'"/>'
 '<g fill="'+G+'" stroke-width="1.5"><path d="M238 186 l6 -5 6 5 -6 5z"/><path d="M248 196 l6 -5 6 5 -6 5z"/><path d="M152 190 l5 -4 5 4 -5 4z"/></g>'
 '<path d="M150 158 C158 144 184 144 190 158 C184 170 158 170 150 158 Z" fill="#ffd860"/><path d="M210 158 C216 144 242 144 250 158 C242 170 216 170 210 158 Z" fill="#ffd860"/>'
 '<rect x="168" y="146" width="4" height="24" fill="#241f1c" stroke="none"/><rect x="228" y="146" width="4" height="24" fill="#241f1c" stroke="none"/>'
 '<path d="M146 138 L188 144 M254 138 L212 144" stroke="'+HAIR+'" stroke-width="5"/>'
 '<path d="M200 170 Q194 186 202 188" fill="none" stroke-width="4"/><path d="M188 206 Q200 214 212 206 Q200 210 188 206 Z" fill="#a04a5a" stroke-width="3"/>'
 '<path d="M148 154 L140 148 M152 150 L146 142 M252 154 L260 148 M248 150 L254 142" stroke-width="3"/>'
 '<path d="M120 172 L120 196" stroke="'+G+'" stroke-width="2"/><path d="M120 196 l6 8 -6 10 -6 -10z" fill="'+G+'" stroke-width="2"/><path d="M280 172 L280 196" stroke="'+G+'" stroke-width="2"/><path d="M280 196 l6 8 -6 10 -6 -10z" fill="'+G+'" stroke-width="2"/>'

)
# magic: rings + spiral around hand
fx=''
cx,cy=385,105
core=f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{VB[0]} {VB[1]} {VB[2]} {VB[3]}"><circle cx="{cx}" cy="{cy}" r="60" fill="#e8fff8" opacity=".45"/><circle cx="{cx}" cy="{cy}" r="30" fill="#ffffff" opacity=".7"/></svg>'
for r,o in [(80,1),(125,.85),(180,.65),(245,.45),(320,.3)]:
    fx+=f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="none" stroke="{G}" stroke-width="9" opacity="{o}"/>'
    for k in range(8):
        a=k*math.pi/4+r/50; x=cx+r*math.cos(a); y=cy+r*math.sin(a)
        fx+=f'<path d="M{x} {y-12} l8 12 -8 12 -8 -12z" fill="{G}" stroke="none" opacity="{o}"/>'
pts=' '.join(f'{cx+ (8+t*2.2)*math.cos(t/6):.1f},{cy+(8+t*2.2)*math.sin(t/6):.1f}' for t in range(0,140))
fx+=f'<polyline points="{pts}" fill="none" stroke="#e0fff6" stroke-width="5" opacity=".9"/>'
# wisps of life drifting
for i,(x,y) in enumerate([(-80,520),(-40,300),(480,520),(460,640),(-100,680),(40,60)]):
    fx+=f'<path d="M{x} {y} c20 -40 -20 -60 0 -100 c20 -40 -10 -60 10 -90" fill="none" stroke="{G}" stroke-width="5" opacity=".6"/>'
fxsvg=f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{VB[0]} {VB[1]} {VB[2]} {VB[3]}"><g stroke-linecap="round">{fx}</g></svg>'
img=radial((30,90,90),(4,10,16),cx=W*0.72,cy=H*0.22,r=1100)
img=add(img,rays((140,240,220),20,cx=W*0.74,cy=H*0.2,alpha=50,seed=7))
C=svg(ch,CW,CH,VB); FX=raw(fxsvg,CW,CH)
def place(L): c=Image.new("RGBA",(W,H),(0,0,0,0)); c.paste(L,((W-CW)//2,110),L); return c
EY=svg('<ellipse cx="170" cy="158" rx="22" ry="12" fill="#ffe070" stroke="none"/><ellipse cx="230" cy="158" rx="22" ry="12" fill="#ffe070" stroke="none"/>',CW,CH,VB)
CO=raw(core,CW,CH)
C,FX,EY,CO=place(C),place(FX),place(EY),place(CO)
img=add(img,glow(FX,50,4,(120,255,220)))
img=add(img,glow(C,60,2,(90,220,200)))
img=add(img,FX)
img=add(img,C)
img=add(img,glow(CO,40,3,(160,255,230)))
img=add(img,CO)

img=add(img,particles((160,255,230),110,seed=8,size=(3,9)))
img=add(img,vignette(190))
img=frame(img,"ほんものの魔法使い","「鱗の手」イルザ",accent=(150,230,210))
img.convert("RGB").save("/tmp/epic/ilsa2.png")
