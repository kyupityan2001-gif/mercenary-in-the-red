import sys
from PIL import Image, ImageDraw, ImageFont
R='/home/user/repo/'
bg = Image.open(sys.argv[1]).convert('RGBA')
W,H = bg.size
# phone-like crop: 2252x1080 viewport -> bg scaled 0.8797, crop 93 top
k = 2252/2560
im = bg.resize((2252, round(H*k)), Image.LANCZOS).crop((0, 93, 2252, 93+1080))
d = ImageDraw.Draw(im)
def paste(path, box):
    p = Image.open(path).convert('RGBA'); x0,y0,x1,y1 = box
    p.thumbnail((x1-x0, y1-y0), Image.LANCZOS)
    im.alpha_composite(p, (x0+(x1-x0-p.width)//2, y0+(y1-y0-p.height)))
paste(R+'images/footman.png', (283, 351, 622, 749))
paste(R+'images/knight.png', (1640, 351, 1956, 749))
f = ImageFont.truetype(R+'fonts/shipporimincho/ShipporiMincho-Bold.ttf', 96)
for t, y in [('傭兵団、', 222), ('本日も赤字', 345)]:
    tw = d.textlength(t, font=f); x = 1126 - tw/2 + (40 if y==222 else 0)
    d.text((x+5, y+6), t, font=f, fill=(20,16,20,200))
    d.text((x, y), t, font=f, fill=(250,244,232), stroke_width=3, stroke_fill=(40,30,30))
g = ImageFont.truetype(R+'fonts/notosansjp/NotoSansJP-wght.ttf', 40)
def btn(x0,y0,x1,y1,t,dim=False):
    d.rounded_rectangle((x0,y0,x1,y1), 6, fill=(38,40,46,235))
    tw = d.textlength(t, font=g); d.text(((x0+x1)/2-tw/2, (y0+y1)/2-30), t, font=g, fill=(150,150,160) if dim else (235,235,240))
btn(750,570,1484,665,'スタート'); btn(750,677,1110,770,'続きから',True); btn(1125,677,1484,770,'無名の 団の記録')
btn(750,782,1110,877,'はじまりの語り'); btn(1125,782,1484,877,'データ移行')
d.rounded_rectangle((1633,21,2125,122), 6, fill=(38,40,46,235)); d.text((1660,40), '名声 19（無名の団） | 蓄え 19', font=ImageFont.truetype(R+'fonts/notosansjp/NotoSansJP-wght.ttf', 32), fill=(230,230,235))
c = ImageFont.truetype(R+'fonts/notosansjp/NotoSansJP-wght.ttf', 27)
d.text((20,995), 'フォント: Noto Sans JP、Noto Sans KR、Noto Sans SC（Adobe、Google）、Noto Sans Symbols 2（Google）。どれも SIL Open Font License 1.1', font=c, fill=(140,148,168))
d.text((20,1035), '題字: しっぽり明朝（FONTDASU）、Zen Antique（Yoshimichi Ohira）、解星 特ミン（Font-Kai）、Cinzel（Natanael Gama）', font=c, fill=(140,148,168))
im.convert('RGB').save(sys.argv[2], quality=90)
