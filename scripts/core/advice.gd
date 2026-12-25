class_name Advice
extends RefCounted
## What would be worth doing now. Looks at everything about the player and picks what suits them: things that are waiting for them first,
## then something to do, then a good way to train whatever is lagging behind.

## [[icon, title, more about it, what the button does], ...]. The last one may be an empty Callable.
static func list() -> Array:
	var out: Array = []
	var win: Windows = Game.hud.windows
	var cb := Game.combat_level()
	# ---------------- waiting for you
	var pts := Knacks.points()
	if pts > 0 and DB.SKILLS.any(func(s: String) -> bool: return Knacks.why_not(s) == ""): out.append(["advice_1", "Spend %d knack point%s" % [pts, "" if pts == 1 else "s"], "Every skill has something it can get better at.", func() -> void: win.open_knacks()])
	if Hearth.lit():
		if Hearth.owed() > 0 and Hearth.site() == "": out.append(["tinderbox", "Choose what the town makes next", "The Hearth in Hearthmoor has grown.", HearthView.open])
		elif Hearth.site() != "": out.append(["hammer", "Help them make %s" % Hearth.MAKE[Hearth.site()].name, "It still wants %s." % Hearth.wanted(), HearthView.open])
		if int(Hearth.all().sat) != Hearth.today(): out.append(["tinderbox", "Sit by the Hearth", "Once a day. It picks a few skills, and you learn them faster.", HearthView.open])
	var owed: Array = Favours.everybody().filter(func(k: String) -> bool: return not Favours.asked(k))
	if not owed.is_empty(): out.append(["honey", "%s %s you a favour" % [DB.NPCS[owed[0]].name if owed.size() == 1 else "%d people" % owed.size(), "owes" if owed.size() == 1 else "owe"], "Everybody you've helped can be asked, once a day.", func() -> void: win.open_favours()])
	var ripe := {}
	var asking: Array = []
	for o in Game.world.objects:
		var ready := false
		if o.id in ["tr_plot_timber", "tr_plot_fruit"] and Grow.want(o) != "": asking.append(o)
		if o.id == "patch": ready = Farming.state(o.data.pid) == "ready"
		elif o.id in ["tr_plot_timber", "tr_plot_fruit"]: ready = Grow.state(o) in ["grown", "ready"] and (o.id == "tr_plot_timber" or Grow.state(o) == "grown" or Grow.fruit(o) > 0)
		elif o.id == "tr_perch": ready = Grow.nested(o)
		if ready: var r := _place(o.tile); ripe[r] = int(ripe.get(r, 0)) + 1
	if not asking.is_empty(): out.append(["tr_acorn", "%s wants something" % Grow.called(asking[0]), "%s, in %s.%s" % [Count.many(1, String(Grow.row(asking[0])[0])).left(1).to_upper() + Count.many(1, String(Grow.row(asking[0])[0])).substr(1), Grow.R.PLOTS[int(asking[0].data.k)][3], "" if asking.size() == 1 else " So %s %s." % [" and ".join(asking.slice(1, 3).map(func(o: WorldObject) -> String: return Grow.called(o))), "does" if asking.size() == 2 else "do"]], Callable()])
	if not ripe.is_empty(): out.append(["potato", "Something is ready to pick", ", ".join(ripe.keys().slice(0, 4)) + ("" if ripe.size() <= 4 else ", and %d more places" % (ripe.size() - 4)), Callable()])
	# ---------------- already begun
	# The quilts that are nearest to paying for something.
	var near: Array = DB.DIARIES.keys().filter(func(d: String) -> bool: return Goals.sewn(d) > 0 and Goals.short(d) in [1, 2])
	near.sort_custom(func(x: String, y: String) -> bool: return Goals.short(x) < Goals.short(y))
	for d: String in near.slice(0, 2): out.append(["needle", "%s more for %s" % ["One patch" if Goals.short(d) == 1 else "Two patches", Goals.quilt(d)], "Then it pays for something.", func() -> void: win.open_tasks(d)])
	if Field.on(): out.append(["rhea_helm", "%s: %s" % [DB.NPCS[Field.npc()].name, "take the page to Captain Rhea" if Field.full() else "find out more"], "%d of %d things found out. Try %s." % [Field.answered(), Field.ASK.size(), Field.where(Field.npc())], Field.open])
	elif cb >= 8: out.append(["steel_sword", "Ask Captain Rhea what she wants to know", "Hearthmoor. Lore experience, and points to spend.", Callable()])
	var order: Dictionary = Orders.now()
	if not order.is_empty(): out.append(["tr_guild_hat", "Finish your order", "%s: %d to go. Any orders board." % [Orders.words(order), order.left], Callable()])
	var going: Array = DB.QUESTS.keys().filter(func(q: String) -> bool: return Quest.active(q))
	if not going.is_empty():
		going.sort_custom(func(a: String, b: String) -> bool: return Quest.weight(a) < Quest.weight(b))
		out.append(["stolen_ledger", "Carry on with \"%s\"" % DB.QUESTS[going[0]].name, "%d quest%s under way." % [going.size(), "" if going.size() == 1 else "s"], func() -> void: win.open_quest(going[0])])
	# ---------------- something to do
	var big := Packs.named("giants")
	if big != null and big._now != "": out.append(["gi_sack", "%s is about" % DB.NPCS[big._now].name, "%s. There's a crowd, and anybody can join in." % big.BIG[big._now].place, Callable()])
	var run := Packs.named("runaway")
	if run != null and run.on(): out.append(["ra_cup_daisy", "Dolly has got away again", "She's on the road to %s, and she could do with a hand. Bring logs." % run.R.WAYS[run.r.k].to, Callable()])
	var q := Quest.suggested()
	if q != "": out.append(["old_letter", "Start \"%s\"" % DB.QUESTS[q].name, DB.QUESTS[q].get("start", ""), func() -> void: win.open_quest(q)])
	if cb >= 12:
		var d: Dictionary = Packs.named("delves").next()
		if not d.is_empty() and cb >= int(d.lv) - 4: out.append(["dl_lamp", "Go down to %s" % d.name, "A dungeon for about level %d. Orla Tench, in Hearthmoor, has the way." % d.lv, Callable()])
	if cb >= 34:
		var t := 0 if cb < 64 else (1 if cb < 94 else 2)
		out.append(["n13_keys", "Knock at Number Thirteen", "%s, for you and three others. Chandlers' Row, Tallowgate." % Packs.named("night").R.TIERS[t][0], Callable()])
	var left: Array = DB.TASKS.filter(func(x: Array) -> bool: return not Game.tasks.has(x[0]))
	if not left.is_empty() and Game.tasks.size() < 24: out.append(["bread", "One of the first things: %s" % left[0][1], "%d of %d done. 100 coins each, and 5,000 for all of them." % [Game.tasks.size(), DB.TASKS.size()], Callable()])
	# ---------------- what is lagging behind
	var low: Array = DB.SKILLS.duplicate()
	low.erase("hitpoints")
	low.sort_custom(func(a: String, b: String) -> bool: return float(Game.xp[a]) < float(Game.xp[b]))
	for s: String in low.slice(0, 3):
		if Game.lvl(s) >= DB.TOP: continue
		var way := best_way(s)
		out.append([_picture(s), "%s, level %d: %s" % [DB.skill_name(s), Game.lvl(s), way[1]], _up(way[2]) + ".", func() -> void: win.open_guide(s, true)])
	return out

## The most advanced way to train a skill that the player is ready for. Things done "anywhere" are kept for when there is nothing better.
static func best_way(skill: String) -> Array:
	var best: Array = WAYS[skill][0]
	for w: Array in WAYS[skill]: if Game.lvl(skill) >= int(w[0]) and int(w[0]) >= int(best[0]): best = w
	return best

const WAYS := preload("res://scripts/content/trades/rows.gd").WAYS
const Orders := preload("res://scripts/content/trades/orders.gd")
const Grow := preload("res://scripts/content/trades/grow.gd")
## What the place is called: the smallest one with a name that a tile is in, or else the name on the map that is nearest to it.
static func _place(t: Vector2i) -> String:
	var best := ""
	var least := 1 << 30
	for a: Dictionary in Game.world.map.areas:
		if String(a.get("name", "")) != "" and a.rect.has_point(t) and a.rect.get_area() < least: best = a.name; least = a.rect.get_area()
	if best != "": return best
	best = "Hearthmoor"
	var gap := 9999
	for l: Array in Game.world.map.labels:
		var d := maxi(absi(int(l[1]) - t.x), absi(int(l[2]) - t.y))
		if d < gap: gap = d; best = l[0]
	return best
static func _up(t: String) -> String: return t.left(1).to_upper() + t.substr(1)
static func _picture(s: String) -> String: return DB.SKILL_ICON[s] if DB.SKILL_ICON.get(s, "") != "" else "advice_1"
