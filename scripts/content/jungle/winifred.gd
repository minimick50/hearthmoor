extends RefCounted
## Winifred, in the Pot. Roots run across the floor, pollen comes down where you stand, and when a tap starts she drinks until somebody shuts it.
const Map := preload("map.gd")

static var boss: Npc
## The tap that is running, or null, and when it started.
static var running: WorldObject
static var _since := 0
static var _born := 0
static var _called := 0
static var _drank := false

static func clear() -> void:
	boss = null
	running = null

static func pot() -> Rect2i:
	var q: Array = Game.world.map.plots.get("The Pot", [0, 0, 0, 0])
	return Rect2i(int(q[0]), int(q[1]), int(q[2]), int(q[3]))

static func up() -> bool: return is_instance_valid(boss) and not boss.dead

## At the label. She comes up when the player goes through the crack in the wall.
static func water() -> void:
	var w := Quest.stage("verge_winifred")
	if w < 2: Game.say("That is exactly what everybody else did."); return
	if int(Game.flags.get("verge_wet", 0)) == 1: Game.say("She has had her four cups. She is waiting for you on the other side of the crack in the wall."); return
	if w == 4: Game.say("She is asleep. Auntie Perch would like to hear about it."); return
	if not Game.has("four_cups"): Game.say("The label says four cups, exactly. There is a rain barrel over there."); return
	if not Quest.done("verge_winifred") and not Game.has("big_bones"): Game.say("\"And bones, if you have any.\" You had better have some. A big set would be polite."); return
	Game.remove_item("four_cups")
	Game.give("watering_can")
	if not Quest.done("verge_winifred"): Game.remove_item("big_bones")
	Game.flags["verge_wet"] = 1
	Sfx.play("splash")
	Game.say("\"Good morning, Winifred,\" you say. The water goes down. The floor goes quiet. Then the crack in the wall opens, from the other side.", Color("#7f0000"))

static func rise() -> void:
	var r := pot()
	boss = Game.world._add_npc("winifred", r.position + Vector2i(13, 11), 4)
	boss.temp = true
	_born = Game.ticks
	_called = 0
	_drank = false
	running = null
	Game.world._wake()
	boss.target = Game.player
	boss.attack_cd = 5
	boss.say("ONLY FOUR?", 4.0)
	Sfx.play("growl")
	Game.say("She comes up out of the dark, pot and all, with a face like a slammed door. The old pipes groan. Watch the taps.", Color("#7f0000"))

## Leaving the Pot, or dying in it, lets her settle down again. She stays awake until she has been beaten.
static func tick() -> void:
	var inside: bool = Game.player.tile.y >= MapData.SURFACE_H and pot().has_point(Game.player.tile)
	if not is_instance_valid(boss):
		if inside and int(Game.flags.get("verge_wet", 0)) == 1 and not Game.player.dying: rise()
		return
	if inside and not Game.player.dying: return
	away()
	Game.say("Behind you there is a long, green, disappointed sigh.")

static func away() -> void:
	Hazard.clear()
	for n in Game.world.npcs.duplicate(): if n.id == "runner" or n == boss: Game.world.remove_npc(n)
	boss = null
	_stop()

static func _stop() -> void:
	if is_instance_valid(running): running.set_model("tap_off")
	running = null

static func shut(o: WorldObject) -> void:
	if o != running: Game.say("It is off. It drips once, on purpose."); return
	_stop()
	Game.player.model.play("use", 0.8)
	Sfx.play("door", 0.6)
	Game.say("You shut the tap. Winifred gives you a look that would wilt a cactus.")

static func _circle(c: Vector2i, lo: float, hi: float) -> Array:
	var out: Array = []
	for z in range(-8, 9): for x in range(-8, 9): if Vector2(x, z).length() >= lo and Vector2(x, z).length() < hi and not Game.world.is_blocked(c + Vector2i(x, z)): out.append(c + Vector2i(x, z))
	return out

static func brain(n: Npc) -> bool:
	var c := n.tile + Vector2i(1, 2)
	var p := Game.player.tile
	var age := Game.ticks - _born
	# Taps: one starts every 65 ticks. After twelve ticks she notices, and drinks until it is shut.
	if running == null and age % 65 == 30:
		var taps: Array = Game.world.objects.filter(func(o: WorldObject) -> bool: return o.id == "pot_tap")
		running = taps.pick_random()
		running.set_model("tap_on")
		_since = Game.ticks
		Sfx.play("splash")
		Game.say("A tap has started running in the %s. Shut it before she drinks!" % ["north-west", "north-east", "south"][int(running.data.n)], Color("#1a3a8a"))
	elif running != null and Game.ticks - _since >= 13 and (Game.ticks - _since) % 3 == 1:
		if not _drank or Game.ticks - _since == 13: n.say("AH. LOVELY.", 2.0)
		_drank = true
		n.hp = mini(n.max_hp, n.hp + 5)
		Game.world.burst(n.position + Vector3(0, 3.0, 0), Color("#7fd0ff"), 6)
	# Two times she sends runners.
	if n.hp < n.max_hp * (2 - _called) / 3 and _called < 2:
		_called += 1
		n.say("GO AND SEE WHO THAT IS.", 3.0)
		Sfx.play("growl")
		for d: Vector2i in [Vector2i(-6, 4), Vector2i(7, 4), Vector2i(0, 8)]:
			var t := c + d
			if Game.world.is_blocked(t): t = p
			var r := Game.world._add_npc("runner", t, 8)
			r.temp = true
			r.target = Game.player
		Game.world._wake()
		return true
	match age % 30:
		6:
			# Roots: three lanes across the floor, one of them at you.
			n.say("MINE.")
			n.play("attack", 1.0)
			Sfx.play("rake")
			var list: Array = []
			for a: float in [-0.62, 0.0, 0.62]:
				var d := Vector2(p - c).rotated(a) * 3.0
				for t: Vector2i in Hazard.line(c, c + Vector2i(d.round()), 14, 3 if a == 0.0 else 2): if not t in list: list.append(t)
			Hazard.strike(list, 3, 13, 21, "#8a5a2a")
			n.attack_cd = maxi(n.attack_cd, 5)
			return true
		20:
			# Pollen: marks round the player that burst and then lie there for a while.
			n.play("attack", 0.8)
			Sfx.play("magic", 0.6)
			var spots := Hazard.random(p, 4, 8)
			if not p in spots: spots.append(p)
			Hazard.strike(spots, 3, 9, 15, "#e8d040", func(_hit: bool) -> void: if up(): Hazard.pool(spots, 3, 2, 4, "#c8b430"))
			return true
	if _called == 2 and age % 60 == 42:
		n.say("TOO CLOSE.", 2.0)
		Hazard.strike(_circle(n.tile + Vector2i(1, 1), 0.0, 4.6), 4, 18, 27, "#d83a48")
		return true
	return false

static func killed(n: Npc) -> void:
	if n != boss: return
	boss = null
	Hazard.clear()
	_stop()
	for r in Game.world.npcs.duplicate(): if r.id == "runner": Game.world.remove_npc(r)
	Game.flags["verge_wet"] = 0
	if not _drank: Game.note("kill", "winifred_dry"); Game.say("She did not get a drop.", Color("#7f0000"))
	if Goals.claimed("verge", "hard"): Game.world.drop_item("long_thorn", 10, n.center_tile())
	if Quest.at("verge_winifred", 3):
		Quest.to("verge_winifred", 4)
		Game.say("She folds up, leaf by leaf, until she is no taller than you are. Mr. Pym falls out. \"First time my map has been the right way up,\" he says.", Color("#7f0000"))
	else: Game.say("Winifred folds up, leaf by leaf, and goes back to sleep. You can hear her sulking.", Color("#7f0000"))
