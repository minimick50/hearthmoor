extends "res://tests/run_tests.gd"
var res: Array = []
func cost(name_: String, fn: Callable, n := 60) -> void:
	var worst := 0.0; var a := Time.get_ticks_usec()
	for i in n: var b := Time.get_ticks_usec(); fn.call(); worst = maxf(worst, (Time.get_ticks_usec() - b) / 1000.0)
	res.append([(Time.get_ticks_usec() - a) / 1000.0 / n, name_, worst])
func show_(l: String) -> void:
	res.sort_custom(func(x: Array, y: Array) -> bool: return x[0] > y[0])
	print("PART %s: %s" % [l, ", ".join(res.slice(0, 16).map(func(x: Array) -> String: return "%s %.3f (%.1f)" % [x[1], x[0], x[2]]))]); res.clear()
func run() -> void:
	w = main.world; p = w.player
	if Game.hud.title: Game.hud.title.queue_free(); Game.hud.title = null
	Game.hud.show_game_ui(true); main.begin(); main.title_spin = false; fresh(60); Hours.held = 0.7; Weather.held = "rain"
	for t: Array in [["Hearthmoor", Vector2i(63, 65)], ["Tamarisk", Vector2i(364, 80)]]:
		Game.hp = 9999; p.teleport(t[1]); w.finish_drawing()
		for i in 25: await get_tree().process_frame
		for i in 6: w.tick()
		main.playing = false
		var d := 0.016
		cost("stream", w.stream); cost("light", w._light.bind(d)); cost("weather", Weather.frame.bind(d)); cost("shadows", w._shadows); cost("firelight", w._firelight); cost("sky", w._paint_sky.bind(d)); cost("mist", w._mist)
		cost("camera", main._update_camera.bind(d)); cost("hover", func() -> void: main._hover_at = Vector2.INF; main._hover()); cost("roofs", w.update_roofs.bind(main.cam.global_position)); cost("beat coming", Beat.coming); cost("beat bar", Game.hud.beat._process.bind(d)); cost("hours light", Hours.light); cost("mouse_over_ui", Game.hud.mouse_over_ui.bind(Vector2(300, 200)))
		show_(t[0] + " frame")
		cost("beat", Beat.tick); cost("sets", Sets.tick); cost("pockets", Pockets.tick); cost("graves", Graves.tick); cost("rounds", Rounds.tick); cost("wary", func() -> void: Wary._last = -99; Game.ticks += 1; Wary.tick()); cost("weather", Weather.tick)
		cost("wake", w._wake); cost("player", p.tick); cost("hazard", Hazard.tick); cost("packs", Packs.tick); cost("crowd", Crowd.tick); cost("together", Together.one.tick); cost("upkeep", w._player_upkeep); cost("region", w.region_check); cost("watch", w._watch_player)
		cost("npcs", func() -> void: for n: Npc in w.npcs.duplicate(): if not n is Adventurer and not n.dead and (n.target != null or n.awake): n.tick())
		cost("things", func() -> void: for o: WorldObject in w._ticking.keys(): if is_instance_valid(o): o.tick())
		show_(t[0] + " tick")
		for k in Packs.all: if k.has_method("tick"): cost(k.id, k.tick)
		show_(t[0] + " packs")
	get_tree().quit()
