"""The sounds of the weather: rain and wind to loop, and two rolls of thunder. Run: python3 tools/make_weather.py"""
import os, subprocess, wave
import numpy as np
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "audio"); SR = 22050; R = np.random.default_rng(11)
def save(n, x, g):
    x = x / np.abs(x).max() * g; w = f"/tmp/{n}.wav"
    with wave.open(w, "wb") as f: f.setnchannels(1); f.setsampwidth(2); f.setframerate(SR); f.writeframes((x * 32767).astype("<i2").tobytes())
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", w, "-c:a", "libvorbis", "-q:a", "2", f"{A}/{n}.ogg"], check=True); os.remove(w)
def band(d, lo, hi, tilt=0.0):
    """Noise between two pitches, made in the frequency domain, so that its end meets its beginning."""
    n = int(SR * d); f = np.fft.rfftfreq(n, 1 / SR); s = np.exp(2j * np.pi * R.random(len(f))) * R.rayleigh(1.0, len(f))
    s *= 1 / (1 + (lo / np.maximum(f, 1)) ** 4) / (1 + (f / hi) ** 4) * np.maximum(f, 20) ** tilt
    x = np.fft.irfft(s, n); return x / np.abs(x).max()
def slow(d, n, lo): 
    """A gust that comes round again: a few slow waves that fit the loop exactly."""
    t = np.arange(int(SR * d)) / (SR * d); x = sum(np.sin(2 * np.pi * (k * t + R.random())) / k for k in range(1, n + 1)); x = (x - x.min()) / (x.max() - x.min()); return lo + (1 - lo) * x
D = 9.0
rain = band(D, 900, 5200, -.35) * .8 + band(D, 180, 700, -.5) * .35
for _ in range(420):
    i = R.integers(0, len(rain)); m = int(SR * R.uniform(.004, .014)); p = np.sin(2 * np.pi * R.uniform(1400, 3600) * np.arange(m) / SR) * np.exp(-np.arange(m) / (m * .25)) * R.uniform(.05, .35); rain[np.arange(i, i + m) % len(rain)] += p
save("loop_rain", rain, .5)
save("loop_wind", band(D, 120, 520, -.6) * slow(D, 4, .25) + band(D, 500, 1300, -.6) * slow(D, 5, .02) * .5, .55)
for k, (d, first) in enumerate(((3.6, .05), (4.6, .5)), 1):
    t = np.arange(int(SR * d)) / SR; x = band(d, 28, 150, -.8) * 1.2 + band(d, 90, 480, -.8) * .5 * np.exp(-t * 2.2)
    e = np.minimum(1, t / first) * np.exp(-t * 1.0)
    for _ in range(5): c = R.uniform(.1, d * .5); e += .5 * np.exp(-((t - c) / .16) ** 2) * np.exp(-t * .8)
    save(f"sfx_thunder_{k}", x * e * np.minimum(1, (d - t) / .4), .75)
