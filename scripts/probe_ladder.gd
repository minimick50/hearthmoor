extends "res://tests/run_tests.gd"
## Fights between somebody ordinary at each level and everything near that level: how long, how much it hurts, how much is learnt in an hour, and where they are.
func run() -> void:
	w = main.world; p = w.player
	var lo := int(OS.get_environment("LO")); var hi := int(OS.get_environment("HI"))
	for lvl in range(lo, hi + 1, 3):
		fresh(1)
		for s: String in ["attack", "strength", "defence", "hitpoints"]: Game.xp[s] = float(DB.xp_for(maxi(lvl, 10) if s == "hitpoints" else lvl))
		var metal := "bronze" if lvl < 5 else ("iron" if lvl < 12 else "steel")
		Game.equip = {}
		for a: Array in [["weapon", "_sword"], ["body", "_platebody"], ["legs", "_platelegs"], ["head", "_helm"], ["shield", "_shield"]]: if DB.items.has(metal + a[1]): Game.equip[a[0]] = {"id": metal + a[1], "qty": 1}
		Game.equip_changed.emit(); var cb := Game.combat_level(); var kit := Game.equip.duplicate(true); var xp := Game.xp.duplicate()
		var seen := {}; var rows: Array = []
		for n in w.npcs:
			if n is Adventurer or seen.has(n.id) or n.max_hp <= 0 or n.def.has("work") or n.def.get("boss", false) or n.tile.y >= MapData.SURFACE_H or not n.present(): continue
			var l := int(n.def.get("level", 0)); if l < cb * 0.5 or l > cb * 1.6: continue
			seen[n.id] = n
		for id: String in seen:
			var lost := 0.0; var time := 0.0; var died := 0; var got := 0.0; var runs := 14
			for i in runs:
				var c: Npc = w._add_npc(id, Vector2i(60, 60), 0); c.temp = true; c.awake = true
				p.stop(); p.place(Vector2i(60, 61)); p.dying = false; p.under_attack_by = null; p.attack_cd = 0; Game.equip = kit.duplicate(true); Game.xp = xp.duplicate(); Game.hp = Game.max_hp()
				p.interact(c, "Attack"); var t := 0; var was := Game.hp
				while not c.dead and t < 500 and not p.dying:
					w.tick(); t += 1
					if Game.hp < was: lost += was - Game.hp
					was = Game.hp
					if Game.hp <= 0: break
				if p.dying or Game.hp <= 0: died += 1; ticks(12)
				for s: String in ["attack", "strength", "defence"]: got += float(Game.xp[s]) - float(xp[s])
				time += t * DB.TICK
				if not c.dead: w.remove_npc(c)
			var n: Npc = seen[id]
			rows.append([got / time * 3600.0, "   %-14s lv %-3d at %-10s %4.0f s, loses %4.1f of %d, falls %2d%%, %5d xp an hour%s" % [id, n.def.level, n.tile, time / runs, lost / runs, Game.max_hp(), died * 100 / runs, got / time * 3600.0, ", attacks on sight" if n.def.has("aggro") else ""]])
		rows.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
		print("L fighting level %d, combat level %d, in %s" % [lvl, cb, metal])
		for r: Array in rows.slice(0, 12): print("L " + r[1])
	get_tree().quit()
