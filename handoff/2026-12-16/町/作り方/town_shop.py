import sys; sys.path.insert(0,'/tmp/mk'); from pbase import *
GR=(120,200,120); BL=(110,160,240)
def shelf(p,y,x0=236,x1=1290):
    d=ImageDraw.Draw(p.im)
    d.rectangle((x0,y,x1,y+16),fill=(96,66,40),outline=INK,width=4); d.rectangle((x0,y+16,x1,y+26),fill=(40,28,20))
def goods(p,rows,sel,mode='buy'):
    for ri,(ry,its) in enumerate(rows):
        shelf(p,ry)
        for k,it in enumerate(its):
            path,v,old,col=it[:4]; x=330+k*200
            if (ri,k)==sel: p.glow((x-70,ry-110,x+70,ry+6))
            p.icon(path,x-44,ry-92,88)
            c=ORANGE if old else (GOLD if (ri,k)==sel else W)
            if len(it)>4:
                p.sh((x,ry+30),it[4],f(20),col,anchor='ma')
                tag=it[5]; ft=f(18,R); tw=ImageDraw.Draw(p.im).textlength(tag,font=ft)
                total=tw+12+22+6+ImageDraw.Draw(p.im).textlength(str(v),font=f(22))
                x0=x-total/2; p.sh((x0,ry+62),tag,ft,DIM); p.price(x0+tw+12,ry+60,v,20,c)
            else:
                p.price(x,ry+30,v,22,c,anchor='m')
def buy():
    p=make('店','/tmp/dev/images/backgrounds/bg_shop.png',0.75,top_title='町')
    sh=p.sh; X=1340
    sh((X,330),'買う',f(28),W); ImageDraw.Draw(p.im).line((X-4,372,X+60,372),fill=GOLD,width=3); sh((X+100,330),'売る',f(28),DIM)
    I=IM
    rows=[(480,[(I+'items/patched_armor.png',30,50,GR,'継ぎ当ての鎧','［中］'),(I+'items/padded_jack.png',50,None,GR,'詰め物の胴着','［軽］'),(I+'items/bamboo_spear.png',35,None,W,'竹槍','［槍］'),(I+'items/carpenter_hammer.png',35,None,DIM,'大工の金槌','［工兵］'),(I+'items/ar_herb_leather.png',50,None,GR,'薬草染めの革鎧','［軽］')]),
          (680,[(I+'icons/weighted_head.png',35,None,W,'錘の鏃','攻撃に'),(I+'icons/thick_hide.png',50,None,GR,'厚い革','守りに'),(I+'icons/cloth_grip.png',70,None,BL,'布巻きの柄','攻撃に'),(I+'icons/lead_weight.png',70,None,BL,'鉛の重り','攻撃に'),(I+'icons/stag_antler.png',42,70,BL,'鹿の角','攻撃に')]),
          (880,[(I+'icons/company_banner.png',80,None,W,'団旗','備品'),(I+'icons/sp_golden_idol.png',140,None,BL,'金の像','備品'),(I+'icons/shadow_cloak.png',140,None,BL,'影の外套','備品'),(I+'icons/tr_scrap.png',25,None,W,'鉄くず','交易品'),(I+'icons/pouch_stone.png',25,None,W,'投げ石','道具袋')])]
    goods(p,rows,(0,0))
    sh((X,410),'継ぎ当ての鎧',f(34),GR)
    sh((X,458),'並　中の鎧',f(22,R),DIM)
    p.icon(IM+'icons/armor.png',X,500,36); sh((X+46,500),'12',f(28),W)
    w=sh((X,542),'毎ターン、自分の',f(24,R),W); p.icon(IM+'icons/armor.png',X+w+4,544,28); sh((X+w+38,542),'+2',f(24,R),W)
    sh((X,590),'継ぎ当ての上に、継ぎ当て。',f(20,R),DIM)
    sh((X,618),'元の鎧がどれだったかは、もう分からない。',f(20,R),DIM)
    ImageDraw.Draw(p.im).line((X,662,1740,662),fill=(226,184,84,90),width=1)
    sh((X,676),'ヴィガント',f(22,R),W); sh((1740,676),'0 → 12',f(22),GR,anchor='ra'); p.icon(IM+'icons/armor.png',1640,676,26)
    sh((X,710),'ヨハン',f(22,R),W); sh((1740,710),'8 → 12',f(22),GR,anchor='ra'); p.icon(IM+'icons/armor.png',1640,710,26)
    sh((X,744),'マンフレート',f(22,R),DIM); sh((1740,744),'14',f(22,R),DIM,anchor='ra'); p.icon(IM+'icons/armor.png',1680,744,26)
    p.band(X,1740,800,'')
    sh((X+110,808),'買う',f(36),W,anchor='ma'); p.price(X+230,810,30,30,ORANGE)
    p.back()
    p.im.convert('RGB').save('/tmp/mk/town/町_店_買う.png')
def sell():
    p=make('店','/tmp/dev/images/backgrounds/bg_shop.png',0.75,top_title='町')
    sh=p.sh; X=1340
    sh((X,330),'買う',f(28),DIM); sh((X+100,330),'売る',f(28),W); ImageDraw.Draw(p.im).line((X+96,372,X+160,372),fill=GOLD,width=3)
    sh((240,330),'欲しいもの　鎧',f(26),GOLD)
    I=IM
    rows=[(560,[(I+'items/mail.png',22,None,GR,'鎖帷子','［中］'),(I+'items/ar_rusty_mail.png',5,None,W,'錆びた鎖鎧','［重］')])]
    goods(p,rows,(0,0))
    sh((X,410),'鎖帷子',f(34),GR)
    sh((X,458),'並　中の鎧',f(22,R),DIM)
    p.icon(IM+'icons/armor.png',X,500,36); sh((X+46,500),'28',f(28),W)
    sh((X,542),'山札を混ぜ直すたびに 疲労 +1',f(24,R),W)
    sh((X,590),'欲しいもの　高く売れる',f(22),GOLD)
    ImageDraw.Draw(p.im).line((X,640,1740,640),fill=(226,184,84,90),width=1)
    sh((X,654),'荷物の中',f(22,R),DIM)
    sh((X,688),'ヴィガントが付けると',f(22,R),W); sh((1740,688),'0 → 28',f(22),GR,anchor='ra'); p.icon(IM+'icons/armor.png',1640,688,26)
    p.band(X,1740,800,''); sh((X+110,808),'売る',f(36),W,anchor='ma'); p.price(X+230,810,22,30,GOLD)
    p.back()
    p.im.convert('RGB').save('/tmp/mk/town/町_店_売る.png')
import os; os.makedirs('/tmp/mk/town',exist_ok=True)
buy(); sell()
