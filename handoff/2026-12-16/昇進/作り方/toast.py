import sys; sys.path.insert(0,'/tmp/mk')
from pbase import f,R,MIN,GOLD,W
from PIL import Image, ImageDraw, ImageFilter
im=Image.open('/tmp/mk/promo/勝利.png').convert('RGBA')
def sh(xy,t,ft,fill=W,anchor='la'):
    d=ImageDraw.Draw(im); x,y=xy
    for ox,oy in ((2,2),(0,2),(2,0)): d.text((x+ox,y+oy),t,font=ft,fill=(0,0,0,220),anchor=anchor)
    d.text((x,y),t,font=ft,fill=fill,anchor=anchor)
def toast(x0,y0,alpha=1.0,dx=0):
    x0+=dx; w,h=470,136
    p=Image.new('RGBA',im.size); d=ImageDraw.Draw(p)
    for i in range(w):  # left fades in
        a=int(232*min(1,i/60)); d.line((x0+i,y0,x0+i,y0+h),fill=(14,11,8,a))
    d.line((x0+30,y0,x0+w,y0),fill=GOLD,width=2); d.line((x0+30,y0+h,x0+w,y0+h),fill=GOLD,width=2)
    g=Image.new('RGBA',im.size); ImageDraw.Draw(g).ellipse((x0+30,y0+14,x0+130,y0+114),fill=(255,200,90,120)); p.alpha_composite(g.filter(ImageFilter.GaussianBlur(14)))
    m=Image.open('/tmp/dev/images/ui/medal.png').convert('RGBA').resize((92,92),Image.LANCZOS); p.alpha_composite(m,(x0+34,y0+18))
    if alpha<1: p.putalpha(p.getchannel('A').point(lambda v:int(v*alpha)))
    im.alpha_composite(p)
    if alpha==1:
        sh((x0+146,y0+16),'勲章を手に入れた',f(22,R),GOLD)
        sh((x0+146,y0+40),'死霊祓い',f(42,MIN))
        sh((x0+146,y0+100),'死霊術師を倒す',f(20,R),(200,195,185))
toast(1420,820)
im.convert('RGB').save('/tmp/mk/promo/勲章の知らせ.png')
