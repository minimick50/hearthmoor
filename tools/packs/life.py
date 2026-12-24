"""Small life: what people hold up against the weather, a lantern for the dark, and the sparrows. Run: blender-python tools/packs/life.py [name,...]
What is carried has its handle at the origin, standing straight up."""
import sys, os, math; sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
if __name__ == "__main__":
    from build_beasts import *
    WOOD = "#7a5232"; IRON = "#34333e"
    def new(seed=3): m = M(seed); m.jit = .006; m.smooth = 40; return m
    def shaft(m, top): m.cyl((0, 0, -.16), .011, .011, top+.16, WOOD, 6, base=True, tex="grain"); m.ring((.028, 0, -.17), .030, .010, WOOD, 8, 5, (90, 0, 0), arc=.6, tex="grain")
    def brolly(a, b, trim):
        m = new(); shaft(m, .72); n = 8; top = .72; prof = [(.02, .02), (.20, -.02), (.40, -.10), (.545, -.225)]
        for i in range(n):
            t0, t1 = 2*math.pi*i/n, 2*math.pi*(i+1)/n; col = a if i % 2 else b
            for k in range(len(prof)-1):
                (r0, z0), (r1, z1) = prof[k], prof[k+1]; sag = lambda r, z: z-(.035 if r > .5 else 0); mid = (t0+t1)/2
                P = lambda r, z, t, s=1.0: Vector((math.cos(t)*r*s, math.sin(t)*r*s, top+z))
                q = [P(r0, z0, t0), P(r1, z1, t0), P(r1, z1+(.030 if r1 > .5 else 0), mid, .955), P(r1, z1, t1), P(r0, z0, t1)]
                m._add([tuple(v) for v in q], [(0, 1, 2, 3, 4)], col, "vc", tex="cloth"); m._add([(v.x*.985, v.y*.985, v.z-.012) for v in q], [(4, 3, 2, 1, 0)], shade(col, .72), "vc", tex="cloth")
            m.loft(tube([(math.cos(t0)*r, math.sin(t0)*r, top+z-.012) for r, z in prof], [.005]*4, 4), IRON); m.ball((math.cos(t0)*.55, math.sin(t0)*.55, top-.23), .014, trim, (1, 1, 1), 1)
        m.cyl((0, 0, top), .012, .004, .09, trim, 6, base=True); return m
    def leaf():
        """Rhubarb. It is the biggest thing in the garden and it was free."""
        m = new(); G1 = "#5f8f3a"; G2 = "#76a848"; m.loft(tube([(0, 0, -.20), (.01, 0, .28), (.02, .03, .62)], [.020, .018, .012], 7), "#b8485a", tex="flat"); n = 14; rim = []
        for i in range(n): t = 2*math.pi*i/n; r = .50+.07*math.sin(i*2.6)+(.14 if i in (3, 4) else 0); rim.append((math.cos(t)*r+.02, math.sin(t)*r+.05, .62-.16*(r/.5)**2+.03*(i % 2)))
        c = (.02, .03, .65)
        for i in range(n): j = (i+1) % n; m._add([c, rim[i], rim[j]], [(0, 1, 2)], [G1, G2][i % 2], "vc", tex="flat"); m._add([(p[0], p[1], p[2]-.012) for p in (c, rim[j], rim[i])], [(0, 1, 2)], "#48702c", "vc", tex="flat")
        for i in range(0, n, 2): m.loft(tube([c, tuple(c[k]+(rim[i][k]-c[k])*.8+(.012 if k == 2 else 0) for k in range(3))], [.010, .004], 4), "#c8d890")
        return m
    def tray():
        """It keeps off nearly all of it."""
        m = new(); m.lathe([(.0, .0), (.40, .0), (.44, .035), (.455, .035), (.42, -.016), (.0, -.016)], ["#c8a040", "#c8443a", "#e8c860", "#8a6a24", "#8a6a24"], 20, pos=(0, .04, .05), scale=(1.12, .86, 1), rot=(4, 6, 0), tex="metal"); return m
    def lantern():
        m = new(); m.ring((0, 0, -.02), .045, .007, IRON, 10, 5, (90, 0, 0), tex="metal"); m.cyl((0, 0, -.095), .060, .020, .04, IRON, 8, base=True, tex="metal"); m.cyl((0, 0, -.265), .066, .066, .022, IRON, 8, base=True, tex="metal")
        m.cyl((0, 0, -.243), .046, .046, .148, "#ffd98a", 8, base=True, lit=True); [m.cyl((math.cos(a)*.056, math.sin(a)*.056, -.245), .006, .006, .155, IRON, 4, base=True) for a in (.4, 1.97, 3.54, 5.11)]; return m
    def sparrow(pose):
        m = new(); b = "#9a7450"; d = "#6a4a32"; u = "#e8dcc4"
        trunk(m, [(-.052, .010, .012, .014, .012), (-.030, .006, .030, .028, .030), (.004, .0, .036, .032, .034), (.040, -.004, .024, .020, .020), (.062, -.004, .010, .008, .008)], lambda k, i: u if 5 <= i % 10 <= 9 and k < 3 else b, n=10)
        m.ball((0, -.050, .036), .026, d, (.95, 1, .95), 2, tex="fur"); m.ball((0, -.060, .026), .018, u, (1, .9, .7), 1); m.cyl((0, -.070, .034), .008, 0, .020, "#3a3028", 4, (90, 0, 0), base=True); [m.ball((s*.018, -.066, .042), .0045, "#15110f", (1, 1, 1), 1) for s in (-1, 1)]
        m.box((0, .088, .004), (.026, .060, .006), d, (8, 0, 0), top=1.3)
        for s in (-1, 1):
            if pose == 0: m.ball((s*.033, .010, .006), .030, d, (.28, 1.45, .72), 1, tex="fur"); m.cyl((s*.012, -.004, -.052), .003, .003, .024, "#8a6a4a", 4, base=True)
            else: m._add([(s*.026, -.022, .012), (s*.120, -.030, .012+.062*pose), (s*.185, .010, .012+.105*pose), (s*.110, .034, .012+.055*pose), (s*.026, .036, .010)], [(0, 1, 2, 3, 4), (4, 3, 2, 1, 0)], d, "vc", tex="fur")
        return m
    ALL = dict(life_brolly_0=lambda: brolly("#c8443a", "#f0e6cc", "#e0b04a"), life_brolly_1=lambda: brolly("#3a5f9a", "#e8b84a", "#f0e6cc"), life_brolly_2=lambda: brolly("#5a7a4a", "#8a5f9a", "#e0b04a"), life_leaf=leaf, life_tray=tray, life_lantern=lantern,
        life_bird=lambda: sparrow(0), life_bird_up=lambda: sparrow(1), life_bird_down=lambda: sparrow(-1))
    for n, f in ALL.items():
        if len(sys.argv) > 1 and n not in sys.argv[1].split(","): continue
        reset(); m = f(); o = m.obj(n); export([o], f"{OUT}/{n}.glb"); print("MADE", n, m.tris(), "triangles", flush=True)
