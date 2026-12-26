"""Stairs and stumps, ruins and camps, and what stands about in the deserts, the jungle, the works and the snibs' market. Everything faces -y."""

def props(P, g):
    import math, random, ores
    from types import SimpleNamespace
    from mathutils import Vector
    from blender_lib import dye, oval, tube, bend, mix
    WOOD, DWOOD, STONE, DSTONE, IRON, shade = g["WOOD"], g["DWOOD"], g["STONE"], g["DSTONE"], g["IRON"], g["shade"]
    J = SimpleNamespace(**g["JOINERY"]); add, slab, sheet, knob, sin, cos = J.add, J.slab, J.sheet, J.knob, J.sin, J.cos
    BRASS, GOLD, STEEL, FE, FEL = J.BRASS, J.GOLD, J.STEEL, J.FE, J.FEL; MOSS = "#5f7f34"; PAPER = "#f2ead6"; INK = "#4a3a30"
    def rod(m, pts, r, col, n=7, tex="grain"): m.loft(tube(pts, r if isinstance(r, list) else [r] * len(pts), n), col, tex=tex)
    def rock(m, at, r, col, seed, s=(1, 1, .8), n=8, worn=.055): return ores.stone(m, at, r, col, random.Random(seed), n, s, -at[2] - .02 if at[2] < r else None, worn)
    def written(m, M, w, h, lines, col=PAPER, ink=INK):
        q = lambda x, z, a, b, c, d=0: m._add([M @ Vector((x + u * a / 2, d, z + v * b / 2)) for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1))], [(0, 1, 2, 3)], c, tex="flat")
        if col: q(0, 0, w, h, col)
        for k in range(lines): z = h * (.30 - .60 * k / max(1, lines - 1)); a = w * (.74, .62, .70, .40)[k % 4]; q(-w * .37 + a / 2, z, a, h * .055, ink, -.003)
    def turf(m, spots, seed=1):
        for k, (x, y, z, r, s) in enumerate(spots): m.ball((x, y, z), r, shade(MOSS, (1, .86, 1.12)[k % 3]), s, 1, .15, tex="grass")

    # ------------------------------------------------ indoors
    @add
    def stairs(m):
        """The fourth one creaks. Everybody in the house knows, and so does everybody else."""
        m.ao = .46; Y = [.42 - (5 - i) * .155 for i in range(6)]
        for i, y in enumerate(Y):
            z = .4 * (i + 1); slab(m, (0, y + .012, z - .200), (.86, .150, .400), shade(WOOD, (.80, .86)[i % 2]), .004); slab(m, (0, y - .006, z - .016), (.96, .190, .036), shade(WOOD, (1.14, 1.04)[i % 2]), .010)
            m._add([(-.235, y - .066, z - .400), (.235, y - .066, z - .400), (.235, y - .066, z - .034), (-.235, y - .066, z - .034)], [(0, 1, 2, 3)], "#8a2f3a", tex="cloth"); m.loft([[Vector((x, y + b, z + h)) for x in (-.235, .235)] + [Vector((x, y + b, z + h - .008)) for x in (.235, -.235)] for b, h in ((-.106, -.030), (-.104, .008), (.085, .008))], "#9a3a44", tex="cloth")
            for s in (-1, 1): m._add([(s * .200 - .012, y - .104, z + .0095), (s * .200 + .012, y - .104, z + .0095), (s * .200 + .012, y + .085, z + .0095), (s * .200 - .012, y + .085, z + .0095)], [(0, 1, 2, 3)], "#d8b45a", tex="cloth", ghost=True)
            m.cyl((0, y - .078, z - .392 if i else .010), .009, .009, .54, BRASS, 6, (0, 90, 0))
        for s in (-1, 1):
            m.loft([[Vector((s * (.452 + e), y, z)) for y, z in ((-.445, 0), (-.445, .30), (.500, 2.50), (.500, 2.14), (-.30, .28), (-.30, 0))] for e in (0, .040)], DWOOD, tex="grain")
            for y, z0, h in ((-.395, .0, 1.18), (.455, 2.30, .56)): slab(m, (s * .472, y, z0 + h / 2), (.074, .074, h), DWOOD, .010); m.lathe([(.034, 0), (.050, .012), (.030, .030), (.044, .062), (.040, .092), (.004, .108)], shade(DWOOD, 1.16), 12, (s * .472, y, z0 + h))
            rod(m, [(s * .472, -.395, 1.08), (s * .472, .455, 2.80)], .027, shade(WOOD, 1.08), 8); [m.lathe([(.013, 0), (.020, .20 * h), (.012, .34 * h), (.022, .55 * h), (.012, .74 * h), (.014, h)], shade(WOOD, .92), 7, (s * .472, y, zb)) for y in (-.225, -.055, .115, .285) for zb in (.42 + (y + .395) * 2.33,) for h in (.62,)]
    def stump(m, r, seed):
        """What's left. Somebody has counted the rings and written nothing down."""
        m.ao = .50; R = random.Random(seed); n = 13; B = dye("#6b4a2b", "bark"); T = dye("#d2ac74", "grain"); foot = [1 + (.62 if i % 3 == 0 else .10) * R.uniform(.7, 1.15) for i in range(n)]; ring = lambda k, z, w: [Vector((cos(360 * i / n) * r * k * (1 + (foot[i] - 1) * w), sin(360 * i / n) * r * k * (1 + (foot[i] - 1) * w), z + R.uniform(-.006, .006))) for i in range(n)]
        m.loft([ring(1.30, -.04, 1), ring(1.16, .05, .72), ring(1.05, .15, .30), ring(1.0, .275, .10), ring(.955, .305, .06)], lambda k, i: shade(B, (.90, 1.06, .97)[i % 3] * (1 - .05 * k)), tex="bark", caps=(False, False)); top = ring(.955, .306, .06); m._add(top, [tuple(range(n))], T, tex="grain")
        for k, q in enumerate((.86, .64, .42, .22)): a = ring(q, .3085, .04); b = ring(q - .045, .3085, .04); m._add(a + b, [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)], shade(T, .74), tex="flat", ghost=True)
        m.loft([[Vector((x * r, y * r, z)) for x, y in ((.20, -.82), (.74, -.52), (.68, -.44), (.18, -.72))] for z in (.300, .330)] + [[Vector((x * r, y * r, .385)) for x, y in ((.36, -.70), (.50, -.62), (.49, -.60), (.36, -.68))]], shade(T, .92), tex="grain"); turf(m, ((-r * 1.02, r * .20, .10, r * .42, (.55, 1, 1)), (-r * .55, r * .98, .06, r * .34, (1, .6, .8))))
        for x, y, s in ((r * 1.10, -.10, 1.0), (r * 1.16, .06, .7)): m.lathe([(.016 * s, 0), (.014 * s, .055 * s)], "#efe6d2", 7, (x, y, .02), tex="flat"); m.lathe([(.046 * s, .050 * s), (.040 * s, .074 * s), (.018 * s, .092 * s), (.002, .096 * s)], "#c2703a", 9, (x, y, .02), tex="flat")
    add(lambda m: stump(m, .19, 3), "stump_small"); add(lambda m: stump(m, .36, 8), "stump_big")
    @add
    def driftwood(m):
        """It has been further than most people."""
        m.ao = .44; c = "#b0a28c"; r = random.Random(2); p = bend([(-.74, -.10, .075), (-.25, .05, .125), (.28, 0, .100), (.80, .17, .165)], 3); w = [.085, .110, .120, .115, .110, .098, .088, .072, .050, .018]; R = tube(p, w[:len(p)], 9); m.loft([[v * 1 + Vector((r.uniform(-.008, .008), r.uniform(-.008, .008), r.uniform(-.008, .008))) for v in q] for q in R], lambda k, i: shade(c, (.84, 1.06, .95)[(i + k // 3) % 3]), tex="bark")
        for a, b, d, q in (((.10, .02, .13), (.25, -.20, .24), (.36, -.37, .20), .044), ((-.30, .06, .17), (-.38, .20, .30), (-.30, .28, .40), .034), ((.42, .03, .14), (.52, .16, .10), (.66, .27, .03), .030)): rod(m, bend([a, b, d], 2), [q, q * .9, q * .7, q * .45, .006], shade(c, 1.05), 6, "bark")
        for x, y, z, s in ((-.52, -.09, .165, 1), (-.44, -.11, .150, .8), (-.10, -.075, .175, .9)): m.lathe([(.026 * s, 0), (.018 * s, .020 * s), (.008 * s, .022 * s)], "#e8e4d8", 7, (x, y, z), (40, 0, 0), tex="flat")
        m._add([(-.70, .02, .10), (-.45, .17, .02), (-.30, .16, .012), (-.40, .06, .15)], [(0, 1, 2, 3), (3, 2, 1, 0)], "#4f6a3a", tex="flat")

    # ------------------------------------------------ out of doors
    def camp(m, blue):
        """Whoever was here took the warmth with them."""
        m.ao = .46
        for k in range(9): a = 40 * k + 6; rock(m, (cos(a) * .425, sin(a) * .425, .055), .115, shade(STONE, (.86, 1.05, .95)[k % 3]), 30 + k, (1, 1, .82), 8)
        m.ball((0, 0, 0), .36, "#c3c5cb", (1, 1, .14), 2, .10, tex="dirt"); r = random.Random(4)
        for a, l, z in ((15, .32, .10), (78, .30, .13), (140, .31, .11), (205, .20, .06)): p = [Vector((-cos(a) * l, -sin(a) * l, z)), Vector((0, .01, z + .03)), Vector((cos(a) * l, sin(a) * l, z - .02))]; m.loft(tube(p, [.052, .046, .030], 7), lambda k, i: shade("#3a3634", (1, 1.25, .8)[(i + k) % 3]), tex="bark"); m.ball(tuple(p[0]), .046, "#d8d8dc", (.6, .6, 1), 1, .1, tex="flat")
        for k in range(7): a = r.uniform(0, 360); q = r.uniform(.05, .28); m.ball((cos(a) * q, sin(a) * q, .045), r.uniform(.018, .035), ("#2c2828", "#8d8a8c")[k % 2], (1, 1, .7), 1, .2, tex="flat")
        if blue:
            for i, (x, y, z, s) in enumerate(((0, 0, .35, .17), (.09, .03, .66, .22), (-.06, .05, 1.06, .27), (.12, 0, 1.54, .29), (-.03, .04, 2.06, .26), (.14, .02, 2.54, .19), (.02, 0, 2.94, .11))): m.ball((x, y, z), s, ["#4f86d8", "#6fa4ea", "#8fc0f4"][i % 3], (1, 1, 1.15), 2, .10, tex="flat")
            m.ball((0, 0, .3), .16, "#dff4ff", (1, 1, 1.4), mat="glow")
    add(lambda m: camp(m, False), "cold_camp"); add(lambda m: camp(m, True), "cold_camp_blue")
    @add
    def bollard(m):
        """For tying up boats, and sitting on, and feeling sorry for yourself."""
        m.ao = .42; m.lathe([(.175, 0), (.180, .03), (.165, .085), (.125, .120), (.112, .20), (.108, .56), (.125, .600), (.150, .625), (.155, .665), (.150, .700), (.110, .760), (.060, .800), (.004, .812)], dye("#5a6068", "metal"), 16, tex="metal")
        for k in range(4): m.ring((.004 * (-1) ** k, 0, .270 + .034 * k), .126, .019, dye("#c8ac74", "cloth"), 16, 6, (0, (-1) ** k * 3, 0), tex="cloth")
        rod(m, bend([(.12, -.04, .27), (.20, -.10, .16), (.24, -.15, .03), (.34, -.20, .018)], 3), .017, dye("#c8ac74", "cloth"), 6, "cloth"); m.ball((-.02, -.02, .806), .055, "#f0f0ea", (1.2, 1, .25), 1, .15, tex="flat")
    @add
    def tide_bell(m):
        """First bell, wet boots."""
        m.ao = .40
        for x in (-.41, .41): slab(m, (x, 0, 1.05), (.125, .125, 2.10), DWOOD, .014); rod(m, [(x * 1.02, .02, .62), (x * 1.34, .02, .02)], .030, DWOOD, 6); m.ring((x, 0, .16), .090, .020, "#5f7a3a", 10, 5, tex="grass"); rod(m, [(x, 0, 1.70), (x * .56, 0, 2.03)], .026, DWOOD, 6)
        slab(m, (0, 0, 2.10), (1.14, .145, .125), DWOOD, .014); [slab(m, (s * .27, 0, 2.215), (.62, .34, .030), shade(WOOD, .82), .006, (0, s * 14, 0)) for s in (-1, 1)]
        m.ring((0, 0, 2.005), .040, .013, FE, 12, 5, (90, 0, 0), tex="metal"); m.lathe([(.004, 1.985), (.055, 1.975), (.115, 1.935), (.142, 1.880), (.150, 1.760), (.170, 1.640), (.215, 1.545), (.268, 1.490), (.272, 1.470), (.250, 1.468), (.200, 1.540)], [BRASS] * 7 + [shade(BRASS, 1.2), BRASS, shade(BRASS, .5)], 20)
        for z in (1.905, 1.585): m.lathe([((.137 if z > 1.8 else .203), z - .010), ((.146 if z > 1.8 else .212), z), ((.140 if z > 1.8 else .192), z + .012)], shade(BRASS, .78), 20, tex="metal")
        m.cyl((0, 0, 1.52), .010, .010, .16, FE, 6); m.ball((0, 0, 1.455), .050, FE, sub=2); rod(m, bend([(0, 0, 1.41), (.02, -.06, 1.20), (-.01, -.10, .95)], 3), .012, "#d8c090", 6, "cloth"); m.ball((-.012, -.104, .93), .030, "#a83a34", sub=1, tex="cloth")
    @add
    def coal_hopper(m):
        """Opens at the bottom, when it feels like it."""
        m.ao = .46; R = dye("#8a5238", "metal"); Q = lambda x, y, z: [Vector((sx * x, sy * y, z)) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        for x in (-.56, .56):
            for y in (-.34, .34): slab(m, (x, y, .36), (.080, .080, .74), FE, .008, (0, 0, 0), "metal")
        for y in (-.34, .34): rod(m, [(-.56, y, .10), (.56, y, .62)], .018, FE, 5, "metal"); rod(m, [(.56, y, .10), (-.56, y, .62)], .018, FE, 5, "metal")
        m.loft([Q(.20, .16, .30), Q(.20, .16, .40), Q(.56, .36, .66), Q(.90, .44, 1.22), Q(.95, .48, 1.225), Q(.95, .48, 1.300), Q(.88, .42, 1.300), Q(.84, .39, 1.12)], [FE, R, R, FEL, FE, FE, shade(R, .5)], tex="metal", caps=(True, True)); slab(m, (0, -.175, .355), (.34, .025, .115), FEL, .006, tex="metal"); rod(m, bend([(.17, -.19, .36), (.34, -.30, .42), (.40, -.42, .62)], 2), .014, FE, 6, "metal"); m.ball((.405, -.43, .64), .032, "#a83a34", sub=2, tex="flat")
        for x in (-.52, 0, .52): [m.loft([[Vector((x * (.70 + .30 * t) + e, s * (.362 + .083 * t + o), .67 + .55 * t)) for e, o in ((-.022, .002), (-.018, .020), (.018, .020), (.022, .002))] for t in (0, 1)], FE, tex="metal") for s in (-1, 1)]
        m.box((0, 0, 1.13), (1.66, .76, .06), "#17161a", tex="flat"); r = random.Random(3)
        for k in range(15): a = 2.4 * k; q = .125 * math.sqrt(k); ores.stone(m, (math.cos(a) * q * 1.55, math.sin(a) * q * .66, 1.20 + .20 * max(0, 1 - q * 1.7)), r.uniform(.14, .20), ("#2a2a32", "#33333d", "#24242b")[k % 3], r, 8, (1, 1, .85), -.25, .06)
        for k in range(8): rock(m, (r.uniform(-.42, .42), r.uniform(-.48, .05), .03), r.uniform(.04, .075), "#2a2a32", 60 + k)
        rod(m, [(.98, -.30, 1.36), (1.10, -.42, .30)], .022, "#c49a5c", 7); m.loft([[Vector((1.10 + x * .8, -.43 + y, z)) for x, y in ((-.17, .02), (.17, -.02), (.17, -.005), (-.17, .035))] for z in (.02, .34)], FEL, tex="metal"); slab(m, (.972, -.29, 1.42), (.13, .030, .035), "#c49a5c", .006)

    # ------------------------------------------------ the jungle, and what used to be there
    RUIN = dye("#a39f8b", "rock"); VINE = "#4f7a34"
    def cut(m, c, s, seed, a=0, col=RUIN):      # a block with a groove round it, and the odd corner gone
        r = random.Random(seed); M = m.xf(c, (r.uniform(-2, 2), r.uniform(-2, 2), a + r.uniform(-3, 3))); x, y, z = (v / 2 for v in s); b = min(s) * .10; k = shade(col, r.uniform(.86, 1.10)); chip = r.randrange(4); P_ = lambda i, h, w=1.0: [M @ Vector((sx * (x - i) * (w if q == chip and h > 0 else 1), sy * (y - i) * (w if q == chip and h > 0 else 1), h)) for q, (sx, sy) in enumerate(((-1, -1), (1, -1), (1, 1), (-1, 1)))]
        m.loft([P_(b, -z), P_(0, -z + b), P_(0, z * .30), P_(b * .55, z * .36), P_(b * .55, z * .50), P_(0, z * .56), P_(0, z - b, .94), P_(b, z, .88)], [shade(k, .9), k, shade(k, .7), shade(k, .62), shade(k, .7), k, shade(k, 1.16)], tex="rock")
    def creeper(m, pts, seed, w=.016):
        q = bend(pts, 4); r = random.Random(seed); rod(m, q, [w * (1 - .6 * k / len(q)) for k in range(len(q))], "#5a4a32", 5, "bark")
        for k, p in enumerate(q[1:]):
            for s in (-1, 1): a = r.uniform(0, 360); l = r.uniform(.05, .085); u = Vector((cos(a) * .7, sin(a) * .7, r.uniform(-.4, .5))).normalized(); v = u.cross(Vector((0, 0, 1))).normalized(); o = Vector(p); m._add([o, o + u * l * .6 + v * l * .45, o + u * l * 1.3, o + u * l * .6 - v * l * .45], [(0, 1, 2, 3), (3, 2, 1, 0)], shade(VINE, r.uniform(.85, 1.3)), tex="flat")
    @add
    def ruin_low(m):
        """It was a wall. Now it's a place to have lunch."""
        m.ao = .52
        for k, (x, z, w) in enumerate(((-.75, .19, .48), (-.25, .19, .49), (.25, .19, .48), (.75, .19, .47), (-.66, .57, .46), (.36, .57, .50))): cut(m, (x, 0, z), (w, .50, .37), 10 + k)
        cut(m, (.32, -.52, .15), (.42, .40, .30), 21, 32); rock(m, (-.42, -.42, .05), .10, RUIN, 5); rock(m, (.80, -.40, .04), .075, RUIN, 6); turf(m, ((.0, .02, .385, .20, (1.3, 1, .35)), (-.70, .02, .765, .19, (1, 1.1, .36)), (.34, -.50, .31, .15, (1.1, 1, .32)), (-.98, -.10, .06, .13, (.6, 1, .8)))); creeper(m, [(.55, .10, .80), (.60, -.27, .62), (.48, -.29, .30), (.62, -.32, .02)], 4)
    def drum(m, M, r, h, k, seed):
        n = 16; q = lambda w, z: [M @ Vector((cos(360 * i / n) * r * w * (1 if i % 2 else .945), sin(360 * i / n) * r * w * (1 if i % 2 else .945), z)) for i in range(n)]; c = shade(RUIN, k); m.loft([q(.94, 0), q(1, .025), q(.985, h - .025), q(.92, h)], lambda j, i: shade(c, .9 if j == 0 else (1.16 if j == 2 else (1.0 if i % 2 else .92))), tex="rock")
    @add
    def ruin_stump(m):
        """The rest of the column is over there. And over there."""
        m.ao = .52; cut(m, (0, 0, .15), (.96, .96, .30), 3); drum(m, m.xf((0, 0, .30)), .37, .10, 1.05, 1); drum(m, m.xf((0, 0, .40)), .335, .46, .98, 1); drum(m, m.xf((.05, 0, .84), (13, 8, 0)), .325, .40, .92, 2); drum(m, m.xf((.62, -.24, .30), (90, 0, 35)), .31, .72, .90, 3)
        turf(m, ((.10, -.06, 1.245, .24, (1.1, 1, .34)), (-.34, -.30, .31, .17, (1.2, 1, .32)), (.98, -.55, .575, .20, (1.2, .9, .34)), (-.46, .20, .08, .16, (.7, 1.1, .9)))); creeper(m, [(-.20, .20, 1.16), (-.34, -.10, .85), (-.18, -.36, .55), (-.42, -.46, .26)], 7); rock(m, (.34, -.62, .05), .095, RUIN, 8); rock(m, (-.62, -.40, .04), .070, RUIN, 9)
    @add
    def ruin_lantern(m):
        """It has been lit since before anybody can remember, and nobody has ever seen who by."""
        m.ao = .44; [drum(m, m.xf((0, 0, z)), q, h, k, 1) for z, q, h, k in ((0, .23, .12, .92), (.12, .165, .88, 1.0), (1.0, .20, .075, 1.08))]; n = 8; B = lambda q, z: [Vector((cos(360 * i / n + 22) * q, sin(360 * i / n + 22) * q, z)) for i in range(n)]
        m.loft([B(.16, 1.07), B(.30, 1.20), B(.315, 1.265), B(.265, 1.270), B(.19, 1.19)], [shade(RUIN, .9), shade(RUIN, 1.06), shade(RUIN, 1.16), shade(RUIN, .6)], tex="rock"); m.ball((0, 0, 1.20), .20, "#4a6a34", (1, 1, .35), 1, .1, tex="grass")
        for h, q, c, x, y in ((.42, .150, "#7fd048", 0, 0), (.30, .105, "#b8f07a", .02, -.03), (.19, .062, "#f0ffd0", .02, -.05)): m.lathe([(q * .55, 0), (q, h * .22), (q * .82, h * .45), (q * .40, h * .76), (.004, h)], c, 9, (x, y, 1.21), mat="fire")
        creeper(m, [(.14, .10, 1.02), (.20, -.10, .74), (.06, -.22, .42), (-.18, -.22, .10)], 5); turf(m, ((-.18, .12, .06, .13, (1, 1, .8)), (.22, .06, .03, .11, (1, 1, .6))))
    @add
    def hang_lamp(m):
        """Fireflies, mostly. They come and go."""
        m.ao = .36; rod(m, bend([(0, 0, 0), (.02, .01, .70), (-.02, 0, 1.45), (.06, 0, 1.92), (.24, 0, 2.02), (.42, 0, 1.94)], 3), [.050 - .0022 * k for k in range(16)], "#7a5c3a", 8, "bark"); rod(m, bend([(-.01, 0, 1.52), (.10, .01, 1.70), (.20, 0, 1.98)], 3), .015, "#6a4e30", 6, "bark"); [m.ring((.002, 0, z), .052, .009, "#c8b07a", 10, 4, tex="cloth") for z in (1.40, 1.425, .30, .325)]
        rod(m, [(.42, 0, 1.94), (.42, 0, 1.735)], .008, "#c8b07a", 5, "cloth"); m.lathe([(.012, 1.745), (.060, 1.725), (.120, 1.680), (.165, 1.625), (.150, 1.622)], dye("#9a7a48", "straw"), 14, (.42, 0, 0), tex="straw"); m.lathe([(.055, 1.385), (.118, 1.430), (.138, 1.510), (.118, 1.595), (.075, 1.640)], "#ffd070", 14, (.42, 0, 0), mat="glow"); m.lathe([(.004, 1.355), (.060, 1.365), (.075, 1.392), (.050, 1.402)], "#7a5c3a", 12, (.42, 0, 0))
        for k in range(6): a = 60 * k; rod(m, [(.42 + .070 * cos(a), .070 * sin(a), 1.39), (.42 + .146 * cos(a), .146 * sin(a), 1.51), (.42 + .100 * cos(a), .100 * sin(a), 1.635)], .0075, "#5a4228", 4, "bark")
        for x, y, z in ((.24, -.10, 1.62), (.60, .06, 1.42), (.52, -.16, 1.80)): m.ball((x, y, z), .013, "#fff0a0", mat="glow")
        rock(m, (.05, -.05, .04), .10, STONE, 5); rock(m, (-.08, .04, .03), .085, STONE, 7)

    # ------------------------------------------------ the snibs' market
    @add
    def goblin_stall(m):
        """Everything must go. Some of it has already been, and come back."""
        m.ao = .38; r = random.Random(7); B = "#7d6248"
        for x, y, h in ((-.92, -.36, 1.92), (-.88, .42, 2.02), (.90, -.34, 1.98), (.93, .40, 2.12)): rod(m, [(x, y, 0), (x + r.uniform(-.03, .03), y, h * .5), (x * .98, y, h)], [.058, .050, .044], dye(B, "bark"), 8, "bark")
        for k in range(4): slab(m, (.0, -.38 + .19 * k, .720 + .006 * (k % 2)), (1.90 - .05 * (k % 2), .180, .042), shade(WOOD, (1, .88, 1.08, .94)[k]), .006, (0, 1.5, r.uniform(-1, 1)))
        X = [-.90 + .15 * i for i in range(13)]; sheet(m, [[(x, -.485 + .022 * math.sin(i * 1.6) * (1.2 - z), z if z > .3 else z + .035 * (i % 2)) for i, x in enumerate(X)] for z in (.13, .35, .55, .715)], None, lambda k, i: dye(("#c9a878", "#b8925c", "#d8bc8c")[(i // 2) % 3], "cloth"))
        for i in range(8):      # an awning made of whatever there was
            c = ("#c8483c", "#ecdfc0", "#5a8a8a", "#ecdfc0", "#d8a43c", "#ecdfc0", "#8a5a7a", "#ecdfc0")[i]; x0 = -1.04 + .26 * i; q = lambda y, z, i=i, x0=x0: [(x0 + .26 * t, y, z + .010 * (i + t) - .022 * math.sin(math.pi * ((i + t) % 2) / 2)) for t in (0, .5, 1)]
            sheet(m, [q(-.60, 1.74 + .03 * (i % 2)), q(-.585, 1.90), q(0, 2.02), q(.56, 2.06)], dye(c, "cloth")); m.ball((x0 + .13, -.605, 1.735 + .03 * (i % 2)), .020, "#d8b45a", sub=1, tex="flat")
        for x, y, q, c, s in ((-.70, -.18, .105, "#7a9a3c", (1, 1, .92)), (-.52, -.26, .088, "#c8a83c", (1, 1, 1.1)), (-.56, -.04, .092, "#a8602c", (1.1, 1, .85))): m.ball((x, y, .745 + q * .8), q, c, s, 2, .05, tex="flat"); rod(m, [(x, y, .745 + q * 1.65), (x + .02, y, .745 + q * 2.0)], .010, "#5a4a2a", 5, "flat")
        slab(m, (-.18, -.12, .815), (.30, .22, .13), "#93693c", .006, (0, 0, 11)); slab(m, (-.18, -.12, .885), (.32, .24, .020), shade("#93693c", .8), .004, (0, 0, 11)); m.lathe([(.075, 0), (.110, .035), (.115, .11), (.080, .17), (.088, .19), (.070, .19)], "#8d5a34", 14, (.16, -.16, .745), tex="flat"); J.book(m, .40, -.12, .745, .045, .21, .15, "#5a3a7a", 12, True); J.book(m, .39, -.12, .790, .035, .19, .14, "#a83a34", -8, True)
        m.loft([[Vector((.70 + p.x, -.16 + p.y, z)) for p in oval((0, 0, 0), a, a * .62, 12)] for a, z in ((.070, .745), (.085, .76), (.080, .83), (.060, .90))], "#4a3a30", tex="cloth"); m.loft([[Vector((.70 + x_, -.16 + p.x, .775 + p.y)) for p in oval((0, 0, 0), .045, .032, 8)] for x_ in (.04, .13, .155)], "#4a3a30", tex="cloth")      # one boot
        written(m, m.xf((-.12, -.525, .50), (4, -4, 0)), .52, .22, 3); rod(m, [(-.94, -.42, 1.70), (-.94, -.52, 1.50)], .006, "#c8b07a", 4, "cloth"); m.lathe([(.045, 0), (.052, .01), (.040, .06), (.020, .085)], BRASS, 10, (-.94, -.52, 1.415))
        for x in (.32, .46, .60): rod(m, [(x, -.55, 1.80), (x + .01, -.56, 1.62)], .005, "#c8b07a", 4, "cloth"); m.loft(tube([(x + .01, -.56, 1.625), (x + .012, -.565, 1.55), (x - .01, -.565, 1.48)], [.018, .028, .014], 7), ("#b8502c", "#e8d8b0", "#7a9a3c")[int(x * 10) % 3], tex="flat")

    # ------------------------------------------------ the desert
    TEAL, CRIM, CREAM, SAND = "#2f7f86", "#9a3038", "#f0e2c0", "#c9a878"
    @add
    def sands_brazier(m):
        """It's never cold here. It's just nice to have something to stand round."""
        m.ao = .42
        for a in (90, 210, 330): rod(m, bend([(cos(a) * .11, sin(a) * .11, .62), (cos(a) * .19, sin(a) * .19, .40), (cos(a) * .15, sin(a) * .15, .18), (cos(a) * .32, sin(a) * .32, .02)], 3), [.020, .020, .020, .019, .018, .018, .019, .020, .022, .026], BRASS, 7, "metal"); m.ball((cos(a) * .33, sin(a) * .33, .022), .036, BRASS, sub=1)
        m.ring((0, 0, .235), .150, .012, BRASS, 18, 5, tex="metal"); m.lathe([(.040, .55), (.125, .585), (.250, .655), (.335, .745), (.362, .790), (.372, .815), (.350, .822), (.315, .770), (.20, .715)], [shade(BRASS, .8), BRASS, BRASS, BRASS, shade(BRASS, 1.2), shade(BRASS, 1.2), shade(BRASS, .6), shade(BRASS, .5)], 22, tex="metal"); m.lathe([(.296, .690), (.310, .700), (.322, .720)], TEAL, 22, tex="flat")
        r = random.Random(3); [ores.stone(m, (cos(2.4 * k * 57.3) * .070 * math.sqrt(k), sin(2.4 * k * 57.3) * .070 * math.sqrt(k), .805 + .02 * (k < 4)), r.uniform(.050, .072), ("#2e2623", "#d8581c", "#3a2e28", "#ff8a2a")[k % 4], r, 7, (1, 1, .8), -.03, .07) for k in range(11)]; m.flame((0, 0, .80), .155, .50); m.flame((.10, -.06, .79), .075, .28, 2); m.flame((-.09, .06, .79), .075, .32, 4)
    @add
    def sands_packs(m):
        """Everything that a camel carries, and nothing that it chose."""
        m.ao = .42; C = dye("#a87a4a", "cloth")
        for x, y, w, h, c, a in ((-.17, .04, .50, .50, C, 4), (.26, -.02, .40, .42, shade(C, .86), -9)):
            M = m.xf((x, y, 0), (0, 0, a)); m.loft([[M @ Vector((p.x, p.y, z * h)) for p in oval((0, 0, 0), q * w / 2, q * .24, 16, 3.4)] for q, z in ((.82, 0), (1.0, .10), (1.04, .45), (.97, .80), (.80, .96), (.55, 1.0))], c, tex="cloth"); [m.loft([[M @ Vector((q_ * w * .27 + e, p.x, z)) for p, z in ((Vector((-.262, 0, 0)), .06 * h), (Vector((-.262, 0, 0)), .80 * h), (Vector((-.16, 0, 0)), 1.03 * h), (Vector((.16, 0, 0)), 1.03 * h), (Vector((.262, 0, 0)), .80 * h), (Vector((.262, 0, 0)), .06 * h))] for e in (-.022, .022)], "#5a3a24", tex="cloth", closed=False) for q_ in (-1, 1)]; [m.box(tuple(M @ Vector((q_ * w * .27, -.268, h * .52))), (.060, .014, .055), BRASS, (0, 0, a)) for q_ in (-1, 1)]
        R_ = [(.130, "#9a3038"), (.098, "#ecdfc0"), (.066, "#9a3038"), (.034, "#ecdfc0")]; m.cyl((-.02, .02, .640), .135, .135, .84, dye(CRIM, "cloth"), 14, (0, 90, 3), tex="cloth"); [m.cyl((-.02 + s * .30, .02 + s * .016, .640), .139, .139, .05, dye(CREAM, "cloth"), 14, (0, 90, 3), tex="cloth") for s in (-1, -.33, .33, 1)]
        for s in (-1, 1): [m.cyl((-.02 + s * (.422 + .002 * k), .02 + s * .022, .640), q, q, .004, c, 14, (0, 90, 3), tex="cloth") for k, (q, c) in enumerate(R_)]
        m.lathe([(.060, 0), (.145, .04), (.175, .14), (.150, .24), (.070, .30), (.040, .33), (.052, .37), (.036, .37)], dye("#8a5a34", "cloth"), 14, (.60, .20, 0), tex="cloth"); rod(m, bend([(.56, .20, .34), (.42, .14, .50), (.30, .05, .52)], 3), .010, "#5a3a24", 5, "cloth"); m.cyl((.60, .20, .385), .022, .018, .05, "#c9a46a", 8)
        m.lathe([(.075, 0), (.110, .03), (.118, .16), (.070, .26), (.055, .30), (.070, .33), (.050, .33)], "#c06a3e", 16, (-.60, .12, 0), tex="flat"); m.lathe([(.1185, .13), (.1200, .15), (.1165, .17)], TEAL, 16, (-.60, .12, 0), tex="flat"); m.ball((.44, -.27, .055), .070, "#d88a34", (1, 1, .9), 2, tex="flat"); m.ball((.55, -.22, .050), .060, "#c8702c", (1, 1, .9), 2, tex="flat")
    @add
    def sands_screen(m):
        """For changing behind, and for listening from."""
        m.ao = .36
        for i in range(3):
            a = 20 if i % 2 else -20; M = m.xf((-.55 + .55 * i, .10 if i % 2 else -.02, 0), (0, 0, a)); L = lambda x, y, z: M @ Vector((x, y, z)); D = "#5a3826"; c = (TEAL, CREAM, CRIM)[i]; k2 = (CREAM, CRIM, "#e8c060")[i]
            for s in (-1, 1): m.loft([[L(s * .262 + x, y, z) for x, y in ((-.024, -.024), (.024, -.024), (.024, .024), (-.024, .024))] for z in (0, 1.66)], D, tex="grain"); m.ball(tuple(L(s * .262, 0, 1.685)), .030, BRASS, sub=1)
            for z, h in ((.14, .040), (.42, .030), (1.36, .030), (1.62, .050)): m.loft([[L(x, y, z + q) for y, q in ((-.018, -h / 2), (.018, -h / 2), (.018, h / 2), (-.018, h / 2))] for x in (-.245, .245)], D, tex="grain")
            m.loft([[L(x, y, z) for x, z in ((-.240, .435), (.240, .435), (.240, 1.345), (-.240, 1.345))] for y in (-.010, .010)], dye(c, "cloth"), tex="cloth")
            for f in (-1, 1):
                for z, q in ((.89, .17), (.58, .060), (1.20, .060)): p = [L(q * (1 if t % 2 == 0 else .50) * sin(45 * t / 1), f * .0125, z + q * (1 if t % 2 == 0 else .50) * cos(45 * t)) for t in range(8)]; m._add(p, [tuple(range(8))[::f]], dye(k2, "cloth"), tex="cloth")
                p = [L(.075 * sin(45 * t), f * .0145, .89 + .075 * cos(45 * t)) for t in range(8)]; m._add(p, [tuple(range(8))[::f]], dye(c, "cloth"), tex="cloth")
            for z0, z1 in ((.16, .405), (1.375, 1.595)): [m.loft([[L(x + e * .010, y, z) for e, y in ((-1, -.008), (1, -.008), (1, .008), (-1, .008))] for x, z in ((x0, z0), (x0 + dx, z1))], D, tex="grain") for x0, dx in ((-.19, .10), (-.09, -.10), (-.04, .08), (.04, -.08), (.09, .10), (.19, -.10))]
    @add
    def sands_sarcophagus(m):
        """He asked not to be disturbed. He was quite specific, and it goes on for four panels."""
        m.ao = .46; S1 = "#c2a070"; S2 = "#dcc294"; q = lambda x, y, z: [Vector((sx * x, sy * y, z)) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        m.loft([q(.54, 1.09, 0), q(.54, 1.09, .09), q(.49, 1.04, .12), q(.49, 1.04, .58), q(.53, 1.08, .62), q(.55, 1.10, .64), q(.55, 1.10, .735), q(.51, 1.06, .765)], [shade(S1, .9), S1, S1, S2, S1, S2, S2], tex="rock")
        for a, n, w, off in ((0, 2, .40, 1.043), (180, 2, .40, 1.043), (90, 4, .43, .493), (270, 4, .43, .493)):
            for k in range(n):
                M = m.xf((0, 0, 0), (0, 0, a)) @ m.xf((-w * (n - 1) * .55 + w * 1.1 * k, -off, .35)); m._add([M @ Vector((x * w * .46, 0, z * .185)) for x, z in ((-1, -1), (1, -1), (1, 1), (-1, 1))], [(0, 1, 2, 3)], (TEAL, "#33427a", CRIM, TEAL)[k % 4], tex="flat"); m._add([M @ Vector((x * w * .38, -.003, z * .140)) for x, z in ((-1, -1), (1, -1), (1, 1), (-1, 1))], [(0, 1, 2, 3)], S2, tex="flat")
                for t in range(3): m._add([M @ Vector(((t - 1) * .105 + x, -.006, z)) for x, z in (((-.030, -.08), (.030, -.08), (.030, .02), (0, .09), (-.030, .02)), ((-.034, -.02), (0, -.08), (.034, -.02), (.034, .06), (-.034, .06)), ((-.012, -.09), (.012, -.09), (.034, .05), (0, .085), (-.034, .05)))[(t + k) % 3]], [(0, 1, 2, 3, 4)], ("#33427a", CRIM, "#6a4a2a")[(t + k) % 3], tex="flat", ghost=True)
        B = lambda y, x, z, f=2.2: [Vector((p.x, y, .745 + max(-.02, p.y))) for p in oval((0, 0, 0), x, z, 16, f)]; m.loft([B(-1.0, .20, .13), B(-.97, .25, .20), B(-.80, .235, .145), B(-.30, .29, .185), (B(.25, .37, .235)), B(.42, .39, .225), B(.52, .20, .19)], lambda k, i: GOLD if (i // 1) % 4 else shade(GOLD, .8), tex="metal")
        for y, w, c in ((-.72, .245, TEAL), (-.52, .265, "#33427a"), (-.32, .292, CRIM), (-.12, .318, TEAL)): m.loft([[v + Vector((0, 0, .004)) for v in B(y + e, w * .985 + .006, (.150 + (y + .72) * .085) + .004)] for e in (-.030, .030)], c, tex="flat", caps=(False, False))
        m.ball((0, .70, .860), .185, "#e8c07a", (.88, 1.05, .80), 2, tex="flat"); m.loft([[Vector((p.x, y, .800 + p.y)) for p in oval((0, 0, 0), a, b, 16)] for y, a, b in ((.50, .27, .120), (.62, .290, .170), (.80, .275, .200), (.92, .200, .150), (.97, .08, .06))], lambda k, i: (GOLD, "#33427a")[i % 2], tex="flat"); m.ball((0, .690, .905), .150, "#e8c07a", (.90, 1.10, .78), 2, tex="flat")
        for s in (-1, 1): m.ball((s * .052, .720, 1.012), .024, "#f6f0dc", (1.3, .8, .5), 1, tex="flat"); m.ball((s * .052, .718, 1.020), .012, "#1a1410", (1, 1, .6), 1, tex="flat"); rod(m, [(s * .024, .765, 1.012), (s * .090, .755, .998)], .006, "#1a1410", 4, "flat"); rod(m, bend([(s * .34, .32, .86), (s * .22, .16, .985), (s * -.06, .22, 1.005)], 3), .040, "#e8c07a", 8, "flat")
        rod(m, [(0, .690, 1.028), (0, .650, 1.028)], [.010, .016], "#d8a860", 6, "flat"); rod(m, [(-.035, .610, .998), (.035, .610, .998)], .008, "#a8503c", 5, "flat"); m.loft([[Vector((x, y, 1.0 + z)) for x, z in ((-w, 0), (w, 0), (w, .05), (-w, .05))] for y, w in ((.555, .030), (.40, .020))], "#33427a", tex="flat"); rod(m, [(-.02, .20, 1.03), (.20, -.10, 1.02)], .014, GOLD, 6, "metal"); m.ring((.0, .23, 1.03), .040, .010, GOLD, 12, 5, tex="metal")

    # ------------------------------------------------ ogres, and where they eat
    def table(m, laid):
        """Grumbold's. He built it round himself."""
        m.ao = .50; r = random.Random(11)
        for x in (-.92, .92): ores.stone(m, (x, 0, .30), .44, shade(DSTONE, 1.05), r, 10, (.82, 1.05, .92), -.32, .05); ores.stone(m, (x * 1.0, .02, .64), .33, DSTONE, r, 8, (.95, 1.1, .52), -.16, .06)
        n = 18; edge = [1 + .035 * math.sin(i * 2.1) + r.uniform(-.025, .025) for i in range(n)]; q = lambda k, z: [Vector((1.30 * k * edge[i] * math.copysign(abs(cos(20 * i)) ** .8, cos(20 * i)), .70 * k * edge[i] * math.copysign(abs(sin(20 * i)) ** .8, sin(20 * i)), z)) for i in range(n)]; m.loft([q(.90, .755), q(.985, .775), q(1.0, .835), q(.985, .895), q(.93, .920)], [shade(STONE, .78), shade(STONE, .92), STONE, shade(STONE, 1.16)], tex="rock")
        for x, y, z, r_, s in ((-1.20, -.32, .90, .12, (1.1, .9, .4)), (1.06, .40, .915, .13, (1.2, .8, .36)), (-.98, .36, .10, .15, (1, .8, .9))): m.ball((x, y, z), r_, MOSS, s, 1, .15, tex="grass")
        if not laid: m._add([(-.30, -.22, .9235), (-.10, -.30, .9235), (-.06, -.28, .9235), (-.27, -.19, .9235)], [(0, 1, 2, 3)], shade(STONE, .6), tex="flat"); m._add([(.20, .10, .9235), (.42, .20, .9235), (.41, .24, .9235), (.18, .13, .9235)], [(0, 1, 2, 3)], shade(STONE, .6), tex="flat"); return
        X = [-.80 + .16 * i for i in range(11)]; sheet(m, [[(x, y, z + (.03 * (i % 2) if z < .7 else 0)) for i, x in enumerate(X)] for y, z in ((-.735, .60), (-.730, .80), (-.715, .912), (-.68, .932), (0, .934), (.68, .932), (.715, .912), (.730, .80), (.735, .62))], None, lambda k, i: dye(CRIM if (i % 5 == 0) else "#efe6cf", "cloth"))
        m.lathe([(.090, .936), (.100, .945), (.060, .962), (.040, .985), (.060, 1.00), (.050, 1.01)], BRASS, 14, tex="metal"); m.lathe([(.046, 1.0), (.044, 1.25), (.050, 1.28), (.040, 1.36), (.006, 1.355)], "#f0e2bc", 12, tex="flat"); m.flame((0, 0, 1.365), .038, .15)
        for x, c, k in ((-.50, "#8a5a30", 0), (.50, "#c0402a", 1)): m.lathe([(.150, .936), (.270, .950), (.285, .962), (.262, .960), (.150, .946)], "#dcd8ca", 20, (x, -.10, 0), tex="flat"); m.lathe([(.275, .9615), (.283, .9635)], "#5a7aa0", 20, (x, -.10, 0), tex="flat"); m.ball((x, -.10, 1.015), .130, c, (1.2, 1, .62), 2, .06, tex="flat"); [m.ball((x + cos(a) * .17, -.10 + sin(a) * .15, .985), .034, ("#7a9a3c", "#d8b040")[(a // 60 + k) % 2], sub=1, tex="flat") for a in range(0, 360, 60)]
        m.lathe([(.120, .936), (.180, .965), (.205, 1.030), (.195, 1.030), (.10, .99)], "#f0d8a0", 18, (0, -.40, 0), tex="flat"); m.ball((0, -.40, 1.035), .150, "#e8a8b0", (1, 1, .55), 2, .05, tex="flat"); m.ball((0, -.40, 1.135), .032, "#c8303a", sub=2, tex="flat")
        for x in (-.83, .83): rod(m, [(x, -.24, .940), (x, .02, .940)], .010, STEEL, 5, "metal"); m.box((x, -.27, .940), (.045, .10, .008), STEEL)
    add(lambda m: table(m, False), "ogre_table"); add(lambda m: table(m, True), "ogre_table_laid")
    @add
    def card_table(m):
        """The hand has been going on since the strike started. Nobody will say who's winning."""
        m.ao = .42; m.lathe([(.30, 0), (.33, .02), (.33, .06), (.24, .10), (.12, .15), (.085, .28), (.110, .40), (.080, .48), (.16, .60), (.26, .625)], DWOOD, 14, tex="grain")
        for k in range(6): x = -.625 + .25 * k; w = math.sqrt(max(.02, .74 ** 2 - max(0, abs(x) - .12) ** 2)); w2 = math.sqrt(max(.02, .74 ** 2 - (abs(x) + .12) ** 2)) if abs(x) + .12 < .74 else .12; s = 1 if x > 0 else -1; m.loft([[Vector(p + (z,)) for p in ((x - s * .122, -w), (x + s * .122, -w2), (x + s * .122, w2), (x - s * .122, w))[::s]] for z in (.625, .685)], shade(WOOD, (.94, 1.06, 1.0, 1.10, .92, 1.03)[k]), tex="grain")
        m.ring((0, 0, .655), .745, .026, DWOOD, 26, 6, scale=(1, 1, 1.3))
        for i, (x, y, a, up) in enumerate(((-.36, -.20, 20, 1), (-.30, -.17, 40, 0), (-.20, .30, -30, 0), (.34, .26, 60, 1), (.30, -.32, 10, 0), (.35, -.29, 26, 0), (.03, 0, -15, 1), (.0, .05, 40, 1))):
            M = m.xf((x, y, .6885 + .0022 * i), (0, 0, a)); q = lambda w, h, z, c: m._add([M @ Vector((u * w, v * h, z)) for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1))], [(0, 1, 2, 3)], c, tex="flat"); q(.062, .092, 0, "#f6efdc"); q(.048, .076, .0007, "#a83a3a" if not up else "#f6efdc"); up and m._add([M @ Vector(p) for p in ((0, -.040, .0010), (.026, 0, .0010), (0, .040, .0010), (-.026, 0, .0010))], [(0, 1, 2, 3)], ("#b8302c", "#22201e")[i % 2], tex="flat")
        for x, y, n in ((-.10, -.18, 5), (.02, -.20, 3), (.16, .02, 4)): [m.cyl((x + .004 * (-1) ** k, y, .692 + .013 * k), .034, .034, .011, (BRASS, "#c8783a")[k % 2], 12) for k in range(n)]
        m.lathe([(.070, .688), (.080, .695), (.080, .704), (.050, .708)], FE, 14, (.52, .04, 0)); m.lathe([(.040, .704), (.038, .80), (.044, .82), (.032, .855), (.004, .850)], "#f0e2bc", 10, (.52, .04, 0), tex="flat"); m.ball((.52, .04, .885), .024, "#ffc040", (1, 1, 1.9), mat="glow")
        for x, y, a in ((-.55, .12, 30), (.10, .56, 200), (.08, -.58, 100)): m.lathe([(.050, .688), (.054, .695), (.058, .790), (.052, .790), (.046, .705)], "#c8c4b8", 12, (x, y, 0), tex="flat"); m.cyl((x, y, .772), .049, .049, .004, "#5a3418", 12, tex="flat"); m.ring((x + .066 * cos(a), y + .066 * sin(a), .742), .026, .007, "#c8c4b8", 10, 5, (90, 0, a), tex="flat")
