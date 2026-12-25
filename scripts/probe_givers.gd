extends "res://tests/run_tests.gd"
## Does the first thing anybody says to somebody with a quest lead to the quest?
func want(q: String) -> void:
	for r: String in DB.QUESTS[q].get("needs", {}).get("quests", []) + DB.QUESTS[q].get("needs", {}).get("also", []):
		if DB.QUESTS.has(r): Game.quests[r] = 100; want(r)
func once(q: String, path: Array, seen: Array) -> int:
	fresh(100); want(q)
	if DB.QUESTS[q].get("needs", {}).has("points"): Game.quests["ledger"] = 100; Game.quests["cake"] = 100
	for k in Packs.all: k.started()
	w.refresh_conditions(); w._wake()
	var n: Npc = null
	for x in w.npcs: if x.id == DB.QUESTS[q].giver and not x.dead and (n == null or x.present()): n = x
	if n == null: return -1
	if not n.present(): Hours.held = 0.8; ticks(1)
	near(n); var i := [0]; var said := []
	Game.hud.auto_talk = func(o: Array) -> int:
		var c: int = 0 if o.any(func(s: String) -> bool: return "(Start quest)" in s) else (path[i[0]] if i[0] < path.size() else o.size() - 1)
		said.append("%s > %s" % ["|".join(o), o[mini(c, o.size() - 1)]]); i[0] += 1
		return mini(c, o.size() - 1)
	p.interact(n, "Talk-to"); ticks(3)
	for f in 300:
		await get_tree().process_frame
		if Game.hud.cur_talk == null: break
	Game.hud.auto_talk = Callable(); Hours.held = -1.0
	Game.hud.close_windows()
	seen.append(said)
	return 1 if Quest.started(q) else 0
func run() -> void:
	w = main.world; p = w.player
	if Game.hud.title: Game.hud.title.queue_free(); Game.hud.title = null
	var part := int(OS.get_environment("PART")); var k := 0
	for q: String in DB.QUESTS:
		k += 1
		if k % 4 != part or not DB.QUESTS[q].has("giver"): continue
		var ok := false; var seen: Array = []; var r := 0; var tries := 0
		for path: Array in [[], [0], [1], [2], [3], [0, 0], [1, 0], [2, 0], [0, 1], [1, 1], [0, 0, 0], [0, 1, 0], [4], [4, 0]]:
			tries += 1; r = await once(q, path, seen)
			if r != 0: ok = r == 1; break
		print("G %-14s %-14s %s" % [q, DB.QUESTS[q].giver, "ok after %d" % tries if ok else "!! NOT OFFERED r=%d %s" % [r, seen.slice(0, 5)]])
	get_tree().quit()
