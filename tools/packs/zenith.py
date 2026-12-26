"""Things people come a long way to look at: the lighthouse, thrones, the stone kings and the door that they guard, columns, an anchor. Everything faces -y."""

def props(P, g):
    import math, random, ores
    from types import SimpleNamespace
    from mathutils import Vector
    from blender_lib import dye, oval, tube, bend, mix
    WOOD, DWOOD, STONE, DSTONE, IRON, shade = g["WOOD"], g["DWOOD"], g["STONE"], g["DSTONE"], g["IRON"], g["shade"]
    J = SimpleNamespace(**g["JOINERY"]); add, slab, sheet, knob, sin, cos = J.add, J.slab, J.sheet, J.knob, J.sin, J.cos
    BRASS, GOLD, STEEL, FE, FEL = J.BRASS, J.GOLD, J.STEEL, J.FE, J.FEL; MOSS = "#5f7f34"; PAPER = "#f2ead6"; INK = "#4a3a30"; BONE = "#e8e0c8"
    def rod(m, pts, r, col, n=7, tex="grain"): m.loft(tube(pts, r if isinstance(r, list) else [r] * len(pts), n), col, tex=tex)
    def rock(m, at, r, col, seed, s=(1, 1, .8), n=8, worn=.055, low=None): return ores.stone(m, at, r, col, random.Random(seed), n, s, low if low is not None else -at[2] - .02, worn)
    def plate(m, M, pts, d0, d1, col, tex="rock"): m.loft([[M @ Vector((x, -d, z)) for x, z in pts] for d in (d0, d1)], col, tex=tex)
    def star(m, M, r, d, cols, n=8, lit=False):
        m._add([M @ Vector((r * (1 if i % 2 == 0 else .42) * sin(180 * i / n), 0, r * (1 if i % 2 == 0 else .42) * cos(180 * i / n))) for i in range(n * 2)] + [M @ Vector((0, -d, 0))], [((i + 1) % (n * 2), i, n * 2) for i in range(n * 2)], [cols[i % 2] for i in range(n * 2)], tex="flat", lit=lit)

    # ------------------------------------------------ by the sea
    @add
    def lighthouse(m):
        """It has never missed a night. It has missed a few boats."""
        m.ao = .52; n = 28; W = dye("#efe8d6", "plaster"); R = dye("#b8332c", "plaster"); S1 = "#8d897f"; Rz = lambda z: 1.0 - .36 * (z / 4.4) ** .82
        m.lathe([(1.02, 0), (1.04, .04), (1.04, .30), (1.00, .34)], S1, n, tex="rock"); [m.lathe([(Rz(a) - (.002 if k else 0), a), (Rz((a + b) / 2), (a + b) / 2), (Rz(b), b)], (W, R)[k % 2], n, tex="plaster") for k, (a, b) in enumerate(((.34, 1.10), (1.10, 1.95), (1.95, 2.78), (2.78, 3.58), (3.58, 4.36)))]
        m.lathe([(.66, 4.30), (.72, 4.36), (.84, 4.42), (.90, 4.46), (.90, 4.56), (.86, 4.58)], [S1, shade(S1, 1.1), S1, shade(S1, 1.2), shade(S1, 1.25)], n, tex="rock")
        for k in range(14): a = 360 * k / 14; rod(m, [(.855 * cos(a), .855 * sin(a), 4.56), (.855 * cos(a), .855 * sin(a), 4.93)], .015, FE, 5, "metal"); M = m.xf((0, 0, 0), (0, 0, a + 12)); m.loft([[M @ Vector((x, y, z)) for y, z in ((-.66, 4.20), (-.68, 4.38), (-.86, 4.44), (-.86, 4.40))] for x in (-.028, .028)], shade(S1, .9), tex="rock")
        for z in (4.75, 4.93): m.ring((0, 0, z), .855, .017, FE, 28, 5, tex="metal")
        m.lathe([(.47, 4.56), (.48, 4.60), (.48, 4.74), (.45, 4.76)], R, 16, tex="plaster"); m.cyl((0, 0, 4.76), .435, .435, .62, "#bfe0e6", 16, base=True, tex="flat", lit=True)
        for k in range(8): a = 45 * k + 11; rod(m, [(.452 * cos(a), .452 * sin(a), 4.74), (.452 * cos(a), .452 * sin(a), 5.40)], .016, FE, 5, "metal")
        for z in (4.97, 5.18): m.ring((0, 0, z), .450, .011, FE, 16, 4, tex="metal")
        m.ball((0, 0, 5.07), .30, "#fff2b0", mat="glow"); m.lathe([(.50, 5.36), (.54, 5.39), (.54, 5.43), (.46, 5.50), (.36, 5.60), (.22, 5.71), (.10, 5.78), (.075, 5.80), (.085, 5.84), (.05, 5.89), (.012, 5.91)], [FE, R, R, shade(R, .92), R, shade(R, 1.08), R, BRASS, BRASS, BRASS], 20, tex="metal"); rod(m, [(0, 0, 5.90), (0, 0, 6.14)], .009, FE, 5, "metal"); plate(m, m.xf((0, 0, 0)), [(-.15, 6.02), (.02, 6.00), (.13, 6.05), (.02, 6.08), (-.15, 6.09), (-.11, 6.055)], -.006, .006, GOLD, "metal")
        for a, z in ((20, 1.50), (-28, 2.40), (32, 3.20), (150, 2.0), (210, 3.0)):       # windows, going up with the stairs
            M = m.xf((0, 0, 0), (0, 0, a)) @ m.xf((0, -Rz(z) - .005, z), (-3, 0, 0)); arch = lambda q: [(-.095 * q, -.14 * q), (.095 * q, -.14 * q), (.095 * q, .06 * q)] + [(.095 * q * cos(t), .06 * q + .095 * q * sin(t)) for t in (36, 72, 108, 144)] + [(-.095 * q, .06 * q)]
            plate(m, M, arch(1.45), -.03, .028, shade(W, .86)); plate(m, M, arch(1.0), .010, .032, "#ffe08a" if a in (20, 32) else "#3a5a70", "flat"); m.loft([[M @ Vector((x, -.040, zz)) for x in (-.010, .010)] for zz in (-.14, .15)], FE, tex="flat", closed=False); plate(m, M, [(-.16, -.215), (.16, -.215), (.16, -.180), (-.16, -.180)], -.03, .060, S1)
        Y = -.985; plate(m, m.xf((0, Y, 0)), [(-.36, .0), (.36, .0), (.36, 1.02), (.24, 1.22), (0, 1.32), (-.24, 1.22), (-.36, 1.02)], -.22, .055, shade(W, .92), "plaster"); plate(m, m.xf((0, Y, 0)), [(-.24, .14), (.24, .14), (.24, .90), (.17, 1.04), (0, 1.12), (-.17, 1.04), (-.24, .90)], .03, .075, "#2f6a78", "grain")
        for x in (-.12, 0, .12): m._add([(x - .004, Y - .0765, .16), (x + .004, Y - .0765, .16), (x + .004, Y - .0765, 1.02), (x - .004, Y - .0765, 1.02)], [(0, 1, 2, 3)], "#1f4a56", tex="flat")
        knob(m, .17, Y - .076, .56, .026); slab(m, (0, Y - .14, .070), (.80, .34, .14), S1, .020, tex="rock"); slab(m, (0, Y - .02, .118), (.62, .18, .05), shade(S1, 1.1), .012, tex="rock"); rod(m, bend([(.32, Y - .05, 1.08), (.40, Y - .20, 1.14), (.40, Y - .22, 1.02)], 2), .012, FE, 5, "metal"); m.ball((.40, Y - .22, .97), .050, "#ffd070", sub=2, mat="glow")
        m.ring((-.62, -.80, .62), .15, .035, "#e8e2d4", 18, 7, (90, 0, 38), tex="flat"); [m.ring((-.62, -.80, .62), .15, .037, R, 18, 7, (90, a, 38), arc=.12, tex="flat") for a in (0, 90, 180, 270)]
    @add
    def great_anchor(m):
        """Nobody knows what ship it came off, or what the ship did about it."""
        m.ao = .46; c = "#5f666e"; r_ = "#8a5a3c"; rod(m, [(0, 0, .20), (0, 0, .70), (0, 0, 1.62)], [.088, .074, .058], c, 10, "metal"); m.ball((0, 0, 1.64), .078, c, sub=2, tex="metal"); m.ring((0, 0, 1.80), .125, .026, c, 20, 8, (90, 0, 14), tex="metal")
        A = bend([(-.70, 0, .72), (-.56, 0, .36), (0, 0, .13), (.56, 0, .36), (.70, 0, .72)], 4); m.loft(tube(A, [.040 + .048 * math.sin(math.pi * k / (len(A) - 1)) for k in range(len(A))], 10), lambda k, i: mix(c, r_, .35 if (k * 5 + i) % 4 == 0 else .08), tex="metal")
        for s in (-1, 1): plate(m, m.xf((s * .665, 0, .70), (0, s * -22, 0)), [(-.155, -.13), (0, -.085), (.155, -.13), (.055, .10), (0, .24), (-.055, .10)], -.030, .030, shade(c, 1.08), "metal")
        m.loft([[Vector((x, y, 1.36 + z)) for y, z in ((-.060, -.060), (.060, -.060), (.060, .060), (-.060, .060))] for x in (-.60, .60)], DWOOD, tex="grain"); [m.loft([[Vector((x + e, y, 1.36 + z)) for y, z in ((-.068, -.068), (.068, -.068), (.068, .068), (-.068, .068))] for e in (-.030, .030)], FE, tex="metal") for x in (-.46, -.12, .12, .46)]
        q = bend([(.03, -.12, 1.74), (.10, -.12, 1.30), (-.10, -.11, .92), (.12, -.10, .56), (.02, -.24, .18), (.26, -.42, .045), (.60, -.34, .045)], 3)
        for k in range(0, len(q) - 1): p = Vector(q[k]); d = Vector(q[k + 1]) - p; o = Vector((0, 0, 1)).rotation_difference(d.normalized()).to_euler(); m.ring(tuple(p + d * .5), .072, .017, FEL, 10, 5, (math.degrees(o.x) + 90, math.degrees(o.y), math.degrees(o.z) + 90 * (k % 2)), tex="metal")
        for x, z, s in ((-.30, .30, 1), (-.22, .235, .8), (.36, .335, .9), (.06, .22, .7)): m.lathe([(.032 * s, 0), (.022 * s, .024 * s), (.010 * s, .026 * s)], "#e8e4d8", 7, (x, -.07, z), (80, 0, 0), tex="flat")
        m.ball((-.03, .02, .03), .30, dye("#d8c08a", "dirt"), (1.7, .9, .22), 2, .08, tex="dirt")
    @add
    def flotsam(m):
        """Finders keepers. Losers, mostly, are at the bottom."""
        m.ao = .42; r = random.Random(5); M = m.xf((-.12, .10, .13), (96, 12, 24))
        m.loft([[M @ Vector((cos(30 * i) * q, sin(30 * i) * q, z)) for i in range(12)] for q, z in ((.20, -.33), (.255, -.18), (.270, 0), (.255, .18), (.20, .33), (.18, .33), (.18, .29))], lambda k, i: shade(WOOD, (.86, 1.04, .94)[i % 3]), tex="grain", caps=(True, True)); [m.loft([[M @ Vector((cos(30 * i) * (q + e), sin(30 * i) * (q + e), z + d)) for i in range(12)] for e, d in ((0, -.028), (.012, -.026), (.012, .026), (0, .028))], FEL, tex="metal", caps=(False, False)) for q, z in ((.232, -.26), (.264, -.08), (.264, .08), (.232, .26))]
        N = m.xf((-.60, -.30, .10), (14, -9, 20)); m.loft([[N @ Vector((sx * w, sy * w, z)) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for w, z in ((.19, -.19), (.20, -.17), (.20, .17), (.19, .19))], "#a87f4a", tex="grain"); [m.loft([[N @ Vector((sx * .208, sy * .208, z + e)) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for e in (-.026, .026)], shade("#a87f4a", .72), tex="grain") for z in (-.15, .15)]
        for a, b, w in (((.10, -.50, .02), (1.12, -.62, .06), .085), ((-.10, .55, .015), (.62, .74, .05), .070), ((.28, .10, .05), (.98, .32, .02), .062)): a, b = Vector(a), Vector(b); d = (b - a).normalized(); s = Vector((-d.y, d.x, 0)); m.loft([[p + s * w * u + Vector((0, 0, h)) for u, h in ((-1, -.018), (1, -.018), (1, .018), (-1, .018))] for p in (a, a.lerp(b, .5) + Vector((0, 0, .012)), b)], shade(WOOD, r.uniform(.76, .98)), tex="grain")
        m.ring((.56, .02, .06), .30, .022, "#c8b07a", 26, 6, (4, 0, 0), tex="cloth"); m.ring((.52, .05, .10), .25, .022, "#b8a068", 24, 6, (-5, 3, 0), tex="cloth"); q = [(.30, -.20, .04), (.24, -.30, .05), (.34, -.40, .03)]; rod(m, bend(q, 3), .021, "#c8b07a", 6, "cloth")
        m.ball((.36, -.34, .06), .075, "#4a8a78", (1, 1, 1), 2, tex="flat"); m.ring((.36, -.34, .06), .074, .010, "#c8b07a", 14, 4, (30, 40, 0), tex="cloth"); m.lathe([(.050, 0), (.055, .01), (.055, .13), (.022, .17), (.020, .21), (.026, .215)], "#5a9a80", 12, (-.24, -.52, .05), (74, 0, 50), tex="flat")

    # ------------------------------------------------ for kings
    K1, K2 = "#4d4656", "#36313e"
    @add
    def throne(m):
        """He left the cushion."""
        m.ao = .48; slab(m, (0, .02, .055), (1.18, .96, .11), K2, .020, tex="rock"); slab(m, (0, .05, .43), (1.02, .84, .66), K1, .018, tex="rock"); J.panel(m, 0, -.385, .43, .70, .46, K1); star(m, m.xf((0, -.392, .43)), .13, .022, (shade(K1, 1.5), shade(K1, 1.05)))
        for s in (-1, 1):
            slab(m, (s * .455, .02, .90), (.165, .82, .30), shade(K1, 1.06), .018, tex="rock"); m.lathe([(.115, 0), (.125, .02), (.10, .05), (.085, .22), (.11, .27)], K1, 10, (s * .455, -.40, .62), tex="rock"); m.ball((s * .455, -.42, 1.085), .105, BONE, (.95, 1.05, 1.0), 2, tex="flat"); [m.ball((s * .455 + e * .038, -.505, 1.095), .026, "#16131a", (1, .6, 1.1), 1, tex="flat") for e in (-1, 1)]; m.ball((s * .455, -.520, 1.045), .012, "#16131a", (1, .5, 1.2), 1, tex="flat"); m.loft([[Vector((s * .455 + p.x, -.44 + p.y, z)) for p in oval((0, 0, 0), a, a * .8, 10)] for a, z in ((.060, .985), (.055, 1.02))], shade(BONE, .9), tex="flat")
        B = [(-.52, .76), (.52, .76), (.50, 1.70), (.40, 2.02), (.20, 2.26), (0, 2.40), (-.20, 2.26), (-.40, 2.02), (-.50, 1.70)]; plate(m, m.xf((0, .45, 0)), B, -.07, .10, K1); k = lambda q, z0: [(x * q, z0 + (z - z0) * q) for x, z in B]; plate(m, m.xf((0, .35, 0)), k(.80, 1.40), 0, .020, K2); plate(m, m.xf((0, .33, 0)), k(.70, 1.40), 0, .012, "#5a2a4a", "cloth")
        for s in (-1, 1): m.loft([[Vector((s * .53 + p.x, .45 + p.y, z)) for p in oval((0, 0, 0), a, a, 8)] for a, z in ((.085, .11), (.080, 1.72), (.105, 1.76), (.105, 1.84), (.070, 1.90), (.004, 2.22))], shade(K1, 1.12), tex="rock")
        for a in range(-2, 3): plate(m, m.xf((0, .36, 2.12), (0, a * 24, 0)), [(-.022, .10), (.022, .10), (.012, .26), (0, .30 + .04 * (a == 0)), (-.012, .26)], 0, .035, GOLD, "metal")
        m.ring((0, .325, 2.02), .125, .018, GOLD, 18, 6, (90, 0, 0), tex="metal"); m.ball((0, .325, 2.02), .095, "#7fe0d8", (1, .55, 1), 2, tex="flat", lit=True); m.ball((0, .29, 2.05), .030, "#e8fffc", (1, .5, 1), 1, tex="flat", lit=True)
        J.cushion(m, (0, -.03, .810), (.70, .62, .13), dye("#6a2f52", "cloth"), button=[(0, 0)]); [m.ball((sx * .33, -.33, .80), .032, GOLD, sub=1, tex="cloth") for sx in (-1, 1)]
        c = [Vector((-.505, .30, 1.66)), Vector((-.30, .335, 1.72)), Vector((-.40, .335, 1.38)), Vector((-.52, .20, 1.30))]        # and a spider has moved in
        for a, b in ((0, 1), (0, 2), (0, 3)): rod(m, [c[a], c[b]], .003, "#c8c4d0", 3, "flat")
        [rod(m, [c[0].lerp(c[1], t), c[0].lerp(c[2], t), c[0].lerp(c[3], t)], .0028, "#c8c4d0", 3, "flat") for t in (.35, .62, .88)]
    @add
    def jarl_throne(m):
        """It has been warm the whole time. He says that's the bear."""
        m.ao = .48; D = dye("#5a3a26", "grain"); L_ = shade(D, 1.24); slab(m, (0, 0, .085), (2.04, 1.62, .17), DSTONE, .030, tex="rock"); slab(m, (0, .06, .235), (1.78, 1.36, .14), STONE, .025, tex="rock"); slab(m, (0, .12, .62), (1.36, .96, .66), D, .016); [slab(m, (x, -.372, .62), (.10, .05, .66), L_, .010) for x in (-.62, 0, .62)]
        for x in (-.31, .31): star(m, m.xf((x, -.366, .62)), .17, .020, (GOLD, shade(GOLD, .7)), 6)
        for s in (-1, 1):
            slab(m, (s * .74, .08, 1.02), (.17, 1.02, .72), D, .016); slab(m, (s * .74, .04, 1.41), (.22, 1.12, .085), L_, .020); h = bend([(s * .74, -.50, 1.18), (s * .74, -.62, 1.36), (s * .74, -.74, 1.52), (s * .74, -.66, 1.64), (s * .74, -.54, 1.58)], 3); rod(m, h, [.115 - .006 * k for k in range(len(h))], L_, 9); m.ball((s * .74 + .0, -.70, 1.585), .020, GOLD, sub=1)
            for k in range(3): z = .84 + .19 * k; M = m.xf((s * .828, .08, z), (0, 0, 90 * s)); [m.loft([[M @ Vector((x_, -.012, .055 * math.sin(math.pi * (x_ + .42) / .28 + (0 if e2 else math.pi)) + h_)) for e, h_ in ((0, -.016), (0, .016))] for x_ in [-.42 + .07 * i for i in range(13)]], ("#c89a5a", "#8a5a34")[e2], tex="grain", closed=False) for e2 in (0, 1)]
        plate(m, m.xf((0, .60, 0)), [(-.74, .30), (.74, .30), (.74, 2.70), (.52, 2.98), (.24, 3.12), (-.24, 3.12), (-.52, 2.98), (-.74, 2.70)], -.10, .10, D, "grain"); plate(m, m.xf((0, .50, 0)), [(-.52, 1.50), (.52, 1.50), (.52, 2.62), (.30, 2.78), (-.30, 2.78), (-.52, 2.62)], 0, .018, "#2f4a72", "cloth"); star(m, m.xf((0, .478, 2.12)), .34, .020, ("#f0e2b8", "#d8c088")); star(m, m.xf((0, .460, 2.12)), .15, .020, ("#2f4a72", "#20365a"))
        for s in (-1, 1): slab(m, (s * .70, .50, 2.02), (.14, .10, 1.50), L_, .014); [m.ball((s * .70, .445, z), .036, GOLD, (1, .6, 1), 1) for z in (1.45, 1.85, 2.25, 2.65)]; t = bend([(s * .58, .54, 2.92), (s * .98, .46, 3.02), (s * 1.30, .34, 3.30), (s * 1.38, .26, 3.72)], 4); rod(m, t, [.105 * (1 - k / (len(t) - 1)) ** .7 + .004 for k in range(len(t))], BONE, 10, "flat"); m.ring(tuple(Vector(t[2])), .102, .022, GOLD, 12, 5, (0, 78, 0), tex="metal")
        F = dye("#6a4c36", "fur"); r = random.Random(4); X = [-.60, -.42, -.21, 0, .21, .42, .60]      # the bear
        rows = [[(x * (.80 + .20 * abs(math.sin(i * 2))), -.43 - .02 * (i % 2), .36 + .05 * (i % 2)) for i, x in enumerate(X)], [(x, -.40, .70) for x in X], [(x, -.36, .985 + .012 * (i % 2)) for i, x in enumerate(X)], [(x, 0, 1.005 + .014 * ((i + 1) % 2)) for i, x in enumerate(X)], [(x, .38, 1.04) for x in X], [(x * .95, .465, 1.28) for x in X], [(x * .80, .478, 1.52 + .05 * (i % 2)) for i, x in enumerate(X)]]; sheet(m, rows, None, lambda k, i: shade(F, (.90, 1.10, 1.0)[(i + k) % 3])); 
        for k in range(15): x = r.uniform(-.56, .56); y = r.uniform(-.34, .32); m.ball((x, y, 1.018), r.uniform(.06, .10), shade(F, r.uniform(.86, 1.16)), (1.2, 1, .28), 1, .18, tex="fur")
        for x, l in ((-.80, .16), (-.52, .24), (-.22, .14), (.12, .22), (.46, .13), (.74, .20)): m.lathe([(.030, 0), (.022, -l * .4), (.003, -l)], "#cfe8f4", 6, (x, -.60 if abs(x) > .7 else -.415, 1.37 if abs(x) > .7 else .32), tex="snow")
    @add
    def stone_king(m):
        """One of a good many. The sword is the only part of him that anybody has dusted."""
        import statues as S
        m.ao = .50; C = "#a5a29a"; D_ = "#6f6c66"; Q = lambda h, z, y=.89: [Vector((x * h, x_ * h * y, z)) for x, x_ in ((-1, -1), (1, -1), (1, 1), (-1, 1))]; m.loft([Q(.45, 0), Q(.45, .07), Q(.41, .10), Q(.40, .30), Q(.43, .33), Q(.43, .385), Q(.41, .40)], [D_, shade(D_, 1.1), D_, shade(D_, 1.05), C, C], tex="rock"); plate(m, m.xf((0, -.358, .20)), [(-.24, -.055), (.24, -.055), (.24, .055), (-.24, .055)], 0, .012, shade(C, 1.05)); [m._add([(-.18, -.3715, .222 - .030 * k), (.18 - .08 * k, -.3715, .222 - .030 * k), (.18 - .08 * k, -.3715, .230 - .030 * k), (-.18, -.3715, .230 - .030 * k)], [(0, 1, 2, 3)], shade(D_, .6), tex="flat") for k in range(3)]
        def none(q, x): pass
        m.tex = "flat"; S.figure(m, "face beard_long neck trousers tunic plate plate_arms plate_legs sabatons gauntlets cape crown", dict(armR=(-34, -8, 16), foreR=(-34, -26, 0), armL=(-34, 8, -16), foreL=(-34, 26, 0), head=(14, 0, 0), chest=(2, 0, 0)), C, (0, .03, .40), 0, 1.04, dark=D_, hold=none)
        m.loft([[Vector((x, -.36 + y, h)) for x, y in ((-w, 0), (0, -.016), (w, 0), (0, .016))] for w, h in ((.004, .42), (.048, .56), (.056, 1.36))], shade(C, 1.16), tex="metal"); slab(m, (0, -.36, 1.385), (.36, .055, .050), shade(C, 1.06), .010, tex="rock"); rod(m, [(0, -.36, 1.40), (0, -.36, 1.62)], .026, D_, 8, "rock"); m.ball((0, -.36, 1.655), .046, C, sub=2, tex="rock"); [m.ball((s * .042, -.375, 1.50 + .05 * s), .062, C, (1, .9, .9), 2, tex="flat") for s in (-1, 1)]
        for x, y, zz, r_, s in ((-.34, -.20, .41, .10, (1.2, 1, .35)), (.30, .22, .41, .12, (1, 1.1, .3)), (-.40, .20, .05, .11, (.6, 1, .8))): m.ball((x, y, zz), r_, MOSS, s, 1, .15, tex="grass")
    @add
    def crypt_door(m):
        """It opens for one key. It's always been a bit formal."""
        m.ao = .48; C = "#7d7a76"; D_ = "#5a5756"
        for s in (-1, 1): [J.stone(m, (s * (.745 - .012 * (k % 2)), 0, .20 + .40 * k), (.40 + .025 * (k % 2), .52, .395), shade(D_, (.92, 1.08, .98, 1.12, .95)[k]), 30 + k + 7 * (s > 0), .05) for k in range(5)]; m.lathe([(.13, 0), (.155, .02), (.12, .06)], C, 12, (s * .745, -.30, 0), tex="rock"); m.lathe([(.088, .06), (.080, 1.86), (.115, 1.92), (.13, 2.0)], C, 12, (s * .745, -.30, 0), tex="rock")
        slab(m, (0, 0, 2.115), (2.12, .60, .23), C, .022, tex="rock"); plate(m, m.xf((0, .02, 0)), [(-1.02, 2.23), (1.02, 2.23), (.86, 2.36), (.36, 2.60), (0, 2.68), (-.36, 2.60), (-.86, 2.36)], -.24, .26, shade(C, 1.05)); m.ball((0, -.265, 2.42), .115, BONE, (.95, .7, 1.05), 2, tex="flat"); [m.ball((s * .044, -.338, 2.435), .030, "#1a171c", (1, .5, 1.1), 1, tex="flat") for s in (-1, 1)]; m.ball((0, -.348, 2.375), .013, "#1a171c", (1, .5, 1.3), 1, tex="flat")
        for s in (-1, 1): plate(m, m.xf((0, -.245, 2.40), (0, 0, 0)), [(s * .16, .02), (s * .30, .10), (s * .56, .02), (s * .70, -.10), (s * .50, -.05), (s * .30, .00), (s * .17, -.05)][::s], 0, .025, shade(BONE, .86), "flat")
        c = "#3b3644"
        for k in range(6): slab(m, (-.455 + .182 * k, .02, 1.02), (.178, .12, 2.0), shade(c, (1.0, 1.16, .92, 1.08, .97, 1.12)[k]), .008)
        for z in (.36, 1.02, 1.72): plate(m, m.xf((0, -.040, z)), [(-.54, -.055), (.54, -.055), (.54, .055), (-.54, .055)], 0, .022, FE, "metal"); [m.ball((x, -.068, z), .021, FEL, (1, .6, 1), 1) for x in (-.45, -.27, -.09, .09, .27, .45)]
        m.ring((0, -.085, 1.36), .135, .024, FE, 18, 7, (90, 0, 0), tex="metal"); m.ball((0, -.070, 1.50), .045, FE, sub=2, tex="metal"); plate(m, m.xf((.34, -.062, .70)), [(-.055, -.09), (.055, -.09), (.055, .09), (-.055, .09)], 0, .014, BRASS, "metal"); m.ball((.34, -.080, .725), .020, "#1a171c", (1, .3, 1), 1, tex="flat"); m.box((.34, -.078, .695), (.014, .008, .045), "#1a171c", tex="flat")
        for x, y, z, r_, s in ((-.92, -.10, 2.24, .13, (1.2, 1, .4)), (.70, -.30, 2.02, .09, (1.2, 1, .5)), (.96, -.22, .05, .12, (1, .9, .7))): m.ball((x, y, z), r_, MOSS, s, 1, .15, tex="grass")
    @add
    def king_stairs(m):
        """Down, and then a good deal further down."""
        m.ao = .48; C = "#85827c"; J.stone(m, (0, .92, .48), (2.06, .22, .96), shade(C, .95), 4, .05); slab(m, (0, .92, .985), (2.16, .30, .070), shade(C, 1.12), .016, tex="rock")
        for s in (-1, 1): [J.stone(m, (s * .95, -.72 + .52 * k, .28), (.20, .515, .56), shade(C, (1.02, .92, 1.08)[k]), 8 + k + 5 * (s > 0), .05) for k in range(3)]; slab(m, (s * .95, -.10, .585), (.26, 1.80, .060), shade(C, 1.12), .014, tex="rock"); J.stone(m, (s * .95, -.95, .33), (.27, .26, .66), shade(C, 1.05), 20, .05); m.ball((s * .95, -.96, .790), .135, BONE, (.95, 1.05, 1.02), 2, tex="flat"); [m.ball((s * .95 + e * .050, -1.068, .800), .034, "#1a171c", (1, .6, 1.1), 1, tex="flat") for e in (-1, 1)]; m.ball((s * .95, -1.088, .738), .015, "#1a171c", (1, .5, 1.3), 1, tex="flat"); m.loft([[Vector((s * .95 + p.x, -.99 + p.y, z)) for p in oval((0, 0, 0), a, a * .8, 10)] for a, z in ((.080, .660), (.072, .710))], shade(BONE, .9), tex="flat")
        for i in range(6): slab(m, (0, .72 - .29 * i, .045 - .0 * i), (1.70, .285, .060), shade("#4a4744", .62 + .11 * i), .012, tex="rock")
        m._add([(-.84, .80, .080), (.84, .80, .080), (.84, .46, .0765), (-.84, .46, .0765)], [(3, 2, 1, 0)], "#070608", tex="flat"); plate(m, m.xf((0, .81, .52)), [(-.52, -.13), (.52, -.13), (.52, .13), (-.52, .13)], 0, .016, shade(C, 1.1)); [m._add([(-.42 + .02 * k, .7925, .59 - .060 * k), (.40 - .09 * k, .7925, .59 - .060 * k), (.40 - .09 * k, .7925, .606 - .060 * k), (-.42 + .02 * k, .7925, .606 - .060 * k)], [(0, 1, 2, 3)], shade(C, .5), tex="flat") for k in range(3)]
    @add
    def light_door(m):
        """The way in. The way out is the same, but slower."""
        m.ao = .44; c = dye("#a83a30", "grain"); y = .30; J.stone(m, (0, -.08, .06), (1.22, .74, .12), "#9a968c", 3)
        for s in (-1, 1): [J.stone(m, (s * .545, y, .12 + .336 * (k + .5)), (.155 + .02 * (k % 2), .30, .334), shade("#b8b4a8", (.94, 1.05, .98, 1.08, .96, 1.03)[k]), 40 + k + 9 * (s > 0), .05) for k in range(6)]
        J.stone(m, (0, y, 2.195), (1.28, .32, .16), "#c4c0b4", 5); slab(m, (0, y - .02, 1.12), (.92, .10, 2.0), shade(c, .8), .006)
        for x in (-.225, .225): J.panel(m, x, y - .105, .60, .43, .86, c); J.panel(m, x, y - .105, 1.40, .43, .60, c)
        m.ring((0, y - .098, 1.86), .135, .030, BRASS, 22, 7, (90, 0, 0), tex="metal"); m.cyl((0, y - .082, 1.86), .125, .125, .02, "#a8dcec", 20, (90, 0, 0), tex="flat", lit=True); [m.box((0, y - .098, 1.86), (.24, .012, .012), BRASS, (0, a, 0)) for a in (0, 90)]; knob(m, .35, y - .105, 1.02, .034); slab(m, (.35, y - .098, .92), (.05, .014, .10), BRASS, .004, tex="metal")
        m.lathe([(.090, 0), (.115, .012), (.120, .10), (.100, .20), (.112, .215)], "#7a8a94", 14, (-.44, -.18, .12), tex="metal"); m.cyl((-.44, -.18, .31), .095, .095, .01, "#5f98b0", 14, tex="flat"); m.box((.12, -.26, .128), (.58, .24, .016), "#b09058", (0, 0, -3), tex="straw")

    # ------------------------------------------------ old stones, and things in the way
    SA, SB = "#d2b283", "#e6d0a2"
    def column(m, h, broken):
        """Papyrus at the top, sand at the bottom, and names all the way up."""
        m.ao = .50; n = 20; Q = lambda q, z: [Vector((x * q, y * q, z)) for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1))]; m.loft([Q(.44, 0), Q(.45, .015), Q(.45, .165), Q(.43, .185)], [SA, SA, SB], tex="rock"); m.lathe([(.385, .18), (.40, .20), (.40, .26), (.36, .30), (.335, .31)], SB, n, tex="rock")
        top = h - .62 if not broken else 1.18; R = lambda z: .325 - .030 * (z / 3.0); r = random.Random(6); zs = [.31]; 
        while zs[-1] < top - .30: zs.append(min(top, zs[-1] + r.uniform(.40, .52)))
        zs[-1] = top
        for k, (a, b) in enumerate(zip(zs, zs[1:])):
            c = shade(SA if k % 2 else SB, r.uniform(.94, 1.05)); q = lambda w, z: [Vector((cos(360 * i / n) * w * (1 if i % 2 else .955), sin(360 * i / n) * w * (1 if i % 2 else .955), z + (.10 * math.sin(i * 1.3) + .07 * math.sin(i * 2.9) if broken and z == top else 0))) for i in range(n)]
            m.loft([q(R(a) * .97, a), q(R(a), a + .018), q(R(b), b - .018), q(R(b) * .97, b)], lambda j, i: shade(c, .80 if j != 1 else (1.03 if i % 2 else .92)), tex="rock")
        for z, col in ((.62, "#2f7f86"), (.70, "#9a3038"), (.78, "#33427a")): m.lathe([(R(z) + .004, z - .026), (R(z) + .008, z), (R(z) + .004, z + .026)], col, n, tex="flat")
        if not broken:
            m.lathe([(R(top) + .02, top - .09), (R(top) + .035, top - .05), (R(top) + .02, top - .01)], "#2f7f86", n, tex="flat"); m.loft([[Vector((cos(360 * i / n) * w * (1.0 if i % 2 else .93), sin(360 * i / n) * w * (1.0 if i % 2 else .93), z)) for i in range(n)] for w, z in ((.290, top), (.33, top + .10), (.42, top + .26), (.455, top + .34), (.44, top + .36))], lambda k, i: ((SB, "#4f8a5a")[i % 2] if k < 2 else (SB, "#c8583a")[i % 2]), tex="rock"); m.loft([Q(.33, top + .36), Q(.34, top + .37), Q(.34, h - .10), Q(.46, h - .08), Q(.46, h)], [SA, SB, SA, SB], tex="rock")
        else:
            m._add([Vector((0, 0, top + .02))] + [Vector((cos(360 * i / n) * R(top) * .97, sin(360 * i / n) * R(top) * .97, top + .10 * math.sin(i * 1.3) + .07 * math.sin(i * 2.9))) for i in range(n)], [(0, 1 + i, 1 + (i + 1) % n) for i in range(n)], shade(SB, 1.08), tex="rock"); [rock(m, (x, y, .05), q, SB, 50 + k) for k, (x, y, q) in enumerate(((.52, -.24, .11), (-.50, -.34, .08), (.34, -.52, .07), (-.56, .22, .10)))]
        m.ball((-.30, .24, .02), .40, dye("#d8bc80", "dirt"), (1.2, 1, .24), 2, .07, tex="dirt")
    add(lambda m: column(m, 3.06, False), "sands_column"); add(lambda m: column(m, 2.0, True), "sands_column_broken")
    @add
    def sands_cactus(m):
        """Doesn't want a hug. Has never said why."""
        m.ao = .42; G = "#4f8a4a"; n = 16
        def limb(p, w, top=True):
            q = bend(p, 4); R = tube(q, [w * (1 - .10 * (k == 0)) for k in range(len(q))], n); mid = [sum((v for v in ring_), Vector()) / n for ring_ in R]; R = [[mid[k] + (v - mid[k]) * (1.10 if i % 2 else .86) for i, v in enumerate(ring_)] for k, ring_ in enumerate(R)]
            e = Vector(q[-1]) - Vector(q[-2]); e.normalize(); last = R[-1]; c = mid[-1]; R += [[c + (v - c) * f + e * w * g_ for v in last] for f, g_ in ((.90, .34), (.66, .66), (.30, .88), (.04, .95))]; m.loft(R, lambda k, i: shade(G, 1.12 if i % 2 else .80), tex="flat")
            for k in range(1, len(R) - 3, 1):
                for i in range(1 + 2 * (k % 2), n, 4): v = R[k][i]; o = (v - (mid[k] if k < len(mid) else c)).normalized(); s = o.cross(Vector((0, 0, 1))).normalized() * .006; m._add([v + s, v - s, v + o * .050 + Vector((0, 0, .012))], [(0, 1, 2), (2, 1, 0)], "#f0ead0", tex="flat")
            return c + e * w * .95, e
        a, e = limb([(0, 0, 0), (.01, 0, .75), (-.01, 0, 1.45), (0, 0, 2.04)], .185); b, f = limb([(.12, 0, .98), (.36, -.01, .98), (.50, 0, 1.16), (.50, 0, 1.52)], .115); d, h = limb([(-.12, .01, .72), (-.32, .01, .72), (-.44, 0, .88), (-.44, 0, 1.16)], .105)
        for p, u, s in ((a, e, 1.0), (b, f, .8)): [m.ball(tuple(p + Vector((cos(72 * k) * .052 * s, sin(72 * k) * .052 * s, .020 * s))), .040 * s, "#e8587a", (1, 1, .6), 1, tex="flat") for k in range(5)]; m.ball(tuple(p + Vector((0, 0, .036 * s))), .028 * s, "#f8d84a", sub=1, tex="flat")
        m.ball((0, 0, 0), .36, dye("#d8bc80", "dirt"), (1.1, 1, .16), 2, .08, tex="dirt"); [rock(m, (x, y, .03), q, SA, 60 + k) for k, (x, y, q) in enumerate(((.28, -.18, .07), (-.24, -.20, .055)))]
    @add
    def sands_rocks(m):
        m.ao = .52; R1 = "#b0603a"; r = random.Random(8); a = ores.stone(m, (0, 0, .30), .62, R1, r, 14, (1, .9, .80), -.42, .045); b = ores.stone(m, (.56, .30, .14), .33, shade(R1, .9), r, 9, (1, 1, .8), -.22, .05); ores.stone(m, (-.52, -.32, .10), .26, shade(R1, 1.08), r, 9, (1, 1, .8), -.18, .055)
        for k, d in enumerate((-.12, .03, .17)): ores.seam(m, a, (0, 0, .30), (.10, -.10, 1), d, .050, ("#d8925a", "#8f4a30", "#e0a068")[k], r, .010, "rock", wild=0)
        ores.seam(m, b, (.56, .30, .14), (.1, 0, 1), .02, .045, "#d8925a", r, .012, "rock", wild=0)
    @add
    def rockfall(m):
        """It was up there. Now it's down here. That's the whole story."""
        m.ao = .54; c = "#6a6670"; r = random.Random(3)
        for x, y, z, q, k, n in ((-.88, .02, .46, .72, .95, 12), (.80, .10, .50, .74, 1.04, 12), (0, -.18, .42, .62, 1.0, 11), (-.36, .15, 1.20, .58, 1.10, 11), (.50, .10, 1.28, .54, .98, 10), (.02, .10, 1.86, .42, 1.14, 9), (-1.20, -.46, .14, .26, .92, 8), (1.18, -.50, .13, .24, 1.06, 8), (.44, -.62, .14, .24, 1.10, 8), (-.44, -.66, .10, .18, .96, 7)): ores.stone(m, (x, y, z), q, shade(c, k), r, n, (1, 1, .88), -z - .12 if z < .6 else None, .045)
        for a, b, w in (((.92, -.52, .10), (-.18, -.40, 1.36), .085), ((-1.02, -.40, .66), (-.10, -.56, .30), .060)): a, b = Vector(a), Vector(b); d = (b - a).normalized(); s = d.cross(Vector((0, 1, 0))).normalized(); u = s.cross(d); m.loft([[p + s * w * i + u * w * j for i, j in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for p in (a, b)] + [[b + d * .16 + s * w * .4 * i + u * w * .3 * j for i, j in ((-1, -1), (1, -1), (1, 1), (-1, 1))]], DWOOD, tex="grain")
        [rock(m, (r.uniform(-1.4, 1.4), r.uniform(-.80, -.62), .03), r.uniform(.05, .09), c, 70 + k) for k in range(7)]
    @add
    def carved_rock(m):
        """A review. It got a star. It was asked nicely."""
        m.ao = .50; r = random.Random(6); ores.stone(m, (0, .14, .62), .78, "#85827a", r, 14, (1, .56, 1.08), -.70, .040); ores.stone(m, (-.52, .32, .17), .34, "#77746c", r, 9, (1, 1, .82), -.25, .05); ores.stone(m, (.58, -.02, .10), .20, "#8d8a82", r, 8, (1, 1, .8), -.14, .055)
        M = m.xf((0, -.300, .80), (-6, 0, 0)); q = [(-.43, -.30), (.41, -.33), (.45, .26), (.30, .345), (-.38, .33), (-.45, .22)]; m.loft([[M @ Vector((x * k, y, z * k)) for x, z in q] for k, y in ((1.0, .10), (1.0, .0), (.965, -.020))], ["#a5a298", "#b8b5aa"], tex="rock")
        for i in range(4): w = (.56, .47, .52, .30)[i]; z = .20 - .115 * i; x0 = -.30; m.loft([[M @ Vector((x0 + a * w, -.0225, z + b)) for a, b in ((0, -.018), (1, -.022), (1, .016), (0, .020))]] + [[M @ Vector((x0 + a * w, -.0230, z + b * .5)) for a, b in ((0, -.018), (1, -.022), (1, .016), (0, .020))]], "#4a453e", tex="flat")
        star(m, M @ m.xf((.19, -.024, -.165)), .085, .020, (GOLD, shade(GOLD, .72)), 5); m.ball((-.18, .06, 1.40), .22, MOSS, (1.3, .8, .32), 1, .15, tex="grass"); m.ball((.52, .12, .70), .13, MOSS, (.6, 1, 1), 1, .15, tex="grass")
    @add
    def big_root(m):
        """It was here first, and it isn't moving over."""
        m.ao = .50; B = dye("#5f4a38", "bark"); r = random.Random(9)
        for p, w in (([(-1.30, .30, -.06), (-.92, .10, .52), (-.20, -.02, .92), (.50, -.08, .80), (1.02, -.24, .40), (1.74, -.52, -.08)], [.20, .215, .225, .215, .20, .18, .165, .15, .13, .11, .095, .08, .065, .05, .03, .012]), ([(-.40, .02, .80), (-.20, -.34, .52), (.10, -.62, .20), (.26, -.92, -.08)], [.105, .10, .09, .08, .066, .052, .04, .028, .018, .010]), ([(.30, 0, .84), (.62, .22, .60), (.78, .40, .20), (.96, .46, -.08)], [.085, .08, .07, .062, .052, .042, .034, .026, .018, .010])):
            q = bend(p, 3); R = tube(q, w[:len(q)] + [w[-1]] * max(0, len(q) - len(w)), 11); m.loft([[v + Vector((r.uniform(-.012, .012), r.uniform(-.012, .012), r.uniform(-.012, .012))) for v in ring_] for ring_ in R], lambda k, i: shade(B, (.80, 1.10, .95, 1.02)[(i + k // 2) % 4]), tex="bark")
        for x, y, z, q, s in ((-.30, -.02, 1.10, .22, (1.4, .9, .32)), (.40, -.08, 1.02, .16, (1.3, .9, .34)), (-1.06, .20, .56, .15, (1, 1, .5))): m.ball((x, y, z), q, MOSS, s, 1, .15, tex="grass")
        for x, y, z, s in ((-.62, -.18, .66, 1), (-.52, -.20, .78, .75), (.86, -.36, .44, .85)): m.lathe([(.004, .034 * s), (.075 * s, .014 * s), (.080 * s, 0), (.02 * s, -.010 * s)], ["#b8683a", "#e0b888", "#f0e2c0"], 9, (x, y, z), (24, 0, 0), tex="flat")
    @add
    def barricade(m):
        """Whatever was in the room when somebody shouted."""
        m.ao = .46; r = random.Random(2)
        for c, s, a, k in (((-.52, 0, .48), (1.08, .50, .94), 8, 0), ((.62, .10, .34), (.90, .68, .66), -10, 1)):
            M = m.xf(c, (0, 0, a)); L = lambda x, y, z: M @ Vector((x, y, z)); w, d, h = (v / 2 for v in s); n = 5
            for i in range(n): z = -h + s[2] * (i + .5) / n; m.loft([[L(sx * w, sy * d, z + e * s[2] / n * .46) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for e in (-1, 1)], shade((WOOD, DWOOD)[k], r.uniform(.84, 1.10)), tex="grain")
            [m.loft([[L(x + sx * .045, -d - .014 + sy * .014, z) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for z in (-h, h)], shade((DWOOD, WOOD)[k], .92), tex="grain") for x in (-w * .82, w * .82)]
        for a, b, w in (((-.98, -.34, .84), (1.12, -.24, 1.26), .10), ((-.96, -.42, .94), (1.08, -.46, .42), .085), ((-.90, -.40, .28), (.96, -.44, .62), .080)):
            a, b = Vector(a), Vector(b); d = (b - a).normalized(); s = Vector((0, 1, 0)); u = d.cross(s).normalized(); m.loft([[p + u * w * i + s * .024 * j for i, j in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for p in (a, b)], shade(WOOD, r.uniform(.9, 1.14)), tex="grain"); [m.ball(tuple(p + s * -.030), .016, FEL, (1, .6, 1), 1) for p in (a + d * .10, b - d * .10)]
        m.loft([[Vector((.62 + cos(24 * i) * q, .08 + sin(24 * i) * q, .67 + z)) for i in range(15)] for q, z in ((.20, 0), (.265, .16), (.285, .34), (.265, .52), (.20, .68), (.18, .68), (.18, .64))], lambda k, i: shade(WOOD, (.86, 1.06, .95)[i % 3]), tex="grain"); [m.ring((.62, .08, .67 + z), q, .016, FEL, 15, 5, scale=(1, 1, 1.8), tex="metal") for z, q in ((.10, .246), (.58, .246))]
        for x, a in ((-.80, 12), (-.10, -5), (.60, -14)): M = m.xf((x, -.44, .06), (52, 0, a)); m.loft([[M @ Vector((cos(60 * i) * q, sin(60 * i) * q, z)) for i in range(6)] for q, z in ((.042, 0), (.040, .74))], DWOOD, tex="grain", caps=(True, False)); m.loft([[M @ Vector((cos(60 * i) * q, sin(60 * i) * q, z)) for i in range(6)] for q, z in ((.040, .74), (.004, .98))], shade(WOOD, 1.3), tex="grain")
        [slab(m, c, s, shade("#8a5a34", 1.05), .006, a) for c, s, a in (((-.40, .02, 1.04), (.42, .40, .040), (0, 14, 20)), ((-.52, .18, 1.26), (.38, .035, .44), (0, 14, 20)))]; [rod(m, [(-.40 + x, .02 + y, 1.05), (-.40 + x * 1.1 - .08, .02 + y * 1.1, 1.38)], .020, "#7a4e2c", 6) for x, y in ((-.14, -.16), (.18, -.10))]

    # ------------------------------------------------ and to be useful
    @add
    def ladder(m):
        """Eleven rungs, one of them new."""
        m.ao = .38; top, bot = Vector((0, .27, 2.44)), Vector((0, -.27, -.02)); D_ = top - bot
        for s in (-1, 1): m.loft([[bot + D_ * t + Vector((s * (.262 - .012 * t) + x, y, 0)) for x, y in ((-.030, -.036), (.030, -.036), (.030, .036), (-.030, .036))] for t in (0, .5, 1)], shade(WOOD, (1, .92)[s > 0]), tex="grain")
        for i in range(9): t = (i + .7) / 9.4; p = bot + D_ * t; rod(m, [p + Vector((-.285, 0, 0)), p + Vector((.285, 0, 0))], .021, "#d8b070" if i == 3 else DWOOD, 8); [m.ball(tuple(p + Vector((s * .294, 0, 0))), .024, DWOOD, (.5, 1, 1), 1) for s in (-1, 1)]
        [m.ring(tuple(bot + D_ * .372 + Vector((s * .255, 0, .0))), .044, .010, "#c8b07a", 10, 4, (12, 0, 0), tex="cloth") for s in (-1, 1)]
    @add
    def washing_line(m):
        """The third sock along has been missing its friend since spring."""
        m.ao = .36; B = "#7d6248"
        for s in (-1, 1): rod(m, [(s * 1.38, 0, 0), (s * 1.375, .01, .9), (s * 1.40, 0, 1.70)], [.050, .044, .038], dye(B, "bark"), 8, "bark"); rod(m, [(s * 1.385, -.24, 1.585), (s * 1.385, .24, 1.615)], .024, dye(shade(B, 1.1), "bark"), 6, "bark"); rod(m, [(s * 1.38, 0, 1.10), (s * 1.74, .16, .01)], .008, "#c8b07a", 4, "cloth"); m.cyl((s * 1.74, .16, .06), .018, .012, .14, DWOOD, 5)
        Z = lambda x: 1.545 - .085 * (1 - (x / 1.38) ** 2); [rod(m, [(x, y, Z(x)) for x in [-1.38 + .276 * k for k in range(11)]], .008, "#d8c8a0", 4, "cloth") for y in (-.20, .20)]
        def cloth(x, w, h, y, cols, cut=None):
            n = 5; X = [x - w / 2 + w * i / n for i in range(n + 1)]; rows = []
            for k in range(5): t = 1 - k / 4; rows.append([(a + (cut(t) if cut else 0) * (a - x), y + .030 * math.sin(i * 1.9 + x * 5) * t - .012, Z(a) - h * t) for i, a in enumerate(X)])
            sheet(m, rows, None, lambda k, i: dye(cols[k % len(cols)] if len(cols) > 1 else cols[0], "cloth")); [m.box((a, y, Z(a) + .008), (.018, .034, .060), "#d8b070", tex="grain") for a in (X[0] + .03, X[-1] - .03)]
        cloth(-1.02, .38, .56, -.20, ["#6a7a8a"]); cloth(-.55, .30, .34, -.20, ["#b8483c"]); cloth(.02, .62, .66, -.20, ["#f0ead8", "#f0ead8", "#f0ead8", "#c8584a"]); cloth(.62, .34, .52, -.20, ["#8a7a5a"]); cloth(1.05, .26, .30, -.20, ["#5a8a8a", "#ecdfc0"])
        for x, c in ((-.92, "#c8483c"), (-.76, "#c8483c"), (-.50, "#3f7a86")): z = Z(x); m.loft([[Vector((x + p.x + dx, .20 + p.y, zz)) for p in oval((0, 0, 0), a, a * .5, 8)] for a, zz, dx in ((.040, z - .01, 0), (.036, z - .14, 0), (.040, z - .20, .01), (.036, z - .235, .05), (.016, z - .240, .10))], lambda k, i, c=c: dye((c, "#f0e6cc")[k % 2], "cloth"), tex="cloth")
        cloth(.45, .50, .48, .20, ["#d8a43c", "#d8a43c", "#a8603a", "#d8a43c"]); cloth(1.02, .30, .42, .20, ["#7a5a8a"])
        m.lathe([(.16, 0), (.21, .04), (.24, .20), (.25, .22), (.21, .22), (.19, .06)], dye("#b08a4e", "straw"), 14, (-.30, -.52, 0), tex="straw"); m.ball((-.30, -.52, .20), .17, "#e8e2d0", (1.1, 1, .5), 2, .10, tex="cloth"); m.ball((-.24, -.58, .24), .09, "#b8483c", (1.2, 1, .5), 1, .12, tex="cloth")
    @add
    def minecart(m):
        """Same cart. Colder."""
        m.ao = .46; T = "#a87848"; q = random.Random(6)
        for k in range(4): w = .330 + .018 * k; d = .470 + .022 * k; z = .335 + .145 * k; m.loft([[Vector((sx * w, sy * d, z + e)) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for e in (-.068, .068)], shade(T, (.92, 1.05, .97, 1.10)[k]), tex="grain")
        for y in (-.36, .36): m.loft([[Vector((x, y + e, z)) for x, z in ((-.355, .24), (.355, .24), (.415, .86), (-.415, .86))] for e in (-.032, .032)], FE, tex="metal")
        for sx in (-1, 1):
            for sy in (-1, 1): rod(m, [(sx * .328, sy * .468, .26), (sx * .392, sy * .545, .85)], .024, FE, 6, "metal")
        m.box((0, 0, .795), (.74, 1.04, .05), "#4a4650", tex="rock"); [ores.stone(m, (x, y, .87), s, c, q, 9, (1, 1, .85), -.2, .055) for x, y, s, c in ((-.16, -.28, .21, "#5a5866"), (.17, -.06, .20, "#4a4854"), (-.12, .20, .19, "#666470"), (.14, .34, .17, "#54525e"))]; [ores.crystal(m, Vector((x, y, .86)), Vector(d).normalized(), h, r_, "#a8d4ea", 5, "#f4fcff", "snow") for x, y, d, h, r_ in ((.02, -.36, (.2, -.3, 1), .26, .050), (.10, -.34, (.6, -.2, 1), .20, .040), (.24, .16, (.5, .2, 1), .24, .046), (-.26, .02, (-.5, 0, 1), .20, .040))]; m.ball((-.10, .02, .985), .20, "#eef5fa", (1.1, 1, .30), 2, .08, tex="snow"); m.ball((.13, .30, .985), .15, "#eef5fa", (1.1, 1, .30), 2, .08, tex="snow")
        for y in (-.28, .28): m.cyl((0, y, .185), .024, .024, .74, FE, 8, (0, 90, 0)); slab(m, (0, y, .245), (.48, .09, .06), DWOOD, .008)
        for s in (-1, 1):
            for y in (-.28, .28): m.ring((s * .335, y, .185), .148, .024, FEL, 18, 6, (0, 90, 0), tex="metal"); [slab(m, (s * .335, y, .185), (.020, .27, .028), FE, .005, (a, 0, 0), "metal") for a in (0, 60, 120)]; m.ball((s * .345, y, .185), .042, FE, (.7, 1, 1), 2, tex="metal")
