extends RefCounted
## Steam: a few emitters that move to the vents nearest to the player, and jets for the geyser steps.
const Map := preload("map.gd")
const POOL := 9
static var _puffs: Array[CPUParticles3D] = []
static var _jets: Array[CPUParticles3D] = []
static var _paint: StandardMaterial3D

static func clear() -> void:
	_puffs.clear()
	_jets.clear()

static func _material() -> StandardMaterial3D:
	if _paint == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
		g.colors = PackedColorArray([Color(1, 1, 1, 0.85), Color(1, 1, 1, 0.42), Color(1, 1, 1, 0.0)])
		var t := GradientTexture2D.new()
		t.gradient = g
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(1.0, 0.5)
		t.width = 64
		t.height = 64
		_paint = StandardMaterial3D.new()
		_paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_paint.render_priority = Models.OVER_INK
		_paint.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		_paint.vertex_color_use_as_albedo = true
		_paint.albedo_texture = t
		_paint.disable_receive_shadows = true
	return _paint

static func _emitter(n: int) -> CPUParticles3D:
	var e := CPUParticles3D.new()
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	q.material = _material()
	e.mesh = q
	e.amount = n
	e.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	e.direction = Vector3.UP
	e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var grow := Curve.new()
	grow.max_value = 1.0
	grow.add_point(Vector2(0, 0.35))
	grow.add_point(Vector2(1, 1.0))
	e.scale_amount_curve = grow
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.2, 1.0])
	fade.colors = PackedColorArray([Color(0.96, 0.98, 0.98, 0.0), Color(0.95, 0.97, 0.98, 0.62), Color(0.9, 0.93, 0.95, 0.0)])
	e.color_ramp = fade
	e.emitting = false
	Game.world.effects.add_child(e)
	return e

## The vents that are working now, as [place in the world, how much].
static func sources() -> Array:
	var out: Array = []
	for s: Array in Map.STEAM: out.append([Vector3(Map.AT.x + s[0], s[2], Map.AT.y + s[1]), s[3]])
	if Quest.stage("pressure") < 3:
		for z in 3: out.append([Vector3(Map.AT.x + 1.7, 0.2, Map.AT.y + 51.5 + z), 2.0 + 0.4 * z])
		if Quest.stage("pressure") < 2: out.append([Vector3(Map.SPLIT.x + 0.5, 0.6, Map.SPLIT.y + 0.5), 1.9])
	return out

## Hot water is milky: a thin sheet over the lake in the geyser field and over the Scald.
static func _milk() -> void:
	var m: MapData = Game.world.map
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mi := MeshInstance3D.new()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.name = "milk"
	Game.world.surface.add_child(mi)
	var wet := func(x: int, z: int) -> bool: return m.g(Map.AT.x + x, Map.AT.y + z) in [MapData.T.WATER, MapData.T.DOCK]
	# Two rows of tiles at a time, when there's a moment.
	for r: Array in [[72, 60, 36, 28, 0.62], [-4, 8, 14, 88, 0.42]]: for top in range(r[1], r[1] + r[3], 2): Game.world.soon(mi, func() -> void:
		for z in range(top, mini(top + 2, r[1] + r[3])): for x in range(r[0], r[0] + r[2]):
			if not wet.call(x, z): continue
			for c: Array in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				var n := 0
				for k: Array in [[0, 0], [-1, 0], [0, -1], [-1, -1]]: if wet.call(x + c[0] + k[0], z + c[1] + k[1]): n += 1
				var ends := clampf(minf(z + c[1] - r[1], r[1] + r[3] - z - c[1]) / 8.0, 0.0, 1.0) * clampf((r[0] + r[2] - x - c[0]) / 6.0, 0.0, 1.0) if r[0] < 0 else 1.0
				st.set_color(Color(Color("#8fdccb"), float(r[4]) * ends * (0.55 + 0.45 * n / 4.0)))
				st.add_vertex(Vector3(Map.AT.x + x + c[0], -0.29, Map.AT.y + z + c[1])))
	Game.world.soon(mi, func() -> void:
		mi.mesh = st.commit()
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.render_priority = Models.OVER_INK
		mat.vertex_color_use_as_albedo = true
		mi.material_override = mat)

static func tick() -> void:
	if DisplayServer.get_name() == "headless": return
	var p := Game.player.position
	var near := Game.player.tile.y < MapData.SURFACE_H and Rect2(Map.AT.x - 45, Map.AT.y - 40, 200, 190).has_point(Vector2(p.x, p.z))
	if not near and (_puffs.is_empty() or not is_instance_valid(_puffs[0]) or not _puffs[0].visible): return
	if _puffs.is_empty() or not is_instance_valid(_puffs[0]):
		clear()
		_milk()
		for i in POOL: _puffs.append(_emitter(16))
		for i in Map.STEPS.size() - 1:
			var j := _emitter(22)
			j.one_shot = true
			j.explosiveness = 0.55
			j.lifetime = 1.5
			j.emission_sphere_radius = 0.12
			j.spread = 7.0
			j.initial_velocity_min = 3.4
			j.initial_velocity_max = 5.4
			j.gravity = Vector3(0, -2.6, 0)
			j.scale_amount_min = 0.7
			j.scale_amount_max = 1.3
			j.position = Vector3(Map.AT.x + Map.vent(i).x + 0.5, 0.2, Map.AT.y + Map.vent(i).y + 0.5)
			_jets.append(j)
	for e in _puffs: e.visible = near
	if not near: return
	var list: Array = []
	for s: Array in sources():
		var d: float = Vector2(s[0].x - p.x, s[0].z - p.z).length() / (2.4 if s[1] >= 3.0 else 1.0)
		if d < 34.0: list.append([d, s])
	list.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	list = list.slice(0, POOL).map(func(a: Array) -> Array: return a[1])
	# An emitter that is already at its vent stays there, so that nothing jumps about.
	var free: Array = []
	for e in _puffs:
		var k := -1
		for i in list.size(): if e.has_meta("at") and e.get_meta("at") == list[i][0]: k = i
		if k >= 0: list.remove_at(k)
		else: free.append(e)
	for e: CPUParticles3D in free:
		e.emitting = false
		if e.has_meta("at"): e.remove_meta("at")
		if list.is_empty(): continue
		var s: Array = list.pop_front()
		var big: float = s[1]
		var low: float = Game.world.map.height(s[0].x, s[0].z)
		e.set_meta("at", s[0])
		e.position = s[0] + Vector3(0, maxf(low, -0.2), 0)
		e.lifetime = 2.6 + big * 1.1
		e.preprocess = e.lifetime
		e.emission_sphere_radius = 0.1 + big * 0.16
		e.spread = 14.0
		e.initial_velocity_min = 0.5 + big * 0.22
		e.initial_velocity_max = 0.9 + big * 0.4
		e.gravity = Vector3(0.16 * big, 0.05, -0.06 * big)
		e.scale_amount_min = 0.7 + big * 0.55
		e.scale_amount_max = 1.2 + big * 0.95
		e.restart()
		e.emitting = true

static func jet(i: int) -> void:
	if i < _jets.size() and is_instance_valid(_jets[i]): _jets[i].restart(); _jets[i].emitting = true
