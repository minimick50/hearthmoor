extends "res://tests/run_tests.gd"
const Hunts := preload("res://scripts/content/vale/hunts.gd")
func run() -> void:
	await get_tree().create_timer(0.5).timeout
	w = main.world; p = w.player
	var k: Pack = Packs.named("vale")
	var bad := 0
	var stages := 0
	var t1 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t1 < 80000:
		fresh([99, 60, 75].pick_random()); Hunts.send_away()
		for q: String in DB.QUESTS: Game.quests[q] = 100
		w.refresh_conditions()
		var tier := "elite"
		p.teleport(Vector2i(63, 76)); ticks(2); Game.give("scrap_" + tier); k.item_act("scrap_" + tier, 0, "Read")
		var steps := 0
		while Game.has("scrap_" + tier) and steps < 24:
			steps += 1
			Game.hp = Game.max_hp(); p.dying = false
			var h: Dictionary = Hunts.now(tier)
			if h.is_empty(): break
			if h.kind == "fight":
				for n: Npc in w.npcs.duplicate(): if n.id == "rival_" + tier: n.die(); k.killed(n); w.remove_npc(n)
			elif h.kind == "show":
				var id: String = Hunts.SHOW[tier][h.n][0]
				var ob: Array = w.objects.filter(func(o: WorldObject) -> bool: return o.id == id)
				if ob.is_empty(): k.use_on(npc(id), "scrap_" + tier, 0)
				else: k.use_on(ob[0], "scrap_" + tier, 0)
			elif h.kind == "perch":
				var r: Array = Hunts.DIG[tier][int(h.n)]
				var had := Hunts.following(); var t0 := Game.ticks; var l: Array = []
				p.teleport(Vector2i(r[0], r[1]))
				for i in 6: Game.hp = Game.max_hp(); ticks(1); l.append("%s%s%s%s" % ["F" if Hunts.following() else "-", "D" if p.dying else "", Hunts.now(tier).get("kind", "?").left(2), p.tile])
				stages += 1
				if not Hunts.following(): bad += 1; printerr("QQ ", r, " had ", had, " t0 ", t0, " ", l, " ", log_lines.slice(-3)); break
			else:
				if not Hunts.following(): p.teleport(Vector2i(63, 76)); ticks(2); k.item_act("scrap_" + tier, 0, "Read")
				for go in 16:
					if not Hunts.following(): break
					var from: Vector2i = Hunts.bird.tile
					Game.hp = Game.max_hp(); p.teleport(from); ticks(1)
	printerr("QQ bad ", bad, " of ", stages)
	get_tree().quit()
