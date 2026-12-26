extends Pack
## Greyoak, Snibtown and the East Bank: six quests, the Rootcellar and Ironback Deep, two bosses,
## and things to come back for: kilns, fox trails, the goblin post, Nan's vault, Grumbold's reviews and Fenn's ribbons.
const Map := preload("map.gd")
const Rows := preload("rows.gd")
const Greyoak := preload("greyoak.gd")
const Post := preload("post.gd")
const Toll := preload("toll.gd")
const Brood := preload("brood.gd")
const Eastbank := preload("eastbank.gd")
const Critic := preload("critic.gd")
const Vault := preload("vault.gd")

func _init() -> void: id = "north"
func tables() -> Dictionary: return Rows.tables(self)
func build_late(m: MapData) -> void: Map.build_late(m)
func build_last(m: MapData) -> void: Map.build_last(m)

static func flag(k: String) -> int: return int(Game.flags.get(k, 0))
## Remembers one of several things as a bit. True when all n are done.
static func tick_off(k: String, bit: int, n: int) -> bool:
	Game.flags[k] = flag(k) | (1 << bit)
	return flag(k) == (1 << n) - 1
static func has_bit(k: String, bit: int) -> bool: return flag(k) & (1 << bit) != 0
static func day() -> int: return absi(hash(Time.get_date_string_from_system()))
static func at(cave: String, x: int, z: int) -> Vector2i: return Map.cave_at(cave).position + Vector2i(x, z)
static func things(oid: String) -> Array: return Game.world.objects.filter(func(o: WorldObject) -> bool: return o.id == oid)
## A conversation started from here, so that it works whatever other packs do with the same person.
static func chat(n: Npc, fn: Callable) -> void:
	var t := Talk.new()
	t.who = n
	if n != null: n.face_target = Game.player
	Game.hud.begin_talk(t)
	await fn.call(t)
	Game.hud.end_talk(t)
## Any number of choices, a few at a time.
static func choose(t: Talk, options: Array) -> int:
	var from := 0
	while true:
		var part := options.slice(from, from + 4)
		var more := options.size() > 4
		var i := await t.ask(part + (["Something else..."] if more else []))
		if i < part.size(): return from + i
		from = from + 4 if from + 4 < options.size() else 0
	return 0

## Places the map does not lead to on foot: behind the webs, and inside the vault and the back room.
func arrivals() -> Array[Vector2i]:
	var out: Array[Vector2i] = [at("The Rootcellar", 33, 12), at("The Rootcellar", 14, 32), at("The Rootcellar", 33, 48), at("Nan's Back Room", 10, 14)]
	for n in 4: out.append(Map.cave_at("Red Nan's Vault").position + Map.room(n).position + Vector2i(1, 5))
	return out

func gifts() -> Array:
	var out: Array = ["nest", "maple_sap", "wisp_lantern", "mail_reeve", "reply_marla", "reply_aldous", "reply_rhea", "postal_cap", "pims_boot", "policy", "tea_tin", "canary_cage", "tilda_letter", "receipts", "ribbon", "tasting_spoon", "star_hat", "burglar_gloves", "mining_potion_2", "mining_potion_1", "fox_fur"]
	for w: String in Post.MAIL: out.append(Post.MAIL[w][0])
	for g: Array in Eastbank.RIBBONS: out.append(g[0])
	return out

func recipes() -> void:
	DB.NPCS.banker.options = ["Bank", "Talk-to"]
	DB.NPCS.archer.options = ["Talk-to", "Trade"]
	WorldObject.DEFS.maple.opt = ["Chop down", "Tap"]
	var cook := {"ticks": 4, "event": "cook", "verb": "cook", "anim": "use", "sfx": "cook"}
	DB.recipe("cooking", 18, 72.0, {"raw_boar": 1}, "boar", 1, "cook", [], cook.merged({"burn": 50}))
	DB.recipe("cooking", 24, 90.0, {"bread_dough": 1, "beef": 1, "onion": 1}, "miners_pasty", 1, "range", [], cook.merged({"burn": 56, "verb": "bake"}, true))
	DB.recipe("cooking", 36, 150.0, {"bread_dough": 1, "raw_boar": 2, "onion": 1}, "boar_pie", 1, "range", [], cook.merged({"burn": 66, "verb": "bake"}, true))
	DB.recipe("cooking", 45, 160.0, {"maple_sap": 4}, "syrup", 1, "cook", [], cook.merged({"ticks": 6, "verb": "boil", "returns": ["bucket", "bucket", "bucket", "bucket"]}, true))
	DB.recipe("cooking", 40, 130.0, {"syrup": 1, "butter": 1, "wheat": 3}, "flapjack", 4, "range", [], cook.merged({"verb": "bake"}, true))
	DB.recipe("crafting", 12, 24.0, {"limestone": 1}, "stone_brick", 1, "", ["chisel"], {"verb": "square off", "ticks": 2})
	DB.recipe("crafting", 26, 46.0, {"fox_fur": 2, "thread": 1}, "fox_scarf", 1, "", ["needle"], {"verb": "sew", "event": "craft"})
	DB.recipe("crafting", 34, 80.0, {"bear_pelt": 3, "thread": 1}, "bear_cloak", 1, "", ["needle"], {"verb": "sew", "event": "craft"})
	DB.recipe("crafting", 30, 34.0, {"spidersilk": 1}, "silk_string", 1, "", ["needle"], {"verb": "twist", "ticks": 2, "quest": "spiders"})
	for r: Array in [["silkweave_hood", 32, 70.0, 3], ["silkweave_skirt", 34, 120.0, 5], ["silkweave_top", 36, 170.0, 7]]:
		DB.recipe("crafting", r[1], r[2], {"spidersilk": r[3], "thread": 1}, r[0], 1, "", ["needle"], {"verb": "weave", "event": "craft", "ticks": 4, "quest": "spiders"})
	DB.recipe("crafting", 68, 140.0, {"gold_bar": 1, "amber": 1}, "amber_amulet", 1, "furnace", [], {"verb": "craft", "anim": "use"})
	DB.recipe("herblore", 32, 78.0, {"energy_unf": 1, "mole_claw": 1}, "mining_potion_3", 1, "", [], {"ticks": 2, "event": "brew", "verb": "mix", "sfx": "drink"})
	# A silk string does the same job as a flax one, and teaches more.
	for i in range(3, 6):
		var w: String = DB.WOODS[i]
		for b: Array in [["shortbow", 0, [50.0, 67.5, 83.3][i - 3]], ["longbow", 5, [58.3, 75.0, 91.5][i - 3]]]:
			DB.recipe("fletching", [50, 65, 80][i - 3] + b[1], b[2] * 1.6, {"%s_%s_u" % [w, b[0]]: 1, "silk_string": 1}, "%s_%s" % [w, b[0]], 1, "", [], {"ticks": 2, "verb": "string"})
	# Charcoal burns like coal.
	var smelt := {"ticks": 5, "event": "smelt", "verb": "smelt", "anim": "use", "sfx": "fire"}
	for r: Array in [["steel", "iron_ore", 30, 17.5, 2], ["cobalt", "cobalt_ore", 50, 30.0, 4], ["verdite", "verdite_ore", 70, 37.5, 6]]:
		DB.recipe("smithing", r[2], r[3], {r[1]: 1, "charcoal": r[4]}, r[0] + "_bar", 1, "furnace", [], smelt)

func gaffer() -> Array: return [
	["thieves", "I hear Nan's been robbed. By somebody polite. In my day we robbed each other, and we were rude about it."],
	["spiders", "Pim Wendel, alive! He owed me fourpence. I'd let it go. I'll have to pick it up again now."],
	["ogre", "You had dinner with the ogre? What was it like? No, not the dinner."],
	["canary", "They got their tea back at the mine. I was on strike once. Nobody noticed. I was retired."],
	["charcoal", "Nettie's smiling. I didn't know it did that. Her face, I mean."],
	["post", "I got a letter! It was from a snib. It said \"HELLO\". It's the nicest one I've had in years."]]

# ---------------------------------------------------------------- what the player does
func act(o: WorldObject, opt: String) -> bool:
	match o.id:
		"maple":
			if opt != "Tap": return false
			Greyoak.tap(o)
		"elder_hollow", "bundle", "brood_nest", "web_strand", "web_wall_1", "web_wall_2", "web_wall_3": return Brood.act(o, opt)
		"kiln", "cold_camp", "mushroom_ring", "fox_marks", "fox_start": Greyoak.act(o, opt)
		"goblin_postbox", "goblin_stall", "framed_threat", "letterbox", "snib_totem": Post.act(o, opt)
		"snib_toll", "snib_slab": Toll.act(o, opt)
		"pithead_lift", "deep_lift", "tunnel_mouth", "card_table", "canary_post", "tea_urn", "pie_cart": Eastbank.act(o, opt)
		"lock_stall": Game.hud.open_shop("colm")
		"carved_rock", "star_stone", "ogre_table", "grumbolds_pot", "haulage_door": return Critic.act(o, opt)
		"vault_stairs", "vault_door", "strongbox", "rope_out", "back_out", "nan_keg": return Vault.act(o, opt)
		"rune_altar": return opt == "Craft-rune" and _fine_runes(o)
		_: return false
	return true

func npc_act(n: Npc, opt: String) -> bool:
	if opt == "Serve" and n.id == "grumbold": Critic.serve_menu(); return true
	if opt == "Talk-to" and Post.wants(n.id):
		Game.note("talk", n.id)
		chat(n, func(t: Talk) -> void: await Post.meet(t, n.id))
		return true
	return false

func talk(t: Talk, who: String, _opt: String) -> bool:
	match who:
		"banker", "snib", "grubble": await Post.talk(t, who)
		"toll_snib": await Toll.talk(t)
		"archer":
			await t.npc("Feet apart. Breathe out. Then let go. Of the string, I mean. Not in general.")
			if await t.ask(["What have you got?", "Goodbye."]) == 0: t.leave(); Game.hud.open_shop("bows")
		"nettie": await Greyoak.nettie(t)
		"wendel", "pim", "pim_shop", "pim_home": await Brood.talk(t, who)
		"tilda", "miner_top", "miner_1", "miner_2", "miner_3", "pickett", "coach": await Eastbank.talk(t, who)
		"grumbold": await Critic.talk(t)
		"colm", "colm_free", "nan": await Vault.talk(t, who)
		_: return false
	return true

func use_on(e: Entity, item: String, _slot: int) -> bool:
	if e is Npc:
		if e.id == "grumbold" and DB.items[item].has("heal"): Critic.serve(item); return true
		if item.begins_with("mail_") and Post.wants(e.id): chat(e, func(t: Talk) -> void: await Post.hand_over(t, e.id, item)); return true
		return false
	match e.id:
		"maple":
			if item != "bucket": return false
			Greyoak.tap(e)
		"goblin_postbox": Post.send_one(item)
		"reeve_door":
			if item != "mail_reeve": return false
			Post.reeve()
		"bundle": Brood.act(e, "Cut-down")
		"web_wall_1", "web_wall_2", "web_wall_3": Brood.act(e, "Burn")
		"tunnel_mouth": Eastbank.act(e, "Hold-up-canary" if item == "canary_cage" else "Hold-up-candle")
		"kiln": Greyoak.act(e, "Stack")
		"ogre_table": Critic.act(e, "Lay-table")
		"grumbolds_pot": Critic.cook_five(item)
		"rune_altar": return _fine_runes(e as WorldObject)
		"bank_chest", "bank_booth":
			if item != "coal_sack" or flag("coal_sack") == 0: return false
			Game.bank_add("coal", flag("coal_sack"))
			Game.say("You tip %d coal into Left Luggage. The porter looks at the carpet." % flag("coal_sack"))
			Game.flags["coal_sack"] = 0
		_: return false
	return true

func item_options(item: String) -> Array:
	if item.begins_with("mail_"): return ["Read", "Open"] if item == "mail_reeve" else ["Read"]
	match item:
		"nest": return ["Search"]
		"coal_sack": return ["Fill", "Tip-out"]
		"policy", "tilda_letter", "receipts", "reply_marla", "reply_aldous", "reply_rhea": return ["Read"]
	return []

const READ := {"policy": "\"This policy covers the holder against all perils, except spiders, webs, caves, and trees with doors.\"", "tilda_letter": "\"Dear all. Tea is not a human right. I looked it up. You are sacked. Regards, T. Crake.\"", "receipts": "\"Received with thanks.\" There are forty of them, all signed with a row of notches: wide ones, thin ones, and four like barleycorns.",
	"reply_marla": "\"Dear snibs. One: wash your hands. Two: no, really. Three: flour...\" It goes on to a very decent loaf.", "reply_aldous": "\"May your fires be warm and your roofs be yours.\" He's crossed out \"and not somebody else's\".", "reply_rhea": "\"Behave. Or else. Rhea.\""}

func item_act(item: String, slot: int, opt: String) -> bool:
	if opt == "Read" and item.begins_with("mail_"): Game.say("It says: \"%s\"" % DB.items[item].examine if item != "mail_reeve" else "\"The Reeve. By hand.\" The writing is perfect. The ink hasn't dried, and it's been in a bag for a month.", Color("#5a3a1a")); return true
	if opt == "Read" and READ.has(item): Game.say(READ[item], Color("#5a3a1a")); return true
	if item == "mail_reeve" and opt == "Open": Post.open_reeve(); return true
	if item == "nest" and opt == "Search": Greyoak.nest(slot); return true
	if item == "coal_sack" and opt == "Fill": _sack(false); return true
	if item == "coal_sack" and opt == "Tip-out": _sack(true); return true
	return false

# ---------------------------------------------------------------- the coal sack, and fine essence
static func sack_size() -> int: return 36 if Goals.claimed("eastbank", "hard") else 24
static func _sack(out: bool) -> void:
	var have := flag("coal_sack")
	var n := mini(have, Game.free_slots()) if out else mini(sack_size() - have, Game.count("coal"))
	if n <= 0: Game.say(("There's nothing in it but dust." if have == 0 else "You have no room.") if out else ("The sack is full: %d coal." % have if have >= sack_size() else "You have no coal to put in. There's %d in the sack." % have)); return
	Game.flags["coal_sack"] = have - n if out else have + n
	if out: Game.add_item("coal", n)
	else: Game.remove_item("coal", n)
	Game.say("There's %d coal in the sack." % flag("coal_sack"))

func _fine_runes(o: WorldObject) -> bool:
	var n := Game.count("fine_essence")
	var r: String = o.data.rune
	var a: Array = DB.ALTARS[r]
	if n == 0: return false
	if not Actions.need("runecraft", a[0], "craft %s motes" % DB.mote(r)): return true
	Game.remove_item("fine_essence", n)
	var made := Wells.made(r, n * (1 + Game.lvl("runecraft") / int(a[2])))
	Game.give(r + "_rune", made)
	Game.add_xp("runecraft", n * float(a[1]) * 1.6)
	Game.player.model.play("pray", 1.0)
	Game.say("The fine motestone hums in tune. %d %s motes settle in your hands.%s" % [made, DB.mote(r), Wells.said(r)])
	Game.event("essence")
	Game.note("rune", r + "_rune", made)
	Sfx.play("magic")
	return not Game.has("rune_essence")

# ---------------------------------------------------------------- things that happen
func noted(kind: String, what: String, n: int) -> void:
	match kind:
		"chop": Greyoak.chopped(what)
		"smelt": if Eastbank.underground(): Game.note("gather", "ironback_" + what)
		"mine":
			if Eastbank.underground(): Game.note("gather", "ironback_" + what)
			if what == "coal" and Game.has("coal_sack") and flag("coal_sack") < sack_size() and Game.remove_item("coal"):
				Game.flags["coal_sack"] = flag("coal_sack") + 1
				if flag("coal_sack") == sack_size(): Game.say("That fills the coal sack.")
			elif Goals.claimed("eastbank", "medium") and randf() < 0.1 and (what.ends_with("_ore") or what in ["coal", "limestone"]) and Eastbank.underground() and Game.can_hold(what): Game.add_item(what); Game.say("It splits, and there are two.")
		"eat": _ate(what)
		"lap": Eastbank.lap()
		"buy":
			if what == "pickett_pie" and Goals.claimed("eastbank", "easy"): Game.give("coins", int(DB.items.pickett_pie.value) / 2 * maxi(1, n)); Game.say("\"Half price for you, love,\" says Ma Pickett.")
		"equip": if what == "bandit_coif" and Quest.at("thieves", 1): Quest.to("thieves", 2); Game.say("You pull on the hood. A bandit nods at you. You nod back. That was the interview.")
		"quest", "open", "talk": calm(); paint()

func _ate(what: String) -> void:
	match what:
		"miners_pasty": Game.boost("mining", 3)
		"flapjack": Game.boost("agility", 3); Game.energy = minf(100.0, Game.energy + 20.0)
		"pickett_pie":
			var s: String = ["mining", "agility", "thieving", "woodcutting", "fishing", "cooking"].pick_random()
			Game.boost(s, 2)
			Game.say("It tastes of %s. You feel better at %s, for a while." % [["Tuesday", "gravel and hope", "something with a name", "pepper, mostly", "somebody else's lunch"].pick_random(), s])
			if Goals.claimed("eastbank", "easy"): Game.heal(2)
	if Game.equip.has("head") and Game.equip.head.id == "star_hat": Game.heal(1)

func killed(n: Npc) -> void:
	Brood.killed(n)
	Vault.killed(n)
	# "The cutthroats all have one." So the first that's beaten for Colm does.
	if n.id == "cutthroat" and Quest.at("thieves", 1) and not Game.owns("bandit_coif") and not Game.world.ground_items.any(func(g: GroundItem) -> bool: return g.id == "bandit_coif"):
		Game.world.drop_item("bandit_coif", 1, n.center_tile())
		Game.say("The cutthroat takes off the hood, and holds it out.", Color("#7f0000"))

func rescued() -> bool: return Vault.rescued()

func entered(_area: String) -> void: paint()

const FIERCE := {"goblin": 3, "goblin_brute": 2, "goblin_shaman": 3, "ogre": 4, "bandit": 6, "cutthroat": 4}
## Goblins, ogres and bandits leave you alone once you have done something for them.
static func calm() -> void:
	var staff: bool = Quest.done("thieves") or (Game.equip.has("head") and Game.equip.head.id == "bandit_coif")
	for who: String in FIERCE:
		var tame: bool = Quest.done("post") if who.begins_with("goblin") else (Quest.started("ogre") if who == "ogre" else staff)
		if tame: DB.NPCS[who].erase("aggro")
		else: DB.NPCS[who]["aggro"] = FIERCE[who]

## Things that look different as time goes by: mushroom rings, camps, reviews.
static func paint() -> void:
	Greyoak.paint()
	Toll.paint()
	Critic.paint()

func started() -> void:
	Brood.reset()
	Vault.reset()
	Greyoak.reset()
	calm()
	paint()
	Post.odd_thing()
	Game.world.refresh_conditions()

func tick() -> void:
	if Game.ticks % 5 == 0: calm()
	if Game.ticks % 100 == 0: paint()
	Greyoak.tick()
	Brood.tick()
	Eastbank.tick()
	Vault.tick()
	_run()
	_lantern()

## Each piece of Fenn's outfit makes running a little cheaper.
func _run() -> void:
	if not Game.player._ran: return
	var worn := 0
	for s: String in Game.equip: if String(Game.equip[s].id).begins_with("fenn_"): worn += 1
	if worn > 0: Game.energy = minf(100.0, Game.energy + 0.65 * 0.05 * worn)

static var _glow: OmniLight3D
const DARK := {"rootdark": [0.52, 0.26, 28.0], "minedark": [0.50, 0.26, 30.0]}
static func lit() -> bool: return Game.has("lantern") or Game.has("wisp_lantern") or (Game.equip.has("shield") and Game.equip.shield.id == "wisp_lantern")
## In the dark places a lantern lights the player's own surroundings, and lets them see further.
func _lantern() -> void:
	if Game.ticks % 3 != 0: return
	var on := lit()
	for c: String in DARK:
		var r: Array = World.CLIMATES[c]
		r[5] = DARK[c][0] + (0.16 if on else 0.0); r[7] = DARK[c][1] + (0.10 if on else 0.0); r[3] = DARK[c][2] + (12.0 if on else 0.0)
	if DisplayServer.get_name() == "headless": return
	if not is_instance_valid(_glow):
		_glow = OmniLight3D.new()
		_glow.omni_range = 9.0
		_glow.omni_attenuation = 1.0
		_glow.light_specular = 0.0
		Game.player.add_child(_glow)
		_glow.position = Vector3(0.4, 1.7, 0.3)
	_glow.visible = on and Game.world.in_depths and DARK.has(Game.world.climate)
	var wisp: bool = Game.has("wisp_lantern") or (Game.equip.has("shield") and Game.equip.shield.id == "wisp_lantern")
	_glow.light_color = Color("#a8dcff") if wisp else Color("#ffd090")
	_glow.light_energy = 1.7 if wisp else 1.3

func brood_brain(n: Npc) -> bool: return Brood.brain(n)
func nan_home() -> bool: return not Vault.fighting()
func nan_brain(n: Npc) -> bool: return Vault.brain(n)

func shots(t: Node) -> void: await preload("pictures.gd").run(self, t)
func test(t: Node) -> void: await load("res://scripts/content/north/checks.gd").run(self, t)
