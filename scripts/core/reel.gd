class_name Reel
extends RefCounted
## Fishing. There is one fish on the line at a time, and it has to be brought in. Nothing is locked: the level of a fish is where it stops being hard work.
## Below that it comes in slower and slower, and is likelier to get away. Now and then something bigger takes hold of the fish that you've got.

const FURTHEST := 30     # levels. A fish this far above you doesn't notice that it's been caught
const SOFT := 8.0        # every so many levels short halves how fast it comes in
const SLIPS := 0.006     # chance to get away, each pull, for every level short
const TAKEN := 0.09      # of fish that something bigger goes for
const REACH := 22        # and how many levels above you that can be
const WHIPPY := 1.15     # how much more of it comes in on a hazel rod
const A_BIT_MUCH := 12   # levels above you that a fish may be, and still bite by itself
## Who eats whom.
const BIGGER := {"raw_shrimp": "raw_sardine", "raw_anchovies": "raw_herring", "raw_sardine": "raw_herring", "raw_herring": "raw_tuna", "raw_trout": "raw_salmon", "raw_lobster": "raw_swordfish", "raw_tuna": "raw_swordfish", "raw_swordfish": "raw_shark", "raw_eel": "raw_pike", "raw_salmon": "raw_pike"}

## What is on the line, as [item, level, xp], and how far in it has come: 0 is where it was hooked, and 1 is in the bag.
static var fish: Array = []
static var line := 0.0
static var spot: WorldObject
static var _turned := false
static var _hold := false

static func on(o: WorldObject) -> bool: return not fish.is_empty() and spot == o

## How much of a fish comes in with each pull. Whoever knows all of what swims in a piece of water is quicker at any of it: l is everything that could have bitten.
static func pull(level: int, l: Array = []) -> float:
	var lv := Game.cur("fishing") + Crowd.company("fish")
	if lv < level: return 0.28 * pow(0.5, (level - lv) / SOFT) * Weather.help("fish")
	var miss := 1.0 - _ease(lv - level)
	for c: Array in l: if int(c[1]) != level and lv >= int(c[1]): miss *= 1.0 - _ease(lv - int(c[1]))
	# Where there's only one kind of fish, it's everything learned in other places that helps.
	if l.size() == 1: miss *= 1.0 - clampf((lv - 20) * 0.004, 0.0, 0.33)
	return minf(0.95, (1.0 - miss) * Weather.help("fish"))
## A fish that is too strong for somebody teaches them more than its share: up to twice as much, from ten levels short.
static func lesson(level: int) -> float: return 1.0 + clampf((level - Game.lvl("fishing")) * 0.1, 0.0, 1.0)
static func _ease(over: int) -> float: return clampf(0.28 + over * 0.009, 0.0, 0.85)

static func row(id: String) -> Array:
	for f: String in DB.FISHING: for c: Array in DB.FISHING[f]["catch"]: if c[0] == id: return c
	return []

## Which one bites: mostly the best that is no trouble, sometimes a lesser one, and sometimes one that's a bit much. The list has the biggest first.
static func bite(l: Array) -> Array:
	var lv := Game.lvl("fishing")
	var k := l.size() - 1
	for i in l.size(): if lv >= int(l[i][1]): k = i; break
	var r := randf()
	if r > 0.97 and k > 0 and int(l[k - 1][1]) - lv <= A_BIT_MUCH: return l[k - 1]
	if r > 0.70 and k < l.size() - 1: return l[k + 1]
	return l[k]

static func begin(o: WorldObject, opt: String) -> void:
	var f: Dictionary = DB.FISHING[opt]
	var low: Array = f["catch"][-1]
	if not Hazel.has(f.tool): Game.say("You need a %s to fish here." % Count.thing(f.tool)); return
	if f.bait != "" and not Game.has(f.bait): Game.say("You don't have any %s left." % Count.thing(f.bait)); return
	if not Game.room_for(low[0]): Game.no_room("There's no room left for fish."); return
	if int(low[1]) - Game.lvl("fishing") > FURTHEST:
		Game.say("You sit there for a bit. Something swims up, looks at you, and swims off laughing. Come back when you're nearer level %d %s." % [low[1], DB.skill_name("fishing")])
		return
	Game.say("You settle down to wait for a bite." if Game.lvl("fishing") >= int(low[1]) else "You settle down to wait for a bite. Whatever's in there is stronger than you are.")
	var p: Player = Game.player
	p.model.hold({"net": "", "lobster_pot": ""}.get(f.tool, f.tool), "")
	p.face_target = o
	fish = []
	spot = o
	_hold = false
	Sfx.play("splash", 0.6)
	p.start("fish", 5, func() -> bool: return _go(o, f))

static func _go(o: WorldObject, f: Dictionary) -> bool:
	if fish.is_empty():
		if f.bait != "" and not Game.has(f.bait): Game.say("You've run out of %s." % Count.thing(f.bait)); return Actions._end_gather()
		fish = bite(f["catch"])
		line = 0.0
		_turned = false
		Sfx.play("reel", 0.8)
	var id: String = fish[0]
	var short := maxi(0, int(fish[1]) - Game.lvl("fishing"))
	if short > 0 and line > 0.0 and randf() < short * SLIPS:
		_gone(f)
		Game.say("It got away. It was this big.")
		return true
	var w := minf(pull(int(fish[1]), f["catch"]) * (WHIPPY if Hazel.bent(f.tool) else 1.0) * randf_range(0.6, 1.4), 1.0 - line)
	if _hold: _hold = false; w = 1.0 - line
	line += w
	Game.add_xp("fishing", float(fish[2]) * w * lesson(int(fish[1])))
	if line < 0.999:
		if line > 0.45 and not _turned: _turned = true; _taken()
		return true
	if not Game.room_for(id): Game.no_room("There's no room left for fish."); fish = []; return Actions._end_gather()
	_gone(f)
	Game.gather(id)
	Game.say("Into the bag: %s." % Count.thing(id).replace("raw ", ""))
	Game.event("fish")
	Game.note("fish", id)
	Sfx.play("splash", 0.5)
	if not Game.room_for(id): Game.no_room("There's no room left for fish."); return Actions._end_gather()
	return true

static func _gone(f: Dictionary) -> void:
	fish = []
	if f.bait != "": Game.remove_item(f.bait)

## Something bigger has seen it. The little one is gone, and there's a new fish to bring in, from all the way out there.
static func _taken() -> void:
	var big := row(BIGGER.get(fish[0], ""))
	if big.is_empty() or randf() > TAKEN or int(big[1]) - Game.lvl("fishing") > REACH: return
	Game.say("Something's got hold of your %s! It's a good deal bigger." % Count.thing(fish[0]).replace("raw ", ""), Color("#7f0000"))
	Sfx.play("tug")
	fish = big
	line = 0.0
	if Stroke.working():
		if Game.hud: Game.hud.overlay.shout(Game.player, "Hold on!", Color("#ffe39a"))
		Stroke.ask("Hold on!", func() -> void: _hold = true)
