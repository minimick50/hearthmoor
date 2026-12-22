extends Pack
## The country round Hearthmoor: butter, sugar and the cake that the Reeve orders once a year.

func _init() -> void: id = "vale"

func tables() -> Dictionary: return {
	"NPCS": {"reeve": {"name": "The Reeve", "examine": "A hand, a sleeve and some darkness.", "model": "human", "look": "reeve", "options": []}},
	"LOOKS": {"reeve": {"skin": "#e8d8c8", "hair": "#d8d8dc", "shirt": "#2a2a38", "legs": "#2a2a38", "head": "#2a2a38", "trim": "#6a5a3a", "feet": "#1a1a20", "show": [], "parts": ["hood", "beard_long", "robe", "sleeves_wide", "skirt", "shoes"]}},
	"OBJECTS": {
		"churn": {"name": "Butter churn", "model": "churn", "opt": ["Churn"], "ex": "It takes one bucket of milk and most of an arm.", "h": 1.1, "station": "churn"},
		"beet": {"name": "Sugar beet", "model": "beet_plant", "opt": ["Pick"], "ex": "Ugly, but sweet underneath.", "h": 0.6, "free": true},
		"reeve_door": {"name": "The Reeve's door", "model": "shut_door", "opt": ["Knock"], "ex": "The paint is new. The hinges have not moved for a long time.", "h": 2.0}}}

func recipes() -> void:
	DB.recipe("cooking", 1, 12.0, {"bucket_milk": 1}, "butter", 1, "churn", [], {"verb": "churn", "anim": "use", "ticks": 4, "returns": ["bucket"]})
	DB.recipe("cooking", 1, 10.0, {"beet": 2}, "sugar", 1, "cook", [], {"verb": "boil", "anim": "use", "sfx": "cook"})
	DB.recipe("cooking", 12, 1.0, {"flour": 1, "butter": 1, "sugar": 1}, "shortbread_dough", 1, "", [], {"ticks": 1, "returns": ["pot"]})
	DB.recipe("cooking", 12, 75.0, {"shortbread_dough": 1}, "shortbread", 1, "range", [], {"ticks": 4, "event": "cook", "verb": "bake", "anim": "use", "sfx": "cook", "burn": 42})

func gifts() -> Array: return ["beet", "reeve_cake", "recipe_card"]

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

func item_options(item: String) -> Array: return ["Read"] if item == "recipe_card" else []

func item_act(item: String, _slot: int, opt: String) -> bool:
	if item != "recipe_card" or opt != "Read": return false
	for l: String in ["In a cold bowl, beat the butter.", "Whisk in the sugar.", "Add the eggs, one at a time.", "Introduce the flour as if it were shy.", "Tin, oven, forty minutes.", "Eat none of it.", "Deliver it warm."]: Game.say(l, Color("#5a3a1a"))
	return true

func act(o: WorldObject, _opt: String) -> bool:
	match o.id:
		"churn":
			if not Game.has("bucket_milk"): Game.say("You need a bucket of milk to churn. The dairy cow is over in the sheep pen."); return true
			var list: Array[Dictionary] = []
			for r in DB.recipes_for_station("churn"): list.append(r)
			Game.hud.open_make(list, o)
		"reeve_door": _knock()
		_: return false
	return true

## The door only opens a hand's width.
func _knock() -> void:
	Sfx.play("door", 0.6)
	if not Quest.at("cake", 2):
		Game.say("You knock. Something moves, a long way back in the house. Nobody comes." if not Quest.done("cake") else "\"Not today,\" says the door. \"Next year. Same day.\"")
		return
	if not Game.has("reeve_cake"): Game.say("You should bring the cake. Marla will not bake it twice without a word or two."); return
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

func talk(t: Talk, who: String, _opt: String) -> bool:
	if who != "baker": return false
	match Quest.stage("cake"):
		0:
			await t.npc("You there. Do you have arms? I need somebody with arms.")
			await t.npc("The Reeve orders one cake a year. Always today, always the same one. He never says why, and he never says thank you either, but he pays.")
			if not await Quest.offer(t, "cake", "I have arms. What do you need?", "Not today."): return true
			Game.give("recipe_card")
			await t.item("recipe_card", "Marla gives you her family's recipe card. It is soft at the corners.")
			await t.npc("My gran used it, and hers. Butter, sugar, two eggs, patience. Flour I've got. It's a bakery.")
			await t.npc("Butter comes out of the churn, by the sheep pen. It wants a bucket of milk from the dairy cow. Odile sells buckets.")
			await t.npc("Sugar comes out of beets. There's a patch east of the farm. Boil two of them down on a range or a fire. Eggs come out of hens.")
		1:
			if not await t.take([["butter", 1], ["sugar", 1], ["egg", 2]]):
				var miss: Array = []
				for i: Array in [["butter", 1], ["sugar", 1], ["egg", 2]]: if not Game.has(i[0], i[1]): miss.append("two eggs" if i[0] == "egg" else DB.item_name(i[0]).to_lower())
				await t.npc("Not yet. I still want %s. The card says so, and I don't argue with the card." % " and ".join(miss))
				return true
			Game.give("reeve_cake")
			Quest.to("cake", 2)
			await t.item("reeve_cake", "Marla bakes. It takes forty minutes, and she does not let you talk for any of them.")
			await t.npc("There. Now you take it to him: the shuttered house by the river, east of the farm. Knock, and don't push.")
			await t.me("How many candles is that?")
			await t.npc("Twenty-one. It's one more every year. I only started counting at twenty.")
		2:
			if not Game.has("reeve_cake"): Game.give("reeve_cake"); await t.npc("You left it on the counter. Fancy leaving a cake.")
			await t.npc("The shuttered house by the river, east of the farm. While it's warm, please. The card's quite firm about that.")
		_: await t.npc("He took it? With his own hand? Well. My ranges are yours, then. You'll burn far less on them than anywhere else.")
	return true

func test(t: Node) -> void:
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
	Game.give("egg")
	await t.talk("baker", {})
	t.check(Quest.at("cake", 1) and Game.has("butter"), "one egg is not enough, and nothing is taken")
	Game.give("egg")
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
