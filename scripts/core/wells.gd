class_name Wells
extends RefCounted
## Motes are only bits of weather that have been told to hold still, so a well runs high in the weather it is made of, and at the hour that suits it.
## While it does, the same stone gives half as many motes again.

const MORE := 1.5
## which mote: [kinds of weather, from and to in the day (see Hours), what is said of it]
const HIGH := {
	"air": [["storm", "dust"], 0.07, 0.16, "in a wind, and first thing in the morning"],
	"mind": [["mist"], 0.16, 0.32, "in mist, and in the forenoon"],
	"water": [["rain", "storm"], -1.0, -1.0, "in the rain"],
	"earth": [["haze", "snow"], 0.32, 0.45, "in haze or snow, and in the afternoon"],
	"fire": [["haze"], 0.58, 0.68, "in haze, and at dusk"],
	"chaos": [["storm"], 0.68, 0.80, "in a storm, and by lamplight"],
	"nature": [["rain"], 0.93, 1.07, "in the rain, and at first light"],
	"law": [[], 0.16, 0.45, "for as long as the sun's properly up"],
	"death": [["mist"], 0.80, 0.93, "in mist, and in the dead of night"],
	"star": [[], 0.80, 1.0, "at night"],
	"dusk": [[], 0.58, 0.68, "at dusk"],
	"bond": [[], 0.93, 1.0, "in the hour before dawn"]}

static func high(r: String) -> bool:
	if not HIGH.has(r): return false
	var h: Array = HIGH[r]
	if Weather.now() in h[0]: return true
	if float(h[1]) < 0.0: return false
	var t := Hours.real()
	return (t >= float(h[1]) and t < float(h[2])) or t + 1.0 < float(h[2])

## How many motes come of so many, now.
static func made(r: String, n: int) -> int: return int(ceilf(n * MORE)) if high(r) else n
static func words(r: String) -> String:
	if not HIGH.has(r): return ""
	return "It runs high %s.%s" % [HIGH[r][3], " It's running high now." if high(r) else ""]
static func said(r: String) -> String: return " The well's running high." if high(r) else ""

## A well that is running high can be seen from across a field.
static func tick() -> void:
	if Game.ticks % 7 != 0 or Game.player == null: return
	for o: WorldObject in Game.world.objects:
		if o.id == "rune_altar" and o.is_inside_tree() and o.dist(Game.player.tile) < 22 and high(o.data.rune):
			Game.world.burst(o.position + Vector3(0, 1.3, 0), Color(DB.items[String(o.data.rune) + "_rune"].get("col", "#ffffff")), 9)
