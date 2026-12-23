"""The Viaduct: a ramp, and one arch in four states: a stump in the sea, wooden centring, finished stone, and cracked stone."""
import math
def props(P, g):
    ST="#b9b2a0"; LT="#cfc8b6"; DK="#8f8878"; WO="#8a6338"; DW="#5f4226"; SEA=-2.3
    def pier(m, x, top, w=.5):
        m.box((x,0,(SEA+top)/2),(w,1.9,top-SEA),DK); m.box((x,0,-1.32),(w+.16,2.06,.14),ST)
        for s in(-1,1): m.box((x,s*1.0,(SEA-1.0)/2),(w*.72,.34,-1.0-SEA),DK,(0,0,45))
    def curve(x): return -1.55+math.sqrt(max(0.0,1.22**2-x*x))
    def arch(m, bad=False):
        for x in(-1.5,1.5): pier(m,x,-1.25,.44)
        n=12; w=3.0/n
        for i in range(n):
            x=-1.5+w*(i+.5); z=curve(x) if abs(x)<1.22 else -1.4
            m.box((x,0,(z-.12)/2),(w+.004,1.86,-.12-z),ST if i%2 else "#b2ab99")
        for i in range(9):
            a=math.pi*(i+.5)/9; x=-math.cos(a)*1.28; z=-1.55+math.sin(a)*1.28
            for s in(-1,1): m.box((x,s*.95,z),(.45,.1,.26),(LT,"#c2bba8")[i%2] if i!=4 else "#e8dcb0",(0,math.degrees(a)-90,0))
        m.box((0,0,-.06),(3.0,2.0,.12),DK)
        for i in range(6):
            for j in range(3):
                if bad and i in(2,3) and j==1: continue
                m.box((-1.25+i*.5,-.6+j*.6,.0),(.46,.56,.05),(LT,ST,"#c4bda9")[(i+j*2)%3])
        for s in(-1,1):
            for i in range(3):
                if bad and s>0 and i==1: m.box((.1,.8,.1),(.5,.3,.22),ST,(12,20,30)); m.box((-.35,.86,.09),(.28,.24,.2),LT,(0,30,60)); continue
                m.box((-1.0+i,s*.94,.24),(.98,.13,.42),ST); m.box((-1.0+i,s*.94,.48),(1.0,.2,.07),LT)
        if bad:
            m.box((-.05,0,.03),(.09,1.3,.03),"#2a2620",(0,0,14)); m.box((.16,.3,.03),(.06,.7,.03),"#2a2620",(0,0,-24)); m.box((-.2,-.4,.03),(.05,.6,.03),"#2a2620",(0,0,38))
    def stub(m):
        pier(m,1.5,-1.0,.44)
        for i,(x,y,z) in enumerate(((1.35,.5,-.92),(1.6,-.4,-.94))): m.box((x,y,z),(.34,.42,.18),ST,(0,0,14*i))
        for y in(-.8,.8): m.cyl((-.2,y,SEA),.06,.05,1.9,DW,6,base=True)
        m.box((-.2,0,-.55),(.09,1.8,.09),WO)
    def frame(m):
        pier(m,1.5,-1.1,.44); pier(m,-1.5,-1.1,.44)
        for y in(-.85,0,.85):
            for i in range(7):
                a=math.pi*(i+.5)/7; m.box((-math.cos(a)*1.16,y,-1.55+math.sin(a)*1.16),(.56,.09,.1),WO,(0,math.degrees(a)-90,0))
            for x in(-.8,0,.8): m.box((x,y,(SEA+curve(x))/2-.05),(.09,.09,curve(x)-SEA),DW)
        for i in range(5): m.box((-1.2+i*.6,0,-.14),(.2,2.0,.05),WO,(0,0,(i%3-1)*3))
        for s in(-1,1):
            for x in(-1.3,0,1.3): m.box((x,s*.96,-.1),(.07,.07,1.5),DW)
            m.box((0,s*.96,.5),(2.9,.05,.06),WO)
        for x,y,z in((-1.2,.4,-.02),(-.9,.35,-.02),(-1.05,.38,.2)): m.box((x,y,z),(.28,.3,.2),LT,(0,0,x*30))
    def ramp(m):
        # Rises from the west end to the east, a metre over two.
        a=math.degrees(math.atan2(1.0,2.0)); L=math.hypot(2.0,1.0)
        for i in range(5):
            t=-1+.4*(i+.5); m.box((t,0,(t*.5-.02-1.7)/2),(.404,1.86,t*.5-.02+1.7),ST if i%2 else "#b2ab99")
        for i in range(4):
            t=-1+.5*(i+.5)
            for j in range(3): m.box((t,-.6+j*.6,t*.5+.0),(L/4-.03,.56,.05),(LT,ST,"#c4bda9")[(i+j)%3],(0,-a,0))
        for s in(-1,1): m.box((0,s*.94,.24),(L,.13,.42),ST,(0,-a,0)); m.box((0,s*.94,.48),(L,.2,.07),LT,(0,-a,0))
        for s in(-1,1): m.box((-1.0,s*.94,-.1),(.3,.3,1.3),DK); m.box((-1.0,s*.94,.58),(.38,.38,.1),LT)
    P["vd_done"]=arch
    P["vd_crack"]=lambda m: arch(m,True)
    P["vd_stub"]=stub
    P["vd_frame"]=frame
    P["vd_ramp"]=ramp
