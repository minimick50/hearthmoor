"""Builds a 3D model and an inventory icon for every entry in data/items.json."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from blender_lib import *
import numpy as np
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
WD=dye("#7a5632","grain"); ST=dye("#c3c8cc","metal")
METALLIC={"maul","hand_bell","sword","dagger","greatsword","battleaxe","axe","pickaxe","hammer","helm","platebody","platelegs","shield","bar","harpoon","spade","chisel","shears","knife","rake"}; WOODEN={"staff","shortbow","longbow","shortbow_u","longbow_u","fishing_rod","fly_rod","plank","logs"}
from blender_lib import _tex
F = {}
def it(*names, view=(62,0,25)):
    def d(f):
        for n in names: F[n] = (f, view)
        return f
    return d
LONG=(90,45,0)
IRON="#94938f"
def iron(c): return dye(mix(c,IRON,.68),"metal")      # the same rule as People.metal(): iron underneath, colour in the trim
def edge(c): return dye(mix(c,"#c4c6c8",.52),"metal") # a blade or a tool: brighter, and still told apart at a glance
def band(m,c,*zs): [m.cyl((0,0,z),.038,.038,.055,c,6) for z in zs]
def blade(m,c,l,w,g=.2,grip=WD):
    m.cyl((0,0,0),.03,.03,g,grip,5); e=edge(c); [m.box((x*w*.75,0,g/2+.012),(w*1.6,.06,.045),c,(0,x*-16,0)) for x in(-1,1)]; m.ball((0,0,-g/2-.01),.045,c); m.box((0,0,g/2+l/2),(w*1.08,.035,l),e,top=.80); m.box((0,0,g/2+l*.42),(w*.26,.045,l*.80),shade(e,.72)); m.cyl((0,0,g/2+l),w*.61,0,w*1.5,e,4,base=True,scale=(1,.35,1))
@it("dagger",view=LONG)
def f(m,c,d): blade(m,c,.3,.075,.15)
@it("sword",view=LONG)
def f(m,c,d): blade(m,c,.62,.085)
@it("greatsword",view=LONG)
def f(m,c,d): blade(m,c,.95,.13,.32)
def haft(m,l,z=-.15): m.cyl((0,0,z),.028,.028,l,WD,5,base=True)
@it("battleaxe",view=LONG)
def f(m,c,d): haft(m,.95); band(m,c,.36,.80); [(m.poly([(s*.03,.5),(s*.26,.38),(s*.34,.58),(s*.26,.78),(s*.03,.66)][::s],.04,edge(c)),m.poly([(s*.04,.53),(s*.17,.49),(s*.19,.58),(s*.17,.67),(s*.04,.63)][::s],.055,c)) for s in(1,-1)]
@it("axe",view=LONG)
def f(m,c,d): haft(m,.75); band(m,c,.34,.60); m.poly([(-.05,.42),(.2,.31),(.25,.46),(.2,.62),(-.05,.54)],.05,edge(c)); m.poly([(-.06,.43),(.08,.40),(.08,.56),(-.06,.53)],.07,c)
@it("pickaxe",view=LONG)
def f(m,c,d): haft(m,.8); band(m,c,.40); m.poly([(-.40,.40),(-.1,.53),(.1,.53),(.40,.40),(.13,.64),(-.13,.64)],.06,edge(c)); m.box((0,0,.585),(.13,.10,.14),c)
@it("hammer",view=LONG)
def f(m,c,d): haft(m,.5); band(m,c,.26); m.box((0,0,.38),(.3,.12,.13),edge(c)); m.box((0,0,.38),(.07,.13,.14),c)
@it("staff",view=LONG)
def f(m,c,d): m.cyl((0,0,-.6),.03,.035,1.35,c,6,base=True); m.ball((0,0,.85),.1,d); [m.box((x*.09,0,.8),(.03,.04,.18),c,(0,x*18,0)) for x in(-1,1)]
@it("harpoon",view=LONG)
def f(m,c,d): m.cyl((0,0,-.3),.025,.025,1.0,WD,5,base=True); m.cyl((0,0,.7),.05,0,.2,c,4,base=True); m.box((.05,0,.68),(.1,.03,.04),c,(0,40,0))
@it("rake",view=LONG)
def f(m,c,d): m.cyl((0,0,-.2),.025,.025,1.0,WD,5,base=True); m.box((0,0,.8),(.4,.04,.04),c); [m.box((-.18+i*.09,-.05,.8),(.025,.12,.025),c) for i in range(5)]
@it("spade",view=LONG)
def f(m,c,d): m.cyl((0,0,-.15),.028,.028,.7,WD,5,base=True); m.box((0,0,-.16),(.18,.05,.05),WD); m.poly([(-.12,.85),(-.12,.6),(.12,.6),(.12,.85),(0,.98)][::-1],.03,c)
@it("seed_dibber",view=LONG)
def f(m,c,d): m.box((0,0,.2),(.24,.06,.06),WD); m.cyl((0,0,0),.03,.03,.35,WD,5); m.cyl((0,0,-.35),0.001,.04,.2,c,5,base=True)
@it("knife",view=LONG)
def f(m,c,d): m.box((0,0,0),(.05,.04,.2),WD); m.poly([(-.04,.1),(.04,.1),(.04,.35),(-.04,.46)],.02,c)
@it("chisel",view=LONG)
def f(m,c,d): m.cyl((0,0,0),.04,.045,.2,"#8a3b2e",6); m.box((0,0,.24),(.05,.03,.3),c,top=1.4)
@it("needle",view=LONG)
def f(m,c,d): m.cyl((0,0,0),.02,.004,.8,c,5); m.ring((0,0,-.44),.04,.012,c,6,3,(90,0,0))
@it("candle",view=(62,0,25))
def f(m,c,d): m.cyl((0,0,0),.13,.12,.62,c,8,base=True); m.cyl((0,0,.62),.012,.01,.08,"#3a2a20",4,base=True); m.ball((0,0,.76),.06,"#ffb040",(1,1,1.8)); m.cyl((0,0,-.03),.24,.26,.05,"#8a7a4a",9,base=True)
@it("letter",view=(30,0,20))
def f(m,c,d): m.box((0,0,0),(.62,.44,.03),c); m.box((0,.06,.02),(.5,.02,.012),shade(c,.8)); m.box((0,-.02,.02),(.5,.02,.012),shade(c,.8)); m.cyl((.18,-.13,.02),.07,.07,.02,d,8,base=True)
@it("tally",view=LONG)
def f(m,c,d): m.box((0,0,.2),(.09,.05,1.0),c); [m.box((.03,0,z),(.06,.07,w),"#3a2618") for z,w in ((-.18,.09),(-.02,.09),(.14,.09),(.3,.05),(.4,.05),(.5,.03),(.58,.012),(.62,.012),(.66,.012))]
@it("maul",view=LONG)
def f(m,c,d): haft(m,1.0,-.3); band(m,c,.46); m.cyl((0,0,.72),.17,.2,.34,edge(c),9); m.ring((0,0,.86),.19,.028,c,9,4); m.ring((0,0,.58),.17,.024,c,9,4); m.ball((0,0,.93),.1,shade(edge(c),.8))
@it("hand_bell",view=(80,0,20))
def f(m,c,d): m.lathe([(.26,-.2),(.22,-.1),(.15,.12),(.09,.2),(.02,.22)],c,10); m.ball((0,0,-.2),.06,shade(c,.7)); m.cyl((0,0,.22),.03,.035,.26,WD,6,base=True)
@it("shears",view=LONG)
def f(m,c,d): [m.box((x*.07,0,.18),(.05,.03,.45),c,(0,x*12,0)) for x in(-1,1)]; [m.ring((x*.08,0,-.13),.08,.025,"#8a3b2e",7,4,(90,0,0)) for x in(-1,1)]
def bow(m,c,h,string):
    n=8; pts=[]
    for i in range(n+1): t=-1+2*i/n; pts.append((.22*(1-t*t)*(h/.6),t*h))
    for a,b in zip(pts,pts[1:]):
        dx,dz=b[0]-a[0],b[1]-a[1]; m.box(((a[0]+b[0])/2,0,(a[1]+b[1])/2),(.05,.045,math.hypot(dx,dz)*1.08),c,(0,math.degrees(math.atan2(dx,dz)),0))
    m.box((pts[n//2][0],0,0),(.06,.06,.16),"#3a2a20")
    if string: m.box((0,0,0),(.012,.012,h*2),"#efe8d0")
@it("shortbow",view=LONG)
def f(m,c,d): bow(m,c,.5,True)
@it("longbow",view=LONG)
def f(m,c,d): bow(m,c,.75,True)
@it("shortbow_u",view=LONG)
def f(m,c,d): bow(m,c,.5,False)
@it("longbow_u",view=LONG)
def f(m,c,d): bow(m,c,.75,False)
def arrow1(m,c,x,tip,fl,z=0):
    m.cyl((x,0,z),.016,.016,.75,"#b58a55",4)
    if tip: m.cyl((x,0,z+.36),.05,0,.15,c,4,base=True,scale=(1,.4,1))
    if fl: m.box((x,0,z-.31),(.1,.015,.15),"#f0eee6"); m.box((x,0,z-.31),(.015,.1,.15),"#d03a3a")
@it("arrow",view=LONG)
def f(m,c,d): [arrow1(m,c,x,1,1,z) for x,z in((-.14,0),(0,.06),(.14,0))]
@it("shaft",view=LONG)
def f(m,c,d): [arrow1(m,c,x,0,0,z) for x,z in((-.12,0),(0,.06),(.12,0))]
@it("headless",view=LONG)
def f(m,c,d): [arrow1(m,c,x,0,1,z) for x,z in((-.14,0),(0,.06),(.14,0))]
@it("arrowtips")
def f(m,c,d): [m.cyl((x,y,.04),.08,0,.24,c,4,(90,0,a),scale=(1,.5,1)) for x,y,a in((-.15,.1,20),(.15,.12,-30),(0,-.12,60),(.2,-.1,140))]
@it("helm",view=(68,0,22))
def f(m,c,d):
    k=iron(c); m.lathe([(.26,-.02),(.255,.08),(.205,.19),(.12,.27),(.02,.30)],k,14); m.lathe([(.25,-.01),(.40,-.10),(.47,-.17),(.455,-.185),(.24,-.04)],k,14); m.ring((0,0,-.175),.47,.026,c,16,4); m.lathe([(.272,-.02),(.268,.045)],c,14)
    [m.ball((math.cos(a)*.27,math.sin(a)*.27,.012),.024,k) for a in [i*math.pi/4 for i in range(8)]]; m.lathe([(.035,.28),(.065,.34),(.045,.41),(.006,.50)],c,7)
@it("platebody",view=(80,0,18))
def f(m,c,d):
    k=iron(c); m.lathe([(.235,-.16),(.27,-.02),(.30,.14),(.27,.27),(.14,.34)],k,14,scale=(1,.68,1)); m.lathe([(.245,-.14),(.29,-.26),(.33,-.40),(.31,-.40),(.23,-.14)],c,16,scale=(1,.72,1)); m.lathe([(.15,.31),(.125,.40),(.145,.45),(.11,.42)],c,12,scale=(1,.8,1))
    m.lathe([(.25,-.17),(.262,-.12)],"#5a3b22",14,scale=(1,.72,1)); m.box((0,-.185,-.145),(.07,.03,.07),"#d8b84a")
    m.box((0,-.205,.11),(.25,.04,.25),c); m.box((0,-.22,.11),(.19,.04,.19),"#17100e"); m.box((0,-.226,.055),(.17,.04,.08),"#ff7a20"); [m.ball((x,-.24,.085),.034,h,(1.2,.5,1)) for x,h in((-.04,"#ffb040"),(.045,"#ff9a30"))]; [m.box((x*.055,-.245,.11),(.018,.02,.20),c) for x in(-1,0,1)]
    for x in(-1,1): m.lathe([(.005,.10),(.09,.085),(.17,.03),(.19,-.05),(.16,-.045)],k,12,pos=(x*.33,0,.22),rot=(0,x*34,0)); m.ring((x*.305,0,.18),.185,.018,c,12,4,(0,x*34,0)); m.ball((x*.39,0,.315),.038,c)
@it("platelegs",view=(82,0,20))
def f(m,c,d):
    k=iron(c); m.box((0,0,.3),(.42,.26,.16),shade(k,.85)); m.box((0,0,.375),(.44,.28,.05),"#5a3b22"); m.box((0,-.145,.375),(.07,.02,.06),"#d8b84a")
    for x in(-1,1): m.box((x*.12,0,.03),(.18,.2,.42),k); m.box((x*.12,0,-.36),(.15,.17,.38),shade(k,.92)); m.ball((x*.12,-.075,-.17),.105,c,(.95,.7,.8)); m.box((x*.12,0,-.54),(.165,.185,.04),c)
@it("chaps",view=(82,0,20))
def f(m,c,d): m.box((0,0,.3),(.42,.26,.16),shade(c,.85)); [(m.box((x*.12,0,.03),(.18,.2,.42),c),m.box((x*.12,0,-.36),(.15,.17,.38),shade(c,.92)),m.box((x*.12,-.08,-.17),(.18,.1,.13),shade(c,1.15))) for x in(-1,1)]
@it("shield",view=(80,0,20))
def f(m,c,d):
    """Round, painted in quarters like a pie, with a boss that has a flame on it."""
    n=16; R=.42; k=iron(c); q=[shade(c,.96),"#e6dcc2"]
    for i in range(n):
        a,b=(math.tau*(i+.5+t)/n for t in(0,1)); g=[(0,-.075,0),(math.cos(a)*R,-.01,math.sin(a)*R),(math.cos(b)*R,-.01,math.sin(b)*R)]; h=q[(i*4//n)%2]
        m._add(g,[(0,1,2)],h,tex="grain"); m._add([(0,-.02,0),(math.cos(a)*R,.03,math.sin(a)*R),(math.cos(b)*R,.03,math.sin(b)*R)],[(2,1,0)],"#6a4a2e",tex="grain")
    m.ring((0,.008,0),R,.034,k,16,5,(90,0,0)); [m.ball((math.cos(a)*R,-.03,math.sin(a)*R),.022,shade(k,1.2)) for a in[j*math.pi/4 for j in range(8)]]
    m.lathe([(.15,0),(.135,.05),(.085,.10),(.02,.12)],k,12,pos=(0,-.05,0),rot=(90,0,0)); m.lathe([(.162,0),(.162,.022)],shade(k,.8),12,pos=(0,-.055,0),rot=(90,0,0))
    m.poly([(-.045,-.06),(.045,-.06),(.062,-.005),(.03,.035),(.012,.09),(-.02,.045),(-.058,.0)],.03,"#ff8a30",pos=(0,-.165,0)); m.poly([(-.02,-.05),(.022,-.05),(.028,-.012),(.004,.035),(-.026,-.008)],.03,"#ffd060",pos=(0,-.176,0)); m.box((0,.06,0),(.34,.03,.05),"#5a3b22")
@it("ore")
def f(m,c,d): m.ball((0,0,0),.3,d,(1.1,1,.8),1,.12); [m.ball((math.cos(a)*.2,math.sin(a)*.2-.06,.14),.11,c,(1,1,.8),1,.15) for a in(0,1.3,2.6,3.9,5.2)]; m.ball((0,-.1,.23),.1,c)
@it("essence")
def f(m,c,d): m.ball((0,0,0),.3,c,(1.1,.9,.8),1,.16)
@it("bar",view=(58,0,40))
def f(m,c,d): m.box((0,0,0),(.72,.32,.2),c,top=.78)
@it("logs",view=(60,0,40))
def f(m,c,d):
    for x,z in((-.14,0),(.14,0),(0,.24)): m.cyl((0,x,z),.13,.13,.8,c,7,(0,90,0)); m.cyl((.405,x,z),.1,.1,.02,"#d9b780",7,(0,90,0))
@it("string",view=(50,0,20))
def f(m,c,d): [m.ring((0,0,i*.05),.2-.015*i,.03,shade(c,1-.06*i),10,4) for i in range(4)]; m.box((.28,.0,.02),(.3,.03,.03),c,(0,0,25))
@it("flax",view=LONG)
def f(m,c,d): [(m.box((x*.1,0,-.05),(.025,.025,.6),"#8a9a4a",(0,x*10,0)),m.ball((x*.16,0,.28-.03*abs(x)),.07,c,(1,1,1.3))) for x in(-1.5,-.5,.5,1.5)]; m.box((0,0,-.1),(.2,.08,.05),"#b58a55")
@it("feather",view=LONG)
def f(m,c,d): m.poly([(0,-.3),(.09,-.1),(.1,.2),(0,.42),(-.1,.2),(-.09,-.1)],.02,c); m.box((0,0,-.05),(.02,.04,.9),"#c9c2ae")
@it("fish",view=(75,20,25))
def f(m,c,d): m.ball((0,0,0),.26,c,(1.5,.45,.75)); m.poly([(.34,0),(.6,.2),(.52,0),(.6,-.2)],.04,shade(c,.8)); m.poly([(-.1,.15),(.15,.15),(.12,.3)],.03,shade(c,.8)); m.ball((-.25,-.09,.04),.035,"#101010"); m.ball((0,0,-.08),.2,shade(c,1.35),(1.4,.55,.6))
@it("swordfish",view=(75,20,25))
def f(m,c,d): m.ball((0,0,0),.24,c,(1.6,.45,.7)); m.cyl((-.55,0,.02),.03,.005,.5,shade(c,.8),4,(0,-90,0)); m.poly([(.34,0),(.6,.24),(.52,0),(.6,-.24)],.04,shade(c,.8)); m.poly([(-.12,.13),(.1,.13),(.12,.36)],.03,shade(c,.7)); m.ball((-.27,-.08,.04),.03,"#101010")
@it("shrimp")
def f(m,c,d):
    for x,y in((-.1,.1),(.12,-.1)):
        for i in range(5): a=i*.6; m.ball((x+math.cos(a)*.17,y+math.sin(a)*.17,0),.085-.01*i,shade(c,1-.05*(i%2)))
@it("lobster",view=(40,0,30))
def f(m,c,d): m.ball((0,.05,0),.17,c,(.9,1.5,.6)); [m.box((0,.3+i*.1,0),(.22-.03*i,.09,.1),shade(c,.95-.06*(i%2))) for i in range(3)]; [(m.box((x*.22,-.2,0),(.06,.25,.05),c,(0,0,x*35)),m.ball((x*.28,-.38,0),.1,shade(c,1.15),(.8,1.4,.6))) for x in(-1,1)]
@it("drumstick",view=(60,0,40))
def f(m,c,d): m.ball((-.1,0,0),.22,c,(1.3,1,.9)); m.cyl((.27,0,0),.04,.04,.36,"#efe8d8",5,(0,90,0)); m.ball((.45,0,.03),.06,"#efe8d8"); m.ball((.45,0,-.04),.06,"#efe8d8")
@it("steak",view=(45,0,25))
def f(m,c,d): m.ball((0,0,0),.33,c,(1.2,.9,.35),1,.08); m.ball((.14,.04,.05),.1,"#efe0d0",(1,1,.8))
@it("bread")
def f(m,c,d): m.ball((0,0,0),.28,c,(1.5,.85,.75)); [m.box((x,0,.19),(.04,.26,.04),shade(c,1.25),(0,0,25)) for x in(-.18,0,.18)]
@it("cake")
def f(m,c,d): m.cyl((0,0,0),.33,.33,.22,c,10); m.cyl((0,0,.13),.34,.32,.07,"#f6efe4",10); m.ball((0,0,.2),.06,"#d03040")
@it("pot",view=(60,0,20))
def f(m,c,d): m.lathe([(.16,-.2),(.27,0),(.2,.2),(.24,.25),(.18,.25),(.17,.17)],"#a8623a",9); m.cyl((0,0,.19),.18,.16,.04,c,9)
@it("egg",view=(75,0,20))
def f(m,c,d): m.ball((0,0,0),.22,c,(1,1,1.3),2)
@it("bucket",view=(58,0,20))
def f(m,c,d): m.lathe([(.18,-.22),(.26,.2),(.22,.2),(.2,.08)],["#8a6038",WD,WD],9); m.cyl((0,0,.13),.22,.22,.02,c,9); m.ring((0,0,-.05),.235,.02,"#5a5c60",9,4); m.ring((0,0,.18),.25,.018,"#5a5c60",10,4,(90,0,0),.5)
@it("round")
def f(m,c,d): m.ball((0,0,0),.27,c,(1,1,.92),1,.05); m.cyl((0,0,.2),.06,.02,.16,"#5f8a3a",5,base=True); m.box((.07,0,.26),(.16,.07,.02),"#6fa040")
@it("hide",view=(35,0,15))
def f(m,c,d): m.poly([(-.38,-.3),(-.2,-.24),(.2,-.24),(.38,-.3),(.3,0),(.36,.32),(.12,.26),(0,.4),(-.12,.26),(-.36,.32),(-.3,0)],.05,c,rot=(-90,0,0))
@it("gloves",view=(60,0,20))
def f(m,c,d): [(m.box((x*.19,0,-.05),(.2,.17,.32),c,top=.85),m.box((x*.19,0,.16),(.17,.14,.16),shade(c,.85)),m.box((x*.19-x*.12,-.03,.06),(.06,.08,.14),shade(c,.85))) for x in(-1,1)]
@it("coif",view=(78,0,28))
def f(m,c,d): m.ball((0,0,.02),.27,c,(1,1.05,1)); m.box((0,-.23,-.1),(.26,.14,.3),"#1a1410"); m.box((0,.1,-.24),(.44,.3,.18),shade(c,.85))
@it("leatherbody",view=(82,0,20))
def f(m,c,d): m.box((0,0,-.14),(.4,.24,.32),c,top=1.15); m.box((0,0,.16),(.52,.28,.3),c,top=.85); m.box((0,-.13,-.24),(.44,.04,.08),"#3a2618"); [m.box((0,-.15,-.08+i*.12),(.14,.03,.03),"#e6dcc0",(0,20,0)) for i in range(3)]; [m.box((x*.3,0,.18),(.16,.2,.22),shade(c,.85),(0,-x*25,0)) for x in(-1,1)]
@it("robetop",view=(82,0,20))
def f(m,c,d): m.box((0,0,-.05),(.4,.24,.55),c,top=1.1); [m.box((x*.32,0,.05),(.17,.2,.46),shade(c,.88),(0,-x*28,0),top=.7) for x in(-1,1)]; m.box((0,-.13,0),(.07,.03,.55),"#d8b84a"); m.box((0,-.02,.24),(.2,.24,.06),"#d8b84a")
@it("robeskirt",view=(82,0,20))
def f(m,c,d): m.lathe([(.36,-.4),(.27,0),(.17,.35),(.12,.35)],[c,shade(c,1.1),c],9,scale=(1,.8,1)); m.lathe([(.37,-.42),(.36,-.34),(.3,-.34)],"#d8b84a",9,scale=(1,.8,1))
@it("wizhat",view=(64,0,22))
def f(m,c,d):
    if d=="#6b4a2b": d="#d8b84a"
    m.lathe([(.30,.0),(.50,-.03),(.50,-.055),(.28,-.03)],c,16); m.lathe([(.255,-.03),(.25,.12),(.225,.24),(.165,.29),(.09,.25)],c,12,rot=(6,6,0)); m.lathe([(.264,-.01),(.262,.055)],d,12)
    for a,h in((250,.15),(302,.10),(205,.09),(20,.16),(120,.07)): a=math.radians(a); x,y=math.cos(a)*.385,math.sin(a)*.385; m.cyl((x,y,-.03),.055,.046,.025,"#e8dcb8",7,base=True); m.cyl((x,y,-.02),.036,.032,h,"#f4ecd0",7,base=True); m.ball((x,y,h+.03),.030,"#ffb040",(1,1,1.8)); m.ball((x,y-.012,h+.022),.017,"#fff0a0",(1,1,1.6))
@it("brimhat",view=(66,0,22))
def f(m,c,d): m.lathe([(.26,.0),(.47,-.02),(.48,-.045),(.25,-.03)],c,16); m.lathe([(.25,-.03),(.235,.14),(.19,.23),(.03,.24)],c,14); m.lathe([(.262,-.01),(.258,.055)],"#8a3a30" if d=="#6b4a2b" else d,14)
@it("cookhat",view=(76,0,20))
def f(m,c,d): m.lathe([(.22,-.24),(.22,-.02),(.32,.06),(.33,.20),(.22,.30),(.02,.32)],c,12); m.lathe([(.228,-.24),(.228,-.16)],shade(c,.86),12)
@it("bicorne",view=(76,0,16))
def f(m,c,d): m.poly([(-.50,-.12),(.50,-.12),(.42,.02),(.20,.20),(0,.27),(-.20,.20),(-.42,.02)],.07,c,pos=(0,-.10,0)); m.poly([(-.44,-.12),(.44,-.12),(.34,.06),(0,.21),(-.34,.06)],.07,shade(c,.8),pos=(0,.10,0)); m.box((0,-.145,-.10),(.92,.02,.035),d); m.cyl((.18,-.15,.04),.055,.055,.02,"#b52a2a",9,(90,0,0)); m.ball((.18,-.165,.04),.024,d)
@it("slab",view=(80,0,20))
def f(m,c,d):
    m.poly([(-.30,-.46),(.30,-.46),(.32,.30),(.24,.44),(0,.50),(-.24,.44),(-.32,.30)],.10,c); m.poly([(-.24,-.39),(.24,-.39),(.26,.27),(.19,.37),(0,.42),(-.19,.37),(-.26,.27)],.03,shade(c,.80),pos=(0,-.06,0))
    for k,w in enumerate((.26,.36,.32,.38,.24,.34)): m.box((-.19+w/2,-.08,.26-k*.105),(w,.015,.035),d)
    [m.ball((x*.27,-.06,z),.026,d) for x in(-1,1) for z in(-.40,.24)]; m.box((0,.07,0),(.34,.03,.05),"#5a3b22")
@it("wool")
def f(m,c,d): m.ball((0,0,0),.24,c,(1,1,1),1,.08); m.ball((.2,.05,-.03),.17,shade(c,.93),sub=1,rough=.08); m.ball((-.18,.08,-.04),.18,shade(c,.96),sub=1,rough=.08); m.ball((0,-.18,-.05),.16,c,sub=1,rough=.08)
@it("tinderbox")
def f(m,c,d): m.box((0,0,0),(.5,.34,.2),c); m.box((0,.14,.2),(.5,.05,.3),shade(c,.85),(-15,0,0)); m.box((0,0,.1),(.42,.26,.02),"#2a2018"); m.box((-.08,0,.14),(.18,.08,.08),"#8d8986",(0,0,20)); m.ball((.13,0,.13),.07,"#4a4a50")
@it("net",view=(50,0,30))
def f(m,c,d): m.ring((0,.1,0),.28,.025,WD,10); [m.box((-.2+i*.1,.1,-.02),(.015,.5-.1*abs(i-2),.02),c) for i in range(5)]; [m.box((0,-.1+i*.1,-.02),(.5-.1*abs(i-2),.015,.02),c) for i in range(5)]; m.cyl((0,-.4,0),.03,.03,.45,WD,5,(90,0,0))
@it("fishing_rod","fly_rod",view=LONG)
def f(m,c,d): m.cyl((0,0,-.2),.03,.012,1.4,c,5,base=True); m.cyl((.05,0,-.02),.06,.06,.05,"#5a5c60",7,(90,0,0)); m.box((.13,0,.85),(.01,.01,.7),"#efe8d0",(0,-14,0)); m.ball((.23,0,.5),.045,"#d03030")
@it("lobster_pot")
def f(m,c,d): m.box((0,0,0),(.6,.42,.05),WD,rot=(0,0,0)); [m.ring((x,0,.02),.2,.025,c,10,4,(90,0,90),.5) for x in(-.27,-.09,.09,.27)]; [m.box((0,math.cos(a)*.2,.02+math.sin(a)*.2),(.58,.02,.02),c) for a in(.5,1.57,2.6)]
@it("seeds")
def f(m,c,d): [m.ball((math.cos(i*2.4)*.05*i**.8,math.sin(i*2.4)*.05*i**.8,.02*(i%3)),.075,shade(c,.85+.1*(i%4)),(1,.7,.6),1) for i in range(9)]
@it("herb",view=(55,0,20))
def f(m,c,d): [m.poly([(0,0),(.1,.14),(.07,.34),(0,.46),(-.07,.34),(-.1,.14)],.025,shade(c,.85+.09*i),rot=(-50,0,a),pos=(0,0,.02*i)) for i,a in enumerate((-60,-20,20,60,0))]; m.box((0,-.13,0),(.03,.3,.03),shade(c,.7))
@it("uncut")
def f(m,c,d): m.ball((0,0,0),.24,shade(c,.75),(1.1,.9,.8),1,.16)
@it("gem",view=(66,0,20))
def f(m,c,d): m.lathe([(.02,-.25),(.27,.05),(.17,.18)],[c,shade(c,1.25)],8)
@it("ring",view=(50,0,20))
def f(m,c,d): m.ring((0,0,0),.24,.045,c,14,5)
@it("amulet",view=(35,0,0))
def f(m,c,d): m.ring((0,.1,0),.26,.022,c,14,4,scale=(.85,1.1,1)); m.ball((0,-.24,.0),.12,d,(1,1.2,.6)); m.ring((0,-.24,0),.12,.03,c,8,4)
@it("rune",view=(40,0,15))
def f(m,c,d): m.ball((0,0,0),.33,c,(1.05,1,.42),1,.06); m.ball((0,-.02,.1),.17,d,(1,1,.4),1); m.box((0,-.02,.17),(.04,.24,.02),"#ffffff"); m.box((0,-.02,.17),(.2,.04,.02),"#ffffff",(0,0,30))
def bone1(m,c,s,z=0,r=0): 
    M_=(r,); a=math.radians(r); m.cyl((0,0,z),.05*s,.05*s,.6*s,c,6,(90,0,r))
    for k in(-1,1):
        x,y=math.sin(-a)*.3*s*k*-1*-1,math.cos(a)*.3*s*k
        m.ball((x+.05*s,y,z),.075*s,c); m.ball((x-.05*s,y,z),.075*s,c)
@it("bone",view=(45,0,40))
def f(m,c,d): bone1(m,c,1)
@it("bigbone",view=(45,0,20))
def f(m,c,d): bone1(m,c,1.1,0,30); bone1(m,shade(c,.92),1.1,.1,-40)
def potion(m,c,lv):
    prof=[(.17,-.24),(.2,-.1),(.18,.04),(.08,.12),(.08,.24)]; g="#cfe3ea"; m.lathe(prof,[c if lv>=1 else g, c if lv>=2 else g, c if lv>=3 else g, g],8); m.cyl((0,0,.28),.07,.07,.09,"#8a5f35",6)
for k in(0,1,2,3):
    F["vial" if k==0 else f"potion{k}"]=((lambda k:lambda m,c,d:potion(m,c,k))(k),(72,0,20))
@it("fang",view=LONG)
def f(m,c,d): [m.cyl((x,0,0),.08,0,.5,c,6,(0,a,0)) for x,a in((-.1,-12),(.12,14))]
@it("mushroom",view=(72,0,20))
def f(m,c,d): m.cyl((0,0,-.1),.08,.07,.3,"#e8e0d0",7); m.cyl((0,0,.02),.28,.05,.2,c,9,base=True)
@it("coins")
def f(m,c,d): [m.cyl((x,y,z),.13,.13,.045,shade(c,.9+.07*(i%3)),9) for i,(x,y,z) in enumerate(((-.14,.05,0),(.14,.08,0),(0,-.14,0),(-.12,.05,.05),(.14,.07,.05),(.01,-.13,.05),(.02,.0,.1),(-.1,.06,.1),(.02,0,.15)))]
@it("boots",view=(65,0,50))
def f(m,c,d): [(m.box((x*.15,.08,.08),(.16,.2,.36),c),m.box((x*.15,-.05,-.13),(.17,.42,.13),shade(c,.85),topy=.8),m.box((x*.15,.08,.24),(.19,.23,.07),shade(c,1.2))) for x in(-1,1)]
@it("cape",view=(80,0,20))
def f(m,c,d):
    """A cloak with a hood, hung up by the neck, in folds."""
    n=18; ring=lambda z,rx,ry,k: [(math.cos(math.tau*i/n)*rx*(1 if i%2 else 1-k),math.sin(math.tau*i/n)*ry*(1 if i%2 else 1-k),z+(.02*math.sin(i*2.1) if k>.08 else 0)) for i in range(n)]
    R=[[Vector(p) for p in ring(*q)] for q in((.30,.10,.09,0),(.24,.20,.14,.02),(.13,.26,.17,.05),(-.12,.29,.18,.09),(-.44,.36,.21,.13))]; m.loft(R,lambda k,i: c if (i//2)%2 else shade(c,.86),tex="cloth",caps=(False,True))
    H=[[Vector(p) for p in ring(*q)] for q in((.26,.13,.12,0),(.34,.17,.15,0),(.44,.155,.14,0),(.52,.09,.085,0),(.55,.02,.02,0))]; m.loft(H,shade(c,.94),tex="cloth"); m.ball((0,-.085,.385),.118,shade(c,.32),(1,.62,1.12),2)
    M=[[Vector(p) for p in ring(*q)] for q in((.285,.15,.13,0),(.20,.27,.185,.02),(.09,.31,.205,.08))]; m.loft(M,lambda k,i: shade(c,1.12) if i%2 else shade(c,1.0),tex="cloth",caps=(False,False)); m.ball((0,-.165,.245),.042,"#d8b84a" if d=="#6b4a2b" else d,(1,.6,1)); m.ball((0,-.192,.245),.020,"#ff8a30")
@it("book",view=(50,0,30))
def f(m,c,d): m.box((0,0,0),(.42,.54,.14),"#efe6cf"); m.box((0,0,.08),(.46,.58,.03),c); m.box((0,0,-.08),(.46,.58,.03),c); m.box((-.23,0,0),(.03,.58,.18),c); m.box((0,0,.1),(.2,.05,.02),"#d8b84a")
@it("key",view=LONG)
def f(m,c,d): m.ring((0,0,.28),.12,.035,c,8,4,(90,0,0)); m.box((0,0,-.05),(.05,.05,.46),c); m.box((.08,0,-.2),(.14,.04,.05),c); m.box((.07,0,-.09),(.1,.04,.05),c)
@it("crown",view=(65,0,15))
def f(m,c,d): m.lathe([(.26,-.1),(.3,.05),(.27,.05),(.24,-.08)],c,10); [m.cyl((math.cos(i*1.257)*.28,math.sin(i*1.257)*.28,.04),.07,0,.2,c,4,base=True) for i in range(5)]; m.ball((0,-.29,-.02),.05,"#7fe0d8")

@it("plank",view=(52,0,38))
def f(m,c,d):
    for i in range(3): m.box((0,-.14+i*.13,-.06+i*.07),(.9,.2,.055),shade(c,.88+.09*i)); m.box((.451,-.14+i*.13,-.06+i*.07),(.01,.2,.05),shade(c,1.2))
@it("nails")
def f(m,c,d): [(m.cyl((x,y,.03*i),.028,.004,.34,shade(c,.85+.06*i),4,(90,0,a)),m.cyl((x-math.sin(math.radians(-a))*.0+math.sin(math.radians(a))*-.17,y+math.cos(math.radians(a))*.17,.03*i),.06,.06,.03,c,6,(90,0,a))) for i,(x,y,a) in enumerate(((-.16,.05,20),(.12,.12,-35),(.02,-.12,70),(.2,-.08,5),(-.08,.16,-60)))]
@it("saw",view=(80,0,20))
def f(m,c,d): m.poly([(-.42,-.02),(.34,-.12),(.34,.16),(-.42,.09)],.025,c); [m.poly([(-.38+i*.1,-.015-.013*i),(-.33+i*.1,-.09-.013*i),(-.28+i*.1,-.03-.013*i)],.025,shade(c,.9)) for i in range(7)]; m.ring((.45,0,.02),.13,.045,"#8a5a30",8,4,(90,0,0))
@it("cloth",view=(50,0,32))
def f(m,c,d): m.cyl((0,0,0),.17,.17,.72,c,9,(0,90,0)); m.cyl((0,0,0),.05,.05,.86,"#8a5a30",6,(0,90,0)); m.box((0,-.22,-.15),(.7,.24,.025),shade(c,1.12)); [m.cyl((x,0,0),.173,.173,.05,shade(c,.7),9,(0,90,0)) for x in(-.24,.24)]
@it("snare",view=(60,0,30))
def f(m,c,d): m.box((-.2,.05,.1),(.04,.04,.55),"#8a5a30"); m.box((.0,.05,.36),(.44,.04,.04),"#8a5a30"); m.ring((.16,.05,.05),.17,.02,c,10,4,(90,0,0)); m.box((.16,.05,.28),(.02,.02,.14),c); m.box((-.2,.05,-.15),(.16,.16,.05),"#6a4526")
@it("boxtrap",view=(55,0,35))
def f(m,c,d): m.box((0,0,-.05),(.6,.42,.32),c); [m.box((x,0,-.05),(.05,.45,.35),shade(c,.7)) for x in(-.28,.0,.28)]; m.box((.0,-.215,.0),(.5,.02,.2),"#241a12"); m.box((0,-.2,.22),(.6,.05,.3),shade(c,1.15),(-28,0,0))
@it("bfnet",view=LONG)
def f(m,c,d): m.cyl((0,0,-.2),.025,.025,.85,WD,5,base=True); m.ring((0,0,.78),.17,.02,"#8d8986",10,4,(90,0,0)); m.cyl((0,.02,.78),.16,.03,.34,c,8,(-70,0,0),base=True)
@it("jar",view=(74,0,20))
def f(m,c,d):
    m.lathe([(.18,-.24),(.2,-.18),(.2,.12),(.13,.2)],[c,"#e2eef2",c],9); m.cyl((0,0,.24),.15,.15,.07,"#8a5f35",9)
    if d!=c: [m.poly([(0,0),(s*.12,.12),(s*.15,.02),(s*.09,-.1)][::s],.02,d,pos=(0,-.205,-.03)) for s in(1,-1)]; m.box((0,-.215,-.03),(.025,.025,.17),"#201814")
@it("rope",view=(45,0,20))
def f(m,c,d): [m.ring((0,0,-.1+i*.07),.25-.012*(i%2),.045,shade(c,.86+.07*i),11,4) for i in range(4)]; m.cyl((.3,-.12,-.08),.035,.03,.3,c,5,(90,0,30))
@it("newt",view=(35,0,25))
def f(m,c,d):
    for i in range(6): m.ball((math.sin(i*.8)*.05,.3-i*.13,0),.05+.035*min(i,3)-(.02 if i==5 else 0),shade(c,.9+.05*(i%2)),(1,1.2,.7))
    [m.box((s*.14,y,-.03),(.16,.045,.04),shade(c,.8),(0,0,s*a)) for s in(-1,1) for y,a in((.0,-25),(-.24,25))]; [m.ball((s*.05,-.41,.05),.022,"#15110f") for s in(-1,1)]
@it("critter",view=(70,0,60))
def f(m,c,d): m.ball((0,.05,0),.15,c,(1,1.9,.9)); m.ball((0,-.27,.1),.11,c); m.cyl((0,-.37,.08),.06,.02,.1,shade(c,.7),6,(90,0,0)); m.cyl((0,.42,.06),.05,.02,.3,shade(c,.75),5,(-70,0,0)); [m.ball((s*.07,-.23,.2),.035,shade(c,.8)) for s in(-1,1)]; [m.box((s*.08,y,-.15),(.05,.06,.12),shade(c,.7)) for s in(-1,1) for y in(-.1,.2)]; m.ball((.07,-.33,.13),.02,"#15110f"); m.ball((-.07,-.33,.13),.02,"#15110f")
@it("hopper",view=(70,0,50))
def f(m,c,d): m.ball((0,.04,0),.24,c,(1,1.15,1)); m.ball((0,-.2,.14),.15,c); [m.ball((s*.07,-.12,.33),.05,shade(c,1.15),(1,.6,2.2)) for s in(-1,1)]; [m.ball((s*.09,-.31,.17),.025,"#15110f") for s in(-1,1)]; m.ball((0,-.35,.11),.025,"#d88a80"); m.ball((0,.32,.02),.09,shade(c,1.3)); [m.ball((s*.15,.0,-.18),.09,shade(c,.85),(1,1.5,.6)) for s in(-1,1)]
@it("salvage",view=(52,0,32))
def f(m,c,d): m.box((0,0,0),(.62,.44,.36),c); [m.box((x,0,0),(.07,.47,.39),shade(c,.6)) for x in(-.27,.27)]; m.box((.02,-.02,.24),(.6,.42,.05),shade(c,1.2),(9,0,7)); m.ring((-.05,-.235,.0),.08,.02,"#5a5c60",7,3,(90,0,0)); m.ball((.2,-.1,.24),.07,"#4a7a4a"); m.cyl((-.2,.05,.25),.03,.03,.4,"#8a5a30",4,(60,0,30))
@it("coconut",view=(60,0,20))
def f(m,c,d): m.ball((0,0,0),.27,c,(1,1,.95),1,.05); [m.ball((x,-.2,y),.035,"#241810") for x,y in((-.06,.14),(.06,.14),(0,.05))]; [m.box((math.cos(a)*.24,math.sin(a)*.24,.05),(.03,.03,.24),shade(c,.75),(0,14*math.cos(a),0)) for a in(0,1.2,2.4,3.6,4.8)]

def render_setup(scene):
    scene.render.engine="CYCLES"; scene.cycles.device="CPU"; scene.cycles.samples=12; scene.cycles.max_bounces=1; scene.cycles.use_denoising=False
    scene.render.resolution_x=scene.render.resolution_y=RES; scene.render.film_transparent=True; scene.view_settings.view_transform="Standard"; scene.render.use_persistent_data=False
    w=bpy.data.worlds.new("w"); scene.world=w; w.color=(.55,.55,.55)
    if w.node_tree is None: w.use_nodes=True
    bg=next((n for n in w.node_tree.nodes if n.type=="BACKGROUND"),None)
    if bg: bg.inputs[0].default_value=(1,1,1,1); bg.inputs[1].default_value=.55
    s=bpy.data.lights.new("s","SUN"); s.energy=2.6; so=bpy.data.objects.new("s",s); so.rotation_euler=(math.radians(35),math.radians(-30),0); scene.collection.objects.link(so)
    c=bpy.data.cameras.new("c"); c.type="ORTHO"; co=bpy.data.objects.new("c",c); co.location=(0,0,10); scene.collection.objects.link(co); scene.camera=co; return co
RES=144; INK=(.115,.065,.155)
def outline(path):
    """Draws a line of ink round it, and makes it half the size, which leaves the edges smooth."""
    img=bpy.data.images.load(path,check_existing=False); a=np.array(img.pixels[:]).reshape(RES,RES,4); bpy.data.images.remove(img)
    al=a[...,3]; ink=np.zeros_like(al)
    for dy in range(-4,5):
        for dx in range(-4,5):
            if dx*dx+dy*dy>18: continue
            q=np.zeros_like(al); q[max(0,dy):RES+min(0,dy),max(0,dx):RES+min(0,dx)]=al[max(0,-dy):RES+min(0,-dy),max(0,-dx):RES+min(0,-dx)]; ink=np.maximum(ink,q)
    pre=a[...,:3]*al[...,None]+np.array(INK)*((1-al)*ink)[...,None]; A=al+(1-al)*ink; h=RES//2
    pre=pre.reshape(h,2,h,2,3).mean((1,3)); A=A.reshape(h,2,h,2).mean((1,3)); o=np.zeros((h,h,4)); o[...,:3]=pre/np.maximum(A,1e-4)[...,None]; o[...,3]=A
    n=bpy.data.images.new("o",h,h,alpha=True); n.pixels=o.ravel().tolist(); n.filepath_raw=path; n.file_format="PNG"; n.save(); bpy.data.images.remove(n)

if __name__=="__main__":
    import glob, importlib.util
    for f_ in sorted(glob.glob(os.path.join(os.path.dirname(os.path.abspath(__file__)),"packs","[a-z]*[!c].py"))):
        if "def items(" not in open(f_).read(): continue      # those that only write a table would do it four times at once
        sp=importlib.util.spec_from_file_location("pack_"+os.path.basename(f_)[:-3],f_); m_=importlib.util.module_from_spec(sp); sp.loader.exec_module(m_)
        if hasattr(m_,"items"): m_.items(F,globals())
    k,n=(int(x) for x in sys.argv[1].split("/")) if len(sys.argv)>1 else (0,1)
    import glob
    items={}
    for f in sorted(glob.glob(f"{ROOT}/data/items*.json")): items.update(json.load(open(f)))
    if len(sys.argv)>2 and sys.argv[2]=="new": items={i:d for i,d in items.items() if not os.path.exists(f"{ROOT}/assets/icons/{i}.png")}
    if len(sys.argv)>2 and "," in sys.argv[2]: items={i:items[i] for i in sys.argv[2].strip(",").split(",")}      # only these
    reset(); sc=bpy.context.scene; cam=render_setup(sc)
    if n>1: sc.render.threads_mode="FIXED"; sc.render.threads=1
    for i,(id,d) in enumerate(items.items()):
        if i%n!=k: continue
        fn,view=F.get("="+id) or F[d["model"]]; m=Mesh(5)
        if "="+id in F: m.share=True; m.jit=0      # it has a shape of its own; m.ground=False; m.ao=.5; m.aod=.15; m.grad=(1,1)
        for c in (d["col"],d["col2"]):
            if d["model"] in METALLIC: dye(c,"metal")
            elif d["model"] in WOODEN: dye(c,"grain")
        fn(m,d["col"],d["col2"]); o=m.obj(id); export([o],f"{ROOT}/assets/items/{'pet_basket' if id.startswith('pet_') else id}.glb")
        if (len(sys.argv)>2 and sys.argv[2]=="models") or id.startswith("pet_"): bpy.data.objects.remove(o); _tex.pop(d["col"],None); _tex.pop(d["col2"],None); continue
        R=Euler([math.radians(a) for a in ((-90+0,0,0))]).to_matrix()
        # orient so the camera (looking down -Z) sees the item from its `view` elevation
        el,roll,yaw=view; R=(Euler((math.radians(-el),0,0)).to_matrix() @ Euler((0,0,math.radians(yaw))).to_matrix())
        if view is LONG: R=Euler((0,0,math.radians(-40))).to_matrix() @ Euler((math.radians(-90),0,0)).to_matrix() @ Euler((0,0,math.radians(18))).to_matrix()
        o.rotation_mode="QUATERNION"; o.rotation_quaternion=R.to_quaternion()
        vs=[R@v.co for v in o.data.vertices]; lo=[min(v[a] for v in vs) for a in(0,1)]; hi=[max(v[a] for v in vs) for a in(0,1)]
        o.location=(-(lo[0]+hi[0])/2,-(lo[1]+hi[1])/2,0); cam.data.ortho_scale=max(hi[0]-lo[0],hi[1]-lo[1],.42)*1.10
        p=f"{ROOT}/assets/icons/{id}.png"; sc.render.filepath=p; bpy.ops.render.render(write_still=True); outline(p); bpy.data.objects.remove(o)
    print("ITEMS done",k)
