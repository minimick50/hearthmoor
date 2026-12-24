class_name Life
extends Node3D
## The small things out of doors that nobody asked for: puddles where it has rained, footprints in snow and sand, butterflies by day, fireflies after
## dark, and sparrows that get out of your way. And what people do about the weather: something over their heads, a scarf, a lantern.
## It is only to look at. None of it is there under the ground, and the plainer picture leaves out all of it but the people.

const T := MapData.T
const SOFT := [T.SNOW, T.SAND, T.DESERT, T.MUD, T.ASH, T.SCORCHED]
const HOLDS_WATER := [T.COBBLE, T.DIRT, T.PATH, T.MUD, T.CLAY]
const MEADOW := [T.GRASS, T.DARKGRASS, T.HEATH, T.MOSS, T.DRYGRASS, T.JUNGLE]
## How far from the middle of the picture anything is.
const FAR := 13

static var wet := 0.0
var _sets: Dictionary = {}
var _at := Vector2i(-999, -999)
var _clock := 0.0
var _step := 0
var _last := Vector2.ZERO
var _foot := 1.0
var _birds: Array = []
var _warm := 4

func _ready() -> void:
	one = self
	if DisplayServer.get_name() == "headless": return
	for q: Array in [["puddle", 0, 34, Vector2(1.0, 1.0), 2], ["print", 1, 44, Vector2(0.17, 0.34), 2], ["butterfly", 2, 11, Vector2(0.25, 0.22), 6], ["firefly", 3, 26, Vector2(0.34, 0.34), 6]]:
		var m := MultiMesh.new()
		m.transform_format = MultiMesh.TRANSFORM_3D
		m.use_custom_data = true
		var pm := PlaneMesh.new()
		pm.size = q[3]
		if q[1] == 2: pm.subdivide_width = 1
		m.mesh = pm
		m.instance_count = q[2]
		for i in q[2]: m.set_instance_transform(i, Transform3D(Basis(), Vector3(0, -500, 0))); m.set_instance_custom_data(i, Color(randf(), randf(), randf(), 0))
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = m
		mi.custom_aabb = AABB(Vector3(-9999, -999, -9999), Vector3(19998, 1998, 19998))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://scripts/world/life.gdshader")
		mat.set_shader_parameter("kind", q[1])
		mat.render_priority = Models.OVER_INK + int(q[4])
		mi.material_override = mat
		add_child(mi)
		_sets[q[0]] = mi
	for i in 5:
		var b := MeshInstance3D.new()
		b.mesh = Models.prop("life_bird")
		b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		b.visible = false
		add_child(b)
		_birds.append({"n": b, "does": "away", "t": randf_range(1.0, 9.0), "go": Vector3.ZERO, "from": Vector3.ZERO})

static func outdoors(t: Vector2i) -> bool:
	return t.y < MapData.SURFACE_H and Game.world.map.inside(t.x, t.y) and not Game.world.map.g(t.x, t.y) in MapData.FLOORS

func _process(delta: float) -> void:
	var w: World = Game.world
	# It takes a while to get wet, and longer to dry.
	var rains: bool = Weather.shown in ["rain", "storm"] and Weather.much > 0.2 and Weather.now() != ""
	wet = clampf(wet + delta * (Weather.much / 25.0 if rains else -1.0 / 150.0), 0.0, 1.0)
	if _sets.is_empty(): return
	var on: bool = not w.in_depths and not Settings.read("quick", false) and Game.player != null
	# Everything is drawn a few times at the very start, out of sight, so that nothing has to be got ready later.
	if _warm > 0: _warm -= 1; return
	visible = on
	if not on: return
	# It goes round, because what each footprint remembers is only good to about three figures.
	_clock = fposmod(_clock + delta, 512.0)
	var f: Vector3 = Game.hud.main.focus
	var here := Vector2i(int(f.x), int(f.z))
	if maxi(absi(here.x - _at.x), absi(here.y - _at.y)) > 2: _at = here; _puddles(here)
	var dark := Hours.dark()
	var env: Environment = w.env
	var lit: Color = Color(1, 1, 1).lerp(Color("#6a64a8"), dark * 0.8)
	_tell("puddle", wet, wet > 0.02)
	var pm: ShaderMaterial = _sets.puddle.material_override
	pm.set_shader_parameter("sky", env.background_color if env.background_mode == Environment.BG_COLOR else env.fog_light_color)
	pm.set_shader_parameter("falling", Weather.much if rains else 0.0)
	var fair: bool = Weather.shown in ["fair", "haze"] or Weather.much < 0.2
	var mild: bool = Weather.land() == "wet"
	_tell("butterfly", 1.0 - smoothstep(0.25, 0.5, dark) if fair and mild else 0.0, dark < 0.5 and fair and mild)
	_sets.butterfly.material_override.set_shader_parameter("light", lit)
	_tell("firefly", smoothstep(0.6, 0.9, dark) if fair and mild else 0.0, dark > 0.6 and fair and mild)
	for k: String in ["butterfly", "firefly"]: if _sets[k].visible: for i in 4: _stray(k, f)
	_prints(lit)
	for b: Dictionary in _birds: _bird(b, delta, f, fair and dark < 0.6)

func _tell(k: String, much: float, on: bool) -> void:
	_sets[k].visible = on
	if on: _sets[k].material_override.set_shader_parameter("much", much)

## Puddles are always in the same places, where the road dips and always has.
func _puddles(c: Vector2i) -> void:
	var m: MapData = Game.world.map
	var mm: MultiMesh = _sets.puddle.multimesh
	var n := 0
	for z in range(c.y - FAR, c.y + FAR): for x in range(c.x - FAR - 3, c.x + FAR + 3):
		if n >= mm.instance_count: break
		if absi(hash(x * 7919 + z * 104729)) % 9 != 0 or not m.inside(x, z) or not m.g(x, z) in HOLDS_WATER or m.blocked[m.idx(x, z)]: continue
		var h := m.world_pos(x + 0.5, z + 0.5).y
		var flat := true
		for q: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]: if absf(m.world_pos(x + q.x, z + q.y).y - h) > 0.05: flat = false
		if not flat: continue
		var r := absf(float(hash(x * 31 + z * 17) % 1000)) / 1000.0
		mm.set_instance_transform(n, Transform3D(Basis(Vector3.UP, r * TAU).scaled(Vector3(0.9 + r * 0.9, 1.0, 0.6 + r * 0.5)), Vector3(x + 0.5, h + 0.045, z + 0.5)))
		mm.set_instance_custom_data(n, Color(r, 0, 0, 0))
		n += 1
	for i in range(n, mm.instance_count): mm.set_instance_transform(i, Transform3D(Basis(), Vector3(0, -500, 0)))

## Moves one that has been left behind to somewhere closer. A few a frame are enough.
func _stray(k: String, f: Vector3) -> void:
	var mm: MultiMesh = _sets[k].multimesh
	_step = (_step + 1) % 1000
	var i := _step % mm.instance_count
	var at := mm.get_instance_transform(i).origin
	if absf(at.x - f.x) < FAR + 2 and absf(at.z - f.z) < FAR + 2: return
	var x := f.x + randf_range(-FAR, FAR)
	var z := f.z + randf_range(-FAR, FAR - 4)
	if not Game.world.map.inside(int(x), int(z)) or not Game.world.map.g(int(x), int(z)) in MEADOW: return
	mm.set_instance_transform(i, Transform3D(Basis(), Game.world.map.world_pos(x, z)))

var _next := 0
func _prints(lit: Color) -> void:
	var mi: MultiMeshInstance3D = _sets["print"]
	var mat: ShaderMaterial = mi.material_override
	mat.set_shader_parameter("now", _clock)
	mat.set_shader_parameter("light", lit)
	var p: Player = Game.player
	var at := Vector2(p.position.x, p.position.z)
	var d := at - _last
	if d.length() > 3.0: _last = at; return
	if d.length() < 0.52: return
	_last = at
	if Game.aboard or not Game.world.map.g(int(at.x), int(at.y)) in SOFT: return
	_foot = -_foot
	var g: int = Game.world.map.g(int(at.x), int(at.y))
	var side := Vector2(-d.y, d.x).normalized() * 0.085 * _foot
	var m: MapData = Game.world.map
	var spot := m.world_pos(at.x + side.x, at.y + side.y)
	# It lies along the ground, whichever way that slopes.
	var up := (m.world_pos(spot.x, spot.z - 0.3) - m.world_pos(spot.x, spot.z + 0.3)).cross(m.world_pos(spot.x - 0.3, spot.z) - m.world_pos(spot.x + 0.3, spot.z)).normalized()
	if up.y < 0.0: up = -up
	var back := Vector3(-d.x, 0, -d.y).normalized()
	var right := up.cross(back).normalized()
	mi.multimesh.set_instance_transform(_next, Transform3D(Basis(right, up, right.cross(up)), spot + up * 0.045))
	mi.multimesh.set_instance_custom_data(_next, Color(_clock, _foot, {T.SNOW: 1.0, T.SAND: 0.8, T.DESERT: 0.8}.get(g, 0.45), 0))
	_next = (_next + 1) % mi.multimesh.instance_count
	mi.visible = true

# ---------------------------------------------------------------- sparrows
func _bird(b: Dictionary, delta: float, f: Vector3, out: bool) -> void:
	var n: MeshInstance3D = b.n
	b.t -= delta
	match b.does:
		"away":
			if b.t > 0.0 or not out: return
			b.t = 1.0
			var x := f.x + randf_range(-9.0, 9.0); var z := f.z + randf_range(-9.0, 6.0)
			var t := Vector2i(int(x), int(z))
			if not Game.world.map.inside(t.x, t.y) or Game.world.is_blocked(t) or not Game.world.map.g(t.x, t.y) in HOLDS_WATER + MEADOW or _close(Vector3(x, 0, z), 4.0): return
			b.go = Game.world.map.world_pos(x, z) + Vector3(0, 0.064, 0)
			b.from = b.go + _off(Vector3(randf_range(-1.0, 1.0), 0, randf_range(-1.0, 1.0)))
			b.does = "down"; b.t = 1.6
			n.visible = true
		"down", "up":
			var k := clampf(1.0 - b.t / 1.6, 0.0, 1.0)
			var ease_ := 1.0 - (1.0 - k) * (1.0 - k) if b.does == "down" else k * k
			n.position = (b.from as Vector3).lerp(b.go, ease_)
			var d: Vector3 = b.go - b.from
			n.rotation = Vector3(0, atan2(d.x, d.z), 0)
			n.mesh = Models.prop("life_bird_up" if fmod(_clock * 9.0, 1.0) < 0.5 else "life_bird_down")
			if b.t <= 0.0:
				if b.does == "down": b.does = "sits"; b.t = randf_range(0.5, 1.6); n.mesh = Models.prop("life_bird")
				else: b.does = "away"; b.t = randf_range(5.0, 16.0); n.visible = false
		"sits":
			# A peck, a look round, and a hop.
			n.rotation.x = maxf(0.0, sin(_clock * 11.0 + n.position.x * 9.0)) * 0.9 if fmod(_clock + n.position.z, 2.2) < 0.55 else 0.0
			if _close(n.position, 2.4) or not out or n.position.distance_to(f) > 19.0:
				b.does = "up"; b.t = 1.6; b.from = n.position
				var off := n.position - Game.player.position
				b.go = n.position + _off(Vector3(off.x, 0, off.z).rotated(Vector3.UP, randf_range(-0.6, 0.6)))
				return
			if b.t <= 0.0:
				b.t = randf_range(0.7, 2.6)
				n.rotation.y += randf_range(-1.4, 1.4)
				var to := n.position + n.basis.z * 0.22
				if randf() < 0.6 and not Game.world.is_blocked(Vector2i(int(to.x), int(to.z))): n.position = Vector3(to.x, Game.world.map.world_pos(to.x, to.z).y + 0.064, to.z)

## Up and away, and never into the lens.
func _off(d: Vector3) -> Vector3:
	var ahead: Vector3 = -Game.hud.main.cam.global_basis.z
	ahead = Vector3(ahead.x, 0, ahead.z).normalized()
	d = d.normalized()
	if d.dot(ahead) < 0.3: d = (d + ahead * (0.5 - d.dot(ahead))).normalized()
	return d * 9.0 + Vector3(0, 5.0, 0)

func _close(at: Vector3, r: float) -> bool:
	var p := Game.player.position
	if Vector2(p.x - at.x, p.z - at.z).length() < r: return true
	return Game.world.friends.any(func(o: Friend) -> bool: return Vector2(o.position.x - at.x, o.position.z - at.z).length() < r)

# ---------------------------------------------------------------- people
static var one: Life
var _glow: ArrayMesh
var _shine: StandardMaterial3D
## The light round a lantern, which is a picture of light and not a real one: a real one for everybody in the square would be a lot to ask.
static func halo() -> MeshInstance3D: return one._halo()
func _halo() -> MeshInstance3D:
	if _glow == null:
		var warm := Color("#ffb45a")
		var l: Array = []
		for ring: Array in [[0.0, 0.16, 0.85, 0.34], [0.16, 0.55, 0.34, 0.0]]:
			for i in 16:
				var a := Vector3(cos(i * TAU / 16.0), sin(i * TAU / 16.0), 0); var b := Vector3(cos((i + 1) * TAU / 16.0), sin((i + 1) * TAU / 16.0), 0)
				var c := Color(warm, ring[2]); var d := Color(warm, ring[3])
				l.append([a * ring[0], a * ring[1], b * ring[1], c, d, d])
				if ring[0] > 0.0: l.append([a * ring[0], b * ring[1], b * ring[0], c, d, c])
		var made := Fx.tris(l)
		_glow = made.mesh
		_shine = made.material_override
		_shine.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		made.free()
	var m := MeshInstance3D.new()
	m.mesh = _glow
	m.material_override = _shine
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m

const OVER := ["life_brolly_0", "life_brolly_1", "life_brolly_2", "life_leaf", "life_brolly_1", "life_tray", "life_brolly_2", "life_brolly_0", ""]
const LINES := {"brolly": ["Typical.", "It's only a shower. It's been only a shower since Tuesday.", "I'd have brought the other one.", "Lovely weather for the bog."], "life_leaf": ["It's rhubarb. It was free.", "Nobody else has got one."], "life_tray": ["It works. Mostly.", "I'm not getting my hair wet for anybody."], "": ["I like it. It's FREE."], "life_lantern": ["Dark, isn't it?", "Mind the step. There isn't one, but mind it.", "Evening."]}

## What somebody would like to be holding just now. seat is any number of their own.
static func wants(t: Vector2i, seat: int) -> String:
	if not outdoors(t): return ""
	var k := Weather.now()
	if k in ["rain", "storm"] and Weather.much > 0.3: return OVER[seat % OVER.size()]
	return "life_lantern" if Hours.dark() > 0.72 and seat % 3 != 0 else ""
static func says(what: String) -> String: return LINES["brolly" if what.begins_with("life_brolly") else what].pick_random()
