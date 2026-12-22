extends RefCounted
## Number Thirteen: its map, its people and its things.
const T := MapData.T
const ZONE := "Number Thirteen"
const W := 119
const H := 19
## The first room starts here, and each one is this far from the last.
const FIRST := 17
const STEP := 16
const ROOM := Vector2i(13, 12)
const HALL := Rect2i(97, 2, 20, 14)
const FIGHTS := ["hallway", "twins", "cellar"]
const WORKS := ["pantry", "boiler", "glasshouse", "gallery", "library"]
const NAMES := {"hallway": "The Front Hall", "twins": "The Nursery", "cellar": "The Coal Cellar", "pantry": "The Pantry", "boiler": "The Boiler Room", "glasshouse": "The Glasshouse", "gallery": "The Long Gallery", "library": "The Library", "lady": "The Dining Room"}
const TIERS := [["The small hours", 40], ["The long night", 70], ["The whole night", 100]]
const TIER_LEVEL := [40, 70, 100]
const SWELL := [1.0, 2.2, 3.7]
const RUNES := ["Air", "Water", "Earth", "Fire"]
const KEEP := ["n13_slippers", "n13_lamp", "n13_keys", "n13_poker", "n13_broom", "n13_bell_bow"]

static func tables(step: Callable) -> Dictionary:
	var npcs := {
		"n13_pym": {"name": "Mr. Pym", "examine": "The lodger. He pays his rent, and he does not ask.", "model": "human", "look": "n13_pym", "options": ["Talk-to", "Go-in", "Best-times"]},
		"n13_mate": {"name": "Adventurer", "examine": "They said yes before they had heard the question.", "model": "human", "look": "gi_helper", "options": ["Feed", "Cheer-on"], "called": true},
		"n13_sheet": {"name": "Restless dust sheet", "examine": "There is nothing under it. It is quite hurt that you looked.", "model": "dust_sheet", "float": true, "level": 40, "hp": 24, "speed": 4, "style": "magic", "range": 5, "element": "fire"},
		"n13_chair": {"name": "The good armchair", "examine": "Nobody is allowed to sit in it. It sees to that.", "model": "armchair", "level": 45, "hp": 55, "speed": 6, "style": "melee", "element": "fire", "guard": {"ranged": 1.3}},
		"n13_left": {"name": "Miss Left", "examine": "She does everything first.", "model": "human", "look": "n13_left", "scale": 0.86, "level": 48, "hp": 75, "speed": 4, "style": "melee"},
		"n13_right": {"name": "Miss Right", "examine": "She does everything second, and better.", "model": "human", "look": "n13_right", "scale": 0.86, "level": 48, "hp": 75, "speed": 4, "style": "ranged", "range": 6},
		"n13_rat": {"name": "Cellar rat", "examine": "It has been eating coal. It is mostly coal now.", "model": "rat", "tint": {"body": "#26221f"}, "scale": 1.3, "level": 36, "hp": 15, "speed": 4, "style": "melee", "element": "water"},
		"n13_lady": {"name": "The Landlady", "examine": "She has heard that you are not on the list.", "model": "human", "look": "n13_lady", "scale": 1.9, "size": 2, "level": 60, "hp": 430, "speed": 5, "style": "melee", "alt": "magic", "range": 8, "boss": true}}
	for k: String in ["n13_sheet", "n13_chair", "n13_left", "n13_right", "n13_rat", "n13_lady"]: npcs[k].merge({"called": true, "atk": 40, "def": 30, "max": 5, "respawn": 5, "always": [], "drops": [], "where": "Number Thirteen, in Tallowgate, some of the time"})
	var things := {
		"n13_door": {"name": "Number Thirteen", "model": "n13_front", "opt": ["Knock", "Look-at"], "ex": "There is a door here. There was not one a moment ago.", "h": 2.6},
		"n13_out": {"name": "Front door", "model": "n13_in", "opt": ["Leave"], "ex": "It is a good deal further from this side.", "h": 2.6},
		"n13_larder": {"name": "Larder", "model": "cupboard", "opt": ["Take-trays"], "ex": "Four shelves of somebody else's supper.", "h": 2.2},
		"n13_stove": {"name": "Kitchen stove", "model": "stove_lit", "opt": ["Cook"], "ex": "It has two settings: OFF, and SORRY.", "h": 1.8},
		"n13_table": {"name": "Supper table", "model": "n13_supper", "opt": ["Serve"], "ex": "It is laid for eleven. There is nobody here.", "h": 1.2, "size": [2, 1]},
		"n13_coal": {"name": "Coal heap", "model": "slag_heap", "opt": ["Mine"], "ex": "The rats have had the best of it.", "h": 1.4, "scale": 0.6},
		"n13_boiler": {"name": "House boiler", "model": "boiler", "opt": ["Stoke"], "ex": "It wants to be at a hundred. It is not at a hundred.", "h": 2.6, "size": [2, 1]},
		"n13_pipe": {"name": "Hot pipe", "model": "tap_off", "opt": ["Mend"], "ex": "It is holding. For now.", "h": 1.4},
		"n13_plant": {"name": "House plant", "model": "planter", "opt": ["Water", "Feed", "Prune"], "ex": "It is not well, and it is not going to be brave about it.", "h": 1.2},
		"n13_frame": {"name": "Portrait", "model": "framed_threat", "opt": ["Lift"], "ex": "His eyes follow you round the room. So do hers. So does the dog's.", "h": 2.2},
		"n13_word": {"name": "Lectern", "model": "podium", "opt": ["Say"], "ex": "One word, in a very large book.", "h": 1.5},
		"n13_globe": {"name": "Listening globe", "model": "f_globe_1", "opt": ["Listen"], "ex": "Put your ear to it, and it says things in order.", "h": 1.6},
		"n13_bit": {"name": "Furniture", "model": "chair", "opt": ["Look-at"], "ex": "It belongs to somebody. Everything in here does.", "h": 1.6},
		"n13_chest": {"name": "Lost property", "model": "strongbox", "opt": ["Open"], "ex": "Everything that anybody ever left behind.", "h": 1.2}}
	for k in 6: things["n13_gate_%d" % k] = {"name": "Closed door", "model": "hall_gate", "opt": ["Try"], "ex": "It opens when the room behind you is finished with you.", "size": [2, 1], "h": 2.4, "gate": true, "if": func() -> bool: return int(step.call()) <= k}
	return {"NPCS": npcs, "OBJECTS": things,
		"LOOKS": {
			"n13_pym": {"skin": "#e0b898", "hair": "#8a8a84", "shirt": "#5a5a4a", "legs": "#3a3a40", "feet": "#1c1814", "trim": "#c8b88a", "show": [], "parts": ["hair_bald", "moustache", "shirt", "vest", "sleeves", "trousers", "shoes"]},
			"n13_left": {"skin": "#e8c8b0", "hair": "#1a1614", "shirt": "#c8d8e8", "legs": "#c8d8e8", "feet": "#1a1614", "trim": "#1a1614", "show": [], "parts": ["hair_tail", "bodice", "sleeves", "skirt", "shoes"]},
			"n13_right": {"skin": "#e8c8b0", "hair": "#1a1614", "shirt": "#e8c8d8", "legs": "#e8c8d8", "feet": "#1a1614", "trim": "#1a1614", "show": [], "parts": ["hair_tail", "bodice", "sleeves", "skirt", "shoes"]},
			"n13_lady": {"skin": "#d8c0b0", "hair": "#c8c8cc", "shirt": "#3a1f3f", "legs": "#2a162f", "feet": "#120c12", "trim": "#c8a040", "show": [], "parts": ["hair_bun", "bodice", "sleeves", "skirt", "shoes"], "build": {"torso": [1.1, 1.0, 1.1]}}},
		"TRACKS": {"night": ["Eleven, Twelve, Fourteen", "Number Thirteen, and only there."]},
		"COLLECTION": {"Number Thirteen": KEEP + ["pet_smudge"]},
		"DIARIES": {"night": {"name": "Number Thirteen", "giver": "n13_pym", "tiers": {
			"easy": {"tasks": [["n13_e1", "Get as far as the Landlady", {"do": ["n13far", ""]}], ["n13_e2", "Finish a room without fighting anybody", {"do": ["n13work", ""]}]], "rewards": {"items": [["advice_1", 3], ["coins", 6000]]}},
			"medium": {"tasks": [["n13_m1", "Finish the small hours", {"do": ["n13", "0"]}], ["n13_m2", "Finish without falling over once", {"do": ["n13clean", ""]}]], "rewards": {"items": [["advice_2", 4], ["coins", 50000]]}},
			"hard": {"tasks": [["n13_h1", "Finish the long night", {"do": ["n13", "1"]}], ["n13_h2", "See all eight rooms", {"do": ["n13all", ""]}]], "rewards": {"items": [["advice_2", 10], ["coins", 200000]]}},
			"elite": {"tasks": [["n13_x1", "Finish the whole night 10 times", {"do": ["n13", "2"], "n": 10}], ["n13_x2", "Finish the whole night in under seven minutes", {"do": ["n13fast", ""]}]], "rewards": {"items": [["advice_2", 25], ["coins", 1000000]]}}}}}}

## What stands about in each kind of room: model, x, z, quarter turns, and what it is called.
const BITS := {
	"hallway": [["hat_stand", 2, 0, 0, "Hat stand"], ["umbrella_stand", 4, 0, 0, "Umbrella stand"], ["glass_clock", 8, 0, 0, "Hall clock"], ["drawers", 10, 0, 0, "Hall drawers"]],
	"twins": [["f_bed_2", 2, 1, 0, "Left bed"], ["f_bed_2", 5, 1, 0, "Right bed"], ["f_globe_1", 8, 0, 0, "Globe"], ["f_wardrobe_1", 10, 0, 0, "Wardrobe"], ["basket", 1, 10, 0, "Toy basket"]],
	"cellar": [["barrel_group", 2, 1, 0, "Barrels"], ["crate_stack", 5, 0, 0, "Crates"], ["sacks", 8, 0, 0, "Coal sacks"], ["crate", 10, 1, 0, "Crate"], ["barrel", 1, 10, 0, "Barrel"]],
	"pantry": [["f_sink_1", 10, 0, 0, "Sink"], ["barrel", 11, 2, 0, "Flour barrel"], ["sacks", 1, 9, 0, "Potatoes"], ["f_larder_1", 4, 0, 0, "Cold larder"]],
	"boiler": [["wall_pipes", 2, 0, 0, "Pipework"], ["coal_hopper", 7, 0, 0, "Hopper"], ["crate", 1, 10, 0, "Crate"], ["barrel", 11, 2, 0, "Barrel"]],
	"glasshouse": [["la_trellis", 1, 0, 0, "Trellis"], ["la_trellis", 5, 0, 0, "Trellis"], ["la_trellis", 11, 0, 0, "Trellis"], ["barrel", 11, 5, 0, "Water butt"], ["f_garden_2", 1, 10, 0, "Seedlings"]],
	"gallery": [["la_statue_1", 3, 9, 0, "Bust of nobody"], ["la_statue_3", 9, 9, 0, "Bust of somebody else"], ["bench", 6, 9, 0, "Bench"]],
	"library": [["bookshelf", 1, 0, 0, "Books"], ["bookshelf", 4, 0, 0, "Books"], ["bookshelf", 6, 0, 0, "Books"], ["bookshelf", 8, 0, 0, "Books"], ["bookshelf", 11, 0, 0, "Books"]]}

static func _room(p: Plot, x: int, z: int, w: int, h: int, floor_t: int, west: Array, east: Array) -> void:
	p.rect(x, z, w, h, floor_t)
	for i in w: p.wall_piece("hall_wall", x + i, z, MapData.N); p.wall_piece("hall_wall_low", x + i, z + h - 1, MapData.S)
	for j in h:
		if not z + j in west: p.wall_piece("hall_wall", x, z + j, MapData.WW)
		if not z + j in east: p.wall_piece("hall_wall", x + w - 1, z + j, MapData.E)
	for c: Array in [[x, z], [x + w, z]]: p.put("hall_post", c[0], c[1])

static func build(m: MapData) -> void:
	var p := m.cave(ZONE, W, H, "night", "hall")
	var door := [8, 9]
	_room(p, 3, 4, 11, 10, T.TILES, [], door)
	for i in 5:
		_room(p, FIRST + i * STEP, 3, ROOM.x, ROOM.y, [T.DARKWOOD, T.WOOD, T.DARKWOOD, T.WOOD, T.DARKWOOD][i], door, door)
		for q: Array in [[0, 0], [12, 0], [0, 11], [12, 11]]: p.put("candle_stand", FIRST + i * STEP + q[0] + 0.5, 3 + q[1] + 0.5, 0, 1, 0, true)
	_room(p, HALL.position.x, HALL.position.y, HALL.size.x, HALL.size.y, T.CARPET, door, [])
	for k in 6:
		var x := 14 + k * STEP
		p.rect(x, 8, 3, 2, T.CARPET)
		for i in 3: p.wall_piece("hall_wall_low", x + i, 8, MapData.N); p.wall_piece("hall_wall_low", x + i, 9, MapData.S)
		p.obj("n13_gate_%d" % k, x + 1, 8, 1)
	p.obj("n13_out", 5, 4, 2)
	for a: Array in [["hat_stand", 3.6, 5.5, 0], ["umbrella_stand", 3.6, 7.5, 0], ["bench", 10.5, 4.6, 0], ["painting", 8.5, 4.12, 0], ["big_rug", 8.5, 9.0, 0], ["candle_stand", 3.5, 13.4, 0], ["candle_stand", 13.4, 13.4, 0], ["boot_scraper", 6.6, 4.6, 0]]: p.put(a[0], a[1], a[2], a[3], 1, 0, a[0] in ["hat_stand", "umbrella_stand", "bench", "candle_stand"])
	for q: Vector2i in [Vector2i(0, 0), Vector2i(19, 0), Vector2i(0, 13), Vector2i(19, 13), Vector2i(6, 0), Vector2i(13, 0)]: p.put("candle_stand", HALL.position.x + q.x + 0.5, HALL.position.y + q.y + 0.5, 0, 1, 0, true)
	for a: Array in [["f_fireplace_2", 9.5, 0.45, 0], ["drawers", 3.5, 0.5, 0], ["glass_clock", 16.5, 0.5, 0], ["f_chair_3", 1.6, 4.5, 90], ["f_chair_3", 18.4, 4.5, -90], ["f_chair_3", 18.4, 9.5, -90], ["f_chair_3", 1.6, 11.5, 90]]: p.put(a[0], HALL.position.x + a[1], HALL.position.y + a[2], a[3], 1, 0, true)
	for x: float in [103.0, 111.0]: p.put("painting", x, HALL.position.y + 0.12, 0)

static func build_late(m: MapData) -> void:
	var c := Vector2i(95, 214)
	for l: Array in m.labels: if l[0] == "Chandlers' Row": c = Vector2i(int(l[1]), int(l[2]))
	var at: Vector2i = preload("res://scripts/content/vale/rows.gd").clear(m, c.x, c.y)
	m.obj("n13_door", at.x, at.y, 2)
	m.icons.append(["dungeon", at.x, at.y])
	m.npc("n13_pym", at.x + 1, at.y + 1, 0)
