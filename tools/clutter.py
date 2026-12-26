"""Things that make a place look used: street furniture, yard clutter and what hangs on the walls of a room."""
from blender_lib import *
WD = dye("#8a6039", "grain"); DW = dye("#5f4128", "grain"); PL = dye("#93693d", "planks"); ST = dye("#8f8a81", "rock"); IR = dye("#55575b", "metal"); GD = dye("#c9a23b", "metal"); CL = dye("#b89f6d", "cloth"); LEAF = "#5a8a34"
N = {}
def new(f): N[f.__name__] = f; return f
def tuft(m, x, y, z, r, col=LEAF, bloom=()):
    m.ball((x, y, z), r, shade(col, .6), (1, 1, .8), 1, .1, tex="grass", lit=True); m.ball((x, y, z+.01), r*1.12, col, (1, 1, .85), 1, .14, mat="leaf", tex="leaves")
    for k, c in enumerate(bloom): a = k*2.4; m.ball((x+math.cos(a)*r*.8, y+math.sin(a)*r*.8, z+r*.62+.02*(k % 2)), .035, c, (1, 1, .6), lit=True)
@new
def planter(m): m.lathe([(.26, 0), (.31, .16), (.31, .34), (.27, .40), (.23, .40), (.23, .34)], [WD, shade(WD, 1.06), WD, DW, DW], 9); m.ring((0, 0, .08), .29, .016, IR, 10, 4); m.ring((0, 0, .33), .315, .016, IR, 10, 4); m.cyl((0, 0, .35), .24, .24, .02, dye("#4a3423", "dirt"), 9); [tuft(m, x, y, .46+h, .15, bloom=c) for x, y, h, c in ((-.09, .02, .03, ("#d8486a", "#d8486a", "#f0eef4")), (.10, .05, 0, ("#e8cc3a", "#d8486a")), (.01, -.10, -.02, ("#e8cc3a", "#f0eef4")))]
@new
def notice_board(m): [m.box((x, 0, .95), (.11, .11, 1.9), DW) for x in (-.62, .62)]; m.box((0, 0, 1.25), (1.2, .06, .82), PL); [m.box((0, -.02, z), (1.3, .09, .08), DW) for z in (.83, 1.67)]; m.poly([(-.82, 1.84), (0, 2.16), (.82, 1.84), (.78, 1.76), (0, 2.06), (-.78, 1.76)], .42, dye("#8a5340", "rooftile")); [(m.box((x, -.040, z), (w, .008, h), c, (0, a, 0)), m.ball((x, -.048, z+h*.42), .012, "#a03028")) for x, z, w, h, a, c in ((-.40, 1.40, .24, .30, 4, "#efe4c8"), (-.10, 1.34, .20, .26, -5, "#e2d2a8"), (.16, 1.44, .22, .20, 3, "#f2ead6"), (.42, 1.30, .22, .34, -3, "#e8d8b0"), (-.30, 1.04, .30, .18, -4, "#f2ead6"), (.14, 1.08, .18, .24, 6, "#e2d2a8"))]
@new
def woodpile(m):
    for r in range(4):
        for i in range(6-(r % 2)): x = -.62+.24*i+.12*(r % 2); z = .11+.205*r; m.cyl((x, 0, z), .108, .104, .58, shade(dye("#6b4a2c", "bark"), .9+.08*((i+r) % 3)), 7, (90, 0, 0)); m.cyl((x, -.292, z), .098, .098, .012, dye("#d2ab76", "grain"), 7, (90, 0, 0))
    [m.box((x, 0, .45), (.07, .5, .90), DW) for x in (-.80, .80)]
@new
def trough(m): m.box((0, 0, .12), (1.30, .30, .24), ST); m.box((0, -.22, .36), (1.5, .10, .34), ST); m.box((0, .22, .36), (1.5, .10, .34), ST); [m.box((x, 0, .36), (.10, .54, .34), ST) for x in (-.70, .70)]; m.box((0, 0, .44), (1.32, .36, .02), "#4f88a8", lit=True) if 0 else m.cyl((0, 0, .43), .001, .001, .001, "#4f88a8"); m._add([(-.65, -.17, .45), (.65, -.17, .45), (.65, .17, .45), (-.65, .17, .45)], [(0, 1, 2, 3)], "#5a93b0", lit=True)
@new
def basket(m): c = dye("#b08a4e", "straw"); m.lathe([(.18, 0), (.25, .14), (.27, .26), (.29, .28), (.24, .28), (.22, .20)], c, 10); [m.ball((.10*math.cos(a), .10*math.sin(a), .27), .075, k, sub=1) for a, k in ((0, "#c8402f"), (1.3, "#d06a2a"), (2.6, "#c8402f"), (3.9, "#8aa83a"), (5.1, "#c8402f"))]; m.ring((0, 0, .27), .25, .018, c, 12, 4, (90, 0, 0), .5)
@new
def hedge(m): m.box((0, 0, .32), (.98, .40, .62), shade("#4d7a30", .7), top=.94, tex="grass", lit=True); [clump_(m, x, y, z) for x, y, z in ((-.34, -.06, .42), (0, .05, .46), (.34, -.03, .43), (-.18, .02, .24), (.20, -.04, .22))]
def clump_(m, x, y, z): m.ball((x, y, z), .30, shade("#5a8a34", m.rng.uniform(.88, 1.1)), (1, .92, .9), 1, .1, mat="leaf", tex="leaves")
@new
def bollard(m): m.lathe([(.16, 0), (.15, .10), (.115, .14), (.105, .58), (.135, .62), (.135, .70), (.06, .80), (.01, .82)], ST, 9)
# --- inside
@new
def rug(m): r = dye("#8a2f3a", "cloth"); g = dye("#d2b060", "cloth"); m.ao = 0; m.box((0, 0, .012), (2.0, 1.3, .016), r); [m.box((0, y, .022), (1.84, .05, .006), g) for y in (-.54, .54)]; [m.box((x, 0, .022), (.05, 1.13, .006), g) for x in (-.90, .90)]; m._add([(0, -.36, .024), (.62, 0, .024), (0, .36, .024), (-.62, 0, .024)], [(0, 1, 2, 3)], shade(r, .72)); m._add([(0, -.20, .026), (.36, 0, .026), (0, .20, .026), (-.36, 0, .026)], [(0, 1, 2, 3)], g); [m.box((x*1.03, -.6+.1*i, .010), (.07, .02, .008), g) for x in (-1, 1) for i in range(13)]
@new
def wall_shelf(m): m.box((0, .10, 1.55), (.96, .26, .05), WD); [m.poly([(-.03, 1.30), (.03, 1.30), (.03, 1.53), (-.03, 1.53)], .20, DW, pos=(x, .12, 0)) for x in (-.38, .38)]; [m.lathe([(.05, 0), (.075, .05), (.06, .12), (.035, .15), (.045, .17)], c, 8, (x, .10, 1.575)) for x, c in ((-.34, "#a8623a"), (-.17, "#4a7a8a"), (.02, "#8a7a4a"))]; [m.box((.20+.07*i, .11, 1.69+.01*(i % 2)), (.055, .18, .23+.02*(i % 2)), c) for i, c in enumerate(("#8a2f2f", "#2f5a8a", "#3f7a3a"))]
@new
def cauldron(m): m.lathe([(.10, .16), (.27, .24), (.33, .42), (.29, .58), (.33, .62), (.28, .62), (.27, .56)], IR, 11); m.cyl((0, 0, .55), .27, .27, .01, "#5f8a3a", 11, lit=True); [m.cyl((math.cos(a)*.24, math.sin(a)*.24, .12), .025, .030, .26, IR, 5) for a in (.5, 2.6, 4.7)]; [m.cyl((0, 0, .06), .05, .04, .62, dye("#4a3626", "bark"), 6, (90, 0, a)) for a in (20, 80, 140)]; [m.ball((x, y, .57), .035, "#8ab85a", (1, 1, .5), lit=True) for x, y in ((.08, .05), (-.1, .08), (.02, -.12))]
@new
def candle_stand(m): m.cyl((0, 0, 0), .15, .10, .05, IR, 8, base=True); m.cyl((0, 0, .05), .022, .018, 1.15, IR, 6, base=True); m.ring((0, 0, 1.20), .15, .014, IR, 10, 4); [(m.cyl((math.cos(a)*.15, math.sin(a)*.15, 1.21), .024, .022, .12, "#f0e8d0", 6, base=True, tex="flat"), m.ball((math.cos(a)*.15, math.sin(a)*.15, 1.365), .022, "#ffd060", (1, 1, 1.9), mat="flame", lit=True)) for a in (.5, 2.6, 4.7)]
@new
def tent(m):
    """Canvas over a ridge pole: it sags between the poles, flares at the foot, and has been mended. The way in is at the front (-y)."""
    A="#c2a470"; B="#ab8b58"; IN="#4a3a2a"; RO="#8a7a5a"; W="#66462a"; n=7; L=2.1
    def row(t): return 1.72-.13*math.sin(math.pi*t)           # the ridge, which sags
    for s in (-1, 1):
        for i in range(n):
            t0=i/n; t1=(i+1)/n; y0=-L/2+L*t0; y1=-L/2+L*t1; c=A if i%2 else B
            if s>0 and i==4: c="#7a6a8a"
            prof=lambda t: [(0, row(t)), (.36, 1.06-.05*math.sin(math.pi*t)), (.72, .48-.05*math.sin(math.pi*t)), (1.12, .03)]
            a=prof(t0); b=prof(t1)
            for k in range(3): m._add([(s*a[k][0],y0,a[k][1]),(s*a[k+1][0],y0,a[k+1][1]),(s*b[k+1][0],y1,b[k+1][1]),(s*b[k][0],y1,b[k][1])], [(0,1,2,3)] if s>0 else [(3,2,1,0)], c)
        # the flap, tied back
        m._add([(0,-L/2-.02,1.66),(s*.98,-L/2-.02,.2),(s*1.08,-L/2-.02,.03),(s*.62,-L/2-.16,.03),(s*.42,-L/2-.2,.62)], [(0,1,2,3,4)] if s<0 else [(4,3,2,1,0)], B if s>0 else A)
        m.ring((s*.5,-L/2-.16,.62),.07,.018,RO,8,4,(90,0,0))
        for y in (-L/2, 0, L/2): m.box((s*1.36,y*1.02,.1),(.035,.05,.22),W,(0,s*24,0)); m.box((s*1.24,y*1.01,.1),(.32,.012,.012),RO,(0,s*22,0))
    m._add([(-1.1,L/2,.03),(1.1,L/2,.03),(.7,L/2,.5),(0,L/2,1.66),(-.7,L/2,.5)], [(4,3,2,1,0)], B)
    m._add([(-1.0,L/2-.06,.03),(1.0,L/2-.06,.03),(.66,L/2-.06,.5),(0,L/2-.06,1.6),(-.66,L/2-.06,.5)], [(0,1,2,3,4)], IN)
    for y in (-L/2-.04, L/2+.02): m.cyl((0,y,0),.04,.035,1.86,W,6,base=True)
    m.box((0,-L/2-.46,.88),(.014,.014,2.02),RO,(-27,0,0)); m.box((0,-L/2-.92,.08),(.05,.035,.2),W,(-20,0,0))
    m.poly([(0,0),(.36,-.09),(0,-.2)],.015,"#b04a4a","y",(.03,-L/2-.04,1.84))
    m.box((.3,.15,.05),(.62,1.5,.07),"#574271",(0,0,3)); m.cyl((.3,.8,.12),.1,.1,.6,"#d8cba8",8,(0,90,0)); m.box((-.45,.55,.14),(.34,.3,.26),W,(0,0,12))

def install(P): P.update(N)
