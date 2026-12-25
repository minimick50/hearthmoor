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
	for q: String in DB.QUESTS: Game.quests[q] = 100
	Game.quests_changed.emit(); w.refresh_conditions()
	var kit := {}
	for id: String in DB.items:
		var it: Dictionary = DB.items[id]
		if not it.has("equip") or it.equip.slot in ["cape"]: continue
		var need := 0
		for r: String in it.equip.req: need = maxi(need, int(it.equip.req[r]))
		var v := float(it.equip.bonus.get("str", 0)) + float(it.equip.bonus.get("atk_melee", 0)) + float(it.equip.bonus.get("def_melee", 0))
		if need <= lv and need > lv - 25 and v > float(kit.get(it.equip.slot, ["", 0.0])[1]) and not it.get("two_handed", false): kit[it.equip.slot] = [id, v]
	for sl: String in kit: Game.equip[sl] = {"id": kit[sl][0], "qty": 1}
	print("KIT ", kit)
	Game.equip_changed.emit(); Game.inv.fill(null)
	for i: Array in [["coins", 240000], ["shark", 8], ["hammer", 1], ["tinderbox", 1]]: if DB.items.has(i[0]): Game.give(i[0], i[1])
	var foe := func(id: String, nm: String, secs := 5.0) -> void:
		var n: Npc = closest(id)
		if n == null: print("NOBODY ", id); return
		await go(n.tile + Vector2i(n.size.x + 1, n.size.y) if n is Npc else n.tile); do(n, "Attack"); await snap(nm, secs); calm()
	var near_thing := func(id: String, nm: String, secs := 3.0, zoom := 10.0) -> void:
		var o: Entity = closest(id, true)
		if o == null: print("NOTHING ", id); return
		await go(o.tile + Vector2i(0, o.size.y), zoom); do(o); await snap(nm, secs); calm()
	match part:
		0:
			await go(Vector2i(63, 68)); await snap("square"); Game.hud.windows.open_next(); await snap("next"); calm()
			Game.hud.windows.open_beasts("goblin_brute"); await snap("book"); calm()
			await near_thing.call("dl_in_%d" % (lv / 5 * 5), "door"); await snap("inside", 3.0)
			var m: Npc = null
			for n in w.about(): if n.max_hp > 0 and not n.dead and (m == null or n.dist(p.tile) < m.dist(p.tile)): m = n
			if m != null: do(m, "Attack"); await snap("inside_fight", 6.0); calm()
		1:
			for a: Array in [["drake", "drake"], ["golem", "golem"], ["iron_auditor", "auditor"], ["automaton", "automaton"], ["bailiff", "bailiff"]]: await foe.call(a[0], a[1])
		2:
			for a: Array in [["la_plinth", "plinth"], ["elder", "elder"], ["la_step_0", "laurels_lap"], ["fish_regal", "fish"], ["rock_gold", "gold"], ["tr_plot_timber", "plot"]]: await near_thing.call(a[0], a[1], 5.0)
		3:
			for a: Array in [["furnace", "furnace"], ["bank_booth", "bank"], ["rune_altar", "altar"], ["mooring", "mooring"], ["house_door", "house"], ["contract_board", "contracts"]]: await near_thing.call(a[0], a[1], 3.0)
	get_tree().quit()
