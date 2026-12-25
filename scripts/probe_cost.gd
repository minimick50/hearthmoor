extends "res://tests/run_tests.gd"
## Thousandths of a second that each part takes, every frame, in busy places.
func run() -> void:
	w = main.world; p = w.player
	if Game.hud.title: Game.hud.title.queue_free(); Game.hud.title = null
	Game.hud.show_game_ui(true); main.begin(); main.title_spin = false; fresh(60); Hours.held = 0.7; Weather.held = "rain"
	for t: Array in [["Hearthmoor", Vector2i(63, 65)], ["Tallowgate", Vector2i(86, 196)], ["Tamarisk", Vector2i(364, 80)], ["Greyoak", Vector2i(28, 60)]]:
		Game.hp = 9999; p.teleport(t[1]); w.finish_drawing()
		for i in 25: await get_tree().process_frame
		for i in 6: w.tick()
		var out: Array = []; var total := 0.0
		var parts := {}
		var st: Array = [get_tree().root]
		while not st.is_empty():
			var n: Node = st.pop_back(); st.append_array(n.get_children())
			if n.is_processing() and n.has_method("_process"): var k: String = n.get_script().resource_path.get_file() if n.get_script() else n.get_class(); parts.get_or_add(k, []).append(n)
		for k: String in parts:
			var a := Time.get_ticks_usec()
			for r in 40: for n: Node in parts[k]: if is_instance_valid(n): n._process(0.0001)
			var ms := (Time.get_ticks_usec() - a) / 40000.0; total += ms; out.append([ms, k, parts[k].size()])
		var a2 := Time.get_ticks_usec(); for r in 20: w.tick()
		var tick := (Time.get_ticks_usec() - a2) / 20000.0
		out.sort_custom(func(x: Array, y: Array) -> bool: return x[0] > y[0])
		print("COST %s: %.2f ms of script a frame; a tick %.2f ms | %s" % [t[0], total, tick, ", ".join(out.slice(0, 9).map(func(x: Array) -> String: return "%s x%d %.2f" % [x[1], x[2], x[0]]))])
	get_tree().quit()
