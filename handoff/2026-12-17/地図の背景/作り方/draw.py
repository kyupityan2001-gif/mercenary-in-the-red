from PIL import Image,ImageDraw,ImageFilter
import numpy as np,math,random
W,H=2560,1440;S=2;rnd=random.Random(7);rng=np.random.default_rng(7)
def fbm(w,h,oct=5):
  a=np.zeros((h,w))
  for o in range(oct):
    s=2**(o+2); n=rng.random((s*h//w+2,s+2)); im=Image.fromarray((n*255).astype(np.uint8)).resize((w,h),Image.BICUBIC)
    a+=np.asarray(im)/255/(1.7**o)
  return (a-a.min())/(a.max()-a.min())
# base
n=fbm(W//4,H//4); n=np.asarray(Image.fromarray((n*255).astype(np.uint8)).resize((W,H),Image.BICUBIC))/255
c1=np.array([28,24,19]);c2=np.array([54,48,36])
base=(c1+(c2-c1)*n[...,None]).astype(np.float32)
# grass tint regions
g=fbm(W//4,H//4,4); g=np.asarray(Image.fromarray((g*255).astype(np.uint8)).resize((W,H),Image.BICUBIC))/255
gm=np.clip((g-0.5)*3,0,1)[...,None]; base=base*(1-gm*0.7)+np.array([36,42,27])*gm*0.7
img=Image.fromarray(base.clip(0,255).astype(np.uint8)).resize((W*S,H*S),Image.BICUBIC).convert('RGBA')
d=ImageDraw.Draw(img)
INK=(16,13,10,255)
def P(x,y): return (x*S,y*S)
# river
def spline(pts,n=400):
  out=[]
  for i in range(len(pts)-1):
    p0=pts[max(i-1,0)];p1=pts[i];p2=pts[i+1];p3=pts[min(i+2,len(pts)-1)]
    for t in np.linspace(0,1,n//len(pts),endpoint=False):
      t2,t3=t*t,t*t*t
      out.append(tuple(0.5*((2*p1[k])+(-p0[k]+p2[k])*t+(2*p0[k]-5*p1[k]+4*p2[k]-p3[k])*t2+(-p0[k]+3*p1[k]-3*p2[k]+p3[k])*t3) for k in (0,1)))
  out.append(pts[-1]);return out
river=spline([(-40,260),(300,330),(620,560),(930,720),(1250,760),(1560,980),(1900,1180),(2250,1300),(2620,1380)],800)
def thick(pts,w,col):
  d.line([P(*p) for p in pts],fill=col,width=int(w*S),joint='curve')
  for p in (pts[0],pts[-1]): pass
thick(river,40,INK);thick(river,32,(38,52,58,255));thick(river,12,(52,70,76,255))
# tributary
trib=spline([(1250,760),(1330,560),(1480,420),(1700,330),(1900,150),(2050,-40)],500)
thick(trib,24,INK);thick(trib,17,(38,52,58,255));thick(trib,6,(52,70,76,255))
# road dashed
road=spline([(180,1480),(420,1150),(760,880),(1040,640),(1400,470),(1900,300),(2300,160),(2620,60)],900)
thick(road,14,(58,49,36,255)); thick(road,8,(74,62,44,255))
# mountain
def mountain(x,y,s,snow=False):
  h=s*rnd.uniform(0.8,1.15); px=x+rnd.uniform(-0.1,0.1)*s
  w=s*rnd.uniform(0.8,1.0); sh=px+rnd.uniform(-.25,.25)*s
  pts=[P(x-w,y),P(px-w*0.3,y-h*0.55),P(px,y-h),P(px+w*0.35,y-h*0.5),P(x+w,y)]
  d.polygon(pts,fill=(62,55,46,255)); d.polygon([P(px,y-h),P(px+w*0.35,y-h*0.5),P(x+w,y),P(sh,y)],fill=(46,41,35,255))
  d.line([P(px,y-h),P(px+w*0.1,y-h*0.6),P(sh,y)],fill=(40,35,30,255),width=int(3*S))
  if snow: d.polygon([P(px,y-h),P(px-s*0.16,y-h*0.73),P(px-0.04*s,y-h*0.78),P(px+0.06*s,y-h*0.7),P(px+s*0.16,y-h*0.73)],fill=(120,114,104,255))
  d.line(pts,fill=INK,width=int(5*S),joint='curve')
def tree(x,y,s):
  d.line([P(x,y),P(x,y-s*0.5)],fill=INK,width=int(5*S))
  r=s*0.42; cx,cy=x,y-s*0.75
  d.ellipse([P(cx-r,cy-r),P(cx+r,cy+r)],fill=(46,56,36,255),outline=INK,width=int(4*S))
  d.chord([P(cx-r+4,cy-r+4),P(cx+r-4,cy+r-4)],-70,110,fill=(36,44,28,255))
def house(x,y,s):
  d.rectangle([P(x-s*0.4,y-s*0.45),P(x+s*0.4,y)],fill=(78,64,48,255),outline=INK,width=int(4*S))
  d.polygon([P(x-s*0.55,y-s*0.42),P(x,y-s*0.9),P(x+s*0.55,y-s*0.42)],fill=(96,52,40,255),outline=INK,width=int(4*S))
items=[]
def hill(x,y,s):
  d.chord([P(x-s,y-s*0.6),P(x+s,y+s*0.6)],180,360,fill=(46,44,33,255)); d.arc([P(x-s,y-s*0.6),P(x+s,y+s*0.6)],195,345,fill=INK,width=int(4*S))
  d.chord([P(x+s*0.1,y-s*0.5),P(x+s*0.95,y+s*0.5)],250,360,fill=(40,38,29,255))
for (vx,vy) in [(580,930),(1210,440)]:
  for i in range(7):
    fx=vx+rng.normal(0,130); fy=vy+rng.normal(0,70); a=rnd.uniform(60,110); b=a*0.6; ang=rnd.uniform(-0.4,0.4)
    pts=[(fx+math.cos(ang)*dx-math.sin(ang)*dy,fy+math.sin(ang)*dx+math.cos(ang)*dy) for dx,dy in ((-a,-b),(a,-b),(a,b),(-a,b))]
    col=rnd.choice([(58,52,34,255),(50,54,34,255),(62,54,38,255)])
    d.polygon([P(*p) for p in pts],fill=col,outline=(30,26,20,255),width=int(3*S))
    for k in range(1,5):
      t=k/5; p1=(pts[0][0]+(pts[3][0]-pts[0][0])*t,pts[0][1]+(pts[3][1]-pts[0][1])*t); p2=(pts[1][0]+(pts[2][0]-pts[1][0])*t,pts[1][1]+(pts[2][1]-pts[1][1])*t)
      d.line([P(*p1),P(*p2)],fill=(col[0]-10,col[1]-10,col[2]-8,255),width=2*S)
# mountain ranges: top band and right side
for i in range(40):
  x=rnd.uniform(0,2560); y=rnd.uniform(40,250); items.append(('m',x,y,rnd.uniform(70,130)))
for i in range(26):
  x=rnd.uniform(2050,2560); y=rnd.uniform(300,1100); items.append(('m',x,y,rnd.uniform(70,120)))
for (cx,cy,k) in [(420,560,22),(980,1120,26),(1650,640,24),(250,1000,14),(1500,1250,12),(700,200,10)]:
  for i in range(k):
    items.append(('t',cx+rng.normal(0,110),cy+rng.normal(0,70),rnd.uniform(42,60)))
for i in range(40): items.append(('t',rnd.uniform(0,2560),rnd.uniform(300,1440),rnd.uniform(38,52)))
for (x,y) in [(560,900),(610,930),(540,960),(1180,420),(1230,400),(1200,470)]: items.append(('h',x,y,50))
for i in range(14): items.append(('l',rnd.uniform(100,2000),rnd.uniform(500,1350),rnd.uniform(60,110)))
def near_line(x,y,line,dist):
  return any((x-px)**2+(y-py)**2<dist*dist for px,py in line[::6])
items=[it for it in items if it[0]=='h' or not near_line(it[1],it[2],river,45) and not near_line(it[1],it[2],trib,35) and not near_line(it[1],it[2],road,30)]
for it in sorted(items,key=lambda v:v[2]):
  k,x,y,s=it
  if k=='m': mountain(x,y,s,snow=y<200 and rnd.random()<0.6)
  elif k=='t': tree(x,y,s)
  elif k=='l': hill(x,y,s)
  else: house(x,y,s)
# compass
cx,cy,r=150,1270,70
d.ellipse([P(cx-r,cy-r),P(cx+r,cy+r)],outline=(90,78,58,255),width=3*S)
for a,l in ((0,1),(90,0.6),(180,0.6),(270,0.6)):
  t=math.radians(a-90); tip=P(cx+math.cos(t)*r*1.15*l/ (1 if l==1 else 1),cy+math.sin(t)*r*1.15*l)
  b1=P(cx+math.cos(t+1.57)*12,cy+math.sin(t+1.57)*12); b2=P(cx+math.cos(t-1.57)*12,cy+math.sin(t-1.57)*12)
  d.polygon([tip,b1,P(cx,cy),],fill=(110,94,66,255)); d.polygon([tip,b2,P(cx,cy)],fill=(70,60,44,255))
img=img.resize((W,H),Image.LANCZOS).convert('RGB')
a=np.asarray(img).astype(np.float32)
# darken overall + vignette
yy,xx=np.mgrid[0:H,0:W]; v=((xx-W/2)/(W/2))**2+((yy-H/2)/(H/2))**2; v=np.clip(1-0.55*v**1.3,0.25,1)
a=a*0.72*v[...,None]
# paper grain
a+=rng.normal(0,2.2,(H,W,1))
Image.fromarray(a.clip(0,255).astype(np.uint8)).save('bg_map_new.png')
