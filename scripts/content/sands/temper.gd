extends RefCounted
## The King's Temper: he never lost it, he kept it. The hands of a clock sweep across the floor, and sand falls where you stand.
## Water cools it down, which is what he went out for in the first place.

static var foe: Npc
static var touched := false
static var _called := 0
static var _wet := 0
const HAND := "#ffb030"
const SAND := "#e0603a"

static func hall() -> Rect2i:
	for z in Game.world.map.zones: if z.name == "The Waiting City": return Rect2i(z.rect.position + Vector2i(27, 2), Vector2i(22, 14))
	return Rect2i()

static func here() -> bool: return is_instance_valid(foe) and not foe.dead

static func rise() -> void:
	if here(): return
	foe = Game.world._add_npc("kings_temper", hall().position + Vector2i(9, 5), 5)
	foe.temp = true
	touched = false
	_called = 0
	_wet = 0
	Game.world._wake()
	foe.target = Game.player
	foe.attack_cd = 4
	foe.say("FOUR HUNDRED YEARS.", 4.0)
	Sfx.play("wind")
	Game.say("Behind the chair something very large stands up. It has been sat on for four hundred years, and it is not pleased.", Color("#7f0000"))

static func dismiss() -> void:
	Hazard.clear()
	for n in Game.world.npcs.duplicate(): if n.id == "queue_servant" or n == foe: Game.world.remove_npc(n)
	foe = null

static func tick() -> void:
	if not here() or hall().grow(1).has_point(Game.player.tile) and not Game.player.dying: return
	dismiss()
	Game.say("Behind you something large sits down again, slowly, on purpose.")

static func _spot(c: Vector2i, r: float) -> Array:
	var out: Array = []
	for z in range(-3, 4): for x in range(-3, 4): if Vector2(x, z).length() <= r and not Game.world.is_blocked(c + Vector2i(x, z)): out.append(c + Vector2i(x, z))
	return out

## One moment of the clock: the long hand, and the short hand behind it.
static func hands(c: Vector2i, a: float) -> Array:
	var out := Hazard.line(c, c + Vector2i((Vector2(cos(a), sin(a)) * 40.0).round()), 14, 2)
	for t: Vector2i in Hazard.line(c, c - Vector2i((Vector2(cos(a), sin(a)) * 40.0).round()), 6, 3): if not t in out: out.append(t)
	return out

static func brain(n: Npc) -> bool:
	var hit := func(h: bool) -> void: if h: touched = true
	var c := n.center_tile()
	if _wet > 0: _wet -= 1
	if n.hp < n.max_hp * (2 - _called) / 3 and _called < 2:
		_called += 1
		n.say("NEXT!", 3.0)
		Sfx.play("bell")
		for d: Vector2i in [Vector2i(-6, 3), Vector2i(6, 3)]:
			var t := c + d
			if Game.world.is_blocked(t) or not hall().has_point(t): t = Game.player.tile + Vector2i(1, 0)
			var s := Game.world._add_npc("queue_servant", t, 6)
			s.temp = true
			s.target = Game.player
		Game.world._wake()
		return true
	if Game.ticks % 24 == 0:
		# The hands start beside the player and sweep towards or away from them.
		var to := Vector2(Game.player.tile - c)
		var way := 1.0 if randf() < 0.5 else -1.0
		var from := to.angle() - way * PI / 4.0
		n.say("LOOK AT THE TIME.", 3.0)
		n.play("two_slash", 1.2)
		for k in 4: Game.world.later(k * 2 + (1 if k > 0 else 0), func() -> void:
			if not here(): return
			Sfx.play("click")
			Hazard.strike(hands(foe.center_tile(), from + way * k * PI / 4.0), 3 if k == 0 else 2, 6, 13, HAND, hit))
		n.attack_cd = 10
		return true
	if Game.ticks % 24 == 13:
		n.say("I. SAID. SHORTLY.", 3.0)
		n.play("cast", 1.0)
		for k in 3: Game.world.later(k * 2, func() -> void: if here(): Hazard.strike(_spot(Game.player.tile, 1.5), 3, 6, 12, SAND))
		n.attack_cd = 7
		return true
	return false

## A bucket of water over it.
static func cool(item: String) -> void:
	if not here(): return
	if _wet > 0: Game.say("It is still steaming from the last one. Give it a moment."); return
	Game.remove_item(item)
	Game.give("waterskin" if item == "waterskin_full" else "bucket")
	_wet = 24
	foe.stun = 4
	foe.hp = maxi(1, foe.hp - 12)
	Game.world.hitsplat(foe, 12)
	foe.say("...OH.", 3.0)
	Sfx.play("splashspell")
	if foe.awake: Game.world.burst(foe.position + Vector3(0, 1.6, 0), Color("#8fd0f0"), 18)
	Game.say("You throw the water over it. For a moment it cannot remember what it was angry about.")

static func fell(n: Npc) -> bool:
	if n != foe: return false
	Hazard.clear()
	for r in Game.world.npcs.duplicate(): if r.id == "queue_servant": Game.world.remove_npc(r)
	if not touched: Game.note("kill", "kings_temper_clean"); Game.say("Not one hand of the clock touched you.", Color("#7f0000"))
	if Goals.claimed("sands", "hard"): Game.world.drop_item("royal_clay", 2, n.center_tile())
	return true
