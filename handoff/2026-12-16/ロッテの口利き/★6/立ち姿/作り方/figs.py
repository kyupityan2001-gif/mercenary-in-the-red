import sys; sys.path.insert(0,'/tmp/stand'); sys.path.insert(0,'/tmp/epic')
from heads import *
from heads import grab
def legs(tr,bt,cuff,trim=None):
    s=(f'<path d="M140 540 L132 900 L192 900 L198 560 Z" fill="{tr}"/>'
       f'<path d="M202 560 L208 900 L268 900 L260 540 Z" fill="{tr}"/>'
       f'<path d="M128 880 L194 880 L196 1000 L104 1002 C92 1000 94 980 108 974 L128 966 Z" fill="{bt}"/>'
       f'<path d="M206 880 L272 880 L272 966 L292 974 C306 980 308 1000 296 1002 L204 1000 Z" fill="{bt}"/>'
       f'<path d="M124 874 L198 874 L198 902 L124 902 Z M202 874 L276 874 L276 902 L202 902 Z" fill="{cuff}"/>'
       '<path d="M106 994 L196 994 M204 994 L294 994" stroke-width="3"/>')
    if trim: s+=f'<path d="M128 902 L194 902 M206 902 L272 902" stroke="{trim}" stroke-width="3"/>'
    return s
# ---------- Vilfried
C1="#4a3a32"; C2="#3a2c26"
vil=(
 f'<path d="M115 275 C90 400 70 650 60 840 L340 840 C330 650 310 400 285 275 Z" fill="{C2}"/>'
 + legs("#5a5048","#3a2a1e","#4a3628") +
 '<path d="M150 600 L146 860 M250 600 L254 860" stroke="#463e36" stroke-width="3"/>'
 '<path d="M120 275 L280 275 L272 560 L128 560 Z" fill="#8a7a64"/>'
 '<path d="M160 275 L200 345 L240 275" fill="#6e604e"/>'
 '<path d="M150 380 C170 390 230 390 250 380 M146 450 C170 460 230 460 254 450" fill="none" stroke="#6e604e" stroke-width="3"/>'
 '<path d="M126 520 L274 520 L274 548 L126 548 Z" fill="#241a14"/><rect x="186" y="516" width="30" height="36" rx="3" fill="#b08a3a"/>'
 f'<path d="M115 275 C150 290 164 330 168 380 L174 560 L156 840 L60 840 C70 650 90 400 115 275 Z" fill="{C1}"/>'
 f'<path d="M285 275 C250 290 236 330 232 380 L226 560 L244 840 L340 840 C330 650 310 400 285 275 Z" fill="{C1}"/>'
 '<path d="M115 275 L140 360 L168 380 C162 330 150 296 115 275 Z M285 275 L260 360 L232 380 C238 330 250 296 285 275 Z" fill="#5a463c"/>'
 '<rect x="270" y="690" width="40" height="44" rx="4" fill="#5a4a3a" transform="rotate(8 300 772) translate(10 60)"/>'
 '<path d="M276 696 L304 730 M304 696 L276 730" stroke="#2a2018" stroke-width="2" stroke-dasharray="5 5" transform="rotate(8 300 772) translate(10 60)"/>'
 '<path d="M76 790 L82 840 M318 800 L324 840 M100 740 L104 780 M150 800 L146 840" stroke="#2a2018" stroke-width="3"/>'
 '<path d="M64 840 L80 826 L92 840 L106 828 L118 840" fill="none" stroke="#2a2018" stroke-width="3"/>'
 # sword at left hip
 '<path d="M150 538 L168 550 L50 940 L32 932 Z" fill="#2a2018"/><path d="M48 912 L60 918 L50 942 L32 934 Z" fill="#b08a3a"/>'
 '<path d="M110 680 L124 688 M84 770 L98 778" stroke="#b08a3a" stroke-width="5"/>'
 '<path d="M140 522 L184 556" stroke="#8a6a2a" stroke-width="12"/>'
 '<path d="M164 540 L194 502" stroke="#3a2a1e" stroke-width="14"/>'
 # left arm, hand on pommel
 f'<path d="M114 282 C86 360 92 446 150 494 L180 474 C138 432 134 372 152 302 Z" fill="{C1}"/>'
 '<path d="M146 488 L178 466" stroke="#5a463c" stroke-width="10"/>'
 f'<circle cx="194" cy="492" r="20" fill="{SK}"/><path d="M186 480 L206 486 M184 490 L206 496" stroke="{SK2}" stroke-width="3"/>'
 # right arm hanging w/ flask
 f'<path d="M286 282 C314 360 318 450 308 560 L276 560 C282 460 278 370 262 302 Z" fill="{C1}"/>'
 '<path d="M274 548 L310 548" stroke="#5a463c" stroke-width="10"/>'
 '<path d="M294 594 L296 622" stroke="#3a2a1e" stroke-width="4"/>'
 '<path d="M276 622 C268 656 274 688 296 694 C318 688 324 656 314 622 Z" fill="#7a5a3a"/><rect x="288" y="610" width="16" height="14" rx="3" fill="#b08a3a"/>'
 '<path d="M282 650 C292 654 302 654 312 650" fill="none" stroke="#5a3a22" stroke-width="3"/>'
 f'<circle cx="293" cy="578" r="20" fill="{SK}"/>'
 + VIL)
# ---------- Ilsa
R="#1e3434"; R2="#24403e"; S="#2e5450"
dia=''.join(f'<path d="M{x} {y} l7 -7 7 7 -7 7z" fill="{S}" stroke="{G}" stroke-width="1.5"/>' for y in range(560,990,30) for x in (98-(y-560)*0.09,288+(y-560)*0.09))
ilsa=(
 '<path d="M90 190 C58 320 54 470 74 580 C130 600 270 600 326 580 C346 470 342 320 310 190 Z" fill="#16161c"/>'+ILSA_BACK+'<path d="M80 420 C76 480 80 530 90 570 M320 420 C324 480 320 530 310 570" fill="none" stroke="#3a3a48" stroke-width="3"/>'
 '<ellipse cx="160" cy="1002" rx="34" ry="14" fill="#2a1e2a"/><ellipse cx="244" cy="1002" rx="34" ry="14" fill="#2a1e2a"/>'
 f'<path d="M140 262 C90 330 70 600 36 996 L364 996 C330 600 310 330 260 262 Z" fill="{R}"/>'
 f'<path d="M36 996 C120 980 280 980 364 996" fill="none" stroke="{G}" stroke-width="4"/>'
 '<path d="M150 262 L200 340 L250 262" fill="#0e1c1c"/>'
 f'<path d="M104 540 C96 700 92 850 86 990 M296 540 C304 700 308 850 314 990" fill="none" stroke="{G}" stroke-width="3"/>'
 f'<path d="M200 340 L200 994" stroke="{G}" stroke-width="3"/>'
 f'<path d="M150 262 L120 360 L200 340 L280 360 L250 262" fill="{R2}"/>'
 f'<path d="M120 360 L200 340 L280 360" fill="none" stroke="{G}" stroke-width="3"/>'
 + dia +
 '<path d="M110 510 C170 528 230 528 290 510 L294 546 C230 564 170 564 106 546 Z" fill="#1a2a2a"/>'
 f'<path d="M186 514 l14 18 -14 18 -14 -18z" fill="{G}"/>'
 '<path d="M190 550 C184 620 176 700 170 780 L186 784 C192 700 198 620 200 552 Z M210 550 C216 620 226 700 234 790 L218 792 C212 700 206 620 204 552 Z" fill="#1a2a2a"/>'
 f'<path d="M170 780 L186 784 M218 792 L234 790" stroke="{G}" stroke-width="3"/>'
 # left arm (gloved, at chest)
 f'<path d="M110 300 C80 400 120 440 170 436 L176 408 C140 404 130 384 146 320 Z" fill="{R}"/>'
 + ILSA_LHAND +
 # right arm lowered, wide sleeve, bare scaled hand
 f'<path d="M288 296 C322 380 334 470 326 560 L294 560 C298 470 290 390 268 316 Z" fill="{R}"/>'
 f'<path d="M296 470 C330 520 358 580 352 640 L326 600 L300 570 Z" fill="{R2}"/>'
 f'<path d="M352 640 L326 600" stroke="{G}" stroke-width="3"/>'
 f'<path d="M292 560 L330 560" stroke="{G}" stroke-width="5"/>'
 f'<path d="M296 566 C290 600 296 630 312 640 C322 646 334 634 336 612 C338 594 334 576 330 566 Z" fill="{P}"/>'
 '<path d="M302 612 L300 640 M312 616 L312 646 M322 614 L326 642" stroke="#c8b8a4" stroke-width="2.5"/>'
 f'<g fill="{G}" stroke-width="1.5"><path d="M306 580 l5 -4 5 4 -5 4z"/><path d="M318 590 l5 -4 5 4 -5 4z"/><path d="M310 598 l5 -4 5 4 -5 4z"/><path d="M322 576 l5 -4 5 4 -5 4z"/></g>'
 + ILSA)
ilsa_fx=''.join(f'<path d="M{x} {y} l5 -8 5 8 -5 8z" fill="{G}" stroke="none" opacity="{o}"/>' for x,y,o in [(330,670,.9),(352,700,.7),(312,712,.6),(344,740,.45),(366,660,.8),(300,690,.5)])
# ---------- Wurm
W1="#3e3834"; W2="#2e2a26"
wurm=(
 f'<path d="M110 270 C80 400 60 700 40 960 L360 960 C340 700 320 400 290 270 Z" fill="{W2}"/>'
 + legs("#2a2622","#1e1a18","#3a2e26","#c0501a") +
 '<path d="M120 275 L280 275 L272 560 L128 560 Z" fill="#d8cfc4"/>'
 '<path d="M150 380 C170 392 230 392 250 380 M146 460 C170 470 230 470 254 460" fill="none" stroke="#b8ae a2".replace(" ","") stroke-width="3"/>'.replace('"#b8ae a2".replace(" ","")','"#b8aea2"') +
 '<path d="M126 520 L274 520 L274 552 L126 552 Z" fill="#1a1614"/>'
 '<path d="M178 520 C190 512 210 512 222 520 L226 552 C210 562 190 562 174 552 Z" fill="#b08a3a"/><path d="M190 530 C196 524 206 526 210 534 C204 540 196 542 190 530 Z" fill="#5a3a1a" stroke-width="2"/>'
 f'<path d="M110 270 C150 290 160 340 164 400 L170 560 L150 960 L40 960 C60 700 80 400 110 270 Z" fill="{W1}"/>'
 f'<path d="M290 270 C250 290 240 340 236 400 L230 560 L250 960 L360 960 C340 700 320 400 290 270 Z" fill="{W1}"/>'
 '<path d="M90 600 C86 720 80 840 70 950 M310 600 C314 720 320 840 330 950 M130 700 L124 950 M270 700 L276 950" fill="none" stroke="#2a2420" stroke-width="3"/>'
 '<path d="M40 960 L150 960 M250 960 L360 960" stroke="#c0501a" stroke-width="4"/>'
 + ''.join(f'<path d="M{x} {y} q10 10 20 0" fill="none" stroke="#c0501a" stroke-width="2.5" opacity=".8"/>' for y in (930,942) for x in list(range(48,140,22))+list(range(258,350,22))) +
 '<path d="M70 330 L90 300 L104 326 L120 292 L136 322 L150 290 L166 318 L182 292 L200 320 L218 292 L234 318 L250 290 L264 322 L280 292 L296 326 L310 300 L330 330 C270 350 130 350 70 330 Z" fill="#7a6a5a"/>'
 + grab('wurm2.py',12,12,{}) +
 # right hand at belt
 f'<path d="M290 300 C322 380 326 460 306 530 L276 520 C290 460 286 380 266 320 Z" fill="{W1}"/>'
 '<path d="M272 516 L308 530" stroke="#7a6a5a" stroke-width="10"/>'
 f'<circle cx="286" cy="540" r="22" fill="{WS}"/><path d="M272 548 L262 552 M276 556 L266 562" stroke="#2a2420" stroke-width="4"/>'
 # left arm hanging, clawed scaled hand
 f'<path d="M110 300 C80 380 78 470 92 570 L124 570 C116 470 120 390 136 320 Z" fill="{W1}"/>'
 '<path d="M88 566 L128 566" stroke="#7a6a5a" stroke-width="10"/>'
 f'<path d="M92 574 C86 604 92 628 108 634 C124 636 132 618 130 590 L128 574 Z" fill="{WS}"/>'
 '<path d="M96 626 L92 644 M106 632 L104 652 M118 630 L120 650" stroke="#2a2420" stroke-width="4"/>'
 '<g fill="#a89a8a" stroke-width="1.8"><path d="M100 586 l6 -5 6 5 -6 5z"/><path d="M112 596 l6 -5 6 5 -6 5z"/><path d="M104 606 l6 -5 6 5 -6 5z"/></g>'
 + WURM)
