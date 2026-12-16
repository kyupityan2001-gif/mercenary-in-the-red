import sys; sys.path.insert(0,'/tmp/mk'); from pbase import *
I=IM+'icons/'
def mk(sel,out):
    p=make('',IM+'backgrounds/bg_map.png',1.0,tabs=(),top_title=None); sh=p.sh; im=p.im
    # cover tab line
    d=ImageDraw.Draw(im); d.rectangle((690,128,1000,174),fill=(17,20,28)); sh((845,132),'地図　1枚目 14／15',f(30,R),(235,235,235),anchor='ma')
    # omen next to supplies
    p.icon(I+'omen.png',660,264,38); sh((704,268),'兆し 1／3',f(24),(120,200,190))
    cols=[270+i*160 for i in range(6)]
    R0=(750,360,('map_boss' if False else 'map_elite','先鋒',0,'done'))
    r1=[('map_rest','休息地',0)]*6
    r2=[('map_event','出来事',0),('map_fight','異端の徒',2),('map_fight','緑肌',2),('map_skirmish','人間の兵士',1),('map_town','酒蔵の町',0),('map_town','塩井の町',0)]
    r3=[('map_elite','緑肌',3),('map_fight','人間の兵士',2),('map_event','出来事',0),('map_town','麦穂の村',0),('map_fight','北の民',2),('map_rest','休息地',0)]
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
    for i,j in e23: dash((cols[i],Y[2]+98),(cols[j],Y[3]-44),(200,190,170,70),3)
    for i in range(6): dash((cols[i],Y[3]+98),(cols[i],1040),(200,190,170,50),3)
    im.alpha_composite(L)
    def node(cx,cy,ic,nm,sk,state):
        dim=state in ('far','done','other')
        if state=='sel': p.glow((cx-60,cy-60,cx+60,cy+60),(255,200,90,150),16)
        dd=ImageDraw.Draw(im)
        ring=GOLD if state in ('cur','sel') else ((150,140,120) if state=='reach' else (70,66,60))
        dd.ellipse((cx-38,cy-38,cx+38,cy+38),fill=(30,27,28),outline=ring,width=4 if state in ('cur','sel') else 3)
        m=Image.open(I+ic+'.png').convert('RGBA').resize((50,50),Image.LANCZOS)
        if dim:
            a=m.getchannel('A').point(lambda v:v*0.45); m=ImageEnhance.Brightness(m.convert('RGB')).enhance(0.6).convert('RGBA'); m.putalpha(a)
        im.alpha_composite(m,(cx-25,cy-25))
        col=GOLD if state=='sel' else (DIM if dim else W)
        sh((cx,cy+44),nm,f(22) if len(nm)<5 else f(20),col,anchor='ma')
        for k in range(sk):
            s=Image.open(I+'skull.png').convert('RGBA').resize((18,18),Image.LANCZOS)
            if dim: s.putalpha(s.getchannel('A').point(lambda v:v*0.45))
            im.alpha_composite(s,(int(cx-sk*10+k*20),cy+74))
        if state=='cur': sh((cx,cy-66),'今ここ',f(20),GOLD,anchor='ma')
    node(750,Y[0],'map_elite','先鋒',0,'done')
    for i,(ic,nm,sk) in enumerate(r1): node(cols[i],Y[1],ic,nm,sk,'cur' if i==cur else 'other')
    for i,(ic,nm,sk) in enumerate(r2): node(cols[i],Y[2],ic,nm,sk,'sel' if ((sel=='town' and i==4) or (sel=='fight' and i==3)) else ('reach' if i in reach else 'far'))
    for i,(ic,nm,sk) in enumerate(r3): node(cols[i],Y[3],ic,nm,sk,'far')
    # right detail
    X=1260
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
        p.icon(I+'map_skirmish.png',X,312,56); sh((X+70,312),'人間の兵士',f(42,MIN),W)
        w=sh((X,384),'戦闘　1マス先',f(22,R),DIM)
        for k in range(2): p.icon(I+'skull.png',X+w+14+k*26,386,22)
        ImageDraw.Draw(im).line((X,424,1740,424),fill=(226,184,84,90),width=1)
        O2=Image.open('/mnt/user-data/uploads/5d0e723f-image.png').convert('RGBA')
        EN=[('watchman.png','夜警',23,2),('watchman.png','夜警',23,2),('hunter.png','狩人',19,1)]
        for k,(fn,nm,hp,ar) in enumerate(EN):
            cx=X+75+k*160
            fig=Image.open(IM+fn).convert('RGBA').resize((126,151),Image.LANCZOS); im.alpha_composite(fig,(cx-63,446))
            sh((cx,604),nm,f(24),W,anchor='ma'); sh((cx,636),'★',f(18),GOLD,anchor='ma')
            hs=f'{hp}'; tw=ImageDraw.Draw(im).textlength(hs,font=f(22))+ImageDraw.Draw(im).textlength(str(ar),font=f(22))+80; x0=cx-tw/2
            im.alpha_composite(O2.crop((1366,484,1392,510)).resize((24,24)),(int(x0),666)); sh((x0+28,662),hs,f(22),W)
            p.icon(IM+'icons/armor.png',x0+40+ImageDraw.Draw(im).textlength(hs,font=f(22)),664,24); sh((x0+68+ImageDraw.Draw(im).textlength(hs,font=f(22)),662),str(ar),f(22),W)
        ImageDraw.Draw(im).line((X,712,1740,712),fill=(226,184,84,90),width=1)
        p.price(X,726,48,26,GOLD); p.icon(I+'merit.png',X+110,728,30); sh((X+146,724),'3',f(28),W)
        sh((X,772),'装備が出やすい',f(22,R),W)
        w=sh((X,806),'落とす物',f(22,R),DIM); p.icon(I+'tr_scrap.png',X+w+12,804,28); p.icon(I+'tr_wheat.png' if __import__('os').path.exists(I+'tr_wheat.png') else I+'tr_herb.png',X+w+46,804,28)
        p.icon(I+'skull.png',X,840,22); sh((X+30,836),'群れが多い',f(22,R),(150,190,230))
        p.band(X,1740,880,'ここへ向かう'); p.band(X,1740,960,'休息地に戻る')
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
