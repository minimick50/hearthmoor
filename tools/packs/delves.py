"""Models for the Unders: candles, weighing stones, a lever and two ways in."""
def props(P, g):
    import math
    WAX="#efe2bc"; IRON="#3a3a42"; WOOD="#6a4a2c"; DARK="#0b0908"; ROCK="#6e675e"
    def candle(m, lit):
        m.cyl((0,0,0),.26,.2,.1,IRON,10,base=True); m.cyl((0,0,.1),.05,.05,.42,IRON,7,base=True); m.cyl((0,0,.5),.12,.24,.08,IRON,10,base=True)
        m.cyl((0,0,.58),.14,.12,.52,WAX,10,base=True)
        for i in range(5): a=i*1.3; m.ball((math.cos(a)*.13,math.sin(a)*.13,.95-.07*(i%3)),.04,WAX,(1,1,2.2),1)
        m.cyl((0,0,1.1),.015,.015,.07,"#2a2420",5,base=True)
        if lit: m.ball((0,0,1.26),.1,"#ffb030",(1,1,1.9),2,mat="glow"); m.ball((0,0,1.23),.055,"#fff4c0",(1,1,1.7),1,mat="glow")
    P["dl_candle_off"]=lambda m: candle(m,False)
    P["dl_candle_on"]=lambda m: candle(m,True)
    def stone(m, k):
        s=(.3,.42,.55,.7)[k]; m.box((0,0,s*.45),(s*1.1,s*.95,s*.9),"#b8a888",(0,0,k*7)); m.ring((0,0,s*.98),s*.2,.035,IRON,12,5,rot=(90,0,0))
        for i in range(k+1): m.ball(((i-k/2)*s*.24,-s*.5,s*.5),s*.075,"#3a3028",(1,.6,1),1)
    for k in range(4): P["dl_stone_%d"%k]=lambda m,k=k: stone(m,k)
    def lever(m):
        m.box((0,0,.12),(.8,.5,.24),WOOD); m.box((-.16,0,.32),(.08,.34,.3),IRON); m.box((.16,0,.32),(.08,.34,.3),IRON)
        m.cyl((0,0,.3),.045,.04,1.0,"#8a8e94",7,(0,-24,0),base=True); m.ball((-.42,0,1.24),.1,"#b8352a",(1,1,1),2)
    P["dl_lever"]=lever
    def mouth(m, stuff, col):
        for i in range(9):
            a=math.pi*i/8; r=1.0; m.ball((math.cos(a)*r,.12,math.sin(a)*1.25+.05),.42,col,(1,1.05,1),1,.12)
        for x,y,s in ((-.75,.75,.75),(0,.95,1.0),(.75,.75,.75),(0,.6,1.15)): m.ball((x,y,.55),s,col,(1,.8,1),2,.1)
        m.ball((0,.0,.62),.66,DARK,(1,.5,1.15),2)
        stuff(m)
    def honey(m):
        for x,z in ((-1.05,.5),(-.88,1.05),(.95,.85),(1.1,.3),(.55,1.42)): m.cyl((x,-.28,z),.13,.13,.1,"#e8a828",6,(90,0,0)); m.cyl((x,-.35,z),.07,.07,.06,"#7a4a10",6,(90,0,0))
        for x in (-.4,.1,.5): m.ball((x,-.35,.95-.2*abs(x)),.07,"#f0b830",(1,1,1.8),1)
    def props_(m):
        for x in (-.68,.68): m.box((x,-.32,.68),(.18,.18,1.36),WOOD,(0,x*5,0))
        m.box((0,-.34,1.42),(1.75,.2,.2),WOOD,(0,2,0)); m.box((0,-.42,.62),(1.5,.06,.16),"#8a6a42",(0,24,0)); m.box((0,-.44,.66),(1.5,.06,.16),"#8a6a42",(0,-22,0))
    P["dl_burrow"]=lambda m: mouth(m,honey,"#6a5236")
    P["dl_heading"]=lambda m: mouth(m,props_,ROCK)
    # ---------------------------------------------------------------- the ways in
    def sandmouth(m):
        """An office, in a tomb, in a dune. The sand has been swept off the step, daily, for two thousand years."""
        SS="#d8bf8c"; S2="#c4a872"; SAND="#dcb878"
        for x in (-1,1):
            for k in range(5): m.box((x*(1.0+.03*(k%2)),.35,.20+k*.38),(.46+.05*(k%2),1.75,.36),(SS,S2,"#cfb480")[k%3],(0,0,0))
            m.box((x*1.0,-.60,.10),(.62,.34,.20),S2); m.cyl((x*1.0,-.62,.20),.17,.14,1.45,"#c8683a",9,base=True); m.cyl((x*1.0,-.62,1.62),.13,.24,.20,"#4f9a8a",9,base=True); m.box((x*1.0,-.62,1.88),(.50,.44,.12),SS)
        m.box((0,.22,2.06),(2.72,2.05,.26),SS); m.box((0,-.78,2.26),(2.5,.24,.20),S2); m.box((0,.2,2.24),(2.3,1.5,.14),"#cfb480")
        m.cyl((0,-.92,2.30),.30,.30,.08,"#e8b84a",14,(90,0,0)); m.cyl((0,-.97,2.30),.19,.19,.05,"#f8dc80",12,(90,0,0)); [m.box((x*.62,-.91,2.27),(.62,.05,.12),"#4f9a8a",(0,x*-9,0)) for x in (-1,1)]
        for k,c in enumerate(("#a88a5c","#7a6344","#4a3c2c","#2a2119")): m.box((0,-.55+k*.33,.035-.006*k),(1.56,.33,.05),c)
        m.box((0,.86,.95),(1.6,.06,1.9),"#120d0b"); m.box((0,.35,1.90),(1.56,1.1,.05),"#1f1812")
        m.box((0,-.92,.06),(1.9,.42,.12),S2); m.box((0,-.70,.10),(1.7,.22,.16),SS)
        for x,y,z,s,k in ((-1.45,.55,.15,.75,(1,1.3,.85)),(1.5,.35,.10,.80,(1,1.3,.80)),(0,1.88,.30,1.25,(1.25,.78,1.25)),(-.95,1.72,1.30,.62,(1.3,1,.80)),(.95,1.72,1.15,.70,(1.2,1,.9)),(-1.55,-.35,-.05,.45,(1.2,1,.6)),(1.6,-.45,-.05,.42,(1.2,1,.6))): m.ball((x,y,z),s,SAND,k,2,.05)
        m.box((.62,-1.02,1.10),(.40,.03,.50),"#f0e6cc",(0,4,0)); [m.box((.62,-1.045,1.22-j*.09),(.28,.012,.025),"#5a4a3a",(0,4,0)) for j in range(4)]; m.box((.62,-1.00,.60),(.05,.05,1.10),"#66462a",(0,2,0)); m.lathe([(.10,0),(.17,.14),(.15,.30),(.08,.38),(.10,.42)],"#b8602f",9,pos=(-.72,-1.02,.12))
    P["dl_sandmouth"]=sandmouth
    def post(m):
        """Orla's slate, on a post, with a lamp to read it by and a rope for people who did not."""
        DW="#5a3d26"; m.box((0,.02,.80),(.11,.11,1.60),DW,(0,3,0)); m.box((.02,-.07,1.30),(.74,.05,.52),"#7a5632",(0,-4,0)); m.box((.02,-.10,1.30),(.62,.03,.40),"#2f3338",(0,-4,0)); m.box((.05,-.02,1.66),(.86,.24,.05),"#7a5632",(14,-4,0))
        m.box((-.36,-.02,1.52),(.30,.04,.04),DW); m.cyl((-.48,-.02,1.40),.045,.012,.045,"#3a3a42",6,base=True); m.cyl((-.48,-.02,1.27),.045,.050,.13,"#ffc860",6,base=True); m.ball((-.48,-.02,1.335),.034,"#fff0b0",(1,1,1.4)); m.cyl((-.48,-.02,1.24),.060,.058,.03,"#3a3a42",6,base=True)
        [m.box((-.48+math.cos(a)*.05,-.02+math.sin(a)*.05,1.335),(.012,.012,.14),"#3a3a42") for a in (0,1.57,3.14,4.71)]
        [m.ring((.20,-.12,.035+j*.045),.17-.01*j,.026,("#c8a870","#b59458")[j%2],12,4) for j in range(3)]; m.ball((-.20,-.05,.05),.12,"#8c8880",(1,1,.7),1,.2); m.ball((-.05,-.17,.03),.08,"#a09a90",(1,1,.7),1,.2)
    P["dl_post"]=post
    SEG={"0":"abcdef","1":"bc","2":"abged","3":"abgcd","4":"fgbc","5":"afgcd","6":"afgedc","7":"abc","8":"abcdefg","9":"abfgcd"}
    def number(t):
        def f(m):
            m.ao=0; w=.105; h=.115; n=len(t); C="#f4f0e4"
            for i,ch in enumerate(t):
                x=.02+(i-(n-1)/2)*.175; z=1.30-.07*(x-.02); at=dict(a=(0,h,1),b=(w/2,h/2,0),c=(w/2,-h/2,0),d=(0,-h,1),e=(-w/2,-h/2,0),f=(-w/2,h/2,0),g=(0,0,1))
                for j,s in enumerate(SEG[ch]): dx,dz,flat=at[s]; m.box((x+dx,-.121,z+dz),(w+.022,.010,.026) if flat else (.026,.010,h+.018),C,(0,(j*37+i*11)%9-4,0))
        return f
    for lv in range(15,101,5): P["dl_no_%d"%lv]=number(str(lv))
