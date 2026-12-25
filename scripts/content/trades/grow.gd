extends RefCounted
## Things that take their time: trees that you plant, birdhouses, and shrines that want looking after.
const R := preload("res://scripts/content/trades/rows.gd")

static func all(k: String) -> Dictionary:
	if not Game.flags.has(k): Game.flags[k] = {}
	return Game.flags[k]

# ---------------------------------------------------------------- trees
## A tree is not planted and left: it's raised. It has a name, and while it's growing it wants something three times over. Nothing bad happens if nobody comes.
## Whoever does come gets a tree that grows up sooner and has more on it, and everything they brought stays there for people to see.
## What is kept about each plot: {s: the seed, at: when, fast: compost, name, met: [the wants that have been seen to], ok, n, from, left, cared}.
const AT := [0.15, 0.42, 0.70]     # how far along it is when it wants something
const SOONER := 0.09               # of the time, off for each
const AGAIN := 540.0               # seconds before a grown fruit tree wants something again
const NAMES := ["Desmond", "Philippa", "Keith", "Ursula", "Norman", "Beryl", "Clive", "Maureen", "Trevor", "Hortense", "Nigel", "Doreen", "Basil", "Gwen", "Humphrey", "Audrey", "Rupert", "Mavis", "Lionel", "Prudence", "Roger", "Enid", "Malcolm", "Olive",
	"Barnaby", "Cynthia", "Derek", "Edna", "Percival", "Marjorie", "Stanley", "Dilys", "Cuthbert", "Agatha", "Reginald", "Tabitha", "Sheila", "Bernard", "Phyllis", "Angus"]
const LINE := ["", " the Second", " the Third", " the Fourth", " the Fifth", " the Sixth", " the Seventh", " the Eighth", " the Ninth", " the Umpteenth"]
## want: [what is clicked, how it looks, what it takes, what happens, what it leaves behind]. "log" is any log.
const WANTS := {
	"leans": ["Prop-up", "%s is leaning. Anybody can see that. It wants something to lean on, and a log would do.", "log", "You wedge a log under its elbow. %s stands up straighter, and pretends it always did.", "prop"],
	"dry": ["Give-a-drink", "%s has gone soft at the edges. A bucket of water would see to it.", "bucket_water", "You pour it in slowly. You can hear %s drinking. It's got no manners at all.", "can"],
	"cold": ["Wrap-up", "%s is shivering, and there isn't any wind. It could do with a ball of wool.", "ball_of_wool", "It isn't a very good scarf. %s wouldn't take it off for anything.", "scarf"],
	"lonely": ["Keep-company", "%s has been looking at the road all day. It'd like somebody to sit with it.", "", "Neither of you says much. When you get up, %s is a bit taller.", "stool"],
	"eaten": ["Pick-off-caterpillars", "Something's been at %s. It's still there. There are eleven of them.", "", "You take them off, one by one, and put them in your pocket. %s has stopped wincing.", "sign"]}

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
static func met(o: WorldObject) -> Array: return plot(o).get("met", [])
static func need(o: WorldObject) -> float: return float(row(o)[2]) * (0.8 if plot(o).get("fast", false) else 1.0) * (1.0 - SOONER * mini(AT.size(), met(o).size()))
static func full(o: WorldObject) -> int: return R.FRUITS + mini(AT.size(), met(o).size())
static func fruit(o: WorldObject) -> int:
	var p := plot(o)
	return mini(full(o), int(p.get("n", 0)) + int((Game.clock - float(p.get("from", Game.clock))) / R.REGROW))

## Who it is. A tree from an older save gets a name the first time that anybody asks.
static func called(o: WorldObject) -> String:
	var p := plot(o)
	if p.is_empty(): return ""
	if not p.has("name"): p["name"] = _christen(o, p.s)
	return p.name
## A new name, or the old one again with a number, if this is the same kind of tree as the one that stood here before.
static func _christen(o: WorldObject, s: String) -> String:
	var lines := all("tr_lines")
	var k := str(int(o.data.k))
	var was: Array = lines.get(k, [])
	if was.size() == 3 and was[0] == s: lines[k] = [s, was[1], int(was[2]) + 1]
	else:
		var used: Array = lines.values().map(func(l: Array) -> String: return l[1])
		lines[k] = [s, NAMES.filter(func(n: String) -> bool: return not n in used).pick_random(), 0]
	return lines[k][1] + LINE[mini(int(lines[k][2]), LINE.size() - 1)]

## What it wants now, or "". They come in a different order for every tree, and never the same one twice while it grows.
static func want(o: WorldObject) -> String:
	var p := plot(o)
	var had := met(o).size()
	match state(o):
		"growing":
			var along := (Game.clock - float(p.at)) / need(o)
			if had >= AT.filter(func(a: float) -> bool: return along >= a).size(): return ""
		"ready":
			if o.id != "tr_plot_fruit" or Game.clock - float(p.get("cared", p.get("from", Game.clock))) < AGAIN: return ""
		_: return ""
	var l: Array = WANTS.keys()
	var from := absi(hash(called(o) + str(int(p.at))))
	return l[(from + had * (1 + from % 4)) % l.size()]

static func care(o: WorldObject) -> void:
	var w := want(o)
	if w == "": return
	var p := plot(o)
	var q: Array = WANTS[w]
	var with: String = q[2]
	if with == "log":
		with = ""
		for l: String in DB.LOGS: if with == "" and Game.has(l): with = l
		if with == "": Game.say("You need a log. Any log."); return
	elif with != "" and not Game.has(with): Game.say("You need %s." % Count.items(with, 1)); return
	var me: Player = Game.player
	me.face_target = o
	var finish := func() -> void:
		if want(o) != w: return
		if with != "":
			if not Game.remove_item(with): return
			if with == "bucket_water": Game.give("bucket")
		if w == "eaten": Game.give("fishing_bait", 11)
		var growing := state(o) == "growing"
		if not p.has("met"): p["met"] = []
		p.met.append(w)
		Game.add_xp("farming", float(row(o)[3]) * 0.10 if growing else float(row(o)[6]) * 8.0)
		Game.say(q[3] % called(o), Color("#2f6a2a"))
		Game.note("care", w)
		Sfx.play({"leans": "chop", "dry": "splash", "cold": "craft", "lonely": "pickup", "eaten": "pickup"}[w], 0.7)
		if not growing: p["n"] = full(o); p["from"] = Game.clock; p["cared"] = Game.clock; Game.say("Everything on it is ripe at once.", Color("#2f6a2a"))
		refresh(o)
	if w == "lonely": me.start("sit", 12, func() -> bool: finish.call(); return false)
	else: me.play("use" if w != "eaten" else "bend", 0.8); me.busy = 2; finish.call()

## How thick each kind is, half way up to where it branches.
const GIRTH := {"tr_sapling": 0.06, "tr_young": 0.12, "tree_oak": 0.32, "tree_willow": 0.29, "tree_maple": 0.24, "tree_yew": 0.43, "tree_elder": 0.22, "la_kingswood": 0.30}

## Puts everything that people have brought round the trunk, and what it wants over the top.
static func dress(o: WorldObject) -> void:
	if DisplayServer.get_name() == "headless": return
	var m: Array = met(o) if state(o) != "empty" else []
	var w := want(o)
	var now := "%s %s %s" % [o.model_id, m, w]
	var old := o.get_node_or_null("care")
	if old != null and old.get_meta("now") == now: return
	if old != null: old.name = "gone"; old.queue_free()
	var n := Node3D.new()
	n.name = "care"
	n.set_meta("now", now)
	o.add_child(n)
	var g: float = GIRTH.get(o.model_id, 0.18)
	var put := func(id: String, at: Vector3, turn := 0.0) -> MeshInstance3D:
		var i := MeshInstance3D.new()
		i.mesh = Models.prop(id)
		i.position = at
		i.rotation.y = turn
		n.add_child(i)
		return i
	for x: String in m:
		match WANTS[x][4]:
			"prop": put.call("tr_care_prop", Vector3(g + 0.02, 0, 0))
			"can": put.call("tr_care_can", Vector3(-0.42 - g * 0.6, 0, 0.42), 2.6)
			"scarf":
				put.call("tr_care_scarf", Vector3.ZERO).scale = Vector3((g + 0.05) * 2.0, 1, (g + 0.05) * 2.0)
				put.call("tr_care_ends", Vector3(0.02, 0.62, g + 0.06))
			"stool": put.call("tr_care_stool", Vector3(0.40 + g * 0.6, 0, 0.55), -0.4)
			"sign": put.call("tr_care_sign", Vector3(-0.42 - g * 0.6, 0, -0.35), 0.35)
	if w == "": return
	var high: float = o.mi.mesh.get_aabb().end.y if o.mi != null and o.mi.mesh != null else 1.6
	var b: MeshInstance3D = put.call("tr_want", Vector3(0, high + 0.12, 0))
	var t := b.create_tween().set_loops()
	t.tween_property(b, "position:y", high + 0.26, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(b, "position:y", high + 0.12, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

static func refresh(o: WorldObject) -> void:
	var st := state(o)
	var timber := o.id == "tr_plot_timber"
	var w := want(o)
	var opts: Array = {"empty": ["Plant", "Look-at"], "growing": ["Look-at", "Dig-up"], "grown": ["Shake-hands"], "ready": ["Chop-down", "Look-at", "Dig-up"] if timber else ["Pick-fruit", "Look-at", "Dig-up"]}[st]
	if w != "" and fruit(o) == 0 or st == "growing" and w != "": opts = [WANTS[w][0]] + opts
	elif w != "": opts = [opts[0], WANTS[w][0]] + opts.slice(1)
	if o.def.options != opts: o.def.options = opts
	o.def.name = ("Timber plot" if timber else "Fruit plot") if st == "empty" else "%s, %s" % [called(o), Count.many(1, String(row(o)[0]))]
	match st:
		"empty": o.set_model("tr_plot")
		"growing": o.set_model("tr_sapling" if Game.clock - float(plot(o).at) < need(o) * 0.5 else "tr_young")
		"grown": o.set_model(row(o)[4])
		"ready": o.set_model(row(o)[4] if timber or fruit(o) > 0 else "tr_fruit_bare")
	dress(o)

static func act(o: WorldObject, opt: String) -> void:
	var p := plot(o)
	var key := str(int(o.data.k))
	match opt:
		"Look-at":
			var w := want(o)
			if w != "": Game.say(WANTS[w][1] % called(o))
			match state(o):
				"empty": Game.say("It's empty. It wants %s." % ("a timber seed" if o.id == "tr_plot_timber" else "a pip or a stone"))
				"growing": if w == "": Game.say("This is %s. It'll be grown in about %d minutes.%s" % [called(o), ceili((need(o) - Game.clock + float(p.at)) / 60.0), "" if met(o).is_empty() else " It's glad you came."])
				_: if w == "": Game.say("%s, all grown up. A fine %s.%s" % [called(o), row(o)[0], "" if o.id == "tr_plot_timber" else " %d ripe." % fruit(o)])
		"Plant":
			var l: Array = kinds(o).keys().filter(func(s: String) -> bool: return Game.has(s))
			if l.is_empty(): Game.say("You need %s. They turn up in birdhouses and locked tins, and Martha sells them." % ("an acorn or another timber seed" if o.id == "tr_plot_timber" else "a pip or a stone")); return
			Game.hud.pick("Plant what?", l.map(func(s: String) -> String: return "%s (level %d)" % [DB.item_name(s), kinds(o)[s][1]]), func(i: int) -> void: plant(o, l[i]))
		"Shake-hands":
			var cared := met(o).size()
			p["ok"] = true
			p["n"] = full(o)
			p["from"] = Game.clock
			p["cared"] = Game.clock
			p["left"] = randi_range(12, 18) + cared * 2
			Game.add_xp("farming", float(row(o)[3]))
			Game.say("You shake hands with %s. %s" % [called(o), ["It's grown up, and it knows it.", "It's grown up, and it remembers you.", "It's grown up well. It had somebody to look up to.", "It's had company all its life, and it shows."][mini(cared, 3)]], Color("#7f0000"))
			Sfx.jingle("task_done")
			Game.note("grow", row(o)[0])
			if cared >= AT.size(): Game.note("raise", row(o)[0])
			refresh(o)
		"Pick-fruit":
			Game.player.face_target = o
			Game.player.start("bend", 2, func() -> bool:
				if fruit(o) <= 0: Game.say("That's all of them. %s is making more." % called(o)); refresh(o); return false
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
			Game.hud.choose("Dig up %s?" % called(o), ["No, leave it be.", "Yes, clear the plot."], func(i: int) -> void:
				if i == 1: Game.say("You dig up %s. It had been doing well." % called(o)); all("tr_plots").erase(key); refresh(o))
		_: care(o)

static func plant(o: WorldObject, s: String) -> bool:
	var q: Array = kinds(o)[s]
	if state(o) != "empty" or not Actions.need("farming", q[1], "plant that"): return false
	if not Game.has_tool("spade"): Game.say("You need a spade to plant a tree."); return false
	if not Game.remove_item(s): return false
	var fast := Game.has("compost")
	if fast: Game.remove_item("compost"); Game.give("bucket")
	all("tr_plots")[str(int(o.data.k))] = {"s": s, "at": Game.clock, "fast": fast, "met": []}
	Game.add_xp("farming", 20.0 + float(q[1]) * 2.0)
	Game.player.play("bend", 0.7)
	Sfx.play("rake", 0.5)
	Game.note("plant", s)
	var new := called(o)
	Game.say("You plant it%s. It'll be grown in about %d minutes, or sooner if you look in on it." % [" in compost" if fast else ". Compost would have hurried it", ceili(need(o) / 60.0)])
	Game.say("It looks like %s." % (("a " if not new.left(1) in "AEIOU" else "an ") + new if not " the " in new else new), Color("#7f0000"))
	refresh(o)
	return true

static func _fell(o: WorldObject) -> void:
	var q := row(o)
	var tr: Dictionary = DB.TREES[q[0]]
	var pl := plot(o)
	# It is your own tree, so it comes down more easily than a wild one.
	Toil.begin(o, {"act": "chop", "skill": "woodcutting", "tool": "axe", "level": int(tr.level), "hard": float(tr.hard), "xp": float(q[6]), "item": q[5], "n": maxi(1, int(pl.get("left", 1))), "back": 0, "easy": 20, "name": String(q[0]), "done": func() -> void:
		Toil.topple(o, "chop")
		# Somebody who was there while it grew up nearly always finds a seed.
		var again: bool = randf() < [0.10, 0.40, 0.70, 1.0][mini(met(o).size(), 3)]
		var who := called(o)
		if again: Game.give(pl.s)
		all("tr_plots").erase(str(int(o.data.k)))
		refresh(o)
		Game.say("%s comes down exactly where you didn't expect.%s" % [who, " There's a seed in the hole it's left. You know what to call it." if again else " The plot is ready for another."])})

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
