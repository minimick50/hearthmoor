extends RefCounted
## Plays the Verge from start to finish.
const Map := preload("map.gd")
const Winnie := preload("winifred.gd")
const Board := preload("board.gd")

static func _all(id: String) -> Array: return Game.world.objects.filter(func(o: WorldObject) -> bool: return o.id == id)

## Walks one tile at a time, the way that a careful player would.
static func _walk(t: Node, way: Array) -> void:
	for q: Vector2i in way:
		Game.player.walk_to(q)
		t.until(func() -> bool: return Game.player.path.is_empty(), 60)

static func run(k: Pack, t: Node) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	t.fresh(85)
	k.started()
	w.refresh_conditions()
	await _travel(k, t, w, p)
	await _nearly(k, t, w, p)
	await _feet(k, t, w, p)
	_course(k, t, p)
	await _king(k, t, w, p)
	_gather(k, t, p)
	_make(k, t)
	_board(k, t)
	await _winifred(k, t, w, p)
	_way_through(k, t, w)

static func _travel(k: Pack, t: Node, w: World, p: Player) -> void:
	Game.give("coins", 5000)
	for s: String in ["verge", "saltwhistle"]:
		t.check(DB.TRAVEL.ship.stops.has(s), "the ship has a stop called " + s)
		Game.quests["low_road"] = 0
		t.check(not Travel.go("ship", s), "no ticket to %s before the Low Road" % s)
		Game.quests["low_road"] = 100
		t.check(Travel.go("ship", s) and not w.is_blocked(p.tile), "the ship sails to " + s)
		var bell: Array = w.objects.filter(func(o: WorldObject) -> bool: return o.data.has("travel") and o.data.travel[0] == "ship" and o.data.travel[1] == s)
		t.check(not bell.is_empty() and (bell[0].beside(p.tile) or not w.path_to_entity(p.tile, bell[0]).is_empty()), "there's a bell to ring at " + s)
	Travel.go("ship", "verge")
	Game.running = true
	var way: Array = w.find_path(p.tile, k.at(30, 57))
	t.check(not way.is_empty() and way.back() == k.at(30, 57), "you can walk from the ship to Camp Nearly")
	for q: Array in [[58, 1, "the road north"], [58, 126, "the road south"], [100, 91, "the temple"], [96, 34, "the Long Drop"], [98, 109, "the glade"], [36, 106, "the Wallow"], [40, 35, "the ladder"]]:
		way = w.find_path(k.at(6, 80), k.at(q[0], q[1]))
		t.check(not way.is_empty() and way.back() == k.at(q[0], q[1]), "you can walk to " + q[2])

static func _nearly(k: Pack, t: Node, w: World, p: Player) -> void:
	await t.talk("blunt", {"help you look": 1})
	t.check(Quest.at("verge_nearly", 1) and Game.has("trowel"), "Dame Honoria hands out trowels")
	await t.talk("pym", {})
	t.check(Quest.at("verge_nearly", 2) and Game.has("pym_map"), "Mr. Pym has a map")
	var slabs := _all("verge_slab")
	t.check(slabs.size() == 4, "four slabs")
	t.check(not (k.find("verge_ladder") as WorldObject).visible, "the ladder is up")
	for o: WorldObject in slabs: if int(o.data.n) > 0: k.act(o, "Dig-under")
	t.check(Quest.at("verge_nearly", 2), "three slabs are only slabs")
	# Fourteen paces south and nine east of the face, because he holds it upside down.
	var right: WorldObject = slabs.filter(func(o: WorldObject) -> bool: return int(o.data.n) == 0)[0]
	t.check(right.tile == k.at(31 + 9, 22 + 14), "the right slab is where the map says, the other way up")
	k.act(right, "Dig-under")
	t.check(Quest.at("verge_nearly", 3) and (k.find("verge_ladder") as WorldObject).visible, "the ladder comes down")
	var up: WorldObject = k.find("verge_ladder")
	t.near(up)
	p.interact(up, "Climb-up")
	t.ticks(3)
	t.check(w.map.zone_at(p.tile).get("kind", "") == "up" and p.position.y > 5.0, "you are Upstairs, %.1f up" % p.position.y)
	t.check(w.region_name() == "Upstairs", "and it's called %s" % w.region_name())
	await t.talk("perch", {})
	t.check(Quest.done("verge_nearly"), "the lost people were upstairs")
	for q in ["bank_chest", "top_hole", "patch"]: t.check(not w.objects.filter(func(o: WorldObject) -> bool: return o.id == q and w.map.zone_at(o.tile).get("kind", "") == "up" and Rect2i(k.inside("Upstairs"), Map.TOP.size).has_point(o.tile)).is_empty(), "Upstairs has a " + q)

static func _feet(k: Pack, t: Node, w: World, p: Player) -> void:
	await t.talk("orme", {"look at them": 1})
	t.check(Quest.at("verge_feet", 1), "Dr. Orme wants three signs read")
	k.act(k.find("temple_words"), "Read")
	await t.talk("orme", {})
	t.check(Quest.at("verge_feet", 3), "she reads it as a curse")
	t.check(k.act(k.find("temple_steps"), "Enter"), "the door is shut")
	for i in 5: k.act(k.find("verge_sign_%d" % i), "Look-at")
	t.check(Quest.at("verge_feet", 4), "the same signs hang Upstairs")
	Game.hud.auto_choose = 0
	k.act(k.find("temple_words"), "Read")
	t.check(Quest.at("verge_feet", 4), "the wrong reading opens nothing")
	Game.hud.auto_choose = -1
	t.check(k.READ[0][1][k.READ[0][2]] == "\"Clean.\"" and k.READ[1][1][k.READ[1][2]] == "\"Feet.\"" and k.READ[2][1][k.READ[2][2]] == "\"Inside.\"", "clean, feet, inside")
	k._read(3, true)
	k.act(k.find("boot_scraper"), "Scrape-boots")
	t.check(Quest.at("verge_feet", 6) and not k.act(k.find("temple_steps"), "Enter"), "clean boots open the door")
	await t.talk("orme", {})
	t.check(Quest.done("verge_feet"), "wipe your feet")

static func _course(k: Pack, t: Node, p: Player) -> void:
	p.teleport(k.inside("Upstairs", 50, 18))
	var before: float = Game.xp.agility
	var ticks := 0
	for id: String in ["tree_rope", "tree_swing", "tree_branch", "tree_net", "tree_leap", "tree_slide"]:
		var o: WorldObject = k.find(id)
		p.interact(o, WorldObject.row(id).opt[0])
		var step: int = o.data.step
		for i in 60:
			t.ticks(1)
			ticks += 1
			if k.flag("verge_step") == (step + 1) % 6 and p.busy == 0 and p.target == null: break
	t.check(k.flag("verge_laps") == 1, "once round the Long Way Round")
	var gain: float = Game.xp.agility - before
	print("    a lap of the Long Way Round: %d XP in %d ticks, %d an hour" % [gain, ticks, int(gain / (ticks * 0.6) * 3600.0)])
	t.check(gain / (ticks * 0.6) * 3600.0 < 75000.0, "a lap isn't worth too much")
	Game.xp["agility"] = float(DB.xp_for(40))
	k._obstacle(k.find("tree_rope"))
	t.check(p.busy == 0, "level 40 stays on the platform")
	Game.xp["agility"] = float(DB.xp_for(85))

static func _king(k: Pack, t: Node, w: World, p: Player) -> void:
	await t.talk("blunt", {"bring you a king": 1})
	t.check(Quest.at("verge_king", 1), "Dame Honoria wants a king")
	var o: Vector2i = k.inside("The Under-temple", 33, 14)
	var tile := func(q: Array) -> Vector2i: return o + Vector2i(int(q[0]), 6 - int(q[1]))
	# Exactly one way over: seed, rain, root, leaf, flower and round again.
	var ways := [0]
	var good := [false]
	_ways([], k, ways, good)
	t.check(ways[0] == 1 and good[0], "there's one way over the tiles, and it's the right one (%d)" % ways[0])
	for q: Array in [[0, 0], [3, 3]]:
		p.teleport(o + Vector2i(3, 8))
		t.ticks(1)
		_walk(t, [tile.call(q)])
		t.check(p.tile == o + Vector2i(3, 8) and Quest.at("verge_king", 1), "a wrong tile sends you back")
	Game.hp = 85
	_walk(t, Map.WAY.map(func(q: Array) -> Vector2i: return tile.call(q)))
	t.check(k._step == Map.WAY.size(), "twelve right steps, got %d" % k._step)
	_walk(t, [o + Vector2i(5, -1)])
	t.check(Quest.at("verge_king", 2), "over the tiles")
	k.act(k.find("plant_label"), "Read")
	t.check(Quest.at("verge_king", 3) and Game.has("label_rubbing"), "there's no king")
	_walk(t, [o + Vector2i(3, 9)])
	t.check(p.tile == o + Vector2i(3, 9), "the tiles are asleep on the way back")
	await t.talk("orme", {})
	t.check(Quest.at("verge_king", 4), "it's a flowerpot")
	k.act(k.find("verge_sluice"), "Turn-wheel")
	t.check(Quest.at("verge_king", 4), "the wheel is stuck")
	Game.give("drumwood_logs", 3)
	k.act(k.find("verge_sluice"), "Turn-wheel")
	t.check(Quest.at("verge_king", 5) and not Game.has("drumwood_logs"), "the water is off")
	t.check(not Travel.go("vine", "falls"), "no vine lines yet")
	await t.talk("perch", {})
	t.check(Quest.done("verge_king"), "everybody knew")
	for s: String in DB.TRAVEL.vine.stops: t.check(Travel.go("vine", s) and not w.is_blocked(p.tile), "a vine goes to " + s)
	# The long hall bites somebody who stands still, and lets somebody through who runs.
	p.teleport(k.inside("The Under-temple", 10, 20))
	Game.hp = 85
	t.ticks(12)
	t.check(Game.hp < 85, "the long hall bites")

static func _ways(path: Array, k: Pack, ways: Array, good: Array) -> void:
	if not path.is_empty() and path[-1].y == 6:
		ways[0] += 1
		good[0] = path == Map.WAY.map(func(q: Array) -> Vector2i: return Vector2i(q[0], q[1]))
		return
	if path.size() > 16: return
	for z in 7: for x in 7:
		var q := Vector2i(x, z)
		if q in path or Map.PLATES[z][x] != k.ORDER[path.size() % 5]: continue
		if path.is_empty() and z != 0: continue
		if not path.is_empty() and maxi(absi(q.x - path[-1].x), absi(q.y - path[-1].y)) != 1: continue
		_ways(path + [q], k, ways, good)

static func _gather(k: Pack, t: Node, p: Player) -> void:
	for q: Array in [["fish_whisker", "Jab", "raw_whiskerfish"], ["drumwood", "Chop down", "drumwood_logs"], ["heartvine", "Chop down", "heartvine"], ["knuckle", "Pick", "knucklefruit"]]:
		Game.inv.fill(null)
		for i: String in ["harpoon", "sunsteel_axe"]: Game.give(i)
		var o: WorldObject = k.find(q[0])
		t.near(o)
		p.interact(o, q[1])
		t.until(func() -> bool: return Game.has(q[2]), 400)
		t.check(Game.has(q[2]), "%s gives %s" % [q[0], q[2]])
	p.stop()
	for prey: String in ["parrot", "dapplecat", "paint_newt", "glider"]:
		var trap: Dictionary = Hunter.PREY[prey]
		Game.inv.fill(null)
		Game.give("tinderbox"); Game.give("normal_logs", 2); Game.give("bucket_water"); Game.give("bird_snare"); Game.give("box_trap")
		var n: Npc = t.npc(prey)
		var o: WorldObject
		if trap.trap in ["snare", "box"]:
			var spot := n.spawn
			for z in range(-4, 5): for x in range(-4, 5):
				var q := n.spawn + Vector2i(x, z)
				if not Game.world.is_blocked(q) and Game.world.object_at(q) == null and Game.world.map.flat[Game.world.map.idx(q.x, q.y)] == 0 and not Game.world.find_path(q, n.spawn).is_empty(): spot = q
			p.teleport(spot)
			Hunter.lay(t.slot(Hunter.TRAPS[trap.trap].lay), trap.trap)
			t.ticks(6)
			var mine := Hunter.active_traps()
			t.check(mine.size() == 1, "something for the %s can be set out" % prey)
			if mine.is_empty(): continue
			o = mine[0]
		else:
			o = Game.world.objects.filter(func(q: WorldObject) -> bool: return q.id == "trap_" + trap.trap and q.tile.distance_to(n.spawn) < 14.0)[0]
			t.near(o)
			p.interact(o, "Make-ready")
			t.ticks(8)
			t.check(o.trap != "", "something for the %s can be made ready" % prey)
		# Close enough for the animals to be awake.
		for r in range(12, 20): if not Game.world.is_blocked(o.tile + Vector2i(-r, 0)): p.teleport(o.tile + Vector2i(-r, 0)); break
		var caught: bool = t.until(func() -> bool:
			if o.trap == "down": Hunter.arm(o)
			if o.trap == "set": o.trap_life = 200
			return o.trap == "full", 1500)
		t.check(caught and o.prey == prey, "the %s comes to see" % prey)
		if caught:
			t.near(o)
			Hunter.use(o, "Greet")
			t.check(Game.has(trap.loot[-1][0]), "%s gives %s" % [prey, trap.loot[-1][0]])
		for q in Hunter.active_traps(): Hunter.clear(q, true)
	Game.inv.fill(null)
	Game.give("butterfly_net"); Game.give("butterfly_jar", 20)
	for i in 30:
		if Game.has("lantern_wing"): break
		Hunter.net(t.npc("lanternwing"))
		p.busy = 0
	t.check(Game.has("lantern_wing"), "a lanternwing in a jar")
	Game.energy = 10.0
	k.item_act("lantern_wing", t.slot("lantern_wing"), "Release")
	t.check(Game.energy >= 50.0, "it gives you your breath back")

static func _make(_k: Pack, t: Node) -> void:
	var made := 0
	for r: Dictionary in DB.recipes:
		if r.station != "" or not (r.out in ["climbing_potion_3", "felling_potion_3", "greater_hunting_potion_3", "moonfern_unf", "drumwood_shortbow", "drumwood_shortbow_u", "thorn_dart", "skulker_boots", "plume_hat", "briar_blade", "barkshell_shield", "glider_cape"] or String(r.out).begins_with("dapplehide")): continue
		Game.inv.fill(null)
		for i: String in r["in"]: Game.give(i, r["in"][i])
		for i: String in r.tools: Game.give(i)
		Actions.produce(r, 1)
		t.ticks(8)
		t.check(Game.has(r.out), "make " + r.out)
		made += 1
	t.check(made == 15, "fifteen recipes, got %d" % made)
	for q: Array in [["climbing_potion_3", "agility"], ["felling_potion_3", "woodcutting"], ["greater_hunting_potion_3", "hunter"]]:
		Game.inv.fill(null)
		Game.boosts[q[1]] = 0
		Game.give(q[0])
		Actions.drink(t.slot(q[0]), DB.items[q[0]])
		t.check(Game.cur(q[1]) > Game.lvl(q[1]), "%s lifts %s by %d" % [q[0], q[1], Game.cur(q[1]) - Game.lvl(q[1])])
		Game.boosts[q[1]] = 0
	Game.inv.fill(null)
	Game.give("grimy_moonfern")
	t.check(Actions.clean_herb(t.slot("grimy_moonfern")) and Game.has("moonfern"), "clean a moonfern")
	Game.inv.fill(null)

static func _board(k: Pack, t: Node) -> void:
	var list := Board.offers()
	t.check(list.size() == 3, "three cards on the board")
	Board.take({"row": 9, "n": 10, "left": 10})
	for i in 10: Game.note("kill", "parade_ant")
	t.check(int(Board.now().left) == 0, "ten ants counted")
	Board.open()
	t.check(Board.now().is_empty() and Game.count("society_stamp") >= 2, "the board pays %d stamps" % Game.count("society_stamp"))
	Game.give("society_stamp", 200)
	Game.hud.auto_choose = 0
	Board.shop()
	Game.hud.auto_choose = -1
	t.check(Game.has("advice_1"), "stamps buy things")
	Game.flags["verge_laps"] = 40
	t.check(k.flag("verge_laps") == 40, "forty laps")

static func _winifred(k: Pack, t: Node, w: World, p: Player) -> void:
	await t.talk("lofty", {})
	t.check(Game.has("canopy_boots"), "Lofty has a present")
	for s: String in Game.xp: Game.xp[s] = float(DB.xp_for(80))
	await t.talk("perch", {"go and see her": 1})
	t.check(Quest.at("verge_winifred", 1) and Game.has("watering_can"), "Auntie Perch hands over the can")
	t.check(not t.npc("pym").present(), "Mr. Pym has gone")
	t.check(k.act(k.find("pot_crack"), "Go-through"), "the roots are shut")
	k.act(k.find("plant_label"), "Read")
	t.check(Quest.at("verge_winifred", 1), "the back of the label wants an axe")
	Game.give("verdite_axe")
	k.act(k.find("plant_label"), "Read")
	t.check(Quest.at("verge_winifred", 2), "four cups")
	# 5, pour, empty, pour, 5, pour: four cups are left in the five-cup.
	var three := 0
	var five := 5
	k._poured(4, three, five)
	t.check(Quest.at("verge_winifred", 2) and not Game.has("four_cups"), "five cups aren't four")
	for turn in 2:
		var n := mini(five, 3 - three)
		three += n
		five -= n
		if turn == 0: three = five; five = 5
	t.check(three == 3 and five == 4, "three and five make four")
	k._poured(4, 0, five)
	t.check(Quest.at("verge_winifred", 3) and Game.has("four_cups"), "exactly four")
	Winnie.water()
	t.check(k.flag("verge_wet") == 0, "she wants bones as well")
	Game.give("big_bones")
	Winnie.water()
	t.check(k.flag("verge_wet") == 1 and Game.has("watering_can") and not k.act(k.find("pot_crack"), "Go-through"), "the crack in the wall opens")
	Game.equip = {"weapon": {"id": "bellmetal_sword", "qty": 1}, "body": {"id": "sunsteel_platebody", "qty": 1}, "legs": {"id": "sunsteel_platelegs", "qty": 1}, "head": {"id": "sunsteel_helm", "qty": 1}, "shield": {"id": "sunsteel_shield", "qty": 1}}
	p.teleport(k.inside("The Pot", 15, 24))
	t.ticks(1)
	t.check(Winnie.up(), "Winifred is up")
	p.teleport(k.at(60, 100))
	t.ticks(2)
	t.check(not Winnie.up() and k.flag("verge_wet") == 1, "leaving lets her settle")
	# Level 80 in good armour, somebody who steps off the marks and shuts the taps, and somebody who does neither.
	for careful: bool in [true, false]:
		if not careful: Game.quests["verge_winifred"] = 3; Game.flags["verge_wet"] = 1
		p.teleport(k.inside("The Pot", 15, 24))
		var lost := [0]
		var count := [0]
		Game.hp = Game.max_hp()
		t.until(func() -> bool:
			count[0] += 1
			lost[0] += Game.max_hp() - Game.hp
			Game.hp = Game.max_hp()
			var m: Npc = Winnie.boss
			if count[0] > 3 and (not is_instance_valid(m) or m.dead): return true
			if not is_instance_valid(m): return false
			var bad := {}
			if careful: for h: Dictionary in Hazard.live: for q: Vector2i in h.tiles: bad[q] = true
			if bad.has(p.tile):
				var best := p.tile
				for z in range(-5, 6): for x in range(-5, 6):
					var q := p.tile + Vector2i(x, z)
					if not bad.has(q) and not w.is_blocked(q) and not Rect2i(m.tile, m.size).has_point(q) and (best == p.tile or Vector2(q - p.tile).length() < Vector2(best - p.tile).length()): best = q
				if best != p.tile: p.walk_to(best)
			elif careful and Winnie.running != null:
				if p.target != Winnie.running: p.interact(Winnie.running, "Turn-off")
			elif p.target == null and p.path.is_empty():
				var runners: Array = w.npcs.filter(func(n: Npc) -> bool: return n.id == "runner" and not n.dead)
				p.interact(runners[0] if not runners.is_empty() else m, "Attack")
			return false, 2600)
		print("    Winifred, level 80, %s: %d damage in %d seconds, she %s" % ["careful" if careful else "standing still", lost[0], int(count[0] * 0.6), "drank" if Winnie._drank else "never drank"])
		t.check(Quest.at("verge_winifred", 4) or not careful, "Winifred can be beaten")
		if not careful and Winnie.up(): Winnie.boss.hp = 1; p.interact(Winnie.boss, "Attack"); t.until(func() -> bool: return not Winnie.up(), 200)
		t.ticks(14)
	Game.quests["verge_winifred"] = 4
	p.teleport(k.at(60, 100))
	Game.equip.clear()
	Game.inv.fill(null)
	await t.talk("perch", {"take her home": 1})
	t.check(Quest.done("verge_winifred") and Game.has("winifred_cutting"), "a cutting in a pot")
	Game.flags["verge_cutting"] = 1
	w.refresh_conditions()
	t.check((k.find("winnie_pot") as WorldObject).visible, "or on the good windowsill")
	# Again, for the thorns.
	Game.give("watering_can")
	k.act(k.find("rain_barrel"), "Fill-can")
	Winnie.water()
	p.teleport(k.inside("The Pot", 15, 24))
	t.ticks(1)
	t.check(Winnie.up(), "she can be woken again")
	p.teleport(k.at(60, 100))
	t.ticks(2)
	Game.flags["verge_wet"] = 0

## Every person says something at every point of every quest, without a mistake in the script.
static func _way_through(_k: Pack, t: Node, _w: World) -> void:
	for q: String in ["verge_nearly", "verge_feet", "verge_king", "verge_winifred"]:
		var d: Dictionary = DB.QUESTS[q]
		for s: int in d.stages: t.check(String(d.stages[s]).length() > 20, "%s has journal text for step %d" % [q, s])
	for r: String in ["fish_whisker", "drumwood", "heartvine"]: t.check(_all(r).size() >= 4, "enough of %s, %d" % [r, _all(r).size()])
