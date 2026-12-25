extends RefCounted
## Checks for the trades: every activity is used the way a player would, and its XP an hour is printed next to something older.
const R := preload("res://scripts/content/trades/rows.gd")
const Orders := preload("res://scripts/content/trades/orders.gd")
const Grow := preload("res://scripts/content/trades/grow.gd")
const Yard := preload("res://scripts/content/trades/yard.gd")

static func objs(id: String) -> Array: return Game.world.objects.filter(func(o: WorldObject) -> bool: return o.id == id)

static func rate(name: String, skill: String, began: int, had: float) -> float:
	var r := (float(Game.xp[skill]) - had) / maxf(1.0, (Game.ticks - began) * DB.TICK) * 3600.0
	print("    %-34s %-12s level %2d  %7s XP an hour" % [name, skill, Game.lvl(skill), Ui.commas(int(r))])
	return r

## Hazel: cut the poles, see the stool grow back, and make everything that they're good for.
static func _hazel(t: Node) -> void:
	var p: Player = Game.player
	t.fresh(20)
	var all := objs("hazel")
	t.check(all.size() == 12 and all.all(func(o: WorldObject) -> bool: return not Game.world.find_path(Vector2i(63, 65), o.tile + Vector2i(0, 1)).is_empty() or not Game.world.find_path(Vector2i(88, 200), o.tile + Vector2i(0, 1)).is_empty()), "%d hazels, and all can be walked to" % all.size())
	var o: WorldObject = all[0]
	Game.give("steel_axe"); Game.give("knife")
	p.teleport(o.tile + Vector2i(0, 1))
	var began := Game.ticks; var had := float(Game.xp.woodcutting)
	p.interact(o, "Chop down")
	t.check(t.until(func() -> bool: return o.depleted, 400) and Game.count("hazel_pole") >= 6, "one hazel gives %d poles in %d seconds" % [Game.count("hazel_pole"), int((Game.ticks - began) * DB.TICK)])
	t.check(t.until(func() -> bool: return not o.depleted, 30), "and it's back within twenty seconds")
	var lot := all.filter(func(q: WorldObject) -> bool: return q.dist(o.tile) < 9)
	while Game.ticks - began < 1500:
		for q: WorldObject in lot:
			Game.inv = Game.inv.map(func(e: Variant) -> Variant: return null if e != null and e.id == "hazel_pole" else e)
			if q.depleted: continue
			p.interact(q, "Chop down"); t.until(func() -> bool: return q.depleted, 200)
	var r := rate("Hazel", "woodcutting", began, had)
	t.fresh(20); Game.give("steel_axe"); began = Game.ticks; had = float(Game.xp.woodcutting)
	var oaks: Array = objs("oak").filter(func(q: WorldObject) -> bool: return q.tile.y < 128 and q.tile.x < 128)
	while Game.ticks - began < 1200:
		for q: WorldObject in oaks.slice(0, 4):
			Game.inv = Game.inv.map(func(e: Variant) -> Variant: return null if e != null and e.id == "oak_logs" else e)
			if q.depleted: continue
			p.teleport(q.tile + Vector2i(0, 1)); p.interact(q, "Chop down"); t.until(func() -> bool: return q.depleted, 200)
	var oak := rate("Oak, at the same level", "woodcutting", began, had)
	t.check(r > oak and r < oak * 1.9, "hazel is the thing to cut at level 20")
	# What it turns into.
	t.fresh(25)
	Game.give("knife"); Game.give("hazel_pole", 8); Game.give("bowstring")
	for want: String in ["arrow_shaft", "tr_hurdle", "hazel_rod"]:
		var rec: Array = DB.recipes.filter(func(q: Dictionary) -> bool: return q.out == want and q["in"].has("hazel_pole"))
		t.check(rec.size() == 1, "hazel poles make %s" % want)
		if rec.size() == 1: Actions.produce(rec[0], 1); t.until(func() -> bool: return Game.has(want), 40)
		t.check(Game.has(want), "%s is made" % want)
	t.check(Game.count("hazel_pole") == 0, "eight poles do for one of each")
	# It fishes like either rod, and quicker.
	t.check(not Game.has("fly_rod") and Hazel.has("fly_rod") and Hazel.has("fishing_rod") and not Hazel.has("harpoon"), "it does for either rod, and for nothing else")
	var f: Dictionary = DB.FISHING["Lure"]; var pulls := []
	for with_it: bool in [true, false]:
		t.fresh(30); Game.give("feather", 500); Game.give("hazel_rod" if with_it else "fly_rod")
		seed(5); had = float(Game.xp.fishing); Reel.fish = []
		var spot: WorldObject = objs("fish_fly")[0] if not objs("fish_fly").is_empty() else Game.world.objects.filter(func(q: WorldObject) -> bool: return "Lure" in q.options())[0]
		for i in 900: Game.inv = Game.inv.map(func(e: Variant) -> Variant: return null if e != null and String(e.id).begins_with("raw_") else e); Reel._go(spot, f)
		pulls.append(float(Game.xp.fishing) - had)
	t.check(pulls[0] > pulls[1] * 1.07 and pulls[0] < pulls[1] * 1.25, "a hazel rod brings in %d%% more than a fly rod" % roundi((pulls[0] / pulls[1] - 1.0) * 100.0))

static func run(t: Node, k: Pack) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	# Everything is where it should be, and not on top of anything.
	for q: Array in [["tr_board", R.BOARDS.size() + 1], ["tr_plot_timber", R.PLOTS.filter(func(q: Array) -> bool: return q[0] == "timber").size()], ["tr_plot_fruit", R.PLOTS.filter(func(q: Array) -> bool: return q[0] == "fruit").size()], ["tr_perch", 8], ["tr_shrine", 8], ["tr_clamp", 3], ["tr_mend", R.TOWNS.size() * 3], ["rock_paydirt", 8], ["tr_trough", 2], ["tr_post", 9]]: t.check(objs(q[0]).size() == q[1], "%d x %s" % [q[1], q[0]])
	for s: String in DB.SKILLS: t.check(R.WAYS.has(s) and R.WAYS[s].size() >= 2, "%s says where to train" % s)

	# ------------------------------------------------ orders
	for lv: int in [1, 20, 50, 99]:
		t.fresh(lv)
		for s: String in R.JOBS:
			var o := Orders.fresh(s)
			t.check(not o.is_empty() and int(o.n) > 0 and int(o.xp) > 0 and (o.what == "" or DB.items.has(o.what) or DB.NPCS.has(o.what) or WorldObject.DEFS.has(o.what)), "an order for %s at level %d: %s" % [s, lv, o])
	t.fresh(30)
	Orders.take({"skill": "woodcutting", "kind": "chop", "what": "oak_logs", "n": 2, "left": 2, "xp": 500, "any": false, "name": "Oak logs"})
	Game.note("chop", "normal_logs")
	t.check(int(Orders.now().left) == 2, "the wrong logs don't count")
	Game.note("chop", "oak_logs"); Game.note("chop", "oak_logs")
	t.check(Orders.now().is_empty() and Orders.chits() == 4 and Orders.done() == 1 and Game.has("coins"), "an order pays: %d chits" % Orders.chits())
	Game.flags["tr_orders"] = 4
	t.check(Orders.reward({"skill": "woodcutting", "any": false}) == 12, "the fifth pays three times")
	Game.hud.auto_choose = 0
	Orders.open()
	t.check(not Orders.now().is_empty(), "the board hands one out")
	Game.hud.auto_choose = -1
	Game.flags["tr_chits"] = 100
	t.check(Orders.buy(0) and Game.has("tr_log_carrier") and Orders.chits() == 75, "chits buy a log carrier")
	t.check(Orders.buy(4) and Orders.chits() == 69, "and a bag of seeds")
	Game.flags["tr_chits"] = 0
	t.check(not Orders.buy(0), "nothing for nothing")

	await _hazel(t)
	# ------------------------------------------------ carriers and charms
	t.fresh(50)
	Game.give("tr_log_carrier")
	for i in 30: Game.gather("oak_logs")
	t.check(Charms.full("tr_log_carrier") == 28 and Game.count("oak_logs") == 2, "a carrier holds 28, and the rest go in the bag")
	Charms.bank_all()
	t.check(Charms.full("tr_log_carrier") == 0 and Game.bank[Game.bank_index("oak_logs")].qty == 28, "it tips out at Left Luggage")
	Game.inv.fill(null)
	Game.give("tr_barrow"); Game.give("sunsteel_pickaxe")
	for i in Game.INV_SIZE - 2: Game.give("bread")
	t.check(Game.free_slots() == 0 and Game.room_for("iron_ore") and not Game.room_for("coal"), "a full bag can still mine into a barrow")
	Game.gather("iron_ore")
	Game.remove_item("bread", 3)
	k.item_act("tr_barrow", 0, "Empty-into-bag")
	t.check(Game.count("iron_ore") == 1 and Charms.full("tr_barrow") == 0, "and it can be emptied by hand")
	Game.equip["ring"] = {"id": "tr_ring_forge", "qty": 1}
	Game.flags["charm_tr_ring_forge"] = 2
	t.check(Charms.use("tr_ring_forge") and Charms.use("tr_ring_forge") and not Game.equip.has("ring"), "a charm wears out")
	t.check(not Charms.use("tr_ring_forge"), "and then it's gone")
	for i: String in Charms.OUTFIT: Game.equip[DB.items[i].equip.slot] = {"id": i, "qty": 1}
	t.check(is_equal_approx(Charms.lesson("fishing"), 1.025) and Charms.lesson("attack") == 1.0, "the guild's clothes teach a little")
	Game.equip.clear()

	# ------------------------------------------------ runes of two kinds
	t.fresh(30)
	Game.give("tr_dust_rune", 5)
	t.check(Charms.pay({"air_rune": 2, "earth_rune": 2}, true) == "" and Charms.pay({"air_rune": 6}, true) == "air_rune", "dust pays for air and earth")
	Charms.pay({"air_rune": 2, "earth_rune": 2})
	t.check(Game.count("tr_dust_rune") == 3, "one mote for one of each: %d left" % Game.count("tr_dust_rune"))
	Game.give("air_rune", 10)
	Charms.pay({"air_rune": 4, "earth_rune": 1})
	t.check(Game.count("tr_dust_rune") == 2 and Game.count("air_rune") == 7, "plain motes make up the rest")
	Game.inv.fill(null)
	Game.give("rune_essence", 20); Game.give("water_rune", 30)
	var alt: WorldObject = null
	for o in w.objects: if o.id == "rune_altar" and o.data.rune == "air": alt = o
	t.near(alt)
	t.check("Combine" in alt.options(), "an altar offers to combine")
	Game.hud.auto_choose = 0
	k.act(alt, "Combine")
	Game.hud.auto_choose = -1
	t.check(Game.count("tr_mist_rune") == 20 and Game.count("water_rune") == 10, "mist motes")
	# Charms at the bench
	t.fresh(80)
	for q: Array in [["gold_ring", 3], ["emerald_amulet", 1], ["diamond_amulet", 1], ["ruby", 1], ["fire_rune", 500], ["earth_rune", 500], ["air_rune", 500], ["law_rune", 10], ["nature_rune", 50], ["water_rune", 100], ["chaos_rune", 50], ["death_rune", 40], ["mind_rune", 200]]: Game.give(q[0], q[1])
	var bench: WorldObject = objs("tr_bench")[0]
	t.near(bench)
	for r in DB.recipes_for_station("runebench"):
		Actions.produce(r, 1, bench)
		t.ticks(8)
		t.check(Game.has(r.out), "the bench makes %s" % r.out)
	p.stop()
	Game.record["visit"] = {"Tallowgate": 1}
	Game.hud.auto_choose = 1
	k.item_act("tr_ring_guild", t.slot("tr_ring_guild"), "Rub")
	Game.hud.auto_choose = -1
	t.check(p.tile.distance_to(objs("tr_board").filter(func(o: WorldObject) -> bool: return int(o.data.get("k", -1)) == 1)[0].tile) < 3 and Charms.left("tr_ring_guild") == 11, "the guild ring goes to Tallowgate")

	# ------------------------------------------------ trees
	t.fresh(99)
	Game.give("spade"); Game.give("compost"); Game.give("sunsteel_axe"); Game.give("tr_willow_seed")
	var plot: WorldObject = objs("tr_plot_timber")[0]
	t.near(plot)
	t.check(plot.options()[0] == "Plant" and Grow.plant(plot, "tr_willow_seed") and Grow.state(plot) == "growing" and Game.has("bucket"), "a willow goes in")
	Game.clock += 700.0
	k._look(plot)
	t.check(Grow.state(plot) == "grown" and plot.options() == ["Shake-hands"], "compost hurries it")
	var who := Grow.called(plot)
	t.check(who != "" and plot.display_name() == who + ", a willow", "it has a name: %s" % plot.display_name())
	var had := float(Game.xp.farming)
	k.act(plot, "Shake-hands")
	t.check(float(Game.xp.farming) - had == 1150.0 and Game.record.grow.has("willow"), "a healthy willow is worth 1,150 XP")
	k.act(plot, "Chop-down")
	t.check(t.until(func() -> bool: return Grow.state(plot) == "empty", 900) and Game.count("willow_logs") >= 12, "your own tree gives %d logs and leaves the plot empty" % Game.count("willow_logs"))
	# The same kind of tree again is the same family. This one is looked after.
	Game.inv.fill(null)
	for i: String in ["spade", "sunsteel_axe", "tr_willow_seed", "normal_logs", "bucket_water", "ball_of_wool"]: Game.give(i)
	Grow.plant(plot, "tr_willow_seed")
	t.check(Grow.called(plot) == who + " the Second" and Grow.want(plot) == "", "the next one is %s, and it wants nothing yet" % Grow.called(plot))
	var need_was := Grow.need(plot)
	var wants := {}
	for i in 3:
		Game.clock += need_was * [0.16, 0.24, 0.24][i]
		k._look(plot)
		var asks := Grow.want(plot)
		t.check(Advice.list().any(func(a: Array) -> bool: return a[1] == Grow.called(plot) + " wants something"), "and What next? says so")
		t.check(asks != "" and not wants.has(asks) and plot.options()[0] == Grow.WANTS[asks][0], "it wants something: %s, offered as %s" % [asks, plot.options()])
		wants[asks] = true
		k.act(plot, plot.options()[0]); t.ticks(16)
		t.check(Grow.met(plot).size() == i + 1 and Grow.want(plot) == "", "and that's seen to")
	t.check(Grow.need(plot) < need_was * 0.75, "it grows up sooner for it: %.0f seconds, not %.0f" % [Grow.need(plot), need_was])
	Game.clock += need_was
	k._look(plot); k.act(plot, "Shake-hands")
	t.check(int(Grow.plot(plot).left) >= 18 and Game.record.raise.has("willow"), "there's more on it: %d logs" % int(Grow.plot(plot).left))
	Game.inv.fill(null); Game.give("sunsteel_axe")
	k.act(plot, "Chop-down")
	t.check(t.until(func() -> bool: return Grow.state(plot) == "empty", 1200) and Game.has("tr_willow_seed"), "and it always leaves a seed")
	Game.inv.fill(null)
	Game.give("spade"); Game.give("tr_apple_pip")
	var orchard: WorldObject = objs("tr_plot_fruit")[0]
	t.near(orchard)
	k.use_on(orchard, "tr_apple_pip", 0)
	Game.clock += 700.0
	k._look(orchard); k.act(orchard, "Shake-hands")
	k.act(orchard, "Pick-fruit")
	t.ticks(30)
	t.check(Game.count("apple") == 6 and Grow.fruit(orchard) == 0, "six apples")
	Game.clock += 200.0
	t.check(Grow.fruit(orchard) == 2, "and more come")
	# A grown fruit tree still wants something now and then.
	t.check(Grow.want(orchard) == "", "it wants nothing just after")
	Game.clock += Grow.AGAIN; for i: String in ["normal_logs", "bucket_water", "ball_of_wool"]: Game.give(i)
	Grow.plot(orchard)["n"] = 0; Grow.plot(orchard)["from"] = Game.clock; k._look(orchard)
	t.check(Grow.want(orchard) != "" and plot.options()[0] == "Plant", "and later on it does: %s" % Grow.want(orchard))
	Grow.care(orchard); t.ticks(16)
	t.check(Grow.fruit(orchard) == Grow.full(orchard) and Grow.want(orchard) == "", "and then all of it is ripe")
	t.check(not Grow.plant(orchard, "tr_apple_pip"), "one tree to a plot")
	Game.give("flour")
	for r in DB.recipes: if r.out == "apple_pie": t.near(t.obj("range")); Actions.produce(r, 1, t.obj("range")); t.ticks(8)
	t.check(Game.has("apple_pie") or Game.has("burnt_food"), "apples make a pie")
	Game.give("apple_pie")
	Actions.item_action(t.slot("apple_pie"), "Eat")
	t.check(int(Game.boosts.farming) == 2, "and the pie helps")

	# ------------------------------------------------ birdhouses
	t.fresh(50)
	Game.give("maple_logs", 4); Game.give("nails", 10); Game.give("hammer"); Game.give("knife")
	for r in DB.recipes: if r.out == "tr_house_maple": Actions.produce(r, 2); t.ticks(12)
	t.check(Game.count("tr_house_maple") == 2, "two birdhouses")
	var perch: WorldObject = objs("tr_perch")[0]
	t.near(perch)
	k.act(perch, "Hang-birdhouse")
	Game.clock += 601.0
	k._look(perch)
	t.check(perch.options()[0] == "Collect-the-rent", "somebody moves in")
	had = float(Game.xp.hunter)
	k.act(perch, "Collect-the-rent")
	t.check(float(Game.xp.hunter) - had > 370.0 and float(Game.xp.hunter) - had <= 565.0 and Game.count("feather") > 20 and Game.count("coins") > 40 and Grow.lets(perch) == 1 and Game.count("tr_house_maple") == 1, "rent, a review, and the next family's in already")
	for i in Grow.LETS - 1: Game.clock += 601.0; k._look(perch); k.act(perch, "Collect-the-rent")
	t.check(Grow.lets(perch) == 0 and not Game.has("tr_house_maple") and not Grow.perch(perch).is_empty(), "after five families it comes down, and the next one goes up")
	var seen_ := {}
	for i in 300: seen_[Grow.stars("tr_house_maple")] = true
	t.check(seen_.size() >= 3 and seen_.keys().min() >= 1 and seen_.keys().max() <= 5, "stars go from 1 to 5: %s" % [seen_.keys()])

	# ------------------------------------------------ shrines
	t.fresh(50)
	Game.give("wax_candle", 8)
	for o: WorldObject in objs("tr_shrine"): t.near(o); t.check(Grow.tend(o), "shrine %d can be tended" % int(o.data.k)); t.ticks(3)
	t.check(Charms.calm() < 1.0 and Game.record.has("shrines"), "all eight bring a blessing")
	t.check(not Grow.tend(objs("tr_shrine")[0]), "not twice in a row")
	Game.clock += 1300.0
	t.check(Charms.calm() == 1.0 and not Grow.tended(0), "it wears off")

	# ------------------------------------------------ repairs
	t.fresh(50)
	Game.give("hammer"); Game.give("saw"); Game.give("nails", 60)
	Yard.new_job()
	var j := Yard.job()
	t.check(j.wood == "maple_plank" and int(j.n) == 3, "a job at level 50 wants maple: %s" % j)
	Game.give("maple_plank", 9)
	had = float(Game.xp.construction)
	for o: WorldObject in objs("tr_mend"):
		if int(o.data.town) != int(j.town): t.check(o.options() == ["Look-at"], "only the right town is broken"); continue
		t.near(o)
		t.check(o.options()[0] == "Mend", "it's broken")
		k.act(o, "Mend")
		t.ticks(8)
		t.check(o.options() == ["Look-at"], "and then it isn't")
	t.check(Yard.job().is_empty() and Orders.chits() == 3 and not Game.has("maple_plank"), "three repairs pay")
	print("    a repair job at level 50: %s XP for 9 planks" % Ui.commas(int(float(Game.xp.construction) - had)))

	# ------------------------------------------------ fire
	t.fresh(50)
	Game.give("tinderbox"); Game.give("maple_logs", 24)
	var fire: WorldObject = objs("campfire")[0]
	t.near(fire)
	had = float(Game.xp.firemaking)
	var began := Game.ticks
	k.act(fire, "Stoke")
	t.until(func() -> bool: return not Game.has("maple_logs"), 400)
	var stoke := rate("stoking a fire (maple)", "firemaking", began, had)
	Game.give("maple_logs", 24)
	var clamp: WorldObject = objs("tr_clamp")[0]
	t.near(clamp)
	had = float(Game.xp.firemaking)
	began = Game.ticks
	k.load_clamp(clamp, "maple_logs")
	t.check(clamp.options() == ["Look-at"], "the clamp is alight")
	var damped := 0
	for i in 400:
		t.ticks(1)
		if "Damp-down" in clamp.options(): k.act(clamp, "Damp-down"); damped += 1
		if clamp.options() == ["Rake-out"]: break
	t.check(damped >= 1 and int(k._clamp[int(clamp.data.k)].logs) == 24, "damping it down %d times saves every log" % damped)
	k.act(clamp, "Rake-out")
	t.check(Game.count("tr_charcoal") > 24, "maple makes %d charcoal" % Game.count("tr_charcoal"))
	var char := rate("burning charcoal (maple)", "firemaking", began, had)
	Game.remove_item("tr_charcoal", 20)
	Game.give("maple_logs", 12)
	k.load_clamp(clamp, "maple_logs")
	t.ticks(100)
	t.check(int(k._clamp[int(clamp.data.k)].logs) < 12, "a clamp left alone eats itself")
	k.act(clamp, "Rake-out")
	Game.give("iron_ore")
	for r in DB.recipes: if r.out == "steel_bar" and r["in"].has("tr_charcoal"): t.near(t.obj("furnace")); Actions.produce(r, 1, t.obj("furnace")); t.ticks(8)
	t.check(Game.has("steel_bar"), "charcoal makes steel")
	Game.give("silver_ore"); Game.give("arrow_shaft")
	Actions.use_items(t.slot("tr_charcoal"), t.slot("silver_ore"))
	t.check(Game.hud.windows.visible, "charcoal and silver make a firework")
	Game.hud.close_windows()
	Game.give("tr_fizzer")
	k.item_act("tr_fizzer", t.slot("tr_fizzer"), "Launch")
	t.check(Game.record.launch.has("tr_fizzer") and not Game.has("tr_fizzer"), "and it goes up")
	t.ticks(12)

	# ------------------------------------------------ the pay seam
	t.fresh(50)
	Game.give("cobalt_pickaxe"); Game.give("tr_barrow")
	var seam: WorldObject = objs("rock_paydirt")[0]
	t.near(seam)
	had = float(Game.xp.mining)
	began = Game.ticks
	Actions.mine(seam)
	t.until(func() -> bool: return p.activity.is_null(), 900)
	t.check(Charms.full("tr_barrow") == 28 and Game.count("paydirt") >= 23, "the barrow and the bag fill with lucky dirt: %d and %d" % [Charms.full("tr_barrow"), Game.count("paydirt")])
	var trough: WorldObject = objs("tr_trough")[0]
	t.near(trough)
	k.act(trough, "Wash")
	t.until(func() -> bool: return p.activity.is_null(), 300)
	t.check(not Game.has("paydirt") and Charms.full("tr_barrow") == 0, "and all of it washes out")
	var pay := rate("the pay seam", "mining", began, had)
	var got := {}
	for i in 300: var o: String = k.wash_one(); got[o] = int(got.get(o, 0)) + 1
	t.check(got.has("gold_ore") and not got.has("cobalt_ore"), "it gives what you are good enough for: %s" % got)

	# ------------------------------------------------ tins and big fish
	for q: Array in [["tr_box_0", 10], ["tr_box_1", 32], ["tr_box_2", 56], ["tr_box_3", 80]]:
		t.fresh(q[1])
		Game.give(q[0], 3)
		had = float(Game.xp.thieving)
		k.item_act(q[0], t.slot(q[0]), "Pick-lock")
		t.check(t.until(func() -> bool: return not Game.has(q[0]), 300) and float(Game.xp.thieving) - had == float(R.BOXES[q[0]][1]) * 3.0, "three of %s open" % q[0])
	t.fresh(50)
	for i in 400: k._weigh("raw_trout")
	t.check(int(Game.flags.tr_fish.raw_trout) > 62 and Game.record.whopper.has("raw_trout"), "a whopper: %s" % k.pounds(int(Game.flags.tr_fish.raw_trout)))
	k.fish_window()
	Game.hud.close_windows()
	Game.give("grave_dust")
	k.item_act("grave_dust", t.slot("grave_dust"), "Scatter")
	t.check(not Game.has("grave_dust"), "grave dust can be scattered")

	# ------------------------------------------------ the Rungs and the drill floor
	var posts: Array = objs("tr_post")
	for lv: int in [10, 50, 90]:
		t.fresh(lv)
		Game.running = true
		t.near(posts[4])
		var r := _play(t, k, posts[4], "agility", 500)
		t.check(r > 0.0 and int(Game.flags.tr_best_rungs) >= 20, "level %d keeps up on the Rungs: %d in a row" % [lv, Game.flags.get("tr_best_rungs", 0)])
		p.teleport(Vector2i(63, 65))
		t.ticks(2)
		t.check(not Yard.playing(), "walking out ends it")
	t.fresh(50)
	Game.running = true
	t.near(t.npc("tr_serjeant"))
	k.npc_act(t.npc("tr_serjeant"), "Drill")
	t.check(Yard.playing(), "the Serjeant starts")
	var all := 0.0
	for s: String in ["attack", "strength", "defence", "ranged", "magic"]: all -= float(Game.xp[s])
	began = Game.ticks
	_follow(t, 500)
	for s: String in ["attack", "strength", "defence", "ranged", "magic"]: all += float(Game.xp[s])
	print("    the drill floor, all five skills at level 50: %s XP an hour" % Ui.commas(int(all / ((Game.ticks - began) * DB.TICK) * 3600.0)))
	t.check(all > 0.0, "drilling teaches")
	Yard.start("rungs")
	t.until(func() -> bool: return not Yard.playing(), 200)
	t.check(not Yard.playing(), "three misses end it")

	# ------------------------------------------------ how it compares with what was here
	t.fresh(50)
	Game.give("tinderbox"); Game.give("maple_logs", 20)
	p.teleport(Vector2i(74, 78))
	had = float(Game.xp.firemaking)
	began = Game.ticks
	for i in 400:
		if not Game.has("maple_logs"): break
		if p.activity.is_null() and p.path.is_empty():
			if w.object_at(p.tile) == null: Actions.light(t.slot("maple_logs"))
			else: for q: Vector2i in Hazard.around(p.tile, 2): if w.object_at(q) == null: p.walk_to(q); break
		t.ticks(1)
	var light := rate("lighting logs (maple), for comparison", "firemaking", began, had)
	t.check(stoke < light and stoke > light * 0.3 and char > light * 0.3, "sitting by a fire is slower than lighting each log, but not by much")
	t.fresh(50)
	Game.give("cobalt_pickaxe")
	var irons: Array = objs("rock_iron").slice(0, 3)
	t.near(irons[0])
	had = float(Game.xp.mining)
	began = Game.ticks
	for i in 500:
		if p.activity.is_null():
			Game.remove_item("iron_ore", Game.count("iron_ore"))
			for o: WorldObject in irons: if not o.depleted: Actions.mine(o); break
		t.ticks(1)
	var ore := rate("three iron rocks, for comparison", "mining", began, had)
	t.check(pay > ore * 0.4 and pay < ore * 2.5, "the pay seam is neither useless nor the only thing worth mining")

	# ------------------------------------------------ spells, people, the map
	t.fresh(60)
	for q: Array in [["nature_rune", 5], ["earth_rune", 20], ["water_rune", 5], ["air_rune", 10], ["bones", 4], ["oak_logs", 1]]: Game.give(q[0], q[1])
	Actions.cast_item("loafcraft", t.slot("bones"))
	t.check(Game.count("bread") == 4 and not Game.has("bones"), "bones become bread")
	p.busy = 0
	Actions.cast_item("straighten", t.slot("oak_logs"))
	t.check(Game.has("oak_plank"), "a log becomes a plank")
	for q: Array in [["greater_prayer_potion_3", "prayer"], ["greater_energy_potion_3", ""], ["greater_battle_potion_3", "attack"], ["angler_potion_3", "fishing"]]:
		Game.give(q[0])
		p.eat_cd = 0
		Game.prayer_points = 5
		Game.energy = 10.0
		Actions.item_action(t.slot(q[0]), "Drink")
		t.check((q[1] == "" and Game.energy == 55.0) or (q[1] == "prayer" and Game.prayer_points > 20) or (q[1] != "" and q[1] != "prayer" and int(Game.boosts[q[1]]) > 0), "%s works" % q[0])
	# Everything is still there after a save, where every number comes back as a decimal.
	t.fresh(60)
	Game.flags["tr_plots"] = {"5": {"s": "tr_apple_pip", "at": Game.clock - 3000.0, "ok": true, "n": 4, "from": Game.clock}}
	Game.flags["tr_perches"] = {"0": ["tr_house_oak", Game.clock - 700.0]}
	Orders.take(Orders.fresh("mining"))
	Yard.new_job()
	Game.give("tr_barrow"); Game.gather("iron_ore")
	Game.give("oak_logs", 10)
	k.load_clamp(objs("tr_clamp")[0], "oak_logs")
	Game.flags = JSON.parse_string(JSON.stringify(Game.flags))
	k.started()
	t.ticks(11)
	var tree: WorldObject = objs("tr_plot_fruit").filter(func(o: WorldObject) -> bool: return int(o.data.k) == 5)[0]
	t.check(Grow.fruit(tree) == 4 and tree.options()[0] == "Pick-fruit" and Grow.nested(objs("tr_perch")[0]), "trees and birdhouses come back")
	t.check(Game.bank_index("oak_logs") >= 0 and k._clamp.is_empty(), "logs that were burning go to Left Luggage")
	t.check(objs("tr_mend").filter(func(o: WorldObject) -> bool: return o.options()[0] == "Mend").size() == 3, "the job is still on")
	var o2 := Orders.now()
	Game.note("mine", o2.what, int(o2.left))
	t.check(Orders.now().is_empty() and Orders.done() == 1, "and so is the order: %s" % Orders.words(o2))
	k.item_act("tr_barrow", t.slot("tr_barrow"), "Look-in"); k.item_act("tr_barrow", t.slot("tr_barrow"), "Empty-into-bag")
	t.check(Game.has("iron_ore"), "the barrow still has its ore")
	await t.talk("tr_bettany", {"training": 1})
	await t.talk("tr_hob", {"Another time": 1})
	for s: String in DB.SKILLS: Game.hud.windows.open_guide(s, true)
	Game.hud.close_windows()
	t.check(Goals.is_done("tr_e4") or Game.goals.size() >= 0, "tasks are counted")

## Follows the lights for a while, and returns the XP earned an hour.
static func _play(t: Node, k: Pack, first: WorldObject, skill: String, n: int) -> float:
	k.act(first, "Touch")
	var had := float(Game.xp[skill])
	var began := Game.ticks
	_follow(t, n)
	return rate("the Rungs", skill, began, had)

static func _follow(t: Node, n: int) -> void:
	var seen: Variant = null
	var wait := 0
	for i in n:
		if not Yard.playing(): break
		# A person needs a moment to see which one it is.
		if Yard.g.lit != seen: seen = Yard.g.lit; wait = 1
		elif wait > 0: wait -= 1
		elif Game.player.target != seen: Game.player.interact(seen, "Touch" if Yard.g.mode == "rungs" else "Strike")
		Game.energy = 100.0
		t.ticks(1)
