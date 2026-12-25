R="/home/user/hearthmoor/"
def patch(p,reps):
    s=open(R+p).read()
    for a,b,*n in reps: assert s.count(a)==(n[0] if n else 1),(p,a[:110],s.count(a)); s=s.replace(a,b)
    open(R+p,"w").write(s)
def words(p, d):
    """Swaps whole texts in a file. Each has to be there."""
    s=open(R+p).read(); miss=[]
    for a,b in d.items():
        q='"'+a.replace('"','\\"')+'"'; r='"'+b.replace('"','\\"')+'"'
        if q not in s: miss.append(a[:90]); continue
        s=s.replace(q,r)
    open(R+p,"w").write(s)
    if miss: print("MISSING in",p,*miss,sep="\n   ")
