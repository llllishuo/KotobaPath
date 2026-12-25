from PIL import Image, ImageDraw, ImageFont
from pathlib import Path
root=Path(r'D:\Soft\KotobaPath\app')
size=1024
img=Image.new('RGBA',(size,size),(0,0,0,0))
# gradient
grad=Image.new('RGBA',(size,size))
p=grad.load()
for y in range(size):
    for x in range(size):
        t=(x+y)/(2*size)
        r=int(22+(49-22)*t); g=int(140+(183-140)*t); b=int(128+(167-128)*t)
        p[x,y]=(r,g,b,255)
mask=Image.new('L',(size,size),0)
d=ImageDraw.Draw(mask)
d.rounded_rectangle((0,0,size-1,size-1), radius=240, fill=255)
img.paste(grad,(0,0),mask)
d=ImageDraw.Draw(img)
font=None
for fp in [r'C:\Windows\Fonts\msyhbd.ttc',r'C:\Windows\Fonts\msyh.ttc',r'C:\Windows\Fonts\simhei.ttf',r'C:\Windows\Fonts\YuGothB.ttc']:
    try:
        font=ImageFont.truetype(fp, 590); break
    except Exception as e: print('font fail',fp,e)
if font is None:
    font=ImageFont.load_default()
bbox=d.textbbox((0,0),'言',font=font)
w=bbox[2]-bbox[0]; h=bbox[3]-bbox[1]
d.text(((size-w)/2-bbox[0],(size-h)/2-bbox[1]),'言',font=font,fill=(255,255,255,255))
# shadow line accent
img.save(root/'windows'/'runner'/'resources'/'app_icon.ico', sizes=[(16,16),(24,24),(32,32),(48,48),(64,64),(128,128),(256,256)])
# save preview
preview=root/'assets'/'app_icon_1024.png'
img.save(preview)
# android mipmaps
sizes={'mdpi':48,'hdpi':72,'xhdpi':96,'xxhdpi':144,'xxxhdpi':192}
for name,px in sizes.items():
    out=root/'android'/'app'/'src'/'main'/'res'/f'mipmap-{name}'/'ic_launcher.png'
    img.resize((px,px), Image.LANCZOS).save(out)
print('icons written', preview)
