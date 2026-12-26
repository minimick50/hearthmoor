"""Rocks with something in them. Each is hewn out of a block, face by face, with its edges worn, and the ore runs through it as a seam and comes out as
whatever that ore comes out as: nuggets, crystals, cubes, shards. nature.py and the packs call make(m, name)."""
import bmesh, math, random
from mathutils import Vector, Matrix
from blender_lib import dye, shade, mix

def _cut(bm, co, no):
    """Takes off everything on the far side of a plane, and closes the hole."""
    r = bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], dist=1e-6, plane_co=co, plane_no=no, clear_outer=True); e = [x for x in r["geom_cut"] if isinstance(x, bmesh.types.BMEdge)]
    if len(e) > 2: bmesh.ops.edgeloop_fill(bm, edges=e)
def _block(r, R, n, s, low):
    """A stone with n flat faces, round about r across. low is how far down it goes."""
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=r * 2.4)
    for i in range(n):      # evenly round the ball, and then each a little off
        z = 1 - 2 * (i + .5) / n; a = 2.39996 * i + R.uniform(-.3, .3); q = math.sqrt(1 - z * z); d = Vector((math.cos(a) * q, math.sin(a) * q, z + R.uniform(-.18, .18))).normalized(); _cut(bm, d * r * R.uniform(.80, 1.0), d)
    bmesh.ops.transform(bm, matrix=Matrix.Diagonal((*s, 1)), verts=bm.verts); _cut(bm, Vector((0, 0, low)), Vector((0, 0, -1))); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=r * .03); bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm
def _put(m, bm, at, pick, tex, lit=False):
    bm.verts.index_update(); bm.normal_update(); V = [Vector(at) + v.co for v in bm.verts]; F = [tuple(v.index for v in f.verts) for f in bm.faces]; m._add(V, F, [pick(f) for f in bm.faces], tex=tex, lit=lit)
def stone(m, at, r, col, R, n=15, s=(1, .94, .92), low=None, worn=.055, halves=False):
    """Puts a stone in the model, and gives back its shape (before its edges were worn) for the seams."""
    bm = _block(r, R, n, s, -at[2] - .03 if low is None else low); raw = bm.copy()
    for half in ((1, -1) if halves else (0,)):
        b = bm.copy(); shift = Vector((0, 0, 0))
        if half: d = Vector((.94, .34, .10 * half)).normalized(); _cut(b, d * r * .06, d * half); shift = -d * half * r * .13; inside = [f for f in b.faces if abs(f.normal.dot(d)) > .97]; inside = {tuple(round(x, 3) for x in f.calc_center_median()) for f in inside}
        new = {id(f) for f in bmesh.ops.bevel(b, geom=b.edges[:], offset=r * worn, offset_type="OFFSET", segments=1, profile=.5, affect="EDGES", clamp_overlap=True)["faces"]}
        k = {f.index: R.uniform(.93, 1.07) for f in b.faces}
        _put(m, b, Vector(at) + shift, lambda f: shade(col, (1.20 if id(f) in new else .90) + .15 * max(0, f.normal.z)) if id(f) in new else shade(col, (.90 + .17 * max(0, f.normal.z)) * R.uniform(.94, 1.06)), "rock"); b.free()
    bm.free(); return raw
def seam(m, raw, at, no, d, w, col, R, proud=.020, tex="metal", lit=False, pick=None, wild=1.0):
    """A seam right through a stone, standing a little proud of it. It's made in slices, like a cake, and each has its own thickness, so it swells and
    pinches out and never runs quite straight. wild 0 is a flat layer. Gives back places on its edge, with the way out from each."""
    no = Vector(no).normalized(); u = no.orthogonal().normalized(); v = no.cross(u); n = 9 if wild else 1; out = []
    b0 = raw.copy(); bmesh.ops.transform(b0, matrix=Matrix.Scale(1 + proud * 2, 4), verts=b0.verts); ang = [2 * math.pi * k / n + R.uniform(-.2, .2) for k in range(n)]; ang.append(ang[0] + 2 * math.pi)
    mid = [R.uniform(-.5, .5) * w * wild for _ in range(n)]; wide = [w * (1 + wild * R.choice((-.92, -.45, 0, .25, .6, .95))) for _ in range(n)]; mid.append(mid[0]); wide.append(wide[0]); C = no * d
    for k in range(n):
        b = b0.copy(); e = [u * math.cos(a) + v * math.sin(a) for a in ang[k:k + 2]]
        if n > 1: _cut(b, Vector((0, 0, 0)), -no.cross(e[0])); _cut(b, Vector((0, 0, 0)), no.cross(e[1]))
        for up in (1, -1):
            if n == 1: _cut(b, no * (d + up * w / 2), no * up); continue
            p = [C + e[q] * .5 + no * (mid[k + q] + up * wide[k + q] / 2) for q in (0, 1)]; c = C + no * up * w * .1; t = (p[0] - c).cross(p[1] - c).normalized(); t = t if t.dot(no) * up > 0 else -t; _cut(b, c, t)
        b.normal_update()
        for f in b.faces:
            c = f.calc_center_median()
            if abs(f.normal.dot(no)) < .85 and c.length > .5 * max(q.co.length for q in raw.verts) and f.normal.dot(c) > 0 and c.z + at[2] > .04: out.append((Vector(at) + c, f.normal.copy(), f.calc_area()))
        if b.faces: _put(m, b, at, pick or (lambda f: shade(col, R.uniform(.84, 1.16))), tex, lit)
        b.free()
    b0.free(); return out
def _way(n):
    q = Vector((0, 0, 1)).rotation_difference(n); return q.to_matrix().to_4x4()
def nugget(m, p, n, r, col, R, tex="metal", lit=False): m.ball(tuple(p + n * r * .25), r, shade(col, R.uniform(.92, 1.12)), (1, R.uniform(.75, .95), R.uniform(.62, .85)), 1, .16, (R.uniform(0, 90), R.uniform(0, 90), 0), tex=tex, lit=lit)
def crystal(m, p, n, h, r, col, sides=6, tip=None, tex="flat", lit=False):
    """Six sides and a point, pale at the tip."""
    M = Matrix.Translation(p) @ _way(n); m.loft([[Vector((math.cos(2 * math.pi * i / sides) * q, math.sin(2 * math.pi * i / sides) * q, z)) for i in range(sides)] for q, z in ((r * .82, -h * .25), (r, h * .62), (r * .10, h))], lambda k, i: shade(tip or col, 1.20 - .10 * (i % 3)) if k else shade(col, (1.0, .82, 1.12)[i % 3]), M=M, tex=tex, lit=lit)
def cube(m, p, n, s, col, R, tex="metal"):
    M = Matrix.Translation(p) @ _way(n) @ Matrix.Rotation(R.uniform(0, 1.5), 4, "Z") @ Matrix.Rotation(R.uniform(-.35, .35), 4, "X"); V = [M @ Vector((x * s / 2, y * s / 2, z * s / 2)) for x, y, z in ((-1, -1, -1), (1, -1, -1), (1, 1, -1), (-1, 1, -1), (-1, -1, 1), (1, -1, 1), (1, 1, 1), (-1, 1, 1))]
    m._add(V, [(3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], [shade(col, k) for k in (.8, 1.2, .95, 1.05, .9, 1.0)], tex=tex)
def spots(out, R, n):
    """n of the places on a seam, the ones that can be seen first, and not next to each other."""
    out = sorted(out, key=lambda q: -(q[1].z * .6 + min(q[2], .02) * 30 + R.random() * .5)); got = []
    for p, d, a in out:
        if all((p - g[0]).length > .11 for g in got): got.append((p, (d + Vector((0, 0, .25))).normalized()))
        if len(got) == n: break
    return got
def cluster(m, p, n, k, h, r, col, R, **kw):
    """Crystals that lean away from each other."""
    s = n.orthogonal().normalized(); t = n.cross(s)
    for i in range(k): a = 2.4 * i; q = 0 if i == 0 else 1; d = (n + (s * math.cos(a) + t * math.sin(a)) * .55 * q).normalized(); crystal(m, p + (s * math.cos(a) + t * math.sin(a)) * r * 1.3 * q - n * r * .3, d, h * (1 if i == 0 else R.uniform(.5, .8)), r * (1 if i == 0 else R.uniform(.6, .85)), col, **kw)

STONE = "#62584f"
def make(m, kind):
    names = ["empty", "copper", "tin", "iron", "coal", "silver", "gold", "cobalt", "verdite", "sunsteel", "gem", "essence", "limestone", "fine", "amber", "desert_salt", "turquoise", "fine_clay", "starstone", "hoarstone", "gloam", "paydirt"]
    m.smooth = 0; m.ao = .55; R = random.Random(names.index(kind) * 7 + 3)
    base = {"empty": "#5e554c", "coal": "#544e49", "essence": "#a9aec2", "limestone": "#b3a88c", "fine": "#8a90a4", "amber": "#5f5458", "desert_salt": "#a8926f", "turquoise": "#a85a3c", "fine_clay": "#b47850", "starstone": "#565a76", "hoarstone": "#6f7684", "gloam": "#4e475c", "paydirt": "#6e5638"}.get(kind, STONE)
    A, B = (0, 0, .24), (.33, -.20, .11)
    if kind == "empty":     # split down the middle, and what was in it is gone
        stone(m, A, .46, base, R, 15, halves=True); stone(m, B, .22, shade(base, .92), R, 10, (1, 1, .85)); stone(m, (-.34, .18, .09), .20, shade(base, 1.06), R, 10, (1, 1, .85))
        for k in range(9): a = 2.4 * k + .4; q = .40 + .14 * R.random(); stone(m, (math.cos(a) * q, math.sin(a) * q, .025), R.uniform(.035, .075), shade(base, R.uniform(.85, 1.15)), R, 7, (1, 1, .8), -.04)
        return
    big = stone(m, A, .47, base, R, 21); side = stone(m, B, .25, shade(base, .92), R, 11, (1, 1, .88)); stone(m, (-.34, .18, .10), .22, shade(base, 1.06), R, 10, (1, 1, .85)); stone(m, (-.18, -.38, .05), .13, shade(base, .95), R, 9, (1, 1, .8))
    lean = Matrix.Rotation(R.uniform(-1.3, 1.3), 3, "Z") @ Vector((.10, -.52, 1)); far = Matrix.Rotation(R.uniform(-.6, .6), 3, "Z") @ Vector((-.75, -.20, .62)); low = Vector((.2, .5, 1)); floor = [(.30, -.40, .03), (.08, -.48, .03), (-.42, -.10, .03)]
    if kind == "copper":
        c = "#c8703a"; G = lambda f: "#5f9c82" if R.random() < .28 else shade(c, R.uniform(.86, 1.16)); s = seam(m, big, A, lean, .17, .085, c, R, pick=G) + seam(m, big, A, far, -.02, .045, c, R, pick=G); t = seam(m, side, B, low, .03, .055, c, R, pick=G)
        for i, (p, n) in enumerate(spots(s, R, 6) + spots(t, R, 2)): [nugget(m, p + Vector((R.uniform(-.05, .05), R.uniform(-.05, .05), 0)) * k, n, R.uniform(.045, .075) * (1 - .3 * k), "#6aa58c" if (i + k) % 4 == 3 else c, R) for k in (0, 1)]
        [nugget(m, Vector(p), Vector((0, 0, 1)), .045, c, R) for p in floor]
    elif kind == "tin":
        c = "#b4bcc4"; s = seam(m, big, A, lean, .20, .050, c, R) + seam(m, big, A, lean, .03, .035, c, R) + seam(m, big, A, far, .10, .030, c, R); t = seam(m, side, B, low, .04, .040, c, R)
        for p, n in spots(s, R, 8) + spots(t, R, 2): cube(m, p, n, R.uniform(.060, .095), c, R); cube(m, p + n.orthogonal() * .05, n, R.uniform(.035, .055), shade(c, .82), R)
        [cube(m, Vector(p), Vector((0, .3, 1)), .055, c, R) for p in floor]
    elif kind == "iron":
        c = "#96402a"; s = seam(m, big, A, lean, .21, .10, c, R, .016, "rock") + seam(m, big, A, lean, .02, .065, shade(c, .8), R, .016, "rock"); t = seam(m, side, B, low, .03, .075, c, R, .016, "rock")
        for p, n in spots(s, R, 6) + spots(t, R, 2):
            u = n.orthogonal().normalized(); v = n.cross(u); [m.ball(tuple(p + u * x + v * y), q, shade(c, k), (1, 1, 1), 2, tex="metal") for x, y, q, k in ((0, 0, .062, 1.08), (.062, .020, .046, .92), (-.035, .055, .042, 1.0), (.015, -.060, .038, .85))]
        [nugget(m, Vector(p), Vector((0, 0, 1)), .045, c, R) for p in floor]
    elif kind == "coal":
        c = "#25252c"; K = lambda f: shade(c, R.choice((.8, 1.0, 1.5, 2.1)) if f.normal.z > -.2 else .8); s = seam(m, big, A, lean, .13, .19, c, R, .030, pick=K, wild=.35); t = seam(m, side, B, low, .02, .11, c, R, .030, pick=K, wild=.35)
        for p, n in spots(s, R, 8) + spots(t, R, 3): cube(m, p - n * .012, n, R.uniform(.075, .125), "#33333c", R)
        for k in range(7): a = 2.4 * k + 1; cube(m, Vector((math.cos(a) * .50, math.sin(a) * .47, .03)), Vector((R.uniform(-.5, .5), R.uniform(-.5, .5), 1)).normalized(), R.uniform(.045, .085), "#2e2e36", R)
    elif kind == "silver":
        c = "#dfe5ee"; s = seam(m, big, A, lean, .19, .040, c, R) + seam(m, big, A, far, .04, .034, c, R) + seam(m, big, A, (.8, .1, .5), .10, .026, c, R); t = seam(m, side, B, low, .04, .034, c, R)
        for p, n in spots(s, R, 6) + spots(t, R, 1): cluster(m, p, n, 5, R.uniform(.11, .16), .017, c, R, sides=4, tex="metal")
        [nugget(m, Vector(p), Vector((0, 0, 1)), .035, c, R) for p in floor]
    elif kind == "gold":
        c = "#f2be28"; s = seam(m, big, A, lean, .18, .046, c, R) + seam(m, big, A, far, .02, .030, c, R); t = seam(m, side, B, low, .03, .036, c, R)
        for p, n in spots(s, R, 7) + spots(t, R, 2): u = n.orthogonal().normalized(); nugget(m, p, n, R.uniform(.055, .080), c, R); nugget(m, p + u * .062, n, .038, shade(c, 1.1), R); nugget(m, p - u * .045 + n.cross(u) * .04, n, .030, shade(c, .9), R)
        [nugget(m, Vector(p), Vector((0, 0, 1)), .034, c, R) for p in floor]
    elif kind in ("cobalt", "verdite"):
        c, tip = ("#7a5cc0", "#b49cf0") if kind == "cobalt" else ("#3d3d60", "#8a8ad0"); s = seam(m, big, A, lean, .18, .070, c, R) + seam(m, big, A, far, .02, .036, c, R); t = seam(m, side, B, low, .03, .050, c, R)
        for i, (p, n) in enumerate(spots(s, R, 6) + spots(t, R, 2)): cluster(m, p, n, 5, R.uniform(.17, .24) if i < 6 else .13, .043 if i < 6 else .031, c, R, tip=tip, sides=6 if kind == "cobalt" else 4)
        [crystal(m, Vector(p) + Vector((0, 0, .02)), Vector((1, .4, .25)).normalized(), .10, .024, c, tip=tip) for p in floor]
    elif kind == "sunsteel":
        c = "#ff9d2a"; H = lambda f: R.choice(("#ffb23c", "#ff8a1e", "#ffd060")); s = seam(m, big, A, lean, .18, .060, c, R, lit=True, pick=H) + seam(m, big, A, far, .00, .034, c, R, lit=True, pick=H); t = seam(m, side, B, low, .03, .046, c, R, lit=True, pick=H)
        for p, n in spots(s, R, 7) + spots(t, R, 2): nugget(m, p, n, R.uniform(.050, .072), "#ffa630", R, "flat", True); m.ball(tuple(p + n * .045), .024, "#fff0b0", mat="glow")
        [nugget(m, Vector(p), Vector((0, 0, 1)), .036, c, R, "flat", True) for p in floor]
    elif kind == "gem":     # no two the same colour
        s = seam(m, big, A, lean, .17, .075, "#e6dcec", R, tex="flat"); s += seam(m, big, A, far, .00, .036, "#e6dcec", R, tex="flat"); t = seam(m, side, B, low, .03, .055, "#e6dcec", R, tex="flat"); C = ("#c43ad0", "#2fb0d8", "#d83a4a", "#c43ad0", "#38b860", "#f0b030", "#c43ad0", "#4a6ae0")
        for i, (p, n) in enumerate(spots(s, R, 6) + spots(t, R, 2)): cluster(m, p, n, 4, R.uniform(.16, .22) if i < 6 else .12, .043 if i < 6 else .032, C[i % 8], R, tip=mix(C[i % 8], "#ffffff", .35))
        [crystal(m, Vector(p) + Vector((0, 0, .02)), Vector((.6, 1, .3)).normalized(), .08, .022, C[i + 1]) for i, p in enumerate(floor)]
    elif kind in ("essence", "fine"):
        c = "#eef2ff"; s = []
        for no, d, w in ((lean, .22, .030), (lean, .08, .045), (far, .06, .026), ((.8, .1, .5), -.02, .022)): s += seam(m, big, A, no, d, w, c, R, .014, "flat", True)
        t = seam(m, side, B, low, .03, .034, c, R, .014, "flat", True)
        if kind == "fine":
            for i, (p, n) in enumerate(spots(s, R, 6) + spots(t, R, 2)): cluster(m, p, n, 4, .15 if i < 6 else .10, .028, "#c4d0f4", R, tip="#ffffff")
        for p, n in spots(s, R, 9 if kind == "essence" else 4): m.ball(tuple(p + n * (.02 if kind == "essence" else .10)), .022, "#ffffff", mat="glow")
    elif kind == "limestone":       # it was all alive once
        for k, d in enumerate((-.10, .02, .13, .25)): seam(m, big, A, (.10, -.12, 1), d, .040, ("#ece6d2", "#b8ad92", "#f2ecda", "#c4b99e")[k], R, .010, "rock", wild=0)
        for d in (-.03, .08): seam(m, side, B, (-.1, .1, 1), d, .034, "#ece6d2", R, .012, "rock", wild=0)
        def ammonite(p, n, r, c):
            M = Matrix.Translation(p) @ _way(n); N = 26; m.loft([[M @ Vector(((q + w * math.cos(b)) * math.cos(a), (q + w * math.cos(b)) * math.sin(a), w * .8 * math.sin(b) + .004)) for b in (i * math.pi / 3 for i in range(6))] for k in range(N) for a, q, w in ((k * .52, r * (.10 + .74 * (k / N) ** 1.2), r * (.06 + .20 * k / N) * (1 if k % 2 else .86)),)], lambda k, i: shade(c, 1.1 if k % 2 else .86), tex="flat")
        up = sorted(((f.calc_center_median(), f.normal.copy(), f.calc_area()) for f in big.faces if f.normal.y < -.35 and f.normal.z > -.1), key=lambda q: -q[2]); [ammonite(Vector(A) + p * 1.035, n, r, "#a89a7a") for (p, n, a), r in zip(up[:2], (.125, .085))]
        for p in floor: stone(m, p, .06, "#ddd5be", R, 7, (1, 1, .8), -.04)
    elif kind == "amber":
        c = "#f0a02a"; s = seam(m, big, A, lean, .17, .050, "#8a5a24", R, tex="flat") + seam(m, big, A, far, .00, .030, "#8a5a24", R, tex="flat"); t = seam(m, side, B, low, .03, .036, "#8a5a24", R, tex="flat")
        for i, (p, n) in enumerate(spots(s, R, 6) + spots(t, R, 2)):
            r = (.105, .080, .090, .070, .085, .065, .060, .050)[i]; m.ball(tuple(p + n * r * .3), r, ("#f0a02a", "#e88a1c", "#f8bc48")[i % 3], (1, 1, .9), 2, tex="flat", lit=True); m.ball(tuple(p + n * r * 1.05 + Vector((-.02, -.02, .03))), r * .20, "#fff0c0", (1, 1, .5), 1, tex="flat")
            if i in (0, 2): q = p + n * r * 1.24; u = n.orthogonal().normalized(); v = n.cross(u); m.ball(tuple(q), .015, "#3a2010", (1.5, 1, .8), 1, tex="flat"); [m._add([q, q + u * .012 * e + v * .034, q + u * .034 * e + v * .026], [(0, 1, 2), (2, 1, 0)], "#7a4a18", tex="flat") for e in (-1, 1)]       # not quick enough
    elif kind == "desert_salt":
        c = "#f6f8f6"; s = seam(m, big, A, (.1, -.1, 1), .16, .070, c, R, tex="snow") + seam(m, big, A, (.1, -.1, 1), .02, .040, c, R, tex="snow"); t = seam(m, side, B, low, .03, .046, c, R, tex="snow")
        for i, (p, n) in enumerate(spots(s, R, 8) + spots(t, R, 2)): z = Vector((0, 0, 1)); q = R.uniform(.09, .15); cube(m, p, z, q, c, R, "snow"); cube(m, p + Vector((q * .45, -q * .3, q * .35)), z, q * .6, "#ffffff", R, "snow"); cube(m, p + Vector((-q * .5, q * .1, -q * .2)), z, q * .5, "#e4eaea", R, "snow")
        [cube(m, Vector(p), Vector((0, 0, 1)), .065, c, R, "snow") for p in floor]
    elif kind == "turquoise":
        c = "#35b8ae"; W = lambda f: R.choice(("#35b8ae", "#4accc0", "#2a9a94", "#6a4030")); s = seam(m, big, A, lean, .18, .085, c, R, tex="flat", pick=W) + seam(m, big, A, far, .00, .046, c, R, tex="flat", pick=W); t = seam(m, side, B, low, .03, .060, c, R, tex="flat", pick=W)
        for p, n in spots(s, R, 7) + spots(t, R, 2): nugget(m, p, n, R.uniform(.055, .080), c, R, "flat"); nugget(m, p + n.orthogonal() * .055, n, .036, "#58d4c6", R, "flat")
        [nugget(m, Vector(p), Vector((0, 0, 1)), .038, c, R, "flat") for p in floor]
    elif kind == "fine_clay":
        for k, d in enumerate((-.08, .06, .19)): seam(m, big, A, (.12, -.16, 1), d, .060, ("#d8a27a", "#e0b08a", "#cc9068")[k], R, .012, "plaster", wild=0)
        seam(m, side, B, low, .03, .060, "#d8a27a", R, .012, "plaster", wild=0)
        for x, y, z, r in ((.16, -.36, .16, .13), (-.24, -.30, .26, .12), (.04, -.02, .66, .14), (.36, -.24, .33, .09), (-.12, -.46, .06, .10)): m.ball((x, y, z), r, ("#d8a27a", "#cf9670")[int(r * 100) % 2], (1.2, 1, .66), 2, .05, tex="plaster")
    elif kind == "starstone":
        c = "#9fb0ff"; s = seam(m, big, A, lean, .18, .040, c, R, lit=True, tex="flat") + seam(m, big, A, far, .02, .028, c, R, lit=True, tex="flat"); t = seam(m, side, B, low, .03, .034, c, R, lit=True, tex="flat")
        for i, (p, n) in enumerate(spots(s, R, 6) + spots(t, R, 2)):        # each a star, half in and half out
            q = p + n * .03; r = .105 if i < 6 else .070; u = n.orthogonal().normalized(); v = n.cross(u); [crystal(m, q - d * .01, d, r, r * .22, c, 4, "#f0f4ff", lit=True) for d in [n] + [(u * math.cos(a) + v * math.sin(a) + n * .25).normalized() for a in (k * 2 * math.pi / 5 for k in range(5))]]; m.ball(tuple(q + n * .02), .022, "#ffffff", mat="glow")
    elif kind == "hoarstone":
        c = "#cfe8f4"; s = seam(m, big, A, lean, .18, .050, c, R, tex="flat") + seam(m, big, A, far, .02, .030, c, R, tex="flat"); t = seam(m, side, B, low, .03, .040, c, R, tex="flat")
        for i, (p, n) in enumerate(spots(s, R, 6) + spots(t, R, 2)): cluster(m, p, n, 5, .17 if i < 6 else .11, .026, "#a8d4ea", R, tip="#ffffff")
        up = max(big.faces, key=lambda f: f.calc_center_median().z + f.normal.z * .1).calc_center_median(); m.ball(tuple(Vector(A) + up), .20, "#f4f8fc", (1.15, .95, .28), 2, .06, tex="snow"); m.ball((.33, -.20, .325), .11, "#f4f8fc", (1.1, .95, .3), 1, .06, tex="snow")
    elif kind == "gloam":           # it holds a bit of yesterday evening
        s = seam(m, big, A, lean, .18, .055, "#8a7ac8", R, tex="flat") + seam(m, big, A, far, .00, .036, "#e8a060", R, tex="flat", lit=True); t = seam(m, side, B, low, .03, .045, "#8a7ac8", R, tex="flat")
        for i, (p, n) in enumerate(spots(s, R, 7) + spots(t, R, 2)): o = i % 3 == 1; cluster(m, p, n, 4, .18 if i < 7 else .11, .032, "#e8a060" if o else "#7a6ab8", R, tip="#ffe0a8" if o else "#b8a8f0", sides=5, lit=o)
        [crystal(m, Vector(p) + Vector((0, 0, .02)), Vector((1, .4, .25)).normalized(), .09, .022, "#7a6ab8", tip="#b8a8f0") for p in floor]
    elif kind == "paydirt":         # mostly dirt. That's why it's called that
        for k, d in enumerate((-.06, .09, .22)): seam(m, big, A, (.1, -.14, 1), d, .055, ("#8a6a42", "#584630", "#94764c")[k], R, .012, "dirt", wild=0)
        for k in range(34):
            f = R.choice([f for f in big.faces if f.normal.z > -.15]); p = f.calc_center_median().lerp(R.choice(f.verts[:]).co, R.uniform(.1, .8)); c = ("#8a8f96", "#a89878", "#e8c040", "#6e6a64", "#4a6fc8", "#b8b0a0", "#e8c040")[k % 7]; nugget(m, Vector(A) + p, f.normal.copy(), R.uniform(.028, .058), c, R, "metal" if c == "#e8c040" else "rock")
        for k in range(12): a = 2.4 * k; q = R.uniform(.44, .58); nugget(m, Vector((math.cos(a) * q, math.sin(a) * q, .015)), Vector((0, 0, 1)), R.uniform(.025, .05), ("#8a8f96", "#a89878", "#e8c040", "#6e6a64")[k % 4], R, "rock")
