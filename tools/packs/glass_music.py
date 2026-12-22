"""Music for the Glassmoor."""
# E lydian-ish over A: the raised fourth never lets the tune sit down. Glockenspiel like light on glass, a long flute, and later the strings.
GLASS = dict(bpm=76, meter=4, room="outdoors", seed=91, sections=[
    dict(n=4, chords="A Bm A E", loud=.40, under="harp drone", tune=None),
    dict(n=8, chords="A Bm E A D Bm E A", loud=.52, lead="glock", under="harp drone",
         tune="C#5:1 E5:1 A5:2 F#5:2 D5:2 E5:1 G#5:1 B5:2 A5:3 R:1 | F#5:1 A5:1 D6:2 B5:2 F#5:2 G#5:1 B5:1 E5:2 A5:3 R:1"),
    dict(n=8, chords="A Em G D A Em Bm E", loud=.58, lead="flute", under="harp cello strings", second=("glock", -11, "R:4 R:2 B5:1 G5:1 R:4 R:2 A5:1 F#5:1 | R:4 R:2 G5:1 E5:1 R:4 R:2 B5:1 G#5:1"),
         tune="E5:3 C#5:1 B4:2 G4:2 D5:3 B4:1 A4:3 R:1 | E5:2 A5:2 G5:3 E5:1 F#5:2 D5:1 B4:1 E5:3 R:1"),
    dict(n=8, chords="D A Bm E D A G E", loud=.68, lead="fiddle", under="lute strings cello bass",
         tune="F#5:2 A5:1 F#5:1 E5:3 C#5:1 D5:1.5 C#5:.5 B4:1 F#4:1 G#4:2 B4:2 | F#5:1 A5:1 D6:1 A5:1 C#6:2 A5:2 B5:1 G5:1 D5:1 G5:1 E5:3 R:1"),
    dict(n=8, chords="A Bm E A D Bm E A", loud=.80, lead="strings+flute", under="lute cello bass harp bigdrum shaker", second=("horn", -6, "E4:4 F#4:4 G#4:4 A4:4 | A4:4 F#4:4 G#4:2 B4:2 A4:4"),
         tune="C#5:1 E5:1 A5:2 F#5:2 D5:2 E5:1 G#5:1 B5:2 A5:3 R:1 | F#5:1 A5:1 D6:2 B5:2 F#5:2 G#5:1 B5:1 E5:2 A5:3 R:1"),
    dict(n=4, chords="D Bm G A", loud=.42, lead="glock", under="harp drone", tune="A5:2 F#5:2 D5:2 F#5:2 B5:2 G5:2 E5:4")])
# Downstairs. A waltz that goes round and down, like the stairs. Every second bar is a step lower than you expected.
DOWN = dict(bpm=100, meter=3, room="town", seed=97, sections=[
    dict(n=8, chords="Am Am F F Dm Dm E E", loud=.42, under="harp drone", tune=None),
    dict(n=16, chords="Am G F E Dm C Bb E Am G F E Dm E Am Am", loud=.55, lead="dulcimer", under="harp bass",
         tune="E5:2 C5:1 D5:2 B4:1 C5:2 A4:1 B4:3 | A4:2 F4:1 G4:2 E4:1 F4:2 D4:1 G#4:3 | E5:1 F5:1 E5:1 D5:2 B4:1 C5:1 D5:1 C5:1 B4:3 | A4:1 D5:1 F5:1 E5:2 G#4:1 A4:3 A4:2 R:1"),
    dict(n=16, chords="F C Dm Am Bb F E E F C Dm Am Bb E Am Am", loud=.64, lead="reed", under="harp strings cello", second=("glock", -11, "R:3 G5:1 E5:2 R:3 E5:1 C5:2 | R:3 A5:1 F5:2 R:3 G#5:1 B5:2 | R:3 G5:1 E5:2 R:3 E5:1 C5:2 | R:3 B5:1 G#5:2 R:3 A5:3"),
         tune="A4:2 C5:1 G4:3 F4:2 A4:1 E4:3 | D4:2 F4:1 A4:2 C5:1 B4:3 G#4:3 | A4:2 C5:1 E5:3 D5:2 A4:1 C5:3 | Bb4:2 D5:1 B4:2 G#4:1 A4:3 A4:2 R:1"),
    dict(n=16, chords="Am G F E Dm C Bb E Am G F E Dm E Am Am", loud=.80, lead="fiddle+dulcimer", under="harp strings cello bass tabor", second=("horn", -6, "A3:3 G3:3 F3:3 E3:3 | D4:3 C4:3 Bb3:3 B3:3 | A3:3 G3:3 F3:3 E3:3 | D4:3 E4:3 A3:3 A3:3"),
         tune="E5:2 C5:1 D5:2 B4:1 C5:2 A4:1 B4:3 | A4:2 F4:1 G4:2 E4:1 F4:2 D4:1 G#4:3 | E5:1 F5:1 E5:1 D5:2 B4:1 C5:1 D5:1 C5:1 B4:3 | A4:1 D5:1 F5:1 E5:2 G#4:1 A4:3 A4:2 R:1"),
    dict(n=8, chords="F Dm E Am F Dm E E", loud=.44, lead="glock", under="harp drone", tune="C6:3 A5:3 G#5:3 A5:3 | A5:3 F5:3 E5:3 R:3")])
PIECES = {"glass": GLASS, "glass_down": DOWN}
