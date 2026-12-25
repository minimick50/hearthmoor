"""What two players joined together see, compared. Their snapshots can be a tick apart, so a creature may be one step on (two tiles in all), and one at the
very edge of what counts (26 tiles from either player) may be on one list alone."""
import json
S="@WORK@/"; AT=((48,97),(50,96))
def rd(x):
    t=open(S+"same_"+x).read(); i=t.index("["); return {q[0]:q for q in json.loads(t[i:].strip().split("\n")[0])}
a,b=rd("a"),rd("b"); edge=lambda q: any(max(abs(q[1]-x),abs(q[2]-z))>=24 for x,z in AT); far=lambda p,q: max(abs(p[1]-q[1]),abs(p[2]-q[2]))>2 or abs(p[3]-q[3])>0
print(len(a),len(b),"only a",[a[k] for k in a if k not in b and not edge(a[k])],"only b",[b[k] for k in b if k not in a and not edge(b[k])],"differ",[(a[k],b[k]) for k in a if k in b and far(a[k],b[k])][:8])
