extends RefCounted
## The sun mirrors in front of the tomb. Light goes east from the sunstone, and every mirror turns it a corner.

const Map := preload("map.gd")
static var _beam: Array[Node3D] = []

static func turned(n: int) -> bool: return int(Game.flags.get("sands_mirrors", 0)) & (1 << n) != 0

## Every tile the light passes, in order. The last one is where it stops.
static func path() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var at := Map.SUN
	var d := Vector2i(1, 0)
	for i in 80:
		at += d
		out.append(at)
		if at == Map.LIT or at.x < 155 or at.x > 179 or at.y < 44 or at.y > 55: break
		if [at.x, at.y] in Map.PILLARS: break
		var m := Map.MIRRORS.find([at.x, at.y])
		if m < 0: continue
		# A mirror stands like / until it is turned, and then like \.
		d = Vector2i(d.y, d.x) if turned(m) else Vector2i(-d.y, -d.x)
	return out

static func lit() -> bool: return path().back() == Map.LIT

static func turn(n: int) -> void:
	Game.flags["sands_mirrors"] = int(Game.flags.get("sands_mirrors", 0)) ^ (1 << n)
	Sfx.play("click")
	show()

static func ready_to_turn() -> bool: return Quest.stage("sunset") >= 4

## Turns the models the right way and draws the light.
static func show() -> void:
	for o in Game.world.objects:
		if o.id == "sun_mirror": o.rotation.y = deg_to_rad(-45.0 if turned(o.data.n) else 45.0)
		elif o.id == "tomb_door": o.set_model("sands_tombdoor_open" if Quest.stage("sunset") >= 5 else "sands_tombdoor")
	for n in _beam: if is_instance_valid(n): n.queue_free()
	_beam.clear()
	if not ready_to_turn() or DisplayServer.get_name() == "headless": return
	var last := Map.SUN
	var from := Map.SUN
	var way := path()
	for i in way.size():
		var t := way[i]
		var bends := i == way.size() - 1 or way[i + 1] - t != t - last
		if bends: _ray(from, t); from = t
		last = t

static func _ray(a: Vector2i, b: Vector2i) -> void:
	var map: MapData = Game.world.map
	var p := map.world_pos(Map.AT.x + a.x + 0.5, Map.AT.y + a.y + 0.5) + Vector3(0, 1.42, 0)
	var q := map.world_pos(Map.AT.x + b.x + 0.5, Map.AT.y + b.y + 0.5) + Vector3(0, 1.42, 0)
	for w: Array in [[0.10, "#fffbe0", 0.95], [0.34, "#ffe28a", 0.28]]:
		var mi := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(absf(q.x - p.x) + float(w[0]), w[0], absf(q.z - p.z) + float(w[0]))
		mi.mesh = box
		mi.material_override = Models.see_through(Color(w[1]), w[2])
		Game.world.effects.add_child(mi)
		mi.position = (p + q) / 2.0
		_beam.append(mi)
