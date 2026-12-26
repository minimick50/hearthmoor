"""Puts the pictures that tests/portraits.gd has taken with the other pictures of things: fitted in, with ink round them. Run: python3 tools/portraits.py folder"""
import glob, os, sys
import numpy as np
from PIL import Image
RES = 144; INK = (.115, .065, .155); ICONS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../assets/icons")
for f in sorted(glob.glob(sys.argv[1] + "/*.png")):
    im = Image.open(f).convert("RGBA"); im = im.crop(im.getbbox()); k = 130 / max(im.size); p = np.asarray(im).astype(float) / 255; p[..., :3] *= p[..., 3:]      # small ones are made from many dots, so nothing jagged is left
    im = Image.merge("RGBA", [Image.fromarray((p[..., c] * 255).astype(np.uint8)).resize((max(1, round(im.width * k)), max(1, round(im.height * k))), Image.LANCZOS) for c in range(4)])
    a = np.zeros((RES, RES, 4)); y, x = (RES - im.height) // 2, (RES - im.width) // 2; a[y:y + im.height, x:x + im.width] = np.asarray(im) / 255; al = a[..., 3]; ink = np.zeros_like(al)
    for dy in range(-4, 5):
        for dx in range(-4, 5):
            if dx * dx + dy * dy > 18: continue
            q = np.zeros_like(al); q[max(0, dy):RES + min(0, dy), max(0, dx):RES + min(0, dx)] = al[max(0, -dy):RES + min(0, -dy), max(0, -dx):RES + min(0, -dx)]; ink = np.maximum(ink, q)
    pre = a[..., :3] + np.array(INK) * ((1 - al) * ink)[..., None]; A = al + (1 - al) * ink; h = RES // 2; pre = pre.reshape(h, 2, h, 2, 3).mean((1, 3)); A = A.reshape(h, 2, h, 2).mean((1, 3))
    o = np.zeros((h, h, 4)); o[..., :3] = pre / np.maximum(A, 1e-4)[..., None]; o[..., 3] = A; Image.fromarray((np.clip(o, 0, 1) * 255).round().astype(np.uint8), "RGBA").save(os.path.join(ICONS, os.path.basename(f)))
    print(os.path.basename(f)[:-4], end=" ")
print()
