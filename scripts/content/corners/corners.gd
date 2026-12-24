extends Pack
## Odd corners: small scenes out in the places where there was nothing but grass, each with something to look at. Also the Green,
## south of the shops in Hearthmoor, where the people who have something to shout about can shout it.
const Clear := preload("res://scripts/content/vale/rows.gd")
const T := MapData.T

func _init() -> void: id = "corners"

## id: [name, x, z, what you look at, how much room it takes, "at a glance", ["when you look properly", ...], a skill it teaches a little of,
## [[what stands around it, x and z from there, turn, how big], ...]]. New ones go at the end, because each has a bit in Game.flags.corners.
const ALL := {
	"tea": ["Tea for four", 247, 354, "la_teatable", [1, 1], "A table, four chairs and one guest.", ["Four chairs, four cups and a scarecrow. Three of the cups are clean.", "The scarecrow isn't saying anything."], "cooking",
		[["chair", -1.3, 0.0, 90, 1.0], ["chair", 1.3, 0.0, -90, 1.0], ["chair", 0.0, 1.3, 180, 1.0], ["scarecrow", 0.0, -1.5, 0, 1.0], ["tea_urn", 2.6, -1.4, -20, 1.0], ["flowers", -2.4, 1.8, 0, 1.0], ["basket", -2.2, -1.2, 30, 1.0]]],
	"bath": ["Private bath", 143, 214, "bathtub", [2, 1], "It's outdoors, behind a wall, and very well hidden from the west.", ["There's a perfectly good bath-house on the other side of that wall.", "A note on the tap says: DO NOT TELL BASIL."], "agility",
		[["washing_line", 0.5, -2.2, 0, 1.0], ["towels", 2.6, 0.2, 90, 1.0], ["hat_stand", -1.6, 0.4, 0, 1.0], ["stove_cold", 3.4, -1.6, -40, 0.8], ["flowers", -2.2, 2.0, 0, 1.0]]],
	"point": ["Broken cart", 66, 160, "tr_cart_broken", [2, 1], "One wheel has gone to get help.", ["The sign says TALLOWGATE, and it points out to sea.", "Somebody has written underneath: WELL, IT HAS A POINT."], "construction",
		[["tr_sign_broken", -2.4, 0.4, 25, 1.0], ["haybale", 2.8, 0.2, 10, 1.0], ["haybale", 2.4, 1.4, -35, 1.0], ["sacks", -0.8, 1.6, 0, 1.0], ["life_bird", 2.8, 0.2, 0, 1.0, 0.7]]],
	"window": ["Telescope", 82, 243, "glass_telescope", [1, 1], "It's on the lawn, and it isn't pointing at the sky.", ["It's pointing at somebody's window.", "In the window there's another telescope."], "magic",
		[["la_deckchair", 1.8, 0.8, 30, 1.0], ["table", -1.7, 0.6, 0, 0.8], ["coffee_pot", -1.7, 0.6, 40, 0.3, 0.75], ["bush", -2.8, -1.2, 0, 1.2], ["bush", 2.8, -1.6, 90, 1.0]]],
	"queue": ["Coach stop", 246, 258, "ha_bench", [2, 1], "A bench, an umbrella and a great deal of patience.", ["The sheet says there's a coach every hour. It doesn't say which hour.", "The coach is behind the bench. It's waiting too."], "sailing",
		[["umbrella_stand", 2.0, 0.0, 0, 1.0], ["luggage", -1.8, 0.4, 20, 1.0], ["coach", 0.5, -2.8, 90, 1.0], ["lamp_unlit", 3.0, 0.8, 0, 1.0], ["flowers", -3.2, -0.6, 0, 1.0]]],
	"pens": ["Very small headstone", 340, 263, "small_headstone", [1, 1], "Four graves, all of them about the size of a pen.", ["HERE LIE FOUR PENS. THEY RAN DRY IN THE SERVICE OF THE HOUSE.", "The fifth place has been dug already. It's got a number on it."], "prayer",
		[["small_headstone", 1.1, 0.0, 4, 1.0], ["small_headstone", 2.2, 0.1, -5, 1.0], ["small_headstone", 3.3, 0.0, 3, 1.0], ["sands_digpit", 4.6, 0.6, 0, 0.6], ["spade_stuck", 5.2, 0.3, 0, 1.0], ["ledger_stack", -1.5, 0.2, 15, 1.0], ["tree_dead", -2.8, -1.8, 0, 1.0]]],
	"under": ["Hole", 230, 272, "sands_digpit", [1, 1], "Somebody wanted to know what's under a fallen star.", ["Under the star there's a hole.", "The notebook beside it says: AS I THOUGHT."], "mining",
		[["sands_rubble", 1.8, 0.6, 0, 1.2], ["wheelbarrow", -1.7, 0.5, 60, 1.0], ["crate", 0.4, -1.7, 10, 1.0], ["glass_star_off", 2.6, -1.4, 0, 0.8], ["tent", -3.0, -2.2, 30, 0.9]]],
	"punt": ["Punt", 77, 298, "punt", [3, 2], "It's a long way from any water.", ["It was in the water when it was tied up. It's the water that left.", "It's still tied up, in case."], "fishing",
		[["bollard", -1.6, 0.6, 0, 1.0], ["boot_case", 4.2, 0.4, -20, 0.8], ["reeds", -2.4, -1.4, 0, 1.0], ["reeds", 4.6, 2.2, 0, 1.2], ["basket", 1.0, 2.6, 0, 1.0]]],
	"cards": ["Card table", 228, 330, "card_table", [1, 1], "Two hands of cards, both face up.", ["They'd both cheated.", "They'd both cheated the same way, and neither of them had noticed until the end."], "thieving",
		[["chair", -1.4, 0.2, 80, 1.0], ["chair", 1.6, -0.3, -120, 1.0], ["glass_awning", 0.0, 0.0, 0, 1.2], ["rum_pile", 2.6, 1.4, 20, 0.8], ["glass_shards", -2.2, 1.4, 0, 1.0]]],
	"sheep": ["Bench with a view of sheep", 171, 309, "bench", [2, 1], "Three glass sheep are looking at the bench.", ["You sit down for a minute. It's nice here.", "There were two of them when you sat down."], "hunter",
		[["glass_statue_sheep", -1.6, 2.2, 160, 1.0], ["glass_statue_sheep", 0.6, 2.8, 185, 1.0], ["glass_statue_sheep", 2.8, 2.0, 200, 1.0], ["glass_tuft", -2.4, 0.6, 0, 1.0], ["glass_tuft", 3.4, 0.4, 0, 1.2]]],
	"door": ["Door", 176, 349, "shut_door", [1, 1], "A door in the sand, with nothing on either side of it.", ["It's locked. You could walk round it.", "You walk round it. It's locked from this side too."], "crafting",
		[["boot_scraper", 0.2, 1.3, 0, 0.6], ["planter", -1.4, 0.4, 0, 1.0], ["planter", 1.4, 0.4, 0, 1.0], ["letterbox", 2.4, 1.0, -15, 1.0], ["glass_lantern", -2.2, 1.0, 0, 1.0]]],
	"swing": ["Swing", 278, 360, "tree_swing", [1, 1], "There's no wind.", ["It's going, a little.", "You stop it with one hand. You're polite about it, and you go away."], "agility",
		[["tree_dead", 2.6, -1.8, 0, 1.1], ["tree_dead", -2.8, -1.0, 90, 0.9], ["bench", -0.4, 2.4, 180, 1.0], ["boot_case", 2.2, 1.6, 40, 0.7]]],
	"palms": ["Hammock", 429, 25, "hammock", [2, 1], "It's between two palms, exactly a hammock apart.", ["Nobody planted them. They grew here because they'd heard about the hammock.", "There's a book in it, open at the last page but one."], "woodcutting",
		[["sands_palm_tall", -1.0, 0.2, 0, 0.8], ["sands_palm_tall", 2.0, 0.2, 140, 0.85], ["table", 0.4, 1.9, 10, 0.7], ["sands_jar", 0.4, 1.9, 0, 0.6, 0.65], ["sands_scrub", 3.4, -1.2, 0, 1.0]]],
	"salt": ["Snowman", 442, 129, "snowman", [1, 1], "In this heat?", ["It's salt. All of it. He's been here for years, and he's never lost an inch.", "He tastes exactly the way you'd expect. You didn't have to check."], "cooking",
		[["wheelbarrow", 1.8, 0.6, -30, 1.0], ["rake_stuck", -1.3, 0.4, 0, 1.0], ["sands_saltheap", 2.6, -1.8, 0, 0.7], ["sands_saltheap", -2.4, -1.2, 60, 0.5], ["salt_pan", -2.6, 1.8, 0, 1.0]]],
	"piano": ["Piano", 450, 140, "piano", [2, 2], "It's a very long way from a parlour.", ["It's in tune. That's the worrying part.", "There's a stool, and it's still warm. But then, so is everything out here."], "crafting",
		[["egg_stool", 0.4, 2.0, 0, 0.7], ["sands_lantern", -1.6, 0.4, 0, 1.0], ["sands_rug_b", 0.5, 2.4, 0, 1.0], ["sands_scrub", 3.2, -0.8, 0, 1.0], ["life_bird", 0.4, -0.2, 0, 1.0, 1.55]]],
	"slippers": ["Pair of slippers", 193, 160, "big_slippers", [3, 3], "They're the size of rowing boats, and they've been left neatly side by side.", ["They'd be by the door, if you knew which of these hills was the door.", "One of them has been darned with rope."], "smithing",
		[["big_pot", 4.6, -1.0, 0, 0.8], ["gorse", -1.8, 1.8, 0, 1.0], ["gorse", 4.2, 3.2, 0, 0.9], ["tor_stack", -3.0, -1.8, 0, 0.7]]],
	"suitcase": ["Suitcase", 135, 163, "luggage", [1, 1], "Packed, strapped, and with a label on.", ["The label says: ANYWHERE.", "It's got this far."], "sailing",
		[["bollard", 1.6, 0.8, 0, 1.0], ["bench", -2.0, 0.4, 0, 1.0], ["flotsam", 2.4, 2.4, 0, 1.0], ["lamp_post", -3.4, 0.6, 0, 1.0], ["gorse", 3.0, -1.6, 0, 1.0]]],
	"second": ["Second-largest candle", 45, 174, "great_candle", [2, 2], "It's facing the wall.", ["It's the second-largest candle in Tallowgate. Nobody talks about it.", "Somebody comes out here and polishes it, though."], "firemaking",
		[["ladder", 2.3, 0.4, -20, 1.0], ["bucket_stand", 3.2, 1.6, 0, 1.0], ["bench", -2.4, 2.4, 160, 1.0], ["planter", -0.6, 2.6, 0, 1.0], ["planter", 1.8, 2.6, 0, 1.0]]],
	"medal": ["Decorated dummy", 317, 184, "dummy", [1, 1], "A training dummy, retired, with a medal.", ["The medal says: IT NEVER ONCE FELL OVER.", "It's got the better deckchair, too."], "defence",
		[["la_deckchair", 1.8, 0.4, -10, 1.0], ["la_deckchair", -1.8, 0.4, 15, 0.9], ["la_teatable", 0.4, 1.9, 0, 0.8], ["la_parasol", 3.2, -0.8, 0, 1.0], ["la_roses", -3.0, -0.8, 0, 1.0]]],
	"park": ["Tree", 141, 231, "tr_sapling", [1, 1], "It's got a fence of its own.", ["The sign says PARK.", "Another sign says NO BALL GAMES. A third says that the first two are on order from Tallowgate."], "farming",
		[["bench", -0.3, 2.6, 180, 1.0], ["lot_sign", 1.8, 1.8, -15, 1.0], ["planter", -2.2, 1.6, 0, 1.0], ["hedge", -0.8, -1.4, 0, 1.0], ["hedge", 0.8, -1.4, 0, 1.0], ["hedge", -2.0, -0.4, 90, 1.0], ["hedge", 2.0, -0.4, 90, 1.0]]],
	"coffee": ["Coffee pot", 208, 231, "coffee_pot", [1, 1], "Somebody has put it down on a very small geyser.", ["It's ready every eleven minutes, whether you like it or not.", "There are nine cups, and rings on everything."], "herblore",
		[["geyser_pad", 0.0, 0.0, 0, 0.5], ["crate", 1.7, 0.4, 20, 1.0], ["crate", -1.6, 0.7, -10, 1.0], ["table", 0.4, -1.9, 0, 0.9], ["heather_a", 2.8, -1.0, 0, 1.0], ["heather_b", -2.8, -0.8, 0, 1.0]]],
	"lunch": ["Desk", 293, 288, "table", [1, 1], "Ledgers, a chair and a note.", ["The note says: BACK AT ONE.", "The ledger's open at the day he left. There's grass growing through the chair."], "slayer",
		[["chair", 0.2, 1.4, 170, 1.0], ["ledger_stack", 1.6, 0.0, 15, 1.0], ["ledger_stack", -1.6, -0.3, -30, 1.0], ["ledger_stack", -1.9, 1.0, 70, 0.9], ["hat_stand", 2.6, 1.2, 0, 1.0], ["grass_tuft", 0.2, 1.4, 0, 1.2]]],
	"scraper": ["Boot scraper", 45, 312, "boot_scraper", [2, 1], "It's in the middle of a bog.", ["There's hope for everybody.", "You scrape your boots. You take one step. You think about that."], "construction",
		[["umbrella_stand", -1.4, -0.4, 0, 1.0], ["bog_oak", 3.6, -1.6, 0, 1.0], ["reeds", -2.6, 1.4, 0, 1.0], ["reeds", 2.6, 1.8, 50, 1.1], ["stepping_stone", 0.4, 1.3, 0, 1.0], ["stepping_stone", 0.6, -1.4, 40, 1.0]]],
	"beet": ["Very large beetroot", 251, 334, "beet_plant", [1, 1], "It has a rosette.", ["The rosette says SECOND.", "You look round, carefully, for the first."], "farming",
		[["wheelbarrow", 1.6, 0.8, -40, 1.0], ["scarecrow", -1.8, -0.6, 20, 1.0], ["haybale", 2.6, -1.4, 15, 1.0], ["haybale", 1.4, -1.8, -10, 1.0], ["spade_stuck", -1.2, 1.2, 0, 1.0]]],
	"view": ["Easel", 340, 356, "camp_easel", [1, 1], "It's a painting of the view.", ["It's a good likeness: grey, with grey behind it.", "The card says SOLD. You look up. It's been taken away, and somebody has left another one."], "crafting",
		[["egg_stool", 0.4, 1.4, 0, 0.6], ["lot_sign", 1.9, 0.4, -10, 1.0], ["crate", -1.6, 0.8, 15, 0.9], ["tree_dead", 2.8, -2.0, 0, 1.0], ["framed_threat", -1.6, 0.8, 0, 1.0, 0.65]]],
	"stove": ["Stove", 459, 418, "stove_lit", [1, 1], "It's lit, and there's nobody about.", ["In front of it there's a puddle, a scarf, two bits of coal and a hat.", "He did say that he was cold."], "firemaking",
		[["hat_pile", 0.2, 1.7, 0, 0.7], ["frost_patch", 0.2, 1.8, 0, 0.8], ["chair", 1.6, 1.2, -120, 1.0], ["woodpile", -1.9, 0.0, 90, 1.0], ["snowman", 3.4, 2.4, -140, 1.0], ["snow_pine", -3.2, -1.8, 0, 1.0]]],
	"armchair": ["Armchair", 493, 319, "la_armchair", [1, 1], "It's facing the wind.", ["It's the last comfortable thing for four miles, and it knows.", "You find eleven coins, a button and somebody's knitting. You put back the knitting."], "hitpoints",
		[["lamp_unlit", 1.4, -0.4, 0, 0.9], ["ledger_stack", -1.3, 0.3, 10, 0.8], ["snow_drift", -2.4, -1.4, 0, 0.8]]]}
const FLAT := ["flowers", "towels", "hat_pile", "frost_patch", "sands_rug_b", "geyser_pad", "stepping_stone", "grass_tuft", "glass_awning", "life_bird", "coffee_pot", "sands_jar", "glass_tuft", "heather_a", "heather_b", "framed_threat"]

func tables() -> Dictionary:
	var things := {}
	for k: String in ALL:
		var c: Array = ALL[k]
		things["corner_" + k] = {"name": c[0], "model": c[3], "opt": ["Look-at"], "ex": c[5], "size": c[4], "h": 1.4}
	things["corner_beet"]["scale"] = 2.2
	things["corner_second"]["scale"] = 0.42
	things["corner_slippers"]["scale"] = 1.9
	return {"OBJECTS": things, "DIARIES": {"corners": {"name": "Odd Corners", "tiers": {
		"easy": {"tasks": [["oc_e1", "Look at 4 odd corners", {"do": ["corner", ""], "n": 4}]], "rewards": {"items": [["advice_1", 2], ["coins", 1500]]}},
		"medium": {"tasks": [["oc_m1", "Look at 14 odd corners", {"do": ["corner", ""], "n": 14}]], "rewards": {"items": [["advice_1", 5], ["coins", 12000]]}},
		"hard": {"tasks": [["oc_h1", "Look at all %d" % ALL.size(), {"do": ["corner", ""], "n": ALL.size()}]], "rewards": {"items": [["advice_2", 6], ["coins", 60000]]}}}}}}

func build(m: MapData) -> void:
	for k: String in ALL:
		var c: Array = ALL[k]
		m.obj("corner_" + k, c[1], c[2])
		for j in c[4][1]: for i in c[4][0]: m.taken[m.idx(c[1] + i, c[2] + j)] = 1
		for q: Array in c[8]:
			var x: float = c[1] + 0.5 + q[1]
			var z: float = c[2] + 0.5 + q[2]
			if not ResourceLoader.exists("res://assets/models/%s.glb" % q[0]): continue
			m.put(q[0], x, z, q[3], q[4], q[5] if q.size() > 5 else 0.0, not q[0] in FLAT)
			m.taken[m.idx(int(x), int(z))] = 1
	_green(m)

## The Green: a lawn between the shops and Tansy's garden.
func _green(m: MapData) -> void:
	for a: Array in [["tide_bell", 71.5, 79.9, 0, 1.0], ["crate_stack", 72.8, 79.8, 10, 1.0], ["map_table", 69.6, 80.0, 0, 1.0], ["flag_line", 74.6, 79.4, 0, 1.0], ["handbells", 77.6, 79.8, 0, 1.0], ["barrel", 79.0, 80.0, 0, 1.0], ["bench", 70.5, 83.0, 180, 1.0], ["bench", 77.5, 83.0, 180, 1.0], ["planter", 66.5, 80.5, 0, 1.0], ["planter", 66.5, 82.5, 0, 1.0], ["planter", 81.0, 80.5, 0, 1.0]]:
		m.put(a[0], a[1], a[2], a[3], a[4], 0.0, a[0] != "flag_line")
		m.taken[m.idx(int(a[1]), int(a[2]))] = 1
	for a: Array in [[68.2, 83.3], [73.4, 83.2], [74.4, 83.4], [80.2, 83.2], [82.4, 82.0], [67.6, 79.5]]: m.put("flowers", a[0], a[1], a[0] * 77.0, 1.0)
	m.path([[64, 81], [80, 81]], 2, T.PATH)

# ---------------------------------------------------------------- looking
static func seen() -> int: return int(Game.flags.get("corners", 0))
static func count() -> int:
	var n := 0
	for i in ALL.size(): if seen() & (1 << i): n += 1
	return n

func act(o: WorldObject, _opt: String) -> bool:
	if not o.id.begins_with("corner_"): return false
	var k := o.id.trim_prefix("corner_")
	var c: Array = ALL[k]
	for l: String in c[6]: Game.say(l)
	var bit := 1 << ALL.keys().find(k)
	if seen() & bit: return true
	Game.flags["corners"] = seen() | bit
	Sfx.play("quest")
	Game.add_xp(c[7], 40.0 + 12.0 * Game.lvl(c[7]))
	Game.say("An odd corner. That's %d of %d." % [count(), ALL.size()], Color("#7f0000"))
	Game.note("corner", k)
	return true

# ---------------------------------------------------------------- pictures and checks
func shots(t: Node) -> void:
	for k: String in ALL: t.go(ALL[k][1], ALL[k][2] + 1, 0, 34, 13); await t.snap("corner_" + k)
	t.go(73, 81, 0, 40, 20); await t.snap("green")

func test(t: Node) -> void:
	t.fresh(50)
	Game.flags.erase("corners")
	var missing: Array = []
	for k: String in ALL: for q: Array in ALL[k][8] + [[ALL[k][3]]]: if not ResourceLoader.exists("res://assets/models/%s.glb" % q[0]): missing.append(q[0])
	t.check(missing.is_empty(), "every odd corner has everything in it: %s" % [missing])
	var bad: Array = []
	for o: WorldObject in Game.world.objects:
		if not o.id.begins_with("corner_"): continue
		# The ground under it, and a free tile beside it that belongs to the land around.
		var sz: Vector2i = WorldObject.footprint({"id": o.id, "rot": 0})[0]
		var beside := false
		for j in range(-1, sz.y + 1): for i in range(-1, sz.x + 1): if Game.world.paths.area_at(o.tile + Vector2i(i, j)) == Game.world.paths.area_at(o.tile + Vector2i(sz.x + 1, sz.y + 1)): beside = true
		if Game.world.map.g(o.tile.x, o.tile.y) in MapData.NO_WALK or not beside: bad.append(o.id)
		var had := count()
		act(o, "Look-at")
		if count() != had + 1: bad.append(o.id + " twice")
		act(o, "Look-at")
		if count() != had + 1: bad.append(o.id + " counts again")
	t.check(bad.is_empty() and count() == ALL.size(), "all %d odd corners are there to be found, once each: %s" % [ALL.size(), bad])
	t.check(int(Game.record.corner.values().reduce(func(a: int, b: int) -> int: return a + b, 0)) == ALL.size(), "and the Log counts them")
