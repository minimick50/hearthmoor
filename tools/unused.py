"""Lists functions, constants, variables and files that nothing uses. Run: python3 tools/unused.py
A name counts as used if it appears anywhere else in the scripts, so this never reports something that is only reached by name."""
import re,glob,os,json,collections
R=os.path.join(os.path.dirname(os.path.abspath(__file__)),"..")
os.chdir(R)
GD=glob.glob("scripts/**/*.gd",recursive=True); T=glob.glob("tests/*.gd")
src={f:open(f).read() for f in GD+T}
words=collections.Counter()
for f,s in src.items():
    words.update(re.findall(r"[A-Za-z_]\w*",re.sub(r"(?m)^\s*##?.*$","",s)))
engine={"_ready","_process","_input","_unhandled_input","_draw","_gui_input","_notification","_init","_enter_tree","_exit_tree","_post_import","_make_custom_tooltip","_get_drag_data","_can_drop_data","_drop_data","_unhandled_key_input","_physics_process"}
for f in GD:
    for kind,name in re.findall(r"(?m)^\s*(?:static )?(func|const|var|signal|enum)\s+([A-Za-z_]\w*)",src[f]):
        if words[name]<=1 and name not in engine: print("%-6s %-26s %s"%(kind,name,f))
    game=re.sub(r"(?m)^\s*##?.*$","",src[f])
only=[]
gw=collections.Counter()
for f in GD:
    if not re.search(r"(checks|shots)\.gd$",f): gw.update(re.findall(r"[A-Za-z_]\w*",re.sub(r"(?m)^\s*##?.*$","",src[f])))
for f in GD:
    if re.search(r"(checks|shots)\.gd$",f): continue
    for name in re.findall(r"(?m)^(?:static )?func\s+([A-Za-z_]\w*)",src[f]):
        if gw[name]<=1 and words[name]>1 and name not in engine: only.append("%s (%s)"%(name,f))
print("only used by tests:",only)
