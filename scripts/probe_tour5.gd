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
	Game.house = House.fresh(); Game.flags.erase("dl_15"); var D := preload("res://scripts/content/delves/rows.gd"); var dp: Pack = Packs.named("delves")
	match part:
		0:
			await go(closest("toll_snib").tile + Vector2i(1, 2), 8.0); do(closest("toll_snib"), "Talk-to"); await snap("toll_talk", 1.6); calm()
			do(closest("snib_toll", true), "Pay-toll"); await snap("toll_paid", 3.0); calm()
			do(closest("toll_snib"), "Attack"); await snap("toll_fight", 4.0); calm()
			await go(closest("slayer_master").tile + Vector2i(1, 1), 8.0); do(closest("slayer_master"), "Talk-to"); await snap("rhea", 1.8); calm()
		1:
			dp.enter(15); await get_tree().create_timer(1.0).timeout; await snap("cellar", 1.5)
			var a: Npc = closest("dl_m15a"); await go(a.tile + Vector2i(1, 1), 10.0); do(a, "Attack"); await snap("tallow", 4.0); calm()
			var c := D.at(15, 5, 6); await go(c, 13.0); await snap("trick", 1.5)
			var b := D.middle(15) + Vector2i(0, 3); await go(b, 13.0); await snap("boss", 2.5); await snap("boss2", 4.0); calm()
		2:
			await go(Vector2i(71, 41), 9.0); do(closest("house_plans", true)); await snap("plans", 2.5); calm()
			Game.house.rooms = ["parlour", "kitchen"]; House.refresh(); Game.xp.construction = float(DB.xp_for(16)); for q: Array in [["normal_plank", 12], ["nails", 40], ["oak_plank", 6], ["cloth", 3], ["hammer", 1], ["saw", 1], ["stone_brick", 6], ["iron_bar", 3]]: Game.give(q[0], q[1])
			var sp: WorldObject = House.object("chair"); await go(sp.tile + Vector2i(0, 1), 8.0); do(sp); await snap("build", 2.0); calm(); House.build(sp, 1); await snap("built", 3.5); calm()
		3:
			await go(closest("spider").tile + Vector2i(1, 1), 9.0); do(closest("spider"), "Attack"); await snap("spider", 3.5); calm()
			await go(closest("furnace", true).tile + Vector2i(1, 2), 8.0); do(closest("furnace", true)); await snap("furnace", 2.0); calm()
			await go(closest("ha_oven", true).tile + Vector2i(1, 2), 9.0) if closest("ha_oven", true) else null; await snap("oven", 1.0)
			Game.hud.windows.open_next(); await snap("next2")
	get_tree().quit()
