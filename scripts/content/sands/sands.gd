extends Pack
## The Long Dry: a desert in the east, and the walled city of Tamarisk, which has been keeping its King's supper warm for four hundred years.
## Quests: Supper for Nobody, The Camel Is Never Wrong, Not After Sunset, The Latecomer.
const Map := preload("map.gd")
const Rows := preload("rows.gd")
const Race := preload("race.gd")
const Light := preload("light.gd")
const Temper := preload("temper.gd")
const Words := preload("words.gd")

func _init() -> void: id = "sands"
func tables() -> Dictionary: return Rows.tables(self)
func build(m: MapData) -> void: Map.build(m)
func build_late(m: MapData) -> void: Map.build_late(m)
static func at(x: int, z: int) -> Vector2i: return Map.AT + Vector2i(x, z)
static func flag(k: String) -> int: return int(Game.flags.get(k, 0))
## The harbour, the far side of the dunes, and the far side of the red rope.
func arrivals() -> Array[Vector2i]: return [at(20, 72), at(158, 64), Temper.hall().position + Vector2i(11, 11), Temper.hall().position + Vector2i(9, 41)]
func nine_here() -> bool: return Quest.stage("supper") >= 3
func temper_brain(n: Npc) -> bool: return Temper.brain(n)
static func fish() -> String:
	for i: String in ["sardine", "herring", "trout", "salmon", "tuna", "swordfish", "eel", "pike", "sand_carp", "noonfish", "shark"]: if DB.items.has(i) and Game.has(i): return i
	return ""

func gifts() -> Array: return ["clay_ticket", "stamped_ticket", "night_page", "rosette", "racing_cape", "camel_boots", "camel_treat", "dates", "waterskin_full", "sherd_a", "sherd_b", "sherd_c", "teaspoon", "dig_hat", "scarab_ring", "tagine_pot", "cardamom_coffee", "greater_ranging_potion_1", "greater_ranging_potion_2"]

func gaffer() -> Array: return [
	["supper", "Four hundred years of suppers, and nobody at the table. I once waited that long for a pie. It was worth it."],
	["camel", "I had a camel once. It was a donkey, but it was very tall, and it was never wrong either."],
	["sunset", "One minute late, was he? My mother would have done the same. My mother DID do the same."],
	["latecomer", "So he got his supper in the end. Was it still warm? It never is, you know. That's how you can tell it's home."]]

func recipes() -> void:
	var cook := {"ticks": 4, "event": "cook", "verb": "cook", "anim": "use", "sfx": "cook"}
	DB.recipe("cooking", 50, 144.0, {"raw_sand_carp": 1}, "sand_carp", 1, "cook", [], cook.merged({"burn": 84, "verb": "bake"}, true))
	DB.recipe("cooking", 64, 178.0, {"raw_noonfish": 1}, "noonfish", 1, "cook", [], cook.merged({"burn": 94, "verb": "grill"}, true))
	DB.recipe("cooking", 60, 185.0, {"sand_carp": 1, "onion": 1, "desert_salt": 1, "cardamom": 1}, "royal_tagine", 1, "cook", ["tagine_pot"], cook.merged({"burn": 90, "quest": "supper"}, true))
	DB.recipe("cooking", 35, 62.0, {"cardamom": 2, "bucket_water": 1}, "cardamom_coffee", 1, "cook", [], cook.merged({"verb": "brew", "returns": ["bucket"]}, true))
	DB.recipe("cooking", 30, 22.0, {"dates": 3, "desert_salt": 1}, "camel_treat", 3, "", [], {"ticks": 2, "verb": "roll"})
	# clay
	var pot := {"event": "craft", "anim": "use"}
	DB.recipe("crafting", 36, 18.0, {"fine_clay": 1}, "unfired_jar", 1, "potters_wheel", [], pot.merged({"verb": "throw"}))
	DB.recipe("crafting", 52, 30.0, {"fine_clay": 2}, "unfired_tagine", 1, "potters_wheel", [], pot.merged({"verb": "throw"}))
	DB.recipe("crafting", 36, 24.0, {"unfired_jar": 1}, "clay_jar", 1, "kiln", [], pot.merged({"verb": "fire", "sfx": "fire"}))
	DB.recipe("crafting", 52, 38.0, {"unfired_tagine": 1}, "tagine_pot", 1, "kiln", [], pot.merged({"verb": "fire", "sfx": "fire"}))
	for r: Array in [["helm", 64, 2], ["shield", 66, 3], ["platelegs", 68, 3], ["platebody", 72, 5]]:
		DB.recipe("crafting", r[1], 95.0 * r[2], {"royal_clay": r[2]}, "sunbaked_" + r[0], 1, "kiln", [], pot.merged({"verb": "fire", "sfx": "fire", "ticks": 5, "quest": "latecomer"}))
	# hides, cloth and jewels
	var sew := {"verb": "sew", "event": "craft", "ticks": 3}
	DB.recipe("crafting", 18, 22.0, {"leather": 1, "thread": 1}, "waterskin", 1, "", ["needle"], sew)
	DB.recipe("crafting", 44, 72.0, {"jerboa_tuft": 2, "cloth": 1, "thread": 1}, "headwrap", 1, "", ["needle"], sew)
	DB.recipe("crafting", 50, 30.0, {"skink_skin": 1, "desert_salt": 1}, "cured_skinkhide", 1, "", [], {"verb": "cure", "ticks": 2})
	for r: Array in [["vambraces", 56, 1], ["coif", 57, 1], ["chaps", 60, 2], ["body", 63, 3]]: DB.recipe("crafting", r[1], 72.0 * r[2], {"cured_skinkhide": r[2], "thread": 1}, "skinkhide_" + r[0], 1, "", ["needle"], sew)
	DB.recipe("crafting", 56, 80.0, {"silk": 3, "dusk_wing": 1}, "duskweave", 1, "loom", [], {"verb": "weave", "anim": "use"})
	for r: Array in [["hood", 58, 1], ["bottom", 60, 2], ["top", 62, 3]]: DB.recipe("crafting", r[1], 78.0 * r[2], {"duskweave": r[2], "thread": 1}, "duskweave_" + r[0], 1, "", ["needle"], sew)
	DB.recipe("crafting", 48, 80.0, {"turquoise": 1}, "cut_turquoise", 1, "", ["chisel"], {"verb": "cut", "ticks": 2})
	for r: Array in [["ring", 52, 76.0], ["amulet", 58, 92.0]]: DB.recipe("crafting", r[1], r[2], {"gold_bar": 1, "cut_turquoise": 1}, "turquoise_" + r[0], 1, "furnace", [], {"verb": "craft", "anim": "use"})
	DB.recipe("crafting", 62, 165.0, {"tamarisk_logs": 2, "cut_turquoise": 1, "gold_bar": 1, "fire_rune": 100}, "noon_staff", 1, "", ["chisel"], {"verb": "make", "event": "craft", "ticks": 4})
	DB.recipe("fletching", 58, 58.0, {"tamarisk_logs": 1}, "tamarisk_shortbow_u", 1, "", ["knife"], {"verb": "carve"})
	DB.recipe("fletching", 58, 58.0, {"tamarisk_shortbow_u": 1, "bowstring": 1}, "tamarisk_shortbow", 1, "", [], {"ticks": 2, "verb": "string"})
	DB.recipe("herblore", 64, 150.0, {"ranging_potion_3": 1, "scorpion_sting": 2}, "greater_ranging_potion_3", 1, "", [], {"ticks": 2, "event": "brew", "verb": "mix", "sfx": "drink"})

# ---------------------------------------------------------------- things to click
func act(o: WorldObject, opt: String) -> bool:
	match o.id:
		"ship_sign", "caravan_post": Travel.open(o.data.travel[0], o.data.travel[1])
		"date_palm": _dates(o)
		"fish_dune", "fish_noon": Actions.fish(o, opt)
		"kiln", "potters_wheel": _clay(o)
		"sands_well", "sands_fountain":
			if opt == "Read": _well(o); return true
			if not Game.has("waterskin"): return false
			var n := Game.count("waterskin")
			Game.remove_item("waterskin", n)
			Game.give("waterskin_full", n)
			Game.say("You fill the waterskin%s. It gurgles, which is good manners here." % ("" if n == 1 else "s"))
			Sfx.play("splash", 0.6)
			return not (Game.has("bucket") or Game.has("vial"))
		"gate_rule": _rule()
		"gnomon_plate": _gnomon()
		"palace_well":
			if opt == "Climb-down" and Quest.stage("supper") >= 3: return false
			Game.say("It is dry, and dark, and it goes down a long way. Something at the bottom goes clink." if Quest.stage("supper") < 3 else "There is a light down there, and a small voice, counting.")
		"supper_table": _table()
		"supper_slot": _slot(opt)
		"dune_cairn": _cairn(o)
		"haze_gate": Game.say("You climb for a while. When you get to the top you are at the bottom, on the same side. You would need somebody who knows the way.")
		"night_shelf": _shelf()
		"sun_mirror": _mirror(o)
		"sunstone": Game.say("It drinks the sun in at the top and pours it out to the east, about as high as your chin.")
		"tomb_door": _tomb(opt)
		"dig_spot": _sift(o)
		"queue_rules":
			Game.flags["queue_rules"] = 1
			for l: String in ["1. NO STAMP WITHOUT THE STAMP BEFORE IT.", "2. WHOEVER IS FIRST IN THE QUEUE NEEDS NO STAMP BEFORE THEM.", "3. THE QUEUE STARTS AT THE DESK THAT FACES THE KING'S DOOR."]: Game.say(l, Color("#5a3a1a"))
		"temper_gate": Game.say("The rope is only a rope. You find that you cannot bring yourself to do it. You do not have three stamps.")
		"temper_seat": _seat(opt)
		_: return false
	return true

func npc_act(n: Npc, opt: String) -> bool:
	match n.id:
		"marl":
			if opt != "Sail": return false
			var stops := ["saltwhistle", "tallowgate", "tamarisk"]
			var near := 0
			for i in 3: if n.dist(Vector2i(Map.SHIP_AT[i][0], Map.SHIP_AT[i][1])) < n.dist(Vector2i(Map.SHIP_AT[near][0], Map.SHIP_AT[near][1])): near = i
			Travel.open("ship", stops[near])
		"umber":
			if opt == "Race": Race.menu()
			elif opt == "Spend-rosettes": Race.shop()
			else: return false
		"regret", "regret_walk", "camel":
			if opt != "Pat": return false
			Game.say(["The camel lets you. It is keeping a list.", "It is like patting a warm carpet that dislikes you.", "The camel leans on you. You are now part of the camel's plans.", "It looks over your head at something better."].pick_random())
		_: return false
	return true

func item_options(item: String) -> Array:
	if item in ["waterskin_full", "cardamom_coffee"]: return ["Drink"]
	if item in ["clay_ticket", "stamped_ticket", "night_page"]: return ["Read"]
	return []

func item_act(item: String, slot: int, opt: String) -> bool:
	if opt == "Read":
		match item:
			"clay_ticket": Game.say("Lines and dots, pressed in with a thumb. At the top there is a small crown." if Quest.stage("camel") < 5 else "PLEASE WAIT. You will be seen SHORTLY.")
			"stamped_ticket": Game.say("NAME: yes. HOUR: yes. REASON: it is morning.")
			"night_page": 
				Game.say("\"Sunset. Gate shut. One minute after: a man, wet, says he is the King. Read him the rule.\"", Color("#5a3a1a"))
				Game.say("\"He said he wrote it. Told him that in that case he would know. He said thank you, and went to sit down.\"", Color("#5a3a1a"))
			_: return false
		return true
	if opt != "Drink" or not item in ["waterskin_full", "cardamom_coffee"]: return false
	if Game.player.eat_cd > 0: return true
	Game.player.eat_cd = 3
	Game.remove_at(slot)
	Game.energy = minf(100.0, Game.energy + (15.0 if item == "waterskin_full" else 40.0))
	Game.heal(1 if item == "waterskin_full" else 3)
	Game.player.play("eat", 0.6)
	Sfx.play("drink")
	Game.stats_changed.emit()
	if item == "waterskin_full":
		Game.give("waterskin")
		Game.note("drink", "water")
		Game.say("It is warm, and it tastes of leather, and it is the best thing you have ever drunk.")
	else:
		Game.note("drink", "coffee")
		Game.say("Your hair stands up. Then the rest of you does.")
	return true

func use_on(e: Entity, item: String, _slot: int) -> bool:
	if e is Npc and e.id == "kings_temper" and item in ["bucket_water", "waterskin_full"]: Temper.cool(item); return true
	if not e is WorldObject: return false
	if e.id == "gate_rule" and item == "chisel": _rule(); return true
	if e.id == "supper_table" and item == fish(): _table(); return true
	if e.id in ["sands_well", "sands_fountain"] and item == "waterskin": act(e, "Fill"); return true
	if e.id in ["kiln", "potters_wheel"]: _clay(e); return true
	return false

func _dates(o: WorldObject) -> void:
	if not Game.can_hold("dates", 1): Game.say("Your satchel is full."); return
	var n := randi_range(2, 4)
	Game.player.model.play("climb", 0.8)
	Game.player.busy = 2
	Sfx.play("pickup", 0.6)
	Game.give("dates", n)
	Game.note("harvest", "dates", n)
	Game.say("You go up quickly, and come down more quickly than that. %d dates." % n)
	o.deplete(70)

func _clay(o: WorldObject) -> void:
	if DB.recipes_for_station(o.id).any(func(r: Dictionary) -> bool: return Actions.can_make(r)): Actions.station(o)
	else: Game.say("You need fine clay for the wheel. Tibb sells some, and there is more in the Dry Throat." if o.id == "potters_wheel" else "You have nothing to fire. Shape some clay on a potter's wheel first.")

func _well(o: WorldObject) -> void:
	if o.tile != at(47, 84): Game.say("It says: WELL. Somebody has added: ENOUGH."); return
	for l: String in ["DUG IN THE MONTH OF KITES. DUG DEEPER IN THE MONTH OF ONIONS. DRY IN THE MONTH OF DUST.", "B. HAS GONE TO LOOK FOR MORE. HE SAYS HE WILL NOT BE LONG."]: Game.say(l, Color("#5a3a1a"))
	_learn(2)

func _gnomon() -> void:
	Game.say("RAISED BY BELSHAR THE PROMPT AND FINISHED IN THE TWELFTH YEAR, THE YEAR OF NO RAIN. IT IS ALREADY RIGHT. ARE YOU?", Color("#5a3a1a"))
	_learn(1)

## The three old stones that say which night it was.
func _learn(bit: int) -> void:
	if not Quest.at("sunset", 1) or flag("sunset_know") & bit != 0: return
	Game.flags["sunset_know"] = flag("sunset_know") | bit
	Game.say("That is worth writing down." if flag("sunset_know") != 7 else "That is all three: the year, the month and the hour. Now for the night books, upstairs in the House of Hours.", Color("#7f0000"))

# ---------------------------------------------------------------- the rule at the gate
const CARVED := ["", "MICE", "MONDAYS", "MOST PEOPLE"]
func _rule() -> void:
	var last: String = CARVED[clampi(flag("sands_rule"), 0, 3)]
	if last != "": Game.say("THE GATE SHUTS AT SUNSET. NO EXCEPTIONS. NOT EVEN %s." % last, Color("#5a3a1a")); return
	Game.say("THE GATE SHUTS AT SUNSET. NO EXCEPTIONS. NOT EVEN M... The end has been worn away by four hundred years of people leaning on it.", Color("#5a3a1a"))
	_learn(4)
	if not Quest.at("latecomer", 4): return
	if not Game.has_tool("chisel"): Game.say("A chisel would finish it. Wadi sells them, and so does Lapis Dray."); return
	Game.hud.choose("NOT EVEN M... What should it say?", ["...MICE.", "...MONDAYS.", "...MOST PEOPLE.", "Leave it for now."], func(i: int) -> void:
		if i > 2: return
		Game.flags["sands_rule"] = i + 1
		Game.player.play("craft", 1.2)
		Sfx.play("mine")
		Quest.to("latecomer", 5)
		Game.say(["You carve it neatly. It no longer says anything at all about kings.", "You carve it neatly. Nobody has ever arrived on a Monday on purpose.", "You carve it neatly. Strictly speaking, a king is not most people."][i], Color("#7f0000")))

# ---------------------------------------------------------------- the King's table
const PLACES := ["the far left", "the left, beside the plate", "the middle", "the right, beside the plate", "the far right"]
const SETTING := ["The spoon", "The napkin", "The plate", "The knife", "The cup"]

func _table() -> void:
	match Quest.stage("supper"):
		0: Game.say("One plate, one cup, one very old napkin. The chair has never been sat in. The food looks good.")
		1:
			Quest.to("supper", 2)
			Game.say("The plate is clean, and there is clay dust on the cloth. Under the plate are three notes, all in capitals:")
			for l: String in ["THE CUP GOES ON THE FAR RIGHT.", "KNIFE BESIDE THE CUP.", "SPOON FARTHEST FROM THE KNIFE. PLATE IN THE MIDDLE."]: Game.say(l, Color("#5a3a1a"))
		2:
			if fish() == "": Game.say("The table wants laying properly, and it wants a supper: any cooked fish would do."); return
			_lay([])
		_: Game.say("Laid for one. These days somebody comes." if Quest.done("latecomer") else "Laid for one, the way HE likes it.")

func _lay(so_far: Array) -> void:
	if so_far.size() == 5:
		if so_far != [0, 1, 2, 3, 4]: Game.say("You step back. It is a table. It is not HIS table. The notes were quite clear."); return
		Game.remove_item(fish())
		Quest.to("supper", 3)
		_midnight()
		return
	var left: Array = range(5).filter(func(i: int) -> bool: return not i in so_far)
	left.shuffle()
	Game.hud.choose("What goes on %s?" % PLACES[so_far.size()], left.map(func(i: int) -> String: return SETTING[i] + "."), func(k: int) -> void: _lay(so_far + [left[k]]))

## Somebody small comes out of the well.
func _midnight() -> void:
	Scene.begin()
	await Scene.fade_out()
	Game.say("You hide in the pantry, behind a jar. Midnight comes. The jar beside you turns out to be an onion jar.")
	var well := at(59, 48)
	Game.player.place(at(60, 51))
	Game.world.region_check(true)
	await Scene.look(well, 25.0, 46.0, 8.0, 0.0)
	await Scene.fade_in()
	var n := Scene.actor("sands_nine", well)
	Sfx.play("click")
	await Scene.say(n, "SUPPER.", 1.8)
	await Scene.walk(n, at(58, 49))
	await Scene.say(n, "KNIFE BESIDE THE CUP. GOOD.", 2.4)
	await Scene.walk(n, well)
	await Scene.say(n, "HE WILL BE PLEASED.", 2.2)
	Scene.gone(n)
	await Scene.fade_out(0.4)
	await Scene.fade_in(0.4)
	Scene.finish()
	Game.world._wake()
	Game.say("The small clay man goes back down the dry well with the supper. You could follow him.", Color("#7f0000"))

func _slot(opt: String) -> void:
	if Quest.stage("sunset") >= 5:
		if opt == "Go-through": Actions.travel_fade(_spring(), "The door is open now. There is a cool wind, and the sound of water.")
		else: Game.say("The slot is empty. The door stands open. GOOD MORNING, it says.")
		return
	Game.say("A slot, a plate wide. You put your ear to it. A long way off, somebody is saying \"any moment now\"." if opt == "Look-at" else "It is shut. A line of small letters says WE OPEN IN THE MORNING.")

static func _spring() -> Vector2i:
	for o in Game.world.objects: if o.id == "spring_way": return o.tile + Vector2i(0, 1)
	return at(20, 72)

# ---------------------------------------------------------------- across the dunes
## What Regret does at each cairn, and which way is right: 0 left, 1 straight on, 2 right.
const READING := [
	["Regret looks left. She looks straight ahead. She will not look right.", 2, "north-east"],
	["Regret admires the view on the right. She admires the view in front. There is nothing on the left, says Regret.", 0, "north-west"],
	["Regret stares straight ahead, and only straight ahead. Then she spits on your boot.", 1, "north-east"],
	["Regret looks left. She looks right. She looks at the sky. She does not mention what is in front of her.", 1, "south-east"],
	["Regret spits. Then she gazes to the left, like somebody in a painting.", 0, "east"]]
static var _regret: Npc
static var _ambush: Array[Npc] = []

func _cairn(o: WorldObject) -> void:
	var n: int = o.data.n
	if Quest.stage("camel") < 3: Game.say("A heap of stones. There is another one over there, or there was a moment ago."); return
	if Quest.stage("camel") > 3: Game.say("It is only a heap of stones, now that you know where it is."); return
	var now := flag("camel_at")
	if n < now: Game.say("Regret has already given this one her opinion. The next cairn is to the %s." % READING[now - 1][2]); return
	if n > now: Game.say("Regret sits down. She has not finished with the last cairn, and neither have you."); return
	if not _ambush.is_empty(): Game.say("This is not the moment."); return
	Game.hud.choose(READING[n][0], ["Go left.", "Go straight on.", "Go right.", "Ask her again."], func(i: int) -> void:
		if i == 3: return
		if i != READING[n][1]:
			Game.flags["camel_at"] = 0
			Game.hud.fade()
			Game.player.teleport(at(Map.CAIRNS[0][0], Map.CAIRNS[0][1] + 1))
			_drop_regret()
			Game.say("You walk for an hour and arrive at a heap of stones. It is the first one. Regret looks at you for some time.")
			return
		if n < 4:
			Game.flags["camel_at"] = n + 1
			Sfx.play("pickup")
			Game.say("The sand opens, and shuts again behind you. The next cairn is to the %s." % READING[n][2])
			return
		_raid())

func _raid() -> void:
	Game.say("The sand thins out. There is a gap in the rocks, and in the gap there are three people with scarves on, waiting for a caravan.", Color("#7f0000"))
	for d: Vector2i in [Vector2i(2, -2), Vector2i(3, 0), Vector2i(2, 2)]:
		var n := Game.world._add_npc("ambush_raider", at(Map.CAIRNS[4][0], Map.CAIRNS[4][1]) + d, 6)
		n.temp = true
		n.target = Game.player
		_ambush.append(n)
	Game.world._wake()
	_ambush[0].say("Your water or your life!", 3.0)

func _dunes() -> void:
	if not _ambush.is_empty():
		_ambush = _ambush.filter(func(n: Npc) -> bool: return is_instance_valid(n))
		if Game.player.dying or Game.player.tile.distance_to(at(Map.CAIRNS[4][0], Map.CAIRNS[4][1])) > 26.0:
			for n in _ambush: Game.world.remove_npc(n)
			_ambush.clear()
	var here := Rect2i(at(98, 14), Vector2i(58, 80)).has_point(Game.player.tile)
	if not Quest.at("camel", 3) or not here or Game.aboard: _drop_regret(); return
	if not is_instance_valid(_regret):
		_regret = Game.world._add_npc("regret_walk", Game.player.tile + Vector2i(1, 1), 0)
		_regret.temp = true
		_regret.scripted = true
		Game.world._wake()
	if _regret.dist(Game.player.tile) > 14: _regret.place(Game.player.tile)
	elif _regret.dist(Game.player.tile) > 2:
		var way := Game.world.find_path(_regret.tile, Game.player.tile)
		if way.size() > 1: _regret.travel(way.slice(0, 2 if way.size() > 4 else 1))

func _drop_regret() -> void:
	if is_instance_valid(_regret): Game.world.remove_npc(_regret)
	_regret = null

# ---------------------------------------------------------------- the night books
const YEARS := ["The second year.", "The twelfth year.", "The twentieth year.", "The year of the goose."]
const MONTHS := ["The month of Kites.", "The month of Onions.", "The month of Dust.", "The month of Rain."]
const HOURS := ["Dawn.", "Noon.", "Sunset.", "Midnight."]

func _shelf() -> void:
	if not Quest.at("sunset", 1): Game.say("\"Night. Nothing.\" \"Night. Nothing.\" \"Night. A cat.\" \"Night. Nothing.\" It is oddly soothing."); return
	Game.hud.choose("Which year?", YEARS, func(y: int) -> void:
		Game.hud.choose("Which month?", MONTHS, func(m: int) -> void:
			Game.hud.choose("Which hour?", HOURS, func(h: int) -> void:
				if [y, m, h] != [1, 2, 2]: Game.say("\"%s\" It was a quiet one. The answer is written down somewhere old: the Gnomon, the oldest well, the west gate." % ["Night. Nothing.", "A cat. It was let in.", "Nothing. Then rain, but only on Dennet.", "Nothing, and a good deal of it."][(y + m + h) % 4]); return
				Quest.to("sunset", 2)
				Game.give("night_page")
				Game.say("Here it is. \"Sunset. Gate shut. One minute after: a man, wet, says he is the King. Read him the rule.\" You copy out the whole page.", Color("#7f0000")))))

# ---------------------------------------------------------------- the mirrors and the door
func _mirror(o: WorldObject) -> void:
	match Quest.stage("sunset"):
		0, 1, 2, 3: Game.say("The silver has gone black. You can see the outline of somebody who needs a hat."); return
	if Quest.stage("sunset") >= 5: Game.say("It is morning, and it had better stay that way. You leave it alone."); return
	Light.turn(o.data.n)
	if not Light.lit(): Game.say("You swing the mirror round, and the light goes with it."); return
	Quest.to("sunset", 5)
	Light.show()
	Sfx.play("bell")
	Game.say("The light runs from mirror to mirror and lands on the door. Something behind it yawns. \"GOOD MORNING,\" says the door, and opens.", Color("#7f0000"))

func _tomb(opt: String) -> void:
	if Quest.stage("sunset") >= 5:
		if opt == "Knock": Game.say("\"GOOD MORNING,\" says the door. \"WE ARE OPEN. PLEASE TAKE A TICKET.\""); return
		for o in Game.world.objects: if o.id == "tomb_steps": Actions.travel_fade(o.tile + Vector2i(0, -1), "The steps go down and down. At the bottom there is a queue.")
		return
	Game.say("You knock. After a while a voice says: \"WE OPEN IN THE MORNING.\"" if opt == "Knock" else "It is shut. WE OPEN IN THE MORNING, it says, in letters as long as your arm. It is the middle of the day.")

func _seat(opt: String) -> void:
	if Temper.here(): Game.say("It is not in the chair any more. It is behind you."); return
	if Quest.at("latecomer", 3) or Quest.done("latecomer") and opt == "Disturb": Temper.rise(); return
	Game.say("The King has gone home. He left his temper here. It is still waiting, if you want to be shouted at." if Quest.done("latecomer") else "There is something under the cushion. It is growling.")

# ---------------------------------------------------------------- the dig
func _sift(o: WorldObject) -> void:
	if not Quest.done("camel"): Game.say("Dr. Sprake says that nobody digs until she has read your ticket."); return
	if not Actions.need("mining", 35, "sift this without breaking it"): return
	if not Game.has_tool("spade"): Game.say("You need a spade. Wadi sells them in Tamarisk."); return
	if Game.free_slots() == 0: Game.say("Your satchel is full of the past already."); return
	var p: Player = Game.player
	p.model.hold("spade", "")
	p.face_target = o
	p.start("dig", 4, func() -> bool:
		if o.depleted: return Actions._end_gather()
		Sfx.play("bury", 0.6)
		if randf() > 0.40 + Game.lvl("mining") * 0.004: return true
		Game.add_xp("mining", 40.0)
		var r := randf()
		if r < 0.62: var s: String = ["sherd_a", "sherd_b", "sherd_c"].pick_random(); Game.give(s); Game.say("A %s. It fits something." % DB.item_name(s).to_lower())
		elif r < 0.74: Game.give("teaspoon"); Game.say("Another teaspoon. Somebody will be thrilled.")
		elif r < 0.90: var n := randi_range(20, 110); Game.give("coins", n); Game.say("%d coins, with a very punctual face on them." % n)
		elif r < 0.9985: Game.give("fine_clay"); Game.say("A lump of clay that never got to be anything.")
		else: Game.give("scarab_ring"); Game.say("Something in the sand walks on to your finger, and stays there.", Color("#7f0000")); Game.note("rare", "scarab_ring")
		Game.note("search", "dig")
		o.deplete(16)
		return Actions._end_gather())

# ---------------------------------------------------------------- what happens by itself
func started() -> void:
	_regret = null
	_ambush.clear()
	Temper.foe = null
	Race.reset()
	_fares()
	_evening(false)
	Game.world.refresh_conditions()
	Light.show()

## The first tier of area tasks makes the ship free.
func _fares() -> void:
	var free := Goals.claimed("sands", "easy")
	for s: String in DB.TRAVEL.ship.stops: DB.TRAVEL.ship.stops[s].price = 0 if free else (120 if s == "tamarisk" else 60)

## The sun goes down over the city once, at the end.
const DAY := ["#5a9ccc", "#e6d2ac", 34.0, 64.0, "#d2ccc6", 0.68, "#fff2d0", 0.98]
const DUSK := ["#4a3f6e", "#e08a5a", 26.0, 60.0, "#a898b8", 0.62, "#ffb07a", 0.70]
static func _evening(on: bool) -> void: World.CLIMATES["tamarisk"] = (DUSK if on else DAY).duplicate()

func tick() -> void:
	Race.tick()
	Temper.tick()
	_dunes()

func entered(area: String) -> void: if not area in ["", "Tamarisk"]: _evening(false)

func noted(kind: String, what: String, _n: int) -> void:
	if kind == "diary" and what == "sands_easy": _fares()
	if kind == "fish" and what == "raw_sand_carp" and Goals.claimed("sands", "medium") and randf() < 0.2 and Game.can_hold("raw_sand_carp"): Game.add_item("raw_sand_carp"); Game.say("It has brought a friend.")

func killed(n: Npc) -> void:
	if n in _ambush:
		_ambush.erase(n)
		if _ambush.is_empty() and Quest.at("camel", 3):
			Quest.to("camel", 4)
			Game.world.refresh_conditions()
			Game.say("The last one falls over, apologises and leaves. The dune in the gap gets up and walks off. The way to the dig is open.", Color("#7f0000"))
	if Temper.fell(n) and Quest.at("latecomer", 3):
		Quest.to("latecomer", 4)
		Game.say("The Temper goes down like a dune in the wind. The King breathes out. It takes him nearly a minute.", Color("#7f0000"))

## The King comes home.
func homecoming() -> void:
	Scene.begin()
	await Scene.fade_out()
	_evening(true)
	Game.player.place(at(37, 74))
	Game.world.region_check(true)
	Game.world.stream(true)
	await Scene.look(at(33, 72), -70.0, 28.0, 11.0, 0.0)
	var king := Scene.actor("king_ghost", at(24, 72))
	await Scene.fade_in(1.0)
	await Scene.walk(king, at(32, 72))
	var warden: Npc = null
	for n in Game.world.npcs: if n.id == "gate_guard" and n.dist(at(36, 70)) < 6: warden = n
	if warden: await Scene.say(warden, "It's after sunset, sir.", 2.4)
	await Scene.say(king, "I know. I wrote it.", 2.4)
	if warden: await Scene.say(warden, "It says %s, sir. You're not %s." % [CARVED[clampi(flag("sands_rule"), 1, 3)].to_lower(), ["mice", "a Monday", "most people"][clampi(flag("sands_rule") - 1, 0, 2)]], 3.0)
	await Scene.say(king, "No. I suppose I'm not.", 2.6)
	await Scene.walk(king, at(39, 72))
	await Scene.fade_out(0.8)
	Scene.gone(king)
	Game.player.place(top_floor(9, 6))
	Game.world.region_check(true)
	Game.world.stream(true)
	await Scene.look(top_floor(9, 4), 15.0, 42.0, 8.0, 0.0)
	king = Scene.actor("king_ghost", top_floor(9, 3))
	await Scene.fade_in(0.8)
	await Scene.say(king, "It's gone cold.", 2.6)
	await Scene.say(king, "It's perfect.", 2.6)
	Scene.gone(king)
	Scene.finish()
	Quest.finish("latecomer")
	Game.world._wake()

## A tile in the King's dining room.
static func top_floor(x: int, z: int) -> Vector2i:
	for o in Game.world.objects: if o.id == "supper_table": return o.tile + Vector2i(x - 8, z - 4)
	return at(66, 60)

func talk(t: Talk, who: String, _opt: String) -> bool: return await Words.talk(self, t, who)
func test(t: Node) -> void: await load("res://scripts/content/sands/checks.gd").run(self, t)

func shots(t: Node) -> void: await load("res://scripts/content/sands/shots.gd").run(self, t)
