"""Walls for whatever is under the ground. Each piece fills one tile, and stands against the next one: cw_<kind>_<1 to 3>. Plot.cave_walls picks the kind by the floor beside it."""
import math, random
def props(P, g):
    shade = g["shade"]; mix = g["mix"]
    def courses(m, r, cols, hs, joint, cap, top, gone=(), bulge=.0, tex=None):
        """Rows of blocks round a core. Every other row starts half a block along, on all four sides."""
        z = 0.0; m.box((0, 0, sum(hs)/2), (.95, .95, sum(hs)), joint)
        for k, h in enumerate(hs):
            n = 2 if k % 2 == 0 else 3
            for s in range(4):
                a = s*90; c, d = math.cos(math.radians(a)), math.sin(math.radians(a)); x = -.5
                ws = [.5, .5] if n == 2 else [.25, .5, .25]
                for i, w in enumerate(ws):
                    if (k, s, i) in gone: x += w; continue
                    out = r.uniform(0, bulge); u = x+w/2; col = shade(cols[r.randrange(len(cols))], r.uniform(.93, 1.07)); px, py = u, -.475-out/2
                    m.box((px*c-py*d, px*d+py*c, z+h/2), (w-.022, .07+out, h-.022), col, (0, 0, a), tex=tex); x += w
            z += h
        if cap: m.box((0, 0, z+.05), (1.0, 1.0, .1), cap); m.box((0, 0, z+.105), (.9, .9, .02), top)
        else: m.box((0, 0, z+.005), (.94, .94, .02), top)
        return z
    ST = ("#8c8790", "#827d88", "#979199"); BR = ("#8a4a3a", "#7d4234", "#96553f"); SA = ("#cdb07a", "#c2a46c", "#d6bb88")
    def ashlar(v):
        def f(m):
            r = random.Random(40+v); gone = {1: (), 2: ((3, 0, 1), (4, 2, 0)), 3: ((4, 0, 0), (4, 1, 1))}[v]
            z = courses(m, r, ST, (.44, .40, .38, .36, .30), "#4d4854", "#a39da8", "#6d6874", gone, .03, "rock")
            if v == 2: [m.ball((x, y, zz), s, "#6b8a4a", (1.3, 1.3, .35), 1, .1) for x, y, zz, s in ((.3, -.42, z+.1, .16), (-.2, -.3, z+.11, .2), (.42, .1, z+.1, .13))]; m.box((-.12, -.52, 1.35), (.1, .03, .7), "#5f7d42", (0, 4, 0), top=.3)
            if v == 3:
                for s in range(4): a = s*90; c, d = math.cos(math.radians(a)), math.sin(math.radians(a)); m.box((.53*d, -.53*c, 1.02), (.5, .05, .1), "#5a5560", (0, 0, a))
        return f
    def brick(v):
        def f(m):
            r = random.Random(60+v); hs = [.24]*8; z = 0
            courses(m, r, BR, hs, "#3f2a2a", "#a5a0a0", "#6d6260", ((6, 0, 1), (5, 2, 0)) if v == 2 else (), .012, "brick")
            if v == 3:
                for s in range(4): a = s*90; c, d = math.cos(math.radians(a)), math.sin(math.radians(a)); m.box((.5*d, -.5*c, .95), (.24, .16, 1.9), "#7a5038", (0, 0, a), tex="brick"); m.box((.53*d, -.53*c, 1.86), (.36, .2, .12), "#a5a0a0", (0, 0, a))
        return f
    def panel(v):
        W = "#5a3a28"; W2 = "#6f4a32"; DK = "#3a2620"; PL = ("#5f7a72", "#7a4a52", "#54597e")[v-1]
        def f(m):
            m.box((0, 0, .99), (.93, .93, 1.98), PL, tex="plaster")
            for s in range(4):
                a = s*90; c, d = math.cos(math.radians(a)), math.sin(math.radians(a))
                def on(u, zz, sz, col, out=0.0): m.box((u*c+(.478+out)*d, u*d-(.478+out)*c, zz), (sz[0], .05+out*1.0, sz[1]), col, (0, 0, a), tex="grain")
                on(0, .08, (1.0, .16), DK, .02); on(0, .92, (1.0, .09), DK, .025)
                for u in (-.25, .25): on(u, .5, (.44, .70), W); on(u, .5, (.30, .54), W2, .012)
                on(0, 1.93, (1.0, .12), DK, .03); on(0, 1.80, (1.0, .06), W, .015)
                if v == 1: on(-.5, 1.4, (.09, .9), DK, .012); on(.5, 1.4, (.09, .9), DK, .012)
                if v == 3: on(0, 1.18, (1.0, .05), "#c9a23a", .012)
            m.box((0, 0, 2.0), (1.02, 1.02, .07), DK, tex="grain"); m.box((0, 0, 2.04), (.86, .86, .02), "#2a1c1a")
        return f
    def sand(v):
        def f(m):
            r = random.Random(80+v); z = courses(m, r, SA, (.5, .46, .42, .40), "#8a6f48", "#e0c898", "#a88c5c", ((3, 0, 0), (2, 3, 1)) if v == 2 else (), .03, "rock")
            for s in range(4):
                a = s*90; c, d = math.cos(math.radians(a)), math.sin(math.radians(a))
                if v == 3: m.box((.53*d, -.53*c, 1.24), (.98, .03, .12), "#2f8f94", (0, 0, a)); [m.box((u*c+.55*d, u*d-.55*c, 1.24), (.07, .02, .07), "#e0c060", (0, 45, a)) for u in (-.33, 0, .33)]
            if v == 1: m.lathe([(.5, 0), (.34, .08), (.05, .2)], "#d8bd80", 8, pos=(.1, -.5, 0), scale=(1.2, .6, 1))
        return f
    def root(v):
        def f(m):
            import nature
            r = random.Random(100+v); m.smooth = 40; m.grad = (.72, 1.12)
            m.ball((0, 0, .7), .72, "#5f4a34", (1.02, 1.02, 1.35), 2, .10, tex="dirt"); m.ball((r.uniform(-.2, .2), r.uniform(-.2, .2), 1.5), .5, "#6b553c", (1.1, 1.1, .8), 2, .10, tex="dirt")
            m.ball((0, 0, 1.78), .52, "#5f8038", (1.25, 1.25, .42), 2, .12, tex="grass"); m.ball((.3, -.3, 1.5), .3, "#6f9244", (1.2, 1.2, .45), 1, .12, tex="grass"); m.ball((-.42, .1, .95), .24, "#64883c", (1, 1, .5), 1, .12, tex="grass")
            for i in range(5+v):
                a = i*360/(5+v)+r.uniform(-18, 18); c, d = math.cos(math.radians(a)), math.sin(math.radians(a)); w = r.uniform(.05, .10)
                pts = [(c*.35, d*.35, 1.75), (c*.70, d*.70, 1.35+r.uniform(-.1, .1)), (c*.74+r.uniform(-.1, .1), d*.74+r.uniform(-.1, .1), .75), (c*.80, d*.80, .3), (c*1.02, d*1.02, .02)]
                m.loft(g["tube"](pts, [w*.7, w, w*.95, w*1.05, w*.5], 6), "#7a5a3c", tex="bark")
            if v == 2: [m.ball((.62*math.cos(q), .62*math.sin(q), 1.1+.1*k), .06, "#e8a0c8", (1, 1, .8), 1) for k, q in enumerate((.4, 2.2, 4.1))]
        return f
    def slag(v):
        def f(m):
            r = random.Random(120+v); m.smooth = 24
            for i in range(7):
                a = i*51.4; q = .0 if i == 6 else .36; h = r.uniform(1.35, 2.3); x, y = math.cos(math.radians(a))*q, math.sin(math.radians(a))*q
                m.cyl((x, y, 0), .25, .235, h, shade("#4a4450", r.uniform(.8, 1.15)), 6, (0, 0, r.uniform(0, 60)), base=True, tex="rock"); m.cyl((x, y, h), .235, .2, .05, "#6a6270", 6, base=True, tex="rock")
            for i in range(3): a = i*120+v*40; x, y = math.cos(math.radians(a))*.58, math.sin(math.radians(a))*.58; m.box((x, y, .35), (.05, .1, .7), "#ff7a2a", (0, 0, a), top=.3, mat="flame")
        return f
    for v in (1, 2, 3):
        for n, f in dict(ashlar=ashlar, brick=brick, panel=panel, sand=sand, root=root, slag=slag).items(): P[f"cw_{n}_{v}"] = f(v)
    def rock(v):
        def f(m):
            import nature
            m.smooth = 32; m.grad = (.70, 1.12); c = "#5b5660"
            if v == 1: nature.stoneball(m, (0, 0, .55), .82, c, (1.05, 1, 1.0), 9, 2, rough=.07); nature.stoneball(m, (-.1, .1, 1.3), .66, shade(c, 1.08), (1.15, 1, .72), 8, 2, rough=.07); nature.stoneball(m, (.2, -.1, 1.95), .4, shade(c, 1.16), (1.1, 1.1, .6), 6, 1); nature.stoneball(m, (.5, -.45, .12), .26, shade(c, .95), (1, 1, .8), 4, 1)
            if v == 2:
                nature.stoneball(m, (0, 0, .8), .80, c, (1, 1, 1.6), 9, 2, rough=.06); nature.stoneball(m, (.35, .25, .4), .5, shade(c, .92), (1, 1, 1), 6, 1)
                for x, y, z, h, a, b in ((-.5, -.42, .5, .5, 28, -24), (-.36, -.6, .3, .36, 44, -8), (-.62, -.2, .8, .3, 10, -40)): m.cyl((x, y, z), .075, .06, h*.7, "#a58ad8", 5, (a, b, 0), base=True); m.lathe([(.06, h*.7), (.002, h)], "#d8c4ff", 5, pos=(x, y, z), rot=(a, b, 0))
        return f
    P["cavewall_2"] = rock(1); P["cavewall_3"] = rock(2)
