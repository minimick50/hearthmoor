"""The Roof: crags, larches, the Chimney, the lift, the mine, the attic and everybody who lives there."""
import sys, os, math
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from blender_lib import *
from blender_lib import dye
import nature
from nature import stoneball, tube, trunk, needles
WD = dye("#7d5a3a", "grain"); DW = dye("#553a26", "grain"); PL = dye("#8e6a45", "planks"); IR = dye("#54575d", "metal"); BR = dye("#b98a3a", "metal")
ROCK = dye("#77767f", "rock"); ROCK2 = dye("#62616b", "rock"); ASH = dye("#8f9099", "ashlar"); ASH2 = dye("#7b7c86", "ashlar"); SLATE = dye("#4d5563", "slate")
SNOW = dye("#eef5fa", "snow"); ICE = dye("#b9def0", "snow"); ICE2 = dye("#8fc4e2", "snow"); SOOT = dye("#2c2a2d", "rock"); RED = dye("#a83a34", "cloth"); CREAM = dye("#e6dcc0", "cloth"); HOAR = dye("#cfe6f2", "metal"); WINE = dye("#6a3348", "cloth")
FIRE = "#ffb040"; WARM = "#ffd27a"

def cap(m, x, y, z, r, f=.30): m.ball((x, y, z), r, SNOW, (1, 1, f), 2, .07, tex="snow", lit=True)
def ice(m, at, r, s=(1, 1, 1), col=ICE, cuts=7): stoneball(m, at, r, col, s, cuts, 2, rough=.03, tex="snow")
def icicle(m, x, y, z, l, r=.05): m.cyl((x, y, z), r, .004, l, ICE, 5, (180, 0, 0), base=True)

def props(P, g):
    def add(f): P[f.__name__] = f; return f
    # ---------------------------------------------------------------- the mountain
    @add
    def crag_low(m):
        m.smooth = 32; m.grad = (.72, 1.08); stoneball(m, (0, 0, .55), 1.05, ROCK, (1.1, .95, .95), 8); stoneball(m, (.85, -.35, .30), .58, ROCK2, (1, 1, .9), 6); stoneball(m, (-.80, .35, .22), .50, ROCK, (1, 1, .85), 6, 1)
        cap(m, -.04, .05, 1.42, .62); cap(m, .85, -.33, .78, .34)
    @add
    def crag_tall(m):
        m.smooth = 32; m.grad = (.70, 1.10); stoneball(m, (0, 0, 1.15), 1.0, ROCK, (1.0, .95, 1.75), 10); stoneball(m, (.70, -.25, .70), .72, ROCK2, (.9, 1, 1.5), 8); stoneball(m, (-.72, .25, .45), .66, ROCK, (1, 1, 1.15), 7); stoneball(m, (-.25, -.75, .25), .45, ROCK2, (1, 1, .9), 5, 1)
        cap(m, .02, .02, 2.72, .46); cap(m, .70, -.22, 1.68, .36); cap(m, -.72, .25, 1.10, .36)
    @add
    def crag_spire(m):
        m.smooth = 32; m.grad = (.66, 1.12); stoneball(m, (0, 0, 1.6), 1.45, ROCK, (1.05, 1.0, 1.7), 10); stoneball(m, (.15, .1, 4.0), .95, ROCK2, (1, .95, 2.0), 9); stoneball(m, (1.05, -.45, 1.0), .95, ROCK2, (.9, 1, 1.6), 8); stoneball(m, (-1.05, .30, .8), .95, ROCK, (1, .95, 1.35), 8); stoneball(m, (-.45, -1.0, .5), .70, ROCK, (1, 1, 1.1), 7)
        cap(m, .15, .10, 5.72, .42, .5); cap(m, -.62, .0, 3.72, .52); cap(m, 1.05, -.42, 2.36, .50); cap(m, -1.05, .30, 1.98, .55)
    @add
    def snow_drift(m): m.ao = .3; m.ball((0, 0, .02), .95, SNOW, (1.15, .85, .38), 2, .05, tex="snow"); m.ball((.55, .25, .02), .55, SNOW, (1, 1, .42), 2, .05, tex="snow")
    @add
    def larch(m):
        c = "#d99a34"; m.ao = .45; m.grad = (.80, 1.12); trunk(m, [(0, 0, 0), (.02, 0, .6), (.05, 0, 1.6), (.02, 0, 3.3)], [.19, .12, .09, .02], "#6a4a34", 7)
        for k in range(6): needles(m, .70+k*.46, .86-.125*k, .62-.03*k, shade(c, .86+.055*k), 8-(k > 3)*2)
    @add
    def cairn(m):
        m.smooth = 34; z = 0
        for r, h in ((.42, .26), (.34, .24), (.26, .20), (.18, .18), (.11, .15)): stoneball(m, (m.rng.uniform(-.03, .03), m.rng.uniform(-.03, .03), z+h/2), r, shade(ROCK, m.rng.uniform(.9, 1.1)), (1, 1, h/r*.62), 5, 1); z += h*.86
        cap(m, 0, 0, z+.03, .10, .5)
    @add
    def flag_line(m):
        for x in (-1.9, 1.9): m.cyl((x, 0, 0), .05, .04, 2.2, WD, 6, base=True)
        m.loft(tube([(-1.9, 0, 2.15), (-.9, 0, 1.86), (0, 0, 1.78), (.9, 0, 1.86), (1.9, 0, 2.15)], [.012]*5, 4), DW)
        for i, c in enumerate(("#c8523a", "#e0b84a", "#4a8a6a", "#4a6aa8", "#d8d0c0", "#c8523a", "#e0b84a")): x = -1.45+.48*i; z = 1.78+.10*x*x; dye(c, "cloth"); m.poly([(x-.13, z), (x+.13, z), (x+.11, z-.30), (x, z-.24), (x-.11, z-.30)][::-1], .015, c)
    @add
    def step_slab(m): m.box((0, 0, .02), (2.9, .52, .20), ASH); m.box((0, .02, .125), (2.7, .40, .012), shade(ASH, 1.12)); cap(m, -1.38, .05, .12, .16); cap(m, 1.36, -.05, .12, .19)
    @add
    def icicle_row(m): [icicle(m, -.45+.15*i, 0, 2.3, .25+.35*((i*7) % 4)/3, .045) for i in range(7)]
    @add
    def frozen_fall(m):
        m.smooth = 40; m.grad = (.8, 1.1)
        for i in range(9): x = -1.5+.375*i; h = 3.4+.7*math.sin(i*1.9); m.lathe([(.30, 0), (.24, h*.3), (.27, h*.6), (.20, h*.9), (.05, h)], [ICE2, ICE, ICE2, ICE], 7, (x, .18*math.sin(i*2.3), 0), scale=(1, .8, 1))
        for i in range(6): cap(m, -1.3+.52*i, -.35, .04, .34)
    # ---------------------------------------------------------------- the Chimney
    @add
    def chimney_tower(m):
        m.aod = 1.2; m.cut = 2.2; m.grad = (.80, 1.08)
        m.box((0, 0, .5), (4.4, 4.4, 1.0), ASH2); m.box((0, 0, 4.0), (3.9, 3.9, 6.4), ASH, top=.90); m.box((0, 0, 7.35), (4.0, 4.0, .40), ASH2); m.box((0, 0, 10.2), (3.2, 3.2, 5.4), ASH, top=.88); m.box((0, 0, 13.05), (3.4, 3.4, .45), ASH2); m.box((0, 0, 14.1), (2.5, 2.5, 1.8), ASH, top=.94)
        m.box((0, 0, 15.1), (2.9, 2.9, .32), ASH2); [m.cyl((x, y, 15.2), .50, .42, 1.5, dye("#9a5a40", "brick"), 9, base=True) for x in (-.62, .62) for y in (-.62, .62)]; [m.cyl((x, y, 16.66), .36, .36, .06, SOOT, 9, base=True) for x in (-.62, .62) for y in (-.62, .62)]
        for sx, sy in ((1, 1), (1, -1), (-1, 1), (-1, -1)): m.box((sx*1.95, sy*1.95, 3.0), (.7, .7, 6.0), ASH2, top=.55); cap(m, sx*1.95, sy*1.95, 6.05, .30)
        for z, w, r in ((2.6, .5, 2.02), (5.0, .5, 1.90), (9.0, .42, 1.66), (11.2, .42, 1.55)):
            for a in range(4):
                R = m.xf((0, 0, 0), (0, 0, 90*a)); c = R @ Vector((0, -r, z)); m.box(tuple(c), (w+.22, .24, 1.35), ASH2, (0, 0, 90*a)); c = R @ Vector((0, -r-.10, z)); m.box(tuple(c), (w, .10, 1.10), WARM, (0, 0, 90*a), mat="flame")
        for z, h in ((7.56, 2.0), (13.29, 1.7), (15.27, 1.4)): [cap(m, h*math.cos(a), h*math.sin(a), z, .42, .25) for a in (.4, 1.3, 2.2, 3.0, 4.1, 5.2)]
        m.box((0, 0, 7.75), (3.3, 3.3, .3), SOOT)
        for i in range(8): a = i*math.pi/4+.2; icicle(m, 1.95*math.cos(a), 1.95*math.sin(a), 7.16, .5+.2*(i % 3), .06)
    @add
    def long_fire(m):
        m.box((0, .25, 1.2), (2.9, .9, 2.4), ASH, top=.94); m.box((0, -.10, .12), (3.1, 1.5, .24), ASH2); m.box((0, -.24, .95), (2.0, .16, 1.4), SOOT); m.box((0, -.20, 1.95), (3.0, .5, .30), ASH2); m.box((-1.22, -.24, .95), (.40, .42, 1.6), ASH2); m.box((1.22, -.24, .95), (.40, .42, 1.6), ASH2)
        [m.cyl((x, -.42, .34+.12*(i % 2)), .10, .09, 1.5, SOOT, 7, (0, 90, 8*(i-1))) for i, x in enumerate((-.05, .05, 0))]
        for i in range(9): x = -.72+.18*i; h = .55+.38*abs(math.sin(i*1.7)); m.lathe([(.03, 0), (.13, .10), (.10, h*.5), (.01, h)], ["#ff7a1e", "#ffb040", "#ffe890"], 6, (x, -.40+.07*(i % 2), .36), mat="flame")
        [m.cyl((x, -.36, 2.10), .05, .05, .28, CREAM, 6, base=True, tex="flat") for x in (-1.1, -.8, .8, 1.1)]
    @add
    def long_embers(m):
        m.box((0, .25, 1.2), (2.9, .9, 2.4), ASH, top=.94); m.box((0, -.10, .12), (3.1, 1.5, .24), ASH2); m.box((0, -.24, .95), (2.0, .16, 1.4), SOOT); m.box((0, -.20, 1.95), (3.0, .5, .30), ASH2); m.box((-1.22, -.24, .95), (.40, .42, 1.6), ASH2); m.box((1.22, -.24, .95), (.40, .42, 1.6), ASH2)
        [m.ball((-.7+.2*i, -.42, .30), .13, ("#6a2a1a", "#ff6a1e", "#3a2420")[i % 3], (1, 1, .7), 1, .1, mat="flame" if i % 3 == 1 else "vc") for i in range(8)]
    @add
    def ash_altar(m):
        m.lathe([(.55, 0), (.50, .10), (.22, .18), (.18, .62), (.30, .70), (.52, .86), (.56, .98), (.48, .98), (.42, .90)], [ASH2, ASH2, ASH, ASH, ASH2, BR, BR, IR], 10); m.cyl((0, 0, .90), .44, .44, .03, SOOT, 10, base=True); [m.ball((.24*math.cos(a), .24*math.sin(a), .95), .09, c, (1, 1, .7), 1, .1, mat="flame") for a, c in ((0, "#ff8a2a"), (1.3, "#ffb850"), (2.6, "#ff6a1e"), (3.9, "#ffa038"), (5.2, "#ff7a24"))]
        m.lathe([(.02, 0), (.10, .08), (.07, .28), (.004, .50)], ["#ff8a2a", "#ffc050", "#fff0a0"], 6, (0, 0, .94), mat="flame")
    @add
    def heat_pipe(m): m.cyl((0, 0, .34), .16, .16, 1.02, BR, 9, (0, 90, 0)); m.ring((-.44, 0, .34), .175, .035, IR, 9, 4, (0, 90, 0)); m.box((0, 0, .09), (.16, .30, .18), ASH2)
    @add
    def heat_pipe_bend(m): m.cyl((0, 0, 0), .20, .20, .62, BR, 9, base=True); m.ball((0, 0, .58), .21, BR, (1, 1, .7), 2); m.ring((0, 0, .12), .22, .04, IR, 9, 4); m.box((0, -.22, .42), (.10, .06, .10), RED)
    # ---------------------------------------------------------------- the lift
    @add
    def lift_station(m):
        m.box((0, 0, .06), (3.0, 2.0, .12), PL); [m.box((x, y, 1.5), (.18, .18, 3.0), DW) for x in (-1.3, 1.3) for y in (-.8, .8)]; m.box((0, .8, 2.95), (3.0, .18, .20), DW); m.box((0, -.8, 2.95), (3.0, .18, .20), DW)
        m.poly([(-1.75, 3.0), (1.75, 3.0), (0, 3.95)], 2.3, SLATE); m.poly([(-1.70, 3.10), (1.70, 3.10), (0, 4.03)], 2.1, SNOW); m.ring((0, 0, 2.45), .52, .07, IR, 14, 5, (90, 0, 0)); [m.box((0, 0, 2.45), (1.0, .05, .06), IR, (0, 45*k, 0)) for k in range(4)]; m.cyl((0, 0, 2.45), .10, .10, .5, BR, 8, (90, 0, 0))
        m.box((-1.05, -.55, .55), (.34, .30, .95), IR); m.cyl((-1.05, -.72, 1.15), .025, .025, .5, WD, 5, (25, 0, 0), base=True); m.ball((-1.05, -.92, 1.60), .06, RED); m.box((1.05, .70, 1.45), (.60, .04, .40), PL)
    @add
    def lift_pylon(m): [m.box((x, 0, 2.2), (.16, .16, 4.5), DW, (0, -x*7, 0)) for x in (-.55, .55)]; m.box((0, 0, 4.35), (1.7, .20, .18), DW); m.box((0, 0, 2.0), (1.1, .12, .12), WD); [m.ring((x, 0, 4.60), .16, .04, IR, 9, 4, (90, 0, 0)) for x in (-.6, .6)]; cap(m, 0, 0, 4.46, .30, .3); m.box((0, 0, .1), (1.7, .7, .3), ASH2)
    @add
    def lift_car(m):
        m.box((0, 0, -1.92), (1.25, 1.05, .10), PL); [m.box((x, y, -1.05), (.07, .07, 1.7), DW) for x in (-.58, .58) for y in (-.48, .48)]; [m.box((0, y, z), (1.2, .05, .10), WD) for y in (-.48, .48) for z in (-1.62, -1.30)]; [m.box((x, 0, z), (.05, 1.0, .10), WD) for x in (-.58, .58) for z in (-1.62, -1.30)]
        m.box((0, 0, -.20), (1.45, 1.25, .08), RED, top=.8); m.box((0, 0, .02), (.06, .06, .5), IR); m.ring((0, 0, .22), .14, .035, IR, 9, 4, (90, 0, 0))
    # ---------------------------------------------------------------- beacons
    def beacon(m, lit):
        m.box((0, 0, .15), (1.1, 1.1, .30), ASH2); m.box((0, 0, .50), (.80, .80, .45), ASH, top=.86); m.lathe([(.18, .70), (.20, .95), (.50, 1.22), (.56, 1.42), (.48, 1.42), (.40, 1.26)], IR, 10); [m.cyl((.10*(i-1), 0, 1.36), .07, .06, .75, WD, 6, (0, 90, 60*i)) for i in range(3)]
        if lit: [m.lathe([(.04, 0), (.20, .16), (.14, h*.5), (.008, h)], ["#ff7a1e", "#ffb040", "#ffee9a"], 7, (x, y, 1.40), mat="flame") for x, y, h in ((0, 0, 1.25), (.20, .08, .8), (-.17, -.12, .9), (.02, -.22, .7))]
        else: cap(m, 0, 0, 1.44, .34, .3)
    P["beacon_cold"] = lambda m: beacon(m, False); P["beacon_lit"] = lambda m: beacon(m, True)
    # ---------------------------------------------------------------- the mine
    @add
    def mine_mouth(m):
        m.smooth = 32; stoneball(m, (-1.7, .5, .9), 1.1, ROCK, (1, 1, 1.5), 8); stoneball(m, (1.7, .5, .9), 1.1, ROCK2, (1, 1, 1.5), 8); stoneball(m, (0, .75, 2.9), 1.5, ROCK, (1.5, .8, .75), 8); m.box((0, .45, 1.0), (2.0, .5, 2.0), "#0c0a0c"); [m.box((x, -.05, 1.05), (.26, .30, 2.1), DW) for x in (-1.05, 1.05)]; m.box((0, -.05, 2.16), (2.6, .34, .28), DW); cap(m, 0, .6, 3.95, .95, .3); cap(m, -1.7, .5, 2.45, .62); cap(m, 1.7, .5, 2.45, .62)
        m.box((.0, -.24, 2.18), (1.1, .05, .30), PL); m.lathe([(.05, .22), (.10, .10), (.08, 0)], WARM, 7, (1.05, -.30, 1.62), mat="flame")
    @add
    def pit_rail(m): [m.box((x, 0, .07), (.06, 1.02, .07), IR) for x in (-.28, .28)]; [m.box((0, y, .025), (.86, .14, .05), DW) for y in (-.33, 0, .33)]
    @add
    def minecart(m): m.box((0, 0, .55), (.70, 1.0, .56), PL, top=1.15); [m.box((0, y, .55), (.80, .06, .60), IR) for y in (-.42, .42)]; [m.cyl((x, y, .20), .16, .16, .07, IR, 9, (0, 90, 0)) for x in (-.30, .30) for y in (-.28, .28)]; [stoneball(m, (x, y, .86), .20, c, (1, 1, .8), 4, 1) for x, y, c in ((-.14, -.24, ROCK2), (.16, .02, HOAR), (-.08, .26, ROCK2))]
    @add
    def pit_prop(m): [m.box((x, 0, 1.15), (.22, .22, 2.3), DW) for x in (-1.35, 1.35)]; m.box((0, 0, 2.35), (3.1, .26, .24), DW); [m.box((x*1.05, 0, 2.05), (.12, .14, .8), WD, (0, x*45, 0)) for x in (-1, 1)]
    P["rock_hoarstone"] = lambda m: nature.orerock(m, "#6f7684", HOAR)
    @add
    def rockfall(m): m.smooth = 32; [stoneball(m, (x, y, z), r, c, (1, 1, .9), 6, 1) for x, y, z, r, c in ((-.9, 0, .5, .75, ROCK), (.8, .1, .55, .78, ROCK2), (0, -.2, .45, .62, ROCK2), (-.35, .15, 1.25, .60, ROCK), (.5, .1, 1.35, .55, ROCK), (0, .1, 1.9, .42, ROCK2), (-1.2, -.5, .2, .3, ROCK2), (1.2, -.5, .2, .28, ROCK))]; m.box((.2, -.45, .9), (.18, .18, 1.9), DW, (0, 48, 12))
    @add
    def roof_box(m): m.box((0, 0, .38), (.90, .64, .72), IR); [m.box((x, 0, .38), (.08, .68, .76), BR) for x in (-.34, .34)]; [m.cyl((x, -.34, .42), .085, .085, .05, BR, 10, (90, 0, 0)) for x in (-.18, 0, .18)]; m.box((0, 0, .77), (.94, .68, .07), IR)
    # ---------------------------------------------------------------- the lake and the slide
    @add
    def ice_hole(m): m.smooth = 34; m.ao = .3; m.cyl((0, 0, .015), .40, .40, .02, dye("#16384e", "flat"), 11, base=True, lit=True); [ice(m, (.46*math.cos(a), .46*math.sin(a), .05), .13, (1, 1, .6), SNOW, 4) for a in (.2, 1.0, 1.9, 2.7, 3.6, 4.4, 5.3)]
    @add
    def sledge(m): [m.loft(tube([(x, .55, .10), (x, -.45, .07), (x, -.70, .16), (x, -.80, .34)], [.030]*4, 5), IR) for x in (-.24, .24)]; [m.box((x, y, .16), (.05, .05, .16), DW) for x in (-.24, .24) for y in (-.32, .05, .42)]; [m.box((x, .02, .26), (.15, 1.15, .035), PL) for x in (-.17, 0, .17)]; m.loft(tube([(-.24, -.78, .33), (0, -.90, .40), (.24, -.78, .33)], [.02]*3, 4), RED)
    @add
    def slide_gate(m):
        for x, c in ((-.95, "#c8423a"), (.95, "#3a62b8")): dye(c, "cloth"); m.cyl((x, 0, 0), .035, .03, 1.5, WD, 6, base=True); m.poly([(x, 1.46), (x+.42, 1.30), (x, 1.12)][::-1], .02, c)
    @add
    def slide_arch(m): [m.box((x, 0, 1.4), (.20, .20, 2.8), DW) for x in (-2.7, 2.7)]; m.box((0, 0, 2.75), (5.8, .22, .24), DW); dye("#c8423a", "cloth"); m.box((0, -.02, 2.30), (4.6, .04, .62), "#c8423a"); m.box((0, -.05, 2.30), (4.3, .02, .10), CREAM); [cap(m, x, 0, 2.90, .4, .3) for x in (-2, -.7, .8, 2.1)]
    @add
    def snowman(m): m.ao = .4; m.ball((0, 0, .36), .42, SNOW, sub=2, rough=.03, tex="snow"); m.ball((0, 0, .92), .30, SNOW, sub=2, rough=.03, tex="snow"); m.ball((0, -.02, 1.32), .21, SNOW, sub=2, rough=.03, tex="snow"); m.cyl((0, -.20, 1.32), .035, .004, .24, "#e07a2a", 5, (90, 0, 0), base=True); [m.ball((x, -.19, 1.39), .025, "#1a1614") for x in (-.07, .07)]; [m.ball((0, -.29, z), .025, "#1a1614") for z in (.84, .98)]; m.cyl((0, 0, 1.49), .20, .20, .03, SOOT, 9, base=True); m.cyl((0, 0, 1.50), .13, .12, .20, SOOT, 9, base=True); [m.loft(tube([(s*.26, 0, 1.0), (s*.62, -.05, 1.22)], [.02, .008], 4), DW) for s in (-1, 1)]; m.ring((0, 0, 1.13), .17, .05, RED, 9, 5)
    # ---------------------------------------------------------------- the attic
    @add
    def attic_wall(m): m.smooth = 32; m.grad = (.78, 1.12); ice(m, (0, 0, .60), .84, (1, 1, 1.45), ICE2, 9); ice(m, (.26, .18, 1.55), .50, (1, 1, 1.25), ICE, 7); ice(m, (-.42, -.34, .16), .36, (1, 1, .9), ICE, 5); ice(m, (.46, -.38, .10), .24, (1, 1, .8), SNOW, 4)
    @add
    def ice_pillar(m): m.smooth = 36; m.lathe([(.52, 0), (.34, .35), (.22, 1.1), (.24, 1.7), (.40, 2.35), (.60, 2.7)], [ICE, ICE2, ICE2, ICE, ICE], 7); [ice(m, (.48*math.cos(a), .48*math.sin(a), .08), .18, (1, 1, .8), SNOW, 4) for a in (.5, 2.2, 3.6, 5.0)]
    @add
    def attic_arch(m):
        m.smooth = 32; ice(m, (-1.7, .5, .9), 1.1, (1, 1, 1.6), ICE2, 8); ice(m, (1.7, .5, .9), 1.1, (1, 1, 1.6), ICE, 8); ice(m, (0, .75, 3.0), 1.5, (1.5, .8, .8), ICE2, 8); m.box((0, .5, 1.0), (2.2, .5, 2.2), "#0b1a26"); cap(m, 0, .6, 4.1, .95, .3); cap(m, -1.7, .5, 2.6, .62); cap(m, 1.7, .5, 2.6, .62); [icicle(m, -1.0+.25*i, -.12, 2.3, .35+.45*((i*5) % 4)/3, .06) for i in range(9)]
    @add
    def slide_rock(m): m.smooth = 34; stoneball(m, (0, 0, .34), .47, ROCK2, (1, 1, .95), 6); cap(m, 0, 0, .74, .30)
    @add
    def attic_door(m):
        ice(m, (-1.15, .15, .9), .75, (1, 1, 1.5), ICE2, 8); ice(m, (1.15, .15, .9), .75, (1, 1, 1.5), ICE2, 8); ice(m, (0, .3, 2.7), .95, (1.5, .8, .7), ICE, 8); m.box((0, .10, 1.10), (1.25, .16, 2.2), WINE); m.box((0, .02, 1.10), (1.05, .06, 2.0), shade(WINE, 1.2)); [m.box((x, -.02, z), (.36, .05, .62), WINE) for x in (-.26, .26) for z in (.62, 1.50)]; m.ball((.42, -.06, 1.06), .07, BR); m.box((0, -.05, 1.90), (.62, .03, .22), CREAM); m.box((0, -.07, 1.90), (.46, .01, .03), SOOT); m.box((0, -.35, .03), (1.1, .5, .05), dye("#7a6a4a", "straw"))
    @add
    def dormer(m):
        m.box((0, .5, 1.2), (2.2, 1.6, 2.4), dye("#d8d0c0", "plaster")); m.poly([(-1.45, 2.3), (1.45, 2.3), (0, 3.7)], 2.2, SLATE, pos=(0, .4, 0)); m.poly([(-1.40, 2.42), (1.40, 2.42), (0, 3.80)], 2.0, SNOW, pos=(0, .4, 0)); m.box((0, -.32, 1.35), (1.3, .10, 1.4), WARM, mat="flame"); m.box((0, -.38, 1.35), (.07, .08, 1.4), DW); m.box((0, -.38, 1.35), (1.3, .08, .07), DW); [m.box((x, -.36, 1.35), (.12, .14, 1.6), DW) for x in (-.70, .70)]; m.box((0, -.42, .58), (1.7, .30, .10), DW); [m.box((x, -.40, 1.35), (.24, .03, 1.30), WINE) for x in (-.52, .52)]; [icicle(m, -1.2+.3*i, -.70, 2.36, .3+.15*(i % 3)) for i in range(9)]
    @add
    def big_bed(m):
        m.box((0, 0, .45), (3.6, 5.4, .5), DW); m.box((0, 2.65, 1.5), (3.8, .25, 3.0), DW, top=.9); m.box((0, -2.65, .8), (3.8, .22, 1.6), DW); m.box((0, 0, .85), (3.4, 5.1, .45), CREAM); m.box((0, -.9, 1.02), (3.6, 3.5, .30), WINE); [m.box((x, -.9, 1.18), (.12, 3.5, .03), BR) for x in (-1.2, 0, 1.2)]; [m.ball((x, 1.9, 1.22), .62, "#f4efe6", (1.2, .75, .42), 2, tex="cloth") for x in (-.8, .8)]; [m.ball((x, y, z), .24, BR) for x in (-1.8, 1.8) for y, z in ((2.65, 3.1), (-2.65, 1.7))]
    @add
    def big_wardrobe(m): m.box((0, 0, 2.1), (2.8, 1.3, 4.2), DW); [m.box((x, -.67, 2.1), (1.22, .06, 3.7), WD) for x in (-.66, .66)]; [m.ball((x, -.74, 2.1), .10, BR) for x in (-.14, .14)]; m.box((0, 0, 4.3), (3.1, 1.6, .25), DW); m.box((.5, .1, 4.75), (1.3, .9, .65), dye("#8a5a3a", "metal")); cap(m, -.8, 0, 4.42, .5, .3)
    @add
    def big_slippers(m): [(m.ball((x, 0, .22), .42, WINE, (.8, 1.7, .52), 2, tex="fur"), m.ball((x, -.25, .40), .20, SNOW, (1.1, .8, .8), 1, .15, tex="fur"), m.cyl((x, .32, .36), .25, .28, .08, SOOT, 9, base=True)) for x in (-.45, .45)]
    @add
    def big_rug(m): r = dye("#3f5f8f", "cloth"); g_ = dye("#d2c8b0", "cloth"); m.ao = 0; m.cyl((0, 0, .004), 3.4, 3.4, .02, r, 22, base=True); m.ring((0, 0, .026), 3.0, .10, g_, 22, 4, scale=(1, 1, .1)); m.ring((0, 0, .026), 1.6, .08, g_, 22, 4, scale=(1, 1, .1))
    @add
    def luggage(m): a = dye("#7a4a34", "metal"); b = dye("#5a6a4a", "metal"); m.box((0, 0, .32), (1.1, .7, .62), a); m.box((.05, 0, .84), (.9, .6, .40), b); [m.box((x, 0, .32), (.07, .74, .66), BR) for x in (-.34, .34)]; m.box((.05, -.33, .86), (.24, .06, .08), BR); m.box((-.20, -.36, .40), (.30, .02, .20), CREAM)
    def stove(m, lit):
        m.box((0, 0, .10), (1.05, 1.05, .20), ASH2); m.lathe([(.42, .20), (.46, .40), (.46, 1.15), (.36, 1.35), (.14, 1.45), (.13, 2.7)], [IR, IR, IR, IR, IR], 10); m.box((0, -.44, .72), (.44, .12, .46), "#ff8a2a" if lit else SOOT, mat="flame" if lit else "vc"); [m.box((x, -.50, .72), (.035, .03, .44), IR) for x in (-.12, 0, .12)]; m.ring((0, 0, 1.15), .47, .03, BR, 10, 4)
        if lit: m.lathe([(.02, 0), (.22, .10), (.14, .35), (.01, .70)], ["#ff7a1e", "#ffb040", "#ffee9a"], 7, (0, -.05, 1.40), mat="flame")
        else: cap(m, 0, 0, 1.30, .34, .35)
    P["stove_cold"] = lambda m: stove(m, False); P["stove_lit"] = lambda m: stove(m, True)

# -------------------------------------------------------------------- things in the bag
def items(F, g):
    L = g["LONG"]; wd = g["WD"]
    def icicles(m, c, d): [m.cyl((x, 0, -.35), .055, .004, .85, c, 5, (0, a, 0), base=True) for x, a in ((-.13, -8), (.02, 2), (.15, 11))]
    def horn(m, c, d): m.loft(tube([(0, 0, -.35), (.12, 0, -.10), (.13, 0, .18), (.0, 0, .40), (-.16, 0, .48)], [.12, .10, .075, .045, .010], 7), [shade(c, .8), c, shade(c, 1.1), shade(c, 1.2)]); [m.ring((.05+.05*i, 0, -.24+.13*i), .115-.012*i, .014, shade(c, .7), 7, 3, (0, 20, 0)) for i in range(4)]
    def big_key(m, c, d): m.cyl((0, 0, -.25), .045, .045, 1.0, c, 7, base=True); m.ring((0, 0, -.42), .17, .05, c, 12, 5, (90, 0, 0)); m.box((.14, 0, .66), (.24, .06, .10), c); m.box((.12, 0, .50), (.20, .06, .09), c); m.box((.22, 0, .58), (.07, .06, .22), c); m.ring((0, 0, .34), .06, .022, d, 8, 4); m.box((0, -.05, -.42), (.12, .02, .16), "#e6dcc0")
    def slipper(m, c, d): [(m.ball((x, 0, 0), .17, c, (.8, 1.75, .55), 2), m.ball((x, -.13, .09), .08, d, sub=1, rough=.15), m.cyl((x, .13, .07), .10, .11, .03, "#2a2226", 8, base=True)) for x in (-.17, .17)]
    def nightcap(m, c, d): m.ring((0, 0, -.12), .20, .055, d, 10, 5); m.loft(tube([(0, 0, -.12), (0, 0, .10), (.10, 0, .26), (.26, 0, .24), (.36, 0, .06)], [.20, .17, .11, .06, .02], 9), [c, shade(c, 1.12), c, shade(c, 1.1)]); m.ball((.37, 0, .0), .075, d, sub=1, rough=.12)
    def mug(m, c, d): m.lathe([(.20, -.20), (.22, 0), (.21, .20), (.17, .20), (.17, .10)], c, 10); m.cyl((0, 0, .12), .18, .18, .02, d, 10); m.ring((.27, 0, .0), .11, .03, c, 8, 4, (90, 0, 0)); [m.ball((x, y, .16), .055, "#f6efe4") for x, y in ((-.05, .03), (.06, -.04))]
    def bowl(m, c, d): m.lathe([(.12, -.14), (.28, .0), (.34, .12), (.29, .12), (.24, .02)], c, 11); m.cyl((0, 0, .07), .29, .29, .02, d, 11); [m.ball((.15*math.cos(a), .15*math.sin(a), .10), .055, k, (1, 1, .6)) for a, k in ((0, "#e08a3a"), (1.6, "#e8e0c8"), (3.0, "#e08a3a"), (4.5, "#7a9a4a"))]
    def pasty(m, c, d): m.ball((0, 0, 0), .30, c, (1.45, .85, .62), 2); [m.ball((-.36+.12*i, 0, .16-.045*abs(i-3)), .05, shade(c, .84), sub=1) for i in range(7)]
    def wedge(m, c, d): m.poly([(-.36, -.14), (.36, -.14), (.36, .16), (-.36, .02)], .34, c); m.box((.0, 0, -.16), (.74, .36, .03), d); [m.ball((x, -.17, z), .045, shade(c, .72), (1, .5, 1)) for x, z in ((-.05, -.05), (.16, .02), (.26, -.08))]
    def lantern(m, c, d): m.box((0, 0, -.24), (.36, .36, .06), c); m.box((0, 0, .20), (.36, .36, .05), c); m.cyl((0, 0, .22), .17, .05, .14, c, 6, base=True); m.ring((0, 0, .44), .09, .02, c, 9, 4, (90, 0, 0)); [m.box((x, y, -.02), (.035, .035, .42), c) for x in (-.15, .15) for y in (-.15, .15)]; m.lathe([(.03, -.18), (.11, -.08), (.07, .06), (.005, .16)], [d, shade(d, 1.2), "#fff0a0"], 7, mat="glow")
    def scroll(m, c, d): m.box((0, 0, 0), (.50, .66, .015), c); [m.cyl((0, y, .02), .05, .05, .56, shade(c, .9), 8, (0, 90, 0)) for y in (-.33, .33)]; [m.box((0, .20-.09*i, .015), (.36-.08*(i == 4), .018, .008), "#4a3a2a") for i in range(5)]; m.cyl((.14, -.22, .015), .06, .06, .02, d, 9, base=True)
    def mitts(m, c, d): [(m.ball((x, 0, .05), .15, c, (.85, .55, 1.25), 2), m.ball((x+s*.12, 0, .0), .06, c, (1, .8, 1.4)), m.cyl((x, 0, -.24), .12, .13, .12, d, 8, base=True)) for x, s in ((-.18, 1), (.20, -1))]
    def hat(m, c, d): m.ring((0, 0, -.12), .21, .06, d, 11, 5); m.ball((0, 0, -.06), .23, c, (1, 1, 1.15), 2); m.ball((0, 0, .25), .09, d, sub=1, rough=.18)
    def scarf(m, c, d): m.ring((0, 0, .12), .20, .08, c, 11, 5, scale=(1, 1, .8)); m.box((.10, -.18, -.20), (.15, .05, .50), c, (0, 6, 0)); [m.box((.10, -.18, z), (.155, .055, .05), d, (0, 6, 0)) for z in (-.32, -.16)]
    def sled(m, c, d): [m.box((x, 0, -.10), (.04, .95, .05), d) for x in (-.18, .18)]; [m.box((x, .03, .0), (.12, .85, .03), c) for x in (-.14, 0, .14)]; m.loft(tube([(-.18, -.46, -.10), (0, -.58, .06), (.18, -.46, -.10)], [.02]*3, 4), d)
    def tray(m, c, d): m.box((0, 0, 0), (.80, .54, .03), c); m.ring((0, 0, .02), .40, .02, d, 14, 4, scale=(1, .68, 1)); m.ball((0, 0, .02), .16, d, (1.2, .8, .1))
    def token(m, c, d): m.cyl((0, 0, 0), .26, .26, .05, c, 12); m.cyl((0, 0, .03), .19, .19, .02, d, 12); m.poly([(-.10, -.34), (.10, -.34), (.10, -.12), (-.10, -.12)], .03, "#a83a34", rot=(90, 0, 0))
    def sticks(m, c, d): [m.cyl((x, 0, -.4), .018, .018, .95, c, 5, (0, a, 0), base=True) for x, a in ((-.10, -9), (-.04, -3), (.03, 4), (.09, 10))]; [m.ball((x, 0, .55), .03, "#ff8a2a") for x in (-.24, -.09, .10, .26)]; m.box((0, 0, -.08), (.22, .08, .07), d)
    def heap(m, c, d): m.ball((0, 0, 0), .30, c, (1.2, 1, .5), 2, .06); m.ball((.05, 0, .12), .17, shade(c, 1.12), (1, 1, .6), 2, .08); [m.ball((x, y, .12), .035, d) for x, y in ((-.16, -.12), (.18, -.08), (.02, -.2))]
    for n, f, v in (("icicles", icicles, L), ("horn", horn, L), ("big_key", big_key, L), ("slippers", slipper, (50, 0, 30)), ("nightcap", nightcap, (78, 0, 20)), ("mug", mug, (55, 0, 25)), ("bowl", bowl, (48, 0, 20)), ("pasty", pasty, (45, 0, 25)), ("cheese", wedge, (66, 0, 28)), ("warm_lantern", lantern, (74, 0, 28)), ("agreement", scroll, (30, 0, 20)), ("mitts", mitts, (80, 0, 12)), ("woolly_hat", hat, (76, 0, 20)), ("scarf", scarf, (72, 0, 20)), ("sled", sled, (50, 0, 32)), ("tray", tray, (40, 0, 28)), ("token", token, (40, 0, 20)), ("incense", sticks, L), ("ash_heap", heap, (50, 0, 20))): F[n] = (f, v)
    g["METALLIC"].update({"big_key", "tray"})

# -------------------------------------------------------------------- who lives there
def chars(C, g):
    import inspect, build_beasts as b
    from nature import stoneball
    M, trunk_, eyes, legs, hoop, paw, empty_ = b.M, b.trunk, b.eyes, b.legs, b.hoop, b.paw, empty
    W, G, D = "#ffffff", "#dcdcdc", "#b4b4b4"
    def ibex():
        c = "#a89880"; c2 = "#6f604e"; root = empty_("root"); m = M(); trunk_(m, [(-.44, .06, .09, .10, .14), (-.34, .04, .17, .17, .24), (-.06, .0, .20, .19, .27), (.24, .02, .19, .19, .22), (.42, .04, .09, .11, .12)], lambda k, i: c2 if 5 <= i <= 9 else c)
        for k in range(7): a = math.pi*(.15+.7*k/6); m._add([(math.cos(a)*.17, -.30, .02+math.sin(a)*.17), (math.cos(a+.3)*.17, -.28, .02+math.sin(a+.3)*.17), (math.cos(a+.15)*.24, -.08, -.02+math.sin(a+.15)*.20)], [(0, 1, 2)], shade(c, 1.12), tex="fur", ghost=True)
        bo = m.obj("body", root, (0, 0, .68)); h = M(3); h.loft(tube([(0, .10, -.12), (0, -.02, .08), (0, -.08, .20)], [(.10, .12), (.085, .10), (.08, .09)], 8, side=(1, 0, 0)), c, tex="fur"); trunk_(h, [(-.02, .24, .085, .09, .09), (-.14, .22, .080, .075, .075), (-.28, .16, .052, .050, .050), (-.34, .15, .036, .034, .036)], lambda k, i: c if k < 1 else c2, n=8); eyes(h, .078, -.13, .255, .018, "#1a1410", "#e8c04a")
        for s in (-1, 1):
            P_ = [(s*.045, -.06, .31), (s*.07, .0, .50), (s*.11, .16, .64), (s*.15, .36, .66), (s*.17, .50, .54)]; h.loft(tube(P_, [.042, .040, .034, .024, .006], 6), [dye("#8a7656", "metal"), "#9a8664", "#a8946e", "#6a5a42"]); [h.ring((P_[0][0]+(P_[3][0]-P_[0][0])*t, -.05+.40*t*t, .34+.36*math.sin(t*1.7)), .043-.012*t, .009, "#5a4a34", 6, 3, (50*t, 0, 0)) for t in (.15, .35, .55, .8)]
            h.loft([[(s*.07, -.02, .28), (s*.07, .02, .26)], [(s*.17, .0, .26), (s*.16, .03, .23)]], c, closed=False)
        h.cyl((0, -.27, .115), .030, .002, .20, shade(c, 1.2), 5, (180, 0, 0), base=True); h.obj("head", bo, (0, -.40, .14)); legs(root, ((.11, -.26), (.11, .28)), .52, .26, .044, c2, hind=.07); t = M(4); t.ball((0, .04, .02), .05, c2, (1, 1.3, 1), tex="fur"); t.obj("tail", bo, (0, .40, .10)); return root
    def bear():
        root = empty_("root"); m = M(); trunk_(m, [(-.74, .06, .13, .14, .20), (-.60, .04, .30, .27, .36), (-.28, .06, .38, .36, .42), (.14, .02, .40, .34, .42), (.50, .02, .36, .32, .36), (.72, .0, .16, .18, .20)], lambda k, i: G if 6 <= i <= 8 else W, "body"); bo = m.obj("body", root, (0, 0, .82))
        h = M(3); trunk_(h, [(.12, -.08, .22, .20, .26), (-.06, .02, .20, .19, .20), (-.22, .02, .18, .16, .16), (-.34, -.03, .10, .09, .09), (-.50, -.05, .075, .065, .065)], lambda k, i: G if 5 <= i <= 7 else W, "body"); h.ball((0, -.52, -.02), .045, "#15110f", (1.2, .8, .8)); eyes(h, .095, -.30, .09, .020); [h.ball((s*.14, .0, .19), .065, G, (1, .5, 1), mat="body", tex="fur") for s in (-1, 1)]
        hd = h.obj("head", bo, (0, -.68, .12)); j = M(4); trunk_(j, [(.02, 0, .08, .015, .05), (-.24, .0, .05, .012, .03)], G, "body", n=6); j.obj("jaw", hd, (0, -.24, -.10)); legs(root, ((.22, -.44), (.22, .44)), .62, .30, .115, W, "body", paw(G, "body"), .08); return root
    def snowling():
        """Half a snowman that was left out too long and has started to think."""
        s = dye("#eaf3f9", "snow"); root = empty_("root"); hips = M(); hips.ball((0, 0, .16), .26, s, (1.1, 1, .72), 2, .04); hi = hips.obj("hips", root, (0, 0, .0)); t = M(); t.ball((0, 0, .20), .24, s, (1, .95, .95), 2, .04); [t.ball((x, -.21, z), .024, "#1d1a1c") for x, z in ((0, .14), (.01, .27))]; to = t.obj("torso", hi, (0, 0, .26))
        h = M(); h.ball((0, 0, .16), .21, s, sub=2, rough=.03); [h.box((x, -.185, .21), (.075, .04, .028), "#1d1a1c", (0, x*170, 0)) for x in (-.085, .085)]; [h.ball((x, -.19, .185), .026, "#7fe0ff", mat="glow") for x in (-.075, .075)]; h.cyl((0, -.18, .13), .030, .004, .20, "#d8702a", 5, (90, 0, 0), base=True); [h.cyl((.05*i, -.02, .33), .030, .003, .16, ICE, 5, (0, 14*i, 0), base=True) for i in (-2, -1, 0, 1, 2)]; h.obj("head", to, (0, 0, .36))
        for k, x in (("R", -1), ("L", 1)): a = M(); a.loft(tube([(0, 0, 0), (x*.18, -.04, .04), (x*.32, -.12, .0)], [.024, .018, .012], 5), DW); [a.loft(tube([(x*.32, -.12, .0), (x*.42, -.16+.07*j, .03*j)], [.010, .003], 4), DW) for j in (-1, 0, 1)]; a.obj("arm"+k, to, (x*.20, 0, .26)); empty_("fore"+k, None) if 0 else None
        return root
    def gargoyle():
        s = dye("#8a8f98", "rock"); d = dye("#6b707a", "rock"); root = empty_("root"); m = M(); m.smooth = 40; trunk_(m, [(-.40, .10, .10, .12, .16), (-.28, .06, .22, .20, .26), (.0, .0, .25, .20, .26), (.28, -.04, .20, .16, .20), (.40, -.05, .08, .08, .10)], lambda k, i: d if 5 <= i <= 9 else s, tex="rock"); [m.box((0, -.20+.16*k, .22-.03*k), (.05, .10, .12), d, (20, 0, 0), top=.3) for k in range(4)]; cap(m, 0, .02, .21, .15); bo = m.obj("body", root, (0, 0, .66))
        h = M(3); h.smooth = 40; trunk_(h, [(.10, -.02, .11, .12, .13), (-.06, .04, .14, .14, .13), (-.20, .02, .12, .10, .10), (-.32, -.03, .08, .06, .06)], lambda k, i: s, tex="rock", n=8); [h.loft(tube([(x*.08, .0, .14), (x*.15, .06, .25), (x*.13, .18, .32)], [.040, .028, .005], 5), d, tex="rock") for x in (-1, 1)]; [h.ball((x*.075, -.225, .075), .026, "#ffc850", mat="glow") for x in (-1, 1)]; [h.loft([[(x*.11, .0, .06), (x*.11, .06, .02)], [(x*.26, .06, .16), (x*.24, .10, .12)]], d, closed=False) for x in (-1, 1)]; hd = h.obj("head", bo, (0, -.40, .20)); j = M(4); trunk_(j, [(.02, 0, .08, .015, .05), (-.16, .0, .055, .012, .03)], d, n=6, tex="rock"); [j.cyl((x*.035, -.14, .01), .012, 0, .05, "#d8d4c8", 4, base=True) for x in (-1, 1)]; j.obj("jaw", hd, (0, -.13, -.07))
        legs(root, ((.17, -.26), (.18, .26)), .50, .25, .075, s, foot=paw(s, "vc", "#4a4e56"), hind=.14, tex="rock"); t = M(5); t.loft(tube([(0, 0, 0), (0, .24, -.10), (0, .46, -.06), (0, .60, .10)], [.06, .042, .030, .012], 6), d, tex="rock"); t._add([(-.07, .58, .08), (.07, .58, .08), (0, .74, .22)], [(0, 1, 2)], s); t.obj("tail", bo, (0, .38, .02))
        for x, n in ((1, "L"), (-1, "R")):
            w = M(6); w.smooth = 30; w.loft(tube([(0, 0, 0), (x*.24, .02, .34), (x*.52, .10, .50)], [.045, .036, .022], 5), d, tex="rock"); V = [(x*.52, .10, .49), (x*1.0, .22, .34), (x*.80, .46, .12), (x*.50, .50, -.02), (x*.12, .40, -.04), (0, .02, -.02), (x*.24, .02, .32)]; w._add(V, [(0, k, k+1) for k in range(1, 6)], [shade(s, .82+.09*(k % 2)) for k in range(5)], tex="rock"); w._add([(p[0], p[1]+.02, p[2]-.02) for p in V], [(0, k+1, k) for k in range(1, 6)], shade(d, .8), tex="rock"); w.obj("wing"+n, bo, (x*.14, -.16, .16))
        return root
    def slump():
        """A slope that got tired of lying down."""
        s = dye("#e6f0f7", "snow"); d = dye("#cbdce8", "snow"); r = dye("#6f727c", "rock"); root = empty_("root"); n_ = [0]
        def part(name, par, at, blocks, extra=None):
            m = M(len(name)*3); m.smooth = 50; m.aod = .4
            for (x, y, z), q, sc, c in blocks: m.ball((x, y, z), q, c, sc, 2, .05, tex="snow" if c != r else "rock")
            if extra: extra(m)
            return m.obj(name, par, at)
        hips = part("hips", root, (0, 0, .80), [((0, 0, -.1), .52, (1.15, 1, .8), d)]); torso = part("torso", hips, (0, 0, .14), [((0, .06, .44), .66, (1.18, .95, .98), s), ((.44, .05, .80), .36, (1, 1, .9), s), ((-.44, .05, .80), .36, (1, 1, .9), s), ((.1, .40, .5), .4, (1, .7, 1), d)], lambda m: [stoneball(m, p, q, r, (1, 1, 1), 5, 1) for p, q in (((.30, -.42, .55), .16), ((-.36, -.36, .30), .12), ((.0, .42, 1.0), .22), ((-.50, .1, 1.05), .13))]+[m.loft(tube([(.36, .22, .9), (.52, .3, 1.5)], [.045, .02], 5), DW), m.loft(tube([(.44, .26, 1.2), (.62, .20, 1.4)], [.02, .006], 4), DW)])
        part("head", torso, (0, -.12, 1.0), [((0, 0, .10), .30, (1.15, 1, .85), s), ((0, -.10, .28), .18, (1.3, .9, .5), d)], lambda m: [m.ball((x*.11, -.265, .12), .042, "#8fe4ff", mat="glow") for x in (-1, 1)]+[m.box((0, -.27, -.04), (.26, .06, .05), "#3a4a5a")])
        for k, x in (("R", -1), ("L", 1)):
            arm = part("arm"+k, torso, (x*.66, 0, .78), [((x*.05, 0, -.22), .27, (1, 1, 1.35), d)]); fore = part("fore"+k, arm, (x*.06, 0, -.48), [((0, 0, -.22), .32, (1, 1, 1.25), s), ((0, -.08, -.52), .26, (1.1, 1.1, .8), d)], lambda m: [m.cyl((.10*j, -.22, -.60), .04, .004, .24, ICE, 5, (130, 0, 0), base=True) for j in (-1, 0, 1)]); empty_("hand"+k, fore, (0, 0, -.5))
            leg = part("leg"+k, hips, (x*.28, 0, -.14), [((0, 0, -.14), .29, (1, 1, 1.1), s)]); part("shin"+k, leg, (0, 0, -.34), [((0, -.04, -.14), .30, (1.1, 1.2, .75), d)])
        return root
    def bat():
        c = "#6a5a62"; root = empty_("root"); m = M(); m.ball((0, 0, 0), .15, W, (.9, 1.25, 1), 2, .04, mat="body", tex="fur"); bo = m.obj("body", root, (0, 0, 1.0)); h = M(3); h.ball((0, -.04, .03), .105, W, sub=2, mat="body", tex="fur"); [h.loft([[(x*.03, -.03, .10), (x*.09, -.02, .08), (x*.06, .01, .09)], [(x*.085, -.02, .25), (x*.095, -.018, .245), (x*.09, -.01, .247)]], G, "body", tex="fur") for x in (-1, 1)]; [h.ball((x*.045, -.13, .055), .016, "#ffd23a", mat="glow") for x in (-1, 1)]; [h.cyl((x*.02, -.13, -.015), .007, 0, .035, "#f4efe0", 4, (180, 0, 0), base=True) for x in (-1, 1)]; h.obj("head", bo, (0, -.16, .06))
        for x, n in ((1, "L"), (-1, "R")): w = M(6); w.ao = .3; V = [(0, 0, .02), (x*.30, -.12, .10), (x*.62, -.02, .06), (x*.50, .16, .0), (x*.34, .10, .0), (x*.22, .20, -.01), (x*.05, .14, -.01)]; w._add(V, [(0, k, k+1) for k in range(1, 6)], G, "wing", tex="fur"); w._add([(p[0], p[1], p[2]-.012) for p in V], [(0, k+1, k) for k in range(1, 6)], D, "wing", tex="fur"); w.loft(tube([V[0], V[1], V[2]], [.016, .013, .005], 4), W, "body"); w.obj("wing"+n, bo, (x*.08, 0, .03))
        return root
    def ridge_drake():
        src = inspect.getsource(b.drake).replace("#a83a2c", "#7fa6c0").replace("#d8a45a", "#e4edf2").replace("#8a2a22", "#a9c8da").replace("#3a2220", "#2c4a60").replace("#4a2c28", "#3a5a70").replace("#2e1a18", "#203848").replace("#ffd83a", "#8ff0ff"); ns = dict(b.__dict__); exec(src, ns); return ns["drake"]()
    def dust_sheet():
        """Whatever was under the sheet left years ago. The sheet stayed."""
        c = dye("#dfe0e4", "cloth"); d = dye("#b9bcc6", "cloth"); root = empty_("root"); h = M(); h.ground = False; h.lathe([(.05, -.86), (.50, -.80), (.34, -.45), (.27, .10)], [d, c, c], 9); hi = h.obj("hips", root, (0, 0, 1.0)); t = M(); t.lathe([(.27, 0), (.31, .30), (.24, .52), (.10, .58)], [c, c, c], 9); [t.loft(tube([(.29*math.cos(a), .29*math.sin(a), .34), (.36*math.cos(a), .36*math.sin(a), -.10), (.42*math.cos(a), .42*math.sin(a), -.60)], [.05, .06, .03], 5), d, tex="cloth") for a in (.3, 1.5, 2.8, 4.0, 5.3)]; to = t.obj("torso", hi, (0, 0, .05))
        q = M(); q.ball((0, 0, .14), .22, c, (1, 1, 1.15), 2, .03, tex="cloth"); [q.ball((x, -.19, .17), .042, "#17151a", (1, .5, 1.5)) for x in (-.075, .075)]; q.ball((0, -.20, .04), .035, "#17151a", (1.3, .5, 1)); q.obj("head", to, (0, 0, .54))
        for k, x in (("R", -1), ("L", 1)): a = M(); a.loft(tube([(0, 0, 0), (x*.14, -.08, -.05), (x*.26, -.22, -.10)], [.10, .085, .05], 6), c, tex="cloth"); a.obj("arm"+k, to, (x*.24, 0, .40))
        return root
    def attic_spider(): return g["spider"]("#d8e4ec", "#8fb4cc", "attic_spider") if "spider" in g else None
    C.update(ibex=ibex, snow_bear=bear, snowling=snowling, gargoyle=gargoyle, slump=slump, bat=bat, ridge_drake=ridge_drake, attic_spider=attic_spider, dust_sheet=dust_sheet)
