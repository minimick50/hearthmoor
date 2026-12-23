extends Pack
## The Long Stair: a way down with no bottom. Each floor is a room of monsters and a door that wants a skill. It gets harder every time.
## Rooms are used again and again. What changes is who is in them, how strong they are, and what the door asks for.
const W := 26
const H := 20
const LOOKS := [["The Long Stair: brick", "cave", 0], ["The Long Stair: frost", "cave", 1], ["The Long Stair: embers", "cave", 2]]

func _init() -> void: id = "stair"

## How each skill deals with a door.
const WAYS := {"attack": "Cut the hinges", "hitpoints": "Lean on it until it gives up", "mining": "Dig round it", "strength": "Put a shoulder to it", "agility": "Climb over it", "smithing": "Beat the lock flat", "defence": "Wait for the trap, then walk through", "herblore": "Dissolve the bolt",
	"fishing": "Hook the key through the gap", "ranged": "Shoot the latch", "thieving": "Pick the lock", "cooking": "Offer the doorman lunch", "prayer": "Ask it nicely", "crafting": "Make a key", "firemaking": "Burn it", "magic": "Talk it open", "fletching": "Whittle a wedge",
	"woodcutting": "Chop it down", "runecraft": "Read the carvings", "slayer": "Threaten it", "farming": "Grow something under it", "construction": "Rebuild it as an arch", "hunter": "Follow the mice", "sailing": "Rig a rope to it"}
const FOOD := [[8, "bread"], [16, "trout"], [28, "tuna"], [40, "swordfish"], [999, "shark"]]
const SHOP := [["advice_1", 20], ["advice_2", 70], ["knack", 120], ["stair_boots", 500], ["stair_gloves", 500], ["stair_ring", 900], ["stair_newel", 1600]]
const MOST_KNACKS := 12

static func flag(k: String) -> int: return int(Game.flags.get(k, 0))

func tables() -> Dictionary: return {
	"NPCS": {"low": {"name": "Low the Stairkeeper", "examine": "He has been counting the steps. He has not finished.", "model": "human", "look": "stairkeeper", "options": ["Talk-to", "Trade"]}},
	"LOOKS": {"stairkeeper": {"skin": "#c8a890", "hair": "#8a8a90", "shirt": "#4a4a5a", "legs": "#3a3a44", "trim": "#c8a040", "feet": "#1f1b18", "show": [], "parts": ["hair_bald", "beard_long", "robe", "sleeves_wide", "skirt", "shoes"], "build": {"lean": 12}}},
	"OBJECTS": {
		"long_stair": {"name": "The Long Stair", "model": "way_long", "opt": ["Climb-down", "Look-at"], "ex": "It goes down. Then it goes on going down.", "h": 1.2},
		"stair_door": {"name": "Stair door", "model": "shut_door", "opt": ["Open"], "ex": "It leads down. They all lead down.", "h": 2.4},
		"stair_out": {"name": "Rope", "model": "dl_rope", "opt": ["Climb-out"], "ex": "Somebody at the top is holding the other end. Probably.", "h": 2.4}},
	"DIARIES": {"stair": {"name": "The Long Stair", "giver": "low", "tiers": {
		"easy": {"tasks": [["ls_e1", "Clear a floor of the Long Stair", {"do": ["stair", ""]}], ["ls_e2", "Reach floor 10", {"do": ["stair", "10"]}]], "rewards": {"items": [["advice_1", 2], ["coins", 2000]]}},
		"medium": {"tasks": [["ls_m1", "Reach floor 20", {"do": ["stair", "20"]}], ["ls_m2", "Clear 100 floors", {"do": ["stair", ""], "n": 100}]], "rewards": {"items": [["advice_2", 2], ["coins", 15000]]}},
		"hard": {"tasks": [["ls_h1", "Reach floor 35", {"do": ["stair", "35"]}], ["ls_h2", "Clear 400 floors", {"do": ["stair", ""], "n": 400}]], "rewards": {"items": [["advice_2", 8], ["coins", 120000]]}},
		"elite": {"tasks": [["ls_x1", "Reach floor 50", {"do": ["stair", "50"]}], ["ls_x2", "Reach floor 60", {"do": ["stair", "60"]}]], "rewards": {"items": [["advice_2", 20], ["coins", 1000000]]}}}}},
	"COLLECTION": {"The Long Stair": ["stair_boots", "stair_gloves", "stair_ring", "stair_newel"]}}

func gifts() -> Array: return ["stair_boots", "stair_gloves", "stair_ring", "stair_newel", "bread", "trout", "tuna", "swordfish", "shark"]

func build(m: MapData) -> void:
	for i in LOOKS.size():
		var p := m.cave(LOOKS[i][0], W, H, "depths", LOOKS[i][1])
		var floor_t: int = [MapData.T.STONE, MapData.T.ICE, MapData.T.ASH][i]
		p.rect(2, 2, W - 4, H - 4, floor_t)
		p.rect(3, 3, W - 6, H - 6, [MapData.T.COBBLE, MapData.T.SNOW, MapData.T.ROCKY][i])
		for a: Array in [[8, 6], [17, 6], [8, 13], [17, 13]]: p.put(["pillar", "ice_pillar", "basalt"][i], a[0] + 0.5, a[1] + 0.5, 0, 1.0, 0, true)
		for a: Array in [[4, 3], [W - 5, 3], [4, H - 4], [W - 5, H - 4]]: p.put("torch", a[0] + 0.5, a[1] + 0.5, 0, 1.0, 0, true)
		p.obj("stair_out", 3, H / 2)
		p.obj("stair_door", W - 4, H / 2, 1)
		p.cave_walls()

func build_late(m: MapData) -> void:
	var at: Vector2i = preload("res://scripts/content/vale/rows.gd").clear(m, 69, 52)
	m.obj("long_stair", at.x, at.y)
	m.npc("low", at.x + 1, at.y + 1, 0)

func arrivals() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for r: Vector2i in range(LOOKS.size()).map(_at): out.append(r + Vector2i(5, H / 2))
	return out

# ---------------------------------------------------------------- a visit
var _floor := 0
var _room := 0
var _foes: Array = []
var _open := false
var _ways: Array = []
var _slam := 0

func inside() -> bool: return _floor > 0

## The corner of a room. The map knows where it was put, whether it has just been made or was loaded.
static func _at(i: int) -> Vector2i:
	for z: Dictionary in Game.world.map.zones: if z.name == LOOKS[i][0]: return z.rect.position
	return Vector2i.ZERO

func act(o: WorldObject, opt: String) -> bool:
	match o.id:
		"long_stair":
			if opt == "Look-at": Game.say("The deepest that you have been is floor %d. You have %s treads." % [flag("stair_best"), Ui.commas(flag("treads"))]); return true
			_start()
		"stair_out": _leave("You take hold of the rope, and it takes hold of you.")
		"stair_door": _door()
		_: return false
	return true

func _start() -> void:
	var from: Array = [1]
	for f in range(5, flag("stair_best") + 1, 5): from.append(f + 1)
	from.reverse()
	if from.size() == 1: go(1); return
	Game.hud.pick("Which floor?", from.slice(0, 12).map(func(f: int) -> String: return "Floor %d" % f), func(i: int) -> void: go(from[i]))

## How strong the monsters on a floor should be, as a combat level.
static func level_of(f: int) -> int: return mini(115, 4 + int(f * 2.5))
static func over(f: int) -> float: return 1.0 + maxi(0, f - 44) * 0.035

static var _kinds: Array = []
static func kinds() -> Array:
	if _kinds.is_empty():
		for n: String in DB.NPCS:
			var d: Dictionary = DB.NPCS[n]
			if not d.has("hp") or not d.has("atk") or d.get("boss", false) or d.has("brain") or d.has("disguise") or d.get("called", false) or d.has("slayer") or d.has("if") or d.has("where") or int(d.get("size", 1)) > 2 or int(d.level) < 2 or d.has("pickpocket") or "Talk-to" in d.get("options", []): continue
			_kinds.append([int(d.level), n])
		_kinds.sort()
	return _kinds

static func who(f: int) -> String:
	var want := level_of(f)
	var l := kinds().duplicate()
	l.sort_custom(func(a: Array, b: Array) -> bool: return absi(a[0] - want) < absi(b[0] - want))
	return l.slice(0, 6).pick_random()[1]

func go(f: int) -> void:
	_clear()
	_floor = f
	_open = false
	_room = (_room + randi_range(1, 2)) % LOOKS.size()
	Game.hud.fade()
	Game.player.teleport(_at(_room) + Vector2i(5, H / 2))
	Game.world.region_check(true)
	_ways = DB.SKILLS.duplicate()
	_ways.shuffle()
	_ways = _ways.slice(0, 3)
	var big := f % 5 == 0
	var kind := who(f)
	for i in (1 if big else 2 + (f % 5 + 1) / 2):
		var t := Vector2i(_at(_room).x + randi_range(12, 20), _at(_room).y + randi_range(4, H - 5))
		var n := Game.world._add_npc(kind if randf() < 0.7 else who(f), t, 3)
		var d: Dictionary = n.def.duplicate()
		var k := over(f) * float(level_of(f)) / maxf(1.0, float(d.level)) if f > 44 else clampf(float(level_of(f)) / maxf(1.0, float(d.level)), 0.8, 1.25)
		d.merge({"always": [], "drops": [], "rare": [], "hp": ceili(int(d.hp) * k * (2.6 if big else 0.8)), "atk": int(int(d.atk) * k), "def": int(int(d.def) * minf(k, 1.6)), "max": maxi(1, roundi(int(d.max) * minf(k, 2.2) * (1.15 if big else 0.9))), "level": int(int(d.level) * k), "respawn": 4, "scale": float(d.get("scale", 1.0)) * (1.4 if big else 1.0)}, true)
		if big: d["name"] = "Landlord " + String(d.name).to_lower()
		n.def = d
		n.max_hp = d.hp
		n.hp = d.hp
		n.temp = true
		_foes.append(n)
	_slam = 10
	Game.world._wake()
	for n: Npc in _foes: n.target = Game.player
	Game.say("Floor %d.%s" % [f, " Somebody large lives here." if big else ""], Color("#7f0000"))

func _alive() -> Array: return _foes.filter(func(n: Variant) -> bool: return is_instance_valid(n) and not n.dead)

func tick() -> void:
	if _floor == 0: return
	var p: Player = Game.player
	if p.dying: return
	if not Rect2i(_at(_room), Vector2i(W, H)).has_point(p.tile): _clear(); _floor = 0; return
	var l := _alive()
	if l.is_empty():
		if not _open: _cleared()
		return
	for n: Npc in l: if n.target == null: n.target = p
	if _floor % 5 != 0 or l[0].dist(p.tile) > 12: return
	_slam -= 1
	if _slam > 0: return
	_slam = maxi(6, 11 - _floor / 15)
	l[0].play("attack", 1.0)
	Hazard.strike(Hazard.around(p.tile, 1) if randf() < 0.6 else Hazard.around(l[0].center_tile(), 2), 3, 3 + _floor / 5, 6 + int(_floor * 0.42))

func _cleared() -> void:
	_open = true
	var pay := 1 + _floor / 3 + (4 + _floor / 4 if _floor % 5 == 0 else 0)
	Game.flags["treads"] = flag("treads") + pay
	Game.note("stair", str(_floor))
	if _floor > flag("stair_best"):
		Game.flags["stair_best"] = _floor
		if _floor % 10 == 0: Sfx.jingle("treasure"); Game.say("Floor %d is the deepest that you have ever been." % _floor, Color("#7f0000"))
	Game.say("The floor is quiet. %d treads, and the door has noticed you." % pay)
	if randf() < 0.4:
		for q: Array in FOOD: if _floor < int(q[0]): Game.give(q[1], 1 + (1 if _floor % 5 == 0 else 0)); Game.say("Somebody has left %s on a step." % DB.item_name(q[1]).to_lower()); break

# ---------------------------------------------------------------- doors
static func asks(f: int) -> int: return mini(99, 5 + f * 2)
static func chance(s: String, f: int) -> float: return clampf(0.6 + (Game.lvl(s) - asks(f)) * 0.02, 0.05, 0.98)

func _door() -> void:
	if not _open: Game.say("It does not open while there is somebody behind you."); return
	if _ways.is_empty(): _ways = DB.SKILLS.duplicate(); _ways.shuffle(); _ways = _ways.slice(0, 3); Game.say("You look at the door again. It looks at you again.")
	Game.hud.pick("The door is shut. It could be persuaded.", _ways.map(func(s: String) -> String: return "%s (%s, %d%%)" % [WAYS[s], DB.skill_name(s), roundi(chance(s, _floor) * 100)]), func(i: int) -> void: attempt(_ways[i]))

func attempt(s: String) -> void:
	if not _open or not s in _ways: return
	var p: Player = Game.player
	if randf() < chance(s, _floor):
		Game.add_xp(s, 25.0 + Game.lvl(s) * 3.0 + _floor * 14.0)
		Game.say("%s. It works." % WAYS[s])
		Sfx.play("door")
		go(_floor + 1)
		return
	_ways.erase(s)
	p.hurt(mini(Game.hp - 1, 2 + _floor / 3))
	Game.say("%s. It does not work, and something falls on you." % WAYS[s])

# ---------------------------------------------------------------- the end of a visit
func _clear() -> void:
	Hazard.clear()
	for n: Variant in _foes: if is_instance_valid(n): Game.world.remove_npc(n)
	_foes.clear()

func _leave(why: String) -> void:
	var f := _floor
	_clear()
	_floor = 0
	Game.hud.fade()
	Game.player.teleport(_top())
	Game.world.region_check(true)
	Game.say("%s You got as far as floor %d, and you have %s treads." % [why, f, Ui.commas(flag("treads"))], Color("#7f0000"))

static func _top() -> Vector2i:
	for o in Game.world.objects:
		if o.id == "long_stair":
			for d: Vector2i in Paths.STEPS: if not Game.world.is_blocked(o.tile + d) and o.beside(o.tile + d): return o.tile + d
	return Vector2i(63, 65)

func started() -> void:
	_floor = 0
	_foes.clear()
	# A game saved on the stair starts again at the top of it.
	if Game.player != null and range(LOOKS.size()).map(_at).any(func(r: Vector2i) -> bool: return Rect2i(r, Vector2i(W, H)).has_point(Game.player.tile)): Game.player.teleport(_top())

## Nobody dies on the stair. They are carried up it, which is worse.
func rescued() -> bool:
	if not inside(): return false
	var p: Player = Game.player
	Game.hp = Game.max_hp()
	p.dying = false
	p.model.shot = ""
	_leave("You wake up at the top. Low carried you. He would like you to know how many steps that was.")
	Game.stats_changed.emit()
	return true

# ---------------------------------------------------------------- Low
func npc_act(n: Npc, opt: String) -> bool:
	if n.id != "low" or opt != "Trade": return false
	_sell()
	return true

func talk(t: Talk, who_: String, _opt: String) -> bool:
	if who_ != "low": return false
	if flag("stair_best") == 0:
		await t.npc("Mind the step. There's only the one that matters, but there are a great many others.")
		await t.me("How deep does it go?")
		await t.npc("I've counted to eleven thousand. Then I sneezed. Rooms on the way. People in them. A door on the far side of each, and every door's different.")
		await t.npc("You can't die down there. I come and get you. I'd rather that you didn't make me.")
	else: await t.npc("Floor %d. I heard. You get an echo, that far down." % flag("stair_best"))
	match await t.ask(["What are treads?", "What have you got for me?", "Goodbye."]):
		0:
			await t.npc("One for each step that you've earned. I'll swap them for things that people have left behind. Every fifth floor has a landlord. They pay better, and they stamp.")
			await t.npc("Once you've beaten a landlord you can start from the floor after. I'll hold the rope.")
		1: t.leave(); _sell()
	return true

static func cost(i: int) -> int: return int(SHOP[i][1]) + (80 * flag("spare_knacks") if SHOP[i][0] == "knack" else 0)

func _sell() -> void:
	Game.hud.pick("You have %s treads." % Ui.commas(flag("treads")), range(SHOP.size()).map(func(i: int) -> String: return "%s: %s treads" % ["A knack point (%d of %d)" % [flag("spare_knacks"), MOST_KNACKS] if SHOP[i][0] == "knack" else DB.item_name(SHOP[i][0]), Ui.commas(cost(i))]), func(i: int) -> void: buy(i))

func buy(i: int) -> bool:
	var what: String = SHOP[i][0]
	if what == "knack" and flag("spare_knacks") >= MOST_KNACKS: Game.say("He has none left. You have had them all."); return false
	if flag("treads") < cost(i): Game.say("You need %s treads for that." % Ui.commas(cost(i))); return false
	Game.flags["treads"] = flag("treads") - cost(i)
	if what == "knack": Game.flags["spare_knacks"] = flag("spare_knacks") + 1; Game.say("Low tells you something about stairs. It turns out to be about everything. You have another knack point.", Color("#7f0000"))
	else: Game.give(what); Game.say("You swap your treads for %s." % DB.item_name(what).to_lower())
	Sfx.jingle("task_done")
	Game.stats_changed.emit()
	return true

func gaffer() -> Array: return []

func shots(t: Node) -> void:
	for s: String in DB.SKILLS: Game.xp[s] = float(DB.xp_for(80))
	Game.hp = 80
	var top := _top()
	t.go(top.x, top.y, 0, 40, 9)
	await t.snap("top", 1.5)
	for f: int in [8, 15, 22]:
		go(f)
		t.go(Game.player.tile.x + 4, Game.player.tile.y, 0, 48, 15)
		await t.snap("floor%d" % f, 2.5)
	for n: Npc in _alive(): n.die()
	_cleared()
	_door()
	await t.snap("door", 0.6)

func test(t: Node) -> void:
	var p: Player = Game.player
	t.fresh(1)
	t.check(kinds().size() > 20, "plenty of people to meet: %d kinds" % kinds().size())
	for s: String in DB.SKILLS: t.check(WAYS.has(s), "%s can open a door" % s)
	var st: WorldObject = t.obj("long_stair")
	t.near(st)
	t.check(st.dist(p.tile) <= 1, "the stair can be reached")
	t.near(t.npc("low"))
	act(st, "Climb-down")
	t.check(_floor == 1 and _alive().size() >= 2, "floor one")
	Game.hp = 1
	p.hurt(5)
	t.ticks(8)
	t.check(not inside() and Game.hp == Game.max_hp() and not p.dying, "a beginner is carried up again")
	# Somebody in the middle of the game goes down as far as they can, eating as they go.
	for who_: Array in [[50, "cobalt"], [75, "verdite"], [99, "sunsteel"]]:
		t.fresh(who_[0])
		_wear(who_[1])
		Game.give("shark", 20)
		go(1)
		var began := Game.ticks
		var deep := 1
		for i in 6000:
			if not inside(): break
			deep = _floor
			if Game.hp < Game.max_hp() * 0.45 and Game.has("shark") and p.eat_cd == 0: Actions.item_action(t.slot("shark"), "Eat")
			var l := _alive()
			if not l.is_empty():
				if p.target == null: p.interact(l[0], "Attack")
			elif _open:
				if _ways.is_empty(): _ways = ["attack", "strength", "mining"]
				var best: String = _ways[0]
				attempt(best)
			t.ticks(1)
		print("    the Long Stair at level %d in %s: floor %d in %d minutes, %d treads" % [who_[0], who_[1], deep, (Game.ticks - began) / 100, flag("treads")])
		t.check(deep >= {50: 10, 75: 16, 99: 24}[who_[0]], "level %d gets down to floor %d" % [who_[0], deep])
		if inside(): _leave("Enough.")
	# Treads
	Game.flags["treads"] = 5000
	var had := Knacks.earned()
	t.check(buy(2) and Knacks.earned() == had + 1 and cost(2) == 200, "a knack point, and the next one costs more")
	t.check(buy(3) and Game.has("stair_boots"), "and boots")
	Game.flags["treads"] = 0
	t.check(not buy(3), "nothing for nothing")
	go(6)
	p.teleport(Vector2i(63, 65))
	t.ticks(2)
	t.check(not inside() and Hazard.live.is_empty(), "teleporting out ends the visit")

static func _wear(tier: String) -> void:
	for sl: Array in [["weapon", "sword"], ["body", "platebody"], ["legs", "platelegs"], ["head", "helm"], ["shield", "shield"]]: if DB.items.has("%s_%s" % [tier, sl[1]]): Game.equip[sl[0]] = {"id": "%s_%s" % [tier, sl[1]], "qty": 1}
