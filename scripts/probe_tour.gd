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
	match part:
		0:
			await go(Vector2i(63, 68)); await snap("square")
			Game.hud.windows.open_next(); await snap("next"); calm()
			Game.hud.windows.open_quest("canary" if DB.QUESTS.has("canary") else DB.QUESTS.keys()[8]); await snap("quest"); calm()
			Game.hud.windows.open_guide("thieving"); await snap("guide"); calm()
			Game.hud.windows.open_beasts("wolf"); await snap("beasts"); calm()
			Game.hud.windows.open_map(""); await snap("map"); calm()
		1:
			var c := closest("tg_clerk"); await go(c.tile + Vector2i(1, 1), 8.0); do(c, "Pickpocket"); await snap("clerk", 2.5); calm()
			var g := closest("tg_clerk"); do(g, "Talk-to"); await snap("clerk_talk", 1.6); calm()
			await go(closest("dl_in_15", true).tile + Vector2i(1, 4), 11.0); await snap("cellar_door")
			do(closest("dl_in_15", true)); await snap("cellar_ask", 3.0); calm()
			do(closest("dl_in_15", true)); Game.hud.auto_choose = 0; await get_tree().create_timer(4.0).timeout; Game.hud.auto_choose = -1; await snap("cellar_in", 1.0)
		2:
			var wolf := closest("wolf"); await go(wolf.tile + Vector2i(3, 2), 9.0); do(wolf, "Attack"); await snap("wolf", 3.5); await snap("wolf2", 2.5); calm()
			await go(closest("trap_log", true).tile + Vector2i(1, 2), 9.0); do(closest("trap_log", true)); await snap("stove", 4.0); calm()
			await go(Vector2i(70, 89), 9.0); Game.hud.windows.open_bed(closest("patch", true)); await snap("bed"); calm()
		3:
			await go(closest("anvil", true).tile + Vector2i(1, 1), 8.0); do(closest("anvil", true)); await snap("anvil", 2.0); calm()
			await go(closest("stall_bakery", true).tile + Vector2i(1, 2), 8.0); do(closest("stall_bakery", true)); await snap("stall", 2.0); calm()
			await go(closest("ag_log", true).tile + Vector2i(0, 1), 10.0); do(closest("ag_log", true)); await snap("lap", 5.0); calm()
			await go(closest("fish_river", true).tile + Vector2i(1, 1), 9.0); do(closest("fish_river", true)); await snap("fish", 4.0); calm()
			await go(closest("oak", true).tile + Vector2i(0, 3), 9.0); do(closest("oak", true)); await snap("oak", 5.0); calm()
	get_tree().quit()
