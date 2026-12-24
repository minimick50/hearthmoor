"""The Left Luggage: a counter with a bell on it, a steamer trunk that is somehow the same trunk everywhere, and racks of other people's cases.
Run: blender-python tools/build_props.py bank_booth,bank_chest,ll_rack,ll_trolley,ll_pile"""
import sys, os; sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
def props(P, g):
    W = "#7a5232"; D = "#5a3a26"; B = "#d8a848"; P1 = "#7c5cb4"
    def label(m, x, y, z, c="#f2e6cc", w=.10, rot=(0, 0, 0)): m.box((x, y, z), (w, .008, w*.62), c, rot); m.box((x, y-.004, z), (w*.62, .006, w*.10), "#8a3b2e", rot)
    def case(m, x, y, z, w, d, h, c, strap="#c8a070", tall=False):
        """A suitcase lying on its long side, with its handle to the front."""
        m.box((x, y, z+h/2), (w, d, h), c, tex="metal")
        for s in (-1, 1): m.box((x+s*w*.30, y, z+h/2), (w*.07, d+.02, h+.02), strap)
        m.box((x, y-d/2-.030, z+h*.58), (w*.26, .030, .035), strap); [m.box((x+s*w*.13, y-d/2-.018, z+h*.58), (.025, .040, .050), B) for s in (-1, 1)]
        for a in (-1, 1):
            for b in (-1, 1): m.box((x+a*(w/2-.02), y-d/2-.004, z+h/2+b*(h/2-.02)), (.055, .016, .055), B)
    def bag(m, x, y, z, c, s=1.0):
        """A carpet bag that has been sat on."""
        m.box((x, y, z+.13*s), (.40*s, .22*s, .26*s), c, top=.72); m.box((x, y, z+.265*s), (.30*s, .06*s, .030*s), B); m.ring((x, y, z+.28*s), .085*s, .014*s, D, 10, 4, (90, 0, 0), arc=.5)
    def hats(m, x, y, z, c, t):
        m.cyl((x, y, z), .17, .17, .19, c, 14, base=True); m.cyl((x, y, z+.17), .185, .185, .055, t, 14, base=True); m.box((x, y-.172, z+.09), (.05, .012, .17), t)
    def tag(m, x, y, z, c, r=0): m.box((x, y, z), (.075, .010, .120), c, (0, r, 0)); m.cyl((x, y-.008, z+.042), .010, .010, .012, D, 6, (90, 0, 0))
    def counter(m):
        """One length of it. Four in a row make the whole desk."""
        m.box((0, 0, .46), (.98, .52, .92), P1, tex="boards"); m.box((0, -.03, .05), (1.0, .56, .10), D); m.box((0, -.03, .95), (1.02, .66, .07), W, tex="grain"); m.box((0, -.355, .95), (1.02, .02, .035), B)
        for x in (-.33, 0, .33): m.box((x, -.265, .50), (.25, .020, .58), "#8f6fc6"); m.box((x, -.278, .50), (.19, .012, .50), "#6a4ca0")
        m.cyl((-.32, -.14, .985), .075, .085, .018, D, 12, base=True); m.lathe([(.068, 0), (.062, .030), (.036, .055), (.0, .062)], [B, B, "#f0d080"], 12, (-.32, -.14, 1.003)); m.cyl((-.32, -.14, 1.062), .010, .010, .022, B, 6, base=True)
        m.box((.05, -.10, .990), (.30, .22, .022), "#f2e6cc", (0, 0, 8)); m.box((.05, -.10, 1.003), (.012, .21, .006), "#b98a5a", (0, 0, 8)); [m.box((.05+s*.075, -.10+.045*k, 1.004), (.085, .008, .004), "#6a5a7a", (0, 0, 8)) for s in (-1, 1) for k in (-1, 0, 1)]
        case(m, .33, .08, .985, .30, .20, .20, "#8a4a34"); tag(m, .30, -.085, 1.05, "#f2e6cc", 14)
        # The rail over it, with a tag for everything that has been handed in.
        for x in (-.47, .47): m.box((x, .20, 1.45), (.055, .055, .96), D)
        m.box((0, .20, 1.93), (1.02, .09, .08), W, tex="grain"); m.box((0, .20, 1.62), (.96, .030, .030), B)
        for k, c in enumerate(("#f2e6cc", "#e88a4a", "#f2e6cc", "#7ab0a0", "#e8c860", "#f2e6cc", "#c65a86")): tag(m, -.39+.13*k, .18, 1.53-.02*(k % 2), c, (-6, 4, 9, -3, 7, -9, 2)[k])
    P["bank_booth"] = counter
    def trunk(m):
        """The same trunk, wherever it stands. It has been everywhere, and it has the labels."""
        c = "#3f5f7a"; m.box((0, 0, .30), (.92, .56, .56), c, tex="metal"); m.box((0, 0, .625), (.94, .58, .11), "#4c7090", tex="metal")
        for x in (-.44, .44): m.box((x, 0, .34), (.055, .60, .68), W)
        for x in (-.17, .17): m.box((x, 0, .34), (.050, .60, .69), W)
        for a in (-1, 1):
            for b in (-1, 1): m.box((a*.445, b*.275, .045), (.09, .09, .09), B); m.box((a*.445, b*.275, .655), (.09, .09, .09), B)
        m.box((0, -.300, .56), (.13, .030, .17), B); m.cyl((0, -.320, .535), .018, .018, .012, D, 8, (90, 0, 0)); [m.ring((a*.480, 0, .38), .085, .016, D, 10, 4, (0, 90, 0), arc=.5) for a in (-1, 1)]
        label(m, -.305, -.285, .42, "#f2e6cc", .15, (0, 12, 0)); label(m, .300, -.285, .25, "#e8c860", .15, (0, -9, 0)); m.cyl((.315, -.285, .45), .065, .065, .010, "#e88a4a", 14, (90, 0, 0)); m.cyl((-.300, -.285, .22), .055, .055, .010, "#7ab0a0", 14, (90, 0, 0)); tag(m, .12, -.325, .42, "#f2e6cc", 12)
    P["bank_chest"] = trunk
    def rack(m):
        """Two tiles wide, against a wall."""
        for x in (-.96, 0, .96): m.box((x, .06, .95), (.07, .52, 1.90), D)
        for z in (.10, .72, 1.32, 1.90): m.box((0, .06, z), (1.98, .54, .05), W, tex="grain")
        case(m, -.62, .04, .125, .56, .34, .34, "#8a4a34"); hats(m, -.18, .04, .125, "#efe2cc", P1); case(m, .36, .04, .125, .50, .34, .24, "#5a6a4a"); case(m, .40, .04, .375, .42, .30, .20, "#c98f4a"); bag(m, .77, .0, .125, "#c65a86")
        bag(m, -.72, .0, .745, "#4a8a8a", 1.05); case(m, -.27, .04, .745, .42, .34, .30, "#6a4a7a"); hats(m, .22, .04, .745, "#e8a0b0", "#6a3a4a"); hats(m, .22, .04, .975, "#cfe0d4", "#3f5f7a"); case(m, .66, .04, .745, .52, .34, .36, "#a86a3a")
        case(m, -.64, .04, 1.345, .54, .34, .26, "#3f5f7a"); case(m, -.62, .04, 1.615, .38, .28, .17, "#8a3b2e"); m.box((-.16, .04, 1.47), (.22, .24, .25), "#b98a54", tex="grain"); m.ball((.22, .02, 1.46), .12, "#e8e0d0", (1, 1, 1), 2); m.cyl((.22, .02, 1.345), .07, .07, .03, D, 8, base=True); bag(m, .55, .0, 1.345, "#e8a848", .95); m.cyl((.86, .0, 1.345), .022, .022, .52, "#3a2a40", 6, (0, 8, 0), base=True)
        for x, z, c in ((-.62, .30, "#f2e6cc"), (.36, .24, "#e8c860"), (-.27, .90, "#f2e6cc"), (.66, .93, "#e88a4a"), (-.64, 1.47, "#f2e6cc")): tag(m, x+.10, -.165, z, c, 10)
    P["ll_rack"] = rack
    def trolley(m):
        m.box((0, 0, .24), (1.15, .62, .06), W, tex="boards"); [m.cyl((x, y, .11), .11, .11, .05, "#3a3a44", 12, (90, 0, 0)) for x in (-.40, .40) for y in (-.27, .27)]
        for y in (-.27, .27): m.cyl((.56, y, .25), .018, .018, .78, B, 6, base=True)
        m.cyl((.56, 0, 1.03), .018, .018, .57, B, 6, (90, 0, 0)); case(m, -.16, 0, .27, .72, .46, .30, "#6a4a7a"); case(m, -.10, .02, .57, .56, .38, .24, "#8a4a34"); hats(m, -.14, .02, .81, "#efe2cc", "#c65a86"); bag(m, .36, .0, .27, "#4a8a8a", .85); tag(m, -.32, -.255, .44, "#f2e6cc", 12)
    P["ll_trolley"] = trolley
    def pile(m): case(m, 0, 0, 0, .74, .46, .32, "#5a6a4a"); case(m, .04, .02, .32, .58, .40, .26, "#c98f4a"); bag(m, -.02, .0, .58, "#6a4a7a", .9); tag(m, .20, -.255, .17, "#f2e6cc", 10)
    P["ll_pile"] = pile
