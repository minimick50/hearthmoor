extends RefCounted
## Settling Up: the halls of the Counting House, and the man in the office.
const Map := preload("map.gd")
const Rent := preload("arrears.gd")

const SUMS := ["7 x 8 = 56", "15 x 15 = 225", "9 x 14 = 126", "11 x 19 = 209", "24 x 6 = 144", "8 x 23 = 184", "12 x 13 = 166", "6 x 17 = 102", "21 x 9 = 189", "13 x 14 = 182", "18 x 7 = 126", "16 x 12 = 192"]
const WRONG := 6
const PAID := ["OSMUND. He wanted never to die. The two halves burn blue, and somewhere a long way north, somebody puts down a spoon.",
	"YSOLDE. She wanted never to be forgotten. It rings, once, as it catches.",
	"BRENNA. She wanted a fire that never goes out. This one goes out at once, as if it were glad to.",
	"HROALD. He wanted some peace and quiet. It burns without a sound.",
	"ORIEL. She wanted to see everything. The smoke goes straight up, and does not look round.",
	"ORRIN PELL, REEVE. One good harvest. It smells of bread."]
const CLAUSE := ["The borrower shall not stand there.", "See overleaf.", "Time is of the motestone.", "The borrower waives his feet.", "Including, but not limited to, you.", "Without prejudice.", "The floor is security for the loan.", "As initialled below. Well below.", "The party of the first part. Duck.", "Terms may go down as well as up.", "Subject to status. Yours is falling.", "Hereinafter called The Late."]

static func _flag(k: String) -> int: return int(Game.flags.get(k, 0))
static func zone(name: String) -> Rect2i:
	for z in Game.world.map.zones: if z.name == name: return z.rect
	return Rect2i()
static func office(x: int, z: int) -> Vector2i: return zone("The Tallyman's Office").position + Vector2i(x, z)

# ---------------------------------------------------------------- the door, the number and the desk
static func enter(o: WorldObject) -> void:
	if not Quest.done("demand"):
		Game.say("It is locked. A card says: CLOSED FOR STOCKTAKING. The stock appears to be Hearthmoor." if Quest.done("straw") else "It is locked. A card says: BY APPOINTMENT.")
		return
	if Quest.started("settle"): Actions.travel(o, ""); Sfx.play("door"); return
	var t := Talk.new()
	t.who = null
	Game.hud.begin_talk(t)
	await t.note("The door is not locked. It has never been locked, for people who owe something.")
	await t.note("Through the letter box you can hear a pen, and a clock, and nobody breathing.")
	var yes := await Quest.offer(t, "settle", "I've come about page seven.", "I'll come back with more food.")
	Game.hud.end_talk(t)
	if yes: Actions.travel(o, ""); Sfx.play("door")

static func number() -> void:
	if Quest.stage("settle") > 1: Game.say("There is no queue any more. The machine sounds relieved."); return
	if _flag("number") > 0: Game.say("You are number 40."); return
	Game.flags["number"] = 1
	Sfx.play("click")
	Game.say("The machine gives you a ticket. You are number 40. The card on the desk says NOW SERVING: 39.")

static func thirty_nine() -> void:
	if Quest.stage("settle") > 1 or _flag("number") > 1: Game.say("He has been seen. He looks more comfortable, somehow. It may be the jaw."); return
	if _flag("number") == 0: Game.say("He is holding a ticket. It says 39. He has been very good about it."); return
	Game.hud.choose("He is holding number 39. The card on the desk has said 39 for some time.", ["Take his ticket to the desk for him.", "Sit down and wait your turn."], func(i: int) -> void:
		if i == 1: Game.say("You wait. Nothing happens for a while, and then it carries on not happening."); return
		Game.flags["number"] = 2
		Game.say("You take the ticket out of his fingers, as gently as you can. He lets go at once."))

static func quill(t: Talk) -> void:
	if not Quest.started("settle"): await t.npc("I am so sorry. We are not open. We are never exactly open."); return
	if not Game.owns("page_seven") and Quest.stage("settle") < 4:
		Game.give("page_seven")
		await t.item("page_seven", "\"You seem to have dropped this,\" says Mr. Quill. \"I do hope that nobody reads it.\"")
	if Quest.stage("settle") == 1:
		if _flag("number") < 2:
			await t.npc("Number thirty-nine, please.")
			await t.me("I'm forty.")
			await t.npc("Then it will be you next. After thirty-nine. He does not seem to be in any hurry.")
			return
		await t.me("Thirty-nine asked me to give you this.")
		await t.npc("At last. He came about a hat. I shall put \"resolved\".")
		if not Game.owns("tally_bundle"):
			await t.npc("Forty. Thank you. And your halves? You are here to settle, and one settles with sticks. Six of them, I believe.")
			await t.npc("People do leave them in drawers. The man who used to empty our drawers drives a coach now. A Mr. Dole.")
			return
		await t.npc("Forty. Thank you. And you have all six halves. How very organised. Please go through.")
		Quest.to("settle", 2)
		Game.world.refresh_conditions()
		Sfx.play("door")
		await t.npc("There will be sums, further in. Nobody ever checks them. I only mention it.")
		return
	if Quest.stage("settle") < 4: await t.npc("Do go on. I should not say this, but it is going very well. It has never gone at all, before."); return
	await t.npc("He never looks at my sums. In three hundred years he has never once looked at my sums.")
	await t.me("You did it on purpose.")
	await t.npc("I made one mistake, very neatly, and I waited. It is the bravest thing that I have ever done. I was sitting down at the time.")

# ---------------------------------------------------------------- the halves
static func has_kept_stick() -> bool: return _flag("quill_stick") == 2 and Quest.done("notches")

## Crispin has the halves that nobody came back for.
static func bundle(t: Talk) -> void:
	await t.me("I need the other halves. Osmund's, Ysolde's, all of them.")
	await t.npc("When somebody's finished with, their half goes in a drawer. I emptied that drawer, the day I left. I don't know why. It rattled.")
	if has_kept_stick(): await t.npc("You've got one already? You kept it? With Quill standing there with his hand out? I'd have bought you a drink for that.")
	elif _flag("quill_stick") == 1: await t.npc("The Osmund one came back as a copy. Lovely work. He filed it under \"nearly\". So I've still got the real one.")
	else: await t.npc("You gave Quill the Osmund one, didn't you? Everybody does. He hands it to me, I put it in the drawer, and here it is.")
	for i in MatchPanel.NAMES: if DB.items.has("tally_" + i) and Game.has("tally_" + i): Game.remove_item("tally_" + i)
	if has_kept_stick() and Game.has("notched_stick"): Game.remove_item("notched_stick")
	if not Game.owns("tally_bundle"): Game.give("tally_bundle")
	await t.item("tally_bundle", "He ties all six together with red string, and gives them to you as if they might go off.")
	await t.npc("Match them by the break first, and then by the grain. Two of them break the same. They do that on purpose.")

static func match_halves() -> void:
	if Quest.stage("settle") > 2: Game.say("There is nothing on it but six clean rectangles in the dust."); return
	if not Game.has("tally_bundle"): Game.say("You have left your halves in the bank." if Game.owns("tally_bundle") else "You need the other six halves. Crispin Dole might have them."); return
	var p := MatchPanel.new()
	Game.hud.root.add_child(p)
	p.position = ((p.get_viewport_rect().size - Vector2(Hud.RIGHT + 420, 316 + 150)) / 2.0).max(Vector2(4, 4))
	p.start(func() -> void:
		Game.remove_item("tally_bundle")
		Quest.to("settle", 3)
		Game.world.refresh_conditions()
		Sfx.play("door")
		Game.say("The table is empty. Behind you, a door that said NOT WHILE ANYTHING IS OWING has opened by itself.", Color("#7f0000")),
		func(i: int) -> void: Game.say(PAID[i], Color("#5a3a1a")))

# ---------------------------------------------------------------- the sums
static func read_page() -> void:
	Game.say("Page seven. " + ". ".join(SUMS.slice(0, 6)) + ".", Color("#5a3a1a"))
	Game.say(". ".join(SUMS.slice(6)) + ".", Color("#5a3a1a"))

static func audit() -> void:
	if Quest.stage("settle") > 3: Game.say("Somebody has written \"checked\" on the desk, very small, and underlined it twice."); return
	if not Game.has("page_seven"): Game.say("You have left page seven in the bank." if Game.owns("page_seven") else "You need page seven. Mr. Quill may have found it again."); return
	if Game.world.npcs.any(func(n: Npc) -> bool: return n.id == "c_auditor" and not n.dead): Game.say("Not while one of them is looking at you like that."); return
	Game.hud.pick("Twelve lines. Which one is wrong?", SUMS, _checked)

static func _checked(i: int) -> void:
	if i != WRONG:
		Game.say("%s. You go over it again. It is right. Somebody heavy has stood up behind you." % SUMS[i], Color("#7f0000"))
		var t := Rent.near(Game.player.tile, 3, 7)
		if t == Vector2i.ZERO: return
		var n := Game.world._add_npc("c_auditor", t, 20)
		n.temp = true
		Game.world._wake()
		n.target = Game.player
		n.say("QUERY.")
		return
	Quest.to("settle", 4)
	Game.world.refresh_conditions()
	Sfx.play("bell", 0.4)
	Game.say("12 times 13 is 156. The page says 166. All over the hall, very quietly, pens stop.", Color("#7f0000"))

static func knock(o: WorldObject) -> void:
	if Quest.stage("settle") < 4: Game.say("There is a light under the door. \"Not until you have read it,\" says a voice. \"People never read it.\""); return
	Sfx.play("door")
	Actions.travel(o, "")

# ---------------------------------------------------------------- him
## The fight: n, phase, interest, when each thing comes next, and whether a mark has touched the player.
static var _b: Dictionary = {}
static func fighting() -> bool: return not _b.is_empty() and is_instance_valid(_b.n) and not _b.n.dead
## When he last fell over, so that he does not sit down before he has got up.
static var _fell := -99
static func seated() -> bool: return Quest.stage("settle") in [4, 5] and not fighting() and Game.ticks > _fell + 9

static func started() -> void:
	_b.clear()
	_office_music("counting")

static func _office_music(id: String) -> void:
	for z in Game.world.map.zones: if z.name == "The Tallyman's Office": z["track"] = id

static func meet(t: Talk) -> void:
	if Quest.at("settle", 5): await _owed(t); return
	await t.npc("Do sit down. No? As you like. I have been looking forward to this. I look forward to everything. It is most of the job.")
	await t.npc("Now. What would you like most?")
	match await t.ask(["To be the best at everything.", "For nobody I know to be in trouble.", "A very large amount of money.", "One hour with nothing to do."]):
		0: await t.npc("You would have it by supper. And then what would you do tomorrow?")
		1: await t.npc("Ah. That is the expensive one. It is always the nice ones who ask for it.")
		2: await t.npc("How refreshing. I have a form for that. I have several thousand.")
		3: await t.npc("Mr. Quill asked for an hour, once. He is still using it.")
	await t.npc("I do mean it, you know. It can all be arranged. Sign here.")
	await t.me("No.")
	if _flag("quill_signed") == 1: await t.npc("But you have signed. In Tallowgate, in a visitors' book. Just the name. What a lot of room there was after it. I have used some.")
	elif Quest.done("notches"): await t.npc("I have a chicken here, on file, with your name under it. I have tried to enforce it. It keeps running about.")
	await t.me("You're ten over on page seven.")
	await t.npc("...")
	await t.npc("(quietly) Mr. Quill.")
	await t.other("quill_desk", "Yes, sir. Three hundred years ago, sir. I did wonder when you would look.")
	await t.npc("I have never once raised my voice.")
	await t.note("He stands up. It takes longer than it should. There is more of him than there was of the chair.")
	t.leave()
	fight()

static func fight() -> void:
	if fighting(): return
	var n := Game.world._add_npc("tallyman", office(11, 3), 0)
	n.temp = true
	# His own copy of the row, because his interest changes it.
	n.def = n.def.duplicate()
	var signed := _flag("quill_signed") == 1
	_b = {"n": n, "phase": 1, "interest": 0, "head": 3 if signed else 0, "mark": Game.ticks + 9, "until": 0, "extra": 0 if signed else 20, "since": Game.ticks, "touched": false, "swing": 0, "kind": "magic", "cool": [0, 0], "last": ""}
	_office_music("notice")
	Game.world._wake()
	n.target = Game.player
	n.attack_cd = 5
	n.say("Terms.", 3.0)
	Game.say("He reads the clauses out before they apply. He has always been very clear about that. Get off the squares that he names.", Color("#7f0000"))

static func dismiss() -> void:
	Hazard.clear()
	if not _b.is_empty() and is_instance_valid(_b.n): Game.world.remove_npc(_b.n)
	_b.clear()
	_office_music("counting")

static func tick() -> void:
	if _b.is_empty(): return
	if not is_instance_valid(_b.n): _b.clear(); _office_music("counting"); return
	if _b.n.dead: return
	if not zone("The Tallyman's Office").has_point(Game.player.tile):
		dismiss()
		Game.say("Behind you, a chair is pulled back in. \"Take your time,\" says somebody. \"I always do.\"")
	elif _b.n.target == null and not Game.player.dying: _b.n.target = Game.player

static func _touch(hit: bool) -> void: if hit and not _b.is_empty(): _b.touched = true

## One of the twelve parts of the floor, numbered from the window like a page. The first four go right up to the wall behind his desk.
const ROWS := [[3, 11], [11, 15], [15, 19]]
static func _part(k: int) -> Array:
	var out: Array = []
	var row: Array = ROWS[k / 4]
	for z in range(row[0], row[1]): for x in 5:
		var t := office(2 + (k % 4) * 5 + x, z)
		if not Game.world.is_blocked(t): out.append(t)
	return out

static func part_of(t: Vector2i) -> int:
	var q := t - office(0, 0)
	return clampi((q.x - 2) / 5, 0, 3) + (0 if q.y < 11 else (4 if q.y < 15 else 8))

## Every second pair of columns: the debit side, or the credit side.
static func _side(credit: bool) -> Array:
	var out: Array = []
	for x in 20: if (x / 2) % 2 == (1 if credit else 0): for z in range(3, 19): if not Game.world.is_blocked(office(2 + x, z)): out.append(office(2 + x, z))
	return out

static func _square(c: Vector2i, r: int) -> Array:
	var out: Array = []
	for z in range(-r, r + 1): for x in range(-r, r + 1): if not Game.world.is_blocked(c + Vector2i(x, z)): out.append(c + Vector2i(x, z))
	return out

static func brain(n: Npc) -> bool:
	if _b.is_empty() or _b.n != n: return false
	var p: Player = Game.player
	n.face_target = p
	var share := float(n.hp) / n.max_hp
	if _b.phase == 1 and share <= 0.65:
		_b.phase = 2
		_b.interest = _b.head
		_b.mark = Game.ticks + 8
		n.attack_cd = 4
		n.say("Interest.", 3.0)
		Game.say("Every time he hurts you now, he can hurt you a little more. The grates on either side burn what is owed.", Color("#7f0000"))
		Sfx.play("bell", 0.6)
		return true
	if _b.phase == 2 and share <= 0.30:
		_b.phase = 3
		_b.until = Game.ticks + 135 + int(_b.extra)
		_b.mark = Game.ticks + 8
		_b.swing = 0
		n.attack_cd = 4
		n.say("Final notice.", 3.0)
		Game.say("He takes out a watch and puts it on the desk. When it stops, so do you. He changes hands after every third blow, and says so.", Color("#7f0000"))
		Sfx.play("bell", 0.8)
		return true
	if _b.phase == 3:
		var left: int = int(_b.until) - Game.ticks
		if left in [100, 75, 50, 25, 10]: n.say("%d seconds." % int(left * DB.TICK), 2.0); Sfx.play("bell", 0.4)
		if left <= 0:
			n.say("Time.", 4.0)
			Game.say("The watch stops. He is very polite about it.", Color("#7f0000"))
			_b.until = Game.ticks + 30
			p.hurt(maxi(1, Game.hp), n)
			return true
	if Game.ticks >= int(_b.mark): _read(n); return true
	if n.attack_cd > 0: return true
	n.attack_cd = 4 if _b.phase == 3 else 5
	var kind: String = "magic"
	if _b.phase == 2: kind = "melee" if randf() < 0.4 else "magic"
	elif _b.phase == 3:
		if int(_b.swing) % 3 == 0: _b.kind = "melee" if _b.kind == "magic" else "magic"
		kind = _b.kind
		_b.swing = int(_b.swing) + 1
	_blow(n, p, kind)
	if _b.phase == 3 and int(_b.swing) % 3 == 0: n.say("Ink." if kind == "melee" else "Paper.", 1.6)
	return true

## Ink counts as magic. Paper cuts count as blades, and they reach right across the room.
static func _blow(n: Npc, p: Player, kind: String) -> void:
	n.play("cast" if kind == "magic" else "slash", 0.6)
	var roll := (int(n.def.atk) + 9) * (64 + int(n.def.acc))
	var dmg := randi_range(1, int(n.def.max) + int(_b.interest)) if randf() < Combat.hit_chance(roll, Combat.defence_roll(kind)) else 0
	for a: String in Game.active_prayers: if DB.prayer(a).get("ward", "") == kind: dmg = dmg / 5
	p.under_attack_by = n
	n.last_hit_tick = Game.ticks
	var delay := 1 + n.dist(p.tile) / 7
	Game.world.projectile(n, p, Color("#3a3a5c") if kind == "magic" else Color("#f0ead8"), delay, kind == "magic")
	Game.world.later(delay, func() -> void:
		if p.dying or _b.is_empty(): return
		p.hurt(dmg, n)
		if dmg > 0 and _b.phase == 2: _b.interest = mini(18, int(_b.interest) + 1))

## The marks: three clauses, then two sides of an account, then the small square that you are standing in.
static func _read(n: Npc) -> void:
	var p: Player = Game.player
	n.attack_cd = maxi(n.attack_cd, 3)
	match int(_b.phase):
		1:
			_b.mark = Game.ticks + 14
			var here := part_of(p.tile)
			var l := [here]
			while l.size() < 4:
				var k := randi() % 12
				if not k in l: l.append(k)
			n.say("Clause %s. %s" % [["one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve"][here], CLAUSE[here]], 3.2)
			var tiles: Array = []
			for k: int in l: tiles.append_array(_part(k))
			Hazard.strike(tiles, 4, 16, 26, "#c03a2a", _touch)
		2:
			_b.mark = Game.ticks + 15
			n.say("Debit. Credit.", 3.0)
			Hazard.strike(_side(false), 3, 14, 23, "#c03a2a", _touch)
			Game.world.later(3, func() -> void: if fighting(): Hazard.strike(_side(true), 3, 14, 23, "#3a5ac0", _touch))
		3:
			_b.mark = Game.ticks + 13
			n.say(["Sign here.", "And here.", "And here.", "Initial there."].pick_random(), 2.0)
			var c := p.tile
			Hazard.strike(_square(c, 1), 3, 16, 26, "#c03a2a", _touch)
			Game.world.later(3, func() -> void: if fighting(): Hazard.strike(_square(p.tile, 1), 3, 16, 26, "#c03a2a", _touch))

static func burn(o: WorldObject) -> void:
	if not fighting(): Game.say("It burns very evenly. Everything that goes in here has been agreed."); return
	var k := 0 if o.tile.x < office(10, 0).x else 1
	if Game.ticks < int(_b.cool[k]): Game.say("This one has burned low. Try the other side of the room."); return
	if int(_b.interest) <= 0: Game.say("Nothing is owing yet. Give him time."); return
	_b.cool[k] = Game.ticks + 45
	Game.say("You sweep %d lots of interest into the fire. He watches it go. It hurts him, a little, somewhere near the wallet." % int(_b.interest), Color("#7f0000"))
	_b.interest = 0
	Game.player.model.play("bend", 0.7)
	Sfx.play("fire")
	var n: Npc = _b.n
	var d := mini(12, n.hp - 1)
	n.hp -= d
	Game.world.hitsplat(n, d)

static func killed(n: Npc) -> bool:
	if _b.is_empty() or n != _b.n: return false
	var secs := int((Game.ticks - int(_b.since)) * DB.TICK)
	var clean: bool = not _b.touched
	_fell = Game.ticks
	Hazard.clear()
	_b.clear()
	_office_music("counting")
	var best := _flag("tally_best")
	if best == 0 or secs < best: Game.flags["tally_best"] = secs
	Game.say("Settled in %d:%02d.%s Times beaten: %d." % [secs / 60, secs % 60, " Your best so far." if best == 0 or secs < best else " Your best is %d:%02d." % [best / 60, best % 60], int(Game.kills.get("tallyman", 1))], Color("#7f0000"))
	if clean: Game.note("kill", "tallyman_clean"); Game.say("Not one mark touched you. He would like to know how that was not in the contract.", Color("#7f0000"))
	if Quest.at("settle", 4):
		Quest.to("settle", 5)
		Game.world.later(9, func() -> void: Game.say("He gets up, puts his hat straight and sits down again. He looks at you as if you were a sum that had come out."))
	return true

static func rescued() -> bool:
	if _b.is_empty() or not Quest.at("settle", 4): return false
	dismiss()
	Rent.wake(zone("The Counting House").position + Vector2i(14, 7))
	Game.say("You wake up outside his door. Somebody has put a cushion under your head and a bill for the cushion in your hand.", Color("#7f0000"))
	return true

# ---------------------------------------------------------------- what he owes
static func _owed(t: Talk) -> void:
	await t.npc("Well. That has never happened. I shall have to look up what comes next.")
	await t.npc("Ten, overcharged. For three hundred years. At my rates. I worked it out while I was on the carpet. It comes to everything.")
	await t.npc("I am a man of my word. By my own books, I am in your debt. What would you like most?")
	var end := await t.ask(["I'd like you to leave. For good.", "I'd like to let you off.", "I'd like the book."])
	var sure: String = ["He leaves, and the Forfeit belongs to nobody. Grass will grow here.", "He is forgiven. He will need something to do with his afternoons.", "The book is yours, and so is the cape. Everyone will be slightly more polite to you."][end]
	await t.note(sure)
	if await t.ask(["Yes.", "Let me think about it."]) != 0: return
	Game.flags["tally_end"] = end + 1
	if end == 2: Game.give("tally_cape")
	Quest.finish("settle")
	Rent.weather()
	Game.world.refresh_conditions()
	match end:
		0:
			await t.npc("Leave. I see. I have never been anywhere. I have only ever sent people.")
			await t.npc("There is no forwarding address. I would know. I should be the one asking for it.")
			await t.note("He puts on his hat and goes out by the front door. A minute later, outside, something very small and green comes up through the ash.")
		1:
			await t.npc("Off.")
			await t.npc("Nobody has ever let me off. I do not believe that there is a form.")
			await t.npc("What does one do? In the afternoons?")
			await t.me("You could try giving people the right change.")
			await t.note("He writes that down. He looks at it for a while. He seems to be trying not to smile, and not to know how.")
		2:
			await t.npc("The book. Of course. It is heavier than it looks. They all say that. No, they do not. You are the first.")
			await t.npc("Do mind page seven.")
			await t.item("tally_cape", "He takes off his cape, folds it into a perfect square, and hands it to you. Without it he looks like anybody.")
	await t.other("quill_desk", "Then that is my hour, I think. If nobody minds. I should like to sit down somewhere near a bakery.")
	await t.note("On the desk is a carbon copy of the Tallyman, for his records. It will be here if you ever want to dispute something.")
	await t.note("Behind the waiting room, a door has opened. You can smell dinner. There are seven places laid, and one spare.")

static func copy_talk(t: Talk) -> void:
	await t.npc("I am only a copy. For the file. I am, however, a very good copy.")
	match await t.ask(["I'd like to dispute something. (Fight)", "How am I doing?", "Goodbye."]):
		0: t.leave(); fight()
		1: await t.npc("Disputes won: %d. Best time: %d:%02d. If you lose one, your things will be sent to the inn. There is a charge." % [int(Game.kills.get("tallyman", 0)), _flag("tally_best") / 60, _flag("tally_best") % 60])
