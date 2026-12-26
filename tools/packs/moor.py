"""Heather and gorse, and something to look at in the Pit and in the Drowned Abbey."""
import math
def props(P, g):
    WO, DW = g["WOOD"], g["DWOOD"]; shade = g["shade"]; dye = g["dye"]
    def heather(cols, n):
        """Bells all the way up every stem, on a cushion of its own leaves."""
        from mathutils import Vector
        def f(m):
            m.ao = 0; m.smooth = 0; m.grad = (.80, 1.12); r = m.rng
            for k in range(3): a = k*2.094+.3; m.ball((math.cos(a)*.11, math.sin(a)*.11, .030), .135, ("#4a5434", "#565c3a", "#434c30")[k % 3], (1, 1, .62), 1, .16)
            for k in range(34):
                a = k*2.4+.7; d = .044*math.sqrt(k)+.01; b = Vector((math.cos(a)*d, math.sin(a)*d, .02)); o = Vector((math.cos(a), math.sin(a), 0)); u = Vector((-o.y, o.x, 0))*.013; h = r.uniform(.09, .17); m._add([b-u, b+u, b+o*(.03+d*.30)+Vector((0, 0, h))], [(0, 1, 2)], shade(("#5d6b3a", "#6d7a44", "#4f5d34")[k % 3], r.uniform(.9, 1.15)), tex="flat")
            for k in range(n):
                a = k*2.4; d = .050*math.sqrt(k)+.01; o = Vector((math.cos(a), math.sin(a), 0)); b = o*d+Vector((0, 0, .055)); h = r.uniform(.17, .27)*(1.12-d*1.3); t = b+o*(d*.55+r.uniform(-.01, .02))+Vector((0, 0, h)); c = cols[k % len(cols)]; w = r.uniform(.019, .027); s = Vector((math.cos(k*1.3), math.sin(k*1.3), 0)); v = Vector((-s.y, s.x, 0)); q = lambda e, z: [b.lerp(t, z)+(s*x+v*y)*e for x, y in ((1, 0), (0, 1), (-1, 0), (0, -1))]
                m.loft([q(w*.30, .12), q(w, .34), q(w*.72, .52), q(w*.86, .66), q(w*.10, 1.0)], [shade("#6a6a44", 1.0), shade(c, .80), c, shade(c, 1.18)], tex="flat", caps=(False, False))
            m.soft()
        return f
    P["heather_a"] = heather(("#a86ab0", "#9458a4", "#bb82bc", "#8a5098"), 21); P["heather_b"] = heather(("#b8789c", "#a4648c", "#c890ac", "#9a6a8a"), 18)
    def gorse(m):
        """Prickles all the way through, and in flower whenever it feels like it, which is always."""
        import math; from mathutils import Vector; from nature import clump
        m.ground = True; m.grad = (.62, 1.10); C = "#5d7f34"; r = m.rng; B = (((0, 0, .32), .44, .86), ((.33, .13, .22), .30, .84), ((-.29, -.17, .20), .28, .84), ((.05, -.30, .16), .23, .82))
        for k, (at, q, flat) in enumerate(B): clump(m, at, q, shade(C, (1.0, 1.10, .88, 1.04)[k]), flat, .15)
        for k in range(46):     # spines, standing out all round the edge
            at, q, flat = B[(0, 1, 0, 2, 0, 3)[k % 6]]; a = 2.4 * k; e = .15 + 1.2 * r.random(); d = Vector((math.cos(a) * math.cos(e), math.sin(a) * math.cos(e), math.sin(e))); c = Vector(at) + Vector((d.x, d.y, d.z * flat)) * q * .98; u = d.cross(Vector((0, 0, 1))).normalized() * .020; l = r.uniform(.07, .13)
            m._add([c - u, c + u, c + d * l], [(0, 1, 2), (2, 1, 0)], shade(C, r.uniform(1.0, 1.3)), tex="flat")
        for k in range(58):     # flowers, in the light
            at, q, flat = B[(0, 0, 1, 0, 2, 3)[k % 6]]; a = 2.4 * k + .7; e = .10 + 1.35 * r.random(); d = Vector((math.cos(a) * math.cos(e), math.sin(a) * math.cos(e), math.sin(e))); c = Vector(at) + Vector((d.x, d.y, d.z * flat)) * q * 1.05
            m.ball(tuple(c), r.uniform(.022, .036), r.choice(["#f4c62e", "#f8d84a", "#eab022"]), (1, 1, .85), 1 if k % 3 == 0 else 0, tex="flat") if k % 3 == 0 else m._add([c + Vector((math.cos(b + a) * .034, math.sin(b + a) * .034, 0)) if n < 3 else c + d * .038 for n, b in enumerate((0, 2.09, 4.19, 0))], [(0, 1, 3), (1, 2, 3), (2, 0, 3)], ("#f4c62e", "#f8d84a")[k % 2], tex="flat")
    P["gorse"] = gorse
    # ------------------------------------------------ the Pit
    def stand(m):
        """Three rows of planks, cushions that people have left, and a flag. It faces -y."""
        for k in range(3):
            y = -.55+k*.62; z = .38+k*.40; m.box((0, y, z), (3.9, .46, .08), WO); m.box((0, y+.30, z-.20), (3.9, .06, .40), DW)
            for x in (-1.85, -.62, .62, 1.85): m.box((x, y, z/2), (.10, .36, z), DW)
        m.box((0, 1.06, 1.62), (3.9, .07, .07), DW); [m.box((x, 1.06, 1.22), (.08, .08, .86), DW) for x in (-1.9, -.65, .65, 1.9)]
        for x, k, c in ((-1.3, 0, "#a83a2a"), (.2, 0, "#574271"), (1.4, 1, "#4a7a3a"), (-.6, 1, "#c8902a"), (-1.5, 2, "#574271"), (.9, 2, "#a83a2a")): m.box((x, -.57+k*.62, .46+k*.40), (.42, .36, .09), c, (0, 0, k*9-8), top=.86)
        m.cyl((1.1, -.50, .42), .05, .045, .12, "#b59c69", 8, base=True); m.lathe([(.05, .42), (.10, .46), (.11, .60), (.09, .62)], "#8a5a34", 9, pos=(-.35, -.58, 0))
        for x, c in ((-1.9, "#a83a2a"), (1.9, "#c8902a")): m.cyl((x, 1.06, 1.6), .03, .025, 1.5, DW, 6, base=True); m.poly([(0, .0), (.62, .14), (0, .44)], .02, c, pos=(x+.03, 1.06, 2.6))
    P["pit_stand"] = stand
    def ring(m):
        """Chalk, trodden into the sand: a circle, two marks to stand on, and a flame in the middle that somebody took trouble over."""
        m.ao = 0; C = "#f4ead4"; n = 40
        for i in range(n):
            if i % 9 == 4: continue
            a = math.tau*i/n; m.box((math.cos(a)*3.6, math.sin(a)*3.6, .022), (.58, .13+.03*math.sin(i*2.3), .008), C, (0, 0, math.degrees(a)+90))
        for s in (-1, 1): m.box((s*1.7, 0, .022), (.12, 1.1, .008), C); m.box((s*1.7, .55, .022), (.42, .12, .008), C); m.box((s*1.7, -.55, .022), (.42, .12, .008), C)
        m.loft([[(x, y, z) for x, y in ((-.32, -.42), (.32, -.42), (.44, -.02), (.22, .20), (.09, .62), (-.14, .28), (-.42, .0))] for z in (.014, .024)], "#d8733a"); m.loft([[(x, y, z) for x, y in ((-.15, -.34), (.16, -.34), (.20, -.08), (.03, .24), (-.19, -.06))] for z in (.022, .032)], "#f4c860")
    P["pit_ring"] = ring
    def rack(m):
        [m.box((x, 0, .55), (.09, .40, 1.1), DW) for x in (-.8, .8)]; m.box((0, 0, .95), (1.7, .07, .08), WO); m.box((0, .05, .25), (1.7, .22, .06), WO); st = dye("#b4b8bc", "metal")
        for i, x in enumerate((-.58, -.28, .0, .30, .58)):
            m.cyl((x, -.03, .28), .022, .022, 1.35, DW, 6, (-6, 0, 0), base=True); y = -.03+.14
            if i % 2 == 0: m.cyl((x, y+.0, 1.60), .06, 0, .28, st, 4, (-6, 0, 0), base=True, scale=(1, .4, 1))
            else: m.poly([(.0, -.12), (.22, -.17), (.26, .0), (.22, .17), (.0, .12)], .035, st, pos=(x, y, 1.50))
        m.ring((-.98, -.05, .42), .36, .04, st, 14, 5, (80, 0, 90)); m.cyl((-.98, -.05, .42), .34, .34, .05, "#a83a2a", 14, (0, 90, 0))
    P["pit_rack"] = rack
    # ------------------------------------------------ the Drowned Abbey
    def pool(m):
        """Where the marsh has come in and lain down."""
        m.ao = 0; m.smooth = 0; R = lambda k, s, z: [(math.cos(math.tau*i/14)*s*(1+.17*math.sin(i*1.9+k)), math.sin(math.tau*i/14)*s*.72*(1+.15*math.cos(i*2.6+k)), z) for i in range(14)]
        m.loft([R(0, 1.30, .006), R(0, 1.27, .014)], "#26343a"); m.loft([R(0, 1.17, .012), R(0, 1.15, .020)], "#3f6a70"); m.loft([R(1, .66, .018), R(1, .64, .025)], "#5a8c8e"); m.box((-.35, .22, .030), (.42, .035, .006), "#b8dcd6", (0, 0, 14)); m.box((-.18, .12, .030), (.24, .028, .006), "#b8dcd6", (0, 0, 14))
        for x, y, s in ((.72, -.30, .17), (.55, -.48, .11), (-.82, -.18, .14)): m.cyl((x, y, .026), s, s, .010, "#6a8a48", 9, base=True)
        m.ball((.72, -.30, .07), .055, "#e8d0dc", (1, 1, .8), 1)
        for k in range(7): a = 2.2+k*.17; m.cyl((math.cos(a)*1.05, math.sin(a)*.78, 0), .016, .010, .55+.16*math.sin(k*2), "#6f7a42", 4, (4*math.sin(k), 6*math.cos(k*2), 0), base=True); m.cyl((math.cos(a)*1.05, math.sin(a)*.78, .52), .030, .028, .13, "#5a3a22", 6, base=True) if k % 2 else None
    P["ab_pool"] = pool
    def window(m):
        """A tall window, most of it still in. A bell, a wave, and a sun that has slipped. It hangs on a wall and faces -y."""
        S = "#8a9088"; pts = lambda w, h, z: [(-w, z), (w, z), (w, z+h*.62), (w*.72, z+h*.84), (0, z+h), (-w*.72, z+h*.84), (-w, z+h*.62)]
        m.poly(pts(.95, 2.5, .75), .16, S); m.poly(pts(.80, 2.26, .87), .17, "#1c2a30")
        C = ("#4f9a9a", "#e8b84a", "#3f6f8c", "#c8643a", "#8a6ab0", "#7ab88a")
        for r in range(5):
            for c in range(4):
                if (r, c) in ((3, 3), (1, 0)): continue
                x = -.58+c*.385; z = 1.08+r*.36
                if r == 4 and c in (0, 3): continue
                m.box((x, -.075, z), (.33, .05, .31), C[(r*3+c*2+r*c) % 6], lit=True)
        m.cyl((0, -.105, 1.86), .24, .24, .04, "#ffd060", 12, (90, 0, 0), lit=True); [m.box((0, -.11, z), (1.5, .03, .05), S) for z in (1.26, 1.62, 1.98, 2.34)]; [m.box((x, -.11, 1.8), (.05, .03, 1.9), S) for x in (-.39, 0, .39)]; m.box((0, -.10, .74), (2.1, .26, .12), S)
    P["ab_window"] = window
    def column(m):
        """Stone, with a tide mark on it, and weed below the mark."""
        S = "#8b918a"; m.cyl((0, 0, 0), .46, .44, .20, shade(S, .82), 8, base=True); m.cyl((0, 0, .20), .33, .29, 2.75, S, 10, base=True); m.cyl((0, 0, .20), .345, .335, .62, "#5c6a52", 10, base=True); m.ring((0, 0, .84), .325, .022, "#c8d0c0", 12, 4); m.cyl((0, 0, 2.95), .30, .46, .26, shade(S, .92), 8, base=True); m.box((0, 0, 3.27), (.96, .96, .14), S)
        for k in range(6): a = k*1.05+.4; m.box((math.cos(a)*.35, math.sin(a)*.35, .55-.05*(k % 3)), (.07, .03, .62+.12*(k % 2)), ("#4f6a34", "#5f7a3e")[k % 2], (0, 0, math.degrees(a)+90))
        m.cyl((0, -.34, 1.62), .02, .02, .16, "#3a3a42", 5, (70, 0, 0)); m.cyl((0, -.46, 1.60), .07, .05, .03, "#c8a040", 8, base=True); m.cyl((0, -.46, 1.63), .033, .03, .16, "#f1e7d8", 8, base=True); m.flame((0, -.46, 1.79), .035, .15)
    P["ab_column"] = column
