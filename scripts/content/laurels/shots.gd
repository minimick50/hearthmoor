extends RefCounted
## Pictures of the Laurels.
const Map := preload("res://scripts/content/laurels/map.gd")
const Grizel := preload("res://scripts/content/laurels/grizel.gd")

static func run(t: Node, _k: Pack) -> void:
	for s: String in DB.SKILLS: Game.xp[s] = float(DB.xp_for(90))
	Game.hp = 90
	var a := Map.AT
	if OS.get_environment("PART") in ["", "a"]:
		for q: Array in [["harbour", 36, 57, 0, 40, 18], ["lawn", 38, 39, 0, 42, 18], ["club", 36, 31, 0, 50, 14], ["grove", 56, 15, 0, 38, 20], ["mine", 13, 12, 0, 45, 18], ["pond", 58, 34, 0, 42, 17], ["gardens", 11, 35, 0, 45, 16], ["altar", 39, 10, 0, 42, 15]]:
			t.go(a.x + q[1], a.y + q[2], q[3], q[4], q[5])
			await t.snap("l_" + q[0], 1.6)
	if OS.get_environment("PART") in ["", "b"]:
		Game.flags["la_statues"] = {"0": true, "1": true, "2": true, "3": true, "4": true, "5": true}
		for o in Game.world.objects: if o.id == "la_plinth": _k._statue(o)
		t.go(a.x + 36, a.y + 51, 0, 32, 12)
		await t.snap("l_avenue", 1.6)
		for i: int in [1, 5]: t.go(a.x + Map.COURSE[i][0] + 1, a.y + Map.COURSE[i][1] + 2, 0, 38, 11); await t.snap("l_step%d" % i, 1.2)
		var c: Array = Game.world.map.plots[Map.CAVE]
		for q: Array in [["ogres", 22, 9], ["liches", 38, 10], ["drakes", 22, 26], ["door", 38, 26]]: t.go(c[0] + q[1], c[1] + q[2], 0, 48, 15); Game.hp = 90; await t.snap("l_" + q[0], 1.4)
		var g: Vector2i = Grizel.room().position
		t.go(g.x + 13, g.y + 16, 0, 46, 16)
		await t.snap("l_grizelda", 1.6)
		Grizel.start()
		await t.snap("l_fight", 5.2)
		Game.hp = 90
		await t.snap("l_fight2", 6.0)
		Game.hud.show_tab("prayer")
		await t.snap("l_prayer", 0.4)
