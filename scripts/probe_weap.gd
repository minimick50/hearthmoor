extends "res://tests/run_tests.gd"
## What fighting is worth, and what it costs, at every level and with every kind of weapon. PART PARTS ANSWER=1 (braces and steps)
func gear(l: int, how: String) -> void:
	Game.equip.clear(); Game.inv.fill(null)
	var best := {}
	for id: String in DB.items:
		var it: Dictionary = DB.items[id]
		if not it.has("equip") or it.equip.slot in ["ring", "amulet", "cape"] or it.get("untradeable", false) or String(id).begins_with("dl_") or String(id).contains("gilded") or String(id).contains("kingdom"): continue
		if not it.equip.req.keys().all(func(s: String) -> bool: return s in Fit.FIGHTING and int(it.equip.req[s]) <= l): continue
		var b: Dictionary = it.equip.bonus; var sl: String = it.equip.slot
		var stat := {"melee": "atk_melee", "ranged": "atk_ranged", "magic": "atk_magic"}[how] as String
		if sl == "weapon":
			if how == "melee" and (it.has("ammo") or it.get("thrown", false) or it.get("magic_staff", false) or it.get("range", 1) > 1 or it.get("two_handed", false)): continue
			if how == "ranged" and not it.has("ammo") and not String(id).ends_with("shortbow"): continue
			if how == "magic" and not it.get("magic_staff", false): continue
		if sl == "ammo" and (how != "ranged" or not String(id).ends_with("_arrow")): continue
		if sl == "shield" and how == "ranged": continue
		var v := float(b.get(stat, 0)) * 2.0 + float(b.get("str", b.get("strength", 0))) * (2.0 if how == "melee" else 0.0) + float(b.get("rstr", 0)) * 2.0 + (float(b.get("def_melee", 0)) if sl != "weapon" else 0.0) + 0.001 * int(it.value) / 1000.0
		if not best.has(sl) or v > best[sl][0]: best[sl] = [v, id]
	for sl: String in best: Game.equip[sl] = {"id": best[sl][1], "qty": 5000 if sl == "ammo" else 1}
	if how == "magic":
		for r: String in ["air", "water", "earth", "fire", "mind", "chaos", "death", "blood", "nature", "law"]: if DB.items.has(r + "_rune"): Game.give(r + "_rune", 100000)
		var sp := ""; var hi := -1
		for s: Dictionary in DB.SPELLS: if s.get("type", "") == "combat" and int(s.level) <= l and int(s.level) > hi and not s.has("quest") and not String(s.id).begins_with("hd_"): hi = int(s.level); sp = s.id
		Game.autocast = sp
	else: Game.autocast = ""
	Game.equip_changed.emit()
func run() -> void:
	w = main.world; p = w.player
	if Game.hud.title: Game.hud.title.queue_free(); Game.hud.title = null
	Game.hud.show_game_ui(true); main.begin(); main.playing = false; Crowd.clear(); Hours.held = 0.4; Weather.held = "fair"
	var part := int(OS.get_environment("PART")); var parts := int(OS.get_environment("PARTS")); var k := -1; var answer := OS.get_environment("ANSWER") == "1"
	for q: Array in [[10, "steel", "paper_imp"], [15, "steel", "pit_mole"], [20, "cobalt", "skeleton"], [30, "verdite", "wolf"], [40, "sunsteel", "sands_raider"], [60, "hoarsteel", "dust_devil"]]:
		for wp: String in ["dagger", "sword", "axe", "battleaxe", "greatsword", "mace", "spear", "maul", "BOW", "MAGIC"]:
			var l: int = q[0]; var id_: String = q[1] + "_" + wp
			if not wp in ["BOW", "MAGIC"] and not DB.items.has(id_): continue
			k += 1
			if k % parts != part: continue
			fresh(l); gear(l, {"BOW": "ranged", "MAGIC": "magic"}.get(wp, "melee"))
			if not wp in ["BOW", "MAGIC"]: Game.equip["weapon"] = {"id": id_, "qty": 1}
			if wp in ["greatsword", "maul"]: Game.equip.erase("shield")
			Game.flags["handy"] = {}
			Game.equip_changed.emit()
			var out: Array = []
			for seed_: int in [1, 2, 3]:
				seed(seed_)
				for s_: String in DB.SKILLS: Game.xp[s_] = float(DB.xp_for(l))
				var first: Npc = w.npcs.filter(func(n: Npc) -> bool: return n.id == q[2])[0]
				p.teleport(first.spawn); if w.is_blocked(p.tile): near(first)
				var had := 0.0; for s_: String in Fit.FIGHTING: had += float(Game.xp[s_])
				var began := Game.ticks; var lost := 0; var kills := 0; Game.combat_style = 0; Game.hp = Game.max_hp(); var foe: Npc = null
				while Game.ticks - began < 600:
					if foe == null or foe.dead or p.target != foe:
						if foe != null and foe.dead: kills += 1
						var l2: Array = w.about().filter(func(n: Npc) -> bool: return n.id == q[2] and not n.dead and n.dist(p.tile) < 30)
						l2.sort_custom(func(a: Npc, b: Npc) -> bool: return a.dist(p.tile) < b.dist(p.tile))
						foe = l2[0] if not l2.is_empty() else null
						if foe != null: p.interact(foe, "Attack")
					var h := Game.hp
					if answer and Beat.coming() != null and Beat.coming().tell.answer == "" and Beat.left(Beat.coming()) <= Beat.late(): Beat.answer("brace" if Beat.coming().tell.kind == "melee" else "step")
					w.tick()
					if Game.hp < h: lost += h - Game.hp
					if Game.hp < Game.max_hp() * 0.4 or p.dying: p.dying = false; Game.hp = Game.max_hp()
					Game.energy = 100.0
				var xp := -had; for s_: String in Fit.FIGHTING: xp += float(Game.xp[s_])
				var mins := (Game.ticks - began) * DB.TICK / 60.0
				out.append([xp / mins * 0.06, kills / mins, lost / mins])
			var mean := func(j: int) -> float: return (out[0][j] + out[1][j] + out[2][j]) / 3.0
			print("WEAP L%02d %-10s %-24s speed %s  %5.1fk XP/h  %4.1f kills/min  loses %5.1f/min" % [l, wp, Game.equip.weapon.id, DB.items[Game.equip.weapon.id].get("speed", 4), mean.call(0), mean.call(1), mean.call(2)])
	get_tree().quit()
