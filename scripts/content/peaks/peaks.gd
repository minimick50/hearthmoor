extends Pack
## The Roof: mountains, a town, a monastery, a mine and an attic. Four quests that tell one story about a lodger who never got his deposit back,
## the Long Slide, the beacon round, the ash altar, and the Lodger himself.
const Map := preload("map.gd")
const Rows := preload("rows.gd")
const Slide := preload("slide.gd")
const Lodger := preload("lodger.gd")
const Sights := preload("sights.gd")

func _init() -> void: id = "peaks"
func tables() -> Dictionary: return Rows.tables(self)
func build(m: MapData) -> void: Map.build(m)
func build_late(m: MapData) -> void: Map.build_late(m)
static func at(x: int, z: int) -> Vector2i: return Map.AT + Vector2i(x, z)
static func flag(k: String) -> int: return int(Game.flags.get(k, 0))

## Places behind the Sweeps' gate, the rockfall and the door in the ice. The rest can be walked to from the packet boat.
func arrivals() -> Array[Vector2i]:
	var out: Array[Vector2i] = [at(34, 126), at(44, 43)]
	for z in Game.world.map.zones:
		if z.name == "The Crawlspace": out.append(z.rect.position + Vector2i(30, 6))
		if z.name == "The Top Room": out.append(z.rect.position + Vector2i(13, 19))
	return out
func gifts() -> Array: return ["tenancy_agreement", "summer_lit", "slide_token", "sliders_hat", "blessed_ash"]

func recipes() -> void:
	var cook := {"ticks": 4, "event": "cook", "verb": "cook", "anim": "use", "sfx": "cook"}
	DB.recipe("cooking", 45, 145.0, {"raw_hare": 1, "potato": 1, "onion": 1, "bucket_water": 1}, "mountain_stew", 1, "cook", [], cook.merged({"burn": 76, "returns": ["bucket"]}))
	DB.recipe("cooking", 53, 158.0, {"raw_hare": 1, "flour": 1, "onion": 1}, "roof_pasty", 1, "range", [], cook.merged({"burn": 84, "verb": "bake", "returns": ["pot"]}, true))
	DB.recipe("cooking", 60, 172.0, {"goat_cheese": 2, "bread": 1}, "cheese_pot", 1, "cook", [], cook.merged({"burn": 90, "verb": "melt"}, true))
	DB.recipe("cooking", 64, 178.0, {"raw_snowfin": 1}, "snowfin", 1, "cook", [], cook.merged({"burn": 94}))
	DB.recipe("smithing", 66, 55.0, {"hoarstone": 1, "coal": 4}, "hoarsteel_bar", 1, "furnace", [], {"ticks": 5, "event": "smelt", "verb": "smelt", "anim": "use", "sfx": "fire", "quest": "peaks_attic"})
	for r: Array in [["sword", 70, 1], ["boots", 71, 2], ["helm", 72, 2], ["battleaxe", 74, 3], ["shield", 76, 3], ["platelegs", 78, 3], ["platebody", 82, 5]]:
		DB.recipe("smithing", r[1], 72.0 * r[2], {"hoarsteel_bar": r[2]}, "hoarsteel_" + r[0], 1, "anvil", ["hammer"], {"ticks": 5, "event": "smith", "verb": "smith", "anim": "smith", "sfx": "smith"})
	DB.recipe("smithing", 66, 120.0, {"hoarsteel_bar": 3, "blessed_ash": 10}, "summer_lantern", 1, "anvil", ["hammer"], {"ticks": 5, "event": "smith", "verb": "smith", "anim": "smith", "sfx": "smith", "quest": "peaks_attic"})
	DB.recipe("construction", 1, 0.0, {"larch_logs": 1, "coins": 95}, "larch_plank", 1, "sawmill", [], {"ticks": 2, "event": "saw", "verb": "saw", "anim": "use", "sfx": "saw"})
	DB.recipe("construction", 52, 520.0, {"larch_plank": 5, "nails": 20, "rope": 1}, "larch_sledge", 1, "", ["hammer", "saw"], {"ticks": 5, "verb": "build", "anim": "smith", "sfx": "saw"})
	DB.recipe("construction", 68, 620.0, {"larch_sledge": 1, "hoarsteel_bar": 2, "larch_plank": 2}, "racing_sledge", 1, "", ["hammer", "saw"], {"ticks": 5, "verb": "build", "anim": "smith", "sfx": "smith"})
	for r: Array in [["mitts", 58, 1], ["coif", 59, 1], ["chaps", 61, 2], ["coat", 63, 3]]: DB.recipe("crafting", r[1], 66.0 * r[2], {"ibex_pelt": r[2], "thread": 1}, "ibex_" + r[0], 1, "", ["needle"], {"verb": "sew", "event": "craft"})
	DB.recipe("crafting", 57, 190.0, {"snowbear_pelt": 2, "thread": 1}, "bearskin_cloak", 1, "", ["needle"], {"verb": "sew", "event": "craft"})
	DB.recipe("fletching", 63, 145.0, {"goat_horn": 2, "larch_logs": 1, "bowstring": 1}, "horn_bow", 1, "", ["knife"], {"verb": "bend", "event": "fletch"})
	DB.recipe("firemaking", 58, 95.0, {"blessed_ash": 2, "silverthyme": 1}, "ash_incense", 1, "", [], {"verb": "roll", "quest": "peaks_attic"})

# ---------------------------------------------------------------- keeping warm
const WARM_FOOD := ["hot_cocoa", "mountain_stew", "cheese_pot", "roof_pasty"]
const WARM_WEAR := ["woolly_hat", "woolly_mitts", "woolly_scarf", "sliders_hat", "bearskin_cloak", "lynx_cloak", "ibex_coat", "lodger_nightcap"]
const WARM_FOR := 480.0

## Warm people get their breath back sooner on the Roof, and the Lodger's cold bites them less.
static func warm() -> bool:
	if float(Game.flags.get("roof_warm", 0.0)) > Game.clock: return true
	var n := 0
	for s: String in Game.equip: if Game.equip[s].id in WARM_WEAR: n += 1
	return n >= 2

# ---------------------------------------------------------------- things that happen
static var _on_roof := false
static var _last := Vector2i.ZERO
static var _lit: Dictionary = {}

func started() -> void:
	Lodger.reset()
	Sights.reset()
	_lit.clear()
	_last = Vector2i.ZERO
	_set_beacons()
	_dress()

func tick() -> void:
	Lodger.tick()
	Sights.tick()
	_skate()
	_beacons()
	var smoke := flag("roof_incense")
	if smoke > 0:
		Game.flags["roof_incense"] = smoke - 1
		if smoke % 4 == 0: Game.restore_prayer(1.0)
		if smoke == 1: Game.say("The incense goes out. The calm lingers for a bit, looking for the door.")
	if _on_roof and warm(): Game.energy = minf(100.0, Game.energy + 0.18)

func entered(area: String) -> void:
	_on_roof = area in ["The Roof", "The Underfelt", "Downpipe", "Eaveswick", "The Slates", "The Chimney", "The Crawlspace", "The Cold Attic", "The Top Room"]
	_dress()
	if area == "The Top Room" and Quest.at("peaks_deposit", 4): Lodger.sit()

func noted(kind: String, what: String, _n: int) -> void:
	match kind:
		"eat":
			if what in WARM_FOOD: Game.flags["roof_warm"] = Game.clock + WARM_FOR; Game.say("You are warm all the way down to your feet.")
		"mine":
			if what == "hoarstone" and Goals.claimed("roof", "medium") and randf() < 1.0 / 6.0 and Game.can_hold("hoarstone"): Game.add_item("hoarstone"); Game.say("It splits in two, neatly, as if it had been waiting to.")
		"smith": if what == "summer_lantern" and Quest.at("peaks_deposit", 1): Quest.to("peaks_deposit", 2)
		"quest": _dress()

func killed(n: Npc) -> void:
	if not Lodger.killed(n): return
	if Quest.at("peaks_deposit", 3):
		Quest.to("peaks_deposit", 4)
		Game.say("\"Enough,\" says the Lodger. He sits down on his bed, and the whole mountain creaks.", Color("#7f0000"))
		Game.world.later(6, func() -> void: if Lodger.inside() and Quest.at("peaks_deposit", 4): Lodger.sit())
	else: Game.say("\"Very good,\" says the Lodger, from the floor. \"Same time next week?\"", Color("#7f0000"))

## The fire in the Chimney shows how the story stands.
func _dress() -> void:
	for o in Game.world.objects: if o.id == "long_fire": o.set_model("long_embers" if Quest.stage("peaks_deposit") in [3, 4, 5] else "long_fire")

# ---------------------------------------------------------------- things to click
func act(o: WorldObject, opt: String) -> bool:
	match o.id:
		"roof_lift": _lift(o)
		"roof_beacon": _beacon(o)
		"smoke_book": _story(_book)
		"sweeps_gate": _story(_gate)
		"long_fire": _fire()
		"ash_altar": _offer()
		"sweep_book": _story(_day_book)
		"rockfall": _clear(o)
		"rent_book": _story(_rents)
		"roof_strongbox": _dials()
		"attic_door": _story(_door)
		"attic_sign": Game.say("\"FLOOR POLISHED DAILY. You will go in a straight line until something stops you. This is also my view of life. - W.\"", Color("#5a3a1a"))
		"room_out":
			if Lodger.fighting(): Game.say("The door closes behind you. It is the only thing up here with any manners.")
			Actions.travel(o, opt)
		"room_stove": Game.say("It is cold. There is a label: ENGINEER CALLED. The date is 212 years ago." if Lodger._stove != int(o.data.n) else "It is lit! Stay close to it.")
		"slide_start":
			if opt == "Best-times": Slide.times()
			else: Slide.ask()
		"ice_hole": Actions.fish(o, opt)
		"patch":
			if o.data.pid == "roof_frame" and not Quest.done("peaks_smoke"): Game.say("Sister Ashpan's herbs. She has labelled them NOT PARSLEY."); return true
			return false
		_: return false
	return true

func npc_act(n: Npc, opt: String) -> bool:
	if n.id == "perrin" and opt == "Swap-tokens": Slide.swap(); return true
	return false

func item_options(item: String) -> Array:
	match item:
		"tenancy_agreement": return ["Read"]
		"ash_incense": return ["Burn"]
		"tea_tray": return ["Admire"]
	return []

func item_act(item: String, _slot: int, opt: String) -> bool:
	match item:
		"tenancy_agreement":
			if opt != "Read": return false
			_story(_agreement)
		"tea_tray":
			if opt != "Admire": return false
			Game.say("There is a picture of a nicer mountain on it.")
		"ash_incense":
			if opt != "Burn": return false
			if not Actions.need("prayer", 50, "keep your mind still for that long"): return true
			if not Game.has_tool("tinderbox"): Game.say("You need a tinderbox."); return true
			if flag("roof_incense") > 0: Game.say("One at a time. Any more and you would start to hum."); return true
			Game.remove_item(item)
			Game.flags["roof_incense"] = 120
			Game.note("light", item)
			Sfx.play("prayer")
			Game.say("You light the sticks. Smoke follows you about like a polite dog, and your prayers come back a little at a time.")
		_: return false
	return true

func use_on(e: Entity, item: String, _slot: int) -> bool:
	if not e is WorldObject: return false
	match (e as WorldObject).id:
		"long_fire":
			if item == "summer_lantern" or DB.LOGS.has(item): _fire(); return true
		"ash_altar":
			if DB.BONES.has(item) or DB.LOGS.has(item): _offer(item if DB.BONES.has(item) else ""); return true
		"roof_beacon":
			if DB.LOGS.has(item) or item == "tinderbox": _beacon(e); return true
	return false

## A short conversation with nobody in particular.
func _story(f: Callable) -> void:
	var t := Talk.new()
	Game.hud.begin_talk(t)
	await f.call(t)
	Game.hud.end_talk(t)

# ---------------------------------------------------------------- the lift
func _lift(o: WorldObject) -> void:
	var here: String = o.data.travel[1]
	if not Quest.done("peaks_lift") and not Quest.at("peaks_lift", 3):
		Game.say("The wheel does not turn. Hilda Winch, down in Downpipe, looks after it." if here != "downpipe" else "It has stopped, about halfway through a creak. Hilda Winch might know why.")
		return
	if Quest.at("peaks_lift", 3):
		if here == "downpipe": _go(0, 1)
		else: _go(1, 0)
		return
	var to: Array = []
	for i in Map.LIFTS.size(): if Map.LIFTS[i][0] != here: to.append(i)
	var names: Array = to.map(func(i: int) -> String:
		var why := Travel.can_go(DB.TRAVEL.lift.stops[Map.LIFTS[i][0]])
		return Map.LIFTS[i][1] + (" (%s)" % why if why != "" else ""))
	Game.hud.pick("Where to? Hold on to the rail, and to your hat.", names + ["Nowhere."], func(k: int) -> void: if k < to.size(): _go(Map.LIFTS.find_custom(func(l: Array) -> bool: return l[0] == here), to[k]))

func _go(from: int, to: int) -> bool:
	var stop: Dictionary = DB.TRAVEL.lift.stops[Map.LIFTS[to][0]]
	var why := Travel.can_go(stop)
	if why != "" and not (Quest.at("peaks_lift", 3) and to < 2): Game.say("%s." % why); return false
	Sfx.play("saw", 0.6)
	Sights.ride(from, to, Vector2i(stop.at[0], stop.at[1]))
	Game.say("The lift lets go of the ground, and the ground gets smaller about it.")
	Game.note("travel", Map.LIFTS[to][0])
	return true

const LOADS := [1, 3, 9, 27]
## Each weight: 0 on the floor, 1 in the cage, 2 on the hook. The cage starts 14 stone heavier.
static func balance(where: Array) -> int:
	var n := 14
	for i in 4: n += LOADS[i] if where[i] == 1 else (-LOADS[i] if where[i] == 2 else 0)
	return n

func _weigh(t: Talk) -> void:
	var where: Array = []
	for w: int in LOADS:
		var i := await t.ask(["The %d stone weight: leave it on the floor." % w, "The %d stone weight: in the cage, with me." % w, "The %d stone weight: on the hook." % w, "Stop. I need to think."])
		if i == 3: return
		where.append(i)
	var n := balance(where)
	if n == 0:
		Quest.to("peaks_lift", 3)
		Sfx.play("smith", 0.6)
		await t.note("Hilda lets go of the brake. Nothing happens. It is the best nothing that you have ever seen.")
		await t.npc("Both sides the same! Up you go. Take the lift book to Dame Ottilie, in the Long Hall. She likes to know who's been up.")
		await t.npc("Funny thing. One ride a month to the top stop. Every month. And nobody's ever paid to come down.")
		return
	Sfx.play("hit", 0.6)
	if n > 0: await t.note("The cage drops like a dropped cage. It is %s too heavy, and so, for a moment, are you." % ("a little" if n < 6 else "a lot"))
	else: await t.note("The cage goes up very fast, and then stops very fast. It is %s too light." % ("a little" if n > -6 else "a lot"))
	Game.player.hurt(mini(2, Game.hp - 1))
	await t.npc("Not that, then. You're allowed to put weights on both sides, you know. People forget that.")

# ---------------------------------------------------------------- the beacons
const BURNS := 160
const FUEL := ["larch_logs", "yew_logs", "elder_logs", "bog_oak_logs"]
const SMOKE := ["black", "white", "yellow", "blue"]
const MEANS := {"black": "not", "white": "warm", "yellow": "come down", "blue": "soup"}

static func lit() -> int: return _lit.size()

func _set_beacons() -> void: for o in Game.world.objects: if o.id == "roof_beacon": o.set_model("beacon_lit" if _lit.has(int(o.data.n)) else "beacon_cold")

func _beacon(o: WorldObject) -> void:
	var n := int(o.data.n)
	if Quest.stage("peaks_smoke") < 4:
		if n > 0 or not Quest.started("peaks_smoke"): Game.say("It is a beacon, full of snow. The Sweeps say when it is lit, and they are not saying anything."); return
		if Quest.stage("peaks_smoke") > 1: Game.say("You have sent your message. They have sent one back, more or less."); return
		_signal()
		return
	if _lit.has(n): Game.say("This one is burning nicely. %d to go." % (Map.BEACONS.size() - _lit.size())); return
	if not Actions.need("firemaking", 50, "light a beacon that anybody will notice"): return
	if not Game.has_tool("tinderbox"): Game.say("You need a tinderbox."); return
	var log := ""
	for l: String in FUEL: if log == "" and Game.has(l) and Game.lvl("firemaking") >= int(DB.LOGS[l][0]): log = l
	if log == "" and Quest.at("peaks_smoke", 4) and Game.has("larch_logs"): log = "larch_logs"
	if log == "": Game.say("You need a larch log, or something better."); return
	Game.remove_item(log)
	var p: Player = Game.player
	p.model.play("craft", 1.0)
	p.busy = 3
	Sfx.play("fire")
	if _lit.is_empty(): Game.say("The first beacon catches. It will burn for %d seconds. Run!" % int(BURNS * DB.TICK), Color("#7f0000"))
	_lit[n] = Game.ticks + BURNS
	_set_beacons()
	Game.add_xp("firemaking", float(DB.LOGS[log][1]))
	Game.note("light", log)
	if _lit.size() < Map.BEACONS.size():
		if _lit.size() > 1: Game.say("%d lit, %d to go. The first goes out in %d seconds." % [_lit.size(), Map.BEACONS.size() - _lit.size(), _left()])
		return
	var pay := 700.0 + Game.lvl("firemaking") * 9.0
	Game.add_xp("firemaking", pay)
	Game.add_xp("agility", pay * 0.25)
	Game.give("coins", 650)
	Game.note("light", "beacon_round")
	Game.flags["beacon_rounds"] = flag("beacon_rounds") + 1
	Sfx.jingle("task_done")
	Game.say("All six! Fire answers fire, all the way up the mountain. Somebody in Eaveswick claps, in mittens. Rounds: %d." % flag("beacon_rounds"), Color("#7f0000"))
	for k: int in _lit: _lit[k] = Game.ticks + 20
	if Quest.at("peaks_smoke", 4):
		Quest.to("peaks_smoke", 5)
		Game.say("From up here you can see a small square light, high in the ice above the Chimney. There is no house there. Somebody closes a curtain.", Color("#7f0000"))

static func _left() -> int:
	var first := 1 << 30
	for k: int in _lit: first = mini(first, int(_lit[k]))
	return int((first - Game.ticks) * DB.TICK)

func _beacons() -> void:
	if _lit.is_empty(): return
	var left := _left()
	if left > 0:
		if left == 30 and _lit.size() < Map.BEACONS.size() and int((_left_ticks() + 1) * DB.TICK) != 30: Game.say("The first beacon is burning low.")
		return
	var all := _lit.size() == Map.BEACONS.size()
	_lit.clear()
	_set_beacons()
	if not all: Game.say("Far off, the first beacon goes out, and the others lose heart. You will have to start again.", Color("#7f0000"))
static func _left_ticks() -> int:
	var first := 1 << 30
	for k: int in _lit: first = mini(first, int(_lit[k]))
	return first - Game.ticks

func _signal(sent: Array = []) -> void:
	if sent.is_empty():
		if not Game.has_tool("tinderbox"): Game.say("You need a tinderbox."); return
		if not Game.has("larch_logs", 3): Game.say("A signal takes 3 larch logs. Larches are the golden ones, in the woods below the town."); return
	Game.hud.choose("Puffs so far: %s" % (", then ".join(sent) if not sent.is_empty() else "none"), ["A black puff.", "A white puff.", "A yellow puff.", "A blue puff.", "That is the message." if not sent.is_empty() else "Leave it."], func(i: int) -> void:
		if i < 4:
			Sfx.play("fire", 0.4)
			if sent.size() == 3: _sent(sent + [SMOKE[i]])
			else: _signal(sent + [SMOKE[i]])
		elif not sent.is_empty(): _sent(sent))

func _sent(sent: Array) -> void:
	if not Game.remove_item("larch_logs", 3): return
	Game.add_xp("firemaking", 170.0)
	Game.world.burst(Game.player.position + Vector3(0, 2.5, 0), Color("#d8d8d8"), 20)
	var read := sent.duplicate()
	read.reverse()
	var words: Array = read.map(func(c: String) -> String: return MEANS[c])
	if read == ["black", "white", "yellow"]:
		Quest.to("peaks_smoke", 2)
		Game.say("\"Not warm. Come down.\" You wait. High up, the Chimney answers: one long grey puff. Grey is not in the book.", Color("#7f0000"))
		return
	Game.say("The Sweeps read it from the bottom: \"%s.\" %s" % [" ".join(words).capitalize().replace("_", " "), "An hour later a monk arrives with soup. It is good soup. It does not help." if "blue" in sent else "Nothing happens, in a puzzled sort of way."])

func _book(t: Talk) -> void:
	await t.note("THE BOOK OF SMOKES. Black: \"not\". White: \"warm\". Yellow: \"come down\".")
	await t.note("Blue: \"soup\". Under it, in another hand: \"Blue means URGENT.\" Under that: \"It means SOUP.\"")
	await t.note("On the last page: \"The first puff goes highest. We read from the bottom up, as you would climb a chimney.\"")

# ---------------------------------------------------------------- the Chimney
func _gate(t: Talk) -> void:
	if Quest.stage("peaks_smoke") < 2: await t.note("You knock. There is a hatch. It opens, looks at you, and closes."); return
	await t.other("flue", "Was that you, with the smoke? We've been arguing about it since lunch.")
	await t.me("It said that the town is freezing.")
	await t.other("flue", "Oh. I had \"warm soup\". You'd better come in. The Prior's by the Fire. He's always by the Fire. We worry about his eyebrows.")
	Quest.to("peaks_smoke", 3)
	Game.world.refresh_conditions()
	Sfx.play("door")

func _fire() -> void:
	match Quest.stage("peaks_deposit"):
		2:
			if not Game.has("summer_lantern"): Game.say("You need the lantern. If you have lost it, you can make another: 3 hoarsteel bars and 10 blessed ash."); return
			Game.remove_item("summer_lantern")
			Game.give("summer_lit")
			Quest.to("peaks_deposit", 3)
			_dress()
			Sfx.play("teleport")
			Game.world.burst(Game.player.position + Vector3(0, 1.4, 0), Color("#ffd060"), 26)
			Game.say("The fire leans over, looks at the lantern, and climbs in. The hall goes dark. Something in your hands smells of hay.", Color("#7f0000"))
		3:
			if Game.owns("summer_lit"): Game.say("Only embers now. The summer is in your lantern.")
			else: Game.give("summer_lit"); Game.say("A little of it has crept back into the grate. You catch it again.")
		_: Game.say("It has burned for 212 years. You hold your hands out. It smells of cut grass, which is odd." if not Quest.done("peaks_deposit") else ("A lantern hangs over the logs. The rent is paid up." if flag("lodger_stays") == 1 else "Just a fire now, with logs on it, like anybody's. The Sweeps are very proud of it."))

## One log and one set of bones at a time. Both skills learn something.
func _offer(bone := "") -> void:
	if not Quest.done("peaks_smoke"): Game.say("The Sweeps only let friends of the Chimney use this."); return
	if not Actions.need("firemaking", 50, "tend the ash altar") or not Actions.need("prayer", 50, "tend the ash altar"): return
	var pick := func() -> Array:
		var b := bone if bone != "" and Game.has(bone) else ""
		for k: String in DB.BONES: if b == "" and Game.has(k): b = k
		var l := ""
		for k: String in FUEL: if l == "" and Game.has(k) and Game.lvl("firemaking") >= int(DB.LOGS[k][0]): l = k
		return [b, l]
	var first: Array = pick.call()
	if first[0] == "" or first[1] == "": Game.say("It wants a log and some bones, together. The log must be larch, or better."); return
	Game.player.start("pray", 4, func() -> bool:
		var q: Array = pick.call()
		if q[0] == "" or q[1] == "": return false
		Game.remove_item(q[1])
		if Goals.claimed("roof", "hard") and randf() < 0.25: Game.say("The bones come back out, a little warm. They must be good for another go.")
		else: Game.remove_item(q[0])
		Game.add_xp("prayer", float(DB.BONES[q[0]]) * 2.2)
		Game.add_xp("firemaking", float(DB.LOGS[q[1]][1]) * 0.45)
		Game.give("blessed_ash")
		Game.note("bury", "ash_offering")
		Sfx.play("fire", 0.4)
		return true, 1)

func _day_book(t: Talk) -> void:
	await t.note("\"Year 1. Lit the Fire. Did not put anything on it. It burns anyway. Best not to ask.\"")
	await t.note("\"Year 87. A new Brother asked what the Fire is made of. Told him: warmth. He was not satisfied. He is on ash duty.\"")
	await t.note("\"Year 212. Is it me, or is it smaller?\"")

# ---------------------------------------------------------------- the Crawlspace
func _clear(o: WorldObject) -> void:
	if Quest.stage("peaks_attic") < 2: Game.say("Behind it there is an office. Garth Girdler says that nobody has needed anything from it since his grandfather."); return
	if not Actions.need("mining", 60, "shift this much ceiling"): return
	var pick := Game.best_tool("pickaxe", "mining")
	if pick < 0: Game.say("You need a pickaxe for that."); return
	var p: Player = Game.player
	p.model.hold(DB.TIERS[pick] + "_pickaxe", "")
	p.face_target = o
	var left := [6]
	Game.say("You start on the ceiling, which has come down to meet you.")
	p.start("mine", 3, func() -> bool:
		Sfx.play("mine", 0.7)
		left[0] -= 1
		Game.add_xp("mining", 60.0)
		if left[0] > 0: return true
		Game.flags["roof_fall"] = true
		Game.world.refresh_conditions()
		p.refresh_gear()
		Quest.to("peaks_attic", 3)
		Game.say("The last stone rolls away. Behind it is a small, tidy office, and two hundred years of dust that would like to meet you.", Color("#7f0000"))
		return false)

func _rents(t: Talk) -> void:
	await t.note("\"Room 1. Mrs. Ebb. Came on Monday. Paid. Left on Friday.\"   \"Room 2. Mr. Tull. Still here. Paid. Snores.\"")
	await t.note("\"Room 3. Empty, because of the smell.\"   \"Room 4. Mr. Pock. Still here. Has not paid. Snores.\"")
	await t.note("\"Room 5. Miss Ledge. Still here. Paid. Says that she does not snore. (She does.)\"")
	await t.note("\"Top room. A Mr. Winter. Still here. Has not paid. Has never been heard at all, and that worries me.\"")

const DIALS := [4, 2, 3]
func _dials() -> void:
	if Quest.stage("peaks_attic") < 3: Game.say("It is locked, and it is not yours."); return
	if Quest.stage("peaks_attic") > 3 and Game.owns("tenancy_agreement"): Game.say("Only dust, and a receipt for the dust."); return
	if Quest.stage("peaks_attic") > 3: Game.give("tenancy_agreement"); Game.say("There is a copy. Of course there is a copy."); return
	_turn([])

func _turn(so_far: Array) -> void:
	if so_far.size() == 3:
		if so_far != DIALS: Game.say("It clicks. It thinks about it. It stays shut."); Sfx.play("block", 0.5); return
		Sfx.play("door")
		Game.give("tenancy_agreement")
		Quest.to("peaks_attic", 4)
		Game.say("The strongbox opens. Inside is one sheet of paper: a tenancy agreement.", Color("#7f0000"))
		return
	var head: String = ["First dial: ROOMS THAT ARE LET.", "Second dial: OF THOSE, HOW MANY HAVE PAID.", "Third dial: OF THOSE, HOW MANY SNORE."][so_far.size()]
	Game.hud.pick(head, range(1, 7).map(func(n: int) -> String: return str(n)) + ["Leave it."], func(i: int) -> void: if i < 6: _turn(so_far + [i + 1]))

func _agreement(t: Talk) -> void:
	await t.note("\"One room, top floor. Let to Mr. W. Winter, FOR ONE WINTER. No pets. No loud weather after ten.\"")
	await t.note("\"Deposit: one (1) summer, in good condition. To be returned when he leaves.\"")
	await t.note("\"Signed, W. Winter. Signed, O. Grate.\" Then, very small: \"We will just keep it in the chimney for now.\"")

# ---------------------------------------------------------------- the attic
## On the polished floor you go on until something stops you.
func _skate() -> void:
	var p: Player = Game.player
	if p.tile.y < MapData.SURFACE_H: _last = p.tile; return
	var was := _last
	_last = p.tile
	if was == p.tile or p.dying: return
	var m := Game.world.map
	if m.g(p.tile.x, p.tile.y) != MapData.T.ICE or not _polished().has_point(p.tile): return
	var d := p.tile - was
	if maxi(absi(d.x), absi(d.y)) > 2: return
	var way := Vector2i(signi(d.x), 0) if absi(d.x) > absi(d.y) else Vector2i(0, signi(d.y))
	if absi(d.x) == absi(d.y) and not p.path.is_empty():
		var far := p.path[-1] - was
		way = Vector2i(signi(far.x), 0) if absi(far.x) > absi(far.y) else Vector2i(0, signi(far.y))
	slide(was, way)

static func _polished() -> Rect2i:
	for z in Game.world.map.zones: if z.name == "The Cold Attic": return Rect2i(z.rect.position + Map.FLOOR.position, Map.FLOOR.size)
	return Rect2i()

## Where somebody ends up who sets off from a tile in a direction.
static func skid(from: Vector2i, way: Vector2i) -> Vector2i:
	var at_ := from
	while way != Vector2i.ZERO and Game.world.can_step(at_, way):
		at_ += way
		if Game.world.map.g(at_.x, at_.y) != MapData.T.ICE: break
	return at_

func slide(from: Vector2i, way: Vector2i) -> void:
	var p: Player = Game.player
	var end := skid(from, way)
	var n := maxi(1, ceili(Vector2(end - from).length() / 4.0))
	p.stop()
	p.busy = n
	Game.world.glide(p, end, n, "")
	Sfx.play("step_snow", 0.6)
	_last = end

func _door(t: Talk) -> void:
	var a := Quest.stage("peaks_attic")
	if a < 4: await t.note("You knock. There is a light under the door. After a moment, it goes out, and somebody very large holds their breath."); return
	if a == 4:
		await t.other("lodger", "If it's about the noise, I haven't made any.")
		await t.me("It's about your agreement. It says one winter.")
		await t.other("lodger", "It does. I only came for the one. I packed for the one. I've been washing the same shirt since your lot had tails.")
		await t.me("Then why didn't you leave?")
		await t.other("lodger", "I want my deposit back. One summer. It was a good one. You don't walk away from a summer.")
		Quest.to("peaks_attic", 5)
		await t.note("A piece of paper comes under the door, stiff with frost. It is a receipt: \"One summer. Kept in: the chimney.\"")
		await t.other("lodger", "Each year I write and ask. Each year they burn the letter. I can tell. It gets a tiny bit warmer.")
		return
	if Quest.at("peaks_deposit", 3):
		if not Game.has("summer_lit"): await t.other("lodger", "Have you got it? No? Then what's that look for?"); return
		await t.me("I've brought your deposit.")
		await t.other("lodger", "...Come in. Shoes off. Mind the step.")
		Lodger.enter()
		await t.note("He is as tall as the room. He looks into the lantern for a long time.")
		await t.other("lodger", "That's a fortnight.")
		await t.me("There was some wear and tear.")
		await t.other("lodger", "I LENT YOU A SUMMER.")
		Lodger.begin()
		return
	if Quest.at("peaks_deposit", 4): Lodger.enter(); Lodger.sit(); return
	if Quest.done("peaks_deposit"):
		await t.other("lodger", "It's open! It's you. Did you want something, or did you want a fight? I don't mind. It's nice to have people in.")
		if await t.ask(["A fight, please.", "Just checking on you."]) == 0: Lodger.enter(); Lodger.begin()
		else: await t.other("lodger", "Nobody's ever just checked. I'll put that in my diary. I've got a diary. It's mostly blank.")
		return
	await t.other("lodger", "Any news about my summer? No. I'll wait. I'm good at it.")

func lodger_brain(n: Npc) -> bool: return Lodger.brain(n)

func gaffer() -> Array: return [
	["peaks_lift", "You've been up in a rope lift? In my day we fell up mountains, and we were glad to."],
	["peaks_smoke", "Smoke signals! I sent one once. It said \"help\". They brought soup."],
	["peaks_attic", "A lodger who won't leave? I've a cousin like that. Smaller, though."],
	["peaks_deposit", "You gave Winter his deposit back. And did I get mine, from the sea-front boarding house? I did not."]]

# ---------------------------------------------------------------- people
func talk(t: Talk, who: String, _opt: String) -> bool:
	match who:
		"roof_nettie": await _nettie(t)
		"ottilie": await _ottilie(t)
		"damper": await _damper(t)
		"lodger_calm": await _lodger(t)
		"roof_marl":
			await t.npc("Eaveswick? Never been. It's all stairs. I'm told that the people up there are very small, and I've seen them from here, and they are.")
			if await t.ask(["What do you sell?", "Goodbye."]) == 0: t.leave(); Game.hud.open_shop("roof_harbour")
		"barnaby":
			await t.npc("Everything's soup, if you think about it. The sea's soup. A bath is soup, with you in it.")
			await t.npc("Eat something hot before you go up. You get your breath back sooner, and the cold has to try harder.")
			if await t.ask(["What's in the pot?", "I'm not hungry now."]) == 0: t.leave(); Game.hud.open_shop("roof_inn")
		"inn_guest": await t.npc(["I came for the views. I'm told they're outside.", "I asked for an extra blanket. They laughed. It's on the sign.", "Something walks about on the roof at night. I wrote \"no\" on a piece of paper, and put it on the window."].pick_random())
		"gwenda":
			await t.npc("Two warm things. That's all I ask. A hat and mittens, a scarf and a good cloak. One warm thing is just a cold person in a hat.")
			await t.npc("Bring needle and thread. Ibex pelts make coats, and two snow bears make a cloak. The bears won't want to.")
			if await t.ask(["Let me see.", "Goodbye."]) == 0: t.leave(); Game.hud.open_shop("roof_tack")
		"cheese_seller":
			await t.npc("Ibex cheese! You'll ask how we milk them. Quickly.")
			if await t.ask(["I'll have some.", "I'd rather not know."]) == 0: t.leave(); Game.hud.open_shop("roof_cheese")
		"hob": await _hob(t)
		"perrin": await _perrin(t)
		"perrin_dad": await t.npc(["Have you seen a tea tray? About so big. It'll be going very fast.", "He's never lost a race, my Perrin. He's never raced anybody. I haven't the heart."].pick_random())
		"woodcutter":
			await t.npc("Those are larches, the gold ones. They're not dying, they do it every year. I used to go round and comfort them.")
			await t.npc("Level 50 to chop, and the same to burn. The wolves won't come near the fire. That's what I tell the wolves, anyway.")
		"flue": await t.npc("Mind the step. There are a thousand. I counted once, but I was up here and the pencil was down there." if Quest.done("peaks_smoke") else "Straight in. He's by the Fire.")
		"ashpan": await _ashpan(t)
		"sweep": await t.npc(["We sweep up, and then we sweep down. It's a philosophy, but mostly it's soot.", "Silence is golden. I find it's more of a grey.", "I joined for the peace. Then they gave me the brush for the big flue."].pick_random())
		"roof_folk": await _folk(t)
		_: return false
	return true

func _folk(t: Talk) -> void:
	var l: Array = ["They say it's warmer at the bottom. They would say that. They're at the bottom.", "My soup froze between the pot and the bowl. I had to snap it.", "We don't lock our doors here. They freeze shut."]
	if Quest.done("peaks_deposit"): l = ["He came down for milk on Tuesday. Ever so polite. He had to come in sideways.", "It's a different sort of cold now. It's a cold with a rent book."] if flag("lodger_stays") == 1 else ["We had two weeks of summer. I didn't know what to do with my arms.", "I saw the grass. It's green! I'd always assumed white."]
	elif Quest.done("peaks_attic"): l = ["There's a lodger? In the ice? And we've been banging about up here like that?", "Two hundred and twelve years, and she never put his rent up. That's what gets me."]
	await t.npc(l.pick_random())

func _nettie(t: Talk) -> void:
	match Quest.stage("peaks_lift"):
		0:
			await t.npc("Mind your head. It's not going anywhere, but mind your head. It's shy. I think it's afraid of heights.")
			await t.me("The lift is?")
			await t.npc("Stopped halfway on Tuesday and wouldn't look down. The cage is matchwood, and I've lost the knack of the weights.")
			if await Quest.offer(t, "peaks_lift", "I'll help you mend it."): await t.npc("Eight oak planks, two ropes, four steel bars. It won't be frightened if it's got something solid under it.")
		1:
			if not await t.take([["oak_plank", 8], ["rope", 2], ["steel_bar", 4]]): await t.npc("Eight oak planks, two ropes, four steel bars. Marl's got rope. He's got more rope than sense."); return
			Quest.to("peaks_lift", 2)
			await t.note("Hilda builds the cage around you. It turns out that you are also the test.")
			await t.npc("Now. Both sides the same, or somebody goes up quicker than they wanted. You and the cage are 14 stone heavier than the hook.")
			await t.npc("Four weights: 1, 3, 9 and 27. In with you, on the hook, or on the floor. Ready?")
			await _weigh(t)
		2:
			await t.npc("You and the cage are 14 stone too heavy. The weights are 1, 3, 9 and 27. In, on the hook, or on the floor.")
			await _weigh(t)
		3: await t.npc("It works! Ride it up, and give the book to Dame Ottilie. She's in the Long Hall, the one with the big roof.")
		_:
			if not Quest.done("peaks_deposit"): await t.npc("She's running lovely. Somebody still rides to the top stop on the first of the month. I hear the bell. I don't look. It's his business.")
			else: await t.npc("He came down on the first, like always. This time he said good morning. I nearly let go of the brake.")

func _ottilie(t: Talk) -> void:
	if Quest.at("peaks_lift", 3):
		await t.me("The lift works. Hilda sent you the lift book.")
		await t.npc("Oh, well done. I've been taking the stairs. There aren't any stairs. I've been climbing the cliff.")
		Quest.finish("peaks_lift")
		await t.npc("One ride a month to the top stop... That must be a mistake. There's nothing up there but the Sweeps, and they never go anywhere.")
		return
	if Quest.done("peaks_deposit") : await t.npc("He pays on the first. In ice, but it's very good ice. I haven't put the rent up. I looked at him, and I thought: no." if flag("lodger_stays") == 1 else "Two weeks of summer, every year. I've had a deckchair made. I sit on it in my coat."); return
	if Quest.at("peaks_deposit", 5):
		await t.npc("The fire's out. The pipes are cold. My tea has a lid. What have you DONE?")
		await t.me("It was his. All of it. You've been burning his deposit.")
		await t.npc("...The first Dame Ottilie always said it was a very economical fire.")
		if flag("lodger_stays") == 1:
			await t.me("He wants to stay. He'll leave the lantern in the Chimney, for rent. He'd like somebody to say good morning to.")
			await t.npc("A tenant who pays, and is quiet, and keeps the ice in? I've got a roof full of people who can't manage one of those.")
		else:
			await t.me("He's going home. He'll come back every winter, for one winter. And you'll get two weeks of real summer.")
			await t.npc("Two weeks! What does one wear?")
		await t.npc("I'll write to him. No, I'll go up. Seven Dame Ottilies, and not one of us ever knocked.")
		Quest.finish("peaks_deposit")
		return
	if Quest.at("peaks_attic", 1):
		await t.me("The Prior says that there's a lodger, at the top of the mountain.")
		await t.npc("There's no lodger. There's a draught. We've always called it \"the lodger\", because it's there all year and it never... pays...")
		await t.me("Would there be an agreement?")
		await t.npc("There'd be an agreement if he was a mouse. The old ones are in the mine office, in the Crawlspace. The ceiling fell on it. Take a pickaxe.")
		Quest.to("peaks_attic", 2)
		return
	if Quest.active("peaks_attic") or Quest.active("peaks_deposit"): await t.npc("Two hundred and twelve years. Do you know what the interest on that would be? Don't tell anybody. Don't tell HIM."); return
	match Quest.stage("peaks_smoke"):
		0:
			if not Quest.done("peaks_lift"): await t.npc("Welcome to Eaveswick! Do wipe your feet. If they've gone numb, wipe where you think they are."); await t.npc("If you're handy, Hilda Winch needs help with the rope lift, down in Downpipe."); return
			await t.npc("It was never this cold. The warmth comes down the pipes from the Chimney, from the monks' Long Fire. It has for ever.")
			await t.npc("Now it hardly gets as far as the hall, and the Sweeps don't answer. We've shouted. We had an avalanche instead.")
			if await Quest.offer(t, "peaks_smoke", "I'll get an answer."): await t.npc("Send them a smoke signal, from the beacon on the green. \"Not warm. Come down.\" The Book of Smokes is chained up beside it.")
		1: await t.npc("\"Not warm. Come down.\" Three larch logs, and do read the book to the end. The last man didn't, and we got soup.")
		2: await t.npc("One long grey puff? That's not a word. That's just smoke. Go and knock, would you? Their gate's up the steps, past the lake.")
		3, 4, 5: await t.npc("You got IN? What's it like? Is it sooty? I've always imagined it sooty.")
		_: await t.npc("It's no warmer, but at least I know who to be cross with. Did the Prior say why?")

func _damper(t: Talk) -> void:
	match Quest.stage("peaks_smoke"):
		3:
			await t.npc("Two hundred and twelve years it has burned, and nobody has ever put a log on it. We took that as a sign that we were doing well.")
			await t.me("It looks small.")
			await t.npc("It was over the mantelpiece when I was a boy. I told myself that I'd grown.")
			await t.me("What does it burn?")
			await t.npc("We've a rule about that question. The rule is \"sweep\".")
			Quest.to("peaks_smoke", 4)
			await t.npc("If it goes out, we must call for help. Six beacons: the green, the road, both ends of the lake, the turn, and the courtyard here.")
			await t.npc("Light all six in one go, before the first burns out. A larch log for each. I'd do it, but I've only just sat down, in about year forty.")
			return
		4: await t.npc("Six beacons, one log each. The first burns for about a minute and a half. Start on the green, and don't stop to admire anything."); return
		5:
			await t.me("All six are lit. And I saw a window. In the ice, above us. Somebody closed the curtain.")
			await t.npc("Ah.")
			await t.me("You knew?")
			await t.npc("There has always been somebody upstairs. We don't talk about it. We thought that if nobody mentioned him, he might stop.")
			Quest.finish("peaks_smoke")
			Game.world.refresh_conditions()
			await t.npc("You're a friend of the Chimney now. The ash altar is in the courtyard: a log and a bone at a time. The lift will bring you up, too.")
			return
	if not Quest.done("peaks_smoke"): await t.npc("Peace be with you. How did you get in?"); return
	match Quest.stage("peaks_attic"):
		0:
			await t.npc("He was here before the Chimney. The first Prior called him \"the lodger\". Nobody has seen him. We hear him turn over.")
			await t.npc("The Fire is dying, and the mountain gets colder, and I begin to wonder if I should have asked a question in my life.")
			if await Quest.offer(t, "peaks_attic", "I'll ask them for you."): await t.npc("Start with Dame Ottilie. If anybody lives anywhere in Eaveswick, a Dame Ottilie has a piece of paper about it.")
		1: await t.npc("Dame Ottilie, in the Long Hall. She'll say that there's nobody. Wait. She can't bear a silence.")
		2, 3: await t.npc("The mine office? I'd take a lamp. And a pickaxe. And a will.")
		4: await t.npc("\"For one winter\"! Then... go and knock, I suppose. The Cold Attic is north of the lake. It never crossed our minds to knock.")
		5:
			await t.me("He's been waiting for his deposit. One summer. The receipt says: \"Kept in the chimney\".")
			await t.npc("Well, there's nothing in the chimney. Only the...")
			await t.note("You both look at the Long Fire. It smells of cut grass. Somewhere inside it there is a very small bee.")
			await t.npc("...Oh, no.")
			await t.npc("The colder he made it, the more we burned. The more we burned, the less there was to give back. And so he stayed, and it got colder.")
			Quest.finish("peaks_attic")
			await t.npc("He put a note in with the receipt, about how his walls are made. Hoarstone, and a lot of coal. You might show a furnace.")
		_:
			match Quest.stage("peaks_deposit"):
				0:
					await t.npc("There's about a fortnight left in it. It isn't ours. It has to go back, and somebody has to carry it, and tell him.")
					if await Quest.offer(t, "peaks_deposit", "I'll take it up to him."):
						if Game.has("summer_lantern"): Quest.to("peaks_deposit", 2); await t.npc("You've already made a lantern? Then you're further on than I've been in my life. Hold it to the Fire."); return
						await t.npc("It needs a lantern that won't melt: three bars of hoarsteel, and ten blessed ash to keep it calm. There's an anvil in the courtyard.")
				1:
					if Game.has("summer_lantern"): Quest.to("peaks_deposit", 2); await t.npc("That's the one. Hold it to the Fire, and be polite.")
					else: await t.npc("Three bars of hoarsteel, ten blessed ash, and a hammer. The altar outside makes the ash.")
				2: await t.npc("Hold it to the Fire. I'd like to say goodbye first. ...No, I've done it. I did it in my head.")
				3: await t.npc("It's very dark in here. I can hear everybody being brave. Go through the Cold Attic, and take something hot to eat.")
				4, 5: await t.npc("The whole mountain creaked, and then it stopped. Is he all right? Are you? I asked in the wrong order.")
				_: await t.npc("We put logs on it now. Logs! It goes up and down all day. I've never felt so needed." if flag("lodger_stays") == 0 else "His lantern hangs in the Chimney, and he comes down to look at it. He and I play draughts. He cheats. It's wonderful.")

func _lodger(t: Talk) -> void:
	if not Quest.at("peaks_deposit", 4): await t.npc("Mm? Oh. Good evening. Is it still evening?"); return
	await t.npc("It was a good summer. I had it from new. There was a day in it with a kite.")
	await t.me("There's still a bee.")
	await t.npc("...Is there?")
	await t.note("He holds the lantern very close to his face. All over the room, things begin to drip.")
	await t.npc("I'd have gone home, you know. In the first spring. I only wanted somebody to come up and say, \"Here you are, sorry it's late.\"")
	await t.me("Here you are. Sorry it's late.")
	Game.flags["lodger_stays"] = 1 if await t.ask(["You could stay. Call it rent, and come down for tea.", "Take it, and go home. Come back for one winter a year."]) == 0 else 0
	Game.remove_item("summer_lit")
	Quest.to("peaks_deposit", 5)
	if flag("lodger_stays") == 1: await t.npc("Stay? As a... With a key? I've always had to let myself in through the roof."); await t.npc("Hang the lantern back in the Chimney, then. I can see it from my window. Go and tell Dame Whichever.")
	else: await t.npc("Home. I'd better find my other shirt. I'll leave them the fortnight, once a year, on the way past. Fair's fair."); await t.npc("Tell Dame Whichever. And tell her that I'm not paying for the ceiling.")

func _hob(t: Talk) -> void:
	if Quest.at("peaks_attic", 2) or Quest.at("peaks_attic", 3): await t.npc("The old office? It's at the end of the middle tunnel, under the ceiling. The dials on the box count the tenants. The rent book's on a stand.")
	else:
		await t.npc("Never mind what you hear down there. It's only the echo. Mine's been late since the spring, and I've had to speak to it about its tone.")
		await t.npc("Coal and iron to the west, gems and gold to the south-west. The pale stuff is hoarstone, level 62. %s" % ("You're the only one who knows how to smelt it." if Quest.done("peaks_attic") else "Nobody's ever got it to melt. It just gets colder and looks at you."))
	if await t.ask(["What do you sell?", "Goodbye."]) == 0: t.leave(); Game.hud.open_shop("roof_mine")

func _perrin(t: Talk) -> void:
	await t.npc("This is the Long Slide. I've got the record. Don't ask what it is, it's a record.")
	while true:
		match await t.ask(["How does it work?", "What can I get for tokens?", "Let me have a go.", "Goodbye."]):
			0:
				await t.npc("Go between the flags. Every gate takes half a second off. Snowmen put it back on, and they don't say sorry.")
				await t.npc("Build your own sledge and it goes faster: larch planks, nails and a rope. Put hoarsteel under it and you'll beat... nearly me.")
			1: t.leave(); Slide.swap(); return
			2: t.leave(); Slide.ask(); return
			_: return

func _ashpan(t: Talk) -> void:
	if not Quest.done("peaks_smoke"): await t.npc("Oh! A visitor! Don't touch anything. If you touch it I'll have to clean it. ...Go on, then."); return
	await t.npc("I do the ash. Somebody has to. You may use the herb bed by the wall. I've done the weeds. I've done them alphabetically.")
	if Quest.done("peaks_attic"): await t.npc("Two blessed ash and some silverthyme make incense, from level 58 Firemaking. Burn it, and your prayers come back while you work.")
	else: await t.npc("The altar makes blessed ash. I've a use for it, but the Prior says that I'm not to tell anybody until things settle down upstairs.")

func shots(t: Node) -> void: await load("res://scripts/content/peaks/checks.gd").shots(self, t)
func test(t: Node) -> void: await load("res://scripts/content/peaks/checks.gd").run(self, t)
