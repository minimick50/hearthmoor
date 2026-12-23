"""Draws the vows: a wax seal for each, pressed with its own mark. Run: python3 tools/make_vows.py   Writes assets/icons/vow_*.png"""
import math, os, random
from PIL import Image, ImageDraw, ImageFilter
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets/icons/"); K = 8; N = 72*K
INK = (42, 24, 40, 255); CREAM = (255, 240, 214, 255)
def rgb(h): return tuple(int(h[i:i+2], 16) for i in (1, 3, 5))
def mix(c, f): return tuple(max(0, min(255, int(x*f))) for x in c[:3])+(255,)
class Pen:
    """Draws on a square from -1 to 1, with y up."""
    def __init__(self, im, dx=0, dy=0, r=19.5): self.d = ImageDraw.Draw(im); self.c = (36*K+dx, 36*K+dy); self.r = r*K
    def p(self, q): return (self.c[0]+q[0]*self.r, self.c[1]-q[1]*self.r)
    def poly(self, pts, col): self.d.polygon([self.p(q) for q in pts], fill=col)
    def line(self, pts, w, col):
        pts = [self.p(q) for q in pts]; w = w*self.r; self.d.line(pts, fill=col, width=int(w), joint="curve"); [self.d.ellipse((x-w/2, y-w/2, x+w/2, y+w/2), fill=col) for x, y in (pts[0], pts[-1])]
    def dot(self, q, r, col, ry=None): x, y = self.p(q); r *= self.r; ry = r if ry is None else ry*self.r; self.d.ellipse((x-r, y-ry, x+r, y+ry), fill=col)
    def arc(self, q, r, a, b, w, col, ry=None): self.line([(q[0]+math.cos(math.radians(a+(b-a)*k/24))*r, q[1]+math.sin(math.radians(a+(b-a)*k/24))*(ry or r)) for k in range(25)], w, col)
def leaf(p, c): p.poly([(0, .95), (.28, .62), (.20, .50), (.55, .38), (.40, .20), (.70, -.02), (.38, -.18), (.40, -.42), (.08, -.40), (.06, -.95), (-.06, -.95), (-.08, -.40), (-.40, -.42), (-.38, -.18), (-.70, -.02), (-.40, .20), (-.55, .38), (-.20, .50), (-.28, .62)], c)
def ox(p, c): p.dot((0, -.20), .42, c, .55); p.arc((-.58, .55), .45, 200, 330, .22, c); p.arc((.58, .55), .45, 340, 210, .22, c); p.dot((-.62, .02), .20, c, .11); p.dot((.62, .02), .20, c, .11)
def needle(p, c): p.line([(-.70, -.80), (.45, .55)], .15, c); p.arc((.56, .67), .15, 0, 360, .09, c); p.arc((.15, .15), .62, 45, -120, .08, c); p.arc((-.45, -.10), .28, 70, 260, .08, c)
def sparrow(p, c): p.dot((-.05, -.10), .48, c, .38); p.dot((.42, .28), .26, c); p.poly([(.62, .34), (.95, .24), (.62, .16)], c); p.poly([(-.42, .05), (-.98, .42), (-.90, .10), (-.42, -.28)], c); p.line([(-.05, -.42), (-.08, -.85)], .09, c); p.line([(.15, -.42), (.16, -.85)], .09, c)
def flame(p, c): p.poly([(.05, 1.0), (.42, .42), (.60, -.05), (.50, -.50), (.22, -.82), (-.22, -.82), (-.52, -.50), (-.56, -.10), (-.36, .22), (-.24, .05), (-.12, .52)], c)
def stone(p, c): p.poly([(-.85, -.55), (-.62, .10), (-.20, .30), (.30, .22), (.78, -.10), (.88, -.55)], c); p.poly([(-.45, .38), (-.25, .78), (.22, .84), (.46, .48), (.30, .34), (-.20, .42)], c)
def paw(p, c): p.dot((0, -.32), .48, c, .40); [p.dot(q, .19, c, .24) for q in ((-.62, .10), (-.24, .46), (.24, .46), (.62, .10))]
def thorn(p, c): p.arc((-.75, -.35), 1.15, -20, 62, .15, c); [p.poly(q, c) for q in ([(.36, -.10), (.88, .02), (.34, .16)], [(.18, .28), (-.38, .20), (.02, .50)], [(-.02, .52), (.40, .80), (-.22, .70)])]
def mended(p, c): p.poly([(0, -.90), (-.80, -.05), (-.84, .38), (-.50, .74), (-.12, .66), (0, .42), (.12, .66), (.50, .74), (.84, .38), (.80, -.05)], c)
def key(p, c): p.arc((-.48, .10), .34, 0, 360, .18, c); p.line([(-.10, .10), (.85, .10)], .17, c); p.line([(.80, .10), (.80, -.32)], .15, c); p.line([(.50, .10), (.50, -.22)], .15, c)
def kestrel(p, c): p.poly([(0, .30), (.36, .62), (.98, .55), (.80, .28), (.62, .24), (.50, .02), (.30, .02), (.14, -.18), (.20, -.80), (0, -.62), (-.20, -.80), (-.14, -.18), (-.30, .02), (-.50, .02), (-.62, .24), (-.80, .28), (-.98, .55), (-.36, .62)], c); p.dot((0, .40), .17, c)
def lantern(p, c): p.poly([(-.42, .40), (.42, .40), (.52, -.60), (-.52, -.60)], c); p.poly([(-.24, .70), (.24, .70), (.50, .46), (-.50, .46)], c); p.arc((0, .74), .20, 0, 180, .10, c); p.line([(-.56, -.74), (.56, -.74)], .13, c)
def anvil(p, c): p.poly([(-.95, .42), (.70, .50), (.70, .12), (.28, .02), (.22, -.32), (.56, -.52), (.56, -.72), (-.56, -.72), (-.56, -.52), (-.22, -.32), (-.24, .04), (-.62, .14)], c)
def foot(p, c): p.dot((-.02, -.52), .32, c, .30); p.dot((.02, .04), .38, c, .44); p.poly([(-.30, -.50), (-.34, .05), (.38, .05), (.28, -.50)], c); [p.dot((-.34+.20*k, .62-.03*(k-1.0)**2), .13-.012*k, c) for k in range(5)]
def adder(p, c): p.line([(-.30+.42*math.sin(k/24*math.tau*1.05), -.85+1.35*k/24) for k in range(25)], .22, c); p.dot((-.16, .62), .24, c, .18); p.line([(.05, .62), (.36, .62)], .06, c); p.line([(.36, .62), (.50, .72)], .06, c); p.line([(.36, .62), (.50, .52)], .06, c)
def shut(p, c): p.arc((0, 0), .88, 0, 360, .14, c)
def w_magic(p, c): shut(p, c); p.poly([(math.cos(math.radians(90+36*k))*(.58 if k % 2 == 0 else .24), math.sin(math.radians(90+36*k))*(.58 if k % 2 == 0 else .24)) for k in range(10)], c)
def w_arrow(p, c): shut(p, c); p.line([(-.42, -.42), (.30, .30)], .13, c); p.poly([(.52, .52), (.44, .06), (.06, .44)], c); p.line([(-.46, -.20), (-.20, -.46)], .11, c)
def w_blade(p, c): shut(p, c); [(p.line([(-.40*s, -.44), (.38*s, .46)], .14, c), p.line([(-.46*s, -.12), (-.14*s, -.40)], .11, c)) for s in (1, -1)]
def account(p, c): p.poly([(-.88, .56), (-.06, .40), (-.06, -.62), (-.88, -.46)], c); p.poly([(.88, .56), (.06, .40), (.06, -.62), (.88, -.46)], c)
def cup(p, c): p.poly([(-.50, .75), (.50, .75), (.40, .10), (.12, -.12), (.12, -.45), (.42, -.60), (.42, -.78), (-.42, -.78), (-.42, -.60), (-.12, -.45), (-.12, -.12), (-.40, .10)], c); p.arc((-.52, .42), .24, 70, 290, .10, c); p.arc((.52, .42), .24, 110, -110, .10, c)
def falcon(p, c): p.poly([(-.10, .85), (.40, .72), (.92, .20), (.52, .16), (.60, -.10), (.24, .02), (.24, -.86), (-.16, -.66), (-.62, -.86), (-.52, .10), (-.40, .60)], c)
def moon(p, c): p.poly([(math.cos(math.radians(a))*.85, math.sin(math.radians(a))*.85) for a in range(50, 311, 10)]+[(math.cos(math.radians(a))*.68+.34, math.sin(math.radians(a))*.68) for a in range(290, 69, -10)], c); p.dot((.52, .05), .13, c)
def hand(p, c): p.poly([(-.42, -.85), (.38, -.85), (.46, .05), (-.44, .05)], c); [p.line([(-.33+.23*k, .0), (-.35+.24*k, .62-.07*abs(k-1.4)**1.6)], .19, c) for k in range(4)]; p.line([(-.40, -.40), (-.80, -.02)], .20, c)
def wind(p, c): p.line([(-.90, .10), (.30, .10)], .14, c); p.arc((.34, .38), .28, -90, 150, .14, c); p.line([(-.70, -.24), (.55, -.24)], .14, c); p.arc((.56, -.48), .24, 90, -150, .14, c); p.line([(-.60, .44), (-.12, .44)], .14, c)
G, B, S, A, M, H, R = "#4f8a6a", "#b8402f", "#c8862e", "#2f8088", "#7a559a", "#c8587a", "#4f5f84"
VOWS = dict(stone_skin=(leaf, G), burst_might=(ox, B), clear_mind=(needle, S), mystic_will=(flame, M), keen_eye=(sparrow, A), rock_skin=(stone, G), greater_might=(paw, B), sharp_reflex=(thorn, S), rapid_heal=(mended, H), hawk_eye=(kestrel, A), mystic_lore=(lantern, M), steel_skin=(anvil, G), protect_item=(key, "#b8902e"),
    titan_might=(foot, B), perfect_reflex=(adder, S), ward_magic=(w_magic, R), ward_ranged=(w_arrow, R), ward_melee=(w_blade, R), steady_hand=(hand, S), second_wind=(wind, H), vow_champion=(cup, "#a8322a"), vow_falcon=(falcon, A), vow_moon=(moon, M), open_account=(account, "#3a3444"))
def seal(name, mark, col):
    R_ = random.Random(name); c = rgb(col); im = Image.new("RGBA", (N, N), (0, 0, 0, 0)); ph = [R_.uniform(0, math.tau) for _ in range(4)]
    edge = lambda k: [(36*K+math.cos(a)*r*K, 36*K+math.sin(a)*r*K) for a in [math.tau*i/180 for i in range(180)] for r in [k*(30+1.5*math.sin(3*a+ph[0])+1.1*math.sin(5*a+ph[1])+.8*math.sin(8*a+ph[2]))]]
    d = ImageDraw.Draw(im); d.polygon(edge(1.09), fill=INK); d.polygon(edge(1.0), fill=mix(c, .82)); lit = Image.new("RGBA", (N, N), (0, 0, 0, 0)); ImageDraw.Draw(lit).polygon([(x-2*K, y-2.4*K) for x, y in edge(.93)], fill=mix(c, 1.22)); im.alpha_composite(lit)
    mask = Image.new("RGBA", (N, N), (0, 0, 0, 0)); d2 = ImageDraw.Draw(im); q = 23.2*K; o = 36*K; d2.ellipse((o-q, o-q, o+q, o+q), fill=mix(c, .70)); q -= 1.8*K; d2.ellipse((o-q+.6*K, o-q+.9*K, o+q+.6*K, o+q+.9*K), fill=mix(c, .98))
    mark(Pen(im, 1.1*K, 1.5*K), mix(c, .50)); mark(Pen(im), CREAM); d3 = ImageDraw.Draw(im); d3.arc((o-27*K, o-27*K, o+27*K, o+27*K), 200, 265, fill=mix(c, 1.7), width=int(1.6*K)); return im.resize((72, 72), Image.LANCZOS)
def candles():
    """What stands beside a quest in the journal: a candle that waits, one that burns, one that has burnt down, and one that is not to be had yet."""
    for n, wax, h, lit in (("wait", "#6f6488", 30, 0), ("ready", "#f4e6c4", 30, 0), ("now", "#ffe2a0", 24, 1), ("done", "#b9a88a", 9, 2)):
        im = Image.new("RGBA", (40*K, 56*K), (0, 0, 0, 0)); d = ImageDraw.Draw(im); w = rgb(wax); top = 48-h; x0, x1 = 13, 27; box = lambda a, b, c_, e, col, r=2.5: d.rounded_rectangle((a*K, b*K, c_*K, e*K), int(r*K), fill=col)
        box(5, 44, 35, 53, INK, 4); box(7, 46, 33, 51, mix(rgb("#c8862e") if n != "wait" else rgb("#5a5070"), 1.0), 2.5); box(x0-2, top-2, x1+2, 49, INK, 4); box(x0, top, x1, 48, mix(w, .86)); box(x0, top, x1-5, 48, mix(w, 1.08)); (box(x0-2, top+1, x0+3, top+10, mix(w, 1.08)) if h > 12 else None); d.line((20*K, top*K, 20*K, (top-5)*K), fill=INK, width=2*K)
        if lit == 1: f = lambda s, col: d.polygon([((20+x*s)*K, (top-3-y*s)*K) for x, y in ((0, 19), (4.5, 10), (5.5, 4), (3, 0), (-3, 0), (-5.5, 4), (-4.5, 9))], fill=col); f(1.35, INK); f(1.1, (255, 150, 40, 255)); f(.62, (255, 230, 130, 255))
        if lit == 2: d.line([((20+3*math.sin(k*.55))*K, (top-7-k*2.0)*K) for k in range(12)], fill=(214, 204, 226, 210), width=int(2.4*K), joint="curve")
        im.resize((40, 56), Image.LANCZOS).quantize(64, method=Image.Quantize.FASTOCTREE).save(OUT+"quest_%s.png" % n, optimize=True)
if __name__ == "__main__":
    for n, (f, c) in VOWS.items(): seal(n, f, c).quantize(96, method=Image.Quantize.FASTOCTREE).save(OUT+("vow_%s.png" % n.replace("vow_", "")), optimize=True)
    im = Image.new("RGBA", (N, N), (0, 0, 0, 0)); flame(Pen(im, 0, 2*K, 32), INK); flame(Pen(im, 0, 3*K, 26), (255, 150, 40, 255)); flame(Pen(im, 0, 9*K, 15), (255, 226, 120, 255)); im.resize((72, 72), Image.LANCZOS).quantize(64, method=Image.Quantize.FASTOCTREE).save(OUT+"vow_flame.png", optimize=True); candles(); print("VOWS", len(VOWS))
