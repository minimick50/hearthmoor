"""The town hearth, cold and lit."""
def props(P, g):
    def hearth(m, lit):
        m.cyl((0,0,0),.72,.66,.16,"#8a857a",12,base=True); m.cyl((0,0,.14),.5,.6,.34,"#6e6a62",12,base=True)
        for i in range(12):
            import math; a=i*math.pi/6; m.box((math.cos(a)*.58,math.sin(a)*.58,.5),(.2,.3,.16),"#9a9488",(0,0,math.degrees(a)))
        for i in range(5): a=i*1.257; m.cyl((math.cos(a)*.26,math.sin(a)*.26,.44),.06,.05,.5,"#4a3826" if not lit else "#6a3a1e",6,(math.sin(a)*30,-math.cos(a)*30,0),base=True)
        if lit:
            for x,y,z,s,c in((0,0,.72,.2,"#ff7a20"),(.12,.06,.84,.13,"#ffb030"),(-.1,-.05,.9,.12,"#ffb030"),(0,0,1.06,.08,"#fff0b0")): m.ball((x,y,z),s,c,(1,1,1.7),2,.08,mat="glow")
        else:
            for i in range(6): a=i*1.1; m.ball((math.cos(a)*.2,math.sin(a)*.2,.46),.1,"#4a4844",(1,1,.5),1,.2)
    P["tl_hearth"]=lambda m: hearth(m,False); P["tl_hearth_lit"]=lambda m: hearth(m,True)
