extends "res://tests/run_tests.gd"
## What every recipe turns into, in money and in learning, by the hour, with nothing else going on.
func run() -> void:
	w = main.world; p = w.player
	if Game.hud.title: Game.hud.title.queue_free(); Game.hud.title = null
	Game.hud.show_game_ui(true); main.begin(); main.playing = false
	await get_tree().process_frame
	fresh(100)
	for r: Dictionary in DB.recipes:
		var cost := 0.0
		for i: String in r["in"]: cost += DB.worth(i) * int(r["in"][i])
		var got: float = DB.worth(r.out) * int(r.get("n", 1))
		var t := float(r.get("ticks", 3)) * DB.TICK
		print("R\t%s\t%s\t%d\t%s\t%.0f\t%.0f\t%.0f\t%.0f\t%s" % [r.out, r.skill, r.level, "over" if r.has("over") else "", cost, got, (got - cost) * 3600.0 / t, float(r.xp) * 3600.0 / t, ",".join(r["in"].keys().map(func(k: String) -> String: return "%s:%d" % [k, r["in"][k]]))])
	get_tree().quit()
