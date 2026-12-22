class_name Travel
extends RefCounted
## Ferries, coaches and other ways to cross the world. The rows are in DB.TRAVEL:
## {network: {verb, stops: {stop id: {name, at: [x, z], price, needs: {quests, skills, points}, note}}}}
## A person or object with "travel": [network, stop id] takes the player on from there.

static func can_go(stop: Dictionary) -> String:
	var n: Dictionary = stop.get("needs", {})
	for q: String in n.get("quests", []): if not Quest.done(q): return "Finish %s first" % DB.QUESTS[q].name
	for s: String in n.get("skills", {}): if Game.lvl(s) < int(n.skills[s]): return "Needs level %d %s" % [n.skills[s], s.capitalize()]
	if Game.quest_points() < int(n.get("points", 0)): return "Needs %d quest points" % n.points
	return ""

## Asks where to go, then takes the player there.
static func open(network: String, here: String) -> void:
	var net: Dictionary = DB.TRAVEL[network]
	var ids: Array = net.stops.keys().filter(func(i: String) -> bool: return i != here)
	var names: Array = ids.map(func(i: String) -> String:
		var why := can_go(net.stops[i])
		return "%s%s" % [net.stops[i].name, " (%s)" % why if why != "" else (" - %d coins" % net.stops[i].price if int(net.stops[i].get("price", 0)) > 0 else "")])
	Game.hud.pick("Where would you like to go?", names, func(k: int) -> void: go(network, ids[k]))

static func go(network: String, to: String) -> bool:
	var s: Dictionary = DB.TRAVEL[network].stops[to]
	var why := can_go(s)
	if why != "": Game.say("%s." % why); return false
	var price := 0 if Goals.claimed("vale", "medium") else int(s.get("price", 0))
	if price > 0 and not Game.remove_item("coins", price): Game.say("You need %d coins for that." % price); return false
	Game.hud.fade()
	Game.player.teleport(Vector2i(s.at[0], s.at[1]))
	Game.say(s.get("note", "You %s to %s." % [DB.TRAVEL[network].get("verb", "travel"), s.name]))
	Game.note("travel", to)
	Sfx.play(DB.TRAVEL[network].get("sfx", "teleport"))
	return true
