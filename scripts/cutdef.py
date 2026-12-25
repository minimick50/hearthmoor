"""cutdef.py file name name ... : takes functions out of a file in tools/, with their decorator."""
import sys; R="/home/user/hearthmoor/tools/"; path=sys.argv[1]
for name in sys.argv[2:]:
    s=open(R+path).read(); import re; m=[x for x in re.finditer(r"(?m)^( *)def %s\(m"%name,s)]; assert len(m)==1,(path,name,len(m)); i=m[0].start(); ind=len(m[0].group(1)); k=s.rindex("\n",0,i-1)+1 if i>0 else 0
    if s[k:i].strip().startswith("@"): i=k
    j=s.index("\n",m[0].end())+1; L=s[j:].split("\n"); q=0
    while L[q].strip() and (len(L[q])-len(L[q].lstrip()))>ind: q+=1
    j+=sum(len(x)+1 for x in L[:q]); s=s[:i]+s[j:]; open(R+path,"w").write(s)
