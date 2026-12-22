"""Music for Snibtown, the Rootcellar and Ironback."""
# A goblin march in G minor. It stamps, it is very pleased with itself, and it nearly keeps in step.
SNIB = dict(bpm=112, meter=4, room="outdoors", seed=83, sections=[
    dict(n=4, chords="Gm Gm Cm D", loud=.46, under="walk tap", tune=None),
    dict(n=8, chords="Gm Gm Cm D Gm Eb D Gm", loud=.6, lead="reed", under="walk tap tabor",
         tune="G4:1 Bb4:.5 A4:.5 G4:1 D4:1 G4:1 Bb4:.5 C5:.5 D5:2 Eb5:1 D5:.5 C5:.5 Bb4:1 C5:1 A4:1 F#4:1 D4:2 | G4:1 Bb4:.5 A4:.5 G4:1 D4:1 Eb4:1 G4:1 Bb4:2 A4:.5 Bb4:.5 C5:1 A4:1 F#4:1 G4:3 R:1"),
    dict(n=8, chords="Bb F Gm D Bb F Cm D", loud=.62, lead="dulcimer", under="lute bass tap shaker", second=("horn", -7, "D4:4 C4:4 Bb3:4 A3:4 | D4:4 C4:4 Eb4:2 C4:2 D4:4"),
         tune="D5:1 F5:.5 D5:.5 Bb4:2 C5:1 A4:1 F4:2 Bb4:.5 A4:.5 G4:1 Bb4:1 D5:1 A4:3 R:1 | D5:1 F5:.5 D5:.5 Bb4:2 C5:.5 D5:.5 C5:1 A4:1 F4:1 Eb5:1.5 D5:.5 C5:1 Eb5:1 D5:1 C5:1 A4:1 F#4:1"),
    dict(n=8, chords="Gm Gm Cm D Gm Eb D Gm", loud=.86, lead="reed+horn", under="walk tap lute cello tabor bigdrum shaker", second=("flute", -6, "R:2 D5:1 Bb5:1 R:2 F5:1 A5:1 G5:2 Eb5:2 F#5:4 | R:2 D5:1 Bb5:1 G5:2 Eb5:2 D5:2 F#5:2 G5:3 R:1"),
         tune="G4:1 Bb4:.5 A4:.5 G4:1 D4:1 G4:1 Bb4:.5 C5:.5 D5:2 Eb5:1 D5:.5 C5:.5 Bb4:1 C5:1 A4:1 F#4:1 D4:2 | G4:1 Bb4:.5 A4:.5 G4:1 D4:1 Eb4:1 G4:1 Bb4:2 A4:.5 Bb4:.5 C5:1 A4:1 F#4:1 G4:3 R:1"),
    dict(n=4, chords="Cm Gm D Gm", loud=.46, lead="glock", under="walk", tune="G5:1 Eb5:1 C5:2 D5:1 Bb4:1 G4:2 A4:1 C5:1 F#5:2 G5:4")])
# Under the roots. E minor, very slow, with a thread of a tune that keeps going back to where it started.
ROOTS = dict(bpm=60, meter=4, room="cave", seed=97, sections=[
    dict(n=4, chords="Em Em C Bm", loud=.4, under="drone", tune=None),
    dict(n=8, chords="Em C Am Em G D Am Bm", loud=.5, lead="glock", under="drone harp",
         tune="E5:1 G5:1 B5:2 R:1 G5:1 E5:2 A5:2 E5:1 C5:1 B4:4 | D5:1 G5:1 B5:2 A5:2 F#5:2 E5:1 C5:1 A4:2 B4:4"),
    dict(n=8, chords="Em Bm C G Am Em C Bm", loud=.6, lead="fiddle", under="cello strings harp", second=("glock", -10, "R:3 B5:5 R:3 G5:5 | R:3 C6:5 R:2 F#5:6"),
         tune="E4:3 G4:1 F#4:2 D4:2 E4:1 G4:1 C5:2 B4:3 D5:1 | C5:2 A4:1 E4:1 G4:3 F#4:1 E4:2 G4:2 F#4:4") ,
    dict(n=8, chords="Em C Am Em G D Am Em", loud=.7, lead="strings+flute", under="cello bass harp bigdrum", second=("horn", -7, "B3:4 G3:4 A3:4 G3:4 | B3:4 A3:4 C4:4 B3:4"),
         tune="E4:1 G4:1 B4:2 R:1 G4:1 E4:2 A4:2 E4:1 C5:1 B4:4 | D5:1 B4:1 G4:2 A4:2 F#4:2 E4:1 C5:1 A4:2 G4:2 E4:2"),
    dict(n=4, chords="C Am Bm Em", loud=.4, lead="glock", under="drone", tune="R:2 G5:2 E5:4 D5:2 F#5:2 E5:4")])
# The mine, and the people who avoid it. A work song in A minor, with a hammer on two and four.
IRONBACK = dict(bpm=96, meter=4, room="outdoors", seed=109, sections=[
    dict(n=4, chords="Am Am G Am", loud=.46, under="tap bass bigdrum", tune=None),
    dict(n=8, chords="Am G Am Em F C G Am", loud=.58, lead="horn", under="lute bass tap",
         tune="A3:2 C4:1 E4:1 D4:2 B3:2 C4:1.5 B3:.5 A3:1 C4:1 B3:3 R:1 | A3:1 C4:1 F4:2 E4:2 C4:2 D4:1.5 C4:.5 B3:1 G3:1 A3:3 R:1"),
    dict(n=8, chords="F G C Am Dm G E Am", loud=.64, lead="fiddle", under="lute strings bass tap", second=("dulcimer", -8, "R:2 A5:1 C6:1 R:2 B5:1 D6:1 R:2 E5:1 G5:1 R:2 E5:1 A5:1 | R:2 F5:1 A5:1 R:2 D5:1 G5:1 R:2 G#5:1 B5:1 A5:4"),
         tune="C5:1.5 A4:.5 F4:2 D5:1.5 B4:.5 G4:2 E5:1 D5:1 C5:1 G4:1 A4:3 R:1 | F5:1.5 E5:.5 D5:1 A4:1 B4:1 D5:1 G4:2 G#4:1 B4:1 E5:1 D5:1 C5:3 R:1"),
    dict(n=8, chords="Am G Am Em F C G Am", loud=.88, lead="horn+strings", under="lute cello bass tap tabor bigdrum shaker", second=("flute", -6, "E5:4 D5:4 E5:2 A5:2 G5:4 | F5:4 E5:4 D5:2 G5:2 E5:4"),
         tune="A4:2 C5:1 E5:1 D5:2 B4:2 C5:1.5 B4:.5 A4:1 C5:1 B4:3 R:1 | A4:1 C5:1 F5:2 E5:2 C5:2 D5:1.5 C5:.5 B4:1 G4:1 A4:3 R:1"),
    dict(n=4, chords="F G E Am", loud=.45, lead="dulcimer", under="bass tap", tune="A4:1 C5:1 F5:2 B4:1 D5:1 G5:2 G#4:1 B4:1 E5:2 A4:4")])
PIECES = {"snib": SNIB, "roots": ROOTS, "ironback": IRONBACK}
