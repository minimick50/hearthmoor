"""Fires in the other towns: the stone they burn on, the lanterns, the pot of soup, and the one thing that each town is proudest of."""
import math
def props(P, g):
    shade = g["shade"]; WO = "#8a6038"; DW = "#66462a"; ST = "#8c8880"; DS = "#66635d"; LT = "#a5a199"; IR = "#5a5c60"; COP = "#b9652e"; GOLD = "#c9a23a"; WAX = "#f0e6c8"
    CL = ("#b04a4a", "#574271", "#c9a23a", "#5f7a4a", "#3f6f8c"); LIT = ("#ffae34", "#ff7038", "#ffcc3e", "#ee4a44", "#9a6cff")
    def at(r, d): a = math.radians(d); return math.cos(a)*r, math.sin(a)*r
    def lantern(m, x, y, z, c, s=1.0): m.box((x, y, z+.17*s), (.02, .02, .15*s), "#2f2430"); m.lathe([(.05*s, -.16*s), (.1*s, -.1*s), (.115*s, 0), (.07*s, .08*s), (.03*s, .1*s)], c, 7, pos=(x, y, z), mat="flame")
    def stone(m, k):
        m.cyl((0, 0, 0), 1.0, .96, .1, DS, 12, base=True)
        for i in range(8):
            if k == 0 and i in (2, 5): continue
            x, y = at(.78, i*45); m.box((x, y, .26), (.28, .56, .42), (ST, shade(ST, .92), shade(ST, 1.08))[i % 3], (0, 0, i*45), top=.93)
            if k >= 2: m.box((x, y, .5), (.36, .6, .06), LT if k == 2 else COP, (0, 0, i*45))
            if k: xx, yy = at(.925, i*45); m.box((xx, yy, .28), (.02, .2, .2), GOLD, (0, 0, i*45))
        if k == 0: m.box((1.0, -.5, .14), (.5, .3, .26), ST, (12, 20, 30)); m.box((-.85, .75, .1), (.42, .3, .2), ST, (0, 14, 70))
        m.cyl((0, 0, .1), .64, .6, .05, "#3a3034", 10, base=True)
        for i in range(4): a = i*90+20; x, y = at(.2, a); m.cyl((x, y, .14), .06, .05, .66, "#3a2a22" if k == 0 else DW, 6, (0, 58, a), base=True)
        if k:
            s = (.0, .55, .75, .95)[k]; m.flame((0, 0, .18), .3*s, 1.45*s, 1)
            for i in range(4): x, y = at(.28*s, i*90+30); m.flame((x, y, .18), .19*s, (.7+.2*(i % 2))*s, i)
    P["em_cold"] = lambda m: stone(m, 0); P["em_1"] = lambda m: stone(m, 1); P["em_2"] = lambda m: stone(m, 2); P["em_3"] = lambda m: stone(m, 3)
    def strings(m, y0, y1):
        # Four poles round the fire. The middle of the model is the middle of the stone.
        poles = [(-4.5, y1), (4.5, y1), (4.5, y0), (-4.5, y0)]; H = 3.1; k = 0
        for x, y in poles: m.cyl((x, y, 0), .06, .045, H, DW, 6, base=True); m.ball((x, y, H+.05), .08, GOLD); m.box((x, y, .14), (.2, .2, .28), DS); lantern(m, x+(.32 if x < 0 else -.32), y, 2.55, LIT[0], 1.5); m.box((x+(.17 if x < 0 else -.17), y, 2.86), (.34, .04, .04), DW)
        for a, b in ((0, 1), (1, 2), (2, 3), (3, 0), (0, 2), (1, 3)):
            (x0, a0), (x1, a1) = poles[a], poles[b]; L = math.hypot(x1-x0, a1-a0); n = max(4, round(L/.9)); ang = math.degrees(math.atan2(a1-a0, x1-x0)); prev = None
            for i in range(n+1):
                t = i/n; p = (x0+(x1-x0)*t, a0+(a1-a0)*t, H-.05-4*t*(1-t)*L*.06)
                if prev: d = math.dist(p, prev); m.box(tuple((p[q]+prev[q])/2 for q in range(3)), (d+.02, .016, .016), "#2f2430", (0, -math.degrees(math.asin((p[2]-prev[2])/d)), ang))
                if 0 < i < n: lantern(m, p[0], p[1], p[2]-.22, LIT[k % 5], .9); k += 1
                prev = p
    P["em_strings"] = lambda m: strings(m, -3.0, 3.0); P["em_strings_low"] = lambda m: strings(m, -2.0, 2.0)
    def soup(m):
        m.box((0, 0, .72), (1.8, .7, .07), WO); [m.box((x, 0, .35), (.1, .56, .7), DW) for x in (-.7, .7)]; m.lathe([(.14, .76), (.26, .8), (.3, .95), (.26, 1.1), (.28, 1.12), (.25, 1.12), (.22, 1.04)], IR, 11, pos=(-.4, .02, 0)); m.cyl((-.4, .02, 1.02), .24, .24, .03, "#c9682e", 10, base=True); m.cyl((-.28, .06, 1.0), .015, .015, .4, WO, 5, (18, 12, 0), base=True)
        for i in range(5): x = .12+.24*(i % 3); y = -.16+.32*(i//3); m.lathe([(.04, .76), (.09, .8), (.1, .84), (.085, .84)], ("#d8cba8", "#b08a5a")[i % 2], 8, pos=(x, y, 0))
        m.ball((.68, .1, .82), .1, "#b5823a", (1.4, .9, .8), 1)
    P["em_soup"] = soup
    def candles(m):
        m.cyl((0, 0, 0), .96, .92, .12, LT, 12, base=True)
        for i, (x, y, r, h) in enumerate(((0, .1, .24, 2.5), (.5, .25, .17, 1.7), (-.48, .3, .18, 1.95), (.3, -.38, .14, 1.05), (-.34, -.36, .15, 1.3), (.66, -.2, .1, .7), (-.7, -.08, .1, .8), (.02, -.62, .1, .55))):
            m.cyl((x, y, .1), r*1.08, r*.94, h, WAX, 10, base=True); m.lathe([(r*1.5, .1), (r*1.35, .17), (r*1.05, .3)], shade(WAX, .95), 9, pos=(x, y, 0)); m.cyl((x, y, .1+h), r*.96, r*.7, .04, shade(WAX, 1.04), 10, base=True)
            for k in range(3): a = k*120+i*40; xx, yy = at(r*.98, a); m.ball((x+xx, y+yy, h-.1-.14*k), r*.22, WAX, (1, 1, 2.6), 1)
            m.cyl((x, y, .12+h), .012, .012, .1, "#2f2430", 4, base=True); m.flame((x, y, .2+h), r*.42, r*2.0, i)
    P["em_candles"] = candles
    def organ(m):
        BR = "#c9963a"; m.box((0, .1, .5), (1.8, 1.0, 1.0), "#7a3f2c"); m.box((0, -.44, .82), (1.4, .34, .08), DW); [m.box((-.6+i*.092, -.5, .88), (.075, .24, .04), WAX if i % 3 else "#2f2438") for i in range(14)]
        m.cyl((0, .15, 1.0), .42, .42, 1.5, COP, 12, (0, 90, 0), base=False) if False else m.box((0, .2, 1.06), (1.86, .8, .12), GOLD)
        for i in range(9): x = -.76+i*.19; h = 1.0+.85*math.sin(math.pi*(i+.5)/9); m.cyl((x, .25, 1.1), .075, .075, h, BR if i % 2 else COP, 9, base=True); m.lathe([(.075, 0), (.12, .1), (.1, .1)], GOLD, 9, pos=(x, .25, 1.1+h)); m.box((x, .17, 1.35), (.07, .02, .12), "#2f2438")
        m.lathe([(.3, .0), (.36, .3), (.3, .62), (.12, .72)], COP, 10, pos=(.62, .55, .1)); m.ring((.62, .2, .45), .13, .03, GOLD, 10, 4, (90, 0, 0)); m.box((0, -.78, .24), (.8, .3, .07), WO); [m.box((x, -.78, .12), (.06, .26, .24), DW) for x in (-.32, .32)]
        for i in range(3): m.ball((-.4+i*.42, .25, 2.95+.18*(i % 2)), .13+.03*i, "#efeaf4", (1, 1, .8), 1, mat="flame")
    P["em_organ"] = organ
    def garden(m):
        TI = "#2f8f94"; m.box((0, 0, .1), (1.96, 1.96, .2), "#e0cfa0"); m.box((0, 0, .21), (1.5, 1.5, .05), "#58b0c4"); [m.box((s*.83, 0, .24), (.2, 1.9, .1), TI) for s in (-1, 1)]; [m.box((0, s*.83, .24), (1.9, .2, .1), "#d8b04a") for s in (-1, 1)]
        m.lathe([(.2, .2), (.12, .4), (.1, .66), (.42, .78), (.46, .84), (.4, .84), (.36, .8)], "#efe4c4", 12); m.cyl((0, 0, .8), .36, .36, .03, "#8ed8e8", 12, base=True); m.lathe([(.05, .8), (.03, 1.1), (.12, 1.2), (.02, 1.24)], "#bfeef4", 8, mat="flame")
        for x, y in ((-.82, .82), (.82, .82), (.82, -.82), (-.82, -.82)):
            m.lathe([(.14, .28), (.2, .4), (.18, .52)], "#b0563a", 8, pos=(x, y, 0))
            for i in range(6): a = i*60; xx, yy = at(.24, a); m.box((x+xx*.6, y+yy*.6, .8), (.46, .09, .02), "#4f8a3a" if i % 2 else "#69a34a", (0, -38, a), top=.4)
            m.ball((x, y, .74), .09, "#e0507a", (1, 1, .8), 1); m.cyl((x, y, .5), .03, .02, .24, "#5f8a3a", 5, base=True)
    P["em_garden"] = garden
    def mast(m):
        m.cyl((0, 0, 0), .8, .74, .16, "#dfe9ef", 10, base=True); m.cyl((0, 0, 0), .11, .06, 5.0, DW, 8, base=True); m.lathe([(.02, 5.0), (.14, 5.08), (.1, 5.22), (.01, 5.4)], GOLD, 8)
        for a in range(6):
            dx, dy = at(1, a*60+15)
            for i in range(9):
                t = (i+.5)/9; r = .1+.86*t; z = 4.9-(4.4*t**.8); m.box((dx*r, dy*r, z), (.2, .012, .24), CL[(i+a) % 5], (6*(i % 3-1), 0, a*60+15)); 
            m.box((dx*.92, dy*.92, .3), (.05, .05, .6), DW)
        for i in range(12): a = i*30; r = .56; x, y = at(r, a); m.ball((x, y, .22), .11, "#f4f8fc", (1, 1, .9), 1)
        for i in range(8): a = i*45+20; x, y = at(.44, a); m.ball((x, y, .4), .1, "#e8f0f8", (1, 1, .9), 1)
        m.flame((.0, -.42, .2), .1, .3)
    P["em_mast"] = mast
    def lookout(m):
        for x, y in ((-.72, -.72), (.72, -.72), (.72, .72), (-.72, .72)): m.cyl((x*1.15, y*1.15, 0), .09, .075, 2.9, DW, 6, (y*-4, x*4, 0), base=True)
        for i in range(6): m.box((-.8+i*.32, 0, 2.62), (.3, 1.95, .07), (WO, shade(WO, .92))[i % 2])
        for s in (-1, 1): m.box((s*.95, 0, 3.08), (.05, 1.9, .06), DW); m.box((0, s*.95, 3.08), (1.9, .05, .06), DW) if s > 0 else None; [m.box((s*.95, y, 2.86), (.05, .05, .5), DW) for y in (-.9, 0, .9)]
        for x in (-.8, .8): m.cyl((x, .8, 2.6), .05, .05, 1.7, DW, 5, base=True); m.cyl((x, -.7, 2.6), .05, .05, 1.35, DW, 5, base=True)
        m.cyl((0, .05, 4.0), 1.72, .1, .95, "#b7964f", 4, (0, 0, 45), base=True); m.cyl((0, .05, 3.94), 1.78, 1.72, .08, "#8a6f38", 4, (0, 0, 45), base=True)
        for x in (-.2, .2): m.box((x, -1.08, 1.34), (.06, .07, 2.75), WO, (-6, 0, 0))
        for i in range(8): m.box((0, -1.2+i*.036, .24+i*.33), (.44, .05, .05), DW)
        lantern(m, .7, -.75, 3.55, LIT[0], 1.5); m.box((-.4, .4, 2.82), (.4, .3, .32), "#7a5230"); m.lathe([(.05, 2.66), (.12, 2.72), (.1, 2.94)], "#3f6f8c", 8, pos=(.3, .5, 0)); m.poly([(0, 0), (.5, -.13), (0, -.28)], .02, "#b04a4a", "y", (0, .05, 5.45))
        m.cyl((0, .05, 4.8), .02, .02, .7, DW, 5, base=True)
    P["em_lookout"] = lookout
