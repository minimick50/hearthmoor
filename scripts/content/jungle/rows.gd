extends RefCounted
## People, monsters, things and quests of the Verge.
const Map := preload("map.gd")

static func _look(skin: String, hair: String, shirt: String, legs: String, trim: String, parts: Array, extra := {}) -> Dictionary:
	var d := {"skin": skin, "hair": hair, "shirt": shirt, "legs": legs, "trim": trim, "feet": "#3a2a1c", "show": [], "parts": parts}
	d.merge(extra, true)
	return d

const SLIM := {"chest": [0.88, 1, 0.94], "head": [0.96, 0.97, 0.96]}

static func tables(pack: Pack) -> Dictionary:
	var at := Map.AT
	var stops := {}
	for l: Array in Map.VINES: stops[l[0]] = {"name": l[1], "at": [at.x + l[2], at.y + l[3] + 1], "price": 0, "needs": {"quests": ["verge_king"]}}
	return {
	"NPCS": _people().merged(_monsters(pack)).merged(_prey()),
	"LOOKS": _looks(),
	"OBJECTS": _objects(),
	"PREY": {
		"parrot": {"trap": "snare", "level": 56, "xp": 196.0, "loot": [["raw_bird", 1, 1], ["bones", 1, 1], ["bright_plume", 2, 5]]},
		"lanternwing": {"trap": "", "level": 58, "xp": 68.0, "loot": [["lantern_wing", 1, 1]]},
		"dapplecat": {"trap": "log", "level": 64, "xp": 292.0, "loot": [["dapple_fur", 1, 1], ["big_bones", 1, 1]]},
		"paint_newt": {"trap": "net", "level": 67, "xp": 312.0, "loot": [["painted_newt", 1, 1]]},
		"glider": {"trap": "box", "level": 71, "xp": 318.0, "loot": [["glider_skin", 1, 1]]}},
	"TREES": {"drumwood": {"level": 54, "xp": 142.0, "log": "drumwood_logs", "hard": 4.6, "deplete": 0.125, "respawn": 90}, "heartvine": {"level": 66, "xp": 192.0, "log": "heartvine", "hard": 6.0, "deplete": 0.2, "respawn": 110}},
	"LOGS": {"drumwood_logs": [54, 172.0]},
	"FISHING": {"Jab": {"tool": "harpoon", "bait": "", "catch": [["raw_whiskerfish", 62, 130.0]]}},
	"CROPS": {"moonfern_seed": {"level": 58, "plant": 76.0, "harvest": 86.0, "type": "herb", "gives": "grimy_moonfern", "stage": 75, "n": 1}},
	"HERBS": {"moonfern": [58, 13.0]},
	"POTIONS": {"climbing": ["agility"], "felling": ["woodcutting"], "greater_hunting": ["hunter"]},
	"TRAVEL": {
		"ship": {"verb": "sail", "sfx": "splash", "stops": {
			"verge": {"name": "Damp Landing, in the Verge", "at": [at.x + 6, at.y + 80], "price": 200, "needs": {"quests": ["low_road"]}, "note": "Nine days. The ship's cat was sick on six of them. Then a green line, and a smell like the inside of a boot."},
			"saltwhistle": {"name": "Saltwhistle Docks", "at": [71, 107], "price": 200, "needs": {"quests": ["low_road"]}, "note": "Nine days, and then gulls. You never thought that you would be glad of gulls."}}},
		"vine": {"verb": "slide down a vine", "sfx": "jump", "stops": stops}},
	"SHOPS": {
		"verge_dock": {"name": "Tansley's Dry Goods", "stock": [["rope", 40], ["bird_snare", 10], ["box_trap", 10], ["net", 10], ["knife", 10], ["harpoon", 5], ["butterfly_net", 5], ["butterfly_jar", 200], ["spade", 5], ["tinderbox", 10], ["bronze_axe", 5], ["cobalt_axe", 1], ["thread", 300], ["needle", 5]]},
		"verge_camp": {"name": "Camp Stores", "stock": [["bread", 30], ["cake", 10], ["lobster", 20], ["swordfish", 10], ["coconut", 20], ["bucket", 5], ["energy_potion_3", 5]]},
		"verge_top": {"name": "Twill's Knots", "stock": [["rope", 50], ["bowstring", 200], ["feather", 500], ["knife", 5], ["maple_shortbow", 2], ["thorn_dart", 200], ["cloth", 20]]},
		"verge_herbs": {"name": "Bramble's Window Box", "stock": [["vial_water", 300], ["moonfern_seed", 8], ["knucklefruit", 10], ["dreamcap_seed", 5], ["compost", 40], ["seed_dibber", 3], ["rake", 3], ["spade", 3]]}},
	"SPELLS": [{"id": "verge_tele", "name": "Verge Teleport", "level": 66, "runes": {"law_rune": 2, "earth_rune": 3, "nature_rune": 1}, "xp": 86.0, "type": "teleport", "to": [at.x + 31, at.y + 57], "icon": "winifred_cutting", "col": "#6ac04a", "desc": "Takes you to Camp Nearly. Finish Water Sparingly first.", "quest": "verge_winifred"}],
	"SLAYER_TASKS": [["parade_ant", 1, 42, "low_road"], ["howler", 1, 48, "low_road"], ["mudskulker", 1, 54, "low_road"], ["night_cat", 1, 60, "low_road"], ["bark_beetle", 40, 62, "low_road"], ["snapper", 1, 68, "low_road"], ["rootling", 1, 56, "verge_feet"], ["pot_gardener", 1, 72, "verge_feet"], ["sporecap", 55, 74, "verge_feet"], ["strangler", 70, 82, "verge_feet"]],
	"SITES": {"verge_ants": {"act": "fight", "what": "parade_ant", "at": [404, 209], "r": 9, "low": 40, "high": 90, "cap": 2, "bank": "verge", "quest": "verge_nearly"}, "bank_verge": {"act": "bank", "at": [395, 222], "r": 4}, "verge_camp": {"act": "rest", "say": "square", "at": [400, 225], "r": 4, "cap": 4, "w": 2.0}},
		"RESTS": {"verge": ["verge_camp"]},
		"COLLECTION": {"The Verge": ["drumwood_logs", "heartvine", "bright_plume", "dapple_fur", "painted_newt", "glider_skin", "barkshell", "long_thorn", "spore_dust", "drumwood_shortbow", "briar_blade", "barkshell_shield", "dapplehide_coif", "dapplehide_body", "dapplehide_chaps", "dapplehide_vambraces", "plume_hat", "glider_cape", "skulker_boots", "canopy_boots", "pitcher_staff", "winifreds_thorn", "pressed_flower", "winifred_cutting"]},
	"CLIMATES": {"jungle": ["#5a98a6", "#a3c4a0", 28.0, 68.0, "#a9c4a2", 0.66, "#fff3c4", 0.90], "undergrowth": ["#050806", "#0a120b", 13.0, 34.0, "#93b49c", 0.62, "#c4e2ae", 0.38]},
	"GLOW": {"ruin_lantern": [1.4, 7.0, 1.9, "#b8f07a"], "hang_lamp": [1.5, 5.0, 0.6, "#ffd080"]},
	"TREE_SHADE": {"tall_tree": 2.4, "lean_tree": 2.0, "drumwood": 1.5, "heartvine": 0.8, "knuckle": 0.9},
	"PROP_SHADE": {"j_treefern": 0.9, "j_banana": 0.8, "j_fan": 0.7, "j_flower_red": 0.9, "ruin_wall": 1.0, "ruin_low": 0.9, "ruin_column": 0.6, "ruin_stump": 0.7, "ruin_head": 1.9, "big_pot": 0.7, "big_pot_broken": 0.7, "tree_hut": 2.2, "tree_hut_round": 1.8, "piano": 1.0, "bathtub": 0.8, "camp_easel": 0.5, "map_table": 0.6, "washing": 0.6},
	"TRACKS": {"jungle": ["Nobody Told the Trees", "A jungle in the east."], "jungle_deep": ["Something Is Growing", "Under the great temple."]},
	"VOICES": {"night_cat": ["growl", 26.0]},
	"FIGHT": {"howler": "squeak", "night_cat": "growl", "mudskulker": "growl"},
	"DIARIES": _tasks(),
	"QUESTS": _quests()}

# ---------------------------------------------------------------- people
static func _people() -> Dictionary: return {
	"dab": {"name": "Skipper Dab", "examine": "She has crossed the sea ninety times, and has never once liked it.", "model": "human", "look": "dab", "options": ["Talk-to", "Travel"], "travel": ["ship", "verge"]},
	"tansley": {"name": "Tansley", "examine": "He sells dry goods. It is a brave thing to call them here.", "model": "human", "look": "tansley", "options": ["Talk-to", "Trade"], "shop": "verge_dock"},
	"deckhand": {"name": "Deckhand", "examine": "Waiting for the tide, or for lunch.", "model": "human", "look": "deckhand", "options": ["Talk-to"]},
	"blunt": {"name": "Dame Honoria Blunt", "examine": "She has never been lost. She has often been early.", "model": "human", "look": "blunt", "options": ["Talk-to"]},
	"pym": {"name": "Mr. Pym", "examine": "He makes the maps. Somebody else has to use them.", "model": "human", "look": "pym", "options": ["Talk-to"], "if": func() -> bool: return Quest.stage("verge_winifred") in [0, 4, 100]},
	"orme": {"name": "Dr. Orme", "examine": "She can read nine dead languages, and has got cross in all of them.", "model": "human", "look": "orme", "options": ["Talk-to"]},
	"stew": {"name": "Mrs. Potts", "examine": "Everything she cooks is brown. She is proud of the brown.", "model": "human", "look": "stew", "options": ["Talk-to", "Trade"], "shop": "verge_camp"},
	"explorer": {"name": "Explorer", "examine": "Eleven pockets, and nothing useful in any of them.", "model": "human", "look": "explorer", "options": ["Talk-to"]},
	"perch": {"name": "Auntie Perch", "examine": "She has not touched the ground since she was four. She did not care for it.", "model": "human", "look": "perch", "options": ["Talk-to"]},
	"lofty": {"name": "Lofty", "examine": "One hand on a rope at all times. It is probably a habit.", "model": "human", "look": "lofty", "options": ["Talk-to"]},
	"twill": {"name": "Twill", "examine": "He can tie forty knots, and untie most of them.", "model": "human", "look": "twill", "options": ["Talk-to", "Trade"], "shop": "verge_top"},
	"bramble": {"name": "Bramble", "examine": "She talks to her plants. They have started to answer back.", "model": "human", "look": "bramble", "options": ["Talk-to", "Trade"], "shop": "verge_herbs"},
	"thimble": {"name": "Old Thimble", "examine": "He waters everything. That may be the trouble.", "model": "human", "look": "thimble", "options": ["Talk-to"]},
	"wren_kid": {"name": "Sparrow", "examine": "Seven years old, and has been to the ground twice for a dare.", "model": "human", "look": "wren_kid", "scale": 0.72, "options": ["Talk-to"]},
	"upstairs_folk": {"name": "Upstairs villager", "examine": "Somebody's upstairs neighbour. Everybody's, in fact.", "model": "human", "look": "upstairs_folk", "options": ["Talk-to"]}}

static func _prey() -> Dictionary: return {
	"parrot": {"name": "Shouting parrot", "examine": "It has learned one word, and it is not a nice one.", "model": "bird", "tint": {"body": "#d8402f", "wing": "#e8b030"}, "respawn": 25, "scale": 1.4},
	"lanternwing": {"name": "Lanternwing", "examine": "A butterfly that leaves the light on.", "model": "butterfly", "tint": {"body": "#f0d040", "wing": "#fff6b0"}, "respawn": 25, "float": true, "options": ["Catch"]},
	"dapplecat": {"name": "Dapplecat", "examine": "Half shade, half cat. You are never sure which half.", "model": "lynx", "tint": {"body": "#d8963a", "wing": "#5a3418"}, "respawn": 25, "scale": 1.0},
	"paint_newt": {"name": "Painted newt", "examine": "Bright colours mean \"do not eat me\". It has over-explained.", "model": "newt", "tint": {"body": "#e05aa0", "wing": "#3ab0c8"}, "respawn": 25, "scale": 1.4},
	"glider": {"name": "Pocket glider", "examine": "It would fit in a pocket. It would rather not.", "model": "critter", "tint": {"body": "#b8a890", "wing": "#5a4a3e"}, "respawn": 25, "scale": 1.0}}

static func _monsters(pack: Pack) -> Dictionary: return {
	"parade_ant": {"name": "Parade ant", "examine": "It is carrying a leaf, and it wants everybody to know.", "model": "ant", "scale": 1.1, "level": 42, "hp": 44, "atk": 36, "def": 28, "max": 6, "speed": 4, "acc": 8, "respawn": 40, "aggro": 3, "where": "the Verge, under the treetop village", "always": [], "drops": [["bark_grub", 1, 1, 14], ["knucklefruit", 1, 1, 16], ["coins", 25, 130, 30], ["moonfern_seed", 1, 1, 4], ["@seeds", 1, 1, 8], ["nothing", 1, 1, 28]], "rare": [["scrap_medium", 90]]},
	"howler": {"name": "Howler", "examine": "It throws things. It has views, and that is how it shares them.", "model": "monkey", "tint": {"body": "#8a4a26", "wing": "#d8963a"}, "scale": 1.25, "level": 48, "hp": 48, "atk": 42, "def": 30, "max": 6, "speed": 4, "style": "ranged", "range": 5, "acc": 6, "respawn": 45, "aggro": 4, "where": "the trees of the Verge", "always": [["bones", 1, 1]], "drops": [["knucklefruit", 1, 3, 34], ["coconut", 1, 1, 14], ["coins", 30, 150, 28], ["society_stamp", 1, 1, 4], ["nothing", 1, 1, 20]], "rare": [["scrap_medium", 80]]},
	"mudskulker": {"name": "Mudskulker", "examine": "A log with plans.", "model": "croc", "scale": 1.15, "size": 2, "level": 54, "hp": 66, "atk": 46, "def": 44, "max": 8, "speed": 5, "acc": 28, "respawn": 50, "aggro": 3, "guard": {"melee": 1.0, "ranged": 1.2, "magic": 0.7}, "where": "the Wallow, in the south-west of the Verge", "always": [["big_bones", 1, 1]], "drops": [["skulker_hide", 1, 1, 30], ["raw_whiskerfish", 1, 2, 18], ["coins", 40, 200, 28], ["cobalt_platelegs", 1, 1, 3], ["water_rune", 20, 60, 8], ["nothing", 1, 1, 13]], "rare": [["scrap_medium", 65]]},
	"night_cat": {"name": "Night cat", "examine": "Two eyes and a great deal of dark.", "model": "lynx", "tint": {"body": "#23222c", "wing": "#3c3a4c"}, "scale": 1.35, "level": 62, "hp": 62, "atk": 54, "def": 40, "max": 8, "speed": 3, "acc": 38, "respawn": 50, "aggro": 5, "where": "the ruins near the great temple", "always": [["big_bones", 1, 1]], "drops": [["dapple_fur", 1, 1, 10], ["coins", 50, 260, 36], ["bright_plume", 2, 6, 14], ["grimy_moonfern", 1, 1, 7], ["chaos_rune", 6, 18, 10], ["nothing", 1, 1, 23]], "rare": [["scrap_medium", 55]]},
	"bark_beetle": {"name": "Bark beetle", "examine": "Somebody has painted eyes on a door, and the door is coming this way.", "model": "beetle", "tint": {"body": "#3f6a5a", "wing": "#c9a23a"}, "scale": 1.25, "size": 2, "level": 66, "slayer": 40, "hp": 74, "atk": 54, "def": 62, "max": 9, "speed": 5, "acc": 42, "guard": {"melee": 1.3, "ranged": 1.2, "magic": 0.5}, "respawn": 55, "aggro": 3, "where": "the woods east of the Long Drop, in the Verge", "always": [], "drops": [["barkshell", 1, 1, 24], ["bark_grub", 1, 2, 26], ["heartvine", 1, 1, 8], ["coins", 60, 300, 28], ["uncut_emerald", 1, 1, 4], ["nothing", 1, 1, 10]], "rare": [["scrap_medium", 50]]},
	"snapper": {"name": "Snapping pitcher", "examine": "It is a plant. It eats meat. Nobody has explained the difference to it.", "model": "snapper", "scale": 1.35, "level": 72, "hp": 82, "atk": 60, "def": 46, "max": 10, "speed": 5, "acc": 56, "element": "fire", "respawn": 55, "aggro": 2, "where": "the south of the Verge, and under the temple", "always": [], "drops": [["long_thorn", 1, 3, 40], ["grimy_moonfern", 1, 1, 14], ["moonfern_seed", 1, 2, 8], ["coins", 60, 320, 24], ["nature_rune", 3, 9, 8], ["nothing", 1, 1, 6]], "rare": [["scrap_medium", 48]]},
	"rootling": {"name": "Rootling", "examine": "It is looking for water. You are mostly water.", "model": "rootling", "scale": 1.2, "level": 58, "hp": 58, "atk": 50, "def": 38, "max": 8, "speed": 4, "acc": 32, "element": "fire", "respawn": 40, "aggro": 4, "where": "the west of the Under-temple", "always": [], "drops": [["long_thorn", 1, 1, 14], ["@herbs", 1, 1, 18], ["grimy_moonfern", 1, 1, 8], ["coins", 45, 220, 32], ["earth_rune", 20, 70, 10], ["nothing", 1, 1, 18]], "rare": [["scrap_medium", 60]]},
	"pot_gardener": {"name": "Terracotta gardener", "examine": "It was told to keep everything tidy. That was three hundred years ago.", "model": "potman", "look": "gardener_pot", "scale": 1.15, "level": 80, "hp": 92, "atk": 64, "def": 64, "max": 11, "speed": 5, "acc": 66, "element": "water", "guard": {"melee": 1.0, "ranged": 1.3, "magic": 0.7}, "respawn": 55, "aggro": 4, "where": "the middle of the Under-temple", "always": [["terracotta_shard", 1, 3]], "drops": [["coins", 90, 450, 36], ["verdite_battleaxe", 1, 1, 3], ["moonfern_seed", 1, 2, 10], ["grimy_frostbloom", 1, 1, 8], ["verdite_ore", 1, 1, 8], ["compost", 2, 5, 14], ["nothing", 1, 1, 21]], "rare": [["scrap_medium", 42]]},
	"sporecap": {"name": "Sporecap", "examine": "Do not stand downwind. There is no wind. That is worse.", "model": "sporecap", "scale": 1.25, "level": 86, "slayer": 55, "hp": 88, "atk": 72, "def": 56, "max": 10, "speed": 5, "style": "magic", "range": 6, "acc": 14, "guard": {"melee": 0.8, "ranged": 1.0, "magic": 1.3}, "respawn": 55, "aggro": 4, "where": "the east of the Under-temple", "always": [], "drops": [["spore_dust", 1, 3, 40], ["nature_rune", 6, 16, 14], ["death_rune", 4, 12, 12], ["coins", 90, 480, 24], ["grimy_moonfern", 1, 2, 10]], "rare": [["pitcher_staff", 160], ["scrap_medium", 40]]},
	"strangler": {"name": "Strangler", "examine": "It gives very long hugs.", "model": "strangler", "scale": 1.2, "level": 98, "slayer": 70, "hp": 114, "atk": 84, "def": 74, "max": 12, "speed": 4, "acc": 88, "element": "fire", "respawn": 60, "aggro": 5, "where": "the far north-west of the Under-temple, past the long hall", "always": [["big_bones", 1, 1]], "drops": [["heartvine", 1, 3, 34], ["long_thorn", 3, 8, 26], ["coins", 120, 640, 26], ["verdite_platebody", 1, 1, 2], ["death_rune", 6, 18, 12]], "rare": [["briar_blade", 128], ["scrap_medium", 34]]},
	"runner": {"name": "Runner", "examine": "A bit of Winifred that has gone to see what the noise is.", "model": "tendril", "scale": 1.0, "level": 50, "hp": 16, "atk": 46, "def": 18, "max": 5, "speed": 4, "acc": 24, "element": "fire", "called": true, "respawn": 4, "aggro": 14, "always": [], "drops": []},
	"winifred": {"name": "Winifred", "examine": "Somebody said that she would \"stay about this big\".", "model": "winifred", "scale": 1.45, "size": 4, "level": 124, "hp": 300, "atk": 94, "def": 84, "max": 16, "speed": 5, "style": "melee", "alt": "magic", "range": 12, "acc": 92, "element": "fire", "guard": {"melee": 0.9, "ranged": 1.1, "magic": 1.0}, "boss": true, "called": true, "respawn": 10, "aggro": 16, "brain": pack.winifred_brain, "always": [["long_thorn", 6, 14]], "drops": [["coins", 1500, 6000, 32], ["heartvine", 4, 9, 14], ["grimy_moonfern", 3, 7, 16], ["moonfern_seed", 2, 5, 10], ["verdite_platebody", 1, 1, 4], ["uncut_diamond", 1, 2, 10], ["nature_rune", 40, 90, 14]], "rare": [["winifreds_thorn", 70], ["pressed_flower", 45], ["winifred_cutting", 300]]}}

static func _looks() -> Dictionary: return {
	"dab": _look("#8a5a3a", "#2a1f18", "#2f5a6a", "#3a3a42", "#d8ccb0", ["hair_bun", "bodice", "vest", "sleeves_short", "forearms", "trousers", "boots"], {"build": SLIM}),
	"tansley": _look("#e0b088", "#8a7a5a", "#8a9a5a", "#5a4a36", "#e8dcc0", ["hair_side", "moust", "shirt", "apron", "sleeves", "trousers", "shoes"]),
	"deckhand": _look("#c8935f", "#3a2a1f", "#a8543a", "#3a4a5a", "#e8dcc0", ["hair_crop", "shirt", "sleeves_short", "forearms", "trousers", "bare_feet"], {"variants": [{}, {"skin": "#6a4430", "hair": "#1a1412", "shirt": "#d8c89a", "parts": ["hair_curly", "beard", "shirt", "vest", "sleeves_short", "forearms", "trousers", "boots"]}]}),
	"blunt": _look("#e8bc94", "#c8c4bc", "#c8b486", "#b8a272", "#8a5a3a", ["strawhat", "under", "hair_bun", "bodice", "vest", "sleeves", "trousers", "boots"], {"head": "#d8c89a", "weapon": "staff", "build": SLIM}),
	"pym": _look("#d9a679", "#7a4a22", "#c8b486", "#a89468", "#5a7a8a", ["strawhat", "under", "goatee", "shirt", "vest", "sleeves", "trousers", "shoes"], {"head": "#d8c89a", "build": {"lean": 6, "chest": [0.92, 1, 0.9]}}),
	"orme": _look("#8a5a3a", "#1a1412", "#7a5a8a", "#b8a272", "#e8dcc0", ["hair_tail", "bodice", "vest", "sleeves", "trousers", "boots"], {"build": SLIM}),
	"stew": _look("#e0b088", "#a8622a", "#8a4a3a", "#6a5a4a", "#efe6cf", ["cook_hat", "under", "bodice", "apron", "sleeves_short", "forearms", "skirt", "shoes"], {"head": "#f4f0e6", "build": {"torso": [1.1, 1, 1.2], "chest": [1.0, 1, 1.1]}}),
	"explorer": _look("#e8bc94", "#a8622a", "#c8b486", "#b8a272", "#8a5a3a", ["strawhat", "under", "shirt", "vest", "sleeves", "trousers", "boots"], {"head": "#d8c89a", "variants": [{}, {"skin": "#8a5a3a", "hair": "#1f1814", "parts": ["strawhat", "under", "beard", "shirt", "sleeves_short", "forearms", "trousers", "boots"]}, {"hair": "#c8a060", "parts": ["hair_long", "bodice", "vest", "sleeves", "trousers", "boots"], "build": SLIM}]}),
	"perch": _look("#a8744a", "#e0dcd4", "#4a7a4a", "#6a4a2a", "#e8b030", ["hair_bun", "bodice", "sleeves_wide", "skirt", "bare_feet", "necklace"], {"neck": "#e8b030", "gem": "#d8402f", "build": {"lean": 12, "head": [0.96, 0.97, 0.96]}}),
	"lofty": _look("#8a5a3a", "#1a1412", "#c8783a", "#4a5a3a", "#e8d8a0", ["hair_tail", "jerkin", "forearms", "trousers", "bare_feet"], {"build": {"legL": [0.94, 1.08, 0.94], "legR": [0.94, 1.08, 0.94], "chest": [0.94, 1, 0.92]}}),
	"twill": _look("#b8805a", "#4a3018", "#5a7a6a", "#6a5638", "#c8b484", ["hair_curly", "beard", "tunic", "sleeves_short", "forearms", "trousers", "bare_feet"]),
	"bramble": _look("#c8935f", "#8a3a1f", "#6a9a4a", "#5a6a3a", "#e8d070", ["hair_long", "bodice", "sleeves_short", "forearms", "skirt", "bare_feet"], {"build": SLIM}),
	"thimble": _look("#a8744a", "#c8c4bc", "#7a6a4a", "#5a4a36", "#a8c070", ["hair_bald", "beard_long", "tunic", "sleeves", "trousers", "bare_feet"], {"weapon": "rake", "build": {"lean": 10}}),
	"wren_kid": _look("#a8744a", "#3a2415", "#d8a03a", "#5a6a3a", "#4a7a4a", ["hair_curly", "shirt", "sleeves_short", "forearms", "trousers", "bare_feet"], {"build": {"head": [1.2, 1.18, 1.2]}}),
	"upstairs_folk": _look("#a8744a", "#3a2415", "#6a8a4a", "#6a4a2a", "#e8b030", ["hair", "tunic", "sleeves_short", "forearms", "trousers", "bare_feet"], {"variants": [{}, {"skin": "#8a5a3a", "hair": "#1a1412", "shirt": "#c86a3a", "parts": ["hair_long", "bodice", "sleeves_short", "forearms", "skirt", "bare_feet"], "build": SLIM}, {"skin": "#c8935f", "hair": "#6a3a1f", "shirt": "#4a7a8a", "parts": ["hair_crop", "beard", "jerkin", "forearms", "trousers", "bare_feet"]}, {"hair": "#8a7a6a", "shirt": "#8a5a7a", "legs": "#4a4a3a", "parts": ["hair_bun", "bodice", "vest", "sleeves_short", "forearms", "skirt", "bare_feet"], "build": SLIM}]}),
	"gardener_pot": {"show": [], "weapon": "rake"}}

# ---------------------------------------------------------------- things in the world
static func _objects() -> Dictionary:
	var d := {
	"verge_bell": {"name": "Ship's bell", "model": "tide_bell", "opt": ["Sail"], "ex": "One ring for \"wait\", two for \"wait for me\". Three is showing off.", "h": 1.8, "icon": "boat"},
	"vine_line": {"name": "Vine line", "model": "tree_slide", "opt": ["Slide"], "ex": "A vine, a wheel and a great deal of trust.", "h": 2.5},
	"verge_temple": {"name": "The great temple", "model": "j_temple", "opt": [], "ex": "A hundred feet of stone, and it is narrower at the bottom. Dr. Orme says that this is symbolic.", "size": [20, 20], "h": 9.0},
	"temple_steps": {"name": "Temple steps", "model": "", "opt": ["Enter", "Look-at"], "ex": "They lead up to a door that does not open, and down to one that might.", "size": [4, 2], "h": 1.6},
	"temple_words": {"name": "Carved words", "model": "temple_words", "opt": ["Read"], "size": [3, 1], "ex": "Three signs, cut deep, where everybody will see them on the way in.", "h": 1.5},
	"boot_scraper": {"name": "Stone bar", "model": "boot_scraper", "opt": ["Look-at", "Scrape-boots"], "ex": "An iron bar between two stones, by the door. Dr. Orme thinks it is an altar.", "size": [2, 1], "h": 0.7},
	"temple_out": {"name": "Temple door", "model": "", "opt": ["Go-through"], "ex": "The way out. It smells of outside.", "h": 2.8},
	"verge_slab": {"name": "Loose slab", "model": "ruin_floor", "opt": ["Dig-under"], "ex": "Somebody has put it down in a hurry.", "h": 0.3, "free": true},
	"verge_ladder": {"name": "Rope ladder", "model": "rope_ladder", "opt": ["Climb-up"], "ex": "It goes up, and up, and then somebody asks what you want.", "h": 5.0, "if": func() -> bool: return Quest.stage("verge_nearly") >= 3},
	"top_hole": {"name": "Rope ladder", "model": "ladder_hole", "opt": ["Climb-down"], "ex": "The villagers walk round it without looking.", "h": 1.0},
	"winnie_pot": {"name": "Little Winifred", "model": "little_winnie", "opt": ["Look-at"], "ex": "She has the good windowsill. She knows it.", "h": 1.1, "if": func() -> bool: return int(Game.flags.get("verge_cutting", 0)) == 1},
	"society_board": {"name": "Specimen board", "model": "notice_board", "opt": ["Read", "Spend-stamps"], "ex": "Things that the Society for Going and Looking would like to look at.", "h": 1.8, "size": [2, 1], "icon": "tasks"},
	"verge_can": {"name": "Tin of tea", "model": "crate", "opt": ["Search"], "ex": "It says TEA. It has said TEA for four years. There has never been any tea.", "h": 0.8},
	"verge_sluice": {"name": "Dam gate", "model": "sluice", "opt": ["Look-at", "Turn-wheel"], "ex": "It lets the river into a pipe. The pipe goes to the temple. It keeps the dust down.", "size": [2, 1], "h": 2.4},
	"plant_label": {"name": "Great wooden sign", "model": "plant_label", "opt": ["Read", "Water"], "ex": "Twelve feet high, pointed at the bottom, and stuck in the ground.", "size": [2, 1], "h": 3.2},
	"rain_barrel": {"name": "Rain barrel", "model": "barrel", "opt": ["Fill-can"], "ex": "Full to the top. The water is very still.", "h": 0.9},
	"mural_words": {"name": "Old mural", "model": "mural", "opt": ["Look-at"], "size": [3, 1], "ex": "Five pictures in a row, painted by somebody patient.", "h": 2.2},
	"pot_crack": {"name": "Crack in the wall", "model": "hung_roots", "opt": ["Go-through"], "ex": "Roots, and behind them a very large dark place. Something in it is humming.", "h": 2.6},
	"pot_way_out": {"name": "Gap in the roots", "model": "hung_roots", "opt": ["Go-through"], "ex": "The quick way out. It will be there if you need it.", "h": 2.6},
	"pot_tap": {"name": "Old tap", "model": "tap_off", "opt": ["Turn-off"], "ex": "As old as the temple. It leaks when somebody pulls on the pipes.", "h": 1.4},
	"verge_short": {"name": "Hanging vine", "model": "tree_swing", "opt": ["Swing-on"], "ex": "Level 58 Footwork, or a very long walk round.", "h": 3.0},
	"drumwood": {"name": "Drumwood", "model": "j_drumwood", "opt": ["Chop down"], "ex": "Hollow in the middle. It booms when it is cross.", "h": 3.4, "stump": "stump_big"},
	"heartvine": {"name": "Heartvine", "model": "j_heartvine", "opt": ["Chop down"], "ex": "Red, and warm, and it moves a little if you look away.", "h": 2.7, "stump": "stump_small"},
	"knuckle": {"name": "Knucklefruit tree", "model": "j_knuckle", "as": "tree", "opt": ["Pick"], "ex": "Forty small fists on a stick.", "h": 1.9, "stump": "j_knuckle_bare"},
	"tall_tree": {"name": "Cloud tree", "model": "j_tall", "as": "tree", "opt": [], "ex": "Far too big to chop. It would be like arguing with a church.", "h": 2.4},
	"lean_tree": {"name": "Leaning cloud tree", "model": "j_tall2", "as": "tree", "opt": [], "ex": "It has been about to fall over for two hundred years.", "h": 2.4},
	"fish_whisker": {"name": "Muddy swirl", "model": "", "opt": ["Jab"], "ex": "Two long whiskers, and then only mud.", "far": 3, "h": 0.6, "icon": "fishing"},
	"tree_rope": {"name": "Tightrope", "model": "tree_rope", "opt": ["Balance-on"], "ex": "Twill tied it. He was nearly finished when he was called to lunch.", "h": 1.8, "icon": "agility"},
	"tree_swing": {"name": "Swinging vine", "model": "tree_swing", "opt": ["Swing-over"], "ex": "It has held everybody so far, except Gordon.", "h": 3.0},
	"tree_branch": {"name": "Long branch", "model": "tree_branch", "opt": ["Creep-along"], "ex": "It is wider than it looks. It could hardly be narrower.", "h": 0.7},
	"tree_net": {"name": "Rope net", "model": "tree_net", "opt": ["Clamber-over"], "ex": "Up one side, down the other, and one boot stays in the middle.", "h": 2.4},
	"tree_leap": {"name": "Leaping board", "model": "tree_leap", "opt": ["Leap-off"], "ex": "The flag tells you which way the wind is. By then it is too late.", "h": 1.2},
	"tree_slide": {"name": "Slide home", "model": "tree_slide", "opt": ["Slide-down"], "ex": "Hold on with both hands, and think of soup.", "h": 2.5}}
	for i in 5: d["verge_sign_%d" % i] = {"name": "Hanging sign", "model": ["sign_broom", "sign_foot", "sign_roof", "sign_drop", "sign_hand"][i], "opt": ["Look-at"], "ex": "A picture on a board, with no words.", "h": 1.7}
	for k: String in Map.PLATE: d[Map.PLATE[k]] = {"name": "Carved stone", "model": Map.PLATE[k], "opt": [], "ex": {"s": "A seed.", "r": "A drop of rain.", "o": "A root.", "l": "A leaf.", "f": "A flower.", "x": "The sun, looking pleased with itself."}[k], "h": 0.2, "free": true}
	return d

# ---------------------------------------------------------------- area tasks
static func _tasks() -> Dictionary: return {"verge": {"name": "The Verge", "tiers": {
	"easy": {"tasks": [["verge_e1", "Sail to Damp Landing", {"do": ["travel", "verge"]}], ["verge_e2", "Eat a knucklefruit", {"do": ["eat", "knucklefruit"]}], ["verge_e3", "Finish Nearly There", {"do": ["quest", "verge_nearly"]}], ["verge_e4", "Defeat 15 parade ants", {"do": ["kill", "parade_ant"], "n": 15}], ["verge_e5", "Finish a lap of the Long Way Round", {"do": ["lap", "verge"]}]], "rewards": {"items": [["advice_1", 3], ["coins", 4000]], "text": ["Two knucklefruit from every tree"]}},
	"medium": {"tasks": [["verge_m1", "Finish 25 laps of the Long Way Round", {"do": ["lap", "verge"], "n": 25}], ["verge_m2", "Catch five dapplecats", {"do": ["hunt", "dapplecat"], "n": 5}], ["verge_m3", "Cut 30 drumwood logs", {"do": ["chop", "drumwood_logs"], "n": 30}], ["verge_m4", "Mix a climber's draught", {"do": ["brew", "climbing_potion_3"]}], ["verge_m5", "Finish The King of Nearly Everything", {"do": ["quest", "verge_king"]}], ["verge_m6", "Hand in three specimens", {"do": ["port", "specimen"], "n": 3}]], "rewards": {"items": [["advice_2", 1], ["coins", 12000]], "text": ["A quarter more Footwork XP for every lap of the Long Way Round", "One more stamp for every specimen"]}},
	"hard": {"tasks": [["verge_h1", "Beat Winifred", {"do": ["kill", "winifred"]}], ["verge_h2", "Beat Winifred without letting her drink", {"do": ["kill", "winifred_dry"]}], ["verge_h3", "Defeat 25 stranglers", {"do": ["kill", "strangler"], "n": 25}], ["verge_h4", "Make a briar blade or a barkshell shield", {"do": ["craft", ["briar_blade", "barkshell_shield"]]}], ["verge_h5", "Catch ten pocket gliders", {"do": ["hunt", "glider"], "n": 10}]], "rewards": {"items": [["advice_2", 3], ["coins", 30000]], "text": ["Ten more long thorns every time Winifred is beaten"]}}}}}

# ---------------------------------------------------------------- quests
static func _quests() -> Dictionary: return {
	"verge_nearly": {"giver": "blunt", "name": "Nearly There", "points": 2, "region": "The Verge", "level": "Medium", "length": "Short", "start": "Talk to Dame Honoria Blunt at Camp Nearly, in the Verge. Ships sail from Saltwhistle Docks.", "needs": {"quests": ["low_road"], "skills": {"agility": 35, "hunter": 30}}, "icon": "pym_map",
		"stages": {1: "Dame Honoria has been looking for the lost people of the Verge for four years. She says that she is nearly there. Mr. Pym, the map-maker, has worked out where their front door is. I should talk to him.", 2: "Mr. Pym's map says that the way in is 14 paces north and 9 paces west of the great stone face, north of the camp. There are four loose slabs round the face. I have a trowel. I should also read the map myself.", 3: "The map was upside down. Under the right slab was a bell-pull, and a rope ladder came down out of the trees. I should climb it, and see who is at the top."},
		"rewards": {"xp": {"agility": 4000, "hunter": 4000}, "text": ["Upstairs: a village with a bank, shops and garden patches", "The Long Way Round, a treetop course from level 52 Footwork"]}},
	"verge_feet": {"giver": "orme", "name": "Mind the Step", "points": 2, "region": "The Verge", "level": "Hard", "length": "Medium", "start": "Talk to Dr. Orme at Camp Nearly.", "needs": {"quests": ["verge_nearly"], "skills": {"herblore": 40, "agility": 45}}, "icon": "society_hat",
		"stages": {1: "The great temple has three signs carved by its door: a broom, a foot, and one roof inside another. I should go and look at them.", 2: "I have seen the signs. Dr. Orme will want to know.", 3: "Dr. Orme reads it as \"Scourge the trampled, tomb-goer.\" But the people Upstairs still hang signs like these outside their houses. I should find the same three there and see what they are for.", 4: "I know what the three signs mean Upstairs. I should read the words at the temple again.", 5: "It says \"Clean feet, inside.\" It is not a curse. There is a stone bar by the door, and my boots are filthy.", 6: "The door opened. Somebody should tell Dr. Orme."},
		"rewards": {"xp": {"agility": 7000, "herblore": 6000}, "text": ["The Under-temple", "Moonfern draughts, from level 57 Brewing"]}},
	"verge_king": {"giver": "blunt", "name": "The King of Nearly Everything", "points": 2, "region": "The Verge", "level": "Hard", "length": "Long", "start": "Talk to Dame Honoria Blunt at Camp Nearly.", "needs": {"quests": ["verge_feet"], "skills": {"agility": 52, "woodcutting": 54}, "combat": 60}, "icon": "label_rubbing",
		"stages": {1: "Dame Honoria believes that King Watterspa Ringley is buried under the temple. His hall is tiled with traps. There is an old mural by the way in. Everything has an order in which it grows.", 2: "I am over the tiles. The throne room is just ahead, and there is something tall in the middle of it.", 3: "There is no king. It is a label. \"WINIFRED. WATER SPARINGLY.\" I should show Dr. Orme and Dame Honoria the rubbing.", 4: "The temple is a flowerpot. The whole jungle grew out of it, and the expedition has been watering it for four years. Their dam gate is by the Long Drop, and the wheel is stuck. Three drumwood logs would make a lever.", 5: "The water is off. Auntie Perch should be told, before somebody else tells her."},
		"rewards": {"xp": {"woodcutting": 12000, "agility": 10000}, "text": ["Vine lines between five places in the Verge", "Recipes for thorns, heartvine and barkshell"]}},
	"verge_winifred": {"giver": "perch", "name": "Water Sparingly", "points": 3, "region": "The Verge", "level": "Expert", "length": "Long", "start": "Talk to Auntie Perch, Upstairs.", "needs": {"quests": ["verge_king"], "skills": {"herblore": 60, "woodcutting": 60, "agility": 60}, "combat": 78}, "icon": "winifred_cutting",
		"stages": {1: "Winifred has had plenty for four years, and now she has had nothing for a week. She has taken eleven chairs and Mr. Pym. There may be more on the label in the Under-temple, but a heartvine has grown over the back of it. An axe will do it.", 2: "\"Four cups. Not three. Not five. And bones, if you have any. Say good morning.\" There is a rain barrel by the label. I need Auntie Perch's watering can, and one set of big bones.", 3: "I have a can with exactly four cups in it. I should water her at the label, say good morning, and be ready for it to be too late.", 4: "Winifred is quiet, and a good deal smaller. She let go of Mr. Pym, and of a piece of herself. Auntie Perch is waiting."},
		"rewards": {"xp": {"herblore": 20000, "woodcutting": 15000, "defence": 15000}, "items": [["advice_2", 2]], "text": ["Winifred can be woken again, for her thorns", "Verge Teleport, from level 66 Spellwork"]}}}
