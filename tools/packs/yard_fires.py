"""The charcoal kilns in the wood, the potters' kiln in the sands, and mushrooms. Everything faces -y."""

def props(P, g):
    import math, random, greens, ores
    from types import SimpleNamespace
    from mathutils import Vector
    from blender_lib import dye, mix, tube, bend
    J = SimpleNamespace(**g["JOINERY"]); shade = g["shade"]; add, slab, sin, cos = J.add, J.slab, J.sin, J.cos; WOOD, DWOOD = g["WOOD"], g["DWOOD"]; way = greens.way; UP = greens.UP; TURF = "#5f7f3c"; EARTH = "#5a4632"
    def rod(m, pts, r, col, n=7, tex="grain"): m.loft(tube([Vector(p) for p in pts], r if isinstance(r, list) else [r] * len(pts), n), col, tex=tex)
    def turf(m, M, w, d, h, col, r):
        """One sod: grass on the outside, earth behind it, and none of it straight."""
        q = [Vector((x * w / 2 * r.uniform(.90, 1.02), 0, z * h / 2 * r.uniform(.90, 1.04))) for x, z in ((-1, -1), (0, -1.05), (1, -1), (1, 1), (0, 1.06), (-1, 1))]; m.loft([[M @ (p * k + Vector((0, y, 0))) for p in q] for k, y in ((1.0, d), (1.02, 0), (.84, -.045))][::1], lambda k, i: shade(EARTH, .95) if k == 0 else shade(col, 1.0), tex="grass")
    def kiln_(m, lit):
        """Logs under turf, with a door to blow at and a hole to breathe out of. Keep it in the green."""
        m.ao = .50; m.smooth = 30; r = random.Random(8); m.lathe([(1.0, 0), (.95, .32), (.80, .74), (.55, 1.08), (.30, 1.26), (.0, 1.28)], shade(EARTH, .72), 20, tex="dirt")
        for z, q, n, tilt in ((.13, 1.0, 17, 4), (.37, .965, 16, 10), (.60, .885, 15, 22), (.81, .755, 13, 34), (.99, .60, 10, 46)):
            for i in range(n):
                a = 360 * (i + .5 * (round(z * 10) % 2)) / n - 90; c = shade(mix(TURF, "#7a8a3a", r.random() * .5), r.uniform(.82, 1.14))
                if z < .5 and abs((a + 90 + 180) % 360 - 180) < 21: continue
                turf(m, m.xf((cos(a) * q, sin(a) * q, z), (0, 0, a + 90)) @ m.xf((0, 0, 0), (-tilt, 0, 0)), 2 * math.pi * q / n * 1.03, .10, .27, c, r)
        for i in range(11): a = 360 * i / 11 - 73; q = 1.055; h = r.uniform(.28, .40); rod(m, [(cos(a) * q * 1.02, sin(a) * q * 1.02, -.02), (cos(a) * q, sin(a) * q, h)], [.062, .052], shade(WOOD, r.uniform(.8, 1.1)), 7, "bark"); m.lathe([(.0, 0), (.049, .001), (.0, .006)], "#d8b888", 7, (cos(a) * q, sin(a) * q, h - .004), tex="flat")
        for x in (-.25, .25): J.stone(m, (x, -.97, .20), (.16, .22, .42), "#8f887c", int(x * 100), .04)
        J.stone(m, (0, -.97, .455), (.70, .24, .13), "#9a9386", 5, .03); m.box((0, -.90, .20), (.36, .10, .40), "#1c1512", tex="flat"); m.lathe([(.27, 1.20), (.30, 1.27), (.24, 1.37), (.17, 1.38), (.15, 1.24)], [shade(EARTH, 1.1), shade(EARTH, 1.3), shade(EARTH, .9), "#1c1512"], 14, tex="dirt")
        [ores.stone(m, (cos(a) * .27, sin(a) * .27, 1.34), .07, "#8f887c", random.Random(a), 8, (1, 1, .8), -.1, .05) for a in range(0, 360, 60)]; [rod(m, [(x, -.955, .06 + .07 * (k % 2)), (x + .02, -.80, .08 + .07 * (k % 2))], .036, "#3a2a20", 6, "bark") for k, x in enumerate((-.11, -.02, .08))]
        if lit: m.box((0, -.945, .15), (.30, .05, .20), "#ff8a2a", mat="glow"); [m.ball((x, -.975, z), .045, "#ffc850", sub=1, mat="glow") for x, z in ((-.08, .12), (.03, .16), (.10, .10))]; m.lathe([(.15, 1.28), (.12, 1.37), (.0, 1.40)], "#ff7a20", 12, mat="glow")
    add(lambda m: kiln_(m, False), "kiln"); add(lambda m: kiln_(m, True), "kiln_lit")
    @add
    def sands_kiln(m):
        """Built of what it bakes. The pots on the step didn't make it."""
        m.ao = .46; m.smooth = 40; C = "#c98a58"; r = random.Random(4); n = 20; R = [(.93, 0), (.96, .22), (.95, .55), (.88, .88), (.74, 1.18), (.54, 1.42), (.36, 1.58), (.27, 1.72), (.25, 2.02), (.29, 2.10), (.22, 2.12), (.20, 1.80)]
        m.loft([[Vector((cos(360 * i / n) * q * (1 + .016 * sin(i * 97 + z * 200)), sin(360 * i / n) * q * (1 + .016 * cos(i * 71 + z * 160)), z)) for i in range(n)] for q, z in R], lambda k, i: shade("#e0c08c" if k == 0 else C if k < 9 else "#3a2418", (1.0, .94, 1.0, 1.05, 1.08, 1.04, .98, .80, 1.1, .8, .6)[min(k, 10)] * (1.03 if (i * 7 + k) % 3 else .95)), tex="dirt")
        for z, q in ((.60, .955), (1.20, .735)): m.ring((0, 0, z), q, .035, shade(C, .82), 20, 5, tex="dirt")
        [slab(m, (cos(a) * .37, -.93, sin(a) * .37 + .27), (.12, .24, .19), shade("#d8a878", .90 + .07 * (k % 3)), .02, (0, 90 - a, 0), tex="rock") for k, a in enumerate((8, 35, 62, 90, 118, 145, 172))]; [slab(m, (s * .37, -.93, .11), (.15, .24, .24), "#c89868", .02, tex="rock") for s in (-1, 1)]
        m._add([Vector((cos(a) * .32, -.965, max(.02, sin(a) * .34 + .26))) for a in range(-40, 221, 20)][::-1], [tuple(range(14))], "#2a1410", tex="flat"); [m.ball((x, -.985, z), q, c, (1, .4, 1.3), 2, mat="glow") for x, z, q, c in ((-.10, .12, .10, "#ff7a1e"), (.08, .14, .12, "#ff8a2a"), (.0, .10, .08, "#ffd24a"))]
        slab(m, (0, -1.10, .035), (.86, .30, .07), "#c8a070", .015, tex="rock"); [slab(m, (.98, -.32, .06 + .12 * k), (.30, .52 - .10 * k, .12), shade("#d0a878", 1 - .04 * k), .018, tex="rock") for k in range(3)]
        for x, y, s, c in ((.98, -.30, .75, "#b8582c"), (-.60, -1.04, .85, "#c8703c"), (-.84, -.80, .62, "#2f7f86")): z = .37 if x > .9 else .02; m.lathe([(.07 * s, 0), (.14 * s, .08 * s), (.15 * s, .18 * s), (.08 * s, .27 * s), (.10 * s, .31 * s), (.06 * s, .31 * s), (.05 * s, .24 * s)], [shade(c, k) for k in (.85, 1.0, 1.1, .95, 1.1, .5)], 12, (x, y, z), tex="dirt")
        [m._add([Vector((.42 + .07 * k, -1.20 + .05 * (k % 2), .02)), Vector((.48 + .07 * k, -1.24, .02)), Vector((.47 + .07 * k, -1.17, .06))], [(0, 1, 2), (2, 1, 0)], "#c8703c", tex="dirt") for k in range(3)]

    # ------------------------------------------------ mushrooms
    def shroom(m, p, s, h, cap, spots=None, gill="#efe4d0", stem="#f0e8d8", n=11, flat=1.0, lean=0.0, skirt=False, lit=None):
        """A bent stem and a cap with gills under it."""
        p = Vector(p); t = p + Vector((lean, lean * .4, h)); rod(m, [p - UP * .01, p + Vector((lean * .25, 0, h * .5)), t], [.042 * s, .030 * s, .027 * s], stem, 7, "flat"); m.lathe([(.030 * s, .004 * s), (.150 * s, -.030 * s), (.172 * s, -.012 * s), (.160 * s, .040 * s * flat), (.110 * s, .092 * s * flat), (.050 * s, .118 * s * flat), (.004, .124 * s * flat)], [gill, shade(cap, .74), shade(cap, .90), cap, shade(cap, 1.10), shade(cap, 1.20)], n, tuple(t), (lean * 60, 8 * sin(h * 900), 0), tex="flat")
        if skirt: m.lathe([(.030 * s, .72 * h), (.062 * s, .64 * h), (.034 * s, .66 * h)], shade(stem, 1.04), 9, tuple(p + Vector((lean * .5, 0, 0))), tex="flat")
        if spots: [m.ball(tuple(t + way(a) * q * s + UP * z * s * flat), .017 * s, spots, (1, 1, .55), 1, tex="flat") for a, q, z in ((10, .13, .072), (75, .10, .100), (130, .145, .052), (195, .11, .092), (265, .14, .062), (325, .085, .108))]
        if lit: m.lathe([(.034 * s, .000), (.145 * s, -.034 * s), (.030 * s, -.010 * s)], lit, n, tuple(t), (lean * 60, 8 * sin(h * 900), 0), mat="glow", tex="flat")
    @add
    def mushrooms(m): m.ao = .40; m.aod = .2; [shroom(m, *q, n=9, **k) for q, k in ((((0, 0, 0), .56, .115, "#c8402c"), dict(spots="#fbf4e4", skirt=True, lean=.008)), (((.115, -.02, 0), .40, .070, "#d0552f"), dict(spots="#fbf4e4", lean=.012)), (((-.06, -.09, 0), .32, .045, "#c8a060"), dict(flat=1.25)), (((-.085, .07, 0), .26, .035, "#c8402c"), dict(flat=1.6)))]
    @add
    def mushroom_ring(m):
        """Don't step in. Or do, but say hello first."""
        m.ao = .40; m.aod = .25; r = random.Random(3)
        for i in range(13):
            a = 360 * i / 13 + r.uniform(-6, 6); s = r.uniform(.72, 1.12); p = (cos(a) * .95, sin(a) * .95, 0); c = "#c8402c" if i % 4 else "#d8a03a"; shroom(m, p, s, .19 * s, c, "#fbf4e4", skirt=i % 3 == 0, lean=r.uniform(-.02, .02))
            if i % 2: b = a + 11; shroom(m, (cos(b) * 1.02, sin(b) * 1.02, 0), s * .5, .08, c, None, flat=1.5)
        for i in range(12): a = i * 137.5; q = .12 + .055 * i; greens.tuft(m, Vector((cos(a) * q, sin(a) * q, 0)), .46 + .1 * (i % 3))
    @add
    def glow_shroom(m): m.ao = .42; m.aod = .3; [shroom(m, p, s, h, "#54c8b0", "#dcfff4", gill="#b8f4e4", stem="#d8e4dc", lean=l, lit="#a8ffec", flat=f, n=13) for p, s, h, l, f in (((0, 0, 0), 1.45, .47, .02, 1.25), ((.26, -.08, 0), 1.0, .28, .035, 1.2), ((-.24, -.12, 0), .82, .20, -.025, 1.35), ((-.13, .20, 0), .95, .30, -.02, 1.2), ((.12, -.26, 0), .50, .10, .01, 1.6), ((.30, .16, 0), .56, .13, .02, 1.5))]
