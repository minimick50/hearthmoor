class_name Hunter
extends RefCounted
## Hunter: set a trap, wait for an animal to come near, then collect what you caught.

## How each trap works. lay: item set down anywhere. needs: items used at a marked site. models: ready, set or full, sprung.
const TRAPS := {
	"snare": {"name": "Bird snare", "lay": "bird_snare", "needs": {"bird_snare": 1}, "models": ["trap_snare", "trap_snare_full", "trap_snare_down"]},
	"box": {"name": "Box trap", "lay": "box_trap", "needs": {"box_trap": 1}, "models": ["trap_box", "trap_box_full", "trap_box_down"]},
	"log": {"name": "Deadfall", "tool": "knife", "needs": {"logs": 1}, "models": ["trap_log_set", "trap_log_full", "trap_log"]},
	"net": {"name": "Net trap", "needs": {"rope": 1, "net": 1}, "models": ["trap_net_set", "trap_net_full", "trap_net"]}}
## Animals: trap kind, level, XP and what you get. Butterflies are caught by hand.
static var PREY := {
	"finch": {"trap": "snare", "level": 1, "xp": 34.0, "loot": [["raw_bird", 1, 1], ["bones", 1, 1], ["feather", 5, 10]]},
	"heron": {"trap": "snare", "level": 9, "xp": 61.0, "loot": [["raw_bird", 1, 1], ["bones", 1, 1], ["feather", 10, 18]]},
	"wagtail": {"trap": "snare", "level": 19, "xp": 95.0, "loot": [["raw_bird", 1, 1], ["bones", 1, 1], ["feather", 15, 30]]},
	"emberwing": {"trap": "", "level": 15, "xp": 24.0, "loot": [["ember_wing", 1, 1]]}, "azurewing": {"trap": "", "level": 25, "xp": 34.0, "loot": [["azure_wing", 1, 1]]},
	"frostwing": {"trap": "", "level": 35, "xp": 44.0, "loot": [["frost_wing", 1, 1]]}, "duskwing": {"trap": "", "level": 45, "xp": 54.0, "loot": [["dusk_wing", 1, 1]]},
	"stoat": {"trap": "log", "level": 23, "xp": 128.0, "loot": [["stoat_fur", 1, 1], ["bones", 1, 1]]}, "badger": {"trap": "log", "level": 33, "xp": 168.0, "loot": [["badger_fur", 1, 1], ["bones", 1, 1]]}, "lynx": {"trap": "log", "level": 51, "xp": 240.0, "loot": [["lynx_fur", 1, 1], ["big_bones", 1, 1]]},
	"ferret": {"trap": "box", "level": 27, "xp": 115.0, "loot": [["ferret", 1, 1]]}, "grey_hopper": {"trap": "box", "level": 53, "xp": 198.0, "loot": [["grey_hopper", 1, 1]]}, "red_hopper": {"trap": "box", "level": 63, "xp": 265.0, "loot": [["red_hopper", 1, 1]]},
	"marsh_newt": {"trap": "net", "level": 29, "xp": 152.0, "loot": [["marsh_newt", 1, 1]]}, "ember_newt": {"trap": "net", "level": 59, "xp": 272.0, "loot": [["ember_newt", 1, 1]]}}
const RANGE := 7
const LIFE := 200

static func limit() -> int:
	var n := 1
	for l: int in [20, 40, 60, 80]: if Game.lvl("hunter") >= l: n += 1
	return n

static func active_traps() -> Array[WorldObject]:
	var l: Array[WorldObject] = []
	for o in Game.world.objects: if o.trap != "" : l.append(o)
	return l

static func gear() -> int:
	var t := 0
	for s: String in Game.equip: t += int(DB.items[Game.equip[s].id].equip.bonus.get("trap", 0))
	return t

static func chance(prey: String) -> float: return clampf(0.42 + (Game.cur("hunter") + gear() - int(PREY[prey].level)) * 0.011 + Knacks.percent("hunter") / 100.0, 0.25, 0.98 / Weather.help("trap")) * Weather.help("trap")

static func kind_of(o: WorldObject) -> String: return o.data.trap if o.id == "trap" else o.id.trim_prefix("trap_")

static func options(o: WorldObject) -> Array:
	match o.trap:
		"set": return ["Dismantle"]
		"full": return ["Check", "Reset"]
		"down": return ["Reset", "Dismantle"]
	return ["Set-trap"]

static func _logs() -> String:
	for l: String in DB.LOGS: if Game.has(l): return l
	return ""

static func _may_set(k: String) -> bool:
	if active_traps().size() >= limit():
		Game.say("You can only have %d trap%s set at your Trapping level." % [limit(), "" if limit() == 1 else "s"])
		return false
	var low := 99
	for p: String in PREY: if PREY[p].trap == k: low = mini(low, int(PREY[p].level))
	return Actions.need("hunter", low, "set a %s" % String(TRAPS[k].name).to_lower())

static func _save_list() -> void:
	Game.traps = []
	for o in active_traps(): Game.traps.append([kind_of(o), o.trap])

## Puts a snare or box trap down where the player stands.
static func lay(slot: int, k: String) -> void:
	var p: Player = Game.player
	var w: World = Game.world
	if Game.aboard: Game.say("There's nothing to catch out here."); return
	if w.object_at(p.tile) != null or w.map.flat[w.map.idx(p.tile.x, p.tile.y)] == 1 or w.in_depths or w.map.g(p.tile.x, p.tile.y) == MapData.T.DOCK: Game.say("You can't set a trap here. Try open ground."); return
	if not _may_set(k): return
	p.stop()
	var id: String = TRAPS[k].lay
	Game.say("You begin setting up the trap.")
	p.start("craft", 3, func() -> bool:
		if not Game.has(id) or w.object_at(p.tile) != null: return false
		Game.remove_item(id)
		var t := p.tile
		var o := w._add_object({"id": "trap", "x": t.x, "z": t.y, "rot": 0, "trap": k})
		arm(o)
		for s: Vector2i in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if w.can_step(t, s): p.travel([t + s]); break
		return false)

static func arm(o: WorldObject) -> void:
	o.trap = "set"
	o.trap_life = LIFE
	o.prey = ""
	o.set_model(TRAPS[kind_of(o)].models[0])
	Sfx.play("trap", 0.6)
	Game.event("trap")
	Game.note("trap", kind_of(o))
	_save_list()

## Setting a deadfall or net trap at one of the marked sites.
static func set_site(o: WorldObject) -> void:
	var k := kind_of(o)
	var p: Player = Game.player
	if o.trap != "": return
	if not _may_set(k): return
	if k == "log":
		if not Game.has_tool("knife"): Game.say("You need a knife to carve the trigger."); return
		if _logs() == "": Game.say("You need a log to build the deadfall."); return
	elif not Game.has("rope") or not Game.has("net"): Game.say("You need a rope and a small fishing net to set this trap."); return
	p.face_target = o
	p.start("craft", 3, func() -> bool:
		if o.trap != "": return false
		if k == "log":
			o.data["log"] = _logs()
			if o.data.log == "": return false
			Game.remove_item(o.data.log)
		else:
			if not Game.has("rope") or not Game.has("net"): return false
			Game.remove_item("rope"); Game.remove_item("net")
		arm(o)
		Game.say("You set the trap. Now step back and wait.")
		return false)

static func use(o: WorldObject, opt: String) -> void:
	var p: Player = Game.player
	# The trap may have changed while the player was walking to it.
	if o.trap == "" and opt != "Set-trap": Game.say("The trap is no longer there."); return
	if o.trap == "full" and opt == "Dismantle": opt = "Check"
	if o.trap != "full" and opt == "Check": Game.say("There is nothing in the trap."); return
	match opt:
		"Set-trap": set_site(o)
		"Dismantle":
			p.model.play("bend", 0.7)
			clear(o, true)
			Game.say("You take the trap apart.")
		"Check": check(o)
		"Reset":
			if o.trap == "full" and not check(o, true): return
			p.start("craft", 2, func() -> bool:
				if not is_instance_valid(o) or o.trap == "": return false
				arm(o)
				return false)

static func check(o: WorldObject, keep := false) -> bool:
	var q: Dictionary = PREY[o.prey]
	var slots := 0
	for l: Array in q.loot: if not (DB.stackable(l[0]) and Game.has(l[0])): slots += 1
	if Game.free_slots() < slots: Game.say("You need %d free space%s in your satchel to take your catch." % [slots, "" if slots == 1 else "s"]); return false
	Game.player.model.play("bend", 0.7)
	for l: Array in q.loot: Game.give(l[0], randi_range(l[1], l[2]))
	Game.add_xp("hunter", q.xp)
	Game.event("hunt")
	Game.note("hunt", o.prey)
	Sfx.play("pickup")
	Game.say("You've caught a %s!" % DB.NPCS[o.prey].name.to_lower())
	if keep: o.trap = "down"; o.prey = ""; o.trap_life = LIFE
	else: clear(o, true)
	return true

## Ends a trap. back: put it in the bag. Otherwise it is left on the ground.
static func clear(o: WorldObject, back: bool) -> void:
	var k := kind_of(o)
	var parts: Array = [o.data.get("log", "normal_logs")] if k == "log" else TRAPS[k].needs.keys()
	var spent := k == "log" and o.trap != "set"
	if not spent:
		for i: String in parts:
			if back: Game.give(i)
			else: Game.world.drop_item(i, 1, _by(o), 200)
	o.trap = ""
	o.prey = ""
	if o.id == "trap": Game.world.remove_object(o)
	else: o.set_model(TRAPS[k].models[2])
	_save_list()

static func _by(o: WorldObject) -> Vector2i:
	for d: Vector2i in [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1)]: if not Game.world.is_blocked(o.tile + d): return o.tile + d
	return o.tile

## Runs once a tick for every trap that is set.
static func tick(o: WorldObject) -> void:
	o.trap_life -= 1
	if o.trap_life <= 0:
		if o.trap == "full": Game.say("The %s in your trap has got away." % DB.NPCS[o.prey].name.to_lower())
		else: Game.say("Your %s has fallen over." % String(TRAPS[kind_of(o)].name).to_lower())
		clear(o, false)
		return
	if o.trap != "set" or randf() > 0.16: return
	var k := kind_of(o)
	for n: Npc in Game.world.npcs:
		if n.lure == o: return
	for n: Npc in Game.world.npcs:
		if n.dead or n.lure != null or not PREY.has(n.id) or PREY[n.id].trap != k or n.dist(o.tile) > RANGE: continue
		if Game.lvl("hunter") < int(PREY[n.id].level) or Game.world.find_path(n.tile, _by(o)).size() > RANGE * 2: continue
		n.lure = o
		n.lure_left = 30
		return

## Called when an animal reaches a trap.
static func arrive(n: Npc, o: WorldObject) -> void:
	n.lure = null
	if o.trap != "set": return
	Sfx.play("trap")
	if randf() < chance(n.id):
		o.trap = "full"
		o.prey = n.id
		o.trap_life = LIFE
		o.set_model(TRAPS[kind_of(o)].models[1])
		vanish(n)
	else:
		o.trap = "down"
		o.trap_life = LIFE
		o.set_model(TRAPS[kind_of(o)].models[2])
		Game.say("Your trap went off, but the %s got away." % n.def.name.to_lower())
	_save_list()

static func vanish(n: Npc) -> void:
	n.dead = true
	n.hidden_ticks = 3
	n.visible = false

static func net(n: Npc) -> void:
	var q: Dictionary = PREY[n.id]
	var p: Player = Game.player
	if not Actions.need("hunter", q.level, "catch this butterfly"): return
	if not Game.has_tool("butterfly_net"): Game.say("You need a butterfly net. Sable sells them at the Trapper's Camp."); return
	if not Game.has("butterfly_jar") and not q.get("shake", false): Game.say("You need an empty butterfly jar."); return
	if not Game.can_hold(q.loot[0][0]) and Game.count("butterfly_jar") > 1: Game.say("Your satchel is full."); return
	p.face_target = n
	p.model.hold("butterfly_net", "")
	p.model.play("slash", 0.6)
	p.busy = 2
	Game.world.later(2, p.refresh_gear)
	Sfx.play("bow", 0.4)
	if randf() < chance(n.id):
		# Moths are shaken, politely, and let go.
		if not q.get("shake", false): Game.remove_item("butterfly_jar")
		Game.give(q.loot[0][0], randi_range(int(q.loot[0][1]), int(q.loot[0][2])))
		Game.add_xp("hunter", q.xp)
		Game.event("hunt")
		Game.note("hunt", n.id)
		Game.say("You catch the %s%s" % [n.def.name.to_lower(), " and put it in a jar." if not q.get("shake", false) else ", shake it over your satchel, and let it go. It gives you a look."])
		vanish(n)
	else: Game.say("The %s flutters out of reach." % n.def.name.to_lower())

static func release(slot: int, id: String) -> void:
	if Game.player.eat_cd > 0: return
	Game.player.eat_cd = 3
	Game.inv[slot] = null
	Game.inv_changed.emit()
	Game.give("butterfly_jar")
	Game.world.burst(Game.player.position + Vector3(0, 1.5, 0), Color(DB.items[id].get("col2", "#ffffff")))
	match id:
		"ember_wing": Game.boost("attack", 3 + Game.lvl("attack") / 8); Game.boost("strength", 3 + Game.lvl("strength") / 8)
		"azure_wing": Game.boost("defence", 3 + Game.lvl("defence") / 7)
		"frost_wing": Game.boost("magic", 3 + Game.lvl("magic") / 8)
		"dusk_wing": Game.heal(4 + Game.max_hp() / 7)
	Sfx.play("prayer", 0.5)
	Game.say("You open the jar. The butterfly circles you once and is gone.")

## Traps left out when the game was closed go back to the bank.
static func bring_home() -> void:
	if Game.traps.is_empty(): return
	for t: Array in Game.traps:
		if t[0] == "log": continue
		for i: String in TRAPS[t[0]].needs: Game.bank_add(i, 1)
	Game.traps = []
	Game.say("The traps you left out have been put in your bank.")
