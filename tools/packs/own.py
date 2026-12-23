"""What Hearthmoor has where another game would have a stall with a striped awning, a log to walk along and a stone slab. All face -y."""
import math
def props(P, g):
    WO, DW, ST, DS, IRON = g["WOOD"], g["DWOOD"], g["STONE"], g["DSTONE"], g["IRON"]; shade, mix, dye = g["shade"], g["mix"], g["dye"]; oval = g["oval"]
    GOLD = "#d8b04a"; IR = "#34343c"; WAX = "#efe2bc"; COPPER = "#b8683a"; CREAM = "#f0e4c8"; INK = "#2a1a2e"
    def patchwork(m, cols, w, y0, z0, y1, z1, sag=.10, nx=6, ny=3, frill=True):
        """A canopy sewn out of whatever there was. It goes from the front edge to the back edge, and hangs a little in the middle."""
        P_ = lambda i, j: (-w/2+w*i/nx, y0+(y1-y0)*j/ny, z0+(z1-z0)*j/ny-sag*math.sin(math.pi*i/nx)*(.45+.55*math.sin(math.pi*j/ny)))
        for i in range(nx):
            for j in range(ny):
                a, b, c, d = P_(i, j), P_(i+1, j), P_(i+1, j+1), P_(i, j+1); col = cols[(i*2+j*3+(i*j) % 2) % len(cols)]
                m._add([a, b, c, d], [(0, 1, 2, 3)], col, tex="cloth"); m._add([(p[0], p[1], p[2]-.025) for p in (a, b, c, d)], [(3, 2, 1, 0)], shade(col, .55), tex="cloth")
                for q in range(2):      # stitches: flat, and only on top
                    t = (q+.3)/2; e = t+.22; L = lambda u, v, t_: tuple(u[k_]+(v[k_]-u[k_])*t_ for k_ in range(3)); g0, g1 = L(a, b, t), L(a, b, e); m._add([(g0[0], g0[1]+.010, g0[2]+.010), (g1[0], g1[1]+.010, g1[2]+.010), (g1[0], g1[1]+.028, g1[2]+.013), (g0[0], g0[1]+.028, g0[2]+.013)], [(0, 1, 2, 3)], CREAM); g0, g1 = L(a, d, t), L(a, d, e); m._add([(g0[0]+.010, g0[1], g0[2]+.010), (g0[0]+.028, g0[1], g0[2]+.010), (g1[0]+.028, g1[1], g1[2]+.010), (g1[0]+.010, g1[1], g1[2]+.010)], [(0, 1, 2, 3)], CREAM)
        if frill:
            for i in range(nx*2): x = -w/2+w*(i+.5)/(nx*2); z = z0-sag*.45*math.sin(math.pi*(i+.5)/(nx*2)); m.poly([(-w/nx/4, 0), (-w/nx/5, -.15), (0, -.20), (w/nx/5, -.15), (w/nx/4, 0)], .02, cols[(i*2+1) % len(cols)], pos=(x, y0-.01, z))
    def wheel(m, x, y, r, col=DW, n=8):
        m.ring((x, y, r), r-.05, .05, col, 16, 5, (90, 0, 0)); m.cyl((x, y, r), .09, .09, .16, IR, 8, (90, 0, 0)); [m.box((x+math.cos(a)*r*.45, y, r+math.sin(a)*r*.45), (r*.85, .05, .05), shade(col, 1.15), (0, -math.degrees(a), 0)) for a in [math.tau*k/n for k in range(n)]]
    def lantern(m, x, y, z): m.cyl((x, y, z+.13), .075, .02, .07, IR, 6, base=True); m.cyl((x, y, z-.09), .055, .065, .21, "#ffcf70", 6, base=True, mat="glow"); m.cyl((x, y, z-.12), .075, .07, .035, IR, 6, base=True)
    def candle(m, x, y, z, h, r=.04): m.cyl((x, y, z), r, r*.88, h, WAX, 6, base=True); m.box((x, y, z+h+.035), (r*.95, r*.95, r*2.2), "#ffb040", (0, 0, 45), top=.15, mat="glow")
    # ---------------------------------------------------------------- the market
    def bakery(m):
        """A bread wagon. The oven is on the back, and it has never quite stopped."""
        [wheel(m, x, y, .34) for x in (-.62, .62) for y in (-.40, .42)]; m.box((0, 0, .46), (1.78, .74, .12), DW); m.box((0, .06, .80), (1.74, .66, .58), "#c08a4a"); [m.box((x, -.285, .80), (.03, .02, .56), DW) for x in (-.58, 0, .58)]; m.box((0, -.02, 1.11), (1.86, .86, .06), WO)
        for x, y, z, s, k, c in ((-.66, -.24, 1.24, .15, (1.7, 1, .85), "#c98d48"), (-.28, -.26, 1.23, .14, (1.6, 1, .85), "#d8a058"), (.08, -.24, 1.24, .15, (1, 1, .9), "#b57a38"), (-.52, .06, 1.24, .15, (1, 1, .9), "#e0b070"), (-.16, .06, 1.24, .15, (1.6, 1, .85), "#c98d48")): m.ball((x, y, z), s, c, k, 2, .02); [m.box((x+dx*s*k[0], y-.01, z+s*k[2]*(.93-abs(dx)*.28)), (.022, s*.9, .012), shade(c, 1.3), (0, dx*50, 24)) for dx in (-.4, 0, .4)]
        m.lathe([(.12, 0), (.17, .22), (.18, .26), (.15, .25)], "#b59c69", 10, pos=(.42, -.24, 1.14)); [m.cyl((.42+math.cos(a)*.07, -.24+math.sin(a)*.07, 1.20), .035, .03, .52, "#d8a058", 6, (8*math.sin(a), 10*math.cos(a), 0), base=True) for a in (0, 1.3, 2.6, 3.9, 5.1)]
        m.box((.62, .16, 1.38), (.46, .42, .50), "#96503c"); m.cyl((.62, .16, 1.62), .22, .22, .44, "#96503c", 12, (90, 0, 0)); m.box((.62, -.06, 1.36), (.22, .04, .22), "#ff8a30", mat="glow"); m.cyl((.70, .24, 1.74), .07, .06, .86, IR, 8, base=True); m.cyl((.70, .24, 2.58), .11, .05, .09, IR, 8, base=True)
        [m.box((x, y, 1.62), (.06, .06, 1.05 if y < 0 else 1.25), DW) for x in (-.86, .86) for y in (-.40, .40)]; patchwork(m, ("#e0c890", "#c8843c", "#f0e4c8", "#a85a34"), 2.0, -.60, 2.12, .46, 2.42)
        m.ball((-.15, -.62, 2.36), .20, "#d8a058", (1.7, .7, .8), 2); [m.box((-.15+dx, -.76, 2.40), (.03, .03, .20), "#f0c888", (0, 26, 0)) for dx in (-.16, 0, .16)]
    P["stall_bakery"] = bakery
    def cloth(m):
        """Patch and Thread. Everything in the town that is held together was held together here."""
        m.box((0, .10, .40), (1.74, .66, .80), "#6a4a7a"); [m.box((x, -.24, .40), (.03, .02, .74), CREAM) for x in (-.58, 0, .58)]; m.box((0, -.02, .83), (1.86, .92, .07), WO)
        for i, (x, c) in enumerate(((-.66, "#c84a5a"), (-.38, "#3f8f98"), (-.10, "#d8b04a"), (.18, "#7a5ab0"), (.46, "#5a8a4a"))): m.cyl((x, .08, 1.0-.02*(i % 2)), .115, .115, .62, c, 12, (90, 0, 0)); m.cyl((x, -.24, 1.0-.02*(i % 2)), .05, .05, .02, CREAM, 8, (90, 0, 0)); m.box((x+.09, -.36, .82), (.17, .08, .30), shade(c, .94), (12, 0, 0))
        [m.box((x, y, 1.45), (.06, .06, 1.35 if y < 0 else 1.55), DW) for x in (-.86, .86) for y in (-.42, .40)]; m.box((0, .40, 1.86), (1.74, .05, .05), DW)
        for i, (x, c, h) in enumerate(((-.64, "#a83a4a", .82), (-.30, "#e0a848", .66), (.04, "#3f6f8c", .90), (.38, "#8a5ab0", .72), (.68, "#c86a3a", .84))): m.box((x, .38, 1.84-h/2), (.29, .04, h), c, tex="cloth"); [m.box((x-.10+k*.10, .355, 1.84-h*.5), (.04, .01, .05), CREAM, (0, 45, 0)) for k in range(3)]
        for x, c in ((.72, "#c84a5a"), (.72, "#3f8f98")): pass
        [m.lathe([(.09, 0), (.09, .02), (.05, .03), (.05, .17), (.09, .18), (.09, .20)], WO, 9, pos=(x, y, .87)) or m.cyl((x, y, .90), .078, .078, .13, c, 9, base=True) for x, y, c in ((.72, -.22, "#c84a5a"), (.80, .06, "#3f8f98"), (.62, .10, "#e0a848"))]
        patchwork(m, ("#6a3a7a", "#c84a6a", "#e8d0a8", "#3f7a88", "#d8a040"), 2.0, -.62, 2.12, .46, 2.44)
        m.cyl((-.30, -.66, 2.44), .24, .24, .05, "#e8c060", 18, (90, 0, 0)); m.ring((-.30, -.69, 2.44), .20, .022, "#c89a3a", 18, 4, (90, 0, 0)); [m.cyl((-.30+dx, -.70, 2.44+dz), .035, .035, .03, INK, 8, (90, 0, 0)) for dx in (-.07, .07) for dz in (-.07, .07)]; m.box((.26, -.66, 2.44), (.60, .03, .03), "#c8ccd0", (0, -18, 0)); m.ring((.57, -.66, 2.545), .05, .014, "#c8ccd0", 8, 4, (90, 0, 0))
    P["stall_silk"] = cloth
    def stones(m):
        """Stones, beads and things that might be stones. There is a lens, so that you can be sure, and a lamp, so that you cannot."""
        m.box((0, .12, .42), (1.70, .62, .84), "#2f3a5a"); [m.box((x, -.20, .42), (.44, .03, .56), shade("#2f3a5a", 1.25)) for x in (-.54, 0, .54)]; [m.ball((x, -.23, .42), .04, GOLD, sub=1) for x in (-.54, 0, .54)]
        m.box((0, -.10, 1.0), (1.76, .80, .06), WO, (24, 0, 0)); m.box((0, .24, .92), (1.70, .14, .40), "#2f3a5a")
        C = ("#c83a4a", "#3f6ad8", "#3aa85a", "#e8c040", "#9a5ac8", "#e8f0f4", "#e87a3a", "#3ab0b8")
        for t in range(4):
            x0 = -.63+t*.42; m.box((x0, -.11, 1.05), (.37, .68, .03), ("#5a2a3a", "#e8dcc0", "#2a2438", "#4a5a3a")[t], (24, 0, 0))
            for k in range(9): u, v = (k % 3-1)*.11, (k//3-1)*.19; q = .060+.016*((k*7+t) % 3); m.box((x0+u, -.11+v*.91, 1.075+v*.41), (q, q, q*.8), C[(k*3+t*2) % 8], (24, 0, 45), top=.45)
        [m.box((x, y, 1.50), (.06, .06, 1.45 if y < 0 else 1.55), DW) for x in (-.86, .86) for y in (-.44, .40)]
        for i, x in enumerate((-.60, -.36, .34, .58)): [m.box((x+.02*math.sin(k*1.4+i), .36, 2.10-k*.105), (.062, .062, .062), C[(i*2+k) % 8], (35, 0, 45)) for k in range(7+i % 3)]
        m.box((.80, -.42, 1.32), (.04, .04, .50), GOLD, (0, 28, 0)); m.box((.60, -.44, 1.58), (.34, .03, .03), GOLD, (0, 14, 0)); m.ring((.36, -.44, 1.56), .14, .022, GOLD, 14, 5, (66, 0, 0)); m.cyl((.36, -.44, 1.56), .13, .13, .02, "#bfe4ea", 14, (-24, 0, 0)); lantern(m, -.70, -.50, 1.86)
        patchwork(m, ("#26305a", "#34406e", "#1f2850", "#46386e"), 2.0, -.62, 2.12, .46, 2.44); [m.box((x, y, z), (.075, .075, .012), "#f0d070", (15, 0, 45)) for x, y, z in ((-.66, -.38, 2.17), (-.20, -.10, 2.18), (.30, -.42, 2.09), (.66, .02, 2.28), (.05, .24, 2.30), (-.46, .20, 2.31))]
    P["stall_gem"] = stones
    def greens(m):
        """Boxes on boxes, under the biggest umbrella in the valley."""
        def crate(x, y, z, w, d, tilt, c, n, s=.075):
            m.box((x, y, z), (w, d, .05), WO, (tilt, 0, 0)); [m.box((x+e*w/2, y, z+.06), (.04, d, .15), DW, (tilt, 0, 0)) for e in (-1, 1)]; m.box((x, y-d/2, z+.05-d/2*math.tan(math.radians(tilt))), (w, .04, .15), shade(WO, 1.1), (tilt, 0, 0))
            for k in range(n): u = ((k % 4)-1.5)*w*.23; v = ((k//4)-(n/4-1)/2)*d*.30; m.cyl((x+u, y+v, z+.03+v*math.tan(math.radians(tilt))+.02*(k % 2)), s*.95, s*.55, s*1.5, c[k % len(c)], 6, base=True)
        m.box((0, .30, .55), (1.80, .30, 1.10), DW); m.box((0, -.04, .30), (1.80, .44, .60), shade(DW, .9))
        crate(-.60, -.12, .72, .54, .52, 20, ("#c83a34", "#d84a3a", "#a8302a"), 12); crate(0, -.12, .72, .54, .52, 20, ("#7ab04a", "#8ac05a"), 12); crate(.60, -.12, .72, .54, .52, 20, ("#e08a34", "#d87a2a"), 12)
        crate(-.45, .28, 1.20, .70, .40, 20, ("#7a4a8a", "#8a5a9a"), 8, .085); crate(.42, .28, 1.20, .70, .40, 20, ("#e8d080", "#f0e0a0"), 8, .085); [m.cyl((x, -.30, .02), .15, .19, .26, "#b59c69", 10, base=True) for x in (-.72, .74)]; [m.ball((-.72+dx, -.30+dy, .32), .10, "#d8a868", (1.2, 1, .9), 1) for dx, dy in ((-.06, 0), (.07, .03), (0, -.07))]; [m.box((.74+dx, -.30, .42), (.05, .05, .34), "#5a9a3a", (0, dx*160, 0), top=1.8) for dx in (-.08, 0, .08)]
        m.cyl((.0, .44, 0), .045, .04, 2.62, DW, 8, base=True); n = 10; C = ("#a83a2a", "#e8d8b0", "#4a7a3a", "#d8983a", "#e8d8b0"); R = 1.12
        for i in range(n):
            a, b = math.tau*i/n, math.tau*(i+1)/n; col = C[i % 5]; top = (0, .10, 2.62); p = [(math.cos(t)*R, .10+math.sin(t)*R*.78, 2.14) for t in (a, b)]; mid = [(math.cos(t)*R*.55, .10+math.sin(t)*R*.55*.78, 2.47) for t in (a, b)]
            m._add([top, mid[0], mid[1]], [(0, 1, 2)], col, tex="cloth"); m._add([mid[0], p[0], p[1], mid[1]], [(0, 1, 2, 3)], shade(col, .96), tex="cloth"); m._add([(q[0], q[1], q[2]-.03) for q in (top, p[0], p[1])], [(2, 1, 0)], shade(col, .5), tex="cloth")
            for t in (.25, .5, .75): m.box((p[0][0]+(p[1][0]-p[0][0])*t, p[0][1]+(p[1][1]-p[0][1])*t, 2.10), (.09, .09, .12), col, (0, 0, math.degrees((a+b)/2)), top=1.4)
        m.ball((0, .10, 2.68), .07, GOLD, sub=1); m.box((.44, -.44, 1.72), (.02, .02, .50), IR); m.lathe([(.02, -.02), (.15, .02), (.17, .06)], "#c8ccd0", 10, pos=(.44, -.44, 1.42)); m.cyl((.44, -.46, 1.62), .10, .10, .05, CREAM, 14, (90, 0, 0)); m.box((.46, -.495, 1.64), (.012, .01, .08), "#a83a2a", (0, 30, 0))
    P["stall_market"] = greens
    # ---------------------------------------------------------------- the square, the chapel, the bank and the forge
    def kettle(m):
        """The Kettle. It has been pouring since before anybody can remember, and it is still not empty."""
        m.lathe([(1.40, 0), (1.44, .12), (1.36, .20), (1.36, .44), (1.45, .52), (1.45, .60), (1.18, .60), (1.18, .26)], ["#8f8a88", ST, ST, "#a8a29c", "#b4aea6", "#a8a29c", DS], 14); m.cyl((0, 0, .40), 1.20, 1.20, .02, "#3f7ab0", 14); m.cyl((.35, -.25, .415), .46, .46, .012, "#8ac0e0", 12); m.cyl((.35, -.25, .425), .26, .26, .012, "#d8eef8", 10)
        for i in range(14): a = math.tau*(i+.5)/14; m.box((math.cos(a)*1.375, math.sin(a)*1.375, .32), (.03, .26, .14), (COPPER, "#4f9a9a", "#d8b04a")[i % 3], (0, 0, math.degrees(a)))
        [m.box((x, .50, 1.25), (.13, .13, 2.5), DW, (0, x*4, 0)) for x in (-.80, .80)]; m.box((0, .50, 2.52), (2.05, .16, .16), DW); [m.box((s*.62, .50, 2.28), (.52, .08, .08), DW, (0, s*42, 0)) for s in (-1, 1)]; [m.cyl((x, .42, 2.20), .022, .022, .44, IR, 6, base=True) for x in (-.16, .16)]
        T = (0, 24, 0); c, s_ = math.cos(math.radians(24)), math.sin(math.radians(24)); at = lambda x, z: (x*c+z*s_, .30, 1.62-x*s_+z*c)
        m.lathe([(.36, -.42), (.52, -.34), (.58, -.10), (.52, .16), (.34, .32), (.20, .36)], [shade(COPPER, .85), COPPER, shade(COPPER, 1.08), COPPER, shade(COPPER, .95)], 14, pos=(0, .30, 1.62), rot=T, tex="metal"); m.lathe([(.24, .34), (.25, .39), (.14, .46), (.03, .48)], shade(COPPER, 1.12), 12, pos=(0, .30, 1.62), rot=T, tex="metal"); m.ball(at(0, .54), .07, GOLD, sub=1); [m.ring((0, .30, 1.62), r, .022, GOLD, 16, 4, T) for r in (.585,)]
        m.loft([oval(at(x, z), r, r, 8, 2, (0, t, 0)) for x, z, r, t in ((.40, -.12, .16, 80), (.66, .04, .12, 64), (.84, .22, .09, 58), (.98, .30, .085, 90))], shade(COPPER, 1.04), tex="metal"); hx = [at(math.sin(a)*.44*-1+.02, .30+math.cos(a)*.40) for a in [-1.3+.37*k for k in range(8)]]; m.loft([oval(p, .035, .035, 6) for p in hx], IR)
        x0, _, z0 = at(1.02, .28); m.loft([oval((x0+dx, .30, z), r, r*.8, 8) for dx, z, r in ((0, z0, .065), (.05, z0-.16, .055), (.06, z0-.6, .06), (.05, .42, .09))], ["#a8d4ec", "#cfe8f6", "#8ac0e0"]); [m.ball((x0+.05+math.cos(a)*.16, .30+math.sin(a)*.14, .46), .05, "#eaf6fc", (1, 1, .8), 1) for a in (0, 1.6, 3.2, 4.8)]
        [m.ball((x, .30, z), r, "#f0eee8", (1.2, .9, .8), 1, .08) for x, z, r in ((-.10, 2.28, .10), (-.20, 2.46, .14))]; m.ball((-.95, .62, .66), .10, "#8a949c", (1.3, .8, .9), 1); m.ball((-1.06, .60, .75), .055, "#8a949c", sub=1); m.box((-1.12, .59, .745), (.05, .03, .02), "#e8a83a")
    P["fountain"] = kettle
    def altar(m):
        """A bank of candles, one for everything that anybody has promised. Some of them have been going for years."""
        S = "#b0a698"; m.box((0, .02, .16), (1.86, .84, .32), shade(S, .88)); m.box((0, .10, .46), (1.70, .64, .32), S); m.box((0, .20, .74), (1.54, .42, .28), shade(S, 1.05)); m.box((0, .28, .98), (1.36, .24, .22), shade(S, 1.1)); r = m.rng
        for y, z, w, n in ((-.30, .32, 1.62, 9), (-.10, .62, 1.50, 8), (.08, .88, 1.36, 7), (.28, 1.09, 1.20, 6)):
            for i in range(n):
                if (i*7+n) % 9 == 0: continue
                x = -w/2+w*(i+.5)/n+r.uniform(-.03, .03); h = r.uniform(.07, .26); candle(m, x, y+r.uniform(-.03, .03), z, h, r.uniform(.028, .044))
        for x, y, z, s in ((-.55, -.38, .22, .09), (.30, -.40, .20, .11), (.72, -.36, .24, .08), (-.20, -.20, .52, .09), (.5, -.20, .50, .08)): m.ball((x, y, z), s, WAX, (1.1, .5, 1.6), 1)
        m.poly([(-.16, 0), (.16, 0), (.25, .20), (.14, .42), (.03, .66), (-.10, .44), (-.24, .24)], .10, "#c8843c", pos=(0, .36, 1.08)); m.poly([(-.08, .04), (.09, .04), (.13, .18), (.02, .42), (-.11, .19)], .13, "#ffc850", pos=(0, .36, 1.08), mat="glow"); m.box((0, -.60, .08), (.92, .26, .14), "#6a3a5a", top=.9); [m.box((x, -.735, .08), (.05, .01, .10), CREAM) for x in (-.36, -.18, 0, .18, .36)]
    P["altar"] = altar
    def teller(m):
        """Brass, felt and patience. The bell is to be rung once."""
        m.box((0, .02, .46), (1.0, .56, .92), "#5a3a2a"); m.box((0, -.27, .50), (.86, .04, .66), "#7a5236"); m.box((0, -.295, .50), (.70, .02, .50), "#2f5a4a"); m.poly([(-.11, -.13), (.11, -.13), (.16, .02), (.02, .20), (-.15, .03)], .03, GOLD, pos=(0, -.31, .50)); m.box((0, 0, .95), (1.02, .76, .07), "#3a2418"); m.box((0, -.04, .99), (.80, .44, .015), "#2f5a4a")
        [m.box((s*.46, .10, 1.42), (.07, .07, .88), "#5a3a2a") for s in (-1, 1)]; m.box((0, .10, 1.88), (1.02, .10, .10), "#3a2418"); [m.cyl((x, .10, 1.24 if abs(x) < .2 else .99), .014, .014, .60 if abs(x) < .2 else .85, GOLD, 6, base=True) for x in (-.36, -.25, -.14, -.03, .08, .19, .30, .40)]; m.box((0, .10, 1.24), (.44, .03, .03), GOLD); m.box((0, .06, 1.80), (.50, .03, .13), "#e8dcc0")
        [m.cyl((-.32+k*.09, -.18+.05*(k % 2), .995), .042, .042, .03*(3+k*2 % 5), "#f0c848", 9, base=True) for k in range(3)]; m.box((.12, -.12, 1.01), (.26, .20, .03), CREAM, (0, 0, 8)); m.box((.12, -.12, 1.03), (.24, .18, .012), "#f8f0dc", (0, 0, 8)); m.lathe([(.07, 0), (.065, .04), (.02, .065)], GOLD, 10, pos=(.36, -.20, .99)); m.cyl((.36, -.20, 1.05), .012, .012, .03, IR, 5, base=True)
    P["bank_booth"] = teller
    def stove(m):
        """A pot-bellied stove, the size of a shed. It eats ore, and it hums while it does it."""
        B = "#3a3640"; m.box((0, .04, .06), (1.86, 1.56, .12), "#96503c"); [m.box((x, -.68, .125), (.28, .16, .012), ("#a85a44", "#84442f")[i % 2]) for i, x in enumerate((-.75, -.45, -.15, .15, .45, .75))]; [m.cyl((x, y, .10), .10, .06, .26, shade(B, .8), 6, base=True) for x in (-.48, .48) for y in (-.40, .48)]
        m.lathe([(.48, .30), (.72, .42), (.86, .78), (.84, 1.12), (.66, 1.42), (.44, 1.58), (.46, 1.66), (.30, 1.70)], [shade(B, .85), B, shade(B, 1.12), B, shade(B, .94), GOLD, B], 16, pos=(0, .06, 0), tex="metal"); [m.ring((0, .06, z), r, .032, GOLD, 20, 4) for z, r in ((.60, .80), (1.28, .76))]
        m.cyl((0, .06, 1.68), .22, .20, .92, B, 10, base=True); m.ring((0, .06, 2.0), .22, .03, GOLD, 12, 4); m.cyl((0, .06, 2.58), .30, .10, .14, shade(B, .85), 10, base=True)
        m.box((0, -.74, .80), (.84, .16, .66), shade(B, 1.15), top=.94); m.box((0, -.82, .80), (.66, .06, .48), "#ff7a1e", mat="glow"); m.box((0, -.845, .70), (.44, .04, .22), "#ffd23a", mat="glow"); [m.box((x, -.875, .80), (.05, .03, .48), B) for x in (-.24, -.08, .08, .24)]; m.box((0, -.875, .80), (.68, .03, .04), B); m.ball((.37, -.86, .84), .04, GOLD, sub=1)
        [m.ball((s*.30, -.70, 1.26), .075, "#ffb040", (1, .5, 1), 1, mat="glow") for s in (-1, 1)]; [m.ring((s*.30, -.70, 1.26), .09, .022, GOLD, 10, 4, (76, 0, 0)) for s in (-1, 1)]
        m.lathe([(.12, .12), (.17, .20), (.19, .40), (.17, .40)], COPPER, 9, pos=(-.74, -.62, 0)); [m.ball((-.74+dx, -.62+dy, .42), .075, "#26242c", sub=1, rough=.2) for dx, dy in ((-.06, 0), (.06, .04), (0, -.07), (.02, .02))]; [m.box((.78, -.66+k*.05, .62), (.03, .03, 1.0), "#7d8086", (-9, 5, 0)) for k in range(2)]
    P["furnace"] = stove
    # ---------------------------------------------------------------- where motes come from
    def well(m):
        """Motes come up out of it, a few at a time, like something remembering. Somebody has hung jars over it to catch them."""
        n = 12; S = "#7d7a88"
        m.lathe([(1.34, 0), (1.34, .10), (1.18, .14)], shade(S, .8), 14)
        for i in range(n): a = math.tau*i/n; h = .46+.05*math.sin(i*2.7); m.box((math.cos(a)*.90, math.sin(a)*.90, .12+h/2), (.27, .47, h), shade(S, .88+.07*(i % 3)), (0, 0, math.degrees(a)), top=.94); m.box((math.cos(a)*.90, math.sin(a)*.90, .14+h), (.34, .49, .07), shade(S, 1.12), (0, 0, math.degrees(a)))
        m.cyl((0, 0, .42), .80, .80, .03, "#ffffff", 14, mat="glow"); m.cyl((0, 0, .30), .82, .82, .2, shade(S, .5), 14)
        for s, l in ((-1, 0), (1, .16)): m.loft([oval((s*(1.06-.0*k), .32, z), r, r, 6, 2, (0, 0, k*25)) for k, (z, r) in enumerate(((.05, .085), (.8, .075), (1.6, .065)))]+[oval((s*x, .32, z), r, r, 6) for x, z, r in ((.98, 2.06+l, .06), (.70, 2.36+l, .055), (.30, 2.50+l*.6, .05), (-.10, 2.52, .04))], "#5a4232")
        for i, (x, y, z) in enumerate(((-.62, .32, 1.62), (-.26, .30, 1.90), (.10, .32, 1.58), (.44, .30, 1.84), (.74, .32, 1.44))):
            top = 2.30 if abs(x) > .5 else 2.48; m.cyl((x, y, z+.16), .010, .010, max(.05, top-z-.14), "#b59c69", 4, base=True); m.lathe([(.05, -.13), (.095, -.11), (.10, .06), (.06, .11), (.065, .13)], "#a8c4cc", 9, pos=(x, y, z)); m.ball((x, y, z-.01), .062, "#ffffff", sub=1, mat="glow"); m.cyl((x, y, z+.12), .06, .055, .05, "#8a5a34", 7, base=True)
        m.box((0, -1.12, .10), (.80, .34, .20), shade(S, .95)); m.box((.62, -.80, .70), (.05, .05, .62), DW, (24, 30, 0)); m.lathe([(.02, -.03), (.09, 0), (.10, .06)], COPPER, 8, pos=(.44, -.62, .52))
        [m.ball((x, y, z), r, "#ffffff", sub=1, mat="glow") for x, y, z, r in ((-.2, .1, .72, .035), (.3, -.2, .95, .028), (.05, .25, 1.22, .024), (-.4, -.1, 1.10, .022))]
    P["rune_altar"] = well
    def jarpost(m): m.loft([oval((x, 0, z), r, r, 6, 2, (0, 0, k*20)) for k, (x, z, r) in enumerate(((0, 0, .075), (.03, .7, .062), (-.02, 1.35, .052), (.10, 1.72, .042), (.34, 1.84, .034), (.46, 1.80, .022)))], "#5a4232"); m.cyl((.44, 0, 1.52), .010, .010, .28, "#b59c69", 4, base=True); m.lathe([(.05, -.13), (.10, -.11), (.105, .06), (.06, .11), (.065, .13)], "#a8c4cc", 9, pos=(.44, 0, 1.40)); m.ball((.44, 0, 1.39), .080, "#ffe9a0", sub=1, lit=True); m.cyl((.44, 0, 1.52), .06, .055, .05, "#8a5a34", 7, base=True); [m.ball((math.cos(a)*.16, math.sin(a)*.16, .05), .11, "#8b8890", (1, 1, .7), 1, .15) for a in (0, 2.1, 4.2)]
    P["mote_post"] = jarpost
    # ---------------------------------------------------------------- Fenn's Course, which is Fenn's furniture
    def table(m):
        """One length of a very long table, laid for dinner. It stands in the pond."""
        m.box((0, 0, .27), (1.03, .62, .06), WO); m.box((0, 0, .305), (1.03, .50, .012), CREAM, tex="cloth"); [m.box((0, s*.262, .24), (1.03, .02, .13), CREAM, tex="cloth") for s in (-1, 1)]; [m.box((0, s*.275, .22), (.96, .012, .02), "#a83a4a") for s in (-1, 1)]; [m.cyl((x, y, -.95), .05, .06, 1.2, DW, 7, base=True) for x in (-.34, .34) for y in (-.22, .22)]
        for x, s in ((-.26, -1), (.26, 1)): m.cyl((x, s*.17, .315), .10, .11, .015, "#e8ecf0", 12, base=True); m.cyl((x, s*.17, .33), .06, .06, .01, "#8a5a34", 9, base=True); m.box((x-.14, s*.17, .32), (.015, .11, .01), "#c3c8cc")
        m.cyl((.0, .19, .315), .035, .03, .09, "#c8ccd0", 8, base=True)
    P["fc_table"] = table
    def chair(m): [m.box((x, y, .20), (.06, .06, .40), DW) for x in (-.21, .21) for y in (-.19, .19)]; m.box((0, 0, .42), (.52, .48, .06), WO); m.box((0, 0, .47), (.44, .40, .05), "#a83a4a", top=.9); [m.box((x, .20, .82), (.06, .06, .80), DW) for x in (-.21, .21)]; m.box((0, .20, 1.10), (.48, .05, .16), WO); m.box((0, .20, .82), (.40, .04, .09), WO); m.box((0, -.42, .10), (.40, .26, .20), WO); m.box((0, -.42, .21), (.44, .30, .03), "#d8b04a")
    P["fc_chair"] = chair
    def dresser(m):
        """The drawers have been pulled out, like stairs. All the plates are still on it, which is the difficult part."""
        m.box((0, .06, .86), (1.0, .44, 1.72), "#6a4a34"); m.box((0, .06, 1.75), (1.12, .54, .07), WO)
        for k, out in enumerate((.42, .32, .20, .08)): z = .22+k*.40; m.box((0, -.16-out/2, z), (.88, out+.04, .30), shade(WO, 1.0+.04*(k % 2))); m.box((0, -.17-out, z), (.94, .05, .34), WO); [m.ball((x, -.21-out, z), .035, GOLD, sub=1) for x in (-.22, .22)]; m.box((0, -.16-out/2, z+.13), (.80, out, .05), ("#a83a4a", "#3f6f8c", "#d8b04a", "#6a8a4a")[k])
        for i, (x, c) in enumerate(((-.34, "#e8ecf0"), (-.02, "#a8c4d8"), (.30, "#e8ecf0"))): m.cyl((x, .16, 1.96), .16, .16, .03, c, 14, (78, 0, 0)); m.cyl((x, .14, 1.96), .10, .10, .035, shade(c, .9), 12, (78, 0, 0))
        m.lathe([(.07, 0), (.11, .08), (.07, .18), (.09, .22)], "#b8683c", 9, pos=(.40, -.08, 1.79)); [m.box((x, -.06, .03), (.10, .10, .06), DW) for x in (-.44, .44)]; m.box((0, .30, .95), (.7, .05, 1.5), DW); [m.box((0, .36, .30+k*.36), (.62, .10, .05), WO) for k in range(5)]
    P["fc_dresser"] = dresser
    def sofa(m):
        """It has been jumped over so often that it ducks."""
        C = "#8a3a5a"; m.box((0, .02, .24), (1.0, .50, .20), C); m.box((0, .20, .46), (1.0, .18, .42), shade(C, 1.08), top=.92); [m.box((s*.46, 0, .38), (.14, .52, .30), shade(C, .94)) for s in (-1, 1)]; [m.cyl((s*.46, .0, .53), .085, .085, .54, shade(C, 1.12), 9, (90, 0, 0)) for s in (-1, 1)]; m.box((-.19, -.02, .37), (.36, .38, .10), "#c88a3a", (0, 3, 0), top=.92); m.box((.19, -.02, .37), (.36, .38, .10), "#5a7a8a", (0, -3, 0), top=.92)
        [m.ball((x, .105, z), .02, GOLD, sub=1) for x in (-.28, 0, .28) for z in (.50, .60)]; [m.cyl((x, y, 0), .03, .045, .15, DW, 6, base=True) for x in (-.42, .42) for y in (-.18, .20)]; m.box((.12, -.10, .47), (.24, .22, .10), "#d8b04a", (0, 14, 24), top=.8)
    P["fc_sofa"] = sofa
    def chandelier(m):
        """A curtain pole, two hat stands, and a chandelier. It is lit. That is Fenn's idea of fun."""
        [m.cyl((x, 0, 0), .07, .055, 2.95, DW, 8, base=True) for x in (-.82, .82)]; [m.box((x+math.cos(a)*.22, math.sin(a)*.22, .06), (.46, .07, .08), DW, (0, 0, math.degrees(a))) for x in (-.82, .82) for a in (.4, 2.5, 4.6)]; [m.box((x+s*.10, 0, 2.72), (.20, .04, .04), DW, (0, -s*40, 0)) for x in (-.82, .82) for s in (-1, 1)]; m.cyl((0, 0, 2.96), .055, .055, 2.0, GOLD, 9, (0, 90, 0)); [m.ball((s*1.02, 0, 2.96), .10, GOLD, sub=1) for s in (-1, 1)]
        for k in range(5): m.box((-.62+k*.09, 0, 2.70-.04*(k % 2)), (.08, .10, .50+.08*(k % 2)), ("#6a3a5a", "#7a4a6a")[k % 2], tex="cloth")
        [m.ring((0, 0, 2.88-k*.12), .035, .012, IR, 6, 4, (0, 90, 90*(k % 2))) for k in range(12)]; m.ball((0, 0, 1.40), .09, GOLD, sub=1); m.ring((0, 0, 1.12), .40, .035, GOLD, 16, 5); m.lathe([(.03, 1.38), (.07, 1.24), (.04, 1.05), (.09, .96), (.02, .88)], GOLD, 9)
        for i in range(6): a = math.tau*i/6; x, y = math.cos(a)*.40, math.sin(a)*.40; m.box((x*.5, y*.5, 1.20), (.42, .025, .025), GOLD, (0, 22, math.degrees(a))); m.cyl((x, y, 1.13), .06, .05, .03, GOLD, 7, base=True); candle(m, x, y, 1.16, .13, .026); m.ball((x*.9, y*.9, 1.02), .030, "#cfe8f0", (1, 1, 1.7), 1)
    P["fc_chandelier"] = chandelier
    def carpet(m):
        """One length of a rolled-up carpet, and it is a big one. It runs along y, like a tunnel."""
        R = lambda r, y, z=.46, k=0: [(math.cos(math.tau*(i+k)/16)*r, y, z+math.sin(math.tau*(i+k)/16)*r) for i in range(16)]; C = ("#c04450", "#d85a5a", "#4a62a8", "#e8b850", "#d85a5a", "#c04450")
        for k in range(6): m.loft([R(.46, -.51+k*.17), R(.46, -.34+k*.17)], C[k], tex="cloth", caps=(False, False))
        m.loft([list(reversed(R(.40, -.51))), list(reversed(R(.40, .51)))], "#4a2a2e", tex="cloth", caps=(False, False)); [m.loft([R(.46, y), R(.40, y)] if y < 0 else [R(.40, y), R(.46, y)], "#c8a878", caps=(False, False)) for y in (-.51, .51)]
        for y in (-.09, .25): [m.box((math.cos(a)*.465, y, .46+math.sin(a)*.465), (.02, .10, .10), "#e8d8a8", (0, -math.degrees(a), 45)) for a in [math.tau*k/8+.2 for k in range(8)]]
        m.box((.50, 0, .045), (.42, 1.02, .05), "#8a2f3a", (0, -4, 0), tex="cloth"); [m.box((.72, -.45+k*.10, .03), (.10, .03, .02), "#e8d8a8") for k in range(10)]
    P["fc_carpet"] = carpet
