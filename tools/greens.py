"""Everything that is grown in a garden bed: the plant when it's half grown, the plant when it's ready, and what is picked from it.
packs/crops.py puts the plants in the beds and the pickings in the bag, so that a cabbage is the same cabbage everywhere."""
import math, random
from mathutils import Vector
from blender_lib import dye, shade, mix, tube, bend
UP = Vector((0, 0, 1))
sin = lambda a: math.sin(math.radians(a)); cos = lambda a: math.cos(math.radians(a))
def way(a, e=0.0): return Vector((cos(a) * cos(e), sin(a) * cos(e), sin(e)))

def leaf(m, p, a, e, L, W, col, droop=60, cup=.22, wide=(.20, .95, .80, .03), tip=1.10, tex="flat"):
    """A leaf from p towards a, starting at e degrees up and hanging down by droop at its end. Lighter towards the tip, and folded along the middle."""
    n = len(wide) - 1; u = Vector((-sin(a), cos(a), 0)); q = Vector(p); R = []
    for k, w in enumerate(wide):
        d = way(a, e - droop * k / n); up = u.cross(d) * -1.0; R.append([q + u * W * w / 2 + up * W * w * cup, q.copy(), q - u * W * w / 2 + up * W * w * cup]); q += way(a, e - droop * (k + .5) / n) * L / n
    m.loft(R, lambda k, i: shade(col, (.80 + (tip - .80) * (k + 1) / n) * (1.05 if i else .95)), closed=False, tex=tex); return q
def stalk(m, pts, r, col, n=5): m.loft(tube(pts, r if isinstance(r, list) else [r] * len(pts), n), col, tex="flat")
def turned(m, prof, col, at=(0, 0, 0), rot=(0, 0, 0), s=1.0, n=10, tex="flat"): m.lathe([(max(.0004, r) * s, z * s) for r, z in prof], col, n, at, rot, tex=tex)
def flower(m, p, a, e, r, n, col, eye, open_=25):
    """Petals round an eye, looking towards a and e degrees up."""
    f = way(a, e); u = f.orthogonal().normalized(); v = f.cross(u); p = Vector(p)
    for k in range(n): t = 360 * k / n; o = u * cos(t) + v * sin(t); s = u * cos(t + 90) + v * sin(t + 90); m._add([p, p + o * r * .62 - s * r * 1.9 / n + f * r * sin(open_) * .5, p + o * r + f * r * sin(open_), p + o * r * .62 + s * r * 1.9 / n + f * r * sin(open_) * .5], [(0, 1, 2, 3)], shade(col, 1.06 if k % 2 else .96), tex="flat")
    m.ball(tuple(p + f * r * .10), r * .30, eye, sub=1, tex="flat")

# ---------------------------------------------------------------- what is picked
def potato(m, at=(0, 0, 0), s=1.0, c="#b08a50", seed=1, rot=0):
    r = random.Random(seed); M = m.xf(at, (0, 0, rot)); n = 12; rows = [(-.33, .06), (-.29, .14), (-.17, .205), (.02, .215), (.19, .19), (.29, .125), (.325, .05)]
    m.loft([[M @ (Vector((x + .02 * sin(i * 77), cos(360 * i / n) * q * 1.02 * (1 + .07 * sin(i * 95 + k * 60)), sin(360 * i / n) * q * .86 * (1 + .06 * cos(i * 130 + k * 40)))) * s) for i in range(n)] for k, (x, q) in enumerate(rows)], lambda k, i: shade(c, 1.0 + .07 * (((i * 7 + k * 5) % 5) / 2 - 1)), tex="dirt")
    for k in range(6): a = r.uniform(20, 160); x = r.uniform(-.20, .20); q = .205; m.ball(tuple(M @ (Vector((x, cos(a) * q * 1.0, sin(a) * q * .86)) * s)), .026 * s, shade(c, .62), (1.3, 1.3, .6), 1, tex="flat")
def onion(m, at=(0, 0, 0), s=1.0, c="#d7a94e", top=True):
    n = 16; P = [(.035, -.215), (.10, -.21), (.20, -.13), (.245, -.01), (.215, .10), (.13, .175), (.065, .215), (.040, .28), (.055, .34)]
    m.loft([[Vector(at) + Vector((cos(360 * i / n) * q * (1.02 if i % 2 else .98), sin(360 * i / n) * q * (1.02 if i % 2 else .98), z)) * s for i in range(n)] for q, z in P], lambda k, i: shade(c, (.86, .96, 1.06, 1.10, 1.02, .92, .84, .76)[k] * (1.05 if i % 2 else .94)), tex="flat")
    if top: [stalk(m, [Vector(at) + Vector((cos(a) * .02, sin(a) * .02, .32)) * s, Vector(at) + Vector((cos(a) * .05, sin(a) * .05, .42)) * s, Vector(at) + Vector((cos(a) * .12, sin(a) * .12, .47)) * s], [.022 * s, .016 * s, .004 * s], shade(c, .78), 4) for a in (20, 150, 260)]
    [stalk(m, [Vector(at) + Vector((cos(a) * .02, sin(a) * .02, -.21)) * s, Vector(at) + Vector((cos(a) * .06, sin(a) * .06, -.27)) * s], [.008 * s, .003 * s], "#e8dcc0", 3) for a in range(0, 360, 45)]
def cabbage(m, at=(0, 0, 0), s=1.0, c="#7ab850", out=8):
    """A pale heart with its leaves wrapped round it, each one curling away at the rim."""
    at = Vector(at); m.ball(tuple(at + UP * .035 * s), .185 * s, mix(c, "#f0f4c0", .58), (1, 1, .90), 2, .03, tex="flat")
    for k, (a, top, q) in enumerate(((10, 66, .205), (130, 62, .210), (250, 64, .208), (70, 46, .228), (190, 42, .232), (310, 48, .230))):
        w = 46; R = [[at + (way(a + da * (1 - .20 * t), -46 + (top + 46) * t * (1 - .10 * (abs(da) / w) ** 2)) * (q + (.045 * t ** 5) + .010 * math.sin(da * .21 + k) * t)) * s for da in (-w, -w * .5, 0, w * .5, w)] for t in (0, .35, .7, .9, 1)]
        m.loft(R, lambda i, j, b=mix(c, "#e4f0a8", .30 if k < 3 else .08): shade(b, (.80, .94, 1.04, 1.18)[i] * (1.03 if j % 2 else .97)), closed=False, tex="flat"); stalk(m, [at + way(a, -46 + (top + 46) * t) * (q + .004) * s for t in (0, .35, .7)], [.013 * s, .009 * s, .003 * s], mix(c, "#f0f4d0", .55), 4)
    for k in range(out): a = 360 / out * k; leaf(m, at + way(a, -52) * .13 * s, a, 20, .30 * s, .30 * s, shade(c, .80 + .06 * (k % 3)), 24, .14, (.35, .95, 1.10, .78), 1.14)
def strawberry(m, at=(0, 0, 0), s=1.0, c="#cf3040", rot=(0, 0, 0)):
    P = [(.0, -.27), (.07, -.24), (.15, -.12), (.205, .02), (.20, .12), (.13, .18), (.02, .185)]; turned(m, P, [shade(c, k) for k in (.84, .94, 1.02, 1.08, 1.04, .96)], at, rot, s, 11); M = m.xf(at, rot)
    for k in range(20): z = -.20 + .29 * (k / 20); q = .205 - 1.7 * (z - .05) ** 2 if z < .05 else .205 - .9 * (z - .05) ** 2; a = k * 137.5; m.ball(tuple(M @ (Vector((cos(a) * q, sin(a) * q, z)) * s)), .011 * s, "#f4d878", (1, 1, 1.5), 1, tex="flat")
    for k in range(6): a = 60 * k; d = Vector((cos(a), sin(a), 0)); u = Vector((-d.y, d.x, 0)); m._add([M @ (v * s) for v in (Vector((0, 0, .20)), d * .11 + u * .05 + UP * .19, d * .22 + UP * .17 + UP * .05 * (k % 2), d * .11 - u * .05 + UP * .19)], [(0, 3, 2, 1)], shade("#5a9a38", 1.08 if k % 2 else .92), tex="flat")
    stalk(m, [M @ (Vector((0, 0, .19)) * s), M @ (Vector((.02, 0, .27)) * s), M @ (Vector((.07, 0, .32)) * s)], [.016 * s, .013 * s, .011 * s], "#6aa848", 5)
def melon(m, at=(0, 0, 0), s=1.0, c="#6f9a3e", stripe="#c8d88a", rot=(0, 0, 0), moon=False):
    M = m.xf(at, rot); n = 16; P = [(-.262, .03), (-.235, .12), (-.14, .225), (.0, .265), (.14, .225), (.235, .12), (.262, .03)]
    m.loft([[M @ (Vector((cos(360 * i / n) * q * (1 if i % 2 else .965), sin(360 * i / n) * q * (1 if i % 2 else .965), z * .94)) * s) for i in range(n)] for z, q in P], lambda k, i: shade(stripe if (i // 2) % 2 else c, (.86, .96, 1.04, 1.06, 1.02, .94)[k]), tex="flat"); stalk(m, [M @ (Vector((0, 0, .24)) * s), M @ (Vector((.02, .01, .31)) * s), M @ (Vector((.09, .02, .35)) * s)], [.026 * s, .018 * s, .015 * s], "#6a8a3a", 5)
    if moon: [m.ball(tuple(M @ (way(a, e) * .262 * s)), q * s, "#eafcf4", (1, 1, 1), 1, mat="glow") for a, e, q in ((20, 30, .022), (70, -5, .016), (130, 40, .018), (200, 12, .024), (255, 46, .015), (300, 4, .020), (340, -20, .014))]
def apple(m, at=(0, 0, 0), s=1.0, c="#3a2c48", leafy=True, rot=(0, 0, 0), n=12):
    P = [(.035, -.20), (.10, -.225), (.19, -.16), (.245, -.02), (.235, .11), (.16, .19), (.075, .185), (.02, .145)]; turned(m, P, [shade(c, k) for k in (.80, .90, 1.0, 1.12, 1.24, 1.10, .80)], at, rot, s, n); M = m.xf(at, rot); stalk(m, [M @ (Vector((0, 0, .14)) * s), M @ (Vector((.015, 0, .24)) * s), M @ (Vector((.05, 0, .32)) * s)], [.013 * s, .012 * s, .016 * s], "#6a4a2c", 5); m.ball(tuple(M @ (Vector((-.13, -.15, .10)) * s)), .036 * s, shade(mix(c, "#ffffff", .45), 1), (1, .5, 1.3), 2, tex="flat")
    if leafy: leaf(m, M @ (Vector((.02, 0, .25)) * s), 25, 20, .24 * s, .13 * s, "#5f8a3a", 50)
def hop(m, at=(0, 0, 0), s=1.0, c="#a4c860"):
    """A cone of papery scales, hanging."""
    at = Vector(at)
    for k in range(6):
        z = -.05 * k; q = (.045, .078, .085, .078, .058, .030)[k]
        for i in range(5): a = 72 * i + 36 * (k % 2); d = Vector((cos(a), sin(a), 0)); u = Vector((-d.y, d.x, 0)); m._add([at + v * s for v in (d * q * .55 + UP * (z + .03) + u * q * .55, d * q * .55 + UP * (z + .03) - u * q * .55, d * q * 1.05 - u * q * .42 + UP * (z - .035), d * q * 1.0 + UP * (z - .062), d * q * 1.05 + u * q * .42 + UP * (z - .035))], [(0, 1, 2, 3, 4)], shade(c, .90 + .05 * ((i + k) % 4)), tex="flat")
def beet(m, at=(0, 0, 0), s=1.0, c="#8a2c50"):
    turned(m, [(.0, -.40), (.012, -.33), (.05, -.22), (.17, -.12), (.225, .0), (.19, .10), (.09, .155), (.03, .16)], [shade(c, k) for k in (.8, .85, .92, 1.0, 1.10, 1.04, .9)], at, (0, 0, 0), s, 12); [(stalk(m, bend([Vector(at) + way(a, 80) * .15 * s, Vector(at) + way(a, 72) * .28 * s, Vector(at) + way(a, 62) * .38 * s], 1), .016 * s, "#b84468", 4), leaf(m, Vector(at) + way(a, 65) * .33 * s, a, 62, .26 * s, .15 * s, "#4f8a3a", 70)) for a in (30, 110, 200, 290)]

# ---------------------------------------------------------------- herbs, as they're picked and as they stand
def h_moss(m, at, s, c, ripe=True):
    """A cushion of small round leaves."""
    at = Vector(at); m.ball(tuple(at + UP * .03 * s), .13 * s, shade(c, .62), (1, 1, .62), 1, .08, tex="flat")
    for k in range(26 if ripe else 15): a = k * 137.5; e = 86 - 78 * (k / 26) ** .6; d = way(a, e); p = at + Vector((d.x * .145, d.y * .145, d.z * .105 + .02)) * s; m.ball(tuple(p), (.040 - .008 * (k % 3)) * s, shade(c, .84 + .09 * (k % 4)), (1, 1, .62), 1, tex="flat")
    if ripe: [(stalk(m, [at + way(a, 70) * .08 * s, at + way(a, 78) * (.24 + .02 * (a % 3)) * s], .005 * s, "#b87a4a", 3), m.ball(tuple(at + way(a, 78) * (.25 + .02 * (a % 3)) * s), .017 * s, "#d8a05a", (1, 1, 1.4), 1, tex="flat")) for a in (10, 85, 170, 240, 310)]
def h_bitter(m, at, s, c, ripe=True):
    """Toothed leaves in a ring, and spikes of small yellow flowers."""
    at = Vector(at); [leaf(m, at + UP * .01, 51 * k + 10, 34 + 12 * (k % 2), .24 * s, .10 * s, shade(c, .84 + .07 * (k % 3)), 62, .25, (.25, .9, .45, .75, .04)) for k in range(7)]
    for a, h in (((0, .40), (130, .33), (235, .29)) if ripe else ((0, .18),)): p = at + Vector((cos(a) * .03, sin(a) * .03, 0)) * s; stalk(m, [p, p + (UP * h * .6 + way(a) * .02) * s, p + (UP * h + way(a) * .05) * s], [.012 * s, .010 * s, .005 * s], shade(c, .72), 4); [m.ball(tuple(p + (UP * (h * .48 + .030 * j) + way(a) * (.02 + .004 * j) + way(j * 137) * .024) * s), .019 * s, "#f0d048" if ripe else shade(c, 1.2), sub=1, tex="flat") for j in range(int(h * 20) if ripe else 3)]
def h_thyme(m, at, s, c, ripe=True):
    """Many thin sprigs with leaves like grains, and lilac at the tips."""
    at = Vector(at)
    for k in range(9 if ripe else 6):
        a = k * 137.5; e = 82 - 5.5 * k; h = (.30 if ripe else .19) - .008 * k; q = [at + way(a, e) * h * t * s + UP * -.05 * t * t * (k / 9) * s for t in (.05, .55, 1)]; stalk(m, q, [.008 * s, .006 * s, .003 * s], "#8a7a68", 3)
        for j in range(5 if ripe else 3): p = q[0].lerp(q[2], .28 + .14 * j); b = a + 90 * (j % 2) + 45; [m._add([p, p + way(b + o, 30) * .030 * s + way(b + o + 90) * .012 * s, p + way(b + o, 30) * .055 * s, p + way(b + o, 30) * .030 * s - way(b + o + 90) * .012 * s], [(0, 3, 2, 1)], shade(c, 1.08 if j % 2 else .90), tex="flat") for o in (0, 180)]
        if ripe: m.ball(tuple(q[2]), .020 * s, "#c0a0dc", (1, 1, 1.3), 1, tex="flat")
def h_ember(m, at, s, c, ripe=True):
    """The leaves are nothing much. The root is warm."""
    at = Vector(at); z = .10 if ripe else .02; turned(m, [(.012, -.20), (.045, -.10), (.075, .0), (.060, .045), (.02, .06)], [shade(c, .80), c, shade(c, 1.15), shade(c, .9)], tuple(at + UP * z * s), (0, 0, 0), s, 9)
    if ripe: [m.ball(tuple(at + (UP * (z + h) + way(a) * q) * s), .013 * s, "#ffb040", (1, 1, .6), 1, mat="glow") for a, h, q in ((30, -.02, .070), (150, .01, .074), (265, -.04, .062), (330, .02, .068))]
    for k in range(6): a = 60 * k + 15; p = at + UP * (z + .05) * s; e = 70 - 8 * (k % 3); q = [p, p + way(a, e) * .10 * s, p + way(a, e - 14) * .19 * s]; stalk(m, q, [.011 * s, .009 * s, .006 * s], "#a83a2c", 4); leaf(m, q[1], a, e - 8, (.20 if ripe else .13) * s, .085 * s, mix("#5a6a34", c, .30), 55)
def h_dream(m, at, s, c, ripe=True):
    """Caps, one bigger than the next. Don't lick your fingers."""
    at = Vector(at)
    for x, y, q, h in (((0, 0, 1.0, .23), (.095, -.035, .66, .13), (-.075, -.065, .52, .09), (-.05, .09, .60, .15)) if ripe else ((0, 0, .60, .11), (.06, -.03, .40, .06), (-.05, .04, .34, .05))):
        p = at + Vector((x, y, 0)) * s; stalk(m, [p, p + Vector((.008, 0, h * .55)) * s, p + UP * h * s], [.030 * q * s, .022 * q * s, .020 * q * s], "#efe4ee", 7); turned(m, [(.028, .000), (.098, -.022), (.110, -.004), (.094, .042), (.055, .078), (.006, .092)], ["#d8c4e4", shade(c, .80), c, shade(c, 1.10), shade(c, 1.22)], tuple(p + UP * h * s), (4, 6, 0), s * q, 11); [m.ball(tuple(p + (UP * (h + zz * q) + way(b) * rr * q) * s), .013 * q * s, "#f4ecff", (1, 1, .6), 1, tex="flat") for b, rr, zz in ((20, .085, .052), (110, .07, .066), (190, .095, .036), (280, .078, .058), (330, .03, .090))]
def h_frost(m, at, s, c, ripe=True):
    """Pale leaves, and stars of ice."""
    at = Vector(at); [leaf(m, at + UP * .01, 60 * k, 30 + 10 * (k % 2), .20 * s, .066 * s, mix("#8fb4a8", c, .30), 50, .30) for k in range(6)]
    for a, e, h in (((0, 88, .31), (75, 66, .25), (195, 62, .26), (300, 68, .22)) if ripe else ((0, 86, .16), (150, 66, .12))): q = at + way(a, e) * h * s; stalk(m, [at, at + way(a, e + 6) * h * .5 * s, q], [.010 * s, .008 * s, .006 * s], "#8fb0a8", 4); (flower(m, q, a, max(35, e - 12), .082 * s, 6, mix(c, "#ffffff", .42), "#f8fcd8", 22) if ripe else m.ball(tuple(q), .024 * s, mix(c, "#ffffff", .3), (1, 1, 1.5), 1, tex="flat"))
def h_fern(m, at, s, c, ripe=True):
    """Fronds with leaves down both sides. The young ones are still rolled up."""
    at = Vector(at)
    for k in range(6 if ripe else 3):
        a = 60 * k + 8; L = (.30 + .03 * (k % 3)) * (1 if ripe else .6); P = [at + (way(a) * L * t * .95 + UP * (.16 * math.sin(math.pi * min(1, t * .78)) + .01)) * s for t in (0, .25, .5, .75, 1)]; stalk(m, P, [.009 * s, .008 * s, .006 * s, .004 * s, .002 * s], shade(c, .60), 3); u = Vector((-sin(a), cos(a), 0))
        for j in range(1, 9): t = j / 9 * .96 + .04; i = min(3, int(t * 4)); p = P[i].lerp(P[i + 1], t * 4 - i); f = (P[i + 1] - P[i]).normalized(); w = .075 * math.sin(math.pi * (.12 + .84 * t)) * s * (1 if ripe else .6); [m._add([p, p + f * .030 * s + o * u * w - UP * w * .25, p + f * .042 * s][::-int(o)], [(0, 1, 2)], shade(c, (.90 if o > 0 else 1.06) * (.9 + .2 * t)), tex="flat") for o in (-1, 1)]
    for a, h in ((95, .20), (250, .16)): q = [at + (UP * h * t + way(a) * .03 * t) * s for t in (0, .5, 1)]; stalk(m, q + [q[2] + (way(a) * .035 + UP * .012) * s, q[2] + (way(a) * .042 - UP * .022) * s, q[2] + (way(a) * .012 - UP * .020) * s], [.010 * s, .010 * s, .009 * s, .008 * s, .007 * s, .004 * s], shade(c, .92), 4)
def h_bell(m, at, s, c, ripe=True):
    """Bells on a bent stem. They're said to ring at dusk. Nobody has stayed quiet enough to hear."""
    at = Vector(at); [leaf(m, at + UP * .01, 72 * k + 30, 46, .24 * s, .070 * s, shade("#5a7a54", .9 + .08 * (k % 2)), 70, .30) for k in range(5)]
    for a, h in (((20, .36), (150, .30), (265, .33)) if ripe else ((20, .19),)):
        q = bend([at, at + (UP * h * .75 + way(a) * .03) * s, at + (UP * h + way(a) * .10) * s, at + (UP * h * .90 + way(a) * .20) * s], 2); stalk(m, q, [.011 * s] + [.008 * s] * (len(q) - 2) + [.004 * s], "#6a8a5c", 4)
        for j, i in enumerate((-1, -3, -5) if ripe else (-1,)): p = Vector(q[i]) - UP * .012 * s; o = (.80, 1.0, .9)[j] * s; turned(m, [(.010, .020), (.032, .008), (.040, -.028), (.046, -.050), (.062, -.066), (.040, -.056)], [shade(c, .92), c, shade(c, 1.08), shade(c, 1.20), shade(c, .6)], tuple(p), (8 * cos(a), 8 * sin(a), 0), o, 7); m.ball(tuple(p - UP * .056 * o), .012 * o, "#f4e08a", sub=1, tex="flat")
HERBS = dict(mossleaf=(h_moss, "#5f8a3a"), bitterwort=(h_bitter, "#7c9a2e"), silverthyme=(h_thyme, "#a8c4b4"), emberroot=(h_ember, "#c05a2c"), dreamcap=(h_dream, "#8a6ab0"), frostbloom=(h_frost, "#7ab8d8"), moonfern=(h_fern, "#a8c8d8"), evenbell=(h_bell, "#8a7ac0"))

# ---------------------------------------------------------------- the rest, as they stand in the bed
def p_potato(m, at, s, ripe):
    at = Vector(at)
    for k in range(6): a = 60 * k + 12; e = 66 - 12 * (k % 3); q = [at, at + way(a, e) * .14 * s, at + way(a, e - 22) * .25 * s]; stalk(m, q, [.012 * s, .010 * s, .006 * s], "#5f8a3c", 4); [leaf(m, q[1].lerp(q[2], t), a + o, 26, .12 * s, .080 * s, shade("#4f8a3a", .88 + .08 * ((k + j) % 3)), 60) for j, (t, o) in enumerate(((.05, 68), (.1, -68), (.95, 0)))]
    if ripe: [flower(m, at + way(a, 72) * .31 * s, a, 60, .044 * s, 5, "#e8dcf4", "#f0b830") for a in (40, 165, 280)]; [potato(m, tuple(at + way(a) * .115 * s + UP * .012 * s), .15 * s, "#c09a5c", int(a), a * 2) for a in (100, 335)]
def p_onion(m, at, s, ripe, c="#d7a94e", g="#5a9a56"):
    at = Vector(at)
    if ripe: onion(m, tuple(at + UP * .045 * s), .38 * s, c, False)
    for k in range(6): a = 137.5 * k; e = 84 - 6 * k; h = (.34 - .018 * k) * s; z = at + UP * (.13 if ripe else .0) * s; P = [z, z + way(a, e) * h * .55, z + way(a, e - 8) * h] + ([z + way(a, e - 16) * h * 1.08 + way(a) * .05 * s - UP * .05 * s] if k in (2, 4) else []); stalk(m, P, [.017 * s, .016 * s, .009 * s, .003 * s][:len(P)] if len(P) == 4 else [.017 * s, .015 * s, .002 * s], shade(g, .88 + .08 * (k % 3)), 5)
def p_cabbage(m, at, s, ripe):
    if ripe: cabbage(m, tuple(Vector(at) + UP * .075 * s), .46 * s)
    else: [leaf(m, Vector(at) + UP * .01, 51 * k, 52 - 6 * (k % 2), .19 * s, .13 * s, shade("#7ab850", .86 + .07 * (k % 3)), 55, .22, (.25, .95, 1.05, .5)) for k in range(7)]
def p_strawberry(m, at, s, ripe):
    at = Vector(at)
    for k in range(9 if ripe else 6): a = 137.5 * k; e = 78 - 6.5 * k; q = at + way(a, e) * (.17 if ripe else .13) * s; stalk(m, [at, q], [.008 * s, .006 * s], "#7aa850", 3); [leaf(m, q, a + o, 14, .088 * s, .080 * s, shade("#4f9a3e", .86 + .07 * ((k + i) % 3)), 40, .2, (.3, 1, .8, .1)) for i, o in enumerate((-72, 0, 72))]
    if ripe: [strawberry(m, tuple(at + way(a) * .145 * s + UP * .035 * s), .20 * s, rot=(-68 * sin(a), 68 * cos(a), 0)) for a in (15, 100, 195, 285)]; [flower(m, at + way(a, 58) * .19 * s, a, 65, .036 * s, 5, "#fbf8f0", "#f0c030") for a in (60, 240)]
def p_hops(m, at, s, ripe):
    """Up a pole, always the same way round."""
    at = Vector(at); H = .72 if ripe else .46; stalk(m, [at - UP * .02, at + UP * .78], [.013, .010], "#a87f4a", 6); n = int(H * 26); P = [at + Vector((cos(k * 62) * .024, sin(k * 62) * .024, H * k / n)) for k in range(n + 1)]; stalk(m, P, .007, "#6a9a3c", 4)
    for k in range(2, n, 2): a = k * 62; leaf(m, P[k], a, 24, .105 * s, .095 * s, shade("#5f9a3a", .86 + .07 * (k % 3)), 62, .2, (.25, 1, .85, .05))
    if ripe: [hop(m, tuple(P[k] + way(k * 62 + 40) * .062 * s), .62 * s) for k in range(5, n, 3)]
def p_melon(m, at, s, ripe, moon=False):
    at = Vector(at); g = "#5f8f86" if moon else "#5a8a3c"; q = bend([at + Vector((-.10, -.06, .01)) * s, at + Vector((-.02, .05, .035)) * s, at + Vector((.07, -.02, .02)) * s, at + Vector((.12, .06, .01)) * s], 2); stalk(m, q, .009 * s, shade(g, .85), 4)
    for k, i in enumerate(range(0, len(q), 1 if ripe else 2)): a = 137.5 * k; p = Vector(q[i]); z = p + (UP * .085 + way(a) * .03) * s; stalk(m, [p, z], .006 * s, g, 3); leaf(m, z, a, 12, .135 * s, .135 * s, shade(g, .88 + .08 * (k % 3)), 45, .18, (.45, 1.0, .62, .85, .06))
    if ripe: melon(m, tuple(at + Vector((.01, -.035, .072)) * s), .29 * s, *(("#8ac0a8", "#c4e8d8") if moon else ("#6f9a3e", "#c8d88a")), (74, 0, 30 + 60 * (at.y > 0)), moon)
    else: flower(m, at + Vector((.03, 0, .10)) * s, 30, 70, .042 * s, 5, "#f4d050" if not moon else "#d8f4f0", "#f0a830")
def p_apple(m, at, s, ripe):
    """A tree the length of an arm. It takes itself very seriously."""
    at = Vector(at); H = .30 if ripe else .20; stalk(m, [at - UP * .02, at + Vector((.012, 0, H * .5)), at + UP * H], [.020, .015, .010], "#4a3a30", 6); c = "#4a5a3a"
    for k, (x, y, z, r) in enumerate(((0, 0, .055, .085), (.070, .012, .0, .060), (-.066, .02, .005, .062), (.0, -.066, .0, .058), (.01, .070, .0, .056))[:5 if ripe else 3]): p = at + Vector((x, y, H + z)) * 1.0; stalk(m, [at + UP * H * .7, p], [.009, .005], "#4a3a30", 4); m.ball(tuple(p), r * .82, shade(c, .66), (1, 1, .85), 1, .06, tex="flat"); [leaf(m, p + way(137.5 * j, 62 - 14 * j) * r * .62, 137.5 * j, 40 - 9 * j, r * .95, r * .55, shade(c, .92 + .10 * (j % 3)), 50, wide=(.3, 1, .05)) for j in range(6)]
    if ripe: [apple(m, tuple(at + Vector((cos(a) * q, sin(a) * q, H + z))), .135, "#4a3860", False, n=7) for a, q, z in ((20, .115, -.035), (140, .11, -.02), (255, .118, -.04), (320, .06, .115), (85, .055, .10))]
PLANTS = dict(potato=p_potato, onion=p_onion, cabbage=p_cabbage, strawberry=p_strawberry, hops=p_hops, melon=p_melon, moon_melon=lambda m, at, s, ripe: p_melon(m, at, s, ripe, True), la_onion=lambda m, at, s, ripe: p_onion(m, at, s, ripe, "#f0bc2c", "#5f9a7a"), black_apple=p_apple)
for _n, (_f, _c) in HERBS.items(): PLANTS[_n] = lambda m, at, s, ripe, f=_f, c=_c: f(m, at, s * (1.0 if ripe else .80), c, ripe)

# ---------------------------------------------------------------- and what grows when nobody's looking
def dock(m, p, q=1.0): [leaf(m, p, 60 * k + 20, 56 - 10 * (k % 3), .26 * q, .095 * q, shade("#6a8a34", .84 + .07 * (k % 4)), 74, .24) for k in range(6)]; stalk(m, [p, p + UP * .36 * q], [.012 * q, .006 * q], "#8a5a3a", 4); [m.ball(tuple(p + UP * (.20 + .024 * j) * q + way(j * 137) * .018 * q), .018 * q, "#a8603a", sub=1, tex="flat") for j in range(7)]
def dandelion(m, p, q=1.0, clock=False): [leaf(m, p, 45 * k, 18 + 8 * (k % 2), .19 * q, .066 * q, shade("#5f8f34", .86 + .06 * (k % 3)), 34, .2, (.2, .8, .35, .95, .04)) for k in range(8)]; stalk(m, [p, p + Vector((.012, .0, .13)) * q, p + Vector((.0, .012, .24)) * q], .008 * q, "#9ab068", 4); m.ball(tuple(p + Vector((0, .012, .25)) * q), (.052 if clock else .040) * q, "#f0f0ea" if clock else "#f4c828", (1, 1, .95 if clock else .55), 1, .12, tex="flat")
def thistle(m, p, q=1.0):
    stalk(m, [p, p + UP * .30 * q], [.014 * q, .010 * q], "#6f8a4c", 5); [leaf(m, p + UP * (.03 + .035 * k) * q, 137.5 * k, 30, .15 * q, .052 * q, shade("#6f8f50", .86 + .08 * (k % 3)), 30, .4, (.4, .9, .3, .8, .03)) for k in range(6)]; m.ball(tuple(p + UP * .325 * q), .036 * q, "#6f8a4c", (1, 1, 1.1), 1, tex="flat")
    [m._add([p + (UP * .34 + way(60 * k) * .026) * q, p + (UP * .34 + way(60 * k + 60) * .026) * q, p + (UP * .405 + way(60 * k + 30) * .036) * q], [(0, 1, 2)], "#b060b8" if k % 2 else "#c878cc", tex="flat") for k in range(6)]
def tuft(m, p, q=1.0): [m._add([p - Vector((-sin(a), cos(a), 0)) * .010 * q, p + Vector((-sin(a), cos(a), 0)) * .010 * q, p + way(a, e) * h * q], [(0, 1, 2)], c, tex="flat") for a, e, h, c in ((10, 78, .26, "#8aa040"), (90, 66, .22, "#9ab04c"), (170, 74, .28, "#7a9038"), (250, 62, .20, "#93a848"), (320, 70, .24, "#849a3c"))]
