"""Music for the end of the story. All four share one small tune: four notes up, and then a wait."""
# The Forfeit. D minor at a walk, with a clock in the bass that is never late.
FORFEIT = dict(bpm=72, meter=4, room="outdoors", seed=211, sections=[
    dict(n=4, chords="Dm Dm Bb A", loud=.42, under="drone tap", tune=None),
    dict(n=8, chords="Dm Gm Dm A Bb F Gm A", loud=.52, lead="reed", under="walk harp",
         tune="D4:1 E4:1 F4:1 A4:3 R:2 | G4:1 A4:1 Bb4:1 D5:3 C#5:2 | D5:2 C5:1 Bb4:1 A4:2 F4:2 | G4:1.5 F4:.5 E4:1 G4:1 A4:3 R:1"),
    dict(n=8, chords="Bb F Gm Dm Bb F E A", loud=.6, lead="fiddle", under="strings cello tap", second=("glock", -11, "R:4 A5:2 F5:2 R:4 D5:2 A5:2 | R:4 F5:2 C6:2 R:4 E5:4"),
         tune="F5:3 D5:1 C5:3 A4:1 Bb4:2 G4:2 A4:4 | D5:3 F5:1 A5:2 G5:1 F5:1 E5:2 D5:1 B4:1 C#5:3 R:1"),
    dict(n=8, chords="Dm Gm Dm A Bb F Gm A", loud=.78, lead="strings+horn", under="walk cello bigdrum tap", second=("flute", -7, "R:2 A5:3 F5:3 | R:2 D6:3 C#6:3 | F5:4 A5:4 | Bb5:4 E5:4"),
         tune="D4:1 E4:1 F4:1 A4:3 R:2 | G4:1 A4:1 Bb4:1 D5:3 C#5:2 | D5:2 C5:1 Bb4:1 A4:2 F4:2 | G4:1.5 F4:.5 E4:1 G4:1 A4:3 R:1"),
    dict(n=4, chords="Bb Gm A Dm", loud=.42, lead="glock", under="drone", tune="D5:1 E5:1 F5:1 A5:3 R:2 | G5:2 E5:2 D5:4")])

# The Counting House. A stiff little waltz for people with ink on their cuffs. The third bar is always a beat out.
COUNTING = dict(bpm=112, meter=3, room="town", seed=223, sections=[
    dict(n=8, chords="Gm Gm Cm Cm D D Gm Gm", loud=.44, under="harp bass tap", tune=None),
    dict(n=16, chords="Gm Gm Cm Gm Eb Bb D D Gm Gm Cm Gm Eb D Gm Gm", loud=.56, lead="dulcimer", under="harp bass",
         tune="G4:1 A4:1 Bb4:1 D5:3 C5:1 Bb4:1 G4:1 Bb4:3 | Eb5:1 D5:1 Bb4:1 F4:2 G4:1 A4:3 F#4:2 D4:1 | G4:1 A4:1 Bb4:1 D5:3 Eb5:1 D5:1 C5:1 Bb4:3 | G4:1 Bb4:1 Eb5:1 D5:2 A4:1 G4:3 R:3"),
    dict(n=16, chords="Eb Bb Cm Gm Eb Bb A D Eb Bb Cm Gm Cm D Gm Gm", loud=.64, lead="reed", under="harp cello bass tap", second=("glock", -10, "R:3 F5:1 D5:1 F5:1 R:3 G5:1 D5:1 G5:1 | R:3 F5:1 Bb5:1 F5:1 R:3 A5:3 | R:3 D5:1 F5:1 Bb5:1 R:3 D5:1 G5:1 Bb5:1 | R:6 R:3 G5:3"),
         tune="Bb4:2 G4:1 F4:2 D4:1 Eb4:1 G4:1 C5:1 Bb4:3 | G4:2 Bb4:1 D5:2 Bb4:1 C#5:2 A4:1 D5:3 | Eb5:2 Bb4:1 D5:2 F4:1 G4:1 C5:1 Eb5:1 D5:3 | C5:1 Bb4:1 A4:1 F#4:2 A4:1 G4:3 R:3"),
    dict(n=16, chords="Gm Gm Cm Gm Eb Bb D D Gm Gm Cm Gm Eb D Gm Gm", loud=.80, lead="fiddle+dulcimer", under="strings cello bass tabor", second=("horn", -7, "G3:6 Eb4:3 D4:3 | Eb4:3 D4:3 D4:3 A3:3 | Bb3:6 C4:3 Bb3:3 | Eb4:3 F#4:3 G4:6"),
         tune="G4:1 A4:1 Bb4:1 D5:3 C5:1 Bb4:1 G4:1 Bb4:3 | Eb5:1 D5:1 Bb4:1 F4:2 G4:1 A4:3 F#4:2 D4:1 | G4:1 A4:1 Bb4:1 D5:3 Eb5:1 D5:1 C5:1 Bb4:3 | G4:1 Bb4:1 Eb5:1 D5:2 A4:1 G4:3 R:3")])

# His office. The same four notes, with nowhere left to wait.
NOTICE = dict(bpm=138, meter=4, room="town", seed=239, sections=[
    dict(n=4, chords="Cm Cm Ab G", loud=.62, under="walk tap bigdrum", tune=None),
    dict(n=8, chords="Cm Fm Cm G Ab Eb Fm G", loud=.78, lead="strings", under="walk tabor bigdrum cello", second=("horn", -5, "C4:4 F4:4 Eb4:4 D4:4 | Eb4:4 G4:4 F4:4 D4:4"),
         tune="C5:1 D5:1 Eb5:1 G5:2 F5:1 Eb5:1 D5:1 | C5:1 D5:1 Eb5:1 C5:1 B4:3 G4:1 | Ab4:1 C5:1 Eb5:1 Ab5:2 G5:1 F5:1 Eb5:1 | F5:1 Eb5:1 D5:1 C5:1 B4:2 D5:2"),
    dict(n=8, chords="Cm Fm Cm G Ab Eb Fm G", loud=.86, lead="fiddle+reed", under="walk tabor bigdrum strings shaker", second=("glock", -8, "G5:1 Eb5:1 C5:1 Eb5:1 Ab5:1 F5:1 C5:1 F5:1 | G5:1 Eb5:1 C5:1 Eb5:1 D5:1 B4:1 G4:1 B4:1 | Eb5:1 C5:1 Ab4:1 C5:1 G5:1 Eb5:1 Bb4:1 Eb5:1 | F5:1 C5:1 Ab4:1 C5:1 D5:1 B4:1 G4:1 B4:1"),
         tune="Eb5:.5 D5:.5 C5:1 G4:1 C5:1 F5:.5 Eb5:.5 D5:1 C5:1 Ab4:1 | G4:.5 Ab4:.5 G4:1 Eb4:1 C5:1 B4:1 D5:1 G4:2 | C5:.5 D5:.5 Eb5:1 Ab5:1 G5:1 Eb5:1 G5:1 Bb5:2 | Ab5:.5 G5:.5 F5:1 Eb5:1 C5:1 D5:1 B4:1 G4:2"),
    dict(n=8, chords="Ab Eb Fm Cm Ab Eb D G", loud=.66, lead="horn", under="cello strings bigdrum tap", second=("flute", -6, "R:2 C6:2 Bb5:4 | R:2 Ab5:2 G5:4 | R:2 Eb6:2 Bb5:4 | A5:4 B5:4"),
         tune="C4:2 Eb4:2 G4:3 F4:1 | F4:2 Ab4:2 G4:4 | C5:2 Ab4:2 Bb4:2 G4:2 | F#4:3 A4:1 G4:3 R:1"),
    dict(n=8, chords="Cm Fm Cm G Ab Fm G Cm", loud=.98, lead="strings+horn", under="walk tabor bigdrum cello shaker", second=("fiddle", -5, "Eb5:1 F5:1 G5:1 C6:2 Bb5:1 Ab5:1 F5:1 | G5:1 F5:1 Eb5:1 G5:1 D5:4 | Ab5:2 C6:2 Ab5:2 F5:2 | D5:1 F5:1 G5:1 B5:1 C6:4"),
         tune="C5:1 D5:1 Eb5:1 G5:2 F5:1 Eb5:1 D5:1 | C5:1 D5:1 Eb5:1 C5:1 B4:3 G4:1 | Ab4:1 C5:1 Eb5:1 Ab5:2 G5:1 F5:1 Eb5:1 | D5:1 Eb5:1 D5:1 B4:1 C5:3 R:1")])

# The bench by the river. The four notes again, in the major at last, and somebody answers them.
LATE = dict(bpm=60, meter=4, room="outdoors", seed=251, sections=[
    dict(n=4, chords="F C Dm Bb", loud=.34, under="harp", tune=None),
    dict(n=8, chords="F C Dm Bb F Gm C F", loud=.42, lead="flute", under="harp",
         tune="F4:1 G4:1 A4:1 C5:3 R:2 | D5:1 C5:1 A4:1 F4:3 R:2 | F4:1 G4:1 A4:1 C5:2 D5:1 Bb4:2 | A4:1.5 G4:.5 G4:2 F4:3 R:1"),
    dict(n=8, chords="Dm Am Bb F Gm Dm Gm C", loud=.5, lead="fiddle", under="harp cello", second=("glock", -13, "R:6 A5:2 | R:6 F5:2 | R:6 D6:2 | R:6 E5:2"),
         tune="A4:2 D5:2 C5:3 A4:1 | Bb4:2 D5:2 C5:4 | Bb4:2 G4:2 A4:3 F4:1 | G4:2 Bb4:2 G4:4"),
    dict(n=8, chords="F C Dm Bb F Gm C F", loud=.6, lead="flute", under="strings cello harp", second=("horn", -8, "R:6 F4:2 | R:4 F4:4 | C4:4 D4:4 | E4:4 F4:4"),
         tune="F4:1 G4:1 A4:1 C5:3 R:2 | D5:1 C5:1 A4:1 F4:3 R:2 | F4:1 G4:1 A4:1 C5:2 D5:1 F5:2 | E5:1.5 D5:.5 C5:2 F5:3 R:1"),
    dict(n=4, chords="Bb C F F", loud=.34, lead="glock", under="harp", tune="F5:1 G5:1 A5:1 C6:3 R:2 | R:2 A5:2 F5:4")])
PIECES = {"forfeit": FORFEIT, "counting": COUNTING, "notice": NOTICE, "late": LATE}
