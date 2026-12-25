extends "res://tests/run_tests.gd"
## XP an hour from standing at the best tree, rock or water for each level, with the tools of that level. Real blows, no rings caught.
func run() -> void:
	w = main.world; p = w.player
	if Game.hud.title: Game.hud.title.queue_free(); Game.hud.title = null
	Game.hud.show_game_ui(true); main.begin(); main.playing = false; Crowd.clear()
	await get_tree().process_frame
	var tiers := ["bronze", "iron", "steel", "cobalt", "verdite", "sunsteel"]
	for lv: int in [57, 62, 66, 70, 75, 80, 85, 88, 92, 95, 99]:
		fresh(lv)
		var ti := clampi([1, 10, 20, 40, 60, 80].filter(func(x: int) -> bool: return x <= lv).size() - 1, 0, 5)
		Game.add_item("%s_axe" % tiers[ti])
		var l: Array = []
		for id: String in DB.TREES:
			var t: Dictionary = DB.TREES[id]
			if int(t.level) > lv: continue
			var s := {"act": "chop", "skill": "woodcutting", "tool": "axe", "level": int(t.level), "hard": float(t.hard), "xp": float(t.xp), "n": int(t.logs), "easy": 0}
			l.append([int(float(t.xp) * int(t.logs) / (Toil.minutes(s, Game.best_tool("axe", "woodcutting")) + 0.08) * 60.0), id])
		l.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
		print("L W %d " % lv, l.slice(0, 6))
	for lv: int in [1, 4, 9, 12, 17, 25, 32, 40, 47, 52, 58, 62, 66, 70, 74, 80, 83, 86, 88, 90, 95, 99]:
		fresh(lv); var out := "L F %d" % lv
		for f: String in DB.FISHING:
			var l: Array = DB.FISHING[f]["catch"]
			if int(l[-1][1]) > lv: continue
			var tot := 0.0; var pulls := 0.0
			for i in 1500: var c: Array = Reel.bite(l); tot += float(c[2]) * Reel.lesson(int(c[1])); pulls += maxf(1.0, 1.0 / maxf(0.001, Reel.pull(int(c[1]), l)))
			var x := tot / (pulls * 5 * DB.TICK) * 3600.0
			if x > 15000 or lv < 20: out += " %s %dk" % [f, x / 1000]
		print(out)
	get_tree().quit()
