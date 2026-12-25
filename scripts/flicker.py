# flicker.py folder [least area in cm2] : models with two faces of different colours in the same place, which flicker through each other. Worst first.
import glob, json, os, struct, sys, collections
import numpy as np
from concurrent.futures import ProcessPoolExecutor
LEAST = float(sys.argv[2]) if len(sys.argv) > 2 else 12.0
def read(path):
    b = open(path, "rb").read(); l = struct.unpack("<I", b[12:16])[0]; j = json.loads(b[20:20+l]); bin_ = b[28+l:]; T = {5121: np.uint8, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}; N = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}
    def acc(i): a = j["accessors"][i]; v = j["bufferViews"][a["bufferView"]]; n = N[a["type"]]; d = np.frombuffer(bin_, T[a["componentType"]], a["count"]*n, v.get("byteOffset", 0)+a.get("byteOffset", 0)).reshape(-1, n).astype(float); return d/(255. if a["componentType"] == 5121 else 65535.) if a.get("normalized") else d
    P = []; C = []
    for m in j["meshes"]:
        for p in m["primitives"]:
            pos = acc(p["attributes"]["POSITION"]); ix = acc(p["indices"]).astype(int).reshape(-1, 3); P.append(pos[ix]); C.append(acc(p["attributes"]["COLOR_0"])[:, :3][ix].mean(1) if "COLOR_0" in p["attributes"] else np.ones((len(ix), 3)))
    return np.concatenate(P), np.concatenate(C)
def cut(A, B):
    """How much of two triangles in a plane overlaps."""
    def area2(p): return sum(p[i][0]*p[(i+1) % len(p)][1]-p[(i+1) % len(p)][0]*p[i][1] for i in range(len(p)))
    if area2(B) < 0: B = B[::-1]
    out = [tuple(p) for p in A]
    for i in range(3):
        a, b = B[i], B[(i+1) % 3]; s = lambda p: (b[0]-a[0])*(p[1]-a[1])-(b[1]-a[1])*(p[0]-a[0]); new = []
        for k in range(len(out)):
            p, q = out[k], out[(k+1) % len(out)]; sp, sq = s(p), s(q)
            if sp >= 0: new.append(p)
            if sp*sq < 0: t = sp/(sp-sq); new.append((p[0]+(q[0]-p[0])*t, p[1]+(q[1]-p[1])*t))
        out = new
        if len(out) < 3: return 0.
    return abs(area2(out))/2
def look(path):
    try: P, C = read(path)
    except Exception as e: return path, -1, str(e)
    n = np.cross(P[:, 1]-P[:, 0], P[:, 2]-P[:, 0]); a = np.linalg.norm(n, axis=1); ok = a > 1e-6; P, C, n, a = P[ok], C[ok], n[ok]/a[ok, None], a[ok]/2; g = collections.defaultdict(list); d = (P[:, 0]*n).sum(1)
    for i in range(len(P)): g[(round(n[i][0], 2), round(n[i][1], 2), round(n[i][2], 2), round(d[i]*500))].append(i)
    bad = 0.; at = None
    for k, l in g.items():
        if len(l) < 2 or len(l) > 900: continue
        w = np.array(k[:3]); u = np.cross(w, [0, 0, 1.] if abs(w[2]) < .9 else [1., 0, 0]); u /= np.linalg.norm(u); v = np.cross(w, u); Q = [[(p@u, p@v) for p in P[i]] for i in l]; lo = [(min(p[0] for p in q), min(p[1] for p in q)) for q in Q]; hi = [(max(p[0] for p in q), max(p[1] for p in q)) for q in Q]
        for x in range(len(l)):
            for y in range(x+1, len(l)):
                if lo[x][0] >= hi[y][0]-1e-4 or lo[y][0] >= hi[x][0]-1e-4 or lo[x][1] >= hi[y][1]-1e-4 or lo[y][1] >= hi[x][1]-1e-4: continue
                if np.abs(C[l[x]]-C[l[y]]).max() < .045: continue
                if abs(d[l[x]]-d[l[y]]) > .0012: continue
                o = cut(Q[x], Q[y])
                if o > 1e-4: bad += o; at = P[l[x]].mean(0).round(2).tolist() if at is None or o > .001 else at
    return path, bad*1e4, at
if __name__ == "__main__":
    F = sorted(glob.glob(sys.argv[1]+"/*.glb"))
    with ProcessPoolExecutor(4) as ex: R = [r for r in ex.map(look, F, chunksize=12)]
    R = sorted([r for r in R if r[1] >= LEAST], key=lambda r: -r[1]); print(len(F), "looked at,", len(R), "with faces in the same place")
    for p, a, w in R: print("%7.0f cm2  %s  at %s" % (a, os.path.basename(p)[:-4], w))
