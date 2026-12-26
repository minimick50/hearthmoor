"""Six ships that didn't get there, and what's left of them. The bow is towards -y, and the sea comes up to 0."""

def props(P, g):
    import math, random, ores
    from types import SimpleNamespace
    from mathutils import Vector
    from blender_lib import dye, oval, tube, bend, mix
    WOOD, DWOOD, IRON, shade = g["WOOD"], g["DWOOD"], g["IRON"], g["shade"]
    J = SimpleNamespace(**g["JOINERY"]); add, slab, sheet, sin, cos = J.add, J.slab, J.sheet, J.sin, J.cos
    BRASS, GOLD, FE, FEL = J.BRASS, J.GOLD, J.FE, J.FEL; ROPE = "#c8b07a"; WEED = "#4f7a3a"
    SQ = ((-1, -1), (1, -1), (1, 1), (-1, 1))
    def rod(m, pts, r, col, n=7, tex="grain"): m.loft(tube(pts, r if isinstance(r, list) else [r] * len(pts), n), col, tex=tex)
    def plank(m, at, l, w, col, a, tilt=0): M = m.xf(at, (tilt, 3, a)); m.loft([[M @ Vector((x * l / 2 + (.05 * ((y > 0) - .5) if x > 0 else 0), y * w / 2, z * .028)) for y, z in SQ] for x in (-1, 1)], col, tex="grain")
    def barrel(m, at, rot, s=1.0):
        M = m.xf(at, rot); n = 11; m.loft([[M @ Vector((cos(360 * i / n) * q * s, sin(360 * i / n) * q * s, z * s)) for i in range(n)] for q, z in ((.17, -.28), (.215, -.14), (.225, 0), (.215, .14), (.17, .28))], lambda k, i: shade(WOOD, (.86, 1.06, .95)[i % 3]), tex="grain"); [m.loft([[M @ Vector((cos(360 * i / n) * (q + e) * s, sin(360 * i / n) * (q + e) * s, (z + d) * s)) for i in range(n)] for e, d in ((0, -.022), (.010, -.02), (.010, .02), (0, .022))], FEL, tex="metal", caps=(False, False)) for q, z in ((.205, -.19), (.205, .19))]
    def crate(m, at, rot, s, col="#a87f4a"):
        M = m.xf(at, rot); [m.loft([[M @ Vector((x * s, y * s, (z + e) * s)) for x, y in SQ] for e in (-.31, .31)], shade(col, k), tex="grain") for z, k in ((-.66, .9), (0, 1.05), (.66, .96))]; [m.loft([[M @ Vector((x * s * .92 + a * .10 * s, y * s * .92 + b * .10 * s, z * s)) for a, b in SQ] for z in (-1.02, 1.02)], shade(col, .72), tex="grain") for x, y in SQ]
    def hull(m, M, L, B, H, c, trim, gaps, seed=1, floor=.42):
        """Planks on ribs, with some of the planks gone. gaps: (side, plank, from, to), counted from the keel and from the bow."""
        r = random.Random(seed); S = 12; K = 6; T = [i / S for i in range(S + 1)]
        def w(t): return B / 2 * (math.sin(math.pi * min(t, .60) / 1.20) ** .74 if t < .60 else 1 - .24 * ((t - .60) / .40) ** 2)
        def zk(t): return H * .62 * (1 - t) ** 5
        def zg(t): return H * (.86 + .44 * (1 - t) ** 3 + .30 * max(0, t - .45) ** 1.6)
        def at(s, t, u, o=0.0): a = 90 * u; q = max(.0, w(t)); return Vector((s * (q * math.sin(math.radians(a)) ** .82 + o), (t - .5) * L, zk(t) + (zg(t) - zk(t)) * (1 - cos(a)) ** .80 if u > 0 else zk(t)))
        for s in (-1, 1):
            for k in range(K):
                u0, u1 = k / K, (k + 1) / K; run = []; col = shade(c, r.uniform(.84, 1.12)); gone = [set(range(a, b)) for q, kk, a, b in gaps if q == s and kk == k]; gone = set().union(*gone) if gone else set()
                for i in range(S + 1):
                    if i < S and i not in gone or i > 0 and (i - 1) not in gone: run.append(i)
                    if (i == S or i in gone) and len(run) > 1:
                        J0 = [r.uniform(-.03, .03) for _ in range(2)]; rings = [[M @ (at(s, T[j], u0 + .012, .022) + Vector((0, J0[0] * (j == run[0]) , 0))), M @ at(s, T[j], u1 + (.02 if k < K - 1 else 0), .010), M @ at(s, T[j], u1, -.030), M @ at(s, T[j], u0 + .012, -.024)] for j in run]; m.loft(rings if s > 0 else [q[::-1] for q in rings], col, tex="grain")
                    if i in gone: run = []
            top = [i for i in range(S + 1) if not any(q == s and kk == K - 1 and a <= i < b for q, kk, a, b in gaps)]; runs = []
            for i in top: (runs[-1].append(i) if runs and runs[-1][-1] == i - 1 else runs.append([i]))
            for q in runs:
                if len(q) > 1: m.loft([[M @ (at(s, T[j], 1) + Vector((s * a * .045, 0, .02 + b * .028))) for a, b in (SQ if s > 0 else SQ[::-1])] for j in q], trim, tex="grain")
            for i in range(1, S): rod(m, [M @ at(s, T[i] + .02, u, -.055) for u in (.02, .25, .5, .75, .98)], .034 if B > 2 else .028, shade(DWOOD, 1.1), 5)
        m.loft([[M @ (Vector((x * .045, (t - .5) * L, zk(t) + z)) + Vector((0, -.05 if t == 0 else 0, 0))) for x, z in ((-1, -.09), (1, -.09), (1, .04), (-1, .04))] for t in T], DWOOD, tex="grain"); rod(m, [M @ Vector((0, -.5 * L - .02, zk(0) - .05)), M @ Vector((0, -.5 * L - .10, H * 1.0)), M @ Vector((0, -.5 * L - .16, zg(0) + .20))], [.075, .065, .05], shade(trim, .9), 6)
        for k in range(5): u = (k + .5) / 5; z0, z1 = k / 5, (k + 1) / 5; f = lambda q: at(1, 1, q ** .8); a, b = f(z0), f(z1); m.loft([[M @ Vector((x, L / 2 + y, z)) for x, z in ((-a.x, a.z), (a.x, a.z), (b.x, b.z - .01), (-b.x, b.z - .01))] for y in (.05, -.01)], shade(c, (.9, 1.08, .96, 1.12, .92)[k]), tex="grain")
        for i in range(3, S): (m.loft([[M @ Vector((x * w(T[i]) * .80, (T[i] - .5) * L + y * L / S * .40, H * floor + z * .02)) for y, z in SQ] for x in (-1, r.uniform(.2, 1))], shade(WOOD, r.uniform(.78, 1.02)), tex="grain") if i not in (6, 7) else None)
        return at, zg, w
    def mast(m, M, y, h, r_, lean, sail, stripes=None, yard=1.5, z=.35):
        N = M @ m.xf((0, y, z), lean); rod(m, [N @ Vector((0, 0, -.35)), N @ Vector((0, 0, h * .5)), N @ Vector((0, 0, h))], [r_, r_ * .86, r_ * .72], shade(WOOD, .9), 8); q = N @ Vector((0, 0, h)); [rod(m, [q + Vector((.03 * cos(a), .03 * sin(a), -.05)), q + Vector((.06 * cos(a + 30), .06 * sin(a + 30), .12 + .06 * (a % 2)))], [.024, .003], shade(WOOD, 1.25), 4) for a in (10, 95, 190, 285)]
        e = [N @ Vector((-yard * .62, -.10, h * .80)), N @ Vector((0, -.12, h * .74)), N @ Vector((yard * .55, -.10, h * .60))]; rod(m, e, [.032, .045, .028], WOOD, 6); [m.ring(tuple(N @ Vector((0, -.05, h * .74 + d))), r_ * 1.25, .012, ROPE, 9, 4, tex="cloth") for d in (-.03, .0, .03)]; n = 6; rows = []
        for k in range(5): t = k / 4; rows.append([e[0].lerp(e[2], .06 + .80 * i / n) + Vector((.03 * math.sin(k * 1.7 + i), -.10 * math.sin(math.pi * t) - .05 * math.sin(i * 1.3 + k), -t * h * (.34 + .14 * math.sin(i * 2.1 + 1) - .05 * i / n))) for i in range(n + 1)])
        sheet(m, rows[::-1], None, lambda k, i: dye(sail if not stripes or i % 2 == 0 else stripes, "cloth")); return N
    def round_about(m, L, B, c, seed, barrels=1, planks=4):
        r = random.Random(seed); [plank(m, (x, y, r.uniform(-.02, .03)), r.uniform(.7, 1.1), .19, shade(c, r.uniform(.9, 1.2)), r.uniform(-80, 80), r.uniform(-5, 5)) for x, y in ((B * .62, .75), (-B * .70, L * .30), (B * .52, -L * .36), (-B * .60, -L * .24))[:planks]]; [barrel(m, (x, y, .02), (82, 10, a)) for x, y, a in ((B * .70, -.35, 40), (-B * .66, .20, -30), (B * .60, L * .30, 100))[:barrels]]
        for k in range(7): a = r.uniform(0, 360); p = Vector((B * .55 * cos(a), L * .42 * sin(a), -.02)); rod(m, bend([p, p + Vector((r.uniform(-.12, .12), r.uniform(-.12, .12), .04)), p + Vector((r.uniform(-.25, .25), r.uniform(-.25, .25), -.02))], 2), .022, WEED, 5, "grass")
    R0 = (16, -24, 0); HO = [(1, 2, 3, 6), (1, 3, 3, 7), (1, 4, 4, 7), (1, 5, 4, 6), (-1, 4, 7, 10), (-1, 5, 6, 11), (-1, 3, 8, 9)]

    @add
    def wreck_small(m):
        """Somebody had a bad day."""
        m.ao = .46; M = m.xf((0, 0, -.42), R0); c = "#7a5a3a"; at, zg, w = hull(m, M, 3.6, 1.7, .95, c, "#5a4028", HO, 3); mast(m, M, -.35, 2.0, .085, (-4, -6, 0), "#d8cba8", yard=1.2); round_about(m, 3.6, 1.7, c, 3); [m.loft([[M @ Vector((x * w(t) * .86, (t - .5) * 3.6 + y * .11, .62 + z * .025)) for y, z in SQ] for x in (-1, 1)], shade(c, 1.2), tex="grain") for t in (.40, .72)]
        rod(m, [M @ Vector((.55, .9, .70)), Vector((1.55, 1.25, .02))], .022, WOOD, 6); m.loft([[Vector((1.55, 1.25, .02)) + Vector((x * .09, y, z * .016)) for x, z in SQ] for y in (-.05, .34)], WOOD, tex="grain")
    @add
    def wreck_merchant(m):
        """The cargo got out all right."""
        m.ao = .46; M = m.xf((0, 0, -.52), R0); c = "#8a4a2a"; at, zg, w = hull(m, M, 5.0, 2.2, 1.12, c, "#c9a23a", HO, 5); mast(m, M, -.45, 2.05, .11, (-4, -4, 0), "#a83232", "#e8dcc0", 1.7); round_about(m, 5.0, 2.2, c, 5, 2); crate(m, M @ Vector((.15, .95, .72)), (16, -24, 14), .24); crate(m, M @ Vector((-.42, 1.45, .74)), (16, -20, -20), .21, "#8f6a3c"); crate(m, (1.55, 1.70, .06), (14, -9, 24), .24); barrel(m, M @ Vector((.05, 1.75, .74)), (10, -20, 0)); [m.ball((1.50 + x, 1.62 + y, .30), .065, c_, sub=2, tex="flat") for x, y, c_ in ((0, 0, "#e8902a"), (.12, .05, "#e8902a"), (.03, .13, "#c8402f"))]
    @add
    def wreck_dhow(m):
        """She was fast. The rock wasn't in a hurry."""
        m.ao = .46; M = m.xf((0, 0, -.46), R0); c = "#a87a44"; at, zg, w = hull(m, M, 4.4, 1.8, 1.0, c, "#2f7a78", HO, 7); N = M @ m.xf((0, -.30, .35), (-4, -4, 0)); rod(m, [N @ Vector((0, 0, -.3)), N @ Vector((0, .05, 1.0)), N @ Vector((0, -.05, 1.85))], [.095, .08, .06], shade(WOOD, .9), 8); a, b = N @ Vector((-.72, -1.05, .55)), N @ Vector((.40, 1.15, 1.95)); Y = bend([a, a.lerp(b, .5) + Vector((0, 0, .12)), b], 3); rod(m, Y, [.024, .034, .040, .044, .044, .040, .034, .024][:len(Y)] if len(Y) <= 8 else .036, WOOD, 6)
        n = len(Y) - 1; foot = N @ Vector((.30, 1.0, .50)); sheet(m, [[Vector(Y[i]).lerp(foot.lerp(a, 1 - i / n), v) + Vector((-.16 * math.sin(math.pi * v) * math.sin(math.pi * i / n), 0, -.05 * math.sin(i * 2.3) * v)) for i in range(n + 1)] for v in (.80, .55, .28, .02)], None, lambda k, i: dye("#e0a83a" if (k + i) % 5 else "#f0d890", "cloth")); round_about(m, 4.4, 1.8, c, 7); [m.lathe([(.05, 0), (.12, .06), (.13, .16), (.07, .26), (.06, .32), (.08, .34)], "#b0603a", 12, tuple(M @ Vector((x, y, .44))), (16, -24, 0), tex="rock") for x, y in ((.15, 1.0), (-.20, 1.25))]
        m.ring(tuple(M @ Vector((-.88, -.9, .80))), .10, .012, GOLD, 14, 4, (0, 80, 20), tex="metal")
    def castle(m, M, L, B, H, c, trim, glass):
        """The back of a big ship, where the captain was."""
        z0 = H * .95; y0, y1 = L * .27, L * .5; b0, b1 = B * .44, B * .40; m.loft([[M @ Vector((x * (b0 + (b1 - b0) * t), y0 + (y1 - y0) * t + .02, z0 + z * (.62 + .10 * t))) for x, z in ((-1, 0), (1, 0), (.94, 1), (-.94, 1))] for t in (0, .5, 1)], shade(c, 1.12), tex="grain")
        P_ = lambda x, t, z: M @ Vector((x * (b0 * 1.05 + (b1 - b0) * t), y0 - .06 + (y1 - y0 + .14) * t, z0 + .66 + .10 * t + z))
        for k in range(7): x0, x1 = -1 + 2 * k / 7, -1 + 2 * (k + 1) / 7 - .02; m.loft([[P_(x, t, z) for x, z in ((x0, 0), (x1, 0), (x1, .045), (x0, .045))] for t in (0, 1)], shade(WOOD, (.9, 1.05, .82, 1.1, .94, 1.02, .86)[k]), tex="grain")
        for a, b in (((-1, 0), (-1, 1)), ((1, 0), (1, 1)), ((-1, 1), (1, 1))):
            n = 5; [rod(m, [P_(a[0] + (b[0] - a[0]) * u, a[1] + (b[1] - a[1]) * u, .04), P_(a[0] + (b[0] - a[0]) * u, a[1] + (b[1] - a[1]) * u, .26)], .022, shade(c, 1.35), 5) for u in [q / n for q in range(n + 1)] if not (a[0] > 0 and b[0] > 0 and .3 < u < .7)]
            if a[0] > 0 and b[0] > 0: [rod(m, [P_(1, u, .27), P_(1, v, .27)], .030, trim, 5) for u, v in ((0, .24), (.76, 1))]
            else: rod(m, [P_(*a, .27), P_(*b, .27)], .030, trim, 5)
        e = P_(0, 1.02, .05); m.lathe([(.03, .0), (.03, .24), (.09, .27), (.10, .30)], trim, 9, tuple(e), (16, -24, 0), tex="metal"); m.lathe([(.075, .30), (.085, .40), (.06, .47)], "#ffe6a0", 9, tuple(e), (16, -24, 0), tex="flat"); m.lathe([(.10, .46), (.08, .50), (.02, .57), (.004, .62)], trim, 9, tuple(e), (16, -24, 0), tex="metal")
        for x in (-.55, 0, .55): N = M @ m.xf((x * b1 * 1.1, L / 2 + .035, z0 + .34), (0, 0, 180)); m.loft([[N @ Vector((a * .135, y, b * .17)) for a, b in SQ] for y in (0, -.022)], trim, tex="metal"); m._add([N @ Vector((a * .105, -.0235, b * .14)) for a, b in SQ], [(0, 1, 2, 3)], glass, tex="flat"); [m.loft([[N @ Vector((a * u + e * .009 * v, -.026, b * u + e * .009 * a_)) for e in (-1, 1)] for u in (0, 1)], trim, tex="metal", closed=False) for a, b, v, a_ in ((0, .14, 1, 0), (0, -.14, 1, 0), (.105, 0, 0, 1), (-.105, 0, 0, 1))]
        for s in (-1, 1): p = M @ Vector((s * b1 * .92, L / 2 + .02, z0 + .78)); m.lathe([(.03, 0), (.05, .03), (.03, .06), (.02, .10)], trim, 9, tuple(p), (16, -24, 0), tex="metal")
        return z0
    @add
    def wreck_galleon(m):
        """Twelve guns, and it was a rock that got her."""
        m.ao = .46; M = m.xf((0, 0, -.66), R0); c = "#4a2f22"; T_ = "#d8b45a"; at, zg, w = hull(m, M, 6.4, 2.8, 1.35, c, T_, HO, 9, .50); castle(m, M, 6.4, 2.8, 1.35, c, T_, "#ffd88a"); mast(m, M, -.85, 2.15, .14, (-4, -3, 0), "#2f3a5a", "#d8d0bc", 1.9); round_about(m, 6.4, 2.8, c, 9, 3)
        for t in (.36, .52, .68):
            for s in (-1, 1):
                p, q = at(s, t, .74, .03), at(s, t, .74, .30); d = Vector((s, 0, 0)); n = 9; m.loft([[M @ (p + Vector((s * (.004 + e), a * .15, b * .13))) for a, b in (SQ if s > 0 else SQ[::-1])] for e in (0, .02)], shade(c, .5), tex="flat"); m.loft([[M @ (p + Vector((s * x, cos(360 * i / n) * r_, sin(360 * i / n) * r_ * s))) for i in range(n)] for x, r_ in ((-.05, .085), (.26, .070), (.27, .088), (.31, .088), (.31, .045), (.20, .045))], [FE, FE, FEL, FEL, "#101014"], tex="metal"); m.loft([[M @ (p + Vector((s * (.02 + .17 * u), a * .16, .15 + .10 * u + b * .014))) for a, b in (SQ if s > 0 else SQ[::-1])] for u in (0, 1)], "#a83232", tex="grain")
    @add
    def wreck_royal(m):
        """She had a crown on the front, and a cook who could do swans."""
        m.ao = .46; M = m.xf((0, 0, -.60), R0); c = "#3a2f34"; at, zg, w = hull(m, M, 5.8, 2.5, 1.25, c, "#f2cf3d", HO, 11, .50); castle(m, M, 5.8, 2.5, 1.25, c, "#f2cf3d", "#c8b0ff"); mast(m, M, -.70, 2.1, .13, (-4, -3, 0), "#5a2a8a", "#f0e0a8", 1.8); round_about(m, 5.8, 2.5, c, 11, 1); b = M @ Vector((0, -3.02, 1.90)); m.lathe([(.12, 0), (.135, .02), (.13, .08), (.12, .09)], GOLD, 14, tuple(b), (30, -24, 0), tex="metal"); N = m.xf(tuple(b), (30, -24, 0)); [m.loft([[N @ Vector((cos(a + e) * .125, sin(a + e) * .125, .08)) for e in (-16, 16)] + [N @ Vector((cos(a) * .15, sin(a) * .15, .20))] + [N @ Vector((cos(a) * .10, sin(a) * .10, .12))]] * 1 + [[N @ Vector((cos(a) * .125, sin(a) * .125, .10))] * 4], GOLD, tex="metal") for a in range(0, 360, 60)]
        slab(m, (1.62, 1.05, .10), (.62, .42, .34), "#5a2a4a", .02, (10, -8, 24)); slab(m, (1.62, 1.05, .27), (.66, .46, .06), GOLD, .012, (10, -8, 24), "metal"); [m.ball((1.55 + x, 1.0 + y, .32), .035, c_, (1, 1, .5), 1, tex="metal") for x, y, c_ in ((0, 0, GOLD), (.12, .08, GOLD), (.16, -.06, "#e84a5a"), (-.10, .10, "#6fd0e8"))]
    @add
    def wreck_frozen(m):
        """The sea stopped, and so did she."""
        m.ao = .42; M = m.xf((0, 0, -.55), R0); c = "#5a6a74"; at, zg, w = hull(m, M, 5.4, 2.3, 1.18, c, "#c3c8cc", HO, 13); mast(m, M, -.60, 2.0, .12, (-4, -4, 0), "#7fa8c8", "#e4f0f6", 1.7); round_about(m, 5.4, 2.3, "#7a8a94", 13, 1, 2); r = random.Random(3); ICE = "#b4d8e8"
        for x, y, d, h, q in ((1.35, .45, (.22, .0, 1), 1.75, .42), (1.62, .95, (.45, .2, 1), 1.0, .30), (1.05, -.25, (.3, -.4, 1), .95, .26), (-1.15, 1.55, (-.25, .1, 1), 1.35, .40), (-1.50, 1.05, (-.6, 0, 1), .80, .26), (.25, 2.35, (0, .25, 1), 1.55, .36), (-.35, 2.50, (-.3, .4, 1), .85, .24), (-1.05, -1.9, (-.4, -.3, 1), .75, .26), (.85, -2.1, (.4, -.3, 1), .65, .22)): ores.crystal(m, Vector((x, y, -.30)), Vector(d).normalized(), h, q, ICE, 6, "#f4fcff", "snow")
        for x, y, z, q, s in ((-.20, 1.1, .74, .42, (1.2, 1.3, .30)), (.30, 1.9, .80, .34, (1.2, 1, .32)), (-.35, -1.6, .80, .28, (1, 1.4, .3))): p = M @ Vector((x, y, z)); m.ball(tuple(p), q, "#eef5fa", s, 2, .07, (16, -24, 0), tex="snow")
        n = 20; m.loft([[Vector((cos(360 * i / n) * 1.75 * q * (1 + .12 * math.sin(i * 1.7)), sin(360 * i / n) * 2.75 * q * (1 + .08 * math.sin(i * 2.3)), z)) for i in range(n)] for q, z in ((1.0, -.10), (.98, .02), (.90, .045), (.3, .05))], "#dcecf4", tex="snow"); [m.lathe([(.030, 0), (.018, -.12), (.002, -.26 - .08 * (k % 3))], "#e4f4fa", 6, tuple(M @ (at(1, .30 + .10 * k, 1, .02))), tex="snow") for k in range(7)]
    @add
    def wreck_gone(m):
        """Three planks and an apology."""
        r = random.Random(2); [plank(m, (x, y, .03), l, .18, shade("#6a5038", k), a, t) for x, y, l, a, t, k in ((0, 0, .90, 20, 4, 1.05), (.72, .60, .72, -40, -3, .92), (-.62, .50, .80, 70, 5, 1.12), (.20, -.42, .50, -12, 2, .85))]; barrel(m, (-.20, .62, .0), (84, 6, 24), .72); rod(m, bend([(.30, .20, .06), (.55, .28, .05), (.62, .02, .05), (.40, -.10, .05)], 3), .018, ROPE, 5, "cloth"); [rod(m, bend([(x, y, .0), (x + .1, y - .06, .05), (x + .22, y + .04, .0)], 2), .018, WEED, 5, "grass") for x, y in ((-.7, .1), (.5, -.3))]
