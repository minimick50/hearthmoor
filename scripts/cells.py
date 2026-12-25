import sys
from PIL import Image, ImageDraw
S="@WORK@/"; want=sys.argv[1].split(","); idx={}
import os
for l in open(S+"look_new/props.txt"):
    n,names=l.split(None,1)
    for k,m in enumerate(names.strip().split(",")): idx[m]=(n,k)
W=9; o=Image.new("RGB",(W*200,-(-len(want)//W)*225)); d=ImageDraw.Draw(o)
for i,m in enumerate(want):
    if m not in idx: print("no",m); continue
    n,k=idx[m]; im=Image.open(S+"look_new/props_%s.jpg"%n) if os.path.exists(S+"look_new/props_%s.jpg"%n) else Image.open(S+"look_new/props_%d.jpg"%int(n)); im.load()
    cw,ch=im.width/8,im.height/4; c=im.crop((int(k%8*cw),int(k//8*ch),int((k%8+1)*cw),int((k//8+1)*ch))).resize((200,int(200*ch/cw))); o.paste(c,(i%W*200,i//W*225)); d.text((i%W*200+3,i//W*225+3),m,fill="black")
o.save(S+"z.jpg",quality=85)
