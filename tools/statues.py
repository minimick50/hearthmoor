"""People and animals in stone and glass. A figure is made of the parts in build_people, dressed, put in a pose and left there; an animal is
one of the animals of the game, standing still. Everything is one colour, with the light and dark of the parts it was made of.
A pose turns bones by degrees about x, y and z. An arm hangs down when nothing is said: -90 about x holds it out in front, and y takes it out to
the side (minus for the left arm, plus for the right)."""
import math
import bpy
from mathutils import Matrix, Vector, Euler
from blender_lib import *
import build_people as BP

def turned(a): return Euler([math.radians(k) for k in a], "XYZ").to_matrix().to_4x4()
def frames(pose):
    """Where every bone has got to, as something to put a point of the standing body through."""
    T = {}
    for b, (p, at) in BP.BONES.items():
        L = Matrix.Translation(at) @ turned(pose.get(b, (0, 0, 0))) @ Matrix.Translation(-Vector(at)); T[b] = (T[p] if p else Matrix()) @ L
    return T
def place(at=(0, 0, 0), turn=0, scale=1.0): return Matrix.Translation(at) @ Matrix.Rotation(math.radians(turn), 4, "Z") @ Matrix.Scale(scale, 4)
def tone(col, dark, lum): return mix(dark or shade(col, .60), col, min(1, max(0, lum*1.12-.12)))
def plain(tex, f):
    """Bare stone and glass have no pattern, so every corner can look at the same spot of it. Corners that agree are stored once."""
    return [[(0, 0)]*len(f)] if tex == "flat" else None
def merge(m, q, X, col=None, tex="flat", bones=None, dark=None):
    """Adds another model to m. With a colour, only how light each face was is kept."""
    vs = []
    for i, p in enumerate(q.v):
        if bones is None: vs.append(X @ p); continue
        w = q.w[i] or "chest"; vs.append(X @ (bones[w] @ p if isinstance(w, str) else (bones[w[0]] @ p)*w[2]+(bones[w[1]] @ p)*(1-w[2])))
    for f, c in zip(q.f, q.c):
        lum = min(1.0, max(.02, .30*c[0]+.59*c[1]+.11*c[2]))**.45
        m._add([vs[k] for k in f], [tuple(range(len(f)))], tone(col, dark, lum) if col else "#%02x%02x%02x" % tuple(int(255*min(1, k)**(1/2.2)) for k in c), tex=tex, uvs=plain(tex, f))
def weld(m, start=0):
    """Faces that were added one by one share their corners again, so that they are shaded smoothly."""
    seen = {}; to = {}; v = m.v[:start]; w = m.w[:start]
    for i in range(start, len(m.v)):
        k = tuple(round(c, 5) for c in m.v[i])
        if k not in seen: seen[k] = len(v); v.append(m.v[i]); w.append(m.w[i])
        to[i] = seen[k]
    m.v = v; m.w = w; m.f = [[to.get(k, k) for k in f] for f in m.f]
def figure(m, wear, pose, col, at=(0, 0, 0), turn=0, scale=1.0, tex="flat", hold=None, dark=None):
    """hold(q, side) draws what's in a hand, beside the hand of somebody who is standing with their arms down."""
    T = frames(pose); X = place(at, turn, scale); start = len(m.v); was = m.jit; m.jit = 0; m.share = True    # faces that differ a little can share no corners
    for n in wear.split():
        q = BP.M(); BP.PARTS[n](q); merge(m, q, X, col, tex, T, dark)
    weld(m, start); m.jit = was
    for s, x in (("R", -1), ("L", 1)):
        if not hold: break
        q = Mesh(3); hold(q, x); merge(m, q, X @ T["hand"+s], None, tex)
    return lambda bone, p: X @ T[bone] @ Vector(p)
def animal(m, make, col, at=(0, 0, 0), turn=0, scale=1.0, tex="flat", pose=None, dark=None):
    before = set(bpy.data.objects); make(); new = [o for o in bpy.data.objects if o not in before]; X = place(at, turn, scale); start = len(m.v); was = m.jit; m.jit = 0; m.share = True
    for o in new:
        if pose and o.name.split(".")[0] in pose: o.rotation_euler = [math.radians(k) for k in pose[o.name.split(".")[0]]]
    bpy.context.view_layer.update()
    for o in new:
        if o.type != "MESH": continue
        c = o.data.color_attributes[0].data
        for p in o.data.polygons:
            r = [c[k].color for k in p.loop_indices]; lum = min(1, max(.02, sum(.30*k[0]+.59*k[1]+.11*k[2] for k in r)/len(r)))**.45
            m._add([X @ o.matrix_world @ o.data.vertices[k].co for k in p.vertices], [tuple(range(len(p.vertices)))], tone(col, dark, lum), tex=tex, uvs=plain(tex, p.vertices))
    for o in new: bpy.data.objects.remove(o)
    weld(m, start); m.jit = was
