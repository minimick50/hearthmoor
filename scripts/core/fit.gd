class_name Fit
extends RefCounted
## Nobody is stopped from putting anything on. Something made for a stronger arm than yours is heavy, though, and only does a part of what it could until you've
## grown into it. That part is always less than the best thing of your own level would do, so there's no hurry.
## Things that go with some other trade, like a coaxer's coat, still want somebody who knows the trade.

const FIGHTING := ["attack", "strength", "defence", "ranged", "magic", "prayer", "hitpoints"]

static func grows(it: Dictionary) -> bool: return it.equip.req.keys().all(func(s: String) -> bool: return s in FIGHTING)

## The skill that is furthest off, and how far: ["", 0] if there is none.
static func short(it: Dictionary) -> Array:
	var out: Array = ["", 0]
	for s: String in it.equip.req: if int(it.equip.req[s]) - Game.lvl(s) > int(out[1]): out = [s, int(it.equip.req[s]) - Game.lvl(s)]
	return out

## How much of what it could do it does for you, from 0 to 1.
static func part(id: String) -> float:
	var it: Dictionary = DB.items[id]
	var f := 1.0
	for s: String in it.equip.req:
		var want := int(it.equip.req[s])
		var lv := Game.lvl(s)
		if lv < want: f = minf(f, 0.9 * pow((lv + 9.0) / (want + 9.0), 1.25) * pow(0.85, (want - lv) / 10.0))
	if f >= 1.0: return f
	# Never as much as the best thing that does fit.
	var stat := _for(it)
	return f if stat == "" else minf(f, 0.95 * _best(it.equip.slot, stat) / float(it.equip.bonus[stat]))

## What a thing is mostly for.
static func _for(it: Dictionary) -> String:
	var out := ""
	for s: String in ["atk_melee", "atk_ranged", "atk_magic", "def_melee", "rstr"]:
		if int(it.equip.bonus.get(s, 0)) > (int(it.equip.bonus[out]) if out != "" else 0): out = s
	return out

## The most that anything of somebody's own level gives, in that place. It is remembered until a level changes.
static var _known := {}
static var _at := 0
static func _best(sl: String, stat: String) -> float:
	var now := 0
	for s: String in FIGHTING: now = now * 128 + Game.lvl(s)
	if now != _at: _at = now; _known.clear()
	var k := sl + stat
	if not _known.has(k):
		var n := 0
		for id: String in DB.items:
			var it: Dictionary = DB.items[id]
			if it.has("equip") and it.equip.slot == sl and int(it.equip.bonus.get(stat, 0)) > n and grows(it) and int(short(it)[1]) <= 0: n = int(it.equip.bonus[stat])
		_known[k] = float(n)
	return _known[k]

static func words(id: String) -> String:
	var s := short(DB.items[id])
	if int(s[1]) <= 0: return ""
	var f := part(id)
	return "%s. You'll have grown into it at %s %d." % ["You can hardly lift it" if f < 0.2 else ("It's too much for you yet, and does about %d%% of what it could" % roundi(f * 100.0)), DB.skill_name(s[0]), int(DB.items[id].equip.req[s[0]])]
