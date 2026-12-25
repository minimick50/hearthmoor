extends RefCounted
## Where the Moths Go, and everything that is only there after dark.

static func _obj(id: String) -> WorldObject:
	for o in Game.world.objects: if o.id == id: return o
	return null
static func _npc(id: String) -> Npc:
	for n in Game.world.npcs: if n.id == id: return n
	return null

static func run(t: Node, k: Pack) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	t.fresh(30)
	k.started()
	Hours.held = 0.3
	t.ticks(1)
	t.check(not k.open_now() and not _npc("moth_pale").present() and not _obj("mo_stall_silk").visible and not _obj("mo_dew").visible, "nothing by day")
	t.check(not w.is_blocked(_obj("mo_stall_silk").tile), "you can walk across it")
	var way := w.find_path(Vector2i(63, 65), k.DOOR)
	t.check(not way.is_empty() and way[-1] == k.DOOR, "and get there")
	t.near(_obj("mo_sign")); k.act(_obj("mo_sign"), "Read")
	await t.talk("mo_jory", {"look into it": 1})
	t.check(Quest.at("moths", 1), "Silas has lost his light")
	# A moth
	Hours.held = 0.8
	t.ticks(1)
	t.check(_npc("moth_pale").present() and not k.open_now(), "moths, but no market yet")
	for i in k.PREY_IDS: t.check(DB.NPCS.has(i) and Hunter.PREY.has(i), "%s can be caught" % i)
	Game.give("butterfly_net")
	var m := _npc("moth_pale")
	for i in 40:
		if Game.has("moth_dust"): break
		p.teleport(m.tile); p.busy = 0; m.hidden_ticks = 0
		Hunter.net(m); t.ticks(3)
	t.check(Game.has("moth_dust") and not Game.has("butterfly_jar"), "dust, without a jar")
	await t.talk("mo_jory", {})
	t.check(Quest.at("moths", 2) and k._moth != null, "off it goes")
	var steps := 0
	p.teleport(k.START)
	while k._moth != null and steps < 400:
		steps += 1
		if p.dist(k._moth.tile) > 3: p.walk_to(k._moth.tile)
		Game.energy = 100.0; Game.running = true
		t.ticks(1)
	t.check(Quest.at("moths", 3) and k.open_now() and _obj("mo_stall_silk").visible, "and there's a market, %d ticks later" % steps)
	t.check(w.is_blocked(_obj("mo_stall_silk").tile), "with stalls in the way")
	for id: String in ["mo_dimity", "mo_sibbe", "mo_cuthbert", "mo_baker"]:
		var n := _npc(id)
		t.check(n.present() and not w.path_to_entity(k.DOOR, n).is_empty(), "%s is there, and can be reached" % id)
	await t.talk("mo_dimity", {})
	t.check(Quest.at("moths", 4), "Mother Dimity has terms")
	await t.talk("mo_cuthbert", {"": 0})
	t.check(Quest.at("moths", 5) and Game.has("moth_jar"), "a riddle for a jar")
	await t.talk("mo_jory", {})
	t.check(Quest.done("moths") and not Game.has("moth_jar"), "Where the Moths Go")
	# Losing it
	Game.quests["moths"] = 2
	k._let_go(); p.teleport(Vector2i(20, 90)); t.ticks(2)
	t.check(k._moth == null and Quest.at("moths", 2), "it can be lost, and tried again")
	Game.quests["moths"] = 100
	# Riddles, fortunes and wares
	for q: Array in k.Riddles.ALL: t.check(q.size() == 4 and q[1] != q[2] and q[2] != q[3], "a riddle has three answers")
	t.check(k.Riddles.ALL.size() >= 15, "there are enough riddles")
	Hearth.all().once.erase("riddles")
	await t.talk("mo_cuthbert", {})
	t.check(Hearth.used("riddles"), "three a night")
	Game.clock = 5000.0
	w.climate = "mild"
	t.check(Weather.ahead(4).size() == 4, "Sibbe can see twenty minutes")
	await t.talk("mo_sibbe", {})
	for i in k.WARES.size():
		Game.inv.fill(null)
		Game.give("moth_dust", int(k.WARES[i][1]) - 1)
		t.check(not k.buy(i), "not quite enough dust")
		Game.give("moth_dust")
		t.check(k.buy(i) and Game.has(k.WARES[i][0]) and not Game.has("moth_dust"), "dust buys %s" % k.WARES[i][0])
	# Moonsilk
	for i: String in Charms.MOONSILK: Game.equip[DB.items[i].equip.slot] = {"id": i, "qty": 1}
	t.check(is_equal_approx(Charms.moonlit(), 1.05), "five pieces of moonsilk are worth a twentieth")
	Hours.held = 0.3
	t.check(is_equal_approx(Charms.moonlit(), 1.05), "by day as well")
	Game.equip.clear()
	# Dew
	Hours.held = 0.02
	t.ticks(1)
	var dew := _obj("mo_dew")
	t.check(dew.visible and not k.open_now(), "dew at first light, and no market")
	t.near(dew)
	Game.inv.fill(null)
	Game.give("vial", 2)
	k.act(dew, "Gather"); t.ticks(5)
	t.check(Game.has("morning_dew") and not dew.visible, "it goes in a vial")
	Game.energy = 1.0
	for i in Game.inv.size(): if Game.inv[i] != null and Game.inv[i].id == "morning_dew": k.item_act("morning_dew", i, "Drink")
	t.check(Game.energy == 100.0 and Game.count("vial") == 2, "you could run for miles")
	var patch := _obj("patch")
	Game.patches[patch.data.pid] = {"seed": "potato_seed", "at": Game.clock, "weeds": 0}
	Game.give("morning_dew", 2)
	k.use_on(patch, "morning_dew", 0); k.use_on(patch, "morning_dew", 0)
	t.check(is_equal_approx(Farming.along(Farming.bed(patch.data.pid).rows[1]), 1.0 / 3.0) and Game.count("morning_dew") == 1, "a crop grows a stage, once")
	for id: String in ["mo_jory", "mo_dimity", "mo_baker", "mo_buyer"]: await t.talk(id, {"looking": 1})
	Hours.held = -1.0
	t.ticks(1)
	t.fresh()

static func shots(t: Node, _k: Pack) -> void:
	Game.quests["moths"] = 100
	Hours.held = 0.82
	t.go(37, 34, 0, 34, 13)
	await t.snap("market", 2.0)
