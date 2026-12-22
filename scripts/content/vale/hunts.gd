extends RefCounted
## Treasure hunts. A scrap of paper leads to a place or a person, and the next scrap is there. The last one is a casket.
## Game.flags.hunt_easy and hunt_medium: {left: steps to go, kind: "dig", "show" or "feel", n: which one}.

## Where to dig, and how the scrap puts it.
const DIG := {
	"easy": [[71, 68, "Stand at the well in Hearthmoor. Walk five paces south. Look innocent. Dig."], [54, 34, "Behind the timber yard, where nobody sweeps."], [27, 25, "In the goblins' own camp, beside their own fire. Be quick."], [36, 108, "In front of a door that has no house."], [82, 91, "The Reeve has visitors once a year. Dig where they stand. Dig quietly."], [47, 109, "South of the stones that hum with the wind."], [71, 107, "Where the road ends and the planks begin, at Saltwhistle."], [63, 82, "Half way between the bread and the hens, on the road south of town."]],
	"medium": [[84, 193, "South of the biggest candle in the world, among people who no longer look up."], [35, 138, "Beside a chair that is only sometimes an island."], [100, 248, "In an orchard, by a lid with small bolts."], [63, 11, "By the stairs that go down among the graves."], [112, 222, "Where the Sergeant can see you, but the sand cannot."], [104, 95, "By the fire of people who take things. Take this from them."], [29, 116, "The first bell on the Low Road. Do not ring it."]]}
## Who or what to show it to: npc id or object id.
const SHOW := {
	"easy": [["baker", "Show me to somebody who is up before the sun and never tastes the cake."], ["smith", "Show me to the man who made the hinge, the latch and the noise."], ["sawyer", "Show me to somebody who can count to ten on his fingers, and is proud of it."], ["priest", "Show me to somebody who talks quietly to a full room."], ["millstone", "Use me on the thing that turns all day and never travels, and eats wheat and never grows."], ["well", "Use me on the thing that is full of water and has never had a drink."], ["shipwright", "Show me to somebody who builds things that are always leaving."], ["gaffer", "Show me to somebody older than the bench he is not sitting on."]],
	"medium": [["crisp", "Show me to somebody with eleven minutes."], ["jory", "Show me to somebody who goes up the ladder, and down the ladder."], ["hale", "Show me to somebody waiting for the relief."], ["holt", "Show me to somebody who counts your weak points out loud."], ["loam", "Show me to the man with one bright eyebrow."], ["thackle", "Show me to somebody who would rather you did not have me valued."], ["ladder_shut", "Use me on the ladder of somebody who sees people by appointment."]]}
const STEPS := {"easy": [2, 3], "medium": [3, 5]}
const FINE := {"easy": ["straw_boater", "paper_crown", "chef_hat", "green_cape", "blue_cape", "yellow_boots"], "medium": ["heirloom_shield", "runner_boots", "cloak_of_leaves", "clever_hat"]}
const PLAIN := {"easy": [["coins", 200, 900], ["law_rune", 3, 9], ["chaos_rune", 10, 30], ["steel_bar", 3, 8], ["uncut_sapphire", 1, 2], ["silverthyme_seed", 1, 3], ["oak_plank", 5, 12], ["trout", 6, 14], ["bank_scroll", 1, 2]],
	"medium": [["coins", 1500, 5000], ["law_rune", 10, 30], ["death_rune", 10, 25], ["cobalt_bar", 3, 8], ["uncut_ruby", 1, 2], ["uncut_emerald", 1, 3], ["emberroot_seed", 1, 3], ["willow_plank", 10, 20], ["lobster", 8, 18], ["bank_scroll", 2, 5]]}

static func tier_of(item: String) -> String: return item.get_slice("_", 1)
static func now(tier: String) -> Dictionary: return Game.flags.get("hunt_" + tier, {})

static func _next(tier: String, left: int) -> Dictionary:
	var kind: String = ["dig", "show", "feel"].pick_random()
	var h := {"left": left, "kind": kind, "n": randi() % (SHOW[tier] if kind == "show" else DIG[tier]).size()}
	Game.flags["hunt_" + tier] = h
	return h

static func read(item: String) -> void:
	var tier := tier_of(item)
	var h := now(tier)
	if h.is_empty(): h = _next(tier, randi_range(STEPS[tier][0], STEPS[tier][1]))
	match h.kind:
		"dig": Game.say(DIG[tier][int(h.n)][2], Color("#5a3a1a"))
		"show": Game.say(SHOW[tier][int(h.n)][1], Color("#5a3a1a"))
		"feel": feel(tier)

## The warm kind: the scrap gets hotter as you get closer.
static func feel(tier: String) -> void:
	var t := _spot(tier)
	var p := Game.player.tile
	var d := maxi(absi(t.x - p.x), absi(t.y - p.y))
	Game.say("There is no writing on this one. It is %s." % ("burning hot. Dig here" if d <= 1 else ("hot" if d <= 6 else ("warm" if d <= 16 else ("cool" if d <= 36 else ("cold" if d <= 70 else "like ice"))))), Color("#5a3a1a"))

static func _spot(tier: String) -> Vector2i:
	var r: Array = DIG[tier][int(now(tier).n)]
	return Vector2i(r[0], r[1])

## Called when the player digs. True if something was found.
static func dug() -> bool:
	for tier: String in DIG:
		var h := now(tier)
		if h.is_empty() or h.kind == "show" or not Game.has("scrap_" + tier): continue
		var t := _spot(tier)
		if maxi(absi(t.x - Game.player.tile.x), absi(t.y - Game.player.tile.y)) <= 1: _found(tier); return true
	return false

## Called when a scrap is used on something or somebody.
static func shown(e: Entity, item: String) -> void:
	var tier := tier_of(item)
	var h := now(tier)
	if h.is_empty(): Game.say("You should read it first."); return
	if h.kind == "show" and SHOW[tier][int(h.n)][0] == e.id: _found(tier)
	elif e is Npc: Game.say("%s looks at the scrap, and then at you, and shrugs." % (e as Npc).def.name)
	else: Game.say("Nothing happens.")

static func _found(tier: String) -> void:
	var left := int(now(tier).left) - 1
	Game.note("search", "scrap_" + tier)
	Sfx.jingle("task_done")
	if left > 0:
		_next(tier, left)
		Game.say("You find another scrap. %s" % ("This is nearly the end of it." if left == 1 else "The hunt goes on."), Color("#7f0000"))
		return
	Game.flags.erase("hunt_" + tier)
	Game.remove_item("scrap_" + tier)
	Game.give("casket_" + tier)
	Game.say("You find a casket!", Color("#7f0000"))

static func open(item: String) -> void:
	var tier := tier_of(item)
	if Game.free_slots() < 3: Game.say("You need three free spaces for what is in there."); return
	Game.remove_item(item)
	var got: Array = []
	var list: Array = PLAIN[tier].duplicate()
	list.shuffle()
	for r: Array in list.slice(0, 2):
		var n := randi_range(r[1], r[2])
		Game.give(r[0], n)
		got.append("%d x %s" % [n, DB.item_name(r[0]).to_lower()])
	if randf() < (0.28 if tier == "easy" else 0.22):
		var fine: String = FINE[tier].pick_random()
		Game.give(fine)
		got.append(DB.item_name(fine).to_lower())
		Game.say("Something rare is folded up at the bottom.", Color("#7f0000"))
	Game.flags["caskets"] = int(Game.flags.get("caskets", 0)) + 1
	Game.note("open", "casket_" + tier)
	Sfx.jingle("treasure")
	Game.say("Inside: %s. Caskets opened: %d." % [", ".join(got), int(Game.flags.caskets)], Color("#7f0000"))
