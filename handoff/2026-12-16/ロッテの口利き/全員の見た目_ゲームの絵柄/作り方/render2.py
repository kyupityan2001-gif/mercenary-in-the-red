import sys,io; sys.path.insert(0,'/tmp/races')
from roster import *
import cairosvg
from PIL import Image, ImageDraw, ImageFont
F="/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc"
import os; os.makedirs('/tmp/races/all',exist_ok=True)
fn=ImageFont.truetype(F,26); ft=ImageFont.truetype(F,20); fh=ImageFont.truetype(F,44)
extra={5:[("gromubak","折れ牙のグロムバク","オーク・盾"),("kasimir","夜更かし伯爵カジミール","吸血鬼・斥候"),("euphemia","雷呼びのエウフェミア","魔法使い")],
       4:[("bulga","皿洗いのブルガ","オーク・盾"),("zik","すばしこいズィク","ゴブリン・斥候"),("theobald","灯し屋のテオバルト","魔法使い")]}
for st in [6,5,4,3,2,1]:
    items=[]
    for s,k,n,sub,c in R:
        if s!=st: continue
        svg=build(c); open(f'/tmp/races/all/{k}.svg','w').write(svg)
        cairosvg.svg2png(bytestring=svg.encode(),write_to=f'/tmp/races/all/{k}.png',output_width=300,output_height=360)
        items.append((k,n,sub))
    for k,n,sub in extra.get(st,[]):
        import draw, gen
        body=draw.C[k]
        if k=="bulga": body=body.replace(draw.dome(draw.G if hasattr(draw,'G') else "#7da24c",34,266,208), draw.dome("#7da24c",34,266,208)+gen.body_armor(4),1)
        svg=draw.wrap(body); open(f'/tmp/races/all/{k}.svg','w').write(svg)
        cairosvg.svg2png(bytestring=svg.encode(),write_to=f'/tmp/races/all/{k}.png',output_width=300,output_height=360)
        items.append((k,n,sub))
    cols=4 if len(items)>3 else 3; rows=(len(items)+cols-1)//cols
    CW,CH=300,360+70; W=cols*CW+40; H=rows*CH+110
    sh=Image.new('RGB',(W,H),(232,226,214)); d=ImageDraw.Draw(sh)
    t="★"*st+f"　{len(items)}人"; w=d.textlength(t,font=fh); d.text(((W-w)/2,26),t,font=fh,fill=(160,110,30))
    for i,(k,n,sub) in enumerate(items):
        im=Image.open(f'/tmp/races/all/{k}.png').convert('RGBA'); x=20+(i%cols)*CW; y=100+(i//cols)*CH
        sh.paste(im,(x,y),im)
        f1=fn; sz=26
        while d.textlength(n,font=f1)>CW-12: sz-=2; f1=ImageFont.truetype(F,sz)
        for txt,f,yy,cl in [(n,f1,y+356,(36,31,28)),(sub,ft,y+390,(120,100,80))]:
            ww=d.textlength(txt,font=f); d.text((x+(CW-ww)/2,yy),txt,font=f,fill=cl)
    sh.save(f'/tmp/races/all/sheet_{st}.png')
print(len(R))
