"""Trees, rocks and plants. build_props.py calls install(P), and these take the place of its simpler versions."""
from blender_lib import *
BARK = dye("#6b4a2b", "bark"); DBARK = dye("#4a3626", "bark")
N = {}
def new(f): N[f.__name__] = f; return f

def trunk(m, path, r, col, n=8, roots=.55, tex="bark"):
    """A bent trunk whose foot spreads into roots."""
    R = tube(path, r, n, side=(0, 1, 0)); c = Vector(path[0])
    for i, p in enumerate(R[0]): k = 1+roots*(.5+.5*math.cos(i*math.pi*2*4/n+.6)); q = p-c; R[0][i] = c+Vector((q.x*k, q.y*k, -.04))
    m.loft(R, lambda k, i: shade(col, .92+.10*((i*3+k) % 3)/2), tex=tex)
def clump(m, at, r, col, flat=.78, rough=.13, core=True, sub=1, mat="leaf"):
    """A ball of leaves: a dark solid middle, and round it a shell with gaps between the leaves."""
    if core: m.ball(at, r*.86, shade(col, .52), (1, 1, flat), 1, .05, tex="grass", lit=True)
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=1); V = [v.co.copy() for v in bm.verts]; F = [tuple(v.index for v in f.verts) for f in bm.faces]; bm.free(); W = []
    for v in V: k = r*(1+m.rng.uniform(-rough, rough)); W.append(Vector(at)+Vector((v.x*k, v.y*k, v.z*k*flat)))
    C = [mix(shade(col, .78), shade(mix(col, "#e8d860", .16), 1.12), max(0, min(1, .5+.62*(sum(V[i].z for i in f)/3)+m.rng.uniform(-.12, .12)))) for f in F]
    m._add(W, F, C, mat, tex="leaves")
def sprigs(m, at, r, col, n, flat=.78):
    """Loose twigs of leaves that stick out and break up the outline."""
    for i in range(n):
        a = m.rng.uniform(0, 2*math.pi); e = m.rng.uniform(-.5, .9); d = Vector((math.cos(a)*math.cos(e), math.sin(a)*math.cos(e), math.sin(e)*flat)); c = Vector(at)+d*r*.98; u = d.cross(Vector((0, 0, 1))).normalized(); w = m.rng.uniform(.16, .24); l = m.rng.uniform(.22, .34); o = m.rng.random()
        d2 = (d+Vector((0, 0, m.rng.uniform(-.7, .1)))).normalized(); m._add([c-u*w-d2*l*.5, c+u*w-d2*l*.5, c+u*w*.8+d2*l, c-u*w*.8+d2*l], [(0, 1, 2, 3)], shade(col, m.rng.uniform(.80, 1.14)), "leaf", tex="leaves", uvs=[[(o, .0), (o+.34, .0), (o+.32, .46), (o+.02, .46)]])
def limb(m, a, b, r0, r1, col, bend=.12):
    a, b = Vector(a), Vector(b); mid = (a+b)/2+Vector((0, 0, -bend)); m.loft(tube([a, mid, b], [r0, (r0+r1)/2, r1], 5), col, tex="bark")
def leafy(m, col, bark, h, crown, r0, r1, lean=.10):
    m.grad = (.80, 1.06); m.aod = .7; m.ao = .62; top = Vector((lean, lean*.4, h)); trunk(m, [(0, 0, 0), (lean*.1, 0, h*.28), (lean*.75, lean*.2, h*.66), top], [r0, r0*.70, r1*1.25, r1], bark)
    for x, y, z, r, k in crown:
        c = (x, y, z); limb(m, top-Vector((0, 0, h*.22)), (x*.8, y*.8, z-r*.25), r1*.62, r1*.24, bark); clump(m, c, r, shade(col, k)); sprigs(m, c, r, shade(col, k), int(5+r*7))
@new
def tree_normal(m): leafy(m, "#5f9436", BARK, 1.35, [(.02, .02, 2.18, .78, 1.0), (.56, .16, 1.72, .52, .93), (-.48, -.26, 1.78, .55, 1.06), (-.06, .54, 1.62, .46, .9)], .20, .11)
@new
def tree_oak(m): leafy(m, "#6f9a30", "#77583a", 1.45, [(.05, .0, 2.55, .92, 1.04), (.86, .10, 2.02, .68, .94), (-.80, .22, 2.08, .70, 1.0), (.08, -.86, 1.94, .66, 1.08), (-.12, .84, 1.96, .66, .90), (.55, -.62, 2.42, .52, 1.05)], .36, .20, .06)
@new
def tree_maple(m): leafy(m, "#c8642a", "#6e452c", 1.65, [(0, 0, 2.62, .84, 1.06), (.62, .12, 2.14, .58, .92), (-.58, -.20, 2.16, .60, 1.0), (.04, .62, 2.04, .52, .86), (.10, -.60, 2.06, .52, 1.1)], .27, .15, .12)
@new
def tree_yew(m):
    leafy(m, "#3a6638", "#5a3a2a", 1.35, [(.0, .0, 2.50, .98, 1.0), (1.0, .25, 1.92, .74, .90), (-.94, .16, 1.98, .76, 1.06), (.18, -.98, 1.86, .72, 1.1), (-.12, .96, 1.86, .72, .84), (-.62, -.70, 2.36, .56, 1.0)], .48, .28, .0); [m.ball((math.cos(a)*.98, math.sin(a)*.98, 1.72+.26*(i % 3)), .055, "#c83a2a") for i, a in enumerate((.4, 1.3, 2.5, 3.4, 4.3, 5.4))]
@new
def tree_elder(m):
    leafy(m, "#4fb0c0", "#7b8a96", 1.75, [(.12, 0, 2.86, .74, 1.08), (.62, .20, 2.36, .50, .94), (-.50, -.22, 2.42, .54, 1.0), (.0, .54, 2.22, .46, .88)], .28, .13, .26)
    for i in range(9): a = i*2.4; m.ball((.12+math.cos(a)*.86, math.sin(a)*.80, 2.18+.14*(i % 5)), .06, "#e4fdff", mat="glow")
@new
def hazel(m):
    """Many poles from one stool, leaning away from each other, with leaves up the top half and catkins under them."""
    m.grad = (.80, 1.08); m.ao = .5; m.aod = .7; bark = dye("#7d6248", "bark"); col = "#8db53e"; m.ball((0, 0, .02), .40, "#5d4a34", (1, 1, .42), 2, .10, tex="bark")
    for i in range(11):
        a = i*2.4; q = .10+.022*i; far = .34+.055*i; h = 2.55-.075*i+.18*((i*5) % 3); ca, sa = math.cos(a), math.sin(a); P = [(ca*q, sa*q, .04), (ca*(q+far*.16), sa*(q+far*.16), h*.34), (ca*(q+far*.50), sa*(q+far*.50), h*.70), (ca*(q+far), sa*(q+far), h)]
        m.loft(tube(P, [.050, .042, .032, .014], 6), shade(bark, .92+.05*(i % 4)), tex="bark"); top = P[3]; mid = P[2]
        clump(m, (top[0], top[1], top[2]-.06), .30+.03*(i % 3), shade(col, .90+.05*(i % 5)), .80, .16); sprigs(m, (top[0], top[1], top[2]-.06), .31, col, 5)
        if i % 2: clump(m, (mid[0]*1.12, mid[1]*1.12, mid[2]+.04), .22, shade(col, .82), .78, .16); sprigs(m, (mid[0]*1.12, mid[1]*1.12, mid[2]), .23, col, 3)
        for k in range(2): x, y, z = top[0]*(1.10+.16*k), top[1]*(1.10+.16*k), top[2]-.30-.12*k; m.loft(tube([(x, y, z), (x*1.01, y*1.01, z-.10), (x*1.02, y*1.02, z-.24)], [.022, .030, .012], 5), "#d8c25a", tex="fur")
@new
def hazel_cut(m):
    """The stool with the poles gone: pale slanting cuts, and new shoots already."""
    m.ao = .5; bark = dye("#7d6248", "bark"); m.ball((0, 0, .02), .40, "#5d4a34", (1, 1, .42), 2, .10, tex="bark"); m.ball((.20, -.16, .10), .13, "#6f8a3a", (1, 1, .5), 1, .10, tex="fur")
    for i in range(11):
        a = i*2.4; q = .10+.022*i; h = .26+.07*((i*5) % 4); ca, sa = math.cos(a), math.sin(a); m.loft(tube([(ca*q, sa*q, .04), (ca*(q+.05), sa*(q+.05), h)], [.050, .046], 6), shade(bark, .92+.05*(i % 4)), tex="bark"); m.ball((ca*(q+.05), sa*(q+.05), h), .046, "#e6d3a0", (1, 1, .22), 1, 0, tex="grain")
    for i in range(7): a = i*.92+.3; q = .20+.04*(i % 3); ca, sa = math.cos(a), math.sin(a); m.loft(tube([(ca*q, sa*q, .10), (ca*(q+.05), sa*(q+.05), .30), (ca*(q+.11), sa*(q+.11), .52+.05*(i % 3))], [.012, .010, .006], 4), "#8aa04a"); clump(m, (ca*(q+.11), sa*(q+.11), .53+.05*(i % 3)), .075, "#a4cc48", .8, .16, False)
@new
def tree_willow(m):
    m.grad = (.78, 1.06); m.ao = .5; col = "#93a94a"; trunk(m, [(0, 0, 0), (.02, 0, .5), (.12, .04, 1.25), (.10, .05, 1.95)], [.32, .22, .17, .13], "#6d6440"); clump(m, (.1, .04, 2.42), 1.02, col, .62, .08)
    for ring, (rad, z0, ln, n) in enumerate(((1.02, 2.42, 1.62, 11), (.66, 2.30, 1.20, 7))):
        for i in range(n):
            a = 2*math.pi*(i+.5*ring)/n+m.rng.uniform(-.12, .12); ca, sa = math.cos(a), math.sin(a); w = .36; L = ln*m.rng.uniform(.82, 1.08); P = [(rad*.72, z0+.18), (rad*1.02, z0-.10), (rad*1.12, z0-L*.45), (rad*1.08, z0-L)]
            m.loft([[Vector((.1+ca*q-sa*s*w*(1-.45*k/3), .04+sa*q+ca*s*w*(1-.45*k/3), z)) for s in (-1, 1)] for k, (q, z) in enumerate(P)], [shade(col, k*(.92+.05*(i % 4))) for k in (1.02, .92, .80)], "leaf", tex="leaves", closed=False)
def needles(m, z, r, h, col, n=9, snow=0):
    """One skirt of a pine: the edge zigzags and hangs down between the branch tips."""
    top = [Vector((math.cos(2*math.pi*i/(2*n))*r*.16, math.sin(2*math.pi*i/(2*n))*r*.16, z+h)) for i in range(2*n)]; mid = [Vector((math.cos(2*math.pi*i/(2*n))*r*(.62 if i % 2 else .56), math.sin(2*math.pi*i/(2*n))*r*(.62 if i % 2 else .56), z+h*(.34 if i % 2 else .44))) for i in range(2*n)]
    low = [Vector((math.cos(2*math.pi*i/(2*n))*r*(1.0+m.rng.uniform(-.07, .07) if i % 2 else .74), math.sin(2*math.pi*i/(2*n))*r*(1.0 if i % 2 else .74), z-(.16 if i % 2 else -.02)*h)) for i in range(2*n)]; und = [Vector((p.x*.25, p.y*.25, z+h*.10)) for p in low]
    m.loft([und, low], shade(col, .42), tex="fur", caps=(False, False)); m.loft([low, mid, top], lambda k, i: ("#f2f8fb" if k == 1 or (snow > 1 and i % 2) else mix(col, "#f2f8fb", .35)) if snow else shade(col, (.80, 1.06)[k]*(1.06 if i % 2 else .94)), tex="snow" if snow > 1 else "fur", caps=(False, False))
def pine(m, col, snow=0):
    m.ao = .45; m.grad = (.82, 1.10); trunk(m, [(0, 0, 0), (.01, 0, .5), (.02, 0, 1.4), (0, 0, 3.0)], [.20, .13, .10, .03], "#5b4028", 7)
    for k in range(5): needles(m, .62+k*.52, 1.04-.185*k, .86-.05*k, shade(col, .88+.06*k), 9-(k > 2)*2, snow)
@new
def tree_pine(m): pine(m, "#3f7440")
@new
def snow_pine(m): pine(m, "#4a7a5a", 1)
@new
def tree_dead(m):
    c = "#6a5b4e"; trunk(m, [(0, 0, 0), (.03, .0, .6), (-.04, .03, 1.15), (.06, 0, 1.62), (.16, -.04, 2.0)], [.21, .14, .11, .07, .015], c, 7)
    def fork(a, d, l, r, k):
        a = Vector(a); d = Vector(d).normalized(); b = a+d*l; s = (a+b)/2+Vector((0, 0, .06*l)); m.loft(tube([a, s, b], [r, r*.72, r*.34 if k else .008], 5), c, tex="bark")
        if k:
            for t in (-1, 1): fork(b, (d.x+t*d.y*.6, d.y-t*d.x*.6, d.z+.25), l*.62, r*.34, k-1)
    for z, an, up in ((1.0, .3, .5), (1.28, 2.5, .6), (1.50, 4.4, .7)): fork((0, 0, z), (math.cos(an), math.sin(an), up), .52, .06, 1)
def stump_(m, r):
    trunk(m, [(0, 0, 0), (0, 0, .14), (.01, 0, .30)], [r*1.25, r*1.02, r*.96], BARK, 9, .5); top = dye("#c9a36b", "grain"); m.lathe([(r*.95, .295), (r*.93, .325), (r*.62, .330), (r*.60, .322), (r*.30, .328), (.01, .326)], [BARK, top, shade(top, .80), top, shade(top, .85)], 9); m._add([(r*.2, -r*.3, .326), (r*.75, -r*.55, .326), (r*.55, -r*.2, .44)], [(0, 1, 2)], shade(top, .9))
@new
def stump_small(m): stump_(m, .19)
@new
def stump_big(m): stump_(m, .36)

def stoneball(m, at, r, col, s=(1, 1, 1), cuts=5, sub=2, ore=None, share=.0, rough=.06, tex="rock"):
    """A boulder: a ball with flat sides knocked off it. Some of its faces can be painted as ore."""
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=1); R = m.rng; P = []
    for _ in range(cuts): d = Vector((R.uniform(-1, 1), R.uniform(-1, 1), R.uniform(-.2, 1))).normalized(); P.append((d, R.uniform(.68, .86)))
    for v in bm.verts:
        for d, k in P:
            q = v.co.dot(d)
            if q > k: v.co -= d*(q-k)
        v.co *= 1+R.uniform(-rough, rough)
    bmesh.ops.dissolve_limit(bm, angle_limit=math.radians(7), verts=bm.verts, edges=bm.edges); bmesh.ops.triangulate(bm, faces=bm.faces); bm.verts.ensure_lookup_table(); V = [Vector(at)+Vector((v.co.x*s[0], v.co.y*s[1], v.co.z*s[2]))*r for v in bm.verts]; bm.verts.index_update(); F = [tuple(v.index for v in f.verts) for f in bm.faces]; bm.free()
    C = []
    for f in F:
        n = (V[f[1]]-V[f[0]]).cross(V[f[2]]-V[f[0]]).normalized(); c = shade(col, .90+.16*max(0, n.z)+R.uniform(-.04, .04)); C.append(c)
    m._add(V, F, C, tex=tex)
    if ore:
        up = [k for k, f in enumerate(F) if ((V[f[0]]+V[f[1]]+V[f[2]])/3).z > at[2]-.15*r]; R.shuffle(up); left = max(4, int(len(F)*share)); done = set()
        while up and left > 0:      # veins: patches of neighbouring faces, standing a little proud of the stone
            vein = [up.pop()]; 
            for _ in range(R.randint(2, 4)): vein += [k for k in range(len(F)) if k not in vein and k not in done and any(len(set(F[k]) & set(F[q])) == 2 for q in vein)][:1]
            vein = [k for k in vein if k not in done]; done.update(vein); left -= len(vein)
            for k in vein: a, b, c = [V[i] for i in F[k]]; n = (b-a).cross(c-a).normalized(); g = (a+b+c)/3; q = [g+(p-g)*1.02+n*.012 for p in (a, b, c)]; m._add(q+[g+n*R.uniform(.020, .045)], [(0, 1, 3), (1, 2, 3), (2, 0, 3)], [shade(ore, R.uniform(.92, 1.06)), shade(ore, .84), shade(ore, 1.14)], tex="metal")
def orerock(m, base, ore=None):
    m.smooth = 34; stoneball(m, (0, 0, .24), .47, base, (1, .94, .92), 6, 2, ore, .13); stoneball(m, (.33, -.20, .11), .25, shade(base, .90), (1, 1, .85), 4, 1, ore, .12); stoneball(m, (-.34, .18, .10), .22, shade(base, 1.06), (1, 1, .85), 4, 1); stoneball(m, (-.18, -.38, .05), .13, shade(base, .95), (1, 1, .8), 3, 1)
    if ore: [m.ball((x, y, z), .055, shade(ore, k), (1, 1, .8), 1, .22, tex="metal") for x, y, z, k in ((.30, -.38, .05, 1.0), (.10, -.46, .04, .86), (-.42, -.08, .04, 1.1))]
for k, c in dict(copper="#c4703c", tin="#c9c7c2", iron="#8a3a26", coal="#26262c", silver="#e4e8f0", gold="#f0c02c", cobalt="#8a6cc4", verdite="#3d3d60", sunsteel="#ff9d2a", gem="#c43ad0", essence="#dfe3f0").items(): N["rock_"+k] = (lambda c, k: lambda m: orerock(m, "#d2d4de" if k == "essence" else "#7d7266", c))(c, k)
@new
def rock_empty(m): orerock(m, "#6f665c")
@new
def boulder(m): m.smooth = 34; stoneball(m, (0, 0, .46), .84, "#8c8880", (1, .92, .84), 7); stoneball(m, (.66, .42, .20), .40, "#7e7a72", (1, 1, .85), 5, 1); stoneball(m, (-.60, -.40, .12), .24, "#96928a", (1, 1, .8), 4, 1); [m.ball((x, y, z), r, "#5c7f32", (1, 1, .30), 2, .10, tex="grass") for x, y, z, r in ((-.10, .12, 1.10, .28), (.62, .42, .53, .15))]
@new
def bush(m): m.ground = True; m.grad = (.66, 1.08); clump(m, (0, 0, .30), .42, "#5a8a34", .82); clump(m, (.30, .16, .20), .28, "#64983a", .8); clump(m, (-.24, -.20, .18), .24, "#4f7e30", .8)
def blade(m, x, y, h, w, an, lean, col):
    dx, dy = math.cos(an), math.sin(an); m._add([(x-dy*w, y+dx*w, 0), (x+dy*w, y-dx*w, 0), (x+dx*lean*.4+dy*w*.7, y+dy*lean*.4-dx*w*.7, h*.55), (x+dx*lean*.4-dy*w*.7, y+dy*lean*.4+dx*w*.7, h*.55), (x+dx*lean, y+dy*lean, h)], [(0, 1, 2, 3), (3, 2, 4)], [shade(col, .74), shade(col, 1.12)])
@new
def grass_tuft(m): m.ao = 0; m.smooth = 0; m.grad = (.8, 1.1); [blade(m, m.rng.uniform(-.12, .12), m.rng.uniform(-.12, .12), m.rng.uniform(.18, .36), .022, i*2.4, m.rng.uniform(.05, .17), ("#6a9a3c", "#7aa844", "#5b8a34")[i % 3]) for i in range(10)]
@new
def flowers(m):
    m.ao = 0; m.smooth = 0
    for i, (x, y, c) in enumerate(((-.20, -.10, "#e8cc3a"), (.15, .20, "#f0eef4"), (.24, -.18, "#d8486a"), (-.10, .24, "#7a6ae0"), (.02, -.02, "#e8cc3a"), (-.28, .10, "#f0eef4"))):
        h = m.rng.uniform(.16, .28); blade(m, x, y, h, .012, i*1.7, .02, "#4d8a33"); blade(m, x, y, h*.6, .020, i*2.9, .07, "#5a9a3a"); q = []
        for k in range(5): a = k*2*math.pi/5; q.append([(x, y, h), (x+math.cos(a-.5)*.052, y+math.sin(a-.5)*.052, h+.020), (x+math.cos(a)*.072, y+math.sin(a)*.072, h+.012), (x+math.cos(a+.5)*.052, y+math.sin(a+.5)*.052, h+.020)])
        [m._add(p, [(0, 1, 2, 3)], shade(c, .90+.05*(k % 3))) for k, p in enumerate(q)]; m.cyl((x, y, h+.004), .020, .012, .022, "#e8a030" if c != "#e8cc3a" else "#8a5a20", 5, base=True)
@new
def reeds(m):
    m.ao = 0; [blade(m, math.cos(i*2.3)*.24, math.sin(i*2.3)*.24, m.rng.uniform(.6, 1.1), .022, i*1.9, .16, ("#7f9a4a", "#6d8a45", "#93a858")[i % 3]) for i in range(11)]
    for i in range(4): x, y = math.cos(i*1.9+.4)*.20, math.sin(i*1.9+.4)*.20; h = .85+.12*(i % 3); m.cyl((x, y, 0), .012, .010, h, "#7f8f4a", 4, base=True); m.lathe([(.010, h-.02), (.040, h+.02), (.044, h+.12), (.034, h+.20), (.008, h+.23)], "#5d3a20", 6, (x, y, 0), tex="fur"); m.cyl((x, y, h+.22), .006, .003, .10, "#a89a5a", 4, base=True)
@new
def palm_bare(m):
    m.ao = .5; P = [(0, 0, 0), (.02, 0, .5), (.10, 0, 1.1), (.24, 0, 1.75), (.42, 0, 2.38)]; trunk(m, P, [.20, .145, .125, .110, .100], "#8a6a45", 8, .35)
    for k in range(9): t = k/9; z = .22+t*2.1; x = .42*(z/2.38)**1.9; m.ring((x, 0, z), .125-.018*t, .018, shade("#a58458", .9+.1*(k % 2)), 8, 4, (0, 10*t, 0))
    for i in range(9):
        a = i*2*math.pi/9+.2*(i % 2); ca, sa = math.cos(a), math.sin(a); d = .35+.22*(i % 3); L = 1.45-.10*(i % 2); R = []
        for k in range(6): t = k/5; q = L*t; z = 2.42+.34*math.sin(t*2.1)-(d+.75)*t*t; w = .20*math.sin(math.pi*min(1, .14+t*.93))+.01; c = Vector((.42+ca*q, sa*q, z)); s = Vector((-sa, ca, 0)); R.append([c-s*w+Vector((0, 0, -w*.55)), c+Vector((0, 0, .02)), c+s*w+Vector((0, 0, -w*.55))])
        g = "#6fa63c" if i % 2 else "#5f9434"; m.loft(R, lambda k, j: shade(g, 1.10-.09*k+(.08 if j else -.05)), closed=False, tex="fur")
@new
def palm(m): palm_bare(m); [m.ball((.42+math.cos(a)*.16, math.sin(a)*.16, 2.32), .115, "#7a5228", (1, 1, 1.1), 1, tex="fur") for a in (.3, 2.3, 4.4)]
# ------------------------------------------------------------------ small things on the ground
@new
def pebbles(m): m.smooth = 34; [m.ball((m.rng.uniform(-.32, .32), m.rng.uniform(-.32, .32), .02), m.rng.uniform(.03, .085), shade("#96908a", m.rng.uniform(.8, 1.1)), (1, .85, .6), 1, .2, tex="rock") for _ in range(6)]
@new
def fern(m):
    m.ao = 0; m.smooth = 0
    for i in range(8):
        a = i*.785+m.rng.uniform(-.2, .2); L = m.rng.uniform(.30, .44); ca, sa = math.cos(a), math.sin(a); R = [[Vector((ca*L*t-sa*s*w, sa*L*t+ca*s*w, h)) for s in (-1, 1)] for t, w, h in ((.05, .012, .03), (.38, .075, .24), (.72, .055, .26), (1.05, .004, .12))]; m.loft(R, [shade("#4f7f32", k) for k in (.8, 1.0, 1.18)], closed=False, tex="fur")
@new
def mushrooms(m): [(m.cyl((x, y, 0), .022*s, .018*s, .11*s, "#e8dfcc", 5, base=True), m.lathe([(.075*s, .085*s), (.068*s, .125*s), (.030*s, .160*s), (.004, .168*s)], c, 7, (x, y, 0))) for x, y, s, c in ((0, 0, 1.25, "#b8452f"), (.12, .07, .85, "#c25a3a"), (-.09, .10, .7, "#b8452f"), (.05, -.12, .6, "#c9a26a"))]
@new
def leaf_litter(m):
    m.ao = 0; m.smooth = 0
    for i in range(12): x, y, a, s = m.rng.uniform(-.42, .42), m.rng.uniform(-.42, .42), m.rng.uniform(0, 6.3), m.rng.uniform(.05, .09); ca, sa = math.cos(a)*s, math.sin(a)*s; m._add([(x-ca, y-sa, .015), (x+sa*.5, y-ca*.5, .03), (x+ca, y+sa, .02), (x-sa*.5, y+ca*.5, .012)], [(0, 1, 2, 3)], ("#a8743a", "#8a5a2e", "#c08a40", "#7d6a34")[i % 4])
@new
def twig(m): m.loft(tube([(-.30, -.05, .03), (-.05, .03, .05), (.18, -.02, .03), (.36, .06, .05)], [.024, .022, .018, .006], 5), DBARK, tex="bark"); m.loft(tube([(.02, .02, .05), (.12, .16, .05), (.16, .26, .03)], [.014, .011, .004], 4), DBARK, tex="bark")
@new
def shells(m):
    m.smooth = 0
    for x, y, s, c in ((-.2, .1, 1, "#efdcc8"), (.18, -.12, .8, "#e0b8a4"), (.05, .24, .6, "#f2ece0")): m._add([(x, y-.05*s, .01)]+[(x+math.cos(a)*.09*s, y+math.sin(a)*.09*s, .012+.022*(k % 2)) for k, a in enumerate((.3, .8, 1.3, 1.85, 2.35, 2.85))], [(0, k, k+1) for k in range(1, 6)], [c, shade(c, .84)])
    m._add([(.26, .16, .05)]+[(.26+math.cos(k*math.pi/5)*(.12 if k % 2 == 0 else .05), .16+math.sin(k*math.pi/5)*(.12 if k % 2 == 0 else .05), .012) for k in range(10)], [(0, k+1, (k+1) % 10+1) for k in range(10)], ["#d8743a", "#c0602c"])
@new
def driftwood(m): m.loft(tube([(-.7, -.1, .08), (-.2, .05, .13), (.3, 0, .10), (.78, .16, .16)], [.10, .11, .08, .03], 6), dye("#a89a86", "bark"), tex="bark"); m.loft(tube([(.12, .02, .12), (.26, -.22, .24), (.34, -.36, .22)], [.05, .035, .010], 5), "#a89a86", tex="bark")
@new
def bone_bits(m): m.cyl((-.1, .05, .04), .025, .025, .34, "#ddd6c2", 5, (90, 0, 35)); m.ball((-.2, .19, .05), .045, "#ddd6c2"); m.ball((0, -.1, .05), .045, "#ddd6c2"); m.ball((.2, .08, .08), .085, "#e2dbc8", (1, 1.15, .9), 2); [m.box((.2+x, .0, .09), (.03, .03, .03), "#2a2420") for x in (-.03, .03)]
@new
def cavewall(m): m.smooth = 32; m.grad = (.70, 1.12); c = "#5b5660"; stoneball(m, (0, 0, .60), .84, c, (1, 1, 1.35), 9, 2, rough=.07); stoneball(m, (.26, .18, 1.45), .52, shade(c, 1.10), (1, 1, 1.15), 7, 2, rough=.07); stoneball(m, (-.42, -.34, .16), .36, shade(c, .92), (1, 1, .9), 5, 1); stoneball(m, (.46, -.38, .10), .22, shade(c, 1.05), (1, 1, .8), 4, 1)
@new
def stalagmite(m): m.smooth = 34; c = "#665f68"; [m.loft(tube([(x, y, -.02), (x+.02, y, h*.35), (x-.01, y+.01, h*.72), (x+.01, y, h)], [r, r*.66, r*.34, .012], 7), lambda k, i: shade(c, .86+.12*k+.05*(i % 2)), tex="rock") for x, y, h, r in ((0, 0, 1.35, .32), (.32, .15, .80, .20), (-.24, .22, .50, .16), (.10, -.28, .36, .13))]
@new
def boulder_snow(m):
    boulder(m); [m.ball((x, y, z), r, "#eef5fa", (1, 1, .34), 2, .06, tex="snow", lit=True) for x, y, z, r in ((-.04, .02, 1.12, .52), (.66, .42, .54, .27), (-.60, -.40, .30, .15))]
def install(P): P.update(N)
