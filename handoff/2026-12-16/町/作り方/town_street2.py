import sys; sys.path.insert(0,'/tmp/mk'); from pbase import *
p=make('町','/tmp/mk/bg_town_作り直し.png',1.0,tabs=('町','団','装備','仕込み'),top_title='町')
im=p.im
def sign(cx,y,ic):
    d=ImageDraw.Draw(im)
    d.line((cx-80,y-24,cx+80,y-24),fill=INK,width=8)
    for x in (cx-54,cx+54): d.line((x,y-24,x,y-6),fill=(70,60,50),width=4)
    d.rounded_rectangle((cx-72,y-8,cx+72,y+112),12,fill=(112,78,46),outline=INK,width=5)
    d.rectangle((cx+34,y,cx+66,y+104),fill=(94,64,38))
    p.icon(IM+(ic if '/' in ic else 'icons/'+ic)+'.png',cx-50,y+2,100)
for cx,ic,lb in [(330,'ui/tavern','酒場'),(640,'pouch_bandage','治療'),(960,'war_purse','店'),(1290,'master_anvil','鍛冶屋'),(1620,'wooden_sword','修練場')]:
    if lb=='鍛冶屋': p.glow((cx-90,640,cx+90,780),(255,200,90,120),14)
    sign(cx,650,ic)
    if lb=='鍛冶屋': ImageDraw.Draw(im).ellipse((cx+56,630,cx+84,658),fill=(200,60,50),outline=INK,width=3)
    p.sh((cx,786),lb,f(40),W,anchor='ma')
p.band(1340,1740,950,'出発')
im.convert('RGB').save('/tmp/mk/town/町_通り.png')
