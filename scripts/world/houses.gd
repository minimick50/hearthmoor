class_name Houses
extends RefCounted
## Builds each building from its plan in MapData: walls you walk between, and a separate top (upper floor, roof, chimney) that hides
## when you go inside. One mesh each, so a whole house is two draw calls.

const FLOOR_H := 2.36
const UPPER_H := 1.95
# texture layers, and how many tiles one repeat covers
const PLASTER := [1, 2.0]
const GRAIN := [3, 1.0]
const PLANKS := [2, 1.0]
const ASHLAR := [4, 1.0]
const RUBBLE := [5, 1.5]
const BRICK := [6, 1.0]
const TILE := [7, 1.5]
const SLATE := [8, 1.5]
const THATCH := [9, 1.5]
const METAL := [12, 1.0]
const FLAT := [0, 1.0]
const SNOW := [20, 2.0]
const CREAM := ["#e2d5b4", "#d9c79e", "#e6dcc6", "#dcc9a8", "#e0cfae"]
## Extra details by position on the map: floors, sign (an item icon), trim (shutters and doors), roof material, plaster.
const LOOKS := {
	Vector2i(46, 52): {"tint": "#5c6673", "floors": 2, "sign": "coins", "trim": "#2f4f6a", "roof": "slate"}, Vector2i(74, 53): {"tint": "#a8683e", "floors": 2, "sign": "bread", "trim": "#a8502a", "roof": "tile", "plaster": "#ecdcb8"}, Vector2i(46, 66): {"tint": "#7d4e3c", "floors": 1, "sign": "hammer", "trim": "#3a3530", "roof": "tile", "chimney": 1.5},
	Vector2i(74, 66): {"tint": "#6d7a4e", "floors": 2, "sign": "bucket", "trim": "#4a6a3a", "roof": "tile"}, Vector2i(58, 45): {"tint": "#5f6478", "floors": 1, "roof": "slate", "trim": "#5a3a6a", "tall": 1.0, "chimney": 0.0, "sign": "holy_symbol"}, Vector2i(56, 73): {"tint": "#565a80", "floors": 2, "sign": "air_rune", "trim": "#4a4a8a", "roof": "slate"},
	Vector2i(67, 73): {"floors": 1, "sign": "ball_of_wool", "trim": "#8a6a3a", "roof": "thatch"}, Vector2i(47, 75): {"floors": 1, "sign": "attack_potion_3", "trim": "#3a6a5a", "roof": "thatch"}, Vector2i(74, 45): {"tint": "#77804a", "floors": 1, "sign": "oak_shortbow", "trim": "#5a7a3a", "roof": "tile"}, Vector2i(47, 45): {"tint": "#8f4c3e", "floors": 1, "sign": "steel_sword", "trim": "#7a2f2a", "roof": "tile"},
	Vector2i(42, 82): {"floors": 1, "roof": "thatch", "trim": "#7a5a30"}, Vector2i(74, 104): {"tint": "#5a7686", "floors": 1, "sign": "raw_shrimp", "roof": "slate", "trim": "#3a6a8a", "plaster": "#dfe4de"}, Vector2i(65, 30): {"tint": "#8a5642", "floors": 1, "roof": "tile", "trim": "#5a3a2a"}}

class Pen:
	## Collects boxes and quads in the local space of one wall or roof side.
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var uv := PackedVector2Array()
	## Window glass is drawn separately, because it lights up when it gets dark.
	var gv := PackedVector3Array()
	var gc := PackedColorArray()
	var at := Transform3D.IDENTITY
	var dark_top := 99.0      # height of the eaves: walls get darker just under them
	var rng := RandomNumberGenerator.new()
	func shade(p: Vector3) -> float: return lerpf(0.66, 1.0, smoothstep(0.0, 0.75, p.y)) * (1.0 - 0.30 * smoothstep(dark_top - 0.55, dark_top, p.y) if p.y <= dark_top + 0.05 else 1.0)
	func quad(a: Vector3, b: Vector3, d: Vector3, e: Vector3, col: Color, tex: Array, along := false, plain := false) -> void:
		var p := [at * a, at * b, at * d, at * e]
		var nr: Vector3 = (p[2] - p[0]).cross(p[1] - p[0]).normalized()
		if nr.length_squared() < 0.5: nr = (p[3] - p[0]).cross(p[2] - p[0]).normalized()
		var u := Vector3.UP.cross(nr) if absf(nr.y) < 0.95 else Vector3.RIGHT
		if along: u = (p[1] - p[0]) if p[0].distance_squared_to(p[1]) >= p[1].distance_squared_to(p[2]) else (p[2] - p[1])
		u = u.normalized()
		var w := u.cross(nr)
		var off := Vector2(rng.randf(), rng.randf()) if along else Vector2.ZERO
		for i: int in [0, 1, 2, 0, 2, 3]:
			var q: Vector3 = p[i]
			var k := 1.0 if plain else shade(q)
			v.append(q); n.append(nr); c.append(Color(col.r * k, col.g * k, col.b * k, float(tex[0]) * 8.0 / 255.0)); uv.append(Vector2(q.dot(u), q.dot(w)) / float(tex[1]) + off)
	func glass(a: Vector3, b: Vector3, d: Vector3, e: Vector3, col: Color, lamp: float) -> void:
		var p := [at * a, at * b, at * d, at * e]
		for i: int in [0, 1, 2, 0, 2, 3]: gv.append(p[i]); gc.append(Color(col, lamp))
	## A box from corner lo to corner hi. skip leaves out faces nobody can see: l r b t (left, right, bottom, top) f k (front, back)
	func box(lo: Vector3, hi: Vector3, col: Color, tex: Array, skip := "b", along := false) -> void:
		var a := lo; var h := hi
		if not "f" in skip: quad(Vector3(a.x, a.y, h.z), Vector3(h.x, a.y, h.z), Vector3(h.x, h.y, h.z), Vector3(a.x, h.y, h.z), col, tex, along)
		if not "k" in skip: quad(Vector3(h.x, a.y, a.z), Vector3(a.x, a.y, a.z), Vector3(a.x, h.y, a.z), Vector3(h.x, h.y, a.z), col, tex, along)
		if not "l" in skip: quad(Vector3(a.x, a.y, a.z), Vector3(a.x, a.y, h.z), Vector3(a.x, h.y, h.z), Vector3(a.x, h.y, a.z), col, tex, along)
		if not "r" in skip: quad(Vector3(h.x, a.y, h.z), Vector3(h.x, a.y, a.z), Vector3(h.x, h.y, a.z), Vector3(h.x, h.y, h.z), col, tex, along)
		if not "t" in skip: quad(Vector3(a.x, h.y, h.z), Vector3(h.x, h.y, h.z), Vector3(h.x, h.y, a.z), Vector3(a.x, h.y, a.z), col, tex, along)
		if not "b" in skip: quad(Vector3(a.x, a.y, a.z), Vector3(h.x, a.y, a.z), Vector3(h.x, a.y, h.z), Vector3(a.x, a.y, h.z), col, tex, along)
	## A beam between two points in the plane of the wall.
	func beam(a: Vector2, b: Vector2, wide: float, z0: float, z1: float, col: Color) -> void:
		var old := at
		var d := b - a
		at = at * Transform3D(Basis(Vector3.BACK, d.angle()), Vector3(a.x, a.y, 0))
		box(Vector3(0, -wide / 2.0, z0), Vector3(d.length(), wide / 2.0, z1), col, GRAIN, "lrk", true)
		at = old
	func mesh() -> ArrayMesh:
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_NORMAL] = n; arr[Mesh.ARRAY_COLOR] = c; arr[Mesh.ARRAY_TEX_UV] = uv
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		m.surface_set_material(0, Models.base_material())
		if not gv.is_empty():
			var g := []
			g.resize(Mesh.ARRAY_MAX)
			g[Mesh.ARRAY_VERTEX] = gv; g[Mesh.ARRAY_COLOR] = gc
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, g)
			m.surface_set_material(1, Models.pane())
		return m

## The four sides, seen from outside: x runs to the right along the wall, y is up and z points outwards.
static func side(r: Dictionary, s: int, grow := 0.0, y := 0.0) -> Array:
	var x0: float = r.x - grow; var z0: float = r.z - grow; var x1: float = r.x + r.w + grow; var z1: float = r.z + r.h + grow
	match s:
		MapData.S: return [Transform3D(Basis(Vector3.RIGHT, Vector3.UP, Vector3.BACK), Vector3(x0, y, z1)), x1 - x0]
		MapData.N: return [Transform3D(Basis(Vector3.LEFT, Vector3.UP, Vector3.FORWARD), Vector3(x1, y, z0)), x1 - x0]
		MapData.E: return [Transform3D(Basis(Vector3.FORWARD, Vector3.UP, Vector3.RIGHT), Vector3(x1, y, z1)), z1 - z0]
	return [Transform3D(Basis(Vector3.BACK, Vector3.UP, Vector3.LEFT), Vector3(x0, y, z0)), z1 - z0]

static func build(r: Dictionary) -> Dictionary:
	var out := {}
	for c in steps(r, out): c.call()
	return out

const SIDES := [MapData.N, MapData.E, MapData.S, MapData.WW]
## A building in small steps, to be called in order. Afterwards out has its walls, rooms, top, height and sign.
static func steps(r: Dictionary, out: Dictionary) -> Array[Callable]:
	# Platforms in the open: only the floors that the pack has made, without walls or a roof.
	if r.get("open", false):
		out.merge({"walls": ArrayMesh.new(), "rooms": range(1, int(r.storeys)).map(func(_i: int) -> ArrayMesh: return ArrayMesh.new()), "top": ArrayMesh.new(), "height": 9.0, "sign": {}})
		return []
	var k: Dictionary = LOOKS.get(Vector2i(r.x, r.z), r.get("look", {}))
	var rng := RandomNumberGenerator.new()
	rng.seed = r.x * 977 + r.z * 131
	var style: String = r.get("style", "wall")
	var o := {"stone": style == "stonewall", "plaster": Color(k.get("plaster", CREAM[rng.randi() % CREAM.size()])), "timber": Color(k.get("timber", ["#5b3d25", "#4a3322", "#6a4a2e"][rng.randi() % 3])), "trim": Color(k.get("trim", "#6a4a3a")), "floors": 1 if int(r.get("storeys", 1)) > 1 else int(k.get("floors", 1)), "rng": rng,
		"wall": Color(k.get("stone", ["#a29c90", "#98938a", "#a8a091"][rng.randi() % 3])), "y": (FLOOR_H if int(r.get("storeys", 1)) == 1 else MapData.STOREY) + float(k.get("tall", 0.0))}
	var low := Pen.new(); low.rng.seed = 5
	var top := Pen.new(); top.rng.seed = 6
	low.dark_top = o.y
	var rooms: Array[ArrayMesh] = []
	var y: float = o.y * int(r.get("storeys", 1))
	var grow := 0.16 if o.floors > 1 else 0.0
	var eaves: float = y + (UPPER_H if o.floors > 1 else 0.0)
	out.merge({"rooms": rooms, "height": eaves + minf(minf(r.w, r.h) * 0.5, 3.0) + 0.6, "sign": _sign_spot(r, k)})
	var todo: Array[Callable] = []
	for s: int in SIDES: todo.append(func() -> void:
		var q := side(r, s)
		low.at = q[0]
		_ground_wall(low, r, s, roundi(q[1]), o))
	todo.append(func() -> void: out["walls"] = low.mesh())
	# Storeys you can climb to are whole rooms of their own.
	for f in range(1, int(r.get("storeys", 1))):
		var up := Pen.new()
		up.rng.seed = 7 + f
		up.dark_top = o.y
		for s: int in SIDES: todo.append(func() -> void:
			var q := side(r, s)
			up.at = q[0]
			_ground_wall(up, {"x": r.x, "z": r.z, "w": r.w, "h": r.h, "doors": []}, s, roundi(q[1]), o))
		todo.append(func() -> void: rooms.append(up.mesh()))
	if o.floors > 1:
		for s: int in SIDES: todo.append(func() -> void:
			var q := side(r, s, grow)
			top.dark_top = eaves
			top.at = q[0]
			_upper_wall(top, q[1], y, o))
	todo.append(func() -> void:
		top.dark_top = 99.0
		if r.kind == "flat":
			top.at = Transform3D.IDENTITY
			top.box(Vector3(r.x - 0.1, eaves - 0.06, r.z - 0.1), Vector3(r.x + r.w + 0.1, eaves + 0.04, r.z + r.h + 0.1), o.wall.darkened(0.12), ASHLAR, "b")
		elif k.has("roof_by"): (load(k.roof_by) as GDScript).call("roof", top, r, eaves, grow, k, o)      # a pack that draws its own roofs
		else: _roof(top, r, eaves, grow, k, o))
	todo.append(func() -> void: out["top"] = top.mesh())
	return todo

static func _door_at(r: Dictionary, s: int) -> Array:
	var out: Array = []
	for d: Array in r.get("doors", []):
		if d[2] != s: continue
		out.append({MapData.S: d[0] - r.x, MapData.N: r.x + r.w - 1 - d[0], MapData.E: r.z + r.h - 1 - d[1], MapData.WW: d[1] - r.z}[s])
	return out

static func _ground_wall(p: Pen, r: Dictionary, s: int, n: int, o: Dictionary) -> void:
	var doors := _door_at(r, s)
	var win: Array = []
	for i in n:
		if i in doors or i == 0 or i == n - 1: continue
		if (i % 2 == 1 if n % 2 == 1 else (i % 2 == 1 if i < n / 2 else i % 2 == 0)) and not (i - 1 in doors) and not (i + 1 in doors): win.append(i)
	var y1: float = o.y
	var wood: Color = o.timber
	for i in n:
		if i in doors: _door(p, i, y1, o); continue
		var hole: bool = i in win
		if o.stone:
			p.box(Vector3(i, 0, -0.17), Vector3(i + 1, 0.5, 0.17), o.wall.darkened(0.14), ASHLAR, "blr")
			_panel(p, i, 0.5, y1, 0.11, o.wall, ASHLAR, hole)
		else:
			p.box(Vector3(i, 0, -0.13), Vector3(i + 1, 0.36, 0.14), Color("#99938a"), RUBBLE, "blr")
			_panel(p, i, 0.36, y1, 0.07, o.plaster, PLASTER, hole)
		if hole: _window(p, i + 0.5, 1.40, o, not o.stone, o.stone)
	if o.stone:
		p.box(Vector3(0, y1 - 0.14, -0.16), Vector3(n, y1, 0.19), o.wall.lightened(0.10), ASHLAR, "blr")
		var q := 0
		while 0.02 + q * 0.32 < y1 - 0.2:      # corner stones, long and short in turn
			var l := 0.40 if q % 2 else 0.26
			var y := 0.02 + q * 0.32
			p.box(Vector3(-0.19, y, -0.02), Vector3(l, minf(y + 0.30, y1 - 0.15), 0.20), o.wall.lightened(0.16 if q % 2 else 0.10), FLAT, "bk")
			p.box(Vector3(n - (0.26 if q % 2 else 0.40), y, -0.02), Vector3(n + 0.19, minf(y + 0.30, y1 - 0.15), 0.20), o.wall.lightened(0.10 if q % 2 else 0.16), FLAT, "bk")
			q += 1
	else:
		for i in n + 1:
			var post: bool = i == 0 or i == n or i % 2 == 0 or (i in doors) or (i - 1 in doors)
			if not post: continue
			var h := 0.11 if i in [0, n] else 0.06
			p.box(Vector3(i - h, 0.0 if i in [0, n] else 0.36, -0.11), Vector3(i + h, y1, 0.115 if i in [0, n] else 0.10), wood, GRAIN, "bt", true)
		for i in n:
			if i in doors: continue
			p.box(Vector3(i, 0.36, -0.10), Vector3(i + 1, 0.48, 0.105), wood, GRAIN, "blr", true)
			if not i in win and (i == 0 or i == n - 1): p.beam(Vector2(i + 0.14, 0.52) if i == 0 else Vector2(i + 0.86, 0.52), Vector2(i + 0.88, y1 - 0.14) if i == 0 else Vector2(i + 0.12, y1 - 0.14), 0.11, 0.0, 0.088, wood)
			elif not i in win: p.box(Vector3(i, 1.30, -0.09), Vector3(i + 1, 1.40, 0.09), wood, GRAIN, "blr", true)
		p.box(Vector3(0, y1 - 0.14, -0.11), Vector3(n, y1, 0.125), wood.lightened(0.05), GRAIN, "lr", true)

## One tile of wall surface. A window tile gets four pieces round the hole.
static func _panel(p: Pen, i: float, y0: float, y1: float, t: float, col: Color, tex: Array, hole: bool) -> void:
	if not hole:
		var rows := [y0, minf(y0 + 0.5, y1), maxf(y1 - 0.6, y0 + 0.6), y1]
		for k in 3: p.box(Vector3(i, rows[k], -t), Vector3(i + 1, rows[k + 1], t), col, tex, "blr" if k == 2 else "btlr")
		return
	p.box(Vector3(i, y0, -t), Vector3(i + 1, 1.00, t), col, tex, "blr")
	p.box(Vector3(i, 1.80, -t), Vector3(i + 1, y1, t), col, tex, "lr")
	p.box(Vector3(i, 1.00, -t), Vector3(i + 0.20, 1.80, t), col, tex, "btl")
	p.box(Vector3(i + 0.80, 1.00, -t), Vector3(i + 1, 1.80, t), col, tex, "btr")

static func _window(p: Pen, x: float, y: float, o: Dictionary, shutters: bool, stone := false) -> void:
	var w := 0.30
	var h := 0.40
	var f: Color = o.wall.lightened(0.18) if stone else o.timber
	var ft: Array = FLAT if stone else GRAIN
	# Its place decides whether anybody is up behind it, so it is the same window every night.
	var q := p.at * Vector3(x, y, 0)
	var lamp := fposmod(sin(q.x * 12.9 + q.z * 78.2 + q.y * 37.7) * 437.5, 1.0)
	p.glass(Vector3(x - w, y - h, 0.01), Vector3(x + w, y - h, 0.01), Vector3(x + w, y + h, 0.01), Vector3(x - w, y + h, 0.01), Color("#31505f"), lamp)
	p.glass(Vector3(x - w, y + h * 0.1, 0.014), Vector3(x - w * 0.2, y + h, 0.014), Vector3(x + w * 0.35, y + h, 0.014), Vector3(x - w, y - h * 0.5, 0.014), Color("#6f98a6"), lamp)
	p.quad(Vector3(x + w, y - h, -0.01), Vector3(x - w, y - h, -0.01), Vector3(x - w, y + h, -0.01), Vector3(x + w, y + h, -0.01), Color("#9fc4cc"), FLAT, false, true)
	for d: float in [-1.0, 1.0]:
		p.box(Vector3(x + d * w - 0.05, y - h - 0.02, -0.11), Vector3(x + d * w + 0.05, y + h + 0.02, 0.12 if not stone else 0.15), f, ft, "bt", true)
	p.box(Vector3(x - w - 0.07, y + h - 0.02, -0.11), Vector3(x + w + 0.07, y + h + (0.16 if stone else 0.08), 0.13 if not stone else 0.17), f, ft, "", true)
	p.box(Vector3(x - w - 0.10, y - h - 0.09, -0.12), Vector3(x + w + 0.10, y - h, 0.20), f, ft, "", true)
	p.box(Vector3(x - 0.018, y - h, -0.03), Vector3(x + 0.018, y + h, 0.045), o.timber, FLAT, "btk")
	for d: float in [-0.14, 0.14]: p.box(Vector3(x - w, y + d - 0.014, -0.03), Vector3(x + w, y + d + 0.014, 0.04), o.timber, FLAT, "lrk")
	if shutters:
		for d: float in [-1.0, 1.0]:
			var a := x + d * (w + 0.06)
			p.box(Vector3(minf(a, a + d * 0.22), y - h, 0.07), Vector3(maxf(a, a + d * 0.22), y + h, 0.125), o.trim, PLANKS, "bk", true)

static func _door(p: Pen, i: float, y1: float, o: Dictionary) -> void:
	var f: Color = o.wall.lightened(0.18) if o.stone else o.timber
	var ft: Array = FLAT if o.stone else GRAIN
	var t := 0.20 if o.stone else 0.13
	for d: float in [0.0, 0.88]: p.box(Vector3(i + d, 0, -t), Vector3(i + d + 0.12, 2.04, t), f, ft, "bt", true)
	p.box(Vector3(i - 0.04, 1.98, -t), Vector3(i + 1.04, 2.14, t + 0.03), f, ft, "", true)
	p.box(Vector3(i, 2.14, -0.09), Vector3(i + 1, y1, 0.09), o.wall if o.stone else o.plaster, ASHLAR if o.stone else PLASTER, "blr")
	p.box(Vector3(i - 0.06, 0, t - 0.04), Vector3(i + 1.06, 0.07, t + 0.30), Color("#a09a90"), FLAT, "bk")
	var old := p.at
	p.at = p.at * Transform3D(Basis(Vector3.UP, deg_to_rad(-104)), Vector3(i + 0.12, 0.05, t - 0.03))
	p.box(Vector3(0, 0, -0.035), Vector3(0.76, 1.90, 0.035), o.trim, PLANKS, "b", true)
	for y: float in [0.32, 1.50]: p.box(Vector3(0, y, -0.05), Vector3(0.60, y + 0.08, 0.05), Color("#3a3b3f"), METAL, "", true)
	p.box(Vector3(0.62, 0.90, -0.075), Vector3(0.68, 1.00, 0.075), Color("#c9a23a"), METAL, "")
	p.at = old

static func _upper_wall(p: Pen, length: float, y: float, o: Dictionary) -> void:
	var wood: Color = o.timber
	var n := maxi(2, roundi(length / 1.35))
	var u := length / n
	var y1 := y + UPPER_H
	p.box(Vector3(-0.02, y - 0.10, -0.30), Vector3(length + 0.02, y + 0.10, 0.06), wood.lightened(0.05), GRAIN, "lrk", true)
	for i in int(length / 0.62): p.box(Vector3(0.18 + i * 0.62, y - 0.20, -0.20), Vector3(0.30 + i * 0.62, y - 0.08, 0.09), wood.darkened(0.1), GRAIN, "tk", true)
	for i in n:
		var x := i * u
		var hole := i % 2 == 1 if n % 2 == 1 else (i % 2 == 1 if i < n / 2 else i % 2 == 0)
		var c := x + u / 2.0
		p.quad(Vector3(x, y + 0.1, 0), Vector3(x + u, y + 0.1, 0), Vector3(x + u, y + 1.2, 0), Vector3(x, y + 1.2, 0), o.plaster, PLASTER)
		p.quad(Vector3(x, y + 1.2, 0), Vector3(x + u, y + 1.2, 0), Vector3(x + u, y1, 0), Vector3(x, y1, 0), o.plaster, PLASTER)
		if hole:
			var old := p.at
			p.at = p.at * Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.03))
			_window(p, c, y + 1.05, o, true)
			p.at = old
			if o.rng.randf() < 0.55:      # a flower box
				p.box(Vector3(c - 0.36, y + 0.38, 0.05), Vector3(c + 0.36, y + 0.54, 0.26), wood.lightened(0.12), PLANKS, "bk", true)
				for q in 7: p.box(Vector3(c - 0.32 + q * 0.095, y + 0.52, 0.08), Vector3(c - 0.24 + q * 0.095, y + 0.60 + 0.05 * (q % 3), 0.22), Color(["#d8486a", "#e8cc3a", "#5a9a3a", "#e8e8f0"][(q * 3 + i) % 4]), FLAT, "bk")
		else: p.beam(Vector2(x + 0.10, y + 0.16) if i < n / 2 else Vector2(x + u - 0.10, y + 0.16), Vector2(x + u - 0.10, y1 - 0.12) if i < n / 2 else Vector2(x + 0.10, y1 - 0.12), 0.11, 0.0, 0.05, wood)
	for i in n + 1: p.box(Vector3(i * u - (0.10 if i in [0, n] else 0.055), y, -0.04), Vector3(i * u + (0.10 if i in [0, n] else 0.055), y1, 0.075 if i in [0, n] else 0.06), wood, GRAIN, "btk", true)
	p.box(Vector3(0, y1 - 0.12, -0.04), Vector3(length, y1, 0.08), wood, GRAIN, "lrk", true)

static func _roof(p: Pen, r: Dictionary, y: float, grow: float, k: Dictionary, o: Dictionary) -> void:
	var kind: String = k.get("roof", "tile")
	var tex: Array = {"tile": TILE, "slate": SLATE, "thatch": THATCH, "snow": SNOW}[kind]
	var col := Color(k.get("tint", r.color)) if kind != "thatch" else Color("#c9a95f")
	var thick := 0.26 if kind == "thatch" else 0.13
	var wide: bool = r.w >= r.h                              # the ridge follows the long side
	var a: float = (r.w if wide else r.h) + grow * 2.0        # along the ridge
	var b: float = (r.h if wide else r.w) + grow * 2.0        # across
	var up := minf(b * 0.5 * 0.92, 3.1)
	var mid := Vector3(r.x + r.w / 2.0, y, r.z + r.h / 2.0)
	var frame := Transform3D(Basis.IDENTITY if wide else Basis(Vector3.UP, PI / 2.0), mid)   # local x runs along the ridge
	var eave := 0.42
	var gab := 0.34
	var slope := Vector2(b / 2.0, up).normalized()
	var from := p.n.size()
	for s: float in [1.0, -1.0]:
		p.at = frame * Transform3D(Basis(Vector3.UP, 0.0 if s > 0 else PI), Vector3.ZERO)
		var x0 := -a / 2.0 - gab
		var x1 := a / 2.0 + gab
		var foot := Vector2(b / 2.0 + eave * slope.x, -eave * slope.y)      # out, up
		var lift := Vector2(slope.y, slope.x) * thick
		var rows := 5
		for i in rows:      # rows from the eaves to the ridge, a little darker towards the bottom
			var f0 := foot.lerp(Vector2(0, up), float(i) / rows) + lift
			var f1 := foot.lerp(Vector2(0, up), float(i + 1) / rows) + lift
			for j in 4:
				var u0 := lerpf(x0, x1, j / 4.0); var u1 := lerpf(x0, x1, (j + 1) / 4.0)
				p.quad(Vector3(u0, f0.y, f0.x), Vector3(u1, f0.y, f0.x), Vector3(u1, f1.y, f1.x), Vector3(u0, f1.y, f1.x), col.darkened(0.16 - 0.035 * i + o.rng.randf_range(-0.02, 0.03)), tex, false, true)
		p.quad(Vector3(x0, foot.y, foot.x), Vector3(x1, foot.y, foot.x), Vector3(x1, foot.y + lift.y, foot.x + lift.x), Vector3(x0, foot.y + lift.y, foot.x + lift.x), col.darkened(0.36), tex, false, true)
		p.quad(Vector3(x1, foot.y, foot.x), Vector3(x0, foot.y, foot.x), Vector3(x0, 0.0, b / 2.0), Vector3(x1, 0.0, b / 2.0), o.timber.darkened(0.45), GRAIN, true, true)
		for e: float in [-1.0, 1.0]:      # the boards that finish the slanting ends
			var xe := x1 if e > 0 else x0
			var top := Vector2(0, up) + lift
			var out := foot + lift
			var q0 := xe - (0.07 if e > 0 else 0.0); var q1 := xe + (0.0 if e > 0 else 0.07)
			var face := q1 + 0.012 if e > 0 else q0 - 0.012
			var pts := [Vector3(face, out.y - 0.20, out.x), Vector3(face, top.y - 0.22, 0.0), Vector3(face, top.y + 0.02, 0.0), Vector3(face, out.y + 0.02, out.x)]
			if e > 0: p.quad(pts[0], pts[1], pts[2], pts[3], o.timber.lightened(0.06), GRAIN, true, true)
			else: p.quad(pts[1], pts[0], pts[3], pts[2], o.timber.lightened(0.06), GRAIN, true, true)
	# Snow lies soft, and catches the light like the ground does.
	if kind == "snow": for i in range(from, p.n.size()): if absf(p.n[i].y) > 0.1: p.n[i] = Vector3(p.n[i].x * 0.4, 1.0, p.n[i].z * 0.4).normalized()
	p.at = frame
	var rt := up + thick * slope.x + 0.02
	p.at = frame * Transform3D(Basis(Vector3.RIGHT, PI / 4.0), Vector3(0, rt - 0.06, 0))
	var rw := 0.16 if kind == "thatch" else 0.10
	p.box(Vector3(-a / 2.0 - gab - 0.03, -rw, -rw), Vector3(a / 2.0 + gab + 0.03, rw, rw), col.darkened(0.22 if kind != "thatch" else 0.1), tex if kind == "thatch" else FLAT, "", true)
	# the two gable walls
	for e: float in [-1.0, 1.0]:
		p.at = frame * Transform3D(Basis(Vector3.UP, PI / 2.0 * e), Vector3(e * a / 2.0, 0, 0))
		var wall_c: Color = o.wall if o.stone and o.floors < 2 else o.plaster
		var wt: Array = ASHLAR if o.stone and o.floors < 2 else PLASTER
		p.quad(Vector3(-b / 2.0, 0, 0), Vector3(b / 2.0, 0, 0), Vector3(0, up, 0), Vector3(0, up, 0), wall_c.darkened(0.05), wt, false, true)
		if wt == PLASTER:
			p.box(Vector3(-b / 2.0, -0.02, 0), Vector3(b / 2.0, 0.12, 0.07), o.timber, GRAIN, "lrk", true)
			p.box(Vector3(-0.06, 0.1, 0), Vector3(0.06, up * 0.95, 0.05), o.timber, GRAIN, "lrbtk", true)
			p.beam(Vector2(-b * 0.36, 0.12), Vector2(-0.05, up * 0.66), 0.10, 0.0, 0.05, o.timber); p.beam(Vector2(b * 0.36, 0.12), Vector2(0.05, up * 0.66), 0.10, 0.0, 0.05, o.timber)
		if up > 1.6:
			var old := p.at
			p.at = p.at * Transform3D(Basis.IDENTITY.scaled(Vector3(0.8, 0.8, 1)), Vector3(0, up * 0.36 - 0.8, 0.035))
			_window(p, 0.0, 1.0, o, false, wt == ASHLAR)
			p.at = old
	var ch: float = k.get("chimney", 1.0 if o.rng.randf() < 0.75 else 0.0)
	if ch > 0.0:
		p.at = frame
		var cx: float = a * (0.27 if o.rng.randf() < 0.5 else -0.27)
		var cz := b * 0.16
		var base := up * (1.0 - cz / (b / 2.0)) - 0.35
		var half := 0.24 * maxf(1.0, ch * 0.9)
		var cc: Color = Color("#9a5a44") if not o.stone else o.wall
		var ct: Array = BRICK if not o.stone else RUBBLE
		p.box(Vector3(cx - half, base, cz - half), Vector3(cx + half, up + 0.75 * ch, cz + half), cc, ct, "b")
		p.box(Vector3(cx - half - 0.07, up + 0.70 * ch, cz - half - 0.07), Vector3(cx + half + 0.07, up + 0.70 * ch + 0.14, cz + half + 0.07), cc.lightened(0.12), FLAT, "")
		p.box(Vector3(cx - 0.11, up + 0.70 * ch + 0.14, cz - 0.11), Vector3(cx + 0.11, up + 0.70 * ch + 0.38, cz + 0.11), Color("#b5673f"), FLAT, "b")

## Where the hanging sign goes: beside the first door, sticking out from the wall.
static func _sign_spot(r: Dictionary, k: Dictionary) -> Dictionary:
	if not k.has("sign") or r.get("doors", []).is_empty(): return {}
	var s: int = r.doors[0][2]
	var q := side(r, s)
	return {"icon": k.sign, "at": (q[0] as Transform3D) * Transform3D(Basis.IDENTITY, Vector3(_door_at(r, s)[0] + 1.28, 1.98, 0.12))}

static func sign_node(d: Dictionary) -> Node3D:
	var node := Node3D.new()
	node.transform = d.at
	var p := Pen.new()
	p.box(Vector3(-0.03, 0.30, 0.0), Vector3(0.03, 0.36, 0.86), Color("#3a3b3f"), METAL, "")
	p.box(Vector3(-0.02, 0.02, 0.0), Vector3(0.02, 0.32, 0.05), Color("#3a3b3f"), METAL, "")
	for z: float in [0.24, 0.72]: p.box(Vector3(-0.012, 0.18, z), Vector3(0.012, 0.31, z + 0.024), Color("#3a3b3f"), METAL, "")
	p.box(Vector3(-0.035, -0.42, 0.17), Vector3(0.035, 0.20, 0.79), Color("#8a6238"), PLANKS, "", true)
	p.box(Vector3(-0.045, -0.46, 0.13), Vector3(0.045, -0.40, 0.83), Color("#5b3d25"), GRAIN, "", true)
	p.box(Vector3(-0.045, 0.17, 0.13), Vector3(0.045, 0.23, 0.83), Color("#5b3d25"), GRAIN, "", true)
	var mi := MeshInstance3D.new()
	for i in p.c.size(): p.c[i] = Color(p.c[i].r * 1.35, p.c[i].g * 1.35, p.c[i].b * 1.35, p.c[i].a)
	mi.mesh = p.mesh()
	node.add_child(mi)
	for e: float in [-1.0, 1.0]:
		var sp := Sprite3D.new()
		sp.texture = DB.icon(d.icon)
		sp.pixel_size = 0.00725
		sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
		sp.position = Vector3(e * 0.042, -0.12, 0.48)
		sp.rotation.y = PI / 2.0 * e
		sp.visibility_range_end = 34.0
		node.add_child(sp)
	return node
