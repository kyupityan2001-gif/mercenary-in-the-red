import math, random, cairosvg, io
from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageChops
W,H=1080,1440
F="/usr/share/fonts/opentype/noto/NotoSerifCJK-Bold.ttc"; F2="/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc"
INK="#241f1c"
def svg(inner, w, h, vb=(0,0,400,520), sw=5):
    s=f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{vb[0]} {vb[1]} {vb[2]} {vb[3]}" width="{w}" height="{h}"><g stroke="{INK}" stroke-width="{sw}" stroke-linejoin="round" stroke-linecap="round">{inner}</g></svg>'
    return Image.open(io.BytesIO(cairosvg.svg2png(bytestring=s.encode(),output_width=w,output_height=h))).convert("RGBA")
def raw(s,w,h): return Image.open(io.BytesIO(cairosvg.svg2png(bytestring=s.encode(),output_width=w,output_height=h))).convert("RGBA")
def radial(c1,c2,cx=W//2,cy=H*0.42,r=900):
    small=Image.new("RGB",(W//4,H//4)); px=small.load()
    for y in range(H//4):
        for x in range(W//4):
            d=min(1,math.hypot(x*4-cx,y*4-cy)/r); px[x,y]=tuple(int(c1[i]*(1-d)+c2[i]*d) for i in range(3))
    return small.resize((W,H),Image.BICUBIC).convert("RGBA")
def rays(color,n=18,cx=W//2,cy=H*0.42,alpha=70,seed=1):
    random.seed(seed); L=Image.new("RGBA",(W,H),(0,0,0,0)); d=ImageDraw.Draw(L)
    for i in range(n):
        a=i/n*2*math.pi+random.uniform(-.08,.08); w=random.uniform(.03,.08)
        p=[(cx,cy),(cx+2000*math.cos(a-w),cy+2000*math.sin(a-w)),(cx+2000*math.cos(a+w),cy+2000*math.sin(a+w))]
        d.polygon(p,fill=color+(random.randint(alpha//2,alpha),))
    return L.filter(ImageFilter.GaussianBlur(6))
def glow(img,radius=30,strength=2,color=None):
    a=img.split()[3]
    g=Image.new("RGBA",img.size,color+(0,)) if color else img.copy()
    if color: g.putalpha(a)
    small=g.resize((img.width//4,img.height//4)).filter(ImageFilter.GaussianBlur(radius/4)).resize(img.size)
    out=Image.new("RGBA",img.size,(0,0,0,0))
    for _ in range(strength): out=Image.alpha_composite(out,small)
    return out
def add(base,layer): return Image.alpha_composite(base,layer)
def particles(color,n=80,seed=2,area=(0,0,W,H),size=(3,10)):
    random.seed(seed); L=Image.new("RGBA",(W,H),(0,0,0,0)); d=ImageDraw.Draw(L)
    for _ in range(n):
        x=random.uniform(area[0],area[2]); y=random.uniform(area[1],area[3]); s=random.uniform(*size)
        d.polygon([(x,y-s*1.6),(x+s*.6,y),(x,y+s*1.6),(x-s*.6,y)],fill=color+(random.randint(150,255),))
    return add(L.filter(ImageFilter.GaussianBlur(4)),L)
def vignette(strength=200):
    m=Image.new("L",(W//4,H//4),0); px=m.load()
    for y in range(H//4):
        for x in range(W//4):
            d=math.hypot((x*4-W/2)/(W/2),(y*4-H/2)/(H/2)); px[x,y]=int(min(255,max(0,(d-.6)*strength*1.6)))
    m=m.resize((W,H),Image.BICUBIC); L=Image.new("RGBA",(W,H),(0,0,0,255)); L.putalpha(m); return L
def frame(img,title,name,accent=(232,196,110)):
    d=ImageDraw.Draw(img)
    g=accent
    for i,(m,w) in enumerate([(22,6),(38,2)]): d.rounded_rectangle((m,m,W-m,H-m),18,outline=g+(255,),width=w)
    for cx,cy in [(22,22),(W-22,22),(22,H-22),(W-22,H-22)]:
        d.polygon([(cx,cy-26),(cx+26,cy),(cx,cy+26),(cx-26,cy)],fill=g+(255,),outline=(60,40,20,255))
    # stars
    st=Image.new("RGBA",(W,H),(0,0,0,0)); sd=ImageDraw.Draw(st)
    for k in range(6):
        cx=W/2+(k-2.5)*86; cy=104; R,r=34,14
        pts=[(cx+(R if j%2==0 else r)*math.sin(j*math.pi/5),cy-(R if j%2==0 else r)*math.cos(j*math.pi/5)) for j in range(10)]
        sd.polygon(pts,fill=(255,224,130,255),outline=(120,80,20,255),width=3)
    img=add(img,glow(st,40,3,(255,210,90))); img=add(img,st)
    # name plate
    pl=Image.new("RGBA",(W,H),(0,0,0,0)); pd=ImageDraw.Draw(pl)
    pd.rectangle((60,H-250,W-60,H-70),fill=(10,8,8,190))
    pd.line((90,H-250,W-90,H-250),fill=g+(255,),width=3); pd.line((90,H-70,W-90,H-70),fill=g+(255,),width=3)
    img=add(img,pl); d=ImageDraw.Draw(img)
    ft=ImageFont.truetype(F,40); fn=ImageFont.truetype(F,84)
    tw=d.textlength(title,font=ft); d.text(((W-tw)/2,H-236),title,font=ft,fill=(230,215,180,255))
    nm=Image.new("RGBA",(W,H),(0,0,0,0)); nd=ImageDraw.Draw(nm)
    sz=84
    while nd.textlength(name,font=ImageFont.truetype(F,sz))>W-180: sz-=4
    fn=ImageFont.truetype(F,sz); nw=nd.textlength(name,font=fn); nd.text(((W-nw)/2,H-170+(84-sz)/2),name,font=fn,fill=(255,236,170,255),stroke_width=3,stroke_fill=(70,40,10,255))
    img=add(img,glow(nm,24,2,(255,200,90))); img=add(img,nm)
    return img
