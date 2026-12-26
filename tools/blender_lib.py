"""Small low-poly modelling helpers for Blender (bpy). Z is up, units are game tiles.
Every mesh gets three things without asking: a texture chosen from its colour, smooth shading on curved parts, and soft
shadows baked into its vertex colours."""
import bpy, bmesh, math, random, json, os
from mathutils import Vector, Matrix, Euler
from mathutils.bvhtree import BVHTree

# The order here is the order of LAYERS in make_textures.py. The number is how many tiles one repeat of the texture covers.
LAYERS = dict(flat=1, plaster=2, planks=1, grain=1, ashlar=1, rubble=1.5, brick=1, rooftile=1.5, slate=1.5, thatch=1.5, bark=1, leaves=1.1, metal=1, cloth=.8, mail=.42, rock=1.5,
              grass=2, dirt=2, cobble=2, sand=2, snow=2, boards=1, flags=2, fur=.8, scales=.7, straw=1, track=2, willow=1)
LAYER_ID = {n: i for i, n in enumerate(LAYERS)}
GRAIN = {"planks", "grain", "boards", "metal"}      # these run along the longest edge of a face
_tex = {}
def dye(h, t):
    """Every face painted in colour h, or a shade of it, gets texture t."""
    _tex[h.lower()] = t; return h

def lin(h):
    h = h.lstrip("#"); c = [int(h[i:i+2], 16)/255 for i in (0, 2, 4)]
    return [x/12.92 if x <= .04045 else ((x+.055)/1.055)**2.4 for x in c]

def _keep(out, *src):
    for h in src:
        t = _tex.get("#"+h.lstrip("#").lower())
        if t: _tex.setdefault(out, t); break
    return out

def shade(h, f):
    k = h.lstrip("#"); return _keep("#" + "".join("%02x" % max(0, min(255, int(int(k[i:i+2], 16)*f))) for i in (0, 2, 4)), h)

def mix(a, b, t):
    p = a.lstrip("#"); q = b.lstrip("#")
    return _keep("#" + "".join("%02x" % int(int(p[i:i+2], 16)*(1-t)+int(q[i:i+2], 16)*t) for i in (0, 2, 4)), a, b)

def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)

def material(name):
    if name in bpy.data.materials: return bpy.data.materials[name]
    m = bpy.data.materials.new(name)
    if not m.node_tree: m.use_nodes = True
    nt = m.node_tree; b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    a = nt.nodes.new("ShaderNodeVertexColor"); a.layer_name = "Col"
    nt.links.new(a.outputs["Color"], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = 1.0
    return m

def _dome(n):
    """n directions spread over the half sphere above +z, more of them near the top."""
    out = []
    for i in range(n):
        u = (i+.5)/n; r = math.sqrt(u); a = i*2.399963; out.append(Vector((r*math.cos(a), r*math.sin(a), math.sqrt(1-u))))
    return out
DOME = _dome(28)

class Mesh:
    """Collects coloured primitives and turns them into one object. lit faces get no baked shadow. ghost faces cast none: use it for
    belts, trims and anything else that lies flat on another surface."""
    def __init__(self, seed=1):
        self.v = []; self.f = []; self.c = []; self.m = []; self.t = []; self.uv = []; self.w = []; self.lit = []; self.ghosts = []; self.slots = ["vc"]; self.rng = random.Random(seed)
        self.jit = .035          # how much neighbouring faces differ in brightness
        self.bone = None         # (bone, bone, weight of the first) given to new vertices
        self.smooth = 62         # edges sharper than this many degrees stay sharp
        self.ao = .72; self.aod = .5; self.ground = True      # strength and reach of baked shadows, and whether the model stands on the floor
        self.grad = (.93, 1.05)  # brightness at the bottom and at the top
        self.share = False       # corners where faces meet smoothly get one shadow between them, which takes much less room
        self.cut = 0             # split faces with longer edges than this, so baked shadows have somewhere to go
        self.tex = None          # texture for everything that has no texture of its own
    def _uv(self, P, t, off=(0, 0)):
        """Lays the texture on a face: courses of stone stay level, wood grain follows the longest edge."""
        if t == "flat": return [(0, 0)]*len(P)      # it has no pattern, so every corner can look at the same spot of it, and corners that agree are stored once
        n = Vector((0, 0, 0))
        for i in range(1, len(P)-1): n += (P[i]-P[0]).cross(P[i+1]-P[0])
        if n.length < 1e-9: return [(0, 0)]*len(P)
        n.normalize()
        if t in GRAIN: e = max(((P[(i+1) % len(P)]-P[i]) for i in range(len(P))), key=lambda d: d.length); u = (e-n*e.dot(n))
        else: u = Vector((0, 0, 1)).cross(n) if abs(n.z) < .95 else Vector((1, 0, 0))
        if u.length < 1e-6: u = Vector((1, 0, 0)).cross(n)
        u.normalize(); w = n.cross(u); s = LAYERS[t]; o = (0, 0)
        if t in GRAIN: o = (off[0], off[1] if t in ("grain", "metal") else 0)
        return [(p.dot(u)/s+o[0], p.dot(w)/s+o[1]) for p in P]
    def _add(self, verts, faces, col, mat="vc", M=None, tex=None, bones=None, uvs=None, lit=False, ghost=False):
        o = len(self.v)
        for i, p in enumerate(verts): self.v.append((M @ Vector(p)) if M else Vector(p)); self.w.append(bones[i] if bones else self.bone)
        if mat not in self.slots: self.slots.append(mat)
        cols = col if isinstance(col, list) else [col]*len(faces); off = (self.rng.random(), self.rng.random())
        for i, f in enumerate(faces):
            g = [o+k for k in f]; h = cols[i % len(cols)]; t = tex or _tex.get(h.lower()) or self.tex or "flat"; k = 1+self.rng.uniform(-self.jit, self.jit)
            self.f.append(g); self.c.append([min(1, x*k) for x in lin(h)]); self.m.append(self.slots.index(mat)); self.lit.append(lit); self.ghosts.append(ghost); self.t.append(LAYER_ID[t]); self.uv.append(uvs[i] if uvs else self._uv([self.v[a] for a in g], t, off))
        return self
    def soft(self):
        """For small plants, when they're finished: the game draws them with the grass (tuft.gdshader), so they sway and have no ink round them."""
        i = self.slots.index("vc"); self.slots[i] = "tuft"
        for k, f in enumerate(self.f):
            if self.m[k] == i: self.uv[k] = [(0, self.v[a].z) for a in f]
        return self
    @staticmethod
    def xf(pos=(0,0,0), rot=(0,0,0), scale=(1,1,1)):
        return Matrix.Translation(pos) @ Euler([math.radians(a) for a in rot]).to_matrix().to_4x4() @ Matrix.Diagonal((*scale, 1))
    def box(self, pos, size, col, rot=(0,0,0), top=1.0, mat="vc", topy=None, tex=None, lit=False, ghost=False):
        x, y, z = [s/2 for s in size]; t = top; ty = top if topy is None else topy
        V = [(-x,-y,-z),(x,-y,-z),(x,y,-z),(-x,y,-z),(-x*t,-y*ty,z),(x*t,-y*ty,z),(x*t,y*ty,z),(-x*t,y*ty,z)]
        F = [(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)]
        return self._add(V, F, col, mat, self.xf(pos, rot), tex, lit=lit, ghost=ghost)
    def cyl(self, pos, r1, r2, h, col, n=6, rot=(0,0,0), mat="vc", scale=(1,1,1), base=False, tex=None, lit=False):
        """Cylinder or cone. pos is the centre, or the bottom when base=True."""
        z0 = 0 if base else -h/2; V = []; F = []
        for r, z in ((r1, z0), (r2, z0+h)):
            for i in range(n):
                a = 2*math.pi*(i+.5)/n; V.append((math.cos(a)*r, math.sin(a)*r, z))
        F.append(tuple(reversed(range(n))))
        if r2 > 1e-4: F.append(tuple(range(n, 2*n)))
        for i in range(n):
            j = (i+1) % n
            F.append((i, j, n+j, n+i) if r2 > 1e-4 else (i, j, n+i))
        return self._add(V, F, col, mat, self.xf(pos, rot, scale), tex, lit=lit)
    def ball(self, pos, r, col, scale=(1,1,1), sub=1, rough=0.0, rot=(0,0,0), mat="vc", tex=None, lit=False):
        bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=r); bm.verts.ensure_lookup_table()
        V = [v.co * (1+self.rng.uniform(-rough, rough)) for v in bm.verts]; F = [tuple(v.index for v in f.verts) for f in bm.faces]; bm.free()
        return self._add(V, F, col, mat, self.xf(pos, rot, scale), tex, lit=lit)
    def poly(self, pts, thick, col, axis="y", pos=(0,0,0), rot=(0,0,0), mat="vc", tex=None):
        """Extrudes a 2D outline (x,z) by `thick` along y. Outline goes counter-clockwise seen from -y."""
        n = len(pts); t = thick/2
        V = [(x,-t,z) for x, z in pts]+[(x,t,z) for x, z in pts]
        F = [tuple(range(n)), tuple(reversed(range(n, 2*n)))]+[(i, n+i, n+(i+1)%n, (i+1)%n) for i in range(n)]
        return self._add(V, F, col, mat, self.xf(pos, rot), tex)
    def lathe(self, prof, col, n=8, pos=(0,0,0), rot=(0,0,0), scale=(1,1,1), mat="vc", tex=None):
        """Spins a profile of (radius, z) points."""
        V = []; F = []; C = []; cols = col if isinstance(col, list) else [col]*(len(prof)-1)
        for r, z in prof:
            for i in range(n):
                a = 2*math.pi*(i+.5)/n; V.append((math.cos(a)*r, math.sin(a)*r, z))
        for k in range(len(prof)-1):
            for i in range(n):
                j = (i+1) % n; F.append((k*n+i, k*n+j, (k+1)*n+j, (k+1)*n+i)); C.append(cols[k % len(cols)])
        F.append(tuple(reversed(range(n)))); C.append(cols[0]); L = (len(prof)-1)*n; F.append(tuple(range(L, L+n))); C.append(cols[-1])
        return self._add(V, F, C, mat, self.xf(pos, rot, scale), tex)
    def flame(self, pos, r, h, seed=0):
        """One tongue of fire: three skins, red, orange and nearly white. The game makes it move (fire.gdshader)."""
        for k,(rr,hh,c) in enumerate(((1.0,1.0,"#ff5a14"),(.68,.74,"#ff9a22"),(.38,.48,"#ffe27a"))):
            self.lathe([(r*rr*.55,.01*k),(r*rr,h*hh*.2),(r*rr*.82,h*hh*.42),(r*rr*.4,h*hh*.74),(.004,h*hh)],c,7,pos=(pos[0],pos[1]-.012*k,pos[2]),mat="fire",rot=(0,0,seed*40))
        return self
    def ring(self, pos, R, r, col, n=10, k=4, rot=(0,0,0), arc=1.0, scale=(1,1,1), mat="vc", tex=None):
        V = []; F = []; N = n if arc >= 1 else n+1
        for i in range(N):
            a = 2*math.pi*arc*i/n
            for j in range(k):
                b = 2*math.pi*(j+.5)/k; q = R+math.cos(b)*r; V.append((math.cos(a)*q, math.sin(a)*q, math.sin(b)*r))
        for i in range(n):
            i2 = (i+1) % N
            for j in range(k):
                j2 = (j+1) % k; F.append((i*k+j, i2*k+j, i2*k+j2, i*k+j2))
        return self._add(V, F, col, mat, self.xf(pos, rot, scale), tex)
    def loft(self, rings, col, mat="vc", M=None, tex=None, bones=None, caps=(True, True), closed=True, ghost=False, lit=False):
        """Skin over a row of rings with the same number of points. This is how limbs, bodies, hulls and trunks are made.
        col is one colour, one per band, or a function (band, side) -> colour. bones has one entry per ring, or a list with one per point."""
        n = len(rings[0]); V = [p for r in rings for p in r]; F = []; C = []; m = n if closed else n-1
        pick = col if callable(col) else (lambda k, i: col[k % len(col)] if isinstance(col, list) else col)
        for k in range(len(rings)-1):
            for i in range(m): j = (i+1) % n; F.append((k*n+i, k*n+j, (k+1)*n+j, (k+1)*n+i)); C.append(pick(k, i))
        if closed and caps[0]: F.append(tuple(reversed(range(n)))); C.append(pick(0, 0))
        if closed and caps[1]: L = (len(rings)-1)*n; F.append(tuple(range(L, L+n))); C.append(pick(len(rings)-2, 0))
        return self._add(V, F, C, mat, M, tex, [(bones[k][i] if isinstance(bones[k], list) else bones[k]) for k in range(len(rings)) for i in range(n)] if bones else None, ghost=ghost, lit=lit)
    def _bake(self, me):
        """Darkens corners that other parts, or the floor, close in on. It is what makes parts look joined together."""
        vs = [v.co.copy() for v in me.vertices]; ghosts = self.ghosts if not self.cut else [False]*len(me.polygons); tree = BVHTree.FromPolygons(vs, [tuple(p.vertices) for p in me.polygons if not ghosts[p.index]], epsilon=0.0); at = me.color_attributes["Col"].data; d = self.aod
        zs = [v.z for v in vs]; lo = min(zs); hi = max(zs); lo0 = 0.0 if self.ground else lo; done = {}; nm = me.corner_normals
        skip = self.lit if not self.cut else [False]*len(me.polygons)
        for p in me.polygons:
            if skip[p.index]: continue
            for li in p.loop_indices:
                vi = me.loops[li].vertex_index; n = nm[li].vector.copy(); c = p.center; key = (vi, round(n.x, 2), round(n.y, 2), round(n.z, 2), -1 if self.share else p.index if len(p.vertices) > 0 and self.ao > 0 and me.polygons[p.index].area > .5 else 0)
                if key not in done:
                    o = vs[vi]+(c-vs[vi])*.06+n*.012; q = n.to_track_quat("Z", "Y"); s = 0.0
                    for r in DOME:
                        r = q @ r; hit = tree.ray_cast(o, r, d)
                        k = 1-hit[3]/d if hit[0] is not None else 0
                        if self.ground and r.z < -1e-4:
                            g = max(0, o.z-0.0)/-r.z
                            if g < d: k = max(k, (1-g/d)*.8)
                        s += k
                    done[key] = max(.25, 1.05-self.ao*s/len(DOME)*1.6)
                z = (vs[vi].z-lo0)/max(.001, hi-lo0); k = done[key]*(self.grad[0]+(self.grad[1]-self.grad[0])*max(0, min(1, z))); col = at[li].color; k = k**1.45
                at[li].color = (min(1, col[0]*k), min(1, col[1]*k), min(1, col[2]*k), 1)
    @staticmethod
    def _outward(me):
        """Turns every closed shape the right way out, however its points were listed. A shape that is inside out gets no sunlight."""
        bm = bmesh.new(); bm.from_mesh(me); seen = set(); shut = []
        for f in bm.faces:
            if f.index in seen: continue
            todo = [f]; seen.add(f.index); isle = []
            while todo:
                g = todo.pop(); isle.append(g)
                for e in g.edges:
                    for h in e.link_faces:
                        if h.index not in seen: seen.add(h.index); todo.append(h)
            if all(len(e.link_faces) == 2 for g in isle for e in g.edges): shut += isle
        if shut: bmesh.ops.recalc_face_normals(bm, faces=shut); bm.to_mesh(me)
        bm.free()
    @staticmethod
    def _apart(me, half=0, card=.0015):
        """Two faces in the same place flicker through each other. The smaller of them (or of two alike, the later) comes out by the thickness of a card. Layers that already lie one over the other keep their order and their distance."""
        me.calc_loop_triangles(); near = {}; tri = {}
        for p in me.polygons:
            if p.area > 1e-6: n = p.normal; near.setdefault((round(n.x, 2), round(n.y, 2), round(n.z, 2), round(n.dot(p.center)*500+half)), []).append(p.index)
        near = {k: l for k, l in near.items() if len(l) > 1}; mine = {i for l in near.values() for i in l}
        for t in me.loop_triangles:
            if t.polygon_index in mine: tri.setdefault(t.polygon_index, []).append([me.vertices[v].co for v in t.vertices])
        def over(A, B):
            side = lambda a, b, p: (b[0]-a[0])*(p[1]-a[1])-(b[1]-a[1])*(p[0]-a[0]); out = A; B = B if side(*B) > 0 else B[::-1]
            for i in range(3):
                a, b = B[i], B[(i+1) % 3]; new = []
                for k in range(len(out)):
                    p, q = out[k], out[(k+1) % len(out)]; x, y = side(a, b, p), side(a, b, q)
                    if x >= 0: new.append(p)
                    if x*y < 0: new.append((p[0]+(q[0]-p[0])*x/(x-y), p[1]+(q[1]-p[1])*x/(x-y)))
                out = new
                if len(out) < 3: return 0
            return abs(sum(out[i][0]*out[(i+1) % len(out)][1]-out[(i+1) % len(out)][0]*out[i][1] for i in range(len(out))))/2
        shift = {}
        for l in near.values():
            n = me.polygons[l[0]].normal; u = n.orthogonal().normalized(); v = n.cross(u); F = {i: [[(c.dot(u), c.dot(v)) for c in t] for t in tri[i]] for i in l}
            box = {i: (min(p[0] for t in f for p in t), min(p[1] for t in f for p in t), max(p[0] for t in f for p in t), max(p[1] for t in f for p in t)) for i, f in F.items()}; high = {}
            D = {i: n.dot(me.polygons[i].center) for i in l}
            for i in sorted(l, key=lambda i: (round(D[i]*2500), -math.floor(math.log(me.polygons[i].area)/math.log(1.5)), i)):
                high[i] = D[i]
                for j in list(high)[:-1]:
                    gap = max(D[i]-D[j], card)
                    if high[i] >= high[j]+gap-1e-6 or box[i][0] >= box[j][2]-1e-4 or box[j][0] >= box[i][2]-1e-4 or box[i][1] >= box[j][3]-1e-4 or box[j][1] >= box[i][3]-1e-4: continue
                    if sum(over(s, t) for s in F[i] for t in F[j]) > 2e-5: high[i] = high[j]+gap
            for i, h in high.items():
                if h > D[i]+1e-6:
                    for k in me.polygons[i].vertices: shift.setdefault(k, {})[tuple(round(x, 2) for x in n)] = n*min(h-D[i], .02)
        for k, d in shift.items(): me.vertices[k].co += sum(d.values(), Vector())
        return len(shift)
    def obj(self, name, parent=None, loc=(0,0,0), coll=None, rig=None):
        me = bpy.data.meshes.new(name); me.from_pydata([tuple(v) for v in self.v], [], self.f)
        for s in self.slots: me.materials.append(material(s))
        at = me.color_attributes.new("Col", "FLOAT_COLOR", "CORNER"); u1 = me.uv_layers.new(name="UVMap"); u2 = me.uv_layers.new(name="Layer")
        for p, c, m, t, uv in zip(me.polygons, self.c, self.m, self.t, self.uv):
            p.material_index = m; p.use_smooth = self.smooth > 0
            for li, q in zip(p.loop_indices, uv): at.data[li].color = (*c, 1); u1.data[li].uv = q; u2.data[li].uv = ((t+.5)/32, .5)
        self._outward(me)
        if rig is None: self._apart(me); self._apart(me, .5)
        if self.cut:
            bm = bmesh.new(); bm.from_mesh(me)
            for _ in range(4):
                e = [x for x in bm.edges if x.calc_length() > self.cut]
                if not e: break
                bmesh.ops.subdivide_edges(bm, edges=e, cuts=1, use_grid_fill=True)
            bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4]); bm.to_mesh(me); bm.free()
        if self.smooth: me.set_sharp_from_angle(angle=math.radians(self.smooth))
        if self.ao: self._bake(me)
        me.color_attributes.active_color = me.color_attributes["Col"]; me.color_attributes.render_color_index = 0
        used = {p.material_index for p in me.polygons}
        if 0 not in used and len(self.slots) > 1: me.materials.pop(index=0)
        me.validate(); ob = bpy.data.objects.new(name, me); (coll or bpy.context.scene.collection).objects.link(ob)
        ob.location = loc
        if parent: ob.parent = parent
        if rig:
            ob.parent = rig; md = ob.modifiers.new("rig", "ARMATURE"); md.object = rig; gs = {}
            for i, w in enumerate(self.w):
                for b, k in ([(w, 1.0)] if isinstance(w, str) else [(w[0], w[2]), (w[1], 1-w[2])]):
                    if k <= 0.001: continue
                    if b not in gs: gs[b] = ob.vertex_groups.new(name=b)
                    gs[b].add([i], k, "ADD")
        return ob
    def tris(self): return sum(len(f)-2 for f in self.f)

def oval(c, rx, ry, n=8, sq=2.0, tilt=(0,0,0), back=None, start=.5):
    """A ring of n points round c. sq above 2 makes it squarer. back gives the far side (+y) its own depth."""
    out = []; R = Euler([math.radians(a) for a in tilt]).to_matrix() if any(tilt) else None
    for i in range(n):
        a = 2*math.pi*(i+start)/n; x, y = math.cos(a), math.sin(a); k = (abs(x)**sq+abs(y)**sq)**(-1/sq) if sq != 2 else 1; p = Vector((x*k*rx, y*k*(back if back is not None and y > 0 else ry), 0))
        out.append(Vector(c)+(R @ p if R else p))
    return out

def rig(bones):
    """bones: name -> (parent, (x, y, z)). Every bone points the same way, so its turning axes are the world's axes in the game."""
    ar = bpy.data.armatures.new("rig"); ob = bpy.data.objects.new("rig", ar); bpy.context.scene.collection.objects.link(ob); bpy.context.view_layer.objects.active = ob; ob.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    for n, (p, at) in bones.items():
        b = ar.edit_bones.new(n); b.head = at; b.tail = (at[0], at[1], at[2]+.12); b.roll = 0
        if p: b.parent = ar.edit_bones[p]
    bpy.ops.object.mode_set(mode="OBJECT"); return ob

def empty(name, parent=None, loc=(0,0,0)):
    o = bpy.data.objects.new(name, None); bpy.context.scene.collection.objects.link(o); o.location = loc
    if parent: o.parent = parent
    return o

def export(objs, path, skins=False):
    bpy.ops.object.select_all(action="DESELECT")
    def sel(o):
        o.select_set(True)
        for c in o.children: sel(c)
    for o in objs: sel(o)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_yup=True, export_animations=False,
        export_vertex_color="ACTIVE", export_texcoords=True, export_normals=True, export_apply=False, export_skins=skins, export_morph=False, export_rest_position_armature=True)

def tube(path, radii, n=8, sq=2.0, side=(0, 1, 0), start=.5):
    """Rings along a path. Each radius is a number, or (across, front to back)."""
    out = []; P = [Vector(p) for p in path]
    for k, c in enumerate(P):
        t = (P[min(k+1, len(P)-1)]-P[max(k-1, 0)]).normalized(); a = Vector(side); a = (a-t*a.dot(t)).normalized(); b = a.cross(t); r = radii[k]; rx, ry = r if isinstance(r, (tuple, list)) else (r, r); pts = []
        for i in range(n):
            g = 2*math.pi*(i+start)/n; x, y = math.cos(g), math.sin(g); f = (abs(x)**sq+abs(y)**sq)**(-1/sq) if sq != 2 else 1; pts.append(c+b*(x*f*rx)+a*(y*f*ry))
        out.append(pts)
    return out
def bend(pts, k=3):
    """The same points with k steps between each two, along a smooth curve."""
    P = [Vector(p) for p in pts]; P = [P[0]*2-P[1]]+P+[P[-1]*2-P[-2]]; out = []
    for a, b, c, d in zip(P, P[1:], P[2:], P[3:]):
        for i in range(k): t = i/k; out.append(tuple(((b*2)+(c-a)*t+(a*2-b*5+c*4-d)*t*t+(b*3-a-c*3+d)*t**3)*.5))
    return out+[tuple(P[-2])]
def ease(rs, k=3): return [rs[i]+(rs[i+1]-rs[i])*j/k for i in range(len(rs)-1) for j in range(k)]+[rs[-1]]
