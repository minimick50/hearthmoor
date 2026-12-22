"""The town theme: 76 bars of 3/4, just over two minutes. Run: python3 track_town.py [out.ogg]
Shape: introduction (lute and harp) - tune on the flute - tune on the fiddle with the flute answering - horns take a new tune in the minor -
everybody - quiet ending that leads back into the introduction."""
import sys, os, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from synth import *

BPM = 112
# Low to high, as a lute would hold them. The F chord is the "old" sound: it does not belong to G major.
CH = {"G": "G2 D3 G3 B3 D4", "C": "C3 G3 C4 E4 G4", "D": "D3 A3 D4 F#4 A4", "Em": "E2 B2 E3 G3 B3", "Am": "A2 E3 A3 C4 E4", "F": "F2 C3 F3 A3 C4", "Bm": "B2 F#3 B3 D4 F#4"}
INTRO = "G F C D".split()
A = "G G F C G Em Am D G G F C Em C D G".split()
B = "Em Em C C G G D D Em Bm C G Am C D D".split()
END = "Em C G D Em C Am D".split()
BARS = INTRO + A + A + B + A + END
AT = {"intro": 0, "a1": 4, "a2": 20, "b": 36, "a3": 52, "end": 68}
BEATS = len(BARS) * 3
LOUD = [.45] * 4 + [.52] * 16 + [.64] * 16 + [.66 + .018 * i for i in range(16)] + [.88] * 16 + [.6, .56, .54, .52, .5, .47, .44, .4]

TUNE = ("D5:1.5 C5:.5 B4:1 G4:1 B4:1 D5:1 F5:1.5 E5:.5 C5:1 E5:2 D5:.5 C5:.5 | D5:1.5 C5:.5 B4:1 G4:1 B4:1 E5:1 C5:1.5 B4:.5 A4:1 A4:2 B4:.5 C5:.5 | "
        "D5:1.5 C5:.5 B4:1 G4:1 B4:1 D5:1 F5:1.5 G5:.5 A5:1 G5:2 E5:1 | G5:1.5 F#5:.5 E5:1 C5:1 E5:1 D5:.5 C5:.5 B4:1 A4:1 F#4:1 G4:3")
UNDER = ("B4:1.5 A4:.5 G4:1 D4:1 G4:1 B4:1 C5:1.5 C5:.5 A4:1 C5:2 B4:.5 A4:.5 | B4:1.5 A4:.5 G4:1 E4:1 G4:1 B4:1 A4:1.5 G4:.5 E4:1 F#4:2 G4:.5 A4:.5 | "
         "B4:1.5 A4:.5 G4:1 D4:1 G4:1 B4:1 A4:1.5 C5:.5 F5:1 E5:2 C5:1 | B4:1.5 B4:.5 G4:1 G4:1 C5:1 B4:.5 A4:.5 G4:1 F#4:1 D4:1 D4:3")
ANSWER = ("R:9 R:1 G5:.5 A5:.5 G5:1 | B5:3 B5:2 G5:1 A5:3 R:1 F#5:.5 G5:.5 A5:1 | R:9 R:1 C6:.5 B5:.5 G5:1 | B5:2 G5:1 E5:3 D5:2 C5:1 R:.5 D5:.5 G5:.5 A5:.5 B5:1")
HORN = ("E4:2 F#4:1 G4:3 G4:1 F#4:1 E4:1 C4:2 D4:1 | D4:2 B3:1 G4:2 A4:1 F#4:3 D4:2 R:1 | E4:2 F#4:1 F#4:1 D4:2 G4:2 E4:1 D4:2 B3:1 | C4:1 D4:1 E4:1 G4:2 E4:1 A4:3 F#4:1 G4:1 A4:1")
HORN2 = ("B3:2 D4:1 E4:3 E4:1 D4:1 C4:1 G3:2 B3:1 | B3:2 G3:1 D4:2 E4:1 D4:3 A3:2 R:1 | G3:2 A3:1 D4:1 B3:2 E4:2 C4:1 B3:2 G3:1 | A3:1 B3:1 C4:1 E4:2 C4:1 F#4:3 D4:1 E4:1 F#4:1")
RUNS = ("R:21 A5:.5 G5:.5 F#5:.5 E5:.5 D5:.5 C5:.5 | B4:3 R:3 E5:1.5 G5:1.5 D5:1 G5:.5 A5:.5 B5:1 | C6:1.5 B5:.5 A5:1 G5:3 F#5:1 E5:.5 F#5:.5 G5:.5 E5:.5 D5:.5 E5:.5 F#5:.5 G5:.5 A5:.5 B5:.5")
FAREWELL = "E5:2 D5:1 C5:2 E5:1 D5:2 B4:1 A4:3 | B4:1 D5:1 E5:1 E5:1.5 D5:.5 C5:1 C5:1 B4:1 A4:1 A4:1 F#4:1 D4:1"

def lead(prev, chord):
    """Three upper voices for the strings, moving as little as possible from the last chord."""
    tones = sorted({midi(x) % 12 for x in CH[chord].split()}); best, cost = None, 1e9
    pool = [12 * o + p for o in range(4, 7) for p in tones if 53 <= 12 * o + p <= 76]
    for i, a in enumerate(pool):
        for j in range(i + 1, len(pool)):
            for k in range(j + 1, len(pool)):
                v = (a, pool[j], pool[k])
                if len({x % 12 for x in v}) < 3 or v[2] - v[0] > 16: continue
                c = sum(abs(x - y) for x, y in zip(v, prev)) + .12 * abs(sum(v) / 3 - 64)
                if c < cost: best, cost = v, c
    return best

def make():
    s = Song(BPM, BEATS, "town", seed=8); note = lambda bar, k: midi(CH[BARS[bar]].split()[k])
    with s.part("flute", 0, flute, .12, .34) as p:
        p.tune(AT["a1"] * 3, TUNE, .62, legato=.96); p.tune(AT["a3"] * 3, TUNE, .85, legato=.95)
    with s.part("flute answers", -5, flute, .3, .42) as p:
        p.tune(AT["a2"] * 3, ANSWER, .6); p.tune(AT["b"] * 3, RUNS, .62); p.tune(AT["end"] * 3, FAREWELL, .45)
    with s.part("fiddle", -.5, fiddle, -.18, .34) as p: p.tune(AT["a2"] * 3, TUNE, .72, legato=1.0)
    with s.part("fiddle under", -5, fiddle, -.3, .34) as p: p.tune(AT["a3"] * 3, UNDER, .75, legato=1.0)
    with s.part("horns", -.5, horn, -.1, .5) as p: p.tune(AT["b"] * 3, HORN, .74, legato=.97)
    with s.part("second horn", -5, horn, .22, .5) as p: p.tune(AT["b"] * 3, HORN2, .66, legato=.97)
    with s.part("lute", -8, lute, -.38, .24) as p:
        pats = ((0, 2, 3, 4, 3, 2), (0, 1, 2, 3, 4, 3), (0, 2, 4, 3, 2, 3), (0, 3, 2, 4, 3, 1))
        for b in range(len(BARS)):
            if AT["b"] <= b < AT["b"] + 8: continue
            v = LOUD[b]; at = b * 3
            if AT["a3"] <= b < AT["end"]:
                for k in range(5): p.put(at + k * .022 / s.beat, lute(note(b, k), 1.1, v, seed=b % 3 * 7 + k), .8)
                for q in (1.5, 2, 2.5):
                    for k in (2, 3, 4): p.note(at + q + (4 - k) * .014 / s.beat, note(b, k), .5, v * (.62 if q % 1 else .8), .55)
            else:
                pat = pats[(b * 5 + b // 4) % 4]
                for i, k in enumerate(pat): p.note(at + i * .5, note(b, k), 1.0 if i else 1.6, v * (1.12, .72, .84, .7, .86, .74)[i])
    with s.part("harp", -10, harp, .42, .45) as p:
        for b in range(len(BARS)):
            at = b * 3; v = LOUD[b]
            if b < 4 or b >= AT["end"] or (b % 4 == 0 and b < AT["b"]):
                for i in range(5): p.note(at + i * .05 / s.beat, note(b, i) + 12, 2.5, v * .8, loose=.003)
            if AT["b"] <= b < AT["a3"]:
                up = [note(b, k) + 12 for k in range(5)]; seq = (0, 1, 2, 3, 4, 3) if b % 2 else (0, 2, 3, 4, 3, 2)
                for i, k in enumerate(seq): p.note(at + i * .5, up[k], 1.4, v * (.9 if i == 0 else .68))
    with s.part("bass", -7, bass, .05, .12) as p:
        for b in range(8, len(BARS)):
            root = note(b, 0); root -= 12 if root > 47 else 0; nxt = note((b + 1) % len(BARS), 0); nxt -= 12 if nxt > 47 else 0; at = b * 3; v = LOUD[b]
            p.note(at, root, 1.9, v * 1.05)
            if b % 2 and b < AT["end"]:
                step_ = root + 7 if abs(nxt - root) < 3 else (root + nxt) // 2; scale = {0, 2, 4, 6, 7, 9, 11}
                p.note(at + 2, step_ if step_ % 12 in scale else step_ + 1, .95, v * .8)
    with s.part("strings", -11, strings, 0, .5) as p:
        prev = (59, 62, 67)
        for b in range(12, len(BARS)):
            prev = lead(prev, BARS[b])
            for x in prev: p.note(b * 3, x, 3.05, LOUD[b] * .85, atk=.22 if b < AT["b"] else .14)
    with s.part("cello", -11, cello, -.12, .4) as p:
        for b in range(AT["a2"], AT["end"] + 4): x = note(b, 0); p.note(b * 3, x if x >= 40 else x + 12, 3.0, LOUD[b] * .85)
    with s.part("tabor", -11, None, .16, .22) as p:
        hit = [drum(150, .45, .8, k, .3, .5, .16) for k in range(5)]; tap = [drum(310, .25, .6, 40 + k, .14, .8, .06) for k in range(5)]
        for b in range(AT["a2"], AT["end"]):
            v = LOUD[b]
            for q, g, which in ((0, 1, hit), (1, .42, tap), (1.5, .3, tap), (2, .62, hit if b % 2 else tap), (2.5, .36, tap)):
                if b < AT["a2"] + 8 and q in (1.5, 2.5): continue
                p.put(b * 3 + q + s.r.normal(0, .006) / s.beat, which[int(s.r.integers(5))], g * v * s.r.uniform(.85, 1.1))
            if b % 8 == 7:
                for i in range(6): p.put(b * 3 + 1.5 + i * .25, tap[i % 5], (.25 + .1 * i) * v)
    with s.part("big drum", -12, None, 0, .5) as p:
        boom = [drum(58, 1.3, .9, 90 + k, 1.0, .14, .22) for k in range(3)]
        for b in range(AT["b"], AT["end"]):
            if b < AT["b"] + 8 and b % 2: continue
            p.put(b * 3, boom[b % 3], LOUD[b])
            if b >= AT["b"] + 8 and b % 2: p.put(b * 3 + 2, boom[(b + 1) % 3], LOUD[b] * .55)
    with s.part("tambourine", -17, None, .5, .3) as p:
        for b in range(AT["a3"], AT["end"]):
            for q, g in ((0, .5), (1, 1), (1.5, .4), (2, .9), (2.5, .4)): p.put(b * 3 + q + s.r.normal(0, .006) / s.beat, jingle(.12, 1, int(s.r.integers(6))), g)
    with s.part("glockenspiel", -13, glock, .35, .5) as p:
        p.tune(AT["a3"] * 3, TUNE, .7, up=12); p.tune(0, "D6:3 C6:3 G5:3 A5:3", .4)
    with s.part("swells", -14, None, 0, .5) as p:
        for b in (AT["b"] + 8, AT["a3"]): p.put(b * 3 - 2.4 / s.beat, swell(2.4, .8, b))
        for b, m in ((AT["b"], "E2"), (AT["b"] + 15, "D3"), (AT["a3"], "G2")): p.put(b * 3, timpani(m, 2.2, .8), 1.6)
    return s

if __name__ == "__main__":
    out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "proto/music_town.ogg")
    t0 = time.time(); s = make(); x = s.master(.6); print("parts", s.levels, "\nnotes", len(s.score), "different recordings", len(s.memo), "seconds long %.1f" % (s.n / SR), "made in %.0f s" % (time.time() - t0))
    print("loudness, peak:", save(out, x, lufs=-19, q=3), "bytes", os.path.getsize(out))
