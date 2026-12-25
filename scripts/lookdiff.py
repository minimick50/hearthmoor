"""lookdiff.py before after : finds every person, creature and thing that looks different, and puts the old one beside the new one.
Pictures of what changed go to after/changed_*.jpg, and every place, old beside new, to after/places_*.jpg. All of them have to be looked at."""
import sys, os, glob
import numpy as np
from PIL import Image, ImageDraw
S="@WORK@/"; A,B=S+sys.argv[1]+"/",S+sys.argv[2]+"/"; COLS,ROWS,CW,CH=8,4,200,225
def book(d,w):
    out={}
    for l in open(d+w+".txt"):
        n,ids=l.split(); im=None
        for i,x in enumerate(ids.split(",")): out[x]=(n,i)
    return out
sheets={}
def cell(d,w,at):
    k=(d,w,at[0])
    if k not in sheets: sheets[k]=Image.open(f"{d}{w}_{at[0]}.jpg").convert("RGB")
    x,y=at[1]%COLS*CW,at[1]//COLS*CH; return sheets[k].crop((x,y,x+CW,y+CH))
for f in glob.glob(B+"changed_*.jpg")+glob.glob(B+"places_*.jpg"): os.remove(f)
for w in ("people","props"):
    a,b=book(A,w),book(B,w); hit=[]; gone=[x for x in a if x not in b]; top=0
    for x in a:
        if x in b:
            p,q=cell(A,w,a[x]),cell(B,w,b[x]); d=np.abs(np.asarray(p,int)-np.asarray(q,int)).max(2); share=(d>40).mean(); top=max(top,share)
            if share>0.004: hit.append((share,x,p,q))
    hit.sort(key=lambda h:-h[0]); print(f"{w}: {len(a)} before, {len(b)} now, {len(hit)} look different, {len(gone)} gone, {sum(x not in a for x in b)} new", ("GONE: "+" ".join(gone[:12])) if gone else "")
    for n in range(0,len(hit),16):
        o=Image.new("RGB",(4*(2*CW+10),4*(CH+14)),"#222")
        for i,(s,x,p,q) in enumerate(hit[n:n+16]): X,Y=i%4*(2*CW+10),i//4*(CH+14); o.paste(p,(X,Y)); o.paste(q,(X+CW,Y)); ImageDraw.Draw(o).text((X+4,Y+CH),f"{x}  {s*100:.1f}%  before | now",fill="#fff")
        o.save(f"{B}changed_{w}_{n//16:02d}.jpg",quality=88)
    if hit: print("   most changed:"," ".join(h[1] for h in hit[:14]))
pl=sorted(os.path.basename(f) for f in glob.glob(A+"place_*.jpg")); lost=[f for f in pl if not os.path.exists(B+f)]; pl=[f for f in pl if f not in lost]
for n in range(0,len(pl),8):
    o=Image.new("RGB",(4*400+30,4*225+30),"#222")
    for i,f in enumerate(pl[n:n+8]):
        for k,d in enumerate((A,B)): o.paste(Image.open(d+f).convert("RGB").resize((400,225),Image.LANCZOS),((i%2)*830+k*400,(i//2)*235))
    o.save(f"{B}places_{n//8:02d}.jpg",quality=86)
print(f"places: {len(pl)} to look at, {len(lost)} missing"); print(len(glob.glob(B+"changed_*.jpg"))+len(glob.glob(B+"places_*.jpg")),"pictures to look at in",sys.argv[2])
