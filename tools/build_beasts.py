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
        x, y = at[k][0]*sx, at[k][1]; b = hind if k else 0; m = M(i+2); m.loft(tube([(0, 0, .06+r*1.1), (0, 0, .06+r*.75), (0, 0, .06), (0, -b*.4, -(h-knee)*.45), (0, -b*.2, -(h-knee))], [(r*.45, r*.6), (r*1.05, r*1.35), (r*1.35, r*1.9 if k else r*1.6), (r*1.05, r*1.35), (r*.72, r*.82)], 8), col, mat, tex=tex); up = m.obj(f"leg{i}", root, (x, y, h))
        m = M(i+6); m.loft(tube([(0, 0, .03), (0, b*.9, -knee*.42), (0, b*.45, -knee*.86)], [(r*.72, r*.82), (r*.56, r*.62), (r*.60, r*.66)], 8), col, mat, tex=tex); (foot or hoof)(m, 0, b*.45, -knee, r); m.obj(f"knee{i}", up, (0, -b*.2, -(h-knee)))
def hoof(m, x, y, z, r): m.loft([hoop_flat(x, y, z+.0, r*.80, r*.98), hoop_flat(x, y, z+r*.95, r*.66, r*.76)], "#2a221c", tex="metal")
def hoop_flat(x, y, z, a, b, n=6): return [Vector((x+math.cos(2*math.pi*(i+.5)/n)*a, y+math.sin(2*math.pi*(i+.5)/n)*b, z)) for i in range(n)]
def paw(col, mat, claws="#2a2420"):
    def f(m, x, y, z, r):
        m.loft([hoop(y+r*.9, z+r*.45, r*.8, r*.55, r*.45, 6), hoop(y-r*.8, z+r*.42, r*1.0, r*.50, r*.42, 6), hoop(y-r*2.0, z+r*.25, r*.7, r*.28, r*.25, 6)], col, mat, tex="fur"); [m.cyl((x+s*r*.5, y-r*2.1, z+r*.16), r*.16, 0, r*.7, claws, 4, (90, 0, 0), base=True) for s in (-1, 0, 1)]
    return f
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
ALL = dict(sheep=sheep, sheep_shorn=lambda: sheep(True), wolf=wolf)
if __name__ == "__main__":
    for n, f in ALL.items():
        if len(sys.argv) > 1 and n not in sys.argv[1].split(","): continue
        reset(); r = f(); t = sum(len(p.vertices)-2 for o in bpy.data.objects if o.type == "MESH" for p in o.data.polygons); export([r], f"{OUT}/char_{n}.glb"); bpy.ops.wm.save_as_mainfile(filepath=f"{ROOT}/assets_src/char_{n}.blend"); print("BEAST", n, t, "triangles")
