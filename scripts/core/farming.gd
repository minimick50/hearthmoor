class_name Farming
extends RefCounted
## Farming patch rules. Crops grow on a clock, so they also grow while the game is closed.

static func state(p: Dictionary) -> String:
	if p.is_empty() or int(p.get("weeds", 0)) > 0: return "weeds"
	if p.get("seed", "") == "": return "empty"
	if p.get("dies_at", -1) >= 0 and stage(p) >= int(p.dies_at): return "dead"
	return "ready" if stage(p) >= 3 else "growing"

static func stage(p: Dictionary) -> int:
	if p.get("seed", "") == "": return 0
	return mini(3, int((Game.clock - float(p.at)) / float(DB.CROPS[p.seed].stage)))
