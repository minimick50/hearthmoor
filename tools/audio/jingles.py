"""Reward jingles. Each skill has its own tune and its own instruments, in a short form and a longer one for levels that unlock something.
Run: python3 jingles.py [out folder] [name,name...]"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from synth import *
import effects as E

CH = {"C": "C3 G3 C4 E4 G4", "F": "F2 C3 F3 A3 C4", "G": "G2 D3 G3 B3 D4", "Am": "A2 E3 A3 C4 E4", "Dm": "D3 A3 D4 F4 A4", "Em": "E2 B2 E3 G3 B3", "E": "E2 B2 E3 G#3 B3", "Bb": "Bb2 F3 Bb3 D4 F4", "Cm": "C3 G3 C4 Eb4 G4", "D": "D3 A3 D4 F#4 A4", "Ab": "Ab2 Eb3 Ab3 C4 Eb4"}
# skill: tempo, key shift, lead, second colour, tune in C, chords as name:beats
SKILLS = {
    "attack": (126, 2, horn, "brass", "C4:.5 C4:.25 C4:.25 G4:1 D4:.5 G4:.5 C5:2", "C:2 G:1 C:2"), "strength": (112, 0, horn, "war", "C4:.5 E4:.5 F4:.5 A4:.5 G4:1 C5:2", "C:1 F:1 G:1 C:2"),
    "defence": (108, -1, horn, "choir", "E4:1 D4:.5 E4:.5 G4:1 C5:2", "C:1 G:1 C:3"), "hitpoints": (104, 2, flute, "harp", "G4:.5 E4:.5 A4:.5 C5:.5 D5:.5 E5:2.5", "C:1 F:1 G:.5 C:2.5"),
    "ranged": (138, 2, fiddle, "dulcimer", "E5:.25 D5:.25 E5:.25 G5:.25 A5:.5 F5:.5 D5:.5 G5:.5 C6:2", "C:1 F:1 G:1 C:2"), "magic": (116, 2, glock, "harp", "C5:.25 E5:.25 F#5:.25 A5:.25 D6:.5 F#5:.5 G5:3", "C:1 D:1 C:3"),
    "prayer": (88, 0, choir, "organ", "G4:1 A4:.5 B4:.5 C5:3", "G:1 F:.5 G:.5 C:3"), "slayer": (120, 0, reed, "war", "A4:.5 C5:.5 B4:.25 A4:.25 E5:.5 C5:.5 A4:.25 B4:.25 A4:2", "Am:1 E:1 F:1 Am:2"),
    "mining": (120, 0, dulcimer, "anvil", "G4:.25 C5:.25 E5:.5 F5:.25 E5:.25 C5:.5 D5:.5 G5:2.5", "C:1 F:1 G:.5 C:2.5"), "fishing": (100, 2, flute, "lute", "E5:.75 D5:.25 C5:.5 A4:.5 G4:.5 B4:.5 C5:2", "C:1 F:1 G:1 C:2"),
    "woodcutting": (116, -2, fiddle, "lute", "C5:.5 G4:.25 A4:.25 B4:.5 D5:.5 F5:.5 D5:.5 E5:2", "C:1 G:1 F:.5 G:.5 C:2"), "farming": (108, 0, flute, "tabor", "G4:.5 A4:.25 G4:.25 C5:.5 E5:.5 D5:.5 B4:.5 C5:2", "C:1 Am:1 G:1 C:2"),
    "hunter": (112, 2, horn, "tabor", "G3:.25 C4:.25 G4:.5 E4:.25 G4:.25 C5:.5 A4:.5 B4:.5 C5:2", "C:1 Am:1 F:.5 G:.5 C:2"), "smithing": (112, 0, horn, "anvil", "C4:.5 C4:.25 D4:.25 E4:.5 G4:.5 A4:.5 G4:.5 C5:2", "C:1 Am:1 F:.5 G:.5 C:2"),
    "cooking": (126, 5, lute, "glock", "E4:.25 F4:.25 G4:.5 D4:.25 B3:.25 D4:.5 F4:.5 D4:.5 C4:2", "C:1 G:1 F:.5 G:.5 C:2"), "crafting": (116, 0, harp, "flute", "C5:.25 D5:.25 E5:.25 C5:.25 F5:.5 E5:.25 C5:.25 D5:.5 B4:.5 C5:2", "C:1 F:1 G:1 C:2"),
    "fletching": (132, 0, dulcimer, "fiddle", "G5:.25 E5:.25 C5:.25 E5:.25 D5:.5 G4:.5 A4:.5 B4:.5 C5:2", "C:1 G:1 F:.5 G:.5 C:2"), "firemaking": (116, -3, reed, "lute", "E5:.25 G5:.25 A5:.25 G5:.25 C6:.5 A5:.5 G5:.5 B5:.5 C6:2", "C:1 F:1 G:1 C:2"),
    "herblore": (100, 0, dulcimer, "choir", "D5:.5 F5:.25 D5:.25 E5:.25 D5:.25 C5:.5 E5:.5 C5:.5 D5:2", "Dm:1 C:1 Am:1 D:2"), "runecraft": (104, 0, glock, "organ", "C5:.25 G5:.25 F5:.25 C6:.25 Bb5:.5 F5:.5 G5:.5 D5:.5 C5:2.5", "C:1 Bb:1 G:1 C:2.5"),
    "construction": (120, 0, lute, "hammer", "C4:.25 E4:.25 G4:.5 F4:.25 A4:.25 C5:.5 B4:.5 G4:.5 C5:2", "C:1 F:1 G:1 C:2"), "agility": (150, 0, fiddle, "tabor", "G4:.25 A4:.25 B4:.25 C5:.25 D5:.25 E5:.25 F5:.25 G5:.25 A5:.5 B5:.5 C6:2.5", "G:1 C:1 F:.5 G:.5 C:2.5"),
    "thieving": (120, 0, reed, "bass", "C5:.25 R:.25 Eb5:.25 D5:.25 C5:.25 R:.25 G4:.25 Ab4:.25 G4:.5 B4:.5 C5:2", "Cm:1 Ab:1 G:1 C:2"), "sailing": (116, 2, fiddle, "bell", "G4:.5 E5:.5 D5:.25 E5:.25 C5:.5 A4:.5 F5:.5 D5:.25 B4:.25 C5:2.25", "C:1 G:.5 Am:.5 F:1 G:.5 C:2.25"),
    "noticing": (108, 2, glock, "flute", "E5:.25 G5:.25 R:.5 E5:.25 A5:.25 R:.5 F5:.25 D5:.25 G5:.25 B5:.25 C6:2", "C:1 F:1 G:1 C:2")}
ANSWER = ("F5:.5 A5:.25 G5:.25 F5:.5 G5:.5 A5:.5 B5:.5 C6:3", "F:1 G:1 F:.5 G:.5 C:3")
# Everything else worth a tune. The last number is how grand it is: 1 a nod, 2 a jingle, 3 a fanfare.
OTHER = {
    "quest_small": (112, 0, flute, "harp", "G4:.5 C5:.5 E5:.5 D5:.25 E5:.25 F5:.5 A5:.5 G5:1 E5:.5 G5:.5 F5:.5 D5:.5 C5:2.5", "C:2 F:1 C:1 Am:1 G:1 C:2.5", 2),
    "quest_medium": (104, 2, horn, "choir", "C4:.75 C4:.25 G4:1 E4:.5 G4:.5 A4:1 F4:.5 A4:.5 C5:1 B4:.5 G4:.5 A4:.5 B4:.5 C5:3", "C:2 Am:1 F:2 C:1 G:2 C:3", 3),
    "quest_grand": (92, 0, horn, "all", "G3:.5 C4:.5 | G4:1.5 E4:.5 F4:1 A4:1 G4:1 C5:1.5 B4:.5 A4:1 | G4:.5 A4:.5 Bb4:1 A4:.5 F4:.5 G4:1 B4:1 C5:4", "C:1 C:2 F:2 C:1 Am:2 F:1 C:1 Bb:1 F:1 G:2 C:4", 3),
    "level_99": (100, 2, horn, "all", "C4:.5 E4:.25 G4:.25 C5:1 G4:.5 C5:.5 | A4:.5 F4:.25 A4:.25 C5:1 A4:.5 C5:.5 | D5:1 B4:.5 D5:.5 Bb4:1 C5:.5 D5:.5 E5:4", "C:3 F:3 G:2 Bb:2 C:4", 3),
    "task_done": (126, 2, lute, "glock", "G4:.25 C5:.25 E5:.5 D5:.25 G5:1.75", "C:1 G:.25 C:1.75", 1), "new_place": (84, 0, harp, "horn", "C5:.5 G5:.5 F5:.5 G5:.5 Bb5:.5 C6:2", "C:1 Bb:1 F:.5 C:2", 2),
    "new_tune": (120, 0, lute, "none", "E5:.25 G5:.25 C6:1.5", "C:2", 1), "log_entry": (112, 5, glock, "harp", "C5:.25 E5:.25 G5:.25 B5:.25 A5:.25 C6:2", "C:.5 G:.5 F:.25 C:2", 2), "rare_drop": (104, 0, glock, "choir", "G5:.25 A5:.25 B5:.25 C6:.25 D6:.5 E6:2.5", "G:1.5 C:2.5", 2),
    "slayer_done": (112, 0, horn, "war", "A3:.5 A3:.25 C4:.25 E4:.5 D4:.5 B3:.5 G#3:.5 A3:2", "Am:1.5 Dm:.5 E:1 Am:2", 2), "boss_down": (100, 0, horn, "war", "E4:.5 E4:.25 E4:.25 A4:1 F4:.5 A4:.5 B4:1 C5:.5 B4:.5 E5:3", "Am:2 F:1 G:1 Am:.5 E:.5 C:3", 3),
    "treasure": (120, 0, dulcimer, "glock", "C5:.25 E5:.25 G5:.25 E5:.25 A5:.25 G5:.25 F5:.25 E5:.25 G5:2", "C:1 F:1 C:2", 2), "death": (66, 0, cello, "choir", "E4:1 D4:.5 C4:.5 B3:1 A3:3", "Am:1 Dm:1 E:1 Am:3", 1), "house": (104, 0, lute, "hammer", "E4:.5 G4:.5 C5:.5 A4:.5 F4:.5 B4:.5 C5:2", "C:1 F:1 F:.5 G:.5 C:2", 2)}

def compose(bpm, up, lead, colour, tune, chords, grand=1, longer=False, seed=1):
    """Lead tune, rolled harp, a bass, held strings, then whatever the colour adds."""
    text, plan = tune, chords
    if longer:
        t2, c2 = ANSWER; last = tune.split()[-1].split(":"); text = " ".join(tune.split()[:-1] + [last[0] + ":1"]) + " | " + t2; pl = chords.split(); nm = pl[-1].split(":")[0]; plan = " ".join(pl[:-1] + [nm + ":1"]) + " " + c2; grand = max(grand, 2)
    total = sum(float(x.split(":")[1]) for x in plan.split()); s = Song(bpm, total + 3.2 * bpm / 60, "hall" if grand > 1 else "town", seed); beats = []; p = 0.0
    for x in plan.split(): nm, d = x.split(":"); beats.append((p, float(d), [midi(q) + up for q in CH[nm].split()])); p += float(d)
    end, dur, last = beats[-1]; high = 12 if lead is glock and midi(tune.split()[0].split(":")[0]) < 80 else 0; kw = {"vowel": "a"} if lead is choir else {}
    if longer and lead is horn: text = text.split("|")[0] + "| " + " ".join(q.split(":")[0][:-1] + str(int(q.split(":")[0][-1]) - 1) + ":" + q.split(":")[1] for q in ANSWER[0].split())
    with s.part("lead", 0, lead, 0, .35, **kw) as q: q.tune(0, text, .82, up=up + high, legato=.97)
    if grand > 1 or longer:
        with s.part("double", -7, flute if lead is not flute else fiddle, .3, .4) as q: q.tune(0, text, .7, up=up + (12 if lead in (horn, cello, choir) else 0), legato=.95)
    with s.part("harp", -8, harp, .35, .4) as q:
        for a, d, n in beats:
            for i, m in enumerate(n): q.note(a + i * .035 / s.beat, m + 12, max(d, 1), .7, loose=.002)
    with s.part("bass", -8, bass, 0, .15) as q:
        for a, d, n in beats: q.note(a, n[0] if n[0] < 48 else n[0] - 12, d, .8)
    with s.part("strings", -10 if grand < 3 else -7, strings, 0, .5) as q:
        for a, d, n in beats:
            for m in n[2:]: q.note(a, m + 12, d * 1.02, .7, atk=.09)
    want = {"brass": ("horns", "timp"), "war": ("horns", "drums"), "choir": ("choir",), "all": ("horns", "choir", "timp", "swell", "drums"), "organ": ("organ",), "none": ()}.get(colour, (colour,))
    if grand == 3: want = tuple(dict.fromkeys(want + ("horns", "timp", "swell")))
    for w in want:
        if w == "horns":
            with s.part(w, -4, horn, -.3, .5) as q:
                for a, d, n in beats:
                    for m in n[2:4]: q.note(a, m, d, .8)
        elif w in ("choir", "organ"):
            with s.part(w, -5, choir if w == "choir" else organ, 0, .6) as q:
                for a, d, n in beats:
                    for m in n[2:]: q.note(a, m + (12 if w == "choir" else 0), d * 1.05, .75)
        elif w in ("lute", "dulcimer", "fiddle", "flute"):
            f = {"lute": lute, "dulcimer": dulcimer, "fiddle": fiddle, "flute": flute}[w]
            with s.part(w, -7, f, -.35, .3) as q:
                for a, d, n in beats:
                    for i in range(int(d * 2)): q.note(a + i * .5, n[(0, 2, 3, 4, 3, 2)[i % 6]] + (12 if w != "lute" else 0), .55, .7)
        elif w == "glock":
            with s.part(w, -9, glock, .3, .5) as q:
                for i, m in enumerate(last[1:] + [last[2] + 12]): q.note(end + i * .125, m + 24, 1.5, .6)
        elif w == "harp":
            with s.part("gliss", -6, harp, .2, .5) as q:
                for i in range(10): q.note(end - 1 + i * .1, last[i % 5] + 12 * (1 + i // 5), 1.5, .5 + .04 * i)
        elif w == "timp":
            with s.part(w, -8, None, 0, .5) as q: [q.put(a, timpani(n[0] if n[0] < 48 else n[0] - 12, 2, .8)) for a, d, n in beats]
        elif w in ("drums", "tabor"):
            with s.part(w, -8, None, .1, .4) as q:
                b = 0.0
                while b <= end: q.put(b, drum(64 if w == "drums" else 150, .9 if w == "drums" else .4, .9, int(b * 2), .8 if w == "drums" else .3), 1 if b % 1 == 0 else .5); b += .5
        elif w == "swell":
            with s.part(w, -11, None, 0, .5) as q: q.put(max(0, end - 1.6 / s.beat), swell(1.6, .9, 3))
        elif w in ("anvil", "hammer"):
            with s.part(w, -9, None, .25, .3) as q: [q.put(b, E.hammer(int(b * 2) % 3) if w == "anvil" else fade(modes(330, E.WOOD, .2, .9, int(b * 2)), .0005, .05), .9 if b % 1 == 0 else .5) for b in (0, .5, 1, 1.5, 2, 2.5) if b < end]
        elif w == "bell":
            with s.part(w, -8, None, -.2, .5) as q: [q.put(end + b, bell(hz(last[2]) * 2, 3, .8)) for b in (0, .5)]
    return s.master(.7 if grand > 1 else .5)

def tail(x):
    """Cuts the silence after the last echo."""
    m = np.abs(x).max(0); k = np.nonzero(m > .035)[0][-1]; return fade(x[:, :min(x.shape[-1], k + sec(.45))], .001, .6)

if __name__ == "__main__":
    out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "proto"); only = sys.argv[2].split(",") if len(sys.argv) > 2 else None; n = 0
    for k, (sk, v) in enumerate(SKILLS.items()):
        for longer in (False, True):
            name = f"level_{sk}" + ("_new" if longer else "")
            if only and name not in only: continue
            save(f"{out}/jingle_{name}.ogg", tail(compose(*v, 1, longer, k)), lufs=-17, q=3); n += 1
    for k, (nm, v) in enumerate(OTHER.items()):
        if only and nm not in only: continue
        save(f"{out}/jingle_{nm}.ogg", tail(compose(*v, seed=60 + k)), lufs=-17, q=3); n += 1
    print("jingles", n)
