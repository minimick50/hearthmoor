"""Packs the imported models again before a build. Godot squeezes them in pieces of 4 KB, which is quick to make and packs badly. As one piece, and with
more effort, they take a sixth less room, load a little faster, and are the same to the last bit: every file is opened again and compared before it's kept.
Run it from the project after everything has been imported: python3 tools/squeeze.py     Needs the Python zstandard module.
What has been done is left alone the next time, and a model that's imported again is done again."""
import concurrent.futures, glob, hashlib, os, struct, sys
import zstandard

def unpack(b):
    mode, size, total = struct.unpack("<III", b[4:16]); n = total // size + 1; at = 16 + 4 * n; out = []
    for i, s in enumerate(struct.unpack("<%dI" % n, b[16:at])):
        want = size if i < n - 1 else total % size
        if want: out.append(zstandard.ZstdDecompressor().decompress(b[at:at + s], max_output_size=want))
        at += s
    assert mode == 2 and b[at:] == b"RSCC"
    return b"".join(out), size

def pack(raw):
    one = zstandard.ZstdCompressor(level=19).compress(raw)
    return b"RSCC" + struct.pack("<IIII", 2, len(raw) + 1, len(raw), len(one)) + one + b"RSCC"

def squeeze(path):
    b = open(path, "rb").read()
    if b[:4] != b"RSCC": return len(b), len(b)
    raw, size = unpack(b)
    if size != 4096: return len(b), len(b)
    c = pack(raw)
    if len(c) >= len(b) or unpack(c)[0] != raw: return len(b), len(b)
    # Godot imports a file again if what's there isn't what it wrote, so it's told what that is now.
    note = path.rsplit(".", 1)[0] + ".md5"; s = open(note).read(); old = hashlib.md5(b).hexdigest()
    if old not in s: return len(b), len(b)
    open(path + ".new", "wb").write(c); os.replace(path + ".new", path); open(note, "w").write(s.replace(old, hashlib.md5(c).hexdigest()))
    return len(b), len(c)

if __name__ == "__main__":
    files = sorted(glob.glob(".godot/imported/*.scn"))
    with concurrent.futures.ProcessPoolExecutor() as pool: r = list(pool.map(squeeze, files, chunksize=40))
    print("models: %.1f MB, were %.1f MB" % (sum(x[1] for x in r) / 1e6, sum(x[0] for x in r) / 1e6)) if files else sys.exit("nothing has been imported yet")
