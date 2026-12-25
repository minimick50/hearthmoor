"""plain.py : models with few triangles for their size, with how often the scripts mention them."""
import json,struct,glob,re,subprocess,os
txt="".join(open(f).read() for f in glob.glob("scripts/**/*.gd",recursive=True)); use={}
for w in re.findall(r'"([a-z_0-9]+)"',txt): use[w]=use.get(w,0)+1
R=[]
for f in glob.glob("assets/models/*.glb"):
    n=os.path.basename(f)[:-4]
    if n.startswith("char_") or n not in use: continue
    b=open(f,"rb").read(); l=struct.unpack("<I",b[12:16])[0]; j=json.loads(b[20:20+l]); P=[p for m in j["meshes"] for p in m["primitives"]]; tri=sum(j["accessors"][p["indices"]]["count"]//3 for p in P); a=[j["accessors"][p["attributes"]["POSITION"]] for p in P]; s=[max(x["max"][k] for x in a)-min(x["min"][k] for x in a) for k in range(3)]; v=sorted(s)[1]*sorted(s)[2]
    R.append((tri/ (v+.15),n,tri,use[n],[round(x,1) for x in s]))
R=[r for r in R if r[2]<260 and r[1] not in ("rock_limestone",)]; R.sort(key=lambda r:-r[3]); print(len(R)); print("; ".join(f"{r[1]} {r[2]}t x{r[3]} {r[4]}" for r in R[:95]))
