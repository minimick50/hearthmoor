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
    def man(m,arm,robe=False,extra=None):
        plinth(m); c=MARBLE; z=.86
        if robe: m.cyl((0,0,z),.26,.13,.72,c,10,base=True)
        else: [m.cyl((x,0,z),.08,.09,.5,c,7,base=True) for x in(-.1,.1)]; m.cyl((0,0,z+.45),.16,.14,.2,c,9,base=True)
        m.cyl((0,0,z+.62),.15,.22,.4,c,10,base=True); m.ball((0,0,z+1.18),.15,c,(.95,1,1.15),2)
        for s,(ax,ay) in zip((-1,1),arm): m.cyl((s*.22,0,z+.98),.055,.045,.52,c,7,(ax,ay,0),base=True)
        if extra: extra(z)
    def s0(m): man(m,((180,20),(-30,40)),False,lambda z:(m.box((.52,-.22,z+1.5),(.05,.05,.95),STONE,(-20,38,0)),m.box((.44,-.18,z+1.2),(.26,.06,.05),STONE,(-20,38,0)),m.ball((0,-.28,z-.02),.2,STONE,(1.5,.8,.6),1,.2)))
    def s1(m): man(m,((-100,-14),(160,-20)),True,lambda z:(m.ball((-.18,-.52,z+1.02),.09,"#e8d8a0",(1,1,1),2),m.ball((0,.05,z+1.2),.17,MARBLE,(1.05,.95,1.15),2,.05)))
    def s2(m): man(m,((-90,-20),(-90,30)),False,lambda z:(m.ring((-.1,-.52,z+1.0),.4,.025,STONE,16,4,(90,90,0),.5),m.cyl((-.08,-.2,z+1.0),.012,.012,.6,STONE,4,(90,0,0),base=True)))
    def s3(m): man(m,((150,-10),(150,10)),True,lambda z:(m.ball((.1,.24,z+.7),.12,"#c8a040",(1,1,1.1),1),m.ball((0,.1,z+1.32),.1,MARBLE,(1,1,.8),1)))
    def s4(m): man(m,((-60,-8),(-60,8)),False,lambda z:(m.box((0,-.02,z+.12),(.7,1.0,.14),STONE),m.box((.42,-.2,z+.72),(.05,.05,1.0),STONE,(40,20,0))))
    def s5(m):
        plinth(m); c="#c8ccc0"; m.ball((0,.05,1.2),.36,c,(1,1.2,.95),2); m.cyl((0,-.18,1.35),.16,.1,.42,c,9,(28,0,0),base=True); m.ball((0,-.42,1.78),.16,c,(.9,1.5,.85),2); [m.box((s*.44,.18,1.5),(.6,.04,.42),c,(0,s*-34,s*14)) for s in(-1,1)]; m.cyl((0,.45,1.05),.12,.02,.8,c,7,(-110,0,30),base=True); m.box((0,-.52,1.24),(.34,.05,.24),"#e8e0c8",(-30,0,0)); [m.ring((s*.07,-.6,1.8),.05,.012,"#c8a040",9,4,(80,0,0)) for s in(-1,1)]
    for i,f in enumerate((s0,s1,s2,s3,s4,s5)): P["la_statue_%d"%i]=f

def items(F, g):
    def wreath(m,c,d):
        for i in range(16):
            a=i*2*math.pi/16+.2; r=.34
            if 14<=i<=15: continue
            m.ball((math.cos(a)*r,math.sin(a)*r,.02*(i%2)),.1,c,(1.5,.6,.35),1) if i%2 else m.ball((math.cos(a)*(r+.06),math.sin(a)*(r+.06),.03),.1,c,(.7,1.4,.35),1)
        for i in range(5): a=i*1.25+.5; m.ball((math.cos(a)*.34,math.sin(a)*.34,.08),.045,d,(1,1,1),1)
    F["la_wreath"]=(wreath,(40,0,20))
