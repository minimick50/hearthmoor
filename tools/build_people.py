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
@part
def hood(m):
    m.bone = "head"; n = 14; R = []
    for z, rx, f, b in ((1.53, .118, .050, .115), (1.60, .122, .060, .125), (1.68, .124, .072, .138), (1.76, .120, .080, .142), (1.83, .104, .070, .130), (1.885, .066, .036, .100), (1.905, .022, .0, .070)): R.append([(math.cos(math.radians(a))*rx, (b if math.sin(math.radians(a)) > 0 else f*1.45)*math.sin(math.radians(a)), z+.012*math.sin(math.radians(a))) for a in [-52+284*i/(n-1) for i in range(n)]])
    m.loft(R, fold, "head", tex="cloth", closed=False); m.loft([oval((0, .008, 1.445), .190, .125, 12, 2.2), oval((0, .008, 1.505), .150, .112, 12, 2.2), oval((0, .010, 1.56), .118, .100, 12)], G, "head", tex="cloth", bones=["chest", "chest", ("chest", "head", .5)], caps=(False, False))

# ------------------------------------------------------------------ armour. "plate" is the metal, "trim" the edging
@part
def plate(m):
    R = body(.026, 2, 8, 16, {2: (.0, .0), 3: (.004, .006), 4: (.008, .014), 5: (.010, .014), 6: (.006, .008), 7: (.004, .004)})
    for k, r in enumerate(R):       # a ridge down the middle of the breastplate
        for p in r:
            if p.y < 0 and abs(p.x) < .05: p.y -= .016*math.sin(math.pi*min(1, (k+.6)/5))
    m.loft(R, lambda k, i: (W, "#f4f4f4", "#e8e8e8")[(k+i//3) % 3], "plate", tex="metal", bones=TB[2:8])
    for j, (z, g) in enumerate(((1.035, .032), (.975, .044), (.915, .056))): m.loft([oval((0, 0, z-.034), .160+g, .112+g, 16, 2.3), oval((0, 0, z+.030), .150+g-.010, .104+g-.010, 16, 2.3)], (W, G, D)[j], "plate", tex="metal", bones=["hips", "hips"], caps=(False, False))
    m.loft([oval((0, 0, .868), .220, .172, 16, 2.3), oval((0, 0, .888), .218, .170, 16, 2.3)], W, "trim", bones=["hips"]*2, caps=(False, False))
    m.loft([oval((0, .004, 1.488), .122, .098, 12), oval((0, .004, 1.548), .088, .086, 12), oval((0, .004, 1.562), .096, .094, 12)], [G, W], "plate", tex="metal", bones=["chest", ("chest", "head", .7), ("chest", "head", .7)], caps=(False, False)); belt(m, g=.046)
@part
def plate_arms(m):
    for s, x in SIDES:
        a, f = "arm"+s, "fore"+s; m.loft(flip(arm(x, .016, 2, 6), x), G, "plate", tex="mail", bones=[a, a, (a, f, .85), (a, f, .5)])
        for j, (dz, r, w) in enumerate(((0, .108, .65), (-.044, .100, .85), (-.082, .090, 1.0))): m.loft(flip(tube([(x*(.145+.018*j), 0, 1.522+dz), (x*(.198+.008*j), 0, 1.506+dz), (x*(.254-.002*j), 0, 1.448+dz), (x*(.268-.003*j), 0, 1.392+dz)], [r*.45, r*.90, r, r*1.0], 10, 2.0), x), (W, G, D)[j], "plate", tex="metal", bones=[(a, "chest", w*.8), (a, "chest", w), a, a], caps=(True, False))
        m.loft(flip(tube([(x*.243, .006, 1.232), (x*.244, .006, 1.185), (x*.246, .004, 1.138)], [.054, .070, .058], 8), x), W, "trim", tex="metal", bones=[(a, f, .6), (a, f, .5), (a, f, .3)]); m.loft(flip(arm(x, .017, 6, 9, {6: .004, 8: .012}), x), W, "plate", tex="metal", bones=[f]*3)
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
    """Closed helmet with a slit, a nose ridge and a crest."""
    m.bone = "head"; n = 16; prof = [(1.540, .118, .112, .128), (1.575, .106, .112, .112), (1.640, .108, .122, .118), (1.700, .111, .126, .124), (1.722, .112, .124, .125), (1.750, .112, .122, .125), (1.800, .106, .110, .120), (1.850, .084, .084, .098), (1.888, .046, .044, .056), (1.902, .010, .010, .012)]; R = [oval((0, .004, z), rx, f, n, 2.2, back=b) for z, rx, f, b in prof]
    for r in R[1:8]:
        for p in r:
            if p.y < 0 and abs(p.x) < .035: p.y -= .012
    slit = lambda k, i: "#15120f" if k == 4 and 9 <= i <= 14 else (W if k != 0 else G); m.loft(R, slit, "head", tex="metal", caps=(False, True)); m.box((0, -.136, 1.690), (.020, .020, .165), W, (4, 0, 0), mat="trim", tex="metal"); m.loft([oval((0, .004, 1.532), .124, .118, 16, 2.2, back=.134), oval((0, .004, 1.552), .121, .115, 16, 2.2, back=.131)], W, "trim", caps=(False, False))
    m.loft([[(-w, y, z), (w, y, z), (w*.4, y, z+h), (-w*.4, y, z+h)] for y, z, h, w in ((-.105, 1.800, .030, .010), (-.055, 1.868, .050, .013), (.010, 1.890, .055, .014), (.070, 1.868, .052, .013), (.120, 1.800, .030, .010))], W, "trim", tex="metal")
@part
def helm_open(m):
    """Pointed helmet with a brim and a nose guard. The face shows."""
    m.bone = "head"; R = [oval((0, .006, z), rx, f, 14, 2.1, back=b) for z, rx, f, b in ((1.768, .110, .122, .128), (1.785, .108, .118, .126), (1.815, .100, .106, .117), (1.855, .078, .080, .092), (1.900, .044, .044, .052), (1.950, .006, .006, .006))]; m.loft(R, [W, W, G, W, W], "head", tex="metal", caps=(False, True)); m.loft([oval((0, .006, 1.752), .119, .132, 14, 2.1, back=.137), oval((0, .006, 1.785), .113, .124, 14, 2.1, back=.131)], W, "trim", tex="metal", caps=(False, False)); m.box((0, -.134, 1.728), (.018, .012, .085), W, mat="trim", tex="metal")
    P = [[(math.cos(math.radians(a))*(.104+g), .006+math.sin(math.radians(a))*(.122+g), z) for a in range(-18, 199, 18)] for z, g in ((1.48, .034), (1.56, .020), (1.66, .006), (1.76, .002))]; m.loft(P, G, "head", tex="mail", bones=["chest", ("chest", "head", .4), "head", "head"], closed=False)
@part
def coif(m): PARTS["hood"](m)
@part
def wizhat(m):
    m.bone = "head"; tilt = (8, 0, 0); m.loft([oval((0, .010, 1.758), .212, .224, 14, 2, tilt), oval((0, .010, 1.774), .206, .218, 14, 2, tilt), oval((0, .010, 1.782), .118, .128, 14, 2, tilt)], [D, W], "head", tex="cloth"); m.loft([oval((0, .010, 1.775), .117, .126, 12, 2, tilt), oval((0, .018, 1.850), .100, .106, 12, 2, tilt), oval((.004, .032, 1.935), .072, .076, 12, 2, (14, 0, 0)), oval((.012, .062, 2.015), .046, .048, 12, 2, (30, 0, 0)), oval((.020, .112, 2.070), .024, .024, 12, 2, (60, 0, 0)), oval((.024, .150, 2.066), .004, .004, 12, 2, (90, 0, 0))], lambda k, i: (W, G, W, G, W)[k], "head", tex="cloth"); m.loft([oval((0, .010, 1.785), .121, .130, 12, 2, tilt), oval((0, .013, 1.815), .114, .122, 12, 2, tilt)], W, "trim", caps=(False, False)); m.box((0, -.121, 1.788), (.034, .012, .034), GOLD, (8, 0, 0))
@part
def strawhat(m): m.bone = "head"; m.loft([oval((0, .010, 1.782), .205, .215, 14, 2, (6, 0, 0)), oval((0, .010, 1.796), .200, .210, 14, 2, (6, 0, 0)), oval((0, .010, 1.812), .112, .122, 14, 2, (6, 0, 0)), oval((0, .014, 1.885), .094, .102, 14, 2, (6, 0, 0)), oval((0, .014, 1.905), .050, .056, 14, 2, (6, 0, 0))], [D, W, W, G], "head", tex="straw"); m.loft([oval((0, .010, 1.808), .117, .127, 14, 2, (6, 0, 0)), oval((0, .011, 1.836), .110, .120, 14, 2, (6, 0, 0))], W, "trim", caps=(False, False))
@part
def crown(m):
    m.bone = "head"; n = 16; a = oval((0, .006, 1.792), .102, .112, n, 2.1, back=.118); b = oval((0, .006, 1.838), .108, .118, n, 2.1, back=.124); c = [Vector((p.x*1.05, p.y*1.05, 1.905 if i % 4 == 1 else (1.852 if i % 4 != 3 else 1.872))) for i, p in enumerate(b)]; m.loft([a, b, c], [GOLD, "#f2d060"], tex="metal", caps=(False, False)); m.box((0, -.120, 1.822), (.030, .014, .036), "#7fe0d8", (0, 45, 0)); [m.box((x*.106, -.02, 1.820), (.014, .024, .024), "#c83040") for x in (-1, 1)]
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
