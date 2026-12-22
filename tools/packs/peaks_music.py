"""Three pieces for the Roof. See tools/audio/tracks.py for how a piece is written."""
CH.update({"Dsus": "D3 A3 D4 G4 A4", "Fmaj": "F2 C3 F3 A3 E4", "Gsus": "G2 D3 G3 C4 D4", "F#m": "F#2 C#3 F#3 A3 C#4", "C#m": "C#3 G#3 C#4 E4 G#4"}) if "CH" in globals() else None
# The mountain. E minor turning to D: a horn calls, the flute answers from further up, and then everybody climbs.
ROOF = dict(bpm=76, meter=4, room="outdoors", seed=91, sections=[
    dict(n=4, chords="Em D Am Em", loud=.40, under="drone harp", tune=None),
    dict(n=8, chords="Em D C G Am Em D Em", loud=.55, lead="horn", under="harp cello", second=("flute", -9, "R:4 R:2 A5:1 F#5:1 R:4 R:2 D6:1 B5:1 | R:4 R:2 G5:1 B5:1 R:4 B5:4"),
         tune="E4:3 B4:1 A4:2 F#4:2 G4:1.5 E4:.5 C4:2 D4:4 | E4:2 A4:1 C5:1 B4:3 G4:1 F#4:2 A4:2 E4:4"),
    dict(n=8, chords="G D Em C G D Am D", loud=.64, lead="flute", under="harp strings bass",
         tune="B5:2 G5:1 D5:1 F#5:3 A5:1 G5:2 E5:1 B4:1 C5:2 E5:2 | D5:1 G5:1 B5:2 A5:3 F#5:1 E5:2 C5:1 E5:1 D5:4"),
    dict(n=8, chords="Em D C G Am Em D Em", loud=.84, lead="strings+horn", under="cello bass bigdrum tabor harp", second=("flute", -7, "G5:3 B5:1 A5:2 D6:2 C6:3 G5:1 B5:4 | A5:2 C6:1 E6:1 D6:3 B5:1 A5:2 F#5:2 G5:4"),
         tune="E4:3 B4:1 A4:2 F#4:2 G4:1.5 E4:.5 C4:2 D4:4 | E4:2 A4:1 C5:1 B4:3 G4:1 F#4:2 A4:2 E4:4"),
    dict(n=4, chords="C D Em Em", loud=.40, lead="glock", under="drone harp", tune="G5:3 E5:1 F#5:3 D5:1 B5:4 R:4")])
# Eaveswick. A slow waltz in G for a room with one good fire and everybody in it.
EAVES = dict(bpm=104, meter=3, room="town", seed=95, sections=[
    dict(n=4, chords="G D Em C", loud=.45, under="lute", tune=None),
    dict(n=16, chords="G G C G Em Am D D G G C G Am D G G", loud=.58, lead="fiddle", under="lute bass",
         tune="B4:1 D5:1 G5:1 F#5:2 D5:1 E5:1 C5:1 E5:1 D5:3 | G4:1 B4:1 E5:1 D5:1 C5:1 A4:1 F#4:2 A4:1 D5:3 | B4:1 D5:1 G5:1 F#5:2 D5:1 E5:1 G5:1 E5:1 D5:2 B4:1 | C5:1 B4:1 A4:1 F#4:1 A4:1 C5:1 B4:3 G4:3"),
    dict(n=16, chords="Em Bm C G Am Em D D Em Bm C G Am D G G", loud=.62, lead="reed", under="lute cello bass shaker", second=("glock", -12, "R:3 R:1 B5:1 D6:1 R:3 R:1 G5:1 B5:1 | R:3 R:1 E6:1 B5:1 R:3 A5:3 | R:3 R:1 B5:1 D6:1 R:3 R:1 G5:1 B5:1 | R:3 R:1 F#5:1 A5:1 G5:3 R:3"),
         tune="E4:1 G4:1 B4:1 D5:2 B4:1 C5:1 G4:1 E4:1 D4:3 | A4:1 C5:1 E5:1 B4:2 G4:1 A4:3 F#4:3 | E4:1 G4:1 B4:1 D5:2 F#5:1 E5:1 C5:1 G4:1 B4:3 | A4:1 B4:1 C5:1 D5:1 C5:1 A4:1 G4:3 G4:2 R:1"),
    dict(n=16, chords="G G C G Em Am D D G G C G Am D G G", loud=.82, lead="fiddle+flute", under="lute strings cello bass tabor shaker", second=("horn", -7, "D4:3 B3:3 E4:3 D4:3 | B3:3 C4:3 A3:3 D4:3 | D4:3 B3:3 E4:3 D4:3 | C4:3 A3:3 B3:3 G3:3"),
         tune="B4:1 D5:1 G5:1 F#5:2 D5:1 E5:1 C5:1 E5:1 D5:3 | G4:1 B4:1 E5:1 D5:1 C5:1 A4:1 F#4:2 A4:1 D5:3 | B4:1 D5:1 G5:1 F#5:2 D5:1 E5:1 G5:1 E5:1 D5:2 B4:1 | C5:1 B4:1 A4:1 F#4:1 A4:1 C5:1 B4:3 G4:3"),
    dict(n=4, chords="C D G G", loud=.42, lead="flute", under="harp", tune="E5:2 G5:1 F#5:2 A5:1 G5:3 R:3")])
# Upstairs. A lullaby that has been going for two hundred years, played on ice.
ATTIC = dict(bpm=58, meter=4, room="outdoors", seed=99, sections=[
    dict(n=4, chords="Am Am Fm Am", loud=.40, under="drone", tune=None),
    dict(n=8, chords="Am Em F C Dm Am E Am", loud=.50, lead="glock", under="drone harp",
         tune="A5:2 E5:1 C5:1 B4:3 G4:1 A4:2 C5:1 F5:1 E5:4 | D5:2 F5:1 A5:1 G5:2 E5:2 B4:1 D5:1 G#4:2 A4:4"),
    dict(n=8, chords="Am Fm Am Em Dm Am Bb E", loud=.60, lead="strings", under="cello bass", second=("reed", -8, "R:2 E5:2 R:2 F5:2 R:2 E5:2 R:2 D5:2 | R:2 F5:2 R:2 E5:2 R:2 D5:2 G#4:4"),
         tune="A3:3 B3:1 C4:3 Ab3:1 A3:2 E4:2 D4:4 | F4:3 D4:1 E4:3 C4:1 D4:2 Bb3:2 B3:4"),
    dict(n=8, chords="Am Em F C Dm Am E Am", loud=.72, lead="glock+strings", under="cello bass bigdrum harp", second=("horn", -7, "A3:4 G3:4 A3:4 G3:4 | F3:4 E3:4 E3:4 A3:4"),
         tune="A5:2 E5:1 C5:1 B4:3 G4:1 A4:2 C5:1 F5:1 E5:4 | D5:2 F5:1 A5:1 G5:2 E5:2 B4:1 D5:1 G#4:2 A4:4"),
    dict(n=4, chords="F Dm E Am", loud=.40, lead="glock", under="drone", tune="C6:3 A5:1 F5:3 D5:1 E5:2 G#5:2 A5:4")])
PIECES = {"roof": ROOF, "eaves": EAVES, "attic": ATTIC}
