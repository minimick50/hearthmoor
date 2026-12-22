"""Models for the Far Water: shoals, flotsam, a whirlpool, loose ropes, the deck gun, an anchor, and Old Ninefingers."""
def props(P, g):
    import math
    W, D, I = g["WOOD"], g["DWOOD"], g["IRON"]
    def shoal(m):
        for i in range(9):
            a = i*2.4; r = .35+.13*i
            x, y = math.cos(a)*r, math.sin(a)*r
            m.ball((x,y,.08+.1*(i%3)), .16, "#a8c4d4" if i%2 else "#7fa4bc", (.5,1.5,.6), 1, .02, (28*(i%3-1),0,i*47))
            m.poly([(-.1,0),(.1,0),(0,.16)], .02, "#5d8098", pos=(x-.02,y+.2,.12+.1*(i%3)), rot=(0,0,i*47))
        for i in range(12):
            a = i*.52; m.ball((math.cos(a)*1.5,math.sin(a)*1.5,.0), .11, "#eaf6fb", (1,1,.4), 1, .1)
    def flotsam(m):
        m.lathe([(.24,-.42),(.32,-.1),(.32,.1),(.24,.42)], [W,W,D], 9, pos=(0,0,.12), rot=(78,12,30))
        for t in(-.26,.26): m.ring((t*.5,t*.85,.12+t*.1), .31, .025, I, 9, 4, rot=(78,12,30))
        m.box((.6,-.2,.05), (1.1,.18,.07), D, (3,5,25)); m.box((-.5,.45,.04), (.8,.16,.07), W, (-4,3,-50))
        m.box((-.35,-.5,.14), (.4,.4,.34), "#a8844e", (8,-6,20))
    def whirlpool(m):
        for k in range(5):
            r = 3.6-.66*k
            m.ring((0,0,.16-.02*k), r, .13-.015*k, "#d6ecf4" if k%2 else "#8fbccc", 26, 4, rot=(0,0,k*40), arc=.78, scale=(1,1,.3))
        m.cyl((0,0,.02), .8, .3, .1, "#12283a", 14)
    def loose_rope(m):
        m.lathe([(.05,-.35),(.3,-.05),(.3,.15),(.08,.5)], ["#b8402a","#e8e0cc","#b8402a"], 9, pos=(0,0,.1), rot=(12,0,0))
        m.cyl((0,-.06,.55), .03, .03, .5, D, 5)
        for i in range(7): m.ball((.3+.17*i, .14*math.sin(i*1.1), .02), .07, "#c8b484", (1.4,.8,.7), 1, .02)
    def deck_gun(m):
        m.box((0,.05,.16), (.42,.8,.2), W); m.box((-.2,.05,.32), (.08,.7,.16), D); m.box((.2,.05,.32), (.08,.7,.16), D)
        for x in(-.27,.27):
            for y in(-.22,.3): m.cyl((x,y,.1), .11, .11, .07, D, 9, (0,90,0))
        m.lathe([(.13,-.45),(.17,-.35),(.13,.2),(.12,.55),(.15,.6)], ["#3a3e44","#4a4f56","#3a3e44","#2a2d32"], 10, pos=(0,-.05,.46), rot=(97,0,0))
    def great_anchor(m):
        m.cyl((0,0,.9), .08, .07, 1.5, I, 6); m.ring((0,0,1.75), .17, .035, I, 10, 4, rot=(90,0,0)); m.cyl((0,0,1.45), .06, .06, .9, D, 6, (0,90,0))
        m.ring((0,0,.75), .62, .08, I, 12, 5, rot=(90,180,0), arc=.5)
        for s in(-1,1): m.poly([(-.14,0),(.14,0),(0,.28)], .06, I, pos=(s*.62,0,.72), rot=(0,s*-18,0))
    P["wreck_dhow"] = lambda m: g["wreck"](m,"#a87a44","#2f7a78",4.4,1.8,"#e0a83a")
    P["wreck_galleon"] = lambda m: g["wreck"](m,"#4a2f22","#d8b45a",6.4,2.8,"#2f3a5a")
    P.update(shoal=shoal, flotsam=flotsam, whirlpool=whirlpool, loose_rope=loose_rope, deck_gun=deck_gun, great_anchor=great_anchor)

def items(F, g):
    def ball(m, c, d): m.ball((0,0,.2),.2,c,(1,1,1),2); m.box((.06,-.17,.3),(.05,.02,.05),"#8a9098",(0,0,20))
    def anchor(m, c, d):
        m.cyl((0,0,.42),.035,.03,.62,c,6); m.ring((0,0,.79),.07,.018,c,10,4,rot=(90,0,0)); m.cyl((0,0,.65),.025,.025,.36,d,6,(0,90,0)); m.ring((0,0,.36),.25,.035,c,12,5,rot=(90,180,0),arc=.5)
        for s in(-1,1): m.poly([(-.06,0),(.06,0),(0,.12)],.03,c,pos=(s*.25,0,.35),rot=(0,s*-18,0))
    def maul(m, c, d):
        m.cyl((0,0,.75),.03,.035,1.5,d,6); m.cyl((0,0,1.42),.05,.05,.34,c,6); m.ring((0,0,1.36),.26,.05,c,12,5,rot=(90,0,0),arc=.5)
        for s in(-1,1): m.poly([(-.08,0),(.08,0),(0,.17)],.05,c,pos=(s*.26,0,1.34),rot=(0,180+s*18,0))
    F["cannonball"] = (ball,(62,0,25)); F["anchor"] = (anchor,(80,0,25)); F["anchor_maul"] = (maul,g["LONG"])

def chars(C, g):
    import math
    empty, M = g["empty"], g["M"]
    A, B, S = "#7a3f5e", "#a86a86", "#ecd2c8"
    def arm(m, h, r, lean):
        pts = []
        for i in range(9):
            k = i/8; pts.append((lean*math.sin(k*2.6)*.8*k, -.9*k*k*(1 if k<.75 else .65), h*k))
        for i in range(8):
            a, b = pts[i], pts[i+1]; k = i/8
            m.ball(((a[0]+b[0])/2,(a[1]+b[1])/2,(a[2]+b[2])/2), r*(1-.72*k), A if i%2 else "#86486a", (1,1,1.5), 1, .03)
            if i > 1:
                for s in(-1,1): m.ball((a[0]+s*r*.45*(1-.7*k), a[1]-r*.85*(1-.7*k), a[2]), r*.26*(1-.55*k), S, (1,.5,1), 1)
        return pts[-1]
    def tentacle():
        root = empty("root"); m = M(); tip = arm(m, 3.4, .42, .5); m.ball((tip[0],tip[1]-.1,tip[2]-.05), .19, B, (1,1.3,.8), 1, .04)
        m.obj("body", root, (0,0,-.5)); return root
    def ninefingers():
        root = empty("root"); m = M()
        m.ball((0,.25,1.5), 1.45, A, (1,1.05,1.25), 2, .05); m.ball((0,.9,2.9), 1.0, "#86486a", (.9,1,1.15), 2, .05); m.ball((0,-.35,.5), 1.55, B, (1.1,1,.55), 2, .05)
        for i in range(7): a = i*.9; m.ball((math.cos(a)*1.0, .5+math.sin(a)*.8, 2.5+.2*(i%3)), .17, "#c88aa2", (1,1,.5), 1, .06)
        bo = m.obj("body", root, (0,0,-.2)); h = M()
        for s in(-1,1): h.ball((s*.72,-.1,.0), .4, "#e8c23a", (1,.7,1), 2); h.box((s*.72,-.37,.0), (.42,.06,.13), "#15110f"); h.ball((s*.72,.02,.24), .44, A, (1.1,.95,.5), 1, .03)
        h.obj("head", bo, (0,-1.05,1.55))
        for i,(x,y,t) in enumerate(((-1.7,-.6,.5),(1.7,-.6,-.5),(-1.3,1.0,.4),(1.3,1.0,-.4))):
            l = M(); arm(l, 2.2, .3, t); l.obj(f"leg{i}", root, (x,y,-.5))
        return root
    C["tentacle"] = tentacle; C["ninefingers"] = ninefingers
