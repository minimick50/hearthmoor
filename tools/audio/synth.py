"""A small orchestra in numpy: strings, winds, organ, choir, drums, bells, reverb and a mixer. Needs numpy and ffmpeg, nothing else.

How it works
- Filters are frequency responses, applied with one FFT each. Every response below is a real analogue filter, so nothing rings before the hit.
- Plucked strings solve the whole Karplus-Strong loop in the frequency domain, so they are in tune at any pitch and need no sample loop.
- Winds are sums of harmonics whose brightness follows the loudness, which is what makes a horn sound like a horn.
- Songs are mixed on a circle: a note or an echo that runs past the end comes back in at the start, so the loop has no seam.
"""
import os, subprocess, wave
import numpy as np

SR = 44100
TAU = 2 * np.pi

def sec(d): return int(round(d * SR))
def tt(n): return np.arange(n) / SR
def rng(seed): return np.random.default_rng(abs(int(seed)) + 1)
def db(x): return 10 ** (x / 20)
def size(n): return 1 << int(np.ceil(np.log2(max(2, n))))
def step(x): x = np.clip(x, 0, 1); return x * x * (3 - 2 * x)

NAMES = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
def midi(s):
    """'F#4' -> 66"""
    if not isinstance(s, str): return s
    k = NAMES[s[0]] + s.count("#") - s[1:].count("b")
    return k + 12 * (int(s.lstrip("ABCDEFG#b")) + 1)
def hz(m): return 440 * 2 ** ((midi(m) - 69) / 12)

# ------------------------------------------------------------------ filters
def lp1(fc): return lambda f: 1 / (1 + 1j * f / fc)
def lp(fc, q=.707): return lambda f: 1 / (1 + 1j * f / (q * fc) - (f / fc) ** 2)
def hp(fc, q=.707): return lambda f: -(f / fc) ** 2 / (1 + 1j * f / (q * fc) - (f / fc) ** 2)
def bp(fc, q): return lambda f: (1j * f / (q * fc)) / (1 + 1j * f / (q * fc) - (f / fc) ** 2)
def body(modes, direct=1.0): return lambda f: direct + sum(g * bp(c, q)(f) for c, q, g in modes)

def fx(x, *hs, tail=0.0):
    """Runs x (mono or stereo) through frequency responses. tail: seconds to keep for the ringing."""
    n = x.shape[-1]; m = n + sec(tail); N = size(m + sec(.2)); f = np.fft.rfftfreq(N, 1 / SR); X = np.fft.rfft(x, N)
    for h in hs: X = X * h(f)
    return np.fft.irfft(X, N)[..., :m]

def fade(x, a=.002, b=.01):
    n = x.shape[-1]; i = min(sec(a), n // 2); j = min(sec(b), n // 2); x = x.copy()
    if i: x[..., :i] *= np.linspace(0, 1, i)
    if j: x[..., -j:] *= np.linspace(1, 0, j)
    return x

def layer(*xs):
    """Adds sounds of different lengths. A pair (delay, sound) starts later."""
    xs = [(0, x) if not isinstance(x, tuple) else x for x in xs]
    n = max(sec(d) + x.shape[-1] for d, x in xs); st = any(x.ndim == 2 for _, x in xs); o = np.zeros((2, n) if st else n)
    for d, x in xs: i = sec(d); o[..., i:i + x.shape[-1]] += x
    return o

def pan(x, p):
    """p: -1 left, 0 middle, 1 right."""
    a = (np.clip(p, -1, 1) + 1) * np.pi / 4
    if x.ndim == 2: return np.stack([x[0] * np.cos(a) * 1.414, x[1] * np.sin(a) * 1.414])
    return np.stack([x * np.cos(a), x * np.sin(a)])

# ------------------------------------------------------------------ plucked and struck strings
def string(f0, dur, vel=.7, seed=0, beta=.13, t60=3.0, damp=2600., stiff=1e-4, hard=1.0, scrape=.35):
    """One string. beta: where it is plucked (0 bridge, .5 middle). damp: above this pitch it dies faster. stiff: piano-like stretch."""
    n = sec(dur); N = size(int(n * 1.5)); f = np.fft.rfftfreq(N, 1 / SR); D = SR / f0; L = int(D) + 1; r = rng(seed)
    e = np.zeros(N); e[:L] = scrape * r.uniform(-1, 1, L); e[0] += (1 - scrape) * np.sqrt(L)
    X = np.fft.rfft(e) * lp1(700 + 7000 * hard * vel ** 1.5)(f) ** 2 * (1 - np.exp(-1j * TAU * f * beta / f0))
    part = np.sqrt((np.sqrt(1 + 4 * stiff * (f / f0) ** 2) - 1) / (2 * stiff))
    loss = 10 ** (-3 / f0 / (t60 / (1 + (f / damp) ** 1.5)))
    y = np.fft.irfft(X / (1 - loss * np.exp(-1j * TAU * part)), N)[:n]
    return y / (np.abs(y).max() + 1e-9) * (.35 + .65 * vel)

LUTE = body([(118, 7, 1.3), (205, 9, 1.9), (330, 8, 1.1), (480, 7, .9), (760, 6, .7), (1250, 4, .6), (2700, 2.5, .6)], .4)
HARP = body([(160, 4, .8), (290, 4, .9), (520, 3, .6), (1100, 2, .4)], .6)
BASS = body([(62, 3, .8), (105, 5, 1.3), (190, 5, .9), (420, 3, .4)], .5)
DULC = body([(180, 5, .8), (420, 5, .8), (900, 3, .7), (2300, 2, .7)], .5)

def lute(m, dur, vel=.7, seed=0):
    """Two strings to a note, a hair apart, as on a real lute."""
    f = hz(m); d = max(dur, .9) + .5; r = rng(seed)
    a = string(f, d, vel, seed, r.uniform(.11, .17), 2.6, 2400, 8e-5); b = string(f * 2 ** (r.uniform(1.5, 4) / 1200), d, vel, seed + 77, .14, 2.4, 2400, 8e-5)
    y = fx(layer(a, (.0015, b * .8)), LUTE, hp(70), lp(7500)); return release(y, dur, .12)
def harp(m, dur, vel=.7, seed=0): return release(fx(string(hz(m), max(dur, 1.6) + .8, vel * .9, seed, .32, 4.2, 1700, 3e-5, .6, .18), HARP, hp(60)), max(dur, 1.4), .5)
def bass(m, dur, vel=.7, seed=0): return release(fx(string(hz(m), dur + .5, vel * .8, seed, .24, 2.2, 620, 5e-5, .5, .25), BASS, hp(35), lp(2600)), dur, .13)
def dulcimer(m, dur, vel=.7, seed=0):
    f = hz(m); d = max(dur, 1.2) + .4
    return release(fx(layer(string(f, d, vel, seed, .09, 2.8, 4200, 2e-4, 1.6, .5), (.001, string(f * 1.0016, d, vel, seed + 9, .09, 2.8, 4200, 2e-4, 1.6, .5))), DULC, hp(120)), max(dur, 1.0), .3)

def release(y, dur, r):
    """Damps a ringing note when it should stop."""
    n = y.shape[-1]; t = tt(n); return y * np.where(t < dur, 1, np.exp(-(t - dur) / (r / 3))) * np.clip((n / SR - t) / .01, 0, 1)

# ------------------------------------------------------------------ blown and bowed
def saw(cyc):
    """A band-limited sawtooth from a phase counted in cycles."""
    d = np.gradient(cyc); p = cyc % 1.0; y = 2 * p - 1
    a = p < d; q = p[a] / d[a]; y[a] -= 2 * q - q * q - 1
    b = p > 1 - d; q = (p[b] - 1) / d[b]; y[b] -= q * q + 2 * q + 1
    return y

def drift(n, r, depth, rate=3.0):
    """Slow random wander, for pitch and loudness that is never quite still."""
    k = int(n / SR * rate) + 4; return np.interp(np.arange(n), np.linspace(0, n, k), r.normal(0, depth, k))

def pitch(f0, n, r, vib=.004, rate=5.2, late=.22, scoop=.010):
    """Phase in cycles. Vibrato is added to the frequency and then summed, so its depth stays put however long the note is."""
    t = tt(n); v = vib * step((t - late) / .45)
    f = f0 * (1 + v * np.sin(TAU * (rate + r.uniform(-.3, .3)) * t + r.uniform(0, TAU)) - scoop * np.exp(-t / .02) + drift(n, r, .0006))
    return np.cumsum(f) / SR

def shape(n, dur, a, r, swell=.12):
    """Attack, a gentle swell, release."""
    t = tt(n); return step(t / a) * step((dur + r - t) / r) * (1 - swell + swell * np.sin(np.pi * np.clip(t / max(dur, .05), 0, 1)))

def even(y, vel, level=.16):
    """Every note of a steady instrument comes out equally strong, whatever its pitch."""
    n = y.shape[-1]; m = y[..., n // 5: max(n // 5 + 200, n * 3 // 5)]; return y * level / (np.sqrt((m ** 2).mean()) + 1e-9) * (.35 + .65 * vel)

def flute(m, dur, vel=.7, seed=0, breath=1.0):
    f0 = hz(m); n = sec(dur + .12); r = rng(seed); e = shape(n, dur, .05 + .03 * (1 - vel), .1); cy = pitch(f0, n, r); hi = np.clip((f0 - 300) / 1200, 0, 1); b = .5 + .7 * vel - .35 * hi
    y = sum(a * b ** min(k, 3) * e ** (1 + .3 * k) * np.sin(TAU * (k + 1) * cy + p) for k, (a, p) in enumerate(((1, 0), (.62, .4), (.36, 1.1), (.13, .2), (.07, 2.), (.035, 1.))) if (k + 1) * f0 < 15000)
    w = r.normal(0, 1, n); air = fx(w, bp(f0, 4)) * .5 + fx(w, bp(2.02 * f0, 3)) * .5 + fx(w, hp(2500), lp(9000)) * .16; t = tt(n)
    chiff = fx(w, bp(min(3 * f0, 9000), 3)) * np.exp(-((t - .022) / .016) ** 2)
    return even(y * .62 + breath * (.055 * e * air + .16 * chiff), vel)

def horn(m, dur, vel=.7, seed=0, bright=1.0, atk=.07):
    """Louder means brighter: the cut-off follows the envelope."""
    f0 = hz(m); n = sec(dur + .16); r = rng(seed); e = shape(n, dur, atk, .14, .18) * (1 + drift(n, r, .02)); cy = pitch(f0, n, r, .0012, 4.8, .5, .014)
    cut = (330 + 1500 * bright * (e * vel) ** 1.5); y = np.zeros(n)
    for k in range(1, min(26, int(9000 / f0)) + 1): y += e / (1 + (k * f0 / cut) ** 3) * (.75 if k == 1 else 1) * np.sin(TAU * k * cy + r.uniform(0, .6))
    y = fx(y, body([(480, 1.6, .8), (1300, 2, .25)], .7), lp(5200)) + fx(r.normal(0, 1, n), bp(1100, 1)) * e * .008
    return even(y, vel)

def strings(m, dur, vel=.7, seed=0, players=6, atk=.13, spread=.7, tone=1.0):
    """A bowed section in stereo. players=1 is a solo fiddle or cello."""
    f0 = hz(m); n = sec(dur + .24); o = np.zeros((2, n)); r = rng(seed)
    for k in range(players):
        d = r.uniform(0, .022) if players > 1 else 0; cy = pitch(f0 * 2 ** (r.normal(0, 4.5 if players > 3 else 1) / 1200), n, r, .0042 + r.uniform(-.001, .001), r.uniform(5.0, 6.2), .18, .006)
        e = shape(n, dur, atk * r.uniform(.8, 1.25), .2, .16) * (1 + drift(n, r, .05, 6)); s = np.roll(saw(cy + r.random()) * e, sec(d)); s[:sec(d)] = 0
        o += pan(s, (2 * (k + .5) / players - 1) * spread if players > 1 else 0)
    o += r.normal(0, 1, (2, n)) * shape(n, dur, atk, .2) * .05 * np.sqrt(players)
    c = 1700 + 3600 * vel * tone
    o = fx(o, body([(275, 5, .8), (460, 6, .8), (560, 6, .6), (1000, 2, .35), (2500, 1.4, .8)], .45), lp(c, .6), hp(max(60, f0 * .7)))
    return even(o, vel, .11)
def fiddle(m, dur, vel=.7, seed=0, **kw): return strings(m, dur, vel, seed, **{**dict(players=1, atk=.055, spread=0, tone=1.25), **kw})
def cello(m, dur, vel=.7, seed=0, **kw): return strings(m, dur, vel, seed, **{**dict(players=2, atk=.11, spread=.15, tone=.55), **kw})

def reed(m, dur, vel=.7, seed=0):
    """Shawm or bagpipe chanter: a narrow pulse through two nasal formants."""
    f0 = hz(m); n = sec(dur + .08); r = rng(seed); cy = pitch(f0, n, r, .003, 5.6, .3, .02); e = shape(n, dur, .03, .06, .05)
    y = (saw(cy) - saw(cy + .22)) * e; return even(fx(y, body([(1050, 3, 1.4), (2900, 3, 1.0), (520, 3, .4)], .15), lp(6500), hp(200)), vel)

def organ(m, dur, vel=.7, seed=0, stops=((.5, .35), (1, 1), (2, .6), (3, .22), (4, .3))):
    """Pipe ranks: each stop is (pitch ratio, level) with its own few harmonics, a puff of air at the start and a steady tone."""
    f0 = hz(m); n = sec(dur + .1); r = rng(seed); t = tt(n); o = np.zeros((2, n))
    for q, g in stops:
        f = f0 * q * 2 ** (r.normal(0, 1.4) / 1200)
        if f > 9000: continue
        e = step((t - r.uniform(0, .012)) / (.02 + 9 / f)) * step((dur + .09 - t) / .09)
        y = sum(a * np.sin(TAU * k * f * t + r.uniform(0, TAU)) for k, a in ((1, 1), (2, .42), (3, .26), (4, .12), (5, .08), (6, .05)) if k * f < 14000) * e
        y += fx(r.normal(0, 1, n), bp(min(5 * f, 12000), 6)) * np.exp(-t / .03) * .14 + fx(r.normal(0, 1, n), bp(2 * f, 2)) * e * .015
        o += pan(y * g, r.uniform(-.45, .45))
    return even(o, .5 + .5 * vel, .11)

VOWEL = {"a": (((800, 80, 0), (1150, 90, -5), (2850, 120, -24), (3600, 130, -28)), ((620, 70, 0), (1060, 80, -6), (2450, 115, -9), (2700, 125, -10), (3000, 140, -20))),
    "o": (((450, 70, 0), (800, 80, -10), (2830, 100, -22), (3800, 130, -26)), ((400, 55, 0), (775, 80, -10), (2500, 100, -16), (2700, 120, -16), (2950, 130, -30))),
    "u": (((325, 50, 0), (700, 60, -14), (2700, 170, -32), (3800, 180, -38)), ((350, 45, 0), (600, 70, -18), (2550, 100, -24), (2800, 120, -20), (3100, 120, -30)))}
def choir(m, dur, vel=.7, seed=0, vowel="a", singers=8, atk=.28):
    """Buzzing voices, each with its own drift and vibrato, through the resonances of an open mouth."""
    f0 = hz(m); n = sec(dur + .45); r = rng(seed); o = np.zeros((2, n)); high = midi(m) >= 60
    for k in range(singers):
        cy = pitch(f0 * 2 ** (r.normal(0, 7) / 1200), n, r, r.uniform(.004, .009), r.uniform(4.9, 6.1), r.uniform(.1, .5), .012) + drift(n, r, .012, 5)
        e = shape(n, dur, atk * r.uniform(.8, 1.4), .4, .2) * (1 + drift(n, r, .06, 4)); o += pan(saw(cy + r.random()) * e, r.uniform(-.8, .8))
    o += r.normal(0, 1, (2, n)) * shape(n, dur, atk, .4) * .10 * np.sqrt(singers)
    form = lambda f: sum(db(g) * bp(c * (1 if high else 1.0), c / w)(f) for c, w, g in VOWEL[vowel][0 if high else 1])
    return even(fx(o, lp1(1400), form, hp(90)), vel, .11)

# ------------------------------------------------------------------ struck things: every one is a list of modes
def modes(f0, table, dur, vel=.7, seed=0, bend=0.0, bend_t=.03, soft=0.0, loose=.004):
    """table: (ratio, level, seconds to fall 60 dB). soft: how much a gentle hit dulls the high modes."""
    n = sec(dur); t = tt(n); r = rng(seed); y = np.zeros(n); wob = np.cumsum(1 + bend * vel * np.exp(-t / bend_t)) / SR
    for q, a, d in table:
        f = f0 * q * (1 + r.normal(0, loose))
        if f < SR * .45: y += a * r.uniform(.8, 1.2) * vel ** (1 + soft * np.log2(max(1, q))) * np.exp(-6.9 * t / d) * np.sin(TAU * f * wob + r.uniform(0, .5))
    return y
SKIN = ((1, 1, 1), (1.594, .62, .62), (2.136, .5, .45), (2.296, .3, .42), (2.653, .32, .34), (2.918, .25, .3), (3.156, .2, .26), (3.5, .16, .22), (4.06, .12, .18))
def drum(f0=88, dur=.7, vel=.8, seed=0, t60=.55, slap=.25, bend=.28):
    """Frame drum, tabor or war drum. slap: how much hand or stick you hear."""
    r = rng(seed); y = modes(f0, [(q, a, d * t60) for q, a, d in SKIN], dur, vel, seed, bend, .028, .5, .01)
    w = r.normal(0, 1, sec(.09)) * np.exp(-tt(sec(.09)) / .012); return fade(layer(y * .6, fx(w, bp(f0 * 9, .9), tail=.05) * slap * vel * 1.4), .0008, .05)
def timpani(m, dur=2.2, vel=.7, seed=0):
    y = modes(hz(m), ((1, 1, 2.4), (1.504, .7, 1.9), (1.99, .45, 1.5), (2.44, .25, 1.1), (2.89, .15, .9)), dur, vel, seed, .03, .05, .5)
    w = rng(seed).normal(0, 1, sec(.06)) * np.exp(-tt(sec(.06)) / .01); return fade(layer(y * .55, fx(w, lp(500), tail=.05) * .5 * vel), .001, .2)
def jingle(dur=.16, vel=.6, seed=0):
    """One shake of a tambourine: a dozen little brass plates knocking at random."""
    n = sec(dur + .25); r = rng(seed); y = np.zeros(n)
    for _ in range(14):
        i = sec(min(abs(r.normal(0, .02)), .1)); f = r.uniform(4200, 13500); k = n - i; y[i:] += r.uniform(.3, 1) * np.exp(-tt(k) / r.uniform(.02, .07)) * np.sin(TAU * f * tt(k) + r.uniform(0, 6))
    return fade(y * .09 * vel, .0005, .03)
def shaker(dur=.09, vel=.5, seed=0): n = sec(dur + .06); t = tt(n); return fx(rng(seed).normal(0, 1, n) * step(t / .02) * np.exp(-np.maximum(0, t - .03) / .025), hp(4500), lp(12000)) * .12 * vel
def swell(dur=2.0, vel=.6, seed=0, cut=6500):
    """A cymbal rolled louder and louder."""
    n = sec(dur + 1.6); t = tt(n); r = rng(seed); e = np.where(t < dur, (t / dur) ** 2.6, np.exp(-(t - dur) / .45)); y = r.normal(0, 1, (2, n)) * .5
    for _ in range(50): y += pan(np.sin(TAU * r.uniform(400, 9000) * t + r.uniform(0, 6)) * .12, r.uniform(-1, 1))
    return fade(fx(y * e, hp(900), lp(cut)) * .16 * vel, .01, .2)
def glock(m, dur=1.6, vel=.6, seed=0): return fade(modes(hz(m), ((1, 1, 1.9), (2.756, .35, .8), (5.404, .16, .35), (8.93, .06, .15)), dur, vel, seed, soft=.4, loose=.0006) * .4, .0006, .2)
def bell(f0, dur=4.0, vel=.7, seed=0):
    """A tower bell. f0 is the note you name it by; the hum is an octave under."""
    y = modes(f0, ((.5, .5, 6), (1, .8, 4.2), (1.0035, .5, 4.2), (1.183, .75, 3.2), (1.506, .4, 2.2), (2, .9, 2.4), (2.514, .3, 1.4), (2.662, .3, 1.3), (3.011, .4, 1.1), (4.166, .25, .7), (5.433, .15, .45), (6.79, .1, .3)), dur, vel, seed, soft=.2, loose=.001)
    w = rng(seed).normal(0, 1, sec(.03)) * np.exp(-tt(sec(.03)) / .004); return fade(layer(y * .28, fx(w, bp(3200, .8), tail=.03) * .3 * vel), .0006, .5)

# ------------------------------------------------------------------ space
BANDS = ((0, 250, 1.12), (250, 500, 1.08), (500, 1000, 1.0), (1000, 2000, .92), (2000, 4000, .74), (4000, 8000, .5), (8000, 23000, .28))
def space(t60=1.3, pre=.012, early=.5, width=1.0, dark=1.0, seed=5):
    """A room's echo pattern in stereo: a few early bounces, then noise whose high notes die first."""
    n = sec(t60 * 1.15 + pre); r = rng(seed); t = tt(n); W = np.fft.rfft(r.normal(0, 1, (2, n))); f = np.fft.rfftfreq(n, 1 / SR); tail = np.zeros((2, n))
    for lo, hi, k in BANDS:
        g = step((f - lo * .85) / (lo * .3 + 1)) * (1 - step((f - hi * .85) / (hi * .3)))
        tail += np.fft.irfft(W * g, n) * np.exp(-6.9 * t / (t60 * k ** dark))
    tail *= step((t - pre) / (.012 + .02 * min(t60, 3) / 3)); tail /= np.sqrt((tail ** 2).sum() / 2)
    o = np.zeros((2, n))
    for _ in range(14):
        a = r.uniform(.006, .02 + .03 * min(t60, 2.5)); i = sec(pre * .5 + a)
        if i < n: o[:, i] += pan(np.ones(1), r.uniform(-1, 1))[:, 0] * r.choice((-1, 1)) * np.exp(-a / .03)
    o = fx(o, lp(6500), hp(150))[:, :n]; o /= np.sqrt((o ** 2).sum() / 2) + 1e-9
    y = tail + early * o; m = y.mean(0); return m + (y - m) * width
ROOMS = {"town": dict(t60=1.25, pre=.010), "hall": dict(t60=2.2, pre=.022), "chapel": dict(t60=3.6, pre=.03, dark=1.2), "cave": dict(t60=3.0, pre=.04, early=.9, dark=1.7), "outdoors": dict(t60=.7, pre=.03, early=.8, dark=1.5), "wood": dict(t60=.5, pre=.004, early=.9)}

def wet(x, room="outdoors", mix=.2, tail=None):
    """Puts one effect in a space. Returns stereo."""
    k = dict(ROOMS[room]); ir = space(**k); s = x if x.ndim == 2 else np.stack([x, x]); n = s.shape[-1] + sec(k["t60"] if tail is None else tail); N = size(n + ir.shape[-1])
    o = np.fft.irfft(np.fft.rfft(s, N) * np.fft.rfft(ir, N), N)[:, :n] * mix; o[:, :s.shape[-1]] += s; return fade(o, 0, .08)

# ------------------------------------------------------------------ mixing
def heard(x):
    """How loud a stereo part sounds while it is playing, in dB. A short version of the broadcast loudness rule: weight, take 0.4 s blocks, ignore the quiet ones."""
    f = np.fft.rfftfreq(x.shape[-1], 1 / SR); w = np.fft.irfft(np.fft.rfft(x) * hp(38, .5)(f) * (1 + .585 * step(f / 2600)), x.shape[-1]); k = sec(.4)
    p = (w[:, :x.shape[-1] // k * k].reshape(2, -1, k) ** 2).mean(2).sum(0) + 1e-12; L = 10 * np.log10(p); ok = L > L.max() - 25; ok &= L > 10 * np.log10(p[ok].mean()) - 10; return 10 * np.log10(p[ok].mean()) - .7

class Part:
    """One player or group. Its level is set by measuring it, so a mix can be balanced without ears."""
    def __init__(s, song, name, level, inst, where, send, kw): s.song, s.name, s.level, s.inst, s.where, s.send, s.kw = song, name, level, inst, where, send, kw
    def __enter__(s): s.dry = np.zeros((2, s.song.n), "f4"); return s
    def put(s, at, y, gain=1.0, where=None):
        """at: beat. Whatever runs past the end of the loop comes back in at its start."""
        n = s.song.n; y = pan(y, s.where if where is None else where) * gain; i = int(round(at * s.song.beat * SR)) % n; k = 0
        while k < y.shape[-1]: j = min(y.shape[-1] - k, n - i); s.dry[:, i:i + j] += y[:, k:k + j]; k += j; i = 0
    def note(s, at, m, beats, vel=.7, gain=1.0, loose=.007, where=None, **kw):
        """A played note: a little early or late, a little louder or softer, one of three takes."""
        g = s.song; kw = {**s.kw, **kw}; v = round(float(np.clip(vel * g.r.normal(1, .045), .05, 1)) * 12) / 12; d = round(beats * g.beat, 3); take = int(g.r.integers(3)); key = (s.inst.__name__, midi(m), d, v, take, tuple(kw.items()))
        if key not in g.memo: g.memo[key] = s.inst(m, d, v, seed=midi(m) * 31 + take * 1009, **kw)
        g.score.append((s.name, at, midi(m), beats, v)); s.put(at + g.r.normal(0, loose) / g.beat, g.memo[key], gain, where)
    def tune(s, at, text, vel=.7, up=0, legato=1.0, rise=.12, **kw):
        """'D5:1.5 C5:.5 R:1' from a beat. Each phrase (split by |) swells to its middle. Returns the beat after the last note."""
        for ph in text.split("|"):
            ev = [x.split(":") for x in ph.split()]; tot = sum(float(d) for _, d in ev); p = 0.0
            for nm, d in ev:
                d = float(d)
                if nm != "R": s.note(at + p, midi(nm) + up, d * legato, vel * (1 - rise + 2 * rise * np.sin(np.pi * min(1, (p + d / 2) / tot))) * (1.05 if p % 1 == 0 else .97), **kw)
                p += d
            at += tot
        return at
    def __exit__(s, *_):
        g = s.song
        if s.dry.any(): k = db(s.level - heard(s.dry)); g.dry += s.dry * k; g.send += s.dry * k * s.send; g.levels[s.name] = s.level
        s.dry = None

class Song:
    """A loop of a fixed number of beats."""
    def __init__(s, bpm, beats, room="town", seed=1): s.beat = 60 / bpm; s.beats = beats; s.n = int(round(beats * s.beat * SR)); s.dry = np.zeros((2, s.n)); s.send = np.zeros((2, s.n)); s.room = room; s.r = rng(seed); s.memo = {}; s.score = []; s.levels = {}
    def part(s, name, level, inst=None, where=0.0, send=.3, **kw):
        """level: dB against the tune, which sits at 0."""
        return Part(s, name, level, inst, where, send, kw)
    def master(s, mix=.55, drive=1.0):
        ir = space(**ROOMS[s.room]); N = s.n; w = np.zeros((2, N))
        for k in range(0, ir.shape[-1], N): c = ir[:, k:k + N]; w[:, :c.shape[-1]] += c
        o = s.dry + mix * np.fft.irfft(np.fft.rfft(s.send) * np.fft.rfft(w), N); o = np.fft.irfft(np.fft.rfft(o) * hp(32)(np.fft.rfftfreq(N, 1 / SR)), N)
        o = o / np.percentile(np.abs(o), 99.95) * drive; return np.tanh(o * .9) / np.tanh(.9)

# ------------------------------------------------------------------ files
def loudness(path):
    """Integrated loudness in LUFS, measured by ffmpeg."""
    e = subprocess.run(["ffmpeg", "-nostats", "-i", path, "-af", "ebur128=peak=true", "-f", "null", "-"], capture_output=True, text=True).stderr.split("Summary:")[-1]
    g = lambda k: float(next(l for l in e.splitlines() if k in l).split(":")[1].split()[0]); return g("I:"), g("Peak:")
def write_wav(path, x, rate=SR):
    x = np.atleast_2d(x); x = np.clip(x, -1, 1)
    with wave.open(path, "wb") as w: w.setnchannels(x.shape[0]); w.setsampwidth(2); w.setframerate(rate); w.writeframes((x.T * 32767).astype("<i2").tobytes())
def loudest(x):
    """The loudest 0.4 seconds of a sound, in LUFS. This is how loud a short effect seems."""
    x = np.pad(np.atleast_2d(x), ((0, 0), (sec(.4), sec(.4)))); n = x.shape[-1]; f = np.fft.rfftfreq(n, 1 / SR); w = np.fft.irfft(np.fft.rfft(x) * hp(38, .5)(f) * (1 + .585 * step((f - 800) / 2000)), n)
    c = np.cumsum((w ** 2).sum(0) * (2 if x.shape[0] == 1 else 1)); k = sec(.4); return 10 * np.log10((c[k:] - c[:-k]).max() / k + 1e-12) - .7
def save(path, x, peak=-1.5, lufs=None, loud=None, q=3, rate=None):
    """Writes an ogg. Give loud (LUFS of the loudest moment) for effects, or lufs (average) for music. Never goes over peak. Returns (LUFS, peak)."""
    tmp = path + ".tmp.wav"; x = np.atleast_2d(x); x = x / (np.abs(x).max() + 1e-9) * db(peak)
    if loud is not None: x = x * min(1, db(loud - loudest(x)))
    write_wav(tmp, x)
    if lufs is not None:
        now, _ = loudness(tmp); x = x * db(min(0, lufs - now)); write_wav(tmp, x)
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", tmp] + (["-ar", str(rate)] if rate else []) + ["-c:a", "libvorbis", "-q:a", str(q), path], check=True); got = loudness(path); os.remove(tmp); return got
