extends "res://tests/run_tests.gd"
## What each part of the interface costs a picture, standing in the square with some lines of chat about.
func mean(n := 240) -> float:
	var t := Time.get_ticks_usec(); for i in n: await get_tree().process_frame
	return (Time.get_ticks_usec() - t) / 1000.0 / n
func run() -> void:
	w = main.world; p = w.player; Engine.max_fps = 0
	if Game.hud.title: Game.hud.title.queue_free(); Game.hud.title = null
	Game.hud.show_game_ui(true); main.begin(); main.title_spin = false; fresh(40); p.teleport(Vector2i(63, 68)); Weather.held = "fair"
	for i in 200: await get_tree().process_frame
	main.playing = false
	var h: Hud = Game.hud
	var say := func() -> void: h.chat.clear(); for i in 7: Game.say("Somebody says something of about this length, number %d of them." % i)
	say.call(); var all := await mean(); print("UI everything %.3f ms" % all)
	for c: Array in [["compass", h.compass], ["overlay", h.overlay], ["chat", h.chat], ["card", h.card], ["belt", h.belt], ["beat", h.beat], ["side", h.side], ["party", h.party], ["line", h.line], ["map_button", h.map_button]]:
		say.call(); var a := await mean(); var n: Control = c[1]; var on := n.visible; n.visible = false; n.set_process(false); say.call(); var b := await mean(); n.visible = on; n.set_process(true); print("UI %-10s %.3f ms" % [c[0], a - b])
	get_tree().quit()
