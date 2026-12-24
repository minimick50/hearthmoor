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
