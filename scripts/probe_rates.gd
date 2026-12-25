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
	for l: int in [5, 10, 15, 20, 25, 30, 40, 50, 60, 70, 80, 90]:
		for how: String in ["melee", "ranged", "magic"]:
			k += 1
			if k % parts != part: continue
			fresh(l); gear(l, how); var cl := Game.combat_level()
			var ids := {}
			for n in w.npcs: if n.attackable() and not n is Adventurer and n.wander > 0 and not n.id.begins_with("dl_") and int(n.def.get("level", 0)) >= cl * 0.45 and int(n.def.get("level", 0)) <= cl * 1.15 and not n.def.has("if") and w.npcs.filter(func(q: Npc) -> bool: return q.id == n.id and q.dist(n.spawn) < 12).size() >= 3: ids[n.id] = int(n.def.level)
			var names: Array = ids.keys(); names.sort_custom(func(a: String, b: String) -> bool: return ids[a] < ids[b])
			var pick: Array = [names[0], names[names.size() / 3], names[names.size() * 2 / 3], names[-1]] if names.size() > 4 else names
			var out: Array = []
			for id: String in pick:
				for s: String in DB.SKILLS: Game.xp[s] = float(DB.xp_for(l))
				var first: Npc = w.npcs.filter(func(n: Npc) -> bool: return n.id == id and w.npcs.filter(func(q: Npc) -> bool: return q.id == id and q.dist(n.spawn) < 12).size() >= 3)[0]
				p.teleport(first.spawn); if w.is_blocked(p.tile): near(first)
				var had := 0.0; for s: String in Fit.FIGHTING: had += float(Game.xp[s])
				var began := Game.ticks; var lost := 0; var kills := 0; var dealt := 0; var fell := 0; Game.combat_style = 0
				Game.hp = Game.max_hp(); var foe: Npc = null; var last := 0
				while Game.ticks - began < 500:
					if foe == null or foe.dead or p.target != foe:
						if foe != null and foe.dead: kills += 1
						var l2: Array = w.about().filter(func(n: Npc) -> bool: return n.id == id and not n.dead and n.dist(p.tile) < 26)
						l2.sort_custom(func(a: Npc, b: Npc) -> bool: return a.dist(p.tile) < b.dist(p.tile))
						foe = l2[0] if not l2.is_empty() else null
						if foe != null: p.interact(foe, "Attack")
					var h := Game.hp
					if answer and Beat.coming() != null and Beat.coming().tell.answer == "" and Beat.left(Beat.coming()) <= Beat.late(): Beat.answer("brace" if Beat.coming().tell.kind == "melee" else "step")
					w.tick()
					if Game.hp < h: lost += h - Game.hp
					if Game.hp < Game.max_hp() * 0.35 or p.dying: fell += 1 if p.dying else 0; p.dying = false; Game.hp = Game.max_hp()
					Game.energy = 100.0
				var xp := -had; for s: String in Fit.FIGHTING: xp += float(Game.xp[s])
				var mins := (Game.ticks - began) * DB.TICK / 60.0
				out.append("%s(%d): %dk/h, %.1f kills/min, loses %.0f/min of %d" % [id, ids[id], int(xp / mins * 60.0 / 1000.0), kills / mins, lost / mins, Game.max_hp()])
			print("RATE L%02d c%d %-6s [%s%s] %s" % [l, cl, how, Game.equip.get("weapon", {}).get("id", "-"), " " + Game.autocast if how == "magic" else "", " | ".join(out)])
	get_tree().quit()
