extends RefCounted
## Professor Stroud's dig: relics in six sets of three, and a table to put them on.

## id, name, relics, reward: [[item, amount], ...], XP: [skill, amount]
const SETS := [
	["morning", "Getting ready", ["relic_comb", "relic_shoe", "relic_basin"], [["coins", 8000]], ["mining", 4000]],
	["money", "Money, and arguments about it", ["relic_coin", "relic_receipt", "relic_clasp"], [["coins", 20000]], ["thieving", 4000]],
	["kitchen", "Supper", ["relic_jar", "relic_recipe", "relic_saltpig"], [["moon_melon_seed", 60], ["mirror_carp", 10]], ["cooking", 6000]],
	["temple", "Being on the safe side", ["relic_idol", "relic_mask", "relic_hymn"], [["prayer_potion_3", 8]], ["prayer", 4000]],
	["clockwork", "Things that went round", ["relic_cog", "relic_key", "relic_spare"], [["star_dust", 250]], ["crafting", 6000]],
	["royal", "The last king, or possibly his dentist", ["relic_crown", "relic_slipper", "relic_medal"], [["uncut_starstone", 6], ["uncut_diamond", 2]], ["runecraft", 4000]]]

static func gifts() -> Array:
	var out: Array = ["digger_hat"]
	for s: Array in SETS: out.append_array(s[2])
	return out

static func handed() -> Array: return Game.flags.get("glass_relics", [])
static func set_done(s: Array) -> bool: return s[2].all(func(r: String) -> bool: return r in handed())
static func sets_done() -> int: return SETS.filter(set_done).size()

## A relic for the bag. Half the time it is one that is still missing.
static func find() -> String:
	var all: Array = []
	for s: Array in SETS: all.append_array(s[2])
	var missing: Array = all.filter(func(r: String) -> bool: return not r in handed() and not Game.owns(r))
	return missing.pick_random() if not missing.is_empty() and randf() < 0.5 else all.pick_random()

static func chance() -> float: return clampf(0.42 + (Game.cur("mining") - 60) * 0.006, 0.42, 0.68) * (1.25 if Goals.claimed("glass", "medium") else 1.0)

static func dig(o: WorldObject) -> void:
	if not Quest.done("water"): Game.say("A student puts a hand up. \"Sorry. No water, no digging. It's a rule. It's mostly about us fainting.\""); return
	if not Actions.need("mining", 60, "dig here without breaking history"): return
	var pick := Game.best_tool("pickaxe", "mining")
	if pick < 0: Game.say("You need a pickaxe. The students have the brushes, and they're not sharing."); return
	if Game.free_slots() == 0: Game.no_room("There's no room in your satchel for the past."); return
	var p: Player = Game.player
	Game.say("You start to dig, politely.")
	p.model.hold(DB.TOOLS[Game.owned_tool("pickaxe")] + "_pickaxe", "")
	p.face_target = o
	p.start("mine", 5, func() -> bool:
		if o.depleted: return Actions._end_gather()
		Sfx.play("mine", 0.4)
		if randf() < chance():
			Game.add_xp("mining", 82.0)
			_turn_up()
			if randf() < 0.12:
				o.deplete(50)
				Game.say("That square is finished. It was a very good square.")
				return Actions._end_gather()
			if Game.free_slots() == 0: Game.no_room("There's no room in your satchel for the past."); return Actions._end_gather()
		return true)

static func _turn_up() -> void:
	var r := randf()
	if r < 0.045:
		var id := find()
		Game.give(id)
		Game.note("dig", "relic")
		Game.say("A relic! %s." % DB.item_name(id), Color("#7f0000"))
		Sfx.jingle("log_entry")
	elif r < 0.27: var n := randi_range(20, 95); Game.give("coins", n); Game.say("You turn up %d old coins. The Professor has enough coins." % n)
	elif r < 0.39: Game.give("star_dust", randi_range(1, 4)); Game.say("Something glitters in the dirt: star dust.")
	elif r < 0.43: Game.give(["uncut_sapphire", "uncut_emerald", "uncut_ruby"].pick_random()); Game.say("A stone that's worth more than a stone.")
	elif r < 0.45: Game.give("lens"); Game.say("A lens, and not a scratch on it.")
	else: Game.say(["Dirt. Good dirt, though.", "A stone. You put it with the other stones.", "Somebody's lunch. Quite recent.", "The handle of something. Only the handle."][randi() % 4])

static func table(o: WorldObject, opt: String) -> void:
	if opt == "Hand-in": hand_in(); return
	Game.player.face_target = o
	Game.say("The relic table: %d of %d sets." % [sets_done(), SETS.size()], Color("#7f0000"))
	for s: Array in SETS: Game.say("%s: %s" % [s[1], ", ".join(s[2].map(func(r: String) -> String: return Count.thing(r) + (" (there)" if r in handed() else " (missing)")))])

static func hand_in() -> void:
	if not Quest.done("water"): Game.say("There's nothing on the table yet but labels."); return
	var had := false
	var spare := 0
	var there := handed()
	for s: Array in SETS:
		var before := set_done(s)
		for r: String in s[2]:
			while Game.has(r):
				Game.remove_item(r)
				had = true
				if r in there: spare += 1
				else: there = there + [r]; Game.flags["glass_relics"] = there; Game.say("You put the %s in its place." % Count.thing(r))
		if not before and set_done(s): _pay(s)
	if spare > 0: Game.give("coins", spare * 1500); Game.say("The Professor buys %d you already had, for %s coins. Other museums are lonely, too." % [spare, Ui.commas(spare * 1500)])
	if not had: Game.say("You have no relics on you. They're in the ground, mostly.")

static func _pay(s: Array) -> void:
	Game.note("open", "relic_set")
	for i: Array in s[3]: Game.give(i[0], i[1])
	Game.add_xp(s[4][0], float(s[4][1]))
	Game.say("A full set: \"%s\". The Professor claps, once, and dust comes off her hands." % s[1], Color("#7f0000"))
	Sfx.jingle("treasure")
	if sets_done() == SETS.size():
		Game.give("digger_hat")
		Game.say("All six! The Professor takes off her second best hat and puts it on your head.", Color("#7f0000"))
