extends "res://tests/run_tests.gd"
## Whole laps, walking and all: how long, and what an hour of it is worth.
func run() -> void:
	w = main.world; p = w.player
	if Game.hud.title: Game.hud.title.queue_free(); Game.hud.title = null
	Game.hud.show_game_ui(true); main.begin(); main.playing = false; Crowd.clear(); Hours.held = 0.4; Weather.held = "fair"
	for q: Array in [["fenn", 1, func(o: WorldObject) -> bool: return o.id.begins_with("ag_") and o.data.has("step"), 6], ["fenn", 25, func(o: WorldObject) -> bool: return o.id.begins_with("ag_") and o.data.has("step"), 6],
		["verge", 55, func(o: WorldObject) -> bool: return o.id.begins_with("tree_") and o.data.has("step"), 6], ["verge", 75, func(o: WorldObject) -> bool: return o.id.begins_with("tree_") and o.data.has("step"), 6], ["geyser", 55, func(o: WorldObject) -> bool: return o.id == "geyser_step", 8], ["laurels", 78, func(o: WorldObject) -> bool: return o.id.begins_with("la_step_"), 0]]:
		fresh(q[1]); for k: String in ["peaks_lift", "verge", "gap"]: pass
		for id: String in DB.QUESTS: Game.quests[id] = 100
		var l: Array = w.objects.filter(q[2]); l.sort_custom(func(a: WorldObject, b: WorldObject) -> bool: return int(a.data.step) < int(b.data.step))
		if l.is_empty(): print("LAP %s none" % q[0]); continue
		var first: WorldObject = l[0]; near(first)
		var t0 := 0; var x0 := 0.0; var laps := 0; var stuck := ""
		for lap in 5:
			if lap == 1: t0 = Game.ticks; x0 = float(Game.xp.agility)
			for o: WorldObject in l:
				var ok := false
				for try_ in 3:
					p.interact(o, o.options()[0])
					for i in 90:
						w.tick(); Game.hp = Game.max_hp()
						if Rounds._done.has(int(o.data.step)) or (Rounds.course == "" and int(o.data.step) == int(l[-1].data.step)): ok = true
						if ok and p.busy == 0: break
					if ok: break
				if not ok: stuck += "%d " % int(o.data.step)
			if lap >= 1: laps += 1
		var t := Game.ticks - t0; print("LAP %-8s level %d: %.1f s a lap, %.0f XP a lap, %.1fk an hour, energy %d %s" % [q[0], q[1], t * DB.TICK / laps, (float(Game.xp.agility) - x0) / laps, (float(Game.xp.agility) - x0) / (t * DB.TICK) * 3.6, Game.energy, "STUCK AT " + stuck if stuck != "" else ""])
	get_tree().quit()
