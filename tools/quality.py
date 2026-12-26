"""Makes sure that nothing in Hearthmoor ever looks or sounds worse than it did.

    python3 tools/quality.py            compares everything with the record. Prints what has got worse and ends with an error if anything has
    python3 tools/quality.py record     adds what is new to the record, and raises it for whatever has got better. It never lowers anything
    python3 tools/quality.py redone NAME...   takes the new figures for something that was redesigned on purpose. Only after looking at
                                        the old one and the new one side by side, and only if the new one is at least as good

The record is tests/quality.json: triangles, corners, bones, movements and picture sizes for every model, the size of every picture,
the length and the rate of every sound, and the settings that decide how the game is drawn."""
import json, os, re, struct, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); BOOK = os.path.join(ROOT, "tests", "quality.json")

def glb(path):
    b = open(path, "rb").read(); n = struct.unpack_from("<I", b, 12)[0]; j = json.loads(b[20:20 + n]); acc = j.get("accessors", []); tris = corners = 0
    for m in j.get("meshes", []):
        for p in m["primitives"]:
            at = acc[p["attributes"]["POSITION"]]["count"]; corners += at; tris += (acc[p["indices"]]["count"] if "indices" in p else at) // 3
    keys = sum(acc[s["input"]]["count"] for a in j.get("animations", []) for s in a["samplers"])
    return {"triangles": tris, "corners": corners, "bones": sum(len(s["joints"]) for s in j.get("skins", [])), "movements": len(j.get("animations", [])), "keys": keys,
        "materials": len(j.get("materials", [])), "pictures": len(j.get("images", []))}

def picture(path):
    from PIL import Image
    with Image.open(path) as im: return {"width": im.width, "height": im.height}

def sound(path):
    b = open(path, "rb").read(); i = b.index(b"\x01vorbis"); ch, rate = struct.unpack_from("<BI", b, i + 11); last = b.rindex(b"OggS")
    secs = struct.unpack_from("<q", b, last + 6)[0] / rate
    return {"channels": ch, "rate": rate, "seconds": round(secs, 1), "bits a second": round(len(b) * 8 / max(secs, 0.05), -2)}

def imports(path):
    s = open(path).read(); out = {}
    for k in ("compress/mode", "compress/lossy_quality", "process/size_limit", "mipmaps/generate", "meshes/generate_lods", "meshes/force_disable_compression"):
        m = re.search(r"^%s=(.*)$" % re.escape(k), s, re.M)
        if m: out[k] = m[1]
    return out

def look():
    now = {}
    for folder, _, files in os.walk(os.path.join(ROOT, "assets")):
        for f in sorted(files):
            p = os.path.join(folder, f); name = os.path.relpath(p, ROOT); kind = f.rsplit(".", 1)[-1]
            d = glb(p) if kind == "glb" else picture(p) if kind in ("png", "webp", "jpg") else sound(p) if kind == "ogg" else None
            if d is None: continue
            if os.path.exists(p + ".import"): d["import"] = imports(p + ".import")
            now[name] = d
    s = open(os.path.join(ROOT, "project.godot")).read(); m = re.search(r"^\[rendering\]\n(.*?)(?=^\[|\Z)", s, re.M | re.S)
    now["project.godot"] = {"drawing": sorted(l for l in m[1].splitlines() if l.strip()) if m else []}
    return now

def worse(old, new):
    out = []
    for k, v in old.items():
        n = new.get(k)
        if isinstance(v, (int, float)):
            slack = 0.9 if k == "bits a second" else 0.98 if k == "seconds" else 1.0
            if n is None or n < v * slack: out.append("%s %s, was %s" % (k, n, v))
        elif n != v: out.append("%s changed: %s, was %s" % (k, n, v))
    return out

if __name__ == "__main__":
    what = sys.argv[1] if len(sys.argv) > 1 else "check"; now = look(); book = json.load(open(BOOK)) if os.path.exists(BOOK) else {}
    if what == "redone":
        for n in sys.argv[2:]:
            hit = [k for k in now if os.path.basename(k).rsplit(".", 1)[0] == n or k == n]
            old = [k for k in book if os.path.basename(k).rsplit(".", 1)[0] == n or k == n]
            if not hit and not old: sys.exit("nothing is called " + n)
            if not hit: [book.pop(k) for k in old]      # something else does its work now
            for k in hit: book[k] = now[k]
    if what == "record":
        for k, d in now.items():
            if k not in book: book[k] = d
            else:
                for q, v in d.items():
                    if q not in book[k] or (isinstance(v, (int, float)) and v > book[k][q]): book[k][q] = v
    if what != "check": open(BOOK, "w").write("{\n" + ",\n".join(json.dumps(k) + ": " + json.dumps(book[k], sort_keys=True) for k in sorted(book)) + "\n}\n")
    bad = {k: (["it has gone"] if k not in now else worse(d, now[k])) for k, d in book.items()}; bad = {k: v for k, v in bad.items() if v}
    for k, v in sorted(bad.items()): print("WORSE", k + ":", "; ".join(v))
    fresh = [k for k in now if k not in book]
    print("%d things checked, %d worse, %d new%s" % (len(book), len(bad), len(fresh), " (run record)" if fresh else "")); sys.exit(1 if bad else 0)
