"""Garden beds: every crop as itself, half grown and ready, and the weeds. The pictures in the bag of whatever is picked come from the same place (greens.py)."""

def props(P, g):
    import math, greens
    from mathutils import Vector, Matrix
    from blender_lib import shade
    BED = .15
    def row(name, ripe):
        def f(m):
            m.ao = .50; m.aod = .16; m.smooth = 40; m.ground = False
            for i in range(3):
                at = Vector((0, -.22 + .20 * i, BED)); o = len(m.v); greens.PLANTS[name](m, at, (.94, 1.03, .98)[i], ripe); R = Matrix.Translation(at) @ Matrix.Rotation(i * 2.2 + .4, 4, "Z") @ Matrix.Translation(-at); m.v[o:] = [R @ v for v in m.v[o:]]
        return f
    for n in greens.PLANTS: P["crop_%s_1" % n] = row(n, False); P["crop_%s_2" % n] = row(n, True)
    patch = P["patch"]
    def patch_weeds(m):
        """A garden bed with nobody in it."""
        patch(m); V = lambda x, y: Vector((x, y, BED - .01)); [greens.dock(m, V(*p), q) for p, q in (((-.26, .10), 1.0), ((.20, -.20), .86))]; [greens.dandelion(m, V(*p), q, c) for p, q, c in (((.27, .14), 1.0, False), ((-.10, -.24), .9, True), ((-.33, -.26), .7, False))]; greens.thistle(m, V(.02, .16), 1.1); [greens.tuft(m, V(*p), q) for p, q in (((-.12, .26), 1.0), ((.34, -.05), .9), ((.10, -.02), 1.1), ((-.30, -.08), .9), ((.05, -.31), .8), ((.32, .28), .8))]
    P["patch_weeds"] = patch_weeds
    def row_0(m):
        """Just up: two small leaves each, whatever they mean to be."""
        m.ao = .4; m.aod = .1; m.ground = False
        for i in range(3):
            for k in range(2): p = Vector((.045 * (1 if k else -1), -.25 + .20 * i + .07 * k, BED - .01)); greens.stalk(m, [p, p + greens.UP * .05], .006, "#9ac860", 4); [greens.leaf(m, p + greens.UP * .048, a + 50 * i + 70 * k, 34, .058, .042, shade("#7ab84a", 1.0 if a else 1.1), 30, .2, (.4, 1, .1)) for a in (0, 180)]
    P["row_0"] = row_0

def items(F, g):
    import math, greens
    from mathutils import Vector
    from blender_lib import shade, mix, dye
    G = greens; own = lambda n, f, view=(62, 0, 25): F.__setitem__("=" + n, (f, view)); MUD = "#54452e"
    own("potato", lambda m, c, d: (G.potato(m, (.02, .10, 0), .86, c, 1, 20), G.potato(m, (-.06, -.17, .02), .72, shade(c, 1.08), 4, -30)), (40, 0, 15))
    def baked(m, c, d):
        """Split along the top, with butter in it."""
        G.potato(m, (0, 0, 0), 1.0, "#9a6a3a", 1, 0); m.lathe([(.0, -.20), (.050, -.13), (.066, 0), (.050, .13), (.0, .20)], ["#f4e2a8", "#fff0c0", "#fff0c0", "#f4e2a8"], 8, (0, 0, .15), (0, 90, 0), tex="flat"); m.box((.02, 0, .215), (.12, .09, .05), "#ffd84a", (6, 0, 20), tex="flat")
    own("baked_potato", baked, (38, 0, 20)); own("onion", lambda m, c, d: G.onion(m, (0, 0, 0), 1.0, c), (78, 0, 20)); own("la_onion", lambda m, c, d: G.onion(m, (0, 0, 0), 1.0, c), (78, 0, 20)); own("cabbage", lambda m, c, d: G.cabbage(m, (0, 0, 0), 1.0, "#7ab850"), (42, 0, 20)); own("strawberry", lambda m, c, d: G.strawberry(m, (0, 0, 0), 1.0, c, (0, 14, 0)), (80, 0, 15)); own("black_apple", lambda m, c, d: G.apple(m, (0, 0, 0), 1.0, "#3a2e4a"), (76, 0, 15)); own("beet", lambda m, c, d: G.beet(m), (80, 0, 20))
    own("hops", lambda m, c, d: ([G.hop(m, p, 1.25) for p in ((-.13, 0, .02), (.12, .02, -.02), (.0, -.05, .16))], [G.stalk(m, [Vector((0, 0, .34)), Vector(p) + Vector((0, 0, .06))], .012, "#6a9a3c") for p in ((-.13, 0, .02), (.12, .02, -.02), (.0, -.05, .16))], G.leaf(m, (0, 0, .33), -10, 30, .26, .20, "#5f9a3a", 60, .2, (.3, 1, .85, .05)), G.leaf(m, (0, 0, .33), 190, 30, .24, .19, "#558f34", 60, .2, (.3, 1, .85, .05))), (74, 0, 10))
    own("melon", lambda m, c, d: G.melon(m, (0, 0, 0), 1.06, "#6f9a3e", "#c8d88a", (26, 24, 0)), (62, 0, 20)); own("moon_melon", lambda m, c, d: G.melon(m, (0, 0, 0), 1.06, "#8ac0a8", "#c4e8d8", (26, 24, 0), True), (62, 0, 20))
    def dirty(c): return mix(c, MUD, .62)
    def picked(f, col, muddy):
        def q(m, c, d):
            k = dirty(col) if muddy else col; o = len(m.c); f(m, (0, 0, 0), 1.45, k, True)
            if muddy: m.c[o:] = [[x * .45 + y * .55 * .55 for x, y in zip(z, (.09, .06, .03))] for z in m.c[o:]]; [m.ball((math.cos(a) * .10, math.sin(a) * .10, -.02), .085 - .012 * (a % 2), MUD, (1.1, 1.1, .6), 1, .14, tex="dirt") for a in (0, 1.3, 2.5, 3.8, 5.0)]
        return q
    for n, (f, c) in G.HERBS.items(): own(n, picked(f, c, False), (66, 0, 20)); own("grimy_" + n, picked(f, c, True), (66, 0, 20))
    own("weeds", lambda m, c, d: (G.dock(m, Vector((-.06, .02, 0)), 1.5), G.dandelion(m, Vector((.12, -.05, 0)), 1.5), G.tuft(m, Vector((.02, .08, 0)), 1.5)), (62, 0, 20))
