"""The quizzing glass, the eye that stands for the skill, and the glint in the grass. Run: blender-python tools/packs/notice.py"""
import sys, os, math; sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
def items(F, G):
    def quizglass(m, a, b):
        m.ring((0, 0, .16), .135, .020, a, 22, 6, (90, 0, 0), tex="metal"); m.cyl((0, .006, .16), .125, .125, .012, b, 20, (90, 0, 0)); m.box((-.045, -.012, .205), (.030, .004, .085), "#ffffff", (0, 38, 0)); m.box((-.005, -.012, .215), (.014, .004, .050), "#ffffff", (0, 38, 0))
        m.cyl((0, 0, -.02), .022, .016, .06, a, 8, base=True, tex="metal"); m.cyl((0, 0, -.24), .024, .030, .22, "#7c5cb4", 8, base=True, tex="grain"); m.ball((0, 0, -.25), .034, a, (1, 1, .8), 2)
    F.update(quizglass=(quizglass, G["LONG"]))
def props(P, g):
    def glint(m):
        """Four thin rays and a middle. It is only there if you look."""
        for r, l in ((0, .30), (90, .30), (45, .15), (-45, .15)):
            for s in (-1, 1): m.cyl((0, 0, .34), .026, .001, l, "#fff4c0", 4, (0, r if s > 0 else r+180, 0), base=True, mat="glow")
        m.ball((0, 0, .34), .050, "#ffffff", (1, 1, 1), 2, mat="glow"); m.ball((.10, -.06, .02), .045, "#d8b060", (1.2, 1, .5), 2); m.ball((-.08, .05, .015), .030, "#c8a0d8", (1, 1, .5), 2)
    P["no_glint"] = glint
_items = items
def items(F, G):
    _items(F, G)
    from blender_lib import shade
    from mathutils import Vector
    def longcape(m, c, d):
        """A long cape on a peg, in bands: one colour for each thing that somebody finished."""
        cols = ["#9b2d1f", "#d0741e", "#c9c4a0", "#2f8a56", "#2f7fa8", "#3f4fb8", "#c65a86", "#4a7a3a", "#a07a4a"]; n = 18; H = [(.30, .13, .11, .02), (.16, .24, .16, .06), (-.10, .28, .18, .10), (-.40, .33, .20, .13), (-.62, .37, .22, .15)]
        def at(z):
            for a, b in zip(H, H[1:]):
                if z >= b[0]-1e-6: t = (a[0]-z)/(a[0]-b[0]); q = [a[k]+(b[k]-a[k])*t for k in (1, 2, 3)]; break
            return [Vector((math.cos(math.tau*i/n)*q[0]*(1 if i % 2 else 1-q[2]), math.sin(math.tau*i/n)*q[1]*(1 if i % 2 else 1-q[2]), z)) for i in range(n)]
        z = .30; h = .92/len(cols)
        for k in cols: m.loft([at(z), at(z-h*.84), at(z-h)], lambda j, i, k=k: shade(k, .62 if j else (1.08 if (i//2) % 2 else .92)), tex="cloth", caps=(False, k == cols[-1])); z -= h
        m.lathe([(.12, .26), (.17, .30), (.16, .36), (.10, .38)], [c, shade(c, 1.2), c], 14); m.ball((0, -.135, .315), .045, d, (1, .6, 1), 1); m.cyl((0, .02, .37), .02, .02, .14, "#8a6a40", 6, base=True)
    def stash(m, c, d):
        """A spotted hanky, tied by the corners, by somebody without hands. It is full."""
        m.lathe([(.02, 0), (.20, .02), (.27, .12), (.25, .24), (.14, .33), (.05, .37)], [shade(c, .8), shade(c, .9), c, c, shade(c, 1.1), shade(c, 1.1)], 14)
        for k in range(16):
            a = k*2.4; z = .06+.016*k; r = .262 if .08 < z < .22 else .225; m.ball((math.cos(a)*r, math.sin(a)*r, z), .024, "#f4ecd8", (.6, .6, 1), 1)
        for s in (-1, 1): m.poly([(0, .36), (s*.10, .46), (s*.20, .44), (s*.09, .37)][::s], .030, shade(c, 1.15)); m.poly([(0, .36), (s*.05, .50), (s*.02, .56), (s*-.02, .42)][::s], .030, c)
        m.ball((0, 0, .37), .050, shade(c, 1.1), (1, 1, .8), 1)
        m.cyl((.20, -.17, .27), .060, .060, .014, d, 12, (60, 0, 30)); m.cyl((-.10, -.235, .30), .050, .050, .012, "#f0d060", 12, (70, 0, -20)); m.ring((.05, -.26, .28), .045, .012, d, 12, 4, (80, 10, 0)); m.ball((.05, -.27, .33), .020, "#c84a5a", sub=1)
        m.cyl((-.24, -.08, .22), .010, .014, .22, "#dfe4e8", 6, (0, -38, 0), base=True); m.ball((-.385, -.08, .405), .036, "#dfe4e8", (1, .5, 1.3), 1)
    F["stash"] = (stash, (74, 0, 20)); F["longcape"] = (longcape, (80, 0, 20))
