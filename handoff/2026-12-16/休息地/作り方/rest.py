import sys; sys.path.insert(0,'/tmp/mk'); from pbase import *
RED=(225,95,80)
def rest(hover=1,chosen=None,left=2,out='/tmp/mk/rest/休息地.png'):
    p=make('休息地',IM+'backgrounds/bg_rest_1.png',0.55,tabs=('休息地','団','装備','仕込み'),top_title='休息地'); sh=p.sh
    d=ImageDraw.Draw(p.im); d.rectangle((700,128,1000,174),fill=(17,20,28))
    sh((850,132),'休息地　1枚目 10／15',f(30,R),(235,235,235),anchor='ma')
    I=IM+'icons/'
    C=[(I+'map_rest.png','休む','全員の HP を 30% 戻す','減った HP がない'),
       (I+'merit.png','鍛える','1人に戦功 +3',None),
       (IM+'ui/card_remove.png','削る','1人のカードを 1枚外す',None),
       (I+'rest_talk.png','語らう','1人の悪い素質を消す',None),
       (I+'rest_forage.png','野草と獲物','@forage',None),
       (I+'rest_mend.png','手入れ','並か良品の装備 1つを上質に',None)]
    sh((1740,300),f'あと {left}',f(30),GOLD,anchor='ra')
    for i,(ic,nm,txt,no) in enumerate(C):
        cx=560+(i%3)*400; y=330+(i//3)*310
        if i==hover: p.glow((cx-90,y-10,cx+90,y+120),(255,200,90,120),18)
        m=Image.open(ic).convert('RGBA').resize((110,110),Image.LANCZOS)
        if no or i==chosen:
            a=m.getchannel('A').point(lambda v:v*0.35); m=ImageEnhance.Brightness(m.convert('RGB')).enhance(0.6).convert('RGBA'); m.putalpha(a)
        p.im.alpha_composite(m,(cx-55,y))
        col=GOLD if i==hover else (DIM if (no or i==chosen) else W)
        sh((cx,y+124),nm,f(40),col,anchor='ma')
        if i==hover: ImageDraw.Draw(p.im).line((cx-40,y+176,cx+40,y+176),fill=GOLD,width=2)
        if txt=='@forage':
            ft=f(23,R); tc=DIM if (no or i==chosen) else W
            parts=[('i','tr_herb'),('t','か'),('i','tr_fur'),('t','を ×2 手に入れる')]
            dd=ImageDraw.Draw(p.im); tot=sum(36 if k=='i' else dd.textlength(v,font=ft)+8 for k,v in parts); x=cx-tot/2
            for k,v in parts:
                if k=='i': p.icon(I+v+'.png',x,y+182,34); x+=36
                else: sh((x+4,y+186),v,ft,tc); x+=dd.textlength(v,font=ft)+8
        else: sh((cx,y+186),txt,f(23,R),DIM if (no or i==chosen) else W,anchor='ma')
        if no: sh((cx,y+222),no,f(21,R),RED,anchor='ma')
        if i==chosen: sh((cx,y+222),'選んだ',f(21),GOLD,anchor='ma')
    sep=Image.new('RGBA',p.im.size,(0,0,0,0)); sd=ImageDraw.Draw(sep)
    for x in (760,1160):
        for y0,y1 in ((340,600),(650,910)): sd.line((x,y0,x,y1),fill=(226,184,84,110),width=2)
    for x0,x1 in ((390,730),(790,1130),(1190,1530)): sd.line((x0,624,x1,624),fill=(226,184,84,110),width=2)
    p.im.alpha_composite(sep)
    p.band(1340,1740,950,'出発')
    p.im.convert('RGB').save(out)
rest()
rest(hover=-1,chosen=1,left=1,out='/tmp/mk/rest/休息地_1つ選んだあと.png')
