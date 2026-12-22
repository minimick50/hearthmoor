# The Ashfields. G minor, slow and dry: a reed that keeps nearly saying something, and a small bell for each stone.
ASH = dict(bpm=60, meter=4, room="outdoors", seed=81, sections=[
    dict(n=4, chords="Gm Gm Eb D", loud=.40, under="drone", tune=None),
    dict(n=8, chords="Gm Cm Gm D Eb Bb Cm D", loud=.52, lead="reed", under="harp drone",
         tune="D4:2 G4:1.5 A4:.5 Bb4:1 A4:1 G4:2 F4:1 D4:1 G4:2 F#4:3 R:1 | G4:1 Bb4:1 Eb5:2 D5:2 Bb4:2 C5:1.5 Bb4:.5 A4:1 G4:1 A4:3 R:1"),
    dict(n=8, chords="Eb Bb Cm Gm Eb Bb Cm D", loud=.60, lead="horn", under="strings cello harp", second=("glock", -11, "R:3 G5:5 R:3 Eb5:5 | R:3 G5:5 R:3 F#5:5"),
         tune="Bb4:3 G4:1 F4:2 D4:2 Eb4:1.5 D4:.5 C4:2 D4:4 | G4:3 Bb4:1 D5:2 Bb4:2 C5:1 Bb4:1 A4:1 G4:1 F#4:4"),
    dict(n=8, chords="Gm Cm Gm D Eb Bb D Gm", loud=.72, lead="strings+reed", under="cello bass bigdrum harp", second=("horn", -6, "G3:4 C4:4 Bb3:4 A3:4 | G3:4 F3:4 A3:4 G3:4"),
         tune="D4:2 G4:1.5 A4:.5 Bb4:1 A4:1 G4:2 F4:1 D4:1 G4:2 F#4:3 R:1 | G4:1 Bb4:1 Eb5:2 D5:2 Bb4:2 A4:1.5 G4:.5 F#4:2 G4:3 R:1"),
    dict(n=4, chords="Eb Cm D Gm", loud=.40, lead="glock", under="drone", tune="G5:3 Bb5:1 Eb5:4 F#5:2 A5:2 G5:4")])

# Gull Rock and Coconut Key. G major in six, like rowing with somebody who sings.
GULL = dict(bpm=104, meter=3, room="outdoors", seed=82, sections=[
    dict(n=4, chords="G C G D", loud=.45, under="lute", tune=None),
    dict(n=16, chords="G G C G Em C D D G G C G Em D G G", loud=.58, lead="fiddle", under="lute bass",
         tune="D5:2 B4:1 G4:1 A4:1 B4:1 C5:1.5 B4:.5 A4:1 B4:3 G4:1 B4:1 E5:1 E5:1.5 D5:.5 C5:1 B4:1 A4:2 A4:3 | D5:2 B4:1 G4:1 A4:1 B4:1 C5:1.5 D5:.5 E5:1 D5:3 G5:1 F#5:1 E5:1 D5:1 A4:1 B4:1 G4:3 G4:2 R:1"),
    dict(n=16, chords="C C G G Am Am D D C C G Em Am D G G", loud=.66, lead="flute", under="lute strings cello bass shaker", second=("harp", -9, "R:3 G5:3 R:3 D5:3 R:3 E5:3 R:3 F#5:3 | R:3 G5:3 R:3 B5:3 R:3 A5:3 R:3 G5:3"),
         tune="E5:2 G5:1 G5:1.5 F#5:.5 E5:1 D5:2 B4:1 B4:3 C5:1 D5:1 E5:1 A5:2 G5:1 F#5:3 F#5:2 D5:1 | E5:2 G5:1 C6:1.5 B5:.5 A5:1 B5:2 G5:1 E5:3 C5:1 E5:1 A5:1 F#5:1 E5:1 D5:1 G5:3 G5:2 R:1"),
    dict(n=16, chords="G G C G Em C D D G G C G Em D G G", loud=.84, lead="fiddle+flute", under="lute strings cello bass tabor shaker", second=("horn", -6, "B3:6 C4:3 B3:3 G3:3 E4:3 D4:6 | B3:6 C4:3 D4:3 E4:3 D4:3 B3:6"),
         tune="D5:2 B4:1 G4:1 A4:1 B4:1 C5:1.5 B4:.5 A4:1 B4:3 G4:1 B4:1 E5:1 E5:1.5 D5:.5 C5:1 B4:1 A4:2 A4:3 | D5:2 B4:1 G4:1 A4:1 B4:1 C5:1.5 D5:.5 E5:1 D5:3 G5:1 F#5:1 E5:1 D5:1 A4:1 B4:1 G4:3 G4:2 R:1"),
    dict(n=4, chords="C G D G", loud=.45, lead="harp", under="lute", tune="E5:2 C5:1 D5:2 B4:1 A4:3 G4:3")])

# Frostholm. E minor, very quiet: glockenspiel for the frost, and strings that never quite wake up.
FROST = dict(bpm=63, meter=4, room="outdoors", seed=83, sections=[
    dict(n=4, chords="Em Em C D", loud=.38, under="drone", tune=None),
    dict(n=8, chords="Em C G D Em C Am Bm", loud=.48, lead="glock", under="harp drone",
         tune="B5:3 G5:1 E5:2 G5:2 D5:3 B4:1 F#5:4 | G5:3 E5:1 C5:2 E5:2 A5:1.5 G5:.5 E5:2 F#5:4"),
    dict(n=8, chords="G D Em C G D C Bm", loud=.58, lead="flute", under="strings cello harp",
         tune="B4:2 D5:2 A4:3 F#4:1 G4:1 B4:1 E5:2 E5:3 D5:1 | B4:2 G5:2 F#5:1.5 E5:.5 D5:2 C5:1 E5:1 G5:2 F#5:4"),
    dict(n=8, chords="Em C G D Em C D Em", loud=.70, lead="strings+flute", under="cello bass harp", second=("glock", -10, "R:3 B5:5 R:3 F#5:5 | R:3 G5:5 R:3 E5:5"),
         tune="B4:3 G4:1 E4:2 G4:2 D5:3 B4:1 A4:4 | G4:3 B4:1 E5:2 C5:2 D5:1.5 C5:.5 A4:1 F#4:1 E4:4"),
    dict(n=4, chords="C D Bm Em", loud=.38, lead="glock", under="drone", tune="E6:4 D6:4 B5:2 F#5:2 E5:4")])

# Cinder Isle. The One Tune: eleven notes in three-time, over and over. Each time round, somebody else joins in.
_T = "A4:1 D5:1 F5:1 E5:2 D5:1 C5:1 A4:1 G4:1 F4:1 G4:1 A4:1"
_U = "D5:1 F5:1 A5:1 G5:2 F5:1 E5:1 D5:1 C5:1 A4:1 C5:1 D5:1"
EMBER = dict(bpm=76, meter=3, room="outdoors", seed=84, sections=[
    dict(n=4, chords="Dm Dm Am Am", loud=.42, lead="reed", under="drone", tune=_T),
    dict(n=8, chords="Dm Am C Dm Dm Gm C Dm", loud=.50, lead="reed", under="harp drone", tune=_T + " | " + _T),
    dict(n=8, chords="Bb Gm C Am Bb Gm C Dm", loud=.62, lead="fiddle", under="cello strings harp", second=("horn", -7, "D4:3 Bb3:3 C4:3 A3:3 D4:3 Bb3:3 G3:3 A3:3"), tune=_U + " | " + _T),
    dict(n=8, chords="Dm Gm C Dm Bb Gm Am Dm", loud=.82, lead="strings+reed", under="cello bass bigdrum tabor harp", second=("horn", -5, "D4:3 G3:3 E4:3 D4:3 F4:3 D4:3 C4:3 D4:3"), tune=_T + " | " + _U),
    dict(n=4, chords="Dm Am C Dm", loud=.42, lead="glock", under="drone", tune=_U)])
PIECES = {"ash": ASH, "gull": GULL, "frost": FROST, "ember": EMBER}
