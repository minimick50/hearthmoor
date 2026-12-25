"""The everyday animals and monsters of Hearthmoor. Each has one idea of its own: hens wear jumpers, spiders were pincushions, shades are lampshades.
They face -Y. The parts keep the names that the game animates. Paints: "body" and "wing" are dyed by the game, "wool" and "hide" differ from one animal to the next."""
from build_beasts import *
from nature import stoneball
RND = random.Random
def hang(m, pts, length, col, mat="vc", tex="fur", spread=.045, sway=.03, seed=3):
    """Locks of hair that hang from a line of points. Each is a thin wedge."""
    R = RND(seed)
    for k, (x, y, z, nx, ny) in enumerate(pts):
        l = length*R.uniform(.75, 1.2); tx, ty = -ny, nx; w = spread*R.uniform(.8, 1.25); c = col[k % len(col)] if isinstance(col, (list, tuple)) else col
        m._add([(x-tx*w, y-ty*w, z), (x+tx*w, y+ty*w, z), (x+nx*.028, y+ny*.028, z-l*.35), (x+nx*.02+tx*R.uniform(-sway, sway), y+ny*.02+ty*R.uniform(-sway, sway), z-l)], [(0, 2, 1), (0, 3, 2), (2, 3, 1)], c, mat, tex=tex, ghost=True)
def lerp_(y, rows):
    """The value at y, between the nearest two of (y, value)."""
    for (a, u), (b, v) in zip(rows, rows[1:]):
        if y <= b: return u+(v-u)*max(0, (y-a)/(b-a))
    return rows[-1][1]
def bell(m, p, r, c="#e0b440"): m.ball(p, r, c, (1, 1, .95), 1, tex="metal"); m.box((p[0], p[1]-r*.9, p[2]-r*.35), (r*1.3, r*.3, r*.28), "#5a4418")

def rat():
    """It has the cat's collar on, with the cat's bell."""
    f = "#8f7c6c"; d = "#75645a"; p = "#e0a598"; root = empty("root"); m = M()
    trunk(m, [(-.27, -.03, .055, .06, .06), (-.20, .0, .105, .10, .10), (-.06, .035, .145, .13, .135), (.10, .045, .165, .15, .15), (.22, .01, .14, .13, .12), (.29, -.03, .05, .05, .05)], lambda k, i: "#c8b8a6" if 6 <= i <= 8 else (d if 1 <= i <= 3 else f)); bo = m.obj("body", root, (0, 0, .235))
    h = M(3); trunk(h, [(.06, -.01, .085, .09, .09), (-.03, .015, .098, .092, .085), (-.13, .0, .075, .066, .062), (-.23, -.025, .042, .036, .036), (-.275, -.032, .022, .020, .020)], lambda k, i: "#c8b8a6" if 5 <= i <= 6 else f, n=8); h.ball((0, -.285, -.028), .021, p); eyes(h, .064, -.130, .050, .017)
    for s in (-1, 1):
        h.ball((s*.085, .0, .105), .068, d, (1, .30, 1.05), 1, tex="fur"); h.ball((s*.085, -.014, .105), .050, p, (1, .22, 1.05), 1); [h.box((s*.075, -.235, -.03+.018*k), (.12, .004, .004), "#efe8dc", (0, s*(k*9), s*-14)) for k in (-1, 0, 1)]
    h.box((0, -.262, -.062), (.024, .010, .036), "#fff4dc", top=1.1)
    h.ring((0, .045, -.005), .098, .014, "#c8384a", 14, 5, (82, 0, 0), scale=(1, 1, 1)); bell(h, (0, -.012, -.112), .028); h.obj("head", bo, (0, -.245, .02))
    legs(root, ((.075, -.15), (.095, .14)), .15, .075, .030, f, foot=paw(p, "vc", p), hind=.045); t = M(5); t.loft(tube([(0, 0, 0), (0, .12, -.05), (.05, .26, -.10), (.02, .40, -.10), (-.06, .52, -.06)], [.026, .021, .016, .011, .004], 6), p, tex="scales"); t.obj("tail", bo, (0, .27, -.02)); return root
def hen():
    """The moor is cold, and somebody knits."""
    f = "#c98a52"; d = "#9a5f34"; root = empty("root"); m = M()
    trunk(m, [(-.19, .05, .06, .07, .07), (-.13, .02, .115, .115, .115), (.0, .0, .145, .13, .14), (.12, .03, .125, .11, .11), (.20, .10, .06, .07, .06)], lambda k, i: f if k != 3 else d, tex="fur"); W2 = "#f6ecd8"
    trunk(m, [(-.145, .025, .120, .120, .122), (-.085, .008, .140, .135, .140), (.0, .0, .158, .143, .152), (.085, .018, .148, .132, .136), (.125, .032, .135, .120, .122)], lambda k, i: W, "wool", tex="cloth", n=14)
    for y, z, rx, u, dn in ((-.150, .026, .126, .126, .128), (.128, .033, .141, .126, .128)): trunk(m, [(y-.013, z, rx, u, dn), (y+.013, z, rx, u, dn)], W2, tex="fur", n=14)
    for i in range(14): a = 2*math.pi*(i+.5)/14; m.box((math.cos(a)*.158, .0, math.sin(a)*.146), (.024, .030, .024), W2, (0, 45-math.degrees(a), 0), tex="cloth")
    for k, (x, r) in enumerate(((-.05, -14), (0, 0), (.05, 14), (-.025, -6), (.025, 6))): m.loft(tube([(x*.5, .17, .10), (x*1.1, .25, .20+.02*(k > 2)), (x*1.7, .29, .33+.03*(k > 2))], [(.030, .016), (.040, .012), (.010, .004)], 5), (d, "#5a3a2a", "#7a4a2c")[k % 3], tex="fur")
    bo = m.obj("body", root, (0, 0, .33)); h = M(3); h.loft(tube([(0, .05, -.06), (0, .015, .05), (0, -.015, .14), (0, -.02, .20)], [.075, .055, .052, .030], 8), f, tex="fur"); h.cyl((0, -.060, .135), .024, .002, .075, "#eeb040", 5, (96, 0, 0), base=True); eyes(h, .042, -.045, .155, .012)
    for k in range(4): h.ball((0, -.045+.030*k, .205+.012*(k in (1, 2))), .021, "#d0342c", (.55, 1, 1.3), 1)
    [h.ball((s*.014, -.070, .092), .018, "#d0342c", (.7, .7, 1.5), 1) for s in (-1, 1)]; trunk(h, [(.0, .0, .001, .001, .001)], f) if 0 else None; h.obj("head", bo, (0, -.15, .08))
    for s, x in (("R", -1), ("L", 1)):
        w = M(); w.ball((0, .05, -.01), .11, d, (.24, 1.15, .70), 1, tex="fur"); w.ball((x*.008, .12, -.02), .07, "#7a4a2c", (.24, 1.3, .6), 1, tex="fur"); w.obj("wing"+s, bo, (x*.158, .01, .03)); l = M(); l.cyl((0, 0, .04), .016, .012, -.20, "#e8a83a", 5, base=True) if 0 else l.box((0, 0, -.085), (.020, .020, .19), "#e8a83a"); [l.box((dx, -.035-.01*(dx == 0), -.180), (.014, .085, .014), "#e8a83a", (0, 0, dx*-900)) for dx in (-.026, 0, .026)]; l.box((0, .025, -.180), (.012, .04, .012), "#e8a83a"); l.obj("leg"+("0" if x < 0 else "1"), root, (x*.060, .01, .19))
    return root
def cow():
    """Hair to the knees and horns as wide as a gate. She cannot see you. She knows."""
    c = W; root = empty("root"); m = M()
    trunk(m, [(-.72, .08, .12, .14, .18), (-.60, .06, .24, .24, .30), (-.34, .03, .31, .29, .36), (.02, .0, .33, .28, .38), (.34, .01, .32, .28, .36), (.58, .03, .27, .25, .28), (.72, .04, .10, .12, .14)], lambda k, i: W if (i+k) % 3 else "#ececec", "hide"); P = []
    for sgn in (-1, 1):
        for row, (rz, off) in enumerate(((-.02, .335), (-.16, .325), (-.27, .27))):
            for k in range(8): y = -.52+.150*k+.05*(row % 2); w = lerp_(y, ((-.72, .12), (-.60, .24), (-.34, .31), (.02, .33), (.34, .32), (.58, .27), (.72, .10))); P.append((sgn*w*(1.01 if row == 0 else (.98 if row == 1 else .84)), y, rz+.05, sgn, .15))
    hang(m, P, .26, [W, G, "#ececec"], "hide", spread=.085); hang(m, [(x, -.64, .02-abs(x)*.5, x*1.5, -1) for x in (-.20, -.10, 0, .10, .20)]+[(x, -.60, -.14, x*1.5, -1) for x in (-.14, -.05, .05, .14)], .30, [W, G], "hide", spread=.075)
    m.ball((0, .42, -.37), .12, "#e6a79a", (1, 1.1, .7), 1, tex="flat"); bo = m.obj("body", root, (0, 0, .86))
    h = M(3); trunk(h, [(.12, -.04, .14, .17, .22), (-.06, .04, .14, .15, .17), (-.20, .05, .13, .125, .13), (-.34, .0, .11, .10, .11)], lambda k, i: W, "hide", n=9); trunk(h, [(-.33, -.005, .105, .095, .105), (-.44, -.03, .100, .085, .092), (-.485, -.03, .075, .062, .070)], "#e8b4a4", tex="flat", n=9); [h.ball((s*.040, -.488, -.012), .015, "#7a4038") for s in (-1, 1)]
    hang(h, [(x, -.17-.03*(j == 1), .20-.10*abs(x)-.02*j, x*2, -1) for j in range(2) for x in (-.12, -.075, -.025, .025, .075, .12)], .24, [W, G, "#f2f2f2"], "hide", spread=.045, seed=5); h.ball((0, -.08, .17), .085, W, (1.3, 1, .6), 1, mat="hide", tex="fur")
    for s in (-1, 1): h.loft(tube(bend([(s*.09, -.06, .17), (s*.26, -.08, .18), (s*.42, -.12, .24), (s*.50, -.14, .38), (s*.52, -.12, .47)]), ease([.044, .040, .032, .020, .003]), 8), lambda k, i: "#5a4a3a" if k > 9 else ("#d8c8a0" if k < 3 else "#e8dcc0"), tex="flat"); hang(h, [(s*(.15+.045*k), -.02, .10-.012*k, .1*s, -1) for k in range(4)], .13, [W, G], "hide", spread=.035); h.ball((s*.21, -.01, .10), .055, G, (2.0, .45, .7), 1, mat="hide", tex="fur")
    h.obj("head", bo, (0, -.68, .20))
    legs(root, ((.18, -.46), (.19, .48)), .58, .28, .078, W, "hide"); t = M(4); t.loft(tube([(0, 0, 0), (0, .09, -.10), (0, .11, -.34), (0, .11, -.50)], [.030, .024, .018, .012], 5), G, "hide", tex="fur"); t.ball((0, .11, -.60), .055, W, (1, 1, 2.0), mat="hide", tex="fur"); t.obj("tail", bo, (0, .71, .12)); return root
def spider(red="#b8342e", dark="#8a2420", leaf="#4a7a3c", steel="#aab0ba"):
    """It was a pincushion. Its legs are darning needles."""
    st = dye(steel, "metal"); root = empty("root"); m = M(); m.ao = .4; seg = 12; prof = [(-.26, .10), (-.21, .24), (-.08, .345), (.06, .355), (.18, .27), (.235, .12), (.225, .02)]
    m.loft([[Vector((math.cos(2*math.pi*(i+.5)/(seg*2))*r*(1.0 if (i//1) % 4 in (1, 2) else .93), .33+math.sin(2*math.pi*(i+.5)/(seg*2))*r*1.08*(1.0 if (i//1) % 4 in (1, 2) else .93), .10+z)) for i in range(seg*2)] for z, r in prof], lambda k, i: red if i % 4 in (0, 1, 2) else dark, tex="cloth")
    for k in range(6): a = math.tau*k/6; m.loft(tube([(0, .33, .335), (math.cos(a)*.10, .33+math.sin(a)*.10, .335), (math.cos(a+.1)*.20, .33+math.sin(a+.1)*.20, .275)], [(.030, .012), (.040, .010), (.006, .004)], 5), leaf, tex="cloth")
    m.cyl((0, .33, .33), .022, .014, .07, shade(leaf, .8), 6, base=True)
    for k, (a, e, c) in enumerate(((.5, .9, "#f2d23a"), (1.6, .7, "#4a8ad0"), (2.5, 1.0, "#f4f0e6"), (3.5, .5, "#e06a9a"), (4.4, .95, "#5ab06a"), (5.5, .6, "#f4f0e6"), (.1, .35, "#4a8ad0"), (2.9, .3, "#f2d23a"))):
        dx, dy, dz = math.cos(a)*math.cos(e), math.sin(a)*math.cos(e), math.sin(e); p0 = Vector((dx*.30, .33+dy*.33, .12+dz*.20)); p1 = p0+Vector((dx, dy, dz))*.15; m.loft(tube([p0, p1], [.006, .006], 4), st); m.ball(tuple(p1), .024, c, sub=1)
    m.ball((0, -.09, .02), .20, "#3c3038", (1, 1, .80), 2, .02, tex="fur"); m.ring((0, .06, .05), .15, .022, "#e8dcc0", 14, 5, (74, 0, 0), tex="cloth"); bo = m.obj("body", root, (0, 0, .40))
    h = M(3); h.ball((0, -.05, .0), .13, "#3c3038", (1.05, 1, .95), 2, .02, tex="fur"); [h.ball((x, -.155+.02*abs(x)*8, z), r, "#f4e06a", mat="glow", sub=1) for x, z, r in ((-.05, .035, .028), (.05, .035, .028), (-.092, .062, .017), (.092, .062, .017), (-.030, .090, .014), (.030, .090, .014))]; [h.ball((x, -.180+.02*abs(x)*8, .035), .012, "#1a1410") for x in (-.05, .05)]
    [h.loft(tube([(x*.05, -.13, -.05), (x*.055, -.17, -.10), (x*.030, -.165, -.16)], [.022, .015, .002], 5), st) for x in (-1, 1)]; h.obj("head", bo, (0, -.25, .02))
    for i in range(8):
        s = -1 if i < 4 else 1; k = i % 4; a = math.radians(-50+k*33); m = M(i); m.loft(tube([(0, 0, -.02), (s*.20, 0, .20), (s*.40, 0, .32)], [.020, .017, .015], 5), st); m.loft(tube([(s*.385, 0, .325), (s*.52, 0, .10), (s*.66, 0, -.40)], [.016, .013, .002], 5), st); m.ball((s*.395, 0, .325), .034, (red, "#4a8ad0", "#f2d23a", "#e8dcc0")[k], (1, 1.2, 1), 1, tex="cloth"); o = m.obj(f"leg{i}", root, (s*.13, -.12+k*.06, .40)); o.rotation_euler = (0, 0, s*a)
    return root
def shade_lamp():
    """It was over the piano for years. It wants to be over the piano."""
    P = "#e8c88a"; Q = "#c89a5a"; BR = dye("#b8903a", "metal"); S1 = "#5a5470"; S2 = "#3c3850"; root = empty("root"); m = M(); m.ao = .2
    hips = m.loft([[Vector((math.cos(math.tau*i/10)*r+dx, math.sin(math.tau*i/10)*r+dy, z)) for i in range(10)] for z, r, dx, dy in ((-.86, .012, .06, .10), (-.70, .07, -.04, .08), (-.48, .13, .05, .03), (-.22, .17, -.02, .0), (.02, .15, .0, .0), (.14, .09, 0, 0))], [S2, S2, S1, S1, "#6f688a"], tex="cloth").obj("hips", root, (0, 0, 1.0))
    t = M(); t.ao = .2; t.lathe([(.10, .0), (.17, .10), (.21, .26), (.15, .40), (.06, .46)], [S1, "#6f688a", "#6f688a", S1], 10, tex="cloth"); t.cyl((0, 0, .44), .026, .022, .16, BR, 8, base=True); t.lathe([(.05, .44), (.075, .47), (.05, .50)], BR, 10); t.ball((0, -.17, .30), .040, BR, (1, .5, 1), 1); to = t.obj("torso", hips, (0, 0, .05)); h = M(); h.ao = .15
    n = 24; ring = lambda z, r, k: [Vector((math.cos(math.tau*i/n)*r*(k if i % 2 else 1), math.sin(math.tau*i/n)*r*(k if i % 2 else 1), z)) for i in range(n)]
    h.loft([ring(.0, .34, .955), ring(.10, .30, .955), ring(.26, .20, .955), ring(.36, .135, .97)], lambda k, i: (P, Q)[i % 2] if k else ("#f2dca0", "#d8ac68")[i % 2], tex="cloth", caps=(False, True)); h.loft([ring(.36, .130, 1), ring(.0, .325, 1)], "#ffd27a", mat="glow", caps=(False, False)); h.loft([ring(-.012, .345, 1), ring(.022, .335, 1)], "#8a3a4a", tex="cloth", caps=(False, False)); h.loft([ring(.345, .145, 1), ring(.372, .138, 1)], "#8a3a4a", tex="cloth", caps=(False, False)); h.ball((0, 0, .395), .030, BR, sub=1)
    for i in range(n): a = math.tau*i/n; h.box((math.cos(a)*.338, math.sin(a)*.338, -.050), (.012, .012, .070), "#a8485a"); (h.ball((math.cos(a)*.338, math.sin(a)*.338, -.092), .014, "#e8c88a", sub=0) if i % 2 == 0 else None)
    h.ball((0, 0, .06), .150, "#231f30", (1, 1, .95), 2)
    def on(a, z): r = lerp_(z, ((.0, .343), (.10, .303), (.26, .203), (.36, .138))); return (math.sin(a)*r, -math.cos(a)*r, z)
    for s in (-1, 1): e = [on(s*.30+math.cos(q)*.20, .165+math.sin(q)*.062) for q in [math.tau*k/8 for k in range(8)]]; h._add([(x*1.012, y*1.012, z) for x, y, z in e], [tuple(range(8))], "#4a2430"); e = [on(s*.27+math.cos(q)*.085, .150+math.sin(q)*.030) for q in [math.tau*k/6 for k in range(6)]]; h._add([(x*1.03, y*1.03, z) for x, y, z in e], [tuple(range(6))], "#b8fff2", "glow")
    e = [on(math.cos(q)*.13, .055+math.sin(q)*.040) for q in [math.tau*k/8 for k in range(8)]]; h._add([(x*1.012, y*1.012, z) for x, y, z in e], [tuple(range(8))], "#4a2430"); h.obj("head", to, (0, 0, .62))
    for k, x in (("R", -1), ("L", 1)):
        a = M(); a.ao = .2; a.loft(tube([(0, 0, .02), (x*.05, 0, -.14), (x*.06, -.02, -.30)], [.055, .062, .058], 7), S1, tex="cloth"); arm = a.obj("arm"+k, to, (x*.19, 0, .33)); f = M(); f.ao = .2; f.loft(tube([(0, 0, .02), (x*.01, -.01, -.15), (x*.02, -.03, -.30)], [.058, .072, .085], 7), "#6f688a", tex="cloth", caps=(True, True)); [f.loft(tube([(x*.02+dx, -.03, -.29), (x*.02+dx*1.5, -.06, -.40), (x*.02+dx*1.3, -.11, -.46)], [.020, .015, .003], 5), S2) for dx in (-.04, 0, .04)]; fo = f.obj("fore"+k, arm, (x*.06, -.02, -.29)); empty("hand"+k, fo, (0, 0, -.34))
    return root
def owed():
    """A debt that nobody paid. It is all receipts, with a spike through them."""
    P = ["#efe6cc", "#e2d6b4", "#f6f0de", "#d8caa4"]; root = empty("root"); R = RND(9); ink = "#5a4a5a"
    def slips(m, z0, z1, r0, r1, n, seed):
        q = RND(seed)
        for k in range(n):
            t = q.random(); z = z0+(z1-z0)*t; r = r0+(r1-r0)*t; a = q.uniform(0, math.tau); w = q.uniform(.05, .085); l = q.uniform(.12, .22); c, s = math.cos(a), math.sin(a); tx, ty = -s, c; o = q.uniform(.0, .05); p = [(c*r-tx*w, s*r-ty*w, z), (c*r+tx*w, s*r+ty*w, z), (c*(r+o)+tx*w, s*(r+o)+ty*w, z-l), (c*(r+o)-tx*w, s*(r+o)-ty*w, z-l)]; m._add(p, [(0, 3, 2, 1)], P[k % 4], tex="flat"); m._add([(x_-c*.004, y_-s*.004, z_) for x_, y_, z_ in p], [(0, 1, 2, 3)], P[(k+1) % 4], tex="flat")
            for j in range(2): zz = z-l*(.3+.3*j); m._add([(c*(r+o*.5+.006)-tx*w*.7, s*(r+o*.5+.006)-ty*w*.7, zz), (c*(r+o*.5+.006)+tx*w*(.7-.5*j), s*(r+o*.5+.006)+ty*w*(.7-.5*j), zz), (c*(r+o*.5+.006)+tx*w*(.7-.5*j), s*(r+o*.5+.006)+ty*w*(.7-.5*j), zz-.012), (c*(r+o*.5+.006)-tx*w*.7, s*(r+o*.5+.006)-ty*w*.7, zz-.012)], [(0, 3, 2, 1)], ink if k % 5 else "#b8302c")
    m = M(); m.ao = .3; m.lathe([(.02, -.82), (.16, -.45), (.20, .0), (.17, .14)], ["#b8a884", "#cabb96", "#cabb96"], 9); slips(m, -.45, .16, .14, .21, 30, 2); hips = m.obj("hips", root, (0, 0, 1.0)); t = M(); t.ao = .3; t.lathe([(.17, .0), (.24, .26), (.20, .46), (.08, .56)], "#cabb96", 9); slips(t, .10, .54, .21, .20, 30, 4); to = t.obj("torso", hips, (0, 0, .05))
    h = M(); h.ao = .3; h.ball((0, .02, .15), .17, "#cabb96", (1, 1, 1.1), 1); slips(h, .06, .34, .175, .10, 18, 6); h.box((0, -.17, .15), (.20, .04, .12), "#1c161e"); [h.ball((x, -.195, .155), .030, "#ff6a4a", sub=1, mat="glow") for x in (-.055, .055)]; h.cyl((0, .02, .30), .012, .002, .34, dye("#8a8f98", "metal"), 5, base=True); h.obj("head", to, (0, 0, .54))
    for k, x in (("R", -1), ("L", 1)): a = M(); a.ao = .3; a.loft(tube([(0, 0, .03), (x*.04, 0, -.28)], [.07, .06], 7), "#cabb96"); arm = a.obj("arm"+k, to, (x*.24, 0, .40)); f = M(); f.ao = .3; f.loft(tube([(0, 0, 0), (0, -.02, -.30)], [.06, .075], 7), "#cabb96"); [f._add([(dx-.05, dy, -.02-.09*j), (dx+.05, dy, -.02-.09*j), (dx+.055, dy*1.25, -.18-.09*j), (dx-.055, dy*1.25, -.18-.09*j)], [(0, 1, 2, 3), (3, 2, 1, 0)], P[(j+(dy > 0)) % 4]) for j in range(3) for dx, dy in ((0, -.075), (0, .07))]; [f.box((dx, -.04, -.40), (.018, .018, .16), "#2a2430", (10, 0, 0), top=2.0) for dx in (-.035, 0, .035)]; fo = f.obj("fore"+k, arm, (x*.04, 0, -.28)); empty("hand"+k, fo, (0, 0, -.34))
    return root
def hexes(m, pts, col, h0=0, tex="rock"):
    """Six-sided columns: (x, y, bottom, top, radius)."""
    for k, (x, y, a, b, r) in enumerate(pts): c = col[k % len(col)]; m.loft([[Vector((x+math.cos(math.radians(60*i+30))*r*q, y+math.sin(math.radians(60*i+30))*r*q, z)) for i in range(6)] for z, q in ((a, 1), (b-.02, 1), (b, .90))], [c, shade(c, 1.25)], tex=tex)
def golem():
    """Basalt grows in columns. This lot grew round a kitchen range, and lit it."""
    C = [dye(c, "rock") for c in ("#5c5964", "#6a6772", "#504e5a", "#747080")]; I = dye("#33313a", "metal"); BR = dye("#c89a3a", "metal"); F = "#ff8a2a"; root = empty("root")
    def ring(n, r, z0, z1, q, sy=.8, var=.12, seed=1): R = RND(seed); return [(math.cos(math.tau*(i+.5)/n)*r, math.sin(math.tau*(i+.5)/n)*r*sy, z0-R.uniform(0, var*.6), z1+R.uniform(-var, var), q) for i in range(n)]
    m = M(); m.smooth = 20; hexes(m, ring(7, .24, -.24, .16, .15, .85, .06, 2)+[(0, 0, -.2, .14, .17)], C); hips = m.obj("hips", root, (0, 0, .92)); t = M(); t.smooth = 20; t.aod = .4
    hexes(t, [p for p in ring(10, .42, -.02, .86, .165, .72, .16, 5) if not (abs(p[0]) < .30 and p[1] < 0)]+[(0, .05, 0, .94, .20), (.30, .06, .1, 1.04, .15), (-.28, .08, .1, 1.10, .15), (-.34, -.16, .0, .30, .13), (.34, -.16, .0, .26, .13)], C)
    t.box((0, -.30, .42), (.62, .16, .66), I, tex="metal"); t.box((0, -.392, .42), (.52, .03, .56), shade(I, 1.3), tex="metal"); t.box((0, -.396, .47), (.36, .03, .30), F, mat="glow"); [t.box((x, -.415, .47), (.024, .02, .32), I) for x in (-.12, -.04, .04, .12)]; t.box((0, -.415, .63), (.40, .024, .03), I); t.box((0, -.415, .31), (.40, .024, .03), I); t.ball((.20, -.430, .47), .030, BR); [t.ball((x, -.425, .22), .026, BR) for x in (-.16, -.05, .06, .17)]
    t.cyl((.16, .16, .90), .085, .075, .44, I, 9, base=True, tex="metal"); t.lathe([(.075, 0), (.115, .02), (.115, .06), (.09, .08)], I, 9, pos=(.16, .16, 1.30)); t.ball((.16, .16, 1.38), .055, F, mat="glow"); to = t.obj("torso", hips, (0, 0, .14))
    h = M(); h.smooth = 20; hexes(h, [(0, .02, -.10, .30, .19), (.15, .04, -.06, .24, .12), (-.15, .04, -.06, .34, .12), (.07, -.10, -.08, .20, .12), (-.07, -.10, -.08, .22, .12)], C); [h.box((x*.075, -.205, .10), (.085, .04, .040), "#ffd23a", (0, x*16, 0), mat="glow") for x in (-1, 1)]; h.box((0, -.215, .0), (.15, .03, .022), F, mat="glow"); h.obj("head", to, (-.04, -.14, 1.00))
    for k, x in (("R", -1), ("L", 1)):
        a = M(); a.smooth = 20; hexes(a, [(x*.04, 0, -.36, .20, .15), (x*.18, .02, -.26, .28, .12), (x*.06, .13, -.28, .12, .11)], C); a.ball((x*.06, 0, -.42), .11, F, mat="glow"); arm = a.obj("arm"+k, to, (x*.60, 0, .70)); f = M(); f.smooth = 20; hexes(f, [(0, 0, -.62, -.04, .17), (x*.15, .02, -.54, -.12, .12), (-x*.12, -.10, -.56, -.10, .12), (0, .15, -.50, -.08, .12), (x*.05, -.16, -.68, -.22, .11)], C); fo = f.obj("fore"+k, arm, (x*.06, 0, -.44)); empty("hand"+k, fo, (0, 0, -.5))
        l = M(); l.smooth = 20; hexes(l, [(0, 0, -.40, .04, .16), (x*.10, .04, -.34, .02, .11)], C); l.ball((0, 0, -.40), .10, F, mat="glow"); leg = l.obj("leg"+k, hips, (x*.24, 0, -.12)); s = M(); s.smooth = 20; hexes(s, [(0, 0, -.40, -.02, .17), (0, -.16, -.40, -.20, .13), (x*.12, .02, -.40, -.08, .11)], C); s.obj("shin"+k, leg, (0, 0, -.40))
    return root
def auditor():
    """A safe with legs. The arms are money. None of it is yours."""
    I = dye("#4a5560", "metal"); I2 = dye("#5f6c78", "metal"); BR = dye("#d8a83a", "metal"); CO = [dye("#d8a83a", "metal"), dye("#b8862a", "metal"), dye("#e6be5a", "metal")]; root = empty("root")
    def coins(m, x, y, z0, z1, r, seed=1):
        R = RND(seed); n = max(2, int(abs(z1-z0)/.055))
        for k in range(n): m.cyl((x+R.uniform(-.018, .018), y+R.uniform(-.018, .018), z0+(z1-z0)*k/n), r, r, (z1-z0)/n*.86, CO[k % 3], 10, base=True, tex="metal")
    m = M(); m.box((0, 0, .02), (.62, .44, .16), I); [m.box((x, 0, -.08), (.16, .30, .10), I2) for x in (-.22, .22)]; hips = m.obj("hips", root, (0, 0, .92)); t = M(); t.box((0, 0, .46), (.98, .64, .92), I); t.box((0, -.325, .46), (.84, .03, .78), I2); t.box((0, -.342, .46), (.74, .02, .68), I)
    [t.box((x, .0, z), (.12, .68, .12), BR) for x in (-.46, .46) for z in (.04, .88)]; t.lathe([(.0, .05), (.15, .05), (.17, .0)], BR, 16, pos=(-.12, -.35, .52), rot=(90, 0, 0)); t.cyl((-.12, -.40, .52), .060, .050, .06, I2, 10, (90, 0, 0)); [t.box((-.12+math.cos(math.tau*k/12)*.135, -.402, .52+math.sin(math.tau*k/12)*.135), (.010, .008, .026), "#2a2018", (0, 90-math.degrees(math.tau*k/12), 0)) for k in range(12)]
    t.cyl((.22, -.38, .52), .028, .028, .09, BR, 8, (90, 0, 0)); [t.box((.22, -.425, .52), (.20, .03, .030), BR, (0, a, 0)) for a in (0, 60, 120)]; t.box((0, -.355, .20), (.30, .012, .10), "#efe6cc"); [t.box((0, -.363, .22-.028*k), (.24, .004, .008), "#3a3040") for k in range(3)]; to = t.obj("torso", hips, (0, 0, .10))
    h = M(); h.lathe([(.16, -.02), (.21, .06), (.22, .22), (.17, .32), (.02, .36)], [I2, I2, I, I], 12); h.box((0, -.205, .15), (.32, .05, .060), "#141018"); [h.ball((x, -.225, .15), .030, "#9fffb0", mat="glow") for x in (-.075, .075)]; h.loft([[Vector((math.cos(math.radians(a))*r, -.04-math.sin(math.radians(a))*r*1.25, z)) for a in range(0, 181, 20)] for r, z in ((.215, .235), (.310, .205))], "#3f9a5a", closed=False); h.loft([[Vector((math.cos(math.radians(a))*r, -.04-math.sin(math.radians(a))*r*1.25, z-.006)) for a in range(180, -1, -20)] for r, z in ((.215, .235), (.310, .205))], "#2a6a3e", closed=False); h.cyl((.19, -.08, .22), .012, .010, .30, "#e8c04a", 5, (24, 20, 0)); h.box((0, -.21, .045), (.18, .02, .018), "#141018"); h.obj("head", to, (0, -.04, .94))
    for k, x in (("R", -1), ("L", 1)):
        a = M(k == "R" and 3 or 4); a.ball((x*.02, 0, .02), .17, I2, tex="metal"); coins(a, x*.04, 0, -.10, -.44, .125, 3); arm = a.obj("arm"+k, to, (x*.60, 0, .70)); f = M(5); coins(f, 0, 0, -.02, -.44, .150, 6); f.box((0, -.02, -.54), (.30, .26, .20), I); [f.box((dx, -.15, -.58), (.07, .10, .10), I2) for dx in (-.10, 0, .10)]; fo = f.obj("fore"+k, arm, (x*.05, 0, -.46)); empty("hand"+k, fo, (0, 0, -.5))
        l = M(6); coins(l, 0, 0, .0, -.40, .145, 8); leg = l.obj("leg"+k, hips, (x*.22, 0, -.12)); s = M(7); coins(s, 0, 0, -.02, -.26, .155, 9); s.box((0, -.06, -.33), (.32, .46, .13), I); s.obj("shin"+k, leg, (0, 0, -.40))
    return root
def waxman():
    """The end of every candle in Tallowgate, walking."""
    X = "#ecdfb4"; Y = "#d8c48c"; root = empty("root")
    def drip(m, pts, seed): R = RND(seed); [m.loft(tube([(x, y, z), (x*1.03, y*1.03, z-l*.6), (x*1.03, y*1.03, z-l)], [.030, .024, .030], 6), Y) or m.ball((x*1.03, y*1.03, z-l), .034, Y, sub=1) for x, y, z, l in pts]
    m = M(); m.lathe([(.36, -.30), (.38, -.10), (.33, .10), (.30, .18)], [Y, X, X], 14); hips = m.obj("hips", root, (0, 0, .94)); t = M(); t.lathe([(.34, .0), (.46, .26), (.52, .56), (.44, .82), (.22, .96), (.10, .98)], [Y, X, X, X, "#f6ecc8"], 16); drip(t, [(math.cos(a)*r, math.sin(a)*r, z, l) for a, r, z, l in ((-1.2, .49, .66, .30), (-1.9, .50, .70, .22), (-.6, .50, .62, .20), (.5, .50, .66, .30), (1.6, .50, .70, .24), (2.6, .49, .64, .32), (-2.6, .49, .60, .18))], 2)
    [(t.cyl((x, y, z), .055, .050, h_, c, 8, base=True), t.cyl((x, y, z+h_), .008, .006, .04, "#2a2018", 4, base=True), t.box((x, y, z+h_+.065), (.034, .034, .075), "#ffb040", (0, 0, 45), top=.1, mat="glow")) for x, y, z, h_, c in ((.32, .06, .76, .26, "#c85a4a"), (-.30, .10, .80, .20, "#5a8ab0"), (-.40, -.04, .66, .26, "#e8d8a0"), (.12, .26, .84, .22, "#7a9a5a"))]; to = t.obj("torso", hips, (0, 0, .10))
    h = M(); h.lathe([(.20, -.06), (.25, .06), (.23, .26), (.17, .36), (.13, .34)], [Y, X, X, "#f6ecc8"], 14); drip(h, [(math.cos(a)*.235, math.sin(a)*.235, .24, l) for a, l in ((-.7, .16), (-2.3, .20), (.6, .14), (2.0, .20))], 4); [h.ball((x, -.215, .15), .042, "#3a2a18", (1, .6, 1.2), 1) for x in (-.085, .085)]; [h.ball((x, -.240, .15), .018, "#ffc24a", mat="glow") for x in (-.085, .085)]; h.ball((0, -.225, .035), .050, "#3a2a18", (1.2, .5, .6), 1); h.cyl((0, 0, .34), .014, .010, .09, "#2a2018", 5, base=True); h.box((0, 0, .50), (.085, .085, .20), "#ffb040", (0, 0, 45), top=.08, mat="glow"); h.obj("head", to, (0, -.04, .96))
    for k, x in (("R", -1), ("L", 1)):
        a = M(); a.loft(tube([(0, 0, .06), (x*.08, 0, -.16), (x*.08, 0, -.44)], [.17, .15, .13], 10), X); arm = a.obj("arm"+k, to, (x*.52, 0, .68)); f = M(); f.loft(tube([(0, 0, .02), (0, -.02, -.26), (0, -.04, -.50)], [.13, .17, .19], 10), [X, Y]); f.ball((0, -.05, -.56), .19, X, (1, 1, .75), 1); drip(f, [(.12, -.13, -.60, .12), (-.10, -.14, -.60, .16), (.0, .10, -.58, .10)], 7); fo = f.obj("fore"+k, arm, (x*.07, 0, -.44)); empty("hand"+k, fo, (0, 0, -.5))
        l = M(); l.loft(tube([(0, 0, .04), (0, 0, -.40)], [.17, .15], 10), Y); leg = l.obj("leg"+k, hips, (x*.22, 0, -.16)); s = M(); s.loft(tube([(0, 0, .02), (0, 0, -.22), (0, -.03, -.36)], [.15, .17, .26], 10), [X, Y]); s.obj("shin"+k, leg, (0, 0, -.40))
    return root
def drake(cold=False):
    """Ember drakes grew up round chimneys. The wings are bellows, and that is how they keep the fire in.
    Ridge drakes sat on the roofs instead, and are mostly slate."""
    c = dye("#7a3428" if not cold else "#6f8ea4", "scales"); d = dye("#d8a45a" if not cold else "#dfe8ee", "scales"); dk = shade(c, .60); T = "#b8623c"; F = "#ff8a2a" if not cold else "#9fe8ff"; SL = [dye(q, "slate") for q in ("#5a6f84", "#4e6276", "#66809a")]; I = dye("#33313a", "metal")
    root = empty("root"); m = M(); belly = lambda k, i: d if 6 <= i <= 8 else (shade(c, 1.12) if 1 <= i <= 3 else c)
    trunk(m, [(-.92, .14, .18, .19, .22), (-.74, .06, .36, .30, .36), (-.36, .0, .50, .36, .44), (.10, -.02, .52, .36, .44), (.54, .0, .42, .32, .36), (.86, .04, .27, .23, .25), (1.02, .06, .16, .15, .15)], belly, tex="scales")
    if not cold:
        for k, (y, z, h_, r) in enumerate(((-.56, .28, .40, .100), (-.22, .33, .54, .115), (.14, .32, .46, .110), (.48, .28, .34, .095), (.78, .22, .24, .075))):
            m.cyl((0, y, z), r*1.05, r*.86, h_*.72, [T, "#a8543a", "#c87048"][k % 3], 9, base=True); m.lathe([(r*.86, 0), (r*1.22, .02), (r*1.22, .07), (r*.95, .09), (r*.80, .09)], shade(T, 1.1), 9, pos=(0, y, z+h_*.70)); m.ball((0, y, z+h_*.70+.075), r*.78, F, (1, 1, .55), 1, mat="glow"); m.ring((0, y, z+.05), r*1.12, .022, dk, 9, 4)
    else:
        for r_ in range(9):
            y = -.70+.18*r_; half = .40-.055*abs(r_-3.4); top = .335-.018*abs(r_-3.2)
            rx, up = lerp_(y, ((-.74, .36), (-.36, .50), (.10, .52), (.54, .42), (.86, .27))), lerp_(y, ((-.74, .30), (-.36, .36), (.10, .36), (.54, .32), (.86, .23))); top = up+.02; [m.box((math.sin(a)*rx*1.02, y, math.cos(a)*up*1.05+.01), (rx*.42, .235, .034), SL[(r_*3+j) % 3], (-9, math.degrees(a)*.92, 0), tex="slate") for j, a in [(j, j*.36) for j in range(-4, 5)]]
            m.cyl((0, y-.09, top+.035), .060, .054, .19, SL[r_ % 3], 6, (-90, 0, 0), base=True)
        [m.cyl((x, y, -.02-.10*(abs(x) < .4)), .030, .002, -.24, "#cfeefa", 5, base=True) if 0 else m.loft(tube([(x, y, -.05), (x, y, -.30)], [.032, .002], 5), "#cfeefa") for x in (-.46, .46) for y in (-.36, -.10, .16)]
    bo = m.obj("body", root, (0, 0, .80)); h = M(3); P = [(0, .14, -.10), (0, -.16, .02), (0, -.38, .14), (0, -.58, .30), (0, -.76, .44)]; h.loft(tube(P, [(.23, .25), (.21, .22), (.180, .190), (.160, .170), (.165, .150)], 10, side=(1, 0, 0)), lambda k, i: d if 2 <= (i % 10) <= 3 else c, tex="scales")
    from_ = len(h.v)
    trunk(h, [(-.42, .70, .17, .14, .14), (-.58, .75, .215, .15, .15), (-.74, .72, .205, .13, .13), (-.92, .66, .185, .10, .10), (-1.10, .63, .185, .085, .085), (-1.18, .62, .140, .055, .06)], lambda k, i: shade(c, 1.12) if 1 <= i <= 2 else c, tex="scales", n=9); eyes(h, .178, -.745, .800, .034, "#1a1410", "#ffd83a" if not cold else "#8ff0ff"); [h.box((s*.150, -.74, .845), (.09, .22, .04), dk, (0, s*18, 0)) for s in (-1, 1)]
    for s in (-1, 1):
        if not cold: h.lathe([(.066, 0), (.066, .10), (.058, .15), (.084, .165), (.084, .205), (.060, .215)], [T, T, "#a8543a", T, T], 8, pos=(s*.120, -.44, .80), rot=(-24, s*20, 0)); h.ball((s*.195, -.355, .985), .050, F, sub=1, mat="glow"); h.lathe([(.032, 0), (.044, .05), (.040, .055)], I, 8, pos=(s*.075, -1.10, .690), rot=(20, 0, 0)); h.ball((s*.075, -1.115, .735), .026, F, sub=1, mat="glow")
        else: h.loft(tube([(s*.10, -.52, .84), (s*.19, -.36, .96), (s*.24, -.16, 1.02), (s*.22, .02, 1.14)], [.050, .040, .026, .003], 6), ["#8fa8b8", "#bcd4e0", "#e6f4fa"], tex="flat"); h.ball((s*.075, -1.165, .665), .020, "#2a3a48")
        [h.cyl((s*.150, y, .60), .015, 0, .070, "#f4efe0", 4, (180, 0, 0), base=True) for y in (-1.10, -1.00, -.90, -.80)]
    k0 = len(h.v)
    if not cold: h.ring((0, -.26, .07), .225, .030, I, 12, 5, (62, 0, 0), tex="metal"); h.ring((0, -.52, .25), .195, .026, I, 12, 5, (50, 0, 0), tex="metal")
    else: [h.cyl((0, .02-.17*k, .20+.115*k), .050, .046, .18, SL[k % 3], 6, (-62, 0, 0), base=True) for k in range(4)]
    keep_ = range(k0, len(h.v))
    for i in range(from_, len(h.v)): h.v[i] = (h.v[i][0], h.v[i][1]-.20, h.v[i][2]-.22) if i not in keep_ else h.v[i]
    hd = h.obj("head", bo, (0, -.82, .10)); j = M(4); trunk(j, [(.04, 0, .160, .02, .07), (-.18, 0, .160, .02, .07), (-.40, .01, .160, .02, .055), (-.50, .02, .110, .015, .03)], lambda k, i: d if 5 <= i <= 6 else c, tex="scales", n=8); [j.cyl((s*.13, -.40+.09*k, .015), .014, 0, .055, "#f4efe0", 4, base=True) for s in (-1, 1) for k in range(4)]; j._add([(-.10, -.02, .024), (.10, -.02, .024), (.09, -.44, .032), (-.09, -.44, .032)], [(0, 1, 2, 3)], F, "glow"); j.obj("jaw", hd, (0, -.86, .355))
    legs(root, ((.42, -.54), (.42, .56)), .58, .30, .160, c, foot=paw(c, "vc", "#efe0b8"), hind=.16, tex="scales")
    t = M(5); t.loft(tube([(0, -.10, .02), (0, .30, -.08), (0, .75, -.26), (0, 1.20, -.40), (0, 1.62, -.42), (0, 1.90, -.34)], [.21, .175, .130, .090, .055, .028], 8), lambda k, i: shade(c, 1.06-.03*k), tex="scales")
    if not cold: t.lathe([(.03, .0), (.11, .03), (.15, .20), (.13, .30), (.05, .32)], [I, I, "#4a4650", I], 9, pos=(0, 1.86, -.35), rot=(-68, 0, 0), tex="metal"); t.ball((0, 2.17, -.23), .085, F, sub=1, mat="glow")
    else: t.cyl((0, 1.86, -.36), .014, .012, .46, I, 5, base=True); t.box((0, 1.86, -.02), (.012, .44, .016), I); t.poly([(-.18, .0), (-.02, .02), (.10, .16), (.16, .14), (.12, .04), (.06, -.05), (-.10, -.06)], .016, dye("#c89a3a", "metal"), axis="x", pos=(0, 1.86, .14)); t.cyl((0, 1.63, -.02), .040, .002, .10, dye("#c89a3a", "metal"), 4, (90, 0, 0), base=True)
    t.obj("tail", bo, (0, 1.00, .06))
    for s, n in ((1, "L"), (-1, "R")):
        w = M(6); w.ao = .3
        if not cold:
            # Two boards with pleated leather between them, hinged at the shoulder and with a brass nozzle at the front.
            wd = dye("#8a5a34", "grain"); out = [(.10, -.10), (.34, -.30), (.72, -.36), (1.10, -.24), (1.34, .06), (1.36, .36), (1.10, .58), (.70, .58), (.34, .40), (.10, .14)]
            for z0, th in ((.0, .05), (.30, .05)): lift = lambda x: x*(.30 if z0 else .10)+z0*(x/1.3); a = [(s*x, y, lift(x)) for x, y in out]; b = [(s*x, y, lift(x)+th) for x, y in out]; w.loft([a, b] if s > 0 else [list(reversed(a)), list(reversed(b))], wd if z0 else shade(wd, .8), tex="grain")
            for k in range(len(out)-1):
                (x0, y0), (x1, y1) = out[k], out[k+1]; lo0, lo1, hi0, hi1 = x0*.10+.05, x1*.10+.05, x0*.30+.30*x0/1.3, x1*.30+.30*x1/1.3; q = 3
                for r_ in range(q):
                    t0, t1 = r_/q, (r_+1)/q; f0, f1 = (.90, 1.0) if r_ % 2 else (1.0, .90); z_ = lambda lo, hi, t_: lo+(hi-lo)*t_; v = [(s*x0*f0, y0*f0, z_(lo0, hi0, t0)), (s*x1*f0, y1*f0, z_(lo1, hi1, t0)), (s*x1*f1, y1*f1, z_(lo1, hi1, t1)), (s*x0*f1, y0*f1, z_(lo0, hi0, t1))]; w._add(v, [(0, 1, 2, 3)] if s > 0 else [(3, 2, 1, 0)], ("#a8583a", "#7a3a2a")[r_ % 2], tex="cloth"); w._add(v, [(3, 2, 1, 0)] if s > 0 else [(0, 1, 2, 3)], ("#7a3a2a", "#5a2a20")[r_ % 2], tex="cloth")
            [w.ball((s*x*.92, y*.92, x*.30+.30*x/1.3+.055), .026, dye("#d8a83a", "metal"), sub=1) for x, y in out[1:9]]; w.ball((s*.72, .10, .52), .055, dye("#d8a83a", "metal"), (1, 1, .5), 1)
        else:
            w.loft(tube([(0, 0, 0), (s*.36, -.08, .46), (s*.72, .04, .62)], [.060, .046, .034], 5), c, tex="scales"); tips = [(s*1.62, .10, .60), (s*1.46, .62, .26), (s*1.06, .92, .04), (s*.52, .94, -.06)]; elbow = (s*.72, .04, .62); [w.loft(tube([elbow, tuple(elbow[i]*.4+t_[i]*.6+(.07 if i == 2 else 0) for i in range(3)), t_], [.026, .018, .005], 4), dk) for t_ in tips]; mem = [(s*.72, .04, .60)]; ring_ = []
            for a, b in zip(tips, tips[1:]): ring_ += [a, tuple((a[i]+b[i])*.5+((-.16*(a[i]+b[i]-2*elbow[i])*.5) if i < 2 else .05) for i in range(3))]
            ring_ += [tips[-1], (s*.10, .62, .0), (s*.02, .10, -.02)]; V = mem+ring_; col = "#a9c8da"; Fc = [(0, k, k+1) if s < 0 else (0, k+1, k) for k in range(1, len(V)-1)]; w._add(V, Fc, [shade(col, .86+.16*(k % 2)) for k in range(len(Fc))], tex="fur"); w._add([(s*.02, .02, -.02), (s*.36, -.06, .44), (s*.72, .04, .60), (s*.02, .10, -.02)], [(0, 1, 2, 3) if s < 0 else (3, 2, 1, 0)], shade(col, .9), tex="fur")
        w.obj("wing"+n, bo, (s*.34, -.20, .24))
    return root
def _castle(m, z=0.0, k=1.0):
    s = "#f0d8a4"; e = "#dcbc80"
    def tower(x, y, z0, r, h_): m.cyl((x, y, z0), r*1.12, r*.92, h_, [s, e][int(abs(x*100)) % 2], 9, base=True, tex="sand"); [m.box((x+math.cos(math.tau*i/5)*r*.72, y+math.sin(math.tau*i/5)*r*.72, z0+h_+.02), (r*.42, r*.42, .055), s, (0, 0, math.degrees(math.tau*i/5)), tex="sand") for i in range(5)]
    tower(0, .04*k, z, .17*k, .30*k); [tower(x*k, y*k, z-.03, .095*k, .19*k) for x, y in ((-.24, -.08), (.23, -.10), (-.17, .24), (.20, .22))]; m.box((0, -.13*k, z+.07*k), (.09*k, .03, .13*k), "#8a6a40", top=.7); [m.box((x*k, -.09*k, z+.07*k), (.18*k, .07*k, .12*k), e, tex="sand") for x in (-.13, .13)]
    m.cyl((0, .04*k, z+.30*k), .008, .006, .24*k, "#f4ecd8", 5, base=True); m._add([(0, .04*k, z+.53*k), (.15*k, .04*k, z+.47*k), (0, .04*k, z+.41*k)], [(0, 1, 2), (2, 1, 0)], "#c8484a"); [m.ball((x*k, y*k, zz), .026, c, (1, .6, .8), 1) for x, y, zz, c in ((.09, -.15, z+.16*k, "#f2b8a8"), (-.23, -.18, z+.08, "#a8c8d8"), (.24, -.20, z+.08, "#fff4e0"))]
def _cairn(m, z=0.0, k=1.0):
    q = [dye(c, "rock") for c in ("#8a8f98", "#747984", "#9aa09e", "#6a6e78")]; R = RND(5); r = .30*k; zz = z
    for i in range(6): t_ = r*R.uniform(.30, .42); stoneball(m, (R.uniform(-.03, .03)*k, .04*k+R.uniform(-.03, .03)*k, zz+t_*.5), r, q[i % 4], (1, .88, t_/r*.9), 7, 2, rough=.05); zz += t_*.92; r *= .80
    m.ball((.12*k, -.12*k, z+.16*k), .05*k, "#7a9a4a", (1.4, .8, .5), 1, tex="grass"); m.ball((-.14*k, .0, z+.24*k), .035*k, "#c8b04a", (1.3, .8, .5), 1, tex="grass")
def crab(top=None):
    root = empty("root"); m = M()
    trunk(m, [(-.34, .02, .16, .07, .10), (-.26, .03, .34, .13, .15), (-.06, .04, .47, .19, .17), (.14, .04, .44, .19, .16), (.30, .03, .26, .13, .12), (.36, .02, .10, .05, .06)], lambda k, i: "#ead9b6" if 7 <= i <= 10 else W, "body", tex="rock", n=14) if 0 else m.loft([hoop(y, z, rx, u, dn, 14) for y, z, rx, u, dn in ((-.34, .02, .16, .07, .10), (-.26, .03, .34, .13, .15), (-.06, .04, .47, .19, .17), (.14, .04, .44, .19, .16), (.30, .03, .26, .13, .12), (.36, .02, .10, .05, .06))], lambda k, i: G if 7 <= i <= 12 else W, "body", tex="rock")
    [m.ball((x, y, .03), .055, G, (1, 1, .9), 1, mat="body", tex="rock") for s in (-1, 1) for x, y in ((s*.40, -.20), (s*.47, -.02), (s*.44, .16))]; [m.ball((x, y, .20), r, G, (1, 1, .5), 1, mat="body", tex="rock") for x, y, r in ((-.20, .02, .07), (.18, .12, .08), (.05, -.12, .055))] if not top else top(m)
    bo = m.obj("body", root, (0, 0, .30)); h = M(3)
    for x in (-1, 1): h.loft(tube([(x*.08, .0, .02), (x*.10, -.03, .14), (x*.11, -.04, .22)], [.026, .020, .024], 6), W, "body"); h.ball((x*.11, -.045, .25), .052, "#fff6e4", sub=1); h.ball((x*.105, -.085, .252), .026, "#15110f", (1, .6, 1.2), 1); h.box((x*.11, -.06, .295), (.10, .08, .022), G, (0, x*-14, 0), mat="body")
    h.loft([[(x, -.045-.02*(1-abs(x)*8), z) for x in (-.10, 0, .10)] for z in (-.015, -.045)], "#4a2a24", closed=False); [h.box((x, -.075, -.045), (.030, .020, .055), W, (0, 0, x*200), mat="body") for x in (-.05, .05)]; h.obj("head", bo, (0, -.32, .02))
    for s, x in (("R", -1), ("L", 1)):
        k = 1.35 if x > 0 else 1.0; c = M(4); c.loft(tube([(0, 0, 0), (x*.12, -.06, .06), (x*.20, -.16, .04)], [.050, .058, .046], 7), G, "body", tex="rock"); c.loft(tube([(x*.18, -.13, .04), (x*.24, -.24*k, .05), (x*.22, -.34*k, .05), (x*.15, -.46*k, .04)], [(.05*k, .04), (.105*k, .075*k), (.085*k, .060*k), (.010, .010)], 8), W, "body", tex="rock"); c.loft(tube([(x*.28, -.26*k, .02), (x*.33, -.36*k, .02), (x*.24, -.48*k, .02)], [(.045*k, .04*k), (.042*k, .035*k), (.006, .006)], 7), G, "body", tex="rock"); [c.box((x*.225, -.35*k-.035*j, .05), (.022, .018, .022), "#f6ecd8") for j in range(3)]; c.obj("wing"+s, bo, (x*.36, -.16, -.02))
    for i in range(8):
        s = -1 if i < 4 else 1; k = i % 4; l = M(i); l.loft(tube([(0, 0, .02), (s*.16, 0, .14), (s*.26, 0, .13)], [.036, .034, .028], 6), W, "body", tex="rock"); l.loft(tube([(s*.25, 0, .14), (s*.36, 0, .0), (s*.42, 0, -.22)], [.028, .024, .003], 6), G, "body", tex="rock"); o = l.obj(f"leg{i}", root, (s*.33, -.14+k*.13, .23)); o.rotation_euler = (0, 0, s*math.radians(-30+k*21))
    return root
def crab_castle(): return crab(lambda m: _castle(m, .17, .92))
def crab_cairn(): return crab(lambda m: _cairn(m, .13, .95))
def castle(): root = empty("root"); m = M(); m.ball((0, .02, -.02), .40, "#e4c68c", (1.1, 1, .22), 1, tex="sand"); _castle(m, .06, 1.15); m.obj("body", root, (0, 0, .0)); return root
def cairn(): root = empty("root"); m = M(); _cairn(m, -.02, 1.2); m.obj("body", root, (0, 0, .0)); return root
def bear(own=True):
    """Black bears like honey, and do not always get out of the hive again."""
    mt = "vc" if own else "body"; A, B = ("#3a2e2c", "#2c2322") if own else (W, G); root = empty("root"); m = M()
    trunk(m, [(-.74, .06, .13, .14, .20), (-.60, .06, .30, .29, .36), (-.34, .10, .38, .40, .42), (.10, .02, .40, .34, .42), (.50, .02, .37, .33, .36), (.74, .0, .16, .18, .20)], lambda k, i: B if 6 <= i <= 8 else A, mt); bo = m.obj("body", root, (0, 0, .82))
    if not own:      # it has all the blankets
        Q = ["#b8483e", "#4a7a9a", "#d8a83a", "#6a8a5a", "#e8dcc0", "#8a5a8a"]; q = M(8); q.ao = .3; rows = [(y, .02, .415-.05*abs(y-.02), .40-.05*abs(y-.02)) for y in (-.40, -.20, .0, .20, .40, .56)]; ring = [[Vector((math.cos(math.radians(a))*rx*1.03, y, z+math.sin(math.radians(a))*u*1.03)) for a in range(-28, 209, 26)] for y, z, rx, u in rows]; q.loft([list(reversed(r)) for r in ring], lambda k, i: Q[(k*5+i*2+k*k) % 6], tex="cloth", closed=False); [hang(q, [(p.x, p.y, p.z, (1 if p.x > 0 else -1), 0) for r in ring for p in (r[0], r[-1])], .10, ["#e8dcc0"], tex="cloth", spread=.10)]; q.obj("blanket", bo)
    h = M(3); trunk(h, [(.12, -.08, .23, .21, .26), (-.06, .02, .21, .20, .21), (-.22, .02, .19, .17, .17), (-.34, -.03, .115, .10, .10), (-.50, -.05, .085, .072, .072)], lambda k, i: (B if 5 <= i <= 7 else A) if k < 3 or not own else "#8a6a4a", mt); h.ball((0, -.52, -.02), .050, "#15110f", (1.2, .8, .8)); eyes(h, .100, -.30, .085, .022)
    if own:
        ST = "#d8ac5a"; tilt = lambda p: Vector((p.x, p.y+.02+(p.z-.22)*.10, p.z)); h.loft([[tilt(p) for p in oval((0, -.06, .13+.44*k/9), r, r, 14)] for k, r in enumerate((.265, .285, .27, .275, .25, .245, .205, .19, .12, .06))], lambda k, i: ST if k % 2 else "#c0923e", tex="straw"); h.box((0, -.335, .22), (.10, .03, .06), "#2a1c12"); [h.ball((x, y, z), .020, "#e8b42a", (1, 1.5, 1), 1) or h.ball((x, y, z), .022, "#2a2018", (1, .35, 1), 0) for x, y, z in ((.20, -.34, .40), (-.24, -.26, .48), (.05, -.42, .30), (-.10, -.36, .58))]; h.loft(tube([(.14, -.26, .12), (.16, -.30, .02), (.15, -.31, -.06)], [.020, .024, .028], 5), "#f0a83a")
    else: [h.ball((s*.14, .0, .20), .070, G, (1, .5, 1), mat="body", tex="fur") for s in (-1, 1)]
    hd = h.obj("head", bo, (0, -.68, .12)); j = M(4); trunk(j, [(.02, 0, .085, .015, .05), (-.24, .0, .055, .012, .03)], B if own else G, mt, n=6); j.obj("jaw", hd, (0, -.24, -.10)); legs(root, ((.22, -.44), (.22, .44)), .62, .30, .120, A, mt, paw(B, mt), .08); return root
def boar(barrow=False):
    c = dye("#5a4436", "fur"); d = "#3e2f28"; root = empty("root"); m = M()
    trunk(m, [(-.50, .02, .14, .16, .18), (-.38, .06, .23, .27, .27), (-.12, .06, .27, .31, .29), (.18, .0, .25, .25, .27), (.42, -.01, .20, .19, .21), (.54, .0, .08, .09, .10)], lambda k, i: d if 5 <= i <= 8 else c)
    for k in range(11): y = -.50+.095*k; z = .30+.09*math.sin(min(1, k/7)*math.pi*.7)-.012*max(0, k-5)**1.5*.6; m._add([(-.035, y, z-.05), (.035, y, z-.05), (0, y+.10, z-.05), (0, y+.10, z+.17-.008*k)], [(0, 1, 3), (1, 2, 3), (2, 0, 3)], ["#2a1f1a", "#1e1613", "#352822"], tex="fur")
    hang(m, [(s*.26, -.34+.14*k, -.06, s, .2) for s in (-1, 1) for k in range(6)], .16, [d, "#4c3a30"], spread=.05)
    if barrow:
        gr = "#6f8a48"; m.ball((0, .02, .22), .34, gr, (.92, 1.35, .50), 2, .05, tex="grass"); q = dye("#8a8f8c", "rock")
        for x, y, r_, h_ in ((-.16, -.22, .06, .30), (.16, -.24, .06, .34), (.0, .20, .07, .26), (-.18, .16, .05, .20)): m.box((x, y, .34+h_*.5), (r_*2, r_*1.2, h_), q, (0, x*30, x*60), top=.7, tex="rock")
        m.box((0, -.23, .665), (.46, .13, .08), q, (0, 4, 6), tex="rock"); m.box((0, -.19, .46), (.20, .03, .22), "#15110f"); [m.ball((x, y, .36), .035, "#c890c8", (1, 1, .9), 1, tex="leaves") for x, y in ((.20, .06), (-.10, .36), (.10, .40))]
    bo = m.obj("body", root, (0, 0, .58)); h = M(3); trunk(h, [(.12, -.02, .17, .20, .20), (-.04, .0, .16, .18, .17), (-.18, -.04, .125, .13, .12), (-.34, -.10, .080, .080, .075), (-.44, -.12, .075, .070, .070)], lambda k, i: d if 5 <= i <= 6 else c, n=9); h.loft([hoop(-.435, -.12, .078, .072, .072, 9), hoop(-.462, -.12, .076, .070, .070, 9)], "#c88a80", tex="flat"); [h.ball((s*.030, -.466, -.115), .016, "#4a2a28", (1, .4, 1.3), 1) for s in (-1, 1)]; eyes(h, .108, -.175, .045, .018)
    for s in (-1, 1): h.loft(tube([(s*.070, -.33, -.155), (s*.125, -.38, -.13), (s*.150, -.40, -.05), (s*.135, -.39, .03)], [.026, .024, .017, .002], 6), "#f2e8d0", tex="flat"); h.loft([[(s*.07, -.02, .15), (s*.14, .0, .12), (s*.10, .05, .13)], [(s*.13, -.05, .30), (s*.15, -.04, .29), (s*.14, -.02, .295)]], d, tex="fur")
    h.obj("head", bo, (0, -.46, .06)); legs(root, ((.13, -.32), (.13, .34)), .38, .19, .055, d, hind=.05); t = M(5); t.loft(tube([(0, 0, 0), (.02, .08, -.02), (.03, .11, -.12), (.0, .10, -.20)], [.018, .014, .010, .006], 5), c); t.ball((0, .10, -.23), .030, d, (1, 1, 1.5), 1, tex="fur"); t.obj("tail", bo, (0, .52, .06)); return root
def cat():
    """Long in the leg, tufted at the ear, and wearing somebody's whiskers."""
    root = empty("root"); m = M(); trunk(m, [(-.42, .06, .07, .09, .11), (-.34, .04, .125, .13, .16), (-.12, .02, .135, .135, .16), (.14, .02, .125, .125, .13), (.36, .05, .130, .135, .14), (.46, .05, .06, .07, .08)], lambda k, i: G if 5 <= i <= 8 else W, "body"); R = RND(4)
    for k in range(18): a = R.uniform(.05, math.pi-.05); y = -.32+.72*R.random(); m.ball((math.cos(a)*.132, y, .03+math.sin(a)*.136), R.uniform(.020, .034), W, (.9, 1.3, .9), 1, mat="wing", tex="fur")
    bo = m.obj("body", root, (0, 0, .46)); h = M(3); trunk(h, [(.10, -.05, .085, .095, .11), (-.02, .03, .120, .110, .105), (-.12, .03, .115, .098, .090), (-.19, .0, .070, .058, .055), (-.235, -.01, .045, .038, .038)], lambda k, i: G if 5 <= i <= 6 else W, "body", n=9); h.ball((0, -.243, .010), .020, "#7a4a44", (1.1, .7, .8), 1); eyes(h, .066, -.148, .072, .024, "#1a1410", "#e8c83a")
    for s in (-1, 1):
        h.loft([[(s*.030, -.04, .115), (s*.105, -.02, .095), (s*.070, .03, .105)], [(s*.088, -.015, .225), (s*.094, -.013, .223), (s*.090, -.008, .224)]], W, "body", tex="fur"); h.loft(tube([(s*.090, -.012, .215), (s*.098, -.008, .30)], [.010, .002], 4), "#15110f")
        hang(h, [(s*.105, -.08+.03*k, -.01-.02*k, s, -.3) for k in range(3)], .12, W, "wing", spread=.032); [h.box((s*.105, -.205, -.010+.020*k), (.15, .004, .004), "#f4eee2", (0, s*(k*10), s*-10), ghost=True) for k in (-1, 0, 1)]
    h.obj("head", bo, (0, -.40, .15)); legs(root, ((.085, -.27), (.090, .30)), .40, .20, .046, W, "body", paw(G, "body"), .08); t = M(5); t.loft(tube([(0, 0, 0), (0, .08, -.02), (0, .15, .05), (0, .17, .12)], [.032, .036, .036, .022], 7), [W, W, "#4a4440"], "body", tex="fur"); t.obj("tail", bo, (0, .44, .07)); return root
def mole():
    """It has the lamp off somebody's hat, and the hat."""
    c = "#3a3440"; p = "#e8a09a"; root = empty("root"); m = M(); trunk(m, [(-.32, -.02, .10, .10, .10), (-.22, .02, .19, .18, .16), (.0, .04, .235, .22, .18), (.20, .01, .20, .18, .15), (.32, -.03, .08, .08, .07)], lambda k, i: "#4a4252" if i in (1, 2, 3) else c); bo = m.obj("body", root, (0, 0, .235))
    h = M(3); trunk(h, [(.08, .0, .13, .13, .13), (-.05, -.01, .125, .12, .11), (-.16, -.05, .080, .070, .070), (-.25, -.075, .045, .038, .038)], c, n=8); [h.ball((math.cos(a)*.032, -.265, -.075+math.sin(a)*.032), .018, p, (1, 1.2, 1), 0) for a in [k*math.tau/7 for k in range(7)]]; h.ball((0, -.270, -.075), .020, "#d8807c"); [h.box((s*.045, -.205, -.040+.016*k), (.12, .004, .004), "#cfc4cc", (0, s*k*9, s*-14)) for s in (-1, 1) for k in (-1, 0, 1)]
    HT = dye("#d8a83a", "metal"); h.loft([oval((0, -.02, .085), .150, .165, 12), oval((0, -.02, .100), .150, .165, 12), oval((0, -.02, .102), .118, .130, 12), oval((0, -.015, .165), .098, .108, 12), oval((0, -.01, .195), .040, .046, 12)], [HT, HT, HT, shade(HT, 1.1)], tex="metal"); h.cyl((0, -.135, .135), .036, .044, .045, "#5a5560", 8, (98, 0, 0), tex="metal"); h.ball((0, -.176, .130), .034, "#ffe89a", (1, .5, 1), 1, mat="glow"); h.box((0, -.13, .055), (.13, .03, .014), "#c8a8a8"); h.obj("head", bo, (0, -.27, .02))
    for i, (x, y) in enumerate(((-1, -.17), (1, -.17), (-1, .17), (1, .17))):
        l = M(i)
        if i < 2: l.loft(tube([(0, 0, .03), (x*.10, -.03, -.03)], [.055, .045], 6), c); l.ball((x*.16, -.05, -.06), .085, p, (1, .9, .42), 1, rot=(0, x*18, 0)); [l.cyl((x*(.15+.035*k), -.115, -.075), .013, .002, .09, "#f6ecd8", 4, (100, 0, x*(10+16*k)), base=True) for k in range(-1, 3)]
        else: l.ball((x*.03, -.02, -.07), .055, p, (.9, 1.7, .5), 1); [l.cyl((x*.03+dx, -.10, -.085), .010, .002, .05, "#f6ecd8", 4, (95, 0, 0), base=True) for dx in (-.025, 0, .025)]
        l.obj(f"leg{i}", root, (x*.15, y, .13))
    t = M(); t.loft(tube([(0, 0, 0), (0, .08, .02), (0, .15, .07)], [.024, .018, .010], 5), p); t.obj("tail", bo, (0, .31, -.03)); return root
def mammoth():
    """There is a village's worth of wool on it, and it has not been combed."""
    c = "#7a5440"; d = "#5f4032"; e = "#8f684e"; root = empty("root"); m = M()
    trunk(m, [(-1.10, .30, .28, .30, .36), (-.92, .34, .50, .52, .58), (-.50, .30, .64, .60, .70), (.05, .10, .66, .52, .66), (.60, -.02, .58, .46, .58), (.92, -.08, .28, .26, .32)], lambda k, i: e if 2 <= i <= 4 else (d if i >= 7 else c), n=14); P = []
    for s in (-1, 1):
        for row, (rz, q) in enumerate(((.10, 1.0), (-.12, .985), (-.34, .86))):
            for k in range(11): y = -.94+.172*k+.08*(row % 2); w = lerp_(y, ((-1.10, .28), (-.92, .50), (-.50, .64), (.05, .66), (.60, .58), (.92, .28))); P.append((s*w*q, y, rz+lerp_(y, ((-1.10, .30), (-.50, .30), (.05, .10), (.60, -.02), (.92, -.08))), s, .1))
    hang(m, P, .40, [c, d, e], spread=.13, sway=.06); hang(m, [(x, y, .86-.22*(y+.7), x*3, -.4) for y in (-.72, -.50, -.28) for x in (-.18, -.06, .06, .18)], .34, [e, c], spread=.11); [m.ball((s*.40, y, -.42), .31, d, (.95, 1.05, 1.05), 2, tex="fur") for s in (-1, 1) for y in (-.62, .62)]; bo = m.obj("body", root, (0, 0, 1.52))
    h = M(3); trunk(h, [(.26, .20, .20, .26, .26), (.12, .24, .36, .42, .38), (-.14, .28, .42, .44, .42), (-.40, .26, .36, .36, .38), (-.58, .18, .23, .22, .27), (-.66, .12, .12, .12, .15)], lambda k, i: e if 2 <= i <= 4 else (d if i >= 7 else c), n=14); trunk(h, [(.06, .62, .08, .08, .10), (-.04, .66, .20, .19, .16), (-.20, .66, .23, .20, .16), (-.34, .60, .17, .14, .14), (-.42, .56, .06, .06, .08)], e, n=12); hang(h, [(x, -.52+abs(x)*.5, .62-abs(x)*.5, x*2, -1) for x in (-.26, -.17, -.08, 0, .08, .17, .26)], .32, [c, d, e], spread=.075); h.loft(tube(bend([(0, -.48, .24), (0, -.74, -.05), (0, -.80, -.42), (0, -.78, -.80), (0, -.92, -1.05), (0, -1.06, -1.02)]), ease([.21, .165, .125, .100, .085, .070]), 10), lambda k, i: c if k % 3 else d, tex="fur"); eyes(h, .30, -.50, .28, .034)
    for s in (-1, 1): h.loft(tube(bend([(s*.20, -.50, -.02), (s*.34, -.78, -.36), (s*.46, -1.16, -.52), (s*.44, -1.52, -.36), (s*.30, -1.70, -.04)]), ease([.085, .080, .068, .048, .006]), 9), lambda k, i: ("#d8c8a0", "#efe4c8", "#f6eed8", "#f2e8cc")[min(3, k//2)], tex="flat"); h.loft([[(s*.36, -.12, .48), (s*.38, -.04, .12)], [(s*.60, .04, .52), (s*.58, .10, .10)], [(s*.72, .14, .38), (s*.68, .18, .14)]], d, tex="fur", closed=False); h.loft([[(s*.38, -.03, .12), (s*.36, -.11, .48)], [(s*.58, .11, .10), (s*.60, .05, .52)], [(s*.68, .19, .14), (s*.72, .15, .38)]], "#a87a68", closed=False)
    h.obj("head", bo, (0, -1.02, .26)); legs(root, ((.38, -.62), (.38, .62)), 1.02, .50, .175, d, foot=lambda m, x, y, z, r: (m.loft([hoop_flat(x, y, z, r*1.25, r*1.35, 9), hoop_flat(x, y, z+.16, r*1.0, r*1.05, 9)], "#4a342a", tex="fur"), [m.ball((x+dx*r, y-r*1.22, z+.05), .045, "#d8c8a8", (1, .6, .9), 1) for dx in (-.7, 0, .7)]), hind=.05)
    t = M(5); t.loft(tube([(0, 0, 0), (0, .12, -.16), (0, .12, -.50)], [.06, .045, .03], 6), d, tex="fur"); t.ball((0, .12, -.60), .09, c, (1, 1, 1.7), 1, .1, tex="fur"); t.obj("tail", bo, (0, .92, -.04)); return root
def bird():
    root = empty("root"); m = M(); trunk(m, [(-.17, .05, .05, .06, .06), (-.11, .03, .105, .10, .11), (.02, .0, .125, .11, .12), (.14, .02, .085, .07, .07), (.20, .03, .03, .03, .03)], lambda k, i: "#efe6d0" if 6 <= i <= 8 and k < 3 else W, "body"); m.mats = None
    for x, a in ((-.03, -5), (0, 0), (.03, 5)): m.loft([[(x-.022, .16, .035), (x+.022, .16, .035)], [(x*1.6-.028, .30, .030-.01*abs(a)*.2), (x*1.6+.028, .30, .030-.01*abs(a)*.2)], [(x*1.9-.012, .40, .02), (x*1.9+.012, .40, .02)]], G, "wing", closed=False); m.loft([[(x+.022, .16, .030), (x-.022, .16, .030)], [(x*1.6+.028, .30, .024-.01*abs(a)*.2), (x*1.6-.028, .30, .024-.01*abs(a)*.2)], [(x*1.9+.012, .40, .015), (x*1.9-.012, .40, .015)]], D, "wing", closed=False)
    bo = m.obj("body", root, (0, 0, .28)); h = M(3); h.ball((0, -.02, .05), .092, W, (1, 1.05, 1), 2, mat="body", tex="fur"); h.loft(tube([(0, -.085, .055), (0, -.135, .048), (0, -.180, .030)], [(.030, .026), (.022, .018), (.002, .002)], 6), "#e8a030", tex="flat"); eyes(h, .064, -.070, .078, .015, "#15110f", "#f6f0e0")
    for k in range(3): h.loft(tube([(0, -.02+.03*k, .125), (0, .02+.045*k, .185+.01*(k == 1)), (0, .07+.05*k, .200)], [.014, .012, .002], 4), G, "wing", tex="fur")
    h.obj("head", bo, (0, -.13, .09))
    for s, x in (("R", -1), ("L", 1)):
        w = M(4); w.ball((0, .02, .0), .095, W, (.20, 1.05, .70), 1, mat="wing", tex="fur"); [w.loft(tube([(x*.012, .04, -.01-.025*k), (x*.014, .16+.02*k, -.03-.02*k), (x*.006, .24-.02*k, -.045-.015*k)], [(.022, .007), (.020, .006), (.004, .003)], 4), (G, W, D)[k], "wing", tex="fur") for k in range(3)]; w.obj("wing"+s, bo, (x*.115, -.02, .03))
        l = M(5); l.box((0, 0, -.075), (.012, .012, .15), "#e8a030"); [l.box((dx, -.028, -.150), (.009, .060, .010), "#e8a030", (0, 0, dx*-1200)) for dx in (-.018, 0, .018)]; l.box((0, .02, -.150), (.009, .03, .010), "#e8a030"); l.obj("leg"+("0" if x < 0 else "1"), root, (x*.045, .01, .165))
    return root
def critter():
    root = empty("root"); m = M(); trunk(m, [(-.32, .03, .06, .07, .08), (-.24, .02, .105, .105, .11), (-.04, .0, .125, .12, .115), (.18, .02, .125, .13, .11), (.30, .02, .07, .08, .07)], lambda k, i: G if 5 <= i <= 8 else W, "body"); trunk(m, [(-.24, .06, .050, .078, .02), (-.04, .045, .058, .088, .02), (.18, .065, .058, .098, .02), (.29, .05, .035, .060, .02)], W, "wing"); bo = m.obj("body", root, (0, 0, .225))
    h = M(3); trunk(h, [(.08, -.02, .080, .085, .09), (-.03, .01, .092, .085, .080), (-.12, -.01, .068, .058, .054), (-.22, -.04, .034, .030, .028), (-.25, -.042, .020, .018, .018)], lambda k, i: G if 5 <= i <= 6 else W, "body", n=8); trunk(h, [(.04, .04, .030, .058, .02), (-.05, .045, .032, .058, .02), (-.14, .015, .022, .044, .01), (-.21, -.02, .012, .028, .01)], W, "wing", n=8); h.ball((0, -.258, -.036), .018, "#15110f"); eyes(h, .055, -.125, .035, .016)
    for s in (-1, 1): h.ball((s*.068, .0, .082), .036, G, (1, .5, 1.1), 1, mat="body", tex="fur"); [h.box((s*.045, -.215, -.045+.014*k), (.10, .003, .003), "#f4eee2", (0, s*k*10, s*-14)) for k in (-1, 0, 1)]
    h.obj("head", bo, (0, -.30, .05)); legs(root, ((.068, -.20), (.075, .19)), .15, .075, .028, D, "body", paw(D, "body"), .035); t = M(5); t.loft(tube([(0, 0, 0), (0, .10, .01), (0, .24, -.02), (0, .36, -.02), (0, .42, .0)], [.030, .052, .062, .042, .004], 7), [W, W, G, W], "body", tex="fur"); t.obj("tail", bo, (0, .29, .02)); return root
def hopper():
    root = empty("root"); m = M(); trunk(m, [(-.20, .02, .06, .07, .08), (-.13, .01, .115, .115, .12), (.03, .03, .150, .155, .14), (.16, .03, .150, .165, .14), (.26, .0, .08, .09, .08)], lambda k, i: G if 5 <= i <= 8 else W, "body"); m.ball((0, .28, .03), .065, "#fdf8ee", sub=1, rough=.12, tex="fur"); [m.ball((s*.115, .12, -.05), .105, W, (.6, 1.15, 1.05), 1, mat="body", tex="fur") for s in (-1, 1)]; bo = m.obj("body", root, (0, 0, .235))
    h = M(3); trunk(h, [(.05, -.01, .070, .08, .09), (-.04, .01, .090, .090, .085), (-.12, -.01, .070, .066, .060), (-.18, -.025, .035, .034, .032)], W, "body", n=8); h.ball((0, -.185, -.015), .016, "#d88a80"); eyes(h, .072, -.085, .035, .020)
    for s in (-1, 1): h.loft(tube([(s*.035, .01, .075), (s*.050, .03, .19), (s*.070, .06, .32), (s*.080, .085, .40)], [(.022, .012), (.040, .013), (.034, .011), (.004, .003)], 6, side=(0, 1, 0)), W, "body", tex="fur"); h.loft(tube([(s*.036, -.004, .095), (s*.050, .015, .19), (s*.068, .045, .31)], [(.010, .003), (.024, .003), (.008, .002)], 5), "#e8b0a4"); [h.box((s*.045, -.165, -.030+.014*k), (.11, .003, .003), "#f8f2e6", (0, s*k*10, s*-14)) for k in (-1, 0, 1)]
    h.obj("head", bo, (0, -.17, .12))
    for i, (x, y) in enumerate(((-1, -.13), (1, -.13), (-1, .13), (1, .13))): l = M(i); (l.loft(tube([(0, 0, .03), (0, -.01, -.08), (0, -.03, -.125)], [.030, .022, .024], 6), W, "body", tex="fur") if i < 2 else l.loft(tube([(0, .06, -.095), (0, -.02, -.105), (0, -.12, -.110)], [(.032, .024), (.036, .026), (.022, .016)], 6), G, "body", tex="fur")); l.obj(f"leg{i}", root, (x*(.055 if i < 2 else .105), y, .14))
    return root
def frog():
    """Wide, damp and unimpressed."""
    root = empty("root"); m = M(); m.jit = .03; trunk(m, [(-.24, .02, .12, .06, .08), (-.16, .03, .20, .12, .13), (.0, .02, .235, .15, .14), (.16, -.02, .18, .12, .10), (.26, -.05, .07, .05, .05)], lambda k, i: "#e8e0b0" if 6 <= i <= 8 else W, "body", tex="flat") if 0 else m.loft([hoop(y, z, rx, u, dn, 12) for y, z, rx, u, dn in ((-.24, .02, .12, .06, .08), (-.16, .03, .20, .12, .13), (.0, .02, .235, .15, .14), (.16, -.02, .18, .12, .10), (.26, -.05, .07, .05, .05))], lambda k, i: W, "body", tex="flat")
    m.ball((0, -.06, -.055), .175, "#ece4b8", (1.05, 1.1, .62), 2, tex="flat"); [m.ball((x, y, z), r, D, (1, 1, .5), 1, mat="body") for x, y, z, r in ((-.09, .02, .155, .035), (.07, -.04, .160, .028), (.10, .10, .120, .034), (-.05, .14, .115, .026), (.0, .06, .165, .022))]; bo = m.obj("body", root, (0, 0, .20))
    h = M(3); h.loft([hoop(y, z, rx, u, dn, 12) for y, z, rx, u, dn in ((.08, .0, .15, .09, .08), (-.05, .01, .195, .095, .085), (-.15, .0, .160, .070, .070), (-.21, -.01, .08, .035, .04))], W, "body", tex="flat"); h.loft([[Vector((math.sin(a)*.200, -.055-math.cos(a)*.162, z-.02*abs(math.sin(a)))) for a in [math.radians(q) for q in range(-84, 85, 14)]] for z in (.004, -.012)], "#4a2a2e", closed=False)
    for s in (-1, 1): h.ball((s*.105, -.055, .105), .058, W, (1, 1, 1), 1, mat="body"); h.ball((s*.112, -.082, .115), .040, "#f2d84a", (1, .8, 1), 1); h.box((s*.114, -.117, .116), (.044, .010, .014), "#15110f"); h.box((s*.108, -.075, .152), (.105, .09, .020), D, (0, s*-6, 0), mat="body"); h.ball((s*.030, -.205, .018), .008, "#2a3a1a", sub=0)
    h.obj("head", bo, (0, -.18, .05))
    for i, (x, y) in enumerate(((-1, -.13), (1, -.13), (-1, .14), (1, .14))):
        l = M(i)
        if i < 2: l.loft(tube([(0, 0, .02), (x*.05, -.02, -.07), (x*.03, -.05, -.13)], [.036, .028, .022], 6), W, "body", tex="flat")
        else: l.loft(tube([(0, .0, .04), (x*.10, -.09, .06), (x*.12, -.12, .01), (x*.08, .04, -.08), (x*.08, .02, -.125)], [.060, .062, .046, .034, .026], 7), W, "body", tex="flat")
        for dx in (-.04, 0, .04): px, py = (x*.03, -.05) if i < 2 else (x*.08, .0); l.loft(tube([(px, py, -.13), (px+dx, py-.07, -.142)], [.013, .016], 5), D, "body")
        l.obj(f"leg{i}", root, (x*(.13 if i < 2 else .155), y, .145))
    return root
def slime():
    """It keeps everything it finds. You can see what."""
    root = empty("root"); m = M(); m.jit = .01; m.lathe([(.36, .0), (.38, .05), (.33, .16), (.25, .28), (.14, .37), (.02, .40)], [G, W, W, W, W], 16, mat="body"); [m.ball((math.cos(a)*.34, math.sin(a)*.34, .035), r, G, (1, 1, .55), 1, mat="body") for a, r in ((.4, .09), (1.5, .07), (2.6, .10), (3.7, .08), (5.2, .09))]; R = RND(8)
    for x, y, z, k in ((.24, -.22, .20, 0), (-.29, -.14, .16, 0), (.08, -.345, .12, 0), (-.12, .28, .22, 0), (.31, .10, .16, 0)): m.cyl((x, y, z), .040, .040, .014, dye("#e8c04a", "metal"), 9, (R.uniform(20, 80), R.uniform(-30, 30), 0))
    m.loft(tube([(-.16, -.22, .26), (-.26, -.24, .30)], [.016, .016], 5), "#f0e8d8"); [m.ball((-.27, -.24+dy, .30+dz), .018, "#f0e8d8", sub=0) for dy, dz in ((0, .012), (0, -.012))]; m.box((.16, .22, .28), (.10, .03, .07), "#8a5a34", (20, 10, 30)); bo = m.obj("body", root, (0, 0, .0)); h = M(3); [(h.ball((s*.085, -.05, .0), .062, "#fbf8ea", (1, .8, 1.1), 1), h.ball((s*.080, -.098, -.006), .028, "#1a1c14", (1, .6, 1.2), 1)) for s in (-1, 1)]; h.ball((0, -.105, -.105), .040, "#2a3018", (1.6, .5, .7), 1); h.ball((0, .0, .10), .05, W, (1, 1, .8), 1, mat="body"); h.obj("head", bo, (0, -.20, .25))
    return root
def hobnail():
    """More legs than it has uses for, and a boot on every one."""
    A, B = "#7f8f58", "#66763f"; root = empty("root"); m = M(); n = 7
    for i in range(n): y = -.44+.165*i; r = .185-.012*abs(i-2)-.010*max(0, i-3); m.loft([hoop(y-.085, .0, r*.82, r*.72, r*.62), hoop(y-.03, .01, r*1.05, r*.98, r*.72), hoop(y+.05, .01, r*1.0, r*.92, r*.70), hoop(y+.095, .0, r*.70, r*.62, r*.5)], [B if i % 2 else A, A if i % 2 else shade(A, 1.12), B], tex="rock"); m.ball((0, y+.01, r*.92), .030, "#c8b46a", (1, 1.3, .6), 1)
    [m.loft(tube([(s*.05, .62, .02), (s*.10, .76, .10), (s*.12, .84, .22)], [.024, .016, .003], 5), "#4a3a22") for s in (-1, 1)]; bo = m.obj("body", root, (0, 0, .33)); h = M(3); h.ball((0, -.07, .0), .165, "#9a5a34", (1.1, 1, .86), 2, tex="rock"); eyes(h, .085, -.195, .055, .030, "#15110f", "#f2e06a")
    for s in (-1, 1): h.loft(tube([(s*.09, -.17, -.05), (s*.13, -.27, -.07), (s*.05, -.33, -.08)], [.034, .028, .003], 6), "#3a2618", tex="metal"); h.loft(tube([(s*.06, -.12, .12), (s*.14, -.26, .30), (s*.24, -.42, .30)], [.016, .011, .004], 5), "#5a3a22"); h.ball((s*.24, -.42, .30), .018, "#c8b46a", sub=0)
    h.obj("head", bo, (0, -.56, .03)); C = ["#8a4a2c", "#3f4a5a", "#a83a34", "#5a6a3a", "#6a4a7a", "#c89a3a", "#4a3428", "#7a7f88"]
    for i in range(8):
        s = -1 if i < 4 else 1; k = i % 4; l = M(i); l.loft(tube([(0, 0, .02), (s*.13, 0, .03), (s*.19, 0, -.10)], [.026, .024, .020], 6), "#5a4a2a", tex="rock"); c = C[(k*2+(s > 0)) % 8]; l.cyl((s*.19, 0, -.235), .048, .044, .14, c, 7, base=True, tex="metal"); l.ball((s*.19, -.05, -.235), .050, c, (.95, 1.5, .75), 1, tex="metal"); l.box((s*.19, -.035, -.268), (.10, .185, .022), "#2a1e18"); l.ring((s*.19, 0, -.100), .046, .010, shade(c, 1.3), 7, 4); [l.box((s*.19, -.052, -.165-.026*j), (.050, .010, .008), "#f0e4c8", (20, 0, 0)) for j in range(2)]; l.obj(f"leg{i}", root, (s*.13, -.38+k*.27, .285))
    return root
def crest(m, pts, w=.010, mat="wing", col=W, tex="flat"):
    """Low plates in a row, one behind the other, each leaning back: (y, z, length, height)."""
    for y, z, l, t in pts: m._add([(-w, y, z), (w, y, z), (0, y+l, z), (0, y+l*.72, z+t)], [(0, 1, 3), (1, 2, 3), (2, 0, 3)], col, mat, tex=tex, ghost=True)
def heron():
    """It has been fishing here longer than you have. The float is its own."""
    Y = "#d8a040"; K = "#2a2a30"; root = empty("root"); m = M()
    trunk(m, [(-.29, .07, .045, .05, .06), (-.21, .05, .100, .085, .13), (-.05, .01, .145, .120, .15), (.12, .0, .125, .100, .11), (.25, -.02, .070, .055, .06), (.34, -.04, .030, .020, .02)], lambda k, i: "#efe9dc" if 6 <= i <= 8 and k < 3 else W, "body", n=12)
    hang(m, [(x, -.25+abs(x)*.6, .03-abs(x)*.3, x*4, -1) for x in (-.07, -.035, 0, .035, .07)], .19, [W, "#efe9dc"], "body", spread=.022)
    for x in (-.05, 0, .05): m.loft(tube([(x*.6, .24, .0), (x*1.2, .38, -.03), (x*1.4, .47, -.06)], [(.026, .010), (.028, .007), (.008, .003)], 6), G, "wing", tex="fur")
    bo = m.obj("body", root, (0, 0, .74)); h = M(3)
    h.loft(tube([(0, .03, -.05), (0, -.07, .02), (0, -.125, .12), (0, -.10, .23), (0, -.035, .32), (0, -.02, .42)], [.070, .056, .042, .035, .032, .036], 9), W, "body", tex="fur")
    trunk(h, [(.06, .455, .026, .026, .026), (.02, .46, .048, .042, .042), (-.05, .46, .047, .038, .038), (-.10, .452, .027, .022, .022)], W, "body", n=9)
    for s in (-1, 1): h.loft(tube([(s*.046, -.06, .485), (s*.050, .00, .495), (s*.030, .07, .490)], [(.006, .012), (.006, .016), (.004, .008)], 5), K, tex="fur"); h.loft(tube([(s*.014, .05, .488), (s*.022, .17, .492), (s*.030, .30, .440)], [.011, .008, .002], 5), K, tex="fur")
    h.loft(tube([(0, -.09, .455), (0, -.26, .440), (0, -.45, .424)], [(.022, .020), (.014, .013), (.002, .002)], 7), "#e0a03a", tex="flat"); eyes(h, .043, -.052, .470, .011, "#15110f", "#f2d84a")
    h.box((0, -.425, .335), (.004, .004, .18), "#d8d4c8"); h.ball((0, -.425, .235), .026, "#c8322a", (1, 1, .8), 1); h.ball((0, -.425, .215), .025, "#f4eee2", (1, 1, .8), 1); h.cyl((0, -.425, .170), .003, .003, .05, "#5a4a3a", 4)
    h.obj("head", bo, (0, -.2, .06))
    for s, x in (("R", -1), ("L", 1)):
        w = M(4); w.ball((x*.010, .02, .0), .165, W, (.20, 1.15, .66), 2, mat="wing", tex="fur")
        for k in range(4): w.loft(tube([(x*.022, .06, .02-.040*k), (x*.024, .25+.02*k, -.02-.034*k), (x*.010, .37-.03*k, -.06-.022*k)], [(.030, .008), (.027, .007), (.005, .003)], 5), (G, W, D, G)[k], "wing", tex="fur")
        w.obj("wing"+s, bo, (x*.135, -.02, .05)); l = M(5); l.loft(tube([(0, 0, .04), (0, .010, -.06), (0, .020, -.15)], [.052, .036, .016], 7), W, "body", tex="fur"); l.loft(tube([(0, .018, -.13), (0, .030, -.33), (0, .0, -.60)], [.012, .018, .011], 6), Y, tex="scales")
        for a in (-26, 0, 26): l.loft(tube([(0, .005, -.600), (math.sin(math.radians(a))*.12, -.115, -.604)], [.011, .005], 5), Y, tex="scales")
        l.loft(tube([(0, .0, -.600), (0, .075, -.604)], [.010, .005], 5), Y, tex="scales"); l.obj("leg"+("0" if x < 0 else "1"), root, (x*.07, 0, .61))
    return root
def moth():
    """Moths have eaten a good many clothes over the years, and kept the buttons."""
    K = "#2e2228"; root = empty("root"); m = M()
    trunk(m, [(-.02, .0, .034, .032, .032), (.05, -.004, .036, .034, .034), (.12, -.010, .029, .027, .027), (.19, -.020, .017, .016, .016), (.225, -.026, .004, .004, .004)], lambda k, i: "#7a6454" if k % 2 else "#4a3a34", n=9)
    trunk(m, [(-.13, .004, .020, .020, .020), (-.10, .006, .044, .042, .040), (-.04, .004, .047, .044, .042), (.01, .0, .032, .030, .030)], "#efe2c8", n=10); hang(m, [(math.cos(a)*.040, -.005, .004+math.sin(a)*.038, math.cos(a), .8) for a in [k*math.tau/9 for k in range(9)]], .035, ["#efe2c8", "#dccaa8"], spread=.016)
    m.ball((0, -.145, .004), .034, "#4a3a34", (1, .95, .95), 2, tex="fur"); [m.ball((s*.026, -.158, .010), .015, "#15110f", (.8, 1, 1), 1) for s in (-1, 1)]
    for s in (-1, 1):
        m.loft(tube([(s*.012, -.165, .026), (s*.040, -.225, .060), (s*.085, -.265, .062), (s*.110, -.262, .040)], [.0045, .004, .0035, .002], 4), K); [m.box((s*(.040+.018*k), -.232-.008*k, .060), (.004, .034-.004*k, .003), K, (0, 0, s*(50-10*k)), ghost=True) for k in range(4)]
        for y in (-.09, -.05, .0): m.loft(tube([(s*.030, y, -.025), (s*.070, y-.01, -.030), (s*.085, y-.015, -.070)], [.006, .005, .002], 4), K)
    bo = m.obj("body", root, (0, 0, .9))
    FORE = [(.0, -.045), (.05, -.13), (.13, -.215), (.22, -.265), (.30, -.275), (.350, -.245), (.362, -.185), (.338, -.115), (.285, -.055), (.205, -.012), (.11, .012), (.0, .020)]; HIND = [(.0, -.005), (.10, .000), (.19, .020), (.250, .070), (.272, .135), (.255, .205), (.205, .262), (.145, .275), (.085, .235), (.040, .160), (.0, .080)]
    for s, x in (("L", 1), ("R", -1)):
        w = M(6); w.ao = .3; lift = lambda px: .30*px*px
        def plate(pts, z, col, mat, grow=1.0, thick=.007):
            cx = sum(p[0] for p in pts)/len(pts); cy = sum(p[1] for p in pts)/len(pts); q = [(cx+(a-cx)*grow, cy+(b-cy)*grow) for a, b in pts]; n = len(q); up = [(x*a, b, lift(a)+z+thick) for a, b in q]; dn = [(x*a, b, lift(a)+z) for a, b in q]
            w._add([(x*cx, cy, lift(cx)+z+thick)]+up+[(x*cx, cy, lift(cx)+z)]+dn, [(0, 1+k, 1+(k+1) % n) for k in range(n)]+[(n+1, n+2+(k+1) % n, n+2+k) for k in range(n)]+[(1+k, n+2+k, n+2+(k+1) % n, 1+(k+1) % n) for k in range(n)], col, mat, tex="fur")
        def button(a, b, r, z):
            z += lift(a); w.cyl((x*a, b, z), r, r, .010, W, 12, mat="wing", tex="flat"); w.ring((x*a, b, z+.006), r*.86, r*.16, G, 12, 4, mat="wing", tex="flat"); [w.box((x*(a+dx*r*.30), b+dy*r*.30, z+.006), (r*.22, r*.22, .006), K) for dx in (-1, 1) for dy in (-1, 1)]
        plate(HIND, -.010, K, "vc", 1.07, .005); plate(HIND, -.006, G, "body", .96, .006); plate(FORE, .000, K, "vc", 1.055, .005); plate(FORE, .004, W, "body", .965, .006); plate(HIND, -.014, D, "body", .95, .005); plate(FORE, -.004, D, "body", .955, .005); [w.ball((x*a_, b_, lift(a_)+z_), r_, W, (1, 1, .16), 2, mat="wing", tex="flat") for a_, b_, z_, r_ in ((.215, -.130, -.003, .034), (.165, .150, -.013, .028))]
        for k in range(4): a = .30-.052*k; w.ball((x*(a+.030), -.232+.030*k*(k > 0)-.012*(k == 3), lift(a)+.012), .013, W, (1, 1, .4), 1, mat="wing")
        for k in range(4): a = math.radians(-20+34*k); w.ball((x*(.165+math.cos(a)*.082), .150+math.sin(a)*.092, lift(.2)+.002), .011, W, (1, 1, .4), 1, mat="wing")
        [w.loft(tube([(x*.03, -.02, .012), (x*(ex*.5), ey*.55, lift(ex*.5)+.012), (x*ex, ey, lift(ex)+.010)], [.004, .0035, .0015], 4), K) for ex, ey in ((.20, -.24), (.32, -.20), (.30, -.09))]
        button(.215, -.130, .040, .012); button(.165, .150, .034, .000); w.obj("wing"+s, bo, (x*.01, 0, .01))
    return root
def newt():
    root = empty("root"); m = M(); R = RND(5)
    trunk(m, [(-.32, .0, .058, .046, .044), (-.22, .0, .100, .070, .056), (-.05, .0, .128, .086, .062), (.12, .0, .112, .076, .058), (.25, .0, .070, .058, .046), (.31, .0, .045, .044, .036)], lambda k, i: G if i in (0, 5) else W, "body", tex="scales", n=12); m.ball((0, -.02, -.022), .115, "#efe0b8", (.92, 2.1, .42), 2, tex="flat")
    for k in range(11): a = R.uniform(.35, 2.79); y = -.22+.044*k; r = lerp_(y, ((-.32, .05), (-.05, .128), (.31, .045))); m.ball((math.cos(a)*r*.96, y, math.sin(a)*r*.68), R.uniform(.012, .021), W, (1, 1.2, .5), 1, mat="wing")
    crest(m, [(-.24+.058*k, .050+.026*math.sin((k+1)/10*math.pi), .090, .040+.018*math.sin((k+1)/10*math.pi)) for k in range(9)]); bo = m.obj("body", root, (0, 0, .13))
    h = M(3); trunk(h, [(.06, .0, .062, .048, .044), (-.04, .004, .098, .060, .052), (-.13, .0, .096, .050, .046), (-.19, -.006, .066, .034, .034), (-.215, -.010, .030, .016, .018)], lambda k, i: G if 6 <= i <= 10 else W, "body", tex="scales", n=12)
    for s in (-1, 1): h.ball((s*.062, -.080, .046), .032, W, (1, 1, .95), 2, mat="wing"); h.ball((s*.076, -.094, .054), .020, "#15110f", (.9, 1, 1), 1); h.ball((s*.080, -.106, .062), .006, "#f6f0e0", sub=1); h.ball((s*.018, -.212, .004), .005, "#2a2020", sub=1)
    h.loft(tube([(math.sin(math.radians(a))*.088, -.085-math.cos(math.radians(a))*.128, -.012+.012*abs(math.sin(math.radians(a)))) for a in range(-70, 71, 20)], [.0045]*8, 4), "#2a2020"); h.obj("head", bo, (0, -.28, .02))
    t = M(4); t.loft(tube([(0, -.03, 0), (0, .12, .0), (.030, .28, -.005), (.010, .44, -.010), (-.040, .57, -.012)], [(.048, .044), (.036, .046), (.022, .040), (.012, .026), (.002, .005)], 9), lambda k, i: W if k < 3 else G, "body", tex="scales"); crest(t, [(.0+.075*k, .036-.004*k, .10, .044-.005*k) for k in range(6)]); t.obj("tail", bo, (0, .28, 0))
    for i, (x, y) in enumerate(((-1, -.17), (1, -.17), (-1, .19), (1, .19))):
        b = -1 if i < 2 else 1; l = M(i); l.loft(tube([(0, 0, .0), (x*.085, b*.018, .006), (x*.125, b*.010, -.050), (x*.130, 0, -.096)], [.031, .025, .019, .016], 7), W, "body", tex="scales"); [l.loft(tube([(x*.130, 0, -.098), (x*(.130+math.sin(math.radians(a))*.055), -math.cos(math.radians(a))*.055, -.102)], [.010, .006], 5), G, "body") for a in (-40, -8, 24, 56)]; l.obj(f"leg{i}", root, (x*.090, y, .11))
    return root
def monkey():
    """The helmet belongs to the expedition. It has made that clear, and so has the expedition."""
    F_ = "#e0b890"; F2 = "#c89a72"; root = empty("root"); m = M()
    m.loft(tube([(0, .05, -.22), (0, .05, -.14), (0, .035, -.02), (0, .0, .10), (0, -.015, .20), (0, -.015, .27)], [(.105, .095), (.155, .135), (.165, .140), (.160, .125), (.130, .105), (.065, .065)], 12), W, "body", tex="fur"); m.ball((0, -.060, -.02), .125, F_, (.86, .72, 1.28), 2, tex="flat")
    hang(m, [(math.cos(a)*.150, -.015+math.sin(a)*.115, .215, math.cos(a), math.sin(a)) for a in [k*math.tau/12 for k in range(12)]], .11, [W, G], "body", spread=.040); bo = m.obj("body", root, (0, 0, .46))
    h = M(3); h.ball((0, .010, .105), .150, W, (1, 1, 1), 2, mat="body", tex="fur"); h.ball((0, -.060, .092), .118, F_, (1.04, .80, .98), 2, tex="flat"); h.ball((0, -.140, .040), .072, F_, (1.25, .95, .88), 2, tex="flat"); h.ball((0, -.196, .026), .030, "#4a1c1a", (1.25, .55, 1.15), 2); h.ball((0, -.206, .014), .017, "#c8605a", (1.2, .5, .7), 1)
    [h.ball((s*.018, -.206, .066), .007, "#3a241c", sub=1) for s in (-1, 1)]; eyes(h, .046, -.138, .118, .019, "#17120e", "#f8f2e4"); h.loft(tube([(-.085, -.120, .158), (0, -.158, .152), (.085, -.120, .158)], [.014, .017, .014], 6), W, "body", tex="fur")
    for s in (-1, 1): h.ball((s*.150, .010, .100), .052, W, (.45, 1, 1.1), 1, mat="body", tex="fur"); h.ball((s*.160, -.006, .100), .038, F_, (.4, 1, 1.1), 1); hang(h, [(s*(.128-.018*k), -.050-.024*k, .040-.014*k, s, -.5) for k in range(4)], .085, [W, G], "body", spread=.024)
    T_ = "#d8c69c"; tilt = lambda r: [Vector((p.x, p.y, p.z+.10*p.x-.10*p.y)) for p in r]; h.loft([tilt(oval((0, .0, z), a, b, 16)) for z, a, b in ((.168, .205, .235), (.176, .212, .242), (.190, .168, .178), (.245, .150, .158), (.290, .110, .116), (.312, .050, .054))], T_, tex="cloth"); h.loft([tilt(oval((0, .0, z), a, b, 16)) for z, a, b in ((.186, .176, .186), (.212, .166, .176))], "#8a5038", tex="cloth"); h.ball((0, .0, .315), .016, "#8a5038", sub=1)
    h.obj("head", bo, (0, -.05, .24)); t = M(4); t.loft(tube(bend([(0, 0, 0), (0, .16, -.09), (0, .34, -.06), (0, .46, .10), (0, .45, .28), (0, .34, .35), (0, .25, .27)], 2), ease([.034, .032, .030, .028, .026, .022, .012], 2), 8), lambda k, i: W if k < 9 else G, "body", tex="fur"); t.obj("tail", bo, (0, .14, -.14))
    for i, x in enumerate((-1, 1)):
        a = M(i); a.ball((0, 0, .020), .062, W, (.95, 1, 1), 2, mat="body", tex="fur"); a.loft(tube([(0, 0, .035), (x*.045, .010, -.08), (x*.055, .0, -.20), (x*.040, -.030, -.33), (x*.020, -.055, -.45)], [.052, .050, .044, .040, .034], 8), W, "body", tex="fur"); a.ball((x*.018, -.070, -.488), .040, F2, (1, 1.15, .85), 2, tex="flat"); [a.loft(tube([(x*.018+dx, -.090, -.492), (x*.018+dx*1.4, -.120, -.512)], [.012, .008], 5), F2) for dx in (-.022, 0, .022)]; a.obj(f"leg{i}", root, (x*.185, -.02, .56))
        l = M(i+2); l.loft(tube([(0, .0, .03), (x*.030, -.060, -.07), (x*.030, -.030, -.16), (x*.022, .005, -.225)], [.078, .062, .044, .036], 8), W, "body", tex="fur"); l.ball((x*.022, -.055, -.250), .046, F2, (1, 1.9, .58), 2, tex="flat"); [l.ball((x*.022+dx, -.140, -.256), .014, F2, (1, 1.4, .8), 1) for dx in (-.026, 0, .026)]; l.obj(f"leg{i+2}", root, (x*.11, .05, .28))
    return root
def croc():
    """From above it's a log. It has worked hard at being a log."""
    c = "#5f7040"; d = "#46542f"; b = "#c2b884"; BK = "#6a5238"; B2 = "#54402c"; root = empty("root"); m = M()
    ROWS = [(-.84, .0, .19, .12, .10), (-.62, .01, .32, .165, .14), (-.25, .02, .415, .195, .17), (.15, .02, .420, .195, .17), (.50, .01, .33, .165, .14), (.74, .0, .21, .13, .11)]
    trunk(m, ROWS, lambda k, i: b if 8 <= i <= 11 else (d if 1 <= i <= 4 else c), tex="scales", n=14); back = []
    for y, z, rx, u, dn in ROWS: back.append([Vector((math.cos(a)*rx*1.02, y*1.0, z+math.sin(a)*u*1.10+.012)) for a in [math.radians(28+124*k/7) for k in range(8)]]+[Vector((math.cos(a)*rx*.90, y, z+math.sin(a)*u*.86)) for a in [math.radians(152-124*k/7) for k in range(8)]])
    m.loft(back, lambda k, i: BK if i % 3 else B2, tex="bark")
    for s in (-1, 1): crest_ = [(-.66+.165*k, .19+.035*math.sin((k+1)/9*math.pi)) for k in range(8)]; [m._add([(s*.15-.035, y, z-.02), (s*.15+.035, y, z-.02), (s*.15, y+.14, z-.02), (s*.15, y+.09, z+.065)], [(0, 1, 3), (1, 2, 3), (2, 0, 3)], B2, tex="bark", ghost=True) for y, z in crest_]
    m.loft(tube([(.22, -.20, .16), (.30, -.26, .28), (.33, -.30, .40)], [.055, .046, .040], 8), BK, tex="bark"); m.ball((.331, -.302, .402), .038, "#cda878", (1, 1, .3), 2, tex="flat"); m.loft(tube([(.29, -.25, .27), (.40, -.22, .34)], [.016, .008], 5), BK, tex="bark"); [m.ball((.43+.05*k, -.21-.05*k, .36+.03*k), .050, "#7a9a48", (1.3, .7, .25), 1, rot=(20*k, -20, 30*k), tex="leaves") for k in range(2)]
    for x, y, z, r in ((-.30, .10, .135, .13), (-.18, .34, .175, .10), (.20, .28, .165, .12)): m.ball((x, y, z), r, "#6f8a48", (1, 1.2, .35), 2, .06, tex="grass")
    for x, y, z, r in ((-.375, -.16, .10, .055), (-.390, -.06, .07, .042), (-.360, -.26, .06, .036)): m.ball((x, y, z), r, "#c87a4a", (1.1, 1.1, .45), 2, tex="flat"); m.ball((x+.01, y, z-.014), r*.8, "#ead8b8", (1.1, 1.1, .30), 1, tex="flat")
    bo = m.obj("body", root, (0, 0, .34)); h = M(3)
    trunk(h, [(.12, .01, .185, .12, .09), (-.02, .04, .215, .13, .09), (-.18, .03, .180, .105, .08), (-.36, .0, .130, .070, .062), (-.62, -.012, .105, .052, .050), (-.88, -.010, .110, .054, .048), (-1.00, -.012, .085, .044, .042), (-1.05, -.016, .035, .020, .022)], lambda k, i: b if 8 <= i <= 11 else (d if 2 <= i <= 4 else c), tex="scales", n=14)
    for s in (-1, 1):
        h.ball((s*.115, -.085, .135), .066, c, (1, 1.15, .95), 2, tex="scales"); h.ball((s*.140, -.115, .150), .043, "#e8c030", sub=2); h.box((s*.150, -.156, .152), (.012, .010, .056), "#15110f", (0, 0, s*14)); h.ball((s*.036, -.965, .040), .026, d, (1, 1.1, .8), 1, tex="scales"); h.ball((s*.038, -.985, .050), .010, "#15110f", sub=1)
        for k in range(8): h.cyl((s*(.132-.004*k if k < 6 else .100), -.34-.088*k, -.042), .015, 0, .055+.03*(k in (1, 6)), "#f2ead6", 5, (180, 0, 0), base=True)
    hd = h.obj("head", bo, (0, -.72, .02)); j = M(4); trunk(j, [(.06, .0, .165, .015, .060), (-.18, .0, .135, .012, .055), (-.50, .0, .098, .010, .045), (-.78, .0, .090, .010, .038), (-.88, .0, .040, .008, .018)], lambda k, i: b, tex="scales", n=12); trunk(j, [(.02, .012, .120, .006, .010), (-.40, .010, .082, .006, .010), (-.80, .008, .060, .005, .008)], "#b8605a", tex="flat", n=8)
    [j.cyl((s*(.098-.004*k), -.32-.10*k, .008), .012, 0, .05, "#f2ead6", 5, base=True) for s in (-1, 1) for k in range(5)]; j.obj("jaw", hd, (0, -.10, -.075))
    t = M(5); t.loft(tube([(0, -.04, 0), (0, .28, -.02), (.05, .62, -.07), (.03, 1.00, -.12), (-.06, 1.34, -.15), (-.12, 1.56, -.16)], [(.205, .125), (.160, .120), (.110, .105), (.065, .085), (.030, .050), (.004, .010)], 12), lambda k, i: d if 2 <= i <= 4 else c, tex="scales")
    for k in range(9): y = .06+.155*k; z = .115-.024*k; x = lerp_(y, ((0, 0), (.62, .05), (1.0, .03), (1.34, -.06), (1.56, -.12))); t._add([(x-.022, y, z-.03), (x+.022, y, z-.03), (x, y+.15, z-.04), (x, y+.10, z+.075-.004*k)], [(0, 1, 3), (1, 2, 3), (2, 0, 3)], d, tex="scales", ghost=True)
    t.obj("tail", bo, (0, .70, .02))
    for i, (x, y) in enumerate(((-1, -.44), (1, -.44), (-1, .42), (1, .42))):
        l = M(i); q = -1 if i < 2 else 1; l.loft(tube([(-x*.06, 0, .03), (x*.10, q*.02, .02), (x*.17, q*.01, -.08), (x*.17, -.02, -.20)], [.105, .092, .070, .052], 8), c, tex="scales"); l.ball((x*.18, -.06, -.225), .070, d, (1.05, 1.35, .48), 2, tex="scales"); [l.cyl((x*.18+dx, -.140, -.232), .017, .003, .065, "#2e2a20", 5, (96, 0, -dx*300), base=True) for dx in (-.05, -.017, .017, .05)]; l.obj(f"leg{i}", root, (x*.31, y, .26))
    return root
def T(seed=7): m = M(seed); m.jit = 0; m.share = True; return m
def goose():
    """It has tucked in somebody's napkin. It means to stay for dinner."""
    F = "#f6f3ea"; F2 = "#e6e0d2"; O = "#ee8f28"; root = empty("root"); m = M()
    trunk(m, [(-.34, .05, .050, .06, .07), (-.27, .03, .120, .11, .14), (-.12, .0, .185, .150, .185), (.06, .0, .195, .155, .180), (.22, .03, .150, .130, .125), (.34, .08, .080, .070, .060), (.42, .12, .030, .024, .022)], lambda k, i: "#ffffff" if i < 6 else F2, n=14)
    for r, (y, z, l) in enumerate(((.30, .10, .15), (.33, .125, .17), (.31, .155, .13))):
        for x in (-.06, 0, .06): m.loft(tube([(x*.6, y-.06, z-.03), (x, y+.05, z), (x*1.25, y+l, z+.035)], [(.030, .010), (.032, .008), (.010, .003)], 6), F if r % 2 else F2, tex="fur")
    hang(m, [(math.cos(a)*.17, -.05+.06*k, math.sin(a)*.13-.06, math.cos(a), .1) for k in range(4) for a in (-.35, -.9, -1.57, -2.24, -2.8)], .055, [F, F2], spread=.035, seed=4); bo = m.obj("body", root, (0, 0, .42))
    h = M(3); P_ = bend([(0, .05, -.06), (0, -.04, .06), (0, -.075, .20), (0, -.045, .33), (0, -.040, .44)]); h.loft(tube(P_, ease([.108, .080, .058, .052, .056]), 11), F, tex="fur")
    trunk(h, [(.06, .475, .035, .036, .034), (.02, .485, .066, .058, .054), (-.06, .488, .070, .058, .056), (-.12, .478, .056, .044, .044), (-.15, .470, .042, .030, .032)], F, n=11)
    trunk(h, [(-.135, .470, .043, .034, .026), (-.19, .458, .036, .024, .018), (-.25, .446, .030, .015, .012), (-.285, .440, .016, .009, .008)], O, tex="flat", n=9); trunk(h, [(-.14, .446, .034, .008, .018), (-.20, .438, .028, .006, .012), (-.262, .432, .018, .004, .008)], "#d87a1c", tex="flat", n=8); h.ball((0, -.276, .449), .012, "#3a2a20", (1.1, 1, .6), 1)
    for s in (-1, 1): h.ball((s*.022, -.196, .472), .006, "#8a4a14", sub=1); h.ball((s*.060, -.072, .505), .021, "#fdfbf2", (.6, 1, 1), 2); h.ball((s*.067, -.078, .503), .013, "#15110f", (.7, 1, 1), 1); h.box((s*.060, -.080, .531), (.034, .058, .014), "#8a8474", (24, s*-16, s*10), top=.8)
    # the napkin: a band round the neck, a knot behind, and a corner hanging down the front
    N = lambda k, i: ("#c8413a", "#f6efe0")[(k+i) % 2]; h.loft([[Vector((math.cos(a)*r, -.052+math.sin(a)*r*1.02+dy, z+.018*math.sin(a))) for a in [math.tau*q/16 for q in range(16)]] for z, r, dy in ((.075, .094, .010), (.100, .098, .004), (.128, .086, -.004), (.146, .074, -.008))], N, tex="cloth", caps=(False, False))
    grid = [[Vector((u*(.095-.082*t), -.142-.052*math.sin(t*2.2)-.010*(1-abs(u)), .118-.185*t)) for u in (-1, -.5, 0, .5, 1)] for t in (0, .22, .44, .66, .86, 1)]
    for r in range(5):
        for c in range(4): a, b, c2, d2 = grid[r][c], grid[r][c+1], grid[r+1][c+1], grid[r+1][c]; bk = Vector((0, .008, 0)); h._add([a, b, c2, d2, a+bk, b+bk, c2+bk, d2+bk], [(3, 2, 1, 0), (4, 5, 6, 7)], N(r, c), tex="cloth", ghost=True)
    h.ball((0, .052, .115), .026, "#c8413a", (1.2, .8, 1), 1, tex="cloth"); [h.loft(tube([(s*.01, .060, .118), (s*.055, .090, .140), (s*.080, .100, .095)], [(.012, .008), (.026, .007), (.020, .003)], 6), "#f6efe0" if s < 0 else "#c8413a", tex="cloth") for s in (-1, 1)]
    h.obj("head", bo, (0, -.25, .08))
    for s, x in (("R", -1), ("L", 1)):
        w = M(4); w.ball((x*.012, .05, .0), .175, F2, (.20, 1.35, .68), 2, tex="fur")
        for row, (y0, z0, l, n) in enumerate(((-.08, .055, .20, 5), (.02, .010, .26, 5))):
            for k in range(n): w.loft(tube([(x*(.030+.004*row), y0+.045*k, z0-.030*k+.03), (x*(.036+.004*row), y0+.045*k+l*.6, z0-.030*k), (x*.018, y0+.045*k+l, z0-.030*k+.012)], [(.036, .007), (.032, .006), (.008, .003)], 6), ("#ffffff", F, F2)[(k+row) % 3], tex="fur")
        w.obj("wing"+s, bo, (x*.175, -.04, .05)); l = M(5); l.loft(tube([(0, 0, .05), (0, .008, -.02), (0, .010, -.07)], [.050, .036, .020], 8), F, tex="fur"); l.loft(tube([(0, .010, -.05), (0, .012, -.13), (0, .0, -.236)], [.018, .015, .017], 7), O, tex="scales")
        web = [(0, .03), (-.030, -.01), (-.088, -.108), (-.046, -.098), (0, -.140), (.046, -.098), (.088, -.108), (.030, -.01)]; l._add([(a, b, -.240) for a, b in web]+[(a, b, -.226 if q in (0, 1, 7) else -.233) for q, (a, b) in enumerate(web)], [tuple(range(7, -1, -1)), tuple(range(8, 16))]+[(q, (q+1) % 8, 8+(q+1) % 8, 8+q) for q in range(8)], O, tex="flat")
        [l.loft(tube([(0, .0, -.230), (a, b, -.231)], [.012, .005], 5), "#f4a040", tex="scales") for a, b in ((-.080, -.100), (0, -.130), (.080, -.100))]; l.obj("leg"+("0" if x < 0 else "1"), root, (x*.09, 0, .25))
    return root
def insect_legs(root, at, rows, turns, r, up, down, col, col2, tex="flat", skip=()):
    """Six legs with a thigh, a shin and a foot. rows is how far along the body each pair is; names go up the right side and then the left."""
    per = len(rows)
    for i in range(per*2):
        s = -1 if i < per else 1; k = i % per
        if (i in skip): continue
        l = T(i); l.ball((0, 0, 0), r*1.5, col, sub=2, tex=tex); l.loft(tube(bend([(0, 0, 0), (s*up*.55, 0, up*.62), (s*up, 0, up*.72)], 3), ease([r*1.25, r*1.15, r*.85], 3), 8), col, tex=tex); l.ball((s*up, 0, up*.72), r*1.05, col2, sub=2, tex=tex)
        l.loft(tube(bend([(s*up, 0, up*.72), (s*(up+down*.30), 0, up*.72-down*.45), (s*(up+down*.42), 0, up*.72-down*.92)], 3), ease([r*.85, r*.62, r*.38], 3), 7), col2, tex=tex); l.loft(tube([(s*(up+down*.42), 0, up*.72-down*.92), (s*(up+down*.52), -.02, up*.72-down)], [r*.38, r*.16], 6), col, tex=tex)
        o = l.obj(f"leg{i if per == 3 and not skip else i}", root, (s*at[0], rows[k], at[1])); o.rotation_euler = (0, 0, s*math.radians(turns[k]))
def ant():
    """It's in the band. It has been in the band since it hatched."""
    c = "#8a3520"; d = "#4e1f16"; hi = "#a84a2c"; GD = "#e0b440"; root = empty("root"); m = T(); m.smooth = 80
    trunk(m, [(.10, .02, .030, .03, .03), (.17, .05, .125, .11, .11), (.30, .08, .215, .175, .165), (.44, .08, .235, .190, .180), (.58, .06, .180, .145, .150), (.68, .03, .070, .055, .070), (.71, .02, .015, .012, .015)], lambda k, i: (d if k in (1, 3) else (hi if 2 <= i <= 5 else c)), tex="flat", n=16)
    trunk(m, [(-.24, .02, .045, .04, .04), (-.18, .03, .105, .09, .09), (-.08, .04, .125, .105, .100), (.02, .03, .095, .085, .08), (.08, .03, .045, .045, .045), (.12, .035, .040, .050, .040)], lambda k, i: hi if 3 <= i <= 5 else c, tex="flat", n=14)
    [m.ball((s*.105, -.13, .085), .042, "#c8352c", (1.1, 1.2, .6), 2, tex="cloth") for s in (-1, 1)]; [m.cyl((s*(.105+.028*math.cos(a)), -.13+.034*math.sin(a), .075), .006, .004, .045, GD, 4, (0, s*150, 0), base=True) for s in (-1, 1) for a in (0, 1.2, 2.4, 3.6, 4.8)]
    bo = m.obj("body", root, (0, 0, .42)); h = T(3); h.smooth = 80
    trunk(h, [(.04, .02, .040, .04, .04), (-.02, .04, .125, .105, .10), (-.11, .045, .158, .125, .115), (-.20, .03, .125, .095, .095), (-.26, .01, .060, .045, .050)], lambda k, i: hi if 3 <= i <= 5 else c, tex="flat", n=14)
    for s in (-1, 1):
        h.ball((s*.118, -.150, .075), .042, "#14100e", (.75, 1, 1.15), 2); h.ball((s*.138, -.172, .096), .011, "#f4efe0", sub=1); h.loft(tube(bend([(s*.055, -.235, .0), (s*.125, -.320, -.030), (s*.060, -.410, -.035)], 3), ease([.030, .024, .004], 3), 7), d, tex="flat")
        h.loft(tube(bend([(s*.050, -.200, .115), (s*.115, -.255, .245), (s*.165, -.370, .270), (s*.180, -.440, .235)], 3), ease([.013, .011, .011, .014], 3), 6), d, tex="flat")
    # the cap: a shako with a badge, a peak and a plume
    tilt = (-10, 0, 0); h.loft([oval((0, -.055+.02*(z-.13), z), r, r, 14, tilt=tilt) for z, r in ((.130, .100), (.150, .104), (.152, .098), (.285, .108), (.300, .112), (.302, .100))], lambda k, i: GD if k in (0, 3) else "#c8352c", tex="cloth"); h.loft([[Vector((math.cos(a)*r, -.060+math.sin(a)*r*1.15, z)) for a in [math.radians(q) for q in range(200, 341, 20)]] for r, z in ((.096, .150), (.150, .128))], "#1c1a22", closed=False, tex="metal")
    h.ball((0, -.160, .225), .030, GD, (1, .35, 1.2), 2, tex="metal"); h.loft(tube(bend([(0, -.140, .285), (0, -.130, .370), (0, -.070, .450), (0, -.010, .440)], 3), ease([.016, .040, .034, .006], 3), 8), "#f4efe0", tex="fur"); h.obj("head", bo, (0, -.26, .04))
    # what it plays
    q = T(4); q.cyl((0, 0, 0), .150, .150, .150, "#f0e6cc", 18, (0, 0, 0), base=True, tex="planks"); [q.ring((0, 0, z), .152, .014, GD, 18, 5, tex="metal") for z in (.010, .140)]; q.cyl((0, 0, .150), .140, .140, .004, "#fbf6e8", 18, base=True)
    for k in range(9): a = k*math.tau/9; b = a+math.tau/18; q.loft(tube([(math.cos(a)*.156, math.sin(a)*.156, .130), (math.cos(b)*.156, math.sin(b)*.156, .020)], [.005, .005], 4), "#c8352c"); q.loft(tube([(math.cos(b)*.156, math.sin(b)*.156, .020), (math.cos(a+math.tau/9)*.156, math.sin(a+math.tau/9)*.156, .130)], [.005, .005], 4), "#c8352c")
    [(q.cyl((s*-.10, -.03, .165+.012*(s > 0)), .009, .007, .24, "#c89a5a", 6, (0, s*88, 28), base=True), q.ball((s*.128, .035+.09*(s < 0)-.045, .170+.012*(s > 0)), .016, "#c89a5a", sub=1)) for s in (-1, 1)]; q.obj("hat", bo, (0, .36, .245))
    insect_legs(root, (.085, .43), (-.13, 0, .13, .26), (-36, 0, 34, 60), .024, .22, .56, d, c, skip=(3, 7)); return root
def glass_beetle():
    """Its shell is a window. Somebody leaded it, a long time ago, and it grew."""
    LEAD = "#24302e"; PANE = ("#7ad0c8", "#a8e8dc", "#e8c860", "#5aa8c0", "#d8f4ec", "#e08a5a", "#8ad0a0"); root = empty("root"); m = T(); m.ao = .4; m.ball((0, .10, -.04), .40, LEAD, (1.02, 1.24, .52), 2)
    U = 7; VV = 6; pt = lambda s, u, v, g=0: Vector((s*(.018+math.sin(math.pi*.5*v/VV)*(.47+g)*math.sin(math.pi*(.10+.86*u/U))**.62), .10-(.56+g)*math.cos(math.pi*(.06+.90*u/U)), .02+(.36+g)*math.cos(math.pi*.5*v/VV)*math.sin(math.pi*(.10+.86*u/U))**.5))
    for s in (-1, 1):
        for u in range(U):
            for v in range(VV): q = [pt(s, u, v), pt(s, u+1, v), pt(s, u+1, v+1), pt(s, u, v+1)]; m._add(q if s > 0 else q[::-1], [(0, 1, 2, 3)], PANE[(u*3+v*5+(u*v) % 4) % 7], tex="flat", lit=True)
        for u in range(U+1): m.loft(tube([tuple(pt(s, u, v, .004)) for v in range(VV+1)], [.013]*(VV+1), 5), LEAD, tex="metal", ghost=True)
        for v in range(VV+1): m.loft(tube([tuple(pt(s, u, v, .004)) for u in range(U+1)], [.013 if v else .020]*(U+1), 5), LEAD, tex="metal", ghost=True)
        [m.ball(tuple(pt(s, 1+3*k, 1, .010)), .055, "#ffffff", (1, 1.5, .35), 1, mat="flame") for k in (0, 1)]
    trunk(m, [(-.62, .0, .12, .10, .10), (-.54, .02, .27, .20, .16), (-.42, .02, .34, .25, .20), (-.36, .02, .32, .24, .20)], lambda k, i: "#8ad8cc" if 2 <= i <= 5 else "#3a5a56", tex="flat", n=16); bo = m.obj("body", root, (0, 0, .4))
    h = T(3); trunk(h, [(.06, .0, .13, .11, .10), (-.06, .02, .18, .14, .12), (-.17, .0, .13, .10, .09), (-.22, -.01, .06, .05, .05)], lambda k, i: "#8ad8cc" if 3 <= i <= 5 else "#3a5a56", tex="flat", n=14)
    for s in (-1, 1): h.loft(tube(bend([(s*.075, -.18, -.02), (s*.190, -.32, -.03), (s*.170, -.46, .0), (s*.060, -.54, .03)], 3), ease([.048, .040, .026, .004], 3), 8), LEAD, tex="metal"); h.ball((s*.130, -.130, .070), .042, "#ffcf4a", sub=2, mat="flame"); h.loft(tube(bend([(s*.07, -.17, .09), (s*.17, -.28, .20), (s*.27, -.30, .19)], 3), ease([.012, .010, .018], 3), 6), LEAD, tex="metal")
    h.loft(tube(bend([(0, -.15, .11), (0, -.24, .27), (0, -.20, .44)], 4), ease([.055, .036, .004], 4), 9), lambda k, i: "#d8f4ec" if k % 2 else "#8ad8cc", tex="flat"); h.obj("head", bo, (0, -.56, .0))
    insect_legs(root, (.30, .30), (-.26, .02, .30), (-26, 0, 26), .036, .20, .46, LEAD, "#3a5a56", tex="metal"); return root
def glass_viper():
    """It was a necklace. The clasp is still on the end."""
    B_ = ("#c8f4ec", "#5ab8c8", "#e8c860", "#8ad8cc", "#d88a9a", "#a8d0f0"); GD = "#d8b04a"; root = empty("root"); m = T(); m.smooth = 80
    P_ = bend([(.0, -.32, .10), (.10, -.18, .095), (.14, .0, .085), (.05, .15, .080), (-.09, .25, .080), (-.16, .39, .080), (-.08, .54, .080)], 2)
    for i, p in enumerate(P_): r = .108-.0032*i; m.ball(p, r*(1 if i % 2 == 0 else .74), B_[(i//2*2+i) % 6], (1, 1, .92), 2, tex="flat"); m.ball((p[0]-.02, p[1]-.02, p[2]+r*.70), r*.24, "#ffffff", (1.3, 1, .5), 1, mat="flame")
    for a, b in zip(P_, P_[1:]): A, B2 = Vector(a), Vector(b); d = B2-A; an = math.degrees(math.atan2(d.x, -d.y)); m.ring(tuple((A+B2)/2), .050, .016, GD, 12, 5, (90, 0, an), tex="metal")
    for k in range(4): z = .16+.085*k; y = -.34-.045*k; m.ball((0, y, z), .082-.006*k, B_[(k*2+1) % 6], sub=2, tex="flat"); m.ring((0, y-.022, z+.043), .048, .014, GD, 12, 5, (28, 0, 0), tex="metal")
    fan = [(-.050, -.10), (.050, -.10), (.170, .02), (.215, .16), (.170, .30), (.075, .37), (-.075, .37), (-.170, .30), (-.215, .16), (-.170, .02)]; T_ = lambda x, z, y=0: Vector((x, -.44+y-.40*z+.9*x*x, .32+z*.92)); mid = T_(0, .14)
    for k in range(10): a, b = fan[k], fan[(k+1) % 10]; bk = Vector((0, .018, .008)); m._add([mid, T_(*a), T_(*b), mid+bk, T_(*a)+bk, T_(*b)+bk], [(0, 2, 1), (3, 4, 5)], ("#8ad8cc", "#c8f4ec", "#e8c860", "#5ab8c8", "#d8f4ec")[k % 5], tex="flat", lit=True); m.loft(tube([tuple(mid+bk*.5), tuple(T_(*a)+bk*.5)], [.008, .007], 5), GD, tex="metal"); m.loft(tube([tuple(T_(*a)+bk*.5), tuple(T_(*b)+bk*.5)], [.011, .011], 5), GD, tex="metal")
    bo = m.obj("body", root, (0, 0, .02)); h = T(3); h.smooth = 80
    trunk(h, [(.06, .02, .045, .04, .04), (.0, .03, .100, .070, .060), (-.09, .03, .122, .076, .062), (-.18, .02, .092, .056, .046), (-.25, .01, .055, .034, .030), (-.275, .008, .020, .014, .014)], lambda k, i: "#8ad8cc" if 2 <= i <= 4 else "#c8f4ec", tex="flat", n=14); trunk(h, [(.0, -.045, .080, .014, .020), (-.12, -.048, .076, .012, .018), (-.23, -.040, .034, .008, .012)], "#5aa8a8", tex="flat", n=10)
    for s in (-1, 1): h.ball((s*.080, -.130, .072), .032, "#ff7a3a", sub=2, mat="flame"); h.box((s*.084, -.160, .074), (.010, .012, .044), "#2a1a14"); h.box((s*.078, -.128, .100), (.060, .080, .014), GD, (0, s*-18, s*8), tex="metal"); h.cyl((s*.034, -.226, -.018), .012, 0, .085, "#ffffff", 6, (180, 0, 0), base=True)
    h.loft(tube(bend([(0, -.255, -.026), (0, -.330, -.034), (0, -.390, -.020)], 3), ease([.012, .009, .006], 3), 5), "#d8405a"); [h.loft(tube([(0, -.385, -.020), (s*.030, -.430, -.006)], [.006, .002], 4), "#d8405a") for s in (-1, 1)]; h.obj("head", bo, (0, -.54, .53))
    t = T(5); t.smooth = 80; Q = [(math.sin(i*.62)*.085, .06+i*.072, 0) for i in range(11)]
    for i, p in enumerate(Q): r = .080-.0048*i; t.ball(p, r*(1 if i % 2 else .76), B_[(i*2+1) % 6], (1, 1, .92), 2, tex="flat")
    x, y, _ = Q[-1]; t.cyl((x, y+.02, 0), .018, .018, .05, GD, 8, (-90, 0, 0), base=True, tex="metal"); t.ring((x, y+.115, 0), .046, .012, GD, 16, 6, tex="metal"); t.ball((x+.046, y+.115, 0), .016, GD, sub=1, tex="metal"); t.obj("tail", bo, (-.05, .60, .07)); return root
def attic_spider(): return spider("#dfe8ee", "#a8c4d6", "#7fa8c8", "#c8dcea")
def ridge_drake(): return drake(True)
def snow_bear(): return bear(False)
def barrow_hog(): return boar(True)
MORE = dict(rat=rat, chicken=hen, cow=cow, spider=spider, attic_spider=attic_spider, shade=shade_lamp, owed=owed, golem=golem, auditor=auditor, waxman=waxman, drake=drake, ridge_drake=ridge_drake, crab=crab, crab_castle=crab_castle, crab_cairn=crab_cairn, castle=castle, cairn=cairn,
    bear=bear, snow_bear=snow_bear, boar=boar, barrow_hog=barrow_hog, lynx=cat, mole=mole, mammoth=mammoth, bird=bird, critter=critter, hopper=hopper, frog=frog, slime=slime, crawler=hobnail, heron=heron, butterfly=moth, newt=newt, monkey=monkey, croc=croc, goose=goose, ant=ant, glass_beetle=glass_beetle, glass_viper=glass_viper)
if __name__ == "__main__":
    for n, f in MORE.items():
        if len(sys.argv) > 1 and n not in sys.argv[1].split(","): continue
        reset(); r = f(); t = sum(len(p.vertices)-2 for o in bpy.data.objects if o.type == "MESH" for p in o.data.polygons); export([r], f"{OUT}/char_{n}.glb"); bpy.ops.wm.save_as_mainfile(filepath=f"{ROOT}/assets_src/char_{n}.blend"); print("BEAST", n, t, "triangles", flush=True)
