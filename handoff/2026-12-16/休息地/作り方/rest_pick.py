import sys; sys.path.insert(0,'/tmp/mk'); from rest import *
O=Image.open('/mnt/user-data/uploads/8ad9d109-image.png').convert('RGBA')
def base():
    rest(hover=-1,left=2,out='/tmp/mk/_rb.png')
    im=Image.open('/tmp/mk/_rb.png').convert('RGBA')
    dk=Image.new('RGBA',im.size,(0,0,0,0)); ImageDraw.Draw(dk).rectangle((152,180,1768,1032),fill=(12,11,13,255)); im.alpha_composite(dk)
    return im
M=[('shieldbearer.png','ヴィガント','盾持ち',2),('peasant.png','ヨハン','農民兵',1),('watchman.png','マンフレート','夜警',1),('looks/watchman_2.png','ヴェルナー','夜警',1),('hunter.png','ベンノ','狩人',1)]
def make_pick(kind,title,icn,out):
    im=base(); d=ImageDraw.Draw(im)
    def sh(xy,t,ft,fill=W,anchor='la'):
        x,y=xy; dd=ImageDraw.Draw(im)
        for ox,oy in ((2,2),(0,2),(2,0)): dd.text((x+ox,y+oy),t,font=ft,fill=(0,0,0,210),anchor=anchor)
        dd.text((x,y),t,font=ft,fill=fill,anchor=anchor); return dd.textlength(t,font=ft)
    def icon(path,x,y,sz):
        m=Image.open(path).convert('RGBA').resize((sz,sz),Image.LANCZOS); im.alpha_composite(m,(int(x),int(y)))
    def glow(box,col=(255,200,90,120),r=16):
        gl=Image.new('RGBA',im.size,(0,0,0,0)); ImageDraw.Draw(gl).ellipse(box,fill=col); im.alpha_composite(gl.filter(ImageFilter.GaussianBlur(r)))
    tw=ImageDraw.Draw(im).textlength(title,font=f(44,MIN)); x0=960-(74+tw)/2
    icon(icn,x0,222,64); sh((x0+76,222),title,f(44,MIN),W)
    ImageDraw.Draw(im).line((560,300,1360,300),fill=GOLD,width=2)
    feet=640; hov=0
    for i,(fn,nm,job,st) in enumerate(M):
        cx=360+i*300
        if i==hov: glow((cx-110,feet-30,cx+110,feet+20),(255,200,90,130),10)
        fig=Image.open(IM+fn).convert('RGBA').resize((216,259),Image.LANCZOS); im.alpha_composite(fig,(cx-108,feet-259+12))
        sh((cx,feet-310),'★'*st,f(22),GOLD,anchor='ma')
        sh((cx,feet-282),nm,f(30) if len(nm)<6 else f(27),GOLD if i==hov else W,anchor='ma')
        sh((cx,feet+22),job,f(22,R),DIM,anchor='ma')
        y=feet+66
        if kind=='talk':
            bad={0:('lonely','寂しがり'),2:('coward','臆病')}.get(i)
            if bad:
                dd=ImageDraw.Draw(im); w=dd.textlength(bad[1],font=f(24))
                xx=cx-(38+w)/2; dd.ellipse((xx,y,xx+32,y+32),fill=(30,30,36),outline=(210,90,80),width=2); icon(IM+'icons/'+bad[0]+'.png',xx+5,y+5,22)
                sh((xx+38,y+2),bad[1],f(24),W); sh((cx,y+42),'を消す',f(22,R),(225,95,80),anchor='ma')
            else:
                dd=ImageDraw.Draw(im); w=dd.textlength('良い素質',font=f(24)); xx=cx-(38+w)/2
                dd.ellipse((xx,y,xx+32,y+32),fill=(30,60,40),outline=(90,200,110),width=2); sh((xx+16,y+2),'+',f(24),(120,220,130),anchor='ma')
                sh((xx+38,y+2),'良い素質',f(24),W); sh((cx,y+42),'を1つ足す',f(22,R),(120,200,120),anchor='ma')
        elif kind=='prune':
            n=[6,4,6,4,4][i]
            src=Image.open('/mnt/user-data/uploads/3b22093d-image.png').convert('RGBA')
            pool=[src.crop((x,555,x+218,856)) for x in (300,664,1028,1392)]
            cw,ch,g=72,99,8
            for k in range(n):
                r,c=divmod(k,3); cols=min(3,n-r*3)
                sx=cx-(cols*cw+(cols-1)*g)/2+c*(cw+g); sy=y-14+r*(ch+g)
                card=pool[(k*3+i)%len(pool)].resize((cw,ch),Image.LANCZOS)
                ImageDraw.Draw(im).rectangle((sx-2,sy-2,sx+cw+1,sy+ch+1),fill=(0,0,0)); im.alpha_composite(card,(int(sx),int(sy)))
        elif kind=='train':
            cur,need=[(0,7),(2,3),(2,3),(2,3),(2,3)][i]; new=cur+3
            t=f'{cur} → {new} ／ {need}'; w=ImageDraw.Draw(im).textlength(t,font=f(24)); xx=cx-(36+w)/2
            icon(IM+'icons/merit.png',xx,y,30); sh((xx+36,y+2),t,f(24),W)
            if new>=need: sh((cx,y+42),'昇進できる',f(22),GOLD,anchor='ma')
            else: sh((cx,y+42),f'昇進まで あと {need-new}',f(22,R),DIM,anchor='ma')
            TR=[[('first_strike','先手必勝',1),('lonely','寂しがり',0)],[('big_boned','骨太',1)],[('careful','慎重',1),('coward','臆病',0)],[('firebrand','火事場の力',1)],[('sharp_eyed','目が良い',1)]][i]
            for k,(tn,tl,good) in enumerate(TR):
                ty=y+92+k*40; dd=ImageDraw.Draw(im); w=dd.textlength(tl,font=f(21,R)); xx=cx-(38+w)/2
                dd.ellipse((xx,ty,xx+32,ty+32),fill=(30,60,40) if good else (30,30,36),outline=(90,200,110) if good else (210,90,80),width=2)
                icon(IM+'icons/'+tn+'.png',xx+5,ty+5,22); sh((xx+38,ty+3),tl,f(21,R),W)
    sep=Image.new('RGBA',im.size,(0,0,0,0)); sd=ImageDraw.Draw(sep)
    for x in (510,810,1110,1410): sd.line((x,330,x,920 if kind in ('prune','train') else 780),fill=(226,184,84,110),width=2)
    im.alpha_composite(sep)
    dd=ImageDraw.Draw(im)
    dd.line((1340,950,1740,950),fill=GOLD,width=2); dd.line((1340,1016,1740,1016),fill=GOLD,width=2)
    sh((1540,958),'やめる',f(36),W,anchor='ma')
    im.convert('RGB').save(out)
make_pick('talk','語らう',IM+'icons/rest_talk.png','/tmp/mk/rest/休息地_語らう.png')
make_pick('prune','削る',IM+'ui/card_remove.png','/tmp/mk/rest/休息地_削る.png')
make_pick('train','鍛える',IM+'icons/merit.png','/tmp/mk/rest/休息地_鍛える.png')
