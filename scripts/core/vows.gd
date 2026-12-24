class_name Vows
extends RefCounted
## A vow is a promise. As long as you keep it, it does something for you. Some promises can be broken, and then the vow goes out and takes some of your
## candle with it. Others only hold while what you promised is so. A ward asks nothing, and costs nothing either until it has to stop a blow.

## promise: [what you say, what is said when you break it, what the page says]. The ones with nothing to say can't be broken: see holds().
const PROMISES := {
	"eat": ["I won't eat.", "You said you wouldn't eat.", "I won't eat"],
	"hurry": ["I won't run.", "You said you wouldn't run.", "I won't run"],
	"finish": ["I'll finish what I start.", "You said you'd finish the last one first.", "I'll finish what I start"],
	"hands": ["I'll keep my hands to myself.", "You said you'd keep your hands to yourself.", "I'll keep my hands to myself"],
	"light": ["I'll travel light, with six places free in my satchel.", "", "I'll travel light"],
	"clank": ["I'll wear nothing that clanks.", "", "I won't clank"],
	"still": ["I'll keep still.", "", "I'll keep still"]}
const LIGHT := 6

static func promise(id: String) -> String: return PROMISES[DB.prayer(id).promise][0] if DB.prayer(id).has("promise") else ""

## Is it doing anything just now?
static func holds(id: String) -> bool:
	match String(DB.prayer(id).get("promise", "")):
		"light": return Game.free_slots() >= LIGHT
		"clank": return clanking() == ""
		"still": return Game.player == null or Game.player.path.is_empty() and Game.ticks - _moved > 3 and Game.player.target == null
	return true

## The first thing that you have on that clanks.
static func clanking() -> String:
	for s: String in ["head", "body", "legs", "shield"]:
		if Game.equip.has(s) and int(DB.items[Game.equip[s].id].equip.bonus.get("atk_magic", 0)) < 0: return Game.equip[s].id
	return ""

static func more(stat: String) -> float:
	var m := 1.0
	for p: String in Game.active_prayers: if DB.prayer(p).has(stat) and holds(p): m = maxf(m, float(DB.prayer(p)[stat]))
	return m

## Something was done that a promise was about.
static func broke(what: String) -> void:
	for id: String in Game.active_prayers.keys():
		if DB.prayer(id).get("promise", "") != what: continue
		Game.active_prayers.erase(id)
		Game.say("%s The %s goes out, and takes some of your candle with it." % [PROMISES[what][1], DB.prayer(id).name.trim_prefix("The ")], Color("#7f0000"))
		Sfx.play("prayer_off")
		Game.prayers_changed.emit()
		spend(maxf(1.0, Game.lvl("prayer") * 0.1), false)

static func noted(kind: String) -> void:
	if Game.active_prayers.is_empty(): return
	match kind:
		"eat": broke("eat")
		"steal": broke("hands")

static var _moved := -99
## The player has taken a step, or two at once.
static func stepped(ran: bool) -> void:
	_moved = Game.ticks
	if ran: broke("hurry")

static var _foe: Npc
static var _at := -99
## Somebody has been hit. It should be the same somebody as last time, unless that one is done with.
static func hitting(n: Npc) -> void:
	var was: Npc = _foe if is_instance_valid(_foe) else null
	if was != null and was != n and not was.dead and Game.ticks - _at < 20 and was.dist(Game.player.tile) <= 10: broke("finish")
	_foe = n
	_at = Game.ticks

## Uses up some of the candle. Quiet things about you make it burn slower.
static func spend(n: float, eased := true) -> void:
	Game.prayer_points = maxf(0.0, Game.prayer_points - n * (Knacks.less("prayer") * Charms.calm() / (1.0 + Game.bonus("prayer") / 30.0) if eased else 1.0))
	if Game.prayer_points <= 0.0 and not Game.active_prayers.is_empty():
		Game.active_prayers.clear()
		Game.say("Your candle is out. An altar will set you right.")
		Sfx.play("prayer_off")
		Game.prayers_changed.emit()
	Game.stats_changed.emit()

static var _was := ""
static func tick() -> void:
	if Game.active_prayers.is_empty(): return
	var d := 0.0
	for p: String in Game.active_prayers: d += float(DB.prayer(p).drain)
	if d > 0.0: spend(d / 100.0)
	# The page shows which of them are doing any good, so it has to know when that changes.
	var now := ""
	for p: String in Game.active_prayers: if holds(p): now += p
	if now != _was: _was = now; Game.prayers_changed.emit()

static var flare := 0.0
## What is left of a blow after the ward against it, if there is one. The heavier it was, the more candle it takes.
static func warded(kind: String, dmg: int, share := 0.0) -> int:
	if dmg <= 0: return dmg
	for a: String in Game.active_prayers:
		if DB.prayer(a).get("ward", "") != kind: continue
		flare = 1.0
		spend(0.3 + dmg * 0.11)
		return int(dmg * share)
	return dmg
