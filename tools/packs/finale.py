"""Models for the Forfeit: things that have been repossessed, the building that they were taken to, and what it keeps inside."""
import math

def props(P, g):
    dye, shade = g["dye"], g["shade"]
    WD, DW, ST, IR = g["WOOD"], g["DWOOD"], g["STONE"], g["IRON"]
    ASH = dye("#7d7b82", "ashlar"); ASHD = dye("#5d5b63", "ashlar"); RIB = dye("#94929a", "ashlar"); SL = dye("#34363f", "slate"); BLK = dye("#2b2320", "grain"); PAN = dye("#5a3a28", "grain"); PAND = dye("#43291c", "grain")
    GOLD = dye("#c8a13b", "metal"); PAPER = "#efe6cc"; RED = "#a8322a"; COAL = "#1c1a1e"; PIT = "#15161c"
    def lit(m, x, y, z, w, h): m.box((x, y, z), (w, .06, h), "#ffd27a", mat="glow", lit=True)
    def ticket(m, x, y, z, a=0, s=1.0, tilt=0):
        m.box((x, y, z), (.30*s, .02, .20*s), PAPER, (0, tilt, a), lit=True); m.box((x, y-.013, z+.02*s), (.20*s, .004, .03*s), RED, (0, tilt, a), lit=True); m.box((x, y-.013, z-.05*s), (.22*s, .004, .012*s), "#4a4038", (0, tilt, a), lit=True)
    P["finale_ticket"] = lambda m: (m.cyl((0, .1, .82), .008, .008, .3, "#c8b484", 3), ticket(m, 0, 0, .7, 6, 1.5, 7))

    def counting_house(m):
        # 16 wide, 10 deep. The front looks at -y.
        m.cut = 0; m.box((0, 0, .35), (16.0, 10.0, .7), ASHD); m.box((0, 0, 3.6), (15.4, 9.4, 5.9), ASH); m.box((0, 0, 6.6), (15.9, 9.9, .3), RIB); m.box((0, 0, 3.5), (15.6, 9.6, .16), RIB)
        for x in (-7.7, -3.1, 3.1, 7.7): m.box((x, -4.75, 3.6), (.5, .25, 5.9), RIB)
        for s in (-1, 1):
            m.box((s*7.75, 0, 3.6), (.2, .5, 5.9), RIB)
        n = 0
        for z in (2.0, 4.9):
            for x in (-6.6, -5.4, -4.2, -2.0, 2.0, 4.2, 5.4, 6.6):
                n += 1; m.box((x, -4.72, z), (.78, .1, 1.5), PIT, lit=True); m.box((x, -4.80, z+.85), (1.0, .16, .16), RIB); m.box((x, -4.80, z-.82), (1.0, .2, .12), RIB)
                if z > 4 and x == 5.4: lit(m, x, -4.79, z, .70, 1.40)
                [m.box((x+k*.2, -4.84, z), (.045, .05, 1.5), IR) for k in (-1, 0, 1)]; m.box((x, -4.84, z), (.78, .05, .05), IR)
            for s in (-1, 1):
                for y in (-3.2, -1.6, 0, 1.6, 3.2): m.box((s*7.72, y, z), (.1, .78, 1.5), PIT, lit=True); m.box((s*7.80, y, z+.85), (.16, 1.0, .16), RIB)
        # the roof, with chimneys that do not smoke
        m.box((0, 0, 7.5), (15.4, 9.4, 1.6), SL, top=.80, topy=.62); [m.box((x, y, 8.6), (.9, .7, 1.7), ASHD) for x in (-5.8, 5.8) for y in (-1.3, 1.3)]; [m.box((x, y, 9.5), (1.1, .9, .16), RIB) for x in (-5.8, 5.8) for y in (-1.3, 1.3)]
        # the way in: steps, two columns and a very heavy stone
        [m.box((0, -5.0-.32*(3-i), .12+.2*i), (3.6-.2*i, 1.0, .24), RIB) for i in range(4)]
        [m.lathe([(.36, .7), (.30, .86), (.26, 1.0), (.23, 3.3), (.32, 3.45), (.34, 3.6)], RIB, 12, (x, -5.35, 0)) for x in (-1.45, 1.45)]; m.box((0, -5.25, 3.78), (3.9, 1.2, .36), RIB); m.poly([(-2.0, 0), (2.0, 0), (0, .9)], 1.1, ASH, pos=(0, -5.25, 3.96)); m.ring((0, -5.83, 4.30), .22, .05, GOLD, 12, 4, (90, 0, 0))
        m.box((0, -4.74, 1.95), (1.7, .12, 2.5), BLK); m.box((0, -4.82, 1.95), (.05, .05, 2.5), COAL); [m.ball((x, -4.84, 1.9), .07, GOLD) for x in (-.16, .16)]; ticket(m, .55, -4.84, 2.4, 0, 1.3, 5)
        # the tower
        m.box((0, .6, 9.6), (3.8, 3.8, 5.0), ASH, top=.94); m.box((0, .6, 12.15), (4.1, 4.1, .3), RIB); m.box((0, .6, 7.4), (4.1, 4.1, .3), RIB); [m.box((s*1.75, -1.2, 9.7), (.35, .3, 4.8), RIB) for s in (-1, 1)]
        m.cyl((0, -1.33, 10.7), 1.18, 1.18, .14, RIB, 20, (90, 0, 0)); m.cyl((0, -1.41, 10.7), 1.0, 1.0, .06, "#e8e2cc", 20, (90, 0, 0), lit=True)
        for i in range(12): a = i*math.pi/6; m.box((math.sin(a)*.84, -1.455, 10.7+math.cos(a)*.84), (.05, .02, .16), COAL, (0, math.degrees(a), 0), lit=True)
        m.box((-.04, -1.47, 11.02), (.07, .02, .66), COAL, (0, -7, 0), lit=True); m.box((-.02, -1.47, 10.92), (.10, .02, .44), COAL, (0, -2, 0), lit=True)
        [m.box((x, -1.32, 8.6), (.5, .1, 1.1), PIT, lit=True) for x in (-.6, .6)]
        m.cyl((0, .6, 12.3), 2.75, .12, 3.4, SL, 4, base=True); m.cyl((0, .6, 15.6), .05, .02, 1.2, IR, 5, base=True); m.box((.32, .6, 16.4), (.7, .04, .34), IR); m.ball((0, .6, 15.75), .16, GOLD)
    P["counting_house"] = counting_house

    def railing(m): m.box((0, 0, .14), (1, .3, .28), ASHD); [m.cyl((-.4+.2*i, 0, .28), .022, .022, 1.15, IR, 5, base=True) for i in range(5)]; [m.cyl((-.4+.2*i, 0, 1.42), .045, 0, .16, IR, 4, base=True) for i in range(5)]; [m.box((0, 0, z), (1, .035, .05), IR) for z in (.42, 1.28)]
    P["railing"] = railing
    def yard_gate(m): [m.cyl((-.9+.2*i, 0, .1), .022, .022, 1.3, IR, 5, base=True) for i in range(10)]; [m.box((0, 0, z), (2, .035, .05), IR) for z in (.2, .75, 1.35)]; [m.ring((-.12+.08*i, -.05, .85-.03*(i % 2)), .055, .016, "#8a8c90", 7, 4, (90*(i % 2), 0, 0)) for i in range(4)]; m.box((.02, -.09, .70), (.16, .06, .18), GOLD); ticket(m, .5, -.06, 1.05, 0, 1.3, -5)
    P["yard_gate"] = yard_gate
    def gate_post(m): m.box((0, 0, .2), (.72, .72, .4), ASHD); m.box((0, 0, 1.1), (.56, .56, 1.5), ASH); m.box((0, 0, 1.93), (.74, .74, .16), RIB); m.ball((0, 0, 2.22), .24, RIB, sub=2)
    P["gate_post"] = gate_post
    def boundary_stone(m): m.box((0, 0, .06), (.9, .7, .12), "#6b5a3a"); m.box((0, 0, .72), (.62, .34, 1.25), ST, top=.86); m.cyl((0, 0, 1.34), .27, .27, .30, ST, 10, (90, 0, 0)); m.box((0, -.17, .98), (.34, .03, .07), "#4a4742"); m.box((0, -.17, .83), (.07, .03, .30), "#4a4742"); m.ball((-.3, .05, .16), .2, "#5c7a3a", (1, 1, .5), 1, .1)
    P["boundary_stone"] = boundary_stone
    def refuge_stone(m): m.cyl((0, 0, 0), .8, .74, .14, ST, 12, base=True); m.cyl((0, 0, .14), .34, .22, 1.7, ST, 6, base=True); m.ring((0, 0, 1.35), .33, .05, "#bfe8c8", 12, 4, mat="glow"); m.cyl((0, 0, 1.84), .24, 0, .3, ST, 6, base=True)
    P["refuge_stone"] = refuge_stone
    def lot_sign(m): m.cyl((0, 0, 0), .035, .03, 1.1, DW, 5, base=True); m.box((0, -.04, .98), (.72, .04, .46), PAPER, (0, 3, 0), lit=True); m.box((0, -.065, 1.10), (.50, .01, .07), RED, (0, 3, 0), lit=True); [m.box((0, -.065, 1.0-.07*i), (.54-.1*i, .01, .025), "#4a4038", (0, 3, 0), lit=True) for i in range(3)]; m.box((0, -.03, 1.23), (.78, .07, .05), DW, (0, 3, 0))
    P["lot_sign"] = lot_sign
    def lockers(m):
        m.box((0, 0, .95), (1.9, .55, 1.9), IR)
        for i in range(4):
            for j in range(3): x = -.69+.46*i; z = .36+.58*j; m.box((x, -.29, z), (.41, .05, .52), shade(IR, 1.15+.1*((i+j) % 2))); m.ball((x+.12, -.33, z), .035, GOLD); ticket(m, x-.05, -.325, z+.12, 0, .5, (i*5+j*3) % 9-4)
        m.box((0, 0, 1.93), (2.0, .62, .08), shade(IR, .8))
    P["lockers"] = lockers
    def podium(m): m.box((0, 0, .15), (2.8, 1.8, .3), WD); m.box((0, -.75, .15), (2.9, .1, .34), DW); m.box((0, -.2, .8), (.8, .55, 1.0), PAN, top=.9); m.box((0, -.22, 1.34), (.95, .7, .08), DW, (14, 0, 0)); m.box((.22, -.25, 1.45), (.10, .10, .22), WD, (90, 0, 30)); m.cyl((.18, -.40, 1.40), .014, .014, .34, WD, 5, (80, 0, 30)); ticket(m, 0, -.49, .85, 0, 1.4, -4)
    P["podium"] = podium
    def bridge_stump(m):
        m.box((0, .5, .45), (3.2, 1.2, 1.3), ST); m.poly([(-.6, 0), (.5, 0), (.2, .5), (-.6, .9)], 3.2, ST, "y", (0, .3, .9), (0, 0, 90)); [m.box((s*1.5, .5, 1.35), (.24, 1.2, .55), g["DSTONE"]) for s in (-1, 1)]; [m.ball((x, -.45, .1), .2, ST, (1, 1, .7), 1, .15) for x in (-1.1, -.3, .8)]; ticket(m, 1.0, -.12, 1.0, 0, 1.8, 6)
    P["bridge_stump"] = bridge_stump
    def coach(m):
        BODY = dye("#2f3a2c", "planks"); TR = GOLD
        for x in (-.72, .72):
            for y, r in ((-.85, .38), (.75, .46)):
                m.ring((x, y, r), r-.04, .04, DW, 14, 4, (0, 90, 0)); m.cyl((x, y, r), .08, .08, .12, IR, 7, (0, 90, 0)); [m.box((x, y+math.cos(a)*r*.45, r+math.sin(a)*r*.45), (.035, .035, r*.85), WD, (math.degrees(a)-90, 0, 0)) for a in [k*math.pi/4 for k in range(8)]]
        m.box((0, .1, .62), (1.1, 2.0, .12), DW); m.box((0, .25, 1.12), (1.2, 1.5, .95), BODY, top=1.06); m.box((0, .25, 1.66), (1.4, 1.75, .12), dye("#1f261d", "planks")); m.box((0, .25, .72), (1.24, 1.54, .06), TR); m.box((0, .25, 1.58), (1.30, 1.60, .05), TR)
        for s in (-1, 1): m.box((s*.625, .25, 1.28), (.03, .7, .42), "#ffcf80", mat="glow", lit=True); m.box((s*.64, .25, 1.28), (.03, .05, .42), TR); m.box((s*.64, .25, 1.28), (.03, .7, .04), TR); m.box((s*.67, -.62, 1.35), (.14, .14, .22), "#ffcf80", mat="glow", lit=True)
        m.box((0, -.78, 1.0), (1.0, .4, .1), WD); m.box((0, -.60, 1.22), (1.0, .08, .40), WD); m.box((0, -1.06, .72), (.9, .36, .05), DW, (28, 0, 0)); [m.box((x, .3, 1.85), (.42, .5, .26), c, (0, 0, a)) for x, c, a in ((-.3, "#6a3a2a", 6), (.32, "#7a6a3a", -8))]; m.box((0, .95, 1.86), (.7, .3, .22), "#4a3a5a", (0, 0, 3)); [m.box((s*.3, -1.45, .55), (.05, 1.3, .05), DW) for s in (-1, 1)]
    P["coach"] = coach
    def plinth(m): m.box((0, 0, .12), (.98, .98, .24), g["DSTONE"]); m.box((0, 0, .48), (.76, .76, .5), ST, top=.94); m.box((0, 0, .78), (.88, .88, .12), ST); m.box((0, -.385, .5), (.46, .03, .24), GOLD)
    P["plinth"] = plinth
    import nature
    def black_tree(m):
        nature.leafy(m, "#43364f", "#2c2628", 1.3, [(.02, .02, 2.05, .74, 1.0), (.54, .16, 1.66, .5, .9), (-.46, -.26, 1.70, .52, 1.08), (-.06, .52, 1.56, .45, .86)], .19, .10)
        for i in range(13): a = i*2.4; r = .62+.1*(i % 3); z = 1.42+.075*i; m.ball((math.cos(a)*r, math.sin(a)*r, z), .105, "#15111b", sub=1); m.ball((math.cos(a)*(r+.05), math.sin(a)*(r+.05), z+.05), .03, "#b9a8e0", sub=1, lit=True)
    P["black_tree"] = black_tree
    def new_grass(m):
        m.ao = 0; m.smooth = 0; m.grad = (.85, 1.1)
        for i in range(34): a = i*2.4; r = .08+.085*i**.55; nature.blade(m, math.cos(a)*r, math.sin(a)*r, m.rng.uniform(.16, .34), .032, i*2.4, m.rng.uniform(.05, .16), ("#6fae3c", "#7fbc46", "#5f9a36")[i % 3])
    P["new_grass"] = new_grass
    P["new_tree"] = lambda m: nature.leafy(m, "#7ab440", "#6b4a2b", .95, [(.0, .0, 1.34, .46, 1.0), (.26, .10, 1.12, .32, .94), (-.24, -.12, 1.14, .32, 1.06)], .09, .05)
    def barricade(m):
        m.box((-.5, 0, .5), (1.1, .5, .95), g["shade"](WD, .9), (0, 0, 8)); m.box((.6, .1, .34), (.9, .7, .66), DW, (0, 0, -10)); m.box((.1, -.1, 1.05), (2.1, .12, .2), WD, (0, 12, 4)); m.box((.1, -.2, .7), (2.1, .1, .18), WD, (0, -14, 0)); m.lathe([(.22, 0), (.3, .3), (.22, .7)], WD, 9, (.62, .05, .68)); [m.cyl((x, -.45, .1), .035, 0, 1.0, DW, 5, (50, 0, a), base=True) for x, a in ((-.7, 10), (0, -4), (.7, -12))]
    P["barricade"] = barricade
    def birthday_slice(m):
        y = .42      # so that it stands on the end of the bench, not next to it
        m.cyl((0, y, .47), .26, .22, .03, "#e8e4da", 12); m.poly([(-.14, 0), (.16, 0), (.16, .15), (-.14, .15)], .16, "#d9a85a", pos=(0, y, .49)); m.box((.01, y, .655), (.31, .17, .035), "#f6efe4"); m.box((.01, y, .565), (.305, .165, .02), "#c23b4e"); m.cyl((.03, y, .67), .012, .012, .14, "#d86a7a", 5, base=True); m.ball((.03, y, .84), .022, "#ffc860", (1, 1, 1.6), mat="glow")
    P["birthday_slice"] = birthday_slice

    # ------------------------------------------------------------ inside
    def hall_wall(m): m.box((0, 0, .5), (1, .16, 1.0), PAN); m.box((0, -.07, .52), (.72, .06, .66), PAND); m.box((0, 0, 1.03), (1, .22, .07), PAND); m.box((0, 0, 1.75), (1, .12, 1.4), dye("#4c5a50", "plaster")); m.box((0, 0, 2.44), (1, .22, .1), PAND); m.box((0, 0, .06), (1, .22, .12), PAND)
    P["hall_wall"] = hall_wall
    def hall_wall_low(m): m.box((0, 0, .32), (1, .16, .64), PAN); m.box((0, 0, .67), (1, .24, .08), PAND); m.box((0, 0, .06), (1, .22, .12), PAND)
    P["hall_wall_low"] = hall_wall_low
    def hall_post(m): m.box((0, 0, 1.25), (.3, .3, 2.5), PAND); m.box((0, 0, 2.54), (.4, .4, .1), PAN); m.box((0, 0, .1), (.4, .4, .2), PAN)
    P["hall_post"] = hall_post
    def hall_gate(m): [m.box((x, 0, 1.2), (.94, .10, 2.3), BLK) for x in (-.48, .48)]; [m.box((x, -.06, z), (.66, .03, .78), shade(BLK, 1.5)) for x in (-.48, .48) for z in (.7, 1.75)]; [m.ball((x, -.1, 1.2), .06, GOLD) for x in (-.12, .12)]; m.box((0, 0, 2.42), (2.1, .2, .18), PAND); ticket(m, .48, -.09, 1.75, 0, 1.2, 4)
    P["hall_gate"] = hall_gate
    def tally_rack(m):
        m.box((0, .12, 1.1), (1.9, .12, 2.2), PAND); [m.box((x, 0, 1.1), (.08, .42, 2.2), PAN) for x in (-.93, .93)]; [m.box((0, 0, z), (1.9, .42, .06), PAN) for z in (.06, .60, 1.14, 1.68, 2.2)]
        r = m.rng
        for z in (.09, .63, 1.17, 1.71):
            for i in range(13): m.box((-.82+.137*i, -.02+r.uniform(-.05, .05), z+.2), (.07, .06, .34+r.uniform(0, .08)), shade("#8a6a42", r.uniform(.6, 1.2)), (0, r.uniform(-6, 6), 0))
    P["tally_rack"] = tally_rack
    def great_grate(m):
        m.box((0, .28, 1.1), (2.0, .5, 2.2), ASHD); m.box((0, .02, .75), (1.3, .3, 1.3), COAL, lit=True); [m.box((x, -.05, .95), (.35, .5, 1.9), ASH) for x in (-.82, .82)]; m.box((0, -.06, 1.98), (2.3, .66, .2), RIB); [m.cyl((-.5+.2*i, -.32, .1), .025, .025, .42, IR, 5, base=True) for i in range(6)]; m.box((0, -.32, .5), (1.2, .05, .05), IR); m.box((0, -.2, .1), (1.2, .3, .1), IR)
        [m.ball((x, -.17, z), r, c, (1, .5, 1.5), 1, .1, mat="glow", lit=True) for x, z, r, c in ((-.28, .42, .2, "#ff7a1e"), (.05, .52, .26, "#ff9a2a"), (.32, .4, .18, "#ff7a1e"), (.04, .42, .15, "#ffe08a"))]
    P["great_grate"] = great_grate
    def tally_desk(m):
        m.box((0, 0, .45), (2.9, 1.1, .8), PAN); [m.box((x, -.56, .45), (.8, .05, .6), PAND) for x in (-.95, 0, .95)]; m.box((0, 0, .90), (3.2, 1.35, .1), PAND); m.box((0, -.05, .955), (2.4, .9, .02), dye("#2f4a3a", "cloth")); m.box((.1, -.1, 1.0), (.7, .5, .08), PAPER, (0, 0, 4)); m.box((-1.1, .1, 1.1), (.5, .36, .3), "#5a2a2a", (0, 0, 8)); m.box((-1.08, .1, 1.3), (.46, .34, .12), "#2a3a5a", (0, 0, -5)); m.cyl((.85, .15, .96), .1, .07, .14, COAL, 9, base=True); m.cyl((.87, .13, 1.08), .012, .004, .5, "#f4f0e6", 4, (12, 18, 0), base=True); m.lathe([(.12, .96), (.05, 1.02), (.04, 1.2), (.17, 1.38), (.02, 1.4)], GOLD, 9, (1.25, .1, 0)); m.ball((1.25, .1, 1.45), .07, "#ffd890", mat="glow")
    P["tally_desk"] = tally_desk
    def clerk_desk(m): [m.box((x, y, .5), (.08, .08, 1.0), DW) for x in (-.42, .42) for y in (-.28, .28)]; m.box((0, 0, 1.04), (.98, .72, .08), WD, (12, 0, 0)); m.box((0, -.03, 1.12), (.62, .42, .05), PAPER, (12, 0, 0)); m.box((0, -.03, 1.15), (.02, .42, .03), "#8a7a5a", (12, 0, 0)); m.box((0, .33, 1.18), (.98, .06, .14), DW); m.cyl((.36, .26, 1.12), .05, .04, .1, COAL, 7, base=True)
    P["clerk_desk"] = clerk_desk
    def ledger_stack(m):
        for i in range(7): m.box((m.rng.uniform(-.06, .06), m.rng.uniform(-.05, .05), .09+.155*i), (.62, .46, .14), ["#5a2a2a", "#2a3a5a", "#3a4a2a", "#4a3a26"][i % 4], (0, 0, m.rng.uniform(-14, 14))); m.box((m.rng.uniform(-.03, .03)+.02, -.02, .09+.155*i), (.60, .45, .10), PAPER, (0, 0, m.rng.uniform(-5, 5)))
    P["ledger_stack"] = ledger_stack
    def number_post(m): m.cyl((0, 0, 0), .26, .2, .1, IR, 9, base=True); m.cyl((0, 0, .1), .05, .05, 1.0, IR, 6, base=True); m.box((0, 0, 1.25), (.5, .3, .42), dye("#7a2a26", "metal")); m.box((0, -.16, 1.2), (.26, .03, .06), COAL); m.box((.03, -.2, 1.12), (.16, .02, .2), PAPER, (18, 0, 0), lit=True); m.ball((0, 0, 1.5), .07, GOLD)
    P["number_post"] = number_post
    def long_table(m):
        CL = dye("#efeadb", "cloth"); m.box((0, 0, .42), (9.6, 1.0, .74), shade(CL, .86), top=1.03); m.box((0, 0, .82), (10.0, 1.5, .06), CL)
        for i in range(7):
            x = -4.2+1.4*i
            m.cyl((x, -.45, .86), .24, .22, .03, "#d8d4ca", 12); m.cyl((x+.36, -.42, .86), .05, .07, .2, "#9fb8c0", 7, base=True); m.box((x-.32, -.45, .86), (.03, .24, .02), IR)
            if i % 2 == 0: m.lathe([(.16, .86), (.05, .92), (.045, 1.12), (.09, 1.16)], GOLD, 8, (x+.65, .1, 0)); m.cyl((x+.65, .1, 1.16), .04, .035, .3, "#f0e8d0", 7, base=True); m.ball((x+.65, .1, 1.52), .05, "#ffc860", (1, 1, 1.8), mat="glow")
            else: m.lathe([(.3, .87), (.34, .95), (.2, 1.02), (.03, 1.2)], dye("#b8bcc4", "metal"), 11, (x, .15, 0)); m.ball((x, .15, 1.22), .05, GOLD)
    P["long_table"] = long_table
    def named_chair(m): P["chair"](m); m.box((0, -.02, 1.02), (.34, .02, .10), GOLD)
    P["named_chair"] = named_chair
    def lit_window(m): m.box((0, .02, 1.62), (1.7, .06, 1.5), PAND); m.box((0, -.02, 1.62), (1.46, .03, 1.28), "#2a3354", lit=True); m.ball((.36, -.03, 1.98), .15, "#f4eed0", (1, .15, 1), 2, mat="glow", lit=True); [m.box((x, -.045, 1.62), (.05, .03, 1.28), PAN) for x in (-.36, 0, .36)]; [m.box((0, -.045, z), (1.46, .03, .05), PAN) for z in (1.42, 1.9)]; [m.box((s*.92, -.05, 1.55), (.30, .10, 1.75), dye("#6a1f2a", "cloth")) for s in (-1, 1)]; m.box((0, -.06, 2.44), (2.3, .14, .16), dye("#6a1f2a", "cloth")); m.box((0, -.10, .92), (1.8, .22, .06), PAN); m.box((-.45, -.12, 1.0), (.16, .12, .12), GOLD); m.ball((-.45, -.12, 1.16), .08, "#ffd890", (1, 1, 1.3), mat="glow")
    P["lit_window"] = lit_window
    def hat_stand(m): m.cyl((0, 0, 0), .24, .06, .1, DW, 8, base=True); m.cyl((0, 0, .1), .03, .025, 1.7, DW, 6, base=True); [m.cyl((0, 0, 1.55), .02, .015, .32, DW, 5, (60, 0, a), base=True) for a in (0, 90, 180, 270)]; m.cyl((0, .25, 1.72), .16, .15, .26, COAL, 10, base=True); m.cyl((0, .25, 1.71), .27, .27, .025, COAL, 12, base=True); m.cyl((.26, 0, 1.70), .15, .06, .13, "#5a4a3a", 9, base=True)
    P["hat_stand"] = hat_stand
    def big_scales(m): m.cyl((0, 0, 0), .5, .3, .2, GOLD, 10, base=True); m.cyl((0, 0, .2), .07, .05, 2.0, GOLD, 8, base=True); m.box((0, 0, 2.15), (2.0, .07, .1), GOLD, (0, 9, 0)); [(m.cyl((x, 0, z), .42, .3, .1, GOLD, 12, base=True), [m.cyl((x+.3*math.cos(a), .3*math.sin(a), z+.05), .008, .008, .85, IR, 3, base=True) for a in (0, 2.1, 4.2)]) for x, z in ((-.98, 1.42), (.98, 1.12))]; [m.box((.98, 0, 1.26+.09*i), (.3, .24, .08), "#5a2a2a", (0, 0, 20*i)) for i in range(3)]; m.ball((-.98, 0, 1.56), .05, "#f0e8d0")
    P["big_scales"] = big_scales

def items(F, g):
    shade = g["shade"]; dye = g["dye"]; LONG = g["LONG"]; WD = g["WD"]
    def bag(m, c, d): m.box((0, 0, -.06), (.74, .30, .42), c, top=.86); m.box((0, 0, .17), (.66, .16, .07), "#5a4028"); m.ring((0, 0, .22), .15, .024, "#5a4028", 10, 4, (90, 0, 0), .5); [m.box((-.24+.16*i, -.155, -.12+.14*(i % 2)), (.10, .02, .10), d, (0, 45, 0)) for i in range(4)]; m.ball((0, -.09, .17), .035, "#c9a23a"); [m.box((s*.33, 0, -.22), (.10, .32, .10), "#5a4028") for s in (-1, 1)]
    F["bag"] = (bag, (72, 0, 24))
    def crossbow(m, c, d):
        # the stock runs along x, as a bow's grip does in the hand
        m.box((.16, 0, 0), (.92, .07, .08), c); m.box((-.32, 0, -.05), (.24, .08, .16), c); n = 8; pts = [(.52-.20*(t*t), t*.46) for t in [-1+2*i/n for i in range(n+1)]]
        for a, b in zip(pts, pts[1:]): dx, dz = b[0]-a[0], b[1]-a[1]; m.box(((a[0]+b[0])/2, 0, (a[1]+b[1])/2), (.055, .05, math.hypot(dx, dz)*1.1), shade(c, 1.6), (0, math.degrees(math.atan2(dx, dz)), 0))
        [m.box((.18, 0, s*.23), (.012, .012, .50), "#efe8d0", (0, s*-16, 0)) for s in (-1, 1)]; m.box((.12, -.05, 0), (.10, .05, .05), "#c9a23a"); m.cyl((.34, -.045, 0), .015, .015, .5, "#b58a55", 4, (0, 90, 0)); m.cyl((.59, -.045, 0), .03, 0, .1, "#c3c8cc", 4, (0, 90, 0), base=True)
    F["crossbow"] = (crossbow, LONG)
    def bigquill(m, c, d):
        m.cyl((0, 0, -.35), .012, .035, .62, "#e8dcc0", 6, base=True); m.cyl((0, 0, -.42), .001, .014, .09, "#15131a", 5, base=True); m.box((0, 0, .75), (.03, .03, 1.0), "#e8dcc0", (0, 4, 0))
        for i in range(9): z = .30+.11*i; w = .23*math.sin(math.pi*(i+1.4)/10.6); [m.poly([(0, 0), (s*w, .13), (s*w*.86, .22), (0, .12)][::s], .014, c if i < 7 else d, pos=(.03*i*.3, 0, z)) for s in (-1, 1)]
    F["bigquill"] = (bigquill, LONG)
    def crate_box(m, c, d): m.box((0, 0, 0), (.62, .5, .44), c); [m.box((x, 0, 0), (.06, .53, .47), shade(c, .65)) for x in (-.29, .29)]; [m.box((0, 0, z), (.64, .53, .05), shade(c, .65)) for z in (-.2, .2)]; m.box((.05, -.265, .02), (.26, .02, .18), d, (0, 6, 0)); m.box((.05, -.278, .05), (.17, .006, .03), "#a8322a", (0, 6, 0))
    F["crate_box"] = (crate_box, (62, 0, 28))
    def sticks(m, c, d): [m.box((x, .02*k, 0), (.09, .06, .86), shade(c, .75+.1*k), (0, a, 0)) for k, (x, a) in enumerate(((-.14, -9), (-.07, -3), (0, 2), (.08, 6), (.02, 14), (.13, -5)))]; [m.box((-.05+.05*(i % 2), -.05, -.3+.13*i), (.10, .02, .02), "#3a2618") for i in range(6)]; m.ring((0, .03, -.02), .20, .028, d, 10, 4, scale=(1, .55, 1))
    F["sticks"] = (sticks, LONG)
    def cushion(m, c, d): m.box((0, 0, 0), (.62, .52, .16), c, top=.86); m.box((0, 0, .11), (.52, .44, .10), c, top=.7); m.ball((0, 0, .16), .04, d); [m.ball((x*.30, y*.25, .02), .05, d) for x in (-1, 1) for y in (-1, 1)]
    F["cushion"] = (cushion, (50, 0, 28))
    def slice_(m, c, d): m.poly([(-.3, -.16), (.3, -.16), (.3, .12), (-.3, .12)], .26, c); m.box((0, 0, .15), (.62, .28, .07), d); m.box((0, 0, -.02), (.61, .27, .045), "#c23b4e"); m.cyl((.05, 0, .18), .02, .02, .2, "#d86a7a", 5, base=True); m.ball((.05, 0, .42), .035, "#ffb040", (1, 1, 1.5))
    F["slice"] = (slice_, (72, 0, 30))
    def slippers(m, c, d): [(m.ball((x*.16, -.06, 0), .13, c, (.9, 1.9, .55), 1), m.ball((x*.16, .10, .04), .09, "#1a1512", (.9, 1.1, .5), 1), m.ball((x*.16, -.22, .10), .06, d)) for x in (-1, 1)]
    F["slippers"] = (slippers, (52, 0, 30))

def chars(C, g):
    M, W, G, empty, eyes = g["M"], g["W"], g["G"], g["empty"], g["eyes"]
    WOODC = "#6e4a2c"; SEAT = W
    def chair(alive):
        def f():
            root = empty("root"); z = .46 if alive else .44
            m = M(); m.box((0, 0, 0), (.62, .60, .12), WOODC); m.box((0, -.02, .09), (.54, .50, .10), SEAT, top=.92, mat="body"); m.box((0, .27, .42), (.60, .10, .80), WOODC); m.box((0, .20, .44), (.46, .08, .60), SEAT, mat="body"); m.poly([(-.32, 0), (.32, 0), (.2, .16), (-.2, .16)], .1, WOODC, pos=(0, .27, .80))
            [m.box((x*.33, -.02, .28), (.08, .52, .07), WOODC) for x in (-1, 1)]; [m.box((x*.33, -.24, .14), (.07, .07, .26), WOODC) for x in (-1, 1)]; m.box((.12, .15, .62), (.22, .01, .15), "#efe6cc", (0, 6, 0)); m.box((.12, .143, .64), (.15, .006, .03), "#a8322a", (0, 6, 0))
            bo = m.obj("body", root, (0, 0, z))
            if alive:
                h = M(); eyes(h, .11, -.03, .20, .085, "#ffd84a"); eyes(h, .11, -.075, .20, .035, "#15110f"); [h.box((x*.12, -.04, .27), (.13, .04, .03), WOODC, (0, x*16, 0)) for x in (-1, 1)]; h.obj("head", bo, (0, .16, .36))
                j = M(); j.box((0, -.02, 0), (.48, .06, .05), "#3a1a1a"); [j.cyl((-.2+.1*i, -.05, .0), .035, 0, .13, "#efe8d8", 4, base=True) for i in range(5)]; [j.cyl((-.15+.1*i, -.04, .17), .035, 0, .12, "#efe8d8", 4, (180, 0, 0), base=True) for i in range(4)]; j.obj("jaw", bo, (0, -.29, -.03))
            for i, (x, y) in enumerate(((-1, -1), (1, -1), (-1, 1), (1, 1))): M().box((0, 0, -.18), (.075, .075, .38), WOODC, top=1.0).box((0, -.02, -.38), (.12, .15, .06), WOODC if not alive else "#4a3020").obj(f"leg{i}", root, (x*.25, y*.23, z-.04))
            return root
        return f
    C["tenant"] = chair(True); C["armchair"] = chair(False)
    def letter():
        root = empty("root"); m = M(); m.box((0, 0, 0), (.5, .07, .34), "#f4eedc"); m.poly([(-.25, .17), (.25, .17), (0, -.05)], .02, "#e2d8c0", pos=(0, -.045, 0)); m.ball((0, -.07, .01), .065, "#b02a22", (1, .5, 1)); bo = m.obj("body", root, (0, 0, 1.0))
        h = M(); eyes(h, .09, -.03, .05, .045, "#15110f"); [h.box((x*.09, -.035, .10), (.10, .02, .02), "#15110f", (0, x*20, 0)) for x in (-1, 1)]; h.obj("head", bo, (0, -.05, -.10))
        for s, x in (("L", 1), ("R", -1)): M().poly([(0, .08), (x*.5, .26), (x*.62, .10), (x*.44, -.06), (0, -.08)][::x], .014, "#f8f4e8", rot=(80, 0, 0)).poly([(x*.1, .02), (x*.46, .13), (x*.44, .09), (x*.1, -.02)][::x], .018, "#8a8478", rot=(80, 0, 0)).obj("wing"+s, bo, (x*.24, 0, .08))
        return root
    C["reminder"] = letter
