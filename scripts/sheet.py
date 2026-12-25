"""sheet.py dir out cols scale names... : a contact sheet"""
import sys,os
from PIL import Image,ImageDraw
S="@WORK@/"
d,out,cols,k=sys.argv[1],sys.argv[2],int(sys.argv[3]),float(sys.argv[4]); n=[x for x in sys.argv[5:] if os.path.exists(S+d+"/"+x.split("@")[0]+".png")]
ims=[]
for x in n:
    nm,_,crop=x.partition("@"); im=Image.open(S+d+"/"+nm+".png").convert("RGB")
    if crop: im=im.crop(tuple(int(q) for q in crop.split(",")))
    im=im.resize((round(im.width*k),round(im.height*k)),Image.LANCZOS); ims.append((nm,im))
w=max(i.width for _,i in ims); h=max(i.height for _,i in ims); o=Image.new("RGB",(w*cols,h*((len(ims)+cols-1)//cols)))
for i,(nm,im) in enumerate(ims): o.paste(im,((i%cols)*w,(i//cols)*h)); ImageDraw.Draw(o).text(((i%cols)*w+4,(i//cols)*h+h-12),nm,fill="#0f0")
o.save(S+out,quality=88); print(o.size)
