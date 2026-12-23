"""Things that Snibs and the badly buried carry about: a toasting fork, a bedpost and a warming pan."""
def items(F, g):
    L = g["LONG"]
    def toasting_fork(m, c, d):
        m.cyl((0, 0, -.42), .028, .024, .24, d, 7, base=True); m.ring((0, 0, -.45), .030, .008, c, 8, 4, (90, 0, 0)); m.cyl((0, 0, -.18), .013, .013, .52, c, 6, base=True, tex="metal")
        for z in (-.02, .05): m.ring((0, 0, z), .020, .007, c, 8, 4)
        m.box((0, 0, .345), (.150, .020, .022), c, tex="metal")
        for x in (-.066, 0, .066): m.cyl((x, 0, .345), .010, .001, .24, c, 5, base=True, tex="metal")
    F["toasting_fork"] = (toasting_fork, L)
    def bedpost(m, c, d):
        m.lathe([(.024, -.40), (.030, -.36), (.026, -.20), (.034, -.14), (.050, -.10), (.034, -.05), (.040, .10), (.058, .26), (.066, .34), (.044, .40), (.060, .44), (.056, .50), (.030, .52)], d, 9, tex="grain")
        m.ball((0, 0, .585), .078, c, sub=2, tex="metal"); m.cyl((0, 0, .505), .040, .048, .03, c, 9, base=True, tex="metal"); m.box((0, -.052, .20), (.030, .030, .10), "#4a2c18")
    F["bedpost"] = (bedpost, L)
    def warming_pan(m, c, d):
        W = [(.0, .030), (.12, .036), (.21, .018), (.245, -.004), (.240, -.030), (.17, -.050), (.0, -.056)]
        m.lathe([(r, z) for r, z in W], c, 16, rot=(90, 0, 0), tex="metal"); m.ring((0, 0, 0), .240, .012, c, 16, 4, (90, 0, 0), tex="metal")
        import math
        for k in range(8): a = math.tau*k/8; m.ball((math.cos(a)*.15, -.040, math.sin(a)*.15), .014, "#2a1c16", (1, .5, 1), 0)
        for k in range(5): a = math.tau*k/5; m.ball((math.cos(a)*.065, -.045, math.sin(a)*.065), .012, "#2a1c16", (1, .5, 1), 0)
        m.cyl((0, 0, -.62), .022, .020, .40, d, 7, base=True, tex="grain"); m.ring((0, 0, -.63), .026, .008, c, 8, 4, (90, 0, 0))
    F["warming_pan"] = (warming_pan, F["shield"][1])
    import math
    from mathutils import Vector
    shade, V, INKY = g["shade"], (75, 20, 25), "#1a1418"
    def ring(x, z, h, t, n=10): return [Vector((x, math.cos(math.tau*(i+.5)/n)*t, z+math.sin(math.tau*(i+.5)/n)*h)) for i in range(n)]
    def body(m, c, rows, belly=1.35): m.loft([ring(*r) for r in rows], lambda k, i: shade(c, belly) if 5 <= i <= 9 and 6 <= i+1 <= 9 else (shade(c, .88) if 1 <= i <= 3 else c), tex="scales")
    def tail(m, c, x, z=0, s=1.0, k=.8): m.poly([(x-.04, z), (x+.20*s, z+.21*s), (x+.13*s, z), (x+.20*s, z-.21*s)], .035, shade(c, k))
    def fin(m, c, pts, k=.75): m.poly(pts, .030, shade(c, k))
    def eye(m, x, z, y=-.10, r=.040, sleepy=False):
        m.ball((x, y, z), r, "#f6eed8", (1, .5, 1), 1); (m.box((x, y-.018, z-.005), (r*1.7, .012, .012), INKY) if sleepy else m.ball((x-.006, y-.018, z), r*.55, INKY, (1, .5, 1), 1))
    def stripe(m, c, x, z, h, t, w=.030): m.loft([ring(x-w, z, h*1.02, t*1.03), ring(x+w, z, h*1.02, t*1.03)], c, caps=(False, False), ghost=True)
    def sliver(m, c, d):
        for x, z, y in ((-.04, .17, .03), (.08, .0, -.02), (-.06, -.17, .03)): m.loft([[p+Vector((x, y, z)) for p in ring(*r, n=8)] for r in ((-.40, 0, .012, .012), (-.26, 0, .055, .035), (.0, 0, .062, .040), (.24, 0, .030, .020), (.32, 0, .012, .010))], lambda k, i: shade(c, 1.35) if i >= 4 else c, tex="metal"); m.poly([(x+.30, z), (x+.44, z+.08), (x+.40, z), (x+.44, z-.08)], .02, shade(c, .8)); m.ball((x-.29, y-.034, z+.012), .016, INKY, sub=0)
    def buttonfish(m, c, d):
        m.cyl((-.06, 0, 0), .31, .31, .13, c, 18, (90, 0, 0), tex="scales"); m.ring((-.06, -.07, 0), .27, .030, shade(c, 1.25), 18, 5, (90, 0, 0)); tail(m, c, .24, 0, 1.0); fin(m, c, [(-.14, .29), (.08, .29), (.06, .42)]); fin(m, c, [(-.14, -.29), (.08, -.29), (.06, -.42)])
        [m.ball((x-.03, -.072, z), .036, INKY, (1, .3, 1), 1) for x in (-.07, .07) for z in (-.07, .07)]; eye(m, -.26, .06, -.085, .036)
    def copperside(m, c, d):
        body(m, c, ((-.50, -.02, .03, .03), (-.40, .0, .11, .08), (-.18, .02, .18, .12), (.08, .01, .16, .11), (.28, .0, .08, .055), (.36, .0, .06, .03))); cu = g["dye"]("#d8803a", "metal") if "dye" in g else "#d8803a"; m.box((-.06, -.118, .01), (.50, .012, .085), cu); [m.ball((-.27+.105*k, -.126, .01), .014, shade("#d8803a", 1.4), (1, .5, 1), 0) for k in range(5)]; tail(m, c, .34, 0, 1.05); fin(m, c, [(-.12, .17), (.12, .15), (.10, .30)]); fin(m, c, [(-.04, -.14), (.12, -.12), (.10, -.24)]); eye(m, -.38, .035, -.075, .032)
    def barrelfish(m, c, d):
        body(m, c, ((-.42, 0, .17, .14), (-.40, 0, .20, .16), (-.20, 0, .27, .21), (.0, 0, .29, .22), (.20, 0, .26, .20), (.34, 0, .19, .15), (.36, 0, .15, .12))); [stripe(m, "#4a4650", x, 0, h, t, .022) for x, h, t in ((-.26, .255, .20), (.0, .29, .22), (.25, .245, .19))]; tail(m, c, .36, 0, 1.0); fin(m, c, [(-.10, .28), (.10, .28), (.10, .38)]); eye(m, -.33, .07, -.155, .040); m.ball((-.43, 0, -.05), .05, INKY, (.4, 1, .7), 1)
    def grinner(m, c, d):
        body(m, c, ((-.56, .02, .06, .05), (-.44, .02, .16, .12), (-.20, .03, .20, .14), (.10, .03, .15, .11), (.36, .03, .07, .05), (.44, .04, .04, .03))); fin(m, c, [(-.14, .20), (.10, .16), (.10, .44)]); m.poly([(.40, .04), (.62, .34), (.52, .05), (.58, -.12)], .035, shade(c, .8)); fin(m, c, [(-.16, -.12), (.02, -.12), (.06, -.32)])
        m.poly([(-.55, .02), (-.44, -.04), (-.30, -.05), (-.17, .03), (-.28, -.12), (-.44, -.13)], .27, INKY); [m.poly([(x-.025, z), (x+.025, z), (x, z-.055)], .285, "#fffaf0") for x, z in ((-.47, -.020), (-.41, -.037), (-.35, -.040), (-.29, -.037), (-.235, -.012))]; eye(m, -.36, .09, -.130, .036); m.box((-.36, -.142, .125), (.09, .02, .018), shade(c, .6), (0, -18, 0))
    def eel(m, c, d):
        P = [(-.44+.045*k, .20*math.sin(k*.62), .052 if k < 14 else .052-.010*(k-13)) for k in range(18)]; m.loft([[Vector((x+math.sin(math.tau*(i+.5)/8)*0, math.cos(math.tau*(i+.5)/8)*r, z+math.sin(math.tau*(i+.5)/8)*r*1.35)) for i in range(8)] for x, z, r in P], lambda k, i: shade(c, 1.4) if i >= 5 else c, tex="flat"); m.ball((-.46, 0, .0), .075, c, (1.2, .85, .9), 1); eye(m, -.48, .03, -.055, .022)
    def whiskerfish(m, c, d):
        body(m, c, ((-.46, -.03, .07, .12), (-.36, -.01, .15, .17), (-.14, .02, .17, .14), (.12, .02, .11, .09), (.34, .01, .06, .04))); tail(m, c, .32, 0, .9); fin(m, c, [(-.16, .17), (.04, .15), (-.02, .32)]); [m.loft([[Vector((-.44-.13*t*abs(a), -.09+s*.03, -.05+a*t*.22-.05*t*t+q)) for s, q in ((-1, -.006), (1, -.006), (0, .010))] for t in (0, .5, 1, 1.4)], "#2a221c") for a in (1.0, .35, -.5, -1.1)]; eye(m, -.35, .06, -.150, .028)
    def rayfish(m, c, d, n=14):
        [m.poly([(-.05+math.cos(a-.13)*.27, math.sin(a-.13)*.27), (-.05+math.cos(a+.13)*.27, math.sin(a+.13)*.27), (-.05+math.cos(a)*.43, math.sin(a)*.43)], .030, shade(c, .85)) for a in [math.tau*k/n for k in range(n)]]; m.ball((-.05, 0, 0), .28, c, (1, .42, 1), 2, tex="scales"); eye(m, -.20, .07, -.100, .036); m.ball((-.27, -.06, -.06), .035, INKY, (.8, .5, .6), 1); tail(m, c, .28, 0, .8)
    def crescent(m, c, d):
        A = [58, 72, 95, 120, 150, 180, 210, 240, 265, 288, 302]; w = [.012, .045, .085, .115, .135, .140, .135, .115, .085, .045, .012]
        m.loft([[Vector(((.29+math.cos(math.tau*(i+.5)/10)*r)*math.cos(math.radians(a))+.06, math.sin(math.tau*(i+.5)/10)*r*.62, (.29+math.cos(math.tau*(i+.5)/10)*r)*math.sin(math.radians(a)))) for i in range(10)] for a, r in zip(A, w)], c, tex="scales")
        eye(m, -.20, .11, -.095, .036); [m.ball((-.23+.03*k, -.088, -.07-.075*k), .018, shade(c, .7), (1, .4, 1), 0) for k in range(3)]; [m.poly([(.20, z*.26), (.40, z*.36), (.30, z*.20)][::z], .03, shade(c, .8)) for z in (1, -1)]
    def snowfin(m, c, d):
        body(m, c, ((-.44, 0, .03, .03), (-.34, 0, .11, .08), (-.12, .01, .17, .11), (.12, .0, .13, .09), (.32, 0, .05, .04))); IC = "#e6f6ff"; [m.poly([(x-.03, .13), (x+.03, .13), (x+.05, .13+h)], .035, IC) for x, h in ((-.22, .14), (-.13, .22), (-.03, .27), (.07, .22), (.16, .14))]; [m.poly([(x-.03, -.11), (x+.03, -.11), (x+.05, -.11-h)], .035, IC) for x, h in ((-.08, .14), (.02, .18), (.11, .12))]; m.poly([(.30, .0), (.50, .20), (.42, .06), (.52, .0), (.42, -.06), (.50, -.20)], .035, IC); eye(m, -.33, .03, -.075, .030)
    def longfish(m, c, d, plates=False, jaw=0.0):
        body(m, c, ((-.60, -.02, .025, .03), (-.46, -.01, .055+jaw, .05+jaw*.5), (-.28, .0, .105, .08), (.0, .01, .115, .085), (.26, .0, .07, .05), (.42, .01, .035, .025))); tail(m, c, .40, .01, .9); fin(m, c, [(.10, .09), (.28, .07), (.26, .21)]); fin(m, c, [(.06, -.09), (.22, -.07), (.20, -.19)]); eye(m, -.36, .035, -.075, .026)
        if plates: [m.poly([(-.26+.085*k, .10-.004*k*k), (-.19+.085*k, .10-.004*k*k), (-.21+.085*k, .165-.005*k*k)], .05, shade(c, 1.5)) for k in range(7)]; [m.box((-.50, -.02, -.06), (.010, .010, .09), INKY, (0, a, 0)) for a in (12, -14)]
        else: [m.poly([(-.55+.035*k, -.022), (-.525+.035*k, -.022), (-.538+.035*k, -.055)], .085, "#fffaf0") for k in range(4)]; [m.ball((-.18+.12*k, -.080, .03*(-1)**k), .022, shade(c, 1.5), (1.4, .3, .8), 0) for k in range(4)]
    def pike(m, c, d): longfish(m, c, d)
    def sturgeon(m, c, d): longfish(m, c, d, True)
    def spotted(m, c, d): body(m, c, ((-.46, 0, .03, .03), (-.36, 0, .10, .075), (-.14, .01, .16, .11), (.12, .0, .13, .09), (.32, 0, .05, .04))); tail(m, c, .30, 0, .95); fin(m, c, [(-.12, .15), (.10, .13), (.08, .26)]); eye(m, -.35, .03, -.070, .030); [m.ball((x, -.100+.10*abs(x+.05)**1.6, z), .020, "#a8402c" if k % 3 == 0 else shade(c, .5), (1, .35, 1), 0) for k, (x, z) in enumerate(((-.22, .07), (-.12, .10), (-.14, .0), (-.02, .06), (.02, -.03), (.10, .06), (.17, .01), (-.24, -.02)))]
    def slim(m, c, d): body(m, c, ((-.48, 0, .02, .02), (-.36, 0, .075, .055), (-.12, .0, .115, .08), (.14, .0, .09, .06), (.34, 0, .035, .03)), 1.6); tail(m, c, .32, 0, .85); fin(m, c, [(-.02, .10), (.10, .09), (.08, .19)]); eye(m, -.36, .02, -.055, .026)
    def carp(m, c, d): body(m, c, ((-.44, -.03, .05, .05), (-.34, .0, .15, .11), (-.12, .03, .23, .14), (.12, .02, .18, .11), (.32, .0, .07, .045))); tail(m, c, .30, 0, 1.05); m.poly([(-.18, .24), (-.12, .36), (.14, .30), (.20, .15)], .03, shade(c, .75)); [m.ball((-.18+.10*(k % 4), -.135+.020*(k % 4), .10-.10*(k//4)), .045, shade(c, 1.35), (1, .22, 1), 1) for k in range(8)]; eye(m, -.33, .05, -.105, .030); [m.box((-.45, -.03, -.10), (.010, .010, .09), INKY, (0, a, 0)) for a in (20, -8)]
    def bluefin(m, c, d): body(m, c, ((-.54, .0, .03, .03), (-.42, .0, .12, .09), (-.14, .0, .20, .14), (.12, .0, .14, .10), (.36, .0, .03, .03)), 1.9); m.poly([(.34, 0), (.54, .32), (.44, 0), (.54, -.32)], .035, shade(c, .7)); m.poly([(-.12, .18), (.02, .17), (.10, .40)], .03, shade(c, .7)); m.poly([(-.06, -.17), (.06, -.15), (.14, -.36)], .03, shade(c, .7)); [m.poly([(.14+.055*k, z*(.12-.018*k)), (.18+.055*k, z*(.11-.018*k)), (.19+.055*k, z*(.17-.018*k))][::z], .03, "#e8c04a") for k in range(4) for z in (1, -1)]; eye(m, -.42, .03, -.085, .028)
    def dozer(m, c, d): body(m, c, ((-.42, .0, .08, .08), (-.32, .0, .17, .13), (-.08, .02, .22, .15), (.16, .01, .14, .10), (.32, .0, .05, .04))); tail(m, c, .30, 0, .95); fin(m, c, [(-.04, .21), (.14, .16), (.12, .30)]); eye(m, -.28, .05, -.125, .042, True); m.loft([ring(-.34, .16, .02, .10), ring(-.24, .20, .02, .11)], "#c8485a") if 0 else None; m.poly([(-.38, .15), (-.14, .22), (-.10, .34), (.02, .30), (-.02, .38), (-.18, .42)], .16, "#c8485a"); m.box((-.26, 0, .185), (.27, .21, .045), "#f6ecd8", (0, -15, 0)); m.ball((.03, 0, .30), .045, "#f6ecd8", sub=1)
    for n_, f_ in dict(sliver=sliver, buttonfish=buttonfish, copperside=copperside, barrelfish=barrelfish, grinner=grinner, eel=eel, whiskerfish=whiskerfish, rayfish=rayfish, crescent=crescent, snowfin=snowfin, pike=pike, sturgeon=sturgeon, trout=spotted, herring=slim, carp=carp, bluefin=bluefin, dozer=dozer).items(): F[n_] = (f_, V)
    def mudling(m, c, d):
        for s_, (x, y) in ((1, (-.10, .10)), (-1, (.12, -.14))):
            for i in range(6): a = i*.52; m.ball((x+math.cos(a)*.18*s_, y+math.sin(a)*.18, 0), .092-.010*i, shade(c, 1.12-.10*(i % 2)), (1, 1, .9), 1)
            hx, hy = x+.18*s_, y; [m.loft([[Vector((hx+(.05*t+q)*s_, hy-.20*t-dx*t*.12, z)) for q, z in ((-.008, 0), (.008, 0), (0, .014))] for t in (0, .5, 1)], shade(c, .7)) for dx in (-1, 0, 1)]; m.ball((hx+.05*s_, hy-.02, .07), .020, INKY, sub=0)
    F["mudling"] = (mudling, F["shrimp"][1])
    def bellclaw(m, c, d):
        F["lobster"][0](m, c, d)
        for x in (-1, 1): m.lathe([(.02, .0), (.07, -.02), (.09, -.10), (.13, -.17), (.12, -.17)], shade(c, 1.2), 10, pos=(x*.30, -.38, 0), rot=(-90, 0, x*12)); m.ball((x*.33, -.555, 0), .035, "#e8c04a", sub=1)
        for x in (-1, 1): m.loft([[Vector((x*(.04+.10*t)+q, -.20-.34*t, .05+z)) for q, z in ((-.008, 0), (.008, 0), (0, .014))] for t in (0, .5, 1)], shade(c, .7))
    F["bellclaw"] = (bellclaw, F["lobster"][1])
    def worms(m, c, d):
        for k, (x, y, a, q) in enumerate(((-.12, .12, .3, c), (.14, .06, 2.2, shade(c, 1.2)), (-.02, -.15, 4.0, shade(c, .85)), (.20, -.20, 5.2, c))): P = [(x+math.cos(a)*(t-.5)*.55-math.sin(a)*.07*math.sin(t*9), y+math.sin(a)*(t-.5)*.55+math.cos(a)*.07*math.sin(t*9)) for t in [j/9 for j in range(10)]]; m.loft([[Vector((px+math.cos(math.tau*i/6)*r, py+math.sin(math.tau*i/6)*r, .03*k+math.sin(math.tau*i/6)*r*.6)) for i in range(6)] for (px, py), r in zip(P, (.012, .036, .040, .044, .044, .042, .040, .038, .034, .012))], lambda j, i, q=q: shade(q, 1.35) if j in (3, 4) else q) if 0 else [m.ball((px, py, .03*k), r, shade(q, 1.35) if j in (3, 4) else q, (1, 1, .9), 1) for j, ((px, py), r) in enumerate(zip(P, (.030, .036, .042, .048, .048, .044, .042, .040, .036, .030)))]
    F["worms"] = (worms, (30, 0, 20))
    def knot(m, c, d):
        rope = "#e8d8b0"; m.ring((0, 0, .10), .27, .024, rope, 22, 5, (90, 0, 0)); m.ring((-.055, -.02, -.24), .080, .026, rope, 12, 5, (90, 20, 0)); m.ring((.055, .02, -.24), .080, .026, rope, 12, 5, (90, -20, 0)); m.ball((0, -.04, -.21), .055, rope, (1, .8, .8), 1); [m.loft([[Vector((x*.5+math.cos(a)*.022, math.sin(a)*.022, -.26)) for a in (0, 2.1, 4.2)], [Vector((x+math.cos(a)*.020, math.sin(a)*.020, -.46)) for a in (0, 2.1, 4.2)]], rope) for x in (-.09, .09)]; m.lathe([(.0, .0), (.062, .012), (.056, .035), (.0, .04)], "#b8402f", 10, pos=(0, -.06, -.21), rot=(90, 0, 0))
    F["knot"] = (knot, F["amulet"][1])
