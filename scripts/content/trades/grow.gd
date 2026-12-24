extends RefCounted
## Things that take their time: trees that you plant, birdhouses, and shrines that want looking after.
const R := preload("res://scripts/content/trades/rows.gd")

static func all(k: String) -> Dictionary:
	if not Game.flags.has(k): Game.flags[k] = {}
	return Game.flags[k]

# ---------------------------------------------------------------- trees
static func kinds(o: WorldObject) -> Dictionary: return R.TIMBER if o.id == "tr_plot_timber" else R.FRUIT
static func plot(o: WorldObject) -> Dictionary:
	var p: Dictionary = all("tr_plots").get(str(int(o.data.k)), {})
	return p if p.is_empty() or kinds(o).has(p.s) else {}
static func row(o: WorldObject) -> Array: return kinds(o)[plot(o).s]

## empty, growing, grown (nobody has looked yet) or ready.
static func state(o: WorldObject) -> String:
	var p := plot(o)
	if p.is_empty(): return "empty"
	if Game.clock - float(p.at) < need(o): return "growing"
	return "ready" if p.get("ok", false) else "grown"
static func need(o: WorldObject) -> float: return float(row(o)[2]) * (0.8 if plot(o).get("fast", false) else 1.0)
static func fruit(o: WorldObject) -> int:
	var p := plot(o)
	return mini(R.FRUITS, int(p.get("n", 0)) + int((Game.clock - float(p.get("from", Game.clock))) / R.REGROW))

static func refresh(o: WorldObject) -> void:
	var st := state(o)
	var timber := o.id == "tr_plot_timber"
	var opts: Array = {"empty": ["Plant", "Look-at"], "growing": ["Look-at", "Dig-up"], "grown": ["Check-health"], "ready": ["Chop-down", "Look-at", "Dig-up"] if timber else ["Pick-fruit", "Look-at", "Dig-up"]}[st]
	if o.def.options != opts: o.def.options = opts
	match st:
		"empty": o.set_model("tr_plot")
		"growing": o.set_model("tr_sapling" if Game.clock - float(plot(o).at) < need(o) * 0.5 else "tr_young")
		"grown": o.set_model(row(o)[4])
		"ready": o.set_model(row(o)[4] if timber or fruit(o) > 0 else "tr_fruit_bare")

static func act(o: WorldObject, opt: String) -> void:
	var p := plot(o)
	var key := str(int(o.data.k))
	match opt:
		"Look-at":
			match state(o):
				"empty": Game.say("It's empty. It wants %s." % ("a timber seed" if o.id == "tr_plot_timber" else "a pip or a stone"))
				"growing": Game.say("The %s will be grown in about %d minutes." % [row(o)[0], ceili((need(o) - Game.clock + float(p.at)) / 60.0)])
				_: Game.say("A fine %s.%s" % [row(o)[0], "" if o.id == "tr_plot_timber" else " %d ripe." % fruit(o)])
		"Plant":
			var l: Array = kinds(o).keys().filter(func(s: String) -> bool: return Game.has(s))
			if l.is_empty(): Game.say("You need %s. They turn up in birdhouses and locked tins, and Martha sells them." % ("an acorn or another timber seed" if o.id == "tr_plot_timber" else "a pip or a stone")); return
			Game.hud.pick("Plant what?", l.map(func(s: String) -> String: return "%s (level %d)" % [DB.item_name(s), kinds(o)[s][1]]), func(i: int) -> void: plant(o, l[i]))
		"Check-health":
			p["ok"] = true
			p["n"] = R.FRUITS
			p["from"] = Game.clock
			p["left"] = randi_range(12, 18)
			Game.add_xp("farming", float(row(o)[3]))
			Game.say("You look the %s up and down. It's in very good health." % row(o)[0], Color("#7f0000"))
			Sfx.jingle("task_done")
			Game.note("grow", row(o)[0])
			refresh(o)
		"Pick-fruit":
			Game.player.face_target = o
			Game.player.start("bend", 2, func() -> bool:
				if fruit(o) <= 0: Game.say("That's all of them. More will come."); refresh(o); return false
				if not Game.can_hold(row(o)[5]): Game.no_room(); return false
				p["n"] = fruit(o) - 1
				p["from"] = Game.clock
				Game.add_item(row(o)[5])
				if Charms.worn("tr_amulet_harvest") and randf() < 0.2 and Charms.use("tr_amulet_harvest"): Game.give(row(o)[5])
				Game.add_xp("farming", float(row(o)[6]))
				Game.note("harvest", row(o)[5])
				Sfx.play("pickup", 0.6)
				refresh(o)
				return true)
		"Chop-down": _fell(o)
		"Dig-up":
			if not Game.has_tool("spade"): Game.say("You need a spade for that."); return
			Game.hud.choose("Dig it up?", ["No, leave it.", "Yes, clear the plot."], func(i: int) -> void:
				if i == 1: all("tr_plots").erase(key); Game.say("You dig it up. It had been doing well."); refresh(o))

static func plant(o: WorldObject, s: String) -> bool:
	var q: Array = kinds(o)[s]
	if state(o) != "empty" or not Actions.need("farming", q[1], "plant that"): return false
	if not Game.has_tool("spade"): Game.say("You need a spade to plant a tree."); return false
	if not Game.remove_item(s): return false
	var fast := Game.has("compost")
	if fast: Game.remove_item("compost"); Game.give("bucket")
	all("tr_plots")[str(int(o.data.k))] = {"s": s, "at": Game.clock, "fast": fast}
	Game.add_xp("farming", 20.0 + float(q[1]) * 2.0)
	Game.player.play("bend", 0.7)
	Sfx.play("rake", 0.5)
	Game.note("plant", s)
	Game.say("You plant it%s. It'll be grown in about %d minutes." % [" in compost" if fast else ". Compost would have hurried it", ceili(need(o) / 60.0)])
	refresh(o)
	return true

static func _fell(o: WorldObject) -> void:
	var q := row(o)
	var tr: Dictionary = DB.TREES[q[0]]
	if not Actions.need("woodcutting", tr.level, "chop this down"): return
	var axe := Game.best_tool("axe", "woodcutting")
	if axe < 0: Game.say("You need an axe for that."); return
	var p: Player = Game.player
	p.model.hold(DB.TOOLS[axe] + "_axe", "")
	p.face_target = o
	# It is your own tree, so it comes down more easily than a wild one.
	p.start("chop", 4, func() -> bool:
		if state(o) != "ready": return Actions._end_gather()
		if not Game.room_for(q[5]): Game.no_room("Your satchel won't take another log."); return Actions._end_gather()
		Sfx.play("chop", 0.8)
		if randf() > clampf((Game.cur("woodcutting") + axe * 8 + 45) / (70.0 * float(tr.hard)), 0.05, 0.95): return true
		Game.gather(q[5])
		Game.add_xp("woodcutting", float(q[6]))
		Game.note("chop", q[5])
		var pl := plot(o)
		pl["left"] = int(pl.get("left", 1)) - 1
		if pl.left > 0: return true
		all("tr_plots").erase(str(int(o.data.k)))
		refresh(o)
		Game.say("The %s comes down, exactly where you didn't expect. The plot is ready for another." % q[0])
		return Actions._end_gather())

# ---------------------------------------------------------------- birdhouses
## Birds rent them. They stay for a while, pay with whatever they have found, and leave a review. A house does for a good few families.
## What is kept about each perch: [the house, when somebody moved in, how many families it has had].
const LETS := 5
const GUESTS := ["A family of wrens, all nine of them", "Two sparrows who aren't speaking", "A robin, travelling alone", "A blackbird with a great deal of luggage", "Mr. and Mrs. Finch, and Mrs. Finch's mother", "A starling who says he's an actor", "A dunnock, on business", "Some long-tailed tits, who wouldn't say how many", "A nuthatch, for the quiet", "A very small owl, who'd got lost"]
const REVIEWS := [["Damp. A cat looked at us.", "We've had better nights in a gutter.", "There's a nail sticking up. We counted it. Every night."],
	["The hole was in the front. We'd have liked it at the side.", "It rained. We were told it would be drier.", "It smells of somebody else's children."],
	["It's a box with a hole in it. It was what it said.", "Clean enough. The view's mostly hedge.", "The worms are a long way down."],
	["Very snug. We'd have stayed, but there was the winter.", "A good firm floor, and nobody asked us to sing.", "The children cried when we left. They cried when we came."],
	["We've told everybody. We're sorry.", "The finest box I've ever stood in.", "There was a DRAUGHT EXCLUDER. In a birdhouse!"]]

static func perch(o: WorldObject) -> Array: return all("tr_perches").get(str(int(o.data.k)), [])
static func nested(o: WorldObject) -> bool: return not perch(o).is_empty() and Game.clock - float(perch(o)[1]) >= R.NESTING
static func lets(o: WorldObject) -> int: return int(perch(o)[2]) if perch(o).size() > 2 else 0
static func refresh_perch(o: WorldObject) -> void:
	var opts: Array = ["Hang-birdhouse", "Look-at"] if perch(o).is_empty() else (["Collect-the-rent", "Look-at"] if nested(o) else ["Look-at", "Take-down"])
	if o.def.options != opts: o.def.options = opts
	o.set_model("tr_perch" if perch(o).is_empty() else ("tr_perch_full" if nested(o) else "tr_perch_house"))

## From 1 to 5. Somebody who knows what birds like does better at it, and so does somebody who has hung it with room to spare.
static func stars(house: String) -> int: return clampi(roundi(2.6 + (Game.lvl("hunter") - int(R.HOUSES[house][0])) * 0.03 + Knacks.percent("hunter") * 0.05 + randf_range(-1.4, 1.4)), 1, 5)

static func act_perch(o: WorldObject, opt: String) -> void:
	var key := str(int(o.data.k))
	var b := perch(o)
	match opt:
		"Look-at": Game.say("There's a hook with nothing on it." if b.is_empty() else ("There's a note on the door." if nested(o) else "A %s, with somebody in it. They'll be here for about %d more minutes. It has room for %s after them." % [Count.thing(b[0]), ceili((R.NESTING - Game.clock + float(b[1])) / 60.0), Count.many(maxi(0, LETS - 1 - lets(o)), "more family")]))
		"Hang-birdhouse":
			var l: Array = R.HOUSES.keys().filter(func(h: String) -> bool: return Game.has(h) and Game.lvl("hunter") >= int(R.HOUSES[h][0]))
			if l.is_empty(): Game.say("You need a birdhouse that your Coaxing level is good enough for. Logs, nails, a hammer and a knife."); return
			hang(o, l[-1])
		"Take-down":
			all("tr_perches").erase(key)
			if b.size() < 3 or int(b[2]) == 0: Game.give(b[0])
			else: Game.say("It comes to bits in your hands. It's had a lot of families in it.")
			refresh_perch(o)
		"Collect-the-rent":
			var h: Array = R.HOUSES[b[0]]
			var n := stars(b[0])
			Game.add_xp("hunter", float(h[1]) * (0.7 + 0.1 * n))
			Game.say("%s. %s \"%s\"" % [GUESTS.pick_random(), ["One star.", "Two stars.", "Three stars.", "Four stars.", "Five stars!"][n - 1], REVIEWS[n - 1].pick_random()], Color("#5a3a7a"))
			Game.give("feather", 8 + 5 * n + int(h[0]) / 2)
			Game.give("coins", (4 + int(h[0])) * n)
			if randf() < 0.15 * n: Game.give((h[2] as Array).pick_random()); Game.say("They've left a seed on the mat.", Color("#7f0000"))
			if n >= 4 and randf() < 0.4: Game.give("raw_bird"); Game.say("And an egg. It's speckled. It isn't one of theirs, they say.")
			Sfx.play("pickup")
			Game.note("birdhouse", b[0])
			if n == 5: Game.note("five_stars", b[0])
			var had := lets(o) + 1
			if had >= LETS:
				all("tr_perches").erase(key)
				refresh_perch(o)
				Game.say("That was the fifth family. The house has had enough, and comes down.")
				var l: Array = R.HOUSES.keys().filter(func(q: String) -> bool: return Game.has(q) and Game.lvl("hunter") >= int(R.HOUSES[q][0]))
				if not l.is_empty(): hang(o, l[-1])
			else:
				all("tr_perches")[key] = [b[0], Game.clock, had]
				refresh_perch(o)

static func hang(o: WorldObject, h: String) -> bool:
	if not perch(o).is_empty() or not Actions.need("hunter", R.HOUSES[h][0], "hang that where a bird would trust it") or not Game.remove_item(h): return false
	all("tr_perches")[str(int(o.data.k))] = [h, Game.clock, 0]
	Game.player.play("use", 0.6)
	Game.say("You hang up the %s. Somebody has moved in before you've let go of it." % Count.thing(h))
	refresh_perch(o)
	return true

# ---------------------------------------------------------------- shrines
static func tended(k: int) -> bool: return Game.clock - float(all("tr_shrines").get(str(k), -99999.0)) < R.TENDED
static func refresh_shrine(o: WorldObject) -> void: o.set_model("tr_shrine_lit" if tended(int(o.data.k)) else "tr_shrine")

static func tend(o: WorldObject) -> bool:
	var k := int(o.data.k)
	if tended(k): Game.say("It's been looked after. Come back in %d minutes." % ceili((R.TENDED - Game.clock + float(all("tr_shrines")[str(k)])) / 60.0)); return false
	var with := ""
	for i: String in R.OFFERINGS: if with == "" and Game.has(i): with = i
	if with == "": Game.say("You need something to leave: a candle, honey, incense or fruit."); return false
	Game.remove_item(with)
	all("tr_shrines")[str(k)] = Game.clock
	var p: Player = Game.player
	p.face_target = o
	p.busy = 2
	p.play("pray", 1.2)
	Sfx.play("prayer")
	Game.add_xp("prayer", (35.0 + Game.lvl("prayer") * 5.0) * float(R.OFFERINGS[with]))
	Game.restore_prayer(5)
	Game.say("You sweep it, and leave the %s. The road feels shorter." % Count.thing(with))
	Game.note("shrine", str(k))
	refresh_shrine(o)
	if range(R.SHRINES.size()).all(tended):
		Game.flags["tr_calm"] = Game.clock + 1200.0
		Game.add_xp("prayer", 200.0 + Game.lvl("prayer") * 25.0)
		Game.say("All eight are lit at once. Your vows will last a third longer for the next twenty minutes.", Color("#7f0000"))
		Sfx.jingle("task_done")
		Game.note("shrines")
	return true
