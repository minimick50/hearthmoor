"""Braziers for Old Jack's Yard."""
import math
def props(P, g):
    IRON="#4a4c54"
    def bowl(m):
        for i in range(3): a=i*2.094+.5; m.cyl((math.cos(a)*.38,math.sin(a)*.38,0),.05,.05,1.0,IRON,6,(math.sin(a)*14,-math.cos(a)*14,0),base=True)
        m.cyl((0,0,.72),.3,.52,.34,IRON,12,base=True); m.ring((0,0,1.06),.52,.045,"#5c5e68",16,5); m.ring((0,0,.42),.3,.025,IRON,12,4)
        for i in range(5): a=i*1.257; m.cyl((math.cos(a)*.24,math.sin(a)*.24,.96),.05,.045,.5,"#5a3f28",6,(math.sin(a)*52,-math.cos(a)*52,0),base=True)
    def cold(m): bowl(m); [m.ball((math.cos(a)*.3,math.sin(a)*.3,1.06),.13,"#eef6fa",(1.2,1.2,.5),1,.1) for a in(.3,2.2,4.1)]
    def lit(m): bowl(m); [m.ball(p,s,c,(1,1,1.8),2,.1,mat="glow") for p,s,c in(((0,0,1.32),.27,"#ff7a20"),((.16,.05,1.42),.16,"#ffb030"),((-.15,-.05,1.5),.15,"#ffb030"),((0,0,1.74),.1,"#fff0b0"))]
    def broken(m): m.cyl((.1,0,.12),.3,.52,.34,IRON,12,(62,0,20),base=True); [m.cyl((x,y,.04),.05,.05,.95,IRON,6,(90,0,a)) for x,y,a in((-.5,.3,20),(.4,-.4,80),(-.2,-.55,-35))]; [m.ball((x,y,.05),.1,"#2a2624",(1,1,.6),1,.2) for x,y in((-.3,-.1),(.0,-.5),(.55,.2),(-.55,-.35))]
    P["jk_brazier_cold"]=cold; P["jk_brazier_lit"]=lit; P["jk_brazier_broken"]=broken
