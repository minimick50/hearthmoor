extends "res://tests/run_tests.gd"
## Every quest's giver, and every place in the first tasks: the road there from the town square, and what would go for somebody of level CB on the way.
func run() -> void:
	w = main.world; p = w.player; fresh(1)
	var from := Vector2i(60, 63); 
	for q: String in DB.QUESTS:
		var d: Dictionary = DB.QUESTS[q]
		if not d.has("giver"): continue
		for r: String in DB.QUESTS: Game.quests.erase(r)
		_done_before(q); w.refresh_conditions()
		for k in Packs.all: k.started()
		var need: Dictionary = d.get("needs", {}); var cb := maxi(int(need.get("combat", 0)), 8)
		for r: String in Game.quests: cb = maxi(cb, int(DB.QUESTS[r].get("needs", {}).get("combat", 0)))
		var g: Npc = null
		for n in w.npcs: if n.id == d.giver and n.tile.y < MapData.SURFACE_H and (g == null or n.dist(from) < g.dist(from)): g = n
		if g == null: print("R %-10s %-7s giver %s is not up here" % [q, d.level, d.giver]); continue
		p.place(from)
		var path := w.path_to_entity(from, g, 1)
		if path.is_empty(): print("R %-10s %-7s %s at %s: no road on foot" % [q, d.level, d.giver, g.tile]); continue
		var bad := {}
		for t: Vector2i in path:
			for n in w.npcs:
				if n is Adventurer or not n.def.has("aggro") or n.dead or n.max_hp <= 0 or n.def.has("work") or not n.present(): continue
				if int(n.def.level) <= cb * 1.5 + 4: continue
				var r := maxi(absi(n.spawn.x - t.x), absi(n.spawn.y - t.y))
				if r <= int(n.def.aggro) + n.wander: bad["%s %d at %s" % [n.id, n.def.level, n.spawn]] = mini(int(bad.get("%s %d at %s" % [n.id, n.def.level, n.spawn], 99)), r)
		print("R %-14s Renown %2d %s at %s: %d steps%s" % [q, cb, d.giver, g.tile, path.size(), "" if bad.is_empty() else "   !! " + str(bad)])
	get_tree().quit()
