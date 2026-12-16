from PIL import Image, ImageDraw
S=Image.open('/mnt/user-data/uploads/4c055584-image.png').convert('RGBA')
def lines(L,out):
    o=Image.new('RGBA',S.size); d=ImageDraw.Draw(o)
    for (x0,y0,x1,y1),a in L: d.line((x0,y0,x1,y1),fill=(226,184,84,a),width=3 if a>200 else 2)
    im=S.copy(); im.alpha_composite(o); im.convert('RGB').save(out)
G=230
L=[((240,312,1200,312),G),
   ((1420,450,1420,675),G),((1580,450,1580,675),G),
   ((1370,700,1370,745),G),
   ((1260,752,1740,752),G),((1260,842,1740,842),G),
   ((1226,300,1226,1010),G)]
for y in (460,650,840): L.append(((200,y,1190,y),150))
for x in (350,510,670,830,990): L.append(((x,470,x,640),90)); L.append(((x,660,x,830),90))
lines(L,'/tmp/mk/sikiri/地図_仕切り.png')
