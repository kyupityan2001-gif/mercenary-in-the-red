exec(open('/tmp/mock/reveal.py').read().split("out={}")[0])
def scene(who,text,face,greet=False):
    bg=base.copy()
    reg=bg.crop((1160,60,W,700)).filter(ImageFilter.GaussianBlur(18)); reg=ImageEnhance.Brightness(reg).enhance(.7); bg.paste(reg,(1160,60))
    reg=bg.crop((1380,0,W,60)).filter(ImageFilter.GaussianBlur(10)); bg.paste(reg,(1380,0))
    bg=ImageEnhance.Brightness(bg).enhance(.45)
    # warm light falling from the door (left) and a beam from above
    L=Image.new('RGBA',(W,H)); d=ImageDraw.Draw(L)
    d.polygon([(560,-20),(760,-20),(920,720),(380,720)],fill=(255,214,140,110))
    L=L.filter(ImageFilter.GaussianBlur(40)); bg.alpha_composite(L)
    # candles flare
    C=Image.new('RGBA',(W,H)); cd=ImageDraw.Draw(C)
    for (x,y,r) in [(600,118,90),(690,118,90),(1138,285,90),(455,560,70)]: cd.ellipse((x-r,y-r,x+r,y+r),fill=(255,190,90,120))
    bg.alpha_composite(C.filter(ImageFilter.GaussianBlur(30)))
    d=ImageDraw.Draw(bg,'RGBA')
    for (x,y) in [(600,112),(690,112),(1138,280),(455,556)]: d.polygon([(x,y-20),(x+8,y+2),(x,y+10),(x-8,y+2)],fill=(255,230,150,255))
    P=Image.new('RGBA',(W,H)); ImageDraw.Draw(P).ellipse((400,640,900,770),fill=(255,210,120,110)); bg.alpha_composite(P.filter(ImageFilter.GaussianBlur(25)))
    fig=Image.open('/tmp/races/all/irene.png').convert('RGBA'); s=1.75; fig=fig.resize((int(fig.width*s),int(fig.height*s)))
    F=Image.new('RGBA',(W,H)); F.alpha_composite(fig,(650-fig.width//2,H-150-fig.height))
    bg.alpha_composite(glow(F,40,(255,200,110),1)); bg.alpha_composite(F)
    bg.alpha_composite(particles((255,220,150),24,41,(2,4),(380,60,960,660)))
    d=ImageDraw.Draw(bg,'RGBA')
    d.text((960,110),"伝説の傭兵",font=f(28,S),fill=(250,220,160))
    d.text((960,148),"「赤い風」のイレーネ",font=f(56,S),fill=(255,244,220))
    d.line((962,238,1460,238),fill=(220,170,90,220),width=2)
    for k in range(5): star(d,976+k*30,260,10,(220,180,90,255),(90,60,20,255),2)
    d.text((1140,250),"人間・槍",font=f(22),fill=(230,205,160))
    if greet:
        dd=ImageDraw.Draw(bg,'RGBA'); dd.rounded_rectangle((40,H-200,W-40,H-30),10,fill=(24,16,12,235),outline=(214,168,74,255),width=4)
        tw=dd.textlength(who,font=f(24))+40; dd.rectangle((68,H-222,68+tw,H-186),fill=(190,90,70,255)); dd.text((88,H-220),who,font=f(24),fill=(30,10,6))
        y=H-160
        for line in text.split('\n'): dd.text((84,y),line,font=f(30),fill=(246,236,214)); y+=46
        return bg
    return dialog(bg,who,text,face)
scene("ロッテ","う、うそ……本物だ……！\nおやじさん！ おやじさーん！！","surprised").convert('RGB').save('/tmp/mock/rev/★5_出た瞬間.png')
scene("イレーネ","……イレーネ。\n走れる場所さえくれれば、騎兵はひとりも残さない。",None,True).convert('RGB').save('/tmp/mock/rev/★5_本人のあいさつ.png')
