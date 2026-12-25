"""placetop.py old new n : the n places that changed most, before and after, in pl.jpg"""
from PIL import Image; import glob,os,sys
import numpy as np
S='@WORK@/'; o,n,k=sys.argv[1],sys.argv[2],int(sys.argv[3]); d=[]
for a in sorted(glob.glob(S+o+'/place_*.jpg')):
    b=a.replace(o,n)
    if os.path.exists(b): x,y=[np.asarray(Image.open(f).convert('RGB').resize((240,135)),float) for f in (a,b)]; d.append((abs(x-y).mean(),a,b))
d.sort(reverse=True); l=d[:k]; h=270; W=Image.new('RGB',(1920,h*((len(l)+1)//2)))
for i,(q,a,b) in enumerate(l): x=i%2*960; y=i//2*h; W.paste(Image.open(a).convert('RGB').resize((480,h)),(x,y)); W.paste(Image.open(b).convert('RGB').resize((480,h)),(x+480,y)); print(round(q,1),a[-7:-4],end=" ")
W.save(S+'pl.jpg',quality=84)
