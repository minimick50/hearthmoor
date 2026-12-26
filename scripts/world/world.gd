class_name World
extends Node3D
## Shows the part of the map around the player, runs the 0.6 second game tick, and finds paths.
## The map is drawn in chunks of 16 by 16 tiles. Only the chunks close to the player exist at any time.

## Light, sky and mist for each kind of place: sky top, mist, where the mist starts and ends, shade, strength of shade, sun, strength of sun.
static var CLIMATES := {
	"night": ["#0d1226", "#141a30", 14.0, 40.0, "#5a6aa8", 0.60, "#8ea4e0", 0.30],
	"mild": ["#5f93bf", "#b7cbd2", 36.0, 62.0, "#bccadb", 0.66, "#fff0d2", 0.92], "wood": ["#6f9aa8", "#a9c0ac", 28.0, 58.0, "#b6c8ba", 0.66, "#fff0c4", 0.84], "ash": ["#77767c", "#a8a099", 20.0, 48.0, "#bdb6b4", 0.62, "#f4e2cc", 0.70],
	"snow": ["#8fb0cc", "#dbe6ec", 22.0, 52.0, "#c6d6ea", 0.74, "#fff6ea", 0.80], "cinder": ["#5a3a34", "#a5745a", 20.0, 48.0, "#c4a498", 0.60, "#ffd2a4", 0.80], "sea": ["#4f8abc", "#b4ccd6", 34.0, 62.0, "#bccadb", 0.70, "#fff2d8", 0.92],
	"cave": ["#0a0712", "#0a0712", 13.0, 34.0, "#a096c4", 0.76, "#c4b4e4", 0.42], "fen": ["#6f7f78", "#93a08c", 22.0, 56.0, "#a8b4a4", 0.66, "#e8ecc8", 0.62], "desert": ["#6fa4c8", "#e2d0a4", 30.0, 62.0, "#d8ccb8", 0.66, "#fff0c8", 1.0], "dusk": ["#3a3a5c", "#8a6a78", 18.0, 46.0, "#9a90b4", 0.62, "#ffb890", 0.66], "steam": ["#6f8a9a", "#c4ccc8", 22.0, 50.0, "#bcc4cc", 0.68, "#fff0d8", 0.80]}
## Chunks drawn in each direction around the player's own.
const VIEW := 4
## Smaller when the player has turned off "See further".
var view := VIEW

var map: MapData
var paths := Paths.new()
var sea := Paths.new()
var boat: Boat
var objects: Array[WorldObject] = []
## The ones that came with the map, by their number.
var marked: Array[WorldObject] = []
var npcs: Array[Npc] = []
## The other real people in the room, if there is one.
var friends: Array[Friend] = []
var ground_items: Array[GroundItem] = []
var player: Player
var object_tiles: Dictionary = {}
var timers: Array = []
var effects: Node3D
var env: Environment
var sun: DirectionalLight3D
var in_depths := false
var surface := Node3D.new()
var depths := Node3D.new()
var area: Dictionary = {}
var climate := ""
## How dark it is outside, from 0 to 1.
var dark := 0.0
## How far the picture is split between firelight and heather. main.gd passes it to the ink.
var split := 0.3
var sea_paint: ShaderMaterial
## A climate that a quest puts in place of the usual one, for as long as it is set.
var mood := ""
## A tune that somebody is playing here, in place of the usual one.
var tune := ""
func strike_up(what: String, on: bool) -> void:
	if on: tune = what
	elif tune == what: tune = ""

var _live: Dictionary = {}
var _wanted: Array[int] = []
## Parts of chunks still to be drawn: [chunk node, function]. They are spread over several frames so walking stays smooth.
var _todo: Array = []
var _centre := -1
var _by_chunk: Dictionary = {}
var _buildings: Dictionary = {}
var _ticking: Dictionary = {}
var _sea_level := -1
var sky: ShaderMaterial
var _light_now: Array = []
var ground: Ground
var blobs: MultiMeshInstance3D

func build() -> void:
	Game.world = self
	map = MapData.load_or_build()
	paths.setup(MapData.W, map.steps, map.area_ids)
	effects = Node3D.new()
	add_child(effects)
	add_child(Life.new())
	add_child(surface)
	add_child(depths)
	_lighting()
	ground = Ground.new(map)
	_water()
	_pools()
	_lamps()
	for i in map.roofs.size():
		var r: Dictionary = map.roofs[i]
		var key := map.chunk_of(Vector2i(r.x + r.w / 2, r.z + r.h / 2))
		if not _buildings.has(key): _buildings[key] = []
		_buildings[key].append(i)
	# Everything that the map puts there has a number, which is the same for everybody who has this world.
	for d in map.objects: var o := _add_object(d); o.mark = marked.size(); marked.append(o)
	var count := 0
	for n in map.npcs: var c := _add_npc(n.id, Vector2i(n.x, n.z), n.wander); c.mark = count; count += 1
	player = Player.new()
	Game.player = player
	add_child(player)
	player.setup()
	if Game.saved_layout != map.layout(): Game.caves_moved()
	player.place(Game.saved_tile if not is_blocked(Game.saved_tile) else Vector2i(63, 65))
	if DisplayServer.get_name() != "headless":
		var grass := Grass.new()
		surface.add_child(grass)
		grass.setup(self)
	boat = Boat.new()
	surface.add_child(boat)
	surface.add_child(boat.marker)
	boat.setup()
	House.refresh()
	Game.quests_changed.connect(refresh_conditions)
	refresh_conditions()
	region_check(true)
	finish_drawing()
	_wake()

# ---------------------------------------------------------------- light, fog and water
func _lighting() -> void:
	env = Environment.new()
	sky = ShaderMaterial.new()
	sky.shader = load("res://scripts/world/sky.gdshader")
	var sk := Sky.new()
	sk.sky_material = sky
	# Nothing is lit by it or shines with it, so the copy that the engine keeps for that can be as small as it goes.
	sk.radiance_size = Sky.RADIANCE_SIZE_32
	env.sky = sk
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_density = 1.0
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -38, 0)
	add_child(sun)
	set_climate("mild", true)

func set_climate(id: String, at_once := false) -> void:
	if not CLIMATES.has(id): return
	climate = id
	if at_once: _light_now.clear(); _light(1.0)

## Moves the light towards the climate the player is in.
func _light(delta: float) -> void:
	var m: Array = CLIMATES[climate]
	var want: Array = [Color(m[0]), Color(m[1]), m[2], m[3], Color(m[4]), m[5], Color(m[6]), m[7]]
	# The hour is laid over the colours of the place. Caves, and places with a mood of their own, do not notice it.
	dark = 1.0 if climate == "night" else (0.6 if climate == "dusk" else 0.0)
	var lean := -52.0
	split = 0.35 if in_depths or climate == "cave" else 0.7
	if not climate in ["cave", "night", "dusk", "cinder"] and not in_depths:
		var h := Hours.light()
		var k: float = h[6]
		want = [want[0].lerp(h[0], k), want[1].lerp(h[1], k), want[2] * lerpf(1.0, 0.8, h[7]), want[3], want[4].lerp(h[2], k), want[5] * h[3], want[6].lerp(h[4], k), want[7] * h[5]]
		dark = h[7]
		lean = h[8]
		split = h[9]
		Weather.tint(want)
	if absf(sun.rotation_degrees.x - lean) > 0.2: sun.rotation_degrees.x = lean
	_paint_sky(delta)
	_mist()
	if _light_now == want: return
	if _light_now.is_empty(): _light_now = want
	else:
		var close := true
		for i in want.size():
			_light_now[i] = lerp(_light_now[i], want[i], minf(1.0, delta * 1.2))
			if want[i] is float and absf(_light_now[i] - want[i]) > 0.01: close = false
			if want[i] is Color and absf(_light_now[i].r - want[i].r) + absf(_light_now[i].b - want[i].b) > 0.02: close = false
		if close: _light_now = want
	sky.set_shader_parameter("top", Vector3(_light_now[0].r, _light_now[0].g, _light_now[0].b))
	sky.set_shader_parameter("low", Vector3(_light_now[1].r, _light_now[1].g, _light_now[1].b))
	# What does not get its light from the lamps has to be told: the sea, and the windows of the houses.
	var tone: Color = _light_now[4] * _light_now[5] + _light_now[6] * (_light_now[7] * 0.5)
	if sea_paint:
		sea_paint.set_shader_parameter("tone", Vector3(tone.r, tone.g, tone.b) / 1.06)
		Models.shaded("falls").set_shader_parameter("tone", Vector3(tone.r, tone.g, tone.b) / 1.06)
	Models.windows(dark)
	env.fog_light_color = _light_now[1]
	_mist()
	env.ambient_light_color = _light_now[4]; env.ambient_light_energy = _light_now[5]; sun.light_color = _light_now[6]; sun.light_energy = _light_now[7]

## The mist is laid out for a lens at its usual distance. When the lens is drawn back the mist goes back with it, or it would swallow the player.
const USUAL := 11.5
var _back := 0.0
func _mist() -> void:
	if _light_now.is_empty(): return
	var m: Node3D = Game.hud.main if Game.hud != null else null
	if m != null and m.cam != null and m.cam.is_inside_tree(): _back = maxf(0.0, m.cam.position.distance_to(m.focus if m.scene_view.is_empty() else m.scene_view.at) - USUAL)
	env.fog_depth_begin = _light_now[2] + _back
	env.fog_depth_end = _light_now[3] + _back
	# Nothing can be seen past the end of the mist, so nothing there is drawn.
	if m != null and m.cam != null: m.cam.far = clampf(env.fog_depth_end + 1.0, 30.0, 90.0)
	if m != null and m.ink != null and m.ink.visible: m.ink.material_override.set_shader_parameter("mist", Vector2(env.fog_depth_begin, env.fog_depth_end))

## The sun crosses from east to west by day, and the moon does the same by night.
var _cover := 0.35
func _paint_sky(delta: float) -> void:
	var t := Hours.now()
	var f := t / 0.70 if t < 0.70 else (t - 0.70) / 0.30
	var turn := lerpf(75.0, -75.0, f)
	var high := sin(f * PI) * 0.16 + 0.07
	sky.set_shader_parameter("sun_way", Vector3(sin(deg_to_rad(turn)), high, -cos(deg_to_rad(turn))))
	sky.set_shader_parameter("dark", dark)
	var out := climate == "lamp"    # the top of the lighthouse is kept with the caves, but the sky goes all the way round it
	sky.set_shader_parameter("shut", 1.0 if in_depths and not out else 0.0)
	if is_instance_valid(_view): _view.visible = out; _pool_water.visible = not out
	var want: float = {"fair": 0.47, "haze": 0.40, "rain": 0.72, "storm": 0.80, "mist": 0.30, "snow": 0.66, "dust": 0.25}.get(Weather.shown, 0.47)
	_cover = move_toward(_cover, want, delta * 0.05 if Weather.held == "" else 1.0)
	sky.set_shader_parameter("cover", _cover)

func _water() -> void:
	var water := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(MapData.W + 160, MapData.SURFACE_H + 160)
	water.mesh = pm
	water.position = Vector3(MapData.W / 2.0, -0.32, MapData.SURFACE_H / 2.0)
	var sm := ShaderMaterial.new()
	sm.shader = load("res://scripts/world/water.gdshader")
	if DisplayServer.get_name() != "headless":
		var land := ground.shore()
		sm.set_shader_parameter("shore", land[0])
		sm.set_shader_parameter("shore_wide", land[1])
		sm.set_shader_parameter("tint", ground.tints())
		sm.set_shader_parameter("map_size", Vector2(MapData.W, MapData.SURFACE_H))
	water.material_override = sm
	sea_paint = sm
	surface.add_child(water)

# ---------------------------------------------------------------- drawing chunks
## Water under the ground: dark and a little green. It is only drawn where a cave has some, and a little way under its banks.
func _pools() -> void:
	if DisplayServer.get_name() == "headless": return
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var any := false
	for q in map.zones:
		if q.kind != "cave": continue
		# Every tile of water, and the two tiles round it that aren't rock.
		var wet := {}
		var w: int = MapData.T.WATER
		for z in range(q.rect.position.y, q.rect.end.y):
			var row := map.idx(q.rect.position.x, z)
			var x := map.ground.find(w, row)
			while x >= 0 and x < row + q.rect.size.x:
				var at := Vector2i(q.rect.position.x + x - row, z)
				for j in range(-2, 3): for i in range(-2, 3): wet[at + Vector2i(i, j)] = true
				x = map.ground.find(w, x + 1)
		for t: Vector2i in wet:
			if not q.rect.has_point(t): continue
			var g := map.ground[map.idx(t.x, t.y)]
			if g == MapData.T.VOID or g in MapData.HARD: continue
			any = true
			for c: Array in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]: st.add_vertex(Vector3(t.x + c[0], -0.22, t.y + c[1]))
	if not any: return
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var sm := ShaderMaterial.new()
	sm.shader = load("res://scripts/world/water.gdshader")
	var land := ground.shore(true)
	sm.set_shader_parameter("shore", land[0])
	sm.set_shader_parameter("shore_wide", land[1])
	sm.set_shader_parameter("tint", ground.tints(true))
	sm.set_shader_parameter("map_size", Vector2(MapData.W, MapData.H - MapData.SURFACE_H))
	sm.set_shader_parameter("origin", Vector2(0, MapData.SURFACE_H))
	sm.set_shader_parameter("deep", Vector3(0.045, 0.155, 0.175))
	sm.set_shader_parameter("shallow", Vector3(0.095, 0.270, 0.275))
	sm.set_shader_parameter("foam", Vector3(0.30, 0.47, 0.47))
	sm.set_shader_parameter("bright", 0.45)
	mi.material_override = sm
	depths.add_child(mi)
	_pool_water = mi
	_outlook()

var _pool_water: MeshInstance3D
var _view: Node3D
## What can be seen from the top of the lighthouse: the tower going down, the rock that it stands on, and the sea.
func _outlook() -> void:
	const DROP := 17.0
	var at := Vector3.INF
	for q in map.zones: if q.name == "The Gull Rock Light": at = Vector3(q.rect.position.x + 8.5, 0, q.rect.position.y + 7.5)
	if at == Vector3.INF: return
	_view = Node3D.new()
	_view.position = at
	_view.visible = false
	depths.add_child(_view)
	var sea := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(240, 240)
	sea.mesh = plane
	sea.position.y = -DROP
	var sm := ShaderMaterial.new()
	sm.shader = load("res://scripts/world/water.gdshader")
	var none := ImageTexture.create_from_image(Image.create_empty(2, 2, false, Image.FORMAT_L8))
	sm.set_shader_parameter("shore", none)
	sm.set_shader_parameter("shore_wide", none)
	sm.set_shader_parameter("origin", Vector2(at.x, at.z))
	sea.material_override = sm
	_view.add_child(sea)
	for k in 6:
		var band := MeshInstance3D.new()
		var tube := CylinderMesh.new()
		tube.radial_segments = 32; tube.rings = 1; tube.cap_top = false; tube.cap_bottom = false
		tube.top_radius = 5.98 + k * 0.16; tube.bottom_radius = 5.98 + (k + 1) * 0.16; tube.height = DROP / 6.0
		band.mesh = tube
		band.position.y = -DROP / 6.0 * (k + 0.5) - 0.05
		band.material_override = Models.tinted(Color("#e9e2d2") if k % 2 == 0 else Color("#b8432f"))
		_view.add_child(band)
	# The island is as flat as it is on the map: sand, grass, the three willows, and the stacks that boats go round.
	for l: Array in [[Vector3(-3.0, 0.1, 3.0), 15.0, 17.0, 0.9, "#cdb87c"], [Vector3(-3.5, 0.55, 2.5), 11.0, 12.0, 0.5, "#74853c"]]:
		var land := MeshInstance3D.new()
		var disc := CylinderMesh.new()
		disc.radial_segments = 17; disc.rings = 1; disc.cap_bottom = false
		disc.top_radius = l[1]; disc.bottom_radius = l[2]; disc.height = l[3]
		land.mesh = disc
		land.position = l[0] - Vector3(0, DROP, 0)
		land.scale = Vector3(1.15, 1.0, 0.85)
		land.material_override = Models.tinted(Color(l[4]))
		_view.add_child(land)
	for r: Array in [["tree_willow", -10.5, 5.5, 1.1, 0.8], ["tree_willow", -7.5, 9.0, 0.9, 0.8], ["tree_willow", 2.5, 9.5, 1.0, 0.8], ["bush", -11.0, 1.0, 1.4, 0.8], ["bush", 5.5, 7.0, 1.2, 0.8], ["sea_stack", 16.0, 9.0, 1.3, -0.2], ["sea_stack", 18.5, 6.0, 0.8, -0.2], ["sea_stack", -21.0, -4.0, 1.4, -0.2], ["sea_stack", 9.0, -15.0, 1.6, -0.2], ["sea_stack", -8.0, 21.0, 1.1, -0.2]]:
		var thing := MeshInstance3D.new()
		thing.mesh = Models.prop(r[0])
		thing.position = Vector3(r[1], r[4] - DROP, r[2])
		thing.scale = Vector3.ONE * float(r[3])
		thing.rotation.y = r[1]
		_view.add_child(thing)

func _layer(z: int) -> Node3D: return depths if z >= MapData.SURFACE_H else surface

## Number of the cave the player is in, or 0 on the surface and upstairs.
func _realm(t: Vector2i) -> int:
	if t.y < MapData.SURFACE_H: return 0
	var id := map.zone_ids[map.idx(t.x, t.y)]
	return id if id > 0 and map.zones[id - 1].kind == "cave" else 0

## Makes sure the chunks near the player exist. A few are built each frame, or all of the closest ones when `now` is set.
func stream(now := false) -> void:
	var realm := _realm(player.tile)
	var cx := int(player.position.x) / MapData.CHUNK
	var cz := int(player.position.z) / MapData.CHUNK
	var centre := (realm << 20) | (cz << 10) | cx
	if centre != _centre:
		_centre = centre
		_wanted.clear()
		var spots: Array = []
		for j in range(-view, view + 1): for i in range(-view, view + 1):
			var c := Vector2i(cx + i, cz + j)
			if c.x < 0 or c.y < 0 or c.x >= MapData.W / MapData.CHUNK or c.y >= MapData.H / MapData.CHUNK: continue
			if (c.y * MapData.CHUNK >= MapData.SURFACE_H) != (realm > 0): continue
			spots.append([i * i + j * j, (realm << 20) | (c.y << 10) | c.x])
		spots.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		for s: Array in spots: _wanted.append(s[1])
		for key: int in _live.keys():
			# Upper floors go when their building goes.
			if _live.has(key) and not key in _wanted and not _is_floor(key): _drop_chunk(key)
	if DisplayServer.get_name() == "headless": return
	var began := Time.get_ticks_usec()
	var end := began + (150000 if now else 3500)
	while true:
		# Finish what has been started before starting another chunk.
		if not _todo.is_empty():
			var job: Array = _todo.pop_front()
			if is_instance_valid(job[0]) and not job[0].is_queued_for_deletion(): job[1].call()
		else:
			var next := -1
			var place := 0
			for key in _wanted:
				if not _live.has(key): next = key; break
				place += 1
			if next < 0: return
			# Ground under your feet is wanted at once. The rest can come when there is time.
			if place < 9: end = maxi(end, began + 12000)
			_show_chunk(next)
		if Time.get_ticks_usec() > end: return

## Something to be done for the sake of a node when there's a moment to spare, after the land that is on its way. It's forgotten if the node goes first.
func soon(who: Node, what: Callable) -> void: _todo.append([who, what])

func far_off(n: Npc) -> bool:
	if DisplayServer.get_name() == "headless" or n.temp or player == null: return false
	var d := (n.tile + n.shift - map.below(player.tile)).abs()
	return maxi(d.x, d.y) > 26

## Draws everything in view before going on. Only for times when the player is looking at a loading screen.
func finish_drawing() -> void:
	for i in 200:
		stream(true)
		if DisplayServer.get_name() == "headless" or (_todo.is_empty() and _wanted.all(func(key: int) -> bool: return _live.has(key))): return

func _is_floor(key: int) -> bool: return key >> 20 > 0 and map.zones[(key >> 20) - 1].kind == "up"

func _show_chunk(key: int) -> void:
	var node := Node3D.new()
	_live[key] = node
	var c := Vector2i(key & 1023, (key >> 10) & 1023)
	(depths if key >> 20 else surface).add_child(node)
	var box := Rect2i(c * MapData.CHUNK, Vector2i(MapData.CHUNK, MapData.CHUNK))
	var at := Vector3(box.position.x, 0, box.position.y)
	var add := func(steps: Array[Callable]) -> void: for one in steps: _todo.append([node, one])
	var land := Ground.Piece.new(ground, box, key >> 20)
	add.call(land.steps())
	_todo.append([node, func() -> void:
		if land.mesh == null: return
		var mi := MeshInstance3D.new()
		mi.mesh = land.mesh
		mi.position = at
		node.add_child(mi)])
	var here: Array = _by_chunk.get(key, [])
	for k in range(0, here.size(), 6): _todo.append([node, func() -> void:
		for o: WorldObject in here.slice(k, k + 6): if o.get_parent() == null: node.add_child(o); o.wake()])
	add.call(_decor(node, key, at))
	_todo.append([node, func() -> void: _still_shadows(node, key)])
	for i: int in _buildings.get(key, []): add.call(_building(node, map.roofs[i]))

func _drop_chunk(key: int) -> void:
	var node: Node3D = _live[key]
	_live.erase(key)
	if node.has_meta("buildings"): _houses = _houses.filter(func(h: Array) -> bool: return h[0] != node)
	for o: WorldObject in _by_chunk.get(key, []):
		o.sleep()
		if o.get_parent() == node: node.remove_child(o)
	for i: int in _buildings.get(key, []):
		for f: int in map.roofs[i].floors: if _live.has(f << 20): _drop_chunk(f << 20)
	node.queue_free()

const SMALL := ["grass_tuft", "flowers", "bush", "fern", "pebbles", "mushrooms", "leaf_litter", "twig", "shells", "bone_bits", "cave_mushrooms", "driftwood"]

## All the scenery of a chunk, and every object in it that stands still, joined into a few meshes so that it costs almost nothing to draw.
## An object that changes later on is taken out again: see WorldObject.loosen.
## It comes in steps, which are done one after another when there's time. shift moves it all, for floors that are drawn above where they are on the map.
func _decor(node: Node3D, key: int, origin: Vector3, shift := Vector3.ZERO) -> Array[Callable]:
	var out: Array[Callable] = []
	var heaps: Dictionary = {}
	var lists: Dictionary = map.chunks.get(key, {})
	for model: String in lists: out.append(func() -> void:
		var mesh := Models.prop(model)
		var rows: PackedFloat32Array = lists[model]
		var at: Array[Transform3D] = []
		for i in range(0, rows.size(), 5): at.append(Transform3D(Basis(Vector3.UP, rows[i + 3]).scaled(Vector3.ONE * rows[i + 4]), Vector3(rows[i], rows[i + 1], rows[i + 2]) - origin))
		for part: Array in Models.loose(mesh):
			var mat: Material = part[0]
			if mat != null and mat.resource_name == "glow": mat = Models.tinted(Color("#a8d8e8"), true)
			var h := _heap(heaps, model in SMALL, mat)
			for t in at: _pile(h, part, t))
	out.append(func() -> void: _join_heaps(node, heaps, true, origin + shift))
	# Something that stands still now may not in a moment, so these are looked at and joined in one go.
	out.append(func() -> void:
		var joining: Array = []
		for o: WorldObject in _by_chunk.get(key, []):
			if o.get_parent() != node or not o.still(): continue
			var places: Array = []
			var parts := Models.loose(o.mi.mesh)
			var t := Transform3D(Basis.IDENTITY, -origin) * o.transform * o.mi.transform
			for s in parts.size():
				var h := _heap(heaps, false, o.mi.get_active_material(s))
				places.append([h, h.v.size(), parts[s][1].size()])
				_pile(h, parts[s], t)
			joining.append([o, places])
		_join_heaps(node, heaps, false, origin + shift)
		for q: Array in joining: q[0].join(q[1].map(func(p: Array) -> Array: return [p[0].at[0], p[0].at[1], p[1], p[2]])))
	return out

func _join_heaps(node: Node3D, heaps: Dictionary, small: bool, at: Vector3) -> void:
	var mesh := ArrayMesh.new()
	for k: Array in heaps:
		var h: Dictionary = heaps[k]
		if k[0] != small or h.v.is_empty(): continue
		var a := []; a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = h.v; a[Mesh.ARRAY_NORMAL] = h.n; a[Mesh.ARRAY_COLOR] = h.c; a[Mesh.ARRAY_TEX_UV] = h.u
		h.at = [mesh, mesh.get_surface_count()]
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		mesh.surface_set_material(h.at[1], k[1])
	if mesh.get_surface_count() == 0: return
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = at
	mi.visibility_range_end = 46.0 if small else 0.0
	node.add_child(mi)

func _heap(heaps: Dictionary, small: bool, mat: Material) -> Dictionary:
	var k := [small, mat]
	if not heaps.has(k): heaps[k] = {"v": PackedVector3Array(), "n": PackedVector3Array(), "c": PackedColorArray(), "u": PackedVector2Array(), "at": []}
	return heaps[k]

func _pile(h: Dictionary, part: Array, t: Transform3D) -> void:
	h.v.append_array(t * (part[1] as PackedVector3Array))
	h.n.append_array(Transform3D(t.basis.orthonormalized(), Vector3.ZERO) * (part[2] as PackedVector3Array))
	h.c.append_array(part[3])
	h.u.append_array(part[4])

# ---------------------------------------------------------------- buildings
## Adds a building's walls, its upper floors and its roof. It's made in steps, and nothing of it is seen until all of it is there.
func _building(node: Node3D, r: Dictionary) -> Array[Callable]:
	var plan := {}
	var out := Houses.steps(r, plan)
	var whole := Node3D.new()
	var floors: Array[Node3D] = []
	var base := Vector3(0, map.height(r.x + r.w / 2.0, r.z + r.h / 2.0), 0)
	whole.visible = false
	node.add_child(whole)
	for n: int in r.floors.size():
		var f: int = r.floors[n]
		var z: Dictionary = map.zones[f - 1]
		var land := Ground.Piece.new(ground, z.rect, f)
		out.append_array(land.steps())
		var fl := Node3D.new()
		whole.add_child(fl)
		floors.append(fl)
		out.append(func() -> void:
			var mi := MeshInstance3D.new()
			mi.mesh = land.mesh
			mi.position = Vector3(z.rect.position.x, 0.03, z.rect.position.y) + z.off
			fl.add_child(mi)
			var walls := MeshInstance3D.new()
			walls.mesh = plan.rooms[n]
			walls.position = base + Vector3(0, MapData.STOREY * (n + 1), 0)
			fl.add_child(walls))
		# The floor is laid a little higher than the top of the walls below. What lies flat on it has to come up as well, or nobody sees the rugs.
		out.append_array(_decor(fl, f << 20, Vector3(z.rect.position.x, 0, z.rect.position.y), z.off + Vector3(0, 0.03, 0)))
		out.append(func() -> void:
			_live[f << 20] = fl
			for o: WorldObject in _by_chunk.get(f << 20, []): fl.add_child(o); o.wake())
	out.append(func() -> void:
		var low := MeshInstance3D.new()
		low.mesh = plan.walls
		low.position = base
		whole.add_child(low)
		if not plan.sign.is_empty(): low.add_child(Houses.sign_node(plan.sign))
		var top := MeshInstance3D.new()
		top.mesh = plan.top
		top.position = base
		whole.add_child(top)
		whole.visible = true
		var high := float(plan.height) - 1.7
		var b := {"rect": Rect2i(r.x, r.z, r.w, r.h), "roof": top, "floors": floors, "ids": r.floors, "shut": r.get("shut", false), "open": r.get("open", false), "high": high,
			"box": AABB(Vector3(r.x - 0.3, 0.6, r.z - 0.3), Vector3(r.w + 0.6, high + 1.2, r.h + 0.6))}
		node.set_meta("buildings", node.get_meta("buildings", []) + [b])
		_houses.append([node, b]))
	return out

# ---------------------------------------------------------------- soft round shadows
static var _blob: Mesh
static func blob_mesh() -> Mesh:
	if _blob: return _blob
	var pm := PlaneMesh.new()
	pm.size = Vector2.ONE
	var sm := ShaderMaterial.new()
	sm.shader = Shader.new()
	sm.shader.code = "shader_type spatial;\nrender_mode unshaded, depth_draw_never, cull_disabled, shadows_disabled;\nvoid fragment() { float d = length(UV - 0.5) * 2.0; ALBEDO = vec3(0.05, 0.05, 0.08); ALPHA = COLOR.a * (1.0 - smoothstep(0.25, 1.0, d)); }"
	sm.render_priority = Models.OVER_INK - 5
	pm.material = sm
	_blob = pm
	return pm

func _blob_field(n: int) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = blob_mesh()
	mm.instance_count = n
	return mm

## Lies flat on the slope at a place on the map.
func _on_slope(x: float, z: float, wide: float) -> Transform3D:
	var e := 0.4
	var up := Vector3(map.height(x - e, z) - map.height(x + e, z), e * 2.0, map.height(x, z - e) - map.height(x, z + e)).normalized()
	var side := Vector3.RIGHT.slide(up).normalized()
	return Transform3D(Basis(side * wide, up, side.cross(up) * wide), map.world_pos(x, z) + up * 0.045)

static var TREE_SHADE := {"tree": 1.15, "oak": 1.6, "maple": 1.25, "yew": 1.8, "elder": 1.2, "willow": 1.5, "pine": 1.25, "palm": 1.1, "dead_tree": 0.5}
static var PROP_SHADE := {"boulder": 1.0, "boulder_snow": 1.0, "barrel": 0.48, "crate": 0.48, "sacks": 0.48, "haybale": 0.48, "tent": 1.5, "lamp_post": 0.48, "signpost": 0.48, "table": 0.48, "bookshelf": 0.48, "bookshelf_b": 0.48, "bookshelf_c": 0.48, "bookshelf_d": 0.48, "counter": 0.48, "standing_stone": 0.48, "tombstone": 0.48, "tombstone_b": 0.48, "tombstone_c": 0.48, "tombstone_d": 0.48, "scarecrow": 0.48, "cart": 1.0, "banner": 0.48,
	"coffin": 0.95, "torch": 0.48, "stalagmite": 0.48, "bush": 0.48, "bed": 0.8, "bed_b": 0.8, "bed_c": 0.8, "bed_d": 0.8, "chair": 0.48, "lumber_pile": 1.0, "plank_pile": 0.9, "bench": 0.75, "planter": 0.48, "notice_board": 0.6, "woodpile": 0.8, "crate_stack": 0.7, "barrel_group": 0.65, "wheelbarrow": 0.7, "trough": 0.75, "basket": 0.34, "hedge": 0.6, "bollard": 0.26, "candle_stand": 0.3, "cauldron": 0.5}

## Shadows under everything in a chunk that stands still.
func _still_shadows(node: Node3D, key: int) -> void:
	var spots: Array = []
	for o: WorldObject in _by_chunk.get(key, []):
		# Whatever comes and goes would leave its shadow behind.
		if WorldObject.row(o.id).has("if"): continue
		if o.id.begins_with("fish_") or o.id.begins_with("wreck_") or o.id in ["house_door", "chart_spot", "race_start", "vd_arch", "patch", "wheat", "mooring", "house_spot", "trap", "fire"] or o.def.sea: continue
		var kind: String = o.def.get("as", o.id)
		spots.append([_on_slope(o.position.x, o.position.z, 2.0 * float(TREE_SHADE.get(o.id, TREE_SHADE.get(kind, 0.62 * maxf(o.size.x, o.size.y))))), 0.5 if TREE_SHADE.has(kind) else 0.42])
	var lists: Dictionary = map.chunks.get(key, {})
	for m: String in lists:
		if not PROP_SHADE.has(m): continue
		var rows: PackedFloat32Array = lists[m]
		for i in range(0, rows.size(), 5): spots.append([_on_slope(rows[i], rows[i + 2], 2.0 * PROP_SHADE[m] * rows[i + 4]), 0.42])
	if spots.is_empty(): return
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = _blob_field(spots.size())
	for i in spots.size():
		mi.multimesh.set_instance_transform(i, spots[i][0])
		mi.multimesh.set_instance_color(i, Color(0, 0, 0, spots[i][1]))
	node.add_child(mi)

## Shadows under the people and animals near the player.
func _shadows() -> void:
	var n := 0
	var mm := blobs.multimesh
	var list: Array = [player]
	list.append_array(friends)
	list.append_array(about())
	for m: Mover in list:
		if n >= mm.instance_count: break
		if not m.is_inside_tree() or not m.is_visible_in_tree() or m.position.distance_squared_to(player.position) > 1000.0 or (m == player and Game.aboard): continue
		var r := 0.84 * maxf(1.0, m.size.x * 0.9) * (0.7 if m.pick_height < 0.9 else 1.0)
		if m.shade_at != m.flat or m.shade_wide != r: m.shade = _on_slope(m.flat.x, m.flat.y, r); m.shade_at = m.flat; m.shade_wide = r
		mm.set_instance_transform(n, m.shade)
		mm.set_instance_color(n, Color(0, 0, 0, 0.55))
		n += 1
	mm.visible_instance_count = n

# ---------------------------------------------------------------- firelight
## what gives light: height, reach, strength, colour. Only the nearest few are switched on, because every light costs time.
static var GLOW := {"torch": [1.7, 7.5, 2.6, "#ff9c4a"], "campfire": [0.8, 6.5, 2.0, "#ff8a3a"], "furnace": [0.8, 5.0, 1.6, "#ff7a2a"], "range": [0.7, 3.5, 0.9, "#ff8a3a"], "candle_stand": [1.4, 4.5, 0.9, "#ffc070"], "lava_pool": [0.5, 5.0, 1.8, "#ff5a1a"], "lamp_post": [2.0, 5.5, 0.35, "#ffd080"], "great_candle": [12.6, 22.0, 1.6, "#ffc060"],
	# Daylight at the bottom of a ladder.
	"ladder_up": [2.2, 6.5, 1.6, "#ffe9b8"], "hollow_out": [2.2, 6.5, 1.6, "#ffe9b8"], "jk_out": [2.2, 6.5, 1.6, "#ffe9b8"], "ladder_out": [2.2, 6.5, 1.6, "#ffe9b8"], "spring_way": [2.2, 6.0, 1.2, "#ffe0a0"], "vault_out": [2.2, 6.0, 1.2, "#ffe0a0"], "stair_out": [2.2, 6.5, 1.6, "#ffe9b8"]}
const LAMPS := 6
var fires: Array = []
var _near: Array = []
var _fires_by := Vector3.INF
var _fires_of := -1
var _fires_at := -1
var lamps: Array[OmniLight3D] = []

func _lamps() -> void:
	for key: int in map.chunks:
		for m: String in GLOW:
			if not map.chunks[key].has(m): continue
			var rows: PackedFloat32Array = map.chunks[key][m]
			for i in range(0, rows.size(), 5): fires.append([Vector3(rows[i], rows[i + 1] + GLOW[m][0], rows[i + 2]) + map.lift(Vector2i(int(rows[i]), int(rows[i + 2]))), GLOW[m]])
	for o in map.objects:
		if GLOW.has(o.id):
			var s: Array = WorldObject.row(o.id).get("size", [1, 1])
			fires.append([map.world_pos(o.x + s[0] / 2.0, o.z + s[1] / 2.0) + Vector3(0, GLOW[o.id][0], 0.6), GLOW[o.id]])
	for i in LAMPS:
		var l := OmniLight3D.new()
		l.omni_attenuation = 1.1
		l.light_specular = 0.0
		l.visible = false
		add_child(l)
		lamps.append(l)
	blobs = MultiMeshInstance3D.new()
	blobs.multimesh = _blob_field(80)
	blobs.custom_aabb = AABB(Vector3(-20, -10, -20), Vector3(MapData.W + 40, 40, MapData.H + 40))
	add_child(blobs)

## A fire that comes and goes while the game runs. how is height, reach, strength and colour, or nothing for none.
func set_fire(name: String, at: Vector3, how: Array) -> void:
	fires = fires.filter(func(f: Array) -> bool: return f.size() < 3 or f[2] != name)
	if not how.is_empty(): fires.append([at, how, name])

## Lamplight in whatever room the player is in.
var _room := Rect2i()
func _light_room() -> void:
	var t := player.tile
	if not in_depths and _room.has_point(t) or _room == Rect2i() and map.g(t.x, t.y) not in MapData.FLOORS: return
	var now := Rect2i()
	if not in_depths: for r: Dictionary in map.roofs: if Rect2i(r.x, r.z, r.w, r.h).has_point(t): now = Rect2i(r.x, r.z, r.w, r.h); break
	if now == _room: return
	_room = now
	set_fire("room", map.world_pos(now.position.x + now.size.x / 2.0, now.position.y + now.size.y / 2.0) + Vector3(0, 2.3, 0), [0, maxf(now.size.x, now.size.y) * 0.85 + 1.5, 1.2, "#ffbe78"] if now != Rect2i() else [])

func _firelight() -> void:
	_light_room()
	# Which fires are the nearest only changes when somebody has moved, or lit one.
	if _fires_by.distance_squared_to(player.position) > 0.04 or _fires_of != fires.size() or _fires_at != Game.ticks:
		_fires_by = player.position; _fires_of = fires.size(); _fires_at = Game.ticks
		_near = []
		for f: Array in fires:
			var d: float = f[0].distance_squared_to(player.position)
			if d < 520.0 and (f[0].z >= MapData.SURFACE_H) == in_depths: _near.append([d, f])
		_near.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var near := _near
	var tm := Time.get_ticks_msec() / 1000.0
	for i in LAMPS:
		var l := lamps[i]
		l.visible = i < near.size()
		if not l.visible: continue
		var f: Array = near[i][1]
		l.position = f[0]
		l.light_color = Color(f[1][3])
		# In daylight a fire is only a warm touch. Underground, and after sunset, it is what you see by.
		l.omni_range = f[1][1] * (1.0 if in_depths else 1.0 + 0.45 * dark)
		l.light_energy = maxf(f[1][2], 2.4 * dark if not in_depths else 0.0) * (1.0 if in_depths else 0.35 + 0.95 * dark) * (1.0 + 0.10 * sin(tm * 11.0 + i * 2.1) + 0.07 * sin(tm * 17.3 + i))

## Hides roofs and upper floors that are over the player, or between the player and the camera.
## The buildings that are drawn: [chunk node, building].
var _houses: Array = []
var _roofs_cam := Vector3.INF
var _roofs_at := Vector3.INF
var _roofs_mark := -1
func update_roofs(cam: Vector3) -> void:
	# Nothing changes while nobody moves, apart from who is walking about upstairs.
	var mark := Game.ticks * 4096 + _houses.size() * 16 + Settings.edits % 16
	if mark == _roofs_mark and cam == _roofs_cam and player.position == _roofs_at and not Placing.on(): return
	_roofs_mark = mark
	_roofs_cam = cam
	_roofs_at = player.position
	var p := player.position + Vector3(0, 1.0, 0)
	var here := map.zone_at(player.tile)
	var up: bool = here.get("kind", "") == "up"
	var base: Rect2i = here.get("base", Rect2i())
	var level := int(here.get("level", 0))
	var bare: bool = Settings.read("hide_roofs")
	var placing := Placing.one.at if Placing.on() else Vector2i(-1, -1)
	var upper: Array = []
	for k in _houses.size():
		var b: Dictionary = _houses[k][1]
		var q: Rect2i = b.rect
		if b.open:
			_show_platforms(b, up and base == q, cam, p)
			continue
		var box: AABB = b.box
		var shut: bool = b.shut
		var show := 99
		if q.has_point(player.tile) or q.has_point(placing): show = 1
		elif up and base == q: show = level + 1
		elif not shut and box.intersects_segment(cam, p) != null: show = 1    # nobody is meant to see inside one that is shut
		var floors: Array = b.floors
		(b.roof as Node3D).visible = floors.size() + 1 < show and (shut or not bare)
		for i in floors.size():
			(floors[i] as Node3D).visible = i + 1 < show
			upper.append([map.zones[int(b.ids[i]) - 1].rect, i + 1 < show])
	if upper.is_empty(): return
	# Whoever is up there goes out of sight with the floor that they are standing on.
	for n in about():
		if n.tile.y < MapData.SURFACE_H: continue
		for u: Array in upper: if u[0].has_point(n.tile): n.visible = u[1]; break

## Platforms in the open are hidden only while a piece of them is over the player, or between the player and the camera.
func _show_platforms(b: Dictionary, upstairs: bool, cam: Vector3, p: Vector3) -> void:
	var z: Dictionary = map.zones[int(b.ids[0]) - 1]
	var clear := true
	if not upstairs and cam.y > z.off.y:
		var at := p.lerp(cam, clampf((z.off.y - p.y) / (cam.y - p.y), 0.0, 1.0))
		for c: Vector3 in [p, at, (p + at) / 2.0]:
			for j in range(-2, 3): for i in range(-2, 3):
				var t := Vector2i(floori(c.x - z.off.x) + i, floori(c.z - z.off.z) + j)
				if z.rect.has_point(t) and map.g(t.x, t.y) != MapData.T.VOID: clear = false
	var node: Node3D = b.floors[0]
	if node.visible == clear: return
	node.visible = clear
	for n in npcs: if n.awake and z.rect.has_point(n.tile): n.visible = clear

# ---------------------------------------------------------------- objects and people
func _add_object(d: Dictionary) -> WorldObject:
	var o := WorldObject.new()
	o.setup(d)
	o.position = map.world_pos(o.tile.x + o.size.x / 2.0, o.tile.y + o.size.y / 2.0) + Vector3(0, float(d.get("dy", 0.0)), 0)
	if o.id.begins_with("fish_"): o.position.y = -0.7
	if o.def.sea: o.position.y = -0.32
	objects.append(o)
	if not _by_id.has(o.id): _by_id[o.id] = []
	_by_id[o.id].append(o)
	if not o.def.free:
		for j in o.size.y: for i in o.size.x: object_tiles[o.tile + Vector2i(i, j)] = o
	else: object_tiles[o.tile] = o
	o.chunk = map.chunk_of(o.tile)
	if not _by_chunk.has(o.chunk): _by_chunk[o.chunk] = []
	_by_chunk[o.chunk].append(o)
	if _live.has(o.chunk):
		_live[o.chunk].add_child(o)
		o.wake()
	if o.needs_tick(): _ticking[o] = true
	if WorldObject.row(o.id).has("if"): _conditional.append(o)
	return o

## Every object of one kind. There are thousands of objects, so anything that is done often asks here and doesn't go through them all.
var _by_id: Dictionary = {}
func of(id: String) -> Array: return _by_id.get(id, [])

## Objects that are only there at certain times: their row in OBJECTS has "if", a function that returns true while they are there.
## With "gate" set as well, the way is blocked while the object stands there.
var _conditional: Array[WorldObject] = []
func refresh_conditions() -> void:
	for o in _conditional:
		if not is_instance_valid(o): continue
		var was := o.visible
		o.visible = WorldObject.row(o.id)["if"].call()
		if WorldObject.row(o.id).get("gate", false):
			for j in o.size.y: for i in o.size.x: set_open(o.tile + Vector2i(i, j), not o.visible)
			if o.visible and not was: _step_out(o)

## Whoever was standing where something has just been put up takes a step to the side.
func _step_out(o: WorldObject) -> void:
	var here := Rect2i(o.tile, o.size)
	var who: Array[Mover] = []
	for n in npcs: if here.has_point(n.tile): who.append(n)
	if player != null and here.has_point(player.tile): who.append(player)
	for e in who:
		for r in range(1, 6):
			var to := Vector2i(-1, -1)
			for j in range(-r, r + 1): for i in range(-r, r + 1):
				var t := e.tile + Vector2i(i, j)
				if maxi(absi(i), absi(j)) == r and to.x < 0 and not here.has_point(t) and not is_blocked(t): to = t
			if to.x < 0: continue
			if e == player: player.teleport(to)
			else: e.place(to)
			break

func object_at(t: Vector2i) -> WorldObject: return object_tiles.get(t)

## Objects that change by themselves ask to be ticked.
func watch(o: WorldObject) -> void: _ticking[o] = true

func remove_object(o: WorldObject) -> void:
	objects.erase(o)
	_by_id[o.id].erase(o)
	object_tiles.erase(o.tile)
	_by_chunk[o.chunk].erase(o)
	_ticking.erase(o)
	o.loosen()
	o.queue_free()

## Puts an object somewhere else.
func move_object(o: WorldObject, t: Vector2i, rot: int) -> void:
	if o.tile == t and int(o.data.rot) == rot and object_tiles.get(t) == o: return
	for k: Vector2i in object_tiles.keys(): if object_tiles[k] == o: object_tiles.erase(k)
	o.loosen()
	o.tile = t
	o.data.x = t.x; o.data.z = t.y; o.data.rot = rot
	o.size = WorldObject.footprint(o.data)[0]
	o.rotation.y = rot * PI / 2.0
	o.position = map.world_pos(t.x + o.size.x / 2.0, t.y + o.size.y / 2.0)
	for j in o.size.y: for i in o.size.x: object_tiles[t + Vector2i(i, j)] = o
	var c := map.chunk_of(t)
	if c == o.chunk: return
	_by_chunk[o.chunk].erase(o)
	o.chunk = c
	if not _by_chunk.has(c): _by_chunk[c] = []
	_by_chunk[c].append(o)
	o.sleep()
	if o.get_parent(): o.get_parent().remove_child(o)
	if _live.has(c):
		_live[c].add_child(o)
		o.wake()

func spawn_fire(t: Vector2i, ticks: int) -> void:
	var o := _add_object({"id": "fire", "x": t.x, "z": t.y, "rot": 0})
	o.life = ticks
	watch(o)
	Company.lit(t, ticks)

func _add_npc(id: String, t: Vector2i, wander: int) -> Npc:
	var n := Npc.new()
	if is_blocked(t):
		for d: Vector2i in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(2, 0), Vector2i(0, 2)]:
			if not is_blocked(t + d): t += d; break
	n.setup(id, t, wander)
	npcs.append(n)
	_close_of = -1
	return n

func remove_npc(n: Npc) -> void:
	npcs.erase(n)
	_close_of = -1
	n.sleep()
	n.queue_free()

## Monsters get used to somebody who stays in one place for ten minutes, and stop attacking first. Walking well away and coming back undoes it.
const SETTLE := 1000
var _haunts: Array[Vector2i] = []
var _since := 0
var _shrugged := false

func settled() -> bool: return Game.ticks - _since > SETTLE

func _watch_player() -> void:
	for h in _haunts: if maxi(absi(player.tile.x - h.x), absi(player.tile.y - h.y)) <= 10: return
	_haunts.append(player.tile)
	if _haunts.size() > 2: _haunts.pop_front()
	_since = Game.ticks
	_shrugged = false

## Said once, when the crabs have stopped caring.
func shrug() -> void:
	if _shrugged: return
	_shrugged = true
	Game.say("The crabs have got used to you. Walk well away and come back to stir them up again.")

## People and monsters far away are not drawn and stand still until the player comes near.
## Everybody who is near enough to be drawn. The list is only made again when somebody has woken up or gone, so it costs nothing to ask for it in every picture.
var _about: Array[Npc] = []
var _stirred := true
func stir() -> void: _stirred = true
## Everybody and everything within r tiles of t, on the same floor.
func close_by(t: Vector2i, r: int) -> Array[Entity]:
	var out: Array[Entity] = []
	var key := map.chunk_of(t)
	for j in range(-1, 2): for i in range(-1, 2):
		for o: WorldObject in _by_chunk.get(key + (j << 10) + i, []): if o.dist(t) <= r and o.active(): out.append(o)
	for l: Array in [about(), friends, ground_items]: for e: Entity in l: if e.dist(t) <= r and e.active() and same_floor(e.tile, t): out.append(e)
	if boat != null and boat.active() and boat.dist(t) <= r: out.append(boat)
	return out

func about() -> Array[Npc]:
	if _stirred:
		_stirred = false
		var l: Array[Npc] = []
		for n in npcs: if n.awake: l.append(n)
		_about = l
	return _about

## Everybody who could come near enough before long: looked for again now and then, and whenever the player has gone some way.
var _close: Array[Npc] = []
var _close_from := Vector2i(-999, -999)
var _close_realm := -1
var _close_at := 0
var _close_of := 0
func _wake() -> void:
	var here := map.below(player.tile)
	var realm := _realm(player.tile)
	if realm != _close_realm or npcs.size() != _close_of or absi(here.x - _close_from.x) > 12 or absi(here.y - _close_from.y) > 12 or Game.ticks - _close_at >= 20 or Game.ticks < _close_at:
		_close_from = here; _close_realm = realm; _close_at = Game.ticks; _close_of = npcs.size()
		var l: Array[Npc] = []
		for n in npcs: if not n is Adventurer and (n.awake or (n.realm == realm and absi(n.tile.x + n.shift.x - here.x) < 90 and absi(n.tile.y + n.shift.y - here.y) < 90)): l.append(n)
		_close = l
	for n in _close:
		var d := n.tile + n.shift - here
		var near := absi(d.x) < 44 and absi(d.y) < 44 and n.realm == realm
		if near and (n.def.has("if") or not n.awake):
			var here_now := n.present() or n.temp
			if here_now and not n.awake: n.wake(depths if realm else surface)
			elif not here_now and n.awake: n.sleep()
		elif n.awake and not near and (absi(d.x) > 50 or absi(d.y) > 50 or n.realm != realm): n.sleep()

## True if both tiles are on the same floor or in the same cave.
func same_floor(a: Vector2i, b: Vector2i) -> bool: return map.zone_ids[map.idx(a.x, a.y)] == map.zone_ids[map.idx(b.x, b.y)]

## The same, but only out of the chunks that a line goes through. What's round each chunk is worked out again now and then.
var _spans: Dictionary = {}
func objects_along(from: Vector3, dir: Vector3) -> Array[WorldObject]:
	var out: Array[WorldObject] = []
	var key := map.chunk_of(player.tile)
	var keys: Array = [key]
	if player.tile.y < MapData.SURFACE_H or map.zone_at(player.tile).get("kind", "") != "up":
		keys = []
		for j in range(-2, 3): for i in range(-2, 3): keys.append(key + (j << 10) + i)
	for k: int in keys:
		var l: Array = _by_chunk.get(k, [])
		if l.is_empty(): continue
		var span: Array = _spans.get(k, [])
		if span.is_empty() or span[1] != l.size() or Game.ticks >= int(span[2]) or Game.ticks < int(span[2]) - 9:
			var box: AABB = l[0].pick_box()
			for o: WorldObject in l: box = box.merge(o.pick_box())
			span = [box.grow(1.5), l.size(), Game.ticks + 9]
			_spans[k] = span
		if (span[0] as AABB).intersects_ray(from, dir) != null: out.append_array(l)
	return out

## Objects close enough to be seen and clicked.
func near_objects() -> Array[WorldObject]:
	var out: Array[WorldObject] = []
	var key := map.chunk_of(player.tile)
	if player.tile.y >= MapData.SURFACE_H and map.zone_at(player.tile).get("kind", "") == "up":
		out.assign(_by_chunk.get(key, []))
		return out
	for j in range(-2, 3): for i in range(-2, 3): out.append_array(_by_chunk.get(key + (j << 10) + i, []))
	return out

# ---------------------------------------------------------------- walking
func is_blocked(t: Vector2i) -> bool:
	if not map.inside(t.x, t.y): return true
	return map.blocked[map.idx(t.x, t.y)] == 1 or map.g(t.x, t.y) in MapData.NO_WALK

func _side_open(t: Vector2i, d: Vector2i) -> bool:
	var bit := MapData.E if d.x > 0 else (MapData.WW if d.x < 0 else (MapData.S if d.y > 0 else MapData.N))
	return map.walls[map.idx(t.x, t.y)] & bit == 0

func can_step(t: Vector2i, d: Vector2i) -> bool: return map.steps[map.idx(t.x, t.y)] & (1 << Paths.STEPS.find(d)) != 0

func npc_can_step(n: Npc, d: Vector2i) -> bool:
	for j in n.size.y: for i in n.size.x:
		if not can_step(n.tile + Vector2i(i, j), d): return false
	var nt := n.tile + d
	if player != null and player.tile.x >= nt.x and player.tile.x < nt.x + n.size.x and player.tile.y >= nt.y and player.tile.y < nt.y + n.size.y: return false
	return true

## Opens or closes a single tile after the map has been built, such as a doorway that has been bought.
func set_open(t: Vector2i, on: bool) -> void:
	var i := map.idx(t.x, t.y)
	if on == (map.blocked[i] == 0): return
	map.blocked[i] = 0 if on else 1
	map.redo_steps(t)
	paths.mask = map.steps
	if not on: return
	for d in Paths.STEPS:
		if can_step(t, d):
			if paths.area[i] == 0: paths.area[i] = paths.area[paths.id_of(t + d)]
			paths.join(t, t + d)

func find_path(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	if is_blocked(a): return []
	return paths.find(a, Vector2i(clampi(b.x, 1, MapData.W - 2), clampi(b.y, 1, MapData.H - 2)))

func wall_between(t: Vector2i, e: Entity) -> bool:
	if e.id == "crypt_door": return false
	var d := Vector2i.ZERO
	if t.x < e.tile.x: d.x = 1
	elif t.x > e.tile.x + e.size.x - 1: d.x = -1
	if t.y < e.tile.y: d.y = 1
	elif t.y > e.tile.y + e.size.y - 1: d.y = -1
	return not _side_open(t, d) if (d.x == 0) != (d.y == 0) else false

func path_to_entity(from: Vector2i, e: Entity, far := 1) -> Array[Vector2i]:
	if e.kind == "item" and not is_blocked(e.tile): return find_path(from, e.tile)
	if e.def.get("free", false): return find_path(from, e.tile)
	var best: Array[Vector2i] = []
	var found := false
	var spots: Array = []
	for z in range(e.tile.y - far, e.tile.y + e.size.y + far): for x in range(e.tile.x - far, e.tile.x + e.size.x + far):
		var t := Vector2i(x, z)
		if is_blocked(t) or e.dist(t) == 0: continue
		if far == 1 and not e.beside(t): continue
		if far == 1 and wall_between(t, e): continue
		if not paths.same_area(from, t): continue
		spots.append([Vector2(t - from).length() + (0.0 if e.beside(t) else 0.5), t])
	spots.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var tried := 0
	for s: Array in spots:
		var p := find_path(from, s[1])
		if (p.is_empty() and from == s[1]) or (not p.is_empty() and p[-1] == s[1]):
			if not found or p.size() < best.size(): best = p
			found = true
			tried += 1
			if tried >= 4: break
	return best

## True if nothing solid (walls) is between two tiles.
func clear_line(a: Vector2i, b: Vector2i) -> bool:
	var n := maxi(absi(b.x - a.x), absi(b.y - a.y))
	var c := a
	for i in range(1, n + 1):
		var q := Vector2i((Vector2(a).lerp(Vector2(b), float(i) / n)).round())
		var d := q - c
		if d.x != 0 and not _side_open(c, Vector2i(d.x, 0)): return false
		if d.y != 0 and not _side_open(Vector2i(q.x, c.y), Vector2i(0, d.y)): return false
		if map.g(q.x, q.y) == MapData.T.VOID: return false
		c = q
	return true

# ---------------------------------------------------------------- sailing
## Closes the seas above the player's Sailing level.
func open_sea() -> void:
	var lv := Game.lvl("sailing")
	var step := 0
	for z: Array in Sea.ZONES: if lv >= int(z[1]): step += 1
	if step == _sea_level: return
	_sea_level = step
	var m := map.sea_steps.duplicate()
	for q: Array in Sea.ZONES:
		if lv >= int(q[1]): continue
		for z in range(q[2][1], mini(q[2][1] + q[2][3], MapData.SURFACE_H)): for x in range(q[2][0], mini(q[2][0] + q[2][2], MapData.W)):
			if int(Sea.zone(x, z)[1]) > lv: m[z * MapData.W + x] = 0
	sea.gated = true
	sea.setup(MapData.W, m, map.sea_areas)

func sea_open(t: Vector2i) -> bool: return t.x > 0 and t.y > 0 and t.x < MapData.W and t.y < MapData.SURFACE_H and sea.mask[map.idx(t.x, t.y)] != 0

func _open_near(t: Vector2i, reach := 12) -> Vector2i:
	var best := Vector2i(-1, -1)
	for r in reach + 1:
		var bd := INF
		for j in range(-r, r + 1): for i in range(-r, r + 1):
			if maxi(absi(i), absi(j)) != r: continue
			var q := t + Vector2i(i, j)
			if sea_open(q) and Vector2(i, j).length() < bd: bd = Vector2(i, j).length(); best = q
		if best.x >= 0: return best
	return best

func sea_path(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	var none: Array[Vector2i] = []
	open_sea()
	b = b.clamp(Vector2i.ONE, Vector2i(MapData.W - 2, MapData.SURFACE_H - 2))
	var from := _open_near(a)
	var to := _open_near(b)
	if from.x < 0: return none
	if to.x < 0: to = b
	var pts := sea.find(from, to)
	return pts if not pts.is_empty() else ([from] as Array[Vector2i])

## True if a boat can sail straight from one point to the other.
func sea_clear(a: Vector2, b: Vector2) -> bool:
	var n := int(a.distance_to(b) * 2.0) + 1
	for i in range(1, n + 1):
		if not sea_open(Vector2i(a.lerp(b, float(i) / n).floor())): return false
	return true

# ---------------------------------------------------------------- ticking
func later(ticks: int, fn: Callable) -> void: timers.append([Game.ticks + ticks, fn])

## With spread, the parts that nothing else waits for are left for the next few pictures, so that no single one has to wait for everything.
var _rest: Array[Callable] = []
func rest() -> void: if not _rest.is_empty(): _rest.pop_front().call()
func tick(spread := false) -> void:
	while not _rest.is_empty(): rest()
	Game.ticks += 1
	Beat.tick()
	Sets.tick()
	Pockets.tick()
	Graves.tick()
	Rounds.tick()
	Wary.tick()
	Weather.tick()
	Game.clock += DB.TICK
	var due: Array = []
	for t: Array in timers: if t[0] <= Game.ticks: due.append(t)
	for t: Array in due: timers.erase(t)
	for t: Array in due: t[1].call()
	_wake()
	_watch_player()
	player.tick()
	if Game.aboard: boat.tick()
	for n: Npc in npcs.duplicate():
		if n is Adventurer: continue
		if n.dead or n.target != null or n.awake: n.tick()
	for o: WorldObject in _ticking.keys():
		if not is_instance_valid(o): _ticking.erase(o); continue
		o.tick()
		if is_instance_valid(o) and not o.needs_tick(): _ticking.erase(o)
	for g: GroundItem in ground_items.duplicate():
		g.life -= 1
		if g.life <= 0: remove_ground(g)
	Hazard.tick()
	if spread: _rest = [Packs.tick, Crowd.tick, _player_upkeep]
	else: Packs.tick(); Crowd.tick()
	Together.one.tick()
	if not spread: _player_upkeep()
	region_check()
	if Game.ticks % 50 == 0 and Game.hud.main.playing: Game.save_game()
	if Game.ticks % 30 == 0: Game.hud.windows.restock()

func _process(delta: float) -> void:
	stream()
	_light(delta)
	Weather.frame(delta)
	if Weather.flash > 0.0 and not _light_now.is_empty(): env.ambient_light_energy = _light_now[5] + Weather.flash
	if DisplayServer.get_name() == "headless": return
	_shadows()
	_firelight()

## Objects and people that are not being drawn are not part of the scene, so they are freed by hand.
func _exit_tree() -> void:
	for e: Node in objects + npcs: if is_instance_valid(e) and e.get_parent() == null: e.free()

func _player_upkeep() -> void:
	if Game.ticks % (25 if Game.active_prayers.has("rapid_heal") and Vows.holds("rapid_heal") else 100) == 0 and Game.hp < Game.max_hp() and not player.dying: Game.heal(1)
	if Game.ticks % 100 == 0:
		for s: String in DB.SKILLS: if int(Game.boosts[s]) != 0: Game.boosts[s] = int(Game.boosts[s]) - signi(int(Game.boosts[s]))
		Game.stats_changed.emit()
	Vows.tick()
	Exchange.tick()
	Fallen.tick()
	Wells.tick()

## The named place the player is in. Sets the music, the light and the weather.
func region_check(at_once := false) -> void:
	var down := _realm(player.tile) > 0
	if down != in_depths or surface.visible == depths.visible:
		in_depths = down
		surface.visible = not down
		depths.visible = down
		at_once = true
	var track := "wilds"
	var look := "mild"
	var here := map.below(player.tile)
	if down:
		var z := map.zone_at(player.tile)
		track = z.track
		look = z.climate
		if area != z:
			area = z
			Packs.entered(z.name)
			Game.note("visit", z.name)
	else:
		var best: Dictionary = {}
		for a in map.areas:
			if not a.rect.has_point(here): continue
			if a.track != "" and (best.is_empty() or a.rect.get_area() < best.rect.get_area()): best = a; track = a.track
		var small: Dictionary = {}
		for a in map.areas: if a.rect.has_point(here) and a.name != "" and (small.is_empty() or a.rect.get_area() < small.rect.get_area()): small = a
		var least := 1 << 30
		for a in map.areas: if a.climate != "" and a.rect.has_point(here) and a.rect.get_area() < least: least = a.rect.get_area(); look = a.climate
		if small != area:
			area = small
			if not small.is_empty(): Packs.entered(small.name); Game.note("visit", small.name)
	if Game.aboard: track = "sea"; look = "sea"
	set_climate(look if mood == "" else mood, at_once)
	Sfx.music(tune if tune != "" else (House.tune() if House.tune() != "" else track))

## True if the player is in a place with this name, or close to a map label with it.
func is_in(place: String) -> bool:
	var z := map.zone_at(player.tile)
	if z.get("name", "") == place: return true
	var here := map.below(player.tile)
	for a in map.areas: if a.name == place and a.rect.has_point(here): return true
	return region_name() == place

func region_name() -> String:
	if in_depths: return area.get("name", "")
	var here := map.below(player.tile)
	var best: String = area.get("name", "Hearthmoor Isle")
	if Game.aboard or area.is_empty(): best = Sea.zone(here.x, here.y)[0]
	elif best == "Your House" and not House.owned("parlour"): return "House for sale"
	elif area.rect.get_area() < 6000: return best
	var bd := 12.0
	for l: Array in map.labels:
		var d := Vector2(l[1], l[2]).distance_to(Vector2(here))
		if d < bd: bd = d; best = l[0]
	return best

# ---------------------------------------------------------------- items on the ground
func drop_item(id: String, n: int, t: Vector2i, ticks := 200, mine := false) -> void:
	if n <= 0: return
	if DB.stackable(id):
		for g in ground_items:
			if g.id == id and g.tile == t: g.qty += n; g.life = maxi(g.life, ticks); g.mine = g.mine or mine; return
	else:
		for i in mini(n, 28) - 1: _ground(id, 1, t, ticks).mine = mine
		n = 1
	_ground(id, n, t, ticks).mine = mine

func _ground(id: String, n: int, t: Vector2i, ticks: int) -> GroundItem:
	var g := GroundItem.new()
	_layer(t.y if _realm(t) else 0).add_child(g)
	g.setup(id, n, t, ticks)
	var x := t.x + 0.5 + randf_range(-0.18, 0.18)
	var z := t.y + 0.5 + randf_range(-0.18, 0.18)
	g.position = map.world_pos(x, z)
	if t.y < MapData.SURFACE_H: g.position.y = maxf(g.position.y, -0.3)
	ground_items.append(g)
	return g

func remove_ground(g: GroundItem) -> void:
	ground_items.erase(g)
	g.queue_free()

# ---------------------------------------------------------------- effects
func hitsplat(e: Mover, n: int) -> void: if Game.hud: Game.hud.overlay.hitsplat(e, n)

func projectile(a: Mover, b: Mover, col: Color, ticks: int, magic: bool) -> void:
	if DisplayServer.get_name() == "headless": return
	var kind := Fx.kind_of(col) if magic else ""
	var mi: Node3D
	if magic:
		mi = Fx.missile(kind)
		Fx.gather(effects, a.position, kind)
	else:
		mi = MeshInstance3D.new()
		(mi as MeshInstance3D).mesh = Models.item("arrow_shaft")
		mi.scale = Vector3.ONE * 0.7
	effects.add_child(mi)
	mi.visible = false
	var from := a.position + Vector3(sin(a._facing) * 0.5, 1.25, cos(a._facing) * 0.5)
	mi.position = from
	var tw := mi.create_tween()
	# The caster has to swing first, so the missile leaves a moment later.
	tw.tween_interval(minf(0.34, ticks * DB.TICK * 0.4))
	tw.tween_callback(func() -> void: mi.visible = true)
	tw.tween_method(func(k: float) -> void:
		if not is_instance_valid(b): return
		var to := b.center() + Vector3(0, b.pick_height * 0.55, 0)
		var p := from.lerp(to, k) + Vector3(0, sin(k * PI) * 0.45, 0)
		if p.distance_to(mi.position) > 0.01:
			var up := (p - mi.position).normalized()
			var side := up.cross(Vector3.UP).normalized() if absf(up.y) < 0.98 else Vector3.RIGHT
			mi.basis = Basis(side, up, side.cross(up)) * Basis(Vector3.UP, k * 16.0 if magic else 0.0) * (1.0 if magic else 0.7)
		mi.position = p, 0.0, 1.0, maxf(0.2, ticks * DB.TICK - 0.34))
	tw.tween_callback(func() -> void:
		if magic and is_instance_valid(b): Fx.impact(effects, mi.position, b.position, kind)
		mi.queue_free())

func burst(p: Vector3, col: Color, n := 12) -> void:
	if DisplayServer.get_name() == "headless": return
	var ps := CPUParticles3D.new()
	var m := BoxMesh.new()
	m.size = Vector3.ONE * 0.09
	ps.mesh = m
	ps.material_override = Models.tinted(col, true)
	ps.amount = n
	ps.lifetime = 0.7
	ps.one_shot = true
	ps.explosiveness = 0.95
	ps.direction = Vector3.UP
	ps.spread = 80.0
	ps.initial_velocity_min = 1.5
	ps.initial_velocity_max = 3.2
	ps.gravity = Vector3(0, -5, 0)
	effects.add_child(ps)
	ps.position = p
	ps.emitting = true
	get_tree().create_timer(1.2).timeout.connect(ps.queue_free)

## Moves somebody over an obstacle.
func glide(p: Mover, to: Vector2i, ticks: int, anim: String) -> void:
	var from := p.position
	p.tile = to
	var end := p.world_spot(to)
	p.face(end)
	p.flat = p.spot(to)
	p._points = [p.flat]
	p._p = 1.0
	if DisplayServer.get_name() == "headless": p.position = end; return
	var lift := 1.9 if anim == "climb" else (0.5 if anim == "jump" else 0.0)
	var tw := p.create_tween()
	tw.tween_method(func(k: float) -> void:
		# Somebody who has been taken elsewhere in the meantime stays there.
		if p.tile != to: return
		p.face(p.position + (end - from))
		p.position = from.lerp(end, k) + Vector3(0, sin(k * PI) * lift, 0), 0.0, 1.0, ticks * DB.TICK)
