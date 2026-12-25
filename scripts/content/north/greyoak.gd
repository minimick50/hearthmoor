extends RefCounted
## Smoke Without Fire and the charcoal kilns, fox trails, mushroom rings, magpie nests and maple sap.
## Game.flags: camps (bits), ring_day, fox_trails.
const North := preload("north.gd")
const Map := preload("map.gd")

static func flag(k: String) -> int: return North.flag(k)

static func reset() -> void:
	_trail.clear()
	_sap.clear()
	stop()

static func tick() -> void:
	if is_instance_valid(panel) and panel.done.is_valid() and Game.player.tile != _from: panel._end(false)

## Shows what is where today.
static func paint() -> void:
	for o: WorldObject in Game.world.of("mushroom_ring") + Game.world.of("cold_camp"):
		match o.id:
			"mushroom_ring": o.visible = int(o.data.ring) == North.day() % Map.RINGS.size() and flag("ring_day") != North.day()
			"cold_camp": o.set_model("cold_camp_blue" if Quest.at("charcoal", 1) and not North.has_bit("camps", o.data.camp) else "cold_camp")

static func act(o: Entity, opt: String) -> void:
	match o.id:
		"cold_camp": _camp(o as WorldObject)
		"kiln": _stack(o as WorldObject)
		"mushroom_ring":
			if flag("ring_day") == North.day(): Game.say("You've had today's."); return
			Game.flags["ring_day"] = North.day()
			Game.player.model.play("bend", 0.7)
			Sfx.play("pickup")
			var n := randi_range(8, 12)
			Game.give("cave_mushroom", n)
			Game.add_xp("farming", 60.0 + 8.0 * Game.lvl("farming"))
			Game.note("harvest", "mushroom_ring")
			Game.say("You gather %d mushrooms, and leave one so that it can tell the others. The ring will be somewhere else tomorrow." % n)
			paint()
		"fox_start": _track()
		"fox_marks": _sniff(o as WorldObject)

# ---------------------------------------------------------------- the quest
static func _camp(o: WorldObject) -> void:
	if not Quest.at("charcoal", 1): Game.say("Cold ash and grey sticks. It never burned at all." if not Quest.done("charcoal") else "It was only trying to be seen."); return
	if North.has_bit("camps", o.data.camp): Game.say("You've looked here. It's as cold as it was."); return
	var all := North.tick_off("camps", o.data.camp, 3)
	paint()
	Sfx.play("magic", 0.5)
	if DisplayServer.get_name() != "headless": Game.world.burst(o.position + Vector3(0, 0.8, 0), Color("#9fd8ff"), 14)
	Game.say(["The ashes are cold. The smoke stops as you bend down, as if it was embarrassed.", "Something small and bright goes round the back of a tree. When you look, it's only a tree.", "The blue smoke spells something, nearly. Then a little light drops out of it and is gone."][int(o.data.camp)], Color("#1a3a8a"))
	if all: Quest.to("charcoal", 2); Game.say("That's all three. Nettie will want to know.")

static func nettie(t: Talk) -> void:
	match Quest.stage("charcoal"):
		0:
			await t.npc("If it's not smoking, it's sulking. If it's smoking, it's mine. Except this week.")
			await t.me("What happened this week?")
			await t.npc("Somebody's lighting fires in my wood. Smoke with no fire. Blue smoke. That's just showing off.")
			if await Quest.offer(t, "charcoal", "I'll find out who it is."): await t.npc("Follow the blue. There's one north of here by the water, one to the north-east, and one down south-west. Bring back a name.")
		1: await t.npc("Three camps. North by the water, north-east, and south-west. Look for the blue smoke. Don't warm your hands. You can't.")
		2:
			await t.me("There were three camps. All cold. Something small and bright left each one as I got there.")
			await t.npc("Small and bright. That's nobody I know.")
			await t.npc("Well, if it likes fires, let's show it a proper one. Get eight oak logs. Stack them in a kiln, and I'll stand here and judge.")
			Quest.to("charcoal", 3)
			await t.npc("It wants to be hot, not burning. Too cool, add a log. Too hot, add turf. The wind will try to help. Don't let it.")
		3: await t.npc("Eight oak logs, in either kiln. Keep it in the green. A log heats it, turf cools it, and the wind can mind its own business.")
		4: await _light(t)
		_:
			await t.npc(["That's a good kiln, that. It hums.", "Charcoal's only wood that has thought about it.", "How's your little light? Is it eating?"].pick_random())
			match await t.ask(["How do I use the kilns?", "What have you got?", "Goodbye."]):
				0: await t.npc("Eight logs of one kind. Eight lumps of charcoal. A furnace can't tell it from coal, and I've never told it.")
				1: t.leave(); Game.hud.open_shop("nettie")

static func _light(t: Talk) -> void:
	await t.npc("That's charcoal. That's proper charcoal. Now hush, and look at the kiln.")
	var at := Game.player.tile + Vector2i(2, 0)
	if Game.world.is_blocked(at): at = Game.player.tile + Vector2i(0, 1)
	var l := Game.world._add_npc("lost_light", at, 0)
	l.temp = true
	l.scripted = true
	Game.world._wake()
	await t.note("Something small and blue comes out of the trees. It goes up to the warm kiln, and stops, and gets a little brighter.")
	await t.me("It's a marsh light. It's a long way from home.")
	await t.other("lost_light", "(It bobs up and down. Then it makes a very small puff of blue smoke.)")
	await t.npc("It wasn't trying to burn anything. It was trying to be seen.")
	await t.other("lost_light", "(It dims, politely.)")
	await t.note("You open your lantern. It looks inside, turns round twice, and stays.")
	if is_instance_valid(l): Game.world.remove_npc(l)
	Quest.finish("charcoal")
	await t.npc("Use my kilns whenever you like. And keep the lantern by you. You'll never want for a light in a dark place.")

# ---------------------------------------------------------------- the kilns
static var panel: KilnPanel
static var _from := Vector2i.ZERO
static var _kiln: WorldObject
static var _log := ""

static func stop() -> void:
	if is_instance_valid(panel): panel.done = Callable(); panel.queue_free()
	panel = null

static func _stack(o: WorldObject) -> void:
	if is_instance_valid(panel): return
	if not Quest.done("charcoal") and not Quest.at("charcoal", 3): Game.say("You'd only spoil it. Nettie has a way of doing this, and she's watching you."); return
	var kinds: Array = DB.LOGS.keys().filter(func(l: String) -> bool: return Game.has(l, 8) and Game.lvl("firemaking") >= int(DB.LOGS[l][0]))
	if Quest.at("charcoal", 3): kinds = kinds.filter(func(l: String) -> bool: return l == "oak_logs")
	if kinds.is_empty(): Game.say("You need eight %slogs of one kind you know how to burn." % ("oak " if Quest.at("charcoal", 3) else "")); return
	if kinds.size() == 1: burn(o, kinds[0]); return
	Game.hud.pick("Stack which logs?", kinds.map(func(l: String) -> String: return DB.item_name(l)), func(i: int) -> void: burn(o, kinds[i]))

static func burn(o: WorldObject, kind: String) -> void:
	if not Game.remove_item(kind, 8): return
	stop()
	_kiln = o
	_log = kind
	_from = Game.player.tile
	o.set_model("kiln_lit")
	Sfx.play("fire")
	Game.player.face_target = o
	Game.say("You stack eight logs, cover them with turf, and put a light in at the bottom.")
	panel = KilnPanel.new()
	Game.hud.root.add_child(panel)
	panel.position = Vector2(maxf(8.0, (Game.hud.root.size.x - 380) / 2.0), 60)
	panel.start(_burned)

static func _burned(won: bool) -> void:
	if is_instance_valid(_kiln): _kiln.set_model("kiln")
	if not won:
		Game.give("charcoal", 3)
		Game.say("It sulks, and goes out. You dig three lumps of charcoal out of a lot of disappointment.")
		if Quest.at("charcoal", 3): Game.give("oak_logs", 8); Game.say("Nettie hands you eight more oak logs, without a word.")
		return
	Game.give("charcoal", 8)
	Game.add_xp("firemaking", float(DB.LOGS[_log][1]) * 8 * 0.8)
	Game.note("light", "charcoal", 8)
	Game.say("The kiln cools down, ticking. Inside are eight lumps of good charcoal.")
	if Quest.at("charcoal", 3): Quest.to("charcoal", 4); Game.say("Nettie is standing very still, and looking at something behind you.", Color("#1a3a8a"))

# ---------------------------------------------------------------- foxes
## The trail being followed: which spots are left, in order. The last one is the fox.
static var _trail: Array = []

static func _dir(a: Vector2i, b: Vector2i) -> String:
	var d := Vector2(b - a)
	var names := ["east", "south-east", "south", "south-west", "west", "north-west", "north", "north-east"]
	return names[posmod(int(round(d.angle() / (PI / 4.0))), 8)]

static func _place(n: int) -> Vector2i:
	for o: WorldObject in Game.world.of("fox_marks"): if int(o.data.spot) == n: return o.tile
	return Vector2i.ZERO

static func _track() -> void:
	if not Actions.need("hunter", 17, "follow a fox"): return
	var all: Array = range(Map.FOX.size())
	all.shuffle()
	_trail = all.slice(0, 4)
	_point("Fresh prints. They set off")

static func _point(first: String) -> void:
	var p := Game.player.tile
	var to := _place(_trail[0])
	Game.say("%s to the %s, about %d paces." % [first, _dir(p, to), roundi(Vector2(to - p).length() / 5.0) * 5], Color("#5a3a1a"))

static func _sniff(o: WorldObject) -> void:
	Game.player.model.play("bend", 0.6)
	if _trail.is_empty(): Game.say("Churned leaves and old prints. The trail starts by Nettie's clearing, if you want a fresh one."); return
	if int(o.data.spot) != int(_trail[0]): _point("Nothing has been here today. The trail still goes"); return
	_trail.pop_front()
	Sfx.play("pickup", 0.5)
	if not _trail.is_empty(): _point(["It stopped to roll here. Then it went", "It's doubled back. The prints go", "It knows. It went, faster,"][_trail.size() - 1]); return
	var lv := Game.lvl("hunter")
	Game.add_xp("hunter", 40.0 + 4.0 * lv)
	Game.give("fox_fur")
	Game.flags["fox_trails"] = flag("fox_trails") + 1
	Game.event("hunt")
	Game.note("hunt", "fox")
	Sfx.jingle("task_done")
	Game.say("The fox is sitting here, waiting for you. It looks you over, leaves its winter coat behind, and walks off. Trails followed: %d." % flag("fox_trails"), Color("#7f0000"))

# ---------------------------------------------------------------- nests and sap
static func chopped(what: String) -> void:
	var here: bool = Game.world.is_in("Greyoak Forest")
	var n := 100.0 - Game.lvl("woodcutting") * 0.4
	if here:
		n *= 0.6
		Game.note("gather", "greyoak_" + what)
	if Goals.claimed("greyoak", "medium"): n *= 0.5
	if randf() * n < 1.0:
		Game.world.drop_item("nest", 1, Game.player.tile, 200)
		Game.say("A magpie's nest falls out of the tree. Somebody above you is furious.", Color("#7f0000"))
		Sfx.play("pickup")
	if what == "elder_logs" and Goals.claimed("greyoak", "hard"):
		Game.world.later(1, func() -> void: for o: WorldObject in Game.world.of("elder"): if o.depleted and o.respawn > int(DB.TREES.elder.respawn) / 2 + 1: o.respawn = int(DB.TREES.elder.respawn) / 2)

static func nest(slot: int) -> void:
	Game.remove_at(slot)
	Game.note("search", "nest")
	Sfx.play("pickup")
	var r := randf()
	var got: Array = ["scrap_easy", 1] if r < 0.07 else (["gold_ring", 1] if r < 0.20 else ([["uncut_sapphire", 1], ["uncut_emerald", 1], ["silver_bar", 1], ["coins", randi_range(40, 220)]].pick_random() if r < 0.45 else [["mossleaf_seed", 1], ["strawberry_seed", 3], ["silverthyme_seed", 1], ["emberroot_seed", 1], ["bitterwort_seed", 1]].pick_random()))
	# Birds are the best gardeners in the forest.
	if r > 0.45 and randf() < 0.3: got = [["tr_acorn", "tr_acorn", "tr_apple_pip", "tr_willow_seed", "tr_pear_pip"].pick_random(), 1]
	Game.give(got[0], got[1])
	Game.say("Under the twigs you find %s." % ("%s coins" % got[1] if got[0] == "coins" else Count.thing(got[0])))

## Which trees have been tapped, and when they will be ready again.
static var _sap: Dictionary = {}
static func tap(e: Entity) -> void:
	if not Actions.need("woodcutting", 45, "tap a maple"): return
	if not Game.has("bucket"): Game.say("You need an empty bucket."); return
	if int(_sap.get(e.tile, 0)) > Game.ticks: Game.say("This one is empty for now. It takes its time. It has plenty."); return
	Game.remove_item("bucket")
	Game.give("maple_sap")
	Game.add_xp("woodcutting", 60.0)
	_sap[e.tile] = Game.ticks + 90
	Game.player.model.play("bend", 0.8)
	Sfx.play("splash", 0.4)
	Game.say("The sap runs into the bucket, slowly, as if it had been asked nicely.")
