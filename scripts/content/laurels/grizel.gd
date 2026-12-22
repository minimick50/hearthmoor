extends RefCounted
## Grizelda. She breathes in a wide line, sweeps her tail, takes off and lands on you, and has the grandchildren over.
const Map := preload("map.gd")

static var _boss: Npc
static var _t := 0
static var _calls := 0
static var _kin: Array = []

static func out() -> bool: return is_instance_valid(_boss) and not _boss.dead
static func room() -> Rect2i:
	var p: Array = Game.world.map.plots[Map.PARLOUR]
	return Rect2i(p[0], p[1], p[2], p[3])
static func inside() -> bool: return room().has_point(Game.player.tile)

static func reset() -> void: _boss = null; _kin.clear()

static func start() -> void:
	if out(): return
	_t = 0
	_calls = 0
	_boss = Game.world._add_npc("la_boss", room().position + Vector2i(11, 9), 6)
	_boss.temp = true
	_boss.target = Game.player
	_boss.attack_cd = 5
	Game.world._wake()
	_boss.say("Mind the good rug.", 3.0)
	Sfx.jingle("new_place")

static func tick() -> void:
	if not out(): return
	if inside() and not Game.player.dying: return
	stop()
	Game.say("Behind you, somebody picks up her knitting.")

static func stop() -> void:
	Hazard.clear()
	for k: Variant in _kin: if is_instance_valid(k): Game.world.remove_npc(k)
	_kin.clear()
	if is_instance_valid(_boss) and not _boss.dead: Game.world.remove_npc(_boss)
	_boss = null
	Game.world._wake()

static func killed(n: Npc) -> bool:
	if n != _boss: return false
	n.say("Oh, WELL done, dear.")
	Hazard.clear()
	for k: Variant in _kin: if is_instance_valid(k) and not k.dead: Game.world.remove_npc(k)
	_kin.clear()
	Game.world.later(12, func() -> void: Game.world._wake())
	return true

static func _live(fn: Callable) -> Callable: return func() -> void: if out() and inside(): fn.call()

static func brain(n: Npc) -> bool:
	_t += 1
	var p: Player = Game.player
	var c := n.center_tile()
	if n.hp < n.max_hp * (2 - _calls) / 3 and _calls < 2:
		_calls += 1
		n.say("The little ones are here!", 3.0)
		for i in 2 + _calls:
			var k := Game.world._add_npc("la_kin", c + [Vector2i(-5, 2), Vector2i(5, 2), Vector2i(0, 5), Vector2i(-4, -3)][i], 8)
			k.temp = true
			k.target = p
			_kin.append(k)
		Game.world._wake()
		return true
	match _t % 34:
		7:
			n.say("Haaaaa...", 2.0)
			n.play("attack", 1.2)
			Hazard.strike(Hazard.line(c, p.tile, 13, 5), 4, 14, 26, "#ff7a20")
			n.attack_cd = 7
			return true
		17:
			n.say("Behind me, dear.", 2.0)
			Hazard.strike(Hazard.around(c, 3), 4, 12, 22, "#e0a040")
			n.attack_cd = 7
			return true
		25:
			# She goes up, her shadow follows you, and she comes down where you were a moment ago.
			n.say("Up we go.", 2.0)
			n.stun = 7
			for k in 3: Game.world.later(k * 2, _live(func() -> void: Hazard.strike(Hazard.around(p.tile, 1), 3, 10 + k * 3, 16 + k * 5, "#604040")))
			return true
	return false
