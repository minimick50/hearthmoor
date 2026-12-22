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
