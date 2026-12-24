"""Builds the body that every person in the game shares, with real elbows, knees, hands and feet, and all the clothes, hair and
armour that go on it. Run: blender-python tools/build_people.py
Each object is one part. The game switches parts on, dyes them by material name and joins them into a single mesh.
People face -Y in Blender (+Z in the game). Their left hand is at +X."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from blender_lib import *
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); OUT = os.path.join(ROOT, "assets/models")
W = "#ffffff"; G = "#dcdcdc"; D = "#b8b8b8"; GOLD = "#d8b84a"; LEATHER = dye("#5a3b22", "metal"); DARK = "#2a2018"
BONES = {"hips": (None, (0, 0, .96)), "torso": ("hips", (0, 0, 1.05)), "chest": ("torso", (0, 0, 1.26)), "head": ("chest", (0, .005, 1.545)), "jaw": ("head", (0, -.02, 1.665)),
         "cloak": ("chest", (0, .115, 1.47)), "cloak2": ("cloak", (0, .17, 1.05))}
for s, x in (("R", -1), ("L", 1)):
    BONES.update({"arm"+s: ("chest", (x*.188, 0, 1.455)), "fore"+s: ("arm"+s, (x*.243, .006, 1.185)), "hand"+s: ("fore"+s, (x*.256, -.02, .950)), "leg"+s: ("hips", (x*.090, 0, .925)), "shin"+s: ("leg"+s, (x*.097, -.012, .50)), "foot"+s: ("shin"+s, (x*.098, .012, .105))})
PARTS = {}
def part(f): PARTS[f.__name__] = f; return f
def M(seed=7): m = Mesh(seed); m.jit = .015; m.aod = .22; m.ao = .8; m.grad = (.94, 1.03); m.smooth = 60; return m

# ------------------------------------------------------------------ the shape of the body
# height, half width, front depth, back depth
TORSO = [(.905, .170, .104, .112), (.985, .163, .106, .114), (1.06, .145, .100, .100), (1.15, .153, .110, .106), (1.26, .182, .128, .118), (1.37, .196, .129, .120), (1.45, .176, .102, .104), (1.505, .108, .074, .082), (1.54, .066, .060, .064)]
TB = ["hips", "hips", ("hips", "torso", .5), ("torso", "chest", .75), ("torso", "chest", .2), "chest", "chest", "chest", ("chest", "head", .7)]
def body(g=0.0, lo=0, hi=9, n=10, flare=None):
    """Rings of the chest and belly, g bigger all round. flare changes single rings: {ring: (dx, dy)}."""
    out = []
    for i, (z, rx, f, b) in enumerate(TORSO[lo:hi]):
        dx, dy = (flare or {}).get(i+lo, (0, 0)); out.append(oval((0, 0, z), rx+g+dx, f+g+dy, n, 2.35, back=b+g+dy))
    return out
ARM = [((.120, 0, 1.448), .062), ((.176, .0, 1.452), .071), ((.221, 0, 1.405), .071), ((.235, 0, 1.32), .061), ((.241, .004, 1.235), .052), ((.243, .006, 1.185), .050), ((.246, .0, 1.135), .054), ((.251, -.011, 1.04), .047), ((.256, -.02, .955), .035)]
def AB(s): a, f = "arm"+s, "fore"+s; return [("chest", a, .8), ("chest", a, .35), a, a, (a, f, .85), (a, f, .5), (a, f, .12), f, f]
def arm(x, g=0.0, lo=0, hi=9, grow=None, n=6):
    p = ARM[lo:hi]; r = [q[1]+g+((grow or {}).get(i+lo, 0)) for i, q in enumerate(p)]; return tube([(x*q[0][0], q[0][1], q[0][2]) for q in p], [(k, k*1.06) for k in r], n, 2.2)
LEG = [((.080, 0, .965), (.078, .098)), ((.088, -.001, .88), (.085, .101)), ((.093, -.004, .74), (.078, .092)), ((.096, -.008, .60), (.067, .078)), ((.097, -.012, .50), (.061, .072)), ((.097, -.004, .43), (.058, .066)), ((.098, .010, .34), (.061, .072)), ((.098, .013, .20), (.047, .054)), ((.098, .012, .10), (.041, .047))]
def LB(s): a, f = "leg"+s, "shin"+s; return [("hips", a, .7), ("hips", a, .25), a, (a, f, .92), (a, f, .5), (a, f, .08), f, f, f]
def leg(x, g=0.0, lo=0, hi=9, grow=None, n=6):
    p = LEG[lo:hi]; return tube([(x*q[0][0], q[0][1], q[0][2]) for q in p], [(q[1][0]+g+(grow or {}).get(i+lo, 0), q[1][1]+g+(grow or {}).get(i+lo, 0)) for i, q in enumerate(p)], n, 2.2)
SIDES = (("R", -1), ("L", 1))
def flip(r, x): return r      # tube() already turns the mirrored side the right way out

# ------------------------------------------------------------------ bare body
@part
def hands(m):
    for s, x in SIDES:
        m.bone = "hand"+s; c = lambda k, i: W if k < 3 else "#f4ece8"
        r = tube([(x*.256, -.020, .965), (x*.258, -.024, .925), (x*.259, -.028, .885), (x*.254, -.030, .850), (x*.238, -.030, .832), (x*.222, -.028, .846)], [(.027, .034), (.027, .042), (.029, .046), (.026, .044), (.020, .040), (.012, .034)], 6, 2.6)
        m.loft(flip(r, x), c, "skin"); m.loft(flip(tube([(x*.248, -.052, .925), (x*.240, -.074, .892), (x*.230, -.074, .862)], [.016, .015, .010], 4), x), W, "skin")
@part
def forearms(m):
    for s, x in SIDES: m.loft(flip(arm(x, 0, 3, 9), x), W, "skin", bones=AB(s)[3:9])
@part
def neck(m): m.loft([oval((0, .004, 1.47), .066, .064, 8), oval((0, .006, 1.54), .057, .056, 8), oval((0, .008, 1.62), .054, .054, 8)], ["#e8e0dc", "#d8ccc8"], "skin", bones=["chest", ("chest", "head", .5), "head"])
HEAD = [(1.572, .040, .066, .015), (1.592, .058, .088, .035), (1.622, .073, .100, .068), (1.660, .084, .103, .090), (1.700, .090, .100, .103), (1.735, .091, .092, .108), (1.768, .092, .101, .109), (1.810, .086, .090, .103), (1.845, .066, .060, .080), (1.866, .034, .026, .042)]
def skull(z):
    z = max(HEAD[0][0], min(HEAD[-1][0], z))
    for a, b in zip(HEAD, HEAD[1:]):
        if z <= b[0]: t = (z-a[0])/(b[0]-a[0]); return [a[k]+(b[k]-a[k])*t for k in (1, 2, 3)]
def onhead(an, z, g=0.0):
    """A point on the head at angle an (0 is the left ear, -90 the nose), g above the skin."""
    rx, f, b = skull(z); x, y = math.cos(math.radians(an)), math.sin(math.radians(an)); k = (abs(x)**2.5+abs(y)**2.5)**(-1/2.5); return Vector((x*k*(rx+g), y*k*((b if y > 0 else f)+g), z))
@part
def face(m):
    m.bone = "head"; n = 12; tone = {0: "#d8c8c0", 1: "#e4d6d0", 2: "#f0e6e2", 3: W, 4: "#ece2de", 5: "#f6f0ee", 6: W, 7: W, 8: W}; rings = [[onhead(360*(i+.5)/n, h[0]) for i in range(n)] for h in HEAD]
    m.loft(rings, lambda k, i: tone[k], "skin")
    m._add([(0, -.100, 1.752), (0, -.139, 1.690), (.021, -.100, 1.684), (-.021, -.100, 1.684), (0, -.102, 1.672)], [(0, 1, 2), (0, 3, 1), (1, 4, 2), (1, 3, 4)], ["#f8f0ec", "#f8f0ec", "#c8b4ac", "#c8b4ac"], "skin")
    for x in (-1, 1):
        q = lambda a, b, c, d, y: [(a*x, y+.010*abs(a)/.05, c), (b*x, y+.010*abs(b)/.05, c), (b*x, y+.010*abs(b)/.05, d), (a*x, y+.010*abs(a)/.05, d)]; fl = [(0, 1, 2, 3)] if x > 0 else [(3, 2, 1, 0)]
        m._add(q(.017, .058, 1.722, 1.746, -.0985), fl, "#f2efe6"); m._add(q(.029, .046, 1.722, 1.746, -.1005), fl, "eye" if 0 else "#2a2420"); m._add(q(.012, .063, 1.7455, 1.752, -.1015), fl, "#6a5046", "hair")
        m._add(q(.013, .066, 1.759, 1.771, -.1055), fl, D, "hair")
        m.loft(flip(tube([(x*.086, .012, 1.712), (x*.103, .022, 1.722)], [(.034, .024), (.030, .016)], 6, 2, (0, 1, 0)), x), "#ecdcd4", "skin")
    m.bone = "jaw"; m._add([(-.030, -.1035, 1.640), (.030, -.1035, 1.640), (.026, -.1045, 1.650), (-.026, -.1045, 1.650)], [(0, 1, 2, 3)], "#9a5a4c", "skin"); m._add([(-.022, -.1040, 1.628), (.022, -.1040, 1.628), (.028, -.1060, 1.640), (-.028, -.1060, 1.640)], [(0, 1, 2, 3)], "#d89a8c", "skin")

# ------------------------------------------------------------------ hair. low: hairline height by angle, puff: how far it stands off the head
def cap(m, low, puff, rows=5, n=16, col=(W, G), top=1.870, mat="hair", back=None, jag=0.0):
    R = []
    for k in range(rows+1):
        t = k/rows; ring = []
        for i in range(n):
            an = 360*(i+.5)/n; z0 = low(an)+(jag if i % 2 else 0); z = z0+(top-z0)*(t**.85); g = puff(an, t); p = onhead(an, z, g); ring.append(Vector((p.x, p.y, z+g*.9*t)))
        R.append(ring)
    m.loft(R, lambda k, i: col[(i+k) % 2], mat, tex="fur", caps=(False, True))
def front(an): return max(0, -math.sin(math.radians(an)))     # 1 at the nose, 0 at the ears and behind
def rear(an): return max(0, math.sin(math.radians(an)))
@part
def hair(m): m.bone = "head"; cap(m, lambda a: 1.715+.085*front(a)**.7-.085*rear(a), lambda a, t: .016+.018*math.sin(math.pi*min(1, t*1.15))+.012*front(a)*t, jag=.018)
@part
def hair_crop(m): m.bone = "head"; cap(m, lambda a: 1.725+.080*front(a)**.7-.07*rear(a), lambda a, t: .009+.006*t, 4, col=(G, D))
@part
def hair_side(m): m.bone = "head"; cap(m, lambda a: 1.700+(.105 if 200 < a < 285 else .060)*front(a)**.5-.09*rear(a), lambda a, t: .018+.030*math.sin(math.pi*min(1, t*1.1))*(1.25 if a > 270 or a < 90 else .8), jag=.014)
@part
def hair_long(m): m.bone = "head"; cap(m, lambda a: 1.690+.112*front(a)**.55-.02*rear(a), lambda a, t: .020+.022*math.sin(math.pi*min(1, t*1.15))); locks(m)
@part
def under_long(m): m.bone = "head"; locks(m)
@part
def under(m):
    """The hair that shows below a hat."""
    m.bone = "head"; n = 11; R = [[onhead(-14+208*i/(n-1), z, g) for i in range(n)] for z, g in ((1.635, .008), (1.70, .018), (1.765, .020))]; m.loft(R, lambda k, i: (W, G)[i % 2], "hair", tex="fur", closed=False)
def locks(m):
    R = []; B = []
    for k, (z, g) in enumerate(((1.74, .024), (1.66, .034), (1.57, .040), (1.48, .046), (1.40, .036), (1.355, .012))):
        R.append([Vector((math.cos(math.radians(a))*(.090+g*(1 if abs(a-90) < 80 else .5)), .012+math.sin(math.radians(a))*(.100+g)*(1 if k < 3 else 1.12), z+(.03*abs(math.cos(math.radians(a))) if k > 3 else 0))) for a in range(-22, 203, 25)]); B.append("head" if k < 3 else ("head", "chest", .55 if k == 3 else .25))
    m.loft(R[::-1], lambda k, i: (W, G)[(i+k//2) % 2], "hair", tex="fur", bones=B[::-1], closed=False)
@part
def hair_tail(m):
    m.bone = "head"; cap(m, lambda a: 1.712+.095*front(a)**.6-.050*rear(a), lambda a, t: .014+.012*math.sin(math.pi*min(1, t*1.15))); m.loft(tube([(0, .110, 1.800), (0, .155, 1.800), (0, .178, 1.74), (0, .172, 1.62), (0, .160, 1.50), (0, .165, 1.43)], [.026, .034, .040, .034, .026, .006], 7), lambda k, i: (W, G)[i % 2], "hair", tex="fur", bones=["head", "head", "head", ("head", "chest", .6), ("head", "chest", .4), ("head", "chest", .4)]); m.cyl((0, .134, 1.803), .032, .032, .022, "#8a3a30", 7, (90, 0, 0))
@part
def hair_bun(m): m.bone = "head"; cap(m, lambda a: 1.712+.092*front(a)**.6-.055*rear(a), lambda a, t: .014+.012*math.sin(math.pi*min(1, t*1.15))); m.ball((0, .118, 1.815), .056, W, (1, .9, 1), 1, .05, mat="hair", tex="fur")
@part
def hair_curly(m):
    m.bone = "head"; r = random.Random(4); cap(m, lambda a: 1.690+.095*front(a)**.6-.050*rear(a), lambda a, t: .022+.022*math.sin(math.pi*min(1, t*1.1)))
    for i in range(26): a = r.uniform(-30, 210); z = r.uniform(1.70, 1.86); p = onhead(a, z, .034); m.ball(p, r.uniform(.026, .040), (W, G, D)[i % 3], sub=1, rough=.1, mat="hair", tex="fur")
@part
def hair_bald(m):
    m.bone = "head"; R = [[onhead(a, z, g) for a in range(-14, 195, 19)] for z, g in ((1.655, .010), (1.70, .020), (1.745, .022), (1.79, .008))]; m.loft(R, lambda k, i: (W, G)[i % 2], "hair", tex="fur", closed=False)
def whiskers(m, low, high, puff, n=11, a0=-158, a1=-22, rows=4, drop=0.0):
    R = []
    for k in range(rows+1):
        t = k/rows; ring = []
        for i in range(n):
            an = a0+(a1-a0)*i/(n-1); mid = 1-abs(i/(n-1)*2-1); z1 = high(mid); z0 = low(mid); z = z0+(z1-z0)*t; g = puff*(math.sin(math.pi*(.15+.75*(1-t)))*(.45+.55*mid)); p = onhead(an, max(z, 1.590), g); p.z = z; p.y -= drop*(1-t)*mid; ring.append(p)
        R.append(ring)
    m.loft(R, lambda k, i: (W, G)[(i+k) % 2], "hair", tex="fur", closed=False)
@part
def beard(m): m.bone = "head"; whiskers(m, lambda c: 1.60-.060*c, lambda c: 1.70-.052*c**.6, .034, drop=.012); moustache(m)
@part
def beard_long(m):
    m.bone = "head"; whiskers(m, lambda c: 1.60-.20*c, lambda c: 1.70-.052*c**.6, .044, drop=.030); moustache(m)
@part
def goatee(m): m.bone = "head"; whiskers(m, lambda c: 1.585-.045*c, lambda c: 1.622+.006*c, .026, 7, -118, -62, 3, .014); moustache(m)
def moustache(m):
    for x in (-1, 1): m._add([(0, -.128, 1.672), (x*.030, -.119, 1.664), (x*.050, -.106, 1.640), (x*.026, -.121, 1.650), (0, -.126, 1.656)], [(0, 4, 3, 1) if x > 0 else (1, 3, 4, 0), (1, 3, 2) if x > 0 else (2, 3, 1)], [W, G], "hair", tex="fur")
@part
def moust(m): m.bone = "head"; moustache(m)

# ------------------------------------------------------------------ clothes
def belt(m, col=LEATHER, g=.012, buckle=GOLD): m.loft([oval((0, 0, z), .146+g, .101+g, 10, 2.35) for z in (1.034, 1.082)], col, caps=(False, False), ghost=True, bones=[("hips", "torso", .6), ("hips", "torso", .5)]); m.bone = ("hips", "torso", .5); m.box((0, -.118-g*.3, 1.058), (.056, .012, .050), buckle); m.box((0, -.124-g*.3, 1.058), (.030, .008, .026), shade(col, .8))
def fold(k, i):       # painted folds: the sides and the small of the back are darker
    return ("#ececec", W, "#f8f8f8", W, "#f2f2f2", "#e4e4e4")[(i*5+k) % 6]
@part
def tunic(m):
    m.loft([oval((0, 0, .800), .204, .146, 10, 2.2, back=.152)]+body(.012, 0, 8, flare={0: (.018, .018)}), fold, "shirt", tex="cloth", bones=[("hips", "legL", .6) if 0 else "hips"]+TB[:8]); collar(m)
    for z, h in ((.806, .020),): m.loft([oval((0, 0, z-.008), .208, .150, 10, 2.2, back=.156), oval((0, 0, z+h), .203, .145, 10, 2.2, back=.151)], W, "trim", caps=(False, False), bones=["hips", "hips"])
    belt(m)
def collar(m, mat="trim"):
    m.loft([oval((0, .002, 1.492), .112, .085, 12, 2.2, (-6, 0, 0)), oval((0, .004, 1.524), .078, .072, 12, 2.0, (-8, 0, 0))], W, mat, bones=["chest", "chest"], caps=(False, False), ghost=True); m.bone = "chest"; m._add([(-.052, -.092, 1.500), (0, -.139, 1.405), (.052, -.092, 1.500)], [(0, 1, 2)], "#d8c8c0", "skin", ghost=True)
@part
def shirt(m): m.loft(body(.006, 0, 8, flare={0: (-.030, -.018), 1: (-.022, -.014)}), fold, "shirt", tex="cloth", bones=TB[:8]); collar(m, "shirt"); belt(m)
@part
def bodice(m):
    """A woman's top: narrow waist, wider hips."""
    m.loft(body(.006, 0, 8, flare={0: (-.020, -.012), 1: (-.014, -.008), 2: (-.020, -.012), 3: (-.016, -.004), 4: (-.002, .014), 5: (-.002, .026), 6: (-.002, .004)}), fold, "shirt", tex="cloth", bones=TB[:8]); collar(m); belt(m, g=-.006)
@part
def vest(m):
    """Goes over a shirt. The front stays open."""
    R = []
    for z, rx, f, b in TORSO[2:8]: R.append([p for p in oval((0, 0, z), rx+.022, f+.022, 24, 2.35, back=b+.022, start=0) if not (p.y < 0 and abs(p.x) < .040+.030*(z-1.06))])
    k = min(len(r) for r in R); idx = [sorted(r, key=lambda p: (math.atan2(p.y, p.x)-(-math.pi/2)) % (2*math.pi)) for r in R]; idx = [[r[int(round(j*(len(r)-1)/11))] for j in range(12)] for r in idx]
    m.loft(idx, fold, "trim", tex="cloth", bones=TB[2:8], closed=False, ghost=True)
@part
def apron(m):
    R = []; B = []
    for z, w, y, b in ((.62, .135, -.150, ("hips", "legL", 1)), (.80, .140, -.146, "hips"), (.95, .132, -.128, "hips"), (1.06, .112, -.124, ("hips", "torso", .5)), (1.20, .105, -.150, ("torso", "chest", .5)), (1.36, .078, -.158, "chest")): R.append([(-w, y+.035*(w/.13)**2, z), (-w*.4, y, z), (w*.4, y, z), (w, y+.035*(w/.13)**2, z)]); B.append(b)
    m.loft(R, lambda k, i: (G, W, G)[i], "trim", tex="cloth", bones=B, closed=False, ghost=True); m.bone = "chest"
    for x in (-1, 1): m._add([(x*.050, -.150, 1.35), (x*.078, -.146, 1.35), (x*.075, -.060, 1.512), (x*.055, -.066, 1.512)], [(0, 1, 2, 3) if x > 0 else (3, 2, 1, 0)], D, "trim")
@part
def sleeves(m):
    for s, x in SIDES:
        m.loft(flip(arm(x, .009, 0, 8, {7: .006}), x), fold, "shirt", tex="cloth", bones=AB(s)[:8]); m.loft(flip(tube([(x*.2505, -.010, 1.045), (x*.2555, -.019, .968)], [.060, .052], 6, 2.2), x), W, "trim", bones=["fore"+s]*2, caps=(True, True))
@part
def sleeves_short(m):
    for s, x in SIDES: m.loft(flip(arm(x, .010, 0, 5, {4: .010, 3: .004}), x), fold, "shirt", tex="cloth", bones=AB(s)[:5])
@part
def sleeves_wide(m):
    for s, x in SIDES:
        m.loft(flip(arm(x, .012, 0, 9, {4: .012, 5: .018, 6: .024, 7: .044, 8: .070}), x), fold, "shirt", tex="cloth", bones=AB(s)); m.loft(flip(tube([(x*.2550, -.017, .985), (x*.2562, -.021, .940)], [.116, .120], 8, 2.2), x), W, "trim", bones=["fore"+s]*2, caps=(False, False))
@part
def trousers(m):
    m.loft(body(.002, 0, 3), G, "legs", tex="cloth", bones=TB[:3])
    for s, x in SIDES: m.loft(flip(leg(x, .004, 0, 9), x), fold, "legs", tex="cloth", bones=LB(s))
def skirtrings(rows, n=12):
    R = []; B = []
    for z, rx, f, b in rows:
        ring = oval((0, 0, z), rx, f, n, 2.1, back=b); R.append(ring); d = max(0, min(1, (.93-z)/.75))
        def w(p):
            s = "L" if p.x > 0 else "R"; k = min(1, abs(p.x)/max(.01, rx)*1.3)*d
            if z > .92: return "hips"
            return ("leg"+s, "hips", min(.92, k*1.1)) if z > .42 else ("shin"+s, "leg"+s, .55*k+.15)
        B.append([w(p) for p in ring])
    return R, B
@part
def skirt(m):
    R, B = skirtrings([(.085, .250, .225, .240), (.16, .244, .218, .234), (.40, .216, .184, .200), (.64, .192, .152, .168), (.86, .172, .126, .136), (.98, .163, .114, .120), (1.07, .150, .106, .106)]); m.loft(R, lambda k, i: ("#e2e2e2", W, "#f0f0f0", W)[(i+k//3) % 4] if k else W, "legs", tex="cloth", bones=B); m.loft([[p*1.0+Vector((0, 0, 0)) for p in oval((0, 0, z), rx, f, 12, 2.1, back=b)] for z, rx, f, b in ((.080, .254, .229, .244), (.135, .250, .224, .240))], W, "trim", bones=B[:2], caps=(False, False))
@part
def boots(m):
    for s, x in SIDES:
        m.loft(flip(leg(x, .012, 6, 9, {6: .004, 8: .006}), x), W, "feet", bones=["shin"+s, "shin"+s, ("shin"+s, "foot"+s, .5)], tex="metal"); m.loft(flip(tube([(x*.098, .0105, .325), (x*.098, .0100, .352)], [(.082, .094), (.080, .092)], 6, 2.2), x), G, "feet", bones=["shin"+s]*2); foot(m, s, x, W, "feet")
def foot(m, s, x, col, mat, g=0.0, sole="#6a6460"):
    m.bone = "foot"+s; c = x*.100; Y = [(.080, .038, .028, .084), (.040, .050, .025, .126), (-.040, .052, .024, .102), (-.115, .057, .024, .072), (-.188, .034, .027, .044)]
    R = [[(c+dx*(w+g), y, z) for dx, z in ((-1, lo), (-1.0, lo+(hi-lo)*.55), (-.62, hi+g), (.62, hi+g), (1.0, lo+(hi-lo)*.55), (1, lo))] for y, w, lo, hi in Y]; m.loft(R, col, mat, tex="metal")
    m.loft([[(c+dx*(w+g+.006), y*1.03, z) for dx, z in ((-1, 0), (-1, .028), (1, .028), (1, 0))] for y, w, lo, hi in Y], sole, mat)
@part
def shoes(m):
    for s, x in SIDES: foot(m, s, x, W, "feet"); m.loft(flip(tube([(x*.098, .012, .085), (x*.098, .012, .130)], [(.050, .056), (.052, .058)], 6), x), G, "feet", bones=[("shin"+s, "foot"+s, .4)]*2)
@part
def bare_feet(m):
    for s, x in SIDES: foot(m, s, x, W, "skin", -.006, "#c8b0a4")
@part
def cape(m):
    R = []; B = []
    for z, w, y, bow, b in ((1.500, .120, .060, .020, "chest"), (1.455, .195, .125, .030, "chest"), (1.30, .215, .165, .030, ("cloak", "chest", .8)), (1.10, .232, .185, .030, "cloak"), (.90, .250, .205, .034, ("cloak2", "cloak", .5)), (.66, .268, .222, .038, "cloak2"), (.40, .285, .236, .040, "cloak2"), (.205, .292, .244, .040, "cloak2")):
        R.append([(w*t, y-bow*(abs(t)**2)*2.2+(.018 if i % 2 else 0), z) for i, t in enumerate((-1, -.66, -.33, 0, .33, .66, 1))]); B.append(b)
    m.loft([list(reversed(r)) for r in R], lambda k, i: (G, W, D, W, D, W)[i], "cape", tex="cloth", bones=B, closed=False); m.bone = "chest"; [m.ball((x*.135, -.062, 1.480), .022, GOLD) for x in (-1, 1)]; m._add([(-.13, -.074, 1.488), (.13, -.074, 1.488), (.12, -.096, 1.470), (-.12, -.096, 1.470)], [(3, 2, 1, 0)], D, "cape")
# The Long Cape is sewn a band at a time, so every band is a part of its own, and has a dye of its own.
CAPE = ((1.500, .120, .060, .020), (1.455, .195, .125, .030), (1.30, .215, .165, .030), (1.10, .232, .185, .030), (.90, .250, .205, .034), (.66, .268, .222, .038), (.40, .285, .236, .040), (.170, .292, .244, .040)); BANDS = 25
def hem(z):
    """One row across the cape at a height, and the bones that carry it."""
    for a, b in zip(CAPE, CAPE[1:]):
        if z >= b[0]-1e-6: t = (a[0]-z)/(a[0]-b[0]); w, y, bow = [a[k]+(b[k]-a[k])*t for k in (1, 2, 3)]; break
    row = [(w*t, y-bow*(abs(t)**2)*2.2+(.018 if i % 2 else 0), z) for i, t in enumerate((-1, -.66, -.33, 0, .33, .66, 1))]
    bone = "chest" if z > 1.455 else (("cloak", "chest", .8*(1.455-z)/.155) if z > 1.30 else (("cloak", "chest", .8+.2*(1.30-z)/.20) if z > 1.10 else (("cloak2", "cloak", (1.10-z)/.44) if z > .66 else "cloak2")))
    return list(reversed(row)), bone
def band(k):
    top, tall = 1.345, (1.345-.170)/BANDS; z = top-k*tall      # below the hood, so that the first one can be seen
    def f(m):
        rows = [hem(z), hem(z-tall*.82), hem(z-tall)]
        m.loft([r[0] for r in rows], lambda j, i: (("#cfcfcf", W, G, W, G, W)[i], D)[j], "band_%d" % k, tex="cloth", bones=[r[1] for r in rows], closed=False)
    return f
for k in range(BANDS): PARTS["band_%d" % k] = band(k)
@part
def clasp(m):
    rows = [hem(z) for z in (1.500, 1.455, 1.400, 1.345)]; m.loft([r[0] for r in rows], lambda j, i: (G, W, D, W, D, W)[i], "cape", tex="cloth", bones=[r[1] for r in rows], closed=False)
    m.bone = "chest"; [m.ball((x*.135, -.062, 1.480), .022, GOLD) for x in (-1, 1)]; m._add([(-.13, -.074, 1.488), (.13, -.074, 1.488), (.12, -.096, 1.470), (-.12, -.096, 1.470)], [(3, 2, 1, 0)], D, "cape")
@part
def hood(m):
    m.bone = "head"; n = 14; R = []
    for z, rx, f, b in ((1.53, .118, .050, .115), (1.60, .122, .060, .125), (1.68, .124, .072, .138), (1.76, .120, .080, .142), (1.83, .104, .070, .130), (1.885, .066, .036, .100), (1.905, .022, .0, .070)): R.append([(math.cos(math.radians(a))*rx, (b if math.sin(math.radians(a)) > 0 else f*1.45)*math.sin(math.radians(a)), z+.012*math.sin(math.radians(a))) for a in [-52+284*i/(n-1) for i in range(n)]])
    m.loft(R, fold, "head", tex="cloth", closed=False); m.loft([oval((0, .008, 1.445), .190, .125, 12, 2.2), oval((0, .008, 1.505), .150, .112, 12, 2.2), oval((0, .010, 1.56), .118, .100, 12)], G, "head", tex="cloth", bones=["chest", "chest", ("chest", "head", .5)], caps=(False, False))

# ------------------------------------------------------------------ armour. "plate" is the metal, "trim" the edging
def grate(m, z, y, w=.150, h=.150):
    """The stove door: a frame, the dark, a coal that is still going, and bars."""
    m.box((0, y, z), (w, .026, h), W, mat="trim", tex="metal"); m.box((0, y-.010, z), (w*.76, .022, h*.74), "#17100e"); m.box((0, y-.014, z-h*.22), (w*.68, .022, h*.30), "#ff7a20"); m.ball((-w*.12, y-.022, z-h*.12), h*.13, "#ffb040", (1.2, .5, 1)); m.ball((w*.14, y-.022, z-h*.14), h*.11, "#ff9a30", (1.2, .5, 1))
    [m.box((x*w*.22, y-.026, z), (w*.075, .012, h*.80), W, mat="trim", tex="metal") for x in (-1, 0, 1)]; m.box((w*.52, y-.010, z), (.012, .022, .040), D, mat="trim")
def quilt(m, rows, n=20):
    """A padded skirt in the colour of the trim, sewn in upright rolls."""
    m.loft([[p*1.0 if i % 2 else Vector((p.x*.935, p.y*.935, p.z)) for i, p in enumerate(oval((0, .004, z), rx, ry, n, 2.2))] for z, rx, ry in rows], lambda k, i: (W, G)[i % 2], "trim", tex="cloth", bones=["hips"]*len(rows), caps=(False, False))
@part
def plate(m):
    """Hearthplate. There is a little grate over the heart, to put a coal in, because it is cold on the moor. Quilted underneath."""
    R = body(.026, 2, 8, 16, {2: (.0, .0), 3: (.004, .006), 4: (.008, .014), 5: (.010, .014), 6: (.006, .008), 7: (.004, .004)})
    m.loft(R, lambda k, i: (W, "#f4f4f4", "#e8e8e8")[(k+i//3) % 3], "plate", tex="metal", bones=TB[2:8]); m.bone = "chest"
    grate(m, 1.318, -.166)
    for x in (-1, 1): [m.ball((x*.118, -.150+.02*abs(z-1.32), z), .011, W, (1, .6, 1), mat="trim") for z in (1.22, 1.42)]
    m.loft([oval((0, 0, 1.000), .172, .124, 16, 2.3), oval((0, 0, 1.062), .158, .114, 16, 2.3)], W, "plate", tex="metal", bones=["hips", "hips"], caps=(False, False))
    quilt(m, ((1.020, .162, .114), (.940, .184, .136), (.862, .204, .156), (.800, .214, .166)))
    m.loft([oval((0, .004, 1.480), .126, .100, 12), oval((0, .004, 1.545), .092, .090, 12), oval((0, .004, 1.585), .102, .100, 12)], [G, W], "trim", tex="cloth", bones=["chest", ("chest", "head", .7), ("chest", "head", .6)], caps=(False, False)); belt(m, g=.034)
@part
def plate_arms(m):
    """Quilted sleeves, a pot lid on each shoulder, and iron from the elbow down."""
    for s, x in SIDES:
        a, f = "arm"+s, "fore"+s; m.loft(flip(arm(x, .018, 1, 6, {2: .010, 4: .008}), x), lambda k, i: (W, G)[(k+i) % 2], "trim", tex="cloth", bones=[("chest", a, .5), a, a, (a, f, .85), (a, f, .5)]); m.bone = a
        m.lathe([(.004, .052), (.048, .046), (.094, .022), (.116, -.012), (.122, -.026), (.108, -.022)], W, 12, pos=(x*.222, 0, 1.492), rot=(0, x*38, 0), mat="plate", tex="metal"); m.ring((x*.206, 0, 1.471), .118, .011, W, 12, 4, (0, x*38, 0), mat="trim", tex="metal"); m.ball((x*.262, 0, 1.543), .024, W, mat="trim", tex="metal")
        m.loft(flip(arm(x, .017, 6, 9, {6: .012, 8: .012}), x), W, "plate", tex="metal", bones=[f]*3); m.loft(flip(tube([(x*.2455, .002, 1.150), (x*.247, -.002, 1.122)], [.074, .070], 8), x), W, "trim", tex="metal", bones=[f]*2)
@part
def gauntlets(m):
    for s, x in SIDES:
        m.bone = "hand"+s; m.loft(flip(tube([(x*.2505, -.009, 1.055), (x*.254, -.016, .990), (x*.256, -.020, .950)], [.076, .060, .044], 8, 2.2), x), [W, G], "hands", tex="metal", bones=["fore"+s]*3)
        m.loft(flip(tube([(x*.256, -.020, .965), (x*.258, -.024, .925), (x*.259, -.028, .882), (x*.254, -.030, .845), (x*.236, -.030, .824), (x*.219, -.028, .842)], [(.034, .041), (.034, .049), (.036, .053), (.033, .051), (.027, .047), (.016, .040)], 6, 2.6), x), lambda k, i: (W, G, D, W, G)[k], "hands", tex="metal"); m.loft(flip(tube([(x*.248, -.054, .925), (x*.240, -.080, .890), (x*.230, -.080, .856)], [.021, .020, .014], 4), x), G, "hands", tex="metal")
@part
def plate_legs(m):
    m.loft(body(.006, 0, 3), G, "legs", tex="mail", bones=TB[:3])
    for s, x in SIDES:
        a, f = "leg"+s, "shin"+s; m.loft(flip(leg(x, .014, 0, 4), x), lambda k, i: (G, W, W)[k], "legs", tex="metal", bones=LB(s)[:4]); m.loft(flip(leg(x, .006, 3, 6), x), D, "legs", tex="mail", bones=LB(s)[3:6]); m.loft(flip(leg(x, .016, 5, 9, {5: .006, 6: .004, 8: .010}), x), W, "legs", tex="metal", bones=LB(s)[5:9])
        m.loft(flip(tube([(x*.097, -.014, .575), (x*.097, -.030, .505), (x*.097, -.018, .435)], [(.072, .076), (.082, .092), (.070, .074)], 8), x), W, "trim", tex="metal", bones=[(a, f, .7), (a, f, .5), (a, f, .3)])
@part
def sabatons(m):
    for s, x in SIDES: foot(m, s, x, W, "feet", .008); [m.loft([[(x*.100+dx*(w+.012), y, z) for dx, z in ((1, .030), (.95, h*.6), (.55, h+.012), (-.55, h+.012), (-.95, h*.6), (-1, .030))] for y, w, h in ((y0, .055, h0), (y0-.045, .057, h0-.018))], G, "feet", tex="metal", bones=["foot"+s]*2, caps=(False, False)) for y0, h0 in ((-.02, .125), (-.065, .102), (-.11, .082))]; m.loft(flip(tube([(x*.098, .012, .10), (x*.098, .012, .165)], [(.056, .064), (.060, .066)], 8), x), W, "feet", tex="metal", bones=[("shin"+s, "foot"+s, .4)]*2)
@part
def helm(m):
    """A kettle hat: a pot with a brim, which it often is. The face shows. Mail behind, and a flame on the top."""
    m.bone = "head"; at = lambda z, rx, f, b, n=16: oval((0, .006, z), rx, f, n, 2.1, back=b)
    m.loft([at(1.782, .116, .126, .132), at(1.822, .114, .122, .130), at(1.866, .092, .096, .108), at(1.902, .052, .054, .064), at(1.916, .014, .014, .018)], lambda k, i: (W, "#f2f2f2", W, G)[k], "head", tex="metal", caps=(False, True))
    m.loft([at(1.786, .112, .122, .128), at(1.760, .176, .188, .194), at(1.732, .206, .220, .226), at(1.726, .202, .216, .222), at(1.752, .172, .184, .190), at(1.776, .108, .118, .124)], lambda k, i: (W, G, W, D, D)[k], "head", tex="metal", caps=(False, False))
    m.ring((0, .006, 1.730), .213, .009, W, 16, 4, scale=(1, 1.06, 1), mat="trim", tex="metal"); m.loft([at(1.784, .121, .131, .137), at(1.806, .119, .128, .135)], W, "trim", tex="metal", caps=(False, False))
    [m.ball((math.cos(an)*.121, .006+math.sin(an)*.132, 1.795), .009, W, mat="head") for an in [k*math.pi/4 for k in range(8)]]
    m.loft([oval((0, .006, z), r, r, 6) for z, r in ((1.908, .016), (1.932, .028), (1.962, .020), (2.000, .003))], [W, W, G], "trim", tex="metal")
    P = [[(math.cos(math.radians(a))*(.102+g), .006+math.sin(math.radians(a))*(.120+g), z) for a in range(-24, 205, 19)] for z, g in ((1.50, .034), (1.57, .018), (1.66, .006), (1.775, .002))]; m.loft(P, G, "head", tex="mail", bones=["chest", ("chest", "head", .4), "head", "head"], closed=False)
@part
def helm_open(m):
    """Pointed helmet with a brim and a nose guard. The face shows."""
    m.bone = "head"; R = [oval((0, .006, z), rx, f, 14, 2.1, back=b) for z, rx, f, b in ((1.768, .110, .122, .128), (1.785, .108, .118, .126), (1.815, .100, .106, .117), (1.855, .078, .080, .092), (1.900, .044, .044, .052), (1.950, .006, .006, .006))]; m.loft(R, [W, W, G, W, W], "head", tex="metal", caps=(False, True)); m.loft([oval((0, .006, 1.752), .119, .132, 14, 2.1, back=.137), oval((0, .006, 1.785), .113, .124, 14, 2.1, back=.131)], W, "trim", tex="metal", caps=(False, False)); m.box((0, -.134, 1.728), (.018, .012, .085), W, mat="trim", tex="metal")
    P = [[(math.cos(math.radians(a))*(.104+g), .006+math.sin(math.radians(a))*(.122+g), z) for a in range(-18, 199, 18)] for z, g in ((1.48, .034), (1.56, .020), (1.66, .006), (1.76, .002))]; m.loft(P, G, "head", tex="mail", bones=["chest", ("chest", "head", .4), "head", "head"], closed=False)
@part
def coif(m): PARTS["hood"](m)
@part
def wizhat(m):
    """Felt, with candles round the brim. It is how you read in the dark, and how you can tell who is going to be a magician much longer."""
    m.bone = "head"; tilt = (6, 0, 0); n = 16; wave = lambda i: .013*math.sin(i*2.4)+.008*math.sin(i*1.1)
    ring = lambda z, rx, ry: [Vector((p.x, p.y, p.z+wave(i)*(1 if rx > .15 else 0))) for i, p in enumerate(oval((0, .010, z), rx, ry, n, 2, tilt))]
    m.loft([ring(1.762, .232, .244), ring(1.774, .238, .250), ring(1.788, .170, .180), ring(1.792, .120, .130)], [D, W, W], "head", tex="cloth")
    m.loft([oval((0, .010, 1.784), .119, .128, 12, 2, tilt), oval((.004, .016, 1.850), .116, .122, 12, 2, tilt), oval((.012, .030, 1.905), .104, .106, 12, 2, (12, 8, 0)), oval((.018, .040, 1.928), .076, .078, 12, 2, (14, 10, 0)), oval((.016, .040, 1.910), .040, .042, 12, 2, (14, 10, 0))], lambda k, i: ((W, G), (W, G), (W, W), (D, D))[k][i % 2], "head", tex="cloth")
    m.loft([oval((0, .010, 1.790), .123, .132, 12, 2, tilt), oval((.001, .012, 1.820), .121, .129, 12, 2, tilt)], W, "trim", caps=(False, False))
    for an, h in ((-58, .062), (-122, .040), (-12, .046), (195, .070), (100, .034)):
        a = math.radians(an); x, y = math.cos(a)*.178, .010+math.sin(a)*.188; z = 1.786-.104*(y-.010); m.cyl((x, y, z-.006), .026, .022, .012, "#e8dcb8", 7, base=True); m.cyl((x, y, z), .0165, .0150, h, "#f4ecd0", 7, base=True); m.cyl((x, y, z+h), .003, .002, .010, "#2a2018", 4, base=True); m.ball((x, y, z+h+.022), .0125, "#ffb040", (1, 1, 1.9)); m.ball((x, y-.004, z+h+.018), .0075, "#fff0a0", (1, 1, 1.6))
@part
def strawhat(m): m.bone = "head"; m.loft([oval((0, .010, 1.782), .205, .215, 14, 2, (6, 0, 0)), oval((0, .010, 1.796), .200, .210, 14, 2, (6, 0, 0)), oval((0, .010, 1.812), .112, .122, 14, 2, (6, 0, 0)), oval((0, .014, 1.885), .094, .102, 14, 2, (6, 0, 0)), oval((0, .014, 1.905), .050, .056, 14, 2, (6, 0, 0))], [D, W, W, G], "head", tex="straw"); m.loft([oval((0, .010, 1.808), .117, .127, 14, 2, (6, 0, 0)), oval((0, .011, 1.836), .110, .120, 14, 2, (6, 0, 0))], W, "trim", caps=(False, False))
@part
def crown(m):
    m.bone = "head"; n = 16; a = oval((0, .006, 1.792), .102, .112, n, 2.1, back=.118); b = oval((0, .006, 1.838), .108, .118, n, 2.1, back=.124); c = [Vector((p.x*1.05, p.y*1.05, 1.905 if i % 4 == 1 else (1.852 if i % 4 != 3 else 1.872))) for i, p in enumerate(b)]; m.loft([a, b, c], [GOLD, "#f2d060"], tex="metal", caps=(False, False)); m.box((0, -.120, 1.822), (.030, .014, .036), "#7fe0d8", (0, 45, 0)); [m.box((x*.106, -.02, 1.820), (.014, .024, .024), "#c83040") for x in (-1, 1)]
@part
def bicorne(m):
    m.bone = "head"; P = [(-.215, 1.742), (.215, 1.742), (.190, 1.800), (.095, 1.885), (0, 1.918), (-.095, 1.885), (-.190, 1.800)]
    m.poly(P, .030, W, pos=(0, -.112, 0), rot=(8, 0, 0), mat="head", tex="cloth"); m.poly([(x*.9, z-.008) for x, z in P], .030, G, pos=(0, .100, 0), rot=(-6, 0, 0), mat="head", tex="cloth"); m.loft([oval((0, .006, z), rx, ry, 12, 2) for z, rx, ry in ((1.748, .108, .120), (1.830, .104, .112), (1.880, .070, .078))], G, "head", tex="cloth"); m.box((0, -.140, 1.762), (.400, .010, .014), GOLD, (8, 0, 0)); m.cyl((.085, -.128, 1.830), .026, .026, .012, "#b52a2a", 9, (98, 0, 0)); m.ball((.085, -.136, 1.830), .011, GOLD)
@part
def cook_hat(m): m.bone = "head"; m.loft([oval((0, .008, 1.775), .108, .118, 12), oval((0, .008, 1.830), .108, .118, 12), oval((0, .010, 1.850), .136, .146, 12), oval((0, .012, 1.915), .134, .142, 12), oval((0, .012, 1.950), .080, .086, 12)], [G, W, W, G], "head", tex="cloth")
@part
def jerkin(m):
    m.loft([oval((0, 0, .795), .210, .152, 10, 2.2, back=.158)]+body(.020, 0, 8, flare={0: (.018, .018)}), lambda k, i: (G, W, W, G, W, "#f0f0f0")[(i+k) % 6], "shirt", tex="metal", bones=["hips"]+TB[:8]); m.bone = "chest"
    for z in (1.17, 1.25, 1.33, 1.41):
        for a in (-24, 24): m.box((0, -.154+.09*max(0, z-1.36)+.05*max(0, 1.22-z), z), (.070, .010, .011), "#d8ccac", (0, a, 0))
    for s, x in SIDES: m.loft(flip(tube([(x*.150, 0, 1.505), (x*.215, 0, 1.480), (x*.262, 0, 1.400)], [.046, .080, .090], 8), x), W, "trim", tex="metal", bones=[("chest", "arm"+s, .5), ("arm"+s, "chest", .7), "arm"+s], caps=(True, False))
    belt(m, g=.024)
@part
def robe(m):
    m.loft([oval((0, 0, .860), .182, .132, 10, 2.2, back=.138)]+body(.014, 0, 8, 10), fold, "shirt", tex="cloth", bones=["hips"]+TB[:8])
    R = [[(x*(.024+.05*max(0, z-1.30)), -(f+.024+.006), z) for x in (-1, 0, 1)] for z, rx, f, b in TORSO[:7]]; m.loft(R, W, "trim", bones=TB[:7], closed=False, ghost=True); collar(m); belt(m, "#4a3a2a", .018)
@part
def necklace(m): m.loft([[Vector((math.cos(math.radians(a))*(.098+g), .010+math.sin(math.radians(a))*(.088+g)-.045*max(0, -math.sin(math.radians(a))), 1.522-.085*max(0, -math.sin(math.radians(a)))+dz)) for a in range(0, 360, 24)] for g, dz in ((.016, -.008), (.020, .004), (.012, .008))], W, "neck", bones=["chest"]*3, caps=(False, False), ghost=True); m.bone = "chest"; m.ball((0, -.156, 1.418), .022, W, (1, .6, 1.2), mat="gem"); m.ring((0, -.152, 1.418), .024, .006, W, 8, 4, (90, 0, 0), mat="neck")

# ------------------------------------------------------------------ what people wear to cross a moor. "scarf" is the wool
@part
def mantle(m):
    """The shoulders of a cloak, with the hood lying down behind. It goes with the cape, unless there are pot lids in the way."""
    n = 18; rows = []
    for k, (z, rx, f, b) in enumerate(((1.560, .092, .086, .096), (1.515, .128, .100, .120), (1.465, .222, .126, .138), (1.395, .272, .150, .160), (1.315, .284, .164, .172))):
        rows.append([Vector((p.x, p.y, p.z-(.030*abs(math.sin(i*1.7)) if k == 4 else 0)+(.05*max(0, -p.y/.16) if k == 4 else 0))) for i, p in enumerate(oval((0, .002, z), rx, f, n, 2.1, back=b))])
    m.loft(rows, lambda k, i: (G, W, W, (G, W)[i % 2])[k], "cape", tex="cloth", bones=[("chest", "head", .8), "chest", "chest", "chest", "chest"], caps=(False, False)); m.bone = "chest"
    m.loft([oval((0, .105+dy, z), rx, ry, 10, 2, (-24, 0, 0)) for z, rx, ry, dy in ((1.475, .030, .020, .060), (1.500, .096, .052, .036), (1.545, .118, .062, .020), (1.590, .112, .052, .012), (1.584, .086, .034, .010))], [D, G, W, G], "cape", tex="cloth"); m.ball((0, -.122, 1.476), .021, GOLD, (1, .6, 1)); m.ball((0, -.134, 1.476), .010, "#ff8a30")
@part
def scarf(m):
    m.loft([oval((0, .004, z), rx, ry, 12, 2.1) for z, rx, ry in ((1.492, .100, .086), (1.505, .126, .112), (1.538, .124, .114), (1.566, .110, .104), (1.572, .086, .084))], lambda k, i: (G, W, (W, G)[i % 2], G)[k], "scarf", tex="cloth", bones=["chest", "chest", ("chest", "head", .8), ("chest", "head", .6), ("chest", "head", .6)], caps=(False, False)); m.bone = "chest"
    m.loft([[(.050+dx*w, y, z) for dx, y in ((-1, y0), (1, y0), (1, y0-.018), (-1, y0-.018))] for z, y0, w in ((1.540, -.112, .024), (1.480, -.128, .034), (1.400, -.142, .036), (1.310, -.150, .038))], [W, G, W], "scarf", tex="cloth"); [m.box((.050+dx, -.158, 1.292), (.012, .010, .036), D, mat="scarf") for dx in (-.026, 0, .026)]
@part
def pack(m):
    """A bedroll, a sack, and a pan that bangs."""
    m.bone = "chest"; m.cyl((-.215, .205, 1.440), .074, .074, .430, W, 10, (0, 90, 0), mat="scarf", base=True, tex="cloth"); [m.cyl((x-.012, .205, 1.440), .079, .079, .024, LEATHER, 10, (0, 90, 0), base=True) for x in (-.12, .12)]
    m.loft([oval((0, .190, z), rx, ry, 10, 2.6) for z, rx, ry in ((1.060, .110, .060), (1.080, .148, .084), (1.220, .152, .092), (1.340, .128, .078), (1.366, .060, .040))], lambda k, i: ("#a89470", "#b8a47c", "#b09a72", "#98845e")[k], tex="cloth"); m.box((0, .268, 1.200), (.150, .036, .120), "#8a7450"); m.box((0, .286, 1.246), (.160, .014, .050), LEATHER)
    for x in (-1, 1): m.loft([[(x*(px-.016), py, pz), (x*(px+.016), py, pz), (x*(px+.016), py-.010, pz+.004), (x*(px-.016), py-.010, pz+.004)] for px, py, pz in ((.105, .120, 1.500), (.110, .010, 1.535), (.108, -.112, 1.440), (.118, -.146, 1.300), (.150, -.090, 1.170))], LEATHER)
    m.cyl((.165, .200, 1.190), .066, .058, .022, "#3a3a42", 10, (0, 90, 12), base=True, tex="metal"); m.box((.182, .200, 1.300), (.012, .016, .110), "#3a3a42")
@part
def lamp(m):
    """A lantern on the belt, and a pouch on the other side."""
    m.bone = "hips"; m.box((-.176, -.030, .985), (.052, .086, .080), LEATHER); m.box((-.196, -.030, 1.006), (.020, .090, .040), "#4a3020"); x, y = .204, -.020; m.box((x, y, 1.004), (.010, .010, .050), "#3a3a42"); m.cyl((x, y, .962), .040, .012, .026, "#3a3a42", 6, base=True, tex="metal"); m.cyl((x, y, .894), .030, .034, .068, "#ffc860", 6, base=True); m.ball((x, y, .926), .020, "#fff0b0", (1, 1, 1.4)); m.cyl((x, y, .876), .042, .040, .020, "#3a3a42", 6, base=True, tex="metal"); [m.box((x+math.cos(a)*.034, y+math.sin(a)*.034, .928), (.008, .008, .072), "#3a3a42") for a in (0, 1.57, 3.14, 4.71)]
@part
def widehat(m):
    """Felt, and a long time out in the rain, with something that was a feather."""
    m.bone = "head"; n = 16; ring = lambda z, rx, ry: [Vector((p.x, p.y, p.z-.034*(rx > .15)*abs(math.cos(i/n*math.tau))**2*(1.4 if rx > .19 else .6))) for i, p in enumerate(oval((0, .012, z), rx, ry, n, 2, (4, 0, 0)))]
    m.loft([ring(1.776, .208, .232), ring(1.786, .214, .238), ring(1.794, .160, .180), ring(1.796, .116, .126)], [D, W, W], "head", tex="cloth"); m.loft([oval((0, .010, 1.788), .116, .126, 12, 2), oval((0, .012, 1.850), .108, .116, 12, 2), oval((0, .014, 1.898), .088, .098, 12, 2), oval((0, .014, 1.882), .030, .070, 12, 2)], lambda k, i: (W, W, D)[k], "head", tex="cloth"); m.loft([oval((0, .010, 1.794), .120, .130, 12, 2), oval((0, .010, 1.822), .117, .127, 12, 2)], W, "trim", caps=(False, False))
    m.loft([[(.118+dx, y-w, z), (.124+dx, y, z+.004), (.118+dx, y+w, z)] for dx, y, z, w in ((0, .030, 1.810, .006), (.012, .070, 1.860, .026), (.020, .120, 1.910, .030), (.020, .172, 1.944, .018), (.018, .205, 1.950, .003))], W, "scarf")

# ------------------------------------------------------------------ monsters that share the body, so they get every animation and can wear anything
@part
def goblin_face(m):
    m.bone = "head"; n = 12; prof = [(1.560, .044, .072, .020), (1.590, .078, .108, .045), (1.625, .098, .118, .080), (1.665, .104, .112, .104), (1.705, .106, .098, .116), (1.745, .104, .104, .118), (1.790, .088, .082, .104), (1.825, .056, .046, .070), (1.840, .020, .016, .026)]
    m.loft([oval((0, 0, z), rx, f, n, 2.4, back=b) for z, rx, f, b in prof], lambda k, i: ("#c8ccb8", "#dfe2d0", "#eef0e4", W, "#dfe2d0", W, W, "#f4f4ec")[k], "skin")
    m.loft([[(-.020, -.092, 1.742), (.020, -.092, 1.742), (0, -.082, 1.752)], [(-.026, -.150, 1.700), (.026, -.150, 1.700), (0, -.140, 1.728)], [(-.022, -.196, 1.655), (.022, -.196, 1.655), (0, -.206, 1.676)], [(-.004, -.188, 1.632), (.004, -.188, 1.632), (0, -.200, 1.636)]], [W, "#eef0e4", "#dfe2d0"], "skin")
    for x in (-1, 1):
        m.loft([[(x*.092, -.030, 1.760), (x*.092, .040, 1.745), (x*.090, .010, 1.668)], [(x*.180, .000, 1.800), (x*.180, .052, 1.780), (x*.172, .030, 1.710)], [(x*.275, .050, 1.838), (x*.275, .064, 1.832), (x*.268, .058, 1.815)]] if x > 0 else [[(x*.090, .010, 1.668), (x*.092, .040, 1.745), (x*.092, -.030, 1.760)], [(x*.172, .030, 1.710), (x*.180, .052, 1.780), (x*.180, .000, 1.800)], [(x*.268, .058, 1.815), (x*.275, .064, 1.832), (x*.275, .050, 1.838)]], [W, "#e8d8c8"], "skin")
        q = lambda a, b, c, d, y: [(a*x, y, c), (b*x, y+.012, c), (b*x, y+.012, d), (a*x, y, d)]; fl = [(0, 1, 2, 3)] if x > 0 else [(3, 2, 1, 0)]; m._add(q(.026, .066, 1.706, 1.730, -.112), fl, "#f2d83a"); m._add(q(.040, .052, 1.706, 1.730, -.114), fl, "#1a1410"); m._add(q(.018, .076, 1.730, 1.744, -.116), fl, "#9aa08a", "skin")
        m.cyl((x*.042, -.116, 1.618), .010, .002, .044, "#f0e8d0", 4, base=True)
    m.bone = "jaw"; m._add([(-.060, -.112, 1.606), (.060, -.112, 1.606), (.054, -.120, 1.622), (-.054, -.120, 1.622)], [(0, 1, 2, 3)], "#4a2a24")
# ------------------------------------------------------------------ Snibs: small, the colour of heather, and dressed in what was not nailed down
@part
def snib_face(m):
    """A wide head with most of it below the eyes, a nose like a potato, and ears that hang."""
    m.bone = "head"; n = 14; prof = [(1.548, .052, .058, .034), (1.572, .100, .100, .066), (1.606, .134, .122, .092), (1.648, .142, .120, .108), (1.694, .131, .108, .114), (1.740, .112, .095, .110), (1.782, .084, .074, .088), (1.812, .046, .042, .052)]
    m.loft([oval((0, 0, z), rx, f, n, 2.2, back=b) for z, rx, f, b in prof], lambda k, i: ("#d6ccd2", "#e6dce2", "#f4ecf0", W, W, W, "#f6f0f4")[k], "skin")
    m.ball((0, -.158, 1.668), .050, "#ffdcd8", (1.12, 1.05, .94), 2, .02, mat="skin"); m.ball((0, -.118, 1.606), .040, "#efe2e6", (1.9, .7, .62), 1, mat="skin")
    for x in (-1, 1):
        m.ball((x*.058, -.103, 1.722), .025, "#fff6dc", (1, .55, 1.15), 1); m.ball((x*.052, -.117, 1.720), .011, "#1a1216", (1, .6, 1.2), 1)
        m.box((x*.062, -.112, 1.752), (.062, .022, .014), W, (0, x*-16, 0), top=.7, mat="hair")
        ear = [(x*.118, .012, 1.742), (x*.172, .016, 1.752), (x*.208, .016, 1.700), (x*.222, .010, 1.610), (x*.214, .002, 1.525), (x*.200, -.002, 1.478)]
        m.loft(tube(ear, [(.020, .030), (.018, .040), (.016, .052), (.015, .058), (.013, .046), (.004, .012)], 6), [W, W, "#f0e4ea", "#e4d4dc", "#d8c4ce"], "skin")
        m.ball((x*.082, -.092, 1.640), .030, "#ffd4d0", (1, .5, .8), 1, mat="skin")
    m.bone = "jaw"; m._add([(-.066, -.124, 1.592), (.066, -.124, 1.592), (.060, -.136, 1.604), (-.060, -.136, 1.604)], [(0, 1, 2, 3)], "#4a2432"); m.box((.026, -.134, 1.610), (.017, .012, .022), "#fff4dc", (0, 6, 0), top=.7)
@part
def snib_tuft(m):
    m.bone = "head"
    for k, (a, l) in enumerate(((-34, .11), (-12, .15), (10, .17), (30, .12), (52, .08))): r = math.radians(a); m.loft(tube([(math.sin(r)*.03, .02+.012*k, 1.800), (math.sin(r)*.07, .03+.012*k, 1.800+l*.7), (math.sin(r)*.14, .05+.012*k, 1.800+l)], [.022, .015, .002], 5), W, "hair")
def upside(m, prof, col, mat="vc", tex="flat", n=16, at=(0, .006, 0), tilt=(0, 0, 0)): m.bone = "head"; m.loft([oval((at[0], at[1], z), r, r*1.03, n, 2, tilt) for z, r in prof], col, mat, tex=tex)
@part
def basin(m):
    """A pudding basin, with the string still round it."""
    upside(m, [(1.742, .150), (1.744, .162), (1.758, .163), (1.762, .152), (1.800, .146), (1.828, .138), (1.866, .118), (1.894, .086), (1.896, .068), (1.908, .066)], lambda k, i: "#5a7fb8" if k == 4 else ("#e4dac4" if k in (0, 1, 7) else "#f6eedc"), tilt=(5, 4, 0))
    m.ring((0, .006, 1.770), .153, .006, "#b08a52", 16, 4); m.box((.10, -.128, 1.762), (.012, .012, .060), "#b08a52", (0, 24, 0)); m.box((.118, -.122, 1.768), (.012, .012, .050), "#b08a52", (0, -30, 0))
@part
def colander(m):
    prof = [(1.738, .158), (1.744, .172), (1.756, .170), (1.760, .154), (1.800, .148), (1.850, .122), (1.888, .078), (1.900, .030)]; upside(m, prof, W, "head", "metal", tilt=(-6, 0, 0))
    for z, r, k in ((1.782, .152, 14), (1.812, .147, 14), (1.842, .130, 12), (1.868, .106, 9)):
        for i in range(k): a = 2*math.pi*(i+.5*(k % 4 > 1))/k; m.ball((math.cos(a)*r, .006+math.sin(a)*r, z-.012*math.sin(a)*1.4), .0085, "#2a2430", (1, 1, 1), 0)
    for x in (-1, 1): m.ring((x*.186, .006, 1.752), .030, .007, G, 9, 4, (0, 0, 0), mat="head", tex="metal")
    for a in (90, 210, 330): m.box((math.cos(math.radians(a))*.060, .006+math.sin(math.radians(a))*.060, 1.905), (.014, .014, .034), G, mat="head", tex="metal")
@part
def flowerpot(m):
    """Something is still growing in it. Snibs look after it."""
    c = "#b8623c"; upside(m, [(1.738, .150), (1.740, .166), (1.782, .160), (1.784, .146), (1.900, .108), (1.902, .090)], [shade(c, .8), c, shade(c, 1.12), c, shade(c, 1.1)], tilt=(3, -5, 0))
    m.loft(tube([(0, .01, 1.895), (.012, .010, 1.96), (-.004, .008, 2.03)], [.008, .007, .006], 5), "#5c8a3c"); [m.ball((x, .008, z), .020, "#6d9a44", (1.5, .5, .45), 1, rot=(0, r, 0)) for x, z, r in ((.034, 1.945, -28), (-.026, 1.975, 30))]
    [m.ball((-.004+math.cos(a)*.034, -.004, 2.040+math.sin(a)*.034), .019, "#fdf6ea", (1, .45, 1), 1) for a in [k*math.tau/7 for k in range(7)]]; m.ball((-.004, -.014, 2.040), .019, "#f2b830", (1, .6, 1), 1)
@part
def cosy(m):
    """A tea-cosy. The ears go through where the handle and the spout did."""
    m.bone = "head"; prof = [(1.700, .136), (1.722, .146), (1.770, .142), (1.815, .128), (1.858, .104), (1.896, .070), (1.918, .034)]; ring = lambda z, r: [Vector((math.cos(a)*r*(1+.045*(i % 2)), .006+math.sin(a)*r*(1+.045*(i % 2)), z+.050*max(0, -math.sin(a)))) for i, a in enumerate([2*math.pi*k/24 for k in range(24)])]
    m.loft([ring(z, r) for z, r in prof], lambda k, i: W, "head", tex="fur"); m.loft([ring(1.694, .145), ring(1.726, .154)], W, "trim", tex="fur", caps=(False, False)); m.loft([ring(1.792, .140), ring(1.822, .131)], W, "trim", tex="fur", caps=(False, False)); m.ball((0, .006, 1.950), .044, W, sub=1, rough=.14, mat="trim", tex="fur")
@part
def funnel(m): upside(m, [(1.744, .152), (1.748, .166), (1.758, .160), (1.836, .060), (1.850, .034), (1.960, .022), (1.962, .012)], [G, W, W, W, G, D], "head", "metal", tilt=(0, 6, 0)); m.ring((.150, .006, 1.776), .022, .006, G, 8, 4, (90, 0, 0), mat="head", tex="metal")
@part
def plunger(m):
    """The mark of a plumber."""
    c = "#a8442e"; upside(m, [(1.742, .140), (1.744, .158), (1.768, .156), (1.810, .140), (1.846, .098), (1.862, .050), (1.892, .040)], [shade(c, .7), c, shade(c, 1.15), c, shade(c, .9), c]); m.cyl((0, .006, 1.885), .019, .017, .270, dye("#b98a52", "grain"), 7, base=True); m.ball((0, .006, 2.158), .022, "#b98a52", sub=1)
@part
def curtain(m):
    """Somebody's front room curtain, with the rings on."""
    fl = lambda k, i: ("#e8e0e4", W, "#f4eef0", W, "#eee6ea", W)[(i*5+k) % 6]; R, B = skirtrings([(.520, .262, .206, .216), (.66, .238, .182, .190), (.80, .212, .152, .160), (.93, .190, .134, .140)], 14)
    for r in R[:2]:
        for i, p in enumerate(r): k = 1.05 if i % 2 else .95; p.x *= k; p.y *= k
    m.loft(R, fl, "shirt", tex="cloth", bones=B); m.loft(body(.020, 1, 7, 14, flare={3: (.030, .040), 2: (.034, .044), 4: (.012, .020)}), fl, "shirt", tex="cloth", bones=TB[1:7])
    m.loft([oval((0, 0, z), .186+g, .132+g, 14, 2.3, back=.140+g) for z, g in ((.930, .010), (.968, .008))], W, "trim", tex="cloth", bones=["hips", "hips"], caps=(False, False)); m.bone = "hips"; m.box((.060, -.150, .930), (.030, .016, .100), W, (0, 12, 0), mat="trim"); m.box((.030, -.150, .925), (.028, .016, .085), W, (0, -14, 0), mat="trim")
    rng = random.Random(4)
    def flower(p, q, c, b): m.bone = b; m.ball(p, .026, c, (1, .30, 1) if abs(q) < .5 else (.30, 1, 1), 1, rot=(0, 0, math.degrees(q)*0)); m.ball((p[0]*1.02, p[1]*1.045, p[2]), .010, "#f6d860", (1, .5, 1) if abs(q) < .5 else (.5, 1, 1), 0)
    for x, z, y in ((-.10, 1.36, -.148), (.08, 1.27, -.166), (-.05, 1.16, -.172), (.11, 1.08, -.158)): flower((x, y, z), 0, ("#d8607a", "#e89a4a")[z > 1.2], "chest" if z > 1.2 else "torso")
    for x, z, y in ((-.13, .84, -.128), (.02, .80, -.156), (.15, .72, -.132), (-.09, .68, -.166), (.06, .60, -.186)): flower((x, y, z), 0, ("#d8607a", "#7a8ad0")[int(z*100) % 2], ("legL" if x > 0 else "legR", "hips", .4))
    m.bone = "chest"
    for k in range(7): a = math.radians(200+140*k/6); m.ring((math.cos(a)*.150, .004+math.sin(a)*.112, 1.468), .022, .0055, GOLD, 8, 4, (90, 0, math.degrees(a)+90), tex="metal")
@part
def snib_arms(m):
    for s, x in SIDES: m.loft(flip(arm(x, -.004, 2, 9, {6: .004, 7: .008, 8: .010}), x), lambda k, i: W if k < 4 else "#f4e8ee", "skin", bones=AB(s)[2:9]); m.loft(flip(arm(x, .014, 0, 4, {3: .016}), x), fold, "shirt", tex="cloth", bones=AB(s)[:4])
@part
def snib_legs(m):
    m.loft(body(.002, 0, 3), G, "legs", tex="cloth", bones=TB[:3])
    for s, x in SIDES:
        m.loft(flip(leg(x, .006, 0, 5), x), fold, "legs", tex="cloth", bones=LB(s)[:5]); m.loft(flip(leg(x, .004, 4, 9), x), lambda k, i, q=(x > 0): (W, "#c8485a", W, "#c8485a")[(k+q) % 4], "socks", tex="cloth", bones=LB(s)[4:9])
@part
def tea_tray(m):
    """Worn in front, on string. It has a view of the seaside on it."""
    m.bone = "chest"; m.loft([[Vector((p.x, -.170-g, 1.262+p.y)) for p in oval((0, 0, 0), .188-i_, .150-i_, 16, 3)] for g, i_ in ((-.012, .0), (.010, .0), (.012, .014), (.002, .022))], W, "plate", tex="metal")
    m._add([Vector((p.x, -.1735, 1.262+p.y)) for p in oval((0, 0, 0), .160, .122, 16, 3)], [tuple(range(16))], "#8cc4d8"); m._add([(-.155, -.1745, 1.185), (.155, -.1745, 1.185), (.158, -.1745, 1.262), (.05, -.1745, 1.250), (-.06, -.1745, 1.270), (-.158, -.1745, 1.255)], [(0, 1, 2, 3, 4, 5)], "#3f7fa8"); m._add([(-.02, -.1755, 1.262), (.07, -.1755, 1.262), (.02, -.1755, 1.345)], [(0, 1, 2)], "#fdf6ea"); m._add([(-.05, -.1757, 1.258), (.09, -.1757, 1.258), (.06, -.1757, 1.236), (-.02, -.1757, 1.236)], [(3, 2, 1, 0)], "#b8623c")
    for x in (-1, 1): m._add([(x*.110, -.160, 1.395), (x*.124, -.156, 1.395), (x*.105, -.030, 1.512), (x*.090, -.034, 1.512)], [(0, 1, 2, 3) if x > 0 else (3, 2, 1, 0)], "#c8a868"); m.ring((x*.205, -.176, 1.262), .034, .008, G, 8, 4, (90, 0, 0), mat="plate", tex="metal")
@part
def pan_lids(m):
    for s, x in SIDES: m.bone = "arm"+s; m.loft(tube([(x*.196, 0, 1.462), (x*.238, 0, 1.488), (x*.262, 0, 1.502), (x*.270, 0, 1.506)], [.122, .112, .060, .010], 12, side=(0, 1, 0)), [G, W, W], "plate", tex="metal"); m.cyl((x*.272, 0, 1.500), .014, .022, .034, "#2a2018", 7, (0, x*62, 0), base=True)

# ------------------------------------------------------------------ what the dead were wearing. They had only just got off to sleep
@part
def night_hat(m):
    """Long, striped, and down over one ear."""
    P = [(0, .006, 1.762), (0, .010, 1.815), (.012, .016, 1.872), (.060, .030, 1.918), (.130, .042, 1.905), (.176, .046, 1.838), (.190, .046, 1.760)]; m.bone = "head"
    m.loft([oval(P[0], .112, .124, 14), oval(P[1], .108, .118, 14)]+tube(P[2:], [.086, .062, .044, .028, .014], 14, side=(0, 1, 0), start=.5), lambda k, i: W, "head", tex="cloth"); m.loft([oval((0, .006, 1.748), .120, .132, 14), oval((0, .006, 1.790), .119, .131, 14)], W, "trim", tex="fur", caps=(False, False)); m.ball((.194, .046, 1.728), .034, W, sub=1, rough=.12, mat="trim", tex="fur")
    for k, t in enumerate((.30, .62)): a, b = Vector(P[2+k]), Vector(P[3+k]); m.loft(tube([a.lerp(b, .25), a.lerp(b, .75)], [.090-.024*k, .074-.024*k], 14), W, "trim", tex="cloth", caps=(False, False))
@part
def night_shirt(m):
    """Open down the front. There is not much to keep warm."""
    R = []; B = []
    for z, rx, f, b, bn in ((.42, .262, .200, .222, "legs"), (.62, .236, .176, .196, "legs"), (.84, .206, .150, .168, "hips"), (1.02, .182, .134, .142, "hips"), (1.20, .188, .140, .138, ("torso", "chest", .6)), (1.36, .214, .146, .142, "chest"), (1.46, .196, .118, .122, "chest"), (1.505, .126, .088, .096, "chest")):
        gap = 26-10*(z > 1.3); ring = [Vector((math.sin(a)*rx*(1+.03*(i % 2)), -math.cos(a)*(f if math.cos(a) > 0 else b), z)) for i, a in enumerate([math.radians(gap+(360-2*gap)*k/17) for k in range(18)])]; R.append(ring); B.append([("legL" if p.x > 0 else "legR", "hips", .55 if z < .5 else .4) for p in ring] if bn == "legs" else bn)
    m.loft([list(reversed(r)) for r in R], fold, "shirt", tex="cloth", bones=[list(reversed(b)) if isinstance(b, list) else b for b in B], closed=False)
    for s, x in SIDES: m.loft(flip(arm(x, .016, 0, 7, {4: .010, 5: .014, 6: .024}), x), fold, "shirt", tex="cloth", bones=AB(s)[:7], caps=(True, False))
@part
def slippers(m):
    for s, x in SIDES: foot(m, s, x, W, "feet", .012); m.bone = "foot"+s; m.ball((x*.100, -.128, .090), .030, "#fdf6ea", sub=1, rough=.14, tex="fur"); m.loft(tube([(x*.098, .012, .080), (x*.098, .012, .118)], [(.062, .068), (.064, .070)], 8), "#fdf6ea", tex="fur", caps=(False, False))
# ------------------------------------------------------------------ ogres eat out, bandits keep what they take, and there is nobody inside the Hollow King's servants
@part
def bib(m):
    """A checked napkin the size of a tablecloth, tied at the back. It has seen some dinners."""
    R = []; rows = ((1.500, .100, -.118, "chest"), (1.440, .150, -.150, "chest"), (1.340, .172, -.176, "chest"), (1.230, .165, -.176, ("torso", "chest", .5)), (1.120, .130, -.166, "torso"), (1.030, .070, -.160, ("hips", "torso", .5)))
    for z, w, y, b in rows: R.append([(w*(k/3-1), y+.055*(k/3-1)**2, z-.02*abs(k/3-1)) for k in range(7)])
    B = [r[3] for r in rows]; m.loft(R, lambda k, i: ("#f8f2e6", "#d86a58")[(k+i) % 2], tex="cloth", bones=B, closed=False, ghost=True); m.loft([list(reversed([(x, y+.006, z) for x, y, z in r])) for r in R], "#d8c8b8", tex="cloth", bones=B, closed=False, ghost=True); m.bone = "chest"
    m.loft([oval((0, .006, 1.500), .118, .102, 14, 2.1, (-6, 0, 0)), oval((0, .008, 1.532), .092, .088, 14, 2.1, (-6, 0, 0))], "#d86a58", tex="cloth", caps=(False, False)); [m.ball((x, .110, 1.520), .034, "#f8f2e6", (1.3, .6, .8), 1) for x in (-.034, .034)]; [m._add([(x-.022, y, z), (x+.018, y-.001, z+.010), (x+.012, y, z-.026)], [(0, 1, 2)], "#7a4a24") for x, y, z in ((.05, -.182, 1.30), (-.07, -.180, 1.22), (.02, -.180, 1.15))]
@part
def stewpot(m):
    """It is still warm. There is a spoon in it."""
    I = dye("#4a4650", "metal"); I2 = "#6a6672"; upside(m, [(1.752, .134), (1.756, .146), (1.800, .152), (1.880, .148), (1.930, .140), (1.932, .152), (1.946, .152), (1.948, .136)], [I, I, I, I, I2, I2, I2], tex="metal", tilt=(3, 0, 0)); m.bone = "head"
    for x in (-1, 1): m.ring((x*.162, .006, 1.880), .030, .009, I2, 9, 4, (90, 0, 0), tex="metal")
    m.cyl((.03, .02, 1.950), .150, .120, .022, I2, 16, (0, 14, 0), base=True, tex="metal"); m.ball((.036, .02, 1.990), .022, "#2a2018", sub=1); m.loft(tube([(-.09, .0, 1.93), (-.16, -.02, 2.06), (-.20, -.03, 2.13)], [.010, .011, .012], 5), dye("#a8784a", "grain")); m.loft(tube([(.10, -.115, 1.95), (.11, -.150, 1.90), (.108, -.152, 1.84)], [.014, .018, .020], 5), "#b8783a")
@part
def kerchief(m):
    """Spotted, and tied over the nose."""
    m.bone = "head"; R = []
    for z, rx, f, b in ((1.700, .106, .128, .112), (1.655, .110, .134, .112), (1.600, .100, .128, .104), (1.545, .070, .112, .090), (1.480, .022, .118, .030)): R.append([(math.cos(math.radians(a))*rx, (f if math.sin(math.radians(a)) < 0 else b)*math.sin(math.radians(a)), z-(.0 if z > 1.5 else .0)) for a in [180+180*k/8 for k in range(9)]])
    m.loft(R, lambda k, i: W if (k+i) % 3 else "#e8e8e8", "scarf", tex="cloth", closed=False); m.loft([list(reversed([(x*.985, y*.985, z) for x, y, z in r])) for r in R], D, "scarf", closed=False, ghost=True); [m.ball((x, y, z), .010, "#fdf6ea", (1, .5, 1), 0) for x, y, z in ((-.05, -.126, 1.655), (.04, -.128, 1.632), (-.01, -.132, 1.600), (.055, -.112, 1.585), (-.05, -.112, 1.580), (.0, -.120, 1.545))]
    m.loft([oval((0, .004, 1.690), .110, .132, 14, 2, back=.116), oval((0, .004, 1.712), .109, .130, 14, 2, back=.115)], W, "scarf", caps=(False, False)); [m.loft(tube([(x*.02, .118, 1.700), (x*.05, .160, 1.650), (x*.06, .165, 1.590)], [.018, .022, .004], 5), W, "scarf") for x in (-1, 1)]
@part
def purses(m):
    """Other people's. He knows them all by name."""
    C = ["#8a4a34", "#4f6a4a", "#6a4a7a", "#b8863a", "#3f5f80", "#a83a44"]
    def purse(p, r, c, b): m.bone = b; m.ball(p, r, c, (1, .82, 1.05), 1, .04, tex="cloth"); m.cyl((p[0], p[1], p[2]+r*.75), r*.42, r*.72, r*.55, shade(c, 1.15), 7, base=True, tex="cloth"); m.ring((p[0], p[1], p[2]+r*.85), r*.46, r*.12, "#e0b840", 7, 4)
    m.loft(tube([(.150, -.070, 1.470), (.090, -.150, 1.360), (-.010, -.166, 1.220), (-.110, -.130, 1.090)], [(.012, .030)]*4, 4), LEATHER, bones=["chest", "chest", ("chest", "torso", .5), "torso"], ghost=True)
    for k, (x, y, z, r, b) in enumerate(((.098, -.176, 1.330, .040, "chest"), (.030, -.196, 1.235, .044, ("chest", "torso", .5)), (-.048, -.186, 1.140, .040, "torso"), (-.172, -.066, .985, .050, "hips"), (-.100, -.142, .965, .044, "hips"), (.060, -.156, .970, .050, "hips"), (.150, -.100, .985, .042, "hips"), (.186, .010, .975, .046, "hips"))): purse((x, y, z), r, C[k % 6], b)
@part
def nobody(m):
    """What is inside the hood: the dark, and two ends of candle that will not go out."""
    m.bone = "head"; m.loft([oval((0, .0, z), rx, f, 12, 2, back=b) for z, rx, f, b in ((1.540, .080, .030, .090), (1.62, .104, .052, .110), (1.72, .106, .060, .120), (1.81, .088, .050, .105), (1.86, .040, .020, .060))], "#120e18")
    for x in (-1, 1): m.cyl((x*.042, -.066, 1.688), .017, .016, .036, "#f0e4c4", 7, base=True); m.box((x*.042, -.068, 1.742), (.020, .020, .042), "#ffb43a", (0, 0, 45), top=.15); m.box((x*.042, -.076, 1.736), (.010, .010, .022), "#fff2b0", (0, 0, 45), top=.2)
@part
def overgrown(m):
    """He has stood still for so long that things have moved in."""
    R = random.Random(6); H = ["#8a5a9a", "#a878b4", "#5f7a3c", "#74903f"]
    for s, x in SIDES:
        m.bone = "arm"+s; m.ball((x*.205, .0, 1.478), .098, "#6d8a3e", (1.15, 1, .50), 1, .10, tex="grass")
        for k in range(9): a = R.uniform(0, math.tau); r = R.uniform(.02, .09); px, py = x*.205+math.cos(a)*r*1.1, math.sin(a)*r; m.loft(tube([(px, py, 1.50), (px*1.03, py, 1.57+R.uniform(0, .04))], [.014, .003], 4), H[k % 4], tex="grass")
    m.bone = "head"; m.loft([oval((0, .010, z), r, r*1.05, 12) for z, r in ((1.815, .098), (1.850, .130), (1.885, .138), (1.880, .098), (1.850, .070))], ["#7a5a34", "#94703f", "#6a4c2c", "#8a683a"], tex="straw"); [m.loft(tube([(math.cos(a)*.12, .01+math.sin(a)*.12, 1.86), (math.cos(a+.5)*.19, .01+math.sin(a+.5)*.18, 1.89)], [.006, .002], 4), "#5a4024") for a in (.4, 1.6, 2.7, 3.9, 5.2)]
    [m.ball((x, y, 1.884), .032, "#bfe0e4", (1, 1, 1.25), 1) for x, y in ((-.035, -.01), (.035, .0), (.0, .05))]; m.ball((.075, -.085, 1.925), .038, "#a8482f", (1, 1.2, 1), 1); m.ball((.082, -.120, 1.958), .025, "#a8482f", sub=1); m.box((.084, -.150, 1.955), (.008, .026, .008), "#e8a030")
def knob(m, a, b, r, k=1.75, mat="bone", n=5, bones=None):
    a, b = Vector(a), Vector(b); d = b-a; P = [a, a+d*.10, a+d*.24, a+d*.76, a+d*.90, b]; m.loft(tube(P, [r*k*.6, r*k, r, r, r*k, r*k*.6], n), W, mat, bones=bones)
@part
def skull_head(m):
    m.bone = "head"; n = 12; prof = [(1.618, .058, .076, .048), (1.650, .072, .092, .072), (1.690, .080, .092, .096), (1.735, .086, .088, .108), (1.768, .090, .098, .110), (1.810, .086, .090, .104), (1.845, .064, .058, .078), (1.862, .026, .022, .034)]; m.loft([oval((0, 0, z), rx, f, n, 2.3, back=b) for z, rx, f, b in prof], lambda k, i: ("#cfc8b4", "#dcd6c4", "#e6e0d0", W, W, W, W)[k], "bone")
    for x in (-1, 1): m._add([(x*.016, -.0955, 1.712), (x*.060, -.088, 1.708), (x*.066, -.086, 1.745), (x*.040, -.0985, 1.758), (x*.014, -.0965, 1.742)], [(0, 1, 2, 3, 4) if x > 0 else (4, 3, 2, 1, 0)], "#14100e"); m.ball((x*.038, -.092, 1.732), .009, "#c83a2a", mat="eyes")
    m._add([(-.013, -.0985, 1.678), (.013, -.0985, 1.678), (0, -.0995, 1.708)], [(0, 1, 2)], "#14100e"); [m.box((-.036+i*.012, -.087, 1.634), (.009, .012, .020), "#efe9d8") for i in range(7)]
    m.bone = "jaw"; m.loft([oval((0, -.012, 1.578), .040, .062, 8, 2.4, back=.030), oval((0, -.008, 1.606), .060, .076, 8, 2.4, back=.050)], G, "bone"); [m.box((-.030+i*.012, -.080, 1.612), (.009, .012, .016), "#efe9d8") for i in range(6)]
@part
def ribs(m):
    P = [(0, .040, .95), (0, .052, 1.05), (0, .050, 1.16), (0, .062, 1.28), (0, .060, 1.40), (0, .040, 1.50), (0, .022, 1.60)]; m.loft(tube(P, [.036, .034, .030, .030, .030, .028, .026], 6), [W, G], "bone", bones=["hips", ("hips", "torso", .5), "torso", ("torso", "chest", .3), "chest", "chest", ("chest", "head", .5)])
    for k in range(9): z = 1.00+k*.062; m.bone = "torso" if z < 1.2 else "chest"; m.box((0, .082, z), (.022, .040, .030), G, (-24, 0, 0), top=.5, mat="bone")
    m.bone = "chest"
    for k, (z, rx, ry) in enumerate(((1.215, .112, .088), (1.275, .138, .104), (1.335, .150, .112), (1.395, .146, .108), (1.450, .118, .086))):
        for x in (-1, 1): m.loft(tube([(0, .058, z+.030)]+[(x*math.sin(t)*rx, math.cos(t)*ry*.9-.004, z+.030-.028*t) for t in (.55, 1.1, 1.65, 2.2, 2.75)], [.012, .016, .017, .017, .015, .012], 4, side=(0, 0, 1)), W if k % 2 else "#efe9d8", "bone")
    m.loft(tube([(0, -.092, 1.21), (0, -.112, 1.30), (0, -.098, 1.44)], [(.018, .010), (.024, .012), (.034, .014)], 4), W, "bone"); [knob(m, (x*.022, -.082, 1.452), (x*.178, -.004, 1.470), .013) for x in (-1, 1)]
    for x in (-1, 1): m._add([(x*.055, .092, 1.455), (x*.150, .062, 1.440), (x*.085, .088, 1.310)], [(0, 1, 2) if x < 0 else (2, 1, 0)], G, "bone")
    m.bone = "hips"
    for x in (-1, 1): m.loft([[(x*.012, .060, .985), (x*.012, -.030, .900), (x*.030, .020, .870)], [(x*.080, .050, 1.020), (x*.075, -.052, .930), (x*.070, .004, .880)], [(x*.135, .020, 1.045), (x*.122, -.052, .985), (x*.108, .0, .905)]] if x > 0 else [[(x*.030, .020, .870), (x*.012, -.030, .900), (x*.012, .060, .985)], [(x*.070, .004, .880), (x*.075, -.052, .930), (x*.080, .050, 1.020)], [(x*.108, .0, .905), (x*.122, -.052, .985), (x*.135, .020, 1.045)]], [W, G], "bone")
@part
def limb_bones(m):
    for s, x in SIDES:
        m.bone = "arm"+s; knob(m, (x*.192, 0, 1.462), (x*.243, .006, 1.195), .019); m.bone = "fore"+s; knob(m, (x*.236, .004, 1.190), (x*.250, -.030, .962), .012); knob(m, (x*.252, .012, 1.190), (x*.262, -.008, .962), .012)
        m.bone = "hand"+s; m.loft(tube([(x*.256, -.020, .955), (x*.258, -.025, .900)], [(.014, .030), (.016, .040)], 5), G, "bone"); [knob(m, (x*.258, -.058+.025*k, .900), (x*(.250-.004*k), -.062+.025*k, .838), .0075, 1.5, n=4) for k in range(4)]
        m.bone = "leg"+s; knob(m, (x*.092, 0, .930), (x*.097, -.010, .515), .024); m.bone = "shin"+s; m.ball((x*.097, -.046, .500), .028, W, (1, .7, 1.1), mat="bone"); knob(m, (x*.092, -.012, .492), (x*.094, .010, .100), .019); knob(m, (x*.118, .000, .470), (x*.116, .018, .100), .010)
        m.bone = "foot"+s; m.loft([[(x*.100-w, y, .004), (x*.100+w, y, .004), (x*.100+w*.8, y, h), (x*.100-w*.8, y, h)] for y, w, h in ((.062, .024, .050), (.010, .030, .086), (-.060, .040, .050), (-.100, .044, .028))], G, "bone"); [knob(m, (x*.100-.030+.020*k, -.098, .018), (x*.100-.036+.024*k, -.165, .012), .008, 1.4, n=4) for k in range(4)]

def human():
    ar = rig(BONES); tot = {}
    for n, f in PARTS.items():
        m = M(); m.ground = False; f(m); tot[n] = m.tris(); m.obj(n, rig=ar)
    return ar, tot

if __name__ == "__main__":
    reset(); r, tot = human(); export([r], f"{OUT}/char_person.glb", True); bpy.ops.wm.save_as_mainfile(filepath=f"{ROOT}/assets_src/char_person.blend"); print("PARTS", len(tot)); print(tot)
