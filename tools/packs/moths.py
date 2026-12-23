"""The Moth Market: stalls in dark cloth hung with stolen light, and the sign that says that there is nothing here."""
import math
def items(F, g):
    def heap(m, c, d):
        m.lathe([(.26, 0), (.22, .07), (.12, .16), (.01, .22)], c, 10)
        for i in range(7): a = i*1.9; m.ball((math.cos(a)*.17, math.sin(a)*.17, .05+.02*(i % 3)), .035, d if i % 2 else c)
        for s in (-1, 1): m.poly([(0, 0), (.16*s, .05), (.15*s, .15), (.03*s, .11)], .012, d, "y", (.04, -.06, .19), (30, 0, 14))
    F["moth_heap"] = (heap, (34, 0, 20))
def props(P, g):
    WO = "#5f4632"; DW = "#46332a"; NIGHT = "#2f2a58"; STAR = "#e8d8ff"; IR = "#5a5c60"; LIT = ("#ffc23a", "#ff8a2e", "#9a6cff", "#3cc8b4", "#ff5a48")
    def lamp(m, x, y, z, c, s=1.0): m.box((x, y, z+.16*s), (.02, .02, .14*s), IR); m.lathe([(.045*s, -.15*s), (.1*s, -.1*s), (.12*s, 0), (.08*s, .08*s), (.03*s, .1*s)], c, 7, pos=(x, y, z), mat="flame")
    def stall(m, goods, c):
        m.box((0, 0, .42), (1.7, .8, .84), WO); m.box((0, -.42, .5), (1.74, .03, .6), NIGHT); [m.poly([(math.cos(a)*r, math.sin(a)*r) for a, r in ((math.pi/2+k*math.pi/5, .11 if k % 2 == 0 else .045) for k in range(10))], .02, STAR, "y", (x, -.44, .5)) for x in (-.5, 0, .5)]
        m.box((0, 0, .88), (1.82, .95, .07), DW)
        for x in (-.86, .86):
            for y in (-.42, .42): m.box((x, y, 1.15), (.06, .06, 2.3), DW)
        for i in range(6): m.box((-.79+i*.316, 0, 2.34), (.317, 1.4, .06), NIGHT if i % 2 else "#4a3f7c", (13, 0, 0))
        for i in range(6): m.poly([(-.158, 0), (.158, 0), (0, -.2)], .02, c if i % 2 else STAR, "y", (-.79+i*.316, -.68, 2.17))
        for i, x in enumerate((-.6, 0, .6)): lamp(m, x, -.55, 1.86, LIT[i % 5])
        goods(m)
    def cloth(m):
        for i in range(4): m.box((-.62+i*.2, .05, .95+.0*i), (.17, .5, .07+.02*(i % 2)), ("#3b3568", "#8a7ac0", "#efe4b0", "#574271")[i])
        m.box((.5, .05, 1.2), (.05, .05, .55), DW); m.poly([(-.26, 0), (.26, 0), (.2, .5), (-.2, .5)], .16, "#3b3568", "y", (.5, .05, .93))
    def jars(m):
        for i in range(8):
            x = -.66+(i % 4)*.44; y = -.18+(i//4)*.36; m.lathe([(.08, .92), (.1, .96), (.1, 1.14), (.06, 1.2), (.065, 1.24)], LIT[i % 5], 8, pos=(x, y, 0), mat="flame"); m.cyl((x, y, 1.23), .07, .07, .03, DW, 8, base=True)
    def buns(m):
        for i in range(8): x = -.62+(i % 4)*.42; y = -.18+(i//4)*.36; m.ball((x, y, .98), .12, "#c98d48", (1.1, 1.1, .7), 1); m.ball((x, y, 1.05), .055, "#fff0d8", (1.2, 1.2, .5), 1)
        m.cyl((.72, .2, .92), .1, .12, .22, IR, 9, base=True)
    P["mo_stall_silk"] = lambda m: stall(m, cloth, "#8a7ac0"); P["mo_stall_light"] = lambda m: stall(m, jars, "#ffae34"); P["mo_stall_bun"] = lambda m: stall(m, buns, "#c98d48")
    def tent(m):
        m.lathe([(.98, 0), (.94, 1.2), (1.1, 1.24), (.5, 1.9), (.06, 2.7), (.02, 2.75)], ["#574271", "#3b3568", "#574271", "#3b3568", "#574271", "#574271"], 8, rot=(0, 0, 22.5)); m.poly([(-.36, 0), (.36, 0), (.3, 1.1), (-.3, 1.1)], .04, "#1a1424", "y", (0, -.9, 0)); [m.poly([(0, 0), (.2*s, 0), (.36*s, 1.12), (0, 1.12)], .03, "#8a7ac0", "y", (.18*s, -.94, 0)) for s in (-1, 1)]
        m.ball((0, 0, 2.82), .1, "#ffcf5a", mat="flame"); [m.poly([(math.cos(a)*r, math.sin(a)*r) for a, r in ((math.pi/2+k*math.pi/5, .13 if k % 2 == 0 else .05) for k in range(10))], .02, STAR, "y", (x, -.97, 1.3)) for x in (-.5, .5)]; lamp(m, 0, -1.05, 1.36, "#c9a8ff", 1.2)
    P["mo_tent"] = tent
    def strings(m):
        poles = [(-5.4, 3.6), (0, 4.4), (5.4, 3.6), (5.6, -3.4), (0, -4.2), (-5.6, -3.4)]; H = 3.1; k = 0
        for x, y in poles: m.cyl((x, y, 0), .06, .045, H, DW, 6, base=True); m.ball((x, y, H+.05), .09, "#ffcf5a", mat="flame")
        m.cyl((0, 0, 0), .09, .06, 3.9, DW, 7, base=True); m.ball((0, 0, 4.0), .16, "#efe4b0", mat="flame"); m.cyl((0, 0, 0), .5, .44, .22, "#66635d", 9, base=True)
        for (x0, y0, z0), (x1, y1, z1) in [((0, 0, 3.85), (x, y, H)) for x, y in poles]+[((*poles[i], H), (*poles[(i+1) % 6], H)) for i in range(6)]:
            L = math.hypot(x1-x0, y1-y0); n = max(4, round(L/.85)); ang = math.degrees(math.atan2(y1-y0, x1-x0)); prev = None
            for i in range(n+1):
                t = i/n; p = (x0+(x1-x0)*t, y0+(y1-y0)*t, z0+(z1-z0)*t-4*t*(1-t)*L*.07)
                if prev: d = math.dist(p, prev); m.box(tuple((p[a]+prev[a])/2 for a in range(3)), (d+.02, .016, .016), "#241c30", (0, -math.degrees(math.asin((p[2]-prev[2])/d)), ang))
                if 0 < i < n: lamp(m, p[0], p[1], p[2]-.22, LIT[k % 5], .9); k += 1
                prev = p
    P["mo_strings"] = strings
    def sign(m): m.box((0, 0, .55), (.09, .09, 1.1), DW); m.box((0, -.04, 1.2), (1.1, .07, .5), "#8a6038", (0, 3, 0)); m.box((0, -.08, 1.26), (.84, .02, .07), "#2f2138", (0, 3, 0)); m.box((-.1, -.08, 1.12), (.5, .02, .05), "#2f2138", (0, 3, 0))
    P["mo_sign"] = sign
    def barrel(m): P["barrel"](m); m.box((0, 0, 1.0), (.5, .4, .04), "#574271", (0, 0, 14)); m.box((.05, -.05, 1.03), (.16, .22, .03), "#efe4b0", (0, 0, 30))
    P["mo_barrel"] = barrel
    def dew(m):
        for i in range(9):
            a = i*40+7; r = .1+.13*(i % 3); x, y = math.cos(math.radians(a))*r, math.sin(math.radians(a))*r; h = .2+.06*(i % 3)
            m.box((x, y, h/2), (.035, .012, h), ("#6f9a4a", "#84ad56")[i % 2], (14*math.sin(a), 14*math.cos(a), a), top=.25); m.ball((x*1.25, y*1.25, h*.86), .028, "#e8fbff", mat="flame")
        m.ball((0, 0, .3), .05, "#e8a0c8", (1, 1, .8), 1); m.cyl((0, 0, 0), .012, .012, .28, "#6f9a4a", 4, base=True)
    P["mo_dew"] = dew
