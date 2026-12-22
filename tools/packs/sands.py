"""Models of the Long Dry: the walled city of Tamarisk, its desert, the canyon, the dig and the Waiting City."""
import math, random
from blender_lib import *
import nature
D = dye
STONE = D("#d9bb8c", "ashlar"); STONE2 = D("#c9a878", "ashlar"); PALE = D("#ead6ac", "ashlar"); ADOBE = D("#e2c394", "plaster"); ADOBE2 = D("#cda874", "plaster")
FLESH = D("#d8ba8a", "plaster"); FLESH2 = D("#e6cc9e", "plaster"); RED = D("#b9693c", "rock"); RED2 = D("#a4552f", "rock"); RED3 = D("#cf8a55", "rock"); SANDR = D("#d6b27a", "rock"); BONE = D("#e6dcc0", "plaster"); SALT = D("#eef0ee", "rock"); SALT2 = D("#dcdfe0", "rock")
WOOD = D("#8a6238", "grain"); DARK = D("#5f4026", "grain"); PALMW = D("#9a7a50", "bark"); GOLD = D("#d9a83a", "metal"); BRASS = D("#c08a3a", "metal"); IRON = D("#54565a", "metal")
CRIMSON = D("#b5403a", "cloth"); INDIGO = D("#37508f", "cloth"); SAFFRON = D("#e0a236", "cloth"); TEAL = D("#2f8a84", "cloth"); CREAM = D("#f0e4c8", "cloth"); PLUM = D("#7a3a62", "cloth")
CLAY = D("#c07a4e", "plaster"); CLAY2 = D("#a8623c", "plaster"); GREEN = D("#6f9a3c", "leaves"); SAGE = "#8a9a5a"; TURQ = "#3fb8b0"
def rad(a): return math.radians(a)
def on(a, r, z=0): return (math.cos(a)*r, math.sin(a)*r, z)

def cloth(m, a, b, c, d, col, sag=.18, n=4, stripes=None):
    """A sagging piece of cloth between four corners, with stripes from a-b to d-c."""
    rows = []
    for i in range(n+1):
        t = i/n; row = []
        for j in range(7):
            s = j/6; p = [(a[k]*(1-s)+b[k]*s)*(1-t)+(d[k]*(1-s)+c[k]*s)*t for k in range(3)]; p[2] -= sag*(1-(2*t-1)**2)*(1-.35*(2*s-1)**2); row.append(Vector(p))
        rows.append(row)
    m.loft(rows, (lambda k, i: stripes[i % len(stripes)]) if stripes else col, closed=False, tex="cloth"); m.loft([[p-Vector((0, 0, .012)) for p in reversed(r)] for r in rows], shade(col, .7), closed=False, tex="cloth")
def frond(m, base, a, L, w, up, droop, col):
    ca, sa = math.cos(a), math.sin(a); R = []
    for k in range(6):
        t = k/5; q = L*t; z = base[2]+up*math.sin(t*2.0)-droop*t*t; ww = w*math.sin(math.pi*min(1, .14+t*.93))+.01; c = Vector((base[0]+ca*q, base[1]+sa*q, z)); s = Vector((-sa, ca, 0)); R.append([c-s*ww+Vector((0, 0, -ww*.6)), c, c+s*ww+Vector((0, 0, -ww*.6))])
    m.loft(R, lambda k, j: shade(col, 1.10-.09*k+(.08 if j else -.05)), closed=False, tex="fur")
def datepalm(m, h=3.6, lean=.35, dates=True, seed=0):
    m.ao = .5; P = [(0, 0, 0), (lean*.05, 0, h*.25), (lean*.25, 0, h*.5), (lean*.6, 0, h*.78), (lean, 0, h)]; nature.trunk(m, P, [.22, .16, .14, .13, .15], PALMW, 8, .3)
    for k in range(int(h*4)): t = k/(h*4); m.ring((lean*t**1.9, 0, .2+t*(h-.25)), .155-.02*t, .022, shade(PALMW, .85+.15*(k % 2)), 7, 4, (0, 8*t, 0))
    for i in range(13): a = i*2.399+seed; frond(m, (lean, 0, h+.02), a, 1.55-.12*(i % 3), .21, .42-.10*(i % 4), .55+.42*(i % 3), GREEN if i % 2 else "#5f8a34")
    if dates:
        for a in (.5, 2.4, 4.6): x, y = lean+math.cos(a)*.22, math.sin(a)*.22; m.cyl((x, y, h-.28), .02, .02, .35, "#c98a3a", 4); [m.ball((x+m.rng.uniform(-.08, .08), y+m.rng.uniform(-.08, .08), h-.48+m.rng.uniform(-.12, .10)), .05, "#a8542a", (1, 1, 1.3)) for _ in range(9)]
def rings(rx, ry, n, rng, rough): return [1+rng.uniform(-rough, rough) for _ in range(n)]
def mesa(m, rx, ry, h, seed, n=13, cap=None):
    """A flat-topped rock in bands, each a little further in or out than the last."""
    m.smooth = 28; m.jit = .05; m.ao = .5; m.aod = .9; m.grad = (.80, 1.10); R = random.Random(seed); f = rings(rx, ry, n, R, .16); L = []; C = []; z = -.15; k = 1.06; cols = [RED2, RED, RED3, RED, RED2, SANDR, RED]; i = R.randint(0, 6)
    while z < h:
        t = max(.0, min(1, z/h)); step = R.uniform(.45, 1.0); k2 = 1.06-.34*t+R.uniform(-.05, .05)
        for zz in (z, min(h, z+step*.84)): L.append([Vector((math.cos(2*math.pi*(j+.5)/n)*rx*f[j]*k2*(1+R.uniform(-.02, .02)), math.sin(2*math.pi*(j+.5)/n)*ry*f[j]*k2, zz+R.uniform(-.03, .03))) for j in range(n)]); C.append(cols[i % 7])
        z += step; i += 1
    L.append([p*.55+Vector((0, 0, p.z*.45+.12)) for p in L[-1]]); m.loft(L, C, tex="rock")
    for q in range(5): a = R.uniform(0, 6.28); nature.stoneball(m, (math.cos(a)*rx*1.0, math.sin(a)*ry*1.0, .1), R.uniform(.25, .55), RED if q % 2 else RED2, (1, 1, .8), 5, 1)
def column(m, h, broken=False):
    m.box((0, 0, .12), (.86, .86, .24), STONE2); m.cyl((0, 0, .24), .36, .33, .16, PALE, 12, base=True)
    n = int((h-.8)/.55)
    for k in range(n): m.cyl((.0 if not broken or k < n-1 else .05, 0, .40+k*.55), .30-.008*k, .295-.008*k, .54, STONE if k % 2 else PALE, 12, (0, 0, 0) if not broken or k < n-1 else (7, 5, 0), base=True)
    z = .40+n*.55
    if not broken: m.lathe([(.27, z), (.42, z+.22), (.44, z+.30)], [GOLD, PALE], 12); m.box((0, 0, z+.38), (.92, .92, .16), STONE2)
def tamarisk(m):
    m.smooth = 62; m.ao = .45; m.grad = (.80, 1.08); c = "#7a5a44"
    for a, l in ((.3, .5), (2.5, .42), (4.5, .46)):
        x, y = math.cos(a), math.sin(a); nature.trunk(m, [(x*.05, y*.05, 0), (x*l*.35, y*l*.35, .55), (x*l*.75, y*l*.75, 1.15), (x*l*1.15, y*l*1.15, 1.65)], [.15, .10, .08, .04], c, 7, .3)
    for x, y, z, r, k in ((0, 0, 2.05, .74, 1.0), (.62, .22, 1.72, .56, .94), (-.56, .30, 1.76, .55, 1.05), (.02, -.62, 1.68, .54, .98)): nature.clump(m, (x, y, z), r, shade("#a9b08a", k), .84, .16)
    for i in range(22): a = i*2.4; r = .5+.45*m.rng.random(); m.ball((math.cos(a)*r, math.sin(a)*r, 1.75+m.rng.uniform(-.1, .72)), .085, "#dc9ab0" if i % 3 else "#eab8c6", (1, 1, 1.5), 1, .2)
def tent(m, r, h, c1, c2, n=8, wall=.95):
    """A round pavilion with a striped roof, low walls and an open front."""
    W = []; T = []
    for i in range(n*2+1):
        a = rad(-90)+2*math.pi*i/(n*2); s = 1.0 if i % 2 == 0 else .93; W.append((math.cos(a)*r*s, math.sin(a)*r*s))
    for i in range(n*2):
        a, b = W[i], W[i+1]
        if not i in (0, n*2-1): m._add([(a[0], a[1], 0), (b[0], b[1], 0), (b[0], b[1], wall), (a[0], a[1], wall)], [(0, 1, 2, 3), (3, 2, 1, 0)], [c1 if (i//2) % 2 else c2], tex="cloth")
        e = 1.10; m._add([(a[0]*e, a[1]*e, wall-.08), (b[0]*e, b[1]*e, wall-.08), (b[0]*.42, b[1]*.42, wall+(h-wall)*.50), (a[0]*.42, a[1]*.42, wall+(h-wall)*.50), (0, 0, h)], [(0, 1, 2, 3), (3, 2, 4)], [c1 if (i//2) % 2 else c2], tex="cloth")
        m._add([(a[0]*e, a[1]*e, wall-.08), (b[0]*e, b[1]*e, wall-.08), ((a[0]+b[0])/2*e, (a[1]+b[1])/2*e, wall-.30)], [(0, 2, 1), (0, 1, 2)], [c2 if (i//2) % 2 else c1], tex="cloth")
    m.cyl((0, 0, 0), .05, .045, h+.55, DARK, 6, base=True); m.ball((0, 0, h+.60), .09, GOLD); m._add([(0, 0, h+.50), (.55, .05, h+.40), (0, 0, h+.26)], [(0, 1, 2), (2, 1, 0)], c1, tex="cloth")
    for i in range(n): a = 2*math.pi*(i+.5)/n; m.cyl((math.cos(a)*r*1.22, math.sin(a)*r*1.22, .0), .018, .012, .16, DARK, 4, base=True)
def goods(m, x, y, z, w, d, n, cols, r=.09):
    for i in range(n): m.ball((x-w/2+w*((i*.618) % 1), y-d/2+d*((i*.382+.1*(i % 3)) % 1), z), r*m.rng.uniform(.85, 1.1), cols[i % len(cols)], (1, 1, .9), 1, .06)
def stall(m, c1, c2):
    """Two tiles wide: a counter, four posts and a striped awning that hangs over the front."""
    for x in (-.92, .92):
        for y, h in ((-.40, 1.72), (.42, 2.12)): m.cyl((x, y, 0), .045, .04, h, DARK, 6, base=True)
    m.box((0, -.12, .42), (1.72, .62, .84), WOOD); m.box((0, -.12, .87), (1.90, .76, .07), DARK); m.box((0, -.44, .45), (1.70, .02, .62), shade(c1, .92), tex="cloth")
    cloth(m, (-1.04, .52, 2.18), (1.04, .52, 2.18), (1.04, -.58, 1.74), (-1.04, -.58, 1.74), c1, .10, 4, [c1, c2]); m.loft([[Vector((-1.04+i*.347, -.58, 1.74)) for i in range(7)], [Vector((-1.04+i*.347, -.60, 1.52 if i % 2 else 1.60)) for i in range(7)]], lambda k, i: (c1, c2)[i % 2], closed=False, tex="cloth")
    m.loft([[Vector((-1.04+i*.347, -.61, 1.52 if i % 2 else 1.60)) for i in range(7)], [Vector((-1.04+i*.347, -.59, 1.74)) for i in range(7)]], lambda k, i: (c1, c2)[i % 2], closed=False, tex="cloth")
def urn(m, x, y, s, col, band=None):
    m.lathe([(.13*s, 0), (.24*s, .16*s), (.27*s, .34*s), (.20*s, .52*s), (.11*s, .62*s), (.15*s, .70*s), (.10*s, .69*s)], [col, col, band or shade(col, 1.1), col, shade(col, .9), shade(col, .5)], 10, (x, y, 0))
def rug(m, w, l, c, d, e, z=.012):
    m.box((0, 0, z), (w, l, .02), c, tex="cloth"); m.box((0, 0, z+.008), (w*.84, l*.88, .02), d, tex="cloth", ghost=True); m.box((0, 0, z+.016), (w*.70, l*.76, .02), c, tex="cloth", ghost=True)
    for k in (-1, 0, 1): m.box((0, k*l*.24, z+.024), (w*.30, w*.30, .02), e, (0, 0, 45), tex="cloth", ghost=True); m.box((0, k*l*.24, z+.030), (w*.15, w*.15, .02), d, (0, 0, 45), tex="cloth", ghost=True)
    for s in (-1, 1): [m.box((-w/2+w*(i+.5)/9, s*(l/2+.05), .01), (.03, .10, .012), CREAM) for i in range(9)]

def props(P, g):
    def add(f): P["sands_"+f.__name__] = f; return f
    # ------------------------------------------------------------ city walls and landmarks
    @add
    def wall(m):
        m.box((0, 0, .30), (1.0, .56, .60), STONE2, topy=.86); m.box((0, 0, 1.45), (1.0, .42, 1.75), STONE); m.box((0, 0, 2.38), (1.0, .54, .14), PALE); m.box((0, .0, 2.62), (1.0, .34, .36), STONE)
        m.box((-.25, 0, 2.98), (.46, .34, .38), STONE, top=.80); m.box((0, -.215, 1.62), (1.0, .02, .10), TURQ, ghost=True); m.box((0, .215, 1.62), (1.0, .02, .10), TURQ, ghost=True)
    @add
    def tower(m):
        m.cut = 1.4; m.lathe([(1.42, 0), (1.32, .6), (1.18, 3.3), (1.34, 3.5), (1.34, 4.1)], [STONE2, STONE, PALE, STONE], 12); m.lathe([(1.12, 4.1), (1.12, 3.92), (.01, 3.90)], ADOBE2, 12); m.ring((0, 0, 2.5), 1.225, .05, TURQ, 12, 4)
        for i in range(12):
            if i % 2 == 0: a = 2*math.pi*(i+.0)/12; m.box((math.cos(a)*1.26, math.sin(a)*1.26, 4.33), (.24, .50, .46), STONE, (0, 0, math.degrees(a)), top=.8)
        for a in (0, 90, 180, 270): m.box((math.cos(rad(a))*1.24, math.sin(rad(a))*1.24, 1.9), (.10, .16, .62), "#3a2c20", (0, 0, a))
        m.cyl((0, 0, 3.9), .04, .03, 2.3, DARK, 5, base=True); m.loft([[Vector((0, 0, 6.1)), Vector((0, 0, 5.4))], [Vector((.5, .10, 6.0)), Vector((.5, .10, 5.42))], [Vector((.95, -.04, 5.86)), Vector((.95, -.04, 5.62))]], CRIMSON, closed=False, tex="cloth"); m.loft([[Vector((0, 0, 5.4)), Vector((0, 0, 6.1))], [Vector((.5, .10, 5.42)), Vector((.5, .10, 6.0))], [Vector((.95, -.04, 5.62)), Vector((.95, -.04, 5.86))]], CRIMSON, closed=False, tex="cloth")
    @add
    def gate(m):
        """An arch over a road four tiles wide. It stands across x."""
        m.cut = 1.6
        for s in (-1, 1): m.box((s*2.55, 0, 1.7), (1.05, 1.25, 3.4), STONE); m.box((s*2.55, 0, .3), (1.25, 1.45, .6), STONE2); m.box((s*2.55, 0, 3.5), (1.25, 1.45, .24), PALE); [m.box((s*2.55, k*.64, 2.2), (.55, .04, .9), TURQ, ghost=True) for k in (-1, 1)]
        N = 11; pts = [(math.cos(math.pi*i/N)*2.05, 2.05+math.sin(math.pi*i/N)*1.35) for i in range(N+1)]
        for a, b in zip(pts, pts[1:]): m._add([(a[0], y, a[1]) for y in (-.5, .5)]+[(b[0], y, b[1]) for y in (-.5, .5)]+[(a[0], y, 4.1) for y in (-.5, .5)]+[(b[0], y, 4.1) for y in (-.5, .5)], [(0, 1, 3, 2), (0, 2, 6, 4), (3, 1, 5, 7), (4, 6, 7, 5)], [shade(STONE, .8), PALE if int(a[0]*3) % 2 else STONE, PALE if int(a[0]*3) % 2 else STONE, STONE2])
        m.box((0, 0, 4.2), (5.4, 1.2, .26), PALE); m.box((0, -.53, 3.72), (2.3, .08, .46), "#b89a68", tex="ashlar"); [m.box((-1.0+i*.17, -.58, 3.80 if i % 3 else 3.76), (.09, .02, .10), "#5a4428", ghost=True) for i in range(13)]; [m.box((-.9+i*.17, -.58, 3.63), (.09, .02, .09), "#5a4428", ghost=True) for i in range(9)]
        for i in range(7): m.box((-2.4+i*.8, 0, 4.52), (.46, .9, .42), STONE, top=.82)
        m.ball((0, 0, 5.05), .34, GOLD, (1, 1, 1.0), 2); m.cyl((0, 0, 4.3), .3, .2, .5, PALE, 8, base=True)
    @add
    def gnomon(m):
        """The hand of the great sundial. It leans north, as they all do."""
        m.cut = 2.2; m.aod = 1.2; m.cyl((0, 0, -.6), 4.3, 4.1, .95, STONE2, 16, base=True); m.cyl((0, 0, .35), 3.6, 3.5, .30, PALE, 16, base=True)
        def fin(pts, t, c, z=0): m._add([(-t/2, y, h) for y, h in pts]+[(t/2, y, h) for y, h in pts], [tuple(range(len(pts))), tuple(reversed(range(len(pts), 2*len(pts))))]+[(i, len(pts)+i, len(pts)+(i+1) % len(pts), (i+1) % len(pts)) for i in range(len(pts))], c)
        fin([(-3.0, .6), (1.6, .6), (1.6, 4.4), (.7, 5.2), (-.2, 4.6), (-.3, 2.6), (-1.6, 2.6)], 1.3, STONE); fin([(1.6, .6), (2.7, .6), (2.7, 12.6), (1.6, 11.4)], 1.3, STONE); fin([(1.6, 11.4), (.7, 5.2), (1.6, 4.4)], 1.3, STONE)
        fin([(-3.2, .62), (-2.7, .62), (2.75, 12.9), (2.72, 13.4)], .34, GOLD); fin([(2.6, .6), (3.1, .6), (2.9, 13.2), (2.6, 13.2)], 1.5, PALE); m.box((0, 2.75, 12.9), (1.7, .7, .5), GOLD, top=.6)
        for z in (3.4, 5.6, 7.8, 10.0): m.box((0, 2.88, z), (1.62, .5, .22), TURQ if z != 5.6 else CRIMSON)
        m.box((0, -3.55, .75), (1.5, .3, .8), PALE, (18, 0, 0)); [m.box((-.5+i*.2, -3.73, .86-.13*(i % 2)), (.1, .03, .07), "#5a4428", (18, 0, 0), ghost=True) for i in range(6)]
    @add
    def hourstone(m): m.box((0, 0, .10), (.9, .6, .2), STONE2); m.box((0, 0, .85), (.62, .34, 1.5), STONE, top=.8); m.ball((0, -.17, 1.1), .16, GOLD, (1, .35, 1), 2); [m.box((-.12+i*.12, -.185, .62), (.05, .03, .26), "#5a4428") for i in range(3)]
    @add
    def colossus(m):
        """The top third of a very large king. The rest is waiting underneath. He is looking at his wrist."""
        m.cut = 1.8; m.smooth = 50; m.aod = .8; m.ground = False
        m.loft([oval((0, 0, -.4), 2.3, 1.25, 14, 2.6), oval((0, 0, .9), 2.5, 1.3, 14, 2.6), oval((0, .05, 1.9), 2.1, 1.1, 14, 2.4), oval((0, .05, 2.3), .95, .8, 14)], [FLESH, FLESH, FLESH]); m.cyl((0, 0, 2.2), .72, .66, .7, FLESH, 12, base=True)
        m.loft([oval((0, -.05, 2.7), .86, .88, 14, 2.4), oval((0, -.08, 3.3), 1.05, 1.02, 14, 2.4), oval((0, -.02, 4.3), 1.08, 1.05, 14, 2.4), oval((0, .05, 4.9), .95, .95, 14), oval((0, .05, 5.15), .5, .5, 14)], FLESH)
        m.box((0, -1.12, 3.72), (.26, .36, .66), FLESH2, (-8, 0, 0), top=.6); [m.box((s*.42, -1.04, 4.02), (.46, .14, .12), "#7a5f3c") for s in (-1, 1)]; [m.box((s*.42, -1.08, 4.20), (.56, .22, .12), FLESH2, (0, -s*7, 0)) for s in (-1, 1)]; m.box((0, -1.08, 3.20), (.62, .12, .08), "#7a5f3c", (0, 5, 0)); m.lathe([(.46, 2.72), (.40, 2.35), (.16, 1.9)], FLESH, 8, (0, -.75, 0)); [m.box((s*1.08, 0, 3.85), (.18, .42, .62), FLESH2) for s in (-1, 1)]
        m.cyl((0, .05, 4.86), 1.22, 1.22, .24, GOLD, 16, base=True); m._add([(-.07, -.9, 5.1), (.07, -.9, 5.1), (.07, .9, 5.1), (-.07, .9, 5.1), (-.07, .9, 6.3), (.07, .9, 6.3)], [(0, 1, 2, 3), (0, 3, 4), (1, 5, 2), (0, 4, 5, 1), (3, 2, 5, 4)], GOLD)
        m.loft(tube([(-2.3, -.1, 1.0), (-2.75, -1.0, .75), (-1.7, -1.95, 1.35), (-.75, -2.0, 1.75)], [.62, .55, .46, .40], 10), FLESH); m.ring((-1.15, -1.98, 1.58), .46, .10, GOLD, 12, 5, (0, 68, 5)); m.ball((-.35, -2.0, 1.95), .46, FLESH, (1.2, .8, .8), 2); [m.cyl((.05, -2.18+.13*i, 2.02+.03*i), .10, .08, .6, FLESH, 6, (0, 78, 0), base=True) for i in range(4)]
        for x, y, r in ((2.6, -1.4, .6), (3.1, .2, .45), (-3.0, .9, .55), (1.4, -2.1, .35)): nature.stoneball(m, (x, y, .1), r, FLESH, (1, 1, .8), 5, 1)
    @add
    def hand(m):
        """One enormous open hand, sticking out of the sand as if to say: well?"""
        m.smooth = 55; m.loft(tube([(0, .2, -.4), (0, .1, .7), (0, 0, 1.4)], [.62, .55, .50], 10), FLESH); m.loft([oval((0, 0, 1.3), .55, .36, 12, 2.6), oval((0, -.05, 1.9), .82, .34, 12, 2.8), oval((0, -.02, 2.5), .84, .30, 12, 2.8)], FLESH); [m.loft(tube([(-.62+.41*i, -.02, 2.4), (-.68+.45*i, -.10, 2.95), (-.70+.47*i, -.32, 3.35-.06*abs(i-1.5))], [.19, .17, .13], 8), FLESH) for i in range(4)]; m.loft(tube([(.70, -.05, 1.7), (1.15, -.18, 2.05), (1.30, -.36, 2.5)], [.22, .19, .14], 8), FLESH); m.ring((0, .05, 1.1), .60, .08, GOLD, 12, 5)
        nature.stoneball(m, (.9, -.6, .05), .35, FLESH, (1, 1, .7), 5, 1); nature.stoneball(m, (-.9, .3, .05), .45, FLESH, (1, 1, .7), 5, 1)
    @add
    def facade(m):
        """The front of the tomb: steps, four columns and a door that is not in a hurry. Seven wide."""
        m.cut = 1.6; m.aod = .9; m.box((0, .9, 2.4), (7.6, 1.6, 5.0), RED, tex="rock"); m.box((0, .6, 2.1), (6.6, 1.4, 4.2), STONE); m.box((0, -.55, .15), (6.4, 1.3, .3), STONE2); m.box((0, -.1, 4.15), (7.0, 1.7, .36), PALE); m.box((0, -.05, 4.55), (6.4, 1.5, .46), STONE, top=.94)
        for x in (-2.9, -1.55, 1.55, 2.9): m.cyl((x, -.62, .3), .30, .25, 3.45, PALE if abs(x) < 2 else STONE, 12, base=True); m.lathe([(.26, 3.7), (.40, 3.95), (.40, 4.02)], GOLD, 10, (x, -.62, 0)); m.box((x, -.62, .38), (.7, .7, .18), STONE2)
        m.box((0, -.13, 1.65), (2.1, .14, 2.8), "#2a2018"); m.box((0, -.16, 3.18), (2.5, .22, .34), PALE); [m.box((s*1.17, -.16, 1.7), (.26, .22, 2.9), PALE) for s in (-1, 1)]; m.ball((0, -.75, 4.62), .42, GOLD, (1, .4, 1), 2); [m.box((math.cos(rad(a))*.66, -.78, 4.62+math.sin(rad(a))*.66), (.30, .07, .07), GOLD, (0, -a, 0)) for a in range(0, 181, 30)]
        mesa_bits = random.Random(4); [nature.stoneball(m, (s*mesa_bits.uniform(3.5, 4.6), mesa_bits.uniform(-.8, 1.4), mesa_bits.uniform(0, 1.5)), mesa_bits.uniform(.5, 1.1), RED2, (1, 1, 1), 6, 1) for s in (-1, 1) for _ in range(4)]
    # ------------------------------------------------------------ rock, sand and what grows
    P["sands_mesa_a"] = lambda m: mesa(m, 2.5, 2.1, 5.2, 3)
    P["sands_mesa_b"] = lambda m: mesa(m, 1.9, 2.3, 4.0, 11)
    P["sands_mesa_c"] = lambda m: mesa(m, 3.0, 2.4, 6.8, 23)
    P["sands_pillar"] = lambda m: mesa(m, .85, .8, 4.6, 8, 9)
    @add
    def arch(m):
        m.smooth = 28; m.jit = .05; N = 9; pts = [Vector((math.cos(math.pi*i/N)*2.6, .12*math.sin(i*2), max(-.2, math.sin(math.pi*i/N)*3.5))) for i in range(N+1)]; pts[0].z = pts[-1].z = -.3; m.loft(tube(pts, [(1.05, .95), (.90, .85), (.80, .72), (.70, .64), (.66, .66), (.68, .72), (.72, .70), (.80, .76), (.95, .90), (1.15, 1.0)], 9, side=(0, 1, 0)), lambda k, i: (RED, RED3, RED2, RED)[(k+i//4) % 4], tex="rock")
        for x in (-3.4, 3.5, 2.2): nature.stoneball(m, (x, .7, .15), .55, RED2, (1, 1, .8), 6, 1)
    @add
    def rocks(m): m.smooth = 32; nature.stoneball(m, (0, 0, .32), .62, RED, (1, .9, .8), 7); nature.stoneball(m, (.55, .3, .14), .32, RED3, (1, 1, .8), 5, 1); nature.stoneball(m, (-.5, -.32, .1), .25, RED2, (1, 1, .8), 5, 1)
    @add
    def pebbles(m): m.smooth = 34; [m.ball((m.rng.uniform(-.38, .38), m.rng.uniform(-.38, .38), .02), m.rng.uniform(.03, .09), shade(RED if k % 2 else SANDR, m.rng.uniform(.85, 1.1)), (1, .85, .6), 1, .2, tex="rock") for k in range(7)]
    @add
    def cactus(m):
        m.smooth = 50; c = "#5f8a4a"; m.loft(tube([(0, 0, 0), (0, 0, .7), (.02, 0, 1.7), (.02, 0, 2.1), (.02, 0, 2.22)], [.17, .20, .19, .13, .02], 9), lambda k, i: shade(c, .86 if i % 2 else 1.08)); m.loft(tube([(.1, 0, .9), (.48, .04, .95), (.56, .05, 1.35), (.56, .05, 1.62), (.56, .05, 1.70)], [.10, .12, .125, .09, .015], 7), lambda k, i: shade(c, .86 if i % 2 else 1.05)); m.loft(tube([(-.1, 0, .6), (-.42, -.03, .66), (-.48, -.03, 1.0), (-.48, -.03, 1.2), (-.48, -.03, 1.27)], [.09, .105, .11, .08, .015], 7), lambda k, i: shade(c, .86 if i % 2 else 1.05)); [m.ball((x, y, z), .07, "#e05a7a", (1, 1, .7)) for x, y, z in ((.02, 0, 2.24), (.56, .05, 1.72))]
    @add
    def prickly(m): [m.ball((x, y, z), r, shade("#6f9a50", k), (1, .28, 1.2), 1, rot=(0, t, a)) for x, y, z, r, t, a, k in ((0, 0, .24, .24, 0, 10, 1), (.22, .05, .55, .20, 24, 30, 1.08), (-.2, .0, .52, .19, -26, -20, .94), (.34, .1, .86, .15, 10, 50, 1.02), (-.02, -.04, .66, .17, 4, 80, 1.1), (.3, -.2, .18, .16, 20, -50, .9))]; [m.ball((x, y, z), .05, "#c8405a", (1, 1, 1.3)) for x, y, z in ((.32, .06, .76), (-.28, 0, .74), (.4, .12, 1.03), (0, -.05, .86), (.1, .02, .80))]
    @add
    def scrub(m):
        m.ao = 0; m.smooth = 0
        for i in range(16): nature.blade(m, m.rng.uniform(-.16, .16), m.rng.uniform(-.16, .16), m.rng.uniform(.18, .42), .020, i*2.4, m.rng.uniform(.10, .26), ("#b5a25a", "#a08f4c", "#c4b06a")[i % 3])
    @add
    def thorn(m): m.ao = .3; [nature.limb(m, (0, 0, .02), (math.cos(i*1.1)*m.rng.uniform(.3, .5), math.sin(i*1.1)*m.rng.uniform(.3, .5), m.rng.uniform(.3, .62)), .030, .008, "#8a7252", .2) for i in range(9)]; nature.sprigs(m, (0, 0, .28), .40, "#9aa062", 26, .7)
    P["sands_datepalm"] = lambda m: datepalm(m)
    P["sands_datepalm_bare"] = lambda m: datepalm(m, 3.6, .35, False)
    P["sands_palm_tall"] = lambda m: datepalm(m, 5.0, .7, False, 1.1)
    P["sands_palm_small"] = lambda m: datepalm(m, 2.1, -.25, False, 2.0)
    P["sands_tamarisk"] = tamarisk
    @add
    def rushes(m):
        m.ao = 0; [nature.blade(m, math.cos(i*2.3)*.26, math.sin(i*2.3)*.26, m.rng.uniform(.7, 1.35), .024, i*1.9, .18, ("#8aa850", "#75964a", "#9db85e")[i % 3]) for i in range(13)]
        for i in range(4): x, y = math.cos(i*1.7)*.2, math.sin(i*1.7)*.2; h = 1.15+.15*(i % 2); m.cyl((x, y, 0), .012, .010, h, "#8a9a50", 4, base=True); [m.cyl((x, y, h-.02), .01, .004, .24, "#c8b87a", 3, (rad(0)+50*math.cos(q), 50*math.sin(q), 0), base=True) for q in (0, 1.2, 2.4, 3.6, 4.8)]
    @add
    def lily(m): m.ao = 0; [m.cyl((x, y, .0), r, r*.98, .015, c, 9, base=True) for x, y, r, c in ((0, 0, .26, "#5a8a4a"), (.4, .2, .19, "#6a9a52"), (-.32, .28, .2, "#4f7e42"))]; [m.ball((.05+math.cos(a)*.07, math.sin(a)*.07, .07), .055, "#f0c8d8", (.6, .6, 1.4)) for a in (0, 1.26, 2.5, 3.8, 5.0)]
    @add
    def saltheap(m): m.smooth = 34; m.ao = .4; m.cyl((0, 0, -.05), .62, .02, .75, SALT, 9, base=True, tex="snow"); nature.stoneball(m, (.5, -.3, .08), .16, SALT2, (1, 1, .8), 4, 1); nature.stoneball(m, (-.45, .35, .06), .14, SALT, (1, 1, .8), 4, 1)
    @add
    def saltcrust(m):
        """Where the salt has dried in plates: low six-sided rims, side by side."""
        m.ao = .25; m.smooth = 40
        for x, y in ((0, 0), (.80, .46), (.80, -.46)): m.ring((x-.4, y, .0), .46, .035, "#dfe6ea", 6, 4, (0, 0, 30), tex="snow")
    @add
    def crystals(m): m.smooth = 10; m.ao = .4; [m.cyl((x, y, -.05), r, r*.2, h, c, 5, (tx, ty, 0), base=True) for x, y, r, h, tx, ty, c in ((0, 0, .17, 1.0, 4, -6, SALT), (.24, .08, .12, .66, -8, 22, "#dfeef0"), (-.22, .10, .13, .74, 10, -20, SALT2), (.05, -.24, .11, .5, 26, 5, "#e8d8dc"), (-.1, .28, .09, .42, -26, -8, SALT))]
    P["rock_desert_salt"] = lambda m: (nature.orerock(m, "#c9b79a", "#f4f6f4"), [m.box((x, y, z), (.16, .16, .16), SALT, (20*i, 30*i, 15), tex="snow") for i, (x, y, z) in enumerate(((.12, -.3, .42), (-.2, -.2, .50), (.3, .12, .36), (0, .1, .64)))])
    P["rock_turquoise"] = lambda m: nature.orerock(m, RED, "#35b8ae")
    P["rock_fine_clay"] = lambda m: (nature.orerock(m, "#b87a52", "#d8a27a"), [m.ball((x, y, z), .15, "#d09a70", (1.2, 1, .7), 1, .1, tex="plaster") for x, y, z in ((.18, -.32, .20), (-.24, -.26, .34), (.05, .0, .62))])
    @add
    def ribs(m):
        m.smooth = 60
        for i in range(6):
            y = -2.5+i*1.0; h = 2.6-.22*abs(i-2)
            for s in (-1, 1): m.loft(tube([(s*.10, y, h), (s*1.05, y+.05, h*.92), (s*1.45, y+.10, h*.5), (s*1.15, y+.05, .15), (s*.95, y, -.2)], [.13, .13, .11, .085, .06], 7), BONE)
        m.loft(tube([(0, -3.2, 2.2), (0, -1.5, 2.55), (0, .5, 2.65), (0, 2.6, 2.1), (0, 4.0, .9), (0, 5.0, .2)], [.16, .20, .20, .17, .11, .05], 7), BONE); [m.ball((0, -2.9+.62*i, 2.38+.12*math.sin(i*.55)), .24, BONE, (1.1, .7, .9)) for i in range(9)]
        m.ball((0, -4.1, 1.0), .85, BONE, (.95, 1.25, .8), 2, .03); m.ball((0, -4.9, .72), .55, BONE, (.9, 1.2, .6), 2, .02); [m.ball((s*.48, -4.55, 1.22), .24, "#2a2018", (.7, 1, .9), 1) for s in (-1, 1)]; [m.cyl((s*.12*k, -5.35+.04*k, .55), .06, 0, .42, "#f4eedc", 5, (180, 0, 0), base=True) for s in (-1, 1) for k in (1, 2.4, 3.6)]
    @add
    def bones(m): m.cyl((-.1, .05, .05), .035, .035, .5, BONE, 5, (90, 0, 35)); m.ball((.25, .1, .12), .15, BONE, (1, 1.3, .85), 2); [m.ball((.25+s*.06, -.06, .15), .04, "#2a2018") for s in (-1, 1)]; [m.loft(tube([(.05+.1*i, -.25, .0), (.02+.1*i, -.30, .20), (.05+.1*i, -.42, .26)], [.018, .018, .012], 5), BONE) for i in range(4)]
    @add
    def swirl(m):
        """Sand going round in a hole, for the fish that live in it. Built high, because the game sinks fishing spots."""
        m.ao = .3; c = D("#d2ad70", "sand"); [m.ring((0, 0, .72-.035*k), .62-.15*k, .055, shade(c, 1.08-.10*k), 14, 4) for k in range(4)]; m.cyl((0, 0, .55), .12, .5, .10, shade(c, .62), 12, base=True); m._add([(-.05, -.22, .66), (.05, -.22, .66), (0, -.02, .98)], [(0, 1, 2), (2, 1, 0)], "#c9a26a", tex="scales")
    # ------------------------------------------------------------ the bazaar
    @add
    def stall_spice(m): stall(m, SAFFRON, CREAM); [(m.box((-.68+.34*i, -.14, .94), (.29, .52, .10), DARK), m.cyl((-.68+.34*i, -.14, .97), .145, .015, .17, c, 9, base=True, tex="sand")) for i, c in enumerate(("#c8402a", "#e0a02a", "#8a5a2a", "#7a9a3a", "#d8c8a0"))]; [m.loft(tube([(-.6+.4*i, .30, 1.95), (-.6+.4*i, .30, 1.62)], [.02, .055], 6), "#a83a24") for i in range(4)]
    @add
    def stall_dates(m): stall(m, TEAL, CREAM); [(m.cyl((x, -.14, .90), .20, .24, .14, D("#b08a50", "straw"), 9, base=True), goods(m, x, -.14, 1.06, .26, .26, 9, c, .065)) for x, c in ((-.60, ("#8a4422", "#a8582a")), (-.05, ("#e09a3a", "#d8842a")), (.52, ("#8fae4a", "#a8c05a")))]
    @add
    def stall_lamps(m):
        stall(m, PLUM, SAFFRON); [(m.cyl((x, .18, 1.62), .01, .01, .5, IRON, 4, base=True), m.lathe([(.03, z), (.11, z+.10), (.11, z+.24), (.03, z+.34)], [BRASS, "#ffd070", BRASS], 8, (x, .18, 0))) for x, z in ((-.7, 1.34), (-.35, 1.20), (0, 1.36), (.35, 1.22), (.7, 1.34))]; [m.lathe([(.07, .90), (.12, .98), (.04, 1.05), (.05, 1.16)], c, 8, (x, -.16, 0)) for x, c in ((-.6, BRASS), (-.2, "#a8c8c0"), (.2, BRASS), (.6, GOLD))]
    @add
    def stall_rugs(m):
        stall(m, CRIMSON, INDIGO); [m.cyl((-.55+.36*(i % 4), -.12, .97+.15*(i//4)), .085, .085, .66, c, 8, (90, 0, 0), tex="cloth") for i, c in enumerate((CRIMSON, INDIGO, SAFFRON, TEAL, PLUM, CRIMSON, INDIGO))]; m.box((-.55, .40, 1.35), (.62, .03, 1.0), CRIMSON, tex="cloth"); m.box((-.55, .38, 1.35), (.44, .03, .8), SAFFRON, tex="cloth", ghost=True); m.box((.45, .40, 1.35), (.62, .03, 1.0), INDIGO, tex="cloth"); m.box((.45, .38, 1.35), (.44, .03, .8), CREAM, tex="cloth", ghost=True)
    @add
    def stall_pots(m): stall(m, INDIGO, CREAM); [m.lathe([(.06, .90), (.13, .98), (.10, 1.12), (.05, 1.17), (.07, 1.22)], [c, c, TURQ if i % 2 else c, c], 8, (-.68+.27*i, -.14+.1*(i % 2), 0)) for i, c in enumerate((CLAY, CLAY2, "#d8c8a8", CLAY, "#7a4a34", CLAY2))]; urn(m, -1.12, -.30, .9, CLAY, TURQ); urn(m, 1.14, -.25, 1.05, CLAY2)
    @add
    def shade_cloth(m):
        """Cloth between four posts, four tiles by three, so the street stays cool."""
        for x in (-1.95, 1.95):
            for y in (-1.45, 1.45): m.cyl((x, y, 0), .05, .045, 2.75, DARK, 6, base=True)
        cloth(m, (-1.98, 1.48, 2.7), (1.98, 1.48, 2.7), (1.98, -1.48, 2.55), (-1.98, -1.48, 2.55), CRIMSON, .30, 6, [CRIMSON, SAFFRON, CREAM])
    @add
    def pots(m): urn(m, 0, .05, 1.15, CLAY, TURQ); urn(m, .42, -.12, .75, CLAY2); urn(m, -.36, -.22, .62, "#d8c0a0", CRIMSON); urn(m, -.30, .34, .85, CLAY2, SAFFRON)
    @add
    def jar(m): urn(m, 0, 0, 1.35, CLAY, CLAY2); m.cyl((0, 0, .92), .20, .20, .06, DARK, 9, base=True)
    @add
    def rugs(m): [m.cyl((x, 0, z), .13, .13, 1.3, c, 9, (90, 0, 0), tex="cloth") for x, z, c in ((-.27, .13, CRIMSON), (0, .13, INDIGO), (.27, .13, SAFFRON), (-.13, .36, TEAL), (.13, .36, PLUM), (0, .58, CRIMSON))]
    P["sands_rug_a"] = lambda m: rug(m, 1.7, 2.6, CRIMSON, INDIGO, SAFFRON)
    P["sands_rug_b"] = lambda m: rug(m, 1.5, 2.2, INDIGO, CREAM, CRIMSON)
    P["sands_rug_c"] = lambda m: rug(m, 1.2, 1.9, TEAL, SAFFRON, CREAM)
    @add
    def divan(m): m.box((0, .10, .16), (1.7, .72, .30), DARK); m.box((0, .06, .37), (1.64, .70, .16), CRIMSON, tex="cloth"); m.box((0, .42, .58), (1.7, .16, .56), SAFFRON, (8, 0, 0), tex="cloth"); [m.ball((x, .22, .56), .20, c, (1, .6, .9), 2, tex="cloth") for x, c in ((-.6, INDIGO), (-.2, CREAM), (.25, TEAL), (.62, INDIGO))]
    @add
    def lowtable(m): m.cyl((0, 0, .32), .52, .52, .06, BRASS, 14, base=True); m.cyl((0, 0, .02), .26, .10, .30, DARK, 6, base=True); m.lathe([(.05, .38), (.12, .46), (.05, .58), (.06, .62)], BRASS, 8, (.05, .10, 0)); m.cyl((.16, .10, .50), .02, .012, .16, BRASS, 5, (0, 60, 0), base=True); [m.cyl((x, y, .38), .035, .045, .07, "#c8d8d0", 7, base=True) for x, y in ((-.22, -.08), (-.05, -.26), (.24, -.18))]; goods(m, -.22, .2, .41, .16, .12, 5, ("#8a4422", "#a8582a"), .035)
    @add
    def screen(m): [(m.box((-.55+.55*i, (.10 if i % 2 else -.02), .85), (.56, .05, 1.7), DARK, (0, 0, 20 if i % 2 else -20)), m.box((-.55+.55*i, (.10 if i % 2 else -.02), .95), (.44, .06, 1.25), (TEAL, CREAM, CRIMSON)[i], (0, 0, 20 if i % 2 else -20), tex="cloth")) for i in range(3)]
    @add
    def lantern(m): m.box((0, 0, .06), (.42, .42, .12), STONE2); m.cyl((0, 0, .1), .05, .04, 2.05, DARK, 6, base=True); m.box((.18, 0, 2.08), (.42, .05, .05), DARK); m.cyl((.34, 0, 1.92), .008, .008, .16, IRON, 4, base=True); m.lathe([(.04, 1.52), (.13, 1.62), (.13, 1.80), (.03, 1.93)], [BRASS, "#ffd070", BRASS], 8, (.34, 0, 0))
    @add
    def brazier(m): [m.cyl((math.cos(a)*.24, math.sin(a)*.24, 0), .025, .025, .74, IRON, 5, (12*math.sin(a), -12*math.cos(a), 0), base=True) for a in (.5, 2.6, 4.7)]; m.lathe([(.10, .58), (.34, .72), (.36, .80), (.30, .79)], BRASS, 11); [m.ball((math.cos(a)*.15, math.sin(a)*.15, .80), .09, "#3a2a24", (1, 1, .7)) for a in (0, 1.5, 3, 4.5)]; m.ball((0, 0, .84), .13, "#ff8a2a", (1, 1, .8), lit=True); [m.cyl((x, y, .84), .07, 0, h, c, 5, base=True, lit=True) for x, y, h, c in ((0, 0, .42, "#ffc83a"), (.09, .05, .26, "#ff8a2a"), (-.08, .03, .30, "#ff8a2a"))]
    P["sands_column"] = lambda m: column(m, 3.3)
    P["sands_column_broken"] = lambda m: column(m, 2.0, True)
    @add
    def drum(m): m.cyl((0, 0, .30), .30, .30, .62, STONE, 12, (90, 0, 20)); m.cyl((.52, .3, .28), .29, .29, .5, PALE, 12, (90, 0, -35)); nature.stoneball(m, (-.45, .3, .08), .2, STONE2, (1, 1, .8), 4, 1)
    @add
    def rubble(m): m.smooth = 30; [m.box((m.rng.uniform(-.4, .4), m.rng.uniform(-.4, .4), .10+.08*(i % 3)), (m.rng.uniform(.2, .42), m.rng.uniform(.18, .32), .22), STONE if i % 2 else STONE2, (m.rng.uniform(-14, 14), m.rng.uniform(-14, 14), m.rng.uniform(0, 90))) for i in range(6)]
    @add
    def ruinwall(m): m.box((0, 0, .35), (1.0, .36, .7), STONE2); m.box((-.24, 0, .92), (.52, .32, .46), STONE); m.box((.30, .02, .82), (.38, .30, .25), PALE, (0, 6, 0)); m.box((-.36, 0, 1.28), (.26, .30, .28), STONE, (0, 4, 8))
    @add
    def fountain(m): m.lathe([(1.35, 0), (1.40, .42), (1.28, .46), (1.22, .36), (1.22, .14), (.01, .12)], [STONE, PALE, PALE, TURQ, TURQ], 16); m.cyl((0, 0, .33), 1.21, 1.21, .02, "#4fb0c0", 16, base=True, lit=True); m.lathe([(.22, .12), (.16, .8), (.52, .98), (.54, 1.06), (.44, 1.02), (.12, .98), (.09, 1.35), (.22, 1.46), (.05, 1.44)], [PALE, STONE, GOLD, "#4fb0c0", "#4fb0c0", PALE, GOLD, GOLD], 12); [m.ring((math.cos(a)*.50, math.sin(a)*.50, .66), .34, .014, "#c8ecf0", 8, 3, (90, 0, math.degrees(a)), .5) for a in (0, 1.05, 2.1, 3.14, 4.2, 5.2)]
    @add
    def well(m): m.lathe([(.72, 0), (.74, .62), (.56, .66), (.54, .1), (.01, .08)], [STONE, PALE, STONE2, "#2a3a40"], 12); [m.cyl((x, 0, .5), .06, .05, 1.35, DARK, 6, base=True) for x in (-.62, .62)]; m.cyl((0, 0, 1.68), .10, .10, 1.36, WOOD, 8, (0, 90, 0)); m.cyl((0, 0, 1.68), .13, .13, .4, D("#c8b484", "cloth"), 9, (0, 90, 0)); m.cyl((0, 0, 1.0), .012, .012, .68, "#c8b484", 4, base=True); m.lathe([(.12, .78), (.16, 1.0), (.13, 1.0)], WOOD, 8); m._add([(-.95, -.7, 1.75), (.95, -.7, 1.75), (.95, 0, 2.2), (-.95, 0, 2.2), (.95, .7, 1.75), (-.95, .7, 1.75)], [(0, 1, 2, 3), (3, 2, 4, 5), (3, 2, 1, 0), (5, 4, 2, 3)], CRIMSON, tex="cloth"); m.box((0, -.76, .36), (.6, .06, .34), "#b89a68"); [m.box((-.2+.1*i, -.80, .40-.1*(i % 2)), (.05, .02, .05), "#5a4428", ghost=True) for i in range(5)]
    P["sands_tent_a"] = lambda m: tent(m, 1.75, 3.0, CRIMSON, CREAM)
    P["sands_tent_b"] = lambda m: tent(m, 1.45, 2.6, INDIGO, SAFFRON, 7)
    P["sands_tent_c"] = lambda m: tent(m, 1.55, 2.7, TEAL, CREAM, 7)
    @add
    def leanto(m): [m.cyl((x, y, 0), .04, .035, h, DARK, 5, base=True) for x in (-1.1, 1.1) for y, h in ((-.7, 1.6), (.8, .7))]; cloth(m, (-1.2, .95, .55), (1.2, .95, .55), (1.2, -.8, 1.62), (-1.2, -.8, 1.62), ADOBE2, .12, 4, [D("#b5946a", "cloth"), D("#a88660", "cloth")]); m.box((-.5, .2, .06), (.6, 1.2, .10), INDIGO, tex="cloth"); m.box((.5, .2, .06), (.6, 1.2, .10), CRIMSON, tex="cloth"); [m.ball((x, .66, .16), .15, CREAM, (1.2, .7, .6), tex="cloth") for x in (-.5, .5)]
    @add
    def packs(m): m.box((0, 0, .26), (.8, .52, .52), D("#a87a4a", "cloth"), top=.88); [m.box((x, 0, .27), (.06, .56, .55), DARK, top=.88) for x in (-.24, .24)]; m.cyl((0, 0, .62), .16, .16, .9, CRIMSON, 9, (0, 90, 0), tex="cloth"); m.ball((.62, .2, .22), .26, D("#c8a870", "cloth"), (1, .9, 1), 1, .06); m.ball((.60, .2, .47), .08, D("#c8a870", "cloth")); m.lathe([(.08, 0), (.13, .10), (.12, .26), (.04, .34)], "#7a4a2a", 8, (-.62, .12, 0))
    @add
    def cairn(m): m.smooth = 34; [nature.stoneball(m, (.05*math.sin(i*2), .05*math.cos(i*3), .16+i*.27), .40-.055*i, RED3 if i % 2 else SANDR, (1.1, 1, .5), 5, 1) for i in range(5)]; m.cyl((.05, 0, 1.2), .025, .02, 1.0, DARK, 5, base=True); m._add([(.05, 0, 2.2), (.6, .06, 2.05), (.05, 0, 1.86)], [(0, 1, 2), (2, 1, 0)], CRIMSON, tex="cloth")
    @add
    def flag(m): m.cyl((0, 0, 0), .04, .03, 3.0, DARK, 6, base=True); [m._add([(0, 0, 2.95-.42*i), (.62-.1*i, .06, 2.80-.42*i), (0, 0, 2.62-.42*i)], [(0, 1, 2), (2, 1, 0)], c, tex="cloth") for i, c in enumerate((SAFFRON, CRIMSON, TEAL))]; m.ball((0, 0, 3.04), .06, GOLD)
    @add
    def queuepost(m): m.cyl((0, 0, 0), .20, .16, .07, BRASS, 10, base=True); m.cyl((0, 0, .06), .035, .03, .86, BRASS, 7, base=True); m.ball((0, 0, .96), .075, GOLD)
    @add
    def queuerope(m): [m.cyl((x, 0, 0), .16, .13, .06, BRASS, 9, base=True) for x in (-.5, .5)]; [m.cyl((x, 0, .05), .032, .028, .84, BRASS, 7, base=True) for x in (-.5, .5)]; [m.ball((x, 0, .92), .065, GOLD) for x in (-.5, .5)]; m.loft(tube([(-.5, 0, .84), (-.25, 0, .66), (0, 0, .60), (.25, 0, .66), (.5, 0, .84)], [.035]*5, 6), CRIMSON, tex="cloth")
    @add
    def sarcophagus(m): m.box((0, 0, .32), (1.0, 2.1, .64), STONE); m.box((0, 0, .70), (1.08, 2.18, .14), PALE); m.loft([oval((0, .92, .80), .22, .14, 10), oval((0, .62, .82), .34, .18, 10)], GOLD); m.ball((0, .74, .86), .24, GOLD, (.9, 1, .7), 2); m.box((0, -.15, .84), (.62, 1.4, .18), GOLD, top=.8); [m.box((0, -.7+.28*i, .94), (.52, .06, .02), TURQ if i % 2 else INDIGO, ghost=True) for i in range(5)]; m.ball((0, .55, .96), .07, TURQ)
    @add
    def kingstatue(m):
        m.box((0, .1, .30), (1.3, 1.3, .60), STONE2); m.box((0, .38, 1.5), (1.05, .5, 2.2), STONE); m.box((0, -.02, .98), (.92, .8, .5), STONE); [m.box((s*.24, -.40, .84), (.30, .30, .76), PALE) for s in (-1, 1)]; m.loft([oval((0, .16, 1.2), .40, .26, 10, 2.6), oval((0, .14, 1.9), .46, .26, 10, 2.6), oval((0, .14, 2.08), .2, .18, 10)], PALE); m.ball((0, .06, 2.36), .27, PALE, (.92, 1, 1.1), 2); m.cyl((0, .06, 2.52), .34, .34, .08, GOLD, 12, base=True); m._add([(-.03, -.2, 2.6), (.03, -.2, 2.6), (.03, .3, 2.6), (-.03, .3, 2.6), (-.03, .3, 2.95), (.03, .3, 2.95)], [(0, 1, 2, 3), (0, 3, 4), (1, 5, 2), (0, 4, 5, 1), (3, 2, 5, 4)], GOLD); [m.loft(tube([(s*.46, .12, 1.85), (s*.52, -.05, 1.45), (s*.38, -.42, 1.30)], [.13, .12, .10], 8), PALE) for s in (-1, 1)]; [m.box((s*.09, -.20, 2.38), (.08, .04, .03), "#5a4428") for s in (-1, 1)]
    @add
    def throne(m): m.box((0, 0, .12), (2.0, 1.7, .24), STONE2); m.box((0, .1, .32), (1.6, 1.3, .18), PALE); m.box((0, .15, .68), (1.1, .9, .56), STONE); m.box((0, .1, 1.0), (.95, .8, .10), CRIMSON, tex="cloth"); m.box((0, .56, 1.6), (1.2, .2, 1.7), STONE, top=.8); m.cyl((0, .46, 2.25), .42, .42, .10, GOLD, 14, (90, 0, 0)); [m.box((s*.56, .1, 1.15), (.16, .85, .34), GOLD) for s in (-1, 1)]; [m.box((math.cos(rad(a))*.62, .48, 2.25+math.sin(rad(a))*.62), (.22, .06, .06), GOLD, (0, -a, 0)) for a in range(0, 181, 30)]
    @add
    def supper(m):
        """A long table laid for one."""
        m.box((0, 0, .74), (2.8, 1.0, .08), DARK); [m.box((x, y, .36), (.12, .12, .72), DARK) for x in (-1.25, 1.25) for y in (-.38, .38)]; m.box((0, 0, .79), (2.7, .56, .02), CREAM, tex="cloth"); m.box((0, -.50, .62), (2.7, .02, .30), CREAM, tex="cloth"); m.box((0, .50, .62), (2.7, .02, .30), CREAM, tex="cloth"); m.cyl((0, 0, .80), .20, .16, .03, GOLD, 12, base=True); m.cyl((0, 0, .83), .12, .12, .012, "#f4ecd8", 10, base=True); m.lathe([(.05, .80), (.015, .85), (.015, .92), (.06, 1.02), (.05, 1.02)], GOLD, 8, (.34, .05, 0)); [m.box((x, -.02, .81), (.03, .24, .015), "#c8ccd0") for x in (-.28, .27)]
        for x in (-1.0, .95): m.cyl((x, 0, .80), .09, .05, .05, BRASS, 8, base=True); m.cyl((x, 0, .84), .03, .03, .28, CREAM, 6, base=True); m.cyl((x, 0, 1.12), .025, 0, .09, "#ffc84a", 5, base=True, lit=True)
        m.lathe([(.10, .80), (.18, .88), (.20, .92)], BRASS, 9, (-.62, .08, 0)); goods(m, -.62, .08, .96, .22, .22, 8, ("#8a4422", "#e09a3a", "#a8c05a"), .06)
    @add
    def ledgers(m): m.box((0, .12, 1.25), (1.8, .40, 2.5), DARK); [m.box((0, -.05, .30+.55*k), (1.68, .10, .46), "#2a1c12") for k in range(4)]; [m.box((-.76+.105*i, -.06, .27+.55*k+.0), (.085, .16, .30+.07*((i*k) % 3)), (CRIMSON, "#8a6a3a", INDIGO, "#c8b890", "#5a4a30")[(i*3+k) % 5], (0, 5 if (i+k) % 7 == 0 else 0, 0), tex="cloth") for k in range(4) for i in range(15)]; m.box((0, .06, 2.54), (1.9, .52, .08), WOOD)
    @add
    def tombwall(m): m.box((0, 0, 1.15), (1.02, 1.02, 2.3), STONE2); m.box((0, 0, .18), (1.10, 1.10, .36), STONE); m.box((0, 0, 2.36), (1.12, 1.12, .16), PALE); m.box((0, 0, 1.72), (1.05, 1.05, .12), TURQ, ghost=True)
    @add
    def innerwall(m): m.box((0, 0, 1.08), (1.0, .20, 2.16), ADOBE); m.box((0, 0, .16), (1.0, .26, .32), STONE2); m.box((0, 0, 2.20), (1.0, .28, .10), PALE); m.box((0, 0, 1.62), (1.0, .215, .10), PLUM, ghost=True)
    @add
    def desk(m): m.box((0, 0, .45), (1.7, .6, .9), STONE); m.box((0, 0, .94), (1.86, .76, .10), PALE); m.box((-.4, -.05, 1.02), (.4, .3, .05), BONE); m.box((.35, 0, 1.06), (.16, .16, .14), CLAY); m.cyl((.35, 0, 1.12), .04, .05, .16, DARK, 6, base=True); m.box((0, -.32, .5), (1.2, .02, .4), GOLD, ghost=True)
    @add
    def mirror(m): m.cyl((0, 0, 0), .42, .34, .16, STONE2, 10, base=True); m.cyl((0, 0, .14), .10, .08, .95, BRASS, 8, base=True); m.box((0, 0, 1.38), (1.10, .10, .92), BRASS, top=.92); m.box((0, -.05, 1.38), (.94, .03, .76), "#dff0f6", lit=True); m.box((0, .06, 1.38), (.6, .04, .1), DARK); m.ball((0, 0, 1.92), .08, GOLD)
    @add
    def sunstone(m): m.box((0, 0, .5), (.8, .8, 1.0), STONE); m.box((0, 0, 1.05), (.95, .95, .14), PALE); m.ring((0, 0, 1.55), .40, .06, GOLD, 14, 5, (90, 0, 90)); m.ball((0, 0, 1.55), .27, "#ffe08a", (1, 1, 1), 2, lit=True)
    @add
    def ledge(m): m.box((0, 0, .6), (1, .8, 1.2), STONE); m.box((0, 0, 1.25), (1.08, .9, .12), PALE)
    @add
    def potshelf(m): m.box((0, .2, .9), (1.8, .1, 1.8), DARK); [m.box((0, 0, z), (1.8, .5, .06), WOOD) for z in (.3, .85, 1.4)]; [m.lathe([(.07, z), (.14, z+.10), (.12, z+.24), (.06, z+.30), (.08, z+.34)], c, 8, (-.7+.35*i, 0, 0)) for j, z in enumerate((.33, .88, 1.43)) for i, c in enumerate((CLAY, CLAY2, "#d8c0a0", CLAY, TURQ)) if (i+j) % 4]
    @add
    def kiln(m): m.lathe([(.92, 0), (.98, .7), (.80, 1.25), (.42, 1.62), (.24, 1.75), (.22, 2.15), (.15, 2.13)], [ADOBE2, CLAY2, CLAY, CLAY, DARK, "#2a1a14"], 12); m.box((0, -.90, .42), (.66, .30, .72), CLAY2); m.box((0, -1.02, .38), (.44, .12, .5), "#ff7a1e", lit=True); m.box((0, -1.06, .28), (.26, .08, .24), "#ffd24a", lit=True); [m.box((.95, y, .1+.12*k), (.18, .18, .12), CLAY2) for k in range(3) for y in (-.4, -.2)]
    @add
    def wheel(m): m.cyl((0, 0, .06), .44, .44, .10, WOOD, 14, base=True); m.cyl((0, 0, .1), .06, .06, .5, DARK, 7, base=True); m.cyl((0, 0, .60), .30, .30, .06, STONE2, 14, base=True); m.lathe([(.12, .66), (.18, .76), (.15, .90), (.10, .98), (.12, 1.02), (.08, 1.0)], CLAY, 10); m.box((0, .62, .28), (.6, .3, .56), WOOD)
    @add
    def bath(m): m.box((0, 0, .02), (1, 1, .04), TURQ); m.box((0, 0, .05), (.9, .9, .02), "#7fd8d8", lit=True)
    @add
    def ship(m):
        """The Eventually: a dhow with two slanting sails. Its bow points at -y."""
        m.cut = 2.0; m.ground = False; hull = []
        for y, w, z0, z1 in ((-5.3, .10, .9, 1.9), (-4.4, .75, -.2, 1.55), (-2.8, 1.35, -.7, 1.2), (-.5, 1.62, -.8, 1.05), (2.0, 1.55, -.75, 1.15), (3.8, 1.30, -.4, 1.55), (4.7, 1.12, .2, 1.85)):
            hull.append([Vector((-w, y, z1)), Vector((-w*.94, y, z0+(z1-z0)*.45)), Vector((-w*.45, y, z0+.05)), Vector((0, y, z0)), Vector((w*.45, y, z0+.05)), Vector((w*.94, y, z0+(z1-z0)*.45)), Vector((w, y, z1)), Vector((w*.86, y, z1-.03)), Vector((w*.80, y, z1-.42)), Vector((-w*.80, y, z1-.42)), Vector((-w*.86, y, z1-.03))])
        B = D("#7a4e2c", "planks"); m.loft(hull, lambda k, i: (TURQ if i in (0, 5) and k % 1 == 0 else B) if i < 6 else (WOOD if i != 8 else D("#a87c4c", "boards")), tex=None); m.box((0, 3.7, 1.75), (2.0, 1.7, .75), B); m.box((0, 3.7, 2.18), (2.3, 2.0, .10), DARK); [m.box((x, 2.82, 1.78), (.34, .06, .34), "#ffd98a", lit=True) for x in (-.55, .55)]; [m.cyl((x, y, 2.2), .03, .03, .42, DARK, 5, base=True) for x in (-1.05, 1.05) for y in (2.8, 3.4, 4.0, 4.6)]; [m.box((x, 3.7, 2.62), (.05, 1.9, .05), DARK) for x in (-1.05, 1.05)]
        for y, h, L, c in ((-1.2, 6.4, 6.4, CREAM), (2.2, 5.0, 4.6, SAFFRON)):
            m.cyl((0, y, .4), .13, .08, h, DARK, 7, base=True); a = Vector((0, y-L*.56, 1.7)); b = Vector((0, y+L*.40, h+1.6)); m.loft(tube([a, (a+b)/2, b], [.06, .07, .03], 6), WOOD); foot = Vector((.55, y+L*.50, 1.75)); rows = []
            for k in range(7): t = k/6; p = a.lerp(b, .02+t*.96); q = a.lerp(foot, t); rows.append([p.lerp(q, s)+Vector((.55*math.sin(s*math.pi)*math.sin(t*math.pi*.9+.2)+.02, 0, 0)) for s in (0, .33, .66, 1)])
            st = lambda k, i, c=c: c if (k % 3) else shade(c, .86); m.loft(rows, st, closed=False, tex="cloth"); m.loft([list(reversed(r)) for r in rows], st, closed=False, tex="cloth")
        m.cyl((0, -5.2, 1.7), .07, .04, 1.9, WOOD, 6, (68, 0, 0), base=True); m.box((-.6, .4, .85), (.6, .6, .5), WOOD); m.lathe([(.18, .65), (.26, .85), (.18, 1.1)], CLAY, 8, (.6, .5, 0)); m.lathe([(.18, .65), (.26, .85), (.18, 1.1)], CLAY2, 8, (.75, 1.0, 0))
    @add
    def shipsign(m): m.cyl((0, 0, 0), .07, .06, 1.9, DARK, 6, base=True); m.box((0, -.06, 1.62), (1.0, .07, .52), WOOD); m.box((0, -.10, 1.62), (.86, .02, .38), "#e8d8b0"); m._add([(-.25, -.12, 1.50), (.25, -.12, 1.50), (.16, -.12, 1.44), (-.16, -.12, 1.44)], [(0, 3, 2, 1)], DARK); m._add([(-.02, -.12, 1.52), (.22, -.12, 1.52), (-.02, -.12, 1.76)], [(0, 1, 2)], CRIMSON, tex="cloth"); m.ball((0, 0, 1.96), .08, BRASS); m.cyl((.42, .1, 0), .16, .16, .10, D("#c8b484", "cloth"), 9, base=True); m.cyl((.42, .1, .1), .12, .12, .08, D("#c8b484", "cloth"), 9, base=True)
    @add
    def drift(m):
        """A small dune that has sat down in the only gap there is."""
        m.ao = .35; m.smooth = 70; c = D("#e0bd80", "sand"); rows = []
        for j in range(8):
            v = j/7; row = []
            for i in range(13): u = i/12; row.append(Vector((-2.2+4.4*u, -1.35+2.7*v, max(-.06, 2.25*(math.sin(math.pi*u)**.6)*(math.sin(math.pi*min(1, v*1.45 if v < .62 else 1-(v-.62)*.9*1.0-.1+.1))**1.0 if v < .62 else math.cos((v-.62)/.38*math.pi/2))*(1+.10*math.sin(i*1.9))))))
            rows.append(row)
        m.loft(rows, lambda k, i: shade(c, 1.06 if k < 4 else .90), closed=False, tex="sand"); [m.loft(tube([(-1.5+.7*i, .1, 2.0+.25*math.sin(i*2)), (-1.0+.7*i, .35, 2.45+.2*math.sin(i*2)), (-.3+.7*i, .5, 2.55+.2*math.sin(i*2))], [.10, .06, .005], 5), shade(c, 1.1), tex="sand") for i in range(4)]
    @add
    def digpit(m): m.ao = .4; c = D("#b98f58", "sand"); m.lathe([(.56, .0), (.50, .10), (.40, .06), (.34, .01), (.01, .008)], [shade(c, 1.12), c, shade(c, .8), shade(c, .62)], 11); m.ball((.05, .02, .02), .10, CLAY, (1, 1.2, .5)); m.box((-.14, .1, .03), (.16, .10, .04), CLAY2, (10, 0, 30)); m.cyl((.5, .34, 0), .015, .012, .42, WOOD, 4, base=True); m.box((.56, .34, .36), (.14, .01, .10), CRIMSON)
    @add
    def digdone(m): m.ao = .4; c = D("#b98f58", "sand"); m.lathe([(.56, .0), (.50, .10), (.40, .06), (.34, .01), (.01, .008)], [shade(c, 1.12), c, shade(c, .8), shade(c, .62)], 11)
    @add
    def slot(m): m.box((0, .1, 1.2), (1.9, .3, 2.4), STONE); m.box((0, -.06, 1.15), (1.5, .08, 2.2), STONE2); m.box((0, -.11, .55), (.7, .05, .26), "#1a1410"); m.box((0, -.12, .72), (.8, .06, .06), GOLD); m.ball((0, -.12, 1.6), .22, GOLD, (1, .3, 1), 2)
    @add
    def tombdoor(m): m.box((0, .92, 1.62), (2.40, .20, 3.10), STONE2); m.box((0, .80, 1.62), (.06, .06, 3.0), "#5a4428", ghost=True); [m.box((s*.60, .80, 1.55), (.86, .08, 2.6), PALE) for s in (-1, 1)]; m.ball((0, .74, 2.35), .34, GOLD, (1, .3, 1), 2); [m.box((math.cos(rad(a))*.54, .74, 2.35+math.sin(rad(a))*.54), (.26, .06, .06), GOLD, (0, -a, 0)) for a in range(0, 360, 45)]; [m.box((-.75+.15*i, .73, 1.42-.16*(i//6 % 2)), (.09, .04, .10), "#7a5f3c", ghost=True) for i in range(11)]
    @add
    def tombdoor_open(m): [m.box((s*1.36, .92, 1.62), (.34, .24, 3.10), PALE) for s in (-1, 1)]; m.box((0, .98, 1.62), (2.4, .06, 3.1), "#140e0a"); [m.box((0, .90-.24*k, .10-.0*k), (2.3-.1*k, .24, .16-.05*k), STONE2) for k in range(3)]; m.ball((0, .74, 3.05), .30, "#ffe08a", (1, .3, 1), 2, lit=True)
    @add
    def rail(m): m.box((0, 0, .62), (1, .06, .10), CRIMSON); m.box((0, 0, .32), (1, .05, .08), CREAM); m.box((-.48, 0, .40), (.10, .10, .82), DARK); m.ball((-.48, 0, .86), .07, GOLD)
    @add
    def finish(m): [m.cyl((x, 0, 0), .09, .07, 3.2, DARK, 7, base=True) for x in (-2.4, 2.4)]; m.box((0, 0, 2.9), (4.9, .07, .62), CREAM, tex="cloth"); [m.box((-2.2+.4*i, -.05, 3.03 if i % 2 else 2.77), (.40, .02, .25), "#2a2420", ghost=True) for i in range(12)]; [m.box((-2.2+.4*i, .05, 3.03 if i % 2 else 2.77), (.40, .02, .25), "#2a2420", ghost=True) for i in range(12)]; [m.ball((x, 0, 3.28), .13, GOLD) for x in (-2.4, 2.4)]
    @add
    def stand(m): [m.box((0, -.6+.5*k, .22+.34*k), (3.0, .5, .12), WOOD) for k in range(3)]; [m.box((x, .4, .5), (.12, 1.1, 1.0), DARK, top=.6) for x in (-1.35, 0, 1.35)]; [m.box((-1.0+.7*i, -.6+.5*(i % 3), .31+.34*(i % 3)), (.5, .4, .06), (CRIMSON, SAFFRON, TEAL, INDIGO)[i], tex="cloth") for i in range(4)]
    @add
    def trough(m): m.box((0, 0, .26), (1.5, .6, .5), STONE); m.box((0, 0, .50), (1.3, .42, .04), "#4fb0c0", lit=True)
    @add
    def haystack(m): m.ball((0, 0, .35), .62, D("#cdb060", "straw"), (1, 1, .8), 2, .07)
    @add
    def plaque(m): m.box((0, 0, .5), (.9, .3, 1.0), STONE, top=.9); m.box((0, -.16, .62), (.7, .04, .5), "#b89a68"); [m.box((-.24+.12*(i % 5), -.19, .76-.13*(i//5)), (.06, .02, .05), "#5a4428", ghost=True) for i in range(13)]

# ---------------------------------------------------------------- items
def items(F, g):
    LONG = g["LONG"]; WD = g["WD"]
    def sabre(m, c, d):
        m.cyl((0, 0, 0), .03, .03, .2, WD, 5); m.box((0, 0, .11), (.22, .07, .04), "#c9a23a"); m.ball((0, 0, -.11), .04, "#c9a23a"); P = []
        for k in range(6): t = k/5; z = .12+.72*t; x = .16*t*t; w = .05+.022*math.sin(t*2.6); P.append([Vector((x-w, 0, z)), Vector((x, .016, z)), Vector((x+w, 0, z)), Vector((x, -.016, z))])
        P.append([Vector((.23, 0, .93))]*4); m.loft(P, c, tex="metal")
    F["sabre"] = (sabre, LONG)
    def khopesh(m, c, d):
        m.cyl((0, 0, 0), .032, .03, .30, WD, 6); m.ball((0, 0, -.16), .045, "#c9a23a"); m.box((0, 0, .26), (.06, .035, .26), c, tex="metal"); pts = [(0, .36), (.12, .46), (.17, .60), (.13, .75), (.02, .86)]
        for a, b in zip(pts, pts[1:]): dx, dz = b[0]-a[0], b[1]-a[1]; m.box(((a[0]+b[0])/2, 0, (a[1]+b[1])/2), (.085, .032, math.hypot(dx, dz)*1.15), c, (0, math.degrees(math.atan2(dx, dz)), 0), tex="metal")
        m.box((0, 0, .15), (.13, .06, .04), d)
    F["khopesh"] = (khopesh, LONG)
    def longhand(m, c, d):
        """The long hand of a very large clock."""
        m.cyl((0, 0, -.55), .032, .030, 1.35, d, 7, base=True, tex="metal"); m.ring((0, 0, .02), .10, .026, c, 9, 4, (90, 0, 0)); m.poly([(0, .74), (.13, .92), (.06, 1.02), (0, 1.38), (-.06, 1.02), (-.13, .92)], .035, c, tex="metal"); m.ring((0, 0, .72), .075, .022, c, 8, 4, (90, 0, 0)); m.ball((0, 0, -.57), .055, c)
    F["longhand"] = (longhand, LONG)
    F["dial"] = (lambda m, c, d: (m.cyl((0, 0, -.06), .34, .32, .09, c, 14, tex="metal"), m.cyl((0, 0, -.16), .24, .26, .16, shade(c, .8), 12), [m.box((math.cos(a)*.26, math.sin(a)*.26, .0), (.07, .02, .02), d, (0, 0, math.degrees(a))) for a in [k*.7854 for k in range(8)]], m._add([(-.02, -.22, 0), (.02, -.22, 0), (.02, .2, 0), (-.02, .2, 0), (-.02, .2, .32), (.02, .2, .32)], [(0, 1, 2, 3), (0, 3, 4), (1, 5, 2), (0, 4, 5, 1), (3, 2, 5, 4)], c, tex="metal")), (62, 0, 25))
    F["cube"] = (lambda m, c, d: (m.box((0, 0, 0), (.36, .36, .30), c, (0, 0, 20)), m.box((.26, -.16, -.06), (.18, .18, .17), shade(c, .93), (0, 0, 50)), m.box((-.24, -.18, -.08), (.14, .14, .13), shade(c, 1.04), (0, 0, 5))), (58, 0, 20))
    F["waterskin"] = (lambda m, c, d: (m.ball((0, 0, -.04), .26, c, (1, .6, 1.1), 2, .03), m.cyl((.05, 0, .22), .06, .05, .14, shade(c, .8), 7, (0, 14, 0), base=True), m.ball((.09, 0, .38), .05, d), m.ring((0, 0, .10), .26, .018, "#5a3a22", 12, 4, (90, 0, 0), .5)), (76, 0, 20))
    F["dates"] = (lambda m, c, d: ([m.ball((math.cos(i*2.4)*.05*i**.8, math.sin(i*2.4)*.05*i**.8, .03*(i % 3)), .085, shade(c, .85+.1*(i % 4)), (1.5, .85, .85), 1, rot=(0, 0, i*50)) for i in range(9)], m.cyl((0, .1, .1), .015, .015, .45, "#b08a4a", 4, (70, 0, 20))), (62, 0, 25))
    F["melon"] = (lambda m, c, d: (m.ball((0, 0, 0), .30, c, (1.15, 1, .95), 2), [m.ring((0, 0, 0), .296, .012, d, 14, 3, (90, 0, a)) for a in (0, 45, 90, 135)], m.cyl((0, 0, .27), .025, .02, .10, "#6a7a3a", 5, base=True)), (62, 0, 25))
    F["tagine"] = (lambda m, c, d: (m.lathe([(.20, -.22), (.36, -.12), (.36, -.06), (.30, -.05)], c, 12), m.lathe([(.33, -.05), (.22, .10), (.08, .28), (.05, .34), (.09, .38), (.04, .43)], [d, c, c, c, c], 12)), (72, 0, 20))
    F["cup"] = (lambda m, c, d: (m.lathe([(.10, -.18), (.17, -.05), (.18, .10), (.15, .10), (.14, .04), (.01, .03)], [c, c, c, "#3a2214", "#3a2214"], 10), m.cyl((0, 0, -.21), .24, .24, .03, d, 12), m.ring((.19, 0, -.02), .07, .018, c, 8, 4, (90, 0, 0))), (58, 0, 25))
    F["sherd"] = (lambda m, c, d: (m._add([(-.28, -.16, 0), (.10, -.26, .05), (.30, .02, .02), (.08, .24, .06), (-.22, .16, 0)]+[(-.28, -.16, .07), (.10, -.26, .12), (.30, .02, .09), (.08, .24, .13), (-.22, .16, .07)], [(4, 3, 2, 1, 0), (5, 6, 7, 8, 9)]+[(i, (i+1) % 5, 5+(i+1) % 5, 5+i) for i in range(5)], c), m.box((0, .0, .115), (.40, .06, .02), d, (4, -6, 12)), m.box((.02, -.10, .115), (.32, .03, .02), d, (4, -6, 12))), (40, 0, 20))
    F["teaspoon"] = (lambda m, c, d: (m.cyl((0, 0, .12), .018, .022, .62, c, 6, tex="metal"), m.ball((0, 0, -.26), .10, c, (1, .35, 1.4), 2, tex="metal"), m.ball((0, 0, .46), .04, d)), LONG)
    F["stinger"] = (lambda m, c, d: (m.ball((0, 0, -.14), .16, c, (1, 1, 1.15), 2), m.loft(tube([(0, 0, 0), (.05, 0, .16), (.18, 0, .30), (.33, 0, .34)], [.08, .06, .035, .004], 7), d)), (70, 0, 20))
    F["wide_hat"] = (lambda m, c, d: (m.cyl((0, 0, -.10), .42, .40, .035, c, 14), m.lathe([(.22, -.09), (.21, .10), (.14, .17), (.02, .19)], c, 12), m.cyl((0, 0, -.05), .228, .222, .07, d, 12)), (64, 0, 20))
    F["urn_jar"] = (lambda m, c, d: m.lathe([(.12, -.30), (.24, -.12), (.25, .02), (.18, .16), (.11, .22), (.16, .30), (.11, .29)], [c, c, d, c, c, "#3a2418"], 12), (72, 0, 20))
    F["ticket"] = (lambda m, c, d: (m.box((0, 0, 0), (.46, .60, .06), c), m.box((0, .16, .035), (.32, .10, .02), d), [m.box((0, -.04-.09*i, .035), (.30-.05*i, .03, .02), d) for i in range(3)], m.ball((.12, -.20, .03), .06, shade(c, .8), (1, 1, .4))), (35, 0, 20))
    F["rosette"] = (lambda m, c, d: ([m.ball((math.cos(a)*.17, .06+math.sin(a)*.17, 0), .09, c, (1, 1, .4)) for a in [k*.7 for k in range(9)]], m.cyl((0, .06, .04), .13, .13, .04, d, 12), [m.poly([(-.05, -.42), (.05, -.42), (.06, 0), (-.06, 0)], .02, c, rot=(-90, 0, s*12), pos=(s*.06, -.02, -.02)) for s in (-1, 1)]), (25, 0, 0))
    F["headwrap"] = (lambda m, c, d: (m.ball((0, 0, .06), .27, c, (1, 1.05, .85), 2), [m.ring((0, 0, -.04+.07*i), .27-.02*i, .055, shade(c, 1.05-.07*(i % 2)), 12, 5, (6*(i % 2), 4, 0)) for i in range(4)], m.ball((0, -.27, .10), .05, d), m.box((.10, .20, -.22), (.20, .06, .34), shade(c, .9), (12, 0, 0))), (76, 0, 25))

# ---------------------------------------------------------------- animals and monsters
def chars(C, g):
    import build_beasts as B
    empty = g["empty"]; M = B.M
    def camel():
        root = empty("root"); c = D("#c99a62", "fur"); dk = D("#a87a48", "fur"); m = M(); B.trunk(m, [(-.80, .10, .12, .14, .18), (-.68, .06, .24, .22, .30), (-.40, .04, .32, .28, .40), (0, .05, .34, .32, .40), (.40, .06, .30, .28, .32), (.66, .06, .22, .20, .24), (.76, .06, .08, .10, .12)], lambda k, i: c if i < 5 else dk)
        m.loft([oval((0, -.05, .26), .20, .34, 10), oval((0, -.03, .48), .15, .26, 10), oval((0, 0, .66), .09, .15, 10), oval((0, 0, .72), .02, .04, 10)], dk, tex="fur"); m.loft([B.hoop(y, .10, .375, .30, .36, 12) for y in (-.34, .34)], CRIMSON, tex="cloth", caps=(False, False)); m.loft([B.hoop(y, .10, .385, .31, .36, 12) for y in (-.36, -.30)], SAFFRON, tex="cloth", caps=(False, False)); m.loft([B.hoop(y, .10, .385, .31, .36, 12) for y in (.30, .36)], SAFFRON, tex="cloth", caps=(False, False)); [m.ball((s*.36, y, -.22), .045, GOLD) for s in (-1, 1) for y in (-.3, -.1, .1, .3)]
        bo = m.obj("body", root, (0, 0, 1.32)); h = M(3); h.loft(tube([(0, .12, -.10), (0, -.14, -.12), (0, -.36, .08), (0, -.44, .42), (0, -.52, .72)], [(.17, .22), (.15, .19), (.12, .15), (.10, .12), (.10, .11)], 9, side=(1, 0, 0)), c, tex="fur"); B.trunk(h, [(-.40, .78, .10, .10, .10), (-.52, .80, .115, .11, .11), (-.68, .76, .095, .085, .085), (-.84, .72, .085, .070, .075), (-.90, .71, .06, .05, .06)], lambda k, i: c if k < 3 else dk, n=8); B.eyes(h, .098, -.60, .82, .024, "#1a1410"); [h.box((s*.10, -.60, .855), (.03, .07, .018), dk, (0, 0, s*10)) for s in (-1, 1)]; [h.ball((s*.035, -.905, .735), .012, "#4a2e1c") for s in (-1, 1)]
        for s in (-1, 1): h.loft([[(s*.07, -.44, .87), (s*.10, -.40, .84)], [(s*.12, -.42, .98), (s*.14, -.39, .94)], [(s*.13, -.40, 1.02), (s*.135, -.395, 1.01)]], dk, closed=False)
        h.ring((0, -.74, .74), .095, .012, CRIMSON, 9, 4, (90, 0, 0)); h.ball((0, -.44, .93), .07, dk, (1, 1.1, .8), 1, .1); hd = h.obj("head", bo, (0, -.72, .10)); j = M(4); B.trunk(j, [(.02, 0, .07, .02, .04), (-.16, 0, .06, .02, .035), (-.22, 0, .04, .015, .03)], dk, n=6); j.obj("jaw", hd, (0, -.66, .665))
        def pad(m, x, y, z, r): m.ball((x, y-r*.4, z+r*.55), r*1.45, dk, (1, 1.15, .5), 2)
        B.legs(root, ((.18, -.50), (.18, .50)), 1.14, .56, .080, c, foot=pad, hind=.10); t = M(5); t.loft(tube([(0, 0, 0), (0, .10, -.20), (0, .12, -.46)], [.035, .022, .016], 5), c, tex="fur"); t.ball((0, .12, -.52), .05, dk, (1, 1, 1.6), tex="fur"); t.obj("tail", bo, (0, .74, .10)); return root
    C["sands_camel"] = camel
    def scorpion():
        root = empty("root"); m = M(); W = "#ffffff"; G = "#d4d4d4"; [m.ball((0, -.34+.20*i, .02+.01*i), .27-.030*abs(i-1), W if i % 2 else G, (1.15, .70, .58), 2, mat="body") for i in range(5)]; bo = m.obj("body", root, (0, 0, .30))
        h = M(3); h.ball((0, -.06, 0), .20, W, (1.15, .85, .6), 2, mat="body"); [h.ball((s*.06, -.18, .09), .028, "#101010") for s in (-1, 1)]; [h.cyl((s*.05, -.22, -.03), .03, .008, .12, "#2a1c14", 5, (95, 0, s*8), base=True) for s in (-1, 1)]; h.obj("head", bo, (0, -.46, .02))
        t = M(4); pts = [(0, 0, 0), (0, .26, .10), (0, .46, .34), (0, .50, .64), (0, .34, .90), (0, .08, 1.02)]; t.loft(tube(pts+[(0, -.10, .99)], [.12, .115, .10, .09, .08, .075, .07], 8), G, "body"); [t.ball(p, .165-.012*i, W if i % 2 else G, (1, 1.15, 1), 2, mat="body") for i, p in enumerate(pts)]; t.ball((0, -.12, .98), .13, W, (1, 1.1, 1), 2, mat="wing"); t.loft(tube([(0, -.18, .98), (0, -.32, .90), (0, -.36, .74)], [.06, .04, .004], 6), "#2a1410"); t.obj("tail", bo, (0, .46, .06))
        for s, n in ((-1, "R"), (1, "L")):
            w = M(5); w.loft(tube([(0, 0, 0), (s*.26, -.10, .06), (s*.34, -.38, .06)], [.055, .06, .07], 6), G, "body"); w.ball((s*.32, -.56, .06), .16, W, (.85, 1.25, .62), 2, mat="wing"); w.loft(tube([(s*.26, -.68, .06), (s*.24, -.86, .06), (s*.32, -1.0, .06)], [.065, .05, .006], 6), W, "wing"); w.loft(tube([(s*.40, -.66, .06), (s*.45, -.82, .06), (s*.36, -.97, .06)], [.055, .04, .006], 6), G, "wing"); w.obj("wing"+n, bo, (s*.20, -.44, .0))
        for i in range(8): s = -1 if i < 4 else 1; k = i % 4; l = M(); l.loft(tube([(0, 0, 0), (s*.28, 0, .16), (s*.52, 0, -.24)], [.035, .030, .008], 5), G, "body"); o = l.obj(f"leg{i}", root, (s*.20, -.24+k*.17, .26)); o.rotation_euler = (0, 0, s*rad(-24+k*18))
        return root
    C["sands_scorpion"] = scorpion
    def beetle():
        root = empty("root"); m = M(); W = "#ffffff"; m.ball((0, .10, .06), .36, W, (1, 1.30, .78), 2, mat="body"); m.box((0, .14, .34), (.018, .78, .02), "#15110f"); m.ball((0, -.34, .06), .25, W, (1.12, .7, .8), 2, mat="wing"); m.ball((0, .08, -.10), .30, "#2a201a", (1, 1.3, .5), 2); bo = m.obj("body", root, (0, 0, .30)); h = M(3); h.ball((0, -.08, 0), .16, W, (1.2, .9, .7), 2, mat="wing"); [h.poly([(0, 0), (.06, .02), (.03, .18)], .04, "#2a201a", pos=(-.12+.06*i, -.18, .02), rot=(-70, 0, -16+8*i)) for i in range(5)]; [h.ball((s*.13, -.12, .06), .03, "#101010") for s in (-1, 1)]; h.obj("head", bo, (0, -.50, .02))
        for i in range(8): s = -1 if i < 4 else 1; k = i % 4; l = M(); l.loft(tube([(0, 0, 0), (s*.22, 0, .08), (s*.38, 0, -.22)], [.035, .03, .010], 5), "#2a201a"); o = l.obj(f"leg{i}", root, (s*.24, -.26+k*.19, .24)); o.rotation_euler = (0, 0, s*rad(-28+k*20))
        return root
    C["sands_beetle"] = beetle
    def maw():
        """Something that lives under the dunes, seen from the front, which is all that anybody has seen."""
        root = empty("root"); sk = D("#b88a5c", "scales"); dk = D("#8f6440", "scales"); m = M(); P = [(0, .7, -.5), (0, .55, .35), (0, .15, 1.05), (0, -.15, 1.55)]; m.loft(tube(P, [.78, .74, .66, .62], 14, side=(1, 0, 0)), lambda k, i: sk if (i+k) % 5 else dk, tex="scales"); [m.ring(tuple(Vector(P[0]).lerp(Vector(P[1]), t) if t <= 1 else Vector(P[1]).lerp(Vector(P[2]), t-1) if t <= 2 else Vector(P[2]).lerp(Vector(P[3]), t-2)), .78-.045*t, .07, dk, 14, 5, (18*min(t, 2), 0, 0)) for t in (.5, .9, 1.3, 1.7, 2.1, 2.5)]
        for i in range(14): a = i*.449; nature.stoneball(m, (math.cos(a)*1.15, .62+math.sin(a)*1.0, -.02), .26+.10*(i % 3), SANDR, (1, 1, .6), 5, 1)
        bo = m.obj("body", root, (0, 0, .0)); h = M(3); h.loft(tube([(0, .10, -.05), (0, -.18, .22), (0, -.42, .42), (0, -.62, .56)], [.62, .70, .82, .86], 14, side=(1, 0, 0)), sk, tex="scales", caps=(True, False)); h.loft(tube([(0, -.62, .56), (0, -.50, .48), (0, -.22, .26)], [.86, .62, .20], 14, side=(1, 0, 0)), ["#7a2a26", "#3a1212"], tex="fur", caps=(False, True))
        ax = Vector((0, -.80, .58)).normalized(); u = Vector((1, 0, 0)); v = ax.cross(u); cen = Vector((0, -.60, .545))
        for ring, (rr, L, n) in enumerate(((.80, .34, 14), (.58, .24, 10))):
            for i in range(n): a = 2*math.pi*(i+.5*ring)/n; b = cen-ax*.08*ring+(u*math.cos(a)+v*math.sin(a))*rr; tip = b+ax*L*.55-(u*math.cos(a)+v*math.sin(a))*L*.75; h.loft(tube([b, (b+tip)/2+ax*.05, tip], [.065, .045, .004], 5), "#f2ead2")
        for i in range(5): a = rad(20+35*i); b = cen-ax*.35+(u*math.cos(a)+v*math.sin(a))*.80; h.ball(b, .075, "#1a1410"); h.ball(b+ax*.03, .035, "#ffce4a")
        h.obj("head", bo, (0, -.20, 1.62)); return root
    C["sands_maw"] = maw
    def clayman():
        """A servant made of fired clay, with thumb holes for eyes. It has the joints of a person."""
        root = empty("root"); W = "#ffffff"; G = "#dedede"; K = "#1c120c"
        def part(name, par, at, f): m = M(len(name)*3); m.tex = "plaster"; f(m); return m.obj(name, par, at)
        hips = part("hips", root, (0, 0, .78), lambda m: m.lathe([(.17, -.12), (.24, -.02), (.20, .10)], W, 12, mat="body")); torso = part("torso", hips, (0, 0, .08), lambda m: (m.lathe([(.19, 0), (.24, .16), (.29, .36), (.26, .50), (.10, .58)], [W, W, G, W], 12, mat="body", scale=(1, .78, 1)), m.ring((0, 0, .30), .275, .018, G, 14, 4, scale=(1, .8, 1), mat="wing"), m.box((0, -.225, .42), (.16, .03, .10), G, mat="wing")))
        part("head", torso, (0, 0, .60), lambda m: (m.lathe([(.07, -.03), (.09, .02), (.16, .09), (.18, .22), (.14, .34), (.05, .40)], W, 12, mat="body"), [m.ball((s*.065, -.155, .22), .034, K, (1, .6, 1.1), 1) for s in (-1, 1)], m.box((0, -.168, .115), (.075, .03, .016), K), m.cyl((0, 0, .37), .06, .04, .07, G, 8, base=True, mat="wing")))
        for k, x in (("R", -1), ("L", 1)):
            arm = part("arm"+k, torso, (x*.31, 0, .46), lambda m: (m.ball((0, 0, 0), .10, G, sub=2, mat="wing"), m.lathe([(.075, -.26), (.085, -.12), (.07, 0)], W, 9, mat="body"))); fore = part("fore"+k, arm, (0, 0, -.28), lambda m: (m.lathe([(.055, -.24), (.075, -.10), (.065, .02)], W, 9, mat="body"), m.ball((0, 0, -.28), .075, G, (1, 1, 1.1), 2, mat="wing"))); empty("hand"+k, fore, (0, -.02, -.28))
            leg = part("leg"+k, hips, (x*.115, 0, -.06), lambda m: m.lathe([(.085, -.34), (.11, -.16), (.10, .02)], W, 10, mat="body")); part("shin"+k, leg, (0, 0, -.36), lambda m: (m.lathe([(.09, -.34), (.095, -.14), (.08, .02)], W, 10, mat="body"), m.ball((0, -.05, -.34), .10, G, (1, 1.5, .55), 2, mat="wing")))
        return root
    C["sands_clayman"] = clayman
    def temper():
        """Four hundred years of a king's temper: robes of sand, a sundial for a crown and fire where the face was."""
        root = empty("root"); S = D("#c89a5c", "sand"); S2 = D("#a87a44", "sand"); F = "#ff7a2a"
        def part(name, par, at, f): m = M(len(name)*5); m.aod = .4; f(m); return m.obj(name, par, at)
        hips = part("hips", root, (0, 0, .95), lambda m: (m.lathe([(.78, -.95), (.70, -.70), (.46, -.30), (.32, .10)], [S2, S, S], 14, tex="sand"), [m.loft(tube([(math.cos(a)*.76, math.sin(a)*.76, -.93), (math.cos(a+.5)*.58, math.sin(a+.5)*.58, -.50), (math.cos(a+.9)*.38, math.sin(a+.9)*.38, .0)], [.075, .055, .02], 5), D("#dcb478", "sand")) for a in [k*.785 for k in range(8)]], m.ring((0, 0, .06), .34, .06, GOLD, 14, 5)))
        torso = part("torso", hips, (0, 0, .10), lambda m: (m.loft([oval((0, 0, 0), .32, .24, 12), oval((0, 0, .28), .42, .30, 12, 2.4), oval((0, 0, .56), .52, .31, 12, 2.6), oval((0, 0, .72), .22, .18, 12)], [S, S, S2], tex="sand"), m.box((0, -.28, .42), (.13, .06, .44), F, mat="glow"), [m.box((s*.17, -.29, .40), (.03, .04, .30), F, (0, s*24, 0), mat="glow") for s in (-1, 1)], [m.ball((s*.50, 0, .60), .21, GOLD, (1.1, 1, .7), 2, tex="metal") for s in (-1, 1)], m.lathe([(.44, .56), (.34, .74), (.26, .80)], GOLD, 12, scale=(1, .72, 1))))
        part("head", torso, (0, -.03, .78), lambda m: (m.ball((0, 0, .15), .22, S2, (.92, 1, 1.15), 2, tex="sand"), m.ball((0, -.13, .13), .15, F, (.9, .7, 1.1), 2, mat="glow"), [m.box((s*.075, -.235, .19), (.085, .04, .035), "#fff0b0", (0, s*18, 0), mat="glow") for s in (-1, 1)], m.cyl((0, 0, .32), .44, .42, .07, GOLD, 16, base=True), [m.box((math.cos(a)*.35, math.sin(a)*.35, .40), (.10, .03, .02), "#5a3a1a", (0, 0, math.degrees(a))) for a in [k*.5236 for k in range(12)]], m._add([(-.03, -.34, .39), (.03, -.34, .39), (.03, .30, .39), (-.03, .30, .39), (-.03, .30, .98), (.03, .30, .98)], [(0, 1, 2, 3), (0, 3, 4), (1, 5, 2), (0, 4, 5, 1), (3, 2, 5, 4)], GOLD), m.loft([oval((0, -.17, .02), .12, .06, 8), oval((0, -.20, -.18), .08, .05, 8), oval((0, -.17, -.34), .02, .02, 8)], S, tex="sand")))
        for k, x in (("R", -1), ("L", 1)):
            arm = part("arm"+k, torso, (x*.54, 0, .56), lambda m: m.loft([oval((x*.02, 0, .02), .15, .15, 10), oval((x*.05, 0, -.36), .19, .18, 10)], S, tex="sand")); fore = part("fore"+k, arm, (x*.05, 0, -.34), lambda m: (m.loft([oval((0, 0, .04), .17, .17, 10), oval((0, 0, -.24), .25, .24, 10), oval((0, .03, -.40), .27, .28, 10)], [S, S2], tex="sand"), m.ring((0, .02, -.38), .26, .025, GOLD, 10, 4), m.ball((0, 0, -.44), .13, F, (1, 1, 1.1), 2, mat="glow"))); empty("hand"+k, fore, (0, -.04, -.46))
        return root
    C["sands_temper"] = temper
    def devil():
        root = empty("root"); S = D("#d8b478", "sand"); m = M(); m.ao = .3; m.smooth = 80; [m.lathe([(r, z), (r*1.10, z+.10), (r*1.02, z+.20)], [shade(S, .9+.05*(i % 3)), shade(S, 1.05)], 12, (.05*math.sin(i*1.9), .05*math.cos(i*1.9), 0), (4*math.sin(i*1.3), 4*math.cos(i*1.7), 0), tex="sand") for i, (r, z) in enumerate(((.12, .0), (.18, .22), (.26, .44), (.35, .68), (.46, .92)))]; bo = m.obj("body", root, (0, 0, .15)); h = M(3); h.lathe([(.50, -.05), (.60, .12), (.54, .30), (.36, .40)], [S, shade(S, 1.08), shade(S, .8)], 13, tex="sand"); [h.ball((s*.20, -.50, .12), .085, "#2a1a10", (1, .6, 1.2), 2) for s in (-1, 1)]; [h.ball((s*.20, -.55, .13), .035, "#ffd24a") for s in (-1, 1)]; h.obj("head", bo, (0, 0, 1.15))
        for s, n in ((-1, "R"), (1, "L")): w = M(4); w.loft(tube([(0, 0, 0), (s*.26, -.10, .10), (s*.48, -.26, -.02), (s*.60, -.42, -.06)], [.09, .075, .06, .02], 7), S, tex="sand"); w.obj("wing"+n, bo, (s*.44, 0, .92))
        return root
    C["sands_devil"] = devil
