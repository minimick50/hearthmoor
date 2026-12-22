extends Pack
## The Ashfields and the Four Seas: six quests, bigger islands, three outer islands, and what lies under all of them.
const Map := preload("map.gd")
const Caves := preload("caves.gd")
const Ash := preload("ash.gd")
const Isles := preload("isles.gd")
const North := preload("north.gd")
const Bosses := preload("bosses.gd")
const Run := preload("run.gd")
const RowsAsh := preload("rows_ash.gd")
const RowsSeas := preload("rows_seas.gd")

func _init() -> void: id = "seas"

## Both halves of the rows, put together. Lists are joined, and tables merged.
func tables() -> Dictionary:
	var out := RowsAsh.tables(self)
	var more := RowsSeas.tables(self)
	for k: String in more:
		if not out.has(k): out[k] = more[k]
		elif out[k] is Array: (out[k] as Array).append_array(more[k])
		else: (out[k] as Dictionary).merge(more[k])
	out["TRACKS"] = {"ash": ["Misfiled", "The Ashfields, and the road under them."], "gull": ["Eleven Miles of Light", "Gull Rock and Coconut Key."], "frost": ["Laugh Quietly", "Frostholm, and the ice beyond it."], "ember": ["The One Tune", "Cinder Isle, and under it."]}
	out["VOICES"] = {"gull": ["gull", 18.0], "admiral": ["gull", 10.0], "biscuit": ["baa", 16.0], "mammoth": ["cow", 30.0], "bone_hound": ["growl", 22.0], "ember_hound": ["growl", 22.0]}
	out["FIGHT"] = {"bone_hound": "growl", "ember_hound": "growl", "ghoul": "goblin", "mammoth": "cow"}
	return out

func build(m: MapData) -> void: Map.build(m)
func build_late(m: MapData) -> void: Map.build_late(m)

static func flag(k: String) -> int: return int(Game.flags.get(k, 0))
func spot(place: String, x: int, z: int) -> Vector2i: return Bosses.at(place, x, z)

## Behind gates, snow and lava, where no path leads until a quest is done.
func arrivals() -> Array[Vector2i]:
	var out: Array[Vector2i] = [spot("The King's Road", 30, 19), spot("The Lava Tubes", 28, 33), spot("The Lava Tubes", 28, 27), spot("The Lava Tubes", 28, 20), spot("The Gull Rock Light", 8, 10)]
	for h: Array in [[209, 49], [222, 21], [232, 23], [238, 28]]: out.append(Vector2i(h[0], h[1]))
	return out

func gifts() -> Array: return ["long_bones", "many_teeth", "left_hand", "dented_ribs", "half_tally", "plea_note", "borrowed_robe", "procession_cloak", "mug_tea", "signal_lamp", "sand", "kelp", "beeswax", "salt", "bess_boot", "knots_book", "ember_egg", "cooling_potion_1", "cooling_potion_2"]

func recipes() -> void:
	var cook := {"ticks": 4, "event": "cook", "verb": "cook", "anim": "use", "sfx": "cook"}
	for r: Array in [["crab", 22, 88.0, 55], ["squid", 52, 152.0, 84], ["sturgeon", 66, 192.0, 94], ["moonfish", 88, 245.0, 99]]:
		DB.recipe("cooking", r[1], r[2], {"raw_" + r[0]: 1}, r[0], 1, "cook", [], cook.merged({"burn": r[3]}))
	DB.recipe("cooking", 1, 4.0, {"kelp": 1}, "kelp_ash", 1, "cook", [], {"ticks": 2, "verb": "burn", "anim": "use", "sfx": "fire"})
	DB.recipe("cooking", 1, 3.0, {"bucket_milk": 1}, "warm_milk", 1, "cook", [], {"ticks": 3, "verb": "warm", "anim": "use", "sfx": "cook", "returns": ["bucket"]})
	DB.recipe("cooking", 60, 120.0, {"squid": 1, "baked_potato": 1, "spice": 1}, "captains_curry", 1, "cook", [], cook)
	for r: Array in [["salmon", 35, 118.0, 60], ["tuna", 42, 130.0, 66], ["swordfish", 55, 172.0, 80], ["sturgeon", 72, 228.0, 92], ["shark", 84, 250.0, 97]]:
		DB.recipe("cooking", r[1], r[2], {"raw_" + r[0]: 1, "salt": 1}, "smoked_" + r[0], 1, "smokehouse", [], {"ticks": 4, "event": "cook", "verb": "smoke", "anim": "use", "sfx": "cook", "burn": r[3], "quest": "jarl"})
	# Glass
	var hot := {"ticks": 4, "verb": "melt", "anim": "use", "sfx": "fire"}
	var blow := {"ticks": 3, "verb": "blow", "anim": "use", "sfx": "wind", "event": "craft"}
	DB.recipe("crafting", 1, 20.0, {"sand": 1, "kelp_ash": 1}, "molten_glass", 1, "furnace", [], hot.merged({"returns": ["bucket"]}))
	DB.recipe("crafting", 12, 40.0, {"molten_glass": 1}, "lens", 1, "furnace", [], blow)
	DB.recipe("crafting", 20, 35.0, {"molten_glass": 1}, "vial", 1, "furnace", [], blow.merged({"quest": "light"}))
	DB.recipe("crafting", 30, 45.0, {"molten_glass": 1}, "butterfly_jar", 3, "furnace", [], blow.merged({"quest": "light"}))
	DB.recipe("crafting", 46, 68.0, {"molten_glass": 1}, "lantern_glass", 1, "furnace", [], blow.merged({"quest": "light"}))
	DB.recipe("crafting", 50, 110.0, {"lantern_glass": 1, "cobalt_bar": 1, "wax_candle": 1}, "storm_lantern", 1, "", ["hammer"], {"event": "craft"})
	DB.recipe("crafting", 10, 20.0, {"beeswax": 1, "thread": 1}, "wax_candle", 1, "", [], {"ticks": 2})
	DB.recipe("crafting", 5, 15.0, {"ball_of_wool": 2}, "woolly_socks", 1, "", ["needle"], {"verb": "knit"})
	DB.recipe("crafting", 30, 70.0, {"crab_shell": 6, "rope": 1}, "shell_shield", 1, "", ["hammer"], {"event": "craft"})
	DB.recipe("crafting", 66, 320.0, {"mammoth_hide": 3, "thread": 3}, "mammoth_cloak", 1, "", ["needle"], {"verb": "sew", "event": "craft", "ticks": 5})
	DB.recipe("fletching", 70, 240.0, {"mammoth_tusk": 1, "elder_plank": 1}, "tusk_spear", 1, "", ["knife"], {"verb": "carve", "event": "fletch", "ticks": 5})
	DB.recipe("herblore", 40, 96.0, {"vial_water": 1, "silverthyme": 1, "rime_dust": 1}, "cooling_potion_3", 1, "", [], {"ticks": 2, "event": "brew", "verb": "mix", "sfx": "drink"})

# ---------------------------------------------------------------- what happens when things are clicked
func act(o: WorldObject, opt: String) -> bool:
	match o.id:
		"mabry_kettle": Ash.tea()
		"name_shelf": Game.say("SMITH, SMITH, SMITH, a spare \"BELOVED\", and one that only says \"OOPS\".")
		"ossuary": Ash.lay("")
		"votive_rack": Ash.votive()
		"open_grave": Ash.grave(o, opt)
		"fifth_coffin": Ash.coffin()
		"worn_stone": Ash.brush(o)
		"king_stairs": Ash.stairs(o)
		"candle_ring": Ash.candles()
		"road_gate": Game.say("A very long carpet, and somebody standing on it. He has been told to wait there. He is waiting.")
		"king_tablet": Ash.tablet(o)
		"toll_chest": Ash.coffer()
		"lens_lamp": Isles.tend()
		"undertow":
			if not Quest.done("light"): Game.say("It is boarded up. The notice says DO NOT. Under that, smaller: I MEAN IT. BRANNICK."); return true
			Actions.travel_fade(Vector2i(o.data.to[0], o.data.to[1]), "You climb down. The rock is wet to well above your head.")
		"sand_heap": Isles.sand()
		"kelp_heap": Isles.kelp(o)
		"wild_hive": Isles.hive(o)
		"washed_up": Isles.rummage(o, Isles.LEAVINGS, "washed_up", 14.0, 140)
		"drowned_chest": Isles.rummage(o, Isles.HOARD, "drowned_chest", 60.0, 400)
		"fish_squid", "fish_moon": Actions.fish(o, opt)
		"fish_sturgeon":
			if o.tile.x < 256 and not Quest.done("jarl"): Game.say("Large shapes hang under the ice, waiting for something. It will not be you, not until this place thaws."); return true
			Actions.fish(o, opt)
		"salt_pan": Isles.rake(o)
		"goat_post": Game.say("A rope, neatly untied. Goats do not untie ropes. This one might.")
		"cove_mouth":
			if Quest.stage("trade") < 2: Game.say("The lookout stands in the way, looking the other way. \"There is no cove,\" he says."); return true
			Actions.travel_fade(Vector2i(o.data.to[0], o.data.to[1]), "You go down into the cove that is not there.")
		"boot_case": Isles.window(opt)
		"snow_house": Game.say("Snow, right up to the chimney. Somebody in there has left a lamp on." if not Quest.done("jarl") else "")
		"snow_hall": Game.say("It has drifted right over the roof. The door and the chimney are the only parts that show.")
		"hall_door", "hall_chimney": North.into_hall(o)
		"hall_out": Actions.travel_fade(Vector2i(o.data.to[0], o.data.to[1]), "You close the door behind you, carefully.")
		"jarl_throne": Game.say("Wolves down one side and sleeping dogs down the other.")
		"hall_gong": North.gong()
		"frost_child", "frost_child_b": North.statue(o)
		"smokehouse": North.smoke(o)
		"pool_ice": Game.say("The ice is as thick as a door. One of the shapes underneath turns over in its sleep.")
		"ice_mouth", "ice_exit": Actions.travel_fade(Vector2i(o.data.to[0], o.data.to[1]), "You climb down into blue light.")
		"tube_mouth", "clinker_ladder": North.into_tubes(o)
		"clinker_bench": Game.player.model.play("bend", 1.2); Game.say("You sit down. The sea is black, the sky is orange, and nobody is asking you for anything. It is rather nice.")
		"cole_stool": Game.say("It is warm. It has speckles. Cole says that it is the most comfortable rock he has ever owned.")
		"lava_a", "lava_b", "lava_c": Game.say("One pace wide, then three, then two. Something the right length would do it.")
		"step_a", "step_b", "step_c": Game.say("Basalt, and still a bit too warm to stand about on.")
		"block_1", "block_2", "block_3": North.push(int(o.id.right(1)))
		"ember_nest": Game.say("The egg rocks a little, in time to the tune." if North.mild() else "Warm ash, and a round dent where something ought to be.")
		"mooring":
			if opt != "Board" or not Goals.claimed("isles", "easy") or not Sailing.owned() or o.data.port == Game.boat.port or not Game.boat.jobs.is_empty(): return false
			Game.boat.port = o.data.port
			Game.world.boat.moor()
			Game.say("A crew brings your boat round to %s. They will not take your money." % Sea.PORTS[o.data.port].name)
		_: return false
	return true

func use_on(e: Entity, item: String, _slot: int) -> bool:
	match e.id:
		"ossuary": if DB.BONES.has(item): Ash.lay(item); return true
		"open_grave": Ash.grave(e as WorldObject, "Lay-to-rest"); return true
		"lens_lamp": if item in ["lens", "wax_candle"]: Isles.tend(); return true
		"smokehouse": North.smoke(e as WorldObject); return true
		"sand_heap": if item == "bucket": Isles.sand(); return true
		"mabry_kettle": if item == "bucket_water": Ash.tea(); return true
		"votive_rack": if item == "candle": Ash.votive(); return true
		"matriarch_song": if item == "ember_egg": Talk.start(e as Npc, "Talk-to"); return true
	return false

func npc_act(n: Npc, opt: String) -> bool:
	if n.id == "matriarch_song" and opt == "Challenge": North.challenge(); return true
	return false

func item_options(item: String) -> Array:
	match item:
		"plea_note", "knots_book", "half_tally": return ["Read"]
		"mug_tea": return ["Drink"]
		"signal_lamp": return ["Shine"]
	return []

func item_act(item: String, slot: int, opt: String) -> bool:
	match item:
		"plea_note": if opt == "Read": Ash.note(); return true
		"knots_book": if opt == "Read": Game.say("\"For a twig of up to one finger, see table one. For a twig of up to two fingers, see...\" You wake up a moment later."); return true
		"half_tally": if opt == "Read": Game.say("Twenty-one years ago, at Hearthmoor. One long notch, and a small one that somebody has tried to scratch out."); return true
		"mug_tea": if opt == "Drink": Ash.drink_tea(slot); return true
		"signal_lamp": if opt == "Shine": Isles.shine(); return true
	return false

# ---------------------------------------------------------------- things that happen
static var _was := ""
func started() -> void:
	Bosses.reset(); Ash.reset(); Isles.reset(); North.reset(); Run.reset()
	refresh()

func refresh() -> void:
	Ash.peace()
	Ash.paint(); Isles.paint(); North.paint()
	Game.world.refresh_conditions()

func tick() -> void:
	Bosses.tick()
	Ash.choir_tick()
	Ash.wind_tick()
	Isles.watch_tick()
	Isles.surge_tick()
	North.hall_tick()
	North.heat_tick()
	Run.tick()

func killed(n: Npc) -> void:
	Ash.fetch_bones(n)
	match n.id:
		"skeleton": Ash.skeleton_down()
		"acolyte": Ash.acolyte_down()
		"choir_acolyte", "choir_guard": Ash.choir_down(n)
	Ash.road_down(n)
	if n.id == "hollow_guard" and (Game.autocast != "" or Game.player.spell != ""): Game.note("kill", "hollow_guard_magic")
	if Bosses.killed(n):
		Game.world.later(9, func() -> void: Game.world.refresh_conditions(); Game.world._wake())
		match n.id:
			"bess_boss": Isles.bess_down()
			"jarl": North.jarl_down()

func noted(kind: String, what: String, _n: int) -> void:
	if kind in ["special", "cast", "eat"] and Bosses.out("jarl"):
		Bosses.noise += 2 if kind == "special" else 1
		if Bosses.noise == 4: Bosses.boss().say("I can HEAR that.")
	match kind:
		"drink":
			if what == "cooling":
				Bosses.cool_until = Game.ticks + 300
				Game.say("Something cold walks down your back. It will last for three minutes.")
		"bury": if what == "bones" and Game.world.is_in("The Ashfields"): Game.note("bury", "ash_bones")
		"diary": if what == "ashfields_hard": Ash.peace()
		"cook":
			if what.begins_with("smoked_") and Goals.claimed("isles", "medium"):
				Game.flags["salted"] = 1 - int(Game.flags.get("salted", 0))
				if int(Game.flags.salted) == 1: Game.add_item("salt")
		"fish": if Goals.claimed("isles", "hard") and _at_sea() and DB.items.has(what) and randf() < 0.1 and Game.can_hold(what): Game.add_item(what); Game.say("There were two of them.")

func _at_sea() -> bool:
	var t := Game.player.tile
	return t.x >= 128 and t.y < 148 or Bosses.inside("The Undertow")

func gaffer() -> Array: return [
	["pieces", "Mabry says that the yard's gone quiet. I went up to look. I'll say this for the dead: they listen."],
	["light", "They tell me that the Gull Rock light stays on all night now. I can see to read. I can't read, but I can see to."],
	["lorn", "There's a young fellow up at the lodge, trimming a hedge and not singing. You can hear him not doing it."],
	["trade", "Teva's goat has got a job, and my grandson hasn't. I've told him about the hat."],
	["jarl", "Frostholm's back. My old dad owed a man there a goose. I've been keeping out of the way."],
	["cole", "Old Cole used to live in the square. He left because of the pigeons. How's he getting on with the quiet?"]]

func talk(t: Talk, who: String, _opt: String) -> bool:
	if await Ash.talk(t, who): return true
	if await Isles.talk(t, who): return true
	return await North.talk(t, who)

func shots(t: Node) -> void: await load("res://scripts/content/seas/shots.gd").run(self, t)
func test(t: Node) -> void: await load("res://scripts/content/seas/checks.gd").run(self, t)
