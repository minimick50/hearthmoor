extends Pack
## The Far Water: seas round the eastern continent, trawling, a crew to hire, flotsam, a deck gun and Old Ninefingers.
const Rows := preload("rows.gd")

func _init() -> void: id = "ocean"
func tables() -> Dictionary: return Rows.tables()
static func flag(k: String) -> int: return int(Game.flags.get(k, 0))
static func boat() -> Boat: return Game.world.boat

## Where each crew member waits for work, and the captain.
const PEOPLE := {"marrable": [70, 113], "crew_tarry": [65, 105], "crew_posy": [146, 107], "crew_wren": [190, 109], "crew_dunmore": [220, 45]}

func recipes() -> void:
	var smith := {"ticks": 5, "event": "smith", "verb": "smith", "anim": "smith", "sfx": "smith"}
	DB.recipe("smithing", 45, 260.0, {"steel_bar": 8}, "great_anchor", 1, "anvil", ["hammer"], smith)
	DB.recipe("smithing", 45, 200.0, {"steel_bar": 6, "oak_plank": 2}, "deck_gun", 1, "anvil", ["hammer"], smith)
	DB.recipe("smithing", 40, 25.0, {"steel_bar": 1}, "cannonball", 4, "anvil", ["hammer"], smith)
	var cook := {"ticks": 4, "event": "cook", "verb": "cook", "anim": "use", "sfx": "cook"}
	DB.recipe("cooking", 62, 172.0, {"raw_bluefin": 1}, "bluefin", 1, "cook", [], cook.merged({"burn": 92}))
	DB.recipe("cooking", 85, 225.0, {"raw_sunfish": 1}, "sunfish", 1, "cook", [], cook.merged({"burn": 101}))
	DB.recipe("crafting", 30, 55.0, {"rope": 3, "thread": 2}, "trawl_net", 1, "", [], {"verb": "knot", "event": "craft"})

func gifts() -> Array: return ["raw_bluefin", "raw_sunfish", "raw_salmon", "raw_tuna", "anchor_maul", "cannonball"]

func build_late(m: MapData) -> void:
	for n: String in PEOPLE:
		var at := _clear(m, Vector2i(PEOPLE[n][0], PEOPLE[n][1]))
		m.npc(n, at.x, at.y, 0)
	for r: Array in Rows.ROPES: m.obj("loose_rope", r[1], r[2], 0, {"rope": r[0]})
	m.obj("whirlpool", Rows.POOL.x, Rows.POOL.y, 0)
	# Rocks in the open sea, away from everything that a boat needs to reach.
	var made := 0
	for i in 900:
		var x := m.rng.randi_range(258, 508)
		var z := m.rng.randi_range(3, 445)
		if i % 2 == 0: x = m.rng.randi_range(4, 508); z = m.rng.randi_range(368, 445)
		if Vector2(x, z).distance_to(Vector2(Rows.POOL)) < 26.0 or not m.open_water(x, z, 5): continue
		m.sea_rocks.append([x, z, 2])
		m.put("iceberg" if x > 360 and z > 290 and z < 372 else "sea_stack", x + 0.5, z + 0.5, m.rng.randf_range(0, 360), m.rng.randf_range(0.7, 1.3), 0.43)
		made += 1
		if made >= 44: break

## The nearest free tile of the same kind of ground.
static func _clear(m: MapData, t: Vector2i) -> Vector2i:
	for r in 6:
		for j in range(-r, r + 1): for i in range(-r, r + 1):
			var q := t + Vector2i(i, j)
			if maxi(absi(i), absi(j)) == r and m.blocked[m.idx(q.x, q.y)] == 0 and m.taken[m.idx(q.x, q.y)] == 0 and not m.g(q.x, q.y) in [MapData.T.WATER, MapData.T.VOID] and not m.objects.any(func(o: Dictionary) -> bool: return absi(int(o.x) - q.x) < 2 and absi(int(o.z) - q.y) < 2): return q
	return t

# ---------------------------------------------------------------- crew
static func has_crew(who: String) -> bool: return who in Game.flags.get("crew", [])
static func berths() -> int: return [0, 1, 1, 2, 3][int(Game.boat.hull)]

func talk(t: Talk, who: String, _opt: String) -> bool:
	if who.begins_with("crew_"): await _hire(t, who.trim_prefix("crew_")); return true
	if who == "marrable": await _captain(t); return true
	return false

const HELLO := {"posy": ["I can smell fish through a hull. It's a gift. It isn't a nice one.", "You drive, I'll drag."], "tarry": ["Wind's a simple thing. It pushes. You let it, or you don't.", "I'll see to the sails. You look at the view."],
	"wren": ["There's a barrel out there. No, further. No, further.", "I see things first. It's no good at parties."], "dunmore": ["I like loud noises, and I like small round things. So.", "SORRY? Oh. Yes. All right."]}

func _hire(t: Talk, who: String) -> void:
	var c: Dictionary = Rows.CREW[who]
	await t.npc(HELLO[who][0])
	if not Sailing.owned(): await t.npc("Come back when you've got a boat. I'm not rowing."); return
	if Game.lvl("sailing") < int(c.level): await t.npc("You're green as a pea. Come back when you're level %d at this." % c.level); return
	var hired: bool = flag("hired_" + who) == 1
	var fee := int(c.coins) / (2 if Goals.claimed("far", "medium") else 1)
	await t.npc("%s. %s%s" % [c.job, c.does, "" if hired else " %s coins, once, and I stay as long as you like." % Ui.commas(fee)])
	if Game.flags.get("crew", []).size() >= berths(): await t.npc("But you've no bunk free. A bigger boat has more bunks. Or send somebody ashore."); return
	if await t.ask(["Welcome aboard." if hired else "You're hired.", "Not today."]) != 0: return
	if not hired:
		if not Game.remove_item("coins", fee): await t.npc("That's not enough. I can count, too. That's free."); return
		Game.flags["hired_" + who] = 1
	var l: Array = Game.flags.get("crew", []).duplicate()
	l.append(who)
	Game.flags["crew"] = l
	Game.note("crew", who)
	await t.npc(HELLO[who][1])
	Game.world.refresh_conditions()

## From the helm: sends somebody back to where they were hired.
func send_ashore() -> void:
	var l: Array = Game.flags.get("crew", [])
	if l.is_empty(): Game.say("There is nobody aboard but you."); return
	Game.hud.pick("Who goes ashore?", l.map(func(c: String) -> String: return "%s (%s)" % [Rows.CREW[c].name, Rows.CREW[c].job]), func(i: int) -> void:
		var k: Array = l.duplicate()
		var who: String = k.pop_at(i)
		Game.flags["crew"] = k
		Game.say("%s goes home. You can hire them again for nothing." % Rows.CREW[who].name)
		Game.world.refresh_conditions())

# ---------------------------------------------------------------- the captain
func _captain(t: Talk) -> void:
	match Quest.stage("anchors"):
		0:
			await t.npc("Nine ships. Nine! All home safe, every hand counted, not a scratch on them. And not one anchor between the lot.")
			await t.me("They lost their anchors?")
			await t.npc("You lose a hat. You don't lose an anchor. It weighs more than the cook.")
			if await Quest.offer(t, "anchors", "What do you think took them?"): await t.npc("I think it's something underneath. They laughed at me in 'eighty-one, too. Look at three of those moorings, and don't tell me about whales.")
			elif Sailing.owned(): await _crew_talk(t)
		1: await t.npc("Three moorings. West of Gull Rock, a long way north of there, and one by the Palm Strait. Haul up the ropes. Look at the ends.")
		2:
			await t.me("The ropes weren't cut. They were untied. One of them had a bow in it.")
			await t.npc("A bow.")
			await t.npc("Then it isn't an animal. It's a professional.")
			await t.npc("We'll want bait. A great anchor, eight steel bars, big as you can lift. And a deck gun, in case it's not a talker. Six bars and two oak planks. Any anvil will do.")
			Quest.to("anchors", 3)
		3:
			if flag("gun") == 0: await t.npc("No gun on that boat. Six steel bars and two oak planks at an anvil, then fit it. Press the thing in your satchel. It isn't complicated."); return
			if not Game.has("great_anchor"): await t.npc("You need an anchor to give it. Eight steel bars. It has to be a good one. It has taste."); return
			await t.npc("That'd hold a cathedral. Right. Here.")
			await t.note("He draws a spiral in the middle of the Southern Deep, where the chart has no numbers.")
			Quest.to("anchors", 4)
			await t.npc("Lower it slowly. When something takes the other end, you'll know. Bring eighty cannonballs, and keep moving. A boat that sits still is a plate.")
		4:
			await t.npc("The spiral, on the chart. Southern Deep. Round by the long way, through the strait. Lower the anchor, then don't sit still.")
			if not Game.has("great_anchor"): await t.npc("And take another anchor, if you've given that one away.")
		5:
			await t.me("It's a mother. She was using the anchors to hold her nest in the current.")
			await t.npc("...All nine?")
			await t.me("One each. She holds the last corner down herself. That's why there's an arm missing when she fights.")
			await t.note("Captain Marrable looks at the water for a long time.")
			await t.npc("Forty years I've told people that it was a monster. It's a lot of rope, is what it is. It's somebody holding on.")
			await t.npc("I'll tell the owners it was whales.")
			Quest.finish("anchors")
		_:
			await t.npc("I sent her another two, you know. By the back way. No note." if int(Game.kills.get("ninefingers", 0)) < 5 else "She's asking after you. Well. She threw a boot on to my deck. I took it as asking.")
			await _crew_talk(t)

func _crew_talk(t: Talk) -> void:
	if await t.ask(["Who can I hire?", "Goodbye."]) != 0: return
	await t.npc("Hob Tarry, up by the shipyard, for sails. Posy Gannet on Gull Rock can smell fish. Wren Coombe on Coconut Key sees round corners. And Big Dunmore up on Frostholm. You'll hear them first.")
	await t.npc("A raft or a skiff has room for one of them, a cutter two, a brig three.")

# ---------------------------------------------------------------- things to click
func item_options(item: String) -> Array: return ["Fit"] if item == "deck_gun" else []
func item_act(item: String, _slot: int, opt: String) -> bool:
	if item != "deck_gun" or opt != "Fit": return false
	if not Sailing.owned(): Game.say("It needs a boat under it, or it is only a very heavy hat stand."); return true
	if flag("gun") == 1: Game.say("Your boat has one already. Two would be showing off."); return true
	Game.remove_item(item)
	Game.flags["gun"] = 1
	Sfx.play("saw")
	Game.say("You bolt the deck gun to the bow. It looks pleased with itself.", Color("#7f0000"))
	return true

func act(o: WorldObject, _opt: String) -> bool:
	if not o.def.sea or not (o.id.begins_with("shoal_") or o.id in ["flotsam", "loose_rope", "whirlpool"]): return false
	Game.say("You would need to be in a boat for that.")
	return true

func sea_act(e: Entity, opt: String) -> bool:
	if e is Npc:
		if not e.id in ["nine_arm", "ninefingers"]: return false
		if flag("gun") == 0: Game.say("You have nothing on this boat that would impress it."); return true
		_aim = e
		_chase()
		return true
	if not e is WorldObject: return false
	if e.id.begins_with("shoal_"):
		if opt == "Look-at": var s: Dictionary = Rows.SHOALS[e.id.trim_prefix("shoal_")]; Game.say("%s. It needs level %d Seafaring and level %d Angling, and a trawl net." % [s.name, s.sailing, s.fishing]); return true
	elif not e.id in ["flotsam", "loose_rope", "whirlpool"]: return false
	if e.id == "whirlpool" and opt == "Look-at": Game.say("It goes round, and down. Far below, something is humming."); return true
	if Sailing.locked(e.tile): return true
	boat().course(e.tile, 4.5, func() -> void: if is_instance_valid(e) and e.active(): _at(e))
	return true

func _at(o: WorldObject) -> void:
	match o.id:
		"flotsam": _flotsam(o)
		"loose_rope": _rope(o)
		"whirlpool": _lower()
		_: _trawl(o)

func _rope(o: WorldObject) -> void:
	for r: Array in Rows.ROPES:
		if r[0] != o.data.rope: continue
		Game.say(r[3] if Quest.started("anchors") else "A rope with nothing on the end of it. That is somebody else's problem. For now.")
	if not Quest.at("anchors", 1): return
	var seen: Array = Game.flags.get("ropes", []).duplicate()
	if o.data.rope in seen: return
	seen.append(o.data.rope)
	Game.flags["ropes"] = seen
	Sfx.jingle("task_done")
	if seen.size() >= 3: Quest.to("anchors", 2)

# ---------------------------------------------------------------- flotsam
var _drift: WorldObject
var _drift_in := 60
const FLOTSAM := [["coins", 40, 200, 30], ["rope", 1, 2, 10], ["oak_plank", 1, 3, 12], ["cloth", 1, 2, 9], ["coconut", 1, 2, 7], ["raw_tuna", 1, 3, 9], ["silk", 1, 2, 7], ["steel_bar", 1, 2, 7], ["uncut_sapphire", 1, 1, 4], ["uncut_ruby", 1, 1, 2], ["cannonball", 5, 15, 5], ["advice_1", 1, 1, 1]]

func _flotsam(o: WorldObject) -> void:
	var lv := Game.lvl("sailing")
	_drop_drift()
	Game.note("flotsam", "")
	Game.add_xp("sailing", 15.0 + lv * 2.2)
	Sfx.play("splash")
	Game.player.model.play("climb", 0.8)
	if randf() < 0.05:
		var pay := 300 + lv * 25
		Game.add_xp("sailing", 100.0 + lv * 10.0)
		Game.give("coins", pay)
		Game.note("castaway", "")
		Game.say("There is somebody on it! They had been playing cards against a gull, and losing. They give you %s coins and ask you not to mention the gull." % Ui.commas(pay), Color("#7f0000"))
		return
	var tot := 0
	for l: Array in FLOTSAM: tot += int(l[3])
	var roll := randi_range(1, tot)
	for l: Array in FLOTSAM:
		roll -= int(l[3])
		if roll > 0: continue
		var n := randi_range(l[1], l[2])
		if l[0] == "coins": n = int(n * (1.0 + lv / 25.0))
		Game.give(l[0], n)
		Game.say("You haul it aboard and find %s%s." % ["%s x " % Ui.commas(n) if n > 1 else "", DB.item_name(l[0]).to_lower()])
		return

func _drop_drift() -> void:
	if is_instance_valid(_drift): Game.world.remove_object(_drift)
	_drift = null

func _spot_flotsam() -> void:
	var b := boat()
	if is_instance_valid(_drift):
		if Game.ticks > int(_drift.data.until) or Vector2(_drift.tile).distance_to(b.at) > 45.0: _drop_drift()
		return
	if b.way.is_empty() or b.race != "" or fighting(): return
	_drift_in -= 2 if has_crew("wren") else 1
	if _drift_in > 0: return
	_drift_in = randi_range(70, 130)
	var ahead := b.at.direction_to(b.way[0])
	for i in 8:
		var t := Vector2i((b.at + ahead.rotated(randf_range(-0.7, 0.7)) * randf_range(9.0, 14.0)).floor())
		if not open_round(t, 1): continue
		_drift = Game.world._add_object({"id": "flotsam", "x": t.x, "z": t.y, "rot": randi() % 4, "until": Game.ticks + 70})
		Game.say("There is something in the water%s." % (", says Wren, before you can see it" if has_crew("wren") else " ahead"), Color("#000080"))
		return

static func open_round(t: Vector2i, r: int) -> bool:
	for j in range(-r, r + 1): for i in range(-r, r + 1): if not Game.world.sea_open(t + Vector2i(i, j)) or Game.world.object_at(t + Vector2i(i, j)) != null: return false
	return true

# ---------------------------------------------------------------- trawling
var _shoals: Dictionary = {}

## Each kind of shoal is one object. When it has been up for a while it goes under and comes up a little way off, so a boat has to follow.
func _move_shoals() -> void:
	for k: String in Rows.SHOALS:
		var s: Dictionary = Rows.SHOALS[k]
		var home := Vector2(s.home[0], s.home[1])
		var o: WorldObject = _shoals.get(k)
		if home.distance_to(boat().at) > 75.0:
			if is_instance_valid(o): Game.world.remove_object(o)
			_shoals.erase(k)
			continue
		if is_instance_valid(o) and Game.ticks < int(o.data.until): continue
		var from := Vector2(o.tile) if is_instance_valid(o) else home
		for i in 40:
			var t := Vector2i((from + Vector2.from_angle(randf() * TAU) * randf_range(7.0, 13.0)).floor())
			if Vector2(t).distance_to(home) > float(s.roam) or not open_round(t, 1): continue
			if is_instance_valid(o):
				if o.dist(boat().tile) < 20: Game.say("The %s goes under, and comes up to the %s." % [String(s.name).to_lower(), _way(Vector2(t) - from)], Color("#000080"))
				Game.world.remove_object(o)
			_shoals[k] = Game.world._add_object({"id": "shoal_" + k, "x": t.x, "z": t.y, "rot": randi() % 4, "until": Game.ticks + randi_range(60, 100) + (40 if Goals.claimed("far", "easy") else 0)})
			break

static func _way(d: Vector2) -> String:
	return ["east", "south-east", "south", "south-west", "west", "north-west", "north", "north-east"][posmod(roundi(d.angle() / (PI / 4.0)), 8)]

func _trawl(o: WorldObject) -> void:
	var k := o.id.trim_prefix("shoal_")
	var s: Dictionary = Rows.SHOALS[k]
	if not Game.has("trawl_net"): Game.say("You need a trawl net. Three ropes and two threads make one, if you know your knots."); return
	if not Actions.need("sailing", s.sailing, "trawl here") or not Actions.need("fishing", s.fishing, "trawl here"): return
	if Game.free_slots() == 0 and _hold_free() <= 0: Game.say("Your satchel and the hold are both full."); return
	Game.say("You let the net out behind the boat.")
	Game.player.start("fish", 5, func() -> bool:
		if not is_instance_valid(o) or o.is_queued_for_deletion() or not Game.aboard or o.dist(boat().tile) > 7: return false
		Sfx.play("splash", 0.5)
		if randf() > clampf((Game.cur("fishing") + Game.cur("sailing") * 0.5 + 40.0) / (150.0 * float(s.hard)), 0.1, 0.92): return true
		var n := 1 + (1 if has_crew("posy") and randf() < 0.334 else 0)
		for i in n:
			var roll := randf()
			for f: Array in s.fish:
				roll -= float(f[1])
				if roll > 0.0: continue
				if not _stow(f[0]): Game.say("There is no room for another fish."); return false
				Game.note("fish", f[0])
				break
		Game.note("trawl", k)
		Game.add_xp("fishing", s.xp[0])
		Game.add_xp("sailing", s.xp[1])
		return true)

# The hold: fish go there first, and to the bank when the boat ties up.
static func _hold_size() -> int: return int(Sailing.hull().cargo) * 24
static func _hold_free() -> int:
	var n := 0
	for f: String in Game.flags.get("hold", {}): n += int(Game.flags.hold[f])
	return _hold_size() - n
static func _stow(fish: String) -> bool:
	if _hold_free() > 0:
		var h: Dictionary = Game.flags.get("hold", {})
		h[fish] = int(h.get(fish, 0)) + 1
		Game.flags["hold"] = h
		Game.say("A %s goes into the hold. (%d of %d)" % [DB.item_name(fish).to_lower().trim_prefix("raw "), _hold_size() - _hold_free(), _hold_size()])
		return true
	if Game.free_slots() == 0: return false
	Game.add_item(fish)
	return true

static func _unload() -> void:
	var h: Dictionary = Game.flags.get("hold", {})
	if h.is_empty(): return
	var what: Array = []
	for f: String in h: Game.bank_add(f, int(h[f])); what.append("%d x %s" % [h[f], DB.item_name(f).to_lower()])
	Game.flags.erase("hold")
	Game.say("The catch is carried up to your bank: %s." % ", ".join(what), Color("#000080"))

func noted(kind: String, what: String, _n: int) -> void:
	if kind == "salvage" and has_crew("wren") and randf() < 0.2 and Game.free_slots() > 0 and Game.aboard: Game.add_item(what + "_salvage"); Game.say("Wren finds another piece that you had missed.")
	if kind == "smith" and what == "cannonball" and Goals.claimed("far", "hard"): Game.add_item("cannonball", 4)

# ---------------------------------------------------------------- every tick
var _gun: MeshInstance3D

func started() -> void:
	_drift = null
	_shoals.clear()
	_aim = null
	_foes.clear()
	_head = null
	_drift_in = 60

func tick() -> void:
	if flag("gun") == 1 and not is_instance_valid(_gun): _mount()
	if not Game.aboard:
		if fighting(): _end("")
		_drop_drift()
		_unload()
		return
	_spot_flotsam()
	_move_shoals()
	if has_crew("tarry") and boat().gust == 5: boat().gust = 0; boat().gust_in = randi_range(14, 26); boat().boost = 15; Sfx.play("jump", 0.4); Game.add_xp("sailing", (7.0 + Game.lvl("sailing") * 1.6) * 0.5)
	if fighting(): _battle()

func _mount() -> void:
	_gun = MeshInstance3D.new()
	_gun.mesh = Models.prop("deck_gun")
	boat().add_child(_gun)
	_place_gun()
func _place_gun() -> void:
	var h := Sailing.hull()
	_gun.scale = Vector3.ONE * 0.8
	_gun.position = Vector3(0, float(h.deck), 0.55 + float(h.at) * 0.5)
	_gun.rotation.y = PI

# ---------------------------------------------------------------- Old Ninefingers
const ARMS := 8
const RING := 26.0
var _foes: Array = []
var _head: Npc
var _aim: Npc
var _left := 0
var _load := 0
var _slam := 0
var _called := false

static func pool() -> Vector2: return Vector2(Rows.POOL) + Vector2(0.5, 0.5)
func fighting() -> bool: return _left > 0 or not _foes.is_empty() or is_instance_valid(_head)

func _lower() -> void:
	if fighting(): Game.say("She has noticed you."); return
	if flag("gun") == 0: Game.say("Whatever is down there, you would like to have a gun when it comes up."); return
	if Quest.at("anchors", 4):
		if not Game.remove_item("great_anchor"): Game.say("You need a great anchor to lower."); return
		Game.say("You lower the anchor. The rope runs out, and out. Then it stops. Then it is pulled.", Color("#7f0000"))
	elif Quest.done("anchors"): Game.say("You knock on the hull three times. Far below, somebody puts down what they were holding.", Color("#7f0000"))
	else: Game.say("It goes round, and down. You have nothing that it wants."); return
	Sfx.play("splash")
	_left = ARMS
	_load = 0
	_slam = 8
	_called = false
	for i in 3: _raise()

func _raise() -> void:
	if _left <= 0: return
	for i in 40:
		var t := Vector2i((pool() + Vector2.from_angle(randf() * TAU) * randf_range(6.0, 12.0)).floor())
		if Vector2(t).distance_to(boat().at) < 4.0 or not Game.world.sea_open(t) or _foes.any(func(n: Npc) -> bool: return n.dist(t) < 4): continue
		_left -= 1
		_foes.append(_rise("nine_arm", t))
		return

func _rise(who: String, t: Vector2i) -> Npc:
	var n := Game.world._add_npc(who, t, 0)
	n.temp = true
	n.scripted = true
	n.tile = t
	Game.world._wake()
	n.position.y = -0.4
	Game.world.burst(n.position + Vector3(0, 0.6, 0), Color("#d8f0fa"), 26)
	Sfx.play("splash")
	return n

func _battle() -> void:
	var b := boat()
	if b.at.distance_to(pool()) > RING: _end("The water goes flat behind you. She does not chase. She has things to hold."); return
	_foes = _foes.filter(func(n: Variant) -> bool: return is_instance_valid(n) and not n.dead)
	while _foes.size() < (3 if not is_instance_valid(_head) else 0) and _left > 0: _raise()
	if _foes.is_empty() and _left == 0 and not is_instance_valid(_head):
		_head = _rise("ninefingers", Rows.POOL)
		_slam = 5
		Game.say("The sea stands up. It has eyes.", Color("#7f0000"))
	for n: Npc in _foes + ([_head] if is_instance_valid(_head) else []): n.face_target = Game.player
	_shoot()
	_slam -= 1
	if _slam <= 0: _strike()
	if is_instance_valid(_head) and not _head.dead:
		# She drinks the sea in. A boat that is not moving goes with it.
		if b.way.is_empty() and b.at.distance_to(pool()) > 4.5: b.at = b.at.move_toward(pool(), 0.45)
		if _head.hp < _head.max_hp / 2 and not _called: _called = true; _left = 2; _raise(); _raise(); Game.say("Two of the arms come back up. They had only been resting.", Color("#7f0000"))

## The marks go where the boat will be if it does nothing.
func _strike() -> void:
	var b := boat()
	var head_up := is_instance_valid(_head) and not _head.dead
	var from: Npc = _foes.pick_random() if not _foes.is_empty() and (not head_up or randf() < 0.5) else _head
	if from == null or not is_instance_valid(from): _slam = 2; return
	from.play("attack", 1.4)
	Sfx.play("growl", 0.5)
	_slam = 5 if head_up else 7
	if from == _head and randf() < 0.5:
		var ink := _round(b.tile, 3)
		Hazard.pool(ink, 12, 3, 6, "#3a2a5a", 2)
		Game.say("Ink. A great deal of ink.")
		return
	var out: Array = []
	var d := Vector2(b.tile - from.tile).normalized()
	for k in range(1, 15): for w in range(-1, 2):
		var t := Vector2i((Vector2(from.tile) + d * k + Vector2(-d.y, d.x) * w).round())
		if not t in out and Game.world.sea_open(t): out.append(t)
	Hazard.strike(out, 3, 7, 13 if from != _head else 17, "#ff4020", func(hit: bool) -> void:
		Game.world.burst(boat().position + Vector3(0, 0.6, 0) if hit else Game.world.map.world_pos(from.tile.x + d.x * 5.0, from.tile.y + d.y * 5.0), Color("#d8f0fa"), 24)
		Sfx.play("splash"))

static func _round(c: Vector2i, r: int) -> Array:
	var out: Array = []
	for j in range(-r, r + 1): for i in range(-r, r + 1): if Vector2(i, j).length() <= r + 0.3 and Game.world.sea_open(c + Vector2i(i, j)): out.append(c + Vector2i(i, j))
	return out

# The gun keeps firing at the same target while the player steers.
const REACH := 11.0
func _chase() -> void:
	if is_instance_valid(_aim) and Vector2(_aim.tile).distance_to(boat().at) > REACH: boat().course(_aim.tile, REACH - 1.0, func() -> void: pass)

func _shoot() -> void:
	if _load > 0: _load -= 1; return
	if not is_instance_valid(_aim) or _aim.dead: _aim = null; return
	if Vector2(_aim.tile).distance_to(boat().at) > REACH:
		# Out of reach after a dodge: sail back into range by itself.
		if boat().way.is_empty(): _chase()
		return
	if not Game.remove_item("cannonball"): Game.say("You are out of cannonballs. You could try shouting."); _aim = null; return
	var gunner := has_crew("dunmore")
	_load = 2 if gunner else 3
	var n := _aim
	Game.world.projectile(Game.player, n, Color("#2a2d32"), 1, false)
	Game.world.burst(boat().position + Vector3(0, 1.0, 0), Color("#e8e4dc"), 16)
	Sfx.play("mine", 1.0)
	Sfx.play("fire", 0.5)
	Game.world.later(1, func() -> void: if is_instance_valid(n) and not n.dead: _hit(n, randi_range(1, power()) if randf() < (0.95 if gunner else 0.85) else 0))

static func power() -> int: return 7 + (Game.cur("sailing") + Game.cur("ranged")) / 8

func _hit(n: Npc, dmg: int) -> void:
	dmg = mini(dmg, n.hp)
	n.hp -= dmg
	n.last_hit_tick = Game.ticks
	Game.world.hitsplat(n, dmg)
	n.play("block", 0.4)
	Game.add_xp("ranged", dmg * 2.0)
	Game.add_xp("sailing", dmg * 2.0)
	Game.add_xp("hitpoints", dmg * 1.33)
	if n.hp > 0: return
	n.die()
	if n.id == "nine_arm":
		if _left > 0 or _foes.size() > 1: Game.say("It lets go and slides under. %d more." % (_left + _foes.size() - 1) if not is_instance_valid(_head) else "It slides under again.")
		return
	_won(n)

func _won(n: Npc) -> void:
	Hazard.clear()
	for f: Variant in _foes: if is_instance_valid(f) and not f.dead: f.die()
	_foes.clear()
	_head = null
	_left = 0
	_aim = null
	Sfx.jingle("boss_down")
	Game.kills["ninefingers"] = int(Game.kills.get("ninefingers", 0)) + 1
	Game.note("kill", "ninefingers")
	Packs.killed(n)
	for d: Array in Combat.roll_drops(n.def):
		Game.give(d[0], d[1])
		if d.size() > 2: Game.say("Something rare: %s. Fights so far: %d." % [DB.item_name(d[0]).to_lower(), int(Game.kills.ninefingers)], Color("#7f0000")); Game.note("rare", d[0]); Sfx.jingle("rare_drop")
	if Quest.at("anchors", 4):
		Quest.to("anchors", 5)
		Game.say("She sinks, slowly, looking at you. The water clears. Far down there is a nest as big as a church, with an anchor on every corner. One corner has no anchor. She puts her ninth arm back on it, and holds.", Color("#7f0000"))
		Game.say("You cut the rope, and let her keep yours.", Color("#7f0000"))
	else: Game.say("She waves, with the arm that she never uses, and goes back to work.", Color("#7f0000"))

func _end(why: String) -> void:
	Hazard.clear()
	for f: Variant in _foes: if is_instance_valid(f): Game.world.remove_npc(f)
	if is_instance_valid(_head): Game.world.remove_npc(_head)
	_foes.clear()
	_head = null
	_left = 0
	_aim = null
	if why != "": Game.say(why)

func gaffer() -> Array: return [["anchors", "Marrable says it was whales. He's never said it was whales in his life. What did you find down there?"]]

func shots(t: Node) -> void: await load("res://scripts/content/ocean/checks.gd").shots(self, t)
func test(t: Node) -> void: await load("res://scripts/content/ocean/checks.gd").run(self, t)
