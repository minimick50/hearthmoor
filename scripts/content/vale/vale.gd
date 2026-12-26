extends Pack
## The country round Hearthmoor: butter, sugar and the cake that the Reeve orders once a year.

func _init() -> void: id = "vale"

const Rows := preload("rows.gd")
const Hunts := preload("hunts.gd")
const Doors := preload("doors.gd")
const Fishing := preload("duke.gd")
const Helpers := preload("helpers.gd")

func tables() -> Dictionary: return Rows.tables(self)

func recipes() -> void:
	DB.recipe("cooking", 1, 12.0, {"bucket_milk": 1}, "butter", 1, "churn", [], {"verb": "churn", "anim": "use", "ticks": 4, "returns": ["bucket"]})
	DB.recipe("cooking", 1, 10.0, {"beet": 2}, "sugar", 1, "cook", [], {"verb": "boil", "anim": "use", "sfx": "cook"})
	DB.recipe("cooking", 12, 1.0, {"flour": 1, "butter": 1, "sugar": 1}, "shortbread_dough", 1, "", [], {"ticks": 1, "returns": ["pot"]})
	DB.recipe("cooking", 12, 75.0, {"shortbread_dough": 1}, "shortbread", 1, "range", [], {"ticks": 4, "event": "cook", "verb": "bake", "anim": "use", "sfx": "cook", "burn": 42})

	DB.recipe("crafting", 1, 20.0, {"feather": 15, "ball_of_wool": 1}, "goose_costume", 1, "", ["needle"], {"verb": "sew"})
	DB.recipe("cooking", 28, 1.0, {"flour": 1, "egg": 1, "honey": 1}, "honey_cake_mix", 1, "", [], {"ticks": 1, "returns": ["pot", "pot"]})
	DB.recipe("cooking", 28, 135.0, {"honey_cake_mix": 1}, "honey_cake", 1, "range", [], {"ticks": 4, "event": "cook", "verb": "bake", "anim": "use", "sfx": "cook", "burn": 58})
	DB.recipe("fletching", 15, 30.0, {"silver_bar": 1, "feather": 1, "strawberry": 1}, "silver_lure", 1, "", ["knife"], {"verb": "make"})
	for a: Array in [["goblin", 70], ["goblin_brute", 50], ["spider", 90], ["villager", 90], ["farmer", 80], ["rat", 120], ["skeleton", 70]]: Helpers.rare(a[0], "scrap_easy", a[1])
	for a: Array in [["guard", 90], ["bandit", 80], ["ogre", 70], ["wolf", 110]]: Helpers.rare(a[0], "scrap_medium", a[1])
	# Everybody strong enough carries one of the harder scraps now and then, and bosses more often.
	for n: String in DB.NPCS:
		var d: Dictionary = DB.NPCS[n]
		if not d.has("hp") or n.begins_with("rival_") or n.begins_with("pit_") or n.begins_with("guest_") or n == "nine_arm": continue
		if d.get("boss", false): Helpers.rare(n, "scrap_elite" if int(d.level) >= 90 else "scrap_hard", 25)
		elif int(d.level) >= 90: Helpers.rare(n, "scrap_elite", 130)
		elif int(d.level) >= 55: Helpers.rare(n, "scrap_hard", 110)

func gifts() -> Array:
	return ["beet", "reeve_cake", "recipe_card", "silver_spoon", "tiny_tongs", "hand_bell", "bravery_medal", "honey", "duke", "duke_hat", "wedding_ring", "casket_easy", "casket_medium", "scrap_easy", "scrap_medium", "casket_hard", "casket_elite", "scrap_hard", "scrap_elite"] + Hunts.FINE.easy + Hunts.FINE.hard + Hunts.FINE.elite + Hunts.FINE.medium

func build(m: MapData) -> void:
	# Clear the trees round the house, so that people can find the door.
	m.objects = m.objects.filter(func(o: Dictionary) -> bool: return not (Rect2i(75, 84, 12, 13).has_point(Vector2i(o.x, o.z)) and Ground.TREES.has(o.id)))
	m.path([[64, 94], [82, 92]], 2, MapData.T.PATH)
	var house := m.building(80, 86, 5, 4, [], "wall", MapData.T.WOOD, "#3a3a4a")
	house.roof["look"] = {"tint": "#3a3a4a", "floors": 1, "roof": "slate", "trim": "#2a2a38", "plaster": "#cfc8b8"}
	house.roof["shut"] = true
	m.block(80, 86, 5, 4)
	m.obj("reeve_door", 82, 90)
	m.obj("churn", 62, 98)
	for z in range(85, 88): for x in range(76, 79):
		m.rect(x, z, 1, 1, MapData.T.FARM)
		m.obj("beet", x, z, (x + z) % 4)

	Rows.build(m)

func build_late(m: MapData) -> void: Rows.build_late(m)

## Where eggs come from, for anybody who would sooner not ask the hens.
func build_last(m: MapData) -> void: m.obj("hen_house", 57, 86)

func item_options(item: String) -> Array:
	match item:
		"recipe_card", "scrap_easy", "scrap_medium", "scrap_hard", "scrap_elite": return ["Read"]
		"casket_easy", "casket_medium", "casket_hard", "casket_elite": return ["Open"]
		"spade": return ["Dig"]
	return []

func item_act(item: String, _slot: int, opt: String) -> bool:
	if item.begins_with("scrap_") and opt == "Read": Hunts.read(item); return true
	if item.begins_with("casket_") and opt == "Open": Hunts.open(item); return true
	if item == "spade" and opt == "Dig": _dig(); return true
	if item != "recipe_card" or opt != "Read": return false
	for l: String in ["In a cold bowl, beat the butter.", "Whisk in the sugar.", "Add the eggs, one at a time.", "Introduce the flour as if it were shy.", "Tin, oven, forty minutes.", "Eat none of it.", "Deliver it warm."]: Game.say(l, Color("#5a3a1a"))
	return true

func act(o: WorldObject, opt: String) -> bool:
	match o.id:
		"churn":
			if not Game.has("bucket_milk"): Game.say("You need a bucket of milk to churn. The dairy cow is over in the sheep pen."); return true
			var list: Array[Dictionary] = []
			for r in DB.recipes_for_station("churn"): list.append(r)
			Game.hud.open_make(list, o)
		"reeve_door": _knock()
		"millstone":
			if not Quest.at("magpie", 4): return false
			Game.give("tiny_tongs")
			Quest.to("magpie", 5)
			Game.say("Under the millstone, wrapped in a third scrap: a very small pair of tongs. The scrap has no writing on it, but it's warm.", Color("#7f0000"))
		"small_headstone", "museum_painting": Doors.rule(o.id)
		"cupboard": Doors.cupboard(o, opt)
		"cupboard_out": Actions.travel(o, opt)
		"rune_door": Doors.rune_door(o)
		"old_door": Doors.knock(o)
		"beehive": _hive(o)
		"hen_house": _nest(o)
		"weights_board": Fishing.board()
		_: return false
	return true

func use_on(e: Entity, item: String, _slot: int) -> bool:
	if item.begins_with("scrap_"): Hunts.shown(e, item); return true
	if e.id == "old_door": return Doors.use_on_door(item)
	if e.id == "the_goose" and item in ["bread", "cake", "shortbread"]:
		Game.remove_item(item)
		Game.say("The goose eats it all, wipes its beak on your leg, and stays exactly where it was.")
		return true
	return false

func npc_act(n: Npc, opt: String) -> bool:
	if n.id == "duchess" and opt == "Follow": return true
	if n.id != "the_goose": return false
	match opt:
		"Shoo": _shoo(n)
		"Honk-at": _honk(n)
	return true

func started() -> void:
	_leading = false
	Fishing.stop()
	Doors.reset()
	Hunts.forget()

func tick() -> void:
	_lead()
	Fishing.tick()
	Hunts.tick()

func noted(kind: String, what: String, _n: int) -> void:
	if kind == "fish": Fishing.weigh(what)

func _dig() -> void:
	var p: Player = Game.player
	if p.busy > 0: return
	p.stop()
	p.busy = 2
	p.model.play("bend", 1.0)
	Sfx.play("bury")
	Game.note("dig", "")
	var t := p.tile
	if Quest.at("magpie", 3) and maxi(absi(t.x - 71), absi(t.y - 68)) <= 1:
		Game.give("silver_spoon")
		Quest.to("magpie", 4)
		Game.say("Marla's spoon, and a second scrap: \"I turn all day and never travel. I eat wheat and never grow.\"", Color("#7f0000"))
	elif Quest.at("magpie", 5) and maxi(absi(t.x - 54), absi(t.y - 34)) <= 1:
		Game.give("hand_bell")
		Game.give("bravery_medal")
		Quest.to("magpie", 6)
		Game.say("A hand bell, and a medal: \"Sergeant Peck, for valour.\" There's a picture of a chicken on it.", Color("#7f0000"))
	else: Game.say("You dig a small hole, find nothing in it, and fill it in again.")

# ---------------------------------------------------------------- the goose
static var _leading := false

func _shoo(n: Npc) -> void:
	if Quest.done("goose"): Game.say("The goose is at work. It doesn't have time for this."); return
	n.play("attack", 0.5)
	n.say("HONK")
	Game.player.hurt(mini(1, Game.hp - 1))
	Game.say("You shoo the goose. The goose shoos you back. Two cows were watching.")
	Quest.to("goose", 2)

func _honk(n: Npc) -> void:
	if Quest.done("goose"): Game.say("The goose honks back. You're colleagues now."); return
	if not Quest.at("goose", 3): Game.say("The goose looks at you until you stop."); return
	if not Game.equip.has("body") or Game.equip.body.id != "goose_costume": Game.say("Geese follow the biggest goose. You don't look like a goose at all."); return
	if Game.running: Game.say("You're bouncing about too much. Geese walk. Turn your run off."); return
	_leading = true
	n.scripted = true
	n.say("Honk?")
	Game.say("The goose looks you up and down, and falls in behind. Walk, don't run, to the east side of Willow Pond.")

func _goose() -> Npc:
	for n in Game.world.npcs: if n.id == "the_goose": return n
	return null

func _lead() -> void:
	if not _leading: return
	var n := _goose()
	var p: Player = Game.player
	var why := ""
	if not Game.equip.has("body") or Game.equip.body.id != "goose_costume": why = "The goose sees who you really are."
	elif Game.running: why = "You ran. Geese don't run. They're chased."
	elif n.dist(p.tile) > 5: why = "You got too far ahead, and the goose has lost interest."
	if why != "":
		_leading = false
		n.scripted = false
		n.place(n.spawn)
		Game.say(why + " It goes home.")
		return
	if n.dist(p.tile) > 1:
		var way := Game.world.path_to_entity(n.tile, p)
		if not way.is_empty(): n.travel([way[0]])
	if Rows.POND.has_point(p.tile) and n.dist(p.tile) <= 3:
		_leading = false
		n.scripted = false
		n.say("Honk.")
		Game.say("The goose looks at the pond. It looks at you. It looks at the farm, where there is still so much to do.", Color("#7f0000"))
		Game.world.later(5, func() -> void: n.place(n.spawn))
		Quest.finish("goose")

## Three eggs, and then half a minute's peace.
func _nest(o: WorldObject) -> void:
	if not Game.can_hold("egg"): Game.no_room(); return
	var n := int(o.data.get("eggs", 3))
	Game.player.model.play("bend", 0.6)
	Sfx.play("pickup", 0.6)
	Game.add_item("egg")
	Game.add_xp("farming", 3.0)
	Game.say(["You reach for the third box. Not Yours looks at your hand, and then at you. You take one of Maud's.", "You take an egg from Maud. She makes a note of your face.", "You take an egg from Doris. She pretends that she hasn't noticed."][n - 1])
	o.data["eggs"] = n - 1 if n > 1 else 3
	if n <= 1: o.deplete(50)

func _hive(o: WorldObject) -> void:
	if not Quest.done("goose"): Game.say("There's a goose between you and the honey."); return
	if not Actions.need("farming", 20, "take honey"): return
	if not Game.remove_item("pot"): Game.say("You need an empty pot to put it in."); return
	Game.give("honey")
	Game.add_xp("farming", 42.0)
	Game.note("harvest", "honey")
	Sfx.play("pickup")
	Game.say("You take the honey. The bees say something about it.")
	o.depleted = true
	o.respawn = 250

## The door only opens a hand's width.
func _knock() -> void:
	Sfx.play("door", 0.6)
	if not Quest.at("cake", 2):
		Game.say("You knock. Something moves, a long way back in the house. Nobody comes." if not Quest.done("cake") else "\"Not today,\" says the door. \"Next year. Same day.\"")
		return
	if not Game.has("reeve_cake"): Game.say("You should bring the cake. Marla won't bake it twice without a word or two."); return
	var t := Talk.new()
	t.who = null
	Game.hud.begin_talk(t)
	_deliver(t)

func _deliver(t: Talk) -> void:
	await t.note("You knock. The door opens a hand's width. A hand comes out.")
	await t.me("Your cake. From Marla.")
	Game.remove_item("reeve_cake")
	Quest.finish("cake")
	await t.other("reeve", "Nineteen. Twenty. Twenty-one candles. Is that... no. No, that can't be right.")
	await t.other("reeve", "Thank you. Good night.")
	await t.me("It's ten in the morning.")
	await t.other("reeve", "Good night.")
	Game.hud.end_talk(t)

func talk(t: Talk, who: String, opt: String) -> bool:
	if await Helpers.talk(t, who, opt): return true
	if who != "baker": return false
	match Quest.stage("cake"):
		0:
			await t.npc("You there. Do you have arms? I need somebody with arms.")
			await t.npc("The Reeve orders one cake a year. Always today, always the same one. He never says why, and he never says thank you either, but he pays.")
			if not await Quest.offer(t, "cake", "I have arms. What do you need?", "Not today."): return true
			Game.give("recipe_card")
			await t.item("recipe_card", "Marla gives you her family's recipe card. It's soft at the corners.")
			await t.npc("My gran used it, and hers. Butter, sugar, two eggs, patience. Flour I've got. It's a bakery.")
			await t.npc("Butter comes out of the churn, by the sheep pen. It wants a bucket of milk from the dairy cow. Odile sells buckets.")
			await t.npc("Sugar comes out of beets. There's a patch east of the farm. Boil two of them down on a range or a fire. Eggs come out of hens. The nest boxes are in the pen, south of the square. Not the third one.")
		1:
			if not await t.take([["butter", 1], ["sugar", 1], ["egg", 2]]):
				var miss: Array = []
				for i: Array in [["butter", 1], ["sugar", 1], ["egg", 2]]: if not Game.has(i[0], i[1]): miss.append("two eggs" if i[0] == "egg" else Count.thing(i[0]))
				await t.npc("Not yet. I still want %s. The card says so, and I don't argue with the card." % " and ".join(miss))
				return true
			Game.give("reeve_cake")
			Quest.to("cake", 2)
			await t.item("reeve_cake", "Marla bakes. It takes forty minutes, and she doesn't let you talk for any of them.")
			await t.npc("There. Now you take it to him: the shuttered house by the river, east of the farm. Knock, and don't push.")
			await t.me("How many candles is that?")
			await t.npc("Twenty-one. It's one more every year. I only started counting at twenty.")
		2:
			if not Game.has("reeve_cake"): Game.give("reeve_cake"); await t.npc("You left it on the counter. Fancy leaving a cake.")
			await t.npc("The shuttered house by the river, east of the farm. While it's warm, please. The card's quite firm about that.")
		_: await t.npc("He took it? With his own hand? Well. My ranges are yours, then. You'll burn far less on them than anywhere else.")
	return true

func test(t: Node) -> void:
	await _test_cake(t)
	await load("res://scripts/content/vale/checks.gd").run(self, t)

func _test_cake(t: Node) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	await t.talk("baker", {"I have arms": 1})
	t.check(Quest.at("cake", 1) and Game.has("recipe_card"), "Marla starts the cake")
	t.check(item_act("recipe_card", 0, "Read"), "the card can be read")
	Game.give("bucket")
	var cow: Npc = t.npc("dairy_cow")
	t.near(cow)
	p.interact(cow, "Milk")
	t.ticks(4)
	var churn: WorldObject = t.obj("churn")
	t.near(churn)
	Actions.produce(DB.recipes_for_station("churn")[0], 1, churn)
	t.ticks(8)
	t.check(Game.has("butter") and Game.has("bucket"), "milk churns to butter and the bucket comes back")
	for i in 2:
		var b: WorldObject = t.obj("beet")
		t.near(b)
		p.interact(b, "Pick")
		t.ticks(6)
	t.check(Game.count("beet") == 2, "pick two beets, have %d" % Game.count("beet"))
	Actions.produce(DB.recipes_for_station("fire").filter(func(r: Dictionary) -> bool: return r.out == "sugar")[0], 1)
	t.ticks(6)
	t.check(Game.has("sugar"), "beets boil down to sugar")
	var nest: WorldObject = t.obj("hen_house")
	t.near(nest)
	p.interact(nest, "Take-egg")
	t.ticks(4)
	t.check(Game.count("egg") == 1, "there's an egg in the nest boxes")
	await t.talk("baker", {})
	t.check(Quest.at("cake", 1) and Game.has("butter"), "one egg isn't enough, and nothing is taken")
	t.near(nest)
	for i in 2: p.interact(nest, "Take-egg"); t.ticks(4)
	t.check(Game.count("egg") == 3 and nest.depleted and nest.options().is_empty(), "three eggs, and then the hens are left in peace: %d" % Game.count("egg"))
	t.ticks(52)
	t.check(not nest.depleted and nest.options() == ["Take-egg"], "and then there are more")
	await t.talk("baker", {})
	t.check(Quest.at("cake", 2) and Game.has("reeve_cake") and not Game.has("butter"), "Marla bakes the cake")
	Game.remove_item("reeve_cake")
	await t.talk("baker", {})
	t.check(Game.has("reeve_cake"), "a lost cake can be fetched again")
	var d: WorldObject = t.obj("reeve_door")
	t.near(d)
	Game.hud.auto_talk = func(_o: Array) -> int: return 0
	p.interact(d, "Knock")
	t.ticks(3)
	for i in 30: await t.get_tree().process_frame
	Game.hud.auto_talk = Callable()
	t.check(Quest.done("cake") and not Game.has("reeve_cake") and Game.hud.cur_talk == null, "the Reeve takes the cake")
	Game.quests["cake"] = 1
	for i: String in ["egg", "bucket_milk", "flour"]: Game.give(i)
	await t.talk("baker", {})
	t.check(Quest.at("cake", 1) and Game.has("flour"), "an older save in the middle of the cake can go on")
	t.check(w.is_blocked(Vector2i(82, 87)), "nobody can walk into the Reeve's house")

func killed(n: Npc) -> void: Hunts.killed(n.id)
