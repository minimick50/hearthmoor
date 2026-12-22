extends RefCounted
## Pictures of the trades.
const R := preload("res://scripts/content/trades/rows.gd")
const Grow := preload("res://scripts/content/trades/grow.gd")
const Yard := preload("res://scripts/content/trades/yard.gd")

static func run(t: Node, k: Pack) -> void:
	for s: String in DB.SKILLS: Game.xp[s] = float(DB.xp_for(60))
	Game.hp = 60
	var want := OS.get_environment("PART")
	var first := func(id: String, n := 0) -> WorldObject: return Game.world.objects.filter(func(o: WorldObject) -> bool: return o.id == id)[n]
	var look := func(o: WorldObject, name: String, zoom := 9.0, dz := 2) -> void:
		t.go(o.tile.x, o.tile.y + dz, 0, 40, zoom)
		await t.snap(name, 1.4)
	if want in ["", "a"]:
		await look.call(first.call("tr_door"), "door")
		var c := Vector2i.ZERO
		for z: Dictionary in Game.world.map.zones: if z.name == k.CELLAR: c = z.rect.position
		for q: Array in [["hall", 28, 11, 16], ["workshop", 28, 29, 16], ["rungs", 9, 12, 16], ["drill", 47, 11, 13]]:
			t.go(c.x + q[1], c.y + q[2], 0, 52, q[3])
			if q[0] == "rungs": Yard.start("rungs")
			if q[0] == "drill": Yard.start("drill")
			await t.snap(q[0], 1.4)
		Yard.stop()
		Game.hud.windows.open_guide("firemaking", true)
		await t.snap("ways", 0.4)
		Game.hud.close_windows()
		k.fish_window()
		await t.snap("fish", 0.4)
		Game.hud.close_windows()
	if want in ["", "b"]:
		Game.flags["tr_plots"] = {"0": {"s": "tr_maple_seed", "at": Game.clock - 3000.0, "ok": true, "left": 9}, "1": {"s": "tr_acorn", "at": Game.clock - 400.0}, "5": {"s": "tr_apple_pip", "at": Game.clock - 3000.0, "ok": true, "n": 6, "from": Game.clock}, "6": {"s": "tr_lemon_pip", "at": Game.clock - 100.0}}
		Game.flags["tr_perches"] = {"0": ["tr_house_oak", Game.clock - 900.0], "1": ["tr_house_oak", Game.clock]}
		Game.flags["tr_job"] = {"town": 0, "left": [0, 1, 2], "wood": "oak_plank", "n": 2}
		Yard.refresh_all()
		for o in Game.world.objects: k._look(o)
		for i in 2: await look.call(first.call("tr_plot_timber", i), "timber%d" % i)
		for i in 2: await look.call(first.call("tr_plot_fruit", i), "fruit%d" % i)
		for i in 2: await look.call(first.call("tr_perch", i), "perch%d" % i)
		for i in 3: await look.call(first.call("tr_mend", i), "mend%d" % i)
	if want in ["", "c"]:
		for i in 6: await look.call(first.call("tr_board", i + 1), "board%d" % i)
		for i in 3: await look.call(first.call("tr_shrine", i * 3), "shrine%d" % i)
		var cl: WorldObject = first.call("tr_clamp")
		Game.give("oak_logs", 20)
		k.load_clamp(cl, "oak_logs")
		await look.call(cl, "clamp")
		for i in 2: await look.call(first.call("rock_paydirt", i * 4), "seam%d" % i, 12.0)
		await look.call(first.call("tr_anglers"), "anglers")
