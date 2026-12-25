"""Models for the trades: boards, plots, perches, shrines, clamps, the Rungs and the drill floor, and a few kinds of item."""
import math
WOOD="#7a5530"; DWOOD="#5a3c22"; IRON="#4a4c54"; LEAF="#5a8a34"; STONE="#8a857a"; PAPER="#ece2c4"; BARK="#6a4a2e"
def props(P, g):
    def add(f): P["tr_"+f.__name__]=f; return f
    @add
    def board(m):
        for x in(-.8,.8): m.box((x,0,1.0),(.14,.14,2.0),DWOOD)
        m.box((0,0,1.25),(1.7,.1,1.0),WOOD); m.box((0,-.02,1.85),(1.95,.34,.12),"#2f5a4a",(0,0,0)); m.box((0,-.04,.72),(1.75,.14,.08),DWOOD)
        for i,(x,z,a) in enumerate(((-.6,1.42,3),(-.22,1.36,-4),(.2,1.44,2),(.6,1.38,-3),(-.45,1.0,-2),(.02,.98,5),(.48,1.02,-5))): m.box((x,-.07,z),(.28,.02,.34),PAPER if i%3 else "#e8c890",(0,a,0)); m.ball((x,-.09,z+.13),.03,"#a83a2a",(1,.6,1),1)
    @add
    def plot(m):
        m.box((0,0,.05),(1.8,1.8,.1),"#5a3f28")
        for a,b in((0,.93),(0,-.93)): m.box((a,b,.1),(1.96,.12,.2),WOOD); m.box((b,a,.1),(.12,1.96,.2),WOOD)
        for i in range(9): m.ball((-.6+.6*(i%3),-.6+.6*(i//3),.1),.2,"#6a4a30",(1.2,1.2,.4),1,.2)
    def base(m): plot(m)
    @add
    def sapling(m):
        base(m); m.cyl((0,0,.1),.04,.025,.7,BARK,6,base=True); m.cyl((.22,0,.1),.03,.03,.8,"#a88a5a",5,base=True)
        for x,y,z in((.0,.0,.85),(.12,.05,.7),(-.12,-.04,.66)): m.ball((x,y,z),.14,LEAF,(1,1,.8),1,.2)
    @add
    def young(m):
        from nature import leafy
        leafy(m,"#74a444","#6a4a2e",.85,[(0,0,1.5,.42,1.04),(.26,.06,1.24,.28,.94),(-.24,-.06,1.26,.3,1.0)],.09,.05,.04); base(m); m.cyl((.32,0,.1),.03,.03,1.1,"#a88a5a",5,base=True)
    from nature import leafy
    def tree(m,col):
        leafy(m,"#6a9a3c","#6a4a2e",1.1,[(0,0,2.02,.66,1.04),(.56,.12,1.66,.5,.94),(-.54,-.12,1.68,.5,1.0),(.04,.54,1.6,.44,.88),(-.02,-.56,1.6,.46,1.08)],.17,.1,.05); base(m)
        if col:
            for i in range(15): a=i*2.4; r=.62+.1*(i%3); m.ball((math.cos(a)*r,math.sin(a)*r,1.42+.72*((i*5)%8)/8),.085,col,(1,1,1.1),1)
    P["tr_fruit_bare"]=lambda m: tree(m,None)
    for k,c in enumerate(("#c8342a","#b8c43a","#e8b830","#a01a30","#f4e040")): P["tr_fruit_%d"%k]=lambda m,c=c: tree(m,c)
    def post(m): m.cyl((0,0,0),.09,.07,2.0,DWOOD,7,base=True); m.box((.22,0,1.94),(.5,.07,.07),DWOOD); m.cyl((.4,0,1.72),.012,.012,.2,IRON,4,base=True)
    P["tr_perch"]=post
    def house(m,full):
        post(m); m.box((.4,0,1.42),(.36,.34,.4),"#a87848"); m.box((.29,0,1.7),(.34,.44,.05),"#7a3a2a",(0,-38,0)); m.box((.51,0,1.7),(.34,.44,.05),"#7a3a2a",(0,38,0)); m.cyl((.4,-.18,1.46),.07,.07,.02,"#140e0a",9,(90,0,0)); m.cyl((.4,-.24,1.34),.015,.015,.14,DWOOD,5,(90,0,0))
        if full: m.ball((.4,-.3,1.42),.075,"#4a7ab8",(1,1.3,1),2); m.ball((.4,-.38,1.5),.05,"#4a7ab8",(1,1,1),1); m.box((.4,-.43,1.5),(.02,.05,.02),"#e8a030")
    P["tr_perch_house"]=lambda m: house(m,False); P["tr_perch_full"]=lambda m: house(m,True)
    def shrine(m,lit):
        m.box((0,0,.12),(.95,.7,.24),STONE); m.box((0,.06,.7),(.62,.42,.95),"#a09a8c"); m.box((0,-.13,.78),(.36,.06,.56),"#2a2622"); m.box((-.2,.04,1.3),(.56,.6,.08),"#6a4038",(0,-32,0)); m.box((.2,.04,1.3),(.56,.6,.08),"#6a4038",(0,32,0))
        m.cyl((0,-.2,.5),.06,.05,.2,"#efe2bc",8,base=True)
        for x in(-.36,.36): m.ball((x,-.28,.28),.1,"#d8a0c0" if lit else "#7a6a5a",(1,1,.8),1,.2)
        if lit: m.ball((0,-.2,.78),.06,"#ffb030",(1,1,1.9),2,mat="glow")
    P["tr_shrine"]=lambda m: shrine(m,False); P["tr_shrine_lit"]=lambda m: shrine(m,True)
    def clamp(m,st):
        m.cyl((0,0,0),.95,.9,.1,"#4a3a2a",14,base=True)
        if st=="": 
            for i in range(7): a=i*.9; m.cyl((math.cos(a)*.5,math.sin(a)*.5,.1),.07,.07,.9,BARK,6,(math.sin(a)*24,-math.cos(a)*24,0),base=True)
            m.cyl((0,0,.1),.05,.05,1.2,DWOOD,6,base=True)
        else:
            c="#5a4632" if st=="lit" else "#3a3230"; m.ball((0,0,.1),.86,c,(1,1,1.15),3,.09)
            for i in range(6): a=i*1.05+.3; m.ball((math.cos(a)*.76,math.sin(a)*.76,.28),.09,"#ff7a20" if st=="lit" else "#1c1b1f",(1,1,1),1,mat="glow" if st=="lit" else None) if st=="lit" else m.ball((math.cos(a)*.76,math.sin(a)*.76,.28),.09,"#1c1b1f",(1,1,1),1)
            if st=="lit": m.ball((0,0,1.1),.12,"#ffb040",(1,1,1.6),1,mat="glow")
    P["tr_clamp"]=lambda m: clamp(m,""); P["tr_clamp_lit"]=lambda m: clamp(m,"lit"); P["tr_clamp_done"]=lambda m: clamp(m,"done")
    def seam(m):
        for x,y,s,c in((-.2,.1,.5,"#6a5236"),(.28,-.05,.42,"#7a6040"),(.02,-.3,.34,"#5a4630"),(.1,.3,.44,"#6a5236")): m.ball((x,y,.2),s,c,(1,1,.95),2,.16)
        for i in range(9): a=i*1.7; m.ball((math.cos(a)*.42,math.sin(a)*.38-.05,.3+.05*(i%4)),.06,("#e8c040","#8a8f96","#4a6fc8")[i%3],(1,1,1),1)
    P["rock_paydirt"]=seam
    @add
    def bench(m):
        m.box((0,0,.78),(1.8,.85,.12),DWOOD); [m.box((x,y,.38),(.12,.12,.76),DWOOD) for x in(-.78,.78) for y in(-.32,.32)]; m.box((0,0,.85),(1.2,.6,.03),"#2a2630")
        m.ring((0,0,.88),.24,.02,"#60c0ff",18,4,mat="glow"); [m.ball((math.cos(a)*.24,math.sin(a)*.24,.89),.035,"#a0e0ff",(1,1,.6),1,mat="glow") for a in(0,1.57,3.14,4.71)]
        for x,c in((-.7,"#8f8c86"),(-.56,"#d8321f"),(.62,"#3465d6")): m.box((x,.22,.9),(.12,.1,.1),c,(0,0,12))
        m.cyl((.7,-.2,.84),.06,.05,.24,"#efe2bc",8,base=True); m.ball((.7,-.2,1.14),.045,"#ffb030",(1,1,1.8),1,mat="glow")
    def rung(m,on):
        m.cyl((0,0,0),.24,.2,.12,IRON,10,base=True); m.cyl((0,0,.1),.09,.08,1.5,DWOOD,8,base=True); [m.ring((0,0,z),.1,.025,"#c8a040",10,4) for z in(.5,1.0,1.45)]
        m.ball((0,0,1.75),.2,"#ffe060" if on else "#5a5850",(1,1,1),2,mat="glow") if on else m.ball((0,0,1.75),.2,"#5a5850",(1,1,1),2)
    P["tr_post_off"]=lambda m: rung(m,False); P["tr_post_on"]=lambda m: rung(m,True)
    def drill0(m): m.cyl((0,0,0),.3,.26,.1,DWOOD,9,base=True); m.cyl((0,0,.1),.07,.07,1.0,DWOOD,7,base=True); m.cyl((0,0,.7),.24,.2,.7,"#c8a868",9,base=True); m.ball((0,0,1.58),.18,"#d8b878",(1,1,1.1),2); m.ring((0,-.02,1.05),.24,.03,"#a83a2a",12,4); m.ball((0,-.21,1.05),.06,"#a83a2a",(1,.5,1),1)
    def frame(m): [m.cyl((x,0,0),.07,.06,1.9,DWOOD,7,base=True) for x in(-.42,.42)]; m.box((0,0,1.88),(1.05,.1,.1),DWOOD)
    def drill1(m): frame(m); m.cyl((0,0,1.0),.012,.012,.9,"#b8a070",4,base=True); m.cyl((0,-.45,.95),.17,.17,.9,BARK,9,(-90,0,0),base=True)
    def drill2(m): frame(m); m.cyl((0,0,1.35),.015,.015,.5,"#b8a070",4,base=True); m.ball((0,0,1.0),.27,"#a88a5a",(1,1,1.5),2,.08); m.ring((0,0,1.34),.1,.03,"#6a4a2a",10,4)
    def drill3(m): [m.cyl((x,.1,0),.05,.05,1.5,DWOOD,6,base=True) for x in(-.35,.35)]; [m.cyl((0,-.02-.012*i,.95),r,r,.04+.01*i,c,18,(90,0,0)) for i,(r,c) in enumerate(((.5,"#e8dcb8"),(.38,"#3a5a9a"),(.25,"#a83a2a"),(.11,"#e8c040")))]
    def drill4(m): m.cyl((0,0,0),.3,.22,.5,STONE,8,base=True); m.ball((0,0,.98),.26,"#6a5ad8",(.8,.8,1.5),1,.05); m.ring((0,0,.95),.34,.018,"#a0a0ff",18,4,(18,0,0),mat="glow"); m.ball((0,-.2,1.05),.05,"#c8c0ff",(1,.6,1),1,mat="glow")
    for i,f in enumerate((drill0,drill1,drill2,drill3,drill4)): P["tr_drill_%d"%i]=f
    @add
    def anglers(m):
        for x in(-.5,.5): m.box((x,0,.9),(.11,.11,1.8),DWOOD)
        m.box((0,0,1.2),(1.15,.08,.85),"#8a9aa0"); m.box((0,-.02,1.68),(1.3,.26,.09),"#2f5a7a")
        m.ball((0,-.09,1.36),.17,"#7a98a8",(1.9,.4,.8),2); m.poly([(0,0),(.17,.13),(.17,-.13)],.03,"#7a98a8",pos=(.28,-.09,1.36),rot=(90,0,0)) if False else m.box((.36,-.09,1.36),(.12,.03,.22),"#6a8898",(0,45,0)); m.ball((-.2,-.16,1.4),.022,"#1a1a1a",(1,.6,1),1)
        for i in range(3): m.box((-.02,-.05,1.12-.1*i),(.8-.14*i,.02,.035),"#2a2a30")
    def bench_broken(m): m.box((-.3,0,.42),(.75,.4,.08),WOOD,(0,0,0)); m.box((.42,0,.2),(.7,.4,.08),WOOD,(0,34,0)); m.box((-.55,0,.2),(.1,.36,.4),DWOOD); m.box((.3,.3,.06),(.1,.5,.1),DWOOD,(0,0,50)); m.box((-.1,-.36,.04),(.5,.08,.05),WOOD,(0,0,20))
    def cart_broken(m):
        m.box((0,0,.42),(1.3,.8,.1),WOOD,(0,16,0)); [m.box((0,y,.6),(1.3,.07,.28),DWOOD,(0,16,0)) for y in(-.38,.38)]; m.ring((-.45,-.48,.34),.32,.05,DWOOD,14,4,(90,0,0)); m.ring((.7,-.55,.06),.32,.05,DWOOD,14,4)
        for i in range(4): m.box((.7+.1*math.cos(i*1.57),-.55+.1*math.sin(i*1.57),.07),(.26,.04,.04),DWOOD,(0,0,i*90))
        m.box((-.9,.1,.3),(.7,.07,.07),DWOOD,(0,-24,8))
    def sign_broken(m): m.cyl((0,0,0),.08,.07,1.0,DWOOD,7,(0,16,0),base=True); m.box((.42,-.2,.1),(.9,.3,.07),WOOD,(0,0,24)); m.box((.3,.02,.92),(.5,.07,.2),WOOD,(0,58,0)); [m.box((-.3+.1*i,-.3,.03),(.16,.05,.03),WOOD,(0,0,i*40)) for i in range(3)]
    P["tr_bench_broken"]=bench_broken; P["tr_cart_broken"]=cart_broken; P["tr_sign_broken"]=sign_broken

def items(F, g):
    shade=g["shade"]
    def fruit(m,c,d): m.ball((0,0,-.02),.3,c,(1,1,.95),3); m.ball((0,-.02,.24),.09,shade(c,.75),(1,1,.4),2); m.cyl((0,0,.22),.02,.016,.16,"#5a3a20",5,(0,14,0),base=True); m.ball((.13,0,.34),.1,d,(1.3,.6,.25),2)
    def firework(m,c,d): m.cyl((0,0,-.12),.13,.13,.42,c,12,base=True); m.cyl((0,0,.3),.16,.01,.2,d,12,base=True); [m.ring((0,0,z),.135,.018,d,14,4) for z in(-.06,.08,.22)]; m.cyl((.1,0,-.55),.02,.02,.7,"#a8804e",5,base=True); m.cyl((0,0,-.2),.01,.01,.1,"#e8e0c8",4,base=True)
    def birdhouse(m,c,d): m.box((0,0,-.04),(.42,.36,.42),c); m.box((-.14,0,.26),(.4,.48,.05),d,(0,-40,0)); m.box((.14,0,.26),(.4,.48,.05),d,(0,40,0)); m.cyl((0,-.18,.02),.085,.085,.03,"#140e0a",12,(90,0,0)); m.cyl((0,-.25,-.12),.018,.018,.14,d,6,(90,0,0)); m.ring((0,0,.42),.05,.012,"#4a4c54",10,4,(90,0,0))
    def lockbox(m,c,d): m.box((0,0,-.08),(.62,.42,.3),c,tex="metal"); m.box((0,0,.12),(.66,.46,.12),shade(c,1.15),tex="metal"); [m.box((x,0,.02),(.06,.48,.4),d) for x in(-.22,.22)]; m.box((0,-.24,.03),(.14,.05,.17),d); m.cyl((0,-.27,.03),.028,.028,.03,"#141414",8,(90,0,0))
    def basket(m,c,d):
        m.cyl((0,0,-.24),.24,.34,.4,c,14,base=True); [m.ring((0,0,z),r,.022,shade(c,.78),16,4) for z,r in((-.16,.27),(-.04,.3),(.08,.325))]; m.ring((0,0,.16),.34,.035,d,16,5); m.ring((0,0,.16),.32,.022,d,18,4,(90,0,0),.5)
    from blender_lib import tube
    def poles(m,c,d):
        for i,(y,z) in enumerate(((-.13,-.10),(.02,-.12),(.16,-.08),(-.06,.03),(.10,.05),(.02,.17))): m.cyl((0,y,z),.062,.052,1.35-.06*(i%3),shade(c,.88+.06*(i%4)),8,(0,90,3-2*(i%3)),tex="bark"); m.cyl((.66-.03*(i%3),y,z),.05,.05,.02,d,8,(0,90,3-2*(i%3)))
        [m.ring((x,.02,.02),.215,.022,"#c8b070",16,5,(0,90,0)) for x in(-.36,.34)]
    def hurdle(m,c,d):
        for i in range(6): m.cyl((-.55+.22*i,0,-.46),.030,.026,.98+.05*(i%2),shade(c,.9+.05*(i%3)),7,base=True,tex="bark")
        for k in range(9): m.loft(tube([(-.66+.11*j,(.050 if (j//1+k*2)%4<2 else -.050) if 0<j<12 else 0,-.34+.085*k+.008*math.sin(j*1.7+k)) for j in range(13)],[.026]*13,5),shade(d,.84+.07*(k%4)),tex="bark")
    for n,f,v in(("tr_poles",poles,(62,0,32)),("tr_hurdle",hurdle,(74,0,24)),("tr_fruit",fruit,(66,0,25)),("tr_firework",firework,(70,0,30)),("tr_birdhouse",birdhouse,(68,0,28)),("tr_lockbox",lockbox,(60,0,28)),("tr_basket",basket,(58,0,25))): F[n]=(f,v)
