class_name House
extends RefCounted
## The player's house north of town. The boards over the other rooms are knocked through by hand, and whatever is made for the house can be put anywhere in it that
## there is room for, turned round, and moved about later. Things that belong together make a corner, and a corner does something for whoever lives there.

## Rooms: level, and what it takes to knock through to them. The parlour and the garden come with the house, which costs PRICE coins.
const PRICE := 1000
const ROOMS := {"parlour": [1, {}], "garden": [1, {}], "kitchen": [5, {"normal_plank": 6, "nails": 6}], "workshop": [15, {"oak_plank": 6, "nails": 12}], "bedroom": [20, {"oak_plank": 8, "stone_brick": 6}],
	"study": [35, {"maple_plank": 8, "stone_brick": 10}], "chapel": [45, {"yew_plank": 8, "stone_brick": 16}]}
## Where the rooms are, and the pairs of tiles that lead from one to the next.
const AT := {"kitchen": Rect2i(69, 30, 4, 5), "parlour": Rect2i(69, 35, 4, 5), "workshop": Rect2i(65, 30, 4, 5), "bedroom": Rect2i(65, 35, 4, 5), "chapel": Rect2i(73, 30, 4, 5), "study": Rect2i(73, 35, 4, 5), "garden": Rect2i(65, 40, 12, 4)}
const WAYS := [[Vector2i(70, 40), Vector2i(70, 39)], [Vector2i(70, 35), Vector2i(70, 34)], [Vector2i(69, 37), Vector2i(68, 37)], [Vector2i(72, 37), Vector2i(73, 37)], [Vector2i(69, 32), Vector2i(68, 32)], [Vector2i(72, 32), Vector2i(73, 32)]]
## The path to the front door, and the board with the plans on.
const CLEAR := [Vector2i(70, 41), Vector2i(70, 42), Vector2i(70, 43), Vector2i(71, 41)]
## Boarded doorways: room, x, z, facing (0 south, 1 east, 3 west).
const DOORS := [["parlour", 70, 39, 0], ["kitchen", 70, 34, 0], ["bedroom", 68, 37, 1], ["study", 73, 37, 3], ["workshop", 68, 32, 1], ["chapel", 73, 32, 3]]
## Everything that can be made: kind, and where it goes to begin with (x, z, facing, room). House.at says where it has been moved to.
const SPOTS := {
	"chair": ["chair", 72, 39, 3, "parlour"], "bookcase": ["bookcase", 69, 35, 0, "parlour"], "trophy": ["trophy", 71, 35, 0, "parlour"], "fireplace": ["fireplace", 72, 35, 0, "parlour"],
	"stove": ["stove", 69, 30, 0, "kitchen"], "sink": ["sink", 70, 30, 0, "kitchen"], "larder": ["larder", 72, 30, 0, "kitchen"],
	"tools": ["tools", 65, 30, 0, "workshop"], "anvil": ["anvil", 67, 30, 0, "workshop"], "wheel": ["wheel", 65, 34, 1, "workshop"],
	"bed": ["bed", 65, 35, 0, "bedroom"], "wardrobe": ["wardrobe", 66, 35, 0, "bedroom"], "strongbox": ["strongbox", 67, 35, 0, "bedroom"],
	"globe": ["globe", 74, 35, 0, "study"], "portal": ["portal", 76, 35, 0, "study"],
	"altar": ["altar", 74, 30, 0, "chapel"], "lamp_1": ["lamp", 73, 30, 0, "chapel"], "lamp_2": ["lamp", 76, 30, 0, "chapel"],
	"clock": ["clock", 73, 39, 1, "study"], "gramophone": ["gramophone", 69, 39, 1, "parlour"], "telescope": ["telescope", 76, 39, 0, "study"],
	"garden_1": ["garden", 66, 41, 0, "garden"], "garden_2": ["garden", 74, 41, 0, "garden"]}
const SIZES := {"altar": [2, 1], "bed": [1, 2], "garden": [2, 2]}
## Plank XP. Other materials add a little.
const MAT_XP := {"kingswood_plank": 205.0, "laurel_plank": 270.0, "normal_plank": 29.0, "oak_plank": 60.0, "willow_plank": 75.0, "maple_plank": 100.0, "yew_plank": 125.0, "elder_plank": 160.0, "cloth": 15.0, "stone_brick": 12.0, "iron_bar": 15.0, "steel_bar": 25.0, "gold_bar": 60.0, "cobalt_bar": 50.0, "bellmetal_bar": 90.0, "glass_orb": 60.0, "stoat_fur": 30.0, "badger_fur": 60.0, "lynx_fur": 120.0}
## Furniture, cheapest first: name, level, materials, what it does.
const BUILDS := {
	"chair": [["Crude chair", 1, {"normal_plank": 2, "nails": 2}, "Somewhere to sit. Rests your legs."], ["Cushioned chair", 14, {"oak_plank": 2, "cloth": 1}, "Rests your legs faster."], ["Rocking chair", 38, {"maple_plank": 3, "cloth": 1}, "Rests your legs very fast."], ["Moonwood throne", 78, {"elder_plank": 5, "cloth": 2, "gold_bar": 2}, "Fit for a king. Restores all your energy."]],
	"bookcase": [["Plain bookcase", 4, {"normal_plank": 4, "nails": 4}, "Holds a few useful books."], ["Willow bookcase", 29, {"willow_plank": 4}, "Holds more useful books."], ["Yew bookcase", 60, {"yew_plank": 5}, "Holds every book worth reading."]],
	"trophy": [["Portrait of a stoat", 24, {"oak_plank": 2, "stoat_fur": 2}, "Admire it for +1 Coaxing."], ["Portrait of a badger", 42, {"maple_plank": 2, "badger_fur": 2}, "Admire it for +2 Coaxing."], ["Portrait of a lynx", 64, {"yew_plank": 3, "lynx_fur": 2}, "Admire it for +4 Coaxing."]],
	"fireplace": [["Stone fireplace", 3, {"stone_brick": 4}, "Cook over it."], ["Brick fireplace", 33, {"stone_brick": 8, "gold_bar": 1}, "Cook over it. Burns less food."]],
	"stove": [["Firepit", 5, {"stone_brick": 4, "iron_bar": 1}, "A range for cooking and baking."], ["Clay oven", 26, {"stone_brick": 8, "iron_bar": 2}, "Burns less food."], ["Steel range", 46, {"stone_brick": 6, "steel_bar": 4}, "Burns much less food."]],
	"sink": [["Pump and tub", 7, {"normal_plank": 3, "iron_bar": 1}, "Fills buckets and vials."], ["Stone sink", 32, {"stone_brick": 6, "steel_bar": 1}, "Fills vials and washes muddy herbs."]],
	"larder": [["Wooden larder", 9, {"normal_plank": 5, "nails": 5}, "Gives baking supplies now and then."], ["Oak larder", 28, {"oak_plank": 6}, "Gives twice as much."]],
	"tools": [["Tool rack", 15, {"oak_plank": 3}, "Lends you basic tools."], ["Full tool rack", 40, {"maple_plank": 3, "steel_bar": 1}, "Lends you every tool."]],
	"anvil": [["Home anvil", 35, {"oak_plank": 2, "iron_bar": 6}, "Smith bars at home."]],
	"wheel": [["Spinning wheel", 18, {"oak_plank": 3, "nails": 6}, "Spin wool and flax at home."]],
	"bed": [["Straw bed", 20, {"oak_plank": 3, "cloth": 2}, "Sleep to restore Health and energy."], ["Oak bed", 34, {"oak_plank": 5, "cloth": 3}, "Restores Candlelight as well."], ["Four-poster bed", 62, {"yew_plank": 5, "cloth": 4}, "Restores everything, with a few extra Health."]],
	"wardrobe": [["Oak wardrobe", 22, {"oak_plank": 4, "cloth": 1}, "Change your hair and clothes."]],
	"strongbox": [["Strongbox", 50, {"maple_plank": 4, "steel_bar": 3, "nails": 20}, "Left Luggage, at home."]],
	"globe": [["Sea globe", 36, {"maple_plank": 3, "gold_bar": 1}, "Shows the sea, and lifts Seafaring by 2."]],
	"portal": [["Maple portal", 50, {"maple_plank": 4, "law_rune": 20}, "Takes you straight round the island."], ["Moonwood portal", 76, {"elder_plank": 5, "law_rune": 50}, "Reaches every port you can sail to as well."]],
	"altar": [["Oak altar", 45, {"oak_plank": 5, "cloth": 2}, "Light your candle here, and read out the names of everybody you've laid to rest, for half their XP again."], ["Stone altar", 58, {"stone_brick": 12, "cloth": 3, "yew_plank": 2}, "Names read out here give all of their XP again."], ["Gilded altar", 75, {"stone_brick": 12, "gold_bar": 6, "elder_plank": 3, "cloth": 4}, "Names read out here give their XP again, one and a half times."]],
	"lamp": [["Steel lamp", 47, {"steel_bar": 2, "maple_plank": 1}, "It's easier to read the names. Each lamp adds a quarter."], ["Golden lamp", 66, {"gold_bar": 3, "yew_plank": 2}, "Easier still. Each one adds a half."]],
	"clock": [["Long-case clock", 82, {"elder_plank": 5, "bellmetal_bar": 1, "gold_bar": 2}, "Sit by it for as long as you like, and get up at whatever hour you want."]],
	"gramophone": [["Foxglove gramophone", 88, {"kingswood_plank": 4, "gold_bar": 3}, "Plays any tune you've heard, whenever you're at home."]],
	"telescope": [["Brass telescope", 94, {"laurel_plank": 3, "glass_orb": 2, "gold_bar": 3}, "See what's going on a long way off: Big Ones, Dolly, the weather, and any tree that wants something."]],
	"garden": [["Flower bed", 10, {"normal_plank": 4, "compost": 1}, "Tend it now and then for Growing XP."], ["Lily pond", 36, {"stone_brick": 10, "bucket_water": 2}, "Fills buckets and vials. Newts love it."], ["Marble fountain", 70, {"stone_brick": 16, "gold_bar": 2, "bucket_water": 4}, "Drink from it to restore your stats."]]}
const USES := {"chair": ["Sit-in"], "bookcase": ["Read"], "trophy": ["Admire"], "fireplace": ["Cook"], "stove": ["Cook"], "sink": ["Fill"], "larder": ["Take-food"], "tools": ["Take-tool"], "anvil": ["Smith"], "wheel": ["Spin"], "bed": ["Sleep-in"], "wardrobe": ["Change-clothes"], "strongbox": ["Bank"], "globe": ["Study"], "portal": ["Enter"], "altar": ["Pray-at", "Read-names"], "lamp": ["Light-lamp"], "clock": ["Wait"], "gramophone": ["Wind-up"], "telescope": ["Look-through"], "garden": []}
const STATIONS := {"fireplace": "fire", "stove": "range", "anvil": "anvil", "wheel": "spinning_wheel"}
const BASIC_TOOLS := ["hammer", "saw", "knife", "chisel", "tinderbox"]
const MORE_TOOLS := ["needle", "shears", "rake", "spade", "seed_dibber", "butterfly_net", "net"]

static func fresh() -> Dictionary: return {"rooms": [], "built": {}, "used": {}, "at": {}}
static func owned(room: String) -> bool: return room in Game.house.rooms or (room == "garden" and "parlour" in Game.house.rooms)
static func tier(pid: String) -> int: return int(Game.house.built.get(pid, 0))
static func model(kind: String, t: int) -> String:
	return "f_%s_%d" % [kind, t] if t > 0 else ""

static func xp_of(needs: Dictionary) -> float:
	var t := 0.0
	for i: String in needs: t += float(MAT_XP.get(i, 0.0)) * int(needs[i])
	return t

## Right-click options for a building spot.
static func options(o: WorldObject) -> Array:
	var k: String = o.data.kind
	var t := tier(o.data.pid)
	if t == 0: return []
	var l: Array = USES[k].duplicate()
	if k == "garden": l = [["Tend"], ["Fill"], ["Drink-from"]][t - 1].duplicate()
	if k == "sink" and t == 2: l.append("Wash-herbs")
	if t < BUILDS[k].size(): l.append("Upgrade")
	l.append_array(["Move", "Remove"])
	return l

static func spot_name(o: WorldObject) -> String: return named(o.data.pid)
static func named(pid: String) -> String:
	var k: String = SPOTS[pid][0]
	if tier(pid) == 0 and pid in ["lamp_2", "garden_2"]: return "Second lamp" if k == "lamp" else "Something else for the garden"
	return String(BUILDS[k][tier(pid) - 1][0]) if tier(pid) > 0 else {"garden": "Something for the garden", "tools": "Tool rack", "wheel": "Spinning wheel", "stove": "Range", "globe": "Globe"}.get(k, k.capitalize())
static func object(pid: String) -> WorldObject:
	for o: WorldObject in Game.world.of("house_spot"): if o.data.pid == pid: return o
	return null

# ---------------------------------------------------------------- where things are
static func place_of(pid: String) -> Array: return Game.house.at.get(pid, [SPOTS[pid][1], SPOTS[pid][2], SPOTS[pid][3]])
static func size_of(pid: String, rot: int) -> Vector2i:
	var s: Array = SIZES.get(SPOTS[pid][0], [1, 1])
	return Vector2i(s[1], s[0]) if rot % 2 == 1 else Vector2i(s[0], s[1])
static func tiles(pid: String, x: int, z: int, rot: int) -> Array:
	var sz := size_of(pid, rot)
	var l: Array = []
	for j in sz.y: for i in sz.x: l.append(Vector2i(x + i, z + j))
	return l
static func room_at(t: Vector2i) -> String:
	for r: String in AT: if (AT[r] as Rect2i).has_point(t) and owned(r): return r
	return ""

## Every tile that has something standing on it, except one thing.
static func taken(but := "") -> Dictionary:
	var out := {}
	for p: String in SPOTS:
		if p == but or tier(p) == 0: continue
		var q := place_of(p)
		for t: Vector2i in tiles(p, q[0], q[1], q[2]): out[t] = p
	return out

## Why something can't go somewhere, or "" if it can.
static func fits(pid: String, x: int, z: int, rot: int) -> String:
	var mine := tiles(pid, x, z, rot)
	var room := room_at(mine[0])
	if room == "": return "That isn't in your house."
	if not mine.all(func(t: Vector2i) -> bool: return room_at(t) == room): return "There's a wall in the way."
	if (SPOTS[pid][0] == "garden") != (room == "garden"): return "That goes outside." if SPOTS[pid][0] == "garden" else "It'd get rained on."
	# A picture has to hang on something.
	if SPOTS[pid][0] == "trophy":
		var a: Rect2i = AT[room]
		if not [z == a.position.y, x == a.position.x, z == a.end.y - 1, x == a.end.x - 1][rot]: return "It wants a wall behind it."
	var full := taken(pid)
	for t: Vector2i in mine:
		if full.has(t): return "There's something there already."
		if t in CLEAR or WAYS.any(func(w: Array) -> bool: return t in w): return "You'd never get past it."
	for t: Vector2i in mine: full[t] = pid
	# Everybody still has to be able to get to everything.
	var seen := {Vector2i(70, 41): true}
	var next: Array = [Vector2i(70, 41)]
	while not next.is_empty():
		var t: Vector2i = next.pop_back()
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var u := t + d
			if seen.has(u) or full.has(u) or room_at(u) == "": continue
			if room_at(u) != room_at(t) and not WAYS.any(func(w: Array) -> bool: return (w[0] == t and w[1] == u) or (w[0] == u and w[1] == t)): continue
			seen[u] = true
			next.append(u)
	for w: Array in WAYS: for t: Vector2i in w: if room_at(t) != "" and not seen.has(t): return "Nobody could get past it."
	for p: String in SPOTS:
		if tier(p) == 0 and p != pid: continue
		var q: Array = place_of(p) if p != pid else [x, z, rot]
		var ok := false
		for t: Vector2i in tiles(p, q[0], q[1], q[2]): for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: if seen.has(t + d) and room_at(t + d) == room_at(t): ok = true
		if not ok: return "Nobody could reach the %s." % named(p).to_lower() if p != pid else "Nobody could reach it there."
	return ""

## The first place that something fits, starting with where it usually goes: [x, z, facing], or [] if there's no room anywhere.
static func somewhere(pid: String) -> Array:
	var q := place_of(pid)
	if fits(pid, q[0], q[1], q[2]) == "": return q
	for r: String in [SPOTS[pid][4]] + AT.keys():
		var a: Rect2i = AT[r]
		for turn in 4: for z in range(a.position.y, a.end.y): for x in range(a.position.x, a.end.x): if fits(pid, x, z, turn) == "": return [x, z, turn]
	return []

static func put(pid: String, x: int, z: int, rot: int) -> bool:
	var no := fits(pid, x, z, rot)
	if no != "": Game.say(no); return false
	Game.house.at[pid] = [x, z, rot]
	refresh()
	Sfx.play("putdown", 0.9)
	_corners()
	return true

# ---------------------------------------------------------------- corners
## Things that belong together: what it's called, what it takes, and what it does. They have to be within a step or two of each other.
const CORNERS := {
	"reading": ["A reading corner", ["chair", "bookcase", "fireplace"], "Sitting down mends you, too."], "kitchen": ["A proper kitchen", ["stove", "sink", "larder"], "Nothing you cook at home burns."],
	"work": ["The working end", ["anvil", "tools", "wheel"], "Things made here teach a tenth more."], "bed": ["Somebody's bedroom", ["bed", "wardrobe", "strongbox"], "Sleeping gives you 5 Heart over what you can hold."],
	"quiet": ["The quiet end", ["altar", "lamp_1", "lamp_2"], "Names read out here are worth a quarter more."], "map": ["The captain's corner", ["globe", "portal", "trophy"], "The globe lifts Seafaring by 4, not 2."],
	"lookout": ["The lookout", ["telescope", "clock", "globe"], "Noticing things teaches a tenth more, wherever you are."]}

static func _apart(a: String, b: String) -> int:
	var n := 99
	var p := place_of(a)
	var q := place_of(b)
	for t: Vector2i in tiles(a, p[0], p[1], p[2]): for u: Vector2i in tiles(b, q[0], q[1], q[2]): n = mini(n, maxi(absi(t.x - u.x), absi(t.y - u.y)))
	return n
static func corner(id: String) -> bool:
	var l: Array = CORNERS[id][1]
	if l.any(func(p: String) -> bool: return tier(p) == 0): return false
	var near := func(a: String, b: String) -> bool: return _apart(a, b) <= 2 and room_at(Vector2i(place_of(a)[0], place_of(a)[1])) == room_at(Vector2i(place_of(b)[0], place_of(b)[1]))
	return int(near.call(l[0], l[1])) + int(near.call(l[1], l[2])) + int(near.call(l[0], l[2])) >= 2

static func _corners() -> void:
	for id: String in CORNERS:
		if not corner(id) or Game.flags.get("corners", {}).has(id): continue
		if not Game.flags.has("corners"): Game.flags["corners"] = {}
		Game.flags.corners[id] = true
		Game.add_xp("construction", 250.0)
		Game.say("%s! %s" % [CORNERS[id][0], CORNERS[id][2]], Color("#7f0000"))
		Sfx.jingle("task_done")

# ---------------------------------------------------------------- what is there
static var _shut := {}
## Makes the objects match the saved house. Called when a game starts and after every change.
static func refresh() -> void:
	if _shut.is_empty(): for p: String in SPOTS: for t: Vector2i in tiles(p, SPOTS[p][1], SPOTS[p][2], SPOTS[p][3]): _shut[t] = true
	var full := taken()
	for t: Vector2i in _shut.keys(): if not full.has(t): Game.world.set_open(t, true); _shut.erase(t)
	for o: WorldObject in Game.world.objects.duplicate():
		if o.id == "house_spot":
			var t := tier(o.data.pid)
			var q := place_of(o.data.pid)
			if t > 0: Game.world.move_object(o, Vector2i(q[0], q[1]), q[2])
			o.visible = t > 0 and owned(o.data.room)
			o.def.station = STATIONS.get(o.data.kind, "") if t > 0 else ""
			o.set_model(model(o.data.kind, t))
		elif o.id == "house_door":
			o.visible = not owned(o.data.room)
			Game.world.set_open(o.tile, not o.visible)
	for t: Vector2i in full: _shut[t] = true; Game.world.set_open(t, false)
	if Game.player != null:
		for p: String in SPOTS: if tier(p) > 0 and Game.player.tile in full and full[Game.player.tile] == p: Game.world._step_out(object(p))
	Game.world.refresh_conditions()

## How many times as long something takes, for somebody who isn't good enough at it yet, or -1 if there is no point.
static func slow(level: int) -> float:
	var short := level - Game.lvl("construction")
	return 1.0 if short <= 0 else (pow(2.0, short / 8.0) if short <= 25 else -1.0)

static func _tools() -> bool:
	for tool: String in ["hammer", "saw"]: if not Game.has_tool(tool): Game.say("You need a %s for that. Bram sells them at the Timber Yard." % tool); return false
	return true

static func _spend(needs: Dictionary) -> void:
	for i: String in needs:
		Game.remove_item(i, needs[i])
		if i in ["bucket_water", "compost"]: Game.give("bucket", needs[i] if i == "bucket_water" else 1)

static func wants(needs: Dictionary) -> String:
	var l: Array = needs.keys().map(func(i: String) -> String: return Count.items(i, int(needs[i])))
	return ", ".join(l.slice(0, -1)) + (" and " if l.size() > 1 else "") + (l[-1] if not l.is_empty() else "")

## The front door is bought. Every other way through is made.
static func buy(room: String) -> void:
	if owned(room): return
	if room == "parlour":
		Game.hud.choose("Buy this house for %s coins?" % Ui.commas(PRICE), ["Yes.", "No."], func(i: int) -> void:
			if i != 0: return
			if not Game.remove_item("coins", PRICE): Game.say("You need %s coins for that." % Ui.commas(PRICE)); return
			_open("parlour", "The house is yours! There are plans on a board by the front door."))
		return
	if not owned("parlour"): Game.say("You need to buy the house first."); return
	var r: Array = ROOMS[room]
	var hard := slow(r[0])
	if hard < 0.0: Actions.need("construction", r[0], "knock through to the %s" % room); return
	Game.hud.choose("There's a %s behind here. It wants %s, to keep the ceiling where it is." % [room, wants(r[1])], ["Knock it through", "Not now"], func(i: int) -> void:
		if i != 0 or not _tools(): return
		var miss := missing(r[1])
		if not miss.is_empty(): Game.say("You still need: %s." % ", ".join(miss)); return
		var p: Player = Game.player
		p.stop()
		p.model.hold("hammer", "")
		var blows := [6]
		p.start("smith", roundi(2 * hard), func() -> bool:
			if owned(room) or not missing(r[1]).is_empty(): return Actions._end_gather()
			blows[0] -= 1
			Sfx.play("chop" if blows[0] % 2 else "smith", 0.8)
			Game.world.burst(p.position + p.model.basis.z * 0.8 + Vector3(0, 1.2, 0), Color("#d8c8a8"), 8)
			if blows[0] > 0: return true
			_spend(r[1])
			Game.add_xp("construction", xp_of(r[1]) + 20.0 + 10.0 * int(r[0]))
			_open(room, "Through! It's a %s. It's mostly dust." % room)
			return Actions._end_gather()))

static func _open(room: String, words: String) -> void:
	Game.house.rooms.append(room)
	Game.note("room", room)
	if room == "parlour": Game.add_xp("construction", 30.0)
	refresh()
	Sfx.play("saw")
	Game.world.burst(Game.player.position + Vector3(0, 1.4, 0), Color("#c99a5a"))
	Game.say(words, Color("#7f0000"))

static func missing(needs: Dictionary) -> Array:
	var l: Array = []
	for i: String in needs: if not Game.has(i, needs[i]): l.append(Count.items(i, int(needs[i])))
	return l

static func build(o: WorldObject, t: int) -> void:
	var pid: String = o.data.pid
	var b: Array = BUILDS[o.data.kind][t - 1]
	var p: Player = Game.player
	if tier(pid) == t or not owned("parlour"): return
	if room_at(p.tile) == "": Game.say("Do that at home. Nobody wants to carry it."); return
	var hard := slow(b[1])
	if hard < 0.0: Actions.need("construction", b[1], "build that"); return
	if not _tools(): return
	var miss := missing(b[2])
	if not miss.is_empty(): Game.say("You still need: %s." % ", ".join(miss)); return
	if tier(pid) == 0 and somewhere(pid).is_empty(): Game.say("There's no room for it anywhere. Move something, or knock through to another room."); return
	p.stop()
	p.model.hold("hammer", "")
	if hard > 1.0: Game.say("You're not sure about this one. It'll take about %d seconds." % roundi(3 * hard * DB.TICK))
	p.start("smith", roundi(3 * hard), func() -> bool:
		if not missing(b[2]).is_empty() or tier(pid) == t: return Actions._end_gather()
		var is_new := tier(pid) == 0
		var kept := Knacks.lucky("construction")
		if kept: Game.say("Measure Twice: you find you already had the pieces.")
		else: _spend(b[2])
		if is_new:
			var q := somewhere(pid)
			if q.is_empty(): return Actions._end_gather()
			Game.house.at[pid] = q
		Game.house.built[pid] = t
		refresh()
		Game.add_xp("construction", xp_of(b[2]))
		Game.event("build")
		Game.note("build", "f_%s_%d" % [o.data.kind, t])
		Sfx.play("smith", 0.7)
		Game.say("You make %s.%s" % [Count.many(1, String(b[0]).to_lower()), " Where do you want it?" if is_new else ""])
		_corners()
		if is_new and DisplayServer.get_name() != "headless": Game.world.later(1, func() -> void: Placing.begin(pid))
		return Actions._end_gather())

static func remove(o: WorldObject) -> void:
	Game.hud.choose("Take the %s apart? You won't get the pieces back. You could always move it." % spot_name(o).to_lower(), ["Take it apart", "Keep it"], func(i: int) -> void:
		if i != 0: return
		Game.house.built.erase(o.data.pid)
		Game.house.at.erase(o.data.pid)
		refresh()
		Sfx.play("chop")
		Game.player.model.play("slash", 0.6)
		Game.say("You take it apart."))

## Things that can only be used every few minutes. Returns the seconds left, or 0 if ready.
static func wait_left(pid: String, secs: float) -> int: return maxi(0, ceili(secs - (Game.clock - float(Game.house.used.get(pid, -100000.0)))))

static func use(o: WorldObject, opt: String) -> void:
	var p: Player = Game.player
	var pid: String = o.data.pid
	var t := tier(pid)
	if not opt in options(o): return
	p.face_target = o
	match opt:
		"Upgrade": Game.hud.open_build(o)
		"Move": Placing.begin(pid)
		"Remove": remove(o)
		"Sit-in":
			Game.say("You take the weight off your feet.")
			p.start("", 1, func() -> bool:
				Game.energy = minf(100.0, Game.energy + [2.0, 4.0, 8.0, 100.0][t - 1])
				if corner("reading"): Game.heal(3)
				if Game.energy >= 100.0 and (Game.hp >= Game.max_hp() or not corner("reading")): Game.say("You feel fully rested."); return false
				return true)
		"Read": read(t)
		"Admire":
			Game.boost("hunter", [1, 2, 4][t - 1])
			Game.say("You remember the chase. Your senses sharpen.")
		"Wash-herbs": wash()
		"Take-food":
			var w := wait_left(pid, 300.0)
			if w > 0: Game.say("The larder is empty. It'll be full again in %d seconds." % w); return
			for i: String in ["flour", "bucket_milk", "egg", "potato"]: Game.give(i, t)
			Game.house.used[pid] = Game.clock
			p.model.play("use", 0.6)
			Sfx.play("pickup")
			Game.say("You take some supplies from the larder.")
		"Take-tool": tools(t)
		"Sleep-in":
			Game.hud.fade()
			p.busy = 3
			Game.hp = maxi(Game.hp, Game.max_hp() + (5 if t == 3 else 0) + (5 if corner("bed") else 0))
			Game.energy = 100.0
			if t >= 2: Game.prayer_points = maxf(Game.prayer_points, Game.lvl("prayer"))
			if t == 3: for s: String in DB.SKILLS: Game.boosts[s] = maxi(0, int(Game.boosts[s]))
			Sfx.play("prayer", 0.5)
			Game.stats_changed.emit()
			Game.say("You wake up feeling like new.")
		"Change-clothes": Game.hud.open_wardrobe()
		"Study":
			Game.boost("sailing", 4 if corner("map") else 2)
			var left: Array = []
			for c: Array in Sea.CHARTS: if not c[0] in Game.boat.chart: left.append(c)
			if left.is_empty(): Game.say("Every corner of the globe is filled in. You drew it yourself!")
			else:
				var z: Array = Sea.zone(left[0][1], left[0][2])
				Game.say("You trace a blank patch in the %s. (%d of %d spots charted)" % [z[0], Game.boat.chart.size(), Sea.CHARTS.size()])
			Game.hud.windows.open_map("sea")
		"Enter": portal(t)
		"Read-names": Graves.read_out()
		"Light-lamp": Game.say("The lamp burns steadily. By this light, a name read out at your altar gives %d%% of its XP again." % roundi((altar_power() - 1.0) * 100.0))
		"Wait": wait()
		"Wind-up": Game.hud.windows.open_records()
		"Look-through": look_through(pid)
		"Tend":
			var w := wait_left(pid, 300.0)
			if w > 0: Game.say("The flowers look happy. They'll need you again in %d seconds." % w); return
			Game.house.used[pid] = Game.clock
			p.model.play("bend", 0.8)
			Game.add_xp("farming", 40.0 + Game.lvl("farming") * 4.0)
			Game.say("You water the flowers and pull a few weeds.")
		"Drink-from":
			for s: String in DB.SKILLS: Game.boosts[s] = maxi(0, int(Game.boosts[s]))
			Game.energy = 100.0
			Game.restore_prayer(99)
			p.model.play("eat", 0.6)
			Sfx.play("drink")
			Game.stats_changed.emit()
			Game.say("The water is cold and clear. You feel wonderful.")

const HOURS := [["First light", 0.03], ["Midday", 0.26], ["Late afternoon", 0.48], ["Dusk", 0.60], ["Night", 0.84]]
static func wait() -> void:
	Game.hud.choose("It ticks as if it had nothing else to do. Sit here until when?", HOURS.map(func(h: Array) -> String: return h[0]) + ["Never mind"], func(i: int) -> void:
		if i >= HOURS.size(): return
		var by := fposmod(float(HOURS[i][1]) - Hours.real(), 1.0)
		await Scene.fade_out(0.6)
		Game.flags["waited"] = fposmod(float(Game.flags.get("waited", 0.0)) + by, 1.0)
		Sfx.play("bell")
		await Scene.fade_in(0.8)
		Game.say("The clock clears its throat, and strikes. It's %s." % Hours.title().to_lower()))

## What the gramophone is playing, for as long as the player is at home. World asks.
static func tune() -> String:
	if tier("gramophone") == 0 or not Game.flags.has("gramophone") or Game.aboard or Game.world.in_depths or room_at(Game.player.tile) == "": return ""
	return Game.flags.gramophone

## Puts a record on, or takes it off again.
static func play(id: String) -> void:
	Sfx.play("click")
	if id == "": Game.flags.erase("gramophone"); Game.say("You lift the needle. The house listens to itself."); return
	Game.flags["gramophone"] = id
	Sfx.mode = "area"
	Game.say("\"%s\". It crackles, and then it remembers how it goes." % Sfx.TRACKS[id][0], Color("#5a3a7a"))

static func look_through(pid: String) -> void:
	var out: Array = []
	var minutes := func(s: float) -> String: return "about %d minute%s" % [maxi(1, ceili(s / 60.0)), "" if s <= 60.0 else "s"]
	var big := Packs.named("giants")
	if big != null:
		if big._now != "": out.append("There's a crowd at %s, and %s in the middle of it." % [big.BIG[big._now].place, Count.beasts(big._now, 1)])
		else: out.append("Hattie Bellows is asleep with her mouth open. She'll be shouting about something in %s." % minutes.call(maxf(1.0, float(Game.flags.get("gi_next", Game.clock)) - Game.clock)))
	var run := Packs.named("runaway")
	if run != null:
		if run.on(): out.append("Dolly's off! She's on the road to %s." % run.R.WAYS[run.r.k].to)
		else: out.append("Dolly is on her hook, thinking about it. You'd give her %s." % minutes.call(maxf(1.0, float(Game.flags.get("ra_next", Game.clock)) - Game.clock)))
	var sky := Weather.ahead(3)
	var turns: Array = []
	for k: String in sky: if turns.is_empty() or turns[-1] != k: turns.append(k)
	if turns.size() == 1: out.append("There's more of the same coming over the hill." if turns[0] == Weather.now() else "Coming over the hill: %s, and plenty of it." % String(Weather.KINDS[turns[0]][0]).to_lower())
	elif not turns.is_empty(): out.append("Coming over the hill: %s." % ", then ".join(turns.map(func(k: String) -> String: return String(Weather.KINDS[k][0]).to_lower())))
	var asking: Array = Game.world.objects.filter(func(o: WorldObject) -> bool: return o.id in ["tr_plot_timber", "tr_plot_fruit"] and Advice.Grow.want(o) != "")
	if not asking.is_empty(): out.append("%s could do with some company." % " and ".join([", ".join(asking.slice(0, -1).map(func(o: WorldObject) -> String: return Advice.Grow.called(o))), Advice.Grow.called(asking[-1])] if asking.size() > 1 else [Advice.Grow.called(asking[0])]))
	if wait_left(pid, 300.0) <= 0:
		Game.house.used[pid] = Game.clock
		Game.add_xp("noticing", 60.0 + Game.lvl("noticing") * 9.0)
	Game.note("telescope")
	Game.hud.windows.open_book("Through the telescope", "\n\n".join(out))

static func altar_power() -> float:
	var t := tier("altar")
	if t == 0: return 1.0
	return [1.5, 2.0, 2.5][t - 1] + 0.25 * tier("lamp_1") + 0.25 * tier("lamp_2") + (0.25 if corner("quiet") else 0.0)

static func wash() -> void:
	var n := 0
	for i in Game.INV_SIZE:
		var s = Game.inv[i]
		if s == null or not String(s.id).begins_with("grimy_"): continue
		if Actions.clean_herb(i, true): n += 1
	Game.say("You wash %d herbs." % n if n > 0 else "You have no muddy herbs you can clean.")
	if n > 0: Sfx.play("splash", 0.6)

static func tools(t: int) -> void:
	var l: Array = []
	for i: String in BASIC_TOOLS + (MORE_TOOLS if t == 2 else []): if not Game.has_tool(i): l.append(i)
	if l.is_empty(): Game.say("You already have everything on the rack."); return
	Game.hud.pick("Take which tool?", l.map(func(i: String) -> String: return DB.item_name(i)), func(i: int) -> void:
		if Game.free_slots() == 0: Game.no_room(); return
		Game.add_item(l[i])
		Sfx.play("pickup"))

static func portal(t: int) -> void:
	var list: Array = [["Ironback Mine", Vector2i(100, 28)], ["Sable's Camp", Vector2i(43, 74)], ["Saltwhistle Docks", Vector2i(70, 107)], ["Hearthmoor", Vector2i(63, 65)]]
	if t == 2:
		list = list.slice(0, 1) + [list[2]]
		for q: String in Sea.PORTS: if q != "saltwhistle" and Game.lvl("sailing") >= int(Sea.PORTS[q].level): list.append([Sea.PORTS[q].name, Vector2i(Sea.PORTS[q].land[0], Sea.PORTS[q].land[1])])
	var go := func(q: Array) -> void:
		Game.hud.fade()
		Sfx.play("teleport")
		Game.player.teleport(q[1])
		Game.say("You step out at %s." % q[0])
	Game.hud.pick("Where to?", list.map(func(q: Array) -> String: return q[0]), func(i: int) -> void: go.call(list[i]))

static func read(t: int) -> void:
	var books := [["Bram's Guide to Building", "Saw logs into planks at the Timber Yard. Better wood means far more XP per plank, so build with the best you can afford."], ["Boxes and Their Lids", "Put it out close by, sit down, and don't be interesting. You can keep an eye on two things at first, and on more at levels 25, 50 and 75."], ["The Young Mariner", "Trim your sails when a gust blows and you'll fly along. Chart the glowing spots: each one can only be done once."],
		["On Bones and Altars", "Keep a book of everybody you've laid to rest, and read the names out at an altar in your own home. It does them good, and you. Lamps on either side help."], ["Wrecks of the Four Seas", "The Royal wrecks lie in the Cinder Sea. Nobody hauls anything up there without a good grapnel."], ["Sneezers: a Warning", "Don't tickle the sneezer. Don't show the sneezer an onion. Point the sneezer at somebody else."], ["The Hollow King", "He sleeps beneath the graveyard. Some say he only wants his crown to be heavy again."]]
	var n: int = [3, 5, 7][t - 1]
	Game.hud.choose("Choose a book", books.slice(0, n).map(func(b: Array) -> String: return b[0]) if n <= 5 else books.slice(2, 7).map(func(b: Array) -> String: return b[0]), func(i: int) -> void:
		var b: Array = books[i if n <= 5 else i + 2]
		Game.hud.windows.open_book(b[0], b[1]))
