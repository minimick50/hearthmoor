"""Small low-poly modelling helpers for Blender (bpy). Z is up, units are game tiles."""
import bpy, bmesh, math, random, json, os
from mathutils import Vector, Matrix, Euler

def lin(h):
    h = h.lstrip("#"); c = [int(h[i:i+2], 16)/255 for i in (0, 2, 4)]
    return [x/12.92 if x <= .04045 else ((x+.055)/1.055)**2.4 for x in c]

def shade(h, f):
    h = h.lstrip("#"); return "#" + "".join("%02x" % max(0, min(255, int(int(h[i:i+2], 16)*f))) for i in (0, 2, 4))

def mix(a, b, t):
    a = a.lstrip("#"); b = b.lstrip("#")
    return "#" + "".join("%02x" % int(int(a[i:i+2], 16)*(1-t)+int(b[i:i+2], 16)*t) for i in (0, 2, 4))

def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)

_mats = {}
def material(name):
    if name in bpy.data.materials: return bpy.data.materials[name]
    m = bpy.data.materials.new(name)
    if not m.node_tree: m.use_nodes = True
    nt = m.node_tree; b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    a = nt.nodes.new("ShaderNodeVertexColor"); a.layer_name = "Col"
    nt.links.new(a.outputs["Color"], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = 1.0
    return m

class Mesh:
    """Collects coloured primitives and turns them into one flat-shaded object."""
    def __init__(self, seed=1):
        self.v = []; self.f = []; self.c = []; self.m = []; self.slots = ["vc"]; self.rng = random.Random(seed); self.jit = .06
    def _add(self, verts, faces, col, mat="vc", M=None):
        o = len(self.v)
        for p in verts: self.v.append((M @ Vector(p)) if M else Vector(p))
        if mat not in self.slots: self.slots.append(mat)
        cols = col if isinstance(col, list) else [col]*len(faces)
        for i, f in enumerate(faces):
            self.f.append([o+k for k in f]); k = 1+self.rng.uniform(-self.jit, self.jit)
            self.c.append([min(1, x*k) for x in lin(cols[i % len(cols)])]); self.m.append(self.slots.index(mat))
        return self
    @staticmethod
    def xf(pos=(0,0,0), rot=(0,0,0), scale=(1,1,1)):
        return Matrix.Translation(pos) @ Euler([math.radians(a) for a in rot]).to_matrix().to_4x4() @ Matrix.Diagonal((*scale, 1))
    def box(self, pos, size, col, rot=(0,0,0), top=1.0, mat="vc", topy=None):
        x, y, z = [s/2 for s in size]; t = top; ty = top if topy is None else topy
        V = [(-x,-y,-z),(x,-y,-z),(x,y,-z),(-x,y,-z),(-x*t,-y*ty,z),(x*t,-y*ty,z),(x*t,y*ty,z),(-x*t,y*ty,z)]
        F = [(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)]
        return self._add(V, F, col, mat, self.xf(pos, rot))
    def cyl(self, pos, r1, r2, h, col, n=6, rot=(0,0,0), mat="vc", scale=(1,1,1), base=False):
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
        return self._add(V, F, col, mat, self.xf(pos, rot, scale))
    def ball(self, pos, r, col, scale=(1,1,1), sub=1, rough=0.0, rot=(0,0,0), mat="vc"):
        bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=r); bm.verts.ensure_lookup_table()
        V = [v.co * (1+self.rng.uniform(-rough, rough)) for v in bm.verts]; F = [tuple(v.index for v in f.verts) for f in bm.faces]; bm.free()
        return self._add(V, F, col, mat, self.xf(pos, rot, scale))
    def poly(self, pts, thick, col, axis="y", pos=(0,0,0), rot=(0,0,0), mat="vc"):
        """Extrudes a 2D outline (x,z) by `thick` along y. Outline goes counter-clockwise seen from -y."""
        n = len(pts); t = thick/2
        V = [(x,-t,z) for x, z in pts]+[(x,t,z) for x, z in pts]
        F = [tuple(range(n)), tuple(reversed(range(n, 2*n)))]+[(i, n+i, n+(i+1)%n, (i+1)%n) for i in range(n)]
        return self._add(V, F, col, mat, self.xf(pos, rot))
    def lathe(self, prof, col, n=8, pos=(0,0,0), rot=(0,0,0), scale=(1,1,1), mat="vc"):
        """Spins a profile of (radius, z) points."""
        V = []; F = []; C = []; cols = col if isinstance(col, list) else [col]*(len(prof)-1)
        for r, z in prof:
            for i in range(n):
                a = 2*math.pi*(i+.5)/n; V.append((math.cos(a)*r, math.sin(a)*r, z))
        for k in range(len(prof)-1):
            for i in range(n):
                j = (i+1) % n; F.append((k*n+i, k*n+j, (k+1)*n+j, (k+1)*n+i)); C.append(cols[k % len(cols)])
        F.append(tuple(reversed(range(n)))); C.append(cols[0]); L = (len(prof)-1)*n; F.append(tuple(range(L, L+n))); C.append(cols[-1])
        return self._add(V, F, C, mat, self.xf(pos, rot, scale))
    def ring(self, pos, R, r, col, n=10, k=4, rot=(0,0,0), arc=1.0, scale=(1,1,1), mat="vc"):
        V = []; F = []; N = n if arc >= 1 else n+1
        for i in range(N):
            a = 2*math.pi*arc*i/n
            for j in range(k):
                b = 2*math.pi*(j+.5)/k; q = R+math.cos(b)*r; V.append((math.cos(a)*q, math.sin(a)*q, math.sin(b)*r))
        for i in range(n):
            i2 = (i+1) % N
            for j in range(k):
                j2 = (j+1) % k; F.append((i*k+j, i2*k+j, i2*k+j2, i*k+j2))
        return self._add(V, F, col, mat, self.xf(pos, rot, scale))
    def obj(self, name, parent=None, loc=(0,0,0), coll=None):
        me = bpy.data.meshes.new(name); me.from_pydata([tuple(v) for v in self.v], [], self.f)
        for s in self.slots: me.materials.append(material(s))
        at = me.color_attributes.new("Col", "FLOAT_COLOR", "CORNER")
        for p, c, m in zip(me.polygons, self.c, self.m):
            p.material_index = m; p.use_smooth = False
            for li in p.loop_indices: at.data[li].color = (*c, 1)
        me.color_attributes.active_color = at; me.color_attributes.render_color_index = 0
        used = {p.material_index for p in me.polygons}
        if 0 not in used and len(self.slots) > 1:
            me.materials.pop(index=0)
        me.validate(); ob = bpy.data.objects.new(name, me); (coll or bpy.context.scene.collection).objects.link(ob)
        ob.location = loc
        if parent: ob.parent = parent
        return ob

def empty(name, parent=None, loc=(0,0,0)):
    o = bpy.data.objects.new(name, None); bpy.context.scene.collection.objects.link(o); o.location = loc
    if parent: o.parent = parent
    return o

def export(objs, path):
    bpy.ops.object.select_all(action="DESELECT")
    def sel(o):
        o.select_set(True)
        for c in o.children: sel(c)
    for o in objs: sel(o)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_yup=True, export_animations=False,
        export_vertex_color="ACTIVE", export_texcoords=False, export_apply=False, export_skins=False, export_morph=False)
