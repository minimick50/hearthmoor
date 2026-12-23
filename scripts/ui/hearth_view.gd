class_name HearthView
extends RefCounted
## The page about the town's fire: how it is doing, what was fed to it today, what it favours, and what the town is making.

static func open() -> void:
	var win: Windows = Game.hud.windows
	win.open("hearth", "The Hearth", Vector2(600, 500), "parchment")
	fill(win.win)

static func fill(w: Panel) -> void:
	var lit := Hearth.lit()
	Ui.label(w, Hearth.title() if lit else "Cold ashes. Wilf Tallow is standing beside it.", Vector2(20, 42), Color("#7f0000"), 21, 560, HORIZONTAL_ALIGNMENT_CENTER)
	var f := clampf((Hearth.warmth() - Hearth.last_at()) / maxf(1.0, Hearth.next_at() - Hearth.last_at()), 0.0, 1.0) if lit else 0.0
	var bar := Bar.new()
	bar.part = f
	bar.position = Vector2(60, 72)
	bar.size = Vector2(480, 20)
	w.add_child(bar)
	bar.tooltip_text = "%d of %d. Everything you do feeds it, and a change feeds it best." % [int(Hearth.warmth()), int(Hearth.next_at())]
	if Embers.count() > 0 or Quest.started("coals"): Ui.patch(w, "Other fires", Rect2(24, 34, 108, 30), open_far, "heather", 15)
	# ---------------- today
	Ui.label(w, "Told it today", Vector2(24, 104), Color("#7f0000"), 18)
	var day: Dictionary = Hearth.all().day if int(Hearth.all().date) == Hearth.today() else {}
	var keys: Array = day.keys()
	keys.sort_custom(func(a: String, b: String) -> bool: return int(day[a]) > int(day[b]))
	if keys.is_empty(): Ui.label(w, "Nothing yet. Go and do something.", Vector2(24, 128), Color("#5a4a30"), 16, 250)
	for i in mini(keys.size(), 6):
		var at := Vector2(24 + (i % 2) * 138, 128 + (i / 2) * 27)
		Ui.icon(w, Game.hud.skill_icon(keys[i]), at, 22)
		Ui.label(w, "%s, %d" % [DB.skill_name(keys[i]), int(day[keys[i]])], at + Vector2(27, 1), Color("#3a3020"), 16)
	if keys.size() > 6: Ui.label(w, "and %d more" % (keys.size() - 6), Vector2(24, 208), Color("#5a4a30"), 15)
	# ---------------- the favour
	Ui.label(w, "It favours", Vector2(316, 104), Color("#7f0000"), 18)
	var fav := Hearth.favoured()
	if fav.is_empty(): Ui.label(w, "Nothing at the moment. Sit down by it once a day, and it picks a few skills that you have been neglecting. You learn those faster until the next day." if lit else "Nothing. It is out.", Vector2(316, 128), Color("#5a4a30"), 16, 264)
	for i in fav.size():
		var at := Vector2(316 + (i % 2) * 138, 128 + (i / 2) * 27)
		Ui.icon(w, Game.hud.skill_icon(fav[i]), at, 22)
		Ui.label(w, DB.skill_name(fav[i]), at + Vector2(27, 1), Color("#4b6a24"), 16)
	if not fav.is_empty(): Ui.label(w, "a %s more XP, for %d more minutes" % ["third" if Hearth.has("hood") else "quarter", ceili((float(Hearth.all().until) - Game.clock) / 60.0)], Vector2(316, 184), Color("#5a4a30"), 15)
	# ---------------- what the town is making
	var made: int = Hearth.all().made.size()
	Ui.label(w, "What the town has made: %d of %d" % [made, Hearth.MAKE.size()], Vector2(24, 232), Color("#7f0000"), 18)
	if not lit: Ui.label(w, "Nothing, for eighty years.", Vector2(24, 258), Color("#5a4a30"), 16); return
	if Hearth.site() != "": _site(w); return
	if made == Hearth.MAKE.size(): Ui.label(w, "Everything they could think of. Now and then there will be something for you by the fire.", Vector2(24, 262), Color("#3a3020"), 17, 550); return
	var may := Hearth.owed() > 0
	Ui.label(w, "Choose what they make next." if may else "When the fire has grown, they will want to make one of these.", Vector2(24, 256), Color("#5a4a30"), 16)
	var l := Hearth.offers()
	for i in l.size():
		var m: Dictionary = Hearth.MAKE[l[i]]
		var c := Ui.panel(w, Rect2(20 + i * 188, 282, 182, 204), "stone")
		Ui.label(c, m.name, Vector2(12, 14), Color("#ffe060"), 16, 158, HORIZONTAL_ALIGNMENT_CENTER)
		Ui.label(c, m.good, Vector2(17, 56), Color("#e0d4b8"), 14, 150)
		var need: Array = m.needs.keys().map(func(s: String) -> String: return "%d %s" % [m.needs[s], Hearth.STUFF[s][1]])
		if may and Hearth.beside(): Ui.patch(c, "Make this", Rect2(31, 162, 120, 32), func() -> void: if Hearth.begin(l[i]): open(), "ember", 17).tooltip_text = "It takes %s" % ", ".join(need)
		else: Ui.label(c, "Come to the fire to choose" if may else ", ".join(need), Vector2(17, 160), Color("#c9b6f0"), 14, 150)

## The fires in the other towns.
static func open_far() -> void:
	var win: Windows = Game.hud.windows
	win.open("far_fires", "Other Fires", Vector2(560, 440), "parchment")
	var w: Panel = win.win
	Ui.label(w, "Lit with an ember from the Hearth, each burns on what you do in its own land.", Vector2(20, 42), Color("#5a4a30"), 16, 520, HORIZONTAL_ALIGNMENT_CENTER)
	var y := 74.0
	for t: String in Embers.TOWNS:
		var s := 3 if Embers.proud(t) else Embers.step(t)
		Ui.label(w, Embers.TOWNS[t].name, Vector2(24, y), Color("#7f0000"), 19)
		Ui.label(w, Embers.NAMES[s], Vector2(170, y + 1), Color("#4b6a24") if s > 0 else Color("#5a4a30"), 17)
		var bar := Bar.new()
		bar.part = clampf(Embers.warmth(t) / Embers.STEPS[2], 0.0, 1.0) if s > 0 else 0.0
		bar.position = Vector2(350, y + 3)
		bar.size = Vector2(186, 16)
		w.add_child(bar)
		var next: String = ["Nobody has carried an ember there yet.", "Next: lanterns, soup once a day, and company in the evenings.", "Next: %s, and a road through the smoke." % String(Embers.TOWNS[t].thing[2]).to_lower(), "%s. A little more XP in this land, and you can follow the smoke." % Embers.TOWNS[t].thing[2]][s]
		Ui.label(w, next, Vector2(24, y + 26), Color("#3a3020"), 15, 512)
		y += 66.0
	Ui.patch(w, "The Hearth", Rect2(216, 398, 128, 32), open, "ember", 17)

static func _site(w: Panel) -> void:
	var m: Dictionary = Hearth.MAKE[Hearth.site()]
	Ui.label(w, "They are making %s now." % m.name, Vector2(24, 258), Color("#3a3020"), 18)
	Ui.label(w, m.good, Vector2(24, 284), Color("#5a4a30"), 16, 550)
	var y := 330.0
	for s: String in m.needs:
		Ui.label(w, "%d of %d %s" % [int(Hearth.all().got.get(s, 0)), int(m.needs[s]), Hearth.STUFF[s][1]], Vector2(24, y), Color("#4b6a24") if Hearth.short(s) == 0 else Color("#3a3020"), 17)
		y += 25.0
	Ui.label(w, "Any kind will do. They take the cheapest that you have on you.", Vector2(24, 412), Color("#5a4a30"), 15, 550)
	if not Hearth.beside(): Ui.label(w, "Come to the fire to help.", Vector2(24, 448), Color("#7f0000"), 17); return
	Ui.patch(w, "Give what I have", Rect2(24, 444, 180, 38), func() -> void:
		if Hearth.give() == 0: Game.say("You have nothing on you that it wants.")
		open(), "ember", 18)
	Ui.patch(w, "Send for the rest: %s coins" % Ui.commas(Hearth.price()), Rect2(216, 444, 300, 38), func() -> void:
		if not Hearth.pay(): Game.say("You cannot afford that. Coins in the bank count too.")
		open(), "heather", 18)

## The swap shelf: pick something to leave, and see what is there.
static func swap() -> void:
	var l: Array = []
	for i in Game.inv:
		if i == null or i.id in l or i.id == "coins": continue
		if DB.items[i.id].get("untradeable", false) or DB.worth(i.id) < 5: continue
		l.append(i.id)
	if l.is_empty(): Game.say("You have nothing on you that anybody would want. Somebody has left a note about that."); return
	l = l.slice(0, 12)
	Game.hud.choose("Leave one, take one. What will you leave?", l.map(func(i: String) -> String: return DB.item_name(i)) + ["Nothing today"], func(k: int) -> void:
		if k >= l.size() or not Game.has(l[k]) or Hearth.used("swap"): return
		var had := DB.worth(l[k])
		var best := finds(had).filter(func(i: String) -> bool: return i != l[k])
		if best.is_empty(): best = ["bread"]
		Game.remove_item(l[k])
		Hearth.use("swap")
		var got: String = best.pick_random()
		Game.give(got)
		Game.player.model.play("use", 1.0)
		Sfx.play("pickup")
		Game.say("You leave %s, and take %s. It feels like the right way round." % [_the(l[k]), _the(got)], Color("#7f0000")))

static func _the(i: String) -> String: return "the " + DB.item_name(i).left(1).to_lower() + DB.item_name(i).substr(1)
## Things worth between as much and twice as much.
static func finds(worth: int) -> Array:
	var out: Array = []
	for w: float in [2.0, 3.0, 6.0]:
		for i: String in DB.items:
			var d: Dictionary = DB.items[i]
			if d.get("untradeable", false) or d.get("noted", false) or i == "coins": continue
			var v := DB.worth(i)
			if v >= worth and v <= worth * w and v <= maxi(200, worth * 2 + 200): out.append(i)
		if out.size() >= 5: break
	return out if not out.is_empty() else ["bread"]

class Bar extends Control:
	var part := 0.0
	func _draw() -> void:
		var h := size.y / 2.0
		draw_line(Vector2(h, h), Vector2(size.x - h, h), Color("#2f2138"), size.y, true)
		for e: float in [h, size.x - h]: draw_circle(Vector2(e, h), h, Color("#2f2138"), true, -1, true)
		var to := h + (size.x - size.y) * part
		if part > 0.0:
			draw_line(Vector2(h, h), Vector2(to, h), Color("#b9522f"), size.y - 7.0, true)
			draw_line(Vector2(h, h - 2), Vector2(to, h - 2), Color("#f6bd55"), 4.0, true)
			for e: float in [h, to]: draw_circle(Vector2(e, h), h - 3.5, Color("#b9522f"), true, -1, true)
			draw_circle(Vector2(to, h), 5.0, Color("#ffe39a"), true, -1, true)
