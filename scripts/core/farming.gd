class_name Farming
extends RefCounted
## A garden bed sleeps three. Each row in it is a plant of its own, with its own time to grow, and it matters who is lying next to whom: some of them get on, and
## some of them can't stand each other. Friends give more, and now and then they leave a seed of something better than either. Nothing ever dies for no reason.
## Beds grow on a clock, so they also grow while the game is closed.
## A bed is {weeds, compost, rows: [row, row, row]}. A row is {} or {s: its seed, at: when it was planted, by: how many times as long it takes, left: what is still to pick}.

const ROWS := 3
const SHORT := 25        # levels. Something that far above you wouldn't come up at all
const SOFT := 8.0

## Who gets on, what it might come to, and what is said about it.
const FRIENDS := [
	["potato_seed", "cabbage_seed", "strawberry_seed", "They've a lot to talk about. It's mostly soup."], ["onion_seed", "strawberry_seed", "hops_seed", "Nobody saw it coming, least of all the onion."],
	["strawberry_seed", "hops_seed", "melon_seed", "They met at a fair."], ["potato_seed", "hops_seed", "onion_seed", "One of them does the talking."], ["hops_seed", "melon_seed", "moon_melon_seed", "They stay up late."],
	["melon_seed", "moon_melon_seed", "la_onion_seed", "They hum the same note."], ["cabbage_seed", "la_onion_seed", "moon_melon_seed", "The cabbage is very proud."],
	["mossleaf_seed", "bitterwort_seed", "silverthyme_seed", "One's soft and one's sour. It works."], ["bitterwort_seed", "silverthyme_seed", "emberroot_seed", "They've agreed on which way is up."],
	["silverthyme_seed", "emberroot_seed", "dreamcap_seed", "One keeps the other warm."], ["emberroot_seed", "dreamcap_seed", "moonfern_seed", "They tell each other what they dreamed."],
	["dreamcap_seed", "moonfern_seed", "frostbloom_seed", "Neither of them has slept in years, and they're very happy."], ["moonfern_seed", "frostbloom_seed", "evenbell_seed", "It's so quiet between them that you can hear it."]]
const QUARRELS := [["potato_seed", "onion_seed", "They haven't spoken since the stew."], ["cabbage_seed", "strawberry_seed", "The strawberry says it isn't about the smell."], ["onion_seed", "melon_seed", "Somebody always ends up crying."],
	["potato_seed", "moon_melon_seed", "The potato thinks it's putting it on."], ["hops_seed", "la_onion_seed", "One's too loud, and the other's too grand."],
	["mossleaf_seed", "emberroot_seed", "The moss keeps getting singed."], ["bitterwort_seed", "dreamcap_seed", "It says things while the other one's asleep."], ["silverthyme_seed", "frostbloom_seed", "There's only room for one silver thing."], ["emberroot_seed", "frostbloom_seed", "You can hear the hissing from the gate."]]

static func fresh() -> Dictionary: return {"weeds": 3, "compost": false, "rows": [{}, {}, {}]}

## A bed as it is now. Before version 6.9 a whole bed was one plant, and some of them were ill. They're three of a kind now, and quite well.
static func bed(pid: String) -> Dictionary:
	var p: Dictionary = Game.patches.get(pid, {})
	if p.has("rows"): return p
	var b := fresh()
	if not p.is_empty():
		b.weeds = int(p.get("weeds", 0))
		b.compost = p.get("compost", false)
		if p.get("seed", "") != "": b.rows = range(ROWS).map(func(_i: int) -> Dictionary: return {"s": p.seed, "at": float(p.get("at", Game.clock)), "by": 1.0})
		Game.patches[pid] = b
	return b

static func crop(r: Dictionary) -> Dictionary: return DB.CROPS[r.s]
static func takes(r: Dictionary) -> float: return float(crop(r).stage) * 3.0 * float(r.get("by", 1.0))
static func along(r: Dictionary) -> float: return 0.0 if r.is_empty() else clampf((Game.clock - float(r.at)) / takes(r), 0.0, 1.0)
static func ripe(r: Dictionary) -> bool: return not r.is_empty() and along(r) >= 1.0
static func left(r: Dictionary) -> int: return maxi(0, ceili(takes(r) - (Game.clock - float(r.at))))

static func state(pid: String) -> String:
	var b := bed(pid)
	if int(b.weeds) > 0: return "weeds"
	if b.rows.any(ripe): return "ready"
	return "empty" if b.rows.all(func(r: Dictionary) -> bool: return r.is_empty()) else "growing"

## Brings on everything that is growing in a bed by so many seconds, or by a part of its own time.
static func hurry(pid: String, secs: float, part := 0.0) -> void:
	for r: Dictionary in bed(pid).rows: if not r.is_empty(): r.at = float(r.at) - secs - takes(r) * part

## 1 if they get on, -1 if they don't, and 0 if they've nothing to say to each other. With what is said about it, and the seed that it might come to.
static func between(a: String, b: String) -> Array:
	if a == "" or b == "" or a == b: return [0, "", ""]
	for f: Array in FRIENDS: if (f[0] == a and f[1] == b) or (f[0] == b and f[1] == a): return [1, f[3], f[2]]
	for q: Array in QUARRELS: if (q[0] == a and q[1] == b) or (q[0] == b and q[1] == a): return [-1, q[2], ""]
	return [0, "", ""]

static func _seed(b: Dictionary, i: int) -> String: return b.rows[i].get("s", "") if i >= 0 and i < ROWS else ""
## Nothing quarrels where the goose can see it.
static func watched(pid: String) -> bool: return Quest.done("goose") and pid in ["allotment_1", "allotment_2", "herb_1", "herb_2"]

## How a row feels about where it is: 1, 0 or -1.
static func mood(pid: String, i: int) -> int:
	var b := bed(pid)
	var m := [between(_seed(b, i), _seed(b, i - 1))[0], between(_seed(b, i), _seed(b, i + 1))[0]]
	if -1 in m and not watched(pid): return 0 if 1 in m else -1
	return 1 if 1 in m else 0

## What has been seen side by side, so that it can be looked up again.
static func seen(a: String, b: String) -> bool: return Game.flags.get("beds", {}).has(_pair(a, b))
static func _pair(a: String, b: String) -> String: return a + "|" + b if a < b else b + "|" + a
static func _notice(pid: String) -> void:
	var b := bed(pid)
	for i in ROWS - 1:
		var x := _seed(b, i)
		var y := _seed(b, i + 1)
		var m := between(x, y)
		if m[0] == 0 or seen(x, y): continue
		if not Game.flags.has("beds"): Game.flags["beds"] = {}
		Game.flags.beds[_pair(x, y)] = true
		Game.say("%s and %s %s. %s" % [called(x), called(y).to_lower(), "get on" if m[0] > 0 else "can't stand each other", m[1]], Color("#7f0000"))

static func called(s: String) -> String:
	var n := DB.item_name(DB.CROPS[s].gives).replace("Muddy ", "")
	return n.left(1).to_upper() + n.substr(1)

## What is known about who a plant gets on with.
static func notes(s: String) -> String:
	var yes: Array = []
	var no: Array = []
	for f: Array in FRIENDS: if s in [f[0], f[1]] and seen(f[0], f[1]): yes.append(called(f[1] if f[0] == s else f[0]).to_lower())
	for q: Array in QUARRELS: if s in [q[0], q[1]] and seen(q[0], q[1]): no.append(called(q[1] if q[0] == s else q[0]).to_lower())
	if yes.is_empty() and no.is_empty(): return "You don't know who it gets on with yet."
	return ("Gets on with %s. " % " and ".join(yes) if not yes.is_empty() else "") + ("Can't stand %s." % " or ".join(no) if not no.is_empty() else "")

# ---------------------------------------------------------------- planting and picking
static func why_not(o: WorldObject, i: int, s: String) -> String:
	var b := bed(o.data.pid)
	if int(b.weeds) > 0: return "It wants a rake first."
	if DB.CROPS[s].type != o.data.kind: return "That won't grow in this kind of bed."
	if not b.rows[i].is_empty(): return "There's somebody in there already."
	if int(DB.CROPS[s].level) - Game.lvl("farming") > SHORT: return "It wouldn't come up for you. Try again when you're nearer level %d Growing." % DB.CROPS[s].level
	if not Game.has_tool("seed_dibber"): return "You need a dibber to plant seeds."
	if not Game.has(s): return "You haven't got one of those."
	return ""

static func sow(o: WorldObject, i: int, s: String) -> bool:
	var no := why_not(o, i, s)
	if no != "": Game.say(no); return false
	var b := bed(o.data.pid)
	Game.patches[o.data.pid] = b
	Game.remove_item(s)
	b.rows[i] = {"s": s, "at": Game.clock, "by": pow(2.0, maxi(0, int(DB.CROPS[s].level) - Game.lvl("farming")) / SOFT)}
	Game.player.face_target = o
	Game.player.play("bend", 0.7)
	Sfx.play("rake", 0.5)
	Game.add_xp("farming", float(DB.CROPS[s].plant) / ROWS)
	Game.event("plant")
	Game.note("plant", s)
	_notice(o.data.pid)
	o.refresh_patch()
	return true

## Fills every empty row with one kind, as far as the seeds go.
static func fill(o: WorldObject, s: String) -> int:
	var n := 0
	for i in ROWS:
		if not bed(o.data.pid).rows[i].is_empty(): continue
		if not sow(o, i, s): break
		n += 1
	if n > 0: Game.say("%s in, and tucked up. That'll be about %s." % [Count.items(s, n).left(1).to_upper() + Count.items(s, n).substr(1), wait(left(bed(o.data.pid).rows.filter(func(r: Dictionary) -> bool: return r.get("s", "") == s)[0]))])
	return n

static func wait(secs: int) -> String: return "%d seconds" % secs if secs < 90 else "%d minutes" % ceili(secs / 60.0)

static func compost(o: WorldObject) -> bool:
	var b := bed(o.data.pid)
	if int(b.weeds) > 0: Game.say("Compost isn't for weeds. They're doing well enough."); return false
	if b.compost: Game.say("This bed's had some already."); return false
	if not Game.remove_item("compost"): Game.say("You need some compost."); return false
	Game.give("bucket")
	b.compost = true
	Game.patches[o.data.pid] = b
	Game.add_xp("farming", 18.0)
	Game.player.play("bend", 0.6)
	Game.say("You turn it in. Everything in this bed will give a bit more.")
	o.refresh_patch()
	return true

## How much there is to pick from a row.
static func crop_of(pid: String, i: int) -> int:
	var n: int = [2, 2, 3].pick_random() + mood(pid, i)
	if bed(pid).compost and randf() < 0.67: n += 1
	return maxi(1, n)

## Picks one thing. Returns false when there is nothing left to pick, or nowhere to put it.
static func pick(o: WorldObject) -> bool:
	var pid: String = o.data.pid
	var b := bed(pid)
	var i: int = -1
	for k in ROWS: if i < 0 and ripe(b.rows[k]): i = k
	if i < 0: return false
	var r: Dictionary = b.rows[i]
	var c := crop(r)
	if not Game.room_for(c.gives): Game.no_room(); return false
	if not r.has("left"): r["left"] = crop_of(pid, i)
	Game.gather(c.gives)
	if Charms.worn("tr_amulet_harvest") and randf() < 0.2 and Charms.use("tr_amulet_harvest"): Game.give(c.gives)
	Game.add_xp("farming", c.harvest)
	Game.event("harvest")
	Game.note("harvest", c.gives)
	Sfx.play("pickup", 0.6)
	r.left = int(r.left) - 1
	if int(r.left) > 0: return true
	_leavings(pid, i)
	b.rows[i] = {}
	if b.rows.all(func(q: Dictionary) -> bool: return q.is_empty()): b.compost = false
	o.refresh_patch()
	return b.rows.any(ripe)

## What a row leaves behind: often a seed of its own, and sometimes one that it had with next door.
static func _leavings(pid: String, i: int) -> void:
	var b := bed(pid)
	var s := _seed(b, i)
	if randf() < (0.6 if int(DB.CROPS[s].n) == 1 else 0.25) * (1.4 if pid.begins_with("fen_") and Goals.claimed("fen", "medium") else 1.0): Game.give(s)
	for k in [i - 1, i + 1]:
		var m := between(s, _seed(b, k))
		if m[0] <= 0 or m[2] == "": continue
		var lv := int(DB.CROPS[m[2]].level)
		if randf() >= (0.16 if lv < 60 else (0.08 if lv < 80 else 0.03)): continue
		Game.give(m[2])
		Game.say("There's a seed between them that wasn't there before: %s." % Count.thing(m[2]), Color("#7f0000"))
		Sfx.play("pickup")
