import sys; sys.path.insert(0,'/tmp/epic'); from common import *
VB=(-150,-120,700,910); CW,CH=1000,1300
SK="#dca988"; SK2="#c08a6a"; HAIR="#e9e6df"; HL="#ffffff"; SH="#bdb8ae"
ch=(
 # long coat, worn
 '<path d="M10 790 C20 560 50 330 140 266 C170 254 230 254 260 266 C350 330 380 560 390 790 Z" fill="#4a3a32"/>'
 '<path d="M140 266 C110 400 100 600 110 790 L60 790 C60 600 80 400 140 266 Z" fill="#3a2c26"/>'
 '<path d="M260 266 C290 400 300 600 290 790 L340 790 C340 600 320 400 260 266 Z" fill="#3a2c26"/>'
 # inner tunic + collar
 '<path d="M150 266 L200 360 L250 266 L240 500 L160 500 Z" fill="#8a7a64"/>'
 '<path d="M150 266 L200 360 L250 266" fill="none" stroke-width="5"/>'
 '<path d="M140 266 L110 330 L170 300 Z M260 266 L290 330 L230 300 Z" fill="#5a463c"/>'
 # belt with small flask
 '<path d="M90 500 L310 500" stroke="#241a14" stroke-width="18"/><rect x="186" y="488" width="30" height="26" rx="3" fill="#b08a3a"/>'
 '<path d="M110 510 C100 540 104 570 120 580 C140 584 150 560 146 530 Z" fill="#7a5a3a" stroke-width="4"/>'
 # patches & wear
 '<rect x="290" y="600" width="40" height="44" rx="4" fill="#5a4a3a" transform="rotate(8 310 622)"/>'
 '<path d="M296 606 L324 640 M324 606 L296 640" stroke="#2a2018" stroke-width="2" stroke-dasharray="5 5" transform="rotate(8 310 622)"/>'
 '<path d="M60 700 L70 790 M340 720 L350 790 M90 650 L94 700" stroke="#2a2018" stroke-width="3"/>'
 # left arm relaxed
 '<path d="M110 300 C80 380 80 470 100 540 L136 540 C126 470 130 390 150 320 Z" fill="#4a3a32"/>'
 '<circle cx="118" cy="556" r="22" fill="'+SK+'"/>'
 # right arm holding sword low, blade down-left
 '<path d="M290 300 C330 380 330 460 300 520 L266 506 C290 450 290 390 270 320 Z" fill="#4a3a32"/>'
 '<path d="M276 530 L-40 790" stroke="#3a3a40" stroke-width="2"/>'
 '<path d="M270 536 L-110 820 L-96 836 L284 552 Z" fill="#dfe4ea"/><path d="M276 544 L-100 826" stroke="#a8b4c0" stroke-width="3"/>'
 '<path d="M258 514 L306 574" stroke="#8a6a2a" stroke-width="14"/>'
 '<path d="M286 530 L318 498" stroke="#3a2a1e" stroke-width="16"/><circle cx="324" cy="492" r="10" fill="#b08a3a"/>'
 '<circle cx="292" cy="530" r="21" fill="'+SK+'"/>'
 # neck
 '<rect x="176" y="222" width="48" height="50" rx="10" fill="'+SK+'"/>'
 '<path d="M184 240 L190 262 M214 240 L210 262" stroke="'+SK2+'" stroke-width="3"/>'
 # head
 '<path d="M118 150 C118 80 160 58 200 58 C240 58 282 80 282 150 C282 210 250 246 200 248 C150 246 118 210 118 150 Z" fill="'+SK+'"/>'
 '<ellipse cx="118" cy="160" rx="12" ry="18" fill="'+SK+'"/><ellipse cx="282" cy="160" rx="12" ry="18" fill="'+SK+'"/>'
 # hair tied back, receding, long
 '<path d="M120 140 C112 90 140 52 200 50 C260 52 288 90 280 140 C270 108 250 96 232 96 C214 84 186 84 168 96 C150 96 130 108 120 140 Z" fill="'+HAIR+'"/>'
 '<path d="M120 140 C100 190 104 250 120 300 L140 290 C126 240 126 190 132 160 Z M280 140 C300 190 296 250 280 300 L260 290 C274 240 274 190 268 160 Z" fill="'+HAIR+'"/>'
 '<path d="M150 70 C170 64 190 66 200 74 M204 72 C220 62 244 64 256 76" fill="none" stroke="'+SH+'" stroke-width="3"/>'
 # wrinkles / scars
 '<path d="M150 118 C170 112 230 112 250 118 M158 128 C176 124 224 124 242 128" fill="none" stroke="'+SK2+'" stroke-width="3"/>'
 '<path d="M140 180 C146 192 148 200 146 210 M260 180 C254 192 252 200 254 210" fill="none" stroke="'+SK2+'" stroke-width="3"/>'
 '<path d="M234 100 L262 182" stroke="#9a5a44" stroke-width="4"/><path d="M240 118 L252 114 M246 136 L258 132 M252 154 L264 150" stroke="#9a5a44" stroke-width="3"/>'
 # heavy brows, calm narrow eyes
 '<path d="M146 146 C160 136 180 136 192 144" fill="none" stroke="'+HAIR+'" stroke-width="10"/><path d="M208 144 C220 136 240 136 254 146" fill="none" stroke="'+HAIR+'" stroke-width="10"/>'
 '<path d="M154 160 C164 154 180 154 188 160" fill="none" stroke-width="5"/><path d="M212 160 C220 154 236 154 246 160" fill="none" stroke-width="5"/>'
 '<circle cx="172" cy="161" r="3.5" fill="#9ab8d0" stroke="none"/><circle cx="230" cy="161" r="3.5" fill="#9ab8d0" stroke="none"/>'
 '<path d="M150 168 C158 174 168 176 176 174 M224 174 C232 176 242 174 250 168" fill="none" stroke="'+SK2+'" stroke-width="3"/>'
 '<path d="M200 166 C196 180 194 190 204 192" fill="none" stroke-width="4"/>'
 # long neat beard with strands
 '<path d="M128 196 C126 260 150 320 200 360 C250 320 274 260 272 196 C254 214 232 214 200 214 C168 214 146 214 128 196 Z" fill="'+HAIR+'"/>'
 '<path d="M160 240 C166 280 180 310 196 340 M200 230 L200 352 M240 240 C234 280 220 310 204 340 M140 220 C146 250 156 276 170 300 M260 220 C254 250 244 276 230 300" fill="none" stroke="'+SH+'" stroke-width="3"/>'
 '<path d="M156 202 C172 194 190 196 200 204 C210 196 228 194 244 202 C254 218 248 238 238 246 C228 226 214 216 200 216 C186 216 172 226 162 246 C152 238 146 218 156 202 Z" fill="'+HAIR+'"/>'
 ''
)
# cut arrows lying + falling halves, one thin slash
def ah(x,y,a,t):
    s=f'<g transform="translate({x} {y}) rotate({a})"><path d="M0 0 L70 0" stroke="#5a3a22" stroke-width="5"/>'
    return s+('<path d="M70 0 L86 -7 L86 7 Z" fill="#8a9098" stroke-width="3"/></g>' if t else '<path d="M0 0 L-16 -9 L-4 0 L-16 9 Z" fill="#d8d0c0" stroke-width="3"/></g>')
fx=''.join(ah(*p) for p in [(-120,560,-8,1),(-40,590,12,0),(440,560,172,1),(380,600,192,0),(480,470,150,0),(-130,450,25,0),(470,360,120,1),(-110,330,-30,1),(430,250,60,0),(-90,200,-70,0),(410,660,200,1),(-140,660,15,0)])
slash='<path d="M-160 420 C60 400 320 380 560 330 C330 400 80 420 -160 430 Z" fill="#e6f0ff" stroke="none" opacity=".9"/>'
def lay(inner): return raw(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{VB[0]} {VB[1]} {VB[2]} {VB[3]}"><g stroke="{INK}" stroke-width="5" stroke-linecap="round" stroke-linejoin="round">{inner}</g></svg>',CW,CH)
def place(L): c=Image.new("RGBA",(W,H),(0,0,0,0)); c.paste(L,((W-CW)//2,50),L); return c
img=radial((70,84,110),(8,10,16),cy=H*0.3,r=1000)
# moon
m=Image.new("RGBA",(W,H),(0,0,0,0)); ImageDraw.Draw(m).ellipse((W/2-230,170,W/2+230,630),fill=(230,236,245,255))
img=add(img,glow(m,120,3,(200,215,240)))
mm=m.copy(); mm.putalpha(m.split()[3].point(lambda v:int(v*.35))); img=add(img,mm)
img=add(img,rays((200,215,240),14,cy=400,alpha=28,seed=21))
C,FX,SL=place(svg(ch,CW,CH,VB)),place(lay(fx)),place(lay(slash))
img=add(img,glow(SL,30,3,(200,220,255))); img=add(img,SL)
img=add(img,glow(C,40,1,(180,200,230)))
img=add(img,C); img=add(img,FX)
img=add(img,particles((220,230,245),70,seed=22,size=(2,6)))
img=add(img,vignette(200))
img=frame(img,"戦の神と呼ばれた男","負け知らずのヴィルフリート",accent=(214,200,160))
img.convert("RGB").save("/tmp/epic/vil2.png")
