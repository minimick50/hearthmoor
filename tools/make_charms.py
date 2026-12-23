"""Draws the spells: paper charms on string for the ones that do something, and tickets for the ones that take you somewhere. Also the heart, the cog and the
other small signs of the interface. Run: python3 tools/make_charms.py   Writes assets/icons/charm_*.png and assets/ui/*.png"""
import math, os, random
from PIL import Image, ImageDraw
from make_vows import Pen, K, N, INK, CREAM, rgb, mix, OUT, leaf, flame, moon, anvil, lantern, key
UI = os.path.join(OUT, "..", "ui/"); rad = math.radians
def curl(p, c, x, y, s, w=.15): p.line([(x-.62*s, y), (x+.22*s, y)], w, c); p.arc((x+.24*s, y+.24*s), .24*s, -90, 170, w, c)
def drop(p, c, x, y, s): p.dot((x, y-.12*s), .34*s, c); p.poly([(x, y+.62*s), (x-.31*s, y+.02*s), (x+.31*s, y+.02*s)], c)
def wave(p, c, y, s=1.0): p.arc((-.52, y), .34*s, 180, 0, .15, c); p.arc((.16, y), .34*s, 180, 0, .15, c); p.arc((.80, y), .30*s, 180, 90, .15, c)
def rock(p, c, x, y, s, sd=1): R = random.Random(sd); p.poly([(x+math.cos(rad(a))*s*R.uniform(.80, 1.05), y+math.sin(rad(a))*s*.82*R.uniform(.82, 1.05)) for a in range(0, 360, 45)], c)
def star(p, c, x, y, s, n=4, q=.32): p.poly([(x+math.cos(rad(90+180/n*k))*s*(1 if k % 2 == 0 else q), y+math.sin(rad(90+180/n*k))*s*(1 if k % 2 == 0 else q)) for k in range(2*n)], c)
class At(Pen):
    """A smaller drawing inside a drawing."""
    def __init__(self, p, x, y, s): self.d = p.d; self.c = p.p((x, y)); self.r = p.r*s
def snow(p, c, x=0, y=0, s=.85, w=.12):
    for k in range(6): a = rad(60*k+30); e = (x+math.cos(a)*s, y+math.sin(a)*s); p.line([(x, y), e], w, c); m = (x+math.cos(a)*s*.60, y+math.sin(a)*s*.60); [p.line([m, (m[0]+math.cos(a+d)*s*.30, m[1]+math.sin(a+d)*s*.30)], w*.85, c) for d in (.9, -.9)]
def nettle(p, c, x=0, y=0, s=1): p.poly([(x+a*s, y+b*s) for a, b in ((0, .95), (.22, .62), (.16, .56), (.44, .30), (.34, .24), (.60, -.08), (.44, -.14), (.52, -.46), (.10, -.46), (.06, -.92), (-.06, -.92), (-.10, -.46), (-.52, -.46), (-.44, -.14), (-.60, -.08), (-.34, .24), (-.44, .30), (-.16, .56), (-.22, .62))], c)
def down(p, c, x=0, y=0, s=1): [p.line([(x, y-.30*s), (x+math.cos(rad(a))*.72*s, y-.30*s+math.sin(rad(a))*1.0*s)], .07, c) for a in range(35, 146, 16)]; [p.dot((x+math.cos(rad(a))*.72*s, y-.30*s+math.sin(rad(a))*1.0*s), .09, c) for a in range(35, 146, 16)]; p.dot((x, y-.50*s), .20*s, c, .26*s); p.line([(x, y-.6*s), (x, y-1.0*s)], .09, c)
def ivy(p, c, x=0, y=0, s=1): p.poly([(x+a*s, y+b*s) for a, b in ((0, .90), (.26, .30), (.88, .42), (.52, -.10), (.60, -.56), (.10, -.44), (.05, -.95), (-.05, -.95), (-.10, -.44), (-.60, -.56), (-.52, -.10), (-.88, .42), (-.26, .30))], c)
def vine(p, c, n): p.line([(-.80+1.6*k/20, .42*math.sin(k/20*math.tau)) for k in range(21)], .11, c); [ivy(p, c, x, y, .42) for x, y in ((-.42, .62), (.42, .05), (.05, -.60))[:n]]
def bramble(p, c): p.line([(-.88+1.76*k/20, -.10+.40*math.sin(k/20*math.tau*1.2)) for k in range(21)], .13, c); [p.poly([(x-.09, y), (x+.09, y), (x+d*.12, y+d*.34)], c) for x, y, d in ((-.62, .20, 1), (-.20, .24, 1), (.10, -.22, -1), (.44, -.46, -1), (.70, -.20, 1))]; [p.dot((x, y), .12, c) for x, y in ((.24, .52), (.40, .66), (.44, .46))]
def hedge(p, c): [p.dot((x, y), r, c) for x, y, r in ((-.62, .05, .36), (-.15, .22, .42), (.35, .15, .40), (.70, -.02, .30))]; p.poly([(-.95, .0), (.98, .0), (.98, -.62), (-.95, -.62)], c)
def mistletoe(p, c): [p.dot((x*.45, .10), .20, c, .50) for x in (-1, 1)]; p.line([(0, .90), (0, .30)], .10, c); p.arc((0, .62), .46, 200, 340, .10, c); [p.dot(q, .16, c) for q in ((0, -.50), (-.30, -.68), (.28, -.70))]
def house(p, c): p.poly([(-.95, .08), (0, .88), (.95, .08)], c); p.poly([(-.70, .05), (-.70, -.75), (-.20, -.75), (-.20, -.25), (.20, -.25), (.20, -.75), (.70, -.75), (.70, .05)], c)
def pick(p, c): p.line([(-.05, .50), (-.05, -.88)], .16, c); p.arc((-.05, -.02), .84, 35, 145, .20, c, .66)
def anchor(p, c): p.line([(0, .55), (0, -.80)], .16, c); p.arc((0, .72), .17, 0, 360, .11, c); p.line([(-.36, .32), (.36, .32)], .14, c); p.arc((0, -.10), .72, 200, 340, .16, c); [p.poly([(s*.92, -.10), (s*.46, -.20), (s*.78, -.56)], c) for s in (-1, 1)]
def door(p, c): p.poly([(-.50, -.88), (-.50, .55), (-.30, .82), (.30, .82), (.50, .55), (.50, -.88)], c); p.dot((.24, -.10), .10, CREAM)
def wheat(p, c): p.line([(0, .5), (0, -.92)], .10, c); [p.dot((s*.20, .52-.28*k), .13, c, .19) for k in range(4) for s in (-1, 1)]; p.dot((0, .80), .13, c, .20)
def stilts(p, c): p.poly([(-.80, .28), (0, .90), (.80, .28)], c); p.poly([(-.55, .28), (.55, .28), (.55, -.18), (-.55, -.18)], c); [p.line([(x, -.18), (x*1.25, -.70)], .11, c) for x in (-.45, 0, .45)]; p.arc((-.40, -.92), .25, 180, 0, .10, c); p.arc((.20, -.92), .25, 180, 0, .10, c)
def snibface(p, c): p.dot((0, .0), .52, c, .60); [p.arc((s*.62, -.05), .26, 80, 80-s*160, .22, c, .60) for s in (-1, 1)]; p.dot((0, -.12), .20, CREAM); [p.dot((s*.20, .20), .08, CREAM) for s in (-1, 1)]
def mask(p, c): p.poly([(-.95, .35), (-.40, .48), (0, .28), (.40, .48), (.95, .35), (.80, -.20), (.36, -.42), (0, -.10), (-.36, -.42), (-.80, -.20)], c); [p.dot((s*.42, .08), .17, CREAM, .12) for s in (-1, 1)]
def kettle(p, c): p.dot((0, -.22), .62, c, .50); p.poly([(.45, -.10), (.98, .38), (.80, .46), (.30, .16)], c); p.arc((0, .20), .50, 10, 170, .13, c, .62); p.dot((0, .34), .11, c); p.poly([(-.62, -.55), (.62, -.55), (.52, -.78), (-.52, -.78)], c)
def well(p, c): p.poly([(-.85, .36), (0, .92), (.85, .36)], c); [p.line([(s*.56, .36), (s*.56, -.30)], .12, c) for s in (-1, 1)]; p.poly([(-.76, -.24), (.76, -.24), (.66, -.86), (-.66, -.86)], c)
def sun(p, c, y=0.0): p.dot((0, y), .40, c); [p.line([(math.cos(rad(a))*.60, y+math.sin(rad(a))*.60), (math.cos(rad(a))*.90, y+math.sin(rad(a))*.90)], .13, c) for a in range(0, 360, 45)]
def shoot(p, c): p.line([(0, -.90), (0, .10)], .13, c); p.dot((-.36, .30), .40, c, .24); p.dot((.38, .52), .36, c, .22)
def grave(p, c): p.poly([(-.48, -.72), (-.48, .40), (.48, .40), (.48, -.72)], c); p.dot((0, .40), .48, c, .44); p.line([(-.80, -.80), (.80, -.80)], .15, c); p.line([(-.20, .22), (.20, .22)], .10, CREAM); p.line([(-.20, -.04), (.20, -.04)], .10, CREAM)
def tower(p, c): p.poly([(-.22, .30), (.22, .30), (.40, -.85), (-.40, -.85)], c); p.poly([(-.28, .64), (.28, .64), (.28, .36), (-.28, .36)], c); p.poly([(-.32, .66), (0, .95), (.32, .66)], c); [p.line([(s*.42, .50), (s*.92, y)], .11, c) for s in (-1, 1) for y in (.72, .28)]
def gable(p, c): p.line([(-.92, -.40), (0, .66), (.92, -.40)], .20, c); p.poly([(.34, .86), (.60, .86), (.60, .10), (.34, .38)], c); p.poly([(-.44, -.36), (0, .16), (.44, -.36), (.44, -.82), (-.44, -.82)], c)
def wreath(p, c): [p.dot((math.cos(rad(a))*.66, math.sin(rad(a))*.66), .17, c, .17) for a in range(-240, 61, 30)]; p.arc((0, 0), .66, -240, 60, .08, c)
def coins(p, c, n): [(p.dot((x, y), .40*(2 if n == 1 else 1), c, .30*(2 if n == 1 else 1)), p.arc((x, y), .24*(2 if n == 1 else 1), 0, 360, .06*(1.6 if n == 1 else 1), CREAM, .17*(2 if n == 1 else 1))) for x, y in (((0, -.05),) if n == 1 else ((-.40, -.42), (.42, -.42), (0, .05), (0, .48)))]
def loaf(p, c): p.dot((0, .05), .88, c, .48); p.poly([(-.78, .05), (.78, .05), (.66, -.58), (-.66, -.58)], c); [p.line([(x-.10, .10), (x+.12, .40)], .11, CREAM) for x in (-.40, 0, .40)]
def plank(p, c): p.poly([(-.90, -.62), (.55, .84), (.90, .50), (-.56, -.95)], c); p.line([(-.42, -.36), (.38, .44)], .07, CREAM)
def padlock(p, c): p.arc((0, .20), .40, 0, 180, .18, c, .55); p.poly([(-.62, .20), (.62, .20), (.62, -.80), (-.62, -.80)], c); p.dot((0, -.18), .14, CREAM); p.line([(0, -.2), (0, -.50)], .10, CREAM)
def roots(p, c): [p.line([(x*.10, .88), (x*.16, .30), (x*(.62+.1*(k % 2)), -.10-.1*k), (x*(.50+.2*(k % 2)), -.85+.18*k)], .13, c) for k, x in enumerate((-1, 1, -.35, .4))]; p.arc((0, -.35), .34, 0, 360, .10, c)
def leaves(p, c, pts): [nettle(p, c, x, y, s) for x, y, s in pts]
def flames(p, c, pts): [flame(At(p, x, y, s), c) for x, y, s in pts]
A, W, E, F = "#6f86a0", "#2f66b8", "#7d5626", "#c83c1c"
CH = dict(air_strike=(lambda p, c: curl(p, c, .05, -.10, 1.25, .17), A), air_bolt=(lambda p, c: (curl(p, c, .10, .12, 1.15), curl(p, c, -.05, -.52, 1.0)), A), air_blast=(lambda p, c: (curl(p, c, .10, .36, 1.05), curl(p, c, -.12, -.16, 1.15), curl(p, c, .12, -.70, .95)), A), great_gale=(lambda p, c: p.line([(math.cos(k*.42)*(.06+k*.026), math.sin(k*.42)*(.06+k*.026)) for k in range(34)], .15, c), A),
    water_strike=(lambda p, c: drop(p, c, 0, -.12, 1.35), W), water_bolt=(lambda p, c: (drop(p, c, -.45, .30, .85), drop(p, c, .40, .42, .75), drop(p, c, .02, -.50, 1.0)), W), water_blast=(lambda p, c: (p.arc((.10, -.05), .62, 200, 20, .24, c), p.arc((.34, .12), .28, 10, 220, .14, c), p.line([(-.90, -.72), (.90, -.72)], .16, c)), W), great_torrent=(lambda p, c: (wave(p, c, .42), wave(p, c, -.08), wave(p, c, -.58)), W),
    earth_strike=(lambda p, c: rock(p, c, 0, -.10, .52, 3), E), earth_bolt=(lambda p, c: (rock(p, c, -.46, -.38, .44, 1), rock(p, c, .46, -.40, .42, 2), rock(p, c, .0, .32, .44, 4)), E), earth_blast=(lambda p, c: (rock(p, c, .02, .08, .80, 5), p.line([(-.92, -.82), (.92, -.82)], .15, c)), E), great_landslip=(lambda p, c: (p.poly([(-.95, .80), (-.95, -.85), (.95, -.85)], c), rock(p, c, .22, .40, .25, 6), rock(p, c, .62, .05, .20, 7), rock(p, c, -.16, .80, .18, 8)), E),
    fire_strike=(lambda p, c: (star(p, c, 0, 0, .90), star(p, c, .55, .58, .30)), F), fire_bolt=(lambda p, c: (star(p, c, .30, .28, .58, 5, .45), p.line([(-.05, -.05), (-.85, -.80)], .16, c), p.line([(.02, -.32), (-.42, -.78)], .11, c)), F), fire_blast=(lambda p, c: flame(p, c), F), great_wildfire=(lambda p, c: flames(p, c, ((-.52, -.20, .62), (.52, -.22, .60), (0, .14, .82))), F),
    foreclose=(padlock, "#5a4a86"), eventide=(lambda p, c: (p.dot((0, -.12), .50, c), p.poly([(-1, -.16), (1, -.16), (1, -.9), (-1, -.9)], CREAM), p.line([(-.90, -.22), (.90, -.22)], .13, c), p.line([(-.55, -.50), (.55, -.50)], .11, c), [p.line([(math.cos(rad(a))*.66, -.10+math.sin(rad(a))*.66), (math.cos(rad(a))*.92, -.10+math.sin(rad(a))*.92)], .12, c) for a in (20, 55, 90, 125, 160)]), "#b8602a"), nightfall=(lambda p, c: (moon(At(p, -.12, 0, .95), c), star(p, c, .62, .52, .26), star(p, c, .70, -.40, .18)), "#4a3480"), rootsnare=(roots, "#4a7030"),
    hedge_burn_0=(nettle, "#7a8a1c"), hedge_burn_1=(lambda p, c: leaves(p, c, ((-.42, -.10, .72), (.42, .05, .72))), "#7a8a1c"), hedge_burn_2=(lambda p, c: leaves(p, c, ((-.62, -.20, .56), (.62, -.20, .56), (0, .12, .80))), "#7a8a1c"), hedge_chill_0=(snow, "#3f86a8"), hedge_chill_1=(lambda p, c: (snow(p, c, -.32, .24, .60, .10), snow(p, c, .44, -.42, .46, .09)), "#3f86a8"), hedge_chill_2=(lambda p, c: (snow(p, c, 0, .32, .54, .09), snow(p, c, -.52, -.46, .40, .08), snow(p, c, .52, -.46, .40, .08)), "#3f86a8"),
    hedge_spread_0=(down, "#9a5aa8"), hedge_spread_1=(bramble, "#9a5aa8"), hedge_spread_2=(hedge, "#9a5aa8"), hedge_drain_0=(lambda p, c: vine(p, c, 1), "#2f7a48"), hedge_drain_1=(mistletoe, "#2f7a48"), hedge_drain_2=(lambda p, c: vine(p, c, 3), "#2f7a48"),
    low_alch=(lambda p, c: coins(p, c, 1), "#b8862a"), high_alch=(lambda p, c: coins(p, c, 4), "#b8862a"), superheat=(anvil, "#c05a1c"), loafcraft=(loaf, "#a86a2c"), straighten=(plank, "#8a5c2c"))
GO = dict(home=(lambda p, c: (house(p, c)), "#8a4a3a"), mine_tele=(pick, "#5f5648"), dock_tele=(anchor, "#2f6f98"), house_tele=(door, "#9a6430"), straw_tele=(wheat, "#a07a1c"), tallow_tele=(lantern, "#b87418"), stilt_tele=(stilts, "#3f7f62"), snib_tele=(snibface, "#7f6488"), hollow_tele=(mask, "#9a2c26"), kettle_tele=(kettle, "#a8602c"), wells_tele=(well, "#3f88a8"), tamarisk_tele=(sun, "#b87a14"),
    verge_tele=(shoot, "#3f8a30"), ash_tele=(grave, "#6f6484"), gull_tele=(tower, "#a87c2c"), frost_tele=(snow, "#4f8aa8"), eaves_tele=(gable, "#4f74a0"), laurels_tele=(wreath, "#4f7f3c"))
def paper(name, col, ticket):
    """A label with a hole and a bit of string, or a ticket with a bite out of each side."""
    im = Image.new("RGBA", (N, N), (0, 0, 0, 0)); d = ImageDraw.Draw(im); R = random.Random(name); base = (250, 238, 210, 255)
    if ticket: out = lambda g: [(x*K, y*K) for x, y in ((6-g, 14-g), (66+g, 14-g), (66+g, 28), (61+g*.4, 33), (61+g*.4, 41), (66+g, 46), (66+g, 60+g), (6-g, 60+g), (6-g, 46), (11-g*.4, 41), (11-g*.4, 33), (6-g, 28))]
    else: out = lambda g: [(x*K, y*K) for x, y in ((24-g*.5, 7-g), (48+g*.5, 7-g), (60+g, 18-g*.4), (60+g, 68+g), (12-g, 68+g), (12-g, 18-g*.4))]
    d.polygon(out(2.6), fill=INK); d.polygon(out(0), fill=base); d.line(out(-3.6)+[out(-3.6)[0]], fill=mix(rgb(col), 1.15)[:3]+(255,), width=int(1.5*K), joint="curve")
    if not ticket: d.ellipse((32*K, 8.5*K, 40*K, 16.5*K), fill=INK); d.line([(36*K, 12*K), (38*K, 6*K), (45*K, 2.5*K), (53*K, 4*K)], fill=(178, 60, 70, 255), width=int(2.4*K), joint="curve")
    return im
def draw(name, f, col, ticket):
    im = paper(name, col, ticket); y = 1.0*K if ticket else 7.0*K; r = 18.0 if ticket else 21.0; f(Pen(im, .9*K, y+1.1*K, r), (214, 196, 160, 255)); f(Pen(im, 0, y, r), rgb(col)+(255,)); im = im.rotate(random.Random(name).uniform(-5, 5), Image.BICUBIC, center=(N/2, N/2)); return im.resize((72, 72), Image.LANCZOS)
def sign(n, size, f, cols):
    """A small sign with an ink edge, in as many colours as it has layers."""
    im = Image.new("RGBA", (N, N), (0, 0, 0, 0)); [f(Pen(im, dx*K, dy*K, 28), INK) for dx, dy in ((-2.6, 0), (2.6, 0), (0, -2.6), (0, 2.6), (-1.9, -1.9), (1.9, 1.9), (-1.9, 1.9), (1.9, -1.9))]; f(Pen(im, 0, 0, 28), mix(rgb(cols[0]), .74)); lit = Image.new("RGBA", (N, N), (0, 0, 0, 0)); f(Pen(lit, 0, 0, 28), rgb(cols[0])+(255,)); cut = Image.new("L", (N, N), 0); m2 = Image.new("RGBA", (N, N), (0, 0, 0, 0)); f(Pen(m2, -2.4*K, -3.0*K, 28), (255, 255, 255, 255)); lit.putalpha(Image.composite(lit.getchannel("A"), cut, m2.getchannel("A"))); im.alpha_composite(lit); im.resize((size, size), Image.LANCZOS).save(UI+n+".png", optimize=True)
def cog(p, c): p.dot((0, 0), .66, c); [p.poly([(math.cos(rad(a+d))*r, math.sin(rad(a+d))*r) for d, r in ((-15, .55), (-11, .98), (11, .98), (15, .55))], c) for a in range(0, 360, 45)]; p.dot((0, 0), .27, (0, 0, 0, 0) if c == INK else (58, 40, 72, 255))
def heart(p, c): p.poly([(math.sin(t)**3*.98, (.84*math.cos(t)-.30*math.cos(2*t)-.13*math.cos(3*t)-.06*math.cos(4*t))*.92+.06) for t in [math.tau*k/60 for k in range(60)]], c)
def rings(p, c): [p.arc((0, 0), r, 90, 90-a, .20, c) for r, a in ((.86, 290), (.52, 200))]; p.dot((0, 0), .20, c)
if __name__ == "__main__":
    for n, (f, c) in CH.items(): draw(n, f, c, False).quantize(96, method=Image.Quantize.FASTOCTREE).save(OUT+"charm_%s.png" % n, optimize=True)
    for n, (f, c) in GO.items(): draw(n, f, c, True).quantize(96, method=Image.Quantize.FASTOCTREE).save(OUT+"charm_%s.png" % n, optimize=True)
    sign("heart", 64, heart, ["#e2483c"]); sign("gear", 64, cog, ["#c8bcd8"]); sign("stats", 64, rings, ["#e8b84a"]); print("CHARMS", len(CH)+len(GO))
