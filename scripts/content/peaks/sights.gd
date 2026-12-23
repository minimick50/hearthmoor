extends RefCounted
## Things to look at that are not part of the map: falling snow, smoke from the Chimney, and the cable of the rope lift with its cars.
const Map := preload("map.gd")
const T := MapData.T

static var _snow: CPUParticles3D
static var _smoke: CPUParticles3D
static var _cable: Cable

static func _none() -> bool: return DisplayServer.get_name() == "headless"
static func reset() -> void:
	_snow = null
	_smoke = null
	_cable = null

static func tick() -> void:
	if _none(): return
	var p: Player = Game.player
	var near := Rect2i(Map.AT - Vector2i(40, 40), Vector2i(Map.W + 80, Map.H + 80)).has_point(p.tile)
	_weather(Game.world.climate == "peak" and near)
	if not is_instance_valid(_cable) and near: _build()
	if is_instance_valid(_cable): _cable.visible = near
	if is_instance_valid(_smoke): _smoke.emitting = near and not Quest.stage("peaks_deposit") in [3, 4]

static func _weather(on: bool) -> void:
	if not is_instance_valid(_snow):
		if not on: return
		_snow = CPUParticles3D.new()
		_snow.amount = 150
		_snow.lifetime = 5.0
		_snow.preprocess = 4.0
		_snow.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		_snow.emission_box_extents = Vector3(15, 0.5, 15)
		_snow.direction = Vector3(0.35, -1, 0.1)
		_snow.spread = 14.0
		_snow.gravity = Vector3(0.1, -0.25, 0)
		_snow.initial_velocity_min = 1.3
		_snow.initial_velocity_max = 2.4
		_snow.mesh = _dot(0.075)
		_snow.material_override = _paint(Color(1, 1, 1, 0.9), true)
		_snow.scale_amount_min = 0.5
		_snow.scale_amount_max = 1.2
		Game.world.effects.add_child(_snow)
	var q := Game.player.tile
	var roofed: bool = Game.world.map.g(q.x, q.y) in MapData.FLOORS
	_snow.emitting = on
	_snow.visible = not roofed
	_snow.position = Game.player.position + Vector3(0, 9.0, 0)

static func _dot(size: float) -> QuadMesh:
	var q := QuadMesh.new()
	q.size = Vector2(size, size)
	return q

static func _paint(col: Color, round_ := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.render_priority = Models.OVER_INK
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.albedo_color = col
	if round_:
		var fade := Gradient.new()
		fade.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.9), Color(1, 1, 1, 0)])
		fade.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
		var dot := GradientTexture2D.new()
		dot.gradient = fade
		dot.width = 16; dot.height = 16
		dot.fill = GradientTexture2D.FILL_RADIAL
		dot.fill_from = Vector2(0.5, 0.5); dot.fill_to = Vector2(1.0, 0.5)
		m.albedo_texture = dot
	return m

static func ground(x: float, z: float, up := 0.0) -> Vector3: return Game.world.map.world_pos(Map.AT.x + x, Map.AT.y + z) + Vector3(0, up, 0)

static func _build() -> void:
	_cable = Cable.new()
	Game.world.effects.add_child(_cable)
	var way := line(0, Map.LIFTS.size() - 1)
	_cable.start(way, length(way), walk)
	_smoke = CPUParticles3D.new()
	_smoke.amount = 22
	_smoke.lifetime = 9.0
	_smoke.preprocess = 8.0
	_smoke.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_smoke.emission_sphere_radius = 0.7
	_smoke.direction = Vector3(0.45, 1, 0.1)
	_smoke.spread = 9.0
	_smoke.gravity = Vector3(0.12, 0.03, 0)
	_smoke.initial_velocity_min = 0.7
	_smoke.initial_velocity_max = 1.1
	var puff := SphereMesh.new()
	puff.radius = 0.75; puff.height = 1.2; puff.radial_segments = 8; puff.rings = 4
	_smoke.mesh = puff
	var m := _paint(Color("#c8ccd4", 0.42))
	m.billboard_mode = BaseMaterial3D.BILLBOARD_DISABLED
	_smoke.material_override = m
	var grow := Curve.new()
	grow.add_point(Vector2(0, 0.35)); grow.add_point(Vector2(0.7, 1.0)); grow.add_point(Vector2(1, 0.0))
	_smoke.scale_amount_curve = grow
	Game.world.effects.add_child(_smoke)
	_smoke.position = ground(42.5, 27.6, 17.0)

## Every point the cable goes through between two stations, in the 3D world. Cars hang two metres under it.
static func line(a: int, b: int) -> PackedVector3Array:
	var out := PackedVector3Array()
	var i := a
	while true:
		var l: Array = Map.LIFTS[i]
		out.append(ground(l[2] + 1.5, l[3] + 1.0, 3.25))
		if i == b: return out
		var n := i + signi(b - i)
		var posts: Array = Map.POSTS[mini(i, n)].duplicate()
		if n < i: posts.reverse()
		for q: Array in posts: out.append(ground(q[0], q[1], 4.55))
		i = n
	return out

static func walk(way: PackedVector3Array, k: float) -> Vector3:
	var total := 0.0
	for i in way.size() - 1: total += way[i].distance_to(way[i + 1])
	var left := total * clampf(k, 0.0, 1.0)
	for i in way.size() - 1:
		var d := way[i].distance_to(way[i + 1])
		if left <= d: return way[i].lerp(way[i + 1], left / maxf(d, 0.001))
		left -= d
	return way[-1]

static func length(way: PackedVector3Array) -> float:
	var total := 0.0
	for i in way.size() - 1: total += way[i].distance_to(way[i + 1])
	return total

## Takes the player along the cable in a car. They count as being at the far end from the start.
static func ride(a: int, b: int, to: Vector2i) -> void:
	var p: Player = Game.player
	p.teleport(to)
	if _none(): return
	var end := p.position
	var way := line(a, b)
	var secs := clampf(length(way) / 8.0, 3.0, 9.0)
	p.busy = int(secs / DB.TICK) + 1
	var car := MeshInstance3D.new()
	car.mesh = Models.prop("lift_car")
	Game.world.effects.add_child(car)
	var m: Node3D = Game.hud.main
	p.position = way[0] + Vector3(0, -1.85, 0)
	m.focus = p.position
	var tw := car.create_tween()
	tw.tween_method(func(k: float) -> void:
		var q := walk(way, smoothstep(0.0, 1.0, k))
		car.position = q
		car.rotation.z = sin(k * 22.0) * 0.03
		if p.tile == to and not p.dying: p.position = q + Vector3(0, -1.85, 0), 0.0, 1.0, secs)
	tw.tween_callback(func() -> void:
		car.queue_free()
		if p.tile == to: p.position = end)

class Cable extends Node3D:
	var cars: Array[MeshInstance3D] = []
	var way: PackedVector3Array
	var long := 1.0
	var t := 0.0
	var on_way := Callable()
	func start(w: PackedVector3Array, l: float, f: Callable) -> void:
		way = w
		long = l
		on_way = f
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("#2e2a2a")
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		for i in way.size() - 1:
			var mi := MeshInstance3D.new()
			var box := BoxMesh.new()
			box.size = Vector3(0.05, 0.05, way[i].distance_to(way[i + 1]))
			mi.mesh = box
			mi.material_override = mat
			add_child(mi)
			mi.look_at_from_position((way[i] + way[i + 1]) / 2.0, way[i + 1], Vector3.UP)
		for i in 3:
			var c := MeshInstance3D.new()
			c.mesh = Models.prop("lift_car")
			add_child(c)
			cars.append(c)
	func _process(d: float) -> void:
		if not visible: return
		var going := Quest.done("peaks_lift")
		if going: t += d * 1.6 / long
		for i in cars.size():
			var k := pingpong(t + i * 0.66 + 0.18, 1.0)
			cars[i].position = on_way.call(way, k)
			cars[i].rotation.z = sin(Time.get_ticks_msec() / 700.0 + i) * 0.03 if going else 0.0
