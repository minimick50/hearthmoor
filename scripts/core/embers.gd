class_name Embers
extends RefCounted
## Fires in other towns, lit with an ember from the Hearth. Each one burns on what the player does in its own land, and grows in three steps.

const QUEST := "coals"
const STEPS := [45, 200, 560]
const NAMES := ["Cold", "A new fire", "A good fire", "A fire to be proud of"]
## How long a pot of embers lasts, in seconds.
const LASTS := 900.0
const FOR_LOCALS := 1.05
## The towns: name, the land that feeds it, where the stone is, where to stand, the lanterns, the soup, the proud thing and its corner, what can be
## done with it once a day, which skill that teaches, and what is said.
const TOWNS := {
	"tallow": {"name": "Tallowgate", "land": Rect2i(40, 156, 112, 96), "at": Vector2i(84, 202), "strings": "em_strings", "soup": Vector2i(81, 203), "thing": ["em_candles", Vector2i(88, 202), "The candle garden", "Light-one", "prayer", "You light a candle for somebody. You do not say who. The candle seems to know."]},
	"kettle": {"name": "Kettlebeck", "land": Rect2i(152, 150, 112, 102), "at": Vector2i(202, 196), "strings": "em_strings", "soup": Vector2i(200, 198), "thing": ["em_organ", Vector2i(194, 196), "The steam organ", "Play", "crafting", "You play it. It is a hymn, or a kettle. People take off their hats, to be safe."]},
	"sands": {"name": "Tamarisk", "land": Rect2i(300, 16, 190, 140), "at": Vector2i(348, 70), "strings": "em_strings_low", "soup": Vector2i(341, 71), "thing": ["em_garden", Vector2i(337, 70), "The water garden", "Tend", "farming", "You take off two dead leaves, and drink out of your hands. It is the coldest thing for ninety miles."]},
	"roof": {"name": "Eaveswick", "land": Rect2i(372, 298, 132, 138), "at": Vector2i(413, 385), "strings": "em_strings", "soup": Vector2i(410, 387), "thing": ["em_mast", Vector2i(405, 383), "The flag mast", "Tie-a-flag", "agility", "You go up it, tie on a flag, and come down it, not in that order."]},
	"verge": {"name": "Camp Nearly", "land": Rect2i(372, 166, 128, 128), "at": Vector2i(396, 226), "strings": "em_strings", "soup": Vector2i(393, 228), "thing": ["em_lookout", Vector2i(405, 227), "The lookout", "Climb-up", "hunter", "From the top you can see the whole jungle. You can see where the camp was SUPPOSED to be."]}}

static func all() -> Dictionary:
	if not Game.flags.has("embers"): Game.flags["embers"] = {}
	return Game.flags.embers
static func lit(t: String) -> bool: return Game.flags.has("embers") and Game.flags.embers.has(t)
static func warmth(t: String) -> float: return float(all()[t]) if lit(t) else 0.0
static func step(t: String) -> int:
	if not lit(t): return 0
	var n := 1
	for i in 2: if warmth(t) >= STEPS[i]: n += 1
	return n
## The last step is reached when it is full.
static func proud(t: String) -> bool: return lit(t) and warmth(t) >= STEPS[2]
static func count() -> int: return all().size() if Game.flags.has("embers") else 0

static func land_of(tile: Vector2i) -> String:
	for t: String in TOWNS: if TOWNS[t].land.has_point(tile): return t
	return ""
static func here() -> String:
	if Game.player == null or Game.world == null or Game.world.map == null: return ""
	return land_of(Game.world.map.below(Game.player.tile))

## Called for everything that teaches somebody something. Like the Hearth, each fire is less and less impressed by the same thing on the same day.
static func fed(skill: String) -> void:
	if count() == 0: return
	var t := here()
	if t == "" or not lit(t) or proud(t): return
	var was := step(t)
	var n := int(Hearth.all().day.get(skill, 0))
	all()[t] = warmth(t) + 1.0 / (1.0 + n / 30.0)
	if step(t) > was or proud(t): _grew(t)

static func _grew(t: String) -> void:
	Game.say("The fire in %s has grown. %s" % [TOWNS[t].name, "There are lanterns up, and there is soup." if not proud(t) else "They have built something, and they want you to see it. You can follow the smoke from here now."], Color("#7f0000"))
	Sfx.jingle("task_done" if proud(t) else "new_place")
	var k := Packs.named("embers")
	if k != null: k.call("dress")

static func bonus() -> float:
	if count() == 0: return 1.0
	var t := here()
	return FOR_LOCALS if t != "" and proud(t) else 1.0

# ---------------------------------------------------------------- the pot
static func left() -> float: return float(Game.flags.get("ember", 0.0))
static func out(why: String) -> void:
	if not Game.has("ember_pot"): return
	Game.remove_item("ember_pot")
	Game.flags.erase("ember")
	Game.say("%s The ember has gone out. Wilf will let you have another." % why, Color("#7f0000"))
	Sfx.play("splashspell", 0.5)
