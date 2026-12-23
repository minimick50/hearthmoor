"""Draws the game's icon: a fire in a hearth, cut out of felt. Run: python3 tools/make_icon.py"""
import math, os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
HERE = os.path.dirname(os.path.abspath(__file__)); N = 1024
rng = np.random.default_rng(3)
def wool(h, amp=9):
    n = np.asarray(Image.fromarray((rng.random((N // 4, N // 4)) * 255).astype("uint8")).resize((N, N), Image.BICUBIC).filter(ImageFilter.GaussianBlur(3)), float)
    n = (n - n.mean()) / n.std(); c = np.array([int(h[i:i+2], 16) for i in (1, 3, 5)], float)
    return Image.fromarray(np.clip(c + n[..., None] * amp, 0, 255).astype("uint8"), "RGB")
im = Image.new("RGBA", (N, N), (0, 0, 0, 0))
def cut(shape, colour, lift=10):
    m = Image.new("L", (N, N), 0); shape(ImageDraw.Draw(m)); sh = Image.new("RGBA", (N, N), (18, 9, 28, 0)); sh.putalpha(m.filter(ImageFilter.GaussianBlur(14)).point(lambda v: int(v * .55)))
    im.alpha_composite(sh.transform((N, N), Image.AFFINE, (1, 0, 0, 0, 1, -lift)))
    low = wool(colour).point(lambda v: int(v * .55)).convert("RGBA"); low.putalpha(m); im.alpha_composite(low.transform((N, N), Image.AFFINE, (1, 0, 0, 0, 1, -lift)))
    t = wool(colour).convert("RGBA"); t.putalpha(m); im.alpha_composite(t)
def flame(cx, base, w, h, lean=0.0):
    p = []
    for i in range(81):
        t = i / 80; y = base - h * t; r = w * (math.sin(math.pi * min(1, t * 1.02 + .02)) ** .8) * (1 - t) ** .42 * 1.25
        p.append((cx + r + lean * h * t * t + math.sin(t * 5.2) * w * .16, y))
    q = [(2 * cx - x + 2 * (lean * h * (1 - (base - y) / h * 0) * ((base - y) / h) ** 2) + 2 * math.sin((base - y) / h * 5.2) * w * .16, y) for x, y in reversed(p)]
    return p + q
def stitches(box, rad, col=(240, 222, 190, 255), n=17, wide=15):
    d = ImageDraw.Draw(im); l, t, r, b = box; path = []
    def arc(cx, cy, a0): return [(cx + rad * math.cos(math.radians(a0 + k * 3)), cy + rad * math.sin(math.radians(a0 + k * 3))) for k in range(31)]
    path = arc(r - rad, t + rad, -90) + arc(r - rad, b - rad, 0) + arc(l + rad, b - rad, 90) + arc(l + rad, t + rad, 180); path.append(path[0])
    seg = [math.dist(path[i], path[i + 1]) for i in range(len(path) - 1)]; tot = sum(seg); step = tot / round(tot / 66)
    def at(s):
        for i, g in enumerate(seg):
            if s <= g: k = s / g if g else 0; return (path[i][0] + (path[i+1][0] - path[i][0]) * k, path[i][1] + (path[i+1][1] - path[i][1]) * k)
            s -= g
        return path[-1]
    s = 0
    while s < tot - 1:
        pts = [at((s + e) % tot) for e in np.linspace(0, step * .58, 7)]
        for q, c in ((5, (20, 10, 30, 130)), (0, col)): d.line([(x, y + q) for x, y in pts], fill=c, width=wide, joint="curve"); [d.ellipse((x - wide / 2, y + q - wide / 2, x + wide / 2, y + q + wide / 2), fill=c) for x, y in (pts[0], pts[-1])]
        s += step
cut(lambda d: d.rounded_rectangle((40, 40, N - 40, N - 64), 210, fill=255), "#3f3054", 24)
stitches((100, 100, N - 100, N - 124), 156)
# the hearth: an arch of stone, dark inside
cut(lambda d: (d.rounded_rectangle((212, 270, 812, 1000), 300, fill=255), d.rectangle((0, 806, N, N), fill=0)), "#8f86a4", 14)
cut(lambda d: (d.rounded_rectangle((292, 352, 732, 1000), 220, fill=255), d.rectangle((0, 792, N, N), fill=0)), "#1c1328", 0)
cut(lambda d: d.rounded_rectangle((176, 780, 848, 850), 30, fill=255), "#a89cbc", 14)
cut(lambda d: d.polygon(flame(512, 782, 168, 470, .02), fill=255), "#c4542c", 8)
cut(lambda d: d.polygon(flame(500, 782, 112, 320, -.05), fill=255), "#ef9a3a", 6)
cut(lambda d: d.polygon(flame(518, 782, 62, 186, .04), fill=255), "#ffe39a", 4)
im.resize((256, 256), Image.LANCZOS).save(os.path.join(HERE, "../assets/icon.png"), optimize=True)
im.resize((256, 256), Image.LANCZOS).save("/tmp/icon.png") if os.environ.get("SHOW") else None
