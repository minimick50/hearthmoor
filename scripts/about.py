import re,glob,sys
R="/home/user/hearthmoor/scripts/"; T=[]
for f in glob.glob(R+"**/*.gd",recursive=True):
    if f.endswith(("checks.gd","shots.gd")): continue
    for n,l in enumerate(open(f),1):
        for s in re.findall(r'"((?:[^"\\]|\\.)*)"',l):
            if " " in s and len(s)>10: T.append((f[len(R):],n,s))
for w in sys.argv[1:]:
    h=[t for t in T if re.search(w,t[2],re.I)]; print("## %s: %d"%(w,len(h)))
    for t in h[:9]: print("   %s:%d %s"%(t[0],t[1],t[2][:150]))
