extends RefCounted
## Pictures of the pack. WHICH picks a set.
const WHICH := 0
static func run(k: Pack, t: Node) -> void:
	for s: String in DB.SKILLS: Game.xp[s] = float(DB.xp_for(80))
	Game.hp = 80
	if WHICH == 0:
		t.go(60, 27, 0, 30, 15); await t.snap("lodge", 1.5)
		t.go(44, 10, 0, 38, 15); await t.snap("chapel", 1.2)
		t.go(61, 20, 10, 40, 15); await t.snap("graves", 1.0)
		t.go(154, 104, 20, 32, 19); await t.snap("gull", 1.5)
		t.go(150, 139, 0, 34, 18); await t.snap("shoal", 1.2)
		t.go(213, 104, 0, 38, 17); await t.snap("salt", 1.2)
		t.go(228, 107, 60, 30, 18); await t.snap("bridge", 1.2)
		t.go(242, 105, 0, 38, 16); await t.snap("farkey", 1.2)
	if WHICH == 1:
		t.go(230, 55, 0, 34, 19); await t.snap("hall", 1.5)
		t.go(209, 53, 0, 38, 17); await t.snap("village", 1.2)
		t.go(228, 27, 0, 38, 18); await t.snap("upper", 1.2)
		t.go(262, 34, 0, 30, 18); await t.snap("mammoth_ice", 1.2)
		t.go(270, 9, -60, 35, 17); await t.snap("floe", 1.2)
		t.go(171, 23, 0, 26, 21); await t.snap("cone", 1.2)
		t.go(161, 40, 0, 40, 14); await t.snap("cole", 1.0)
		t.go(148, 57, 0, 40, 17); await t.snap("clinker", 1.0)
	if WHICH == 2:
		for a: Array in [["road1", "The King's Road", 12, 24, 0, 42, 15], ["road2", "The King's Road", 40, 20, -60, 38, 16], ["undertow", "The Undertow", 28, 11, -40, 42, 16], ["cove", "The Smugglers' Cove", 18, 14, -30, 40, 17], ["hallin", "The Quiet Hall", 12, 16, 0, 44, 18], ["ice", "Under the Ice", 20, 13, -20, 40, 15], ["tubes", "The Lava Tubes", 28, 38, 0, 40, 15], ["nest", "The Lava Tubes", 12, 15, 0, 40, 18], ["lamp", "The Gull Rock Light", 8, 11, 0, 24, 12]]:
			var at: Vector2i = k.spot(a[1], a[2], a[3])
			t.go(at.x, at.y, a[4], a[5], a[6]); await t.snap(a[0], 1.2)
	if WHICH == 3:
		t.go(222, 26, 10, 36, 19); await t.snap("upper", 1.5)
		t.go(230, 55, -10, 32, 18); await t.snap("hall", 1.2)
		t.go(158, 104, 0, 28, 12); await t.snap("door", 1.2)
		for q: String in ["light", "trade", "jarl", "cole", "pieces", "lorn", "king"]: Game.quests[q] = 100
		Game.flags["tubes"] = 3; Game.flags["egg_home"] = 1; Game.flags["graves"] = 15
		k.refresh()
		t.go(212, 54, 30, 34, 17); await t.snap("thawed", 1.5)
		for a: Array in [["cove", "The Smugglers' Cove", 20, 13, -20, 36, 16], ["cove2", "The Smugglers' Cove", 10, 20, 20, 42, 14], ["nest", "The Lava Tubes", 12, 15, 0, 38, 18], ["hounds", "The Lava Tubes", 46, 16, 0, 42, 16]]:
			var at: Vector2i = k.spot(a[1], a[2], a[3])
			t.go(at.x, at.y, a[4], a[5], a[6]); await t.snap(a[0], 1.2)
	if WHICH == 4:
		for q: String in ["light", "trade", "jarl", "cole", "pieces", "lorn", "king"]: Game.quests[q] = 100
		Game.flags["tubes"] = 3; Game.flags["egg_home"] = 1
		k.refresh()
		for a: Array in [["bess", "The Smugglers' Cove", 22, 12, 20], ["jarl", "The Quiet Hall", 12, 9, 40], ["matriarch", "The Lava Tubes", 13, 14, 23]]:
			var at: Vector2i = k.spot(a[1], a[2], a[3])
			t.go(at.x, at.y, 0, 40, 15)
			Game.hp = 9999
			{"bess": k.Isles.challenge, "jarl": k.North.fight, "matriarch": k.North.challenge}[a[0]].call()
			Game.auto_retaliate = false
			while Game.ticks % 20 != 1: await t.get_tree().process_frame
			t.main.focus = Game.player.position
			await t.snap(a[0], 0.2)
			Game.player.stop(); Game.hp = 9999
		for a: Array in [["crabs", Vector2i(150, 134), 0], ["ghoul", Vector2i(39, 9), 0], ["mammoth", Vector2i(265, 33), 0], ["folk", Vector2i(66, 25), 0], ["sea", Vector2i(188, 100), 0]]:
			t.go(a[1].x, a[1].y, a[2], 32, 9); await t.snap(a[0], 1.2)
	if WHICH == 5:
		t.go(230, 55, -10, 32, 18); await t.snap("hall", 1.5)
		t.go(222, 27, 0, 36, 19); await t.snap("upper", 1.2)
		t.go(148, 57, 0, 40, 17); await t.snap("clinker", 1.0)
		t.go(265, 33, 20, 34, 17); await t.snap("floe", 1.2)
		t.go(266, 15, -40, 34, 17); await t.snap("floe2", 1.2)
		var at: Vector2i = k.spot("The Gull Rock Light", 8, 10)
		t.go(at.x, at.y, 30, 30, 11); await t.snap("lamp", 1.2)
