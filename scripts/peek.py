"""peek.py out name,name : pictures of models straight from Blender, without writing them into the game."""
import sys; out,names=sys.argv[1],sys.argv[2].split(","); sys.argv=["x"]; sys.path.insert(0,"tools"); import os
src=open("tools/build_props.py").read(); i=src.index("def icons(names):"); j=src.index("\ndef ",i+5) if "\ndef " in src[i+5:] else src.index("\nif ",i); body=src[i:j]
code=src[:i]+body.replace('def icons(names):','def peek(names,out):').replace('p=f"{ROOT}/assets/icons/{n}.png"','p=f"{out}/{n}.png"').replace("bi.outline(p);","")
g={"__name__":"x","__file__":os.path.abspath("tools/build_props.py")}; exec(compile(code,"tools/build_props.py","exec"),g); os.makedirs(out,exist_ok=True)
import time; t=time.time(); g["peek"](names,out)
for k,n in enumerate(names): m=g["Mesh"](k+3); g["P"][n](m); print("TRIS",n,m.tris())
print("PEEK",len(names),round(time.time()-t,1))
