"""Stone that nobody has done anything to yet: cave walls, boulders, ice, basalt, stacks in the sea. All of it's hewn by ores.py, so that it has flat faces and
worn edges. There are hundreds of these about at once, so none of them has more faces than it needs."""

def props(P, g):
    import math, random, ores
    from types import SimpleNamespace
    from mathutils import Vector
    from blender_lib import dye, oval, tube, bend, mix
    WOOD, DWOOD, STONE, DSTONE, shade = g["WOOD"], g["DWOOD"], g["STONE"], g["DSTONE"], g["shade"]
    J = SimpleNamespace(**g["JOINERY"]); add, slab, sin, cos = J.add, J.slab, J.sin, J.cos; MOSS = "#5c7f32"; SNOW = dye("#eef5fa", "snow"); CAVE = "#5b5660"
    def rod(m, pts, r, col, n=7, tex="grain"): m.loft(tube(pts, r if isinstance(r, list) else [r] * len(pts), n), col, tex=tex)
    def cap(m, raw, at, top, thick, col, seed, tex, proud=.030):
        """Whatever has settled on top of a stone, down to so far below its highest point."""
        hi = max(v.co.z for v in raw.verts); ores.seam(m, raw, at, (.04, -.05, 1), hi * top + thick / 2, thick, col, random.Random(seed), proud, tex, wild=0)
    def tuffet(m, raw, at, k, r, col=MOSS, tex="grass", flat=.30):
        """Moss, on the k-th highest flat place."""
        f = sorted(raw.faces, key=lambda f: -(f.calc_center_median().z + f.normal.z * .4))[k]; p = Vector(at) + f.calc_center_median(); m.ball(tuple(p - f.normal * r * .06), r, col, (1.15, .95, flat), 2, .10, tuple(math.degrees(a) for a in Vector((0, 0, 1)).rotation_difference(f.normal).to_euler()), tex=tex)

    # ------------------------------------------------ under the ground
    @add
    def cavewall(m):
        m.ao = .55; m.grad = (.72, 1.14); r = random.Random(31); c = CAVE
        ores.stone(m, (0, 0, .62), .84, c, r, 12, (1, .97, 1.36), -.72, .040); ores.stone(m, (.27, .16, 1.46), .52, shade(c, 1.10), r, 8, (1.05, 1, 1.12), -.6, .050); ores.stone(m, (-.44, -.34, .16), .37, shade(c, .92), r, 7, (1, 1, .95), -.22, .055)
    @add
    def cavewall_2(m):
        """In shelves."""
        m.ao = .55; m.grad = (.72, 1.14); r = random.Random(47); c = CAVE
        for x, y, z, q, s, k, n in ((0, 0, .42, .86, (1.02, .97, .72), 1.0, 10), (-.10, .09, 1.10, .74, (1.12, 1, .62), 1.09, 9), (.16, -.06, 1.70, .56, (1.12, 1.05, .66), 1.17, 8)): ores.stone(m, (x, y, z), q, shade(c, k), r, n, s, -.7 * q * 1.3, .045)
    @add
    def cavewall_3(m):
        """Something grows in this one."""
        m.ao = .55; m.grad = (.72, 1.14); r = random.Random(64); c = CAVE; ores.stone(m, (0, 0, .80), .80, c, r, 12, (1, 1, 1.52), -.90, .040); ores.stone(m, (.37, .26, .40), .50, shade(c, .92), r, 8, (1, 1, 1.05), -.48, .05)
        for x, y, z, h, q, a in ((-.50, -.42, .52, .44, .070, (28, -24)), (-.38, -.58, .32, .34, .058, (46, -8)), (-.62, -.22, .80, .30, .050, (10, -42)), (-.56, -.34, .30, .24, .044, (30, -50))): ores.crystal(m, Vector((x, y, z)), (m.xf((0, 0, 0), (a[0], a[1], 0)) @ Vector((0, 0, 1))).normalized(), h, q, "#8f74c8", 5, "#e0d0ff")
    @add
    def stalagmite(m):
        """A thousand years a thumb. It's doing its best."""
        m.ao = .50; c = "#6b636c"; r = random.Random(5)
        for x, y, h, q, n in ((0, 0, 1.36, .30, 9), (.33, .14, .82, .19, 8), (-.25, .21, .52, .155, 7), (.09, -.29, .36, .125, 7)):
            K = 7; R = []
            for k in range(K + 1): t = k / K; w = q * ((1 - t) ** 1.25 * .92 + .05) * (1.10 if k % 2 else .94); a = r.uniform(-.02, .02); R.append([Vector((x + a * h + cos(360 * i / n + 9 * k) * w * r.uniform(.94, 1.06), y + a * h * .6 + sin(360 * i / n + 9 * k) * w * r.uniform(.94, 1.06), h * t ** .92 - .03)) for i in range(n)])
            m.loft(R, lambda k, i: mix(shade(c, (.86, 1.04)[k % 2] * (1 + .03 * (i % 2))), "#cfc4b4", .10 + .55 * (k / K) ** 2), tex="rock")
        m.ball((.02, .02, -.02), .42, shade(c, .84), (1.05, .95, .22), 1, .14, tex="rock")
    def columns(m, spots, col, seed, grooves=2):
        """Basalt: six-sided, in steps, with the joints that it cooled along."""
        r = random.Random(seed)
        for x, y, q, h in spots:
            t0 = r.uniform(0, 60); k = r.uniform(.84, 1.16); at = lambda w, z: [Vector((x + cos(60 * i + t0) * w, y + sin(60 * i + t0) * w, z)) for i in range(6)]; R = [at(q, 0)]; C = []
            for j in range(grooves): z = h * (j + r.uniform(.75, 1.05)) / (grooves + .6); R += [at(q, z - .018), at(q * .93, z), at(q, z + .018)]; C += [shade(col, k), shade(col, k * .62), shade(col, k * .62)]
            R += [at(q, h - .035), at(q * .84, h)]; C += [shade(col, k * 1.05), shade(col, k * 1.40)]; m.loft(R, C, tex="rock", caps=(False, True))
    @add
    def basalt(m):
        """It looks like somebody did it on purpose."""
        m.ao = .50; columns(m, ((0, .02, .205, 1.50), (.34, .06, .185, 1.02), (-.32, .14, .190, 1.18), (.13, -.31, .180, .72), (-.20, -.27, .170, .52), (.06, .37, .175, .92), (.42, -.24, .130, .30), (-.44, -.12, .125, .26)), "#4c464c", 3); [ores.stone(m, (x, y, .02), q, "#46404a", random.Random(int(x * 90)), 7, (1, 1, .7), -.05) for x, y, q in ((.34, .40, .09), (-.10, -.48, .075))]
    def slag(v):
        def f(m):
            r = random.Random(120 + v); m.ao = .52; columns(m, [(cos(60 * i + v * 13) * .35, sin(60 * i + v * 13) * .35, .232, r.uniform(1.30, 2.10)) for i in range(6)] + [(0, 0, .22, r.uniform(1.95, 2.35))], "#4c4550", 130 + v, 1)
            for i in range(3):
                a = 120 * i + v * 40; x, y = cos(a) * .555, sin(a) * .555; z = 0.0; p = [(x, y, .0)]
                for k in range(4): z += r.uniform(.12, .22); p.append((x + r.uniform(-.05, .05), y + r.uniform(-.05, .05), z))
                m.loft(tube(p, [.040, .036, .026, .017, .003], 5), "#ff7a2a", mat="flame", tex="flat"); ores.stone(m, (cos(a + 40) * .60, sin(a + 40) * .60, .03), .105, "#3c3640", r, 7, (1, 1, .8), -.05)
        return f
    for v in (1, 2, 3): add(slag(v), "cw_slag_%d" % v)

    # ------------------------------------------------ above it
    def rocks(m, c="#6c6860"):
        r = random.Random(17); big = ores.stone(m, (0, 0, .46), .86, c, r, 17, (1, .92, .84), -.70, .042); two = ores.stone(m, (.68, .42, .19), .40, shade(c, .90), r, 10, (1, 1, .88), -.40, .05); ores.stone(m, (-.62, -.42, .12), .25, shade(c, 1.06), r, 9, (1, 1, .84), -.30, .055); ores.stone(m, (-.32, -.72, .05), .13, shade(c, .96), r, 7, (1, 1, .8), -.2, .06); return big, two
    @add
    def boulder(m): m.ao = .55; big, two = rocks(m); tuffet(m, big, (0, 0, .46), 0, .27, "#4a6a2c"); tuffet(m, big, (0, 0, .46), 1, .15, "#58783a"); tuffet(m, big, (0, 0, .46), 3, .16, "#527034"); tuffet(m, two, (.68, .42, .19), 0, .15, "#4a6a2c")
    @add
    def boulder_snow(m): m.ao = .55; big, two = rocks(m, "#686a74"); cap(m, big, (0, 0, .46), .62, .60, SNOW, 2, "snow", .035); cap(m, two, (.68, .42, .19), .52, .40, SNOW, 3, "snow", .045); m.ball((-.62, -.42, .29), .16, SNOW, (1.1, 1, .36), 2, .06, tex="snow"); m.ball((-.15, -.62, .0), .42, SNOW, (1.3, .8, .20), 2, .06, tex="snow")
    @add
    def sea_stack(m):
        """All that's left of a headland. It's not bitter."""
        m.ao = .55; r = random.Random(22); c = "#66635c"
        for k, (z, q, h, x, y) in enumerate(((-.08, 1.12, .52, 0, 0), (.52, .98, .42, .05, .03), (1.02, .84, .40, -.03, .05), (1.48, .74, .36, .07, 0), (1.88, .66, .34, .10, .02))): raw = ores.stone(m, (x, y, z), q, shade(c, (.80, .96, 1.08, .98, 1.12)[k]), r, 12, (1, .96, h), -h * q * .9 if k else -.36, .030)
        cap(m, raw, (.10, .02, 1.88), .55, .4, "#5f8a34", 4, "grass", .05); m.ball((.05, .05, 2.13), .40, "#6a9a3c", (1.1, 1, .20), 2, .09, tex="grass"); ores.stone(m, (.94, .58, -.02), .46, shade(c, .84), r, 10, (1, 1, .74), -.4, .045); ores.stone(m, (-.90, -.62, -.10), .34, shade(c, .92), r, 9, (1, 1, .7), -.3, .05)
        for x, y, a, s in ((-.02, -.10, 200, 1.0), (.34, .02, 320, .9)):      # tenants
            M = m.xf((x, y, 2.20), (0, 0, a), (s, s, s)); m.loft([[M @ Vector((u, p.x, .085 + dz + p.y)) for p in oval((0, 0, 0), q, q * .9, 8)] for u, q, dz in ((-.15, .010, .035), (-.08, .045, .012), (.02, .062, 0), (.09, .040, .020))], ["#c9ced4", "#f4f4ee", "#f4f4ee"], tex="flat"); m.ball(tuple(M @ Vector((.105, 0, .150))), .040 * s, "#f4f4ee", sub=2, tex="flat"); m.loft([[M @ Vector((u, p.x, .142 + p.y)) for p in oval((0, 0, 0), q, q, 5)] for u, q in ((.135, .014), (.190, .003))], "#e8b030", tex="flat"); [rod(m, [M @ Vector((.0, y_, .05)), M @ Vector((.01, y_, 0))], .006, "#e8a040", 4, "flat") for y_ in (-.022, .022)]
    @add
    def limestone_block(m):
        """Cut, squared, and left for whoever is strong enough."""
        m.ao = .50; C = "#b8b09a"; r = random.Random(6)
        for c, s, a, k in (((0, 0, .320), (.96, .80, .64), 6, 0), ((.10, .05, .858), (.72, .60, .43), -12, 1), ((-.53, -.48, .140), (.36, .32, .28), 30, 2)):
            M = m.xf(c, (0, 0, a)); x, y, z = (v / 2 for v in s); b = .030; sh = shade(C, (.92, 1.04, .86)[k]); R = [[M @ Vector((sx * (x - i) * w, sy * (y - i) * w, h)) for sx, sy in ((-1, -.90), (-.92, -1), (.92, -1), (1, -.90), (1, .90), (.92, 1), (-.92, 1), (-1, .90))] for h, i, w in ((-z, b, 1), (-z + b, 0, 1), (-z * .25, 0, .985), (z * .30, 0, 1.0), (z - b, 0, .985), (z, b, .985))]; m.loft(R, [shade(sh, .9), sh, shade(sh, .93), shade(sh, 1.05), shade(sh, 1.18)], tex="rock")
            if k < 2:
                for i in range(6): u = -x * .78 + x * 1.56 * i / 5; m._add([M @ Vector((u + e + (.03 if h > 0 else 0), -y - .003, h * z)) for e, h in ((-.007, -.10), (.007, -.10), (.007, .62), (-.007, .62))], [(0, 1, 2, 3)], shade(sh, .66), tex="flat")
        for x, a in ((-.24, 4), (-.10, -5)): M = m.xf((x, -.03, .665), (0, a, 6)); m.loft([[M @ Vector((sx * .028, sy * w, h)) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for h, w in ((-.06, .006), (.11, .026))], WOOD, tex="grain")
        m.cyl((-.36, .16, .672), .016, .014, .30, WOOD, 7, (0, 88, 30)); M = m.xf((-.235, .232, .700), (0, 0, 30)); m.loft([[M @ Vector((q_, sy * .055, .0 + sz * .048)) for sy, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for q_ in (-.035, .035)], DWOOD, tex="grain")
        for x, y, q in ((.55, -.30, .06), (.46, -.44, .045), (-.12, -.56, .05), (-.60, .10, .055)): ores.stone(m, (x, y, .02), q, C, r, 7, (1, 1, .8), -.03)
    @add
    def cairn(m):
        """Everybody who comes past adds one. Somebody added a snowball."""
        m.ao = .48; r = random.Random(9); c = "#6f727c"
        for k, (z, q, h, x, y) in enumerate(((.12, .37, .46, 0, 0), (.31, .30, .44, .02, -.02), (.47, .25, .46, -.03, .02), (.61, .20, .46, .02, .02), (.73, .150, .50, -.01, -.01), (.82, .105, .56, .01, 0))): ores.stone(m, (x, y, z), q, shade(c, (.90, 1.10, .98, 1.14, .94, 1.10)[k]), r, 10, (1.0, .92, h), -.16 if k == 0 else -h * q * .8, .055)
        m.ball((.005, 0, .905), .078, SNOW, (1, 1, .82), 2, .04, tex="snow"); [ores.stone(m, (x, y, .02), q, c, r, 7, (1, 1, .7), -.04) for x, y, q in ((.34, -.16, .08), (-.30, -.26, .065), (.12, .36, .07))]

    # ------------------------------------------------ cold
    ICE = "#9cc8de"
    @add
    def icewall(m):
        m.ao = .42; m.grad = (.80, 1.10); r = random.Random(14); ores.stone(m, (0, 0, .66), .82, "#86b2ca", r, 12, (1, .96, 1.42), -.76, .045); ores.stone(m, (.24, .20, 1.56), .50, "#a9d0e2", r, 9, (1, 1, 1.12), -.6, .055); ores.stone(m, (-.42, -.38, .24), .36, "#9cc6dc", r, 8, (1, 1, 1.1), -.4, .06)
        for x, y, z, h, q, a, b in ((-.34, -.26, .62, 1.05, .150, 8, -8), (-.52, -.06, .40, .70, .105, -4, -20), (.40, -.42, .10, .56, .100, 18, 12)): ores.crystal(m, Vector((x, y, z)), (m.xf((0, 0, 0), (a, b, 0)) @ Vector((0, 0, 1))).normalized(), h, q, "#b4dcec", 5, "#f4fcff", "snow")
        m.ball((.22, .18, 2.05), .34, SNOW, (1.1, 1, .34), 2, .07, tex="snow"); m.ball((-.40, -.42, .60), .20, SNOW, (1.1, 1, .30), 1, .08, tex="snow")
    @add
    def ice_shard(m):
        m.ao = .36
        for x, y, h, q, a, b, c in ((0, 0, 1.08, .150, 5, 4, ICE), (.20, .07, .74, .105, -9, 19, "#b4d8ea"), (-.17, .11, .62, .098, -10, -20, "#8cbcd6"), (.06, -.18, .46, .080, 24, 6, "#b4d8ea"), (-.13, -.13, .34, .062, 24, -26, ICE)): ores.crystal(m, Vector((x, y, .02)), (m.xf((0, 0, 0), (a, b, 0)) @ Vector((0, 0, 1))).normalized(), h, q, c, 6, "#f0faff", "snow")
        m.ball((.01, .01, -.01), .33, SNOW, (1.05, .95, .30), 2, .07, tex="snow")

    # ------------------------------------------------ and what somebody has done with it since
    @add
    def bog_oak(m):
        """Five thousand years old, and still annoyed about falling over."""
        m.ao = .48; c = "#38302b"; r = random.Random(3); p = bend([(-.22, 1.10, .10), (-.10, .45, .19), (.04, -.15, .17), (.20, -.82, .24)], 3); n = 11; R = tube(p, [.150, .175, .195, .205, .205, .200, .205, .215, .225, .250][:len(p)], n); m.loft([[v + Vector((r.uniform(-.012, .012), 0, r.uniform(-.012, .012))) for v in q] for q in R], lambda k, i: shade(c, (.84, 1.12, .96)[(i + k // 2) % 3]), tex="bark", caps=(True, True))
        e = Vector(p[-1]); d = (e - Vector(p[-2])).normalized(); u = Vector((d.y, -d.x, 0)).normalized(); v = u.cross(d)
        for k, (q, col) in enumerate(((.225, "#6a5644"), (.165, "#4e3f34"), (.140, "#6a5644"), (.075, "#4e3f34"), (.050, "#6a5644"))): m._add([e + d * (.004 + .002 * k) + (u * cos(30 * i) + v * sin(30 * i)) * q for i in range(12)], [tuple(range(12))], col, tex="flat")
        for a, b, w in (((-.02, .30, .24), (-.36, .02, .58), .070), ((.03, -.05, .30), (.42, .28, .50), .062), ((-.12, .62, .20), (.12, .92, .52), .050), ((.12, -.46, .28), (-.22, -.62, .46), .045)): a, b = Vector(a), Vector(b); mid = (a + b) / 2 + Vector((0, 0, .06)); rod(m, bend([tuple(a), tuple(mid), tuple(b)], 2), [w, w * .85, w * .62, w * .42, .008], c, 7, "bark")
        for x, y, z, q in ((.02, .10, .345, .15), (-.13, .58, .335, .11), (.15, -.50, .420, .12)): m.ball((x, y, z), q, "#5a7a34", (1, 1.3, .32), 1, .14, tex="grass")
        for x, y, z, s in ((.235, -.20, .20, 1), (.250, -.10, .27, .7), (-.235, .32, .20, .9)): m.lathe([(.004, .030 * s), (.070 * s, .012 * s), (.074 * s, 0), (.02 * s, -.008 * s)], ["#c8823a", "#e8c890", "#f0e2c0"], 9, (x, y, z), (0, 18 if x > 0 else -18, 0), tex="flat")
    def mote_door(m, ajar):
        """Six marks round the arch, one for each kind of weather."""
        m.ao = .44; C = "#8f8b92"; J.stone(m, (0, 0, .06), (1.34, .64, .12), shade(C, .84), 2)
        for s in (-1, 1): [J.stone(m, (s * .565, 0, .12 + .325 * (k + .5)), (.225 + .02 * (k % 2), .32, .325), shade(C, (.94, 1.06, .98, 1.10, .96, 1.04)[k]), 20 + k + 9 * (s > 0), .05) for k in range(6)]
        J.stone(m, (0, 0, 2.185), (1.46, .36, .27), shade(C, 1.05), 40, .05); slab(m, (0, 0, 2.345), (1.30, .30, .060), shade(C, .9), .012, tex="rock")
        for k, c in enumerate(("#8ad0f0", "#f0a040", "#7ac86a", "#c89ae8", "#f0e070", "#f4f4ff")): x = -.45 + .18 * k; m.loft([[Vector((x + .042 * w * cos(60 * i + 30), -.186 - e, 2.190 + .042 * w * sin(60 * i + 30))) for i in range(6)] for e, w in ((0, 1), (.012, 1), (.016, .7))], c, tex="flat", lit=True)
        if ajar: m._add([(-.455, .06, .125), (.455, .06, .125), (.455, .06, 2.055), (-.455, .06, 2.055)], [(0, 1, 2, 3)], "#ffffff", "glow")
        M = m.xf((-.455, .035, 0), (0, 0, -84 if ajar else 0)); D = "#5a4a6e"; L = lambda x, y, z: M @ Vector((x, y, z))
        for k in range(5): x0 = .182 * k; m.loft([[L(x0 + .004 + dx * .174, dy, z) for dx, dy in ((0, -.045), (.06, -.055), (.94, -.055), (1, -.045), (1, .045), (0, .045))] for z in (.128, 2.05)], shade(D, (1.0, 1.14, .92, 1.10, .98)[k]), tex="grain")
        for z in (.45, 1.75): m.loft([[L(x, y, z + h) for x, h in ((0, -.040), (.82, -.030), (.88, 0), (.82, .030), (0, .040))] for y in (-.055, -.072)], J.FE, tex="metal")
        P_ = [(L(.455, -.062, 1.32), .17)]
        for p, q in P_: n_ = (M.to_3x3() @ Vector((0, -1, 0))).normalized(); a_ = (M.to_3x3() @ Vector((1, 0, 0))).normalized(); b_ = Vector((0, 0, 1)); m._add([p + n_ * .004 + (a_ * sin(22.5 * i) + b_ * cos(22.5 * i)) * q * (1 if i % 4 == 0 else (.62 if i % 2 == 0 else .36)) for i in range(16)] + [p + n_ * .030], [((i + 1) % 16, i, 16) for i in range(16)], [("#d8c0ff", "#a88ae0")[i % 2] for i in range(16)], tex="flat", lit=True); m.ball(tuple(p + n_ * .034), .036, "#ffffff", (1, 1, 1), 2, mat="glow")
        m.ball(tuple(L(.82, -.085, 1.05)), .038, J.BRASS, sub=2)
    add(lambda m: mote_door(m, False), "rune_door"); add(lambda m: mote_door(m, True), "rune_door_open")
