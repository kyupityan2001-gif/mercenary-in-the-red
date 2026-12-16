import sys; sys.path.insert(0,'/tmp/epic'); from common import *
VB=(-150,-120,700,910); CW,CH=1000,1300
SK="#e8b48e"; HAIR="#f4f1ea"
ch=(
 # coat tails flaring
 '<path d="M60 470 C0 560 -70 640 -130 700 L90 790 Z" fill="#5a2e22"/>'
 '<path d="M340 470 C400 560 470 640 530 690 L310 790 Z" fill="#5a2e22"/>'
 '<path d="M40 790 C30 600 50 330 140 262 C170 252 230 252 260 262 C350 330 370 600 360 790 Z" fill="#7a4a3a"/>'
 '<path d="M60 560 L340 560" stroke="#3a2a1e" stroke-width="14"/><rect x="180" y="546" width="40" height="28" rx="4" fill="#c9a040"/>'
 '<path d="M150 262 L200 330 L250 262" fill="#efe6d2"/>'
 '<path d="M100 330 L300 300" stroke="#3a2a1e" stroke-width="10"/>'
 '<rect x="96" y="420" width="44" height="40" rx="4" fill="#5a6a3a" transform="rotate(-8 118 440)"/>'
 # sword blade diagonal (behind hands), long
 '<path d="M236 372 L-60 -60 L-40 -78 L262 350 Z" fill="#eef2f6"/>'
 '<path d="M248 360 L-52 -70" stroke="#b8c4d0" stroke-width="3"/>'
 '<path d="M206 394 L292 332" stroke="#c9a040" stroke-width="16"/>'
 '<path d="M206 394 L292 332" stroke-width="0"/>'
 # arms to hilt
 '<path d="M90 320 C70 380 120 430 220 410 L230 380 C160 392 130 370 140 330 Z" fill="#7a4a3a"/>'
 '<path d="M310 320 C340 370 320 420 270 430 L258 404 C290 396 296 370 286 336 Z" fill="#7a4a3a"/>'
 '<path d="M246 386 L300 450" stroke="#3a2a1e" stroke-width="14"/><circle cx="304" cy="456" r="11" fill="#d1a23a"/>'
 '<circle cx="232" cy="398" r="22" fill="'+SK+'"/><circle cx="270" cy="420" r="22" fill="'+SK+'"/>'
 # unravelling cloth
 '<path d="M150 230 C120 160 60 140 0 160 C40 170 70 190 90 230 C50 220 20 236 -10 260 C50 260 100 260 140 250 Z" fill="#d8c79a"/>'
 # neck/head
 '<rect x="176" y="222" width="48" height="48" rx="10" fill="'+SK+'"/>'
 '<ellipse cx="200" cy="150" rx="84" ry="88" fill="'+SK+'"/>'
 '<ellipse cx="116" cy="160" rx="13" ry="18" fill="'+SK+'"/><ellipse cx="284" cy="160" rx="13" ry="18" fill="'+SK+'"/>'
 # windswept hair
 '<path d="M112 148 C90 120 96 70 132 54 C150 22 196 18 214 34 C240 14 300 28 318 60 C350 66 380 90 392 120 C360 108 330 110 300 120 C304 130 300 140 290 150 C282 116 258 98 200 100 C142 98 118 116 112 148 Z" fill="'+HAIR+'"/>'
 '<path d="M300 90 C340 84 370 96 390 118 M290 70 C330 56 366 64 384 80" fill="none" stroke="'+HAIR+'" stroke-width="10"/>'
 # fierce eyes
 '<path d="M152 156 C160 146 178 144 188 152 C180 160 162 162 152 156 Z" fill="#fff8e0"/><path d="M212 152 C222 144 240 146 248 156 C238 162 220 160 212 152 Z" fill="#fff8e0"/>'
 '<circle cx="172" cy="153" r="6" fill="#c98a20" stroke-width="2"/><circle cx="230" cy="153" r="6" fill="#c98a20" stroke-width="2"/>'
 '<path d="M140 136 L190 146 M260 136 L210 146" stroke="'+HAIR+'" stroke-width="11"/>'
 '<path d="M150 120 L168 146" stroke="#b5735a" stroke-width="3"/>'
 '<ellipse cx="200" cy="180" rx="15" ry="12" fill="#d98a6a"/>'
 # beard blown
 '<path d="M118 188 C118 258 150 300 196 312 C230 318 270 300 300 290 C320 300 346 300 360 292 C330 280 300 250 282 190 C262 212 236 206 200 206 C164 206 138 212 118 188 Z" fill="'+HAIR+'"/>'
 '<path d="M182 220 Q200 228 218 218" fill="none" stroke-width="5"/>'
)
fx=(
 # slash arcs
 '<path d="M-120 420 C40 180 300 40 560 60 C320 90 90 230 -100 440 Z" fill="#fff6d8" stroke="none" opacity=".95"/>'
 '<path d="M-60 620 C120 520 360 470 560 500 C360 510 140 560 -50 640 Z" fill="#fff6d8" stroke="none" opacity=".8"/>'
 '<path d="M480 -80 C420 100 380 220 300 330 C370 210 410 90 450 -90 Z" fill="#fff6d8" stroke="none" opacity=".7"/>'
)
def arrow_half(x,y,ang,tip):
    s=f'<g transform="translate({x} {y}) rotate({ang})"><path d="M0 0 L90 0" stroke="#6b4a2a" stroke-width="6"/>'
    s+= '<path d="M90 0 L110 -9 L110 9 Z" fill="#9aa0a7" stroke-width="3"/></g>' if tip else '<path d="M0 0 L-20 -12 L-6 0 L-20 12 Z" fill="#e8e0d0" stroke-width="3"/><path d="M8 0 L-12 -12 L2 0 L-12 12 Z" fill="#b5463a" stroke-width="3"/></g>'
    return s
arrows=''.join(arrow_half(x,y,a,t) for x,y,a,t in [(-110,80,30,1),(-60,40,-160,0),(420,160,140,1),(470,230,-20,0),(-130,300,60,0),(-90,250,10,1),(450,420,200,1),(500,360,-60,0),(380,-40,110,0),(330,-60,80,1),(-20,-40,-30,1),(40,-90,150,0)])
fxsvg=f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{VB[0]} {VB[1]} {VB[2]} {VB[3]}"><g stroke="{INK}" stroke-width="5" stroke-linecap="round" stroke-linejoin="round">{fx}</g></svg>'
arsvg=f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{VB[0]} {VB[1]} {VB[2]} {VB[3]}"><g stroke="{INK}" stroke-width="5" stroke-linecap="round" stroke-linejoin="round">{arrows}</g></svg>'
img=radial((150,70,30),(14,8,10),r=950)
img=add(img,rays((255,200,120),22,alpha=60,seed=3))
C=svg(ch,CW,CH,VB); FX=raw(fxsvg,CW,CH); AR=raw(arsvg,CW,CH)
def place(L): 
    c=Image.new("RGBA",(W,H),(0,0,0,0)); c.paste(L,((W-CW)//2,110),L); return c
C,FX,AR=place(C),place(FX),place(AR)
img=add(img,glow(C,60,3,(255,170,80)))
img=add(img,glow(FX,40,3,(255,220,140)))
img=add(img,FX)
img=add(img,AR)
img=add(img,C)
img=add(img,particles((255,210,120),90,seed=5))
img=add(img,vignette(180))
img=frame(img,"戦の神と呼ばれた男","負け知らずのヴィルフリート")
img.convert("RGB").save("/tmp/epic/vil.png")
