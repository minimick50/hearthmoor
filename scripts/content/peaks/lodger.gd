extends RefCounted
## The Top Room, and the fight with the Lodger. He has three things: creaking floorboards, a heating system with one working stove, and draughts.
const Map := preload("map.gd")
const T := MapData.T
const WARM_REACH := 3.1
static var _him: Npc
static var _calm: Npc
static var _clock := 0
static var _called := 0
static var _stove := -1
static var _touched := false

static func reset() -> void:
	_him = null
	_calm = null
	_clock = 0
	_stove = -1

static func room() -> Rect2i:
	for z in Game.world.map.zones: if z.name == "The Top Room": return z.rect
	return Rect2i()
static func way_in() -> Vector2i: return room().position + Vector2i(13, 19)
static func fighting() -> bool: return is_instance_valid(_him) and not _him.dead
static func inside() -> bool: return room().has_point(Game.player.tile)

static func enter() -> void:
	Game.hud.fade()
	# A teleport closes conversations, except in a scene. This one goes on inside.
	var was := Scene.playing
	Scene.playing = true
	Game.player.teleport(way_in())
	Scene.playing = was
	_lamps(-1)

static func begin() -> void:
	if fighting(): return
	if is_instance_valid(_calm): Game.world.remove_npc(_calm)
	_calm = null
	_him = Game.world._add_npc("lodger", room().position + Vector2i(12, 10), 6)
	_him.temp = true
	_clock = 0
	_called = 0
	_touched = false
	Game.world._wake()
	_him.target = Game.player
	_him.attack_cd = 5
	_him.say("WIPE YOUR FEET.", 3.5)
	Sfx.play("wind")

## Him on his own bed, with nothing left to shout about.
static func sit() -> void:
	if is_instance_valid(_calm): return
	_calm = Game.world._add_npc("lodger_calm", room().position + Vector2i(9, 6), 0)
	_calm.temp = true
	Game.world._wake()

static func tick() -> void:
	if inside() and not Game.player.dying: return
	if is_instance_valid(_him):
		if not _him.dead: Game.say("Behind you the door closes, quite politely.")
		_away()
	if is_instance_valid(_calm): Game.world.remove_npc(_calm); _calm = null

static func _away() -> void:
	Hazard.clear()
	for n in Game.world.npcs.duplicate(): if n.id == "draught" or n == _him: Game.world.remove_npc(n)
	_him = null
	_lamps(-1)

static func _lamps(lit: int) -> void:
	_stove = lit
	for o in Game.world.objects: if o.id == "room_stove": o.set_model("stove_lit" if int(o.data.n) == lit else "stove_cold")

static func stove_at(i: int) -> Vector2i: return room().position + Vector2i(Map.STOVES[i][0], Map.STOVES[i][1])

static func floor_tiles() -> Array:
	var out: Array = []
	var r := room()
	for z in range(3, 21): for x in range(3, 23): if not Game.world.is_blocked(r.position + Vector2i(x, z)): out.append(r.position + Vector2i(x, z))
	return out

static func _bite(lo: int, hi: int) -> Array: return [int(lo * 0.75), int(hi * 0.75)] if load("res://scripts/content/peaks/peaks.gd").warm() else [lo, hi]

static func brain(n: Npc) -> bool:
	_clock += 1
	var hit := func(h: bool) -> void: if h: _touched = true
	if n.hp < n.max_hp * (2 - _called) / 3 and _called < 2:
		_called += 1
		n.say("MIND THE GAP UNDER THE DOOR.", 3.0)
		Sfx.play("wind")
		for d: Vector2i in [Vector2i(-6, 5), Vector2i(7, 5)]:
			var g := Game.world._add_npc("draught", n.tile + d if not Game.world.is_blocked(n.tile + d) else Game.player.tile, 8)
			g.temp = true
			g.target = Game.player
		Game.world._wake()
		return true
	match _clock % 40:
		10:
			# Two boards on, two boards off, and then the other way round.
			n.say("THAT BOARD CREAKS.")
			n.play("attack", 0.8)
			Sfx.play("saw", 0.7)
			var r := room()
			var turn := randi() % 2
			for k in 2:
				var mine := floor_tiles().filter(func(t: Vector2i) -> bool: return ((t.x - r.position.x) / 2 + k + turn) % 2 == 0)
				Game.world.later(k * 4, func() -> void: if is_instance_valid(n) and not n.dead: Hazard.strike(mine, 3, 15, 24, "#8fd0f0", hit))
			n.attack_cd = 6
			return true
		24:
			var pick := randi() % Map.STOVES.size()
			if pick == _stove: pick = (pick + 1) % Map.STOVES.size()
			_lamps(pick)
			var warm := stove_at(pick)
			n.say("THE HEATING'S GONE AGAIN.", 4.0)
			n.play("attack", 1.0)
			Sfx.play("fire")
			Game.say("Three stoves go out. One comes on. Get close to it!", Color("#1a3a8a"))
			var b := _bite(32, 44)
			Hazard.strike(floor_tiles().filter(func(t: Vector2i) -> bool: return Vector2(t - warm).length() > WARM_REACH), 11, b[0], b[1], "#d8f0ff", func(h: bool) -> void:
				if h: _touched = true; Game.say("The cold goes straight through you and out the other side.")
				Sfx.play("wind")
				if is_instance_valid(n): _lamps(-1))
			n.attack_cd = 7
			return true
	return false

## Returns true if it was him.
static func killed(n: Npc) -> bool:
	if n != _him: return false
	Hazard.clear()
	_lamps(-1)
	for r in Game.world.npcs.duplicate(): if r.id == "draught": Game.world.remove_npc(r)
	if not _touched: Game.note("kill", "lodger_clean"); Game.say("Not one creak, and never cold. He looks impressed.", Color("#7f0000"))
	return true
