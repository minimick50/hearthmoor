class_name Hazard
extends RefCounted
## Attacks that mark the ground first, so the player can step out of the way. Bosses use these.

static var live: Array[Dictionary] = []

## Marks tiles, then hits the player if they are still standing on one after `delay` ticks.
## after: called with true if it hit. col is the colour of the marks.
static func strike(tiles: Array, delay: int, lo: int, hi: int, col := "#ff4020", after := Callable()) -> void:
	var h := {"tiles": tiles, "at": Game.ticks + delay, "end": Game.ticks + delay, "lo": lo, "hi": hi, "col": col, "after": after, "every": 0}
	_add(h)

## Marks tiles that hurt anyone standing on them, every `every` ticks, for `ticks` ticks.
static func pool(tiles: Array, ticks: int, lo: int, hi: int, col := "#7fbf30", every := 1) -> void:
	_add({"tiles": tiles, "at": Game.ticks + 1, "end": Game.ticks + ticks, "lo": lo, "hi": hi, "col": col, "after": Callable(), "every": every})

static func _add(h: Dictionary) -> void:
	h["nodes"] = []
	if DisplayServer.get_name() != "headless":
		for t: Vector2i in h.tiles:
			var mi := MeshInstance3D.new()
			var q := PlaneMesh.new()
			q.size = Vector2(0.92, 0.92)
			mi.mesh = q
			mi.material_override = Models.see_through(Color(h.col), 0.55)
			Game.world.effects.add_child(mi)
			mi.position = Game.world.map.world_pos(t.x + 0.5, t.y + 0.5) + Vector3(0, 0.05, 0)
			# At sea the marks lie on the water.
			if Game.aboard: mi.position.y = -0.26
			h.nodes.append(mi)
	live.append(h)
	Company.marks(h)

static func tick() -> void:
	for h: Dictionary in live.duplicate():
		if Game.ticks < int(h.at): continue
		var p: Player = Game.player
		var hit: bool = p.tile in h.tiles and not p.dying
		if hit: p.hurt(randi_range(h.lo, h.hi))
		if h.after.is_valid(): h.after.call(hit)
		if int(h.every) > 0 and Game.ticks < int(h.end): h.at = Game.ticks + int(h.every)
		else: _end(h)

static func _end(h: Dictionary) -> void:
	for n: Node3D in h.nodes: if is_instance_valid(n): n.queue_free()
	live.erase(h)

static func clear() -> void:
	Company.unmarked()
	for h: Dictionary in live.duplicate(): _end(h)

# ---------------------------------------------------------------- shapes
## Tiles within `r` of a tile. ring: only the outer edge.
static func around(c: Vector2i, r: int, ring := false) -> Array:
	var out: Array = []
	for j in range(-r, r + 1): for i in range(-r, r + 1):
		if ring and maxi(absi(i), absi(j)) != r: continue
		if not Game.world.is_blocked(c + Vector2i(i, j)): out.append(c + Vector2i(i, j))
	return out

## A straight line of tiles from one towards another, `width` wide.
static func line(a: Vector2i, b: Vector2i, length: int, width := 1) -> Array:
	var out: Array = []
	var d := Vector2(b - a).normalized()
	# Half steps, so that a wide line at an angle has no holes in it.
	for k in range(2, length * 2 + 1):
		for w in width:
			var t := Vector2i((Vector2(a) + d * k * 0.5 + Vector2(-d.y, d.x) * (w - (width - 1) / 2.0)).round())
			if not t in out and not Game.world.is_blocked(t): out.append(t)
	return out

## `n` random open tiles within `r` of a tile.
static func random(c: Vector2i, r: int, n: int) -> Array:
	var l := around(c, r)
	l.shuffle()
	return l.slice(0, n)
