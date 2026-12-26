"""What people build for their own houses, and the cupboards and shelves in everybody else's. Everything faces -y."""

def props(P, g):
    import math, random
    from mathutils import Vector
    from blender_lib import dye, oval, tube, bend
    WOOD, DWOOD, STONE, IRON, shade, PW = g["WOOD"], g["DWOOD"], g["STONE"], g["IRON"], g["shade"], g["PW"]
    sin = lambda a: math.sin(math.radians(a)); cos = lambda a: math.cos(math.radians(a))
    BRASS = dye("#d8b040", "metal"); GOLD = dye("#f0c23a", "metal"); STEEL = dye("#a9b2ba", "metal"); LINEN = dye("#f4ecd8", "cloth")
    BOOKS = ["#8a2f2f", "#2f5a8a", "#3f7a3a", "#a8843a", "#5a3a7a", "#8a5a34", "#2f6a68", "#b0563a", "#4a4a5a", "#c9b48a"]
    def add(f, name=None):
        def made(m): m.share = True; m.jit = 0; f(m)
        P[name or f.__name__] = made; return f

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
    def bookshelf(m, seed):
        """The ones in other people's houses."""
        z = case(m, 1.0, 1.90, .36, WOOD, 3, .07, shade(DWOOD, .8)); [row(m, -.42, .42, -.01, z[k], .43, .25, seed + k * 7, .96) for k in range(3)]; moulding(m, 1.885, 1.0, .36, DWOOD, [(.025, .012), (.030, .028)]); moulding(m, 0, 1.0, .36, DWOOD, [(.055, .018)])
    for n_, q_ in (("", 52), ("_b", 113), ("_c", 151), ("_d", 206)): add(lambda m, q=q_: bookshelf(m, q), "bookshelf" + n_)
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
            a = 90 + 120 * k; at = lambda r, h: (cos(a) * r, sin(a) * r, h); m.loft(tube(bend([at(.03, .20), at(.10, .15), at(.17, .055), at(.25, .030), at(.285, .070), at(.255, .100), at(.235, .078)], 3), [.026, .026, .025, .025, .024, .024, .023, .022, .021, .020, .019, .018, .017, .016, .015, .013, .012, .010, .008], 9), c, tex="metal"); m.ball(at(.262, .026), .024, d, sub=2)
        m.lathe([(.018, .14), (.036, .18), (.050, .21), (.032, .25), (.025, .30), (.024, .56), (.038, .585), (.050, .61), (.038, .635), (.024, .66), (.023, .98), (.032, 1.00), (.050, 1.03), (.030, 1.06), (.024, 1.09)], c, 16, tex="metal")
        for q in range(2): m.loft(tube([(cos(a * 28 + q * 180) * .028, sin(a * 28 + q * 180) * .028, .30 + .0098 * a) for a in range(27)], [.0085] * 27, 5, side=(0, 0, 1)), d, tex="metal")
        m.lathe([(.024, 1.08), (.095, 1.12), (.120, 1.165), (.110, 1.20), (.060, 1.215), (.040, 1.225)], c, 20, tex="metal"); m.ring((0, 0, 1.165), .120, .010, d, 24, 6); m.lathe([(.040, 1.215), (.052, 1.225), (.052, 1.245), (.030, 1.250)], d, 16, tex="metal")
        for i in range(gems): a = 360 * i / gems; m.ball((cos(a) * .124, sin(a) * .124, 1.165), .020, "#d0233a", (1, 1, 1.2), 2, tex="flat")
        m.flame((0, 0, 1.245), .058, .23); m.lathe([(.014, 1.24), (.012, 1.275)], "#3a2a20", 8, tex="flat")
        for i in range(ribs): a = 360 * i / ribs + 30; m.loft(tube(bend([(cos(a) * r, sin(a) * r, h) for r, h in ((.100, 1.20), (.128, 1.30), (.118, 1.44), (.062, 1.54), (.030, 1.56))], 3), [.0115] * 13, 6), d, tex="metal")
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

    # ------------------------------------------------ fires to cook on
    FE = dye("#3f434a", "metal"); FEL = dye("#5b616b", "metal"); CLAY = dye("#b8683f", "plaster"); BRICKS = ["#a8543c", "#b8624a", "#98493a", "#b0583a", "#c07050"]
    def stone(m, c, s, col, seed, rough=.10):
        """One stone out of a wall: a block with its corners knocked off."""
        r = random.Random(seed); x, y, z = (v / 2 for v in s); b = min(x, y, z) * .32; j = lambda: 1 + r.uniform(-rough, rough) * .5
        m.loft([[Vector((c[0] + sx * (x - i) * j(), c[1] + sy * (y - i) * j(), c[2] + h * j())) for sx, sy in ((-1, -.6), (-.6, -1), (.6, -1), (1, -.6), (1, .6), (.6, 1), (-.6, 1), (-1, .6))] for h, i in ((-z, b), (-z + b, 0), (z - b, 0), (z, b))], shade(col, r.uniform(.86, 1.12)), tex="rock")
    def logs(m, y, z, n=3, l=.42):
        for k in range(n): a = (-14, 11, -4)[k % 3]; zz = z + (.085 if k == 2 else 0); m.cyl((0, y + (.07, -.07, 0)[k % 3], zz + .045), .045, .040, l, dye("#6a4e36", "bark"), 9, (0, 90, a)); [m.cyl((sx * l * .502 * cos(a), y + (.07, -.07, 0)[k % 3] + sx * l * .502 * sin(a), zz + .045), .036, .036, .004, "#d0a870", 9, (0, 90, a)) for sx in (-1, 1)]
    def kettle(m, x, y, z, k, col):
        m.lathe([(.055 * k, 0), (.10 * k, .012 * k), (.108 * k, .05 * k), (.085 * k, .10 * k), (.045 * k, .12 * k), (.045 * k, .128 * k), (.012 * k, .140 * k), (.010 * k, .150 * k), (.018 * k, .163 * k), (.004 * k, .172 * k)], col, 18, (x, y, z), tex="metal")
        m.loft(tube(bend([(x - .09 * k, y, z + .05 * k), (x - .145 * k, y, z + .075 * k), (x - .175 * k, y, z + .125 * k)], 3), [.020 * k, .019 * k, .017 * k, .015 * k, .013 * k, .012 * k, .012 * k], 9), col, tex="metal"); m.loft(tube(bend([(x - .06 * k, y, z + .11 * k), (x - .05 * k, y, z + .20 * k), (x + .05 * k, y, z + .20 * k), (x + .06 * k, y, z + .11 * k)], 3), [.008 * k] * 10, 7), shade(col, .7), tex="metal")
    def pan(m, x, y, z, r, h, col): m.lathe([(r * .86, 0), (r, h * .12), (r * 1.02, h), (r * .94, h), (r * .92, h * .82), (.004, h * .82)], [col] * 4 + ["#c8743a"], 20, (x, y, z), tex="metal"); [m.loft(tube([(x + sx * r * .98, y - r * .3, z + h * .72), (x + sx * r * 1.28, y - r * .22, z + h * .80), (x + sx * r * 1.28, y + r * .22, z + h * .80), (x + sx * r * .98, y + r * .3, z + h * .72)], [.008] * 4, 6, side=(0, 0, 1)), shade(col, .75), tex="metal") for sx in (-1, 1)]
    def cooker(m, fine):
        """A cast-iron range: a fire on one side, an oven on the other, and a rail to hang a cloth on."""
        c, l = FE, FEL; trim = BRASS if fine else l
        for x in (-.40, .40): [m.lathe([(.030, 0), (.042, .015), (.026, .05), (.030, .085), (.044, .12)], l, 12, (x, y, 0), tex="metal") for y in (-.28, .28)]
        slab(m, (0, 0, .52), (.95, .72, .82), c, .022, tex="metal"); slab(m, (0, -.01, .965), (1.02, .80, .070), l, .018, tex="metal"); slab(m, (0, 0, .135), (.98, .76, .035), l, .010, tex="metal")
        y = -.362
        for x, w in ((-.225, .40), (.225, .40)): m.loft([[Vector((x + sx * (w / 2 - i), y - d, .52 + sz * (.27 - i))) for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for d, i in ((0, 0), (.022, .004), (.030, .022), (.022, .050), (.022, .060))][::-1], l, tex="metal"); [m.cyl((x - w / 2 * (1 if x < 0 else -1), y - .018, h), .013, .013, .07, trim, 8, base=False) for h in (.36, .68)]
        slab(m, (-.225, y - .026, .41), (.27, .016, .22), "#1c1412", .004, tex="flat"); m.box((-.225, y - .032, .385), (.23, .010, .15), "#ff7a1e", lit=True); m.box((-.225, y - .035, .355), (.17, .008, .07), "#ffc44a", lit=True); [m.cyl((-.325 + .05 * k, y - .044, .41), .0085, .0085, .22, l, 7) for k in range(5)]; m.cyl((-.225, y - .046, .52), .0085, .0085, .25, l, 7, (0, 90, 0)); m.cyl((-.225, y - .046, .30), .0085, .0085, .25, l, 7, (0, 90, 0))
        for x in (-.075, .075): m.loft(tube([(x, y - .02, .60), (x, y - .055, .61), (x, y - .055, .70), (x, y - .02, .71)], [.008] * 4, 7, side=(1, 0, 0)), trim, tex="metal")
        m.lathe([(.075, 0), (.072, .010), (.020, .014)], trim, 20, (.225, y - .030, .56), (90, 0, 0)); m.lathe([(.058, 0), (.004, .003)], "#efe6d2", 20, (.225, y - .042, .56), (90, 0, 0), tex="flat"); m.box((.232, y - .047, .575), (.007, .003, .045), "#a83a30", (0, 25, 0)); slab(m, (.225, y - .030, .33), (.18, .012, .035), trim, .005, tex="metal")
        for x, yy, r in ((-.24, -.10, .165), (.16, -.12, .135), (-.10, .20, .10)): [m.ring((x, yy, 1.001), r * q, .008, c, 22, 4) for q in (1.0, .62)]; m.cyl((x, yy, 1.000), r * .28, r * .28, .008, c, 14)
        m.loft(tube([(-.46, y - .02, .895), (-.46, y - .095, .895), (.46, y - .095, .895), (.46, y - .02, .895)], [.012] * 4, 9, side=(0, 0, 1)), trim, tex="metal"); [m.ball((sx * .46, y - .095, .895), .018, trim, sub=2) for sx in (-1, 1)]
        cl = ("#efe9da", "#4a7f9a") if fine else ("#efe9da", "#c8584a"); sheet(m, [[(.20 + .045 * i, y - .112 - .006 * (i % 2), h + .012 * math.sin(i * 1.7) * (h < .7)) for i in range(5)] for h in (.62, .72, .82, .905)] + [[(.20 + .045 * i, y - .082, .905) for i in range(5)], [(.20 + .045 * i, y - .078, .80) for i in range(5)]], None, lambda k, i: cl[1] if k == 0 or i == 3 else cl[0])
        m.lathe([(.120, 1.00), (.120, 1.03), (.092, 1.05), (.088, 1.40), (.100, 1.41), (.100, 1.45), (.088, 1.46), (.085, 1.86), (.104, 1.88), (.104, 1.94), (.084, 1.95), (.082, 2.36)], c, 18, (.27, .22, 0), tex="metal"); m.cyl((.27, .125, 1.24), .010, .010, .05, trim, 8, (90, 0, 0)); m.ball((.27, .095, 1.24), .020, trim, sub=2)
        kettle(m, -.24, -.10, 1.008, 1.25, dye("#b8703a", "metal") if not fine else dye("#c9d2d8", "metal"))
        if fine: pan(m, .16, -.12, 1.008, .12, .12, dye("#b87440", "metal")); slab(m, (0, .345, 1.18), (1.0, .030, .36), "#e8e2d2", .006, tex="flat"); [m.box((-.42 + .12 * i, .327, 1.09 + .12 * k), (.108, .006, .108), "#4a7f9a" if (i + k) % 2 else "#f4eedf", tex="flat") for i in range(8) for k in range(3) if not (i in (5, 6))]; slab(m, (0, .30, 1.385), (1.04, .13, .030), l, .010, tex="metal"); [pot(m, x, .30, 1.40, .042, .11, q) for x, q in ((-.40, "#c8584a"), (-.29, "#e0b84a"), (-.18, "#6a9a6a"))]
    add(lambda m: cooker(m, False), "range")
    @add
    def f_stove_3(m): cooker(m, True)
    @add
    def f_stove_1(m):
        """A ring of stones and a pot on a chain. People have cooked on worse."""
        r = random.Random(8); m.lathe([(.46, 0), (.44, .05), (.36, .07), (.004, .08)], dye("#4a4038", "dirt"), 24, tex="dirt")
        for k in range(12): a = 30 * k + r.uniform(-5, 5); stone(m, (.40 * cos(a), .40 * sin(a), .10), (.19, .19, .20 + .05 * r.random()), "#9a958c", k, .3)
        for k in range(12): a = 30 * k + 15 + r.uniform(-5, 5); stone(m, (.385 * cos(a), .385 * sin(a), .245), (.18, .18, .11), "#aaa59b", k + 40, .3)
        [m.ball((r.uniform(-.24, .24), r.uniform(-.24, .24), .10), r.uniform(.03, .06), r.choice(["#2a2422", "#3a302a", "#ff8a2a", "#d85a1a"]), (1, 1, .7), 1, .15, tex="flat") for k in range(22)]
        for k in range(5): a = 72 * k + 12; m.cyl((.20 * cos(a), .20 * sin(a), .13), .038, .030, .40, dye("#5a4230", "bark"), 8, (0, -58, a), base=True)
        m.flame((0, 0, .14), .17, .46); m.flame((.11, -.06, .14), .08, .28, 2); m.flame((-.10, .05, .14), .08, .30, 4)
        for k in range(3): a = 90 + 120 * k; m.loft(tube([(.47 * cos(a), .47 * sin(a), 0), (.05 * cos(a), .05 * sin(a), 1.30), (-.04 * cos(a), -.04 * sin(a), 1.42)], [.020, .017, .013], 8), FE, tex="metal")
        m.ring((0, 0, 1.29), .050, .012, FEL, 14, 6); [m.ring((0, 0, 1.24 - .045 * k), .020, .0065, FEL, 10, 5, (90, 0, 90 * (k % 2))) for k in range(8)]
        m.loft(tube(bend([(-.185, 0, .70), (-.13, 0, .86), (0, 0, .90), (.13, 0, .86), (.185, 0, .70)], 3), [.009] * 13, 7), FEL, tex="metal"); m.lathe([(.05, .42), (.145, .45), (.195, .53), (.195, .60), (.160, .67), (.180, .70), (.180, .715), (.150, .70), (.140, .665), (.004, .66)], [FE] * 7 + ["#8a5a2a", "#c87a3a"], 22, tex="metal"); [m.ball((x, y, .667), .022, c, (1, 1, .5), 1, tex="flat") for x, y, c in ((.05, -.04, "#e8892a"), (-.06, .02, "#d8c060"), (.0, .07, "#e8892a"), (-.03, -.08, "#6a9a4a"))]
    @add
    def f_stove_2(m):
        """Clay, put on by hand. The bread comes out tasting of it, in a good way."""
        r = random.Random(3)
        for q in range(3):
            for x in (-.40, .40): stone(m, (x, 0, .085 + .15 * q), (.20, .84, .15), "#a49e94", q * 2 + (x > 0) + 60, .12)
            stone(m, (0, .33, .085 + .15 * q), (.62, .18, .15), "#8f8a82", q + 70, .12)
        slab(m, (0, 0, .50), (1.0, .90, .09), dye("#b3ada2", "rock"), .025, tex="rock")
        for i in range(7): m.cyl((-.24 + .08 * (i % 5) + (.04 if i > 4 else 0), -.12, .05 + (.075 if i > 4 else 0)), .038, .036, .52, dye("#7a5c40", "bark"), 8, (90, 0, 0)); m.cyl((-.24 + .08 * (i % 5) + (.04 if i > 4 else 0), -.383, .05 + (.075 if i > 4 else 0)), .030, .030, .004, "#dcb884", 8, (90, 0, 0))
        dome = [(.47, .54), (.48, .62), (.455, .74), (.39, .86), (.29, .955), (.17, 1.01), (.10, 1.03)]; m.loft([[Vector((p.x * (1 + .012 * math.sin(i * 2.7 + h * 11)), p.y * .90 + .04 + (0 if p.y > 0 else .03 * (h < .9)), h)) for i, p in enumerate(oval((0, 0, 0), q, q, 26))] for q, h in dome], CLAY, tex="plaster")
        for k in range(9): a = 180 * k / 8; stone(m, (.215 * cos(a), -.375, .575 + .235 * sin(a)), (.085, .12, .085), BRICKS[k % 5], k + 90, .08)
        m.poly([(.180 * cos(a), .555 + .215 * sin(a)) for a in range(0, 181, 20)][::1], .03, "#1c100c", pos=(0, -.405, 0), tex="flat"); m.poly([(.13 * cos(a), .56 + .11 * sin(a)) for a in range(0, 181, 30)], .01, "#ff7a1e", pos=(0, -.424, 0), tex="flat"); m.poly([(.075 * cos(a), .56 + .065 * sin(a)) for a in range(0, 181, 30)], .01, "#ffc84a", pos=(0, -.430, 0), tex="flat"); slab(m, (0, -.455, .545), (.44, .13, .030), dye("#9a948a", "rock"), .008, tex="rock")
        m.lathe([(.13, .92), (.105, 1.02), (.092, 1.30), (.12, 1.32), (.12, 1.37), (.085, 1.385), (.088, 1.44), (.066, 1.44)], CLAY, 16, (.0, .20, 0), tex="plaster"); [m.ball((.44 * cos(a) * k, .40 * sin(a) + .03, h), .022, "#c98a6a", (1, .5, 1), 1, tex="flat") for a, h, k in ((-35, .72, 1), (-25, .66, 1.04), (-150, .70, 1), (-160, .64, 1.03))]
        m.loft(tube([(.47, -.42, .02), (.44, -.36, .70), (.43, -.33, 1.02)], [.016, .015, .015], 8), WOOD, tex="grain"); slab(m, (.428, -.322, 1.10), (.15, .018, .22), shade(WOOD, 1.1), .008, (12, 4, 0)); [m.ball((x, -.44, .60), .052, "#c98a48", (1.25, .9, .7), 2, tex="flat") for x in (-.33,)]; m.ball((-.40, -.36, .59), .050, "#b87838", (1, 1.2, .7), 2, tex="flat")
    def hearth(m, bricks, col, mantel):
        """A fireplace, a stone or a brick at a time."""
        r = random.Random(12); n = 0
        def lay(x0, x1, y0, y1, z0, z1, h, w):
            nonlocal n; z = z0; k = 0
            while z < z1 - .02:
                x = x0; hh = min(h * (1 if bricks else r.uniform(.8, 1.2)), z1 - z)
                if z1 - z - hh < h * .4: hh = z1 - z
                while x < x1 - .01:
                    ww = w * (1 if bricks else r.uniform(.75, 1.3)); ww = ww * .5 if k % 2 and x == x0 else ww; ww = x1 - x if x1 - x - ww < w * .35 else ww; n += 1
                    stone(m, (x + ww / 2, (y0 + y1) / 2 + r.uniform(-.006, .006), z + hh / 2), (ww - .006, y1 - y0, hh - .006), BRICKS[n * 7 % 5] if bricks else col, n, .05 if bricks else .14); x += ww
                z += hh; k += 1
        H, W = (.095, .20) if bricks else (.17, .27); slab(m, (0, .02, .035), (1.0, .78, .07), dye("#8d877d", "rock"), .018, tex="rock")
        for x in (-1, 1): lay(min(x * .52, x * .28), max(x * .52, x * .28), -.18, .42, .07, .92, H, W)
        slab(m, (0, .39, .60), (.62, .06, 1.10), "#2a211d", .004, tex="flat"); [m.box((x * .275, .10, .50), (.02, .56, .86), "#352a25", tex="flat") for x in (-1, 1)]
        for k in range(7): u = abs(k - 3); stone(m, (.150 * (k - 3), .10 + (.012 if k != 3 else -.012), 1.018 + .010 * (3 - u)), (.142, .58, .205 + .010 * (3 - u) + (.03 if k == 3 else 0)), BRICKS[k * 3 % 5] if bricks else shade(col, 1.04), k + 200, .07)
        lay(-.52, .52, .0, .42, 1.12, 1.20, .08, .26 if not bricks else .2)
        z = 1.20
        if mantel: slab(m, (0, .06, z + .055), (1.12, .72, .11), dye("#7a5434", "grain"), .020); z += .11
        else: z = moulding(m, z, 1.02, .62, dye("#e8e2d4", "rock"), [(.035, .010), (.045, .040), (.035, .065)], .36)
        steps = ((.36, .0), (.33, .22), (.30, .44), (.275, .66)); [lay(-w, w, .06 + .015 * i, .42, z + h, z + h + .22, H if bricks else .11, W) for i, (w, h) in enumerate(steps)]
        logs(m, .12, .10, 3, .40); [m.loft(tube(bend([(sx * .19, -.12, .07), (sx * .19, -.13, .16), (sx * .19, -.13, .27)], 2), [.016, .014, .013, .012, .011][:5], 8), FE, tex="metal") for sx in (-1, 1)]; [m.ball((sx * .19, -.13, .295), .026, BRASS, sub=2) for sx in (-1, 1)]; [m.cyl((sx * .19, .04, .10), .011, .011, .34, FE, 7, (90, 0, 0)) for sx in (-1, 1)]
        [m.ball((r.uniform(-.2, .2), r.uniform(.0, .24), .085), r.uniform(.02, .04), r.choice(["#ff8a2a", "#d85a1a", "#3a2a24"]), (1, 1, .6), 1, .1, tex="flat") for k in range(14)]
        m.flame((0, .12, .16), .16, .52); m.flame((.11, .08, .16), .08, .32, 2); m.flame((-.11, .13, .16), .08, .36, 5)
        return z
    def candle(m, x, y, z, r, h, lit=True, drip=0):
        m.lathe([(r * 1.02, 0), (r, h * .5), (r * .98, h), (r * .72, h * .985), (.003, h * .97)], "#f3ead0", 12, (x, y, z), tex="flat"); m.cyl((x, y, z + h * .97), .004, .003, .022, "#2a2018", 5, base=True)
        for k in range(drip): a = 97 * k + 200; m.ball((x + cos(a) * r, y + sin(a) * r, z + h * (.80 - .13 * k)), r * .32, "#f8f0da", (1, 1, 2.6), 1, tex="flat")
        if lit: m.lathe([(.002, 0), (.011, .014), (.013, .026), (.006, .046), (.001, .066)], "#ffc83a", 8, (x, y, z + h + .006), tex="flat", scale=(1, 1, 1))
    @add
    def f_fireplace_1(m):
        """Every stone of it was carried in, and there's a sock drying."""
        z = hearth(m, False, "#a09a90", True); candle(m, -.44, -.10, z, .030, .15, True, 2); m.lathe([(.045, 0), (.050, .008), (.012, .012)], BRASS, 14, (-.44, -.10, z)); m.lathe([(.036, 0), (.042, .010), (.040, .085), (.034, .070)], "#6a8a9a", 14, (.40, -.12, z), tex="flat"); m.ring((.448, -.12, z + .045), .022, .007, "#6a8a9a", 10, 4, (90, 0, 0)); m.box((.16, -.10, z + .02), (.15, .11, .035), "#8a3a34", (0, 0, 12)); m.box((.16, -.10, z + .02), (.142, .112, .022), "#efe6cc", (0, 0, 12))
        m.loft([oval((-.20 + o, -.325 + q, h), a, b, 12) for h, a, b, o, q in ((z - .02, .036, .020, 0, 0), (z - .14, .036, .024, 0, -.004), (z - .20, .040, .034, .010, -.010), (z - .235, .034, .040, .030, -.012), (z - .245, .020, .026, .055, -.012))], ["#c8584a", "#f0e4c8", "#c8584a", "#f0e4c8"], tex="cloth"); m.cyl((-.20, -.315, z - .01), .005, .005, .06, IRON, 6, (60, 0, 0))
    @add
    def f_fireplace_2(m):
        """Brick, with a marble shelf, and a picture of somebody who didn't pay for it."""
        z = hearth(m, True, None, False)
        for sx in (-1, 1): m.lathe([(.055, 0), (.060, .012), (.022, .026), (.016, .08), (.026, .095), (.014, .115), (.030, .130), (.022, .135)], GOLD, 16, (sx * .43, .0, z)); candle(m, sx * .43, .0, z + .132, .020, .13, True, 1)
        slab(m, (0, .035, z + .36), (.40, .030, .50), GOLD, .010, tex="metal"); m.box((0, .018, z + .36), (.31, .006, .41), "#2f4a44", tex="flat"); m.loft([oval((0, .014 - .002 * k, z + h), a, .010, 14) for k, (h, a) in enumerate(((.17, .13), (.24, .125), (.30, .07), (.33, .035)))], "#7a3a5a", tex="flat"); m.ball((0, .010, z + .405), .060, "#e0b088", (.85, .3, 1.1), 2, tex="flat"); m.ball((0, .014, z + .445), .066, "#d8d2c8", (1, .28, .7), 2, tex="flat"); [m.ball((x, -.006, z + .412), .007, "#2a1a14", (1, .5, 1), 1) for x in (-.020, .020)]; m.box((0, -.007, z + .378), (.026, .003, .005), "#8a3a34")

    # ------------------------------------------------ tools, and somewhere to use them
    @add
    def anvil(m):
        """On its stump, with the hammer where the last person left it."""
        BARK = dye("#6b5038", "bark"); r = random.Random(2); m.loft([[Vector((p.x * (1 + .05 * math.sin(i * 1.9)), p.y * (1 + .05 * math.cos(i * 2.3)), h)) for i, p in enumerate(oval((0, 0, 0), .33 + e, .27 + e, 18))] for h, e in ((0, .035), (.05, .010), (.27, 0), (.285, -.012))], BARK, tex="bark"); m.cyl((0, 0, .286), .30, .30, .006, "#c89c62", 18, scale=(1.05, .84, 1), tex="grain"); [m.ring((0, 0, .290), q, .004, "#a87c48", 18, 3, scale=(1.05, .84, .5), tex="flat") for q in (.24, .17, .10)]
        m.ring((0, 0, .215), .335, .016, FE, 24, 5, scale=(1, .83, 1.6))
        c = dye("#6f7680", "metal"); l = dye("#a9b2ba", "metal"); box = lambda x, y, z, e=.012: [Vector((sx * (x - i), sy * (y - j), z)) for sx, sy, i, j in ((-1, -1, e, 0), (1, -1, e, 0), (1, -1, 0, e), (1, 1, 0, e), (1, 1, e, 0), (-1, 1, e, 0), (-1, 1, 0, e), (-1, -1, 0, e))]
        m.loft([box(x, y, z) for x, y, z in ((.215, .150, .290), (.215, .150, .325), (.165, .115, .360), (.105, .082, .415), (.095, .078, .460), (.130, .095, .510), (.225, .118, .545), (.290, .128, .570), (.290, .128, .665))], c, tex="metal"); slab(m, (.03, 0, .682), (.64, .262, .034), l, .008, tex="metal")
        m.loft([oval((x, 0, z), a, b, 14, 2.3, (0, 90, 0)) for x, z, a, b in ((-.26, .610, .075, .110), (-.34, .614, .078, .105), (-.44, .632, .062, .082), (-.54, .656, .042, .056), (-.63, .678, .022, .030), (-.69, .690, .006, .008))], c, tex="metal"); m.box((-.275, 0, .660), (.07, .19, .030), c)
        m.loft([box(x, y, z) for x, y, z in ((.05, .100, .575), (.10, .118, .620), (.10, .120, .668))], c, M=m.xf((.30, 0, 0)), tex="metal"); m.box((.285, .05, .7005), (.032, .032, .004), "#1c1a1a"); m.cyl((.285, -.045, .7005), .012, .012, .004, "#1c1a1a", 8); [m.cyl((sx * .175, sy * .125, .327), .014, .012, .02, FE, 6) for sx in (-1, 1) for sy in (-1, 1)]
        m.cyl((.02, -.015, .716), .013, .011, .30, WOOD, 8, (0, 90, 22)); slab(m, (-.115, -.070, .730), (.055, .130, .058), dye("#50565f", "metal"), .010, (0, 0, 22), tex="metal")
        for k in (0, 1): m.loft(tube([(.36 + .03 * k, -.10, .02), (.31, -.20 + .02 * k, .30), (.285 + .028 * k, -.245, .52)], [.010, .010, .008], 6), FE, tex="metal")
    @add
    def f_anvil_1(m): P["anvil"](m)
    @add
    def spinning_wheel(m):
        """It has been round more times than anybody in the family."""
        c, d = WOOD, DWOOD; slab(m, (0, 0, .36), (.94, .19, .055), c, .014, (0, -9, 0))
        for x, y, h in ((-.36, -.12, .31), (-.36, .12, .31), (.38, 0, .42)): m.loft(tube([(x * 1.14, y * 1.7, 0), (x * 1.04, y * 1.2, h * .55), (x, y * .6, h)], [.018, .026, .018], 9), d, tex="grain")
        W = Vector((.17, 0, .83)); R = .385
        for y in (-.062, .062): m.loft(tube([(.17, y * 1.1, .36), (.17, y, .60), (.17, y, .87)], [.021, .017, .020], 9), d, tex="grain"); m.ball((.17, y, .885), .025, d, sub=2, tex="grain")
        m.ring(tuple(W), R, .030, c, 32, 8, (90, 0, 0), scale=(1, 1, 1), tex="grain"); m.ring(tuple(W), R + .024, .010, d, 32, 5, (90, 0, 0)); m.lathe([(.018, -.075), (.040, -.045), (.052, 0), (.040, .045), (.018, .075)], d, 14, tuple(W), (90, 0, 0), tex="grain")
        for k in range(12):
            a = 30 * k; p = [(.035, .010), (.12, .014), (.18, .021), (.24, .012), (.32, .011), (.375, .013)]; m.loft([oval((0, 0, q), w, w, 8) for q, w in p], c, M=m.xf(tuple(W), (0, a, 0)), tex="grain")
        for x in (-.40, -.22): m.loft(tube([(x, 0, .30 - .15 * (x + .3)), (x, 0, .55), (x, 0, .70)], [.017, .021, .015], 8), d, tex="grain"); m.ball((x, 0, .715), .021, d, sub=2, tex="grain")
        m.cyl((-.31, 0, .625), .009, .009, .24, FEL, 8, (0, 90, 0)); m.lathe([(.034, -.055), (.034, -.045), (.012, -.042), (.012, .042), (.034, .045), (.034, .055)], c, 14, (-.31, 0, .625), (0, 90, 0), tex="grain"); m.lathe([(.013, -.042), (.027, -.025), (.030, 0), (.027, .025), (.013, .042)], dye("#c8584a", "cloth"), 14, (-.31, 0, .625), (0, 90, 0), tex="cloth"); m.loft(tube(bend([(-.235, 0, .625), (-.255, .055, .625), (-.365, .055, .625)], 3), [.006] * 7, 6), d, tex="grain"); m.loft(tube(bend([(-.235, 0, .625), (-.255, -.055, .625), (-.365, -.055, .625)], 3), [.006] * 7, 6), d, tex="grain")
        for s in (-1, 1): m.loft(tube([(-.21, 0, .625 + .022 * s), tuple(W + Vector((-.10, 0, s * (R + .012))))], [.0035, .0035], 5), "#e8dcc0", tex="flat")
        m.loft(tube([(-.44, .02, .30), (-.46, .06, .80), (-.455, .07, 1.02)], [.014, .013, .010], 8), d, tex="grain"); r = random.Random(6); m.loft([[Vector((-.456 + p.x * r.uniform(.88, 1.12), .068 + p.y * r.uniform(.88, 1.12), h)) for p in oval((0, 0, 0), q, q, 14)] for h, q in ((.76, .022), (.80, .060), (.88, .085), (.97, .074), (1.05, .040), (1.09, .010))], "#f2ece0", tex="cloth"); m.ring((-.456, .068, .91), .083, .007, "#4a7f9a", 14, 4); m.loft(tube([(-.44, .02, .78), (-.40, -.02, .70), (-.37, 0, .63)], [.007, .005, .004], 5), "#f2ece0", tex="flat")
        slab(m, (.10, -.02, .055), (.36, .13, .022), c, .008, (0, 5, 0)); m.loft(tube([(.24, -.055, .06), (.215, -.080, .42), (.17, -.085, .72)], [.009, .008, .008], 6), d, tex="grain"); m.loft(tube([(.17, -.07, .83), (.17, -.092, .83), (.17, -.092, .72)], [.008] * 3, 6, side=(1, 0, 0)), FEL, tex="metal")
    @add
    def f_wheel_1(m): P["spinning_wheel"](m)
    def rack(m, c, more):
        d = shade(c, .78); slab(m, (0, .345, .97), (.96, .050, 1.62), c, .012); slab(m, (0, .22, .20), (.98, .34, .050), d, .012); slab(m, (0, .22, 1.76), (1.02, .34, .045), d, .012)
        for x in (-.40, .40): m.loft([[Vector((x - .018, a, b)), Vector((x + .018, a, b)), Vector((x + .018, e, f)), Vector((x - .018, e, f))] for a, b, e, f in ((.32, .06, .32, .06), (.10, .175, .32, .175))], d, tex="grain")
        y = .300; peg = lambda x, z: (m.cyl((x, y, z), .011, .011, .09, d, 8, (90, 0, 0)), m.ball((x, y - .045, z), .017, d, sub=1))
        H = dye("#8a6240", "grain"); peg(-.33, 1.44); m.cyl((-.33, y - .02, 1.26), .013, .016, .40, H, 9); m.loft([oval((0, 0, q), w, h, 12, 3) for q, w, h in ((-.095, .026, .030), (-.050, .024, .026), (.02, .022, .024), (.060, .010, .026), (.095, .004, .028))], FEL, M=m.xf((-.33, y - .02, 1.47), (0, 90, 0)), tex="metal")
        peg(.31, 1.50); m.loft(tube([(.30, y - .02, 1.60), (.31, y - .02, 1.35), (.325, y - .02, 1.02)], [(.012, .017), (.012, .015), (.013, .020)], 8), H, tex="grain"); m.poly([(.285, 1.60), (.335, 1.60), (.345, 1.50), (.285, 1.50), (.225, 1.445), (.195, 1.50), (.185, 1.57), (.215, 1.625)][::-1], .024, FEL, pos=(0, y - .02, 0), tex="metal"); m.poly([(.195, 1.50), (.185, 1.57), (.215, 1.625), (.205, 1.63), (.168, 1.57), (.180, 1.49)][::-1], .012, STEEL, pos=(0, y - .02, 0), tex="metal")
        peg(-.02, 1.06); m.poly([(-.14, .82), (.30, .90), (.30, .96), (-.12, 1.02)], .008, STEEL, pos=(0, y - .015, 0), tex="metal"); [m.poly([(-.13 + .036 * k, .822 + .0066 * k), (-.105 + .036 * k, .8265 + .0066 * k), (-.118 + .036 * k, .806 + .0066 * k)][::-1], .008, STEEL, pos=(0, y - .015, 0), tex="metal") for k in range(12)]; m.poly([(-.12, .80), (-.10, 1.035), (-.17, 1.06), (-.235, .98), (-.225, .85), (-.17, .795)][::-1], .028, H, pos=(0, y - .015, 0), tex="grain"); m.poly([(-.140, .86), (-.130, .975), (-.165, .99), (-.195, .95), (-.190, .87)][::-1], .032, c, pos=(0, y - .015, 0), tex="grain")
        slab(m, (.02, y + .005, 1.215), (.30, .030, .035), d, .006)
        for k in range(4): x = -.09 + .072 * k; m.lathe([(.010, .02), (.015, .04), (.012, .09), (.014, .115), (.006, .125)], ("#c8584a", "#e0b84a", "#4a7f9a", "#6a9a5a")[k], 9, (x, y - .010, 1.21), tex="flat"); m.box((x, y - .010, 1.15), (.016 + .005 * k, .006, .11), STEEL)
        slab(m, (-.24, .20, .325), (.34, .20, .19), "#a83a30", .012, tex="metal"); slab(m, (-.24, .20, .425), (.355, .215, .030), "#8a2e28", .010, tex="metal"); m.loft(tube(bend([(-.32, .20, .44), (-.30, .20, .49), (-.18, .20, .49), (-.16, .20, .44)], 2), [.010] * 7, 7), FEL, tex="metal"); [slab(m, (x, .095, .40), (.030, .012, .050), BRASS, .003, tex="metal") for x in (-.33, -.15)]
        if more:
            m.ring((.02, y - .02, 1.52), .105, .019, "#d8c490", 20, 7, (90, 0, 0), tex="cloth"); m.ring((.03, y - .045, 1.515), .098, .018, "#c8b27c", 20, 7, (82, 4, 0), tex="cloth"); peg(.02, 1.63)
            for x, q, l in ((.14, "#4a7f9a", .12), (.27, "#e0b84a", .10), (.385, "#6a9a5a", .13)): m.lathe([(.050, 0), (.052, l), (.055, l + .006), (.044, l + .006), (.043, l - .012), (.003, l - .012)], [FEL, FEL, FEL, FEL, q], 14, (x, .20, .225), tex="metal"); m.ball((x + .030, .152, .225 + l * .8), .014, q, (1, .6, 2.2), 1, tex="flat")
            m.lathe([(.036, 0), (.046, .02), (.050, .10), (.036, .115), (.020, .13)], "#a8623a", 14, (-.36, .20, 1.782), tex="flat"); slab(m, (.02, .20, 1.830), (.26, .075, .060), H, .012); m.loft(tube(bend([(-.05, .20, 1.86), (-.045, .20, 1.91), (-.09, .20, 1.93)], 2), [.014, .013, .012, .012, .011], 8), H, tex="grain"); m.box((.045, .20, 1.875), (.012, .05, .07), STEEL, (0, 38, 0)); [m.ball((.30 + .03 * k, .20 + .012 * k, 1.80), .020, q, (1, 1, .9), 2, tex="cloth") for k, q in enumerate(("#c8584a", "#e8dcc0", "#4a7f9a"))]
    @add
    def f_tools_1(m): rack(m, PW["willow"], 0)
    @add
    def f_tools_2(m): rack(m, PW["maple"], 1)

    # ------------------------------------------------ the chapel: candles, and somebody's name on each
    MARBLE = dye("#e9e4da", "rock"); LIME = dye("#c4beb0", "ashlar")
    def candles(m, spots, seed, r=.026, tall=.20):
        q = random.Random(seed)
        for i, (x, y, z) in enumerate(spots): h = tall * q.uniform(.45, 1.1); k = q.uniform(.85, 1.2); m.lathe([(r * k * 1.35, 0), (r * k * 1.5, .004), (r * k * 1.1, .008)], "#f1e6c8", 12, (x, y, z), tex="flat"); candle(m, x, y, z + .004, r * k, h, True, q.randrange(3))
    def runner(m, top, front, w, col, edge, y0=.32, low=.42):
        """A cloth over the middle of a table, down the front of it, with a fringe."""
        n = 6; X = [-w / 2 + w * i / n for i in range(n + 1)]; rows = [[(x, front - .012 - .004 * (i % 2), low) for i, x in enumerate(X)], [(x, front - .010, low + .04) for x in X], [(x, front - .008, (low + top) / 2) for x in X], [(x, front - .006, top - .006) for x in X], [(x, front + .02, top + .008) for x in X], [(x, y0, top + .008) for x in X]]
        sheet(m, rows, None, lambda k, i: edge if k == 0 or i in (0, n - 1) else col, False); [m.cyl((x + w / n / 2, front - .014, low), .009, .004, .045, edge, 5, (180, 0, 0), base=True) for x in X[:-1]]
    def flame_sign(m, x, y, z, k, col, tex="metal"):
        """The Hearth, as people draw it: three tongues in a bowl."""
        for dx, h, w, a in ((0, .30, .058, 0), (-.075, .20, .042, 14), (.075, .20, .042, -14)): m.loft([oval((0, 0, h * q * k), w * e * k, .018 * k, 10) for q, e in ((0, .55), (.18, .95), (.35, 1.0), (.62, .55), (.85, .22), (1, .02))], col, M=m.xf((x + dx * k, y, z), (0, -a, 0)), tex=tex)
        m.loft(tube(bend([(x - .16 * k, y, z + .05 * k), (x - .10 * k, y, z - .03 * k), (x, y, z - .055 * k), (x + .10 * k, y, z - .03 * k), (x + .16 * k, y, z + .05 * k)], 2), [.010 * k, .014 * k, .017 * k, .019 * k, .020 * k, .019 * k, .017 * k, .014 * k, .010 * k][:9], 8), col, tex=tex)
    @add
    def f_altar_1(m):
        """Oak, and seven candles to start with."""
        c = PW["oak"]; d = shade(c, .80); W, D = 1.60, .62
        for x in (-W / 2 + .05, W / 2 - .05): [slab(m, (x, y, .42), (.085, .085, .84), d, .012) for y in (-D / 2 + .05, D / 2 - .05)]
        for k in range(3): panel(m, (-.475 + .475 * k), -D / 2 + .022, .45, .47, .66, c)
        for x in (-1, 1): slab(m, (x * (W / 2 - .06), 0, .45), (.030, D - .16, .66), c)
        slab(m, (0, D / 2 - .06, .45), (W - .15, .030, .66), d); slab(m, (0, 0, .10), (W - .04, D - .04, .05), d); slab(m, (0, 0, .875), (W + .16, D + .16, .055), c, .016)
        runner(m, .9025, -.39, .52, dye("#2f5a8a", "cloth"), "#d8b45a", .30); slab(m, (0, .24, .945), (1.24, .22, .085), d, .012); slab(m, (0, .30, 1.03), (.90, .12, .085), d, .012)
        candles(m, [(-.50, .22, .988), (-.27, .20, .988), (.27, .20, .988), (.50, .22, .988), (-.22, .30, 1.073), (0, .30, 1.073), (.22, .30, 1.073)], 3)
        flame_sign(m, 0, -.400, .66, .62, "#e0b84a"); m.box((.06, -.10, .925), (.26, .19, .030), "#5a3a2a", (0, 0, -6)); [m.box((.06 + sx * .062 * cos(-6), -.10 + sx * .062 * sin(-6), .944), (.115, .17, .010), "#f4ecd4", (0, -sx * 5, -6), tex="flat") for sx in (-1, 1)]; [m.box((.06 + sx * .062, -.145 + .026 * k, .951), (.085, .004, .002), "#6a5a4a", (0, 0, -6), tex="flat") for sx in (-1, 1) for k in range(4)]
    def block(m, c, d, W, D, arches):
        """A stone altar with a row of little arches cut in the front."""
        m.ao = .34
        slab(m, (0, .012, .45), (W - .14, D - .10, .78), shade(c, .82), .014, tex="ashlar"); slab(m, (0, 0, .04), (W + .06, D + .06, .08), d, .018, tex="rock"); slab(m, (0, 0, .105), (W - .02, D - .02, .06), c, .014, tex="rock"); slab(m, (0, 0, .815), (W - .02, D - .02, .06), c, .014, tex="rock"); slab(m, (0, 0, .875), (W + .16, D + .16, .070), d, .020, tex="rock")
        w = (W - .10) / arches
        for k in range(arches + 1): x = -(W - .10) / 2 + w * k; m.lathe([(.040, .135), (.044, .155), (.026, .18), (.027, .52), (.040, .55), (.044, .575)], c, 12, (x, -D / 2 + .052, 0), tex="rock")
        for k in range(arches): x = -(W - .10) / 2 + w * (k + .5); m.loft(tube([(x + (w / 2 - .004) * cos(a), -D / 2 + .050, .575 + (w / 2 - .01) * sin(a) * .95) for a in range(0, 181, 20)], [(.026, .030)] * 10, 6, 4), c, tex="rock")
    @add
    def f_altar_2(m):
        """Limestone. The arches are for standing candles in when the top is full."""
        W, D = 1.62, .66; block(m, LIME, shade(LIME, 1.08), W, D, 6); runner(m, .910, -.41, .50, dye("#8a2a3a", "cloth"), "#e0c070", .30, .46)
        for z, y, w in ((.945, .23, 1.36), (1.03, .28, 1.00), (1.115, .31, .60)): slab(m, (0, y, z), (w, .26 - (z - .945) * .7, .085), LIME, .014, tex="rock")
        candles(m, [(-.60, .20, .988), (-.42, .17, .988), (.42, .17, .988), (.60, .20, .988), (-.42, .25, 1.073), (-.25, .23, 1.073), (.25, .23, 1.073), (.42, .25, 1.073), (-.18, .31, 1.158), (0, .31, 1.158), (.18, .31, 1.158)], 8); candles(m, [(-.62, -.20, .145), (.62, -.20, .145), (-.36, -.22, .145), (.36, -.22, .145)], 5, .022, .14)
        flame_sign(m, 0, -.418, .66, .62, "#e8c04a"); m.lathe([(.05, 0), (.055, .008), (.020, .020), (.018, .045), (.075, .075), (.080, .085), (.070, .085), (.030, .060)], BRASS, 18, (-.42, -.14, .911)); m.lathe([(.05, 0), (.058, .05), (.036, .075), (.040, .09)], "#6a8a9a", 14, (.45, -.12, .911), tex="flat"); [m.ball((.45 + .035 * cos(a), -.12 + .035 * sin(a), 1.035 + .012 * (a % 3)), .024, q, (1, 1, .8), 1, tex="flat") for a, q in ((10, "#e8d8f0"), (100, "#f0c8d0"), (190, "#e8d8f0"), (280, "#f4ecd0"))]; m.ball((.45, -.12, 1.055), .026, "#f0c8d0", (1, 1, .8), 1, tex="flat")
    @add
    def f_altar_3(m):
        """Marble and gold. It's a lot, but so is everybody whose name gets read out here."""
        W, D = 1.66, .68; block(m, MARBLE, shade(MARBLE, 1.04), W, D, 6); runner(m, .910, -.42, .52, dye("#5a2a8a", "cloth"), "#f0c23a", .30, .44)
        [m.loft([[Vector((x + sx * e, y + sy * e, h)) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for h, e in ((.835, .062), (.850, .066))], GOLD, tex="metal") for x in (-.77, .77) for y in (-.28, .28)]; slab(m, (0, -.415, .876), (W + .12, .016, .022), GOLD, .004, tex="metal"); [slab(m, (sx * .908, 0, .876), (.016, .80, .022), GOLD, .004, tex="metal") for sx in (-1, 1)]
        for z, y, w in ((.945, .23, 1.40), (1.03, .27, 1.10), (1.115, .30, .80)): slab(m, (0, y, z), (w, .26 - (z - .945) * .6, .085), MARBLE, .014, tex="rock"); slab(m, (0, y - .13 + (z - .945) * .3 - .004, z + .036), (w - .02, .010, .012), GOLD, .003, tex="metal")
        candles(m, [(-.62, .19, .988), (-.46, .16, .988), (.46, .16, .988), (.62, .19, .988), (-.50, .22, 1.073), (-.34, .20, 1.073), (.34, .20, 1.073), (.50, .22, 1.073), (-.33, .28, 1.158), (-.20, .26, 1.158), (.20, .26, 1.158), (.33, .28, 1.158)], 14, .025, .19)
        for sx in (-1, 1): m.lathe([(.040, .91), (.046, .93), (.030, .96), (.026, 1.35), (.032, 1.62), (.046, 1.65), (.030, 1.69), (.012, 1.75), (.020, 1.78), (.003, 1.83)], GOLD, 14, (sx * .50, .345, 0))
        n = 16; arc = [(.50 * cos(180 * k / n), .345, 1.62 + .40 * sin(180 * k / n)) for k in range(n + 1)]; m.loft(tube(arc, [.024] * (n + 1), 8, side=(0, 1, 0)), GOLD, tex="metal"); m.poly([(.485 * cos(180 * k / n), 1.62 + .385 * sin(180 * k / n)) for k in range(n + 1)] + [(-.485, .95), (.485, .95)], .022, dye("#3a2a5a", "cloth"), pos=(0, .352, 0), tex="cloth")
        flame_sign(m, 0, .325, 1.46, 1.25, GOLD); r = random.Random(4); [m.poly([(x + .020 * (1 if k % 2 == 0 else .42) * sin(k * 36), z + .020 * (1 if k % 2 == 0 else .42) * cos(k * 36)) for k in range(9, -1, -1)], .006, "#f0d068", pos=(0, .336, 0), tex="flat") for x, z in ((-.36, 1.55), (.36, 1.55), (-.30, 1.78), (.30, 1.78), (-.13, 1.92), (.13, 1.92), (-.40, 1.36), (.40, 1.36))]
        flame_sign(m, 0, -.428, .66, .64, GOLD)

    # ------------------------------------------------ doors to somewhere else
    def gem(m, x, y, z, r, col, mat="vc"): m.loft([oval((x, y, z + h * r), r * e, r * e, 8) for h, e in ((-1.15, .03), (-.55, .72), (.05, 1.0), (.55, .66), (.95, .26))], col, mat=mat, tex="flat")
    def gate(m, c, big):
        """Two posts and a beam. The light in between belongs to the game, which gives it the colour of wherever it goes."""
        d = shade(c, .74); H = 1.9 + .3 * big; pale = "#cfeef2" if big else "#f0dca8"
        slab(m, (0, 0, .045), (1.06, 1.06, .09), dye("#8a867e", "rock"), .022, tex="rock"); slab(m, (0, 0, .11), (.94, .82, .05), dye("#a5a097", "rock"), .016, tex="rock"); [m.box((.36 * cos(a), .33 * sin(a) - .0, .1365), (.07, .018, .004), pale, (0, 0, a + 90), tex="flat", lit=True) for a in range(200, 341, 28)]
        m.box((0, 0, H / 2 + .04), (.62, .05, H - .2), "#ffffff", mat="glow")
        for sx in (-1, 1):
            x = sx * .40; slab(m, (x, 0, .22), (.20, .34, .18), d, .016); slab(m, (x, 0, H / 2 + .08), (.135, .24, H - .34), c, .018); slab(m, (x, 0, H - .095), (.18, .30, .09), d, .014)
            for k in range(5): z = .46 + (H - .84) * k / 4; [m.loft([[Vector((x + sx2 * w, s * (.121 + o), z + sz * h)) for sx2, sz in ((-1, 0), (0, -1), (1, 0), (0, 1))][::s * -1] for o, w, h in ((-.004, .044, .070), (.006, .040, .064), (.006, .026, .044), (-.002, .022, .036))], d, tex="grain") for s in (-1, 1)]; [gem(m, x, s * .124, z, .017, pale) for s in (-1, 1)]
            m.loft(tube(bend([(x - sx * .06, 0, H - .42), (x - sx * .10, 0, H - .24), (x - sx * .22, 0, H - .13)], 3), [(.040, .080)] * 7, 8, 3), d, tex="grain")
        m.loft([[Vector((x, dy, H - .085 + dz + (.12 * math.cos(x / .56 * math.pi / 2) if dz > 0 else .03 * math.cos(x / .56 * math.pi / 2)))) for dy, dz in ((-.17, 0), (.17, 0), (.17, .15), (-.17, .15))] for x in [-.56 + .112 * k for k in range(11)]], c, tex="grain")
        for sx in (-1, 1):
            m.lathe([(.060, 0), (.068, .02), (.036, .05), (.050, .075)], d, 12, (sx * .42, 0, H + .085), tex="grain"); gem(m, sx * .42, 0, H + .225, .066, "#f2cf3d" if big else "#d8e2e8"); [m.loft(tube([(sx * .42 + .05 * cos(a), .05 * sin(a), H + .15), (sx * .42 + .072 * cos(a), .072 * sin(a), H + .20), (sx * .42 + .056 * cos(a), .056 * sin(a), H + .25)], [.010, .008, .003], 6), BRASS, tex="metal") for a in (45, 135, 225, 315)]
        if big:
            m.ball((0, 0, H + .36), .115, "#ffffff", mat="glow", sub=3); n = 20
            o = [(.20 * cos(a), .20 * sin(a)) for a in [140 + 260 * k / n for k in range(n + 1)]]; q = [(.155 * cos(a), .045 + .155 * sin(a)) for a in [140 + 260 * k / n for k in range(n + 1)]]
            for k in range(n): V = [Vector((x, s * .022, H + .36 + z)) for s in (-1, 1) for x, z in (o[k], o[k + 1], q[k + 1], q[k])]; m._add(V, [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (3, 2, 6, 7)], GOLD)
        else: m.lathe([(.004, 0), (.10, .006), (.105, .02), (.004, .026)], BRASS, 22, (0, -.165, H + .075), (90, 0, 0)); [m.poly([(-.012, .012), (.012, .012), (0, .088 if k % 2 == 0 else .055)][::1], .008, "#7a3a2a" if k == 0 else "#5a4630", pos=(0, -.194, H + .075), rot=(0, k * 45, 0), tex="flat") for k in range(8)]
    @add
    def f_portal_1(m): gate(m, PW["maple"], 0)
    @add
    def f_portal_2(m): gate(m, PW["elder"], 1)

    # ------------------------------------------------ the garden
    def flower(m, x, y, z, h, kind, col, seed):
        r = random.Random(seed); lx, ly = r.uniform(-.03, .03), r.uniform(-.03, .03); top = (x + lx, y + ly, z + h); m.loft(tube([(x, y, z), (x + lx * .3, y + ly * .3, z + h * .5), top], [.008, .007, .006], 5), "#4f8a35", tex="flat")
        for k in range(3): a = r.uniform(0, 360); e = z + h * (.12 + .18 * k); L = .10 - .02 * k; s = Vector((-sin(a), cos(a), 0)) * .020; p = [Vector((x, y, e)), Vector((x + cos(a) * L * .55, y + sin(a) * L * .55, e + .050)), Vector((x + cos(a) * L, y + sin(a) * L, e + .030))]; m._add([p[0], p[1] - s, p[2], p[1] + s], [(0, 1, 2, 3), (3, 2, 1, 0)], "#5f9a3f", tex="flat")
        if kind == "daisy":
            for k in range(10): a = 36 * k; m.loft([[Vector(top) + Vector((cos(a) * q - sin(a) * w * e, sin(a) * q + cos(a) * w * e, t)) for e, t in ((-1, u), (1, u), (1, u + .006), (-1, u + .006))] for q, w, u in ((.018, .008, 0), (.045, .015, .010), (.068, .010, .004))], col, tex="flat")
            m.ball((top[0], top[1], top[2] + .008), .024, "#e8b83a", (1, 1, .6), 2, tex="flat")
        elif kind == "tulip": m.loft([oval((top[0], top[1], top[2] + q), w, w, 10) for q, w in ((-.010, .012), (.012, .036), (.045, .044), (.075, .036))], col, tex="flat", caps=(True, False)); [m.loft([oval((top[0] + .032 * cos(a), top[1] + .032 * sin(a), top[2] + q), w, w * .7, 6) for q, w in ((.03, .018), (.07, .016), (.100, .002))], shade(col, 1.12), tex="flat") for a in (0, 120, 240)]
        elif kind == "bell": [m.lathe([(.004, .030), (.016, .024), (.020, .006), (.028, -.010)], col, 8, (top[0] + .030 * cos(95 * k), top[1] + .030 * sin(95 * k), top[2] - .045 * k), tex="flat") for k in range(5)]
        else: [m.ball((top[0] + .030 * cos(a), top[1] + .030 * sin(a), top[2] + .010 * (k % 2)), .030, shade(col, .92 + .06 * k), (1, 1, .8), 1, tex="flat") for k, a in enumerate(range(0, 360, 72))]; m.ball((top[0], top[1], top[2] + .022), .032, shade(col, 1.12), (1, 1, .8), 2, tex="flat")
    @add
    def f_garden_1(m):
        """Railway sleepers, near enough, and whatever came up."""
        c = PW["normal"]; r = random.Random(21)
        m.loft([[Vector((x, y, .20 + .022 * math.sin(x * 9 + y * 5) * math.cos(y * 7))) for y in [-.88 + .22 * k for k in range(9)]] for x in [-.88 + .22 * k for k in range(9)]], dye("#5a3d26", "dirt"), tex="dirt", closed=False)
        for s in (-1, 1): [slab(m, (s * .925, 0, z), (.075, 1.92, .125), shade(c, .9 + .1 * k), .014) for k, z in enumerate((.065, .195))]; [slab(m, (0, s * .925, z), (1.78, .075, .125), shade(c, .96 + .1 * k), .014) for k, z in enumerate((.065, .195))]
        for sx in (-1, 1): [slab(m, (sx * .925, sy * .925, .15), (.10, .10, .30), shade(c, .74), .014) for sy in (-1, 1)]
        kinds = [("daisy", "#f6f1e6"), ("tulip", "#d0384a"), ("bell", "#6a70d0"), ("ball", "#e07a9a"), ("daisy", "#f0c8dc"), ("tulip", "#f0b83a"), ("ball", "#b878d0"), ("tulip", "#e8e0f0")]
        for i in range(25): x, y = (i % 5 - 2) * .335 + r.uniform(-.05, .05), (i // 5 - 2) * .335 + r.uniform(-.05, .05); k, q = kinds[(i * 3 + i // 5) % 8]; flower(m, x, y, .19, r.uniform(.20, .36), k, q, i)
        for i in range(14): x, y = r.uniform(-.80, .80), r.uniform(-.80, .80); [m.cyl((x, y, .19), .006, .001, r.uniform(.07, .13), "#6aa04a", 4, (r.uniform(-30, 30), r.uniform(-30, 30), 0), base=True, tex="flat") for k in range(4)]
        m.loft(tube([(.80, -.78, .17), (.79, -.775, .50)], [.010, .010], 6), WOOD, tex="grain"); slab(m, (.785, -.795, .48), (.17, .014, .11), "#e8dcc0", .004, (0, 6, 0), tex="flat"); [m.box((.785, -.804, .50 - .025 * k), (.11 - .03 * k, .003, .007), "#5a4a3a", (0, 6, 0), tex="flat") for k in range(3)]
    @add
    def f_garden_2(m):
        """Dug by hand. The newts moved in before it was full."""
        r = random.Random(33); shape = lambda a: 1 + .06 * math.sin(math.radians(2 * a + 40)) + .04 * math.sin(math.radians(3 * a)); ringp = lambda q, h: [Vector((cos(a) * q * shape(a), sin(a) * q * shape(a), h)) for a in range(0, 360, 12)]
        m.loft([ringp(.95, 0), ringp(.93, .055), ringp(.84, .085), ringp(.73, .070), ringp(.66, .02)], [dye("#6a8a3a", "flat"), "#74963f", "#6a5a3a", "#54462e"], tex="flat", caps=(True, False)); m.loft([ringp(.74, .052), ringp(.40, .054), ringp(.02, .055)], ["#4a8fb8", "#3a789f"], tex="flat"); [m.ring((x, y, .057), q, .004, "#a8d6e6", 20, 3, scale=(1, 1, .5), tex="flat") for x, y, q in ((.20, .26, .06), (.20, .26, .11), (-.32, -.30, .05))]
        for k in range(17): a = 360 / 17 * k + r.uniform(-6, 6); stone(m, (.82 * cos(a) * shape(a), .82 * sin(a) * shape(a), .085), (r.uniform(.17, .25), r.uniform(.15, .21), r.uniform(.11, .18)), "#a09b92", k + 300, .35)
        for x, y, q, f in ((-.25, .10, .15, 1), (.12, -.22, .13, 0), (.36, .02, .11, 0), (-.10, -.42, .10, 0), (.02, .42, .12, 2)):
            g = r.uniform(0, 360); m.loft([[Vector((x + cos(g + a) * q * e, y + sin(g + a) * q * e, .061 + t)) for a in range(20, 341, 20)] + [Vector((x, y, .061 + t))] for e, t in ((1, -.004), (1.03, .004), (.5, .001))], ["#4f8f3f", "#68ab4f"], tex="flat")
            if f: col = ("#f4c8d8", "#f8f2e8")[f - 1]; [m.loft([oval((x + cos(a) * w * .6, y + sin(a) * w * .6, .068), .012, .012, 5), oval((x + cos(a) * w, y + sin(a) * w, .068 + u * .7), .022, .022, 5), oval((x + cos(a) * w * 1.15, y + sin(a) * w * 1.15, .068 + u), .003, .003, 5)], col, tex="flat") for w, u, n, o in ((.062, .050, 8, 0), (.036, .075, 6, 20)) for a in [o + 360 / n * k for k in range(n)]]; m.ball((x, y, .085), .020, "#f0c23a", sub=1, tex="flat")
        for x, y, n in ((-.56, .44, 9), (.60, -.38, 6)):
            for k in range(n): a, q = r.uniform(0, 360), r.uniform(0, .10); h = r.uniform(.45, .85); X, Y = x + cos(a) * q, y + sin(a) * q; b = r.uniform(-.09, .09); m.loft(tube([(X, Y, .03), (X + b * .3, Y, h * .6), (X + b, Y + b * .4, h)], [.010, .008, .002 if k % 3 else .006], 5), ("#5a8a3a", "#6f9f48", "#4a7a34")[k % 3], tex="flat"); m.lathe([(.006, 0), (.018, .012), (.019, .10), (.006, .115), (.003, .15)], "#6a4428", 8, (X + b, Y + b * .4, h - .01), tex="flat") if k % 3 == 0 else None
        G = "#7ab04a"; m.ball((.36, .02, .100), .048, G, (1.1, .95, .8), 2, tex="flat"); m.ball((.395, .0, .132), .034, G, (1.1, 1.15, .8), 2, tex="flat"); [m.ball((.405, .0 + s * .024, .160), .013, "#f0e8c8", sub=1, tex="flat") for s in (-1, 1)]; [m.ball((.416, .0 + s * .025, .161), .006, "#1a1410", sub=1, tex="flat") for s in (-1, 1)]; [m.ball((.345, .02 + s * .050, .082), .028, shade(G, .88), (1.5, .7, .6), 1, tex="flat") for s in (-1, 1)]
    @add
    def f_garden_3(m):
        """Three bowls, and it's never once run dry."""
        W = MARBLE; w2 = shade(MARBLE, .90); m.lathe([(.98, 0), (.99, .05), (.93, .09), (.92, .30), (.99, .36), (1.00, .41), (.97, .435), (.84, .435), (.81, .40), (.80, .12), (.004, .11)], [w2, W, w2, W, W, W, W, w2, w2, w2], 36, tex="rock")
        for k in range(12): a = 30 * k; m.loft([[Vector((cos(a + t) * q, sin(a + t) * q, z)) for q, t in ((.93, -4.5), (.955, -3), (.955, 3), (.93, 4.5))] for z in (.10, .31)], W, tex="rock"); m.ball((cos(a + 15) * .935, sin(a + 15) * .935, .20), .036, GOLD, (1, 1, 1), 2)
        m.cyl((0, 0, .335), .815, .815, .012, "#4a93bc", 36, tex="flat"); [m.ring((.0, 0, .342), q, .006, "#a8dcec", 36, 3, scale=(1, 1, .5), tex="flat") for q in (.42, .56, .70)]
        m.lathe([(.24, .12), (.26, .34), (.20, .38), (.13, .44), (.10, .52), (.13, .62), (.17, .66), (.10, .70), (.12, .74), (.44, .83), (.47, .87), (.46, .90), (.42, .90), (.38, .865), (.004, .85)], W, 28, tex="rock"); m.cyl((0, 0, .884), .405, .405, .008, "#5aa6cc", 28, tex="flat"); m.ring((0, 0, .885), .465, .012, GOLD, 32, 6)
        m.lathe([(.10, .86), (.11, .92), (.06, .97), (.055, 1.08), (.08, 1.13), (.05, 1.16), (.06, 1.18), (.22, 1.245), (.24, 1.27), (.235, 1.29), (.205, 1.29), (.004, 1.26)], W, 22, tex="rock"); m.cyl((0, 0, 1.278), .205, .205, .008, "#7abfe0", 22, tex="flat"); m.ring((0, 0, 1.275), .238, .009, GOLD, 24, 6)
        m.lathe([(.030, 1.27), (.040, 1.30), (.022, 1.34), (.045, 1.38), (.050, 1.41), (.020, 1.44)], GOLD, 14); B = "#bfe6f2"
        m.loft(tube(bend([(0, 0, 1.43), (0, 0, 1.55), (0, 0, 1.62)], 2), [.022, .018, .015, .014, .020][:5], 8), B, tex="flat", lit=True)
        # Water comes over each edge in a sheet: thin streams would be nothing but outline.
        for n, z0, r0, r1, z1 in ((24, 1.60, .030, .140, 1.285), (32, 1.292, .236, .330, .890), (40, .906, .462, .590, .345)):
            f = lambda t: (r0 + (r1 - r0) * (1 - (1 - t) ** 2), z0 + .018 * math.sin(math.pi * min(1, t * 3)) - (z0 - z1) * t * t); m.loft([[Vector((cos(360 * i / n) * (q[0] + (.010 if i % 2 else -.004) * t), sin(360 * i / n) * (q[0] + (.010 if i % 2 else -.004) * t), q[1])) for i in range(n)] for t in (0, .16, .34, .55, .78, 1) for q in (f(t),)], lambda k, i: ("#8ecbe4", "#b9e2f0", "#a4d6ea", "#d2eef6")[(i * 3 + i // 5) % 4], tex="flat", caps=(False, False), lit=True)
            m.ring((0, 0, z1 + .004), r1 + .008, .016, "#e6f6fa", n, 5, scale=(1, 1, .6), tex="flat")

    # ------------------------------------------------ things with lids, drawers and secrets
    @add
    def f_globe_1(m):
        """All the sea there is, and the bits that get in the way."""
        c = PW["maple"]; d = shade(c, .72); from mathutils import noise
        for k in range(3): a = 90 + 120 * k; m.loft(tube(bend([(.02 * cos(a), .02 * sin(a), .22), (.13 * cos(a), .13 * sin(a), .15), (.23 * cos(a), .23 * sin(a), .035), (.29 * cos(a), .29 * sin(a), .030)], 3), [.026, .025, .024, .023, .022, .021, .021, .022, .024, .020], 9), d, tex="grain")
        m.lathe([(.030, .17), (.046, .20), (.034, .24), (.026, .30), (.046, .38), (.050, .43), (.028, .49), (.040, .52), (.044, .545)], c, 14, tex="grain"); C = Vector((0, 0, .95)); R = .335; T = 23
        import bmesh; bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=5, radius=R); bm.verts.ensure_lookup_table(); V = [v.co.copy() for v in bm.verts]; F = [tuple(v.index for v in f.verts) for f in bm.faces]; bm.free(); M = m.xf(tuple(C), (0, T, 0)); cols = []
        for f in F:
            p = ((V[f[0]] + V[f[1]] + V[f[2]]) / 3).normalized(); h = noise.noise(p * 2.1 + Vector((3.1, .4, 7.7))) + .45 * noise.noise(p * 5.2) ; z = abs(p.z)
            cols.append("#f2f4f2" if z > .93 - .05 * h else (("#8fae5a" if h < .30 else ("#b89a5a" if h < .44 else "#8a7a62")) if h > .16 else ("#e8d8a0" if h > .125 else ("#5a9ac0" if h > .02 else ("#4582ad" if h > -.18 else "#386f9a")))))
        m._add(V, F, cols, M=M, tex="flat")
        for q, w in ((0, R + .002), (40, (R + .002) * cos(40)), (-40, (R + .002) * cos(40))): m.loft(tube([tuple(M @ Vector((w * cos(a), w * sin(a), (R + .002) * sin(q)))) for a in range(0, 361, 10)], [.0024] * 37, 4, side=(0, 0, 1)), "#e8dcb8", tex="flat")
        m.loft(tube([(C.x + (R + .045) * sin(a + T), 0, C.z + (R + .045) * cos(a + T)) for a in range(0, 181, 9)], [(.008, .019)] * 21, 6, 4), BRASS, tex="metal"); [m.lathe([(.006, -.05), (.012, -.02), (.018, .035), (.006, .05)], BRASS, 10, tuple(M @ Vector((0, 0, s * (R + .035)))), (0, T, 0)) for s in (-1, 1)]
        m.lathe([(R + .115, .0), (R + .120, .018), (R + .095, .024), (R + .018, .024), (R + .018, .0)], c, 40, (0, 0, .915), tex="grain") ; [m.box((cos(a) * (R + .062), sin(a) * (R + .062), .9405), (.045 if k % 3 else .075, .006, .003), "#5a3a24" if k % 3 else "#a83a30", (0, 0, a), tex="flat") for k, a in enumerate(range(0, 360, 30))]
        for k in range(4): a = 45 + 90 * k; m.loft(tube(bend([(.04 * cos(a), .04 * sin(a), .50), (.26 * cos(a), .26 * sin(a), .56), (.41 * cos(a), .41 * sin(a), .74), (.415 * cos(a), .415 * sin(a), .92)], 3), [.017, .016, .015, .015, .014, .014, .014, .013, .013, .013], 8), d, tex="grain")
        m.poly([(-.05, 0), (.05, 0), (.035, -.022), (-.035, -.022)][::-1], .016, "#8a4a30", pos=(-.12, -R - .008, .92), rot=(0, 0, -18), tex="flat"); m.poly([(0, .005), (.034, .005), (0, .062)], .004, "#f6f0e0", pos=(-.12, -R - .008, .92), rot=(0, 0, -18), tex="flat")
    def coffer(m, w, d_, h, col, band, lid, tex, bands):
        """A chest with a round lid, from the front corner to the last rivet."""
        n = 7; slab(m, (0, 0, h / 2 + .03), (w, d_, h), col, .014, tex=tex)
        z = h + .05; ry = d_ / 2; rz = d_ * .46
        for k in range(n): a0, a1 = 180 * k / n, 180 * (k + 1) / n - 1.5; m.loft([[Vector((x, cos(a) * ry * q, z + sin(a) * rz * q)) for a, q in ((a0, 1), (a1, 1), (a1, .82), (a0, .82))][::-1] for x in (-w / 2, w / 2)], shade(lid, .94 + .06 * (k % 2)), tex=tex)
        for sx in (-1, 1): m.poly([(cos(a) * ry * .86, z + sin(a) * rz * .86) for a in range(0, 181, 18)], .02, shade(lid, .86), pos=(sx * (w / 2 - .012), 0, 0), rot=(0, 0, 90), tex=tex)
        for x in bands:
            m.loft([[Vector((x + sx * .034, cos(a) * (ry + e), z + sin(a) * (rz + e))) for sx, e in ((-1, 0), (1, 0), (1, .012), (-1, .012))] for a in range(180, -1, -12)], band, tex="metal")
            [slab(m, (x, s * (ry + .005), h / 2 + .04), (.068, .014, h), band, .004, tex="metal") for s in (-1, 1)]; [m.ball((x, s * (ry + .014), q), .010, shade(band, 1.15), (1, .7, 1), 1) for s in (-1, 1) for q in (.10, h * .5 + .04, h)]; [m.ball((x, cos(a) * (ry + .014), z + sin(a) * (rz + .014)), .010, shade(band, 1.15), sub=1) for a in (35, 90, 145)]
        for sx in (-1, 1): m.loft(tube(bend([(sx * (w / 2 + .004), -.09, h * .72), (sx * (w / 2 + .045), -.06, h * .60), (sx * (w / 2 + .045), .06, h * .60), (sx * (w / 2 + .004), .09, h * .72)], 3), [.010] * 10, 7, side=(0, 0, 1)), band, tex="metal"); [m.ball((sx * (w / 2 + .004), y, h * .72), .018, band, sub=1) for y in (-.09, .09)]
        return z, ry
    @add
    def f_strongbox_1(m):
        """Steel, with a dial. The number is written inside the lid."""
        s = dye("#7d8791", "metal"); z, ry = coffer(m, .90, .60, .50, s, dye("#4a5058", "metal"), dye("#8d97a1", "metal"), "metal", (-.36, 0, .36)); [slab(m, (x, y, .025), (.12, .12, .05), "#3a3f46", .010, tex="metal") for x in (-.38, .38) for y in (-.23, .23)]
        m.lathe([(.105, 0), (.105, .012), (.085, .020), (.082, .034), (.070, .038)], dye("#c3ccd2", "metal"), 28, (-.18, -ry - .004, .33), (90, 0, 0)); m.lathe([(.040, .036), (.036, .070), (.004, .074)], BRASS, 18, (-.18, -ry - .004, .33), (90, 0, 0)); [m.box((-.18 + .078 * sin(a), -ry - .045, .33 + .078 * cos(a)), (.004, .004, .016 if a % 90 else .024), "#2a2a30", (0, a, 0), tex="flat") for a in range(0, 360, 30)]; m.box((-.18, -ry - .080, .350), (.006, .004, .030), "#a83a30", tex="flat")
        m.loft(tube([(.18, -ry - .03, .33), (.18, -ry - .06, .33)], [.020, .020], 10, side=(1, 0, 0)), BRASS, tex="metal"); [m.loft(tube([(.18, -ry - .055, .33), (.18 + .085 * sin(a), -ry - .055, .33 + .085 * cos(a))], [.010, .008], 7, side=(0, 1, 0)), BRASS, tex="metal") for a in (20, 140, 260)]; [m.ball((.18 + .09 * sin(a), -ry - .055, .33 + .09 * cos(a)), .017, BRASS, sub=2) for a in (20, 140, 260)]
    @add
    def drawers(m):
        """Sixteen drawers, and what you want is in the last one."""
        W, H, D = 1.70, 1.50, .50; d = DWOOD; slab(m, (0, .02, H / 2 + .02), (W, D - .04, H - .06), d, .012); moulding(m, 0, W, D, shade(d, .86), [(.06, .020)]); moulding(m, H - .035, W, D, d, [(.020, .012), (.032, .036)])
        for i in range(4):
            for j in range(4):
                x, z = -.605 + .403 * i, .225 + .335 * j; o = .012 if (i * 3 + j) % 7 else .055; y = -D / 2 + .02; m.loft([[Vector((x + sx * (.182 - e), y - t, z + sz * (.146 - e))) for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for t, e in ((0, 0), (o + .010, .0), (o + .018, .010), (o + .018, .030), (o + .012, .038), (o + .012, .05))][::1], shade(WOOD, .95 + .07 * ((i * 5 + j * 3) % 4) / 3), tex="grain")
                f = y - o - .018; slab(m, (x, f - .002, z + .055), (.120, .008, .052), BRASS, .003, tex="metal"); m.box((x, f - .008, z + .055), (.100, .003, .034), "#f0e6cc", tex="flat"); m.box((x, f - .010, z + .055), (.05 + .01 * ((i + j) % 4), .002, .006), "#5a4a3a", tex="flat"); m.loft(tube(bend([(x - .045, f, z - .030), (x - .040, f - .030, z - .055), (x + .040, f - .030, z - .055), (x + .045, f, z - .030)], 2), [.0065] * 7, 6, side=(0, 0, 1)), BRASS, tex="metal"); [m.ball((x + s * .045, f - .002, z - .030), .012, BRASS, sub=1) for s in (-1, 1)]
    @add
    def counter(m):
        """Panels to the front, because that's the side that people see."""
        slab(m, (0, .01, .455), (.990, .46, .90), shade(DWOOD, 1.1), .006); [panel(m, x, -.258, .49, .495, .70, WOOD) for x in (-.2495, .2495)]; slab(m, (0, 0, .045), (1.0, .53, .09), shade(DWOOD, .85), .010); slab(m, (0, -.012, .895), (1.0, .53, .035), DWOOD, .008); slab(m, (0, 0, .945), (1.0, .64, .070), shade(DWOOD, 1.12), .016)

    # ------------------------------------------------ on the wall
    def portrait(m, k):
        """Somebody who sat very still for it. Hangs on the wall behind, at the height of a face."""
        m.share = False; m.jit = .006; m.smooth = 40
        G1 = ["#9a6a3a", "#b88a3a", "#e0b04a"][k]; W, H = [(.62, .74), (.74, .84), (.86, .98)][k]; Z = 1.42; Y = .42
        m.box((0, Y, Z), (W-.08, .04, H-.08), ["#5a6a4a", "#4a3a5a", "#2f4a6a"][k]); 
        for s in (-1, 1): m.box((s*(W/2-.03), Y-.02, Z), (.075, .08, H), G1, tex="grain"); m.box((0, Y-.02, Z+s*(H/2-.03)), (W, .08, .075), G1, tex="grain")
        y = Y-.045; F, U, E = [("#a8703f", "#f2e6d0", "#8a5a30"), ("#8a8a92", "#f4f0e8", "#3a3640"), ("#d8d2c4", "#f6f2ea", "#6a6458")][k]
        m.ball((0, y+.02, Z-.20), .20, ["#c8443a", "#3a4a3a", "#7c5cb4"][k], (1.05, .18, .85), 2, tex="cloth"); m.ball((0, y, Z+.03), .155, F, (.95, .24, 1.0), 3, tex="fur"); m.ball((0, y-.022, Z-.030), .080, U, (1.1, .34, .80), 2, tex="fur"); m.ball((0, y-.050, Z-.005), .020, "#1a1418", (1.2, .6, .8), 1)
        for s in (-1, 1):
            m.ball((s*.058, y-.034, Z+.055), .018, "#1a1418", (1, .5, 1.15), 2); m.ball((s*.110, y+.006, Z+.150), .052, E, (.80, .30, 1.15 if k < 2 else 1.7), 2, tex="fur"); m.box((s*.045, y-.03, Z-.150), (.085, .02, .055), "#f4ecd4", (0, s*28, 0))
            if k == 1: m.box((s*.062, y-.026, Z+.075), (.055, .012, .20), "#2a2630", (0, s*12, 0))
            if k == 2: [m.box((s*(.11+.02*q), y-.03, Z-.02-.022*q), (.13, .004, .004), "#ffffff", (0, s*(10-14*q), 0)) for q in range(2)]
        if k == 0: m.cyl((0, y, Z+.165), .13, .13, .018, "#2c2440", 12, base=True, scale=(1, .4, 1)); m.cyl((0, y, Z+.18), .085, .080, .12, "#2c2440", 12, base=True, scale=(1, .4, 1))
        if k == 1: m.ring((.058, y-.050, Z+.055), .040, .006, "#e0b04a", 12, 4, (90, 0, 0)); m.box((.098, y-.05, Z-.03), (.004, .004, .15), "#e0b04a")
        if k == 2: [m.ball((-.10+.05*q, y-.01, Z+.205+.02*(q % 2)), .026, ["#e88ab0", "#f0c83a", "#8ab8e8"][q % 3], (1, .5, 1), 2) for q in range(5)]
    for k_ in (0, 1, 2): add(lambda m, k=k_: portrait(m, k), f"f_trophy_{k_ + 1}")
    g["JOINERY"] = dict(locals())      # for street.py
