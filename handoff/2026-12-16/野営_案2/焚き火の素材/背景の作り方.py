import sys; sys.path.insert(0,'/tmp/mk'); import props as P
from PIL import Image, ImageDraw
bg=Image.open('/tmp/dev/images/backgrounds/bg_camp_1.png').convert('RGBA')
# erase old bottom props: stretch clean ground strip
strip=bg.crop((0,1000,2560,1060)).resize((2560,440))
bg.paste(strip,(0,1000))
k=1/0.63125
def S(v): return int(v*k)
def by(sy): return int(1440-(1032-sy)*k)
G=by(600)  # ground line for props
bg.alpha_composite(P.glow(bg.size,(S(940-152),G),S(1100),(255,140,50),35))
for cx,w,h,dm in [(330,300,200,0.32),(645,340,230,0.36),(1275,340,230,0.36),(1590,300,200,0.32)]:
    t=P.tent(S(w),S(h),dm); bg.alpha_composite(t,(S(cx-152)-S(w)//2,G-S(h)-S(10)))
d=ImageDraw.Draw(bg); fx=S(960-152)
d.line((fx,G-S(300),fx,G-S(205)),fill=(40,30,22),width=8); d.polygon([(fx+3,G-S(298)),(fx+S(50),G-S(285)),(fx+3,G-S(270))],fill=(90,28,28),outline=(22,18,16))
bg.alpha_composite(P.glow(bg.size,(S(960-152),G),S(420),(255,170,70),70))
#(S(130),S(36)),(S(960-152)-S(220),G-S(30)))
fi=P.fire(S(190),S(210)); from PIL import ImageEnhance; a=fi.getchannel('A'); fi=ImageEnhance.Brightness(fi.convert('RGB')).enhance(0.6).convert('RGBA'); fi.putalpha(a); bg.alpha_composite(fi,(S(960-152)-S(95),G-S(195)))
#(S(60),S(76)),(S(960-152)+S(140),G-S(72)))
bg.convert('RGB').save('/tmp/mk/bg_camp_焚き火.png')
