"""Paints every surface texture in code. Run: python3 tools/make_textures.py
Each one is a 128 x 128 tile that repeats without a seam. The colours sit around middle grey, because the game multiplies
them by the model's own vertex colours (grey 128 changes nothing). That way one plank texture serves every kind of wood.
The order of LAYERS is the layer number stored in the models, so only add new ones at the end."""
import os, sys
import numpy as np
from PIL import Image
N = 128
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../assets/tex")
LAYERS = []
def tex(f): LAYERS.append((f.__name__[2:], f)); return f

Y, X = np.mgrid[0:N, 0:N].astype(float)
def smooth(t): return t*t*(3-2*t)
def noise(fx, fy=None, seed=0):
    """Repeating value noise from -1 to 1 with fx by fy cells."""
    fy = fy or fx; r = np.random.default_rng(seed); g = r.uniform(-1, 1, (fy, fx)); u = X/N*fx; v = Y/N*fy
    i = np.floor(u).astype(int); j = np.floor(v).astype(int); a = smooth(u-i); b = smooth(v-j); i2 = (i+1) % fx; j2 = (j+1) % fy
    return (g[j, i]*(1-a)+g[j, i2]*a)*(1-b)+(g[j2, i]*(1-a)+g[j2, i2]*a)*b
def fbm(f, octs=4, seed=0, fy=None):
    s = 0; k = 1.0; t = 0
    for o in range(octs): s = s+noise(min(N, f*2**o), min(N, (fy or f)*2**o), seed+o*7)*k; t += k; k *= .55
    return s/t
def cells(pts, metric=1.0):
    """Distance to the nearest and second nearest point, wrapping round the edges, and which point it was."""
    d1 = np.full((N, N), 1e9); d2 = d1.copy(); idx = np.zeros((N, N), int)
    for k, (px, py) in enumerate(pts):
        dx = np.abs(X-px); dx = np.minimum(dx, N-dx); dy = np.abs(Y-py); dy = np.minimum(dy, N-dy)*metric; d = np.hypot(dx, dy)
        near = d < d1; d2 = np.where(near, d1, np.minimum(d2, d)); idx = np.where(near, k, idx); d1 = np.where(near, d, d1)
    return d1, d2, idx
def jitter_grid(nx, ny, amt, seed, stagger=.5):
    r = np.random.default_rng(seed); return [((i+.5+(stagger if j % 2 else 0)+r.uniform(-amt, amt))*N/nx % N, (j+.5+r.uniform(-amt, amt))*N/ny % N) for j in range(ny) for i in range(nx)]
def shift(a, dx, dy): return np.roll(np.roll(a, dy, 0), dx, 1)
def emboss(h, k=1.0): return (shift(h, 1, 1)-shift(h, -1, -1))*-k*.5      # light from the top left
def steps(a, n=14): return np.round(a*n)/n                                  # few tones, like a small hand-made palette
def grey(a): return np.repeat(np.clip(a, 0, 1)[..., None], 3, 2)
def warm(img, m, r, g, b): img = img.copy(); img[..., 0] *= 1+m*r; img[..., 1] *= 1+m*g; img[..., 2] *= 1+m*b; return img

@tex
def t_flat(): return grey(np.full((N, N), .5))
@tex
def t_plaster():
    a = .52+.05*fbm(3, 4, 1)+.025*fbm(16, 3, 5); c = np.abs(noise(5, 5, 9)+.35*noise(16, 16, 11)); a -= .10*(c < .022)*(noise(3, 3, 4) > .1); a += .03*(np.abs(noise(6, 14, 21)) < .06)
    return warm(grey(steps(a, 26)), fbm(4, 2, 33), .03, .0, -.05)
@tex
def t_planks():
    n = 4; w = N/n; k = np.floor(Y/w).astype(int); r = np.random.default_rng(4); tone = r.uniform(-.07, .06, n)[k]; f = (Y % w)/w
    grain = .05*np.sin((Y+3*noise(4, 6, 3)*3)*1.45+k*2+5*noise(3, 8, 12))+.05*noise(6, 64, 6); a = .53+tone+grain
    a -= .24*(f < .055)+.07*(f > .93); a += .06*((f >= .055) & (f < .11))
    off = r.integers(0, N, n)[k]; e = (X-off) % N; a -= .22*(e < 1.5); a += .05*((e >= 1.5) & (e < 3)); a -= .2*((np.abs(e-7) < 1.6) & (np.abs(f-.5) < .06))
    return warm(grey(steps(a, 18)), noise(3, 4, 8), .04, 0, -.05)
@tex
def t_grain():
    w = Y+4*noise(3, 4, 2)+2*noise(8, 6, 3); a = .53+.045*np.sin(w*.95)+.06*noise(4, 48, 6)+.03*noise(12, 128, 8)
    for kx, ky, s in ((30, 40, 5), (96, 100, 6)):
        d = np.hypot((X-kx)/2.2, Y-ky); a += np.where(d < s, -.1+.09*np.sin(d*1.9), 0)
    return grey(steps(a, 18))
@tex
def t_ashlar():
    rows = 4; h = N/rows; j = np.floor(Y/h).astype(int); r = np.random.default_rng(2); a = np.zeros((N, N)); edge = np.zeros((N, N)); fy = (Y % h)
    for q in range(rows):
        cuts = [0, 58, 96] if q % 2 else [26, 72, 110]; cuts = sorted(cuts); m = j == q
        for i, c in enumerate(cuts):
            nx = cuts[(i+1) % len(cuts)]; ln = (nx-c) % N; u = (X-c) % N; mm = m & (u < ln); a[mm] = r.uniform(-.06, .06); edge = np.where(mm, np.minimum(np.minimum(u, ln-1-u), np.minimum(fy, h-1-fy)), edge)
            a += np.where(mm & (u > 1) & (u < 4), .05, 0)-np.where(mm & (ln-1-u < 3) & (ln-1-u > .5), .05, 0)
    a += np.where((fy > 1) & (fy < 4), .06, 0)-np.where((h-1-fy < 3) & (h-1-fy > .5), .06, 0); s = .53+a+.035*fbm(8, 3, 6)+.03*noise(32, 32, 7); s = np.where(edge < 1.2, .33+.03*noise(16, 16, 3), s)
    return grey(steps(s, 20))
@tex
def t_rubble():
    d1, d2, k = cells(jitter_grid(6, 7, .3, 5), 1.25); e = d2-d1+1.2*noise(20, 20, 3); r = np.random.default_rng(6); tone = r.uniform(-.09, .09, 64)[k]; h = np.clip(e/7, 0, 1)
    a = .5+tone+.16*emboss(h*2.0)+.04*fbm(10, 3, 9); a = np.where(e < 1.9, .3+.04*noise(24, 24, 3), a); return warm(grey(steps(a, 18)), r.uniform(-1, 1, 64)[k], .035, 0, -.04)
@tex
def t_brick():
    rows = 8; h = N/rows; j = np.floor(Y/h).astype(int); u = (X+(j % 2)*16) % N; i = np.floor(u/32).astype(int); fx = u % 32; fy = Y % h; r = np.random.default_rng(8); tone = r.uniform(-.09, .08, (rows, 4))[j, i]
    a = .52+tone+.04*noise(32, 32, 2)+.03*fbm(6, 3, 3); a += .06*((fy > 1.5) & (fy < 3.5))-.06*(fy > h-2.5); a = np.where((fx < 2) | (fy < 1.8), .62+.03*noise(24, 24, 7), a); return warm(grey(steps(a, 18)), r.uniform(-1, 1, (rows, 4))[j, i], .05, -.02, -.05)
@tex
def t_rooftile():
    rows = 6; h = N/rows; v = Y; j = np.floor(v/h).astype(int); w = N/8; u = (X+(j % 2)*w/2) % N; i = np.floor(u/w).astype(int); fx = (u % w)/w-.5; fy = (v % h)/h; r = np.random.default_rng(3); tone = r.uniform(-.09, .08, (rows, 8))[j, i]
    curve = .80+.20*np.sqrt(np.clip(1-(fx*2)**2, 0, 1)); inside = fy < curve; a = .56+tone-.05*np.abs(fx*2)**3+.10*fy; a += .10*((curve-fy < .13) & inside); a = np.where(inside, a, .30); a -= .12*(fy < .12); a -= .10*(np.abs(fx) > .46)*inside
    return warm(grey(steps(a+.03*noise(24, 24, 5), 18)), r.uniform(-1, 1, (rows, 8))[j, i], .05, -.02, -.06)
@tex
def t_slate():
    rows = 6; h = N/rows; j = np.floor(Y/h).astype(int); w = N/6; u = (X+(j % 2)*w/2) % N; i = np.floor(u/w).astype(int); fx = u % w; fy = (Y % h)/h; r = np.random.default_rng(13); tone = r.uniform(-.10, .09, (rows, 6))[j, i]; cut = 1-r.uniform(0, .10, (rows, 6))[j, i]
    a = .5+tone+.07*fy+.03*fbm(10, 3, 4); a += .07*((cut-fy < .12) & (fy < cut)); a = np.where((fx < 1.6) | (fy > cut), .29, a); a -= .12*(fy < .10); return grey(steps(a, 18))
@tex
def t_thatch():
    a = .5+.10*noise(40, 5, 2)+.09*noise(64, 9, 3)+.05*noise(128, 16, 4); rows = 3; h = N/rows; e = h*.86+5*noise(20, 3, 7); f = Y % h; a -= .20*np.clip((f-e)/4, 0, 1); a += .08*np.clip(1-np.abs(f-e+5)/5, 0, 1); a -= .13*np.clip(1-f/7, 0, 1)
    return warm(grey(steps(a, 18)), noise(24, 6, 11), .05, .01, -.08)
@tex
def t_bark():
    w = X+5*noise(3, 6, 3)+2.4*noise(8, 12, 5); r = np.abs(np.sin(w*np.pi/N*7+1.2*noise(4, 3, 7))); a = .36+.24*np.clip(r*1.5, 0, 1)+.07*noise(24, 8, 4)+.05*noise(48, 24, 8); a -= .10*(np.abs(noise(6, 14, 12)) < .05); return grey(steps(a, 16))
@tex
def t_leaves():
    """Alpha is cut out, so the edge of a treetop looks like leaves and not like cardboard."""
    r = np.random.default_rng(21); a = np.full((N, N), .24); al = np.zeros((N, N))
    for k in range(470):
        cx, cy, an, s = r.uniform(0, N), r.uniform(0, N), r.uniform(0, 2*np.pi), r.uniform(4.2, 7.4); dx = (X-cx+N/2) % N-N/2; dy = (Y-cy+N/2) % N-N/2
        u = dx*np.cos(an)+dy*np.sin(an); v = -dx*np.sin(an)+dy*np.cos(an); m = (np.abs(v) < s*.42*(1-(u/s)**2)) & (np.abs(u) < s); t = .37+.22*k/470+r.uniform(-.05, .05)
        a = np.where(m, t+.05*(v < 0)-.07*(np.abs(v) < .7), a); al = np.where(m, 1, al)
    img = warm(grey(steps(a, 16)), noise(6, 6, 5), .10, .0, -.12); return np.dstack([img, al])
@tex
def t_metal():
    a = .52+.018*noise(4, 90, 2)+.025*fbm(4, 3, 4); r = np.random.default_rng(5)
    for k in range(9): cx, cy = r.uniform(0, N, 2); d = np.hypot((X-cx+N/2) % N-N/2, (Y-cy+N/2) % N-N/2); a += .025*np.exp(-((d-4)/1.6)**2)-.025*np.exp(-(d/3)**2)
    a += .05*(np.abs((X*.8+Y+6*noise(4, 4, 8)) % 64-20) < .8)*(noise(5, 5, 9) > .1); return grey(steps(a, 22))
@tex
def t_cloth():
    a = .515+.009*np.where((X.astype(int)//2+Y.astype(int)//2) % 2, 1, -1)+.035*fbm(3, 3, 3)+.035*np.sin(X/N*2*np.pi*3+2*noise(2, 3, 5))*.6; return grey(steps(a, 26))
@tex
def t_mail():
    w = 8.; j = np.floor(Y/(w*.75)).astype(int); u = (X+(j % 2)*w/2) % w-w/2; v = (Y % (w*.75))-w*.375; d = np.hypot(u, v*1.15); a = .34+.30*np.exp(-((d-2.7)/1.0)**2); a += .10*((v < -.8) & (d > 1.8) & (d < 3.6)); return grey(steps(a, 12))
@tex
def t_rock():
    h = fbm(4, 5, 3)+.35*np.abs(noise(6, 12, 8)); a = .5+.55*emboss(h*3)+.06*fbm(6, 3, 5); c = np.abs(noise(5, 7, 13)+.4*noise(14, 14, 14)); a -= .14*(c < .035); return grey(steps(a, 16))
@tex
def t_grass():
    a = .5+.05*fbm(4, 3, 3); r = np.random.default_rng(31)
    for k in range(620):
        cx, cy, l, s = r.uniform(0, N), r.uniform(0, N), r.uniform(4, 9), r.uniform(-.35, .35); t = r.uniform(-.13, .16); dx = (X-cx+N/2) % N-N/2; dy = (Y-cy+N/2) % N-N/2; m = (dy < 0) & (dy > -l) & (np.abs(dx-s*-dy) < .75*(1+dy/l)+.25); a = np.where(m, .5+t-.012*dy*0+.05*(-dy/l), a)
    return warm(grey(steps(a, 18)), noise(6, 6, 7), .08, .0, -.08)
@tex
def t_dirt():
    a = .5+.06*fbm(5, 4, 3)+.035*noise(64, 64, 4); r = np.random.default_rng(41)
    for k in range(95):
        cx, cy, s = r.uniform(0, N), r.uniform(0, N), r.uniform(1.2, 3.6); dx = (X-cx+N/2) % N-N/2; dy = (Y-cy+N/2) % N-N/2; d = np.hypot(dx, dy*1.25); t = r.uniform(-.08, .13); a = np.where((d < s+1.2) & (dy > 0) & (d >= s), a-.12, a); a = np.where(d < s, .5+t+.05*(dy < -s*.2), a)
    return warm(grey(steps(a, 18)), noise(8, 8, 6), .04, 0, -.05)
@tex
def t_cobble():
    d1, d2, k = cells(jitter_grid(11, 12, .22, 15), 1.1); e = d2-d1; r = np.random.default_rng(16); h = np.clip(e/5, 0, 1)**.7; a = .49+r.uniform(-.055, .06, 160)[k]+.11*emboss(h*2.0)+.03*h+.02*noise(40, 40, 5)+.05*fbm(3, 2, 9); a = np.where(e < 1.6, .38+.04*noise(30, 30, 8), a); return warm(grey(steps(a, 22)), r.uniform(-1, 1, 160)[k], .025, 0, -.03)
@tex
def t_sand():
    w = Y+5*noise(4, 3, 2)+2*noise(9, 5, 3); a = .52+.045*np.sin(w*2*np.pi/16)+.03*noise(90, 90, 5)+.03*fbm(4, 3, 7); r = np.random.default_rng(51)
    for k in range(26): cx, cy = r.uniform(0, N, 2); d = np.hypot((X-cx+N/2) % N-N/2, (Y-cy+N/2) % N-N/2); a = np.where(d < 1.6, .5+r.choice([-.16, .14]), a)
    return grey(steps(a, 24))
@tex
def t_snow():
    """Soft drifts with a little sparkle. Many tones, because a few would draw a hard line round every drift and show the repeat."""
    a = .52+.007*fbm(3, 4, 9)+.05*emboss(fbm(5, 4, 4)*2)+.012*noise(22, 9, 3)+.01*noise(48, 48, 5); a += .055*(noise(64, 64, 6) > .9); return warm(grey(steps(a, 110)), -fbm(3, 2, 8), .012, .004, -.012)
@tex
def t_boards():
    n = 5; w = N/n; k = np.floor(Y/w).astype(int); r = np.random.default_rng(24); f = (Y % w)/w; a = .5+r.uniform(-.06, .06, n)[k]+.05*noise(5, 70, 6)+.03*np.sin((Y+4*noise(3, 6, 3))*1.7+k*3); a -= .2*(f < .05); a += .05*((f >= .05) & (f < .11))
    for q in range(2): o = r.integers(0, N, n)[k]; e = (X-o) % N; a -= .18*(e < 1.4); a -= .22*((np.abs(e-5) < 1.1) & ((np.abs(f-.28) < .06) | (np.abs(f-.74) < .06)))
    return grey(steps(a, 18))
@tex
def t_flags():
    a = np.zeros((N, N)); edge = np.full((N, N), 9.); r = np.random.default_rng(26)
    for x, y, w, h in ((0, 0, 44, 40), (44, 0, 36, 62), (80, 0, 48, 34), (0, 40, 44, 52), (44, 62, 36, 40), (80, 34, 48, 44), (0, 92, 58, 36), (44, 102, 0, 0), (58, 102, 34, 26), (80, 78, 48, 24), (92, 102, 36, 26), (44, 92, 0, 0)):
        if not w: continue
        u = X-x; v = Y-y; m = (u >= 0) & (v >= 0) & (u < w) & (v < h); a[m] = r.uniform(-.07, .07); ed = np.minimum(np.minimum(u, w-1-u), np.minimum(v, h-1-v)); edge = np.where(m, ed, edge); a += np.where(m & (np.minimum(u, v) > 1) & (np.minimum(u, v) < 3.4), .05, 0)-np.where(m & (np.minimum(w-1-u, h-1-v) > .8) & (np.minimum(w-1-u, h-1-v) < 3), .05, 0)
    s = .52+a+.04*fbm(7, 4, 6)+.02*noise(50, 50, 7); s = np.where(edge < 1.3, .32, s); c = np.abs(noise(4, 5, 23)+.3*noise(16, 16, 24)); s -= .1*(c < .02); return grey(steps(s, 20))
@tex
def t_fur(): a = .5+.10*noise(44, 7, 2)+.08*noise(80, 14, 3)+.05*fbm(4, 2, 5); return grey(steps(a, 16))
@tex
def t_scales():
    rows = 10; h = N/rows; w = N/10; j = np.floor(Y/h).astype(int); u = ((X+(j % 2)*w/2) % w)/w-.5; f = (Y % h)/h; r = np.random.default_rng(29); i = np.floor(((X+(j % 2)*w/2) % N)/w).astype(int); c = 1-.75*(u*2)**2; a = .5+r.uniform(-.05, .05, (rows, 10))[j, i]+.14*f; a = np.where(f < c, a, .32+.1*f); a += .10*((c-f < .2) & (f < c)); return grey(steps(a, 16))
@tex
def t_straw():
    a = np.full((N, N), .36); r = np.random.default_rng(61)
    for k in range(420):
        cx, cy, an, l = r.uniform(0, N), r.uniform(0, N), r.normal(0, .5), r.uniform(10, 26); dx = (X-cx+N/2) % N-N/2; dy = (Y-cy+N/2) % N-N/2; u = dx*np.cos(an)+dy*np.sin(an); v = -dx*np.sin(an)+dy*np.cos(an); a = np.where((np.abs(u) < l/2) & (np.abs(v) < 1.0), .40+.22*k/420+r.uniform(-.06, .06), a)
    return warm(grey(steps(a, 16)), noise(8, 8, 5), .05, .0, -.08)

@tex
def t_track():
    """A worn earth road: pressed soil, wheel marks and small stones."""
    a = .5+.055*fbm(4, 4, 13)+.03*noise(64, 64, 14); r = np.random.default_rng(71)
    for k in range(150):
        cx, cy, s = r.uniform(0, N), r.uniform(0, N), r.uniform(.8, 2.4); dx = (X-cx+N/2) % N-N/2; dy = (Y-cy+N/2) % N-N/2; d = np.hypot(dx, dy*1.2); t = r.uniform(-.05, .10); a = np.where((d < s+1) & (dy > 0) & (d >= s), a-.08, a); a = np.where(d < s, .5+t, a)
    return warm(grey(steps(a, 22)), fbm(5, 2, 16), .05, 0, -.05)
@tex
def t_willow():
    """Three hanging stems side by side, with long thin leaves down both sides. Each stem is a third of the width, so a strand of a willow is one of them."""
    r = np.random.default_rng(33); a = np.full((N, N), .24); al = np.zeros((N, N)); L = []
    for i in range(3):
        for k in range(26): L.append((i, k*N/26+r.uniform(-2, 2), 1 if (k+i) % 2 else -1, r.uniform(25, 39), r.uniform(2.3, 3.4), r.uniform(.40, .74), r.random()))
    r.shuffle(L)
    for n, (i, cy, side, ln, w, an, q) in enumerate(L):
        cx = (int(i)+.5)*N/3+1.6*np.sin(cy/N*2*np.pi+i*2); dx = (X-cx+N/2) % N-N/2; dy = (Y-cy+N/2) % N-N/2
        u = (dx*side*np.sin(an)+dy*np.cos(an))/ln; v = dx*side*np.cos(an)-dy*np.sin(an)-1.6*np.sin(u*np.pi); m = (u > 0) & (u < 1) & (np.abs(v) < w*np.sin(np.pi*np.clip(u, 0, 1)**.72)); t = .45+.20*n/len(L)+(q-.5)*.10
        a = np.where(m, t+.05*(v < 0)-.08*(np.abs(v) < .6)+.04*u, a); al = np.where(m, 1, al)
    for i in range(3): cx = (i+.5)*N/3+1.6*np.sin(Y/N*2*np.pi+i*2); m = np.abs(X-cx) < 1.1; a = np.where(m, .40, a); al = np.where(m, 1, al)
    img = warm(grey(steps(a, 18)), noise(3, 6, 5), .08, .0, -.10); return np.dstack([img, al])

if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True); sheet = Image.new("RGB", (8*(N+6), 4*(N+6)), (40, 40, 40))
    for i, (n, f) in enumerate(LAYERS):
        a = f(); im = Image.fromarray((np.clip(a, 0, 1)*255).round().astype(np.uint8), "RGBA" if a.shape[2] == 4 else "RGB").convert("RGBA"); im.save(f"{OUT}/{i:02d}_{n}.png"); sheet.paste(im.convert("RGB"), ((i % 8)*(N+6)+3, (i//8)*(N+6)+3))
        print(i, n, "mean %.3f" % a[..., :3].mean())
    if len(sys.argv) > 1: sheet.save(sys.argv[1])
