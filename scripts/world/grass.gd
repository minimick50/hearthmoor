class_name Grass
extends Node3D
## Real grass on every meadow, in the twenty steps or so around the player. It is worked out from the map as it is needed and never stored:
## the same tile always grows the same grass.

const T := MapData.T
const SIDE := 8
const REACH := 3
## How thick it grows, how tall, the colour of the tips and how much of that colour there is.
const KINDS := {
	T.GRASS: [7.5, 0.27, "#b4c05c", 0.45], T.DARKGRASS: [8.0, 0.31, "#93ac50", 0.45], T.JUNGLE: [8.0, 0.36, "#7fcc58", 0.45], T.DRYGRASS: [7.0, 0.36, "#f0dc90", 0.65], T.HEATH: [9.0, 0.29, "#b07cc0", 0.80],
	T.MOSS: [5.0, 0.15, "#9ab86a", 0.45], T.BOG: [5.0, 0.38, "#a8a45a", 0.55], T.DIRT: [0.7, 0.18, "#a89a58", 0.55]}
static var _blade: ArrayMesh

var world: World
var paint: ShaderMaterial
var _live: Dictionary = {}
var _wanted: Array[Vector2i] = []
var _centre := Vector2i(-999, -999)
var _thick := FastNoiseLite.new()

func setup(w: World) -> void:
	world = w
	_thick.seed = 21
	_thick.frequency = 0.09
	paint = ShaderMaterial.new()
	paint.shader = load("res://scripts/world/grass.gdshader")
	paint.set_shader_parameter("reach", REACH * SIDE - 3.0)
	var lie := w.ground.lie()
	for m: ShaderMaterial in [paint, Models.shaded("tuft")]:
		m.set_shader_parameter("land", lie)
		m.set_shader_parameter("land_size", Vector2(lie.get_size()))

## Five blades of different heights, leaning apart. One unit tall.
static func blade() -> ArrayMesh:
	if _blade: return _blade
	var v := PackedVector3Array(); var n := PackedVector3Array(); var c := PackedColorArray()
	for q: Array in [[0.0, 0.0, 0.0, 1.0, 0.10], [0.16, 0.05, 1.4, 0.74, 0.28], [-0.13, 0.11, 2.7, 0.86, -0.22], [0.02, -0.15, 4.0, 0.62, 0.20], [-0.08, -0.06, 5.2, 0.92, 0.14]]:
		var side := Vector3(cos(q[2]), 0, sin(q[2])) * 0.046
		var at := Vector3(q[0], 0, q[1])
		for p: Vector3 in [at - side, at + side, at + Vector3(q[4] * cos(q[2] + 1.0), q[3], q[4] * sin(q[2] + 1.0))]: v.append(p); n.append(Vector3.UP); c.append(Color.WHITE)
	var a := []; a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = n; a[Mesh.ARRAY_COLOR] = c
	_blade = ArrayMesh.new()
	_blade.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return _blade

func _process(_d: float) -> void:
	var p: Player = world.player
	var on: bool = Settings.read("grass") and not world.in_depths
	visible = on
	if not on: return
	paint.set_shader_parameter("at", p.position)
	paint.set_shader_parameter("wind", 1.0 + (2.2 if Weather.shown == "storm" else (0.8 if Weather.shown in ["rain", "dust"] else 0.0)) * Weather.much)
	var c := Vector2i(floori(p.position.x / SIDE), floori(p.position.z / SIDE))
	if c != _centre:
		_centre = c
		_wanted.clear()
		for j in range(-REACH, REACH + 1): for i in range(-REACH, REACH + 1): _wanted.append(c + Vector2i(i, j))
		_wanted.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return (a - c).length_squared() < (b - c).length_squared())
		for k: Vector2i in _live.keys():
			if not k in _wanted:
				if _live[k] != null: _live[k].queue_free()
				_live.erase(k)
	var began := Time.get_ticks_usec()
	for k: Vector2i in _wanted:
		if _live.has(k): continue
		_live[k] = _grow(k)
		if Time.get_ticks_usec() - began > 2500: return

## Beds in a garden are wider than the tile they stand on.
func _bed(x: int, z: int) -> bool:
	for j in range(-1, 2): for i in range(-1, 2):
		var o := world.object_at(Vector2i(x + i, z + j))
		if o != null and o.id == "patch": return true
	return false

func _grow(k: Vector2i) -> MultiMeshInstance3D:
	var m := world.map
	var buf := PackedFloat32Array()
	var r := RandomNumberGenerator.new()
	var n := 0
	for z in range(k.y * SIDE, k.y * SIDE + SIDE):
		if z < 0 or z >= MapData.SURFACE_H: continue
		for x in range(k.x * SIDE, k.x * SIDE + SIDE):
			if x < 0 or x >= MapData.W: continue
			var i := m.idx(x, z)
			var t := m.ground[i]
			if not KINDS.has(t) or m.blocked[i] or world.ground.indoors[i] or world.object_tiles.has(Vector2i(x, z)) or _bed(x, z): continue
			var q: Array = KINDS[t]
			r.seed = x * 7919 + z * 104729
			var lush := clampf(_thick.get_noise_2d(x, z) * 1.6 + 0.62, 0.12, 1.25)
			var base := world.ground._paint(x, z, t)
			var tip := Color(q[2])
			for b in int(float(q[0]) * lush + r.randf()):
				var fx := x + r.randf()
				var fz := z + r.randf()
				var high := float(q[1]) * (0.65 + 0.6 * lush) * r.randf_range(0.65, 1.2)
				var wide := 0.62 + high * 1.3
				var a := r.randf() * TAU
				var co := cos(a) * wide
				var si := sin(a) * wide
				var y := m.height(fx, fz) - 0.01
				var shade := r.randf_range(0.90, 1.08)
				buf.append_array([co, 0.0, si, fx, 0.0, high, 0.0, y, -si, 0.0, co, fz, base.r * shade, base.g * shade, base.b * shade, 1.0, tip.r, tip.g, tip.b, float(q[3]) * r.randf_range(0.5, 1.3)])
				n += 1
	if n == 0: return null
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = blade()
	mm.instance_count = n
	mm.buffer = buf
	var out := MultiMeshInstance3D.new()
	out.multimesh = mm
	out.material_override = paint
	out.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(out)
	return out
