import sys; sys.path.insert(0,'/tmp/stand'); sys.path.insert(0,'/tmp/epic')
from common import svg, raw, F, F2, INK
from figs import *
from PIL import Image, ImageDraw, ImageFont, ImageFilter
VB=(-60,-80,480,1110); CW,CH=720,1665
def fig(inner,extra=''):
    return svg(inner+extra,CW,CH,VB)
figs=[("vil",vil,'',"戦の神と呼ばれた男","負け知らずのヴィルフリート"),("ilsa",ilsa,ilsa_fx,"ほんものの魔法使い","「鱗の手」イルザ"),("wurm",wurm,'',"人の姿をした、最古の竜","ヴルム")]
out=[]
for key,inner,ex,t,n in figs:
    im=fig(inner,ex); im.save(f"/tmp/stand/{key}_stand.png"); out.append((im,t,n))
    open(f"/tmp/stand/{key}_stand.svg","w").write(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{VB[0]} {VB[1]} {VB[2]} {VB[3]}" width="{CW}" height="{CH}"><g stroke="{INK}" stroke-width="5" stroke-linejoin="round" stroke-linecap="round">{inner}{ex}</g></svg>')
W,H=3*CW+120,CH+220
sh=Image.new("RGB",(W,H),(239,233,222)); d=ImageDraw.Draw(sh)
ft=ImageFont.truetype(F2,34); fn=ImageFont.truetype(F,50); fs=ImageFont.truetype(F,40)
for i,(im,t,n) in enumerate(out):
    x=60+i*CW; gy=60+int((1002-VB[1])/VB[3]*CH)
    d.ellipse((x+CW*0.18,gy-18,x+CW*0.82,gy+22),fill=(220,212,198))
    sh.paste(im,(x,60),im)
    for txt,f,y,c in [("★★★★★★",fs,H-170,(200,150,40)),(t,ft,H-120,(110,95,80)),(n,fn,H-80,(36,31,28))]:
        w=d.textlength(txt,font=f); d.text((x+(CW-w)/2,y),txt,font=f,fill=c)
sh.save("/tmp/stand/lineup.png")
sh.resize((W//2,H//2)).save("/tmp/stand/lineup_small.png")
