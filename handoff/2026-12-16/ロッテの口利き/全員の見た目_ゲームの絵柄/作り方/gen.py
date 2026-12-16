import sys; sys.path.insert(0,'/tmp/races')
from draw import INK, wrap, dome, hand
SK={"light":"#f2cba8","mid":"#e2ae84","tan":"#c98d62","dark":"#9a6644","old":"#e6c0a0","pale":"#ece2dc"}
HEAD='M114 140 C114 100 130 88 150 88 C170 88 186 100 186 140 C186 176 170 194 150 196 C130 194 114 176 114 140 Z'
def head(s, big=False):
    if big: return f'<rect x="132" y="180" width="36" height="32" rx="6" fill="{s}"/><path d="M106 140 C106 96 126 82 150 82 C174 82 194 96 194 140 C194 180 176 198 150 200 C124 198 106 180 106 140 Z" fill="{s}"/>'
    return f'<rect x="136" y="180" width="28" height="32" rx="6" fill="{s}"/><path d="{HEAD}" fill="{s}"/>'
def ears(s, pointy=False):
    if pointy: return f'<path d="M116 132 L84 118 L112 156 Z M184 132 L216 118 L188 156 Z" fill="{s}"/>'
    return f'<ellipse cx="114" cy="146" rx="7" ry="11" fill="{s}"/><ellipse cx="186" cy="146" rx="7" ry="11" fill="{s}"/>'
def hair_back(style,c):
    return {"long":f'<path d="M110 120 C100 170 102 220 110 250 L190 250 C198 220 200 170 190 120 Z" fill="{c}"/>',
            "braid":f'<path d="M180 150 C200 180 200 220 190 250" fill="none" stroke="{c}" stroke-width="16"/><path d="M182 170 L198 176 M186 194 L200 198 M188 218 L200 222" stroke-width="3"/><circle cx="190" cy="254" r="7" fill="#c84a4a"/>',
            "pony":f'<path d="M180 108 C214 112 216 170 196 196 C200 160 194 130 180 120 Z" fill="{c}"/>',
            "curly":f'<circle cx="114" cy="120" r="16" fill="{c}"/><circle cx="186" cy="120" r="16" fill="{c}"/><circle cx="116" cy="150" r="13" fill="{c}"/><circle cx="184" cy="150" r="13" fill="{c}"/>',
           }.get(style,"")
def hair_front(style,c):
    d={"short":f'<path d="M112 136 C106 96 128 80 150 80 C172 80 194 96 188 136 C182 112 170 104 150 104 C130 104 118 112 112 136 Z" fill="{c}"/>',
       "long":f'<path d="M110 150 C102 94 128 78 150 78 C172 78 198 94 190 150 C184 116 172 104 150 104 C128 104 116 116 110 150 Z" fill="{c}"/>',
       "bald":"",
       "balding":f'<path d="M112 150 C110 128 114 118 120 112 L124 140 Z M188 150 C190 128 186 118 180 112 L176 140 Z" fill="{c}"/>',
       "bun":f'<circle cx="150" cy="76" r="16" fill="{c}"/><path d="M112 140 C106 96 128 82 150 82 C172 82 194 96 188 140 C180 112 166 100 150 100 C134 100 120 112 112 140 Z" fill="{c}"/>',
       "curly":f'<path d="M112 136 C100 100 120 76 150 76 C180 76 200 100 188 136 C186 120 176 112 168 110 C160 118 140 118 132 110 C124 112 114 120 112 136 Z" fill="{c}"/><circle cx="130" cy="88" r="12" fill="{c}"/><circle cx="152" cy="80" r="12" fill="{c}"/><circle cx="172" cy="90" r="12" fill="{c}"/>',
       "messy":f'<path d="M110 136 L104 110 L120 112 L116 88 L136 98 L144 74 L156 96 L170 78 L176 100 L196 94 L186 116 L198 124 L188 136 C180 112 166 104 150 104 C134 104 118 112 110 136 Z" fill="{c}"/>',
       "fringe":f'<path d="M112 140 C104 94 128 78 150 78 C172 78 196 94 188 140 L184 118 L172 124 L164 112 L150 122 L138 112 L128 124 L116 118 Z" fill="{c}"/>',
       "slick":f'<path d="M112 132 C108 92 130 80 150 80 C170 80 192 92 188 132 C180 110 164 100 150 112 C136 100 120 110 112 132 Z" fill="{c}"/>',
       "spiky":f'<path d="M108 140 L94 112 L114 112 L104 84 L128 94 L136 66 L150 90 L164 66 L172 94 L196 84 L186 112 L206 112 L192 140 C184 112 168 104 150 104 C132 104 116 112 108 140 Z" fill="{c}"/>',
      }
    return d.get(style,d["short"])
def hat(kind,c="#5a4a3a",c2="#c84a4a"):
    return {
     "helmet":f'<path d="M108 128 C106 84 128 70 150 70 C172 70 194 84 192 128 Z" fill="{c}"/><path d="M104 128 L196 128" stroke-width="7"/><path d="M150 70 L150 128" stroke="#000" opacity=".2" stroke-width="3"/>',
     "pot":f'<path d="M106 118 C106 86 124 72 150 72 C176 72 194 86 194 118 Z" fill="#5a5e66"/><path d="M98 118 L202 118" stroke-width="8"/><path d="M190 96 L214 88" stroke-width="7"/><path d="M126 86 C130 82 136 80 142 80" fill="none" stroke="#9aa0a8" stroke-width="3"/>',
     "hood":f'<path d="M96 200 C88 120 110 70 150 70 C190 70 212 120 204 200 L186 200 C192 150 182 104 150 104 C118 104 108 150 114 200 Z" fill="{c}"/>',
     "cap":f'<path d="M112 120 C110 90 130 78 150 78 C170 78 190 90 188 120 Z" fill="{c}"/><path d="M150 120 C170 118 196 120 206 128 C190 132 170 128 150 126 Z" fill="{c}"/>',
     "feather":f'<path d="M100 116 C110 100 190 100 200 116 C190 124 110 124 100 116 Z" fill="{c}"/><path d="M118 112 C118 84 182 84 182 112 Z" fill="{c}"/><path d="M178 104 C200 80 222 74 236 66 C226 90 206 104 182 110 Z" fill="{c2}"/>',
     "straw":f'<ellipse cx="150" cy="112" rx="66" ry="14" fill="#e6c870"/><path d="M118 110 C118 80 182 80 182 110 Z" fill="#e6c870"/><path d="M118 104 L182 104" stroke="{c2}" stroke-width="6"/>',
     "kerchief":f'<path d="M110 128 C106 90 128 78 150 78 C172 78 194 90 190 128 C170 116 130 116 110 128 Z" fill="{c}"/><path d="M186 118 L206 130 L194 138 Z" fill="{c}"/>',
     "band":f'<path d="M112 116 C130 110 170 110 188 116 L188 128 C170 122 130 122 112 128 Z" fill="{c}"/><path d="M188 120 L204 134 M188 124 L200 142" stroke="{c}" stroke-width="5"/>',
     "point":f'<path d="M106 118 L194 118 L198 130 L102 130 Z" fill="{c}"/><path d="M116 118 L156 24 L184 118 Z" fill="{c}"/>',
     "plume":f'<path d="M110 126 C108 88 128 74 150 74 C172 74 192 88 190 126 Z" fill="{c}"/><path d="M104 126 L196 126" stroke-width="7"/><path d="M150 74 C150 40 176 26 200 30 C186 40 176 56 170 76 Z" fill="{c2}"/>',
     "messenger":f'<path d="M112 116 C112 90 130 80 150 80 C170 80 188 90 188 116 Z" fill="{c}"/><path d="M106 116 L194 116" stroke-width="6"/><path d="M172 84 C186 70 200 70 208 78" fill="none" stroke="{c2}" stroke-width="6"/>',
    }.get(kind,"")
def eyes(k="dot",y=142):
    if k=="dot": return f'<ellipse cx="134" cy="{y}" rx="4.5" ry="5.5" fill="{INK}"/><ellipse cx="166" cy="{y}" rx="4.5" ry="5.5" fill="{INK}"/>'
    if k=="narrow": return f'<path d="M126 {y} L142 {y} M158 {y} L174 {y}" stroke-width="5"/>'
    if k=="closed": return f'<path d="M126 {y-2} Q134 {y+5} 142 {y-2} M158 {y-2} Q166 {y+5} 174 {y-2}" fill="none" stroke-width="4"/>'
    if k=="big": return f'<ellipse cx="134" cy="{y}" rx="6.5" ry="8" fill="{INK}"/><ellipse cx="166" cy="{y}" rx="6.5" ry="8" fill="{INK}"/><circle cx="132" cy="{y-3}" r="2.2" fill="#fff" stroke="none"/><circle cx="164" cy="{y-3}" r="2.2" fill="#fff" stroke="none"/>'
    if k=="sly": return f'<path d="M126 {y+1} Q134 {y-6} 142 {y+1} M158 {y+1} Q166 {y-6} 174 {y+1}" fill="none" stroke-width="4.5"/>'
    if k=="patch": return f'<ellipse cx="134" cy="{y}" rx="4.5" ry="5.5" fill="{INK}"/><path d="M112 124 L188 152" stroke-width="3"/><ellipse cx="166" cy="{y}" rx="11" ry="9" fill="{INK}"/>'
    if k=="gold": return f'<ellipse cx="134" cy="{y}" rx="6" ry="4.5" fill="#f2c44a"/><ellipse cx="166" cy="{y}" rx="6" ry="4.5" fill="#f2c44a"/><rect x="132.5" y="{y-4}" width="3" height="8" fill="{INK}" stroke="none"/><rect x="164.5" y="{y-4}" width="3" height="8" fill="{INK}" stroke="none"/>'
    if k=="orange": return f'<ellipse cx="134" cy="{y}" rx="6" ry="4.5" fill="#ffa030"/><ellipse cx="166" cy="{y}" rx="6" ry="4.5" fill="#ffa030"/><rect x="132.5" y="{y-4}" width="3" height="8" fill="{INK}" stroke="none"/><rect x="164.5" y="{y-4}" width="3" height="8" fill="{INK}" stroke="none"/>'
def brows(k="flat",c=INK,y=128,w=4):
    if k=="none": return ""
    if k=="angry": return f'<path d="M124 {y-2} L142 {y+3} M176 {y-2} L158 {y+3}" stroke="{c}" stroke-width="{w}"/>'
    if k=="worry": return f'<path d="M124 {y+3} L142 {y-2} M176 {y+3} L158 {y-2}" stroke="{c}" stroke-width="{w}"/>'
    if k=="thick": return f'<path d="M122 {y} L144 {y} M156 {y} L178 {y}" stroke="{c}" stroke-width="8"/>'
    return f'<path d="M126 {y} Q134 {y-4} 142 {y} M158 {y} Q166 {y-4} 174 {y}" fill="none" stroke="{c}" stroke-width="{w}"/>'
NOSE='<path d="M150 148 Q146 160 152 162" fill="none" stroke-width="3"/>'
def mouth(k="flat",y=178):
    return {"flat":f'<path d="M142 {y} L158 {y}" stroke-width="4"/>',"smile":f'<path d="M140 {y-2} Q150 {y+6} 160 {y-2}" fill="none" stroke-width="4"/>',
            "grin":f'<path d="M136 {y-4} Q150 {y+12} 164 {y-4} Z" fill="#8a3a2e" stroke-width="3.5"/>',"frown":f'<path d="M140 {y+3} Q150 {y-4} 160 {y+3}" fill="none" stroke-width="4"/>',
            "open":f'<ellipse cx="150" cy="{y}" rx="7" ry="6" fill="#8a3a2e" stroke-width="3.5"/>',"none":""}[k]
def beard(k,c):
    return {"full":f'<path d="M116 156 C116 196 134 216 150 218 C166 216 184 196 184 156 C172 170 160 166 150 166 C140 166 128 170 116 156 Z" fill="{c}"/>',
            "long":f'<path d="M116 156 C114 220 136 250 150 262 C164 250 186 220 184 156 C172 170 160 166 150 166 C140 166 128 170 116 156 Z" fill="{c}"/><path d="M140 190 L144 240 M160 190 L156 240" stroke="#000" opacity=".15" stroke-width="3"/>',
            "mous":f'<path d="M132 170 C140 162 148 164 150 168 C152 164 160 162 168 170 C160 176 154 174 150 172 C146 174 140 176 132 170 Z" fill="{c}"/>',
            "droop":f'<path d="M150 166 C140 162 132 168 128 186 C136 178 144 174 150 172 C156 174 164 178 172 186 C168 168 160 162 150 166 Z" fill="{c}"/>',
            "stub":f'<path d="M122 166 C130 186 170 186 178 166" fill="none" stroke="{c}" stroke-width="2" stroke-dasharray="2 5"/>'}.get(k,"")
def extras_face(fl):
    s=""
    if "freckles" in fl: s+='<g fill="#b8724a" stroke="none"><circle cx="126" cy="158" r="1.8"/><circle cx="132" cy="162" r="1.8"/><circle cx="124" cy="164" r="1.8"/><circle cx="174" cy="158" r="1.8"/><circle cx="168" cy="162" r="1.8"/><circle cx="176" cy="164" r="1.8"/></g>'
    if "blush" in fl: s+='<circle cx="124" cy="164" r="8" fill="#e8807a" opacity=".4" stroke="none"/><circle cx="176" cy="164" r="8" fill="#e8807a" opacity=".4" stroke="none"/>'
    if "rednose" in fl: s+='<circle cx="150" cy="158" r="7" fill="#d85a5a" stroke-width="3"/>'
    if "scar" in fl: s+='<path d="M170 112 L178 172" stroke="#a05a4a" stroke-width="3"/><path d="M168 126 L180 124 M170 142 L182 140 M172 158 L184 156" stroke="#a05a4a" stroke-width="2"/>'
    if "bigscar" in fl: s+='<path d="M124 112 L176 178" stroke="#a04a3a" stroke-width="4"/>'
    if "soot" in fl: s+='<circle cx="126" cy="166" r="6" fill="#3a302a" opacity=".45" stroke="none"/><circle cx="172" cy="120" r="5" fill="#3a302a" opacity=".4" stroke="none"/>'
    if "wrinkle" in fl: s+='<path d="M124 118 Q150 112 176 118 M128 168 Q130 176 128 182 M172 168 Q170 176 172 182" fill="none" stroke="#b08a6a" stroke-width="2"/>'
    if "glasses" in fl: s+='<circle cx="134" cy="146" r="11" fill="#cfe8ff" opacity=".3" stroke-width="3"/><circle cx="166" cy="146" r="11" fill="#cfe8ff" opacity=".3" stroke-width="3"/><path d="M145 146 L155 146" stroke-width="3"/>'
    return s
# weapons (right hand at ~ (230,300)); left hand at (70,296)
def weapon(k, s, alt=""):
    h=lambda x,y,r=11: hand(x,y,s,r)
    if k=="shield_round": return f'<circle cx="64" cy="288" r="44" fill="{alt or "#8a6a42"}"/><path d="M30 274 L98 274 M26 294 L102 294 M30 314 L98 314" stroke="#000" opacity=".25" stroke-width="3"/><circle cx="64" cy="290" r="10" fill="#9aa0a6"/>'
    if k=="shield_kite": return f'<path d="M28 236 L100 236 L98 290 C94 320 78 336 64 344 C50 336 34 320 30 290 Z" fill="{alt or "#7a8aa0"}"/><path d="M64 236 L64 340 M30 270 L98 270" stroke="#000" opacity=".2" stroke-width="4"/>'
    if k=="spear": return f'<path d="M232 340 L232 54" stroke="#6a4a2a" stroke-width="8"/><path d="M232 22 L242 54 L222 54 Z" fill="#c8ccd2"/>'+h(232,300)
    if k=="halberd": return f'<path d="M232 340 L232 50" stroke="#6a4a2a" stroke-width="8"/><path d="M232 20 L240 50 L224 50 Z" fill="#c8ccd2"/><path d="M236 60 C266 56 272 90 262 110 C252 98 242 92 236 92 Z" fill="#c8ccd2"/>'+h(232,300)
    if k=="axe": return f'<path d="M232 340 L232 90" stroke="#6a4a2a" stroke-width="9"/><path d="M236 92 C276 86 284 140 266 160 C254 140 244 132 236 130 Z" fill="#c8ccd2"/>'+h(232,300)
    if k=="fork": return f'<path d="M232 340 L232 70" stroke="#8a6a3a" stroke-width="8"/><path d="M212 70 L252 70 M214 70 L214 36 M232 70 L232 30 M250 70 L250 36" fill="none" stroke="#9aa0a6" stroke-width="5"/>'+h(232,300)
    if k=="stick": return f'<path d="M232 340 L238 40" stroke="#8a6a3a" stroke-width="9"/>'+h(233,300)
    if k=="broom": return f'<path d="M232 340 L232 120" stroke="#8a6a3a" stroke-width="7"/><path d="M218 120 L246 120 L254 60 L210 60 Z" fill="#d8b860"/><path d="M220 66 L224 116 M232 64 L232 116 M244 66 L240 116" stroke="#a08030" stroke-width="2"/>'+h(232,300)
    if k=="bow": return f'<path d="M234 40 C280 120 280 260 234 340" fill="none" stroke="#7a5030" stroke-width="8"/><path d="M234 40 L234 340" stroke="#eee" stroke-width="2"/>'+h(258,196)
    if k=="shortbow": return f'<path d="M236 120 C272 180 272 260 236 330" fill="none" stroke="#7a5030" stroke-width="7"/><path d="M236 120 L236 330" stroke="#eee" stroke-width="2"/>'+h(258,226)
    if k=="dagger": return f'<path d="M230 300 L250 250" stroke="#c8ccd2" stroke-width="7"/><path d="M220 296 L240 306" stroke="#4a3626" stroke-width="6"/>'+h(230,302)
    if k=="hammer": return f'<path d="M232 340 L232 210" stroke="#6a4a2a" stroke-width="8"/><rect x="208" y="190" width="48" height="26" rx="4" fill="#7a7e86"/>'+h(232,300)
    if k=="staff": return f'<path d="M234 340 L240 60" stroke="#6a4a2a" stroke-width="9"/><circle cx="240" cy="54" r="12" fill="{alt or "#9fe8d0"}"/><circle cx="240" cy="54" r="24" fill="{alt or "#9fe8d0"}" opacity=".35" stroke="none"/>'+h(236,300)
    if k=="sword": return f'<path d="M232 290 L232 50" stroke="#d8dde4" stroke-width="10"/><path d="M232 30 L238 50 L226 50 Z" fill="#d8dde4"/><path d="M212 292 L252 292" stroke="#b08a3a" stroke-width="8"/>'+h(232,306)
    return ""
def build(c):
    s=SK.get(c.get("skin","light"),c.get("skin"))
    out=c.get("back","")
    out+=hair_back(c.get("hairback",""),c.get("hc","#5a3a22"))
    if c.get("hat")=="hood": out+=hat("hood",c.get("hatc","#5a4a3a"))
    x0,x1=c.get("w",(38,262))
    out+=dome(c.get("body","#7a5a3a"),x0,x1,c.get("top",208))
    out+=c.get("torso","")
    out+=c.get("pre","")
    out+=head(s,c.get("big",False))+ears(s,c.get("pointy",False))
    out+=hair_front(c.get("hair","short"),c.get("hc","#5a3a22"))
    out+=extras_face(c.get("fx",[]))
    out+=brows(c.get("brow","flat"),c.get("bc",INK))+eyes(c.get("eyes","dot"))+NOSE
    out+=beard(c.get("beard",""),c.get("hc2",c.get("hc","#5a3a22")))
    out+=mouth(c.get("mouth","flat"))
    if c.get("hat") and c.get("hat")!="hood": out+=hat(c["hat"],c.get("hatc","#5a4a3a"),c.get("hatc2","#c84a4a"))
    if c.get("hat")=="hood": out+=f'<path d="M114 200 C108 160 112 120 124 108 M186 200 C192 160 188 120 176 108" fill="none" stroke="#000" opacity=".2" stroke-width="3"/>'
    out+=c.get("face2","")
    out+=weapon(c.get("wep",""),s,c.get("wepc",""))
    if c.get("lhand",True) and not c.get("wep","").startswith("shield"): out+=hand(70,296,s)
    elif c.get("wep","").startswith("shield"): out+=hand(96,292,s,10)
    out+=c.get("post","")
    return wrap(out)
# torso helpers
def V(c): return f'<path d="M122 212 L150 252 L178 212" fill="{c}"/>'
def belt(c="#3a2c22",y=300): return f'<path d="M46 {y} L254 {y}" stroke="{c}" stroke-width="10"/>'
def strap(c="#3a2c22"): return f'<path d="M84 230 L210 330" stroke="{c}" stroke-width="8"/>'
def apron(c="#efe8dc"): return f'<path d="M112 236 L188 236 L182 330 L118 330 Z" fill="{c}"/>'
def pauld(c="#9aa0a8"): return f'<path d="M40 252 C48 220 84 206 116 212 L110 256 C84 252 60 256 40 252 Z M260 252 C252 220 216 206 184 212 L190 256 C216 252 240 256 260 252 Z" fill="{c}"/>'
def fur(c="#b89a72"): return f'<path d="M76 236 C100 206 200 206 224 236 C200 226 100 226 76 236 Z M76 236 l10 -12 8 10 10 -12 8 12 10 -12 8 12 10 -12 8 12 10 -12 8 12 10 -12 8 10 10 -12 8 12" fill="{c}"/>'
def plate(c="#a8aeb6"): return f'<path d="M100 224 L200 224 L194 330 L106 330 Z" fill="{c}"/><path d="M150 224 L150 330" stroke="#000" opacity=".2" stroke-width="3"/>'
def stripes(c="#e8e2d4"): return ''.join(f'<path d="M{96-i*6} {256+i*22} L{204+i*6} {256+i*22}" stroke="{c}" stroke-width="6" opacity=".9"/>' for i in range(4))

# ---------- rarity gear
STEEL="#a8aeb6"; STEEL2="#7e848c"; LEATH="#8a5a32"; LEATH2="#6a4224"; GOLD="#d8b048"
def _paul(c,trim=None,big=False):
    y=250 if not big else 262
    s=f'<path d="M36 {y} C42 214 84 200 120 208 L114 {y+4} C86 {y} 60 {y+4} 36 {y} Z M264 {y} C258 214 216 200 180 208 L186 {y+4} C214 {y} 240 {y+4} 264 {y} Z" fill="{c}"/>'
    if big: s+=f'<path d="M44 232 C56 214 84 206 112 210 M256 232 C244 214 216 206 188 210" fill="none" stroke="{c}" stroke-width="0"/><path d="M40 240 C60 226 90 222 116 226 M260 240 C240 226 210 222 184 226" fill="none" stroke="#000" opacity=".2" stroke-width="3"/>'
    if trim: s+=f'<path d="M36 {y} C60 {y+4} 86 {y} 114 {y+4} M264 {y} C240 {y+4} 214 {y} 186 {y+4}" fill="none" stroke="{trim}" stroke-width="5"/>'
    return s
def body_armor(lv):
    if lv<=1: return ""
    if lv==2: return _paul(LEATH)+'<path d="M122 214 L178 214" stroke="'+LEATH2+'" stroke-width="6"/>'
    if lv==3: return (f'<path d="M96 222 L204 222 L198 336 L102 336 Z" fill="{LEATH}"/><path d="M104 262 L196 262 M106 300 L194 300" stroke="{LEATH2}" stroke-width="3"/>'
                      +''.join(f'<circle cx="{x}" cy="{y}" r="3" fill="#c8b070" stroke-width="1.5"/>' for x in (112,188) for y in (240,280,318))+_paul(LEATH2))
    if lv==4: return (f'<path d="M92 220 L208 220 L202 336 L98 336 Z" fill="{STEEL2}"/>'
                      +''.join(f'<circle cx="{x}" cy="{y}" r="2.6" fill="#5a5e66" stroke="none"/>' for x in range(104,200,12) for y in range(232,334,12))
                      +_paul(STEEL,big=True)+'<path d="M118 212 C130 226 170 226 182 212" fill="'+STEEL+'"/>')
    return (f'<path d="M94 218 L206 218 L200 336 L100 336 Z" fill="{STEEL}"/><path d="M150 218 L150 336" stroke="#000" opacity=".18" stroke-width="4"/>'
            f'<path d="M104 258 C130 270 170 270 196 258 M102 298 C130 310 170 310 198 298" fill="none" stroke="{STEEL2}" stroke-width="4"/>'
            f'<path d="M94 218 L206 218" stroke="{GOLD}" stroke-width="6"/>'+_paul(STEEL,GOLD,True)+f'<path d="M116 210 C130 230 170 230 184 210 L180 222 C168 236 132 236 120 222 Z" fill="{STEEL}"/>')
def helmet(lv):
    if lv<=1: return ""
    if lv==2: return f'<path d="M112 122 C110 90 130 78 150 78 C170 78 190 90 188 122 Z" fill="{LEATH}"/><path d="M110 122 L190 122" stroke-width="6"/>'
    if lv==3: return f'<path d="M114 118 C112 86 130 74 150 74 C170 74 188 86 186 118 Z" fill="{STEEL}"/><ellipse cx="150" cy="120" rx="58" ry="9" fill="{STEEL2}"/>'
    if lv==4: return (f'<path d="M108 136 C104 86 128 70 150 70 C172 70 196 86 192 136 L182 136 L182 118 L118 118 L118 136 Z" fill="{STEEL}"/>'
                      f'<path d="M146 118 L154 118 L154 138 L146 138 Z" fill="{STEEL2}" stroke-width="3"/><path d="M108 118 L192 118" stroke-width="5"/>'
                      f'<path d="M108 136 C108 160 114 172 120 176 L122 140 Z M192 136 C192 160 186 172 180 176 L178 140 Z" fill="{STEEL}"/>')
    return (f'<path d="M106 138 C100 84 126 66 150 66 C174 66 200 84 194 138 L182 138 L182 116 L118 116 L118 138 Z" fill="{STEEL}"/>'
            f'<path d="M106 116 L194 116" stroke="{GOLD}" stroke-width="6"/><path d="M150 66 L150 116" stroke="{GOLD}" stroke-width="5"/>'
            f'<path d="M106 138 C106 166 114 178 122 182 L122 140 Z M194 138 C194 166 186 178 178 182 L178 140 Z" fill="{STEEL}"/>'
            f'<path d="M150 66 C146 40 166 20 196 18 C182 30 172 46 168 72 Z" fill="#b8262a"/>')
def shield_lv(lv,col="#3a5a8a"):
    if lv<=1: return f'<path d="M30 250 L98 250 L98 326 L30 326 Z" fill="#a07a4a"/><path d="M30 274 L98 274 M30 300 L98 300" stroke="#6a4a2a" stroke-width="3"/>'
    if lv==2: return '<circle cx="64" cy="288" r="42" fill="#8a6a42"/><path d="M30 274 L98 274 M26 294 L102 294 M30 314 L98 314" stroke="#000" opacity=".22" stroke-width="3"/><circle cx="64" cy="290" r="11" fill="#9aa0a6"/>'
    if lv==3: return '<circle cx="64" cy="288" r="46" fill="#8a6a42"/><circle cx="64" cy="288" r="46" fill="none" stroke="#8a8f96" stroke-width="7"/><path d="M64 244 L64 332 M20 288 L108 288" stroke="#7a7e86" stroke-width="5"/><circle cx="64" cy="288" r="12" fill="#b8bcc2"/>'
    if lv==4: return f'<path d="M24 228 L104 228 L102 288 C98 320 80 338 64 346 C48 338 30 320 26 288 Z" fill="{col}"/><path d="M24 228 L104 228 L102 288 C98 320 80 338 64 346 C48 338 30 320 26 288 Z" fill="none" stroke="{STEEL}" stroke-width="6"/><path d="M64 248 L64 318 M42 272 L86 272" stroke="#e8e2d4" stroke-width="7"/>'
    return (f'<path d="M18 222 L110 222 L108 286 C104 322 84 342 64 350 C44 342 24 322 20 286 Z" fill="#8a1e2a"/>'
            f'<path d="M18 222 L110 222 L108 286 C104 322 84 342 64 350 C44 342 24 322 20 286 Z" fill="none" stroke="{GOLD}" stroke-width="7"/>'
            f'<path d="M64 244 l14 18 -14 30 -14 -30z" fill="{GOLD}"/><path d="M40 300 L88 300" stroke="{GOLD}" stroke-width="4"/>')
HEAVY={"盾":0,"槍":0,"弓":1,"斥候":1,"技師":1}
def gear(c):
    st=c.get("star",1); job=c.get("job","")
    if c.get("noarmor"): return "","",""
    lv=max(1,st-HEAVY.get(job,1))
    if st>=5 and job=="盾": lv=5
    body="" if c.get("hasarmor") else c.get("gearbody",body_armor(lv))
    hl=lv if job in ("盾","槍") else max(1,lv-1)
    helm="" if c.get("hat") or c.get("nohelm") else c.get("gearhelm",helmet(hl))
    sh=""
    if job=="盾" or (job=="槍" and st>=4): sh=shield_lv(st,c.get("body","#3a5a8a"))
    if "gearshield" in c: sh=c["gearshield"]
    return body,helm,sh
_build=build
def build(c):
    body,helm,sh=gear(c)
    if sh:
        c=dict(c); c["wep"]=c.get("wep","") if not c.get("wep","").startswith("shield") else ""; c["lhand"]=False
        c["post"]=sh+hand(98,290,SK.get(c.get("skin","light"),c.get("skin")),10)+c.get("post","")
        if "shield" in c.get("post","")[:0]: pass
    if body: c=dict(c); c["torso"]=body+c.get("torso","")
    if helm: c=dict(c); c["face2"]=c.get("face2","")+helm
    return _build(c)
