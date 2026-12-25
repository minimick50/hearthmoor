extends "res://tests/run_tests.gd"
## What a player of about level LV sees: a picture of each thing they'd be doing, with everything on the screen as it is.
var out := OS.get_environment("OUT"); var n := 0; var part := int(OS.get_environment("PART"))
func snap(nm: String, wait := 0.6) -> void:
	await get_tree().create_timer(wait).timeout; await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%d_%02d_%s.png" % [out, part, n, nm]); n += 1
func calm() -> void:
	Game.hud.windows.close_all(); Game.hud.auto_choose = -1; p.stop(); p.target = null; Game.hp = Game.max_hp()
func go(t: Vector2i, zoom := 11.0) -> void:
	calm(); p.teleport(t); main.zoom = zoom; main.pitch = 40.0; main.yaw = 20.0; await get_tree().process_frame; w.finish_drawing(); for i in 8: await get_tree().process_frame; w.finish_drawing()
func do(e: Entity, opt := "") -> void: p.interact(e, opt if opt != "" else e.options()[0])
func closest(id: String, objects := false) -> Entity:
	var l: Array = (w.of(id) if objects else w.npcs.filter(func(x: Npc) -> bool: return x.id == id and not x.dead)); l.sort_custom(func(a: Entity, b: Entity) -> bool: return a.dist(p.tile) < b.dist(p.tile)); return l[0] if not l.is_empty() else null
func run() -> void:
	w = main.world; p = w.player; DirAccess.make_dir_recursive_absolute(out)
	if Game.hud.title: Game.hud.title.queue_free(); Game.hud.title = null
	Game.hud.show_game_ui(true); main.begin(); main.title_spin = false; var lv := int(OS.get_environment("LV")) if OS.get_environment("LV") != "" else 15
	fresh(lv); Hours.held = 0.32; Weather.held = "fair"; seed(5)
	for q: String in ["hearth", "supper", "cake"]: if DB.QUESTS.has(q): Game.quests[q] = 100
	for i: Array in [["weapon", "iron_sword"], ["shield", "iron_shield"], ["body", "iron_platebody"], ["head", "iron_helm"], ["legs", "iron_platelegs"]]: if DB.items.has(i[1]): Game.equip[i[0]] = {"id": i[1], "qty": 1}
	Game.equip_changed.emit()
	for i: Array in [["coins", 2400], ["cooked_trout", 6], ["box_trap", 2], ["bird_snare", 2], ["potato_seed", 6], ["oak_logs", 3], ["iron_ore", 4], ["coal", 3], ["wheat", 2], ["bread", 2]]: if DB.items.has(i[0]): Game.give(i[0], i[1])
	await get_tree().create_timer(1.0).timeout
	Game.give("shark" if DB.items.has("shark") else "bread", 6); Game.give("tinderbox"); Game.give("steel_axe"); Game.give("steel_pickaxe"); Game.give("hammer")
	match part:
		0:
			for q: String in ["square"]: await go(Vector2i(63, 68))
			Game.hud.windows.open_bank(); await snap("bank"); calm()
			Game.hud.windows.open_exchange(); await snap("exchange"); calm()
			Game.hud.windows.open_favours(); await snap("favours"); calm()
			Game.hud.windows.open_day(); await snap("day"); calm()
			Game.hud.windows.open_tasks("hearthmoor" if DB.DIARIES.has("hearthmoor") else DB.DIARIES.keys()[0]); await snap("quilt"); calm()
		1:
			await go(closest("dl_in_40", true).tile + Vector2i(1, 4)); await snap("choir_door")
			do(closest("dl_in_40", true)); await snap("choir_in", 5.0); calm()
			var m: Npc = null
			for n in w.about(): if n.max_hp > 0 and not n.dead and (m == null or n.dist(p.tile) < m.dist(p.tile)): m = n
			if m != null: do(m, "Attack"); await snap("choir_fight", 5.0); calm()
		2:
			await go(closest("sands_raider").tile + Vector2i(2, 2)); do(closest("sands_raider"), "Attack"); await snap("raider", 5.0); calm()
			await go(closest("rock_iron", true).tile + Vector2i(1, 1), 8.0); do(closest("rock_iron", true)); await snap("mine", 6.0); await snap("mine2", 5.0); calm()
			await go(closest("range", true).tile + Vector2i(1, 1), 8.0); Game.give("raw_trout" if DB.items.has("raw_trout") else "raw_salmon", 5); do(closest("range", true)); await snap("cook", 1.5); calm()
		3:
			await go(closest("maple", true).tile + Vector2i(0, 3)); do(closest("maple", true)); await snap("maple", 7.0); calm()
			await go(closest("rune_altar", true).tile + Vector2i(1, 4)); await snap("well"); calm()
			await go(Vector2i(63, 68)); Weather.held = "rain"; Hours.held = 0.85; await snap("rain_night", 3.0)
			await go(closest("tg_clerk").tile + Vector2i(2, 2)); await snap("city_night", 2.0)
	get_tree().quit()
