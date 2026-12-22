extends RefCounted
## One-Boot Bess, Jarl Hroald and the Ember Matriarch. Only one of them is ever about at a time.

static var _boss: Npc
static var _where := ""
static var _step := 0
static var noise := 0
## Ticks left in which a cooling draught works.
static var cool_until := -1

static func reset() -> void: _boss = null; _step = 0; noise = 0; cool_until = -1
static func out(id: String) -> bool: return is_instance_valid(_boss) and not _boss.dead and _boss.id == id
static func busy() -> bool: return is_instance_valid(_boss) and not _boss.dead
static func boss() -> Npc: return _boss
static func cooled() -> bool: return Game.ticks < cool_until

static func box(place: String) -> Rect2i:
	var p: Array = Game.world.map.plots[place]
	return Rect2i(p[0], p[1], p[2], p[3])
static func at(place: String, x: int, z: int) -> Vector2i: return box(place).position + Vector2i(x, z)
static func inside(place: String) -> bool: return box(place).has_point(Game.player.tile)

## Brings a boss out in one of the caves.
static func rise(id: String, place: String, x: int, z: int, words: String) -> void:
	if busy(): return
	_where = place
	_step = 0
	noise = 0
	_boss = Game.world._add_npc(id, at(place, x, z), 4)
	_boss.temp = true
	_boss.target = Game.player
	_boss.attack_cd = 4
	Game.world._wake()
	_boss.say(words, 4.0)
	Sfx.jingle("new_place")

## Leaving, or dying, ends the fight.
static func tick() -> void:
	if not busy() or inside(_where) and not Game.player.dying: return
	Hazard.clear()
	Game.world.remove_npc(_boss)
	_boss = null
	Game.world._wake()
	Game.say("Behind you, everything goes quiet again.")

static func killed(n: Npc) -> bool:
	if n != _boss: return false
	Hazard.clear()
	return true

## Heals the boss after a moment, unless the player lands a hit first.
static func _mend(n: Npc, by: int, wait: int, saved: String, spoiled: String) -> void:
	var had := n.hp
	Game.world.later(wait, func() -> void:
		if not is_instance_valid(n) or n.dead: return
		if n.hp < had: n.say(spoiled); return
		n.hp = mini(n.max_hp, n.hp + by)
		n.say(saved))

static func _cols(x: int, z: int, w: int, h: int) -> Array:
	var out_: Array = []
	for j in h: for i in w:
		var t := at(_where, x + i, z + j)
		if not Game.world.is_blocked(t): out_.append(t)
	return out_

## The sea comes over the side: left, middle, right, left. And under a third of her health she has a drink.
static func bess(n: Npc) -> bool:
	if n.hp < n.max_hp * 0.3 and _step < 3 and Game.ticks % 9 == 0:
		_step += 1
		n.say("One moment.")
		n.play("eat", 1.0)
		n.attack_cd = 5
		_mend(n, 20, 3, "Better.", "That was my good bottle!")
		return true
	if Game.ticks % 20 == 0:
		var side: int = [0, 1, 2, 0][(Game.ticks / 20) % 4]
		n.say(["Mind the left!", "Mind the middle!", "Mind the right!"][side])
		Sfx.play("splash")
		Hazard.strike(_cols([14, 19, 25][side], 7, [5, 6, 5][side], 10), 4, 8, 16, "#3f9ac8")
		return true
	if Game.ticks % 20 == 10:
		n.play("bow", 0.7)
		n.say("Have a boot!")
		Hazard.strike(Hazard.around(Game.player.tile, 1), 3, 6, 12, "#c9a23a")
		n.attack_cd = 4
		return true
	return false

## He hates noise. Spells, special attacks and eating all make some, and at five he roars. A board with frost on it keeps the sound out.
static func jarl(n: Npc) -> bool:
	if noise >= 5:
		noise = 0
		n.say("QUIET!", 3.0)
		n.play("cast", 1.0)
		Sfx.play("bell", 0.6)
		var bad: Array = []
		for t: Vector2i in Hazard.around(n.center_tile(), 12): if not frosted(t): bad.append(t)
		Hazard.strike(bad, 5, 18, 27, "#a8c8f0")
		n.attack_cd = 6
		return true
	if n.hp < n.max_hp / 2 and Game.ticks % 18 == 9:
		if _step == 0: _step = 1; Game.say("By the door, two statues turn their heads.", Color("#7f0000"))
		for c: Array in [["frost_child", ["It was MY turn.", "You ALWAYS do this.", "I'm telling."]], ["frost_child_b", ["It was NOT.", "Do NOT.", "Tell, then."]]]:
			for o in Game.world.objects:
				if o.id == c[0]:
					Hazard.strike(Hazard.line(o.tile, Game.player.tile, 18), 3, 7, 13, "#dff0f8")
					Game.say("%s: \"%s\"" % ["The girl" if c[0] == "frost_child" else "The boy", c[1].pick_random()])
		return true
	if Game.ticks % 18 == 0:
		n.say(["Must you?", "Every time.", "Somebody is breathing."].pick_random())
		Hazard.strike([Game.player.tile] + Hazard.random(Game.player.tile, 3, 14), 3, 9, 17, "#7fb8e0")
		return true
	return false

const Caves := preload("caves.gd")
static func frosted(t: Vector2i) -> bool:
	var q := t - at("The Quiet Hall", Caves.HALL.x, Caves.HALL.y)
	return q.y >= 0 and q.y < Caves.FROST.size() and q.x >= 0 and q.x < Caves.FROST[0].length() and Caves.FROST[q.y][q.x] == "#"

## Fire in a line, and eruptions that go on burning. Once, at a quarter of her health, she stops to sing.
static func matriarch(n: Npc) -> bool:
	var c := n.center_tile()
	var p: Player = Game.player
	var hard := 1.1 if int(Game.flags.get("egg_sold", 0)) == 1 else 1.0
	if n.hp < n.max_hp / 4 and _step == 0:
		_step = 1
		n.say("(She hums. It is the same tune.)", 4.0)
		n.attack_cd = 6
		_mend(n, 45, 4, "(Something warm goes through the floor.)", "(The tune breaks off.)")
		return true
	if Game.ticks % 26 == 0:
		n.play("attack", 1.0)
		Sfx.play("fire")
		var spots: Array = [p.tile] + Hazard.random(p.tile, 5, 11)
		Hazard.strike(spots, 3, int(10 * hard), int(18 * hard), "#ff5a1a", func(_h: bool) -> void: if is_instance_valid(n) and not n.dead: Hazard.pool(spots, 9, 1, 3, "#c8401a", 2))
		return true
	if Game.ticks % 26 == 13:
		n.play("attack", 1.0)
		Sfx.play("fire")
		var top := 18 if cooled() else 42
		Hazard.strike(Hazard.line(c, p.tile, 11, 3), 3, int(top * 0.55), int(top * hard), "#ffb030")
		n.attack_cd = 5
		return true
	return false
