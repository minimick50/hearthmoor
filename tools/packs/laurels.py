"""Models for the Laurels: two trees, a rock, garden things, and statues of people who deserve them."""
import math
WOOD="#8a5f38"; DWOOD="#5a3c22"; STONE="#b8b2a4"; MARBLE="#d8d4c8"; IRON="#4a4c54"
def props(P, g):
    def add(f): P["la_"+f.__name__]=f; return f
    from nature import leafy
    @add
    def kingswood(m): leafy(m,"#4a8440","#96502e",2.7,[(.04,0,4.5,.74,1.08),(.62,.14,3.9,.62,.94),(-.6,-.2,3.95,.64,1.02),(.02,.62,3.7,.56,.88),(.12,-.64,3.72,.58,1.1),(.8,-.3,3.1,.5,.96),(-.82,.26,3.15,.52,1.04)],.38,.17,.05)
    @add
    def laurel(m):
        leafy(m,"#7aa04e","#6a5a42",1.35,[(0,0,2.5,.86,1.06),(.82,.16,2.0,.66,.94),(-.78,-.12,2.04,.68,1.02),(.06,.8,1.94,.6,.88),(-.02,-.82,1.92,.62,1.1)],.32,.18,.08)
        for i in range(16): a=i*2.4; r=.75+.12*(i%4); m.ball((math.cos(a)*r,math.sin(a)*r,1.75+.07*i),.06,"#e8c860",(1,1,1),1)
    def gloam(m):
        for x,y,s,c in((-.2,.1,.52,"#4a4456"),(.3,-.05,.42,"#544e62"),(.02,-.32,.34,"#3e3a4a"),(.12,.32,.46,"#4a4456")): m.ball((x,y,.22),s,c,(1,1,1),2,.18)
        for i in range(7): a=i*1.9; m.box((math.cos(a)*.42,math.sin(a)*.38-.05,.34+.07*(i%3)),(.09,.09,.22),("#8a7ac8","#e8a060")[i%2],(i*31%50-25,i*47%50-25,i*40))
    P["rock_gloam"]=gloam
    @add
    def deckchair(m):
        for x in(-.34,.34): m.box((x,.1,.52),(.05,1.5,.05),WOOD,(38,0,0)); m.box((x,-.1,.36),(.05,1.05,.05),WOOD,(-34,0,0))
        for i in range(6): m.box((-.27+.108*i,.12,.5),(.108,1.28,.02),"#c8483a" if i%2 else "#f0e8d4",(38,0,0))
        m.box((0,.62,.98),(.74,.05,.05),WOOD); m.box((0,-.42,.1),(.74,.05,.05),WOOD)
    @add
    def parasol(m):
        m.cyl((0,0,0),.24,.2,.08,IRON,10,base=True); m.cyl((0,0,.06),.03,.03,2.1,WOOD,6,base=True)
        for i in range(10): a=i*36; r=math.radians(a); m.box((math.cos(r)*.5,math.sin(r)*.5,2.0),(1.0,.34,.03),"#e8b84a" if i%2 else "#f4ecd8",(0,20,a))
        m.ball((0,0,2.22),.06,"#c8a040",(1,1,1),1)
    @add
    def teatable(m):
        m.cyl((0,0,.6),.46,.46,.05,WOOD,16,base=True); m.cyl((0,0,0),.05,.05,.6,DWOOD,7,base=True); [m.box((math.cos(a)*.2,math.sin(a)*.2,.05),(.4,.06,.05),DWOOD,(0,0,math.degrees(a))) for a in(0,2.09,4.19)]
        m.ball((0,.04,.74),.12,"#d8e0e8",(1.1,1.1,.95),2); m.cyl((.13,.04,.74),.025,.015,.14,"#d8e0e8",6,(0,58,0),base=True); m.ring((-.14,.04,.75),.05,.012,"#d8e0e8",10,4,(90,0,0))
        for x,y in((-.26,-.16),(.22,-.22)): m.cyl((x,y,.65),.09,.09,.01,"#f4f0e8",10,base=True); m.cyl((x,y,.66),.035,.05,.06,"#f4f0e8",8,base=True)
        m.cyl((.26,.2,.65),.12,.12,.09,"#d8a860",10,base=True)
    @add
    def armchair(m): m.box((0,0,.3),(.86,.8,.3),"#7a3a3a"); m.box((0,.36,.75),(.86,.2,.8),"#7a3a3a",(-8,0,0)); [m.box((x,-.02,.52),(.18,.8,.36),"#8a4646") for x in(-.42,.42)]; m.box((0,-.05,.49),(.6,.64,.12),"#9a5450"); [m.cyl((x,y,0),.04,.04,.16,DWOOD,5,base=True) for x in(-.36,.36) for y in(-.32,.32)]; m.box((0,.24,1.08),(.4,.05,.24),"#efe8d8",(-8,0,0))
    @add
    def roses(m):
        for i in range(7): a=i*.95; m.ball((math.cos(a)*.3,math.sin(a)*.26,.22),.2,"#4f7a38",(1,1,.9),1,.2)
        for i in range(11): a=i*2.3; m.ball((math.cos(a)*(.16+.02*i),math.sin(a)*(.14+.02*i),.42+.05*(i%3)),.065,("#d8405a","#f0b0b8","#f4e0c8")[i%3],(1,1,.8),1)
    @add
    def trellis(m):
        [m.box((x,0,1.0),(.06,.06,2.0),WOOD) for x in(-.45,-.15,.15,.45)]; [m.box((0,0,z),(1.0,.05,.06),WOOD) for z in(.3,.75,1.2,1.65,1.95)]
        for i in range(16): m.ball((-.42+.17*(i*3%6),-.05,.25+.11*i),.12,"#4f7a38",(1,.6,1),1,.2)
        for i in range(7): m.ball((-.36+.24*(i*2%4),-.12,.5+.21*i),.06,"#d8405a",(1,.8,1),1)
    @add
    def shed(m): m.box((0,0,.8),(1.0,.8,1.6),"#7a8a6a"); m.box((-.28,0,1.78),(.72,1.0,.06),"#5a4a3a",(0,-32,0)); m.box((.28,0,1.78),(.72,1.0,.06),"#5a4a3a",(0,32,0)); m.box((0,-.41,.65),(.5,.03,1.2),"#5a6a4a"); m.box((.0,-.43,1.1),(.3,.02,.26),"#cfe4ea"); m.cyl((.4,-.5,0),.1,.13,.2,"#b0603a",9,base=True); m.ball((.4,-.5,.28),.12,"#5a8a34",(1,1,.9),1,.2)
    @add
    def bigdoor(m):
        [m.box((x,0,1.5),(.28,.4,3.0),STONE) for x in(-1.0,1.0)]; m.box((0,0,3.1),(2.4,.44,.34),STONE); m.box((0,0,1.46),(1.74,.16,2.92),"#6a2f2a"); [m.box((0,-.09,z),(1.74,.04,.12),IRON) for z in(.5,1.5,2.5)]; m.ring((.5,-.14,1.4),.13,.03,"#c8a040",12,5,(90,0,0)); m.box((-.3,-.11,2.05),(.6,.03,.2),"#c8a040"); m.box((0,-.3,.03),(1.3,.5,.05),"#8a6a4a")
    def plinth(m): m.box((0,0,.1),(.96,.96,.2),STONE); m.box((0,0,.45),(.74,.74,.6),MARBLE); m.box((0,0,.8),(.88,.88,.12),STONE); m.box((0,-.38,.46),(.44,.03,.18),"#c8a040")
    P["la_plinth"]=plinth
    # The six on the plinths are made of the same parts as everybody else: see statues.py.
    import statues as S
    from blender_lib import oval, tube, Vector
    DK="#8f8a7c"; TOP=.86; K=.82
    def up(m,wear,pose,**k): m.jit=.02; plinth(m); m.tex="flat"; return S.figure(m,wear,pose,MARBLE,(k.pop("x",0),k.pop("y",0),k.pop("z",TOP)),k.pop("turn",0),K,dark=DK,**k)
    def s0(m):
        """Sir Roderick, killing something. The sculptor was not told what."""
        def arms(q,x):
            if x<0: q.box((-.256,-.60,.885),(.052,.96,.016),STONE,topy=1); q.box((-.256,-.10,.885),(.24,.045,.045),MARBLE); q.cyl((-.256,.10,.885),.022,.022,.18,DK,7,(90,0,0),base=True); q.ball((-.256,.115,.885),.035,MARBLE)
            else: q.loft([oval((.335,-.03,.98),.27,.23,12,2.6,(0,90,0)),oval((.365,-.03,.98),.24,.20,12,2.6,(0,90,0))],MARBLE); q.ball((.375,-.03,.98),.06,STONE,(.6,1,1),2)
        up(m,"face moust neck trousers tunic helm_open plate plate_arms plate_legs sabatons gauntlets cape",dict(armR=(-158,16,0),foreR=(-22,-10,0),handR=(42,0,0),armL=(-40,-14,0),foreL=(-58,10,0),legL=(-62,-8,0),shinL=(66,0,0),footL=(-6,0,0),legR=(6,6,0),chest=(8,0,-8),head=(16,0,4),cloak=(10,0,0)),y=.06,hold=arms)
        m.ball((.10,-.30,TOP+.06),.19,DK,(1.25,1.0,.70),2,.04); m.ball((.30,-.40,TOP+.05),.105,DK,(1,1.1,.85),2); [m.cyl((.30+x*.06,-.42,TOP+.12),.020,.002,.13,STONE,6,(0,x*30,0),base=True) for x in (-1,1)]; [m.ball((.30+x*.045,-.50,TOP+.075),.018,STONE,(1,.6,1),1) for x in (-1,1)]; m.loft(tube([(.31,-.50,TOP+.02),(.34,-.58,TOP+.005),(.38,-.63,TOP-.03)],[(.030,.008),(.034,.007),(.018,.005)],6),STONE)
    def s1(m):
        """Dame Philippa, about to say it."""
        def book(q,x):
            if x>0: q.box((.250,-.10,.875),(.20,.050,.26),STONE,(0,0,0)); q.box((.250,-.10,.875),(.18,.056,.24),"#efe9d8")
        at=up(m,"face hair_bun neck necklace bodice sleeves_wide hands skirt shoes scarf",dict(armR=(-62,14,0),foreR=(-92,0,0),armL=(-6,-14,0),foreL=(-70,38,0),chest=(-3,0,0),head=(-8,0,10),jaw=(16,0,0)),hold=book)
        h=at("handR",(-.250,-.020,.845)); g=at("handR",(-.250,-.020,.760)); m.loft(tube([tuple(h),tuple(g)],[.011,.008],6),MARBLE)
    def s2(m):
        """Old Nock, and a fly."""
        def bow(q,x):
            if x<0: return
            q.loft(tube([(.256+.60*k/6,-.035,.880+.24*(k/6)**2) for k in range(-6,7)],[.010+.010*(1-abs(k)/6) for k in range(-6,7)],6),STONE)
        at=up(m,"face hair_bald beard_long neck shirt vest sleeves hands trousers boots strawhat",dict(torso=(0,0,-34),chest=(0,0,-34),head=(0,0,62),armL=(0,-88,0),foreL=(0,-4,0),armR=(0,84,0),foreR=(-138,0,0),legL=(-6,-14,0),legR=(4,14,0)),turn=42,hold=bow)
        a=at("handL",(.856,-.035,1.12)); b=at("handL",(-.344,-.035,1.12)); r=at("handR",(-.240,-.050,.860)); t=at("handL",(.256,-.050,.62)); [m.loft(tube([tuple(p),tuple(r)],[.004,.004],4),STONE) for p in (a,b)]; m.loft(tube([tuple(r),tuple(t)],[.007,.007],5),STONE); d=(t-r).normalized(); m.loft(tube([tuple(t),tuple(t+d*.07)],[.022,.002],5),DK)
        f_=t+d*.02; m.ball((f_.x,f_.y,f_.z+.040),.022,DK,(.8,1.3,.8),1); [m.ball((f_.x+x*.030,f_.y+.01,f_.z+.056),.026,"#efe9d8",(1.2,.7,.18),1,rot=(0,-20*x,0)) for x in (-1,1)]
    def s3(m):
        """Fingers Mabel, from behind. It was the only way that she'd stand still."""
        def loot(q,x):
            if x<0: q.ball((-.250,-.010,.80),.085,"#c8a040",(1,.9,1.05),2,tex="cloth"); q.ring((-.250,-.010,.880),.034,.012,"#a8842c",9,4); q.ball((-.250,-.010,.905),.034,"#c8a040",(1,.8,.6),1,tex="cloth")
        up(m,"face hair_tail neck hood shirt sleeves jerkin hands trousers boots purses",dict(armR=(38,-30,0),foreR=(-34,-34,0),armL=(34,30,0),foreL=(-30,34,0),chest=(-4,0,0),head=(-4,0,-52),legL=(-10,-4,0),shinL=(10,0,0),legR=(10,4,0)),turn=180,hold=loot)
    def s4(m):
        """Bosun Crabtree, going the other way."""
        def oar(q,x):
            if x<0: q.cyl((-.256,-.55,.885),.018,.018,1.15,DK,7,(-90,0,0),base=True); q.box((-.256,-.74,.885),(.035,.42,.15),STONE)
        plinth(m); m.tex="flat"; h=[(-.70,.05,.36,.0),(-.50,.24,.26,.0),(-.10,.33,.22,.0),(.30,.30,.24,.0),(.52,.20,.28,.0)]
        m.loft([[Vector((-w,y,TOP+t)),Vector((-w*.72,y,TOP+.02)),Vector((w*.72,y,TOP+.02)),Vector((w,y,TOP+t)),Vector((w*.86,y,TOP+t)),Vector((w*.60,y,TOP+.07)),Vector((-w*.60,y,TOP+.07)),Vector((-w*.86,y,TOP+t))] for y,w,t,_ in h],STONE,tex="planks")
        S.figure(m,"face beard neck bicorne shirt sleeves vest hands trousers boots",dict(armL=(-92,-26,0),foreL=(-6,0,0),armR=(-22,16,0),foreR=(-52,-18,0),handR=(-20,0,0),legL=(-26,-8,0),shinL=(24,0,0),legR=(16,8,0),shinR=(8,0,0),chest=(6,0,8),head=(-4,0,14)),MARBLE,(0,.06,TOP+.07),180,K*.94,hold=oar,dark=DK)
    def s5(m):
        """Grizelda, reading. She has asked for quiet."""
        import menagerie as MG
        m.jit=.02; plinth(m); m.tex="flat"; S.animal(m,lambda: MG.drake(True),"#c8ccc0",(0,.14,TOP-.01),0,.42,pose=dict(head=(24,0,0)),dark="#83877c")
        m.box((0,-.56,TOP+.17),(.46,.022,.32),"#e8e0c8",(-24,0,0)); m.box((0,-.574,TOP+.172),(.012,.024,.32),STONE,(-24,0,0)); [m.box((x*.115,-.580,TOP+.10+.045*k),(.17,.006,.012),DK,(-24,0,0)) for x in (-1,1) for k in range(4)]
    for i,f in enumerate((s0,s1,s2,s3,s4,s5)): P["la_statue_%d"%i]=f

def items(F, g):
    def wreath(m,c,d):
        for i in range(16):
            a=i*2*math.pi/16+.2; r=.34
            if 14<=i<=15: continue
            m.ball((math.cos(a)*r,math.sin(a)*r,.02*(i%2)),.1,c,(1.5,.6,.35),1) if i%2 else m.ball((math.cos(a)*(r+.06),math.sin(a)*(r+.06),.03),.1,c,(.7,1.4,.35),1)
        for i in range(5): a=i*1.25+.5; m.ball((math.cos(a)*.34,math.sin(a)*.34,.08),.045,d,(1,1,1),1)
    F["la_wreath"]=(wreath,(40,0,20))
