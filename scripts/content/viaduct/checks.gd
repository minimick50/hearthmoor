extends RefCounted
## Half a Bridge, from the first word to the first crack.

static func _obj(id: String) -> WorldObject:
	for o in Game.world.objects: if o.id == id: return o
	return null

static func run(t: Node, k: Pack) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	var west := Vector2i(k.X0 - 3, k.Z0)
	var east := Vector2i(k.X0 + k.ARCHES * 3 + 7, k.Z0 + 1)
	t.fresh(75)
	k.started()
	# Before
	var cut := w.find_path(west, east)
	t.check(cut.is_empty() or cut[-1] != east, "there is no way across before it is built")
	t.check(not w.sea_path(Vector2i(275, 190), Vector2i(275, 226)).is_empty(), "a boat can get round it")
	t.near(_obj("vd_face"))
	k.act(_obj("vd_face"), "Cut")
	t.ticks(12)
	t.check(not Game.has("vd_block"), "Isolde has to be asked first")
	await t.talk("vd_isolde", {"build your bridge": 1})
	t.check(Quest.at("arches", 1), "Half a Bridge begins")
	# The first arch, by hand
	for i: String in ["steel_pickaxe", "saw"]: Game.give(i)
	Game.add_item("earth_rune", 200)
	t.near(_obj("vd_face"))
	k.act(_obj("vd_face"), "Cut")
	t.check(t.until(func() -> bool: return Game.count("vd_block") >= 21, 600), "blocks can be cut: %d" % Game.count("vd_block"))
	p.stop()
	var arch: WorldObject = k._arch(0)
	t.near(arch)
	k.act(arch, "Build")
	t.until(func() -> bool: return k.short(0, "vd_block") == 0 or Game.count("vd_block") == 0, 300)
	p.stop()
	t.check(k.short(0, "vd_block") == 0, "and set in the first arch")
	Game.remove_item("vd_block", Game.count("vd_block"))
	Game.give("vd_block")
	Game.add_item("normal_logs", 9)
	t.near(_obj("vd_kiln"))
	k.act(_obj("vd_kiln"), "Burn")
	t.check(t.until(func() -> bool: return Game.count("vd_lime") >= 8, 200), "logs make mortar: %d" % Game.count("vd_lime"))
	p.stop()
	Game.add_item("normal_plank", 7)
	t.near(_obj("vd_trestle"))
	k.act(_obj("vd_trestle"), "Shape")
	t.check(t.until(func() -> bool: return Game.count("vd_beam") >= 6, 200), "planks make beams: %d" % Game.count("vd_beam"))
	p.stop()
	t.near(_obj("vd_mark"))
	k.act(_obj("vd_mark"), "Carve")
	t.ticks(8)
	t.check(Game.has("vd_key"), "a block and twenty runes make a keystone")
	t.near(arch)
	t.check(not "Set-keystone" in arch.options(), "which does not go in first")
	k.act(arch, "Build")
	t.check(t.until(func() -> bool: return k.ready_for_key(0), 300), "the arch can be filled")
	p.stop()
	t.check(arch.options()[0] == "Set-keystone", "then it does")
	k.act(arch, "Set-keystone")
	t.ticks(7)
	t.check(arch.options()[0] == "Say-a-few-words", "and then it wants a word")
	k.act(arch, "Say-a-few-words")
	t.ticks(8)
	t.check(k.built() == 1 and not w.is_blocked(arch.tile), "the first arch stands, and can be walked on")
	t.check(w.is_blocked(k._arch(1).tile), "and the second does not yet")
	t.check(k._arch(1).options()[0] == "Build" and k.wants(3).is_empty(), "they go one at a time")
	# The other seven
	for n in range(1, k.ARCHES):
		var o: WorldObject = k._arch(n)
		for i: String in k.WORDS: while k.short(n, i) > 0: k._add(n, i, 1)
		Game.give("vd_key")
		t.near(o)
		t.check(p.tile.x < o.tile.x or n == k.ARCHES - 1, "arch %d is built from the one before" % (n + 1))
		k.act(o, "Set-keystone")
		t.ticks(7)
		k.act(o, "Say-a-few-words")
		t.ticks(8)
	t.check(k.built() == k.ARCHES and Quest.at("arches", 2), "eight arches: %d" % k.built())
	# Across it, on foot
	p.stop()
	p.teleport(west)
	p.walk_to(east)
	var high := 0.0
	for i in 60:
		t.ticks(1)
		high = maxf(high, w.map.world_pos(p.tile.x + 0.5, p.tile.y + 0.5).y)
	t.check(p.tile == east, "it can be walked from one side to the other: %s" % p.tile)
	t.check(absf(high - k.DECK) < 0.01, "well above the water: %.2f" % high)
	for x in range(k.X0 - 1, k.X0 + k.ARCHES * 3 + 4): t.check(absf(w.map.height(x + 0.02, k.Z0 + 0.5) - w.map.height(x - 0.02, k.Z0 + 0.5)) < 0.35, "no step in the road at %d: %.2f to %.2f" % [x, w.map.height(x - 0.02, k.Z0 + 0.5), w.map.height(x + 0.02, k.Z0 + 0.5)])
	await t.talk("vd_edmund", {})
	t.check(Quest.at("arches", 3), "Edmund has come to see")
	await t.talk("vd_isolde", {})
	t.check(Quest.done("arches") and Game.has("vd_level"), "and Isolde has the lid")
	# The weather
	t.check(k.all().crack.is_empty(), "nothing is cracked on the first day")
	Game.clock += k.CRACK_EVERY + 5.0
	t.ticks(60)
	t.check(k.all().crack.size() == 1, "in time something cracks")
	var c := int(k.all().crack.keys()[0])
	var bad: WorldObject = k._arch(c)
	t.check(bad.options()[0] == "Mend" and not w.is_blocked(bad.tile), "it can be mended, and still walked on")
	for i: String in k.PATCH: for q in k.PATCH[i]: Game.give(i)
	var coins := Game.count("coins")
	t.near(bad)
	k.act(bad, "Mend")
	t.until(func() -> bool: return k.all().crack.is_empty(), 100)
	t.check(k.all().crack.is_empty() and Game.count("coins") == coins + 1200 and bad.options().is_empty(), "and it is, for money")
	for i in 9: Game.clock += k.CRACK_EVERY + 5.0; t.ticks(60)
	t.check(k.all().crack.size() == 3, "never more than three at once")
	# Loading, and starting again
	Game.flags["vd"] = JSON.parse_string(JSON.stringify(Game.flags.vd))
	k.started()
	t.check(k.built() == k.ARCHES and not w.is_blocked(k._arch(7).tile), "it is still there after a save")
	Game.flags.erase("vd")
	k.started()
	t.check(w.is_blocked(k._arch(0).tile) and k._arch(0).model_id == "vd_stub", "and not there in a new game")
	t.fresh()

static func shots(t: Node, k: Pack) -> void:
	Game.quests["arches"] = 1
	t.go(k.X0 - 3, k.Z0 + 2, -40, 34, 20)
	await t.snap("v_start", 1.5)
	t.go(k.X0 + 8, k.Z0, 0, 72, 14)
	await t.snap("v_top", 1.5)
	k.all().k = 3
	k.all().n = {"vd_block": 5}
	k.started()
	t.go(k.X0 + 10, k.Z0, -20, 26, 15)
	await t.snap("v_half", 1.5)
	k.all().k = k.ARCHES
	k.all().n = {}
	k.all().crack = {"4": {}}
	k.started()
	t.go(k.X0 + 12, k.Z0, 0, 22, 18)
	await t.snap("v_side", 1.5)
	t.go(k.X0 + 14, k.Z0 + 1, 90, 24, 11)
	await t.snap("v_deck", 1.5)
	t.go(k.X0 + 1, k.Z0, -30, 30, 12)
	await t.snap("v_west", 1.5)
	t.go(k.X0 + k.ARCHES * 3 + 4, k.Z0 + 1, 30, 30, 13)
	await t.snap("v_east", 1.5)
	for i: String in ["vd_block", "vd_lime", "vd_beam", "vd_key", "vd_level", "tr_riveted_vambraces", "tr_riveted_coif", "tr_riveted_chaps", "tr_riveted_body"]: Game.give(i)
	for i: Array in [["head", "coif"], ["body", "body"], ["legs", "chaps"], ["hands", "vambraces"]]: Game.equip[i[0]] = {"id": "tr_riveted_" + i[1], "qty": 1}
	Game.equip_changed.emit()
	t.go(k.X0 + 9, k.Z0, 20, 18, 4)
	await t.snap("v_bag", 1.0)
