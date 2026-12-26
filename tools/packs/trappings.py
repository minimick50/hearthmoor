"""What people put up, sit at, hang things from and hit: a desk, a chest, a target, a crane, a gong, notice boards, gates. Everything faces -y."""

def props(P, g):
    import math, random, ores
    from types import SimpleNamespace
    from mathutils import Vector
    from blender_lib import dye, oval, tube, bend, mix
    WOOD, DWOOD, STONE, DSTONE, IRON, shade = g["WOOD"], g["DWOOD"], g["STONE"], g["DSTONE"], g["IRON"], g["shade"]
    J = SimpleNamespace(**g["JOINERY"]); add, slab, sheet, knob, sin, cos = J.add, J.slab, J.sheet, J.knob, J.sin, J.cos
    BRASS, GOLD, STEEL, FE, FEL = J.BRASS, J.GOLD, J.STEEL, J.FE, J.FEL; PAPER = "#f2ead6"; INK = "#2a2420"; MOSS = "#5f7f34"; ROPE = "#c8b07a"
    SQ = ((-1, -1), (1, -1), (1, 1), (-1, 1))
    def rod(m, pts, r, col, n=7, tex="grain"): m.loft(tube(pts, r if isinstance(r, list) else [r] * len(pts), n), col, tex=tex)
    def beam(m, a, b, w, d, col, tex="grain", up=Vector((0, 1, 0)), end=1.0):
        a, b = Vector(a), Vector(b); n = (b - a).normalized(); s = n.cross(up).normalized(); u = s.cross(n); m.loft([[p + s * w * q * i + u * d * q * j for i, j in SQ] for p, q in ((a, 1.0), (b, end))], col, tex=tex)
    def plate(m, M, pts, d0, d1, col, tex="rock"): m.loft([[M @ Vector((x, -d, z)) for x, z in pts] for d in (d0, d1)], col, tex=tex)
    def flat(m, M, pts, col, tex="flat"): m._add([M @ Vector((x, 0, z)) for x, z in pts], [tuple(range(len(pts)))], col, tex=tex)
    def writing(m, M, w, rows, col=INK, gap=.075, h=.016):
        for k, q in enumerate(rows): z = gap * ((len(rows) - 1) / 2 - k); flat(m, M, [(-w / 2, z - h), (-w / 2 + w * q, z - h), (-w / 2 + w * q, z + h), (-w / 2, z + h)], col)
    def note(m, M, w, h, rows, col=PAPER, ink=INK, pin="#b8342c"): plate(m, M, [(-w / 2, -h / 2), (w / 2, -h / 2), (w / 2, h / 2), (-w / 2, h / 2)], 0, .006, col, "flat"); writing(m, M @ m.xf((0, -.0075, -h * .06)), w * .76, rows, ink, h * .20, h * .028); m.ball(tuple(M @ Vector((0, -.008, h * .42))), .012, pin, sub=1, tex="flat")
    def rock(m, at, r, col, seed, s=(1, 1, .8), n=8, worn=.05): return ores.stone(m, at, r, col, random.Random(seed), n, s, -at[2] - .02, worn)
    def post(m, x, y, h, w, col, cap=True):
        m.loft([[Vector((x + a * w, y + b * w, z)) for a, b in SQ] for z in (0, h)], col, tex="grain")
        if cap: m.loft([[Vector((x + a * q, y + b * q, z)) for a, b in SQ] for q, z in ((w * 1.25, h), (w * 1.25, h + .03), (w * .1, h + .10))], shade(col, 1.2), tex="grain")
    PW = dye("#5a3a28", "grain")

    # ------------------------------------------------ at the auction, and in the office
    @add
    def podium(m):
        """GOING. It's been going for some time."""
        m.ao = .48; r = random.Random(3); [slab(m, (-1.22 + .271 * i, 0, .27), (.265, 1.78, .06), shade(WOOD, r.uniform(.86, 1.12)), .006) for i in range(10)]; slab(m, (0, 0, .125), (2.70, 1.66, .23), DWOOD, .010); slab(m, (0, -.90, .17), (2.80, .05, .26), shade(PW, 1.15), .010); [slab(m, (x, -.93, .17), (.34, .02, .15), PW, .006) for x in (-1.05, -.35, .35, 1.05)]
        slab(m, (0, -.20, .35), (.86, .62, .10), shade(PW, .8), .016); m.loft([[Vector((x * a, -.20 + y * b, z)) for x, y in SQ] for a, b, z in ((.36, .24, .40), (.36, .24, 1.22), (.40, .27, 1.26))], PW, tex="grain"); J.panel(m, 0, -.441, .80, .54, .62, PW)
        M = m.xf((0, -.21, 1.35), (15, 0, 0)); L = lambda x, y, z: M @ Vector((x, y, z)); m.loft([[L(x * .48, y * .35, z) for x, y in SQ] for z in (-.03, .025)], shade(PW, 1.3), tex="grain"); m.loft([[L(x * .48, -.338 + y * .014, z) for x, y in SQ] for z in (.02, .055)], shade(PW, 1.5), tex="grain"); m.loft([[L(-.12 + x * .19, .02 + y * .24, z) for x, y in SQ] for z in (.026, .034)], PAPER, tex="flat"); [m._add([L(-.27, y, .0355), L(-.27 + w, y, .0355), L(-.27 + w, y + .014, .0355), L(-.27, y + .014, .0355)], [(0, 1, 2, 3)], INK, tex="flat") for y, w in ((.16, .30), (.10, .24), (.04, .28), (-.02, .18), (-.08, .26))]
        m.loft([[L(.27 + .075 * cos(30 * i), .05 + .075 * sin(30 * i), z) for i in range(12)] for z in (.026, .050)], DWOOD, tex="grain"); H = L(.27, .05, .095); rod(m, [H + Vector((-.055, .02, .0)), H + Vector((.055, -.02, .0))], .034, WOOD, 10); [m.ring(tuple(H + Vector((s * .036, -s * .013, 0))), .035, .005, BRASS, 10, 4, (0, 90, -20), tex="metal") for s in (-1, 1)]; rod(m, [H, H + Vector((-.06, -.20, -.02))], .011, WOOD, 6)
        note(m, m.xf((0, -.478, .92), (0, -3, 0)), .34, .22, (1.0, .6), PAPER, "#b8342c")
    @add
    def tally_desk(m):
        """Everything owed, by everybody, in alphabetical order."""
        m.ao = .48; slab(m, (0, 0, .09), (3.02, 1.16, .10), shade(PW, .72), .018); slab(m, (0, 0, .55), (2.92, 1.06, .86), PW, .012); [J.panel(m, x, -.531, .54, .84, .60, PW) for x in (-.96, 0, .96)]; [m.lathe([(.05, .10), (.055, .13), (.040, .18), (.044, .80), (.055, .92)], shade(PW, 1.25), 9, (s * 1.46, -.53, 0), tex="grain") for s in (-1, 1)]
        slab(m, (0, 0, 1.005), (3.20, 1.36, .07), shade(PW, 1.30), .024); slab(m, (0, 0, 1.044), (2.72, .96, .012), "#24503a", .003, tex="cloth"); [m.ball((sx * 1.30, sy * .42, 1.048), .018, GOLD, (1, 1, .5), 1, tex="metal") for sx in (-1, 1) for sy in (-1, 1)]
        for k, (c, a, w) in enumerate((("#6a2430", 6, .50), ("#2a3a6a", -5, .44), ("#4a5a2a", 9, .40))): M = m.xf((-1.16, .12, 1.095 + .088 * k), (0, 0, a)); m.loft([[M @ Vector((x * w / 2, y * w * .36, z)) for x, y in SQ] for z in (-.042, .042)], c, tex="cloth"); m.loft([[M @ Vector((x * (w / 2 - .012) + .016, y * w * .366, z)) for x, y in SQ] for z in (-.030, .030)], PAPER, tex="flat")
        M = m.xf((.02, -.10, 1.053), (0, 0, -5))
        for s in (-1, 1): X = [0, .05, .14, .26, .35]; H = [.018, .048, .050, .038, .026]; m.loft([[M @ Vector((s * x, -.22 + .44 * v, h)) for x, h in zip(X, H)] + [M @ Vector((s * .35, -.22 + .44 * v, .0)), M @ Vector((0, -.22 + .44 * v, .0))] for v in ((0, 1) if s > 0 else (1, 0))], PAPER, tex="flat"); [m._add([M @ Vector((s * a, y, h)) for a, y, h in ((.06, q, .0512), (.06, q + .010, .0512), (.27 - .07 * (k % 3 == 2), q + .010, .0400), (.27 - .07 * (k % 3 == 2), q, .0400))], [(0, 1, 2, 3) if s < 0 else (3, 2, 1, 0)], INK, tex="flat") for k in range(9) for q in (.17 - .043 * k,)]
        m.lathe([(.055, 0), (.060, .012), (.056, .06), (.030, .075), (.032, .09)], "#1c2030", 12, (.70, .12, 1.05), tex="flat"); q = bend([(.70, .12, 1.12), (.73, .14, 1.26), (.80, .16, 1.40)], 3); rod(m, q, .005, PAPER, 4, "flat"); m.loft([[Vector(p) + Vector((-.028 * w, 0, -.02 * w)), Vector(p) + Vector((0, .004, 0)), Vector(p) + Vector((.030 * w, 0, .004 * w))] for p, w in zip(q[2:], [.5 + .5 * math.sin(math.pi * (k + 1) / (len(q) - 1)) for k in range(len(q) - 2)])], "#f4f0e6", tex="flat", closed=False)
        m.lathe([(.12, 0), (.125, .015), (.05, .035), (.024, .06), (.022, .24), (.05, .26)], BRASS, 14, (1.16, .10, 1.05), tex="metal"); m.lathe([(.050, .25), (.075, .29), (.085, .34), (.070, .39)], "#ffe6a0", 12, (1.16, .10, 1.05), mat="glow"); m.lathe([(.16, .36), (.155, .375), (.07, .455), (.03, .47)], "#2f6a4a", 14, (1.16, .10, 1.05), tex="flat"); [m.cyl((1.02 + .05 * i, -.30 + .03 * (i % 2), 1.05 + .0), .034, .034, .012 * (3 - i), GOLD, 11, base=True, tex="metal") for i in range(3)]
    @add
    def number_post(m):
        """PLEASE TAKE ONE. Nobody has ever seen it get to theirs."""
        m.ao = .42; m.lathe([(.25, 0), (.26, .02), (.24, .05), (.12, .09), (.06, .13)], FE, 16, tex="metal"); m.lathe([(.042, .10), (.036, .16), (.036, .98), (.060, 1.01), (.12, 1.04)], FEL, 11, tex="metal"); [m.ring((0, 0, z), .040, .009, BRASS, 11, 4, tex="metal") for z in (.30, .84)]; R = dye("#8f2f2a", "metal"); slab(m, (0, 0, 1.25), (.50, .30, .40), R, .040, tex="metal"); slab(m, (0, 0, 1.055), (.53, .33, .035), BRASS, .010, tex="metal"); slab(m, (0, 0, 1.448), (.44, .25, .03), shade(R, 1.2), .012, tex="metal")
        plate(m, m.xf((0, -.150, 1.33)), [(-.17, -.075), (.17, -.075), (.17, .075), (-.17, .075)], 0, .010, BRASS, "metal"); flat(m, m.xf((0, -.1615, 1.33)), [(-.15, -.057), (.15, -.057), (.15, .057), (-.15, .057)], PAPER); writing(m, m.xf((0, -.163, 1.33)), .24, (1, .7), "#8f2f2a", .045, .011); slab(m, (0, -.153, 1.175), (.25, .022, .050), BRASS, .006, tex="metal"); m.box((0, -.162, 1.175), (.19, .008, .016), INK, tex="flat")
        T = bend([(.0, -.162, 1.172), (.0, -.205, 1.155), (.004, -.215, 1.06), (.01, -.185, .985)], 3); m.loft([[Vector(p) + Vector((s * .072, 0, 0)) for s in (-1, 1)] for p in T], PAPER, tex="flat", closed=False); m.loft([[Vector(p) + Vector((s * .072, .003, 0)) for s in (1, -1)] for p in T], PAPER, tex="flat", closed=False); [m._add([Vector((x, -.2185, 1.045)), Vector((x + .018, -.2185, 1.045)), Vector((x + .018, -.2185, 1.105)), Vector((x, -.2185, 1.105))], [(0, 1, 2, 3)], "#8f2f2a", tex="flat") for x in (-.045, -.010, .025)]; m.lathe([(.06, 1.46), (.075, 1.48), (.070, 1.52), (.04, 1.555), (.01, 1.565)], GOLD, 14, tex="metal")
    @add
    def port_board(m):
        """Work, for anybody with a boat. Most of it is somebody else's."""
        m.ao = .42; [post(m, x, .02, 1.62, .045, DWOOD, False) for x in (-.50, .50)]; r = random.Random(5); [slab(m, (0, .0, .86 + .148 * i), (.96, .045, .142), shade(WOOD, r.uniform(.84, 1.08)), .006) for i in range(5)]
        for (a, b) in (((-.58, 1.54), (0, 1.86)), ((.58, 1.54), (0, 1.86))): beam(m, (a[0], 0, a[1]), (b[0], 0, b[1]), .020, .15, "#3f7a94", "grain", Vector((0, 1, 0))); [beam(m, (a[0], y, a[1] - .022), (b[0], y, b[1] - .022), .014, .012, "#e8dcc0") for y in (-.152, .152)]
        m.ball((0, -.155, 1.88), .040, GOLD, sub=2, tex="metal"); plate(m, m.xf((0, -.02, 1.64)), [(-.30, -.06), (.30, -.06), (.16, .08), (0, .15), (-.16, .08)], 0, .02, "#2f5a74", "grain"); m.ring((0, -.048, 1.675), .034, .008, GOLD, 10, 4, (90, 0, 0), tex="metal"); rod(m, [(0, -.048, 1.66), (0, -.048, 1.585)], .007, GOLD, 5, "metal"); rod(m, bend([(-.045, -.048, 1.61), (0, -.048, 1.580), (.045, -.048, 1.61)], 2), .007, GOLD, 5, "metal")
        [note(m, m.xf((x, -.026, z), (0, a, 0)), w, h, rows, c) for x, z, a, w, h, rows, c in ((-.32, 1.36, 5, .22, .25, (1, .8, .9, .5), PAPER), (-.02, 1.30, -4, .24, .28, (1, .6, .9), "#f0dfa8"), (.30, 1.36, -7, .22, .25, (.8, 1, .7, .9), PAPER), (-.22, 1.00, -5, .25, .23, (1, .9, .4), "#e8d0a8"), (.22, 1.01, 8, .22, .26, (.9, 1, .6, .8), PAPER))]; rod(m, bend([(.50, -.05, 1.50), (.58, -.08, 1.20), (.50, -.07, .92)], 3), .012, ROPE, 5, "cloth")
    @add
    def name_shelf(m):
        """Names, waiting for somebody to come back for them."""
        m.ao = .44; W = dye("#5f4a3c", "grain"); [slab(m, (s * .80, .13, .74), (.07, .26, 1.48), W, .010) for s in (-1, 1)]; slab(m, (0, .245, .74), (1.56, .025, 1.44), shade(W, .72), .004); [slab(m, (0, .13, z), (1.56, .25, .045), shade(W, 1.12), .008) for z in (.05, .42, .80, 1.16)]; slab(m, (0, .12, 1.50), (1.76, .30, .05), shade(W, 1.25), .014); r = random.Random(6)
        for k, z in enumerate((.072, .442, .822, 1.182)):
            x = -.70
            while x < .62:
                w = r.uniform(.11, .19); h = r.uniform(.17, .27); c = shade(("#8a8780", "#a09a8c", "#77746e", "#b0a894")[r.randrange(4)], r.uniform(.9, 1.1)); M = m.xf((x + w / 2, .10, z), (r.uniform(4, 10), 0, r.uniform(-4, 4))); m.loft([[M @ Vector((a * w / 2, y, b)) for a, b in ((-1, 0), (1, 0), (1, h * .72), (.7, h * .93), (0, h), (-.7, h * .93), (-1, h * .72))] for y in (.030, -.022)], c, tex="rock"); writing(m, M @ m.xf((0, -.0235, h * .52)), w * .66, (1, .7), shade(c, .45), .045, .008); x += w + r.uniform(.03, .08)
        m.lathe([(.05, 0), (.055, .01), (.02, .02), (.018, .04)], BRASS, 10, (.70, .06, 1.182), tex="metal"); m.cyl((.70, .06, 1.22), .020, .018, .09, "#efe6cf", 8, base=True, tex="flat")

    # ------------------------------------------------ chests, and things to hit
    @add
    def toll_chest(m):
        """What the dead paid to come in. None of them has ever asked for it back."""
        m.ao = .48; c = dye("#4a4550", "metal"); J.stone(m, (0, 0, .07), (1.70, .94, .14), DSTONE, 4, .04); J.stone(m, (0, .01, .20), (1.54, .80, .14), STONE, 5, .04); slab(m, (0, .02, .54), (1.40, .70, .54), c, .016, tex="metal")
        n = 11; A = lambda x, q, dz=0: [Vector((x, .02 - q * cos(180 * i / (n - 1)), .815 + dz + q * .98 * sin(180 * i / (n - 1)))) for i in range(n)]; m.loft([A(-.70, .345), A(.70, .345)], shade(c, 1.15), tex="metal"); slab(m, (0, .02, .813), (1.43, .73, .035), shade(c, .6), .006, tex="metal")
        for x in (-.50, .50): m.loft([A(x - .050, .362), A(x + .050, .362)], GOLD, tex="metal"); slab(m, (x, .02, .54), (.10, .735, .55), GOLD, .008, tex="metal"); [m.ball((x, -.352, z), .018, BRASS, (1, .6, 1), 1, tex="metal") for z in (.34, .50, .66)]; [m.ball((x, .02 - .368 * cos(a), .815 + .362 * sin(a)), .018, BRASS, sub=1, tex="metal") for a in (25, 55, 90, 125)]
        plate(m, m.xf((0, -.335, .80)), [(-.15, -.14), (.15, -.14), (.17, .02), (.12, .14), (-.12, .14), (-.17, .02)], 0, .04, GOLD, "metal"); m.ball((0, -.395, .825), .070, "#e8e0c8", (.95, .75, 1.05), 2, tex="flat"); [m.ball((s * .026, -.440, .835), .018, "#1a171c", (1, .6, 1.1), 1, tex="flat") for s in (-1, 1)]; m.box((0, -.380, .715), (.018, .008, .06), "#1a171c", tex="flat")
        r = random.Random(3); [m.cyl((r.uniform(-.70, .70), r.uniform(-.46, -.38), .275), .034, .034, .010, GOLD, 10, (r.uniform(-8, 8), r.uniform(-8, 8), 0), base=True, tex="metal") for _ in range(6)]; [m.ring((s * .715, .02, .60), .085, .014, FEL, 13, 5, (0, 90, 0), tex="metal") for s in (-1, 1)]
    @add
    def archery_target(m):
        """The middle's in very good condition."""
        m.ao = .42; [beam(m, (s * .40, 0, 0), (s * .22, .06, 1.42), .032, .028, DWOOD) for s in (-1, 1)]; beam(m, (0, .42, 0), (0, .09, 1.30), .030, .028, DWOOD); beam(m, (-.36, .02, .32), (.36, .02, .32), .026, .020, WOOD); M = m.xf((0, -.03, .86), (-7, 0, 0)); n = 30; D = lambda q, y: [M @ Vector((q * cos(-360 * i / n), y, q * sin(-360 * i / n))) for i in range(n)]
        m.loft([D(.455, .075), D(.475, .055), D(.478, 0), D(.475, -.050), D(.455, -.070)], [dye("#d0a850", "straw"), dye("#b88f3c", "straw"), dye("#d0a850", "straw"), dye("#b88f3c", "straw")], tex="straw", caps=(True, False)); [m.loft([D(q0, y), D(q1, y - .0005)], c, tex="cloth", caps=(False, k == 4)) for k, (q0, q1, y, c) in enumerate(((.455, .37, -.071, "#f0e8d2"), (.37, .28, -.072, "#3a4a7a"), (.28, .19, -.073, "#f0e8d2"), (.19, .09, -.074, "#c8402f"), (.09, .001, -.075, "#ecc040")))]
        for x, z, a, b in ((.24, .20, 5, 8), (-.30, -.10, -8, -4), (.12, -.34, 4, -7)):
            p = M @ Vector((x, -.075, z)); d = (M.to_3x3() @ Vector((math.sin(math.radians(a)), -1, math.sin(math.radians(b))))).normalized(); rod(m, [p, p + d * .34], .009, WOOD, 6); s = d.cross(Vector((0, 0, 1))).normalized(); u = s.cross(d)
            for v in (u, (s * .87 - u * .5), (-s * .87 - u * .5)): q = p + d * .33; m._add([q - d * .10 + v * .006, q - d * .075 + v * .036, q + d * .005 + v * .036, q + d * .0 + v * .006], [(0, 1, 2, 3), (3, 2, 1, 0)], "#c8483c" if v is u else "#f0e8d2", tex="flat")
        [m.ring(tuple(M @ Vector((s * .22, .02, .40))), .034, .008, ROPE, 8, 4, (0, 90, 0), tex="cloth") for s in (-1, 1)]
    @add
    def hall_gong(m):
        """Once for supper, twice for trouble, three times for somebody's birthday."""
        m.ao = .42; [post(m, s * .70, 0, 1.52, .060, DWOOD, False) for s in (-1, 1)]; [beam(m, (s * .70, -.22, .035), (s * .70, .22, .035), .055, .035, DWOOD) for s in (-1, 1)]; m.loft([[Vector((x, y, 1.60 + z + .16 * abs(x) ** 3)) for y, z in ((-.07, -.07), (.07, -.07), (.07, .07), (-.07, .07))] for x in (-.88, -.6, -.3, 0, .3, .6, .88)], DWOOD, tex="grain"); [m.lathe([(.075, 0), (.08, .015), (.05, .05), (.01, .06)], GOLD, 10, (s * .88, 0, 1.71), (0, 90 * s, 0), tex="metal") for s in (-1, 1)]; [beam(m, (s * .64, 0, 1.20), (s * .44, 0, 1.55), .024, .020, WOOD) for s in (-1, 1)]
        [rod(m, [(s * .20, 0, 1.54), (s * .19, -.01, 1.36)], .010, "#7a2f3a", 5, "cloth") for s in (-1, 1)]; m.lathe([(.44, .035), (.455, .02), (.45, -.01), (.40, .002), (.34, .012), (.20, .020), (.16, .024), (.11, .055), (.04, .068), (.004, .070)], [shade(BRASS, .8), BRASS, shade(BRASS, .8), GOLD, shade(GOLD, .88), GOLD, BRASS, GOLD, GOLD], 30, (0, -.02, .94), (90, 0, 0), tex="metal"); [m.ring((0, -.034, .94), q, .006, shade(BRASS, .7), 28, 4, (90, 0, 0), tex="metal") for q in (.25, .37)]
        rod(m, [(.60, -.13, .34), (.64, -.09, .98)], .014, WOOD, 6); m.ball((.60, -.132, .30), .062, "#7a2f3a", (1, 1, 1.1), 2, tex="cloth"); m.ring((.60, -.132, .345), .030, .008, GOLD, 9, 4, tex="metal"); m.box((.655, -.075, .98), (.03, .05, .02), FE, tex="metal")

    # ------------------------------------------------ to hang things from
    @add
    def crane(m):
        """It has only dropped one. They still talk about it, quietly, near the dent."""
        m.ao = .44; slab(m, (0, 0, .06), (.50, .50, .12), DWOOD, .016); post(m, 0, 0, 2.36, .095, DWOOD, False); [beam(m, (a, b, .08), (a * .25, b * .25, .62), .032, .032, WOOD) for a, b in ((.24, 0), (-.24, 0), (0, .24))]; beam(m, (0, .30, 2.42), (0, -1.76, 2.42), .070, .070, WOOD, up=Vector((0, 0, 1))); beam(m, (0, -.06, 1.50), (0, -.98, 2.36), .042, .042, DWOOD, up=Vector((1, 0, 0))); [slab(m, (0, y, 2.42), (.155, .07, .155), FE, .006, tex="metal") for y in (-.98, .0, -1.70)]
        m.ring((0, -1.60, 2.30), .075, .022, FEL, 14, 6, (0, 90, 0), tex="metal"); m.cyl((0, -1.60, 2.30), .014, .014, .12, FE, 7, (0, 90, 0), tex="metal"); m.ring((0, .20, 2.32), .06, .018, FEL, 12, 6, (0, 90, 0), tex="metal"); rod(m, [(0, -1.675, 2.30), (0, -1.675, 1.62)], .012, ROPE, 5, "cloth"); rod(m, [(0, -1.60, 2.385), (0, .20, 2.385), (0, .262, 2.32), (0, .16, 1.10)], .012, ROPE, 5, "cloth"); m.lathe([(.06, -.10), (.07, -.09), (.045, -.07), (.045, .07), (.07, .09), (.06, .10)], WOOD, 11, (0, .15, 1.02), (0, 90, 0), tex="grain"); beam(m, (.12, .15, 1.02), (.12, .25, 1.10), .012, .014, FE, "metal", Vector((1, 0, 0))); rod(m, [(.12, .25, 1.10), (.20, .25, 1.10)], .016, WOOD, 6)
        m.ball((0, -1.675, 1.60), .035, FE, sub=1, tex="metal"); [rod(m, [(0, -1.675, 1.59), (x * .22, -1.675 + y * .22, 1.40)], .009, ROPE, 4, "cloth") for x, y in SQ]; r = random.Random(4)
        for z in (.98, 1.10, 1.22, 1.34): m.loft([[Vector((x * .235, -1.675 + y * .235, z + e)) for x, y in SQ] for e in (-.055, .055)], shade("#a87f4a", r.uniform(.86, 1.10)), tex="grain")
        [m.loft([[Vector((x * .235 + a * .028, -1.675 + y * .235 + b * .028, z)) for a, b in SQ] for z in (.915, 1.405)], shade("#a87f4a", .74), tex="grain") for x, y in SQ]
    @add
    def washing(m):
        """Dry since Tuesday. Nobody's brought it in."""
        m.ao = .36
        for s in (-1, 1): rod(m, bend([(s * 1.30, 0, 0), (s * 1.31, .01, .85), (s * 1.30, 0, 1.68)], 2), .034, dye("#7d6248", "bark"), 7, "bark"); m.ring((s * 1.30, 0, 1.60), .042, .009, ROPE, 8, 4, tex="cloth"); rock(m, (s * 1.30, -.03, .02), .09, "#8a867c", 6 + s)
        Z = lambda x: 1.61 - .085 * (1 - (x / 1.30) ** 2); rod(m, [(x, 0, Z(x)) for x in [-1.30 + .26 * k for k in range(11)]], .008, ROPE, 4, "cloth")
        def cloth(x, w, h, cols, cut=None):
            n = 4; X = [x - w / 2 + w * i / n for i in range(n + 1)]; sheet(m, [[(a + (cut(1 - k / 4) if cut else 0) * (a - x), .026 * math.sin(i * 1.9 + x * 5) * (1 - k / 4) - .008, Z(a) - h * (1 - k / 4)) for i, a in enumerate(X)] for k in range(5)], None, lambda k, i: dye(cols[k % len(cols)] if len(cols) > 1 else cols[0], "cloth")); [m.box((a, 0, Z(a) + .010), (.016, .032, .055), "#d8b070", tex="grain") for a in (X[0] + .03, X[-1] - .03)]
        cloth(-.94, .36, .46, ["#e8683a"]); cloth(-.48, .34, .58, ["#f0e2b8"], lambda t: .30 * t); cloth(.0, .40, .40, ["#4a96a4", "#4a96a4", "#e8e0c8", "#4a96a4"]); cloth(1.02, .28, .48, ["#9a5a9a"], lambda t: -.10 * t)
        for x in (.38, .58): z = Z(x); m.loft([[Vector((x + p.x + dx, p.y, zz)) for p in oval((0, 0, 0), a, a * .5, 8)] for a, zz, dx in ((.040, z - .01, 0), (.036, z - .16, 0), (.040, z - .22, .01), (.036, z - .255, .05), (.016, z - .260, .10))], lambda k, i: dye(("#f0ead8", "#c8483c")[k == 0], "cloth"), tex="cloth")
    @add
    def hammock(m):
        """Property of whoever's asleep in it."""
        m.ao = .36; [rod(m, bend([(s * 1.0, 0, 0), (s * 1.0, .01, .75), (s * .97, 0, 1.48)], 2), .052, dye("#6d5540", "bark"), 8, "bark") for s in (-1, 1)]; [m.ring((s * .975, 0, 1.28 + .02 * k), .060, .012, ROPE, 10, 5, tex="cloth") for s in (-1, 1) for k in range(2)]; n = 12; L = .66
        Zc = lambda x: .60 + .40 * (abs(x) / L) ** 2.0; W = lambda x: .24 * (1 - (abs(x) / L) ** 3 * .55); rows = [[(x, W(x) * u, Zc(x) + .13 * abs(u) ** 2 * (1 - .5 * abs(x) / L)) for x in [-L + 2 * L * i / n for i in range(n + 1)]] for u in (-1, -.6, -.2, .2, .6, 1)]; sheet(m, rows, None, lambda k, i: dye("#b8344a" if k % 2 == 0 else "#ecd8a0", "cloth"))
        for s in (-1, 1): [rod(m, [(s * L, W(L) * u, Zc(L) + .13 * u * u * .5), (s * .94, 0, 1.29)], .006, ROPE, 4, "cloth") for u in (-1, -.5, 0, .5, 1)]; rod(m, [(s * L, -W(L) - .02, Zc(L) + .07), (s * L, W(L) + .02, Zc(L) + .07)], .013, WOOD, 6)
        J.cushion(m, (-.40, 0, .80), (.22, .30, .09), dye("#f0e8d8", "cloth"), (0, 24, 0)); sheet(m, [[(.12 + .16 * u, -.235 - .010 * k, .72 - .075 * k - .02 * math.sin(u * 3 + k)) for u in (0, .5, 1)] for k in (4, 3, 2, 1, 0)], dye("#3f7a86", "cloth"))

    # ------------------------------------------------ gates, stones and the rest
    @add
    def gate_bar(m):
        """It goes up. Then it comes down again, usually on somebody's hat."""
        m.ao = .40; W = "#e8e2d4"
        for s in (-1, 1): post(m, s * 1.88, 0, 1.06, .070, DWOOD); rock(m, (s * 1.88, -.06, .04), .13, "#8a867c", 5 + s); m.ring((s * 1.88, 0, .40), .092, .010, FE, 4, 4, (0, 0, 45), tex="metal")
        n = 10; [m.loft([[Vector((-1.86 + 3.72 * (i + t) / n, y, .93 + z)) for y, z in ((-.045, -.062), (.045, -.062), (.045, .062), (-.045, .062))] for t in (0, 1)], dye(("#b8342c", W)[i % 2], "grain"), tex="grain", caps=(i == 0, i == n - 1)) for i in range(n)]; [slab(m, (s * 1.83, -.055, .93), (.12, .05, .17), FE, .006, tex="metal") for s in (-1, 1)]; m.cyl((-1.83, -.03, .93), .026, .026, .20, FEL, 9, (90, 0, 0), tex="metal")
        M = m.xf((0, -.075, .60), (0, -1.5, 0)); plate(m, M, [(-.44, -.17), (.44, -.17), (.44, .17), (-.44, .17)], -.012, .014, WOOD, "grain"); plate(m, M, [(-.40, -.135), (.40, -.135), (.40, .135), (-.40, .135)], .014, .018, PAPER, "flat"); writing(m, M @ m.xf((0, -.0195, 0)), .62, (1, .72), "#8f2f2a", .115, .024); [rod(m, [M @ Vector((s * .34, 0, .17)), (s * .34, -.01, .87)], .008, ROPE, 4, "cloth") for s in (-1, 1)]
    @add
    def plank_pile(m):
        """Four kinds. Somebody has sorted them, and somebody else has been."""
        m.ao = .42; r = random.Random(4); C = ("#c8a060", "#d8a858", "#a8a868", "#c8683c"); [beam(m, (x, -.44, .035), (x, .44, .035), .035, .035, DWOOD, up=Vector((0, 0, 1))) for x in (-.52, .52)]
        for k in range(4):
            for i in range(3): y = -.29 + .29 * i + r.uniform(-.012, .012); dx = r.uniform(-.05, .05); a = r.uniform(-1.6, 1.6); M = m.xf((dx, y, .105 + .078 * k), (0, 0, a)); m.loft([[M @ Vector((x, b * .132, c * .033)) for b, c in SQ] for x in (-.76, .76)], shade(C[k], r.uniform(.88, 1.10)), tex="grain"); [m._add([M @ Vector((s * .7615, .10 * cos(t) * q, .0 + .024 * sin(t) * q)) for t in range(0, 360, 60)], [tuple(range(6)) if s > 0 else tuple(range(5, -1, -1))], shade(C[k], .72 if q > .6 else .9), tex="flat") for s in (-1, 1) for q in (.9,)]
        M = m.xf((.18, -.18, .405), (0, 0, 24)); m.loft([[M @ Vector((x, b * .10, c * .026)) for b, c in SQ] for x in (-.56, .56)], shade(C[1], 1.08), tex="grain")
    @add
    def slide_rock(m):
        """Push it. It'll go a lot further than you meant."""
        m.ao = .50; ores.stone(m, (0, 0, .36), .50, "#5f5b68", random.Random(8), 14, (1, 1, .92), -.38, .045); r = random.Random(2); n = 18; m.loft([[Vector((cos(360 * i / n) * q * (1 + .10 * math.sin(i * 1.3)) + .01, sin(360 * i / n) * q * .95 * (1 + .08 * math.sin(i * 1.9 + 1)), z - .035 * math.sin(i * 1.1) * (k == 0))) for i in range(n)] for k, (q, z) in enumerate(((.36, .60), (.39, .67), (.33, .755), (.18, .805), (.02, .815)))], "#eef5fa", tex="snow"); [m.lathe([(.022, 0), (.014, -.05), (.002, -.11 - .03 * (k % 2))], "#cfe8f4", 6, (.355 * cos(a), .340 * sin(a), .61), tex="snow") for k, a in enumerate((205, 245, 290, 330))]; [m.ball((x, y, .02), q, "#eef5fa", (1.3, 1, .5), 1, .08, tex="snow") for x, y, q in ((.36, -.26, .11), (-.38, -.20, .09))]
    @add
    def worn_stone(m):
        """It had a name on it. It's been trying to remember."""
        m.ao = .48; C = "#85847a"; M = m.xf((0, .06, 0), (-3, 5, 0)); q = [(-.29, -.05), (.29, -.05), (.30, .74), (.27, .90), (.18, 1.02), (.04, 1.06), (-.12, 1.03), (-.20, .93), (-.27, .88), (-.29, .70)]; m.loft([[M @ Vector((x * k, y, .50 + (z - .50) * k)) for x, z in q] for k, y in ((.94, .10), (1.0, .075), (1.0, -.075), (.94, -.10))], C, tex="rock")
        N = M @ m.xf((0, -.1010, 0)); flat(m, N, [(-.20, .30), (.20, .30), (.20, .74), (.12, .85), (-.12, .85), (-.20, .74)], shade(C, .84), "rock"); [flat(m, N @ m.xf((0, -.0015, 0)), [(a, z), (b, z), (b, z + .022), (a, z + .022)], shade(C, .62)) for a, b, z in ((-.14, -.03, .70), (.02, .06, .70), (-.13, .09, .61), (-.12, -.06, .52), (.03, .12, .52), (-.08, .01, .43))]
        for x, y, z, r_, s in ((-.20, -.06, .50, .13, (1, .35, 1.4)), (.20, -.06, .20, .11, (1.2, .4, 1)), (.06, .05, 1.05, .13, (1.4, .8, .4)), (.31, .04, .62, .08, (.5, 1, 1.3))): m.ball(tuple(M @ Vector((x, y, z))), r_, MOSS, s, 1, .16, tex="grass")
        m.ball((0, .02, .0), .34, dye("#5a5048", "dirt"), (1.25, .85, .26), 2, .09, tex="dirt"); [m.loft([[Vector((x + o * h * .5 + w, -.16, h)), Vector((x + o * h * .5, -.168, h)), Vector((x + o * h * .5 - w, -.16, h))] for h, w in ((.0, .010), (.10, .011), (.20, .001))], "#6f9440", tex="grass", closed=False) for x, o in ((-.24, -.5), (-.21, .1), (-.18, .6), (.24, -.3), (.28, .5))]
    @add
    def birthday_slice(m):
        """Somebody's still coming back for it."""
        m.ao = .34; y0 = .42; m.lathe([(.10, .470), (.23, .478), (.25, .492), (.245, .497), (.20, .488)], "#efeade", 26, (0, y0, 0), tex="flat"); m.ring((0, y0, .4965), .225, .004, GOLD, 26, 4, tex="metal"); T = [(-.17, 0), (.10, -.115), (.155, -.07), (.17, 0), (.155, .07), (.10, .115)]; L = lambda q, z: [Vector((x * q + .0, y0 + y * q, z)) for x, y in T]
        for a, b, q, c in ((.489, .553, 1.0, "#e0b060"), (.553, .572, 1.012, "#c8364a"), (.572, .636, 1.0, "#e0b060"), (.636, .655, 1.015, "#f8f0e6"), (.655, .672, .985, "#f8f0e6")): m.loft([L(q, a), L(q, b)], c, tex="flat")
        for k in range(3): x, y = ((.10, -.055), (.135, 0), (.10, .055))[k]; m.lathe([(.022, 0), (.026, .010), (.014, .022), (.004, .034)], "#f8f0e6", 9, (x, y0 + y, .670), tex="flat"); m.ball((x, y0 + y, .706), .010, "#c8364a", sub=1, tex="flat")
        rod(m, [(.02, y0, .665), (.02, y0, .800)], .010, "#e88aa0", 7, "flat"); [m.ring((.02, y0, z), .0105, .003, "#fff4f4", 7, 4, (16, 0, 0), tex="flat") for z in (.70, .73, .76)]; m.lathe([(.004, .795), (.018, .815), (.020, .830), (.012, .855), (.001, .882)], "#ffd060", 8, (.02, y0, 0), mat="glow"); [m.ball((x, y0 + y, .497), .006, "#e0b060", sub=1, tex="flat") for x, y in ((-.19, .06), (-.14, .14), (.19, .10), (.06, -.18))]
    SA, SB = "#d2b283", "#e6d0a2"
    @add
    def sands_drum(m):
        """Two pieces of something tall. It's been asked to wait."""
        m.ao = .50; n = 20
        for (x, y, r_, l, a, col) in ((0, 0, .30, .62, 20, SA), (.52, .30, .285, .50, -35, SB)):
            M = m.xf((x, y, r_ - .015), (90, 0, a)); S = lambda q, z: [M @ Vector((cos(360 * i / n) * q * (1 if i % 2 else .955), sin(360 * i / n) * q * (1 if i % 2 else .955), z)) for i in range(n)]; m.loft([S(r_ * .94, -l / 2), S(r_, -l / 2 + .02), S(r_, l / 2 - .02), S(r_ * .94, l / 2)], lambda k, i, col=col: shade(col, (1.03 if i % 2 else .90) if k == 1 else .8), tex="rock")
            for s in (-1, 1): m.loft([[M @ Vector((cos(30 * i) * .055, sin(30 * i) * .055, s * (l / 2 + e))) for i in range(12)] for e in ((-.001, .004) if s > 0 else (.004, -.001))], shade(col, .55), tex="rock")
            m.lathe([(r_ + .001, -.045), (r_ + .006, 0), (r_ + .001, .045)], ("#2f7f86", "#9a3038")[col == SB], n, (x, y, r_ - .015), (90, 0, a), tex="flat")
        rock(m, (-.45, .30, .08), .21, SA, 4); rock(m, (-.38, -.28, .03), .09, SB, 5); [m.ball((x, y, .0), q, dye("#d8bc80", "dirt"), s, 2, .08, tex="dirt") for x, y, q, s in ((.02, .30, .38, (1.3, .8, .26)), (.62, .06, .26, (1.3, .8, .24)))]
    @add
    def sands_trough(m):
        """For camels. They leave you some, if you ask nicely."""
        m.ao = .50; T = lambda a, b, z: [Vector((x * a, y * b, z)) for x, y in SQ]; m.loft([T(.72, .27, .0), T(.75, .30, .04), T(.74, .29, .44), T(.76, .31, .46), T(.76, .31, .52), T(.63, .19, .52), T(.60, .165, .30)], [shade(SA, .9), SA, SB, SB, SB, shade(SA, .7)], tex="rock"); m._add(T(.615, .178, .445), [(0, 1, 2, 3)], "#3f8ab0", tex="flat"); [m.ring((x, 0, .4475), q, .006, "#a8dcf0", 16, 4, scale=(1, .8, 1), tex="flat") for x, q in ((-.20, .09), (.24, .12), (.24, .06))]
        for i in range(5): x = -.52 + .26 * i; M = m.xf((x, -.2965, .24)); plate(m, M, [(-.105, -.13), (.105, -.13), (.105, .13), (-.105, .13)], -.002, .006, "#e8d8b0", "rock"); flat(m, M @ m.xf((0, -.0075, 0)), [(-.05, -.09), (.0, -.11), (.05, -.09), (.05, .04), (.0, .10), (-.05, .04)], ("#2f7f86", "#9a3038", "#33427a")[i % 3])
        m.ball((-.30, .30, .0), .24, dye("#d8bc80", "dirt"), (1.4, .7, .26), 2, .08, tex="dirt")
    @add
    def sands_saltheap(m):
        """Good with everything, if you've got anything."""
        m.ao = .36; S = "#f0ede6"; n = 22; m.loft([[Vector((cos(360 * i / n) * q * (1 + .06 * math.sin(i * 1.2 + z * 7)), sin(360 * i / n) * q * (1 + .05 * math.sin(i * 1.7)), z)) for i in range(n)] for q, z in ((.62, -.02), (.57, .07), (.44, .26), (.28, .46), (.13, .62), (.02, .68))], lambda k, i: shade(S, 1.0 - .012 * k), tex="snow"); r = random.Random(4)
        for k in range(11): a = r.uniform(0, 360); z = r.uniform(.05, .48); q = .60 - z * .78; ores.crystal(m, Vector((cos(a) * q, sin(a) * q, z)), Vector((cos(a), sin(a), .9)).normalized(), r.uniform(.05, .10), .030, "#f6f4ff", 4, "#ffffff")
        a, b = Vector((.18, -.20, .36)), Vector((.42, -.50, .80)); d = (b - a).normalized(); rod(m, [a, b], .016, WOOD, 6); s = d.cross(Vector((0, 0, 1))).normalized(); u = s.cross(d); m.loft([[a + d * h + s * w * i + u * .007 * j for i, j in SQ] for h, w in ((-.16, .05), (-.10, .075), (.03, .070), (.05, .02))], WOOD, tex="grain")
