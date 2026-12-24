class_name Pockets
extends RefCounted
## Somebody else's pockets. A hand goes in, and it goes deeper for as long as you leave it there. The deeper it is, the better the things that it finds, and
## the likelier it is that somebody notices. Take it out in time and it is all yours. If they notice first, it all goes back.

const EACH := 3             # ticks for each bit deeper
const SETTLE := 5           # ticks until they have stopped patting themselves down
const WARY := 30            # and until they have forgotten about it, if they noticed
const DEPTH := ["A hand in", "Up to the wrist", "Past the hankies", "Up to the elbow", "There's a lining", "There's a second lining", "It's bigger in here than it looks", "There's somebody else's hand in here"]
const NOTICED := ["Hands off!", "Thief! Over here!", "I felt that.", "That's MY hand. No, that one is.", "Were you looking for something?"]

static var _who: Npc
static var _deep := 0
static var _haul := {}
static var _fn := Callable()
static var _shy := {}
static var _taught := 0

static func busy_with(n: Npc) -> bool: return _who == n and _fn.is_valid()

## The chance that somebody notices, on the way to being this deep.
static func risk(d: Dictionary, deep: int) -> float:
	var good := clampf(0.6 + (Game.cur("thieving") - int(d.level)) * 0.008 + Knacks.percent("thieving") / 100.0, 0.0, 0.97)
	return clampf((1.0 - good) * (0.35 + 0.30 * deep) / Combat.prayer_mult("steady") / Weather.help("steal"), 0.01, 0.95)

static func pick(n: Npc) -> void:
	var p: Player = Game.player
	if _fn.is_valid():
		finish(true)
		return
	var d: Dictionary = DB.PICKPOCKET[n.id]
	if not Actions.need("thieving", d.level, "pick this pocket"): return
	var until := int(_shy.get(n.get_instance_id(), 0))
	if Game.ticks < until: Game.say("%s is still patting every pocket. Give it a moment." % n.def.name if until - Game.ticks <= SETTLE else "%s is watching your hands. Try somebody else for now." % n.def.name); return
	if Game.free_slots() == 0: Game.no_room(); return
	_who = n
	_deep = 0
	_haul = {}
	p.face_target = n
	if int(Game.flags.get("pockets", 0)) < 3:
		Game.flags["pockets"] = int(Game.flags.get("pockets", 0)) + 1
		Game.say("The deeper you go, the better it gets, and the sooner they'll notice. Click them again, or walk off, to keep what you've got.", Color("#7f0000"))
	_fn = func() -> bool: return _deeper(d)
	p.start("steal", EACH, _fn, 2)

static func _deeper(d: Dictionary) -> bool:
	var p: Player = Game.player
	if not is_instance_valid(_who) or _who.dead or _who.dist(p.tile) > 1: finish(true); return false
	if randf() < risk(d, _deep):
		if Charms.worn("tr_amulet_hush") and randf() < 0.6 and Charms.use("tr_amulet_hush"): Game.say("They look straight at you, and see somebody else."); return true
		finish(false)
		return false
	var l: Array = d.loot.pick_random()
	var more := 1.0 + 0.4 * _deep
	_haul[l[0]] = int(_haul.get(l[0], 0)) + maxi(1, Combat.lucky(randi_range(l[1], l[2]) * (more if DB.stackable(l[0]) else 1.0)))
	Game.add_xp("thieving", float(d.xp) * (0.85 + 0.15 * _deep))
	Game.hud.overlay.shout(p, DEPTH[mini(_deep, DEPTH.size() - 1)], Color("#ffe39a"))
	Sfx.play("steal", 0.6)
	_deep += 1
	return true

## The hand comes out, with everything in it or with nothing.
static func finish(kept: bool) -> void:
	var p: Player = Game.player
	var n := _who
	var mine := _fn
	_fn = Callable()
	_who = null
	if p.activity == mine: p.stop_activity()
	if is_instance_valid(n): _shy[n.get_instance_id()] = Game.ticks + (SETTLE if kept else WARY)
	if not kept:
		if is_instance_valid(n):
			n.say(NOTICED.pick_random())
			n.face_target = p
			n.play("shake", 0.8)
		p.model.play("shrug", 0.9)
		Sfx.play("block")
		Game.say("You're noticed. %s" % ("It all goes back, with a smile." if not _haul.is_empty() else "You were only admiring the stitching."))
		_haul = {}
		return
	if _haul.is_empty(): return
	var got: Array = []
	for i: String in _haul: Game.give(i, _haul[i]); got.append(Count.items(i, _haul[i]))
	_haul = {}
	Game.say("You come away with %s." % (got[0] if got.size() == 1 else ", ".join(got.slice(0, -1)) + " and " + got[-1]))
	Game.event("steal")
	if is_instance_valid(n): Game.note("steal", n.id)
	Sfx.play("pickup")

## Whoever walks off has taken their hand out.
static func tick() -> void: if _fn.is_valid() and Game.player.activity != _fn: finish(not Game.player.dying)
static func reset() -> void: _fn = Callable(); _who = null; _haul = {}; _shy = {}
