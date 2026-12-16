from gen import *
def chain(x0=92,x1=208,c=STEEL2,dot="#5a5e66"):
    return f'<path d="M{x0} 220 L{x1} 220 L{x1-6} 336 L{x0+6} 336 Z" fill="{c}"/>'+''.join(f'<circle cx="{x}" cy="{y}" r="2.6" fill="{dot}" stroke="none"/>' for x in range(x0+12,x1-6,12) for y in range(232,334,12))
V4={
 # 無口なおじさん: worn chain under a dark green cloak over one shoulder, plain dented helm, battered round shield
 "quiet":dict(gearbody=chain(c="#8a8a84")+'<path d="M38 340 C40 270 70 224 120 210 L150 230 L96 340 Z" fill="#3a4a3a"/><circle cx="128" cy="222" r="8" fill="#9a8a5a"/>',
   gearhelm=f'<path d="M112 124 C110 88 130 74 150 74 C170 74 190 88 188 124 Z" fill="#8a8e94"/><path d="M110 124 L190 124" stroke-width="6"/><path d="M128 94 L136 102" stroke="#5a5e66" stroke-width="3"/>',
   gearshield='<circle cx="64" cy="288" r="44" fill="#7a6a56"/><circle cx="64" cy="288" r="44" fill="none" stroke="#6a6e74" stroke-width="6"/><path d="M40 262 L56 276 M80 300 L94 290 M50 310 L44 322" stroke="#3a3028" stroke-width="3"/><circle cx="64" cy="288" r="11" fill="#8a8e94"/>'),
 # ロスマリー: quilted gambeson, pot-lid shield
 "rosmarie":dict(gearbody='<path d="M90 220 L210 220 L204 336 L96 336 Z" fill="#e2d6b8"/>'+''.join(f'<path d="M{x} 222 L{x} 334" stroke="#b8a888" stroke-width="2.5"/>' for x in (112,132,168,188))+'<path d="M94 260 L206 260 M96 300 L204 300" stroke="#b8a888" stroke-width="2.5"/>',
   gearshield='<ellipse cx="64" cy="288" rx="46" ry="44" fill="#6a6e76"/><ellipse cx="64" cy="288" rx="34" ry="32" fill="none" stroke="#8a8e96" stroke-width="3"/><rect x="54" y="280" width="20" height="14" rx="5" fill="#3a3a3a"/>'),
 # エグモント: blue brigandine with gold rivets, open sallet, no shield (two spears)
 "egmont":dict(gearbody='<path d="M94 220 L206 220 L200 336 L100 336 Z" fill="#2e4a78"/>'+''.join(f'<circle cx="{x}" cy="{y}" r="3" fill="{GOLD}" stroke-width="1.2"/>' for x in range(108,200,16) for y in range(236,330,20))+'<path d="M44 248 C52 222 86 210 118 214 L114 252 C88 248 64 252 44 248 Z M256 248 C248 222 214 210 182 214 L186 252 C212 248 236 252 256 248 Z" fill="#2e4a78"/>',
   gearhelm=f'<path d="M110 126 C108 88 130 72 150 72 C170 72 196 84 204 126 L186 126 L186 116 L114 116 L114 126 Z" fill="{STEEL}"/><path d="M196 110 L220 126 L198 128 Z" fill="{STEEL}"/>', gearshield=""),
 # ラースロー: arena showman, gilded breastplate, one huge pauldron, painted buckler
 "laszlo":dict(gearbody='<path d="M96 222 L204 222 L198 336 L102 336 Z" fill="#d8b048"/><path d="M110 250 C130 262 170 262 190 250 M150 222 L150 336" fill="none" stroke="#a8802a" stroke-width="4"/>'+'<path d="M30 268 C30 214 80 196 126 208 L118 262 C86 254 56 262 30 268 Z" fill="#b8bec6"/><path d="M38 246 C60 230 90 224 120 228 M34 262 C58 248 88 244 118 246" fill="none" stroke="#7e848c" stroke-width="3"/>',
   gearshield='<circle cx="64" cy="296" r="32" fill="#6a2a4a"/><circle cx="64" cy="296" r="32" fill="none" stroke="#d8b048" stroke-width="5"/><circle cx="64" cy="296" r="11" fill="#f2c44a"/>'+''.join(f'<path d="M64 296 L{64+24*__import__("math").cos(a/4*3.1416):.0f} {296+24*__import__("math").sin(a/4*3.1416):.0f}" stroke="#f2c44a" stroke-width="3"/>' for a in range(8))),
 # ペトラ: green capelet over leather, cap with feather
 "petra":dict(gearbody='<path d="M96 222 L204 222 L198 336 L102 336 Z" fill="#8a5a32"/><path d="M40 270 C50 220 100 204 150 204 C200 204 250 220 260 270 C220 258 190 262 150 274 C110 262 80 258 40 270 Z" fill="#3e7a3a"/><path d="M60 262 l6 10 6 -8 6 10 6 -8 6 10" fill="none" stroke="#2a5a2a" stroke-width="2.5"/>',
   gearhelm=f'<path d="M112 120 C110 88 130 78 150 78 C170 78 190 88 188 120 Z" fill="#3e7a3a"/><path d="M110 120 L190 120" stroke-width="5"/><path d="M184 104 C200 86 214 80 226 78 C218 92 204 104 188 112 Z" fill="#e8c860"/>'),
 # ユッタ: black leather with crow-feather mantle, no helmet
 "jutta":dict(gearbody='<path d="M96 222 L204 222 L198 336 L102 336 Z" fill="#2a2420"/><path d="M118 240 L182 240 M114 280 L186 280" stroke="#4a3a30" stroke-width="3"/>'+''.join(f'<path d="M{x} {y} C{x-6} {y+22} {x+4} {y+34} {x+10} {y+40} C{x+14} {y+26} {x+12} {y+12} {x} {y} Z" fill="#14141c" stroke-width="3"/>' for x,y in [(52,226),(72,214),(94,208),(114,206),(176,206),(196,208),(218,214),(238,226)]), nohelm=True),
 # ヨナス: dark jerkin with many pouches, scarf
 "jonas":dict(gearbody='<path d="M98 222 L202 222 L196 336 L104 336 Z" fill="#3a3430"/>'+''.join(f'<rect x="{x}" y="{y}" width="20" height="16" rx="3" fill="#6a5040" stroke-width="2.5"/>' for x,y in [(108,268),(132,290),(172,268),(160,300)])+'<path d="M124 208 C140 222 160 222 176 208 L180 224 C162 236 138 236 120 224 Z" fill="#7a2a2a"/><path d="M168 226 L176 258 L186 254 Z" fill="#7a2a2a"/>', nohelm=True),
 # フィーネ: light padded vest over stripes, bandana
 "fine":dict(gearbody='<path d="M110 228 L190 228 L186 300 L114 300 Z" fill="#4a6a8a"/><path d="M150 228 L150 300" stroke-width="3"/>',
   gearhelm='<path d="M112 120 C112 92 130 82 150 82 C170 82 188 92 188 120 C170 110 130 110 112 120 Z" fill="#d84a4a"/><path d="M186 112 L208 122 L196 132 Z M186 116 L204 140" fill="#d84a4a" stroke="#d84a4a" stroke-width="0"/><circle cx="126" cy="104" r="3" fill="#fff" stroke="none"/><circle cx="160" cy="98" r="3" fill="#fff" stroke="none"/>'),
 # マテウス: leather apron + tool belt, wide leather hat
 "matthaeus":dict(gearbody='<path d="M94 222 L206 222 L200 336 L100 336 Z" fill="#7a5030"/><path d="M60 300 L240 300" stroke="#3a2a1a" stroke-width="12"/>'+''.join(f'<rect x="{x}" y="290" width="12" height="26" rx="2" fill="{c}" stroke-width="2.5"/>' for x,c in [(84,"#9aa0a6"),(104,"#c8a060"),(184,"#9aa0a6"),(204,"#c8a060")]),
   gearhelm='<ellipse cx="150" cy="114" rx="62" ry="12" fill="#6a4a2a"/><path d="M116 112 C116 84 184 84 184 112 Z" fill="#6a4a2a"/><path d="M116 106 L184 106" stroke="#3a2a1a" stroke-width="5"/>'),
}
