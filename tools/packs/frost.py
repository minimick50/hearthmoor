"""Old Jack, the frames, the sheep and the buttons."""
import math
def props(P, g):
    # ---------------------------------------------------------------- the cardigan
    WOOL=["#c8443a","#e0b04a","#6a9a5a","#8a6ac0"]; WOOD_="#8a6238"
    def rib(m,x,z,w,h,c,sag=0.0):
        """A piece of knitting: rows of fat stitches, hanging down."""
        n=max(1,int(h/.10))
        for k in range(n):
            zz=z-.10*(k+.5); q=c[(k//3)%len(c)] if isinstance(c,list) else c; s=sag*(k/n)**2
            m.box((x,-.02-s,zz),(w,.07,.105),q,(0,0,0),tex="cloth")
            for i in range(int(w/.13)): xx=x-w/2+.065+.13*i+(.03 if k%2 else 0); [m.box((xx+d*.022,-.065-s,zz),(.028,.022,.10),g["shade"](q,1.10 if d>0 else .92),(0,d*24,0)) for d in(-1,1)]
    def frame(m,want=None,st="knit"):
        for x in(-.92,.92): m.cyl((x,0,0),.075,.065,2.05,WOOD_,8,base=True,tex="grain"); m.box((x,0,.05),(.20,.62,.10),"#5a3f28",tex="grain"); m.ball((x,0,2.10),.095,"#e0b04a",(1,1,.9),2)
        m.box((0,0,1.92),(1.95,.09,.10),WOOD_,tex="grain"); STR=[WOOL[3],"#f0e6d0",WOOL[0],"#f0e6d0",WOOL[1]]
        if st=="knit":
            rib(m,0,1.86,1.42,.92,STR); [m.cyl((d*.85,-.10,.90+.05*(d>0)),.034,.034,1.75,"#d8b070",7,(0,90+d*5,0),tex="grain") for d in(1,)]; m.ball((-.93,-.10,.86),.075,"#d8b070",(1,1,1),2); m.cyl((.10,-.12,.60),.030,.010,.95,"#d8b070",7,(0,58,0),tex="grain"); m.ball((.62,-.12,1.02),.070,"#d8b070",(1,1,1),2)
        elif st=="loose":
            rib(m,-.12,1.86,1.18,.70,STR,.10); R=[(-.55,.62),(-.25,.40),(.10,.52),(.42,.70),(.62,1.1)]
            for i,(x,z) in enumerate(R): m.loft(g["tube"]([(x,-.06,1.15),(x+.10*(-1)**i,-.20,(1.15+z)/2),(x-.08*(-1)**i,-.12,z),(x+.12,-.24,.04)],[.022]*4,5),STR[i%5])
            m.cyl((.20,-.40,.06),.034,.034,1.5,"#d8b070",7,(0,90,18),tex="grain")
        else:
            rib(m,0,1.86,1.42,.78,STR); m.cyl((-.50,-.10,1.00),.034,.030,.62,"#d8b070",7,(0,78,0),base=True,tex="grain"); m.cyl((.46,-.34,.06),.034,.034,.70,"#d8b070",7,(0,90,30),tex="grain"); [m.box((.10+.05*i,-.12,1.10-.02*i),(.02,.02,.12),"#f0dcb0",(0,40*i,0)) for i in range(3)]
        if want is not None:
            # What it wants next, up where everybody can see it.
            c=WOOL[want]; m.ball((0,-.02,2.26),.23,c,(1,.95,.95),3,tex="cloth"); [m.ring((0,-.02,2.26),.225,.016,g["shade"](c,1.18 if i%2 else .86),16,4,(i*37,i*29,0)) for i in range(6)]; m.cyl((0,-.02,1.97),.03,.03,.10,"#e0b04a",6,base=True)
    for i in range(4): P[f"jk_frame_{i}"]=lambda m,i=i: frame(m,i)
    P["jk_frame_loose"]=lambda m: frame(m,None,"loose"); P["jk_frame_snapped"]=lambda m: frame(m,None,"snapped")
    def sheep(m,c):
        """It grows its wool ready dyed. Nobody has asked how."""
        import random; R=random.Random(5); d="#3a3238"
        m.ball((0,.05,.78),.56,c,(1.05,1.25,.92),2,.03,tex="fur")
        for i in range(34): a=R.uniform(0,6.283); b=R.uniform(-.7,1.4); m.ball((math.cos(a)*math.cos(b)*.55,.05+math.sin(a)*math.cos(b)*.66,.78+math.sin(b)*.48),R.uniform(.13,.19),g["shade"](c,R.uniform(.88,1.12)),(1,1,.9),1,.08,tex="fur")
        for x in(-.26,.26):
            for y in(-.32,.40): m.cyl((x,y,0),.065,.075,.42,d,7,base=True)
        m.ball((0,-.70,.98),.20,d,(.88,1.15,.95),2,tex="fur"); m.ball((0,-.86,.92),.12,"#5a4c50",(1,.9,.8),2); [m.ball((s*.085,-.86,1.05),.034,"#f4f4f0",(1,.8,1),2) for s in(-1,1)]; [m.ball((s*.088,-.89,1.05),.016,"#1a1418",(1,.8,1),1) for s in(-1,1)]; [m.box((s*.24,-.66,1.04),(.20,.05,.10),d,(0,s*24,0),tex="fur") for s in(-1,1)]
        [m.ball((x,y,z),r,c,(1,1,.8),2,.06,tex="fur") for x,y,z,r in((0,-.62,1.18,.13),(.10,-.58,1.14,.09),(-.10,-.58,1.14,.09))]; [m.ball((x,y,z),r,"#eef6fa",(1,1,.35),2,.06,tex="snow") for x,y,z,r in((.05,.15,1.27,.26),(-.28,-.10,1.14,.15),(.24,.46,1.08,.16))]
    for i in range(4): P[f"jk_sheep_{i}"]=lambda m,i=i: sheep(m,WOOL[i])
    def button(m):
        """As big as a dinner plate. It fell in the snow."""
        m.ball((0,0,.04),.34,"#eef6fa",(1,1,.22),2,.05,tex="snow"); m.lathe([(.0,.0),(.24,.0),(.26,.04),(.23,.07),(.18,.045),(.0,.045)],["#8a4a2a"]*3+["#a85a34"]*3,16,pos=(0,0,.10),rot=(24,10,0)); [m.cyl((x,y-.02,.135+.03*(y>0)),.028,.028,.05,"#2a1a14",6,(24,10,0)) for x in(-.06,.06) for y in(-.05,.07)]
    P["jk_button"]=button
def chars(C, g):
    globals().update({k:v for k,v in g.items() if not k.startswith("__")})
    import build_beasts as b
    M=b.M; empty_=g["empty"]; ICE="#bfe4f4"
    WOOL=["#c8443a","#e0b04a","#6a9a5a","#8a6ac0"]; CREAM="#f0e6d0"; STR=[WOOL[3],CREAM,WOOL[0],CREAM,WOOL[1],CREAM,WOOL[2],CREAM]
    def jack(stage):
        """Old Jack: February, sitting down. How far the cardigan has got goes from nothing at 0 to buttoned up at 5."""
        s=dye("#a9c4dc","snow"); d=dye("#8aa8c6","snow"); wh=dye("#eef6fb","snow"); root=empty_("root")
        def part(name,par,at,f):
            m=M(len(name)*3); m.smooth=50; m.aod=.4; f(m); return m.obj(name,par,at)
        def rows(m,z0,z1,n,a,b,cx=0,cy=0):
            for k in range(a,b):
                t=(k+.5)/n; z=z0+(z1-z0)*t; r=1.0-.46*max(0,t-.55)**1.4*2.2-.10*max(0,.25-t)*2; m.ring((cx,cy,z),.70*r,.115,STR[k%8],18,5,(0,0,0),scale=(1.13,.96,1),tex="cloth")
        def hips(m): m.ball((0,0,-.06),.56,d,(1.18,1.05,.80),2,.03,tex="snow"); stage>=1 and rows(m,-.20,.10,3,0,3,0,.0)
        hi=part("hips",root,(0,0,.80),hips)
        def torso(m):
            m.ball((0,.04,.42),.66,s,(1.12,.96,1.0),2,.03,tex="snow"); [m.ball((x*.44,.03,.80),.33,s,(1,1,.9),2,.03,tex="snow") for x in(-1,1)]
            n=9; rows(m,.02,.98,n,0,[0,2,5,8,9,9][stage],0,.03)
            if stage>=4: m.ring((0,-.02,1.02),.40,.085,STR[1],16,5,(8,0,0),scale=(1.15,1,1),tex="cloth")
            if stage==5:
                for k in range(6): zz=.02+.165*k; y=-.80+.32*max(0,(zz-.45))**1.3; m.lathe([(.0,.0),(.075,.0),(.082,.018),(.0,.018)],["#8a4a2a"]*4,12,pos=(.0,y,zz),rot=(90,0,0)); [m.ball((x,y-.02,zz+z),.010,"#2a1a14",(1,1,1),1) for x in(-.022,.022) for z in(-.022,.022)]
                for x in(-1,1): m.box((x*.46,-.62,.16),(.30,.06,.26),CREAM,(0,0,x*34),tex="cloth"); m.box((x*.46,-.645,.30),(.32,.05,.05),WOOL[3],(0,0,x*34),tex="cloth")
        to=part("torso",hi,(0,0,.14),torso)
        def head(m):
            m.ball((0,0,.14),.33,s,(1.08,1,1.0),2,.02,tex="snow"); m.ball((0,-.36,.12),.115,"#e8a0a8",(1,1.25,1),1,tex="snow"); [m.ball((x*.145,-.285,.235),.052,"#f4fbff",(1,.7,1.1),2) for x in(-1,1)]; [m.ball((x*.140,-.322,.228),.026,"#2a4a6a",(1,.7,1.1),2) for x in(-1,1)]
            [m.box((x*.15,-.30,.335),(.17,.07,.045),wh,(0,x*18,0),tex="snow") for x in(-1,1)]; [m.ball((x*.36,.0,.14),.105,d,(.5,1,1.2),1,tex="snow") for x in(-1,1)]
            for k in range(9): a=(k-4)*.30; m.cyl((math.sin(a)*.26,-.26*math.cos(a)-.04,.0),.075,.006,.62-.05*abs(k-4),[wh,ICE][k%2],6,(172,0,0),base=True,tex="snow")
            [m.ball((x*.10,-.34,.035),.075,wh,(1.5,.8,.6),1,tex="snow") for x in(-1,1)]; m.ball((0,.03,.44),.20,wh,(1.4,1.35,.45),2,.05,tex="snow"); [m.cyl((math.sin(k*1.05)*.20,.05+math.cos(k*1.05)*.18,.44),.030,.003,.16,ICE,5,(math.cos(k*1.05)*-22,math.sin(k*1.05)*22,0),base=True) for k in range(6)]
        part("head",to,(0,-.10,1.04),head)
        for q,x in(("R",-1),("L",1)):
            def arm(m,x=x):
                m.ball((x*.04,0,-.20),.25,s,(1,1,1.35),2,.03,tex="snow")
                if stage>=3: [m.ring((x*.03,0,.02-.085*k),.255-.004*k,.062,STR[(k+3)%8],11,4,(0,0,0),tex="cloth") for k in range(5 if stage>3 else 3)]
            def fore(m,x=x):
                m.ball((0,0,-.20),.25,s,(1,1,1.3),2,.03,tex="snow"); m.ball((0,-.05,-.52),.23,d,(1.1,1.0,.85),2,.03,tex="snow"); [m.ball((x*-.02+.10*j,-.20,-.60),.075,d,(.9,1.5,.9),1,tex="snow") for j in(-1,0,1)]
                if stage>=4: [m.ring((0,0,.0-.085*k),.250-.006*k,.060,STR[(k+6)%8],11,4,(0,0,0),tex="cloth") for k in range(5)]; m.ring((0,0,-.40),.235,.066,CREAM,11,4,tex="cloth")
            a=part("arm"+q,to,(x*.62,0,.78),arm); f=part("fore"+q,a,(x*.05,0,-.46),fore); empty_("hand"+q,f,(0,0,-.5))
            l=part("leg"+q,hi,(x*.28,0,-.14),lambda m: m.ball((0,0,-.14),.29,s,(1,1,1.1),2,.03,tex="snow"))
            part("shin"+q,l,(0,0,-.34),lambda m: (m.ball((0,-.02,-.10),.25,s,(1,1,1),2,.03,tex="snow"),m.ball((0,-.14,-.24),.24,d,(1.0,1.5,.5),2,.03,tex="snow"),[m.ball((.085*j,-.47,-.24),.070,"#e8a0a8" if j==0 else d,(1,1,.8),1,tex="snow") for j in(-2,-1,0,1,2)]))
        return root
    for k in range(6): C[f"jack_{k}"]=lambda k=k: jack(k)
