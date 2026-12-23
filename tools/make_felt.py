"""Draws the stitched felt that panels and buttons are made of, as nine-piece pictures. Run: python3 tools/make_felt.py
Each is a rounded patch with a row of stitches just inside its edge. The middle part repeats, so the stitches are spaced to meet."""
import math, os
import numpy as np
from PIL import Image, ImageFilter
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../assets/ui/")
K = 4
def rgb(h): return np.array([int(h[i:i+2], 16) for i in (1, 3, 5)], float)
rng = np.random.default_rng(7)
def felt(n):
    """Matted wool: soft blotches and short fibres, and it repeats every n."""
    f = np.fft.fft2(rng.standard_normal((n, n))); q = np.fft.fftfreq(n); r = np.hypot(*np.meshgrid(q, q))
    a = np.real(np.fft.ifft2(f * np.exp(-(r * 5.5) ** 2))); b = np.real(np.fft.ifft2(np.fft.fft2(rng.standard_normal((n, n))) * np.exp(-(r * 22) ** 2)))
    return a / a.std() * .60 + b / b.std() * .55
def patch(name, base, thread, margin=32, mid=96, radius=18, inset=8, pad=8, lip=4, dash=9, thick=2.6, amp=6.0, edge=.80, glow=.10, step=16):
    n = margin * 2 + mid; N = n * K
    yy, xx = (np.mgrid[0:N, 0:N] + .5) / K
    def inside(l, t, r, b, rad):
        dx = np.maximum(np.maximum(l + rad - xx, xx - (r - rad)), 0); dy = np.maximum(np.maximum(t + rad - yy, yy - (b - rad)), 0)
        return np.hypot(dx, dy) <= rad
    l, t, r, b = pad, pad, n - pad, n - pad - lip
    top = inside(l, t, r, b, radius); low = inside(l, t + lip, r, b + lip, radius)
    im = np.zeros((N, N, 4))
    sh = Image.fromarray((low * 255).astype("uint8")).filter(ImageFilter.GaussianBlur(3.2 * K)); sh = np.roll(np.asarray(sh, float) / 255, int(2.5 * K), 0)
    im[..., :3] = rgb("#140b1e"); im[..., 3] = sh * 110
    w = np.tile(felt(mid), (3, 3)); o = (mid - margin % mid) % mid; w = w[o:o + n, o:o + n]; w = np.repeat(np.repeat(w, K, 0), K, 1)
    col = rgb(base)[None, None] + w[..., None] * amp
    # A soft light along the top edge and a shade along the bottom one, so that it looks thick.
    d = np.minimum.reduce([xx - l, r - xx, yy - t, b - yy]); col = col * (1 - .10 * np.clip(1 - d / 5, 0, 1))[..., None]; col = col + (np.clip(1 - (yy - t) / 3, 0, 1) * 255 * glow)[..., None]
    im[low] = np.concatenate([np.broadcast_to(rgb(base) * edge * .72, col.shape)[low], np.full((low.sum(), 1), 255.)], 1)
    im[top] = np.concatenate([col[top], np.full((top.sum(), 1), 255.)], 1)
    # The stitches: along the middle parts every `step`, and round each corner as many as fit.
    L, T, R, B = l + inset, t + inset, r - inset, b - inset; rr = max(3.0, radius - inset); pts = []
    for i in range(mid // step):
        c = margin + step * (i + .5)
        for y in (T, B): pts.append(((c - dash / 2, y), (c + dash / 2, y)))
        for x in (L, R): pts.append(((x, c - dash / 2), (x, c + dash / 2)))
    for sx, sy in ((1, 1), (-1, 1), (1, -1), (-1, -1)):
        cx, cy = (L + rr if sx > 0 else R - rr), (T + rr if sy > 0 else B - rr); a0 = margin - (L + rr) if sx > 0 else margin - (n - (R - rr)); a1 = margin - (T + rr) if sy > 0 else margin - (n - (B - rr))
        def at(s):
            """A point s along the way from the top part, round the corner, to the side part."""
            arc = rr * math.pi / 2
            if s < a0: return cx + sx * (a0 - s), cy - sy * rr
            if s < a0 + arc: q = (s - a0) / rr; return cx - sx * rr * math.sin(q), cy - sy * rr * math.cos(q)
            return cx - sx * rr, cy + sy * (s - a0 - arc)
        whole = max(a0, 0) + rr * math.pi / 2 + max(a1, 0); k = max(1, round(whole / step)); g = whole / k
        for i in range(k):
            m = g * (i + .5); q = [at(m + e) for e in np.linspace(-dash / 2, dash / 2, 5)]
            pts += list(zip(q, q[1:]))
    def seg(p, q, wide, dy=0.0):
        px, py = p[0], p[1] + dy; vx, vy = q[0] - px, q[1] + dy - py; h = np.clip(((xx - px) * vx + (yy - py) * vy) / max(1e-6, vx * vx + vy * vy), 0, 1)
        return np.hypot(xx - px - vx * h, yy - py - vy * h) <= wide / 2
    if thread:
        dark = np.zeros((N, N), bool); light = dark.copy(); hi = dark.copy()
        for p, q in pts: dark |= seg(p, q, thick + 1.2, .9); light |= seg(p, q, thick); hi |= seg(p, q, thick * .35, -.45)
        im[dark & top, :3] = im[dark & top, :3] * .62; im[light & top, :3] = rgb(thread); im[hi & top, :3] = np.minimum(255, rgb(thread) * 1.10 + 8)
    q = np.clip(im, 0, 255).astype("uint8"); q[..., :3] = np.where(q[..., 3:] > 0, q[..., :3], 20)
    a = Image.fromarray(q, "RGBA").convert("RGBa").resize((n, n), Image.BOX).convert("RGBA")
    a = a.quantize(200, method=Image.Quantize.FASTOCTREE, dither=Image.Dither.NONE) if False else a
    p = os.path.join(OUT, name + ".png"); a.save(p, optimize=True); print(name, n, margin, os.path.getsize(p))
CREAM = "#e6d8bf"
patch("felt_heather", "#3f3054", CREAM)
patch("felt_night", "#2b2039", "#a894b8", amp=4.5)
patch("felt_cream", "#efe3cb", "#c08a62", amp=4.5, edge=.95, glow=.04)
patch("felt_moss", "#506a40", CREAM)
patch("felt_ember", "#b5502f", "#f2d6ae")
small = dict(margin=24, mid=48, radius=15, inset=6.5, pad=5, lip=3, dash=8.5, thick=2.1)
patch("patch_heather", "#574271", CREAM, **small)
patch("patch_night", "#34274a", "#9a88ac", **small)
patch("patch_ember", "#b9522f", "#f4dab4", **small)
patch("patch_moss", "#55703f", CREAM, **small)
patch("patch_gorse", "#c98f2c", "#fff0cc", **small)
patch("patch_cream", "#efe3cb", "#c08a62", edge=.95, glow=.04, **small)
tiny = dict(margin=16, mid=24, radius=11, inset=4.6, pad=3, lip=3, dash=6.4, thick=1.7, step=12, amp=5.0)
patch("chip_heather", "#574271", CREAM, **tiny)
patch("chip_night", "#34274a", "#9a88ac", **tiny)
patch("chip_ember", "#b9522f", "#f4dab4", **tiny)
patch("chip_moss", "#55703f", CREAM, **tiny)
patch("chip_gorse", "#c98f2c", "#fff0cc", **tiny)
