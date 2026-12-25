"""The Verge: trees, giant flowers, ruins, the treetop village, the great temple, and everything that lives in it."""
import math
from blender_lib import *
import nature as NT
from nature import trunk, clump, sprigs, limb
V = Vector; R_ = math.radians
JB = dye("#7a6248", "bark"); JB2 = dye("#5d4a36", "bark"); VINE = "#4c7a34"; ROOT = dye("#6b5236", "bark")
MOSSY = "#7f8a6c"; RUIN = dye("#98917c", "ashlar"); RUIN2 = dye("#7d7868", "rock"); TERRA = dye("#b5673f", "plaster"); TERRA2 = "#9a5230"; SOIL = dye("#3f2e20", "dirt")
ROPE = "#c8b484"; PLANK = dye("#8f6a40", "planks"); PLANK2 = dye("#7a5834", "planks"); THA = dye("#a89a55", "thatch")

def frond(m, base, a, L, w, rise, drop, col, n=6, mat="leaf", cup=.5):
    """One big leaf: rises, then hangs down at the tip."""
    ca, sa = math.cos(a), math.sin(a); R = []
    for k in range(n):
        t = k/(n-1); q = L*t; z = base[2]+rise*math.sin(t*2.0)-drop*t*t; ww = w*math.sin(math.pi*min(1, .10+t*.90))+.012
        c = V((base[0]+ca*q, base[1]+sa*q, z)); s = V((-sa, ca, 0)); R.append([c-s*ww-V((0, 0, ww*cup)), c+V((0, 0, .02)), c+s*ww-V((0, 0, ww*cup))])
    m.loft(R, lambda k, j: shade(col, 1.10-.06*k+(.07 if j else -.06)), mat, closed=False, tex="fur")
def vine(m, pts, r=.03, col=VINE, leaves=0):
    m.loft(tube(pts, [r]*len(pts), 5), col, tex="bark")
    for k in range(leaves):
        i = m.rng.randrange(len(pts)-1); p = V(pts[i]).lerp(V(pts[i+1]), m.rng.random()); a = m.rng.uniform(0, 6.3); s = m.rng.uniform(.07, .13); d = V((math.cos(a)*s, math.sin(a)*s, -.03)); u = V((-d.y, d.x, 0))*.6
        m._add([p, p+d*.6+u, p+d*1.5, p+d*.6-u], [(0, 1, 2, 3)], shade("#5f9a3c", m.rng.uniform(.8, 1.2)), "leaf", tex="fur")
def block(m, p, s, col=RUIN, rot=(0, 0, 0), top=.97): m.box(p, s, shade(col, m.rng.uniform(.86, 1.10)), rot, top)
def moss(m, p, r, flat=.3): m.ball(p, r, shade("#5c7f36", m.rng.uniform(.85, 1.1)), (1, 1, flat), 2, .10, tex="grass")

def props(P, g):
    def prop(f): P[f.__name__] = f; return f
    # ------------------------------------------------------------ trees
    def buttress(m, h, r, lean=0.0, n=6, col=JB):
        trunk(m, [(0, 0, 0), (lean*.1, 0, h*.12), (lean*.35, 0, h*.45), (lean*.8, 0, h*.8), (lean, 0, h)], [r*1.15, r*.74, r*.60, r*.54, r*.44], col, 10, .35)
        for i in range(n):
            a = i*2*math.pi/n+.3; ca, sa = math.cos(a), math.sin(a); s = V((-sa, ca, 0))*.05; L = r*(2.3+.5*(i % 2)); H = h*(.20+.05*(i % 3))
            A = [V((ca*r*.4, sa*r*.4, H)), V((ca*r*1.2, sa*r*1.2, H*.42)), V((ca*L, sa*L, .02)), V((ca*r*.4, sa*r*.4, -.03))]
            m._add([p-s for p in A]+[p+s for p in A], [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3)], shade(col, .86+.1*(i % 2)), tex="bark")
    def crown(m, c, big, col, n=6):
        clump(m, (c[0], c[1], c[2]+.35), big*.62, shade(col, 1.08), .55); sprigs(m, (c[0], c[1], c[2]+.35), big*.62, shade(col, 1.08), 6, .55)
        for i in range(n):
            a = i*2*math.pi/n+.4; q = (c[0]+math.cos(a)*big*.72, c[1]+math.sin(a)*big*.72, c[2]-.05+.22*(i % 2)); k = (.86, 1.0, .94)[i % 3]
            limb(m, (c[0], c[1], c[2]-1.2), (q[0], q[1], q[2]-.1), .14, .05, JB, .0); clump(m, q, big*(.46+.05*(i % 2)), shade(col, k), .52); sprigs(m, q, big*.48, shade(col, k), 6, .52)
    @prop
    def j_tall(m):
        m.ao = .5; m.grad = (.72, 1.08); buttress(m, 6.4, .44, .25); crown(m, (.25, 0, 6.7), 2.0, "#4f8a30")
        for x, y, z in ((1.5, .4, 6.3), (-1.0, .9, 6.4), (.3, -1.5, 6.2)): vine(m, [(x, y, z), (x+.06, y, z-1.1), (x-.04, y+.03, z-2.3)], .022, VINE, 9)
    @prop
    def j_tall_cut(m): m.ao = .5; m.grad = (.72, .98); trunk(m, [(0, 0, 0), (.03, 0, .9), (.06, 0, 2.0)], [.50, .33, .29], JB, 10, .5); buttress_low(m)
    def buttress_low(m):
        for i in range(6):
            a = i*math.pi/3+.3; ca, sa = math.cos(a), math.sin(a); s = V((-sa, ca, 0))*.05; L = 1.05+.2*(i % 2); H = 1.35+.3*(i % 3)
            A = [V((ca*.18, sa*.18, H)), V((ca*.52, sa*.52, H*.42)), V((ca*L, sa*L, .02)), V((ca*.18, sa*.18, -.03))]
            m._add([p-s for p in A]+[p+s for p in A], [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3)], shade(JB, .86+.1*(i % 2)), tex="bark")
    @prop
    def j_tall2(m):
        m.ao = .5; m.grad = (.72, 1.08); trunk(m, [(0, 0, 0), (.05, .02, .8), (-.12, .1, 2.6), (.2, .05, 4.4), (.35, 0, 5.6)], [.42, .27, .22, .20, .15], "#8a7a62", 9, .8)
        crown(m, (.35, 0, 5.7), 1.65, "#66963a", 5); vine(m, [(.30, -.28, 0), (.16, -.24, 1.2), (-.1, -.14, 2.6), (.24, -.2, 4.4)], .05, "#5a7a3a", 16); vine(m, [(1.4, .2, 5.4), (1.45, .2, 4.1), (1.38, .24, 3.0)], .02, VINE, 9)
    @prop
    def j_tall2_cut(m): m.ao = .5; m.grad = (.72, .98); trunk(m, [(0, 0, 0), (.05, .02, .8), (-.04, .06, 1.9)], [.42, .27, .23], "#8a7a62", 9, .8); vine(m, [(.30, -.28, 0), (.16, -.24, 1.0), (.02, -.2, 1.8)], .05, "#5a7a3a", 8)
    @prop
    def j_fan(m):
        m.ao = .5; trunk(m, [(0, 0, 0), (.04, 0, .7), (.02, 0, 1.5)], [.15, .09, .08], "#7d6a4c", 7, .4)
        for i in range(8):
            a = i*.785+.2; up = .55+.25*(i % 2); c = V((.02+math.cos(a)*.62, math.sin(a)*.62, 1.5+up*.55)); m.cyl(tuple((V((.02, 0, 1.45))+c)/2), .018, .014, (c-V((.02, 0, 1.45))).length, "#6f8f3c", 4, tuple(math.degrees(x) for x in (c-V((.02, 0, 1.45))).to_track_quat("Z", "Y").to_euler()))
            d = V((math.cos(a), math.sin(a), up*.5)).normalized(); s = V((-math.sin(a), math.cos(a), 0)); u = d.cross(s)
            for k in range(7): b = (k-3)*.36; e = d*math.cos(b)+s*math.sin(b); w = (e.cross(u)).normalized()*.05; q = c+e*(.62-.03*abs(k-3))-V((0, 0, .10+.02*abs(k-3))); m._add([c, c+e*.35+w, q, c+e*.35-w], [(0, 1, 2, 3)], shade("#5f9a36", .84+.06*(k % 3)+.05*(i % 2)), "leaf", tex="fur")
    @prop
    def j_banana(m):
        m.ao = .5; [m.loft(tube([(x, y, 0), (x*1.2, y*1.2, .5), (x*1.6, y*1.6, .95)], [.09, .06, .035], 6), "#8a9a4c", tex="fur") for x, y in ((0, 0), (.16, .1), (-.14, .12))]
        for i in range(8): frond(m, (0, .05, .85), i*.785+.3*(i % 2), 1.15+.18*(i % 3), .17, .55, .75+.25*(i % 2), "#6aa83c" if i % 2 else "#558f34")
    @prop
    def j_treefern(m):
        m.ao = .5; trunk(m, [(0, 0, 0), (.05, 0, .8), (.0, 0, 1.75)], [.17, .11, .12], "#4a3a2a", 8, .3)
        for i in range(11): frond(m, (0, 0, 1.75), i*2*math.pi/11, 1.35-.12*(i % 2), .16, .42, .85+.2*(i % 2), "#4f8a34" if i % 2 else "#63a03c")
        [vine(m, [(0, 0, 1.75), (math.cos(a)*.12, math.sin(a)*.12, 2.1), (math.cos(a)*.26, math.sin(a)*.26, 2.12)], .02, "#7a8f4a") for a in (.4, 2.6, 4.6)]
    @prop
    def j_drumwood(m):
        m.ao = .6; m.grad = (.78, 1.06); m.loft(tube([(0, 0, -.04), (0, 0, .35), (0, 0, 1.2), (.02, 0, 2.0), (.05, 0, 2.7)], [.62, .60, .66, .46, .28], 12), lambda k, i: shade("#a08464", .92+.10*((i+k) % 3)/2), tex="bark")
        for z, r in ((.5, .625), (.95, .655), (1.4, .625)): m.ring((0, 0, z), r, .025, "#85694c", 14, 4)
        for i in range(6):
            a = i*1.047; e = (math.cos(a)*1.15, math.sin(a)*1.15, 3.0+.2*(i % 2)); limb(m, (.05, 0, 2.5), e, .17, .06, "#a08464", .05); clump(m, e, .55, shade("#7a9a3a", .9+.1*(i % 3)), .5); sprigs(m, e, .55, "#7a9a3a", 6, .5)
        clump(m, (.05, 0, 3.4), .72, "#86a640", .5)
    @prop
    def j_heartvine(m):
        m.ao = .6; trunk(m, [(0, 0, 0), (.05, 0, .8), (-.05, .04, 1.9), (.12, 0, 2.7)], [.26, .19, .15, .06], "#6d6458", 8, .4)
        for q in range(3):
            pts = [(math.cos(k*.75+q*2.1)*(.36-.05*k*.6), math.sin(k*.75+q*2.1)*(.36-.05*k*.6), k*.42) for k in range(7)]; vine(m, pts, .075-.012*q, ("#8a3f35", "#9a4c3c", "#6a7a38")[q], 7)
        for a, z in ((.6, 1.1), (2.4, 1.7), (4.2, .8), (5.2, 2.2)): m.ball((math.cos(a)*.32, math.sin(a)*.32, z), .10, "#c83a40", (1, 1, 1.15), 1); m.cyl((math.cos(a)*.32, math.sin(a)*.32, z+.09), .03, 0, .08, VINE, 4, base=True)
    def knuckle(m, fruit):
        m.ao = .5; trunk(m, [(0, 0, 0), (.06, 0, .5), (-.02, .03, 1.1)], [.13, .08, .06], "#7a5a48", 7, .5)
        for x, y, z, r in ((0, 0, 1.7, .52), (.4, .1, 1.4, .36), (-.38, -.1, 1.42, .38), (.02, -.4, 1.35, .34)): clump(m, (x, y, z), r, "#5a8a44"); sprigs(m, (x, y, z), r, "#5a8a44", 5)
        if fruit:
            for a, z in ((.4, 1.2), (1.6, 1.5), (2.7, 1.15), (3.9, 1.35), (5.0, 1.1), (5.7, 1.6)): x, y = math.cos(a)*.56, math.sin(a)*.56; [m.ball((x+dx, y, z+dz), .065, "#a04a9a", sub=1) for dx, dz in ((0, 0), (.06, .05), (-.05, .06), (.01, .10))]
    @prop
    def j_knuckle(m): knuckle(m, True)
    @prop
    def j_knuckle_bare(m): knuckle(m, False)
    @prop
    def j_bush(m):
        m.ao = .5
        for i in range(9): frond(m, (0, 0, .05), i*.698, .62+.12*(i % 3), .12, .42, .30, "#4f8f38" if i % 2 else "#3f7a30", 5)
    # ------------------------------------------------------------ giant flowers
    @prop
    def j_flower_red(m):
        m.ao = .5
        for i in range(5):
            a = i*2*math.pi/5; ca, sa = math.cos(a), math.sin(a); s = V((-sa, ca, 0)); R = [[V((ca*q, sa*q, z))+s*w*k for k in (-1, 0, 1)] for q, w, z in ((.22, .16, .16), (.5, .34, .22), (.80, .30, .14), (.98, .10, .04))]; m.loft(R, lambda k, j: ("#b8432f", "#c8543a", "#a83a2c")[k % 3], closed=False, tex="cloth"); 
            for t, o in ((.45, .1), (.6, -.12), (.72, .08), (.55, -.02)): m.ball((ca*t-sa*o, sa*t+ca*o, .225-.05*(t > .7)), .045, "#ecc9a8", (1, 1, .35))
        m.lathe([(.30, .10), (.36, .26), (.27, .33), (.20, .24), (.18, .08)], ["#c8603c", "#e0a070", "#7a2a22", "#5a1a18"], 12); m.cyl((0, 0, .10), .18, .18, .03, "#3a1210", 10); [m.cyl((math.cos(a)*.08, math.sin(a)*.08, .11), .022, .012, .12, "#e8b060", 4, base=True) for a in range(6)]
        [m.ball((math.cos(a)*.75, math.sin(a)*.75, .01), .2, "#3f5a26", (1.2, 1, .2), 1, tex="grass") for a in (.6, 2.5, 4.4)]
    @prop
    def j_flower_tall(m):
        m.ao = .4; m.loft(tube([(0, 0, 0), (.05, 0, .7), (.02, 0, 1.5), (-.16, 0, 1.95)], [.075, .055, .05, .05], 6), "#5f8f3a", tex="fur"); [frond(m, (0, 0, .1+.2*i), i*2.2, .75, .14, .5, .45, "#4f8a34") for i in range(4)]
        c = V((-.24, 0, 2.02)); m.cyl((-.42, 0, 1.94), .05, .16, .34, "#e8d070", 8, (0, -65, 0))
        for i in range(6):
            a = i*math.pi/3; d = V((-.9, 0, -.42)).normalized(); u = V((0, 1, 0)); w = d.cross(u); e = u*math.cos(a)+w*math.sin(a); s = d.cross(e); R = [[c+d*q+e*o+s*k*ww for k in (-1, 0, 1)] for q, o, ww in ((.05, .06, .05), (.38, .20, .17), (.66, .42, .16), (.72, .66, .03))]; m.loft(R, lambda k, j: shade("#d870b0" if i % 2 else "#e88ac0", 1.08-.08*k), "leaf", closed=False, tex="cloth")
        m.cyl((-.66, 0, 1.82), .03, .015, .6, "#f0d860", 5, (0, -65, 0)); m.ball((-.93, 0, 1.70), .06, "#e0a030")
    @prop
    def j_pitchers(m):
        m.ao = .5
        for x, y, h, c in ((0, 0, .62, "#a84a4a"), (.28, .12, .46, "#8a9a3c"), (-.26, .08, .5, "#b85a48"), (.06, -.26, .38, "#94a040")):
            m.lathe([(.03, 0), (.10, h*.25), (.12, h*.55), (.085, h*.85), (.13, h), (.10, h*1.02), (.06, h*.8)], [c, shade(c, 1.1), c, shade(c, 1.15), "#e0b070", "#4a1a1a"], 8, (x, y, 0)); m._add([(x-.08, y+.08, h), (x+.08, y+.08, h), (x+.10, y-.04, h+.20), (x-.10, y-.04, h+.20)], [(0, 1, 2, 3)], shade(c, .9), tex="fur")
        [frond(m, (0, 0, .02), i*1.05+.5, .5, .09, .15, .12, "#5a8f3a", 4) for i in range(6)]
    @prop
    def j_lily(m):
        m.ao = 0; m.ground = False
        for x, y, r, c in ((0, 0, .46, "#5a9a40"), (.62, .32, .30, "#4a8a38"), (-.46, .44, .26, "#6aa848"), (.10, -.62, .24, "#5a9a40")):
            n = 12; m._add([(x, y, .03)]+[(x+math.cos(k*2*math.pi/n+.35)*r, y+math.sin(k*2*math.pi/n+.35)*r, .05+.02*(k % 2)) for k in range(n)], [(0, k+1, k+2) for k in range(n-1)], c, tex="fur")
        for i in range(8): a = i*.785; e = V((math.cos(a), math.sin(a), 0)); s = V((-e.y, e.x, 0))*.06; c = V((.08, .06, .05)); m._add([c, c+e*.10+s+V((0, 0, .10)), c+e*.18+V((0, 0, .20)), c+e*.10-s+V((0, 0, .10))], [(0, 1, 2, 3)], "#f0b8d0" if i % 2 else "#f8e0ec")
        m.ball((.08, .06, .12), .05, "#f0c840")
    # ------------------------------------------------------------ the falls
    @prop
    def j_falls(m):
        """A cliff 15 wide and 5 deep with the river coming over it. Front is -y. The middle of its foot is at (0, 0)."""
        m.smooth = 32; m.ao = .8; m.aod = 1.2; m.grad = (.70, 1.10); rk = "#7d776c"
        def slab(x, y, w, d, h, k=1.0): m.loft([[V((x+sx*w/2*f+m.rng.uniform(-.18, .18), y+sy*d/2*f+m.rng.uniform(-.18, .18), z)) for sx, sy in ((-1, -1), (-.3, -1.12), (.4, -1.05), (1, -1), (1.08, 0), (1, 1), (0, 1.05), (-1, 1), (-1.06, .1))] for z, f in ((-1.2, 1.12), (h*.35, 1.03), (h*.7, .97), (h, .86))], lambda q, i: shade(rk, k*(.86+.10*((i*2+q) % 4)/3)), tex="rock")
        slab(-4.9, 1.4, 4.6, 4.8, 5.6, .95); slab(4.9, 1.4, 4.8, 5.0, 6.2, 1.0); slab(0, 2.1, 6.4, 3.8, 6.8, .84); slab(-7.0, .6, 2.6, 3.6, 3.2, 1.05); slab(7.2, .4, 2.6, 3.4, 3.8, .92); slab(-2.9, -.4, 1.6, 1.8, 2.1, 1.02); slab(2.8, -.5, 1.8, 1.6, 1.6, .98); slab(4.2, -.9, 1.5, 1.4, 1.0, 1.05)
        for x, y, z, r in ((-5, 1.4, 5.55, 2.1), (5, 1.4, 6.15, 2.2), (-7, .6, 3.15, 1.1), (7.2, .4, 3.75, 1.1), (-2.9, -.4, 2.05, .7), (2.8, -.5, 1.55, .7), (-2.6, 2.6, 6.75, 1.2), (2.6, 2.6, 6.75, 1.2)): moss(m, (x, y, z), r, .22)
        # The water. Black is what falls and white is what it throws up: falls.gdshader paints both and keeps them moving.
        R = []
        for y, z, w in ((3.6, 6.92, 1.5), (2.0, 6.94, 1.42), (.35, 6.95, 1.35), (.02, 6.84, 1.34), (-.16, 6.5, 1.36), (-.27, 5.9, 1.40), (-.35, 5.2, 1.46), (-.42, 4.1, 1.52), (-.50, 3.0, 1.60), (-.59, 1.9, 1.70), (-.70, .9, 1.82), (-.82, .2, 1.96), (-.98, -.4, 2.15)):
            ruck = lambda s: .07*math.sin(z*2.3+s*1.7)+.05*math.sin(z*5.1+s)
            R.append([V((-w+ruck(1)+(2*w+ruck(4)-ruck(1))*k/18, y-.12*math.sin(math.pi*k/18)-.07*math.sin(k*1.3+z*.8), z)) for k in range(19)])
        m.loft(R, "#000000", mat="fall", closed=False, tex="flat", lit=True)
        for i in range(22): m.ball((-2.25+i*.215, -1.25-.38*(i % 4)-.12*math.sin(i*2.1), -.20), .26+.10*(i % 3), "#ffffff", (1.15, .95, .55), 2, .12, tex="flat", mat="fall", lit=True)
        for x, y, z in ((-3.6, -.9, 5.4), (3.4, -1.0, 6.0), (6.2, -1.3, 5.9), (-6.0, -1.2, 5.3)): vine(m, [(x, y, z), (x+.1, y-.15, z-1.4), (x-.05, y-.2, z-2.8)], .05, VINE, 18)
        for x, y, z in ((-5.6, 2.2, 5.9), (5.8, 1.8, 6.5), (3.9, .6, 6.4)): [frond(m, (x, y, z), i*.9+x, .9, .13, .5, .5, "#5a9a3a") for i in range(7)]
    # ------------------------------------------------------------ ruins
    @prop
    def ruin_wall(m):
        m.ao = .7
        for r in range(5):
            for k in range(4):
                if r == 4 and k in (0, 3) or r == 3 and k == 3: continue
                block(m, (-.75+k*.5+(.1 if r % 2 else -.04), 0, .2+r*.4), (.48, .5, .38))
        moss(m, (-.2, 0, 2.0), .34); moss(m, (.7, .02, 1.22), .26); vine(m, [(-.5, -.28, 1.9), (-.45, -.3, 1.1), (-.52, -.3, .2)], .03, VINE, 10)
    @prop
    def ruin_low(m):
        m.ao = .7; [block(m, (-.75+k*.5+(.1 if r else 0), 0, .2+r*.38), (.48, .5, .38)) for r in range(2) for k in range(4) if not (r and k in (1, 3))]; moss(m, (.2, 0, .42), .3); moss(m, (-.7, 0, .80), .22); block(m, (.3, -.5, .14), (.42, .4, .3), rot=(8, 0, 30))
    @prop
    def ruin_column(m):
        m.ao = .7; block(m, (0, 0, .15), (.95, .95, .3)); [m.cyl((0, 0, .3+i*.62), .34, .33, .60, shade(RUIN, .92+.08*(i % 2)), 10, base=True) for i in range(5)]; block(m, (0, 0, 3.52), (.9, .9, .28)); moss(m, (0, 0, 3.66), .42); vine(m, [(.36, -.1, 3.4), (.2, -.34, 2.4), (-.2, -.34, 1.4), (-.36, 0, .5)], .035, VINE, 14)
    @prop
    def ruin_stump(m): m.ao = .7; block(m, (0, 0, .15), (.95, .95, .3)); m.cyl((0, 0, .3), .34, .33, .6, RUIN, 10, base=True); m.cyl((.04, 0, .85), .34, .28, .42, shade(RUIN, .9), 10, (14, 8, 0), base=True); moss(m, (0, 0, 1.2), .26); m.cyl((.9, -.5, .28), .30, .29, .7, shade(RUIN, .88), 10, (90, 0, 35))
    @prop
    def ruin_arch(m):
        m.ao = .7; m.aod = .8
        for x in (-1.6, 1.6): [block(m, (x+m.rng.uniform(-.03, .03), 0, .3+i*.6), (.82-.02*i, .9, .58)) for i in range(5)]
        for i in range(7): a = math.pi*(i+.5)/7; block(m, (-math.cos(a)*1.6, 0, 3.0+math.sin(a)*1.25), (.70, .9, .62), rot=(0, -90+math.degrees(a), 0), top=.9)
        moss(m, (0, 0, 4.55), .6); moss(m, (-1.6, 0, 3.4), .4); [vine(m, [(x, -.48, z), (x+.05, -.5, z-.8), (x-.03, -.5, z-1.7)], .03, VINE, 10) for x, z in ((-1.1, 4.0), (.5, 4.3), (1.5, 3.4), (-.2, 4.4))]
    @prop
    def ruin_head(m):
        """A great stone face, sunk to the chin. It is wearing a straw hat, if you look."""
        m.ao = .8; m.aod = .8; m.smooth = 40; c = RUIN2; m.loft([oval((0, 0, z), rx, ry, 12, 2.8) for z, rx, ry in ((-.3, 1.0, .95), (.4, 1.15, 1.1), (1.3, 1.22, 1.12), (2.1, 1.15, 1.05), (2.5, .95, .9))], lambda k, i: shade(c, .92+.08*((i+k) % 2)), tex="rock")
        m.box((0, -1.22, 1.25), (.34, .4, .85), shade(c, 1.06), (8, 0, 0), .7); [m.box((x, -1.10, 1.58), (.62, .22, .14), shade(c, .95), (0, 0, 0)) for x in (-.52, .52)]; [m.ball((x, -1.10, 1.36), .17, "#5a564c", (1.4, .4, .8)) for x in (-.52, .52)]; m.box((0, -1.14, .58), (.9, .22, .12), shade(c, .9)); m.box((0, -1.12, .44), (.7, .22, .12), shade(c, 1.02))
        m.lathe([(1.9, 2.05), (1.95, 2.16), (1.25, 2.34), (1.12, 2.9), (.5, 3.1), (.02, 3.12)], [shade(c, 1.08), shade(c, .95), shade(c, 1.04), c, shade(c, 1.06)], 16, tex="rock"); m.ring((0, 0, 2.42), 1.22, .07, shade(c, .8), 16, 4)
        moss(m, (.5, .1, 3.02), .6); moss(m, (-1.3, -.6, 2.22), .45); vine(m, [(-1.5, -1.0, 2.1), (-1.3, -1.15, 1.2), (-1.35, -1.1, .2)], .04, VINE, 14)
    @prop
    def ruin_trowel(m):
        """Dr. Orme calls it a ceremonial blade."""
        m.ao = .7; m.poly([(-.85, 1.6), (0, -.6), (.85, 1.6), (.5, 2.5), (-.5, 2.5)], .22, shade("#8a9088", .9), rot=(-12, 0, 6), tex="metal"); m.cyl((-.10, .52, 2.9), .13, .12, .8, "#7a8078", 8, (-12, 0, 0)); m.cyl((-.12, .74, 3.7), .24, .20, 1.3, ROOT, 9, (-12, 0, 0)); moss(m, (0, .1, .1), .8, .4); vine(m, [(-.6, -.1, .1), (-.2, .0, 1.0), (.2, .2, 2.0), (0, .5, 3.0)], .05, VINE, 16)
    @prop
    def ruin_floor(m): m.ao = .3; m.aod = .2; [block(m, (-.75+i*.5+.03*(j % 2), -.75+j*.5, .02+m.rng.uniform(-.02, .02)), (.47, .47, .08)) for i in range(4) for j in range(4) if (i*5+j*3) % 7]
    @prop
    def big_pot(m): m.ao = .7; m.lathe([(.42, 0), (.62, .85), (.74, .85), (.76, 1.12), (.60, 1.12), (.58, .95)], [TERRA, TERRA2, shade(TERRA, 1.1), TERRA, TERRA2], 14); m.cyl((0, 0, .96), .58, .58, .04, SOIL, 12)
    @prop
    def big_pot_broken(m): m.ao = .7; m.lathe([(.42, 0), (.55, .5), (.50, .48), (.40, .10)], [TERRA, shade(TERRA, .8), TERRA2], 14); m.cyl((0, 0, .3), .44, .46, .1, SOIL, 10); [m.box((x, y, .07), (.35, .3, .06), TERRA, (12, 6, a)) for x, y, a in ((.7, -.2, 30), (.55, .45, 80), (-.7, .3, 10))]; [frond(m, (0, 0, .35), i*1.2, .6, .1, .4, .3, "#5a9a3a", 5) for i in range(5)]
    # The great temple: three steps, wider at the top than at the bottom, and something enormous growing out of it.
    def temple_base(m, low):
        m.ao = .8; m.aod = 1.6
        for k, (r, z, h) in enumerate(((9.4, 0, 1.5), (8.4, 1.5, 1.5))): m.box((0, 0, z+h/2), (r*2, r*2, h), shade(RUIN, .95+.04*k), top=.985, tex="ashlar"); m.box((0, 0, z+h-.12), (r*2+.24, r*2+.24, .24), shade(RUIN, 1.08), tex="ashlar")
        for i in range(8): m.box((0, -9.3-1.7+i*.42, .19+i*.375), (4.4, .5, .38), shade(RUIN, .98+.06*(i % 2)), tex="ashlar")
        [m.box((x, -9.9, .9), (.7, 2.6, 1.8), shade(RUIN, .9), top=.94, tex="ashlar") for x in (-2.6, 2.6)]
        if low: moss(m, (5, -5, 3.0), 2.2, .16); moss(m, (-6, 4, 3.0), 2.0, .16); return
        m.box((0, 0, 5.2), (13.2, 13.2, 4.4), shade(RUIN, .93), top=1.10, tex="ashlar"); m.box((0, 0, 8.0), (16.4, 16.4, 1.7), shade(RUIN, 1.04), top=1.02, tex="ashlar"); m.box((0, 0, 7.18), (15.2, 15.2, .16), shade(RUIN, .7), tex="ashlar"); m.box((0, 0, 8.72), (14.6, 14.6, .34), SOIL, tex="dirt")
        for x in (-5.2, -3.5, 3.5, 5.2): m.cyl((x, -7.6, 3.0), .42, .38, 4.2, shade(RUIN, 1.05), 10, base=True)
        m.box((0, -6.75, 4.5), (3.0, .5, 3.2), "#1a1613"); m.box((0, -7.0, 6.3), (4.2, .7, .6), shade(RUIN, 1.1), tex="ashlar"); [m.box((x, -7.0, 4.5), (.6, .6, 3.1), shade(RUIN, 1.02), tex="ashlar") for x in (-1.8, 1.8)]
        for i in range(5): m.box((-5.2+i*2.6, -8.32, 8.0), (1.0, .12, .9), shade(RUIN, .78), rot=(0, 45 if i % 2 else 0, 0), tex="ashlar")
    @prop
    def j_temple(m):
        temple_base(m, False)
        trunk(m, [(0, 0, 8.4), (.3, 0, 10.2), (-.2, .2, 12.4), (.4, 0, 14.6)], [2.1, 1.35, 1.1, .9], "#6f5b42", 12, .9)
        for a, L in ((.5, 8.3), (1.9, 8.0), (2.8, 8.6), (3.9, 8.2), (5.2, 8.4), (5.9, 8.0), (4.55, 8.2)):
            ca, sa = math.cos(a), math.sin(a); k = 8.7/max(abs(ca), abs(sa)); m.loft(tube([(ca*1.2, sa*1.2, 9.6), (ca*4.5, sa*4.5, 9.3), (ca*k*.96, sa*k*.96, 9.05), (ca*k*1.03, sa*k*1.03, 7.6), (ca*k*.90, sa*k*.90, 5.2), (ca*k*.98, sa*k*.98, 3.0), (ca*k*1.16, sa*k*1.16, 0)], [.62, .5, .42, .36, .30, .26, .18], 7), shade("#6f5b42", .9+.1*(int(L*10) % 3)/2), tex="bark")
        for i in range(9):
            a = i*2*math.pi/9; r = 5.2 if i % 2 else 4.2; q = (math.cos(a)*r, math.sin(a)*r, 14.2+1.0*(i % 3)); limb(m, (.3, 0, 13.4), q, .6, .2, "#6f5b42", .2); clump(m, q, 2.5, shade("#4a8230", .86+.1*(i % 3)), .55); sprigs(m, q, 2.6, "#4a8230", 14, .55)
        clump(m, (.3, 0, 16.8), 3.6, "#5a9436", .5); sprigs(m, (.3, 0, 16.8), 3.6, "#5a9436", 20, .5)
        for a, z in ((1.1, 14), (2.3, 15.5), (4.2, 13.6), (5.5, 15.2), (3.2, 13.8), (.2, 13.7)): c = V((math.cos(a)*7.2, math.sin(a)*7.2, z)); m.ball(c, .55, "#d8486a", (1, 1, .8), 1, .1, tex="cloth"); [m.ball(c+V((math.cos(b)*.6, math.sin(b)*.6, -.1)), .36, "#e8708a", (1, 1, .5), 1, tex="cloth") for b in (0, 1.25, 2.5, 3.75, 5.0)]
        for x, y in ((-6, -8.6), (-2.2, -8.7), (3.4, -8.7), (7.2, -8.5), (8.7, -3), (8.7, 4), (-8.7, 2)): vine(m, [(x, y, 8.8), (x*1.01, y*1.02, 7.0), (x, y, 5.6), (x*1.01, y, 4.2)], .09, VINE, 26)
        for x, y, r in ((6, -7.6, 1.5), (-6.8, -7.4, 1.7), (7.6, 5, 1.6), (-7.5, 4, 1.4)): moss(m, (x, y, 3.0), r, .22)
    @prop
    def j_temple_cut(m): temple_base(m, True); m.box((0, 0, 3.02), (13.0, 13.0, .1), shade(RUIN, .7), tex="flags")
    @prop
    def temple_door(m): m.ao = .7; m.box((0, .1, 1.5), (3.0, .4, 3.0), "#171310"); [m.box((x, 0, 1.5), (.5, .7, 3.0), RUIN, tex="ashlar") for x in (-1.45, 1.45)]; m.box((0, 0, 3.2), (3.6, .8, .5), shade(RUIN, 1.08), tex="ashlar"); m.box((0, -.12, 1.4), (2.3, .3, 2.7), RUIN2); [m.box((x, -.29, 1.9), (.5, .06, .5), shade(RUIN, 1.15), (0, r, 0)) for x, r in ((-.7, 0), (0, 45), (.7, 0))]; m.box((0, -.30, .9), (1.9, .05, .10), shade(RUIN, .7)); moss(m, (.9, 0, 3.45), .4)
    @prop
    def boot_scraper(m): m.ao = .6; m.box((0, 0, .05), (1.9, .9, .10), RUIN2); m.box((0, 0, .34), (1.5, .08, .16), "#6a6e70"); [m.box((x, 0, .2), (.12, .3, .4), RUIN) for x in (-.8, .8)]; m.ball((.2, -.1, .12), .16, SOIL, (1.3, 1, .4)); m.ball((-.4, .15, .11), .12, SOIL, (1.3, 1, .4))
    # ------------------------------------------------------------ rope bridges and the village
    @prop
    def rope_bridge(m):
        """One tile of a bridge that runs along x and is two tiles wide."""
        m.ao = .4; m.ground = False; [m.box((-.4+i*.2, 0, .02+.012*(i % 2)), (.165, 1.86, .05), shade(PLANK, .84+.09*((i*3) % 4)), (0, 0, (i % 3-1)*1.4)) for i in range(5)]
        for y in (-.96, .96): m.cyl((0, y, .02), .03, .03, 1.02, ROPE, 5, (0, 90, 0)); m.cyl((0, y, .86), .028, .028, 1.02, ROPE, 5, (0, 90, 0)); [m.cyl((x, y, .44), .014, .014, .84, ROPE, 4, (0, a, 0)) for x, a in ((-.25, 16), (.25, -16))]
    @prop
    def rope_post(m): m.ao = .5; [(m.cyl((0, y, -.3), .11, .09, 1.6, ROOT, 7, base=True), m.ring((0, y, .9), .11, .035, ROPE, 8, 4), m.ring((0, y, .82), .11, .035, shade(ROPE, .9), 8, 4)) for y in (-1.02, 1.02)]
    @prop
    def deck_rail(m): m.ao = .4; [m.cyl((x, 0, 0), .05, .04, .86, ROOT, 6, base=True) for x in (-.48,)]; m.cyl((0, 0, .80), .028, .028, 1.02, ROPE, 5, (0, 90, 0)); m.cyl((0, 0, .45), .022, .022, 1.02, ROPE, 5, (0, 90, 0))
    @prop
    def deck_edge(m): m.ao = .3; m.ground = False; m.box((0, 0, -.14), (1.02, .16, .24), PLANK2); m.box((0, .5, -.34), (.16, 1.2, .16), ROOT)
    @prop
    def deck_leg(m):
        """A living trunk that carries the platforms. It stands 6 under the floor."""
        m.ao = .5; m.ground = False; m.grad = (.60, .95); trunk(m, [(0, 0, -6.4), (.1, 0, -5.0), (.05, 0, -2.4), (0, 0, -.15)], [.95, .58, .48, .44], JB, 10, .5); [limb(m, (0, 0, -1.7), (math.cos(a)*1.7, math.sin(a)*1.7, -.22), .22, .12, JB, .1) for a in (.4, 1.97, 3.5, 5.1)]
    @prop
    def deck_tree(m):
        """The same trunk where it comes up through the floor. Its crown starts well over everybody's head."""
        m.ao = .5; m.ground = False; m.grad = (.8, 1.06); trunk(m, [(0, 0, -6.4), (.1, 0, -5.0), (.05, 0, -2.4), (0, 0, 0), (-.08, 0, 1.6), (-.04, 0, 2.7)], [1.0, .62, .52, .46, .42, .30], JB, 10, .5); [limb(m, (0, 0, -1.7), (math.cos(a)*1.7, math.sin(a)*1.7, -.22), .22, .12, JB, .1) for a in (.4, 1.97, 3.5, 5.1)]
        for i in range(5): a = i*1.257+.5; q = (math.cos(a)*1.0, math.sin(a)*1.0, 3.0+.25*(i % 2)); limb(m, (-.04, 0, 2.4), q, .16, .06, JB, .05); clump(m, q, .62, shade("#5a8f34", .88+.1*(i % 3)), .55); sprigs(m, q, .64, "#5a8f34", 6, .55)
        m.ring((0, 0, .5), .46, .05, ROPE, 10, 4); m.ring((0, 0, .6), .46, .05, shade(ROPE, .9), 10, 4)
    @prop
    def tree_hut(m):
        """A hut 4 wide and 3 deep, open at the front (-y)."""
        m.ao = .7; m.aod = .8; m.grad = (.84, 1.05); m.box((0, 0, .05), (3.9, 2.9, .10), PLANK2)
        for x, y in ((-1.8, -1.3), (1.8, -1.3), (-1.8, 1.3), (1.8, 1.3)): m.cyl((x, y, 0), .11, .09, 2.2, ROOT, 7, base=True)
        m.box((0, 1.32, 1.05), (3.5, .10, 1.95), "#a58a58", tex="straw"); [m.box((x, .15, .95), (.10, 2.3, 1.75), "#9a8052", tex="straw") for x in (-1.8, 1.8)]; [m.box((0, 1.25, z), (3.5, .06, .08), ROOT) for z in (.5, 1.3)]
        m.box((0, -1.05, .48), (3.3, .5, .95), PLANK); m.box((0, -1.08, .98), (3.5, .66, .08), PLANK2)
        for k, (r, z, h) in enumerate(((2.75, 2.0, .75), (2.15, 2.5, .8), (1.40, 3.05, .75))): m.loft([oval((0, 0, z), r, r*.80, 14), oval((0, 0, z+h), r*.42, r*.34, 14)], lambda q, i: shade(THA, .86+.12*((i*3+k) % 4)/3), tex="thatch", caps=(True, True))
        m.cyl((0, 0, 3.75), .05, .02, .5, ROOT, 5, base=True)
    @prop
    def tree_hut_round(m):
        """Somebody's house. Round, shut, and 3 by 3."""
        m.ao = .7; m.grad = (.84, 1.05); m.lathe([(1.25, 0), (1.32, .9), (1.22, 1.9)], "#a58a58", 14, tex="straw"); [m.ring((0, 0, z), r, .04, ROOT, 14, 4) for z, r in ((.45, 1.31), (1.35, 1.29))]; m.box((0, -1.24, .85), (.8, .16, 1.6), "#4a3524"); m.box((0, -1.32, .85), (.66, .06, 1.45), "#6f8a5a", tex="cloth"); m.box((.86, -.98, 1.15), (.42, .1, .42), "#31505f", (0, 0, 41))
        for k, (r, z, h) in enumerate(((1.95, 1.7, .8), (1.45, 2.25, .85), (.85, 2.85, .7))): m.loft([oval((0, 0, z), r, r, 14), oval((0, 0, z+h), r*.40, r*.40, 14)], lambda q, i: shade(THA, .82+.12*((i*3+k) % 4)/3), tex="thatch")
        m.cyl((.62, -1.5, 1.9), .012, .012, .5, ROPE, 4); m.lathe([(.05, 1.42), (.13, 1.5), (.12, 1.66), (.05, 1.72)], "#e8b050", 8, (.62, -1.5, 0))
    @prop
    def hang_lamp(m): m.ao = .3; m.cyl((0, 0, 0), .05, .035, 2.0, ROOT, 6, base=True); m.cyl((.22, 0, 1.95), .025, .025, .5, ROOT, 5, (0, 90, 0)); m.cyl((.42, 0, 1.78), .01, .01, .3, ROPE, 4); m.lathe([(.05, 1.38), (.14, 1.46), (.14, 1.60), (.06, 1.68)], "#f0c060", 8, (.42, 0, 0)); m.lathe([(.15, 1.45), (.155, 1.48), (.15, 1.48)], ROOT, 8, (.42, 0, 0))
    @prop
    def washing(m): m.ao = .2; [m.cyl((x, 0, 0), .05, .04, 1.7, ROOT, 6, base=True) for x in (-1.3, 1.3)]; m.cyl((0, 0, 1.6), .012, .012, 2.6, ROPE, 4, (0, 90, 0)); [m.box((x, 0, 1.6-h/2), (w, .03, h), c, (3, 0, 0), t, tex="cloth") for x, w, h, c, t in ((-.9, .36, .6, "#c86a4a", 1), (-.42, .30, .75, "#d8c89a", 1.2), (.05, .42, .5, "#5a8a8a", 1), (.5, .16, .42, "#e0d8c0", 1), (.72, .16, .42, "#e0d8c0", 1), (1.02, .28, .6, "#8a5a7a", 1.1))]
    @prop
    def rope_ladder(m): m.ao = .3; [m.cyl((x, 0, 3.2), .025, .025, 6.4, ROPE, 5) for x in (-.24, .24)]; [m.cyl((0, 0, .3+i*.36), .03, .03, .56, PLANK, 5, (0, 90+(i % 3-1)*4, 0)) for i in range(17)]; m.box((0, .05, .03), (.7, .5, .06), PLANK2)
    @prop
    def ladder_hole(m): m.ao = .3; m.box((0, 0, .01), (.86, .86, .04), "#1a1410"); [m.box(p, s, PLANK2) for p, s in (((0, .46, .05), (1.0, .10, .10)), ((-.46, 0, .05), (.10, 1.0, .10)), ((.46, 0, .05), (.10, 1.0, .10)))]; [m.cyl((x, .30, .02), .025, .025, 1.0, ROPE, 5, (-16, 0, 0), base=True) for x in (-.24, .24)]; [m.cyl((x, .46, 0), .05, .045, .95, ROOT, 6, base=True) for x in (-.34, .34)]
    @prop
    def hoist(m): m.ao = .5; m.cyl((0, .3, 0), .10, .08, 2.6, ROOT, 7, base=True); m.box((0, -.25, 2.5), (.12, 1.5, .12), ROOT); m.cyl((0, -.85, 2.36), .13, .13, .08, PLANK, 9, (0, 90, 0)); m.cyl((0, -.85, 1.3), .015, .015, 2.0, ROPE, 4); m.lathe([(.18, .12), (.26, .5), (.22, .5), (.20, .2)], PLANK, 9, (0, -.85, 0)); m.ring((0, .3, .9), .12, .06, ROPE, 9, 5)
    # ------------------------------------------------------------ the treetop course
    @prop
    def tree_rope(m): m.ao = .4; m.cyl((0, .34, 0), .09, .07, 1.7, ROOT, 7, base=True); [m.ring((0, .34, z), .09, .03, ROPE, 8, 4) for z in (1.4, 1.5)]; m.cyl((0, -.9, 1.35), .02, .02, 2.5, ROPE, 5, (97, 0, 0)); m.cyl((0, -.7, .12), .035, .035, 2.2, ROPE, 6, (92, 0, 0)); m.box((0, .2, .05), (.6, .6, .10), PLANK2)
    @prop
    def tree_swing(m): m.ao = .4; m.cyl((-.42, 0, 0), .10, .08, 3.0, ROOT, 7, base=True); m.box((-.05, -.3, 2.9), (.12, 1.6, .12), ROOT, (0, 0, -30)); m.cyl((.22, -.55, 1.7), .03, .03, 2.3, VINE, 5, (6, 0, 0)); m.ring((.22, -.68, .52), .13, .035, ROPE, 9, 4, (90, 0, 0)); m.ball((.22, -.6, 1.1), .05, ROPE)
    @prop
    def tree_branch(m): m.ao = .5; m.loft(tube([(0, .4, .10), (.04, -.6, .16), (-.04, -1.6, .13), (.03, -2.6, .10)], [.26, .19, .15, .08], 8), JB, tex="bark"); [(limb(m, (0, y, .15), (s*.7, y-.4, .45), .05, .02, JB), clump(m, (s*.75, y-.42, .5), .2, "#5a9436")) for y, s in ((-.8, 1), (-1.5, -1), (-2.2, 1))]
    @prop
    def tree_net(m): m.ao = .3; [m.cyl((x, 0, 0), .08, .06, 2.4, ROOT, 7, base=True) for x in (-.75, .75)]; m.box((0, 0, 2.32), (1.6, .10, .10), ROOT); [m.cyl((-.62+i*.25, 0, 1.2), .016, .016, 2.2, ROPE, 4) for i in range(6)]; [m.cyl((0, 0, .3+i*.28), .016, .016, 1.4, ROPE, 4, (0, 90, 0)) for i in range(7)]
    @prop
    def tree_leap(m): m.ao = .4; m.box((0, -.35, .12), (.9, 1.5, .08), PLANK, (-6, 0, 0)); m.box((0, .2, .05), (1.0, .3, .10), PLANK2); [m.cyl((x, .36, 0), .05, .04, 1.1, ROOT, 6, base=True) for x in (-.42, .42)]; m.cyl((0, .36, .95), .02, .02, .9, ROPE, 4, (0, 90, 0)); m.poly([(0, 0), (.4, .12), (0, .24)], .02, "#d0503a", pos=(.44, .36, .86), tex="cloth")
    @prop
    def tree_slide(m): m.ao = .4; m.cyl((0, .35, 0), .11, .08, 2.5, ROOT, 7, base=True); m.cyl((0, -.8, 2.06), .02, .02, 2.5, ROPE, 5, (80, 0, 0)); m.cyl((0, -.2, 2.08), .09, .09, .07, "#6d7076", 9, (0, 90, 0)); m.box((0, -.2, 1.68), (.56, .06, .06), PLANK); [m.cyl((x, -.2, 1.88), .012, .012, .4, ROPE, 4, (0, a, 0)) for x, a in ((-.12, 34), (.12, -34))]; m.box((0, .1, .05), (.9, .9, .10), PLANK2)
    # ------------------------------------------------------------ Camp Nearly and the harbour
    @prop
    def piano(m): m.ao = .6; c = "#3a2a22"; m.poly([(-.75, 0), (.75, 0), (.75, .5), (.3, .95), (-.1, 1.25), (-.75, 1.3)], .34, c, pos=(0, -.55, .82), rot=(90, 0, 0), tex="grain"); m.box((0, -.72, .78), (1.5, .34, .12), c); m.box((0, -.76, .85), (1.36, .22, .03), "#efeadb"); [m.box((-.62+i*.1, -.70, .875), (.045, .13, .03), "#15120f") for i in range(13) if i % 7 not in (2, 6)]; [m.cyl((x, y, 0), .07, .05, .66, c, 7, base=True) for x, y in ((-.62, -.5), (.62, -.5), (-.4, .55))]; m.box((-.3, .1, 1.32), (.9, 1.1, .04), c, (0, -38, 0)); frond(m, (.3, .1, .95), .7, .6, .1, .4, .3, "#5a9a3a"); frond(m, (.3, .1, .95), 2.2, .5, .1, .4, .3, "#5a9a3a"); moss(m, (.5, -.3, 1.0), .16)
    @prop
    def bathtub(m): m.ao = .6; m.loft([oval((0, 0, z), rx, ry, 14, 2.4) for z, rx, ry in ((.14, .55, .28), (.35, .72, .38), (.62, .80, .44), (.66, .86, .48), (.62, .74, .38))], ["#e8e4da", "#dcd8ce", "#f0ece4", "#c8c4ba"], tex="flat", caps=(True, False)); m._add([(math.cos(k*.524)*.74, math.sin(k*.524)*.38, .54) for k in range(12)], [tuple(range(12))], "#8fc0c8"); [m.ball((x, y, .10), .08, "#c9a23a") for x in (-.5, .5) for y in (-.24, .24)]; m.cyl((.72, 0, .72), .03, .03, .22, "#c9a23a", 6); [m.ball((x, y, .56), .06, "#f4f8f8") for x, y in ((-.2, .1), (-.05, -.12), (.1, .05), (.3, -.05))]
    @prop
    def map_table(m): g["table"](m) if "table" in g else None; m.box((0, 0, .68), (.86, .62, .015), "#e8d8a8", (0, 0, 4)); m.box((.12, .05, .69), (.3, .22, .012), "#5a8a4a", (0, 0, 20)); m.box((-.2, -.1, .69), (.26, .04, .012), "#4a7aa0", (0, 0, 35)); m.cyl((.3, -.2, .72), .06, .06, .05, "#c9a23a", 8); m.cyl((-.32, .2, .70), .03, .03, .4, "#e8e0c0", 6, (90, 0, 30))
    @prop
    def camp_easel(m): m.ao = .4; [m.box((x, y, .8), (.05, .05, 1.65), WOODY, (r1, r2, 0)) for x, y, r1, r2 in ((-.32, 0, 6, 8), (.32, 0, 6, -8), (0, .3, -16, 0))]; m.box((0, -.10, 1.05), (.95, .04, .72), "#efe6cf", (6, 0, 0)); [m.box((x, -.135, z), (w, .02, h), c, (6, r, 0)) for x, z, w, h, c, r in ((-.2, 1.1, .3, .05, "#6a4a3a", 0), (.15, 1.0, .05, .3, "#6a4a3a", 0), (.15, 1.2, .24, .05, "#a8433a", 45), (-.22, .9, .4, .03, "#4a4a5a", 0))]
    WOODY = "#8a6038"
    @prop
    def umbrella_stand(m): m.ao = .4; m.lathe([(.18, 0), (.24, .45), (.20, .45), (.17, .1)], TERRA, 9); [m.cyl((math.cos(a)*.08, math.sin(a)*.08, .1), .02, .05, .85, c, 6, (math.sin(a)*-8, math.cos(a)*8, 0), base=True) for a, c in ((0, "#2f3f5a"), (1.3, "#5a2f3a"), (2.6, "#2f4a3a"), (3.9, "#3a3a3a"), (5.2, "#6a5a2a"))]
    @prop
    def sluice(m):
        """The expedition's own dam gate, with the wheel that works it. Two tiles wide."""
        m.ao = .6; [m.box((x, 0, .9), (.24, .4, 2.0), PLANK2) for x in (-.9, .9)]; m.box((0, 0, 1.9), (2.1, .3, .22), PLANK2); m.box((0, .05, .75), (1.6, .14, 1.3), PLANK); [m.box((0, -.04, z), (1.6, .06, .10), "#5a5c60", tex="metal") for z in (.4, 1.1)]; m.cyl((0, 0, 2.2), .04, .04, .9, "#5a5c60", 6); m.ring((0, -.28, 2.3), .36, .04, "#a83a30", 14, 5, (90, 0, 0)); [m.box((0, -.28, 2.3), (.68, .04, .05), "#a83a30", (0, a, 0)) for a in (0, 60, 120)]
    @prop
    def wood_pipe(m): m.ao = .5; m.cyl((0, 0, .34), .22, .22, 2.02, PLANK, 9, (0, 90, 0)); [m.ring((x, 0, .34), .23, .025, "#5a5c60", 10, 4, (0, 90, 0)) for x in (-.8, 0, .8)]; [m.box((x, 0, .1), (.12, .5, .2), ROOT) for x in (-.6, .6)]; m.ball((.3, -.24, .12), .05, "#cfe8f0")
    def ship_(m): 
        m.ao = .6; m.aod = 1; m.cut = 1.5; H = dye("#6a4a2e", "planks"); rings = []
        for y, w, z in ((-5.6, .15, 1.9), (-4.4, 1.0, 1.55), (-2.4, 1.6, 1.3), (0, 1.75, 1.2), (2.6, 1.65, 1.35), (4.4, 1.3, 1.9)): rings.append([V((-w, y, z)), V((-w*.86, y, .35)), V((-w*.30, y, -.75)), V((w*.30, y, -.75)), V((w*.86, y, .35)), V((w, y, z))])
        m.loft(rings, lambda k, i: shade(H, .85+.12*(i % 2)), closed=True); 
        for k in range(len(rings)-1): a, b = rings[k], rings[k+1]; m._add([a[0]+V((.12, 0, -.35)), a[5]+V((-.12, 0, -.35)), b[5]+V((-.12, 0, -.35)), b[0]+V((.12, 0, -.35))], [(0, 1, 2, 3)], shade(PLANK, 1.05)); [m.loft(tube([tuple(p), tuple(q)], [.07, .07], 5), "#c9a23a") for p, q in ((a[0], b[0]), (a[5], b[5]))]
        for y, h in ((-2.0, 7.2), (1.6, 6.4)):
            m.cyl((0, y, 0), .13, .08, h, ROOT, 8, base=True)
            for z, w in ((h*.42, 2.3), (h*.80, 1.7)): m.cyl((0, y, z), .05, .05, w*2, ROOT, 6, (0, 90, 0))
            R = [[V((x*w, y-.12-b, z)) for x in (-1, -.5, 0, .5, 1)] for z, w, b in ((h*.80-.08, 1.6, 0), (h*.66, 1.75, .42), (h*.52, 1.95, .5), (h*.43, 2.1, .1))]; m.loft(R, ["#e8dcc0", "#efe6cf", "#e0d4b4"], closed=False, tex="cloth")
        m.box((0, 3.6, 2.1), (2.3, 1.7, 1.0), H); m.box((0, 3.6, 2.66), (2.6, 2.0, .12), PLANK2); m.poly([(0, 0), (.9, .2), (0, .5)], .03, "#3f8a4a", pos=(0, -2.0, 6.9), tex="cloth"); m.cyl((0, -6.2, 2.1), .08, .04, 2.0, ROOT, 6, (70, 0, 0)); m.cyl((.7, 4.6, 3.0), .3, .3, .06, ROOT, 9, (90, 0, 0))
    P["verge_ship"] = ship_
    # ------------------------------------------------------------ signs, plates and things in the Under-temple
    def glyph(m, k, col, at=(0, 0, 0), s=1.0, flat=False):
        """0 a broom, 1 a foot, 2 a roof in a roof, 3 a drop, 4 a sun, 5 a leaf, 6 a flower, 7 a root, 8 a seed, 9 a hand"""
        def b(x, z, w, h, r=0):
            p = (at[0]+x*s, at[1], at[2]+z*s) if not flat else (at[0]+x*s, at[1]+z*s, at[2]); m.box(p, (w*s, .03, h*s) if not flat else (w*s, h*s, .03), col, (0, r, 0) if not flat else (0, 0, -r))
        if k == 0: b(0, .12, .07, .52, 0); [b(x, -.24, .05, .26, x*-90) for x in (-.15, -.075, 0, .075, .15)]; b(0, -.12, .36, .06)
        elif k == 1: b(.02, -.27, .19, .17); b(.05, -.12, .13, .20); b(.0, .05, .31, .19); [b(x, z, w, w) for x, z, w in ((-.13, .24, .115), (-.01, .26, .085), (.08, .24, .075), (.15, .20, .065), (.205, .14, .055))]
        elif k == 2: [b(x, .10, .07, .46, x*340) for x in (-.13, .13)]; [b(x, -.10, .06, .26, x*600) for x in (-.07, .07)]; b(0, -.30, .5, .06)
        elif k == 3: b(0, -.08, .30, .30, 45); b(0, .14, .10, .22); b(.05, .20, .06, .2, 20)
        elif k == 4: b(0, 0, .24, .24); b(0, 0, .24, .24, 45); [b(math.sin(a)*.29, math.cos(a)*.29, .06, .14, math.degrees(a)) for a in [i*.785 for i in range(8)]]
        elif k == 5: b(0, .05, .24, .24, 45); b(.05, .10, .2, .2, 45); b(-.10, -.18, .05, .28, 40)
        elif k == 6: [b(math.sin(a)*.18, .08+math.cos(a)*.18, .15, .15, math.degrees(a)) for a in [i*1.257 for i in range(5)]]; b(0, -.22, .05, .28)
        elif k == 7: b(0, .18, .07, .22); [b(x*.5, -.06-abs(x)*.2, .06, .36, -x*70) for x in (-.5, 0, .5)]; b(0, .28, .4, .05)
        elif k == 8: b(0, 0, .22, .34); b(0, 0, .30, .18); b(.04, .2, .05, .12, 20)
        elif k == 9: b(0, -.12, .26, .26); [b(-.12+i*.08, .12, .055, .26) for i in range(4)]; b(.19, -.04, .06, .22, 40)
    P["glyph"] = lambda m: glyph(m, 0, "#ffffff")
    for k, n in ((0, "sign_broom"), (1, "sign_foot"), (2, "sign_roof"), (3, "sign_drop"), (9, "sign_hand")):
        P[n] = (lambda k: lambda m: (m.cyl((0, .06, 0), .06, .05, 1.5, ROOT, 6, base=True), m.box((0, 0, 1.25), (.80, .07, .80), PLANK2), glyph(m, k, "#e8d8a0", (0, -.05, 1.26), .9)))(k)
    for k, n in ((8, "plate_seed"), (3, "plate_rain"), (7, "plate_root"), (5, "plate_leaf"), (6, "plate_flower"), (4, "plate_sun")):
        P[n] = (lambda k: lambda m: (setattr(m, "ao", .2), m.box((0, 0, .03), (.93, .93, .09), RUIN, top=.96), m.box((0, 0, .076), (.80, .80, .01), shade(RUIN, .74)), glyph(m, k, "#d8b45a", (0, 0, .088), .95, True)))(k)
    @prop
    def mural(m):
        """Five pictures in a row: how anything grows."""
        m.ao = .5; m.box((0, 0, 1.2), (4.6, .3, 2.0), RUIN, tex="ashlar"); m.box((0, -.16, 1.2), (4.2, .04, 1.5), shade(RUIN, .78)); [(m.box((-1.6+i*.8, -.19, 1.25), (.70, .03, .92), shade(RUIN, 1.05)), glyph(m, k, "#8a3a2a", (-1.6+i*.8, -.22, 1.28), .85)) for i, k in enumerate((8, 3, 7, 5, 6))]; moss(m, (1.7, 0, 2.2), .3)
    @prop
    def temple_words(m): m.ao = .6; m.box((0, .1, .7), (2.7, .3, 1.4), RUIN, (-10, 0, 0), .96, tex="ashlar"); [glyph(m, k, "#4a4438", (x, -.09+.0*x, .72), .95) for k, x in ((0, -.82), (1, 0), (2, .82))]; moss(m, (-1.1, .1, 1.36), .26); moss(m, (.9, -.2, .05), .4)
    @prop
    def little_winnie(m):
        """What is left of her, in a pot of a sensible size."""
        m.ao = .6; m.lathe([(.18, 0), (.27, .34), (.32, .34), (.32, .46), (.25, .46)], [TERRA, TERRA2, shade(TERRA, 1.1), TERRA], 12); m.cyl((0, 0, .43), .25, .25, .04, SOIL, 10); [frond(m, (0, 0, .42), i*1.05+.3, .42, .08, .2, .22, "#5a943a", 5) for i in range(6)]
        m.loft(tube([(0, .02, .42), (.03, .06, .6), (0, -.02, .78)], [.045, .035, .035], 6), "#4f7a30"); a, b = Mesh(3), Mesh(4); C = "#7a9a34"
        for up, tilt in ((1, .10), (-1, -.10)): m.ball((0, -.10, .84+up*.05), .15, C, (1, 1.15, .42), 2, .02, (tilt*-160, 0, 0), tex="fur"); [m.cyl((math.cos(q)*.13, -.12-math.sin(q)*.15, .84+up*.045), .012, 0, .06, "#f0ead0", 4, (0 if up < 0 else 180, 0, 0), base=True) for q in (.3, .8, 1.3, 1.8, 2.3, 2.8)]
        [m.ball((x, -.10, .94), .028, "#f0e060") for x in (-.06, .06)]; m.box((.24, -.12, .56), (.20, .02, .14), "#e4dcc4", (0, 0, 20)); m.cyl((.24, -.10, .44), .012, .012, .14, "#c8b484", 4)
    @prop
    def plant_label(m):
        """A label on a stick, of the kind you get with a pot plant. This one is over three metres high."""
        m.ao = .6; w = dye("#e4dcc4", "grain"); m.poly([(-.95, .6), (-.35, -.2), (.35, -.2), (.95, .6), (.95, 3.1), (.7, 3.35), (-.7, 3.35), (-.95, 3.1)], .18, w, rot=(-6, 0, 2)); c = "#3a2a20"
        [m.box((x, -.12+z*.10, z), (l, .03, h), c, (-6, 0, 2)) for x, z, l, h in ((0, 2.75, 1.5, .20), (-.35, 2.3, .8, .10), (.5, 2.3, .5, .10), (-.1, 2.05, 1.2, .10), (.1, 1.55, 1.3, .06), (-.2, 1.38, 1.0, .06), (.05, 1.2, 1.2, .06))]
        [m.ball((x, y, .02), r, SOIL, (1, 1, .4), 1, .1) for x, y, r in ((0, -.1, .7), (.6, .2, .5), (-.6, .15, .5))]; vine(m, [(-.9, -.3, .1), (-.8, .0, 1.0), (-1.0, .1, 1.9), (-.8, .15, 2.8)], .04, VINE, 14)
    def tap(m, on):
        m.ao = .6; m.box((0, .25, .6), (.9, .4, 1.2), RUIN, tex="ashlar"); m.cyl((0, -.12, .95), .09, .09, .5, "#b08a3a", 8, (90, 0, 0)); m.cyl((0, -.34, .84), .08, .07, .24, "#b08a3a", 8); m.box((0, -.12, 1.16), (.44, .08, .07), "#b08a3a", (0, 0, 0 if not on else 70)); m.cyl((0, -.12, 1.08), .04, .04, .14, "#b08a3a", 6); m.lathe([(.44, 0), (.5, .26), (.42, .26), (.40, .08)], RUIN2, 10, (0, -.42, 0))
        if on: m.cyl((0, -.36, .20), .10, .06, .6, "#bfe6f2", 7, base=True, tex="flat", lit=True); m.cyl((0, -.42, .2), .40, .40, .03, "#9fd4e6", 10, tex="flat", lit=True); [m.ball((math.cos(a)*.2, -.4+math.sin(a)*.2, .25), .07, "#eefafd", lit=True) for a in (0, 1.6, 3.2, 4.8)]
        else: m.cyl((0, -.42, .1), .38, .38, .03, "#3a4a4a", 10)
    P["tap_off"] = lambda m: tap(m, False); P["tap_on"] = lambda m: tap(m, True)
    @prop
    def giant_can(m): m.ao = .7; m.aod = .8; c = dye("#6f8a86", "metal"); m.lathe([(.85, 0), (.95, .1), (.90, 1.4), (.80, 1.5), (.78, 1.2)], c, 14); m.loft(tube([(.8, 0, .35), (1.5, 0, 1.0), (2.0, 0, 1.75)], [.22, .13, .09], 8), c, tex="metal"); m.cyl((2.1, 0, 1.85), .10, .26, .2, "#b08a3a", 9, (0, 45, 0)); m.ring((-.75, 0, 1.25), .55, .07, "#b08a3a", 12, 5, (90, 0, 0)); moss(m, (-.2, -.3, 1.42), .4); vine(m, [(.5, -.85, 0), (.4, -.92, .7), (.7, -.7, 1.4)], .04, VINE, 10)
    @prop
    def hung_roots(m): m.ao = .5; [vine(m, [(x, y, 3.2), (x+.12, y-.05, 2.2), (x-.1, y+.08, 1.1), (x+.05+.2*(i % 2), y, .0)], .09-.012*(i % 4), shade(ROOT, .8+.1*(i % 3)), 3) for i, (x, y) in enumerate(((-.4, 0), (-.15, .2), (.12, -.1), (.35, .15), (.0, .3), (.5, -.15)))]
    @prop
    def ruin_lantern(m): m.ao = .5; m.cyl((0, 0, 0), .16, .12, 1.1, RUIN2, 8, base=True); m.lathe([(.14, 1.1), (.30, 1.25), (.26, 1.25), (.2, 1.18)], RUIN, 10); m.ball((0, 0, 1.38), .17, "#b8f07a", (1, 1, 1.2), 1, .12, tex="flat", lit=True); m.ball((.06, -.05, 1.56), .09, "#e4ffb8", tex="flat", lit=True)

# ---------------------------------------------------------------- items
def items(F, g):
    L = g["LONG"]
    def dart(m, c, d): [(m.cyl((x, 0, z), .022, 0, .5, c, 5, base=True), m.box((x, 0, z-.05), (.09, .012, .16), d), m.box((x, 0, z-.05), (.012, .09, .16), d)) for x, z in ((-.13, 0), (0, .07), (.13, 0))]
    F["thorn_dart"] = (dart, L)
    F["long_thorn"] = (lambda m, c, d: [m.loft(tube([(x, 0, -.35), (x+.04, 0, 0), (x+.12, 0, .4)], [.06, .045, .004], 6), c, tex="bark") for x in (-.12, .06)], L)
    def cleaver(m, c, d):
        m.cyl((0, 0, 0), .032, .032, .26, "#5a3a26", 6); m.ball((0, 0, -.15), .045, d); m.box((0, 0, .48), (.13, .04, .74), c, top=.8, tex="grain"); [m.cyl((s*.06, 0, .2+i*.13), .035, 0, .13, d, 4, (0, s*62, 0), base=True) for s in (-1, 1) for i in range(5)]
    F["briar"] = (cleaver, L)
    def spear(m, c, d): m.cyl((0, 0, -.55), .032, .028, 1.35, c, 6, base=True, tex="bark"); m.loft(tube([(0, 0, .75), (.03, 0, 1.05), (.10, 0, 1.45)], [.075, .055, .004], 7), d, tex="bark"); [m.cyl((s*.04, 0, .82), .03, 0, .22, d, 4, (0, s*50, 0), base=True) for s in (-1, 1)]; m.ring((0, 0, .74), .05, .018, "#c8b484", 7, 4)
    F["thorn_spear"] = (spear, L)
    def pstaff(m, c, d): m.cyl((0, 0, -.6), .03, .034, 1.3, c, 6, base=True, tex="bark"); m.lathe([(.03, .68), (.11, .78), (.12, .92), (.08, 1.02), (.13, 1.08), (.09, 1.08)], [d, shade(d, 1.12), d, "#e0b070", "#4a1a1a"], 9); m._add([(-.08, .06, 1.08), (.08, .06, 1.08), (.10, -.02, 1.24), (-.10, -.02, 1.24)], [(0, 1, 2, 3)], d)
    F["pitcher_staff"] = (pstaff, L)
    F["shell_shield"] = (lambda m, c, d: (m.lathe([(.01, .16), (.20, .13), (.36, .04), (.40, -.02)], [c, shade(c, .92), shade(c, 1.1)], 12, rot=(90, 0, 0), scale=(.92, 1.15, 1)), m.box((0, -.15, 0), (.03, .05, .86), shade(c, .6)), [m.ball((s*.17, -.13, z), .05, d, (1, .4, 1)) for s in (-1, 1) for z in (.2, -.05, -.25)]), (82, 0, 20))
    F["plume_hat"] = (lambda m, c, d: (m.cyl((0, 0, -.1), .34, .34, .03, c, 12), m.cyl((0, 0, -.09), .2, .17, .2, c, 10, base=True), m.cyl((0, 0, -.03), .205, .205, .05, "#4a3020", 10), [m.poly([(0, 0), (.06, .14), (.04, .34), (0, .44), (-.05, .3), (-.05, .12)], .015, k, rot=(-14, r, 0), pos=(.12, .02, .0)) for r, k in ((12, d), (30, "#e8b030"), (48, "#3a9a8a"))]), (72, 0, 25))
    F["society_hat"] = (lambda m, c, d: (m.lathe([(.40, -.14), (.40, -.11), (.26, -.04), (.24, .12), (.12, .22), (.02, .24)], [shade(c, .9), c, c, shade(c, 1.05), shade(c, 1.08)], 14), m.lathe([(.265, -.04), (.27, .02), (.25, .02)], d, 14), m.ball((0, 0, .25), .03, d)), (70, 0, 25))
    F["knuckle"] = (lambda m, c, d: ([m.ball((x, y, z), .13, shade(c, k), sub=1) for x, y, z, k in ((0, 0, 0, 1), (.14, .02, .05, 1.1), (-.13, .04, .03, .92), (.03, .12, .10, 1.05), (.02, -.12, .06, .96), (.0, .0, .17, 1.12))], m.cyl((0, 0, .26), .02, .015, .12, "#5f7a3a", 5, base=True), m.box((.07, 0, .34), (.16, .07, .02), "#6fa040", (0, -20, 0))), (64, 0, 20))
    F["plate_shard"] = (lambda m, c, d: (m.ball((0, 0, 0), .3, c, (1.1, .9, .35), 2), m.box((0, 0, .09), (.03, .5, .05), shade(c, .6)), m.ball((.12, .1, .10), .04, d), m.ball((-.12, -.08, .10), .04, d)), (55, 0, 30))
    F["pressed_flower"] = (lambda m, c, d: (m.ring((0, .12, 0), .26, .02, "#c8b484", 14, 4, scale=(.85, 1.1, 1)), m.cyl((0, -.22, 0), .17, .17, .04, "#e4dcc4", 12), [m.ball((math.cos(a)*.08, -.22+math.sin(a)*.08, .03), .05, c, (1, 1, .4)) for a in [i*1.257 for i in range(5)]], m.ball((0, -.22, .05), .03, "#f0d050")), (35, 0, 0))
    F["wcan"] = (lambda m, c, d: (m.lathe([(.22, -.2), (.24, -.17), (.22, .12), (.17, .14), (.16, .06)], c, 11), m.loft(tube([(.2, 0, -.12), (.42, 0, .08), (.52, 0, .24)], [.05, .032, .025], 6), c), m.cyl((.55, 0, .28), .03, .09, .07, d, 8, (0, 40, 0)), m.ring((-.2, 0, .06), .15, .022, d, 10, 4, (90, 0, 0))), (74, 0, 20))
    F["stamp"] = (lambda m, c, d: (m.box((0, 0, 0), (.5, .6, .03), "#f0ead8"), m.box((0, 0, .02), (.40, .50, .02), c), m.ball((0, .02, .03), .12, d, (1, 1, .2)), m.box((0, -.17, .035), (.28, .05, .01), "#f0ead8")), (38, 0, 18))
    F["potted"] = (lambda m, c, d: (m.lathe([(.14, -.28), (.20, -.04), (.23, -.04), (.23, .04), (.18, .04)], TERRA, 11), m.cyl((0, 0, .02), .18, .18, .02, SOIL, 9), m.cyl((0, 0, 0), .025, .02, .26, c, 5, base=True), [m.poly([(0, 0), (.09, .10), (0, .26), (-.09, .10)], .015, c, rot=(-35, 0, a), pos=(0, 0, .12)) for a in (0, 90, 180, 270)], m.ball((0, 0, .34), .10, d, (1, 1, .9)), m.box((0, -.09, .33), (.10, .02, .025), "#3a1210"), m.box((.17, -.02, .14), (.12, .015, .10), "#e4dcc4")), (74, 0, 20))
    F["grub"] = (lambda m, c, d: ([m.ball((math.cos(a)*.18, math.sin(a)*.18, .02), .10-.008*abs(i-2), shade(c, .92+.08*(i % 2)), sub=1) for i, a in enumerate((.2, .75, 1.35, 1.95, 2.5))], m.ball((.2, -.04, .03), .07, "#8a5a3a")), (45, 0, 10))

# ---------------------------------------------------------------- animals and worse
def chars(C, g):
    empty, M, W, G, eyes, quad, bpy_ = g["empty"], g["M"], g["W"], g["G"], g["eyes"], g["quad"], g["bpy"]
    def ant():
        root = empty("root"); c = "#7a2f1e"; d = "#4a1c14"; bo = M().ball((0, .34, .06), .28, c, (.9, 1.3, .85), 1, .03).ball((0, .02, .02), .15, d, (.9, 1.3, .9), 1).ball((0, -.16, .02), .13, c).cyl((0, .16, .04), .05, .05, .14, d, 5, (90, 0, 0)).obj("body", root, (0, 0, .42))
        h = M().ball((0, -.10, .03), .17, c, (1.05, 1, .85), 1); [h.cyl((x*.09, -.24, -.02), .04, .004, .22, d, 5, (100, 0, x*-24), base=True) for x in (-1, 1)]; [h.cyl((x*.06, -.14, .14), .014, .008, .26, d, 4, (38, x*24, 0), base=True) for x in (-1, 1)]; eyes(h, .12, -.17, .08, .05, "#14100e"); h.obj("head", bo, (0, -.26, .04))
        m = M(); [m.box((-.12+i*.08, .1, .30+.02*(i % 2)), (.05, .3, .02), "#4f9a3c", (6, 0, i*7-10)) for i in range(4)]; m.obj("hat", bo, (0, .1, .02))
        for i in range(8):
            if i in (3, 7): continue
            s = -1 if i < 4 else 1; k = i % 4; l = M(); l.cyl((s*.17, 0, .10), .030, .022, .42, d, 4, (0, s*58, 0)); l.cyl((s*.42, 0, -.02), .022, .008, .56, c, 4, (0, s*157, 0)); o = l.obj(f"leg{i}", root, (s*.10, -.14+k*.13, .42)); o.rotation_euler = (0, 0, s*R_(-34+k*34))
        return root
    def monkey():
        root = empty("root"); F_ = "#e0b890"; bo = M().ball((0, .02, .0), .20, W, (.95, .85, 1.25), 2, .02, mat="body").ball((0, -.09, -.02), .14, F_, (.85, .6, 1.2), 1).obj("body", root, (0, 0, .46))
        h = M().ball((0, 0, .10), .17, W, mat="body", sub=2).ball((0, -.09, .07), .12, F_, (1.05, .7, .95), 1).ball((0, -.17, .02), .07, F_, (1.3, .8, .8), 1); [h.ball((x*.17, .01, .11), .065, F_, (.4, 1, 1)) for x in (-1, 1)]; [h.ball((x*.05, -.175, .11), .028, "#17120e") for x in (-1, 1)]; h.box((0, -.225, .0), (.10, .015, .015), "#5a2a20"); h.poly([(-.05, 0), (0, .16), (.05, 0)], .06, G, pos=(0, .0, .24), mat="body"); h.obj("head", bo, (0, -.05, .24))
        t = M(); t.loft(tube([(0, 0, 0), (0, .22, -.10), (0, .44, .02), (0, .50, .28), (0, .36, .40), (0, .26, .30)], [.035, .032, .03, .028, .024, .016], 6), W, mat="body"); t.obj("tail", bo, (0, .14, -.14))
        for i, (x, y, z, l) in enumerate(((-1, -.02, .56, .52), (1, -.02, .56, .52), (-1, .05, .28, .28), (1, .05, .28, .28))): m = M(); m.cyl((0, -.02, -l/2), .05, .038, l, W, 6, mat="body"); m.ball((0, -.05, -l), .055, F_, (1, 1.3, .7)); m.obj(f"leg{i}", root, (x*(.19 if i < 2 else .11), y, z))
        return root
    def croc():
        root = empty("root"); c = "#5a6a3a"; d = "#46522e"; b = "#b8b07a"; bo = M().loft([oval((0, y, 0), w, h, 10, 2.6, (90, 0, 0)) for y, w, h in ((-.75, .26, .16), (-.35, .42, .24), (.15, .46, .26), (.65, .28, .17))], lambda k, i: shade(c, .9+.12*(i % 2)), tex="scales"); bo.box((0, -.05, -.17), (.6, 1.1, .08), b)
        for i in range(7):
            for x in (-.17, .17): bo.cyl((x, -.62+i*.2, .20-.012*abs(i-3)), .07, 0, .13, d, 4, base=True)
        bo = bo.obj("body", root, (0, 0, .34)); h = M(); h.box((0, -.2, .04), (.42, .5, .22), c, tex="scales"); h.box((0, -.72, .02), (.30, .62, .13), c, tex="scales"); h.box((0, -1.0, .09), (.16, .12, .08), d); [h.ball((x*.15, -.12, .19), .08, c) for x in (-1, 1)]; [h.ball((x*.17, -.17, .21), .04, "#e8c030") for x in (-1, 1)]; [h.cyl((x*.13, -.48-.12*i, -.03), .022, 0, .08, "#f0ead8", 4, (180, 0, 0), base=True) for x in (-1, 1) for i in range(5)]; hd = h.obj("head", bo, (0, -.68, .02))
        M().box((0, -.42, -.03), (.30, .86, .08), b).box((0, -.42, .02), (.22, .74, .02), "#b8605a").obj("jaw", hd, (0, -.10, -.08)); t = M(); t.loft(tube([(0, 0, 0), (0, .5, -.05), (0, 1.0, -.12), (0, 1.5, -.16)], [(.26, .17), (.17, .13), (.10, .09), (.02, .03)], 8), lambda k, i: shade(c, .9+.1*(i % 2)), tex="scales"); [t.cyl((0, .15+i*.2, .15-.03*i), .05, 0, .13, d, 4, base=True) for i in range(6)]; t.obj("tail", bo, (0, .62, .02))
        for i, (x, y) in enumerate(((-1, -.4), (1, -.4), (-1, .42), (1, .42))): M().cyl((x*.10, 0, -.06), .09, .07, .30, c, 6, (0, x*-50, 0)).box((x*.2, -.06, -.22), (.17, .24, .05), d).obj(f"leg{i}", root, (x*.34, y, .26))
        return root
    def beetle():
        root = empty("root"); m = M(); [m.ball((x*.16, .12, .05), .42, W, (.85, 1.35, .8), 2, .015, mat="body") for x in (-1, 1)]; m.box((0, .15, .36), (.03, 1.0, .05), "#2a1f18"); m.ball((0, -.42, .02), .32, G, (1.15, .7, .8), 1, .03, mat="body"); m.ball((0, .1, -.12), .42, "#3a2a20", (1, 1.2, .5)); [m.ball((x*.3, y, .33-.06*abs(y)), .06, W, (1, 1, .5), mat="wing") for x in (-1, 1) for y in (-.12, .2, .5)]
        bo = m.obj("body", root, (0, 0, .44)); h = M().ball((0, -.06, 0), .20, "#3a2a20", (1.1, .9, .8), 1); h.loft(tube([(0, -.16, .02), (0, -.5, .08), (0, -.74, .30), (0, -.80, .50)], [.09, .07, .05, .02], 7), "#3a2a20"); [h.cyl((x*.05, -.78, .42), .035, 0, .18, "#3a2a20", 5, (0, x*55, 0), base=True) for x in (-1, 1)]; eyes(h, .17, -.12, .06, .05, "#f0c040"); h.obj("head", bo, (0, -.62, -.02))
        for i in range(8):
            if i in (3, 7): continue
            s = -1 if i < 4 else 1; k = i % 4; l = M(); l.cyl((s*.18, 0, .04), .05, .04, .42, "#2f2219", 5, (0, s*66, 0)); l.cyl((s*.42, 0, -.12), .04, .012, .46, "#2f2219", 5, (0, s*160, 0)); o = l.obj(f"leg{i}", root, (s*.32, -.36+k*.3, .38)); o.rotation_euler = (0, 0, s*R_(-24+k*26))
        return root
    def snap_head(h, c, lip, s=1.0, teeth=9, inside="#c8465a"):
        """Two halves of a trap with teeth. Returns the lower one, which hangs from a jaw bone."""
        for part, up in ((h[0], 1), (h[1], -1)):
            n = 11; R = [[V((math.cos(math.pi*(k/(n-1)))*q*s, -.05*s-math.sin(math.pi*(k/(n-1)))*q*1.25*s, up*z*s)) for k in range(n)] for q, z in ((.10, .20), (.32, .19), (.46, .10), (.50, .0))]
            part.loft(R, lambda k, i: shade(c, .92+.10*(i % 2)), tex="fur", closed=False); part.loft([[V((p.x*.90, p.y*.90-.02*s, p.z*.55)) for p in r] for r in R], inside, tex="flat", closed=False); part.loft(tube([tuple(p) for p in R[3]], [.035*s]*n, 5), lip)
            for k in range(1, n-1): p = R[3][k]; part.cyl(tuple(p), .032*s, .004, .24*s, "#f0ead0", 4, (0 if up < 0 else 180, 0, 0), base=True)
            part.ball((0, .02*s, up*.08*s), .20*s, c, (1.2, .8, .8), 1, tex="fur")
    def snapper():
        root = empty("root"); st = "#5a8a34"; bo = M(); bo.loft(tube([(0, .1, -.72), (0, .22, -.3), (0, .10, .12), (0, -.12, .36)], [.16, .12, .10, .11], 8), st, tex="fur")
        for i in range(7): frond(bo, (0, .1, -.74), i*.9+.4, .95, .17, .36, .34, "#4f8a34" if i % 2 else "#6a9a3a", 5, "vc")
        [bo.lathe([(.03, -.72), (.09, -.60), (.10, -.42), (.12, -.30), (.09, -.30)], ["#a84a4a", "#b85a50", "#a84a4a", "#e0b070"], 8, (x, y, 0)) for x, y in ((.42, .3), (-.4, .38))]; bo = bo.obj("body", root, (0, 0, .76)); a, b = M(), M(); snap_head((a, b), "#7a9a3a", "#d8b050"); hd = a.obj("head", bo, (0, -.14, .42)); hd.rotation_euler = (R_(-16), 0, 0); j = b.obj("jaw", hd, (0, 0, -.02)); j.rotation_euler = (R_(26), 0, 0)
        for s, x in (("L", 1), ("R", -1)): m = M(); m.loft(tube([(0, 0, 0), (x*.34, -.05, .18), (x*.62, -.15, .05)], [.05, .04, .03], 6), st, tex="fur"); frond(m, (x*.55, -.12, .08), R_(-90+x*50), .5, .13, .15, .25, "#5a9a3a", 5, "vc"); m.obj("wing"+s, bo, (x*.08, .08, .02))
        return root
    def potman():
        """A gardener put together out of flowerpots."""
        root = empty("root"); T = TERRA; T2 = "#8f4a2c"
        def pot(m, z, r, h, flip=False, c=T): k = -1 if flip else 1; m.lathe([(r*.68, z), (r*.92, z+k*h*.74), (r*1.06, z+k*h*.74), (r*1.06, z+k*h), (r*.8, z+k*h)][::(1 if not flip else 1)], [c, shade(c, .8), shade(c, 1.08), T2], 10)
        hips = M(); pot(hips, .10, .20, .22, True); hips = hips.obj("hips", root, (0, 0, .82)); t = M(); pot(t, .02, .27, .52); t.cyl((0, 0, .53), .22, .22, .05, SOIL, 10); [frond(t, (0, .05, .52), a, .34, .07, .22, .16, "#5a9a3a", 4, "vc") for a in (.6, 1.6, 2.6)]; t.box((0, -.245, .28), (.20, .03, .10), "#e4dcc4", (-9, 0, 0)); to = t.obj("torso", hips, (0, 0, .10))
        h = M(); pot(h, .34, .19, .32, True); [h.ball((x*.075, -.155, .19), .035, "#15100c", (1, .5, 1.2)) for x in (-1, 1)]; [h.ball((x*.075, -.172, .19), .014, "#c8f07a") for x in (-1, 1)]; h.box((0, -.17, .08), (.12, .02, .025), "#15100c"); h.lathe([(.32, .30), (.33, .33), (.17, .38), (.15, .50), (.02, .52)], "#c8b060", 12, tex="straw"); h.obj("head", to, (0, 0, .58))
        for k, x in (("R", -1), ("L", 1)):
            a = M(); a.ball((0, 0, 0), .09, T2); pot(a, -.06, .09, .22, True); arm = a.obj("arm"+k, to, (x*.33, 0, .44)); f = M(); f.ball((0, 0, 0), .06, T2); pot(f, -.03, .085, .22, True); f.ball((0, 0, -.27), .07, T); fo = f.obj("fore"+k, arm, (0, 0, -.28)); empty("hand"+k, fo, (0, -.02, -.27))
            l = M(); pot(l, -.02, .115, .34, True); leg = l.obj("leg"+k, hips, (x*.11, 0, -.06)); s = M(); s.ball((0, 0, 0), .07, T2); pot(s, -.02, .105, .30, True); s.box((0, -.05, -.36), (.18, .28, .09), T2); s.obj("shin"+k, leg, (0, 0, -.37))
        return root
    def sporecap():
        root = empty("root"); s = "#e4dac4"; hips = M().lathe([(.24, -.62), (.30, -.4), (.22, .1), (.17, .2)], s, 11, tex="fur").obj("hips", root, (0, 0, .64)); t = M().lathe([(.18, 0), (.20, .22), (.15, .42)], s, 11, tex="fur"); t.lathe([(.34, .16), (.36, .20), (.18, .30)], shade(s, .9), 12, tex="fur"); to = t.obj("torso", hips, (0, 0, .12))
        h = M(); h.lathe([(.12, 0), (.52, .02), (.60, .10), (.50, .30), (.28, .46), (.02, .52)], ["#d8b8c8", "#7a3a6a", "#8f4680", "#9c5290", "#a85e9c"], 14); [h.ball((math.cos(a)*r, math.sin(a)*r, z), q, "#f0e4c8", (1, 1, .5)) for a, r, z, q in ((.3, .48, .28, .08), (1.5, .42, .34, .07), (2.7, .50, .25, .09), (4.1, .40, .36, .07), (5.2, .50, .24, .08), (3.4, .2, .49, .07))]; [h.ball((x*.075, -.125, -.03), .035, "#1a1014", (1, .5, 1.3)) for x in (-1, 1)]; [h.ball((x*.075, -.145, -.03), .014, "#b8f07a") for x in (-1, 1)]; h.cyl((0, 0, -.14), .14, .13, .18, s, 10, base=True, tex="fur"); h.obj("head", to, (0, 0, .50))
        for k, x in (("R", -1), ("L", 1)): a = M().cyl((0, 0, -.13), .045, .055, .30, s, 6, tex="fur").obj("arm"+k, to, (x*.22, 0, .34)); f = M().cyl((0, 0, -.12), .05, .04, .26, s, 6, tex="fur").ball((0, 0, -.27), .075, "#8f4680").obj("fore"+k, a, (0, 0, -.27)); empty("hand"+k, f, (0, 0, -.27))
        return root
    def strangler():
        root = empty("root")
        def rope(m, a, b, r, n=4, tw=1.0, thick=.05):
            a, b = V(a), V(b); d = b-a; u = d.orthogonal().normalized(); w = d.normalized().cross(u)
            for q in range(n):
                pts = []
                for k in range(6): t = k/5; e = q*2*math.pi/n+t*5*tw; pts.append(tuple(a+d*t+(u*math.cos(e)+w*math.sin(e))*r*(1-.25*t)))
                m.loft(tube(pts, [thick, thick*1.1, thick, thick, thick*.9, thick*.6], 5), ("#5a7a34", "#6b5236", "#4a6a2e", "#8a3f35")[q % 4], tex="bark")
        hips = M(); rope(hips, (0, 0, .14), (0, 0, -.16), .16, 5); hips.ball((0, 0, 0), .17, "#2a3318"); hips = hips.obj("hips", root, (0, 0, 1.0)); t = M(); rope(t, (0, 0, -.02), (0, 0, .62), .22, 7, .8, .07); t.ball((0, 0, .34), .22, "#232b14", (1, .8, 1.4)); t.ball((0, -.17, .36), .09, "#d83a48"); [frond(t, (x*.2, .05, .58), R_(90-x*60), .4, .09, .3, .2, "#5a9a3a", 4, "vc") for x in (-1, 1)]; to = t.obj("torso", hips, (0, 0, .10))
        h = M(); h.ball((0, 0, .14), .15, "#232b14", (1, 1, 1.15)); rope(h, (0, 0, -.04), (0, .04, .36), .13, 6, .9, .045); [h.ball((x*.065, -.145, .16), .032, "#f0d040") for x in (-1, 1)]; [h.cyl((x*.09, .02, .28), .035, 0, .26, "#d8c890", 5, (0, x*24, 0), base=True) for x in (-1, 1)]; h.obj("head", to, (0, -.03, .66))
        for k, x in (("R", -1), ("L", 1)):
            a = M(); rope(a, (0, 0, .04), (0, 0, -.38), .07, 4); a = a.obj("arm"+k, to, (x*.31, 0, .54)); f = M(); rope(f, (0, 0, .02), (0, 0, -.42), .06, 4); [f.cyl((dx, -.02, -.40), .022, .003, .24, "#d8c890", 4, (180, dx*90, 0), base=True) for dx in (-.06, 0, .06)]; f = f.obj("fore"+k, a, (0, 0, -.38)); empty("hand"+k, f, (0, 0, -.38))
            l = M(); rope(l, (0, 0, .02), (0, 0, -.44), .08, 4); l = l.obj("leg"+k, hips, (x*.13, 0, -.10)); s = M(); rope(s, (0, 0, .02), (0, 0, -.42), .07, 4); [s.loft(tube([(0, 0, -.40), (dx, -.14, -.42), (dx*1.8, -.26, -.45)], [.045, .035, .01], 5), ROOT) for dx in (-.09, 0, .09)]; s.obj("shin"+k, l, (0, 0, -.42))
        return root
    def rootling():
        root = empty("root"); c = ROOT; bo = M().ball((0, 0, .06), .26, c, (1, 1.1, .9), 1, .10).ball((0, .08, .26), .14, "#4a3826", sub=1, rough=.1); [frond(bo, (0, .06, .30), i*1.4, .42, .08, .32, .2, "#6aa83c", 4, "vc") for i in range(4)]; bo = bo.obj("body", root, (0, 0, .36)); h = M().ball((0, -.04, 0), .14, shade(c, .9), rough=.06); [h.ball((x*.06, -.15, .03), .03, "#c8f07a") for x in (-1, 1)]; [h.cyl((x*.04, -.14, -.07), .02, 0, .10, "#e8e0c0", 4, (170, 0, 0), base=True) for x in (-1, 1)]; h.obj("head", bo, (0, -.22, .04))
        for i in range(8): s = -1 if i < 4 else 1; k = i % 4; l = M(); l.loft(tube([(0, 0, 0), (s*.24, 0, .16), (s*.48, .02, -.02), (s*.62, 0, -.34)], [.06, .05, .035, .008], 5), shade(c, .82+.08*(k % 3))); o = l.obj(f"leg{i}", root, (s*.12, -.12+k*.08, .36)); o.rotation_euler = (0, 0, s*R_(-46+k*30))
        return root
    def tendril():
        root = empty("root"); bo = M(); bo.loft(tube([(0, .1, -.1), (.05, .16, .4), (-.04, .02, .9), (0, -.1, 1.3)], [.17, .13, .10, .08], 8), "#5a8a34", tex="fur"); [bo.cyl((math.cos(a)*.12, .08+math.sin(a)*.12, z), .03, 0, .18, "#d8c890", 4, (math.sin(a)*-70, math.cos(a)*70, 0), base=True) for a, z in ((0, .3), (2, .5), (4, .7), (1, .9), (3.2, .2))]; [bo.ball((math.cos(a)*.3, .1+math.sin(a)*.3, -.04), .16, SOIL, (1.2, 1, .5), 1, .1) for a in (0, 1.3, 2.6, 3.9, 5.2)]; bo = bo.obj("body", root, (0, 0, .06)); a, b = M(), M(); snap_head((a, b), "#8aa03a", "#d8584a", .5); hd = a.obj("head", bo, (0, -.12, 1.34)); b.obj("jaw", hd, (0, 0, -.01)).rotation_euler = (R_(24), 0, 0)
        return root
    def winifred():
        """Too big for her pot. Everything about her is a leaf, a tooth or a grievance."""
        root = empty("root"); st = "#4f7a30"; bo = M(); bo.ao = .6
        bo.lathe([(.98, -1.1), (1.16, -.42), (1.30, -.42), (1.30, -.16), (1.08, -.16)], [TERRA, "#8f4a2c", shade(TERRA, 1.1), TERRA], 16); bo.cyl((0, 0, -.22), 1.08, 1.08, .06, SOIL, 16)
        for a, w in ((-1.2, .05), (-1.75, .04), (.4, .05)): bo.box((math.cos(a)*1.10, math.sin(a)*1.10, -.75), (w, .05, .7), "#3a2016", (0, 14, math.degrees(a)+90))
        bo.loft(tube([(0, .1, -.25), (.05, .32, .4), (-.03, .22, 1.1), (0, -.08, 1.6)], [.42, .30, .25, .24], 10), lambda k, i: shade(st, .9+.12*(i % 2)), tex="fur"); [bo.cyl((math.cos(a)*.28, .2+math.sin(a)*.26, z), .06, 0, .34, "#d8c890", 5, (math.sin(a)*-72, math.cos(a)*72, 0), base=True) for a, z in ((0, .1), (3.1, .3), (1.2, .7), (0.2, .95), (3.3, 1.15), (4.7, .5))]
        for i in range(9): frond(bo, (0, .1, -.15), i*.698+.3, 1.75-.2*(i % 2), .34, .75, .95, "#3f7a2c" if i % 2 else "#5a943a", 6, "vc")
        for a, L in ((.2, 1.8), (1.4, 1.7), (2.9, 1.9), (3.9, 1.7), (5.3, 1.8)): bo.loft(tube([(math.cos(a)*.6, math.sin(a)*.6, -.2), (math.cos(a)*1.25, math.sin(a)*1.25, .0), (math.cos(a)*1.45, math.sin(a)*1.45, -.7), (math.cos(a)*L, math.sin(a)*L, -1.08)], [.13, .12, .10, .04], 6), ROOT, tex="bark")
        for x, y, z, k in ((.75, .55, .9, 1), (-.8, .5, 1.1, -1)): bo.loft(tube([(0, .25, .1), (x*.7, y, z*.6), (x, y*.6, z)], [.11, .08, .07], 6), st, tex="fur"); bo.ball((x, y*.6-.08, z+.05), .20, "#d8486a", (1, 1, 1.2), 1, .06, tex="cloth"); [bo.ball((x+math.cos(b)*.2, y*.6-.1, z+.05+math.sin(b)*.2), .12, "#e8708a", (1, .4, 1), 1, tex="cloth") for b in (0, 1.25, 2.5, 3.75, 5)]
        bo = bo.obj("body", root, (0, 0, 1.12)); a, b = M(), M(); snap_head((a, b), "#7a9a34", "#e0a840", 1.75, 13, "#c83a52"); [a.ball((x*.42, -.30, .42), .13, "#5f7f2c", (1, 1, .9), 1, tex="fur") for x in (-1, 1)]; [a.ball((x*.43, -.40, .45), .075, "#f0e060") for x in (-1, 1)]; [a.box((x*.43, -.47, .45), (.02, .02, .09), "#1a1208") for x in (-1, 1)]
        for i in range(7): q = -1.2+i*.4; frond(a, (math.sin(q)*.3, .15, .30), R_(90)-q, .85, .16, .55, .15, "#d8486a" if i % 2 else "#e8708a", 5, "vc")
        b.loft(tube([(0, -.2, .02), (0, -.7, .06), (.08, -1.1, -.05), (.05, -1.35, -.3)], [(.16, .05), (.14, .05), (.10, .04), (.02, .02)], 7), "#e08090", tex="flat"); hd = a.obj("head", bo, (0, -.12, 1.72)); hd.rotation_euler = (R_(-10), 0, 0); b.obj("jaw", hd, (0, 0, -.04)).rotation_euler = (R_(28), 0, 0)
        for s, x in (("L", 1), ("R", -1)): m = M(); m.loft(tube([(0, 0, 0), (x*.6, -.05, .35), (x*1.15, -.3, .15), (x*1.4, -.6, -.35)], [.15, .12, .10, .07], 7), st, tex="fur"); [m.cyl((x*q, -.1-.2*i, z+.05), .045, 0, .26, "#d8c890", 5, (0, x*30, 0), base=True) for i, (q, z) in enumerate(((.5, .34), (.9, .28), (1.2, .1)))]; [m.loft(tube([(x*1.4, -.6, -.35), (x*1.4+dx, -.8, -.5), (x*1.4+dx*1.5, -.85, -.8)], [.06, .045, .005], 5), "#d8c890") for dx in (-.16, 0, .16)]; m.obj("wing"+s, bo, (x*.2, .15, .75))
        return root
    for f in (ant, monkey, croc, beetle, snapper, potman, sporecap, strangler, rootling, tendril, winifred): C[f.__name__] = f
