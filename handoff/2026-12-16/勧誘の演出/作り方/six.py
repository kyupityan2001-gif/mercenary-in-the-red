import sys; sys.argv=['x']
exec(open('/tmp/mock/reveal.py').read().split("out={}")[0])
from PIL import ImageOps
def scene(text_who, text, face, greet=False):
    bg=base.copy()
    reg=bg.crop((1160,60,W,700)).filter(ImageFilter.GaussianBlur(18)); reg=ImageEnhance.Brightness(reg).enhance(.7); bg.paste(reg,(1160,60))
    reg=bg.crop((1380,0,W,60)).filter(ImageFilter.GaussianBlur(10)); bg.paste(reg,(1380,0))
    # cool green grade + darken
    g=ImageOps.colorize(ImageOps.grayscale(bg.convert('RGB')),(4,12,12),(120,190,170)).convert('RGBA')
    bg=Image.blend(bg,g,.55); bg=ImageEnhance.Brightness(bg).enhance(.55)
    # green candle flames
    L=Image.new('RGBA',(W,H)); d=ImageDraw.Draw(L)
    for (x,y,r) in [(600,118,70),(690,118,70),(1138,285,80),(455,560,60)]:
        d.ellipse((x-r,y-r,x+r,y+r),fill=(120,255,200,120))
    bg.alpha_composite(L.filter(ImageFilter.GaussianBlur(30)))
    d=ImageDraw.Draw(bg,'RGBA')
    for (x,y) in [(600,112),(690,112),(1138,280),(455,556)]:
        d.polygon([(x,y-16),(x+7,y+2),(x,y+8),(x-7,y+2)],fill=(170,255,220,255))
    # pool of light on the floor
    P=Image.new('RGBA',(W,H)); ImageDraw.Draw(P).ellipse((400,640,900,760),fill=(120,255,210,90)); bg.alpha_composite(P.filter(ImageFilter.GaussianBlur(25)))
    # scale-pattern glimmer on floor
    d=ImageDraw.Draw(bg,'RGBA')
    for i in range(14):
        x=470+i*28; y=700+(i%2)*14
        d.arc((x-14,y-8,x+14,y+8),0,180,fill=(170,255,220,110),width=2)
    # Ilsa standing
    il=Image.open('/tmp/stand/ilsa_stand.png').convert('RGBA'); s=(H-150)/il.height*1.05
    il=il.resize((int(il.width*s),int(il.height*s)))
    pos=(650-il.width//2,30)
    fig=Image.new('RGBA',(W,H)); fig.alpha_composite(il,pos)
    bg.alpha_composite(glow(fig,40,(110,240,200),1)); bg.alpha_composite(fig)
    # few motes, subtle
    bg.alpha_composite(particles((170,255,225),18,31,(2,4),(400,80,950,640)))
    # title like a chapter heading
    d=ImageDraw.Draw(bg,'RGBA')
    d.text((1000,300),"ほんものの魔法使い",font=f(28,S),fill=(190,235,215))
    d.text((1000,338),"「鱗の手」イルザ",font=f(64,S),fill=(232,248,238))
    d.line((1002,432,1420,432),fill=(170,220,200,200),width=2)
    for k in range(6): star(d,1016+k*30,454,10,(200,180,120,255),(80,60,30,255),2)
    if greet:
        dd=ImageDraw.Draw(bg,'RGBA'); dd.rounded_rectangle((40,H-200,W-40,H-30),10,fill=(14,20,18,235),outline=(150,210,190,255),width=3)
        tw=dd.textlength(text_who,font=f(24))+40; dd.rectangle((68,H-222,68+tw,H-186),fill=(120,190,170,255)); dd.text((88,H-220),text_who,font=f(24),fill=(10,24,20))
        y=H-160
        for line in text.split('\n'): dd.text((84,y),line,font=f(30),fill=(236,246,240)); y+=46
        return bg
    return dialog(bg,text_who,text,face)
scene("ロッテ","……え？　ろうそくの火が……。\nわたし、こんな人……紹介したっけ……？","worried").convert('RGB').save('/tmp/mock/rev/★6_出た瞬間.png')
scene("イルザ","……「鱗の手」と呼ばれている。\nあなたが呼んだんじゃない。わたしが来たの。",None,True).convert('RGB').save('/tmp/mock/rev/★6_本人のあいさつ.png')
