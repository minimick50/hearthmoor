"""Models for the loose ends: the Beast's tracks and a wisp."""
def props(P, g):
    import math
    def beast_track(m):
        for k,(x,y,a) in enumerate(((-.3,-.2,0),(.35,.35,12))):
            for t in(-28,0,28):
                r=math.radians(t+a); m.box((x+math.sin(r)*.22,y+math.cos(r)*.22,.015),(.07,.42,.03),"#4a3826",(0,0,-(t+a)))
            m.box((x,y-.16,.015),(.06,.22,.03),"#4a3826",(0,0,-a)); m.ball((x,y,.01),.1,"#4a3826",(1,1,.25),1,.05)
        for i in range(7): b=i*.9; m.ball((math.cos(b)*.75,math.sin(b)*.7,.03),.09,"#6a5238",(1,1,.6),1,.15)
    def wisp(m):
        m.ball((0,0,.85),.13,"#d8ffe0",(1,1,1.15),2,mat="glow"); m.ball((0,0,.85),.22,"#8af0a0",(1,1,1.2),1,.05,mat="glow")
        for i in range(5): m.ball((math.sin(i*1.3)*.07,.05*i,.62-.11*i),.08-.013*i,"#8af0a0",(1,1,1.3),1,mat="glow")
    P["beast_track"]=beast_track; P["wisp"]=wisp
