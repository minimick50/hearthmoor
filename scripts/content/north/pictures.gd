extends RefCounted
## Eight pictures of this pack.
static func run(k: Pack, t: Node) -> void:
	for s: String in Game.xp: Game.xp[s] = float(DB.xp_for(55))
	Game.hp = 55
	for q: String in ["cake", "ledger", "post", "charcoal", "canary", "ogre", "thieves"]: Game.quests[q] = 100
	Game.flags["tea"] = 1
	Game.flags["colm_free"] = 1
	Game.give("lantern")
	k.started()
	t.go(28, 48, 0, 30, 15)
	Game.hud.windows.open_map("land"); await t.snap("map", 1.0); Game.hud.close_windows()
	Game.hud.show_game_ui(false)
	await t.snap("hollow", 0.8)
	t.go(21, 77, 0, 38, 14); await t.snap("clearing", 0.8)
	t.go(56, 61, 0, 36, 12); await t.snap("postbox", 0.8)
	var c: WorldObject = k.things("lock_stall")[0]
	t.go(c.tile.x + 1, c.tile.y + 3, 0, 36, 12); await t.snap("locks", 0.8)
	var r: Vector2i = k.at("The Rootcellar", 33, 56)
	t.go(r.x, r.y, 0, 42, 14); await t.snap("rootcellar", 0.8)
	r = k.at("Ironback Deep, level 1", 21, 20)
	t.go(r.x, r.y, -30, 42, 14); await t.snap("fork", 0.8)
	r = k.at("Nan's Back Room", 10, 13)
	t.go(r.x, r.y, 0, 42, 15); await t.snap("den", 0.8)
