"""repack.py : packs the sounds of the game tighter for a build, without changing a sample. Each one is played back and compared before it's used.
Puts them in assets/audio for the build. Afterwards: git checkout -q HEAD -- assets/audio      Needs cargo (once) and ffmpeg."""
import subprocess, glob, os, hashlib, shutil, concurrent.futures as cf
S = "@WORK@/"; A = "/home/user/hearthmoor/assets/audio/"; D = S + "opti/"; O = D + "out/"; B = D + "target/release/repack"
os.makedirs(O, exist_ok=True); os.makedirs(D + "src", exist_ok=True)
if not os.path.exists(B):
    shutil.copy(S + "repack_main.rs", D + "src/main.rs"); shutil.copy(S + "repack_cargo.toml", D + "Cargo.toml"); subprocess.run(["cargo", "build", "--release"], cwd=D, capture_output=True, timeout=110)
if not os.path.exists(B): print("sounds not repacked: no tool"); raise SystemExit(0)
def pcm(f): return hashlib.md5(subprocess.run(["ffmpeg", "-v", "error", "-i", f, "-f", "s16le", "-"], capture_output=True).stdout).hexdigest()
def one(f):
    h = hashlib.md5(open(f, "rb").read()).hexdigest()[:12]; o = O + h + ".ogg"; no = O + h + ".no"
    if not os.path.exists(o) and not os.path.exists(no):
        t = o + ".tmp.ogg"; ok = subprocess.run([B, f, t], capture_output=True).returncode == 0 and os.path.getsize(t) < os.path.getsize(f) and pcm(f) == pcm(t)
        os.replace(t, o) if ok else open(no, "w").close()
        if os.path.exists(t): os.remove(t)
    if not os.path.exists(o): return (0, 0)
    was = os.path.getsize(f); shutil.copyfile(o, f); return (1, was - os.path.getsize(o))
with cf.ThreadPoolExecutor(4) as e: R = list(e.map(one, sorted(glob.glob(A + "*.ogg"))))
print("%d of %d sounds packed tighter, %.2f MB saved" % (sum(r[0] for r in R), len(R), sum(r[1] for r in R) / 1e6))
