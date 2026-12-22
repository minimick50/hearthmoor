extends RefCounted
## Old Clinker, in the firebox. She slams the spot where you stand, lets slag run down two of the four channels, and gets hotter as she goes.
## Cold water cools and cracks her. Near the end she is tired: stop hitting her and so does she.

const SQUARE := 1
static var boss: Npc
static var heat := 0
static var since := 0
static var cracked := 0
static var tired := 0
static var tired_hp := 0
static var burst := 0
## True while nothing but water has hurt her. seen is what her Hitpoints should be if that is so.
static var only_water := true
static var seen := 0
static var kind := false

static func reset() -> void: boss = null
static func awake() -> bool: return is_instance_valid(boss) and not boss.dead

static func box() -> Rect2i:
	for z in Game.world.map.zones: if z.name == "The Firebox": return z.rect
	return Rect2i()

static func first() -> void: if Quest.at("kettle", 4) and not awake() and box().has_point(Game.player.tile) and not Game.player.dying: rise("clinker_first")

static func rise(id: String) -> void:
	boss = Game.world._add_npc(id, box().position + Vector2i(11, 9), 4)
	boss.temp = true
	boss.def = boss.def.duplicate()
	heat = 0
	since = Game.ticks
	cracked = 0
	tired = 0
	burst = 0
	only_water = true
	seen = boss.hp
	kind = false
	Game.world._wake()
	boss.target = Game.player
	boss.attack_cd = 5
	_glow()
	boss.say("WHO DID THAT?" if id == "clinker_first" else "OH. YOU. GOOD.", 4.0)
	Sfx.play("fire")
	Game.say("The coals pull themselves together and stand up. They have a face, and it is not in a good mood." if id == "clinker_first" else "The coals pull themselves together and stand up. \"FOR OLD TIMES' SAKE,\" says what is left in the walls.", Color("#7f0000"))

## The cracks go from red to white as she heats up.
static func _glow() -> void:
	if not is_instance_valid(boss) or boss.model == null: return
	var col := Color("#ff5a18").lerp(Color("#fff2c8"), heat / 5.0)
	for s: Array in boss.model.surfaces.get("hot", []): s[0].set_surface_override_material(s[1], Models.tinted(col, true))

## Leaving, or dying, puts her back to sleep.
static func tick() -> void:
	if not awake(): return
	if box().has_point(Game.player.tile) and not Game.player.dying: return
	_gone()
	Game.say("Behind you something very large lies down again.")

static func _gone() -> void:
	Hazard.clear()
	if is_instance_valid(boss): Game.world.remove_npc(boss)
	boss = null

static func _channel(i: int) -> Array:
	var out: Array = []
	var r := box()
	var c: Array = preload("map.gd").FIRE_CHANNELS[i]
	for z in r.size.y: for x in int(c[1]):
		var t := r.position + Vector2i(int(c[0]) + x, z)
		if not Game.world.is_blocked(t): out.append(t)
	return out

static func _disc(c: Vector2i, r: float) -> Array:
	var out: Array = []
	for z in range(-6, 7): for x in range(-6, 7): if Vector2(x, z).length() < r and not Game.world.is_blocked(c + Vector2i(x, z)): out.append(c + Vector2i(x, z))
	return out

static func brain(n: Npc) -> bool:
	if n != boss: return false
	var c := n.tile + Vector2i(1, 1)
	if n.hp < seen: only_water = false
	if n.hp * 100 <= n.max_hp * 15: return _tired(n, c)
	var row: Dictionary = DB.NPCS[n.id]
	var t := Game.ticks - since
	if t % 10 == 9 and heat < 5:
		heat += 1
		_glow()
		if heat == 3: n.say("WARMER.")
		if heat == 5: n.say("THAT'S BETTER."); Game.say("She is white hot. Cold water would crack her now.")
	n.def["max"] = int(int(row.max) * (1.0 + 0.1 * heat))
	n.def["def"] = int(int(row.def) * (0.6 if Game.ticks < cracked else 1.0))
	var hard := int(row.max)
	match t % 30:
		6:
			# Never both of the channels in the middle, so there is always somewhere to go.
			var two: Array = [[0, 2], [1, 3], [0, 3]].pick_random()
			n.say("MIND THE FLOOR.")
			n.play("attack", 1.0)
			Sfx.play("fire")
			for i: int in two:
				var way := _channel(i)
				Hazard.strike(way, 5, hard / 2, hard, "#ff9a30", func(_h: bool) -> void: if awake(): Hazard.pool(way, 8, 3, 5, "#ff5010", 2))
			return true
		16, 25:
			n.say(["HAMMER.", "ANVIL.", "HOLD STILL."].pick_random())
			n.play("smash", 1.2)
			Hazard.strike(Hazard.around(Game.player.tile, SQUARE), 3, hard, hard + hard / 2 + heat, "#ff3018")
			n.attack_cd = maxi(n.attack_cd, 3)
			return true
	return false

## The last of it. If nobody hits her for ten ticks, she gives up. If somebody does, it goes off.
static func _tired(n: Npc, c: Vector2i) -> bool:
	if tired == 0:
		tired = Game.ticks
		tired_hp = n.hp
		burst = Game.ticks - 5
		Hazard.clear()
		n.say("I AM SO TIRED.", 5.0)
		Game.say("She has stopped. You could stop, too. It would only take a moment.", Color("#7f0000"))
	if n.hp < tired_hp:
		tired_hp = n.hp
		tired = Game.ticks
		if Game.ticks - burst >= 8:
			burst = Game.ticks
			n.say("THEN WE BOTH GO OUT.", 3.0)
			n.play("smash", 1.4)
			Hazard.strike(_disc(c, 4.6), 4, 20, 30, "#fff0a0")
	elif Game.ticks - tired >= 10:
		kind = true
		n.say("THANK YOU.", 3.0)
		n.hp = 0
		seen = 0
		Combat.kill(Game.player, n, "melee")
	return true

## A bucket of cold water. It only cracks her if she is hot enough.
static func douse(e: Npc) -> bool:
	if not e.id in ["clinker_first", "old_clinker"]: return false
	if e != boss or not awake(): return true
	if tired > 0: Game.say("She looks at the bucket, and then at you. You put it down."); return true
	if heat < 2: Game.say("She is not hot enough to crack. It would only run off. Wait until she glows."); return true
	Game.remove_item("bucket_water")
	Game.give("bucket")
	heat -= 2
	cracked = Game.ticks + 8
	_glow()
	Sfx.play("splashspell")
	Game.world.burst(boss.position + Vector3(0, 1.6, 0), Color("#e8f6f8"), 26)
	var n := mini(randi_range(15, 22), boss.hp)
	if boss.hp < seen: only_water = false
	boss.hp -= n
	seen = boss.hp
	boss.last_hit_tick = Game.ticks
	Game.world.hitsplat(boss, n)
	boss.say(["COLD.", "THAT IS CHEATING.", "I HAD FORGOTTEN COLD."].pick_random())
	Game.add_xp("hitpoints", n * 1.33)
	Game.say("She cracks from top to bottom. For a moment she is much easier to hit.")
	if boss.hp <= 0: Combat.kill(Game.player, boss, "water")
	return true

static func killed(n: Npc) -> void:
	if n != boss: return
	Hazard.clear()
	if n.id == "clinker_first": Game.note("kill", "old_clinker")
	if kind: Game.note("kill", "old_clinker_kind")
	if only_water and seen <= 0: Game.note("kill", "old_clinker_water")
	if n.id == "old_clinker" and Goals.claimed("kettle", "hard") and randf() < 1.0 / 60.0: Game.world.drop_item("clinker_core", 1, n.center_tile())
	if Quest.at("kettle", 4):
		Quest.to("kettle", 5)
		Game.world.refresh_conditions()
		Game.say("The slag falls down and is only slag. Where she stood there is one small flame. It sees you, and tries to look like a different fire.", Color("#7f0000"))
	boss = null
