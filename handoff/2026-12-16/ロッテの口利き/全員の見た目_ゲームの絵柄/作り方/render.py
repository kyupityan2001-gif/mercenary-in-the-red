import sys; sys.path.insert(0,'/tmp/races')
from draw import *
from PIL import ImageDraw, ImageFont
F="/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc"
ims=[]
for k,n,t in NAMES:
    s=wrap(C[k]); open(f"/tmp/races/{k}.svg","w").write(s)
    cairosvg.svg2png(bytestring=s.encode(),write_to=f"/tmp/races/{k}.png",output_width=300,output_height=360)
    ims.append((Image.open(io.BytesIO(cairosvg.svg2png(bytestring=s.encode(),output_width=600,output_height=720))).convert("RGBA"),n,t))
W=3*600+80; H=2*(720+110)+40
sh=Image.new("RGB",(W,H),(232,226,214)); d=ImageDraw.Draw(sh)
fn=ImageFont.truetype(F,40); ft=ImageFont.truetype(F,30)
for i,(im,n,t) in enumerate(ims):
    x=40+(i%3)*600; y=20+(i//3)*(720+110)
    sh.paste(im,(x,y),im)
    for txt,f,yy,c in [(n,fn,y+712,(36,31,28)),(t,ft,y+766,(120,100,80))]:
        w=d.textlength(txt,font=f); d.text((x+(600-w)/2,yy),txt,font=f,fill=c)
sh.save("/tmp/races/sheet.png"); sh.resize((W//2,H//2)).save("/tmp/races/sheet_small.png")
