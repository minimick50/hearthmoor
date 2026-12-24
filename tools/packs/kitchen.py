"""Nobody in Hearthmoor ever made a sword. Smiths make what people need, and people who need to fight something ask for a bigger one.
Run: rm the icons, then blender-python tools/build_items.py 0/1 new"""
import sys, os, math; sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
def items(F, g):
    from blender_lib import shade, tube, dye
    L = g["LONG"]; edge = g["edge"]; iron = g["iron"]; W = "#5a3826"; B = "#d8a848"
    def handle(m, z0, z1, c, w=.036, rivets=3):
        """Two pieces of dark wood with the metal between them, and brass rivets. It gets fatter where the little finger goes."""
        n = 5; m.loft([[((w*(1.0+.28*math.cos(k/(n-1)*math.pi*2)))*math.cos(a), .026*math.sin(a), z0+(z1-z0)*k/(n-1)) for a in [math.tau*i/8 for i in range(8)]] for k in range(n)], W, tex="grain")
        m.box((0, 0, (z0+z1)/2), (w*2.02, .012, z1-z0-.02), edge(c)); [m.ball((0, s*.027, z0+(z1-z0)*(i+.8)/(rivets+.6)), .012, B, (1, .5, 1), 1) for i in range(rivets) for s in (-1, 1)]
        m.box((0, 0, z1+.012), (w*2.3, .050, .036), c); m.ball((0, 0, z0-.008), w*1.15, c, (1, .8, .55), 1)
    def leaf(m, pts, c, t=.022, spine=None):
        """A blade: thick in the middle, thin at the edge, with a stripe of its own colour down the back."""
        m.poly(pts, t, edge(c))
        if spine: m.poly(spine, t+.012, c)
    def paring(m, c, d):
        handle(m, -.13, .11, c, .033, 2); leaf(m, [(-.040, .13), (.050, .13), (.058, .24), (.030, .37), (-.040, .47)], c, .020, [(-.046, .13), (-.022, .13), (-.024, .36), (-.044, .45)])
    F["paring"] = (paring, L)
    def carver(m, c, d):
        handle(m, -.17, .13, c); leaf(m, [(-.046, .16), (.046, .16), (.066, .40), (.066, .68), (.036, .88), (-.050, 1.02)], c, .022, [(-.054, .16), (-.024, .16), (-.022, .74), (-.050, .95)])
        [m.box((.004+.004*i, 0, .30+.13*i), (.016, .028, .075), shade(c, .8), (0, 8, 0)) for i in range(4)]
    F["carver"] = (carver, L)
    def cleaver(m, c, d):
        handle(m, -.26, .28, c, .034, 4); leaf(m, [(-.06, .32), (.30, .30), (.33, .55), (.29, .80), (-.06, .78)], c, .030, [(-.075, .31), (.0, .31), (.0, .785), (-.075, .785)])
        m.poly([(.27, .30), (.31, .30), (.345, .55), (.30, .80), (.265, .80), (.30, .55)], .016, "#eef0f0"); m.cyl((-.012, 0, .70), .030, .030, .050, "#2a2420", 8, (90, 0, 0)); m.ring((-.012, 0, .70), .034, .009, B, 10, 4, (90, 0, 0))
        [m.box((.13, 0, .42+.09*i), (.16, .036, .014), shade(c, .8)) for i in range(3)]
    F["cleaver"] = (cleaver, L)
    def breadknife(m, c, d):
        handle(m, -.34, .20, c, .038, 5); m.box((.015, 0, .88), (.150, .024, 1.26), edge(c)); m.box((-.066, 0, .86), (.030, .038, 1.24), c); m.cyl((.015, 0, 1.51), .075, .075, .024, edge(c), 14, (90, 0, 0)); m.cyl((-.066, 0, 1.485), .015, .015, .038, c, 6, (90, 0, 0))
        [m.poly([(.085, .29+.098*i), (.085, .385+.098*i), (.128, .338+.098*i)][::-1], .016, "#e8eaea") for i in range(12)]; [m.poly([(.085, .29+.098*i), (.085, .385+.098*i), (.128, .338+.098*i)], .016, "#e8eaea") for i in range(12)]
        m.ring((0, 0, -.375), .034, .010, B, 10, 4, (90, 0, 0))
    F["breadknife"] = (breadknife, L)
    def skewer(m, c, d):
        for x, z in ((-.12, 0), (0, .08), (.12, 0)):
            m.cyl((x, 0, z-.26), .011, .003, .72, edge(c), 6, base=True); m.ring((x, 0, z-.32), .046, .012, c, 10, 4, (90, 0, 0)); m.ball((x, 0, z-.25), .018, d, sub=1); m.box((x, 0, z-.19), (.020, .020, .050), c)
    F["skewer"] = (skewer, L)
    def potlid(m, c, d):
        """It faces forward, knob and all. The strap is on the other side, and so are you."""
        k = iron(c); R = .43; m.lathe([(R, .0), (R, .028), (R*.93, .045), (R*.86, .040), (R*.55, .095), (R*.20, .125), (.0, .130)], [c, c, k, k, shade(k, 1.06), shade(k, 1.12)], 24, pos=(0, 0, 0), rot=(90, 0, 0))
        m.lathe([(R, 0), (R*.5, .035), (.0, .045)], "#6a4a2e", 18, pos=(0, .002, 0), rot=(90, 0, 0)); m.ring((0, -.045, 0), R*.70, .014, c, 24, 4, (90, 0, 0))
        m.cyl((0, -.150, 0), .050, .034, .055, B, 10, (90, 0, 0)); m.ball((0, -.205, 0), .078, d if d != "#6b4a2b" else "#5a3826", (1, .72, 1), 2, tex="grain"); m.ball((0, -.262, 0), .020, B, (1, .5, 1), 1)
        [m.ball((math.cos(a)*R*.93, -.045, math.sin(a)*R*.93), .017, B, (1, .6, 1), 1) for a in [math.pi*2*j/10 for j in range(10)]]
    F["potlid"] = (potlid, F["shield"][1])
    g["METALLIC"].update({"paring", "carver", "cleaver", "breadknife", "skewer", "potlid"})
