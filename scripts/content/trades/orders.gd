extends RefCounted
## Orders: do some of what a skill is for, and be paid for it. The boards in every town hand them out, for sixteen skills.
const R := preload("res://scripts/content/trades/rows.gd")

static func now() -> Dictionary: return Game.flags.get("tr_order", {})
static func chits() -> int: return int(Game.flags.get("tr_chits", 0))
static func pay(n: int) -> void: Game.flags["tr_chits"] = chits() + n
static func done() -> int: return int(Game.flags.get("tr_orders", 0))

## Everything that a skill could be asked for: [level, note kind, what, XP for each, name].
static func things(skill: String) -> Array:
	var out: Array = []
	var kind: String = R.JOBS[skill][0]
	match skill:
		"woodcutting": for t: String in DB.TREES: out.append([DB.TREES[t].level, kind, DB.TREES[t].log, DB.TREES[t].xp, ""])
		"mining": for r: String in DB.ROCKS: if DB.ROCKS[r].ore != "" and r != "fine": out.append([DB.ROCKS[r].level, kind, DB.ROCKS[r].ore, DB.ROCKS[r].xp, ""])
		"fishing": for f: String in DB.FISHING: for c: Array in DB.FISHING[f]["catch"]: out.append([c[1], kind, c[0], c[2], ""])
		"firemaking": for g: String in DB.LOGS: out.append([DB.LOGS[g][0], kind, g, DB.LOGS[g][1], ""])
		"farming": for c: String in DB.CROPS: out.append([DB.CROPS[c].level, kind, DB.CROPS[c].gives, DB.CROPS[c].harvest, ""])
		"runecraft": for a: String in DB.ALTARS: if not a in ["bond", "star"]: out.append([DB.ALTARS[a][0], kind, a + "_rune", float(DB.ALTARS[a][1]) / (1 + Game.lvl("runecraft") / int(DB.ALTARS[a][2])), ""])
		"thieving":
			for p: String in DB.PICKPOCKET: out.append([DB.PICKPOCKET[p].level, kind, p, DB.PICKPOCKET[p].xp, DB.NPCS[p].name])
			for q: String in DB.STALLS: out.append([DB.STALLS[q].level, kind, q, DB.STALLS[q].xp, WorldObject.DEFS[q].name])
		"hunter": for n: String in Hunter.PREY: out.append([Hunter.PREY[n].level, kind, n, Hunter.PREY[n].xp, DB.NPCS[n].name])
		"prayer": for b: String in DB.BONES: out.append([{"bones": 1, "big_bones": 20, "tr_old_bones": 45, "gilded_bones": 60, "drake_bones": 70}.get(b, 50), kind, b, DB.BONES[b], ""])
		"agility": out.append([1, kind, "", 60.0 + Game.lvl("agility") * 4.0, ""])
		"construction": out.append([1, kind, "", 40.0 + Game.lvl("construction") * 8.0, ""])
		_:
			for r in DB.recipes:
				if r.skill != skill or r.has("old") or float(r.xp) < 4.0 or (r.has("quest") and not Quest.done(r.quest)) or DB.items[r.out].get("untradeable", false): continue
				out.append([r.level, "smelt" if skill == "smithing" and r.station == "furnace" else kind, r.out, float(r.xp) / int(r.qty), ""])
	# Cleaning counts too, and it is all that a beginner can do.
	if skill == "herblore": for h: Array in [[1, "mossleaf", 2.5], [5, "bitterwort", 3.8], [20, "silverthyme", 5.0]]: out.append([h[0], "clean", h[1], h[2] * 2.0, ""])
	return out

static func fresh(skill := "") -> Dictionary:
	var any := skill == ""
	if any: skill = R.JOBS.keys().pick_random()
	var lv := Game.lvl(skill)
	var l := things(skill).filter(func(q: Array) -> bool: return int(q[0]) <= lv and float(q[3]) > 0.0)
	if l.is_empty(): return {}
	l.shuffle()
	l.sort_custom(func(a: Array, b: Array) -> bool: return int(a[0]) > int(b[0]))
	var last: String = Game.flags.get("tr_last", "")
	var q: Array = l.slice(0, 6).pick_random()
	if q[2] == last and l.size() > 1: q = l.slice(0, 6).filter(func(o: Array) -> bool: return o[2] != last).pick_random() if l.slice(0, 6).any(func(o: Array) -> bool: return o[2] != last) else q
	var n := clampi(roundi((160.0 + lv * 10.0 + lv * lv * 0.9) / float(q[3])), 4 if skill in ["agility", "construction"] else 6, 400 if skill == "runecraft" else 60)
	if skill in ["agility", "construction"]: n = clampi(3 + lv / 15, 3, 9)
	return {"skill": skill, "kind": q[1], "what": q[2], "n": n, "left": n, "xp": roundi(n * float(q[3]) * 0.3 + lv * 4), "any": any, "name": q[4] if q[4] != "" else (DB.item_name(q[2]) if q[2] != "" else "")}

static func words(o: Dictionary) -> String:
	var f: String = {"smelt": "Smelt %s", "clean": "Clean %s"}.get(o.kind, R.JOBS[o.skill][1])
	if f.count("%") > 1: return f % [o.n, String(o.name).to_lower()]
	return f % (Count.many(int(o.n), String(o.name).to_lower()) if "%s" in f else o.n)

static func reward(o: Dictionary) -> int:
	var c := 2 + Game.lvl(o.skill) / 12
	if o.any: c = ceili(c * 1.5)
	return c * (3 if (done() + 1) % 5 == 0 else 1)

static func open() -> void:
	var o := now()
	if o.is_empty():
		Game.hud.pick("Which trade? (%d orders finished, %d chits)" % [done(), chits()], ["Surprise me (half as many chits again)"] + R.JOBS.keys().map(func(k: String) -> String: return "%s (level %d)" % [k.capitalize(), Game.lvl(k)]), func(i: int) -> void: offer("" if i == 0 else R.JOBS.keys()[i - 1]))
		return
	Game.hud.choose("%s: %d to go." % [words(o), o.left], ["I'm getting on with it.", "Tear it up. (1 chit)"], func(i: int) -> void:
		if i != 1: return
		if chits() < 1: Game.say("You need a chit for that. Paper isn't free."); return
		pay(-1)
		Game.flags.erase("tr_order")
		Game.say("You tear it up. It was in triplicate, so that takes a moment."))

static func offer(skill: String) -> void:
	var o := fresh(skill)
	if o.is_empty(): Game.say("There's nothing on the board for that today."); return
	Game.hud.choose("%s." % words(o), ["I'll do it. (%s %s XP, %d chits)" % [Ui.commas(o.xp), DB.skill_name(o.skill), reward(o)], "Another one.", "Not now."], func(i: int) -> void:
		if i == 0: take(o)
		elif i == 1: Game.flags["tr_last"] = o.what; offer(skill))

static func take(o: Dictionary) -> void:
	Game.flags["tr_order"] = o
	Game.flags["tr_last"] = o.what
	Game.say("Order: %s. You're paid when the last one is done, wherever you are." % words(o), Color("#7f0000"))

static func noted(kind: String, what: String, n: int) -> void:
	var o := now()
	if o.is_empty() or o.kind != kind or (o.what != "" and o.what != what): return
	o.left = int(o.left) - n
	Game.flags["tr_order"] = o
	if o.left > 0:
		if int(o.left) % 10 == 0: Game.say("Order: %d to go." % o.left)
		return
	Game.flags.erase("tr_order")
	var c := reward(o)
	pay(c)
	Game.flags["tr_orders"] = done() + 1
	Game.add_xp(o.skill, float(o.xp))
	Game.give("coins", 40 + Game.lvl(o.skill) * 45)
	Game.say("Order finished: %s. %d chits%s" % [words(o), c, ", three times as many because it is your %dth." % done() if done() % 5 == 0 else "."], Color("#7f0000"))
	Game.hud.toast("Order finished", words(o))
	Sfx.jingle("task_done")
	Game.note("order", o.skill)

static func shop() -> void:
	Game.hud.pick("You have %d chits." % chits(), R.SHOP.map(func(q: Array) -> String: return "%s: %d" % [DB.item_name(q[0]) if DB.items.has(q[0]) else q[0], q[1]]), func(i: int) -> void: buy(i))

static func buy(i: int) -> bool:
	var q: Array = R.SHOP[i]
	if chits() < int(q[1]): Game.say("That's %d chits. Finish an order or two." % q[1]); return false
	pay(-int(q[1]))
	if DB.items.has(q[0]): Game.give(q[0])
	else:
		var l: Array = (R.TIMBER.keys() + R.FRUIT.keys()).filter(func(k: String) -> bool: return int((R.TIMBER.get(k, R.FRUIT.get(k)) as Array)[1]) <= Game.lvl("farming") + 12)
		for k in 3: Game.give(l.pick_random())
	Game.say("Martha stamps your chits and hands it over: %s." % (Count.thing(q[0]) if DB.items.has(q[0]) else "three tree seeds"))
	Sfx.play("coins")
	return true
