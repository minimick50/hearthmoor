extends RefCounted
## Oriel Vane, when the great lens looks through her. A look down a straight line, splinters round your feet, and twice she looks at everything at once.
const Map := preload("map.gd")
const SCREENS := [[8, 9], [20, 9], [8, 19], [20, 19]]

static var npc: Npc
static var looked := false
static var _began := 0
static var _big := 0
## While she looks at everything: the tick it lands on, and the tiles that are safe.
static var gaze_at := -1
static var safe: Array = []
static var _nodes: Array = []

static func fighting() -> bool: return is_instance_valid(npc) and not npc.dead
static func arena() -> Rect2i:
	for z in Game.world.map.zones: if z.name == Map.floor_name(9): return z.rect
	return Rect2i()
static func spot(x: int, z: int) -> Vector2i: return arena().position + Vector2i(x, z)

static func reset() -> void:
	npc = null
	gaze_at = -1
	safe = []
	_nodes = []

static func rise() -> void:
	if fighting(): return
	npc = Game.world._add_npc("glass_oriel_boss", spot(14, 8), 6)
	npc.temp = true
	looked = false
	_began = Game.ticks
	_big = 0
	gaze_at = -1
	Game.world._wake()
	npc.target = Game.player
	npc.attack_cd = 4
	npc.say("OH. THERE YOU ARE.", 4.0)
	Sfx.play("magic")
	Game.say("The great lens turns round in its ring. It looks through her, and then at you.", Color("#7f0000"))

static func tick() -> void:
	if not is_instance_valid(npc) or npc.dead: return
	if arena().has_point(Game.player.tile) and not Game.player.dying: return
	dismiss()
	Game.say("Behind you something large and round goes back to sleep.")

static func dismiss() -> void:
	Hazard.clear()
	unmark()
	gaze_at = -1
	if is_instance_valid(npc): Game.world.remove_npc(npc)
	npc = null

## Paints tiles that are not an attack.
static func mark(tiles: Array, col: String) -> void:
	unmark()
	if DisplayServer.get_name() == "headless": return
	for t: Vector2i in tiles:
		var mi := MeshInstance3D.new()
		var q := PlaneMesh.new()
		q.size = Vector2(0.94, 0.94)
		mi.mesh = q
		mi.material_override = Models.see_through(Color(col), 0.6)
		Game.world.effects.add_child(mi)
		mi.position = Game.world.map.world_pos(t.x + 0.5, t.y + 0.5) + Vector3(0, 0.06, 0)
		_nodes.append(mi)

static func unmark() -> void:
	for n: Variant in _nodes: if is_instance_valid(n): n.queue_free()
	_nodes = []

## Where a screen is between you and the lens.
static func behind() -> Array:
	var out: Array = []
	for s: Array in SCREENS: for z in [1, 2]: for x in [-1, 0, 1]:
		var t := spot(s[0] + x, s[1] + z)
		if not Game.world.is_blocked(t): out.append(t)
	return out

static func brain(n: Npc) -> bool:
	if gaze_at >= 0:
		if Game.ticks < gaze_at: return true
		gaze_at = -1
		var hid: bool = Game.player.tile in safe
		unmark()
		Sfx.play("magic")
		if DisplayServer.get_name() != "headless": Fx.column(Game.world.effects, n.position, Color("#c8f4ff"))
		if hid: Game.say("The light goes past on both sides. The screen is a good deal shinier than it was.")
		else: looked = true; Game.player.hurt(randi_range(30, 38)); Game.say("She looks at you, and for a moment you are very, very clear.", Color("#7f0000"))
		n.attack_cd = 4
		return true
	if n.hp < n.max_hp * (2 - _big) / 3 and _big < 2:
		_big += 1
		Hazard.clear()
		safe = behind()
		gaze_at = Game.ticks + 9
		mark(safe, "#50e090")
		n.say("LET ME SEE ALL OF IT.", 5.0)
		n.play("cast", 2.0)
		Sfx.play("bell", 1.6)
		Game.say("She is going to look at everything! Get behind a screen.", Color("#7f0000"))
		return true
	var beat := (Game.ticks - _began) % 18
	if beat == 6:
		n.say("LOOK.")
		n.play("cast", 1.0)
		var line := Hazard.line(n.tile, Game.player.tile, 18, 3).filter(func(t: Vector2i) -> bool: return arena().has_point(t))
		if not Game.player.tile in line: line.append(Game.player.tile)
		Hazard.strike(line, 3, 16, 26, "#fff0a0", func(hit: bool) -> void: if hit: looked = true)
		n.attack_cd = 5
		return true
	if beat == 15:
		n.play("cast", 0.8)
		Sfx.play("splashspell")
		var bits := Hazard.random(Game.player.tile, 3, 16)
		if not Game.player.tile in bits: bits.append(Game.player.tile)
		Hazard.strike(bits, 3, 9, 16, "#80d8f0")
		n.attack_cd = 4
		return true
	return false

static func beaten() -> void:
	Hazard.clear()
	unmark()
	gaze_at = -1
	var secs := int((Game.ticks - _began) * DB.TICK)
	var best := int(Game.flags.get("glass_oriel_best", 0))
	if best == 0 or secs < best: Game.flags["glass_oriel_best"] = secs
	Game.say("The lens shuts. That took %d:%02d. Your best is %d:%02d." % [secs / 60, secs % 60, int(Game.flags.glass_oriel_best) / 60, int(Game.flags.glass_oriel_best) % 60])
	if not looked: Game.note("kill", "glass_oriel_unseen"); Game.say("She did not once catch you looking.", Color("#7f0000"))
	if Quest.at("oriel", 4): Quest.to("oriel", 5)
