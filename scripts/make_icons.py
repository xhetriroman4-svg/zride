#!/usr/bin/env python3
"""Generate Zride launcher icons (yellow rounded square + black bolt) for all densities."""
from PIL import Image, ImageDraw
import pathlib, math

RES = pathlib.Path('/home/z/my-project/app/android/res')
SIZES = {'mipmap-mdpi':48,'mipmap-hdpi':72,'mipmap-xhdpi':96,'mipmap-xxhdpi':144,'mipmap-xxxhdpi':192}

def rounded_gradient(size):
    img = Image.new('RGBA',(size,size),(0,0,0,0))
    d = ImageDraw.Draw(img)
    r = size*0.24
    # vertical gradient yellow -> amber
    grad = Image.new('RGBA',(size,size))
    gd = ImageDraw.Draw(grad)
    top=(255,210,0); bot=(255,158,0)
    for y in range(size):
        t=y/size
        gd.line([(0,y),(size,y)],fill=(int(top[0]+(bot[0]-top[0])*t),int(top[1]+(bot[1]-top[1])*t),int(top[2]+(bot[2]-top[2])*t),255))
    mask = Image.new('L',(size,size),0)
    md = ImageDraw.Draw(mask)
    md.rounded_rectangle([0,0,size-1,size-1],radius=int(r),fill=255)
    img.paste(grad,(0,0),mask)
    # black lightning bolt
    bx,by = size*0.18, size*0.12
    pts_norm=[(0.62,0.0),(0.08,0.56),(0.42,0.56),(0.30,1.0),(0.92,0.38),(0.52,0.38)]
    pts=[(bx+p[0]*size*0.64, by+p[1]*size*0.76) for p in pts_norm]
    d.polygon(pts,fill=(20,24,29,255))
    return img

for folder,size in SIZES.items():
    (RES/folder).mkdir(parents=True,exist_ok=True)
    im=rounded_gradient(size)
    im.save(RES/folder/'ic_launcher.png')
    print(folder, im.size)
print('icons done')
