extends RefCounted
## People, things and places in the Vale.
const T := MapData.T
const POND := Rect2i(30, 101, 9, 8)
const RUNES := ["fire", "water", "earth", "nature", "chaos", "law", "mind", "death", "air"]
## Where the Old Doors stand: id, name, map tile to look near.
const DOORS := [["vale", "Willow Pond", 36, 106], ["tallow", "Tallowgate, behind the Snuff", 122, 206], ["greyoak", "Greyoak Forest", 14, 41], ["east", "The East Bank", 104, 81], ["ash", "The Ashfields", 78, 13], ["gull", "Gull Rock", 154, 108], ["key", "Coconut Key", 191, 110], ["frost", "Frostholm", 224, 42], ["cinder", "Cinder Isle", 163, 30]]

static func _look(skin: String, hair: String, shirt: String, legs: String, trim: String, parts: Array, extra := {}) -> Dictionary:
	var d := {"skin": skin, "hair": hair, "shirt": shirt, "legs": legs, "trim": trim, "feet": "#2a231c", "show": [], "parts": parts}
	d.merge(extra, true)
	return d

static func tables(_pack: Pack) -> Dictionary: return {
	"NPCS": {
		"reeve": {"name": "The Reeve", "examine": "A hand, a sleeve and some darkness.", "model": "human", "look": "reeve", "options": []},
		"doorkeeper": {"name": "The Doorkeeper", "examine": "You can't see anyone.", "model": "human", "look": "doorkeeper", "options": []},
		"pip": {"name": "Pip Marrow", "examine": "Nine years old and up to something.", "model": "human", "look": "pip", "scale": 0.72, "options": ["Talk-to"]},
		"duchess": {"name": "Duchess", "examine": "A magpie. She's looking at your buttons.", "model": "bird", "tint": {"body": "#1a1c24", "wing": "#e8ecf0"}, "options": []},
		"gaffer": {"name": "Gaffer Bly", "examine": "He was old when the bench was new.", "model": "human", "look": "gaffer", "options": ["Talk-to"]},
		"edna": {"name": "Edna Pike", "examine": "She's been round the back the whole time.", "model": "human", "look": "edna", "options": ["Talk-to"]},
		"rival_hard": {"name": "Rival", "examine": "They have a spade too. It's a much bigger spade.", "model": "human", "look": "rival", "level": 72, "hp": 74, "atk": 62, "def": 52, "max": 9, "speed": 4, "style": "melee", "respawn": 5, "aggro": 8, "called": true},
		"rival_elite": {"name": "Professional rival", "examine": "They do this for a living. You're the living.", "model": "human", "look": "rival", "level": 105, "hp": 120, "atk": 88, "def": 78, "max": 13, "speed": 4, "style": "melee", "respawn": 5, "aggro": 8, "called": true},
		"the_goose": {"name": "The goose", "examine": "It has a look. Management.", "model": "goose", "scale": 1.15, "options": ["Shoo", "Honk-at"]},
		"paper_imp": {"name": "Paper imp", "examine": "It's been folded by somebody in a hurry.", "model": "human", "look": "paper_imp", "scale": 0.6, "level": 12, "hp": 14, "atk": 10, "def": 6, "max": 2, "speed": 4, "acc": -10, "element": "fire", "respawn": 30, "aggro": 3, "always": [["paper", 1, 1]], "drops": [["air_rune", 4, 14, 20], ["mind_rune", 4, 14, 20], ["chaos_rune", 1, 4, 14], ["nature_rune", 1, 3, 10], ["law_rune", 1, 2, 6], ["nothing", 1, 1, 30]], "rare": [["scrap_easy", 60]]}},
	"LOOKS": {
		"rival": {"skin": "#c8935f", "hair": "#2a1f18", "shirt": "#3a4a3a", "legs": "#4a3a2a", "trim": "#c8a050", "feet": "#2a1f18", "head": "#4a3a24", "cape": "#2a3a2a", "show": [], "weapon": "steel_sword", "parts": ["hood", "jerkin", "sleeves", "trousers", "boots", "cape"]},
		"reeve": _look("#e8d8c8", "#d8d8dc", "#2a2a38", "#2a2a38", "#6a5a3a", ["hood", "beard_long", "robe", "sleeves_wide", "skirt", "shoes"], {"head": "#2a2a38"}),
		"doorkeeper": _look("#2a2438", "#2a2438", "#3f6a5a", "#2a2438", "#d8b040", ["wizhat", "robe", "sleeves_wide", "skirt"], {"head": "#3f6a5a"}),
		"pip": _look("#b8805a", "#1a1412", "#c8842a", "#4a5a7a", "#e8d8a8", ["hair_curly", "shirt", "sleeves_short", "forearms", "trousers", "bare_feet"]),
		"gaffer": _look("#f0c8a0", "#e8e8e0", "#6a6a5a", "#5a5a4a", "#a8a088", ["hair_bald", "beard_long", "shirt", "vest", "sleeves", "trousers", "boots"], {"weapon": "staff", "build": {"lean": 12}}),
		"edna": _look("#d9a679", "#b8b4ac", "#7a5a8a", "#4a4a5a", "#f0e6cc", ["hair_bun", "bodice", "apron", "sleeves", "skirt", "shoes"], {"build": {"chest": [0.92, 1, 0.98], "head": [0.96, 0.97, 0.96]}}),
		"paper_imp": _look("#f4f0e4", "#f4f0e4", "#e8e2d0", "#dcd6c4", "#b8b0a0", ["goblin_face", "tunic", "forearms", "trousers", "bare_feet"])},
	"OBJECTS": {
		"churn": {"name": "Butter churn", "model": "churn", "opt": ["Churn"], "ex": "It takes one bucket of milk and most of an arm.", "h": 1.1, "station": "churn"},
		"beet": {"name": "Sugar beet", "model": "beet_plant", "opt": ["Pick"], "ex": "Ugly, but sweet underneath.", "h": 0.6, "free": true},
		"reeve_door": {"name": "The Reeve's door", "model": "shut_door", "opt": ["Knock"], "ex": "The paint is new. The hinges haven't moved for a long time.", "h": 2.0},
		"beehive": {"name": "Beehive", "model": "beehive", "opt": ["Take-honey"], "ex": "It hums at you.", "h": 1.0},
		"hen_house": {"name": "Nest boxes", "model": "hen_house", "opt": ["Take-egg"], "ex": "Three boxes, with a name on each: Doris, Maud, and Not Yours.", "h": 1.3, "size": [2, 1], "stump": "hen_house_empty"},
		"weights_board": {"name": "Weights board", "model": "notice_board", "opt": ["Read"], "ex": "Every line of it is in the same handwriting.", "size": [2, 1], "h": 2.0},
		"old_door": {"name": "A door in a field", "icon": "door", "model": "old_door", "opt": ["Knock"], "ex": "No house. No wall. Very good hinges, once.", "h": 2.3},
		"small_headstone": {"name": "Small headstone", "model": "small_headstone", "opt": ["Read"], "ex": "The smallest one here. It has the most to say.", "h": 0.7},
		"museum_painting": {"name": "Painting of a door", "model": "painting", "opt": ["Look-behind"], "ex": "Mr. Thackle says it's a door. It's a door.", "h": 1.8},
		"cupboard": {"name": "Maelis's cupboard", "model": "cupboard", "opt": ["Open", "Read-note"], "ex": "There's a note on it. It's quite a clear note.", "h": 2.0},
		"cupboard_out": {"name": "The way back", "model": "old_door", "opt": ["Go-through"], "ex": "Through the crack you can see brooms.", "h": 2.3},
		"rune_door": {"name": "Mote door", "model": "rune_door_open", "opt": ["Use"], "ex": "Something hums on the other side.", "h": 2.2}},
	"COLLECTION": {"Treasure hunts": ["straw_boater", "paper_crown", "chef_hat", "green_cape", "blue_cape", "yellow_boots", "heirloom_shield", "runner_boots", "cloak_of_leaves", "clever_hat", "tail_coat", "bicorne", "seven_boots", "gilded_helm", "gilded_platebody", "gilded_platelegs", "gilded_shield", "kingdom_helm", "kingdom_platebody", "kingdom_platelegs", "kingdom_shield", "ring_compass", "map_cloak"], "Keepsakes": ["recipe_card", "goose_costume", "duke", "duke_hat"]},
	"DIARIES": {"vale": {"name": "The Vale", "tiers": {
		"easy": {"tasks": [["vale_e1", "Bake a loaf of bread", {"do": ["cook", "bread"]}], ["vale_e2", "Churn some butter", {"do": ["cook", "butter"]}], ["vale_e3", "Net ten mudlings", {"do": ["fish", "raw_shrimp"], "n": 10}], ["vale_e4", "Finish The Goose Problem", {"do": ["quest", "goose"]}], ["vale_e5", "Finish Duchess and the Shinies", {"do": ["quest", "magpie"]}], ["vale_e6", "Talk to Gaffer Bly", {"do": ["talk", "gaffer"]}], ["vale_e7", "Finish a lap of Fenn's Course", {"do": ["lap", "fenn"]}], ["vale_e8", "Open one of Duchess's small stashes", {"do": ["open", "casket_easy"]}]], "rewards": {"items": [["advice_1", 1], ["coins", 500]], "text": ["You get your breath back a quarter faster"]}},
		"medium": {"tasks": [["vale_m1", "Travel through an Old Door", {"do": ["travel", ["door_vale", "door_tallow", "door_greyoak", "door_east", "door_ash", "door_gull", "door_key", "door_frost", "door_cinder"]]}], ["vale_m2", "Take honey from a hive", {"do": ["harvest", "honey"]}], ["vale_m3", "Finish Do Not Open the Cupboard", {"do": ["quest", "cupboard"]}], ["vale_m4", "Beat one of Old Pike's record fish", {"do": ["fish", "record"]}], ["vale_m5", "Take Captain Rhea six pages", {"do": ["slay", ""], "n": 6}], ["vale_m6", "Burn 50 oak logs", {"do": ["light", "oak_logs"], "n": 50}], ["vale_m7", "Harvest 20 potatoes", {"do": ["harvest", "potato"], "n": 20}]], "rewards": {"items": [["advice_2", 1], ["coins", 3000]], "text": ["The Old Doors and the carrier's cart are free"]}},
		"hard": {"tasks": [["vale_h1", "Learn eight more Old Doors", {"do": ["open", "old_door"], "n": 8}], ["vale_h2", "Open ten of Duchess's heavy stashes", {"do": ["open", "casket_medium"], "n": 10}], ["vale_h3", "Finish 50 laps of Fenn's Course", {"do": ["lap", "fenn"], "n": 50}], ["vale_h4", "Mine 100 dusksteel ore", {"do": ["mine", "cobalt_ore"], "n": 100}], ["vale_h5", "Defeat the Hollow King", {"do": ["kill", "hollow_king"]}]], "rewards": {"items": [["advice_2", 3], ["coins", 15000]], "text": ["Homeward takes less than half the time"]}}}}},
	"SLAYER_TASKS": [["paper_imp", 1, 12, "cupboard"]],
	"QUESTS": {
		"magpie": {"giver": "pip", "name": "Duchess and the Shinies", "points": 1, "region": "The Vale", "level": "Easy", "length": "Medium", "start": "Talk to Pip Marrow, by the fountain in Hearthmoor.", "icon": "silver_spoon",
			"stages": {1: "Pip's magpie has been borrowing. I should ask four people if anything is missing: Marla the baker, Garrick the smith, Father Aldous and Captain Rhea.", 2: "I've asked everybody. I should tell Pip.", 3: "The first scrap is a drawing: the well in the square, and a cross five paces south of it. I need a spade. In my bag, right-click the spade and choose Dig.", 4: "The second scrap is a riddle: \"I turn all day and never travel. I eat wheat and never grow.\"", 5: "The third scrap has no writing, but it's warm. Pip says Duchess likes the ground behind the timber yard, north of the sawmill. I should dig there.", 6: "I have all four things. I should take them back: a spoon for Marla, tongs for Garrick, a bell for Father Aldous, and a medal for somebody who says she isn't missing anything. Then tell Pip."},
			"rewards": {"xp": {"thieving": 200, "hunter": 200}, "items": [["scrap_easy", 1]], "text": ["Duchess's scraps turn up on snibs, spiders and many others. Read one, and follow her"]}},
		"goose": {"giver": "gardener", "name": "The Goose Problem", "points": 1, "region": "The Vale", "level": "Easy", "length": "Short", "start": "Talk to Tansy at Millbrook Farm.", "icon": "goose_costume",
			"stages": {1: "A goose has taken over the beehives, by the mill at Millbrook Farm. I should shoo it away.", 2: "That didn't work. Somebody must know about geese. I could ask Gaffer Bly in the square, Old Pike at the docks, and Wren the bow seller.", 3: "Geese follow the biggest goose, they walk, and they're vain. So: a goose costume, from 15 feathers and a ball of wool, with a needle. I must wear it, turn off running, honk at the goose, and lead it slowly to the east side of Willow Pond, in the south-west."},
			"rewards": {"xp": {"farming": 400, "hunter": 200}, "text": ["Nothing quarrels in the beds at Millbrook: the goose won't have it", "Honey from the beehives, at level 20 Growing"]}},
		"door": {"name": "A Door in a Field", "points": 2, "region": "The Vale", "level": "Medium", "length": "Medium", "start": "Knock on the lone door in the grass south-east of Willow Pond.", "needs": {"quests": ["notches"], "skills": {"magic": 15}}, "icon": "crypt_key",
			"stages": {1: "I knocked on a door with no house. Something knocked back. Maelis in Hearthmoor might know about doors.", 2: "Each Old Door answers to its own four knocks, long or short. Four rules for this one are hidden: on the frame of the door itself (it needs washing with a bucket of water), on the smallest headstone in the Ashfields, behind a painting in the museum in Tallowgate, and on the back of the note on Maelis's own cupboard. The hinges need tallow, too."},
			"rewards": {"xp": {"magic": 1500, "crafting": 800}, "text": ["The Old Doors: nine doors to find, and fast travel between them"]}},
		"cupboard": {"giver": "wizard", "name": "Do Not Open the Cupboard", "points": 2, "region": "The Vale", "level": "Medium", "length": "Short", "start": "Read the note on the cupboard in Maelis's house, then use your own judgement.", "needs": {"skills": {"runecraft": 15, "magic": 20}}, "icon": "nature_rune",
			"stages": {1: "Inside the cupboard are nine doors, all open and all leaking. The note says: \"Rill puts out ember. Loam soaks up rill. Moss eats loam. Tangle chokes moss. An oath settles a tangle. A thought gets round an oath. Hush empties a thought. And it all ends in a breeze.\" A door only shuts if the thing that beats it hasn't been shut away yet.", 2: "All nine doors are shut. Maelis is standing in front of the cupboard, I expect."},
			"rewards": {"xp": {"runecraft": 2500, "magic": 1200}, "text": ["The cupboard is a short cut to every mote well you can use"]}},
		"pike": {"giver": "fisher", "name": "The One That Got Away", "points": 2, "region": "The Vale", "level": "Medium", "length": "Medium", "start": "Talk to Old Pike in the fishing shop at Saltwhistle Docks.", "needs": {"skills": {"fishing": 35, "fletching": 15}}, "icon": "duke",
			"stages": {1: "Old Pike has been after the same fish for forty years. Three people have nearly caught it: Merrin the shipwright, Gaffer Bly and Marla. Each knows one part of the lure.", 2: "The lure is something that shines but isn't gold, a feather from a bird that can stand still, and something sweet and red: a silver bar, a feather and a strawberry, with a knife. Then I should see Old Pike.", 3: "I caught the Duke. There was a wedding ring round his fin. I should ask Old Pike about it.", 4: "It is Pike's own ring. His wife Edna lives round the back of the shop. He's never asked if she minded.", 5: "Edna says she'd have said yes. I should tell Old Pike."},
			"rewards": {"xp": {"fishing": 4000, "fletching": 1500}, "text": ["The weights board: every fish you catch is weighed, and Old Pike pays for a record"]}}}}

## The nearest clear spot to a tile, with room to walk all round it.
static func clear(m: MapData, x: int, z: int) -> Vector2i:
	for r in 12:
		for j in range(-r, r + 1): for i in range(-r, r + 1):
			if maxi(absi(i), absi(j)) != r: continue
			var ok := true
			for b in range(-1, 3): for a in range(-1, 2):
				var u := Vector2i(x + i + a, z + j + b)
				if not m.inside(u.x, u.y) or m.taken[m.idx(u.x, u.y)] or m.blocked[m.idx(u.x, u.y)] or m.walls[m.idx(u.x, u.y)] or m.g(u.x, u.y) in MapData.NO_WALK or m.g(u.x, u.y) in [T.WATER, T.DOCK, T.WOOD, T.STONE, T.MARBLE, T.FARM]: ok = false
			if ok: return Vector2i(x + i, z + j)
	push_error("no room near %d,%d" % [x, z])
	return Vector2i(x, z)

static func build(m: MapData) -> void:
	m.npc("pip", 65, 69, 1)
	m.npc("duchess", 66, 68, 2)
	m.npc("gaffer", 60, 68, 1)
	m.npc("edna", 82, 108, 1)
	m.npc("the_goose", 46, 89, 1)
	for h: Array in [[42, 89], [43, 89], [48, 89]]: m.obj("beehive", h[0], h[1])
	var w := clear(m, 75, 111)
	m.obj("weights_board", w.x, w.y)
	var g := clear(m, 60, 13)
	m.obj("small_headstone", g.x, g.y)
	m.obj("museum_painting", 126, 175)

## The doors, and the room in the cupboard. These go in after Tallowgate has been built.
static func build_late(m: MapData) -> void:
	for d: Array in DOORS:
		var at := clear(m, d[2], d[3])
		m.obj("old_door", at.x, at.y, 0, {"door": d[0], "model": "old_door_" + d[0]})
	var c := m.cave("The Cupboard", 27, 27)
	c.blob(13.5, 13.5, 9.6, 9.6, T.SLATE, 0.0)
	c.blob(13.5, 13.5, 4.0, 4.0, T.BLUECARPET, 0.0)
	c.cave_walls()
	var at := [[9, 5], [13, 4], [17, 5], [5, 9], [4, 13], [5, 17], [21, 9], [22, 13], [21, 17]]
	var order := [2, 7, 0, 5, 3, 8, 1, 6, 4]
	for i in RUNES.size():
		var alt: Dictionary = m.objects.filter(func(o: Dictionary) -> bool: return o.id == "rune_altar" and o.get("rune", "") == RUNES[i])[0]
		var q: int = order[i]
		c.obj("rune_door", at[q][0], at[q][1], 0 if q < 3 else (1 if q < 6 else 3), {"rune": RUNES[i], "to": [alt.x + 1, alt.z + 3]})
	for a: Array in [[10, 10], [16, 10], [10, 17], [17, 16], [13, 9], [8, 13]]: c.npc("paper_imp", a[0], a[1], 3)
	for t: Array in [[8.5, 7.5], [19.5, 7.5], [8.5, 20.0], [19.5, 20.0]]: c.put("candle_stand", t[0], t[1], 0, 1, 0, true)
	c.obj("cupboard_out", 13, 21, 2, {"to": [57, 75]})
	m.obj("cupboard", 57, 74, 0, {"to": c.to(13, 20)})
