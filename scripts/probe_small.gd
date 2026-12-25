extends "res://tests/run_tests.gd"
## Every new window at the size of a telephone, with fingers. WHAT=a,b OUT=
var out := ""
func snap(n: String) -> void:
	await get_tree().create_timer(0.7).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, n])
func run() -> void:
	w = main.world; p = w.player; out = OS.get_environment("OUT"); DirAccess.make_dir_recursive_absolute(out)
	if Game.hud.title: Game.hud.title.queue_free(); Game.hud.title = null
	Game.hud.show_game_ui(true); main.begin(); main.title_spin = false; fresh(60); Hours.held = 0.45; Weather.held = "fair"
	if OS.get_environment("FINGERS") != "": Fingers.used = true; Game.hud.line._hint(); Settings.write("ui_size", 125); Settings.apply()
	for i: Array in [["body", "steel_platebody"], ["legs", "steel_platelegs"], ["weapon", "steel_sword"]]: Game.equip[i[0]] = {"id": i[1], "qty": 1}
	for i: Array in [["potato_seed", 9], ["cabbage_seed", 5], ["onion_seed", 5], ["compost", 2], ["seed_dibber", 1], ["rake", 1], ["hammer", 1], ["saw", 1], ["bronze_bar", 3], ["bronze_platebody", 1], ["iron_bar", 6], ["bread", 2], ["cake", 1]]: Game.give(i[0], i[1])
	for k in 5: Game.give("normal_plank")
	Game.inv[Game.INV_SIZE - 1] = {"id": "nails", "qty": 40}
	Game.equip_changed.emit(); Game.inv_changed.emit(); p.refresh_gear()
	for k: String in OS.get_environment("WHAT").split(","):
		Game.hud.close_windows(); await get_tree().process_frame
		match k:
			"hud": pass
			"bed": var o: WorldObject = obj("patch"); near(o); Game.patches[o.data.pid] = {"weeds": 0, "compost": false, "rows": [{"s": "potato_seed", "at": Game.clock, "by": 1.0}, {}, {}]}; o.refresh_patch(); Game.hud.windows.open_bed(o)
			"plans": Game.house = {"rooms": ["parlour", "garden"], "built": {}, "used": {}, "at": {}}; House.refresh(); p.teleport(Vector2i(70, 42)); Game.hud.windows.open_plans()
			"placing":
				Game.house = {"rooms": ["parlour", "garden"], "built": {}, "used": {}, "at": {}}; House.refresh(); p.teleport(Vector2i(70, 42))
				var o: WorldObject = null
				for x in w.objects: if x.id == "house_spot" and x.data.kind == "chair": o = x
				House.build(o, 1); for q in 12: w.tick()
				await get_tree().create_timer(1.0).timeout
			"swap": var o: WorldObject = obj("stall_bakery"); near(o); Game.hud.windows.open_swap(o)
			"quilt": Game.hud.windows.open_tasks(DB.DIARIES.keys()[0])
			"rhea": Field.take(Field.offer()[0]); Field.open()
			"anvil": var o: WorldObject = obj("anvil"); near(o); Actions.station(o)
			"knacks": Game.hud.windows.open_knacks()
			"next": Game.hud.windows.open_next()
			"guide": Game.hud.windows.open_guide("farming", true)
			"settings": Game.hud.windows.open_settings()
			"quest": Game.hud.windows.open_quest("keeping")
			"peg": Game.hud.open_exchange()
			"bank": Game.hud.open_bank()
			"late", "late2", "records", "scope":
				Game.house = {"rooms": House.ROOMS.keys(), "built": {"clock": 1, "gramophone": 1, "telescope": 1, "globe": 1, "chair": 4, "bookcase": 3, "fireplace": 2, "portal": 2, "trophy": 3}, "used": {}, "at": {"telescope": [75, 37, 1], "clock": [73, 35, 0], "gramophone": [71, 37, 3]}}; House.refresh()
				p.teleport(Vector2i(74, 38) if k != "late2" else Vector2i(70, 38)); main.yaw = 0; main.zoom = 8.0; main.pitch = 40; Hours.held = 0.84 if k == "late" else 0.5
				if k == "records": for t: String in Sfx.TRACKS.keys().slice(0, 14): Sfx.unlocked[t] = true
				if k == "records": House.play("town"); Game.hud.windows.open_records()
				if k == "scope": Game.flags["gi_next"] = Game.clock + 260.0; Game.flags["ra_next"] = Game.clock + 700.0; House.look_through("telescope")
			"favours", "fav_quest", "fav_journal", "fav_next", "fav_ask":
				for q: String in ["cake", "ledger", "king", "magpie", "low_road", "witch", "ogre", "keeping", "bell", "camel", "laurels", "rhea", "post"]: Game.quests[q] = 100
				Game.flags["favours"] = {"trader": Hearth.today(), "pip": Hearth.today()}; Game.quests_changed.emit()
				if k == "favours": Game.hud.windows.open_favours()
				if k == "fav_quest": Game.hud.windows.open_quest("king")
				if k == "fav_journal": Game.hud.turn_to("quests")
				if k == "fav_next": Game.hud.windows.open_next()
				if k == "fav_ask":
					var n := npc("grumbold"); near(n); p.interact(n, "Ask-a-favour"); for q in 3: w.tick()
					await get_tree().create_timer(0.8).timeout; Game.hud.advance(0)
			"hold", "holdbed", "holdspell":
				if k == "holdbed": var o: WorldObject = obj("patch"); near(o); Game.patches[o.data.pid] = {"weeds": 0, "compost": false, "rows": [{"s": "potato_seed", "at": Game.clock, "by": 1.0}, {}, {"s": "onion_seed", "at": Game.clock, "by": 1.0}]}; Farming._notice(o.data.pid); o.refresh_patch(); Game.hud.windows.open_bed(o)
				if k == "holdspell": Game.hud.turn_to("magic")
				await get_tree().create_timer(0.5).timeout
				var want: String = {"hold": "bronze_platebody", "holdbed": "cabbage_seed", "holdspell": ""}[k]
				var c: Control = null
				for q: Node in Game.hud.root.find_children("*", "Control", true, false):
					if not (q as Control).is_visible_in_tree(): continue
					if q is ItemSlot and want != "" and q.item == want and (k != "holdbed" or q.get_parent() is GridContainer and q.index < 0): c = q
					if k == "holdspell" and q is SpellCell and c == null: c = q
				if c == null: print("ERROR no " + k); continue
				var at := c.get_global_rect().get_center()
				for on: bool in [true, false]:
					var e := InputEventScreenTouch.new(); e.index = 0; e.pressed = on; e.position = get_viewport().get_screen_transform() * at; Input.parse_input_event(e)
					await get_tree().create_timer(0.9).timeout
		await snap(k)
	get_tree().quit()
