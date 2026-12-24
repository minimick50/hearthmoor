"""What is left standing about in the odd corners. Run: blender-python tools/packs/corners.py [name,...]"""
import sys, os, math; sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
if __name__ == "__main__":
    from build_beasts import *
    WOOD = "#8a6238"; IRON = "#5a5a66"
    def new(seed=5): m = M(seed); m.jit = .006; m.smooth = 40; return m
    def spade():
        """Left where the digging stopped."""
        m = new(); m.lathe([(.0, .10), (.12, .07), (.22, .02), (.27, .0)], ["#7a5a3a", "#6b4b2c", "#6b4b2c"], 11, pos=(0, .02, 0))
        m.loft(tube([(0, 0, .22), (.05, 0, .62), (.09, 0, 1.0)], [.020, .020, .018], 7), WOOD, tex="grain"); m.loft(tube([(.02, 0, 1.01), (.095, 0, 1.03), (.17, 0, .99)], [.018, .021, .018], 7), WOOD, tex="grain")
        m.box((-.02, 0, .17), (.20, .028, .24), IRON, (0, 8, 0), top=.92, tex="metal"); m.box((.0, 0, .285), (.22, .045, .022), IRON, (0, 8, 0), tex="metal"); return m
    def rake():
        """Upside down, which is how it gets you."""
        m = new(); m.loft(tube([(0, 0, 0), (-.05, 0, .6), (-.11, .02, 1.22)], [.020, .020, .018], 7), WOOD, tex="grain"); m.box((-.12, .02, 1.24), (.40, .05, .05), WOOD, (0, -5, 0), tex="grain")
        for i in range(6): m.cyl((-.28+i*.064, .02, 1.26+.004*i), .010, .006, .11, IRON, 5, base=True, tex="metal")
        return m
    def bucket():
        """Polish, a brush and a rag."""
        m = new(); m.lathe([(.0, .0), (.15, .0), (.19, .30), (.175, .30), (.165, .20), (.0, .20)], [IRON, "#8a8f9c", "#6f7480", "#5a5a66", "#e8dcae"], 14, pos=(0, 0, 0), tex="metal")
        m.ring((0, 0, .27), .185, .010, IRON, 16, 5, (62, 0, 0), arc=.5, tex="metal"); m.box((.06, .04, .25), (.05, .22, .035), WOOD, (62, 0, 20), tex="grain"); m.box((.075, .10, .37), (.06, .09, .05), "#e8dcc4", (62, 0, 20))
        m.ball((-.15, -.12, .05), .09, "#c8443a", (1.3, 1, .45), 2, tex="cloth"); return m
    def satchel():
        """Yours, where it fell: buckled, on its side a little, with the strap in the grass."""
        m = new(); L = "#9a5a30"; D = "#6e3c20"; m.box((0, 0, .17), (.46, .20, .32), L, (0, 0, 0), top=.92, tex="cloth"); m.box((0, -.055, .245), (.49, .15, .20), D, (7, 0, 0), top=.96, tex="cloth"); m.box((0, 0, .335), (.47, .22, .035), D, (0, 0, 0), tex="cloth")
        for s in (-1, 1): m.box((s*.13, -.145, .20), (.045, .02, .20), "#4a2a18", (7, 0, 0)); m.box((s*.13, -.160, .155), (.070, .02, .060), "#e0b04a", (7, 0, 0), tex="metal")
        m.box((0, -.15, .27), (.09, .02, .075), "#c8443a", (7, 0, 45)); m.loft(tube([(-.24, 0, .30), (-.42, .06, .20), (-.50, .20, .03), (-.28, .34, .02), (.10, .33, .02), (.44, .22, .03), (.40, .06, .18), (.24, 0, .30)], [.022]*8, 5, sq=1.6), D, tex="flat"); return m
    ALL = dict(my_satchel=satchel, spade_stuck=spade, rake_stuck=rake, bucket_stand=bucket)
    for n, f in ALL.items():
        if len(sys.argv) > 1 and n not in sys.argv[1].split(","): continue
        reset(); m = f(); o = m.obj(n); export([o], f"{OUT}/{n}.glb"); print("MADE", n, m.tris(), "triangles", flush=True)
