from PIL import Image,ImageDraw,ImageFilter
import numpy as np,math,random
W,H=2560,1440;rng=np.random.default_rng(3);rnd=random.Random(3)
def ridge(n,base,amp,rough,seed):
  r=np.random.default_rng(seed); x=np.linspace(0,1,n); y=np.zeros(n)
  for o in range(7):
    f=2**o*1.5; ph=r.uniform(0,6.28); y+=np.sin(x*f*6.28+ph)*amp/(1.9**o)*(rough if o>2 else 1)
    y+=np.abs(np.sin(x*f*3.1+ph*1.7))*amp*0.6/(2**o)
  return base-y
yy=np.linspace(0,1,H)[:,None]
sky_top=np.array([14,16,22]);sky_bot=np.array([52,44,40])
img=(sky_top+(sky_bot-sky_top)*(yy**1.4)[...,None]*np.ones((1,W,1))).astype(np.float32)
# soft moon glow
cx,cy=1850,260; gy,gx=np.mgrid[0:H,0:W]; dd=np.sqrt((gx-cx)**2+(gy-cy)**2)
img+=np.array([40,34,24])*np.exp(-dd/420)[...,None]*0.6
im=Image.fromarray(img.clip(0,255).astype(np.uint8)).convert('RGBA');d=ImageDraw.Draw(im)
d.ellipse([cx-46,cy-46,cx+46,cy+46],fill=(170,158,128,255))
d.ellipse([cx-30,cy-50,cx+58,cy+40],fill=(int(img[cy,cx-60,0]),int(img[cy,cx-60,1]),int(img[cy,cx-60,2]),255))
INK=(12,10,8,255)
layers=[ # base y, amp, color, ink width, roughness
 (520,160,(44,42,48),0,1.2),
 (640,150,(38,36,38),0,1.1),
 (760,120,(33,31,30),3,0.9),
 (900,90,(30,30,25),4,0.6),
 (1050,70,(26,27,21),5,0.4),
 (1220,50,(21,22,17),6,0.3),
]
for i,(by,amp,col,iw,ro) in enumerate(layers):
  ys=ridge(W//4+1,by,amp,ro,10+i); pts=[(x*4,ys[x]) for x in range(len(ys))]
  poly=pts+[(W,H),(0,H)]
  # haze
  d.polygon(poly,fill=col+(255,))
  if i<2: # snow caps on far peaks
    for x in range(2,len(ys)-2):
      if ys[x]<ys[x-2]-6 and ys[x]<ys[x+2]-6 and ys[x]<by-amp*0.9:
        px,py=x*4,ys[x]; d.polygon([(px,py),(px-38,py+44),(px-12,py+34),(px+6,py+50),(px+34,py+40)],fill=tuple(int(c*1.6) for c in col)+(255,))
  if iw: d.line(pts,fill=INK,width=iw,joint='curve')
  if i<5:
    m=Image.new('L',(W//4,H//4),0); md=ImageDraw.Draw(m); md.rectangle([0,(by+amp*0.4)//4,W//4,(by+amp*0.9)//4],fill=60)
    m=m.filter(ImageFilter.GaussianBlur(10)).resize((W,H)); im.paste(Image.new('RGBA',(W,H),(90,84,80,255)),(0,0),m); d=ImageDraw.Draw(im)
  # forests on near layers: tree silhouettes along ridge
  if i>=3:
    tc=tuple(int(c*0.72) for c in col)+(255,)
    x=0.0
    while x<W:
      x+=rnd.uniform(10,26)*(1+0.3*(i-3))
      if rnd.random()<0.35: continue
      xi=min(int(x/4),len(ys)-1); y=ys[xi]+rnd.uniform(2,14); s=rnd.uniform(26,46)*(1+0.3*(i-3))
      if rnd.random()<0.7: d.polygon([(x,y-s*1.7),(x-s*0.45,y+4),(x+s*0.45,y+4)],fill=tc)
      else: d.ellipse([x-s*0.55,y-s*1.2,x+s*0.55,y],fill=tc); d.rectangle([x-3,y-4,x+3,y+8],fill=tc)
  # river shimmer on layer 3/4 valley
  if i==3:
    rv=[(1100,ys[275]+60),(1250,ys[300]+120),(1100,1000),(1350,1150),(1700,1300),(2000,1440)]
# river winding to distance (drawn after layer 4? draw now over all, then near layer on top)
im2=im
def spl(pts,n=600):
  out=[]
  for i in range(len(pts)-1):
    p0=pts[max(i-1,0)];p1=pts[i];p2=pts[i+1];p3=pts[min(i+2,len(pts)-1)]
    for t in np.linspace(0,1,n//len(pts),endpoint=False):
      out.append(tuple(0.5*((2*p1[k])+(-p0[k]+p2[k])*t+(2*p0[k]-5*p1[k]+4*p2[k]-p3[k])*t*t+(-p0[k]+3*p1[k]-3*p2[k]+p3[k])*t**3) for k in (0,1)))
  return out
# redraw nearest layer front edge over river bottom? keep.
a=np.asarray(im.convert('RGB')).astype(np.float32)
v=((gx-W/2)/(W/2))**2+((gy-H/2)/(H/2))**2; a*=np.clip(1-0.45*v**1.4,0.3,1)[...,None]
a+=rng.normal(0,2.0,(H,W,1)); a*=0.92
Image.fromarray(a.clip(0,255).astype(np.uint8)).save('bg_map_land.png')
