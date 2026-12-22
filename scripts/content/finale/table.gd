extends RefCounted
## The Long Table: seven guests, one after the other, with what you brought. Between courses, a meal, or something that makes it worse and worth more.
const Rent := preload("arrears.gd")
const Settle := preload("settle.gd")

const TWISTS := [["Sharper knives.", "The next guest hits a quarter harder.", "max"], ["Faster service.", "The next guest's marks land a moment sooner.", "quick"], ["A larger helping.", "The next guest has a third more Hitpoints.", "hp"]]
const LOOT := [["coins", 3000, 8000, 24], ["bond_rune", 8, 26, 16], ["sunsteel_bar", 1, 2, 12], ["iron_ledger", 1, 1, 9], ["uncut_starstone", 1, 2, 10], ["prayer_potion_3", 2, 4, 14], ["black_cutting", 3, 7, 10], ["elder_plank", 6, 14, 12], ["drake_bones", 3, 7, 14], ["bellmetal_bar", 2, 5, 10], ["frostbloom_seed", 2, 5, 8]]

## The dinner going on now: i (course), stars, ate, n (guest), twist, wait.
static var _d: Dictionary = {}
static func dining() -> bool: return not _d.is_empty()
static func room(x: int, z: int) -> Vector2i: return Settle.zone("The Long Table").position + Vector2i(x, z)
static func started() -> void: _d.clear()

static func door(o: WorldObject) -> void:
	if not Quest.done("settle"): Game.say("Behind the door, seven people are not talking to each other. It is not your turn to eat."); return
	Sfx.play("door")
	Actions.travel(o, "")

static func ring() -> void:
	if dining(): Game.say("They know."); return
	Game.hud.choose("Seven courses, one after the other. No bank, no going back for more. If you fall, you only lose the dinner.", ["Ring for dinner.", "Not yet."], func(i: int) -> void: if i == 0: begin())

static func begin() -> void:
	_d = {"i": 0, "stars": 0, "ate": false, "n": null, "twist": "", "wait": Game.ticks + 4, "ask": false, "since": Game.ticks}
	Sfx.play("bell")
	Game.say("You sit down at the Long Table. A lid is lifted, somewhere.", Color("#7f0000"))

static func end(why := "") -> void:
	Hazard.clear()
	if not _d.is_empty() and is_instance_valid(_d.n): Game.world.remove_npc(_d.n)
	_d.clear()
	if why != "": Game.say(why)

static func tick() -> void:
	if not dining(): return
	var p: Player = Game.player
	if p.dying: return
	if not Settle.zone("The Long Table").has_point(p.tile): end("You leave the table. Seven people put down their forks and look at the door."); return
	if Game.hud.windows.win_name == "bank": Game.hud.close_windows(); Game.say("Not at the table.")
	if is_instance_valid(_d.n):
		if not _d.n.dead and _d.n.target == null: _d.n.target = p
		return
	# Walking off closes the question, and that counts as an answer.
	if _d.ask and int(_d.get("asked", 0)) > 0 and Game.ticks > int(_d.asked) + 1 and not Game.hud.chat_over.visible: chosen(2, [])
	if _d.ask or Game.ticks < int(_d.wait): return
	_serve()

static func _serve() -> void:
	var id := "guest_%d" % (int(_d.i) + 1)
	var n := Game.world._add_npc(id, room(13, 11), 12)
	n.temp = true
	n.def = n.def.duplicate()
	match _d.twist:
		"max": n.def["max"] = ceili(int(n.def.max) * 1.25)
		"hp": n.max_hp = int(n.max_hp * 1.34); n.hp = n.max_hp
	_d.n = n
	_d["mark"] = Game.ticks + 9
	_d["quiet"] = 0
	_d["again"] = false
	_d["was"] = n.hp
	Game.world._wake()
	n.target = Game.player
	n.attack_cd = 4
	Game.say("Course %d of 7: %s." % [int(_d.i) + 1, n.def.name], Color("#7f0000"))

static func noted(kind: String) -> void: if kind == "eat" and dining(): _d.ate = true

static func killed(n: Npc) -> bool:
	if not dining() or n != _d.n: return false
	Hazard.clear()
	_d.i = int(_d.i) + 1
	_d.n = null
	_d.twist = ""
	if int(_d.i) >= 7: _finish(); return true
	_d.ask = true
	# Asked a moment later, so that the fight is over first.
	Game.world.later(3, _between)
	return true

static func _between() -> void:
	if not dining(): return
	var w: Array = TWISTS.pick_random()
	_d["asked"] = Game.ticks
	Game.hud.choose("%d down, %d to go. What will you have?" % [int(_d.i), 7 - int(_d.i)], ["The meal. (Half your Hitpoints and a third of your Prayer)", "%s %s (One more star)" % [w[0], w[1]], "Nothing, thank you."], func(i: int) -> void: chosen(i, w))

static func chosen(i: int, w: Array) -> void:
	if not dining(): return
	match i:
		0:
			Game.heal(Game.max_hp() / 2)
			Game.restore_prayer(Game.lvl("prayer") / 3.0)
			_d.ate = true
			Sfx.play("eat")
			Game.say("It is very good. Nobody will tell you what it is.")
		1:
			_d.stars = int(_d.stars) + 1
			_d.twist = w[2]
			Game.say("A small gold star is put by your plate. That makes %d." % int(_d.stars))
	_d.ask = false
	_d["asked"] = 0
	_d.wait = Game.ticks + 5

static func _finish() -> void:
	var stars: int = _d.stars
	var hungry: bool = not _d.ate
	var secs := int((Game.ticks - int(_d.since)) * DB.TICK)
	_d.clear()
	var wins := int(Game.flags.get("table_wins", 0)) + 1
	Game.flags["table_wins"] = wins
	Game.note("kill", "long_table")
	if hungry: Game.note("kill", "long_table_hungry")
	Game.give("forfeit_crate", 2 + stars)
	Game.say("Dinner is over, in %d:%02d. You are given %d crates, one for each star and two for manners." % [secs / 60, secs % 60, 2 + stars], Color("#7f0000"))
	# His own things turn up here too, more often the harder you made it.
	for r: Array in [["final_notice", 90], ["last_word", 90], ["quill", 90], ["ring_fortune", 40]]:
		if randf() * float(r[1]) < 0.5 + 0.25 * stars:
			Game.give(r[0])
			Game.say("Under your napkin, something rare: %s." % DB.item_name(r[0]).to_lower().trim_prefix("the "), Color("#7f0000"))
			Game.note("rare", r[0])
			Sfx.jingle("rare_drop")
	if wins == 1:
		Game.give("place_card")
		Game.world.refresh_conditions()
		Game.say("Somebody has brought another chair. It has your name on it.", Color("#7f0000"))
	Sfx.jingle("treasure")

static func rescued() -> bool:
	if not dining(): return false
	end()
	Rent.wake(Settle.zone("The Counting House").position + Vector2i(22, 45))
	Game.say("You wake up in the waiting room, with a napkin tucked into your collar. Nothing has been taken. That would be rude.", Color("#7f0000"))
	return true

static func open_crate(slot: int) -> void:
	Game.remove_at(slot)
	var total := 0
	for l: Array in LOOT: total += int(l[3])
	var got: Array = []
	for k in 2:
		var r := randi_range(1, total)
		for l: Array in LOOT:
			r -= int(l[3])
			if r > 0: continue
			var n := randi_range(l[1], l[2])
			Game.give(l[0], n)
			got.append("%s%s" % ["%s x " % Ui.commas(n) if n > 1 else "", DB.item_name(l[0]).to_lower()])
			break
	Game.note("open", "forfeit_crate")
	Sfx.play("coins")
	Game.say("Inside: %s." % " and ".join(got))

# ---------------------------------------------------------------- the guests' manners
static func _ring(c: Vector2i, lo: float, hi: float) -> Array:
	var out: Array = []
	for z in range(-9, 10): for x in range(-9, 10): if Vector2(x, z).length() >= lo and Vector2(x, z).length() < hi and not Game.world.is_blocked(c + Vector2i(x, z)): out.append(c + Vector2i(x, z))
	return out

static func brain(n: Npc) -> bool:
	if not dining() or n != _d.n: return false
	var p: Player = Game.player
	var c := n.tile + Vector2i(1, 1)
	var fast := 1 if _d.twist == "quick" else 0
	# Peace and quiet: anybody who hits him while he is asking for it is sorry.
	if n.id == "guest_2" and Game.ticks < int(_d.quiet):
		if n.hp < int(_d.was) and Game.ticks > int(_d.quiet) - 6 + 2: p.hurt(randi_range(16, 26)); n.say("I SAID SHH.", 2.0); _d.quiet = 0
		_d.was = n.hp
		return true
	_d.was = n.hp
	if n.id == "guest_6" and not _d.again and n.hp < n.max_hp * 0.25:
		_d.again = true
		var up := int(n.max_hp * 0.4)
		n.hp += up
		n.say("I PAID.", 3.0)
		Game.say("He remembers that he cannot die, and gets %d of his Hitpoints back. It only works once." % up, Color("#7f0000"))
		return true
	if Game.ticks < int(_d.mark): return false
	n.attack_cd = maxi(n.attack_cd, 3)
	match n.id:
		"guest_1":
			_d.mark = Game.ticks + 13
			n.say("MORE.")
			var t: Array = []
			for i in range(-9, 10):
				for w in 2:
					for q: Vector2i in [p.tile + Vector2i(i, w), p.tile + Vector2i(w, i)]: if not q in t and not Game.world.is_blocked(q): t.append(q)
			Hazard.strike(t, 3 - fast, 14, 22, "#d8b030")
		"guest_2":
			_d.mark = Game.ticks + 18
			_d.quiet = Game.ticks + 6 + fast
			n.say("Shh.", 3.0)
			Game.say("Shh. Do not touch him until he looks up again.", Color("#7f0000"))
			if p.target == n: p.stop()
		"guest_3":
			_d.mark = Game.ticks + 16
			n.say("LISTEN.")
			Sfx.play("bell")
			for k in 3: Game.world.later(k * 2, func() -> void: if is_instance_valid(n) and not n.dead: Hazard.strike(_ring(c, 1.6 + k * 2.0, 3.6 + k * 2.0), 2, 12, 20, "#e8b850"))
		"guest_4":
			_d.mark = Game.ticks + 14
			n.say("STILL GOING.")
			var spots := _ring(p.tile, 0.0, 1.6)
			Hazard.strike(spots, 3 - fast, 12, 20, "#ff6a20", func(_h: bool) -> void: if dining(): Hazard.pool(spots, 9, 3, 6, "#ff8a30", 2))
		"guest_5":
			_d.mark = Game.ticks + 15
			n.say("I SEE YOU.")
			var look := Vector2(p.tile - c).normalized()
			Hazard.strike(_ring(c, 0.0, 9.0).filter(func(q: Vector2i) -> bool: return Vector2(q - c).normalized().dot(look) > 0.35), 5 - fast, 26, 38, "#80e0e0")
		"guest_6":
			_d.mark = Game.ticks + 14
			n.say("Kneel.")
			Hazard.strike(_ring(c, 2.2, 5.0), 3 - fast, 16, 26, "#a060d0")
		"guest_7":
			_d.mark = Game.ticks + 12
			n.say(Settle.CLAUSE.pick_random())
			var o := room(5, 9)
			var tiles: Array = []
			var mine := Vector2i((p.tile.x - o.x) / 6, (p.tile.y - o.y) / 4)
			for j in 3: for i in 3:
				if Vector2i(i, j) == mine or randf() < 0.35:
					for z in 4: for x in 6: tiles.append(o + Vector2i(i * 6 + x, j * 4 + z))
			Hazard.strike(tiles, 4 - fast, 15, 24, "#c03a2a")
	return true
