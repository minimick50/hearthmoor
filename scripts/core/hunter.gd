class_name Hunter
extends RefCounted
## Coaxing. Nobody has ever caught an animal on the moor, and nobody has had to. You put out something that it likes, sit down, and are not a bother.
## It comes and has a look, and when it has finished it leaves you something. The more often one kind has been to see you, the better it knows you.

## What there is to offer. lay: carried, and put down anywhere. needs: used up at a place that is there already. models: ready, with a visitor, knocked over or put away.
const TRAPS := {
	"snare": {"name": "Bird table", "lay": "bird_snare", "needs": {"bird_snare": 1}, "models": ["trap_snare", "trap_snare_full", "trap_snare_down"], "over": "tipped over"},
	"box": {"name": "Hat box", "lay": "box_trap", "needs": {"box_trap": 1}, "models": ["trap_box", "trap_box_full", "trap_box_down"], "over": "rolled over"},
	"log": {"name": "Warm stove", "tool": "tinderbox", "needs": {"logs": 1}, "models": ["trap_log_set", "trap_log_full", "trap_log"], "over": "gone out"},
	"net": {"name": "Warm bath", "needs": {"bucket_water": 1}, "models": ["trap_net_set", "trap_net_full", "trap_net"], "over": "gone cold"}}
## Animals: what each comes to, level, XP and what it leaves behind. Butterflies come to a flower.
static var PREY := {
	"finch": {"trap": "snare", "level": 1, "xp": 36.0, "loot": [["raw_bird", 1, 1], ["feather", 5, 10]]},
	"heron": {"trap": "snare", "level": 8, "xp": 64.0, "loot": [["raw_bird", 1, 2], ["feather", 10, 18]]},
	"wagtail": {"trap": "snare", "level": 16, "xp": 98.0, "loot": [["raw_bird", 1, 2], ["feather", 15, 30]]},
	"emberwing": {"trap": "", "level": 12, "xp": 24.0, "loot": [["ember_wing", 1, 1]]}, "azurewing": {"trap": "", "level": 22, "xp": 36.0, "loot": [["azure_wing", 1, 1]]},
	"frostwing": {"trap": "", "level": 32, "xp": 46.0, "loot": [["frost_wing", 1, 1]]}, "duskwing": {"trap": "", "level": 42, "xp": 56.0, "loot": [["dusk_wing", 1, 1]]},
	"stoat": {"trap": "log", "level": 20, "xp": 134.0, "loot": [["stoat_fur", 1, 1]]}, "badger": {"trap": "log", "level": 30, "xp": 174.0, "loot": [["badger_fur", 1, 1]]}, "lynx": {"trap": "log", "level": 48, "xp": 250.0, "loot": [["lynx_fur", 1, 1]]},
	"ferret": {"trap": "box", "level": 24, "xp": 120.0, "loot": [["ferret", 1, 1]]}, "grey_hopper": {"trap": "box", "level": 50, "xp": 206.0, "loot": [["grey_hopper", 1, 1]]}, "red_hopper": {"trap": "box", "level": 60, "xp": 276.0, "loot": [["red_hopper", 1, 1]]},
	"marsh_newt": {"trap": "net", "level": 26, "xp": 158.0, "loot": [["marsh_newt", 1, 1]]}, "ember_newt": {"trap": "net", "level": 56, "xp": 282.0, "loot": [["ember_newt", 1, 1]]}}
## What each of them would cross a field for. Put it out, and the next one to come is more likely to stay.
const LIKES := {"finch": "wheat", "heron": "raw_sardine", "wagtail": "fishing_bait", "parrot": "strawberry", "stoat": "egg", "badger": "strawberry", "lynx": "raw_salmon", "dapplecat": "raw_tuna", "jerboa": "wheat", "la_badger": "cake",
	"ferret": "raw_beef", "grey_hopper": "onion", "red_hopper": "onion", "snow_hare": "cabbage", "la_hare": "cabbage", "glider": "coconut", "glass_beetle_small": "sapphire",
	"marsh_newt": "fishing_bait", "ember_newt": "coal", "basking_skink": "strawberry", "paint_newt": "fishing_bait"}
## How well one kind knows you, from how often it has been: [visits, what that is called].
const KNOWS := [[0, "shy of you"], [5, "used to you"], [25, "glad to see you"], [100, "a friend of yours"], [300, "family"]]
const RANGE := 7
const LIFE := 200
## Sitting still: after this many ticks of doing nothing, this close, animals stop minding you.
const STILL := 5
const NEAR := 9

static func limit() -> int:
	var n := 2
	for l: int in [25, 50, 75]: if Game.lvl("hunter") >= l: n += 1
	return n

const PLACES := ["trap", "trap_log", "trap_net"]
static func active_traps() -> Array[WorldObject]:
	var l: Array[WorldObject] = []
	for id: String in PLACES: for o: WorldObject in Game.world.of(id): if o.trap != "": l.append(o)
	return l

static func gear() -> int:
	var t := 0
	for s: String in Game.equip: t += int(DB.items[Game.equip[s].id].equip.bonus.get("trap", 0))
	return t

# ---------------------------------------------------------------- knowing each other
static func visits(prey: String) -> int: return int(Game.record.get("hunt", {}).get(prey, 0))
static func knows(prey: String) -> int:
	var k := 0
	for i in KNOWS.size(): if visits(prey) >= int(KNOWS[i][0]): k = i
	return k

## Nobody comes near somebody who is stamping about.
static func settled(o: WorldObject) -> bool:
	var p: Player = Game.player
	return p.idle_ticks >= STILL and p.dist(o.tile) <= NEAR

static func waiting(t: Vector2i) -> bool: return active_traps().any(func(o: WorldObject) -> bool: return o.trap == "set" and o.dist(t) <= NEAR)

static func chance(prey: String) -> float: return clampf(0.40 + knows(prey) * 0.03 + (Game.cur("hunter") + gear() - int(PREY[prey].level)) * 0.011 + Knacks.percent("hunter") / 100.0, 0.25, 0.98 / Weather.help("trap")) * Weather.help("trap")

static func kind_of(o: WorldObject) -> String: return o.data.trap if o.id == "trap" else o.id.trim_prefix("trap_")

static func options(o: WorldObject) -> Array:
	match o.trap:
		"set": return ["Pack-up"] if o.data.get("treat", "") != "" or treat_for(o) == "" else ["Put-out-a-treat", "Pack-up"]
		"full": return ["Greet", "Set-out-again"]
		"down": return ["Set-out-again", "Pack-up"]
	return ["Make-ready"]

static func _logs() -> String:
	for l: String in DB.LOGS: if Game.has(l): return l
	return ""

static func _may_set(k: String) -> bool:
	if active_traps().size() >= limit():
		Game.say("You can only keep an eye on %d of these at once. (%d of %d)" % [limit(), active_traps().size(), limit()])
		return false
	var low := 99
	for p: String in PREY: if PREY[p].trap == k: low = mini(low, int(PREY[p].level))
	return Actions.need("hunter", low, {"snare": "put out a bird table", "box": "leave a hat box about", "log": "get one of these going", "net": "run a bath for somebody"}[k])

static func _save_list() -> void:
	Game.traps = []
	for o in active_traps(): Game.traps.append([kind_of(o), o.trap])

## Puts a bird table or a hat box down where the player stands.
static func lay(slot: int, k: String) -> void:
	var p: Player = Game.player
	var w: World = Game.world
	if Game.aboard: Game.say("There's nobody out here to see it."); return
	if w.object_at(p.tile) != null or w.map.flat[w.map.idx(p.tile.x, p.tile.y)] == 1 or w.in_depths or w.map.g(p.tile.x, p.tile.y) == MapData.T.DOCK: Game.say("Nobody would come to it here. Try open ground."); return
	if not _may_set(k): return
	p.stop()
	var id: String = TRAPS[k].lay
	Game.say("You scatter some seed, and straighten the roof." if k == "snare" else "You leave the lid a little bit open. That's the whole secret.")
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
	o.data["treat"] = ""
	o.set_model(TRAPS[kind_of(o)].models[0])
	Sfx.play("trap", 0.6)
	Game.event("trap")
	Game.note("trap", kind_of(o))
	_save_list()

## Lighting a stove, or running a bath, at one of the places that have one.
static func set_site(o: WorldObject) -> void:
	var k := kind_of(o)
	var p: Player = Game.player
	if o.trap != "": return
	if not _may_set(k): return
	if k == "log":
		if not Game.has_tool("tinderbox"): Game.say("You need a tinderbox to light it."); return
		if _logs() == "": Game.say("It's cold. You need a log to put in it."); return
	elif not Game.has("bucket_water"): Game.say("It's empty. You need a bucket of water. It'll warm up by itself, somehow."); return
	p.face_target = o
	p.start("craft", 3, func() -> bool:
		if o.trap != "": return false
		if k == "log":
			o.data["log"] = _logs()
			if o.data.log == "": return false
			Game.remove_item(o.data.log)
		else:
			if not Game.has("bucket_water"): return false
			Game.remove_item("bucket_water"); Game.give("bucket")
		arm(o)
		Game.say("It's going nicely. Now go and sit down somewhere, and look at something else." if k == "log" else "You test it with an elbow. Now go and sit down somewhere, and look at something else.")
		return false)

# ---------------------------------------------------------------- treats
## Something in the satchel that somebody close by would like, or "".
static func treat_for(o: WorldObject) -> String:
	for n: Npc in Game.world.npcs:
		if not n.dead and LIKES.has(n.id) and PREY[n.id].trap == kind_of(o) and n.dist(o.tile) <= RANGE + 2 and Game.has(LIKES[n.id]): return LIKES[n.id]
	return ""
static func treat(o: WorldObject, id := "") -> void:
	if o.trap != "set": Game.say("Get it ready first."); return
	if o.data.get("treat", "") != "": Game.say("There's already %s on it." % Count.items(o.data.treat, 1)); return
	if id == "": id = treat_for(o)
	if id == "": Game.say("You've got nothing that anybody round here would cross a field for."); return
	var who := PREY.keys().filter(func(q: String) -> bool: return LIKES.get(q, "") == id and PREY[q].trap == kind_of(o))
	if who.is_empty(): Game.say("You hold it up. Nobody looks round."); return
	Game.remove_item(id)
	o.data["treat"] = id
	Game.player.model.play("bend", 0.7)
	Sfx.play("pickup")
	Game.say("You put out %s, and look the other way." % Count.items(id, 1))
	Game.note("treat", id)

static func use(o: WorldObject, opt: String) -> void:
	var p: Player = Game.player
	# It may have changed while the player was walking to it.
	if o.trap == "" and opt != "Make-ready": Game.say("It isn't there any more."); return
	if o.trap == "full" and opt == "Pack-up": opt = "Greet"
	if o.trap != "full" and opt == "Greet": Game.say("There's nobody in it."); return
	match opt:
		"Make-ready": set_site(o)
		"Put-out-a-treat": treat(o)
		"Pack-up":
			p.model.play("bend", 0.7)
			clear(o, true)
			Game.say("You pack it up.")
		"Greet": check(o)
		"Set-out-again":
			if o.trap == "full" and not check(o, true): return
			p.start("craft", 2, func() -> bool:
				if not is_instance_valid(o) or o.trap == "": return false
				arm(o)
				return false)

const THANKS := {"snare": ["The %s bows, once, and goes.", "The %s has finished. It's left the plate tidy."], "box": ["The %s gets out of the box, turns round, and gets back in. Then it goes.", "The %s was never in the box. That's its story."],
	"log": ["The %s stretches, one leg at a time. You brush the rug.", "The %s yawns at you. It's got a great many teeth, and it's very relaxed."], "net": ["The %s gets out by the tap end, and doesn't dry itself.", "The %s has had the bath. You can have the water."]}
static func check(o: WorldObject, keep := false) -> bool:
	var q: Dictionary = PREY[o.prey]
	var slots := 0
	for l: Array in q.loot: if not (DB.stackable(l[0]) and Game.has(l[0])): slots += 1
	if Game.free_slots() < slots: Game.no_room("It would leave you something, but you've nowhere to put it."); return false
	Game.player.model.play("bend", 0.7)
	# Friends bring more than they need to.
	var twice := randf() < knows(o.prey) * 0.04
	for l: Array in q.loot: Game.give(l[0], randi_range(l[1], l[2]) * (2 if twice else 1))
	var was := knows(o.prey)
	Game.add_xp("hunter", q.xp)
	Game.event("hunt")
	Game.note("hunt", o.prey)
	Sfx.play("pickup")
	var called := Count.beast(o.prey)
	Game.say(THANKS[q.trap][randi() % 2] % called + (" It's brought twice what it had to." if twice else ""))
	if knows(o.prey) > was: Game.say("%s: %s." % [String(DB.NPCS[o.prey].name), KNOWS[knows(o.prey)][1]], Color("#7f0000")); Sfx.play("quest", 0.6)
	if keep: o.trap = "down"; o.prey = ""; o.trap_life = LIFE
	else: clear(o, true)
	return true

## Puts everything away. back: into the satchel. Otherwise it is left on the ground.
static func clear(o: WorldObject, back: bool) -> void:
	var k := kind_of(o)
	# A log that has burned and a bath that has been had are gone.
	if o.id == "trap":
		for i: String in TRAPS[k].needs:
			if back: Game.give(i)
			else: Game.world.drop_item(i, 1, _by(o), 200)
	elif k == "log" and o.trap == "set" and back: Game.give(o.data.get("log", "normal_logs"))
	o.trap = ""
	o.prey = ""
	o.data["treat"] = ""
	if o.id == "trap": Game.world.remove_object(o)
	else: o.set_model(TRAPS[k].models[2])
	_save_list()

static func _by(o: WorldObject) -> Vector2i:
	for d: Vector2i in [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1)]: if not Game.world.is_blocked(o.tile + d): return o.tile + d
	return o.tile

## Runs once a tick for everything that is out.
static func tick(o: WorldObject) -> void:
	o.trap_life -= 1
	if o.trap_life <= 0:
		if o.trap == "full": Game.say("The %s couldn't wait for you any longer." % Count.beast(o.prey))
		else: Game.say("Your %s has %s." % [String(TRAPS[kind_of(o)].name).to_lower(), TRAPS[kind_of(o)].over])
		clear(o, false)
		return
	if o.trap != "set" or randf() > (0.24 if settled(o) else 0.13): return
	var k := kind_of(o)
	for n: Npc in Game.world.about():
		if n.lure == o: return
	for n: Npc in Game.world.about():
		if n.dead or n.lure != null or not PREY.has(n.id) or PREY[n.id].trap != k or n.dist(o.tile) > RANGE: continue
		if Game.lvl("hunter") < int(PREY[n.id].level) or Game.world.find_path(n.tile, _by(o)).size() > RANGE * 2: continue
		n.lure = o
		n.lure_left = 30
		return

## Called when an animal has come over to look.
static func arrive(n: Npc, o: WorldObject) -> void:
	n.lure = null
	if o.trap != "set": return
	Sfx.play("trap")
	var liked: bool = LIKES.get(n.id, "") == o.data.get("treat", "") and o.data.get("treat", "") != ""
	if randf() < minf(0.98, chance(n.id) + (0.30 if liked else 0.0)):
		o.trap = "full"
		o.prey = n.id
		o.trap_life = LIFE
		o.set_model(TRAPS[kind_of(o)].models[1])
		vanish(n)
	else:
		o.trap = "down"
		o.trap_life = LIFE
		o.set_model(TRAPS[kind_of(o)].models[2])
		Game.say("The %s had a look, thought better of it, and left. Your %s has %s." % [Count.beast(n.id), String(TRAPS[kind_of(o)].name).to_lower(), TRAPS[kind_of(o)].over])
	_save_list()

static func vanish(n: Npc) -> void:
	n.dead = true
	n.hidden_ticks = 3
	n.visible = false

## Holding out a flower to a butterfly.
static func net(n: Npc) -> void:
	var q: Dictionary = PREY[n.id]
	var p: Player = Game.player
	if not Actions.need("hunter", q.level, "be taken for a flower by this one"): return
	if not Game.has_tool("butterfly_net"): Game.say("You need a flower on a stick to hold out. Sable sells them, at Sable's Camp."); return
	if not Game.has("butterfly_jar") and not q.get("shake", false): Game.say("You need an empty jam jar for it to ride in."); return
	if not Game.can_hold(q.loot[0][0]) and Game.count("butterfly_jar") > 1: Game.no_room(); return
	p.face_target = n
	p.model.hold("butterfly_net", "")
	p.model.play("bend", 0.6)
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
		Game.say("The %s sits down on the flower%s" % [Count.beast(n.id), ". You walk it, very slowly, into the jar. It'll come along for a bit." if not q.get("shake", false) else ". You shake it over your satchel, and it goes. It gives you a look."])
		vanish(n)
	else: Game.say("The %s looks at the flower, and then at you, and goes to find another one." % Count.beast(n.id))

static func release(slot: int, id: String) -> void:
	if Game.player.eat_cd > 0: return
	Game.player.eat_cd = 3
	Game.inv[slot] = null
	Game.inv_changed.emit()
	Game.give("butterfly_jar")
	Game.world.burst(Game.player.position + Vector3(0, 1.5, 0), Color(DB.items[id].get("col2", "#ffffff")))
	match id:
		"ember_wing": Game.boost("firemaking", 3 + Game.lvl("firemaking") / 12); Game.boost("strength", 3 + Game.lvl("strength") / 8)
		"azure_wing": Game.boost("agility", 3 + Game.lvl("agility") / 12); Game.boost("defence", 3 + Game.lvl("defence") / 8)
		"frost_wing": Game.boost("fishing", 3 + Game.lvl("fishing") / 12); Game.boost("magic", 3 + Game.lvl("magic") / 8)
		"dusk_wing": Game.heal(4 + Game.max_hp() / 7); Game.boost("thieving", 3 + Game.lvl("thieving") / 12)
	Sfx.play("prayer", 0.5)
	Game.say("You take the lid off. It sits on your ear for a moment, and then it's gone.")

## What was left out when the game was closed goes back to the bank.
static func bring_home() -> void:
	if Game.traps.is_empty(): return
	var any := false
	for t: Array in Game.traps:
		if t[0] in ["log", "net"]: continue
		any = true
		for i: String in TRAPS[t[0]].needs: Game.bank_add(i, 1)
	Game.traps = []
	if any: Game.say("Somebody has brought in what you left out for the animals. It's in Left Luggage.")
