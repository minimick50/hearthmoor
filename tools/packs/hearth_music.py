"""The Damp Fiddles. A jig in G for two fiddles, one of which is only nearly here, and a drum that knows one tune."""
A = "D5:1 B4:1 G4:1 G4:1 A4:1 B4:1 C5:1 E5:1 C5:1 A4:2 F#4:1 | D5:1 B4:1 G4:1 B4:1 D5:1 G5:1 F#5:1 E5:1 D5:1 A4:3 | D5:1 B4:1 G4:1 G4:1 A4:1 B4:1 C5:1 D5:1 E5:1 D5:2 C5:1 | B4:1 D5:1 B4:1 A4:1 F#4:1 A4:1 G4:3 G4:2 R:1"
B = "E5:1 G5:1 E5:1 B4:2 E5:1 D5:1 F#5:1 D5:1 A4:3 | C5:1 E5:1 G5:1 E5:2 C5:1 B4:1 D5:1 G5:1 F#5:2 D5:1 | E5:1 G5:1 E5:1 B4:2 E5:1 D5:1 F#5:1 A5:1 F#5:2 D5:1 | E5:1 C5:1 E5:1 D5:1 A4:1 F#4:1 G4:3 G4:2 R:1"
CA = "G G C D G G D D G G C D G D G G"; CB = "Em Em D D C C G D Em Em D D C D G G"
FIDDLES = dict(bpm=138, meter=3, room="town", seed=211, sections=[
    dict(n=4, chords="G D G G", loud=.5, under="lute tabor", tune=None),
    dict(n=16, chords=CA, loud=.66, lead="fiddle", under="lute bass tabor", tune=A),
    dict(n=16, chords=CB, loud=.72, lead="fiddle", under="lute bass tabor shaker", tune=B),
    dict(n=16, chords=CA, loud=.84, lead="fiddle+flute", under="lute cello bass tabor shaker", tune=A, second=("reed", -7, "G4:3 D4:3 E4:3 F#4:3 | G4:3 B4:3 A4:3 F#4:3 | G4:3 D4:3 E4:3 F#4:3 | D4:3 F#4:3 G4:3 G4:3")),
    dict(n=16, chords=CB, loud=.90, lead="fiddle+flute", under="lute strings cello bass tabor bigdrum shaker", tune=B, second=("reed", -7, "B4:3 G4:3 A4:3 F#4:3 | G4:3 E4:3 D4:3 F#4:3 | B4:3 G4:3 A4:3 D5:3 | G4:3 F#4:3 D4:3 G4:3")),
    dict(n=4, chords="C D G G", loud=.55, lead="flute", under="lute tabor", tune="E5:1 D5:1 C5:1 D5:1 C5:1 A4:1 G4:3 G4:3")])
PIECES = {"fiddles": FIDDLES}
