"""Models for the Glassmoor: glass that used to be other things, a tower built downwards, and the animals that moved in."""
import math
GL = "#bfe6ea"; GM = "#8fcfd8"; GD = "#5fa9b8"; GX = "#3a7a8c"; SAND = "#d8ba7a"; MAS = "#8d95a3"; MASD = "#6b7382"; BRASS = "#c9a23a"; CREAM = "#e8dcc0"; INK = "#1c2030"; LIT = "#ffc868"; PET = "#9fb0ae"; PETD = "#748886"

def props(P, g):
    WOOD, DWOOD, STONE, DSTONE, IRON, shade, mix = (g[k] for k in ("WOOD", "DWOOD", "STONE", "DSTONE", "IRON", "shade", "mix"))
    rng = range
    def add(f): P[f.__name__] = f; return f
    def spike(m, x, y, h, r, lean=0, turn=0, c=GL, n=5):
        """One splinter of glass: a dark root, a clear middle and a bright edge."""
        m.cyl((x, y, -.05), r, r*.72, h*.42, shade(c, .74), n, (0, lean, turn), base=True, tex="flat")
        a = math.radians(lean); b = math.radians(turn); d = h*.40-.05
        m.cyl((x+math.sin(a)*math.cos(b)*h*.40, y+math.sin(a)*math.sin(b)*h*.40, math.cos(a)*h*.40-.05), r*.74, 0, h*.62, c, n, (0, lean, turn), base=True, tex="flat")
    @add
    def glass_shards(m): m.jit = .10; spike(m, 0, 0, 1.0, .20, 5, 20); spike(m, .24, .08, .66, .13, 22, 10, GM); spike(m, -.2, .12, .55, .12, 20, 170); spike(m, .02, -.22, .42, .10, 26, 260, GM)
    @add
    def glass_shards_big(m): m.jit = .10; spike(m, 0, .1, 2.9, .42, 6, 40, GL, 6); spike(m, .5, 0, 1.9, .28, 18, 5, GM); spike(m, -.48, .1, 1.6, .26, 17, 175); spike(m, .1, -.42, 1.1, .2, 24, 275, GM); spike(m, -.2, .5, 1.3, .2, 20, 110, GD)
    @add
    def glass_spire(m):
        m.jit = .12; spike(m, 0, .2, 8.6, .95, 5, 30, GL, 6); spike(m, 1.0, -.1, 5.4, .62, 13, 0, GM, 6); spike(m, -.95, .1, 4.4, .55, 14, 180, GL, 6); spike(m, .3, -.9, 3.0, .42, 18, 280, GM); spike(m, -.5, 1.0, 3.6, .4, 16, 120, GD)
        for i in rng(9): a = i*2.4; m.ball((math.cos(a)*1.5, math.sin(a)*1.4, .06), .22, GM, (1, 1, .55), 1, .2, tex="flat")
    @add
    def glass_ripple(m): m.jit = .06; m.ball((0, 0, -.12), .8, GM, (1.3, .8, .3), 2, .03, tex="flat"); m.ball((.5, .3, -.1), .4, GL, (1.2, .9, .4), 1, .05, tex="flat")
    @add
    def glass_tuft(m):
        for i in rng(8): a = i*2.4; r = .06+.02*i; m.cyl((math.cos(a)*r, math.sin(a)*r, 0), .03, 0, .34+.09*(i % 3), GL if i % 2 else GM, 3, (0, 16+i*2, math.degrees(a)), base=True, tex="flat")
    @add
    def petrified_tree(m):
        m.jit = .07; m.cyl((0, 0, 0), .46, .28, .5, PETD, 8, base=True, tex="bark"); m.cyl((0, 0, .45), .29, .2, 1.6, PET, 8, (0, 3, 0), base=True, tex="bark"); m.cyl((.08, 0, 2.0), .19, .12, .9, PET, 7, (0, 12, 0), base=True, tex="bark"); m.cyl((.27, 0, 2.86), .12, .09, .16, GL, 7, (0, 12, 0), base=True, tex="flat")
        for a, z, l, t in ((10, 1.3, 1.1, 58), (135, 1.6, 1.0, 52), (250, 1.1, .9, 60), (75, 2.1, .7, 45), (200, 2.3, .8, 48)):
            b = math.radians(a); s = math.radians(t); m.cyl((math.cos(b)*.1, math.sin(b)*.1, z), .09, .045, l, PET, 5, (0, t, a), base=True, tex="bark"); m.ball((math.cos(b)*(.1+math.sin(s)*l), math.sin(b)*(.1+math.sin(s)*l), z+math.cos(s)*l), .09, GL, (1, 1, 1.3), 1, .2, tex="flat")
        for i in rng(5): a = i*1.26; m.cyl((math.cos(a)*.34, math.sin(a)*.34, .08), .12, .03, .5, PETD, 5, (0, 70, math.degrees(a)), base=True, tex="bark")
    @add
    def petrified_stump(m): m.cyl((0, 0, 0), .46, .3, .4, PETD, 8, base=True, tex="bark"); m.cyl((0, 0, .4), .28, .28, .03, GL, 8, tex="flat"); m.cyl((0, 0, .42), .16, .16, .02, GM, 8, tex="flat")
    # The people that Oriel looked at, and their animals. They're made of the same parts as everybody else: see statues.py.
    import statues as S, os
    from blender_lib import oval
    def base(m, r=.42): m.tex = "flat"; m.loft([oval((0, 0, z), a, a*.94, 13) for z, a in ((0, r), (.05, r*1.02), (.085, r*.86))], [GD, GM])
    STAND = dict(legL=(-10, -3, 0), shinL=(8, 0, 0), legR=(9, 4, 0), shinR=(6, 0, 0))
    @add
    def glass_statue_man(m):
        """He is raising his hat to somebody."""
        m.jit = .02; base(m)
        def hat(q, x):
            if x > 0: return
            q.loft([oval((-.256, -.13, z), a, a*1.08, 14) for z, a in ((.800, .185), (.812, .185), (.816, .118), (.900, .100), (.930, .060))], [GM, GD, GL, GL])
        S.figure(m, "face hair neck shirt vest sleeves hands trousers boots moust", dict(STAND, armR=(-140, 22, 0), foreR=(-52, -20, 0), handR=(175, 0, 0), armL=(6, -8, 0), foreL=(-24, 0, 0), chest=(8, 0, 0), head=(8, 0, -14)), GL, (0, 0, .085), hold=hat, dark=GX)
    @add
    def glass_statue_man_2(m):
        """He was only asking the way, and still is."""
        m.jit = .02; base(m)
        def sheet(q, x):
            if x < 0: return
            y = -.10; q._add([(.06, y, .90), (.36, y, .90), (.36, y-.24, .92), (.06, y-.24, .92), (.06, y, .892), (.36, y, .892), (.36, y-.24, .912), (.06, y-.24, .912)], [(0, 1, 2, 3), (7, 6, 5, 4)], "#e6fbff"); [q.box((.21, y-.06-.05*k, .908+.004*k), (.20-.05*(k % 2), .010, .004), GX) for k in range(3)]
        S.figure(m, "face hair_crop neck shirt sleeves jerkin hands trousers shoes strawhat goatee", dict(STAND, armR=(-84, 30, 0), foreR=(-10, 0, 0), armL=(-8, -6, 0), foreL=(-62, 20, 0), handL=(18, 0, 0), head=(2, 0, -30), chest=(0, 0, -10)), GL, (0, 0, .085), hold=sheet, dark=GX)
    @add
    def glass_statue_man_3(m):
        """She has put down her basket and is looking up. Whatever it was, she saw it first."""
        m.jit = .02; base(m, .46)
        S.figure(m, "face hair_bun neck bodice sleeves hands skirt shoes scarf", dict(armR=(-128, 6, 0), foreR=(-66, -26, 0), armL=(-20, -26, 0), foreL=(-30, 0, 0), head=(-20, 0, 12), jaw=(14, 0, 0), chest=(-6, 0, 0)), GL, (0, 0, .085), dark=GX)
        m.loft([oval((.34, -.20, z), a, a*.75, 11) for z, a in ((.085, .12), (.24, .16), (.25, .14))], [GM, GD], tex="straw"); m.ring((.34, -.20, .25), .135, .012, GM, 12, 4, (90, 0, 0), .5); [m.ball((.34+x, -.20+y, .26), .05, GX) for x, y in ((-.05, .0), (.05, .02), (0, -.05))]
    @add
    def glass_statue_sheep(m):
        import build_beasts as BB
        m.jit = .02; base(m, .50); S.animal(m, BB.sheep, GL, (0, .02, .07), pose=dict(head=(10, 0, 16)), dark=GX)
    @add
    def glass_statue_goat(m):
        import importlib.util
        sp = importlib.util.spec_from_file_location("pack_peaks", os.path.join(os.path.dirname(os.path.abspath(S.__file__)), "packs", "peaks.py")); high = importlib.util.module_from_spec(sp); sp.loader.exec_module(high); C = {}
        import build_characters as BC
        high.chars(C, vars(BC)); m.jit = .02; base(m, .50); S.animal(m, C["ibex"], GL, (0, .04, .07), pose=dict(head=(-14, 0, -22)), dark=GX)
    @add
    def glass_ribs(m):
        m.jit = .06; m.tex = "flat"
        for i in rng(6):
            r = 1.75-.16*abs(i-2)
            for s in (-1, 1):
                pts = [(s*math.cos(a)*r, math.sin(a)*r*1.25) for a in (-.25, .15, .5, .85, 1.2)]
                for k in rng(4):
                    (x0, z0), (x1, z1) = pts[k], pts[k+1]; L = math.hypot(x1-x0, z1-z0); m.cyl(((x0+x1)/2, -2.6+i*1.05, (z0+z1)/2), .17-.03*k, .14-.03*k, L*1.08, GL if (i+k) % 2 else GM, 6, (0, math.degrees(math.atan2(x1-x0, z1-z0)), 0))
        m.ball((0, -4.0, .5), .75, GL, (1, 1.35, .8), 2, .04); m.ball((-.3, -4.62, .72), .16, GX); m.ball((.3, -4.62, .72), .16, GX)
    # ---- the camp
    def cloth(m, c1, c2, w, d, h, sag=.18, torn=False):
        n = 6
        for i in rng(n):
            if torn and i in (1, 2, 4): continue
            x0, x1 = -w/2+w*i/n, -w/2+w*(i+1)/n; c = c1 if i % 2 == 0 else c2
            for a, b in ((-d/2, 0), (0, d/2)):
                za, zb = (h, h+sag+.25) if a < 0 else (h+sag+.25, h); L = math.hypot(b-a, zb-za); m.box(((x0+x1)/2, (a+b)/2, (za+zb)/2), (x1-x0-.005, L, .04), c, (math.degrees(math.atan2(zb-za, b-a)), 0, 0), tex="cloth")
            m.poly([((x0), 0), ((x0+x1)/2, -.2), (x1, 0)][::-1], .03, c, pos=(0, -d/2, h+.02), tex="cloth"); m.poly([((x0), 0), ((x0+x1)/2, -.2), (x1, 0)][::-1], .03, c, pos=(0, d/2, h+.02), tex="cloth")
    def poles(m, w, d, h): [m.cyl((x*(w/2-.1), y*(d/2-.1), 0), .06, .05, h+.05, DWOOD, 6, base=True) for x in (-1, 1) for y in (-1, 1)]
    @add
    def glass_awning(m): poles(m, 3, 3, 2.35); cloth(m, "#c8583a", CREAM, 3.1, 3.1, 2.35)
    @add
    def glass_awning_torn(m): poles(m, 3, 3, 2.35); cloth(m, "#a8604a", "#c8bca0", 3.1, 3.1, 2.35, .05, True); m.box((.7, .4, .06), (1.1, .5, .05), "#a8604a", (4, 3, 25), tex="cloth"); m.box((-.5, -.8, .9), (.06, .3, 1.3), "#c8bca0", (8, 4, 0), tex="cloth")
    def tent(m, c1, c2):
        m.jit = .04
        for k in rng(10):
            a0, a1 = 2*math.pi*k/10, 2*math.pi*(k+1)/10; c = c1 if k % 2 else c2
            if k == 7: continue
            lo = [(math.cos(a)*1.42, math.sin(a)*1.42) for a in (a0, a1)]; V = [(*lo[0], 0), (*lo[1], 0), (lo[1][0]*.98, lo[1][1]*.98, 1.25), (lo[0][0]*.98, lo[0][1]*.98, 1.25), (0, 0, 2.35)]
            m._add(V, [(0, 1, 2, 3), (3, 2, 4)], c, tex="cloth"); m._add([(p[0]*.96, p[1]*.96, p[2]*.98) for p in V], [(3, 2, 1, 0), (4, 2, 3)], shade(c, .5), tex="cloth")
        a0, a1 = 2*math.pi*7/10, 2*math.pi*8/10; q = [(math.cos(a)*1.4, math.sin(a)*1.4, 1.25) for a in (a0, a1)]; m._add([*q, (0, 0, 2.35)], [(0, 1, 2)], c1, tex="cloth")
        m.cyl((0, 0, 0), .05, .05, 2.6, DWOOD, 6, base=True); m.ball((0, 0, 2.62), .09, BRASS); m.ring((0, 0, 1.25), 1.42, .035, BRASS, 20, 4); m.box((0, -.2, .05), (1.3, 1.5, .06), "#7a3a3a", tex="cloth"); m.ball((-.55, .35, .18), .24, "#3f6a7a", (1.3, 1, .6), tex="cloth"); m.ball((.5, .5, .18), .22, "#c8a040", (1.2, 1, .6), tex="cloth")
    @add
    def glass_tent(m): tent(m, "#3f7a86", CREAM)
    @add
    def glass_tent_red(m): tent(m, "#a8483a", CREAM)
    @add
    def glass_tent_raider(m): tent(m, "#6a4a34", "#b89868"); [m.cyl((math.cos(a)*1.5, math.sin(a)*1.5, 0), .05, .01, 1.7, "#e8dcc0", 5, (0, 8, math.degrees(a)), base=True) for a in (.4, 1.9, 3.1)]
    @add
    def glass_lantern(m):
        m.cyl((0, 0, 0), .16, .12, .12, DWOOD, 7, base=True); m.cyl((0, 0, 0), .06, .045, 2.7, DWOOD, 6, base=True); m.box((.24, 0, 2.62), (.6, .06, .06), DWOOD)
        m.cyl((.48, 0, 2.3), .15, .17, .32, LIT, 7, mat="flame"); m.cyl((.48, 0, 2.5), .2, .04, .14, BRASS, 7, base=True); m.cyl((.48, 0, 2.08), .1, .17, .07, BRASS, 7, base=True); m.box((0, 0, 1.5), (.3, .03, .4), "#c8583a", (0, 0, 20), tex="cloth")
    @add
    def glass_string(m):
        for i in rng(9): t = i/8; x = -2+4*t; z = 2.6-.55*math.sin(math.pi*t); m.ball((x, 0, z), .085, (LIT, "#ff9a58", "#ffe9a0")[i % 3], (1, 1, 1.2), 1, mat="flame"); (m.cyl((x-.25, 0, z+.09-.27*(.5-t)*.6), .012, .012, .56, DWOOD, 4, (0, 90-(.5-t)*46, 0)) if i else None)
        [m.cyl((x, 0, 0), .05, .04, 2.75, DWOOD, 6, base=True) for x in (-2.05, 2.05)]
    @add
    def glass_dry_well(m):
        m.lathe([(.66, 0), (.62, .62), (.44, .62), (.44, .1)], [SAND, "#e2cf9c", "#8a744a"], 11); m.cyl((0, 0, .12), .45, .45, .02, "#0c0c10", 11); [m.box((x, 0, 1.1), (.09, .09, 1.3), WOOD) for x in (-.56, .56)]; m.cyl((0, 0, 1.6), .06, .06, 1.15, DWOOD, 7, (0, 90, 0)); m.ring((.05, 0, 1.6), .09, .03, "#c8b484", 8, 4, (0, 90, 0))
        [m.box((x, -.36, .52), (.04, .04, 1.0), "#c8b484") for x in (-.14, .14)]; [m.box((0, -.37, .2+.24*i), (.3, .05, .05), WOOD) for i in rng(4)]
    @add
    def glass_kiln(m):
        m.lathe([(.98, 0), (.98, .55), (.86, 1.0), (.58, 1.4), (.3, 1.6), (.26, 2.25), (.3, 2.3), (.2, 2.3)], ["#a8623a", "#b87048", "#a8623a", "#b87048", "#8a4a2c", "#8a4a2c", "#5a3424"], 12, tex="brick"); m.box((0, -.86, .46), (.8, .4, .74), "#8a4a2c", tex="brick"); m.box((0, -1.05, .44), (.52, .06, .5), "#ff8a2a", mat="flame"); m.box((0, -1.08, .36), (.3, .05, .28), "#ffe07a", mat="flame"); m.box((0, -1.02, .88), (.95, .2, .1), "#6a4030")
        m.box((.82, -.72, .3), (.34, .34, .6), DSTONE); m.cyl((.82, -.72, .62), .12, .15, .1, IRON, 8, base=True); m.cyl((-.8, -.8, .45), .025, .02, 1.1, IRON, 5, (28, -12, 0)); m.ball((-.68, -.56, .98), .13, "#ffb060", (1, 1, 1.2), 1, mat="flame")
    @add
    def glass_goods(m):
        m.box((0, 0, .78), (1.8, .7, .07), WOOD); [m.box((x, y, .38), (.08, .08, .76), DWOOD) for x in (-.8, .8) for y in (-.26, .26)]; m.box((0, 0, .25), (1.6, .6, .05), WOOD)
        for i, (x, y, c) in enumerate(((-.7, .1, GL), (-.42, -.1, "#e8a0a8"), (-.12, .12, "#a8d890"), (.2, -.08, GM), (.5, .1, "#e8c060"), (.76, -.05, "#b8a0e0"))): m.lathe([(.1, .82), (.13, .9), (.12, 1.04+.03*(i % 3)), (.05, 1.1+.03*(i % 3)), (.06, 1.2+.03*(i % 3))], c, 8, pos=(x, y, 0), tex="flat")
        [m.ball((x, 0, .38), .13, GM, tex="flat") for x in (-.5, -.1, .4)]
    @add
    def glass_waterbarrel(m): m.lathe([(.32, 0), (.4, .35), (.34, .78), (.29, .78), (.29, .7)], [WOOD, WOOD, DWOOD, DWOOD], 11); m.cyl((0, 0, .7), .3, .3, .02, "#4f9ac8", 11, tex="flat"); m.ring((0, 0, .2), .375, .02, IRON, 12, 4); m.ring((0, 0, .58), .375, .02, IRON, 12, 4); m.cyl((.3, -.2, .82), .07, .06, .14, "#b0764a", 7)
    @add
    def glass_gate(m):
        [m.box((x, 0, .6), (.12, .12, 1.2), DWOOD) for x in (-1.4, 0, 1.4)]; m.box((0, -.05, 1.0), (3.0, .07, .16), CREAM); m.box((0, -.05, .55), (3.0, .07, .16), CREAM); [m.box((-1.2+i*.6, -.09, 1.0), (.28, .02, .17), "#c8583a", (0, 30, 0)) for i in rng(5)]
        m.box((0, -.12, 1.42), (1.2, .05, .5), WOOD); m.box((0, -.15, 1.42), (1.05, .02, .38), CREAM); [m.ring((x, -.17, 1.43), .12, .025, INK, 10, 4, (90, 0, 0)) for x in (-.2, .2)]; m.box((0, -.17, 1.43), (.18, .02, .03), INK)
    @add
    def glass_telescope(m):
        [m.cyl((0, 0, 1.15), .04, .03, 1.35, DWOOD, 5, (180+r, 0, a), base=True) for r, a in ((24, 0), (24, 120), (24, 240))]; m.cyl((0, -.05, 1.25), .15, .10, 1.3, BRASS, 9, (58, 0, 0)); m.cyl((0, -.62, .9), .18, .18, .1, shade(BRASS, .8), 9, (58, 0, 0)); m.cyl((0, .55, 1.6), .07, .09, .2, INK, 8, (58, 0, 0)); m.ball((0, 0, 1.18), .1, IRON)
    @add
    def glass_door(m):
        m.box((0, 0, .08), (1.5, .6, .16), STONE); [m.box((x, 0, 1.2), (.14, .22, 2.2), GM, tex="flat") for x in (-.56, .56)]; m.box((0, 0, 2.32), (1.3, .24, .16), GM, tex="flat"); m.box((-.24, 0, 1.2), (.03, .05, 2.06), GL, tex="flat"); m.box((.24, 0, 1.2), (.03, .05, 2.06), GL, tex="flat"); m.box((0, 0, .75), (.98, .05, .06), GL, tex="flat"); m.box((0, 0, 1.6), (.98, .05, .06), GL, tex="flat"); m.ball((.36, -.08, 1.12), .06, BRASS)
    # ---- digging
    @add
    def glass_dig(m):
        m.box((0, 0, .02), (1.5, 1.5, .05), "#8a5a38", tex="dirt"); m.box((0, 0, .04), (1.05, 1.05, .04), "#5c3a24", tex="dirt"); [m.cyl((x*.72, y*.72, 0), .03, .02, .42, WOOD, 5, base=True) for x in (-1, 1) for y in (-1, 1)]; [(m.box((0, y*.72, .34), (1.44, .014, .014), "#f0e8d0"), m.box((y*.72, 0, .34), (.014, 1.44, .014), "#f0e8d0")) for y in (-1, 1)]
        m.ball((.2, .1, .06), .12, "#b89060", (1, .7, .5), 1, .1); m.lathe([(.05, 0), (.12, .1), (.07, .2)], "#c8764a", 7, pos=(-.22, -.18, .05), rot=(60, 20, 0)); m.box((-.15, .28, .08), (.3, .05, .03), "#e8dcc0", (0, 0, 30))
    @add
    def glass_dig_done(m): m.box((0, 0, .02), (1.5, 1.5, .05), "#8a5a38", tex="dirt"); m.box((0, 0, .04), (1.05, 1.05, .04), "#4a3020", tex="dirt"); [m.cyl((x*.72, y*.72, 0), .03, .02, .42, WOOD, 5, base=True) for x in (-1, 1) for y in (-1, 1)]; m.ball((.35, .5, .05), .32, "#a87848", (1.3, .8, .5), 1, .12, tex="dirt")
    @add
    def glass_sandpile(m): m.jit = .03; m.ball((0, 0, -.05), .62, SAND, (1.15, 1, .75), 2, .03, tex="sand"); m.ball((.35, .2, -.05), .38, shade(SAND, 1.05), (1.1, 1, .7), 2, .03, tex="sand"); m.box((-.3, -.3, .42), (.05, .05, .7), WOOD, (-18, 14, 0)); m.box((-.2, -.2, .16), (.2, .04, .26), IRON, (-18, 14, 0))
    @add
    def glass_museum(m):
        m.box((0, 0, .4), (2.6, .8, .8), WOOD); m.box((0, 0, .83), (2.7, .9, .07), DWOOD); m.box((0, 0, .88), (2.5, .74, .03), "#3a4a6a", tex="cloth")
        m.lathe([(.05, 0), (.14, .12), (.08, .26), (.1, .3)], "#c8764a", 8, pos=(-1.0, .05, .9)); m.ball((-.55, 0, 1.0), .13, "#e8dcc0", (1, 1.1, 1), 1); m.ring((-.1, 0, 1.0), .13, .03, BRASS, 10, 5, (70, 0, 0)); m.box((.35, 0, .95), (.26, .34, .06), "#b0a890", (0, 0, 14)); m.cyl((.8, 0, .9), .05, .03, .4, GM, 6, base=True, tex="flat"); m.ball((1.1, .05, .98), .09, "#8ab070")
    import nature; P["rock_starstone"] = lambda m: nature.orerock(m, "#565a76", "#9fb0ff")
    @add
    def glass_meteor(m):
        m.jit = .06; m.ball((0, 0, .9), 1.7, "#3a3c50", (1.15, 1, .95), 2, .10, tex="rock"); m.ball((1.4, .6, .2), .7, "#4a4c62", (1, 1, .8), 1, .12, tex="rock"); m.ball((-1.5, -.4, .1), .6, "#4a4c62", (1, 1, .8), 1, .12, tex="rock")
        for i in rng(12): a = i*2.4; e = .15+.09*(i % 7); m.ball((math.cos(a)*math.cos(e)*1.72*1.1, math.sin(a)*math.cos(e)*1.66, .9+math.sin(e)*1.55), .2-.01*(i % 5), "#a8b4ff", (1, 1, 1), 1, .2, mat="flame")
    @add
    def glass_ruin_a(m):
        m.jit = .05; C = "#c8a878"
        for i, h in enumerate((1.9, 2.2, 1.5, .8)): m.box((-1.5+i, 0, h/2), (1.02, .34, h), shade(C, .94+.04*(i % 3)), top=.97, tex="plaster")
        m.box((-.5, 0, 1.35), (.5, .38, .6), "#2a2420"); m.box((-.5, -.02, 1.72), (.7, .4, .1), DWOOD); [m.box((x, -.3-.1*k, .1), (.3, .24, .2), shade(C, .9), (0, 5, 30*k)) for k, x in enumerate((.6, 1.4, 1.9))]
    @add
    def glass_ruin_b(m):
        m.jit = .05; C = "#c8a878"
        for i, h in enumerate((2.3, 1.6, .7)): m.box((i-.0, 1.0, h/2), (1.02, .34, h), shade(C, .94+.04*(i % 3)), top=.97, tex="plaster"); m.box((-.35, .7-i, h/2), (.34, 1.02, h), shade(C, .92+.04*(i % 2)), top=.97, tex="plaster")
        m.box((1.0, .1, .12), (.5, .3, .24), shade(C, .9), (0, 8, 20)); m.box((-.35, .7, 2.36), (.5, .5, .1), DWOOD, (0, 6, 0)); m.lathe([(.12, 0), (.2, .16), (.12, .36)], "#a86a48", 8, pos=(.9, .6, 0), rot=(0, 70, 0))
    @add
    def glass_loot(m): m.box((0, 0, .3), (.95, .6, .55), IRON); m.cyl((0, 0, .57), .31, .31, .95, shade(IRON, .8), 9, (0, 90, 0)); [m.box((x, 0, .45), (.08, .66, .86), "#8a2a2a") for x in (-.32, .32)]; m.box((0, -.33, .52), (.2, .08, .22), BRASS); m.ring((0, -.38, .5), .05, .015, INK, 8, 4, (90, 0, 0))
    # ---- the tower that goes down
    @add
    def glass_pit(m):
        m.jit = .05; R = 6.7; n = 30
        for k in rng(8):
            for i in rng(n):
                a = 2*math.pi*(i+(.5 if k % 2 else 0))/n; z = -.3-k*.62; r = R+.1*k*0
                win = k in (2, 5) and i % 5 == 2; m.box((math.cos(a)*r, math.sin(a)*r, z), (.62, 2*math.pi*r/n+.05, .63), GX if k == 7 else (MAS if (i*3+k) % 4 else shade(MAS, .86)), (0, 0, math.degrees(a)), tex="ashlar")
                if win: m.box((math.cos(a)*(r-.33), math.sin(a)*(r-.33), z), (.06, .5, .56), LIT if i in (7, 17, 22) else GD, (0, 0, math.degrees(a)), mat="flame"); m.box((math.cos(a)*(r-.35), math.sin(a)*(r-.35), z-.36), (.1, .8, .12), CREAM, (0, 0, math.degrees(a)))
        for i in rng(n):
            a = 2*math.pi*i/n
            if 20 <= i <= 24: continue
            m.box((math.cos(a)*(R+.1), math.sin(a)*(R+.1), .28), (.7, 2*math.pi*R/n+.08, .6), shade(MAS, 1.08 if i % 2 else 1.0), (0, 0, math.degrees(a)), tex="ashlar"); m.box((math.cos(a)*(R+.1), math.sin(a)*(R+.1), .62), (.85, 2*math.pi*R/n+.1, .1), "#a9b1bf", (0, 0, math.degrees(a)))
        for i in rng(26):
            a = math.radians(-92+i*11.5); r = R-.85; m.box((math.cos(a)*r, math.sin(a)*r, -.12-i*.17), (1.15, 1.15, .18), shade("#a9b1bf", 1-.012*i), (0, 0, math.degrees(a)))
        m.cyl((0, 0, -5.0), R, R, .1, INK, 26, base=True, tex="flat"); m.cyl((-.6, 3.1, -4.84), 1.9, 1.9, .05, "#ffb648", 14, base=True, mat="flame"); m.cyl((-.6, 3.1, -4.8), 1.45, 1.45, .05, "#ffe9a8", 14, base=True, mat="flame"); [m.box((-.6, 3.1, -4.72), (3.9, .13, .06), INK, (0, 0, r)) for r in (0, 90)]; m.ring((-.6, 3.1, -4.75), 1.95, .14, CREAM, 18, 4)
        m.cyl((3.4, 1.4, -4.95), .05, .04, 2.0, IRON, 5, base=True); m.box((3.4, 1.4, -3.4), (1.5, .04, .05), BRASS, (0, 0, 25)); m.box((3.4, 1.4, -3.15), (.05, .04, .5), BRASS); m.poly([(0, -.16), (.36, 0), (0, .16)], .04, BRASS, pos=(3.95, 1.65, -3.4), rot=(0, 0, 25))
    @add
    def glass_crown(m):
        """The foundations, which stick up. They stand round the north side of the pit, with the front step at the very top."""
        m.jit = .06; R = 8.0
        tops = [2.2, 3.6, 5.2, 7.4, 8.6, 9.4, 9.0, 8.2, 6.2, 4.4, 2.8]
        for i, h in enumerate(tops):
            a = math.radians(18+i*14.4); x, y = math.cos(a)*R, math.sin(a)*R
            for k in rng(int(h/.8)):
                w = 1.35+.10*k*.4; m.box((x, y, .4+k*.8), (1.0+.07*k, 2.1+.02*k, .82), shade(MAS if (i+k) % 3 else MASD, 1.0-.02*k), (0, 0, math.degrees(a)+(3 if (i+k) % 2 else -2)), tex="ashlar")
            top = int(h/.8)*.8; m.ball((x, y, top+.15), .95, "#6a5038", (1.1, 1.2, .55), 1, .2, tex="dirt"); [m.cyl((x+.4*math.cos(q), y+.4*math.sin(q), top+.3), .07, .015, .9+.2*(q % 2), "#4a3626", 5, (14*math.cos(q), 14*math.sin(q), 0), base=True) for q in (1, 3, 5)]
        m.box((0, R-.7, 5.6), (1.7, .5, 2.6), DWOOD); m.box((0, R-.98, 5.6), (1.3, .1, 2.2), "#a8483a", tex="planks"); m.ball((.45, R-1.08, 5.5), .09, BRASS); m.box((0, R-1.1, 7.05), (2.2, .9, .22), "#a9b1bf"); m.box((0, R-1.0, 6.88), (1.4, .7, .1), "#8a7a4a", tex="straw"); m.box((0, R-1.05, 4.05), (1.3, .08, .34), LIT, mat="flame")
        for sx in (-1, 1): m.box((sx*2.6, R-1.0, 4.3), (.9, .3, 1.2), GD, (0, 0, -sx*18), mat="flame"); m.box((sx*2.6, R-1.05, 5.0), (1.2, .35, .16), CREAM, (0, 0, -sx*18))
    @add
    def glass_stairs(m):
        m.box((0, .1, .02), (1.0, 1.0, .06), INK, tex="flat"); [m.box((0, -.38+i*.2, .16-i*.05), (.94, .22, .1), shade("#a9b1bf", 1-.13*i)) for i in rng(4)]; [m.box((x, .05, .34), (.1, 1.1, .5), MAS, tex="ashlar") for x in (-.5, .5)]; m.box((0, .56, .34), (1.1, .1, .5), MAS, tex="ashlar"); [m.ball((x, -.5, .68), .1, GL, tex="flat") for x in (-.5, .5)]
    @add
    def glass_stairs_up(m): [m.box((0, .38-i*.2+.0, .12+(3-i)*.22), (.95, .24, .24+(3-i)*.44), shade("#a9b1bf", .82+.05*i)) for i in rng(4)][::1]; [m.cyl((x, -.3, 0), .05, .05, 1.0, BRASS, 6, base=True) for x in (-.5, .5)]; [m.ball((x, -.3, 1.05), .09, GL, tex="flat") for x in (-.5, .5)]
    def wall(m, h, win):
        m.jit = .05
        if h < 1: m.box((0, .12, h/2), (2.0, .5, h-.02), MASD, tex="ashlar"); m.box((0, .12, h+.01), (2.05, .56, .1), "#949cab")
        for k in rng(int(h/.4)):
            for s in (-1, 1): m.box((s*.36+(.09 if k % 2 else -.09), 0, .2+k*.4), (.74, .62, .41), MAS if (k+s) % 3 else MASD, tex="ashlar")
        m.box((0, 0, h+.05), (1.55, .74, .12), "#949cab")
        if win: m.box((0, -.33, 1.35), (.62, .06, .95), GD, mat="flame"); m.box((0, -.36, 1.35), (.05, .05, .95), INK); m.box((0, -.36, 1.35), (.62, .05, .05), INK); m.box((0, -.38, .82), (.85, .14, .12), CREAM)
    @add
    def glass_wall(m): wall(m, 2.4, False)
    @add
    def glass_wall_window(m): wall(m, 2.4, True)
    @add
    def glass_wall_low(m): wall(m, .8, False)
    @add
    def glass_chandelier(m):
        """A chandelier, the way up that a chandelier is in a tower that is upside down."""
        m.cyl((0, 0, 0), .3, .12, .1, BRASS, 9, base=True); m.cyl((0, 0, 0), .035, .035, 1.0, BRASS, 6, base=True); m.ball((0, 0, 1.0), .15, BRASS)
        for i in rng(6): a = i*math.pi/3; x, y = math.cos(a)*.62, math.sin(a)*.62; m.cyl((x/2, y/2, 1.05), .025, .025, .66, BRASS, 5, (0, 80, math.degrees(a))); m.cyl((x, y, .92), .05, .05, .2, CREAM, 6); m.ball((x, y, .74), .06, LIT, (1, 1, 1.6), 1, mat="flame"); m.ball((x*.8, y*.8, 1.3), .06, GL, (1, 1, 1.8), 1, tex="flat")
        m.ring((0, 0, 1.12), .62, .025, BRASS, 14, 4)
    @add
    def glass_mirror(m):
        m.cyl((0, 0, 0), .34, .28, .1, BRASS, 9, base=True); m.cyl((0, 0, .1), .05, .05, .5, BRASS, 6, base=True); m.box((0, 0, 1.2), (.92, .1, 1.3), DWOOD); m.box((0, -.06, 1.2), (.78, .02, 1.14), GL, mat="flame"); m.box((.12, -.075, 1.3), (.1, .01, .8), "#ffffff", (0, 25, 0), mat="flame"); m.ball((0, 0, 1.92), .1, BRASS)
    @add
    def glass_light_table(m):
        m.box((0, 0, .4), (1.7, .8, .8), DWOOD); m.box((0, 0, .84), (1.85, .95, .09), WOOD); m.box((0, 0, .9), (1.4, .7, .03), INK); [m.box((-.55+.275*i, -.2+.2*j, .93), (.18, .03, .1), GL, (0, 0, 45 if (i+j) % 2 else -45), mat="flame") for i in rng(5) for j in rng(3) if (i*j+i) % 3 != 1]; m.box((0, .2, .925), (1.3, .03, .015), "#fff0a0", mat="flame"); m.cyl((.75, -.3, .9), .07, .05, .12, BRASS, 7, base=True)
    @add
    def glass_star_on(m): m.cyl((0, 0, 0), .42, .38, .14, MAS, 10, base=True); m.cyl((0, 0, .14), .32, .3, .05, BRASS, 10, base=True); m.poly([(math.cos(math.radians(90+36*i))*(.3 if i % 2 == 0 else .13), math.sin(math.radians(90+36*i))*(.3 if i % 2 == 0 else .13)) for i in rng(10)], .08, "#fff0a0", pos=(0, 0, .55), mat="flame"); m.cyl((0, 0, .18), .03, .03, .16, BRASS, 5, base=True)
    @add
    def glass_star_off(m): m.cyl((0, 0, 0), .42, .38, .14, MASD, 10, base=True); m.cyl((0, 0, .14), .32, .3, .05, BRASS, 10, base=True); m.poly([(math.cos(math.radians(90+36*i))*(.3 if i % 2 == 0 else .13), math.sin(math.radians(90+36*i))*(.3 if i % 2 == 0 else .13)) for i in rng(10)], .08, "#3a4460", pos=(0, 0, .55)); m.cyl((0, 0, .18), .03, .03, .16, BRASS, 5, base=True)
    @add
    def glass_clock(m):
        m.box((0, 0, .2), (.75, .5, .4), DWOOD); m.box((0, 0, 1.0), (.55, .38, 1.3), WOOD); m.box((0, -.2, .95), (.34, .02, .9), INK); m.cyl((0, -.22, .75), .09, .09, .03, BRASS, 9, (90, 0, 0)); m.box((0, -.215, 1.05), (.02, .02, .6), BRASS); m.box((0, 0, 1.95), (.72, .46, .7), DWOOD); m.cyl((0, -.24, 1.95), .27, .27, .03, CREAM, 14, (90, 0, 0)); m.box((0, -.27, 2.03), (.03, .02, .2), INK); m.box((.07, -.27, 1.93), (.16, .02, .03), INK, (0, 20, 0)); m.poly([(-.42, 2.28), (.42, 2.28), (0, 2.62)], .46, WOOD)
    @add
    def glass_chain(m): m.box((0, .1, 2.2), (.4, .2, .16), MAS); [m.ring((0, 0, 2.05-i*.13), .06, .018, BRASS, 7, 4, (90, 0, 90*(i % 2))) for i in rng(8)]; m.cyl((0, 0, .98), .11, .05, .14, "#a8483a", 7); m.cyl((0, 0, .84), .13, .02, .16, "#a8483a", 7, (180, 0, 0), base=True)
    @add
    def glass_tins(m):
        m.box((0, .1, .5), (2.1, .5, 1.0), WOOD); m.box((0, .1, 1.03), (2.2, .6, .07), DWOOD)
        for x, c in ((-.65, "#b8402f"), (0, "#3f6ab8"), (.65, "#4a9a4a")): m.cyl((x, .08, 1.06), .2, .2, .42, c, 10, base=True); m.cyl((x, .08, 1.48), .21, .19, .07, BRASS, 10, base=True); m.box((x, -.13, 1.26), (.2, .02, .16), CREAM)
        m.cyl((-.95, -.1, .7), .015, .015, .3, BRASS, 4)
    @add
    def glass_tea(m):
        m.cyl((0, 0, 0), .4, .3, .08, DWOOD, 10, base=True); m.cyl((0, 0, 0), .06, .06, .66, DWOOD, 6, base=True); m.cyl((0, 0, .66), .75, .75, .06, WOOD, 14, base=True); m.cyl((0, 0, .72), .6, .6, .015, CREAM, 14, base=True, tex="cloth")
        m.ball((0, .1, .88), .17, "#3f6ab8", (1, 1, .85), 2); m.cyl((.2, .1, .88), .04, .025, .2, "#3f6ab8", 6, (0, 55, 0)); m.ring((-.19, .1, .9), .08, .02, "#3f6ab8", 8, 4, (90, 0, 0)); m.ball((0, .1, 1.05), .04, BRASS); [(m.cyl((x, -.25, .74), .12, .13, .02, CREAM, 9, base=True), m.cyl((x, -.25, .76), .05, .09, .1, CREAM, 9, base=True)) for x in (-.3, .3)]
    @add
    def glass_screen(m):
        for i, (x, a) in enumerate(((-.9, 18), (0, -18), (.9, 18))): m.box((x, 0, 1.05), (.96, .08, 2.0), DWOOD, (0, 0, a)); m.box((x, -.03, 1.1), (.8, .07, 1.7), ("#26305a", "#2f3c70", "#26305a")[i], (0, 0, a), tex="cloth"); m.ball((x+.1, -.12+(.0), 1.5), .06, "#fff0a0", mat="flame"); m.ball((x-.2, -.1, 1.15), .045, "#fff0a0", mat="flame"); m.ball((x+.15, -.12, .8), .035, "#fff0a0", mat="flame")
    @add
    def glass_lens(m):
        """The great lens: as wide as a barn door, held in a brass eye."""
        m.box((0, .2, .25), (3.4, 1.3, .5), MAS, tex="ashlar"); m.box((0, .2, .6), (2.6, 1.0, .3), MASD, tex="ashlar"); [m.cyl((x*1.75, .2, .5), .16, .12, 2.6, BRASS, 8, base=True) for x in (-1, 1)]; [m.ball((x*1.75, .2, 3.1), .26, BRASS, sub=2) for x in (-1, 1)]
        m.ring((0, .1, 2.6), 1.6, .17, BRASS, 26, 6, (90, 0, 0)); m.ball((0, .1, 2.6), 1.5, "#a8dce8", (1, .16, 1), 3, mat="flame"); m.ball((0, -.08, 2.6), .72, "#4a8ad0", (1, .16, 1), 2, mat="flame"); m.ball((0, -.17, 2.6), .36, "#0c1020", (1, .14, 1), 2, mat="flame"); m.ball((.34, -.24, 2.92), .14, "#ffffff", (1, .3, 1), 1, mat="flame")
        for i in rng(9): a = math.radians(25+i*16.5); m.cyl((math.cos(a)*1.7, .1, 2.6+math.sin(a)*1.7), .06, .015, .55, shade(BRASS, .8), 5, (0, 90-math.degrees(a), 0), base=True)
    @add
    def glass_nest(m):
        m.jit = .08; m.ball((0, 0, .45), .95, "#6a9a90", (1.1, 1, .75), 2, .12, tex="flat"); [m.ball((math.cos(i*2.4)*.75, math.sin(i*2.4)*.7, .35+.12*(i % 5)), .2, (GL, "#a8e0b0", GM)[i % 3], (1, 1, 1.2), 1, .05, tex="flat") for i in rng(12)]; [m.cyl((math.cos(i*1.9)*.8, math.sin(i*1.9)*.8, .1), .05, .01, .8, "#3a4a3a", 4, (0, 35, math.degrees(i*1.9)), base=True) for i in rng(7)]
    @add
    def glass_spring(m): m.lathe([(1.0, 0), (.95, .25), (.75, .28), (.7, .12)], ["#8a8478", "#a09a8c", "#6a665c"], 12, tex="rock"); m.cyl((0, 0, .15), .74, .74, .02, "#4f9ac8", 12, tex="flat"); m.cyl((0, 0, .15), .16, .05, .4, "#bfe8f4", 7, base=True, tex="flat"); m.ball((0, 0, .55), .14, "#e8f8fc", (1, 1, .6), 1, .1, tex="flat"); [m.ball((math.cos(a)*.35, math.sin(a)*.35, .2), .06, "#e8f8fc", tex="flat") for a in (1, 3, 5)]
    @add
    def glass_vane(m): m.cyl((0, 0, 0), .4, .32, .12, MAS, 9, base=True); m.cyl((0, 0, 0), .05, .04, 2.2, IRON, 6, base=True); [m.box((0, 0, 1.7), (1.1, .04, .05), BRASS, (0, 0, r)) for r in (0, 90)]; m.box((.1, 0, 2.15), (1.3, .05, .07), BRASS); m.poly([(0, -.2), (.4, 0), (0, .2)], .05, BRASS, pos=(.7, 0, 2.15)); m.poly([(-.3, -.1), (.0, -.02), (.0, .3), (-.3, .34), (-.45, .1)], .05, "#a8483a", pos=(-.25, 0, 2.2))
    @add
    def glass_musicbox(m): m.box((0, 0, .35), (.8, .6, .7), DWOOD); m.box((0, 0, .76), (.7, .5, .12), "#7a2a3a"); m.box((0, .28, 1.0), (.72, .05, .5), "#7a2a3a", (-14, 0, 0)); m.cyl((0, 0, .84), .16, .16, .04, BRASS, 10); m.cyl((0, 0, .86), .06, .02, .26, "#e8a0a8", 6, base=True); m.ball((0, 0, 1.16), .05, CREAM); m.ring((.46, 0, .5), .1, .02, BRASS, 8, 4, (0, 90, 0))
    @add
    def glass_hatch(m): m.box((0, 0, .05), (1.2, 1.2, .1), DWOOD); m.box((0, 0, .11), (1.0, 1.0, .06), "#6a4a34", tex="planks"); [m.box((0, y, .16), (1.04, .1, .03), IRON) for y in (-.3, .3)]; m.ring((.2, 0, .19), .1, .02, IRON, 8, 4)
    @add
    def glass_podium(m): m.cyl((0, 0, 0), .5, .42, .16, MAS, 10, base=True); m.cyl((0, 0, .16), .18, .16, .7, MASD, 8, base=True); m.box((0, -.05, .95), (.75, .55, .07), WOOD, (22, 0, 0)); m.box((0, -.07, 1.0), (.6, .42, .05), CREAM, (22, 0, 0)); m.box((0, -.07, 1.02), (.02, .42, .05), "#a89a78", (22, 0, 0))

def items(F, g):
    LONG = g["LONG"]; WD = g["WD"]; shade = g["shade"]; math_ = math
    def sabre(m, c, d):
        m.cyl((0, 0, 0), .03, .03, .2, WD, 5); m.box((0, 0, .1), (.24, .06, .04), "#c9a23a"); m.ring((.05, 0, 0), .1, .014, "#c9a23a", 8, 4, (90, 0, 0), .5)
        for i in range(6): t = i/5; m.box((.13*t*t*1.2, 0, .18+i*.125), (.1-.006*i, .035, .145), shade(c, 1.05-.05*(i % 2)), (0, 14*t, 0), top=.92 if i < 5 else .15)
    F["glass_sabre"] = (sabre, LONG)
    def pipe(m, c, d): m.cyl((0, 0, -.55), .025, .03, 1.2, c, 6, base=True); m.cyl((0, 0, -.6), .045, .03, .12, WD, 6, base=True); m.ball((0, 0, .76), .13, "#ffb060", (1, 1, 1.2), 2)
    F["glass_pipe"] = (pipe, LONG)
    def flask(m, c, d): m.lathe([(.12, -.3), (.24, -.2), (.25, .02), (.12, .18), (.07, .22), (.09, .32)], [c, c, shade(c, 1.2), c, "#e8dcc0"], 10); m.cyl((0, 0, .36), .07, .06, .1, "#8a5f35", 7); m.ring((0, 0, -.02), .27, .025, "#7a5632", 12, 4, (0, 90, 0), scale=(1, 1, 1)); m.cyl((0, 0, -.12), .215, .245, .12, d, 10)
    F["glass_flask"] = (flask, (74, 0, 20))
    def orb(m, c, d): m.ball((0, 0, .04), .26, c, sub=2); m.ball((-.08, -.18, .14), .06, "#ffffff", (1, .5, 1.2)); m.cyl((0, 0, -.26), .17, .13, .08, d, 10)
    F["glass_orb"] = (orb, (74, 0, 20))
    def lens(m, c, d): m.ball((0, 0, 0), .26, c, (1, .25, 1), 2); m.ring((0, 0, 0), .27, .035, d, 16, 5, (90, 0, 0)); m.ball((-.09, -.06, .1), .05, "#ffffff", (1, .3, 1.4))
    F["glass_lens_item"] = (lens, (70, 0, 24))
    def comb(m, c, d): m.box((0, 0, .1), (.5, .05, .14), c); [m.box((-.21+i*.07, 0, -.08), (.035, .04, .26), shade(c, .93)) for i in range(7)]
    F["relic_comb"] = (comb, (80, 0, 15))
    def pot(m, c, d): m.lathe([(.1, -.26), (.22, -.08), (.2, .08), (.1, .16), (.14, .24)], [c, d, c, c], 10); m.ring((.2, 0, .06), .09, .025, c, 8, 4, (90, 0, 0))
    F["relic_pot"] = (pot, (70, 0, 20))
    def mask(m, c, d): m.ball((0, 0, 0), .28, c, (.85, .4, 1.1), 2); [m.ball((s*.1, -.1, .06), .055, d, (1, .5, .6)) for s in (-1, 1)]; m.box((0, -.12, -.13), (.18, .04, .03), d); m.box((0, -.13, -.02), (.05, .06, .14), shade(c, .85))
    F["relic_mask"] = (mask, (82, 0, 12))
    def tablet(m, c, d): m.box((0, 0, 0), (.46, .09, .58), c, top=.92); [m.box((-.02+.02*(i % 2), -.05, .18-i*.1), (.34-.05*(i % 3), .02, .035), d) for i in range(5)]
    F["relic_tablet"] = (tablet, (80, 0, 16))
    def coin(m, c, d): m.cyl((0, 0, 0), .26, .26, .06, c, 14, (90, 0, 0)); m.ring((0, -.035, 0), .2, .015, d, 14, 4, (90, 0, 0)); m.ball((0, -.03, 0), .09, d, (1, .3, 1))
    F["relic_coin"] = (coin, (78, 0, 22))
    def idol(m, c, d): m.cyl((0, 0, -.3), .18, .14, .1, c, 8, base=True); m.cyl((0, 0, -.2), .13, .16, .26, c, 8, base=True); m.ball((0, 0, .17), .15, c, (1, .9, 1.1), 1); [m.box((s*.055, -.13, .19), (.04, .03, .04), d) for s in (-1, 1)]; [m.cyl((s*.16, -.05, .02), .04, .03, .22, c, 5, (30, 0, s*8)) for s in (-1, 1)]
    F["relic_idol"] = (idol, (80, 0, 18))
    def cog(m, c, d): m.cyl((0, 0, 0), .2, .2, .08, c, 12, (90, 0, 0)); [m.box((math.cos(a)*.22, 0, math.sin(a)*.22), (.09, .08, .09), c, (0, -math.degrees(a), 0)) for a in [i*math.pi/4 for i in range(8)]]; m.cyl((0, -.01, 0), .07, .07, .1, d, 8, (90, 0, 0))
    F["relic_cog"] = (cog, (78, 0, 22))
    def shoe(m, c, d): m.ball((0, .04, -.05), .16, c, (.8, 1.7, .6)); m.cyl((0, .16, 0), .1, .12, .14, c, 8, base=True); m.cyl((0, -.26, .03), .06, .02, .16, d, 6, (50, 0, 0))
    F["relic_shoe"] = (shoe, (50, 0, 50))
    def melon(m, c, d): m.ball((0, 0, 0), .27, c, (1, 1, .92), 2); [m.ring((0, 0, 0), .272, .012, d, 16, 4, (90, 0, a), scale=(1, 1, .92)) for a in (0, 45, 90, 135)]; m.cyl((0, 0, .24), .025, .02, .12, "#5a7a3a", 5, base=True)
    F["glass_melon"] = (melon, (60, 0, 20))
    def staff(m, c, d): m.cyl((0, 0, -.6), .03, .035, 1.3, c, 6, base=True); m.ring((0, 0, .88), .17, .03, "#c9a23a", 14, 5, (90, 0, 0)); m.ball((0, 0, .88), .15, d, (1, .3, 1), 2); m.ball((0, -.04, .88), .06, "#1c2030", (1, .4, 1))
    F["glass_staff"] = (staff, LONG)
    def mul(m, c, d): m.cyl((0, 0, -.3), .035, .035, 1.05, d, 6, base=True); m.box((0, 0, .72), (.62, .26, .28), c, top=.94); [m.box((s*.33, 0, .72), (.06, .3, .32), shade(c, 1.15)) for s in (-1, 1)]; m.box((.05, -.14, .76), (.3, .01, .05), "#ffffff", (0, 20, 0))
    def splinter(m, c, d): m.poly([(-.05, -.34), (.12, -.2), (.2, .06), (.04, .36), (-.12, .14), (-.16, -.12)], .05, c, tex="flat"); m.poly([(-.02, -.2), (.06, -.12), (.02, .2), (-.05, .1)], .06, "#ffffff", tex="flat"); m.poly([(.16, -.3), (.26, -.24), (.24, -.08)], .04, shade(c, .85), tex="flat")
    F["glass_splinter"] = (splinter, (84, 0, 14))
    F["glass_maul"] = (mul, LONG)

def chars(C, g):
    empty, M, shade, export = g["empty"], g["M"], g["shade"], g.get("export")
    W, G = g.get("W"), g.get("G"); W = "#ffffff" if W is None else W; G = "#ffffff" if G is None else G
    def beetle():
        """A scarab the size of a cart, with a shell you can see your face in."""
        root = empty("root"); m = M(); m.ball((0, .14, .06), .44, "#7ac8c0", (1.05, 1.2, .72), 2, .015, tex="flat"); m.box((0, .16, .37), (.025, .86, .04), "#2a4a48"); m.ball((0, -.32, .02), .3, "#a8e8dc", (1.1, .7, .75), 2, .01, tex="flat"); m.ball((0, .1, -.12), .38, "#24302e", (1, 1.25, .5), 1)
        [m.ball((x*.2, .02+.24*k, .32-.05*k), .06, "#e8fffa", (1, 1.6, .4), 1, mat="flame") for x in (-1, 1) for k in (0, 1)]; bo = m.obj("body", root, (0, 0, .4))
        h = M(); h.ball((0, -.08, 0), .19, "#3a5a56", (1.1, 1, .8), 2, tex="flat"); [h.cyl((x*.09, -.2, -.02), .045, .0, .36, "#24302e", 5, (100, 0, x*24), base=True) for x in (-1, 1)]; h.cyl((0, -.18, .1), .05, .0, .34, "#a8e8dc", 5, (55, 0, 0), base=True, tex="flat"); [h.ball((x*.13, -.15, .08), .04, "#ffcf4a", mat="flame") for x in (-1, 1)]; h.obj("head", bo, (0, -.5, .0))
        for i in range(6):
            s = -1 if i < 3 else 1; k = i % 3; l = M(); l.cyl((s*.16, 0, .06), .045, .035, .36, "#24302e", 5, (0, s*64, 0)); l.cyl((s*.36, 0, -.1), .035, .01, .42, "#3a5a56", 5, (0, s*160, 0)); o = l.obj(f"leg{i}", root, (s*.3, -.26+k*.28, .32)); o.rotation_euler = (0, 0, s*math.radians(-26+k*26))
        return root
    C["glass_beetle"] = beetle
    def viper():
        """A snake made of clear glass. It moves in one long curve, so its body is a row of beads."""
        root = empty("root"); m = M(); m.jit = .05
        pts = [(.0, -.30, .10), (.10, -.16, .09), (.13, .0, .08), (.05, .14, .08), (-.09, .24, .08), (-.16, .38, .08), (-.08, .52, .08)]
        for i, (x, y, z) in enumerate(pts): m.ball((x, y, z), .115-.004*i, ("#c8f4ec", "#8ad8cc")[i % 2], (1, 1.25, .85), 1, .02, tex="flat"); m.ball((x, y, z+.075), .045, "#ffffff", (1, 1.4, .4), 1, mat="flame")
        m.cyl((0, -.3, .1), .1, .085, .42, "#a8e8dc", 7, (28, 0, 0), base=True, tex="flat"); m.poly([(-.05, -.02), (.05, -.02), (.2, .16), (.12, .34), (-.12, .34), (-.2, .16)], .05, "#8ad8cc", pos=(0, -.42, .26), rot=(24, 0, 0), tex="flat"); bo = m.obj("body", root, (0, 0, .02))
        h = M(); h.ball((0, -.08, .02), .12, "#c8f4ec", (1, 1.35, .7), 2, tex="flat"); h.box((0, -.16, -.05), (.13, .2, .03), "#6ab8b0", tex="flat"); [h.ball((x*.075, -.13, .075), .03, "#ff7a3a", mat="flame") for x in (-1, 1)]; [h.cyl((x*.035, -.21, -.02), .014, 0, .1, "#ffffff", 4, (180, 0, 0), base=True) for x in (-1, 1)]; h.box((0, -.3, -.02), (.02, .16, .008), "#d8405a"); h.obj("head", bo, (0, -.52, .50))
        t = M(); [t.ball((math.sin(i*1.1)*.09, .08+i*.12, 0), .09-.014*i, ("#c8f4ec", "#8ad8cc")[i % 2], (1, 1.3, .85), 1, tex="flat") for i in range(6)]; t.cyl((.0, .78, .02), .03, .0, .2, "#ffcf6a", 5, (-70, 0, 0), base=True); t.obj("tail", bo, (-.05, .58, .08))
        return root
    C["glass_viper"] = viper
    def sentinel():
        """A lens on three brass legs. It was told to look out."""
        root = empty("root"); m = M(); m.lathe([(.2, -.22), (.34, -.1), (.34, .1), (.2, .24), (.12, .3)], ["#8a6a2a", "#c9a23a", "#8a6a2a", "#c9a23a"], 10); m.cyl((0, .0, .3), .07, .07, .3, "#5a5c60", 7, base=True); m.box((0, .34, .02), (.36, .24, .34), "#5a5c60"); [m.cyl((x*.12, .46, .22), .035, .03, .3, "#8a6a2a", 6, base=True) for x in (-1, 1)]; bo = m.obj("body", root, (0, 0, 1.15))
        h = M(); h.cyl((0, .02, .12), .36, .33, .34, "#c9a23a", 14, (90, 0, 0)); h.ring((0, -.18, .12), .36, .05, "#8a6a2a", 16, 5, (90, 0, 0)); h.ball((0, -.17, .12), .32, "#a8dce8", (1, .3, 1), 2, mat="flame"); h.ball((0, -.25, .12), .14, "#0c1020", (1, .3, 1), 2, mat="flame"); h.ball((.1, -.28, .22), .045, "#ffffff", (1, .5, 1), 1, mat="flame"); h.box((0, -.2, .5), (.76, .26, .06), "#8a6a2a", (-16, 0, 0)); h.cyl((0, .22, .12), .2, .12, .16, "#5a5c60", 10, (90, 0, 0)); h.obj("head", bo, (0, -.02, .56))
        for i, a in enumerate((210, 330, 90)):
            b = math.radians(a); l = M(); l.cyl((math.cos(b)*.22, math.sin(b)*.22, -.16), .06, .05, .56, "#c9a23a", 6, (0, 128, a)); l.ball((math.cos(b)*.42, math.sin(b)*.42, -.34), .085, "#5a5c60"); l.cyl((math.cos(b)*.52, math.sin(b)*.52, -.7), .05, .025, .78, "#8a6a2a", 6, (0, 164, a)); l.ball((math.cos(b)*.62, math.sin(b)*.62, -1.05), .07, "#5a5c60", (1, 1, .6)); l.obj(f"leg{i}", root, (0, 0, 1.1))
        return root
    C["glass_sentinel"] = sentinel
    def wraith():
        """A column of dust that remembers having shoulders."""
        root = empty("root"); D = "#c8aa78"; E = "#a08658"; F_ = "#7a6440"; m = M(); m.jit = .07
        m.lathe([(.03, -1.0), (.10, -.80), (.13, -.62), (.21, -.44), (.20, -.30), (.30, -.10), (.28, .04), (.40, .26), (.44, .44), (.36, .62), (.16, .74)], [F_, E, D, F_, E, D, F_, E, D, E], 11, tex="flat")
        for k, (z, r) in enumerate(((-.62, .26), (-.2, .40), (.2, .52))): m.ring((0, 0, z), r, .035, D, 14, 3, (10-8*k, 7*k-6, k*70), .72, tex="flat")
        for i in range(12): a = i*2.4; m.ball((math.cos(a)*(.34+.025*i), math.sin(a)*(.32+.025*i), -.8+i*.13), .035, "#e0c890", (1, 1, 1), 1, .2, tex="flat")
        bo = m.obj("body", root, (0, 0, 1.15))
        h = M(); h.jit = .06; h.lathe([(.12, -.12), (.24, .02), (.25, .18), (.16, .34), (.03, .52)], [E, D, E, D], 9, rot=(12, 0, 0), tex="flat"); h.ball((0, -.13, .10), .15, "#1c1610", (1, .55, 1.15), 2); [h.ball((x*.065, -.215, .12), .032, "#ffe08a", mat="flame") for x in (-1, 1)]; h.obj("head", bo, (0, -.05, .78))
        for s, x in (("R", -1), ("L", 1)): w = M(); w.jit = .06; w.cyl((x*.10, -.04, -.06), .15, .10, .34, D, 7, (30, x*70, 0), tex="flat"); w.cyl((x*.30, -.24, -.14), .15, .05, .44, E, 7, (78, 0, x*38), tex="flat"); [w.cyl((x*.42, -.42, -.18), .022, 0, .26, "#e0c890", 4, (100, 0, x*(18+(k-1)*24)), base=True, tex="flat") for k in range(3)]; w.obj("wing"+s, bo, (x*.34, -.02, .50))
        return root
    C["glass_wraith"] = wraith
