"""What animals like: a bird table, a hat box, a warm stove and a bath. Run: blender-python tools/packs/coax.py [name,...]"""
import sys, os, math; sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
def items(F, G):
    """The same things in the satchel, and what is left behind in them."""
    def birdtable(m, a, b):
        m.cyl((0, 0, 0), .022, .020, .30, b, 6, base=True, tex="grain"); [m.box((0, 0, .012), (.20, .030, .022), b, (0, 0, r), tex="grain") for r in (45, -45)]
        m.box((0, 0, .305), (.27, .20, .020), a, tex="grain"); [m.box((x, 0, .325), (.016, .20, .030), b, tex="grain") for x in (-.13, .13)]; [m.box((0, y, .325), (.27, .016, .030), b, tex="grain") for y in (-.095, .095)]
        for s in (-1, 1): m.box((s*.115, 0, .40), (.018, .018, .16), b, tex="grain"); m.box((s*.075, 0, .505), (.19, .25, .018), "#8a3b2e", (0, s*30, 0), tex="boards")
        for k in range(7): m.ball((-.07+.024*k, .03*math.sin(k*2.1), .322), .012, "#e8c860", (1, 1, .7), 1)
    def hatbox(m, a, b):
        m.lathe([(.0, .0), (.17, .0), (.17, .16), (.155, .16), (.155, .02), (.0, .02)], [a, a, a, "#3a2a40", "#3a2a40", "#3a2a40"], 16)
        for k in range(8): t = k*math.pi/4; m.box((math.cos(t)*.170, math.sin(t)*.170, .08), (.006, .040, .155), b, (0, 0, math.degrees(t)))
        m.lathe([(.0, .040), (.18, .040), (.182, .0), (.175, .0), (.0, .030)], [a, a, b, b, a], 16, pos=(.10, -.12, .075), rot=(62, 0, 40)); m.ring((0, 0, .160), .165, .010, b, 16, 5)
    def flowerstick(m, a, b):
        m.loft(G["tube"]([(0, 0, -.35), (.01, 0, .0), (-.01, 0, .34)], [.012, .011, .008], 6), "#6b8a4a", tex="grain"); m.ball((-.01, 0, .37), .040, "#e8a83a", (1, 1, .8), 2)
        for k in range(8): t = k*math.pi/4; m.ball((-.01+math.cos(t)*.075, 0+math.sin(t)*.022, .37+math.sin(t)*.070), .040, a if k % 2 else b, (1.0, .30, 1.0), 2)
        for s in (-1, 1): m.ball((s*.045, 0, .06+.05*s), .045, "#7aa04a", (1.2, .22, .55), 2)
    def speckled(m, a, b):
        m.lathe([(.0, .0), (.055, .012), (.082, .055), (.078, .105), (.050, .160), (.0, .185)], a, 14); r = [(.3, .06), (1.5, .11), (2.6, .05), (3.4, .12), (4.6, .07), (5.5, .13), (.9, .14), (4.0, .035)]
        for t, z in r: k = .080 if z < .11 else .062; m.ball((math.cos(t)*k, math.sin(t)*k, z), .012, b, (1, 1, 1), 1)
    def eggcup(m, a, b):
        m.lathe([(.0, .0), (.055, .0), (.050, .012), (.016, .035), (.016, .055), (.060, .090), (.072, .125), (.064, .125), (.0, .085)], [b, b, b, b, b, b, b, b, b], 14); m.lathe([(.0, .080), (.055, .095), (.066, .135), (.050, .185), (.030, .200), (.0, .200)], [a, a, a, a, "#fbfbf4", "#f2b83a"], 14)
        m.box((.115, 0, .10), (.020, .050, .006), "#c8ccd4", (0, 70, 0), tex="metal"); m.box((-.12, .02, .012), (.050, .16, .016), "#c8935a", (0, 0, 20))
    def carrot(m, a, b):
        m.loft(G["tube"]([(0, -.17, .030), (0, -.08, .036), (0, .04, .042), (0, .10, .040), (0, .115, .038)], [.006, .024, .040, .038, .012], 9), a)
        for k in range(4): m.ring((0, -.09+.045*k, .037), .022+.0055*k, .003, G["shade"](a, .72), 9, 4, (90, 0, 0))
        for x, z in ((-.035, .055), (0, .085), (.035, .060)): m.loft(G["tube"]([(0, .11, .040), (x, .19, z), (x*1.7, .26, z-.015)], [.010, .014, .004], 5), b)
    F.update(birdtable=(birdtable, (8, 0, 30)), hatbox=(hatbox, (34, 0, 18)), flowerstick=(flowerstick, G["LONG"]), speckled=(speckled, (75, 0, 20)), eggcup=(eggcup, (62, 0, 20)), carrot=(carrot, (28, 0, 48)))
if __name__ == "__main__":
    from build_beasts import *
    OAK = "#8a6238"; DARK = "#5a3f28"; IRON = "#3c3a46"; BRASS = "#d8a848"
    def new(seed=9): m = M(seed); m.jit = .006; m.smooth = 40; return m
    def table(st):
        """A bird table: a roof, a tray, and something on the tray."""
        m = new()
        if st == 2:
            m.box((-.05, .06, .05), (.80, .06, .06), OAK, (0, 0, 12), tex="grain"); m.box((.42, .15, .22), (.05, .44, .46), "#b98a54", (0, 14, 12), tex="grain"); [m.box((.34+.12*s, -.16, .05+.02*s), (.26, .34, .025), "#8a3b2e", (0, 6*s, 30+20*s), tex="boards") for s in (0, 1)]
            for k in range(9): m.ball((.18+.05*math.cos(k*2.4)*k**.5, -.30+.05*math.sin(k*2.4)*k**.5, .012), .016, "#e8c860", (1, 1, .6), 1)
            return m
        m.cyl((0, 0, 0), .040, .034, .74, OAK, 7, base=True, tex="grain"); [m.box((0, 0, .025), (.44, .06, .045), DARK, (0, 0, r), tex="grain") for r in (45, -45)]
        m.box((0, 0, .755), (.56, .44, .035), "#b98a54", tex="grain"); [m.box((s*.275, 0, .79), (.03, .44, .06), OAK, tex="grain") for s in (-1, 1)]; [m.box((0, s*.215, .79), (.56, .03, .06), OAK, tex="grain") for s in (-1, 1)]
        for s in (-1, 1): m.box((s*.24, 0, .94), (.035, .035, .34), OAK, tex="grain"); m.box((s*.165, 0, 1.17), (.40, .54, .035), "#8a3b2e", (0, s*32, 0), tex="boards")
        m.box((0, 0, 1.275), (.06, .56, .04), DARK, tex="grain")
        if st == 0:
            for k in range(14): m.ball((.17*math.cos(k*2.4)*(k/14)**.5, .13*math.sin(k*2.4)*(k/14)**.5, .785), .017, ["#e8c860", "#c89a4a"][k % 2], (1, 1, .7), 1)
            m.ball((.12, -.10, .80), .030, "#c8443a", (1, 1, .9), 2)
        else:
            m.ball((-.03, .0, .865), .085, "#b8432f", (.95, 1.15, .95), 2, tex="fur"); m.ball((-.03, -.045, .84), .062, "#f0e4cc", (1, 1, .95), 2, tex="fur"); m.ball((-.03, -.085, .945), .055, "#b8432f", (1, 1, 1), 2, tex="fur"); m.cyl((-.03, -.155, .940), .014, 0, .045, "#e8a030", 5, (90, 0, 0))
            [m.ball((-.03+s*.030, -.128, .958), .009, "#1a1418", (1, 1, 1), 1) for s in (-1, 1)]; m.box((-.03, .105, .885), (.05, .12, .018), "#7a2f22", (-18, 0, 0)); m.lathe([(.0, .0), (.024, .010), (.036, .030), (.022, .064), (.0, .074)], "#cfe0d4", 10, pos=(.14, -.06, .775), rot=(0, 62, 20))
        return m
    def box(st):
        """A hat box. Nothing small can walk past one."""
        m = new(); A = "#efe2cc"; B = "#7c5cb4"; IN = "#3a2a40"
        def drum(pos, rot): m.lathe([(.0, .0), (.33, .0), (.33, .34), (.30, .34), (.30, .03), (.0, .03)], [A, A, A, IN, IN, IN], 20, pos=pos, rot=rot)
        def lid(pos, rot): m.lathe([(.0, .085), (.345, .085), (.352, .0), (.338, .0), (.0, .070)], [A, A, B, B, A], 20, pos=pos, rot=rot)
        if st == 2:
            drum((-.10, .05, .33), (90, 0, 30)); lid((.42, -.22, .0), (0, 0, 0)); m.box((.42, -.22, .095), (.60, .05, .012), B, (0, 0, 35)); [m.box((.0+.12*k, -.42-.05*(k % 2), .012), (.12, .03, .010), "#f4ecd4", (0, 0, 50*k)) for k in range(3)]; return m
        drum((0, 0, 0), (0, 0, 0))
        for k in range(10): t = k*math.pi/5; m.box((math.cos(t)*.331, math.sin(t)*.331, .17), (.010, .070, .33), B, (0, 0, math.degrees(t)))
        if st == 0: lid((.36, -.22, .24), (66, 0, 48)); [m.box((math.cos(k*1.3)*.16, math.sin(k*1.3)*.16, .11+.02*k), (.24, .18, .006), "#f4ecd4", (14*math.cos(k), 12*math.sin(k*2), 40*k)) for k in range(5)]; return m
        lid((.02, .05, .42), (17, 6, 0)); FUR = "#a8703f"; m.ball((0, -.14, .38), .15, FUR, (1.15, .95, .72), 2, tex="fur"); m.ball((0, -.265, .385), .062, "#efdcc0", (1, .9, .8), 2, tex="fur"); m.ball((0, -.325, .400), .018, "#1a1418", (1, 1, .8), 1)
        for s in (-1, 1): m.ball((s*.075, -.255, .435), .020, "#1a1418", (1, .7, 1.1), 2); m.ball((s*.110, -.09, .475), .048, FUR, (.9, .5, 1.1), 2, tex="fur"); m.ball((s*.14, -.315, .345), .038, FUR, (.9, 1.2, .8), 2, tex="fur")
        m.loft(tube([(.20, .20, .34), (.36, .26, .30), (.45, .20, .18), (.42, .08, .10)], [.045, .052, .050, .018], 8), FUR, tex="fur"); return m
    def stove(st):
        """A little stove that nobody owns, with a rug in front of it."""
        m = new(); m.box((0, .24, .03), (.86, .66, .06), "#837f78", (0, 0, 2), tex="rock"); m.lathe([(.0, .10), (.20, .10), (.29, .22), (.30, .42), (.23, .56), (.16, .60), (.0, .60)], IRON, 14, pos=(0, .26, 0), tex="metal"); m.lathe([(.18, .585), (.20, .60), (.18, .62), (.0, .62)], BRASS, 14, pos=(0, .26, 0), tex="metal")
        for a in (45, 135, 225, 315): t = math.radians(a); m.box((math.cos(t)*.18, .26+math.sin(t)*.18, .09), (.05, .05, .10), IRON, (0, 0, a))
        m.cyl((0, .30, .60), .062, .062, .52, IRON, 9, base=True, tex="metal"); m.cyl((0, .30, 1.12), .10, .02, .07, IRON, 9, base=True, tex="metal"); m.box((0, -.035, .335), (.25, .035, .21), IRON, tex="metal")
        hot = st > 0
        for k in range(3): m.box((-.065+.065*k, -.056, .335), (.040, .012, .15), "#ffb04a" if hot else "#17131a", mat="glow" if hot else "vc")
        m.ball((.10, -.065, .335), .018, BRASS, (1, 1, 1), 1); m.box((0, -.42, .012), (.88, .52, .024), "#8a2f4a", tex="cloth"); [m.box((0, -.42, .026+.005*k), (.80-.16*k, .44-.13*k, .006), ["#e8c890", "#5a3f78", "#e8c890"][k], tex="cloth") for k in range(3)]
        m.box((.42, .10, .13), (.20, .34, .14), OAK, (0, 0, 8), tex="grain"); [m.cyl((.42+.05*(k % 2)-.02, .10, .22+.055*(k//2)), .038, .038, .32, "#a8794a", 7, (90, 0, 8)) for k in range(3)]
        if st == 2:
            F = "#8a7a6a"; m.ball((0, -.42, .13), .20, F, (1.35, .95, .72), 3, tex="fur"); m.ball((-.20, -.52, .15), .10, "#efe6d8", (1.05, .95, .85), 2, tex="fur"); m.box((-.235, -.545, .185), (.04, .14, .05), "#3a3238", (10, 0, -30)); m.ball((-.285, -.59, .135), .020, "#1a1418", (1, 1, .8), 1)
            [m.ball((-.20+s*.055, -.47-s*.02, .235), .032, F, (1, .6, 1), 2, tex="fur") for s in (-1, 1)]; m.loft(tube([(.24, -.42, .12), (.30, -.56, .09), (.16, -.64, .07), (-.02, -.65, .06)], [.070, .075, .062, .020], 8), F, tex="fur")
        return m
    def bath(st):
        """A tin bath. It has a plug, and nobody has lost it yet."""
        m = new(); T1 = "#a8aeb8"; T2 = "#6f7480"
        m.lathe([(.0, .05), (.34, .05), (.42, .20), (.47, .44), (.50, .46), (.485, .48), (.45, .46), (.40, .20), (.32, .09), (.0, .09)], [T1, T1, T1, T2, T2, T2, T1, T1, T1, T1], 20, scale=(1.30, .82, 1), tex="metal")
        for x in (-.36, .36): [m.ball((x, y, .035), .05, "#c9a23a", (1.2, 1, .75), 2, tex="metal") for y in (-.20, .20)]
        for s in (-1, 1): m.ring((s*.665, 0, .40), .075, .013, T2, 10, 5, (0, 90, 0), tex="metal")
        m.box((-.60, .34, .13), (.26, .26, .26), OAK, (0, 0, 12), tex="grain"); m.ball((-.60, .34, .285), .055, "#f0c0c8", (1.4, .9, .5), 2); m.box((.62, .36, .06), (.34, .24, .09), "#c8dce8", (0, 0, -14), tex="cloth"); m.box((.62, .36, .125), (.32, .22, .05), "#e8a8a0", (0, 0, -8), tex="cloth")
        if st: m.lathe([(.0, .372), (.40, .372), (.455, .368)], ["#9adbe4", "#7cc6d8", "#7cc6d8"], 20, scale=(1.28, .80, 1)); [m.ball((-.30+.10*k+.03*math.sin(k*3), .10*math.cos(k*2.2), .385), .040+.012*(k % 3), "#f4fbff", (1, 1, .8), 2) for k in range(4)]
        else: m.ball((.12, .04, .10), .05, "#c8803a", (1.4, .8, .12), 1); m.ball((-.16, -.06, .10), .045, "#a85a2a", (.8, 1.3, .12), 1)
        if st == 2:
            N = "#5f8a4a"; m.ball((.16, -.10, .42), .115, N, (1, 1.25, .75), 2); [m.ball((.16+s*.062, -.150, .495), .034, N, (1, 1, 1), 2) for s in (-1, 1)]; [m.ball((.16+s*.066, -.178, .500), .017, "#1a1418", (1, .7, 1), 1) for s in (-1, 1)]; m.box((.16, -.232, .410), (.11, .008, .010), "#2f4a24")
            m.loft(tube([(-.18, .16, .38), (-.34, .22, .46), (-.52, .27, .52), (-.62, .28, .40)], [.050, .048, .040, .012], 7), N); [m.ball((.16+.04*math.cos(k*2.1), -.06+.04*math.sin(k*2.1), .520+.012*k), .030, "#f4fbff", (1, 1, .8), 2) for k in range(4)]; m.ball((-.10, -.12, .42), .045, "#f2c83a", (1.2, .9, .9), 2); m.ball((-.13, -.12, .465), .028, "#f2c83a", (1, 1, 1), 2); m.box((-.165, -.12, .462), (.03, .02, .010), "#e8803a")
        return m
    def portrait(k):
        """Somebody who sat very still for it. Hangs on the wall behind, at the height of a face."""
        m = new(); G1 = ["#9a6a3a", "#b88a3a", "#e0b04a"][k]; W, H = [(.62, .74), (.74, .84), (.86, .98)][k]; Z = 1.42; Y = .42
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
        return m
    ALL = {f"f_trophy_{k+1}": lambda k=k: portrait(k) for k in range(3)}
    for n, f in (("trap_snare", table), ("trap_box", box)): ALL.update({n: lambda f=f: f(0), n+"_full": lambda f=f: f(1), n+"_down": lambda f=f: f(2)})
    for n, f in (("trap_log", stove), ("trap_net", bath)): ALL.update({n: lambda f=f: f(0), n+"_set": lambda f=f: f(1), n+"_full": lambda f=f: f(2)})
    for n, f in ALL.items():
        if len(sys.argv) > 1 and n not in sys.argv[1].split(","): continue
        reset(); m = f(); o = m.obj(n); export([o], f"{OUT}/{n}.glb"); print("MADE", n, m.tris(), "triangles", flush=True)
