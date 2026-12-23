extends RefCounted
## The tables of the Laurels: who has retired there, what grows there, and what is left to learn after level 80.
const Map := preload("map.gd")
const Grizel := preload("grizel.gd")

static func _look(skin: String, hair: String, shirt: String, legs: String, trim: String, parts: Array, extra := {}) -> Dictionary:
	var d := {"skin": skin, "hair": hair, "shirt": shirt, "legs": legs, "trim": trim, "feet": "#2a231c", "show": [], "parts": parts}
	d.merge(extra, true)
	return d

const DROPS := {"la_ogre": [["coins", 600, 2600, 40], ["shark", 1, 2, 14], ["verdite_bar", 1, 2, 10], ["death_rune", 8, 20, 12], ["scrap_elite", 1, 1, 2], ["la_velvet", 1, 1, 6], ["nothing", 1, 1, 16]],
	"la_lich": [["death_rune", 15, 40, 26], ["dusk_rune", 6, 18, 20], ["coins", 800, 3200, 26], ["grimy_evenbell", 1, 2, 10], ["evenbell_seed", 1, 1, 4], ["mystic_robe_top", 1, 1, 4], ["nothing", 1, 1, 10]],
	"la_drake": [["coins", 1500, 5200, 34], ["sunsteel_bar", 1, 2, 12], ["gloam_ore", 1, 2, 12], ["uncut_diamond", 1, 2, 10], ["death_rune", 20, 50, 14], ["tr_box_3", 1, 1, 4], ["nothing", 1, 1, 14]]}

static func tables() -> Dictionary:
	var at := Map.AT
	var steps := {}
	for i in Map.COURSE.size(): steps["la_step_%d" % i] = {"name": Map.COURSE[i][5], "model": Map.COURSE[i][6], "opt": [{"jump": "Hop-over", "climb": "Climb-over", "balance": "Walk-along"}[Map.COURSE[i][4]], "Look-at"], "ex": Map.COURSE[i][7], "h": 1.4}
	var things := {
		"kingswood": {"name": "Kingswood tree", "model": "la_kingswood", "opt": ["Chop down"], "ex": "Very tall, very straight, and it does not think much of you.", "h": 4.2, "stump": "stump_big"},
		"laurel": {"name": "Great laurel", "model": "la_laurel", "opt": ["Chop down"], "ex": "Wreaths have been cut from it for six hundred years. It has kept count.", "h": 3.2, "stump": "stump_big"},
		"fish_doze": {"name": "Snoring water", "model": "", "opt": ["Doze"], "ex": "Something down there is asleep. It seems like a good idea.", "far": 3, "h": 0.6, "icon": "fishing"},
		"fish_regal": {"name": "Golden swirl", "model": "", "opt": ["Present-fly"], "ex": "It is waiting to be asked properly.", "far": 3, "h": 0.6, "icon": "fishing"},
		"la_stairs": {"name": "Cellar steps", "model": "stairs_down", "opt": ["Climb-down"], "ex": "THE TROPHY ROOM. PLEASE DO NOT FEED THE TROPHIES.", "h": 1.0},
		"la_door": {"name": "Very large door", "model": "la_bigdoor", "opt": ["Go-through"], "ex": "There is a brass plate: GRIZELDA. DO NOT RING. I WILL KNOW.", "h": 3.0},
		"la_door_back": {"name": "Very large door", "model": "la_bigdoor", "opt": ["Go-through"], "ex": "The way out. Nobody would blame you.", "h": 3.0},
		"la_bell": {"name": "Visitors' book", "model": "podium", "opt": ["Read"], "ex": "Nine signatures. Eight are slightly burnt.", "h": 1.4},
		"la_plinth": {"name": "Empty plinth", "model": "la_plinth", "opt": ["Work-on", "Look-at"], "ex": "Somebody is supposed to be on top of it.", "h": 1.6},
		"la_bed": {"name": "Hammock", "model": "hammock", "opt": ["Rest"], "ex": "Nobody would mind.", "size": [2, 1], "h": 1.0}}
	things.merge(steps)
	return {
	"NPCS": _npcs(), "LOOKS": _looks(), "OBJECTS": things,
	"TREES": {"kingswood": {"level": 82, "xp": 285.0, "log": "kingswood_logs", "hard": 9.6, "deplete": 0.125, "respawn": 160}, "laurel": {"level": 94, "xp": 380.0, "log": "laurel_logs", "hard": 13.0, "deplete": 0.1, "respawn": 190}},
	"LOGS": {"kingswood_logs": [84, 350.0], "laurel_logs": [94, 430.0]},
	"ROCKS": {"gloam": {"level": 92, "xp": 160.0, "ore": "gloam_ore", "hard": 12.5, "respawn": 420}},
	"FISHING": {"Doze": {"tool": "fishing_rod", "bait": "fishing_bait", "catch": [["raw_dozer", 86, 158.0]]}, "Present-fly": {"tool": "fly_rod", "bait": "bright_plume", "catch": [["raw_regal", 95, 230.0]]}},
	"CROPS": {"la_onion_seed": {"level": 85, "plant": 120.0, "harvest": 138.0, "type": "allotment", "gives": "la_onion", "stage": 110, "n": 3}, "evenbell_seed": {"level": 90, "plant": 190.0, "harvest": 215.0, "type": "herb", "gives": "grimy_evenbell", "stage": 115, "n": 1}},
	"HERBS": {"evenbell": [85, 24.0]},
	"POTIONS": {"greater_cordial": ["mining", "woodcutting", "fishing", "hunter", "farming"], "greater_evening": ["magic", "ranged", "defence"]},
	"ALTARS": {"dusk": [82, 16.0, 99]},
	"BONES": {"gloam_bones": 130.0},
	"PREY": {"la_hare": {"trap": "box", "level": 83, "xp": 380.0, "loot": [["la_velvet", 1, 1], ["raw_hare", 1, 1]]}, "la_badger": {"trap": "log", "level": 92, "xp": 540.0, "loot": [["la_brush", 1, 1], ["big_bones", 1, 1]]}},
	"PICKPOCKET": {"la_knight": {"level": 82, "xp": 205.0, "loot": [["coins", 220, 420], ["coins", 220, 420], ["shark", 1, 1], ["death_rune", 2, 5], ["tr_box_3", 1, 1], ["uncut_ruby", 1, 1]], "dmg": 5}, "la_mabel": {"level": 93, "xp": 320.0, "loot": [["coins", 600, 1100], ["coins", 600, 1100], ["uncut_diamond", 1, 1], ["law_rune", 4, 9], ["tr_lemon_pip", 1, 1]], "dmg": 7}},
	"SPELLS": [{"id": "laurels_tele", "name": "Laurels Teleport", "level": 84, "runes": {"law_rune": 2, "dusk_rune": 1, "air_rune": 5}, "xp": 104.0, "type": "teleport", "to": [at.x + 36, at.y + 41], "icon": "la_wreath", "col": "#e8a860", "desc": "Takes you to the lawn at the Laurels. Finish Resting on Their Laurels first.", "quest": "laurels"},
		{"id": "eventide", "name": "Eventide", "level": 86, "runes": {"dusk_rune": 1, "water_rune": 7, "air_rune": 5}, "xp": 51.0, "type": "combat", "max": 30, "col": "#e8a060", "icon": "dusk_rune"},
		{"id": "nightfall", "name": "Nightfall", "level": 95, "runes": {"dusk_rune": 2, "death_rune": 2, "earth_rune": 8}, "xp": 58.0, "type": "combat", "max": 35, "col": "#6a4a9a", "icon": "dusk_rune"}],
	"PRAYERS": [{"id": "vow_champion", "name": "Vow of the Champion", "level": 70, "drain": 38.0, "attack": 1.20, "strength": 1.21, "defence": 1.20, "group": ["atk", "str", "def"], "icon": "champion_cape", "desc": "Finish Resting on Their Laurels first.", "quest": "laurels"},
		{"id": "vow_falcon", "name": "Vow of the Falcon", "level": 74, "drain": 38.0, "ranged": 1.21, "defence": 1.20, "group": ["atk", "str", "def"], "icon": "elder_shortbow", "desc": "Finish Resting on Their Laurels first.", "quest": "laurels"},
		{"id": "vow_moon", "name": "Vow of the Moon", "level": 77, "drain": 38.0, "magic": 1.21, "defence": 1.20, "group": ["atk", "str", "def"], "icon": "mystic_hat", "desc": "Finish Resting on Their Laurels first.", "quest": "laurels"}],
	"TRAVEL": {"ship": {"stops": {"laurels": {"name": "The Laurels, where heroes retire", "at": [at.x + 36, at.y + 58], "price": 400, "needs": {"points": 15}, "note": "Five days. Nobody hurried. At the end of it there was a smell of cut grass, and somebody asked you to keep your voice down."}}}},
	"SEA": {"PORTS": {"laurels": {"name": "The Laurels", "level": 60, "berth": [at.x + 41, at.y + 61], "land": [at.x + 37, at.y + 59], "moor": [at.x + 37, at.y + 60], "board": [at.x + 33, at.y + 55]}},
		"WANTS": {"laurels": [["shark", 6], ["cake", 4], ["yew_plank", 4], ["mug_tea", 3]]}},
	"SHOPS": {"laurels": {"name": "The Honesty Box", "stock": [["shark", 60], ["cake", 20], ["prayer_potion_3", 12], ["vial_water", 200], ["fishing_bait", 1000], ["bright_plume", 120], ["rune_essence", 500], ["knife", 5], ["box_trap", 10], ["tinderbox", 5]]},
		"laurels_garden": {"name": "Loam's Last Cuttings", "stock": [["la_onion_seed", 60], ["evenbell_seed", 6], ["compost", 60], ["spade", 5], ["rake", 5], ["seed_dibber", 5], ["watering_can", 3]]}},
	"SLAYER_TASKS": [["la_ogre", 1, 95, "laurels"], ["la_lich", 85, 100, "laurels"], ["la_drake", 92, 105, "laurels"]],
	"CLIMATES": {"laurels": ["#c8807a", "#e8c08a", 34.0, 66.0, "#d8b8a8", 0.70, "#ffd090", 0.90]},
	"TRACKS": {"laurels": ["Nothing Before Noon", "An island where heroes retire."]},
	"FIGHT": {"la_ogre": "growl", "la_drake": "growl"},
	"SITES": {"bank_laurels": {"act": "bank", "at": [at.x + 31, at.y + 28], "r": 3}, "laurels_lawn": {"act": "rest", "say": "square", "at": [at.x + 36, at.y + 40], "r": 4, "cap": 3, "w": 1.0}},
	"RESTS": {"laurels": ["laurels_lawn"]},
	"COLLECTION": {"The Laurels": ["kingswood_logs", "laurel_logs", "gloam_ore", "raw_dozer", "raw_regal", "la_velvet", "la_brush", "gloam_axe", "gloam_pickaxe", "gloam_shield", "la_kingsbow", "la_kingslong", "la_cloak", "la_mitts", "la_wreath", "la_slippers", "la_toothpick", "la_scale"]},
	"QUESTS": {"laurels": {"giver": "la_matron", "name": "Resting on Their Laurels", "points": 3, "region": "The Laurels", "level": "Hard", "length": "Medium", "start": "Take the ship from Saltwhistle Docks to the Laurels, and talk to Matron Plumtree in the clubhouse.", "needs": {"quests": ["king"], "points": 15, "skills": {"cooking": 60, "agility": 50}, "combat": 70}, "bring": ["cake", "shark"], "icon": "la_wreath",
		"stages": {1: "It is the Founders' Dinner, and nobody will sit with anybody. Matron Plumtree wants me to find out why. I should talk to Sir Barnaby on the lawn, Dame Hesper by the altar and Old Nock at the pond.", 2: "It is all one argument. Forty years ago the three of them killed a dragon called Grizelda, and each says that it was them who did it. Matron looked at me oddly, and said that I should ask Grizelda. She is in the Trophy Room, under the north-west of the island, behind the very large door.", 3: "Grizelda is alive, retired, and very cross about it. She will come to dinner if somebody fights her properly first. Nobody has, for forty years. I should bring good food, and ask her for a match.", 4: "She lost, and she has not been so happy in years. Now for the dinner. Matron needs three cakes and three cooked sharks.", 5: "Everybody is in the clubhouse. I should talk to Matron Plumtree when I am ready to sit down."},
		"rewards": {"xp": {"hitpoints": 12000, "cooking": 9000, "prayer": 9000}, "items": [["la_wreath", 1]], "text": ["The Vows of the Champion, the Falcon and the Moon, from levels 70, 74 and 77 Vows", "Laurels Teleport, from level 84 Spellwork", "Grizelda will fight you again whenever you like"]}}},
	"DIARIES": {"laurels": {"name": "The Laurels", "giver": "la_steward", "tiers": {
		"easy": {"tasks": [["la_e1", "Rest in the hammock", {"do": ["rest", "laurels"]}], ["la_e2", "Talk to Sir Barnaby", {"do": ["talk", "la_barnaby"]}]], "rewards": {"items": [["advice_2", 1], ["coins", 5000]]}},
		"medium": {"tasks": [["la_m1", "Finish the Constitutional", {"do": ["lap", "laurels"]}], ["la_m2", "Finish Resting on Their Laurels", {"do": ["quest", "laurels"]}]], "rewards": {"items": [["advice_2", 4], ["coins", 50000]]}},
		"hard": {"tasks": [["la_h1", "Chop 50 kingswood logs", {"do": ["chop", "kingswood_logs"], "n": 50}], ["la_h2", "Pick 25 retired pockets", {"do": ["steal", "la_knight"], "n": 25}], ["la_h3", "Finish three statues", {"do": ["statue", ""], "n": 3}], ["la_h4", "Beat Grizelda 5 times", {"do": ["kill", "la_boss"], "n": 5}], ["la_h5", "Craft 200 dusk motes", {"do": ["rune", "dusk_rune"], "n": 200}]], "rewards": {"items": [["advice_2", 10], ["coins", 300000]]}},
		"elite": {"tasks": [["la_x1", "Do the Constitutional briskly 25 times", {"do": ["lap", "laurels_brisk"], "n": 25}], ["la_x2", "Catch a regal salmon", {"do": ["fish", "raw_regal"]}], ["la_x3", "Finish all six statues", {"do": ["statue", ""], "n": 6}], ["la_x4", "Smith a gloamsteel round shield", {"do": ["smith", "gloam_shield"]}], ["la_x5", "Beat Grizelda 50 times", {"do": ["kill", "la_boss"], "n": 50}]], "rewards": {"items": [["advice_2", 25], ["coins", 1500000]]}}}}}}

static func _npcs() -> Dictionary:
	var here := func(id: String, n: String, ex: String, opts: Array, extra := {}) -> Dictionary:
		var d := {"name": n, "examine": ex, "model": "human", "look": id, "options": opts}
		d.merge(extra)
		return d
	var fight := func(l: int, hp: int, atk: int, dfn: int, mx: int, extra: Dictionary) -> Dictionary:
		var d := {"level": l, "hp": hp, "atk": atk, "def": dfn, "max": mx, "speed": 5, "respawn": 60, "aggro": 4}
		d.merge(extra, true)
		return d
	return {
	"la_matron": here.call("la_matron", "Matron Plumtree", "She has faced down eleven dragons' worth of heroes, before breakfast.", ["Talk-to"]),
	"la_steward": here.call("la_steward", "Crumpsall", "The steward. He was a henchman, once. He misses the hours.", ["Talk-to", "Trade"], {"shop": "laurels"}),
	"la_loam": here.call("la_loam", "Professor Loam", "He once talked a forest out of a war. Now he does onions.", ["Talk-to", "Trade"], {"shop": "laurels_garden"}),
	"la_barnaby": here.call("la_barnaby", "Sir Barnaby Strake", "He killed nine dragons. He will tell you about all twelve.", ["Talk-to"]),
	"la_hesper": here.call("la_hesper", "Dame Hesper Locke", "She turned back an army with one word. She will not say which.", ["Talk-to"]),
	"la_nock": here.call("la_nock", "Old Nock", "He could shoot the wings off a fly. The fly's family have never forgotten it.", ["Talk-to"]),
	"la_mabel": here.call("la_mabel", "Fingers Mabel", "Check your pockets. No, the other ones.", ["Talk-to", "Pickpocket"]),
	"la_crabtree": here.call("la_crabtree", "Bosun Crabtree", "He rowed round the world to get away from the sea.", ["Talk-to", "Travel"], {"travel": ["ship", "laurels"]}),
	"la_mate": here.call("la_mate", "Crabtree's mate", "She holds the boat, and the opinions.", ["Talk-to", "Travel"], {"travel": ["ship", "saltwhistle"]}),
	"la_knight": here.call("la_knight", "Retired knight", "He is not asleep. He is resting his visor.", ["Pickpocket", "Talk-to"]),
	"la_grizelda": {"name": "Grizelda", "examine": "She is knitting something with four arms.", "model": "ridge_drake", "scale": 1.5, "size": 3, "options": ["Talk-to", "Spar"], "if": func() -> bool: return not Grizel.out()},
	"la_boss": fight.call(158, 430, 124, 104, 19, {"name": "Grizelda, Dragon", "examine": "She has put her knitting down.", "model": "ridge_drake", "scale": 1.7, "size": 3, "boss": true, "called": true, "acc": 40, "brain": Grizel.brain, "always": [["gloam_bones", 1, 1]], "drops": [["coins", 9000, 26000, 30], ["sunsteel_platebody", 1, 1, 8], ["gloam_ore", 2, 5, 14], ["uncut_diamond", 3, 6, 12], ["dusk_rune", 40, 90, 14], ["evenbell_seed", 1, 3, 10], ["shark", 6, 12, 12]], "rare": [["la_slippers", 40], ["la_toothpick", 60], ["la_scale", 60], ["pet_knit", 120]]}),
	"la_kin": fight.call(60, 34, 60, 30, 5, {"name": "Grandchild", "examine": "Sticky, loud and slightly on fire.", "model": "drake", "scale": 0.45, "called": true, "always": [], "drops": [], "speed": 4}),
	"la_ogre": fight.call(112, 140, 92, 80, 13, {"name": "Semi-retired ogre", "examine": "He only smashes at weekends now.", "model": "human", "look": "la_ogre", "scale": 1.6, "size": 2, "always": [["big_bones", 1, 1]], "drops": DROPS.la_ogre}),
	"la_lich": fight.call(126, 118, 108, 82, 14, {"name": "Emeritus lich", "examine": "He keeps his soul in a biscuit tin. It is a different tin each week, and he has lost track.", "model": "human", "look": "la_lich", "style": "magic", "range": 6, "slayer": 85, "guard": {"melee": 1.0, "ranged": 0.8, "magic": 1.5}, "always": [["tr_old_bones", 1, 1]], "drops": DROPS.la_lich}),
	"la_drake": fight.call(138, 172, 116, 98, 16, {"name": "Gloam drake", "examine": "A niece.", "model": "ridge_drake", "scale": 1.0, "size": 2, "slayer": 92, "element": "water", "alt": "magic", "range": 4, "always": [["gloam_bones", 1, 1]], "drops": DROPS.la_drake}),
	"la_hare": {"name": "Velvet hare", "examine": "It has never been hurried in its life.", "model": "hopper", "tint": {"body": "#9a6a8a"}, "scale": 1.0, "respawn": 25},
	"la_badger": {"name": "Gentleman badger", "examine": "He looks as if he is about to complain to somebody.", "model": "critter", "tint": {"body": "#2a2a30", "wing": "#f0f0ec"}, "scale": 1.7, "respawn": 28}}

static func _looks() -> Dictionary: return {
	"la_matron": _look("#d8a890", "#c8c4bc", "#f0ece0", "#5a7a9a", "#5a7a9a", ["hair_bun", "bodice", "sleeves", "apron", "skirt", "shoes"]),
	"la_steward": _look("#a8785a", "#2a2420", "#2a2a34", "#2a2a34", "#c8a040", ["hair_side", "moust", "vest", "sleeves", "trousers", "shoes"]),
	"la_loam": _look("#8a5a3c", "#e8e4dc", "#6a7a3a", "#5a4a34", "#c8b070", ["strawhat", "beard_long", "shirt", "sleeves_short", "forearms", "apron", "trousers", "boots"], {"head": "#d8b860"}),
	"la_barnaby": _look("#e0b090", "#f0ece4", "#8a2a2a", "#3a3a44", "#d8b050", ["hair_side", "moust", "plate", "pauldronL", "pauldronR", "sleeves", "trousers", "shoes"], {"plate": "#b8bcc4"}),
	"la_hesper": _look("#6a4630", "#e8e8ec", "#4a3a7a", "#4a3a7a", "#e8c060", ["hair_long", "robe", "sleeves_wide", "skirt", "necklace", "shoes"]),
	"la_nock": _look("#c8a078", "#c8c4bc", "#4a6a3a", "#5a4a34", "#8a6a3a", ["hood", "goatee", "jerkin", "sleeves", "trousers", "boots"], {"head": "#4a6a3a"}),
	"la_mabel": _look("#d8a888", "#b8b4b0", "#7a4a7a", "#4a3a4a", "#c8a0c8", ["hair_bun", "bodice", "sleeves", "skirt", "shoes"]),
	"la_crabtree": _look("#b07850", "#e8e4dc", "#2a4a6a", "#3a3a42", "#d8d0b8", ["hair_bald", "beard", "jerkin", "sleeves_short", "forearms", "trousers", "boots"]),
	"la_mate": _look("#7a4e34", "#1f1814", "#2a4a6a", "#4a4438", "#d8d0b8", ["hair_tail", "shirt", "vest", "sleeves_short", "forearms", "trousers", "boots"]),
	"la_knight": _look("#d8b090", "#d8d4cc", "#6a7a9a", "#5a5a64", "#c8a040", ["helm_open", "moust", "plate", "sleeves", "trousers", "shoes"], {"plate": "#a8acb4", "head": "#a8acb4"}),
	"la_ogre": _look("#8a9a6a", "#4a3a2a", "#6a4a6a", "#4a4a3a", "#c8a040", ["hair_crop", "ears", "vest", "forearms", "trousers", "bare_feet"]),
	"la_lich": _look("#c8ccb8", "#e8e4d8", "#5a2a4a", "#5a2a4a", "#e0c060", ["skull_head", "ribs", "limb_bones", "robe", "sleeves_wide", "skirt", "necklace", "shoes"])}
