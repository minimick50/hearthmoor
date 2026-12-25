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
	var k := 0
	for id: String in DB.items:
		k += 1
		if k % 9 == 0 and Game.bank.size() < 90: Game.bank.append({"id": id, "qty": k * 7, "tab": 1 if k % 5 == 0 else 0})
	await go(Vector2i(63, 68)); Game.xp.smithing = float(DB.xp_for(40)); Game.give("hammer"); Game.give("iron_bar", 5)
	var wn: Windows = Game.hud.windows
	Fingers.used = true; Settings.write("ui_size", 125); Settings.apply(); Game.hud.line._hint(); await get_tree().create_timer(0.5).timeout
	match part:
		0:
			await snap("game"); wn.open_bank(); await snap("bank"); calm(); wn.open_exchange(); await snap("exchange"); wn.market._cells.pick(3) if wn.market._cells.has_method("pick") else null; await snap("offer"); calm()
			wn.open_shop("general" if DB.SHOPS.has("general") else DB.SHOPS.keys()[0]); await snap("shop"); calm()
		1:
			for t: String in ["stats", "quests", "equip", "magic", "vows", "combat"]: if Game.hud.tab_buttons.has(t): Game.hud.show_tab(t); await snap("tab_" + t)
			wn.open_next(); await snap("next"); calm(); wn.open_day(); await snap("day"); calm()
		2:
			wn.open_music(); await snap("music"); calm(); wn.open_settings(); await snap("settings"); calm(); wn.open_guide("mining"); await snap("guide"); calm(); wn.open_quest("hearth"); await snap("quest"); calm(); wn.open_map("world"); await snap("map"); calm()
		3:
			wn.open_wardrobe(); await snap("wardrobe"); calm(); wn.open_shipyard(); await snap("shipyard"); calm(); wn.open_plans(); await snap("plans"); calm(); do(closest("tobin")); await snap("talk", 2.5); calm()
	get_tree().quit()
