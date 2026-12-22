extends RefCounted
## Pictures of the Unders.
const R := preload("res://scripts/content/delves/rows.gd")

static func run(t: Node, pack: Pack) -> void:
	for s: String in DB.SKILLS: Game.xp[s] = float(DB.xp_for(80))
	Game.hp = Game.max_hp()
	var want := OS.get_environment("DELVE").split(",", false)
	if want.is_empty() or "0" in want:
		for n in Game.world.npcs: if n.id == "dl_orla": t.go(n.tile.x, n.tile.y + 1, 0, 40, 9)
		await t.snap("orla", 1.5)
		Game.flags["dl_15"] = 3; Game.flags["dl_20"] = 1; Game.flags["dl_marks"] = 42
		pack.window()
		await t.snap("list", 0.5)
		Game.hud.close_windows()
		Game.flags.erase("dl_15"); Game.flags.erase("dl_20")
	for d in R.ALL:
		var lv: int = d.lv
		if not want.is_empty() and not str(lv) in want: continue
		var m: Vector2i = pack.mouth(lv)
		t.go(m.x, m.y, 0, 42, 11)
		await t.snap("d%d_way" % lv, 1.2)
		pack.enter(lv)
		var c := R.at(lv, 5, 6)
		if Game.world.is_blocked(c): c = R.at(lv, 1, 5)
		t.go(c.x, c.y, 0, 58, 15)
		await t.snap("d%d_trick" % lv, 1.6)
		var b := R.middle(lv) + Vector2i(0, 3)
		Game.auto_retaliate = false
		t.go(b.x, b.y, 0, 50, 15)
		await t.snap("d%d_boss" % lv, 2.0)
		Game.hp = Game.max_hp()
		Game.world.later(1, func() -> void: pass)
		await t.snap("d%d_fight" % lv, 3.6)
		Game.hp = Game.max_hp()
		pack.leave()
