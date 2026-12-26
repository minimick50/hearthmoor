"""What was left: a clock on a moor, crystals, a telescope, big doors, flags, towels, bells, heaps, signs. Everything faces -y."""

def props(P, g):
    import math, random, ores
    from types import SimpleNamespace
    from mathutils import Vector
    from blender_lib import dye, oval, tube, bend, mix
    WOOD, DWOOD, STONE, DSTONE, IRON, shade = g["WOOD"], g["DWOOD"], g["STONE"], g["DSTONE"], g["IRON"], g["shade"]
    J = SimpleNamespace(**g["JOINERY"]); add, slab, sheet, knob, sin, cos = J.add, J.slab, J.sheet, J.knob, J.sin, J.cos
    BRASS, GOLD, STEEL, FE, FEL = J.BRASS, J.GOLD, J.STEEL, J.FE, J.FEL; MOSS = "#5f7f34"; PAPER = "#f2ead6"; INK = "#2a2420"; SNOW = "#eef5fa"
    SQ = ((-1, -1), (1, -1), (1, 1), (-1, 1))
    def rod(m, pts, r, col, n=7, tex="grain"): m.loft(tube(pts, r if isinstance(r, list) else [r] * len(pts), n), col, tex=tex)
    def beam(m, a, b, w, d, col, tex="grain", up=Vector((0, 1, 0)), end=1.0):
        a, b = Vector(a), Vector(b); n = (b - a).normalized(); s = n.cross(up).normalized(); u = s.cross(n); m.loft([[p + s * w * q * i + u * d * q * j for i, j in SQ] for p, q in ((a, 1.0), (b, end))], col, tex=tex)
    def plate(m, M, pts, d0, d1, col, tex="rock"): m.loft([[M @ Vector((x, -d, z)) for x, z in pts] for d in (d0, d1)], col, tex=tex)
    def flat(m, M, pts, col, tex="flat", lit=False): m._add([M @ Vector((x, 0, z)) for x, z in pts], [tuple(range(len(pts)))], col, tex=tex, lit=lit)
    def writing(m, M, w, rows, col=INK, gap=.075, h=.016):
        for k, q in enumerate(rows): z = gap * ((len(rows) - 1) / 2 - k); flat(m, M, [(-w / 2, z - h), (-w / 2 + w * q, z - h), (-w / 2 + w * q, z + h), (-w / 2, z + h)], col)
    def rock(m, at, r, col, seed, s=(1, 1, .8), n=8, worn=.05): return ores.stone(m, at, r, col, random.Random(seed), n, s, -at[2] - .02, worn)
    def planks(m, M, x0, x1, z0, z1, n, col, d=.05, seed=1, k=(.90, 1.10)):
        r = random.Random(seed); w = (x1 - x0) / n
        for i in range(n): a, b = x0 + w * i + .003, x0 + w * (i + 1) - .003; m.loft([[M @ Vector((x, y, z)) for x, z in ((a, z0), (b, z0), (b, z1), (a, z1))] for y in (d / 2, -d / 2)], shade(col, r.uniform(*k)), tex="grain")
    def hatch(m, x, y, z, w): m.lathe([(w, 0), (w * .9, w * .2), (w * .3, w * .3)], FEL, 6, (x, y, z), (90, 0, 0), tex="metal")

    # ------------------------------------------------ on the Glassmoor
    ICE = "#8fc4d4"
    @add
    def glass_lantern(m):
        """The caravans hang one wherever they stop. This one has stopped a good while."""
        m.ao = .42; rock(m, (0, .02, .06), .17, "#a89a86", 3); rock(m, (.14, -.10, .04), .08, "#94887a", 4); rod(m, bend([(0, 0, 0), (.02, 0, .90), (-.015, .01, 1.8), (0, 0, 2.60)], 2), .044, DWOOD, 8)
        q = bend([(-.13, 0, 2.60), (.12, 0, 2.66), (.36, 0, 2.62), (.48, 0, 2.55)], 3); rod(m, q, .026, WOOD, 7); beam(m, (.01, 0, 2.28), (.26, 0, 2.60), .018, .018, DWOOD); [m.ring((0, 0, z), .050, .010, "#c8b07a", 9, 4, tex="cloth") for z in (2.57, 2.60, 2.63)]
        m.ring((.48, 0, 2.50), .028, .007, FE, 9, 4, (90, 0, 0), tex="metal"); m.lathe([(.012, 2.48), (.05, 2.46), (.15, 2.38), (.17, 2.36), (.15, 2.355)], BRASS, 12, (.48, 0, 0), tex="metal"); m.cyl((.48, 0, 2.11), .125, .140, .245, "#ffd884", 12, base=True, mat="flame"); m.lathe([(.05, 2.03), (.13, 2.06), (.155, 2.10), (.145, 2.125)], BRASS, 12, (.48, 0, 0), tex="metal"); [rod(m, [(.48 + .150 * cos(a), .150 * sin(a), 2.11), (.48 + .152 * cos(a), .152 * sin(a), 2.36)], .008, BRASS, 5, "metal") for a in range(0, 360, 60)]
        sheet(m, [[(x, -.052 - .02 * math.sin(k * 1.4 + x * 9), 1.80 - .115 * k - .02 * abs(x) * k) for x in (-.13, -.045, .045, .13)] for k in range(5)], None, lambda k, i: dye(("#c8583a", "#ecd8a0")[(k in (1, 3)) * 1], "cloth")); rod(m, [(-.15, -.05, 1.81), (.15, -.05, 1.81)], .012, WOOD, 6)
    @add
    def glass_clock(m):
        """It is ten to four. It has been ten to four since the glass came. Twice a day it's a great comfort."""
        m.ao = .46; W = dye("#6d4630", "grain"); L_ = shade(W, 1.22); D_ = shade(W, .78); slab(m, (0, 0, .055), (.84, .52, .11), D_, .020); slab(m, (0, 0, .30), (.76, .46, .40), W, .012); J.panel(m, 0, -.231, .30, .54, .26, W); slab(m, (0, 0, .525), (.82, .50, .06), L_, .020)
        slab(m, (0, .01, 1.13), (.54, .38, 1.18), W, .010); plate(m, m.xf((0, -.180, 1.13)), [(-.175, -.48), (.175, -.48), (.175, .48), (-.175, .48)], 0, .010, L_, "grain"); plate(m, m.xf((0, -.186, 1.13)), [(-.135, -.44), (.135, -.44), (.135, .44), (-.135, .44)], 0, .006, "#1d2238", "flat")
        rod(m, [(.015, -.197, 1.50), (-.035, -.197, .92)], .009, BRASS, 5, "metal"); m.lathe([(.004, .016), (.060, .010), (.066, 0)], BRASS, 14, (-.038, -.196, .87), (90, 0, 0), tex="metal"); [rod(m, [(x, -.197, 1.50), (x, -.197, z)], .004, BRASS, 4, "metal") or m.cyl((x, -.199, z - .06), .026, .026, .12, BRASS, 9, tex="metal") for x, z in ((-.085, 1.28), (.090, 1.10))]
        slab(m, (0, 0, 1.745), (.80, .50, .06), L_, .020); slab(m, (0, 0, 2.03), (.74, .44, .52), W, .012); [m.lathe([(.034, 1.78), (.026, 1.80), (.022, 2.02), (.026, 2.24), (.034, 2.27)], L_, 9, (s * .335, -.245, 0), tex="grain") for s in (-1, 1)]
        m.lathe([(.252, 0), (.252, .010), (.236, .016)], BRASS, 28, (0, -.220, 2.03), (90, 0, 0), tex="metal"); m.cyl((0, -.236, 2.03), .232, .232, .012, "#f4ecd4", 28, (90, 0, 0), tex="flat")
        for k in range(12): a = 30 * k; M = m.xf((0, -.2435, 2.03), (0, a, 0)); flat(m, M, [(-.007, .175), (.007, .175), (.007, .175 + (.038 if k % 3 == 0 else .024)), (-.007, .175 + (.038 if k % 3 == 0 else .024))], INK)
        for a, l, w in ((300, .175, .010), (115, .120, .013)): M = m.xf((0, -.2450, 2.03), (0, a, 0)); flat(m, M, [(-w, -.030), (w, -.030), (w * .9, l * .7), (0, l), (-w * .9, l * .7)], "#1d2238")
        m.ball((0, -.247, 2.03), .016, BRASS, (1, .6, 1), 1, tex="metal"); slab(m, (0, 0, 2.315), (.84, .52, .05), L_, .018); [plate(m, m.xf((0, -.10, 2.34), (0, 0, 0)), [(s * .40, 0), (s * .40, .05), (s * .30, .15), (s * .17, .19), (s * .08, .13), (s * .06, 0)][::s], -.02, .10, W, "grain") for s in (-1, 1)]; m.lathe([(.034, 2.34), (.026, 2.37), (.052, 2.42), (.030, 2.475), (.010, 2.55), (.003, 2.60)], BRASS, 10, (0, -.14, 0), tex="metal")
        r = random.Random(4); [ores.crystal(m, Vector(p), Vector(d).normalized(), h, q, ICE, 6, "#e4fbff") for p, d, h, q in (((.36, -.16, .02), (.5, -.4, 1), .36, .055), ((.42, .02, .02), (.7, .1, 1), .26, .045), ((.28, -.26, .02), (.2, -.8, 1), .20, .038), ((-.40, .12, .02), (-.7, .2, 1), .24, .042))]
    @add
    def glass_telescope(m):
        """Point it at the ground, and look up."""
        m.ao = .42; top = Vector((0, 0, 1.14))
        for a in (-90, 30, 150):
            f = Vector((.52 * cos(a), .52 * sin(a), 0)); s = Vector((-sin(a), cos(a), 0)) * .045
            for e in (-1, 1): rod(m, [top + s * e + Vector((0, 0, -.02)), top.lerp(f, .62) + s * e * .6], .016, WOOD, 6)
            rod(m, [top.lerp(f, .48), f], [.019, .015], DWOOD, 7); m.ring(tuple(top.lerp(f, .60)), .030, .012, BRASS, 9, 5, tex="metal"); m.cyl(tuple(f + Vector((0, 0, .0))), .010, .020, .05, FE, 6, base=True, tex="metal")
        m.lathe([(.085, 1.10), (.095, 1.115), (.095, 1.150), (.050, 1.17), (.036, 1.24)], BRASS, 14, tex="metal"); [m.loft([[Vector((s * .118 + e, y, z)) for y, z in ((-.03, 1.20), (.03, 1.20), (.03, 1.40), (-.03, 1.40))] for e in (-.012, .012)], shade(BRASS, .9), tex="metal") for s in (-1, 1)]; slab(m, (0, 0, 1.205), (.26, .07, .03), shade(BRASS, .9), .006, tex="metal"); [m.ball((s * .140, 0, 1.36), .026, "#7a3030", (.7, 1, 1), 2, tex="grain") for s in (-1, 1)]
        M = m.xf((0, 0, 1.36), (63, 0, 0)); T = lambda prof, col, tex="metal", n=18: m.loft([[M @ Vector((cos(360 * i / n) * q, sin(360 * i / n) * q, z)) for i in range(n)] for q, z in prof], col, tex=tex)
        T([(.135, .78), (.150, .775), (.155, .70), (.128, .66), (.118, .64)], shade(BRASS, 1.1)); T([(.115, .65), (.115, .02), (.122, .01), (.122, -.03), (.092, -.04)], ["#6a2f3a", BRASS, BRASS, BRASS], "cloth"); T([(.090, -.03), (.088, -.34), (.096, -.35), (.096, -.38), (.066, -.39)], BRASS); T([(.064, -.38), (.062, -.60), (.076, -.62), (.080, -.66), (.050, -.67)], [shade(BRASS, 1.1), INK, INK, INK]); T([(.128, .762), (.004, .770)], "#7fb8d8", "flat"); [T([(.119, z), (.122, z + .008), (.119, z + .016)], BRASS) for z in (.20, .42)]
        m.loft([[M @ Vector((cos(60 * i) * .020, .158 + sin(60 * i) * .020, z)) for i in range(6)] for z in (-.12, .30)], BRASS, tex="metal"); [rod(m, [M @ Vector((0, .10, z)), M @ Vector((0, .15, z))], .010, BRASS, 5, "metal") for z in (-.02, .22)]
    def shards(m, k, seed):
        m.ao = .34; r = random.Random(seed); rock(m, (0, 0, .03 * k), .30 * k, "#6d8590", seed, (1.25, 1, .42), 10)
        for x, y, d, h, w in ((0, .02, (.02, .03, 1), .96, .120), (-.17, .06, (-.42, .10, 1), .60, .085), (.20, -.01, (.52, -.06, 1), .66, .088), (.06, -.17, (.18, -.62, 1), .40, .070), (-.11, -.14, (-.40, -.52, 1), .34, .060), (.10, .16, (.30, .55, 1), .46, .070), (-.27, -.04, (-.95, -.12, 1), .26, .045), (.31, .10, (.95, .30, 1), .30, .048)): ores.crystal(m, Vector((x * k, y * k, .02)), Vector(d).normalized(), h * k, w * k, mix(ICE, "#b8a8e0", r.uniform(0, .35)), 6, "#ecfdff")
        for j in range(7): a = r.uniform(0, 360); q = r.uniform(.36, .50) * k; ores.crystal(m, Vector((cos(a) * q, sin(a) * q * .8, .0)), Vector((cos(a) * r.uniform(.3, 1.4), sin(a), 1)).normalized(), r.uniform(.05, .13) * k, .022 * k, ICE, 5, "#ecfdff")
    add(lambda m: shards(m, 1.0, 5), "glass_shards"); add(lambda m: shards(m, 2.6, 9), "glass_shards_big")
    @add
    def glass_loot(m):
        """Somebody was going to come back for it."""
        m.ao = .44; c = "#4c5560"; R_ = "#8a2a2a"; slab(m, (0, 0, .30), (.92, .60, .52), c, .016, tex="metal"); slab(m, (0, 0, .045), (.96, .64, .07), shade(c, .7), .012, tex="metal")
        n = 9; m.loft([[Vector((x, -.30 * cos(180 * i / (n - 1)), .565 + .275 * sin(180 * i / (n - 1)))) for i in range(n)] for x in (-.46, .46)], shade(c, 1.12), tex="metal"); slab(m, (0, 0, .563), (.945, .625, .030), shade(c, .62), .006, tex="metal")
        for x in (-.30, .30): m.loft([[Vector((x + e, -(.325 - .006 * abs(e)) * cos(180 * i / (n - 1)), .565 + .300 * sin(180 * i / (n - 1)))) for i in range(n)] for e in (-.045, .045)], R_, tex="cloth"); slab(m, (x, 0, .30), (.09, .645, .53), R_, .008, tex="cloth"); [m.ball((x, -.330, z), .015, BRASS, (1, .6, 1), 1) for z in (.12, .30, .48)]; slab(m, (x, -.335, .565), (.11, .03, .075), BRASS, .006, tex="metal")
        plate(m, m.xf((0, -.305, .53)), [(-.10, -.12), (.10, -.12), (.115, .02), (.085, .10), (-.085, .10), (-.115, .02)], 0, .035, BRASS, "metal"); m.ball((0, -.342, .545), .022, INK, (1, .3, 1), 1, tex="flat"); m.box((0, -.341, .50), (.016, .006, .05), INK, tex="flat"); [m.ring((s * .475, 0, .40), .075, .013, FEL, 12, 5, (0, 90, 0), arc=.5, tex="metal") for s in (-1, 1)]; [m.ball((sx * .455, sy * .295, z), .030, BRASS, sub=1, tex="metal") for sx in (-1, 1) for sy in (-1, 1) for z in (.07, .55)]
    @add
    def glass_light_table(m):
        """You move the glass, and the light goes where it's told. Mostly."""
        m.ao = .46; W = dye("#5f4634", "grain"); slab(m, (0, 0, .045), (1.74, .84, .09), shade(W, .75), .016); slab(m, (0, 0, .42), (1.64, .74, .68), W, .012); [J.panel(m, x, -.371, .42, .46, .48, W) for x in (-.54, 0, .54)]; slab(m, (0, 0, .80), (1.76, .86, .07), shade(W, 1.12), .018); slab(m, (0, 0, .855), (1.86, .94, .055), shade(W, 1.3), .020); slab(m, (0, 0, .886), (1.44, .70, .014), "#171b30", .003, tex="flat")
        [m.box((x, y, .888), (.05, .74, .020), BRASS, tex="metal") if y == 0 else m.box((0, y, .888), (1.50, .05, .020), BRASS, tex="metal") for x, y in ((-.73, 0), (.73, 0), (0, -.35), (0, .35))]; G = [(-.52, -.18), (-.26, .16), (0, -.18), (.26, .16), (.52, -.18)]
        for k, (x, y) in enumerate(G + [(-.52, .16), (.02, .16), (.54, .14)]): M = m.xf((x, y, .898), (0, 0, 45 if k % 2 else -45)); m.lathe([(.055, .892), (.060, .898), (.050, .906)], BRASS, 12, (x, y, 0), tex="metal"); m.loft([[M @ Vector((a, b, z)) for a, b in ((-.085, -.010), (.085, -.010), (.085, .010), (-.085, .010))] for z in (0, .105)], "#c4f0fa", mat="flame", tex="flat")
        [rod(m, [(a[0], a[1], .945), (b[0], b[1], .945)], .006, "#fff0a0", 4, "flat") for a, b in zip(G, G[1:])]; m.lathe([(.075, .88), (.080, .89), (.060, .92), (.055, .98), (.066, 1.00), (.030, 1.01)], BRASS, 12, (.80, -.33, 0), tex="metal"); m.ball((.80, -.33, 1.015), .030, "#fff0a0", mat="flame")
    @add
    def glass_musicbox(m):
        """It plays the first half of something."""
        m.ao = .44; W = dye("#6d4630", "grain"); V = "#7a2a3a"; slab(m, (0, 0, .045), (.84, .64, .09), shade(W, .75), .018); slab(m, (0, 0, .37), (.76, .56, .58), W, .012); J.panel(m, 0, -.281, .37, .56, .40, W); slab(m, (0, 0, .69), (.82, .62, .06), shade(W, 1.2), .016)
        [slab(m, c, s, W, .008) for c, s in (((0, -.275, .765), (.76, .035, .11)), ((0, .275, .765), (.76, .035, .11)), ((-.36, 0, .765), (.035, .55, .11)), ((.36, 0, .765), (.035, .55, .11)))]; J.cushion(m, (0, 0, .765), (.68, .52, .09), dye(V, "cloth"))
        M = m.xf((0, .285, .82), (-14, 0, 0)); m.loft([[M @ Vector((x, y, z)) for x, z in ((-.38, 0), (.38, 0), (.38, .40), (.30, .46), (-.30, .46), (-.38, .40))] for y in (.030, -.012)], W, tex="grain"); flat(m, M @ m.xf((0, -.0135, 0)), [(-.33, .04), (.33, .04), (.33, .385), (.275, .42), (-.275, .42), (-.33, .385)], dye(V, "cloth"), "cloth"); m.ring(tuple(M @ Vector((0, -.018, .235))), .125, .010, BRASS, 20, 5, (76, 0, 0), tex="metal"); m._add([M @ Vector((.120 * cos(15 * i), -.017, .235 + .120 * sin(15 * i))) for i in range(24)], [tuple(range(24))], "#cfe4ea", tex="flat")
        m.lathe([(.15, .80), (.16, .81), (.155, .83), (.10, .845)], BRASS, 18, tex="metal"); Pk = dye("#e8a0a8", "cloth"); m.lathe([(.028, .855), (.030, .92), (.135, .935), (.120, .955), (.040, .985), (.034, 1.03), (.046, 1.07), (.020, 1.095)], [Pk, Pk, "#f6d0d4", Pk, Pk, Pk, "#f0d0b0"], 16, tex="cloth"); m.ball((0, 0, 1.125), .036, "#f0d0b0", sub=2, tex="flat"); m.ball((0, .012, 1.140), .035, "#6a4030", (1, .9, .9), 2, tex="flat"); m.ball((0, .02, 1.180), .017, "#6a4030", sub=1, tex="flat"); [rod(m, bend([(s * .040, 0, 1.065), (s * .090, -.02, 1.11), (s * .030, -.01, 1.225)], 3), .009, "#f0d0b0", 5, "flat") for s in (-1, 1)]
        rod(m, [(.38, 0, .42), (.45, 0, .42)], .016, BRASS, 7, "metal"); beam(m, (.455, 0, .42), (.455, -.09, .52), .012, .014, BRASS, "metal", Vector((1, 0, 0))); rod(m, [(.45, -.09, .52), (.53, -.09, .52)], .018, "#efe6d0", 8, "flat")
    @add
    def glass_ruin_a(m):
        """Somebody's front room. The view's better now."""
        m.ao = .52; A = "#d6bc8c"; r = random.Random(3); T = {-4: 6, -3: 6, -2: 7, -1: 7, 0: 5, 1: 4, 2: 3, 3: 2}
        for i, top in T.items():
            for k in range(top):
                if k in (4, 5) and i in (-2, -1) and k == 4 or (k == 3 and i in (-2, -1)): continue
                off = .25 if k % 2 else 0; x = (i + .5) * .5 + (off - .125); J.stone(m, (x, r.uniform(-.012, .012), .157 + .314 * k), (.490, .34 + r.uniform(-.02, .02), .306), shade(A, r.uniform(.86, 1.10)), i * 20 + k + 100, .045)
        slab(m, (-.62, 0, 1.92 - .02), (1.24, .42, .11), "#7a5a3c", .016); slab(m, (-.62, -.03, .90), (1.06, .46, .07), shade(A, 1.14), .014, tex="rock")
        for x, y, q in ((1.42, -.40, .17), (1.78, -.34, .13), (1.10, -.36, .12), (1.62, -.60, .10), (.72, -.34, .09)): J.stone(m, (x, y, q * .62), (q * 2.1, q * 1.5, q * 1.25), shade(A, r.uniform(.9, 1.1)), int(x * 50), .05)
        [ores.crystal(m, Vector(p), Vector(d).normalized(), h, w, ICE, 6, "#ecfdff") for p, d, h, w in (((-.30, -.02, .93), (.2, -.2, 1), .40, .060), ((-.20, -.04, .93), (.7, -.2, 1), .26, .045), ((1.86, .02, .3), (.5, -.1, 1), .50, .070), ((1.98, -.06, .1), (.9, -.3, 1), .34, .050))]; m.ball((-1.2, -.24, .02), .42, dye("#d8c08a", "dirt"), (1.5, .6, .26), 2, .08, tex="dirt")

    # ------------------------------------------------ doors, and ways in
    @add
    def hall_door(m):
        """Oak, iron, and a long history of being knocked on by people with axes."""
        m.ao = .46; W = dye("#5a3a26", "grain"); B = dye("#3f5468", "grain"); planks(m, m.xf((0, .37, 0)), -.84, .84, .02, 2.62, 7, B, .12, 3)
        for s in (-1, 1):
            m.loft([[Vector((s * .97 + x * .135, .34 + y * .19, z)) for x, y in SQ] for z in (0, 2.78)], W, tex="grain"); slab(m, (s * .97, .34, .11), (.36, .46, .22), DSTONE, .020, tex="rock"); q = [Vector((s * .97 + .055 * math.sin(k * .9) * s, .142, .36 + .115 * k)) for k in range(20)]; rod(m, q, .024, "#c89a5a", 6); rod(m, [Vector((s * .97 - .055 * math.sin(k * .9) * s, .146, .36 + .115 * k)) for k in range(20)], .024, "#8a5a34", 6)
        m.loft([[Vector((x, .34 + y, 2.80 + z)) for y, z in ((-.21, -.13), (.21, -.13), (.21, .13), (-.21, .13))] for x in (-1.16, 1.16)], W, tex="grain"); [m.lathe([(.14, 0), (.15, .02), (.09, .08), (.02, .10)], "#c89a5a", 10, (s * 1.14, .34, 2.80), (0, 90 * s, 0), tex="grain") for s in (-1, 1)]
        plate(m, m.xf((0, .32, 2.93)), [(-.62, 0), (.62, 0), (.40, .14), (.16, .20), (0, .37), (-.16, .20), (-.40, .14)], -.05, .10, shade(W, 1.15), "grain"); m._add([Vector((.095 * (1 if i % 2 == 0 else .45) * sin(22.5 * i), .212, 3.06 + .095 * (1 if i % 2 == 0 else .45) * cos(22.5 * i))) for i in range(16)] + [Vector((0, .185, 3.06))], [((i + 1) % 16, i, 16) for i in range(16)], GOLD, tex="metal")
        for z in (.52, 2.08): plate(m, m.xf((0, .308, z)), [(-.80, -.055), (.42, -.055), (.60, -.10), (.55, 0), (.60, .10), (.42, .055), (-.80, .055)], 0, .022, FE, "metal"); [hatch(m, x, .286, z, .026) for x in (-.70, -.42, -.14, .14, .38)]
        m.lathe([(.095, 0), (.10, .015), (.07, .03)], FE, 14, (.36, .306, 1.30), (90, 0, 0), tex="metal"); m.ring((.36, .262, 1.19), .125, .021, GOLD, 18, 7, (82, 0, 0), tex="metal"); slab(m, (0, .16, .02), (1.70, .34, .05), DSTONE, .012, tex="rock")
    BL = "#33303a"
    @add
    def hall_gate(m):
        """CLOSED, it says. It doesn't say who by."""
        m.ao = .44; W = dye("#6a4430", "grain"); W2 = dye(BL, "grain"); slab(m, (0, 0, 2.415), (2.08, .22, .17), W, .022); slab(m, (0, 0, 2.52), (2.14, .26, .05), shade(W, 1.2), .016)
        for s in (-1, 1): slab(m, (s * .485, 0, 1.19), (.945, .10, 2.26), W2, .010); [J.panel(m, s * .485, -.052, z, .70, h, W2, shade(BL, 1.35)) for z, h in ((.50, .56), (1.17, .52), (1.88, .70))]; m.ball((s * .100, -.115, 1.16), .042, GOLD, sub=2, tex="metal"); m.lathe([(.050, 0), (.052, .012), (.025, .020), (.018, .055)], GOLD, 12, (s * .100, -.050, 1.16), (90, 0, 0), tex="metal"); slab(m, (s * .485, -.056, .13), (.86, .018, .13), GOLD, .004, tex="metal")
        M = m.xf((.485, -.098, 1.90), (0, 5, 0)); plate(m, M, [(-.20, -.13), (.20, -.13), (.20, .13), (-.20, .13)], 0, .012, PAPER, "flat"); writing(m, M @ m.xf((0, -.0135, .035)), .28, (1.0,), "#c23b3b", h=.026); writing(m, M @ m.xf((0, -.0135, -.055)), .28, (.9, .6), "#4a3a30", .05, .008); rod(m, [M @ Vector((-.15, -.006, .13)), M @ Vector((0, .012, .27)), M @ Vector((.15, -.006, .13))], .006, "#c8b07a", 4, "cloth"); m.ball(tuple(M @ Vector((0, .0, .27))), .013, FE, sub=1)
    @add
    def hall_chimney(m):
        """The snow's twelve feet deep. The chimney is thirteen."""
        m.ao = .50; r = random.Random(7); C = "#77747a"
        for k in range(5):
            for i in range(8): a = 45 * i + 22 * (k % 2); q = .50 - .02 * k; M = (q * cos(a), .55 + q * sin(a), .10 + .225 * k); rock(m, M, .215, shade(C, r.uniform(.82, 1.14)), k * 10 + i, (1, 1, .62), 9)
        m.cyl((0, .55, 1.06), .34, .34, .04, "#120f12", 14, tex="flat"); m.lathe([(.62, 1.12), (.66, 1.16), (.60, 1.24), (.44, 1.27), (.36, 1.22), (.34, 1.10)], SNOW, 18, (0, .55, 0), tex="snow")
        m.loft([oval((x, y, z), a, b, 22, 2.4) for x, y, z, a, b in ((0, .52, -.62, 1.02, 1.20), (0, .52, -.05, .98, 1.12), (.02, .54, .14, .84, .92), (.02, .56, .22, .62, .66))], SNOW, tex="snow"); [m.ball((x, y, z), q, SNOW, (1.2, 1, .5), 2, .06, tex="snow") for x, y, z, q in ((-.62, .10, .12, .26), (.66, .24, .10, .30), (.42, 1.10, .12, .32), (-.52, 1.02, .14, .28))]
        for s in (-1, 1): rod(m, [(s * .27, -.62, -.30), (s * .27, .02, 1.30)], .034, DWOOD, 7, "bark")
        for k in range(5): t = (k + .8) / 5.2; rod(m, [(-.32, -.62 + .64 * t, -.30 + 1.6 * t), (.32, -.62 + .64 * t, -.30 + 1.6 * t)], .026, WOOD, 7)
    old_prop = P["mine_prop"]
    @add
    def tunnel_mouth(m):
        """Canary first."""
        old_prop(m); m.ao = .46; rod(m, [(1.10, -.10, 1.90), (1.10, -.20, 1.86)], .012, FE, 5, "metal"); [m.ring((1.10, -.18, 1.82 - .052 * k), .024, .006, FE, 8, 4, (90, 0, 90 * (k % 2)), tex="metal") for k in range(4)]; m.lathe([(.02, 1.62), (.05, 1.60), (.12, 1.54), (.12, 1.525)], FE, 10, (1.10, -.18, 0), tex="metal"); m.cyl((1.10, -.18, 1.33), .078, .088, .195, "#ffd87a", 10, base=True, mat="glow"); m.lathe([(.06, 1.27), (.105, 1.285), (.112, 1.33), (.09, 1.335)], FE, 10, (1.10, -.18, 0), tex="metal"); [rod(m, [(1.10 + .102 * cos(a), -.18 + .102 * sin(a), 1.32), (1.10 + .106 * cos(a), -.18 + .106 * sin(a), 1.54)], .007, FE, 4, "metal") for a in (45, 135, 225, 315)]
        M = m.xf((-.05, -.165, 2.40), (0, -2, 0)); plate(m, M, [(-.42, -.14), (.40, -.15), (.42, .14), (-.40, .15)], 0, .024, "#e8dcc0", "grain"); writing(m, M @ m.xf((0, -.026, 0)), .62, (1.0, .72), "#a83a2a", .115, .026); [hatch(m, *(M @ Vector((x, -.024, 0))), .016) for x in (-.37, .37)]
    @add
    def framed_threat(m):
        """TRESPASSERS WILL BE THOUGHT LESS OF. It's been framed, because people kept asking for a copy."""
        m.ao = .38; m.loft([[Vector((x * w, y * w, z)) for x, y in SQ] for w, z in ((.050, 0), (.045, 1.10))], DWOOD, tex="grain"); rock(m, (.05, -.03, .04), .10, "#8a867c", 5); rock(m, (-.07, .02, .03), .08, "#78746a", 6); M = m.xf((0, -.050, 1.42), (-3, 1.5, 0)); W = dye("#c8a03c", "metal")
        plate(m, M, [(-.42, -.33), (.42, -.33), (.42, .33), (-.42, .33)], -.02, .010, "#5a4030", "grain"); flat(m, M @ m.xf((0, -.0125, 0)), [(-.375, -.285), (.375, -.285), (.375, .285), (-.375, .285)], "#f4eedc")
        for a, w, h in ((0, .46, .36), (90, .36, .46), (180, .46, .36), (270, .36, .46)): Q = M @ m.xf((0, 0, 0), (0, a, 0)); m.loft([[Q @ Vector((s * (w - e), -y, h - e)) for e, y in ((0, .0), (0, .040), (.035, .052), (.080, .022), (.080, .0))] for s in (-1, 1)], lambda k, i: shade(W, (1, 1.15, .85, .7, .6)[i % 5]), tex="metal")
        writing(m, M @ m.xf((-.0, -.0145, .185)), .60, (1.0,), "#8a2a2a", h=.030); writing(m, M @ m.xf((0, -.0145, -.01)), .60, (.96, 1.0, .88, .52), "#4a3a30", .075, .012); m.lathe([(.045, 0), (.050, .006), (.030, .014)], "#b03030", 12, tuple(M @ Vector((.23, -.014, -.205))), (90, 0, 0), tex="flat")
    @add
    def snow_drift(m):
        r = random.Random(4); m.ao = .30; n = 26; rows = []
        for q, z in ((1.0, -.20), (.97, .02), (.86, .12), (.68, .22), (.46, .30), (.22, .345), (.02, .355)): rows.append([Vector((cos(360 * i / n) * q * (.98 + .10 * math.sin(i * .9) + .05 * math.sin(i * 2.3)) + .10 * (1 - q), sin(360 * i / n) * q * (.68 + .06 * math.sin(i * 1.4 + 1)) - .16 * (1 - q), z + .022 * math.sin(i * 1.1 + q * 7) * (z > .05))) for i in range(n)])
        m.loft(rows, lambda k, i: shade(SNOW, (1.0, .985, 1.0)[(i + k) % 3]), tex="snow"); [m.ball((x, y, z), q, SNOW, (1.3, 1, .5), 2, .06, tex="snow") for x, y, z, q in ((.72, .34, .05, .24), (-.78, -.24, .03, .20), (.34, -.52, .03, .18))]; [rod(m, bend([(x, y, .10), (x + d, y - .02, .34), (x + d * 2.6, y - .04, .46)], 2), .007, "#8a7a5a", 4, "grain") for x, y, d in ((-.52, .22, -.04), (-.47, .26, .03), (-.55, .28, .01))]

    # ------------------------------------------------ cloth, paper, and things to ring
    FLAG = ("#c8483c", "#ecc34a", "#4a8a5a", "#3f5f9a", "#f0e8d8", "#c8483c", "#ecc34a", "#4a8a5a", "#3f5f9a")
    @add
    def flag_line(m):
        """Left over from something. Nobody can remember what, and nobody wants to be the one to take them down."""
        m.ao = .34
        for s in (-1, 1): rod(m, bend([(s * 1.90, 0, 0), (s * 1.915, .01, 1.1), (s * 1.89, 0, 2.18)], 2), .036, dye("#7d6248", "bark"), 7, "bark"); m.ring((s * 1.89, 0, 2.09), .046, .010, "#c8b07a", 9, 4, tex="cloth"); m.ball((s * 1.89, 0, 2.20), .045, GOLD, sub=1, tex="metal")
        Z = lambda x: 2.09 - .44 * (1 - (x / 1.89) ** 2); rod(m, [(x, 0, Z(x)) for x in [-1.89 + .315 * k for k in range(13)]], .008, "#c8b07a", 4, "cloth")
        for k in range(9):
            x = -1.54 + .385 * k; w = .125; c = dye(FLAG[k], "cloth"); rows = []
            for j in range(5): t = j / 4; ww = w * (1 - .16 * t); rows.append([(x + ww * u + .03 * t, .045 * math.sin(t * 3 + k * 1.3 + u) * t - .004, Z(x + w * u) * (1 - t) + (Z(x) - .335) * t + (.055 * (1 - abs(u)) if j == 4 else 0)) for u in (-1, -.33, .33, 1)])
            sheet(m, rows, None, lambda j, i, c=c: c if j != 1 else shade(c, 1.35))
    @add
    def sands_flag(m):
        """Which way the wind's going, and that somebody's in."""
        m.ao = .34; rod(m, [(0, 0, 0), (.008, 0, 1.5), (0, 0, 3.0)], [.042, .036, .028], dye("#8a6a48", "bark"), 8, "bark"); m.lathe([(.034, 2.98), (.050, 3.01), (.030, 3.05), (.012, 3.09), (.003, 3.14)], GOLD, 10, tex="metal"); rock(m, (.05, -.04, .03), .11, "#c8a878", 7); rock(m, (-.08, .02, .02), .08, "#b89868", 8); [m.ring((0, 0, z), .045, .010, "#c8b07a", 8, 4, tex="cloth") for z in (1.86, 1.89)]
        for z, l, c, d in ((2.92, .78, "#e0a030", "#f4e0a8"), (2.46, .68, "#b8344a", "#f4d8c8"), (2.06, .58, "#2f8a8a", "#d8f0e8")): n = 7; sheet(m, [[(.030 + l * i / n, .075 * math.sin(i * 1.05 + z * 3) * i / n, z - .07 * i / n * 1.2 - .30 * (1 - i / n) * v - .02 * i / n) for i in range(n + 1)] for v in (0, .5, 1)], None, lambda k, i, c=c, d=d: dye(d if i in (4,) else c, "cloth"))
    @add
    def towels(m):
        """TAKE ONE. They've been counted."""
        m.ao = .46; slab(m, (0, 0, .055), (.92, .62, .11), dye("#5a3a28", "grain"), .016); C = ("#f2efe6", "#f0dcd0", "#f2efe6", "#d6e4ee", "#f2efe6"); r = random.Random(3)
        for sx in (-1, 1):
            for k in range(5):
                z = .165 + .104 * k; dx, dy, a = r.uniform(-.012, .012), r.uniform(-.014, .014), r.uniform(-4, 4); M = m.xf((sx * .215 + dx, dy, z), (0, 0, a)); c = dye(C[(k + (sx > 0) * 2) % 5], "cloth")
                for e in (-.026, .026): m.loft([[M @ Vector((x, -.235 + y, e + zz)) for y, zz in ((0, -.018), (-.020, 0), (0, .018), (.46, .022), (.475, 0), (.46, -.022))] for x in (-.190, -.186, .186, .190)], lambda k_, i, c=c: c if k_ != 0 and k_ != 2 else shade(c, .93), tex="cloth")
                [m._add([M @ Vector((x, y, .0485)) for x, y in ((q, -.23), (q + .022, -.23), (q + .022, .22), (q, .22))], [(0, 1, 2, 3)], "#c8584a" if (k + sx) % 3 == 0 else "#5a86a8", tex="flat") for q in (-.150, .128)]
    @add
    def diary(m):
        """It says PRIVATE. It's on a stand, open, by a chair, with a pen."""
        m.ao = .42; W = dye("#6a4630", "grain"); m.lathe([(.20, 0), (.21, .015), (.19, .04), (.09, .06), (.055, .10), (.070, .17), (.045, .24), (.060, .33), (.10, .38)], W, 14, tex="grain"); M = m.xf((0, 0, .415), (13, 0, 0)); L = lambda x, y, z: M @ Vector((x, y, z)); m.loft([[L(x * .300, y * .215, z) for x, y in SQ] for z in (-.016, .016)], W, tex="grain"); m.loft([[L(x * .290, -.212 + y * .012, z) for x, y in SQ] for z in (.010, .040)], shade(W, 1.2), tex="grain")
        m.loft([[L(x * .205, .010 + y * .150, z) for x, y in SQ] for z in (.017, .026)], "#7a2f3a", tex="cloth")
        for s in (-1, 1): X = [0, .03, .08, .14, .195]; H = [.030, .060, .062, .052, .040]; m.loft([[L(s * x, -.130 + .282 * v, h) for x, h in zip(X, H)] + [L(s * .195, -.130 + .282 * v, .028), L(0, -.130 + .282 * v, .027)] for v in ((0, 1) if s > 0 else (1, 0))], PAPER, tex="flat"); [m._add([L(s * a, y, h) for a, y, h in ((.035, q, .0635), (.035, q + .007, .0635), (.140 - .03 * (k % 3 == 2), q + .007, .0545), (.140 - .03 * (k % 3 == 2), q, .0545))], [(0, 1, 2, 3) if s < 0 else (3, 2, 1, 0)], "#5a4a70", tex="flat") for k in range(7) for q in (.110 - .034 * k,)]
        m.loft([[L(-.012 + .024 * u, y, z) for u in (0, 1)] + [L(.012 - .024 * u, y, z - .002) for u in (0, 1)] for y, z in ((.150, .040), (.0, .066), (-.140, .056), (-.200, .020))], "#b8344a", tex="cloth"); rod(m, [L(.235, .14, .024), L(.250, -.06, .024)], .007, INK, 6, "flat"); m.lathe([(.030, 0), (.032, .030), (.016, .038), (.018, .046)], "#2a2f4a", 10, tuple(L(.250, .165, .016)), tex="flat")
    @add
    def boot_scraper(m):
        """A stone bar with a dip in it. The dip is people."""
        m.ao = .46; J.stone(m, (0, 0, .065), (1.88, .88, .13), "#8a857c", 6, .04); [m.ball((x, y, .125), .13, "#4a3a2c", (1.2, .8, .22), 2, .10, tex="dirt") for x, y in ((-.34, -.22), (.30, -.28), (.52, .16), (-.62, .20))]
        for s in (-1, 1): m.loft([[Vector((s * .82 + x * w, y * w * 1.1, z)) for x, y in SQ] for w, z in ((.085, .12), (.080, .30), (.10, .32), (.10, .36), (.05, .40))], "#a49e92", tex="rock"); m.ball((s * .82, 0, .405), .055, "#a49e92", sub=2, tex="rock")
        m.loft([[Vector((x, y, z - .035 * (1 - (x / .80) ** 2))) for y, z in ((-.020, .165), (.020, .165), (.006, .345), (-.006, .345))] for x in (-.76, -.38, 0, .38, .76)], FEL, tex="metal"); [m.ball((x, -.012, .29), q, "#5a4632", (1.4, .6, .7), 1, .2, tex="dirt") for x, q in ((-.30, .050), (.10, .040), (.42, .055))]; slab(m, (-.66, -.30, .150), (.26, .10, .035), "#7a5a3c", .008, (0, 0, 24)); [m.box((-.66 + .035 * k, -.30 + .0155 * k, .180), (.020, .070, .040), "#d8c088", (0, 0, 24), tex="straw") for k in range(-3, 4)]
    @add
    def tree_swing(m):
        """It has held everybody so far."""
        m.ao = .44; B = dye("#6d5540", "bark"); q = bend([(0, 0, -.02), (.03, .02, 1.0), (-.03, .02, 2.0), (.02, 0, 3.0)], 3); rod(m, q, [.13 - .006 * k for k in range(len(q))], B, 10, "bark"); [rod(m, [(0, 0, .22), (cos(a) * .30, sin(a) * .30, -.04)], [.07, .02], B, 6, "bark") for a in (20, 140, 255)]
        L = bend([(-.50, .34, 2.72), (0, 0, 2.86), (.10, -.44, 2.92), (.30, -.92, 2.86)], 3); rod(m, L, [.045 + .055 * math.sin(math.pi * (k + 1) / (len(L) + 1)) for k in range(len(L))], B, 8, "bark"); V = "#5f8f3a"; v = bend([(.20, -.70, 2.90), (.17, -.68, 2.1), (.23, -.70, 1.2), (.20, -.70, .30)], 4); rod(m, v, .024, V, 7, "bark"); [m.ring((.20, -.70, 2.90 - .02 * k), .098, .020, V, 12, 5, (90, 0, 24 + 6 * k), tex="bark") for k in range(3)]
        for k in range(9): t = v[2 + k]; a = 137 * k; e = Vector((cos(a), sin(a), -.35)) * .13; s = Vector((-sin(a), cos(a), 0)) * .042; p = Vector(t); m._add([p, p + e * .5 + s, p + e, p + e * .5 - s], [(0, 1, 2, 3), (3, 2, 1, 0)], shade(V, 1.15 + .15 * (k % 2)), tex="flat")
        m.ring((.20, -.70, .22), .115, .026, "#c8b07a", 16, 7, (90, 0, 20), tex="cloth"); m.lathe([(.034, .33), (.046, .36), (.044, .41), (.030, .44)], "#c8b07a", 9, (.20, -.70, 0), tex="cloth"); [m.ball((x, y, z), .16, "#5f8f3a", (1.2, 1, .55), 1, .16, tex="grass") for x, y, z in ((-.02, .06, 3.0), (-.36, .24, 2.80), (.05, -.16, 2.98))]
    @add
    def handbells(m):
        """Four notes. Everybody knows the tune, and nobody will admit to it."""
        m.ao = .42; W = dye("#6a4630", "grain")
        for s in (-1, 1): m.lathe([(.055, 0), (.060, .02), (.040, .05), (.034, .30), (.044, .33), (.034, .36), (.030, 1.10), (.042, 1.14)], W, 10, (s * .69, 0, 0), tex="grain"); beam(m, (s * .69, -.18, .025), (s * .69, .18, .025), .040, .022, W); m.ball((s * .69, 0, 1.285), .036, GOLD, sub=2, tex="metal")
        slab(m, (0, 0, 1.19), (1.50, .10, .085), W, .018); slab(m, (0, 0, .33), (1.36, .045, .045), W, .008)
        for k, (x, q) in enumerate(((-.47, .72), (-.18, .86), (.14, 1.02), (.48, 1.20))): z = 1.145; rod(m, [(x, 0, z), (x, 0, z - .07)], .013, "#7a2f3a", 6, "cloth"); m.lathe([(.020 * q, -.06), (.040 * q, -.075), (.060 * q, -.12), (.070 * q, -.22), (.100 * q, -.285), (.108 * q, -.30), (.095 * q, -.30), (.060 * q, -.20)], [BRASS, GOLD, GOLD, GOLD, BRASS, INK, INK], 16, (x, 0, z), tex="metal"); m.ball((x, 0, z - .295 - .008 * q), .024 * q, FE, sub=1)
        rod(m, [(.60, -.10, .36), (.38, -.13, .36)], .014, WOOD, 6); m.ball((.37, -.132, .36), .036, "#b8344a", sub=2, tex="cloth")
    @add
    def mo_sign(m):
        """MOTH MARKET. OPEN DARK TO LIGHT."""
        m.ao = .38; m.loft([[Vector((x * w, y * w, z)) for x, y in SQ] for w, z in ((.050, 0), (.042, 1.02))], dye("#33283a", "grain"), tex="grain"); M = m.xf((0, -.045, 1.22), (0, -3, 0)); q = [(-.54, -.20), (.54, -.20), (.56, .10), (.30, .22), (0, .27), (-.30, .22), (-.56, .10)]; plate(m, M, q, -.02, .022, dye("#7a5038", "grain"), "grain"); plate(m, M, [(x * .91, z * .86) for x, z in q], .02, .027, "#2a2348", "flat")
        writing(m, M @ m.xf((0, -.0285, -.045)), .74, (1.0, .62), "#ecc870", .105, .021)
        for s in (-1, 1): [flat(m, M @ m.xf((0, -.0300, .135)), p, c) for p, c in (([(0, .01), (s * .085, .060), (s * .100, .015), (s * .045, -.012)][::s], "#f4e6c0"), ([(0, -.004), (s * .050, -.018), (s * .056, -.050), (s * .012, -.040)][::s], "#e0c890"))]
        m.ball((0, -.052, 1.355), .012, "#8a6a4a", (.7, .6, 2.6), 1, tex="flat"); rod(m, [(.50, -.05, 1.12), (.50, -.05, 1.05)], .006, FE, 4, "metal"); m.lathe([(.012, 1.05), (.045, 1.03), (.048, .92), (.02, .90)], "#ffe0a0", 9, (.50, -.05, 0), tex="flat")
    # ------------------------------------------------ in heaps
    @add
    def sand_heap(m):
        """For filling buckets. It fills boots without being asked."""
        m.ao = .42; S = dye("#dcc48e", "dirt"); n = 24; m.loft([[Vector((cos(360 * i / n) * q * (1 + .06 * math.sin(i * 1.1 + z * 6)), sin(360 * i / n) * q * (1 + .05 * math.sin(i * 1.7)), z)) for i in range(n)] for q, z in ((.60, -.03), (.56, .06), (.42, .24), (.25, .40), (.10, .50), (.02, .525))], lambda k, i: shade(S, 1.04 - .02 * k), tex="dirt"); [m.ball((x, y, .02), q, S, (1.4, 1, .4), 1, .12, tex="dirt") for x, y, q in ((.46, -.36, .10), (-.44, -.34, .08), (-.52, .22, .09))]
        a, b = Vector((.10, -.06, .36)), Vector((.33, -.12, 1.10)); rod(m, [a, b], .021, WOOD, 7); d = (b - a).normalized(); beam(m, b - Vector((.085, 0, 0)), b + Vector((.085, 0, 0)), .020, .020, WOOD, up=Vector((0, 0, 1))); s = Vector((0, 1, 0)); u = d.cross(s); m.loft([[a + d * h + s * w * i + u * .008 * j for i, j in SQ] for h, w in ((-.20, .03), (-.14, .085), (.05, .090), (.07, .03))], FEL, tex="metal"); m.lathe([(.10, 0), (.115, .012), (.125, .16), (.13, .17), (.115, .17), (.10, .03)], "#7a8a94", 14, (-.36, -.40, .0), (0, -8, 0), tex="metal")
    @add
    def sands_haystack(m):
        """There is no needle. Somebody has looked."""
        m.ao = .46; H = "#d8b050"; r = random.Random(6); n = 22; m.loft([[Vector((cos(360 * i / n) * q * (1 + .05 * math.sin(i * 2.1 + z * 9)), sin(360 * i / n) * q * (1 + .05 * math.sin(i * 1.3 + z * 7)), z)) for i in range(n)] for q, z in ((.56, 0), (.61, .10), (.60, .28), (.53, .46), (.40, .62), (.22, .75), (.03, .82))], lambda k, i: shade(H, (1.02, .95, .99, 1.05, .97)[i % 5]), tex="straw")
        for k in range(120): a = r.uniform(0, 360); z = r.uniform(.03, .74); q = .60 * (1 - max(0, z - .25) * 1.05); p = Vector((cos(a) * q, sin(a) * q, z)); e = Vector((cos(a) * r.uniform(.05, .11), sin(a) * r.uniform(.05, .11), r.uniform(-.09, .05))); s = Vector((-sin(a), cos(a), 0)) * .009; m._add([p + s, p - s, p + e], [(0, 1, 2), (2, 1, 0)], shade(H, r.uniform(.9, 1.25)), tex="flat")
        rod(m, [(.16, -.52, .52), (.50, -.66, .02)][::-1] + [(.02, -.44, .72)], .018, WOOD, 6); [rod(m, bend([(.02, -.44, .72), (.02 + o - .02, -.40, .80), (-.05 + o * 1.2, -.37, .92)], 2), .008, FEL, 5, "metal") for o in (-.05, 0, .05)]
    @add
    def washed_up(m):
        """A crate, a ball and a bottle. The sea's having a clear-out."""
        m.ao = .44; M = m.xf((-.02, .06, .15), (14, -10, 18)); r = random.Random(2)
        for i in range(4): x = -.255 + .17 * i; m.loft([[M @ Vector((x + sx * .080, sy * .20, z)) for sx, sy in SQ] for z in (-.17, .17)], shade(WOOD, r.uniform(.84, 1.12)), tex="grain")
        for z in (-.125, .125): m.loft([[M @ Vector((sx * .345, sy * .215, z + e)) for sx, sy in SQ] for e in (-.030, .030)], shade(DWOOD, 1.1), tex="grain")
        N = M @ m.xf((0, -.217, 0)); flat(m, N, [(-.09, -.05), (.09, -.05), (.09, .05), (-.09, .05)], "#e8dcc0"); writing(m, N @ m.xf((0, -.002, 0)), .13, (1, .6), "#a83a2a", .035, .008); m.ball((-.40, -.24, .10), .10, "#d8584a", sub=3, tex="flat"); m.ring((-.40, -.24, .10), .099, .014, "#f4efe2", 18, 5, (24, 20, 0), tex="flat"); m.lathe([(.045, 0), (.050, .01), (.050, .12), (.018, .16), (.017, .20), (.022, .205)], "#4f9a7a", 12, (.24, -.32, .045), (82, 0, -52), tex="flat"); m.cyl((.405, -.195, .076), .013, .013, .04, "#b08a5a", 7, (82, 0, -52), tex="grain"); beam(m, (.10, .34, .03), (.62, .06, .05), .050, .015, shade(WOOD, .8), up=Vector((0, 0, 1)))
        for k in range(5): a = -60 + 28 * k; rod(m, bend([(-.18, -.22, .02), (-.18 + .16 * cos(a), -.26 + .12 * sin(a), .035), (-.18 + .30 * cos(a + 14), -.26 + .22 * sin(a + 14), .015)], 2), .013, "#5a7a3a", 5, "grass")
    @add
    def sands_rugs(m):
        """Rolled, so that you have to ask."""
        m.ao = .44; C = (("#b8344a", "#ecd8a0"), ("#3a4a8a", "#e8c860"), ("#d89a30", "#7a2a3a"), ("#2f8a8a", "#f0e4c8"), ("#7a3468", "#e8c860"), ("#c84a3a", "#f0e4c8")); P_ = ((-.27, .125), (0, .125), (.27, .125), (-.135, .355), (.135, .355), (0, .585))
        for k, (x, z) in enumerate(P_):
            c, d = C[k]; q = .122; dy = (.02, -.03, .01, -.02, .03, 0)[k]; n = 16; m.loft([[Vector((x + q * w * cos(360 * i / n), y + dy, z + q * w * sin(360 * i / n))) for i in range(n)] for y, w in ((-.60, .97), (-.59, 1), (-.47, 1), (-.42, 1), (-.10, 1), (-.04, 1.03), (.04, 1.03), (.10, 1), (.42, 1), (.47, 1), (.59, 1), (.60, .97))], [dye(v, "cloth") for v in (c, c, d, c, c, "#c8b07a", c, c, d, c, c)], tex="cloth")
            sp = [Vector((x + q * .92 * (1 - t / 26) * cos(40 * t), -.602 + dy, z + q * .92 * (1 - t / 26) * sin(40 * t))) for t in range(25)]; [m._add([a, b, b + (Vector((x, b.y, z)) - b).normalized() * .012, a + (Vector((x, a.y, z)) - a).normalized() * .012], [(0, 1, 2, 3), (3, 2, 1, 0)], shade(d, .9), tex="flat") for a, b in zip(sp, sp[1:])]; [rod(m, [(x + q * .9 * cos(a), .60 + dy, z + q * .9 * sin(a)), (x + q * .95 * cos(a), .645 + dy, z + q * .95 * sin(a) - .012)], .006, d, 3, "cloth") for a in range(0, 360, 45)]
        slab(m, (0, 0, .008), (.84, 1.24, .016), DWOOD, .003)
    @add
    def cave_mushrooms(m):
        """Not for eating. Not twice."""
        m.ao = .42; r = random.Random(5); C = "#7a4ab0"
        def cap(x, y, h, q, lean):
            s = bend([(x, y, -.02), (x + lean * .3, y, h * .5), (x + lean, y - .01, h)], 2); rod(m, s, [q * (.34 - .05 * k / (len(s) - 1)) for k in range(len(s))], "#d8ccdc", 9, "flat"); m.lathe([(q * .30, -.01), (q * .92, -.035), (q, -.015), (q * .92, .05 * q / .2), (q * .66, .115 * q / .2), (q * .30, .155 * q / .2), (.004, .168 * q / .2)], ["#c8b0dc", C, C, shade(C, 1.12), shade(C, 1.2), shade(C, 1.25)], 14, (x + lean, y - .01, h), (4, lean * 90, 0), tex="flat")
            for k in range(6): a = r.uniform(200, 340); t = r.uniform(.45, .85); m.ball((x + lean + q * t * cos(a), y - .01 + q * t * sin(a), h + (.158 - .115 * t * t) * q / .2), q * r.uniform(.07, .12), "#e8d8f8", (1, 1, .5), 1, tex="flat")
        cap(.02, .02, .36, .19, .02); cap(-.22, .12, .25, .125, -.03); cap(.24, -.04, .17, .105, .03); cap(.10, -.14, .10, .070, .01); cap(-.14, -.10, .075, .055, -.01); m.ball((0, .02, .0), .24, MOSS, (1.25, 1, .22), 1, .14, tex="grass")
