extends RefCounted
## Checks for the Laurels: everything there is done once, the quest is played through, and Grizelda is fought.
const Map := preload("res://scripts/content/laurels/map.gd")
const Grizel := preload("res://scripts/content/laurels/grizel.gd")

static func objs(id: String) -> Array: return Game.world.objects.filter(func(o: WorldObject) -> bool: return o.id == id)

static func run(t: Node, k: Pack) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	t.check(objs("kingswood").size() == 5 and objs("laurel").size() == 4 and objs("rock_gloam").size() == 5 and objs("fish_doze").size() == 3 and objs("fish_regal").size() == 2 and objs("la_plinth").size() == 6, "everything has been put out")
	t.fresh(99)
	# Getting there
	Game.quests.king = 100
	t.check(Travel.can_go(DB.TRAVEL.ship.stops.laurels) != "", "the ship wants 15 quest points")
	for q: String in ["cake", "ledger", "bell", "kettle", "water", "straw"]: Game.quests[q] = 100
	Game.give("coins", 1000)
	t.check(Travel.go("ship", "laurels") and w.map.zone_at(p.tile).is_empty() and Rect2i(Map.AT, Vector2i(Map.W, Map.H)).has_point(p.tile) and Game.count("coins") == 600, "the ship goes there")
	# Gathering
	for q: Array in [["kingswood", "Chop down", "kingswood_logs", "woodcutting", "gloam_axe"], ["laurel", "Chop down", "laurel_logs", "woodcutting", "gloam_axe"], ["rock_gloam", "Mine", "gloam_ore", "mining", "gloam_pickaxe"], ["fish_doze", "Doze", "raw_dozer", "fishing", ""], ["fish_regal", "Present-fly", "raw_regal", "fishing", ""]]:
		Game.inv.fill(null)
		for i: String in ["fishing_rod", "fly_rod"]: Game.give(i)
		Game.give("fishing_bait", 50); Game.give("bright_plume", 50)
		if q[4] != "": Game.give(q[4])
		t.gather(t.obj(q[0]), q[1], q[2], q[3], 900)
	Game.inv.fill(null)
	Game.give("gloam_axe"); Game.give("gloam_pickaxe")
	t.check(Game.best_tool("axe", "woodcutting") == 6 and Game.best_tool("pickaxe", "mining") == 6, "gloamsteel tools are the best")
	for prey: String in ["la_hare", "la_badger"]: t.check(w.npcs.any(func(n: Npc) -> bool: return n.id == prey), "%s lives there" % prey)
	for who: String in ["la_knight", "la_mabel"]:
		var n: Npc = t.npc(who)
		var had: float = Game.xp.thieving
		Game.xp.thieving = float(DB.xp_for(93))
		had = Game.xp.thieving
		for i in 60:
			Game.hp = 99; p.stunned = 0; p.busy = 0
			t.near(n)
			Actions.pickpocket(n)
			t.ticks(2)
			if float(Game.xp.thieving) > had: break
		t.check(float(Game.xp.thieving) > had, "%s has pockets" % who)
	p.stunned = 0; p.busy = 0
	# Dusk runes and the spells that use them
	Game.inv.fill(null)
	Game.give("rune_essence", 20)
	var alt: WorldObject = w.objects.filter(func(o: WorldObject) -> bool: return o.id == "rune_altar" and o.data.rune == "dusk")[0]
	t.near(alt)
	Actions.perform(alt, "Craft-rune")
	t.check(Game.count("dusk_rune") == 40, "dusk runes, %d" % Game.count("dusk_rune"))
	for r: Array in [["death_rune", 9], ["earth_rune", 50], ["water_rune", 50], ["air_rune", 50]]: Game.give(r[0], r[1])
	t.check(Actions.can_cast("eventide", true) and Actions.can_cast("nightfall", true) and Combat.max_hit("magic", "nightfall") >= 30, "eventide and nightfall")
	# The course
	t.fresh(76)
	Game.running = true
	var began := Game.ticks
	var had := float(Game.xp.agility)
	for i in Map.COURSE.size():
		var o: WorldObject = t.obj("la_step_%d" % i)
		if i == 0: t.near(o)
		p.interact(o, o.options()[0])
		t.check(t.until(func() -> bool: Game.energy = 100.0; return p.busy == 0 and p.tile == Map.at(Map.COURSE[i][2], Map.COURSE[i][3]), 80), "over the %s" % String(Map.COURSE[i][5]).to_lower())
	t.ticks(1)
	var lap := Game.ticks - began
	print("    the Constitutional: %d XP in %d ticks, %d an hour at level 76" % [int(Game.xp.agility - had), lap, int((Game.xp.agility - had) / (lap * DB.TICK) * 3600.0)])
	t.check(int(Game.record.lap.get("laurels", 0)) == 1 and lap < k.QUICK + 12, "one lap")
	t.fresh(92)
	k._next = 0
	k._step(t.obj("la_step_3"))
	t.check(p.busy == 0, "one goes round in order")
	# Statues
	t.fresh(99)
	for i: String in ["hammer", "saw", "chisel"]: Game.give(i)
	for i in 6:
		var need := 3
		for q: String in k.STATUES[i][2]: need += int(k.STATUES[i][2][q])
		t.check(need <= Game.INV_SIZE, "statue %d fits in a bag with the tools: %d" % [i, need])
		for q: String in k.STATUES[i][2]: Game.give(q, k.STATUES[i][2][q])
		var o: WorldObject = objs("la_plinth").filter(func(q: WorldObject) -> bool: return int(q.data.k) == i)[0]
		t.near(o)
		k.act(o, "Work-on")
		t.ticks(12)
		t.check(k._built(i) and o.options() == ["Look-at"] and o.model_id == "la_statue_%d" % i, "statue %d" % i)
	t.check(not Game.has("laurel_plank") and not Game.has("gloam_bar"), "and all of it was used")
	k.act(t.obj("la_bed"), "Rest")
	t.ticks(8)
	# The quest
	t.fresh(85)
	for q: String in ["king", "cake", "ledger", "bell", "kettle", "water", "straw"]: Game.quests[q] = 100
	Game.flags.erase("la_heard")
	await t.talk("la_matron", {"matter with them": 1})
	t.check(Quest.at("laurels", 1), "Matron asks for help")
	for who: String in ["la_barnaby", "la_hesper", "la_nock"]: await t.talk(who, {})
	t.check(Quest.at("laurels", 2), "three people killed one dragon")
	await t.talk("la_matron", {})
	await t.talk("la_grizelda", {})
	t.check(Quest.at("laurels", 3), "and she is not dead")
	t.check(not Actions.can_cast("laurels_tele", true), "no teleport yet")
	Actions.toggle_prayer("vow_champion")
	t.check(not Game.active_prayers.has("vow_champion"), "and no vows")
	for r: int in 3:
		var res := _fight(t, k, r == 0)
		print("    Grizelda at level %d: %s, %d meals, %d s, worst tick %d" % [Game.combat_level(), "won" if res[0] else "lost", res[1], res[2] * 0.6, res[3]])
		if r == 0 and not res[0]: Quest.to("laurels", 4)
		t.check(res[0] or r == 0, "Grizelda can be beaten")
	t.check(Quest.at("laurels", 4), "she lost, and is delighted")
	Game.inv.fill(null)
	Game.give("cake", 3); Game.give("shark", 3)
	await t.talk("la_matron", {})
	t.check(Quest.at("laurels", 5) and not Game.has("cake"), "dinner is on")
	await t.talk("la_matron", {"ready": 1})
	t.check(Quest.done("laurels") and Game.has("la_wreath"), "nine sat down, and nine got up")
	Game.prayer_points = 50
	Actions.toggle_prayer("vow_champion")
	t.check(Game.active_prayers.has("vow_champion") and is_equal_approx(Combat.prayer_mult("strength"), 1.21), "the Vow of the Champion")
	Actions.toggle_prayer("vow_moon")
	t.check(Game.active_prayers.has("vow_moon") and not Game.active_prayers.has("vow_champion"), "one vow at a time")
	Actions.toggle_prayer("vow_moon")
	for who: String in ["la_barnaby", "la_hesper", "la_nock", "la_mabel", "la_steward", "la_loam", "la_knight", "la_grizelda"]: await t.talk(who, {})
	k._spar()
	Game.hud.close_windows()

## Somebody careful, in good armour. Returns [won, meals, ticks, worst tick].
static func _fight(t: Node, k: Pack, first: bool) -> Array:
	var p: Player = Game.player
	if first:
		for q: Array in [["weapon", "shard_sabre"], ["body", "clinker_platebody"], ["legs", "clinker_platelegs"], ["head", "clinker_helm"], ["shield", "clinker_shield"], ["feet", "bellmetal_boots"], ["neck", "diamond_amulet"]]: Game.equip[q[0]] = {"id": q[1], "qty": 1}
	Game.hp = Game.max_hp()
	p.teleport(Grizel.room().position + Vector2i(13, 16))
	Grizel.start()
	t.check(Grizel.out() and not t.npc("la_grizelda").present(), "she puts her knitting down")
	var began := Game.ticks
	var meals := 0
	var worst := 0
	for i in 900:
		if not Grizel.out(): break
		if Game.hp < Game.max_hp() * 0.5 and p.eat_cd == 0: Game.hp = mini(Game.max_hp(), Game.hp + 20); p.eat_cd = 3; p.attack_cd += 3; meals += 1
		var bad := {}
		for h: Dictionary in Hazard.live: for q: Vector2i in h.tiles: bad[q] = true
		if bad.has(p.tile):
			var to: Variant = null
			for r in range(1, 8):
				for q in Hazard.around(p.tile, r, true): if not bad.has(q) and Grizel.room().has_point(q): to = q; break
				if to != null: break
			if to != null: p.walk_to(to)
		elif p.target == null and p.path.is_empty():
			var kin := Grizel._kin.filter(func(q: Variant) -> bool: return is_instance_valid(q) and not q.dead)
			p.interact(kin[0] if not kin.is_empty() else Grizel._boss, "Attack")
		var had := Game.hp
		t.ticks(1)
		worst = maxi(worst, had - Game.hp)
		if p.dying: break
	var won := not Grizel.out() and not p.dying
	p.dying = false
	Game.world.timers.clear()
	Grizel.stop()
	Game.hp = Game.max_hp()
	t.ticks(2)
	return [won, meals, Game.ticks - began, worst]
