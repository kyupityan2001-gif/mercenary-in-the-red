from PIL import Image, ImageDraw
S=Image.open('/mnt/user-data/uploads/4c055584-image.png').convert('RGBA')
def lines(L,out):
    o=Image.new('RGBA',S.size); d=ImageDraw.Draw(o)
    for (x0,y0,x1,y1),a in L: d.line((x0,y0,x1,y1),fill=(226,184,84,a),width=2 if a>120 else 1)
    im=S.copy(); im.alpha_composite(o); im.convert('RGB').save(out)
L=[((240,312,1200,312),110),            # 状態のアイコンの下
   ((1420,455,1420,670),80),((1580,455,1580,670),80),   # 敵どうしの間
   ((1370,702,1370,742),80),            # 金 と 戦功 の間
   ((1260,752,1740,752),80),            # 金・戦功 と 装備が出やすい の間
   ((1260,842,1740,842),80),            # 落とす物 と 群れが多い の間
   ((1200,250,1200,312),0)]
# 地図の段の間（横に並ぶマスの段ごと）
for y in (460,650,840): L.append(((200,y,1190,y),45))
lines(L,'/tmp/mk/sikiri/地図_仕切り.png')
