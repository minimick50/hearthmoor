"""Ways in. Every one of them belongs where it is, and says something about what is underneath. They all face -y, and going in is always
drawn the same way: a passage that gets darker. dm_ is a dungeon. The rest are caves, cellars, and doors that have lost their houses."""
import math
def props(P, g):
    WO, DW, ST, DS = g["WOOD"], g["DWOOD"], g["STONE"], g["DSTONE"]; shade, mix, dye = g["shade"], g["mix"], g["dye"]; Vector, oval = g["Vector"], g["oval"]
    DK = "#0c090c"; IR = "#34343c"; WAX = "#efe2bc"; GOLD = "#d8b04a"; BRICK = "#96503c"; TURF = "#6b7c3a"; SNOW = "#e6ecf2"; SAND = "#dcb878"; ASH = "#54443e"
    def passage(m, w, h, y0, y1, side, floor, z=0.0, n=4):
        """Goes back from y0 to y1, and gets darker."""
        d = (y1-y0)/n
        for k in range(n):
            t = (k+.7)/n; y = y0+d*(k+.5); m.box((0, y, z+.025-.003*k), (w, d, .05), mix(floor, DK, t*.92)); m.box((0, y, z+h), (w+.1, d, .06), mix(side, DK, min(1, t+.25)))
            for x in (-1, 1): m.box((x*w/2, y, z+h/2), (.07, d, h), mix(side, DK, t))
        m.box((0, y1, z+h/2), (w+.1, .06, h+.05), DK)
    def steps(m, w, y0, z0, n, dy, dz, col):
        """Steps going down inside something with a kerb round it."""
        for k in range(n): m.box((0, y0+dy*(k+.5), (z0-dz*k)/2), (w, dy, z0-dz*k), mix(col, DK, .12+.8*k/n))
    def bank(m, col, parts, rough=.07): [m.ball((x, y, z), r, shade(col, .94+.05*(i % 3)), s, 2, rough) for i, (x, y, z, r, s) in enumerate(parts)]
    def boulders(m, col, pts, seed=3): [m.ball((x, y, z), r, shade(col, .88+.08*((i*5) % 4)), (1, .95, .95), 1, .15, rot=(i*40, i*25, i*70)) for i, (x, y, z, r) in enumerate(pts)]
    def arch(m, col, w, h, y, r=.34, n=8, big=0.0):
        """Loose stones round an opening."""
        pts = [(-(w/2+r*.55), y, .28*h/1.0*.6), ((w/2+r*.55), y, .28*h*.6)]
        for i in range(n): a = math.pi*i/(n-1); pts.append((math.cos(a)*(w/2+r*.55), y+.05*math.sin(i*3), h*.52+math.sin(a)*(h*.50+r*.35), r*(1+big*math.sin(a)+.12*math.sin(i*2.7))))
        boulders(m, col, [(p+(r*1.1,)) if len(p) == 3 else p for p in pts])
    def candle(m, x, y, z, h, r=.045, lit=True):
        m.cyl((x, y, z), r*1.5, r*1.2, .03, shade(WAX, .92), 8, base=True); m.cyl((x, y, z), r, r*.88, h, WAX, 8, base=True)
        if lit: m.box((x, y, z+h+r*1.0), (r*1.0, r*1.0, r*2.4), "#ffb040", (0, 0, 45), top=.12, mat="glow")
    def lamp(m, x, y, z, lit=True): m.cyl((x, y, z+.13), .075, .02, .07, IR, 6, base=True); m.cyl((x, y, z-.09), .055, .065, .21, "#ffcf70" if lit else "#5a6068", 6, base=True, mat="glow" if lit else "vc"); m.cyl((x, y, z-.12), .075, .07, .035, IR, 6, base=True)
    def board(m, x, y, z, w, h, lines, tilt=0, face="#c9a878", ink="#3a2a20", post=True):
        if post: m.box((x, y+.03, z/2), (.07, .07, z), DW, (0, tilt*.4, 0))
        m.box((x, y, z), (w, .05, h), face, (0, tilt, 0)); [m.box((x-w*.02, y-.03, z+h*.26-k*h*.24), (w*q, .015, h*.08), ink, (0, tilt, 0)) for k, q in enumerate(lines)]
    def pillar(m, x, y, z, r, h, col, n=10): m.cyl((x, y, z), r*1.45, r*1.3, h*.08, shade(col, .92), n, base=True); m.cyl((x, y, z+h*.08), r, r*.86, h*.80, col, n, base=True); m.cyl((x, y, z+h*.88), r*.9, r*1.45, h*.12, shade(col, .96), n, base=True)
    # ---------------------------------------------------------------- the eighteen
    def wax(m):
        """15. A cellar head in brick, and two hundred years of candle ends coming up out of it."""
        prof = [(-.95, 0), (.95, 0), (.95, 1.05), (-.95, .42)]; [m.poly(prof, .20, BRICK, pos=(x, 0, 0), rot=(0, 0, 90)) for x in (-.92, .92)]
        m.box((0, .92, .52), (1.7, .16, 1.04), shade(BRICK, .85)); m.box((0, -.90, .20), (1.7, .16, .40), BRICK); [m.box((x, .02, .75), (.26, 2.05, .07), "#b8a898", (18.4, 0, 0)) for x in (-.92, .92)]
        steps(m, .80, -.80, .40, 5, .30, .09, "#8c8478"); m.box((0, .84, .5), (.8, .04, .9), DK)
        a = 18.4
        m.box((-.42, .02, .74), (.80, 1.86, .06), WO, (a, 0, 0)); [m.box((-.42, y, .775+y*.333), (.80, .10, .03), IR, (a, 0, 0)) for y in (-.6, .6)]; m.ring((-.12, -.2, .74), .07, .014, IR, 8, 4)
        m.box((1.22, .05, .62), (.06, 1.80, .80), WO, (0, 26, 0)); [m.box((1.17, y, .62), (.04, .10, .78), IR, (0, 26, 0)) for y in (-.6, .6)]
        for x, y, z, r, s in ((.02, -.98, .30, .15, (1.3, .7, 1.6)), (.30, -1.02, .16, .19, (1.5, .9, .9)), (-.20, -1.00, .12, .16, (1.4, .9, .8)), (.62, -1.0, .24, .12, (1, .7, 1.7)), (.10, -1.16, .02, .30, (1.8, 1, .3)), (.0, .55, 1.0, .22, (1.8, 1, .5)), (-.55, .70, 1.02, .20, (1.5, 1, .5))): m.ball((x, y, z), r, shade(WAX, .93+.04*((x*10) % 2)), s, 1)
        for x, y, z, h in ((-.92, .80, 1.10, .34), (-.70, .92, 1.05, .22), (-.45, .90, 1.06, .46), (-.20, .93, 1.05, .18), (.05, .90, 1.06, .30), (.92, .80, 1.10, .20), (.92, -.80, .46, .26), (-.92, -.80, .46, .16), (.45, -1.10, .05, .20), (-.30, -1.16, .04, .30)): candle(m, x, y, z, h, .05)
        m.cyl((1.05, .92, 0), .05, .045, 2.35, DW, 6, base=True); m.box((.72, .92, 2.25), (.80, .06, .06), DW); m.box((.60, .92, 1.90), (.50, .05, .46), "#574271"); m.cyl((.60, .87, 1.78), .055, .05, .20, WAX, 8, base=True); m.ball((.60, .87, 2.04), .045, "#ffb040", (1, .7, 1.8), mat="glow"); [m.box((x, .92, 2.17), (.02, .02, .10), IR) for x in (.42, .78)]
    P["dm_wax"] = wax
    def drains(m):
        """20. A great clay pipe out of a bank, a grating that somebody has bent, and what comes out."""
        bank(m, TURF, ((0, .75, .55, 1.15, (1.25, .62, 1.05)), (-1.05, .55, .2, .75, (1, .9, .95)), (1.05, .55, .25, .72, (1, .9, .95)), (0, .5, 1.45, .62, (1.5, .75, .55))))
        R = ((.98, -.62), (1.02, -.50), (.98, -.42), (.98, .30)); C = "#a86848"
        for (r0, y0), (r1, y1) in zip(R, R[1:]): m.loft([[(math.cos(math.tau*i/14)*r, y, .92+math.sin(math.tau*i/14)*r) for i in range(14)] for r, y in ((r0, y0), (r1, y1))], shade(C, .95 if y1 > 0 else 1.05), caps=(False, False))
        m.loft([[(math.cos(math.tau*i/14)*r, -.62, .92+math.sin(math.tau*i/14)*r) for i in range(14)] for r in (.80, .98)], shade(C, 1.12), caps=(False, False))
        for k in range(4): m.loft([[(math.cos(-math.tau*i/14)*.80, y, .92+math.sin(-math.tau*i/14)*.80) for i in range(14)] for y in (-.62+k*.25, -.37+k*.25)], mix(C, DK, .30+.2*k), caps=(False, k == 3))
        m.box((0, -.30, .25), (.95, .85, .10), "#5f8a3a"); m.loft([[(math.cos(math.tau*i/12)*r*1.1+.05*math.sin(i*2), -1.02+math.sin(math.tau*i/12)*r*.42, z) for i in range(12)] for r, z in ((.92, .008), (.86, .035))], "#6f9a3e"); m.box((0, -.72, .16), (.62, .20, .22), "#7fae48", (14, 0, 0)); [m.ball((x, y, .05), s, "#a8d060", (1, 1, .6), 1) for x, y, s in ((-.4, -1.0, .06), (.2, -1.12, .08), (.5, -.95, .05))]
        for i, (x, b) in enumerate(((-.60, 0), (-.36, 0), (-.12, -16), (.14, 20), (.40, 4), (.62, 0))): m.box((x+b*.004, -.66-abs(b)*.006, .92), (.05, .05, 1.62*math.sqrt(max(.1, 1-(x/.95)**2))), IR, (abs(b)*.4, b, 0))
        m.box((0, -.67, 1.30), (1.5, .05, .06), IR); m.box((0, -.67, .50), (1.4, .05, .06), IR, (0, 5, 0))
        m.ball((-1.22, -.62, 1.16), .20, "#6f9a3e", (1, .8, .95), 1); [m.box((-1.22+x*.26, -.62, 1.22), (.22, .05, .10), "#6f9a3e", (0, x*-18, 0)) for x in (-1, 1)]; [m.ball((-1.22+x*.07, -.78, 1.20), .035, "#ffe060", (1, .6, 1), 1) for x in (-1, 1)]; m.box((-1.22, -.62, .50), (.07, .07, 1.05), DW)
        board(m, 1.24, -.72, .98, .58, .38, (.7, .5, .62), -7)
    P["dm_drains"] = drains
    def barrow(m):
        """30. A long barrow. Two of the stones have been given faces. They are not speaking to one another."""
        bank(m, TURF, ((0, 1.02, .30, 1.42, (1.12, .74, 1.05)), (-1.08, .30, .10, .92, (.62, 1.1, 1.15)), (1.08, .30, .10, .92, (.62, 1.1, 1.15)), (0, -.02, 1.62, .78, (1.45, 1, .42))), .05)
        passage(m, .92, 1.42, -.98, -.10, DS, "#5a5048"); S = "#8d8b84"
        for s in (-1, 1):
            m.box((s*.68, -1.0, .80), (.50, .44, 1.66), S, (0, s*-4, s*7), top=.86); x = s*.66
            m.box((x+s*.02, -1.24, 1.16), (.10, .10, .30), shade(S, 1.08), (0, s*-4, s*7), top=.6); [m.box((x+e*.13, -1.225, 1.27), (.10, .05, .05), DK, (0, e*s*12, 0)) for e in (-1, 1)]; [m.box((x+e*.13, -1.24, 1.34), (.15, .07, .045), shade(S, .8), (0, e*16, 0)) for e in (-1, 1)]; m.box((x, -1.225, .90), (.24, .05, .045), DK, (0, s*8, 0)); m.box((x, -1.22, .70), (.34, .10, .28), shade(S, 1.05), top=.7)
        m.box((0, -.96, 1.74), (2.05, .74, .36), shade(S, .95), (0, 2, 0), top=.90); m.ball((-.6, -.92, 1.93), .20, "#6b7c3a", (1.6, 1.2, .4), 1, .1); m.ball((.55, -.85, 1.92), .16, "#7a8a44", (1.5, 1.3, .4), 1, .1)
        for i, (x, y, h) in enumerate(((-1.42, -.62, .62), (1.42, -.58, .54), (-1.56, .05, .48), (1.58, .15, .60), (-1.45, .72, .52), (1.46, .82, .42))): m.box((x, y, h/2), (.34, .24, h), shade(S, .85+.05*(i % 3)), (i*4-8, i*5-10, i*31), top=.75)
    P["dm_barrow"] = barrow
    def mint(m):
        """35. A coal bunker. It is only coal. There is a sign that says so, twice."""
        B = "#7f4a3c"; m.poly([(-.80, 0), (.90, 0), (.90, 1.55), (-.80, 1.05)], .18, B, pos=(-.92, 0, 0), rot=(0, 0, 90)); m.poly([(-.80, 0), (.90, 0), (.90, 1.55), (-.80, 1.05)], .18, B, pos=(.92, 0, 0), rot=(0, 0, 90)); m.box((0, .86, .76), (1.7, .16, 1.5), shade(B, .85)); m.box((0, -.76, .93), (1.7, .14, .26), B)
        m.box((0, .04, 1.36), (2.24, 2.02, .09), "#4a4650", (16.4, 0, 0)); [m.box((x, .03, 1.42), (.05, 2.0, .05), "#3a3640", (16.4, 0, 0)) for x in (-1.0, -.5, 0, .5, 1.0)]; passage(m, 1.55, .80, -.76, .70, B, "#2a2628")
        m.box((-.02, -.98, 1.08), (1.5, .06, .64), WO, (62, 0, 0)); [m.box((x, -1.0, .78), (.05, .05, .80), DW, (-22, 0, 0)) for x in (-.62, .6)]
        C = "#26242c"
        for i in range(22): a = i*2.4; d = .13*math.sqrt(i); m.ball((-.1+math.cos(a)*d*1.35, -1.0+math.sin(a)*d*.55, .10+.17*max(0, 1-d*1.5)), .115+.03*(i % 3), shade(C, 1+.12*(i % 4)), (1, 1, .85), 1, .2, rot=(i*50, i*30, 0))
        for i, (x, y, z) in enumerate(((.25, -1.18, .20), (-.32, -1.20, .18), (.02, -1.10, .33), (.52, -1.05, .10), (-.62, -1.12, .08), (.12, -1.34, .05), (-.12, -1.36, .04))): m.cyl((x, y, z), .072, .072, .022, "#f2cf3d", 10, (50+i*17, i*40, 0))
        m.box((1.18, -.60, .30), (.62, .82, .30), DW, (-6, 0, 12), top=1.25); m.ball((1.18, -.60, .50), .34, "#b8a888", (.85, 1.1, .55), 1, .08); m.cyl((1.34, -.84, .42), .07, .07, .02, "#f2cf3d", 10, (20, 0, 0)); m.cyl((1.16, -1.10, .16), .16, .16, .06, IR, 10, (90, 0, 12)); [m.box((1.18+x*.24, -.02, .42), (.05, .60, .05), DW, (12, 0, 12)) for x in (-1, 1)]
        board(m, 0, -.86, 1.62, 1.02, .30, (.72, .5), 2, "#e8dcc0", post=False); m.cyl((.62, .60, 1.4), .13, .12, .8, "#6a3a30", 8, base=True); m.cyl((.62, .60, 2.2), .16, .16, .10, IR, 8, base=True)
    P["dm_mint"] = mint
    def choir(m):
        """40. The top of a chapel. The rest of it is further down than it used to be."""
        S = "#7f8a84"; T = (0, 7, 0); lean = lambda x, z: (x+z*.12, z-x*.12)
        m.loft([[(math.cos(math.tau*i/14)*r*1.28, -.05+math.sin(math.tau*i/14)*r*.92, z) for i in range(14)] for r, z in ((1.42, .006), (1.36, .030))], "#3c5a58"); m.loft([[(math.cos(math.tau*i/14+.3)*r*1.2, -.05+math.sin(math.tau*i/14+.3)*r*.9, z) for i in range(14)] for r, z in ((1.12, .028), (1.08, .040))], "#547a76")
        m.poly([(-1.05, -.2), (1.05, -.2), (1.05, .55), (0, 1.75), (-1.05, .55)], .26, S, pos=(0, -.55, 0), rot=T); m.poly([(-1.05, -.2), (1.05, -.2), (1.05, .55), (0, 1.75), (-1.05, .55)], .20, shade(S, .8), pos=(0, .86, 0), rot=T)
        for s in (-1, 1):
            x, z = lean(s*.58, 1.18); m.box((x, .15, z), (1.66, 1.62, .11), "#4a5560", (0, s*48.5+7, 0)); [m.box((lean(s*(.18+k*.34), 1.18+.56-(k*.385))[0], .15, lean(s*(.18+k*.34), 1.18+.60-(k*.385))[1]), (.06, 1.66, .05), "#3a444e", (0, s*48.5+7, 0)) for k in range(3)]; x, z = lean(s*1.0, .28); m.box((x, .15, z), (.16, 1.40, .75), S, T)
        m.box((lean(0, .55)[0], -.55, .50), (.80, .34, 1.0), DK, T); m.cyl((lean(0, 1.0)[0], -.55, 1.0), .40, .40, .34, DK, 12, (90, 7, 0))
        for i in range(9): a = math.pi*i/8; x, z = lean(math.cos(a)*.50, 1.0+math.sin(a)*.50); m.box((x, -.66, z), (.17, .22, .20), shade(S, 1.12+.05*(i % 2)), (0, 90-math.degrees(a)+7, 0))
        [m.box((lean(s*.50, z)[0], -.66, lean(s*.50, z)[1]), (.17, .22, .26), shade(S, 1.15-.05*k), T) for s in (-1, 1) for k, z in enumerate((.20, .48, .76))]; m.box((lean(.18, .55)[0], -.60, .62), (.07, .06, 1.1), DW, (0, 30, 0)); m.box((lean(-.16, .5)[0], -.62, .46), (.09, .06, .9), WO, (0, -42, 0))
        [m.box((lean(s*.24, 1.98)[0], -.45, lean(s*.24, 1.98)[1]), (.10, .16, .62), S, T) for s in (-1, 1)]; x, z = lean(0, 2.36); m.box((x, -.45, z), (.74, .30, .10), "#4a5560", T, top=.6); x, z = lean(0, 2.0); m.lathe([(.03, .18), (.10, .14), (.13, -.06), (.19, -.18), (.16, -.19)], "#c9a23a", 10, pos=(x, -.45, z), rot=(0, 16, 0)); x, z = lean(0, 2.56); m.box((x, -.45, z), (.05, .05, .36), GOLD, T); m.box((x, -.45, z+.05), (.22, .05, .05), GOLD, T)
        for i, (x, y) in enumerate(((-1.45, -.6), (-1.32, -.9), (1.38, -.72), (1.52, .1), (-1.5, .5), (1.2, -1.0), (-1.1, -1.02))): h = .7+.18*(i % 3); m.cyl((x, y, 0), .018, .010, h, "#7a8448", 4, (3*(i % 3-1), 5*(i % 2)-2, 0), base=True); m.cyl((x, y, h*.86), .036, .034, .16, "#5a3a22", 6, base=True)
        m.ball((.55, -.98, .05), .13, "#6a8a48", (1.4, 1, .2), 1); m.ball((-.62, -.92, .05), .16, "#6a8a48", (1.4, 1, .2), 1); m.ball((-.58, -.94, .11), .055, "#f0dce4", (1, 1, .8), 1)
    P["dm_choir"] = choir
    def baths(m):
        """50. The front of a bathhouse, in white and sea green. The water got out. Somebody has left a towel."""
        S = "#e2dac8"; T1 = "#3f8f98"; T2 = "#e8e4d6"
        m.box((0, .10, .07), (3.0, 1.95, .14), S); m.box((0, -.80, .05), (2.6, .5, .10), shade(S, .9))
        for i in range(11): m.box((-1.40+i*.28, -.90, .145), (.27, .14, .02), (T1, T2)[i % 2]); m.box((-1.40+i*.28, -.76, .145), (.27, .14, .02), (T2, T1)[i % 2])
        passage(m, 1.10, 1.62, -.30, .80, T1, "#7ab0ac", .14); [m.box((s*1.02, .30, .98), (.92, 1.20, 1.70), S) for s in (-1, 1)]
        for r in range(5):
            for c in range(3): [m.box((s*(.70+c*.30), -.315, .42+r*.30), (.27, .03, .27), (T1, T2, "#6fb3b0")[(r+c) % 3]) for s in (-1, 1)]
        [pillar(m, s*x, -.52, .14, .15, 1.72, S) for s in (-1, 1) for x in (.72, 1.36)]; m.box((0, -.36, 1.96), (3.1, .62, .22), S); m.box((0, .35, 1.94), (3.0, 1.2, .18), shade(S, .92)); m.box((0, -.68, 1.97), (2.9, .03, .11), T1)
        n = 9
        for i in range(n): a = math.pi*(i+.5)/n; m.poly([(0, 0), (math.cos(a-math.pi/n/2)*.92, math.sin(a-math.pi/n/2)*.72), (math.cos(a+math.pi/n/2)*.92, math.sin(a+math.pi/n/2)*.72)], .30, (S, "#cfe0da")[i % 2], pos=(0, -.36, 2.07))
        m.ball((0, -.54, 2.13), .13, T1, (1, .7, 1), 1)
        for x, y, z, s in ((-.25, -.40, 1.35, .22), (.18, -.52, 1.62, .27), (-.02, -.62, 1.98, .20), (.34, -.55, 2.30, .15)): m.ball((x, y, z), s, "#f4f8f8", (1.3, .8, .75), 1, .08)
        [m.box((x, -.98, .44), (.05, .05, .70), GOLD) for x in (-1.42, -.94)]; m.box((-1.18, -.98, .78), (.60, .05, .05), GOLD); m.box((-1.20, -1.01, .60), (.34, .07, .40), "#d86a5a"); m.box((-1.20, -1.05, .50), (.34, .02, .05), T2); m.ball((1.20, -.98, .24), .11, "#f0c84a", (1.2, .9, .8), 1); m.ball((1.29, -1.02, .36), .07, "#f0c84a", (1, 1, 1), 1); m.box((1.39, -1.05, .355), (.08, .05, .03), "#e87a2a")
    P["dm_baths"] = baths
    def lens(m):
        """55. The top of a glass house. The door is a lens, and whoever looks out of it is very large."""
        C = "#b06a3c"; GL = ("#a8d8dc", "#c4e8e6", "#8cc4cc", "#d8f0ec"); n = 12; lv = ((1.28, .02), (1.22, .50), (1.00, .98), (.62, 1.34), (.14, 1.52))
        for k, ((r0, z0), (r1, z1)) in enumerate(zip(lv, lv[1:])):
            for i in range(n):
                a, b = math.tau*i/n, math.tau*(i+1)/n; mid = (a+b)/2
                if k < 2 and math.sin(mid) < -.78: continue
                m._add([(math.cos(a)*r0, .12+math.sin(a)*r0*.92, z0), (math.cos(b)*r0, .12+math.sin(b)*r0*.92, z0), (math.cos(b)*r1, .12+math.sin(b)*r1*.92, z1), (math.cos(a)*r1, .12+math.sin(a)*r1*.92, z1)], [(0, 1, 2, 3)], GL[(i*3+k) % 4])
        for i in range(n):
            a = math.tau*i/n
            for (r0, z0), (r1, z1) in zip(lv, lv[1:]): m.loft([[(math.cos(a)*r+dx*math.sin(a)*.03+dy*math.cos(a)*.03, .12+math.sin(a)*r*.92-dx*math.cos(a)*.03+dy*math.sin(a)*.03, z) for dx, dy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for r, z in ((r0, z0), (r1, z1))], C)
        [m.ring((0, .12, z), r, .034, C, 24, 4, scale=(1, .92, 1)) for r, z in lv[:4]]; m.ball((0, .12, 1.62), .14, GOLD, (1, 1, 1.2), 1); m.cyl((0, .12, 1.72), .02, .02, .34, GOLD, 5, base=True); m.box((.12, .12, 1.98), (.34, .02, .12), GOLD, (0, 0, 0), top=.4)
        m.loft([[(math.cos(math.tau*i/20)*r, y, .74+math.sin(math.tau*i/20)*r) for i in range(20)] for r, y in ((.76, -.80), (.78, -1.18), (.62, -1.20), (.60, -.86))], [C, GOLD, shade(GOLD, .75)], caps=(False, False)); m.cyl((0, -.86, .74), .62, .62, .04, "#16262c", 20, (90, 0, 0))
        for r, y, c in ((.60, -1.00, "#5a9aa4"), (.47, -1.06, "#7cbcc4"), (.31, -1.10, "#a4dce0"), (.15, -1.13, "#d8f8f4")): m.cyl((0, y, .74), r, r, .05, c, 20, (90, 0, 0))
        m.box((-.20, -1.17, .98), (.20, .02, .08), "#ffffff", (0, -36, 0)); m.box((-.32, -1.16, .84), (.10, .02, .05), "#ffffff", (0, -56, 0)); m.cyl((.70, -1.20, .74), .05, .05, .10, IR, 8, (90, 0, 0)); m.box((.66, -1.24, .62), (.05, .04, .26), GOLD, (0, 14, 0))
        for x, y, z, r, s in ((-1.25, .35, .02, .62, (1.1, 1.3, .62)), (1.30, .25, .0, .58, (1.1, 1.3, .55)), (0, 1.12, .05, .85, (1.4, .6, .6)), (-.95, -.72, -.05, .40, (1.3, .9, .5)), (.98, -.74, -.06, .42, (1.3, .9, .5))): m.ball((x, y, z), r, SAND, s, 2, .05)
        [m.box((x, y, z), (.10, .04, h), "#b8e8ec", (18*s, 24*s, 40), top=.3) for x, y, z, h, s in ((1.35, -.80, .24, .52, 1), (1.50, -.66, .18, .38, -1), (-1.42, -.74, .20, .44, -1))]
    P["dm_lens"] = lens
    def garden(m):
        """65. Two trees with their heads together. Everything on them has its eyes shut."""
        G = "#3f6a30"; B = "#5a4232"; bank(m, G, ((0, 1.02, .45, 1.15, (1.25, .66, 1.15)), (-1.08, .30, .20, .78, (.72, 1, 1.1)), (1.08, .30, .20, .78, (.72, 1, 1.1)), (0, .10, 1.92, .66, (1.4, .9, .42))), .12); passage(m, 1.0, 1.72, -.62, .24, "#2f4a34", "#3f5a34")
        for s in (-1, 1):
            pts = [(s*1.02, -.62, -.05), (s*.86, -.70, .55), (s*.90, -.68, 1.15), (s*.66, -.72, 1.72), (s*.20, -.70, 2.05), (s*-.32, -.62, 2.22), (s*-.70, -.50, 2.30)]; rr = (.30, .21, .19, .165, .14, .10, .04)
            m.loft([oval(p, r, r, 8, 2, (0, 0, k*24)) for k, (p, r) in enumerate(zip(pts, rr))], lambda k, i: shade(B, .90+.10*((i+k) % 3))); [m.loft([oval(p, r, r, 5) for p, r in (((s*1.0, -.64, .10), .12), ((s*(1.0+dx*.6), -.64+dy*.6, .05), .08), ((s*(1.0+dx), -.64+dy, -.03), .03))], shade(B, .85)) for dx, dy in ((.42, -.12), (.10, -.42), (-.26, -.32))]
        for i, (x, y, z, c) in enumerate(((-.92, -.92, 1.02, "#c87aa8"), (.96, -.94, 1.30, "#8a7ac8"), (-.52, -.94, 1.92, "#e0a0b8"), (.46, -.95, 1.98, "#c87aa8"), (0, -.94, 2.24, "#e8c8d8"), (1.02, -.90, .70, "#e0a0b8"))):
            m.ball((x, y, z), .15, c, (1, .85, 1.25), 1); m.ball((x, y+.02, z-.13), .10, "#5a8a3a", (1.1, 1, .7), 1); [m.box((x+e*.055, y-.128, z+.01), (.065, .02, .016), "#4a2a3a", (0, e*-14, 0)) for e in (-1, 1)]
        for i, (x, y, r) in enumerate(((-1.30, -.70, 25), (1.32, -.66, -20), (-1.38, -.2, 60), (1.42, -.1, -70), (.72, -.98, 10), (-.70, -1.0, -10))): [m.box((x+math.sin(math.radians(q))*.16, y, .22), (.05, .10, .52), ("#5a8a3a", "#4a7a34")[(i+q) % 2], (0, q, r), top=.15) for q in (-44, -18, 8, 34)]
        board(m, 1.24, -1.02, .74, .52, .34, (.55,), 6, "#a88a5a")
    P["dm_garden"] = garden
    def glacier(m):
        """70. The ice has come open. It is a long way down, and blue all the way."""
        I = ("#cfe6f2", "#b8d8ea", "#e2f0f6", "#a4cce2")
        for i, (x, y, w, d, h, rx, ry, rz) in enumerate(((-1.12, .10, .92, 1.5, 2.35, 4, 9, 6), (1.10, .15, .96, 1.5, 2.15, 3, -11, -5), (-.72, .62, .9, .9, 2.75, 0, 5, 20), (.74, .66, .9, .9, 2.60, 0, -8, -24), (0, .95, 1.5, .5, 2.35, 0, 0, 3), (-1.46, -.42, .50, .6, 1.05, 8, 16, 20), (1.46, -.40, .52, .6, .95, 6, -18, -25), (-1.30, .85, .7, .7, 1.4, -8, 6, 35), (1.32, .85, .7, .7, 1.5, -8, -6, 15))): m.box((x, y, h/2-.08), (w, d, h), I[i % 4], (rx, ry, rz), top=.46)
        B = ("#7ab4d8", "#4a8cc0", "#2a649c", "#164070")
        for k in range(4): y = -.62+k*.26; w = .78-.10*k; m.box((0, y, .02), (w+.1, .27, .05), B[k]); [m.box((s*(w/2+.05), y, 1.0), (.10, .28, 2.0), B[k], (0, s*13, 0)) for s in (-1, 1)]
        m.box((0, .44, .95), (.62, .06, 1.9), "#08203c", top=.2); [m.box((x, -.66+.05*i, 1.95-.14*(i % 2)), (.07, .07, .42-.1*(i % 3)), I[2], (180, 0, i*30), top=.05) for i, x in enumerate((-.20, -.07, .06, .19))]
        for x, y, r, s in ((-1.05, -.82, .42, (1.5, .8, .45)), (1.02, -.86, .44, (1.5, .8, .45)), (0, 1.1, .7, (1.8, .7, .6)), (-1.55, .2, .4, (.8, 1.6, .6)), (1.58, .25, .4, (.8, 1.6, .6))): m.ball((x, y, .02), r, SNOW, s, 2, .05)
        m.ball((-.72, .55, 2.62), .34, SNOW, (1.2, 1.1, .45), 1, .06); m.ball((.76, .6, 2.48), .34, SNOW, (1.2, 1.1, .45), 1, .06); m.box((-.98, -1.02, .42), (.05, .05, .9), DW, (0, 8, 0)); m.box((-.92, -1.02, .80), (.40, .05, .05), "#8a9aa8", (0, -10, 0)); m.ring((-.80, -1.02, .10), .16, .025, "#c8a870", 10, 4)
    P["dm_glacier"] = glacier
    def kilns(m):
        """75. Two bottle kilns. One has been out for a century. The other has not been told."""
        def bottle(x, y, s, c, lit):
            m.lathe([(.86*s, 0), (.92*s, .35*s), (.88*s, .85*s), (.66*s, 1.35*s), (.38*s, 1.85*s), (.27*s, 2.35*s), (.33*s, 2.45*s), (.24*s, 2.45*s)], [c, shade(c, 1.06), c, shade(c, .92), shade(c, 1.04), IR, IR], 14, pos=(x, y, 0)); [m.ring((x, y, z*s), r*s, .035*s, IR, 16, 4) for z, r in ((.40, .935), (1.10, .80))]
        bottle(-.52, .22, 1.02, "#8a4a38", True); bottle(1.05, .42, .74, "#6a463e", False)
        x = -.52; m.box((x, -.62, .55), (.86, .50, 1.10), "#7a4234"); m.cyl((x, -.62, 1.08), .43, .43, .50, "#7a4234", 12, (90, 0, 0)); m.box((x, -.72, .46), (.58, .42, .92), "#3a0f06"); m.cyl((x, -.72, .92), .29, .29, .42, "#3a0f06", 12, (90, 0, 0)); m.box((x, -.92, .34), (.50, .06, .66), "#e8581a", mat="glow"); m.cyl((x, -.92, .68), .25, .25, .06, "#e8581a", 12, (90, 0, 0), mat="glow"); m.box((x, -.955, .26), (.34, .02, .46), "#ffb040", mat="glow"); m.box((x, -.95, .05), (.58, .16, .10), "#4a3a34")
        for i in range(7): a = math.pi*i/6; m.box((x+math.cos(a)*.37, -.90, .92+math.sin(a)*.37), (.15, .10, .16), ("#a85a44", "#94503e")[i % 2], (0, 90-math.degrees(a), 0))
        m.box((x-.62, -.88, .52), (.07, .56, 1.0), IR, (0, 0, 26)); m.box((x-.60, -.95, .62), (.05, .40, .06), "#5a5a64", (0, 0, 26)); m.ball((-.52, .22, 2.72), .20, "#8a7a78", (1.1, 1, .9), 1, .1); m.ball((-.40, .26, 3.02), .27, "#a09290", (1.1, 1, .8), 1, .1)
        for i, (px, py, s, c) in enumerate(((.42, -.72, 1, "#b8683c"), (.74, -.80, .8, "#c87a4a"), (.56, -.98, .62, "#a85a34"), (1.42, -.52, .9, "#b8683c"))): m.lathe([(.10*s, 0), (.18*s, .14*s), (.16*s, .30*s), (.09*s, .38*s), (.12*s, .43*s)], c, 9, pos=(px, py, 0), rot=(0, 0, 0) if i != 1 else (76, 0, 30))
        m.box((1.12, -.66, .10), (.62, .40, .20), "#8a4a38", (0, 0, 14)); m.box((1.08, -.68, .28), (.44, .36, .16), "#7a4234", (0, 0, 4))
    P["dm_kilns"] = kilns
    def clock(m):
        """80. A long-case clock. It is a very long case. It is five to, and has been for as long as anybody can remember."""
        W = "#6b3f24"; W2 = "#8a5530"; m.box((0, .06, .16), (1.72, 1.20, .32), shade(W, .85)); m.box((0, .06, .62), (1.50, 1.04, .62), W); m.box((0, -.475, .62), (1.10, .04, .40), W2); m.box((0, .06, .97), (1.64, 1.14, .10), W2)
        [m.box((s*.52, .06, 1.95), (.20, .90, 1.90), W) for s in (-1, 1)]; m.box((0, .48, 1.95), (1.0, .06, 1.9), shade(W, .7)); passage(m, .84, 1.86, -.36, .44, "#4a2c1a", "#5a3a24", 1.02, 3)
        m.cyl((.05, -.20, 2.62), .012, .012, 1.02, GOLD, 5, (0, 8, 0)); m.cyl((-.03, -.22, 2.02), .17, .17, .04, GOLD, 14, (90, 0, 0)); m.cyl((.22, -.12, 2.36), .06, .06, .34, GOLD, 9); m.box((-.62, -.72, 1.93), (.05, .82, 1.74), W2, (0, 0, -14)); m.box((-.655, -.72, 1.93), (.02, .58, 1.40), "#a8c8cc", (0, 0, -14)); m.ball((-.56, -1.06, 1.90), .04, GOLD)
        m.box((0, .06, 2.96), (1.66, 1.14, .12), W2); m.box((0, .06, 3.52), (1.50, 1.02, 1.02), W); [pillar(m, s*.70, -.46, 3.04, .065, .96, W2, 8) for s in (-1, 1)]; m.box((0, .06, 4.06), (1.74, 1.20, .12), W2)
        m.cyl((0, -.47, 3.53), .47, .47, .05, "#f2ead2", 24, (90, 0, 0)); m.ring((0, -.485, 3.53), .47, .035, GOLD, 24, 4, (90, 0, 0)); [m.box((math.sin(math.tau*k/12)*.39, -.505, 3.53+math.cos(math.tau*k/12)*.39), (.035, .015, .09 if k % 3 == 0 else .05), "#2a1a20", (0, math.degrees(math.tau*k/12), 0)) for k in range(12)]
        m.box((-.075, -.515, 3.66), (.035, .015, .30), "#2a1a20", (0, -30, 0)); m.box((-.03, -.52, 3.60), (.045, .015, .20), "#2a1a20", (0, -2, 0)); m.ball((0, -.52, 3.53), .035, GOLD)
        for s in (-1, 1): m.poly([(0, 0), (s*.80, 0), (s*.80, .10), (s*.42, .46), (s*.20, .40), (s*.12, .16)][::s], .20, W2, pos=(0, -.40, 4.12)); m.ball((s*.40, -.42, 4.58), .09, GOLD, (1, .8, 1), 1)
        m.ball((0, -.42, 4.36), .13, GOLD, (1, 1, 1.25), 1); m.cyl((0, -.42, 4.48), .02, .005, .24, GOLD, 5, base=True)
        m.box((0, -.72, .13), (.96, .34, .26), W2); m.box((0, -.98, .06), (1.06, .26, .12), W); m.box((0, -.56, .60), (.84, .16, .80), shade(W2, .92), (0, 0, 0)); m.box((0, -.60, 1.01), (.92, .30, .05), W2)
        for x, y, r, s in ((-.95, -.35, .30, (1.2, 1.5, .4)), (.98, -.25, .32, (1.2, 1.5, .4)), (0, .78, .5, (1.7, .7, .45))): m.ball((x, y, .02), r, SNOW, s, 2, .05)
        m.box((0, .06, 4.15), (1.60, 1.10, .07), SNOW, top=.9)
    P["dm_clock"] = clock
    def star(m):
        """85. It came down here. It is still down there, and it is still on."""
        R = "#2c2834"; n = 15
        for i in range(n): a = math.tau*i/n; q = .24+.09*math.sin(i*2.3); front = math.sin(a) < -.75; m.ball((math.cos(a)*1.22, .08+math.sin(a)*.92, .10 if front else .24), q*(.75 if front else 1.15), shade(R, .9+.12*(i % 3)), (1, 1, .9 if front else 1.25), 1, .16, rot=(i*33, i*21, i*60))
        for k, (r, c) in enumerate(((1.04, "#3a3048"), (.84, "#5a4680"), (.62, "#8a70c0"), (.40, "#c8b4f0"))): m.loft([[(math.cos(math.tau*i/16)*q, .08+math.sin(math.tau*i/16)*q*.75, .030+k*.012+d) for i in range(16)] for q, d in ((r, 0), (r*.97, .010))], c, mat="glow" if k > 1 else "vc")
        pts = []
        for i in range(10): a = math.pi/2+math.tau*i/10; q = .44 if i % 2 == 0 else .19; pts.append((math.cos(a)*q, math.sin(a)*q))
        m.loft([[(x, .08+y*.8, z) for x, y in pts] for z in (.075, .12)], "#fff6d0", mat="glow")
        for i, (x, y, h, rx, ry) in enumerate(((-1.02, .52, 1.15, -8, -16), (.98, .60, 1.42, -10, 14), (.15, .92, 1.75, -14, 4), (-.55, .86, 1.05, -12, -10), (1.38, -.05, .72, 0, 24), (-1.40, -.02, .62, 4, -26))): m.box((x, y, h/2-.05), (.26, .20, h), ("#cfc0f4", "#a890e0", "#e4dcfa")[i % 3], (rx, ry, i*35), top=.12); m.box((x*1.03, y+.02, h*.28), (.34, .27, h*.5), R, (rx, ry, i*35+20), top=.5)
        [m.box((s*.20-.55, -.55, .30), (.05, .05, 1.0), DW, (-32, 0, 0)) for s in (-1, 1)]; [m.box((-.55, -.80+k*.16, .10+k*.23), (.42, .05, .05), WO) for k in range(4)]; m.ring((.86, -.86, .08), .17, .028, "#c8a870", 12, 4)
        [m.ball((x, y, z), s, "#fff0b0", (1, 1, 1), 1, mat="glow") for x, y, z, s in ((-.3, .1, .8, .035), (.35, .0, 1.15, .028), (.05, .25, 1.5, .022), (-.1, -.2, .5, .025))]
    P["dm_star"] = star
    def hull(m):
        """90. The front half of a ship. There is a hole in it, and somebody inside is keeping a light on."""
        W = "#5e4632"; n = 11; R = []
        for k, (x, w, h, z) in enumerate(((-1.75, .80, 1.55, .0), (-1.05, .84, 1.62, .02), (-.30, .80, 1.72, .05), (.45, .64, 1.86, .12), (1.10, .38, 2.02, .24), (1.55, .07, 2.20, .42))): R.append([(x, .12+math.cos(q)*w, z+h-h*math.sin(q)**.8*.98) for q in [math.pi*i/(n-1) for i in range(n)]])
        m.loft(R, lambda k, i: shade(W, (.88, 1.0, .94, 1.08)[(i+k) % 4]), closed=False); m.loft([list(reversed([(x, y*.94+.01, z+.03) for x, y, z in r])) for r in R], shade(W, .55), closed=False)
        m.loft([[(x, y, z+dz) for y, dz in ((.12-w, .0), (.12-w-.05, .10), (.12-w+.04, .14))] for x, w, z in ((-1.75, .80, 1.55), (-1.05, .84, 1.64), (-.30, .80, 1.77), (.45, .64, 1.98), (1.10, .38, 2.26), (1.55, .07, 2.62))], "#8a6a3a", closed=False); m.box((1.66, .12, 1.45), (.13, .14, 2.45), "#4a3626", (0, 14, 0)); m.cyl((1.90, .12, 2.72), .07, .04, 1.3, DW, 7, (0, 62, 0))
        HX = -.62; m.loft([[(HX+math.cos(math.tau*i/11)*r*(1+.16*math.sin(i*2.9)), y, .74+math.sin(math.tau*i/11)*r*1.08*(1+.14*math.cos(i*3.7))) for i in range(11)] for r, y in ((.60, -.66), (.56, -.72))], DK); [m.box((HX+math.cos(a)*.60, -.75, .74+math.sin(a)*.66), (.13, .07, .40), shade(W, 1.15+.08*(i % 2)), (0, 90-math.degrees(a)+(i*23 % 30-15), 0), top=.3) for i, a in enumerate([math.tau*k/10 for k in range(10)])]
        [m.box((HX+x, -.70, .74), (.08, .10, 1.10), "#3a2a1e", (0, x*30, 0)) for x in (-.30, .26)]; lamp(m, HX+.02, -.80, .98); m.box((HX+.02, -.78, 1.20), (.02, .02, .16), IR)
        m.box((.62, -.60, 1.52), (.86, .05, .26), "#2f4a5a", (0, -9, 22)); [m.box((.34+k*.13, -.70+k*.055, 1.47+k*.02), (.075, .03, .12), "#e8d8a0", (0, -9, 22)) for k in range(5)]
        for i in range(12): x = -1.5+i*.27; m.ball((x, -.60+.045*i*(i > 6), .22+.05*(i % 3)), .06+.02*(i % 2), ("#c8c4b4", "#a8b0a0")[i % 2], (1, .7, 1), 1)
        for x, y, r, s in ((-1.3, -.72, .52, (1.5, .9, .42)), (.35, -.62, .55, (1.6, 1, .42)), (-.4, 1.0, .85, (1.9, .6, .55)), (1.35, .35, .5, (1.2, 1.2, .5))): m.ball((x, y, -.02), r, SAND, s, 2, .05)
        m.ball((-1.78, .12, .60), .62, "#1c1614", (.08, 1.1, 1.2), 2); [m.box((-1.80, .12+math.cos(a)*.70, .75-math.sin(a)*.66), (.10, .10, .34), W, (math.degrees(a)+90, 0, 0)) for a in (.2, .8, 1.57, 2.3, 2.9)]
    P["dm_hull"] = hull
    def court(m):
        """95. Steps down, railings, a lamp, and a pair of scales that has never been level."""
        S = "#8e8c96"; m.box((0, .92, .30), (2.3, .22, .60), S); [m.box((s*1.05, .02, .30), (.24, 2.0, .60), S) for s in (-1, 1)]; [m.box((s*1.05, .02, .63), (.32, 2.06, .08), shade(S, 1.1)) for s in (-1, 1)]; m.box((0, .92, .63), (2.42, .30, .08), shade(S, 1.1))
        for k in range(3): m.box((0, -1.14+k*.16, .10+.10*k), (1.86, .17, .20+.20*k), shade(S, 1.05-.03*k))
        steps(m, 1.86, -.70, .52, 5, .30, .10, S); m.box((0, .80, .32), (1.86, .04, .62), DK)
        for s in (-1, 1): [m.box((s*1.05, -.62+k*.25, .98), (.03, .03, .64), IR) for k in range(7)]; m.box((s*1.05, .12, 1.30), (.05, 1.70, .05), IR); [m.cyl((s*1.05, -.62+k*.25, 1.32), .03, .002, .10, IR, 5, base=True) for k in range(7)]
        [m.box((-.90+k*.225, .92, .98), (.03, .03, .64), IR) for k in range(9)]; m.box((0, .92, 1.30), (2.1, .05, .05), IR); [m.box((s*1.05, -.90, 1.05), (.34, .34, .92), S) for s in (-1, 1)]; [m.box((s*1.05, -.90, 1.54), (.44, .44, .10), shade(S, 1.1)) for s in (-1, 1)]
        for s in (-1, 1): m.cyl((s*1.05, -.90, 1.58), .035, .03, .55, IR, 6, base=True)
        lamp(m, -1.05, -.90, 2.25); lamp(m, 1.05, -.90, 2.25)
        N = 9; [m.box((math.cos(math.pi*(i+.5)/N)*1.05, -.90, 2.14+math.sin(math.pi*(i+.5)/N)*.52), (.36, .05, .05), IR, (0, math.degrees(math.atan2(math.cos(math.pi*(i+.5)/N)*.52, math.sin(math.pi*(i+.5)/N)*1.05)), 0)) for i in range(N)]
        m.box((0, -.90, 2.72), (.05, .05, .40), GOLD); m.box((0, -.90, 2.90), (.92, .05, .05), GOLD, (0, 9, 0)); m.ball((0, -.90, 2.98), .07, GOLD)
        for s, z in ((-1, 2.97), (1, 2.83)): [m.box((s*.44+dx, -.90, z-.17), (.012, .012, .32), GOLD, (0, dx*110, 0)) for dx in (-.07, .07)]; m.lathe([(.02, -.03), (.13, .0), (.15, .04)], GOLD, 10, pos=(s*.44, -.90, z-.35))
        m.box((0, -.92, 2.34), (.98, .05, .26), "#2a2430"); [m.box((-.34+k*.115, -.955, 2.34), (.06, .015, .13), "#d8d0b8") for k in range(7)]
    P["dm_court"] = court
    # The lamps go round the arch from left to right, and the last one is over the door. delves.gd has the same sum, and lights them.
    def place(i): a = math.pi*i/16; return (0, 2.86) if i == 17 else (-math.cos(a)*1.16, 1.30+math.sin(a)*1.14)
    def hearth(m):
        """100. A fireplace, as tall as a house, with a door where the fire would be. Eighteen lamps, and somebody has to light them."""
        S = "#6f6a70"; S2 = "#8a858a"; m.box((0, .35, 1.62), (3.0, 1.10, 3.24), S); m.poly([(-1.55, 3.2), (1.55, 3.2), (.72, 4.30), (-.72, 4.30)], 1.0, shade(S, .92), pos=(0, .38, 0)); m.box((0, .38, 4.62), (1.36, .96, .66), S); m.box((0, .38, 4.98), (1.56, 1.14, .14), S2); [m.cyl((x, .38, 5.04), .20, .17, .40, "#a05a40", 9, base=True) for x in (-.36, .36)]
        for r in range(8):
            for c in range(6):
                x = -1.25+c*.5+(.25 if r % 2 else 0)
                if abs(x) < 1.40 and (abs(x) > 1.30 or r*.42 > 2.75): m.box((x, -.21, .22+r*.40), (.44, .05, .34), shade(S, (.92, 1.08, 1.0)[(r*2+c) % 3]))
        m.box((0, -.26, 1.05), (1.56, .10, 2.10), "#1a1214"); m.cyl((0, -.26, 1.85), .78, .78, .10, "#1a1214", 20, (90, 0, 0)); D = "#3a2430"
        for k in range(5): x = -.56+k*.28; h = 2.0+.55*math.sqrt(max(0, 1-(x/.74)**2)); m.box((x, -.33, h/2), (.265, .08, h), shade(D, .95+.10*(k % 2)))
        [m.box((0, -.385, z), (1.36, .04, .10), IR) for z in (.42, 1.62)]; [m.ball((-.52+k*.26, -.41, z), .03, GOLD) for k in range(5) for z in (.42, 1.62)]; m.ball((0, -.40, 1.12), .16, "#c86a2a", (1, .5, 1.3), 1); m.ring((0, -.44, .98), .12, .022, GOLD, 12, 5, (90, 0, 0)); [m.ball((s*.055, -.475, 1.17), .024, "#ffd060", mat="glow") for s in (-1, 1)]
        for i in range(17): a = math.pi*(i+.5)/17; m.box((-math.cos(a)*.93, -.30, 1.42+math.sin(a)*.98), (.20, .16, .20), S2 if i % 2 else shade(S2, .92), (0, math.degrees(a)-90, 0))
        [m.box((s*.93, -.30, .10+k*.28), (.22, .16, .26), S2 if k % 2 else shade(S2, .92)) for s in (-1, 1) for k in range(5)]
        m.box((0, -.30, 3.24), (3.40, .52, .20), S2); m.box((0, -.32, 3.38), (3.20, .60, .08), shade(S2, 1.1)); [m.box((s*1.40, -.34, 2.95), (.30, .34, .44), S2, top=1.3) for s in (-1, 1)]; [m.box((s*1.42, -.32, 1.40), (.30, .24, 2.7), shade(S, 1.08)) for s in (-1, 1)]
        for i in range(18): x, z = place(i); m.box((x, -.36, z), (.045, .26, .035), IR); m.cyl((x, -.50, z+.07), .075, .02, .06, IR, 6, base=True); m.cyl((x, -.50, z-.11), .052, .062, .18, "#4e545c", 6, base=True); m.cyl((x, -.50, z-.135), .07, .066, .03, IR, 6, base=True)
        m.box((0, -.66, .06), (2.9, .72, .12), S2); m.box((0, -.60, .13), (2.4, .5, .06), shade(S2, .85)); [candle(m, x, -.36, 3.42, h, .045) for x, h in ((-1.3, .24), (-1.1, .15), (1.15, .30), (1.34, .18))]; m.box((.55, -.36, 3.55), (.34, .16, .26), "#574271"); m.lathe([(.05, 0), (.10, .08), (.07, .22), (.09, .28)], "#4f9a8a", 9, pos=(-.55, -.36, 3.42))
    P["dm_hearth"] = hearth
    def lamplit(m): m.cyl((0, 0, -.105), .056, .066, .17, "#ffc860", 6, base=True, mat="glow"); m.ball((0, 0, -.02), .040, "#fff4c0", (1, 1, 1.5), 1, mat="glow")
    P["dm_lamp"] = lamplit
    # ---------------------------------------------------------------- caves and cellars. These stand on one tile, and the hill is behind it
    def cave(m, stone, ground, side=None, floor="#5a5048", w=1.45, h=1.72, extra=()):
        """A hole in a hill, with the hill."""
        bank(m, ground, ((0, 1.02, .30, 1.45, (1.22, .52, 1.42)), (-1.28, .72, .05, .92, (.85, .85, 1.05)), (1.28, .72, .05, .92, (.85, .85, 1.0)), (-.55, 1.0, 1.35, .82, (1.1, .75, .80)), (.60, .95, 1.30, .80, (1.1, .75, .78)))+tuple(extra))
        passage(m, w, h, -.34, .28, side or shade(stone, .7), floor); m.box((0, .10, h+.16), (w+.5, .70, .26), shade(stone, .9))
        boulders(m, stone, [(-(w/2+.30), -.12, .26, .42), ((w/2+.30), -.12, .24, .44), (-(w/2+.26), -.16, .86, .36), ((w/2+.28), -.14, .90, .37), (-(w/2+.16), -.18, 1.42, .34), ((w/2+.17), -.18, 1.46, .33), (-.52, -.20, h+.18, .33), (.02, -.24, h+.27, .36), (.54, -.20, h+.16, .34), (-1.42, .20, .12, .40), (1.46, .16, .10, .38)])
    def sea_cave(m): cave(m, "#7f8890", "#a89a78", floor="#7a6a50"); [m.ball((x, y, .03), s, "#e8dcc8", (1.2, 1, .5), 1) for x, y, s in ((-.8, -.62, .07), (.3, -.60, .06), (.9, -.66, .05))]; m.box((-.5, -.58, .06), (.7, .09, .09), "#a08a68", (0, 0, 14))
    P["sea_cave"] = sea_cave
    def cove(m):
        cave(m, "#8a8478", "#7a8648", floor="#8a7550"); [m.box((x, -.44, .92), (.13, .13, 1.84), DW, (0, x*3, 0)) for x in (-.70, .70)]; m.box((0, -.44, 1.84), (1.75, .15, .15), DW); board(m, 0, -.53, 1.52, .86, .30, (.7, .5), 4, "#c9a878", post=False); [m.box((x, -.50, 1.72), (.02, .02, .14), IR) for x in (-.34, .34)]; lamp(m, .92, -.52, 1.42)
        for x, r in ((-1.18, .24), (-.92, .19)): m.cyl((x, -.66, 0), r*.86, r*.86, r*2.2, WO, 10, base=True); [m.ring((x, -.66, z*r), r*.90, .018, IR, 12, 4) for z in (.5, 1.7)]
    P["cove_mouth"] = cove
    def boards(m):
        """Boarded up, by somebody who meant it. Then boarded up again."""
        cave(m, "#77818a", "#6f7f48", floor="#4a5050")
        for i, (z, a, x) in enumerate(((.22, 3, 0), (.55, -6, .04), (.88, 5, -.03), (1.20, -3, .02), (1.52, 7, 0))): m.box((x, -.42-.03*(i % 2), z), (1.80, .07, .23), (WO, DW)[i % 2], (0, a, 0)); [m.ball((x+s*.78, -.47-.03*(i % 2), z-s*math.tan(math.radians(a))*.78), .026, IR) for s in (-1, 1)]
        m.box((.0, -.50, .85), (2.2, .06, .20), WO, (0, 40, 0)); m.box((0, -.55, 1.06), (.70, .03, .42), "#e8dcc0", (0, -4, 0)); [m.box((0, -.575, 1.16-k*.10), (.70*q, .012, .035), "#8a2f1f", (0, -4, 0)) for k, q in enumerate((.7, .5, .62))]
    P["sea_boards"] = boards
    def ice(m):
        cave(m, "#c4dcea", SNOW, "#4a8cc0", "#8ab8d4"); [m.box((-.60+k*.2, -.34, h/-2+1.72), (.075, .075, h), "#d8eef8", (0, 0, k*20), top=2.6) for k, h in enumerate((.34, .52, .26, .44, .30, .56, .32))]; [m.ball((x, y, .0), r, "#f0f5f9", (1.5, .9, .5), 2, .05) for x, y, r in ((-1.1, -.50, .36), (1.12, -.52, .34))]
    P["ice_mouth"] = ice
    def tube(m):
        cave(m, "#4a4044", ASH, "#6a2a18", "#8a3a1a"); m.box((0, .18, .40), (1.20, .05, .70), "#d8481a", mat="glow", top=.6); m.box((0, .13, .20), (.90, .05, .34), "#ffa030", mat="glow", top=.6); m.box((0, -.36, .035), (.30, .62, .05), "#e8581a", (0, 0, 8), mat="glow"); m.box((.05, -.60, .04), (.20, .40, .05), "#ffa030", (0, 0, -14), mat="glow")
        for i, (x, y, h) in enumerate(((-1.42, -.36, .62), (-1.62, -.12, .92), (-1.24, -.48, .36), (1.44, -.36, .74), (1.24, -.50, .42))): m.cyl((x, y, 0), .16, .15, h, ("#3a3438", "#464046")[i % 2], 6, base=True)
    P["tube_mouth"] = tube
    def cellar(m):
        """A stone kerb, steps, a rail to hold and a lamp to see by."""
        S = "#8a857c"; m.box((0, .62, .24), (1.36, .16, .48), S); [m.box((s*.62, .0, .24), (.16, 1.30, .48), S) for s in (-1, 1)]; [m.box((s*.62, .0, .50), (.22, 1.36, .06), shade(S, 1.12)) for s in (-1, 1)]; m.box((0, .62, .50), (1.46, .22, .06), shade(S, 1.12)); m.box((0, -.70, .07), (1.10, .18, .14), shade(S, 1.05)); m.box((0, -.60, .19), (1.10, .10, .38), S)
        steps(m, 1.08, -.55, .36, 5, .22, .07, S); m.box((0, .54, .24), (1.08, .03, .48), DK)
        for s in (-1, 1): [m.box((s*.62, y, .84), (.035, .035, .66), IR) for y in (-.55, 0, .60)]; m.box((s*.62, .02, 1.16), (.05, 1.24, .05), IR)
        m.box((0, .62, 1.16), (1.24, .05, .05), IR); [m.box((x, .62, .84), (.035, .035, .66), IR) for x in (-.21, .21)]; m.cyl((.62, .62, 1.16), .03, .025, .62, IR, 6, base=True); lamp(m, .62, .62, 1.90)
    P["stairs_down"] = cellar
    def crypt(m):
        """The lid has been pushed off. From which side is a question for later."""
        S = "#86857f"; m.box((0, .70, .28), (1.34, .16, .56), S); [m.box((s*.62, .05, .28), (.16, 1.46, .56), S) for s in (-1, 1)]; m.box((0, -.62, .22), (1.34, .16, .44), S); steps(m, 1.08, -.52, .40, 5, .23, .08, "#6a665e"); m.box((0, .61, .26), (1.08, .03, .52), DK); m.box((0, 0, .02), (1.6, 1.8, .04), shade(S, .8))
        m.box((.52, .22, .64), (1.20, 1.62, .13), shade(S, 1.08), (0, 5, 24)); m.box((.52, .22, .74), (.60, 1.20, .10), shade(S, .98), (0, 5, 24), top=.8); m.ball((.31, .70, .84), .16, shade(S, 1.05), (1, 1.1, .7), 1); m.box((.55, .16, .82), (.34, .16, .10), shade(S, 1.05), (0, 5, 24))
        for x, y, z, h in ((-.62, -.60, .46, .16), (-.62, .70, .57, .22), (-.48, .74, .57, .12), (.60, -.60, .46, .10)): candle(m, x, y, z, h, .04)
        m.box((-.86, -.30, .30), (.10, .34, .60), shade(S, .9), (0, -14, 6), top=.8); m.ball((-.80, -.64, .06), .10, "#d8d0b8", (1, 1.2, .9), 1); [m.box((-.80+s*.035, -.755, .07), (.035, .02, .035), DK) for s in (-1, 1)]
    P["way_crypt"] = crypt
    def spiral(m):
        """The Long Stair. It goes round, and down, and round."""
        S = "#8e8a92"; n = 14
        for i in range(n):
            a = math.tau*(i+.5)/n
            if 3.9 < a < 5.4: continue
            m.box((math.cos(a)*.78, .10+math.sin(a)*.78, .34), (.24, .38, .68), shade(S, (.92, 1.02, .97)[i % 3]), (0, 0, math.degrees(a))); m.box((math.cos(a)*.78, .10+math.sin(a)*.78, .71), (.32, .40, .08), shade(S, 1.14), (0, 0, math.degrees(a)))
        m.cyl((0, .10, .012), .72, .72, .02, DK, 18)
        for k in range(9): a = -math.pi/2-.30+k*.62; h = .50-.055*k; m.box((math.cos(a)*.40, .10+math.sin(a)*.40, h/2), (.62, .30, max(.03, h)), mix(S, DK, .08+.10*k), (0, 0, math.degrees(a)))
        m.cyl((0, .10, 0), .10, .09, 1.35, shade(S, 1.05), 8, base=True); m.ball((0, .10, 1.42), .14, GOLD, (1, 1, 1.1), 1); m.box((0, -.74, .07), (.86, .24, .14), shade(S, 1.05)); [m.cyl((s*.56, -.58, 0), .07, .06, 1.1, S, 8, base=True) for s in (-1, 1)]; [m.ball((s*.56, -.58, 1.14), .09, shade(S, 1.1), sub=1) for s in (-1, 1)]; board(m, .90, -.62, .92, .44, .32, (.6, .6, .6), 8)
    P["way_long"] = spiral
    def vault(m):
        """PRIVATE. WE MEAN IT. It was under a hay cart until quite recently."""
        m.box((0, 0, .06), (1.50, 1.50, .12), "#6a6258"); m.box((0, 0, .16), (1.26, 1.26, .10), DW); [m.box((s*.31, 0, .23), (.58, 1.18, .07), (WO, shade(WO, .9))[s > 0]) for s in (-1, 1)]; [m.box((s*.31, y, .28), (.58, .09, .03), IR) for s in (-1, 1) for y in (-.40, .40)]
        [m.ring((-.24+k*.12, .02*((k % 2)*2-1), .31), .065, .018, "#6d7076", 8, 4, (0, 90 if k % 2 else 0, 20)) for k in range(5)]; m.box((.02, -.10, .33), (.17, .12, .20), GOLD, (70, 0, 10)); m.ring((.02, .02, .33), .06, .018, GOLD, 8, 4, (90, 0, 0)); board(m, -.52, -.92, .72, .72, .40, (.62, .80), -5, "#e8dcc0", "#8a2f1f")
        for i in range(9): a = i*2.4; m.box((.55+math.cos(a)*.30, .62+math.sin(a)*.26, .16+.03*(i % 3)), (.52, .10, .09), ("#d8bd62", "#c8a84a")[i % 2], (0, (i % 3)*8-8, i*47))
    P["way_vault"] = vault
    def hole(m):
        """No caravans."""
        R = "#b0603c"; n = 11
        for i in range(n): a = math.tau*i/n; f = math.sin(a) < -.8; m.ball((math.cos(a)*.72, math.sin(a)*.66, .06 if f else .16), (.20 if f else .30)+.04*(i % 3), shade(R, .88+.10*(i % 3)), (1, 1, .85), 1, .16, rot=(i*40, i*30, i*20))
        m.cyl((0, 0, .03), .62, .62, .05, DK, 14); m.cyl((0, .04, .05), .46, .46, .03, "#1c1210", 12); [m.box((s*.18, .12, .52), (.06, .06, 1.10), DW, (-14, 0, 0)) for s in (-1, 1)]; [m.box((0, .12+(.10+z*.30-.52)*.25-.03, .10+z*.30), (.40, .05, .05), WO) for z in range(4)]; board(m, .86, -.62, .86, .62, .44, (.7,), 7, "#d8c090"); m.ball((.84, -.67, .80), .075, "#8a6a3a", (1.5, .3, .8), 1); m.ball((.84, -.67, .88), .045, "#8a6a3a", (1, .3, 1), 1); m.box((.95, -.67, .87), (.03, .02, .14), "#8a6a3a", (0, 20, 0))
    P["way_hole"] = hole
    def worm(m):
        """Something long came out of it."""
        for i in range(12): a = math.tau*i/12; f = math.sin(a) < -.75; m.ball((math.cos(a)*.88, .10+math.sin(a)*.74, .02 if f else .10), .36 if f else .50, shade(SAND, .97+.04*(i % 3)), (1, 1, .42 if f else .75), 1, .05)
        for k, (r, c) in enumerate(((.66, "#a8845a"), (.54, "#6a5038"), (.42, "#3a2c22"), (.30, DK))): m.cyl((0, .06, .06+k*.012), r, r, .02, c, 16, scale=(1, .84, 1))
        for i, a in enumerate((.5, 1.5, 2.5, 3.6, 5.5)): m.box((math.cos(a)*.66, .08+math.sin(a)*.56, .26), (.10, .05, .46), "#b8e8ec", (18*math.sin(a), -22*math.cos(a), i*40), top=.2)
        for k in range(6): m.ball((-.10+.16*math.sin(k*1.1), -.95-k*.20, -.02), .16-.012*k, shade(SAND, .92), (1.5, .8, .35), 1)
    P["way_worm"] = worm
    def frost(m):
        """The Frozen Gate. BRING AN AXE, it says."""
        I = ("#cfe6f2", "#b8d8ea", "#e2f0f6")
        for s in (-1, 1): m.box((s*.90, .10, 1.20), (.52, .62, 2.40), I[0], (0, s*-3, s*5), top=.80); m.box((s*1.24, .18, .62), (.46, .52, 1.24), I[1], (0, s*-12, s*24), top=.55); m.box((s*.33, -.06, 1.06), (.64, .12, 2.10), "#4a5a78"); [m.box((s*.33, -.13, z), (.62, .03, .10), IR) for z in (.42, 1.06, 1.72)]; m.ring((s*.10, -.17, 1.10), .09, .022, "#c8d4dc", 10, 4, (90, 0, 0))
        m.box((0, .08, 2.42), (2.10, .66, .44), I[2], (0, 2, 0), top=.86); m.box((.30, .10, 2.74), (.80, .46, .40), I[1], (0, -8, 12), top=.5); [m.box((-.66+k*.19, -.18, 2.16-h/2), (.07, .07, h), I[2], (0, 0, k*20), top=2.6) for k, h in enumerate((.30, .46, .24, .56, .34, .48, .26, .38))]
        for x, y, r, s in ((-.95, -.36, .44, (1.4, .9, .45)), (.90, -.34, .48, (1.4, .9, .42)), (0, -.42, .34, (1.8, .8, .22)), (0, .62, .8, (1.6, .6, .6)), (-.62, .10, 2.66, (1.5, 1, 1))): m.ball((x, y, .0 if y != .10 else 2.66), r if y != .10 else .22, SNOW, s if y != .10 else (1.7, 1.2, .5), 2, .05)
        m.box((.36, -.145, 1.40), (.36, .02, .30), "#e8dcc0", (0, 6, 0)); [m.box((.36, -.16, 1.47-k*.07), (.24, .01, .022), "#3a2a20", (0, 6, 0)) for k in range(3)]; m.box((-.28, -.16, .74), (.46, .05, .05), DW, (0, 52, 0)); m.box((-.42, -.17, .93), (.10, .06, .22), "#8a9aa8", (0, 52, 0))
    P["way_frost"] = frost
    def punt(m):
        """A place to wait, and a punt, and just enough water to float it."""
        ell = lambda rx, ry, z, k=0: [(.15+math.cos(math.tau*i/16)*rx*(1+.08*math.sin(i*1.9+k)), .55+math.sin(math.tau*i/16)*ry*(1+.08*math.cos(i*2.3+k)), z) for i in range(16)]
        m.loft([ell(1.62, 1.02, .008), ell(1.58, .98, .022)], "#26343a"); m.loft([ell(1.46, .86, .020, 1), ell(1.42, .82, .034, 1)], "#3f6a68"); m.loft([ell(1.0, .52, .032, 2), ell(.97, .50, .042, 2)], "#547f78")
        for i in range(6): m.box((-.62+i*.25, -.52, .16), (.23, .92, .06), shade(WO, .90+.05*(i % 3)))
        [m.cyl((x, y, 0), .065, .06, h, DW, 7, base=True) for x, y, h in ((-.72, -.12, .42), (.72, -.12, .42), (-.72, -.92, .30), (.72, -.92, 1.75))]; m.box((.52, -.92, 1.66), (.46, .06, .06), DW); m.lathe([(.02, .02), (.07, .0), (.09, -.10), (.13, -.17), (.11, -.18)], "#c9a23a", 9, pos=(.38, -.92, 1.60)); lamp(m, .72, -.92, 1.84); board(m, .72, -.99, 1.12, .42, .26, (.6, .4), 0, post=False)
        B = "#6b4e32"; hullr = lambda x, w, z0, z1: [(x, .55-w, z1), (x, .55-w*.82, z0), (x, .55+w*.82, z0), (x, .55+w, z1)]
        m.loft([hullr(-1.12, .28, .16, .36), hullr(-.80, .38, .08, .32), (hullr(.90, .38, .08, .32)), hullr(1.30, .28, .18, .38)], B, closed=False); m.loft([list(reversed([(x, .55+(y-.55)*.92, z+.03) for x, y, z in r])) for r in (hullr(-1.12, .28, .16, .36), hullr(-.80, .38, .08, .32), hullr(.90, .38, .08, .32), hullr(1.30, .28, .18, .38))], shade(B, .7), closed=False)
        [m.box((x, .55, .30), (.18, .74, .05), WO) for x in (-.55, .15, .80)]; m.box((-.98, .55, .33), (.34, .62, .05), WO); m.cyl((.2, .30, .42), .022, .022, 2.5, "#b59c69", 6, (0, 86, 6)); m.box((-.2, .62, .36), (.40, .30, .10), "#a83a2a", (0, 0, 8))
        for i, (x, y) in enumerate(((-1.45, .95), (-1.55, .55), (1.62, 1.05), (1.40, 1.30), (-1.1, 1.40), (.2, 1.50))): h = .8+.2*(i % 3); m.cyl((x, y, 0), .018, .010, h, "#7a8448", 4, (3*(i % 3-1), 5*(i % 2)-2, 0), base=True); m.cyl((x, y, h*.84), .036, .034, .17, "#5a3a22", 6, base=True)
        m.ball((1.30, .10, .05), .13, "#6a8a48", (1.4, 1, .2), 1); m.ball((1.08, -.02, .05), .10, "#6a8a48", (1.4, 1, .2), 1)
    P["punt"] = punt
    # ---------------------------------------------------------------- nine doors, and what is left of the houses
    def door(m, leaf, frame=DW, step=ST):
        m.box((0, 0, .06), (1.24, .84, .12), step); m.box((0, -.52, .03), (1.05, .30, .06), shade(step, .9)); [m.box((s*.53, 0, 1.18), (.15, .24, 2.16), frame) for s in (-1, 1)]; m.box((0, 0, 2.32), (1.36, .30, .17), frame); m.box((0, .02, 1.17), (.92, .09, 2.10), leaf)
        for x in (-.22, .22): [m.box((x, -.035, z), (.32, .02, h), shade(leaf, .84)) for z, h in ((1.72, .66), (.68, .72))]
        m.ring((0, -.07, 1.32), .09, .018, GOLD, 10, 4, (90, 0, 0)); m.ball((.36, -.06, 1.12), .045, GOLD, sub=1); m.box((0, -.035, 1.16), (.26, .015, .05), GOLD); m.box((0, -.24, .135), (.70, .34, .03), "#a88a5a")
    def stub(m, col, hs, w=.30, t=.30, tex=None, x0=.62):
        """What is left of the wall, on each side: heights going away from the door."""
        for s, hh in zip((-1, 1), hs):
            for k, h in enumerate(hh): m.box((s*(x0+w*(k+.5)), .03, h/2), (w+.01, t, h), shade(col, .93+.05*((k*2+(s > 0)) % 3)), (0, 0, 0), top=.97)
    def rubble(m, col, pts): [m.box((x, y, .07), (.26, .20, .15), shade(col, .9+.06*(i % 3)), (i*13 % 20, i*17 % 20, i*51)) for i, (x, y) in enumerate(pts)]
    def ivy(m, x, z0, z1, n, y=-.17, col="#4a7a34"): r = m.rng; [m.box((x+r.uniform(-.14, .14), y, z0+(z1-z0)*k/n), (.13, .03, .12), shade(col, r.uniform(.85, 1.2)), (0, r.uniform(-50, 50), 0), top=.4) for k in range(n)]
    def pot(m, x, y, c="#b8683c", f=("#c86a9a", "#e0a0c0")): m.cyl((x, y, 0), .11, .15, .24, c, 9, base=True); m.ball((x, y, .27), .13, "#4a7a34", (1, 1, .7), 1, .15); [m.ball((x+math.cos(a)*.08, y+math.sin(a)*.08, .36+.05*(i % 2)), .045, f[i % 2], sub=1) for i, a in enumerate((0, 1.6, 3.1, 4.7))]
    def d_vale(m): door(m, "#3f6a5a"); stub(m, "#8c8880", ((1.35, .95, .42), (.80, .30))); ivy(m, -.82, .2, 1.7, 26); ivy(m, -.50, 1.5, 2.4, 10); pot(m, .82, -.40); m.cyl((-.42, -.44, .06), .05, .05, .20, "#f4f4ee", 8, base=True); rubble(m, "#8c8880", ((1.42, -.2), (1.30, .28), (-1.52, -.24)))
    def d_tallow(m): door(m, "#a03a34", "#2f2a30"); stub(m, "#96503c", ((1.75, 1.70, 1.15), (1.30, .62))); m.box((-.98, -.13, 1.16), (.44, .05, .60), "#e8e0cc"); m.box((-.98, -.16, 1.16), (.36, .03, .52), "#f0c860", mat="glow"); m.box((-.98, -.18, 1.16), (.03, .02, .54), "#e8e0cc"); m.box((-.98, -.18, 1.16), (.38, .02, .03), "#e8e0cc"); m.cyl((.78, -.16, 0), .05, .05, 1.6, IR, 7, base=True); m.box((.78, -.20, .08), (.10, .18, .10), IR); lamp(m, .60, -.30, 1.95); rubble(m, "#96503c", ((1.36, -.22), (1.2, -.42), (-1.62, .1)))
    def d_greyoak(m):
        door(m, "#6a5a34", "#4a3a26", "#6f7a58")
        for s, hh in ((-1, (1.5, 1.2, .8, .5)), (1, (1.0, .7, .7))): [m.cyl((s*(.62+w/2), .03, .12+k*.22), .115, .115, w, shade("#6b4a2b", .9+.08*(k % 3)), 8, (0, 90, 0)) for k, w in enumerate(hh)]
        [m.ball((x, y, z), r, "#6a8a3a", (1.4, 1, .4), 1, .1) for x, y, z, r in ((-.95, 0, .86, .18), (.85, .0, .68, .16), (0, 0, 2.44, .24), (-1.7, .05, .2, .16))]
        for x, y, h in ((.95, -.42, .20), (1.10, -.34, .13), (-.86, -.42, .16)): m.cyl((x, y, 0), .035, .03, h, "#efe6d0", 7, base=True); m.ball((x, y, h), .09, "#c8483a", (1, 1, .6), 1)
    def d_east(m):
        door(m, "#d0a03a", "#5b3d25"); stub(m, "#e2d6ba", ((1.55, 1.05), (1.80, 1.45, .70))); [m.box((x, -.14, h/2), (.08, .05, h), DW) for x, h in ((-.92, 1.2), (.92, 1.6), (1.22, 1.1))]; m.box((.95, -.14, .82), (.66, .05, .07), DW); m.box((1.05, -.14, .42), (.62, .05, .06), DW, (0, 40, 0)); ivy(m, .74, .2, 2.1, 22, -.19, "#5a8a3a"); r = m.rng; [m.ball((.74+r.uniform(-.14, .14), -.21, .4+k*.22), .055, ("#e87a8a", "#f4c0c8")[k % 2], sub=1) for k in range(8)]; pot(m, -.82, -.40, f=("#f0c84a", "#e88a3a")); rubble(m, "#cdbf9f", ((-1.35, -.2), (1.65, -.22)))
    def d_ash(m):
        C = "#2f2a2c"; door(m, "#3a3236", C, "#6a625e"); [m.box((s*x, .02, h/2), (.13, .13, h), C, (4*s, 5*s, 10)) for s, x, h in ((-1, .85, 1.5), (-1, 1.25, .7), (1, .90, .95), (1, 1.35, 1.75))]; m.box((-1.05, .02, 1.05), (.75, .10, .12), C, (0, 24, 0)); m.box((1.10, .02, .85), (.70, .10, .12), C, (0, -32, 0))
        [m.box((x, -.06, z), (.02, .02, h), "#e8581a", (0, a, 0), mat="glow") for x, z, h, a in ((-.2, .5, .5, 20), (.12, 1.5, .4, -30), (.30, .8, .34, 14), (-.28, 1.8, .3, -12))]; m.ball((-1.0, -.22, .02), .34, "#54484a", (1.4, .8, .35), 1, .1); m.ball((1.1, -.20, .02), .30, "#54484a", (1.4, .8, .35), 1, .1)
    def d_gull(m):
        door(m, "#3f6a9a", "#e8e4d8"); r = m.rng
        for s, hh in ((-1, (1.6, 1.35, 1.5, .8)), (1, (1.2, 1.4, .6))): [m.box((s*(.73+k*.21), .03, h/2), (.19, .07, h), shade("#dcd8cc", .92+.05*(k % 3)), (0, r.uniform(-3, 3), 0)) for k, h in enumerate(hh)]; m.box((s*.95, .08, .62), (.75, .06, .10), "#a8a496")
        m.ring((-.98, -.10, 1.02), .24, .065, "#e8e4d8", 14, 6, (90, 0, 0)); [m.ring((-.98, -.10, 1.02), .24, .070, "#c8483a", 14, 6, (90, a, 0), arc=.12) for a in (0, 90, 180, 270)]; [m.ball((x, y, .05), s, "#f0dcc8", (1.2, 1, .6), 1) for x, y, s in ((.80, -.38, .08), (.95, -.30, .06), (-.80, -.40, .07))]; m.box((1.05, -.18, .10), (.8, .12, .12), "#a08a68", (0, 0, 12))
    def d_key(m):
        door(m, "#e0823a", "#7a5a34", SAND); [m.cyl((s*x, .05, 0), .09, .08, h, "#a8845a", 8, base=True) for s, x, h in ((-1, .78, 1.9), (-1, 1.18, 1.1), (1, .80, 1.6), (1, 1.20, 2.0))]; [m.cyl((s*.98, .05, z), .05, .05, .60, "#8a6a42", 7, (0, 90+a, 0)) for s, z, a in ((-1, .9, 14), (1, 1.2, -10), (1, .6, 6))]
        [m.box((-.62+k*.155, -.18, 2.44-.03*(k % 2)), (.15, .72, .05), ("#c8a84a", "#b8963a")[k % 2], (26, 0, k*3-12)) for k in range(9)]; [m.box((1.2+math.cos(a)*.30, .05+math.sin(a)*.30, 1.98), (.62, .15, .03), "#4a8a3a", (0, 24, math.degrees(a))) for a in (.3, 1.6, 2.9, 4.2, 5.4)]; m.ball((-.86, -.40, .12), .13, "#6a4a2a", sub=1); m.ball((-.70, -.48, .10), .11, "#7a5a34", sub=1)
    def d_frost(m):
        door(m, "#7ab0cc", "#5a6a7a", "#dce8f0")
        for s, hh in ((-1, 4), (1, 3)): [m.box((s*(.80+c*.36), .05, .17+r*.33), (.35, .36, .32), ("#e2ecf4", "#d0e0ec", "#eef4f8")[(r+c) % 3]) for r in range(hh) for c in range(max(1, 2-(r > 1)))]
        [m.box((-.5+k*.2, -.13, 2.24-h/2), (.055, .055, h), "#d8eef8", (0, 0, k*20), top=2.6) for k, h in enumerate((.22, .36, .18, .30, .40, .20))]; m.ball((0, 0, 2.44), .30, SNOW, (2.2, .8, .4), 2, .05); m.ball((-1.0, -.34, .0), .34, SNOW, (1.4, .9, .5), 2, .05); m.ball((.98, -.32, .0), .32, SNOW, (1.4, .9, .5), 2, .05)
    def d_cinder(m):
        door(m, "#6a2a24", "#2f2a30", "#4a4246"); [m.cyl((s*x, y, 0), .17, .16, h, ("#3a3438", "#464046")[i % 2], 6, base=True) for i, (s, x, y, h) in enumerate(((-1, .82, .05, 1.6), (-1, 1.10, .10, 1.05), (-1, 1.36, -.02, .55), (1, .82, .08, 1.15), (1, 1.12, .0, 1.75), (1, 1.42, .10, .70)))]; m.box((0, .075, .16), (.90, .02, .10), "#ffa030", mat="glow"); [m.box((x, -.62, .03), (.36, .06, .04), "#e8581a", (0, 0, a), mat="glow") for x, a in ((-.6, 18), (.7, -24))]
    for n, f in dict(vale=d_vale, tallow=d_tallow, greyoak=d_greyoak, east=d_east, ash=d_ash, gull=d_gull, key=d_key, frost=d_frost, cinder=d_cinder).items(): P["old_door_"+n] = f
    # ---------------------------------------------------------------- the way out of the Unders, what they are lit by, and what is on the floor by the boss
    def rope(m):
        """Orla's rope, with knots in it, in the daylight from a hole that she will have made. And a biscuit."""
        n = 20; m.loft([[(math.cos(math.tau*i/n)*r, .10+math.sin(math.tau*i/n)*r, z) for i in range(n)] for r, z in ((.98, .03), (.72, 2.2), (.50, 4.7))], "#ffffff", mat="beam", caps=(False, False))
        pts = [(.05*math.sin(k*.9), .10+.04*math.cos(k*1.3), .12+k*.24) for k in range(20)]; m.loft([oval(p, .030, .030, 6) for p in pts], "#c8a870"); [m.ball((p[0], p[1], p[2]), .062, "#b59458", (1, 1, .85), 1) for p in pts[2:20:3]]
        [m.ring((.16+.03*k, .02, .05+k*.05), .22-.02*k, .030, ("#c8a870", "#b59458")[k % 2], 14, 4) for k in range(3)]
        for i, (x, y, r) in enumerate(((-.82, .30, .20), (-.62, .62, .15), (.70, .66, .22), (.95, .28, .13), (-.95, -.12, .11), (.40, .86, .12))): m.ball((x, y, r*.45), r, shade("#8f8b84", .9+.08*(i % 3)), (1, 1, .75), 1, .18)
        m.cyl((-.52, -.42, 0), .17, .17, .22, "#a83a3a", 14, base=True); m.ring((-.52, -.42, .21), .17, .014, GOLD, 14, 4); m.cyl((-.52, -.42, .03), .175, .175, .05, "#e8d8b0", 14, base=True); m.cyl((-.30, -.62, .10), .175, .175, .045, "#a83a3a", 14, (64, 0, 24)); m.cyl((-.50, -.44, .205), .075, .075, .025, "#c98d48", 12, (14, 6, 0), base=True); [m.ball((-.50+dx, -.44+dy, .238), .012, "#4a2a18", sub=1) for dx, dy in ((-.03, .01), (.02, .03), (.01, -.03))]
        lamp(m, .52, -.40, .16)
    P["dl_rope"] = rope
    def way_up(m):
        """A ladder, and at the top of it, weather."""
        n = 20; m.loft([[(math.cos(math.tau*i/n)*r, .16+math.sin(math.tau*i/n)*r, z) for i in range(n)] for r, z in ((.94, .03), (.70, 2.2), (.48, 4.7))], "#ffffff", mat="beam", caps=(False, False))
        [m.box((x, .16, 1.55), (.08, .08, 3.2), WO, (-9, 0, 0)) for x in (-.27, .27)]; [m.box((0, -.07+k*.055, .22+k*.36), (.52, .06, .06), DW) for k in range(9)]; [m.ring((x, -.02, .52), .055, .018, "#c8a870", 8, 4, (0, 90, 0)) for x in (-.27, .27)]
        for i, (x, y, r) in enumerate(((-.78, .40, .20), (.72, .52, .22), (.88, .05, .13), (-.90, -.02, .12), (-.40, .86, .15), (.30, .92, .12))): m.ball((x, y, r*.45), r, shade("#8f8b84", .9+.08*(i % 3)), (1, 1, .75), 1, .18)
        for x, y, h in ((-.60, .10, .26), (.56, .20, .22), (-.48, .52, .30), (.44, .70, .24)): [m.box((x+math.sin(math.radians(q))*.07, y, h*.5), (.03, .05, h), ("#5a8a3a", "#6f9a44")[(q//10) % 2], (0, q, q*3), top=.2) for q in (-30, 0, 26)]
    P["way_up"] = way_up
    def light(stand, shell, core, kind):
        def f(m):
            if kind == "jar":
                m.cyl((0, 0, 0), .22, .16, .08, stand, 8, base=True); m.cyl((0, 0, .08), .045, .04, 1.05, stand, 7, base=True); m.cyl((0, 0, 1.13), .17, .19, .05, stand, 8, base=True); m.lathe([(.13, 0), (.19, .05), (.20, .26), (.13, .34), (.14, .38)], core, 12, pos=(0, 0, 1.18), mat="glow"); m.cyl((0, 0, 1.55), .16, .13, .06, stand, 9, base=True); m.ring((0, 0, 1.70), .09, .014, stand, 10, 4, (90, 0, 0)); [m.box((math.cos(a)*.20, math.sin(a)*.20, 1.36), (.02, .02, .36), shell) for a in (0, 1.57, 3.14, 4.71)]
            else:
                for i, (x, y, h, rx, ry) in enumerate(((0, 0, 1.35, 0, 3), (.20, .05, .85, -6, 20), (-.20, .06, .95, -5, -18), (.05, -.18, .60, 18, 4), (-.10, .22, .70, -20, -6))): m.box((x, y, h/2-.03), (.22-.02*i, .19-.02*i, h), (core, shell)[i % 2], (rx, ry, i*40), top=.12, mat="glow" if i % 2 == 0 else "vc")
                [m.ball((math.cos(a)*.34, math.sin(a)*.30, .04), .13, stand, (1, 1, .7), 1, .15) for a in (.4, 1.7, 3.0, 4.4, 5.5)]
        return f
    P["lt_honey"] = light("#6a4a2c", "#8a5a24", "#ffb030", "jar"); P["lt_drowned"] = light("#4a5a5a", "#2f4a4a", "#7fe8d8", "jar"); P["lt_star"] = light("#2c2834", "#a890e0", "#e0d0ff", "crystal"); P["lt_ice"] = light("#cfe0ea", "#9cc8e4", "#d8f4ff", "crystal")
    # Floors. Flat, under everybody's feet, about six tiles across. Each layer is a little higher than the one before.
    def floor(draw):
        def f(m):
            m.ao = 0; m.smooth = 0; m.grad = (1, 1); st = [0.006, None]; m.hold = False
            def up(c=None):
                if not m.hold and (c is None or c != st[1]): st[0] += .0014
                st[1] = c; return st[0]
            def shape(pts, c): z = up(c); m._add([(x, y, z) for x, y in pts], [tuple(range(len(pts)))], c)
            def disc(r, c, n=28, x=0, y=0, k=1.0): shape([(x+math.cos(math.tau*i/n)*r, y+math.sin(math.tau*i/n)*r*k) for i in range(n)], c)
            def ring(r0, r1, c, n=36, cut=0):
                z = up()
                for i in range(n):
                    if cut and i % cut == 0: continue
                    a, b = math.tau*i/n, math.tau*(i+1)/n; m._add([(math.cos(a)*r0, math.sin(a)*r0, z), (math.cos(a)*r1, math.sin(a)*r1, z), (math.cos(b)*r1, math.sin(b)*r1, z), (math.cos(b)*r0, math.sin(b)*r0, z)], [(0, 1, 2, 3)], c if isinstance(c, str) else c[i % len(c)])
            def bar(x0, y0, x1, y1, w, c, w1=None):
                l = math.hypot(x1-x0, y1-y0) or 1; nx, ny = -(y1-y0)/l, (x1-x0)/l; e = w if w1 is None else w1; shape([(x0-nx*w/2, y0-ny*w/2), (x0+nx*w/2, y0+ny*w/2), (x1+nx*e/2, y1+ny*e/2), (x1-nx*e/2, y1-ny*e/2)][::-1], c)
            def spoke(a, r0, r1, w, c, w1=None): bar(math.cos(a)*r0, math.sin(a)*r0, math.cos(a)*r1, math.sin(a)*r1, w, c, w1)
            def star(n, r0, r1, c, turn=0.0): shape([(math.cos(turn+math.pi*i/n)*(r1 if i % 2 == 0 else r0), math.sin(turn+math.pi*i/n)*(r1 if i % 2 == 0 else r0)) for i in range(2*n)], c)
            draw(m, shape, disc, ring, bar, spoke, star)
        return f
    T_ = math.tau; UP = math.pi/2
    def f15(m, shape, disc, ring, bar, spoke, star): ring(2.75, 3.05, "#d8c8a0", 40); [spoke(T_*k/18, 1.75, 2.65 if k % 2 else 2.35, .16, "#c8a860", .03) for k in range(18)]; disc(1.6, "#8a6a50"); disc(1.5, "#e8dcb8"); shape([(0, 1.25), (-.42, .45), (-.62, -.25), (-.40, -.90), (0, -1.12), (.40, -.90), (.62, -.25), (.42, .45)], "#e08a34"); shape([(0, .72), (-.24, .12), (-.32, -.36), (0, -.88), (.32, -.36), (.24, .12)], "#f8d060")
    def f20(m, shape, disc, ring, bar, spoke, star): [spoke(T_*k/4+.78, 1.2, 3.1, .55, "#4f6a30", .34) for k in range(4)]; [spoke(T_*k/4+.78, 1.2, 3.0, .30, "#7fae48", .16) for k in range(4)]; disc(1.75, "#4a4842"); disc(1.55, "#7a766c"); disc(1.35, "#14100e"); [bar(-math.sqrt(1.82-x*x), x, math.sqrt(1.82-x*x), x, .13, "#6a665e") for x in (-.95, -.57, -.19, .19, .57, .95)]; bar(0, -1.34, 0, 1.34, .16, "#7a766c"); disc(.30, "#6f9a3e", 12, .5, -.4); disc(.20, "#6f9a3e", 12, -.6, .5)
    def f25(m, shape, disc, ring, bar, spoke, star):
        m.hold = True; C = ("#d8932a", "#b8741c", "#e8ac40", "#8a5414", "#f0c050")
        for q in range(-4, 5):
            for r in range(-4, 5):
                if abs(q+r) > 4 or (q*3+r*5) % 11 == 0 and abs(q)+abs(r) > 3: continue
                x, y = .58*math.sqrt(3)*(q+r/2)*.78, .58*1.5*r*.78; shape([(x+math.cos(T_*k/6+UP)*.41, y+math.sin(T_*k/6+UP)*.41) for k in range(6)], C[(q*2+r*3) % 5])
        m.hold = False; shape([(math.cos(T_*k/6+UP)*.26, math.sin(T_*k/6+UP)*.26) for k in range(6)], "#fff0b0")
    def f30(m, shape, disc, ring, bar, spoke, star):
        ring(2.85, 3.05, "#8d8b84", 40, 5)
        for arm in range(3):
            for k in range(26): m.hold = True; a = arm*T_/3+k*.34; r = .25+k*.045; cx, cy = math.cos(arm*T_/3+UP)*1.32, math.sin(arm*T_/3+UP)*1.32; shape([(cx+math.cos(a)*r+math.cos(q)*.085, cy+math.sin(a)*r+math.sin(q)*.085) for q in (0, 1.26, 2.51, 3.77, 5.03)], "#c8c4b8" if k % 2 else "#a8a498")
        disc(.24, "#d8d4c8", 12)
    def f35(m, shape, disc, ring, bar, spoke, star): disc(2.95, "#8a6a1c", 40); ring(2.55, 2.90, ("#e8c040", "#b8902c"), 60); disc(2.45, "#d8ac34", 36); ring(2.05, 2.14, "#a87c20", 36); star(5, .62, 1.55, "#a87c20", UP); star(5, .54, 1.38, "#f0d060", UP); disc(.34, "#a87c20", 14); [spoke(T_*k/12+.13, 2.20, 2.38, .10, "#a87c20") for k in range(12)]; bar(-2.6, 1.2, -.9, .35, .10, "#5a4410", .02); bar(-.9, .35, -1.1, -.4, .07, "#5a4410", .02)
    def f40(m, shape, disc, ring, bar, spoke, star): ring(2.75, 3.0, "#3f7a78", 40, 7); ring(2.15, 2.32, "#5a9a94", 36, 6); ring(1.62, 1.74, "#7fbab0", 30, 5); shape([(-.95, -.70), (.95, -.70), (.78, -.45), (.62, .35), (.36, .85), (0, 1.02), (-.36, .85), (-.62, .35), (-.78, -.45)], "#c8a850"); shape([(-.82, -.62), (.82, -.62), (.66, -.40), (-.66, -.40)], "#8a6a24"); disc(.20, "#8a6a24", 12, 0, -.86); disc(.15, "#c8a850", 12, 0, 1.12); [bar(-1.5+k*.05, .9-k*.5, -1.15, 1.0-k*.5, .06, "#d8f0ea") for k in range(2)]
    def f45(m, shape, disc, ring, bar, spoke, star): [spoke(T_*k/30, 2.02, 3.02, .20, "#5a3d26") for k in range(30)]; ring(2.22, 2.32, "#8a8e94", 48); ring(2.72, 2.82, "#8a8e94", 48); disc(.95, "#4a3a2c", 20); star(8, .55, .82, "#8a8e94"); disc(.42, "#5a5c62", 16); disc(.16, "#2a2420", 10)
    def f50(m, shape, disc, ring, bar, spoke, star):
        for k, (r0, r1) in enumerate(((2.75, 3.0), (2.48, 2.72), (2.21, 2.45), (1.94, 2.18))): ring(r0, r1, ("#3f8f98", "#e8e4d6") if k % 2 else ("#e8e4d6", "#3f8f98"), 48-k*4)
        disc(1.88, "#6fb3b0", 30); disc(1.80, "#a8d8d0", 30); disc(.78, "#f0c84a", 18, -.12, -.12, .72); disc(.42, "#f0c84a", 16, .58, .48); shape([(.94, .42), (1.32, .36), (1.28, .52), (.94, .60)], "#e87a2a"); disc(.07, "#2a2018", 8, .70, .58); shape([(-.86, -.02), (-1.20, .34), (-.70, .22)], "#d8a830"); [ring(1.05+k*.26, 1.10+k*.26, "#e8f6f2", 28, 4) for k in range(3)]
    def f55(m, shape, disc, ring, bar, spoke, star): ring(2.80, 3.05, "#b06a3c", 40); C = ("#c84a5a", "#e08a3a", "#e8d050", "#5ab05a", "#4a8ad0", "#8a5ac8"); setattr(m, 'hold', True); [spoke(T_*k/24, 1.45, 2.70, .34, C[k % 6], .10) for k in range(24)]; setattr(m, 'hold', False); disc(1.42, "#5a8a94", 28); disc(1.18, "#8cc4cc", 28); disc(.80, "#c4e8e6", 24); disc(.40, "#ffffff", 18); bar(-.75, .62, -.35, .95, .12, "#ffffff")
    def f60(m, shape, disc, ring, bar, spoke, star): ring(2.75, 3.0, ("#4f9a8a", "#d8b04a", "#c8683a", "#e8dcc0"), 48); [spoke(T_*k/16, 1.30, 2.55 if k % 2 == 0 else 2.0, .30, "#d8a83a", .06) for k in range(16)]; disc(1.25, "#c8683a", 24); disc(1.08, "#e8b84a", 24); bar(-.62, .28, .62, .28, .12, "#5a3a1c"); bar(-.62, .28, -.30, .10, .10, "#5a3a1c"); bar(.62, .28, .30, .10, .10, "#5a3a1c"); disc(.12, "#5a3a1c", 10, -.36, .12); disc(.12, "#5a3a1c", 10, .36, .12); bar(-.30, -.42, .30, -.42, .08, "#5a3a1c"); shape([(1.55, -1.75), (2.05, -1.55), (2.2, -1.95), (1.95, -2.3), (1.5, -2.15)], "#2a2a4a"); disc(.16, "#2a2a4a", 10, 2.4, -1.5)
    def f65(m, shape, disc, ring, bar, spoke, star):
        for k in range(9): a = T_*k/9; shape([(math.cos(a+d)*r, math.sin(a+d)*r) for d, r in ((-.10, .9), (-.26, 1.9), (0, 2.95), (.26, 1.9), (.10, .9))][::1], ("#4a7a3a", "#5a8a44")[k % 2])
        for k in range(8): a = T_*k/8+.2; shape([(math.cos(a+d)*r, math.sin(a+d)*r) for d, r in ((-.16, .5), (-.36, 1.15), (0, 2.05), (.36, 1.15), (.16, .5))], ("#d87aa0", "#e898b8")[k % 2])
        for k in range(6): a = T_*k/6+.5; shape([(math.cos(a+d)*r, math.sin(a+d)*r) for d, r in ((-.2, .2), (-.42, .70), (0, 1.25), (.42, .70), (.2, .2))], ("#f0b8d0", "#f8d0e0")[k % 2])
        disc(.36, "#f0c850", 14); [disc(.05, "#b8802a", 7, math.cos(a)*.2, math.sin(a)*.2) for a in (0, 1.05, 2.1, 3.15, 4.2, 5.25)]
    def f70(m, shape, disc, ring, bar, spoke, star):
        C = "#6aa8d4"; D = "#a4d0ec"
        for k in range(6):
            a = T_*k/6+UP; spoke(a, .3, 2.95, .20, C, .10); spoke(a, .3, 2.75, .08, "#e8f6ff", .04)
            for r, l in ((1.05, .55), (1.65, .75), (2.25, .55)): [bar(math.cos(a)*r, math.sin(a)*r, math.cos(a)*r+math.cos(a+s*1.05)*l, math.sin(a)*r+math.sin(a+s*1.05)*l, .14, C, .05) for s in (-1, 1)]
        shape([(math.cos(T_*k/6)*.62, math.sin(T_*k/6)*.62) for k in range(6)], D); shape([(math.cos(T_*k/6)*.36, math.sin(T_*k/6)*.36) for k in range(6)], "#ffffff")
    def f75(m, shape, disc, ring, bar, spoke, star):
        r = m.rng; disc(2.6, "#3a2824", 22); disc(1.9, "#2a1c1a", 20); hot = []
        for k in range(9):
            a = T_*k/9+r.uniform(-.15, .15); x, y = math.cos(a)*.35, math.sin(a)*.35; w = .24
            for q in range(4): a += r.uniform(-.35, .35); l = r.uniform(.5, .85); nx, ny = x+math.cos(a)*l, y+math.sin(a)*l; bar(x, y, nx, ny, w, "#e8581a", w*.72); hot.append((x, y, nx, ny, w*.45, "#ffb840", w*.30)); x, y = nx, ny; w *= .72
        [bar(*q) for q in hot]
        disc(.62, "#e8581a", 14); disc(.40, "#ffc850", 12)
    def f80(m, shape, disc, ring, bar, spoke, star): disc(3.05, "#c8983a", 44); disc(2.88, "#efe6cc", 44); ring(2.45, 2.52, "#8a6a3a", 44); [spoke(T_*k/60, 2.56, 2.72, .05, "#4a3222") for k in range(60)]; [spoke(T_*k/12, 1.85, 2.38, .22 if k % 3 == 0 else .12, "#4a2a30") for k in range(12)]; ring(1.05, 1.12, "#c8983a", 30); star(8, .40, .95, "#d8b866"); bar(0, 0, -.95, 1.25, .20, "#2a1a20", .05); bar(0, 0, -.10, 2.15, .15, "#2a1a20", .04); disc(.20, "#c8983a", 14)
    def f85(m, shape, disc, ring, bar, spoke, star): star(8, 1.0, 3.05, "#4a3a70", UP); star(8, .85, 2.35, "#7a62b0", UP+T_/16); star(8, .72, 2.0, "#a890e0", UP); star(4, .42, 1.55, "#d8c8f8", UP); disc(.42, "#fff8dc", 16); [disc(s, "#e8dcff", 6, math.cos(a)*r, math.sin(a)*r) for a, r, s in ((.5, 2.4, .06), (1.2, 2.7, .05), (2.5, 2.5, .07), (3.6, 2.7, .05), (4.4, 2.3, .06), (5.7, 2.6, .05))]
    def f90(m, shape, disc, ring, bar, spoke, star):
        ring(2.72, 2.98, ("#2f4a6a", "#d8cca8"), 32); ring(2.10, 2.16, "#c8a040", 40)
        for k in range(8):
            a = UP+T_*k/8; l = 2.55 if k % 2 == 0 else 1.75; [shape([(0, 0), (math.cos(a+s*.36)*.55, math.sin(a+s*.36)*.55), (math.cos(a)*l, math.sin(a)*l)][::s], ("#a83a3a" if k == 0 else "#2f4a6a") if s > 0 else "#e8dcc0") for s in (-1, 1)]
        disc(.24, "#c8a040", 14)
    def f95(m, shape, disc, ring, bar, spoke, star): ring(2.70, 2.95, "#d8b04a", 44); ring(2.50, 2.58, "#d8b04a", 44); [disc(.10, "#d8b04a", 8, math.cos(T_*k/20)*2.32, math.sin(T_*k/20)*2.32) for k in range(20)]; bar(0, -1.35, 0, 1.15, .14, "#d8b04a"); bar(-1.35, .80, 1.35, 1.06, .12, "#d8b04a"); bar(-.55, -1.40, .55, -1.40, .18, "#d8b04a"); disc(.16, "#d8b04a", 10, 0, 1.24); [(bar(x, y, x-.42, y-.95, .04, "#d8b04a"), bar(x, y, x+.42, y-.95, .04, "#d8b04a"), shape([(x-.52, y-.95), (x-.34, y-1.22), (x+.34, y-1.22), (x+.52, y-.95)], "#d8b04a")) for x, y in ((-1.28, .80), (1.28, 1.04))]
    def f100(m, shape, disc, ring, bar, spoke, star): ring(2.72, 2.95, "#8a5a34", 44); [disc(.15, "#e8a040", 10, math.cos(UP+T_*k/18)*2.83, math.sin(UP+T_*k/18)*2.83) for k in range(18)]; shape([(0, 2.35), (-.72, 1.15), (-1.45, .30), (-1.62, -.62), (-1.05, -1.52), (0, -1.85), (1.05, -1.52), (1.62, -.62), (1.30, .22), (.95, .72), (.62, .38), (.40, 1.25)], "#b8481c"); shape([(0, 1.35), (-.55, .50), (-1.02, -.35), (-.78, -1.18), (0, -1.55), (.78, -1.18), (1.02, -.40), (.55, .02), (.28, .55)], "#e8842c"); shape([(0, .45), (-.42, -.25), (-.55, -.80), (0, -1.28), (.55, -.80), (.40, -.30)], "#f8d060")
    for lv, f in {15: f15, 20: f20, 25: f25, 30: f30, 35: f35, 40: f40, 45: f45, 50: f50, 55: f55, 60: f60, 65: f65, 70: f70, 75: f75, 80: f80, 85: f85, 90: f90, 95: f95, 100: f100}.items(): P["dl_floor_%d" % lv] = floor(f)
