"""Models of the Kettle Hills: the Great Kettle, pipes and valves, springs, the Old Works, and the people who are made of metal."""
import math
CU = "#b9703c"; DCU = "#8a4e2a"; BR = "#c9a040"; IR = "#565a60"; DIR = "#34363c"; BK = "#8a4c3a"; DBK = "#6a3a2e"; SL = "#3c332f"; VER = "#6a9a86"
WAT = "#8ed2cc"; FOAM = "#e4f4f0"; HOT = "#ff7a1e"; HOT2 = "#ffc83a"; TRAV = "#d9c8a6"; RUST = "#8a5a3c"; ENAMEL = "#efe8d6"

def _dyes(g):
    d = g["dye"]
    for c in (CU, DCU, BR, IR, DIR, RUST): d(c, "metal")
    for c in (BK, DBK): d(c, "brick")
    for c in (SL, TRAV): d(c, "rock")

def turn(a, b):
    """Rotation that points a cylinder from a to b, and how long it has to be."""
    d = [b[i]-a[i] for i in range(3)]; l = math.sqrt(sum(x*x for x in d))
    return (0, math.degrees(math.acos(max(-1, min(1, d[2]/l)))), math.degrees(math.atan2(d[1], d[0]))), l

def run(m, pts, r, c, n=10, joints=True, taper=None):
    """A pipe through a row of points."""
    for i in range(len(pts)-1):
        a, b = pts[i], pts[i+1]; rot, l = turn(a, b)
        r1 = r if taper is None else r+(taper-r)*i/(len(pts)-1); r2 = r if taper is None else r+(taper-r)*(i+1)/(len(pts)-1)
        m.cyl(tuple((a[k]+b[k])/2 for k in range(3)), r1, r2, l*1.02, c, n, rot)
        if joints and i: m.ball(a, r1*1.06, c, (1, 1, 1), 2)

def flange(m, at, r, c, rot=(0, 90, 0), n=10): m.cyl(at, r, r, .07, c, n, rot)

def props(P, g):
    _dyes(g); shade = g["shade"]; WOOD = g["WOOD"]; DWOOD = g["DWOOD"]; STONE = g["STONE"]; DSTONE = g["DSTONE"]
    F = dict(mat="flame", lit=True)
    def flame(m, x, y, z, r, h): m.cyl((x, y, z), r, 0, h, HOT, 7, base=True, **F); m.cyl((x+r*.1, y-r*.3, z), r*.62, 0, h*.72, HOT2, 6, base=True, **F); m.cyl((x-r*.1, y-r*.45, z), r*.32, 0, h*.45, "#fff2b0", 5, base=True, **F)
    def rivets(m, r, z, n, c=BR, s=.09): [m.ball((r*math.cos(a), r*math.sin(a), z), s, c, (1, 1, 1), 1) for a in (2*math.pi*(i+.5)/n for i in range(n))]

    def great_kettle(m):
        m.cut = 1.6; m.aod = 1.4
        m.lathe([(5.5, 0), (5.4, .5), (5.0, .5), (4.95, 1.9), (5.1, 1.95), (5.1, 2.25), (4.5, 2.3)], [STONE, STONE, BK, BK, DSTONE, DSTONE], 20)
        for i in range(10):
            a = 2*math.pi*i/10+.314; m.box((5.0*math.cos(a), 5.0*math.sin(a), 1.1), (.5, .7, 2.2), DBK, (0, 0, math.degrees(a)), top=.86)
        # The mouth of the fire
        m.box((0, -4.95, 1.1), (2.9, 1.1, 2.3), DSTONE); m.box((0, -5.42, .95), (2.2, .3, 1.6), "#140c0a"); [m.box((x, -5.56, .95), (.09, .08, 1.6), DIR) for x in (-.7, -.35, 0, .35, .7)]
        [flame(m, x, -5.35, .18, .34, h) for x, h in ((-.75, 1.0), (-.25, 1.35), (.3, 1.2), (.8, .9))]
        m.poly([(-1.5, 2.2), (1.5, 2.2), (1.0, 2.75), (0, 3.0), (-1.0, 2.75)], .5, DSTONE, pos=(0, -5.1, 0))
        # The copper
        m.lathe([(4.3, 2.3), (4.75, 3.3), (4.92, 4.5), (4.78, 5.8), (4.2, 7.1), (3.2, 8.2), (2.2, 8.8), (2.0, 8.95)], [DCU, CU, CU, CU, CU, CU, DCU], 24)
        for r, z in ((4.78, 3.35), (4.82, 5.75), (3.25, 8.2)): m.ring((0, 0, z), r, .11, BR, 24, 6)
        rivets(m, 4.86, 3.75, 26); rivets(m, 4.86, 5.35, 26); rivets(m, 3.72, 7.75, 20, s=.08)
        m.lathe([(2.35, 8.9), (2.4, 9.1), (1.9, 9.55), (1.0, 9.85), (.35, 9.95)], [BR, CU, CU, CU], 18); m.cyl((0, 0, 9.95), .2, .16, .4, BR, 10, base=True); m.ball((0, 0, 10.6), .42, BR, (1, 1, .9), 2)
        # Spout and handle
        run(m, [(4.0, 0, 3.8), (5.3, 0, 4.5), (6.1, 0, 5.7), (6.5, 0, 7.1), (7.3, 0, 8.3)], .95, CU, 12, taper=.5); m.ring((7.36, 0, 8.4), .5, .1, BR, 12, 6, (0, 34, 0)); m.ring((4.75, 0, 4.2), .98, .1, BR, 12, 6, (0, 62, 0))
        pts = [(-3.7*math.cos(a)*(1 if True else 1), 0, 7.4+5.2*math.sin(a)) for a in [math.pi*i/10 for i in range(11)]]; run(m, pts, .19, DIR, 8); [m.ball((x, 0, 7.4), .42, BR, (1, 1, 1), 2) for x in (-3.7, 3.7)]; m.cyl((0, 0, 12.6), .3, .3, 2.2, DWOOD, 10, (0, 90, 0))
        # A dial, portholes and a walkway
        m.cyl((0, -4.86, 4.6), .95, .95, .24, BR, 20, (90, 0, 0)); m.cyl((0, -5.0, 4.6), .8, .8, .06, ENAMEL, 20, (90, 0, 0)); [m.box((.64*math.cos(a), -5.04, 4.6+.64*math.sin(a)), (.05, .02, .16), "#2a2420", (0, -math.degrees(a)+90, 0)) for a in [math.pi*(-.2+1.4*i/7) for i in range(8)]]; m.box((.24, -5.06, 4.78), (.62, .03, .07), "#a02a20", (0, -38, 0))
        for a in (215, 325, 150, 30):
            q = math.radians(a); x, y = 4.86*math.cos(q), 4.86*math.sin(q); m.cyl((x, y, 4.6), .42, .42, .2, BR, 12, (0, 90, a)); m.cyl((x*1.025, y*1.025, 4.6), .3, .3, .1, HOT2, 12, (0, 90, a), **F)
        run(m, [(-4.6, -1.4, 3.0), (-5.6, -1.7, 3.0), (-5.6, -1.7, 0)], .26, DCU); run(m, [(-4.5, 1.4, 5.2), (-5.7, 1.8, 5.2), (-5.7, 1.8, 0)], .2, BR); run(m, [(3.2, 3.4, 3.2), (4.2, 4.4, 3.2), (4.2, 4.4, 0)], .3, DCU)
        [m.box((-3.0, -4.35-.02*i, .5+i*.55), (.7, .1, .07), IR) for i in range(11)]; [m.box((-3.0+x, -4.45, 3.3), (.07, .1, 6.4), IR) for x in (-.36, .36)]
    P["great_kettle"] = great_kettle

    def casting(m):
        m.box((0, .05, .3), (2.9, .9, .6), DBK); m.box((0, .05, .63), (3.0, 1.0, .1), DIR); [(m.box((x, -.02, .7), (.72, .62, .1), IR), m.box((x, -.02, .745), (.52, .44, .04), HOT2 if i == 1 else HOT, **F)) for i, x in enumerate((-.95, 0, .95))]
        run(m, [(-.0, .9, 1.9), (0, .45, 1.6), (0, .2, 1.15)], .15, DCU); m.lathe([(.12, .98), (.26, 1.02), (.3, 1.24), (.24, 1.24)], DIR, 10); m.ring((.42, .3, 1.7), .17, .035, "#a83a30", 10, 5, (90, 0, 0)); m.cyl((.22, .3, 1.7), .04, .04, .4, BR, 6, (0, 90, 0)); m.box((1.25, .3, .95), (.1, .1, .6), DWOOD); m.box((1.25, .22, 1.3), (.5, .06, .34), ENAMEL)
    P["casting"] = casting

    def steam_clock(m):
        m.box((0, 0, .2), (1.8, 1.8, .4), STONE, top=.94); m.box((0, 0, .75), (1.1, 1.1, .8), BK); m.box((0, 0, 1.18), (1.25, 1.25, .1), DSTONE); m.lathe([(.36, 1.2), (.3, 1.4), (.3, 2.3), (.42, 2.45)], CU, 12)
        m.box((0, 0, 2.95), (1.0, 1.0, 1.0), CU); [m.box((x, y, 2.95), (.12, .12, 1.12), BR) for x in (-.5, .5) for y in (-.5, .5)]
        for a in range(4):
            q = math.radians(a*90); x, y = .52*math.sin(q), -.52*math.cos(q); m.cyl((x, y, 2.95), .42, .42, .06, ENAMEL, 16, (90, 0, a*90)); m.box((x*1.09, y*1.09, 3.08), (.05, .05, .3), "#2a2420"); m.box((x*1.09+.1*math.cos(q), y*1.09+.1*math.sin(q), 2.95), (.22 if a % 2 == 0 else .05, .05 if a % 2 == 0 else .22, .05), "#2a2420")
        m.cyl((0, 0, 3.5), .74, .5, .16, DCU, 4, base=True); [(m.cyl((x, y, 3.6), .07, .07, .5, BR, 8, base=True), m.cyl((x, y, 4.1), .1, .1, .22, BR, 8, base=True)) for x in (-.24, .24) for y in (-.24, .24)]; m.cyl((0, 0, 3.6), .1, .1, .75, BR, 8, base=True); m.cyl((0, 0, 4.35), .15, .13, .3, BR, 10, base=True)
    P["steam_clock"] = steam_clock

    def leg(m, x, z): m.box((x, 0, z/2), (.1, .16, z), IR); m.box((x, 0, .05), (.26, .34, .1), DSTONE)
    def copper_pipe(m): run(m, [(-.5, 0, .55), (.5, 0, .55)], .19, CU); flange(m, (-.46, 0, .55), .26, BR); leg(m, .1, .5)
    def copper_pair(m): run(m, [(-.5, .14, .42), (.5, .14, .42)], .15, CU); run(m, [(-.5, -.14, .74), (.5, -.14, .74)], .11, VER); flange(m, (-.44, .14, .42), .21, BR); flange(m, (-.44, -.14, .74), .16, BR); leg(m, .15, .7)
    def pipe_corner(m): run(m, [(-.5, 0, .55), (0, 0, .55), (0, .5, .55)], .19, CU); m.ball((0, 0, .55), .23, BR, (1, 1, 1), 2); leg(m, 0, .5)
    def pipe_riser(m): run(m, [(0, .5, .55), (0, 0, .55), (0, 0, 2.6)], .19, CU); m.ball((0, 0, .55), .23, BR, (1, 1, 1), 2); flange(m, (0, 0, 1.6), .27, BR, (0, 0, 0)); flange(m, (0, 0, 2.6), .27, BR, (0, 0, 0)); m.cyl((0, 0, 2.6), .22, .3, .2, DCU, 10, base=True)
    def pipe_arch(m): run(m, [(-2.4, 0, 0), (-2.4, 0, 2.9), (2.4, 0, 2.9), (2.4, 0, 0)], .24, CU, 12); [m.ball((x, 0, 2.9), .32, BR, (1, 1, 1), 2) for x in (-2.4, 2.4)]; [flange(m, (x, 0, 2.9), .33, BR) for x in (-1.2, 0, 1.2)]; [m.box((x, 0, .2), (.7, .7, .4), DSTONE, top=.8) for x in (-2.4, 2.4)]; m.box((0, -.05, 2.42), (2.2, .08, .5), DWOOD); m.box((0, -.1, 2.42), (2.0, .04, .36), ENAMEL); [m.cyl((x, 0, 2.7), .02, .02, .3, DIR, 5) for x in (-.8, .8)]
    def wall_pipes(m): run(m, [(-.5, -.12, 1.9), (.5, -.12, 1.9)], .09, CU, 8); run(m, [(-.5, -.12, 2.12), (.5, -.12, 2.12)], .06, VER, 8); m.box((.1, -.06, 2.0), (.08, .14, .42), IR); flange(m, (-.44, -.12, 1.9), .13, BR)
    for f in (copper_pipe, copper_pair, pipe_corner, pipe_riser, pipe_arch, wall_pipes): P[f.__name__] = f

    def valve(c, rim):
        def f(m):
            run(m, [(-.5, .1, .55), (.5, .1, .55)], .19, CU); flange(m, (-.46, .1, .55), .26, BR); flange(m, (.42, .1, .55), .26, BR); m.lathe([(.24, 0), (.2, .5), (.24, .8)], DCU, 10, (0, .1, 0)); m.cyl((0, -.12, .82), .05, .05, .5, BR, 8, (90, 0, 0)); m.ring((0, -.36, .82), .32, .055, c, 14, 6, (90, 0, 0), tex="metal"); [m.box((0, -.36, .82), (.6, .05, .07), c, (0, a, 0)) for a in (0, 60, 120)]; m.ball((0, -.4, .82), .09, rim, (1, .6, 1), 1); m.box((0, -.18, 1.32), (.5, .05, .24), ENAMEL); m.box((0, .02, 1.1), (.06, .06, .4), IR); m.box((0, -.215, 1.32), (.34, .02, .07), c)
        return f
    for k, c, r in (("red", "#b8342a", BR), ("green", "#3f8a4a", BR), ("brass", "#d8b048", DIR), ("black", "#26262b", BR), ("blue", "#3a62b0", BR)): P["valve_"+k] = valve(c, r)

    def gauge_post(m):
        run(m, [(-.5, .1, .55), (.5, .1, .55)], .19, CU); m.lathe([(.22, 0), (.16, .5), (.12, 1.2)], DCU, 10, (0, .1, 0)); m.cyl((0, 0, 1.65), .56, .56, .2, BR, 20, (90, 0, 0)); m.cyl((0, -.12, 1.65), .47, .47, .05, ENAMEL, 20, (90, 0, 0)); [m.box((.37*math.cos(a), -.155, 1.65+.37*math.sin(a)), (.03, .02, .1), "#2a2420", (0, -math.degrees(a)+90, 0)) for a in [math.pi*(-.2+1.4*i/7) for i in range(8)]]; m.box((-.12, -.17, 1.73), (.36, .02, .045), "#b02a20", (0, 35, 0)); m.ball((0, -.17, 1.65), .05, "#2a2420", (1, .6, 1), 1)
    def split_pipe(m):
        run(m, [(-.5, 0, .55), (-.14, 0, .55)], .24, CU); run(m, [(.16, 0, .52), (.5, 0, .52)], .24, CU); flange(m, (-.46, 0, .55), .32, BR); flange(m, (.44, 0, .52), .32, BR)
        [m.box((.0+.12*s, .2*math.cos(a), .55+.2*math.sin(a)), (.2, .05, .09), DCU, (a*40, s*28, 0), top=.5) for s in (-1, 1) for a in (0, 1.2, 2.5, 3.8, 5)]
    def mended_pipe(m): run(m, [(-.5, 0, .55), (.5, 0, .55)], .24, CU); flange(m, (-.46, 0, .55), .32, BR); flange(m, (.44, 0, .55), .32, BR); m.cyl((0, 0, .55), .29, .29, .5, "#b8bcc2", 10, (0, 90, 0), tex="metal"); [m.ball((x, .28*math.cos(a), .55+.28*math.sin(a)), .04, DIR, (1, 1, 1), 1) for x in (-.18, .18) for a in [k*.785 for k in range(8)]]
    def steam_gate(m):
        [m.box((x, 0, .6), (.16, .16, 1.2), DWOOD) for x in (-1.4, 1.4)]; m.box((0, 0, 1.05), (2.9, .1, .16), ENAMEL); [m.box((-1.2+i*.6, 0, 1.05), (.28, .12, .17), "#a83a30") for i in range(5)]; m.box((0, -.07, .7), (1.3, .05, .44), WOOD); m.box((0, -.11, .74), (1.1, .02, .08), "#3a2a1a"); m.box((0, -.11, .62), (.8, .02, .06), "#3a2a1a")
        run(m, [(-1.5, .45, .16), (1.5, .45, .16)], .17, DCU); [m.box((x, .45, .3), (.05, .1, .26), "#140c0a", (0, 18*a, 0)) for x, a in ((-.9, 1), (-.1, -1), (.75, 1))]
    for f in (gauge_post, split_pipe, mended_pipe, steam_gate): P[f.__name__] = f

    def spring_pool(m):
        m.smooth = 34; m.cyl((0, 0, .02), 1.25, 1.25, .16, WAT, 14); m.cyl((0, 0, .11), .7, .7, .02, "#b4e4dc", 12); [m.ball((x, y, .13), r, FOAM, (1, 1, .3), 1) for x, y, r in ((.2, .3, .16), (-.3, .1, .12), (.05, -.35, .13), (.5, -.1, .08), (-.55, -.4, .09))]
        for i in range(13): a = i*2*math.pi/13; r = m.rng.uniform(.26, .4); m.ball((1.24*math.cos(a), 1.24*math.sin(a), .1), r, (TRAV, "#c4a67e", "#b98a5a")[i % 3], (1, 1, .8), 2, .12)
        m.ball((-1.05, .95, .3), .5, "#9a8f80", (1, .9, 1.1), 2, .14); m.ring((0, 0, .1), 1.02, .07, "#c8843c", 16, 4)
    def bath_pool(m):
        M = "#d5d0c4"; [m.box((0, y, .24), (4.9, .42, .48), M) for y in (-1.25, 1.25)]; [m.box((x, 0, .24), (.42, 2.9, .48), M) for x in (-2.25, 2.25)]; [m.box((0, y, .5), (5.0, .5, .07), "#ece8dc") for y in (-1.25, 1.25)]; [m.box((x, 0, .5), (.5, 3.0, .07), "#ece8dc") for x in (-2.25, 2.25)]
        m.box((0, 0, .3), (4.2, 2.2, .12), "#79c4bb", **F); m.box((-.4, .2, .363), (2.6, 1.0, .01), "#8fd6cc", (0, 0, 8), **F); [m.ball((x, y, .37), r, FOAM, (1, 1, .3), 1, **F) for x, y, r in ((-1.4, .4, .2), (-.6, -.5, .15), (.3, .5, .18), (1.1, -.2, .2), (1.6, .6, .13), (-1.7, -.6, .12))]; m.box((-1.6, -1.6, .13), (.9, .4, .26), M)
        run(m, [(2.25, 1.4, .5), (2.25, 1.4, 1.5), (1.5, .9, 1.5), (1.5, .9, 1.2)], .1, CU, 8); m.cyl((1.5, .9, .36), .05, .09, .84, "#c8ecec", 7, base=True); m.ring((2.25, 1.28, 1.2), .14, .03, "#b8342a", 10, 5, (90, 0, 0))
    def geyser_pad(m): m.smooth = 34; m.lathe([(.8, -1.0), (1.05, -.42), (1.16, -.2), (1.12, -.06), (1.0, -.02)], ["#a08a6a", "#b98a5a", TRAV, TRAV], 11); m.ring((0, 0, -.13), 1.13, .06, "#c8783a", 11, 4); [m.cyl((x, y, -.03), .2, .17, .04, shade(TRAV, k), 7) for x, y, k in ((.3, .3, .92), (-.35, -.1, 1.06), (.1, -.5, .95))]
    def geyser_vent(m): m.smooth = 34; m.lathe([(.62, -.9), (.6, -.34), (.46, -.1), (.3, .16), (.2, .2), (.15, .06)], ["#a08a6a", "#c8783a", "#e0b060", TRAV, "#5a4030"], 11); m.cyl((0, 0, .1), .15, .15, .03, "#241812", 9)
    def geyser_cone(m): m.smooth = 34; m.lathe([(1.25, 0), (1.05, .16), (.78, .3), (.55, .62), (.34, .84), (.24, .86), (.18, .6)], ["#c8783a", "#e0b060", TRAV, "#cdb48c", TRAV, "#5a4030"], 13); m.cyl((0, 0, .7), .2, .2, .04, "#241812", 9); [m.ball((x, y, .06), r, c, (1, 1, .5), 1, .15) for x, y, r, c in ((1.0, .5, .22, TRAV), (-.9, .7, .26, "#c4a67e"), (-.4, -1.05, .2, TRAV), (.8, -.8, .16, "#c8783a"))]
    for f in (spring_pool, bath_pool, geyser_pad, geyser_vent, geyser_cone): P[f.__name__] = f

    def tank(m, r=.82, h=2.3):
        m.box((0, 0, .12), (r*2.1, r*2.1, .24), DSTONE); m.lathe([(r*.96, .22), (r, .5), (r, h-.4), (r*.8, h-.08), (r*.4, h+.08), (.1, h+.1)], [DCU, CU, CU, CU, CU], 16); [m.ring((0, 0, z), r*1.01, .05, BR, 16, 5) for z in (.52, h-.42)]; rivets(m, r*1.01, .72, 14, s=.045); rivets(m, r*1.01, h-.62, 14, s=.045)
    def boiler(m): tank(m); m.box((0, -.82, .72), (.62, .14, .56), DIR); m.box((0, -.9, .7), (.42, .04, .34), HOT, **F); [m.box((x, -.93, .7), (.05, .03, .36), DIR) for x in (-.12, .0, .12)]; m.cyl((.3, -.78, 1.55), .2, .2, .1, BR, 12, (90, 0, 14)); m.cyl((.3, -.84, 1.55), .15, .15, .04, ENAMEL, 12, (90, 0, 14)); run(m, [(0, 0, 2.3), (0, 0, 2.9)], .16, DCU); m.cyl((0, 0, 2.9), .24, .2, .14, BR, 10, base=True)
    def letter_boiler(m): tank(m); m.box((0, -.84, 1.3), (.7, .12, .3), BR); m.box((0, -.91, 1.3), (.52, .03, .1), "#140c0a"); [m.box((x, -.98, z), (.34, .24, .03), ENAMEL, (r, 0, a)) for x, z, r, a in ((-.1, 1.3, 20, 8), (.12, 1.34, -14, -12))]; [m.box((x, y, .27+.03*i), (.36, .26, .03), shade(ENAMEL, .94+.03*(i % 3)), (0, 0, a)) for i, (x, y, a) in enumerate(((-.5, -1.02, 10), (-.3, -1.1, -20), (.2, -1.04, 34), (.45, -1.1, 4), (-.05, -1.12, 60), (.5, -.98, -30)))]; run(m, [(0, 0, 2.3), (0, 0, 2.9)], .16, DCU)
    def boiler_door(m): tank(m, .92, 2.5); m.box((0, -.86, 1.05), (.92, .2, 1.7), DWOOD); m.cyl((0, -.86, 1.88), .46, .46, .2, DWOOD, 14, (90, 0, 0)); m.box((0, -.98, 1.05), (.74, .06, 1.6), "#3f6a5a"); m.cyl((0, -.98, 1.86), .37, .37, .06, "#3f6a5a", 14, (90, 0, 0)); m.ball((.26, -1.03, 1.1), .06, BR); [m.box((-.1, -1.02, z), (.5, .02, .06), DIR) for z in (.6, 1.6)]; m.box((0, -1.05, .14), (1.0, .4, .28), STONE)
    for f in (boiler, letter_boiler, boiler_door): P[f.__name__] = f

    def gas_lamp(m): m.lathe([(.2, 0), (.14, .18), (.07, .3), (.055, 2.0)], CU, 10); m.ring((0, 0, 1.4), .09, .03, BR, 10, 5); [m.box((x*.15, 0, 1.94), (.3, .035, .035), BR, (0, x*-24, 0)) for x in (-1, 1)]; m.lathe([(.1, 2.0), (.19, 2.12), (.2, 2.34), (.12, 2.44)], "#ffe0a0", 10, mat="flame"); m.lathe([(.16, 2.44), (.22, 2.46), (.1, 2.6), (.03, 2.7)], BR, 10)
    def rail(m): [m.box((x, 0, .035), (.16, .98, .07), DWOOD) for x in (-.33, 0, .33)]; [m.box((0, y, .1), (1.0, .07, .09), IR) for y in (-.32, .32)]
    def ore_cart(m): m.poly([(-.62, .95), (-.48, .36), (.48, .36), (.62, .95)], .78, IR); m.box((0, 0, .97), (1.3, .86, .07), DIR); m.box((0, 0, .33), (.96, .6, .1), DWOOD); [m.cyl((x, y, .2), .17, .17, .08, DIR, 10, (90, 0, 0)) for x in (-.32, .32) for y in (-.35, .35)]; [m.ball((x, y, 1.0), r, "#26262b", (1, 1, .8), 1, .16, tex="rock") for x, y, r in ((-.3, .1, .26), (.05, -.1, .3), (.35, .12, .25), (.0, .22, .2))]
    def slag_heap(m): m.smooth = 34; [m.ball((x, y, z), r, c, (1.1, 1, .8), 2, .12) for x, y, z, r, c in ((0, 0, .35, 1.1, SL), (.9, .4, .2, .7, "#4a3e38"), (-.85, .3, .2, .72, "#332a28"), (.1, -.8, .1, .6, "#46403c"))]; [m.box((x, y, z), (l, .06, .07), HOT, (a, b, c), **F) for x, y, z, l, a, b, c in ((.2, -.86, .72, .5, 30, 20, 10), (-.5, -.6, .7, .4, 20, -30, -20), (.6, -.4, .85, .4, 0, 30, 40), (-.2, -.2, 1.22, .4, 0, 0, 60))]
    def junk_heap(m):
        c = (RUST, IR, CU, DCU, BR, DIR); m.ball((0, 0, .1), .95, "#4a423c", (1.1, 1, .55), 2, .14, tex="rock")
        for i in range(17): a = m.rng.uniform(0, 6.28); r = m.rng.uniform(.1, .95); z = .62-.5*r+m.rng.uniform(0, .15); k = c[i % 6]; o = tuple(m.rng.uniform(-60, 60) for _ in range(3)); [lambda: m.box((r*math.cos(a), r*math.sin(a), z), (.5, .3, .05), k, o), lambda: m.ring((r*math.cos(a), r*math.sin(a), z), .2, .05, k, 10, 4, o), lambda: m.cyl((r*math.cos(a), r*math.sin(a), z), .09, .09, .7, k, 8, o), lambda: m.box((r*math.cos(a), r*math.sin(a), z), (.24, .24, .24), k, o)][i % 4]()
        gear(m, (.35, -.55, .62), .34, BR, (70, 0, 20))
    def gear(m, at, r, c, rot=(0, 0, 0), t=.09):
        n = 10; pts = []
        for i in range(n*4): a = 2*math.pi*i/(n*4); q = r*(1.0 if i % 4 in (0, 1) else .8); pts.append((q*math.cos(a), q*math.sin(a)))
        m.poly(pts, t, c, pos=at, rot=rot); m.ring(at, r*.34, t*.45, DIR, 10, 4, (rot[0]+90, rot[1], rot[2]))
    def big_gears(m): gear(m, (-.35, 0, 1.0), .85, RUST, (0, 0, 0), .16); gear(m, (.72, .06, .55), .5, BR, (0, 8, 0), .14); m.box((-.35, .25, .5), (.2, .3, 1.0), DWOOD); m.box((.72, .25, .28), (.18, .3, .56), DWOOD); m.box((.1, .25, .05), (1.9, .5, .1), DWOOD)
    def chimney_stack(m): m.cut = 1.4; m.box((0, 0, .5), (2.0, 2.0, 1.0), DSTONE, top=.94); m.lathe([(.86, 1.0), (.8, 3.0), (.7, 6.4), (.62, 8.6)], BK, 12); [m.ring((0, 0, z), r, .1, DSTONE, 12, 4) for z, r in ((3.2, .82), (6.2, .74))]; m.lathe([(.62, 8.5), (.8, 8.6), (.8, 8.95), (.55, 8.95)], DBK, 12); m.cyl((0, 0, 8.9), .5, .5, .08, "#140c0a", 12)
    def tor_stack(m):
        m.smooth = 34; m.cut = 1.3; m.aod = 1.2; A = "#8a857c"; g["dye"](A, "rock")
        for x, y, z, r, s, k in ((0, 0, .8, 2.3, (1.1, 1, .7), .92), (.2, .1, 2.7, 1.8, (1.15, 1, .62), 1.0), (-.25, 0, 4.2, 1.5, (1.05, 1, .6), .96), (.15, -.1, 5.5, 1.35, (1.2, 1, .5), 1.05), (-.1, 0, 6.6, .95, (1.1, 1, .6), .98), (2.3, .7, .4, 1.1, (1, 1, .9), .88), (-2.2, .8, .4, 1.2, (1, 1, .8), .94), (1.5, -1.7, .2, .8, (1, 1, .8), 1.02)): m.ball((x, y, z), r, shade(A, k), s, 3, .07)
        [m.ball((x, y, z), r, "#6f8a4a", (1, 1, .25), 2, .1, tex="grass") for x, y, z, r in ((.3, -.2, 3.75, .9), (-.3, .1, 6.05, .6), (0, 0, 7.12, .6), (2.3, .6, 1.3, .6))]
    def limestone_block(m): m.box((0, 0, .32), (.95, .8, .64), "#cfc9b8", (0, 0, 6), top=.97, tex="rock"); m.box((.1, .05, .86), (.7, .6, .44), "#dcd6c6", (0, 0, -12), top=.96, tex="rock"); m.box((-.52, -.5, .14), (.34, .3, .28), "#c4bda8", (0, 0, 30), tex="rock")
    def rock_limestone(m): m.smooth = 30; [m.box((x, y, z), s, c, (r1, r2, a), top=t, tex="rock") for x, y, z, s, c, r1, r2, a, t in ((0, .05, .3, (.8, .7, .62), "#cfc9b8", 4, 5, 10, .82), (.34, -.2, .17, (.46, .42, .36), "#dcd6c6", 0, 8, -20, .8), (-.32, -.16, .2, (.44, .4, .42), "#bfb8a4", 6, 0, 32, .8), (.02, .1, .66, (.42, .4, .24), "#e4dfd0", 0, 6, 40, .78))]
    for f in (gas_lamp, rail, ore_cart, slag_heap, junk_heap, big_gears, chimney_stack, tor_stack, limestone_block, rock_limestone): P[f.__name__] = f

    def conveyor(m): [m.box((0, y, .5), (1.0, .09, .24), IR) for y in (-.42, .42)]; m.box((0, 0, .6), (1.0, .74, .06), "#26221f", tex="cloth"); [m.cyl((x, 0, .52), .07, .07, .76, RUST, 8, (90, 0, 0)) for x in (-.38, -.13, .12, .37)]; [m.box((.3, y, .2), (.1, .1, .42), IR) for y in (-.38, .38)]
    def conveyor_load(m): conveyor(m); m.box((-.1, 0, .74), (.6, .32, .18), "#8a8e94", (0, 0, 14), top=.8, tex="metal"); gear(m, (.3, -.1, .68), .16, BR, (90, 0, 0), .05)
    def cold_spring(m): m.smooth = 34; m.lathe([(1.0, 0), (.95, .6), (.72, .6), (.7, .5)], [STONE, "#a5a199", DSTONE], 14); m.cyl((0, 0, .62), .8, .74, .12, DIR, 14); m.ring((0, 0, .98), .34, .05, "#3a62b0", 14, 6); [m.box((0, 0, .98), (.62, .05, .05), "#3a62b0", (0, 0, a)) for a in (0, 60, 120)]; m.cyl((0, 0, .66), .05, .05, .34, BR, 8, base=True); [m.ball((x, y, z), r, "#6f8a4a", (1, 1, .5), 1, .15, tex="grass") for x, y, z, r in ((.85, .3, .55, .22), (-.7, .6, .5, .25), (-.3, -.92, .2, .2), (.6, -.75, .1, .2))]; run(m, [(.7, .5, .3), (1.4, 1.0, .3), (1.4, 1.0, 0)], .13, VER)
    def pipe_board(m):
        m.box((0, .1, 1.0), (1.9, .14, 1.9), DIR); [m.box((0, .1, z), (2.0, .2, .1), BR) for z in (.05, 1.95)]; [m.box((x, .1, 1.0), (.1, .2, 1.9), BR) for x in (-.97, .97)]
        for i in range(5):
            for j in range(5): x, z = -.68+.34*i, .32+.34*j; m.box((x, .01, z), (.3, .04, .3), "#4a4e55"); m.cyl((x, -.02, z), .05, .05, .28, CU if (i*3+j) % 4 else VER, 6, (0, 90*((i+j) % 2), 0)); m.ball((x, -.03, z), .06, BR)
        [m.box((x, .3, .5), (.14, .5, 1.0), IR) for x in (-.8, .8)]
    def fire_door(m): m.box((0, .15, 1.3), (2.3, .5, 2.6), DBK); m.cyl((0, -.1, 1.25), 1.0, 1.0, .16, DIR, 20, (90, 0, 0)); m.ring((0, -.12, 1.25), 1.0, .1, BR, 20, 6, (90, 0, 0)); m.ring((0, -.2, 1.25), .4, .06, IR, 14, 6, (90, 0, 0)); [m.box((0, -.2, 1.25), (.78, .06, .08), IR, (0, a, 0)) for a in (0, 60, 120)]; [m.cyl((.74*math.cos(a), -.2, 1.25+.74*math.sin(a)), .1, .1, .08, HOT, 8, (90, 0, 0), **F) for a in [k*1.047+.5 for k in range(6)]]
    def cold_tap(m): m.box((0, -.05, .24), (.86, .62, .48), STONE); m.box((0, -.05, .46), (.66, .42, .06), "#5a9ad0"); run(m, [(0, .38, 0), (0, .38, 1.15), (0, .05, 1.15), (0, .05, .98)], .09, VER, 8); m.ring((0, .32, 1.38), .16, .035, "#3a62b0", 12, 5, (90, 0, 0)); m.cyl((0, .36, 1.28), .03, .03, .24, BR, 6); m.cyl((0, .05, .5), .035, .05, .46, "#b8dcf0", 6, base=True)
    def coal_hopper(m): m.poly([(-.9, 1.25), (-.6, .4), (.6, .4), (.9, 1.25)], .84, RUST); m.box((0, 0, 1.27), (1.9, .92, .08), DIR); [m.box((x, 0, .2), (.12, .7, .42), IR) for x in (-.5, .5)]; [m.ball((x, y, 1.3), r, "#26262b", (1, 1, .7), 1, .16, tex="rock") for x, y, r in ((-.5, .1, .3), (0, -.1, .36), (.45, .1, .3), (.1, .25, .26))]; m.cyl((.95, -.3, .7), .03, .03, 1.3, WOOD, 6, (12, -10, 0)); m.box((1.08, -.44, .14), (.3, .06, .34), IR, (12, -10, 0))
    def lift(cable):
        def f(m):
            m.box((0, 0, .1), (1.8, 1.8, .2), WOOD, (0, 0 if cable else 7, 0)); [m.box((x, y, 1.3), (.12, .12, 2.6), DWOOD) for x in (-.8, .8) for y in (-.8, .8)]; [m.box((0, y, 2.6), (1.9, .14, .14), DWOOD) for y in (-.8, .8)]; m.box((0, 0, 2.7), (.16, 1.9, .16), DWOOD); m.ring((0, 0, 3.05), .42, .07, IR, 16, 6, (90, 0, 0)); [m.box((0, 0, 3.05), (.8, .05, .06), IR, (0, a, 0)) for a in (0, 60, 120)]; m.box((0, 0, 2.86), (.1, .3, .4), BR); [m.box((0, y, .75), (1.7, .06, .08), WOOD) for y in (.8,)]
            if cable: [m.cyl((x, 0, 1.6), .025, .025, 2.9, DIR, 5) for x in (-.42, .42)]; m.box((.6, -.55, .7), (.24, .24, 1.0), IR); m.cyl((.6, -.55, 1.35), .025, .025, .4, BR, 6, (0, 24, 0)); m.ball((.68, -.55, 1.54), .07, "#b8342a")
            else: m.cyl((-.42, 0, 2.5), .025, .025, 1.1, DIR, 5); [m.ring((-.3+.2*i, -.4+.1*i, .27), .24, .03, DIR, 10, 4) for i in range(3)]
        return f
    P["lift"] = lift(True); P["lift_broken"] = lift(False)
    def workbench(m): m.box((0, 0, .7), (1.9, .8, .1), WOOD); [m.box((x, y, .33), (.12, .12, .66), DWOOD) for x in (-.85, .85) for y in (-.3, .3)]; gear(m, (-.6, -.1, .8), .2, BR, (90, 0, 0), .05); gear(m, (-.3, .15, .8), .14, CU, (90, 0, 0), .05); m.lathe([(.16, .76), (.2, .86), (.2, 1.02), (.1, 1.12)], CU, 12, (.25, .05, 0)); [m.cyl((.25+x, -.15, .97), .05, .05, .05, "#bff0e8", 8, (90, 0, 0)) for x in (-.07, .07)]; m.box((.72, 0, .85), (.22, .3, .2), IR); m.box((.72, -.3, .92), (.05, .3, .05), IR); m.box((-.1, -.25, .77), (.3, .2, .02), ENAMEL, (0, 0, 12)); m.cyl((.55, -.25, .8), .03, .03, .3, WOOD, 6, (90, 0, 40))
    def file_shelf(m): m.box((0, .12, 1.0), (1.9, .42, 2.0), DWOOD); [(m.box((-.7+.35*i, -.07, .24+.36*j), (.31, .08, .32), "#241812"), m.box((-.7+.35*i, -.08, .17+.36*j), (.25, .08, .1+.05*((i+j) % 3)), ("#e8dcc0", "#c8a88a", "#a84a3a", "#8aa0b0", "#d8c070")[(i*2+j) % 5])) for i in range(5) for j in range(5)]
    def coffee_pot(m): m.box((0, 0, .36), (.8, .6, .72), DWOOD, top=.95); m.box((0, 0, .75), (.9, .7, .06), WOOD); m.lathe([(.16, .78), (.18, .9), (.12, 1.16), (.13, 1.2)], DIR, 10, (-.1, .05, 0)); m.cyl((.1, .05, 1.06), .03, .02, .22, DIR, 6, (0, 50, 0)); m.ring((-.28, .05, 1.0), .09, .02, DIR, 8, 4, (90, 0, 0)); [(m.cyl((x, y, .78), .07, .07, .13, ENAMEL, 8, base=True), m.cyl((x, y, .9), .055, .055, .02, "#1a100a", 8)) for x, y in ((.26, .1), (.2, -.16), (-.25, -.18))]
    def towels(m): m.box((0, 0, .05), (.9, .6, .1), DWOOD); [m.box((x, 0, .16+.11*k), (.38, .5, .1), c, (0, 0, a), top=.96, tex="cloth") for x in (-.21, .21) for k, (c, a) in enumerate((("#efeae0", 2), ("#d8e4e8", -3), ("#efeae0", 4), ("#e8d0c0", -2), ("#efeae0", 1)))]
    def towel_cart(m): P["cart"](m); [m.box((-.62+.31*i, -.22+.22*(j % 3), .76+.12*k), (.3, .26, .11), ("#efeae0", "#d8e4e8", "#e8d0c0")[(i+j+k) % 3], (0, 0, (i*7+j*5) % 9-4), tex="cloth") for i in range(5) for j in range(3) for k in range(4 if i in (1, 2, 3) else 2)]
    def ember_hearth(m):
        m.lathe([(.4, 0), (.34, .12), (.14, .24), (.14, .4), (.42, .62), (.5, .78), (.4, .78), (.3, .66)], [DIR, DIR, CU, CU, CU, BR, DIR], 14); [m.ball((.2*math.cos(a), .2*math.sin(a), .74), .13, "#26262b", (1, 1, .7), 1, .16, tex="rock") for a in (0, 1.3, 2.6, 3.9, 5.2)]
        m.cyl((0, 0, .72), .32, .0, .95, HOT, 9, base=True, **F); m.ball((0, 0, .92), .3, HOT, (1, 1, .9), 2, **F); m.ball((0, -.08, .9), .24, HOT2, (1, 1, .95), 2, **F); [m.ball((x, -.3, .98), .04, "#3a1408", (1, .6, 1.4), 1, **F) for x in (-.09, .09)]; m.box((0, -.31, .86), (.1, .02, .025), "#3a1408", **F); [m.cyl((x, .02, .95), .1, 0, h, HOT, 6, (0, a, 0), base=True, **F) for x, h, a in ((-.2, .42, -16), (.2, .5, 14))]
    def plaque(m): m.box((0, 0, .5), (.12, .12, 1.0), IR); m.box((0, -.06, 1.05), (.9, .08, .6), BR, (-18, 0, 0)); [m.box((0, -.13, 1.2-.13*i), (.66-.1*(i % 2), .02, .05), DIR, (-18, 0, 0)) for i in range(3)]
    for f in (conveyor, conveyor_load, cold_spring, pipe_board, fire_door, cold_tap, coal_hopper, workbench, file_shelf, coffee_pot, towels, towel_cart, ember_hearth, plaque): P[f.__name__] = f

def items(F, g):
    LONG = g["LONG"]; shade = g["shade"]
    def cog(m, c, d):
        n = 9; pts = []
        for i in range(n*4): a = 2*math.pi*i/(n*4); q = .36*(1.0 if i % 4 in (0, 1) else .8); pts.append((q*math.cos(a), q*math.sin(a)))
        m.poly(pts, .1, c); m.ring((0, 0, 0), .17, .035, shade(c, .8), 12, 5, (90, 0, 0)); m.cyl((0, 0, 0), .09, .09, .13, d, 10, (90, 0, 0))
    def plate(m, c, d): m.box((0, 0, 0), (.74, .52, .06), c, (0, 0, 0), tex="metal"); [m.ball((x, y, .04), .04, d, (1, 1, .7), 1) for x in (-.3, 0, .3) for y in (-.2, .2)]
    def mug(m, c, d): m.lathe([(.2, -.26), (.22, -.24), (.2, .2), (.17, .2), (.17, .1)], "#a87a4a", 12, tex="grain"); m.ring((0, 0, -.12), .215, .02, "#565a60", 12, 4); m.ring((0, 0, .1), .21, .02, "#565a60", 12, 4); m.ring((.27, 0, -.02), .13, .03, "#a87a4a", 10, 5, (90, 0, 0)); [m.ball((x, y, .22), .1, "#f2e6c8", (1, 1, .7), 1) for x, y in ((0, 0), (.1, .06), (-.09, .05), (.02, -.1))]; m.cyl((0, 0, .15), .165, .165, .06, c, 12)
    def core(m, c, d): m.smooth = 30; m.ball((0, 0, 0), .32, "#3a302c", (1.1, 1, .95), 2, .12, tex="rock"); [m.box((x, y, z), (.05, .3, .05), c, (a, 0, b)) for x, y, z, a, b in ((.1, -.2, .2, 40, 20), (-.15, -.15, .22, 30, -40), (.02, -.3, 0, 0, 80), (.25, -.1, .08, 60, 10), (-.28, -.05, .05, 70, -10))]; m.ball((0, -.22, .16), .1, d, (1, 1, .8), 1)
    F["cog"] = (cog, (78, 0, 20)); F["plate"] = (plate, (55, 0, 30)); F["mug"] = (mug, (72, 0, 20)); F["core"] = (core, (62, 0, 20))

def chars(C, g):
    _dyes(g); M, empty, eyes = g["M"], g["empty"], g["eyes"]
    def machine(nine):
        A, B, T = (CU, DCU, BR) if not nine else ("#b8bcc2", "#8a8e94", BR)
        root = empty("root"); hips = M().lathe([(.2, -.1), (.26, 0), (.24, .12)], B, 12).obj("hips", root, (0, 0, .82))
        t = M().lathe([(.2, .02), (.33, .14), (.37, .36), (.34, .56), (.2, .66), (.12, .68)], [B, A, A, A, B], 14).ring((0, 0, .15), .33, .03, T, 14, 5).ring((0, 0, .55), .335, .03, T, 14, 5)
        t.cyl((0, -.34, .36), .13, .13, .06, T, 12, (90, 0, 0)).cyl((0, -.38, .36), .1, .1, .03, ENAMEL if not nine else "#2f5a3a", 12, (90, 0, 0)).cyl((0, .42, .36), .035, .035, .2, T, 6, (90, 0, 0)); [t.ring((x, .54, .36), .09, .025, T, 10, 4, (90, 0, 0)) for x in (-.1, .1)]
        if nine: t.poly([(-.14, .57), (-.14, .69), (0, .635), (.14, .69), (.14, .57), (0, .625)], .06, "#a8323a", pos=(0, -.27, 0), tex="cloth").box((0, -.41, .36), (.05, .02, .11), ENAMEL)
        torso = t.obj("torso", hips, (0, 0, .1))
        h = M().cyl((0, 0, -.04), .09, .09, .12, B, 8).lathe([(.18, .02), (.22, .1), (.22, .3), (.16, .4), (.06, .44)], A, 12).ring((0, 0, .1), .22, .022, T, 12, 4); [h.cyl((x, -.2, .22), .075, .075, .08, T, 10, (90, 0, 0)) for x in (-.09, .09)]; [h.cyl((x, -.245, .22), .052, .052, .02, "#ffd23a" if not nine else "#9ff0e0", 10, (90, 0, 0)) for x in (-.09, .09)]; h.box((0, -.215, .08), (.16, .02, .05), "#2a201c")
        if nine: h.box((0, -.235, .135), (.24, .04, .045), "#4a3020").cyl((0, 0, .42), .2, .2, .03, "#2a2a33", 12).cyl((0, 0, .43), .14, .13, .2, "#2a2a33", 12, base=True)
        else: h.cyl((0, 0, .42), .03, .03, .16, T, 6, base=True).ball((0, 0, .6), .05, "#c03a2a")
        h.obj("head", torso, (0, 0, .7))
        for k, x in (("R", -1), ("L", 1)):
            arm = M().ball((0, 0, 0), .11, T, (1, 1, 1), 2).cyl((0, 0, -.18), .06, .06, .32, B, 8).obj("arm"+k, torso, (x*.44, 0, .52)); fore = M().ball((0, 0, 0), .08, T, (1, 1, 1), 2).cyl((0, 0, -.17), .075, .095, .28, A, 10).box((-.05, -.02, -.36), (.04, .1, .12), B).box((.05, -.02, -.36), (.04, .1, .12), B).obj("fore"+k, arm, (0, 0, -.36)); empty("hand"+k, fore, (0, 0, -.36))
            leg = M().ball((0, 0, 0), .1, T, (1, 1, 1), 2).cyl((0, 0, -.18), .065, .065, .3, B, 8).obj("leg"+k, hips, (x*.16, 0, -.06)); M().ball((0, 0, 0), .08, T, (1, 1, 1), 2).cyl((0, 0, -.17), .08, .1, .28, A, 10).box((0, -.06, -.35), (.18, .32, .09), B).obj("shin"+k, leg, (0, 0, -.36))
        return root
    C["automaton"] = lambda: machine(False); C["nine"] = lambda: machine(True)

    def clinker():
        """A smith the size of a house, made of slag. What glows is the material "hot", which the fight turns from red to white."""
        root = empty("root"); s = "#443833"; d = "#2f2623"; W = "#ffffff"; r = g["M"]
        def cracks(m, l): [m.box(p, (.05, .05, L), W, a, mat="hot") for p, L, a in l]; return m
        hips = r().ball((0, 0, 0), .36, d, (1.2, 1, .75), 2, .1, tex="rock").box((0, -.3, -.12), (.5, .08, .5), "#5a4a44", (8, 0, 0), top=.9, tex="rock").obj("hips", root, (0, 0, .92))
        t = r().ball((0, 0, .42), .56, s, (1.15, .85, 1), 2, .1, tex="rock").ball((0, -.2, .3), .34, d, (1.1, .8, 1), 2, .12, tex="rock"); [t.ball((x*.56, .02, .74), .24, d, (1, 1, .9), 2, .14, tex="rock") for x in (-1, 1)]
        cracks(t, [((-.2, -.44, .5), .4, (10, 34, 0)), ((.18, -.46, .42), .46, (6, -24, 0)), ((0, -.5, .2), .3, (0, 80, 0)), ((.42, -.3, .62), .3, (0, 40, 20)), ((-.44, -.28, .3), .28, (0, -20, -20)), ((.0, .42, .5), .6, (0, 20, 0)), ((.3, .36, .36), .4, (0, -40, 0))]); t.ball((0, -.44, .56), .13, W, (1, .5, 1), 1, mat="hot"); torso = t.obj("torso", hips, (0, 0, .1))
        h = r().ball((0, 0, .16), .27, s, (.95, 1, 1.05), 2, .07, tex="rock").box((0, -.24, .09), (.1, .1, .12), d, (12, 0, 0), top=.7, tex="rock").box((0, -.2, .27), (.4, .1, .07), d, (-10, 0, 0), tex="rock"); [h.ball((x, -.235, .2), .05, W, (1.2, .6, .9), 1, mat="hot") for x in (-.1, .1)]; h.box((0, -.25, -.0), (.2, .05, .045), W, (0, 0, 0), mat="hot")
        [h.cyl((x, y, .32), .11, 0, l, W, 6, (b, a, 0), base=True, mat="hot") for x, y, l, a, b in ((0, 0, .55, 0, -8), (-.14, .02, .42, -20, -14), (.14, .02, .46, 20, -14), (0, .14, .5, 4, -34), (-.1, .16, .36, -14, -46), (.1, .16, .38, 14, -46))]; h.obj("head", torso, (0, 0, .92))
        for k, x in (("R", -1), ("L", 1)):
            arm = cracks(r().ball((0, 0, -.16), .24, s, (1, 1, 1.35), 2, .12, tex="rock"), [((0, -.22, -.16), .34, (0, 20*x, 0))]).obj("arm"+k, torso, (x*.72, 0, .72)); f = r().ball((0, 0, -.24), .25, d, (1, 1, 1.4), 2, .12, tex="rock"); cracks(f, [((0, -.24, -.2), .36, (0, -16*x, 0)), ((x*.2, -.12, -.3), .3, (0, 10, 30))])
            if k == "R": f.box((0, -.05, -.62), (.52, .78, .42), IR, (0, 0, 0), top=.92).box((0, -.45, -.62), (.4, .03, .3), W, mat="hot")
            else: f.ball((0, -.04, -.56), .2, s, (1, 1.1, .8), 2, .14, tex="rock")
            fore = f.obj("fore"+k, arm, (0, 0, -.42)); empty("hand"+k, fore, (0, 0, -.5))
            leg = r().ball((0, 0, -.16), .23, d, (1, 1, 1.2), 2, .1, tex="rock").obj("leg"+k, hips, (x*.27, 0, -.1)); cracks(r().ball((0, -.03, -.22), .24, s, (1.05, 1.25, 1.1), 2, .1, tex="rock"), [((0, -.3, -.2), .26, (0, 14*x, 0))]).obj("shin"+k, leg, (0, 0, -.4))
        return root
    C["clinker"] = clinker

    def ksprite():
        """A small copper kettle that has had enough."""
        root = empty("root"); m = M().lathe([(.13, -.2), (.27, -.14), (.33, .02), (.27, .18), (.14, .25)], [DCU, CU, CU, CU], 14).ring((0, 0, .02), .335, .022, BR, 14, 4); run(m, [(.0, -.26, .0), (0, -.42, .08), (0, -.5, .22)], .06, CU, 8, taper=.035); m.ball((-.12, -.27, .1), .065, "#f4f0e4").ball((.12, -.27, .1), .065, "#f4f0e4").ball((-.12, -.325, .1), .03, "#15110f").ball((.12, -.325, .1), .03, "#15110f"); [m.box((x*.12, -.31, .19), (.12, .03, .03), DCU, (0, x*22, 0)) for x in (-1, 1)]; run(m, [(0, .3, .12), (0, .44, .06), (0, .42, -.08), (0, .3, -.1)], .03, DIR, 6); bo = m.obj("body", root, (0, 0, .5))
        M().lathe([(.16, .0), (.15, .04), (.06, .09), (.02, .1)], BR, 12).ball((0, 0, .13), .045, DIR).ball((.02, 0, .26), .09, "#f4fafa", (1, 1, 1), 2, .05).ball((-.05, .03, .4), .12, "#f8fcfc", (1, 1, 1), 2, .05).ball((.05, .02, .56), .08, "#ffffff", (1, 1, 1), 2, .05).obj("head", bo, (0, 0, .25))
        for s_, x in (("R", -1), ("L", 1)): w = M(); run(w, [(0, 0, 0), (x*.16, -.04, -.06), (x*.22, -.14, -.02)], .03, DIR, 6); w.ball((x*.22, -.16, -.01), .06, BR); w.obj("wing"+s_, bo, (x*.31, 0, .02)); M().cyl((0, 0, -.12), .03, .03, .22, DIR, 6).box((0, -.05, -.24), (.13, .22, .05), BR).obj("leg"+("0" if x < 0 else "1"), root, (x*.13, 0, .3))
        return root
    C["ksprite"] = ksprite

    def ember():
        """What is left of Brenna Clinker: one flame, with manners."""
        root = empty("root"); H = "#ff8424"; Y = "#ffd048"; bo = M(); bo.ao = 0
        bo.lathe([(.02, -.3), (.2, -.18), (.26, 0), (.2, .16), (.1, .3)], [H, H, H, H], 12).ball((0, -.09, -.03), .19, Y, (1, .9, 1.05), 2); b = bo.obj("body", root, (0, 0, .75)); h = M(); h.ao = 0
        h.cyl((0, 0, .1), .16, 0, .52, H, 8, base=True).cyl((-.13, 0, .02), .1, 0, .32, H, 6, (0, -22, 0), base=True).cyl((.13, 0, .02), .1, 0, .36, H, 6, (0, 20, 0), base=True).cyl((0, -.07, .1), .09, 0, .34, Y, 6, base=True); [h.ball((x, -.25, -.0), .034, "#4a1a08", (1, .6, 1.5), 1) for x in (-.08, .08)]; h.box((0, -.262, -.1), (.08, .02, .02), "#4a1a08"); h.obj("head", b, (0, 0, .05))
        for s_, x in (("R", -1), ("L", 1)): w = M(); w.ao = 0; w.cyl((0, 0, 0), .06, 0, .28, H, 6, (0, x*70, 0), base=True); w.obj("wing"+s_, b, (x*.18, 0, -.04))
        return root
    C["ember"] = ember
