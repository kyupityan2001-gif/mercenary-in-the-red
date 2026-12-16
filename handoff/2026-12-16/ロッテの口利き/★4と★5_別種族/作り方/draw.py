import cairosvg, io
from PIL import Image
INK="#1f1a17"
def wrap(inner): return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 300 360" width="300" height="360"><ellipse cx="150" cy="342" rx="108" ry="9" fill="#000" opacity=".16"/><g stroke="{INK}" stroke-width="4.5" stroke-linejoin="round" stroke-linecap="round">{inner}</g></svg>'
def dome(c, x0=38, x1=262, top=208):
    return (f'<path d="M{x0} 340 C{x0} 255 {x0+40} {top} 150 {top} C{x1-40} {top} {x1} 255 {x1} 340 Z" fill="{c}"/>'
            f'<path d="M205 {top+6} C{x1-12} {top+30} {x1-4} 280 {x1-4} 338 L222 338 C226 290 222 245 205 {top+6} Z" fill="#000" opacity=".13" stroke="none"/>')
def hand(x,y,c,r=11): return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{c}"/>'
C={}
# ---- 折れ牙のグロムバク (orc, ★5, shield)
G="#7da24c"; G2="#5f8238"
C["gromubak"]=(
 dome("#5a4a3c",30,270,204)+
 '<path d="M30 300 C60 296 100 300 120 306 L118 340 L30 340 Z" fill="#6e5b48" stroke-width="3"/>'
 '<path d="M44 236 C60 206 100 196 130 206 L120 250 C96 248 66 250 44 236 Z M256 236 C240 206 200 196 170 206 L180 250 C204 248 234 250 256 236 Z" fill="#8a7a66"/>'
 '<path d="M52 228 l10 -12 8 12 10 -14 8 14 10 -12 8 14 M248 228 l-10 -12 -8 12 -10 -14 -8 14 -10 -12 -8 14" fill="none" stroke-width="3"/>'
 '<path d="M150 250 L150 340 M110 260 L190 330 M190 260 L110 330" stroke="#3a2c22" stroke-width="8"/>'
 '<circle cx="150" cy="295" r="12" fill="#9aa0a6"/>'
 '<rect x="134" y="182" width="32" height="30" rx="6" fill="'+G+'"/>'
 '<path d="M100 128 L58 104 L84 150 Z M200 128 L242 104 L216 150 Z" fill="'+G+'"/>'
 '<path d="M70 112 L88 136 M230 112 L212 136" stroke="'+G2+'" stroke-width="3"/>'
 '<path d="M100 140 C96 96 120 78 150 78 C180 78 204 96 200 140 C202 176 184 196 150 198 C116 196 98 176 100 140 Z" fill="'+G+'"/>'
 '<path d="M136 80 C140 60 160 60 164 80 C172 66 170 48 158 40" fill="#c9c5bd"/><path d="M146 66 L156 70" stroke-width="3"/>'
 '<path d="M116 124 L142 130 M184 124 L158 130" stroke-width="6"/>'
 '<ellipse cx="130" cy="138" rx="6" ry="5" fill="#f2c44a"/><ellipse cx="170" cy="138" rx="6" ry="5" fill="#f2c44a"/><circle cx="130" cy="138" r="2.4" fill="'+INK+'" stroke="none"/><circle cx="170" cy="138" r="2.4" fill="'+INK+'" stroke="none"/>'
 '<path d="M178 108 L190 150" stroke="#4a6a2a" stroke-width="3"/>'
 '<path d="M144 150 L142 160 L156 160 L154 150" fill="'+G2+'" stroke-width="3"/>'
 '<path d="M122 176 C136 184 164 184 178 176" fill="none"/>'
 '<path d="M128 180 L124 160 L136 176 Z" fill="#f2ead8" stroke-width="3"/><path d="M172 180 L174 170 L166 178 Z" fill="#f2ead8" stroke-width="3"/>'
 # patched big shield
 '<circle cx="232" cy="282" r="58" fill="#7a5634"/><path d="M200 236 L196 330 M232 224 L232 340 M264 236 L268 330" stroke="#5a3e24" stroke-width="3"/>'
 '<rect x="242" y="250" width="30" height="24" fill="#9a7a50" stroke-width="3" transform="rotate(10 257 262)"/><rect x="196" y="290" width="26" height="20" fill="#8a8f96" stroke-width="3" transform="rotate(-8 209 300)"/>'
 '<circle cx="232" cy="282" r="12" fill="#9aa0a6"/>'
 +hand(186,300,G,13))
# ---- 夜更かし伯爵カジミール (vampire, ★5, scout)
P="#e9e4ee"
C["kasimir"]=(
 '<path d="M236 330 L244 60" stroke-width="5"/><path d="M244 60 C232 110 228 200 236 290 C246 200 254 110 244 60 Z" fill="#2a2030"/><path d="M238 120 L250 122 M236 180 L252 182" stroke="#6a1c28" stroke-width="3"/><circle cx="244" cy="54" r="5" fill="#c9a24a" stroke-width="2.5"/>'
 +dome("#232036",38,262,206)+
 '<path d="M38 340 C38 270 60 226 100 212 L120 340 Z M262 340 C262 270 240 226 200 212 L180 340 Z" fill="#6a1c28"/>'
 '<path d="M120 212 L150 290 L180 212" fill="#e8e0d4"/><path d="M138 224 L150 246 L162 224 L150 232 Z" fill="#a01c2c" stroke-width="3"/>'
 '<path d="M100 214 L136 300 M200 214 L164 300" fill="none" stroke="#3a344c" stroke-width="3"/>'
 '<path d="M60 330 l8 -10 6 10 8 -10 6 10 M220 330 l8 -10 6 10 8 -10 6 10" fill="none" stroke="#3a344c" stroke-width="3"/>'
 '<circle cx="160" cy="268" r="3" fill="#c9a24a" stroke-width="2"/><circle cx="160" cy="292" r="3" fill="#c9a24a" stroke-width="2"/>'
 '<rect x="136" y="180" width="28" height="32" rx="6" fill="'+P+'"/>'
 '<path d="M112 136 C110 94 128 78 150 78 C172 78 190 94 188 136 C188 172 172 194 150 196 C128 194 112 172 112 136 Z" fill="'+P+'"/>'
 '<path d="M110 128 C104 84 130 66 150 66 C170 66 196 84 190 128 C184 104 168 96 158 96 L150 112 L142 96 C132 96 116 104 110 128 Z" fill="#1c1824"/>'
 '<path d="M118 124 L140 130 M182 124 L160 130" stroke-width="4"/>'
 '<ellipse cx="132" cy="140" rx="7" ry="4.5" fill="#d8283a"/><ellipse cx="168" cy="140" rx="7" ry="4.5" fill="#d8283a"/>'
 '<path d="M150 146 L146 162 L152 164" fill="none" stroke-width="3"/>'
 '<path d="M136 176 Q150 184 164 176" fill="none" stroke-width="4"/><path d="M140 178 L142 186 L145 179 M160 178 L158 186 L155 179" fill="#fff" stroke-width="2"/>'
 '<path d="M140 156 C134 160 128 160 124 156" fill="none" stroke="#c8c0d0" stroke-width="2"/>'
 # wine glass in left hand
 '<path d="M70 250 C70 270 96 270 96 250 Z" fill="#8a1426" stroke-width="3"/><path d="M83 266 L83 286 M74 288 L92 288" stroke-width="3"/>'
 +hand(83,298,"#f4f2f0",12)+hand(232,300,"#f4f2f0",12))
# ---- 雷呼びのエウフェミア (mage, ★5)
S="#f0c8a4"
C["euphemia"]=(
 '<path d="M244 342 L256 64" stroke="#5a3e24" stroke-width="10"/><path d="M244 342 L256 64" stroke="'+INK+'" stroke-width="2" opacity=".0"/>'
 '<path d="M256 64 C240 54 238 36 252 26 C262 34 276 34 284 24 C292 40 280 58 256 64 Z" fill="#6a4a2a"/>'
 '<circle cx="262" cy="40" r="22" fill="#9fd8ff" opacity=".45" stroke="none"/>'
 '<path d="M262 22 L254 40 L266 40 L256 60" fill="none" stroke="#ffe46a" stroke-width="5"/>'
 +dome("#2f4a7a",38,262,206)+
 '<path d="M150 210 L150 340" stroke="#e8c44a" stroke-width="4"/>'
 '<path d="M60 300 L84 286 L76 306 L100 296" fill="none" stroke="#e8c44a" stroke-width="4"/><path d="M200 320 L220 306 L214 326 L236 316" fill="none" stroke="#e8c44a" stroke-width="4"/>'
 '<path d="M110 212 C120 238 180 238 190 212" fill="#22385e"/>'
 '<rect x="136" y="180" width="28" height="32" rx="6" fill="'+S+'"/>'
 # spiky hair
 '<path d="M100 150 L76 120 L104 116 L84 84 L116 92 L112 56 L138 78 L150 44 L162 78 L188 56 L184 92 L216 84 L196 116 L224 120 L200 150 Z" fill="#e8e2d8"/>'
 '<path d="M114 140 C114 100 130 88 150 88 C170 88 186 100 186 140 C186 176 170 194 150 196 C130 194 114 176 114 140 Z" fill="'+S+'"/>'
 # scorched tricorn
 '<path d="M90 96 C110 80 190 80 210 96 C196 104 180 98 150 98 C120 98 104 104 90 96 Z" fill="#2a2a3a"/>'
 '<path d="M110 92 C112 60 130 44 150 40 C170 44 188 60 190 92 Z" fill="#33334a"/>'
 '<path d="M168 52 C176 60 180 70 180 82 M120 70 C126 66 132 70 128 76" fill="none" stroke="#111" stroke-width="3"/><circle cx="176" cy="44" r="5" fill="#777" opacity=".6" stroke="none"/><circle cx="184" cy="34" r="4" fill="#888" opacity=".5" stroke="none"/>'
 '<path d="M124 128 L142 132 M176 128 L158 132" stroke-width="4"/>'
 '<ellipse cx="134" cy="142" rx="5" ry="6" fill="'+INK+'"/><ellipse cx="166" cy="142" rx="5" ry="6" fill="'+INK+'"/><circle cx="133" cy="140" r="1.8" fill="#9fd8ff" stroke="none"/><circle cx="165" cy="140" r="1.8" fill="#9fd8ff" stroke="none"/>'
 '<path d="M150 148 Q146 160 152 162" fill="none" stroke-width="3"/><path d="M138 176 Q150 170 164 176" fill="none" stroke-width="4"/>'
 '<path d="M124 156 C130 160 136 160 140 158 M160 158 C164 160 170 160 176 156" fill="none" stroke="#d6a684" stroke-width="2"/>'
 +hand(70,296,S)+hand(246,300,S,12))
# ---- 皿洗いのブルガ (orc, ★4, shield)
C["bulga"]=(
 dome(G,34,266,208)+
 '<path d="M110 212 L110 340 L190 340 L190 212 C176 218 124 218 110 212 Z" fill="#8a6e52"/>'
 '<path d="M118 250 L182 250 L176 312 L124 312 Z" fill="#f2ece0"/><path d="M118 250 L106 214 M182 250 L194 214" fill="none" stroke="#f2ece0" stroke-width="6"/>'
 '<path d="M140 270 C140 262 150 262 150 270 C150 262 160 262 160 270 C160 280 150 286 150 290 C150 286 140 280 140 270 Z" fill="#d86a6a" stroke-width="2.5"/>'
 '<path d="M38 300 C50 270 70 260 92 262 M262 300 C250 270 230 260 208 262" fill="none" stroke="'+G2+'" stroke-width="3"/>'
 '<path d="M200 208 C226 204 246 222 246 246 L228 250 C226 236 216 226 200 224 Z" fill="#ddd2bc"/>'
 '<rect x="134" y="182" width="32" height="30" rx="6" fill="'+G+'"/>'
 '<path d="M104 132 L66 118 L92 156 Z M196 132 L234 118 L208 156 Z" fill="'+G+'"/>'
 '<path d="M102 140 C98 98 122 82 150 82 C178 82 202 98 198 140 C200 176 182 196 150 198 C118 196 100 176 102 140 Z" fill="'+G+'"/>'
 '<path d="M112 104 C126 88 174 88 188 104 C170 98 130 98 112 104 Z" fill="#3a2a22"/>'
 '<path d="M120 128 Q132 122 142 130 M180 128 Q168 122 158 130" fill="none" stroke-width="4"/>'
 '<ellipse cx="131" cy="140" rx="5" ry="6" fill="'+INK+'"/><ellipse cx="169" cy="140" rx="5" ry="6" fill="'+INK+'"/>'
 '<path d="M144 152 L142 160 L156 160 L154 152" fill="'+G2+'" stroke-width="3"/>'
 '<path d="M126 174 Q150 188 174 174" fill="none" stroke-width="4"/>'
 '<path d="M132 178 L130 166 L140 180 Z M168 178 L170 166 L160 180 Z" fill="#f2ead8" stroke-width="2.5"/>'
 '<circle cx="118" cy="164" r="8" fill="#d86a6a" opacity=".35" stroke="none"/><circle cx="182" cy="164" r="8" fill="#d86a6a" opacity=".35" stroke="none"/>'
 # round wooden shield (old tub lid) + dish in other hand
 '<circle cx="62" cy="286" r="44" fill="#a07a4a"/><path d="M28 270 L96 270 M24 290 L100 290 M30 310 L94 310" stroke="#7a5634" stroke-width="3"/><rect x="54" y="278" width="16" height="16" rx="3" fill="#6a6f76"/>'
 '<ellipse cx="236" cy="290" rx="28" ry="10" fill="#f4f0e8"/><ellipse cx="236" cy="288" rx="16" ry="5" fill="none" stroke="#9ab0c8" stroke-width="2"/>'
 +hand(236,304,G,13))
# ---- すばしこいズィク (goblin, ★4, scout)
GG="#9bbf4a"
C["zik"]=(
 '<path d="M90 340 C90 280 110 250 150 250 C190 250 210 280 210 340 Z" fill="#5a4636"/>'
 '<path d="M196 256 C206 280 208 310 206 338 L186 338 C190 300 188 276 182 256 Z" fill="#000" opacity=".13" stroke="none"/>'
 '<path d="M100 300 L200 262" stroke="#3a2a1e" stroke-width="7"/>'
 '<path d="M118 254 L150 290 L182 254" fill="#7a2a2a"/>'
 '<path d="M226 250 L250 300" stroke="#9aa0a6" stroke-width="6"/><path d="M220 246 L234 254" stroke="#4a3626" stroke-width="7"/>'
 +hand(222,248,GG,10)+
 '<rect x="138" y="226" width="24" height="28" rx="5" fill="'+GG+'"/>'
 '<path d="M118 178 L40 146 L104 206 Z M182 178 L260 146 L196 206 Z" fill="'+GG+'"/>'
 '<path d="M60 156 L100 188 M240 156 L200 188" stroke="#7a9a36" stroke-width="3"/><circle cx="252" cy="152" r="6" fill="none" stroke="#e8c44a" stroke-width="3"/>'
 '<path d="M112 186 C110 154 128 140 150 140 C172 140 190 154 188 186 C188 214 172 232 150 234 C128 232 112 214 112 186 Z" fill="'+GG+'"/>'
 # oversized floppy hat
 '<path d="M92 160 C100 118 130 96 158 92 C186 90 214 112 214 150 C200 140 176 130 150 130 C124 130 106 144 92 160 Z" fill="#6a3a5a"/>'
 '<path d="M158 92 C176 70 200 64 218 76 C204 80 196 88 194 100" fill="#6a3a5a"/><circle cx="220" cy="74" r="7" fill="#e8c44a"/>'
 '<ellipse cx="134" cy="180" rx="11" ry="10" fill="#ffe46a"/><ellipse cx="166" cy="180" rx="11" ry="10" fill="#ffe46a"/><ellipse cx="136" cy="181" rx="3" ry="5" fill="'+INK+'" stroke="none"/><ellipse cx="164" cy="181" rx="3" ry="5" fill="'+INK+'" stroke="none"/>'
 '<path d="M150 186 L144 202 L156 202 Z" fill="#88aa3a" stroke-width="3"/>'
 '<path d="M132 214 Q150 226 168 214" fill="none" stroke-width="4"/><path d="M138 216 L140 224 L144 218 M162 216 L160 224 L156 218" fill="#fff" stroke-width="2"/>'
 # rings on fingers (left hand)
 +hand(84,300,GG,11)+'<circle cx="78" cy="292" r="4" fill="#e8c44a" stroke-width="2"/><circle cx="90" cy="292" r="4" fill="#e8c44a" stroke-width="2"/><circle cx="84" cy="306" r="4" fill="#9fd8ff" stroke-width="2"/>'
 '<path d="M84 312 C80 324 92 330 96 320" fill="none" stroke="#e8c44a" stroke-width="3"/>')
# ---- 灯し屋のテオバルト (mage, ★4)
S2="#ecc09a"
C["theobald"]=(
 dome("#6a5a4a",40,260,210)+
 '<path d="M90 250 C100 270 110 300 108 340 M210 250 C200 270 190 300 192 340" fill="none" stroke="#4a3e32" stroke-width="3"/>'
 '<circle cx="110" cy="300" r="10" fill="#3a302a" opacity=".5" stroke="none"/><circle cx="196" cy="260" r="8" fill="#3a302a" opacity=".5" stroke="none"/>'
 '<path d="M60 300 L240 300" stroke="#3a2c22" stroke-width="10"/>'
 # lantern at waist
 '<path d="M188 300 L188 312" stroke-width="3"/><rect x="176" y="312" width="24" height="30" rx="4" fill="#ffd66a"/><path d="M176 322 L200 322 M188 312 L188 342" stroke-width="2.5"/><path d="M172 312 L204 312 L196 304 L180 304 Z" fill="#5a4a3a" stroke-width="3"/>'
 '<circle cx="188" cy="328" r="22" fill="#ffd66a" opacity=".3" stroke="none"/>'
 '<rect x="136" y="182" width="28" height="30" rx="6" fill="'+S2+'"/>'
 '<path d="M114 140 C114 100 130 86 150 86 C170 86 186 100 186 140 C186 176 170 194 150 196 C130 194 114 176 114 140 Z" fill="'+S2+'"/>'
 '<path d="M112 140 C104 96 126 74 150 74 C174 74 196 96 188 140 C182 112 176 104 170 102 C150 112 130 108 124 102 C118 108 116 120 112 140 Z" fill="#6a4a32"/>'
 '<path d="M118 92 C112 84 116 76 124 78" fill="none" stroke="#6a4a32" stroke-width="5"/>'
 '<path d="M124 126 L142 128 M176 126 L158 128" stroke-width="4"/><path d="M130 122 L136 118 M170 122 L164 118" stroke="#333" stroke-width="2"/>'
 '<ellipse cx="134" cy="140" rx="4.5" ry="5.5" fill="'+INK+'"/><ellipse cx="166" cy="140" rx="4.5" ry="5.5" fill="'+INK+'"/>'
 '<circle cx="134" cy="152" r="12" fill="#cfe8ff" opacity=".35" stroke-width="3"/><circle cx="166" cy="152" r="12" fill="#cfe8ff" opacity=".35" stroke-width="3"/><path d="M146 152 L154 152" stroke-width="3"/>'
 '<path d="M150 158 Q146 168 152 170" fill="none" stroke-width="3"/><path d="M140 180 Q150 186 160 180" fill="none" stroke-width="4"/>'
 '<path d="M118 120 L124 116 M176 116 L182 120" stroke="#2a2420" stroke-width="2"/>'
 '<circle cx="124" cy="170" r="4" fill="#3a302a" opacity=".45" stroke="none"/>'
 # finger with tiny flame
 +hand(78,270,S2)+'<path d="M80 258 L82 238" stroke-width="5"/>'
 '<circle cx="82" cy="222" r="18" fill="#ffb84a" opacity=".35" stroke="none"/><path d="M82 236 C72 228 76 216 82 206 C88 216 92 228 82 236 Z" fill="#ffb84a" stroke-width="3"/><path d="M82 232 C78 228 80 222 82 218 C84 222 86 228 82 232 Z" fill="#fff2b0" stroke="none"/>'
 +hand(226,292,S2))
NAMES=[("gromubak","折れ牙のグロムバク","★5 オーク・盾"),("kasimir","夜更かし伯爵カジミール","★5 吸血鬼・斥候"),("euphemia","雷呼びのエウフェミア","★5 魔法使い"),
       ("bulga","皿洗いのブルガ","★4 オーク・盾"),("zik","すばしこいズィク","★4 ゴブリン・斥候"),("theobald","灯し屋のテオバルト","★4 魔法使い")]
