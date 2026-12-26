"""The course in the treetops, roots and lilies, the hearthstones of the other towns, salt pans, and a gate with a pipe behind it. Everything faces -y."""

def props(P, g):
    import math, random, ores
    from types import SimpleNamespace
    from mathutils import Vector
    from blender_lib import dye, oval, tube, bend, mix
    WOOD, DWOOD, STONE, DSTONE, IRON, shade = g["WOOD"], g["DWOOD"], g["STONE"], g["DSTONE"], g["IRON"], g["shade"]
    J = SimpleNamespace(**g["JOINERY"]); add, slab, sheet, sin, cos = J.add, J.slab, J.sheet, J.sin, J.cos
    BRASS, GOLD, FE, FEL = J.BRASS, J.GOLD, J.FE, J.FEL; ROPE = "#c8b07a"; ROOT = "#6d5540"; PAPER = "#f2ead6"; INK = "#3a2a1a"; LEAF = "#5a9436"
    SQ = ((-1, -1), (1, -1), (1, 1), (-1, 1))
    def rod(m, pts, r, col, n=7, tex="grain"): m.loft(tube(pts, r if isinstance(r, list) else [r] * len(pts), n), col, tex=tex)
    def branch(m, pts, r0, r1, col=ROOT, n=8, k=3): q = bend(pts, k); rod(m, q, [r0 + (r1 - r0) * i / (len(q) - 1) for i in range(len(q))], dye(col, "bark"), n, "bark"); return q
    def leaves(m, at, n, s, seed=1, col=LEAF):
        r = random.Random(seed); at = Vector(at)
        for k in range(n):
            a = r.uniform(0, 360); e = r.uniform(-20, 55); d = Vector((cos(a) * cos(e), sin(a) * cos(e), sin(e))); p = at + d * s * r.uniform(.15, .7); l = s * r.uniform(.55, .95); u = d.cross(Vector((0, 0, 1))).normalized() * l * .26; dn = Vector((0, 0, -l * .22)); m._add([p, p + d * l * .45 + u, p + d * l + dn, p + d * l * .45 - u], [(0, 1, 2, 3), (3, 2, 1, 0)], shade(col, r.uniform(.78, 1.25)), "leaf", tex="fur")
    def boards(m, x, y0, y1, n, z, col=WOOD, tilt=0.0, seed=2):
        r = random.Random(seed)
        for i in range(n): a, b = y0 + (y1 - y0) * i / n + .008, y0 + (y1 - y0) * (i + 1) / n - .008; dz = tilt * ((a + b) / 2 - y1); w = x + r.uniform(-.03, .03); m.loft([[Vector((s * w, y, z + dz + e)) for y, e in ((a, -.032), (b, -.032), (b, .032), (a, .032))] for s in (-1, 1)], shade(col, r.uniform(.84, 1.10)), tex="grain")
    def lash(m, p, r, n=3, rot=(0, 0, 0)): [m.ring((p[0], p[1], p[2] + .032 * (k - (n - 1) / 2)), r, .014, ROPE, 11, 5, rot, tex="cloth") for k in range(n)]

    # ------------------------------------------------ up in the trees
    @add
    def tree_rope(m):
        """One rope for your feet, and one for your hands. Don't mix them up."""
        m.ao = .42; boards(m, .30, -.10, .50, 4, .06); [m.loft([[Vector((s * .22 + a * .03, y, .0 + b * .03 + .0)) for a, b in SQ] for y in (-.08, .48)], DWOOD, tex="grain") for s in (-1, 1)]; branch(m, [(0, .34, .06), (.02, .35, .8), (-.02, .33, 1.70)], .105, .078); lash(m, (0, .335, 1.45), .092, 4); lash(m, (0, .34, .15), .110, 3); leaves(m, (0, .34, 1.68), 9, .26, 3)
        rod(m, bend([(0, .26, 1.46), (0, -.70, 1.30), (0, -2.14, 1.20)], 3), .020, ROPE, 6, "cloth"); q = bend([(0, .24, .15), (0, -.70, .10), (0, -1.80, .09)], 4); rod(m, q, .034, ROPE, 7, "cloth"); [m.ring(tuple(Vector(p)), .036, .008, shade(ROPE, .8), 8, 4, (78, 0, 14), tex="cloth") for p in q[1:-1:2]]; [rod(m, [(0, y, 1.38 + .10 * (y + .2)), (0, y - .02, .12)], .009, shade(ROPE, .9), 4, "cloth") for y in (-.42, -1.06)]
    @add
    def tree_leap(m):
        """The run-up's fine. It's the rest."""
        m.ao = .44; boards(m, .46, -1.08, .38, 9, .14, WOOD, .07, 4); [m.loft([[Vector((s * .34 + a * .035, y, .055 + b * .035 + .07 * (y - .38))) for a, b in SQ] for y in (-1.0, .36)], DWOOD, tex="grain") for s in (-1, 1)]; [rod(m, [(s * .34, .30, .10), (s * .34, .30, .0)], .05, DWOOD, 7) for s in (-1, 1)]; [branch(m, [(s * .43, .36, .02), (s * .435, .365, .55), (s * .42, .36, 1.10)], .056, .040, ROOT, 7, 2) for s in (-1, 1)]; [lash(m, (s * .43, .36, .16), .060, 2) for s in (-1, 1)]; rod(m, bend([(-.43, .36, .96), (0, .36, .90), (.43, .36, .96)], 3), .015, ROPE, 5, "cloth"); [m.ring((s * .43, .36, .96), .052, .012, ROPE, 9, 4, tex="cloth") for s in (-1, 1)]
        sheet(m, [[(.45 + .38 * i / 5, .36 + .035 * math.sin(i * 1.3) * i / 5, 1.08 - .24 * (1 - v) * (1 - i / 5) - .12 * i / 5) for i in range(6)] for v in (0, .5, 1)], dye("#d0503a", "cloth")); [m._add([Vector((x, y, .176 + .07 * (y - .38))) for x, y in ((-.06, y0 - .10), (.06, y0 - .10), (.06, y0 + .02), (.14, y0 + .02), (0, y0 + .16), (-.14, y0 + .02), (-.06, y0 + .02))], [(0, 1, 2, 3, 4, 5, 6)], "#f0e2b8", tex="flat") for y0 in (-.45,)]
    @add
    def tree_branch(m):
        """It has held everybody so far, and one cow."""
        m.ao = .48; B = "#6d5238"; q = branch(m, [(0, .42, .06), (.05, -.55, .17), (-.05, -1.60, .12), (.04, -2.78, .12)], .27, .065, B, 10, 5); r = random.Random(5)
        for y, s, l in ((-.70, 1, .74), (-1.40, -1, .78), (-2.05, 1, .62), (-2.40, -1, .48)): e = branch(m, [(0, y, .16), (s * l * .55, y - .24, .30), (s * l, y - .50, .44)], .062, .018, B, 6, 2); branch(m, [Vector(e[2]), Vector(e[2]) + Vector((s * .12, .16, .16))], .026, .010, B, 5, 1); leaves(m, e[-1], 13, .30, int(s * 10 + y * 7) + 40); leaves(m, Vector(e[2]) + Vector((s * .12, .16, .18)), 6, .20, int(y * 9) + 60)
        for y, x in ((-.25, .13), (-1.05, -.06), (-1.75, .03)): m.ball((x, y, .255 if y > -.5 else .245), .10, "#6f9440", (1.1, 1.5, .28), 1, .15, tex="grass")
        [m.lathe([(.004, .02), (.045, .010), (.05, 0), (.01, -.006)], ["#b8683a", "#e0b888", "#f0e2c0"], 8, (s * .17, y, .17), (0, 50 * s, 0), tex="flat") for s, y in ((1, -.42), (-1, -.85))]; m.ring((0, .16, .11), .265, .016, "#4a3626", 14, 5, (90, 0, 0), tex="bark")
    @add
    def tree_net(m):
        """You could go round, if there was a round."""
        m.ao = .34; [branch(m, [(s * .74, 0, 0), (s * .76, .01, 1.2), (s * .73, 0, 2.40)], .088, .062, ROOT, 8, 3) for s in (-1, 1)]; branch(m, [(-.84, 0, 2.30), (0, .01, 2.34), (.84, 0, 2.30)], .055, .050, ROOT, 7, 2); [lash(m, (s * .74, 0, 2.31), .078, 4) for s in (-1, 1)]; X = lambda i, z: -.60 + .24 * i + .022 * math.sin(z * 4 + i * 2.1); Y = lambda i, k: -.030 - .035 * math.sin(math.pi * k / 7) * math.sin(math.pi * (i + .5) / 6)
        for i in range(6): rod(m, [(X(i, .16 + .305 * k), Y(i, k), .16 + .305 * k) for k in range(8)], .015, shade(ROPE, (1, .9, 1.06)[i % 3]), 5, "cloth"); m.ring((X(i, 2.3), 0, 2.33), .060, .014, ROPE, 9, 4, (0, 90, 0), tex="cloth")
        for k in range(1, 7): z = .16 + .305 * k; rod(m, [(-.74, 0, z)] + [(X(i, z), Y(i, k), z - .018 * math.sin(math.pi * (i + .5) / 6)) for i in range(6)] + [(.74, 0, z)], .014, shade(ROPE, (1.05, .92)[k % 2]), 5, "cloth"); [m.ball((X(i, z), Y(i, k) - .008, z - .012), .024, shade(ROPE, .85), sub=1, tex="cloth") for i in range(6)]; [m.ring((s * .745, 0, z), .080, .011, ROPE, 9, 4, tex="cloth") for s in (-1, 1)]
        leaves(m, (.70, 0, 2.38), 8, .24, 6); leaves(m, (-.72, 0, 2.36), 6, .20, 7)
    @add
    def tree_slide(m):
        """Hold on to the bar. That's all there is to it. Hold on to the bar."""
        m.ao = .42; boards(m, .44, -.36, .54, 6, .06, WOOD, 0, 6); [m.loft([[Vector((s * .32 + a * .035, y, b * .03)) for a, b in SQ] for y in (-.34, .52)], DWOOD, tex="grain") for s in (-1, 1)]; branch(m, [(0, .36, .05), (.03, .37, 1.2), (-.02, .35, 2.50)], .125, .085, ROOT, 9, 4); lash(m, (0, .36, 2.22), .112, 4); lash(m, (.01, .365, .16), .13, 3); leaves(m, (-.02, .35, 2.46), 12, .32, 9); A, B_ = Vector((0, .26, 2.24)), Vector((0, -2.02, 1.86)); rod(m, [A, B_], .020, ROPE, 6, "cloth"); p = A.lerp(B_, .20)
        m.cyl(tuple(p + Vector((0, 0, .055))), .070, .070, .034, FEL, 14, (0, 90, 0), tex="metal"); m.ring(tuple(p + Vector((0, 0, .055))), .070, .012, FE, 14, 5, (0, 90, 0), tex="metal"); [m.loft([[p + Vector((s * .032, a * .020, .09 - .24 * t)) + Vector((e * .006, 0, 0)) for a, e in SQ] for t in (0, 1)], FE, tex="metal") for s in (-1, 1)]; [rod(m, [p + Vector((0, 0, -.14)), p + Vector((s * .22, 0, -.42))], .011, ROPE, 5, "cloth") for s in (-1, 1)]; rod(m, [p + Vector((-.29, 0, -.43)), p + Vector((.29, 0, -.43))], .026, WOOD, 8); [m.ring(tuple(p + Vector((s * .22, 0, -.43))), .031, .010, ROPE, 9, 4, (0, 90, 0), tex="cloth") for s in (-1, 1)]
    @add
    def hung_roots(m):
        """They part, if you're polite, or in a hurry."""
        m.ao = .46; r = random.Random(8)
        for i, (x, y, w) in enumerate(((-.42, .02, .088), (-.17, .20, .070), (.08, -.10, .096), (.34, .14, .074), (.02, .32, .060), (.54, -.12, .080), (-.30, -.14, .052))):
            q = branch(m, [(x, y, 3.21), (x + r.uniform(-.10, .14), y - .05, 2.30), (x + r.uniform(-.12, .08), y + .08, 1.15), (x + .05 + .18 * (i % 2), y, -.02)], w, w * .62, shade("#5f4836", r.uniform(.84, 1.18)), 8, 4); 
            for t in (3, 6, 9): p = Vector(q[min(t, len(q) - 2)]); d = Vector((r.uniform(-1, 1), r.uniform(-1, .2), -.9)).normalized(); rod(m, [p, p + d * .16 + Vector((0, 0, .03)), p + d * .36], [.026, .016, .004], "#6a5240", 5, "bark")
            leaves(m, q[r.randrange(2, len(q) - 2)], 5, .17, i + 20, "#5f9a3c")
        [m.ball((x, y, z), .09, "#6f9440", (1, .8, 1.6), 1, .16, tex="grass") for x, y, z in ((-.44, -.04, 1.9), (.10, -.17, .9), (.58, -.18, 1.4))]
    @add
    def j_lily(m):
        """Big enough for a frog. Not big enough for you. It's been checked."""
        m.ao = .20; m.ground = False; r = random.Random(4)
        for x, y, q, a, c in ((-.16, -.14, .54, 20, "#4f8f3a"), (.58, .12, .33, 160, "#5a9c40"), (-.42, .42, .29, 280, "#4a8636"), (.22, -.60, .25, 60, "#5f9f44")):
            n = 22; E = lambda f, z: [Vector((x + cos(a + 14 + 332 * i / n) * q * f, y + sin(a + 14 + 332 * i / n) * q * f, z + .010 * math.sin(i * 1.7) * (f > .9))) for i in range(n + 1)] + [Vector((x + cos(a) * q * f * .10, y + sin(a) * q * f * .10, z))]
            m.loft([E(.90, .030), E(1.0, .052), E(1.0, .070), E(.93, .058), E(.10, .054)], [shade(c, .62), shade(c, .8), "#a8c860", c], tex="flat"); [m._add([Vector((x, y, .0555)), Vector((x + cos(t - 1.6) * q * .9, y + sin(t - 1.6) * q * .9, .0595)), Vector((x + cos(t + 1.6) * q * .9, y + sin(t + 1.6) * q * .9, .0595))], [(0, 1, 2)], shade(c, 1.28), tex="flat") for t in [a + 14 + 332 * (k + .5) / 7 for k in range(7)]]
        for ring_, (n, l, e, c) in enumerate(((8, .19, 18, "#f0a8c4"), (7, .165, 42, "#f6c4d8"), (5, .13, 66, "#fbe0ea"))):
            for k in range(n): a = 360 * (k + .5 * (ring_ % 2)) / n; d = Vector((cos(a) * cos(e), sin(a) * cos(e), sin(e))); u = Vector((-sin(a), cos(a), 0)) * l * .26; p = Vector((-.12, -.08, .070)); m._add([p, p + d * l * .5 + u, p + d * l + Vector((0, 0, .02)), p + d * l * .5 - u], [(0, 1, 2, 3), (3, 2, 1, 0)], c, tex="flat")
        m.ball((-.12, -.08, .125), .036, "#f2c840", sub=2, tex="flat")

    # ------------------------------------------------ in the other towns
    def hearthstone(m, k):
        """Every town had one, once. k is how much of it somebody has put back: 0 is cold and broken, 3 is as good as new."""
        m.ao = .46; r = random.Random(4); ST = "#8a8580"; m.lathe([(.965, 0), (.97, .03), (.95, .075), (.90, .10)], shade(ST, .74), 26, tex="rock"); L = "#c8a878" if k == 2 else "#c8703a"
        for i in range(9):
            if k == 0 and i in (2, 6): continue
            a = 40 * i; M = m.xf((.775 * cos(a), .775 * sin(a), .10), (0, 0, a)); w0, w1 = .205, .285; ores_ = r.uniform(.88, 1.12); h = .40 + (r.uniform(-.05, .03) if k == 0 else 0); m.loft([[M @ Vector((x * q, y * q, z)) for x, y in ((-.155, -w0), (.155, -w1), (.155, w1), (-.155, w0))] for q, z in ((.95, 0), (1, .025), (1, h - .03), (.94, h))], shade(ST, ores_), tex="rock")
            if k >= 2: m.loft([[M @ Vector((x * q, y * q, z)) for x, y in ((-.185, -w0 - .01), (.185, -w1 - .015), (.185, w1 + .015), (-.185, w0 + .01))] for q, z in ((.97, .395), (1, .405), (1, .445), (.95, .46))], shade(L, ores_), tex="metal" if k == 3 else "rock")
            if k: m.loft([[M @ Vector((x, y * .105, .22 + z * .095)) for y, z in SQ] for x in (.150, .166)], GOLD, tex="metal"); m._add([M @ Vector((.1675, .078 * (1 if j % 2 == 0 else .42) * sin(36 * j), .22 + .078 * (1 if j % 2 == 0 else .42) * cos(36 * j))) for j in range(10)], [tuple(range(9, -1, -1))], "#8a5a1a", tex="flat")
            elif i % 3 == 0: m.ball(tuple(M @ Vector((.10, .10, h))), .10, "#5f7f34", (1.2, 1, .4), 1, .15, tex="grass")
        if k == 0: ores.stone(m, (1.02, -.52, .15), .24, ST, r, 10, (1.2, .9, .8), -.17, .05); ores.stone(m, (-.82, .78, .12), .20, shade(ST, .92), r, 9, (1, 1.2, .8), -.14, .05); ores.stone(m, (.72, .82, .07), .11, ST, r, 8, (1, 1, .8), -.09, .05)
        m.lathe([(.61, .10), (.60, .125), (.30, .145), (.02, .15)], "#3a3034", 20, tex="dirt")
        for i in range(5): a = 72 * i + 20; p, q = Vector((cos(a) * .46, sin(a) * .46, .15)), Vector((cos(a) * .06, sin(a) * .06, .50 if k else .36 + .05 * (i % 2))); rod(m, [p, q], [.060, .052], "#3a2a22" if k == 0 else shade(DWOOD, (1, .88, 1.1)[i % 3]), 7, "bark"); m.cyl(tuple(p - (q - p).normalized() * .004), .050, .050, .010, "#5a4a3e" if k == 0 else "#d0a870", 8, tuple(math.degrees(v) for v in Vector((0, 0, 1)).rotation_difference((q - p).normalized()).to_euler()), tex="flat")
        if k == 0: [rod(m, [Vector((.52 * cos(a), .52 * sin(a), .30)), Vector((.60 * cos(a + 20), .60 * sin(a + 20), .42))], .003, "#c8c4d0", 3, "flat") for a in (90, 250)]
        else:
            s = (.0, .55, .75, .95)[k]; m.flame((0, 0, .18), .3 * s, 1.45 * s, 1); [m.flame((.28 * s * cos(90 * i + 30), .28 * s * sin(90 * i + 30), .18), .19 * s, (.7 + .2 * (i % 2)) * s, i) for i in range(4)]
    for k_, n_ in enumerate(("em_cold", "em_1", "em_2", "em_3")): add(lambda m, k_=k_: hearthstone(m, k_), n_)
    @add
    def steam_gate(m):
        """MIND THE STEAM. It doesn't mind you."""
        m.ao = .44
        for s in (-1, 1): m.loft([[Vector((s * 1.40 + a * .085, b * .085, z)) for a, b in SQ] for z in (0, 1.14)], DWOOD, tex="grain"); m.loft([[Vector((s * 1.40 + a * q, b * q, z)) for a, b in SQ] for q, z in ((.105, 1.14), (.105, 1.17), (.02, 1.24))], FE, tex="metal"); m.loft([[Vector((s * 1.40 + a * .095, b * .095, z)) for a, b in SQ] for z in (.0, .10)], FE, tex="metal")
        n = 9; [m.loft([[Vector((-1.42 + 2.84 * (i + t) / n, y, 1.03 + z)) for y, z in ((-.05, -.075), (.05, -.075), (.05, .075), (-.05, .075))] for t in (0, 1)], ("#b8342c", "#e8e2d4")[i % 2], tex="metal", caps=(i == 0, i == n - 1)) for i in range(n)]; M = m.xf((0, -.080, .68), (0, 1.5, 0)); m.loft([[M @ Vector((x * .66, y, z * .22)) for x, z in SQ] for y in (.02, -.015)], WOOD, tex="grain"); m.loft([[M @ Vector((x * .61, y, z * .18)) for x, z in SQ] for y in (-.015, -.019)], "#f2d060", tex="flat")
        for z, w, h in ((.075, .92, .034), (-.06, .62, .026)): m._add([M @ Vector((x, -.0205, zz)) for x, zz in ((-.50, z - h), (-.50 + w, z - h), (-.50 + w, z + h), (-.50, z + h))], [(0, 1, 2, 3)], INK, tex="flat")
        [rod(m, [(s * .52, -.07, .90), (s * .52, -.03, .98)], .010, FEL, 5, "metal") for s in (-1, 1)]; C = "#a8603a"; n = 14; m.loft([[Vector((x, .45 + q * cos(360 * i / n), .19 + q * sin(360 * i / n))) for i in range(n)] for x, q in ((-1.50, .165), (-1.50, .165), (-.46, .165), (-.45, .195), (-.36, .195), (-.35, .165), (.52, .165), (.53, .195), (.62, .195), (.63, .165), (1.50, .165))], C, tex="metal"); [m.ball((x, .45 + .182 * cos(a), .19 + .182 * sin(a)), .018, BRASS, sub=1, tex="metal") for x in (-.405, .575) for a in range(0, 360, 60)]; [m.lathe([(.18, 0), (.20, .02), (.12, .05)], DSTONE, 10, (x, .45, 0), tex="rock") for x in (-1.1, .1, 1.2)]
        for x, a in ((-.88, 20), (-.06, -24), (.86, 12)): q = [(-.10, -.02), (-.03, .015), (.02, -.012), (.10, .02)]; m.loft([[Vector((x + u * cos(a) , .45 - .168 * cos(48 + v * 200), .19 + .168 * sin(48 + v * 200) + w)) for w in (-.010, .010)] for u, v in q], "#140c0a", tex="flat", closed=False); m.lathe([(.012, 0), (.045, .06), (.075, .15), (.05, .22), (.01, .25)], "#eef0ee", 8, (x, .32, .33), (14, 0, a), tex="flat")
    def pan(m, full):
        """The sea, with the sea taken out."""
        m.ao = .42; r = random.Random(6); C = "#a89468"
        for s in (-1, 1):
            m.loft([[Vector((s * .94 + a * .062, y, .085 + b * .085)) for a, b in SQ] for y in (-1.0, 1.0)], shade(C, .96), tex="grain"); m.loft([[Vector((x, s * .94 + a * .058, .080 + b * .080)) for a, b in SQ] for x in (-.88, .88)], shade(C, 1.08), tex="grain")
            for t in (-1, 1): m.loft([[Vector((s * .94 + a * .085, t * .94 + b * .085, z)) for a, b in SQ] for z in (0, .215)], shade(C, .78), tex="grain")
        m._add([(-.885, -.885, .052), (.885, -.885, .052), (.885, .885, .052), (-.885, .885, .052)], [(0, 1, 2, 3)], "#e8efec" if full else "#6fa4b4", tex="snow" if full else "flat")
        if full:
            for x, y, h, q in ((-.45, -.40, .27, .27), (.42, -.36, .22, .25), (.06, .42, .29, .29), (-.52, .50, .20, .22), (.60, .38, .14, .18)): n = 14; m.loft([[Vector((x + cos(360 * i / n) * q * f * (1 + .07 * math.sin(i * 1.9 + x * 9)), y + sin(360 * i / n) * q * f, .05 + z * h)) for i in range(n)] for f, z in ((1.05, 0), (.92, .14), (.62, .52), (.28, .88), (.03, 1.0))], "#f8f8f6", tex="snow"); [ores.crystal(m, Vector((x + cos(a) * q * .7, y + sin(a) * q * .7, .05 + h * .30)), Vector((cos(a), sin(a), 1)).normalized(), .06, .020, "#ffffff", 4, "#ffffff") for a in (r.uniform(0, 360), r.uniform(0, 360))]
            [m._add([(x + .10 * sin(t) * 0 + a, -.80 + .045 * k * 0 + b, .0535) for a, b in ((-.006, 0), (.006, 0), (.006, .55), (-.006, .55))], [(0, 1, 2, 3)], "#c8d4d2", tex="flat") for x in (-.04, .02, .08, .14) for k, t in ((0, 0),)]
        else: [m.ring((x, y, .056), q, .006, "#b8dce4", 18, 4, tex="flat") for x, y, q in ((-.30, .20, .22), (-.30, .20, .12), (.42, -.35, .16))]; [m.ball((sx * .80, sy * .80, .05), .10, "#f4f6f4", (1.4, 1, .3), 1, .1, tex="snow") for sx, sy in SQ]
        a, b = Vector((.88, -.62, .16)), Vector((.36, .92, .24)); rod(m, [a, b], .020, WOOD, 6); d = (b - a).normalized(); s = Vector((-d.y, d.x, 0)); m.loft([[a + s * x * .22 + d * y * .016 + Vector((0, 0, -.035 + z * .05)) for y, z in SQ] for x in (-1, 1)], WOOD, tex="grain")
    add(lambda m: pan(m, True), "salt_pan"); add(lambda m: pan(m, False), "salt_pan_wet")
