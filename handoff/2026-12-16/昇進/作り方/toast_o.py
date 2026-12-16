import sys; sys.path.insert(0,'/tmp/mk')
from pbase import f,W
from PIL import Image, ImageDraw, ImageFilter
im=Image.open('/tmp/mk/promo_o/勝利.png').convert('RGBA')
x0,y0,w,h=1400,860,490,140
g=Image.new('RGBA',im.size); ImageDraw.Draw(g).rounded_rectangle((x0-6,y0-6,x0+w+6,y0+h+6),14,fill=(255,200,70,150)); im.alpha_composite(g.filter(ImageFilter.GaussianBlur(14)))
d=ImageDraw.Draw(im); d.rounded_rectangle((x0,y0,x0+w,y0+h),10,fill=(51,46,31),outline=(217,173,64),width=3)
m=Image.open('/tmp/dev/images/ui/medal.png').convert('RGBA').resize((100,100),Image.LANCZOS); im.alpha_composite(m,(x0+18,y0+20))
d.text((x0+135,y0+14),'勲章を手に入れた！',font=f(24),fill=(250,200,70))
d.text((x0+135,y0+44),'死霊祓い',font=f(44),fill=(240,240,240))
d.text((x0+135,y0+102),'死霊術師を倒す',font=f(22),fill=(200,200,200))
im.convert('RGB').save('/tmp/mk/promo_o/勲章の知らせ.png')
