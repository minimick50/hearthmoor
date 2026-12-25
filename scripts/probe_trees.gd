extends "res://tests/run_tests.gd"
const Grow := preload("res://scripts/content/trades/grow.gd")
func run() -> void:
	w = main.world; p = w.player
	if Game.hud.title: Game.hud.title.queue_free(); Game.hud.title = null
	Game.hud.show_game_ui(true); main.begin(); main.title_spin = false; Crowd.clear(); Hours.held = 0.45; Weather.held = "fair"; fresh(99)
	var out := OS.get_environment("OUT"); DirAccess.make_dir_recursive_absolute(out)
	var pl: Array = w.objects.filter(func(o: WorldObject) -> bool: return o.id.begins_with("tr_plot"))
	var all := ["leans", "dry", "cold", "lonely", "eaten"]
	var set_ := [["tr_yew_seed", 0.30, []], ["tr_acorn", 0.75, ["cold", "dry"]], ["tr_maple_seed", 2.0, ["leans", "cold", "lonely"]], ["tr_yew_seed", 2.0, all], ["tr_elder_seed", 2.0, ["cold", "eaten", "leans"]], ["tr_cherry_stone", 2.0, all]]
	for i in set_.size():
		var o: WorldObject = pl[i]
		var s: String = set_[i][0]
		Game.flags.get_or_add("tr_plots", {})[str(int(o.data.k))] = {"s": s, "at": Game.clock - float(Grow.kinds(o)[s][2]) * set_[i][1], "fast": false, "met": set_[i][2].duplicate(), "ok": set_[i][1] > 1.0, "n": 6, "from": Game.clock - 600.0, "left": 14}
		main.set_process(true)
		p.teleport(o.tile + Vector2i(3, 1)); w.finish_drawing(); main.focus = o.position; main.yaw = 20; main.pitch = 20; main.zoom = 5.0
		for k in 3: w.tick()
		Grow.refresh(o); await get_tree().create_timer(1.2).timeout
		main.set_process(false); main.cam.global_position = o.global_position + Vector3(1.6, 1.9, 4.6); main.cam.look_at(o.global_position + Vector3(0, 1.0, 0))
		print("TREE ", i, " ", o.display_name(), " ", o.options(), " want ", Grow.want(o))
		Game.hud.root.visible = false; await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/t%d.png" % [out, i]); Game.hud.root.visible = true
	get_tree().quit()
