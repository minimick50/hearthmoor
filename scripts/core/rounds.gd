class_name Rounds
extends RefCounted
## Going round a course. The things on it can be taken in any order, each of them once, and when they've all been done that's a lap. There is somebody to beat:
## the best that you have ever done goes round with you, as a ghost. A lap teaches more the closer you keep to it, and most of all when you get in front.

const LONGEST := 500     # ticks, and then nobody is waiting any more
const FAR := 90          # tiles from where it began

static var course := ""
static var _title := ""
static var _of := 0
static var _done := {}
static var _began := 0
static var _from := Vector2i.ZERO
static var _way: Array = []
static var _did := {}
static var _ghost: Ghost

static func running() -> bool: return course != ""
static func best(id: String) -> Dictionary: return Game.flags.get("rounds", {}).get(id, {})
static func took() -> int: return Game.ticks - _began
static func secs(t: int) -> String: return "%.1f s" % (t * DB.TICK)

static func reset() -> void:
	course = ""
	_done = {}
	_way = []
	_did = {}
	if is_instance_valid(_ghost): _ghost.leave()
	_ghost = null

## Somebody sets off over number i of the n things on a course. The first one starts the clock. Returns false if it has been done already this time round.
static func over(id: String, title: String, i: int, n: int, anim: String) -> bool:
	if course != id:
		reset()
		course = id
		things = Game.world.objects.filter(func(o: WorldObject) -> bool: return o.data.has("step"))
		_title = title
		_of = n
		_began = Game.ticks
		_from = Game.player.tile
		_mark()
		if best(id).has("way") and DisplayServer.get_name() != "headless":
			_ghost = Ghost.new()
			Game.world.effects.add_child(_ghost)
			_ghost.begin(best(id))
			Sfx.play("ghost", 0.8)
	if _done.has(i): return false
	_did[str(took())] = anim
	return true

## And lands on the other side. Returns how much a lap is worth, once they have all been done: 1 is the usual. 0 means there is more to do.
static func done(i: int) -> float:
	if course == "" or _done.has(i): return 0.0
	_done[i] = true
	if _done.size() < _of: return 0.0
	var t := took()
	var b := best(course)
	var was := int(b.get("t", 0))
	var worth := 1.0
	if was == 0: Game.say("%s: %s. That's something to beat." % [_title, secs(t)], Color("#7f0000"))
	elif t < was: worth = 1.25; Game.say("%s: %s. You've beaten yourself by %s." % [_title, secs(t), secs(was - t)], Color("#7f0000")); Sfx.jingle("task_done")
	else: worth = lerpf(0.9, 1.1, clampf((float(was) / t - 0.7) / 0.3, 0.0, 1.0)); Game.say("%s: %s. Your best is %s." % [_title, secs(t), secs(was)])
	if was == 0 or t < was:
		if not Game.flags.has("rounds"): Game.flags["rounds"] = {}
		_mark()
		Game.flags.rounds[course] = {"t": t, "way": _way.duplicate(), "did": _did.duplicate()}
	reset()
	return worth

static func tick() -> void:
	if course == "": return
	var p: Player = Game.player
	_mark()
	if took() > LONGEST or p.dying or maxi(absi(p.tile.x - _from.x), absi(p.tile.y - _from.y)) > FAR: reset()

## Where somebody really is, in the middle of a jump and everything, in hundredths.
static func _mark() -> void: var v := Game.player.position * 100.0; _way.append_array([roundi(v.x), roundi(v.y), roundi(v.z)])

## For the top of the screen.
static func line() -> String:
	if course == "": return ""
	var b := int(best(course).get("t", 0))
	return "%s   %d of %d   %s%s" % [_title, _done.size(), _of, secs(took()), "" if b == 0 else "   best %s" % secs(b)]
## Everything in the world that belongs to a course, gathered when somebody sets off.
static var things: Array = []
static func left(o: WorldObject) -> bool: return course != "" and o.data.has("step") and not _done.has(int(o.data.step))
