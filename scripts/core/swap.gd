class_name Swap
extends RefCounted
## Helping yourself from a stall, politely. Take something, and leave something of yours where it was. The more alike they are, the less anybody notices.
## What you leave gets bought by somebody else before long, and then there's something new to look at.

const SHELF := 3
const WARY := 40         # ticks that they watch you for, after you've been noticed
## What goes with what, by the end or the beginning of its id.
const ALIKE := [["bread", "cake", "pie", "bun", "flapjack", "biscuit"], ["silk", "cloth", "wool", "robe", "hood", "cape"], ["uncut_", "sapphire", "emerald", "ruby", "diamond", "starstone"], ["strawberry", "cabbage", "onion", "potato", "melon", "dates", "apple", "coconut"],
	["cheese", "butter", "milk", "egg"], ["cardamom", "salt", "herb", "mossleaf", "bitterwort"], ["lamp", "lantern", "candle", "lens"]]

static func row(o: WorldObject) -> Dictionary: return DB.STALLS[o.id]
## "the cheese stall", but "Patch and Thread", which is a name.
static func called(id: String) -> String:
	var n: String = WorldObject.DEFS[id].name
	return n if " and " in n else "the " + n.to_lower()

## What is on the stall now: [{id, n, back: when what you left has been sold, or 0}].
static func shelf(o: WorldObject) -> Array:
	if not o.data.has("shelf"):
		o.data["shelf"] = []
		for i in SHELF: o.data.shelf.append(_fresh(o))
	var l: Array = o.data.shelf
	for i in l.size(): if int(l[i].back) > 0 and Game.ticks >= int(l[i].back): l[i] = _fresh(o)
	return l

static func _fresh(o: WorldObject) -> Dictionary:
	var l: Array = row(o).loot.pick_random()
	# Three of the same would be a poor sort of stall, so it looks again if there's one like it out already.
	for i in 3: if o.data.get("shelf", []).any(func(e: Dictionary) -> bool: return e.id == l[0] and int(e.back) == 0): l = row(o).loot.pick_random()
	return {"id": l[0], "n": randi_range(l[1], l[2]), "back": 0}

static func _group(id: String) -> int:
	for i in ALIKE.size(): for k: String in ALIKE[i]: if k in id: return i
	return -1

static func can_leave(id: String) -> bool: return id != "coins" and not DB.items[id].get("untradeable", false)

## The chance that nobody notices.
static func chance(o: WorldObject, theirs: String, yours: String) -> float:
	var a := maxf(1.0, DB.worth(theirs))
	var b := maxf(1.0, DB.worth(yours))
	var like := minf(1.0, b / a)
	var g := _group(theirs)
	var kind := 0.15 if (g >= 0 and g == _group(yours)) or DB.items[theirs].get("model", "") == DB.items[yours].get("model", "-") else 0.0
	var over := Game.cur("thieving") - int(row(o).level)
	return clampf(0.42 + 0.35 * like + kind + over * (0.006 if over > 0 else 0.022), 0.03, 0.97)

static func say(c: float) -> String:
	for q: Array in [[0.90, "They'll never know."], [0.72, "They probably won't notice."], [0.52, "It might do, from a distance."], [0.30, "It isn't very like it."]]: if c >= float(q[0]): return q[1]
	return "Not a chance."

static func watched(o: WorldObject) -> int: return maxi(0, int(o.data.get("wary", 0)) - Game.ticks)

## Swaps number k on the stall for one of something in the satchel. Returns whether it worked.
static func swap(o: WorldObject, k: int, yours: String) -> bool:
	var p: Player = Game.player
	if p.busy > 0 or o.dist(p.tile) > 2: return false
	if watched(o) > 0: Game.say("They're still looking at you. Give it a moment."); return false
	var it: Dictionary = shelf(o)[k]
	if int(it.back) > 0: Game.say("That one's yours. You left it there."); return false
	if not Game.has(yours) or not can_leave(yours): return false
	if it.id == yours: Game.say("That's the same thing. Nobody would notice that, not even you."); return false
	p.model.play("use", 0.5)
	p.busy = 1
	if randf() >= chance(o, it.id, yours):
		o.data["wary"] = Game.ticks + WARY
		Game.say("\"Oi! That's never %s!\" You put it back, and take yours, and look at the sky." % Count.many(1, Count.thing(it.id)))
		Sfx.play("squeak")
		return false
	Game.remove_item(yours)
	Game.give(it.id, int(it.n))
	Game.add_xp("thieving", float(row(o).xp) * 1.2)
	Game.say("%s for %s. Nobody saw a thing." % [Count.items(yours, 1).left(1).to_upper() + Count.items(yours, 1).substr(1), Count.items(it.id, int(it.n))])
	Sfx.play("steal")
	shelf(o)[k] = {"id": yours, "n": 1, "back": Game.ticks + int(row(o).respawn) * SHELF}
	Game.note("steal", o.id)
	return true
