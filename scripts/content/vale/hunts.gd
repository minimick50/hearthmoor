extends RefCounted
## Treasure hunts. The scraps are Duchess's, and she is a magpie. Read one, and she comes to see who has got it, and then she shows you where she got it from:
## a hop at a time, and she waits for you, and she never explains. Now and then she loses interest, and the scrap itself says who to ask or where she has gone.
## At the end of it is one of her stashes.
## Game.flags.hunt_easy, hunt_medium and so on: {left: steps to go, kind: "follow", "show" or "perch", n: which one}.

## Where she likes to sit, and how the scrap puts it.
const DIG := {
	"easy": [[71, 68, "Stand at the well in Hearthmoor. Walk five paces south. Look innocent."], [54, 34, "Behind the timber yard, where nobody sweeps."], [27, 25, "In the snibs' own camp, beside their own fire. Be quick."], [36, 108, "In front of a door that has no house."], [82, 91, "The Reeve has visitors once a year. She sits where they stand."], [47, 109, "South of the stones that hum with the wind."], [71, 107, "Where the road ends and the planks begin, at Saltwhistle."], [63, 82, "Half way between the bread and the hens, on the road south of town."]],
	"medium": [[84, 193, "South of the biggest candle in the world, among people who no longer look up."], [35, 138, "Beside a chair that's only sometimes an island."], [100, 248, "In an orchard, by a lid with small bolts."], [63, 11, "By the stairs that go down among the graves."], [112, 222, "Where the Sergeant can see you, but the sand can't."], [104, 95, "By the fire of people who take things. Take this from them."], [29, 116, "The first bell on the Low Road. Don't ring it."]],
	"hard": [[244, 173, "On the giants' hill, where the view is best and the company is worst.", "The Tor"], [233, 232, "Where the ground clears its throat.", "The Geyser Field"], [167, 231, "In a hole that was dug on purpose.", "Hollin's Quarry"], [322, 61, "In the shadow of the largest clock in the world. Mind the hour.", "The Gnomon"], [426, 62, "Among hills that won't be here tomorrow.", "The Walking Dunes"], [458, 122, "Where it's snowed, and it isn't cold, and you could put it on your supper.", "The White Acre"], [344, 128, "Where camels are told to hurry.", "The Dust Ring"], [402, 228, "At the edge of a camp that has almost found what it is looking for.", "Camp Nearly"], [397, 277, "Where the mud has eyes.", "The Wallow"], [461, 195, "Where a river gives up.", "The Long Drop"], [29, 344, "By a church with fish in it.", "The Drowned Abbey"], [413, 101, "Where everybody stops, and nobody stays.", "The Long Halt"], [40, 8, "Where a skeleton would go to feel at home.", "The Bone Yard"], [27, 44, "Beside a tree with a way in.", "The Elder Hollow"]],
	"elite": [[216, 274, "Where something came down, a long time ago, and was never asked to move.", "Starfall"], [127, 318, "In a village with a perfect record. Nobody has ever complained.", "Nobody's Village"], [121, 345, "Under a tree that will never need pruning.", "The Stone Orchard"], [212, 319, "Where people who steal from the dead go to lie down.", "The Raiders' Rest"], [314, 272, "On his lawn. He'll add it to the bill.", "The Counting House Yard"], [243, 300, "Inside a line that somebody keeps moving.", "The Last Straw"], [468, 363, "On the roof of the world, among the tiles.", "The Slates"], [407, 338, "Where smoke is a kind of prayer.", "The Chimney"], [440, 410, "Where the trees turn gold, under a town that's mostly stairs.", "The Underfelt"], [472, 262, "In front of the biggest flowerpot in the world.", "The Great Temple"], [472, 277, "Where they talk about you after you've gone. And before.", "The Whispering Glade"], [465, 35, "Where the sand has teeth.", "The Sinks"], [223, 41, "Among people who are still thawing at the elbows.", "Frostholm"]]}
## Who or what to show it to: npc id or object id.
const SHOW := {
	"easy": [["baker", "Show me to somebody who is up before the sun and never tastes the cake."], ["smith", "Show me to the man who made the hinge, the latch and the noise."], ["sawyer", "Show me to somebody who can count to ten on his fingers, and is proud of it."], ["priest", "Show me to somebody who talks quietly to a full room."], ["millstone", "Use me on the thing that turns all day and never travels, and eats wheat and never grows."], ["well", "Use me on the thing that's full of water and has never had a drink."], ["shipwright", "Show me to somebody who builds things that are always leaving."], ["gaffer", "Show me to somebody older than the bench he isn't sitting on."]],
	"medium": [["crisp", "Show me to somebody with eleven minutes."], ["jory", "Show me to somebody who goes up the ladder, and down the ladder."], ["hale", "Show me to somebody waiting for the relief."], ["holt", "Show me to somebody who counts your weak points out loud."], ["loam", "Show me to the man with one bright eyebrow."], ["thackle", "Show me to somebody who would rather you didn't have me valued."], ["ladder_shut", "Use me on the ladder of somebody who sees people by appointment."]],
	"hard": [["gerda", "Show me to somebody with scorched sleeves and a very large kettle.", "Kettlebeck"], ["edda", "Show me to somebody who files by temperature.", "Kettlebeck"], ["posy", "Show me to somebody who can carry nine mugs.", "Kettlebeck"], ["regent", "Show me to somebody who has been keeping a chair warm for thirty-one years.", "Tamarisk"], ["halfpenny", "Show me to somebody warm, pink and slightly wrinkled.", "Tamarisk"], ["oum", "Show me to somebody who judges you by your socks.", "Tamarisk"], ["harbourmaster", "Show me to somebody whose whole fleet is one ship.", "Tamarisk Harbour"], ["orme", "Show me to somebody who can be cross in nine dead languages.", "Camp Nearly"], ["blunt", "Show me to somebody who has never been lost, only early.", "Camp Nearly"], ["stew", "Show me to somebody who is proud of the brown.", "Camp Nearly"], ["dab", "Show me to somebody who has crossed the sea ninety times, and hated it.", "Damp Landing"], ["nettie", "Show me to somebody who is mostly soot.", "Nettie's Clearing"], ["hermit", "Show me to somebody who moved to a volcano for the quiet.", "Cinder Isle"]],
	"elite": [["glass_idris", "Show me to somebody who has a cup, a jug and no shame.", "Lantern Wells"], ["glass_eamon", "Show me to somebody who only ever sees where he's been.", "Lantern Wells"], ["glass_moth", "Show me to somebody who is kept by lamps.", "Lantern Wells"], ["glass_stroud", "Show me to a professor who is in a hole.", "The Dig"], ["bettany", "Show me to somebody with one foot on the line.", "The Last Straw"], ["dot", "Show me to somebody who wouldn't get up.", "The Forfeit"], ["ottilie", "Show me to the seventh person with the same name.", "Eaveswick"], ["barnaby", "Show me to somebody who looks at everybody as an ingredient.", "Eaveswick"], ["gwenda", "Show me to somebody whose scarf has got out of hand.", "Eaveswick"], ["damper", "Show me to somebody whose worries have been filled in with soot.", "The Chimney"], ["quarter", "Show me to somebody who keeps the hours, and won't give them back.", "Tamarisk"], ["zaffer", "Show me to somebody who is orange to the elbows.", "Tamarisk"]]}
const STEPS := {"easy": [2, 3], "medium": [3, 5], "hard": [4, 6], "elite": [5, 7]}
const FINE := {"easy": ["straw_boater", "paper_crown", "chef_hat", "green_cape", "blue_cape", "yellow_boots"], "medium": ["heirloom_shield", "runner_boots", "cloak_of_leaves", "clever_hat"],
	"hard": ["gilded_helm", "gilded_platebody", "gilded_platelegs", "gilded_shield", "tail_coat", "bicorne", "seven_boots"], "elite": ["kingdom_helm", "kingdom_platebody", "kingdom_platelegs", "kingdom_shield", "ring_compass", "map_cloak"]}
const PLAIN := {"easy": [["coins", 200, 900], ["law_rune", 3, 9], ["chaos_rune", 10, 30], ["steel_bar", 3, 8], ["uncut_sapphire", 1, 2], ["silverthyme_seed", 1, 3], ["oak_plank", 5, 12], ["trout", 6, 14], ["bank_scroll", 1, 2]],
	"medium": [["coins", 1500, 5000], ["law_rune", 10, 30], ["death_rune", 10, 25], ["cobalt_bar", 3, 8], ["uncut_ruby", 1, 2], ["uncut_emerald", 1, 3], ["emberroot_seed", 1, 3], ["willow_plank", 10, 20], ["lobster", 8, 18], ["bank_scroll", 2, 5]],
	"hard": [["coins", 8000, 26000], ["law_rune", 40, 90], ["death_rune", 50, 120], ["verdite_bar", 4, 10], ["uncut_diamond", 1, 2], ["uncut_ruby", 2, 5], ["frostbloom_seed", 1, 3], ["yew_plank", 12, 26], ["swordfish", 12, 26], ["advice_1", 1, 2]],
	"elite": [["coins", 40000, 130000], ["death_rune", 150, 320], ["sunsteel_bar", 3, 8], ["uncut_diamond", 3, 7], ["elder_plank", 12, 28], ["shark", 16, 34], ["advice_2", 1, 2]]}

static func tier_of(item: String) -> String: return item.get_slice("_", 1)
static func now(tier: String) -> Dictionary: return Game.flags.get("hunt_" + tier, {})

## How many hops she takes you for, and how many when you have had to find her first.
const HOPS := {"easy": 5, "medium": 7, "hard": 9, "elite": 11}
const FROM_PERCH := 3

static func _next(tier: String, left: int) -> Dictionary:
	var was: String = now(tier).get("kind", "")
	var kind: String = ["follow", "follow", "show", "perch"].filter(func(k: String) -> bool: return k != was or k == "follow").pick_random()
	# It begins and ends with Duchess herself.
	if left <= 1 or was == "": kind = "follow"
	var h := {"left": left, "kind": kind, "n": _pick(SHOW[tier] if kind == "show" else DIG[tier], int(now(tier).get("n", -1)))}
	Game.flags["hunt_" + tier] = h
	return h

## Only places that the player has already been to, and not the same one twice in a row. The harder rows end with the name of the place.
static func _pick(rows: Array, last: int) -> int:
	var been: Dictionary = Game.record.get("visit", {})
	var l: Array = range(rows.size()).filter(func(i: int) -> bool: return i != last and (not rows[i][-1] in _places() or been.has(rows[i][-1])))
	return l.pick_random() if not l.is_empty() else randi() % rows.size()
static func _places() -> Array: return Game.world.map.areas.map(func(a: Dictionary) -> String: return a.name)

static func read(item: String) -> void:
	rested()
	var tier := tier_of(item)
	var h := now(tier)
	if h.is_empty(): h = _next(tier, randi_range(STEPS[tier][0], STEPS[tier][1]))
	# Hunts from before 6.5 said where to dig.
	if h.kind in ["dig", "feel"]: h["kind"] = "follow"
	match h.kind:
		"perch": Game.say(DIG[tier][int(h.n)][2], Color("#5a3a1a"))
		"show": Game.say(SHOW[tier][int(h.n)][1], Color("#5a3a1a"))
		"fight": Game.say("The scrap says: THEY ARE BEHIND YOU.", Color("#5a3a1a"))
		"follow": call_her(tier, int(h.get("hops", HOPS[tier])))

# ---------------------------------------------------------------- following her
const QUIPS := ["Chak!", "Chak-chak.", "Chak?", "*looks at your buttons*", "*hops on the spot*", "*pretends she's a very large blackbird*", "*picks up a twig, and gives it to you with her eyes*", "Chak chak chak chak."]
const NOT_HER := ["That's Kevin. He's got nothing.", "That isn't her. He looks embarrassed for both of you.", "It's a crow in a waistcoat. You apologise.", "Not her. This one's looking at your boots."]
static var bird: Npc
static var _tier := ""
static var _hops := 0
static var _since := 0
static var _others: Array = []

static func following() -> bool: return is_instance_valid(bird)

static func call_her(tier: String, hops: int) -> void:
	var p: Player = Game.player
	if following() and _tier == tier: Game.say("She's %s. She's waiting. She isn't good at it." % where()); return
	if Game.aboard: Game.say("She won't fly out over the water after you. Read it on dry land."); return
	send_away()
	var at := _landing(p.tile, 4, 7)
	if at == Vector2i(-1, -1): Game.say("There's nowhere here for her to land. Try somewhere with a bit more room."); return
	_tier = tier
	_hops = hops
	bird = _bird(at, "Duchess", "A magpie. She's looking at your buttons.")
	bird.say("Chak!", 2.5)
	_since = Game.ticks
	Sfx.play("squeak", 0.6)
	Game.say("There's a rattle overhead, and Duchess comes down to see who's got her scrap. Follow her.", Color("#7f0000"))

static func _bird(at: Vector2i, called: String, looks: String) -> Npc:
	var n := Game.world._add_npc("duchess", at, 0)
	n.temp = true
	n.scripted = true
	n.def = n.def.duplicate()
	n.def.name = called
	n.def.examine = looks
	n.def.options = ["Follow"]
	n.def.scale = 1.5
	Game.world._wake()
	return n

static func send_away() -> void:
	for n: Variant in [bird] + _others: if is_instance_valid(n): Game.world.remove_npc(n)
	bird = null
	_others.clear()

## Somewhere in the open that can be walked to, not too near and not too far.
static func _landing(from: Vector2i, near: int, far: int, way := Vector2.ZERO) -> Vector2i:
	var w: World = Game.world
	for go in 60:
		var a := randf() * TAU if way == Vector2.ZERO or go > 30 else way.angle() + randf_range(-0.8, 0.8)
		var t := from + Vector2i(Vector2.from_angle(a) * randf_range(near, far))
		# Right at somebody's feet isn't leading them anywhere.
		if maxi(absi(t.x - Game.player.tile.x), absi(t.y - Game.player.tile.y)) >= 4 and _suits(t, go < 45): return t
	# In a tight place she has a proper look round.
	var l: Array = []
	for z in range(-far - 3, far + 4): for x in range(-far - 3, far + 4): if maxi(absi(x), absi(z)) >= 3: l.append(from + Vector2i(x, z))
	l.shuffle()
	for apart: int in [near, 3]: for t: Vector2i in l: if maxi(absi(t.x - Game.player.tile.x), absi(t.y - Game.player.tile.y)) >= apart and _suits(t, false): return t
	return Vector2i(-1, -1)

static func _suits(t: Vector2i, fussy: bool) -> bool:
	var w: World = Game.world
	if not w.map.inside(t.x, t.y) or w.is_blocked(t) or w.object_at(t) != null or not w.same_floor(t, Game.player.tile) or not w.paths.same_area(Game.player.tile, t): return false
	# She has been shut in a pantry before.
	if fussy and t.y < MapData.SURFACE_H and w.map.g(t.x, t.y) in MapData.FLOORS: return false
	var path := w.find_path(Game.player.tile, t)
	return not path.is_empty() and path.size() <= 32

static func where() -> String:
	var d := Vector2(bird.tile - Game.player.tile)
	return "%d paces to the %s" % [maxi(1, roundi(d.length())), ["east", "south-east", "south", "south-west", "west", "north-west", "north", "north-east"][wrapi(roundi(d.angle() / (TAU / 8.0)), 0, 8)]]

static func tick() -> void:
	if not following():
		_perched()
		return
	var p: Player = Game.player
	if not Game.has("scrap_" + _tier) or now(_tier).get("kind", "") != "follow" or p.dying: send_away(); return
	if Game.ticks - _since > 160 or bird.dist(p.tile) > 45 or not Game.world.same_floor(bird.tile, p.tile):
		Game.flags["hunt_" + _tier]["hops"] = _hops
		send_away()
		Game.say("Duchess gets bored, and goes. Read the scrap, and she'll come back.")
		return
	for o: Npc in _others.duplicate():
		if is_instance_valid(o) and o.dist(p.tile) <= 2: Game.say(NOT_HER.pick_random()); _others.erase(o); _fly(o, _landing(o.tile, 6, 9)); Game.world.later(4, func() -> void: if is_instance_valid(o): Game.world.remove_npc(o))
	if Game.ticks % 12 == 0: bird.say(QUIPS.pick_random(), 2.0)
	if bird.dist(p.tile) <= 2: _hop()

static func _fly(n: Npc, to: Vector2i) -> void:
	if to == Vector2i(-1, -1): return
	n.travel([to] as Array[Vector2i])
	if n.model != null and DisplayServer.get_name() != "headless":
		var tw := n.model.create_tween()
		tw.tween_property(n.model, "position:y", 2.6, 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.tween_property(n.model, "position:y", 0.0, 0.30).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	Sfx.play("squeak", 0.4)

static func _hop() -> void:
	_since = Game.ticks
	for o: Variant in _others: if is_instance_valid(o): Game.world.remove_npc(o)
	_others.clear()
	if _hops <= 0:
		_there()
		return
	_hops -= 1
	Game.flags["hunt_" + _tier]["hops"] = _hops
	var from := bird.tile
	var to := _landing(from, 8, 13, Vector2(from - Game.player.tile))
	if to == Vector2i(-1, -1): _there(); return
	# On a harder hunt she has friends round, half way.
	if _tier in ["hard", "elite"] and _hops == int(HOPS[_tier]) / 2:
		for k in 2:
			var at := _landing(from, 7, 12)
			if at == Vector2i(-1, -1): continue
			var o := _bird(from, "Magpie", ["A magpie. He's looking at a cloud.", "A magpie. She's looking at your boots."][k])
			_others.append(o)
			_fly(o, at)
		bird.def.name = "Magpie"
		Game.say("Three magpies go up at once, and come down in three different places. Only one of them was ever looking at your buttons.", Color("#7f0000"))
	else: bird.def.name = "Duchess"
	_fly(bird, to)

## She has stopped, and she is standing on it.
static func _there() -> void:
	var tier := _tier
	Game.flags["hunt_" + tier].erase("hops")
	bird.say("Chak.", 2.0)
	var b := bird
	bird = null
	Game.world.later(6, func() -> void: if is_instance_valid(b): Game.world.remove_npc(b))
	Game.player.model.play("bend", 0.8)
	if tier in ["hard", "elite"] and randf() < 0.35: _ambush(tier)
	else: _found(tier)

## The scrap said where she would be, and there she is.
static func _perched() -> void:
	if Game.ticks % 4 != 0: return
	for tier: String in DIG:
		var h := now(tier)
		if h.is_empty() or h.kind != "perch" or not Game.has("scrap_" + tier): continue
		var r: Array = DIG[tier][int(h.n)]
		var t := Vector2i(r[0], r[1])
		if maxi(absi(t.x - Game.player.tile.x), absi(t.y - Game.player.tile.y)) > 5: continue
		h["kind"] = "follow"
		h["hops"] = FROM_PERCH
		call_her(tier, FROM_PERCH)
		return

## Called when a scrap is used on something or somebody.
static func shown(e: Entity, item: String) -> void:
	var tier := tier_of(item)
	var h := now(tier)
	if h.is_empty(): Game.say("You should read it first."); return
	if h.kind == "show" and SHOW[tier][int(h.n)][0] == e.id: _found(tier)
	elif e is Npc: Game.say("%s looks at the scrap, and then at you, and shrugs." % (e as Npc).def.name)
	else: Game.say("Nothing happens.")

## Somebody else has been following her as well.
static func _ambush(tier: String) -> void:
	var p := Game.player.tile
	var at := p
	for d: Vector2i in Paths.STEPS: if Game.world.can_step(p, d) and not Game.world.is_blocked(p + d): at = p + d; break
	var n := Game.world._add_npc("rival_" + tier, at, 0)
	n.temp = true
	Game.world._wake()
	n.target = Game.player
	n.say(["That's my magpie.", "I've been following you for days. You're very slow.", "Half each? No. All each."].pick_random())
	Game.flags["hunt_" + tier]["kind"] = "fight"
	Game.say("Somebody has been letting you do the walking.", Color("#7f0000"))

static func killed(id: String) -> void:
	if not id.begins_with("rival_"): return
	var tier := id.trim_prefix("rival_")
	if now(tier).get("kind", "") == "fight" and Game.has("scrap_" + tier): _found(tier)

## A rival who was left behind has gone home. The scrap goes back to being a scrap.
static func rested() -> void:
	for tier: String in ["hard", "elite"]:
		if now(tier).get("kind", "") == "fight" and not Game.world.npcs.any(func(n: Npc) -> bool: return n.id == "rival_" + tier): _next(tier, int(now(tier).left))

static func _found(tier: String) -> void:
	var left := int(now(tier).left) - 1
	Game.note("search", "scrap_" + tier)
	Sfx.jingle("task_done")
	if left > 0:
		_next(tier, left)
		Game.say("There's another scrap. %s" % ("She's nearly told you all of it." if left == 1 else "There's more to it, then. Read it."), Color("#7f0000"))
		return
	Game.flags.erase("hunt_" + tier)
	Game.remove_item("scrap_" + tier)
	Game.give("casket_" + tier)
	Game.say("She stands on one foot, and there it is: one of her stashes. She lets you have it. She's got others.", Color("#7f0000"))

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
		got.append(Count.items(r[0], n))
	if randf() < {"easy": 0.28, "medium": 0.22, "hard": 0.2, "elite": 0.18}[tier]:
		var fine: String = FINE[tier].pick_random()
		Game.give(fine)
		got.append(Count.thing(fine))
		Game.say("Something rare is folded up at the bottom.", Color("#7f0000"))
	Game.flags["caskets"] = int(Game.flags.get("caskets", 0)) + 1
	Game.note("open", "casket_" + tier)
	Sfx.jingle("treasure")
	Game.say("Inside: %s. Stashes opened: %d." % [", ".join(got), int(Game.flags.caskets)], Color("#7f0000"))

## A new game, or an old one: nobody is following anybody.
static func forget() -> void: bird = null; _others.clear(); _tier = ""
