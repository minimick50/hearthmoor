class_name World
extends Node3D
## Shows the part of the map around the player, runs the 0.6 second game tick, and finds paths.
## The map is drawn in chunks of 16 by 16 tiles. Only the chunks close to the player exist at any time.

## Light, fog and weather for each kind of place.
const CLIMATES := {
	"mild": {"sky": "#8fb4cf", "from": 30.0, "to": 58.0, "ambient": "#c8d2e0", "ambient_power": 0.6, "sun": "#fff2d8", "sun_power": 0.75},
	"cave": {"sky": "#060507", "from": 8.0, "to": 27.0, "ambient": "#a294b4", "ambient_power": 0.75, "sun": "#ffc890", "sun_power": 0.45}}
## Chunks drawn in each direction around the player's own.
const VIEW := 4

var map: MapData
var paths := Paths.new()
var sea := Paths.new()
var boat: Boat
var objects: Array[WorldObject] = []
var npcs: Array[Npc] = []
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

var _live: Dictionary = {}
var _wanted: Array[int] = []
var _centre := -1
var _by_chunk: Dictionary = {}
var _buildings: Dictionary = {}
var _ticking: Dictionary = {}
var _sea_level := -1
var _fade: Tween

func build() -> void:
	Game.world = self
	map = MapData.load_or_build()
	paths.setup(MapData.W, map.steps, map.area_ids)
	effects = Node3D.new()
	add_child(effects)
	add_child(surface)
	add_child(depths)
	_lighting()
	_water()
	for i in map.roofs.size():
		var r: Dictionary = map.roofs[i]
		var key := map.chunk_of(Vector2i(r.x + r.w / 2, r.z + r.h / 2))
		if not _buildings.has(key): _buildings[key] = []
		_buildings[key].append(i)
	for d in map.objects: _add_object(d)
	for n in map.npcs: _add_npc(n.id, Vector2i(n.x, n.z), n.wander)
	player = Player.new()
	Game.player = player
	add_child(player)
	player.setup()
	player.place(Game.saved_tile if not is_blocked(Game.saved_tile) else Vector2i(63, 65))
	boat = Boat.new()
	surface.add_child(boat)
	surface.add_child(boat.marker)
	boat.setup()
	House.refresh()
	Game.quests_changed.connect(refresh_conditions)
	refresh_conditions()
	region_check(true)
	stream(true)
	_wake()

# ---------------------------------------------------------------- light, fog and water
func _lighting() -> void:
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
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
	if id == climate or not CLIMATES.has(id): return
	climate = id
	var c: Dictionary = CLIMATES[id]
	if _fade: _fade.kill()
	if at_once or DisplayServer.get_name() == "headless":
		env.background_color = Color(c.sky)
		env.fog_light_color = Color(c.sky)
		env.fog_depth_begin = c.from
		env.fog_depth_end = c.to
		env.ambient_light_color = Color(c.ambient)
		env.ambient_light_energy = c.ambient_power
		sun.light_color = Color(c.sun)
		sun.light_energy = c.sun_power
		return
	_fade = create_tween().set_parallel()
	for q: Array in [[env, "background_color", Color(c.sky)], [env, "fog_light_color", Color(c.sky)], [env, "fog_depth_begin", c.from], [env, "fog_depth_end", c.to], [env, "ambient_light_color", Color(c.ambient)], [env, "ambient_light_energy", c.ambient_power], [sun, "light_color", Color(c.sun)], [sun, "light_energy", c.sun_power]]:
		_fade.tween_property(q[0], q[1], q[2], 2.5)

func _water() -> void:
	var water := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(MapData.W + 160, MapData.SURFACE_H + 160)
	water.mesh = pm
	water.position = Vector3(MapData.W / 2.0, -0.32, MapData.SURFACE_H / 2.0)
	var sm := ShaderMaterial.new()
	sm.shader = load("res://scripts/world/water.gdshader")
	water.material_override = sm
	surface.add_child(water)

# ---------------------------------------------------------------- drawing chunks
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
		for j in range(-VIEW, VIEW + 1): for i in range(-VIEW, VIEW + 1):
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
	var end := Time.get_ticks_usec() + (150000 if now else 3500)
	for key in _wanted:
		if _live.has(key): continue
		_show_chunk(key)
		if Time.get_ticks_usec() > end: return

func _is_floor(key: int) -> bool: return key >> 20 > 0 and map.zones[(key >> 20) - 1].kind == "up"

func _show_chunk(key: int) -> void:
	var node := Node3D.new()
	_live[key] = node
	var c := Vector2i(key & 1023, (key >> 10) & 1023)
	(depths if key >> 20 else surface).add_child(node)
	var box := Rect2i(c * MapData.CHUNK, Vector2i(MapData.CHUNK, MapData.CHUNK))
	var ground := ground_mesh(box, key >> 20)
	if ground:
		var mi := MeshInstance3D.new()
		mi.mesh = ground
		mi.position = Vector3(box.position.x, 0, box.position.y)
		node.add_child(mi)
	_decor(node, key, Vector3(box.position.x, 0, box.position.y))
	for o: WorldObject in _by_chunk.get(key, []): node.add_child(o); o.wake()
	for i: int in _buildings.get(key, []): _show_building(node, map.roofs[i])

func _drop_chunk(key: int) -> void:
	var node: Node3D = _live[key]
	_live.erase(key)
	for o: WorldObject in _by_chunk.get(key, []):
		o.sleep()
		if o.get_parent() == node: node.remove_child(o)
	for i: int in _buildings.get(key, []):
		for f: int in map.roofs[i].floors: if _live.has(f << 20): _drop_chunk(f << 20)
	node.queue_free()

## The ground of an area, one square per tile, in coordinates that start at the area's corner.
func ground_mesh(box: Rect2i, zone := 0) -> ArrayMesh:
	var vw := MapData.W + 1
	var bw := box.size.x
	var bh := box.size.y
	var hard := PackedByteArray()
	hard.resize(64)
	for t: int in MapData.HARD: hard[t] = 1
	# Colours of the tiles in the area and one row round it.
	var cw := bw + 2
	var cols := PackedColorArray()
	cols.resize(cw * (bh + 2))
	var soft := PackedByteArray()
	soft.resize(cols.size())
	for j in bh + 2: for i in cw:
		var x := box.position.x + i - 1
		var z := box.position.y + j - 1
		if not map.inside(x, z): continue
		var t := map.g(x, z)
		cols[j * cw + i] = _tile_color(x, z, t)
		soft[j * cw + i] = 1 if hard[t] == 0 else 0
	# Blended colour and shade at each corner.
	var kw := bw + 1
	var corner := PackedColorArray()
	corner.resize(kw * (bh + 1))
	var norm := PackedVector3Array()
	norm.resize(corner.size())
	var shade := PackedFloat32Array()
	shade.resize(corner.size())
	for j in bh + 1: for i in kw:
		var r := 0.0
		var gr := 0.0
		var b := 0.0
		var n := 0
		for k: int in [j * cw + i, j * cw + i + 1, (j + 1) * cw + i, (j + 1) * cw + i + 1]:
			if soft[k]:
				var c := cols[k]
				r += c.r; gr += c.g; b += c.b
				n += 1
		var at := j * kw + i
		if n > 0: corner[at] = Color(r / n, gr / n, b / n)
		var x := box.position.x + i
		var z := box.position.y + j
		var v := z * vw + x
		var hw := map.heights[v - 1] if x > 0 else map.heights[v]
		var he := map.heights[v + 1] if x < MapData.W else map.heights[v]
		var hn := map.heights[v - vw] if z > 0 else map.heights[v]
		var hs := map.heights[v + vw] if z < MapData.H else map.heights[v]
		norm[at] = Vector3(hw - he, 2.0, hn - hs).normalized()
		# Ground is a little darker next to solid things.
		var solid := 0
		for q: Vector2i in [Vector2i(x - 1, z - 1), Vector2i(x, z - 1), Vector2i(x - 1, z), Vector2i(x, z)]:
			if map.inside(q.x, q.y) and map.blocked[q.y * MapData.W + q.x]: solid += 1
		shade[at] = 1.0 - 0.055 * solid
	var verts := PackedVector3Array()
	var colours := PackedColorArray()
	var normals := PackedVector3Array()
	var index := PackedInt32Array()
	for j in bh: for i in bw:
		var x := box.position.x + i
		var z := box.position.y + j
		if not map.inside(x, z): continue
		var t := map.g(x, z)
		if t == MapData.T.VOID or (t == MapData.T.WATER and _deep(x, z)): continue
		if zone > 0 and map.zone_ids[z * MapData.W + x] != zone: continue
		var v := z * vw + x
		var a := j * kw + i
		var n := verts.size()
		var ha := map.heights[v]
		var hb := map.heights[v + 1]
		var hc := map.heights[v + vw + 1]
		var hd := map.heights[v + vw]
		verts.append(Vector3(i, ha, j)); verts.append(Vector3(i + 1, hb, j)); verts.append(Vector3(i + 1, hc, j + 1)); verts.append(Vector3(i, hd, j + 1))
		var own := cols[(j + 1) * cw + i + 1]
		for k: int in [a, a + 1, a + kw + 1, a + kw]:
			normals.append(norm[k])
			var c := own if hard[t] else corner[k]
			colours.append(Color(c.r * shade[k], c.g * shade[k], c.b * shade[k]))
		# The square is folded along the flatter diagonal.
		if absf(ha - hc) <= absf(hb - hd): index.append_array(PackedInt32Array([n, n + 1, n + 2, n, n + 2, n + 3]))
		else: index.append_array(PackedInt32Array([n, n + 1, n + 3, n + 1, n + 2, n + 3]))
	if verts.is_empty(): return null
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_COLOR] = colours
	arr[Mesh.ARRAY_NORMAL] = normals
	arr[Mesh.ARRAY_INDEX] = index
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	m.surface_set_material(0, Models.base_material())
	return m

func _tile_color(x: int, z: int, t: int) -> Color:
	var c := Color(MapData.COLORS[t if t != MapData.T.WATER and t != MapData.T.DOCK else MapData.T.SAND])
	if t == MapData.T.WATER or t == MapData.T.DOCK: c = Color("#8d7f58")
	var h := fposmod(sin(x * 12.9898 + z * 78.233) * 43758.5453, 1.0)
	return c.lightened(h * 0.05) if h > 0.5 else c.darkened((0.5 - h) * 0.12)

## Water with no land close by. The sea bed is not drawn there.
func _deep(x: int, z: int) -> bool:
	for d: Array in [[-2, 0], [2, 0], [0, -2], [0, 2], [-1, -1], [1, -1], [-1, 1], [1, 1]]:
		if map.inside(x + d[0], z + d[1]) and z + d[1] < MapData.SURFACE_H and map.g(x + d[0], z + d[1]) != MapData.T.WATER: return false
	return true

const SMALL := ["grass_tuft", "flowers", "bush"]

## All the scenery of a chunk, joined into one or two meshes so it costs almost nothing to draw.
func _decor(node: Node3D, key: int, origin: Vector3) -> void:
	var lists: Dictionary = map.chunks.get(key, {})
	if lists.is_empty(): return
	var tools: Dictionary = {}
	for model: String in lists:
		var mesh := Models.prop(model)
		var rows: PackedFloat32Array = lists[model]
		for s in mesh.get_surface_count():
			var mat := mesh.surface_get_material(s)
			var plain := mat == Models.base_material()
			var group := ("small" if model in SMALL else "big") if plain else "glow"
			if not tools.has(group):
				tools[group] = SurfaceTool.new()
				tools[group].begin(Mesh.PRIMITIVE_TRIANGLES)
			var st: SurfaceTool = tools[group]
			for i in range(0, rows.size(), 5):
				st.append_from(mesh, s, Transform3D(Basis(Vector3.UP, rows[i + 3]).scaled(Vector3.ONE * rows[i + 4]), Vector3(rows[i], rows[i + 1], rows[i + 2]) - origin))
	for group: String in tools:
		var mi := MeshInstance3D.new()
		mi.mesh = tools[group].commit()
		mi.material_override = Models.base_material() if group != "glow" else Models.tinted(Color("#a8d8e8"), true)
		mi.position = origin
		mi.visibility_range_end = 46.0 if group == "small" else 0.0
		node.add_child(mi)

# ---------------------------------------------------------------- buildings
## Adds a building's roof and its upper floors.
func _show_building(node: Node3D, r: Dictionary) -> void:
	var top := MeshInstance3D.new()
	if r.kind != "flat":
		top.mesh = _roof_mesh(r)
		top.material_override = Models.base_material()
	node.add_child(top)
	var floors: Array[Node3D] = []
	for f: int in r.floors:
		var z: Dictionary = map.zones[f - 1]
		var fl := Node3D.new()
		var mesh := ground_mesh(z.rect, f)
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.position = Vector3(z.rect.position.x, 0.03, z.rect.position.y) + z.off
		fl.add_child(mi)
		_decor(fl, f << 20, Vector3(z.rect.position.x, 0, z.rect.position.y))
		for c in fl.get_children(): if c != mi: c.position += z.off
		node.add_child(fl)
		_live[f << 20] = fl
		for o: WorldObject in _by_chunk.get(f << 20, []): fl.add_child(o); o.wake()
		floors.append(fl)
	node.set_meta("buildings", node.get_meta("buildings", []) + [{"rect": Rect2i(r.x, r.z, r.w, r.h), "roof": top, "floors": floors, "ids": r.floors, "high": MapData.STOREY * int(r.storeys)}])

func _roof_mesh(r: Dictionary) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var col := Color(r.color)
	var o := 0.35
	var x0: float = r.x - o
	var x1: float = r.x + r.w + o
	var z0: float = r.z - o
	var z1: float = r.z + r.h + o
	var y0: float = map.height(r.x + r.w / 2.0, r.z + r.h / 2.0) + MapData.STOREY * int(r.storeys) - 0.04
	var span := minf(x1 - x0, z1 - z0)
	var y1 := y0 + minf(span * 0.42, 3.4)
	var quad := func(a: Vector3, b: Vector3, c: Vector3, d: Vector3, tint: float) -> void:
		# Rows of tiles, each a slightly different shade.
		var rows := 5
		for i in rows:
			var f0 := float(i) / rows
			var f1 := float(i + 1) / rows
			var cc := (col.darkened(tint + 0.05 * (i % 2)))
			var q := [a.lerp(d, f0), b.lerp(c, f0), b.lerp(c, f1), a.lerp(d, f1)]
			var n: Vector3 = (q[2] - q[0]).cross(q[1] - q[0]).normalized()
			if n.y < 0: n = -n
			for k: int in [0, 1, 2, 0, 2, 3]:
				st.set_color(cc); st.set_normal(n); st.add_vertex(q[k])
	if x1 - x0 >= z1 - z0:
		var m := (z0 + z1) / 2.0
		var i := span * 0.3
		quad.call(Vector3(x0, y0, z1), Vector3(x1, y0, z1), Vector3(x1 - i, y1, m), Vector3(x0 + i, y1, m), 0.0)
		quad.call(Vector3(x1, y0, z0), Vector3(x0, y0, z0), Vector3(x0 + i, y1, m), Vector3(x1 - i, y1, m), 0.12)
		quad.call(Vector3(x0, y0, z0), Vector3(x0, y0, z1), Vector3(x0 + i, y1, m), Vector3(x0 + i, y1, m), 0.18)
		quad.call(Vector3(x1, y0, z1), Vector3(x1, y0, z0), Vector3(x1 - i, y1, m), Vector3(x1 - i, y1, m), 0.06)
	else:
		var m := (x0 + x1) / 2.0
		var i := span * 0.3
		quad.call(Vector3(x1, y0, z1), Vector3(x1, y0, z0), Vector3(m, y1, z0 + i), Vector3(m, y1, z1 - i), 0.0)
		quad.call(Vector3(x0, y0, z0), Vector3(x0, y0, z1), Vector3(m, y1, z1 - i), Vector3(m, y1, z0 + i), 0.12)
		quad.call(Vector3(x0, y0, z1), Vector3(x1, y0, z1), Vector3(m, y1, z1 - i), Vector3(m, y1, z1 - i), 0.06)
		quad.call(Vector3(x1, y0, z0), Vector3(x0, y0, z0), Vector3(m, y1, z0 + i), Vector3(m, y1, z0 + i), 0.18)
	return st.commit()

## Hides roofs and upper floors that are over the player, or between the player and the camera.
func update_roofs(cam: Vector3) -> void:
	var p := player.position + Vector3(0, 1.0, 0)
	var here := map.zone_at(player.tile)
	for node: Node3D in _live.values():
		if not node.has_meta("buildings"): continue
		for b: Dictionary in node.get_meta("buildings"):
			var q: Rect2i = b.rect
			var show := 99
			if q.has_point(player.tile): show = 1
			elif not here.is_empty() and here.kind == "up" and here.base == q: show = int(here.level) + 1
			elif AABB(Vector3(q.position.x - 0.3, 0.6, q.position.y - 0.3), Vector3(q.size.x + 0.6, b.high + 1.2, q.size.y + 0.6)).intersects_segment(cam, p) != null: show = 1
			b.roof.visible = b.floors.size() + 1 < show
			for i in b.floors.size(): b.floors[i].visible = i + 1 < show

# ---------------------------------------------------------------- objects and people
func _add_object(d: Dictionary) -> WorldObject:
	var o := WorldObject.new()
	o.setup(d)
	o.position = map.world_pos(o.tile.x + o.size.x / 2.0, o.tile.y + o.size.y / 2.0)
	if o.id.begins_with("fish_"): o.position.y = -0.7
	if o.def.sea: o.position.y = -0.32
	objects.append(o)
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

## Objects that are only there at certain times: their row in OBJECTS has "if", a function that returns true while they are there.
## With "gate" set as well, the way is blocked while the object stands there.
var _conditional: Array[WorldObject] = []
func refresh_conditions() -> void:
	for o in _conditional:
		if not is_instance_valid(o): continue
		o.visible = WorldObject.row(o.id)["if"].call()
		if WorldObject.row(o.id).get("gate", false):
			for j in o.size.y: for i in o.size.x: set_open(o.tile + Vector2i(i, j), not o.visible)

func object_at(t: Vector2i) -> WorldObject: return object_tiles.get(t)

## Objects that change by themselves ask to be ticked.
func watch(o: WorldObject) -> void: _ticking[o] = true

func remove_object(o: WorldObject) -> void:
	objects.erase(o)
	object_tiles.erase(o.tile)
	_by_chunk[o.chunk].erase(o)
	_ticking.erase(o)
	o.queue_free()

func spawn_fire(t: Vector2i, ticks: int) -> void:
	var o := _add_object({"id": "fire", "x": t.x, "z": t.y, "rot": 0})
	o.life = ticks
	watch(o)

func _add_npc(id: String, t: Vector2i, wander: int) -> Npc:
	var n := Npc.new()
	if is_blocked(t):
		for d: Vector2i in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(2, 0), Vector2i(0, 2)]:
			if not is_blocked(t + d): t += d; break
	n.setup(id, t, wander)
	npcs.append(n)
	return n

func remove_npc(n: Npc) -> void:
	npcs.erase(n)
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
func _wake() -> void:
	var here := map.below(player.tile)
	var realm := _realm(player.tile)
	for n in npcs:
		var d := n.tile + n.shift - here
		var near := absi(d.x) < 44 and absi(d.y) < 44 and n.realm == realm
		if near and (n.def.has("if") or not n.awake):
			var here_now := n.present() or n.temp
			if here_now and not n.awake: n.wake(depths if realm else surface)
			elif not here_now and n.awake: n.sleep()
		elif n.awake and not near and (absi(d.x) > 50 or absi(d.y) > 50 or n.realm != realm): n.sleep()

## True if both tiles are on the same floor or in the same cave.
func same_floor(a: Vector2i, b: Vector2i) -> bool: return map.zone_ids[map.idx(a.x, a.y)] == map.zone_ids[map.idx(b.x, b.y)]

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

func tick() -> void:
	Game.ticks += 1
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
		if n.dead or n.target != null or n.awake: n.tick()
	for o: WorldObject in _ticking.keys():
		if not is_instance_valid(o): _ticking.erase(o); continue
		o.tick()
		if is_instance_valid(o) and not o.needs_tick(): _ticking.erase(o)
	for g: GroundItem in ground_items.duplicate():
		g.life -= 1
		if g.life <= 0: remove_ground(g)
	Hazard.tick()
	Packs.tick()
	_player_upkeep()
	region_check()
	if Game.ticks % 50 == 0 and Game.hud.main.playing: Game.save_game()
	if Game.ticks % 30 == 0: Game.hud.windows.restock()

func _process(_delta: float) -> void: stream()

## Objects and people that are not being drawn are not part of the scene, so they are freed by hand.
func _exit_tree() -> void:
	for e: Node in objects + npcs: if is_instance_valid(e) and e.get_parent() == null: e.free()

func _player_upkeep() -> void:
	if Game.ticks % (50 if Game.active_prayers.has("rapid_heal") else 100) == 0 and Game.hp < Game.max_hp() and not player.dying: Game.heal(1)
	if Game.ticks % 100 == 0:
		for s: String in DB.SKILLS: if int(Game.boosts[s]) != 0: Game.boosts[s] = int(Game.boosts[s]) - signi(int(Game.boosts[s]))
		Game.stats_changed.emit()
	if not Game.active_prayers.is_empty():
		var d := 0.0
		for p: String in Game.active_prayers: d += float(DB.prayer(p).drain)
		Game.prayer_points = maxf(0.0, Game.prayer_points - d / 100.0 / (1.0 + Game.bonus("prayer") / 30.0))
		if Game.prayer_points <= 0.0:
			Game.active_prayers.clear()
			Game.say("Your prayers falter. An altar will set you right.")
			Sfx.play("prayer_off")
			Game.prayers_changed.emit()
		Game.stats_changed.emit()
	Exchange.tick()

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
		for a in map.areas: if a.rect.has_point(here) and a.climate != "" and a.rect.get_area() <= (best.rect.get_area() if not best.is_empty() else 1 << 30): look = a.climate
		if small != area:
			area = small
			if not small.is_empty(): Packs.entered(small.name); Game.note("visit", small.name)
	if Game.aboard: track = "sea"
	set_climate(look, at_once)
	Sfx.music(track)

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
	var mi := MeshInstance3D.new()
	if magic:
		var s := SphereMesh.new()
		s.radius = 0.16; s.height = 0.32; s.radial_segments = 6; s.rings = 3
		mi.mesh = s
		mi.material_override = Models.tinted(col, true)
	else:
		mi.mesh = Models.item("arrow_shaft")
		mi.scale = Vector3.ONE * 0.7
	effects.add_child(mi)
	var from := a.position + Vector3(0, 1.2, 0)
	mi.position = from
	var tw := mi.create_tween()
	tw.tween_method(func(k: float) -> void:
		if not is_instance_valid(b): return
		var to := b.center() + Vector3(0, b.pick_height * 0.5, 0)
		var p := from.lerp(to, k) + Vector3(0, sin(k * PI) * 0.5, 0)
		if not magic and p.distance_to(mi.position) > 0.01:
			mi.look_at_from_position(p, p + (p - mi.position), Vector3(0.01, 1, 0)); mi.rotate_object_local(Vector3.RIGHT, -PI / 2)
		mi.position = p, 0.0, 1.0, ticks * DB.TICK)
	tw.tween_callback(func() -> void:
		if magic: burst(mi.position, col)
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

## Moves the player over an obstacle.
func glide(p: Player, to: Vector2i, ticks: int, anim: String) -> void:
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
		p.face(p.position + (end - from))
		p.position = from.lerp(end, k) + Vector3(0, sin(k * PI) * lift, 0), 0.0, 1.0, ticks * DB.TICK)

func show_marker(p: Vector3) -> void: Game.hud.overlay.click_marker(p)
