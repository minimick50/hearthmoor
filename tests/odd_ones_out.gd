extends "res://tests/run_tests.gd"
## Lists what floats, is buried or sticks into something else, above ground. Copy it to tests/probe.gd and run: godot --headless --path . -- --probe
const FLAT := ["pebbles", "shells", "twig", "leaf_litter", "grass_tuft", "flowers", "heather_a", "heather_b", "fern", "bush", "gorse", "reeds", "bone_bits", "mushrooms", "snow_drift", "driftwood", "cobweb", "rug"]
var feet := {}
## What a model covers near the ground: a trunk, and not the leaves.
func foot(nm: String, up: float) -> Rect2:
	var key := nm + str(up)
	if feet.has(key): return feet[key]
	var mesh := Models.prop(nm); var lo := mesh.get_aabb().position.y; var r := Rect2(); var first := true
	for i in mesh.get_surface_count():
		for v: Vector3 in mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]:
			if v.y > lo + up: continue
			if first: r = Rect2(v.x, v.z, 0, 0); first = false
			else: r = r.expand(Vector2(v.x, v.z))
	feet[key] = r
	return r
const SKIP := ["em_strings", "em_strings_low", "mo_strings", "ha_lamps", "painting", "em_mast", "glass_awning_torn", "birthday_slice", "sands_swirl", "em_lights"]
func run() -> void:
	w = main.world
	var m: MapData = w.map
	var all: Array = []      # [name, centre x, centre z, half x, half z, low, high, ground low, ground high, object?]
	var add := func(nm: String, x: float, z: float, rot: float, sc: float, y: float, isobj: bool) -> void:
		var mesh := Models.prop(nm)
		if mesh == null or z >= MapData.SURFACE_H: return
		if nm in SKIP: return
		var bb := mesh.get_aabb()
		var ft := foot(nm, 1.3)
		var fb := foot(nm, 0.25)
		var c := Vector3(ft.get_center().x, 0, ft.get_center().y).rotated(Vector3.UP, rot) * sc
		var hx := (absf(cos(rot)) * ft.size.x + absf(sin(rot)) * ft.size.y) * sc / 2.0
		var hz := (absf(sin(rot)) * ft.size.x + absf(cos(rot)) * ft.size.y) * sc / 2.0
		var c2 := Vector3(fb.get_center().x, 0, fb.get_center().y).rotated(Vector3.UP, rot) * sc
		var bx := (absf(cos(rot)) * fb.size.x + absf(sin(rot)) * fb.size.y) * sc / 2.0
		var bz := (absf(sin(rot)) * fb.size.x + absf(cos(rot)) * fb.size.y) * sc / 2.0
		var base := m.height(x, z) + y
		var g0 := 99.0; var g1 := -99.0
		for a: float in [-0.7, 0.0, 0.7]: for b: float in [-0.7, 0.0, 0.7]:
			var g := m.height(x + c2.x + bx * a / 0.7, z + c2.z + bz * b / 0.7); g0 = minf(g0, g); g1 = maxf(g1, g)
		all.append([nm, x + c.x, z + c.z, hx, hz, base + bb.position.y * sc, base + bb.end.y * sc, g0, g1, isobj])
	for key: int in m.chunks:
		if key >= 1 << 20: continue
		for k: String in m.chunks[key]:
			var r: PackedFloat32Array = m.chunks[key][k]
			for i in range(0, r.size(), 5): add.call(k, r[i], r[i + 2], r[i + 3], r[i + 4], r[i + 1] - m.height(r[i], r[i + 2]), false)
	for o: WorldObject in w.objects:
		if o.model_id == "" or o.tile.y >= MapData.SURFACE_H: continue
		if o.data.has("sea") or o.def.get("sea", false): continue
		add.call(o.model_id, o.tile.x + o.size.x / 2.0, o.tile.y + o.size.y / 2.0, o.rotation.y, 1.0, float(o.data.get("dy", 0.0)), true)
	print("ODD all ", all.size())
	var fl: Array = []; var bu: Array = []
	for a: Array in all:
		if a[0] in FLAT: continue
		var gap: float = a[5] - a[7]
		if gap > 0.30 and a[6] - a[5] > 0.25: fl.append([gap, a])
		if a[8] - a[5] > maxf(0.7, (a[6] - a[5]) * 0.45): bu.append([a[8] - a[5], a])
	fl.sort_custom(func(p: Array, q: Array) -> bool: return p[0] > q[0]); bu.sort_custom(func(p: Array, q: Array) -> bool: return p[0] > q[0])
	var show := func(t: String, l: Array, n: int) -> void:
		var seen := {}
		for e: Array in l:
			var k: String = e[1][0]
			seen[k] = seen.get(k, []) + ["%d,%d(%.1f)" % [e[1][1], e[1][2], e[0]]]
		var out: Array = []
		for k: String in seen: out.append("%s x%d %s" % [k, seen[k].size(), " ".join(seen[k].slice(0, 4))])
		print("ODD %s %d: " % [t, l.size()], " | ".join(out.slice(0, n)))
	show.call("floating", fl, 60); show.call("buried", bu, 60)
	var grid := {}
	for i in all.size(): var k := Vector2i(int(all[i][1]) / 4, int(all[i][2]) / 4); grid[k] = grid.get(k, []) + [i]
	var ov: Array = []
	for i in all.size():
		var a: Array = all[i]
		if a[0] in FLAT or a[6] - a[5] < 0.3: continue
		var c := Vector2i(int(a[1]) / 4, int(a[2]) / 4)
		for j in range(-1, 2): for q in range(-1, 2):
			for n: int in grid.get(c + Vector2i(q, j), []):
				if n <= i: continue
				var b: Array = all[n]
				if b[0] in FLAT or b[6] - b[5] < 0.3: continue
				var dx := minf(a[1] + a[3], b[1] + b[3]) - maxf(a[1] - a[3], b[1] - b[3])
				var dz := minf(a[2] + a[4], b[2] + b[4]) - maxf(a[2] - a[4], b[2] - b[4])
				var dy := minf(a[6], b[6]) - maxf(a[5], b[5])
				if dx <= 0.12 or dz <= 0.12 or dy <= 0.12: continue
				var v := dx * dz * dy
				var least := minf(a[3] * a[4] * 4.0 * (a[6] - a[5]), b[3] * b[4] * 4.0 * (b[6] - b[5]))
				if v / least > 0.22: ov.append([v / least, a, b])
	ov.sort_custom(func(p: Array, q: Array) -> bool: return p[0] > q[0])
	var pairs := {}
	for e: Array in ov:
		var k := "%s+%s" % [e[1][0], e[2][0]] if e[1][0] < e[2][0] else "%s+%s" % [e[2][0], e[1][0]]
		pairs[k] = pairs.get(k, []) + ["%d,%d(%d%%)" % [(e[1][1] + e[2][1]) / 2.0, (e[1][2] + e[2][2]) / 2.0, e[0] * 100]]
	var l: Array = []
	for k: String in pairs: l.append("%s x%d %s" % [k, pairs[k].size(), " ".join(pairs[k].slice(0, 3))])
	print("ODD overlapping %d in %d kinds: " % [ov.size(), pairs.size()], " | ".join(l))
	get_tree().quit()
