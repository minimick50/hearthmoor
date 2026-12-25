extends "res://tests/run_tests.gd"
## Which ticks take far longer than the rest, and which part of them it is.
func run() -> void:
	w = main.world; p = w.player
	if Game.hud.title: Game.hud.title.queue_free(); Game.hud.title = null
	Game.hud.show_game_ui(true); main.begin(); main.title_spin = false; main.playing = false; fresh(60)
	for i in 60: await get_tree().process_frame
	var parts := {"beat": Beat.tick, "wary": Wary.tick, "wake": w._wake, "player": p.tick, "packs": Packs.tick, "crowd": Crowd.tick, "upkeep": w._player_upkeep, "region": w.region_check, "save": Game.save_game,
		"npcs": func() -> void: for n: Npc in w.npcs.duplicate(): if not n is Adventurer and (n.dead or n.target != null or n.awake): n.tick()}
	var worst := {}; var all := {}
	for k: String in parts: worst[k] = []; all[k] = 0.0
	for i in 2500:
		Game.ticks += 1; Game.clock += DB.TICK; Game.hp = 60
		for k: String in parts:
			if k == "save" and i % 250 != 0: continue
			var a := Time.get_ticks_usec(); parts[k].call(); var ms := (Time.get_ticks_usec() - a) / 1000.0
			all[k] += ms; if ms > 2.0: worst[k].append(snappedf(ms, 0.1))
		if i % 25 == 0: await get_tree().process_frame
	for k: String in parts: worst[k].sort(); worst[k].reverse(); print("SPIKE %s: mean %.3f, over 2 ms %d times of 2500, worst %s" % [k, all[k] / 2500.0, worst[k].size(), worst[k].slice(0, 8)])
	get_tree().quit()
