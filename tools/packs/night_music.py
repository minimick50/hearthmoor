"""Number Thirteen. A music box on the landing, a clock that is nearly in time, and somebody walking about overhead."""
NIGHT = dict(bpm=104, meter=3, room="hall", seed=137, sections=[
    dict(n=4, chords="Cm Cm Fm G", loud=.42, under="harp tap", tune=None),
    dict(n=16, chords="Cm G Cm Cm Fm Cm G G Cm G Cm Eb Fm G Cm Cm", loud=.54, lead="glock", under="harp cello",
         tune="C5:1 Eb5:1 G5:1 F5:2 D5:1 Eb5:2 C5:1 G4:3 | Ab4:1 C5:1 F5:1 Eb5:2 C5:1 B4:2 D5:1 G4:3 | C5:1 Eb5:1 G5:1 F5:2 D5:1 Eb5:2 C5:1 G5:3 | Ab5:1 G5:1 F5:1 D5:1 B4:1 D5:1 C5:3 C5:2 R:1"),
    dict(n=16, chords="Ab Eb Fm Cm Ab Bb Eb Eb Fm Cm G Cm Ab Fm G G", loud=.62, lead="reed", under="lute cello bass", second=("glock", -11, "R:3 R:1 G5:1 Bb5:1 R:3 R:1 Eb5:1 G5:1 | R:3 R:1 D5:1 F5:1 R:3 Bb5:3 | R:3 R:1 G5:1 Eb5:1 R:3 G5:3 | R:3 R:1 Ab5:1 F5:1 D5:3 R:3"),
         tune="Eb4:2 C4:1 G4:2 Eb4:1 F4:2 Ab4:1 G4:3 | Ab4:2 C5:1 Bb4:2 F4:1 G4:3 Eb4:3 | F4:2 Ab4:1 G4:2 Eb4:1 D4:2 F4:1 Eb4:3 | C5:2 Ab4:1 F4:2 Ab4:1 G4:3 D4:2 R:1"),
    dict(n=16, chords="Cm G Cm Cm Fm Cm G G Cm G Cm Eb Fm G Cm Cm", loud=.84, lead="strings+glock", under="lute cello bass tabor tap", second=("horn", -7, "C4:3 D4:3 Eb4:3 C4:3 | C4:3 C4:3 D4:3 B3:3 | C4:3 D4:3 Eb4:3 Bb3:3 | Ab3:3 B3:3 C4:3 C4:3"),
         tune="C5:1 Eb5:1 G5:1 F5:2 D5:1 Eb5:2 C5:1 G4:3 | Ab4:1 C5:1 F5:1 Eb5:2 C5:1 B4:2 D5:1 G4:3 | C5:1 Eb5:1 G5:1 F5:2 D5:1 Eb5:2 C5:1 G5:3 | Ab5:1 G5:1 F5:1 D5:1 B4:1 D5:1 C5:3 C5:2 R:1"),
    dict(n=4, chords="Ab G Cm Cm", loud=.4, lead="glock", under="harp", tune="C5:1 Eb5:1 Ab5:1 G5:2 D5:1 C5:3 C5:3")])
PIECES = {"night": NIGHT}
