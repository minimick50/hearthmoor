"""Sound effects as models of real events: what hits what, how hard, and where. Every effect takes a take number and comes out a little different.
Run: python3 effects.py [out folder] [name,name...]"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from synth import *

def burst(r, d, fall, *hs, tail=.05):
    """A puff of noise that dies away, through filters."""
    n = sec(d); return fx(r.normal(0, 1, n) * np.exp(-tt(n) / fall), *hs, tail=tail)
def ticks(r, count, span, f=(1500, 7000), fall=(.001, .005), lean=1.6):
    """Bits and pieces: splinters, pebbles, coins settling. More of them early than late."""
    n = sec(span + .06); y = np.zeros(n)
    for _ in range(count):
        a = span * r.random() ** lean; i = sec(a); k = n - i; g = np.exp(r.normal(0, .5)) * (1 - .75 * a / span); y[i:] += g * np.exp(-tt(k) / r.uniform(*fall)) * np.sin(TAU * r.uniform(*f) * tt(k) + r.uniform(0, 6))
    return y
def thump(f0, f1, d, fall):
    n = sec(d); t = tt(n); return np.sin(TAU * np.cumsum(f1 + (f0 - f1) * np.exp(-t / .018)) / SR) * np.exp(-t / fall) * step(t / .0015)

# ------------------------------------------------------------------ tools
WOOD = ((1, 1, .11), (1.72, .8, .10), (2.61, .75, .085), (3.9, .5, .07), (5.6, .4, .055), (8.3, .3, .04), (12.1, .2, .03))
def chop(k=0):
    """An axe biting into a trunk: the crack, the knock of the wood, the weight behind it, splinters and leaves."""
    r = rng(100 + k); f = 172 * r.uniform(.92, 1.1); v = r.uniform(.8, 1)
    crack = burst(r, .035, .006, bp(r.uniform(2300, 3300), .7)) * 1.0; knock = modes(f, WOOD, .32, v, k, .10, .012, loose=.03) * .55; fibre = burst(r, .10, .024, bp(1400, .8)) * .45
    chips = ticks(r, 9, .22, (1800, 6500), (.0012, .004)) * .06; leaves = fx(r.normal(0, 1, sec(.42)), hp(3800), lp(9500)) * np.sin(np.pi * np.clip(tt(sec(.42)) / .42, 0, 1)) ** 2 * (.5 + .5 * np.abs(np.interp(np.arange(sec(.42)), np.linspace(0, sec(.42), 30), r.normal(0, 1, 30)))) * .016
    return wet(fade(layer(crack * v, knock, (.002, thump(120, 74, .16, .045) * .55), (.004, fibre), (.03, chips), (.10, leaves)), .0004, .06), "outdoors", .16, .35)

STEEL = ((1, .7, .34), (1.62, 1, .28), (2.47, .8, .22), (3.41, .55, .15), (4.72, .35, .1), (6.05, .2, .07))
def mine(k=0):
    """A pick on rock: a bright ping from the steel, a crack from the stone, then rubble."""
    r = rng(200 + k); v = r.uniform(.8, 1); ping = modes(1830 * r.uniform(.94, 1.07), STEEL, .42, v, k, loose=.012) * .16; crack = burst(r, .05, .007, bp(r.uniform(1700, 2600), .6), hp(300)) * 1.0
    body_ = modes(255 * r.uniform(.9, 1.1), ((1, 1, .09), (1.9, .8, .07), (3.3, .6, .05), (5.2, .5, .04)), .2, v, k, loose=.05) * .5; rubble = fx(ticks(r, 16, .42, (900, 4600), (.002, .007), 1.3), hp(500)) * .11
    return wet(fade(layer(crack * v, ping, body_, thump(150, 92, .12, .03) * .5, (.045, rubble)), .0003, .08), "outdoors", .20, .45)

def hammer(k=0):
    """A smith's hammer: the anvil rings, then rings again as the hammer bounces."""
    r = rng(300 + k); v = r.uniform(.85, 1); A = ((1, .8, .9), (1.51, .5, .7), (2.32, 1, .75), (3.05, .6, .5), (4.27, .6, .42), (5.9, .35, .28), (7.6, .2, .18)); f = 705 * r.uniform(.985, 1.015)
    one = layer(modes(f, A, 1.1, v, k, loose=.004) * .26, burst(r, .02, .003, bp(4200, .6)) * .7, thump(190, 120, .08, .02) * .5); two = modes(f, A, .8, .28, k, loose=.004) * .26 + 0
    return wet(fade(layer(one, (r.uniform(.105, .13), two)), .0003, .15), "wood", .22, .3)

# ------------------------------------------------------------------ fighting
def whoosh(r, d=.17, top=1900, v=.7):
    """Air torn by a swing: noise whose pitch rises to the middle and falls again. Made from three bands that hand over to each other."""
    n = sec(d); t = tt(n) / d; w = r.normal(0, 1, n); y = np.zeros(n)
    for f, c in ((top * .32, .22), (top * .62, .42), (top, .6), (top * .6, .8)): y += fx(w, bp(f, 1.3)) * np.exp(-((t - c) / .13) ** 2)
    return y * v
def hit(k=0, metal=.5, heavy=0.0):
    """A blade landing: swing, a dull blow with cloth and leather in it, and a little steel."""
    r = rng(400 + k); v = r.uniform(.8, 1); steel = modes(2150 * r.uniform(.93, 1.08) * (1 - .3 * heavy), ((1, 1, .22), (1.47, .7, .18), (2.09, .6, .14), (2.83, .4, .1), (3.9, .25, .07)), .3, v, k, loose=.015) * .11 * metal
    blow = layer(thump(185 - 60 * heavy, 78 - 20 * heavy, .2, .042 + .03 * heavy) * .95, burst(r, .06, .013, lp(1300, .6)) * .7, burst(r, .05, .009, bp(2700, .8)) * .28, (.012, burst(r, .07, .018, bp(700, .9)) * .4))
    return wet(fade(layer(whoosh(r, .15 + .06 * heavy, 1900 - 700 * heavy, .30), (.085 + .04 * heavy, layer(blow, steel))), .002, .06), "outdoors", .10, .25)
def clang(k=0):
    """The same blow stopped by a shield."""
    r = rng(450 + k); v = r.uniform(.8, 1); plate = modes(610 * r.uniform(.95, 1.06), ((1, .7, .3), (1.34, .9, .34), (1.93, .8, .28), (2.61, .7, .24), (3.42, .5, .18), (4.9, .35, .12), (6.7, .2, .08)), .5, v, k, loose=.01) * .2
    return wet(fade(layer(whoosh(r, .14, 1900, .25), (.08, layer(plate, burst(r, .03, .005, bp(3000, .6)) * .8, thump(210, 130, .1, .025) * .6))), .002, .1), "outdoors", .14, .3)

# ------------------------------------------------------------------ water
def bubble(size_mm, r, v=1.0):
    """One bubble. Small ones are higher (3000 Hz at 1 mm) and die sooner; each rises in pitch as it nears the surface."""
    f = 3000 / size_mm; die = 130 / size_mm + 228 * size_mm ** -1.5; n = sec(7 / die); t = tt(n)
    return np.sin(TAU * np.cumsum(f * (1 + r.uniform(0, .2) * die * t)) / SR) * np.exp(-die * t) * step(t / .0006) * v * size_mm ** 1.15
def noise2(r, n, width=.6):
    """Stereo noise that still sounds full on one speaker."""
    return r.normal(0, 1, n) * np.sqrt(1 - width ** 2 / 2) + np.stack([1, -1])[:, None] * r.normal(0, 1, n) * width * .7
def splash(k=0, big=1.0):
    """Something falls in: the slap, the sheet of spray, then a crowd of bubbles."""
    r = rng(500 + k); n = sec(.75 * big ** .3); t = tt(n); spray = fx(r.normal(0, 1, (2, n)), bp(3100 / big ** .3, .5), hp(500)) * step(t / .02) * np.exp(-t / (.10 * big)) * .22; y = np.zeros((2, n + sec(.15)))
    for _ in range(int(150 * big)):
        a = min(abs(r.gamma(1.6, .085 * big)), .70); b = pan(bubble(np.clip(r.lognormal(.75, .6), .7, 11) * big ** .3, r, r.uniform(.3, 1)), r.uniform(-.7, .7)); i = sec(a); j = min(b.shape[-1], y.shape[-1] - i); y[:, i:i + j] += b[:, :j] * .085
    return wet(fade(layer(spray, y, thump(190, 85, .14, .035) * .45 * big, burst(r, .05, .010, lp(2200)) * .5), .001, .1), "outdoors", .10, .3)

# ------------------------------------------------------------------ the rest of the world
def coins(k=0):
    r = rng(600 + k); y = []
    for i in range(int(r.integers(5, 8))): y.append((.035 * i * r.uniform(.7, 1.5) + .002, pan(modes(r.uniform(3300, 5600), ((1, 1, .22), (1.43, .8, .2), (2.21, .5, .13), (2.9, .3, .08)), .3, r.uniform(.35, 1), k * 10 + i, loose=.02) * .2, r.uniform(-.5, .5))))
    return wet(fade(layer(*y, burst(r, .03, .004, bp(5200, .7)) * .25), .0004, .08), "wood", .14, .2)
GROUND = {"grass": ((900, 5200, .035, .5), (90, .16)), "path": ((1400, 6800, .022, .6), (110, .30)), "stone": ((2100, 7800, .012, .9), (150, .20)), "wood": ((700, 3800, .010, .7), (128, .22)), "sand": ((1800, 7400, .05, .55), (80, .08)), "snow": ((1100, 4300, .055, .8), (85, .10)), "shallows": ((700, 3500, .06, .6), (95, .12))}
def footstep(ground="grass", k=0):
    """Heel, then toe. The ground decides the crunch and the knock."""
    (lo, hi, fall, grit), (f, knock) = GROUND[ground]; r = rng(700 + k * 13 + sum(map(ord, ground))); out = []
    for at, g in ((0, 1), (r.uniform(.055, .085), .62)):
        w = burst(r, .09, fall * r.uniform(.8, 1.2), hp(lo), lp(hi)) * .5 * grit * step(tt(sec(.14)) / (.004 if ground in ("stone", "wood", "path") else .014)); out.append((at, layer(w * g, thump(f * 1.5, f, .09, .02) * knock * g)))
        if ground in ("path", "snow", "sand", "grass"): out.append((at, ticks(r, 7, .06, (lo * 1.5, hi), (.0008, .003)) * .05 * g))
        if ground == "wood": out.append((at, modes(210 * r.uniform(.9, 1.1), ((1, .7, .07), (2.3, .8, .055), (4.1, .7, .04), (6.6, .4, .03)), .14, g, k, loose=.03) * .20))
        if ground == "shallows": out.append((at, layer(*[(r.random() * .1, bubble(r.uniform(1, 4), r) * .03) for _ in range(8)])))
    return wet(fade(layer(*out), .001, .03), "outdoors", .05, .12)

def voice(f0, f1, d, k=0, vowel=((620, 90, 1), (1500, 140, .5), (2700, 220, .25)), rough=.5, breath=.15, end=None, wob=0.0, v=1.0):
    """A throat: a buzz that slides from f0 to f1 through a mouth. rough: growl. Used for every creature."""
    r = rng(800 + k); n = sec(d); t = tt(n) / d; f = f0 * (f1 / f0) ** t * (1 + drift(n, r, .02, 20) + wob * np.sin(TAU * 7 * tt(n))); cy = np.cumsum(f) / SR; g = saw(cy + r.random()) * (1 - rough * .5 * (1 + np.sin(TAU * cy / 2 + drift(n, r, .8, 30)))) * (1 + drift(n, r, rough * .5, 60))
    e = step(t / .08) * step((1 - t) / .35); g = (g + r.normal(0, 1, n) * breath) * e; sh = lambda f_, amt: f_ * amt
    a = sum(q * fx(g, bp(c, c / w)) for c, w, q in vowel); y = a if end is None else a * (1 - step(t)) + sum(q * fx(g, bp(c, c / w)) for c, w, q in end) * step(t)
    return y * v
SMALL = ((820, 120, 1), (1900, 180, .7), (3300, 260, .35)); SMALL_E = ((480, 90, 1), (2250, 200, .7), (3400, 260, .3))
def goblin(kind="attack", k=0):
    """A small, cross, nasal creature."""
    r = rng(850 + k); p = r.uniform(.92, 1.1)
    if kind == "attack": y = layer(voice(250 * p, 390 * p, .16, k, SMALL_E, .7, .2, SMALL), (.13, voice(400 * p, 230 * p, .22, k + 9, SMALL, .8, .25, SMALL_E)))
    elif kind == "hurt": y = voice(520 * p, 260 * p, .24, k + 20, SMALL, .6, .3, SMALL_E)
    else: y = layer(voice(470 * p, 300 * p, .22, k + 40, SMALL, .6, .25, SMALL_E), (.20, voice(330 * p, 120 * p, .62, k + 41, SMALL, .9, .35, ((420, 90, 1), (1100, 150, .4), (2500, 250, .15)), .05)))
    return wet(fade(y / (np.abs(y).max() + 1e-9), .004, .05), "outdoors", .12, .3)
def cow(k=0):
    r = rng(870 + k); p = r.uniform(.93, 1.08); y = voice(112 * p, 138 * p, .5, k, ((300, 70, 1), (700, 110, .25), (2300, 250, .05)), .25, .08, ((560, 90, 1), (980, 120, .5), (2500, 250, .1))); z = voice(140 * p, 96 * p, .9, k + 5, ((580, 90, 1), (1000, 120, .5), (2500, 250, .1)), .3, .1, ((360, 80, 1), (780, 110, .3), (2300, 250, .05)))
    m = sec(.08); y[-m:] *= np.linspace(1, 0, m); z[:m] *= np.linspace(0, 1, m); o = layer(y, (.42, z)); return wet(fade(o / np.abs(o).max(), .02, .1), "outdoors", .14, .4)

def cluck(k=0):
    """A hen: two or three short notes, the last one longer and higher."""
    r = rng(1010 + k); p = r.uniform(.94, 1.1); n = int(r.integers(2, 4)); o = [(i * .17 * r.uniform(.9, 1.15), voice(360 * p, 300 * p, .08, k + i, SMALL_E, .4, .25) * .7) for i in range(n)]; o.append((n * .17, voice(420 * p, 560 * p, .2, k + 9, SMALL_E, .35, .2, SMALL)))
    y = layer(*o); return wet(fade(y / np.abs(y).max(), .004, .04), "outdoors", .12, .3)
def baa(k=0):
    r = rng(1020 + k); p = r.uniform(.9, 1.15); y = voice(255 * p, 235 * p, .75, k, ((620, 100, 1), (1650, 170, .7), (2700, 250, .3)), .55, .12, ((760, 110, 1), (1450, 160, .6), (2600, 250, .25)), .11); return wet(fade(y / np.abs(y).max(), .015, .12), "outdoors", .14, .4)
def honk(k=0):
    r = rng(1030 + k); p = r.uniform(.94, 1.08); m = ((900, 120, 1), (1750, 170, .8), (3100, 300, .4)); y = layer(voice(330 * p, 470 * p, .13, k, m, .75, .2), (.15, voice(480 * p, 340 * p, .26, k + 3, m, .8, .2))); return wet(fade(y / np.abs(y).max(), .004, .05), "outdoors", .14, .35)
def squeak(k=0):
    r = rng(1040 + k); p = r.uniform(.9, 1.15); m = ((1900, 200, 1), (3600, 320, .8), (5200, 500, .4)); y = layer(voice(1050 * p, 1500 * p, .07, k, m, .3, .2), (.09, voice(1450 * p, 900 * p, .12, k + 2, m, .35, .25))); return wet(fade(y / np.abs(y).max(), .003, .03), "outdoors", .1, .3)
def growl(k=0):
    r = rng(1050 + k); p = r.uniform(.9, 1.1); y = voice(88 * p, 120 * p, .5, k, ((420, 90, 1), (1050, 150, .5), (2300, 260, .25)), 1.0, .35, ((640, 110, 1), (1300, 170, .6), (2500, 260, .3))); return wet(fade(y / np.abs(y).max(), .02, .1), "outdoors", .12, .35)

def loop(x, over):
    """Joins the end of a sound to its start so that it can run for ever."""
    n = sec(over); a = x[..., :-n].copy(); w = np.sqrt(np.linspace(0, 1, n)); a[..., :n] = x[..., :n] * w + x[..., -n:] * w[::-1]; return a
def fire(d=9.0, k=0):
    """A camp fire: a low flutter, a steady hiss and crackles that come in flurries."""
    r = rng(900 + k); n = sec(d + 1); e = np.interp(np.arange(n), np.linspace(0, n, int(d * 5)), np.abs(r.normal(.7, .3, int(d * 5)))); flut = fx(noise2(r, n), lp(260), hp(45)) * e * 1.3; hiss = fx(noise2(r, n), hp(2500), lp(8000)) * .035 * (.6 + .4 * e); y = np.zeros((2, n)); t = 0.0
    while t < d + .8:
        t += r.exponential(.16)
        for _ in range(1 + int(r.random() < .25) * int(r.integers(2, 7))):
            i = sec(t + r.random() * .09); b = pan(burst(r, .025, r.uniform(.0008, .004), bp(r.uniform(900, 5200), 1.2), tail=.005) * np.exp(r.normal(-1.2, .7)), r.uniform(-.6, .6)); m = b.shape[-1]
            if i + m < n: y[:, i:i + m] += b
    return loop(flut + hiss + y * 1.6, 1.0)
def gull(k=0):
    r = rng(950 + k); o = []
    for i in range(int(r.integers(2, 5))):
        n = sec(.34); t = tt(n) / .34; f = (980 + 900 * np.exp(-((t - .28) / .22) ** 2) - 250 * t) * r.uniform(.95, 1.06); c = np.cumsum(f) / SR; o.append((i * r.uniform(.30, .36), sum(a * np.sin(TAU * h * c) for h, a in ((1, .5), (2, 1), (3, .55), (4, .3), (5, .15))) * step(t / .12) * step((1 - t) / .4) * (1 - .1 * i)))
    y = layer(*o); return wet(y / np.abs(y).max(), "outdoors", .4, .7)
def shore(d=24.0, k=0):
    """Three waves, each one drawn up the sand and pulled back, with a gull or two far off."""
    r = rng(960 + k); n = sec(d + 2); t = tt(n); y = fx(noise2(r, n), lp(420), hp(60)) * .5; w = noise2(r, n, .8)
    for c in (3.5, 11.6, 19.3, 27.2):
        g = np.where(t < c, np.exp(-((t - c) / 1.5) ** 2), np.exp(-((t - c) / 2.6) ** 2)); y += fx(w * g, bp(520, .5)) * 1.5 + fx(w * g, bp(1500, .7)) * .28 + fx(w * np.exp(-((t - c - 1.1) / 1.6) ** 2), hp(2600), lp1(3500), lp(8000)) * .08
    for a, p in ((6.2, -.6), (15.8, .5)): q = pan(gull(int(a)), p) * .09; i = sec(a); y[:, i:i + q.shape[-1]] += q
    return loop(y, 2.0)
def door(k=0):
    """A latch, a hinge that complains, then wood against wood."""
    r = rng(980 + k); n = sec(.55); t = tt(n) / .55; rate = 26 + 34 * np.sin(np.pi * t) + drift(n, r, 5, 12); c = np.cumsum(rate) / SR; stick = (np.diff(np.floor(c), prepend=0) > 0) * r.uniform(.5, 1, n); creak = fx(stick * np.sin(np.pi * t) ** .7, bp(610, 9), tail=.1) * 5 + fx(stick * np.sin(np.pi * t), bp(1320, 12), tail=.1) * 3.5 + fx(stick, bp(2450, 10), tail=.1) * 1.2
    latch = layer(modes(1500, ((1, 1, .06), (1.7, .7, .05), (2.9, .4, .03)), .1, .8, k) * .3, burst(r, .01, .002, bp(3000, .8)) * .6); shut = layer(modes(118, WOOD, .3, 1, k, loose=.03) * .6, burst(r, .05, .01, bp(900, .7)) * .6, thump(110, 66, .2, .05) * .8)
    return wet(fade(layer(latch, (.05, creak / np.abs(creak).max() * .5), (.60, shut * .55)), .001, .08), "wood", .25, .4)

ALL = {"chop": (chop, 4), "mine": (mine, 4), "smith": (hammer, 3), "hit": (hit, 4), "block": (clang, 3), "splash": (splash, 3), "coins": (coins, 3), "door": (door, 2), "cow": (cow, 2), "gull": (gull, 3)}
ALL.update({"cluck": (cluck, 3), "baa": (baa, 3), "honk": (honk, 2), "squeak": (squeak, 3), "growl": (growl, 3)})
ALL.update({"step_" + g: (lambda k, g=g: footstep(g, k), 4) for g in GROUND}); ALL.update({"goblin_" + q: (lambda k, q=q: goblin(q, k), 3 if q != "death" else 1) for q in ("attack", "hurt", "death")})
LOOPS = {"loop_fire": fire, "loop_shore": shore}
# How loud each family sits: LUFS of its loudest 0.4 s. Steps are heard thousands of times an hour, so they are the quietest.
LEVEL = {"step": -31, "gull": -27, "loop": -28, "cow": -24, "cluck": -27, "baa": -25, "honk": -21, "squeak": -24, "growl": -22, "door": -23, "coins": -22, "chop": -21, "mine": -21, "smith": -21, "splash": -22, "goblin": -20, "hit": -19.5, "block": -19.5}

if __name__ == "__main__":
    out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "proto"); only = sys.argv[2].split(",") if len(sys.argv) > 2 else None; os.makedirs(out, exist_ok=True)
    for n, (fn, takes) in ALL.items():
        if only and n not in only: continue
        for k in range(takes): save(f"{out}/sfx_{n}_{k + 1}.ogg", fn(k), loud=LEVEL.get(n, LEVEL.get(n.split("_")[0], -21)), q=3)
    for n, fn in LOOPS.items():
        if only and n not in only: continue
        save(f"{out}/{n}.ogg", fn(), loud=LEVEL["loop"], q=2)
    print("made", len([f for f in os.listdir(out) if f.startswith(("sfx_", "loop_"))]))
