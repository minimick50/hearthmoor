"""Sounds for things that happen now and then: a tree coming down, a rock falling open, a line running out. They are put together from the game's own recordings,
slowed down, sped up and laid over each other, so that they sound as if they come from the same place. Needs numpy and ffmpeg. Run: python3 tools/make_moments.py [name ...]"""
import os, subprocess, sys, wave
import numpy as np
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "audio"); SR = 44100; R = np.random.default_rng(11)

def rec(name):
    b = subprocess.run(["ffmpeg", "-v", "error", "-i", f"{A}/sfx_{name}.ogg", "-f", "f32le", "-ac", "2", "-ar", str(SR), "-"], capture_output=True, check=True).stdout
    x = np.frombuffer(b, "<f4").reshape(-1, 2).astype(float); return x / max(1e-6, np.abs(x).max())
def at_speed(x, k):
    n = int(len(x) / k); i = np.linspace(0, len(x) - 1, n); return np.stack([np.interp(i, np.arange(len(x)), x[:, c]) for c in (0, 1)], 1)
def soft(x, hz):
    k = np.exp(-2 * np.pi * hz / SR); n = 2048; h = (1 - k) * k ** np.arange(n); return np.stack([np.convolve(x[:, c], h)[:len(x)] for c in (0, 1)], 1)
def shape(x, up, down): t = np.arange(len(x)) / SR; return x * (np.minimum(1, t / max(up, 1e-4)) * np.exp(-np.maximum(0, t - up) * down))[:, None]
def air(d): return R.normal(0, 0.3, (int(SR * d), 2))
def mix(d, *parts):
    o = np.zeros((int(SR * d), 2))
    for at, x, g in parts:
        i = int(at * SR); x = x[:max(0, len(o) - i)]; o[i:i + len(x)] += x * g
    t = np.arange(len(o)) / SR; return o * np.minimum(1, (d - t) / 0.06)[:, None]
def side(x, p): return x * np.array([min(1, 1 - p), min(1, 1 + p)])
def save(name, x, loud):
    x = x / np.abs(x).max() * loud; w = f"/tmp/{name}.wav"
    with wave.open(w, "wb") as f: f.setnchannels(2); f.setsampwidth(2); f.setframerate(SR); f.writeframes((x * 32767).astype("<i2").tobytes())
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", w, "-c:a", "libvorbis", "-q:a", "4", f"{A}/sfx_{name}.ogg"], check=True); os.remove(w)

def timber(k):
    """The creak, the leaves going past, and the ground. It lands 0.95 seconds in, when the picture does."""
    creak = at_speed(rec("door_1" if k == 1 else "door_2"), 0.55 + 0.07 * k); fibres = [(0.10 + 0.09 * i + R.uniform(0, 0.05), side(at_speed(rec(f"step_wood_{i % 4 + 1}"), 1.7 + R.uniform(0, 0.6)), R.uniform(-.4, .4)), 0.25 + 0.05 * i) for i in range(7)]
    leaves = soft(air(1.1), 2600) - soft(air(1.1), 500) * .4; leaves *= (np.linspace(0, 1, len(leaves)) ** 2.2)[:, None]
    down = at_speed(rec("chop_%d" % (k + 1)), 0.42); thud = soft(at_speed(rec("bury"), 0.5), 420); tail = shape(soft(air(0.9), 3200), 0.01, 5.5)
    return mix(2.1, (0.0, shape(creak, 0.05, 0.6), 0.55), *fibres, (0.0, leaves, 0.45), (0.95, down, 0.9), (0.95, thud, 1.3), (0.97, tail, 0.5), *[(1.05 + 0.09 * i, side(at_speed(rec(f"step_grass_{i % 4 + 1}"), 0.8), R.uniform(-.6, .6)), 0.5 - 0.07 * i) for i in range(5)])

def split(k):
    """One clean crack, and then the pieces finding somewhere to lie."""
    bits = []; when = 0.10
    for i in range(11): bits.append((when, side(at_speed(rec(f"step_stone_{i % 4 + 1}"), R.uniform(0.7, 1.7)), R.uniform(-.7, .7)), 0.95 * 0.84 ** i)); when += 0.035 + 0.016 * i + R.uniform(0, 0.03)
    return mix(1.5, (0.0, at_speed(rec("mine_%d" % k), 0.72), 0.9), (0.0, at_speed(rec("block_%d" % k), 0.6), 0.45), (0.02, soft(at_speed(rec("bury"), 0.7), 700), 0.7), *bits)

def tick(k): return shape(at_speed(rec("step_wood_%d" % (k % 4 + 1)), 3.6), 0.0005, 70)

def reel():
    """A line going out: a small ratchet that slows down, and a drip."""
    parts = []; when = 0.0
    for i in range(15): parts.append((when, side(tick(i), -0.15), 0.55 + 0.02 * i)); when += 0.026 + 0.0035 * i
    return mix(1.15, *parts, (0.30, soft(at_speed(rec("splash_1"), 1.35), 5200), 0.8))

def tug():
    """Something a good deal bigger has taken hold of it."""
    parts = [(0.10 + 0.021 * i, side(tick(i), 0.1), 0.6) for i in range(22)]
    return mix(1.5, (0.0, at_speed(rec("splash_2"), 0.6), 1.0), (0.12, at_speed(rec("splash_3"), 0.75), 0.6), *parts)

def putdown():
    """Four wooden feet, not quite at once."""
    return mix(0.7, *[(0.0 + 0.035 * i, side(at_speed(rec(f"step_wood_{i + 1}"), 0.62 + 0.05 * i), (-.4, .4, -.2, .2)[i]), 1.0 - 0.15 * i) for i in range(4)], (0.0, soft(at_speed(rec("bury"), 0.8), 500), 0.7))

def spade():
    """In, up and over."""
    return mix(1.0, (0.0, shape(soft(at_speed(rec("rake"), 0.7), 3800), 0.01, 7), 0.8), (0.02, at_speed(rec("step_sand_1"), 0.6), 0.9), (0.42, at_speed(rec("step_sand_2"), 0.75), 0.7), (0.47, soft(at_speed(rec("bury"), 0.9), 900), 0.55), *[(0.52 + 0.05 * i, side(at_speed(rec(f"step_grass_{i + 1}"), 1.3), R.uniform(-.5, .5)), 0.35) for i in range(4)])

def ghost():
    """Somebody who was here before, setting off again."""
    d = 1.6; t = np.arange(int(SR * d)) / SR; a = soft(air(d), 1400) - soft(air(d), 300) * .5; a *= (np.sin(np.pi * t / d) ** 1.6 * (0.75 + 0.25 * np.sin(2 * np.pi * 5.5 * t)))[:, None]
    hum = sum(np.sin(2 * np.pi * f * t + 0.25 * np.sin(2 * np.pi * 4.2 * t)) * g for f, g in ((392, .5), (588, .35), (784, .15))) * np.sin(np.pi * t / d) ** 2
    return a * 1.0 + np.stack([hum, hum], 1) * 0.10

ALL = {"timber_1": lambda: (timber(1), .80), "timber_2": lambda: (timber(2), .80), "split_1": lambda: (split(1), .72), "split_2": lambda: (split(2), .72), "split_3": lambda: (split(3), .72), "reel": lambda: (reel(), .34), "tug": lambda: (tug(), .55),
    "putdown": lambda: (putdown(), .55), "spade": lambda: (spade(), .50), "ghost": lambda: (ghost(), .30)}
if __name__ == "__main__":
    for n in (sys.argv[1:] or ALL): x, g = ALL[n](); save(n, x, g); print(n, round(len(x) / SR, 2))
