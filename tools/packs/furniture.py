"""What people build for their own houses, and the cupboards and shelves in everybody else's. Everything faces -y."""

def props(P, g):
    import math, random
    from mathutils import Vector
    from blender_lib import dye, oval, tube, bend
    WOOD, DWOOD, STONE, IRON, shade, PW = g["WOOD"], g["DWOOD"], g["STONE"], g["IRON"], g["shade"], g["PW"]
    sin = lambda a: math.sin(math.radians(a)); cos = lambda a: math.cos(math.radians(a))
    BRASS = dye("#d8b040", "metal"); GOLD = dye("#f0c23a", "metal"); STEEL = dye("#a9b2ba", "metal"); LINEN = dye("#f4ecd8", "cloth")
    BOOKS = ["#8a2f2f", "#2f5a8a", "#3f7a3a", "#a8843a", "#5a3a7a", "#8a5a34", "#2f6a68", "#b0563a", "#4a4a5a", "#c9b48a"]
    def add(f):
        def made(m): m.share = True; m.jit = 0; f(m)
        P[f.__name__] = made; return f

    # ------------------------------------------------ how things are put together
    def slab(m, c, s, col, b=.010, rot=(0, 0, 0), tex="grain"):
        """A board with its edges taken off."""
        x, y, z = (v / 2 for v in s); b = min(b, x * .6, y * .6, z * .6); M = m.xf(c, rot)
        m.loft([[Vector((sx * (x - i), sy * (y - i), h)) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for h, i in ((-z, b), (-z + b, 0), (z - b, 0), (z, b))], col, M=M, tex=tex)
    def turned(m, x, y, z, h, r, col, n=10, foot=True):
        """A leg from the lathe: a foot, a vase, a ring, and square at the top where it's joined."""
        p = ([(.55, 0), (.95, .03), (1.0, .07), (.62, .13)] if foot else [(.7, 0), (.7, .12)]) + [(.80, .24), (1.0, .42), (.92, .56), (.60, .68), (.86, .72), (.86, .75), (.6, .79)]
        m.lathe([(r * a, z + h * .82 * b / .79) for a, b in p], col, n, (x, y, 0), tex="grain"); slab(m, (x, y, z + h * .91), (r * 1.9, r * 1.9, h * .18), col, .006)
    def knob(m, x, y, z, r=.022, col=None): m.lathe([(r * .45, 0), (r * .45, r * .7), (r, r * 1.1), (r * .9, r * 1.7), (r * .3, r * 2.0)], col or BRASS, 10, (x, y, z), (90, 0, 0))
    def cushion(m, c, s, col, rot=(0, 0, 0), puff=1.0, n=24, tex="cloth", button=None):
        """Something soft: fullest in the middle, and drawn in along the seam."""
        x, y, z = (v / 2 for v in s); M = m.xf(c, rot)
        m.loft([oval((0, 0, h * z * puff), x * k, y * k, n, 4.2) for h, k in ((-1, .55), (-.86, .82), (-.45, .97), (0, 1), (.45, .97), (.86, .82), (1, .5))], col, M=M, tex=tex)
        m.loft(tube([(p.x, p.y, 0) for p in oval((0, 0, 0), x * 1.005, y * 1.005, n, 4.2)] + [tuple(oval((0, 0, 0), x * 1.005, y * 1.005, n, 4.2)[0])], [.009] * (n + 1), 5, side=(0, 0, 1)), shade(col, .72), M=M, tex=tex, ghost=True)
        for px, py in button or []: m.ball(tuple(M @ Vector((px * x, py * y, z * puff * .97))), .014, shade(col, .6), (1, 1, 1), 1)
    def panel(m, x, y, z, w, h, col, inner=None, t=.030):
        """A door: a frame, with a raised panel in it. y is the front of the frame."""
        f = min(.075, w * .2)
        for sx in (-1, 1): slab(m, (x + sx * (w - f) / 2, y + t / 2, z), (f, t, h), col, .006)
        for sz in (-1, 1): slab(m, (x, y + t / 2, z + sz * (h - f) / 2), (w - 2 * f, t, f), col, .006)
        iw, ih = w / 2 - f, h / 2 - f; c = inner or shade(col, 1.08)
        rings = [[Vector((x + sx * (iw - i), y + d, z + sz * (ih - i))) for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for d, i in ((t * .95, 0), (t * .55, .006), (t * .42, .035), (t * .42, .05))]
        m.loft(list(reversed(rings)), c, tex="grain")
    def moulding(m, z, w, d, col, steps, back=0.0):
        """A cornice or a plinth: boards of different depths on top of each other, all level at the back."""
        for h, o in steps: slab(m, (0, back - o / 2, z + h / 2), (w + 2 * o, d + o, h), col, min(.008, h * .3)); z += h
        return z
    def book(m, x, y, z, w, h, d, col, lean=0, lying=False, gold=True):
        """Spine to the front. x, y, z is the middle of its foot."""
        M = m.xf((x, y, z), (0, lean, 0)) if not lying else m.xf((x, y, z), (0, 0, lean)) @ m.xf((0, 0, 0), (0, 90, 0))
        if lying: M = m.xf((x, y, z + w / 2), (0, 0, lean)) @ m.xf((-h / 2, 0, 0), (0, 90, 0))
        r = min(w * .5, .016); a = w / 2; s = [(-a, d / 2), (-a, -d / 2 + r), (-a * .55, -d / 2 + r * .25), (0, -d / 2), (a * .55, -d / 2 + r * .25), (a, -d / 2 + r), (a, d / 2)]
        m.loft([[Vector((px, py, q)) for px, py in s] for q in (0, h)], col, M=M, tex="cloth")
        m._add([(-a * .72, -d / 2 + r * 1.4, h + .001), (a * .72, -d / 2 + r * 1.4, h + .001), (a * .72, d / 2 - .004, h + .001), (-a * .72, d / 2 - .004, h + .001)], [(0, 1, 2, 3)], "#efe6cc", M=M, tex="flat", ghost=True)
        if gold:
            for q in (.16, .80): m.loft([[Vector((px * 1.03, py - .0015, h * q + e)) for px, py in s[1:6]] for e in (-.006, .006)], "#d8b45a", M=M, tex="flat", closed=False, ghost=True)
    def row(m, x0, x1, y, z, tall, deep, seed, full=1.0, gold=True):
        """A shelf of books, the way that they stand when people use them."""
        r = random.Random(seed); x = x0; last = -1
        while x < x1 - .03:
            if r.random() > full: x += .05 + .07 * r.random(); continue
            if r.random() < .13 and x1 - x > .30:       # a few lying down
                zz = z; wide = 0
                for k in range(r.randint(2, 4)):
                    w = .024 + .018 * r.random(); h = .20 + .05 * r.random(); c = r.choice(BOOKS); book(m, x + .125, y, zz, w, h, deep * (.8 + .15 * r.random()), c, r.uniform(-7, 7), True, gold); zz += w + .001
                x += .27; continue
            w = r.uniform(.026, .056); h = tall * r.uniform(.66, .97); c = r.randrange(len(BOOKS)); c = (c + 1) % len(BOOKS) if c == last else c; last = c
            lean = 0
            if r.random() < .16 and x + w + h * .22 < x1: lean = -12; x += h * sin(12)
            book(m, x + w / 2, y + r.uniform(-.008, .012), z, w, h, deep * r.uniform(.78, .98), BOOKS[c], lean, False, gold and r.random() < .7); x += w + .003
    def case(m, w, h, d, col, shelves, foot=.07, back=None):
        """The outside of a cupboard with shelves. Gives the height of each shelf."""
        slab(m, (0, d / 2 - .012, h / 2 + foot / 2), (w - .03, .024, h - foot), back or shade(col, .62), .004)
        for x in (-1, 1): slab(m, (x * (w / 2 - .024), 0, h / 2), (.048, d, h), col, .008)
        out = []
        for k in range(shelves + 1): z = foot + (h - foot - .03) * k / shelves; slab(m, (0, .008, z + .015), (w - .09, d - .03, .030), col if k in (0, shelves) else shade(col, 1.05), .006); out.append(z + .030)
        slab(m, (0, -d / 2 + .035, foot / 2), (w - .09, .030, foot), shade(col, .85), .006)
        return out[:-1]
    def sheet(m, rows, col, pick=None, back=True):
        """Cloth over rows of points, each row from left to right as seen from the front, starting at the bottom. It has a back as well."""
        c = pick or (lambda k, i: col); n = len(rows[0]) - 1; R = [[Vector(p) for p in q] for q in rows]; h = len(R) - 1
        def out(k, i): return (R[k][min(i + 1, n)] - R[k][max(i - 1, 0)]).cross(R[min(k + 1, h)][i] - R[max(k - 1, 0)][i]).normalized() * .005
        m.loft(R, c, tex="cloth", closed=False)
        if back: m.loft([[R[k][i] - out(k, i) for i in range(n, -1, -1)] for k in range(h + 1)], lambda k, i: shade(c(k, n - 1 - i), .85), tex="cloth", closed=False, ghost=True)
    def cover(m, pick, edge, w=.476, top=.572, low=.285, foot=-.852, head=.42, turn=2, puffed=.013):
        """Bedclothes, hanging over the sides and the foot. pick(row, column) gives the colour of each square. The last rows are turned down."""
        cut = [(-w + .014, low), (-w, .40), (-w + .021, top - .067), (-w + .106, top - .012), (-w * .39, top), (0, top + .004), (w * .39, top), (w - .106, top - .012), (w - .021, top - .067), (w, .40), (w - .014, low)]
        n = 6; rows = [foot, foot + .007, foot + .052] + [foot + .052 + (head - .17 - foot - .052) * k / (n - 1) for k in range(1, n)] + [head - .09, head]; dz = [-.235, -.10, -.010] + [.002 + .002 * (k % 3) for k in range(1, n)] + [.013, .010]
        V = [[Vector((x, y, max(low - .015, z + (d if 2 <= i <= 8 else d * .4)))) for i, (x, z) in enumerate(cut)] for y, d in zip(rows, dz)]
        for r in range(len(rows) - 1):
            for c in range(len(cut) - 1):
                a, b, d_, e = V[r][c], V[r][c + 1], V[r + 1][c + 1], V[r + 1][c]; mid = (a + b + d_ + e) / 4 + Vector((0 if 2 <= c <= 7 else (-.012 if c < 2 else .012), 0, puffed if 2 <= c <= 7 else 0))
                m._add([a, b, d_, e, mid], [(0, 1, 4), (1, 2, 4), (2, 3, 4), (3, 0, 4)], pick(r, c, r >= len(rows) - 1 - turn), tex="cloth")
        for side in (0, -1): m.loft(tube([tuple(V[r][side]) for r in range(len(rows))], [.012] * len(rows), 5), edge, tex="cloth", ghost=True)
        m.loft(tube([tuple(p + Vector((0, .006, .004))) for p in V[-1]], [.015] * len(cut), 6), edge, tex="cloth", ghost=True)
        m.loft(tube([tuple(p) for p in V[0]], [.012] * len(cut), 5), edge, tex="cloth", ghost=True)
    def mattress(m, col, tex="cloth", z0=.27, z1=.475): m.loft([oval((0, 0, z), w, l, 28, 7) for z, w, l in ((z0, .40, .85), (z0 + .03, .415, .865), (z1 - .035, .415, .865), (z1, .395, .845))], col, tex=tex)

    # ------------------------------------------------ chairs
    @add
    def f_chair_1(m):
        """Somebody's first chair. Four sticks, some of a crate, and a folded bit of paper under one foot."""
        c = PW["normal"]; BARK = dye("#7d6248", "bark")
        for x, y, h in ((-.20, -.18, .37), (.21, -.17, .37)): m.loft(tube([(x * 1.18, y * 1.15, .0), (x * 1.06, y * 1.04, h * .5), (x, y, h)], [.036, .031, .034], 8), BARK, tex="bark"); m.cyl((x * 1.18, y * 1.15, .001), .030, .030, .004, "#d9bd8a", 8)
        for x, k in ((-.21, 0), (.20, .03)): m.loft(tube([(x * 1.12, .23, 0), (x * 1.02, .205, .40), (x * .98 + k, .245, .74), (x * .96 + k * 1.6, .285, 1.02 - k)], [.036, .033, .030, .026], 8), BARK, tex="bark"); m.cyl((x * .96 + k * 1.6, .285, 1.021 - k), .024, .024, .006, "#d9bd8a", 8)
        for y, w, r, t in ((-.155, .52, 2, 0), (.005, .50, -1.5, 1), (.150, .53, 1, 0)): slab(m, (.004 * r, y, .398 + .004 * t), (w, .148, .036), shade(c, 1 - .08 * t), .008, (0, 0, r)); [m.ball((sx * .20, y, .418 + .004 * t), .011, IRON, (1, 1, .5), 1) for sx in (-1, 1)]
        for z, w, r, y, t in ((.62, .50, 4, .195, 0), (.86, .46, -5, .232, 1)): slab(m, (0, y, z), (w, .030, .13), shade(c, 1.05 - .1 * t), .008, (9, r, 0)); [m.ball((sx * .19, y - .022, z - sx * .19 * math.tan(math.radians(r))), .011, IRON, (1, .5, 1), 1) for sx in (-1, 1)]
        m.loft(tube([(-.21, -.19, .15), (.21, -.18, .19)], [.018, .016], 7), BARK, tex="bark"); m.loft(tube([(-.21, .21, .19), (.20, .21, .15)], [.017, .018], 7), BARK, tex="bark")
        m.box((-.236, -.207, .008), (.09, .07, .016), "#efe6cc", (0, 0, 20)); m.box((-.240, -.205, .018), (.075, .066, .008), "#d8ccb0", (0, 0, 12))
    def armchair(m, c, cl, h, arms=True, lx=.23, ly=.20, legs=True):
        d = shade(c, .78)
        if legs:
            for x in (-lx, lx): turned(m, x, -ly, 0, .42, .036, d); m.loft(tube([(x, ly + .05, 0), (x, ly, .20), (x, ly, .42)], [.028, .026, .030], 8, 4), d, tex="grain")
        for y in (-ly, ly): slab(m, (0, y, .375), (2 * lx, .034, .075), d)
        for x in (-lx, lx): slab(m, (x, 0, .375), (.034, 2 * ly, .075), d)
        slab(m, (0, 0, .418), (2 * lx + .08, 2 * ly + .08, .028), c, .010)
        if arms:
            for s in (-1, 1):
                x = s * (lx + .02); turned(m, x, -ly + .02, .43, .20, .024, d, 8, False)
                m.loft(tube(bend([(x * .98, ly + .015, .685), (x * 1.03, .06, .665), (x * 1.06, -.12, .655), (x * 1.08, -ly - .03, .640)], 3), [(.026, .020)] * 10, 8, 3), c, tex="grain")
                m.lathe([(.012, -.030), (.040, -.026), (.044, 0), (.040, .026), (.012, .030)], c, 12, (x * 1.08, -ly - .035, .628), (0, 90, 0), tex="grain")
    def arch_back(m, c, cl, w, z0, z1, rise, lean, y, buttons):
        """A padded back in a frame with a rounded top."""
        at = lambda px, pz: (px, y + (pz - z0) * lean, pz); d = shade(c, .82); n = 9
        top = [at(-w + 2 * w * k / n, z1 + rise * math.sin(math.pi * k / n)) for k in range(n + 1)]
        m.loft(tube([at(-w, z0)] + [at(-w * 1.02, (z0 + z1) / 2)] + top + [at(w * 1.02, (z0 + z1) / 2)] + [at(w, z0)], [(.026, .022)] * (n + 5), 8, 3), c, tex="grain")
        slab(m, at(0, z0 + .03), (2 * w, .034, .060), d)
        rim = lambda k, off: [Vector(at(-w * k, z0 + .06 + (1 - k) * .1)) + Vector((0, off, 0))] + [Vector((p[0] * k, y + (z0 + .06 + (p[2] - z0 - .06) * (k * .5 + .5) - z0) * lean + off, z0 + .06 + (1 - k) * .1 + (p[2] - z0 - .09) * k)) for p in top] + [Vector(at(w * k, z0 + .06 + (1 - k) * .1)) + Vector((0, off, 0))]
        for s, tag in ((-1, 1), (1, .8)): R = [rim(k, s * o) for k, o in ((.96, .006), (.90, .030), (.70, .046), (.30, .052))]; m.loft(R if s > 0 else [list(reversed(r)) for r in R], shade(cl, tag), tex="cloth", caps=(False, True))
        for bx, bz in buttons: m.ball((bx, y + (bz - z0) * lean - .049, bz), .014, shade(cl, .6), (1, .7, 1), 1)
    @add
    def f_chair_2(m):
        """Oak, with a seat that has had some thought put into it."""
        c = PW["oak"]; cl = dye("#a03a34", "cloth"); armchair(m, c, cl, .7); cushion(m, (0, -.01, .478), (.47, .44, .105), cl, button=[(-.42, -.38), (.42, -.38), (0, .06), (-.42, .48), (.42, .48)])
        arch_back(m, c, cl, .225, .44, .93, .085, .13, .195, [(-.10, .72), (.10, .72), (0, .86), (0, .58)])
        for x in (-.224, .224): m.ball((x, .262, .985), .020, BRASS, sub=2)
    @add
    def f_chair_3(m):
        """It rocks. Somebody has left their blanket on it, which is how you know that it's a good one."""
        c = PW["maple"]; d = shade(c, .74); cl = dye("#2f6a4a", "cloth"); up = .075
        for x in (-.23, .23):
            m.loft(tube(bend([(x, -.52, .115), (x, -.28, .035), (x, .02, .012), (x, .32, .040), (x, .60, .130)], 3), [(.022, .024)] * 13, 8, 3), d, tex="grain"); [m.ball((x, y, z), .030, d, sub=2, tex="grain") for y, z in ((-.52, .117), (.60, .132))]
            m.lathe([(.020, .03), (.026, .06), (.020, .10), (.032, .22), (.022, .32), (.030, .36), (.026, .47)], d, 9, (x, -.20, 0), tex="grain"); m.lathe([(.020, .035), (.026, .06), (.020, .10), (.032, .22), (.022, .32), (.030, .36), (.026, .47)], d, 9, (x, .20, 0), tex="grain")
        for y in (-.20, .20): m.cyl((-.23, y, .20), .013, .013, .46, d, 7, (0, 90, 0), base=True)
        slab(m, (0, 0, .465), (.56, .50, .040), c, .014); cushion(m, (0, -.02, .520), (.46, .42, .085), cl, button=[(-.3, -.3), (.3, -.3), (0, .1), (-.3, .45), (.3, .45)])
        back = lambda x, z: (x, .205 + (z - .48) * .20, z)
        for x in (-.235, .235): m.loft(tube([back(x, .48), back(x * 1.02, .85), back(x * 1.0, 1.24)], [.024, .022, .018], 8), d, tex="grain")
        for k in range(5): x = -.15 + .075 * k; m.loft(tube([back(x, .48), back(x, .72), back(x, .90), back(x, 1.16)], [.010, .015, .015, .010], 7), d, tex="grain")
        m.loft([[Vector(back(x, 1.18 + dz + (.075 * math.cos(x / .27 * 1.45) if dz > 0 else 0))) + Vector((0, dy, 0)) for dy, dz in ((-.020, -.03), (.020, -.03), (.020, .06), (-.020, .06))] for x in (-.27, -.19, -.10, 0, .10, .19, .27)], c, tex="grain")
        for s in (-1, 1):
            x = s * .255; m.lathe([(.014, .49), (.020, .56), (.014, .66), (.018, .72)], d, 8, (x, -.19, 0), tex="grain")
            m.loft(tube(bend([(x * .95, .235, .775), (x * 1.04, .05, .745), (x * 1.08, -.14, .735), (x * 1.10, -.27, .720)], 3), [(.034, .014)] * 10, 8, 3), c, tex="grain")
        # A knitted blanket, over the back and down behind.
        cols = ["#e8c45a", "#c8584a", "#f0e4c8", "#4a7f9a", "#e8c45a", "#7a5a8a", "#f0e4c8", "#c8584a"]; line = lambda z, off, dip: [Vector(back(-.185 + .0463 * i, z - dip * math.sin(i * 1.1 + z * 9))) + Vector((0, off + .006 * (i % 2), 0)) for i in range(9)]
        rows = [line(.80, -.040, .012), line(.93, -.043, .008), line(1.06, -.045, .006), line(1.19, -.045, .004), line(1.262, -.026, 0), line(1.272, .018, 0), line(1.19, .040, .004), line(1.02, .038, .006), line(.86, .034, .012)]
        sheet(m, rows, None, lambda k, i: cols[k])
        for p in rows[0][::1]: m.box(tuple(p + Vector((0, 0, -.022))), (.010, .008, .045), "#f0e4c8")
    @add
    def f_chair_4(m):
        """Moonwood, which is blue all through. The moon at the top is real, as far as anybody has been able to find out."""
        c = PW["elder"]; d = shade(c, .72); cl = dye("#5a2a8a", "cloth")
        slab(m, (0, -.02, .035), (.78, .74, .07), d, .016); slab(m, (0, 0, .085), (.70, .64, .04), c, .012)
        for x in (-.27, .27): slab(m, (x, -.21, .27), (.085, .085, .34), c, .012); m.lathe([(.05, .43), (.034, .46), (.044, .52), (.030, .60), (.050, .64)], c, 12, (x, -.21, 0), tex="grain"); m.ball((x, -.235, .725), .052, "#cfeef2", sub=2, lit=True); m.ring((x, -.235, .685), .036, .011, GOLD, 14, 5)
        slab(m, (0, 0, .40), (.64, .56, .11), d, .014); [m.ring((x, -.286, .40), .022, .007, GOLD, 12, 5, (90, 0, 0)) for x in (-.18, 0, .18)]; cushion(m, (0, -.02, .500), (.50, .48, .115), cl, button=[(-.42, -.4), (.42, -.4), (0, .05), (-.42, .5), (.42, .5)])
        for x in (-.27, .27): m.loft(tube(bend([(x, .20, .76), (x, .02, .735), (x, -.16, .71), (x, -.215, .665)], 3), [(.040, .022)] * 10, 8, 3), c, tex="grain")
        for x in (-.30, .30): slab(m, (x, .24, .80), (.075, .085, 1.42), c, .012); [slab(m, (x, .24, z), (.100, .110, .035), d, .008) for z in (.62, 1.18, 1.50)]; m.lathe([(.030, 1.52), (.048, 1.56), (.020, 1.61), (.034, 1.66), (.004, 1.80)], GOLD, 12, (x, .24, 0))
        slab(m, (0, .255, .98), (.54, .040, 1.06), d, .010); arch_back(m, c, cl, .215, .56, 1.12, .10, 0, .215, [(-.09, .84), (.09, .84), (0, .98), (0, .70), (-.09, 1.12), (.09, 1.12)])
        # A crescent, with a star in its lap and four more round about.
        n = 18; outer = [(.215 * cos(a), 1.68 + .215 * sin(a)) for a in [130 + 280 * k / n for k in range(n + 1)]]
        inner = [(.165 * cos(a), 1.735 + .165 * sin(a)) for a in [130 + 280 * k / n for k in range(n + 1)]]
        for k in range(n):
            q = [outer[k], outer[k + 1], inner[k + 1], inner[k]]; V = [Vector((x, .235 + s * .024, z)) for s in (-1, 1) for x, z in q]; m._add(V, [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (3, 2, 6, 7)], GOLD)
        star = lambda x, z, r, y, col, lit=False: m.poly([(x + (r if k % 2 == 0 else r * .42) * sin(k * 36), z + (r if k % 2 == 0 else r * .42) * cos(k * 36)) for k in range(9, -1, -1)], .026, col, pos=(0, y, 0), tex="flat")
        star(0, 1.70, .085, .232, "#e6fbff"); m.ball((0, .232, 1.70), .045, "#7fe0d8", mat="glow", sub=2); [star(x, z, .034, .228, GOLD) for x, z in ((-.17, 1.40), (.17, 1.40), (-.075, 1.44), (.075, 1.44))]

    # ------------------------------------------------ beds
    @add
    def f_bed_1(m):
        """Straw in a sack, on some poles. It rustles."""
        BARK = dye("#80664a", "bark"); SACK = dye("#c2a873", "cloth"); STRAW = dye("#d8b85c", "straw")
        for x in (-.42, .42):
            for y, h in ((-.86, .46), (.86, .66)): m.loft(tube([(x, y, 0), (x * 1.01, y, h * .6), (x * .99, y * 1.01, h)], [.043, .038, .034], 8), BARK, tex="bark"); m.cyl((x * .99, y * 1.01, h), .030, .030, .006, "#d9bd8a", 8)
            m.loft(tube([(x, -.93, .235), (x * 1.01, 0, .225), (x, .93, .24)], [.036, .040, .034], 8), BARK, tex="bark")
        for y, z in ((-.86, .245), (.86, .25), (.875, .50)): m.loft(tube([(-.47, y, z), (0, y, z - .008), (.47, y, z + .006)], [.030, .034, .028], 8), BARK, tex="bark")
        for x in (-.42, .42): [m.ring((x, y, z), .046, .012, "#c8ae78", 10, 5, (12, 8, 0)) for y, z in ((-.86, .24), (.86, .245), (.87, .50))]
        r = random.Random(5); m.loft([[Vector((p.x * (1 + .03 * math.sin(i * 1.9 + z * 20)), p.y * (1 + .012 * math.sin(i * 2.3)), p.z + .014 * math.sin(i * 1.3) * (z > .3))) for i, p in enumerate(oval((0, 0, z), w, l, 30, 5))] for z, w, l in ((.265, .38, .83), (.30, .425, .875), (.375, .435, .885), (.435, .41, .86), (.465, .33, .77), (.472, .12, .4))], SACK, tex="cloth")
        for k in range(46):       # it gets out at the seams
            a = r.uniform(0, 360); e = oval((0, 0, 0), .432, .882, 30, 5)[int(a / 12) % 30]; z = r.uniform(.29, .40); m.cyl((e.x * .97, e.y * .97, z), .005, .002, r.uniform(.06, .13), "#e0c46a", 4, (r.uniform(50, 105), 0, math.degrees(math.atan2(e.y, e.x)) + 90 + r.uniform(-28, 28)), base=True, tex="flat")
        for k in range(26): x = r.uniform(-.55, .55); y = r.uniform(-1.0, 1.0); m.cyl((x, y, .006), .004, .003, r.uniform(.07, .14), "#d8bb60", 4, (90, 0, r.uniform(0, 360)), base=True, tex="flat") if abs(x) > .40 else None
        cushion(m, (.02, .60, .525), (.62, .34, .15), SACK, (0, 0, 3)); m.ring((-.31, .585, .525), .038, .012, "#8a6a3a", 10, 5, (0, 90, 0))
        cols = ["#7a8a5a", "#93a26e", "#7a8a5a", "#d8cda8", "#7a8a5a"]; W = 9; e = lambda y, k: [Vector((x * (1 + .02 * math.sin(i + y * 4)), y + .018 * math.sin(i * 1.4 + k), z + .030 + .008 * math.sin(i * 2.1 + y * 7))) for i, (x, z) in enumerate(((-.462, .27), (-.468, .36), (-.445, .455), (-.33, .492), (-.12, .502), (.12, .502), (.33, .492), (.445, .455), (.468, .36), (.462, .27)))]
        ys = [-.80, -.62, -.44, -.26, -.08, .08]
        sheet(m, [e(y, k) for k, y in enumerate(ys)], None, lambda k, i: cols[k % 5], False)
        m.loft(tube([tuple(p) for p in e(.08, 5)], [.016] * 10, 6), "#6a784c", tex="cloth", ghost=True)
    @add
    def f_bed_2(m):
        """Oak, with panels, and a cover that somebody wove in the winter."""
        c = PW["oak"]; d = shade(c, .80)
        for y, h in ((.90, 1.02), (-.90, .62)):
            for x in (-.43, .43): slab(m, (x, y, h / 2), (.075, .075, h), d, .010); m.lathe([(.030, h), (.044, h + .02), (.022, h + .045), (.036, h + .075), (.006, h + .115)], c, 12, (x, y, 0), tex="grain")
            for x in (-.262, 0, .262): panel(m, x, y - .015, .30 + (h - .40) / 2 + .02, .254, h - .36, c)
            m.loft([[Vector((x, y + dy, h - .07 + dz + (.085 * math.cos(x / .40 * math.pi / 2) if dz > 0 else 0))) for dy, dz in ((-.026, 0), (.026, 0), (.026, .055), (-.026, .055))] for x in (-.40, -.30, -.20, -.10, 0, .10, .20, .30, .40)], c, tex="grain"); slab(m, (0, y, .24), (.80, .045, .10), d)
        m.ball((0, .868, 1.035), .030, BRASS, (1, .5, 1), 2)
        for x in (-.435, .435): slab(m, (x, 0, .26), (.040, 1.74, .13), c)
        mattress(m, LINEN); cushion(m, (0, .655, .540), (.68, .34, .14), LINEN)
        blue, pale, dark = "#3a5f94", "#dfe4e2", "#28446e"
        cover(m, lambda r, k, turned_: ("#f2ead6" if not turned_ else (blue if r % 2 else pale)) if turned_ else (pale if r in (3, 6) else (dark if k in (2, 7) else (blue if (k + r) % 2 else "#4a72aa"))), dark)
        [m.cyl((-.40 + .08 * i, -.862, .262), .010, .004, .05, pale, 6, (180, 0, 0), base=True) for i in range(11)]
    @add
    def f_bed_3(m):
        """Four posts, a roof, and curtains, for people who'd like to be somewhere else without getting up."""
        c = PW["yew"]; d = shade(c, .76); cl = dye("#8a2a3a", "cloth"); H = 2.06
        for x in (-.45, .45):
            for y in (-.92, .92):
                slab(m, (x, y, .30), (.085, .085, .60), d, .012); m.lathe([(.036, .60), (.046, .63), (.030, .68), (.044, .86), (.050, 1.02), (.036, 1.24), (.044, 1.28), (.030, 1.33), (.028, 1.62), (.032, 1.90), (.044, 1.94), (.036, H)], c, 12, (x, y, 0), tex="grain")
                m.lathe([(.028, H + .06), (.046, H + .09), (.018, H + .13), (.032, H + .17), (.004, H + .24)], GOLD, 12, (x, y, 0))
        for y in (-.92, .92): slab(m, (0, y, H + .03), (1.02, .080, .06), d, .012); slab(m, (0, y, .26), (.82, .05, .13), c)
        for x in (-.45, .45): slab(m, (x, 0, H + .03), (.080, 1.80, .06), d, .012); slab(m, (x, 0, .26), (.045, 1.76, .13), c)
        for k in range(5): y = -.72 + .36 * k; m.loft([[Vector((x, y + dy, H + .05 + .13 * math.cos(x / .46 * math.pi / 2) + dz)) for dy, dz in ((-.18, 0), (.18, 0))] for x in (-.46, -.31, -.155, 0, .155, .31, .46)], cl if k % 2 else shade(cl, .88), tex="cloth", closed=False); m.loft([[Vector((x, y - dy, H + .044 + .13 * math.cos(x / .46 * math.pi / 2) + dz)) for dy, dz in ((-.18, 0), (.18, 0))] for x in (-.46, -.31, -.155, 0, .155, .31, .46)], shade(cl, .7), tex="cloth", closed=False)
        def valance(a, b, n):
            for k in range(n):
                p, q = [Vector(a).lerp(Vector(b), (k + e) / n) for e in (0, 1)]; mid = [p.lerp(q, t) - Vector((0, 0, .15 + .06 * math.sin(math.pi * t))) for t in (0, .25, .5, .75, 1)]; top = [p.lerp(q, t) for t in (0, .25, .5, .75, 1)]
                sheet(m, [mid, top], cl if k % 2 else shade(cl, 1.14)); [m.ball(tuple(v), .011, GOLD, sub=1) for v in mid[1:4:2]]
        z = H + .01; valance((-.49, -.965, z), (.49, -.965, z), 6); valance((-.495, .96, z), (-.495, -.96, z), 11); valance((.495, -.96, z), (.495, .96, z), 11); valance((.49, .965, z), (-.49, .965, z), 6)
        for sx in (-1, 1):       # curtains, tied back to the posts
            for sy, ends in ((-1, .30), (1, .30)):
                n = 9; ring = lambda zz, wide, off: [Vector((sx * (.47 + .020 * math.sin(i * 2.2)), sy * (.90 - wide * i / (n - 1)) + off, zz)) for i in range(n)]
                L = [ring(H - .02, ends, 0), ring(1.70, ends * .86, 0), ring(1.35, ends * .56, 0), ring(1.10, ends * .24, 0), ring(.95, ends * .30, 0), ring(.62, ends * .48, 0), ring(.34, ends * .52, 0)]
                sheet(m, [q if sx * sy > 0 else list(reversed(q)) for q in reversed(L)], cl, lambda k, i: shade(cl, 1.12 if i % 3 == 1 else (.90 if i % 3 == 2 else 1.0)))
                m.ring((sx * .47, sy * .862, 1.10), .052, .013, GOLD, 12, 5); [m.cyl((sx * .50, sy * .84, 1.09 - .0), .008, .014, .09, GOLD, 6, (180, 0, 0), base=True)]
        m.box((0, .905, .78), (.82, .030, .62), d); [panel(m, x, .868, .80, .265, .56, c, shade(c, 1.12)) for x in (-.275, 0, .275)]; slab(m, (0, .895, 1.12), (.84, .06, .07), c); m.lathe([(.004, 0), (.075, .004), (.085, .014), (.06, .022), (.004, .024)], GOLD, 16, (0, .866, 1.12), (90, 0, 0)); slab(m, (0, -.905, .42), (.82, .05, .34), c)
        mattress(m, LINEN); cushion(m, (-.19, .66, .545), (.40, .32, .15), LINEN, (0, 0, 4)); cushion(m, (.20, .65, .545), (.40, .32, .15), LINEN, (0, 0, -5)); cushion(m, (0, .47, .585), (.30, .20, .12), dye("#e0b84a", "cloth"), (24, 0, 0), button=[(0, 0)])
        cover(m, lambda r, k, turned_: "#f2ead6" if turned_ else ("#e0b84a" if (r + k) % 4 == 0 and 1 <= k <= 8 else ("#9a3244" if (r + k) % 2 else "#7a2434")), "#d8ac40", head=.34)

    # ------------------------------------------------ shelves and cupboards
    def pot(m, x, y, z, r, h, col, lid=None):
        m.lathe([(r * .72, 0), (r * .95, h * .18), (r, h * .45), (r * .82, h * .80), (r * .86, h * .86), (r * .86, h), (r * .70, h)], col, 14, (x, y, z), tex="flat")
        if lid: m.lathe([(r * 1.02, h * .84), (r * .98, h * 1.0), (r * .80, h * 1.08), (.004, h * 1.10)], lid, 14, (x, y, z), tex="cloth"); m.ring((x, y, z + h * .90), r * .90, .006, "#8a6a3a", 14, 4)
    def plant(m, x, y, z, k=1.0, seed=2):
        r = random.Random(seed); m.lathe([(.045 * k, 0), (.062 * k, .075 * k), (.070 * k, .078 * k), (.070 * k, .098 * k), (.055 * k, .098 * k)], "#b5653f", 12, (x, y, z), tex="flat")
        for i in range(9):
            a = i * 40 + r.uniform(-12, 12); l = r.uniform(.10, .17) * k; u = r.uniform(.05, .12) * k; pts = [Vector((x, y, z + .09 * k)), Vector((x + cos(a) * l * .5, y + sin(a) * l * .5, z + .09 * k + u)), Vector((x + cos(a) * l, y + sin(a) * l, z + .09 * k + u * .55))]; side = Vector((-sin(a), cos(a), 0)) * .020 * k
            for q, w0, w1, c in ((0, .3, 1, "#4f8a3f"), (1, 1, .05, "#6aa84f")): A, B = pts[q], pts[q + 1]; m._add([A - side * w0, A + side * w0, B + side * w1, B - side * w1], [(0, 1, 2, 3)], c, tex="flat"); m._add([A - side * w0 - Vector((0, 0, .002)), A + side * w0 - Vector((0, 0, .002)), B + side * w1 - Vector((0, 0, .002)), B - side * w1 - Vector((0, 0, .002))], [(3, 2, 1, 0)], shade(c, .75), tex="flat", ghost=True)
    @add
    def f_bookcase_1(m):
        """Planks and nails. There are gaps in it, for the books that haven't been read yet."""
        c = PW["normal"]; z = case(m, .96, 1.84, .36, c, 3); row(m, -.40, .02, -.01, z[0], .42, .24, 3, 1.0, False); row(m, -.40, .40, -.01, z[1], .42, .24, 9, .86, False); row(m, .02, .40, -.01, z[2], .42, .24, 4, 1.0, False)
        plant(m, -.26, -.02, z[2], 1.25); m.lathe([(.036, 0), (.042, .010), (.040, .078), (.046, .086), (.038, .086), (.034, .070)], "#8a9aa8", 12, (.20, -.03, z[0]), tex="flat"); m.ring((.250, -.03, z[0] + .046), .022, .007, "#8a9aa8", 10, 4, (90, 0, 0)); m.lathe([(.05, 0), (.075, .03), (.085, .10), (.05, .15), (.036, .17), (.044, .185)], "#a8623a", 14, (.32, -.01, z[0]), tex="flat")
        slab(m, (0, 0, 1.845), (1.0, .40, .035), shade(c, 1.05)); [m.ball((x, -.182, h), .009, IRON, (1, .5, 1), 1) for x in (-.456, .456) for h in (.12, .66, 1.22, 1.78)]
    @add
    def f_bookcase_2(m):
        """Willow bends, so the top does."""
        c = PW["willow"]; d = shade(c, .80); z = case(m, .96, 1.72, .38, c, 3, .08); [row(m, -.40, .40, -.01, z[k], .40, .26, 11 + k, .97) for k in (0, 1)]; row(m, -.40, .14, -.01, z[2], .40, .26, 17, .97)
        m.lathe([(.07, 0), (.075, .02), (.03, .035), (.028, .05)], DWOOD, 14, (.28, -.03, z[2]), tex="grain"); m.ball((.28, -.03, z[2] + .125), .082, "#d6eef4", sub=3, tex="flat"); m.box((.27, -.03, z[2] + .095), (.05, .04, .045), "#c8584a"); m.poly([(-.036, 0), (.036, 0), (0, .035)], .05, "#f4f4f4", pos=(.27, -.03, z[2] + .118))
        m.loft([[Vector((x, dy, 1.70 + dz + (.16 * math.cos(x / .50 * math.pi / 2) if dz > .02 else 0))) for dy, dz in ((-.195, 0), (.195, 0), (.195, .045), (-.195, .045))] for x in [-.50 + .10 * k for k in range(11)]], c, tex="grain")
        for sx in (-1, 1): m.loft(tube([(sx * .02, -.200, 1.80), (sx * .13, -.206, 1.825), (sx * .24, -.200, 1.785), (sx * .33, -.200, 1.745)], [.009, .008, .007, .003], 6), "#5c8a45", tex="flat"); [m.ball((sx * x, -.206, h), .024, "#6fa04f", (1.3, .4, .7), 1, rot=(0, sx * r, 0)) for x, h, r in ((.09, 1.838, -30), (.15, 1.800, 40), (.20, 1.832, -20), (.27, 1.752, 45), (.30, 1.782, -10))]
        m.ball((0, -.205, 1.80), .030, "#e8b84a", (1, .5, 1), 2); [m.ball((.043 * cos(a), -.200, 1.80 + .043 * sin(a)), .022, "#f4ecdc", (1, .4, 1), 1) for a in range(0, 360, 60)]
    @add
    def f_bookcase_3(m):
        """Yew, with every book worth reading, and an owl to say which ones."""
        c = PW["yew"]; d = shade(c, .74); z = case(m, .98, 1.80, .40, c, 3, .10); [row(m, -.41, .41, -.02, z[k], .42, .28, 31 + k * 3) for k in range(3)]
        moulding(m, 0, .98, .40, d, [(.05, .035), (.03, .020)]); t = moulding(m, 1.79, .98, .40, d, [(.035, .012), (.035, .030), (.030, .050)])
        for x in (-.455, .455): m.lathe([(.030, .10), (.036, .14), (.022, .18), (.024, .60), (.030, .92), (.024, 1.26), (.022, 1.66), (.036, 1.70), (.032, 1.78)], c, 12, (x, -.215, 0), tex="grain"); [m.ring((x, -.215, h), .027, .007, GOLD, 12, 5) for h in (.20, 1.64)]
        for sx in (-1, 1): m.loft(tube(bend([(sx * .50, -.12, t), (sx * .34, -.12, t + .03), (sx * .20, -.12, t + .13), (sx * .10, -.12, t + .13), (sx * .11, -.12, t + .07), (sx * .16, -.12, t + .08)], 3), [(.030, .022)] * 13 + [(.016, .016)] * 3, 8, 3), c, tex="grain")
        m.loft([oval((0, -.12, t + h), a, b, 16) for h, a, b in ((0, .050, .045), (.05, .072, .060), (.12, .066, .056), (.16, .060, .052), (.21, .064, .054), (.25, .040, .036))], GOLD, tex="metal")
        for sx in (-1, 1): m.lathe([(.004, 0), (.024, .004), (.026, .010), (.010, .016)], "#fff6da", 12, (sx * .026, -.166, t + .195), (90, 0, 0), tex="flat"); m.ball((sx * .026, -.184, t + .195), .010, "#2a1a14", sub=1); m.poly([(0, 0), (.020 * sx, .055), (-.022 * sx, .012)][::sx], .02, GOLD, pos=(sx * .045, -.12, t + .235)); m.loft([oval((sx * .064, -.115, t + h), a, .030, 8) for h, a in ((.03, .008), (.09, .018), (.16, .008))], shade("#c99a2a", 1), tex="metal")
        m.poly([(-.012, .02), (.012, .02), (0, -.010)][::-1], .02, "#d88a2a", pos=(0, -.176, t + .175))
    @add
    def bookshelf(m):
        """The ones in other people's houses."""
        z = case(m, 1.0, 1.90, .36, WOOD, 3, .07, shade(DWOOD, .8)); [row(m, -.42, .42, -.01, z[k], .43, .25, 52 + k * 7, .96) for k in range(3)]; moulding(m, 1.885, 1.0, .36, DWOOD, [(.025, .012), (.030, .028)]); moulding(m, 0, 1.0, .36, DWOOD, [(.055, .018)])
    @add
    def f_wardrobe_1(m):
        """Oak. One door never did shut, and somebody's sleeve is making the most of it."""
        c = PW["oak"]; d = shade(c, .80); W, H, D = .94, 1.80, .58
        slab(m, (0, D / 2 - .012, H / 2 + .06), (W - .02, .024, H - .10), d); [slab(m, (x * (W / 2 - .020), 0, H / 2 + .04), (.040, D, H - .08), c) for x in (-1, 1)]; slab(m, (0, 0, .12), (W, D, .05), d); slab(m, (0, 0, H - .02), (W, D, .05), d); m.box((0, .02, .95), (W - .10, .36, 1.60), "#3a2a20")
        for x in (-.41, .41): [m.lathe([(.030, 0), (.044, .02), (.044, .05), (.026, .075), (.034, .10)], d, 12, (x, y, 0), tex="grain") for y in (-.23, .23)]
        slab(m, (0, -D / 2 + .004, .825), (W - .04, .030, .060), d); slab(m, (0, -D / 2 + .004, 1.765), (W - .04, .030, .060), d)
        t = moulding(m, H, W, D, d, [(.030, .010), (.035, .030), (.030, .052)]); panel(m, .232, -D / 2 - .020, 1.30, .444, .92, c); panel(m, .232, -D / 2 - .020, .48, .444, .66, c)
        a = 13; hinge = Vector((-.455, -D / 2 - .012, 0)); o = len(m.v); panel(m, .222, 0, 1.30, .444, .92, c); panel(m, .222, 0, .48, .444, .66, c); knob(m, .400, 0, .92)      # the open one is made shut, and then swung out
        for k in range(o, len(m.v)): v = m.v[k]; m.v[k] = Vector((v.x * cos(a) + v.y * sin(a), -v.x * sin(a) + v.y * cos(a), v.z)) + hinge
        knob(m, .048, -D / 2 - .020, .92); m.lathe([(.004, 0), (.016, .003), (.018, .006)], BRASS, 10, (.075, -D / 2 - .020, .84), (90, 0, 0))
        m.loft(tube(bend([(-.03, -.20, 1.42), (-.015, -.31, 1.36), (.005, -.375, 1.18), (.000, -.380, .98)], 3), [(.050, .030), (.052, .032), (.054, .032), (.056, .032), (.058, .032), (.060, .032), (.062, .032), (.064, .032), (.066, .032), (.068, .032)], 12, 3), "#4a7f9a", tex="cloth"); m.loft([oval((.000, -.380, h), .072, .036, 12, 3) for h in (.955, .985, 1.00)], "#f0dcae", tex="cloth")
        m.lathe([(.17, 0), (.175, .015), (.170, .15), (.005, .152)], dye("#c87a8a", "cloth"), 22, (-.20, .02, t)); m.lathe([(.182, .12), (.184, .165), (.170, .175), (.005, .178)], dye("#e8b8b8", "cloth"), 22, (-.20, .02, t)); m.ring((-.20, .02, t + .08), .176, .010, "#f4ecd8", 22, 4)
        cushion(m, (.24, .02, t + .045), (.34, .34, .09), dye("#7a9a6a", "cloth"), (0, 0, 8)); cushion(m, (.24, .02, t + .125), (.31, .31, .08), dye("#e0c88a", "cloth"), (0, 0, -6))
    @add
    def cupboard(m):
        """Everybody has one. There's a list on it of what's in it, and it's out of date."""
        W, H, D = .95, 1.92, .56; slab(m, (0, 0, H / 2 + .02), (W, D, H - .08), DWOOD, .012); moulding(m, 0, W, D, shade(DWOOD, .85), [(.07, .022), (.025, .010)]); t = moulding(m, H - .03, W, D, DWOOD, [(.030, .014), (.030, .034)])
        for sx in (-1, 1): panel(m, sx * .222, -D / 2 - .018, 1.32, .425, 1.02, WOOD); panel(m, sx * .222, -D / 2 - .018, .46, .425, .62, WOOD); [slab(m, (sx * .440, -D / 2 - .012, h), (.018, .022, .075), "#4a4a4e", .004, tex="metal") for h in (.26, .66, .92, 1.72)]; knob(m, sx * .040, -D / 2 - .018, .98)
        slab(m, (0, -D / 2 - .010, .79), (W - .06, .020, .035), shade(DWOOD, 1.1)); m.poly([(-.10, -.13), (.09, -.135), (.105, .13), (-.09, .125)], .006, "#efe6cc", pos=(.222, -D / 2 - .024, 1.42)); [m.box((.215 + .01 * (k % 2), -D / 2 - .028, 1.51 - k * .035), (.13 - .03 * (k % 3), .003, .007), "#5a4a3a") for k in range(6)]; m.box((.215, -D / 2 - .029, 1.44), (.14, .003, .005), "#a83a30", (0, 4, 0)); m.ball((.225, -D / 2 - .030, 1.535), .011, "#b8332a", sub=1)
    def food(m, z, more, D):
        """What's on the shelves of a larder, from the bottom up."""
        SACK = dye("#b59c69", "cloth")
        for x, r, h in ((-.24, .15, .34), (.10, .13, .29)): m.lathe([(r * .80, 0), (r * 1.02, h * .20), (r * 1.05, h * .45), (r * .80, h * .72), (r * .34, h * .84), (r * .46, h * .96), (r * .56, h)], SACK, 14, (x, 0, z[0]), tex="cloth"); m.ring((x, 0, z[0] + h * .845), r * .36, .011, "#7a5a34", 12, 5)
        m.lathe([(.085, 0), (.12, .06), (.13, .11), (.118, .11)], dye("#a8823f", "straw"), 14, (.31, -.05, z[0]), tex="straw"); [m.ball((.31 + .055 * cos(a), -.05 + .055 * sin(a), z[0] + .115), .038, "#f2e6d0", (1, 1, 1.25), 2, tex="flat") for a in (20, 140, 260)]; m.ball((.31, -.05, z[0] + .135), .036, "#dcb890", (1, 1, 1.2), 2, tex="flat")
        for x, c, l in ((-.31, "#a8623a", "#d8c89a"), (-.14, "#7a3a4a", "#c8584a"), (.02, "#c89a3a", "#8aa06a")): pot(m, x, 0, z[1], .070, .19, c, l)
        m.lathe([(.055, 0), (.075, .04), (.085, .14), (.060, .20), (.034, .23), (.030, .26), (.042, .275)], "#4f6a5a", 14, (.18, .02, z[1]), tex="flat"); m.cyl((.18, .02, z[1] + .285), .022, .026, .04, "#c8a070", 8); m.lathe([(.060, 0), (.072, .012), (.066, .13), (.055, .15), (.045, .155)], "#d8dfe2", 14, (.33, 0, z[1]), tex="flat"); m.ring((.402, 0, z[1] + .08), .030, .008, "#d8dfe2", 10, 4, (90, 0, 0))
        m._add([(-.22 + .125 * cos(a), .125 * sin(a), z[2] + h) for h in (0, .10) for a in range(-40, 281, 20)] + [(-.22, 0, z[2]), (-.22, 0, z[2] + .10)], [(i, i + 1, 18 + i, 17 + i) for i in range(16)] + [(34, i + 1, i) for i in range(16)] + [(35, 17 + i, 18 + i) for i in range(16)] + [(34, 0, 17, 35), (16, 34, 35, 33)], ["#e0a83a"] * 16 + ["#f0d068"] * 34, tex="flat")
        m.poly([(-.05, 0), (.06, 0), (-.05, .09)][::1], .07, "#f0d068", pos=(-.03, -.11, z[2]), rot=(0, 0, 15), tex="flat"); cushion(m, (.21, 0, z[2] + .062), (.27, .16, .125), "#c98a48", (0, 0, 8), 1.0, 20, "flat"); [m.box((.21 + k * .06, -.008 * k, z[2] + .125), (.012, .11, .010), "#e8c890", (0, 0, 20)) for k in (-1, 0, 1)]
    def larder(m, c, more):
        d = shade(c, .78); D = .46; z = case(m, .96, 1.86, D, c, 3); food(m, z, more, D); H = 1.86
        slab(m, (0, 0, H + .012), (1.02, D + .05, .036), shade(c, 1.06)); [m.ball((sx * .455, -D / 2 - .004, h), .009, IRON, (1, .5, 1), 1) for sx in (-1, 1) for h in (.12, .70, 1.28, 1.80)] if not more else None
        r = random.Random(4)      # a string of onions down one side
        for k in range(7): m.ball((-.500 - .012 * (k % 2), -.10 + .035 * (k % 2), 1.62 - k * .085), .046, ("#c87a3a", "#d8923f", "#b8683a")[k % 3], (.8, 1, .95), 2, tex="flat"); m.cyl((-.500 - .012 * (k % 2), -.10 + .035 * (k % 2), 1.655 - k * .085), .012, .004, .05, "#d8c080", 6, base=True)
        m.cyl((-.495, -.09, 1.02), .006, .006, .72, "#c8ae78", 5, base=True)
        return z
    @add
    def f_larder_1(m): larder(m, PW["normal"], 0)
    @add
    def f_larder_2(m):
        """Twice as much of everything, and a ham."""
        c = PW["oak"]; larder(m, c, 1); d = shade(c, .78); moulding(m, 0, .96, .46, d, [(.065, .022)]); t = 1.89
        m.lathe([(.07, 0), (.075, .012), (.055, .02), (.15, .075), (.165, .10), (.155, .10), (.05, .035)], "#c9b48a", 18, (-.14, -.02, t), tex="grain")
        for x, y, h, q, k in ((-.21, -.05, .11, "#c8322a", 0), (-.10, -.09, .11, "#8ab04a", 1), (-.07, .02, .115, "#c8322a", 0), (-.18, .05, .11, "#d8a83a", 1), (-.14, -.02, .175, "#b8382f", 0)): m.ball((x, y, t + h), .055, q, (1, 1, .92), 2, tex="flat"); m.cyl((x, y, t + h + .045), .005, .004, .030, "#5a3a24", 5, (8, 6, 0), base=True)
        m.lathe([(.075, 0), (.10, .05), (.095, .15), (.055, .20), (.055, .235), (.066, .245)], "#6a4a7a", 16, (.27, .02, t), tex="flat"); m.lathe([(.060, .225), (.072, .245), (.050, .262), (.004, .268)], "#e8dcc0", 14, (.27, .02, t), tex="cloth")
        m.loft([oval((.500 + o, -.06, h), a, b, 14, 2.4) for h, a, b, o in ((1.02, .012, .030, .030), (1.06, .050, .085, .045), (1.16, .062, .108, .052), (1.28, .052, .092, .046), (1.38, .030, .050, .030), (1.44, .016, .020, .016), (1.52, .018, .022, .012))], "#a8483a", tex="flat"); m.ball((.512, -.06, 1.53), .026, "#f0e6d2", (1, 1.1, .8), 1); m.cyl((.500, -.06, 1.50), .006, .006, .22, "#c8ae78", 5, base=True); m.lathe([(.006, 0), (.040, .004), (.004, .010)], "#f0dcc8", 12, (.532, -.06, 1.035), tex="flat"); m.ring((.495, -.06, 1.74), .024, .007, IRON, 10, 5, (90, 0, 0))

    # ------------------------------------------------ water and light
    @add
    def f_sink_1(m):
        """Half a barrel, and a pump that wants a word with you first."""
        c = PW["normal"]; n = 18; z1 = .56
        for i in range(n):
            a = 360 * i / n; b = a + 360 / n * .97; col = shade(c, .90 + .16 * ((i * 7) % 5) / 4)
            R = lambda h: (.36 + .030 * math.sin(h / z1 * 2.0)) ; m.loft([[Vector((cos(q) * (R(h) - w), sin(q) * (R(h) - w) * .82 - .06, h)) for q, w in ((a, 0), (b, 0), (b, .030), (a, .030))] for h in (.02, .18, .36, z1 + .012 * ((i * 5) % 3))], col, tex="grain")
        for h in (.10, .43): m.ring((0, -.06, h), .36 + .030 * math.sin(h / z1 * 2.0) + .004, .012, dye("#5c5a5e", "metal"), 28, 5, scale=(1, .82, 2.2))
        m.cyl((0, -.06, .04), .33, .33, .03, shade(c, .6), 18, scale=(1, .82, 1)); m.cyl((0, -.06, .485), .355, .355, .010, "#4f93c4", 24, scale=(1, .82, 1), tex="flat"); [m.ring((.02, -.10, .4925), r, .006, "#a8d8ea", 18, 3, scale=(1, .82, .4), tex="flat") for r in (.05, .11)]
        I = dye("#4a4f58", "metal"); slab(m, (0, .325, .52), (.22, .045, 1.04), shade(c, .85)); m.lathe([(.075, .50), (.080, .52), (.050, .56), (.046, .98), (.062, 1.02), (.070, 1.05), (.064, 1.10), (.030, 1.15), (.014, 1.17), (.022, 1.20), (.004, 1.23)], I, 16, (0, .27, 0)); [m.ring((0, .27, h), .050, .010, I, 16, 5) for h in (.66, .90)]
        m.loft(tube(bend([(0, .24, .82), (0, .10, .865), (0, -.02, .835), (0, -.055, .755)], 3), [.032, .030, .028, .027, .026, .026, .026, .027, .029, .033], 12), I, tex="metal"); m.lathe([(.012, 0), (.010, -.10), (.016, -.24)][::-1], "#a8d8ea", 8, (0, -.057, .74), tex="flat")
        m.loft(tube(bend([(.02, .27, 1.10), (.09, .27, 1.17), (.22, .27, 1.10), (.32, .27, .84), (.35, .27, .66)], 3), [(.016, .014)] * 13, 8), I, tex="metal"); m.lathe([(.012, -.055), (.024, -.045), (.020, 0), (.024, .045), (.012, .055)], "#8a4a34", 10, (.352, .27, .64), (0, -8, 0), tex="grain"); m.ball((.035, .27, 1.11), .024, BRASS, sub=2)
    @add
    def f_sink_2(m):
        """A stone trough on two stone feet, a brass tap, and one plate that's drying."""
        c = dye("#a8a49c", "rock"); w = dye("#e6e2d6", "ashlar"); D = .62
        for x in (-.33, .33): slab(m, (x, .02, .25), (.20, .50, .50), c, .020, tex="rock"); slab(m, (x, .02, .03), (.25, .56, .06), shade(c, .85), .014, tex="rock")
        slab(m, (0, .02, .22), (.50, .46, .035), shade(DWOOD, 1.0)); m.lathe([(.10, 0), (.115, .02), (.118, .15), (.124, .16), (.108, .16)], dye("#8d9aa4", "metal"), 16, (-.08, -.02, .238)); m.ring((-.08, -.02, .39), .116, .006, IRON, 18, 4, (60, 0, 0))
        out = lambda h, e: [Vector((p.x, p.y + .02, h)) for p in oval((0, 0, 0), .48 - e, D / 2 - e, 32, 9)]; m.loft([out(.50, .012), out(.52, 0), out(.78, 0), out(.80, .010), out(.802, .045), out(.79, .058), out(.60, .070), out(.585, .12)], [shade(w, .92), w, w, shade(w, 1.08), shade(w, 1.05), shade(w, .85), shade(w, .75)], tex="flat", caps=(True, True))
        m.loft([out(.715, .066), out(.720, .066)], "#4f93c4", tex="flat"); m.box((.10, -.02, .7225), (.12, .012, .003), "#b8e0ee", (0, 0, 20), tex="flat"); m.box((-.02, .07, .7225), (.08, .010, .003), "#b8e0ee", (0, 0, 14), tex="flat")
        slab(m, (0, .325, .98), (.96, .030, .36), dye("#d8d2c0", "flat"), .008, tex="flat"); [m.box((x, .308, .98 + dz), (.150, .006, .150), ("#4a7f9a" if (i + k) % 2 else "#efe9da"), tex="flat") for i, x in enumerate((-.39, -.235, -.08, .08, .235, .39)) for k, dz in enumerate((-.082, .082))]
        m.lathe([(.034, 0), (.036, .010), (.018, .016), (.018, .05)], BRASS, 14, (0, .305, .95), (90, 0, 0)); m.loft(tube(bend([(0, .27, .95), (0, .20, 1.04), (0, .08, 1.05), (0, .035, .95), (0, .03, .89)], 3), [.016, .016, .015, .015, .015, .015, .015, .015, .015, .015, .015, .016, .020], 12), BRASS, tex="metal"); m.cyl((0, .245, 1.00), .010, .010, .05, BRASS, 8, base=True); [m.loft(tube([(0, .245, 1.045), (.048 * cos(a), .245 + .048 * sin(a), 1.05)], [.008, .011], 6), BRASS, tex="metal") for a in (0, 90, 180, 270)]
        m.lathe([(.05, 0), (.10, .008), (.125, .022), (.112, .018), (.06, .008)], "#efe6d2", 24, (.30, .265, .925), (72, 0, 0), tex="flat"); m.ring((.30, .252, .930), .095, .004, "#4a7f9a", 24, 3, (72, 0, 0)); slab(m, (-.33, -.20, .818), (.095, .060, .030), "#e8b8c0", .012, (0, 0, 14), tex="flat")
        sheet(m, [[(.22 + .05 * i, -.305 - .010 * (i % 2), .52 + .02 * math.sin(i)) for i in range(5)], [(.22 + .05 * i, -.308 - .008 * (i % 2), .68) for i in range(5)], [(.22 + .05 * i, -.306, .802) for i in range(5)], [(.22 + .05 * i, -.24, .812) for i in range(5)]], "#f0e6d2", lambda k, i: "#c8584a" if i == 0 or (k == 0 and i == 3) else "#f0e6d2")
    def lamp(m, c, d, ribs, gems):
        for k in range(3):
            a = 90 + 120 * k; at = lambda r, h: (cos(a) * r, sin(a) * r, h); m.loft(tube(bend([at(.03, .20), at(.10, .15), at(.17, .055), at(.25, .030), at(.285, .070), at(.255, .100), at(.235, .078)], 3), [.020, .020, .019, .019, .018, .018, .018, .017, .016, .015, .014, .013, .012, .011, .010, .009, .008, .007, .006], 9), c, tex="metal"); m.ball(at(.262, .026), .024, d, sub=2)
        m.lathe([(.018, .14), (.036, .18), (.044, .21), (.024, .25), (.018, .30), (.017, .56), (.030, .585), (.040, .61), (.030, .635), (.017, .66), (.016, .98), (.026, 1.00), (.050, 1.03), (.030, 1.06), (.024, 1.09)], c, 16, tex="metal")
        for q in range(2): m.loft(tube([(cos(a * 28 + q * 180) * .021, sin(a * 28 + q * 180) * .021, .30 + .0098 * a) for a in range(27)], [.0065] * 27, 5, side=(0, 0, 1)), d, tex="metal")
        m.lathe([(.024, 1.08), (.095, 1.12), (.120, 1.165), (.110, 1.20), (.060, 1.215), (.040, 1.225)], c, 20, tex="metal"); m.ring((0, 0, 1.165), .120, .010, d, 24, 6); m.lathe([(.040, 1.215), (.052, 1.225), (.052, 1.245), (.030, 1.250)], d, 16, tex="metal")
        for i in range(gems): a = 360 * i / gems; m.ball((cos(a) * .124, sin(a) * .124, 1.165), .020, "#d0233a", (1, 1, 1.2), 2, tex="flat")
        m.flame((0, 0, 1.245), .044, .20); m.lathe([(.014, 1.24), (.012, 1.275)], "#3a2a20", 8, tex="flat")
        for i in range(ribs): a = 360 * i / ribs + 30; m.loft(tube(bend([(cos(a) * r, sin(a) * r, h) for r, h in ((.100, 1.20), (.128, 1.30), (.118, 1.44), (.062, 1.54), (.030, 1.56))], 3), [.0075] * 13, 6), d, tex="metal")
        m.lathe([(.020, 1.545), (.066, 1.555), (.072, 1.570), (.044, 1.590), (.026, 1.625), (.012, 1.650), (.018, 1.668), (.004, 1.69)], c, 16, tex="metal")
        return 1.69
    @add
    def f_lamp_1(m): t = lamp(m, dye("#8d969e", "metal"), dye("#c3ccd2", "metal"), 4, 0); m.ring((0, 0, t + .035), .036, .008, dye("#c3ccd2", "metal"), 16, 6, (90, 0, 0))
    @add
    def f_lamp_2(m):
        t = lamp(m, GOLD, dye("#ffe07a", "metal"), 6, 6)
        for k in range(8): a = k * 45; m.loft([[Vector((r * cos(a + q), 0, t + .075 + r * sin(a + q))) + Vector((0, y, 0)) for r, q, y in ((.030, -20, -.007), (.030, 20, -.007), (.030, 20, .007), (.030, -20, .007))], [Vector(((.082 if k % 2 == 0 else .060) * cos(a), y, t + .075 + (.082 if k % 2 == 0 else .060) * sin(a))) for y in (-.001, -.001, .001, .001)]], GOLD, tex="metal")
        m.ball((0, 0, t + .075), .036, "#fff0b0", (1, .6, 1), 2, lit=True); m.cyl((0, 0, t - .01), .006, .006, .06, GOLD, 6, base=True)

    # ------------------------------------------------ out of doors
    @add
    def bench(m):
        """Where people sit to watch other people. It leans back, as they do."""
        c, d = WOOD, DWOOD; back = lambda h: .185 + (h - .44) * .24
        for x in (-.62, .62):
            m.loft(tube(bend([(x, -.235, 0), (x, -.205, .20), (x, -.195, .42)], 3), [(.038, .032), (.034, .030), (.032, .028), (.031, .028), (.031, .028), (.032, .029), (.036, .030)], 8, 4), d, tex="grain"); m.loft(tube(bend([(x, .275, 0), (x, .205, .22), (x, .190, .44), (x, back(.70), .70), (x, back(.98), .98)], 3), [(.038, .032)] * 4 + [(.033, .029)] * 5 + [(.030, .027)] * 4, 8, 4), d, tex="grain")
            slab(m, (x, -.005, .405), (.052, .46, .060), d); slab(m, (x, .02, .165), (.040, .40, .040), d); m.loft(tube(bend([(x, back(.66) - .01, .665), (x, .06, .655), (x, -.12, .650), (x, -.255, .625)], 3), [(.036, .017)] * 10, 8, 3), c, tex="grain"); m.lathe([(.016, .42), (.022, .47), (.014, .55), (.020, .63)], d, 9, (x, -.205, 0), tex="grain")
        slab(m, (0, .02, .165), (1.20, .036, .040), d)
        for k in range(4): y = -.205 + .118 * k; slab(m, (0, y, .430 - .006 * k), (1.52 - .02 * (k % 2), .104, .032), shade(c, .95 + .05 * ((k * 3) % 4)), .010); [m.ball((x, y, .448 - .006 * k), .009, IRON, (1, 1, .5), 1) for x in (-.62, .62)]
        for h, w, k in ((.62, .090, 0), (.755, .090, 1)): slab(m, (0, back(h) - .034, h), (1.46, .026, w), shade(c, 1.0 + .06 * k), .010, (-13.5, 0, 0))
        m.loft([[Vector((x, back(.90) - .034 + dy + (dz if dz > 0 else 0) * .24, .855 + dz + (.055 * math.cos(x / .73 * math.pi / 2) if dz > 0 else 0))) for dy, dz in ((-.014, 0), (.014, 0), (.014, .085), (-.014, .085))] for x in [-.73 + .146 * k for k in range(11)]], c, tex="grain")
