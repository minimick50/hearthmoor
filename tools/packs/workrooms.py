"""The things people work at and the things that stand in corners: loom, sawmill, workbench, piano, armchair, torches, and a hedge. Everything faces -y."""

def props(P, g):
    import math, random
    from types import SimpleNamespace
    from mathutils import Vector
    from blender_lib import dye, oval, tube, bend
    WOOD, DWOOD, STONE, DSTONE, IRON, shade, PW = g["WOOD"], g["DWOOD"], g["STONE"], g["DSTONE"], g["IRON"], g["shade"], g["PW"]
    J = SimpleNamespace(**g["JOINERY"]); add, slab, sheet, cushion, knob, turned, sin, cos = J.add, J.slab, J.sheet, J.cushion, J.knob, J.turned, J.sin, J.cos
    BRASS, GOLD, STEEL, FE, FEL = J.BRASS, J.GOLD, J.STEEL, J.FE, J.FEL; COPPER = dye("#b8693a", "metal"); BARK = dye("#7d5a3a", "bark"); PALE = dye("#d9b780", "grain")
    def rod(m, pts, r, col, n=8, tex="metal"): m.loft(tube(pts, r if isinstance(r, list) else [r] * len(pts), n), col, tex=tex)
    def disc(m, c, rs, t, col, rot=(90, 0, 0), tex="metal"):
        """A wheel, a saw or a cog: rs is how far out each point of its edge is."""
        n = len(rs); M = m.xf(c, rot); m.loft([[Vector((cos(360 * i / n) * q, sin(360 * i / n) * q, z)) for i, q in enumerate(rs)] for z in (-t / 2, t / 2)], col, M=M, tex=tex)
    def cog(m, c, r, col, rot=(90, 0, 0), t=.05, teeth=9): disc(m, c, [r if i % 4 in (1, 2) else r * .80 for i in range(teeth * 4)], t, col, rot); disc(m, c, [r * .30] * 10, t * 1.5, shade(col, .7), rot)
    def log_end(m, x, y, z, r, s): [m.cyl((x + s * .003 * k, y, z), r * q, r * q, .004, c, 12, (0, 90, 0), tex="flat") for k, (q, c) in enumerate(((.93, "#d9b780"), (.70, "#c09858"), (.60, "#dcbc88"), (.34, "#c09858"), (.24, "#dcbc88")))]

    # ------------------------------------------------ to work at
    @add
    def loom(m):
        """With a blanket half done on it. It has been half done for some time."""
        m.ao = .36; d = DWOOD; c = WOOD
        for x in (-.455, .455):
            for y in (-.33, .33): slab(m, (x, y, .47), (.075, .075, .94), d)
            slab(m, (x, .02, .73), (.075, .10, 1.46), d); [slab(m, (x, 0, z), (.055, .60, .075), c) for z in (.17, .86)]
        slab(m, (0, .02, 1.475), (1.04, .13, .085), c); slab(m, (0, .33, .17), (.86, .05, .07), c)
        for y, z, r, k in ((-.34, .925, .046, c), (.34, .925, .046, c), (-.27, .40, .038, c), (.30, .42, .085, dye("#e6d9b8", "cloth"))): m.cyl((0, y, z), r, r, .88, k, 12, (0, 90, 0))
        N, R, C, G, S = "#2f4468", "#a83f3a", "#ecdfc0", "#d8a43c", "#4f8a86"; w = 14; X = [-.36 + .72 * i / w for i in range(w + 1)]
        def weave(k, i): q = abs(i % 7 - 3) + abs(k % 7 - 3); return dye((G if k % 14 == 0 else S) if k % 7 == 0 else C if q == 3 else R if q < 2 else G if q == 2 else N, "cloth")
        m.cyl((0, -.27, .40), .080, .080, .74, dye(N, "cloth"), 12, (0, 90, 0)); [m.cyl((x, -.27, .40), .0815, .0815, .05, dye(k, "cloth"), 12, (0, 90, 0)) for x, k in ((-.26, R), (-.13, C), (0, G), (.13, C), (.26, R))]
        sheet(m, [[(x, y, z) for x in X] for y, z in [(-.350 - .038 * (k / 10) ** .5, .42 + .048 * k) for k in range(11)] + [(-.375, .955), (-.335, .974)] + [(-.335 + .040 * k, .974) for k in range(1, 7)]], None, weave, False)
        T = [-.36 + .72 * i / 30 for i in range(31)]; thread = lambda k, i: dye(("#f0e6cc", "#c9b488", "#f0e6cc", "#b8a070")[i % 4], "cloth"); sheet(m, [[(x, y, z) for x in T] for y, z in ((-.095, .974), (.10, .972), (.33, .974), (.385, .94), (.380, .46))], None, thread, False)
        for y, up in ((.045, .03), (.115, -.03)):       # lift one lot of threads, then the other
            for z in (.80 + up, 1.20 + up): slab(m, (0, y, z), (.80, .028, .034), shade(c, 1.12), .006)
            sheet(m, [[(x, y, z) for x in T] for z in (.81 + up, 1.19 + up)], None, lambda k, i: dye(("#f4ecd8", "#d8c8a0")[i % 2], "cloth")); [rod(m, [(sx * .28, y, 1.21 + up), (sx * .28, y - .02, 1.44)], .009, "#8a6a3a", 5, "flat") for sx in (-1, 1)]
        for z, h in ((.905, .05), (1.085, .06)): slab(m, (0, -.075, z), (.84, .040, h), shade(d, 1.15), .008)
        sheet(m, [[(x, -.075, z) for x in T] for z in (.92, 1.065)], None, lambda k, i: dye(("#c9a86a", "#8a6a3a")[i % 2], "straw")); [slab(m, (x, -.075, .63), (.035, .040, .90), shade(d, 1.15), .006) for x in (-.405, .405)]
        for x, a in ((-.12, 9), (.05, 5)): slab(m, (x, -.02, .085), (.10, .52, .028), c, .006, (a, 0, 0))
        m.loft([[Vector((x, -.205 + q * cos(a), .992 + q * .5 * sin(a))) for a in range(0, 360, 45)] for x, q in ((-.02, .004), (.03, .020), (.10, .028), (.17, .020), (.22, .004))], shade(c, 1.2), tex="grain"); m.cyl((.10, -.205, 1.004), .016, .016, .09, dye(R, "cloth"), 8, (0, 90, 0))
        for x, y, r, k in ((.27, -.05, .075, G), (.33, .10, .068, S), (.20, .08, .070, R)): m.ball((x, y, r * .95), r, dye(k, "cloth"), sub=2); [m.ring((x, y, r * .95), r * .99, .008, shade(k, .82), 14, 4, (a, b, 0), tex="flat") for a, b in ((20, 30), (70, -20))]
    @add
    def sawmill(m):
        """The blade is the only clean thing for yards."""
        m.ao = .42; c = WOOD; d = DWOOD
        for x in (-.80, .80):
            for y in (-.29, .29): slab(m, (x, y * 1.08, .19), (.11, .10, .40), d, .012, (-7 if y < 0 else 7, 0, 0))
            slab(m, (x, 0, .13), (.06, .66, .07), c)
        for y in (-.33, .33): slab(m, (0, y, .405), (1.90, .075, .13), d)
        for y, w in ((-.205, .17), (.205, .17)): slab(m, (0, y, .455), (1.88, w, .045), shade(c, 1.06))
        for x, w in ((-.55, .76), (.62, .62)): slab(m, (x, 0, .455), (w, .23, .045), c)
        n = 26; disc(m, (.10, 0, .50), [(.355, .300)[i % 2] for i in range(n * 2)], .018, STEEL); [disc(m, (.10, 0, .50), [.17] * 18, .021, shade(STEEL, .86)), disc(m, (.10, 0, .50), [.075] * 12, .070, FE), m.cyl((.10, 0, .50), .024, .024, .11, BRASS, 8, (90, 0, 0))]
        m.cyl((.10, 0, .24), .026, .026, .74, FE, 8, (90, 0, 0)); m.ring((.10, -.385, .24), .175, .020, FE, 20, 6, (90, 0, 0)); [slab(m, (.10, -.385, .24), (.33, .024, .034), FEL, .006, (0, a, 0), "metal") for a in (20, 80, 140)]; m.cyl((.20, -.435, .32), .020, .020, .10, c, 8, (90, 0, 0))
        r = [.150, .160, .155, .162, .156, .164, .158]; m.loft([[Vector((-.95 + .145 * k, cos(30 * i + 15) * q * (1 + .05 * ((i * 5 + k * 3) % 3)), .640 + sin(30 * i + 15) * q)) for i in range(12)] for k, q in enumerate(r)], lambda k, i: shade(BARK, .90 + .05 * ((i * 5) % 4)), tex="bark"); log_end(m, -.953, 0, .640, .155, -1); log_end(m, -.077, 0, .640, .158, 1)
        m.cyl((-.55, -.13, .73), .035, .028, .09, BARK, 8, (48, 0, 0), tex="bark"); m.cyl((-.55, -.166, .763), .022, .022, .006, "#d9b780", 8, (48, 0, 0), tex="flat"); slab(m, (.02, 0, .640), (.22, .012, .315), "#5a4028", .002)
        for x in (-.86, -.24): [m.loft([[Vector((x + e, s * y, z)) for y, z in ((.10, .478), (.225, .478), (.205, .59))] for e in (-.03, .03)], d, tex="grain") for s in (-1, 1)]
        for k, (y, a, w) in enumerate(((.075, 1, "normal"), (.05, -3, "oak"), (.10, 4, "normal"))): slab(m, (.66 + .02 * k, y, .497 + .040 * k), (.74, .24, .036), shade(PW[w], 1 + .05 * k), .006, (0, 0, a))
        slab(m, (.62, -.225, .515), (.74, .035, .070), shade(c, .9), .006); slab(m, (.52, -.12, .505), (.34, .045, .022), "#b0483a", .006, (0, 0, 13))
        m.ball((.12, .02, 0), .26, dye("#dcb878", "flat"), (1.25, .92, .42), 2, .05, tex="flat"); q = random.Random(4); [m.box((q.uniform(-.35, .60), q.uniform(-.34, .30), .008), (.05, .028, .010), q.choice(["#e2c088", "#cfa460", "#b98a4a"]), (q.uniform(-14, 14), 0, q.uniform(0, 180)), tex="flat") for _ in range(16)]
    @add
    def workbench(m):
        """Whoever works here is making a kettle that can see where it's going."""
        m.ao = .42; c = WOOD; d = DWOOD
        for x in (-.84, .84):
            for y in (-.30, .30): slab(m, (x, y, .33), (.11, .10, .66), d, .012)
            slab(m, (x, 0, .19), (.07, .52, .07), d)
        for y, w in ((-.265, .27), (0, .25), (.265, .27)): slab(m, (0, y, .705), (1.92, w * .985, .085), shade(c, 1.0 + y * .22), .010)
        for y in (-.19, 0, .19): slab(m, (0, y, .235), (1.74, .18, .030), shade(c, .86), .006)
        slab(m, (0, .375, .80), (1.92, .035, .12), d, .008)
        slab(m, (.48, .02, .555), (.58, .62, .205), shade(c, .80), .008); [(slab(m, (.48 + x, -.300, .555), (.265, .030, .165), shade(c, 1.10)), knob(m, .48 + x, -.316, .555, .020)) for x in (-.142, .142)]
        m.loft([[Vector((x, y, z)) for x, y in ((-.72, -.40 - a), (-.54, -.40 - a), (-.54, -.40 - a - .06), (-.72, -.40 - a - .06))] for a, z in ((0, .56), (0, .775))], shade(c, .92), tex="grain"); m.cyl((-.63, -.485, .655), .020, .020, .06, FEL, 8, (90, 0, 0)); m.cyl((-.63, -.520, .655), .034, .034, .045, FE, 10, (90, 0, 0)); m.cyl((-.63, -.525, .655), .011, .011, .24, STEEL, 6, (0, 64, 0)); slab(m, (-.63, -.375, .80), (.15, .11, .035), PALE, .006, (0, 0, 4))
        m.lathe([(.120, .752), (.155, .775), (.182, .850), (.176, .930), (.135, .995), (.120, 1.000), (.128, 1.010), (.090, 1.045), (.020, 1.065), (.016, 1.085), (.030, 1.100), (.018, 1.122), (.003, 1.126)], [BRASS, COPPER, shade(COPPER, 1.08), COPPER, COPPER, BRASS, COPPER, COPPER, BRASS, BRASS, BRASS, BRASS], 18, (.18, .08, 0))
        rod(m, bend([(.34, .08, .84), (.44, .07, .87), (.46, .065, .97), (.53, .06, 1.01)], 3), [.040, .037, .034, .031, .029, .027, .025, .024, .023, .026], COPPER, 10); rod(m, bend([(.03, .10, .95), (-.06, .11, 1.02), (.18, .08, 1.24), (.42, .06, 1.02), (.33, .07, .95)], 4), .014, FE, 7)
        for x in (.115, .245): m.cyl((x, -.100, .915), .050, .050, .050, BRASS, 14, (90, 0, 0)); m.cyl((x, -.128, .915), .038, .038, .010, "#a8e4ea", 14, (90, 0, 0), tex="flat"); m.ball((x - .012, -.134, .928), .009, "#f4ffff", (1, .4, 1), 1, tex="flat")
        m.ring((.18, .08, .915), .184, .014, "#4a3022", 20, 4, scale=(1, 1, 1.5), tex="cloth")
        cog(m, (-.32, .235, .885), .135, BRASS, (90, 0, 0), .04, 10); cog(m, (-.50, .16, .770), .105, COPPER, (0, 0, 10), .035, 8); cog(m, (-.40, -.02, .768), .070, STEEL, (0, 0, 0), .032, 7)
        m.box((-.16, -.20, .7535), (.36, .25, .005), "#e8dcb8", (0, 0, 11), tex="flat"); m.box((-.20, -.185, .7570), (.15, .10, .002), "#6a8aa8", (0, 0, 11), tex="flat"); [m.box((-.13 + .02 * k, -.255 + .035 * k, .7570), (.12, .010, .002), "#8a7a5a", (0, 0, 11), tex="flat") for k in range(2)]
        m.cyl((.63, -.20, .775), .016, .013, .34, WOOD, 8, (90, 0, 58)); slab(m, (.765, -.284, .785), (.060, .155, .055), FE, .010, (0, 0, -32), "metal")
        m.lathe([(.055, .75), (.062, .77), (.060, .82), (.020, .87), (.012, .90), (.010, .93)], FEL, 12, (.78, .16, 0)); rod(m, [(.78, .16, .92), (.80, .12, 1.00), (.84, .05, 1.04)], [.010, .008, .005], FEL, 6)
        slab(m, (-.56, 0, .345), (.42, .34, .19), shade(PALE, .86)); slab(m, (-.56, 0, .444), (.36, .28, .006), "#3a2a1c", .002); [cog(m, (x, y, .455), r, k, (0, a, 0), .03, 7) for x, y, r, k, a in ((-.64, .05, .08, STEEL, 12), (-.50, -.04, .09, BRASS, -9), (-.62, -.09, .05, COPPER, 5))]; [m.ring((.08, .02, .268 + .024 * k), .125 - .004 * k, .014, COPPER, 18, 5) for k in range(4)]

    # ------------------------------------------------ to sit at, or in
    def lid(e=0.0): return [(-.75 + e, -.02 + e), (.75 - e, -.02 + e), (.75 - e, .42), (.735 - e, .55 - e * .3), (.66 - e, .67 - e * .5), (.52 - e, .76 - e), (.36 - e * .8, .85 - e), (.23 - e * .6, .98 - e), (.12 - e * .5, 1.13 - e), (-.03 - e * .3, 1.25 - e), (-.22, 1.31 - e), (-.45, 1.32 - e), (-.63 + e * .3, 1.28 - e), (-.72 + e * .7, 1.18 - e * .5), (-.75 + e, 1.02 - e * .2)]
    @add
    def piano(m):
        """In tune, more or less. The more is on the left."""
        m.ao = .40; c = dye("#3d2822", "grain"); d = shade(c, .7); F = lambda e, z: [Vector((x, y - .53, z)) for x, y in lid(e)]
        m.loft([F(.02, .655), F(0, .675), F(0, .985), F(.008, .995), F(.040, .995), F(.045, .925)], c, tex="grain", caps=(True, False)); m._add([Vector((p.x, p.y, .926)) for p in F(.045, 0)], [tuple(range(15))], dye("#c98f45", "grain"), tex="grain")
        for k in range(9): x = -.62 + .115 * k; y1 = (.70, .72, .70, .66, .56, .42, .30, .22, .14)[k]; m._add([(x, -.30, .9285), (x + .045, -.30, .9285), (x + .045 - .10 * k / 9, y1, .9285), (x - .10 * k / 9, y1, .9285)], [(0, 1, 2, 3)], "#e8d29a" if k % 2 else "#d8a860", tex="flat")
        rod(m, bend([(.60, -.22, .945), (.45, .05, .945), (.10, .42, .945), (-.45, .68, .945)], 3), .016, BRASS, 6); slab(m, (0, -.36, .945), (1.38, .05, .035), "#8a2f34", .008, tex="cloth")
        slab(m, (0, -.70, .700), (1.50, .34, .085), c); [slab(m, (sx * .715, -.70, .800), (.075, .34, .125), c, .018) for sx in (-1, 1)]; slab(m, (0, -.535, .845), (1.36, .030, .22), c); slab(m, (0, -.860, .755), (1.36, .030, .055), c)
        slab(m, (0, -.755, .762), (1.36, .185, .034), "#f2ecdc", .005, tex="flat"); wk = 1.355 / 21
        for i in range(1, 21):
            x = -.6775 + wk * i; m._add([(x - .0022, -.846, .7797), (x + .0022, -.846, .7797), (x + .0022, -.665, .7797), (x - .0022, -.665, .7797)], [(0, 1, 2, 3)], "#a89f8a", tex="flat")
            if i % 7 not in (0, 3): m.box((x, -.708, .789), (wk * .56, .100, .024), "#1c1716", top=.82, tex="flat")
        for x, y in ((-.60, -.60), (.60, -.60), (-.40, .52)): m.lathe([(.030, 0), (.042, .03), (.042, .06), (.026, .075), (.032, .10), (.052, .30), (.066, .46), (.048, .50), (.070, .53), (.070, .56), (.055, .575), (.085, .60), (.085, .66)], [BRASS, BRASS, BRASS] + [c] * 9, 12, (x, y, 0))
        for x in (-.09, .09): slab(m, (x, -.42, .37), (.035, .035, .58), c, .006)
        slab(m, (0, -.42, .095), (.28, .10, .055), c); [slab(m, (x, -.50, .070), (.036, .12, .014), BRASS, .005, tex="metal") for x in (-.07, 0, .07)]
        a = 33; M = m.xf((-.75, 0, 1.000), (0, -a, 0)); L = lambda e, z: [Vector((x + .75, y - .53, z)) for x, y in lid(e)]; m.loft([L(.012, 0), L(-.012, .008), L(-.012, .024), L(.004, .032)], shade(c, 1.12), M=M, tex="grain")
        rod(m, [(.62, .02, .985), (.45, .01, .995 + 1.20 * math.tan(math.radians(a)))], .014, d, 6, "grain")
        slab(m, (0, -.395, 1.075), (.66, .022, .20), c, .010, (-16, 0, 0)); slab(m, (0, -.440, .990), (.66, .070, .020), c, .006); [m.box((x, -.418, 1.080), (.165, .004, .185), "#f4ecd4", (-16, 0, r), tex="flat") for x, r in ((-.088, 1), (.088, -1))]; [m.box((x, -.4205 + .0287 * (z - 1.08) / .1, z), (.125, .003, .010), "#5a5048", (-16, 0, 0), tex="flat") for x in (-.088, .088) for z in (1.03, 1.065, 1.10, 1.135)]
    @add
    def la_armchair(m):
        """The kind that has to be left on purpose."""
        m.ao = .46; c = dye("#7f3539", "cloth"); l = shade(c, 1.16); d = shade(c, .74)
        for x in (-.37, .37):
            for y in (-.31, .37): m.lathe([(.020, 0), (.036, .025), (.026, .06), (.044, .105), (.044, .14)], [BRASS, BRASS, DWOOD, DWOOD], 10, (x, y, 0))
        slab(m, (0, .02, .235), (.90, .80, .20), c, .035, tex="cloth"); cushion(m, (0, -.075, .425), (.615, .700, .175), l); J.sheet(m, [[(x, -.386 - .006 * (i % 2), z) for i, x in enumerate([-.42 + .06 * k for k in range(15)])] for z in (.085, .165)], d)
        B = lambda k, y: [Vector((x * k, y, z)) for x, z in ((-.43, .20), (.43, .20), (.44, .60), (.43, .92), (.36, 1.06), (.20, 1.13), (0, 1.15), (-.20, 1.13), (-.36, 1.06), (-.43, .92), (-.44, .60))]
        lean = lambda q: [Vector((p.x, p.y + (p.z - .20) * .13, p.z)) for p in q]; m.loft([lean(B(.95, .22)), lean(B(1.0, .245)), lean(B(1.0, .345)), lean(B(.95, .37))], c, tex="cloth")
        cushion(m, (0, .262, .755), (.66, .66, .20), l, (81, 0, 0), button=[(x, y) for x, y in ((-.52, .45), (0, .45), (.52, .45), (-.27, .02), (.27, .02), (-.52, -.40), (0, -.40), (.52, -.40))])
        for s in (-1, 1):
            m.loft([[Vector((s * x, y, z)) for x, z in ((.31, .20), (.46, .20), (.47, .56), (.32, .56))] for y in (-.375, .30)], c, tex="cloth")
            m.loft([[Vector((s * .400 + q * cos(24 * i), y, .575 + q * .92 * sin(24 * i))) for i in range(15)] for y, q in ((-.400, .070), (-.392, .092), (-.36, .100), (.10, .100), (.32, .096))], l, tex="cloth"); m.ring((s * .400, -.397, .575), .074, .008, d, 15, 5, (90, 0, 0), scale=(1, 1, .92), tex="cloth"); m.ball((s * .400, -.402, .575), .017, BRASS, (1, .5, 1), 1)
            m.loft([[Vector((s * (.400 + e), y, z)) for y, z in ((.30, .60), (.10, .66), (.03, .78), (.05, .92), (.14, 1.02), (.34, 1.06))] for e in (-.045, .0, .045)], [l, c], tex="cloth")
        W = "#f2ead6"; low = [.02, -.015, .02, -.015, .02, -.015, .02, -.015, .02]; X = [-.20 + .05 * i for i in range(9)]
        sheet(m, [[(x, .199, .83 + low[i]) for i, x in enumerate(X)]] + [[(x, y, z - abs(x) ** 2 * .5) for x in X] for y, z in ((.190, .95), (.215, 1.07), (.262, 1.155), (.345, 1.168), (.430, 1.145), (.486, 1.07))], dye(W, "cloth"))

    # ------------------------------------------------ in corners and on walls
    @add
    def wall_shelf(m):
        """Three jars, some books, and a plant that's leaving."""
        m.ao = .40; slab(m, (0, .100, 1.553), (1.00, .260, .042), WOOD, .010); slab(m, (0, .215, 1.505), (.92, .024, .055), DWOOD, .006)
        for x in (-.37, .37): m.loft([[Vector((x + e, y, z)) for y, z in ((.228, 1.530), (-.005, 1.530), (.005, 1.500), (.075, 1.478), (.130, 1.430), (.155, 1.360), (.185, 1.315), (.228, 1.300))] for e in (-.017, .017)], DWOOD, tex="grain")
        for x, r, h, c, k in ((-.405, .055, .150, "#b3683c", "#efe4c8"), (-.275, .062, .175, "#4f8492", "#d8584a"), (-.140, .052, .135, "#93834e", "#6a8ac0")): J.pot(m, x, .105, 1.574, r, h, c, k); m.box((x, .105 - r * .985, 1.574 + h * .45), (r * .95, .006, h * .30), "#f2ead6", tex="flat")
        for x, w, h, c, a in ((-.030, .040, .215, "#8a2f2f", 0), (.013, .046, .240, "#2f5a8a", 0), (.060, .044, .205, "#3f7a3a", 0), (.107, .038, .230, "#c0963e", 0), (.176, .040, .215, "#5a3a7a", -17)): J.book(m, x, .110, 1.574, w, h, .165, c, a)
        J.plant(m, .390, .100, 1.574, 1.05, 5); q = bend([(.415, .035, 1.665), (.440, -.030, 1.640), (.445, -.040, 1.480), (.425, -.036, 1.330)], 3)
        rod(m, q, [.009] * len(q), "#4f8a3f", 5, "flat"); [m._add([Vector(p) + Vector(v) for v in ((0, -.004, .012), (s * .034, -.008, .024), (s * .060, -.006, -.004), (s * .026, -.004, -.018))], [(0, 1, 2, 3) if s < 0 else (3, 2, 1, 0)], ("#5a9a48", "#7ab85a")[k % 2], tex="flat") for k, p in enumerate(q[2:]) for s in (-1, 1)]
    @add
    def umbrella_stand(m):
        """It has a duck in it. There's always one with a duck."""
        m.ao = .40; T = dye("#3f6a78", "flat"); m.lathe([(.150, 0), (.185, .015), (.190, .05), (.165, .09), (.178, .25), (.200, .40), (.222, .43), (.222, .455), (.195, .460), (.180, .43), (.150, .10)], [BRASS, T, shade(T, .82), T, shade(T, 1.10), BRASS, BRASS, shade(T, .6), "#1f2f38", "#1f2f38"], 18)
        for k in range(9): a = 40 * k; m.ball((.190 * cos(a), .190 * sin(a), .32), .030, "#f0e6cc", (1, 1, 1.25), 1, tex="flat")
        for a, r, h, c, top in ((-65, .085, .72, "#2f6a48", "duck"), (15, .100, .70, "#8a2f3a", "crook"), (95, .090, .80, "#2f3f6a", "crook"), (180, .105, .66, "#c8963a", "knob")):
            f = Vector((cos(a) * .070, sin(a) * .070, .10)); t = Vector((cos(a) * r * 1.65, sin(a) * r * 1.65, h)); u = (t - f).normalized(); n = 12
            sx = u.cross(Vector((0, 1, 0))).normalized(); sy = u.cross(sx)
            m.loft([[p + (sx * cos(360 * i / n + tw) + sy * sin(360 * i / n + tw)) * q * (1.0 if i % 2 else .74) for i in range(n)] for p, q, tw in ((f, .014, 0), (f.lerp(t, .30), .040, 12), (f.lerp(t, .62), .048, 26), (f.lerp(t, .82), .040, 36), (f.lerp(t, .93), .024, 40), (t, .020, 42))], lambda k, i, c=c: shade(dye(c, "cloth"), 1.12 if i % 2 else .88), tex="cloth")
            s = t + u * .10; rod(m, [t, s], .013, DWOOD, 7, "grain"); o = Vector((cos(a + 30), sin(a + 30), 0))
            if top == "crook": rod(m, [s, s + u * .055 + o * .008, s + u * .085 + o * .040, s + u * .070 + o * .078, s + u * .030 + o * .090], [.014, .015, .015, .015, .013], "#9a6a38", 8, "grain")
            elif top == "duck": h_ = s + u * .040; m.ball(tuple(h_), .038, "#e8c040", sub=2, tex="flat"); b = h_ + o * .045; m.ball(tuple(b), .024, "#e07a2a", (1, 1, .42), 1, tex="flat"); [m.ball(tuple(h_ + o * .022 + o.cross(Vector((0, 0, 1))) * e * .025 + Vector((0, 0, .014))), .007, "#1c1716", sub=1, tex="flat") for e in (-1, 1)]
            else: m.ball(tuple(s + u * .012), .030, BRASS, sub=2)
    @add
    def hat_stand(m):
        """Two hats and a scarf. Nobody has come back for any of them."""
        m.ao = .40; c = dye("#6a4128", "grain"); l = shade(c, 1.15)
        for a in (30, 120, 210, 300): rod(m, bend([(.03 * cos(a), .03 * sin(a), .30), (.12 * cos(a), .12 * sin(a), .20), (.20 * cos(a), .20 * sin(a), .05), (.27 * cos(a), .27 * sin(a), .020)], 3), [.018, .020, .021, .021, .021, .021, .020, .020, .022, .024], c, 7, "grain")
        m.lathe([(.030, .14), (.030, .34), (.044, .36), (.044, .39), (.028, .42), (.034, .80), (.030, 1.30), (.046, 1.34), (.046, 1.38), (.028, 1.42), (.026, 1.74), (.040, 1.78), (.034, 1.84), (.004, 1.87)], c, 12); m.ring((0, 0, .235), .125, .012, l, 20, 6)
        for a in (0, 90, 180, 270):
            q = bend([(.02 * cos(a), .02 * sin(a), 1.44), (.13 * cos(a), .13 * sin(a), 1.50), (.21 * cos(a), .21 * sin(a), 1.62), (.27 * cos(a), .27 * sin(a), 1.70)], 3); rod(m, q, .015, l, 7, "grain"); m.ball(tuple(q[-1]), .026, l, sub=1); rod(m, bend([(.02 * cos(a + 45), .02 * sin(a + 45), 1.30), (.09 * cos(a + 45), .09 * sin(a + 45), 1.27), (.14 * cos(a + 45), .14 * sin(a + 45), 1.33)], 3), .012, l, 6, "grain")
        K = dye("#2b2a33", "cloth"); m.lathe([(.245, .012), (.250, .018), (.215, .006), (.150, .004), (.142, .06), (.150, .22), (.155, .235), (.145, .245), (.004, .240)], [K, K, K, dye("#8a2f3a", "cloth"), K, K, K, shade(K, 1.2)], 20, (0, .270, 1.690), (-7, 5, 0)); m.lathe([(.145, .0), (.23, .012), (.245, .018)], K, 20, (0, .270, 1.688), (-7, 5, 0))
        S = dye("#d8b862", "straw"); m.lathe([(.240, .000), (.248, .006), (.180, .030), (.125, .034), (.120, .055), (.118, .075), (.100, .120), (.060, .140), (.004, .144)], [S, S, shade(S, 1.06), S, dye("#4f7a8a", "cloth"), S, shade(S, 1.08), S], 20, (.270, 0, 1.685), (5, 9, 0)); m.lathe([(.120, .026), (.240, -.004)], shade(S, .8), 20, (.270, 0, 1.685), (5, 9, 0))
        R = ["#b8483c", "#ecdfc0"]
        for y, z1, z0 in ((-.040, 1.66, 1.02), (.040, 1.68, .84)):
            n = 11; sheet(m, [[(-.262 - .010 * math.sin(k * .9) + (.012 if i == 1 else 0), y + e, z0 + (z1 - z0) * k / n) for i, e in enumerate((-.050, 0, .050))] for k in range(n + 1)], None, lambda k, i: dye(R[k % 2], "cloth")); [m.box((-.262, y + e, z0 - .025), (.010, .014, .06), R[0], tex="flat") for e in (-.036, 0, .036)]
        m.loft([[Vector((-.262 + q * cos(45 * i), y, 1.690 + q * .7 * sin(45 * i))) for i in range(8)] for y, q in ((-.092, .030), (-.05, .042), (0, .044), (.05, .042), (.092, .030))], lambda k, i: dye(R[k % 2], "cloth"), tex="cloth")
    @add
    def candle_stand(m):
        """Three candles, burnt down as far as three different evenings."""
        for a in (30, 150, 270): rod(m, bend([(.015 * cos(a), .015 * sin(a), .16), (.08 * cos(a), .08 * sin(a), .13), (.125 * cos(a), .125 * sin(a), .035), (.165 * cos(a), .165 * sin(a), .018)], 2), [.014, .015, .015, .014, .014, .014, .020], FE, 6)
        n = 9; m.loft([[Vector((cos(a * 72 + 22 * k) * .020, sin(a * 72 + 22 * k) * .020, .12 + .98 * k / n)) for a in range(5)] for k in range(n + 1)], lambda k, i: shade(FE, .9 + .12 * (i % 2)), tex="metal"); [m.lathe([(.018, 0), (.040, .018), (.040, .034), (.018, .052)], FEL, 9, (0, 0, z)) for z in (.52, 1.06)]
        for k, a in enumerate((29, 149, 269)):
            x, y = .15 * cos(a), .15 * sin(a); rod(m, bend([(.012 * cos(a), .012 * sin(a), 1.10), (.075 * cos(a), .075 * sin(a), 1.075), (.142 * cos(a), .142 * sin(a), 1.120), (x, y, 1.205)], 2), .012, FE, 6)
            m.lathe([(.012, 1.195), (.050, 1.212), (.054, 1.224), (.030, 1.220)], FEL, 9, (x, y, 0)); h = (.115, .090, .130)[k]; m.lathe([(.028, 0), (.024, .012), (.023, h * .55), (.026, h * .62), (.022, h * .92), (.016, h), (.004, h - .004)], "#f4ecd6", 8, (x, y, 1.216), tex="flat")
            m.ball((x, y, 1.216 + h + .026), .021, "#ffd060", (1, 1, 1.9), mat="flame", lit=True)
    @add
    def torch(m):
        """A basket on a pole, with something in it that has been burning since before anybody asked."""
        m.ao = .40; [rod(m, [(.028 * cos(a), .028 * sin(a), .16), (.10 * cos(a), .10 * sin(a), .10), (.15 * cos(a), .15 * sin(a), .008)], [.014, .015, .020], FE, 5) for a in (90, 210, 330)]
        m.loft(tube([(0, 0, .03), (.008, 0, .40), (-.006, .005, .85), (0, 0, 1.24)], [.046, .040, .042, .046], 8), lambda k, i: shade(DWOOD, .94 + .07 * ((i + k) % 3)), tex="grain")
        [m.lathe([(.050, 0), (.055, .008), (.055, .042), (.050, .05)], FEL, 9, (0, 0, z)) for z in (.12, .72, 1.18)]
        m.lathe([(.040, 1.22), (.085, 1.245), (.090, 1.262), (.040, 1.258)], FE, 9)
        for k in range(6): a = 60 * k + 15; rod(m, [(.070 * cos(a), .070 * sin(a), 1.25), (.118 * cos(a), .118 * sin(a), 1.33), (.122 * cos(a), .122 * sin(a), 1.43), (.138 * cos(a), .138 * sin(a), 1.490)], [.013, .013, .012, .008], FE, 5)
        m.ring((0, 0, 1.385), .122, .011, FEL, 12, 5); [m.ball((.055 * cos(a), .055 * sin(a), 1.305), .046, c, (1, 1, .9), 1, .14, tex="flat") for a, c in ((20, "#3a2a24"), (140, "#d8581c"), (260, "#4a332a"))]; m.ball((0, 0, 1.345), .050, "#ff9a3a", (1, 1, .8), 1, .12, tex="flat")
        m.flame((0, 0, 1.35), .115, .53); m.flame((.045, -.035, 1.34), .055, .28, 2)
    @add
    def pillar(m):
        """Turned like a rope by somebody with a great deal of winter to get through."""
        m.ao = .44; [slab(m, (0, 0, z), (w, w, h), shade(DSTONE, k), .030, tex="rock") for z, w, h, k in ((.075, .90, .15, .95), (.205, .76, .12, 1.10))]
        n = 24; H = 22; m.loft([[Vector((cos(15 * i + 9 * k) * q, sin(15 * i + 9 * k) * q, .26 + 2.24 * k / H)) for i, q in enumerate([(.300, .330, .338, .330)[i % 4] * (1 - .06 * k / H) for i in range(n)])] for k in range(H + 1)], lambda k, i: shade(WOOD, (.70, 1.0, 1.08, .94)[i % 4]), tex="grain")
        for z in (.30, 1.38, 2.42): m.lathe([(.330, -.055), (.362, -.045), (.362, .045), (.330, .055)], GOLD, 24, (0, 0, z)); [m.ball((.364 * cos(a), .364 * sin(a), z), .024, shade(GOLD, 1.15), sub=1) for a in range(0, 360, 45)]
        m.lathe([(.310, 2.47), (.330, 2.52), (.420, 2.68), (.440, 2.73)], shade(DWOOD, 1.1), 16); slab(m, (0, 0, 2.775), (.80, .80, .09), DWOOD, .016); slab(m, (0, 0, 2.885), (.92, .92, .13), shade(WOOD, .9), .022)
        for a in (0, 90, 180, 270): M = m.xf((0, 0, 0), (0, 0, a)); m.loft([[Vector((x, y, z)) for y, z in ((-.30, 2.40), (-.355, 2.46), (-.375, 2.58), (-.43, 2.70), (-.43, 2.74), (-.30, 2.74))] for x in (-.075, .075)], WOOD, M=M, tex="grain"); m.ball(tuple(M @ Vector((0, -.385, 2.545))), .042, GOLD, (1, .6, 1), 1)
    @add
    def log_wall(m):
        """A tile of a wall made of split logs on a stone foot, the same on all four sides, with a rope carved along the top."""
        m.ao = .50; m.box((0, 0, 1.12), (.80, .80, 2.0), "#2e2018")
        for a in (0, 90, 180, 270):
            M = m.xf((0, 0, 0), (0, 0, a)); B = lambda c, s, col, tex="grain", t=1.0: m._add([M @ Vector((c[0] + x * s[0] / 2 * (t if z > 0 else 1), c[1] + y * s[1] / 2, c[2] + z * s[2] / 2)) for x, y, z in ((-1, -1, -1), (1, -1, -1), (1, 1, -1), (-1, 1, -1), (-1, -1, 1), (1, -1, 1), (1, 1, 1), (-1, 1, 1))], [(3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], shade(col, 1), tex=tex)
            for k, (x, w, z) in enumerate(((-.32, .34, .15), (.02, .32, .16), (.34, .30, .14))): B((x, -.44, z), (w, .14, z * 2), shade(DSTONE, (.92, 1.08, 1.0)[(k + a // 90) % 3]), "rock", .95)
            for k in range(4):
                x = -.375 + .25 * k; c = shade(WOOD, (.80, .92, .85, .97)[(k * 3 + a // 90) % 4]); m.loft([[M @ Vector((x + .123 * sin(q), -.385 - .085 * cos(q), z)) for q in (-90, -52, -18, 18, 52, 90)] for z in (.29, 1.98)], c, tex="grain", closed=False)
            B((0, -.465, 1.02), (1.0, .055, .13), DWOOD); [m.ball(tuple(M @ Vector((x, -.495, 1.02))), .026, GOLD, (1, 1, 1), 1) for x in (-.25, .25)]
            for k in range(8): x = -.4375 + .125 * k; m.loft([[M @ Vector((x + u + v, -.460 - d, 2.055 + h)) for u, h in ((-.075, -.065), (-.005, -.065), (.075, .065), (.005, .065))] for v, d in ((0, 0), (0, .030))], shade(GOLD if k % 4 == 1 else DWOOD, 1.1 if k % 2 else .95), tex="metal" if k % 4 == 1 else "grain")
            B((0, -.440, 2.055), (1.0, .050, .17), shade(DWOOD, .8)); B((0, -.42, 2.16), (1.0, .16, .06), WOOD)
        m.box((0, 0, 2.17), (.98, .98, .05), shade(WOOD, .82), tex="grain")

    # ------------------------------------------------ outdoors
    @add
    def hedge(m):
        """Clipped by eye. It joins on to the next one."""
        from nature import mix
        C = "#5a8a34"; Q = [(-.20, 0), (-.225, .16), (-.215, .36), (-.195, .54), (-.145, .640), (0, .665), (.145, .640), (.195, .54), (.215, .36), (.225, .16), (.20, 0)]; r = m.rng; W = [[1 + r.uniform(-.07, .07) for _ in Q] for _ in range(6)]; W.append(W[0])
        ring = lambda k, q: [Vector((-.5 + k / 6, y * W[k][i] * q, z * (1 + (W[k][i] - 1) * .6) * (1 if q > .95 else .93))) for i, (y, z) in enumerate(Q)]
        m.loft([ring(k, .86) for k in range(7)], lambda k, i: shade(C, .42 + .02 * min(i, 10 - i)), tex="grass", lit=True)
        m.loft([ring(k, 1.08) for k in range(7)], lambda k, i: mix(shade(C, .66), shade(mix(C, "#e8d860", .16), 1.10), min(1, min(i, 9 - i) / 4 + r.uniform(-.10, .10))), "leaf", tex="leaves")
        for k in range(22):     # what has grown since it was last clipped
            x = -.45 + .90 * k / 21; e = (0, -1, 0, 1)[k % 4]; o = r.random(); w = r.uniform(.055, .085); l = r.uniform(.10, .16); c = Vector((x, e * .20, r.uniform(.26, .54))) if e else Vector((x, r.uniform(-.09, .09), .655)); u = Vector((cos(q := r.uniform(-35, 35)), sin(q), 0)); d = Vector((0, e * .55, .85)) if e else Vector((r.uniform(-.3, .3), r.uniform(-.3, .3), 1)); d.normalize()
            m._add([c - u * w - d * l * .4, c + u * w - d * l * .4, c + u * w * .8 + d * l, c - u * w * .8 + d * l], [(0, 1, 2, 3)], shade(C, r.uniform(.90, 1.18)), "leaf", tex="leaves", uvs=[[(o, .0), (o + .17, .0), (o + .16, .26), (o + .01, .26)]])
        for k in range(9): x = r.uniform(-.46, .46); s = (-1, 1, 0)[k % 3]; m.ball((x, s * .235, r.uniform(.20, .56)) if s else (x, r.uniform(-.10, .10), .700), .020, r.choice(["#f6f0e4", "#f0c8d0", "#f6f0e4"]), (1, 1, .8), 1, tex="flat")
    def hen_house(m, eggs):
        """A coop, with three nest boxes along the front and three names on them: Doris, Maud, and Not Yours."""
        m.ao = .42; r = random.Random(12); c = WOOD; d = DWOOD; STR = dye("#d8bd5c", "straw"); Y = -.17
        for x in (-.82, .82):
            for y in (-.38, .42): slab(m, (x, y, .13), (.085, .085, .26), d, .010)
        slab(m, (0, .02, .275), (1.80, .96, .045), c)
        for k in range(6): slab(m, (0, .105, .355 + .118 * k), (1.74, .032, .112), shade(c, r.uniform(.84, 1.04)), .006); slab(m, (0, .475, .355 + .118 * k), (1.74, .032, .112), shade(c, r.uniform(.84, 1.04)), .006); [slab(m, (sx * .870, .29, .355 + .118 * k), (.030, .40, .112), shade(c, r.uniform(.86, 1.08)), .006) for sx in (-1, 1)]
        for x in (-.86, .86): [slab(m, (x, y, .66), (.060, .060, .76), d, .008) for y in (.095, .480)]
        for x in (-.875, -.292, .292, .875): m.loft([[Vector((x + e, y, z)) for y, z in ((-.445, .29), (.09, .29), (.09, .66), (-.445, .50))] for e in (-.020, .020)], shade(c, 1.05), tex="grain")
        slab(m, (0, -.445, .400), (1.80, .036, .205), shade(c, 1.08), .008); slab(m, (0, -.452, .512), (1.84, .050, .034), d, .008)
        for i, x in enumerate((-.583, 0, .583)):
            m.loft([[Vector((x + p.x, Y + p.y, z)) for p in oval((0, 0, 0), a, a * .92, 18, 3)] for a, z in ((.262, .300), (.268, .420), (.245, .470), (.185, .450), (.110, .405), (.020, .395))], lambda k, q: shade(STR, (.84, .98, 1.10, .92)[(k + q * 3) % 4]), tex="straw")
            for k in range(13): t = 27 * k + r.uniform(-9, 9); m.cyl((x + cos(t) * .215, Y + sin(t) * .200, .462), .0075, .004, r.uniform(.07, .13), ("#e8cf70", "#c9a848")[k % 2], 4, (r.uniform(55, 95), 0, t + r.uniform(50, 130)), base=True, tex="flat")
            m.box((x, -.4655, .405), (.330, .008, .100), "#f2ead6", (0, r.uniform(-2, 2), 0), tex="flat"); [m.box((x + u, -.4705, .405 + v), (w, .004, .014), "#4a3a30", tex="flat") for u, v, w in (((-.05, .020, .15), (.02, -.018, .22)) if i == 2 else ((0, .004, .19),))]
            if eggs and i < 2: [m.ball((x + ex, Y + ey, .462), .062, k, (1, 1.05, 1.26), 2, 0, (rx, ry, 0), tex="flat") for ex, ey, k, rx, ry in (((-.065, -.03, "#f4e4cc", 60, 20), (.065, .015, "#d8a070", 75, -25)) if i == 0 else ((.005, -.02, "#f4ead8", 68, 8),))]
        # Whoever is in the third one isn't getting up.
        K = ("#c8483c", "#f0e6cc", "#c8483c", "#3f6a8a", "#f0e6cc", "#c8483c"); x = .583; m.loft([[Vector((x + p.x, y, .565 + p.y)) for p in oval((0, 0, 0), a, a * .90, 16)] for y, a in ((.050, .045), (.030, .110), (-.030, .165), (-.130, .190), (-.220, .172), (-.285, .125), (-.315, .070))], lambda k, i: dye(K[k % 6], "cloth"), tex="cloth")
        m.loft([[Vector((x + p.x, .02 + e * .10, .66 + p.y + e * .12)) for p in oval((0, 0, 0), a, a * .5, 8)] for e, a in ((0, .06), (.6, .085), (1.2, .05))], "#8a4a2a", tex="fur")
        F = "#c98a4a"; m.loft(tube([(x, -.270, .640), (x, -.330, .730), (x, -.345, .790)], [.075, .057, .054], 10), F, tex="flat"); m.ball((x, -.352, .800), .062, F, sub=2, tex="flat"); m.cyl((x, -.425, .792), .020, .002, .055, "#e8a030", 6, (90, 0, 0), tex="flat"); [m.ball((x + e * .040, -.396, .816), .0105, "#1c1716", sub=1, tex="flat") for e in (-1, 1)]; [m.ball((x, -.362 + .034 * k, .862 - .009 * k * k), .023, "#c83a34", (.6, 1, 1.2), 1, tex="flat") for k in range(3)]; m.ball((x, -.402, .762), .017, "#c83a34", (.8, .7, 1.5), 1, tex="flat")
        # A roof of shingles, and a cockerel that points at the wind when it feels like it.
        for s_ in (-1, 1):
            for j in range(3):
                n = 10 + j % 2
                for i in range(n): w = 2.00 / n; M = m.xf((-1.00 + w * (i + .5), .29 + s_ * (.285 - .110 * j), 1.075 + .076 * j), (s_ * -34, 0, 0)); m._add([M @ Vector((a * w * .475, b * .084 * s_, h_)) for a, b, h_ in ((-1, -1, -.012), (1, -1, -.012), (1, 1, -.008), (-1, 1, -.008), (-1, -1, .006), (1, -1, .006), (1, 1, .018), (-1, 1, .018))], [q if s_ > 0 else tuple(reversed(q)) for q in ((3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7))], shade(("#8a5340", "#7a4838", "#98604a")[(i * 2 + j) % 3], r.uniform(.92, 1.08)), tex="grain")
        slab(m, (0, .29, 1.318), (2.02, .095, .042), d, .012)
        for sx in (-1, 1): m.loft([[Vector((sx * (.862 + e), y, z)) for y, z in ((.09, 1.02), (.49, 1.02), (.29, 1.27))] for e in (-.014, .014)], shade(c, .94), tex="grain")
        m.cyl((-.60, .29, 1.33), .011, .011, .20, IRON, 6, base=True); m.poly([(-.12, .0), (-.024, -.036), (.06, -.024), (.09, .06), (.12, .066), (.102, .102), (.06, .12), (.036, .066), (-.036, .048), (-.108, .12), (-.144, .072)], .016, GOLD, pos=(-.60, .29, 1.53)); m.box((-.60, .29, 1.475), (.24, .011, .011), IRON)
    add(lambda m: hen_house(m, True), "hen_house"); add(lambda m: hen_house(m, False), "hen_house_empty")
