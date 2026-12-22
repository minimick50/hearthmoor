extends Node
## Measures the cost of simulated adventurers in the browser. Only in the benchmark copy.
var main: Node3D
func _ready() -> void: run.call_deferred()
func med(l: Array) -> float:
	l.sort()
	return l[l.size() / 2]
func say(t: String) -> void: print("BENCH ", t)
func run() -> void:
	await get_tree().create_timer(1.5).timeout
	Game.new_game()
	if Game.hud.title != null: Game.hud.title.queue_free(); Game.hud.title = null
	Game.hud.show_game_ui(true)
	main.begin()
	main.playing = false
	var w: World = main.world
	for s: String in DB.SKILLS: Game.xp[s] = float(DB.xp_for(40))
	var vp := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	say("video " + RenderingServer.get_video_adapter_name() + " | cores " + str(OS.get_processor_count()))
	for test: Array in [["nobody", "Off", true], ["40 people, one mesh each", "Busy", true], ["40 people, separate parts", "Busy", false], ["nobody again", "Off", true]]:
		seed(4)
		CharModel.one_mesh = test[2]
		Game.crowd_size = test[1]
		var t0 := Time.get_ticks_usec()
		Crowd.start()
		var began := (Time.get_ticks_usec() - t0) / 1000.0
		w.player.teleport(Vector2i(63, 65))
		main.yaw = 0.0; main.pitch = 45.0; main.zoom = 15.0
		# normal play first: ticks with everybody going about their business
		var l: Array = []
		var all := 0.0
		for i in 150:
			var t := Time.get_ticks_usec()
			w.tick()
			var d := (Time.get_ticks_usec() - t) / 1000.0
			l.append(d); all += d
			if i % 5 == 0: await get_tree().process_frame
		var tick := med(l)
		var top: float = l[int(l.size() * 0.98)]
		var play := await frames(30)
		# worst case: every one of them standing in front of the camera
		var i := 0
		for a: Adventurer in Crowd.out:
			a.phase = "rest"; a.site = "square"; a.until = 1 << 30; a.path.clear()
			a.appear(Vector2i(56 + i % 14, 58 + (i / 14) * 3))
			if not a.awake: a.wake()
			a.visible = true
			a.model.moving = false
			i += 1
		await get_tree().create_timer(0.5).timeout
		var full := await frames(30)
		say("%s: start %.0f ms | tick median %.2f ms, slowest 2%% %.2f ms | normal play: %s | all 40 in view: %s" % [test[0], began, tick, top, play, full])
	# a single person: making, dressing and posing
	var t1 := Time.get_ticks_usec()
	CharModel.one_mesh = true
	for k in 20:
		var c := CharModel.new()
		add_child(c); c.setup("human"); c.wear({"body": {"id": "steel_platebody", "qty": 1}, "legs": {"id": "steel_platelegs", "qty": 1}, "head": {"id": "steel_helm", "qty": 1}, "weapon": {"id": "steel_sword", "qty": 1}}, Game.look); c.bake(); c.free()
	say("making one person %.2f ms" % ((Time.get_ticks_usec() - t1) / 20000.0))
	t1 = Time.get_ticks_usec()
	for k in 40: w.find_path(Vector2i(63, 65), Vector2i(100, 28))
	say("path from town to the mine %.2f ms" % ((Time.get_ticks_usec() - t1) / 40000.0))
	say("DONE")
func frames(n: int) -> String:
	var script_ms: Array = []
	var cpu: Array = []
	var whole: Array = []
	var vp := get_viewport().get_viewport_rid()
	for i in n:
		var t := Time.get_ticks_usec()
		await get_tree().process_frame
		whole.append((Time.get_ticks_usec() - t) / 1000.0)
		script_ms.append(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
		cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(vp))
	return "%d draws, %.1f ms a frame (scripts %.2f, drawing on the CPU %.2f)" % [RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), med(whole), med(script_ms), med(cpu)]
