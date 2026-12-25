extends "res://tests/run_tests.gd"
## Opens saves from older versions, plays on, opens every window, and saves again. PART PARTS DIR
func run() -> void:
	w = main.world; p = w.player
	var dir := OS.get_environment("DIR"); var part := int(OS.get_environment("PART")); var parts := int(OS.get_environment("PARTS")); var k := -1
	if Game.hud.title: Game.hud.title.queue_free(); Game.hud.title = null
	Game.hud.show_game_ui(true)
	for f: String in DirAccess.get_files_at(dir):
		k += 1
		if k % parts != part: continue
		print("OLD ", f)
		var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(dir + "/" + f))
		var lost := {}
		for key: String in ["bank", "inv"]: for e in d[key]: if e != null and not DB.items.has(e.id): lost[e.id] = true
		if not lost.is_empty(): print("LOST %s has %d things that no longer exist: %s" % [f, lost.size(), lost.keys().slice(0, 12)])
		# Something in every slot, out of what they had.
		d["equip"] = {}
		for e in d.bank: if e != null and DB.items.has(e.id) and DB.items[e.id].has("equip") and not d.equip.has(DB.items[e.id].equip.slot): d.equip[DB.items[e.id].equip.slot] = {"id": e.id, "qty": 1}
		var before := {}
		for e in d.bank: if e != null: before[e.id] = before.get(e.id, 0) + int(e.qty)
		var levels := {}; for s: String in d.xp: levels[s] = float(d.xp[s])
		Game.from_dict(d); main.begin(); main.playing = false
		for id: String in before: if DB.items.has(id) and Game.bank.filter(func(e: Variant) -> bool: return e != null and e.id == id).is_empty(): print("GONE %s lost %s from the bank" % [f, id])
		for q: String in d.quests: if not DB.QUESTS.has(q): print("GONE %s: no quest %s" % [f, q])
		for i in 60: Game.hp = Game.max_hp(); w.tick()
		for at: Vector2i in [Vector2i(362, 84), Vector2i(210, 195), Vector2i(58, 288), Vector2i(74, 36)]:
			p.teleport(at); for i in 12: Game.hp = Game.max_hp(); w.tick()
		for q: String in DB.QUESTS: Quest.stage(q); Quest.done(q)
		for m: String in ["open_bank", "open_day", "open_exchange", "open_next", "open_favours", "open_knacks", "open_music", "open_records", "open_settings", "open_plans", "open_wardrobe", "open_shipyard"]:
			Game.hud.windows.call(m); await get_tree().process_frame; Game.hud.close_windows()
		for t: Array in Game.hud.TABS: Game.hud.show_tab(t[0]); await get_tree().process_frame
		for e in Game.bank: if e != null: DB.item_name(e.id)
		var again: Dictionary = JSON.parse_string(JSON.stringify(Game.to_dict()))
		var n1 := Game.bank.size(); Game.from_dict(again)
		if Game.bank.size() != n1: print("GONE %s: the bank goes from %d to %d when it is saved again" % [f, n1, Game.bank.size()])
	print("OLDDONE")
	get_tree().quit()
