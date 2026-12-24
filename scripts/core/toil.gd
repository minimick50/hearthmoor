class_name Toil
extends RefCounted
## Felling trees and splitting rocks. Every blow takes a bit more off, and when enough has gone the tree comes down, or the rock falls open, and everything in it
## is yours at once. Nothing is locked: anybody can have a go at anything. The level of a tree is where it stops being hard work, and below that it goes slower and slower.
## Just before a tree goes, and half way through a rock, the ring closes (see Stroke). Whoever catches that one gets a clean fall, or opens the crack.

const LONGEST := 12.0    # minutes. Past this there is no point in starting
const SOFT := 8.0        # every so many levels short halves what a blow does
const CLEAN := 1         # logs more for a clean fall
const CRACK := 0.5       # of a lump, for hitting the crack

## What the ring that is open now is for: nothing much, or the one that counts.
static var big := false
static var _said := 0

## Everything there is to know about a job: what comes out, how many, how hard it is.
static func tree(o: WorldObject) -> Dictionary:
	var t: Dictionary = DB.TREES[o.def["as"]]
	return {"act": "chop", "skill": "woodcutting", "tool": "axe", "level": int(t.level), "hard": float(t.hard), "xp": float(t.xp), "item": t.log, "n": int(t.logs), "back": int(t.respawn), "easy": 0, "name": o.display_name().to_lower()}

static func rock(o: WorldObject) -> Dictionary:
	var r: Dictionary = DB.ROCKS[o.id.substr(5)]
	var x := float(r.xp) * (1.0 + maxi(0, Game.lvl("mining") - 40) * float(r.get("grows", 0.0)))
	return {"act": "mine", "skill": "mining", "tool": "pickaxe", "level": int(r.level), "hard": float(r.hard), "xp": x, "item": r.ore, "n": int(r.get("lumps", 0)), "back": int(r.respawn), "easy": 0, "with": r.get("with", ""), "name": o.display_name().to_lower()}

## How much of a log or a lump comes away with each blow.
static func power(s: Dictionary, tool: int) -> float:
	var lv := Game.cur(s.skill)
	var p := clampf((lv + Crowd.company(s.act) + tool * 8 + 25 + int(s.easy)) / (70.0 * float(s.hard)), 0.0, 0.95)
	if s.act == "mine": p *= Weather.help("dig")
	return p * pow(0.5, maxf(0.0, float(s.level) - lv) / SOFT)

static func every(s: Dictionary, tool: int) -> int: return 4 if s.act == "chop" else [5, 4, 4, 3, 3, 3, 3][tool]

## Minutes from the first blow to the last.
static func minutes(s: Dictionary, tool: int) -> float: return maxi(1, int(s.n)) / maxf(0.00001, power(s, tool)) * every(s, tool) * DB.TICK / 60.0

static func how_long(m: float) -> String:
	if m < 0.4: return "a few moments"
	if m < 0.8: return "half a minute"
	if m < 1.5: return "a minute"
	return "%d minutes" % roundi(m)

static func begin(o: WorldObject, s: Dictionary) -> void:
	var tool := Game.best_tool(s.tool, s.skill)
	if tool < 0: Game.say("You need %s for that." % ("an axe" if s.tool == "axe" else "a pickaxe")); return
	# Gem rocks do not say beforehand what will come out.
	if not Game.room_for(s.item if s.item != "" else "uncut_ruby"): Game.no_room("Your satchel won't take another %s." % ("log" if s.act == "chop" else "lump")); return
	var m := minutes(s, tool)
	if m > LONGEST:
		Game.say("You give the %s a knock. It doesn't notice. Come back when you're nearer level %d %s." % [s.name, s.level, DB.skill_name(s.skill)])
		Game.player.play("bend", 0.5)
		return
	if o.work > 0.0: Game.say("You carry on where you left off.")
	elif Game.lvl(s.skill) < int(s.level): Game.say("It's a lot of %s for you. About %s of it." % ["tree" if s.act == "chop" else "rock", how_long(m)])
	else: Game.say("You set to work on the tree." if s.act == "chop" else "You start on the rock.")
	var p: Player = Game.player
	p.model.hold(DB.TOOLS[tool] + "_" + s.tool, "")
	p.face_target = o
	big = false
	p.start(s.act, every(s, tool), func() -> bool: return _blow(o, s, tool))

static func _blow(o: WorldObject, s: Dictionary, tool: int) -> bool:
	if o.depleted:
		# Somebody else finished it. Whatever was done here still counts.
		if roundi(o.work) > 0: _out(o, s, mini(roundi(o.work), int(s.n)), false)
		o.work = 0.0
		return Actions._end_gather()
	Sfx.play(s.act, 0.8 if s.act == "chop" else 0.6)
	var w := power(s, tool) * randf_range(0.6, 1.4)
	if int(s.n) <= 0: return _steady(o, s, w)
	var clean := false
	if _hit:
		_hit = false
		if s.act == "chop": clean = true; w = float(s.n)
		else: w += CRACK; Game.say("It splits along the crack.")
	w = minf(w, float(s.n) - o.work)
	Game.add_xp(s.skill, float(s.xp) * w)
	var was := o.work
	o.work += w
	if o.work >= float(s.n) - 0.001: return _down(o, s, clean)
	_ring(o, s, was, power(s, tool))
	return true

## The blow that counts: the last but one for a tree, and half way for a rock. Small trees go too quickly to have one.
static var _hit := false
static func _ring(o: WorldObject, s: Dictionary, was: float, p: float) -> void:
	var at := float(s.n) - 1.6 * p if s.act == "chop" else float(s.n) * 0.5
	if p * 3.0 > float(s.n) or was >= at or o.work < at or not Stroke.working(): return
	big = true
	Stroke.left = Stroke.OPEN
	Sfx.play("door" if s.act == "chop" else "mine", 0.6)
	if _said < 2:
		_said += 1
		Game.say("It's going! Catch this one for a clean fall." if s.act == "chop" else "There's a crack in it. Catch this one, and hit it there.", Color("#7f0000"))

## Told by Stroke that the ring was caught.
static func struck() -> void: _hit = big; big = false

## Everything that was in it, all at once.
static func _down(o: WorldObject, s: Dictionary, clean: bool) -> bool:
	if s.has("done"): s.done.call()
	else:
		topple(o, s.act)
		o.deplete(int(s.back))
	o.work = 0.0
	_out(o, s, int(s.n) + (CLEAN if clean else 0), clean)
	return Actions._end_gather()

static func _out(o: WorldObject, s: Dictionary, n: int, clean: bool) -> void:
	var got := {}
	var lost := 0
	for i in n:
		var what: String = _what(s)
		if Game.room_for(what): Game.gather(what); got[what] = int(got.get(what, 0)) + 1
		else: Game.world.drop_item(what, 1, Game.player.tile, 300, true); lost += 1
		Game.event(s.act)
		Game.note(s.act, what)
	var extra: String = s.get("with", "")
	if extra != "" and randf() < 0.2 and Game.room_for(extra): Game.gather(extra); got[extra] = int(got.get(extra, 0)) + 1
	var l: Array = []
	for i: String in got: l.append(Count.items(i, got[i]))
	var things: String = ", ".join(l.slice(0, -1)) + (" and " if l.size() > 1 else "") + (l[-1] if not l.is_empty() else "")
	Game.say("%s %s%s." % [("A clean fall!" if clean else "Down it comes.") if s.act == "chop" else "The rock falls open.", things.left(1).to_upper() + things.substr(1), "" if lost == 0 else (", and %d on the ground" % lost)] if things != "" else "There's no room for any of it, so it's on the ground.")
	if s.act == "mine" and randf() < 0.004 * n:
		Game.give("uncut_" + String(["sapphire", "emerald", "ruby"].pick_random()))
		Game.say("Something bright rolls out of the rubble!", Color("#7f0000"))

static func _what(s: Dictionary) -> String: return s.item if s.item != "" else "uncut_" + String(["sapphire", "sapphire", "sapphire", "emerald", "emerald", "ruby", "diamond"].pick_random())

## Some rock has no end to it: motestone, and the wash at the lucky dirt. It comes away a lump at a time.
static func _steady(o: WorldObject, s: Dictionary, w: float) -> bool:
	o.work += w
	while o.work >= 1.0:
		o.work -= 1.0
		var what: String = _what(s)
		Game.gather(what)
		Game.say("Some %s comes loose." % Count.thing(what))
		Game.add_xp(s.skill, float(s.xp))
		Game.event(s.act)
		Game.note(s.act, what)
		if not Game.room_for(what): Game.no_room("Your satchel won't take another lump."); return Actions._end_gather()
	return true

static func look(o: WorldObject) -> void:
	var s := rock(o)
	var tool := maxi(0, Game.best_tool("pickaxe", "mining"))
	var m := minutes(s, tool)
	var what := Count.thing(s.item) if s.item != "" else "gems"
	Game.say("There's %s in this%s. %s" % [what, ", and no end of it" if int(s.n) == 0 else "", "It'd take you about %s." % how_long(m) if m <= LONGEST else "It's far too much rock for you yet. Try nearer level %d." % s.level])

# ---------------------------------------------------------------- what it looks like
## A tree goes over, away from whoever cut it. Its stump is already there.
static func topple(o: WorldObject, act: String) -> void:
	if DisplayServer.get_name() == "headless" or not o.is_awake(): return
	if act == "mine":
		Fx.impact(Game.world, o.position + Vector3(0, 0.5, 0), o.position, "earth")
		return
	var pivot := Node3D.new()
	Game.world.add_child(pivot)
	pivot.position = o.position
	var body := MeshInstance3D.new()
	body.mesh = o.mi.mesh
	pivot.add_child(body)
	body.basis = o.basis * o.mi.basis
	var way := o.position - Game.player.position
	way.y = 0.0
	way = Vector3.BACK if way.length() < 0.1 else way.normalized()
	var axis := Vector3.UP.cross(way).normalized()
	var t := pivot.create_tween()
	t.tween_method(func(a: float) -> void: pivot.basis = Basis(axis, a), 0.0, deg_to_rad(84.0), 0.95).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(func() -> void: Sfx.play("bury", 0.9); Game.world.burst(o.position + way * 1.6 + Vector3(0, 0.3, 0), Color("#9a7a4a"), 14))
	t.tween_property(pivot, "position:y", pivot.position.y - 1.6, 0.7).set_delay(0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(pivot.queue_free)
