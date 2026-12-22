# The Verge. G with a flat seventh, so it never quite sits down. A dulcimer hops from branch to branch over a small drum, and everybody else climbs after it.
A = "G4:.5 B4:.5 D5:1 B4:.5 D5:.5 G5:1 F5:1 C5:.5 A4:.5 C5:2 E5:.5 D5:.5 C5:1 G4:1 C5:1 D5:1.5 B4:.5 G4:2 | G4:.5 B4:.5 D5:1 G5:.5 A5:.5 B5:1 A5:1 F5:.5 C5:.5 F5:2 D5:.5 F5:.5 A5:1 F5:1 D5:1 B4:1 A4:.5 B4:.5 G4:2"
JUNGLE = dict(bpm=108, meter=4, room="outdoors", seed=83, sections=[
    dict(n=4, chords="G F G F", loud=.42, under="tabor shaker drone", tune=None),
    dict(n=8, chords="G F C G G F Dm G", loud=.58, lead="dulcimer", under="walk tabor shaker", tune=A),
    dict(n=8, chords="Em C G D Em C D G", loud=.6, lead="flute", under="harp bass tabor shaker", second=("glock", -11, "R:3 B5:1 R:3 E6:1 R:3 D6:1 R:2 F#6:1 D6:1 | R:3 G5:1 R:3 C6:1 R:3 A5:1 R:2 D6:2"),
         tune="B4:2 E5:1 G5:1 G5:1.5 E5:.5 C5:2 D5:1 G5:1 B5:2 A5:3 F#5:1 | G5:1 E5:1 B4:1 E5:1 C5:1 E5:1 G5:2 F#5:1 A5:1 D5:1 F#5:1 G5:3 R:1"),
    dict(n=8, chords="Am G F C Am G F G", loud=.66, lead="reed", under="walk strings tabor tap", second=("flute", -8, "R:4 D6:2 B5:2 R:4 E6:2 C6:2 | R:4 D6:2 B5:2 R:4 B5:4"),
         tune="A4:1 C5:.5 E5:.5 A5:2 G5:1 D5:1 B4:2 A4:.5 C5:.5 F5:1 E5:1 C5:1 G4:1 C5:1 E5:2 | A5:1 G5:.5 E5:.5 C5:1 A4:1 B4:1 D5:1 G5:2 F5:1 A5:1 C6:1 A5:1 G5:2 D5:1 B4:1"),
    dict(n=8, chords="G F C G G F Dm G", loud=.88, lead="fiddle+dulcimer", under="lute strings bass tabor bigdrum shaker", second=("horn", -6, "D4:4 C4:4 E4:4 D4:4 | D4:4 F4:4 A4:2 F4:2 G4:4"), tune=A),
    dict(n=4, chords="F C G G", loud=.44, lead="glock", under="harp tabor shaker", tune="A5:2 C6:2 G5:2 E5:2 D5:1 B5:1 G5:2 R:4")])
# Under the temple. Slow, like something breathing out. The E flat keeps leaning on the door.
DEEP = dict(bpm=60, meter=4, room="outdoors", seed=97, sections=[
    dict(n=4, chords="Dm Dm Eb Dm", loud=.40, under="drone bigdrum", tune=None),
    dict(n=8, chords="Dm Eb Gm Dm Dm Bb Eb Dm", loud=.50, lead="flute", under="drone harp",
         tune="D4:2 F4:1 A4:1 G4:3 Eb4:1 D4:1 G4:1 Bb4:2 A4:4 | A4:2 D5:1 C5:1 Bb4:2 F4:2 G4:1.5 F4:.5 Eb4:2 D4:3 R:1"),
    dict(n=8, chords="Gm Dm Eb Bb Gm Cm A Dm", loud=.60, lead="reed", under="cello strings bigdrum", second=("glock", -12, "R:3 D6:5 R:3 F5:5 | R:3 G5:5 R:3 A5:5"),
         tune="Bb4:2 D5:1 G5:1 F5:3 D5:1 Eb5:2 D5:1 Bb4:1 D5:4 | G5:2 D5:1 Bb4:1 C5:3 G4:1 A4:1 C#5:1 E5:2 D5:4"),
    dict(n=8, chords="Dm Eb Gm Dm Dm Bb Eb Dm", loud=.70, lead="strings+flute", under="cello harp bigdrum", second=("horn", -6, "D4:4 Eb4:4 D4:4 D4:4 | A3:4 Bb3:4 Bb3:4 A3:4"),
         tune="D4:2 F4:1 A4:1 G4:3 Eb4:1 D4:1 G4:1 Bb4:2 A4:4 | A4:2 D5:1 C5:1 Bb4:2 F4:2 G4:1.5 F4:.5 Eb4:2 D4:3 R:1"),
    dict(n=4, chords="Eb Dm Eb Dm", loud=.40, lead="glock", under="drone", tune="R:2 Bb5:6 | R:2 A5:3 F5:3")])
PIECES = {"jungle": JUNGLE, "jungle_deep": DEEP}
