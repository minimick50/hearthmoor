"""What people walk past every day: barrels, crates, lamps, fences, wells, gravestones and what hangs on the walls. Everything faces -y.
These stand about by the hundred, so they do more with the shape than with the number of triangles."""

def props(P, g):
    import math, random
    from types import SimpleNamespace
    from mathutils import Vector
    from blender_lib import dye, oval, tube, bend
    WOOD, DWOOD, STONE, DSTONE, IRON, shade = g["WOOD"], g["DWOOD"], g["STONE"], g["DSTONE"], g["IRON"], g["shade"]
    J = SimpleNamespace(**g["JOINERY"]); add, slab, stone, sheet, sin, cos = J.add, J.slab, J.stone, J.sheet, J.sin, J.cos
    BRASS, GOLD, STEEL, FE, FEL = J.BRASS, J.GOLD, J.STEEL, J.FE, J.FEL; PLANK = dye("#93693c", "grain"); MOSS = "#6a8a3f"; STRAW = dye("#d8bd5c", "straw")

    # ------------------------------------------------ to keep things in
    def crate(m, M, s, seed=1, sign=True):
        """Planks on a frame. The arrow says which way up it goes, and it doesn't point there."""
        m.ao = .30
        r = random.Random(seed); h = s / 2; B = lambda p, q, c, a=(0, 0, 0): m._add([M @ (m.xf(p, a) @ Vector((x * q[0] / 2, y * q[1] / 2, z * q[2] / 2))) for x, y, z in ((-1, -1, -1), (1, -1, -1), (1, 1, -1), (-1, 1, -1), (-1, -1, 1), (1, -1, 1), (1, 1, 1), (-1, 1, 1))], [(3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], c, tex="grain")
        B((0, 0, h), (s * .90, s * .90, s * .94), "#3a2a1c"); n = 4; w = s * .90 / n
        for k in range(n):
            z = s * .05 + w * (k + .5)
            for a in range(4): t = 90 * a; B((sin(t) * s * .452, -cos(t) * s * .452, z), (s * .92, s * .030, w * .93), shade(PLANK, r.uniform(.88, 1.10)), (0, r.uniform(-.8, .8), t))
            B(((k - 1.5) * s * .235, 0, s * .985), (s * .225, s * .96, s * .035), shade(PLANK, r.uniform(.92, 1.12)), (0, 0, r.uniform(-.8, .8)))
        for x in (-1, 1):
            for y in (-1, 1): B((x * s * .455, y * s * .455, h * .98), (s * .10, s * .10, s * .97), DWOOD)
            for z in (.055, .925): B((0, x * s * .478, s * z), (s * .82, s * .040, s * .085), DWOOD); B((x * s * .478, 0, s * z), (s * .040, s * .82, s * .085), DWOOD)
            B((x * s * .478, 0, h * .98), (s * .034, s * .98, s * .075), shade(DWOOD, 1.12), (41 * x, 0, 0))
        if sign: [B((x * s, -s * .4705, z * s), (q * s, s * .012, u * s), "#e6d8b8", (0, a, 0)) for x, z, q, u, a in ((.02, .55, .30, .040, 6), (.13, .60, .13, .040, 45), (.13, .525, .13, .040, -38))]
    add(lambda m: crate(m, m.xf(), .70), "crate")
    add(lambda m: [crate(m, m.xf((x, y, z), (0, 0, a)), s, k + 3, k == 2) for k, (x, y, z, s, a) in enumerate(((-.28, .05, 0, .62, 4), (.36, -.02, 0, .56, -9), (-.02, .06, .62, .50, 14)))], "crate_stack")
    def cask(m, M, s, c=WOOD, top=True, n=14):
        """Staves, hoops and a bung."""
        prof = [(.245, 0), (.292, .12), (.322, .27), (.330, .40), (.322, .53), (.292, .68), (.245, .80), (.222, .80), (.222, .755)]; tint = [.90, 1.04, .97, 1.10, .93, 1.02, .88]
        m.loft([[M @ Vector((cos(360 * (i + .5) / n) * r * s, sin(360 * (i + .5) / n) * r * s, z * s)) for i in range(n)] for r, z in prof], lambda k, i: shade(c, tint[i * 3 % 7] * (.8 if k > 6 else 1)), tex="grain", caps=(True, False))
        for z, r in ((.085, .280), (.215, .314), (.585, .314), (.715, .280)): m.loft([[M @ Vector((cos(360 * (i + .5) / n) * (r + e) * s, sin(360 * (i + .5) / n) * (r + e) * s, (z + d) * s)) for i in range(n)] for e, d in ((-.004, -.026), (.010, -.024), (.010, .024), (-.004, .026))], dye("#5c5a5e", "metal"), tex="metal", caps=(False, False))
        if top: m.loft([[M @ Vector((cos(360 * (i + .5) / n) * .224 * s, sin(360 * (i + .5) / n) * .224 * s, z * s)) for i in range(n)] for z in (.74, .762)], shade(c, .80), tex="grain", caps=(False, True)); [m._add([M @ Vector((x * s + dx * s, y * s, .7635 * s)) for dx, y in ((-.004, -q), (.004, -q), (.004, q), (-.004, q))], [(0, 1, 2, 3)], shade(c, .5), tex="flat", ghost=True) for x, q in ((-.075, .205), (.075, .205))]
    @add
    def barrel(m): M = m.xf((0, 0, 0), (0, 0, 9)); cask(m, M, 1); m.cyl((.03, -.325, .40), .030, .026, .034, shade(DWOOD, .9), 8, (90, 0, 5))
    @add
    def barrel_group(m): cask(m, m.xf((-.27, .08, 0), (0, 0, 14)), .96); cask(m, m.xf((.30, 0, 0), (0, 0, 40)), .90, shade(WOOD, .94)); cask(m, m.xf((.22, -.50, .215), (90, 0, -20)) @ m.xf((0, 0, -.27)), .66, shade(WOOD, 1.08)); m.cyl((-.02, -.60, .03), .06, .05, .06, DWOOD, 4, (0, 0, 20))
    def sack(m, x, y, r, h, col, tied=True, a=0, fill=None):
        """Full, and leaning on whatever is next to it."""
        n = 16; w = lambda i, k: 1 + .035 * math.sin(i * 2.4 + k * 1.7) + .03 * math.sin(i * 1.1 + a)
        prof = [(.62, 0), (.96, .05), (1.06, .22), (1.0, .45), (.80, .66), (.42, .82), (.26, .88), (.34, .95), (.44, 1.0)] if tied else [(.62, 0), (.96, .05), (1.06, .24), (1.02, .50), (.92, .72), (.88, .80), (.98, .84), (.94, .78), (.80, .70)]
        m.loft([[Vector((x + p.x * w(i, k), y + p.y * w(i, k), z * h)) for i, p in enumerate(oval((0, 0, 0), q * r, q * r * .92, n))] for k, (q, z) in enumerate(prof)], lambda k, i: shade(col, .94 + .06 * ((i + k) % 3)), tex="cloth", caps=(True, tied))
        if tied: m.ring((x, y, h * .875), r * .29, .014, "#7a5a34", 10, 5)
        if fill:
            for k in range(11): t = 137 * k; q = r * .20 * math.sqrt(k); m.ball((x + cos(t) * q, y + sin(t) * q, h * (.80 - .010 * k)), r * .24, shade(fill, .9 + .05 * (k % 4)), (1.15, .95, .85), 1, .06, tex="flat")
    @add
    def sacks(m): C = dye("#b9a06c", "cloth"); sack(m, -.17, .02, .25, .62, C); sack(m, .25, .08, .23, .52, shade(C, .92), False, 2, "#b8864a"); m.box((-.17, -.245, .24), (.15, .012, .13), dye("#8a9a6a", "cloth"), (-6, 0, 7)); m.ball((.07, -.26, .045), .055, "#b8864a", (1.2, .95, .8), 1, tex="flat"); m.ball((.36, -.24, .04), .048, "#a8783e", (1.1, 1, .8), 1, tex="flat")
    @add
    def haybale(m):
        """Two strings, and it's thinking about bursting."""
        r = random.Random(9); m.loft([[Vector((x, p.x * k * (1 + .02 * math.sin(i * 2 + x * 9)), .35 + p.y * k * (1 + .02 * math.cos(i * 3 + x * 7)))) for i, p in enumerate(oval((0, 0, 0), .355, .345, 16, 6))] for x, k in ((-.50, .84), (-.47, .97), (-.33, 1.01), (-.25, .94), (-.17, 1.01), (0, 1.03), (.17, 1.01), (.25, .94), (.33, 1.01), (.47, .97), (.50, .84))], lambda k, i: shade(STRAW, .92 + .05 * ((i * 3 + k) % 4)), tex="straw")
        for x in (-.25, .25): m.loft(tube([(x, p.x * .957, .35 + p.y * .957) for p in oval((0, 0, 0), .355, .345, 16, 6)] + [(x, oval((0, 0, 0), .355, .345, 16, 6)[0].x * .957, .35 + oval((0, 0, 0), .355, .345, 16, 6)[0].y * .957)], [.014] * 17, 5, side=(1, 0, 0)), "#7a5a2e", tex="flat")
        for k in range(26): x = r.uniform(-.48, .48); t = r.uniform(-20, 200); m.cyl((x, cos(t) * .33, .35 + sin(t) * .32), .006, .002, r.uniform(.07, .15), "#e8cf70", 4, (r.uniform(-60, 60), r.uniform(-60, 60), 0), base=True, tex="flat")
    @add
    def strongbox(m):
        """Nobody has ever got into it by being clever. Several have by asking."""
        c = dye("#565d68", "metal"); d = shade(c, .72); [slab(m, (x, y, .035), (.13, .13, .07), d, .012, tex="metal") for x in (-.34, .34) for y in (-.20, .20)]; slab(m, (0, 0, .37), (.86, .60, .60), c, .022, tex="metal"); slab(m, (0, 0, .685), (.92, .66, .055), shade(c, 1.12), .016, tex="metal")
        m.loft([[Vector((sx * (.345 - e), -.300 - t, .37 + sz * (.235 - e))) for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for t, e in ((0, 0), (.022, 0), (.030, .008), (.030, .035), (.018, .042), (.018, .05))], shade(c, 1.06), tex="metal"); [m.ball((sx * .318, -.330, .37 + z), .010, STEEL, (1, .6, 1), 1) for sx in (-1, 1) for z in (-.205, -.07, .07, .205)]; [m.cyl((-.362, -.312, .37 + z), .017, .017, .10, FEL, 8) for z in (-.15, .15)]
        m.lathe([(.078, 0), (.078, .010), (.062, .018), (.058, .030)], STEEL, 20, (-.10, -.318, .40), (90, 0, 0)); m.lathe([(.030, .028), (.026, .052), (.003, .055)], BRASS, 14, (-.10, -.318, .40), (90, 0, 0)); [m.box((-.10 + .056 * sin(a), -.348, .40 + .056 * cos(a)), (.004, .003, .013), "#22222a", (0, a, 0), tex="flat") for a in range(0, 360, 45)]
        [m.loft(tube([(.13, -.350, .40), (.13 + .070 * sin(a), -.352, .40 + .070 * cos(a))], [.009, .008], 6, side=(0, 1, 0)), BRASS, tex="metal") for a in (0, 90, 180, 270)]; [m.ball((.13 + .073 * sin(a), -.352, .40 + .073 * cos(a)), .015, BRASS, sub=1) for a in (0, 90, 180, 270)]; m.cyl((.13, -.335, .40), .022, .018, .05, BRASS, 10, (90, 0, 0)); [slab(m, (x, 0, .37), (.05, .625, .62), dye("#c9a23a", "metal"), .008, tex="metal") for x in (-.405, .405)]

    # ------------------------------------------------ light, and which way to go
    def post_lamp(m, glass, lit):
        """Cast iron, with a bar for the lamplighter's ladder."""
        c = dye("#3d4048", "metal"); l = dye("#585d68", "metal"); m.lathe([(.125, 0), (.125, .05), (.095, .08), (.090, .20), (.105, .23), (.062, .30), (.046, .36), (.040, .98), (.058, 1.01), (.058, 1.04), (.036, 1.07), (.031, 1.72), (.050, 1.75), (.044, 1.80), (.070, 1.86), (.115, 1.90), (.115, 1.93)], c, 10, tex="metal")
        for s in (-1, 1): m.cyl((s * .11, 0, 1.70), .011, .011, .22, l, 6, (0, 90, 0)); m.ball((s * .222, 0, 1.70), .020, l, sub=1); m.loft(tube(bend([(s * .035, 0, 1.44), (s * .13, 0, 1.52), (s * .155, 0, 1.63), (s * .11, 0, 1.69)], 2), [.010, .010, .010, .009, .009, .008, .008], 5), l, tex="metal")
        q = lambda w, z: [Vector((x * w, y * w, z)) for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1))]; m.loft([q(.080, 1.93), q(.125, 2.24)], glass, tex="flat", lit=lit, caps=(True, True))
        if lit: m.loft([oval((0, 0, z), w, w, 6) for z, w in ((1.95, .02), (2.02, .045), (2.12, .012))], "#fff6d0", tex="flat", lit=True)
        for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1)): m.loft(tube([(x * .083, y * .083, 1.92), (x * .129, y * .129, 2.25)], [.011, .011], 4), c, tex="metal")
        for z, w in ((1.935, .092), (2.245, .142)): m.loft([q(w, z - .014), q(w, z + .014)], c, tex="metal")
        m.loft([q(.158, 2.255), q(.150, 2.275), q(.070, 2.36), q(.050, 2.37)], l, tex="metal"); m.lathe([(.040, 2.37), (.052, 2.385), (.052, 2.42), (.020, 2.44), (.028, 2.46), (.003, 2.52)], c, 8, tex="metal")
    add(lambda m: post_lamp(m, "#ffd87a", True), "lamp_post"); add(lambda m: post_lamp(m, "#59616c", False), "lamp_unlit")
    @add
    def signpost(m):
        """Two places, and how far it is if you don't stop."""
        m.loft([[Vector((x * w, y * w, z)) for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for z, w in ((0, .060), (.10, .054), (1.70, .046), (1.725, .060), (1.75, .060), (1.82, .004))], DWOOD, tex="grain"); r = random.Random(1); [stone(m, (cos(a) * .10, sin(a) * .10, .035), (.11, .10, .08), "#9a958c", k + 500, .3) for k, a in enumerate((20, 110, 200, 290))]
        for s, z, l, c, a in ((1, 1.22, .70, WOOD, -3), (-1, 1.52, .66, "#8a6038", 4)):
            M = m.xf((0, -.062 if s > 0 else -.058, z), (0, a, 0)); o = [(-.12 * s, -.085), (l * .84 * s, -.075), (l * s, 0), (l * .84 * s, .085), (-.12 * s, .078)][::s]; m._add([M @ Vector((x, y, q)) for y in (-.020, .020) for x, q in o], [(0, 1, 2, 3, 4), (9, 8, 7, 6, 5)] + [(i, 5 + i, 5 + (i + 1) % 5, (i + 1) % 5) for i in range(5)], c, tex="grain")
            for k in range(6 if s > 0 else 5): x = s * (.07 + .085 * k); m._add([M @ Vector((x + dx, -.0215, dz + (.008 if k % 2 else 0))) for dx, dz in ((-.026, -.030), (.026 - .008 * (k % 3), -.030), (.026 - .008 * (k % 3), .030 - .014 * (k % 2)), (-.026, .030))], [(0, 1, 2, 3)], "#3a2616", tex="flat", ghost=True)
            [m.ball(tuple(M @ Vector((0, -.024, q))), .011, IRON, (1, .5, 1), 1) for q in (-.04, .04)]
    @add
    def brazier(m):
        c = FE; [m.loft(tube(bend([(cos(a) * .30, sin(a) * .30, .02), (cos(a) * .20, sin(a) * .20, .12), (cos(a) * .10, sin(a) * .10, .42), (cos(a) * .25, sin(a) * .25, .70)], 3), [.024, .023, .021, .020, .019, .018, .018, .018, .019, .020], 7), c, tex="metal") for a in (20, 140, 260)]; [m.ball((cos(a) * .315, sin(a) * .315, .028), .030, FEL, sub=1) for a in (20, 140, 260)]; m.ring((0, 0, .40), .115, .012, FEL, 14, 5)
        m.lathe([(.06, .56), (.20, .61), (.315, .70), (.345, .80), (.365, .81), (.355, .84), (.32, .83), (.29, .74), (.004, .70)], dye("#b8863a", "metal"), 16, tex="metal"); [m.ball((cos(a) * .328, sin(a) * .328, .755), .017, GOLD, sub=1) for a in range(0, 360, 45)]
        r = random.Random(3); [m.ball((r.uniform(-.21, .21), r.uniform(-.21, .21), r.uniform(.76, .82)), r.uniform(.05, .075), r.choice(["#2e2623", "#3a2e28", "#ff8a2a", "#e0601c", "#ffb84a"]), (1, 1, .75), 1, .15, tex="flat") for k in range(16)]; m.flame((0, 0, .80), .17, .46); m.flame((.10, .06, .80), .09, .30, 2); m.flame((-.10, .03, .80), .08, .26, 4)
    @add
    def fence(m):
        """Split rails. The moss holds up whatever the nails don't."""
        q = lambda x, y, z, a, b: [Vector((x, y - a, z - b)), Vector((x, y + a, z - b * .9)), Vector((x, y + a * .7, z + b)), Vector((x, y - a * .8, z + b * .9))]
        for z, t in ((.62, 1.0), (.32, .92)): m.loft([q(-.5, 0, z, .026, .050), q(-.18, .006, z + .010, .024, .046), q(.20, -.005, z - .010, .027, .052), q(.5, 0, z, .026, .050)], shade(WOOD, t), tex="grain", caps=(False, False))
        for x, w, h, t in ((-.48, .052, .84, 1), (.02, .043, .78, .92)): m.loft([[Vector((x + sx * w * k + e, sy * w * k, z + (.05 * sy if z > .7 else 0))) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for z, k, e in ((0, 1.08, 0), (.40, 1.0, .006), (h - .06, .94, -.004))], shade(DWOOD, t), tex="grain"); m.ball((x + .012, .008, h - .045), w * .95, MOSS, (1.1, 1.0, .35), 1, tex="flat")

    # ------------------------------------------------ on the walls
    def framed(m, gold, paint):
        """A frame with a step in it. paint gets a function that puts a flat shape on the canvas, each in front of the last."""
        W, H, Z, c = .80, .62, 1.55, (GOLD if gold else dye("#6a4426", "grain")); q = lambda w, h, y: [Vector((sx * w / 2, y, Z + sz * h / 2)) for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        m.loft([q(W, H, .055), q(W, H, .030), q(W - .02, H - .02, .012), q(W - .06, H - .06, .010), q(W - .08, H - .08, .024), q(W - .12, H - .12, .018), q(W - .135, H - .135, .034)], [c, c, shade(c, 1.1), shade(c, .8), shade(c, 1.1), shade(c, .7)], tex="metal" if gold else "grain", caps=(True, False))
        n = [0]
        def on(pts, col): n[0] += 1; m._add([(x, .032 - .0012 * n[0], Z + z) for x, z in pts], [tuple(range(len(pts)))], col, tex="flat", lit=True)
        X, Y = .335, .245; on([(-X, -Y), (X, -Y), (X, Y), (-X, Y)], "#e8dcc0"); paint(on, X, Y, lambda x, z, r, k=12, s=1.0: [(x + r * cos(360 * i / k), z + r * s * sin(360 * i / k)) for i in range(k)])
    def moor(on, X, Y, o): on([(-X, -.02), (X, -.02), (X, Y), (-X, Y)], "#8fb8c8"); on([(-X, .10), (X, .14), (X, Y), (-X, Y)], "#b8d0d4"); on(o(-.17, .15, .040), "#f4ecd0"); on([(-.02, -.06), (.33, -.06), (.33, .04), (.24, .09), (.17, .165), (.10, .08), (.04, .04)], "#7a7f92"); on([(.17, .165), (.125, .11), (.165, .12), (.20, .125), (.235, .095)][::1], "#f0f0ee"); on([(-X, -.08), (-.10, -.03), (.10, -.07), (X, -.02), (X, -Y), (-X, -Y)][::-1], "#7a8f4f"); on([(-X, -.13), (-.18, -.10), (.02, -.16), (X, -.11), (X, -Y), (-X, -Y)][::-1], "#8a5a86"); on([(.03, -Y), (.10, -Y), (.02, -.15), (.05, -.10), (.03, -.10), (-.01, -.15)], "#c9b48a")
    def boat(on, X, Y, o): on([(-X, 0), (X, 0), (X, Y), (-X, Y)], "#e8b070"); on([(-X, .08), (X, .08), (X, Y), (-X, Y)], "#c87a6a"); on(o(.14, .02, .062), "#ffe6a0"); on([(-X, -Y), (X, -Y), (X, .01), (-X, .01)], "#2f5a78"); [on([(x, z), (x + w, z), (x + w - .02, z + .010), (x + .02, z + .010)], "#f0c890") for x, z, w in ((.05, -.04, .18), (.08, -.08, .13), (.10, -.12, .09))]; on([(-.22, -.07), (.0, -.07), (.03, -.02), (-.25, -.02)], "#5a3424"); on([(-.12, -.02), (-.11, -.02), (-.11, .19), (-.12, .19)], "#3a2418"); on([(-.105, .0), (.02, .0), (-.105, .18)], "#f4ecdc"); on([(-.125, .0), (-.125, .15), (-.21, .0)][::-1], "#e0d0b8"); on([(-X, -.19), (-.12, -.165), (.10, -.195), (X, -.165), (X, -Y), (-X, -Y)][::-1], "#234866")
    def hen(on, X, Y, o): on([(-X, -Y), (X, -Y), (X, Y), (-X, Y)], "#4a5a4a"); on(o(0, -.13, .165, 14, .85), "#c8443a"); [on([(-.15 + .0, z), (.15, z), (.145, z + .022), (-.145, z + .022)], "#f0e0c0") for z in (-.19, -.13, -.07)]; on(o(.0, .07, .095, 14, 1.05), "#f2ead8"); on([(-.045, .15), (-.055, .215), (-.018, .18), (.0, .225), (.02, .18), (.055, .21), (.045, .15)][::-1], "#d0382e"); on([(-.022, .055), (.022, .055), (0, .015)][::-1], "#e8a030"); on(o(-.040, .085, .013, 8), "#1a1410"); on(o(.040, .085, .013, 8), "#1a1410"); on(o(-.012, .012, .014, 8, 1.5), "#d0382e")
    def loaf(on, X, Y, o): on([(-X, -Y), (X, -Y), (X, Y), (-X, Y)], "#3a2c2a"); on([(-X, -Y), (X, -Y), (X, -.10), (-X, -.07)], "#7a4a2c"); on([(-X, -.07), (X, -.10), (X, -.085), (-X, -.055)], "#a06a40"); on([(-.24, -.10), (-.10, -.10), (-.085, .0), (-.11, .10), (-.13, .16), (-.21, .16), (-.23, .10), (-.255, .0)], "#4a7f9a"); on([(-.215, .13), (-.125, .13), (-.13, .16), (-.21, .16)], "#dfe8ea"); on(o(.09, -.075, .125, 14, .52), "#b8783a"); on(o(.085, -.060, .105, 12, .45), "#d89a52"); [on([(x, -.07), (x + .018, -.07), (x + .040, -.02), (x + .024, -.02)], "#f0cf90") for x in (.0, .05, .10)]; on(o(.25, -.125, .036, 10), "#c8322a"); on(o(.20, -.150, .032, 10), "#d8a83a"); on(o(.24, -.112, .010, 6), "#f08a80")
    def night(on, X, Y, o): on([(-X, -Y), (X, -Y), (X, Y), (-X, Y)], "#1f2a4a"); on([(-X, -Y), (X, -Y), (X, .02), (-X, .05)], "#33406a"); on(o(.15, .12, .062, 16), "#f4efd6"); on(o(.175, .135, .054, 16), "#1f2a4a"); [on(o(x, z, .0055, 5), "#fff6d8") for x, z in ((-.27, .19), (-.18, .12), (-.08, .20), (.02, .13), (-.25, .07), (.28, .04), (.05, .21))]; on([(-X, -.08), (-.15, -.03), (.05, -.09), (.22, -.05), (X, -.08), (X, -Y), (-X, -Y)][::-1], "#141c30"); on([(-.12, -.05), (-.02, -.05), (-.02, .01), (-.07, .05), (-.12, .01)], "#0e1424"); on([(-.085, -.035), (-.055, -.035), (-.055, -.005), (-.085, -.005)], "#ffc84a"); on([(-X, -.15), (-.05, -.12), (.15, -.16), (X, -.13), (X, -Y), (-X, -Y)][::-1], "#0e1424")
    def aunt(on, X, Y, o): on([(-X, -Y), (X, -Y), (X, Y), (-X, Y)], "#5a3a34"); on(o(0, .02, .20, 18, 1.05), "#6a4a40"); on([(-.19, -Y), (.19, -Y), (.15, -.11), (.05, -.06), (-.05, -.06), (-.15, -.11)], "#2f2a4a"); on([(-.05, -.06), (.05, -.06), (.0, -.13)][::-1], "#f4ecdc"); on(o(0, .10, .105, 16, .95), "#c9c2b8"); on(o(0, .185, .050, 12, .9), "#d8d2c8"); on(o(0, .055, .075, 14, 1.15), "#eabf98"); on(o(-.028, .070, .009, 6), "#2a1a14"); on(o(.028, .070, .009, 6), "#2a1a14"); on([(-.050, .092), (-.014, .086), (-.014, .092), (-.050, .100)], "#8a8078"); on([(.014, .086), (.050, .092), (.050, .100), (.014, .092)], "#8a8078"); on([(-.024, .012), (.024, .012), (.020, .020), (-.020, .020)], "#a8483a"); on(o(0, -.085, .016, 8), "#e0b84a")
    for n_, gold, f_ in (("painting", True, moor), ("painting_b", False, boat), ("painting_c", True, hen), ("painting_d", False, loaf), ("painting_e", True, night), ("painting_f", False, aunt)): add(lambda m, q=gold, f=f_: framed(m, q, f), n_)
    def both(m, y, make):
        """Makes something, and the same again on the other side of y, for whatever can be seen from the front and the back."""
        one = m._add
        def two(verts, faces, col, mat="vc", M=None, tex=None, bones=None, uvs=None, lit=False, ghost=False):
            one(verts, faces, col, mat, M, tex, bones, uvs, lit, ghost); W = [(M @ Vector(p)) if M else Vector(p) for p in verts]
            return one([Vector((w.x, 2 * y - w.y, w.z)) for w in W], [tuple(reversed(q)) for q in faces], col, mat, None, tex, bones, uvs, lit, ghost)
        m._add = two; make(); del m._add
    def hanging(m, c, trim, sign):
        """Woven, a little out of true, on a pole with knobs. It's as good on the back."""
        m.ao = .34
        m.cyl((0, .035, 2.02), .022, .022, .88, DWOOD, 7, (0, 90, 0)); [m.ball((s * .45, .035, 2.02), .036, BRASS, sub=1) for s in (-1, 1)]; n = 12; X = [-.36 + .06 * i for i in range(n + 1)]; edge = lambda i: .80 + .13 * abs(math.sin(math.pi * i / 4)); y = lambda i, z: .030 - .012 * math.sin(i * 1.6) * (2.05 - z)
        rows = [[(x, y(i, z), z if z > .95 else edge(i) + (z - .8)) for i, x in enumerate(X)] for z in (.80, .86, 1.08, 1.32, 1.56, 1.80, 1.96, 2.0)]; sheet(m, rows, None, lambda k, i: trim if i in (0, n - 1) or k in (0, 6) else shade(c, 1.0 + .06 * ((i + k) % 2)))
        for i in range(0, n, 2): z = edge(i + .5); m.cyl((X[i] + .03, y(i, .8), z + .005), .013, .006, .075, trim, 5, (180, 0, 0), base=True)
        both(m, .032, lambda: sign(m))
    def lozenge(m): [m.poly([(0, -.24 * k), (.17 * k, 0), (0, .24 * k), (-.17 * k, 0)], .008, dye(q, "cloth"), pos=(0, .002 - .003 * i, 1.45)) for i, (k, q) in enumerate(((1, "#e0bf5a"), (.72, "#3a4f8a"), (.44, "#e0bf5a")))]
    def fire_sign(m): J.flame_sign(m, 0, .000, 1.36, 1.05, dye("#f0c050", "cloth"), "cloth")
    def moon_sign(m):
        n = 14; o = [(.17 * cos(a), .17 * sin(a)) for a in [60 + 240 * k / n for k in range(n + 1)]]; q = [(.055 + .135 * cos(a), .135 * sin(a) + .012) for a in [66 + 228 * k / n for k in range(n + 1)]]
        for k in range(n): m._add([(x, .000, 1.50 + z) for x, z in (o[k], o[k + 1], q[k + 1], q[k])], [(0, 1, 2, 3), (3, 2, 1, 0)], dye("#efe0b0", "cloth"), tex="cloth", ghost=True)
        for x, z, r in ((.10, 1.52, .040), (.18, 1.66, .026), (-.20, 1.72, .026), (-.16, 1.22, .030), (.17, 1.24, .034), (.0, 1.14, .024)): m.poly([(x + r * (1 if k % 2 == 0 else .42) * sin(k * 36), z + r * (1 if k % 2 == 0 else .42) * cos(k * 36)) for k in range(9, -1, -1)], .006, dye("#efe0b0", "cloth"), pos=(0, .002, 0), tex="cloth")
    for n_, c_, t_, f_ in (("tapestry", "#3a4f8a", "#e0bf5a", lozenge), ("tapestry_b", "#8a2f3a", "#e8c870", fire_sign), ("tapestry_c", "#2f3a5a", "#c8b06a", moon_sign)): add(lambda m, c=dye(c_, "cloth"), t=dye(t_, "cloth"), f=f_: hanging(m, c, t, f), n_)
    @add
    def weapon_rack(m):
        """It started as a kitchen. You can still tell."""
        [slab(m, (x, .12, .75), (.075, .095, 1.5), DWOOD, .010) for x in (-.62, .62)]; [m.lathe([(.030, 1.49), (.046, 1.51), (.020, 1.54), (.034, 1.57), (.003, 1.61)], DWOOD, 9, (x, .12, 0), tex="grain") for x in (-.62, .62)]; [slab(m, (0, .12, z), (1.26, .075, .070), WOOD, .010) for z in (.33, 1.18)]; [m.cyl((x, .065, 1.18), .012, .012, .07, DWOOD, 6, (90, 0, 0)) for x in (-.47, -.37, -.15, .0, .24, .36)]
        m.loft([oval((-.42, .045, z), w, d, 10, 2.6) for z, w, d in ((.50, .062, .010), (.90, .072, .010), (1.12, .066, .009), (1.24, .034, .007), (1.29, .004, .004))], STEEL, tex="metal"); m.loft([oval((-.42, .045, z), w, w * .8, 8) for z, w in ((.24, .030), (.30, .026), (.46, .026), (.50, .032))], DWOOD, tex="grain"); [m.ball((-.42, .020, z), .008, BRASS, sub=1) for z in (.33, .41)]
        m.lathe([(.022, .16), (.028, .20), (.022, .28), (.062, .33), (.068, .42), (.068, .92), (.062, 1.02), (.022, 1.07), (.028, 1.16), (.020, 1.20)], shade(WOOD, 1.15), 12, (-.08, .035, 0), tex="grain")
        m.loft(tube([(.30, .045, .16), (.30, .045, .92)], [.017, .015], 7), DWOOD, tex="grain"); [m.loft(tube(bend([(.30, .045, .92), (.30 + s * .060, .045, 1.00), (.30 + s * .062, .045, 1.30)], 2), [.014, .012, .011, .009, .004], 6), STEEL, tex="metal") for s in (-1, 1)]; m.loft(tube([(.30, .045, .92), (.30, .045, 1.32)], [.014, .004], 6), STEEL, tex="metal")
        m.lathe([(.155, 0), (.160, .010), (.140, .022), (.05, .040), (.004, .044)], dye("#b87a4a", "metal"), 18, (.47, .055, .62), (90, 0, 0)); m.ring((.47, .035, .62), .150, .010, dye("#d89a62", "metal"), 18, 5, (90, 0, 0)); m.lathe([(.012, 0), (.010, .018), (.024, .032), (.018, .044)], DWOOD, 9, (.47, .015, .62), (90, 0, 0), tex="grain")
    @add
    def banner(m):
        """The wind has had some of it."""
        c = dye("#7a2a3a", "cloth"); m.loft(tube([(0, 0, 0), (.004, 0, 1.3), (0, 0, 2.58)], [.042, .036, .028], 8), DWOOD, tex="grain"); m.lathe([(.030, 2.56), (.046, 2.60), (.020, 2.64), (.036, 2.69), (.003, 2.80)], BRASS, 9); m.cyl((.29, 0, 2.42), .019, .016, .62, DWOOD, 7, (0, 90, 0)); m.ball((.605, 0, 2.42), .030, BRASS, sub=1)
        n = 8; X = [.055 + .066 * i for i in range(n + 1)]; low = [1.38, 1.44, 1.52, 1.58, 1.60, 1.57, 1.50, 1.45, 1.40]; sheet(m, [[(x, .030 * math.sin(i * 1.1 + z * 5) * (2.42 - z), z if z > 1.7 else low[i]) for i, x in enumerate(X)] for z in (1.4, 1.75, 1.98, 2.20, 2.41)], None, lambda k, i: dye("#d8b04a", "cloth") if i in (0, n - 1) else (shade(c, 1.08) if i % 2 else c)); both(m, .002, lambda: J.flame_sign(m, .32, -.024, 1.98, .85, dye("#e8c050", "cloth"), "cloth"))

    # ------------------------------------------------ somebody lies here
    def grave(m, shape):
        """The stone, and the mound in front of it, which somebody still looks after."""
        G = dye("#7a6a46", "dirt"); r = random.Random(7); m.loft([[Vector((p.x, p.y - .42, z)) for p in oval((0, 0, 0), w, l, 18, 3)] for z, w, l in ((0, .33, .40), (.05, .32, .39), (.10, .25, .32), (.125, .12, .20))], [G, "#6f8a44", "#7a964a"], tex="dirt")
        for k in range(12): x, y = r.uniform(-.27, .27), -.42 + r.uniform(-.33, .33); m.cyl((x, y, .08), .007, .001, r.uniform(.07, .12), "#7fa050", 4, (r.uniform(-24, 24), r.uniform(-24, 24), 0), base=True, tex="flat")
        shape(m)
    def slate(m, prof, c, t=.13, lean=0):
        """A stone in outline, with its edges worn."""
        n = len(prof); M = m.xf((0, 0, 0), (lean, 0, 0)); cx, cz = 0, sum(z for _, z in prof) / n; ring = lambda y, k: [M @ Vector((x * k, y, cz + (z - cz) * k)) for x, z in prof]; m.loft([ring(-t / 2, .93), ring(-t / 2 + .018, 1), ring(t / 2 - .018, 1), ring(t / 2, .93)], c, tex="rock"); return M
    ROUND = [(-.30, 0), (.30, 0), (.30, .62)] + [(.30 * cos(a), .62 + .27 * sin(a)) for a in range(20, 180, 20)] + [(-.30, .62)]
    def carve(m, M, y, bits, c=None): [m._add([M @ Vector((x, y, z)) for x, z in q], [tuple(range(len(q)))], c or DSTONE, tex="flat", ghost=True) for q in bits]
    lines = lambda z0, ws: [[(-w, z0 - .055 * k), (w, z0 - .055 * k), (w, z0 + .018 - .055 * k), (-w, z0 + .018 - .055 * k)] for k, w in enumerate(ws)]
    wick = lambda x, z, k: [[(x - .030 * k, z), (x + .030 * k, z), (x + .030 * k, z + .13 * k), (x - .030 * k, z + .13 * k)], [(x, z + .15 * k), (x + .026 * k, z + .195 * k), (x, z + .27 * k), (x - .026 * k, z + .195 * k)]]
    def stone_a(m): M = slate(m, ROUND, STONE); carve(m, M, -.068, wick(0, .52, 1.0) + lines(.44, (.17, .20, .13)), "#3a3a42"); [m.ball((x, -.03 - .02 * (k % 2), z), q, MOSS, (1.2, .8, .7), 1, .1, tex="flat") for k, (x, z, q) in enumerate(((-.27, .06, .07), (-.29, .20, .045), (-.24, .30, .035), (.28, .04, .05)))]
    def stone_b(m):
        M = slate(m, [(-.27, 0), (.27, 0), (.28, .60), (.19, .66), (.14, .78), (.02, .83), (-.12, .79), (-.20, .67), (-.28, .60)], shade(STONE, .92), .12, -7); carve(m, M, -.063, lines(.50, (.18, .15, .19, .09)), "#3a3a42"); carve(m, M, -.064, [[(.10, .80), (.115, .80), (.05, .62), (.09, .50), (.03, .34), (.02, .35), (.073, .50), (.036, .62)]], "#26262c"); [m.loft([oval((x, -.20, .10 + z), w, w, 6) for z, w in ((0, .010), (.10, .008))], "#5a8a3a", tex="flat") for x in (-.05, .02, .08)]; [J.flower(m, x, -.22, .10, .13, "daisy", "#f4eee2", 40 + k) for k, x in enumerate((-.06, .05))]
    def stone_c(m):
        q = lambda w, z: [Vector((x * w, y * w * .8, z)) for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1))]; m.loft([q(.27, 0), q(.27, .09), q(.23, .12), q(.23, .30), q(.25, .33), q(.25, .37), q(.17, .41), q(.115, .92), q(.0, 1.05)], STONE, tex="rock"); carve(m, m.xf(), -.187, lines(.235, (.15, .11)), "#3a3a42"); carve(m, m.xf((0, -.128, .52), (-4.5, 0, 0)), 0, wick(0, .02, .85), "#3a3a42"); m.ball((-.18, -.17, .07), .06, MOSS, (1.3, .8, .6), 1, .1, tex="flat")
    def stone_d(m):
        M = slate(m, [(-.24, 0), (.24, 0), (.24, .40), (.17, .47), (-.17, .47), (-.24, .40)], shade(STONE, 1.05), .16); carve(m, M, -.083, lines(.33, (.16, .18, .11)), "#3a3a42"); m.lathe([(.085, .47), (.095, .50), (.060, .53), (.055, .72), (.050, .73), (.004, .715)], shade(STONE, 1.1), 12, tex="rock"); m.loft([oval((0, 0, z), w, w, 9) for z, w in ((.72, .010), (.77, .045), (.82, .052), (.89, .030), (.965, .002))], shade(STONE, 1.18), tex="rock"); [m.ball((.055 * cos(a), .055 * sin(a), .66 - .06 * k), .018, shade(STONE, 1.12), (1, 1, 2.2), 1, tex="rock") for k, a in enumerate((200, 290))]
    for n_, f_ in (("tombstone", stone_a), ("tombstone_b", stone_b), ("tombstone_c", stone_c), ("tombstone_d", stone_d)): add(lambda m, f=f_: grave(m, f), n_)
    @add
    def small_headstone(m):
        m.loft([[Vector((p.x, p.y + .02, z)) for p in oval((0, 0, 0), w, l, 14, 3)] for z, w, l in ((0, .20, .25), (.045, .18, .23), (.065, .08, .12))], ["#6a5a40", "#6f8a44"], tex="dirt"); M = m.xf((0, .10, 0), (-4, 0, 0)); p = [(-.16, 0), (.16, 0), (.16, .48)] + [(.16 * cos(a), .48 + .16 * sin(a)) for a in range(30, 180, 30)] + [(-.16, .48)]
        ring = lambda y, k: [M @ Vector((x * k, y, .30 + (z - .30) * k)) for x, z in p]; m.loft([ring(-.05, .92), ring(-.035, 1), ring(.035, 1), ring(.05, .92)], STONE, tex="rock"); carve(m, M, -.053, wick(0, .34, .75) + lines(.27, (.09, .07)), "#3a3a42")
    @add
    def coffin(m):
        """Stone, and not quite shut. Whoever is in there has seen the ceiling."""
        c = DSTONE; l = STONE; slab(m, (0, 0, .045), (.98, 2.08, .09), shade(c, .9), .020, tex="rock"); out = lambda z, e: [Vector((sx * (.44 - e), sy * (.99 - e), z)) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]; m.loft([out(.09, 0), out(.56, 0), out(.60, .015), out(.60, .085), out(.42, .095), out(.42, .20)], [c, shade(c, 1.1), shade(c, 1.1), "#1c1a1e", "#121014"], tex="rock", caps=(True, True))
        for s in (-1, 1):
            for k in range(3): m.loft([[Vector((s * (.440 + t), -.62 + .62 * k + sy * (.24 - e), .33 + sz * (.16 - e))) for sy, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))][::s] for t, e in ((0, 0), (.022, .006), (.022, .030), (.004, .040), (.004, .05))], shade(c, 1.06), tex="rock")
        M = m.xf((.10, .05, .60), (0, 0, 5)); r = lambda z, e: [M @ Vector((sx * (.475 - e), sy * (1.025 - e), z)) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]; m.loft([r(0, .012), r(.02, 0), r(.075, 0), r(.115, .06), r(.130, .16)], [l, l, shade(l, 1.05), shade(l, 1.08)], tex="rock")
        T = lambda x, y: M @ Vector((x, y, .1315)); [m._add([T(x, y) for x, y in q], [tuple(range(len(q)))], "#5a5a62", tex="flat", ghost=True) for q in ([(-.06, -.55), (.06, -.55), (.06, .10), (-.06, .10)], [(0, .16), (.055, .28), (0, .48), (-.055, .28)], [(-.20, -.66), (.20, -.66), (.20, -.62), (-.20, -.62)])]
        for k in range(4): m.loft(tube([(-.33 - .010 * k, .50 + .045 * k, .60), (-.40, .49 + .050 * k, .635), (-.455, .48 + .055 * k, .595)], [.013, .013, .010], 5, side=(0, 1, 0)), "#e6dcc4", tex="flat")
    @add
    def standing_stone(m):
        """Older than the people who say how old it is."""
        r = random.Random(11); L = [(0, .33, .24), (.10, .32, .23), (.55, .30, .205), (1.10, .275, .19), (1.60, .235, .165), (1.92, .17, .12), (2.05, .07, .05)]; m.loft([[Vector((p.x * (1 + .07 * math.sin(i * 2.1 + k * 1.9)) + .035 * z, p.y * (1 + .06 * math.cos(i * 1.7 + k * 2.3)), z + .025 * math.sin(i * 1.3 + k))) for i, p in enumerate(oval((0, 0, 0), w, d, 11, 3))] for k, (z, w, d) in enumerate(L)], lambda k, i: shade(STONE, .90 + .05 * ((i * 5 + k * 3) % 5)), tex="rock")
        for x, z, a, l in ((0.0, 1.20, 0, .46), (-.055, 1.30, 38, .20), (.055, 1.18, -38, .20)): m.box((.030 + x, -.212 + .012 * (z - 1.2), z), (.040, .050, l), "#ffffff", (3, a, 0), mat="glow")
        for k in range(9): a = 40 * k + r.uniform(-10, 10); m.ball((cos(a) * .33, sin(a) * .25, r.uniform(.03, .12)), r.uniform(.06, .10), shade(MOSS, r.uniform(.85, 1.15)), (1.2, .9, .7), 1, .12, tex="flat")
        [m.cyl((cos(a) * .40, sin(a) * .32, 0), .008, .001, r.uniform(.14, .26), "#7a9a48", 4, (r.uniform(-20, 20), r.uniform(-20, 20), 0), base=True, tex="flat") for a in range(0, 360, 24)]

    # ------------------------------------------------ work, and getting things about
    def wheel(m, c, R, w, n=20, spokes=8, rot=(90, 0, 0), col=None):
        """A cartwheel: rim, iron tyre, spokes and a hub."""
        k = col or DWOOD; M = m.xf(c, rot); L = lambda r, z: [M @ Vector((cos(360 * i / n) * r, sin(360 * i / n) * r, z)) for i in range(n)]
        m.loft([L(R - w, -w * .5), L(R - .008, -w * .5), L(R - .008, w * .5), L(R - w, w * .5), L(R - w, -w * .5)], [k, k, k, shade(k, .8)], tex="grain", caps=(False, False)); m.loft([L(R - .009, -w * .56), L(R + .006, -w * .5), L(R + .006, w * .5), L(R - .009, w * .56)], dye("#5c5a5e", "metal"), tex="metal", caps=(False, False))
        for i in range(spokes): a = 360 * i / spokes; m.loft([[M @ Vector((cos(a) * q - sin(a) * x, sin(a) * q + cos(a) * x, z)) for x, z in ((-t, -t), (t, -t), (t, t), (-t, t))] for q, t in ((.03, w * .28), (R - w * .8, w * .22))], shade(k, 1.18), tex="grain", caps=(False, False))
        m.loft([[M @ Vector((cos(40 * i) * r, sin(40 * i) * r, z)) for i in range(9)] for r, z in ((w * .5, -w * 1.1), (w * 1.0, -w * .7), (w * 1.0, w * .7), (w * .5, w * 1.1))], shade(k, .9), tex="grain")
    @add
    def cart(m):
        """Somebody means to come back for it."""
        r = random.Random(5); [slab(m, (0, -.36 + .18 * k, .60), (1.62, .172, .055), shade(WOOD, r.uniform(.9, 1.08)), .008) for k in range(5)]; [slab(m, (x, 0, .545), (.08, .90, .06), DWOOD, .008) for x in (-.62, 0, .62)]
        for s in (-1, 1): [slab(m, (0, s * .435, z), (1.60, .036, .150), shade(WOOD, 1.02 + .06 * k), .008) for k, z in enumerate((.72, .885))]; [slab(m, (x, s * .462, .77), (.060, .030, .42), DWOOD, .006) for x in (-.68, 0, .68)]; wheel(m, (-.15, s * .545, .37), .37, .060)
        slab(m, (-.79, 0, .80), (.036, .84, .31), shade(WOOD, .94), .008); m.cyl((-.15, 0, .37), .030, .030, 1.08, DWOOD, 8, (90, 0, 0)); [m.loft(tube([(.70, s * .24, .57), (1.20, s * .21, .575), (1.72, s * .19, .60)], [.040, .034, .026], 7), DWOOD, tex="grain") for s in (-1, 1)]; m.cyl((1.66, 0, .60), .022, .022, .46, DWOOD, 7, (90, 0, 0))
        m.loft([[Vector((p.x - .15 + .03 * math.sin(i * 2.2 + k), p.y + .03 * math.cos(i * 1.9 + k), z)) for i, p in enumerate(oval((0, 0, 0), w, d, 16, 3))] for k, (z, w, d) in enumerate(((.63, .62, .40), (.86, .60, .39), (1.02, .44, .28), (1.10, .20, .12)))], lambda k, i: shade(STRAW, .9 + .06 * ((i * 3 + k) % 4)), tex="straw"); [m.cyl((r.uniform(-.65, .35), r.uniform(-.36, .36), r.uniform(.86, 1.0)), .006, .002, r.uniform(.10, .20), "#e8cf70", 4, (r.uniform(-60, 60), r.uniform(-60, 60), 0), base=True, tex="flat") for k in range(20)]; m.loft(tube([(-.55, -.12, .70), (-.05, .10, 1.10), (.42, .30, 1.44)], [.016, .015, .015], 6), shade(WOOD, 1.2), tex="grain")
    @add
    def wheelbarrow(m):
        """It squeaks. Everybody knows whose it is from three streets away."""
        c = shade(WOOD, 1.05); [slab(m, (x, .05, .44), (.105, .78, .035), shade(c, .94 + .05 * (k % 3)), .006) for k, x in enumerate((-.22, -.11, 0, .11, .22))]
        for s in (-1, 1): [slab(m, (s * (.30 + .035 * k), .05, .515 + .115 * k), (.030, .80 + .03 * k, .110), shade(c, 1.0 + .06 * k), .006, (0, s * 18, 0)) for k in (0, 1)]; m.loft(tube([(s * .15, -.66, .27), (s * .22, -.10, .40), (s * .255, .50, .43), (s * .27, 1.02, .50)], [.028, .030, .028, .024], 7), DWOOD, tex="grain"); m.loft(tube([(s * .24, .34, .42), (s * .27, .38, 0)], [.024, .020], 6), DWOOD, tex="grain")
        slab(m, (0, -.37, .57), (.60, .030, .24), c, .006, (16, 0, 0)); wheel(m, (0, -.64, .215), .215, .045, 16, 6, (0, 90, 0)); m.cyl((0, -.64, .215), .014, .014, .34, FEL, 7, (0, 90, 0))
        G = dye("#6b4b2c", "dirt"); m.loft([[Vector((p.x * (1 + .05 * math.sin(i * 2.3)), p.y + .03, z)) for i, p in enumerate(oval((0, 0, 0), w, d, 14, 3))] for z, w, d in ((.47, .29, .36), (.62, .29, .35), (.72, .18, .22), (.76, .05, .07))], G, tex="dirt"); m.loft(tube([(.06, -.06, .66), (.10, .06, .98), (.13, .14, 1.20)], [.013, .012, .012], 6), WOOD, tex="grain"); m.lathe([(.012, -.06), (.018, -.05), (.018, .05), (.012, .06)], WOOD, 8, (.135, .15, 1.22), (0, 90, 0), tex="grain")
    @add
    def well(m):
        """Stone by stone, with a roof, so that the rain doesn't get in the water."""
        r = random.Random(17)
        for q, (z, n) in enumerate(((.085, 13), (.245, 13), (.405, 13), (.565, 12))): [m.loft([[Vector((cos(a + t) * (R + e), sin(a + t) * (R + e), z + h)) for R, t in ((.45, -w), (.62, -w), (.62, w), (.45, w))] for h, e, w in ((-.078, -.012, 11.5), (-.066, 0, 13.2), (.066, 0, 13.2), (.078, -.012, 11.5))], shade(STONE, r.uniform(.86, 1.12)), tex="rock") for k in range(n) for a in (360 / n * (k + q * .5),)]
        for k in range(10): a = 36 * k; m.loft([[Vector((cos(a + t) * R, sin(a + t) * R, z)) for R, t in ((.42, -w), (.665, -w), (.665, w), (.42, w))] for z, w in ((.645, 17.2), (.70, 17.2), (.715, 15.8))], shade("#b4aea3", r.uniform(.94, 1.06)), tex="rock")
        m.cyl((0, 0, .36), .46, .46, .02, "#3f7fae", 18, tex="flat"); m.lathe([(.452, .37), (.452, .66)], "#3a3a40", 18, tex="rock")
        for s in (-1, 1): slab(m, (s * .55, 0, 1.17), (.085, .095, 1.02), WOOD, .010); m.loft(tube([(s * .52, 0, 1.36), (s * .34, 0, 1.62)], [.024, .024], 6), DWOOD, tex="grain"); m.loft([[Vector((s * .60, y, z)) for y, z in ((-.40, 1.62), (.40, 1.62), (0, 2.06))][::s], [Vector((s * .56, y, z)) for y, z in ((-.40, 1.62), (.40, 1.62), (0, 2.06))][::s]], shade(WOOD, .92), tex="grain")
        m.cyl((0, 0, 1.44), .050, .050, 1.06, DWOOD, 10, (0, 90, 0)); [m.ring((-.10 + .035 * k, 0, 1.44), .058, .013, "#d8c490", 10, 4, (0, 90, 0)) for k in range(6)]; m.loft(tube([(.60, 0, 1.44), (.68, 0, 1.44), (.68, -.17, 1.36), (.77, -.17, 1.36)], [.015] * 4, 6, side=(0, 1, 0)), FEL, tex="metal"); m.cyl((.0, -.055, 1.17), .008, .008, .50, "#d8c490", 5)
        m.loft([oval((0, -.055, z), q, q, 11) for z, q in ((.74, .085), (.93, .112), (.93, .098), (.78, .078))], [shade(WOOD, 1.05), shade(WOOD, .8), "#3a2a1c"], tex="grain"); [m.ring((0, -.055, z), q, .008, FEL, 11, 4) for z, q in ((.785, .094), (.89, .108))]; m.loft(tube(bend([(-.10, -.055, .92), (-.07, -.055, 1.03), (.07, -.055, 1.03), (.10, -.055, .92)], 2), [.006] * 7, 5), FEL, tex="metal")
        T = dye("#a0483a", "slate")
        for s in (-1, 1):
            for k in range(4):
                f = (k + .12) / 4; y = s * (.56 - .52 * f); z = 1.60 + .54 * f; [m.loft([[Vector((x + e, y + s * dy, z + dz)) for e in (-.093, .093)][::s] + [Vector((x + e, y + s * dy2, z + dz2)) for e in (.093, -.093)][::s] for dy, dz, dy2, dz2 in ((.030, -.010, -.150, .175), (.030, .018, -.150, .195))], shade(T, r.uniform(.86, 1.12)), tex="slate") for x in [-.70 + .20 * i + (.10 if k % 2 else 0) for i in range(8 if k % 2 == 0 else 7)]]
        m.loft(tube([(-.80, 0, 2.155), (.80, 0, 2.155)], [.045, .045], 7, side=(0, 0, 1)), shade(T, .8), tex="slate")
    @add
    def clerk_desk(m):
        """The slope is so that nothing stays on it for long."""
        M = m.xf((0, 0, 1.035), (12, 0, 0)); [J.turned(m, x, y, 0, .98 if y < 0 else 1.06, .034, DWOOD, 9) for x in (-.42, .42) for y in (-.27, .27)]; [slab(m, (0, y, z), (.86, .030, .11), DWOOD, .006) for y, z in ((-.28, .90), (.28, 1.02))]; [m.loft([[Vector((x + e, -.28, .85)), Vector((x + e, .28, .97)), Vector((x + e, .28, 1.07)), Vector((x + e, -.28, .95))] for e in (-.015, .015)], DWOOD, tex="grain") for x in (-.42, .42)]; [slab(m, (0, y, .20), (.82, .030, .035), DWOOD, .006) for y in (.27,)]; [slab(m, (x, 0, .20), (.030, .52, .035), DWOOD, .006) for x in (-.42, .42)]
        B = lambda x, y, z, q, c, tex="flat", a=0: m._add([M @ (m.xf((x, y, z), (0, 0, a)) @ Vector((sx * q[0] / 2, sy * q[1] / 2, sz * q[2] / 2))) for sx, sy, sz in ((-1, -1, -1), (1, -1, -1), (1, 1, -1), (-1, 1, -1), (-1, -1, 1), (1, -1, 1), (1, 1, 1), (-1, 1, 1))], [(3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], c, tex=tex)
        B(0, 0, 0, (.98, .72, .040), WOOD, "grain"); B(0, -.352, .032, (.98, .020, .030), DWOOD, "grain"); B(0, -.02, .024, (.66, .46, .010), "#5a2f3a", "cloth"); [B(s * .155, -.02, .046, (.29, .40, .030), "#f2ead4") for s in (-1, 1)]; B(0, -.02, .040, (.030, .42, .022), "#d8c8a0"); [B(s * .155, .125 - .042 * k, .0615, (.22 - .03 * ((k * 2 + (s > 0)) % 4), .006, .002), "#5a4a42") for s in (-1, 1) for k in range(7)]; B(.10, -.06, .070, (.012, .30, .012), "#c8a060", "flat", 38)
        slab(m, (0, .335, 1.165), (.98, .060, .115), DWOOD, .008); [slab(m, (x, .300, 1.165), (.20, .012, .070), WOOD, .004) for x in (-.24, 0, .24)]; [m.ball((x, .290, 1.165), .011, BRASS, sub=1) for x in (-.24, 0, .24)]; m.lathe([(.042, 0), (.050, .02), (.034, .06), (.026, .066), (.030, .078)], "#2a3a5a", 10, (.38, .335, 1.222), tex="flat"); m.loft([[Vector((.385 + .10 * t + e * w, .335 + .02 * t, 1.27 + .24 * t)) for e in (-1, 1)] + [Vector((.385 + .10 * t + .003, .345 + .02 * t, 1.27 + .24 * t))] for t, w in ((0, .003), (.35, .016), (.75, .024), (1, .002))], "#f2ece0", tex="flat"); [m.box((-.36 + .012 * k, .335, 1.232 + .014 * k), (.13, .085, .012), ("#e8dcc0", "#d8c8a0", "#f0e8d4")[k % 3], (0, 0, 8 * k - 6), tex="flat") for k in range(4)]
    @add
    def ledger_stack(m):
        """Everything that anybody owes. The one that you want is at the bottom."""
        r = random.Random(4); C = ("#5a2a2a", "#2a3a5a", "#3a4a2a", "#4a3a26", "#5a3a5a"); z = 0
        for i in range(8): h = r.uniform(.11, .155); J.book(m, r.uniform(-.05, .05), r.uniform(-.04, .04), z, h, .60 * r.uniform(.88, 1.02), .46 * r.uniform(.86, 1.0), C[i % 5], r.uniform(-15, 15), True); z += h + .002
        m.box((.06, -.10, z + .004), (.20, .26, .006), "#f0e6cc", (0, 0, 22), tex="flat"); m.lathe([(.036, 0), (.042, .010), (.040, .075), (.032, .06)], "#8a9aa8", 10, (-.10, .06, z), tex="flat"); m.ring((-.148, .06, z + .042), .020, .006, "#8a9aa8", 8, 4, (90, 0, 0))
    @add
    def file_shelf(m):
        """Pigeonholes. There used to be pigeons."""
        W, H, D = 1.90, 2.0, .42; y = .12; c = DWOOD; r = random.Random(8); m.box((0, y + D / 2 - .012, H / 2), (W - .02, .024, H - .02), "#33241a", tex="grain"); [slab(m, (x, y, H / 2), (.045, D, H), c, .006) for x in (-W / 2 + .022, W / 2 - .022)]; slab(m, (0, y - .01, H - .02), (W + .06, D + .05, .045), shade(c, 1.1), .010); slab(m, (0, y, .055), (W, D, .11), shade(c, .9), .008)
        for i in range(1, 5): m.box((-.925 + .37 * i, y + .02, 1.03), (.026, D - .06, 1.86), shade(c, 1.12), tex="grain"); m.box((0, y + .02, .10 + .372 * i), (W - .08, D - .06, .026), shade(c, 1.12), tex="grain")
        P_ = ("#f0e6cc", "#e0cfa4", "#d8c8b0", "#e8d8c0")
        for i in range(5):
            for j in range(5):
                x = -.74 + .37 * i; z = .125 + .372 * j; f = y - D / 2 + .03; k = (i * 7 + j * 3) % 6
                if k in (0, 3): n = 5 if k == 0 else 8; [m.cyl((x - .10 + .066 * (q % 4) + (.033 if q > 3 else 0), f + .13, z + .034 + (.056 if q > 3 else 0)), .032, .032, .28, P_[(q + i) % 4], 8, (90, 0, 0), tex="flat") for q in range(n)]
                elif k in (1, 4): [m.box((x + r.uniform(-.02, .02), f + .13, z + .016 + .030 * q), (.27, .28, .026), P_[(q + j) % 4] if q % 3 else ("#a84a3a", "#4a7a9a", "#6a8a4a")[(i + j) % 3], (0, 0, r.uniform(-7, 7)), tex="flat") for q in range(r.randint(4, 8))]
                elif k == 2: m.box((x, f + .10, z + .12), (.29, .22, .24), ("#8a5a4a", "#4a6a7a", "#7a7a4a")[(i + j) % 3], tex="cloth"); m.box((x, f - .012, z + .15), (.13, .006, .070), "#f0e6cc", tex="flat"); m.box((x, f - .016, z + .15), (.09, .003, .008), "#5a4a3a", tex="flat"); m.ring((x, f - .012, z + .065), .018, .004, BRASS, 9, 4, (90, 0, 0))
                elif (i, j) == (4, 1) or k == 5: [m.box((x - .12 + .055 * q, f + .13, z + .13), (.044, .25, .23 + .03 * (q % 3)), ("#8a3a34", "#3a5a7a", "#6a7a3a", "#a87a3a", "#5a4a6a")[q % 5], (0, 0 if q < 4 else 9, 0), tex="cloth") for q in range(5)]

    # ------------------------------------------------ under foot
    def rug(m, shape, paint, fringe):
        """Flat enough to walk on without noticing, and each layer a hair above the last."""
        m.ao = 0; z = [.018]
        def on(pts, col, up=1): z[0] += .0013 * up; m._add([(x, y, z[0]) for x, y in pts], [tuple(range(len(pts)))], dye(col, "cloth"), tex="cloth")
        edge = shape(1.0); col = paint(on, shape); m.loft([[Vector((x, y, h)) for x, y in edge] for h in (.003, .018)], dye(col, "cloth"), tex="cloth")
        if fringe:
            for s in (-1, 1): [m._add([(s * (1.0 + a), y + b, h) for a, b, h in ((0, -.018, .014), (.075, -.010 + w, .008), (.075, .010 + w, .008), (0, .018, .014))][::s], [(0, 1, 2, 3)], fringe, tex="flat") for i in range(17) for y, w in ((-.61 + .076 * i, .010 * (-1) ** i),)]
    box = lambda k=1.0: [(-1.0 * k, -.65 * k), (1.0 * k, -.65 * k), (1.0 * k, .65 * k), (-1.0 * k, .65 * k)]; egg = lambda k=1.0: [(1.0 * k * cos(a), .65 * k * sin(a)) for a in range(0, 360, 12)]
    inset = lambda e: [(-1 + e, -.65 + e), (1 - e, -.65 + e), (1 - e, .65 - e), (-1 + e, .65 - e)]; dia = lambda a, b, x=0, y=0: [(x, y - b), (x + a, y), (x, y + b), (x - a, y)]
    def red(on, s): on(inset(0), "#8a2f3a"); on(inset(.07), "#d2b060"); on(inset(.12), "#8a2f3a"); on(dia(.62, .36), "#5f1f2a"); on(dia(.36, .20), "#d2b060"); on(dia(.16, .09), "#8a2f3a"); [on(dia(.10, .10, x, y), "#d2b060", 0) for x in (-.70, .70) for y in (-.36, .36)]; return "#8a2f3a"
    def braid(on, s): C = ("#3f5f8a", "#d8ccb0", "#5a7fa8", "#8a4a4a", "#d8ccb0", "#3f5f8a", "#c8a860", "#5a7fa8"); [on(egg(1 - .115 * k), C[k]) for k in range(8)]; return C[0]
    def stripes(on, s):
        C = ("#4f7048", "#d8c890", "#4f7048", "#a8603a", "#4f7048", "#d8c890", "#6f8f5a", "#d8c890", "#4f7048", "#a8603a", "#4f7048", "#d8c890", "#4f7048"); w = 2.0 / 13; on(inset(0), "#4f7048"); [on([(-1 + w * k, -.65), (-1 + w * (k + 1), -.65), (-1 + w * (k + 1), .65), (-1 + w * k, .65)], C[k], k == 1) for k in range(13) if C[k] != "#4f7048"]
        [on(dia(.055, .055, -1 + w * k, -.52 + .13 * i), "#f0e6c8", k == 3.5 and i == 0) for k in (3.5, 9.5) for i in range(9)]; return "#4f7048"
    def patches(on, s):
        C = ("#b8584a", "#d8a84a", "#5a7f8a", "#e0d0a8", "#6f8a4f", "#8a5a7a"); on(inset(0), "#5a4636")
        for i in range(8):
            for j in range(5): x, y, c = -.9625 + .245 * i, -.6125 + .245 * j, C[(i * 5 + j * 2 + (i * j) % 3) % 6]; on([(x, y), (x + .21, y), (x + .21, y + .21), (x, y + .21)], c, i + j == 0)
        for i in range(8):
            for j in range(5):
                if (i + j) % 2: on(dia(.055, .055, -.8575 + .245 * i, -.5075 + .245 * j), C[(i * 5 + j * 2 + (i * j) % 3 + 3) % 6], i == 0 and j == 1)
        return "#5a4636"
    def evening(on, s):
        on(inset(0), "#2f3558"); on(inset(.06), "#c8a860"); on(inset(.085), "#2f3558"); [on([(x + r * cos(a), y + r * sin(a)) for a in range(0, 360, 24)], c) for x, y, r, c in ((0, 0, .34, "#c8a860"), (0, 0, .30, "#2f3558"), (0, 0, .24, "#e8d8a0"), (.09, .03, .20, "#2f3558"))]
        for x, y, r in ((-.68, .34, .09), (.68, .34, .09), (-.68, -.34, .09), (.68, -.34, .09), (-.54, 0, .055), (.54, 0, .055)): on([(x + r * (1 if k % 2 == 0 else .4) * sin(-k * 36), y + r * (1 if k % 2 == 0 else .4) * cos(-k * 36)) for k in range(10)], "#e8d8a0", 0)
        return "#2f3558"
    for n_, s_, p_, f_ in (("rug", box, red, "#d2b060"), ("rug_b", egg, braid, None), ("rug_c", box, stripes, "#d8c890"), ("rug_d", box, patches, None), ("rug_e", box, evening, "#c8a860")): add(lambda m, s=s_, p=p_, f=f_: rug(m, s, p, f), n_)
