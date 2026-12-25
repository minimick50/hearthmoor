"""Models for Greyoak, Snibtown and the East Bank."""

def props(P, g):
    import math
    from blender_lib import dye
    WOOD, DWOOD, STONE, DSTONE, IRON, shade = g["WOOD"], g["DWOOD"], g["STONE"], g["DSTONE"], g["IRON"], g["shade"]
    BARK = dye("#7d7468", "grain"); SACK = dye("#a68d5b", "cloth"); TURF = "#5c7038"; WEB = "#e4e6ee"; RED = dye("#b8352c", "cloth"); RUST = dye("#8a5238", "metal")
    cos = lambda a: math.cos(math.radians(a)); sin = lambda a: math.sin(math.radians(a))
    def add(f): P[f.__name__] = f; return f

    # ------------------------------------------------ Greyoak
    @add
    def elder_hollow(m):
        # The trunk, open at the front. It leans in on itself towards the top, where the crown broke off.
        n = 14
        rings = [(0, 2.25), (.5, 1.85), (1.6, 1.62), (3.2, 1.5), (5.0, 1.36), (6.6, 1.22), (7.6, 1.3)]
        for k in range(len(rings) - 1):
            (z0, r0), (z1, r1) = rings[k], rings[k + 1]
            for i in range(n):
                a0, a1 = -90 + (i - .5) * 360 / n, -90 + (i + .5) * 360 / n
                if i in (0, 1, n - 1) and k < 3 and not (k == 2 and i != 0): continue
                w = lambda a, r, z: (cos(a) * r * (1 + .08 * math.sin(a * .11 + z)), sin(a) * r * (1 + .08 * math.cos(a * .07 + z * 1.3)), z)
                top = z1 + (0 if k < len(rings) - 2 else .55 * ((i * 5) % 7) / 3)
                m._add([w(a0, r0, z0), w(a1, r0, z0), w(a1, r1, top), w(a0, r1, top)], [(0, 1, 2, 3)], shade(BARK, .82 + .09 * ((i * 3 + k) % 4)), "vc")
        m.cyl((0, .1, .02), 1.6, 1.6, .06, "#17120f", 14, base=True)
        m.cyl((0, .55, .05), 1.2, 1.1, 3.6, "#1d1613", 12, base=True)
        for x in (-.86, .86): m.cyl((x, -1.5, 0), .34, .2, 2.7, shade(BARK, .75), 7, (0, -10 if x > 0 else 10, 0), base=True)
        m.cyl((-.62, -1.45, 2.62), .24, .2, 1.3, shade(BARK, .8), 7, (0, 84, 0), base=True)
        for i in range(4): m.box((0, -1.05 + i * .3, .28 - i * .09), (1.15, .3, .1), shade(STONE, .85 - i * .14))
        for a, l, r in ((-150, 2.1, .42), (-122, 1.7, .34), (-58, 1.8, .36), (-28, 2.2, .42), (20, 2.0, .4), (70, 1.9, .36), (115, 2.1, .4), (165, 2.2, .4)):
            m.cyl((cos(a) * 1.5, sin(a) * 1.5, .62), r, .06, l, shade(BARK, .9), 6, (0, 104, a), base=True)
        for a, z, l, r, up in ((10, 5.4, 3.4, .5, 48), (150, 5.0, 3.8, .52, 52), (-70, 6.4, 2.6, .42, 40), (75, 6.8, 2.6, .4, 34), (200, 7.0, 2.4, .36, 28), (300, 7.3, 2.0, .32, 20)):
            x, y = cos(a) * .9, sin(a) * .9
            m.cyl((x, y, z), r, r * .45, l, shade(BARK, .95), 7, (0, up, a), base=True)
            ex, ey, ez = x + cos(a) * sin(up) * l, y + sin(a) * sin(up) * l, z + cos(up) * l
            for d, t in ((-34, 1.7), (30, 1.4), (4, 1.9)): m.cyl((ex, ey, ez - .1), r * .42, .02, t, shade(BARK, 1.05), 5, (0, up - 18 + abs(d) * .4, a + d), base=True)
        for a, z, s in ((-40, 1.2, .3), (-140, 2.0, .26), (-20, 2.9, .22), (-165, 3.4, .28), (40, 2.2, .3), (120, 1.5, .3)): m.cyl((cos(a) * 1.62, sin(a) * 1.62, z), s, s * .8, .1, "#c98a4a", 8, base=True)
        for a, z in ((-55, .5), (-128, .45), (-10, .3), (180, .5), (90, .4)): m.ball((cos(a) * 1.9, sin(a) * 1.9, z), .4, "#5d7a3a", (1.2, 1.2, .5), 1, .12)

    def web(m, w, h, y=0, n=7):
        cx, cz = 0, h * .52
        rim = [(cos(i * 360 / 10) * w * .5, sin(i * 360 / 10) * h * .5) for i in range(10)]
        for x, z in rim: m.box((cx + x / 2, y, cz + z / 2), (math.hypot(x, z), .025, .03), WEB, (0, -math.degrees(math.atan2(z, x)), 0))
        for k in range(1, n):
            f = k / n
            for i in range(10):
                (x0, z0), (x1, z1) = rim[i], rim[(i + 1) % 10]
                dx, dz = (x1 - x0) * f, (z1 - z0) * f
                m.box((cx + (x0 + x1) / 2 * f, y + .01, cz + (z0 + z1) / 2 * f), (math.hypot(dx, dz), .02, .025), shade(WEB, .94), (0, -math.degrees(math.atan2(dz, dx)), 0))
    @add
    def web_wall(m):
        web(m, 3.5, 2.9)
        for x, z, s in ((-.7, 1.7, .2), (.5, .8, .15), (.9, 2.0, .13)): m.ball((x, -.06, z), s, "#d2d2d8", (1, .7, 1.4), 1, .05)
    @add
    def bundle(m):
        m.cyl((0, 0, 2.0), .03, .03, 1.1, WEB, 4, base=True)
        m.lathe([(.04, .25), (.24, .42), (.33, .9), (.36, 1.35), (.27, 1.75), (.1, 2.05)], [WEB, "#cfd0d8", WEB, "#cfd0d8", WEB], 9)
        for z, r in ((.6, .3), (.95, .35), (1.3, .37), (1.62, .31)): m.ring((0, 0, z), r, .022, "#f6f6fa", 9, 3, (8, 6, 0))
        m.cyl((0, 0, .02), .5, .42, .05, "#c4c6d0", 9, base=True)
    @add
    def bundle_cut(m):
        m.cyl((0, 0, 2.5), .03, .02, .6, WEB, 4, base=True); m.cyl((0, 0, 0), .52, .36, .1, "#c4c6d0", 9, base=True)
        for a in (10, 95, 190, 280): m.box((cos(a) * .3, sin(a) * .3, .12), (.5, .1, .04), WEB, (0, 12, a))
    def strand(m, col, glow):
        kw = dict(mat="glow") if glow else {}
        for d in (-.32, 0, .32): m.box((d, 0, .05), (.045, 1.0, .03), col, **kw); m.box((0, d, .05), (1.0, .045, .03), col, **kw)
        for a in (45, -45): m.box((0, 0, .045), (1.3, .035, .02), col, (0, 0, a), **kw)
    @add
    def web_strand(m): strand(m, "#c9ccd6", False)
    @add
    def web_strand_lit(m): strand(m, "#ffffff", True)
    @add
    def brood_nest(m):
        m.lathe([(1.0, 0), (.95, .18), (.62, .34), (.3, .3)], ["#cfd0d8", WEB, "#cfd0d8"], 12)
        for i, (x, y, z, s) in enumerate(((-.38, .1, .42, .27), (.3, .22, .4, .3), (.05, -.32, .38, .26), (.02, .1, .66, .24), (-.55, -.3, .26, .2), (.6, -.2, .26, .2))): m.ball((x, y, z), s, "#e6e2d2" if i % 2 else "#d8d8e0", (1, 1, 1.25), 1, .03); m.ball((x + .05, y - s * .8, z + .05), .06, "#6a5a5a", (1, .5, 1))
        for a in range(0, 360, 45): m.box((cos(a) * 1.0, sin(a) * 1.0, .16), (.9, .04, .03), WEB, (0, 18, a))
        m.cyl((0, 0, .5), .03, .03, 2.6, WEB, 4, base=True)
    @add
    def root_arch(m):
        for s in (-1, 1):
            m.cyl((s * 1.5, 0, -.1), .34, .24, 1.7, shade(BARK, .7), 7, (0, -s * 8, 0), base=True)
            m.cyl((s * 1.28, 0, 1.45), .25, .2, 1.1, shade(BARK, .78), 7, (0, -s * 48, 0), base=True); m.cyl((s * .52, .05, 2.12), .21, .17, 1.0, shade(BARK, .84), 7, (0, -s * 84, 0), base=True)
            m.cyl((s * 1.5, -.1, .3), .16, .03, 1.2, shade(BARK, .8), 5, (62, 0, s * 40), base=True)
        for x, l in ((-.7, .6), (.1, .9), (.75, .5)): m.cyl((x, 0, 2.1), .05, .012, l, shade(BARK, .9), 4, (180, 6, 0), base=True)
    @add
    def big_root(m):
        for i, (x, z, a, l, r) in enumerate(((-1.1, 0, 38, 1.0, .3), (-.5, .75, 78, .9, .26), (.35, .92, 112, 1.0, .23), (1.2, .5, 140, .8, .17))): m.cyl((x, .05 * i, z), r, r * .84, l, shade(BARK, .74 + .05 * i), 7, (0, a, 6 * i), base=True)
        m.cyl((-.4, -.1, .7), .13, .02, .9, shade(BARK, .85), 5, (70, 20, 0), base=True)
    @add
    def glow_shroom(m):
        for x, y, s in ((0, 0, 1), (.3, .12, .66), (-.24, .2, .74), (.08, -.28, .5)):
            m.cyl((x, y, 0), .06 * s, .05 * s, .5 * s, "#d8e4dc", 6, base=True); m.cyl((x, y, .46 * s), .24 * s, .04, .2 * s, "#54c8b0", 8, base=True); m.cyl((x, y, .44 * s), .22 * s, .22 * s, .025, "#c0fff0", 8, base=True, mat="glow")
    @add
    def mushroom_ring(m):
        for i in range(11):
            a, s = i * 360 / 11 + (i % 3) * 5, .8 + .35 * ((i * 7) % 5) / 4
            x, y = cos(a) * .95, sin(a) * .95
            m.cyl((x, y, 0), .05 * s, .04 * s, .2 * s, "#efe6d2", 6, base=True); m.cyl((x, y, .18 * s), .15 * s, .03, .13 * s, "#c8402f" if i % 4 else "#d8a03a", 8, base=True); m.ball((x + .05, y - .06, .27 * s), .025, "#fff6e4"); m.ball((x - .05, y - .04, .25 * s), .02, "#fff6e4")
        for i in range(7): a = i * 51; m.cyl((cos(a) * .4, sin(a) * .4, 0), .03, 0, .16, "#6fa040", 3, base=True)
    @add
    def fox_marks(m):
        for i, (x, y) in enumerate(((-.3, .34), (-.08, .12), (-.28, -.1), (-.02, -.34))):
            m.ball((x, y, .02), .055, "#3a2a1c", (1, 1.2, .25)); [m.ball((x + d * .05, y - .085, .02), .022, "#3a2a1c", (1, 1, .3)) for d in (-1, 0, 1)]
        for i in range(9): a = i * 40; r = .25 + .09 * (i % 3); m.box((.22 + cos(a) * r * .7, .05 + sin(a) * r, .04 + .015 * (i % 3)), (.15, .09, .015), ["#a8642c", "#8a4a24", "#c08a3a"][i % 3], (8 * (i % 3), 12, a * 1.7))
    # ------------------------------------------------ charcoal
    def kiln_(m, lit):
        m.lathe([(1.0, 0), (.98, .3), (.86, .75), (.6, 1.15), (.28, 1.36), (.2, 1.38)], [TURF, shade(TURF, .9), shade(TURF, 1.1), "#6b5a3a", "#5a4a30"], 12)
        for i in range(12): a = i * 30; m.cyl((cos(a) * .98, sin(a) * .98, 0), .1, .09, .34, WOOD, 6, base=True)
        m.cyl((0, 0, 1.3), .2, .2, .1, "#241c18", 9, base=True); m.box((0, -.94, .3), (.42, .2, .42), "#1c1512")
        if lit: m.box((0, -1.0, .24), (.32, .1, .24), "#ff8a2a", mat="glow"); m.cyl((0, 0, 1.38), .16, .1, .08, "#ff7a20", 8, base=True, mat="glow")
        for x, y in ((-.5, .4), (.45, .5), (.6, -.3)): m.ball((x, y, .85), .2, shade(TURF, 1.15), (1, 1, .5), 1, .15)
    @add
    def kiln(m): kiln_(m, False)
    @add
    def kiln_lit(m): kiln_(m, True)
    def camp_(m, on):
        for i in range(8): a = i * 45; m.ball((cos(a) * .42, sin(a) * .42, .07), .11, shade(STONE, .85 + .05 * (i % 3)), (1, 1, .8), 1, .1)
        for a in (20, 80, 140): m.cyl((-cos(a) * .3, -sin(a) * .3, .12), .055, .05, .62, "#8d8a88", 6, (0, 90, a), base=True)
        m.cyl((0, 0, .01), .34, .3, .04, "#b9bcc4", 9, base=True)
        if on:
            for i, (x, y, z, s) in enumerate(((0, 0, .35, .2), (.09, .03, .7, .24), (-.06, .05, 1.12, .28), (.12, 0, 1.6, .3), (-.03, .04, 2.12, .27), (.14, .02, 2.6, .2), (.02, 0, 2.98, .12))): m.ball((x, y, z), s, ["#4f86d8", "#6fa4ea", "#8fc0f4"][i % 3], (1, 1, 1.15), 1, .1)
            m.ball((0, 0, .3), .16, "#dff4ff", (1, 1, 1.4), mat="glow")
    @add
    def cold_camp(m): camp_(m, False)
    @add
    def cold_camp_blue(m): camp_(m, True)
    @add
    def turf_pile(m): [m.box(((i % 3 - 1) * .3 + .06 * (i // 3), .05 * (i % 2), .08 + .15 * (i // 3)), (.29, .42, .14), shade(TURF, .85 + .07 * (i % 4)), (0, 0, 4 * (i % 3))) for i in range(9)]
    # ------------------------------------------------ Snibtown
    @add
    def goblin_postbox(m):
        m.cyl((0, .02, 0), .09, .08, .75, DWOOD, 6, (3, -4, 0), base=True); m.box((-.03, 0, .98), (.5, .42, .5), RED, (0, -5, 0)); m.box((-.05, 0, 1.27), (.6, .54, .08), shade(RED, .7), (0, -5, 0)); m.box((-.03, -.22, 1.08), (.3, .03, .06), "#1a1210", (0, -5, 0))
        m.box((-.02, -.225, .9), (.22, .02, .15), "#efe6cf", (0, 6, 0)); m.box((.28, 0, 1.12), (.03, .05, .3), "#d8b040", (0, 12, 0)); m.box((.35, 0, 1.24), (.14, .03, .1), "#d8b040", (0, 12, 0))
        for x in (-1, 1): m.poly([(0, 0), (x * .22, .1), (0, .13)][::x], .04, "#6f9a3c", pos=(-.03 + x * .24, 0, 1.0))
    @add
    def snib_toll(m):
        """A curtain pole across two sticks, with most of the curtain still on it, and somewhere to put the money."""
        BRASS = dye("#d8b040", "metal"); CLOTH = dye("#c98aa0", "cloth"); STICK = shade(BARK, .8)
        for x, a in ((-1.18, -4), (.52, 5)):
            m.cyl((x, 0, 0), .085, .062, .98, STICK, 8, (3, a, 0), base=True)
            for s in (-1, 1): m.cyl((x + a * .016, 0, .93), .052, .03, .34, STICK, 7, (0, a + s * 27, 0), base=True)
            for k in range(3): m.ball((x + (k - 1) * .17, .1 * (-1) ** k, .03), .13 - .02 * k, shade(STONE, .85 + .1 * k), (1.1, 1, .7), 1, .08)
        m.cyl((-.32, 0, 1.06), .042, .042, 2.35, WOOD, 10, (0, 91.5, 0))
        for x, z in ((-1.55, 1.09), (.91, 1.03)): m.ball((x, 0, z), .1, BRASS, sub=2); m.ring((x + (.09 if x < 0 else -.09), 0, z), .055, .02, shade(BRASS, .8), 12, 6, (0, 90, 0))
        for i in range(7): m.ring((-.98 + i * .19, 0, 1.055 - i * .004), .062, .012, shade(BRASS, .9), 12, 5, (0, 82 + 5 * (i % 4), 0))
        # The curtain, in folds. It has been cut from, more than once.
        w = 25; drop = lambda i: .52 + .09 * math.sin(i * .9) - (.2 if 15 < i < 20 else 0)
        P0 = [(-1.0 + i * .0485, .05 * math.sin(i * 1.55), .985) for i in range(w)]; P1 = [(-1.02 + i * .0505, .085 * math.sin(i * 1.55 + .3), .985 - drop(i)) for i in range(w)]
        for i in range(w - 1):
            c = shade(CLOTH, .92 + .16 * (math.sin(i * 1.55) > 0)); t = "#efe2c0" if i % 6 < 2 else c
            mid0, mid1 = [tuple(a[k] + (b[k] - a[k]) * .82 for k in range(3)) for a, b in ((P0[i], P1[i]), (P0[i + 1], P1[i + 1]))]
            for A, B, C, D, col in ((P0[i], P0[i + 1], mid1, mid0, t), (mid0, mid1, P1[i + 1], P1[i], "#5a7f4a")): m._add([A, B, C, D], [(0, 1, 2, 3), (3, 2, 1, 0)], col, "vc")
        # The sign, nailed on upside down once and then turned round, so it has two sets of nails.
        m.box((.52, -.12, .66), (.62, .05, .34), dye("#a67c4c", "grain"), (0, -7, 0))
        for x, z in ((.28, .8), (.77, .74), (.27, .56), (.76, .5)): m.ball((x, -.15, z), .017, IRON)
        ink = "#3a2230"; q = lambda x, z, l, a: m.box((.52 + x, -.149, .66 + z - x * .12), (.028, .012, l), ink, (0, a, 0))
        q(-.2, 0, .17, -3); q(-.2, .085, .13, 84); m.ring((.465, -.15, .675), .052, .014, ink, 12, 4, (90, 0, 0)); q(.05, -.01, .17, 4); q(.085, -.09, .09, 80)
        q(.165, 0, .16, -5); [q(.2, z, .08, 86) for z in (.075, 0, -.075)]
        # A crate for a desk: a jar, a coin in it, a flowerpot for the clerk.
        m.box((1.16, .05, .25), (.52, .44, .5), dye("#93693c", "grain")); [m.box((1.16, .05 + y, z), (.56, .05, .07), DWOOD) for y in (-.215, .215) for z in (.06, .44)]
        m.lathe([(0, 0), (.085, 0), (.095, .03), (.095, .17), (.07, .2), (.07, .23)], "#bfe0dc", 12, (1.06, -.02, .5)); m.ring((1.06, -.02, .73), .07, .012, "#e2f2ee", 12, 5); m.cyl((1.06, -.02, .525), .036, .036, .012, BRASS, 10, (14, 8, 0))
        m.box((1.28, .06, .515), (.2, .26, .03), "#8a4a58", (0, 0, 14)); m.box((1.28, .06, .535), (.18, .24, .02), "#f0e8d2", (0, 0, 14)); [m.box((1.28, .06 + (i - 1) * .06, .548), (.12, .012, .004), ink, (0, 0, 14)) for i in range(3)]
    @add
    def snib_slab(m):
        """One slab of a road. They have put a flower in the corner."""
        m.box((0, 0, .03), (.86, .86, .1), dye("#a8a49c", "rock"), (0, 0, 4), top=.95)
        for x, y, r in ((-.47, .2, .06), (.46, -.3, .07), (.3, .48, .05), (-.3, -.47, .055)): m.ball((x, y, .02), r, shade(STONE, .9), (1, 1, .6), 1, .08)
        for a in range(5): m.poly([(0, 0), (.035, .07), (0, .15), (-.035, .07)], .012, "#5a7f3a", pos=(-.42, -.4, 0), rot=(24, 0, a * 72))
        m.cyl((-.42, -.4, 0), .008, .007, .24, "#5a7f3a", 5, (6, 5, 0), base=True); m.ball((-.4, -.425, .25), .026, "#e8b83a", sub=1)
        for a in range(6): m.ball((-.4 + cos(a * 60) * .045, -.425 + sin(a * 60) * .045, .25), .026, "#f0e6f4", (1, 1, .5), 1)
    @add
    def letterbox(m):
        m.cyl((0, 0, 0), .05, .05, .62, DWOOD, 5, (0, 5, 0), base=True); m.box((.05, 0, .76), (.34, .3, .26), WOOD, (0, 6, 0)); m.box((.05, -.16, .8), (.22, .02, .05), "#1a1210", (0, 6, 0)); m.poly([(-.2, 0), (.2, 0), (0, .16)], .34, shade(RED, .9), pos=(.04, 0, .88), rot=(0, 6, 0)); m.box((.1, -.17, .7), (.13, .015, .1), "#efe6cf", (0, 14, 0))
    @add
    def snib_throne(m):
        for x, y, z, s in ((-.42, .1, .2, .42), (.4, .12, .2, .42), (0, .3, .26, .5), (-.3, .42, .62, .4), (.32, .44, .6, .4), (0, .52, .98, .42), (0, -.14, .16, .36)): m.ball((x, y, z), s, shade(SACK, .85 + .2 * ((x * 7 + z * 5) % 1)), (1, .9, .72), 1, .07)
        for x, z in ((-.42, .5), (.4, .5), (0, 1.26)): m.ring((x, .2 if z < 1 else .52, z), .12, .03, "#6a4a2a", 8, 4)
        for s in (-1, 1): m.cyl((s * .2, .55, 1.25), .05, .01, .6, "#e8e0c8", 5, (0, s * 34, 0), base=True); m.cyl((s * .36, .55, 1.52), .035, .005, .34, "#e8e0c8", 5, (0, -s * 14, 0), base=True)
        for x, y, z, a in ((-.55, -.3, .05, 20), (.5, -.34, .05, -30), (.1, -.5, .04, 60)): m.box((x, y, z), (.24, .16, .02), "#efe6cf", (0, 0, a))
    @add
    def snib_totem(m):
        m.cyl((0, 0, 0), .24, .15, 6.2, WOOD, 8, base=True)
        for i, (z, a, c) in enumerate(((1.0, 0, RED), (1.75, 140, "#d8b040"), (2.45, 250, "#3f6a9a"), (3.15, 40, RED), (3.8, 190, "#6f9a3c"), (4.45, 300, "#d8b040"))):
            x, y = sin(a) * .34, -cos(a) * .34
            m.box((x, y, z), (.5, .4, .4), c, (0, 6 * (-1) ** i, a)); m.box((x * 1.02, y * 1.02, z + .24), (.58, .48, .06), shade(c, .7), (0, 6 * (-1) ** i, a)); m.box((x * 1.62, y * 1.62, z + .06), (.28, .03, .06), "#1a1210", (0, 6 * (-1) ** i, a))
        for s in (-1, 1): m.poly([(0, 0), (s * .8, .35), (s * .1, .34)][::s], .07, "#6f9a3c", pos=(s * .1, 0, 5.15))
        m.ball((0, 0, 5.35), .36, "#6f9a3c", (1, .9, 1), 1, .04); [m.ball((s * .13, -.3, 5.42), .06, "#f4e8a0") for s in (-1, 1)]; m.box((0, -.32, 5.2), (.26, .04, .05), "#2a1a14")
        m.cyl((0, 0, 5.6), .34, .4, .5, SACK, 9, base=True); m.ring((0, 0, 5.64), .36, .035, "#6a4a2a", 9, 4); m.box((.45, 0, 5.85), (.5, .02, .3), RED)
    @add
    def goblin_stall(m):
        [m.cyl((x, y, 0), .06, .05, 1.9 + .12 * (x > 0), DWOOD, 5, (0, 3 * x, 0), base=True) for x in (-.9, .9) for y in (-.35, .4)]
        m.box((0, -.1, .72), (1.8, .8, .08), WOOD, (0, 2, 0)); m.box((0, -.46, .4), (1.7, .05, .6), shade(SACK, .9), (0, 2, 0))
        for i in range(6): m.box((-.8 + i * .32, 0, 1.95 + .02 * i), (.32, 1.15, .05), RED if i % 2 else "#d8c890", (9, 3, 0))
        for x, c, s in ((-.62, "#6f9a3c", .12), (-.36, "#d8b040", .1), (.62, "#a8642c", .13)): m.ball((x, -.15, .86), s, c, (1, 1, .9), 1, .06)
        m.box((-.02, -.12, .84), (.32, .24, .16), "#93693c", (0, 0, 12)); m.cyl((.3, -.1, .76), .1, .12, .2, "#8d5a34", 8, base=True); m.box((-.1, -.5, .52), (.5, .02, .22), "#efe6cf", (0, -4, 0))
    @add
    def framed_threat(m): m.box((0, 0, .8), (.1, .1, 1.6), DWOOD); m.box((0, -.08, 1.45), (.92, .06, .7), "#c9a23a"); m.box((0, -.115, 1.45), (.76, .02, .55), "#efe6cf"); [m.box((-.02 * i, -.13, 1.6 - i * .1), (.5 - .08 * (i % 2), .01, .03), "#3a2a20") for i in range(4)]
    # ------------------------------------------------ Ironback
    @add
    def pithead_lift(m):
        for x in (-1.25, 1.25):
            for y in (-1.15, 1.15): m.box((x * .8, y * .82, 3.1), (.24, .24, 6.4), DWOOD, (6 * (1 if y > 0 else -1), -6 * (1 if x > 0 else -1), 0))
            m.box((x * .95, 0, 1.5), (.14, 2.2, .14), WOOD); m.box((x * .78, 0, 3.4), (.13, 1.7, .13), WOOD); m.box((x * .95, 0, 2.5), (.11, 2.6, .11), WOOD, (42, 0, 0)); m.box((x * .8, 0, 4.4), (.1, 1.9, .1), WOOD, (-44, 0, 0))
        for y in (-1.0, 1.0): m.box((0, y * .82, 3.4), (1.7, .13, .13), WOOD); m.box((0, y * .7, 4.5), (1.5, .1, .1), WOOD, (0, 40, 0)); m.box((0, y * .7, 4.5), (1.5, .1, .1), WOOD, (0, -40, 0))
        m.box((0, .95, 1.5), (2.3, .13, .14), WOOD); m.box((0, 0, 6.1), (1.9, 1.7, .16), DWOOD)
        for x in (-.28, .28): m.ring((x, 0, 6.95), .92, .06, RUST, 18, 4, (90, 0, 90)); m.box((x, 0, 6.5), (.12, .2, .9), DWOOD)
        for a in range(0, 180, 30): m.box((0, 0, 6.95), (.05, .05, 1.8), IRON, (a, 0, 0))
        m.cyl((-.5, 0, 6.95), .07, .07, 1.0, IRON, 8, (0, 90, 0), base=True)
        m.poly([(-1.2, 0), (1.2, 0), (0, .75)], 2.3, "#5a6a7a", pos=(0, 0, 7.9), tex="planks")
        [m.box((x, y, 7.0), (.12, .12, 1.8), DWOOD) for x in (-.95, .95) for y in (-.75, .75)]
        m.cyl((0, 0, 2.5), .035, .035, 4.4, "#2a2a2e", 5, base=True)
        cage_(m); m.cyl((0, 0, .0), 1.35, 1.35, .05, "#15110f", 14, base=True)
        m.cyl((1.0, -.95, 2.0), .03, .03, .3, IRON, 4, base=True); m.box((1.0, -.95, 1.85), (.22, .22, .3), "#ffd87a", mat="glow")
    def cage_(m):
        m.box((0, 0, .12), (1.7, 1.7, .12), WOOD); m.box((0, 0, 2.4), (1.7, 1.7, .1), DWOOD)
        for x in (-.8, .8):
            for y in (-.8, .8): m.box((x, y, 1.25), (.09, .09, 2.3), IRON)
        for k in range(5): m.box((-.8 + .4 * k, .8, 1.2), (.04, .04, 2.2), IRON); m.box((-.8, -.8 + .4 * k, 1.2), (.04, .04, 2.2), IRON); m.box((.8, -.8 + .4 * k, 1.2), (.04, .04, 2.2), IRON)
        for z in (.8, 1.5): m.box((0, .8, z), (1.6, .04, .06), IRON); m.box((-.8, 0, z), (.04, 1.6, .06), IRON); m.box((.8, 0, z), (.04, 1.6, .06), IRON)
        m.box((.5, -.8, 1.1), (.05, .05, .5), "#c9a23a", (20, 0, 0))
    @add
    def deep_lift(m):
        cage_(m); m.cyl((0, 0, 2.4), .04, .04, 2.6, "#2a2a2e", 5, base=True)
        for x in (-1.15, 1.15): m.box((x, 0, 1.5), (.2, .3, 3.0), DWOOD); m.box((x, .9, 1.5), (.2, .2, 3.0), DWOOD)
        m.box((0, 0, 3.0), (2.6, .3, .22), DWOOD); m.box((0, .9, 3.0), (2.6, .2, .2), DWOOD); m.box((-1.15, -.2, 2.1), (.2, .16, .28), "#ffd87a", mat="glow")
    @add
    def mine_cart(m):
        m.box((0, 0, .5), (.8, 1.1, .5), RUST, top=1.15); m.box((0, 0, .78), (.8, 1.1, .05), "#1c1a1c"); [m.cyl((x * .38, y, .16), .16, .16, .07, IRON, 9, (0, 90, 0)) for x in (-1, 1) for y in (-.33, .33)]
        for x, y, s in ((-.18, -.25, .19), (.15, -.1, .22), (-.1, .2, .21), (.2, .3, .17)): m.ball((x, y, .82), s, "#2a2a30", (1, 1, .8), 1, .15)
    @add
    def mine_track(m): [m.box((0, -.33 + .33 * i, .03), (.95, .16, .06), DWOOD) for i in range(3)]; [m.box((x, 0, .09), (.06, 1.02, .07), IRON) for x in (-.33, .33)]
    @add
    def mine_prop(m):
        for x in (-1.45, 1.45): m.box((x, 0, 1.15), (.2, .22, 2.4), WOOD, (0, -4 if x > 0 else 4, 0)); m.box((x * .74, 0, 2.0), (.12, .14, .9), DWOOD, (0, 48 if x < 0 else -48, 0))
        m.box((0, 0, 2.4), (3.2, .26, .24), WOOD)
    @add
    def ore_heap(m): [m.ball((cos(i * 77) * .1 * (i % 6), sin(i * 77) * .1 * (i % 6), .12 + .26 * (i < 4) + .1 * (i % 2)), .24, ["#5a4a44", "#3a3a40", "#7a5a48", "#6a6660"][i % 4], (1, 1, .8), 1, .16) for i in range(13)]
    @add
    def tunnel_mouth(m):
        mine_prop_ = P["mine_prop"]; mine_prop_(m); m.box((1.1, -.16, 1.62), (.03, .03, .4), IRON); m.box((1.1, -.16, 1.38), (.2, .2, .26), "#ffd87a", mat="glow"); m.box((-.05, -.17, 2.4), (.8, .04, .3), "#efe6cf")
    @add
    def card_table(m):
        m.cyl((0, 0, 0), .3, .1, .62, DWOOD, 7, base=True); m.cyl((0, 0, .6), .75, .75, .08, WOOD, 12, base=True)
        for i, (x, y, a) in enumerate(((-.35, -.2, 20), (-.2, .3, -30), (.35, .25, 60), (.3, -.3, 10), (.05, 0, -15), (.0, .05, 40))): m.box((x, y, .69 + .004 * i), (.13, .19, .01), "#f4ecd8" if i % 2 else "#b8453a", (0, 0, a))
        m.cyl((.5, .02, .68), .05, .05, .16, "#efe2bc", 6, base=True); m.ball((.5, .02, .89), .04, "#ffc040", (1, 1, 1.7), mat="glow"); [m.cyl((x, y, .68), .06, .06, .11, "#9c8a6a", 7, base=True) for x, y in ((-.5, .1), (.1, .5), (.1, -.52))]
    @add
    def canary_post(m):
        m.cyl((0, 0, 0), .05, .05, 1.5, DWOOD, 5, base=True); m.box((.18, 0, 1.5), (.45, .05, .05), DWOOD); m.box((.36, 0, 1.38), (.02, .02, .2), IRON)
        m.cyl((.36, 0, .92), .17, .17, .04, WOOD, 9, base=True); [m.box((.36 + cos(a) * .16, sin(a) * .16, 1.11), (.015, .015, .36), "#d8b84a") for a in range(0, 360, 40)]; m.ring((.36, 0, 1.28), .15, .015, "#d8b84a", 9, 3); m.ball((.36, 0, 1.05), .08, "#ffd830", (1, 1.3, 1)); m.ball((.36, -.08, 1.12), .05, "#ffd830"); m.cyl((.36, -.13, 1.12), .015, 0, .05, "#e8802a", 4, (90, 0, 0))
    @add
    def tea_urn(m):
        m.box((0, 0, .4), (1.0, .7, .08), WOOD); [m.box((x, y, .2), (.08, .08, .4), DWOOD) for x in (-.4, .4) for y in (-.26, .26)]
        m.lathe([(.16, .44), (.24, .55), (.26, .8), (.2, .98), (.06, 1.06)], "#b87a3a", 10); m.ball((0, 0, 1.1), .05, "#2a2020"); m.cyl((0, -.24, .62), .03, .03, .14, "#c9a23a", 5, (90, 0, 0)); [m.cyl((x, -.2, .44), .06, .05, .1, "#efe6cf", 7, base=True) for x in (-.38, .36)]; m.cyl((.38, .1, .44), .06, .05, .1, "#efe6cf", 7, base=True)
    # ------------------------------------------------ the ogre hills
    @add
    def carved_rock(m):
        m.ball((0, .12, .62), .72, STONE, (1, .55, 1.15), 1, .07); m.ball((-.5, .3, .2), .32, DSTONE, (1, 1, .8), 1, .1); m.box((0, -.27, .82), (.82, .04, .62), shade(STONE, 1.18), (-5, 0, 0))
        for i in range(4): m.box((-.06 * (i % 2), -.3, 1.02 - i * .13), (.56 - .1 * (i % 3), .02, .045), "#4a453e", (-5, 0, 2 * (-1) ** i))
        m.poly([(sin(k * 36) * (.1 if k % 2 == 0 else .045), cos(k * 36) * (.1 if k % 2 == 0 else .045)) for k in range(10)][::-1], .02, "#d8b040", pos=(-.2, -.3, .52))
    @add
    def star_stone(m):
        m.ball((0, .04, .3), .36, STONE, (1, .6, 1.05), 1, .08); m.box((0, -.2, .36), (.42, .03, .3), shade(STONE, 1.2)); m.poly([(sin(k * 36) * (.12 if k % 2 == 0 else .05), cos(k * 36) * (.12 if k % 2 == 0 else .05)) for k in range(10)][::-1], .025, "#e8bc40", pos=(0, -.225, .37))
    def table_(m, laid):
        for x in (-1.0, 1.0): m.ball((x, 0, .35), .42, DSTONE, (.8, 1, .9), 1, .1)
        m.ball((0, 0, .82), 1.0, STONE, (1.5, .82, .13), 1, .03)
        if laid:
            m.box((0, 0, .945), (1.5, 1.2, .03), "#efe6cf"); [m.box((0, s * .6, .8), (1.5, .03, .28), "#efe6cf") for s in (-1, 1)]
            m.cyl((0, 0, .95), .07, .06, .42, "#f0e2bc", 8, base=True); m.ball((0, 0, 1.46), .06, "#ffc040", (1, 1, 1.8), mat="glow")
            for x, c in ((-.5, "#8a5a30"), (.5, "#c0402a")): m.cyl((x, -.1, .96), .24, .28, .04, "#d8d2c0", 10, base=True); m.ball((x, -.1, 1.04), .15, c, (1.2, 1, .7), 1, .06)
            m.cyl((.0, -.38, .96), .2, .2, .16, "#f0d8a0", 10, base=True); m.cyl((0, -.38, 1.12), .02, .02, .1, "#ff9a9a", 5, base=True)
    @add
    def ogre_table(m): table_(m, False)
    @add
    def ogre_table_laid(m): table_(m, True)
    @add
    def ogre_pot(m):
        for i in range(9): a = i * 40; m.ball((cos(a) * .86, sin(a) * .86, .13), .2, shade(DSTONE, .9 + .06 * (i % 3)), (1, 1, .8), 1, .1)
        for a in (0, 60, 120): m.cyl((-cos(a) * .55, -sin(a) * .55, .16), .1, .09, 1.1, DWOOD, 6, (0, 90, a), base=True)
        m.cyl((0, 0, .1), .5, .3, .2, "#ff8a2a", 8, base=True, mat="glow")
        m.lathe([(.35, .38), (.68, .55), (.8, .9), (.76, 1.22), (.66, 1.34), (.72, 1.42)], "#3a3c42", 12); m.cyl((0, 0, 1.22), .66, .66, .06, "#a86a30", 12, base=True)
        for x, y, c in ((-.25, .1, "#d88a3a"), (.2, -.2, "#7aa040"), (.25, .3, "#c05a3a")): m.ball((x, y, 1.29), .12, c, (1, 1, .5))
        m.cyl((.2, 0, 1.2), .05, .05, 1.2, WOOD, 6, (0, 24, 0), base=True); [m.ring((s * .8, 0, 1.15), .12, .03, IRON, 8, 4, (90, 0, 90)) for s in (-1, 1)]
    @add
    def haulage_door(m):
        P["mine_prop"](m); m.box((0, .3, 1.15), (2.8, .3, 2.3), "#120e0d")
        for x, z, s in ((-1.7, .5, .7), (1.75, .55, .72), (-1.4, 1.7, .6), (1.5, 1.75, .6), (-.6, 2.6, .65), (.6, 2.65, .68), (0, 2.8, .5), (-1.75, 1.2, .5), (1.8, 1.25, .5)): m.ball((x, .45, z), s, shade(DSTONE, .85 + .1 * (z % 1)), (1, .9, .9), 1, .12)
        m.box((-1.15, -.16, 1.6), (.2, .2, .26), "#ffd87a", mat="glow")
    # ------------------------------------------------ Bandit Hollow
    @add
    def vault_door(m):
        m.box((0, .25, 1.3), (2.7, .5, 2.7), DSTONE); m.cyl((0, .02, 1.25), 1.08, 1.08, .3, "#4a4e55", 18, (90, 0, 0)); m.ring((0, -.13, 1.25), 1.0, .07, IRON, 18, 5, (90, 0, 0))
        for i in range(8): a = i * 45; m.ball((cos(a) * .82, -.17, 1.25 + sin(a) * .82), .07, "#8a8e95")
        m.ring((0, -.28, 1.25), .3, .04, "#c9a23a", 12, 4, (90, 0, 0)); [m.box((0, -.28, 1.25), (.62, .04, .05), "#c9a23a", (0, a, 0)) for a in (0, 60, 120)]
        for i, x in enumerate((-.24, 0, .24)): m.box((x, -.2, 1.78), (.18, .06, .22), "#efe6cf"); m.box((x, -.235, 1.78), (.03, .01, .13), "#2a2020")
        for i, (x, z, a) in enumerate(((-.62, .72, 12), (.6, .66, -9), (-.6, 1.9, -6), (.66, 1.92, 10))): m.box((x, -.175, z), (.3, .012, .05), "#c8ccd2", (0, a, 0))
    @add
    def strongbox(m): m.box((0, 0, .32), (.86, .6, .6), "#4a4e55"); m.box((0, 0, .66), (.92, .66, .1), "#5a5e66"); [m.box((x, 0, .34), (.09, .64, .64), "#c9a23a") for x in (-.3, .3)]; m.cyl((0, -.33, .36), .12, .12, .06, "#c9a23a", 9, (90, 0, 0)); m.box((0, -.37, .34), (.03, .01, .09), "#1a1210")
    @add
    def strongbox_open(m): m.box((0, 0, .3), (.86, .6, .56), "#4a4e55"); m.box((0, 0, .585), (.74, .48, .02), "#120e0d"); m.box((0, .36, .86), (.92, .1, .66), "#5a5e66", (-14, 0, 0)); [m.box((x, 0, .3), (.09, .64, .6), "#c9a23a") for x in (-.3, .3)]
    @add
    def powder_keg(m): m.lathe([(.2, 0), (.28, .14), (.3, .32), (.28, .5), (.2, .64)], ["#7a3a2a", "#8a4430", "#7a3a2a", "#8a4430"], 9); m.ring((0, 0, .16), .285, .022, IRON, 9, 4); m.ring((0, 0, .48), .285, .022, IRON, 9, 4); m.cyl((0, 0, .62), .02, .02, .22, "#d8c890", 4, (12, 0, 0), base=True); m.ball((0, -.05, .9), .1, "#ffd040", (1, 1, 1.3), mat="glow")
    @add
    def washing_line(m):
        for x in (-1.4, 1.4): m.cyl((x, 0, 0), .07, .05, 1.7, DWOOD, 6, base=True); m.box((x, 0, 1.6), (.08, .5, .07), DWOOD)
        m.box((0, 0, 1.58), (2.8, .02, .02), "#d8cba8")
        for x, c, w, h in ((-1.0, "#4a4238", .42, .6), (-.45, "#6a2f2a", .34, .4), (.1, "#e0d8c4", .5, .7), (.62, "#4a4238", .3, .62), (1.05, "#6a2f2a", .34, .36)): m.box((x, .02, 1.56 - h / 2), (w, .03, h), c, (4, 0, 2))
    @add
    def hat_pile(m): [(m.cyl((x, y, z), .22, .22, .03, c, 9, (8 * (-1) ** i, 6, 0), base=True), m.cyl((x, y, z + .02), .13, .11, .13, c, 9, (8 * (-1) ** i, 6, 0), base=True)) for i, (x, y, z, c) in enumerate(((-.28, .1, 0, "#4a3a2a"), (.24, .16, 0, "#2f3a5a"), (0, -.22, 0, "#6a2f2a"), (-.05, .06, .14, "#3a4a34"), (.12, -.04, .27, "#8a7a4a"), (0, .02, .41, "#5a2a5a")))]
    @add
    def rope_out(m):
        for i in range(10): m.cyl((.03 * math.sin(i), 0, i * .3), .045, .045, .31, shade("#c8b484", .85 + .1 * (i % 2)), 6, base=True)
        m.cyl((0, 0, 0), .24, .22, .07, "#c8b484", 9, base=True); [m.ring((0, 0, .1 + i * .03), .2, .03, "#b8a474", 9, 4) for i in range(2)]
    # ------------------------------------------------ Fenn's Course
    @add
    def pie_cart(m):
        m.box((0, 0, .62), (1.7, .8, .5), "#b0563a"); m.box((0, 0, .9), (1.8, .9, .07), WOOD); [m.ring((x, y, .34), .3, .045, DWOOD, 12, 4, (90, 0, 0)) for x in (-.55, .55) for y in (-.46, .46)]; [m.box((x, y, 1.35), (.06, .06, .9), DWOOD) for x in (-.8, .8) for y in (-.38, .38)]
        for i in range(6): m.box((-.75 + i * .3, 0, 1.84), (.3, 1.05, .05), "#efe6cf" if i % 2 else "#b0563a", (0, 0, 0)); m.poly([(-.15, 0), (.15, 0), (.0, -.16)], .03, "#efe6cf" if i % 2 else "#b0563a", pos=(-.75 + i * .3, -.52, 1.83))
        for x, y in ((-.55, -.15), (-.15, -.12), (.25, -.18), (.6, -.1), (-.35, .2), (.05, .2), (.45, .2)): m.cyl((x, y, .93), .13, .15, .07, "#8a8e95", 9, base=True); m.cyl((x, y, .99), .15, .09, .06, "#d8a050", 9, base=True)
    def _rock(m, spots, base="#7b6f62"): g["rock"](m, base, spots)
    P["rock_limestone"] = lambda m: _rock(m, "#ece6d2", "#c0b8a2"); P["rock_fine"] = lambda m: (_rock(m, "#eef4ff", "#8a90a4"), [m.ball((x, y, z), .06, "#ffffff", mat="glow") for x, y, z in ((.1, -.38, .5), (-.3, -.2, .4), (.32, -.05, .55))]); P["rock_amber"] = lambda m: _rock(m, "#f0a02a", "#5a5058")

def items(F, g):
    WD, shade = g["WD"], g["shade"]
    def lantern(m, c, d): m.cyl((0, 0, -.3), .2, .2, .06, c, 8, base=True); m.cyl((0, 0, -.24), .15, .15, .36, "#fff0b0" if d == "#6b4a2b" else d, 8, base=True); [m.box((x, y, -.06), (.03, .03, .4), c) for x, y in ((-.16, 0), (.16, 0), (0, -.16), (0, .16))]; m.cyl((0, 0, .12), .2, .06, .14, c, 8, base=True); m.ring((0, 0, .34), .1, .018, c, 9, 4, (90, 0, 0))
    F["lantern"] = (lantern, (74, 0, 22))
    def sack(m, c, d): m.ball((0, 0, -.06), .3, c, (1, .8, 1.05), 1, .06); m.cyl((0, 0, .2), .1, .17, .16, c, 8, base=True); m.ring((0, 0, .22), .11, .025, "#c8b484", 8, 4); [m.ball((x, -.2, .1), .07, "#1a1a1e", (1, 1, .9), 1, .15) for x in (-.1, .08)]
    F["sack"] = (sack, (72, 0, 20))
    def cage(m, c, d): import_ = __import__("math"); m.cyl((0, 0, -.28), .24, .24, .05, WD, 10, base=True); [m.box((import_.cos(a * .7) * .22, import_.sin(a * .7) * .22, 0), (.02, .02, .52), c) for a in range(9)]; m.ring((0, 0, .24), .2, .02, c, 10, 4); m.ring((0, 0, .36), .07, .018, c, 8, 4, (90, 0, 0)); m.ball((0, 0, -.1), .11, d, (1, 1.25, 1)); m.ball((0, -.1, 0), .075, d); m.cyl((0, -.17, 0), .02, 0, .07, "#e8802a", 4, (90, 0, 0))
    F["cage"] = (cage, (76, 0, 24))
    def nest(m, c, d): m.ring((0, 0, -.04), .24, .1, c, 11, 5); m.cyl((0, 0, -.1), .2, .22, .06, shade(c, .7), 10, base=True); [m.box((__import__("math").cos(a) * .26, __import__("math").sin(a) * .26, .03), (.3, .025, .025), shade(c, 1.25), (0, 12, a * 57 + 80)) for a in range(6)]; m.ball((.05, -.02, .02), .06, "#ffe05a"); m.ball((-.07, .04, .0), .07, "#cfe0e8", (1, 1.2, 1))
    F["nest"] = (nest, (40, 0, 20))
    def tin(m, c, d): m.box((0, 0, 0), (.4, .4, .5), c); m.box((0, 0, .28), (.43, .43, .08), shade(c, .75)); m.box((0, -.205, .02), (.26, .015, .24), d)
    F["tin"] = (tin, (66, 0, 28))
    def pie(m, c, d): m.cyl((0, 0, -.12), .24, .32, .16, "#8a8e95", 12, base=True); m.cyl((0, 0, .03), .32, .18, .13, c, 12, base=True); [m.box((x, 0, .165), (.04, .2, .02), shade(c, .6), (0, 0, 15)) for x in (-.08, .06)]; m.ring((0, 0, .05), .3, .035, shade(c, 1.12), 12, 4)
    F["pie"] = (pie, (44, 0, 20))
    def cap(m, c, d): m.cyl((0, .02, -.08), .24, .28, .22, c, 12, base=True); m.cyl((0, .02, .14), .3, .24, .08, shade(c, 1.15), 12, base=True); m.box((0, -.3, -.07), (.36, .2, .04), "#1a1a22", (-14, 0, 0)); m.ring((0, .02, -.04), .26, .03, d, 12, 4); m.ball((0, -.26, .06), .05, d)
    F["cap"] = (cap, (64, 0, 24))
    def tallhat(m, c, d): m.cyl((0, 0, -.28), .2, .2, .22, c, 12, base=True); m.ring((0, 0, -.2), .205, .03, "#e8bc40", 12, 4); [m.ball((x, y, z), .16, shade(c, .97), (1, 1, 1.1), 1, .04) for x, y, z in ((-.13, 0, .05), (.13, 0, .06), (0, -.1, .08), (0, .1, .1), (0, 0, .2))]; [m.ball((x, -.21, -.08), .03, "#e8bc40") for x in (-.12, -.06, 0, .06, .12)]
    F["tallhat"] = (tallhat, (78, 0, 18))
    def scarf(m, c, d): m.ring((0, .04, .1), .22, .075, c, 12, 6, scale=(1, .8, 1)); m.box((-.1, -.2, -.14), (.12, .08, .42), c, (4, 0, -6)); m.box((-.12, -.22, -.36), (.13, .09, .1), d, (4, 0, -6)); m.ball((.1, -.2, .06), .1, c, (1, 1.1, .8)); m.cyl((.12, -.28, .03), .05, .01, .1, d, 5, (100, 0, 10), base=True); [m.cyl((.1 + x * .06, -.17, .12), .03, 0, .09, shade(c, .7), 4, base=True) for x in (-1, 1)]
    F["scarf"] = (scarf, (60, 0, 18))
    def sock(m, c, d): m.box((0, 0, .1), (.2, .16, .44), c); m.box((0, 0, .3), (.22, .18, .08), d); m.box((.1, 0, -.18), (.42, .17, .18), c, (0, 4, 0)); m.ball((.29, 0, -.2), .1, d, (1, .9, 1)); m.ball((-.06, 0, -.18), .1, d, (1, .9, 1))
    F["sock"] = (sock, (88, 0, 14))
    def spoon(m, c, d): m.cyl((0, 0, -.25), .03, .035, .85, d, 6, base=True); m.ball((0, 0, .74), .2, c, (.8, .4, 1.1), 2); m.ball((0, -.05, .74), .16, shade(c, .7), (.78, .3, 1.05), 2)
    F["spoon"] = (spoon, g["LONG"])
    def honeyjar(m, c, d): m.lathe([(.17, -.26), (.21, -.2), (.21, .12), (.14, .2)], c, 10); m.cyl((0, 0, .2), .16, .16, .09, "#efe6cf", 10, base=True); m.box((0, -.21, -.05), (.24, .02, .16), "#f4e8c8"); m.poly([(-.07, -.04), (0, -.09), (.07, -.04), (.05, .04), (0, .09), (-.05, .04)][::-1], .012, "#c2412a", pos=(0, -.225, -.05))
    F["honeyjar"] = (honeyjar, (74, 0, 20))
