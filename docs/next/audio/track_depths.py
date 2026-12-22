"""Under the Hill: the upper dungeon. 32 slow bars, a little over two minutes. Run: python3 track_depths.py [out.ogg]
A template for sparse music. Everything hangs over one low E. The F chord a half step above it is what makes it uneasy."""
import sys, os, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from synth import *

BPM = 56
CH = {"Em": "E2 B2 E3 G3 B3", "F": "F2 C3 F3 A3 C4", "Am": "A2 E3 A3 C4 E4", "C": "C3 G3 C4 E4 G4", "Dm": "D3 A3 D4 F4 A4"}
BARS = ("Em Em F Em Am Em F Em " "Em F C Em Am F Dm Em " "Am C F Em Dm F C Em " "Em F Em Em F F Em Em").split()
VOICE = "E4:3 F4:1 F4:2 A4:2 G4:3 E4:1 E4:3 R:1 | A4:3 G4:1 F4:2 A4:2 F4:2 D4:2 E4:3 R:1"
RISE = "E4:2 A4:2 G4:3 E4:1 F4:2 C5:2 B4:3 R:1 | A4:2 F4:2 A4:3 C5:1 G4:2 E4:2 E4:4"
LOW = "R:4 F3:3 D3:1 C3:2 E3:2 E3:4 | A2:3 B2:1 C3:4 D3:2 F3:2 E3:4"

def make():
    s = Song(BPM, 128, "cave", seed=21); note = lambda b, k: midi(CH[BARS[b]].split()[k])
    with s.part("drone", -5, cello, 0, .4) as p:
        for b in range(0, 32, 4):
            v = .45 + .3 * np.sin(np.pi * b / 32); p.note(b * 4, "E2", 16.6, v, atk=2.4, loose=0); p.note(b * 4 + 2, "B2", 14.2, v * .8, atk=3.0, loose=0)
    with s.part("voices", 0, choir, 0, .7) as p: p.tune(32, VOICE, .5, vowel="u", rise=.3, atk=.5)
    with s.part("voices rising", 1, choir, 0, .7) as p: p.tune(64, RISE, .72, vowel="a", singers=12, rise=.3, atk=.45)
    with s.part("low voices", -4, choir, -.1, .6) as p: p.tune(32, LOW, .5, vowel="o", rise=.2, atk=.6)
    with s.part("strings", -8, strings, 0, .6) as p:
        for b in range(12, 28):
            for k in (2, 3, 4): p.note(b * 4, note(b, k), 4.3, .35 + .35 * np.sin(np.pi * (b - 12) / 16), atk=1.1, players=5)
    with s.part("organ", -9, organ, 0, .6) as p:
        for b in range(16, 24):
            for k in (0, 1, 2): p.note(b * 4, note(b, k), 4.1, .7)
    with s.part("horn far off", -7, horn, .35, .9) as p: p.tune(64 + 12, "R:0 E3:1 B3:3 | R:12 E3:1 B3:2 E4:1", .5, bright=.5, atk=.2)
    with s.part("harp", -7, harp, -.35, .7) as p:
        for b in range(32):
            if b % 2 == 0 or 16 <= b < 24:
                for i, k in enumerate((0, 2, 4)): p.note(b * 4 + (0, 1.5, 2.5)[i], note(b, k) + 12, 3, .5 - .05 * i)
    with s.part("bells", -10, glock, .5, .9) as p: p.tune(96, "R:2 B5:2 R:4 R:1 F5:3 R:4 | R:3 A5:1 R:4 R:2 E5:2 R:4", .5); p.tune(0, "R:6 B5:2 R:5 F5:3 | R:6 E5:2 R:5 C6:3", .45)
    with s.part("heart", -6, None, 0, .7) as p:
        for b in range(0, 32, 4):
            p.put(b * 4, drum(46, 1.8, .8, b, 1.6, .06, .16)); p.put(b * 4 + .55, drum(46, 1.6, .6, b + 1, 1.4, .06, .14), .55)
        for b in range(17, 24): p.put(b * 4, drum(46, 1.8, .9, b, 1.6, .06, .16), .9)
    with s.part("tower bell", -9, None, -.3, .9) as p:
        for b in (16, 20, 24): p.put(b * 4, bell(hz("E3"), 7, .7, b))
    with s.part("air", -16, None, 0, .3) as p:
        n = s.n + sec(3); r = rng(5); e = np.interp(np.arange(n), np.linspace(0, n, 40), np.abs(r.normal(.6, .3, 40))); w = fx(r.normal(0, 1, (2, n)), bp(230, .8)) * e; k = sec(3); w[:, :k] = w[:, :k] * np.linspace(0, 1, k) ** .5 + w[:, -k:] * np.linspace(1, 0, k) ** .5; p.put(0, w[:, :s.n])
        for i in range(34):
            at = r.uniform(0, 128); y = np.sin(TAU * np.cumsum(r.uniform(900, 2300) * (1 + .25 * tt(sec(.07)) / .07)) / SR) * np.exp(-tt(sec(.07)) / .012); p.put(at, y, r.uniform(.4, 1.4), r.uniform(-.9, .9))
    return s

if __name__ == "__main__":
    out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "proto/music_depths.ogg")
    t0 = time.time(); s = make(); x = s.master(.75); print("parts", list(s.levels), "notes", len(s.score), "long %.1f" % (s.n / SR), "made in %.0f s" % (time.time() - t0)); print("loudness, peak:", save(out, x, lufs=-20, q=3))
