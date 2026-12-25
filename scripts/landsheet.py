import sys,glob
from PIL import Image, ImageDraw
S="@WORK@/"; d=sys.argv[1]; fs=sorted(glob.glob(S+d+"/land_*.jpg")); W=6; w,h=340,191
n=-(-len(fs)//2)
for part in range(2):
    sub=fs[part*n:(part+1)*n]; o=Image.new("RGB",(W*w,-(-len(sub)//W)*h)); dr=ImageDraw.Draw(o)
    for k,f in enumerate(sub): o.paste(Image.open(f).convert("RGB").resize((w,h),Image.LANCZOS),(k%W*w,k//W*h)); dr.text((k%W*w+4,k//W*h+2),f[-7:-4],fill="white",stroke_width=2,stroke_fill="black")
    o.save(S+d+"_%d.jpg"%part,quality=85)
