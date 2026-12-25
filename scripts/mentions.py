"""For everything in the world that can be used: how many lines that a player can read (speech, guide, quests, quilts, advice) name it, leaving out its own row."""
import re,glob
S="@WORK@/"; R="/home/user/hearthmoor/scripts/"
text=[]
for f in glob.glob(R+"**/*.gd",recursive=True):
    if f.endswith(("checks.gd","shots.gd")): continue
    for l in open(f):
        if re.search(r'"(ex|examine)":',l) and not re.search(r'npc\(|note\(|stages',l): l=re.sub(r'"(ex|examine|name)": "(?:[^"\\]|\\.)*"',"",l)
        for s in re.findall(r'"((?:[^"\\]|\\.)*)"',l):
            if " " in s and len(s)>12: text.append(s.lower())
rows=[]
SKIP=re.compile(r"door|stairs|ladder|bank|chest|crate|tree$|^rock_|_logs|signpost|exit|^dl_|_out$|_in$|bench")
for l in open(S+"things.tsv"):
    _,i,name,n,opts,at,deep=l.rstrip("\n").split("\t")
    if not opts or SKIP.search(i): continue
    k=name.lower().strip(); k2=re.sub(r"^(the|a|an|old|big|small|little) ","",k)
    c=sum(1 for t in text if k2 in t)
    rows.append((c,i,name,n,opts,at,deep))
rows.sort()
print(len(rows))
for r in rows:
    if r[0]<=1: print("%d %s \"%s\" x%s [%s] %s%s"%(r[0],r[1],r[2],r[3],r[4],r[5]," deep" if r[6]=="true" else ""))
