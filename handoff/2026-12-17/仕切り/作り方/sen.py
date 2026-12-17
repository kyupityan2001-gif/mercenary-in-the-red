from PIL import Image, ImageDraw
import math
S=Image.open('/mnt/user-data/uploads/cdd8d528-image.png').convert('RGB')
E=[(0,258,258),(0,258,403),(0,547,547),(0,547,691),(0,691,691),(0,691,835),(0,835,835),(0,979,835),(0,979,979),
   (1,258,258),(1,403,258),(1,403,403),(1,547,403),(1,547,691),(1,691,835),(1,835,979),(1,979,1123),
   (2,258,258),(2,403,258),(2,691,691),(2,835,691),(2,835,979),(2,979,979),(2,1123,1123)]
start=[362,560,757]; end=[420,618,815]
def yellow(r,a,b):
    n=0
    for i in range(30):
        t=(i+0.5)/30; x=int(a+(b-a)*t); y=int(start[r]+(end[r]-start[r])*t)
        for dx in (-2,0,2):
            p=S.getpixel((x+dx,y))
            if p[0]>150 and p[1]>120 and p[2]<90: n+=1;break
    return n>6
im=S.convert('RGBA'); o=Image.new('RGBA',im.size); d=ImageDraw.Draw(o)
def dashed(p,q,col,w,dash=12,gap=8):
    L=math.dist(p,q); ux=(q[0]-p[0])/L; uy=(q[1]-p[1])/L; s=0
    while s<L:
        e=min(s+dash,L); d.line((p[0]+ux*s,p[1]+uy*s,p[0]+ux*e,p[1]+uy*e),fill=col,width=w); s+=dash+gap
for r,a,b in E:
    y=yellow(r,a,b)
    p=(a,start[r]-4); q=(b,end[r]+2)
    if y: dashed(p,q,(255,210,80,255),5)
    else: dashed(p,q,(215,200,170,230),4)
im.alpha_composite(o); im.convert('RGB').save('/tmp/mk/sen/地図_線を見やすく.png')
