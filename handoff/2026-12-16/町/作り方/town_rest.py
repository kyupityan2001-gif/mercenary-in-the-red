import sys,math; sys.path.insert(0,'/tmp/mk'); from pbase import *
BGS=IM+'backgrounds/bg_shop.png'
def bust(p,path,cx,feet,sc=0.8):
    fig=Image.open(path).convert('RGBA'); fig=fig.resize((int(300*sc),int(360*sc)),Image.LANCZOS)
    p.im.alpha_composite(fig,(cx-fig.width//2,feet-fig.height+12))
def note(p,x,y,w,h,ang,title,sub,rew):
    n=Image.new('RGBA',(w+20,h+20),(0,0,0,0)); d=ImageDraw.Draw(n)
    d.rectangle((10,10,w+10,h+10),fill=(206,186,146),outline=INK,width=3)
    d.ellipse((w//2+2,12,w//2+18,28),fill=(160,40,40),outline=INK,width=2)
    d.text((26,36),title,font=f(26),fill=(50,36,24)); d.text((26,74),sub,font=f(20,R),fill=(80,62,44))
    if rew: d.text((26,106),rew,font=f(20),fill=(120,70,20))
    n=n.rotate(ang,resample=Image.BICUBIC,expand=True)
    sh=Image.new('RGBA',n.size,(0,0,0,0)); sh.paste((0,0,0,120),(0,0),n.getchannel('A')); p.im.alpha_composite(sh.filter(ImageFilter.GaussianBlur(4)),(x+4,y+6))
    p.im.alpha_composite(n,(x,y))
def tavern(mode='merc',save=True):
    p=make('酒場',BGS,0.7,top_title='町'); sh=p.sh
    bust(p,IM+'rg_vagrant.png',225,425,0.42)
    p.icon(IM+'ui/tavern.png',262,360,44)
    sh((310,306),'酒場の客',f(20,R),DIM)
    sh((310,336),'「引き際を知ってた団の話だ。昔、この辺で倒れた傭兵がいた。',f(24,R),W)
    sh((310,372),'　ヘルゲといった。団は、名簿に線を引いて、先へ行ったそうだ。」',f(24,R),W)
    feet=760
    C=[('kin_goblin_rogue_1.png','拾い屋のグリック','★★',63,True),('shieldbearer.png','エギーノ','★★',48,False),('looks/en_sapper_1.png','ヴィンフリート','★★',52,False)]
    for i,(fn,nm,st,pr,sel) in enumerate(C):
        cx=360+i*300
        sel=sel and mode=='merc'
        if sel: p.glow((cx-110,feet-30,cx+110,feet+20),(255,200,90,130),10)
        bust(p,IM+fn,cx,feet)
        sh((cx,feet-330),st,f(22),GOLD,anchor='ma')
        sh((cx,feet-300),nm,f(28) if len(nm)<7 else f(25),GOLD if sel else W,anchor='ma')
        p.price(cx,feet+24,pr,24,GOLD if sel else W,anchor='m')
    if mode!='hover': note(p,1340,300,380,140,3,'人食いの大狼','1マス先・右寄りの戦闘','報酬 地図')
    note(p,1360,450,380,140,-2,'護衛','次の戦闘 1回','報酬 70')
    note(p,1335,600,380,140,2,'調査','2マス先・真ん中の出来事','報酬 地図')
    if mode!='merc':
        if mode=='hover':
            p.glow((1330,290,1740,460),(255,200,90,90),14)
            note(p,1330,292,400,150,0,'人食いの大狼','1マス先・右寄りの戦闘','報酬 地図')
            d=ImageDraw.Draw(p.im)
            tip=Image.new('RGBA',p.im.size,(0,0,0,0)); td=ImageDraw.Draw(tip)
            td.rectangle((1075,430,1325,550),fill=(14,12,16,225)); p.im.alpha_composite(tip)
            d.line((1075,430,1325,430),fill=GOLD,width=2); d.line((1075,550,1325,550),fill=GOLD,width=2)
            sh((1095,444),'賞金首',f(24),GOLD)
            sh((1095,480),'大狼　強さ +15%',f(22,R),W)
            sh((1095,512),'倒すと 金 1.5倍',f(22,R),W)
            cx0,cy0=1560,400
            cur=[(0,0),(0,40),(10,30),(18,48),(25,45),(17,27),(30,27)]
            ImageDraw.Draw(p.im).polygon([(cx0+a,cy0+b) for a,b in cur],fill=(245,240,230),outline=(10,10,10),width=3)
        if save: p.im.convert('RGB').save('/tmp/mk/town/町_酒場_依頼_カーソル.png')
        return p
    # bottom band detail like camp
    band=Image.new('RGBA',p.im.size,(0,0,0,0)); bd=ImageDraw.Draw(band)
    for yy in range(810,1032): bd.line((152,yy,1768,yy),fill=(14,12,16,int(min(1,(yy-810)/40)*215)))
    p.im.alpha_composite(band)
    O=Image.open('/mnt/user-data/uploads/8ad9d109-image.png').convert('RGBA')
    by=846
    sh((190,by),'拾い屋のグリック',f(36),W)
    nw=ImageDraw.Draw(p.im).textlength('拾い屋のグリック',font=f(36))
    sh((190+nw+20,by+14),'名のある傭兵',f(22),GOLD)
    sh((192,by+52),'猟兵 ★★',f(24,R),DIM)
    p.im.alpha_composite(O.crop((1398,446,1428,474)),(314,by+56)); sh((348,by+52),'6/6',f(26),W)
    p.im.alpha_composite(O.crop((1612,446,1640,474)),(420,by+56)); sh((454,by+52),'1',f(26),W)
    sh((500,by+54),'日当 5',f(24,R),W)
    def ic(x,y,n,ring):
        dd=ImageDraw.Draw(p.im); dd.ellipse((x,y,x+32,y+32),fill=(30,30,36),outline=ring,width=2)
        m=Image.open(IM+'icons/'+n+'.png').convert('RGBA').resize((22,22),Image.LANCZOS); p.im.alpha_composite(m,(x+5,y+5))
    ic(190,by+92,'loot_sack',(90,200,110)); sh((228,by+92),'拾い屋　戦闘のあと、落とす物 +1',f(21,R),W)
    ic(190,by+132,'awkward',(210,90,80)); sh((228,by+132),'打たれ弱い　最大HP 半分',f(21,R),W)
    cb=[(1352,567,1419,657),(1422,567,1489,657),(1491,567,1558,657)]
    for k,j in enumerate([0,1,2,1,0]):
        c=O.crop(cb[j]).resize((84,113),Image.LANCZOS); sx=640+k*30
        ImageDraw.Draw(p.im).rectangle((sx-2,by+18,sx+85,by+133),fill=(0,0,0)); p.im.alpha_composite(c,(sx,by+20))
    sh((780+84,by+100),'5',f(26),DIM)
    for k,(n,nm) in enumerate([('ambush_dagger','錆びた小刀'),('patched_armor','継ぎ当ての鎧')]):
        m=Image.open(IM+'items/'+n+'.png').convert('RGBA').resize((40,40),Image.LANCZOS); p.im.alpha_composite(m,(940,by+22+k*48))
        sh((990,by+28+k*48),nm,f(21,R),W)
    sh((940,by+124),'「メシ、くれる？ なら、拾う。」',f(21,R),DIM)
    cx0,cy0=455,640
    cur=[(0,0),(0,40),(10,30),(18,48),(25,45),(17,27),(30,27)]
    ImageDraw.Draw(p.im).polygon([(cx0+a,cy0+b) for a,b in cur],fill=(245,240,230),outline=(10,10,10),width=3)
    p.band(1340,1740,950,''); sh((1450,958),'雇う',f(36),W,anchor='ma'); p.price(1560,960,63,30,GOLD)
    p.im.convert('RGB').save('/tmp/mk/town/町_酒場.png')
def heal():
    p=make('治療',BGS,0.6,top_title='町'); sh=p.sh
    feet=640
    M=[('shieldbearer.png','ヴィガント',18,26),('peasant.png','ヨハン',15,15),('watchman.png','マンフレート',11,11),('looks/watchman_2.png','ヴェルナー',9,14),('hunter.png','ベンノ',6,13)]
    tot=0
    for i,(fn,nm,hp,mx) in enumerate(M):
        cx=340+i*280
        bust(p,IM+fn,cx,feet,0.72)
        sh((cx,feet-290),nm,f(28) if len(nm)<6 else f(26),W,anchor='ma')
        d=ImageDraw.Draw(p.im); w=140; bx=cx-70
        d.rectangle((bx,feet+24,bx+w,feet+32),fill=(10,10,14)); d.rectangle((bx,feet+24,bx+int(w*hp/mx),feet+32),fill=(200,60,55))
        if hp<mx:
            d.rectangle((bx+int(w*hp/mx),feet+24,bx+w,feet+32),outline=(120,200,120),width=2)
            c=(mx-hp)*2; tot+=c
            sh((cx,feet+50),'治す',f(26),W,anchor='ma'); p.price(cx,feet+92,c,22,GOLD,anchor='m')
    bust(p,IM+'herb_woman.png',250,1020,0.5)
    sh((330,878),'町の医者',f(20,R),DIM)
    sh((330,910),'「失った血は 1 につき金 2 枚。',f(26),W)
    sh((330,948),'　骨になっちまった者は、わたしにも治せないよ。」',f(26),W)
    p.band(1340,1740,850,''); sh((1460,858),'全員 治す',f(34),W,anchor='ma'); p.price(1600,860,tot,30,GOLD)
    p.back()
    p.im.convert('RGB').save('/tmp/mk/town/町_治療.png')
def dojo():
    p=make('修練場',BGS,0.6,top_title='町'); sh=p.sh
    src=Image.open(U+'3b22093d-image.png').convert('RGBA')
    xs=[300,664,1028,1392]
    sh((1740,330),'残り 2',f(26),GOLD,anchor='ra')
    for i,x in enumerate(xs):
        c=src.crop((x,555,x+218,856))
        cx=300+i*330; y=380
        if i==1: p.glow((cx-10,y-10,cx+228,y+311))
        p.im.alpha_composite(c,(cx,y))
        sh((cx+109,y+330),'教わる',f(30),GOLD if i==1 else W,anchor='ma')
        if i==1: ImageDraw.Draw(p.im).line((cx+60,y+376,cx+158,y+376),fill=GOLD,width=2)
    bust(p,IM+'sword_master.png',250,1020,0.5)
    sh((330,878),'修練場の教官',f(20,R),DIM)
    sh((330,910),'「一度に覚えられるのは、二つまでだ。',f(26),W)
    sh((330,948),'　欲張るやつから、剣を落とす。」',f(26),W)
    p.back()
    p.im.convert('RGB').save('/tmp/mk/town/町_修練場.png')
def smith():
    p=make('鍛冶屋',BGS,0.55,top_title='町'); sh=p.sh
    p.icon(IM+'icons/master_anvil.png',820,400,200)
    groups=[('並',W,[IM+'items/padded_jack.png',IM+'items/patched_armor.png',IM+'items/bamboo_spear.png'],True),
            ('上質',(120,200,120),[IM+'items/mail.png',IM+'items/ar_herb_leather.png'],False)]
    y=340
    for gname,gcol,its,ready in groups:
        sh((240,y),gname,f(24),gcol); sh((320,y+2),f'{len(its)} / 3' if not ready else '3 そろった',f(22,R),GOLD if ready else DIM)
        y+=44
        for i,pth in enumerate(its):
            x=240+i*130
            if ready: p.glow((x-8,y-8,x+118,y+118),(255,200,90,120),10)
            d=ImageDraw.Draw(p.im); d.rounded_rectangle((x,y,x+110,y+110),10,fill=(24,24,30,200),outline=GOLD if ready else (90,90,100),width=3)
            p.icon(pth,x+11,y+11,88)
        y+=160
    d=ImageDraw.Draw(p.im)
    chosen=groups[0][2]
    for k in range(3):
        sx=760+k*120; sy=640
        d.ellipse((sx,sy,sx+96,sy+96),fill=(24,24,30,220),outline=GOLD,width=3)
        p.icon(chosen[k],sx+10,sy+10,76); d=ImageDraw.Draw(p.im)
    sh((920,760),'3 / 3',f(26),GOLD,anchor='ma')
    for yy,lab,sub in [(560,'鍛え直す','同じ等級の装備になる'),(700,'合わせる','1つ上の等級の装備になる')]:
        p.glow((1330,yy-6,1750,yy+72),(255,200,90,90),14)
        p.band(1340,1740,yy,''); sh((1540,yy+8),lab,f(34),GOLD,anchor='ma')
        sh((1540,yy+80),sub,f(20,R),DIM,anchor='ma')
    p.back()
    p.im.convert('RGB').save('/tmp/mk/town/町_鍛冶屋.png')
def street():
    p=make('町',IM+'backgrounds/bg_town_1.png',0.95,tabs=('町','団','装備','仕込み'),top_title='町')
    im=p.im
    def scr(px,py): return (152+px*1.6833, 180+py*1.6833-57)
    def sign(x,y,ic,label):
        d=ImageDraw.Draw(im)
        d.line((x-70,y-46,x+8,y-46),fill=INK,width=7); d.line((x-70,y-46,x-70,y-10),fill=INK,width=6); d.line((x-70,y-14,x-40,y-46),fill=INK,width=4)
        for cx in (x-44,x+44): d.line((cx,y-46,cx,y-30),fill=(60,50,40),width=3)
        d.rounded_rectangle((x-60,y-32,x+60,y+52),10,fill=(112,78,46),outline=INK,width=5)
        d.rectangle((x+22,y-26,x+54,y+46),fill=(92,64,38))
        p.icon(IM+'icons/'+ic+'.png',x-32,y-22,64)
        p.sh((x,y+62),label,f(30),W,anchor='ma')
    for (px,py),ic,lb in [((65,190),'tr_ale','酒場'),((245,170),'pouch_bandage','治療'),((733,170),'master_anvil','鍛冶屋'),((890,195),'wooden_sword','修練場')]:
        x,y=scr(px,py); sign(x+40,y,ic,lb)
    x,y=scr(165,395); sign(x,y,'war_purse','店')
    p.band(1340,1740,950,'出発')
    im.convert('RGB').save('/tmp/mk/town/町_通り.png')
tavern(); heal(); dojo(); smith(); street()
