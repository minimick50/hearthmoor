extends RefCounted
## Camel races on the Dust Ring: two laps, three rivals. Urge her on the straights and let her breathe in the corners.
## Her temper rises while you urge. If it boils over she sits down.

const Map := preload("map.gd")
const Panel_ := preload("race_panel.gd")
## name, Agility level, XP for a win, and how fast the three rivals are.
const CUPS := [["The Dust Cup", 30, 240.0, [2.6, 2.8, 3.05]], ["The Brass Cup", 50, 440.0, [2.9, 3.1, 3.3]], ["The Noon Cup", 70, 660.0, [3.05, 3.25, 3.42]]]
const RIVALS := ["Old Dusty", "The Duke of Elsewhere", "Nana Sool"]
const TINTS := ["#a87a48", "#e0c090", "#6a4a30"]
const LAPS := 2
const FEE := 100
const SHARE := [1.0, 0.7, 0.5, 0.35]
const PLACES := ["first", "second", "third", "last"]
const GOODS := [["Ten camel treats", "camel_treat", 10, 4], ["Racing silks", "racing_cape", 1, 45], ["Camel boots", "camel_boots", 1, 70], ["Cured skinkhide", "cured_skinkhide", 1, 8]]

static var now: Dictionary = {}
static var panel: Panel
static var mount: CharModel

static func racing() -> bool: return not now.is_empty()

## The tiles of one lane, once round from the finishing line.
static func lane(k: int) -> Array[Vector2i]:
	var r := Map.TRACK
	var x0 := r.position.x + 1 + k
	var x1 := r.end.x - 2 - k
	var z0 := r.position.y + 1 + k
	var z1 := r.end.y - 2 - k
	var mid := 45
	var out: Array[Vector2i] = []
	for x in range(mid, x1): out.append(Map.AT + Vector2i(x, z0))
	for z in range(z0, z1): out.append(Map.AT + Vector2i(x1, z))
	for x in range(x1, x0, -1): out.append(Map.AT + Vector2i(x, z1))
	for z in range(z1, z0, -1): out.append(Map.AT + Vector2i(x0, z))
	for x in range(x0, mid): out.append(Map.AT + Vector2i(x, z0))
	return out

static func corner(t: Vector2i, k: int) -> bool:
	var r := Map.TRACK
	var p := t - Map.AT
	return mini(p.x - r.position.x - 1 - k, r.end.x - 2 - k - p.x) < 3 and mini(p.y - r.position.y - 1 - k, r.end.y - 2 - k - p.y) < 3

static func menu() -> void:
	if racing(): return
	var names: Array = CUPS.map(func(c: Array) -> String: return "%s (Agility %d, %d coins)" % [c[0], c[1], FEE])
	Game.hud.choose("Two laps, four camels. Which race?", names + ["Not today."], func(i: int) -> void: if i < CUPS.size(): begin(i))

static func begin(cup: int) -> bool:
	if racing() or Game.player.busy > 0 or Game.aboard: return false
	if not Actions.need("agility", CUPS[cup][1], "ride in %s" % String(CUPS[cup][0]).replace("The ", "the ")): return false
	if not Game.remove_item("coins", FEE): Game.say("It costs %d coins to enter. Umber Pock says that it is for hay." % FEE); return false
	Game.hud.fade()
	var p: Player = Game.player
	var lanes: Array = []
	for k in 4: lanes.append(lane(k))
	p.teleport(lanes[0][0])
	now = {"cup": cup, "wait": 5, "lanes": lanes, "at": [0.0, 0.0, 0.0, 0.0], "form": [0.0, randf_range(-0.1, 0.1), randf_range(-0.1, 0.1), randf_range(-0.1, 0.1)], "over": [], "temper": 0.0, "urge": false, "sit": 0, "npcs": [], "treat": false}
	for k in 3:
		var n := Game.world._add_npc("race_camel", lanes[k + 1][0], 0)
		n.temp = true
		n.scripted = true
		(now.npcs as Array).append(n)
	Game.world._wake()
	for k in 3: if now.npcs[k].model: now.npcs[k].model.scale = Vector3.ONE * 0.95
	_saddle(true)
	p.busy = 8
	if DisplayServer.get_name() != "headless":
		panel = Panel_.new()
		Game.hud.root.add_child(panel)
		panel.position = Vector2(maxf(8.0, (Game.hud.root.size.x - 420) / 2.0), 46)
	Game.say("You are up on a camel. It is higher than it looked. Urge her on the straights, and let her breathe in the corners.", Color("#7f0000"))
	return true

static func _saddle(on: bool) -> void:
	var m: CharModel = Game.player.model
	if is_instance_valid(mount): mount.queue_free()
	mount = null
	m.position.y = 0.0
	m.loop_anim = ""
	if not on: return
	m.position.y = 1.18
	m.loop_anim = "sit"
	mount = CharModel.new()
	m.add_child(mount)
	mount.setup("sands_camel")
	mount.position.y = -1.18
	mount.scale = Vector3.ONE * 0.95

static func treat() -> void:
	if not racing() or now.treat: return
	if not Game.remove_item("camel_treat"): Game.say("You have no camel treats. Dates and salt make them, and Umber Pock has some."); return
	now.treat = true
	now.temper = 0.0
	now.sit = 0
	Game.say("She takes the treat without slowing down, and very nearly smiles.")
	Sfx.play("eat")

static func tick() -> void:
	if not racing(): return
	var p: Player = Game.player
	if p.dying or not Rect2i(Map.AT + Map.TRACK.position, Map.TRACK.size).has_point(p.tile): _stop(); return
	p.busy = 3
	if int(now.wait) > 0:
		now.wait = int(now.wait) - 1
		Sfx.play("click" if int(now.wait) > 0 else "bell")
		return
	for k in 4: _move(k)
	var list: Array = now.over
	if 0 in list: _end(list.find(0))

static func _index(k: int) -> int: return mini(int(float(now.at[k]) / 100.0 * now.lanes[k].size()), LAPS * now.lanes[k].size() - 1)

static func _move(k: int) -> void:
	var way: Array[Vector2i] = now.lanes[k]
	var from := _index(k)
	var turn := corner(way[from % way.size()], k)
	var go := 0.0
	if k == 0:
		if int(now.sit) > 0:
			now.sit = int(now.sit) - 1
			now.temper = maxf(40.0, float(now.temper) - 8.0)
		else:
			go = (1.7 if turn else 3.8) if now.urge else 2.65
			now.temper = clampf(float(now.temper) + (4.5 if now.urge else -4.0), 0.0, 100.0)
			if float(now.temper) >= 100.0:
				now.sit = 6
				now.urge = false
				Game.say("That is enough of that. She sits down in the middle of the track.")
				Sfx.play("growl")
	elif not k in now.over: go = (float(CUPS[now.cup][3][k - 1]) + float(now.form[k])) * (0.85 if turn else 1.0) + randf_range(-0.4, 0.4)
	now.at[k] = float(now.at[k]) + go
	var steps: Array[Vector2i] = []
	for i in range(from + 1, _index(k) + 1): steps.append(way[i % way.size()])
	if not steps.is_empty():
		var who: Mover = Game.player if k == 0 else now.npcs[k - 1]
		who.travel(steps)
		if k == 0 and who.model: who.model.moving = false; if is_instance_valid(mount): mount.moving = true
	elif k == 0 and is_instance_valid(mount): mount.moving = false
	if float(now.at[k]) >= 100.0 * LAPS and not k in now.over: (now.over as Array).append(k)

static func _end(place: int) -> void:
	var cup: int = now.cup
	_stop()
	var xp := float(CUPS[cup][2]) * float(SHARE[place])
	Game.add_xp("agility", xp)
	var n := maxi(1, 3 - place) + cup + (1 if Goals.claimed("sands", "medium") else 0) if place < 3 else 1
	Game.give("rosette", n)
	if place == 0: Game.give("coins", FEE * 2)
	Game.note("race", "camel")
	if place == 0:
		Game.note("race", "camel_win")
		if cup == 2: Game.note("race", "camel_noon")
	Game.flags["camel_races"] = int(Game.flags.get("camel_races", 0)) + 1
	Sfx.jingle("treasure" if place == 0 else "log_entry")
	Game.say("You come in %s, for %d rosette%s.%s" % [PLACES[place], n, "" if n == 1 else "s", " The crowd goes politely wild." if place == 0 else ""], Color("#7f0000"))

static func _stop() -> void:
	for n: Npc in now.get("npcs", []): if is_instance_valid(n): Game.world.remove_npc(n)
	var was := racing()
	now = {}
	if is_instance_valid(panel): panel.queue_free()
	panel = null
	_saddle(false)
	Game.player.busy = 0
	if was and Rect2i(Map.AT + Map.TRACK.position, Map.TRACK.size).has_point(Game.player.tile): Game.player.teleport(Map.AT + Vector2i(63, 111))

static func reset() -> void:
	for n: Npc in now.get("npcs", []): if is_instance_valid(n): Game.world.remove_npc(n)
	now = {}
	if is_instance_valid(panel): panel.queue_free()
	panel = null
	if is_instance_valid(mount) and Game.player.model: _saddle(false)

static func shop() -> void:
	var names: Array = GOODS.map(func(g: Array) -> String: return "%s (%d rosettes)" % [g[0], g[3]])
	Game.hud.choose("You have %d rosettes." % Game.count("rosette"), names + ["Nothing."], func(i: int) -> void:
		if i >= GOODS.size(): return
		var g: Array = GOODS[i]
		if not Game.can_hold(g[1], g[2]): Game.say("Your bag is full."); return
		if not Game.remove_item("rosette", g[3]): Game.say("Umber Pock counts them twice. It is not enough either time."); return
		Game.give(g[1], g[2])
		Game.say("Umber Pock hands it over, and looks at the rosettes as if he had missed them."))
