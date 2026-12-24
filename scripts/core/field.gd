class_name Field
extends RefCounted
## Captain Rhea's pages. She doesn't want creatures counted, she wants to know about them. She offers three, you take one, and you find out as much
## as you like: what it's like close to, how many there are, what it does when it means it, and what it has in its pockets.
## Game.slayer: {npc, left: how many more to beat, of: out of how many, points, page: {look, blows, found: [items]}, offer: [three of them]}.

const ASK := {"look": "What's it like, close to?", "count": "How many are there?", "blows": "What does it do when it means it?", "found": "What's it got on it?"}
const BLOWS := 3
const MISSES := 10
const FIND := 3
## Enough for her to be getting on with.
const ENOUGH := 2
const WHERE := {"rat": "Greyoak Forest", "chicken": "the farm", "cow": "the farm", "goblin": "the snib camp", "goblin_brute": "the snib camp", "spider": "Greyoak Forest or the dungeon", "skeleton": "the graveyard", "wolf": "the Ashfields", "bandit": "Bandit Hollow",
	"ogre": "the hills below the mine", "sand_crab": "Pincer Beach, south of Willow Pond. They look like sandcastles until you stand next to them", "rock_crab": "the rocky shore east of the mine, or Gull Rock. They look like rocks until you stand next to them"}

static func npc() -> String: return String(Game.slayer.get("npc", ""))
static func on() -> bool: return DB.NPCS.has(npc())
static func where(id: String) -> String: return WHERE.get(id, DB.NPCS[id].get("where", "the dungeon under the graveyard"))

# ---------------------------------------------------------------- choosing one
static func choices() -> Array:
	var ok: Array = []
	for t: Array in DB.SLAYER_TASKS:
		# The fourth part of a row is a quest that opens the place where the creature lives.
		if t.size() > 3 and not Quest.done(t[3]) or t[0] in Game.flags.get("slayer_blocks", []): continue
		if Game.lvl("slayer") >= t[1] and Game.combat_level() >= t[2] and (t[2] >= Game.combat_level() / 4 or Game.combat_level() < 20): ok.append(t[0])
	return ok if not ok.is_empty() else ["goblin"]

## The three that she is wondering about. They stay the same until she has had a page back.
static func offer() -> Array:
	var was: Array = Game.slayer.get("offer", []).filter(func(i: String) -> bool: return DB.NPCS.has(i))
	if not was.is_empty(): return was
	var l := choices()
	l.shuffle()
	# Somebody new to it is asked about something that nobody has written up yet, if there is one.
	l.sort_custom(func(a: String, b: String) -> bool: return known(a) < known(b))
	var three := l.slice(0, 3)
	three.sort_custom(func(a: String, b: String) -> bool: return int(DB.NPCS[a].level) < int(DB.NPCS[b].level))
	Game.slayer["offer"] = three
	return three

static func take(id: String) -> void:
	Game.slayer.npc = id
	Game.slayer["of"] = randi_range(6, 12) if int(DB.NPCS[id].level) < 60 else randi_range(3, 6)
	Game.slayer.left = Game.slayer.of
	Game.slayer["page"] = {"look": 0, "blows": 0, "found": []}
	Game.quests_changed.emit()

static func put_back() -> void:
	Game.slayer.npc = ""
	Game.slayer.left = 0
	Game.quests_changed.emit()

# ---------------------------------------------------------------- the page
static func _page() -> Dictionary:
	if not Game.slayer.has("page"): Game.slayer["page"] = {"look": 0, "blows": 0, "found": []}; Game.slayer["of"] = maxi(1, int(Game.slayer.left))
	return Game.slayer.page

## Whether it is enough of a fighter to have a heavy blow, for somebody who answers them. If not, she wants to know how often it misses.
static func fights() -> bool: return int(DB.NPCS[npc()].get("level", 0)) >= 5 and int(DB.NPCS[npc()].get("max", 0)) >= 2 and not Game.flags.get("shrug", false)
static func _pockets() -> int:
	var d: Dictionary = DB.NPCS[npc()]
	var all := {}
	for a: Array in d.get("always", []): all[a[0]] = true
	for a: Array in d.get("drops", []): if a[0] != "nothing" and DB.items.has(a[0]): all[a[0]] = true
	return clampi(all.size(), 1, FIND)

## Every question: [key, how it is found out, how far you are, out of how many].
static func lines() -> Array:
	if not on(): return []
	var p := _page()
	var b := BLOWS if fights() else MISSES
	var n := _pockets()
	return [["look", "Look closely at one", mini(1, int(p.look)), 1], ["count", "Beat %d of them" % int(Game.slayer.of), int(Game.slayer.of) - int(Game.slayer.left), int(Game.slayer.of)],
		["blows", ("Answer %d heavy blows well" if fights() else "Let it miss you %d times") % b, mini(b, int(p.blows)), b], ["found", "Find %s on them" % Count.many(n, "different thing"), mini(n, p.found.size()), n]]
static func answered() -> int: return lines().filter(func(l: Array) -> bool: return l[2] >= l[3]).size()
static func full() -> bool: return on() and answered() == ASK.size()

## Does something to the page, and says so if that was the end of a question.
static func _write(what: Callable) -> void:
	var was := answered()
	what.call()
	var now := answered()
	Game.quests_changed.emit()
	if now <= was: return
	# Finding things out is worth as much as the fighting, between the three of them.
	Game.add_xp("slayer", Beasts.slayer_xp(int(DB.NPCS[npc()].hp)) * int(Game.slayer.of) / 6.0)
	if now == ASK.size():
		Game.say("The page is full. Captain Rhea will want to see it.", Color("#7f0000"))
		Sfx.jingle("slayer_done")
	else:
		Game.say("That's %d of %d things about %s." % [now, ASK.size(), Count.plural(Count.beast(npc()))], Color("#7f0000"))
		Sfx.jingle("log_entry")

static func looked(kind: String, what: String) -> void: if kind == "npc" and on() and what == npc() and int(_page().look) == 0: _write(func() -> void: _page().look = 1)
static func blow(n: Npc) -> void: if on() and n.id == npc() and fights() and int(_page().blows) < BLOWS: _write(func() -> void: _page().blows = int(_page().blows) + 1)
static func missed(n: Npc) -> void: if on() and n.id == npc() and not fights() and int(_page().blows) < MISSES: _write(func() -> void: _page().blows = int(_page().blows) + 1)
static func found(n: Npc, item: String) -> void: if on() and n.id == npc() and not item in _page().found and _page().found.size() < 12: _write(func() -> void: _page().found.append(item))
static func beaten(n: Npc) -> void:
	if not on() or n.id != npc() or int(Game.slayer.left) <= 0: return
	Game.add_xp("slayer", Beasts.slayer_xp(int(n.def.hp)))
	_write(func() -> void: Game.slayer.left = int(Game.slayer.left) - 1)

# ---------------------------------------------------------------- handing it in
## How much has ever been found out about something, from 0 to 4.
static func known(id: String) -> int: return int(Game.flags.get("studied", {}).get(id, 0))
## Rhea's kettle hat works on whatever you know all about, and on whatever you are finding out about now.
static func hat(id: String) -> bool: return on() and id == npc() or known(id) == ASK.size()

static func worth() -> int: return answered() * 3 + (4 if full() else 0) + int(DB.NPCS[npc()].level) / 12 + Knacks.percent("slayer")

static func hand_in() -> int:
	var n := answered()
	if n < ENOUGH: return 0
	var id := npc()
	var pts := worth()
	if not Game.flags.has("studied"): Game.flags["studied"] = {}
	Game.flags.studied[id] = maxi(known(id), n)
	Game.slayer.points = int(Game.slayer.points) + pts
	Game.slayer.streak = int(Game.slayer.get("streak", 0)) + 1
	Game.slayer["offer"] = []
	put_back()
	Game.say("Your page about %s: %d of %d. That's %d Lore points." % [Count.plural(Count.beast(id)), n, ASK.size(), pts], Color("#7f0000"))
	Game.event("slay")
	Game.note("slay", id)
	return pts

## The rarest thing that you have seen on it.
static func _odd() -> String:
	var best := ""
	var least := 1e9
	for i: String in _page().found:
		var w := 1e8
		for a: Array in DB.NPCS[npc()].get("drops", []): if a[0] == i: w = minf(w, float(a[3]))
		if w < least: least = w; best = i
	return best

## What she has to say about it, one line for each thing that you found out.
static func verdict() -> Array:
	var out: Array = []
	for l: Array in lines():
		if l[2] < l[3]: continue
		match l[0]:
			"look": out.append("\"%s\" ...Yes. That's them exactly." % DB.NPCS[npc()].examine)
			"count": out.append(["%s of them, and that's only the ones you met.", "%s. I'd have said fewer. I'd have been wrong.", "%s, and you're still standing up. Good."].pick_random() % Ui.commas(int(Game.slayer.of)))
			"blows": out.append("So you can see it coming. That's worth knowing. That's worth a knee." if fights() else "They miss, then. I thought so. Nobody ever writes that down.")
			"found": out.append("And it had %s on it? What did it want with that?" % Count.many(1, Count.thing(_odd())) if _odd() != "" else "And nothing in its pockets. Honest work.")
	return out

# ---------------------------------------------------------------- the page itself
static func open() -> void:
	if not on(): return
	var ws: Control = Game.hud.windows
	Game.hud.close_windows()
	var d: Dictionary = DB.NPCS[npc()]
	var win: Panel = ws.open("field", d.name, Vector2(520, 372), "parchment")
	Ui.label(win, "%d of %d found out. %d is enough to hand in." % [answered(), ASK.size(), ENOUGH], Vector2(24, 44), Color("#5a4a30"), 16, 340)
	if DisplayServer.get_name() != "headless": Chathead.whole(win, Vector2(366, 52), Vector2(134, 150), d)
	var y := 78
	for l: Array in lines():
		var done: bool = l[2] >= l[3]
		Ui.label(win, ASK[l[0]], Vector2(24, y), Color("#7f0000"), 18, 330)
		Ui.label(win, _note(l[0]) if done else "%s. (%d of %d)" % [l[1], l[2], l[3]], Vector2(24, y + 21), Color("#005f00") if done else Color("#4a3f2c"), 16, 336 if y < 200 else 470)
		y += 60
	Ui.label(win, "Try %s." % where(npc()), Vector2(24, 330), Color("#000080"), 16, 470)
static func _note(k: String) -> String:
	match k:
		"look": return DB.NPCS[npc()].examine
		"count": return "At least %d. Those ones won't be any trouble." % int(Game.slayer.of)
		"blows": return "You can see it coming." if fights() else "It misses quite a lot."
	var t := ", ".join(_page().found.slice(0, 5).map(func(i: String) -> String: return Count.thing(i)))
	return t.left(1).to_upper() + t.substr(1) + "."
