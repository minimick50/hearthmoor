"""The Glassmoor's own things: crystal, awnings, tents, the kiln, what's for sale, what's been dug up, tea. Everything faces -y."""

def props(P, g):
    import math, random, ores
    from types import SimpleNamespace
    from mathutils import Vector
    from blender_lib import dye, oval, tube, bend, mix
    WOOD, DWOOD, STONE, DSTONE, IRON, shade = g["WOOD"], g["DWOOD"], g["STONE"], g["DSTONE"], g["IRON"], g["shade"]
    J = SimpleNamespace(**g["JOINERY"]); add, slab, sheet, knob, sin, cos = J.add, J.slab, J.sheet, J.knob, J.sin, J.cos
    BRASS, GOLD, STEEL, FE, FEL = J.BRASS, J.GOLD, J.STEEL, J.FE, J.FEL; PAPER = "#f2ead6"; INK = "#1d2238"; ICE = "#8fc4d4"; PALE = "#ecfdff"; CREAM = "#eadfc4"; MAS = "#8d95a3"; SAND = "#d8c08a"; LIT = "#ffd27a"
    SQ = ((-1, -1), (1, -1), (1, 1), (-1, 1))
    def rod(m, pts, r, col, n=7, tex="grain"): m.loft(tube(pts, r if isinstance(r, list) else [r] * len(pts), n), col, tex=tex)
    def beam(m, a, b, w, d, col, tex="grain", up=Vector((0, 1, 0)), end=1.0):
        a, b = Vector(a), Vector(b); n = (b - a).normalized(); s = n.cross(up).normalized(); u = s.cross(n); m.loft([[p + s * w * q * i + u * d * q * j for i, j in SQ] for p, q in ((a, 1.0), (b, end))], col, tex=tex)
    def plate(m, M, pts, d0, d1, col, tex="rock"): m.loft([[M @ Vector((x, -d, z)) for x, z in pts] for d in (d0, d1)], col, tex=tex)
    def flat(m, M, pts, col, tex="flat", lit=False): m._add([M @ Vector((x, 0, z)) for x, z in pts], [tuple(range(len(pts)))], col, tex=tex, lit=lit)
    def writing(m, M, w, rows, col=INK, gap=.075, h=.016):
        for k, q in enumerate(rows): z = gap * ((len(rows) - 1) / 2 - k); flat(m, M, [(-w / 2, z - h), (-w / 2 + w * q, z - h), (-w / 2 + w * q, z + h), (-w / 2, z + h)], col)
    def rock(m, at, r, col, seed, s=(1, 1, .8), n=8, worn=.05): return ores.stone(m, at, r, col, random.Random(seed), n, s, -at[2] - .02, worn)
    def cry(m, p, d, h, r, col=ICE, n=6, tip=PALE): ores.crystal(m, Vector(p), Vector(d).normalized(), h, r, col, n, tip)
    def dune(m, x, y, r, s=(1.4, 1, .26)): m.ball((x, y, .01), r, dye(SAND, "dirt"), s, 2, .08, tex="dirt")
    def cube(m, M, a, b, col, tex="grain"): m.loft([[M @ Vector((x, y, z)) for x, y in ((a[0], a[1]), (b[0], a[1]), (b[0], b[1]), (a[0], b[1]))] for z in (a[2], b[2])], col, tex=tex)

    # ------------------------------------------------ it was all sand once
    @add
    def glass_spire(m):
        """This is where it came down first, and went up again."""
        m.ao = .30; r = random.Random(12)
        for x, y, d, h, w, k in ((0, .1, (.02, .02, 1), 8.6, .74, 0), (-.72, .15, (-.20, .04, 1), 5.0, .50, .1), (.80, .0, (.24, -.05, 1), 5.6, .54, .2), (.15, -.72, (.05, -.24, 1), 3.4, .42, 0), (-.50, -.66, (-.26, -.30, 1), 2.4, .32, .3), (.88, -.62, (.44, -.34, 1), 2.1, .28, .1), (-1.25, -.12, (-.60, -.08, 1), 2.3, .30, .2), (1.38, .25, (.66, .12, 1), 2.6, .32, 0), (.40, .88, (.14, .32, 1), 3.6, .42, .2), (-.65, .92, (-.28, .34, 1), 2.7, .34, .1)): cry(m, (x, y, -.1), d, h, w, mix(ICE, "#b0a4e4", k))
        for k in range(15): a = r.uniform(0, 360); q = r.uniform(1.25, 1.85); cry(m, (cos(a) * q, sin(a) * q * .92, .0), (cos(a) * r.uniform(.2, 1.1), sin(a) * r.uniform(.2, 1.1), 1), r.uniform(.25, .85), r.uniform(.06, .13), mix(ICE, "#b0a4e4", r.uniform(0, .4)))
        [rock(m, (x, y, .05), q, "#8fa6ae", k) for k, (x, y, q) in enumerate(((-1.5, -.8, .34), (1.4, -.95, .30), (1.6, .9, .36), (-1.4, 1.0, .32), (.1, -1.45, .26)))]
    @add
    def glass_tuft(m):
        """Grass, once. It still bends, very slightly, and rings."""
        r = random.Random(3); m.ao = .20
        for k in range(15):
            a = 360 * k / 15 + r.uniform(-10, 10); q = r.uniform(.02, .10); h = r.uniform(.24, .50); o = r.uniform(.08, .30); w = r.uniform(.016, .026); p = Vector((cos(a) * q, sin(a) * q, -.01)); d = Vector((cos(a), sin(a), 0)); s = Vector((-sin(a), cos(a), 0)); pts = [p, p + d * o * .25 + Vector((0, 0, h * .50)), p + d * o * .62 + Vector((0, 0, h * .84)), p + d * o + Vector((0, 0, h))]
            m.loft([[c + s * w * u, c + d * w * u * .45, c - s * w * u, c - d * w * u * .45] for c, u in zip(pts, (.9, 1.0, .66, .06))], [mix("#6fa8b8", ICE, r.random()), ICE, PALE], tex="flat")
        cry(m, (.05, -.04, 0), (.2, -.3, 1), .13, .030); cry(m, (-.07, .03, 0), (-.5, .2, 1), .10, .024)
    @add
    def glass_ripple(m):
        """A puddle of what the sand turned into. It set with a ripple in it."""
        n = 30; W = lambda i, q: 1 + .10 * math.sin(i * .84 + 1) + .06 * math.sin(i * 1.9 + q * 2); rows = []
        for q, z in ((1.0, -.05), (.985, .035), (.93, .060), (.84, .034), (.74, .062), (.62, .040), (.50, .070), (.36, .046), (.22, .078), (.08, .062), (.01, .066)): rows.append([Vector((cos(360 * i / n) * .96 * q * W(i, q) + .05 * (1 - q), sin(360 * i / n) * .60 * q * W(i, q) - .04 * (1 - q), z)) for i in range(n)])
        m.loft(rows, lambda k, i: ("#5f9fb0", "#6fb0c0", "#a8dce6", "#7cbccb", "#a8dce6", "#7cbccb", "#b4e4ec", "#86c6d4", "#c4eef4", "#90d0dc")[min(k, 9)], tex="flat"); [m.ball((x, y, .02), q, "#7cbccb", (1.3, 1, .4), 2, tex="flat") for x, y, q in ((.84, .46, .13), (-.80, -.44, .10), (.62, -.54, .07))]
    @add
    def glass_meteor(m):
        """A bit of the sky. It's still cross."""
        m.ao = .46; r = random.Random(7); a = ores.stone(m, (0, 0, .92), 1.52, "#37324c", r, 17, (1.12, 1, .98), -1.2, .040); [ores.stone(m, c, q, "#2f2b42", r, 10, (1, 1, .8), -c[2] - .3, .05) for c, q in (((1.42, .70, .26), .62), ((-1.36, -.82, .20), .52), ((-1.20, 1.02, .16), .44), ((.92, -1.28, .12), .36))]
        for no, d, w in (((.5, .3, 1), .28, .075), ((-.8, .2, .6), -.16, .060), ((.2, -.9, .5), .22, .055)): ores.seam(m, a, (0, 0, .92), no, d, w, "#a89cf0", r, .020, "flat", True)
        for k in range(16): t = r.uniform(0, 360); e = r.uniform(-8, 62); d = Vector((cos(t) * cos(e), sin(t) * cos(e), sin(e))); p = Vector((0, 0, .92)) + Vector((d.x * 1.44, d.y * 1.30, d.z * 1.28)); cry(m, p, d + Vector((0, 0, .3)), r.uniform(.22, .46), r.uniform(.05, .09), "#8f84e0", 6, "#eae4ff")
        for t in range(0, 360, 40): q = 1.62 + .22 * math.sin(t); m.ball((q * 1.08 * cos(t), q * .98 * sin(t), -.02), .30, dye("#a08a60", "dirt"), (1.2, 1.1, .5), 1, .14, tex="dirt")
        m.ball((.10, -1.34, .86), .10, "#d8d0ff", (1, .5, 1), 2, mat="flame")
    @add
    def glass_nest(m):
        """Something big sits on this, and is proud of it."""
        m.ao = .44; r = random.Random(5)
        for k in range(46): a = 360 * k / 46 + r.uniform(-5, 5); lay = k % 3; q = (1.02, .92, 1.08)[lay]; z = (.12, .34, .22)[lay]; p = Vector((cos(a) * q, sin(a) * q, z + r.uniform(-.04, .05))); t = Vector((-sin(a) + r.uniform(-.25, .25), cos(a) + r.uniform(-.25, .25), r.uniform(-.20, .30))).normalized(); l = r.uniform(.30, .52); rod(m, [p - t * l, p + Vector((cos(a), sin(a), 0)) * .05, p + t * l], [.028, .040, .012], (DWOOD, "#6a5a48", "#5f9fb0", "#7d6248")[k % 4], 6, "bark" if k % 4 != 2 else "flat")
        m.loft([oval((0, 0, z), a, a * .96, 26) for a, z in ((1.02, -.02), (1.05, .20), (.86, .42), (.60, .22), (.10, .14))], dye("#8f7f58", "straw"), tex="straw")
        for x, y, q, c, t in ((-.24, .06, .31, "#7cc4b4", (8, 14)), (.28, .14, .29, "#8fd0c0", (-10, 6)), (.04, -.28, .30, "#6fb8a8", (16, -8))): m.lathe([(.004, -.46), (.34, -.40), (.62, -.24), (.78, 0), (.74, .30), (.54, .66), (.28, .92), (.004, 1.04)], c, 18, (x, y, .48), (t[0], t[1], 0), (q * 1.2, q * 1.2, q * 1.2), tex="flat"); [m.ball((x + q * .85 * cos(a) * sin(b), y + q * .85 * sin(a) * sin(b), .56 + q * .85 * cos(b)), .020, "#3f7a70", (1, 1, .5), 1, tex="flat") for a, b in [(r.uniform(180, 360), r.uniform(20, 80)) for _ in range(7)]]
        [cry(m, (cos(a) * 1.05, sin(a) * 1.05, .1), (cos(a), sin(a), 1.2), h, .055) for a, h in ((210, .55), (335, .46), (80, .50), (140, .38), (275, .34))]

    # ------------------------------------------------ to sit under
    def poles(m, w, d, h, torn=False):
        for x in (-1, 1):
            for y in (-1, 1): X, Y = x * (w / 2 - .10), y * (d / 2 - .10); q = 3 if torn and x * y > 0 else 0; rod(m, [(X, Y, 0), (X + .012 * q, Y, h * .5), (X + .03 * q, Y + .02 * q, h)], [.058, .052, .046], dye("#5f4532", "bark"), 8, "bark"); m.lathe([(.055, 0), (.062, .02), (.05, .045), (.012, .08)], BRASS, 8, (X + .03 * q, Y + .02 * q, h - .01), tex="metal"); rock(m, (X, Y, .03), .11, "#b8a27a", int(X * 10 + Y * 3) + 20)
    def canvas(m, c1, c2, gone=()):
        n = 6; w = 3.10; H = lambda v: 2.18 + .60 * (1 - abs(v)) ** .82 - .10 * math.sin(math.pi * min(1, abs(v) * 1.0)); r = random.Random(4)
        for i in range(n):
            if i in gone: continue
            x0, x1 = -w / 2 + w * i / n, -w / 2 + w * (i + 1) / n; c = dye((c1, c2)[i % 2], "cloth"); V = [-1, -.72, -.44, -.2, 0, .2, .44, .72, 1]; rows = [[(x, v * 1.55, H(v) - .045 * math.sin(math.pi * u) * (1 - abs(v) * .4)) for x, u in ((x0, 0), ((x0 + x1) / 2, 1), (x1, 0))] for v in V]; sheet(m, rows, c)
            for e in (-1, 1): z = H(1); sheet(m, [[(x0 + (x1 - x0) * u, e * (1.552 + .012 * k), z - (.0, .11, .19)[k] * (1 if k == 0 else (.55 + .45 * math.sin(math.pi * u) if k == 2 else 1))) for u in (0, .25, .5, .75, 1)] for k in range(3)][::1 if e > 0 else -1], c)
            [rod(m, [(x0 + .0, e * 1.558, H(1) - .118), (x1, e * 1.558, H(1) - .118)], .007, "#d8b050", 4, "cloth") for e in (-1, 1)]
        for v in (-1, 0, 1): rod(m, [(-1.52, v * 1.52, H(v) - (.055 if v == 0 else .03)), (1.52, v * 1.52, H(v) - (.055 if v == 0 else .03))], .026, WOOD, 7)
        for x in (-1.45, 1.45): rod(m, [(x, -1.45, 2.14), (x, 0, 2.66)], .022, WOOD, 6); rod(m, [(x, 1.45, 2.14), (x, 0, 2.66)], .022, WOOD, 6)
    @add
    def glass_awning(m): m.ao = .34; poles(m, 3.1, 3.1, 2.20); canvas(m, "#c8583a", CREAM)
    @add
    def glass_awning_torn(m):
        """It was a good awning. The wind thought so too."""
        m.ao = .34; poles(m, 3.1, 3.1, 2.20, True); canvas(m, "#a8604a", "#cabfa2", (1, 4)); c = dye("#a8604a", "cloth"); d = dye("#cabfa2", "cloth")
        sheet(m, [[(-1.03 + .50 * u + .03 * math.sin(k * 1.7), -1.50 + .10 * math.sin(k * 1.1 + u * 2) + .05 * k, 2.10 - .27 * k * (1 + .12 * u)) for u in (0, .33, .66, 1)] for k in range(6)], c)      # hanging by a corner
        n = 7; sheet(m, [[(.20 + 1.10 * i / n + .06 * math.sin(k * 2.2), .10 + .16 * k + .10 * math.sin(i * 1.1), .055 + .045 * math.sin(i * 1.5 + k * 1.3)) for i in range(n + 1)] for k in range(4)], d); dune(m, .55, .34, .30, (1.6, 1, .20))
    def canvas_(m, rows, c, back=0.0):
        """Like a sheet, but the lining is only there where somebody could see it, and far enough behind not to show through."""
        n = len(rows[0]) - 1; h = len(rows) - 1; out = lambda k, i: (rows[k][min(i + 1, n)] - rows[k][max(i - 1, 0)]).cross(rows[min(k + 1, h)][i] - rows[max(k - 1, 0)][i]).normalized() * back
        m.loft(rows, c, tex="cloth", closed=False)
        if back: m.loft([[rows[k][i] - out(k, i) for i in range(n, -1, -1)] for k in range(h + 1)], shade(c, .85), tex="cloth", closed=False, ghost=True)
    def tent(m, c1, c2, trim):
        m.ao = .14; n = 12; R = 1.36; c1, c2 = dye(c1, "cloth"), dye(c2, "cloth"); at = lambda i, q, z: Vector((cos(-90 + 360 * i / n + 15) * q, sin(-90 + 360 * i / n + 15) * q, z))
        m._add([at(i, R - .06, .02) for i in range(n)], [tuple(range(n))], dye("#7a3034", "cloth"), tex="cloth"); m._add([at(i, R - .26, .045) for i in range(n)], [tuple(range(n))], dye("#c89a4a", "cloth"), tex="cloth")
        for i in range(n):
            c = (c1, c2)[i % 2]
            if i != n - 1: canvas_(m, [[at(i + u, R + .035 * math.sin(math.pi * u) * (1 - v) + .05 * (1 - v), .0 + 1.38 * v) for u in (0, .5, 1)] for v in (0, .35, .7, 1)], c, .025)
            canvas_(m, [[at(i + u, (R + .10) * (1 - v) ** .86 + .05, 1.36 + 1.06 * (v ** 1.28) - .05 * math.sin(math.pi * u) * math.sin(math.pi * v)) for u in (0, .5, 1)] for v in (0, .25, .5, .75, 1)], (c2, c1)[i % 2]); canvas_(m, [[at(i + u, R + .165, 1.40 - q * (1 if k < 2 else .5 + .5 * math.sin(math.pi * u))) for u in (0, .25, .5, .75, 1)] for k, q in enumerate((0, .12, .23))], (c2, c1)[i % 2]); rod(m, [at(i, R + .172, 1.40), at(i + 1, R + .172, 1.40)], .015, trim, 5, "cloth")
        for s, i in ((-1, n - 1), (1, n)):     # the flaps, tied back
            p = at(i, R + .03, 0); q = [(0, 1.36, .02), (.10, .95, .05), (.05, .72, .075), (.13, .40, .06), (.15, .02, .05)]; m.loft([[p + Vector((s * (-.05 + w * cos(a)), -.05 + w * .7 * sin(a), z)) for a in range(0, 360, 60)] for dx, z, w in q], c2, tex="cloth"); m.ring(tuple(p + Vector((-s * .05, -.05, .72))), .078, .014, GOLD, 10, 5, tex="cloth")
        rod(m, [(0, 0, 0), (0, 0, 2.52)], .035, WOOD, 7); m.lathe([(.075, 2.40), (.085, 2.43), (.05, 2.47), (.035, 2.55), (.075, 2.61), (.070, 2.68), (.02, 2.73)], GOLD, 10, tex="metal")
    add(lambda m: tent(m, "#3f7a86", CREAM, GOLD), "glass_tent"); add(lambda m: tent(m, "#a8483a", CREAM, GOLD), "glass_tent_red")
    @add
    def glass_tent_raider(m):
        tent(m, "#6a4a34", "#b89868", "#3a2c22")
        for a in (20, 108, 178, 250): p = Vector((cos(a) * 1.52, sin(a) * 1.52, 0)); q = bend([p + Vector((0, 0, -.02)), p * 1.04 + Vector((0, 0, .8)), p * .92 + Vector((0, 0, 1.70))], 3); rod(m, q, [.060 * (1 - k / (len(q) - 1)) ** .7 + .004 for k in range(len(q))], "#e8dcc0", 8, "flat"); m.ring(tuple(q[2]), .058, .012, "#8a3a2a", 9, 4, tex="cloth")
        m.ball((0, -1.55, 1.52), .13, "#e8dcc0", (.9, .8, 1), 2, tex="flat"); [m.ball((s * .048, -1.640, 1.535), .032, INK, (1, .5, 1), 1, tex="flat") for s in (-1, 1)]; [rod(m, bend([(s * .10, -1.54, 1.60), (s * .30, -1.56, 1.68), (s * .38, -1.60, 1.90)], 2), .022, "#d8c8a0", 6, "flat") for s in (-1, 1)]
    @add
    def glass_string(m):
        """Lanterns, in a row. Nobody has ever seen who lights them, because nobody has ever got up."""
        m.ao = .30
        for s in (-1, 1): rod(m, bend([(s * 2.0, 0, 0), (s * 2.03, 0, 1.4), (s * 2.0, 0, 2.78)], 2), .044, dye("#5f4532", "bark"), 8, "bark"); m.ball((s * 2.0, 0, 2.82), .055, BRASS, sub=2, tex="metal"); m.ring((s * 2.0, 0, 2.68), .054, .010, "#c8b07a", 9, 4, tex="cloth"); rock(m, (s * 2.02, -.04, .03), .13, "#b8a27a", 4 + s)
        Z = lambda x: 2.68 - .52 * (1 - (x / 2.0) ** 2); rod(m, [(x, 0, Z(x)) for x in [-2 + .25 * k for k in range(17)]], .009, "#6a5040", 5, "cloth")
        for k in range(8): x = -1.72 + .4914 * k; z = Z(x); c = (LIT, "#ffa868", "#ffe6a0")[k % 3]; rod(m, [(x, 0, z), (x, 0, z - .07)], .006, "#6a5040", 4, "cloth"); m.lathe([(.022, -.06), (.040, -.075), (.022, -.085)], BRASS, 9, (x, 0, z), tex="metal"); m.lathe([(.030, -.085), (.076, -.12), (.088, -.17), (.070, -.225), (.030, -.255)], c, 10, (x, 0, z), mat="flame"); m.lathe([(.032, -.250), (.036, -.262), (.016, -.275)], BRASS, 9, (x, 0, z), tex="metal"); [m.ring((x, 0, z - h), q, .005, BRASS, 10, 4, tex="metal") for h, q in ((.14, .083), (.20, .081))]

    # ------------------------------------------------ made here
    @add
    def glass_kiln(m):
        """It eats sand, kelp and patience."""
        m.ao = .50; B = "#a8573a"; r = random.Random(5)
        for k, (z, q) in enumerate(((.12, .92), (.36, .93), (.60, .90), (.84, .83), (1.06, .72), (1.26, .56), (1.42, .40))):
            n = max(9, int(q * 17)); t = [.93, .92, .87, .78, .64, .48, .36][k]
            for i in range(n):
                a = 360 * (i + .5 * (k % 2)) / n - 90; 
                if k < 3 and abs((a + 90 + 180) % 360 - 180) < 24: continue
                M = m.xf((cos(a) * (q - .06), sin(a) * (q - .06), z), (0, 0, a)) @ m.xf((0, 0, 0), (0, -(0, 0, 10, 24, 38, 50, 56)[k], 0)); w = math.pi * (q - .06) / n * .95; m.loft([[M @ Vector((x, y * w, zz)) for y, zz in ((-1, -.112), (1, -.112), (1, .112), (-1, .112))] for x in (-.09, .075)], shade(B, r.uniform(.80, 1.16)), tex="rock")
        m.loft([oval((0, 0, z), a, a, 18) for z, a in ((0, .82), (.60, .80), (1.0, .66), (1.36, .36))], "#4a2a20", tex="rock"); m.lathe([(.30, 1.42), (.27, 1.60), (.24, 2.10), (.29, 2.14), (.29, 2.24), (.22, 2.26), (.20, 2.12)], [shade(B, .9), B, shade(B, 1.1), B, shade(B, 1.15), "#1c1412"], 14, tex="rock"); [m.ring((0, 0, z), q, .016, FE, 18, 5, tex="metal") for z, q in ((1.66, .270), (1.98, .252))]
        for s in (-1, 1): J.stone(m, (s * .34, -.88, .34), (.17, .30, .68), "#8a7a6c", 3 + s, .05)
        J.stone(m, (0, -.88, .755), (.92, .34, .17), "#988878", 9, .05); m.box((0, -.80, .36), (.52, .06, .62), "#2a120c", tex="flat"); m.ball((0, -.80, .20), .22, "#ff8a2a", (1, .5, .7), 2, mat="flame"); m.ball((.02, -.86, .16), .13, "#ffd060", (1, .5, .8), 2, mat="flame"); slab(m, (0, -1.00, .04), (.72, .24, .08), "#988878", .015, tex="rock")
        rod(m, [(-.62, -.98, .02), (-.44, -.80, 1.12)], .016, FE, 6, "metal"); m.ball((-.63, -.99, .05), .075, "#ffb060", (1, 1, 1.2), 2, mat="flame"); m.lathe([(.14, 0), (.17, .02), (.19, .30), (.20, .32), (.18, .32), (.16, .06)], "#5f6670", 13, (.68, -.88, 0), tex="metal"); [cry(m, (.68 + x, -.88 + y, .22), (x * 3, y * 3, 1), .20, .035) for x, y in ((-.06, .02), (.06, .05), (.02, -.07))]
    FL = (("#a8d8ea", .30), ("#e89ab0", .28), ("#a4d88a", .32), ("#7cc8d8", .27), ("#e0b040", .29), ("#b898e4", .31))
    def flask(m, x, y, z, h, c): m.lathe([(q * h, t * h) for q, t in ((.20, 0), (.30, .06), (.34, .24), (.28, .44), (.13, .58), (.105, .82), (.15, .88), (.14, .92))], [c, c, shade(c, 1.15), c, c, shade(c, 1.2), c], 14, (x, y, z), tex="flat"); m.lathe([(.10 * h, .90 * h), (.11 * h, 1.02 * h), (.08 * h, 1.05 * h)], "#a87f4a", 9, (x, y, z), tex="grain"); m.ball((x - .16 * h, y - .27 * h, z + .30 * h), .050 * h, "#ffffff", (.7, .5, 1.4), 1, tex="flat")
    @add
    def glass_goods(m):
        """Every one is slightly different. That's the price, she says, of them being slightly different."""
        m.ao = .44; W = dye("#6d4630", "grain"); slab(m, (0, 0, .80), (1.78, .68, .06), W, .016); slab(m, (0, 0, .30), (1.62, .56, .04), shade(W, .9), .010); [m.lathe([(.040, 0), (.046, .02), (.032, .05), (.036, .26), (.046, .30), (.034, .36), (.030, .70), (.042, .77)], W, 9, (x, y, 0), tex="grain") for x in (-.80, .80) for y in (-.26, .26)]; [slab(m, (0, y, .74), (1.60, .03, .07), shade(W, .85), .006) for y in (-.27, .27)]
        [flask(m, x, y, .83, h, c) for (c, h), (x, y) in zip(FL, ((-.66, .06), (-.40, -.12), (-.10, .08), (.14, -.13), (.44, .06), (.68, -.10)))]
        for x, c in ((-.52, "#5f9fb0"), (-.10, "#6fb0c0"), (.36, "#7cbccb")): m.lathe([(.05, 0), (.12, .02), (.145, .09), (.135, .16), (.15, .18), (.13, .18), (.11, .05)], c, 14, (x, -.04, .32), tex="flat")
        plate(m, m.xf((-.02, -.352, .795), (-8, 0, 0)), [(-.13, -.10), (.13, -.10), (.13, .02), (-.13, .02)], 0, .008, PAPER, "flat"); writing(m, m.xf((-.02, -.362, .758), (-8, 0, 0)), .18, (1, .6), INK, .040, .008)
    @add
    def glass_waterbarrel(m):
        m.ao = .46; n = 15; S = lambda q, z: [Vector((cos(360 * i / n) * q, sin(360 * i / n) * q, z)) for i in range(n)]; r = random.Random(6); K = [r.uniform(.84, 1.10) for _ in range(n)]
        m.loft([S(q, z) for q, z in ((.31, 0), (.365, .16), (.388, .36), (.375, .56), (.335, .80), (.295, .80), (.30, .69))], lambda k, i: shade(WOOD, K[i] * (1 if k < 4 else .7)), tex="grain"); [m.ring((0, 0, z), q, .016, FEL, 20, 5, scale=(1, 1, 2.0), tex="metal") for z, q in ((.11, .352), (.26, .384), (.52, .386), (.68, .364))]; m.cyl((0, 0, .70), .300, .300, .012, "#4f9ac8", 18, tex="flat"); [m.ring((.04, -.05, .708), q, .006, "#a8dcf0", 18, 4, tex="flat") for q in (.08, .16)]
        m.lathe([(.055, 0), (.068, .015), (.074, .13), (.066, .13), (.055, .03)], "#c07a48", 12, (.27, -.16, .765), (14, 10, 0), tex="rock"); m.ring((.335, -.20, .835), .040, .010, "#c07a48", 9, 5, (90, 0, -30), tex="rock")

    # ------------------------------------------------ dug up
    @add
    def glass_dig(m):
        """Mind the string."""
        m.ao = .44; C = "#7a5236"; T = lambda q, z: [(x * q, y * q, z) for x, y in SQ]; m.loft([T(.75, .045), T(.60, .055), T(.56, .012), T(.40, .010), T(.37, -.004), T(.02, -.004)], [shade(C, 1.25), shade(C, .82), C, shade(C, .70), shade(C, .85)], tex="dirt")
        for x, y in SQ: rod(m, [(x * .69, y * .69, 0), (x * .69 + .01, y * .69, .42)], [.024, .018], WOOD, 6); m.ring((x * .69, y * .69, .33), .026, .008, "#f0e8d8", 7, 4, tex="cloth")
        [rod(m, [(a[0] * .69, a[1] * .69, .33), ((a[0] + b[0]) * .345, (a[1] + b[1]) * .345, .312), (b[0] * .69, b[1] * .69, .33)], .006, "#f0e8d8", 4, "cloth") for a, b in zip(SQ, SQ[1:] + SQ[:1])]
        m.lathe([(.05, 0), (.11, .05), (.125, .12), (.08, .18), (.07, .22), (.09, .24)], "#c0704a", 13, (-.20, -.10, .0), (0, 38, 20), tex="rock"); rod(m, [(.02, .24, .018), (.30, .18, .022)], .016, "#efe6cf", 7, "flat"); [m.ball((x, y, .02), .026, "#efe6cf", sub=1, tex="flat") for x, y in ((.02, .225), (.02, .255), (.30, .165), (.30, .195))]; m.ring((.22, -.16, .020), .055, .010, GOLD, 13, 5, (12, 0, 0), tex="metal"); beam(m, (.50, -.46, .10), (.26, -.40, .07), .012, .012, WOOD); m.loft([[Vector((.27, -.405, .07)) + Vector((a, b, c)) for a, b, c in ((0, -.02, 0), (0, .02, 0), (-.11 * u, .035 * (1 - u), -.012 * u), (-.11 * u, -.035 * (1 - u), -.012 * u))] for u in (.95, 1.0)], FEL, tex="metal"); slab(m, (.52, .50, .10), (.12, .10, .02), PAPER, .003, (0, -20, 20), tex="flat")
    @add
    def glass_dig_done(m):
        """There was something here. Now there's a hole, and a label."""
        m.ao = .44; C = "#7a5236"; T = lambda q, z: [(x * q, y * q, z) for x, y in SQ]; m.loft([T(.75, .045), T(.60, .055), T(.55, -.02), T(.44, -.04), T(.40, -.09), T(.02, -.09)], [shade(C, 1.25), shade(C, .80), shade(C, .75), shade(C, .62), shade(C, .66)], tex="dirt")
        for x, y in SQ: rod(m, [(x * .69, y * .69, 0), (x * .69 + .02 * y, y * .69, .42)], [.024, .018], WOOD, 6)
        m.ball((.34, .50, .03), .30, dye("#a8804e", "dirt"), (1.3, .8, .55), 2, .10, tex="dirt"); rod(m, [(-.48, -.36, 0), (-.48, -.36, .22)], .010, WOOD, 5); M = m.xf((-.48, -.375, .25), (-12, 0, 0)); plate(m, M, [(-.09, -.05), (.09, -.05), (.09, .05), (-.09, .05)], 0, .008, PAPER, "flat"); writing(m, M @ m.xf((0, -.010, 0)), .13, (1, .6), INK, .034, .007)
    @add
    def glass_sandpile(m):
        """Everything that was on top of what they wanted."""
        m.ao = .42; S = dye("#dcc48e", "dirt"); n = 24; m.loft([[Vector((cos(360 * i / n) * q * 1.08 * (1 + .07 * math.sin(i * 1.0 + z * 6)) + .05, sin(360 * i / n) * q * (1 + .06 * math.sin(i * 1.6)), z)) for i in range(n)] for q, z in ((.62, -.03), (.57, .06), (.44, .22), (.27, .36), (.11, .44), (.02, .455))], lambda k, i: shade(S, 1.05 - .02 * k), tex="dirt"); m.ball((.52, .28, .02), .26, shade(S, 1.03), (1.1, 1, .62), 2, .06, tex="dirt")
        a, b = Vector((-.12, -.10, .34)), Vector((-.34, -.20, 1.02)); d = (b - a).normalized(); s = Vector((0, 1, 0)); s = (s - d * s.dot(d)).normalized(); u = d.cross(s); rod(m, [a, b], .020, WOOD, 7); beam(m, b - s * .08, b + s * .08, .018, .018, WOOD, up=u); m.loft([[a + d * h + s * w * i + u * .008 * j for i, j in SQ] for h, w in ((-.22, .03), (-.15, .085), (.04, .090), (.06, .03))], FEL, tex="metal")
        m.loft([[Vector((x, y, z)) for x, y in ((-.62, -.44), (-.22, -.52), (-.18, -.30), (-.58, -.22))] for z in (.012, .075)], shade(WOOD, .9), tex="grain"); m.ball((-.40, -.37, .08), .14, S, (1.2, .8, .4), 1, .1, tex="dirt")
    @add
    def glass_museum(m):
        """Things that turned up. Labels to follow."""
        m.ao = .46; W = dye("#6d4630", "grain"); slab(m, (0, 0, .04), (2.56, .78, .08), shade(W, .75), .016); slab(m, (0, 0, .40), (2.46, .70, .68), W, .012); [J.panel(m, x, -.351, .40, .52, .46, W) for x in (-.90, -.30, .30, .90)]; slab(m, (0, 0, .775), (2.66, .88, .07), shade(W, 1.25), .020); m.loft([[Vector((x, y, z)) for x, y in ((-1.24, -.36), (1.24, -.36), (1.24, .36), (-1.24, .36))] for z in (.808, .820)], dye("#26305a", "cloth"), tex="cloth")
        Z = .82; m.lathe([(.05, 0), (.13, .06), (.145, .15), (.10, .22), (.075, .25), (.10, .29)], ["#b0603a", "#1d2238", "#b0603a", "#c8784a", "#b0603a"], 14, (-1.0, .02, Z), tex="rock"); m.ball((-.62, .02, Z + .11), .115, "#e8dcc0", (1, 1.05, .95), 2, tex="flat"); [m.ball((-.62 + s * .042, -.090, Z + .12), .028, INK, (1, .5, 1), 1, tex="flat") for s in (-1, 1)]; m.box((-.62, -.03, Z + .018), (.10, .10, .035), "#e8dcc0", tex="flat")
        m.ring((-.25, 0, Z + .13), .115, .022, GOLD, 20, 7, (90, 0, 12), tex="metal"); [m.ball((-.25 + .115 * cos(a), -.004, Z + .13 + .115 * sin(a)), .020, "#7fd0d8", sub=1, tex="flat") for a in (30, 90, 150)]; m.lathe([(.05, 0), (.055, .012), (.02, .02)], W, 9, (-.25, 0, Z), tex="grain"); slab(m, (.10, 0, Z + .032), (.30, .24, .055), "#7a6a4a", .008, (0, 0, 14), tex="cloth")
        slab(m, (.10, -.004, Z + .034), (.285, .238, .036), PAPER, .002, (0, 0, 14), tex="flat"); cry(m, (.52, .02, Z), (.05, .05, 1), .34, .050); cry(m, (.58, -.03, Z), (.5, -.3, 1), .20, .035); m.lathe([(.07, 0), (.075, .012), (.05, .025)], BRASS, 12, (.53, 0, Z), tex="metal"); m.lathe([(.03, 0), (.085, .025), (.095, .07), (.06, .11), (.055, .13)], "#8aa860", 13, (.94, -.03, Z), tex="flat"); m.ring((1.035, -.03, Z + .07), .035, .010, "#8aa860", 9, 5, (90, 0, 0), tex="flat")
        for x in (-1.0, -.62, -.25, .10, .53, .94): M = m.xf((x, -.30, Z + .035), (-40, 0, 0)); plate(m, M, [(-.055, -.032), (.055, -.032), (.055, .032), (-.055, .032)], 0, .006, PAPER, "flat"); writing(m, M @ m.xf((0, -.008, 0)), .08, (1, .6), INK, .024, .005)
    @add
    def glass_ruin_b(m):
        """A corner. It was somebody's favourite."""
        m.ao = .52; A = "#d6bc8c"; r = random.Random(8); H = [7, 7, 5, 4, 2]; L = [6, 5, 3, 1]
        for i, top in enumerate(H):
            for k in range(top): J.stone(m, (-.18 + .50 * i + (.12 if k % 2 else -.06), 0, .157 + .314 * k), (.490, .36, .306), shade(A, r.uniform(.86, 1.10)), i * 20 + k + 60, .045)
        for i, top in enumerate(L):
            for k in range(top): J.stone(m, (-.30, -.42 - .42 * i - (.10 if k % 2 else -.02), .157 + .314 * k), (.36, .420, .306), shade(A, r.uniform(.86, 1.10)), i * 20 + k + 160, .045)
        slab(m, (-.02, 0, 2.27), (.80, .44, .10), "#7a5a3c", .016); [J.stone(m, (x, y, q * .6), (q * 2, q * 1.5, q * 1.2), shade(A, r.uniform(.9, 1.1)), int(x * 40) + 7, .05) for x, y, q in ((1.10, -.46, .16), (1.66, -.36, .12), (.60, -1.40, .13), (.28, -.70, .10))]
        m.lathe([(.06, 0), (.15, .07), (.165, .18), (.11, .27)], "#b0603a", 14, (1.38, -.62, .06), (62, 0, 34), tex="rock"); cry(m, (.30, -.16, 0), (.2, -.2, 1), .62, .085); cry(m, (.42, -.24, 0), (.7, -.4, 1), .36, .060); cry(m, (.20, -.28, 0), (-.2, -.7, 1), .30, .050); m.ball((.2, .28, .02), .50, dye(SAND, "dirt"), (1.7, .7, .3), 2, .08, tex="dirt")

    # ------------------------------------------------ in the tower, and round it
    @add
    def glass_gate(m):
        """KEEP OUT, says the picture. Glasses must be worn."""
        m.ao = .40
        for x in (-1.40, 0, 1.40): m.loft([[Vector((x + a * .062, b * .062, z)) for a, b in SQ] for z in (0, 1.10)], dye("#5f4532", "grain"), tex="grain"); m.loft([[Vector((x + a * q, b * q, z)) for a, b in SQ] for q, z in ((.075, 1.10), (.075, 1.13), (.01, 1.20))], shade(WOOD, .9), tex="grain")
        for z in (.45, .92):
            m.loft([[Vector((x, -.085 + y, z + zz)) for y, zz in ((-.018, -.085), (.018, -.085), (.018, .085), (-.018, .085))] for x in (-1.48, 1.48)], "#efe6d2", tex="grain"); [m.ball((x, -.108, z), .017, FEL, (1, .6, 1), 1) for x in (-1.40, 0, 1.40)]
            if z > .5: [m._add([(x - .10, -.1045, z - .080), (x + .02, -.1045, z - .080), (x + .16, -.1045, z + .080), (x + .04, -.1045, z + .080)], [(0, 1, 2, 3)], "#d8583a", tex="flat") for x in (-1.24, -.68, -.12, .44, 1.0)]
        M = m.xf((0, -.12, 1.42), (0, 2, 0)); plate(m, M, [(-.52, -.23), (.52, -.23), (.52, .23), (-.52, .23)], -.02, .018, WOOD, "grain"); flat(m, M @ m.xf((0, -.0195, 0)), [(-.47, -.185), (.47, -.185), (.47, .185), (-.47, .185)], PAPER); [m.ring(tuple(M @ Vector((s * .165, -.022, .0))), .098, .017, INK, 18, 5, (90, 0, 0), tex="flat") for s in (-1, 1)]; rod(m, [M @ Vector((-.07, -.024, .02)), M @ Vector((0, -.024, .045)), M @ Vector((.07, -.024, .02))], .012, INK, 5, "flat"); [rod(m, [M @ Vector((s * .26, -.024, .02)), M @ Vector((s * .36, -.024, .05))], .012, INK, 5, "flat") for s in (-1, 1)]; [beam(m, (x, -.07, 1.0), (x, -.08, 1.24), .03, .02, DWOOD) for x in (-.02,)]
    @add
    def glass_door(m):
        """You can see right through it. It doesn't help."""
        m.ao = .34; slab(m, (0, 0, .05), (1.50, .60, .10), "#8d8a84", .016, tex="rock"); slab(m, (0, .03, .13), (1.28, .42, .06), "#a29e96", .012, tex="rock"); F = "#7cc0d0"
        for s in (-1, 1): m.loft([oval((s * .57, 0, z), a, a, 6) for z, a in ((.14, .100), (.20, .085), (2.18, .080), (2.24, .095))], [shade(F, .8), F, shade(F, 1.2)], tex="flat"); cry(m, (s * .57, 0, 2.20), (s * .10, 0, 1), .30, .062)
        plate(m, m.xf((0, 0, 2.20)), [(-.52, -.05), (.52, -.05), (.52, .05), (.22, .13), (0, .19), (-.22, .13), (-.52, .05)], -.06, .06, shade(F, 1.1), "flat"); G = ("#bfe8f0", "#a8dce8", "#d4f2f6")
        [flat(m, m.xf((0, .0 + .001 * ((i + j) % 2), 0)), [(-.475 + .3166 * i, .16 + .50 * j), (-.475 + .3166 * (i + 1), .16 + .50 * j), (-.475 + .3166 * (i + 1), .16 + .50 * (j + 1)), (-.475 + .3166 * i, .16 + .50 * (j + 1))], G[(i + 2 * j) % 3]) for i in range(3) for j in range(4)]; [flat(m, m.xf((0, .004, 0)), [(.475, .16), (-.475, .16), (-.475, 2.16), (.475, 2.16)], G[1])]
        [rod(m, [(x, -.004, .16), (x, -.004, 2.16)], .020, F, 6, "flat") for x in (-.475, -.158, .158, .475)]; [rod(m, [(-.475, -.004, z), (.475, -.004, z)], .018, F, 6, "flat") for z in (.16, .66, 1.16, 1.66, 2.15)]; m.lathe([(.040, 0), (.045, .012), (.02, .02), (.018, .05), (.046, .07), (.040, .10), (.012, .11)], GOLD, 12, (.36, -.02, 1.16), (90, 0, 0), tex="metal"); [cry(m, (x, y, .14), d, h, .040) for x, y, d, h in ((-.62, -.14, (-.4, -.4, 1), .30), (-.70, -.02, (-.8, 0, 1), .20), (.66, -.12, (.6, -.4, 1), .24))]
    @add
    def glass_screen(m):
        """The night sky, folding."""
        m.ao = .34; W = dye("#6d4630", "grain"); B = dye("#2c3a7c", "cloth"); r = random.Random(4); Q = ((-1.34, .10, -.46, -.14), (-.44, -.14, .44, .14), (.46, .14, 1.34, -.10))
        for k, (x0, y0, x1, y1) in enumerate(Q):
            a = math.degrees(math.atan2(y1 - y0, x1 - x0)); M = m.xf(((x0 + x1) / 2, (y0 + y1) / 2, 0), (0, 0, a)); w = math.hypot(x1 - x0, y1 - y0) / 2 - .004; top = [(-w, 1.86), (-w * .5, 1.98), (0, 2.02), (w * .5, 1.98), (w, 1.86)]
            [cube(m, M, (s * w - .035 if s > 0 else -w, -.028, 0), (w if s > 0 else -w + .035, .028, 1.86), W) for s in (-1, 1)]; [cube(m, M, (-w, -.024, z), (w, .024, z + .06), W) for z in (.12, .62)]; m.loft([[M @ Vector((x, y, z)) for x, z in top + [(x, z - .07) for x, z in top[::-1]]] for y in (.028, -.028)], W, tex="grain")
            for e in (-1, 1): flat(m, M @ m.xf((0, e * .012, 0)), ([(-w + .03, .68), (w - .03, .68), (w - .03, 1.82), (0, 1.96), (-w + .03, 1.82)] if e < 0 else [(-w + .03, 1.82), (0, 1.96), (w - .03, 1.82), (w - .03, .68), (-w + .03, .68)]), B, "cloth"); flat(m, M @ m.xf((0, e * .010, 0)), [(-w + .03, .18), (w - .03, .18), (w - .03, .62), (-w + .03, .62)] if e < 0 else [(-w + .03, .62), (w - .03, .62), (w - .03, .18), (-w + .03, .18)], shade(B, .8), "cloth")
            st = [(r.uniform(-w * .7, w * .7), r.uniform(.80, 1.74)) for _ in range(6)]
            for j, (x, z) in enumerate(st): q = (.045, .022, .030)[j % 3]; m._add([M @ Vector((x + q * (1 if i % 2 == 0 else .40) * sin(36 * i), -.016, z + q * (1 if i % 2 == 0 else .40) * cos(36 * i))) for i in range(10)], [tuple(range(10))[::-1]], "#fff0b0", mat="flame")
            [rod(m, [M @ Vector((a[0], -.0145, a[1])), M @ Vector((b[0], -.0145, b[1]))], .0035, "#aab4e0", 3, "flat") for a, b in zip(sorted(st), sorted(st)[1:])]
        [m.ball((x, y, z), .020, BRASS, (1, 1, 1.6), 1) for x, y in ((-.45, -.14), (.45, .14)) for z in (.40, 1.50)]
    @add
    def glass_mirror(m):
        """You, but on the other side."""
        m.ao = .34; W = dye("#6d4630", "grain"); m.lathe([(.31, 0), (.32, .02), (.26, .05), (.10, .075), (.05, .12), (.040, .40), (.060, .43), (.040, .46)], BRASS, 18, tex="metal"); C = [(cos(90 + 15 * i), sin(90 + 15 * i)) for i in range(24)]; a, b, Z = .41, .72, 1.20; O = lambda q, e, y: [Vector((x * (a + e) * q, y, Z + z * (b + e) * q)) for x, z in C]
        m.loft([O(1, .0, .03), O(1, .035, .02), O(1, .035, -.02), O(1, .0, -.045), O(1, -.035, -.020)], lambda k, i: shade(BRASS, (.8, 1, 1.2, .9)[k % 4]), tex="metal", caps=(True, False)); m._add(O(1, -.03, -.021), [tuple(range(24))[::-1]], "#d4f0f6", mat="flame"); [m._add([(x0, -.0225, z0), (x0 + w, -.0225, z0), (x0 + w + .20, -.0225, z0 + .52), (x0 + .20, -.0225, z0 + .52)], [(0, 1, 2, 3)], "#ffffff", tex="flat") for x0, z0, w in ((-.14, .92, .055), (-.02, .92, .022))]
        m.lathe([(.05, 0), (.058, .015), (.03, .05), (.05, .09), (.042, .14), (.01, .17)], BRASS, 11, (0, 0, 1.935), tex="metal"); [m.ball((s * .465, 0, Z), .040, BRASS, sub=2, tex="metal") for s in (-1, 1)]; [rod(m, bend([(s * .465, 0, Z), (s * .50, 0, .78), (s * .24, 0, .46), (0, 0, .44)], 3), .018, BRASS, 7, "metal") for s in (-1, 1)]
    @add
    def glass_podium(m):
        """Somebody was half way through a lecture."""
        m.ao = .48; m.lathe([(.48, 0), (.49, .02), (.49, .08), (.42, .11), (.40, .15), (.26, .17), (.22, .20)], MAS, 16, tex="rock"); m.loft([[Vector((cos(360 * i / 16) * q * (1 if i % 2 else .93), sin(360 * i / 16) * q * (1 if i % 2 else .93), z)) for i in range(16)] for q, z in ((.20, .19), (.165, .28), (.155, .72), (.19, .80))], lambda k, i: shade("#767d8c", 1.1 if i % 2 else .9), tex="rock"); m.lathe([(.20, .78), (.23, .80), (.23, .85), (.16, .87)], MAS, 14, tex="rock")
        M = m.xf((0, -.03, .96), (20, 0, 0)); L = lambda x, y, z: M @ Vector((x, y, z)); m.loft([[L(x * .375, y * .275, z) for x, y in SQ] for z in (-.030, .008)], dye("#6d4630", "grain"), tex="grain"); m.loft([[L(x * .375, -.268 + y * .014, z) for x, y in SQ] for z in (0, .045)], dye("#8a5f40", "grain"), tex="grain"); m.loft([[L(x * .290, .012 + y * .195, z) for x, y in SQ] for z in (.009, .020)], "#3a4a8a", tex="cloth")
        for s in (-1, 1): X = [0, .04, .11, .20, .275]; H = [.024, .060, .064, .052, .038]; m.loft([[L(s * x, -.172 + .368 * v, h) for x, h in zip(X, H)] + [L(s * .275, -.172 + .368 * v, .022), L(0, -.172 + .368 * v, .021)] for v in ((0, 1) if s > 0 else (1, 0))], PAPER, tex="flat"); [m._add([L(s * a, y, h) for a, y, h in ((.05, q, .0650), (.05, q + .008, .0650), (.20 - .05 * (k % 4 == 3), q + .008, .0555), (.20 - .05 * (k % 4 == 3), q, .0555))], [(0, 1, 2, 3) if s < 0 else (3, 2, 1, 0)], "#5a5870", tex="flat") for k in range(8) for q in (.145 - .040 * k,)]
        m.loft([[L(-.013 + .026 * u, y, z) for u in (0, 1)] + [L(.013 - .026 * u, y, z - .002) for u in (0, 1)] for y, z in ((.200, .030), (.0, .068), (-.190, .050), (-.300, .010))], "#c8583a", tex="cloth")
    def star(m, lit):
        m.ao = .42; m.lathe([(.40, 0), (.42, .02), (.42, .09), (.36, .11), (.34, .145)], MAS if lit else "#6b7382", 18, tex="rock"); m.lathe([(.31, .14), (.32, .155), (.29, .19), (.07, .20), (.035, .23), (.030, .34)], BRASS, 16, tex="metal"); [m.ball((.255 * cos(a), .255 * sin(a), .195), .020, BRASS, (1, 1, .6), 1) for a in range(0, 360, 45)]; c = "#fff0a0" if lit else "#3a4460"; e = "#ffd860" if lit else "#59658c"
        for s in (-1, 1): V = [Vector((q * sin(36 * i), 0, .56 + q * cos(36 * i))) for i in range(10) for q in ((.30, .125)[i % 2],)] + [Vector((0, s * .075, .56))]; F = [((i, (i + 1) % 10, 10) if s < 0 else ((i + 1) % 10, i, 10)) for i in range(10)]; m._add(V, [f[::-1] for f in F], [(c, e)[i % 2] for i in range(10)], **({"mat": "flame"} if lit else {"tex": "flat"}))
        m.ring((0, 0, .56), .335, .010, BRASS, 26, 5, (90, 0, 0), arc=1.0, tex="metal")
    add(lambda m: star(m, True), "glass_star_on"); add(lambda m: star(m, False), "glass_star_off")
    @add
    def glass_vane(m):
        """It points at whoever asked."""
        m.ao = .40; m.lathe([(.38, 0), (.40, .02), (.38, .10), (.30, .13), (.12, .16), (.07, .24)], MAS, 14, tex="rock"); rod(m, [(0, 0, .15), (0, 0, 2.46)], [.042, .030], FE, 9, "metal"); [m.lathe([(.045, 0), (.062, .02), (.045, .04)], BRASS, 10, (0, 0, z), tex="metal") for z in (.40, 1.40, 1.98)]
        for a, n in ((0, "E"), (90, "N"), (180, "W"), (270, "S")): d = Vector((cos(a), sin(a), 0)); rod(m, [d * .03 + Vector((0, 0, 1.70)), d * .44 + Vector((0, 0, 1.70))], .014, BRASS, 6, "metal"); m.ring(tuple(d * .22 + Vector((0, 0, 1.70))), .05, .009, BRASS, 11, 4, (90, 0, a), tex="metal"); m.ball(tuple(d * .49 + Vector((0, 0, 1.70))), .050, GOLD, (1, 1, 1), 2, tex="metal")
        m.loft([[Vector((x, y, 2.15 + z)) for y, z in ((-.016, -.024), (.016, -.024), (.016, .024), (-.016, .024))] for x in (-.52, .74)], BRASS, tex="metal"); plate(m, m.xf((0, 0, 2.15)), [(.70, -.17), (1.08, 0), (.70, .17), (.77, 0)], -.018, .018, GOLD, "metal"); plate(m, m.xf((0, 0, 2.15)), [(-.44, 0), (-.56, .20), (-.70, .20), (-.62, 0), (-.70, -.20), (-.56, -.20)], -.016, .016, "#c8483c", "metal")      # and a moth sits on top
        m.ball((0, 0, 2.50), .040, BRASS, sub=2, tex="metal"); [plate(m, m.xf((0, 0, 2.52), (0, 0, 0)), [(0, -.02), (s * .13, .085), (s * .15, .02), (s * .07, -.035)][::s], -.008, .008, GOLD, "metal") for s in (-1, 1)]
    @add
    def glass_stairs(m):
        """Up. In the end."""
        m.ao = .46; C = "#7d8594"
        for s in (-1, 1): [J.stone(m, (s * .50, -.38 + .38 * k, .19 + .0 * k), (.17, .375, .38 + .0 * k), shade(C, (1.05, .92, 1.08)[k]), 5 + k + 4 * (s > 0), .05) for k in range(3)]; slab(m, (s * .50, 0, .405), (.20, 1.18, .05), shade(C, 1.2), .012, tex="rock"); m.lathe([(.075, .40), (.085, .43), (.05, .46), (.045, .50)], BRASS, 11, (s * .50, -.50, 0), tex="metal"); cry(m, (s * .50, -.50, .50), (0, 0, 1), .26, .050)
        J.stone(m, (0, .52, .20), (1.16, .15, .40), shade(C, .95), 3, .05); [slab(m, (0, -.42 + .22 * i, .035 + 0 * i), (.82, .215, .07 - .008 * i), shade("#5a6070", 1.05 - .20 * i), .010, tex="rock") for i in range(4)]; m._add([(-.41, .46, .071), (.41, .46, .071), (.41, .24, .070), (-.41, .24, .070)], [(3, 2, 1, 0)], "#07080c", tex="flat")
    @add
    def glass_stairs_up(m):
        m.ao = .46; C = "#9aa2b0"
        for i in range(4): h = .38 * (i + 1); slab(m, (0, -.26 + .21 * i, h / 2), (.94, .235, h), shade(C, .92 + .05 * i), .014, tex="rock"); slab(m, (0, -.275 + .21 * i, h + .012), (1.0, .25, .035), shade(C, 1.18), .010, tex="rock")
        for s in (-1, 1): m.lathe([(.055, 0), (.060, .02), (.035, .05), (.030, .92), (.050, .96), (.03, .99)], BRASS, 10, (s * .52, -.32, 0), tex="metal"); cry(m, (s * .52, -.32, .98), (0, 0, 1), .22, .045)
    @add
    def glass_tins(m):
        """Red, blue and green. Two of them are tea."""
        m.ao = .46; W = dye("#6d4630", "grain"); slab(m, (0, .10, .04), (2.02, .52, .08), shade(W, .75), .016); slab(m, (0, .10, .50), (1.94, .46, .88), W, .012); [J.panel(m, x, -.131, .50, .54, .62, W) for x in (-.63, 0, .63)]; slab(m, (0, .10, .97), (2.14, .60, .07), shade(W, 1.25), .020)
        for x, c in ((-.66, "#b8342c"), (0, "#2f58b0"), (.66, "#3a8a44")):
            m.lathe([(.205, 0), (.215, .012), (.215, .39), (.205, .40)], c, 20, (x, .10, 1.005), tex="metal"); m.lathe([(.222, .385), (.228, .40), (.228, .46), (.21, .485), (.05, .50), (.045, .52), (.055, .54), (.02, .555)], BRASS, 20, (x, .10, 1.005), tex="metal"); [m.ring((x, .10, 1.005 + z), .216, .007, BRASS, 20, 4, tex="metal") for z in (.05, .33)]
            m.loft([[Vector((x + .2185 * sin(t), .10 - .2185 * cos(t), 1.005 + z)) for z in (.10, .28)] for t in (-32, -16, 0, 16, 32)], PAPER, tex="flat", closed=False); M = m.xf((x, .10 - .2205, 1.195)); writing(m, M, .15, (1, .7, .85), INK, .042, .008)
    @add
    def glass_tea(m):
        """It's been hot the whole time. Nobody has asked how."""
        m.ao = .44; W = dye("#7a5038", "grain"); m.lathe([(.34, 0), (.36, .02), (.30, .06), (.12, .09), (.065, .16), (.085, .26), (.050, .38), (.070, .56), (.16, .64)], W, 16, tex="grain"); m.lathe([(.68, .640), (.72, .650), (.72, .690), (.70, .700)], shade(W, 1.15), 28, tex="grain"); n = 28; m.loft([[Vector((cos(360 * i / n) * q, sin(360 * i / n) * q, z)) for i in range(n)] for q, z in ((.58, .7015), (.56, .708), (.02, .709))], dye("#efe6d2", "cloth"), tex="cloth"); m.ring((0, 0, .7095), .50, .008, "#7fa8c8", 28, 4, tex="cloth")
        B = "#2f58a8"; m.lathe([(.07, .71), (.13, .75), (.155, .82), (.13, .90), (.08, .935), (.085, .945), (.045, .97), (.015, .975), (.026, .995), (.012, 1.015)], [B, B, shade(B, 1.15), B, "#f0e8d8", B, B, GOLD, GOLD], 20, (.02, .08, 0), tex="flat"); rod(m, bend([(.15, .08, .79), (.22, .08, .83), (.25, .08, .90), (.29, .08, .925)], 3), .021, B, 8, "flat"); m.ring((-.135, .08, .83), .070, .014, B, 14, 6, (90, 0, 0), tex="flat")
        for x, y, a in ((-.34, -.18, 20), (.30, -.28, -30), (-.10, .42, 100)): m.lathe([(.05, .712), (.11, .722), (.125, .735), (.105, .733)], "#f4eee0", 16, (x, y, 0), tex="flat"); m.ring((x, y, .7345), .113, .004, GOLD, 16, 4, tex="metal"); m.lathe([(.034, .735), (.060, .760), (.070, .800), (.064, .800), (.050, .775)], "#f4eee0", 14, (x, y, 0), tex="flat"); m.cyl((x, y, .787), .058, .058, .006, "#8a5a30", 13, tex="flat"); m.ring((x + .082 * cos(a), y + .082 * sin(a), .772), .020, .006, "#f4eee0", 9, 4, (90, 0, a), tex="flat")
        m.lathe([(.09, .712), (.12, .72), (.125, .728)], "#f4eee0", 14, (.36, .24, 0), tex="flat"); [m.ball((.36 + x, .24 + y, .745), .034, "#c8944a", (1.2, 1, .5), 1, .05, tex="flat") for x, y in ((-.04, .02), (.04, .03), (0, -.04))]
    @add
    def glass_hatch(m):
        """Down there it's still Tuesday."""
        m.ao = .44; slab(m, (0, 0, .04), (1.20, 1.20, .08), dye("#5a3f2c", "grain"), .014); r = random.Random(3); [slab(m, (-.40 + .16 * i, 0, .098), (.154, 1.0, .045), shade("#7a5638", r.uniform(.86, 1.12)), .006) for i in range(6)]
        for y in (-.30, .30): slab(m, (0, y, .130), (1.02, .10, .022), FE, .004, tex="metal"); [m.ball((x, y, .142), .018, FEL, (1, 1, .6), 1) for x in (-.42, -.14, .14, .42)]; m.cyl((-.52, y, .115), .035, .035, .12, FE, 9, (90, 0, 0), tex="metal")
        m.lathe([(.055, .118), (.06, .13), (.03, .140)], FE, 12, (.24, 0, 0), tex="metal"); m.ring((.24, -.02, .165), .095, .015, FEL, 16, 6, (24, 0, 0), tex="metal"); [cry(m, (x, y, .05), d, h, .035) for x, y, d, h in ((.52, .50, (.6, .6, 1), .17), (.44, .55, (.1, .8, 1), .12), (-.54, -.52, (-.6, -.6, 1), .13))]
    @add
    def glass_spring(m):
        """The only water for a day in any direction. It hums."""
        m.ao = .48; r = random.Random(9); n = 13
        for i in range(n): a = 360 * i / n; rock(m, (cos(a) * .82, sin(a) * .82, .10), .21 + r.uniform(-.02, .03), shade("#8f897c", r.uniform(.86, 1.14)), i + 3, (1, 1, .85), 10)
        m.cyl((0, 0, .15), .76, .76, .02, "#3f8ab8", 24, tex="flat"); [m.ring((0, 0, .163), q, .010, "#a8dcf0", 26, 4, tex="flat") for q in (.26, .42, .60)]; m.lathe([(.11, .16), (.07, .24), (.045, .38), (.05, .50), (.10, .56), (.16, .53), (.15, .50), (.08, .52)], ["#bfe8f4", "#a8dcf0", "#bfe8f4", "#e4f8fc", "#d4f0f8", "#bfe8f4", "#a8dcf0"], 14, tex="flat"); [m.ball((.20 * cos(a), .20 * sin(a), .30 + .06 * (a % 3)), .020, "#e4f8fc", sub=1, tex="flat") for a in range(10, 370, 60)]; [cry(m, (cos(a) * .72, sin(a) * .72, .16), (-cos(a) * .3, -sin(a) * .3, 1), h, .055) for a, h in ((55, .40), (70, .28), (160, .30))]
        for a in (205, 230, 340): p = Vector((cos(a) * .92, sin(a) * .92, .02)); [m.loft([[c + Vector((-sin(a), cos(a), 0)) * w, c + Vector((0, 0, .004)), c - Vector((-sin(a), cos(a), 0)) * w] for c, w in ((p, .016), (p + Vector((cos(a + o) * .10, sin(a + o) * .10, .24)), .018), (p + Vector((cos(a + o) * .24, sin(a + o) * .24, .34)), .002))], "#6fa05a", tex="flat", closed=False) for o in (-40, 0, 40)]
