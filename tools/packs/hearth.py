"""The town's Hearth in its five states, and the things the town makes as the fire grows."""
import math
def props(P, g):
    shade=g["shade"]; mix=g["mix"]; WO="#8a6038"; DW="#66462a"; ST="#8c8880"; DS="#66635d"; LT="#a5a199"; IR="#5a5c60"; COP="#b9652e"; VER="#6f9a86"; GOLD="#c9a23a"
    BR="#8a4a38"; CLOTH=("#b04a4a","#574271","#c9a23a","#5f7a4a","#3f6f8c")
    def at(r,deg): a=math.radians(deg); return math.cos(a)*r, math.sin(a)*r
    def tongue(m,x,y,z,r,h,seed=0): m.flame((x,y,z),r,h,seed)
    def flames(m,z,s,n=5):
        tongue(m,0,0,z,.34*s,1.5*s,1)
        for i in range(n):
            x,y=at(.34*s,i*360/n+20); tongue(m,x,y,z,(.2+.05*(i%2))*s,(.72+.26*((i*2)%3)/2)*s,i)
    def logs(m,z,s,burnt=False):
        for i in range(5):
            a=i*72+10; x,y=at(.26*s,a); m.cyl((x,y,z),.075*s,.06*s,.95*s,"#3a2a22" if burnt else (DW if i%2 else "#5a3a24"),6,(0,58,a),base=True)
        for i in range(8): x,y=at(.4*s,i*45+12); m.ball((x,y,z),.09*s,"#2a2326" if burnt else ("#c8431a" if i%2 else "#3a2420"),(1,1,.6),1,.15)
    def ring(m,r,n,h,col,skip=(),carve=None,top=None):
        for i in range(n):
            if i in skip: continue
            a=i*360/n; x,y=at(r,a); w=2*math.pi*r/n*.93; hh=h*(1+.06*((i*7)%3-1))
            m.box((x,y,hh/2),(.34,w,hh),(col,shade(col,.92),shade(col,1.07))[i%3],(0,0,a),top=.94)
            if top: m.box((x,y,hh+.035),(.42,w*.98,.07),top,(0,0,a))
            if carve and i%2==0: xx,yy=at(r+.175,a); m.box((xx,yy,hh*.55),(.02,w*.42,hh*.42),carve,(0,0,a)); m.box((xx,yy,hh*.55),(.03,w*.14,hh*.6),carve,(0,0,a))
    def base(m,r,col=DS): m.cyl((0,0,0),r,r-.06,.07,col,16,base=True)
    def crane(m,x,y,h=1.75,a=0):
        dx,dy=at(1,a); m.cyl((x,y,0),.05,.045,h,IR,6,base=True)
        m.box((x+dx*.55,y+dy*.55,h-.06),(1.2,.06,.06),IR,(0,0,a)); m.box((x+dx*.25,y+dy*.25,h-.28),(.6,.04,.04),IR,(0,40,a))
        m.cyl((x+dx*1.05,y+dy*1.05,h-.5),.012,.012,.42,IR,4,base=True); m.lathe([(.05,h-.86),(.19,h-.8),(.23,h-.66),(.18,h-.5),(.2,h-.48)],"#3d3f43",9,pos=(x+dx*1.05,y+dy*1.05,0)); m.ring((x+dx*1.05,y+dy*1.05,h-.5),.14,.012,IR,10,4,(90,0,a))
    def cold(m):
        base(m,1.45); ring(m,1.12,11,.42,ST,(3,8)); m.box(at(1.35,102)+(.14,),(.36,.55,.28),ST,(8,24,70)); m.box(at(1.4,268)+(.12,),(.34,.5,.24),shade(ST,.9),(0,18,20))
        m.cyl((0,0,.07),.9,.8,.05,"#4a4448",12,base=True); logs(m,.12,.8,True)
        for i in range(12):
            x,y=at(1.28+.1*(i%3),i*31); m.box((x,y,.14),(.03,.03,.24),"#7a8a4a",(12*(i%3-1),14,i*40),top=.2)
        m.lathe([(.05,0),(.19,.06),(.23,.2),(.18,.36),(.2,.38)],"#4a3f3a",9,pos=(.55,-.45,.16),rot=(70,0,30))
    def one(m):
        base(m,1.45); ring(m,1.12,11,.42,ST); m.cyl((0,0,.07),.9,.8,.06,"#3a3034",12,base=True); logs(m,.12,.8); flames(m,.16,.62,4)
    def two(m):
        base(m,1.5); ring(m,1.2,12,.46,ST,top=LT); m.cyl((0,0,.07),1.0,.9,.12,"#3a3034",12,base=True); logs(m,.2,1.0); flames(m,.24,.85); crane(m,1.2,-.35,1.9,163)
        for a in(200,232): x,y=at(1.32,a); m.box((x,y,.6),(.5,.1,.1),DW,(0,0,a+90))
    def hearth(m,s=1.0,posts=True):
        m.cyl((0,0,0),1.52,1.48,.16,DS,8,base=True,rot=(0,0,22.5)); ring(m,1.16,12,.6,"#97928a",carve=GOLD,top=COP); m.cyl((0,0,.16),1.0,.95,.16,"#2f282c",12,base=True); logs(m,.32,1.1)
        flames(m,.36,s,6)
    def three(m):
        hearth(m,1.0); crane(m,1.24,-.3,2.0,166)
        for a in(45,135,225,315):
            x,y=at(1.78,a); m.cyl((x,y,0),.055,.045,1.5,IR,6,base=True); m.lathe([(.05,1.5),(.16,1.56),(.18,1.72),(.14,1.74)],COP,8,pos=(x,y,0)); tongue(m,x,y,1.66,.1,.36,a)
    def four(m):
        hearth(m,1.12)
        for a in(45,135,225,315):
            x,y=at(1.74,a)
            m.box((x,y,.2),(.62,.62,.4),DS,(0,0,a)); m.box((x,y,1.5),(.38,.38,2.3),"#97928a",(0,0,a),top=.9); m.box((x,y,2.72),(.56,.56,.2),LT,(0,0,a))
            xx,yy=at(1.52,a); m.box((xx,yy,1.55),(.03,.16,1.2),GOLD,(0,0,a))
            x2,y2=at(2.05,a); m.box((x2,y2,2.35),(.4,.05,.05),IR,(0,0,a)); x3,y3=at(2.2,a); m.box((x3,y3,2.14),(.17,.17,.24),"#ffd87a",(0,0,a),mat="flame"); m.cyl((x3,y3,2.27),.16,0,.13,IR,4,base=True); m.box((x3,y3,2.0),(.2,.2,.04),IR,(0,0,a))
        m.ring((0,0,2.86),1.78,.13,LT,16,4)
        m.lathe([(1.98,2.9),(1.9,3.0),(1.35,3.35),(.86,3.9),(.52,4.6),(.44,4.95),(.62,5.0),(.62,5.08),(.4,5.1)],COP,12)
        for i in range(12): x,y=at(1.7,i*30+15); x1,y1=at(.5,i*30+15); m.box(((x+x1)/2,(y+y1)/2,3.72),(.05,.06,1.98),VER,(0,-32,i*30+15))
        for i in range(4): x,y=at(.42,i*90+45); m.box((x,y,5.3),(.06,.06,.42),IR,(0,0,45))
        m.lathe([(.66,5.5),(.5,5.62),(.12,5.95),(.03,6.1)],COP,10); m.cyl((0,0,6.05),.02,.02,.5,IR,5,base=True)
        m.lathe([(.02,6.5),(.13,6.6),(.1,6.75),(.01,7.0)],GOLD,7); m.box((.2,0,6.44),(.5,.02,.05),GOLD)
        for i in range(16):
            a=i*22.5; x,y=at(1.92,a); m.poly([(-.12,0),(.12,0),(0,-.26)],.02,CLOTH[i%5],"y",(x,y,2.84),(0,0,a+90))
    P["ha_cold"]=cold; P["ha_1"]=one; P["ha_2"]=two; P["ha_3"]=three; P["ha_4"]=four

    # ---- lanterns on strings, from pole to pole round the square. The middle of the model is the middle of the fire.
    def lamps(m):
        poles=[(-3,3),(2,3),(4.9,-2),(-4,-1.1),(-3,6),(2,6)]; H=3.35
        for x,y in poles: m.cyl((x,y,0),.06,.045,H,DW,6,base=True); m.ball((x,y,H+.04),.08,GOLD,(1,1,1),1); m.box((x,y,.15),(.2,.2,.3),DS)
        k=0
        for a,b in((0,1),(1,2),(2,3),(3,0),(0,4),(1,5),(4,5)):
            (x0,y0),(x1,y1)=poles[a],poles[b]; L=math.hypot(x1-x0,y1-y0); n=max(4,round(L/.8)); ang=math.degrees(math.atan2(y1-y0,x1-x0)); prev=None
            for i in range(n+1):
                t=i/n; z=H-.05-4*t*(1-t)*L*.075; p=(x0+(x1-x0)*t,y0+(y1-y0)*t,z)
                if prev:
                    d=math.dist(p,prev); m.box(((p[0]+prev[0])/2,(p[1]+prev[1])/2,(p[2]+prev[2])/2),(d+.02,.018,.018),"#2f2430",(0,-math.degrees(math.asin((p[2]-prev[2])/d)),ang))
                    if i<n:
                        c=("#ffae34","#ff7038","#ffcc3e","#ee4a44","#9a6cff")[k%5]; k+=1; q=p[2]
                        m.cyl((p[0],p[1],q-.1),.014,.014,.1,"#2f2430",4,base=True); m.lathe([(.05,q-.34),(.1,q-.28),(.115,q-.2),(.07,q-.11),(.03,q-.1)],c,7,pos=(p[0],p[1],0),mat="flame")
                prev=p
    P["ha_lamps"]=lamps
    def plate(m,x,y,z,food):
        m.cyl((x,y,z),.13,.15,.025,"#d8cba8",9,base=True)
        if food=="loaf": m.ball((x,y,z+.07),.11,"#b5823a",(1.3,.8,.8),1,.05)
        elif food=="fish": m.ball((x,y,z+.05),.1,"#c4703f",(1.5,.6,.5),1); m.box((x+.17,y,z+.05),(.08,.02,.1),"#a85a30")
        elif food=="pie": m.cyl((x,y,z+.02),.12,.14,.08,"#b98d58",9,base=True); m.cyl((x,y,z+.1),.13,.1,.02,"#d8b072",9,base=True)
        elif food=="apple": [m.ball((x+dx,y+dy,z+.07),.055,c) for dx,dy,c in((-.05,0,"#b04a4a"),(.05,.03,"#8aa04a"),(0,-.05,"#c9682e"))]
    def table(m):
        m.box((0,0,.74),(4.9,.92,.08),WO); m.box((0,0,.785),(4.92,.4,.012),"#a8433a"); [m.box((x,0,.785),(.05,.41,.014),"#e8d8b0") for x in(-2.3,-1.5,1.5,2.3)]
        for x in(-2,0,2): m.box((x,0,.36),(.12,.7,.72),DW); m.box((x,0,.08),(.16,.86,.1),DW)
        for s in(-1,1):
            m.box((0,s*.78,.42),(4.7,.32,.07),WO); [m.box((x,s*.78,.2),(.1,.26,.4),DW) for x in(-1.9,0,1.9)]
        for i,(x,y,f) in enumerate(((-2.1,-.28,"loaf"),(-1.5,.28,"pie"),(-.9,-.26,"fish"),(-.3,.3,"apple"),(.4,-.28,"pie"),(1.0,.28,"loaf"),(1.6,-.26,"fish"),(2.15,.24,"apple"))): plate(m,x,y,.785,f)
        for x,y in((-1.8,.1),(-.6,-.05),(.75,.05),(1.9,.05)): m.cyl((x,y,.785),.05,.045,.13,"#8a5a34",7,base=True)
        m.lathe([(.07,.785),(.12,.86),(.12,.98),(.06,1.08),(.07,1.12)],"#574271",8,pos=(0,0,0)); [m.cyl((x,0,.785),.03,.03,.22,"#efe6cf",6,base=True) for x in(-1.2,1.3)]; [tongue(m,x,0,1.0,.03,.12) for x in(-1.2,1.3)]
    P["ha_table"]=table
    def beds(m):
        m.box((0,0,.1),(4.8,.9,.2),"#5a3d24",top=.98)
        for s in(-1,1): m.box((0,s*.46,.13),(4.9,.09,.26),WO)
        for s in(-1,1): m.box((s*2.42,0,.13),(.09,1.0,.26),WO)
        cols=("#d86a8a","#f0c84a","#8a6ad0","#f08a4a","#e8e0f0","#c04a5a")
        for i in range(34):
            x=-2.25+(i*.617)%4.5; y=-.3+((i*.37)%.62); h=.2+.16*((i*5)%4)/3; c=cols[(i*7)%6]
            m.box((x,y,.2+h/2),(.02,.02,h),"#5f7a3a",(6*(i%3-1),5*(i%2),0)); m.ball((x,y,.22+h),.07,c,(1,1,.7),1); m.ball((x,y,.26+h),.03,"#f2cf3d")
            m.box((x+.05,y,.26),(.12,.05,.02),"#6f8a42",(0,-25,i*50))
        for x in(-1.6,.1,1.8): m.ball((x,.2,.34),.24,"#6f8a42",(1.1,.9,.9),1,.12)
    P["ha_beds"]=beds
    def hive(m):
        m.box((0,0,.4),(.75,.6,.06),DW); [m.box((x,y,.2),(.07,.07,.4),DW) for x in(-.28,.28) for y in(-.22,.22)]
        m.lathe([(.3,.43),(.35,.58),(.34,.76),(.27,.93),(.14,1.07),(.02,1.12)],"#d2b352",10); [m.ring((0,0,z),r,.022,"#b7964f",10,4) for z,r in((.55,.345),(.7,.35),(.85,.31),(.99,.22))]; m.box((0,-.34,.5),(.12,.05,.08),"#2a2018")
    P["ha_hive"]=hive
    def band(m):
        m.cyl((0,0,0),1.5,1.46,.34,ST,8,base=True,rot=(0,0,22.5)); m.cyl((0,0,.34),1.42,1.42,.05,WO,8,base=True,rot=(0,0,22.5)); m.box((0,-1.5,.09),(.9,.34,.18),LT)
        for i in range(8):
            a=i*45+22.5; x,y=at(1.32,a); m.cyl((x,y,.38),.06,.05,1.95,"#efeadb",7,base=True); m.box((x,y,2.3),(.16,.16,.1),"#efeadb",(0,0,a))
            b=i*45+45; xx,yy=at(1.23,b)
            if i!=5:
                m.box((xx,yy,.95),(.05,.94,.05),"#efeadb",(0,0,b)); m.box((xx,yy,.52),(.05,.94,.05),"#efeadb",(0,0,b)); [m.box((xx+math.cos(math.radians(b+90))*t,yy+math.sin(math.radians(b+90))*t,.73),(.03,.05,.42),"#efeadb",(0,0,b)) for t in(-.28,0,.28)]
            m.box((xx,yy,2.28),(.08,1.02,.14),"#8a2a3a",(0,0,b))
        m.lathe([(1.72,2.34),(1.66,2.42),(1.0,2.86),(.4,3.3),(.12,3.6),(.02,3.95)],"#574271",8,rot=(0,0,22.5)); m.ball((0,0,3.98),.1,GOLD)
        for i in range(8): x,y=at(1.62,i*45); m.poly([(-.18,0),(.18,0),(0,-.24)],.02,CLOTH[i%5],"y",(x,y,2.34),(0,0,i*45+90))
    P["ha_band"]=band
    def clock(m):
        m.box((0,0,.25),(1.96,1.96,.5),DS); m.box((0,0,2.6),(1.6,1.6,4.3),ST,top=.94); [m.box((x*.76,y*.76,2.6),(.26,.26,4.4),LT,top=.94) for x in(-1,1) for y in(-1,1)]
        m.box((0,-.84,1.15),(.7,.1,1.4),DW); m.box((0,-.86,1.92),(.9,.12,.16),LT); m.ball((.22,-.91,1.15),.04,GOLD)
        m.box((0,0,4.85),(1.9,1.9,.18),LT); m.box((0,0,5.5),(1.6,1.6,1.2),"#cdbf9f")
        for a in range(0,360,90):
            r=math.radians(a); d=(math.sin(r),-math.cos(r)); f=(d[0]*.81,d[1]*.81)
            m.cyl((f[0],f[1],5.5),.54,.54,.06,DW,16,(90,0,a)); m.cyl((f[0]*1.045,f[1]*1.045,5.5),.47,.47,.05,"#fff0c8",16,(90,0,a),mat="flame")
            for h in range(12):
                q=math.radians(h*30); u=math.sin(q)*.4; v=math.cos(q)*.4; m.box((f[0]*1.09+math.cos(r)*u,f[1]*1.09+math.sin(r)*u,5.5+v),(.035,.03,.035) if h%3 else (.055,.03,.055),"#2f2138",(0,0,a))
            m.box((f[0]*1.1+math.cos(r)*.1,f[1]*1.1+math.sin(r)*.1,5.6),(.045,.03,.3),"#2f2138",(0,40,a)); m.box((f[0]*1.1-math.cos(r)*.04,f[1]*1.1-math.sin(r)*.04,5.68),(.03,.03,.4),"#2f2138",(0,-10,a))
        m.box((0,0,6.16),(1.9,1.9,.12),DW); m.cyl((0,0,6.2),1.42,.05,1.7,"#5a6a7a",4,(0,0,45),base=True); m.cyl((0,0,7.8),.03,.03,.5,IR,5,base=True); m.box((.12,0,8.2),(.5,.03,.16),GOLD); m.ball((0,0,8.35),.06,GOLD)
    P["ha_clock"]=clock
    def pit(m):
        # five by five, with the way in at the south side
        m.cyl((0,0,0),2.1,2.1,.04,"#c0a25c",18,base=True)
        for i in range(9): x,y=at(1.5,i*40+9); m.box((x,y,.05),(.3,.05,.02),"#d8bd72",(0,0,i*67))
        def post(x,y,h=1.05): m.box((x,y,h/2),(.13,.13,h),DW); m.box((x,y,h+.03),(.17,.17,.06),"#a8433a")
        L=2.38
        for x in(-L,-.8,.8,L): post(x,L); post(x,-L)
        for y in(-.8,.8): post(-L,y); post(L,y)
        for z in(.5,.85):
            m.box((0,L,z),(2*L,.06,.09),WO); m.box((-L,0,z),(.06,2*L,.09),WO); m.box((L,0,z),(.06,2*L,.09),WO); m.box((-1.6,-L,z),(1.6,.06,.09),WO); m.box((1.6,-L,z),(1.6,.06,.09),WO)
        for x,c in((-L,"#574271"),(L,"#b9522f")): m.cyl((x,L,1.05),.03,.025,1.5,DW,5,base=True); m.poly([(0,0),(.7,-.12),(.55,-.28),(.7,-.44),(0,-.5)],.02,c,"y",(x,L,2.5))
    P["ha_ring"]=pit
    def ned(m):
        m.cyl((0,0,0),.36,.3,.12,DS,10,base=True); m.cyl((0,0,.1),.06,.06,1.5,DW,6,base=True); m.lathe([(.12,.55),(.25,.7),(.28,1.0),(.24,1.25),(.1,1.36)],"#c0a25c",9,scale=(1,.75,1)); m.box((0,0,1.18),(1.25,.08,.08),DW)
        m.ring((0,0,.82),.27,.025,"#8a4a38",10,4,scale=(1,.75,1)); m.ball((0,0,1.58),.2,"#d8bd72",(1,.95,1.05),1,.04); m.box((-.07,-.19,1.62),(.04,.03,.05),"#2f2138"); m.box((.08,-.19,1.62),(.04,.03,.05),"#2f2138"); m.box((0,-.2,1.5),(.13,.02,.02),"#2f2138",(0,8,0))
        m.lathe([(.23,1.68),(.24,1.72),(.17,1.86),(.03,1.95)],IR,9); m.cyl((.62,-.02,1.18),.16,.16,.05,"#a8433a",9,(90,0,0)); m.box((-.62,-.12,1.35),(.06,.05,.6),WO,(20,0,0))
    P["ha_ned"]=ned
    def swap(m):
        for x in(-.92,.92): m.box((x,0,.95),(.08,.5,1.9),DW)
        for z in(.2,.72,1.24): m.box((0,0,z),(1.8,.48,.06),WO)
        m.box((0,.22,.95),(1.8,.04,1.6),"#7a5230"); m.poly([(-1.1,0),(1.1,0),(0,.42)],.62,"#8a3b2e","y",(0,0,1.88)); m.box((0,-.33,2.02),(.7,.03,.2),"#efe6cf"); m.box((-.2,-.35,2.02),(.16,.02,.05),"#2f2138"); m.box((.18,-.35,2.02),(.2,.02,.05),"#2f2138")
        for f,a in((lambda:m.box((-.6,-.02,.36),(.34,.26,.24),"#574271"),0),(lambda:m.cyl((-.1,0,.23),.12,.1,.26,"#8a5a34",8,base=True),0),(lambda:m.ball((.5,0,.34),.13,"#b04a4a"),0),(lambda:m.box((.1,0,.84),(.5,.12,.16),"#5f7a4a",(0,0,12)),0),(lambda:m.lathe([(.06,.76),(.12,.84),(.05,.98),(.07,1.0)],"#3f6f8c",8,pos=(-.55,0,0)),0),(lambda:m.box((.62,0,.83),(.2,.3,.14),GOLD),0),(lambda:[m.box((-.5+i*.09,0,1.42),(.07,.24,.3),CLOTH[i%5]) for i in range(6)],0),(lambda:m.lathe([(.1,1.28),(.14,1.36),(.12,1.4)],"#d8cba8",9,pos=(.55,0,0)),0)): f()
    P["ha_swap"]=swap
    def oldbench(m):
        m.box((0,.05,.44),(1.9,.5,.07),WO); m.box((0,.3,.8),(1.9,.07,.42),WO,(-10,0,0)); [m.box((x,.08,.22),(.1,.46,.44),DW) for x in(-.8,.8)]; [m.box((x,.31,.7),(.08,.08,.7),DW,(-10,0,0)) for x in(-.85,.85)]
        m.box((.62,.02,.53),(.44,.4,.1),"#b04a4a",(0,0,6)); m.box((-.7,-.32,.12),(.3,.22,.24),"#5a2a2a"); m.box((-.7,-.32,.27),(.27,.2,.05),"#3f6f8c",(0,0,14)); m.cyl((.95,-.2,0),.03,.03,1.0,DW,6,(8,10,0),base=True)
    P["ha_bench"]=oldbench
    def oven(m):
        m.box((0,0,.4),(1.8,1.7,.8),ST,top=.96); m.box((0,0,.83),(1.9,1.8,.08),LT); m.box((0,-.86,.36),(.66,.08,.5),"#241c20"); [m.cyl((x,-.8,z),.07,.07,.3,DW,6,(90,0,0)) for x,z in((-.16,.2),(0,.2),(.16,.2),(-.08,.32),(.08,.32))]
        m.lathe([(.82,.86),(.84,1.1),(.72,1.42),(.46,1.66),(.12,1.76),(.01,1.77)],BR,12,pos=(0,.05,0)); m.lathe([(.38,-.02),(.38,.02)],LT,10,pos=(0,-.74,1.12),rot=(90,0,0)); m.cyl((0,-.72,1.08),.3,.3,.2,"#1c1418",10,(90,0,0)); tongue(m,0,-.78,.94,.15,.34); m.ring((0,-.8,1.08),.34,.07,LT,12,4,(90,0,0),arc=.5)
        m.cyl((0,.35,1.6),.2,.17,.9,BR,8,base=True); m.cyl((0,.35,2.48),.24,.24,.1,LT,8,base=True); m.box((.82,-.6,1.2),(.05,.05,1.9),WO,(14,0,0)); m.box((.82,-.38,2.2),(.3,.03,.36),WO,(14,0,0))
    P["ha_oven"]=oven
    def wish(m):
        import nature
        nature.leafy(m,"#e39ab0","#6e452c",1.55,[(0,0,2.6,.82,1.06),(.66,.12,2.1,.58,.92),(-.62,-.2,2.14,.60,1.0),(.04,.6,2.12,.54,.96),(.06,-.62,2.06,.54,1.04)],.24,.15)
        for i in range(22):
            a=i*137.5; r=.62+.5*((i*.37)%1); x,y=at(r,a); z=1.72+.12*((i*3)%4)/3; L=.42+.22*((i*5)%3)/2
            m.box((x,y,z-L/2),(.075,.014,L),CLOTH[i%5],(8*(i%3-1),0,a)); m.box((x,y,z+.02),(.12,.03,.07),CLOTH[i%5],(0,0,a))
    P["ha_tree"]=wish
    def arch(m):
        for s in(-1,1):
            y=s*2.0; m.box((0,y,.2),(.95,.95,.4),DS); m.box((0,y,1.65),(.7,.7,2.6),ST,top=.95); m.box((0,y,3.0),(.88,.88,.16),LT); [m.box((x*.36,y,1.7),(.03,.3,1.5),GOLD) for x in(-1,1)]
            m.cyl((0,y,3.05),.1,.13,.22,IR,7,base=True); tongue(m,0,y,3.24,.13,.48)
        n=11
        for i in range(n):
            a=math.pi*(i+.5)/n; y=-math.cos(a)*1.72; z=2.55+math.sin(a)*1.25; m.box((0,y,z),(.6,.5,.42),(LT,ST)[i%2] if i!=5 else GOLD,(math.degrees(a)-90 if False else -(math.degrees(a)-90),0,0))
        m.box((0,0,3.98),(.5,2.3,.14),LT)
        for x in(-.33,.33): m.poly([(-1.0,.0),(1.0,0),(1.0,-.62),(.5,-.5),(0,-.72),(-.5,-.5),(-1.0,-.62)],.03,"#574271","x",(x,0,3.5)); m.lathe([(.02,2.94),(.13,3.02),(.15,3.12),(.07,3.28),(.01,3.4)],"#f6bd55",7,pos=(x*1.1,0,0),scale=(.4,1,1))
    P["ha_arch"]=arch
    def site(m):
        for x in(-.42,.42):
            for y in(-.42,.42): m.box((x,y,.9),(.07,.07,1.8),DW)
        for z in(.7,1.5): [m.box((0,y,z),(1.1,.05,.07),WO) for y in(-.42,.42)]; m.box((0,0,z+.06),(.95,.9,.05),WO,(0,0,4))
        m.box((0,-.46,1.1),(1.2,.04,.07),WO,(0,38,0)); m.box((-.2,-.1,.12),(.5,.4,.24),ST,(0,0,14)); m.cyl((.3,-.2,0),.13,.15,.24,"#6d7076",8,base=True); m.box((.05,.1,.85),(.6,.16,.1),WO,(0,0,20)); m.poly([(0,0),(.5,-.1),(0,-.3)],.02,"#b9522f","y",(.42,-.42,2.1)); m.box((.42,-.42,1.95),(.03,.03,.4),DW)
    P["ha_site"]=site
