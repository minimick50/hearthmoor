class_name House
extends RefCounted
## Construction: the player's house north of town. Rooms are bought at boarded doorways, furniture is built on marked spots.

## Rooms: level and price. The parlour comes with the house.
const ROOMS := {"parlour": [1, 1000], "garden": [1, 0], "kitchen": [5, 1000], "workshop": [15, 5000], "bedroom": [20, 7500], "study": [35, 15000], "chapel": [45, 30000]}
## Boarded doorways: room, x, z, facing (0 south, 1 east, 3 west).
const DOORS := [["parlour", 70, 39, 0], ["kitchen", 70, 34, 0], ["bedroom", 68, 37, 1], ["study", 73, 37, 3], ["workshop", 68, 32, 1], ["chapel", 73, 32, 3]]
## Building spots: kind, x, z, facing, room.
const SPOTS := {
	"chair": ["chair", 72, 39, 3, "parlour"], "bookcase": ["bookcase", 69, 35, 0, "parlour"], "trophy": ["trophy", 71, 35, 0, "parlour"], "fireplace": ["fireplace", 72, 35, 0, "parlour"],
	"stove": ["stove", 69, 30, 0, "kitchen"], "sink": ["sink", 70, 30, 0, "kitchen"], "larder": ["larder", 72, 30, 0, "kitchen"],
	"tools": ["tools", 65, 30, 0, "workshop"], "anvil": ["anvil", 67, 30, 0, "workshop"], "wheel": ["wheel", 65, 34, 1, "workshop"],
	"bed": ["bed", 65, 35, 0, "bedroom"], "wardrobe": ["wardrobe", 66, 35, 0, "bedroom"], "strongbox": ["strongbox", 67, 35, 0, "bedroom"],
	"globe": ["globe", 74, 35, 0, "study"], "portal": ["portal", 76, 35, 0, "study"],
	"altar": ["altar", 74, 30, 0, "chapel"], "lamp_1": ["lamp", 73, 30, 0, "chapel"], "lamp_2": ["lamp", 76, 30, 0, "chapel"],
	"garden_1": ["garden", 66, 41, 0, "garden"], "garden_2": ["garden", 74, 41, 0, "garden"]}
const SIZES := {"altar": [2, 1], "bed": [1, 2], "garden": [2, 2]}
## Plank XP. Other materials add a little.
const MAT_XP := {"kingswood_plank": 205.0, "laurel_plank": 270.0, "normal_plank": 29.0, "oak_plank": 60.0, "willow_plank": 75.0, "maple_plank": 100.0, "yew_plank": 125.0, "elder_plank": 160.0, "cloth": 15.0, "stone_brick": 12.0, "iron_bar": 15.0, "steel_bar": 25.0, "gold_bar": 60.0, "cobalt_bar": 50.0, "stoat_fur": 30.0, "badger_fur": 60.0, "lynx_fur": 120.0}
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
	"altar": [["Oak altar", 45, {"oak_plank": 5, "cloth": 2}, "Light your candle here, or offer bones for 1.5 times the XP."], ["Stone altar", 58, {"stone_brick": 12, "cloth": 3, "yew_plank": 2}, "Bones offered here give twice the XP."], ["Gilded altar", 75, {"stone_brick": 12, "gold_bar": 6, "elder_plank": 3, "cloth": 4}, "Bones offered here give 2.5 times the XP."]],
	"lamp": [["Steel lamp", 47, {"steel_bar": 2, "maple_plank": 1}, "Each lamp adds to your altar's power."], ["Golden lamp", 66, {"gold_bar": 3, "yew_plank": 2}, "Adds even more to your altar's power."]],
	"garden": [["Flower bed", 10, {"normal_plank": 4, "compost": 1}, "Tend it now and then for Growing XP."], ["Lily pond", 36, {"stone_brick": 10, "bucket_water": 2}, "Fills buckets and vials. Newts love it."], ["Marble fountain", 70, {"stone_brick": 16, "gold_bar": 2, "bucket_water": 4}, "Drink from it to restore your stats."]]}
const USES := {"chair": ["Sit-in"], "bookcase": ["Read"], "trophy": ["Admire"], "fireplace": ["Cook"], "stove": ["Cook"], "sink": ["Fill"], "larder": ["Take-food"], "tools": ["Take-tool"], "anvil": ["Smith"], "wheel": ["Spin"], "bed": ["Sleep-in"], "wardrobe": ["Change-clothes"], "strongbox": ["Bank"], "globe": ["Study"], "portal": ["Enter"], "altar": ["Pray-at"], "lamp": ["Light-lamp"], "garden": []}
const STATIONS := {"fireplace": "fire", "stove": "range", "anvil": "anvil", "wheel": "spinning_wheel"}
const BASIC_TOOLS := ["hammer", "saw", "knife", "chisel", "tinderbox"]
const MORE_TOOLS := ["needle", "shears", "rake", "spade", "seed_dibber", "butterfly_net", "net"]

static func fresh() -> Dictionary: return {"rooms": [], "built": {}, "used": {}}
static func owned(room: String) -> bool: return room in Game.house.rooms or (room == "garden" and "parlour" in Game.house.rooms)
static func tier(pid: String) -> int: return int(Game.house.built.get(pid, 0))
static func model(kind: String, t: int) -> String:
	var s: Array = SIZES.get(kind, [1, 1])
	return "f_%s_%d" % [kind, t] if t > 0 else "spot_%dx%d" % [s[0], s[1]]

static func xp_of(needs: Dictionary) -> float:
	var t := 0.0
	for i: String in needs: t += float(MAT_XP.get(i, 0.0)) * int(needs[i])
	return t

## Right-click options for a building spot.
static func options(o: WorldObject) -> Array:
	var k: String = o.data.kind
	var t := tier(o.data.pid)
	if t == 0: return ["Build"]
	var l: Array = USES[k].duplicate()
	if k == "garden": l = [["Tend"], ["Fill"], ["Drink-from"]][t - 1].duplicate()
	if k == "sink" and t == 2: l.append("Wash-herbs")
	if t < BUILDS[k].size(): l.append("Upgrade")
	l.append("Remove")
	return l

static func spot_name(o: WorldObject) -> String:
	var t := tier(o.data.pid)
	return String(BUILDS[o.data.kind][t - 1][0]) if t > 0 else {"garden": "Garden", "tools": "Tool rack", "wheel": "Spinning wheel", "stove": "Range", "lamp": "Lamp", "globe": "Globe"}.get(o.data.kind, String(o.data.kind).capitalize()) + " space"

## Makes the objects match the saved house. Called when a game starts and after every change.
static func refresh() -> void:
	for o: WorldObject in Game.world.objects.duplicate():
		if o.id == "house_spot":
			o.visible = owned(o.data.room)
			o.def.station = STATIONS.get(o.data.kind, "") if tier(o.data.pid) > 0 else ""
			o.set_model(model(o.data.kind, tier(o.data.pid)))
		elif o.id == "house_door":
			o.visible = not owned(o.data.room)
			Game.world.set_open(o.tile, not o.visible)

static func buy(room: String) -> void:
	if owned(room): return
	var r: Array = ROOMS[room]
	if room != "parlour" and not owned("parlour"): Game.say("You need to buy the house first."); return
	if not Actions.need("construction", r[0], "add this room"): return
	var text := "Buy this house for %s coins?" % Ui.commas(r[1]) if room == "parlour" else "Add a %s for %s coins?" % [room, Ui.commas(r[1])]
	Game.hud.choose(text, ["Yes.", "No."], func(i: int) -> void:
		if i != 0: return
		if not Game.remove_item("coins", r[1]): Game.say("You need %s coins for that." % Ui.commas(r[1])); return
		Game.house.rooms.append(room)
		Game.note("room", room)
		Game.add_xp("construction", 20.0 + 10.0 * int(r[0]))
		refresh()
		Sfx.play("saw")
		Game.world.burst(Game.player.position + Vector3(0, 1.4, 0), Color("#c99a5a"))
		Game.say("The house is yours! Look for the blue building spots inside." if room == "parlour" else "You open up the %s." % room, Color("#7f0000")))

static func missing(needs: Dictionary) -> Array:
	var l: Array = []
	for i: String in needs: if not Game.has(i, needs[i]): l.append(Count.items(i, int(needs[i])))
	return l

static func build(o: WorldObject, t: int) -> void:
	var b: Array = BUILDS[o.data.kind][t - 1]
	var p: Player = Game.player
	if not owned(o.data.room) or tier(o.data.pid) == t: return
	if not Actions.need("construction", b[1], "build that"): return
	for tool: String in ["hammer", "saw"]: if not Game.has_tool(tool): Game.say("You need a %s to build. Bram sells them at the Timber Yard." % tool); return
	var miss := missing(b[2])
	if not miss.is_empty(): Game.say("You still need: %s." % ", ".join(miss)); return
	p.stop()
	p.face_target = o
	p.model.hold("hammer", "")
	p.start("smith", 3, func() -> bool:
		if not missing(b[2]).is_empty() or tier(o.data.pid) == t: return Actions._end_gather()
		var kept := Knacks.lucky("construction")
		if kept: Game.say("Measure Twice: you find you already had the pieces.")
		for i: String in ({} if kept else b[2]):
			Game.remove_item(i, b[2][i])
			if i == "bucket_water": Game.give("bucket", b[2][i])
			if i == "compost": Game.give("bucket")
		Game.house.built[o.data.pid] = t
		refresh()
		Game.add_xp("construction", xp_of(b[2]))
		Game.event("build")
		Game.note("build", "f_%s_%d" % [o.data.kind, t])
		Sfx.play("smith", 0.7)
		Game.say("You build a %s." % String(b[0]).to_lower())
		return Actions._end_gather())

static func remove(o: WorldObject) -> void:
	Game.hud.choose("Remove the %s? You won't get the materials back." % spot_name(o).to_lower(), ["Yes, remove it.", "No, keep it."], func(i: int) -> void:
		if i != 0: return
		Game.house.built.erase(o.data.pid)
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
		"Build", "Upgrade": Game.hud.open_build(o)
		"Remove": remove(o)
		"Sit-in":
			Game.say("You take the weight off your feet.")
			p.start("", 1, func() -> bool:
				Game.energy = minf(100.0, Game.energy + [2.0, 4.0, 8.0, 100.0][t - 1])
				if Game.energy >= 100.0: Game.say("You feel fully rested."); return false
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
			Game.hp = maxi(Game.hp, Game.max_hp() + (5 if t == 3 else 0))
			Game.energy = 100.0
			if t >= 2: Game.prayer_points = maxf(Game.prayer_points, Game.lvl("prayer"))
			if t == 3: for s: String in DB.SKILLS: Game.boosts[s] = maxi(0, int(Game.boosts[s]))
			Sfx.play("prayer", 0.5)
			Game.stats_changed.emit()
			Game.say("You wake up feeling like new.")
		"Change-clothes": Game.hud.open_wardrobe()
		"Study":
			Game.boost("sailing", 2)
			var left: Array = []
			for c: Array in Sea.CHARTS: if not c[0] in Game.boat.chart: left.append(c)
			if left.is_empty(): Game.say("Every corner of the globe is filled in. You drew it yourself!")
			else:
				var z: Array = Sea.zone(left[0][1], left[0][2])
				Game.say("You trace a blank patch in the %s. (%d of %d spots charted)" % [z[0], Game.boat.chart.size(), Sea.CHARTS.size()])
			Game.hud.windows.open_map("sea")
		"Enter": portal(t)
		"Light-lamp": Game.say("The lamp burns steadily. Bones offered at your altar now give %s times the XP." % str(altar_power()))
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

static func altar_power() -> float:
	var t := tier("altar")
	if t == 0: return 1.0
	return [1.5, 2.0, 2.5][t - 1] + 0.25 * tier("lamp_1") + 0.25 * tier("lamp_2")

static func offer(id: String) -> void:
	var p: Player = Game.player
	Game.say("You lay the bones on the altar.")
	p.start("pray", 3, func() -> bool:
		if not Game.has(id) or tier("altar") == 0: return false
		Game.remove_item(id)
		Game.add_xp("prayer", float(DB.BONES[id]) * altar_power())
		Game.event("bury")
		Game.note("bury", id)
		Sfx.play("prayer", 0.5)
		return Game.has(id), 1)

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
		["On Bones and Altars", "Bones offered at an altar in the home are worth more than bones in the ground. Lamps on either side help."], ["Wrecks of the Four Seas", "The Royal wrecks lie in the Cinder Sea. Nobody hauls anything up there without a good grapnel."], ["Sneezers: a Warning", "Don't tickle the sneezer. Don't show the sneezer an onion. Point the sneezer at somebody else."], ["The Hollow King", "He sleeps beneath the graveyard. Some say he only wants his crown to be heavy again."]]
	var n: int = [3, 5, 7][t - 1]
	Game.hud.choose("Choose a book", books.slice(0, n).map(func(b: Array) -> String: return b[0]) if n <= 5 else books.slice(2, 7).map(func(b: Array) -> String: return b[0]), func(i: int) -> void:
		var b: Array = books[i if n <= 5 else i + 2]
		Game.hud.windows.open_book(b[0], b[1]))
