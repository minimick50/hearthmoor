# Kettlebeck: a clockwork waltz in G that somebody has oiled. Every eight bars it lets off steam.
KETTLE = dict(bpm=132, meter=3, room="town", seed=83, sections=[
    dict(n=8, chords="G G C G Em Am D G", loud=.46, under="lute bass shaker", tune=None),
    dict(n=16, chords="G G C G Em Am D D G G C G Am D G G", loud=.58, lead="dulcimer", under="lute bass tabor shaker",
         tune="D5:1 B4:1 G4:1 D5:1.5 E5:.5 D5:1 E5:1 C5:1 E5:1 D5:3 | G5:1 E5:1 B4:1 C5:1 E5:1 A5:1 F#5:2 E5:1 D5:3 | D5:1 B4:1 G4:1 D5:1.5 E5:.5 D5:1 E5:1 G5:1 E5:1 D5:3 | C5:1 E5:1 A5:1 F#5:1 D5:1 F#5:1 G5:3 G5:2 R:1"),
    dict(n=16, chords="Em Em Bm Bm C G Am D Em Em Bm G C D G G", loud=.62, lead="reed", under="lute strings bass shaker", second=("glock", -9, "R:3 B5:1 G5:1 E5:1 R:3 F#5:1 D5:1 B4:1 | R:3 B5:1 G5:1 D5:1 R:3 A5:1 F#5:1 D5:1 | R:3 B5:1 G5:1 E5:1 R:3 B5:1 G5:1 D5:1 | R:3 A5:1 F#5:1 D5:1 G5:3 R:3"),
         tune="E4:2 G4:1 B4:2 A4:1 F#4:2 B4:1 D5:3 | E5:2 C5:1 B4:2 G4:1 A4:1 C5:1 E5:1 D5:3 | E4:2 G4:1 B4:2 E5:1 D5:2 B4:1 G4:3 | C5:1 E5:1 G4:1 F#4:1 A4:1 D5:1 G4:3 G4:2 R:1"),
    dict(n=16, chords="G G C G Em Am D D G G C G Am D G G", loud=.86, lead="fiddle+dulcimer", under="lute strings cello bass tabor bigdrum shaker", second=("horn", -6, "B3:3 D4:3 E4:3 D4:3 | G4:3 E4:3 F#4:3 D4:3 | B3:3 D4:3 C4:3 B3:3 | C4:3 D4:3 B3:3 G3:3"),
         tune="D5:1 B4:1 G4:1 D5:1.5 E5:.5 D5:1 E5:1 C5:1 E5:1 D5:3 | G5:1 E5:1 B4:1 C5:1 E5:1 A5:1 F#5:2 E5:1 D5:3 | D5:1 B4:1 G4:1 D5:1.5 E5:.5 D5:1 E5:1 G5:1 E5:1 D5:3 | C5:1 E5:1 A5:1 F#5:1 D5:1 F#5:1 G5:3 G5:2 R:1"),
    dict(n=8, chords="C G Am D C G D G", loud=.5, lead="flute", under="harp drone", tune="E5:3 D5:3 C5:2 E5:1 F#5:3 | G5:2 E5:1 D5:2 B4:1 A4:3 G4:3")])

# The Old Works: E phrygian, slow and heavy, like something large breathing in its sleep. A hammer, far off, that never quite stops.
CLINKER = dict(bpm=72, meter=4, room="hall", seed=97, sections=[
    dict(n=4, chords="Em Em F Em", loud=.44, under="drone bigdrum", tune=None),
    dict(n=8, chords="Em F Em Dm Em F G Em", loud=.54, lead="horn", under="drone cello tap",
         tune="E4:3 F4:1 C4:3 A3:1 B3:2 E4:2 D4:4 | E4:2 G4:2 F4:3 C4:1 D4:2 B3:2 E4:4"),
    dict(n=8, chords="Am Em F Em Am G F Em", loud=.64, lead="strings", under="cello bass tap bigdrum", second=("glock", -11, "R:3 E6:5 R:3 B5:5 | R:3 E6:5 R:3 C6:5"),
         tune="A4:3 B4:1 G4:2 E4:2 F4:3 A4:1 G4:4 | C5:2 A4:2 B4:2 G4:2 A4:1 G4:1 F4:2 E4:4"),
    dict(n=8, chords="Em F Em Dm Em F G Em", loud=.88, lead="horn+strings", under="cello bass tabor bigdrum tap", second=("fiddle", -6, "B4:4 A4:4 G4:4 A4:4 | B4:4 C5:4 D5:4 B4:4"),
         tune="E4:3 F4:1 C4:3 A3:1 B3:2 E4:2 D4:4 | E4:2 G4:2 F4:3 C4:1 D4:2 B3:2 E4:4"),
    dict(n=4, chords="F G F Em", loud=.44, lead="reed", under="drone", tune="C5:2 A4:2 B4:2 G4:2 A4:1 G4:1 F4:2 E4:4")])
PIECES = {"kettle": KETTLE, "clinker": CLINKER}
