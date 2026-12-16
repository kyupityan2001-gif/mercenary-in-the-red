import sys; sys.path.insert(0,'/tmp/mk'); from rest import *
rest(hover=-1,chosen=4,left=1,out='/tmp/mk/_rb.png')
im=Image.open('/tmp/mk/_rb.png').convert('RGBA')
dk=Image.new('RGBA',im.size,(0,0,0,0)); ImageDraw.Draw(dk).rectangle((152,180,1768,1032),fill=(12,11,13,255)); im.alpha_composite(dk)
class Q: pass
def sh(xy,t,ft,fill=W,anchor='la'):
    x,y=xy; dd=ImageDraw.Draw(im)
    for ox,oy in ((2,2),(0,2),(2,0)): dd.text((x+ox,y+oy),t,font=ft,fill=(0,0,0,210),anchor=anchor)
    dd.text((x,y),t,font=ft,fill=fill,anchor=anchor); return dd.textlength(t,font=ft)
def icon(path,x,y,sz):
    m=Image.open(path).convert('RGBA').resize((sz,sz),Image.LANCZOS); im.alpha_composite(m,(int(x),int(y)))
def glow(box,col=(255,200,90,120),r=18):
    gl=Image.new('RGBA',im.size,(0,0,0,0)); ImageDraw.Draw(gl).rounded_rectangle(box,30,fill=col); im.alpha_composite(gl.filter(ImageFilter.GaussianBlur(r)))
BL=(110,160,240); GR=(120,200,120)
# title
icon(IM+'icons/rest_mend.png',700,220,64)
sh((780,222),'手入れ',f(44,MIN),W)
icon(IM+'items/ar_rusty_mail.png',960,226,52); sh((1020,232),'錆びた鎖鎧',f(30),DIM)
sh((1200,232),'→　上質の鎧',f(30),BL)
ImageDraw.Draw(im).line((560,300,1360,300),fill=GOLD,width=2)
A=IM+'icons/armor.png'
items=[('vanguard_plate','先陣の胸当て','重い鎧',['先頭にいるとき','@+12・頑丈 +1'],'前から見ると分厚い。後ろから','見ると、薄い板が一枚あるだけだ。'),
       ('thick_leather','厚い革の胴着','軽い鎧',['近くから受けるダメージ -20%','毒を受けない'],'牛三頭ぶんの革を重ねた。','毒の刃も、肌までは届かない。'),
       ('ar_physician_robe','薬師の長衣','軽い鎧',['毎ターン、毒を 3 減らす'],'袖口ごとに薬包を縫い込んだ長衣。','旅の薬師が手放したもの。')]
for i,(fn,nm,kind,eff,f1,f2) in enumerate(items):
    cx=480+i*480; y=350
    if i==1: glow((cx-80,y-10,cx+80,y+150))
    icon(IM+'items/'+fn+'.png',cx-70,y,140)
    sh((cx,y+160),nm,f(34),GOLD if i==1 else BL,anchor='ma')
    if i==1: ImageDraw.Draw(im).line((cx-90,y+208,cx+90,y+208),fill=GOLD,width=2)
    sh((cx,y+222),'上質　'+kind,f(22,R),DIM,anchor='ma')
    w=ImageDraw.Draw(im).textlength('16',font=f(30)); icon(A,cx-(36+w)/2,y+262,32); sh((cx-(36+w)/2+38,y+258),'16',f(30),W)
    for k,e in enumerate(eff):
        if e.startswith('@'):
            t=e[1:]; tw=ImageDraw.Draw(im).textlength(t,font=f(25,R)); x0=cx-(30+tw)/2
            icon(A,x0,y+314+k*36,28); sh((x0+32,y+312+k*36),t,f(25,R),W)
        else: sh((cx,y+312+k*36),e,f(25,R),W,anchor='ma')
    sh((cx,y+400),f1,f(20,R),DIM,anchor='ma'); sh((cx,y+428),f2,f(20,R),DIM,anchor='ma')
sep=Image.new('RGBA',im.size,(0,0,0,0)); sd=ImageDraw.Draw(sep)
for x in (720,1200): sd.line((x,340,x,800),fill=(226,184,84,110),width=2)
im.alpha_composite(sep)
d=ImageDraw.Draw(im)
sh((960,880),'1つ選ぶ　選んだら戻れない',f(22,R),DIM,anchor='ma')
d.line((1340,950,1740,950),fill=GOLD,width=2); d.line((1340,1016,1740,1016),fill=GOLD,width=2)
sh((1540,958),'これにする',f(36),W,anchor='ma')
im.convert('RGB').save('/tmp/mk/rest/休息地_手入れ.png')
