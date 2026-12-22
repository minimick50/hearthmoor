"""Two pieces for the Long Dry. The city is quick and bright, over a mode with one wide step in it (E F G# A B C D). The desert is the same scale, very slow."""
import __main__
if hasattr(__main__, "CH"): __main__.CH.update({"E5": "E2 B2 E3 B3 E4", "Dm7": "D3 A3 C4 F4 A4", "Fmaj": "F2 C3 E3 A3 C4"})

TAMARISK = dict(bpm=116, meter=4, room="town", seed=83, sections=[
    dict(n=4, chords="E E F E", loud=.46, under="walk tap shaker", tune=None),
    dict(n=8, chords="E E F E Am G F E", loud=.60, lead="reed", under="walk tap shaker lute",
         tune="E4:.5 F4:.5 G#4:1 A4:.5 G#4:.5 F4:1 G#4:1.5 F4:.5 E4:2 F4:.5 G#4:.5 A4:1 C5:.5 B4:.5 A4:1 B4:1.5 A4:.5 G#4:2 | A4:.5 B4:.5 C5:1 D5:.5 C5:.5 B4:1 B4:.5 C5:.5 D5:1 B4:1 G4:1 A4:1 C5:.5 B4:.5 A4:.5 G#4:.5 F4:1 E4:3 R:1"),
    dict(n=8, chords="Am Am Dm Am F E F E", loud=.66, lead="dulcimer", under="walk tap shaker strings", second=("flute", -8, "R:4 E5:1 C5:1 A4:2 R:4 E5:1 C5:1 A4:2 | R:4 B4:1 G#4:1 E4:2 R:4 G#4:1 B4:1 E5:2"),
         tune="A4:.5 C5:.5 E5:1 D5:.5 C5:.5 B4:1 C5:1.5 B4:.5 A4:2 D5:.5 F5:.5 A5:1 G5:.5 F5:.5 E5:1 E5:1.5 D5:.5 C5:2 | A4:.5 C5:.5 F5:1 E5:.5 D5:.5 C5:1 B4:.5 C5:.5 D5:.5 C5:.5 B4:1 G#4:1 A4:1 C5:1 B4:.5 A4:.5 G#4:.5 F4:.5 E4:3 R:1"),
    dict(n=8, chords="E E F E Am G F E", loud=.88, lead="fiddle+reed", under="walk tap shaker lute strings cello tabor", second=("horn", -6, "E3:4 E3:4 F3:4 E3:4 | A3:4 G3:4 F3:4 E3:4"),
         tune="E4:.5 F4:.5 G#4:1 A4:.5 G#4:.5 F4:1 G#4:1.5 F4:.5 E4:2 F4:.5 G#4:.5 A4:1 C5:.5 B4:.5 A4:1 B4:1.5 A4:.5 G#4:2 | A4:.5 B4:.5 C5:1 D5:.5 C5:.5 B4:1 B4:.5 C5:.5 D5:1 B4:1 G4:1 A4:1 C5:.5 B4:.5 A4:.5 G#4:.5 F4:1 E4:3 R:1"),
    dict(n=8, chords="Dm Dm Am Am F F E E", loud=.54, lead="flute", under="harp cello tap",
         tune="F5:2 E5:1 D5:1 A5:3 F5:1 E5:2 D5:1 C5:1 E5:4 | C5:2 B4:1 A4:1 F5:2 E5:1 D5:1 B4:2 C5:1 D5:1 E5:3 R:1"),
    dict(n=4, chords="F E F E", loud=.48, lead="glock", under="walk tap shaker", tune="C6:1 B5:1 A5:2 G#5:1 A5:1 B5:2 C6:1 D6:1 C6:1 A5:1 G#5:4")])

LONGDRY = dict(bpm=62, meter=4, room="outdoors", seed=89, sections=[
    dict(n=4, chords="E5 E5 F E5", loud=.40, under="drone", tune=None),
    dict(n=8, chords="E5 E5 F E5 Dm F E E5", loud=.50, lead="flute", under="drone harp",
         tune="E5:3 F5:.5 E5:.5 G#4:1 B4:3 A4:2 C5:1 B4:.5 A4:.5 B4:4 | A4:1.5 B4:.5 C5:1 D5:1 C5:2 A4:2 G#4:1 A4:.5 G#4:.5 F4:1 G#4:1 E4:3 R:1"),
    dict(n=8, chords="Am Am F E Dm Am F E", loud=.60, lead="fiddle", under="cello harp strings", second=("glock", -11, "R:3 E6:5 R:3 B5:5 | R:3 F6:5 R:3 G#5:5"),
         tune="A4:2 C5:1.5 B4:.5 A4:4 A4:1 B4:1 C5:1 D5:1 B4:4 | D5:2 F5:1 E5:1 C5:4 A4:1.5 C5:.5 B4:1 A4:1 G#4:4"),
    dict(n=8, chords="E5 E5 F E5 Dm F E E5", loud=.74, lead="strings+flute", under="cello bass bigdrum harp", second=("horn", -5, "E3:4 E3:4 F3:4 E3:4 | D3:4 F3:4 E3:4 E3:4"),
         tune="E5:3 F5:.5 E5:.5 G#4:1 B4:3 A4:2 C5:1 B4:.5 A4:.5 B4:4 | A4:1.5 B4:.5 C5:1 D5:1 C5:2 A4:2 G#4:1 A4:.5 G#4:.5 F4:1 G#4:1 E4:3 R:1"),
    dict(n=4, chords="F E5 F E5", loud=.42, lead="reed", under="drone", tune="R:2 C4:1 B3:1 G#3:4 R:2 A3:1 C4:1 B3:4")])

PIECES = {"tamarisk": TAMARISK, "longdry": LONGDRY}
