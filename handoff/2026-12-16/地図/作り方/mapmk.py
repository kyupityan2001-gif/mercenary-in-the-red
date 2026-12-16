import sys; sys.path.insert(0,'/tmp/mk'); from pbase import *
I=IM+'icons/'
def mk(sel,out):
    p=make('地図',IM+'backgrounds/bg_map.png',1.0,tabs=('地図','団','装備','仕込み'),top_title=None); sh=p.sh; im=p.im
    # cover tab line
    d=ImageDraw.Draw(im); d.rectangle((690,128,1000,174),fill=(17,20,28)); sh((845,132),'地図　1枚目 14／15',f(30,R),(235,235,235),anchor='ma')
    # omen next to supplies
    p.icon(I+'omen.png',660,264,38); sh((704,268),'兆し 1／3',f(24),(120,200,190))
    cols=[270+i*160 for i in range(6)]
    R0=(750,360,('map_boss' if False else 'map_elite','先鋒',0,'done'))
    r1=[('map_rest','休息地',0)]*6
    r2=[('map_event','出来事',0),('@dr_cultist','異端の徒',2),('@orc','緑肌',2),('@kg_footman','人間の兵士',2),('map_town','酒蔵の町',0),('map_town','塩井の町',0)]
    r3=[('@orc','緑肌',3),('@kg_footman','人間の兵士',2),('map_event','出来事',0),('map_town','麦穂の村',0),('@huscarl','北の民',2),('map_rest','休息地',0)]
    Y=[360,540,730,920]; cur=3
    e12=[(0,0),(0,1),(1,1),(1,2),(2,2),(2,3),(3,2),(3,3),(3,4),(4,4),(4,5),(5,5)]
    e23=[(0,0),(1,0),(1,1),(2,1),(2,2),(3,2),(3,3),(4,3),(4,4),(5,4),(5,5)]
    reach={j for i,j in e12 if i==cur}
    L=Image.new('RGBA',im.size,(0,0,0,0)); ld=ImageDraw.Draw(L)
    def dash(a,b,col,w=3,seg=12,gap=8):
        import math
        (x0,y0),(x1,y1)=a,b; n=math.hypot(x1-x0,y1-y0); t=0
        while t<n:
            t2=min(n,t+seg); ld.line((x0+(x1-x0)*t/n,y0+(y1-y0)*t/n,x0+(x1-x0)*t2/n,y0+(y1-y0)*t2/n),fill=col,width=w); t+=seg+gap
    for i in range(6): dash((750,Y[0]+74),(cols[i],Y[1]-(80 if i==cur else 44)),(200,190,170,60) if i!=cur else (226,184,84,230),3 if i!=cur else 4)
    for i,j in e12: dash((cols[i],Y[1]+74),(cols[j],Y[2]-44),(226,184,84,200) if (i==cur) else (200,190,170,60),4 if i==cur else 3)
    for i,j in e23: dash((cols[i],Y[2]+92),(cols[j],Y[3]-44),(200,190,170,70),3)
    for i in range(6): dash((cols[i],Y[3]+92),(cols[i],1040),(200,190,170,50),3)
    im.alpha_composite(L)
    def node(cx,cy,ic,nm,sk,state):
        dim=state in ('far','done','other')
        if state=='sel': p.glow((cx-60,cy-60,cx+60,cy+60),(255,200,90,150),16)
        dd=ImageDraw.Draw(im)
        ring=GOLD if state in ('cur','sel') else ((150,140,120) if state=='reach' else (70,66,60))
        dd.ellipse((cx-38,cy-38,cx+38,cy+38),fill=(30,27,28),outline=ring,width=4 if state in ('cur','sel') else 3)
        if ic.startswith('@'):
            b=Image.open(IM+ic[1:]+'.png').convert('RGBA').resize((300,360),Image.LANCZOS).crop((72,40,228,196)).resize((68,68),Image.LANCZOS)
            mk_=Image.new('L',(68,68),0); ImageDraw.Draw(mk_).ellipse((0,0,67,67),fill=255)
            b.putalpha(Image.composite(b.getchannel('A'),Image.new('L',(68,68),0),mk_))
            m=b
        else: m=Image.open(I+ic+'.png').convert('RGBA').resize((50,50),Image.LANCZOS)
        if dim:
            a=m.getchannel('A').point(lambda v:v*0.7); m=ImageEnhance.Brightness(m.convert('RGB')).enhance(0.7).convert('RGBA'); m.putalpha(a)
        im.alpha_composite(m,(cx-m.width//2,cy-m.height//2))
        col=GOLD if state=='sel' else (DIM if dim else W)
        sh((cx,cy+(62 if sk else 44)),nm,f(22) if len(nm)<5 else f(20),col,anchor='ma')
        if sk:
            DC={1:(235,228,215),2:(245,160,60),3:(235,65,55)}[sk]
            pw=sk*28+10; dd=ImageDraw.Draw(im)
            if sk==3:
                g=Image.new('RGBA',im.size,(0,0,0,0)); ImageDraw.Draw(g).ellipse((cx-54,cy-54,cx+54,cy+54),outline=(235,60,50,200),width=10); im.alpha_composite(g.filter(ImageFilter.GaussianBlur(8)))
                dd.ellipse((cx-38,cy-38,cx+38,cy+38),outline=(220,60,50),width=4)
            dd.rounded_rectangle((cx-pw/2,cy+24,cx+pw/2,cy+56),16,fill=(20,18,20),outline=DC,width=2)
            for k in range(sk):
                s_=Image.open(I+'skull.png').convert('RGBA').resize((26,26),Image.LANCZOS)
                a=s_.getchannel('A'); L_=s_.convert('L').point(lambda v:v/255)
                tint=Image.new('RGBA',s_.size,DC+(255,)); dark=Image.new('RGBA',s_.size,(20,15,15,255))
                s_=Image.composite(tint,dark,s_.convert('L').point(lambda v:255 if v>90 else 0)); s_.putalpha(a)
                if dim: s_.putalpha(a.point(lambda v:v*0.8))
                im.alpha_composite(s_,(int(cx-pw/2+6+k*28),cy+27))
        if state=='cur': sh((cx,cy-66),'今ここ',f(20),GOLD,anchor='ma')
    node(750,Y[0],'map_elite','先鋒',0,'done')
    for i,(ic,nm,sk) in enumerate(r1): node(cols[i],Y[1],ic,nm,sk,'cur' if i==cur else 'other')
    for i,(ic,nm,sk) in enumerate(r2): node(cols[i],Y[2],ic,nm,sk,'sel' if ((sel=='town' and i==4) or (sel=='fight' and i==3)) else ('reach' if i in reach else 'far'))
    for i,(ic,nm,sk) in enumerate(r3): node(cols[i],Y[3],ic,nm,sk,'far')
    # right detail
    X=1260
    sh=p.sh
    dk=Image.new('RGBA',im.size,(0,0,0,0)); dd2=ImageDraw.Draw(dk)
    for xx in range(1180,1768): dd2.line((xx,250,xx,1032),fill=(10,9,11,int(min(1,(xx-1180)/60)*170)))
    im.alpha_composite(dk)
    ImageDraw.Draw(im).line((1225,300,1225,1010),fill=(226,184,84,90),width=1)
    if sel=='town':
        p.icon(I+'map_town.png',X,312,56); sh((X+70,312),'酒蔵の町',f(42,MIN),W)
        sh((X,384),'町　1マス先',f(22,R),DIM)
        ImageDraw.Draw(im).line((X,424,1740,424),fill=(226,184,84,90),width=1)
        pl=[('ui/tavern','酒場'),('icons/pouch_bandage','治療'),('icons/war_purse','店'),('icons/master_anvil','鍛冶屋'),('icons/wooden_sword','修練場')]
        for k,(ic,lb) in enumerate(pl):
            yy=446+k*58; p.icon(IM+ic+'.png',X,yy,44); sh((X+60,yy+6),lb,f(26),W)
        sh((X,746),'「酒蔵の町じゃ、樽が人より多い。」',f(21,R),DIM)
        p.band(X,1740,860,'ここへ向かう'); p.band(X,1740,950,'休息地に戻る')
    elif sel=='fight':
        sh=p.sh
        b=Image.open(IM+'kg_footman.png').convert('RGBA').resize((300,360),Image.LANCZOS).crop((72,40,228,196)).resize((60,60),Image.LANCZOS); im.alpha_composite(b,(X,308)); sh((X+70,312),'人間の兵士',f(42,MIN),W)
        w=sh((X,384),'戦闘　1マス先',f(24,R),(200,195,185))
        for k in range(2):
            s_=Image.open(I+'skull.png').convert('RGBA').resize((30,30),Image.LANCZOS); a=s_.getchannel('A')
            s_=Image.composite(Image.new('RGBA',s_.size,(245,160,60,255)),Image.new('RGBA',s_.size,(20,15,15,255)),s_.convert('L').point(lambda v:255 if v>90 else 0)); s_.putalpha(a)
            im.alpha_composite(s_,(int(X+w+14+k*32),382))
        ImageDraw.Draw(im).line((X,428,1740,428),fill=(226,184,84,120),width=1)
        EN=[('watchman.png','夜警',23,2),('watchman.png','夜警',23,2),('hunter.png','狩人',19,1)]
        for k,(fn,nm,hp,ar) in enumerate(EN):
            cx=X+80+k*160
            fig=Image.open(IM+fn).convert('RGBA').resize((110,132),Image.LANCZOS); im.alpha_composite(fig,(cx-55,440))
            sh((cx,578),nm,f(26),W,anchor='ma'); sh((cx,610),'★',f(18),GOLD,anchor='ma')
            dd=ImageDraw.Draw(im); hs=str(hp); tw=dd.textlength(hs,font=f(24)); tot=26+tw+14+26+dd.textlength(str(ar),font=f(24)); x0=cx-tot/2
            dd.text((x0,636),'♥',font=f(24),fill=(220,60,60)); sh((x0+26,634),hs,f(24),W)
            p.icon(IM+'icons/armor.png',x0+26+tw+12,638,24); sh((x0+26+tw+40,634),str(ar),f(24),W)
        ImageDraw.Draw(im).line((X,684,1740,684),fill=(226,184,84,120),width=1)
        p.price(X,700,48,28,GOLD); p.icon(I+'merit.png',X+120,702,32); sh((X+160,698),'3',f(30),W)
        sh((X,752),'装備が出やすい',f(26),W)
        w=sh((X,796),'落とす物',f(26),W)
        for k,n in enumerate(['tr_scrap','tr_herb']):
            bx=X+w+16+k*54; ImageDraw.Draw(im).rounded_rectangle((bx,788,bx+46,834),6,fill=(24,24,30,230),outline=GOLD,width=2); p.icon(I+n+'.png',bx+5,793,36)
        p.icon(I+'skull.png',X,842,28); sh((X+38,838),'群れが多い',f(26),(160,200,240))
        p.band(X,1740,890,'ここへ向かう'); p.band(X,1740,966,'休息地に戻る')
    else:
        p.icon(I+'map_rest.png',X,312,56); sh((X+70,312),'休息地',f(42,MIN),W)
        sh((X,384),'今ここ　6つから2つ選ぶ',f(22,R),GOLD)
        ImageDraw.Draw(im).line((X,424,1740,424),fill=(226,184,84,90),width=1)
        C=[('map_rest','休む','全員の HP を 30% 戻す'),('merit','鍛える','1人に戦功 +3'),('../ui/card_remove','削る','1人のカードを1枚外す'),('rest_talk','語らう','1人の悪い素質を消す'),('rest_forage','野草と獲物','@'),('rest_mend','手入れ','並か良品の装備1つを上質に')]
        for k,(ic,lb,tx) in enumerate(C):
            yy=440+k*66; p.icon(I+ic+'.png',X,yy,44); sh((X+58,yy-2),lb,f(24),W)
            if tx=='@':
                xx=X+58; p.icon(I+'tr_herb.png',xx,yy+28,24); sh((xx+28,yy+28),'か',f(19,R),DIM); p.icon(I+'tr_fur.png',xx+50,yy+28,24); sh((xx+78,yy+28),'を ×2 手に入れる',f(19,R),DIM)
            else: sh((X+58,yy+28),tx,f(19,R),DIM)
        p.band(X,1740,950,'休息地に戻る')
    p.back() if False else None
    im.convert('RGB').save(out)
mk('town','/tmp/mk/map/地図.png')
mk('rest','/tmp/mk/map/地図_今いる所.png')
mk('fight','/tmp/mk/map/地図_戦闘.png')
