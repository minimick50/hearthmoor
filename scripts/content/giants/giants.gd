extends Pack
## The Big Ones. Every so often something enormous turns up in the world, and people come running to fight it. Anybody can join in, at any
## level: it goes easy on beginners, and the spoils are shared out by how much each person helped.

## where: a named place on the map, and the visit that has to have been made before Nettie will send you there ("" for places near home).
const BIG := {
	"gi_goose": {"place": "Millbrook Farm", "been": "", "level": 25, "keep": "gi_hat", "shout": "HONK."},
	"gi_crab": {"place": "Pincer Beach", "been": "", "level": 45, "keep": "gi_shell", "shout": "*clack*"},
	"gi_boar": {"place": "Greyoak Forest", "been": "", "level": 65, "keep": "gi_tusk", "shout": "SNRRRK."},
	"gi_boiler": {"place": "The Tor", "been": "The Tor", "level": 85, "keep": "gi_gloves", "shout": "PRESSURE. PRESSURE. PRESSURE."},
	"gi_scorpion": {"place": "The Walking Dunes", "been": "The Long Halt", "level": 100, "keep": "gi_sting", "shout": "*rattle*"},
	"gi_bear": {"place": "The Slates", "been": "The Slates", "level": 120, "keep": "gi_cloak", "shout": "The bear breathes in."}}
const CROWD := 7
## Seconds between one and the next, how long one waits to be found, and how soon Nettie can find another.
const GAP := 1500.0
const STAYS := 540.0
const SOON := 480.0
const CRIES := ["Mind the front end!", "Mind the back end!", "Is it always this BIG?", "Keep it busy!", "I had a sandwich here!", "Left a bit!", "Don't look at it!", "Who brought the bandages?", "It's looking at me!", "My gran fought one of these!"]

func _init() -> void: id = "giants"
static func flag(k: String) -> float: return float(Game.flags.get(k, 0.0))

func tables() -> Dictionary:
	var npcs := {
		"gi_goose": {"name": "The Great Goose", "examine": "It is the same as a goose, but it has thought about it.", "where": "the fields of Millbrook Farm", "model": "goose", "scale": 6.0, "size": 3, "level": 25, "hp": 420, "atk": 26, "def": 12, "max": 5, "speed": 5, "element": "fire"},
		"gi_crab": {"name": "Old Shellback", "examine": "There is a small tree growing on it. It has a bird in it.", "where": "Pincer Beach", "model": "crab", "tint": {"body": "#c8623a", "wing": "#7a3324"}, "scale": 3.6, "size": 3, "level": 45, "hp": 800, "atk": 44, "def": 34, "max": 8, "speed": 5, "element": "air", "guard": {"magic": 0.8}},
		"gi_boar": {"name": "The Barrow Hog", "examine": "The barrow is still on it, in places.", "where": "Greyoak Forest", "model": "barrow_hog", "scale": 3.2, "size": 3, "level": 65, "hp": 1250, "atk": 62, "def": 48, "max": 11, "speed": 5, "element": "fire"},
		"gi_boiler": {"name": "Big Bertha", "examine": "She used to heat a town. She would like to again.", "where": "the Tor, in the Kettle Hills", "model": "automaton", "scale": 2.8, "size": 3, "level": 85, "hp": 1800, "atk": 78, "def": 66, "max": 14, "speed": 5, "element": "water", "guard": {"ranged": 1.2}},
		"gi_scorpion": {"name": "Grandmother Sting", "examine": "She has had four thousand children, and you are not one of them.", "where": "the Walking Dunes", "model": "sands_scorpion", "tint": {"body": "#7a3626", "wing": "#3f1d1a"}, "scale": 3.4, "size": 3, "level": 100, "hp": 2300, "atk": 90, "def": 78, "max": 16, "speed": 5, "element": "water"},
		"gi_bear": {"name": "The White Weight", "examine": "From a distance you had thought that it was a hill.", "where": "the Slates, on the Roof", "model": "snow_bear", "tint": {"body": "#eef0ee"}, "scale": 2.9, "size": 3, "level": 120, "hp": 3000, "atk": 102, "def": 90, "max": 19, "speed": 5, "element": "fire"},
		"gi_helper": {"name": "Adventurer", "examine": "They ran all the way here.", "model": "human", "look": "gi_helper", "options": ["Feed", "Cheer-on"], "called": true},
		"gi_nettie": {"name": "Nettie Bellows", "examine": "She can be heard in Tallowgate. She has checked.", "model": "human", "look": "gi_nettie", "options": ["Talk-to", "Big-ones"]}}
	for k: String in BIG: npcs[k].merge({"boss": true, "called": true, "style": "melee", "respawn": 999999, "always": [], "drops": []})
	return {
		"NPCS": npcs,
		"LOOKS": {"gi_nettie": {"skin": "#a86a44", "hair": "#2a1c14", "shirt": "#a82a2a", "legs": "#2a2f4a", "feet": "#1c1814", "trim": "#f0c850", "show": [], "parts": ["hair_bun", "jerkin", "sleeves", "trousers", "boots"]},
			"gi_helper": {"skin": "#d8a880", "hair": "#4a3424", "shirt": "#5a6a4a", "legs": "#4a4438", "feet": "#2a231c", "trim": "#d8d0b8", "show": [], "parts": ["hair_curly", "tunic", "sleeves", "trousers", "boots"]}},
		"COLLECTION": {"The Big Ones": BIG.values().map(func(b: Dictionary) -> String: return b.keep) + ["pet_barnacle"]},
		"DIARIES": {"giants": {"name": "The Big Ones", "giver": "gi_nettie", "tiers": {
			"easy": {"tasks": [["gi_e1", "Get a share of a Big One", {"do": ["giant", ""]}], ["gi_e2", "Feed somebody who is flagging", {"do": ["feed", ""]}]], "rewards": {"items": [["advice_1", 2], ["coins", 3000]]}},
			"medium": {"tasks": [["gi_m1", "Get a share of 10 Big Ones", {"do": ["giant", ""], "n": 10}], ["gi_m2", "Do a third of the work yourself", {"do": ["giantbig", ""]}], ["gi_m3", "Meet Old Shellback", {"do": ["giantof", "gi_crab"]}]], "rewards": {"items": [["advice_2", 3], ["coins", 40000]]}},
			"hard": {"tasks": [["gi_h1", "Meet all six of them", {"do": ["giantall", ""]}], ["gi_h2", "Get a share of 50 Big Ones", {"do": ["giant", ""], "n": 50}]], "rewards": {"items": [["advice_2", 12], ["coins", 250000]]}}}}}}

func gifts() -> Array: return ["gi_sack", "pet_barnacle"] + BIG.values().map(func(b: Dictionary) -> String: return b.keep)

func build_late(m: MapData) -> void:
	var at: Vector2i = preload("res://scripts/content/vale/rows.gd").clear(m, 66, 71)
	m.npc("gi_nettie", at.x, at.y, 1)

# ---------------------------------------------------------------- where it is, and for how long
var _now := ""
var _left := 0.0
var _boss: Npc
var _team: Array = []
var _hurt := 0.0
var _last := 0
var _begun := 0
var _seen := 0
var _icon: Array = []
var _fed := 0
## Whose game it is in, if a friend was there first. Then that game does everything, and this one only counts what you did.
var _host := 0

func at(k: String) -> Vector2i:
	for l: Array in Game.world.map.labels: if l[0] == BIG[k].place: return Vector2i(int(l[1]), int(l[2]))
	return Vector2i(63, 65)
static func open_to(k: String) -> bool: return BIG[k].been == "" or int(Game.record.get("visit", {}).get(BIG[k].been, 0)) > 0
func choices() -> Array: return BIG.keys().filter(func(k: String) -> bool: return open_to(k))

func started() -> void:
	_end()
	if not Game.flags.has("gi_next"): Game.flags["gi_next"] = Game.clock + 600.0

func tick() -> void:
	if _now == "":
		if not Game.flags.has("gi_next"): Game.flags["gi_next"] = Game.clock + 600.0
		if Game.ticks % 10 == 0 and Game.clock >= flag("gi_next") and not Game.aboard and not _busy() and Company.lead(): call_out(choices().pick_random())
		return
	if _host > 0: _guest(); return
	if is_instance_valid(_boss): _battle(); return
	_left -= DB.TICK
	if _left <= 0.0:
		Game.say("%s has wandered off. Nobody saw which way, and nobody asked." % DB.NPCS[_now].name, Color("#2050a0"))
		_end()
		return
	var here: Vector2i = Game.player.tile
	if here.y < MapData.SURFACE_H and maxi(absi(here.x - at(_now).x), absi(here.y - at(_now).y)) < 24: _arrive()

## Nobody wants to be shouted at in the middle of Number Thirteen, or while Old Jack is sitting down.
func _busy() -> bool: return not Packs.named("night").r.is_empty() or Packs.named("frost")._on

func call_out(k: String, theirs := false) -> void:
	_end()
	if not theirs: Company.tell("giants", "call", BIG.keys().find(k))
	_now = k
	_left = STAYS
	Game.say("Nettie Bellows, from a very long way away: \"BIG ONE! %s! AT %s!\"" % [DB.NPCS[k].name.to_upper(), BIG[k].place.to_upper()], Color("#a02010"))
	Sfx.play("bell", 0.5)
	_icon = ["giant", at(k).x, at(k).y]
	Game.world.map.icons.append(_icon)

func _end() -> void:
	if _now != "": Game.flags["gi_next"] = Game.clock + GAP * randf_range(0.8, 1.3)
	_now = ""
	_boss = null
	_host = 0
	_of = 0
	_team.clear()
	_begun = 0
	if Game.world == null: return
	if not _icon.is_empty(): Game.world.map.icons.erase(_icon)
	_icon = []
	for n: Npc in Game.world.npcs.duplicate(): if (BIG.has(n.id) or n.id == "gi_helper") and not n.borrowed: Game.world.remove_npc(n)

## A clear piece of ground, with room for something very large in the middle of it.
func _room(c: Vector2i) -> Vector2i:
	var best := c
	var most := -1.0
	for r in 16:
		for j in range(-r, r + 1): for i in range(-r, r + 1):
			if maxi(absi(i), absi(j)) != r: continue
			var q := c + Vector2i(i, j)
			var ok := true
			for z in 3: for x in 3: if Game.world.is_blocked(q + Vector2i(x, z)): ok = false
			if not ok or not Game.world.paths.same_area(q, c) and r > 0 and not Game.world.is_blocked(c): continue
			var free := 0.0
			for z in range(-4, 8, 2): for x in range(-4, 8, 2): if not Game.world.is_blocked(q + Vector2i(x, z)) and Game.world.clear_line(q + Vector2i(1, 1), q + Vector2i(x, z)): free += 1.0
			# No fences or walls between it and anybody standing next to it.
			for s: Vector2i in Hazard.around(q + Vector2i(1, 1), 2, true): if not Game.world.clear_line(q + Vector2i(1, 1), s): free -= 3.0
			free -= r * 0.8
			if free > most: most = free; best = q
	return best

func _arrive() -> void:
	Company.tell("giants", "here", BIG.keys().find(_now))
	var c := _room(at(_now))
	_boss = Game.world._add_npc(_now, c, 3)
	_boss.temp = true
	# It goes easy on beginners, and on nobody else.
	_boss.def = _boss.def.duplicate()
	_boss.def["max"] = mini(int(_boss.def.max), 3 + Game.combat_level() / 6)
	_hurt = 0.0
	_seen = 0
	_fed = 0
	_begun = Game.ticks
	var folk: Array = Game.folk.duplicate()
	folk.shuffle()
	var ring := Hazard.around(c + Vector2i(1, 1), 2, true)
	ring.shuffle()
	for i in mini(CROWD, ring.size()):
		var m: Dictionary = folk[i] if i < folk.size() else {}
		var far: bool = not m.is_empty() and m.kind in ["archer", "mage"]
		var spot: Vector2i = ring[i]
		if far:
			var back := Hazard.around(c + Vector2i(1, 1), 5, true)
			if not back.is_empty(): spot = back.pick_random()
		var n := Game.world._add_npc("gi_helper", spot, 0)
		n.temp = true
		n.scripted = true
		n.def = n.def.duplicate()
		if not m.is_empty(): n.def.name = m.name
		_team.append({"n": n, "me": m, "far": far, "cd": randi_range(1, 5), "tired": 0, "dressed": false})
	Game.world._wake()
	_last = _boss.hp
	Game.say("%s! There are people here already." % _boss.def.name, Color("#a02010"))
	_boss.say(BIG[_now].shout, 3.0)
	Sfx.shout(_boss, "attack")

# ---------------------------------------------------------------- the fight
func _battle() -> void:
	var p: Player = Game.player
	if _boss.dead: return
	if p.tile.y >= MapData.SURFACE_H or _boss.dist(p.tile) > 34:
		_left -= DB.TICK * 4.0
		if _left <= 0.0: Game.say("They managed without you. %s has gone." % _boss.def.name, Color("#2050a0")); _end()
		return
	if _boss.dist(p.tile) <= 10: _seen += 1
	# Whatever it has lost since the last beat, less what the others did, was the player.
	_hurt = maxf(_hurt, _boss.mine)
	var t := Game.ticks - _begun
	for h: Dictionary in _team:
		_help(h)
		if _boss.dead or _boss.hp <= 0: break
	if _boss.hp <= 0 and not _boss.dead:
		Game.kills[_boss.id] = int(Game.kills.get(_boss.id, 0)) + 1
		_last = 0
		_boss.die()
		Packs.killed(_boss)
		return
	_last = _boss.hp
	# Creatures get their breath back when the player leaves them alone. This one has other people to worry about.
	_boss._rest = 0
	if _boss.target == null and not _team.is_empty() and t % 5 == 0:
		_boss.face_target = _team[randi() % _team.size()].n
		_boss.play("slash", 0.8)
	# It has no quarrel with somebody who is only standing about nearby, training on something smaller.
	if t % 15 == 9 and _boss.dist(p.tile) <= 9 and (_hurt > 0.0 or _fed > 0 or p.target == _boss): _swing(t / 15)

func _help(h: Dictionary) -> void:
	var n: Npc = h.n
	if not is_instance_valid(n): return
	if n.model and not h.dressed:
		h.dressed = true
		if not h.me.is_empty():
			var e := {}
			for sl: String in h.me.gear: e[sl] = {"id": h.me.gear[sl], "qty": 1}
			if e.is_empty(): e["weapon"] = {"id": "steel_sword", "qty": 1}
			n.model.wear(e, h.me.look)
	if int(h.tired) > 0:
		h.tired -= 1
		return
	h.cd -= 1
	if h.cd > 0: return
	h.cd = 5
	n.face_target = _boss
	n.play("shoot" if h.far else "slash", 0.6)
	# Between them the crowd would need about five minutes.
	var each := _boss.max_hp * 5.0 / (CROWD * 520.0)
	var dmg := roundi(each * randf_range(0.0, 2.0))
	dmg = mini(dmg, _boss.hp)
	_boss.hp -= dmg
	_boss.last_hit_tick = Game.ticks
	Game.world.hitsplat(_boss, dmg)
	if randf() < 0.022: n.say(CRIES.pick_random(), 3.0)
	if randf() < 0.012 and _team.filter(func(q: Dictionary) -> bool: return int(q.tired) > 0).size() < 3:
		h.tired = 60
		n.say("I need... a biscuit...", 4.0)
		n.play("bend", 1.2)

## The big attacks mark the ground first. Each of them has its own.
func _swing(k: int) -> void:
	var p: Player = Game.player
	var c := _boss.center_tile()
	var lv := Game.combat_level()
	var lo := 1 + lv / 16
	var hi := 3 + mini(int(DB.NPCS[_now].max), 2 + lv / 5)
	match _now:
		"gi_goose": _boss.say("HONK!", 2.0); Hazard.strike(Hazard.line(c, p.tile, 9, 3), 4, lo, hi, "#f0e8c0")
		"gi_crab":
			var side := 1 if p.tile.x >= c.x else -1
			Hazard.strike(Hazard.around(c + Vector2i(side * 3, 0), 2), 4, lo, hi, "#d86a3a")
		"gi_boar": _boss.say("SNRRRK!", 2.0); Hazard.strike(Hazard.line(c, p.tile, 12, 3), 4, lo, hi, "#a04020", func(hit: bool) -> void: if hit: Game.player.stunned = 2; Game.say("The Hog goes through you, more or less."))
		"gi_boiler":
			if k % 2 == 0: Hazard.strike(Hazard.around(c, 3), 4, lo, hi, "#f0f0f0")
			else: Hazard.pool(Hazard.random(p.tile, 4, 6), 14, maxi(1, lo / 2), maxi(2, hi / 2), "#ff7a30", 2)
		"gi_scorpion": for q: Vector2i in [p.tile, p.tile + Vector2i(3, 0), p.tile + Vector2i(-3, 0), p.tile + Vector2i(0, 3), p.tile + Vector2i(0, -3)]: Hazard.strike(Hazard.around(q, 1), 4, lo, hi, "#c8a030")
		"gi_bear":
			_boss.say("The bear breathes in.", 2.0)
			var left := p.tile.x < c.x if k % 2 == 0 else p.tile.y < c.y
			Hazard.strike(Hazard.around(c, 7).filter(func(q: Vector2i) -> bool: return (q.x < c.x if k % 2 == 0 else q.y < c.y) == left), 5, lo, hi, "#a0d8ff")

func npc_act(n: Npc, opt: String) -> bool:
	match [n.id, opt]:
		["gi_helper", "Cheer-on"]: Game.player.play("cheer", 1.2); n.say(["Thanks!", "Is it dead?", "Get IN there!"].pick_random(), 2.0)
		["gi_helper", "Feed"]: _feed(n)
		["gi_nettie", "Big-ones"]: _ask()
		_: return false
	return true

## Anybody who has run out of puff can be got going again with something to eat.
func _feed(n: Npc) -> void:
	if n.borrowed: _feed_theirs(n); return
	for h: Dictionary in _team:
		if h.n != n: continue
		if int(h.tired) <= 0: n.say("I'm all right! Hit IT!", 2.0); return
		for i in Game.INV_SIZE:
			if Game.inv[i] == null or not DB.items[Game.inv[i].id].has("heal"): continue
			var food: String = Game.inv[i].id
			Game.remove_at(i)
			h.tired = 0
			_fed += 1
			Game.player.play("use", 0.7)
			Game.add_xp("hitpoints", 10.0 + Game.lvl("hitpoints") * 1.5)
			Game.note("feed")
			n.say(["%s! You're a star." % DB.item_name(food), "Oh, that's BETTER.", "Is there any mustard?"].pick_random(), 3.0)
			return
		Game.say("You have nothing to eat on you.")
		return

## The same for a helper who is in a friend's game.
func _feed_theirs(n: Npc) -> void:
	var i := Company.food()
	if i < 0: Game.say("You have nothing to eat on you."); return
	Game.remove_at(i)
	_fed += 1
	Game.player.play("use", 0.7)
	Game.add_xp("hitpoints", 10.0 + Game.lvl("hitpoints") * 1.5)
	Game.note("feed")
	Company.tell("giants", "fed", n.mark)

# ---------------------------------------------------------------- sharing out
var _of := 0
func share() -> float: return _hurt / maxf(1.0, float(_boss.max_hp if is_instance_valid(_boss) else _of)) if is_instance_valid(_boss) or _of > 0 else 0.0

## One Big One for everybody in the room. Whoever is there first has it in their game.
func heard(f: Friend, what: String, v: Array) -> void:
	if what != "fed" and (int(v[0]) < 0 or int(v[0]) >= BIG.size()): return
	var k: String = BIG.keys()[int(v[0])] if what != "fed" else ""
	match what:
		"call": if not is_instance_valid(_boss) and _host == 0: call_out(k, true)
		"here":
			if _now != k: call_out(k, true)
			# Both at once: the lower number keeps theirs.
			if is_instance_valid(_boss):
				if Company.me < f.number: Company.tell("giants", "here", int(v[0])); return
				for n: Npc in Game.world.npcs.duplicate(): if (BIG.has(n.id) or n.id == "gi_helper") and not n.borrowed: Game.world.remove_npc(n)
				_boss = null; _team.clear()
			_host = f.number; _hurt = 0.0; _seen = 0; _fed = 0; _of = 0
		"down":
			if _host != f.number or _now != k or _of > 0: return
			_guest()
			_of = maxi(1, int(v[1]))
			_pay(DB.NPCS[k].name)
		"fed":
			for h: Dictionary in _team: if is_instance_valid(h.n) and h.n.mark == int(v[0]) and int(h.tired) > 0: h.tired = 0; h.n.say("Oh, that's BETTER.", 3.0)

## What there is to do when it is in a friend's game: keep count.
func _guest() -> void:
	if not Company.friends().has(_host):
		_host = 0
		_left = maxf(_left, 120.0)
		return
	for n: Npc in Game.world.npcs:
		if n.id != _now or not n.borrowed: continue
		_hurt = maxf(_hurt, maxi(n.mine, n.did))
		if n.dist(Game.player.tile) <= 10: _seen += 1

func killed(n: Npc) -> void:
	if n != _boss: return
	_hurt = maxf(_hurt, maxi(n.mine, n.did))
	_last = 0
	Hazard.clear()
	Company.tell("giants", "down", BIG.keys().find(_now), n.max_hp)
	_pay(n.def.name)

func _pay(name: String) -> void:
	var s := share() + _fed * 0.04
	for h: Dictionary in _team: if is_instance_valid(h.n): h.n.play("cheer", 1.5)
	if s < 0.015 and _seen < 60: Game.say("%s is down. You did not have much to do with it." % name, Color("#2050a0"))
	else:
		var sacks := 1 + (1 if s >= 0.12 else 0) + (1 if s >= 0.33 else 0)
		var bag := _now
		Game.say("%s is down! You did %d%% of it, and your share is %s." % [name, roundi(share() * 100.0), "a sack" if sacks == 1 else "%d sacks" % sacks], Color("#a02010"))
		for i in sacks: _sack(bag)
		var all: Dictionary = Game.flags.get("gi_met", {})
		all[bag] = int(all.get(bag, 0)) + 1
		Game.flags["gi_met"] = all
		Game.note("giant")
		Game.note("giantof", bag)
		if share() >= 0.33: Game.note("giantbig")
		if all.size() == BIG.size(): Game.note("giantall")
		Sfx.jingle("task_done")
	Game.world.later(12, _end)

## A sack is tied up on the spot, so it remembers what it came from.
func _sack(k: String) -> void:
	var l: Array = Game.flags.get("gi_sacks", [])
	l.append(k)
	Game.flags["gi_sacks"] = l
	Game.give("gi_sack")

func item_options(item: String) -> Array: return ["Open"] if item == "gi_sack" else (["Honk"] if item == "gi_hat" else [])
func item_act(item: String, slot: int, opt: String) -> bool:
	if item == "gi_hat" and opt == "Honk": Game.player.say("Honk.", 2.0); return true
	if item != "gi_sack" or opt != "Open": return false
	Game.remove_at(slot)
	var l: Array = Game.flags.get("gi_sacks", [])
	open_sack(l.pop_front() if not l.is_empty() else "gi_goose")
	Game.flags["gi_sacks"] = l
	return true

func open_sack(k: String) -> void:
	var lv := int(BIG[k].level)
	var a := clampi((lv - 25) / 19, 0, 5)
	var pool: Array = [["coins", 20 * lv, 60 * lv], ["coins", 20 * lv, 60 * lv], [["trout", "lobster", "swordfish", "shark", "shark", "shark"][a], 3, 8], [["grimy_mossleaf", "grimy_silverthyme", "grimy_emberroot", "grimy_dreamcap", "grimy_dreamcap", "grimy_frostbloom"][a], 2, 6],
		[["iron_bar", "steel_bar", "steel_bar", "cobalt_bar", "verdite_bar", "verdite_bar"][a], 2, 5], ["uncut_" + ["sapphire", "emerald", "emerald", "ruby", "diamond", "diamond"][a], 1, 3], [["mind_rune", "chaos_rune", "nature_rune", "law_rune", "death_rune", "death_rune"][a], 10 + a * 6, 30 + a * 14],
		[["oak_plank", "willow_plank", "maple_plank", "maple_plank", "yew_plank", "elder_plank"][a], 4, 10], ["big_bones", 4, 12], ["feather", 60, 200]]
	for i in 3: var q: Array = pool.pick_random(); Game.give(q[0], randi_range(int(q[1]), int(q[2])))
	Sfx.play("pickup")
	Game.note("open", "gi_sack")
	if randi_range(1, 14) == 1 and not Game.owns(BIG[k].keep): Game.give(BIG[k].keep); Game.say("At the bottom of the sack: %s!" % DB.item_name(BIG[k].keep).to_lower(), Color("#7f0000")); Sfx.jingle("rare_drop")
	if randi_range(1, 120) == 1 and not Game.owns("pet_barnacle"): Game.give("pet_barnacle"); Game.say("Something in the sack has hold of your finger.", Color("#7f0000"))

# ---------------------------------------------------------------- Nettie
func _ask() -> void:
	if _now != "":
		Game.hud.choose("%s, at %s. Do you want to be there now?" % [DB.NPCS[_now].name, BIG[_now].place], ["Yes. (Nettie knows somebody with a cart: 100 coins)", "I'll walk."], func(i: int) -> void: if i == 0: _cart())
		return
	var wait := flag("gi_last") + SOON - Game.clock if Game.flags.has("gi_last") else 0.0
	if wait > 0.0: Game.say("Nettie is having a sit down. She can look for another one in %d minutes." % ceili(wait / 60.0)); return
	var l := choices()
	Game.hud.pick("Which one shall Nettie wake up?", l.map(func(k: String) -> String: return "%s (level %d), %s" % [DB.NPCS[k].name, BIG[k].level, BIG[k].place]), func(i: int) -> void:
		Game.flags["gi_last"] = Game.clock
		call_out(l[i]))

func _cart() -> void:
	if _now == "": return
	if Game.player.under_attack_by != null: Game.say("Not in the middle of a fight."); return
	if not Game.remove_item("coins", 100): Game.say("You need 100 coins for the cart."); return
	var c := at(_now)
	var ring := Hazard.around(c, 7, true)
	var home := _room(c)
	ring = ring.filter(func(q: Vector2i) -> bool: return Game.world.paths.same_area(q, home))
	Actions.travel_fade(ring.pick_random() if not ring.is_empty() else home, "It is a very fast cart. You arrive slightly before your stomach does.")

func talk(t: Talk, who: String, _opt: String) -> bool:
	if who != "gi_nettie": return false
	await t.npc("OH! HELLO! ...Sorry. Hello. I do the shouting. When something big turns up, I tell people, and people come.")
	match await t.ask(["What sort of big?", "Is there one now?", "What do I get?", "Goodbye."]):
		0:
			await t.npc("A goose. A crab. A hog. A boiler with legs. There are six that I know of. They don't stay dead, they just stay down for a bit.")
			await t.npc("Never mind your level. They go easy on you if you're new. If you can't hit it, bring sandwiches: there's always somebody who needs one, and that counts.")
		1: t.leave(); _ask()
		2: await t.npc("A sack. More than one, if you do a lot of it. Everybody gets a share. That's the only rule, and I made it up, and nobody's argued, because I'd only shout.")
	return true

func gaffer() -> Array: return []
func shots(t: Node) -> void: await load("res://scripts/content/giants/checks.gd").shots(t, self)
func test(t: Node) -> void: await load("res://scripts/content/giants/checks.gd").run(t, self)
