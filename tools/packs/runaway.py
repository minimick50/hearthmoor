"""The Runaway Kettle: Dolly, and what lies in her road. Run: blender-python tools/packs/runaway.py [dolly,...]
She faces -Y, like the animals. The game turns wheel0-3, rattles the lid and lifts the whole of her by "body"."""
import sys, os, math; sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
def items(F, G):
    """Things that come out of a tea chest."""
    def teacup(m, a, b):
        m.lathe([(.030, .0), (.036, .012), (.030, .020), (.052, .045), (.072, .080), (.078, .108), (.070, .108), (.050, .060), (.0, .050)], [a, a, a, a, b, a, a, "#7a4a2a"], 14)
        m.ring((.092, 0, .066), .028, .008, a, 10, 5, (90, 0, 0)); m.lathe([(.0, -.012), (.060, -.010), (.105, .006), (.110, .012), (.058, .002), (.0, .002)], [a, a, b, a, a], 16)
        for k in range(5): an = 2*math.pi*k/5; m.ball((math.cos(an)*.066, math.sin(an)*.066, .072), .010, b, (.6, .6, 1), 1)
    def tea_chest(m, a, b):
        m.box((0, 0, .10), (.26, .20, .19), a, tex="boards")
        for x in (-.122, .122):
            for y in (-.092, .092): m.box((x, y, .10), (.026, .026, .20), b, tex="metal")
        for z in (.012, .190): m.box((0, 0, z), (.272, .212, .018), b, tex="metal")
        m.lathe([(.030, .0), (.030, .004), (.0, .004)], "#f0e4c4", 10, pos=(0, -.102, .10), rot=(90, 0, 0))
    F.update(teacup=(teacup, (24, 0, 20)), tea_chest=(tea_chest, (28, 0, 28)))
if __name__ == "__main__":
    from build_beasts import *
    import random; RND = random.Random
    TEAL = "#2f7f86"; DEEP = "#1f5a62"; CREAM = "#f0e6cc"; BRASS = "#e0b04a"; IRON = "#3b3d46"; WOOD = "#8a5a34"; RED = "#c8443a"
    def daisy(m, x, y, z, nx, ny, r=.07):
        """A painted daisy, flat against the side of her."""
        ang = math.degrees(math.atan2(nx, -ny))
        for k in range(6):
            a = math.pi*2*k/6; m.ball((x+ny*-math.cos(a)*r, y+nx*math.cos(a)*r, z+math.sin(a)*r), r*.52, "#fbf6e6", (1.0, .22, 1.0), 1, rot=(0, 0, ang))
        m.ball((x+nx*.012, y+ny*.012, z), r*.46, "#f2b632", (1, .35, 1), 1, rot=(0, 0, ang))
    def dolly():
        root = empty("root"); m = M(3); m.smooth = 50; m.jit = .008
        prof = [(.30, .0), (.62, .05), (.88, .22), (1.0, .48), (1.02, .70), (.94, .98), (.76, 1.22), (.52, 1.36), (.50, 1.40)]
        m.lathe(prof, [IRON, TEAL, TEAL, TEAL, TEAL, TEAL, TEAL, BRASS], 26, pos=(0, 0, .52), tex="metal")
        for z, r in ((.80, .985), (1.44, .985)): m.ring((0, 0, z), r, .035, BRASS, 28, 6, tex="metal")
        for k in range(26): a = 2*math.pi*k/26; m.ball((math.cos(a)*1.015, math.sin(a)*1.015, .80), .028, "#f6d88a", (1, 1, 1), 1)
        for k in range(9):
            a = math.pi*(.30+1.40*k/8)+math.pi/2+math.pi*.0; x, y = math.cos(a), math.sin(a)
            if y > -.72: daisy(m, x*1.02, y*1.02, 1.12+.06*(k % 2), x, y, .085)
        # The face: two portholes with the lamp lit behind them, and a firebox that is not quite shut.
        for s in (-1, 1):
            m.ring((s*.36, -.895, 1.42), .165, .038, BRASS, 18, 6, (78, 0, s*20), tex="metal"); m.ball((s*.355, -.880, 1.42), .150, "#ffe9a8", (1, .30, 1), 2, rot=(0, 0, s*20)); m.ball((s*.33, -.948, 1.40), .060, "#2a1c14", (1, .4, 1.2), 1, rot=(0, 0, s*20))
            m.loft(tube([(s*.20, -.93, 1.64), (s*.36, -.93, 1.69), (s*.50, -.85, 1.63)], [.022, .030, .018], 6), IRON, tex="metal")
        m.box((0, -.985, .92), (.52, .06, .34), IRON, (-8, 0, 0), tex="metal"); m.box((0, -1.02, .92), (.40, .03, .20), "#ff9a3a", (-8, 0, 0)); [m.box((x, -1.042, .92), (.022, .03, .24), IRON, (-8, 0, 0), tex="metal") for x in (-.14, -.05, .05, .14)]
        # The spout goes out over the front and up, and the handle over the top.
        m.loft(tube([(0, -.70, 1.40), (0, -1.06, 1.62), (0, -1.26, 1.96), (0, -1.50, 2.12)], [.24, .17, .12, .10], 12), TEAL, tex="metal"); m.ring((0, -1.50, 2.12), .105, .026, BRASS, 14, 5, (55, 0, 0), tex="metal")
        m.loft(tube([(-.80, .0, 1.62), (-.92, .0, 2.05), (-.60, .0, 2.46), (0, .0, 2.60), (.60, .0, 2.46), (.92, .0, 2.05), (.80, .0, 1.62)], [.045]*7, 8), IRON, tex="metal"); m.loft(tube([(-.40, .0, 2.53), (0, .0, 2.605), (.40, .0, 2.53)], [.072, .080, .072], 8), WOOD, tex="grain")
        # The cart under her, the coal box behind, and a chimney that somebody has knitted a scarf for.
        m.box((0, .12, .40), (1.30, 2.05, .13), WOOD, tex="planks"); m.box((0, -.94, .40), (1.46, .12, .17), RED, tex="planks"); m.box((0, 1.16, .40), (1.46, .12, .17), RED, tex="planks")
        for s in (-1, 1): m.box((s*.60, 1.05, .68), (.08, .62, .46), RED, tex="planks")
        m.box((0, 1.34, .68), (1.28, .08, .46), RED, tex="planks"); R = RND(4)
        for k in range(16): m.ball((R.uniform(-.48, .48), R.uniform(.86, 1.24), .70+R.uniform(0, .16)), R.uniform(.10, .15), R.choice(["#2a2830", "#34323c", "#201e26"]), (1, 1, .8), 1, .25, tex="rock")
        m.cyl((.42, .62, 1.62), .115, .10, 1.02, IRON, 10, tex="metal"); m.ring((.42, .62, 2.62), .125, .035, BRASS, 12, 5, tex="metal")
        for k in range(4): m.ring((.42, .62, 1.90+k*.055), .130, .036, [RED, CREAM][k % 2], 12, 5, tex="cloth")
        m.box((.56, .60, 1.78), (.10, .05, .30), RED, (0, 14, 0), tex="cloth"); m.box((.60, .60, 1.60), (.10, .05, .08), CREAM, (0, 14, 0), tex="cloth")
        bo = m.obj("body", root, (0, 0, 0))
        l = M(5); l.smooth = 50; l.jit = .006; l.lathe([(.50, .0), (.47, .05), (.34, .13), (.14, .18), (.05, .19)], [BRASS, TEAL, TEAL, BRASS], 22, tex="metal"); l.ball((0, 0, .25), .085, RED, (1, 1, 1), 2); l.obj("lid", bo, (0, 0, 1.93))
        for i, (x, y) in enumerate(((-.78, -.66), (.78, -.66), (-.78, .84), (.78, .84))):
            w = M(i); w.ring((0, 0, 0), .33, .050, IRON, 18, 5, (0, 90, 0), tex="metal"); w.ring((0, 0, 0), .285, .038, RED, 18, 5, (0, 90, 0), tex="grain"); w.cyl((-.09, 0, 0), .075, .075, .18, BRASS, 8, (0, 90, 0), tex="metal")
            for k in range(4): w.box((0, 0, 0), (.045, .055, .56), RED, (45*k, 0, 0), tex="grain")
            w.obj(f"wheel{i}", root, (x, y, .37))
        return root
    def ra_rock():
        root = empty("root"); m = M(2); R = RND(7); m.ball((0, 0, .52), .92, "#8f8a86", (1.05, .95, .72), 2, .16, tex="rock")
        for k in range(7): a = k*.9; m.ball((math.cos(a)*1.02, math.sin(a)*.95, .16), R.uniform(.18, .32), R.choice(["#8f8a86", "#a09a92", "#7c7874"]), (1, 1, .75), 1, .2, tex="rock")
        for k in range(9): a = R.uniform(0, 6.28); r = R.uniform(.1, .62); m.ball((math.cos(a)*r, math.sin(a)*r, 1.13-r*.5), R.uniform(.07, .13), "#7f9a4a", (1.3, 1.2, .4), 1, .2, tex="grass")
        m.obj("body", root); return root
    def ra_log():
        root = empty("root"); m = M(2); b = "#7a5636"
        m.loft(tube([(-1.75, .10, .34), (-.9, .0, .36), (.1, -.06, .38), (1.1, .02, .34), (1.7, .10, .30)], [.36, .33, .31, .27, .22], 12), b, tex="bark"); m.lathe([(.30, 0), (.30, .02), (.0, .02)], "#d8b078", 12, pos=(-1.77, .10, .34), rot=(0, -90, 4), tex="grain")
        for k in range(6): a = 1.05*k; m.loft(tube([(-1.66, .10+math.cos(a)*.24, .34+math.sin(a)*.24), (-1.95, .10+math.cos(a)*.52, .34+math.sin(a)*.42), (-2.12, .10+math.cos(a)*.80, max(.05, .34+math.sin(a)*.62))], [.10, .06, .02], 6), "#6a4a30", tex="bark")
        for x, y, z, a in ((.35, -.2, .5, -60), (.95, .2, .5, 50), (1.45, -.1, .4, -30)):
            e = (x+.35, y+math.sin(math.radians(a))*.75, z+.42); m.loft(tube([(x, y*.4, .36), ((x+e[0])/2, (y+e[1])/2, z+.18), e], [.10, .07, .04], 6), b, tex="bark")
            for q in range(4): m.ball((e[0]+(q % 2)*.26-.12, e[1]+(q//2)*.24-.1, e[2]+.05*(q % 3)), .26, ["#7f9a3c", "#8fae48", "#6f8a34"][q % 3], (1.1, 1.1, .8), 1, .25, tex="leaves")
        m.obj("body", root); return root
    def ra_mud():
        root = empty("root"); m = M(2); R = RND(3); ring = lambda r, z: [Vector((math.cos(2*math.pi*i/18)*r*(1.25+.16*math.sin(i*2.1)), math.sin(2*math.pi*i/18)*r*(1+.14*math.cos(i*1.7)), z)) for i in range(18)]
        m.loft([ring(1.18, .015), ring(1.02, .075), ring(.86, .045)], ["#6a4a30", "#55391f"], tex="dirt"); m.loft([ring(.88, .040), ring(.60, .046)], "#4a3520", tex="flat")
        for x, y, a in ((-.4, -.3, 20), (.35, .1, -35), (.0, .55, 70)): m.box((x, y, .10), (1.0, .17, .05), "#a57a4a", (R.uniform(-6, 6), R.uniform(-8, 8), a), tex="planks")
        m.box((.72, -.52, .42), (.06, .06, .86), "#8a5a34", (0, 8, 0), tex="grain"); m.box((.76, -.56, .74), (.62, .04, .30), "#d8b078", (0, 8, 10), tex="planks"); m.obj("body", root); return root
    def ra_dinky():
        """Dolly as she was when she was little: she rides on her own legs."""
        root = empty("root"); m = M(3); m.smooth = 50; m.jit = .004; m.lathe([(.06, .0), (.13, .02), (.165, .09), (.15, .17), (.09, .215), (.085, .222)], [IRON, TEAL, TEAL, TEAL, BRASS], 16, pos=(0, 0, 0), tex="metal"); m.ring((0, 0, .062), .160, .010, BRASS, 16, 5, tex="metal")
        for s in (-1, 1): m.ball((s*.055, -.142, .145), .032, "#ffe9a8", (1, .4, 1), 1); m.ball((s*.052, -.156, .143), .014, "#2a1c14", (1, .5, 1.2), 1)
        m.loft(tube([(0, -.12, .16), (0, -.20, .20), (0, -.245, .265)], [.038, .026, .017], 8), TEAL, tex="metal"); m.loft(tube([(-.13, 0, .18), (-.13, 0, .29), (0, 0, .34), (.13, 0, .29), (.13, 0, .18)], [.010]*5, 6), IRON, tex="metal"); bo = m.obj("body", root, (0, 0, .11))
        l = M(5); l.lathe([(.083, .0), (.055, .03), (.012, .04)], [TEAL, TEAL], 14, tex="metal"); l.ball((0, 0, .052), .016, RED, (1, 1, 1), 1); l.obj("lid", bo, (0, 0, .222))
        for i, (x, y) in enumerate(((-.07, -.06), (.07, -.06), (-.07, .07), (.07, .07))): g = M(i); g.loft(tube([(0, 0, .02), (x*.3, 0, -.05), (x*.2, 0, -.085)], [.018, .015, .013], 6), IRON, tex="metal"); g.ball((x*.2, -.012, -.092), .024, RED, (1, 1.4, .7), 1); g.obj(f"leg{i}", root, (x, y, .112))
        return root
    for n, f in dict(dolly=dolly, ra_rock=ra_rock, ra_log=ra_log, ra_mud=ra_mud, ra_dinky=ra_dinky).items():
        if len(sys.argv) > 1 and n not in sys.argv[1].split(","): continue
        reset(); r = f(); t = sum(len(p.vertices)-2 for o in bpy.data.objects if o.type == "MESH" for p in o.data.polygons); export([r], f"{OUT}/char_{n}.glb"); bpy.ops.wm.save_as_mainfile(filepath=f"{ROOT}/assets_src/char_{n}.blend"); print("MADE", n, t, "triangles", flush=True)
