"""Animals and monsters that go on four legs, built from smooth rings along the body. Run: blender-python tools/build_beasts.py [name,...]
The parts keep the names the game animates: body, head, jaw, leg0-3 with knee0-3, tail, wingL/R. They face -Y.
"body" and "wing" are the paints that hunting animals and wolves are dyed with."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from blender_lib import *
import nature
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); OUT = os.path.join(ROOT, "assets/models")
W = "#ffffff"; G = "#dcdcdc"; D = "#b4b4b4"; BLACK = "#15110f"
def M(seed=7): m = Mesh(seed); m.jit = .02; m.aod = .3; m.ao = .75; m.smooth = 64; m.ground = False; return m
def hoop(y, z, rx, up, down, n=10, sq=2.2):
    """A ring that stands up, across the body: rx half width, up and down from height z."""
    out = []
    for i in range(n):
        a = 2*math.pi*(i+.5)/n; c, s = math.cos(a), math.sin(a); k = (abs(c)**sq+abs(s)**sq)**(-1/sq); out.append(Vector((c*k*rx, y, z+s*k*(up if s > 0 else down))))
    return out
def trunk(m, rows, col, mat="vc", tex="fur", n=10): m.loft([hoop(*r, n=n) for r in rows], col, mat, tex=tex)
def eyes(m, x, y, z, r=.024, c="#1a1410", white=None):
    for s in (-1, 1):
        if white: m.ball((s*x, y+.006, z), r*1.35, white, (.6, 1, 1))
        m.ball((s*(x+.006), y-.004, z), r, c, (.6, 1, 1))
def legs(root, at, h, knee, r, col, mat="vc", foot=None, hind=.10, tex="fur"):
    """at: (x, y) of the front pair and the hind pair. knee is its height. The hind knee sits forward and the hock back."""
    for i, (sx, k) in enumerate(((-1, 0), (1, 0), (-1, 1), (1, 1))):
        x, y = at[k][0]*sx, at[k][1]; b = hind if k else 0; m = M(i+2); m.loft(tube([(0, 0, .06), (0, -b*.4, -(h-knee)*.45), (0, -b*.2, -(h-knee))], [(r*1.35, r*1.9 if k else r*1.6), (r*1.05, r*1.35), (r*.72, r*.82)], 6), col, mat, tex=tex); up = m.obj(f"leg{i}", root, (x, y, h))
        m = M(i+6); m.loft(tube([(0, 0, .03), (0, b*.9, -knee*.42), (0, b*.45, -knee*.86)], [(r*.72, r*.82), (r*.56, r*.62), (r*.60, r*.66)], 6), col, mat, tex=tex); (foot or hoof)(m, 0, b*.45, -knee, r); m.obj(f"knee{i}", up, (0, -b*.2, -(h-knee)))
def hoof(m, x, y, z, r): m.loft([hoop_flat(x, y, z+.0, r*.80, r*.98), hoop_flat(x, y, z+r*.95, r*.66, r*.76)], "#2a221c", tex="metal")
def hoop_flat(x, y, z, a, b, n=6): return [Vector((x+math.cos(2*math.pi*(i+.5)/n)*a, y+math.sin(2*math.pi*(i+.5)/n)*b, z)) for i in range(n)]
def paw(col, mat, claws="#2a2420"):
    def f(m, x, y, z, r):
        m.loft([hoop(y+r*.9, z+r*.45, r*.8, r*.55, r*.45, 6), hoop(y-r*.8, z+r*.42, r*1.0, r*.50, r*.42, 6), hoop(y-r*2.0, z+r*.25, r*.7, r*.28, r*.25, 6)], col, mat, tex="fur"); [m.cyl((x+s*r*.5, y-r*2.1, z+r*.16), r*.16, 0, r*.7, claws, 4, (90, 0, 0), base=True) for s in (-1, 0, 1)]
    return f
def cow(coat="#efe9dc", patch="#7a4a2e"):
    root = empty("root"); m = M(); R = random.Random(5); spots = [(R.randint(0, 6), R.randint(0, 9), R.uniform(1.0, 2.1)) for _ in range(7)]
    paint = lambda k, i: patch if any(math.hypot((k-a)*1.2, min(abs(i-b), 10-abs(i-b))) < r for a, b, r in spots) else coat
    trunk(m, [(-.70, .06, .10, .10, .14), (-.62, .04, .20, .20, .26), (-.40, .02, .27, .26, .33), (-.08, .0, .30, .26, .36), (.24, .0, .31, .27, .36), (.50, .03, .28, .26, .30), (.66, .05, .20, .21, .22), (.72, .06, .09, .10, .12)], paint)
    m.ball((0, .40, -.35), .125, "#e6a79a", (1, 1.1, .75), 1, tex="flat"); [m.cyl((x, y, -.47), .018, .014, .07, "#d88f84", 5) for x in (-.05, .05) for y in (.35, .46)]; bo = m.obj("body", root, (0, 0, .86))
    h = M(3); trunk(h, [(.10, -.06, .13, .15, .20), (-.08, .02, .12, .14, .16), (-.20, .05, .115, .12, .12), (-.34, .01, .095, .10, .10), (-.46, -.03, .085, .075, .085), (-.51, -.03, .070, .060, .070)], lambda k, i: ("#8a5636", patch, patch, patch, "#e6b8a8")[k] if 2 <= i <= 7 or k > 3 else patch, n=8); eyes(h, .100, -.235, .085, .022); [h.ball((s*.032, -.512, -.015), .013, "#8a5a52") for s in (-1, 1)]
    for s in (-1, 1): h.loft(tube([(s*.07, -.12, .15), (s*.16, -.13, .20), (s*.20, -.15, .30)], [.032, .024, .004], 5), "#e8dcc0", tex="flat"); h.loft([[(s*.10, -.09, .13), (s*.10, -.05, .07)], [(s*.21, -.10, .14), (s*.20, -.04, .05)], [(s*.29, -.08, .08), (s*.28, -.05, .05)]], [patch, shade(patch, 1.2)], closed=False)
    h.obj("head", bo, (0, -.66, .22)); legs(root, ((.17, -.46), (.18, .50)), .58, .28, .072, coat); t = M(4); t.loft(tube([(0, 0, 0), (0, .08, -.10), (0, .10, -.34), (0, .10, -.52)], [.026, .020, .014, .010], 5), coat, tex="fur"); t.ball((0, .10, -.58), .045, patch, (1, 1, 1.7), tex="fur"); t.obj("tail", bo, (0, .70, .12)); return root
def sheep(shorn=False):
    root = empty("root"); m = M(); c = "#e2d2bc" if shorn else "#efeadd"; k = .74 if shorn else 1
    if shorn: trunk(m, [(-.40, .03, .07, .08, .10), (-.32, .02, .15, .15, .18), (.0, 0, .18, .17, .20), (.30, .02, .17, .17, .17), (.42, .03, .07, .08, .08)], c, tex="flat")
    else:
        trunk(m, [(-.42, .03, .10, .10, .12), (-.33, .02, .21, .20, .22), (.0, 0, .25, .24, .25), (.32, .02, .23, .23, .22), (.46, .03, .10, .11, .12)], c); m.lit = [True]*len(m.f); m.ao = .45; R = random.Random(3)
        for i in range(26): a = R.uniform(-.7, 3.84); y = R.uniform(-.36, .38); m.ball((math.cos(a)*.215, y, .01+math.sin(a)*.20), R.uniform(.070, .105), shade(c, R.uniform(.92, 1.04)), sub=1, rough=.12, tex="fur")
    bo = m.obj("body", root, (0, 0, .50)); f = "#3a3430"; h = M(3); trunk(h, [(.08, -.03, .085, .09, .11), (-.06, .03, .085, .085, .09), (-.16, .02, .075, .075, .075), (-.27, -.02, .056, .052, .056), (-.32, -.02, .040, .036, .042)], f, n=8); eyes(h, .072, -.150, .055, .018, "#1a1410", "#e8dc9a")
    if not shorn: [h.ball((x, y, z), .062, c, sub=1, rough=.12, tex="fur") for x, y, z in ((0, -.05, .115), (.055, .0, .10), (-.055, .0, .10), (0, .05, .10))]
    for s in (-1, 1): h.loft([[(s*.07, -.03, .06), (s*.07, .01, .03)], [(s*.15, -.02, .03), (s*.14, .03, .0)], [(s*.19, .0, -.02), (s*.18, .02, -.03)]], f, closed=False)
    h.obj("head", bo, (0, -.42, .14)); legs(root, ((.12, -.24), (.12, .26)), .36, .18, .040, f, hind=.05); t = M(4); t.ball((0, .03, -.02), .055, c, (1, 1, 1.4), tex="fur"); t.obj("tail", bo, (0, .44, .06)); return root
def wolf():
    root = empty("root"); m = M(); trunk(m, [(-.56, .10, .08, .10, .12), (-.46, .06, .15, .16, .22), (-.26, .02, .175, .18, .25), (.02, .02, .150, .16, .18), (.28, .03, .140, .15, .13), (.46, .03, .125, .14, .14), (.56, .04, .05, .07, .08)], lambda k, i: G if 5 <= i <= 9 else (W if k < 3 else "#ececec"), "body")
    for k in range(8): a = math.pi*(.10+.80*k/7); m._add([(math.cos(a)*.172, -.44, .08+math.sin(a)*.172), (math.cos(a+.24)*.172, -.42, .08+math.sin(a+.24)*.172), (math.cos(a+.12)*.215, -.22, .06+math.sin(a+.12)*.215)], [(0, 1, 2)], [(G, W)[k % 2]], "body", tex="fur", ghost=True)
    bo = m.obj("body", root, (0, 0, .58)); h = M(3); trunk(h, [(.12, -.06, .11, .12, .16), (-.02, .02, .115, .115, .13), (-.12, .04, .105, .095, .095), (-.18, .02, .070, .070, .065), (-.29, .0, .050, .048, .040), (-.36, .0, .040, .040, .034)], lambda k, i: G if 5 <= i <= 8 else W, "body", n=9); h.ball((0, -.375, .018), .022, BLACK); eyes(h, .068, -.150, .085, .016, "#1a1410", "#e8b82a")
    for s in (-1, 1): h.loft([[(s*.045, -.05, .10), (s*.105, -.03, .09), (s*.075, .02, .10)], [(s*.085, -.02, .235), (s*.090, -.018, .234), (s*.087, -.012, .234)]], W, "body", tex="fur"); [h.cyl((s*.026, y, -.028), .008, 0, .032, "#f4efe0", 4, (180, 0, 0), base=True) for y in (-.33, -.29)]
    hd = h.obj("head", bo, (0, -.52, .18)); j = M(4); trunk(j, [(.02, -.0, .050, .012, .030), (-.12, .0, .038, .012, .024), (-.19, .0, .024, .010, .016)], G, "body", n=6); j.obj("jaw", hd, (0, -.15, -.040)); legs(root, ((.095, -.36), (.095, .38)), .48, .24, .050, W, "body", paw(G, "body"), .09)
    t = M(5); t.loft(tube([(0, 0, 0), (0, .12, -.06), (0, .27, -.16), (0, .40, -.24), (0, .50, -.26)], [.035, .060, .075, .055, .006], 7), [W, W, G, D], "body", tex="fur"); t.obj("tail", bo, (0, .54, .08)); return root
def drake():
    c = dye("#a83a2c", "scales"); d = dye("#d8a45a", "scales"); dk = shade(c, .62); root = empty("root"); m = M(); belly = lambda k, i: d if 6 <= i <= 8 else (shade(c, 1.1) if 1 <= i <= 3 else c)
    trunk(m, [(-.86, .20, .16, .17, .20), (-.70, .10, .30, .27, .32), (-.36, .02, .42, .34, .40), (.10, .0, .46, .34, .40), (.54, .02, .38, .31, .32), (.86, .06, .24, .22, .22), (1.0, .08, .14, .14, .14)], belly, tex="scales")
    for k in range(6): y = -.62+.28*k; m._add([(-.05, y-.09, .33-.02*abs(k-2)), (.05, y-.09, .33-.02*abs(k-2)), (0, y+.10, .33-.02*abs(k-2)), (0, y+.10, .60-.04*abs(k-2))], [(0, 1, 3), (1, 2, 3), (2, 0, 3)], ["#3a2220", "#4a2c28", "#2e1a18"])
    bo = m.obj("body", root, (0, 0, .92)); h = M(3); P = [(0, .10, -.10), (0, -.16, .12), (0, -.30, .40), (0, -.36, .66), (0, -.46, .84)]; h.loft(tube(P, [(.20, .22), (.175, .185), (.150, .155), (.135, .140), (.140, .130)], 10, side=(1, 0, 0)), lambda k, i: d if 2 <= (i % 10) <= 3 else c, tex="scales")
    trunk(h, [(-.34, .86, .15, .13, .12), (-.48, .92, .185, .14, .13), (-.62, .90, .165, .12, .10), (-.78, .85, .125, .085, .06), (-.96, .82, .100, .065, .05), (-1.06, .81, .070, .045, .04)], lambda k, i: shade(c, 1.12) if 1 <= i <= 2 else c, tex="scales", n=8); eyes(h, .150, -.640, .945, .030, "#1a1410", "#ffd83a"); [h.ball((s*.04, -1.055, .85), .016, "#2a1210") for s in (-1, 1)]
    for s in (-1, 1): h.loft(tube([(s*.09, -.42, 1.00), (s*.15, -.26, 1.12), (s*.17, -.06, 1.18), (s*.15, .10, 1.28)], [.050, .042, .028, .004], 6), ["#c8b48a", "#dccaa0", "#efe0b8"], tex="flat"); h.box((s*.125, -.63, .985), (.07, .20, .035), dk, (0, s*18, 0)); [h.cyl((s*.085, y, .80), .013, 0, .06, "#f4efe0", 4, (180, 0, 0), base=True) for y in (-1.0, -.93, -.86)]
    for k in range(4): h._add([(-.03, .02-.13*k, .10+.22*k), (.03, .02-.13*k, .10+.22*k), (0, .13-.10*k, .20+.22*k)], [(0, 1, 2)], "#3a2220")
    hd = h.obj("head", bo, (0, -.78, .16)); j = M(4); trunk(j, [(.04, 0, .130, .02, .06), (-.18, 0, .105, .02, .05), (-.40, .01, .075, .02, .035), (-.50, .02, .045, .015, .02)], lambda k, i: d if 5 <= i <= 6 else c, tex="scales", n=8); [j.cyl((s*.07, -.36+.08*k, .015), .012, 0, .05, "#f4efe0", 4, base=True) for s in (-1, 1) for k in range(3)]; j._add([(-.05, -.02, .022), (.05, -.02, .022), (.035, -.42, .030), (-.035, -.42, .030)], [(0, 1, 2, 3)], "#8a2a30"); j.obj("jaw", hd, (0, -.54, .800))
    legs(root, ((.34, -.52), (.36, .56)), .74, .38, .130, c, foot=paw(c, "vc", "#efe0b8"), hind=.16, tex="scales")
    t = M(5); t.loft(tube([(0, -.10, .02), (0, .30, -.06), (0, .75, -.22), (0, 1.20, -.36), (0, 1.62, -.38), (0, 1.90, -.30)], [.19, .155, .115, .078, .045, .02], 8), lambda k, i: shade(c, 1.06-.03*k), tex="scales"); t._add([(-.13, 1.86, -.30), (0, 1.74, -.31), (.13, 1.86, -.30), (0, 2.14, -.24)], [(0, 1, 3), (1, 2, 3)], "#3a2220"); t.obj("tail", bo, (0, .98, .08))
    for s, n in ((1, "L"), (-1, "R")):
        w = M(6); w.ao = .3; w.loft(tube([(0, 0, 0), (s*.36, -.08, .46), (s*.72, .04, .62)], [.060, .046, .034], 5), c, tex="scales"); tips = [(s*1.62, .10, .60), (s*1.46, .62, .26), (s*1.06, .92, .04), (s*.52, .94, -.06)]; elbow = (s*.72, .04, .62); [w.loft(tube([elbow, tuple(elbow[i]*.4+t_[i]*.6+(.07 if i == 2 else 0) for i in range(3)), t_], [.026, .018, .005], 4), dk) for t_ in tips]
        mem = [(s*.72, .04, .60)]; ring = []
        for a, b in zip(tips, tips[1:]): ring += [a, tuple((a[i]+b[i])*.5+((-.16*(a[i]+b[i]-2*elbow[i])*.5) if i < 2 else .05) for i in range(3))]
        ring += [tips[-1], (s*.10, .62, .0), (s*.02, .10, -.02)]; V = mem+ring; col = "#8a2a22"; F = [(0, k, k+1) if s < 0 else (0, k+1, k) for k in range(1, len(V)-1)]; w._add(V, F, [shade(col, .86+.16*(k % 2)) for k in range(len(F))], tex="fur"); w._add([(s*.02, .02, -.02), (s*.36, -.06, .44), (s*.72, .04, .60), (s*.02, .10, -.02)], [(0, 1, 2, 3) if s < 0 else (3, 2, 1, 0)], shade(col, .9), tex="fur"); w.obj("wing"+n, bo, (s*.24, -.34, .24))
    return root
def golem():
    """Blocks of basalt held together by fire: each block bites into the next, with glowing seams between."""
    root = empty("root"); s, d = "#6d6a72", "#55525a"; F = "#ff8a2a"
    def rocks(name, par, at, blocks, extra=None):
        m = M(len(name)*3); m.smooth = 30; m.aod = .4
        for (x, y, z), r, sc, c in blocks: nature.stoneball(m, (x, y, z), r, c, sc, 7, 2, rough=.04)
        if extra: extra(m)
        return m.obj(name, par, at)
    hips = rocks("hips", root, (0, 0, .92), [((0, 0, 0), .36, (1.15, .9, .75), d)], lambda m: m.ball((0, 0, .20), .24, F, (1.1, .9, .5), mat="glow"))
    def chest(m): m.ball((0, -.36, .52), .15, F, (1, .5, 1.1), mat="glow"); [m.box((x, -.44, z), (.035, .05, l), F, (0, a, 0), mat="glow") for x, z, l, a in ((.16, .62, .26, 50), (-.15, .66, .24, -46), (.12, .34, .22, -38), (-.13, .32, .24, 34))]
    torso = rocks("torso", hips, (0, 0, .14), [((0, .02, .44), .56, (1.20, .85, .95), s), ((.44, .02, .72), .34, (1.1, 1, .9), d), ((-.44, .02, .72), .34, (1.1, 1, .9), d), ((0, .18, .86), .30, (1.4, .8, .8), d)], chest)
    rocks("head", torso, (0, -.10, .92), [((0, 0, .10), .24, (1.05, 1, .85), s), ((0, -.10, -.02), .17, (1.2, 1, .6), d)], lambda m: [m.box((x*.09, -.225, .12), (.085, .05, .045), "#ffd23a", (0, x*14, 0), mat="glow") for x in (-1, 1)])
    for k, x in (("R", -1), ("L", 1)):
        arm = rocks("arm"+k, torso, (x*.62, 0, .72), [((x*.05, 0, -.20), .24, (.95, .95, 1.35), d)], lambda m: m.ball((x*.06, 0, -.44), .13, F, mat="glow")); fore = rocks("fore"+k, arm, (x*.06, 0, -.46), [((0, 0, -.22), .28, (1, 1, 1.25), s), ((0, -.05, -.50), .24, (1.1, 1.1, .85), d)]); empty("hand"+k, fore, (0, 0, -.5))
        leg = rocks("leg"+k, hips, (x*.24, 0, -.12), [((0, 0, -.18), .23, (1, 1, 1.25), d)], lambda m: m.ball((0, 0, -.38), .12, F, mat="glow")); rocks("shin"+k, leg, (0, 0, -.40), [((0, 0, -.16), .24, (1, 1.05, 1.0), s), ((0, -.08, -.32), .22, (1.15, 1.5, .55), d)])
    return root
ALL = dict(cow=cow, sheep=sheep, sheep_shorn=lambda: sheep(True), wolf=wolf, drake=drake, golem=golem)
if __name__ == "__main__":
    for n, f in ALL.items():
        if len(sys.argv) > 1 and n not in sys.argv[1].split(","): continue
        reset(); r = f(); t = sum(len(p.vertices)-2 for o in bpy.data.objects if o.type == "MESH" for p in o.data.polygons); export([r], f"{OUT}/char_{n}.glb"); bpy.ops.wm.save_as_mainfile(filepath=f"{ROOT}/assets_src/char_{n}.blend"); print("BEAST", n, t, "triangles")
