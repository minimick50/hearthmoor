"""Trees, rocks and plants. build_props.py calls install(P), and these take the place of its simpler versions."""
from blender_lib import *
import ores, random
BARK = dye("#6b4a2b", "bark"); DBARK = dye("#4a3626", "bark")
N = {}
def new(f): N[f.__name__] = f; return f

def rooted(m, path, r, col, n, tex):
    """A trunk that stands on its roots: they leave it at knee height, bend, and go under the grass."""
    q = random.Random(int(r[0]*1000)); r0 = r[0]; A, B = Vector(path[0]), Vector(path[1]); z = min(r0*1.25, B.z*.62); at = lambda h: A.lerp(B, h/B.z)
    R = tube([at(-.04), at(z*.30), at(z)]+list(path[1:]), [r0*1.10, r0*.93, r0*.25+r[1]*.75]+list(r[1:]), n, side=(0, 1, 0)); m.loft(R, lambda k, i: shade(col, .92+.10*((i*3+k) % 3)/2), tex=tex); K = 5 if r0 < .3 else 6
    for i in range(K):
        a = 2*math.pi*i/K+q.uniform(-.24, .24); b = a+q.uniform(-.42, .42); l = (r0*.80+.07)*q.uniform(.80, 1.20); d = lambda g, e, h: Vector((math.cos(g)*e, math.sin(g)*e, h)); P = [d(a, r0*.52, z*.92), d(a, r0*.98, z*.34), d((a+b)/2, r0+l*.52, r0*.16+.012), d(b, r0+l, -.03)]
        m.loft(tube(P, [r0*.32, r0*.29, r0*.19, r0*.05], 6), shade(col, q.uniform(.84, .98)), tex=tex)
def trunk(m, path, r, col, n=8, roots=None, tex="bark"):
    """A bent trunk. It stands on roots of its own, unless it's said how far its foot spreads."""
    if roots is None: rooted(m, path, r, col, max(n, 9), tex); return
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
    """It isn't sad. It just hangs like that."""
    m.grad = (.78, 1.06); m.ao = .5; col = "#93a94a"; bark = "#6d6440"; trunk(m, [(0, 0, 0), (.02, 0, .5), (.12, .04, 1.25), (.10, .05, 1.95)], [.27, .20, .165, .13], bark, 10); r = m.rng
    for i in range(5): a = i*1.257+.3; m.loft(tube([(math.cos(a)*.13, math.sin(a)*.13, .26), (math.cos(a)*.27, math.sin(a)*.27, .07), (math.cos(a)*.44, math.sin(a)*.44, -.04)], [.085, .060, .018], 6), shade(bark, .92), tex="bark")
    top = Vector((.11, .045, 1.85)); K = [(.10, .04, 2.62, .62, 1.06), (.66, .10, 2.44, .52, .98), (-.42, .20, 2.46, .54, .95), (.22, -.52, 2.42, .52, 1.0), (.16, .62, 2.44, .52, .94)]
    for x, y, z, q, k in K: limb(m, top-Vector((0, 0, .25)), (x*.8+.02, y*.8, z-.12), .075, .030, bark); clump(m, (x, y, z), q, shade(col, k), .62, .10)
    for ring, (rad, z0, ln, n, w) in enumerate(((1.10, 2.42, 1.66, 17, .235), (.86, 2.34, 1.36, 13, .22), (.52, 2.24, .96, 8, .20))):
        for i in range(n):
            a = 2*math.pi*(i+.5*ring)/n+r.uniform(-.13, .13); ca, sa = math.cos(a), math.sin(a); rr = rad*r.uniform(.90, 1.08); L = ln*r.uniform(.72, 1.08); sw = r.uniform(-.10, .10); P = [(rr*.60, z0+.30, .55), (rr*.92, z0+.10, .9), (rr*1.05, z0-L*.28, 1.0), (rr*1.07, z0-L*.62, .92), (rr*1.03, z0-L, .50)]; o = r.randrange(3)/3; h = r.random(); cc = shade(col, r.uniform(.80, 1.16))
            R = [[Vector((.1+ca*q-sa*g*w*f+(-sa*sw*(z0-z)), .04+sa*q+ca*g*w*f+(ca*sw*(z0-z)), z)) for g in (-1, 0, 1)] for q, z, f in P]
            for k in range(4):
                v0, v1 = -k*.30, -(k+1)*.30
                for g in (0, 1): m._add([R[k][g], R[k][g+1], R[k+1][g+1], R[k+1][g]], [(0, 1, 2, 3)], shade(cc, (1.12, 1.02, .92, .82)[k]*(1.04 if g else .96)), "leaf", tex="willow", uvs=[[(o+g/6, h-v0), (o+(g+1)/6, h-v0), (o+(g+1)/6, h-v1), (o+g/6, h-v1)]])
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
for k in ("empty", "copper", "tin", "iron", "coal", "silver", "gold", "cobalt", "verdite", "sunsteel", "gem", "essence"): N["rock_"+k] = (lambda k: lambda m: ores.make(m, k))(k)
@new
def bush(m): m.ground = True; m.grad = (.66, 1.08); clump(m, (0, 0, .30), .42, "#5a8a34", .82); clump(m, (.30, .16, .20), .28, "#64983a", .8); clump(m, (-.24, -.20, .18), .24, "#4f7e30", .8)
def blade(m, x, y, h, w, an, lean, col):
    dx, dy = math.cos(an), math.sin(an); m._add([(x-dy*w, y+dx*w, 0), (x+dy*w, y-dx*w, 0), (x+dx*lean*.4+dy*w*.7, y+dy*lean*.4-dx*w*.7, h*.55), (x+dx*lean*.4-dy*w*.7, y+dy*lean*.4+dx*w*.7, h*.55), (x+dx*lean, y+dy*lean, h)], [(0, 1, 2, 3), (3, 2, 4)], [shade(col, .74), shade(col, 1.12)])
@new
def grass_tuft(m): m.ao = 0; m.smooth = 0; m.grad = (.8, 1.1); [blade(m, m.rng.uniform(-.12, .12), m.rng.uniform(-.12, .12), m.rng.uniform(.18, .36), .022, i*2.4, m.rng.uniform(.05, .17), ("#6a9a3c", "#7aa844", "#5b8a34")[i % 3]) for i in range(10)]; m.soft()
@new
def flowers(m):
    m.ao = 0; m.smooth = 0
    for i, (x, y, c) in enumerate(((-.20, -.10, "#e8cc3a"), (.15, .20, "#f0eef4"), (.24, -.18, "#d8486a"), (-.10, .24, "#7a6ae0"), (.02, -.02, "#e8cc3a"), (-.28, .10, "#f0eef4"))):
        h = m.rng.uniform(.16, .28); blade(m, x, y, h, .012, i*1.7, .02, "#4d8a33"); blade(m, x, y, h*.6, .020, i*2.9, .07, "#5a9a3a"); q = []
        for k in range(5): a = k*2*math.pi/5; q.append([(x, y, h), (x+math.cos(a-.5)*.052, y+math.sin(a-.5)*.052, h+.020), (x+math.cos(a)*.072, y+math.sin(a)*.072, h+.012), (x+math.cos(a+.5)*.052, y+math.sin(a+.5)*.052, h+.020)])
        [m._add(p, [(0, 1, 2, 3)], shade(c, .90+.05*(k % 3))) for k, p in enumerate(q)]; m.cyl((x, y, h+.004), .020, .012, .022, "#e8a030" if c != "#e8cc3a" else "#8a5a20", 5, base=True)
    m.soft()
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
    """Nine fronds, and leaves down both sides of every one."""
    m.ao = 0; m.smooth = 0; Z = Vector((0, 0, 1))
    for i in range(9):
        a = i*.698+m.rng.uniform(-.18, .18); L = m.rng.uniform(.34, .47); H = m.rng.uniform(.20, .28); d = Vector((math.cos(a), math.sin(a), 0)); u = Vector((-d.y, d.x, 0)); P = lambda t: d*L*(t*.95+.03)+Z*(.02+H*math.sin(math.pi*min(1, t*.80))**.85); c = shade(("#4f7f32", "#5a8a38", "#47752e")[i % 3], m.rng.uniform(.94, 1.06))
        for k in range(7):
            t = .16+k*.125; p = P(t); n = P(min(1, t+.10)); w = .105*math.sin(math.pi*(.14+t*.84))+.012
            for q in (-1, 1): m._add([p, n, p+(n-p)*.9+u*q*w-Z*w*.32][::q], [(0, 1, 2)], shade(c, .78+.42*t+(.06 if q > 0 else 0)), tex="flat")
        m._add([P(0)-u*.010, P(0)+u*.010, P(.5)+u*.006, P(1), P(.5)-u*.006], [(0, 1, 2, 3, 4)], shade(c, .62), tex="flat")
    m.soft()
@new
def mushrooms(m): [(m.cyl((x, y, 0), .022*s, .018*s, .11*s, "#e8dfcc", 5, base=True), m.lathe([(.075*s, .085*s), (.068*s, .125*s), (.030*s, .160*s), (.004, .168*s)], c, 7, (x, y, 0))) for x, y, s, c in ((0, 0, 1.25, "#b8452f"), (.12, .07, .85, "#c25a3a"), (-.09, .10, .7, "#b8452f"), (.05, -.12, .6, "#c9a26a"))]
@new
def leaf_litter(m):
    """What the trees have finished with."""
    m.ao = 0; m.smooth = 0; C = ("#a8743a", "#8a5a2e", "#c08a40", "#7d6a34", "#b5552e", "#c9a24a")
    for i in range(15):
        x, y, a, s = m.rng.uniform(-.44, .44), m.rng.uniform(-.44, .44), m.rng.uniform(0, 6.3), m.rng.uniform(.045, .085); ca, sa = math.cos(a)*s, math.sin(a)*s; c = shade(C[i % 6], m.rng.uniform(.88, 1.12)); up = m.rng.uniform(.012, .034); Q = lambda f, g, z: (x+ca*f-sa*g, y+sa*f+ca*g, z)
        for g in (-1, 1): m._add([Q(-1, 0, .012), Q(-.35, g*.52, .012+up), Q(.30, g*.46, .012+up*.8), Q(1.05, 0, .020)][::g], [(0, 1, 2, 3)], shade(c, 1.10 if g > 0 else .90), tex="flat")
        m._add([Q(-1.35, .03, .010), Q(-1.35, -.03, .010), Q(-.9, -.03, .014), Q(-.9, .03, .014)], [(0, 1, 2, 3)], shade(c, .6), tex="flat")
    m.soft()
@new
def twig(m):
    """It was a branch, before the wind."""
    q = [(-.33, -.05, .028), (-.16, .012, .046), (-.03, .024, .050), (.10, -.006, .040), (.22, .002, .044), (.37, .062, .050)]; m.loft(tube(q, [.026, .025, .022, .019, .015, .005], 6), DBARK, tex="bark")
    for p, r in (([(-.14, .012, .046), (-.06, .10, .062), (.02, .20, .046)], [.015, .012, .004]), ([(.08, 0, .044), (.15, -.09, .058), (.19, -.18, .034)], [.014, .010, .003]), ([(.20, 0, .044), (.27, .10, .066), (.29, .16, .058)], [.010, .008, .003])): m.loft(tube(p, r, 5), DBARK, tex="bark")
    m.ball((-.335, -.052, .028), .025, "#c8a878", (.35, 1, 1), 1, tex="flat")
    for x, y, a, s, c in ((.04, .235, 1.2, .055, "#a8743a"), (.205, -.215, -1.0, .050, "#8a5a2e"), (.315, .185, .8, .045, "#b5752e")):
        ca, sa = math.cos(a)*s, math.sin(a)*s; [m._add([(x-ca, y-sa, .040), (x-ca*.2-sa*g*.5, y-sa*.2+ca*g*.5, .062), (x+ca*1.05, y+sa*1.05, .034)][::g], [(0, 1, 2)], shade(c, 1.08 if g > 0 else .9), tex="flat") for g in (-1, 1)]
@new
def shells(m):
    """A scallop, a whelk, a star, and one that somebody has already had."""
    m.smooth = 0
    def scallop(x, y, s, a, c):
        n = 10; R = lambda f, z: [Vector((x+math.cos(a+math.radians(-72+144*k/n))*f*s, y+math.sin(a+math.radians(-72+144*k/n))*f*s, z*s+(.012*s if k % 2 else 0)*(f > .02))) for k in range(n+1)]; rows = [R(.012, .030), R(.052, .046), R(.090, .034), R(.110, .006)]
        for r0, r1, k_ in zip(rows, rows[1:], (1.0, 1.10, .92)): [m._add([r0[k], r1[k], r1[k+1], r0[k+1]], [(0, 1, 2, 3)], shade(c, k_*(1.05 if k % 2 else .92)), tex="flat") for k in range(n)]
        m._add([(x-math.cos(a)*.020*s-math.sin(a)*.032*s*g, y-math.sin(a)*.020*s+math.cos(a)*.032*s*g, .010*s) for g in (-1, 1)]+[(x+math.cos(a)*.022*s, y+math.sin(a)*.022*s, .036*s)], [(1, 0, 2)], shade(c, .84), tex="flat")
    scallop(-.20, .10, 1.0, .5, "#efdcc8"); scallop(.16, -.15, .82, 2.4, "#e8b09c"); scallop(-.05, -.26, .55, 4.0, "#d8c0d8")
    m.lathe([(.004, -.075), (.016, -.055), (.032, -.020), (.034, .004), (.026, .012), (.028, .026), (.018, .034), (.019, .046), (.010, .054), (.003, .078)], ["#c8a888", "#e8d4b8", "#d0a07c", "#f0e2cc", "#c08a64", "#f0e2cc", "#b87c58", "#e8d4b8", "#a86c4c"], 9, (.02, .24, .030), (84, 0, 34), tex="flat"); m.ball((.036, .222, .040), .015, "#e8988a", (.7, 1.3, .6), 1, tex="flat")
    C = Vector((.27, .16, 0)); T = [C+Vector((math.cos(k*math.pi/5+.2)*(.135 if k % 2 == 0 else .050), math.sin(k*math.pi/5+.2)*(.135 if k % 2 == 0 else .050), .008)) for k in range(10)]; top = C+Vector((0, 0, .046))
    for k in range(0, 10, 2): r = C.lerp(T[k], .62)+Vector((0, 0, .026)); a, b = T[k-1], T[(k+1) % 10]; [m._add(q, [(0, 1, 2)], c, tex="flat") for q, c in (((top, a, r), "#e0803e"), ((a, T[k], r), "#c8662c"), ((top, r, b), "#d8743a"), ((r, T[k], b), "#b85a26"))]; [m.ball(tuple(C.lerp(T[k], f)+Vector((0, 0, .030-.018*f))), .007, "#f4cf9c", (1, 1, .6), 1, tex="flat") for f in (.34, .60)]
@new
def bone_bits(m): m.cyl((-.1, .05, .04), .025, .025, .34, "#ddd6c2", 5, (90, 0, 35)); m.ball((-.2, .19, .05), .045, "#ddd6c2"); m.ball((0, -.1, .05), .045, "#ddd6c2"); m.ball((.2, .08, .08), .085, "#e2dbc8", (1, 1.15, .9), 2); [m.box((.2+x, .0, .09), (.03, .03, .03), "#2a2420") for x in (-.03, .03)]
def install(P): P.update(N)
