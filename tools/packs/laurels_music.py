"""Four pieces: the Laurels, the Trades Cellar, and the Unders, near the top and further down. See tools/audio/tracks.py for how a piece is written."""
# The Laurels. A waltz in F for people who have nowhere else to be, with the sun in their eyes.
LAURELS = dict(bpm=92, meter=3, room="outdoors", seed=121, sections=[
    dict(n=4, chords="F C Dm Bb", loud=.42, under="harp", tune=None),
    dict(n=16, chords="F F Bb F Dm Gm C C F F Bb F Gm C F F", loud=.56, lead="flute", under="harp cello",
         tune="A4:2 C5:1 F5:2 E5:1 D5:2 F5:1 C5:3 | A4:1 D5:1 F5:1 G5:2 F5:1 E5:2 D5:1 C5:3 | A4:2 C5:1 F5:2 G5:1 A5:2 F5:1 C5:3 | Bb4:1 D5:1 G5:1 E5:1 D5:1 C5:1 F5:3 F5:2 R:1"),
    dict(n=16, chords="Dm Am Bb F Gm Dm C C Dm Am Bb F Gm C F F", loud=.6, lead="reed", under="lute cello bass", second=("glock", -11, "R:3 R:1 A5:1 C6:1 R:3 R:1 F5:1 A5:1 | R:3 R:1 D6:1 A5:1 R:3 G5:3 | R:3 R:1 A5:1 C6:1 R:3 F5:3 | R:3 R:1 G5:1 E5:1 F5:3 R:3"),
         tune="D4:2 F4:1 E4:2 C4:1 D4:1 F4:1 Bb4:1 A4:3 | Bb4:2 A4:1 F4:2 D4:1 G4:2 F4:1 E4:3 | D4:2 F4:1 E4:2 A4:1 Bb4:2 D5:1 C5:3 | Bb4:1 A4:1 G4:1 E4:1 G4:1 C5:1 A4:3 F4:2 R:1"),
    dict(n=16, chords="F F Bb F Dm Gm C C F F Bb F Gm C F F", loud=.8, lead="strings+flute", under="harp cello bass shaker", second=("horn", -8, "C4:3 A3:3 D4:3 C4:3 | A3:3 Bb3:3 C4:3 E4:3 | C4:3 A3:3 D4:3 C4:3 | Bb3:3 C4:3 A3:3 A3:3"),
         tune="A4:2 C5:1 F5:2 E5:1 D5:2 F5:1 C5:3 | A4:1 D5:1 F5:1 G5:2 F5:1 E5:2 D5:1 C5:3 | A4:2 C5:1 F5:2 G5:1 A5:2 F5:1 C5:3 | Bb4:1 D5:1 G5:1 E5:1 D5:1 C5:1 F5:3 F5:2 R:1"),
    dict(n=4, chords="Bb C F F", loud=.4, lead="glock", under="harp", tune="D5:2 F5:1 E5:2 G5:1 A5:3 F5:3")])
# The Trades Cellar. Somebody is hammering, somebody is sawing, and by accident it is a tune.
TRADES = dict(bpm=112, meter=4, room="hall", seed=125, sections=[
    dict(n=4, chords="G F C G", loud=.46, under="tap lute", tune=None),
    dict(n=8, chords="G F C G G F C G", loud=.58, lead="dulcimer", under="lute tap bass",
         tune="G4:1 B4:.5 D5:.5 G5:1 D5:1 F5:1 E5:.5 D5:.5 C5:1 A4:1 C5:1 E5:.5 G5:.5 E5:1 C5:1 D5:3 R:1 | G4:1 B4:.5 D5:.5 G5:1 A5:1 F5:1 E5:.5 D5:.5 C5:2 E5:1 D5:1 C5:1 A4:1 G4:3 R:1"),
    dict(n=8, chords="Em C G D Em C D D", loud=.62, lead="reed", under="lute cello bass tap shaker",
         tune="E5:1.5 D5:.5 B4:1 G4:1 C5:1.5 B4:.5 A4:1 E4:1 G4:1 B4:1 D5:1 B4:1 A4:3 R:1 | E5:1.5 D5:.5 B4:1 G4:1 C5:1 E5:1 G5:1 E5:1 D5:1 F#5:1 A5:1 F#5:1 D5:3 R:1"),
    dict(n=8, chords="G F C G G F C G", loud=.84, lead="fiddle+dulcimer", under="lute strings cello bass tabor tap shaker", second=("horn", -7, "D4:4 C4:4 E4:4 D4:4 | B3:4 A3:4 G3:4 B3:4"),
         tune="G4:1 B4:.5 D5:.5 G5:1 D5:1 F5:1 E5:.5 D5:.5 C5:1 A4:1 C5:1 E5:.5 G5:.5 E5:1 C5:1 D5:3 R:1 | G4:1 B4:.5 D5:.5 G5:1 A5:1 F5:1 E5:.5 D5:.5 C5:2 E5:1 D5:1 C5:1 A4:1 G4:3 R:1"),
    dict(n=4, chords="C F C G", loud=.44, lead="flute", under="lute tap", tune="E5:2 G5:1 E5:1 F5:2 C5:2 E5:1 D5:1 C5:1 A4:1 G4:4")])
# The Unders, near the top. On tiptoe, in D minor, with a candle.
UNDER = dict(bpm=98, meter=4, room="hall", seed=129, sections=[
    dict(n=4, chords="Dm Dm Bb A", loud=.42, under="walk", tune=None),
    dict(n=8, chords="Dm Dm Bb A Dm Gm A Dm", loud=.54, lead="dulcimer", under="walk tap",
         tune="D4:1 F4:.5 A4:.5 D5:1 C5:1 Bb4:1 A4:.5 G4:.5 F4:1 A4:1 Bb4:1 D5:.5 F5:.5 D5:1 Bb4:1 A4:3 R:1 | D5:1 A4:.5 F4:.5 D4:1 F4:1 G4:1 Bb4:.5 D5:.5 G5:2 E5:1 C#5:1 A4:1 C#5:1 D5:3 R:1"),
    dict(n=8, chords="F C Gm Dm Bb F A A", loud=.6, lead="flute", under="walk cello strings", second=("glock", -11, "R:4 R:2 C6:1 G5:1 R:4 R:2 A5:2 | R:4 R:2 A5:1 F5:1 R:4 C#6:2 E6:2"),
         tune="C5:3 A4:1 G4:2 E4:2 Bb4:3 G4:1 A4:4 | D5:2 F5:2 C5:3 A4:1 C#5:2 E5:2 A4:4"),
    dict(n=8, chords="Dm Dm Bb A Dm Gm A Dm", loud=.78, lead="reed+dulcimer", under="walk tap cello bass tabor", second=("horn", -8, "D4:4 D4:4 F4:4 E4:4 | D4:4 Bb3:4 C#4:4 D4:4"),
         tune="D4:1 F4:.5 A4:.5 D5:1 C5:1 Bb4:1 A4:.5 G4:.5 F4:1 A4:1 Bb4:1 D5:.5 F5:.5 D5:1 Bb4:1 A4:3 R:1 | D5:1 A4:.5 F4:.5 D4:1 F4:1 G4:1 Bb4:.5 D5:.5 G5:2 E5:1 C#5:1 A4:1 C#5:1 D5:3 R:1"),
    dict(n=4, chords="Gm Dm A Dm", loud=.42, lead="reed", under="walk", tune="Bb4:2 G4:2 A4:2 F4:2 E4:2 C#4:2 D4:4")])
# Further down. The candle has gone out, and something is keeping time.
DEEP = dict(bpm=78, meter=4, room="hall", seed=133, sections=[
    dict(n=4, chords="Cm Ab Fm G", loud=.42, under="drone bigdrum", tune=None),
    dict(n=8, chords="Cm Ab Fm G Cm Eb Fm G", loud=.54, lead="horn", under="drone cello bigdrum",
         tune="C4:3 Eb4:1 G4:2 Eb4:2 Ab4:3 F4:1 G4:4 | C5:2 G4:2 Bb4:3 G4:1 Ab4:2 F4:2 D4:4"),
    dict(n=8, chords="Ab Eb Fm Cm Ab Bb G G", loud=.64, lead="strings", under="cello bass tap harp", second=("glock", -11, "R:2 C6:2 R:2 G5:2 R:2 Ab5:2 R:2 Eb5:2 | R:2 C6:2 R:2 D6:2 R:4 B5:4"),
         tune="Eb4:2 C4:1 Ab3:1 Bb3:2 Eb4:2 F4:3 Ab4:1 G4:4 | C5:2 Eb5:2 D5:2 Bb4:2 B4:3 D5:1 G4:4"),
    dict(n=8, chords="Cm Ab Fm G Cm Eb Fm Cm", loud=.88, lead="horn+strings", under="cello bass tabor bigdrum tap", second=("fiddle", -6, "Eb5:4 C5:4 Ab4:4 B4:4 | G5:4 Eb5:4 C5:4 C5:4"),
         tune="C4:3 Eb4:1 G4:2 Eb4:2 Ab4:3 F4:1 G4:4 | C5:2 G4:2 Bb4:3 G4:1 Ab4:2 D4:2 C4:4"),
    dict(n=4, chords="Ab Fm G Cm", loud=.42, lead="reed", under="drone", tune="C5:3 Ab4:1 F4:2 Ab4:2 G4:3 D4:1 C4:4")])
PIECES = {"laurels": LAURELS, "trades": TRADES, "under": UNDER, "under_deep": DEEP}
