"""Builds the stranger monsters as jointed parts, with those of the content packs. The game animates the joints by name.
Everybody faces -Y in Blender (+Z in Godot). People are in build_people.py, and the everyday animals in build_beasts.py and menagerie.py."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from blender_lib import *
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); OUT = os.path.join(ROOT, "assets/models")
W="#ffffff"; G="#d8d8d8"
def M(): return Mesh(7)

def quad(body, head, legh, legw, bl, bw, bh, headf, extra=None, legc=None, tail=None, spread=.32):
    root = empty("root"); b = M(); body(b); bo = b.obj("body",root,(0,0,legh+bh/2))
    h = M(); headf(h); h.obj("head",bo,head)
    for i,(x,y) in enumerate(((-1,-1),(1,-1),(-1,1),(1,1))):
        M().box((0,0,-legh/2),(legw,legw,legh),legc or "#ffffff",top=1.25).obj(f"leg{i}",root,(x*bw*spread,y*bl*.36,legh+.04))
    if tail: t = M(); tail(t); t.obj("tail",bo,(0,bl/2,bh*.25))
    return root
def eyes(h,x,y,z,s=.03,c="#15110f"): [h.box((sx*x,y,z),(s,s,s),c) for sx in(-1,1)]
def goose():
    root = empty("root"); F="#f6f3ea"; O="#ee8f28"
    bo = M().ball((0,0,0),.23,F,(.88,1.4,.88),2,.02).ball((0,.24,.05),.13,"#e6e0d2",(.8,1.3,.6),1,.03).box((0,.40,.10),(.14,.16,.04),F,(-20,0,0)).ball((0,-.20,.02),.17,F,(.9,.9,1),1,.02).obj("body",root,(0,0,.42))
    M().cyl((0,.0,.0),.075,.05,.44,F,8,(10,0,0),base=True).ball((0,-.10,.47),.085,F,(.85,1.2,.9),2).cyl((0,-.19,.455),.042,.02,.14,O,6,(96,0,0),base=True).ball((0,-.185,.485),.03,O).ball((-.06,-.135,.495),.016,"#15110f").ball((.06,-.135,.495),.016,"#15110f").box((-.06,-.135,.522),(.03,.05,.012),"#8a8474",(18,-14,0)).box((.06,-.135,.522),(.03,.05,.012),"#8a8474",(18,14,0)).obj("head",bo,(0,-.25,.08))
    for s,x in(("R",-1),("L",1)):
        M().ball((x*.02,.06,-.02),.17,"#e4ded0",(.22,1.45,.75),1,.02).box((x*.03,.27,-.01),(.035,.18,.09),"#c8c2b4",(-8,0,0)).obj("wing"+s,bo,(x*.18,-.02,.05)); M().box((0,0,-.12),(.035,.035,.24),O).box((0,-.06,-.235),(.14,.17,.02),O,(0,0,0)).obj("leg"+("0" if x<0 else "1"),root,(x*.09,0,.25))
    return root
def maud():
    """A great bronze bell with a face in it, hung with chain."""
    root = empty("root"); C="#a8895a"; D="#7a6340"; V="#4f7a6a"
    m = M().lathe([(.62,-.52),(.60,-.46),(.47,-.20),(.38,.12),(.33,.34),(.22,.46),(.02,.50)],[C,V,C,C,V,C],14).ring((0,0,-.46),.60,.045,D,16,5).ring((0,0,-.02),.43,.03,D,14,4).ring((0,0,.36),.32,.03,D,14,4)
    m.ball((-.15,-.36,.12),.075,"#0c0e10",(1,.5,1.25)).ball((.15,-.36,.12),.075,"#0c0e10",(1,.5,1.25)).ball((-.15,-.40,.12),.03,"#9ff0d8").ball((.15,-.40,.12),.03,"#9ff0d8").ball((0,-.43,-.14),.12,"#0c0e10",(1.1,.45,1.3)); [m.box((x,-.46+abs(x)*.12,-.33),(.1,.03,.025),D) for x in (-.36,-.12,.12,.36)]
    bo = m.obj("body",root,(0,0,.95)); h = M(); h.ring((0,0,.10),.12,.035,D,10,5,(90,0,0)); [h.ring((0,0,.24+i*.13),.07,.022,"#5a5d62",7,4,(90,0,90*(i%2))) for i in range(4)]; h.obj("head",bo,(0,0,.48)); M().cyl((0,0,-.34),.035,.03,.4,D,6,base=True).ball((0,0,-.40),.12,D).obj("jaw",bo,(0,0,-.14))
    for s,x in (("R",-1),("L",1)):
        w = M(); [w.ring((x*(.10+i*.13),0,-.02-i*.05),.07,.022,"#5a5d62",7,4,(90*(i%2),0,0) if i%2 else (90,0,0)) for i in range(6)]; w.cyl((x*.86,0,-.42),.02,.13,.24,"#6a6e74",6,base=True); w.obj("wing"+s,bo,(x*.40,0,.10))
    return root
def heron():
    root = empty("root"); m = M(); m.ball((0,0,0),.2,W,(.8,1.4,.8),1,.04,mat="body"); m.box((0,.3,.0),(.14,.26,.05),G,(-18,0,0),mat="wing"); bo = m.obj("body",root,(0,0,.72))
    h = M(); h.cyl((0,-.02,.18),.05,.04,.44,W,6,(14,0,0),mat="body"); h.ball((0,-.1,.42),.085,W,mat="body"); h.cyl((0,-.28,.41),.03,0,.3,"#e0a03a",4,(90,0,0)); h.box((0,.06,.46),(.03,.2,.03),"#2a2a30",(20,0,0)); eyes(h,.065,-.13,.44,.022); h.obj("head",bo,(0,-.2,.06))
    for s,x in(("R",-1),("L",1)): M().box((0,.06,-.02),(.04,.36,.18),W,mat="wing",topy=.8).obj("wing"+s,bo,(x*.15,0,.04)); M().box((0,0,-.3),(.025,.025,.6),"#d8a040").box((0,-.05,-.6),(.09,.13,.015),"#d8a040").obj("leg"+("0" if x<0 else "1"),root,(x*.07,0,.61))
    return root
def butterfly():
    root = empty("root"); bo = M().cyl((0,0,0),.022,.012,.26,"#201814",5,(90,0,0)).ball((0,-.14,.0),.035,"#201814").box((-.03,-.2,.05),(.008,.1,.008),"#201814",(-30,0,15)).box((.03,-.2,.05),(.008,.1,.008),"#201814",(-30,0,-15)).obj("body",root,(0,0,.9))
    for s,x in(("L",1),("R",-1)): M().poly([(0,.0),(x*.3,.2),(x*.34,.02),(x*.2,-.04)][::x],.012,W,rot=(90,0,0),mat="body").poly([(0,-.0),(x*.2,-.04),(x*.24,-.2),(x*.08,-.18)][::-x],.012,G,rot=(90,0,0),mat="body").ball((x*.24,-.07,.008),.045,W,(1,1,.3),mat="wing").ball((x*.16,.13,.008),.035,W,(1,1,.3),mat="wing").obj("wing"+s,bo,(x*.01,0,.01))
    return root
def newt():
    def b(m): m.ball((0,0,0),.15,W,(1,2.0,.65),1,.04,mat="body"); [m.cyl((0,-.18+i*.12,.07),.03,0,.07,W,4,base=True,mat="wing") for i in range(4)]
    def h(m): m.ball((0,-.08,.01),.13,W,(1,1.1,.7),mat="body"); [m.ball((x*.07,-.12,.08),.04,W,mat="wing") for x in(-1,1)]; [m.ball((x*.08,-.15,.09),.02,"#15110f") for x in(-1,1)]
    root = empty("root"); bo = M(); b(bo); bo = bo.obj("body",root,(0,0,.13)); hd = M(); h(hd); hd.obj("head",bo,(0,-.28,.02)); M().cyl((0,.22,0),.08,.01,.5,G,6,(-90,0,0),mat="body").obj("tail",bo,(0,.24,0))
    for i,(x,y) in enumerate(((-1,-.16),(1,-.16),(-1,.18),(1,.18))): M().box((x*.08,0,-.03),(.18,.05,.05),G,(0,x*18,x*-20),mat="body").obj(f"leg{i}",root,(x*.1,y,.11))
    return root

def rocks():
    root = empty("root"); m = M(); m.ball((0,.03,.06),.38,W,(1.25,1.02,.62),1,.09,mat="body"); m.ball((-.34,-.2,.02),.17,G,(1.1,1,.75),1,.13,mat="body"); m.ball((.36,.18,.02),.15,G,(1,1.1,.8),1,.13,mat="body"); m.ball((.24,-.3,.0),.11,W,(1.1,1,.8),1,.13,mat="body")
    m.obj("body",root,(0,0,.06)); return root

if __name__ == "__main__":
    import re
    all_ = dict(goose=goose, maud=maud, heron=heron, butterfly=butterfly, newt=newt, rocks=rocks)
    import glob, importlib.util
    for f_ in sorted(glob.glob(os.path.join(os.path.dirname(os.path.abspath(__file__)),"packs","[a-z]*[!c].py"))):
        if os.path.basename(f_).startswith("items_"): continue      # those write a table when they are read, with the names from before tools/words.py
        sp=importlib.util.spec_from_file_location("pack_"+os.path.basename(f_)[:-3],f_); m_=importlib.util.module_from_spec(sp); sp.loader.exec_module(m_)
        if hasattr(m_,"chars"): m_.chars(all_,globals())
    if len(sys.argv)>1: all_ = {k: all_[k] for k in sys.argv[1].split(",")}
    for n,f in all_.items():
        reset(); r = f(); export([r], f"{OUT}/char_{n}.glb"); bpy.ops.wm.save_as_mainfile(filepath=f"{ROOT}/assets_src/char_{n}.blend")
    print("CHARS", len(all_))
