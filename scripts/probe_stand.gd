extends "res://tests/run_tests.gd"
## Walks a long way with everything running, and says which script made the longest pictures long. WAY picks the road.
var mine: Array[Node] = []
func round_up(n: Node) -> void:
	if n == self: return
	if n.is_processing() and n.get_script() != null and n.has_method("_process"): n.set_process(false); mine.append(n)
	for c in n.get_children(): round_up(c)
func run() -> void:
	w = main.world; p = w.player
	if Game.hud.title: Game.hud.title.queue_free(); Game.hud.title = null
	Game.hud.show_game_ui(true); main.begin(); main.title_spin = false; fresh(60); Weather.held = "fair"; Game.running = true
	var ways := {"town": [Vector2i(63, 65), Vector2i(100, 66), Vector2i(66, 108), Vector2i(24, 40)], "south": [Vector2i(76, 170), Vector2i(80, 215), Vector2i(120, 225), Vector2i(150, 215)], "east": [Vector2i(350, 100), Vector2i(392, 100), Vector2i(400, 215), Vector2i(330, 225)]}
	var sums := {}; var bad: Array = []; var frames := 0; var totals: Array = []
	p.teleport([Vector2i(63, 68), Vector2i(76, 200), Vector2i(400, 215)][int(OS.get_environment("PART")) % 3]); w.finish_drawing()
	for i in 200: await get_tree().process_frame
	var tick_ms := 0.0
	for i in 900:
		round_up(get_tree().root); mine = mine.filter(func(n: Variant) -> bool: return is_instance_valid(n) and not n.is_queued_for_deletion())
		var here := {}; var tot := 0.0; var t0 := Game.ticks
		for n: Node in mine.duplicate():
			if not is_instance_valid(n) or not n.is_inside_tree(): continue
			var a := Time.get_ticks_usec(); n._process(1.0 / 30.0); var ms := (Time.get_ticks_usec() - a) / 1000.0
			var nm := (n.get_script() as Script).resource_path.get_file()
			if n == main and Game.ticks != t0: tick_ms += ms; continue
			here[nm] = float(here.get(nm, 0.0)) + ms; tot += ms
		for k: String in here: sums[k] = float(sums.get(k, 0.0)) + here[k]
		frames += 1; totals.append(tot)
		await get_tree().process_frame
	print("WALK ticks %.2f ms each" % (tick_ms / maxf(1.0, frames / 18.0)))
	totals.sort(); bad.sort_custom(func(x: Array, y: Array) -> bool: return x[0] > y[0])
	print("WALK %d frames, middle %.2f, 9 in 10 %.2f, 99%% %.2f, worst %.2f; over 6 ms: %d" % [frames, totals[frames / 2], totals[int(frames * 0.9)], totals[int(frames * 0.99)], totals[-1], bad.size()])
	var ks := sums.keys(); ks.sort_custom(func(x: String, y: String) -> bool: return sums[x] > sums[y])
	print("WALK mean: " + ", ".join(ks.slice(0, 9).map(func(k: String) -> String: return "%s %.3f" % [k, sums[k] / frames])))
	for b: Array in bad.slice(0, 12): print("WALK   %.1f ms %s" % b)
	get_tree().quit()
