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
	var hold := func(nm: String, id: String, secs: Array) -> void:
		main.focus = p.position; main.zoom = 12.0; var b: Npc = closest(id)
		for k in secs.size():
			var till := Time.get_ticks_msec() + int(float(secs[k]) * 1000.0)
			while Time.get_ticks_msec() < till:
				Game.hp = maxi(Game.hp, 60); if is_instance_valid(b) and not b.dead and p.target != b: do(b, "Attack")
				await get_tree().process_frame
			await snap("%s%d" % [nm, k], 0.0)
		if is_instance_valid(b): b.hp = 1
		await get_tree().create_timer(5.0).timeout; await snap(nm + "_won", 0.0); calm()
	var Settle: Variant = load("res://scripts/content/finale/settle.gd")
	match part:
		0:
			var k: Pack = Packs.named("seas"); await go(k.spot("The Lava Tubes", 13, 14), 13.0); k.North.challenge(); await hold.call("matriarch", "matriarch", [5.0, 7.0])
			await go(Settle.call("office", 9, 9)); Settle.call("fight"); await hold.call("tallyman", "tallyman", [5.0, 8.0])
		1:
			for i in 1: Game.boat.hull = 3; Game.boat.sail = 2; Game.boat.hook = 2
			w.boat.rebuild(); w.boat.moor(); await go(closest("mooring", true).tile + Vector2i(0, 1)); Sailing.board(); print("ABOARD ", Game.aboard); await snap("aboard", 1.0)
			w.boat.course(w.boat.tile + Vector2i(10, 26)); main.zoom = 16.0; await snap("sailing", 5.0); await snap("sailing2", 6.0)
			Game.hud.windows.open_map("sea"); await snap("chart"); calm()
		2:
			var g: Script = load("res://scripts/content/glass/boss.gd"); await go(g.spot(9, 12)); g.rise(); await hold.call("oriel", "glass_oriel_boss", [6.0, 8.0])
		3:
			for id: String in ["mammoth", "gi_boiler", "gi_bear"]: await go(Vector2i(63, 68)); await foe.call(id, id, 6.0)
			await go(Vector2i(63, 68)); Game.hud.show_tab("worn"); await snap("worn"); Game.hud.show_tab("stats"); await snap("stats"); Game.hud.show_tab("friends"); await snap("friends")
	get_tree().quit()
