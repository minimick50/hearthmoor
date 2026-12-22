"""Four more pieces, each with its own tune, mode and players. Run: python3 tracks.py <wilds|sea|tallow|farm> <out.ogg>
A piece is a list of sections. Every section names its chords, who plays the tune and which patterns go under it."""
import sys, os, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from synth import *

CH = {"C": "C3 G3 C4 E4 G4", "F": "F2 C3 F3 A3 C4", "G": "G2 D3 G3 B3 D4", "Am": "A2 E3 A3 C4 E4", "Dm": "D3 A3 D4 F4 A4", "Em": "E2 B2 E3 G3 B3", "D": "D3 A3 D4 F#4 A4", "A": "A2 E3 A3 C#4 E4",
      "Bb": "Bb2 F3 Bb3 D4 F4", "Gm": "G2 D3 G3 Bb3 D4", "Bm": "B2 F#3 B3 D4 F#4", "E": "E2 B2 E3 G#3 B3", "Cm": "C3 G3 C4 Eb4 G4", "Eb": "Eb3 Bb3 Eb4 G4 Bb4", "Fm": "F2 C3 F3 Ab3 C4", "Ab": "Ab2 Eb3 Ab3 C4 Eb4"}

# The open country. D dorian: the B natural in the G chord keeps it from being sad. A long tune that is not in a hurry.
WILDS = dict(bpm=84, meter=4, room="outdoors", seed=31, sections=[
    dict(n=4, chords="Dm C G Dm", loud=.42, under="harp drone", tune=None),
    dict(n=8, chords="Dm Dm C G F C G Dm", loud=.55, lead="flute", under="harp cello",
         tune="A4:3 D5:1 F5:2 E5:1 D5:1 C5:3 E5:1 D5:4 | C5:2 A4:1 F4:1 G4:3 E4:1 G4:2 B4:1 A4:1 D4:3 R:1"),
    dict(n=8, chords="Dm F C G Bb F C Dm", loud=.66, lead="horn", under="lute strings cello bass", second=("flute", -6, "R:4 C6:2 A5:2 R:4 B5:1 D6:3 | R:4 A5:3 C6:1 G5:2 E5:2 D5:4"),
         tune="D4:2 F4:1 A4:1 C5:2 A4:2 G4:2 E4:1 G4:1 D4:3 B3:1 | D4:2 F4:2 A4:3 F4:1 E4:2 G4:1 E4:1 D4:4"),
    dict(n=8, chords="Am G F Em F G Am Am", loud=.6, lead="fiddle", under="lute strings bass shaker",
         tune="E5:1.5 D5:.5 C5:1 A4:1 B4:1.5 A4:.5 G4:2 A4:1 C5:1 F5:2 E5:3 B4:1 | A4:1 C5:1 F5:1 E5:1 D5:1.5 C5:.5 B4:1 D5:1 C5:2 B4:2 A4:4"),
    dict(n=8, chords="Dm Dm C G F C G Dm", loud=.86, lead="strings+horn", under="lute strings cello bass tabor bigdrum shaker", second=("flute", -5, "F5:3 A5:1 A5:2 G5:1 F5:1 E5:3 G5:1 G5:4 | A5:2 F5:1 C5:1 E5:3 C5:1 D5:2 G5:1 F5:1 F5:3 R:1"),
         tune="A4:3 D5:1 F5:2 E5:1 D5:1 C5:3 E5:1 D5:4 | C5:2 A4:1 F4:1 G4:3 E4:1 G4:2 B4:1 A4:1 D4:3 R:1"),
    dict(n=4, chords="Bb C G Dm", loud=.45, lead="flute", under="harp cello", tune="D5:2 F5:2 E5:3 C5:1 B4:2 G4:2 A4:4")])

# The sea. A slow jig in D, six quavers to the bar, that rocks. The tune climbs like a swell and slides back down.
SEA = dict(bpm=126, meter=3, room="outdoors", seed=44, sections=[
    dict(n=8, chords="D D G D D G A D", loud=.5, under="lute drone", tune=None),
    dict(n=16, chords="D D G D G D Em A D D G D G A D D", loud=.62, lead="reed", under="lute bass tabor",
         tune="D4:1 F#4:1 A4:1 D5:2 A4:1 B4:1 D5:1 B4:1 A4:3 | G4:1 B4:1 D5:1 F#5:2 D5:1 E5:1 D5:1 B4:1 C#5:2 A4:1 | D4:1 F#4:1 A4:1 D5:2 A4:1 B4:1 D5:1 E5:1 F#5:3 | G5:1 E5:1 D5:1 C#5:1 B4:1 C#5:1 D5:3 D5:2 R:1"),
    dict(n=16, chords="Bm Bm G D Em Em A A Bm G D A G A D D", loud=.68, lead="fiddle", under="lute strings bass tabor shaker", second=("flute", -6, "R:6 R:3 F#5:1 A5:1 D6:1 | B5:3 G5:3 E5:3 R:3 | R:6 R:3 A5:1 C#6:1 E6:1 | D6:3 C#6:2 B5:1 A5:3 R:3"),
         tune="F#5:2 D5:1 B4:2 D5:1 G5:2 F#5:1 D5:3 | E5:2 G5:1 B5:2 G5:1 A5:3 E5:3 | F#5:2 D5:1 G5:2 D5:1 F#5:1 E5:1 D5:1 C#5:3 | B4:1 D5:1 G5:1 E5:1 C#5:1 A4:1 D5:3 D5:2 R:1"),
    dict(n=16, chords="D D G D G D Em A D D G D G A D D", loud=.9, lead="fiddle+reed", under="lute strings cello bass tabor bigdrum shaker", second=("flute", -5, "F#5:2 A5:1 A5:3 G5:2 G5:1 F#5:3 | B5:2 B5:1 A5:3 G5:2 G5:1 E5:3 | F#5:2 A5:1 A5:3 G5:2 G5:1 A5:3 | B5:2 G5:1 E5:3 F#5:3 F#5:2 R:1"),
         tune="D5:1 F#5:1 A5:1 D6:2 A5:1 B5:1 D6:1 B5:1 A5:3 | G5:1 B5:1 D6:1 F#5:2 D5:1 E5:1 D5:1 B4:1 C#5:2 A4:1 | D5:1 F#5:1 A5:1 D6:2 A5:1 B5:1 D6:1 E6:1 F#6:3 | G5:1 E5:1 D5:1 C#5:1 B4:1 C#5:1 D5:3 D5:2 R:1"),
    dict(n=8, chords="G D Em D G D A A", loud=.5, lead="flute", under="harp drone", tune="B4:3 A4:3 G4:2 E4:1 F#4:3 | G4:2 B4:1 A4:2 F#4:1 E4:3 A4:3")])

# Tallowgate. A sly walking tune in C minor for a city that never quite goes to bed. Dulcimer, reed and a bass on tiptoe.
TALLOW = dict(bpm=104, meter=4, room="town", seed=57, sections=[
    dict(n=4, chords="Cm Cm Ab G", loud=.45, under="walk", tune=None),
    dict(n=8, chords="Cm Fm Cm G Ab Eb Fm G", loud=.58, lead="dulcimer", under="walk tap",
         tune="G4:.5 C5:.5 Eb5:1 D5:.5 C5:.5 B4:1 C5:1 Ab4:1 F4:2 Eb4:.5 G4:.5 C5:1 Eb5:.5 D5:.5 C5:1 D5:1 B4:1 G4:2 | C5:.5 C5:.5 Eb5:1 Ab5:1 G5:1 G5:1 Eb5:1 Bb4:2 Ab4:.5 C5:.5 F5:1 Eb5:1 D5:.5 C5:.5 B4:1 D5:1 G4:2"),
    dict(n=8, chords="Cm Fm Cm G Ab Eb Fm Cm", loud=.68, lead="reed", under="walk tap lute strings", second=("glock", -10, "R:4 C6:1 Ab5:1 F5:2 R:4 D6:1 B5:1 G5:2 | R:4 G5:1 Bb5:1 Eb6:2 R:4 C6:4"),
         tune="C4:1 G4:1 Eb4:1 D4:.5 C4:.5 F4:1 Ab4:1 C5:2 Eb5:1 C5:1 G4:1 Eb4:1 D4:1 F4:1 G4:2 | Ab4:1 C5:1 Eb5:1 C5:1 Bb4:1 G4:1 Eb4:2 F4:1 Ab4:1 G4:.5 F4:.5 D4:1 C4:3 R:1"),
    dict(n=8, chords="Eb Bb Cm G Ab Eb Fm G", loud=.6, lead="flute", under="harp cello strings",
         tune="G5:3 F5:.5 Eb5:.5 F5:2 D5:1 Bb4:1 Eb5:2 D5:1 C5:1 D5:4 | C5:2 Eb5:1 Ab5:1 G5:3 Eb5:1 F5:1 Eb5:1 D5:1 C5:1 B4:4"),
    dict(n=8, chords="Cm Fm Cm G Ab Eb Fm Cm", loud=.86, lead="fiddle+dulcimer", under="walk tap lute strings cello tabor shaker", second=("horn", -5, "C4:4 F4:4 Eb4:4 D4:4 | Ab3:4 Bb3:4 Ab3:2 B3:2 C4:4"),
         tune="G4:.5 C5:.5 Eb5:1 D5:.5 C5:.5 B4:1 C5:1 Ab4:1 F4:2 Eb4:.5 G4:.5 C5:1 Eb5:.5 D5:.5 C5:1 D5:1 B4:1 G4:2 | C5:.5 C5:.5 Eb5:1 Ab5:1 G5:1 G5:1 Eb5:1 Bb4:2 Ab4:.5 C5:.5 F5:1 Eb5:1 D5:1 C5:3 R:1"),
    dict(n=4, chords="Ab Fm G Cm", loud=.45, lead="glock", under="walk", tune="Eb6:2 C6:2 Ab5:2 C6:2 B5:2 D6:2 C6:4")])

# The farm. F major, unhurried, like somebody whistling with a barrow. Lute, whistle and a fiddle that joins in.
FARM = dict(bpm=92, meter=4, room="outdoors", seed=63, sections=[
    dict(n=4, chords="F Bb F C", loud=.45, under="lute", tune=None),
    dict(n=8, chords="F Bb F C Dm Bb C F", loud=.56, lead="flute", under="lute bass",
         tune="C5:1 F5:1.5 G5:.5 A5:1 Bb5:1 A5:.5 G5:.5 F5:2 A5:1 G5:.5 F5:.5 C5:2 G4:1 Bb4:1 E5:2 | F5:1.5 E5:.5 D5:1 A4:1 Bb4:1 D5:1 F5:2 E5:1 G5:1 Bb5:.5 A5:.5 G5:1 F5:3 R:1"),
    dict(n=8, chords="Dm Am Bb F Gm Dm Gm C", loud=.6, lead="fiddle", under="lute cello bass", second=("harp", -9, "R:4 A5:1 C6:1 E6:2 R:4 A5:1 C6:1 F6:2 | R:4 A5:1 D6:1 F6:2 R:4 G5:1 Bb5:1 E6:2"),
         tune="A4:1.5 D5:.5 F5:2 E5:1 C5:1 A4:2 Bb4:1.5 D5:.5 F5:1 D5:1 C5:3 A4:1 | Bb4:1 D5:1 G5:2 F5:1 E5:.5 D5:.5 A4:2 Bb4:1 A4:1 G4:1 Bb4:1 C5:2 E5:2"),
    dict(n=8, chords="F Bb F C Dm Bb C F", loud=.8, lead="flute+fiddle", under="lute strings cello bass tabor shaker", second=("horn", -6, "A3:4 D4:4 C4:4 E4:4 | F4:4 D4:4 E4:2 C4:2 F4:4"),
         tune="C5:1 F5:1.5 G5:.5 A5:1 Bb5:1 A5:.5 G5:.5 F5:2 A5:1 G5:.5 F5:.5 C5:2 G4:1 Bb4:1 E5:2 | F5:1.5 E5:.5 D5:1 A4:1 Bb4:1 D5:1 F5:2 E5:1 G5:1 Bb5:.5 A5:.5 G5:1 F5:3 R:1"),
    dict(n=4, chords="Bb F C F", loud=.45, lead="flute", under="lute harp", tune="D5:2 Bb4:2 A4:2 C5:2 Bb4:1 A4:1 G4:2 F4:4")])

# The marsh. A phrygian: the B flat a half step up never settles. Slow, damp, with a bell somewhere in it.
FEN = dict(bpm=66, meter=4, room="outdoors", seed=71, sections=[
    dict(n=4, chords="Am Am Bb Am", loud=.42, under="drone", tune=None),
    dict(n=8, chords="Am Bb Gm Am Dm Am Bb Am", loud=.52, lead="reed", under="harp drone",
         tune="E4:3 F4:1 D4:2 F4:2 G4:1.5 F4:.5 D4:2 E4:3 R:1 | A4:2 F4:1 D4:1 E4:3 C4:1 D4:2 Bb3:2 A3:3 R:1"),
    dict(n=8, chords="Dm Am Bb F Gm Dm Bb Am", loud=.62, lead="fiddle", under="strings cello harp", second=("glock", -10, "R:3 A5:5 R:3 F5:5 | R:3 D5:5 R:3 E5:5"),
         tune="A4:3 D5:1 C5:3 A4:1 Bb4:2 D5:2 C5:4 | Bb4:1 A4:1 G4:2 F4:3 D4:1 F4:2 D4:2 E4:4"),
    dict(n=8, chords="Am Bb Gm Am Dm Am Bb Am", loud=.74, lead="strings+reed", under="cello bass bigdrum harp", second=("horn", -5, "A3:4 Bb3:4 G3:4 A3:4 | D4:4 C4:4 Bb3:4 A3:4"),
         tune="E4:3 F4:1 D4:2 F4:2 G4:1.5 F4:.5 D4:2 E4:3 R:1 | A4:2 F4:1 D4:1 E4:3 C4:1 D4:2 Bb3:2 A3:3 R:1"),
    dict(n=4, chords="Bb Gm Bb Am", loud=.42, lead="glock", under="drone", tune="R:2 F5:4 D5:4 Bb5:2 E5:4")])

PLAY = {"flute": flute, "horn": horn, "fiddle": fiddle, "strings": strings, "reed": reed, "dulcimer": dulcimer, "glock": glock, "harp": harp}

def near(prev, chord):
    """Three held notes close to the last three."""
    tones = {midi(x) % 12 for x in CH[chord].split()}
    return [min((n for n in range(52, 77) if n % 12 in tones), key=lambda n: (abs(n - p), n)) for p in prev]

def make(d):
    m = d["meter"]; bars = [(c, i, s["n"], s) for s in d["sections"] for i, c in enumerate(s["chords"].split())]
    s = Song(d["bpm"], len(bars) * m, d["room"], seed=d["seed"]); start = []; b = 0
    for q in d["sections"]: assert len(q["chords"].split()) == q["n"]; start.append(b); b += q["n"]
    def length(t): return sum(float(x.split(":")[1]) for x in t.replace("|", " ").split())
    for q in d["sections"]:
        for t in [q["tune"]] + ([q["second"][2]] if "second" in q else []):
            if t: assert abs(length(t) - q["n"] * m) < 1e-6, (length(t), q["n"] * m, t[:40])
    for name, f in PLAY.items():
        rows = [(at, q) for at, q in zip(start, d["sections"]) if q["tune"] and name in q.get("lead", "").split("+")]
        if rows:
            with s.part("tune " + name, 0 if name != "glock" else -4, f, {"flute": .12, "fiddle": -.18, "horn": -.1, "reed": .1}.get(name, 0), .38) as p:
                for at, q in rows: p.tune(at * m, q["tune"], .35 + q["loud"] * .55, legato=.96, up=-12 if name == "horn" and "+" in q["lead"] else 0)
        rows = [(at, q) for at, q in zip(start, d["sections"]) if "second" in q and q["second"][0] == name]
        if rows:
            with s.part("second " + name, rows[0][1]["second"][1], f, .3, .45) as p:
                for at, q in rows: p.tune(at * m, q["second"][2], .3 + q["loud"] * .5, legato=.95)
    def each(what):
        for k, (c, i, n, q) in enumerate(bars):
            if what in q["under"].split(): yield k * m, c, [midi(x) for x in CH[c].split()], q["loud"] * (.94 + .12 * np.sin(np.pi * (i + .5) / n)), i, bars[(k + 1) % len(bars)][0]
    def low(n): return n - 12 if n > 47 else n
    if any("lute" in q["under"].split() for q in d["sections"]):
        with s.part("lute", -8, lute, -.38, .24) as p:
            pats = ((0, 2, 3, 2, 4, 2, 3, 2), (0, 2, 4, 3, 1, 3, 4, 2)) if m == 4 else ((0, 2, 3, 4, 3, 2), (0, 3, 2, 4, 2, 3))
            for at, c, n, v, i, nx in each("lute"):
                for k, x in enumerate(pats[i % 2]): p.note(at + k * .5, n[x], 1.0, v * (1.1 if k == 0 else (.86 if k % 2 == 0 else .7)))
    if any("harp" in q["under"].split() for q in d["sections"]):
        with s.part("harp", -9, harp, .42, .45) as p:
            for at, c, n, v, i, nx in each("harp"):
                for k in range(5): p.note(at + k * .06 / s.beat, n[k] + 12, 2.6, v * .85, loose=.003)
                for k, x in enumerate((2, 3, 4)[:m - 1]): p.note(at + 1 + k, n[x] + 12, 1.6, v * .6)
    if any("strings" in q["under"].split() for q in d["sections"]):
        with s.part("strings", -11, strings, 0, .5) as p:
            prev = (57, 62, 65)
            for at, c, n, v, i, nx in each("strings"):
                prev = near(prev, c)
                for x in sorted(set(prev)): p.note(at, x, m * 1.02, v * .85, atk=.18)
    if any("cello" in q["under"].split() for q in d["sections"]):
        with s.part("cello", -10, cello, -.12, .4) as p:
            for at, c, n, v, i, nx in each("cello"): p.note(at, n[0] if n[0] >= 40 else n[0] + 12, m, v * .85)
    if any("drone" in q["under"].split() for q in d["sections"]):
        with s.part("drone", -13, cello, 0, .5) as p:
            root = midi(CH[bars[0][0]].split()[0])
            for at, c, n, v, i, nx in each("drone"):
                if i % 2 == 0: p.note(at, root, m * 2.05, v * .8, atk=.5); p.note(at, root + 7, m * 2.05, v * .6, atk=.7)
    if any("bass" in q["under"].split() for q in d["sections"]):
        with s.part("bass", -7, bass, .05, .12) as p:
            for at, c, n, v, i, nx in each("bass"): p.note(at, low(n[0]), 1.8, v); p.note(at + (2 if m == 4 else 2), low(n[1]) if low(n[1]) != low(n[0]) else n[0] + 7, .9, v * .75)
    if any("walk" in q["under"].split() for q in d["sections"]):
        with s.part("bass on tiptoe", -5, bass, .05, .14) as p:
            for at, c, n, v, i, nx in each("walk"):
                a, z = low(n[0]), low(midi(CH[nx].split()[0])); third = low(n[3] - 12) if n[3] - 12 > a else n[3] - 12
                for k, x in enumerate((a, third if third > 27 else third + 12, a + 7, z + (1 if z < a else -1))): p.note(at + k, x, .42, v * (1.05 if k == 0 else .85))
    drums = {"tabor": (-11, .16, [drum(150, .45, .8, k, .3, .5, .16) for k in range(4)], ((0, 1), (1, .4), (2, .7), (2.5, .35), (3, .45)) if m == 4 else ((0, 1), (1, .35), (2, .6), (2.5, .35))),
             "bigdrum": (-12, 0, [drum(58, 1.3, .9, 90 + k, 1.0, .14, .22) for k in range(3)], ((0, 1), (2.5, .5)) if m == 4 else ((0, 1),)),
             "tap": (-15, -.3, [drum(310, .2, .6, 40 + k, .1, .9, .05) for k in range(5)], ((1, .8), (2.5, .4), (3, 1))),
             "shaker": (-18, .5, [shaker(.09, .6, k) for k in range(5)], tuple((k * .5, 1 if k % 2 == 0 else .55) for k in range(m * 2)))}
    for name, (lvl, side, takes, hits) in drums.items():
        if not any(name in q["under"].split() for q in d["sections"]): continue
        with s.part(name, lvl, None, side, .3) as p:
            for at, c, n, v, i, nx in each(name):
                for q, g in hits: p.put(at + q + s.r.normal(0, .005) / s.beat, takes[int(s.r.integers(len(takes)))], g * v * s.r.uniform(.85, 1.1))
    return s

if __name__ == "__main__":
    import glob
    ALL = {"wilds": WILDS, "sea": SEA, "tallow": TALLOW, "farm": FARM, "fen": FEN}
    # Packs keep their pieces in tools/packs/<id>_music.py, as PIECES = {"name": dict(...)}.
    for f in sorted(glob.glob(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "packs", "*_music.py"))): g = {}; exec(open(f).read(), g); ALL.update(g["PIECES"])
    t0 = time.time(); s = make(ALL[sys.argv[1]]); x = s.master(.6)
    print(sys.argv[1], "parts", s.levels, "notes", len(s.score), "seconds long %.1f" % (s.n / SR), "made in %.0f s" % (time.time() - t0)); print("loudness, peak:", save(sys.argv[2], x, lufs=-19.5, q=1), "bytes", os.path.getsize(sys.argv[2]), "join", round(float(np.abs(x[..., 0] - x[..., -1]).max()), 4))
