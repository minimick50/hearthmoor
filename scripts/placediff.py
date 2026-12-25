"""placediff.py before after : which places look most different, by how much, after moving things are blurred away."""
import sys,glob,os
import numpy as np
from PIL import Image, ImageFilter
S="@WORK@/"; A,B=S+sys.argv[1]+"/",S+sys.argv[2]+"/"; r=[]
for f in sorted(glob.glob(A+"place_*.jpg")):
    n=os.path.basename(f); g=lambda d: np.asarray(Image.open(d+n).convert("RGB").resize((400,225),Image.LANCZOS).filter(ImageFilter.GaussianBlur(3)),float)
    r.append(((np.abs(g(A)-g(B)).max(2)>22).mean()*100,n))
r.sort(reverse=True); print(" ".join("%s:%.1f%%"%(n[6:9],v) for v,n in r[:24])); print("over 4%:",sum(v>4 for v,_ in r),"of",len(r))
