"""Builds people and monsters as jointed parts. The game animates the joints by name.
Characters face -Y in Blender (+Z in Godot). Material names (skin, shirt, legs...) are recoloured in game."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from blender_lib import *
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); OUT = os.path.join(ROOT, "assets/models")
W="#ffffff"; G="#d8d8d8"
def M(): return Mesh(7)

def human(bones=False):
    root = empty("root"); B = "#e6e0cf"
    hips = M().box((0,0,0),(.34,.22,.18),W,mat="legs").obj("hips",root,(0,0,.84)) if not bones else M().box((0,0,0),(.3,.14,.12),B).obj("hips",root,(0,0,.84))
    t = M()
    if bones:
        t.box((0,.03,.26),(.07,.07,.5),B)
        for i in range(4): t.box((0,0,.2+i*.09),(.36-.03*abs(i-2),.2,.04),B)
        t.box((0,0,.52),(.46,.08,.05),B)
    else:
        t.box((0,0,.17),(.33,.21,.24),W,top=1.12,mat="shirt"); t.box((0,0,.42),(.4,.24,.28),W,top=.9,mat="shirt"); t.box((0,0,.06),(.36,.24,.07),"#5a3b22"); t.box((0,-.125,.06),(.08,.02,.08),"#d8b84a")
    torso = t.obj("torso",hips,(0,0,.07))
    h = M()
    if bones:
        h.ball((0,0,.17),.17,B,(.9,1,1),1); h.box((0,-.06,.04),(.18,.18,.08),B); [h.box((x,-.15,.17),(.07,.05,.07),"#1a1512") for x in(-.065,.065)]; h.box((0,-.165,.1),(.03,.03,.04),"#1a1512")
    else:
        h.cyl((0,0,-.02),.07,.07,.1,W,6,mat="skin"); h.box((0,0,.16),(.24,.25,.26),W,top=.92,mat="skin"); h.box((0,-.14,.14),(.045,.05,.07),W,mat="skin")
        for x in(-.055,.055): h.box((x,-.122,.19),(.045,.012,.035),"#f4f4f0"); h.box((x,-.129,.19),(.022,.01,.034),"#2a2018")
        h.box((0,-.125,.075),(.09,.01,.018),"#8a4a3a")
    head = h.obj("head",torso,(0,0,.6))
    if not bones:
        M().box((0,.02,.31),(.27,.28,.1),W,top=.8,mat="hair").box((0,.11,.2),(.27,.08,.24),G,mat="hair").obj("hair",head)
        M().box((0,.02,.31),(.27,.28,.1),W,top=.8,mat="hair").box((0,.13,.06),(.3,.1,.52),G,mat="hair").box((-.14,.02,.14),(.04,.18,.36),G,mat="hair").box((.14,.02,.14),(.04,.18,.36),G,mat="hair").obj("hair_long",head)
        M().box((0,-.1,.04),(.2,.12,.14),W,top=1.1,mat="hair").obj("beard",head)
        M().box((-.18,.02,.2),(.2,.03,.1),W,(0,20,20),mat="skin").box((.18,.02,.2),(.2,.03,.1),W,(0,-20,-20),mat="skin").box((-.05,-.13,.06),(.02,.02,.06),"#efe8c8").box((.05,-.13,.06),(.02,.02,.06),"#efe8c8").obj("ears",head)
    M().box((0,0,.17),(.29,.31,.34),W,top=.85,mat="head").box((0,-.155,.2),(.22,.03,.035),"#15120f").box((0,-.16,.08),(.03,.03,.18),G,mat="head").box((0,0,.38),(.05,.3,.1),G,mat="head").obj("helm",head)
    M().box((0,.03,.24),(.28,.28,.26),W,top=.8,mat="head").box((0,.1,.08),(.28,.1,.2),G,mat="head").obj("coif",head)
    M().cyl((0,0,.27),.27,.27,.03,W,8,mat="head").cyl((0,0,.28),.16,.05,.3,W,7,base=True,mat="head").cyl((0,.05,.55),.055,0,.2,G,6,(-30,0,0),base=True,mat="head").obj("wizhat",head)
    M().lathe([(.15,.26),(.16,.33),(.15,.33),(.14,.26)],"#d8b84a",8).box((0,-.15,.36),(.05,.03,.1),"#7fe0d8").box((.13,0,.35),(.03,.05,.08),"#d8b84a").box((-.13,0,.35),(.03,.05,.08),"#d8b84a").obj("crown",head)
    M().box((0,0,.18),(.37,.27,.26),W,top=1.12,mat="plate").box((0,0,.43),(.45,.31,.28),W,top=.88,mat="plate").box((0,-.15,.36),(.05,.04,.3),G,mat="plate").obj("plate",torso)
    M().poly([(-.2,.0),(.2,0),(.24,-1.0),(-.24,-1.0)],.03,W,mat="cape").obj("cape",torso,(0,.17,.52))
    for s,x in (("R",-1),("L",1)):
        a = M()
        if bones: a.cyl((0,0,-.14),.035,.035,.28,B,5)
        else: a.box((0,0,-.12),(.14,.16,.3),W,mat="shirt",top=1.1)
        arm = a.obj("arm"+s,torso,(x*.275,0,.5))
        M().ball((0,0,.02),.135,W,(1,1.05,.85),1,mat="plate").obj("pauldron"+s,arm)
        f = M()
        if bones: f.cyl((0,0,-.13),.028,.028,.26,B,5); f.box((0,0,-.28),(.07,.06,.09),B)
        else: f.box((0,0,-.11),(.11,.12,.25),W,mat="skin"); f.box((0,0,-.27),(.1,.11,.1),W,mat="skin")
        fore = f.obj("fore"+s,arm,(0,0,-.27))
        M().box((0,0,-.13),(.135,.145,.2),W,mat="hands").obj("glove"+s,fore)
        empty("hand"+s,fore,(0,-.02,-.27))
        l = M()
        if bones: l.cyl((0,0,-.19),.04,.04,.38,B,5)
        else: l.box((0,0,-.18),(.16,.19,.4),W,mat="legs",top=1.1)
        leg = l.obj("leg"+s,hips,(x*.095,0,-.05))
        k = M()
        if bones: k.cyl((0,0,-.18),.033,.033,.36,B,5); k.box((0,-.05,-.38),(.08,.2,.05),B)
        else: k.box((0,0,-.15),(.14,.16,.34),W,mat="legs"); k.box((0,-.04,-.37),(.15,.27,.12),W,mat="feet",topy=.8)
        shin = k.obj("shin"+s,leg,(0,0,-.37))
        M().box((0,-.02,0),(.18,.2,.14),W,mat="legs").obj("knee"+s,shin)
    M().lathe([(.36,-.76),(.27,-.35),(.2,.08),(.1,.08)],[W,W,G],8,mat="legs",scale=(1,.85,1)).obj("skirt",hips)
    return root

def quad(body, head, legh, legw, bl, bw, bh, headf, extra=None, legc=None, tail=None, spread=.32):
    root = empty("root"); b = M(); body(b); bo = b.obj("body",root,(0,0,legh+bh/2))
    h = M(); headf(h); h.obj("head",bo,head)
    for i,(x,y) in enumerate(((-1,-1),(1,-1),(-1,1),(1,1))):
        M().box((0,0,-legh/2),(legw,legw,legh),legc or "#ffffff",top=1.25).obj(f"leg{i}",root,(x*bw*spread,y*bl*.36,legh+.04))
    if tail: t = M(); tail(t); t.obj("tail",bo,(0,bl/2,bh*.25))
    return root
def eyes(h,x,y,z,s=.03,c="#15110f"): [h.box((sx*x,y,z),(s,s,s),c) for sx in(-1,1)]
def cow():
    def b(m): m.box((0,0,0),(.62,1.25,.6),"#8a5636",topy=.95); m.box((.02,-.2,.05),(.64,.4,.45),"#efe9dc"); m.box((0,.42,-.33),(.26,.3,.12),"#e6a79a")
    def h(m): m.box((0,-.2,.05),(.32,.45,.34),"#8a5636",(12,0,0)); m.box((0,-.42,-.04),(.28,.14,.22),"#e6b8a8"); [m.cyl((x*.2,-.05,.24),.05,0,.2,"#e8e0c8",5,(0,x*50,0)) for x in(-1,1)]; [m.box((x*.24,-.08,.1),(.18,.05,.1),"#7a4a2e") for x in(-1,1)]; eyes(m,.165,-.28,.12,.04)
    return quad(b,(0,-.62,.2),.52,.15,1.25,.62,.6,h,legc="#7a4a2e",tail=lambda m:(m.box((0,.05,-.2),(.05,.05,.5),"#7a4a2e"),m.box((0,.05,-.48),(.1,.08,.14),"#3a2a20")))
def sheep(shorn=False):
    c = "#e8d8c4" if shorn else "#efece2"
    def b(m):
        if shorn: m.box((0,0,0),(.36,.75,.38),c)
        else: m.ball((0,0,.02),.42,c,(.9,1.25,.85),1,.08)
    def h(m): m.box((0,-.12,0),(.2,.3,.22),"#3a3430",(15,0,0)); m.ball((0,.02,.12),.13,c,(1,1,.7),1); [m.box((x*.15,-.02,.04),(.14,.05,.06),"#3a3430") for x in(-1,1)]; eyes(m,.1,-.2,.05,.03,"#e8e0a0")
    return quad(b,(0,-.42,.18),.32,.09,.8,.5,.45,h,legc="#3a3430")
def rat():
    def b(m): m.ball((0,0,0),.2,"#7a6a5c",(.85,1.5,.85),1,.05)
    def h(m): m.cyl((0,-.12,0),.12,.03,.28,"#7a6a5c",6,(90,0,0)); [m.ball((x*.09,-.02,.11),.05,"#d8a090",(1,.4,1)) for x in(-1,1)]; eyes(m,.06,-.13,.05,.03,"#c03020")
    return quad(b,(0,-.24,.05),.1,.05,.5,.3,.2,h,legc="#d8a090",tail=lambda m:m.cyl((0,.22,-.05),.03,.01,.5,"#d8a090",5,(-85,0,0)))
def wolf():
    def b(m): m.box((0,-.2,.02),(.36,.5,.42),W,mat="body"); m.box((0,.25,0),(.3,.55,.34),G,mat="body")
    def h(m): m.box((0,-.08,.04),(.27,.27,.26),W,mat="body"); m.box((0,-.29,-.02),(.14,.24,.13),G,mat="body"); m.box((0,-.41,.02),(.06,.04,.05),"#15110f"); [m.cyl((x*.09,0,.16),.06,0,.16,W,4,base=True,mat="body") for x in(-1,1)]; eyes(m,.08,-.215,.09,.04,"#f0c030"); [m.box((x*.05,-.37,-.1),(.02,.02,.05),"#ffffff") for x in(-1,1)]
    r = empty("root"); q = quad(b,(0,-.46,.2),.42,.1,1.0,.34,.4,h,legc="#9a948c",tail=lambda m:m.cyl((0,.2,-.08),.09,.03,.5,W,5,(-70,0,0),mat="body")); bpy.data.objects.remove(r); return q
def drake():
    c="#a8342c"; d="#d8a050"
    def b(m): m.box((0,0,0),(.8,1.6,.7),c,top=.75); m.box((0,0,-.33),(.6,1.5,.12),d); [m.cyl((0,-.65+i*.33,.33),.11,0,.26,"#3a2020",4,base=True) for i in range(5)]
    def h(m): m.box((0,-.05,.05),(.3,.5,.34),c,(-35,0,0)); m.box((0,-.4,.28),(.4,.5,.32),c,topy=.85); m.box((0,-.72,.22),(.3,.34,.2),c); m.box((0,-.7,.09),(.26,.36,.08),d); [m.cyl((x*.13,-.2,.42),.06,0,.36,"#efe0b8",5,(-40,0,0),base=True) for x in(-1,1)]; eyes(m,.17,-.58,.38,.07,"#ffe040")
    root = quad(b,(0,-.8,.25),.55,.24,1.6,.9,.7,h,legc="#8a2822",tail=lambda m:(m.cyl((0,.5,-.1),.24,.1,1.0,c,6,(-85,0,0)),m.cyl((0,1.15,-.02),.1,.0,.5,"#3a2020",4,(-85,0,0))))
    bo = next(x for x in root.children if x.name.startswith("body"))
    for s,x in (("L",1),("R",-1)): M().poly([(0,0),(x*.5,.6),(x*1.5,.7),(x*1.2,.1),(x*.8,.2),(x*.5,-.15)][::x],.05,"#7a241f").obj("wing"+s,bo,(x*.3,-.1,.3))
    return root
def chicken():
    root = empty("root"); bo = M().ball((0,0,0),.19,"#f2ede0",(.85,1.15,.9),1,.05).box((0,.22,.12),(.1,.12,.2),"#d8cdb8",(-30,0,0)).obj("body",root,(0,0,.33))
    M().box((0,-.02,.1),(.12,.13,.2),"#f2ede0").cyl((0,-.12,.13),.04,0,.1,"#e8a030",4,(90,0,0)).box((0,0,.23),(.03,.12,.07),"#d03028").box((0,-.09,.05),(.03,.03,.06),"#d03028").box((0,-.03,.15),(.13,.03,.03),"#15110f").obj("head",bo,(0,-.16,.08))
    for s,x in(("R",-1),("L",1)):
        M().box((0,.02,-.02),(.04,.24,.16),"#ddd3bf").obj("wing"+s,bo,(x*.17,0,.04)); M().box((0,0,-.1),(.03,.03,.2),"#e8a030").box((0,-.04,-.2),(.09,.12,.02),"#e8a030").obj("leg"+("0" if x<0 else "1"),root,(x*.07,0,.21))
    return root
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
def spider(c="#3a2f2a", c2="#6a3a2a", name="spider"):
    root = empty("root"); bo = M().ball((0,.32,.08),.36,c,(1,1.15,.85),1,.05).ball((0,-.08,0),.22,c2,(1,1,.8),1).box((0,.4,.38),(.12,.3,.04),"#c03a2a").obj("body",root,(0,0,.4))
    h = M().ball((0,-.05,0),.14,c2); [h.box((x*.05+.0,-.17,.05+.05*k),(.04,.04,.04),"#e03020") for x in(-1,1) for k in(0,1)]; [h.cyl((x*.06,-.17,-.09),.03,0,.14,"#e8e0c8",4,(180,0,0),base=True) for x in(-1,1)]; h.obj("head",bo,(0,-.26,0))
    for i in range(8):
        s = -1 if i<4 else 1; k = i%4; a = math.radians(-50+k*33)
        m = M(); m.cyl((s*.22,0,.16),.035,.03,.5,c,4,(0,s*55,0)); m.cyl((s*.5,0,.06),.03,.012,.6,c2,4,(0,s*155,0)); o = m.obj(f"leg{i}",root,(s*.14,-.08+k*.06,.4)); o.rotation_euler = (0,0,s*a)
    return root
def crawler():
    root = empty("root"); m = M()
    for i in range(5): m.ball((0,-.3+i*.24,.02),.24-.025*abs(i-1),"#6a7a4a" if i%2 else "#85955a",(1.1,.8,.8),1,.05)
    bo = m.obj("body",root,(0,0,.28)); h = M().ball((0,-.08,0),.2,"#9a6a3a",(1,1,.8)); [h.cyl((x*.1,-.24,-.02),.04,0,.2,"#2a2018",4,(100,0,x*15),base=True) for x in(-1,1)]; [h.cyl((x*.07,-.12,.12),.02,.005,.35,"#2a2018",4,(35,x*20,0),base=True) for x in(-1,1)]; h.obj("head",bo,(0,-.48,.04))
    for i in range(8): s=-1 if i<4 else 1; k=i%4; M().cyl((s*.14,0,-.08),.03,.012,.34,"#4a3a22",4,(0,s*130,0)).obj(f"leg{i}",root,(s*.14,-.3+k*.22,.24))
    return root
def golem():
    root = empty("root"); s="#6d6a72"; d="#55525a"
    hips = M().ball((0,0,0),.3,d,(1.2,1,.7),1,.1).obj("hips",root,(0,0,.95)); torso = M().ball((0,0,.45),.52,s,(1.15,.85,1),1,.12).box((0,-.42,.5),(.2,.08,.2),"#ff8a2a",(0,45,0)).obj("torso",hips,(0,0,.1)); h=M().ball((0,0,.12),.24,s,(1,1,.9),1,.1); eyes(h,.09,-.2,.15,.07,"#ff8a2a"); h.obj("head",torso,(0,-.08,.9))
    for k,x in(("R",-1),("L",1)):
        arm=M().ball((0,0,-.15),.24,d,(1,1,1.3),1,.12).obj("arm"+k,torso,(x*.65,0,.7)); fore=M().ball((0,0,-.25),.27,s,(1,1,1.3),1,.12).obj("fore"+k,arm,(0,0,-.4)); empty("hand"+k,fore,(0,0,-.4))
        leg=M().ball((0,0,-.18),.2,d,(1,1,1.2),1,.1).obj("leg"+k,hips,(x*.24,0,-.1)); M().ball((0,-.03,-.22),.22,s,(1,1.2,1.1),1,.1).obj("shin"+k,leg,(0,0,-.38))
    return root
def shade_ghost():
    root = empty("root"); c="#39404f"; hips = M().lathe([(.05,-.85),(.32,-.55),(.24,.1)],[c,"#4a5366"],8).obj("hips",root,(0,0,1.0)); torso=M().box((0,0,.25),(.44,.26,.5),c,top=.85).obj("torso",hips,(0,0,.05))
    M().ball((0,.03,.15),.23,c,(1,1,1.15),1).box((0,-.14,.12),(.24,.14,.24),"#0c0e14").box((-.06,-.22,.15),(.05,.03,.04),"#7ff0e8").box((.06,-.22,.15),(.05,.03,.04),"#7ff0e8").obj("head",torso,(0,0,.52))
    for k,x in(("R",-1),("L",1)): arm=M().box((0,0,-.14),(.17,.18,.34),"#4a5366",top=.8).obj("arm"+k,torso,(x*.28,0,.45)); fore=M().box((0,0,-.14),(.22,.22,.32),c,top=.75).box((0,0,-.34),(.07,.05,.14),"#b8c8c8").obj("fore"+k,arm,(0,0,-.28)); empty("hand"+k,fore,(0,0,-.34))
    return root

def bird():
    root = empty("root"); m = M(); m.ball((0,0,0),.16,W,(.85,1.25,.9),1,.04,mat="body"); m.box((0,.24,.03),(.12,.22,.04),G,(-12,0,0),mat="wing"); m.ball((0,-.06,-.05),.11,"#efe6d0"); bo = m.obj("body",root,(0,0,.3))
    h = M(); h.ball((0,-.03,.05),.105,W,mat="body"); h.cyl((0,-.15,.05),.03,0,.1,"#e8a030",4,(90,0,0)); h.cyl((0,0,.13),.03,0,.1,G,4,(25,0,0),base=True,mat="wing"); eyes(h,.075,-.08,.08,.025); h.obj("head",bo,(0,-.16,.1))
    for s,x in(("R",-1),("L",1)): M().box((0,.03,-.01),(.035,.24,.15),W,mat="wing",topy=.8).obj("wing"+s,bo,(x*.14,0,.04)); M().box((0,0,-.08),(.02,.02,.16),"#e8a030").box((0,-.03,-.16),(.07,.09,.015),"#e8a030").obj("leg"+("0" if x<0 else "1"),root,(x*.055,0,.17))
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
def critter():
    def b(m): m.ball((0,0,0),.17,W,(.85,1.9,.85),1,.04,mat="body"); m.box((0,0,.13),(.09,.5,.06),W,mat="wing")
    def h(m): m.ball((0,-.05,.03),.115,W,mat="body"); m.cyl((0,-.18,.0),.06,.025,.13,G,6,(90,0,0),mat="body"); m.ball((0,-.25,.01),.022,"#15110f"); m.box((0,-.08,.12),(.06,.16,.05),W,mat="wing"); [m.ball((x*.08,.01,.12),.04,G,(1,.5,1),mat="body") for x in(-1,1)]; eyes(m,.07,-.13,.06,.028)
    return quad(b,(0,-.32,.07),.13,.06,.7,.32,.2,h,legc="#4a3a2e",tail=lambda m:m.cyl((0,.17,.02),.055,.02,.4,W,6,(-75,0,0),mat="body"))
def lynx():
    def b(m): m.box((0,-.1,0),(.3,.55,.32),W,mat="body"); m.box((0,.26,0),(.28,.36,.3),G,mat="body"); [m.box((x*.155,y,z),(.01,.07,.06),W,mat="wing") for x in(-1,1) for y,z in((-.2,.06),(0,.1),(.15,-.02),(.33,.05))]
    def h(m): m.box((0,-.06,.04),(.25,.24,.22),W,top=.9,mat="body"); m.box((0,-.19,-.02),(.14,.1,.1),G,mat="body"); m.box((0,-.245,.01),(.05,.02,.035),"#5a3a34"); [(m.cyl((x*.09,0,.14),.05,0,.15,W,4,base=True,mat="body"),m.box((x*.09,0,.3),(.012,.012,.08),"#15110f"),m.box((x*.13,-.05,-.08),(.05,.1,.1),W,mat="wing")) for x in(-1,1)]; eyes(m,.07,-.185,.08,.035,"#d8b030")
    return quad(b,(0,-.42,.16),.38,.1,.9,.3,.34,h,legc="#cfc8ba",tail=lambda m:m.cyl((0,.06,0),.05,.05,.16,"#4a443c",6,(-60,0,0)))
def hopper():
    root = empty("root"); bo = M().ball((0,.04,.0),.24,W,(1,1.15,1),1,.04,mat="body").ball((0,.32,.02),.09,"#efe8dc").ball((0,-.08,-.07),.15,G,mat="body").obj("body",root,(0,0,.28))
    h = M().ball((0,-.05,.06),.145,W,mat="body"); [h.ball((x*.065,.02,.26),.045,G,(1,.55,2.4),mat="body") for x in(-1,1)]; h.ball((0,-.19,.05),.025,"#d88a80"); eyes(h,.09,-.15,.1,.035); [h.box((x*.09,-.17,.03),(.12,.008,.008),"#efe8dc",(0,0,x*12)) for x in(-1,1)]; h.obj("head",bo,(0,-.2,.12))
    for i,(x,y,z) in enumerate(((-1,-.14,.6),(1,-.14,.6),(-1,.12,1.3),(1,.12,1.3))): M().ball((0,-.05*z,-.09),.055*z**.5,G,(1,1.7,1),1,mat="body").obj(f"leg{i}",root,(x*.13,y,.15))
    return root
def newt():
    def b(m): m.ball((0,0,0),.15,W,(1,2.0,.65),1,.04,mat="body"); [m.cyl((0,-.18+i*.12,.07),.03,0,.07,W,4,base=True,mat="wing") for i in range(4)]
    def h(m): m.ball((0,-.08,.01),.13,W,(1,1.1,.7),mat="body"); [m.ball((x*.07,-.12,.08),.04,W,mat="wing") for x in(-1,1)]; [m.ball((x*.08,-.15,.09),.02,"#15110f") for x in(-1,1)]
    root = empty("root"); bo = M(); b(bo); bo = bo.obj("body",root,(0,0,.13)); hd = M(); h(hd); hd.obj("head",bo,(0,-.28,.02)); M().cyl((0,.22,0),.08,.01,.5,G,6,(-90,0,0),mat="body").obj("tail",bo,(0,.24,0))
    for i,(x,y) in enumerate(((-1,-.16),(1,-.16),(-1,.18),(1,.18))): M().box((x*.08,0,-.03),(.18,.05,.05),G,(0,x*18,x*-20),mat="body").obj(f"leg{i}",root,(x*.1,y,.11))
    return root

def crab():
    root = empty("root"); m = M(); m.ball((0,.02,.03),.36,W,(1.32,1,.56),1,.05,mat="body")
    for x,y,s in ((-.22,.06,.09),(.17,.15,.1),(.05,-.12,.07),(-.05,.22,.08),(.3,-.03,.07)): m.ball((x,y,.17),s,G,(1,1,.65),1,.12,mat="body")
    m.ball((0,0,-.07),.3,"#ead9b6",(1.2,.95,.4)); bo = m.obj("body",root,(0,0,.3)); h = M()
    for x in(-1,1): h.cyl((x*.09,-.02,.1),.024,.018,.17,W,5,mat="body"); h.ball((x*.09,-.02,.2),.046,"#15110f"); h.box((x*.095,-.06,.215),(.016,.012,.016),"#ffffff")
    h.box((0,-.04,-.02),(.17,.05,.06),"#7a4a38"); h.obj("head",bo,(0,-.33,.02))
    for s,x in(("R",-1),("L",1)):
        k = 1.25 if x>0 else 1.0; c = M(); c.cyl((x*.1,-.05,0),.05,.06,.24,W,6,(90,0,x*55),mat="body"); c.ball((x*.2,-.2,.02),.12*k,W,(.85,1.2,.75),1,.04,mat="body")
        c.poly([(-.05*k,0),(.05*k,0),(.015,.2*k)],.07,G,pos=(x*.16,-.33,.0),rot=(-90,0,x*14),mat="body"); c.poly([(-.035*k,0),(.035*k,0),(-.01,.17*k)],.06,W,pos=(x*.27,-.31,.02),rot=(-90,0,x*-20),mat="body"); c.obj("wing"+s,bo,(x*.34,-.18,-.03))
    for i in range(8):
        s = -1 if i<4 else 1; k = i%4; l = M(); l.cyl((s*.13,0,.05),.04,.03,.3,W,5,(0,s*62,0),mat="body"); l.cyl((s*.32,0,-.05),.03,.006,.34,G,5,(0,s*158,0),mat="body"); o = l.obj(f"leg{i}",root,(s*.33,-.12+k*.13,.24)); o.rotation_euler = (0,0,s*math.radians(-28+k*20))
    return root
def rocks():
    root = empty("root"); m = M(); m.ball((0,.03,.06),.38,W,(1.25,1.02,.62),1,.09,mat="body"); m.ball((-.34,-.2,.02),.17,G,(1.1,1,.75),1,.13,mat="body"); m.ball((.36,.18,.02),.15,G,(1,1.1,.8),1,.13,mat="body"); m.ball((.24,-.3,.0),.11,W,(1.1,1,.8),1,.13,mat="body")
    m.obj("body",root,(0,0,.06)); return root

if __name__ == "__main__":
    import re
    all_ = dict(human=human, skeleton=lambda: human(True), cow=cow, sheep=sheep, sheep_shorn=lambda: sheep(True), rat=rat, wolf=wolf, drake=drake, chicken=chicken, goose=goose, maud=maud, spider=spider, crawler=crawler, golem=golem, shade=shade_ghost, bird=bird, heron=heron, butterfly=butterfly, critter=critter, lynx=lynx, hopper=hopper, newt=newt, crab=crab, rocks=rocks)
    import glob, importlib.util
    for f_ in sorted(glob.glob(os.path.join(os.path.dirname(os.path.abspath(__file__)),"packs","[a-z]*[!c].py"))):
        if os.path.basename(f_).startswith("items_"): continue      # those write a table when they are read, with the names from before tools/words.py
        sp=importlib.util.spec_from_file_location("pack_"+os.path.basename(f_)[:-3],f_); m_=importlib.util.module_from_spec(sp); sp.loader.exec_module(m_)
        if hasattr(m_,"chars"): m_.chars(all_,globals())
    if len(sys.argv)>1: all_ = {k: all_[k] for k in sys.argv[1].split(",")}
    for n,f in all_.items():
        reset(); r = f(); export([r], f"{OUT}/char_{n}.glb"); bpy.ops.wm.save_as_mainfile(filepath=f"{ROOT}/assets_src/char_{n}.blend")
    print("CHARS", len(all_))
