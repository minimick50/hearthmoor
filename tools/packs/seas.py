"""Models of the Ashfields and the Four Seas."""
import math, random

def props(P, g):
    WOOD, DWOOD, STONE, DSTONE, IRON, shade, mix = (g[k] for k in ("WOOD", "DWOOD", "STONE", "DSTONE", "IRON", "shade", "mix"))
    BONE = "#d8d0ba"; SNOW = "#eaf2f7"; ICE = "#a9d3e8"; BLACK = "#2b2627"; HOT = "#ff7a1e"; GOLD = "#c9a23a"; WAX = "#efe4c0"; ROPE = "#b89a64"
    R = random.Random

    # ------------------------------------------------ the Ashfields
    def bone_gate(m):
        for s in (-1, 1):
            pts = [(s*2.9, 0, -.2), (s*3.1, .05, 1.3), (s*2.75, .1, 2.7), (s*1.9, .1, 3.8), (s*.7, .05, 4.35)]
            m.loft(g["tube"](pts, [.34, .30, .25, .19, .05], 7), BONE, tex="flat")
            m.ball((s*2.95, 0, .05), .55, shade(BONE, .82), (1, 1, .55), 1, .12)
            for i in range(3): m.ball((s*(3.0-i*.12), -.05, .7+i*.8), .12, shade(BONE, .9), (1.2, 1, .8))
        m.box((0, -.02, 3.3), (1.5, .08, .42), WOOD); m.box((0, -.07, 3.36), (1.1, .02, .05), "#3a2618"); m.box((0, -.07, 3.24), (.8, .02, .05), "#3a2618")
        for x in (-.6, .6): m.cyl((x, 0, 3.5), .012, .012, .65, ROPE, 4, base=True)
    def ossuary(m):
        m.box((0, 0, .12), (2.9, .95, .24), DSTONE); m.box((0, .1, .62), (2.6, .62, .78), STONE); m.box((0, .06, 1.05), (2.8, .8, .1), shade(STONE, 1.12))
        for s in (-1, 1):
            m.box((s*1.2, .1, 1.7), (.26, .34, 1.25), STONE); m.ball((s*1.2, .06, 2.45), .16, BONE, (1, 1.1, 1)); m.cyl((s*.8, -.12, 1.1), .05, .05, .26, WAX, 6, base=True); m.ball((s*.8, -.12, 1.41), .045, "#ffc83a", (1, 1, 1.7), mat="glow")
        m.box((0, .12, 2.3), (2.7, .36, .16), shade(STONE, .92))
        r = R(4)
        for j in range(3):
            for i in range(8): x = -.92+i*.262; m.ball((x, -.02+.05*(j % 2), 1.2+j*.2), .105, shade(BONE, r.uniform(.88, 1.06)), (1, 1.1, .95)); (m.ball((x-.035, -.115, 1.2+j*.2), .024, BLACK), m.ball((x+.035, -.115, 1.2+j*.2), .024, BLACK)) if j < 2 else None
        for i in range(9): m.cyl((-.95+i*.24, -.24, .6), .035, .035, .6, shade(BONE, .95), 5, (0, 90, r.uniform(-14, 14)))
    def open_grave(m, full=False):
        r = R(2)
        if full: m.ball((0, .1, -.02), .42, "#5a4a38", (1, 1.9, .42), 1, .08)
        else:
            m.box((0, .1, .02), (.72, 1.5, .03), "#15110f")
            for i in range(14): a = i*.449; m.ball((math.cos(a)*.47, .1+math.sin(a)*.86, .03), r.uniform(.10, .17), "#5f4e3a", (1, 1, .7), 1, .15)
            m.ball((.62, .45, .06), .3, "#6a5842", (1, 1.2, .7), 1, .12)
        m.box((0, .92, .42), (.62, .14, .84), STONE); m.cyl((0, .92, .84), .31, .31, .14, STONE, 12, (90, 0, 0)); m.box((0, .84, .6), (.36, .02, .05), DSTONE); m.box((0, .84, .48), (.28, .02, .05), DSTONE)
    def grave_filled(m): open_grave(m, True); [(m.box((x, .2, .28), (.02, .02, .2), "#4d8a33"), m.ball((x, .2, .4), .05, c)) for x, c in ((-.12, "#e8e8f0"), (.1, "#d05070"))]
    def worn_stone(m): m.box((0, .06, .4), (.56, .16, .8), "#7a7a70", (0, 5, 0)); m.cyl((.035, .06, .8), .28, .28, .16, "#7a7a70", 11, (90, 0, 0)); m.ball((-.12, -.03, .5), .12, "#5a7040", (1, .3, 1.3), 1, .1); m.ball((.16, -.03, .25), .1, "#5a7040", (1.3, .3, 1), 1, .1); m.ball((0, .05, .02), .34, "#5a5048", (1.2, .8, .3), 1, .1)
    def votive_rack(m):
        for s in (-1, 1): m.box((s*.4, .1, .45), (.06, .3, .9), IRON)
        for j in range(3):
            m.box((0, .22-j*.17, .85-j*.22), (.86, .15, .03), IRON)
            for i in range(5): h = .08+.05*((i*3+j) % 4); m.cyl((-.32+i*.16, .22-j*.17, .87-j*.22), .032, .032, h, WAX, 6, base=True); m.ball((-.32+i*.16, .22-j*.17, .9+h-j*.22), .022, "#ffb040", (1, 1, 1.7), mat="glow")
    def name_shelf(m):
        m.box((0, .12, 1.1), (1.7, .28, .05), WOOD); m.box((0, .12, .55), (1.7, .28, .05), WOOD); [m.box((s*.82, .12, .75), (.06, .3, 1.5), DWOOD) for s in (-1, 1)]; m.box((0, .24, .75), (1.7, .03, 1.5), DWOOD)
        for j in range(2):
            for i in range(6): m.box((-.65+i*.26, .06, .73+j*.55), (.2, .03, .27), (STONE, GOLD, WOOD)[(i+j) % 3], (-8, 0, 0))
    def tea_stove(m): m.box((0, 0, .38), (.8, .6, .7), IRON); m.box((0, -.3, .36), (.4, .04, .3), "#251c1a"); m.box((0, -.32, .32), (.28, .03, .16), HOT, mat="glow"); m.cyl((.22, .14, .72), .09, .08, 1.7, "#3d3f43", 7, base=True); m.lathe([(.17, .74), (.19, .84), (.13, .98), (.03, 1.02)], "#b0683a", 9, pos=(-.14, -.05, 0)); m.cyl((-.36, -.05, .9), .03, .02, .18, "#b0683a", 5, (0, -50, 0)); m.ring((-.14, -.05, 1.05), .1, .014, IRON, 8, 4, (90, 0, 0), .55)

    # ------------------------------------------------ the King's Road
    def king_stairs(m): m.box((0, .9, .5), (2.0, .2, 1.0), STONE); [m.box((s*.95, 0, .3), (.16, 1.9, .6), STONE) for s in (-1, 1)]; [m.box((0, .6-i*.32, .04-i*.0), (1.7, .30, .06), shade("#3a3734", 1.0-i*-.12)) for i in range(5)]; m.box((0, .3, .02), (1.7, 1.2, .02), "#0c0a0c"); [m.ball((s*.95, -.9, .72), .17, BONE, (1, 1.1, 1)) for s in (-1, 1)]
    def stone_king(m):
        m.box((0, 0, .2), (.9, .8, .4), DSTONE); m.box((0, .05, 1.15), (.62, .42, 1.5), STONE, top=.75); m.box((0, -.04, 1.95), (.8, .36, .3), STONE); m.ball((0, -.04, 2.28), .2, STONE, (1, 1, 1.15)); [m.box((math.cos(a)*.17, -.04+math.sin(a)*.17, 2.5), (.05, .05, .16), shade(STONE, 1.15)) for a in (0, 1.05, 2.1, 3.14, 4.2, 5.25)]
        m.box((0, -.34, 1.15), (.1, .06, 1.5), shade(STONE, 1.12)); m.box((0, -.34, 1.6), (.42, .07, .08), shade(STONE, 1.12)); m.box((0, -.3, 1.72), (.34, .2, .16), shade(STONE, .95))
    def candle_ring(m):
        for i in range(8): a = i*math.pi/4; h = .16+.07*(i*5 % 4); m.cyl((math.cos(a)*1.25, math.sin(a)*1.25, 0), .07, .06, h, WAX, 7, base=True); m.ball((math.cos(a)*1.25, math.sin(a)*1.25, h+.06), .035, "#8fe0ff", (1, 1, 1.8), mat="glow")
        m.ring((0, 0, .015), 1.0, .025, "#c8c0b0", 24, 3); m.ring((0, 0, .015), .6, .02, "#c8c0b0", 20, 3)
    def brazier(m): m.cyl((0, 0, 0), .26, .08, .12, IRON, 8, base=True); m.cyl((0, 0, .1), .05, .05, .8, IRON, 6, base=True); m.cyl((0, 0, .85), .14, .36, .26, IRON, 9, base=True); m.ball((0, 0, 1.14), .26, "#241c1a", (1, 1, .5), 1, .1); [m.cyl((x, y, 1.12), .12, 0, h, c, 5, base=True, mat="glow") for x, y, h, c in ((0, 0, .55, HOT), (.1, .06, .36, "#ffb040"), (-.1, .03, .4, "#ffb040"), (0, -.1, .3, "#ffd86a"))]
    def toll_chest(m): m.box((0, 0, .14), (1.7, .95, .28), DSTONE); m.box((0, .02, .56), (1.4, .7, .56), "#4a4550"); m.cyl((0, .02, .84), .35, .35, 1.4, "#3d3944", 10, (0, 90, 0)); [m.box((x, .02, .72), (.1, .76, .94), GOLD) for x in (-.5, .5)]; m.box((0, -.36, .8), (.26, .08, .26), GOLD); m.ball((0, -.41, .8), .07, BONE)

    # ------------------------------------------------ Gull Rock
    def lens_lamp(m, lit=True):
        m.cyl((0, 0, 0), .75, .7, .3, IRON, 12, base=True); m.cyl((0, 0, .3), .5, .5, .5, "#6d7076", 12, base=True); m.cyl((0, 0, .8), .78, .78, .08, GOLD, 14, base=True)
        for i in range(6): a = i*math.pi/3; m.cyl((math.cos(a)*.7, math.sin(a)*.7, .85), .035, .035, 1.5, GOLD, 5, base=True)
        for k in range(5): r = (.45, .58, .64, .58, .45)[k]; m.ring((0, 0, 1.05+k*.27), r, .1, "#bfe4ec" if lit else "#7f949a", 14, 4)
        m.cyl((0, 0, 2.35), .8, .15, .4, GOLD, 12, base=True); m.cyl((0, 0, .85), .06, .06, .5, WAX, 7, base=True)
        if lit: m.ball((0, 0, 1.55), .2, "#fff0b0", (1, 1, 1.7), mat="glow")
        else: m.box((.2, -.62, 1.6), (.03, .03, .8), "#26303a", (0, 30, 0)); m.box((.02, -.63, 1.45), (.03, .03, .5), "#26303a", (0, -40, 0))
    def lens_lamp_dark(m): lens_lamp(m, False)
    def sea_window(m): [m.box((x, 0, 1.0), (.1, .1, 2.0), DWOOD) for x in (-.48, .48)]; m.box((0, 0, .9), (1, .09, .08), DWOOD); m.box((0, 0, 1.96), (1, .12, .1), DWOOD); m.box((0, 0, .45), (.94, .07, .85), "#dfe4de")
    def light_door(m): m.box((0, .32, 1.05), (.95, .16, 2.1), "#a83a30"); m.box((0, .3, 2.16), (1.2, .3, .16), STONE); [m.box((s*.54, .3, 1.05), (.14, .3, 2.1), STONE) for s in (-1, 1)]; m.ball((.32, .2, 1.0), .05, GOLD); m.box((0, -.1, .06), (1.2, .7, .12), STONE); m.cyl((0, .23, 1.6), .16, .16, .03, "#8fb9cc", 10, (90, 0, 0))
    def kelp_heap(m): r = R(5); m.ball((0, 0, .08), .4, "#33452f", (1.2, 1, .45), 1, .16); [m.box((r.uniform(-.4, .4), r.uniform(-.35, .35), .16), (.1, .6, .03), ("#3f5a35", "#5a6a38", "#2f4a34")[i % 3], (r.uniform(-14, 14), r.uniform(-14, 14), r.uniform(0, 180))) for i in range(12)]; [m.ball((r.uniform(-.3, .3), r.uniform(-.3, .3), .22), .05, "#7a8a48") for i in range(6)]
    def sand_heap(m): m.ball((0, 0, .0), .55, "#d8c48a", (1.1, 1, .7), 2, .05); m.cyl((.25, -.1, .2), .025, .025, .9, WOOD, 5, (0, 14, 0), base=True); m.box((.45, -.1, 1.1), (.22, .05, .05), WOOD)
    def washed_up(m): m.box((-.1, .05, .15), (.62, .42, .36), WOOD, (6, 10, 20)); m.box((-.1, .05, .35), (.66, .1, .04), DWOOD, (6, 10, 20)); m.cyl((.35, -.2, .07), .06, .06, .3, "#4f8a6a", 7, (90, 0, 40)); m.box((.2, .3, .04), (.8, .13, .06), DWOOD, (0, 0, -25)); m.ball((-.3, -.3, .06), .1, "#c8322a")
    def washed_up_gone(m): m.box((.2, .3, .03), (.8, .13, .05), DWOOD, (0, 0, -25)); m.ball((-.2, -.1, .0), .24, "#c4b27a", (1.3, 1, .25), 1, .1)
    def hulk(m):
        """The ribs of a ship, bow to the east, half sunk in the sand."""
        m.box((0, 0, .1), (8.4, .34, .4), DWOOD)
        for i in range(8):
            x = -3.3+i*.95; w = (1.0, 1.35, 1.6, 1.7, 1.65, 1.5, 1.2, .7)[i]; h = (2.1, 1.7, 1.9, 1.2, 2.0, 2.2, 1.6, 2.3)[i]
            for s in (-1, 1):
                k = h*(1 if (i+s) % 3 else .6); m.loft(g["tube"]([(x, s*.1, .1), (x, s*w*.75, .35), (x, s*w, k*.6), (x, s*w*.94, k)], [.13, .12, .1, .08], 5), shade(DWOOD, 1.0+.1*(i % 2)))
        for j in range(3): m.box((-1.2, 1.62-j*.10, .45+j*.36), (4.4-j*.9, .07, .28), WOOD, (0, 0, 1.5)); m.box((.6, -1.62+j*.1, .4+j*.34), (3.4-j*.7, .07, .26), WOOD, (0, 0, -1))
        m.loft(g["tube"]([(3.9, 0, .1), (4.5, 0, 1.1), (4.9, 0, 2.6)], [.2, .17, .12], 6), DWOOD); m.cyl((-.3, 0, .2), .17, .11, 4.6, WOOD, 7, (0, -13, 0), base=True); m.box((-1.05, 0, 3.6), (.12, 2.6, .12), WOOD, (0, -13, 0)); m.box((-1.0, .2, 2.9), (.05, 1.7, 1.2), "#cfc4a4", (4, -13, 0), tex="cloth")
        m.ball((-2.5, .4, .05), 1.0, "#cbb67c", (1.6, 1, .35), 1, .08); m.ball((2.6, -.8, .05), .8, "#cbb67c", (1.5, 1, .4), 1, .08)

    # ------------------------------------------------ Coconut Key
    def salt_pan(m, full=True):
        for s in (-1, 1): m.box((s*.94, 0, .09), (.12, 2.0, .18), "#a89468"); m.box((0, s*.94, .09), (2.0, .12, .18), "#a89468")
        m.box((0, 0, .03), (1.78, 1.78, .05), "#dfe8e6" if full else "#7fa8b0")
        if full: r = R(6); [m.cyl((x, y, .04), r.uniform(.2, .28), .02, r.uniform(.2, .32), "#fafafa", 8, base=True) for x, y in ((-.45, -.4), (.4, -.35), (.05, .4), (-.5, .5))]
    def salt_pan_wet(m): salt_pan(m, False)
    def boot_case(m): m.box((0, .05, .4), (.9, .5, .8), WOOD); m.box((0, .05, .83), (.98, .58, .06), DWOOD); [m.box((x, .05, 1.2), (.05, .5, .7), DWOOD) for x in (-.42, .42)]; m.box((0, .05, 1.57), (.94, .56, .05), DWOOD); m.box((.02, .05, 1.0), (.16, .34, .12), "#3a2820"); m.box((.02, .17, 1.18), (.15, .15, .36), "#3a2820"); m.box((0, -.22, .72), (.6, .02, .16), "#f0e6cc")
    def ship_rail(m): [m.cyl((x, 0, 0), .05, .04, .8, WOOD, 6, base=True) for x in (-.35, 0, .35)]; m.box((0, 0, .84), (1.04, .14, .09), DWOOD)
    def ship_mast(m):
        m.cyl((0, 0, 0), .24, .15, 6.4, WOOD, 9, base=True); m.ring((0, 0, .5), .25, .04, IRON, 9, 4); m.ring((0, 0, 1.4), .24, .04, IRON, 9, 4); m.cyl((0, -.1, 4.4), .1, .1, 5.6, DWOOD, 7, (0, 90, 0))
        for i in range(9): m.ball((-2.5+i*.62, -.12, 4.2-.05*(i % 2)), .3, "#cfc4a4", (1.15, .8, .75), 1, .06, tex="cloth"); m.ring((-2.2+i*.62, -.12, 4.24), .27, .02, ROPE, 8, 3, (0, 90, 0)) if i < 8 else None
        for s in (-1, 1): m.cyl((s*1.3, .05, 2.6), .02, .02, 5.6, ROPE, 4, (0, s*-27, 0))
        m.cyl((.0, -.34, 1.75), .09, .09, .22, "#ffd080", 7, mat="glow"); m.cyl((0, -.34, 1.9), .12, .02, .1, IRON, 7, base=True); m.cyl((0, -.34, 1.6), .11, .11, .04, IRON, 7)
    def ship_wheel(m): m.box((0, .1, .5), (.3, .3, 1.0), DWOOD); m.ring((0, -.1, 1.15), .42, .04, WOOD, 14, 4, (90, 0, 0)); [m.box((0, -.1, 1.15), (.05, .05, 1.12), WOOD, (0, a, 0)) for a in (0, 45, 90, 135)]; m.ball((0, -.13, 1.15), .08, GOLD)
    def rum_pile(m): [m.cyl((x, y, .28), .27, .27, .75, WOOD, 9, (90, 0, 0)) for x, y in ((-.56, 0), (0, 0), (.56, 0))]; [m.cyl((x, 0, .78), .27, .27, .75, WOOD, 9, (90, 0, 0)) for x in (-.28, .28)]; [m.ring((x, -.25, z), .275, .02, IRON, 9, 4, (90, 0, 0)) for x, z in ((-.56, .28), (0, .28), (.56, .28), (-.28, .78), (.28, .78))]
    def hammock(m): [m.cyl((x, 0, 0), .07, .06, 1.5, DWOOD, 6, base=True) for x in (-.95, .95)]; m.loft([[(-.9, 0, 1.25), (-.9, .02, 1.25), (-.9, .01, 1.27)], [(-.4, -.25, .75), (-.4, .25, .75), (-.4, 0, .6)], [(.4, -.25, .75), (.4, .25, .75), (.4, 0, .6)], [(.9, 0, 1.25), (.9, .02, 1.25), (.9, .01, 1.27)]], "#b04a4a", tex="cloth")

    # ------------------------------------------------ Frostholm
    def drift(m, cx, cy, rx, ry, h, seed, door=0, step=.62):
        """A great soft heap with a flat top, as snow lies on a roof. door leaves a hollow of that width in front."""
        r = R(seed); m.smooth = 80; nx = int(rx*2/step)+1; ny = int(ry*2/step)+1; V = []; F = []; ph = [r.uniform(0, 6.28) for _ in range(6)]
        for j in range(ny+1):
            for i in range(nx+1):
                u = -1+2*i/nx; v = -1+2*j/ny; x = cx+u*rx; y = cy+v*ry; k = max(0, 1-(abs(u)**3.6+abs(v)**2.6)); z = h*k**.62
                z += (.22*math.sin(x*1.1+ph[0])+.18*math.sin(y*1.4+ph[1])+.12*math.sin((x+y)*2.1+ph[2]))*min(1, k*3)
                if door and y < 2.4: t = max(0, min(1, (abs(x)-door)/1.1)); z = z*t if y < 1.7 else z*(t+(1-t)*min(1, (y-1.7)/.7))
                V.append((x, y, z-.12))
        for j in range(ny):
            for i in range(nx): q = j*(nx+1)+i; F.append((q, q+1, q+nx+2, q+nx+1))
        m._add(V, F, SNOW, tex="snow")
    def snowbank(m, way, seed, top=2.1, wide=1.7):
        """One long drift along a wall: way is a list of [x, y, outward x, outward y, how much of the height]. Wind has been at the top of it."""
        r = R(seed); rings = []; pts = []
        for (a, b) in zip(way, way[1:]):
            n = max(1, round(math.hypot(b[0]-a[0], b[1]-a[1])/.55)); pts += [[a[q]+(b[q]-a[q])*t/n for q in range(5)] for t in range(n)]
        pts.append(way[-1])
        for k, (x, y, ox, oy, f) in enumerate(pts):
            h = top*f*(1+.10*math.sin(k*1.3+seed)+.07*math.sin(k*2.9)); w = wide*(.45+.55*f)*(1+.14*math.sin(k*.9+seed*2)); l = math.hypot(ox, oy) or 1
            rings.append([(x+ox/l*w*d, y+oy/l*w*d, max(-.08, h*z)) for d, z in ((-.14, .86), (.05, 1.0), (.22, .93), (.40, .66), (.60, .36), (.80, .15), (1.0, -.04))])
        m.loft(rings, lambda k, i: ("#f4f8fb", "#eef3f8", "#e4ecf4", "#eaf0f6")[(i+k//3) % 4], tex="snow", closed=False)
    def snow_house(m):
        """Snow up to the eaves of a real house. It stands on the tile in front of the door, so everything is behind it. Somebody has dug as far as the window."""
        snowbank(m, [[-1.25, .42, 0, -1, .30], [-.80, .42, 0, -1, .85], [.4, .42, 0, -1, .98], [1.6, .42, 0, -1, .86], [2.45, .42, .1, -1, 1.12], [2.62, .75, 1, -.6, 1.15], [2.62, 2.6, 1, 0, .92], [2.62, 4.4, 1, 0, 1.1], [2.5, 5.6, .7, .7, 1.0], [0, 5.7, 0, 1, .88], [-2.5, 5.6, -.7, .7, 1.08], [-2.62, 4.0, -1, 0, .9], [-2.62, 1.6, -1, 0, 1.12], [-2.62, .75, -1, -.6, 1.1], [-2.45, .42, -.1, -1, .95], [-2.2, .42, 0, -1, .42]], 3)
        m.box((-1.72, .34, 1.40), (.92, .22, .98), DWOOD); m.box((-1.72, .26, 1.40), (.74, .12, .80), "#ffc65a", mat="glow"); m.box((-1.72, .19, 1.40), (.05, .05, .82), DWOOD); m.box((-1.72, .19, 1.40), (.76, .05, .05), DWOOD); m.ball((-1.72, .10, 0), 1, "#eef3f8", (.75, .62, .82), 2, .03, tex="snow")
        [m.cyl((x, .13, 2.10), 0, .050+.02*(i % 2), .30+.09*(i*7 % 4), ICE, 5, base=False) for i, x in enumerate([-2.3+k*.42 for k in range(12)])]
        m.box((-1.02, -.95, .60), (.05, .05, 1.20), DWOOD, (0, 12, 0)); m.box((-1.15, -.95, .06), (.30, .05, .34), IRON, (0, 12, 0)); m.box((-.90, -.95, 1.20), (.24, .05, .05), DWOOD, (0, 12, 0))
    def snow_hall(m):
        """This one stands two tiles in front, and leaves the door clear. The path to it has been dug, daily, by somebody who sighs."""
        for s_ in (-1, 1): snowbank(m, [[s_*1.45, -.35, s_, -.4, .12], [s_*1.50, .55, s_*.8, -.7, .34], [s_*1.75, 1.35, s_*.15, -1, .72], [s_*2.9, 1.40, 0, -1, 1.0], [s_*4.3, 1.40, s_*.1, -1, 1.12], [s_*4.65, 1.8, s_, -.6, 1.15], [s_*4.65, 4.0, s_, 0, .9], [s_*4.65, 6.4, s_, 0, 1.08], [s_*4.5, 8.6, s_*.7, .7, 1.0], [s_*2.2, 8.7, 0, 1, .85], [0, 8.7, 0, 1, .98]][::s_], 5 if s_ > 0 else 8, 2.7, 2.1)
        [m.cyl((s_*x, 1.13, 2.08), 0, .06, .34+.12*(i % 3), ICE, 5) for s_ in (-1, 1) for i, x in enumerate((1.35, 1.75, 2.2, 2.6, 3.0, 3.5, 3.9))]
    def hall_door(m): m.box((0, .36, 1.25), (1.7, .16, 2.5), "#3a4a5a"); [m.box((s*.95, .34, 1.35), (.24, .34, 2.7), DWOOD) for s in (-1, 1)]; m.box((0, .34, 2.75), (2.3, .4, .26), DWOOD); [m.box((0, .26, z), (1.5, .04, .1), IRON) for z in (.6, 1.9)]; m.ring((.25, .24, 1.2), .12, .025, GOLD, 9, 4, (90, 0, 0)); m.poly([(-.5, 2.9), (0, 3.3), (.5, 2.9)][::-1], .12, WOOD, pos=(0, .3, 0))
    def hall_chimney(m): m.ball((0, .5, 0), 1, SNOW, (1.0, 1.2, 1.3), 2, .04, tex="snow"); [m.box((-.0, -.42+i*.24, .22+i*.26), (.8, .3, .1), DWOOD) for i in range(5)]
    def jarl_throne(m): m.box((0, 0, .15), (2.0, 1.6, .3), DSTONE); m.box((0, .1, .7), (1.4, 1.0, .8), WOOD); m.box((0, .55, 1.9), (1.5, .2, 2.4), DWOOD); [m.box((s*.75, .05, 1.1), (.2, 1.0, .5), DWOOD) for s in (-1, 1)]; [m.loft(g["tube"]([(s*.7, .5, 3.0), (s*1.2, .4, 3.3), (s*1.4, .2, 3.8)], [.13, .1, .02], 6), BONE, tex="flat") for s in (-1, 1)]; m.box((0, .43, 2.2), (.9, .04, 1.3), "#2a3f5a", tex="cloth"); [m.cyl((x, -.5, .5), .06, 0, h, ICE, 5, (180, 0, 0), base=True) for x, h in ((-.5, .3), (-.2, .45), (.3, .35), (.55, .25))]
    def frost_child(m, s=1): m.box((0, 0, .12), (.6, .5, .24), DSTONE); m.box((0, 0, .6), (.34, .26, .75), ICE, top=.8); m.ball((0, 0, 1.12), .16, ICE); m.ball((0, .02, 1.2), .165, SNOW, (1, 1, .7)); m.box((s*.22, -.12, .85), (.09, .42, .09), ICE, (-10, 0, 0)); m.box((-s*.2, 0, .72), (.09, .1, .4), ICE)
    def frost_child_b(m): frost_child(m, -1)
    def hall_gong(m): [m.box((x, 0, .85), (.12, .12, 1.7), DWOOD) for x in (-.62, .62)]; m.box((0, 0, 1.72), (1.6, .14, .14), DWOOD); m.cyl((0, 0, 1.0), .5, .5, .06, GOLD, 16, (90, 0, 0)); m.ball((0, -.05, 1.0), .14, GOLD, (1, .5, 1)); [m.cyl((x, 0, 1.45), .012, .012, .3, ROPE, 4, base=True) for x in (-.2, .2)]
    def frost_patch(m): m.box((0, 0, .012), (.96, .96, .024), "#dcf0fa", tex="snow"); r = R(8); [m.box((r.uniform(-.3, .3), r.uniform(-.3, .3), .03), (.34, .03, .012), "#ffffff", (0, 0, r.uniform(0, 180))) for i in range(6)]
    def long_table(m): m.box((0, 0, .72), (3.6, 1.0, .1), WOOD); [m.box((x, 0, .36), (.14, .8, .7), DWOOD) for x in (-1.5, 1.5)]; [m.cyl((x, y, .77), .15, .17, .03, "#c3c8cc", 9, base=True) for x, y in ((-1.2, -.25), (-.4, .25), (.5, -.25), (1.3, .2))]; [m.cyl((x, y, .77), .06, .07, .2, WOOD, 7, base=True) for x, y in ((-.9, .1), (.1, -.1), (.9, .3))]; m.ball((.05, .05, .86), .2, "#8a5a34", (1.4, 1, .7), 1, .08)
    def smoke_rack(m):
        [m.box((x, y, .8), (.08, .08, 1.6), DWOOD) for x in (-.8, .8) for y in (-.35, .35)]; [m.box((0, y, z), (1.75, .05, .05), WOOD) for y, z in ((-.35, 1.55), (.35, 1.55), (0, 1.15))]
        for y, z in ((-.35, 1.5), (.35, 1.5), (0, 1.1)): [m.ball((-.6+i*.3, y, z-.22), .09, ("#9a5a2f", "#7a4a2a")[i % 2], (.55, .8, 2.2)) for i in range(5)]
        m.ball((0, 0, .03), .5, "#2a2422", (1.2, .7, .3), 1, .1); [m.ball((x, y, .12), .07, HOT, mat="glow") for x, y in ((-.2, .1), (.15, -.1), (.3, .12), (-.05, -.05))]
    def mammoth_ice(m):
        """Something very large, a very long time ago, in a very bad mood about the weather."""
        F = "#6a4a34"; m.cut = 0
        m.ball((0, .1, 1.9), 1.5, F, (.95, 1.35, .95), 2, .05, tex="fur"); m.ball((0, -1.6, 2.5), .95, F, (.9, .85, 1.05), 2, .05, tex="fur"); m.ball((0, -1.35, 3.3), .55, shade(F, .85), (1, 1, .8), 1, .08, tex="fur")
        [m.cyl((s*.75, y, 0), .42, .36, 1.4, F, 8, base=True, tex="fur") for s in (-1, 1) for y in (-.8, 1.1)]; m.loft(g["tube"]([(0, -2.3, 2.4), (0, -2.8, 1.7), (0, -2.75, .8), (.2, -2.95, .3)], [.36, .26, .18, .1], 7), F, tex="fur")
        [m.loft(g["tube"]([(s*.45, -2.2, 2.0), (s*.8, -3.0, 1.5), (s*.85, -3.7, 1.9), (s*.5, -3.9, 2.7)], [.15, .13, .1, .02], 7), "#f0e8d2", tex="flat") for s in (-1, 1)]
        r = R(11)
        for x, y, h, w in ((-2.1, .4, 4.6, 1.0), (2.1, -.3, 5.2, 1.1), (1.7, 1.9, 4.2, 1.0), (-1.5, 2.1, 5.6, 1.2), (.2, 2.7, 6.4, 1.3), (-2.0, -1.6, 2.6, .8), (2.1, -2.0, 2.2, .7), (-.6, -3.6, .9, .7), (1.0, -3.4, 1.1, .6)): m.cyl((x, y, -.2), w, w*.32, h, ICE, 6, (r.uniform(-7, 7), r.uniform(-7, 7), r.uniform(0, 60)), base=True); m.ball((x, y, .1), w*1.15, SNOW, (1, 1, .45), 1, .1)
    def icewall(m): m.ball((0, 0, .7), .8, "#7fa8c0", (1, 1, 1.5), 1, .13); m.ball((.2, .2, 1.6), .5, "#a9cfe0", (1, 1, 1.2), 1, .15); m.cyl((-.3, -.2, .4), .2, 0, 1.6, ICE, 5, (6, 5, 0), base=True)
    def pillar(m): m.box((0, 0, .1), (.9, .9, .2), DSTONE); m.cyl((0, 0, .2), .34, .3, 2.6, WOOD, 9, base=True); [m.ring((0, 0, z), .34, .05, GOLD, 9, 4) for z in (.5, 2.4)]; m.box((0, 0, 2.85), (.8, .8, .2), DWOOD)

    # ------------------------------------------------ Cinder Isle
    def cone(m):
        r = R(9); m.smooth = 50; N = 18; prof = [(6.6, -.3), (5.6, .9), (4.4, 2.5), (3.3, 4.4), (2.4, 6.5), (1.75, 8.6), (1.35, 9.2), (1.0, 8.3), (.2, 7.9)]
        V = []; F = []; C = []
        for k, (R0, z) in enumerate(prof):
            for i in range(N): a = 2*math.pi*(i+.5)/N; q = R0*(1+r.uniform(-.09, .09)*(k < 7)); V.append((math.cos(a)*q, math.sin(a)*q, z+r.uniform(-.18, .18)*(0 < k < 6)))
        for k in range(len(prof)-1):
            for i in range(N): j = (i+1) % N; F.append((k*N+i, k*N+j, (k+1)*N+j, (k+1)*N+i)); C.append(HOT if k > 5 else mix("#4a4040", "#6a4a40", min(1, k*.16+r.uniform(0, .3))))
        m._add(V, F, C, tex="rock")
        for a in (-1.35, -2.2, .9): m.loft([[Vector((math.cos(a+d)*q*1.03, math.sin(a+d)*q*1.03, z+.08)) for d in (-w, 0, w)] for q, z, w in ((1.4, 9.1, .16), (2.1, 7.5, .09), (3.0, 5.2, .07), (3.9, 3.4, .06), (4.8, 2.0, .035))], HOT, mat="glow", closed=False, caps=(False, False))
        for i in range(12): a = r.uniform(0, 6.28); q = r.uniform(5.4, 6.8); m.ball((math.cos(a)*q, math.sin(a)*q, .1), r.uniform(.4, .8), "#3a3233", (1, 1, .8), 1, .15)
    Vector = g["Vector"]
    def lava_run(m, w=1):
        m.box((0, 0, .02), (3.0, w*.98, .04), HOT, mat="glow"); r = R(w)
        for i in range(5*w): m.ball((r.uniform(-1.3, 1.3), r.uniform(-w*.4, w*.4), .03), r.uniform(.1, .2), "#2a1c1a", (1.4, 1, .25), 1, .12)
        for s in (-1, 1): [m.ball((-1.35+i*.45, s*w*.5, .02), .16, "#3a3233", (1, .7, .5), 1, .15) for i in range(7)]
    def basalt_step(m, w=1):
        lava_run(m, w); n = max(1, w)
        for i in range(n*2):
            for x in (-.5, 0, .5): m.cyl((x+.13*(i % 2), -w/2+.25+i*.5, -.1), .31, .29, .3, shade("#46424a", .95+.05*((i+int(x*2)) % 3)), 6, base=True)
    def basalt_block(m, n=1): [(m.cyl((x, -(n-1)*.45+i*.9, 0), .3, .28, .8+.1*((i+int(x*4)) % 2), shade("#46424a", 1+.06*((i+int(x*3)) % 3)), 6, base=True)) for i in range(n) for x in (-.27, .27)]
    for w in (1, 2, 3):
        P["lava_run_%d" % w] = (lambda w: lambda m: lava_run(m, w))(w); P["basalt_step_%d" % w] = (lambda w: lambda m: basalt_step(m, w))(w); P["basalt_block_%d" % w] = (lambda w: lambda m: basalt_block(m, w))(w)
    def egg_stool(m): m.ball((0, 0, .3), .36, "#7a3a24", (1, 1, 1.15), 2, .02, tex="rock"); [m.ball((math.cos(i*1.9)*.3, math.sin(i*1.9)*.3, .18+.09*(i % 4)), .07, "#d8602a", (1, 1, 1), 1, .1) for i in range(9)]; m.box((0, 0, .68), (.5, .5, .06), "#8a4a3a", (3, 2, 12), tex="cloth")
    def nest(m, egg=False):
        r = R(12)
        for i in range(26): a = i*.483; q = 1.25+.2*(i % 3-1); m.cyl((math.cos(a)*q, math.sin(a)*q, .12+.1*(i % 3)), .12, .09, 1.0, ("#2f2829", "#463c3e", "#5a3a30")[i % 3], 5, (90+r.uniform(-14, 14), 0, math.degrees(a)+r.uniform(-20, 20)))
        m.cyl((0, 0, 0), 1.1, 1.05, .1, "#1f1614", 14, base=True); [m.ball((math.cos(i*2.4)*.7, math.sin(i*2.4)*.7, .1), .11, HOT, (1, 1, .6), mat="glow") for i in range(7)]
        if egg: m.ball((0, 0, .5), .42, "#7a3a24", (1, 1, 1.2), 2, .02, tex="rock"); [m.ball((math.cos(i*1.9)*.35, math.sin(i*1.9)*.35, .36+.1*(i % 4)), .08, "#ff9a4a", mat="glow") for i in range(9)]
    def nest_egg(m): nest(m, True)
    def black_glass(m): r = R(2); [m.cyl((r.uniform(-.25, .25), r.uniform(-.25, .25), 0), .13, .02, r.uniform(.4, .9), ("#1a1a22", "#2f2f3f")[i % 2], 4, (r.uniform(-18, 18), r.uniform(-18, 18), 0), base=True, tex="metal") for i in range(6)]
    for f in (bone_gate, ossuary, open_grave, grave_filled, worn_stone, votive_rack, name_shelf, tea_stove, king_stairs, stone_king, candle_ring, brazier, toll_chest, lens_lamp, lens_lamp_dark, sea_window, light_door, kelp_heap, sand_heap, washed_up, washed_up_gone, hulk, salt_pan, salt_pan_wet, boot_case, ship_rail, ship_mast, ship_wheel, rum_pile, hammock,
              snow_house, snow_hall, hall_door, hall_chimney, jarl_throne, frost_child, frost_child_b, hall_gong, frost_patch, long_table, smoke_rack, mammoth_ice, icewall, pillar, cone, egg_stool, nest, nest_egg, black_glass): P[f.__name__] = f

def items(F, g):
    shade = g["shade"]; WD = g.get("WD", "#7a5230"); LONG = g["LONG"]; top = (62, 0, 25)
    def skull_pair(m, c, d): [m.cyl((x, 0, 0), .045, .045, .8, c, 6, (0, 90, y)) for x, y in ((0, 24), (0, -24))]; m.ball((0, 0, .1), .17, c, (1, 1.1, .9))
    def teeth(m, c, d): m.ring((0, 0, 0), .24, .06, d, 14, 5, arc=.62, rot=(0, 0, -20)); [m.box((math.cos(a)*.24, math.sin(a)*.24, .09), (.07, .06, .12), c, (0, 0, math.degrees(a)), top=.8) for a in [i*.42-.3 for i in range(10)]]
    def hand(m, c, d): m.ball((0, 0, 0), .15, c, (1, .5, 1.1)); [m.cyl((-.12+i*.08, 0, .12), .028, .02, .26+.05*(i in (1, 2)), c, 5, (0, -12+i*8, 0), base=True) for i in range(4)]; m.cyl((.14, 0, -.02), .028, .02, .2, c, 5, (0, 55, 0), base=True); m.cyl((0, 0, -.3), .05, .05, .24, c, 6, base=True)
    def ribs(m, c, d): m.cyl((0, 0, -.3), .04, .04, .75, c, 6, base=True); [m.ring((0, 0, -.12+i*.14), .22-.02*i, .025, c, 12, 4, (0, 0, 40), .78) for i in range(4)]; m.ring((-.0, -.2, .06), .09, .03, d, 8, 4, (90, 0, 0), .7)
    def socks(m, c, d): [(m.box((x, .0, .14), (.13, .13, .42), c, top=1.05, tex="cloth"), m.box((x, -.1, -.1), (.13, .32, .12), c, tex="cloth"), m.box((x, 0, .3), (.15, .15, .07), d, tex="cloth"), m.box((x, -.24, -.1), (.135, .08, .13), d, tex="cloth")) for x in (-.11, .11)]
    def lamp(m, c, d): m.cyl((0, 0, -.2), .17, .15, .1, c, 9, base=True); m.cyl((0, 0, -.1), .12, .12, .3, d, 9, base=True); [m.cyl((math.cos(a)*.14, math.sin(a)*.14, -.1), .015, .015, .3, c, 4, base=True) for a in (0, 1.57, 3.14, 4.71)]; m.cyl((0, 0, .2), .17, .04, .16, c, 9, base=True); m.ring((0, 0, .43), .08, .015, c, 9, 4, (90, 0, 0)); m.ball((0, 0, .03), .07, "#ffd86a", (1, 1, 1.6))
    def boot(m, c, d): m.box((0, .1, .16), (.2, .22, .5), c, top=1.15); m.box((0, -.08, -.12), (.2, .5, .16), c); m.box((0, -.06, -.22), (.22, .54, .05), d); m.box((0, .1, .4), (.25, .27, .08), shade(c, 1.3)); m.box((0, -.02, -.02), (.21, .06, .05), "#c9a23a")
    def bottle(m, c, d): m.lathe([(.14, -.32), (.15, -.1), (.13, .08), (.05, .2), (.05, .36), (.06, .38)], c, 10); m.cyl((0, 0, .38), .045, .045, .08, WD, 6, base=True); m.box((0, -.145, -.12), (.18, .02, .16), "#f0e6cc"); m.box((0, -.157, -.1), (.12, .01, .03), "#3a2618")
    def squid(m, c, d): m.cyl((0, 0, 0), .13, .02, .5, c, 8, base=True); m.poly([(-.2, .32), (.2, .32), (0, .52)], .03, c); m.ball((0, 0, -.02), .13, c); [m.cyl((math.cos(i)*.07, math.sin(i)*.07, -.05), .025, .008, .42, d, 4, (180+18*math.sin(i), 18*math.cos(i), 0), base=True) for i in range(7)]; [m.ball((x, -.1, 0), .035, "#15110f") for x in (-.06, .06)]
    def egg(m, c, d): m.ball((0, 0, 0), .26, c, (1, 1, 1.25), 2, .02); [m.ball((math.cos(i*1.9)*.23, math.sin(i*1.9)*.23, -.12+.09*(i % 4)), .05, d) for i in range(9)]
    def tusk(m, c, d): m.loft(g["tube"]([(-.4, 0, -.2), (-.15, 0, -.26), (.15, 0, -.12), (.35, 0, .15), (.38, 0, .4)], [.10, .09, .07, .045, .005], 8), c, tex="flat"); m.ring((-.36, 0, -.21), .1, .02, d, 8, 4, (0, 80, 0))
    def spear(m, c, d): m.cyl((0, 0, -.45), .03, .026, 1.15, WD, 6, base=True); m.cyl((0, 0, .68), .055, .03, .1, "#c9a23a", 6, base=True); m.loft(g["tube"]([(0, 0, .74), (.02, 0, .95), (.09, 0, 1.2)], [.05, .035, .003], 7), c, tex="flat")
    def nightcap(m, c, d): m.cyl((0, 0, -.12), .24, .22, .1, "#f4f4f4", 12, base=True, tex="fur"); m.loft(g["tube"]([(0, 0, -.03), (0, 0, .16), (.12, 0, .32), (.32, 0, .3), (.42, 0, .14)], [.22, .18, .12, .06, .02], 9), c, tex="cloth"); m.ball((.43, 0, .1), .07, "#f4f4f4")
    def mug(m, c, d): m.cyl((0, 0, -.14), .14, .15, .28, c, 10, base=True); m.cyl((0, 0, .141), .125, .125, .01, d, 10, base=True); m.ring((.18, 0, 0), .08, .02, c, 8, 4, (90, 0, 0))
    def bowl(m, c, d): m.lathe([(.09, -.12), (.2, -.06), (.25, .06), (.22, .06)], c, 12); m.cyl((0, 0, .03), .21, .21, .02, d, 12, base=True); [m.ball((math.cos(i*2.1)*.1, math.sin(i*2.1)*.1, .06), .045, ("#e8d8a0", "#a04a2a", "#6a8a3a")[i % 3]) for i in range(6)]
    def shell(m, c, d): m.ball((0, 0, 0), .3, c, (1.2, .9, .55), 2, .03); [m.ball((math.cos(a)*.3, math.sin(a)*.2, .03), .06, d, (1, 1, .8), 1) for a in (3.5, 4.1, 4.7, 5.3, 5.9)]; [m.ball((x, y, .14), .05, shade(c, .8), (1, 1, .5), 1) for x, y in ((-.12, .05), (.12, .05), (0, -.08))]
    def gob(m, c, d): m.cyl((0, 0, -.35), .03, .03, .8, "#8a8f96", 7, base=True); m.ball((0, 0, .5), .2, c, (1, 1, 1.15), 2, .02); m.ball((-.05, -.12, .56), .07, "#ffe8b0"); m.cyl((0, 0, -.42), .045, .04, .14, WD, 6, base=True)
    for n, f, v in (("s_shell", shell, (50, 0, 12)), ("s_glass", gob, LONG), ("s_longbones", skull_pair, top), ("s_teeth", teeth, top), ("s_hand", hand, (80, 0, 15)), ("s_ribs", ribs, (76, 0, 20)), ("s_socks", socks, (70, 0, 40)), ("s_lamp", lamp, (74, 0, 20)), ("s_boot", boot, (68, 0, 55)), ("s_bottle", bottle, (78, 0, 12)), ("s_squid", squid, (80, 25, 15)), ("s_egg", egg, (72, 0, 20)), ("s_tusk", tusk, (80, 0, 8)), ("s_spear", spear, LONG), ("s_nightcap", nightcap, (74, 0, 10)), ("s_mug", mug, (55, 0, 25)), ("s_bowl", bowl, (42, 0, 20))): F[n] = (f, v)

def chars(C, g):
    import build_beasts as b
    def goat():
        root = b.empty("root"); m = b.M(); W = "#eee8da"
        b.trunk(m, [(-.42, .04, .07, .08, .10), (-.33, .02, .14, .15, .19), (.0, 0, .18, .17, .21), (.30, .02, .16, .16, .18), (.42, .04, .07, .08, .08)], W); bo = m.obj("body", root, (0, 0, .56))
        h = b.M(3); b.trunk(h, [(.10, -.08, .08, .09, .12), (-.04, .04, .075, .08, .09), (-.14, .05, .068, .07, .07), (-.26, .0, .045, .045, .05), (-.31, .0, .032, .03, .034)], W, n=8); b.eyes(h, .062, -.13, .075, .017, "#1a1410", "#e8d880")
        for s in (-1, 1): h.loft(b.tube([(s*.04, -.04, .11), (s*.06, .04, .24), (s*.09, .15, .28)], [.026, .018, .003], 5), "#8a7a60", tex="flat"); h.loft([[(s*.06, -.02, .08), (s*.06, .02, .05)], [(s*.15, .0, .06), (s*.14, .04, .03)], [(s*.19, .02, .0), (s*.18, .04, -.01)]], W, closed=False)
        h.cyl((0, -.25, -.04), .035, .005, .15, "#d8d0bc", 5, (180, 0, 0), base=True)
        h.cyl((0, .0, .12), .13, .13, .02, "#1f2a4a", 10, base=True); h.cyl((0, .0, .13), .09, .1, .09, "#1f2a4a", 9, base=True); h.ball((0, -.09, .17), .022, "#f2cf3d")
        h.obj("head", bo, (0, -.42, .18)); b.legs(root, ((.10, -.26), (.10, .28)), .42, .21, .036, W, hind=.05); t = b.M(4); t.ball((0, .03, .02), .045, W, (1, 1.3, 1.2), tex="fur"); t.obj("tail", bo, (0, .42, .08)); return root
    def mammoth():
        root = b.empty("root"); m = b.M(); F = "#6a4a34"; D = "#4e3626"
        b.trunk(m, [(-.86, .22, .14, .14, .20), (-.74, .18, .34, .36, .42), (-.40, .14, .46, .48, .52), (.05, .04, .48, .42, .54), (.45, -.04, .43, .36, .48), (.75, -.10, .28, .26, .34), (.86, -.12, .10, .12, .16)], lambda k, i: D if 6 <= i <= 8 else F, n=12)
        for i in range(22):
            a = i*math.pi/11; x = math.cos(a)*.44; y = math.sin(a)*.72; m.cyl((x, y, -.28), .10, .02, .42, b.shade(F, .8+.05*(i % 4)), 5, (180, 0, 0), base=True, tex="fur")
        bo = m.obj("body", root, (0, 0, 1.12)); h = b.M(3); b.trunk(h, [(.16, .0, .26, .30, .32), (-.06, .06, .29, .34, .32), (-.26, .02, .25, .28, .28), (-.38, -.06, .15, .16, .18)], F, n=10); h.ball((0, -.02, .40), .20, D, (1, 1, .8), 1, .08, tex="fur"); b.eyes(h, .22, -.24, .05, .032, "#1a1410", "#e8d8b0")
        for s in (-1, 1):
            h.loft([[(s*.26, .02, .18), (s*.26, .04, -.10)], [(s*.42, .08, .16), (s*.42, .10, -.14)], [(s*.50, .12, .02), (s*.48, .12, -.10)]], D, closed=False)
            h.loft(b.tube([(s*.17, -.30, -.12), (s*.30, -.55, -.38), (s*.36, -.88, -.36), (s*.24, -1.12, -.06), (s*.12, -1.16, .16)], [.065, .062, .052, .035, .004], 7), "#f0e8d2", tex="flat")
        hd = h.obj("head", bo, (0, -.92, .26)); j = b.M(4); j.loft(b.tube([(0, .02, .04), (0, -.10, -.22), (0, -.10, -.54), (0, -.16, -.84), (0, -.28, -.98)], [.13, .11, .082, .06, .045], 8), F, tex="fur"); j.obj("jaw", hd, (0, -.38, -.06))
        b.legs(root, ((.26, -.50), (.26, .52)), .86, .40, .125, F, hind=.03); t = b.M(5); t.loft(b.tube([(0, 0, 0), (0, .10, -.14), (0, .12, -.40)], [.05, .03, .02], 5), D, tex="fur"); t.obj("tail", bo, (0, .84, .10)); return root
    C["goat"] = goat; C["mammoth"] = mammoth
