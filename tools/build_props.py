"""Builds every scenery model. Run: blender-python tools/build_props.py"""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from blender_lib import *
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); OUT = os.path.join(ROOT, "assets/models")
P = {}
def prop(f): P[f.__name__] = f; return f
WOOD="#8a6038"; DWOOD="#66462a"; STONE="#8c8880"; DSTONE="#66635d"; IRON="#5a5c60"; THATCH="#b7964f"; PLASTER="#cdbf9f"
# Which texture goes with which paint. Shades made with shade() and mix() keep the texture of the colour they came from.
for _t, _c in dict(grain=(WOOD, DWOOD, "#8a3f2c", "#8a5f38", "#8a6039", "#b5823a", "#8a5f35", "#77583a", "#6a4a28", "#8a6a45", "#b98d58", "#c99a5a", "#a9a266", "#c4703f", "#8f4f33", "#6f93ab", "#6a4526", "#8a5a34", "#7a4a2c", "#4a3530"), planks=("#93693c", "#a37a3e", "#a07a4a", "#6a4a6a"), rock=(STONE, DSTONE, "#a5a199", "#d5d0c4", "#ece8dc", "#4a4450", "#3a3540", "#5a5460", "#7b7a74", "#7a766e"),
                 metal=(IRON, "#6d7076", "#3d3f43", "#c9a23a", "#f2cf3d", "#c3c8cc"), thatch=(THATCH,), plaster=(PLASTER,), rooftile=("#8a3b2e",), straw=("#d2b352", "#d8bd62", "#c0a25c", "#cbb06a", "#d8bd72"), cloth=("#9a7f52", "#b04a4a", "#a8433a", "#efeadb", "#8a2a3a", "#7a2a3a", "#b59c69", "#a68d5b", "#a83232", "#efe6cf", "#8a3a8a", "#e0d0e8", "#2a4a8a", "#d8d8e8", "#d8cba8"), dirt=("#5a3d24", "#4a3019", "#6b5a3a"), fur=("#b98a5a", "#a8703f", "#6f6f74", "#d8d2c4")).items():
    for _h in _c: dye(_h, _t)

def tree(m, trunk, leaf, h=1.6, r=.95, style="round", tr=.16):
    m.cyl((0,0,0), tr*1.5, tr, h, trunk, 6, base=True)
    for a in (20,140,260):
        m.box((math.cos(math.radians(a))*tr*1.4, math.sin(math.radians(a))*tr*1.4, .08), (.22,.1,.2), shade(trunk,.85), (0,-25,a))
    if style == "round":
        m.ball((0,0,h+.45), r, leaf, (1,1,.8), 1, .1); m.ball((.45,.2,h+.05), r*.6, shade(leaf,.88), (1,1,.8), 1, .1); m.ball((-.4,-.3,h+.15), r*.62, shade(leaf,1.1), (1,1,.8), 1, .1)
    elif style == "pine":
        for k in range(4): m.cyl((0,0,h*.45+k*.62), r*(1-k*.2), r*.25*(1-k*.25)+.001*(k<3), .95, shade(leaf,.85+k*.1), 7, base=True)
    elif style == "willow":
        m.ball((0,0,h+.4), r, leaf, (1,1,.6), 1, .06)
        for i in range(9):
            a = i*2*math.pi/9; m.box((math.cos(a)*r*.86, math.sin(a)*r*.86, h-.25), (.34,.12,1.25), shade(leaf,.8+.05*(i%4)), (0,0,math.degrees(a)+90), top=1.1)
    elif style == "tall":
        for k,(x,y,z,s) in enumerate([(0,0,.9,.8),(.5,.1,.35,.7),(-.45,.3,.4,.68),(0,-.5,.3,.7),(.1,.45,.1,.6)]): m.ball((x*r,y*r,h+z), r*s, shade(leaf,.85+.08*k), (1,1,.85), 1, .1)
@prop
def tree_normal(m): tree(m, "#6b4a2b", "#4f8a34")
@prop
def tree_pine(m): tree(m, "#5b4028", "#35693a", 1.5, 1.0, "pine", .13)
@prop
def tree_oak(m): tree(m, "#77583a", "#5f8d2f", 1.7, 1.25, "tall", .27)
@prop
def tree_willow(m): tree(m, "#6d6440", "#8a9f49", 2.0, 1.25, "willow", .24)
@prop
def tree_maple(m): tree(m, "#6e452c", "#c2612a", 1.9, 1.2, "round", .2)
@prop
def tree_yew(m): tree(m, "#5a3222", "#2c5230", 1.8, 1.45, "tall", .36)
@prop
def tree_elder(m):
    tree(m, "#586a78", "#4fa6b8", 2.3, 1.1, "round", .22)
    for i in range(7): m.ball((math.cos(i*2.4)*.85, math.sin(i*2.4)*.85, 2.3+.13*i), .09, "#d8fbff", sub=1)
@prop
def tree_dead(m):
    m.cyl((0,0,0), .2, .1, 1.7, "#5d5046", 6, base=True)
    for a,z,l in ((10,1.1,.8),(130,1.35,.7),(250,.9,.6)): m.cyl((math.cos(math.radians(a))*l*.4, math.sin(math.radians(a))*l*.4, z+.25), .06, .02, l, "#5d5046", 5, (0,55,a))
def stump(m, r): m.cyl((0,0,0), r*1.4, r, .32, "#6b4a2b", 7, base=True); m.cyl((0,0,.325), r*.92, r*.92, .02, "#c9a36b", 7)
@prop
def stump_small(m): stump(m,.2)
@prop
def stump_big(m): stump(m,.36)
def rock(m, base, spots=None):
    m.ball((0,0,.25), .48, base, (1,.95,.95), 1, .12); m.ball((.26,-.2,.14), .28, shade(base,.88), (1,1,.9), 1, .14); m.ball((-.28,.2,.13), .25, shade(base,1.08), (1,1,.9), 1, .14)
    if spots:
        for a,e,s in ((0,55,.13),(75,35,.12),(150,50,.14),(215,30,.12),(290,45,.13),(330,15,.1),(110,75,.11)):
            a,e = math.radians(a), math.radians(e); m.ball((math.cos(a)*math.cos(e)*.46, math.sin(a)*math.cos(e)*.44, .25+math.sin(e)*.44), s, spots, (1,1,.8), 1, .18)
for k,c in dict(copper="#c4703c",tin="#c9c7c2",iron="#7d3423",coal="#1f1f24",silver="#e8ebf2",gold="#f0c92c",cobalt="#8a6cc4",verdite="#3d3d60",sunsteel="#ff9d2a",gem="#c43ad0",essence="#dfe3f0").items():
    P["rock_"+k] = (lambda c: lambda m: rock(m, "#7b6f62", c))(c)
@prop
def rock_empty(m): rock(m, "#7b6f62")
@prop
def boulder(m): m.ball((0,0,.55), .85, STONE, (1,1,.85), 1, .13); m.ball((.5,.35,.3), .45, DSTONE, (1,1,.9), 1, .13)
@prop
def bush(m): m.ball((0,0,.3), .42, "#4d7d33", (1,1,.85), 1, .13); m.ball((.25,.15,.22), .28, "#5c913c", (1,1,.9), 1, .13)
@prop
def flowers(m):
    for x,y,c in ((-.2,-.1,"#e0d040"),(.15,.2,"#e8e8f0"),(.22,-.2,"#d05070"),(-.1,.24,"#7a6ae0")): m.box((x,y,.12),(.03,.03,.24),"#4d8a33"); m.ball((x,y,.27),.075,c,(1,1,.6),1)
@prop
def grass_tuft(m):
    for i in range(5): m.cyl((math.cos(i*1.3)*.1, math.sin(i*1.3)*.1, 0), .035, 0, .28+.05*(i%3), "#5f9038", 3, (12*math.sin(i),12*math.cos(i),0), base=True)
@prop
def reeds(m):
    for i in range(6): x,y=math.cos(i*2.3)*.25,math.sin(i*2.3)*.25; m.cyl((x,y,0),.025,.015,.9+.1*(i%3),"#6d8a45",4,base=True); m.cyl((x,y,.85+.1*(i%3)),.05,.04,.2,"#5d3a20",5)
@prop
def flax_plant(m):
    for i in range(5): x,y=math.cos(i*1.26)*.18,math.sin(i*1.26)*.18; m.box((x,y,.25),(.03,.03,.5),"#6a9a4a"); m.ball((x,y,.53),.07,"#6f8fe0",(1,1,.7),1)
@prop
def wheat_plant(m):
    for i in range(9): x,y=(i%3-1)*.27,(i//3-1)*.27; m.box((x,y,.35),(.035,.035,.7),"#c9a63d"); m.box((x,y,.74),(.08,.08,.2),"#e0bd52",top=.4)
@prop
def cave_mushrooms(m):
    for x,y,s in ((0,0,1),(.25,.1,.6),(-.2,.2,.7)): m.cyl((x,y,0),.06*s,.05*s,.35*s,"#d8cfe0",6,base=True); m.cyl((x,y,.33*s),.2*s,.03,.17*s,"#8a5ac0",7,base=True)
@prop
def stalagmite(m): m.cyl((0,0,0),.32,0,1.4,"#4d4a50",6,base=True); m.cyl((.3,.15,0),.2,0,.8,"#5a565d",5,base=True)
# --- building modules: wall runs along x, centred on the tile edge
def wallbase(m): m.box((0,0,.2),(1.0,.18,.4),STONE)
@prop
def wall(m): wallbase(m); m.box((0,0,1.4),(1,.12,2.0),PLASTER); m.box((-.46,0,1.4),(.1,.16,2.0),WOOD); m.box((0,0,2.35),(1,.17,.12),WOOD)
@prop
def wall_window(m):
    wallbase(m); m.box((0,0,.7),(1,.12,.6),PLASTER); m.box((0,0,2.1),(1,.12,.6),PLASTER); m.box((-.35,0,1.4),(.3,.12,.8),PLASTER); m.box((.35,0,1.4),(.3,.12,.8),PLASTER)
    m.box((0,0,1.4),(.4,.04,.8),"#8fb9cc"); m.box((0,0,1.4),(.05,.09,.8),DWOOD); m.box((0,0,1.4),(.4,.09,.05),DWOOD); m.box((0,0,1.0),(.5,.2,.06),DWOOD); m.box((-.46,0,1.4),(.1,.16,2.0),WOOD); m.box((0,0,2.35),(1,.17,.12),WOOD)
@prop
def wall_door(m): m.box((-.44,0,1.2),(.12,.2,2.4),DWOOD); m.box((.44,0,1.2),(.12,.2,2.4),DWOOD); m.box((0,0,2.2),(1,.18,.42),PLASTER); m.box((0,0,2.0),(1,.2,.1),DWOOD); m.box((.4,.42,.98),(.06,.8,1.9),WOOD)
def stone(m, h, cols=(STONE,)):
    for r in range(int(h/.4)):
        o = .25 if r%2 else 0
        m.box((-.25+o*.0,0,.2+r*.4),(.5,.2,.4),shade(STONE,.92+.1*((r*7)%3)/2)); m.box((.25,0,.2+r*.4),(.5,.2,.4),shade(STONE,.92+.1*((r*5+1)%3)/2))
@prop
def stonewall(m): stone(m,2.4)
@prop
def stonewall_door(m): m.box((-.42,0,1.2),(.16,.26,2.4),DSTONE); m.box((.42,0,1.2),(.16,.26,2.4),DSTONE); m.box((0,0,2.2),(1,.24,.4),STONE)
@prop
def stonewall_window(m): stone(m,1.0); m.box((-.35,0,1.4),(.3,.2,1.2),STONE); m.box((.35,0,1.4),(.3,.2,1.2),STONE); m.box((0,0,2.2),(1,.2,.4),STONE)
@prop
def battlement(m): m.box((-.25,0,.25),(.45,.3,.5),STONE); m.box((.25,0,.1),(.55,.3,.2),DSTONE)
@prop
def corner_post(m): m.box((0,0,1.22),(.24,.24,2.44),DWOOD)
@prop
def fence(m): m.box((0,0,.62),(1,.05,.1),WOOD); m.box((0,0,.32),(1,.05,.1),WOOD); m.box((-.48,0,.4),(.1,.1,.8),DWOOD); m.box((.02,0,.4),(.08,.08,.75),DWOOD)
@prop
def cavewall(m): m.ball((0,0,.7),.78,"#4a464b",(1,1,1.5),1,.12); m.ball((.2,.2,1.5),.5,"#565157",(1,1,1.2),1,.15)
@prop
def tower_top(m): m.cyl((0,0,0),1.75,0,2.2,"#8a3b2e",8,base=True); m.cyl((0,0,2.1),.03,.03,.9,WOOD,4,base=True); m.box((.3,0,2.8),(.6,.03,.3),"#c9a23a")
# --- furniture and stations
@prop
def bank_chest(m): m.box((0,0,.28),(.85,.55,.5),WOOD); m.cyl((0,0,.53),.28,.28,.85,DWOOD,8,(0,90,0)); m.box((-.3,0,.42),(.08,.6,.78),"#c9a23a"); m.box((.3,0,.42),(.08,.6,.78),"#c9a23a"); m.box((0,-.3,.5),(.14,.06,.16),"#f2cf3d")
@prop
def anvil(m): m.box((0,0,.14),(.6,.45,.28),DWOOD); m.box((0,0,.38),(.3,.24,.24),IRON,top=.8); m.box((0,0,.6),(.74,.3,.22),"#6d7076"); m.cyl((-.5,0,.62),.12,0,.34,"#6d7076",6,(0,-90,0))
@prop
def range(m): m.box((0,0,.5),(.95,.75,1.0),IRON); m.box((0,0,1.02),(1,.8,.08),"#3d3f43"); m.box((0,-.38,.4),(.56,.06,.44),"#251c1a"); m.box((0,-.4,.32),(.42,.05,.22),"#ff7a1e"); m.cyl((.25,.2,1.05),.12,.1,1.3,"#3d3f43",6,base=True); m.cyl((-.2,-.05,1.06),.18,.2,.2,"#8d5a34",8,base=True)
import builtins; range = builtins.range
@prop
def spinning_wheel(m): m.box((0,0,.35),(.9,.24,.08),WOOD,(0,-8,0)); m.box((-.35,0,.16),(.07,.3,.32),DWOOD); m.box((.35,0,.18),(.07,.3,.36),DWOOD); m.ring((.2,0,.8),.4,.04,DWOOD,12,4,(90,0,0)); m.box((.2,0,.8),(.76,.04,.04),WOOD); m.box((.2,0,.8),(.04,.04,.76),WOOD); m.box((.2,.08,.6),(.06,.05,.5),DWOOD); m.cyl((-.36,0,.6),.09,.06,.28,"#ece8df",6)
@prop
def loom(m): m.box((-.45,0,.7),(.1,.5,1.4),DWOOD); m.box((.45,0,.7),(.1,.5,1.4),DWOOD); m.box((0,0,1.35),(1,.12,.1),WOOD); m.box((0,0,.4),(1,.12,.1),WOOD); m.box((0,0,.88),(.7,.03,.9),"#b04a4a")
@prop
def tanning_rack(m):
    m.box((-.45,0,.65),(.08,.08,1.3),DWOOD); m.box((.45,0,.65),(.08,.08,1.3),DWOOD); m.box((0,0,1.26),(1,.08,.08),WOOD); m.poly([(-.3,.3),(.3,.3),(.38,.8),(.25,1.2),(-.25,1.2),(-.38,.8)],.04,"#b98a5a")
@prop
def table(m):
    """Five boards on turned legs, and somebody's mug."""
    m.jit=.03
    for k in range(5): y=-.32+.16*k; x=.006*((k*7)%5-2); m.loft([[Vector((x+sx,y+sy,z)) for sx,sy in((-w,-.077),(w,-.077),(w,.077),(-w,.077))] for z,w in((.585,.485),(.592,.498),(.648,.498),(.656,.490))],shade(WOOD,.94+.05*((k*3)%4)),tex="grain")
    for y in(-.31,.31): m.box((0,y,.535),(.80,.030,.10),DWOOD)
    for x in(-.40,.40): m.box((x,0,.535),(.030,.60,.10),DWOOD)
    for x in(-.40,.40):
        for y in(-.31,.31): m.box((x,y,.535),(.075,.075,.11),DWOOD); m.lathe([(.022,0),(.034,.02),(.026,.06),(.034,.20),(.042,.34),(.030,.41),(.040,.44),(.028,.47),(.036,.485)],DWOOD,9,(x,y,0),tex="grain")
    m.lathe([(.050,.656),(.058,.668),(.056,.74),(.060,.768),(.050,.768),(.046,.735)],"#9a8f80",12,(.15,.05,0)); m.ring((.218,.05,.712),.030,.009,"#9a8f80",10,4,(90,0,0)); m.cyl((.15,.05,.752),.047,.047,.004,"#5a3a22",12)
    m.lathe([(.05,.656),(.105,.664),(.125,.678),(.112,.674),(.06,.667)],"#e6dcc8",16,(-.20,-.08,0)); m.ball((-.20,-.08,.690),.052,"#c8924a",(1.2,.9,.55),2,.04,tex="flat")
@prop
def chair(m):
    """Ladder-backed, with a rush seat."""
    m.jit=.03; T=lambda z: .185+max(0,z-.42)*.16      # the back leans
    for x in(-.18,.18):
        m.loft(tube([(x*1.04,.200,0),(x,T(.42),.42),(x*.98,T(.75),.75),(x*.96,T(1.0),1.0)],[.026,.024,.021,.015],8),DWOOD,tex="grain"); m.ball((x*.96,T(1.0),1.005),.024,DWOOD,sub=2,tex="grain"); m.lathe([(.018,0),(.026,.03),(.021,.09),(.027,.24),(.021,.36),(.025,.42)],DWOOD,8,(x*1.08,-.19,0),tex="grain")
        for z in(.14,.27): m.cyl((x*1.05,.195,z),.012,.012,.385,DWOOD,6,(90,0,0),base=True)
    for z in(.18,.30): m.cyl((-.19,-.19,z),.012,.012,.38,DWOOD,6,(0,90,0),base=True)
    m.cyl((-.19,.198,.20),.012,.012,.38,DWOOD,6,(0,90,0),base=True)
    m.loft([oval((0,0,z),a,b,20,5) for z,a,b in((.405,.205,.200),(.425,.225,.218),(.445,.222,.215),(.452,.190,.185))],"#c9a968",tex="straw")
    for k in range(3): z=.62+.145*k; m.loft([[Vector((x,T(z)+.010-.050*(1-(x/.17)**2)*.6+dy,z+dz)) for dy,dz in((-.010,-.036),(.010,-.036),(.010,.030+.022*(1-(x/.17)**2)),(-.010,.030+.022*(1-(x/.17)**2)))] for x in(-.175,-.10,-.035,.035,.10,.175)],WOOD,tex="grain")
@prop
def bed(m, look=0):
    """A bed that somebody made, with a quilt that somebody else made. look picks the quilt."""
    F,FD=(WOOD,DWOOD) if look%2==0 else ("#7a5434","#4e3320"); m.jit=.02
    for y,h in((.885,.98),(-.885,.60)):
        for x in(-.415,.415): m.loft([oval((x,y,z),r,r,8) for z,r in((0,.034),(.06,.040),(h-.10,.036),(h-.06,.028))],F,tex="grain"); m.ball((x,y,h-.022),.044,F,sub=2,tex="grain")
        m.box((0,y,h-.13),(.80,.036,.075),F); m.box((0,y,.27),(.80,.036,.11),F); n=7
        for k in range(n): m.box((-.33+.66*k/(n-1),y,(h+.12)/2+.02),(.036,.020,h-.42),FD)
    for x in(-.425,.425): m.box((x,0,.27),(.034,1.74,.12),F)
    m.loft([oval((0,.0,z),w,l,28,7) for z,w,l in((.27,.40,.85),(.30,.415,.865),(.44,.415,.865),(.475,.395,.845))],"#efe8d8",tex="cloth")
    for x,y,t,c in((0,.655,0,"#fbf6ea"),): m.loft([[Vector((px*k+x,(py*k)*.62+y,z)) for px,py in [(q.x,q.y) for q in oval((0,0,0),.325,.26,20,3.4)]] for z,k in((.475,.80),(.500,.97),(.535,1.0),(.575,.90),(.600,.62),(.606,.30))],c,tex="cloth")
    SETS=(["#b8483e","#d8a83a","#ece0c6","#6a8a5a","#4a7a9a","#8a5a8a"],["#466a96","#ece2cc","#7b9cc0"],["#5c7c4c","#e2cf98","#8aa866","#c0803a"],["#7c4a6c","#e3b0ac","#efe0d2","#a8607e"]); C_=SETS[look]
    cut=[(-.462,.285),(-.476,.40),(-.455,.505),(-.370,.560),(-.185,.572),(0,.576),(.185,.572),(.370,.560),(.455,.505),(.476,.40),(.462,.285)]; rows=[-.852,-.845,-.800,-.625,-.450,-.275,-.100,.075,.250,.330,.420]; dz=[-.235,-.10,-.010,0,.004,.002,.005,.002,.004,.012,.010]
    puff=random.Random(look+3); V=[[Vector((x,y,max(.27,z+(d if 2<=i<=8 else d*.4)))) for i,(x,z) in enumerate(cut)] for y,d in zip(rows,dz)]
    def shade_of(r,c):
        if r>=8: return "#f6f0e2" if r==9 else C_[0]       # turned down at the top
        if look==0: return C_[(r*5+c*2+(r*c)%3)%6]
        if look==1: return C_[(r+c)%2] if not (r in(3,4,5) and c in(4,5)) else C_[2]
        if look==2: return C_[(0,1,2,1,0,0,1,2,1,0)[c]] if r%4!=3 else C_[3]
        return C_[(c+abs(r%4-2))%4]
    for r in range(len(rows)-1):
        for c in range(len(cut)-1):
            a,b,d_,e=V[r][c],V[r][c+1],V[r+1][c+1],V[r+1][c]; mid=(a+b+d_+e)/4; mid=mid+Vector((0 if 2<=c<=7 else (-.012 if c<2 else .012),0,.013 if 2<=c<=7 else 0)); col=shade_of(r,c)
            m._add([a,b,d_,e,mid],[(0,1,4),(1,2,4),(2,3,4),(3,0,4)],col,tex="cloth")
    for side in(0,-1): m.loft(tube([tuple(V[r][side]) for r in range(len(rows))],[.012]*len(rows),5),shade(C_[0],.8),tex="cloth",ghost=True)
    m.loft(tube([tuple(p+Vector((0,.006,.004))) for p in V[-1]],[.015]*len(cut),6),shade(C_[0],.85),tex="cloth",ghost=True)
@prop
def bed_b(m): bed(m,1)
@prop
def bed_c(m): bed(m,2)
@prop
def bed_d(m): bed(m,3)
@prop
def bookshelf(m):
    m.box((0,.12,.95),(1,.1,1.9),DWOOD); m.box((-.46,0,.95),(.08,.34,1.9),WOOD); m.box((.46,0,.95),(.08,.34,1.9),WOOD)
    for s in range(4):
        m.box((0,0,.1+s*.6),(.94,.34,.06),WOOD)
        if s<3:
            for b in range(7): m.box((-.37+b*.12,0,.33+s*.6+.02*(b%3)),(.09,.22,.36+.04*(b%3)),["#8a2f2f","#2f5a8a","#3f7a3a","#a8843a","#5a3a7a"][(b*3+s)%5])
@prop
def counter(m): m.box((0,0,.45),(1,.5,.9),WOOD); m.box((0,0,.94),(1.02,.62,.08),DWOOD)
@prop
def barrel(m): m.lathe([(.24,0),(.31,.2),(.33,.4),(.31,.6),(.24,.8)],[WOOD,"#8a5f38",WOOD,"#8a5f38"],8); m.ring((0,0,.2),.32,.02,IRON,8); m.ring((0,0,.6),.32,.02,IRON,8)
@prop
def crate(m): m.box((0,0,.35),(.7,.7,.7),"#93693c"); [m.box((x,-.0,z),(.08,.74,.08),DWOOD) for x in(-.34,.34) for z in(.04,.68)]; [m.box((0,y,z),(.74,.08,.08),DWOOD) for y in(-.34,.34) for z in(.04,.68)]
@prop
def sacks(m): m.ball((-.15,0,.22),.28,"#b59c69",(1,.9,.95),1,.05); m.ball((.22,.1,.2),.25,"#a68d5b",(1,.9,.95),1,.05); m.cyl((-.15,0,.44),.06,.1,.12,"#8f7748",6)
@prop
def well(m): m.lathe([(.62,0),(.6,.65),(.45,.65),(.45,.35)],[STONE,"#a5a199",DSTONE],10); m.cyl((0,0,.36),.46,.46,.02,"#3f6fae",10); m.box((-.55,0,1.1),(.09,.09,1.3),WOOD); m.box((.55,0,1.1),(.09,.09,1.3),WOOD); m.cyl((0,0,1.5),.05,.05,1.1,DWOOD,6,(0,90,0)); m.poly([(-.8,1.65),(.8,1.65),(.8,1.75),(-.8,1.75)],.9,"#8a3b2e"); m.cyl((0,0,1.95),.62,.02,.5,"#8a3b2e",4,rot=(0,0,0),scale=(1.3,.9,1))
@prop
def signpost(m): m.box((0,0,.8),(.1,.1,1.6),DWOOD); m.poly([(0,1.1),(.6,1.1),(.75,1.22),(.6,1.34),(0,1.34)],.06,WOOD); m.poly([(0,1.4),(0,1.64),(-.55,1.64),(-.7,1.52),(-.55,1.4)],.06,"#8a6038")
@prop
def lamp_post(m): m.cyl((0,0,0),.07,.05,2.0,IRON,6,base=True); m.box((0,0,2.12),(.24,.24,.3),"#ffd87a"); m.cyl((0,0,2.27),.24,0,.2,IRON,4,base=True)
@prop
def torch(m): m.cyl((0,0,0),.05,.06,1.3,DWOOD,5,base=True); m.cyl((0,0,1.3),.1,.13,.15,IRON,6,base=True); m.flame((0,0,1.38),.13,.5)
@prop
def ladder(m): m.box((-.25,0,1.2),(.08,.08,2.6),WOOD,(12,0,0)); m.box((.25,0,1.2),(.08,.08,2.6),WOOD,(12,0,0)); [m.box((0,.26-i*.085*1.0-.0,.2+i*.4),(.5,.06,.06),DWOOD) for i in range(6)]
@prop
def trapdoor(m): m.box((0,0,.04),(1,1,.08),DSTONE); m.box((0,0,.09),(.8,.8,.04),"#141014"); m.box((-.25,0,.12),(.06,.8,.05),WOOD); m.box((.25,0,.12),(.06,.8,.05),WOOD); [m.box((0,y,.12),(.5,.06,.05),WOOD) for y in(-.25,0,.25)]
@prop
def crypt_door(m): m.box((-.75,0,1.2),(.4,.5,2.4),DSTONE); m.box((.75,0,1.2),(.4,.5,2.4),DSTONE); m.box((0,0,2.45),(2.1,.6,.4),STONE); m.box((0,0,1.1),(1.1,.16,2.2),"#3a3540"); m.ball((0,-.1,1.4),.2,"#d8d0b8",(1,.5,1.2)); m.box((.35,-.1,1),(.08,.08,.2),"#b8a24a")
@prop
def tombstone(m): m.poly([(-.3,0),(.3,0),(.3,.7),(.15,.9),(-.15,.9),(-.3,.7)],.14,STONE); m.box((0,-.08,.58),(.26,.02,.05),DSTONE); m.box((0,-.08,.58),(.05,.02,.26),DSTONE); m.box((0,-.4,.03),(.6,.7,.06),"#6b5a3a")
@prop
def coffin(m): m.box((0,0,.3),(.9,2,.6),DSTONE); m.box((.1,.05,.66),(.95,2.05,.14),STONE,(0,0,5))
@prop
def fire(m):
    for a in(0,60,120): m.cyl((0,0,.08),.07,.07,.8,DWOOD,5,(90,0,a))
    m.flame((0,0,.08),.24,.86); m.flame((.15,.09,.1),.13,.52,1); m.flame((-.14,.06,.1),.12,.44,2); m.flame((.01,-.17,.1),.12,.4,3)
@prop
def standing_stone(m): m.box((0,0,1.0),(.6,.4,2.0),STONE,(3,2,0),top=.75); m.box((0,-.2,1.2),(.14,.06,.5),"#ffffff",mat="glow")
@prop
def patch(m):
    """A garden bed. It was a bed."""
    B="#c9a23a"; m.box((0,0,.05),(.90,.86,.12),"#5a3d24",top=.95); [m.box((x,0,.13),(.15,.80,.07),"#4a3019",top=.6) for x in(-.28,0,.28)]; [m.box((s*.465,0,.075),(.035,.90,.09),DWOOD) for s in(-1,1)]
    for y,h in((.455,.46),(-.455,.27)): [m.cyl((x,y,0),.022,.020,h,B,5,base=True) for x in(-.465,.465)]; [m.box((x,y,h+.02),(.055,.055,.055),B,(0,0,45),top=.6) for x in(-.465,.465)]; m.box((0,y,h-.03),(.93,.026,.026),B); m.box((0,y,.15),(.93,.02,.02),B); [m.box((x,y,h/2+.06),(.016,.016,h-.18),B) for x in(-.30,-.15,0,.15,.30)]
    m.box((0,.375,.135),(.62,.13,.075),"#d8ccac",(8,0,0),top=.85); m.box((0,-.36,.118),(.92,.15,.035),"#a85a5a",tex="cloth"); [m.box((-.36+k*.18,-.36,.139),(.10,.10,.006),("#e0c890","#5a7a8a")[k%2],(0,0,45)) for k in range(5)]
@prop
def patch_weeds(m): patch(m); [m.cyl((math.cos(i*2.4)*.32,math.sin(i*2.4)*.32,.1),.07,0,.3+.04*(i%3),"#7d8f35",3,(10*math.sin(i),10*math.cos(i),0),base=True) for i in range(11)]
def bedrow(m,st):
    """One of the three rows in a garden bed: sprouts, then leaves, then more leaves."""
    n,l,w,t=((3,.10,.014,38),(7,.19,.026,46),(11,.27,.032,56))[st]
    for i in range(3):
        y=-.22+i*.20
        for k in range(n): a=k*2.4+i*.8; q=t*(.45+.55*((k*37)%10)/10); m.cyl((0,y,.15),w,.002,l*(.75+.25*((k*53)%10)/10),("#5d9a3e","#6fac48","#4f8a34","#83bd55")[k%4],4,(q*math.sin(a),q*math.cos(a),0),base=True)
        if st: m.ball((0,y,.17),.030+.02*st,"#4f8a34",(1,1,.7),1)
def crop_dead(m):
    patch(m)
    for i in range(6): x,y=(i%3-1)*.3,(i//3-.5)*.45; m.cyl((x,y,.12),.035,.098,.21,"#5d4a30",5,base=True); m.ball((x,y,.344),.098,shade("#5d4a30",1.12),(1,1,.8),1,.1)
prop(crop_dead)
@prop
def row_0(m): bedrow(m,0)
@prop
def row_1(m): bedrow(m,1)
@prop
def row_2(m): bedrow(m,2)
@prop
def row_fruit(m):
    for i in range(3):
        for k in range(3): a=k*2.1+i*1.1; m.ball((math.cos(a)*.085,-.22+i*.20+math.sin(a)*.085,.20+.045*k),.040,"#ffffff" if k%2 else "#e8e8e8",(1,1,1.05),2)
@prop
def compost_bin(m): m.box((0,0,.4),(.9,.8,.8),DWOOD); m.box((0,0,.8),(.76,.66,.06),"#3b2a1a")
@prop
def hurdle(m): m.box((-.46,0,.35),(.08,.3,.7),DWOOD); m.box((.46,0,.35),(.08,.3,.7),DWOOD); m.box((0,0,.62),(1,.08,.1),"#b5823a"); m.box((0,0,.34),(1,.06,.08),"#b5823a")
@prop
def stepping_stone(m): m.cyl((0,0,-.25),.4,.34,.42,STONE,8,base=True)
@prop
def dummy(m):
    """Straw on a post, with string round it and a sack for a head. It has been hit a good deal."""
    st="#c8a95e"; m.cyl((0,0,0),.055,.05,1.2,DWOOD,8,base=True); m.loft([oval((0,0,.03),.26,.05,8),oval((0,0,.07),.25,.045,8)],DWOOD,tex="planks"); m.loft([oval((0,0,.03),.05,.26,8),oval((0,0,.07),.045,.25,8)],DWOOD,tex="planks")
    m.lathe([(.12,.72),(.23,.76),(.255,.90),(.215,.98),(.265,1.08),(.275,1.20),(.225,1.30),(.215,1.36),(.10,1.41)],[st,shade(st,1.05),st,shade(st,.92),st,shade(st,1.06),shade(st,.94),st],14,tex="straw"); [m.ring((0,0,z),r,.016,"#7a5a34",16,5) for z,r in((.98,.222),(1.31,.228))]
    m.cyl((-.52,0,1.16),.040,.040,1.04,WOOD,8,(0,90,0),base=True)
    for x in(-1,1): m.lathe([(.05,0),(.085,.03),(.080,.17),(.05,.21)],st,10,(x*.33,0,1.16),(0,x*90,0),tex="straw"); m.ring((x*.42,0,1.16),.083,.012,"#7a5a34",10,4,(0,90,0)); [m.cyl((x*.52,math.sin(a)*.03,1.16+math.cos(a)*.03),.012,.002,.12,shade(st,1.1),4,(math.degrees(math.sin(a))*-.4,x*90-math.cos(a)*14,0),base=True,tex="straw") for a in(0,1.3,2.6,3.9,5.2)]
    m.ball((0,-.01,1.57),.165,"#d8c49a",(.95,.95,1.08),2,tex="cloth"); m.ring((0,0,1.415),.085,.018,"#7a5a34",12,5); [m.box((s*.055,-.155,1.60),(.050,.012,.012),"#3a2a20",(0,r,0)) for s in(-1,1) for r in(45,-45)]; m.box((0,-.160,1.515),(.11,.012,.012),"#3a2a20")
    [m.cyl((0,-.262-.004*k,1.13),r,r,.012,c,14,(90,0,0)) for k,(r,c) in enumerate(((.115,"#f0e8d8"),(.080,"#b03030"),(.038,"#f0e8d8")))]
@prop
def archery_target(m): m.cyl((0,0,.9),.5,.5,.16,"#e8dfc0",10,(90,0,0)); m.cyl((0,-.09,.9),.34,.34,.02,"#c03a30",10,(90,0,0)); m.cyl((0,-.105,.9),.15,.15,.02,"#f2cf3d",10,(90,0,0)); m.box((-.3,.2,.6),(.08,.08,1.3),DWOOD,(-15,0,0)); m.box((.3,.2,.6),(.08,.08,1.3),DWOOD,(-15,0,0))
@prop
def tent(m): m.poly([(-1,0),(1,0),(0,1.7)],2.0,"#9a7f52"); m.poly([(-.35,0),(.35,0),(0,1.1)],2.04,"#3a2c1c"); m.cyl((0,-1.02,1.6),.04,.04,.4,DWOOD,4)
@prop
def cart(m): m.box((0,0,.6),(1.6,.9,.12),WOOD); m.box((0,.42,.82),(1.6,.07,.4),WOOD); m.box((0,-.42,.82),(1.6,.07,.4),WOOD); m.box((1.2,0,.55),(1,.08,.08),DWOOD); [m.ring((-.2,y,.4),.36,.06,DWOOD,10,4,(90,0,0)) for y in(-.52,.52)]; m.ball((-.3,0,.8),.35,"#d8bd62",(1.5,1,.8),1,.1)
@prop
def haybale(m): m.box((0,0,.35),(1,.7,.7),"#d2b352"); m.box((-.25,0,.35),(.05,.73,.73),"#8a6a2e"); m.box((.25,0,.35),(.05,.73,.73),"#8a6a2e")
@prop
def dock(m): [m.box((-.375+i*.25,0,0),(.235,1,.08),shade("#8a6a45",.9+.06*(i%3))) for i in range(4)]; m.box((0,-.4,-.5),(.12,.12,1),DWOOD); m.box((0,.4,-.5),(.12,.12,1),DWOOD)
@prop
def boat(m): m.poly([(-1.3,.55),(-1,0),(1,0),(1.4,.6),(.95,.42),(-.95,.42)],.95,"#7a4f2c"); m.box((0,0,.44),(1.7,.7,.04),"#4a2f1a"); m.box((-.4,0,.5),(.2,.8,.06),WOOD); m.box((.4,0,.5),(.2,.8,.06),WOOD)
@prop
def scarecrow(m):
    """Somebody's old clothes, a sack and a good hat. The birds bring it things."""
    import statues as S
    st="#d2b062"; out=dict(armR=(-4,86,0),armL=(-4,-86,0),foreR=(0,10,0),foreL=(-6,14,0),legL=(0,-7,0),legR=(0,7,0),chest=(3,0,3)); m.jit=.02
    m.cyl((0,.03,0),.045,.040,1.75,DWOOD,8,base=True); m.cyl((-.72,.03,1.44),.030,.030,1.44,DWOOD,7,(0,90,0),base=True); m.tex="flat"
    S.figure(m,"shirt sleeves",out,"#5f709c",(0,0,.02),0,1.0,"cloth",dark="#3c486c"); S.figure(m,"trousers",out,"#7a6446",(0,0,.02),0,1.0,"cloth",dark="#4e3e2a"); S.figure(m,"scarf",out,"#b8483a",(0,0,.02),0,1.0,"fur",dark="#7e2c24")
    m.box((.10,-.135,1.18),(.11,.012,.12),"#c89a4a",(4,0,12),tex="cloth"); m.box((-.075,-.115,.62),(.10,.012,.12),"#8a4a52",(0,0,0),tex="cloth")
    for x in(-1,1):
        for k in range(7): a=k*.9; m.cyl((x*.70,.0+math.cos(a)*.022,1.415+math.sin(a)*.022),.012,.002,.17,shade(st,.9+.05*(k%4)),4,(math.cos(a)*-16,x*90+math.sin(a)*16,0),base=True,tex="straw"); m.cyl((x*.115+math.cos(a)*.03,.012+math.sin(a)*.03,.20),.013,.002,.17,shade(st,.9+.05*(k%4)),4,(180+math.sin(a)*14,math.cos(a)*14,0),base=True,tex="straw")
    m.ball((0,.0,1.70),.145,"#dcc79a",(.96,.96,1.1),2,tex="cloth"); [m.cyl((s*.052,-.134,1.735),.020,.020,.012,"#2a2430",10,(90,0,0)) for s in(-1,1)]; [m.box((-.055+.0275*k,-.140+.004*abs(k-2),1.655-.014*(1-abs(k-2)/2)),(.007,.010,.028),"#5a3a28") for k in range(5)]; m.box((0,-.141,1.648),(.125,.008,.006),"#5a3a28"); m.cyl((0,-.13,1.70),.018,.003,.08,"#d8742a",7,(96,0,0),base=True)
    H="#7a5532"; m.loft([oval((0,.0,z),a,a*.96,16,tilt=(-7,4,0)) for z,a in((1.795,.27),(1.812,.275),(1.822,.165),(1.90,.140),(1.965,.105),(1.975,.05))],[shade(H,.85),H,H,H,shade(H,1.1)],tex="straw"); m.ring((0,.002,1.838),.160,.014,"#3a2a40",16,4,(-7,4,0)); [m.cyl((-.03+.03*k,.13,1.86),.010,.002,.18,st,4,(-28,-12+12*k,0),base=True,tex="straw") for k in range(3)]
@prop
def banner(m): m.box((0,0,1.3),(.07,.07,2.6),DWOOD); m.box((.3,0,2.4),(.65,.05,.05),DWOOD); m.poly([(.05,2.38),(.05,1.4),(.32,1.6),(.58,1.4),(.58,2.38)],.03,"#7a2a3a")
@prop
def throne(m): m.box((0,0,.4),(1.1,.9,.8),"#4a4450"); m.box((0,.4,1.3),(1.1,.2,2.2),"#3a3540",top=.7); [m.box((x,0,.95),(.16,.9,.3),"#5a5460") for x in(-.5,.5)]; m.ball((0,.28,2.0),.16,"#7fe0d8",(1,.6,1.2))
@prop
def millstone(m): m.cyl((0,0,0),.6,.6,.35,STONE,10,base=True); m.cyl((0,0,.36),.5,.5,.25,"#a5a199",10,base=True); m.box((.3,0,.7),(.08,.08,.3),DWOOD); m.cyl((0,0,.6),.12,.2,.25,WOOD,6,base=True)
@prop
def exchange_desk(m):
    """The Pegboard: a counter, and behind it a big board with notes hanging on strings, each on its own peg."""
    m.box((0,-.12,.45),(2,.62,.9),"#5a3f78"); m.box((0,-.12,.93),(2.1,.76,.08),"#c9a23a"); [m.box((x,-.44,.45),(.05,.03,.8),"#c9a23a") for x in (-.98,-.33,.33,.98)]
    [m.box((x,.28,1.0),(.09,.09,2.0),"#6b4a2b") for x in (-.96,.96)]; m.box((0,.28,1.55),(1.86,.06,.98),"#c89a68"); m.box((0,.28,2.07),(2.1,.14,.10),"#6b4a2b"); m.box((0,.28,1.05),(1.92,.10,.07),"#6b4a2b")
    P=["#f4ecd4","#f0c0a8","#c8dcc0","#f4e29a","#cfc4ea","#f4ecd4","#f0d0c0"]
    for r,(z,n,o) in enumerate(((1.88,5,0),(1.48,6,3))):
        m.box((0,.235,z),(1.84,.012,.012),"#e8dcc0")
        for i in range(n): x=-.78+1.56*i/(n-1); w=.20+.03*((i+r)%2); h=.24+.04*((i*3+r)%3); m.box((x,.228,z-h/2),(w,.012,h),P[(i+o)%7],(0,((i*37+r*11)%9)-4,0)); m.box((x,.205,z),(.035,.045,.09),"#c8443a" if (i+r)%3==0 else "#8a5a30"); [m.box((x,.219,z-.06-.045*k),(w*.66,.004,.012),"#5a4a6a") for k in range(3)]
    m.box((-.55,-.12,.985),(.42,.32,.03),"#f4ecd4",(0,0,8)); m.cyl((.05,-.10,.97),.05,.045,.09,"#2a2436",8,base=True); m.box((.07,-.10,1.11),(.012,.012,.20),"#e8dcc0",(0,18,0)); m.lathe([(.0,.0),(.12,.0),(.13,.05),(.10,.09),(.0,.12)],["#e0b04a"]*4,10,pos=(.55,-.12,.97),tex="metal"); m.ball((.55,-.12,1.10),.022,"#6b4a2b")
@prop
def cobweb(m): [m.box((0,0,.6),(1.2,.02,.03),"#d8d8d8",(0,a,0)) for a in(0,45,90,135)]; m.ring((0,0,.6),.4,.015,"#d8d8d8",8,3,(90,0,0)); m.ring((0,0,.6),.2,.015,"#d8d8d8",8,3,(90,0,0))

# --- timber yard and house
PW=dict(normal="#b98d58",oak="#c99a5a",willow="#a9a266",maple="#c4703f",yew="#8f4f33",elder="#6f93ab",kingswood="#8a3f2c")
@prop
def sawmill(m):
    m.box((0,0,.42),(1.9,.8,.1),WOOD); [m.box((x,y,.2),(.12,.12,.4),DWOOD) for x in(-.8,.8) for y in(-.3,.3)]; m.cyl((.15,0,.55),.36,.36,.03,"#c3c8cc",14,(90,0,0)); m.cyl((.15,0,.55),.07,.07,.06,IRON,6,(90,0,0)); m.cyl((-.5,0,.6),.16,.16,.9,"#8a5f35",7,(0,90,0)); m.cyl((-.955,0,.6),.13,.13,.02,"#d9b780",7,(0,90,0)); m.box((.65,.12,.5),(.7,.3,.06),PW["normal"]); m.box((.68,.1,.56),(.7,.3,.06),PW["oak"])
@prop
def lumber_pile(m):
    for r in range(3):
        for i in range(4-r): m.cyl((0,-.45+i*.3+r*.15,.15+r*.25),.145,.145,1.7,shade("#8a5f35",.9+.08*((i+r)%3)),7,(0,90,0)); m.cyl((.855,-.45+i*.3+r*.15,.15+r*.25),.115,.115,.02,"#d9b780",7,(0,90,0))
@prop
def plank_pile(m): [m.box((0,-.3+.3*(i%3),.05+.1*(i//3)),(1.6,.26,.08),list(PW.values())[(i//3)%4],(0,0,2*(i%2))) for i in range(12)]
@prop
def house_board(m):
    for i,(z,a) in enumerate(((.45,6),(1.0,-7),(1.55,4))): m.box((0,-.4,z),(1.05,.06,.26),shade("#93693c",.9+.1*i),(0,a,0))
    m.box((0,-.45,1.1),(.42,.03,.3),"#e9dcb8"); m.box((0,-.47,1.15),(.3,.02,.04),"#7f2a1f"); m.box((0,-.47,1.05),(.3,.02,.04),"#7f2a1f")
@prop
def house_plans(m):
    """A drawing board on legs, by the front door, with a big blue sheet pinned to it and a pencil on a string."""
    for x in(-.34,.34): m.box((x,.02,0),(.06,.06,1.12),WOOD,(8,0,0))
    m.box((0,.10,0),(.06,.06,.98),DWOOD,(-20,0,0)); m.box((0,-.05,.62),(.94,.05,.70),"#a07a4a",(12,0,0)); m.box((0,-.078,.625),(.82,.012,.58),"#3f6f9a",(12,0,0))
    L="#dfeaf2"
    for x,z,w,h in((-.18,.70,.30,.012),(-.18,.50,.30,.012),(-.33,.60,.012,.21),(-.03,.60,.012,.21),(-.18,.62,.16,.010),(.20,.72,.26,.012),(.20,.66,.22,.012),(.20,.60,.25,.012),(.20,.54,.16,.012)): m.box((x,-.088-.21*(z-.62),z),(w,.008,h),L,(12,0,0))
    [m.ball((x,-.095-.21*(z-.62),z),.018,"#d85a4a",sub=1) for x,z in((-.37,.88),(.37,.88),(-.37,.38),(.37,.38))]
    m.box((0,-.10,.27),(.94,.08,.03),WOOD); m.cyl((.22,-.12,.285),.012,.012,.18,"#e0b040",6,(0,90,20),base=True)
# What a tree keeps from everybody who has looked after it. Each stands at the middle of its own file, and Grow puts it where the trunk leaves room.
from math import cos, sin, pi
@prop
def tr_care_prop(m):
    """A forked pole to lean on. The fork is at the middle, up in the air, and the foot is off to the right."""
    m.box((.33,0,.45),(.085,.085,1.08),WOOD,(0,-36,0)); m.box((-.01,.075,.96),(.055,.055,.24),DWOOD,(26,-28,0)); m.box((-.01,-.075,.96),(.055,.055,.24),DWOOD,(-26,-28,0))
    m.cyl((.66,0,0),.13,.10,.06,DWOOD,7,base=True); [m.ring((.03+k*.02,0,.86-k*.03),.062,.016,"#e6dcc0",8) for k in range(3)]
@prop
def tr_care_can(m):
    """A small watering can, left where it'll be wanted again."""
    c="#5f8f9a"; d=shade(c,.75); m.cyl((0,0,0),.15,.135,.25,c,10,base=True); m.ring((0,0,.02),.15,.014,d,10); m.ring((0,0,.24),.137,.014,d,10)
    m.cyl((0,0,.245),.115,.115,.012,"#2f5f7a",10,base=True); m.box((.22,0,.20),(.27,.045,.045),c,(0,-34,0)); m.cyl((.345,0,.275),.03,.062,.05,d,8,(0,56,0),base=True)
    [m.box((x,0,.33+z),(.10,.03,.028),d,(0,r,0)) for x,z,r in((-.085,-.02,-42),(0,.018,0),(.085,-.02,42))]; m.box((-.165,0,.16),(.028,.03,.16),d)
@prop
def tr_care_scarf(m):
    """Somebody knitted it for a person, and then thought again. It goes round a trunk one across, and Grow makes it fit."""
    a,b="#b8433a","#efe3cb"
    for i in range(14):
        t=i/14*2*pi; m.box((cos(t)*.5,sin(t)*.5,.62+.018*sin(3*t)),(.245,.10,.16),a if i%2 else b,(0,0,t*180/pi+90))
@prop
def tr_care_ends(m):
    """The two ends of it, hanging down in front."""
    a,b="#b8433a","#efe3cb"; m.box((0,-.02,.0),(.17,.09,.14),a)
    for x,l,k in((-.075,.36,0),(.075,.27,1)):
        for j in range(3): m.box((x*(1+.25*j),-.035,-.08-j*l/3),(.12,.045,l/3+.006),(b,a)[(j+k)%2],(4,0,0))
        [m.box((x*1.5+q,-.035,-.08-l*.67-l/6-.03),(.016,.016,.07),(b,a)[k]) for q in(-.04,0,.04)]
@prop
def tr_care_stool(m):
    """A stool for whoever keeps it company, and the book that they never get to the end of."""
    m.cyl((0,0,.29),.20,.20,.05,WOOD,10,base=True); m.cyl((0,0,.335),.155,.155,.02,"#c98f2c",10,base=True)
    for i in range(3): t=i/3*2*pi+.4; m.box((cos(t)*.13,sin(t)*.13,.145),(.05,.05,.31),DWOOD,(sin(t)*-12,cos(t)*12,0))
    m.box((-.02,.01,.375),(.19,.14,.035),"#4a5f8a",(0,0,24)); m.box((-.02,.01,.376),(.175,.145,.022),"#efe3cb",(0,0,24))
@prop
def tr_care_sign(m):
    """NO CATERPILLARS. They can't read, but it's as well to have said so."""
    m.box((0,.03,.26),(.055,.05,.52),DWOOD); m.box((0,-.005,.47),(.40,.035,.26),"#e0cda0",(0,3,0)); m.box((0,0,.47),(.43,.028,.29),WOOD,(0,3,0))
    [m.ball((-.115+i*.055,-.032,.455+.022*(i%2)),.032,"#6f9a3f" if i else "#4f7a2f",sub=1) for i in range(5)]; m.box((0,-.045,.47),(.36,.012,.028),"#b8332a",(0,-30,0))
@prop
def tr_want(m):
    """What a tree says when it wants something."""
    m.box((0,0,.20),(.50,.10,.28),"#efe3cb"); m.box((0,0,.20),(.42,.10,.36),"#efe3cb"); m.box((-.10,0,.02),(.11,.09,.11),"#efe3cb",(0,45,0)); m.box((0,0,.20),(.54,.07,.32),"#8a6248"); m.box((0,0,.20),(.46,.07,.40),"#8a6248"); m.box((-.10,0,.015),(.14,.07,.14),"#8a6248",(0,45,0))
    [m.ball((x,y,.20),.042,"#5a3a2a",(1,.5,1),1) for x in(-.13,0,.13) for y in(-.05,.05)]
def f_chair(m,c,arm=0,cush=None,h=.7):
    m.box((0,0,.38),(.56,.52,.09),c); [m.box((x,y,.17),(.08,.08,.34),shade(c,.75)) for x in(-.22,.22) for y in(-.19,.19)]; m.box((0,.22,.42+h/2),(.56,.08,h),c)
    if arm: [m.box((x,0,.6),(.09,.52,.08),shade(c,.85)) for x in(-.27,.27)]; [m.box((x,-.2,.5),(.07,.07,.2),shade(c,.75)) for x in(-.27,.27)]
    if cush: m.box((0,-.02,.46),(.44,.42,.09),cush); m.box((0,.17,.74),(.42,.06,.42),cush)
@prop
def f_chair_1(m): f_chair(m,PW["normal"])
@prop
def f_chair_2(m): f_chair(m,PW["oak"],1,"#8a3a30")
@prop
def f_chair_3(m): f_chair(m,PW["maple"],1,"#2f6a4a",.85); [m.box((x,0,.04),(.07,.95,.07),shade(PW["maple"],.7)) for x in(-.22,.22)]
@prop
def f_chair_4(m): f_chair(m,PW["elder"],1,"#5a2a8a",1.25); [m.ball((x,.22,1.72),.08,"#f2cf3d") for x in(-.24,.24)]; m.ball((0,.2,1.75),.12,"#7fe0d8",mat="glow"); m.box((0,.17,1.35),(.3,.04,.1),"#f2cf3d")
def f_fire(m,c,trim):
    m.box((-.4,.12,.55),(.18,.6,1.1),c); m.box((.4,.12,.55),(.18,.6,1.1),c); m.box((0,.36,.7),(.8,.12,1.4),shade(c,.7)); m.box((0,.08,1.17),(1.04,.72,.14),trim); m.box((0,.2,1.75),(.62,.42,1.1),shade(c,.92),top=.85); m.box((0,.05,.04),(.96,.7,.08),shade(c,.6))
    [m.cyl((0,.08,.14),.06,.06,.5,DWOOD,5,(90,0,a)) for a in(30,100,160)]; m.flame((0,.08,.12),.18,.62); m.flame((.11,.04,.12),.09,.36,2)
@prop
def f_fireplace_1(m): f_fire(m,STONE,DSTONE)
@prop
def f_fireplace_2(m): f_fire(m,"#9a4a38","#d5d0c4"); [m.cyl((x,0,1.24),.05,.05,.2,"#f2cf3d",6,base=True) for x in(-.38,.38)]
def f_shelf(m,c,top=0):
    m.box((0,.18,.9),(.94,.06,1.8),shade(c,.7)); [m.box((x,.0,.9),(.07,.4,1.8),c) for x in(-.44,.44)]
    for k in range(4):
        m.box((0,0,.06+k*.56),(.9,.4,.06),c)
        if k<3: [m.box((-.35+b*.116,.02,.27+k*.56+.02*(b%3)),(.085,.26,.34+.04*(b%3)),["#8a2f2f","#2f5a8a","#3f7a3a","#a8843a","#5a3a7a"][(b*3+k)%5]) for b in range(7)]
    if top: m.box((0,0,1.86),(1.04,.48,.1),shade(c,1.1)); m.ball((0,0,1.98),.09,"#f2cf3d")
@prop
def f_bookcase_1(m): f_shelf(m,PW["normal"])
@prop
def f_bookcase_2(m): f_shelf(m,PW["willow"])
@prop
def f_bookcase_3(m): f_shelf(m,PW["yew"],1)
def f_trophy(m,c,fur,spots=0):
    m.box((0,.36,.55),(.7,.1,1.1),shade(c,.7)); m.poly([(0,.9),(.36,1.15),(.36,1.75),(0,1.95),(-.36,1.75),(-.36,1.15)],.08,c,pos=(0,.34,0)); m.ball((0,.12,1.45),.2,fur,(1,1.1,1)); m.ball((0,-.1,1.38),.1,shade(fur,1.2)); m.ball((0,-.2,1.4),.035,"#15110f"); [m.cyl((x,.12,1.6),.06,0,.17,fur,4,base=True) for x in(-.13,.13)]; [m.ball((x,-.05,1.5),.03,"#15110f") for x in(-.09,.09)]
    if spots==1: m.box((0,-.02,1.56),(.07,.24,.1),"#efeadb")
    if spots==2: [m.ball((x,.0,z),.035,"#5a5046") for x,z in((-.14,1.53),(.15,1.42),(.05,1.62),(-.1,1.35))]
@prop
def f_trophy_1(m): f_trophy(m,PW["willow"],"#a8703f")
@prop
def f_trophy_2(m): f_trophy(m,PW["maple"],"#6f6f74",1)
@prop
def f_trophy_3(m): f_trophy(m,PW["yew"],"#d8d2c4",2)
@prop
def f_stove_1(m): m.box((0,0,.25),(.95,.9,.5),STONE); m.box((0,0,.52),(.6,.55,.06),"#2a2020"); m.flame((0,0,.5),.19,.52); m.flame((.12,-.05,.5),.09,.3,2); [m.box((x,0,.8),(.05,.05,.7),IRON) for x in(-.4,.4)]; m.box((0,0,1.13),(.86,.05,.05),IRON); m.cyl((0,0,.85),.15,.18,.2,IRON,8,base=True)
@prop
def f_stove_2(m): m.box((0,.05,.35),(.98,.85,.7),"#b5673f"); m.ball((0,.08,.72),.5,"#a8582f",(1,.9,.85),1); m.box((0,-.38,.62),(.4,.12,.4),"#241a16"); m.box((0,-.4,.5),(.3,.1,.16),"#ff7a1e"); m.cyl((.2,.25,1.0),.1,.1,.6,"#8a4a2a",6,base=True)
@prop
def f_stove_3(m): P["range"](m); m.box((0,-.42,.88),(.8,.05,.06),"#c3c8cc"); m.box((0,-.43,.66),(.5,.04,.05),"#f2cf3d")
@prop
def f_sink_1(m): m.box((0,.1,.3),(.7,.5,.6),PW["normal"]); m.box((0,.05,.6),(.6,.42,.06),"#4f86c9"); m.cyl((0,.32,0),.07,.06,1.2,IRON,6,base=True); m.box((0,.12,1.05),(.06,.4,.06),IRON); m.box((.16,.36,1.2),(.36,.05,.05),IRON,(0,-25,0))
@prop
def f_sink_2(m): m.box((0,.1,.4),(.94,.66,.8),STONE); m.box((0,.05,.82),(.98,.72,.08),"#d5d0c4"); m.box((0,.02,.85),(.62,.42,.05),"#4f86c9"); m.cyl((0,.34,.84),.04,.04,.4,"#c3c8cc",6,base=True); m.box((0,.2,1.24),(.06,.32,.06),"#c3c8cc")
def f_larder(m,c,more):
    m.box((0,.18,.95),(.94,.06,1.9),shade(c,.65)); [m.box((x,0,.95),(.07,.5,1.9),c) for x in(-.44,.44)]; [m.box((0,0,.05+k*.6),(.9,.5,.06),c) for k in range(4)]
    m.ball((-.2,0,.25),.16,"#b59c69"); m.ball((.18,0,.23),.14,"#a68d5b"); [m.cyl((x,0,.68),.09,.08,.24,"#a8623a",7,base=True) for x in(-.25,.05)]; m.ball((.27,0,.78),.1,"#efe2cc"); m.cyl((-.2,0,1.28),.12,.12,.12,"#e8c95a",8,base=True); m.box((.18,0,1.36),(.26,.18,.14),"#c98d48")
    if more: [m.ball((-.25+i*.17,-.1,1.92),.1,["#6fae4b","#d7b36a","#cf3040","#b08a50"][i]) for i in range(4)]; m.box((0,0,1.88),(1.0,.54,.06),shade(c,1.1))
@prop
def f_larder_1(m): f_larder(m,PW["normal"],0)
@prop
def f_larder_2(m): f_larder(m,PW["oak"],1)
def f_bed(m,c,cl,post):
    m.box((0,0,.28),(.94,1.86,.24),c); m.box((0,-.12,.46),(.86,1.5,.16),cl); m.box((0,.68,.5),(.7,.36,.16),"#efeadb"); m.box((0,.92,.62),(.94,.08,.9),shade(c,.85)); m.box((0,-.92,.42),(.94,.08,.5),shade(c,.85))
    if post: [m.box((x,y,1.0),(.08,.08,2.0),shade(c,.8)) for x in(-.44,.44) for y in(-.9,.9)]; m.box((0,0,2.0),(1.0,1.94,.08),shade(cl,.8)); [m.box((0,y,1.86),(.96,.04,.2),cl) for y in(-.94,.94)]
@prop
def f_bed_1(m): f_bed(m,PW["normal"],"#7a8a5a",0)
@prop
def f_bed_2(m): f_bed(m,PW["oak"],"#3a5a8a",0)
@prop
def f_bed_3(m): f_bed(m,PW["yew"],"#8a2a3a",1)
@prop
def f_wardrobe_1(m): c=PW["oak"]; m.box((0,.05,.95),(.94,.6,1.9),c); m.box((0,.05,1.93),(1.02,.68,.08),shade(c,.8)); [m.box((x,-.26,.95),(.42,.03,1.65),shade(c,1.12)) for x in(-.225,.225)]; [m.ball((x,-.3,.95),.035,"#f2cf3d") for x in(-.05,.05)]
@prop
def f_strongbox_1(m): P["bank_chest"](m); m.box((0,0,.03),(.96,.66,.06),IRON); [m.box((x,0,.3),(.06,.63,.55),"#c3c8cc") for x in(-.4,.4)]
def f_tools(m,c,more):
    m.box((0,.34,.95),(.96,.07,1.7),c); m.box((0,.2,.2),(.96,.4,.07),shade(c,.85)); m.box((0,.2,1.72),(.96,.3,.06),shade(c,.85)); m.box((-.3,.27,1.1),(.05,.05,.6),DWOOD); m.box((-.3,.27,1.42),(.22,.09,.1),IRON); m.poly([(-.05,.7),(.32,.7),(.32,.95),(-.05,.85)],.03,"#c3c8cc",pos=(0,.27,0)); m.box((.34,.27,1.25),(.05,.05,.7),DWOOD); m.box((.3,.27,1.5),(.2,.05,.14),"#8d8986"); m.box((-.2,.2,.32),(.32,.24,.18),"#8a3b2e")
    if more: m.ring((.02,.27,1.45),.13,.03,"#c8b484",9,4,(90,0,0)); m.box((.25,.2,.34),(.3,.26,.2),"#5a6a7a"); m.cyl((-.05,.2,1.75),.08,.08,.2,"#a8623a",7,base=True)
@prop
def f_tools_1(m): f_tools(m,PW["willow"],0)
@prop
def f_tools_2(m): f_tools(m,PW["maple"],1)
@prop
def f_anvil_1(m): P["anvil"](m)
@prop
def f_wheel_1(m): P["spinning_wheel"](m)
def f_portal(m,c,glow,big):
    m.box((0,0,.06),(.98,.98,.12),STONE); h=1.9+.3*big; [m.box((x,0,h/2),(.16,.3,h),c) for x in(-.4,.4)]; m.box((0,0,h),(.98,.34,.16),c); m.box((0,0,h/2+.04),(.62,.05,h-.2),glow,mat="glow"); [m.ball((x,0,h+.18),.09,"#f2cf3d" if big else "#c3c8cc") for x in(-.4,.4)]
    if big: m.ball((0,0,h+.25),.16,"#ffffff",mat="glow")
@prop
def f_portal_1(m): f_portal(m,PW["maple"],"#ffffff",0)
@prop
def f_portal_2(m): f_portal(m,PW["elder"],"#ffffff",1)
@prop
def f_globe_1(m): m.cyl((0,0,0),.26,.2,.1,DWOOD,8,base=True); m.cyl((0,0,.1),.05,.05,.5,DWOOD,6,base=True); m.ball((0,0,.95),.34,"#3b6ea5",(1,1,1),2); [m.ball((x,y,z),r,"#5c7f32",(1,1,.8)) for x,y,z,r in((-.12,-.24,1.05,.13),(.2,-.18,.9,.11),(.05,-.28,.8,.08),(-.24,.1,.95,.13),(.12,.25,1.1,.12))]; m.ring((0,0,.95),.4,.03,"#f2cf3d",14,4,(70,0,0))
@prop
def f_clock_1(m):
    """A long-case clock, taller than anybody, with the moon on its forehead."""
    c=PW["elder"]; d=shade(c,.72); g="#f2cf3d"; m.box((0,0,.10),(.56,.40,.20),d); m.box((0,0,.74),(.40,.30,1.10),c); m.box((0,0,1.29),(.52,.38,.06),d); m.box((0,0,1.55),(.48,.34,.48),c); m.box((0,0,1.81),(.56,.42,.06),d)
    m.poly([(-.24,1.84),(.24,1.84),(.16,1.98),(0,2.04),(-.16,1.98)],.30,c); m.ball((0,-.03,2.09),.05,g,sub=1); m.box((0,-.152,.74),(.24,.014,.86),"#20182c"); [m.box((x,-.16,.74),(.028,.02,.92),d) for x in(-.13,.13)]; [m.box((0,-.16,z),(.29,.02,.03),d) for z in(.29,1.19)]
    m.box((0,-.168,.82),(.016,.012,.56),g); m.cyl((0,-.166,.52),.075,.075,.02,g,12,(90,0,0),lit=True); m.cyl((0,-.166,1.55),.185,.185,.02,"#efe3cb",16,(90,0,0),lit=True); m.ring((0,-.182,1.55),.19,.018,g,16,4,(90,0,0))
    [m.box((sin(i*pi/6)*.15,-.192,1.55+cos(i*pi/6)*.15),(.012,.008,.03),"#3a2a3a",(0,i*30,0)) for i in range(12)]; m.box((.032,-.198,1.59),(.016,.008,.10),"#3a2a3a",(0,38,0)); m.box((-.045,-.198,1.575),(.013,.008,.13),"#3a2a3a",(0,-60,0)); m.ball((0,-.198,1.55),.016,g,sub=1)
@prop
def f_gramophone_1(m):
    """The horn is a foxglove. It was one, once."""
    c=PW["kingswood"]; d=shade(c,.7); g="#f2cf3d"; [m.box((x,y,.30),(.06,.06,.60),d) for x in(-.24,.24) for y in(-.18,.18)]; m.box((0,0,.61),(.62,.50,.05),c); m.box((0,0,.74),(.46,.40,.20),d); m.box((0,0,.85),(.50,.44,.03),c)
    m.cyl((-.02,-.03,.865),.17,.17,.02,"#241c2c",16,base=True); m.cyl((-.02,-.03,.885),.055,.055,.006,"#b8433a",10,base=True); m.cyl((.29,0,.74),.016,.016,.10,g,6,(0,90,0)); m.cyl((.345,0,.70),.016,.016,.09,g,6); m.ball((.345,0,.655),.025,d,sub=1)
    m.cyl((.14,.13,.86),.03,.024,.26,g,8,base=True); m.box((.07,.05,1.02),(.022,.20,.022),g,(18,0,38))
    p=[(.14,.13,1.12,.035),(.13,.10,1.22,.05),(.09,.04,1.32,.085),(.03,-.05,1.40,.14),(-.05,-.17,1.45,.23),(-.10,-.24,1.47,.29)]
    for i in range(len(p)-1):
        x,y,z,r=p[i]; X,Y,Z,Q=p[i+1]; L=((X-x)**2+(Y-y)**2+(Z-z)**2)**.5; import mathutils
        e=mathutils.Vector((X-x,Y-y,Z-z)).to_track_quat("Z","Y").to_euler(); m.cyl(((x+X)/2,(y+Y)/2,(z+Z)/2),r,Q,L*1.08,"#8f6ac0" if i>1 else "#6f4fa0",12,tuple(math.degrees(a) for a in e))
    v=mathutils.Vector((-.05,-.07,.02)).normalized(); e=tuple(math.degrees(a) for a in v.to_track_quat("Z","Y").to_euler()); o=mathutils.Vector(p[-1][:3])
    for s,R,h in((.012,.285,"#6a4590"),(.018,.225,"#4a2f68"),(.024,.160,"#2e1c44"),(.030,.090,"#150d20")): m.cyl(tuple(o+v*s),R,R,.012,h,14,e)
    m.ring(tuple(o+v*.012),.292,.018,"#c9a8e0",14,4,e)
@prop
def f_telescope_1(m):
    """Brass, on three legs, and pointed at whatever is the least of your business."""
    c=PW["elder"]; b="#c9a23a"; g="#f2cf3d"
    for i in range(3): t=i/3*2*pi+pi/2; m.box((cos(t)*.21,sin(t)*.21,.50),(.055,.055,1.08),c,(-sin(t)*-22,cos(t)*-22,0)); m.ball((cos(t)*.41,sin(t)*.41,.03),.04,b,sub=1)
    m.cyl((0,0,.98),.085,.07,.10,b,10,base=True); m.ball((0,0,1.12),.07,g,sub=2); a=28; r=math.radians(a); ax=lambda s:(0,-cos(r)*s,1.20+sin(r)*s); q=(90-a,0,0)
    m.cyl(ax(.30),.115,.115,.52,b,14,q); m.cyl(ax(-.12),.085,.085,.36,shade(b,.86),14,q); m.cyl(ax(-.36),.060,.060,.18,b,12,q); m.cyl(ax(-.47),.075,.055,.05,"#2a2030",12,q)
    for s,R in((.55,.128),(.06,.122),(-.29,.092)): m.cyl(ax(s),R,R,.035,g,14,q)
    m.cyl(ax(.572),.108,.108,.012,"#7fc0d8",14,q); m.cyl((.10,.02,1.24),.012,.012,.10,g,6,(0,90,0)); m.ball((.16,.02,1.24),.028,DWOOD,sub=1)
def f_altar(m,c,cloth,gold):
    m.box((0,0,.42),(1.6,.66,.84),c); m.box((0,0,.88),(1.8,.82,.1),shade(c,1.15)); m.box((0,0,.94),(.6,.84,.03),cloth); m.box((0,-.42,.75),(.6,.02,.4),cloth); g="#f2cf3d" if gold else "#c3c8cc"; [m.cyl((x,0,.93),.05,.05,.35,"#f3efd9",6,base=True) for x in(-.6,.6)]; [m.ball((x,0,1.36),.06,"#ffc83a",(1,1,1.6)) for x in(-.6,.6)]; m.box((0,.2,1.3),(.1,.08,.75),g); m.box((0,.2,1.42),(.4,.08,.1),g)
    if gold: [m.box((x,-.34,.42),(.08,.05,.84),g) for x in(-.75,.75)]; m.box((0,-.41,.84),(1.8,.05,.06),g); m.ring((0,.2,1.45),.24,.03,g,10,4,(90,0,0))
@prop
def f_altar_1(m): f_altar(m,PW["oak"],"#2f5a8a",0)
@prop
def f_altar_2(m): f_altar(m,"#c9c4b8","#8a2a3a",0)
@prop
def f_altar_3(m): f_altar(m,"#d5d0c4","#5a2a8a",1)
def f_lamp(m,c,col): m.cyl((0,0,0),.28,.2,.1,c,8,base=True); m.cyl((0,0,.1),.05,.05,1.0,c,6,base=True); m.lathe([(.08,1.05),(.26,1.2),(.24,1.3),(.18,1.26)],c,8); m.ball((0,0,1.4),.14,col,(1,1,1.5),mat="glow" if col=="#ffffff" else "vc"); [m.ball((.06*math.sin(k*2),.0,1.65+k*.16),.07-.012*k,"#d8d4dc") for k in range(3)]
@prop
def f_lamp_1(m): f_lamp(m,"#8d9298","#ffb03a")
@prop
def f_lamp_2(m): f_lamp(m,"#f2cf3d","#ffb03a"); [m.ball((math.cos(a)*.26,math.sin(a)*.26,1.22),.05,"#d0233a") for a in(0,2.1,4.2)]
@prop
def f_garden_1(m):
    m.box((0,0,.1),(1.8,1.8,.2),"#5a3d24"); [m.box((x*.92,0,.13),(.1,1.94,.26),PW["normal"]) for x in(-1,1)]; [m.box((0,y*.92,.13),(1.94,.1,.26),PW["normal"]) for y in(-1,1)]
    for i in range(16): x,y=(i%4-1.5)*.42,(i//4-1.5)*.42; m.box((x,y,.32),(.04,.04,.3),"#4d8a33"); m.ball((x,y,.5),.11,["#e0d040","#e8e8f0","#d05070","#7a6ae0"][(i*5+i//4)%4],(1,1,.7),1)
@prop
def f_garden_2(m):
    m.cyl((0,0,0),.95,.95,.1,"#5c7f32",12,base=True); m.cyl((0,0,.09),.74,.74,.04,"#4f86c9",12,base=True)
    for i in range(11): a=i*.571; m.ball((math.cos(a)*.82,math.sin(a)*.82,.12),.15,shade(STONE,.85+.06*(i%4)),(1,1,.8),1,.1)
    [m.cyl((x,y,.14),.13,.13,.02,"#5f9a3f",7) for x,y in((.25,.2),(-.3,-.1),(.1,-.35))]; m.ball((.25,.2,.2),.07,"#f0a8c8"); [m.cyl((-.5+.07*k,.4-.05*k,.1),.02,.015,.8+.1*k,"#6d8a45",4,base=True) for k in range(3)]
@prop
def f_garden_3(m): m.lathe([(.96,0),(.96,.42),(.8,.42),(.8,.2)],["#c9c4b8","#ece8dc","#8c8880"],12); m.cyl((0,0,.3),.82,.82,.02,"#4f86c9",12); m.cyl((0,0,.2),.2,.14,.8,"#ece8dc",8,base=True); m.lathe([(.12,.95),(.46,1.12),(.48,1.2),(.38,1.18)],"#ece8dc",10); m.cyl((0,0,1.19),.4,.4,.02,"#6fa6e0",10); m.cyl((0,0,1.18),.04,.03,.4,"#bfe0ff",6,base=True); m.ball((0,0,1.62),.11,"#d8efff"); [m.ball((math.cos(a)*.88,math.sin(a)*.88,.48),.08,"#c3c8cc") for a in(.8,2.37,3.94,5.5)]
# --- hunter
def snare(m,st):
    m.box((-.3,0,.3),(.06,.06,.6),WOOD); m.box((-.3,0,.04),(.2,.2,.08),DWOOD)
    if st==2: m.box((.0,.0,.05),(.62,.05,.05),WOOD,(0,4,25)); m.ring((.25,.12,.03),.16,.02,"#cbbf98",9,4); return
    m.box((-.02,0,.6),(.6,.05,.05),WOOD); m.box((.24,0,.5),(.02,.02,.2),"#cbbf98"); m.ring((.24,0,.26),.17,.02,"#cbbf98",10,4,(90,0,0))
    if st==1: m.ball((.24,0,.24),.13,"#b8432f",(1,1.2,.9)); m.ball((.24,-.13,.33),.08,"#b8432f"); m.cyl((.24,-.2,.32),.025,0,.07,"#e8a030",4,(90,0,0)); m.box((.24,.17,.22),(.06,.16,.03),"#7a2f22")
@prop
def trap_snare(m): snare(m,0)
@prop
def trap_snare_full(m): snare(m,1)
@prop
def trap_snare_down(m): snare(m,2)
def boxt(m,st):
    c="#8a6038"; m.box((0,0,.2),(.8,.52,.36),c); [m.box((x,0,.2),(.06,.56,.4),shade(c,.7)) for x in(-.37,0,.37)]
    if st==0: m.box((.42,0,.52),(.05,.5,.34),shade(c,1.15),(0,25,0)); m.box((.41,0,.18),(.02,.4,.28),"#1a120c"); m.box((.2,0,.44),(.05,.05,.12),"#c8b484")
    else: m.box((.42,0,.2),(.05,.5,.36),shade(c,1.15))
    if st==1: m.ring((0,0,.2),.62,.02,"#ffe05a",12,3,mat="glow"); [m.box((x,-.27,.24),(.05,.02,.05),"#ffe05a",mat="glow") for x in(-.2,-.1)]
    if st==2: m.box((.1,-.1,.42),(.6,.4,.05),shade(c,1.1),(12,0,20))
@prop
def trap_box(m): boxt(m,0)
@prop
def trap_box_full(m): boxt(m,1)
@prop
def trap_box_down(m): boxt(m,2)
def deadf(m,st):
    m.ball((-.05,.36,.28),.36,"#7b7a74",(1.2,.7,1),1,.1); m.ball((.38,.32,.16),.2,"#8c8880",(1,1,.9),1,.1); m.box((0,-.1,.02),(.9,.7,.04),"#5d5040")
    if st==0: m.cyl((.1,-.12,.13),.12,.12,.9,"#77583a",7,(0,90,18))
    elif st==1: m.cyl((0,-.05,.5),.14,.14,1.0,"#77583a",7,(0,68,0)); m.box((.22,-.08,.2),(.05,.05,.42),"#b98d58",(0,12,0)); m.ball((.05,-.2,.09),.06,"#b9483f")
    else: m.cyl((0,-.1,.22),.14,.14,1.0,"#77583a",7,(0,88,0)); m.ball((.12,-.22,.13),.16,"#a8703f",(1.7,1,.8)); m.cyl((.5,-.24,.12),.05,.02,.3,"#8a5a30",5,(0,80,0)); m.ring((0,-.1,.04),.6,.02,"#ffe05a",12,3,mat="glow")
@prop
def trap_log(m): deadf(m,0)
@prop
def trap_log_set(m): deadf(m,1)
@prop
def trap_log_full(m): deadf(m,2)
def nettree(m,st):
    bend=38 if st else 6; a=math.radians(bend); L=1.35; m.cyl((0,.15,0),.1,.08,.45,"#6b5a3a",6,base=True); tx,tz=math.sin(a)*L,math.cos(a)*L; m.cyl((0,.15-tx/2,.42+tz/2),.07,.045,L,"#7a6a44",5,(bend,0,0)); m.ball((0,.15-tx,.42+tz),.36,"#6f9a48",(1,1,.7),1,.12); m.ball((.2,.25-tx,.3+tz),.22,"#7faa52",(1,1,.7),1,.12)
    if st==1: m.cyl((0,-.62,.7),.015,.015,1.1,"#c8b484",4); [m.box((-.3+i*.15,-.5,.05),(.02,.66,.02),"#cbbf98") for i in range(5)]; [m.box((0,-.8+i*.15,.05),(.66,.02,.02),"#cbbf98") for i in range(5)]
    if st==2: m.cyl((0,-.62,.95),.015,.015,.6,"#c8b484",4); m.ball((0,-.62,.5),.26,"#cbbf98",(1,1,1.1),1); m.ball((0,-.76,.45),.16,"#5f8a4a",(1.2,1,.8)); m.ring((0,-.6,.05),.4,.02,"#ffe05a",12,3,mat="glow")
@prop
def trap_net(m): nettree(m,0)
@prop
def trap_net_set(m): nettree(m,1)
@prop
def trap_net_full(m): nettree(m,2)
# --- sailing. Boats point towards -Y, the way people face.
def hull(m,L,B,H,c,trim,pos=(0,0,0),rot=(0,0,0),n=8,gap=()):
    M=m.xf(pos,rot); S=[]
    for i in range(n+1):
        t=-1+2*i/n; w=B/2*((1-abs(t)**2.2)**.8 if t<0 else 1-.32*t**2); w=max(w,.03); z=H*(1+.35*abs(t)**2.5*(1.25 if t<0 else .8)); S.append((t*L/2,w,z))
    for i,((y0,w0,z0),(y1,w1,z1)) in enumerate(zip(S,S[1:])):
        for s in(-1,1):
            if (i,s) in gap: continue
            k=shade(c,.92+.08*(i%2)); q=lambda a,b,cc,dd,col: m._add([a,b,cc,dd],[(0,1,2,3)],col,"vc",M)
            q((s*w0*.55,y0,0),(s*w1*.55,y1,0),(s*w1*.9,y1,z1*.55),(s*w0*.9,y0,z0*.55),shade(k,.8)); q((s*w0*.9,y0,z0*.55),(s*w1*.9,y1,z1*.55),(s*w1,y1,z1),(s*w0,y0,z0),k)
            q((s*w0*1.05,y0,z0),(s*w1*1.05,y1,z1),(s*w1*1.05,y1,z1+.09),(s*w0*1.05,y0,z0+.09),trim); q((s*w0*.92,y0,z0+.09),(s*w1*.92,y1,z1+.09),(s*w1*1.05,y1,z1+.09),(s*w0*1.05,y0,z0+.09),trim)
        m._add([(-w0*.9,y0,H*.55),(w0*.9,y0,H*.55),(w1*.9,y1,H*.55),(-w1*.9,y1,H*.55)],[(0,1,2,3)],shade("#a07a4a",.92+.1*(i%2)),"vc",M); m._add([(-w0*.55,y0,0),(w0*.55,y0,0),(w1*.55,y1,0),(-w1*.55,y1,0)],[(0,1,2,3)],shade(c,.6),"vc",M)
    y,w,z=S[-1]; m._add([(-w*.55,y,0),(w*.55,y,0),(w,y,z),(-w,y,z)],[(0,1,2,3)],shade(c,.85),"vc",M)
def mast(m,y,h,w,z0,c=DWOOD,r=.07): 
    m.cyl((0,y,z0),r,r*.6,h,c,6,base=True); m.cyl((0,y-.06,z0+h*.92),.035,.035,w*1.1,c,5,(0,90,0)); m.cyl((0,y-.06,z0+h*.3),.035,.035,w*1.05,c,5,(0,90,0))
    for i in range(4):
        a,b=i/4,(i+1)/4; ya,yb=[y-.1-.28*math.sin(k*math.pi) for k in(a,b)]; za,zb=[z0+h*(.32+.58*k) for k in(a,b)]; m._add([(-w/2,ya,za),(w/2,ya,za),(w/2*.94,yb,zb),(-w/2*.94,yb,zb)],[(0,1,2,3)],shade("#ffffff",.96-.07*(i%2)),"sail")
def helm(m,y,z): m.box((0,y,z+.3),(.12,.1,.6),DWOOD); m.ring((0,y+.1,z+.68),.22,.03,WOOD,10,4,(90,0,0)); [m.box((0,y+.1,z+.68),(.6,.03,.035),WOOD,(0,a,0)) for a in(0,60,120)]
@prop
def boat_raft(m):
    for i in range(6): m.cyl((-.9+i*.36,0,.16),.17,.17,2.9+.16*(i%2),shade("#8a5f35",.9+.05*(i%3)),7,(90,0,0))
    [m.box((0,y,.34),(2.2,.16,.06),"#c8b484") for y in(-1.0,0,1.0)]; mast(m,-.35,2.3,1.5,.3); m.box((.55,1.2,.5),(.06,.9,.06),WOOD,(-14,0,0)); m.box((.6,-.9,.5),(.45,.45,.36),"#93693c")
@prop
def boat_skiff(m): hull(m,4.4,1.75,.62,"#8a5a34","#6a4526"); mast(m,-.45,2.9,1.9,.34); [m.box((0,y,.5),(1.4,.24,.06),WOOD) for y in(-1.25,.75)]; m.box((0,1.75,.72),(.07,.8,.07),WOOD,(-10,0,0)); m.box((.4,.2,.5),(.4,.4,.34),"#93693c")
@prop
def boat_cutter(m): hull(m,6.0,2.3,.85,"#7a4a2c","#c9a23a"); mast(m,-.9,3.8,2.5,.46,r=.09); m.cyl((0,-3.2,1.15),.05,.03,1.5,DWOOD,5,(78,0,0)); helm(m,1.75,.46); m.box((0,.35,.62),(1.0,.9,.32),"#6a4526"); [m.box((x*.6,1.0,.62),(.42,.42,.34),"#93693c") for x in(-1,1)]; m.box((0,2.75,1.3),(.24,.18,.3),"#ffd87a"); m.box((0,-.9,4.35),(.5,.03,.26),"#a83232")
@prop
def boat_brig(m): hull(m,7.6,2.9,1.1,"#4a3530","#f2cf3d",n=10); mast(m,-1.9,4.0,2.6,.6,r=.1); mast(m,.5,4.6,3.0,.6,r=.11); m.cyl((0,-4.2,1.5),.06,.03,1.9,DWOOD,5,(76,0,0)); m.box((0,3.0,1.05),(2.1,1.2,.95),"#5a4038"); m.box((0,3.0,1.55),(2.25,1.35,.08),"#f2cf3d"); [m.box((x*.6,3.62,1.1),(.36,.04,.4),"#ffd87a") for x in(-1,1)]; helm(m,1.95,.6); [m.box((x*.75,-.6,.82),(.5,.5,.42),"#93693c") for x in(-1,1)]; m.box((0,.5,5.3),(.7,.03,.34),"#2f5a8a"); m.ball((0,-3.7,1.45),.16,"#f2cf3d")
@prop
def boat_hook(m): m.cyl((0,0,0),.07,.06,1.3,WOOD,6,base=True); m.box((.35,0,1.25),(.95,.09,.09),WOOD,(0,-12,0)); m.box((.78,0,.95),(.02,.02,.7),"#c8b484"); m.ring((.78,0,.52),.1,.03,"#c3c8cc",7,4,(90,0,0),.7); m.cyl((-.02,0,.5),.12,.12,.2,DWOOD,8,(90,0,0))
def wreck(m,c,trim,L,B,flag,ice=0):
    hull(m,L,B,.9,c,trim,(0,0,-.35),(16,-24,0),gap=((3,1),(4,1),(6,-1))); m.cyl((-.3,-.3,.4),.1,.06,2.3,DWOOD,6,(12,-28,0),base=True); m.box((-1.0,-.75,1.9),(1.1,.05,.05),DWOOD,(0,20,20)); m._add([(-1.35,-.8,1.75),(-.55,-.75,2.05),(-.5,-.6,1.25),(-1.0,-.65,1.05)],[(0,1,2,3)],flag); [m.box((x,y,-.02),(.9,.2,.07),shade(c,1.1),(4,3,a)) for x,y,a in((1.4,.8,30),(-1.5,1.4,-50),(1.1,-1.6,80))]; m.lathe([(.18,-.2),(.24,0),(.18,.22)],WOOD,7,(1.6,-.3,.05),(70,0,40))
    if ice: [m.cyl((x,y,-.4),r,r*.3,h,"#cfe8f2",5,base=True) for x,y,r,h in((1.2,.4,.6,1.3),(-1.0,1.5,.7,.9),(.2,2.1,.4,1.6))]
@prop
def wreck_small(m): wreck(m,"#7a5a3a","#5a4028",3.6,1.7,"#b8a888")
@prop
def wreck_merchant(m): wreck(m,"#8a4a2a","#c9a23a",5.0,2.2,"#a83232")
@prop
def wreck_frozen(m): wreck(m,"#5a6a74","#c3c8cc",5.4,2.3,"#7fa8c8",1)
@prop
def wreck_royal(m): wreck(m,"#3a2f34","#f2cf3d",5.8,2.5,"#5a2a8a"); m.cyl((1.5,1.0,-.3),.3,0,.9,"#ff6a14",5,base=True)
@prop
def wreck_gone(m): [m.box((x,y,.05),(.8,.18,.06),"#6a5038",(3,4,a)) for x,y,a in((0,0,20),(.7,.6,-40),(-.6,.5,70))]
def buoy(m,c): m.cyl((0,0,-.1),.4,.4,.34,c,8,base=True); m.cyl((0,0,.24),.32,.06,1.0,"#efe6cf",6,base=True); m.box((0,0,.7),(.3,.3,.12),c); m.ball((0,0,1.35),.14,"#ffffff",mat="glow")
@prop
def buoy_red(m): buoy(m,"#c03028")
@prop
def buoy_start(m): buoy(m,"#2f7a3a"); m.cyl((0,0,1.4),.03,.03,1.3,DWOOD,4,base=True); [m.box((.12+.2*(i%4),0,2.55-.2*(i//4)),(.2,.03,.2),"#f0f0f0" if (i+i//4)%2 else "#1a1a1a") for i in range(12)]
@prop
def chart_new(m): m.lathe([(.12,0),(.15,.3),(.06,.42),(.06,.56)],"#5a9a7a",8,(0,0,.1),(38,12,0)); m.cyl((0,-.1,.3),.05,.05,.3,"#efe2c0",6,(38,12,0)); m.ring((0,0,.12),.5,.03,"#ffe05a",12,3,mat="glow"); m.ring((0,0,.12),.8,.02,"#ffe05a",14,3,mat="glow")
@prop
def chart_done(m): m.cyl((0,0,-.1),.22,.22,.2,"#2f5a8a",7,base=True); m.cyl((0,0,.1),.03,.03,1.0,DWOOD,4,base=True); m.poly([(0,.75),(.42,.9),(0,1.08)],.03,"#3a7ae0")
@prop
def port_board(m): [m.box((x,0,.8),(.1,.1,1.6),DWOOD) for x in(-.45,.45)]; m.box((0,0,1.15),(1.0,.08,.8),WOOD); m.poly([(-.6,1.6),(.6,1.6),(0,1.9)],.3,"#4a7a9a"); [m.box((x,-.06,z),(.24,.02,.28),c,(0,a,0)) for x,z,c,a in((-.28,1.3,"#efe6cf",5),(.05,1.25,"#e0d0a0",-6),(.32,1.32,"#efe6cf",4),(-.18,.95,"#d8c8a8",-4),(.2,.93,"#efe6cf",8))]
@prop
def mooring(m): m.cyl((0,0,-.1),.15,.13,.8,DWOOD,7,base=True); m.cyl((0,0,.7),.18,.18,.08,WOOD,7,base=True); [m.ring((0,0,.3+i*.07),.17,.035,"#c8b484",9,4) for i in range(3)]
@prop
def palm_bare(m):
    for i in range(6): m.cyl((.04*i*i*.35,0,i*.42),.15-.012*i,.13-.012*i,.46,shade("#8a6a45",.9+.08*(i%2)),6,(0,3*i,0),base=True)
    for i in range(8): a=i*45; r=math.radians(a); m.box((.45+math.cos(r)*.55,math.sin(r)*.55,2.62),(1.2,.3,.05),shade("#5f9a3a",.85+.05*(i%4)),(0,18+6*(i%2),a)); m.box((.45+math.cos(r)*1.15,math.sin(r)*1.15,2.35),(.5,.2,.04),shade("#5f9a3a",.8),(0,48,a))
@prop
def palm(m): palm_bare(m); [m.ball((.42+math.cos(a)*.18,math.sin(a)*.18,2.5),.12,"#6a4526") for a in(0,2.1,4.2)]
@prop
def snow_pine(m): tree(m,"#5b4028","#4a7a5a",1.4,1.0,"pine",.13); [m.cyl((0,0,1.15+k*.62),(1.0*(1-k*.2))*.72,.05,.5,"#eef6fa",7,base=True) for k in range(4)]
@prop
def iceberg(m): m.cyl((0,0,-.5),1.6,.7,2.2,"#cfe6f2",6,base=True); m.cyl((.9,.5,-.5),.9,.2,1.8,"#e4f2f9",5,base=True); m.cyl((-.8,-.6,-.5),.8,.3,1.2,"#b8d8ea",5,base=True)
@prop
def ice_shard(m): m.cyl((0,0,0),.25,0,1.1,"#cfe8f4",5,(6,4,0),base=True); m.cyl((.22,.1,0),.15,0,.7,"#e2f2fa",5,(-8,14,0),base=True); m.cyl((-.18,.12,0),.13,0,.55,"#b8dcee",5,(0,-16,0),base=True)
@prop
def sea_stack(m): m.cyl((0,0,-.4),1.1,.7,1.6,"#7b7a74",7,base=True); m.cyl((.1,0,1.1),.7,.45,1.1,"#8c8880",6,base=True); m.ball((.1,0,2.2),.45,"#5c7f32",(1,1,.4),1,.1); m.ball((.9,.6,0),.5,"#6a6862",(1,1,.8),1,.12)
@prop
def lava_pool(m): m.cyl((0,0,0),.95,.9,.1,"#2a2020",9,base=True); m.cyl((0,0,.09),.76,.76,.03,"#ff6a14",9,base=True); m.cyl((.15,.1,.12),.4,.4,.02,"#ffb02a",7,base=True)
@prop
def basalt(m): [m.cyl((x,y,0),.2,.2,h,shade("#4a4448",.9+.1*(i%3)),6,base=True) for i,(x,y,h) in enumerate(((0,0,1.5),(.32,.05,1.0),(-.3,.12,1.15),(.12,-.3,.7),(-.18,-.28,.5),(.05,.34,.9)))]
@prop
def lighthouse(m): m.lathe([(1.0,0),(.92,1.1),(.84,2.2),(.76,3.3),(.68,4.4)],["#efe6cf","#c03028","#efe6cf","#c03028"],10); m.cyl((0,0,4.4),.85,.85,.12,DSTONE,10,base=True); m.cyl((0,0,4.5),.45,.45,.8,"#ffe9a0",8,base=True); m.ball((0,0,4.9),.3,"#ffffff",mat="glow"); m.cyl((0,0,5.3),.62,0,.6,"#8a3b2e",10,base=True); m.box((0,-.95,.6),(.5,.14,1.2),DWOOD)
@prop
def crane(m): m.box((0,0,1.2),(.18,.18,2.4),DWOOD); m.box((0,-.7,2.4),(.14,2.0,.14),WOOD); m.box((0,-.5,1.9),(.08,1.1,.08),WOOD,(40,0,0)); m.box((0,-1.6,1.9),(.03,.03,1.0),"#c8b484"); m.box((0,-1.6,1.2),(.5,.5,.45),"#93693c")
@prop
def slipway(m): [m.box((x,0,.12),(.16,4.4,.2),DWOOD) for x in(-.5,.5)]; [m.box((0,y,.24),(1.5,.16,.12),WOOD) for y in(-1.6,-.5,.6,1.7)]; hull(m,3.6,1.5,.6,"#b98d58","#8a6038",(0,0,.3),gap=((2,1),(3,1),(4,-1),(5,-1)))

@prop
def stairs(m):
    for i in range(6): m.box((0,.42-i*.0-(5-i)*.155+.0,.2+i*.4),(.92,.17,.4+.0),WOOD if i%2 else shade(WOOD,1.1)); m.box((0,.42-(5-i)*.155,(.2+i*.4)/2-.1),(.86,.15,max(.02,i*.4)),DWOOD)
    for x in(-.47,.47): m.box((x,.02,1.55),(.05,1.16,.07),DWOOD,(66.5,0,0)); [m.box((x,-.33+k*.36,.72+k*.86),(.05,.05,.8),DWOOD) for k in range(3)]
@prop
def lamp_unlit(m): m.cyl((0,0,0),.07,.05,2.0,IRON,6,base=True); m.box((0,0,2.12),(.24,.24,.3),"#4a5058"); m.cyl((0,0,2.27),.24,0,.2,IRON,4,base=True)
def great_candle(m):
    W="#efe2bc"; m.cyl((0,0,0),2.0,1.9,.35,"#8f8a81",14,base=True); m.cyl((0,0,.35),1.65,1.55,.3,"#a39d92",14,base=True)
    m.lathe([(1.25,.65),(1.2,3.5),(1.22,7),(1.12,10.4),(1.2,11.2),(.95,11.5),(.5,11.2)],W,14)
    for i in range(9):
        a=i*.7+.2; h=1.4+((i*37)%50)/14; m.cyl((1.2*math.cos(a),1.2*math.sin(a),11.1-h),.13,.17,h,shade(W,1.03),6,base=True); m.ball((1.2*math.cos(a),1.2*math.sin(a),11.1-h),.2,W)
    m.cyl((0,0,11.2),.07,.05,.8,"#2f241c",5,base=True); m.ball((0,0,12.6),.42,"#ffb040",(1,1,2.1),mat="glow"); m.ball((0,0,12.4),.24,"#fff2b0",(1,1,2),mat="glow")
def gate_bar(m): [m.box((x,0,.55),(.12,.12,1.1),DWOOD) for x in(-1.9,1.9)]; m.box((0,0,.95),(3.8,.1,.13),"#d8d2c4"); [m.box((-1.5+i*.75,0,.95),(.3,.11,.14),"#a83a30") for i in range(5)]; m.box((0,-.08,.62),(.9,.04,.4),WOOD)
def tide_bell(m): [m.box((x,0,1.05),(.12,.12,2.1),DWOOD) for x in(-.4,.4)]; m.box((0,0,2.1),(1.1,.14,.13),DWOOD); m.lathe([(.03,2.0),(.12,1.95),(.17,1.7),(.27,1.5),(.25,1.47)],"#c9a23a",10); m.ball((0,0,1.5),.06,IRON)
def manhole(m): m.cyl((0,0,0),.48,.46,.07,"#6a6660",12,base=True); m.cyl((0,0,.07),.36,.36,.03,"#3a3c40",12,base=True); [m.box((-.18+i*.12,0,.105),(.05,.44,.02),"#55585c") for i in range(4)]
def stall_fruit(m): P["stall_market"](m)
def drawers(m): m.box((0,0,.75),(1.7,.5,1.5),DWOOD); [(m.box((-.6+.4*i,-.26,.25+.33*j),(.36,.04,.28),WOOD),m.ball((-.6+.4*i,-.3,.25+.33*j),.035,"#c9a23a")) for i in range(4) for j in range(4)]
def churn(m): m.lathe([(.26,0),(.30,.06),(.24,.5),(.19,.82),(.21,.86),(.14,.86)],WOOD,10); m.ring((0,0,.2),.275,.016,IRON,10,4); m.ring((0,0,.62),.225,.016,IRON,10,4); m.cyl((0,0,.8),.022,.022,.55,DWOOD,5,base=True); m.box((0,0,1.33),(.22,.04,.04),DWOOD)
def beet_plant(m):
    for x,y in ((-.24,-.2),(.22,-.05),(-.05,.26)):
        m.ball((x,y,.05),.12,"#d8cdb4",(1,1,.8))
        for i in range(5): a=i*1.26+x*9; m.box((x+.09*math.cos(a),y+.09*math.sin(a),.24),(.09,.02,.30),"#4f8a3a",(math.degrees(math.sin(a))*.4,-math.degrees(math.cos(a))*.4,math.degrees(a)))
def shut_door(m): m.box((0,.42,.08),(1.1,.5,.16),STONE); m.box((0,.46,1.0),(.86,.08,1.85),"#33334a"); [m.box((x,.44,1.05),(.12,.12,2.0),DWOOD) for x in(-.5,.5)]; m.box((0,.44,2.05),(1.14,.12,.14),DWOOD); m.ball((.28,.40,1.0),.05,"#c9a23a"); [m.box((0,.41,z),(.8,.03,.06),IRON) for z in(.5,1.5)]
def old_door(m,leaf="#3f6a5a"):
    m.box((0,0,.06),(1.3,.7,.12),STONE); [m.box((x,0,1.15),(.18,.24,2.2),DWOOD) for x in(-.56,.56)]; m.box((0,0,2.3),(1.42,.3,.2),DWOOD)
    m.box((0,.02,1.15),(.95,.09,2.05),leaf); [m.box((0,-.05,z),(.7,.03,.72),shade(leaf,.82)) for z in(.62,1.62)]; m.ball((.36,-.08,1.12),.055,"#d8b040"); m.ring((0,-.07,1.45),.1,.018,"#d8b040",8,4,(90,0,0))
def rune_door(m):
    m.box((0,0,.06),(1.3,.6,.12),STONE); [m.box((x,0,1.1),(.2,.3,2.1),STONE) for x in(-.56,.56)]; m.box((0,0,2.2),(1.4,.34,.24),STONE); m.box((0,0,1.1),(.94,.12,2.0),"#5a4a6a"); m.ball((0,-.12,1.5),.17,"#ffffff",(1,.5,1),mat="glow")
def rune_door_open(m):
    m.box((0,0,.06),(1.3,.6,.12),STONE); [m.box((x,0,1.1),(.2,.3,2.1),STONE) for x in(-.56,.56)]; m.box((0,0,2.2),(1.4,.34,.24),STONE); m.box((0,.06,1.1),(.94,.03,2.0),"#ffffff",mat="glow"); m.box((-.52,-.42,1.1),(.08,.84,1.95),"#5a4a6a")
def cupboard(m): m.box((0,0,1.0),(.95,.6,1.95),DWOOD); [m.box((x,-.31,1.05),(.42,.04,1.7),WOOD) for x in(-.22,.22)]; [m.ball((x,-.35,1.05),.035,"#c9a23a") for x in(-.05,.05)]; m.box((.2,-.345,1.5),(.22,.015,.28),"#f4ecd0"); m.box((0,0,2.0),(1.05,.7,.08),DWOOD)
def beehive(m): m.box((0,0,.16),(.7,.6,.05),DWOOD); [m.box((x,y,.08),(.07,.07,.16),DWOOD) for x in(-.28,.28) for y in(-.22,.22)]; m.lathe([(.32,.18),(.36,.34),(.35,.52),(.28,.7),(.15,.84),(.02,.9)],"#d8b060",10); [m.ring((0,0,z),r,.022,"#b88a3a",10,4) for z,r in((.3,.36),(.45,.36),(.6,.33),(.74,.24))]; m.ball((0,-.34,.3),.07,"#2a1c10")
def small_headstone(m): m.box((0,.05,.03),(.4,.5,.06),"#5a4a38"); m.box((0,.1,.26),(.32,.1,.46),STONE); m.cyl((0,.1,.49),.16,.16,.1,STONE,9,(90,0,0))
def stilts(m): [m.cyl((x,y,-1.2),.07,.06,1.3,DWOOD,6,base=True) for x in(-.42,.42) for y in(-.42,.42)]
def handbells(m): m.box((0,0,1.25),(1.5,.1,.1),DWOOD); [m.box((x,0,.62),(.1,.1,1.25),DWOOD) for x in(-.7,.7)]; [m.lathe([(.05+r*.6,1.02-h),(.03+r*.5,1.06-h),(.02+r*.3,1.12),(.01,1.18)],"#c9a86a",8) if False else (m.cyl((x,0,1.18-h),r,r*.45,h,"#c9a86a",9,base=True),m.ball((x,0,1.18-h),r*.3,"#7a6340")) for x,r,h in((-.48,.09,.16),(-.18,.11,.2),(.14,.14,.25),(.47,.18,.32))]
def diary(m): m.box((0,0,.42),(.6,.45,.05),DWOOD); m.cyl((0,0,0),.06,.09,.42,DWOOD,6,base=True); m.box((0,0,.47),(.36,.28,.05),"#5a2a2a"); m.box((0,-.005,.5),(.33,.25,.02),"#f0e6cc")
def bog_oak(m): m.cyl((0,.1,.12),.26,.2,2.0,"#2f2a26",8,(80,0,14)); m.cyl((-.3,-.2,.2),.1,.05,.8,"#2f2a26",6,(50,0,60)); m.cyl((.3,.4,.2),.09,.04,.7,"#26221f",6,(40,0,-50))
def jar_shelf(m): m.box((0,.1,.4),(1.7,.3,.06),WOOD); m.box((0,.1,.9),(1.7,.3,.06),WOOD); m.box((0,.1,1.4),(1.7,.3,.06),WOOD); [m.box((x,.1,.75),(.07,.32,1.5),DWOOD) for x in(-.85,.85)]; [m.cyl((-.5+.5*i,.08,.43+.5*j),.12,.1,.26,["#b8402f","#5a9a4a","#e8e6dc"][j],8,base=True) for i in range(3) for j in range(3)]
for _f in (stilts,handbells,diary,bog_oak,jar_shelf,old_door,rune_door,rune_door_open,cupboard,beehive,small_headstone,churn,beet_plant,shut_door,lamp_unlit,great_candle,gate_bar,tide_bell,manhole,stall_fruit,drawers): P[_f.__name__]=_f
import glob, importlib.util
def packs(kind):
    """Things made by content packs: tools/packs/<id>.py may have props(P, g), items(F, g) and chars(C, g). g holds everything in this file."""
    for f in sorted(glob.glob(os.path.join(os.path.dirname(os.path.abspath(__file__)),"packs","[a-z]*[!c].py"))):
        if os.path.basename(f).startswith("items_"): continue      # those write a table when they are read, with the names from before tools/words.py
        sp=importlib.util.spec_from_file_location("pack_"+os.path.basename(f)[:-3],f); m=importlib.util.module_from_spec(sp); sp.loader.exec_module(m)
        if hasattr(m,kind): yield getattr(m,kind)
for f_ in packs("props"): f_(P,globals())
import nature, clutter; nature.install(P); clutter.install(P)
ICONS=[n for n in P if n.startswith("f_") or n in("boat_raft","boat_skiff","boat_cutter","boat_brig","boat_hook")]
def icons(names):
    import build_items as bi
    reset(); sc=bpy.context.scene; cam=bi.render_setup(sc)
    for i,n in enumerate(names):
        m=Mesh(i+3); P[n](m); o=m.obj(n); R=Euler((math.radians(-68),0,0)).to_matrix() @ Euler((0,0,math.radians(-28))).to_matrix(); o.rotation_mode="QUATERNION"; o.rotation_quaternion=R.to_quaternion()
        vs=[R@v.co for v in o.data.vertices]; lo=[min(v[a] for v in vs) for a in(0,1)]; hi=[max(v[a] for v in vs) for a in(0,1)]; o.location=(-(lo[0]+hi[0])/2,-(lo[1]+hi[1])/2,0); cam.data.ortho_scale=max(hi[0]-lo[0],hi[1]-lo[1])*1.12
        p=f"{ROOT}/assets/icons/{n}.png"; sc.render.filepath=p; bpy.ops.render.render(write_still=True); bi.outline(p); bpy.data.objects.remove(o)
    print("ICONS",len(names))

if __name__ == "__main__":
    if len(sys.argv)>1 and sys.argv[1]=="icons": icons(ICONS); sys.exit()
    only = sys.argv[1].split(",") if len(sys.argv)>1 else None
    reset(); obs = []
    for i,(n,f) in enumerate(P.items()):
        if only and n not in only: continue
        m = Mesh(i+3); f(m); o = m.obj(n); obs.append(o); export([o], f"{OUT}/{n}.glb")
    for i,o in enumerate(obs): o.location = ((i%12)*4, (i//12)*4, 0)
    
    if not only: bpy.ops.wm.save_as_mainfile(filepath=os.path.join(ROOT,"assets_src/props.blend"))
    print("PROPS", len(obs))
