extends Node
## Takes pictures of the game. Run: godot --path . -- --shots <folder> [name,name...]

var main: Node3D
var out := ""
var only: PackedStringArray = []

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[a.find("--shots") + 1]
	if a.size() > a.find("--shots") + 2: only = a[a.find("--shots") + 2].split(",")
	run.call_deferred()

func say_all() -> void:
	Game.say("Welcome to Hearthmoor, Adventurer.")
	Game.say("You get some logs.")

func want(n: String) -> bool: return only.is_empty() or n in only

func snap(n: String, wait := 0.5) -> void:
	await get_tree().create_timer(wait).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, n])

func go(x: int, z: int, yaw := 0.0, pitch := 45.0, zoom := 13.0) -> void:
	main.world.player.teleport(Vector2i(x, z))
	main.yaw = yaw; main.pitch = pitch; main.zoom = zoom
	main.focus = main.world.player.position

func run() -> void:
	if want("title"):
		Game.hud.show_title()
		await snap("title", 1.0)
		Game.hud.title.queue_free(); Game.hud.title = null
	Game.new_game()
	Game.hud.show_game_ui(true)
	main.begin()
	if "cost" in only: await cost(); get_tree().quit(); return
	Game.world.npcs.map(func(n): n.def = n.def)
	say_all()
	# SIZE=125 --resolution 1500x684 is a phone on its side.
	if "phone" in only:
		Settings.write("ui_size", int(OS.get_environment("SIZE")))
		Settings.apply()
		var tag := OS.get_environment("SIZE")
		for i in ["iron_ore", "coal", "oak_logs", "shark", "sunsteel_platebody", "law_rune", "cake", "emerald_amulet"]: Game.bank_add(i, randi_range(1, 200000))
		await snap("ph%s_world" % tag, 1.5)
		Game.hud.open_bank(); await snap("ph%s_bank" % tag, 0.6)
		Game.hud.windows.open_quest("goose"); await snap("ph%s_quest" % tag, 0.6)
		Game.hud.windows.open_next(); await snap("ph%s_next" % tag, 0.6)
		Game.kills["drake"] = 200
		Game.hud.windows.open_beasts("drake"); await snap("ph%s_book" % tag, 0.6)
		Game.hud.windows.open_settings(); await snap("ph%s_settings" % tag, 0.6)
		get_tree().quit()
		return
	if "exchange" in only:
		go(63, 65)
		Game.offers[0] = {"buy": true, "id": "yew_logs", "qty": 100, "price": 180, "done": 40, "gold": 0, "items": 40}
		Game.offers[1] = {"buy": false, "id": "greater_ranging_potion_3", "qty": 12000, "price": 180, "done": 12000, "gold": 90000, "items": 0}
		Game.add_item("shark", 5); Game.bank_add("coins", 1250000); Game.bank_add("yew_logs", 640); Game.bank_add("sapphire", 12)
		Game.hud.open_exchange()
		var m: ExchangeView = Game.hud.windows.market
		await get_tree().create_timer(6.0).timeout
		await snap("x_all", 0.4)
		for q: Array in [["potion", "x_potion"], ["shrak", "x_typo"], ["logs yew", "x_words"]]:
			m._box.text = q[0]; m.query = q[0]; m.fill()
			await snap(q[1], 0.3)
		m.pick("yew_logs", 250); await snap("x_buy", 0.3)
		m.query = ""; m._box.text = ""; m.show_list(); m.side(false); await snap("x_sell", 0.3)
		Game.hud.windows.offer_sell("shark"); await snap("x_shark", 0.3)
		get_tree().quit()
		return
	if "tabs" in only:
		for k: String in DB.SKILLS: Game.xp[k] = float(DB.xp_for(99))
		for q: String in DB.QUESTS: Game.quests[q] = 100
		for t: String in Game.hud.tab_buttons:
			Game.hud.show_tab(t)
			await snap("tab_" + t, 0.7)
		get_tree().quit()
		return
	if "next" in only:
		for lv: int in [1, 45, 88]:
			for k: String in DB.SKILLS: Game.xp[k] = float(DB.xp_for(maxi(1, lv - absi(hash(k)) % 12)))
			if lv > 1:
				for q: String in DB.QUESTS: if Quest.weight(q) < lv * 40: Game.quests[q] = 100
				Game.patches["herb_1"] = {"seed": "mossleaf_seed", "at": Game.clock - 9999.0, "weeds": 0, "dies_at": -1}
				Game.slayer = {"npc": "ogre", "left": 14, "points": 0, "streak": 0}
			Game.hud.windows.open_next()
			await snap("next_%d" % lv, 0.6)
		get_tree().quit()
		return
	# TOUR="0,4" takes every fourth named place on the map, starting with the first.
	# DIP="0,4" does the same for every cave and upper floor.
	if "dip" in only:
		var part := OS.get_environment("DIP").split(",")
		var k := 0
		for z: Dictionary in Game.world.map.zones:
			k += 1
			if k % int(part[1]) != int(part[0]): continue
			var c: Vector2i = z.rect.get_center()
			for r in 20:
				var ok := false
				for y in range(-r, r + 1): for x in range(-r, r + 1): if not ok and maxi(absi(x), absi(y)) == r and not Game.world.is_blocked(z.rect.get_center() + Vector2i(x, y)): c = z.rect.get_center() + Vector2i(x, y); ok = true
				if ok: break
			go(c.x, c.y, (k * 40) % 360, 46, 20)
			Game.hp = 9999
			await snap("z%02d_%s" % [k, String(z.name).to_lower().replace(" ", "_").replace("'", "")], 2.0)
		get_tree().quit()
		return
	if "tour" in only:
		var part := OS.get_environment("TOUR").split(",")
		var seen: Array = []
		for l: Array in Game.world.map.labels:
			var at := Vector2i(int(l[1]), int(l[2]))
			if seen.any(func(q: Vector2i) -> bool: return q.distance_to(at) < 14.0): continue
			seen.append(at)
			if part.size() > 2 and not str(seen.size()) in part.slice(2): continue
			if seen.size() % int(part[1]) != int(part[0]): continue
			var best := at
			for r in 12:
				var ok := false
				for z in range(-r, r + 1): for x in range(-r, r + 1): if not ok and maxi(absi(x), absi(z)) == r and not Game.world.is_blocked(at + Vector2i(x, z)): best = at + Vector2i(x, z); ok = true
				if ok: break
			go(best.x, best.y, (seen.size() * 40) % 360, 34, 21)
			Game.hp = Game.max_hp()
			await snap("t%02d_%s" % [seen.size(), String(l[0]).to_lower().replace(" ", "_").replace("'", "")], float(OS.get_environment("WAIT")) if OS.has_environment("WAIT") else 1.6)
		get_tree().quit()
		return
	if want("town"): go(63, 65); await snap("town", 1.0)
	if want("bank"): go(55, 56, -90, 40, 12); await snap("bank_ext"); go(50, 55, -90, 55, 9); await snap("bank_int")
	if want("bankui"):
		for i in ["iron_ore", "coal", "oak_logs", "shark", "sunsteel_platebody", "law_rune", "cake", "emerald_amulet"]: Game.bank_add(i, randi_range(1, 200000))
		go(50, 55); Game.hud.open_bank(); await snap("bankui"); Game.hud.close_windows()
	if want("forest"): go(20, 58, 30, 35, 16); await snap("forest")
	if want("goblins"): go(25, 27, 0, 40, 13); Game.auto_retaliate = true; await snap("goblins", 2.5)
	if want("mine"): go(105, 26, 20, 45, 15); await snap("mine")
	if want("docks"): go(70, 114, 160, 35, 15); await snap("docks")
	if want("farm"): go(65, 89, -60, 45, 13); await snap("farm")
	if want("cows"): go(50, 97, -60, 40, 14); await snap("cows")
	if want("grave"): go(62, 22, 0, 35, 14); await snap("grave")
	if want("agility"): go(101, 58, 60, 40, 16); await snap("agility")
	if want("altar"): go(48, 110, 0, 42, 11); await snap("altar")
	if want("bridge"): go(82, 62, 70, 30, 14); await snap("bridge")
	Game.hp = 99
	for s in DB.SKILLS: Game.xp[s] = float(DB.xp_for(70))
	Game.stats_changed.emit()
	if want("dungeon"): go(32, 140 + MapData.SURFACE_H - 128, 20, 45, 12); await snap("dungeon")
	if want("drake"): go(79, 168 + MapData.SURFACE_H - 128, 0, 38, 14); Game.hp = 70; await snap("drake", 1.5)
	if want("king"):
		Game.quests.king = 3; go(103, 143 + MapData.SURFACE_H - 128, -80, 38, 12); Game.hp = 70
		for g in {"head": "sunsteel_helm", "body": "sunsteel_platebody", "legs": "sunsteel_platelegs", "shield": "sunsteel_shield", "weapon": "kingsblade", "cape": "champion_cape"}.values():
			Game.add_item(g); Game.equip_slot(Game.inv.find_custom(func(i): return i != null and i.id == g))
		main.world.player.interact(main.world.npcs.filter(func(n): return n.id == "hollow_king")[0], "Attack")
		await snap("king", 5.0)
	main.world.player.stop()
	if want("tabs"):
		go(63, 65)
		for t in ["combat", "stats", "quests", "worn", "prayer", "magic", "settings"]:
			Game.hud.show_tab(t)
			await get_tree().create_timer(0.2).timeout
			await RenderingServer.frame_post_draw
			var im := get_viewport().get_texture().get_image()
			im.get_region(Rect2i(im.get_width() - 250, im.get_height() - 380, 250, 380)).save_png("%s/tab_%s.png" % [out, t])
	if want("windows"):
		go(63, 65)
		Game.hud.open_shop("smithy"); await snap("w_shop", 0.2)
		Game.offers[0] = {"buy": true, "id": "yew_logs", "qty": 100, "price": 180, "done": 40, "gold": 0, "items": 40}
		Game.hud.open_exchange(); await snap("w_exchange", 0.2)
		Game.hud.windows.market.pick("yew_logs"); await snap("w_offer", 0.2)
		Game.hud.windows.open_guide("smithing"); await snap("w_guide", 0.2)
		Game.hud.windows.toggle_map(); await snap("w_map", 0.2); Game.hud.close_windows()
		Game.give("bronze_bar", 10); Game.give("steel_bar", 8)
		Actions.station(main.world.objects.filter(func(o): return o.id == "anvil")[0]); await snap("w_make", 0.2)
		Game.hud.close_windows()
		var n = main.world.npcs.filter(func(n): return n.id == "guide")[0]
		Talk.start(n, "Talk-to"); Game.hud.advance(0); await snap("w_talk", 0.2); Game.hud.close_windows()
		Game.add_xp("woodcutting", 400000); await snap("w_level", 0.3); Game.hud.close_windows()
		Game.hud.windows.quest_complete("cake"); await snap("w_quest", 0.2); Game.hud.close_windows()
		Game.hud.open_menu(Vector2(500, 300), main.menu_for(Vector2(520, 330))); Input.warp_mouse(Vector2(500, 330)); await snap("w_menu", 0.1)
	if want("yard"): go(57, 42, 10, 42, 15); await snap("yard")
	if want("house"):
		Game.house.rooms = []; House.refresh(); go(70, 44, 0, 38, 15); await snap("house_front")
		Game.house.rooms = House.ROOMS.keys(); House.refresh(); go(70, 37, 0, 58, 13); await snap("house_empty")
		for pid: String in House.SPOTS: Game.house.built[pid] = House.BUILDS[House.SPOTS[pid][0]].size()
		House.refresh(); await snap("house_full"); go(70, 32, 0, 58, 12); await snap("house_back"); go(70, 42, 180, 40, 12); await snap("house_garden")
	if want("home"):
		var sp := func(pid: String) -> WorldObject: return main.world.objects.filter(func(o: WorldObject) -> bool: return o.id == "house_spot" and o.data.pid == pid)[0]
		Game.house.rooms = House.ROOMS.keys(); House.refresh(); go(70, 37)
		for i in ["oak_plank", "normal_plank", "maple_plank", "cloth"]: Game.add_item(i, 3)
		Game.hud.open_build(sp.call("chair")); await snap("w_build", 0.2)
		Game.hud.open_build(sp.call("altar")); await snap("w_build2", 0.2)
		Game.hud.open_wardrobe(); await snap("w_wardrobe", 0.3)
		Sailing.give_raft(); Game.hud.open_shipyard(); await snap("w_shipyard", 0.2)
		Game.boat.jobs = [Sailing._job("gull", false)]; Game.hud.open_port("saltwhistle"); await snap("w_port", 0.2)
		Game.hud.close_windows(); Game.hud.windows.open_map("sea"); await snap("w_sea", 0.2)
		for s in ["construction", "hunter", "sailing"]: Game.hud.windows.open_guide(s); await snap("w_guide_" + s, 0.2)
		Game.hud.windows.open_book("Hoppers: a Warning", "Do not shake the hopper. Do not drop the hopper. Throw the hopper, and run."); await snap("w_book", 0.2)
		Game.hud.close_windows(); Game.hud.show_tab("stats"); await snap("stats24", 0.2)
	if want("hunt"):
		go(40, 75, 20, 40, 14); await snap("camp")
		for k in [["snare", 38, 77, "full"], ["box", 40, 77, "set"], ["snare", 42, 77, "set"], ["box", 41, 75, "full"]]:
			var o = main.world._add_object({"id": "trap", "x": k[1], "z": k[2], "rot": 0, "trap": k[0]})
			Hunter.arm(o)
			if k[3] == "full": o.trap = "full"; o.prey = "finch"; o.set_model(Hunter.TRAPS[k[0]].models[1])
		go(40, 75, 0, 40, 8); await snap("traps")
		go(24, 51, 0, 42, 12); await snap("stoats"); go(21, 105, 0, 42, 12); await snap("newts"); go(98, 48, 0, 40, 10); await snap("butterflies")
	if want("sea"):
		Game.boat.hull = 1; go(70, 112, 160, 35, 16); main.world.boat.rebuild(); main.world.boat.moor(); await snap("dock_boat")
		for h in [[1, 1, 0], [2, 2, 1], [3, 1, 2], [4, 3, 3]]:
			Game.boat.hull = h[0]; Game.boat.sail = h[1]; Game.boat.hook = h[2]; main.world.boat.rebuild(); main.world.boat.moor(); Sailing.board("saltwhistle")
			main.yaw = 40; main.pitch = 38; main.zoom = 13; main.world.player.walk_to(Vector2i(140, 116)); await snap("sail_%d" % h[0], 5.0)
			Sailing.leave()
	if want("race"):
		Game.boat.hull = 3; Game.boat.sail = 2; Game.boat.hook = 2; main.world.boat.rebuild(); main.world.boat.moor(); Sailing.board("saltwhistle"); var b: Boat = main.world.boat
		b.at = Vector2(134, 118); b.tile = Vector2i(134, 118); b.start_race("sound"); b.gust = 9; main.yaw = -90; main.pitch = 32; main.zoom = 16; main.world.player.walk_to(Vector2i(154, 119)); await snap("race", 2.0); b.end_race("")
		b.at = Vector2(142, 84); b.tile = Vector2i(142, 84); b.halt(); main.zoom = 18; Sailing.interact(main.world.objects.filter(func(o): return o.id == "wreck_small")[0], "Salvage"); await snap("wreck", 2.0)
		b.halt(); b.at = Vector2(240, 14); b.tile = Vector2i(240, 14); await snap("frozen", 1.5)
	if want("islands"):
		for q: Array in [["gull", 145, 105, 40, 35, 20], ["gull2", 134, 104, -90, 30, 18], ["coconut", 192, 109, 30, 38, 18], ["frost", 221, 42, 0, 38, 20], ["frost2", 213, 34, 30, 42, 14], ["cinder", 164, 32, 0, 38, 20], ["cinder2", 156, 31, 40, 42, 13]]: go(q[1], q[2], q[3], q[4], q[5]); await snap("isle_" + q[0], 0.7)
	if want("fen"):
		var f: Pack = Packs.all.filter(func(q: Pack) -> bool: return q.id == "fen")[0]
		for k in Game.xp: Game.xp[k] = float(DB.xp_for(75))
		Game.hp = 75
		for q in ["cake", "ledger", "low_road", "gap", "notches", "king"]: Game.quests[q] = 100
		Game.quests.gap = 2; Game.flags["candle_gate"] = true; Game.quests_changed.emit()
		var see := func(x: int, z: int, yaw: float, pitch: float, zoom: float) -> void: var at: Vector2i = f.at(x, z); go(at.x, at.y, yaw, pitch, zoom)
		see.call(84, 2, 180, 30, 14); await snap("f_boards", 2.0)
		see.call(48, 39, 0, 36, 20); await snap("f_village", 2.0)
		see.call(78, 58, 0, 34, 13); await snap("f_hut", 1.5)
		see.call(22, 74, 180, 28, 20); await snap("f_abbey", 2.0)
		see.call(40, 66, 30, 30, 18); await snap("f_bog", 1.5)
		Game.quests.bell = 4
		Game.equip = {"weapon": {"id": "bellmetal_sword", "qty": 1}, "body": {"id": "bellmetal_platebody", "qty": 1}, "legs": {"id": "bellmetal_platelegs", "qty": 1}, "head": {"id": "bellmetal_helm", "qty": 1}, "shield": {"id": "bogoak_shield", "qty": 1}}; Game.equip_changed.emit()
		main.world.player.teleport(f._pit().position + Vector2i(13, 20)); main.focus = main.world.player.position; main.yaw = 0; main.pitch = 38; main.zoom = 17; await snap("f_pit", 1.5)
		f._ring(f.PEAL.duplicate()); main.world.player.interact(f._maud, "Attack")
		for i in 80:
			Game.hp = 75
			await get_tree().create_timer(0.2).timeout
			if Hazard.live.size() > 1: break
		await snap("f_maud", 0.2)
		for i in ["tollhammer", "abbess_bead", "heron_bow", "maud_clapper", "bellmetal_bar", "bell_shard", "hag_hair", "leech", "frog_spit", "raw_eel", "pike", "bog_oak_logs", "greater_attack_potion_3"]: Game.give(i)
		main.hud.windows.open_map("land"); await snap("f_map", 0.4); main.hud.close_windows()
	if want("worldmap"):
		main.hud.windows.open_map("land"); await snap("worldmap", 0.5)
		var mv: MapView = main.hud.windows.win.find_children("*", "MapView", true, false)[0]
		mv.zoom_by(0.45); await snap("worldmap_far", 0.3); main.hud.close_windows()
	if want("vale"):
		go(80, 93, 0, 34, 13); await snap("reeve", 1.0)
		go(62, 96, 0, 38, 11); await snap("churn", 0.8)
		Game.quests.cake = 2; Game.give("reeve_cake")
		go(82, 91, 0, 34, 9)
		Packs.all[0]._knock(); Game.hud.advance(0); await snap("knock1", 0.6); Game.hud.advance(0); await snap("knock2", 1.0)
		Game.hud.close_windows()
	for o in only: if o.begins_with("pack:"): for pk in Packs.all: if pk.id == o.substr(5): await pk.shots(self)
	if want("ui"):
		for k in Game.xp: Game.xp[k] = float(DB.xp_for(40))
		for q in ["cake", "ledger", "magpie", "low_road"]: Game.quests[q] = 100
		Game.quests.goose = 3; Game.quests.door = 0; Game.quests_changed.emit()
		go(63, 65, 0, 42, 14)
		main.hud.show_tab("quests"); await snap("u_quests", 1.0)
		main.hud.windows.open_quest("goose"); await snap("u_quest", 0.3)
		main.hud.panels.journal = "tasks"; main.hud.panels.refresh_quests(); main.hud.windows.open_tasks("vale"); await snap("u_tasks", 0.3)
		for id in DB.items: if hash(id) % 3 == 0: Game.bank_add(id, 1 + hash(id) % 3000)
		main.hud.panels.journal = "log"; main.hud.panels.refresh_quests(); main.hud.windows.open_log("Fish"); await snap("u_log", 0.3)
		main.hud.open_bank()
		for id in DB.items:
			if Game.bank_index(id) < 0: continue
			if DB.items[id].has("heal"): main.hud.windows.bank_move(id, 1)
			elif id.ends_with("_ore") or id.ends_with("_bar"): main.hud.windows.bank_move(id, 2)
			elif DB.items[id].has("equip"): main.hud.windows.bank_move(id, 3)
		await snap("u_bank", 0.3)
		var tip: Control = main.hud.panels.slots[0]._make_custom_tooltip("x")
		main.hud.windows.open_map("land"); await snap("u_map", 0.4)
		main.hud.windows.win.get_child(3).zoom_by(0.4); await snap("u_map2", 0.3)
		main.hud.windows.open_settings(); await snap("u_settings", 0.3)
		main.hud.close_windows()
		Game.give("steel_sword"); var holder := Ui.panel(main.hud.root, Rect2(200, 100, 260, 190), "parchment"); var slot := ItemSlot.new(); slot.put("steel_sword", 1); var tp: Control = slot._make_custom_tooltip("x"); tp.position = Vector2(12, 10); holder.add_child(tp); await snap("u_card", 0.3); holder.queue_free()
		if tip: tip.queue_free()
	if want("vale2"):
		var v: Pack = Packs.all[0]
		for k in Game.xp: Game.xp[k] = float(DB.xp_for(60))
		var find := func(id: String, key := "", val := "") -> WorldObject:
			for o: WorldObject in main.world.objects: if o.id == id and (key == "" or o.data[key] == val): return o
			return null
		var d: WorldObject = find.call("old_door", "door", "vale")
		go(d.tile.x + 1, d.tile.y + 1, 0, 30, 12); await snap("door", 1.0)
		go(67, 64, 0, 40, 10); await snap("pip", 1.0)
		Game.equip = {"body": {"id": "goose_costume", "qty": 1}, "head": {"id": "straw_boater", "qty": 1}, "feet": {"id": "yellow_boots", "qty": 1}}; Game.equip_changed.emit()
		go(46, 90, 30, 24, 5); var gs: Npc = v._goose(); gs.place(Vector2i(47, 90)); gs.scripted = true; gs._facing = 0.6; await snap("goose", 1.0)
		go(58, 76, 0, 50, 9); await snap("cupboard", 1.0)
		Game.quests.cupboard = 1; Game.quests_changed.emit()
		var c: WorldObject = find.call("cupboard")
		main.world.player.teleport(Vector2i(c.data.to[0], c.data.to[1] - 4)); main.focus = main.world.player.position; main.yaw = 0; main.pitch = 50; main.zoom = 17; await snap("runeroom", 1.5)
		Game.quests.pike = 2; go(70, 114, 160, 35, 13); v.Fishing.cast(); await snap("duke", 6.0)
		v.Fishing.stop()
		var b: WorldObject = find.call("weights_board"); go(b.tile.x, b.tile.y + 2, 0, 38, 11); await snap("board", 1.0)
		for i in ["silver_spoon", "tiny_tongs", "hand_bell", "bravery_medal", "scrap_easy", "scrap_medium", "casket_easy", "casket_medium", "paper_crown", "chef_hat", "green_cape", "heirloom_shield", "runner_boots", "cloak_of_leaves", "clever_hat", "honey", "honey_cake", "silver_lure", "duke", "duke_hat", "paper"]: Game.give(i)
		await snap("bag", 0.6)
	if want("tallow"):
		var pk: Pack = Packs.all.filter(func(q: Pack) -> bool: return q.id == "tallowgate")[0]
		for k in Game.xp: Game.xp[k] = float(DB.xp_for(70))
		Game.hp = 70
		Game.quests.cake = 100; Game.quests.ledger = 100; Game.quests.low_road = 2; Game.quests_changed.emit()
		Game.ticks = 125 * 9 + 70
		go(35, 138, 160, 28, 18); await snap("tide", 2.5)
		Talk.start(main.world.npcs.filter(func(n): return n.id == "hale")[0], "Talk-to"); await snap("hale", 1.0)
		Game.hud.close_windows()
		Game.quests.low_road = 100; Game.flags["candle_gate"] = true; Game.quests.night = 100; Game.quests_changed.emit()
		for o in main.world.objects: if o.id == "city_lamp": o.set_model("lamp_post")
		go(83, 190, 0, 30, 24); await snap("square", 1.5)
		go(66, 192, -60, 38, 16); await snap("street", 1.0)
		go(122, 180, -90, 45, 15); await snap("museum", 1.0)
		Game.hud.windows.open_map("land"); await snap("southmap", 0.3)
		Game.hud.close_windows()
		main.world.player.teleport(pk.court().tile + Vector2i(0, 4)); main.focus = main.world.player.position; main.yaw = 0; main.pitch = 40; main.zoom = 13; await snap("court", 1.5)
		Game.equip = {"weapon": {"id": "cobalt_sword", "qty": 1}, "body": {"id": "cobalt_platebody", "qty": 1}, "legs": {"id": "cobalt_platelegs", "qty": 1}, "hands": {"id": "pit_wraps", "qty": 1}, "cape": {"id": "pit_cape", "qty": 1}}; Game.equip_changed.emit()
		pk.bout(8); main.focus = main.world.player.position; main.world.player.interact(pk._fight.who, "Attack")
		for i in 60:
			Game.hp = 70
			await get_tree().create_timer(0.3).timeout
			if not Hazard.live.is_empty(): break
		await snap("pit", 0.3)
	if want("talk"):
		go(64, 66, 0, 42, 12); Talk.start(main.world.npcs.filter(func(n): return n.id == "guide")[0], "Talk-to"); await snap("talk", 1.2)
		Game.hud.close_windows()
	print("SHOTS DONE fps ", Engine.get_frames_per_second())
	get_tree().quit()

## How much each place asks of the computer: things drawn, triangles, and milliseconds of game code a frame, standing still and while running through it.
func cost() -> void:
	Game.hp = 99
	for q: String in DB.QUESTS: Game.quests[q] = 100
	Game.flags["candle_gate"] = true
	Game.world.refresh_conditions()
	for a: Array in [["Hearthmoor", 63, 65, 1, 0], ["Forest", 22, 60, 1, 0], ["Tallowgate", 84, 195, 0, -1], ["Sallowfen", 56, 292, 1, 0], ["Kettlebeck", 207, 192, 0, 1], ["Lantern Wells", 138, 290, 1, 0], ["Forfeit", 290, 300, 1, 0], ["Tamarisk", 341, 68, 0, 1], ["Desert", 420, 90, -1, 0], ["Jungle camp", 400, 225, 1, 0], ["Jungle deep", 440, 215, 1, 0], ["Mountains", 412, 384, 0, -1], ["Mountain top", 415, 341, 1, 0], ["Frostholm", 223, 40, 0, -1]]:
		go(a[1], a[2], 0, 45, 18)
		await get_tree().create_timer(1.5).timeout
		var still: Array = await _frames(1500)
		Game.running = true
		Game.player.walk_to(Game.player.tile + Vector2i(a[3], a[4]) * 24)
		var moving: Array = await _frames(4500)
		print("COST %-14s drawn %4d  triangles %7d  still %.1f / %.1f ms  running %.1f / %.1f ms  nodes %d" % [a[0], Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME), still[0], still[1], moving[0], moving[1], Performance.get_monitor(Performance.OBJECT_NODE_COUNT)])
	print("COST memory %d MB, video %d MB" % [Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0])

## Watches frames go by for a while: [the usual length of one, the longest one], in milliseconds. Run with --headless to leave out the drawing.
func _frames(ms: int) -> Array:
	var l: Array = []
	var end := Time.get_ticks_msec() + ms
	var was := Time.get_ticks_usec()
	while Time.get_ticks_msec() < end:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		l.append((now - was) / 1000.0)
		was = now
	l.sort()
	return [l[l.size() / 2], l[-1]]
