extends Pack
## The Glassmoor: Water, Water; The Lady Who Looked; and The Other You.
const Map := preload("map.gd")
const Rows := preload("rows.gd")
const Digs := preload("digs.gd")
const Water := preload("water.gd")
const Tower := preload("tower.gd")
const Boss := preload("boss.gd")
const Other := preload("other.gd")
const Panels := preload("panels.gd")

func _init() -> void: id = "glass"
func tables() -> Dictionary: return Rows.tables(self)
func build(m: MapData) -> void: Map.build(m)
func build_late(m: MapData) -> void: Map.build_late(m)
static func at(x: int, z: int) -> Vector2i: return Map.AT + Vector2i(x, z)
static func flag(k: String) -> int: return int(Game.flags.get(k, 0))
static func fighting() -> bool: return Boss.fighting()
func oriel_brain(n: Npc) -> bool: return Boss.brain(n)
## The moor is shut until the first quest begins, and the star altar until the second is done.
func arrivals() -> Array[Vector2i]: return [at(37, 45), at(108, 99)]

func gifts() -> Array:
	var out: Array = ["glass_tea_leaves", "glass_last_page", "tally_oriel"] + Digs.gifts()
	for q in ["ranging", "magic"]: for d in 3: out.append("greater_%s_potion_%d" % [q, d + 1])
	return out

func recipes() -> void:
	DB.recipe("crafting", 40, 20.0, {"sand": 1}, "molten_glass", 1, "glass_kiln", [], {"ticks": 3, "verb": "melt", "anim": "use", "sfx": "fire", "event": "craft", "returns": ["bucket"]})
	for r: Array in [["vial", 40, 28.0], ["water_flask", 45, 42.0], ["butterfly_jar", 50, 52.0], ["lens", 60, 66.0], ["glass_orb", 72, 88.0]]:
		DB.recipe("crafting", r[1], r[2], {"molten_glass": 1}, r[0], 1, "", ["glass_pipe"], {"ticks": 3, "verb": "blow", "event": "craft"})
	DB.recipe("crafting", 76, 260.0, {"glass_orb": 2, "lens": 1, "star_dust": 60}, "star_orb", 1, "", ["chisel"], {"verb": "make", "event": "craft"})
	for r: Array in [["vambraces", 78, 2], ["coif", 80, 2], ["chaps", 82, 4], ["body", 84, 6]]:
		DB.recipe("crafting", r[1], 95.0 * r[2], {"beetle_plate": r[2], "thread": 1}, "glasswing_" + r[0], 1, "", ["needle"], {"ticks": 3, "verb": "sew", "event": "craft"})
	DB.recipe("crafting", 80, 135.0, {"uncut_starstone": 1}, "starstone", 1, "", ["chisel"], {"ticks": 2, "verb": "cut"})
	DB.recipe("crafting", 85, 160.0, {"gold_bar": 1, "starstone": 1}, "starstone_amulet", 1, "furnace", [], {"verb": "craft", "anim": "use"})
	DB.recipe("crafting", 82, 150.0, {"mirror_shard": 1}, "shard_arrowtips", 60, "", ["chisel"], {"verb": "cut", "event": "craft"})
	DB.recipe("crafting", 90, 900.0, {"mirror_shard": 5, "petrified_logs": 2}, "glass_hammer", 1, "", ["chisel"], {"verb": "make", "event": "craft"})
	DB.recipe("fletching", 86, 420.0, {"petrified_logs": 1, "shard_arrowtips": 30, "feather": 30}, "shard_arrow", 30, "", ["knife"], {"ticks": 3, "event": "fletch", "verb": "make"})
	DB.recipe("cooking", 82, 215.0, {"raw_mirror_carp": 1}, "mirror_carp", 1, "cook", [], {"ticks": 4, "event": "cook", "verb": "cook", "anim": "use", "sfx": "cook", "burn": 99})
	DB.recipe("herblore", 58, 90.0, {"vial_water": 1, "beetle_ichor": 1}, "glare_drops", 1, "", [], {"ticks": 2, "event": "brew", "verb": "mix", "sfx": "drink"})
	DB.recipe("herblore", 70, 168.0, {"ranging_potion_3": 1, "viper_venom": 1}, "greater_ranging_potion_3", 1, "", [], {"ticks": 2, "event": "brew", "verb": "mix", "sfx": "drink"})
	DB.recipe("herblore", 75, 182.0, {"magic_potion_3": 1, "star_dust": 15}, "greater_magic_potion_3", 1, "", [], {"ticks": 2, "event": "brew", "verb": "mix", "sfx": "drink"})

# ---------------------------------------------------------------- things
func act(o: WorldObject, opt: String) -> bool:
	if Tower.act(o, opt): return true
	match o.id:
		"glass_gate": Game.say("A pair of spectacles, crossed out. Eamon the Careful is standing next to it, facing you.")
		"glass_well", "glass_well_dry": Water.well(o, opt)
		"glass_bedroll": Water.rest()
		"glass_awning_torn": Water.awnings()
		"glass_awning_mended": Game.say("It keeps the evening off.")
		"glass_nest": Water.nest(o)
		"glass_spring": Game.say("It comes up cold and clear, in a hurry to be useful.")
		"glass_sandpile": Water.scoop()
		"glass_dig": Digs.dig(o)
		"glass_museum": Digs.table(o, opt)
		"glass_kiln":
			var list: Array[Dictionary] = DB.recipes_for_station("glass_kiln")
			if not Game.has("sand"): Game.say("The kiln wants sand. Scoop some up in a bucket, or buy it from Flossie at a price she's ashamed of."); return true
			Game.hud.open_make(list, o)
		"fish_mirror": Actions.fish(o, opt)
		"rune_altar":
			if o.data.get("rune", "") != "star": return false
			_star(o)
		"glass_statue_man": Game.say(["\"Is this the way to\", he was saying.", "His hat is still at the angle of a man about to be polite.", "She's looking up. Whatever it was, she saw it first."][o.tile.x % 3])
		"glass_statue_sheep": Game.say("You can see right through it. There's a glass turnip half way down.")
		"glass_statue_goat": Game.say("It looks as if it was winning an argument.")
		"glass_door": Game.say("You knock. On the other side, in plain sight, nobody at all says \"Occupied\".")
		"glass_altar_gate": Game.say("Splinters as tall as you are, leaning together. They ring if you breathe on them. Somebody would have to ask them nicely.")
		"glass_skin": Game.say("It's as thin as a window. You decide not to be here when the owner comes back for it.")
		"glass_loot": _loot(o)
		_: return false
	return true

func use_on(e: Entity, item: String, _slot: int) -> bool:
	if not e is WorldObject: return false
	match e.id:
		"glass_well", "glass_well_dry": Water.well(e, "Draw-water")
		"glass_nest": Water.nest(e)
		"glass_sandpile": Water.scoop()
		"glass_dig": Digs.dig(e)
		"glass_museum": Digs.hand_in()
		"glass_awning_torn": Water.awnings()
		"rune_altar":
			if e.data.get("rune", "") != "star": return false
			_star(e)
		_: return false
	return item != ""

## One star rune in ten is two, for those who have finished every area task here.
func _star(o: WorldObject) -> void:
	if not Actions.need("runecraft", 75, "craft star motes"): return
	var n := Game.count("rune_essence")
	if n == 0: Game.say("You need raw motestone. It can be mined at the Ironback Mine."); return
	Game.remove_item("rune_essence", n)
	var made := n * (1 + Game.lvl("runecraft") / DB.TOP)
	if Goals.claimed("glass", "elite"): for i in made: if randf() < 0.1: made += 1
	Game.give("star_rune", made)
	Game.add_xp("runecraft", n * 14.0)
	Game.player.model.play("pray", 1.0)
	Game.say("%d star motes settle in your hands. They all point the same way, and it isn't down." % made)
	Game.event("essence")
	Game.note("rune", "star_rune", made)
	Sfx.play("magic")
	Game.world.burst(o.center() + Vector3(0, 1.3, 0), Color("#7a8af0"))

func _loot(o: WorldObject) -> void:
	if not Actions.need("thieving", 78, "force this lock"): return
	if Game.free_slots() < 2: Game.say("You'll want both hands free, and some pockets."); return
	Game.player.model.play("bend", 0.7)
	Game.add_xp("thieving", 300.0)
	Game.give("coins", randi_range(400, 1200))
	var l: Array = [["star_dust", 12], ["death_rune", 12], ["uncut_ruby", 1], ["uncut_diamond", 1], ["frostbloom_seed", 1], ["moon_melon_seed", 6], ["lens", 2]].pick_random()
	Game.give(l[0], l[1])
	Game.say("The lock gives up. It's mostly other people's coins, and one spoon with a crest on it.")
	Game.note("open", "glass_loot")
	Sfx.play("coins")
	o.depleted = true
	o.respawn = 120

func item_options(item: String) -> Array:
	match item:
		"water_flask": return ["Check"]
		"glare_drops": return ["Blink-in"]
		"mirror_shard": return ["Wave-about"]
		"glass_last_page": return ["Read"]
	return []

func item_act(item: String, slot: int, opt: String) -> bool:
	match item + ":" + opt:
		"water_flask:Check": Game.say("%s A second flask doesn't help. You only have one mouth." % ("Empty. Any well will fill it." if Water.sips() == 0 else "%d of %d sips left. Each lasts %d seconds in the glare." % [Water.sips(), Water.full(), int(Water.lasts() * DB.TICK)]))
		"glare_drops:Blink-in":
			Game.inv[slot] = {"id": "vial", "qty": 1}
			Game.inv_changed.emit()
			Game.flags["glass_drops"] = Game.clock + 900.0
			Game.boost("ranged", 4)
			Sfx.play("drink")
			Game.say("It stings, and then everything is the colour of pond. The glare can't touch you for 15 minutes.")
		"mirror_shard:Wave-about": if not Other.wave(): Game.say("You wave it about. A moment later, so does your reflection.")
		"glass_last_page:Read": Game.say("It isn't yours to read. You look at the back of it, very hard.")
		_: return false
	return true

# ---------------------------------------------------------------- things that happen
func started() -> void:
	Boss.reset()
	Tower.reset()
	Other.reset()
	Panels.shut()
	Water._warned = false

func tick() -> void:
	Water.glare()
	Tower.tick()
	Boss.tick()
	Other.tick()
	Panels.tick()

func killed(n: Npc) -> void:
	if n == Boss.npc: Boss.beaten()
	if n.id == "glass_beetle" and Quest.at("water", 3) and Game.world.map.zone_at(n.spawn).get("name", "") == "The Dry Wells" and flag("glass_nest") < 4:
		Game.flags["glass_nest"] = flag("glass_nest") + 1
		Game.say("That's %d. The nest is quieter." % flag("glass_nest"))
	if n.id == "glass_mirrorling" and Game.equip.get("weapon", {}).get("id", "") == "sunsteel_sword" and Game.autocast == "":
		Game.note("kill", "glass_mirrorling_same")

## A pickaxe in the bag makes better work of a tree that is a rock.
func noted(kind: String, what: String, _n: int) -> void:
	if kind == "chop" and what == "petrified_logs" and Game.best_tool("pickaxe", "mining") >= 0: Game.add_xp("mining", 60.0)

# ---------------------------------------------------------------- conversations
func talk(t: Talk, who: String, _opt: String) -> bool:
	if who == "glass_oriel": await _oriel(t); return true
	if await Water.talk(t, who): return true
	return await Other.talk(t, who)

func _oriel(t: Talk) -> void:
	match Quest.stage("oriel"):
		1:
			await t.npc("Your tea's gone cold. I was early.")
			await t.me("You knew I was coming?")
			await t.npc("I asked to see everything. A Mr. Quill arranged it. He had such clean hands. I saw you when I was nine.")
			if Game.has("glass_tea_leaves"): Game.remove_item("glass_tea_leaves"); Game.flags["glass_tea_given"] = true; await t.npc("Oh, the blue tin. Thank you. Put it there. No, there. I can hear the table.")
			await t.npc("Then the sheep turned to glass. Then the moor. Whatever I look at, sets. So I tied this on, and moved to where there was least to see.")
			await t.me("Everything? You've seen everything?")
			await t.npc("All but one thing. I'd rather you found out what. I know you will. I'd still like to be surprised.")
			Quest.to("oriel", 2)
			await t.note("Her library is on the fourth floor, and her music box is on the eighth.")
		2:
			await t.npc("Well? What have I never seen?")
			var i := await t.ask(["The sea.", "Your own face.", "An ending.", "I'll keep looking."])
			if i == 3: return
			if i != 2: await t.npc(["Tuesdays, mostly. It's very large. No.", "Every morning, in the kettle, till I was thirty. No."][i]); await t.npc("Have a look at my books. Have a listen to my music box."); return
			await t.npc("...No. I never have.")
			await t.npc("I always look away. Just before. It seemed kinder. Then it was a habit, and then it was four hundred years.")
			await t.npc("There's a novel in the library. \"The Heiress of Mossend\". I've been one page from the end since before your town was built.")
			Quest.to("oriel", 3)
			await t.npc("Would you?")
		3: await t.npc("The fourth floor. The last page. Mind the lamps, they gossip.")
		4:
			if not Game.has("glass_last_page"): await t.npc("You've left it upstairs. Downstairs. It'll be in the book again, if you look."); return
			await t.me("I've got it. The last page.")
			await t.npc("The lens won't like it. It was promised I'd never stop looking. You'll want your shield up.")
			await t.npc("You'll say \"I'm sorry\", and I'll say \"Don't be\".")
			await t.me("I'm sorry.")
			await t.npc("Don't be. I've been looking forward to it. In a manner of speaking.")
			await t.note("She unties the blindfold, and reads the page, once, to the end. Behind her, something as big as a barn door opens its eye.")
			t.leave()
			Boss.rise()
		5:
			await t.npc("She marries the gardener. All that fuss, and she marries the gardener.")
			await t.me("Was it a good ending?")
			await t.npc("It was dreadful. I loved it.")
			await t.npc("It's gone, you know. The looking. I looked at the teapot, and it was a teapot. I've been looking at it for an hour.")
			await t.npc("Take this. Half a stick, with a debt cut in it. And the star altar's yours to use. I'll ask the splinters to stand aside.")
			await t.npc("There are four spells I never finished, too. I've finished them. It turns out I can.")
			Game.remove_item("glass_last_page", Game.count("glass_last_page"))
			Quest.finish("oriel")
			Game.world.refresh_conditions()
		_:
			await t.npc(["Sit down. It's hot, for once. I waited.", "I've no idea what you'll say next. Isn't it awful? Isn't it wonderful?", "I looked at a sunset yesterday. Right to the end. It just... stops. Nobody told me."][randi() % 3])
			var best := int(Game.flags.get("boss_best", {}).get("glass_oriel_boss", flag("glass_oriel_best")))
			match await t.ask(["How is the lens?", "What do the great spells need?", "Goodbye."]):
				0: await t.npc("Cross. Look into it, if you like, and it'll look back. It still does it through me, but I don't mind. I read.%s" % (" You did it in %d:%02d, once." % [best / 60, best % 60] if best > 0 else ""))
				1: await t.npc("One star mote each, and a handful of the plain sort. Gale at 62, Torrent at 68, Landslip at 74 and Wildfire at 80. Mind your eyebrows.")

func gaffer() -> Array: return [["water", "I hear you got the wells going, out on the Glassmoor. Went there once. Had to be turned round and led home."], ["oriel", "A woman at the bottom of a tower, reading the last page. I always read it first. Saves time."], ["other", "There were two of you, last week. I liked the other one. No offence. It said good morning."]]

func shots(t: Node) -> void: await load("res://scripts/content/glass/checks.gd").shots(self, t)
func test(t: Node) -> void: await load("res://scripts/content/glass/checks.gd").run(self, t)
