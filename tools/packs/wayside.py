"""Tents of the bazaar, copper pipes, the charcoal clamp, the anglers' board, a float on a loose rope, bones and rubble. Everything faces -y."""

def props(P, g):
    import math, random, ores
    from types import SimpleNamespace
    from mathutils import Vector
    from blender_lib import dye, oval, tube, bend, mix
    WOOD, DWOOD, STONE, DSTONE, IRON, shade = g["WOOD"], g["DWOOD"], g["STONE"], g["DSTONE"], g["IRON"], g["shade"]
    J = SimpleNamespace(**g["JOINERY"]); add, slab, sheet, sin, cos = J.add, J.slab, J.sheet, J.sin, J.cos
    BRASS, GOLD, FE, FEL = J.BRASS, J.GOLD, J.FE, J.FEL; ROPE = "#c8b07a"; PAPER = "#f2ead6"; COPPER = "#b8683c"; VERDI = "#5fa08c"
    SQ = ((-1, -1), (1, -1), (1, 1), (-1, 1))
    def rod(m, pts, r, col, n=7, tex="grain"): m.loft(tube(pts, r if isinstance(r, list) else [r] * len(pts), n), col, tex=tex)

    # ------------------------------------------------ the bazaar
    def pavilion(m, R, H, c1, c2, n=16):
        """Open at the front. Whoever's inside can see you looking."""
        m.ao = .16; c1, c2 = dye(c1, "cloth"), dye(c2, "cloth"); W = .98; at = lambda i, q, z: Vector((cos(-90 + 360 * (i - .5) / n) * q, sin(-90 + 360 * (i - .5) / n) * q, z)); E = R * 1.08
        def cloth(rows, c, back=0.0):
            k_, h = len(rows[0]) - 1, len(rows) - 1; m.loft(rows, c, tex="cloth", closed=False)
            if back: o = lambda k, i: (rows[k][min(i + 1, k_)] - rows[k][max(i - 1, 0)]).cross(rows[min(k + 1, h)][i] - rows[max(k - 1, 0)][i]).normalized() * back; m.loft([[rows[k][i] - o(k, i) for i in range(k_, -1, -1)] for k in range(h + 1)], shade(c, .84), tex="cloth", closed=False, ghost=True)
        for i in range(n):
            c, d = (c1, c2) if i % 2 else (c2, c1)
            if i not in (0, 1, n - 1): cloth([[at(i + u, R + .04 * math.sin(math.pi * u) * (1 - v) + .05 * (1 - v), W * v) for u in (0, .5, 1)] for v in (0, .5, 1)], c, .025)
            cloth([[at(i + u, E * (1 - v) ** .90 + .045, W - .02 + (H - W) * v ** 1.24 - .055 * math.sin(math.pi * u) * math.sin(math.pi * v)) for u in (0, .5, 1)] for v in (0, .2, .45, .7, .9, 1)], d); cloth([[at(i + u, E + .05, W - .01 - q * (1 if k < 2 else .45 + .55 * math.sin(math.pi * u))) for u in (0, .25, .5, .75, 1)] for k, q in enumerate((0, .10, .24))], c); rod(m, [at(i, E + .056, W), at(i + 1, E + .056, W)], .016, GOLD, 5, "cloth")
        for s, i in ((-1, n - 1), (1, 2)):
            p = at(i, R + .03, 0); m.loft([[p + Vector((-s * .02 + w * cos(a), -.03 + w * .8 * sin(a), z)) for a in range(0, 360, 60)] for z, w in ((W, .03), (.72, .055), (.55, .075), (.34, .055), (.02, .060))], c2, tex="cloth"); m.ring(tuple(p + Vector((-s * .02, -.03, .55))), .080, .014, GOLD, 10, 5, tex="cloth")
        for i in range(1, n, 3): a = at(i, E + .05, W); o = Vector((a.x, a.y, 0)).normalized(); b = Vector((a.x, a.y, 0)) + o * .22; rod(m, [a, b + Vector((0, 0, .06))], .009, ROPE, 4, "cloth"); rod(m, [b + Vector((0, 0, -.02)), b + o * .03 + Vector((0, 0, .15))], .018, DWOOD, 5)
        rod(m, [(0, 0, 0), (0, 0, H + .52)], .040, WOOD, 8); m.lathe([(.09, H - .04), (.10, H), (.05, H + .05), (.045, H + .09)], GOLD, 12, tex="metal"); m.lathe([(.03, H + .50), (.065, H + .54), (.065, H + .60), (.02, H + .66), (.004, H + .72)], GOLD, 10, tex="metal"); sheet(m, [[(.045 + .42 * i / 6, .035 * math.sin(i * 1.2) * i / 6, H + .46 - .10 * i / 6 - .20 * (1 - v) * (1 - i / 6)) for i in range(7)] for v in (0, .5, 1)], c1)
    add(lambda m: pavilion(m, 1.75, 3.0, "#a8303a", "#eadfc4"), "sands_tent_a"); add(lambda m: pavilion(m, 1.45, 2.6, "#33427a", "#dd9a34", 14), "sands_tent_b"); add(lambda m: pavilion(m, 1.55, 2.7, "#2f7f86", "#eadfc4", 14), "sands_tent_c")
    SA, SB = "#d2b283", "#e6d0a2"
    @add
    def sands_rubble(m):
        """It was a wall. It's thinking about being a path."""
        m.ao = .50; r = random.Random(7); [J.stone(m, (x, y, z), (a, b, c), shade((SA, SB)[k % 2], r.uniform(.88, 1.08)), 40 + k, .05) for k, (x, y, z, a, b, c) in enumerate(((-.10, .16, .11, .42, .30, .22), (.30, -.20, .10, .38, .28, .20), (.02, -.34, .08, .26, .22, .16), (.12, .04, .28, .36, .26, .18), (.46, .16, .07, .22, .20, .14)))]; [ores.stone(m, (x, y, q * .5), q, shade(SB, r.uniform(.85, 1.05)), random.Random(k), 8, (1, 1, .8), -q * .5 - .02, .055) for k, (x, y, q) in enumerate(((-.24, -.18, .07), (.56, -.02, .06), (.16, .38, .08), (-.22, .38, .05)))]
        m.ball((.14, 0, .0), .42, dye("#d8bc80", "dirt"), (1.2, 1.1, .18), 2, .08, tex="dirt")
    @add
    def sands_bones(m):
        """Somebody's camel. It was a good one, by the look of it."""
        m.ao = .42; B = "#e4dcc6"; m.loft([[Vector((.24 + cos(360 * i / 12) * a, y, z + sin(360 * i / 12) * b)) for i in range(12)] for y, z, a, b in ((.25, .11, .04, .05), (.19, .13, .10, .10), (.07, .14, .115, .105), (-.05, .115, .090, .080), (-.17, .080, .056, .048), (-.27, .060, .044, .032))], B, tex="flat")
        for s in (-1, 1): m.ball((.24 + s * .078, -.005, .165), .036, "#1f1a16", (.5, 1.1, .9), 2, tex="flat"); m.ball((.24 + s * .022, -.262, .072), .013, "#1f1a16", (.8, .8, 1), 1, tex="flat"); m.loft([[Vector((.24 + s * x, y, z + e)) for e in (-.012, .012)] + [Vector((.24 + s * (x + .012), y, z))] for x, y, z in ((.085, .10, .10), (.100, .02, .085), (.075, -.08, .070))], shade(B, .92), tex="flat")
        m.loft([[Vector((.24 + x, y, z)) for x, z in ((-.045, .012), (.045, .012), (.036, .034), (-.036, .034))] for y in (-.24, -.05, .08)], shade(B, .88), tex="flat"); [m.box((.24 - .036 + .012 * k, -.262, .040), (.008, .012, .020), "#f4eedc", tex="flat") for k in range(7)]
        for i in range(5): y = .20 - .10 * i; q = 1 - .10 * abs(i - 1.5); [rod(m, bend([(-.12, y, .10), (-.12 + s * .10 * q, y - .01, .20 * q + .04), (-.12 + s * .165 * q, y - .02, .10), (-.12 + s * .13 * q, y - .03, -.01)], 2), [.016, .016, .015, .014, .013, .010, .006], B, 5, "flat") if (i, s) != (3, 1) else None for s in (-1, 1)]; m.ball((-.12, y, .10), .034, shade(B, .96), (1, 1.1, .9), 1, tex="flat")
        rod(m, [(-.02, -.34, .025), (.20, -.40, .030)], [.020, .017], B, 6, "flat"); [m.ball((x, y, .028), .029, B, (1, 1, .8), 1, tex="flat") for x, y in ((-.035, -.325), (-.030, -.355), (.215, -.39), (.212, -.418))]; m.ball((.05, .0, -.02), .36, dye("#d8bc80", "dirt"), (1.2, 1.1, .16), 2, .08, tex="dirt")

    # ------------------------------------------------ in the Kettle Hills
    def pipe(m, a, b, r, col, bands=(), n=14):
        """Rolled, seamed and riveted. bands: how far along it has a collar with bolts in."""
        a, b = Vector(a), Vector(b); d = b - a; l = d.length; d.normalize(); u = d.orthogonal().normalized(); v = d.cross(u); S = lambda q, t: [a + d * l * t + u * q * cos(360 * i / n) + v * q * sin(360 * i / n) for i in range(n)]
        m.loft([S(r, 0), S(r, 1)], lambda k, i: shade(col, (1, 1.04, .97)[i % 3]), tex="metal")
        for t in bands: e = .034 / l; m.loft([S(r, t - e), S(r * 1.34, t - e), S(r * 1.38, t - e * .8), S(r * 1.38, t + e * .8), S(r * 1.34, t + e), S(r, t + e)], BRASS, tex="metal", caps=(False, False)); [m.ball(tuple(a + d * (l * t + s * .040) + u * r * 1.20 * cos(q) + v * r * 1.20 * sin(q)), r * .10 + .004, FE, sub=1, tex="metal") for q in range(0, 360, 60) for s in (-1, 1)]
    def leg(m, x, z, y=0.0, w=.05): m.loft([[Vector((x + a * w * .7, y + b * w * 1.3, q)) for a, b in SQ] for q in (.06, z)], FE, tex="metal"); slab(m, (x, y, .05), (.27, .35, .10), DSTONE, .018, tex="rock"); [m.ball((x + a * .09, y + b * .12, .105), .016, FEL, (1, 1, .7), 1) for a, b in SQ]
    def saddle(m, x, y, z, r): m.loft([[Vector((x + e, y + cos(t) * r * 1.10, z + sin(t) * r * 1.10)) for t in range(180, 361, 20)] + [Vector((x + e, y + cos(t) * r * 1.02, z + sin(t) * r * 1.02)) for t in range(360, 179, -20)] for e in (-.05, .05)], FE, tex="metal")
    @add
    def copper_pipe(m): m.ao = .40; pipe(m, (-.5, 0, .55), (.5, 0, .55), .19, COPPER, (.06,)); saddle(m, .10, 0, .55, .19); leg(m, .10, .36)
    @add
    def copper_pair(m): m.ao = .40; pipe(m, (-.5, .14, .42), (.5, .14, .42), .15, COPPER, (.07,)); pipe(m, (-.5, -.14, .74), (.5, -.14, .74), .11, VERDI, (.07,)); saddle(m, .15, .14, .42, .15); saddle(m, .15, -.14, .74, .11); leg(m, .15, .28, .14); leg(m, .15, .62, -.14, .036)
    @add
    def wall_pipes(m):
        m.ao = .34; pipe(m, (-.5, -.12, 1.90), (.5, -.12, 1.90), .09, COPPER, (.07,), 12); pipe(m, (-.5, -.12, 2.12), (.5, -.12, 2.12), .06, VERDI, (.62,), 10); slab(m, (.12, -.025, 2.0), (.12, .05, .46), FE, .008, tex="metal"); [m.loft([[Vector((.12 + e, -.12 + cos(t) * r * q, z + sin(t) * r * q)) for q, t in [(1.16, t) for t in range(-60, 241, 30)] + [(1.02, t) for t in range(240, -61, -30)]] for e in (-.03, .03)], FE, tex="metal") for z, r in ((1.90, .09), (2.12, .06))]; [m.ball((.12 + x, -.052, z), .013, FEL, (1, .6, 1), 1) for x in (-.04, .04) for z in (1.80, 2.02, 2.20)]

    # ------------------------------------------------ and the rest
    def clamp(m, st):
        """You build a fire, and then you stop it. That's charcoal."""
        m.ao = .48; r = random.Random(6); n = 26; E = "#4f3d2c"; m.loft([[Vector((cos(360 * i / n) * q * (1 + .035 * math.sin(i * 1.7)), sin(360 * i / n) * q * (1 + .03 * math.sin(i * 2.3)), z)) for i in range(n)] for q, z in ((.95, 0), (.93, .05), (.82, .085), (.02, .09))], [shade(E, .9), E, shade(E, .8)], tex="dirt")
        if st == "":
            for ring_, (k, q0, q1, h) in enumerate(((10, .56, .15, .92), (7, .36, .11, 1.0))):
                for i in range(k): a = 360 * (i + .4 * ring_) / k + r.uniform(-6, 6); p, q = Vector((cos(a) * q0, sin(a) * q0, .08)), Vector((cos(a) * q1, sin(a) * q1, h + r.uniform(-.05, .06))); c = shade("#7a5a3c", r.uniform(.84, 1.14)); rod(m, [p, p.lerp(q, .5) + Vector((r.uniform(-.015, .015), r.uniform(-.015, .015), 0)), q], [.066, .062, .058], c, 7, "bark"); d = (q - p).normalized(); u = d.orthogonal().normalized(); v = d.cross(u); m._add([q + d * .003 + u * .050 * cos(60 * j) + v * .050 * sin(60 * j) for j in range(6)], [tuple(range(6))], "#d8b888", tex="flat")
            rod(m, [(0, 0, .08), (.01, 0, 1.30)], .042, DWOOD, 7, "bark"); [rod(m, [Vector((cos(a) * .72, sin(a) * .72, .115)), Vector((cos(a + 24) * .74, sin(a + 24) * .74, .125))], .045, "#6a4e34", 6, "bark") for a in (200, 228, 40)]
        else:
            lit = st == "lit"; c = "#5c4833" if lit else "#3c3430"; rows = [[Vector((cos(360 * i / n) * q * (1 + .045 * math.sin(i * 1.3 + z * 5) + .03 * math.sin(i * 2.9)), sin(360 * i / n) * q * (1 + .045 * math.sin(i * 1.6 + z * 4)), z)) for i in range(n)] for q, z in ((.86, .05), (.88, .22), (.82, .46), (.68, .72), (.46, .92), (.22, 1.04), (.12, 1.05))]; m.loft(rows, lambda k, i: shade(c, 1.10 - .05 * k + .05 * ((i * 7 + k * 3) % 3 - 1)), tex="dirt")
            for k in range(16): a = r.uniform(0, 360); z = r.uniform(.12, .80); q = .90 * (1 - (z / 1.15) ** 2) ** .5; M = m.xf((cos(a) * q, sin(a) * q, z), (0, 0, a)) @ m.xf((0, 0, 0), (0, -52 * z, 0)); m.loft([[M @ Vector((e, x * .10, y * .075)) for x, y in SQ] for e in (-.02, .035)], shade("#5f7a34" if lit else "#4a4a34", r.uniform(.8, 1.15)), tex="grass")
            for i in range(7): a = 360 * i / 7 + 17; q = .885; m.lathe([(.085, 0), (.075, .02), (.045, .03)], "#241c18", 9, (cos(a) * q, sin(a) * q, .26), (0, 90, a), tex="dirt"); (m.ball((cos(a) * (q + .012), sin(a) * (q + .012), .26), .052, "#ff7a20", (1, 1, 1), 1, mat="glow") if lit else None)
            m.lathe([(.15, 1.02), (.17, 1.05), (.15, 1.10), (.10, 1.08), (.09, 1.00)], shade(c, .7), 12, tex="dirt"); (m.ball((0, 0, 1.08), .085, "#ffb040", (1, 1, 1.5), 2, mat="glow") if lit else [ores.stone(m, (x, y, .10), .09, "#26242a", random.Random(k), 8, (1, 1, .8), -.12, .05) for k, (x, y) in enumerate(((.86, -.30), (.78, -.46), (-.90, .16)))])
    add(lambda m: clamp(m, ""), "tr_clamp"); add(lambda m: clamp(m, "lit"), "tr_clamp_lit"); add(lambda m: clamp(m, "done"), "tr_clamp_done")
    @add
    def tr_anglers(m):
        """The biggest of each, and who says so."""
        m.ao = .42; r = random.Random(5)
        for x in (-.50, .50): m.loft([[Vector((x + a * .058, b * .058, z)) for a, b in SQ] for z in (0, 1.80)], DWOOD, tex="grain"); m.lathe([(.055, 1.80), (.07, 1.82), (.05, 1.87), (.01, 1.90)], BRASS, 9, (x, 0, 0), tex="metal"); [ores.stone(m, (x + .06 * s, -.05, .03), .08, "#8a867c", random.Random(int(x * 10) + s), 8, (1, 1, .8), -.05, .05) for s in (-1, 1)]
        [slab(m, (0, .0, .87 + .145 * i), (.98, .045, .140), shade("#8a9aa0", r.uniform(.90, 1.08)), .006) for i in range(5)]
        for s in (-1, 1): m.loft([[Vector((x, s * .012 + s * y, 1.72 - .10 * (y / .17) + e)) for y, e in ((0, .06), (.18, .03), (.18, .0), (0, .03))][::s] for x in (-.68, .68)], shade("#2f5a7a", 1.0 if s < 0 else .85), tex="grain")
        F = "#8fb0c0"; n = 10; m.loft([[Vector((x, -.045 + sin(360 * i / n) * b * .45, 1.37 + cos(360 * i / n) * b)) for i in range(n)] for x, b in ((-.34, .006), (-.30, .045), (-.20, .085), (-.05, .105), (.10, .085), (.22, .045), (.28, .030))], lambda k, i: mix(F, "#e4eef0", .55 if i in (3, 4, 5, 6) else 0) if k > 1 else shade(F, .92), tex="flat")
        m._add([Vector(p) for p in ((.26, -.06, 1.37), (.40, -.06, 1.48), (.355, -.06, 1.37), (.40, -.06, 1.26))], [(3, 2, 1, 0)], shade(F, .8), tex="flat"); m._add([Vector(p) for p in ((-.08, -.052, 1.465), (.02, -.052, 1.555), (.10, -.052, 1.445))], [(0, 2, 1)], shade(F, .78), tex="flat"); m._add([Vector(p) for p in ((-.14, -.096, 1.36), (-.05, -.110, 1.385), (-.04, -.110, 1.315))], [(0, 2, 1)], shade(F, .72), tex="flat"); m.ball((-.245, -.082, 1.395), .017, "#f4f4ec", (1, .6, 1), 2, tex="flat"); m.ball((-.247, -.093, 1.395), .009, "#16181c", (1, .5, 1), 1, tex="flat"); rod(m, bend([(-.335, -.05, 1.345), (-.30, -.075, 1.335), (-.27, -.075, 1.350)], 2), .005, "#3a4a54", 4, "flat")
        for i, (w, c) in enumerate(((.74, 1.0), (.58, .8), (.66, .9))): z = 1.175 - .105 * i; m.loft([[Vector((x, -.027, z + e)) for e in (.036, -.036)] for x in (-.40, .40)], PAPER, tex="flat", closed=False); m.loft([[Vector((x, -.0285, z + e)) for e in (.010, -.010)] for x in (-.36, -.36 + w * .72)], "#2a2a30", tex="flat", closed=False); [m.ball((s * .385, -.030, z), .008, "#b8342c", sub=1, tex="flat") for s in (-1, 1)]
        rod(m, bend([(.56, -.06, .02), (.60, -.08, .95), (.66, -.12, 1.86)], 3), [.018, .017, .016, .014, .012, .010, .008], "#a87f4a", 6); rod(m, bend([(.66, -.12, 1.86), (.70, -.22, 1.30), (.68, -.20, .70)], 2), .003, "#e8e8e0", 3, "flat"); m.lathe([(.004, -.035), (.024, -.008), (.024, .008), (.006, .035)], ["#e8e0cc", "#c8402a", "#c8402a"], 8, (.68, -.20, .66), tex="flat")
    @add
    def loose_rope(m):
        """It was holding something. Haul it in, and find out what isn't there."""
        m.ao = .34; m.ground = False; M = m.xf((0, 0, .10), (12, 0, 0)); n = 16; S = lambda q, z: [M @ Vector((cos(360 * i / n) * q, sin(360 * i / n) * q, z)) for i in range(n)]; m.loft([S(q, z) for q, z in ((.04, -.36), (.19, -.22), (.285, -.06), (.305, .02), (.302, .12), (.25, .26), (.15, .40), (.07, .50), (.06, .56))], ["#a83826", "#b8402a", "#e8e0cc", "#e8e0cc", "#c04a30", "#b8402a", "#b8402a", FE], tex="metal"); rod(m, [M @ Vector((0, 0, .54)), M @ Vector((0, 0, .76))], .022, DWOOD, 7); sheet(m, [[M @ Vector((.02 + .20 * i / 4, .02 * math.sin(i * 1.4), .75 - .13 * (1 - v) - .02 * i)) for i in range(5)] for v in (0, 1)], dye("#ecc34a", "cloth")); m.ring(tuple(M @ Vector((0, 0, .02))), .306, .012, FE, 18, 5, (12, 0, 0), tex="metal"); m.ring(tuple(M @ Vector((.30, 0, .02))), .040, .012, FEL, 10, 5, (90, 0, 20), tex="metal")
        q = bend([(.33, 0, .06)] + [(.42 + .165 * i, .15 * math.sin(i * 1.25 + .4), .035 + .02 * math.sin(i * 2.1)) for i in range(7)], 4); rod(m, q, .040, ROPE, 8, "cloth")
        for k in range(1, len(q) - 1, 2): p = Vector(q[k]); d = (Vector(q[k + 1]) - p); o = Vector((0, 0, 1)).rotation_difference(d.normalized()).to_euler(); m.ring(tuple(p), .041, .007, shade(ROPE, .78), 8, 4, (math.degrees(o.x) + 18, math.degrees(o.y), math.degrees(o.z)), tex="cloth")
        e = Vector(q[-1]); [rod(m, [e, e + Vector((.09, .05 * math.cos(a), .03 * math.sin(a)))], [.013, .004], shade(ROPE, 1.1), 4, "cloth") for a in (0, 1.6, 3.1, 4.7)]; [rod(m, bend([Vector(q[k]), Vector(q[k]) + Vector((.05, .10, .0)), Vector(q[k]) + Vector((.02, .22, -.02))], 2), .012, "#4f7a3a", 4, "grass") for k in (4, 9)]
