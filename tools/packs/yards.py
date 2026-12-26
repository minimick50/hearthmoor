"""Things that stand outside, or by a door: boats, trunks, the mill, troughs, postboxes, jars, birdhouses, shrines, carts. Everything faces -y."""

def props(P, g):
    import math, random, ores
    from types import SimpleNamespace
    from mathutils import Vector
    from blender_lib import dye, oval, tube, bend, mix
    WOOD, DWOOD, STONE, DSTONE, IRON, shade = g["WOOD"], g["DWOOD"], g["STONE"], g["DSTONE"], g["IRON"], g["shade"]
    J = SimpleNamespace(**g["JOINERY"]); add, slab, sheet, knob, sin, cos = J.add, J.slab, J.sheet, J.knob, J.sin, J.cos
    BRASS, GOLD, STEEL, FE, FEL = J.BRASS, J.GOLD, J.STEEL, J.FE, J.FEL; MOSS = "#6a8a3f"; PAPER = "#f2ead6"; INK = "#4a3a30"
    def rod(m, pts, r, col, n=7, tex="grain"): m.loft(tube(pts, r if isinstance(r, list) else [r] * len(pts), n), col, tex=tex)
    def note(m, c, w, h, rot=(0, 0, 0), lines=3, col=PAPER):
        """A piece of paper with something written on it."""
        M = m.xf(c, rot); m._add([M @ Vector((x * w / 2, 0, z * h / 2)) for x, z in ((-1, -1), (1, -1), (1, 1), (-1, 1))], [(0, 1, 2, 3)], col, tex="flat")
        for k in range(lines): z = h * (.28 - .56 * k / max(1, lines - 1)); q = w * (.38, .33, .26, .36)[k % 4]; m._add([M @ Vector((x, -.003, z + s)) for x, s in ((-w * .38, -h * .035), (-w * .38 + 2 * q, -h * .035), (-w * .38 + 2 * q, h * .035), (-w * .38, h * .035))], [(0, 1, 2, 3)], INK, tex="flat", ghost=True)
    def rock(m, at, r, col, seed, s=(1, 1, .8), n=9): ores.stone(m, at, r, col, random.Random(seed), n, s, -at[2] - .02)
    def shingles(m, M, w, h, rows, n, cols, seed=1, t=.016):
        """Rows of shingles over a flat place, lapping, the bottom row first. M puts it where it goes: x along, y up the roof."""
        r = random.Random(seed)
        for j in range(rows):
            k = n + j % 2; q = w / k; y = h * j / rows
            for i in range(k): x = -w / 2 + q * (i + .5); m._add([M @ Vector((x + a * q * .475, y + b, c)) for a, b, c in ((-1, -.012, .002), (1, -.012, .002), (1, h / rows * 1.12, -.004), (-1, h / rows * 1.12, -.004), (-1, -.012, .002 + t), (1, -.012, .002 + t), (1, h / rows * 1.12, .004), (-1, h / rows * 1.12, .004))], [(3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (3, 0, 4, 7)], shade(cols[(i * 2 + j) % len(cols)], r.uniform(.90, 1.10)), tex="grain")

    # ------------------------------------------------ to go in, or to take with you
    @add
    def boat(m):
        """Clinker built, twice patched, and named after somebody's aunt."""
        m.ao = .50; H = "#8a5a34"; S = [(-1.27, .33, .52, .13), (-1.05, .39, .49, .055), (-.70, .445, .465, .015), (-.25, .470, .455, 0), (.20, .462, .460, 0), (.60, .400, .485, .015), (.92, .290, .525, .055), (1.17, .155, .570, .13), (1.36, .018, .620, .27)]; T = [-1, -.86, -.70, -.50, -.26, 0, .26, .50, .70, .86, 1]
        at = lambda s, t: (s[0], s[1] * (1 if t > 0 else -1) * (1 - (1 - abs(t)) ** 1.9) if t else 0, s[3] + (s[2] - s[3]) * abs(t) ** 2.3)
        band = lambda i: min(i, 9 - i); sheet(m, [[at(s, t) for t in T] for s in S], None, lambda k, i: dye("#3f7a86", "grain") if band(i) == 0 else shade(H, (1, .90, 1.06, .94, 1.02)[band(i)] * (1 + .03 * ((k * 3 + i) % 3 - 1))))
        s = S[0]; m.loft([[Vector((s[0] + e, at(s, t)[1] * .985, at(s, t)[2])) for t in T] for e in (-.022, .022)], shade(H, .86), tex="grain"); note(m, (s[0] - .0245, 0, .38), .34, .085, (0, 0, -90), 1)
        for t in (-1, 1): rod(m, [(x[0], x[1] * t * 1.01, x[2] + .008) for x in S], .021, DWOOD, 6)
        rod(m, [(1.05, 0, .10), (1.26, 0, .21), (1.375, 0, .36), (1.415, 0, .68)], [.020, .024, .026, .024], DWOOD, 6); rod(m, [(-1.27, 0, .10), (-.7, 0, -.004), (.5, 0, -.004), (1.05, 0, .085)], .020, DWOOD, 5)
        for q in (1, 2, 3, 4, 5, 6): rod(m, [tuple(Vector(at(S[q], t)) * 1 + Vector((0, -.014 * (1 if t > 0 else -1), .014))) for t in (-.93, -.70, -.45, 0, .45, .70, .93)], .013, shade(H, .74), 5)
        for y, w in ((-.13, .115), (0, .125), (.13, .115)): slab(m, (-.12, y, .075), (1.45, w, .022), shade(WOOD, .92), .004)
        for x, w in ((-.82, .82), (-.18, .90), (.50, .78)): slab(m, (x, 0, .335), (.185, w, .030), shade(WOOD, 1.06), .008)
        for y, a in ((-.17, 2), (.15, -3)): M = m.xf((-.12, y, .372), (0, 0, a)); m.loft([[M @ Vector((x, r * cos(b), r * k * sin(b))) for b in range(0, 360, 60)] for x, r, k in ((-.95, .017, 1), (.62, .017, 1), (.72, .030, .5), (.80, .056, .22), (1.02, .060, .18), (1.05, .045, .2))], "#c9a46a", tex="grain"); m.ring(tuple(M @ Vector((-.30, 0, 0))), .021, .006, "#5a4028", 8, 4, (0, 90, 0), tex="cloth")
        for k in range(4): m.ring((.88, .02, .125 + .020 * k), .105 - .008 * k, .012, "#c8b07a", 14, 5, tex="cloth")
        for x, z, a in ((-.42, .20, 8), (.24, .17, -5)): M = m.xf((x, -.447 if x < 0 else -.446, z + .09), (0, a, 0)); m._add([M @ Vector((u * .085, v, w * .055)) for u, v, w in ((-1, .02, -1), (1, .02, -1), (1, -.012, 1), (-1, -.012, 1), (-1, .035, -1), (1, .035, -1), (1, .010, 1), (-1, .010, 1))], [(0, 1, 2, 3), (7, 6, 5, 4), (4, 5, 1, 0), (5, 6, 2, 1), (6, 7, 3, 2), (7, 4, 0, 3)], "#c98f50", tex="grain")
    def trunk(m, c, s, col, rot=0, straps=(), labels=(), top=True):
        """A suitcase: corners, a seam where it opens, locks and a handle."""
        M = m.xf(c, (0, 0, rot)); x, y, z = (v / 2 for v in s); b = .028; L = lambda q: M @ Vector(q)
        m.loft([[L((sx * (x - i), sy * (y - i), h)) for sx, sy in ((-1, -.86), (-.93, -1), (.93, -1), (1, -.86), (1, .86), (.93, 1), (-.93, 1), (-1, .86))] for h, i in ((-z, b), (-z + b, 0), (z - b, 0), (z, b))], col, tex="cloth")
        m.loft([[L((sx * (x + .006), sy * (y + .006), h)) for sx, sy in ((-1, -.86), (-.93, -1), (.93, -1), (1, -.86), (1, .86), (.93, 1), (-.93, 1), (-1, .86))] for h in (z * .30 - .012, z * .30 + .012)], BRASS, tex="metal")
        for sx in (-1, 1):
            for sy in (-1, 1):
                for sz in (-1, 1): m.ball(tuple(L((sx * (x - .030), sy * (y - .030), sz * (z - .030)))), .060, shade(col, .55), (1, 1, 1), 2, tex="cloth")
        for q in straps: m.loft([[L((q + e, sy * (y + .012), sz * (z + .012))) for sy, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for e in (-.032, .032)], "#5a3a24", tex="cloth", caps=(False, False)); slab_ = L((q, -y - .020, z * .30)); m.box(tuple(slab_), (.090, .016, .075), BRASS, (0, 0, rot)); m.box(tuple(L((q, -y - .029, z * .30))), (.050, .006, .036), "#5a3a24", (0, 0, rot))
        rod(m, [L((-.11, -y - .008, z * .02)), L((-.10, -y - .050, z * .02)), L((.10, -y - .050, z * .02)), L((.11, -y - .008, z * .02))], .015, "#4a2f1e", 7, "cloth")
        for q, h, w, t, a, k in labels: N = M @ m.xf((q, -y - .004, h), (0, a, 0)); m._add([N @ Vector((u * w / 2, 0, v * t / 2)) for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1))], [(0, 1, 2, 3)], k, tex="flat"); m._add([N @ Vector((u * w * .30, -.003, v * t * .16)) for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1))], [(0, 1, 2, 3)], shade(k, .45), tex="flat", ghost=True)
    @add
    def luggage(m):
        """Whoever these belong to is only popping out."""
        m.ao = .42; trunk(m, (0, 0, .315), (1.08, .68, .63), dye("#8a4e34", "cloth"), 0, (-.34, .34), ((-.06, -.12, .22, .15, -7, "#efe4c4"), (.17, -.16, .15, .13, 9, "#d8a43c"), (.08, .10, .13, .13, -3, "#6a9ab0")))
        trunk(m, (.04, .01, .82), (.86, .56, .36), dye("#5a7050", "cloth"), -5, (), ((-.24, -.02, .16, .12, 6, "#f0e8d0"), (.26, .04, .13, .10, -10, "#c8584a")))
        m.lathe([(.170, 0), (.180, .012), (.180, .095), (.190, .100), (.190, .128), (.176, .140), (.004, .146)], [dye("#c8a45a", "cloth"), dye("#c8a45a", "cloth"), dye("#c8a45a", "cloth"), dye("#8a5a34", "cloth"), dye("#8a5a34", "cloth"), dye("#c8a45a", "cloth")], 20, (-.13, .03, 1.002)); m.ring((-.13, .03, 1.075), .183, .008, "#8a3f3a", 20, 4, scale=(1, 1, 2.2), tex="cloth")

    # ------------------------------------------------ doors
    def frame(m, w, h, col, y=0.0, d=.24):
        for s in (-1, 1): slab(m, (s * (w / 2 + .085), y, h / 2 + .10), (.17, d, h), col, .016); slab(m, (s * (w / 2 + .085), y, .20), (.205, d + .04, .16), shade(col, .88), .014)
        slab(m, (0, y, h + .185), (w + .44, d + .04, .15), col, .018); slab(m, (0, y, h + .285), (w + .54, d + .10, .060), shade(col, 1.10), .014)
    @add
    def old_door(m):
        """There's a mat. Somebody wipes their feet."""
        m.ao = .44; c = dye("#3f6a5a", "grain"); slab(m, (0, 0, .060), (1.32, .70, .12), STONE, .025, tex="rock"); frame(m, .96, 2.02, DWOOD)
        slab(m, (0, .030, 1.130), (.955, .070, 2.02), shade(c, .82), .006)
        for x in (-.232, .232): J.panel(m, x, -.040, .600, .455, .92, c); J.panel(m, x, -.040, 1.655, .455, .92, c)
        slab(m, (0, -.030, 1.128), (.94, .050, .130), c, .008); slab(m, (-.02, -.062, 1.128), (.25, .012, .062), BRASS, .005, tex="metal"); slab(m, (-.02, -.070, 1.120), (.19, .006, .016), "#1c1814", .001, tex="flat")
        knob(m, .385, -.066, 1.128, .034); m.ring((0, -.086, 1.70), .068, .012, BRASS, 18, 6, (90, 0, 0)); m.ball((0, -.075, 1.772), .024, BRASS, sub=2); m.ball((0, -.080, 1.632), .017, BRASS, sub=1)
        for z in (.42, 1.12, 1.86): slab(m, (-.468, -.050, z), (.040, .050, .135), FEL, .006, tex="metal")
        m.box((0, -.255, .127), (.74, .235, .016), "#a8824a", (0, 0, 2), tex="straw"); [m.box((-.35 + .07 * i, -.255 + .012 * (i % 2), .137), (.030, .215, .006), "#8a6636", (0, 0, 2), tex="straw") for i in range(11)]
        q = [(-.66, -.13, .10), (-.63, -.15, .62), (-.67, -.14, 1.10), (-.61, -.15, 1.58), (-.64, -.14, 2.02), (-.44, -.16, 2.28)]; b = bend(q, 4); rod(m, b, [.016 - .010 * k / (len(b) - 1) for k in range(len(b))], "#5a4a32", 5, "bark"); r = random.Random(5)
        for k, p in enumerate(b[2:]):
            for s in (-1, 1): a = r.uniform(-40, 40) + s * 70; w = r.uniform(.045, .070); u = Vector((sin(a), 0, cos(a))); v = Vector((cos(a), 0, -sin(a))); o = Vector(p) + Vector((0, -.018 - .008 * r.random(), 0)); m._add([o, o + u * w * .7 + v * w * .62, o + u * w * 1.5, o + u * w * .7 - v * w * .62], [(0, 1, 2, 3), (3, 2, 1, 0)], (MOSS, "#4f7a36", "#7a9a48")[(k + s) % 3], tex="flat")
    @add
    def shut_door(m):
        """New paint. Old hinges."""
        m.ao = .44; c = dye("#343650", "grain"); y = .455; slab(m, (0, .42, .080), (1.14, .50, .16), STONE, .030, tex="rock"); frame(m, .84, 1.76, DWOOD, y + .01, .15)
        for k in range(5): slab(m, (-.336 + .168 * k, y, 1.035), (.163, .060, 1.75), shade(c, (1.0, 1.14, .92, 1.08, .98)[k]), .010)
        for z in (.46, 1.60):
            m.loft([[Vector((x, y - .032 + e, z + h)) for x, h in ((-.41, -.036), (.20, -.030), (.27, -.055), (.36, 0), (.27, .055), (.20, .030), (-.41, .036))] for e in (0, -.016)], FE, tex="metal"); [m.ball((x, y - .052, z), .013, FEL, (1, .6, 1), 1) for x in (-.34, -.12, .10)]
        slab(m, (0, y - .034, 1.16), (.30, .030, .30), FE, .010, tex="metal"); [slab(m, (-.10 + .10 * k, y - .053, 1.16), (.026, .014, .24), "#15161c", .003, tex="flat") for k in range(3)]     # a shutter to look out of. It's never open
        knob(m, .295, y - .032, .93, .036); m.box((.295, y - .034, .83), (.040, .008, .060), BRASS); m.cyl((.295, y - .040, .838), .010, .010, .008, "#15161c", 8, (90, 0, 0), tex="flat")
        m.loft([[Vector((-.30 + r_ * cos(a), y - .040 - .02 * (k > 0), 2.045 + r_ * sin(a) * .5)) for a in range(0, 181, 20)] for k, r_ in enumerate((.02, .001))], FE, tex="metal", closed=False)

    # ------------------------------------------------ to work with
    @add
    def millstone(m):
        """Two stones that don't get on, and flour where they disagree."""
        m.ao = .46; C = "#b0aa9c"; n = 24; r = random.Random(3)
        for k in range(8): a = 45 * k + 22; M = m.xf((0, 0, 0), (0, 0, a)); m._add([M @ Vector((x * .222, y, z)) for x, y, z in ((-1.06, -.585, .005), (1.06, -.585, .005), (1.02, -.565, .275), (-1.02, -.565, .275), (-.8, -.30, .275), (.8, -.30, .275))], [(0, 1, 2, 3), (3, 2, 5, 4)], shade(STONE, r.uniform(.84, 1.08)), tex="rock")
        m.cyl((0, 0, .05), .53, .53, .22, shade(STONE, .7), 16, base=True, tex="rock"); m.lathe([(.530, .270), (.560, .285), (.560, .370), (.535, .390), (.02, .400)], C, n, tex="rock"); m.lathe([(.555, .378), (.47, .398)], "#efe8d6", n, tex="flat")
        m.lathe([(.440, .405), (.470, .425), (.470, .580), (.445, .605), (.150, .612), (.135, .600), (.128, .50)], shade(C, 1.08), n, tex="rock"); m.lathe([(.476, .470), (.482, .474), (.482, .518), (.476, .522)], FEL, n, tex="metal")
        for k in range(12): a = 30 * k + 8; M = m.xf((0, 0, .6145), (0, 0, a)); m._add([M @ Vector(p) for p in ((.165, -.007, 0), (.425, .030, 0), (.425, .046, 0), (.165, .007, 0))], [(0, 1, 2, 3)], shade(C, .62), tex="flat")
        for a in (45, 135, 225, 315): rod(m, [(.115 * cos(a), .115 * sin(a), .60), (.175 * cos(a), .175 * sin(a), .93)], .013, DWOOD, 6)
        w = [(.075, .650), (.205, .905), (.215, .905), (.215, .940), (.195, .940), (.185, .900)]; m.loft([[Vector((q * sx, q * sy, z)) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for q, z in w], [WOOD, DWOOD, DWOOD, DWOOD, shade(WOOD, .6)], tex="grain", caps=(True, False)); m.ball((0, 0, .895), .175, "#d8b05a", (1, 1, .42), 2, .04, tex="straw")
        m.cyl((.375, 0, .605), .024, .020, .24, DWOOD, 8, base=True); m.lathe([(.024, 0), (.036, .02), (.036, .09), (.024, .11), (.004, .115)], WOOD, 10, (.375, 0, .80))
        m.loft([[Vector((x, y, z)) for x, z in ((-.075, .275 - d), (.075, .275 - d), (.075, .345 - d), (-.075, .345 - d))] for y, d in ((-.50, 0), (-.655, .055))], WOOD, tex="grain"); m.ball((0, -.63, .02), .15, "#f4eedd", (1.1, .75, .42), 2, .04, tex="flat")
    @add
    def tanning_rack(m):
        """The hide doesn't mind. It minded before."""
        m.ao = .34; B = "#7d6248"
        for s in (-1, 1): rod(m, [(s * .46, 0, 0), (s * .445, .005, .65), (s * .455, 0, 1.32)], [.045, .040, .036], dye(B, "bark"), 8, "bark"); rod(m, [(s * .46, .24, 0), (s * .45, .02, 1.02)], [.026, .022], dye(shade(B, .85), "bark"), 6, "bark")
        for z, d in ((1.225, .02), (.20, -.02)): rod(m, [(-.54, -.03, z + d), (0, -.036, z), (.54, -.03, z - d)], [.030, .034, .030], dye(shade(B, 1.12), "bark"), 8, "bark"); [m.ring((s * .455, -.012, z), .050, .011, "#c8b07a", 10, 5, (0, 0, 0), tex="cloth") for s in (-1, 1)]
        H = [(-.13, .32), (-.27, .27), (-.30, .36), (-.235, .50), (-.26, .72), (-.235, .92), (-.315, 1.05), (-.27, 1.13), (-.13, 1.07), (0, 1.14), (.13, 1.08), (.275, 1.12), (.31, 1.03), (.235, .91), (.255, .70), (.23, .49), (.295, .35), (.265, .265), (.12, .325), (0, .27)]; D = dye("#c08a58", "cloth"); E = dye("#8f5f3a", "fur")
        c = (0, .70); ring = lambda k, y: [Vector((c[0] + (x - c[0]) * k, y, c[1] + (z - c[1]) * k)) for x, z in H]; m.loft([ring(.02, -.058), ring(.55, -.052), ring(.86, -.040), ring(1.0, -.028), ring(1.0, -.012), ring(.02, -.010)], [shade(D, 1.18), shade(D, 1.06), D, E, E], tex="cloth")
        for i in (1, 3, 5, 7, 9, 11, 13, 15, 17, 19): x, z = H[i]; t = (x * 1.0, 1.225) if z > 1.0 else ((x, .20) if z < .34 else ((.45 if x > 0 else -.45), z)); rod(m, [(x * .94, -.030, c[1] + (z - c[1]) * .95), (t[0], -.030, t[1])], .0075, "#e0cc98", 5, "cloth")
        m.cyl((.30, -.02, .06), .016, .013, .30, WOOD, 7, (0, 62, 20)); m.loft([[Vector((.44 + x, -.07 + y, z)) for x, z in ((-.03, .02), (.075, .02), (.09, .075), (-.02, .06))] for y in (-.012, .012)], STEEL, tex="metal")
    @add
    def compost_bin(m):
        """It's alive in there. That's the idea."""
        m.ao = .46; r = random.Random(8); c = WOOD
        for x in (-.41, .41):
            for y in (-.36, .36): slab(m, (x, y, .42), (.075, .075, .84), DWOOD, .010)
        for k in range(5):
            z = .10 + .155 * k; [slab(m, (0, s * .385, z), (.90, .026, .120), shade(c, r.uniform(.80, 1.08)), .007, (0, r.uniform(-1.2, 1.2), 0)) for s in ((1, -1) if k < 4 else (1,))]; [slab(m, (s * .435, 0, z), (.026, .80, .120), shade(c, r.uniform(.80, 1.08)), .007, (r.uniform(-1.2, 1.2), 0, 0)) for s in (-1, 1)]
        m.box((0, 0, .33), (.80, .70, .62), "#2c2018", tex="dirt"); m.ball((0, .02, .62), .44, dye("#4a3524", "dirt"), (.92, .80, .42), 2, .09, tex="dirt")
        for x, y, z, k in ((-.20, -.16, .745, "#7a9a3c"), (.18, -.20, .720, "#c8a24a"), (.05, .06, .800, "#8a4a2a"), (-.10, .20, .765, "#5f8a34"), (.27, .10, .730, "#a8b04a"), (-.28, .05, .715, "#b8703a")): a = r.uniform(0, 180); m._add([Vector((x, y, z)) + Vector((cos(a + b) * w, sin(a + b) * w, h)) for b, w, h in ((0, .10, .018), (90, .042, .030), (180, .09, .010), (270, .042, .028))], [(0, 1, 2, 3), (3, 2, 1, 0)], k, tex="flat")
        rod(m, [(.02, -.23, .735), (.12, -.27, .755), (.19, -.24, .742)], [.022, .015, .004], "#e07a2a", 7, "flat"); [m.ball((x, y, z), .040, "#f2ead8", (1, 1, .62), 1, .05, tex="flat") for x, y, z in ((-.05, -.27, .705), (.10, -.10, .775))]; rod(m, bend([(-.13, -.08, .800), (-.08, -.12, .830), (-.03, -.07, .815), (.02, -.03, .835)], 3), .010, "#d8887a", 6, "flat")
        rod(m, [(-.16, .16, .62), (-.21, .20, 1.10), (-.25, .23, 1.46)], .017, "#c9a46a", 7); m.cyl((-.253, .232, 1.475), .017, .017, .15, "#c9a46a", 7, (0, 90, 20))
    @add
    def trough(m):
        """The horse left. The trough has hopes."""
        m.ao = .44; C = STONE
        for x in (-.46, .46): J.stone(m, (x, 0, .095), (.30, .42, .19), shade(C, .86), 3 if x > 0 else 4)
        prof = lambda q, z, k: [Vector((x * (.75 - q), y * (.275 - q), z)) for x, y in ((-1, -.72), (-.93, -1), (.93, -1), (1, -.72), (1, .72), (.93, 1), (-.93, 1), (-1, .72))]
        m.loft([prof(.075, .17, 0), prof(.045, .19, 0), prof(.012, .47, 0), prof(0, .49, 0), prof(0, .525, 0), prof(.012, .540, 0), prof(.080, .540, 0), prof(.095, .520, 0), prof(.115, .30, 0)], [shade(C, .82), C, shade(C, 1.05), shade(C, 1.14), shade(C, 1.2), shade(C, 1.1), shade(C, .7), shade(C, .6)], tex="rock", caps=(True, True))
        m._add([p for p in prof(.10, .462, 0)], [tuple(range(8))], "#5f98b0", tex="flat", lit=True); [m._add([Vector((x + r_ * cos(a), y + r_ * .7 * sin(a), .4645)) for a in range(0, 360, 30)] + [Vector((x + (r_ - .012) * cos(a), y + (r_ - .012) * .7 * sin(a), .4645)) for a in range(0, 360, 30)], [(i, (i + 1) % 12, 12 + (i + 1) % 12, 12 + i) for i in range(12)], "#a8d0dc", tex="flat", ghost=True) for x, y, r_ in ((-.30, .02, .10), (.34, -.03, .065))]
        m._add([Vector((.02 + x, .05 + y, .468 + z)) for x, y, z in ((-.07, 0, .006), (0, .032, .012), (.08, .01, .004), (0, -.030, .010))], [(0, 1, 2, 3)], "#d88a34", tex="flat")
        for x, y, z, r_, s in ((-.62, -.262, .32, .075, (1, .35, 1.3)), (.66, -.20, .50, .060, (1, 1, .5)), (-.10, -.272, .24, .055, (1.6, .3, .8)), (.40, .262, .36, .070, (1.2, .35, 1.1))): m.ball((x, y, z), r_, MOSS, s, 1, .14, tex="grass")
        rod(m, bend([(.66, .235, .555), (.62, .06, .580), (.55, -.05, .53)], 3), .010, FEL, 6, "metal")

    # ------------------------------------------------ post
    @add
    def letterbox(m):
        """Every tent has one now. This one has had a letter."""
        m.ao = .36; rod(m, [(-.012, .01, 0), (.012, .012, .34), (.050, .008, .66)], [.046, .040, .042], dye("#7d6248", "bark"), 8, "bark"); [m.ring((.040, .010, .56 + .016 * k), .047, .009, "#c8b07a", 10, 4, (0, 5, 0), tex="cloth") for k in range(3)]
        M = m.xf((.050, 0, .765), (0, 6, 0)); L = lambda x, y, z: M @ Vector((x, y, z)); r = random.Random(4)
        for k in range(3): m.loft([[L(sx * (.170 - (.006 if k == 1 else 0)), sy * .150, z) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for z in (-.125 + .0835 * k, -.125 + .0835 * k + .079)], shade(WOOD, (.94, 1.08, 1.0)[k]), tex="grain")
        m.loft([[L(x, s, z) for x, z in ((-.170, .125), (.170, .125), (0, .275))] for s in (-.140, .140)], shade(WOOD, .9), tex="grain")
        for s in (-1, 1): shingles(m, M @ m.xf((s * .225, 0, .095), (0, 0, 90 if s > 0 else -90)) @ m.xf((0, 0, 0), (41, 0, 0)), .40, .30, 3, 4, ("#b8483c", "#a03a34", "#c8584a"), 3 + s)
        m.loft([[L(x, y, .305 + z) for x, z in ((-.026, 0), (.026, 0), (0, .022))] for y in (-.205, .205)], "#8a3430", tex="grain")
        m.loft([[L(x, -.151, z) for x, z in ((-.105, .030), (.105, .030), (.105, .070), (-.105, .070))], [L(x, -.156, z) for x, z in ((-.105, .030), (.105, .030), (.105, .070), (-.105, .070))]], "#1a1210", tex="flat"); m.loft([[L(x, -.158 - d, z) for x, z in ((-.115, .068), (.115, .068), (.115, .082), (-.115, .082))] for d in (0, .010)], BRASS, tex="metal")
        N = M @ m.xf((.030, -.170, .055), (28, 8, 0)); m._add([N @ Vector(p) for p in ((-.070, 0, -.02), (.070, 0, -.02), (.070, 0, .085), (-.070, 0, .085))], [(0, 1, 2, 3), (3, 2, 1, 0)], PAPER, tex="flat"); m.ball(tuple(N @ Vector((0, -.004, .045))), .014, "#a8302a", (1, .4, 1), 1, tex="flat")
        for x in (-.062, .062): m.ball(tuple(L(x, -.152, -.045)), .017, "#f2ead6", (1, .5, 1), 1, tex="flat"); m.ball(tuple(L(x + .003, -.161, -.047)), .008, "#1a1210", (1, .5, 1), 1, tex="flat")
    @add
    def goblin_postbox(m):
        """The ears were Grubble's idea, so that it could hear people coming."""
        m.ao = .40; R = dye("#b83430", "metal"); GR = "#7aa045"; rod(m, [(0, .02, 0), (-.022, .022, .38), (-.045, .020, .76)], [.080, .070, .076], dye("#6a4e36", "bark"), 9, "bark"); rock(m, (.10, -.05, .03), .09, STONE, 3); rock(m, (-.11, .06, .025), .07, STONE, 4)
        M = m.xf((-.030, 0, .74), (0, -5, 0)); L = lambda x, y, z: M @ Vector((x, y, z)); arch = lambda q: [(-.235 * q, 0)] + [(.235 * q * -cos(a), .30 + .225 * q * sin(a)) for a in range(0, 181, 20)] + [(.235 * q, 0)]
        m.loft([[L(x, y, z) for x, z in arch(q)] for y, q in ((-.215, .93), (-.200, 1), (.200, 1), (.215, .93))], R, tex="metal"); m.loft([[L(x, y, z) for x, z in arch(1.05)] for y in (-.150, -.118)], shade(R, .72), tex="metal"); m.loft([[L(x, y, z) for x, z in arch(1.05)] for y in (.118, .150)], shade(R, .72), tex="metal")
        m.loft([[L(x * 1.05, y * 1.08, z) for x, y in ((-.24, -.20), (.24, -.20), (.24, .20), (-.24, .20))] for z in (-.022, .012)], shade(R, .66), tex="metal")
        mouth = [(-.150, .285), (-.075, .262), (0, .255), (.075, .262), (.150, .285), (.150, .315), (.075, .300), (0, .294), (-.075, .300), (-.150, .315)]; m.loft([[L(x, y, z) for x, z in mouth] for y in (-.2165, -.2225)], "#1a1210", tex="flat"); m.loft([[L(x * 1.06, -.2175 - d, z + .040) for x, z in mouth[:5] + [(x, z - .012) for x, z in mouth[5:]]] for d in (0, .016)], BRASS, tex="metal")
        for x in (-.085, .085): m.ball(tuple(L(x, -.212, .415)), .036, "#f6f0dc", (1, .45, 1), 2, tex="flat"); m.ball(tuple(L(x + .008, -.227, .410)), .016, "#1a1210", (1, .5, 1), 1, tex="flat")
        N = L(.02, -.2235, .150); note(m, tuple(N), .20, .135, (0, 6, 0), 3)
        for s in (-1, 1): e = [L(s * .225, 0, .300), L(s * .335, -.012, .400), L(s * .490, -.004, .445), L(s * .400, .014, .330), L(s * .300, .010, .235)]; m.loft([[p + Vector((0, d, 0)) for p in e] for d in (-.026, .026)], GR, tex="flat"); m.loft([[p.lerp(e[1], .35) + Vector((0, d, 0)) for p in e] for d in (-.032, -.026)], "#c98a8a", tex="flat")
        m.cyl(tuple(L(.262, .05, .36)), .018, .018, .045, FEL, 8, (0, 90, 0)); rod(m, [L(.285, .05, .355), L(.290, .05, .615)], .012, BRASS, 6, "metal"); m.loft([[L(x, .05 + d, z) for x, z in ((.288, .520), (.420, .535), (.398, .572), (.420, .610), (.288, .618))] for d in (-.010, .010)], GOLD, tex="metal")

    # ------------------------------------------------ far away
    @add
    def lava_pool(m):
        """The lid has come off."""
        m.ao = .30; r = random.Random(6); n = 22; E = [.76 * (1 + .07 * math.sin(k * 1.7) + .05 * math.sin(k * 3.1)) for k in range(n)]; ring = lambda q, z: [Vector((cos(360 * k / n) * E[k] * q, sin(360 * k / n) * E[k] * q, z)) for k in range(n)]
        m.loft([ring(1.22, .0), ring(1.17, .055), ring(1.07, .105), ring(.99, .070), ring(.96, .035)], ["#2c2322", "#3a2c28", "#4a3029", "#6a2a18"], tex="rock", caps=(False, False)); m._add(ring(.98, .045), [tuple(range(n))], "#e8480f", tex="flat", lit=True)
        for k in range(15): a = 24 * k + r.uniform(-7, 7); q = r.uniform(.86, .98); m.ball((cos(a) * q * .93, sin(a) * q * .93, .045), r.uniform(.075, .135), ("#2c2322", "#3a2c28", "#241c1c")[k % 3], (1, 1, .85), 1, .20, tex="rock")
        def blob(x, y, s, z, col, seed, w=1.0): q = random.Random(seed); m._add([Vector((x + cos(40 * i) * s * w * q.uniform(.78, 1.12), y + sin(40 * i) * s * q.uniform(.78, 1.12), z)) for i in range(9)], [tuple(range(9))], col, tex="flat", lit=True)
        blob(.10, .06, .50, .0465, "#ff7a1a", 1, 1.1); blob(-.32, -.26, .25, .0470, "#ff7a1a", 2); blob(.16, .08, .32, .0480, "#ffa52e", 3, 1.15); blob(-.32, -.27, .13, .0485, "#ffb040", 4); blob(.18, .09, .16, .0495, "#ffd768", 5, 1.2)
        for x, y, s, k in ((-.36, .24, .15, 6), (.44, -.22, .13, 7), (.02, -.44, .11, 8), (.40, .38, .10, 9), (-.06, .46, .085, 10)): q = random.Random(k); p = [Vector((x + cos(60 * i) * s * q.uniform(.8, 1.15), y + sin(60 * i) * s * q.uniform(.8, 1.15), 0)) for i in range(6)]; m.loft([[v + Vector((0, 0, .040)) for v in p], [v.lerp(Vector((x, y, 0)), .14) + Vector((0, 0, .064)) for v in p]], "#33262a", tex="rock")
        for x, y, s in ((.24, .02, .062), (-.18, -.20, .045), (.08, .26, .036)): m.ball((x, y, .046), s, "#ff9428", (1, 1, .8), 2, tex="flat", lit=True); m.ball((x - s * .3, y - s * .3, .046 + s * .62), s * .24, "#ffe9a0", (1, 1, .6), 1, tex="flat", lit=True)
    @add
    def black_glass(m):
        """You can see yourself in it, looking worried."""
        m.ao = .34; r = random.Random(4); ores.stone(m, (0, 0, .02), .27, "#23232e", r, 12, (1.05, .95, .55), -.06, .07)
        for x, y, h, q, ax, ay, k in ((-.02, .02, .74, .100, 3, -4, 0), (.17, -.05, .54, .080, 8, 17, 1), (-.18, .05, .50, .076, -7, -19, 2), (.06, .19, .46, .070, -20, 8, 1), (-.07, -.18, .40, .066, 19, -8, 0), (.23, .15, .28, .052, -16, 28, 2), (-.24, -.12, .26, .050, 16, -28, 1)):
            d = (m.xf((0, 0, 0), (ax, ay, 0)) @ Vector((0, 0, 1))).normalized(); c = ("#1c1c28", "#2a2a3c", "#222230")[k]; ores.crystal(m, Vector((x, y, .02)), d, h * .93, q, c, 5, "#5a5a80", "metal")
        for x, y, s, a in ((.30, -.16, .06, 20), (-.30, .16, .05, 70), (.02, -.31, .055, 40)): m.loft([[Vector((x + s * cos(a + b) * w, y + s * sin(a + b) * w, z)) for b in (0, 110, 230)] for z, w in ((-.01, 1.1), (.035, .55))], "#2a2a3c", tex="metal")
    CLAY, CLAY2, TEAL, CREAM = "#c06a3e", "#e8c890", "#2f7f86", "#f0e2c0"
    def jar_(m, prof, col, bands, n=24):
        """A thrown pot, with patterns painted round it. bands: height, how wide, colour, and zigzags or not."""
        at = lambda z: next(a[0] + (b[0] - a[0]) * (z - a[1]) / (b[1] - a[1]) for a, b in zip(prof, prof[1:]) if a[1] <= z <= b[1] and b[1] > a[1]); m.lathe(prof, col, n, tex="flat")
        for z, w, c, zig in bands:
            if zig: k = n; m._add([v for i in range(k) for a0, a1, up in ((360 * i / k, 360 * (i + 1) / k, i % 2),) for v in ((Vector((cos(a0) * (at(z - w / 2) + .004), sin(a0) * (at(z - w / 2) + .004), z - w / 2)), Vector((cos(a1) * (at(z - w / 2) + .004), sin(a1) * (at(z - w / 2) + .004), z - w / 2)), Vector((cos((a0 + a1) / 2) * (at(z + w / 2) + .004), sin((a0 + a1) / 2) * (at(z + w / 2) + .004), z + w / 2))))], [(3 * i, 3 * i + 1, 3 * i + 2) for i in range(k)], c, tex="flat", ghost=True)
            else: m.lathe([(at(z - w / 2) + .0035, z - w / 2), (at(z) + .0045, z), (at(z + w / 2) + .0035, z + w / 2)], c, n, tex="flat")
    @add
    def sands_jar(m):
        """It has been empty since the drought. It's been told not to worry."""
        m.ao = .40; jar_(m, [(.150, 0), (.170, .015), (.215, .10), (.300, .26), (.348, .44), (.338, .56), (.270, .70), (.180, .79), (.150, .84), (.158, .90), (.196, .945), (.200, .965), (.180, .972), (.140, .94), (.130, .84)], CLAY, ((.500, .112, CREAM, False), (.500, .086, TEAL, True), (.415, .022, TEAL, False), (.580, .022, TEAL, False), (.640, .055, CLAY2, True), (.150, .020, CLAY2, False)))
        for s in (-1, 1): rod(m, bend([(s * .150, 0, .895), (s * .285, 0, .905), (s * .335, 0, .790), (s * .262, 0, .690)], 3), [.020, .023, .024, .024, .024, .024, .024, .024, .023, .026], shade(CLAY, .94), 8, "flat")
        m.cyl((0, 0, .86), .135, .135, .01, "#2a1a14", 16, tex="flat")
    @add
    def big_pot(m):
        """Whatever grew in this has gone for a walk."""
        m.ao = .46; T = "#b8653e"; jar_(m, [(.400, 0), (.430, .02), (.520, .30), (.598, .62), (.628, .84), (.700, .855), (.745, .880), (.755, .985), (.748, 1.090), (.725, 1.118), (.640, 1.118), (.612, 1.09), (.590, .95)], T, ((.42, .030, shade(T, .78), False), (.56, .150, shade(T, 1.16), True), (.70, .030, shade(T, .78), False), (.985, .040, shade(T, 1.18), False)), 28)
        for k in range(10): a = 36 * k; m.ball((cos(a) * .752, sin(a) * .752, .985), .030, shade(T, 1.22), (1, 1, 1), 1, tex="flat")
        m.lathe([(.605, .965), (.30, .985), (.004, .980)], dye("#4a3423", "dirt"), 20, tex="dirt"); r = random.Random(3)
        for k in range(9): a = 2.4 * k; q = .13 * math.sqrt(k); m.ball((math.cos(a) * q, math.sin(a) * q, .985), r.uniform(.03, .06), ("#5a4230", "#6a5a48")[k % 2], (1, 1, .6), 1, .2, tex="dirt")
        for x, y, z, r_, s in ((-.34, -.42, .30, .13, (1, .4, 1.2)), (.50, -.12, .16, .11, (.45, 1, 1.0))): m.ball((x, y, z), r_, MOSS, s, 1, .15, tex="grass")
    @add
    def sands_lantern(m):
        """A light for people who said they'd be back before dark."""
        m.ao = .36; S2 = "#c9a878"
        for z, w, h in ((.045, .44, .09), (.125, .33, .08)): slab(m, (0, 0, z), (w, w, h), shade(S2, 1.0 + z), .018, tex="rock")
        rod(m, bend([(0, 0, .14), (.004, 0, 1.10), (-.010, 0, 1.80), (.055, 0, 2.08), (.20, 0, 2.145), (.325, 0, 2.090), (.342, 0, 1.985)], 3), .026, "#4a3426", 9); [m.lathe([(.030, 0), (.038, .010), (.038, .034), (.030, .044)], BRASS, 12, (0, 0, z)) for z in (.20, 1.02, 1.62)]
        rod(m, bend([(.010, 0, 1.66), (.12, 0, 1.78), (.10, 0, 1.96), (.055, 0, 2.05)], 3), .013, "#4a3426", 6); m.ring((.342, 0, 1.965), .024, .006, FE, 10, 5, (90, 0, 0))
        x = .342; m.lathe([(.006, 1.945), (.018, 1.930), (.020, 1.905), (.050, 1.885), (.118, 1.835), (.140, 1.815), (.134, 1.805)], BRASS, 16, (x, 0, 0)); m.lathe([(.096, 1.590), (.104, 1.60), (.104, 1.805), (.096, 1.812)], "#ffd678", 16, (x, 0, 0), mat="glow"); m.lathe([(.004, 1.505), (.022, 1.520), (.026, 1.540), (.090, 1.565), (.128, 1.585), (.128, 1.602), (.100, 1.606)], BRASS, 16, (x, 0, 0))
        for k in range(8): a = 45 * k; rod(m, [(x + .114 * cos(a), .114 * sin(a), 1.596), (x + .118 * cos(a), .118 * sin(a), 1.812)], .0075, BRASS, 5, "metal")
        m.ring((x, 0, 1.705), .116, .007, BRASS, 16, 4)
        for k in range(3): rod(m, [(x + .02 * (k - 1), 0, 1.51), (x + .026 * (k - 1), 0, 1.44 - .02 * (k % 2))], .006, "#a8403a", 4, "cloth")

    # ------------------------------------------------ to be looked at
    @add
    def la_plinth(m):
        """Something important is going to stand here, as soon as anybody does something important."""
        m.ao = .42; W = "#d8d2c4"; C = "#c2bcb0"; Q = lambda h, z: [Vector((x * h, y * h, z)) for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        m.loft([Q(.470, 0), Q(.480, .012), Q(.480, .130), Q(.466, .144), Q(.420, .150), Q(.418, .185), Q(.395, .215), Q(.366, .230), Q(.362, .690), Q(.380, .705), Q(.400, .725), Q(.418, .750), Q(.440, .760), Q(.440, .845), Q(.428, .860)], [C, C, C, W, W, C, W, W, C, W, C, W, W, W], tex="rock")
        for a in (0, 90, 180, 270): M = m.xf((0, 0, 0), (0, 0, a)); m.loft([[M @ Vector((sx * w, -.3635 - d, .460 + sz * h)) for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for w, h, d in ((.290, .175, 0), (.290, .175, .014), (.262, .148, .014), (.255, .140, .002))], [C, W, C], tex="rock")
        slab(m, (0, -.372, .460), (.36, .018, .150), BRASS, .006, tex="metal"); [m.box((0, -.3825, .495 - .034 * k), ((.26, .18, .22)[k], .003, .010), "#6a5020", tex="flat") for k in range(3)]; [m.ball((sx * .160, -.382, .460 + sz * .058), .009, shade(BRASS, .8), sub=1) for sx in (-1, 1) for sz in (-1, 1)]
        for s in (-1, 1):
            for k in range(5): a = 200 - 34 * k if s < 0 else -20 + 34 * k; p = Vector((s * .012 + .078 * cos(a) * 1, -.380, .640 + .040 * sin(a))); m.ball(tuple(p), .020, GOLD, (1.5, .5, .7), 1, 0, (0, -a - 60 * s, 0))
    @add
    def lot_sign(m):
        """The offer is still open. So is the ditch."""
        m.ao = .34; P2 = dye("#efe6cf", "flat")
        for s in (-1, 1): slab(m, (s * .30, .010, .62), (.052, .046, 1.24), DWOOD, .008, (0, s * -1.2, 0))
        slab(m, (0, -.028, .985), (.74, .030, .47), shade(P2, .84), .008, (0, 2, 0), tex="grain"); [slab(m, (x, -.040, .985), (.030, .034, .50), WOOD, .006, (0, 2, 0)) for x in (-.365, .365)]; [slab(m, (0, -.040, z), (.76, .034, .030), WOOD, .006, (0, 2, 0)) for z in (.750, 1.220)]
        M = m.xf((0, 0, 0), (0, 2, 0)); q = lambda x, z, w, h, c: m._add([M @ Vector((x + a * w / 2, -.0475, z + b * h / 2)) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))], [(0, 1, 2, 3)], c, tex="flat"); q(0, 1.130, .56, .080, "#b03a34"); q(-.09, 1.130, .005, .001, "#b03a34"); [q(x, 1.130, w, .018, "#f2ead6") for x, w in ((-.17, .13), (-.01, .09), (.15, .16))]
        for k, (w, x) in enumerate(((.50, 0), (.42, -.04), (.30, -.10))): q(x, 1.045 - .048 * k, w, .015, INK)
        q(.19, .850, .16, .105, "#6a9a5a"); q(.19, .880, .16, .045, "#a8cce0"); q(.215, .862, .050, .040, "#c87a4a"); m._add([M @ Vector((.215 + x, -.0485, .882 + z)) for x, z in ((-.034, 0), (.034, 0), (0, .026))], [(0, 1, 2)], "#7a3a30", tex="flat"); q(-.15, .845, .24, .070, "#d8a43c"); q(-.15, .845, .18, .014, INK)
        for s in (-1, 1): m.loft([[Vector((s * x, y, 1.262 + z)) for x, z in ((0, .052), (.44, 0), (.44, .020), (0, .074))] for y in (-.085, .055)], shade(DWOOD, 1.1), tex="grain")
    @add
    def star_stone(m):
        """Grumbold chews his words before he writes them down."""
        m.ao = .40; r = random.Random(12); M = m.xf((0, 0, 0), (-6, 3, 0)); out = [(-.245, -.06), (-.285, .16), (-.265, .40), (-.185, .575), (-.03, .655), (.12, .625), (.225, .50), (.272, .28), (.255, .06), (.235, -.06)]
        ring = lambda k, y: [M @ Vector((x * k + (1 - k) * 0, y, .28 + (z - .28) * k)) for x, z in out]; m.loft([ring(.88, -.125), ring(.97, -.105), ring(1.0, -.05), ring(1.0, .05), ring(.90, .11)], [shade(STONE, 1.18), shade(STONE, 1.08), STONE, shade(STONE, .88)], tex="rock")
        def star(x, z, s, c, y=-.131): m._add([M @ Vector((x + s * (1 if i % 2 == 0 else .42) * sin(36 * i), y, z + s * (1 if i % 2 == 0 else .42) * cos(36 * i))) for i in range(10)] + [M @ Vector((x, y - .020, z))], [((i + 1) % 10, i, 10) for i in range(10)], [shade(c, (1.18, .84)[i % 2]) for i in range(10)], tex="metal")
        star(-.01, .430, .125, GOLD); [star(-.135 + .125 * k, .240, .046, GOLD if k < 2 else shade(STONE, .62)) for k in range(3)]
        for k, w in enumerate((.32, .25, .29)): m._add([M @ Vector((x, -.1285, .150 - .050 * k + z)) for x, z in ((-w / 2, -.008), (w / 2, -.010), (w / 2, .008), (-w / 2, .010))], [(0, 1, 2, 3)], shade(STONE, .50), tex="flat")
        m.ball((-.215, -.055, .035), .085, MOSS, (1.1, .8, .8), 1, .15, tex="grass"); m.ball((.235, .02, .030), .070, MOSS, (1, .9, .7), 1, .15, tex="grass"); m.ball((.02, .02, .640), .055, MOSS, (1.6, 1, .5), 1, .15, tex="grass")
    @add
    def boot_case(m):
        """The left one. The museum has written to the right one, and is waiting to hear."""
        m.ao = .40; c = WOOD; d = DWOOD; y = .05; slab(m, (0, y, .055), (.98, .58, .11), d, .014); slab(m, (0, y, .43), (.90, .50, .66), shade(c, .9), .010); [J.panel(m, x, y - .268, .43, .42, .60, c) for x in (-.215, .215)]; slab(m, (0, y, .785), (.98, .58, .060), d, .014)
        for sx in (-1, 1):
            for sy in (-1, 1): slab(m, (sx * .435, y + sy * .235, 1.18), (.040, .040, .75), d, .006)
        slab(m, (0, y, 1.565), (.98, .58, .050), d, .012); slab(m, (0, y, 1.602), (.86, .46, .030), shade(d, 1.1), .010); slab(m, (0, y + .245, 1.18), (.84, .012, .72), "#2f4a4a", .002, tex="cloth"); m.cyl((0, y, .815), .24, .22, .045, dye("#7a2f3a", "cloth"), 22, base=True, tex="cloth")
        L = "#5a3a26"; Y = y; B = lambda x, z, rx, ry: [Vector((x + p.x, Y + p.y, z)) for p in oval((0, 0, 0), rx, ry, 14, 2.6)]; m.loft([B(.02, .862, .150, .062), B(.022, .895, .152, .064), B(.018, .930, .143, .061), B(-.015, .965, .108, .058), B(-.055, 1.005, .070, .056), B(-.066, 1.070, .062, .055), B(-.066, 1.150, .066, .058), B(-.066, 1.225, .072, .062)], [L, L, shade(L, 1.1), shade(L, 1.05), L, shade(L, 1.06), L], tex="cloth", caps=(True, True)); m.loft([B(.02, .858, .160, .068), B(.02, .878, .160, .068)], "#2c1c14", tex="flat"); m.loft([[Vector((-.085 + x * .052, Y + y_ * .050, z)) for x, y_ in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for z in (.832, .862)], "#2c1c14", tex="flat")
        m.loft([B(-.066, 1.212, .076, .066), B(-.066, 1.232, .076, .066)], shade(L, .7), tex="cloth"); [rod(m, [(.012 - .024 * k, Y - .046, .975 + .030 * k), (-.010 - .020 * k, Y - .062 + .002 * k, .990 + .030 * k), (.004 - .024 * k, Y + .030, .992 + .030 * k)], .006, "#d8c090", 4, "cloth") for k in range(3)]; m.ball((.135, Y - .010, .905), .020, "#e8b8a0", (1, 1, .9), 1, tex="flat")      # a toe
        slab(m, (0, y - .296, .725), (.52, .014, .085), BRASS, .005, tex="metal"); [m.box((0, y - .3045, .742 - .028 * k), ((.38, .26)[k], .003, .010), "#5a4418", tex="flat") for k in range(2)]
        for x, z, w in ((-.30, 1.36, .035), (-.24, 1.32, .016)): M = m.xf((x, y - .252, z), (0, 32, 0)); m._add([M @ Vector((a * w / 2, 0, b * .11)) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))], [(0, 1, 2, 3)], "#dff0f0", tex="flat", ghost=True)       # glass

    # ------------------------------------------------ birds and candles
    def post(m): slab(m, (0, 0, .055), (.17, .17, .11), DWOOD, .014); m.loft([[Vector((x * w, y * w, z)) for x, y in ((-1, -.7), (-.7, -1), (.7, -1), (1, -.7), (1, .7), (.7, 1), (-.7, 1), (-1, .7))] for w, z in ((.060, .10), (.050, 1.0), (.046, 1.96))], WOOD, tex="grain"); slab(m, (.205, 0, 1.915), (.56, .055, .065), DWOOD, .008); rod(m, [(.035, 0, 1.62), (.215, 0, 1.885)], .020, DWOOD, 6); m.lathe([(.058, 1.95), (.064, 1.965), (.040, 2.0), (.004, 2.02)], DWOOD, 10); m.cyl((.40, 0, 1.845), .008, .008, .085, FE, 6); m.ring((.40, 0, 1.800), .018, .006, FE, 10, 5, (90, 0, 0)); note(m, (0, -.0525, 1.36), .070, .090, (0, -3, 0), 2)
    def birdhouse(m, home):
        post(m); X = .40; c = "#c08a54"
        for k in range(4): m.loft([[Vector((X + sx * (.172 - .005 * (k % 2)), sy * .155, z)) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for z in (1.225 + .083 * k, 1.225 + .083 * k + .080)], shade(c, (1.0, .92, 1.07, .96)[k]), tex="grain")
        m.loft([[Vector((X + x, s, z)) for x, z in ((-.170, 1.555), (.170, 1.555), (0, 1.715))] for s in (-.152, .152)], shade(c, 1.04), tex="grain"); slab(m, (X, -.012, 1.212), (.42, .40, .026), DWOOD, .006)
        for s in (-1, 1): shingles(m, m.xf((X + s * .235, 0, 1.500), (0, 0, 90 if s > 0 else -90)) @ m.xf((0, 0, 0), (44, 0, 0)), .42, .325, 3, 4, ("#8a3f34", "#7a352c", "#9a4c3e"), 5 + s)
        m.loft([[Vector((X + x, y, 1.728 + z)) for x, z in ((-.028, 0), (.028, 0), (0, .024))] for y in (-.215, .215)], "#6a2c26", tex="grain"); m.lathe([(.050, 0), (.062, .006), (.062, .016), (.048, .020)], DWOOD, 16, (X, -.150, 1.470), (90, 0, 0)); m.cyl((X, -.1575, 1.470), .050, .050, .006, "#140e0a", 16, (90, 0, 0), tex="flat"); m.cyl((X, -.205, 1.375), .010, .009, .11, DWOOD, 7, (90, 0, 0))
        slab(m, (X, -.178, 1.262), (.24, .055, .045), DWOOD, .006); [m.ball((X - .09 + .045 * k, -.184, 1.300), .022, ("#d8584a", "#f0d060", "#e8a0b8")[k % 3], sub=1, tex="flat") for k in range(5)]; m.box((X + .115, -.157, 1.40), (.045, .006, .055), PAPER, (0, 6, 0), tex="flat")
        if home:        # looking out to see who it is
            b, w, y = "#4a80c0", "#f0ead8", "#e8c840"; Y = -.250; m.loft([[Vector((X + p.x, Y + dy, z + p.y)) for p in oval((0, 0, 0), q, q * 1.05, 12)] for dy, z, q in ((.115, 1.435, .020), (.085, 1.440, .052), (.020, 1.447, .070), (-.040, 1.455, .066), (-.085, 1.470, .040))], [b, b, y, y], tex="flat"); m.ball((X, Y - .058, 1.540), .056, b, sub=2, tex="flat"); m.ball((X, Y - .070, 1.528), .048, w, (1, .9, .8), 2, tex="flat"); m.cyl((X, Y - .128, 1.530), .012, .001, .034, "#3a3228", 6, (90, 0, 0), tex="flat"); [m.ball((X + s * .030, Y - .104, 1.546), .009, "#14100c", sub=1, tex="flat") for s in (-1, 1)]; [m.loft([[Vector((X + s * (.066 + e), Y + u, z)) for u, z in ((-.045, 1.48), (.030, 1.49), (.125, 1.435), (.040, 1.415), (-.035, 1.425))] for e in (0, .014)], shade(b, .74), tex="flat") for s in (-1, 1)]; m.loft([[Vector((X + x, u, z)) for x in (-.022, .022)] + [Vector((X + x, u, z - .010)) for x in (.022, -.022)] for u, z in ((Y + .10, 1.435), (Y + .205, 1.400))], shade(b, .7), tex="flat"); [rod(m, [(X + s * .020, Y + .01, 1.395), (X + s * .020, Y + .015, 1.378)], .006, "#8a6a4a", 4, "flat") for s in (-1, 1)]
    add(post, "tr_perch"); add(lambda m: birdhouse(m, False), "tr_perch_house"); add(lambda m: birdhouse(m, True), "tr_perch_full")
    def shrine(m, lit):
        """For whoever sees to it that people get where they're going."""
        m.ao = .46; C = "#aaa498"; J.stone(m, (0, -.01, .065), (.96, .72, .13), shade(STONE, .9), 5); J.stone(m, (0, .02, .180), (.80, .58, .11), STONE, 6)
        for s in (-1, 1): slab(m, (s * .245, .05, .680), (.135, .40, .92), C, .018, tex="rock"); slab(m, (s * .245, -.155, .290), (.165, .045, .14), shade(C, .9), .010, tex="rock"); slab(m, (s * .245, -.155, 1.000), (.165, .045, .060), shade(C, 1.1), .010, tex="rock")
        slab(m, (0, .215, .680), (.40, .060, .92), "#5f584e", .004, tex="rock"); m.loft([[Vector((x, y, z)) for x, z in [(-.312, 1.14), (-.312, .99)] + [(-.180 * cos(a), .985 + .125 * sin(a)) for a in range(0, 181, 22)] + [(.312, .99), (.312, 1.14)]] for y in (-.150, .245)], shade(C, 1.05), tex="rock")
        m.loft([[Vector((x, y, z)) for x, z in ((-.330, 1.14), (.330, 1.14), (0, 1.40))] for y in (-.150, .245)], C, tex="rock"); m.ring((0, -.156, 1.235), .052, .010, shade(C, .66), 14, 5, (90, 0, 0), tex="rock")
        for s in (-1, 1): shingles(m, m.xf((s * .465, .045, 1.065), (0, 0, 90 if s > 0 else -90)) @ m.xf((0, 0, 0), (38.5, 0, 0)), .62, .580, 4, 5, ("#7a4038", "#6a3630", "#8a4c42"), 7 + s, .020)
        m.loft([[Vector((x, y, 1.430 + z)) for x, z in ((-.040, 0), (.040, 0), (.018, .038), (-.018, .038))] for y in (-.285, .375)], "#5a2e28", tex="grain")
        slab(m, (0, -.03, .395), (.36, .34, .075), shade(C, 1.12), .010, tex="rock"); h = .175 if lit else .110; m.lathe([(.058, 0), (.052, .012), (.048, h * .7), (.052, h * .78), (.040, h), (.006, h - .008)], "#f2e6c4", 12, (0, -.09, .432), tex="flat"); m.cyl((0, -.09, .432 + h + .010), .004, .004, .030, "#2a1c14", 5)
        for x, y, k, z in ((-.36, -.27, "#d88aa8", .24), (.35, -.28, "#e8c050", .24), (-.25, -.31, "#e8e0f0", .235)):
            for q in range(5): a = 72 * q; m.ball((x + .034 * cos(a), y + .034 * sin(a), z + .012), .024, k if lit else mix(k, "#7a6a58", .7), (1, 1, .55), 1, tex="flat")
            m.ball((x, y, z + .022), .016, "#e8b030" if lit else "#6a5a44", sub=1, tex="flat")
        m.cyl((.20, -.27, .236), .032, .030, .012, GOLD, 12); m.cyl((.235, -.31, .236), .032, .030, .012, "#c8783a", 12)
        if lit: m.flame((0, -.09, .432 + h - .004), .036, .150)
    add(lambda m: shrine(m, False), "tr_shrine"); add(lambda m: shrine(m, True), "tr_shrine_lit")

    # ------------------------------------------------ out of the ground
    @add
    def mine_cart(m):
        """It pulls to the left. Everybody has written in about it."""
        m.ao = .44; R = dye("#8a5238", "metal"); Q = lambda x, y, z: [Vector((sx * x, sy * y, z)) for sx, sy in ((-1, -.86), (-.82, -1), (.82, -1), (1, -.86), (1, .86), (.82, 1), (-.82, 1), (-1, .86))]
        m.loft([Q(.300, .440, .275), Q(.330, .480, .295), Q(.445, .605, .745), Q(.462, .622, .750), Q(.462, .622, .795), Q(.425, .585, .795), Q(.405, .565, .700)], [shade(R, .7), R, FEL, FE, FE, shade(R, .5)], tex="metal", caps=(True, True))
        for y in (-.36, 0, .36): [m.loft([[Vector((s * (.330 + .1165 * t + o), y * (1 + .25 * t) + e, .300 + .440 * t)) for o, e in ((.002, -.026), (.022, -.022), (.022, .022), (.002, .026))] for t in (0, 1)], FE, tex="metal") for s in (-1, 1)]; [m.ball((s * (.352 + .1165 * t), y * (1 + .25 * t), .300 + .440 * t), .014, FEL, sub=1) for s in (-1, 1) for t in (.15, .85)]
        for y in (-.30, .30): m.cyl((0, y, .165), .026, .026, .86, FE, 8, (0, 90, 0)); slab(m, (0, y, .245), (.52, .10, .070), DWOOD, .010)
        for s in (-1, 1):
            for y in (-.30, .30): m.ring((s * .385, y, .165), .135, .024, FEL, 18, 6, (0, 90, 0)); m.lathe([(.022, -.036), (.048, -.030), (.048, .030), (.022, .036)], FE, 10, (s * .385, y, .165), (0, 90, 0)); [slab(m, (s * .385, y, .165), (.022, .240, .030), FE, .005, (a, 0, 0), "metal") for a in (0, 60, 120)]
        r = random.Random(9); m.box((0, 0, .72), (.80, 1.10, .06), "#17161a", tex="flat")
        for k in range(13): a = 2.4 * k; q = .120 * math.sqrt(k); ores.stone(m, (math.cos(a) * q * .85, math.sin(a) * q * 1.18, .775 + .085 * max(0, 1 - q * 2.3)), r.uniform(.105, .150), ("#2a2a32", "#33333d", "#24242b")[k % 3], r, 8, (1, 1, .85), -.2, .07)
        rod(m, bend([(0, -.61, .70), (0, -.72, .80), (0, -.70, .95)], 3), .018, FE, 7, "metal"); m.cyl((0, -.70, .965), .020, .020, .30, WOOD, 8, (0, 90, 0))
    @add
    def ore_heap(m):
        """Sorted, by somebody who was guessing."""
        m.ao = .44; r = random.Random(5); C = ("#5e534c", "#6a5a50", "#544e50", "#74685c"); O = ("#c8703a", "#96402a", "#c9ccd0", "#f2be28", "#33333c")
        for k in range(15):
            lay = 0 if k < 8 else (1 if k < 13 else 2); a = 360 * k / (8, 5, 2)[lay] + 20 * lay; q = (.40, .20, .06)[lay]; at = Vector((cos(a) * q * 1.05, sin(a) * q, (.10, .30, .47)[lay] + r.uniform(-.02, .02))); s = r.uniform(.155, .215) * (1, .96, .86)[lay]; raw = ores.stone(m, at, s, C[k % 4], r, 11, (1, 1, .86), -.6 if lay else -at.z - .01, .06)
            if k % 2 == 0: ores.seam(m, raw, at, (r.uniform(-1, 1), r.uniform(-1, 1), 1), r.uniform(-.03, .05), .034, O[(k // 2) % 5], r, .016)
        for k in range(8): a = 2.4 * k + 1; q = r.uniform(.50, .62); rock(m, (math.cos(a) * q, math.sin(a) * q, .02), r.uniform(.035, .06), C[k % 4], 20 + k)
        rod(m, [(.30, -.36, .30), (.44, -.52, .72)], .016, WOOD, 7); m.loft([[Vector((.265 + x, -.325 + y, z)) for x, y in ((-.075, .03), (.085, -.05), (.085, -.035), (-.075, .045))] for z in (.13, .32)], STEEL, tex="metal")
