extends "res://tests/run_tests.gd"
## Pockets, stalls and laps: what an hour is worth at each level.
func run() -> void:
	w = main.world; p = w.player
	if Game.hud.title: Game.hud.title.queue_free(); Game.hud.title = null
	Game.hud.show_game_ui(true); main.begin(); main.playing = false; Crowd.clear(); Hours.held = 0.4; Weather.held = "fair"
	var marks: Array = DB.PICKPOCKET.keys(); marks.sort_custom(func(a: String, b: String) -> bool: return int(DB.PICKPOCKET[a].level) < int(DB.PICKPOCKET[b].level))
	for id: String in marks:
		var d: Dictionary = DB.PICKPOCKET[id]; var out: Array = []
		var worth := 0.0
		for l: Array in d.loot: worth += float(DB.items[l[0]].value) * (l[1] + l[2]) / 2.0 / d.loot.size()
		for up: int in [0, 10, 25]:
			fresh(mini(99, int(d.level) + up))
			var best := [0.0, 0, 0.0, 0.0]
			for stop in range(1, 8):
				var xp := 0.0; var coin := 0.0; var t := 0.0; var fail := 0
				for go in 600:
					t += 2.0; var deep := 0; var haul := 0.0
					while deep < stop:
						t += Pockets.EACH if deep > 0 else 0
						if randf() < Pockets.risk(d, deep): fail += 1; t += 12.0; haul = 0.0; break
						haul += worth * (1.0 + 0.4 * deep); xp += float(d.xp) * (0.85 + 0.15 * deep); deep += 1
					coin += haul; t += Pockets.SETTLE
				var h := 3600.0 / (t * DB.TICK)
				if xp * h > best[0]: best = [xp * h, stop, coin * h, fail / 600.0]
			out.append("+%d: %.0fk XP %.0fk coins (go %d deep, caught %d%%)" % [up, best[0] / 1000.0, best[2] / 1000.0, best[1], int(best[3] * 100)])
		print("PK %2d %-18s x%d %s" % [d.level, id, w.npcs.filter(func(n: Npc) -> bool: return n.id == id).size(), " | ".join(out)])
	for s: String in DB.STALLS: print("ST %d %s xp %s respawn %s => %.0fk/h max" % [DB.STALLS[s].level, s, DB.STALLS[s].xp, DB.STALLS[s].respawn, float(DB.STALLS[s].xp) * 6000.0 / (float(DB.STALLS[s].respawn) + 2.0) / 1000.0])
	get_tree().quit()
