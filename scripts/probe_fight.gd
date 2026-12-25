extends "res://tests/run_tests.gd"
func run() -> void:
	w = main.world
	p = w.player
	if Game.hud.title: Game.hud.title.queue_free(); Game.hud.title = null
	Game.hud.show_game_ui(true)
	main.begin(); main.title_spin = false
	var out := OS.get_environment("OUT"); DirAccess.make_dir_recursive_absolute(out)
	fresh(60); Hours.held = 0.36; Weather.held = "fair"; Game.flags["handy"] = {"breadknife": 3200, "carver": 1200}
	Game.equip = {"weapon": {"id": "sunsteel_greatsword", "qty": 1}, "head": {"id": "sunsteel_helm", "qty": 1}, "body": {"id": "sunsteel_platebody", "qty": 1}, "legs": {"id": "sunsteel_platelegs", "qty": 1}}
	Game.equip_changed.emit(); p.refresh_gear(); Game.combat_style = 1; Game.hud.show_tab("combat")
	var g := npc("goblin_brute"); near(g); main.yaw = 40.0; main.pitch = 24.0; main.zoom = 6.0
	p.interact(g, "Attack")
	for i in 26:
		Game.hp = 60; if not g.dead: g.hp = g.max_hp
		await get_tree().create_timer(0.3).timeout
		if i in [9, 13, 17, 21]: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/f%d.png" % [out, i])
	p.stop()
	var a := obj("anvil"); near(a); Game.inv.fill(null); Game.give("steel_bar", 8); Game.give("hammer"); main.yaw = 0.0; main.pitch = 38.0; main.zoom = 8.0
	await get_tree().create_timer(0.6).timeout; Actions.station(a); await get_tree().create_timer(0.4).timeout; await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out + "/anvil.png")
	get_tree().quit()
