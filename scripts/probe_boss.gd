extends "res://tests/run_tests.gd"
## Each quest's fight, at levels round the one it asks for, with what somebody of that level wears and eats. Nothing clever is done: they hit it, and eat.
const KITS := {20: "steel", 25: "steel", 30: "cobalt", 35: "cobalt", 40: "verdite", 45: "verdite", 50: "sunsteel", 55: "sunsteel", 60: "sunsteel", 65: "sunsteel", 70: "sunsteel", 75: "sunsteel", 80: "sunsteel"}
func food_for(l: int) -> String:
	var best := "bread"
	for f: String in DB.items:
		if not DB.items[f].has("heal") or not DB.RAW.has(f) if "RAW" in DB else false: continue
		pass
	return {0: "trout", 1: "salmon", 2: "lobster", 3: "swordfish"}[clampi((l - 15) / 13, 0, 3)]
func run() -> void:
	w = main.world; p = w.player
	for f in ["trout", "salmon", "lobster", "swordfish", "shark"]: print("Q food ", f, " ", DB.items.get(f, {}).get("heal", "none"))
	var a := OS.get_environment("DO").split(" ")
	for job in a:
		var id := job.get_slice(":", 0); var gear: Array = []
		for ls in job.get_slice(":", 1).split(","):
			var l := int(ls); var won := 0; var ate := 0; var secs := 0; var left := 0; var g: String = KITS[l]; var N := 8
			for r in N:
				fresh(1); seed(r * 77 + l)
				for s: String in ["attack", "strength", "defence", "hitpoints"]: Game.xp[s] = float(DB.xp_for(l))
				for s: String in ["prayer", "ranged", "magic"]: Game.xp[s] = float(DB.xp_for(maxi(1, l / 2)))
				for it: String in ["_sword", "_platebody", "_platelegs", "_helm", "_shield"]: if DB.items.has(g + it): Game.give(g + it); Game.equip_slot(slot(g + it))
				gear = Game.equip.keys(); Game.hp = Game.max_hp(); var food := food_for(l); Game.give(food, 1); Game.inv.fill(null)
				for i in 18: Game.add_item(food) if Game.has_method("add_item") else Game.give(food)
				p.teleport(Vector2i(50, 118) if false else Vector2i(35, 90)); for n in w.npcs: if n.dist(p.tile) < 14 and not n.temp: n.hidden_ticks = 9999
				Game.quests["king"] = 3
				var e := w._add_npc(id, p.tile + Vector2i(2, 0), 0); e.temp = true; e.awake = true; var t := 0
				while not e.dead and not p.dying and t < 1500:
					t += 1
					var bad := {}
					for h: Dictionary in Hazard.live: for q: Vector2i in h.tiles: bad[q] = true
					if bad.has(p.tile) and t % 2 == 0:
						var best := p.tile
						for z in range(-4, 5): for x in range(-4, 5):
							var q := p.tile + Vector2i(x, z)
							if not bad.has(q) and not w.is_blocked(q) and (best == p.tile or Vector2(q - p.tile).length() < Vector2(best - p.tile).length()): best = q
						if best != p.tile: p.walk_to(best)
					elif p.target != e and p.busy <= 0 and p.path.is_empty(): p.interact(e, "Attack")
					if Game.hp * 100 < Game.max_hp() * 45 and p.eat_cd <= 0 and slot(food) >= 0: Actions.item_action(slot(food), "Eat"); ate += 1
					w.tick()
				if e.dead: won += 1; left += Game.hp * 100 / Game.max_hp()
				secs += int(t * DB.TICK); p.dying = false; p.stop()
				if is_instance_valid(e): w.remove_npc(e)
			print("Q %-14s lv %3d  at %d (Renown %d, %s, %s): won %d of %d, ate %.1f of 18, %d s" % [id, DB.NPCS[id].level, l, Game.combat_level(), g, food_for(l), won, N, ate / float(N), secs / N])
	get_tree().quit()
