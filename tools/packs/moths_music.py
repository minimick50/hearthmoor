"""The Moth Market. A waltz in D minor, at ten past two in the morning, by people who would rather that you had not seen them."""
A = "A4:2 D5:1 F5:2 E5:1 D5:2 Bb4:1 A4:3 | F5:2 G5:1 F5:2 D5:1 Bb4:1 D5:1 G5:1 E5:3 | A4:2 D5:1 F5:2 E5:1 G5:2 D5:1 C#5:3 | D5:1 F5:1 Bb5:1 A5:2 C#5:1 D5:3 D5:2 R:1"
B = "C5:2 F5:1 E5:2 G5:1 F5:1 E5:1 D5:1 C#5:3 | D5:2 F5:1 C5:2 A4:1 Bb4:1 D5:1 G5:1 E5:3 | A5:2 F5:1 G5:2 E5:1 F5:1 D5:1 F5:1 E5:3 | D5:1 F5:1 D5:1 C#5:1 E5:1 A4:1 D5:3 D5:2 R:1"
CA = "Dm Dm Gm A Dm Bb Gm A Dm Dm Gm A Bb A Dm Dm"; CB = "F C Dm A Bb F Gm A F C Dm A Bb A Dm Dm"
MOTHS = dict(bpm=100, meter=3, room="outdoors", seed=223, sections=[
    dict(n=4, chords="Dm Gm A Dm", loud=.42, under="harp tap", tune=None),
    dict(n=16, chords=CA, loud=.56, lead="dulcimer", under="harp bass tap", tune=A),
    dict(n=16, chords=CB, loud=.62, lead="reed", under="lute cello bass", tune=B, second=("glock", -10, "R:3 R:1 G5:1 C6:1 R:3 R:1 C#6:1 E6:1 | R:3 R:1 C6:1 F6:1 R:3 R:1 A5:1 C#6:1 | R:3 R:1 C6:1 E6:1 R:3 R:1 C#6:1 A5:1 | R:3 R:1 E6:1 C#6:1 R:1 F6:1 D6:1 A5:3")),
    dict(n=16, chords=CA, loud=.84, lead="fiddle+glock", under="harp strings cello bass tabor tap shaker", tune=A, second=("horn", -8, "D4:3 D4:3 G4:3 E4:3 | D4:3 D4:3 G4:3 E4:3 | D4:3 D4:3 G4:3 E4:3 | F4:3 E4:3 D4:3 D4:3")),
    dict(n=4, chords="Bb A Dm Dm", loud=.42, lead="glock", under="harp", tune="D6:1 F6:1 D6:1 C#6:2 A5:1 D6:3 D6:3")])
PIECES = {"moths": MOTHS}
