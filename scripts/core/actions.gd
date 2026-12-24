class_name Actions
extends RefCounted
## What happens when the player uses something: every non-combat skill lives here.

static func need(skill: String, level: int, what: String) -> bool:
	if Game.lvl(skill) >= level: return true
	Game.say("You need level %d %s to %s." % [level, DB.skill_name(skill), what])
	return false

static func perform(e: Entity, opt: String) -> void:
	var p: Player = Game.player
	if e is GroundItem:
		take(e)
		return
	if e is Npc:
		_npc(e, opt)
		return
	if e is Boat:
		Sailing.board()
		return
	var o := e as WorldObject
	if opt == "Look-at": Packs.looked("object", o.id)
	if Packs.act(o, opt): return
	if o.data.has("travel"): Travel.open(o.data.travel[0], o.data.travel[1]); return
	if o.id == "house_spot" and not opt in ["Cook", "Smith", "Spin", "Bank", "Pray-at", "Fill"]:
		House.use(o, opt)
		return
	match opt:
		"Chop down": chop(o)
		"Mine": mine(o)
		"Prospect":
			var r: Dictionary = DB.ROCKS[o.id.substr(5)]
			Game.say("This rock contains %s. You need level %d Delving." % [Count.thing(r.ore) if r.ore != "" else "gems", r.level])
		"Net", "Bait", "Lure", "Cage", "Harpoon": fish(o, opt)
		"Bank":
			Game.hud.open_bank()
			Sfx.play("door", 0.5)
		"Exchange": Game.hud.open_exchange()
		"Smelt", "Smith", "Cook", "Spin", "Grind", "Saw", "Weave": station(o)
		"Open-up": House.buy(o.data.room)
		"Make-ready", "Greet", "Set-out-again", "Pack-up", "Put-out-a-treat": Hunter.use(o, opt)
		"Pick-up" when o.id == "my_satchel": Fallen.pick_up()
		"Board": Sailing.board(o.data.port)
		"Port-tasks": Game.hud.open_port(o.data.port)
		"Tan": tan_hides()
		"Pray-at":
			p.model.play("pray", 1.2)
			if Game.prayer_points >= Game.lvl("prayer"): Game.say("Your candle's as tall as it goes.")
			else:
				Game.prayer_points = Game.lvl("prayer")
				Game.say("The quiet does you good. Your candle burns tall again.")
				Sfx.play("prayer")
				Game.stats_changed.emit()
		"Fill":
			if o.id == "compost_bin": compost()
			else: fill_all()
		"Pick": pick(o)
		"Rake", "Plant", "Compost", "Inspect", "Harvest", "Clear": farm(o, opt)
		"Steal-from": stall(o)
		"Craft-rune": runecraft(o)
		"Hit": dummy(o)
		"Climb-down", "Climb-up", "Enter", "Exit", "Go-through": travel(o, opt)
		"Open": crypt_door(o)
		"Pick-lock": treasure(o)
		"Walk-across", "Climb-over", "Jump-over", "Swing-on", "Squeeze-through", "Cross": agility(o)

## Stairs, ladders, cave mouths and anything else with a "to" in its data.
static func travel(o: WorldObject, opt: String) -> void:
	if not o.data.has("to"): Game.say("It doesn't lead anywhere."); return
	travel_fade(Vector2i(o.data.to[0], o.data.to[1]), o.data.get("say", {"Climb-down": "You climb down.", "Climb-up": "You climb up."}.get(opt, "")))

static func travel_fade(t: Vector2i, msg: String) -> void:
	Game.hud.fade()
	Game.player.teleport(t)
	if msg != "": Game.say(msg)

static func take(g: GroundItem) -> void:
	if not Game.can_hold(g.id, 1):
		Game.no_room()
		return
	var left := Game.add_item(g.id, g.qty)
	Sfx.play("pickup")
	Game.note("take", g.id)
	if g.id == "stolen_ledger": Quest.to("ledger", 2)
	Game.player.model.play("bend", 0.5)
	if left > 0: g.qty = left
	else: Game.world.remove_ground(g)

# ---------------------------------------------------------------- gathering
static func chop(o: WorldObject) -> void:
	var tr: Dictionary = DB.TREES[o.def["as"]]
	if not need("woodcutting", tr.level, "chop down this tree"): return
	var axe := Game.best_tool("axe", "woodcutting")
	if axe < 0: Game.say("You need an axe for that."); return
	if not Game.room_for(tr.log): Game.no_room("Your satchel won't take another log."); return
	Game.say("You set to work on the tree.")
	var p: Player = Game.player
	p.model.hold(DB.TOOLS[axe] + "_axe", "")
	p.face_target = o
	p.start("chop", 4, func() -> bool:
		if o.depleted: return _end_gather()
		Sfx.play("chop", 0.8)
		if randf() < clampf((Game.cur("woodcutting") + Crowd.company("chop") + axe * 8 + 25) / (70.0 * float(tr.hard)), 0.03, 0.95):
			Game.gather(tr.log)
			Game.say("You stack some %s in your satchel." % Count.thing(tr.log))
			Game.add_xp("woodcutting", tr.xp)
			Game.event("chop")
			Game.note("chop", tr.log)
			if randf() < float(tr.deplete):
				o.deplete(int(tr.respawn))
				return _end_gather()
			if not Game.room_for(tr.log):
				Game.no_room("Your satchel won't take another log.")
				return _end_gather()
		return true)

static func _end_gather() -> bool:
	Game.player.refresh_gear()
	return false

static func mine(o: WorldObject) -> void:
	var r: Dictionary = DB.ROCKS[o.id.substr(5)]
	if not need("mining", r.level, "mine this rock"): return
	var pick_t := Game.best_tool("pickaxe", "mining")
	if pick_t < 0: Game.say("You need a pickaxe for that."); return
	# Gem rocks do not say beforehand what will come out.
	if not Game.room_for(r.ore if r.ore != "" else "uncut_ruby"): Game.no_room("Your satchel won't take another lump."); return
	Game.say("You start on the rock.")
	var p: Player = Game.player
	p.model.hold(DB.TOOLS[pick_t] + "_pickaxe", "")
	p.face_target = o
	p.start("mine", [5, 4, 4, 3, 3, 3, 3][pick_t], func() -> bool:
		if o.depleted: return _end_gather()
		Sfx.play("mine", 0.6)
		if randf() < clampf((Game.cur("mining") + Crowd.company("mine") + pick_t * 8 + 25) / (70.0 * float(r.hard)) * Weather.help("dig"), 0.03, 0.95):
			var ore: String = r.ore
			if ore == "": ore = "uncut_" + String(["sapphire", "sapphire", "sapphire", "emerald", "emerald", "ruby", "diamond"].pick_random())
			Game.gather(ore)
			Game.say("Some %s comes loose." % Count.thing(ore))
			Game.add_xp("mining", float(r.xp) * (1.0 + maxi(0, Game.lvl("mining") - 40) * float(r.get("grows", 0.0))))
			Game.event("mine")
			Game.note("mine", ore)
			if randf() < 0.004:
				Game.give("uncut_" + String(["sapphire", "emerald", "ruby"].pick_random()))
				Game.say("Something bright rolls out of the rubble!", Color("#7f0000"))
			if int(r.respawn) > 0:
				o.deplete(int(r.respawn))
				return _end_gather()
			if not Game.room_for(ore):
				Game.no_room("Your satchel won't take another lump.")
				return _end_gather()
		return true)

static func fish(o: WorldObject, opt: String) -> void:
	var f: Dictionary = DB.FISHING[opt]
	var low: Array = f["catch"][-1]
	if not need("fishing", low[1], "fish here like that"): return
	if not Game.has(f.tool): Game.say("You need a %s to fish here." % Count.thing(f.tool)); return
	if f.bait != "" and not Game.has(f.bait): Game.say("You don't have any %s left." % Count.thing(f.bait)); return
	if not Game.room_for(low[0]): Game.no_room("There's no room left for fish."); return
	Game.say("You settle down to wait for a bite.")
	var p: Player = Game.player
	p.model.hold({"net": "", "lobster_pot": ""}.get(f.tool, f.tool), "")
	p.face_target = o
	Sfx.play("splash", 0.6)
	p.start("fish", 5, func() -> bool:
		if f.bait != "" and not Game.has(f.bait): Game.say("You've run out of %s." % Count.thing(f.bait)); return _end_gather()
		for c: Array in f["catch"]:
			if Game.lvl("fishing") < int(c[1]): continue
			if randf() < clampf(0.28 + (Game.cur("fishing") + Crowd.company("fish") - int(c[1])) * 0.009, 0.0, 0.85) * Weather.help("fish"):
				if f.bait != "": Game.remove_item(f.bait)
				Game.gather(c[0])
				Game.say("Into the bag: %s." % Count.thing(c[0]).replace("raw ", ""))
				Game.add_xp("fishing", c[2])
				Game.event("fish")
				Game.note("fish", c[0])
				Sfx.play("splash", 0.5)
				break
		if not Game.room_for(low[0]): Game.no_room("There's no room left for fish."); return _end_gather()
		return true)

static func pick(o: WorldObject) -> void:
	var id := "coconut" if o.id == "palm" else o.id
	if not Game.can_hold(id): Game.no_room(); return
	Game.player.model.play("bend" if id != "coconut" else "climb", 0.6)
	Sfx.play("pickup", 0.6)
	Game.add_item(id)
	Game.say("You pick some %s." % id if id != "coconut" else "You shake down a coconut.")
	o.deplete(25 if id != "coconut" else 90)

# ---------------------------------------------------------------- making things
static func station(o: WorldObject) -> void:
	var st: String = o.def.station
	var list: Array[Dictionary] = []
	for r in DB.recipes_for_station(st):
		if st == "anvil":
			if Game.count(r["in"].keys()[0]) > 0: list.append(r)
		elif can_make(r): list.append(r)
	if st == "anvil" and not Game.has("hammer"): Game.say("You'll need a hammer for that."); return
	if list.is_empty():
		Game.say({"furnace": "You have nothing to smelt. Bring ores or bars here.", "anvil": "You need some metal bars to smith.", "range": "You have nothing to cook, and nothing to brew.", "fire": "You have nothing to cook, and nothing to brew.", "spinning_wheel": "You need wool or flax to spin.", "millstone": "You need wheat and an empty pot.", "sawmill": "You need logs and some coins. Better wood costs more to saw.", "loom": "You need 4 balls of wool to weave a bolt of cloth."}.get(st, "That does nothing."))
		return
	Game.hud.open_make(list, o)

static func _gone(o: Variant) -> bool: return not is_instance_valid(o) or (o as Node).is_queued_for_deletion()

static func can_make(r: Dictionary) -> bool:
	for i: String in r["in"]: if not Game.has(i, r["in"][i]): return false
	for t: String in r.tools: if not Game.has_tool(t): return false
	return true

static func produce(r: Dictionary, qty: int, at: WorldObject = null) -> void:
	var p: Player = Game.player
	if not need(r.skill, r.level, "%s that" % r.verb): return
	if r.has("quest") and not Quest.done(r.quest): Game.say("You don't know how to %s that. Finish %s first." % [r.verb, DB.QUESTS[r.quest].name]); return
	if not can_make(r): Game.say("You don't have everything you need to %s that." % r.verb); return
	p.stop()
	# A fire can burn out while the food is on it, or before the player has chosen what to cook.
	var here := at != null
	if here and _gone(at): Game.say("The fire has gone out."); return
	if here: p.face_target = at
	var left := [qty]
	p.model.hold("hammer" if r.anim == "smith" else "", "")
	p.start(r.anim, r.ticks, func() -> bool:
		if here and _gone(at): Game.say("The fire has gone out."); return _end_gather()
		if not can_make(r): return _end_gather()
		if r.skill in ["smithing", "fletching"] and r.out != "nothing" and Knacks.lucky(r.skill): Game.say("%s: you didn't need the materials after all." % Knacks.ROWS[r.skill][0])
		else: for i: String in r["in"]: Game.remove_item(i, r["in"][i])
		Sfx.play(r.sfx, 0.7)
		if r.has("burn") and randf() < burn_chance(r) * _care(at) * Knacks.less("cooking") / Combat.prayer_mult("steady"):
			Game.give("burnt_food")
			Game.say("Burnt. The gulls will have it.")
		elif r.has("fail") and randf() < float(r.fail) / Combat.prayer_mult("steady") and not Charms.use("tr_ring_forge"):
			Game.say("The iron crumbles. Too much dirt in it.")
		else:
			Game.give(r.out, r.qty)
			if r.station == "furnace" and r.skill == "smithing" and Charms.worn("tr_ring_forge") and randf() < 0.1 and Charms.use("tr_ring_forge"): Game.give(r.out); Game.say("Your ring glows, and there are two.")
			for b: String in r.get("returns", []): Game.give(b)
			Game.add_xp(r.skill, r.xp)
			if r.event != "": Game.event(r.event)
			Game.note({"smithing": "smelt" if r.station == "furnace" else "smith", "crafting": "craft", "fletching": "fletch", "herblore": "brew", "cooking": "cook", "construction": "saw"}.get(r.skill, "make"), r.out, r.qty)
			Game.say("You %s %s." % [r.verb, _article(r)])
		left[0] -= 1
		if left[0] <= 0 or not can_make(r): return _end_gather()
		return true, r.ticks)

static func _article(r: Dictionary) -> String:
	var n := Count.thing(r.out)
	if r.qty > 1: return "%d %ss" % [r.qty, n.trim_suffix("s")]
	if n.ends_with("s") or n.begins_with("some"): return "the " + n
	return ("an " if n[0] in ["a", "e", "i", "o", "u"] else "a ") + n

## Good ranges burn less: the better ones at home, and Marla's once she is a friend.
static func _care(at: WorldObject) -> float:
	if at == null: return 1.0
	if at.id == "ha_oven": return 0.0
	if at.id == "house_spot": return 1.0 - 0.3 * House.tier(at.data.pid)
	if at.data.get("marla", false) and Quest.done("cake"): return 0.4
	return 1.0

static func burn_chance(r: Dictionary) -> float:
	var stop_at := float(r.burn)
	return clampf(0.5 * (stop_at - Game.cur("cooking")) / maxf(1.0, stop_at - float(r.level)), 0.0, 0.55)

static func tan_hides() -> void:
	var done := 0
	for h: Array in [["cowhide", "leather", 1], ["wolf_pelt", "wolfhide", 15], ["drake_hide_raw", "drakehide", 60]]:
		var n := mini(Game.count(h[0]), Game.count("coins") / int(h[2]))
		if n > 0:
			Game.remove_item(h[0], n); Game.remove_item("coins", n * int(h[2])); Game.give(h[1], n)
			done += n
	if done > 0:
		Game.say("Hesk tans %d hide%s for you." % [done, "" if done == 1 else "s"])
		Game.event("tan")
		Sfx.play("craft")
	else: Game.say("You need a hide and some coins. Shaggy hide costs 1 coin, wolf pelt 15 and drake hide 60.")

static func fill_all() -> void:
	var n := 0
	for v: Array in [["bucket", "bucket_water"], ["vial", "vial_water"]]:
		var c := Game.count(v[0])
		if c > 0: Game.remove_item(v[0], c); Game.give(v[1], c); n += c
	if n > 0: Game.say("You fill your containers with water."); Sfx.play("splash", 0.6)
	else: Game.say("You need an empty bucket or vial to fill.")

# ---------------------------------------------------------------- firemaking
static func light(slot: int) -> void:
	var it = Game.inv[slot]
	if it == null or not DB.LOGS.has(it.id): return
	var id: String = it.id
	var d: Array = DB.LOGS[id]
	if not Game.has("tinderbox"): Game.say("You need a tinderbox to light a fire."); return
	if not need("firemaking", d[0], "burn those logs"): return
	var p: Player = Game.player
	if Game.aboard: Game.say("A fire on a wooden boat? Best not."); return
	if Game.world.object_at(p.tile) != null: Game.say("You can't light a fire here."); return
	p.stop()
	Game.say("You strike a spark.")
	p.start("craft", 2, func() -> bool:
		if not Game.has(id): return false
		if randf() > clampf(0.35 + Game.cur("firemaking") * 0.012, 0.0, 0.98): return true
		var t := p.tile
		Game.remove_item(id)
		Game.world.spawn_fire(t, 100 + randi_range(0, 80))
		Game.say("The wood takes. Mind your boots.")
		Game.add_xp("firemaking", d[1] * Weather.help("kindle"))
		Game.event("light")
		Game.note("light", id)
		Sfx.play("fire")
		for s: Vector2i in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if Game.world.can_step(t, s): p.travel([t + s]); break
		return false)

# ---------------------------------------------------------------- farming
static func farm(o: WorldObject, opt: String) -> void:
	var pid: String = o.data.pid
	var p: Dictionary = Game.patches.get(pid, {})
	var pl: Player = Game.player
	pl.face_target = o
	match opt:
		"Rake":
			if not Game.has_tool("rake"): Game.say("You need a rake to weed this patch. Tansy sells them."); return
			var left := [int(p.get("weeds", 3))]
			pl.model.hold("rake", "")
			pl.start("rake", 3, func() -> bool:
				left[0] -= 1
				Sfx.play("rake", 0.7)
				Game.give("weeds")
				Game.add_xp("farming", 4.0)
				Game.patches[pid] = {"weeds": left[0], "seed": ""}
				o.refresh_patch()
				if left[0] <= 0: Game.say("You clear the weeds."); return _end_gather()
				return true)
		"Plant":
			var seeds: Array[String] = []
			for s: String in DB.CROPS: if DB.CROPS[s].type == o.data.kind and Game.has(s, DB.CROPS[s].n): seeds.append(s)
			if seeds.is_empty(): Game.say("You need %s to plant here." % ("a herb seed" if o.data.kind == "herb" else "3 vegetable seeds")); return
			var names: Array = []
			for s in seeds: names.append("%s (level %d)" % [DB.item_name(s), DB.CROPS[s].level])
			Game.hud.pick("Plant which seed?", names, func(i: int) -> void: plant(o, seeds[i]))
		"Compost":
			if Farming.state(p) != "empty": Game.say("Compost goes on a raked patch, before you plant anything."); return
			if p.get("compost", false): Game.say("This patch already has compost."); return
			if not Game.remove_item("compost"): Game.say("You need some compost."); return
			Game.give("bucket")
			p["compost"] = true
			Game.patches[pid] = p
			Game.add_xp("farming", 18.0)
			pl.model.play("bend", 0.6)
			Game.say("You treat the patch with compost. Crops are less likely to die.")
		"Inspect":
			var c: Dictionary = DB.CROPS[p.seed]
			var secs := maxf(0.0, float(c.stage) * 3.0 - (Game.clock - float(p.at)))
			Game.say("The %s will be ready in about %d seconds." % [Count.thing(c.gives).replace("muddy ", ""), int(secs)])
		"Harvest":
			if o.data.kind != "herb" and not Game.has_tool("spade"): Game.say("You need a spade to dig up the crop."); return
			var c: Dictionary = DB.CROPS[p.seed]
			if not p.has("yield"): p["yield"] = randi_range(5, 8) + (2 if p.get("compost", false) else 0)
			pl.start("bend", 2, func() -> bool:
				if not Game.room_for(c.gives): Game.no_room(); return _end_gather()
				Game.gather(c.gives)
				if Charms.worn("tr_amulet_harvest") and randf() < 0.2 and Charms.use("tr_amulet_harvest"): Game.give(c.gives)
				Game.add_xp("farming", c.harvest)
				Game.event("harvest")
				Game.note("harvest", c.gives)
				Sfx.play("pickup", 0.6)
				p["yield"] = int(p["yield"]) - 1
				if p["yield"] <= 0:
					Game.patches[pid] = {"weeds": 0, "seed": ""}
					o.refresh_patch()
					Game.say("You've harvested the whole patch.")
					return _end_gather()
				return true)
		"Clear":
			if not Game.has_tool("spade"): Game.say("You need a spade to clear this patch."); return
			pl.model.play("bend", 0.6)
			Game.patches[pid] = {"weeds": 0, "seed": ""}
			o.refresh_patch()
			Game.say("You clear the dead plants.")

static func plant(o: WorldObject, seed_id: String) -> void:
	var c: Dictionary = DB.CROPS[seed_id]
	if not need("farming", c.level, "plant that"): return
	if not Game.has_tool("seed_dibber"): Game.say("You need a dibber to plant seeds."); return
	if c.type != o.data.kind: Game.say("That won't grow in this kind of patch."); return
	if Farming.state(Game.patches.get(o.data.pid, {})) != "empty": Game.say("This patch isn't ready for planting."); return
	if not Game.remove_item(seed_id, c.n): Game.say("You need %d of those seeds." % c.n); return
	var old: Dictionary = Game.patches.get(o.data.pid, {})
	var comp: bool = old.get("compost", false)
	var dies := -1
	if randf() < (0.05 if comp else 0.18): dies = randi_range(1, 2)
	Game.patches[o.data.pid] = {"weeds": 0, "seed": seed_id, "at": Game.clock, "compost": comp, "dies_at": dies}
	o.refresh_patch()
	Game.player.model.play("bend", 0.7)
	Sfx.play("rake", 0.5)
	Game.add_xp("farming", c.plant)
	Game.event("plant")
	Game.note("plant", seed_id)
	Game.say("You plant the seeds. They'll take about %d seconds to grow." % (int(c.stage) * 3))

static func compost() -> void:
	if Game.count("weeds") < 3 or not Game.has("bucket"): Game.say("Bring 3 weeds and an empty bucket to make compost."); return
	Game.remove_item("weeds", 3); Game.remove_item("bucket"); Game.give("compost")
	Game.add_xp("farming", 8.0)
	Game.say("You turn the weeds into a bucket of compost.")

# ---------------------------------------------------------------- thieving
static func pickpocket(n: Npc) -> void:
	var d: Dictionary = DB.PICKPOCKET[n.id]
	if not need("thieving", d.level, "pick this pocket"): return
	var p: Player = Game.player
	p.face_target = n
	p.model.play("use", 0.5)
	Game.say("You drift a little too close to the %s." % n.def.name.to_lower())
	p.busy = 2
	if randf() > (1.0 - clampf(0.6 + (Game.cur("thieving") - int(d.level)) * 0.008 + Knacks.percent("thieving") / 100.0, 0.0, 0.97)) / Combat.prayer_mult("steady") / Weather.help("steal"):
		var l: Array = d.loot.pick_random()
		Game.give(l[0], randi_range(l[1], l[2]))
		Game.add_xp("thieving", d.xp)
		Game.say("Your fingers come away with something.")
		Game.event("steal")
		Game.note("steal", n.id)
		Sfx.play("steal")
	elif Charms.worn("tr_amulet_hush") and randf() < 0.6 and Charms.use("tr_amulet_hush"): Game.say("They look straight at you, and see somebody else.")
	else:
		n.say(["Hands off!", "Thief! Over here!", "I felt that."].pick_random())
		n.face_target = p
		n.play("slash", 0.5)
		p.hurt(d.dmg)
		if p.dying: return
		p.stop()
		p.stunned = 7
		p.model.loop_anim = "stun"
		Game.say("Your head rings.")
		Sfx.play("stun")

static func stall(o: WorldObject) -> void:
	var d: Dictionary = DB.STALLS[o.id]
	if not need("thieving", d.level, "steal from this stall"): return
	if Game.free_slots() == 0: Game.no_room(); return
	for n: Npc in Game.world.npcs:
		if n.id == "guard" and not n.dead and n.target == null and n.dist(Game.player.tile) <= 3:
			n.say("Oi! I saw that!")
			n.target = Game.player
			Game.say("A guard has seen you!")
			return
	Game.player.model.play("use", 0.5)
	var l: Array = d.loot.pick_random()
	Game.give(l[0], randi_range(l[1], l[2]))
	Game.add_xp("thieving", d.xp)
	Game.note("steal", o.id)
	Game.say("You steal %s." % ("a " + Count.thing(l[0]) if not DB.item_name(l[0]).ends_with("s") else Count.thing(l[0])))
	Sfx.play("steal")
	o.depleted = true
	o.respawn = d.respawn

static func treasure(o: WorldObject) -> void:
	if not need("thieving", 45, "pick this lock"): return
	Game.player.model.play("bend", 0.7)
	Game.add_xp("thieving", 150.0)
	Game.give("coins", randi_range(200, 600))
	Game.give(["uncut_emerald", "uncut_ruby", "death_rune", "law_rune", "frostbloom_seed"].pick_random(), 2)
	Game.say("The lock gives. Somebody was saving this.")
	Game.note("open", "treasure_chest")
	Sfx.play("coins")
	o.depleted = true
	o.respawn = 150

# ---------------------------------------------------------------- runecraft, agility, misc
static func runecraft(o: WorldObject) -> void:
	var r: String = o.data.rune
	var a: Array = DB.ALTARS[r]
	if not need("runecraft", a[0], "craft %s motes" % DB.mote(r)): return
	var n := Game.count("rune_essence")
	if n == 0: Game.say("You need raw motestone. It can be mined at the Ironback Mine."); return
	var mult := 1 + Game.lvl("runecraft") / int(a[2])
	Game.remove_item("rune_essence", n)
	var made := Wells.made(r, int(n * mult * Knacks.more("runecraft")))
	Game.give(r + "_rune", made)
	Game.add_xp("runecraft", n * float(a[1]))
	Game.player.model.play("pray", 1.0)
	Game.say("%d %s motes settle in your hands, still warm.%s" % [made, DB.mote(r), Wells.said(r)])
	Game.event("essence")
	Game.note("rune", r + "_rune", made)
	Sfx.play("magic")
	Game.world.burst(o.center() + Vector3(0, 1.3, 0), Color(WorldObject.RUNE_COL[r]))

static func agility(o: WorldObject) -> void:
	if not need("agility", o.data.get("level", 1), "use this shortcut"): return
	var p: Player = Game.player
	var to := Vector2i(o.data.to[0], o.data.to[1])
	var anim: String = {"ag_log": "balance", "ag_net": "climb", "ag_hurdle": "jump", "ag_rope": "jump", "ag_pipe": "crawl", "ag_stones": "jump"}[o.id]
	var secs := maxi(2, int(ceilf(Vector2(to - p.tile).length() / 2.0)))
	p.busy = secs
	p.model.loop_anim = ""
	p.model.play(anim, secs * DB.TICK)
	Sfx.play("jump", 0.6)
	Game.world.glide(p, to, secs, anim)
	Game.world.later(secs, func() -> void:
		Game.add_xp("agility", 10.0 if not o.data.has("level") else 6.0)
		if not o.data.has("step"): return
		var s: int = o.data.step
		if s == 0: Game.lap_step = 1
		elif Game.lap_step == s: Game.lap_step = s + 1
		if s == 5 and Game.lap_step == 6:
			Game.lap_step = 0
			Game.laps += 1
			Game.add_xp("agility", 45.0)
			Game.give("coins", 25)
			Game.say("You complete a lap of the course. Total laps: %d." % Game.laps, Color("#7f0000"))
			Game.event("lap")
			Game.note("lap", "fenn"))

static func dummy(o: WorldObject) -> void:
	var p: Player = Game.player
	p.face_target = o
	p.start("", 4, func() -> bool:
		if Game.lvl("attack") >= 8: Game.say("The dummy has taught you all it knows."); return false
		p.model.play("slash", 0.6)
		Sfx.play("hit", 0.6)
		Game.add_xp("attack", 5.0)
		return true, 1)

static func crypt_door(_o: WorldObject) -> void:
	var p: Player = Game.player
	if p.tile.x > 97: travel_fade(MapData.deep(96, 142), "You leave the Hollow Crypt.")
	elif Game.quests.king >= 3: travel_fade(MapData.deep(99, 142), "The crypt key turns with a groan.")
	else: Game.say("The door is sealed. There must be a key somewhere.")

static func player_death() -> void:
	var p: Player = Game.player
	if not p.dying: return
	if Packs.rescued(): return
	var fell := p.tile
	Game.autocast = ""
	Game.hp = Game.max_hp()
	Game.prayer_points = Game.lvl("prayer")
	Game.energy = 100.0
	for s: String in DB.SKILLS: Game.boosts[s] = 0
	p.dying = false
	p.model.shot = ""
	Crowd.react("you_died", {}, 2)
	Game.hud.fade()
	p.teleport(Vector2i(63, 65))
	Fallen.drop(fell, p.kept_extra)
	Game.equip_changed.emit()
	Game.inv_changed.emit()
	Game.stats_changed.emit()

# ---------------------------------------------------------------- inventory items
static func item_options(id: String) -> Array:
	var it: Dictionary = DB.items[id]
	var o: Array = []
	if it.has("heal"): o.append("Eat")
	if it.has("potion"): o.append("Drink")
	if it.has("equip"): o.append("Wield" if it.equip.slot in ["weapon", "shield", "ammo"] else "Wear")
	if DB.BONES.has(id): o.append("Bury")
	if id.begins_with("grimy_"): o.append("Clean")
	if DB.LOGS.has(id): o.append("Light")
	if id in ["bird_snare", "box_trap"]: o.append("Set-out")
	if id.ends_with("_wing"): o.append("Release")
	if id.ends_with("_salvage"): o.append("Sort")
	o.append_array(Packs.item_options(id))
	o.append("Use")
	if id in ["bucket_water", "bucket_milk"]: o.append("Empty")
	o.append("Drop")
	o.append("Examine")
	return o

static func item_action(slot: int, opt: String) -> void:
	var s = Game.inv[slot]
	if s == null or Game.player.dying: return
	var id: String = s.id
	var it: Dictionary = DB.items[id]
	var p: Player = Game.player
	if Packs.item_act(id, slot, opt): return
	match opt:
		"Eat":
			if p.eat_cd > 0 or p.stunned > 0: return
			p.eat_cd = 3
			p.attack_cd += 3
			Game.remove_at(slot)
			var before := Game.hp
			Game.heal(roundi(int(it.heal) * Knacks.more("hitpoints")))
			for k: String in it.get("lifts", {}): Game.boost(k, int(it.lifts[k]))
			p.model.play("eat", 0.6)
			Sfx.play("eat")
			Game.note("eat", id)
			Game.say("You eat the %s.%s" % [it.name.to_lower(), " It does you good." if Game.hp > before else ""])
		"Drink":
			if p.eat_cd > 0 or p.stunned > 0: return
			p.eat_cd = 3
			drink(slot, it)
		"Wield", "Wear": Game.equip_slot(slot)
		"Bury":
			if p.busy > 0: return
			p.stop()
			p.busy = 2
			Game.remove_at(slot)
			p.model.play("bend", 0.9)
			Sfx.play("bury")
			Game.add_xp("prayer", DB.BONES[id])
			Game.event("bury")
			Game.note("bury", id)
			Game.say("You lay the bones in the ground.")
		"Clean":
			clean_herb(slot)
		"Light": light(slot)
		"Set-out": Hunter.lay(slot, "snare" if id == "bird_snare" else "box")
		"Release": Hunter.release(slot, id)
		"Sort": Sailing.sort(slot, id)
		"Empty":
			Game.inv[slot] = {"id": "bucket", "qty": 1}
			Game.inv_changed.emit()
		"Drop":
			if Game.aboard: Game.say("It would only sink. You keep hold of it."); return
			Game.inv[slot] = null
			Game.inv_changed.emit()
			Game.world.drop_item(id, int(s.qty), p.tile, 300)
			Sfx.play("pickup", 0.5)
		"Examine": Game.say(it.examine); Packs.looked("item", id)

static func clean_herb(slot: int, quiet := false) -> bool:
	var h: String = String(Game.inv[slot].id).substr(6)
	var lv: int = {"mossleaf": 1, "bitterwort": 4, "silverthyme": 17, "emberroot": 22, "dreamcap": 37, "frostbloom": 51}.get(h, DB.HERBS.get(h, [99, 0.0])[0])
	if quiet and Game.lvl("herblore") < lv: return false
	if not need("herblore", lv, "clean this herb"): return false
	Game.inv[slot] = {"id": h, "qty": 1}
	Game.inv_changed.emit()
	Game.add_xp("herblore", {"mossleaf": 3.0, "bitterwort": 4.0, "silverthyme": 5.0, "emberroot": 7.0, "dreamcap": 9.0, "frostbloom": 12.0}.get(h, DB.HERBS.get(h, [99, 0.0])[1]))
	Game.event("clean")
	Game.note("clean", h)
	if not quiet:
		Game.say("You clean the %s." % h)
		Sfx.play("craft", 0.5)
	return true

static func drink(slot: int, it: Dictionary) -> void:
	var kind: String = it.potion
	if Knacks.lucky("herblore"): Game.say("Small Sips: you hardly touched it.")
	else: Game.inv[slot] = {"id": "%s_potion_%d" % [kind, it.dose - 1] if it.dose > 1 else "vial", "qty": 1}
	Game.inv_changed.emit()
	match kind:
		"prayer": Game.restore_prayer(7 + Game.lvl("prayer") / 4)
		"energy": Game.energy = minf(100.0, Game.energy + 25.0)
		"greater_prayer": Game.restore_prayer(10 + Game.lvl("prayer") / 3)
		"greater_energy": Game.energy = minf(100.0, Game.energy + 45.0)
		_:
			for s: String in DB.POTIONS[kind]: Game.boost(s, 5 + int(Game.lvl(s) * 0.15) if kind.begins_with("greater_") else 3 + Game.lvl(s) / 10)
	Sfx.play("drink")
	Game.note("drink", kind)
	Game.player.model.play("eat", 0.6)
	Game.say("You take a swig of %s." % it.name.split("(")[0].to_lower())

## Use one inventory item on another.
static func use_items(a: int, b: int) -> void:
	if a == b or Game.inv[a] == null or Game.inv[b] == null: return
	var x: String = Game.inv[a].id
	var y: String = Game.inv[b].id
	if Packs.use_items(x, y, a, b): return
	if x == "tinderbox" and DB.LOGS.has(y): light(b); return
	if y == "tinderbox" and DB.LOGS.has(x): light(a); return
	var list := DB.recipes_for_items(x, y)
	if list.is_empty(): Game.say("That wants boiling, with something odd in it. Take it to a fire or a range." if DB.recipes.any(func(r: Dictionary) -> bool: return r.skill == "herblore" and r.station == "cook" and r["in"].has(x) and r["in"].has(y)) else "That does nothing."); return
	var ok: Array[Dictionary] = []
	for r in list: if can_make(r): ok.append(r)
	if ok.is_empty():
		var r: Dictionary = list[0]
		var miss: Array = []
		for i: String in r["in"]: if not Game.has(i, r["in"][i]): miss.append(Count.items(i, int(r["in"][i])))
		for t: String in r.tools: if not Game.has_tool(t): miss.append(DB.item_name(t))
		Game.say("You also need: %s." % ", ".join(miss).to_lower())
		return
	Game.hud.open_make(ok, null)

## Use an inventory item on something in the world.
static func use_on(e: Entity, slot: int) -> void:
	if Game.inv[slot] == null: return
	var id: String = Game.inv[slot].id
	if Packs.use_on(e, id, slot): return
	if e is WorldObject:
		var o := e as WorldObject
		var st: String = o.def.station
		if o.id == "house_spot" and House.tier(o.data.pid) > 0:
			if o.data.kind == "altar" and DB.BONES.has(id): House.offer(id); return
			if o.data.kind == "sink" or (o.data.kind == "garden" and House.tier(o.data.pid) > 1): fill_all(); return
			if o.data.kind == "strongbox": Game.hud.open_bank(); return
		if o.id == "house_spot" and House.tier(o.data.pid) == 0: House.use(o, "Build"); return
		if o.id in ["trap_log", "trap_net"] and o.trap == "": Hunter.set_site(o); return
		if o.trap == "set": Hunter.treat(o, id); return
		if o.id == "palm": Game.say("Shaking it by hand works better."); return
		if o.id == "patch":
			if DB.CROPS.has(id): plant(o, id)
			elif id == "compost": farm(o, "Compost")
			elif id == "rake" and o.options() == ["Rake"]: farm(o, "Rake")
			else: Game.say("That does nothing.")
			return
		if o.id in ["well", "fountain"]: fill_all(); return
		if o.id == "tanning_rack": tan_hides(); return
		if o.id == "compost_bin": compost(); return
		if o.id == "altar" and DB.BONES.has(id): Game.say("Father Aldous would rather you buried those."); return
		if o.id == "rune_altar": runecraft(o); return
		if o.def.stump != "" and id.ends_with("_axe") and DB.TREES.has(o.def.get("as", "")): chop(o); return
		if o.id.begins_with("rock_") and id.ends_with("_pickaxe") and DB.ROCKS.has(o.id.substr(5)): mine(o); return
		if o.id.begins_with("fish_"):
			for f: String in DB.FISHING: if f in o.options() and id in [DB.FISHING[f].tool, DB.FISHING[f].bait]: fish(o, f); return
		if o.id in ["bank_booth", "bank_chest"]: Game.hud.open_bank(); return
		var list: Array[Dictionary] = []
		if st != "":
			for r in DB.recipes_for_station(st): if (r["in"].has(id) or id == "hammer") and (st == "anvil" or can_make(r)) and Game.has(r["in"].keys()[0]): list.append(r)
		if list.is_empty(): Game.say("That does nothing.")
		else: Game.hud.open_make(list, o)
	elif e is Npc:
		if e.id == "dairy_cow" and id == "bucket": milk()
		elif e.id == "sheep" and id == "shears": shear(e)
		elif e.id == "cow" and id == "bucket": Game.say("She gives you a look. Milk comes from the dairy cow, in the sheep pen.")
		elif e.id == "tanner": tan_hides()
		elif Hunter.PREY.has(e.id) and id == "butterfly_net" and Hunter.PREY[e.id].trap == "": Hunter.net(e)
		else: Game.say("That does nothing.")
	else: Game.say("That does nothing.")

static func milk() -> void:
	if not Game.remove_item("bucket"): Game.say("You need an empty bucket to milk the cow."); return
	Game.give("bucket_milk")
	Game.player.model.play("bend", 1.0)
	Sfx.play("splash", 0.4)
	Game.say("You milk the cow.")

static func shear(n: Npc) -> void:
	if n.shorn > 0: Game.say("This one has nothing left to give."); return
	if not Game.has("shears"): Game.say("You need some shears to do that."); return
	if not Game.can_hold("wool"): Game.no_room(); return
	Game.give("wool")
	n.shorn = 50
	n.refresh()
	Game.player.model.play("bend", 0.7)
	Sfx.play("craft")
	Game.say("One warm armful of wool.")

static func _npc(n: Npc, opt: String) -> void:
	if opt == "Look-at": Packs.looked("npc", n.id)
	if Packs.npc_act(n, opt): return
	if n.def.has("travel") and opt == n.def.get("travel_option", "Travel"): Travel.open(n.def.travel[0], n.def.travel[1]); return
	match opt:
		"Pickpocket": pickpocket(n)
		"Bank": Game.hud.open_bank()
		"Exchange": Game.hud.open_exchange()
		"Trade": Game.hud.open_shop(n.def.shop)
		"Milk": milk()
		"Shear": shear(n)
		"Catch": Hunter.net(n)
		"Shipyard":
			if Sailing.owned(): Game.hud.open_shipyard()
			else:
				n.face_target = Game.player
				Talk.start(n, opt)
		"Follow" when n is Adventurer: Game.player.trail = n
		"Dismiss": (n as Adventurer).leave_team()
		"Add friend", "Remove friend":
			var a := n as Adventurer
			a.me.friend = opt == "Add friend"
			Game.say("%s is %s your friends list." % [a.me.name, "now on" if a.me.friend else "no longer on"])
		"Talk-to", "Assignment", "Trade with", "Team up":
			n.face_target = Game.player
			Game.note("talk", n.id)
			Talk.start(n, opt)

# ---------------------------------------------------------------- magic
static func rune_free(r: String) -> bool: return Game.weapon().get("infinite", "") == r

static func can_cast(id: String, quiet := false) -> bool:
	var s := DB.spell(id)
	if Game.cur("magic") < int(s.level):
		if not quiet: Game.say("That spell is still beyond you.")
		return false
	if s.has("quest") and not Quest.done(s.quest):
		if not quiet: Game.say("You need to finish %s before you can use this spell." % DB.QUESTS[s.quest].name)
		return false
	var short := Charms.pay(s.runes, true)
	if short != "" and not quiet: Game.say("You're short of %ss for that." % Count.thing(short))
	return short == ""

static func spend_runes(id: String) -> void:
	var s := DB.spell(id)
	if Knacks.lucky("magic") or Sets.spares("motes"): return
	Charms.pay(s.runes)

static func cast_self(id: String) -> void:
	var s := DB.spell(id)
	var p: Player = Game.player
	if p.busy > 0 or p.dying or p.stunned > 0 or not can_cast(id): return
	p.stop()
	var to := Vector2i(s.to[0], s.to[1])
	var wait := (4 if Goals.claimed("vale", "hard") else 10) if id == "home" else 3
	if s.get("house", false) and not House.owned("parlour"): Game.say("You don't have a house yet. There's one for sale north of town."); return
	if id == "home" and p.under_attack_by != null: Game.say("Not while something's trying to hit you."); return
	spend_runes(id)
	p.busy = wait + 1
	p.model.play("cast" if id != "home" else "pray", wait * DB.TICK)
	Sfx.play("teleport")
	if DisplayServer.get_name() != "headless": Fx.column(Game.world.effects, p.position, Color(s.col))
	Game.world.later(wait, func() -> void:
		if p.dying: return
		Game.hud.fade()
		p.teleport(to)
		Game.add_xp("magic", s.xp)
		Game.note("teleport", id))

## Some other thing, worth between so much and so much of this one: [item, how many].
static func muddled(item: String, least: float, most: float) -> Array:
	var v := maxf(1.0, DB.worth(item))
	var l: Array = DB.items.keys().filter(func(i: String) -> bool: return i != item and i != "coins" and Exchange.tradeable(i) and DB.worth(i) >= v * least and DB.worth(i) <= maxf(1.0, v * most))
	if l.is_empty(): return ["coins", maxi(1, int(v * least))]
	return [l.pick_random(), 1]

static func cast_item(id: String, slot: int) -> void:
	var it = Game.inv[slot]
	if it == null or Game.player.busy > 0 or not can_cast(id): return
	var item: String = it.id
	var p: Player = Game.player
	if id in ["low_alch", "high_alch"]:
		if item == "coins" or DB.items[item].get("untradeable", false): Game.say("It won't have it. Some things are happy as they are."); return
		spend_runes(id)
		if Game.inv[slot] == null or Game.inv[slot].id != item: Game.say("The spell goes out, like a match."); return
		Game.remove_at(slot)
		var got := muddled(item, 0.5 if id == "low_alch" else 0.75, 0.9 if id == "low_alch" else 1.2)
		Game.give(got[0], got[1])
		Game.say("It thinks about it, and then it's %s." % (Count.many(1, Count.thing(got[0])) if got[1] == 1 else Count.items(got[0], got[1])))
		Game.note("alch", item)
		Sfx.play("teleport", 0.5)
	elif id == "superheat":
		var best: Dictionary = {}
		for st: String in ["furnace", "range"]:
			for r in DB.recipes_for_station(st):
				if r["in"].has(item) and can_make(r) and Game.lvl(r.skill) >= int(r.level) and not (r.has("quest") and not Quest.done(r.quest)) and (best.is_empty() or int(r.level) >= int(best.level)): best = r
		if best.is_empty(): Game.say("There's nothing that a fire would do for that, or not without something else, or not by you."); return
		spend_runes(id)
		for i: String in best["in"]: Game.remove_item(i, best["in"][i])
		Game.give(best.out, int(best.qty))
		for i: String in best.get("returns", []): Game.give(i)
		Game.add_xp(best.skill, best.xp)
		Sfx.play("fire")
	elif id == "loafcraft":
		if not DB.BONES.has(item): Game.say("This one wants bones."); return
		spend_runes(id)
		var n := 0
		for i in Game.INV_SIZE: if Game.inv[i] != null and DB.BONES.has(Game.inv[i].id): Game.inv[i] = {"id": "bread", "qty": 1}; n += 1
		Game.inv_changed.emit()
		Game.say("%d loaves. Don't think about it." % n)
	elif id == "straighten":
		var plank := item.replace("_logs", "_plank")
		if not DB.LOGS.has(item) or not DB.items.has(plank): Game.say("This one wants logs that would make a plank."); return
		spend_runes(id)
		Game.remove_at(slot)
		Game.give(plank)
		Game.note("saw", plank)
		Sfx.play("saw")
	Game.add_xp("magic", DB.spell(id).xp)
	p.stop()
	p.busy = 3
	p.model.play("cast", 0.9)

static func toggle_prayer(id: String) -> void:
	var d := DB.prayer(id)
	if Game.active_prayers.has(id):
		Game.active_prayers.erase(id)
		Sfx.play("prayer_off", 0.6)
	else:
		if not need("prayer", d.level, "use %s" % d.name): return
		if d.has("quest") and not Quest.done(d.quest): Game.say("You need to finish %s before you can make this vow." % DB.QUESTS[d.quest].name); return
		if Game.prayer_points <= 0.0: Game.say("Your candle is out. An altar will set you right."); return
		for o: String in Game.active_prayers.keys():
			for g: String in DB.prayer(o).group: if g in d.group: Game.active_prayers.erase(o); break
		Game.active_prayers[id] = true
		if d.has("promise"):
			Game.say("You promise: \"%s\"" % Vows.promise(id), Color("#5a3a7a"))
			if d.promise == "hurry" and Game.running: Game.running = false; Game.stats_changed.emit()
			elif d.promise == "clank" and Vows.clanking() != "": Game.say("It won't do anything for you yet. Your %s clanks." % Count.low(DB.item_name(Vows.clanking())))
			elif d.promise == "light" and not Vows.holds(id): Game.say("It won't do anything until you've put something down.")
		Sfx.play("prayer", 0.6)
	Game.prayers_changed.emit()
