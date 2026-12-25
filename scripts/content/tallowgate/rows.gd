extends RefCounted
## The people, monsters, shops and quests of the Low Road and Tallowgate.

const WOMAN := {"chest": [0.88, 1, 0.94], "head": [0.96, 0.97, 0.96]}
## Name, level, trick: "" none, "slam" marks the ground round you, "cross" marks lines, "both".
const FIGHTERS := [["Nervous Colin", 12, ""], ["Big Small", 20, ""], ["The Haddock", 28, "slam"], ["Agnes", 37, "slam"], ["Mister Pleasant", 46, "cross"], ["The Other Agnes", 56, "slam"], ["Unlucky Vin", 67, "cross"], ["The Accountant", 79, "both"], ["Old Reliable", 92, "both"], ["Sergeant Holt's Mother", 108, "both"]]

static func _look(skin: String, hair: String, shirt: String, legs: String, trim: String, parts: Array, extra := {}) -> Dictionary:
	var d := {"skin": skin, "hair": hair, "shirt": shirt, "legs": legs, "trim": trim, "feet": "#2a231c", "show": [], "parts": parts}
	d.merge(extra, true)
	return d

static func tables(pack: Pack) -> Dictionary:
	var npcs := {
		"hale": {"name": "Warden Hale", "examine": "He's been sitting there since spring.", "model": "human", "look": "hale", "options": ["Talk-to"]},
		"candle_boy": {"name": "Enterprising boy", "examine": "He has candles, and he knows you don't.", "model": "human", "look": "candle_boy", "scale": 0.8, "options": ["Talk-to"]},
		"crisp": {"name": "Provost Imelda Crisp", "examine": "She's reading three things at once.", "model": "human", "look": "crisp", "options": ["Talk-to"]},
		"thackle": {"name": "Ambrose Thackle", "examine": "He's standing in front of a crack in the wall.", "model": "human", "look": "thackle", "options": ["Talk-to"]},
		"quill": {"name": "Mr. Quill", "examine": "His shoes make no sound at all.", "model": "human", "look": "quill", "options": ["Talk-to"], "if": func() -> bool: return Quest.at("notches", 3)},
		"jory": {"name": "Lamplighter Jory", "examine": "Wax on his sleeves, smoke in his eyebrows.", "model": "human", "look": "jory", "options": ["Talk-to", "Trade"], "shop": "jory"},
		"crumb": {"name": "Perpetua Crumb", "examine": "She's tasting the air.", "model": "human", "look": "crumb", "options": ["Talk-to", "Trade"], "shop": "crumb"},
		"moll": {"name": "Ratcatcher Moll", "examine": "She has a net, a hat and a treaty.", "model": "human", "look": "moll", "options": ["Talk-to"]},
		"loam": {"name": "Phineas Loam", "examine": "One of his eyebrows is glowing.", "model": "human", "look": "loam", "options": ["Talk-to", "Trade"], "shop": "loam"},
		"holt": {"name": "Sergeant Bruna Holt", "examine": "She's counting your weak points.", "model": "human", "look": "holt", "icon": "fight", "options": ["Talk-to", "Fight"]},
		"wick": {"name": "Tobias Wick", "examine": "He's slightly shiny.", "model": "human", "look": "wick", "options": ["Talk-to", "Trade"], "shop": "wick"},
		"fruit_seller": {"name": "Greengrocer", "examine": "He has opinions about turnips.", "model": "human", "look": "fruit_seller", "icon": "stalls", "options": ["Trade"], "shop": "fruit"},
		"tg_clerk": {"name": "Moot clerk", "examine": "Eleven minutes for lunch, and this is minute nine.", "model": "human", "look": "tg_clerk", "options": ["Talk-to", "Pickpocket"]},
		"evening_staff": {"name": "Somebody in soft shoes", "examine": "You nearly didn't see them. They're upset you did.", "model": "human", "look": "wick_thief", "options": ["Talk-to"], "if": func() -> bool: return Quest.at("night", 3)},
		"excellency_court": {"name": "His Excellency", "examine": "Address him correctly.", "model": "rat", "scale": 3.0, "size": 2, "options": ["Talk-to", "Duel"], "if": pack.court_open},
		"excellency": {"name": "His Excellency", "examine": "He's put down his paperwork.", "model": "rat", "scale": 3.4, "size": 2, "level": 40, "hp": 100, "atk": 34, "def": 26, "max": 6, "speed": 4, "boss": true, "called": true, "acc": 6, "respawn": 8, "aggro": 9, "brain": pack.excellency_brain, "always": [["big_bones", 1, 1]], "drops": [["coins", 150, 700, 40], ["candle", 6, 18, 14], ["gold_bar", 1, 3, 14], ["steel_platelegs", 1, 1, 8], ["uncut_sapphire", 1, 3, 14], ["cake", 1, 3, 10]], "rare": [["tiny_crown", 60]]},
		"sewer_rat": {"name": "Sewer rat", "examine": "A rat with a city education.", "model": "rat", "scale": 1.1, "level": 7, "hp": 9, "atk": 7, "def": 4, "max": 1, "speed": 4, "acc": -20, "respawn": 28, "aggro": 4, "always": [["bones", 1, 1]], "drops": [["coins", 1, 14, 35], ["candle", 1, 2, 10], ["bread", 1, 1, 5], ["nothing", 1, 1, 50]]},
		"gutter_slime": {"name": "Gutter slime", "examine": "It has things in it. Some of them are coins.", "model": "slime", "tint": {"body": "#6a8a4a"}, "scale": 1.3, "level": 22, "hp": 36, "atk": 14, "def": 10, "max": 3, "speed": 5, "element": "fire", "guard": {"melee": 1.6, "ranged": 1.6, "magic": 0.6}, "respawn": 36, "aggro": 4, "always": [], "drops": [["coins", 8, 60, 45], ["fat", 1, 2, 14], ["grimy_bitterwort", 1, 1, 8], ["chaos_rune", 1, 3, 8], ["leather_boots", 1, 1, 3], ["nothing", 1, 1, 22]]},
		"wick_thief": {"name": "Wick thief", "examine": "In fairness, they're very good wicks.", "model": "human", "look": "wick_thief", "level": 27, "hp": 28, "atk": 25, "def": 17, "max": 4, "speed": 3, "respawn": 38, "always": [["bones", 1, 1]], "drops": [["coins", 14, 85, 45], ["candle", 2, 6, 20], ["chaos_rune", 1, 4, 8], ["steel_dagger", 1, 1, 4], ["silk", 1, 1, 6], ["nothing", 1, 1, 17]]},
		"watchman": {"name": "Watchman", "examine": "He's seen nothing, and will say so in court.", "model": "human", "look": "watchman", "level": 35, "hp": 38, "atk": 31, "def": 30, "max": 5, "speed": 4, "acc": 4, "respawn": 42, "options": ["Talk-to"], "always": [["bones", 1, 1]], "drops": [["coins", 20, 110, 50], ["steel_shield", 1, 1, 4], ["steel_sword", 1, 1, 5], ["iron_bar", 1, 2, 8], ["candle", 1, 3, 10], ["nothing", 1, 1, 23]]},
		"tallow_golem": {"name": "Tallow golem", "examine": "It drips.", "model": "waxman", "tint": {"body": "#e6d8b0"}, "size": 2, "level": 42, "hp": 56, "atk": 35, "def": 30, "max": 6, "speed": 5, "element": "fire", "acc": 14, "guard": {"ranged": 1.4, "magic": 0.8}, "respawn": 46, "always": [["tallow", 1, 2]], "drops": [["candle", 3, 9, 26], ["coins", 25, 130, 36], ["law_rune", 1, 3, 8], ["staff_fire", 1, 1, 2], ["cobalt_dagger", 1, 1, 3], ["nothing", 1, 1, 25]]},
		"candle_wraith": {"name": "Candle wraith", "examine": "It went out, and it didn't like it.", "model": "shade", "float": true, "level": 47, "hp": 42, "atk": 40, "def": 28, "max": 6, "speed": 4, "style": "magic", "element": "water", "respawn": 48, "aggro": 4, "range": 1, "always": [], "drops": [["fire_rune", 15, 50, 26], ["death_rune", 1, 5, 14], ["candle", 4, 10, 16], ["coins", 30, 170, 26], ["mystic_hat", 1, 1, 1], ["nothing", 1, 1, 17]], "rare": [["wick_hat", 220]]}}
	var looks := {
		"hale": _look("#b8805a", "#7a5a3a", "#2f6a4a", "#4a3a2a", "#d8c890", ["hair_long", "beard_long", "tunic", "sleeves", "trousers", "boots", "cape"], {"cape": "#2f6a4a"}),
		"candle_boy": _look("#e0b088", "#a8622a", "#8a6a3a", "#4a4a5a", "#d8ccb0", ["hair_curly", "shirt", "vest", "sleeves_short", "forearms", "trousers", "shoes"], {"weapon": "candle"}),
		"crisp": _look("#8a5a3a", "#2a2a2e", "#6a1f3a", "#3a1f2a", "#c8a03a", ["hair_bun", "bodice", "sleeves", "skirt", "shoes", "cape", "necklace"], {"cape": "#c8a03a", "neck": "#f2cf3d", "gem": "#d0402a", "build": WOMAN}),
		"thackle": _look("#f0c8a0", "#c8c0b0", "#4a3a5a", "#3a3040", "#b89a5a", ["hair_bald", "moust", "tunic", "vest", "sleeves", "trousers", "shoes"], {"build": {"lean": 6}}),
		"quill": _look("#d8c8b8", "#3a3a40", "#3a3c44", "#2a2c32", "#8a8c94", ["hair_side", "tunic", "sleeves", "trousers", "shoes"]),
		"jory": _look("#d9a679", "#6a5a48", "#c8a84a", "#4a4236", "#7a5a30", ["strawhat", "under", "beard", "shirt", "vest", "sleeves", "trousers", "boots"], {"head": "#c8b070", "weapon": "staff"}),
		"crumb": _look("#5f3d28", "#1a1210", "#f4f4f0", "#2a2a30", "#a83a30", ["cook_hat", "under", "bodice", "apron", "sleeves", "trousers", "shoes"], {"head": "#f4f0e6", "build": WOMAN}),
		"moll": _look("#d9a679", "#8a5a2a", "#6a5a3a", "#4a4030", "#a89058", ["strawhat", "under_long", "jerkin", "sleeves", "trousers", "boots"], {"head": "#5a4a30", "weapon": "net", "build": WOMAN}),
		"loam": _look("#f0c8a0", "#e0e0e8", "#3a5a9a", "#3a5a9a", "#e8d080", ["wizhat", "under", "beard_long", "robe", "sleeves_wide", "skirt", "shoes"], {"head": "#3a5a9a", "weapon": "staff_fire"}),
		"holt": _look("#8a5a3a", "#1a1412", "#5a2a1f", "#3a2a22", "#c9a23a", ["hair_crop", "plate", "sleeves", "gauntlets", "trousers", "boots", "cape"], {"plate": "#7a7a80", "hands": "#5a5a60", "cape": "#7a1f1f", "weapon": "cobalt_battleaxe", "build": WOMAN}),
		"wick": _look("#f0c8a0", "#d8b070", "#e0c878", "#8a7a48", "#8a5a2a", ["hair_bald", "beard", "shirt", "apron", "sleeves_short", "forearms", "trousers", "shoes"], {"build": {"torso": [1.14, 1, 1.24], "chest": [1.08, 1, 1.14]}}),
		"fruit_seller": _look("#c8935f", "#2a1f18", "#7a9a4a", "#5a4a36", "#e0d0a8", ["hair_curly", "goatee", "shirt", "apron", "sleeves_short", "forearms", "trousers", "shoes"]),
		"tg_clerk": _look("#d9a679", "#3a2a1f", "#e8e2d0", "#34343e", "#3f5a4a", ["hair_side", "shirt", "vest", "sleeves", "trousers", "shoes"], {"variants": [
			{"weapon": "bread"}, {"skin": "#8a5a3a", "hair": "#1a1412", "trim": "#6a2f4a", "legs": "#3a3440", "parts": ["hair_bun", "bodice", "vest", "sleeves", "skirt", "shoes"], "build": WOMAN},
			{"skin": "#e8bc94", "hair": "#c8c4bc", "trim": "#3a4a6a", "parts": ["hair_bald", "moust", "shirt", "vest", "sleeves", "trousers", "shoes"], "build": {"lean": 7, "torso": [1.12, 1, 1.18]}},
			{"skin": "#b8805a", "hair": "#a8622a", "trim": "#7a5a2a", "parts": ["hair_curly", "goatee", "shirt", "vest", "sleeves", "trousers", "shoes"]},
			{"skin": "#e0b088", "hair": "#6a3a1f", "trim": "#4a6a6a", "parts": ["hair_tail", "bodice", "vest", "sleeves", "skirt", "shoes"], "build": WOMAN},
			{"skin": "#5f3d28", "hair": "#120e0c", "trim": "#8a3a2a", "parts": ["hair_crop", "beard", "shirt", "vest", "sleeves", "trousers", "shoes"]}]}),
		"wick_thief": _look("#d9a679", "#3a2a1f", "#2a2a33", "#2a2a33", "#4a4a58", ["hood", "jerkin", "sleeves", "trousers", "shoes"], {"head": "#2a2a33", "weapon": "iron_dagger"}),
		"watchman": _look("#d9a679", "#3a2a1f", "#2f4a7a", "#3a3a42", "#e8d080", ["helm_open", "plate", "sleeves", "gauntlets", "trousers", "boots", "cape"], {"plate": "#8a8f96", "head": "#8a8f96", "hands": "#8a8f96", "cape": "#2f4a7a", "weapon": "steel_sword", "shield": "steel_shield"})}
	var coats := ["#8a7a4a", "#4a6a8a", "#5a8a8a", "#8a4a6a", "#4a4a52", "#6a8a4a", "#8a5a2a", "#d8d4c8", "#5a5f6a", "#7a1f3a"]
	var arms := ["bronze_sword", "iron_battleaxe", "harpoon", "steel_sword", "steel_dagger", "cobalt_sword", "cobalt_battleaxe", "verdite_sword", "verdite_greatsword", "sunsteel_battleaxe"]
	for i in FIGHTERS.size():
		var lv: int = FIGHTERS[i][1]
		var id := "pit_%d" % (i + 1)
		npcs[id] = {"name": FIGHTERS[i][0], "examine": "Number %d in the Pit." % (10 - i), "model": "human", "look": id, "level": lv, "hp": lv + 6, "atk": int(lv * 0.85), "def": int(lv * 0.65), "max": 2 + lv / 9, "speed": 4, "acc": lv / 2 - 10, "boss": true, "called": true, "respawn": 6, "aggro": 20, "brain": pack.pit_brain, "always": [], "drops": []}
		var woman := i in [3, 5, 9]
		var parts: Array = ["hair_bun" if i == 9 else ("hair_tail" if woman else ["hair", "hair_bald", "hair_side", "hair_crop"][i % 4]), "jerkin" if i < 5 else "plate", "sleeves" if i > 4 else "forearms", "trousers", "boots"]
		looks[id] = _look(["#e0b088", "#8a5a3a", "#c8935f", "#d9a679"][i % 4], ["#5a3a1f", "#1a1412", "#a8622a"][i % 3] if i != 9 else "#d8d8d8", coats[i], "#3a342c", "#c9a23a", parts, {"weapon": arms[i], "plate": coats[i], "build": WOMAN if woman else ({"torso": [1.2, 1, 1.24], "chest": [1.24, 1, 1.2]} if i == 1 else {})})
	var all := {"NPCS": npcs, "LOOKS": looks,
		"PICKPOCKET": {"tg_clerk": {"level": 20, "xp": 28.0, "loot": [["coins", 14, 26], ["coins", 14, 26], ["coins", 14, 26], ["bread", 1, 1], ["mind_rune", 3, 8], ["candle", 1, 2]]}},
		"OBJECTS": {
			"tide_bell": {"name": "Tide bell", "model": "tide_bell", "opt": ["Ring"], "ex": "It tells you how long you have.", "h": 2.1},
			"candle_gate": {"name": "City gate", "model": "gate_bar", "opt": ["Pay-toll"], "ex": "One candle each. It keeps the big one going.", "size": [4, 1], "h": 1.2, "gate": true, "if": func() -> bool: return not Game.flags.get("candle_gate", false)},
			"manhole_down": {"name": "Manhole", "model": "manhole", "opt": ["Climb-down"], "ex": "Mind the third rung.", "h": 0.4},
			"manhole_shut": {"name": "Rusted manhole", "model": "manhole", "opt": ["Climb-down"], "ex": "It's been bolted from below, by somebody with small hands.", "h": 0.4},
			"ladder_shut": {"name": "Ladder", "model": "ladder", "opt": ["Climb-up"], "ex": "A short cut, for those who are allowed.", "h": 2.4},
			"museum_drawers": {"name": "Tally drawers", "model": "drawers", "opt": ["Search"], "ex": "Hundreds of half sticks, each with a number and a name.", "size": [2, 1], "h": 1.6},
			"odd_board": {"name": "Odd-jobs board", "model": "notice_board", "opt": ["Look-at", "Spend-seals"], "ex": "Everybody in Tallowgate wants something done by somebody else.", "size": [2, 1], "h": 2.0},
			"city_lamp": {"name": "Street lamp", "model": "lamp_unlit", "opt": ["Light"], "ex": "One of twenty-four.", "h": 2.4},
			"row_lamp": {"name": "Lamp", "model": "lamp_unlit", "opt": ["Light"], "ex": "It has a corner to itself.", "h": 2.4},
			"stall_fruit": {"name": "Fruit stall", "model": "stall_fruit", "opt": ["Steal-from"], "ex": "Nobody is watching the turnips.", "size": [2, 1], "h": 2.2},
			"cart_stop": {"name": "Carrier's cart", "model": "cart", "opt": ["Travel"], "ex": "The horse knows the tides. Nobody asks how.", "size": [2, 2], "h": 1.3}},
		"TRAVEL": {"cart": {"verb": "ride the cart", "sfx": "coins", "stops": {
			"hearthmoor": {"name": "Hearthmoor", "at": [66, 104], "price": 25, "needs": {"quests": ["low_road"]}},
			"tallowgate": {"name": "Tallowgate", "at": [72, 165], "price": 25, "needs": {"quests": ["low_road"]}}}}},
		"STALLS": {"stall_fruit": {"level": 12, "xp": 19.0, "loot": [["strawberry", 1, 1], ["cabbage", 1, 1], ["onion", 1, 1]], "respawn": 5}},
		"SPELLS": [{"id": "tallow_tele", "name": "Road to Tallowgate", "level": 34, "runes": {"law_rune": 1, "air_rune": 3, "fire_rune": 1}, "xp": 45.0, "type": "teleport", "to": [84, 183], "col": "#ffc060", "desc": "Takes you to the square in Tallowgate. Finish A Stick with Notches first.", "quest": "notches"}],
		"SITES": {"tg_canal": {"act": "fish", "what": "Net", "at": [109, 232], "r": 4, "low": 1, "high": 45, "cap": 2, "bank": "tallow", "quest": "low_road"}, "tg_oaks": {"act": "chop", "what": "oak", "at": [116, 244], "r": 12, "low": 15, "high": 60, "cap": 3, "bank": "tallow", "quest": "low_road"}, "tg_clay": {"act": "mine", "what": "iron", "at": [46, 187], "r": 6, "low": 15, "high": 70, "cap": 3, "bank": "tallow", "quest": "low_road"},
			"tg_range": {"act": "cook", "what": "range", "at": [61, 218], "r": 5, "low": 1, "high": 99, "cap": 2, "bank": "tallow", "quest": "low_road"},
			"bank_tallow": {"act": "bank", "at": [61, 179], "r": 3}, "tg_square": {"act": "rest", "say": "square", "at": [84, 193], "r": 5, "cap": 6, "w": 4.0}, "tg_market": {"act": "rest", "say": "market", "at": [90, 185], "r": 3, "cap": 4, "w": 3.0}},
		"RESTS": {"tallow": ["tg_square", "tg_market"]},
		"COLLECTION": {"Tallowgate": ["mitts_1", "mitts_2", "mitts_3", "mitts_4", "mitts_5", "pit_wraps", "pit_boots", "pit_cape", "tiny_crown", "wick_hat", "notched_stick", "rat_treaty"]},
		"DIARIES": {"tallowgate": {"name": "Tallowgate", "tiers": {
			"easy": {"tasks": [["tg_e1", "Bring a candle to the gate", {"do": ["open", "candle_gate"]}], ["tg_e2", "Light Chandlers' Row without repeating a street", {"do": ["light", "lamp_row"]}], ["tg_e3", "Win your first bout in the Pit", {"do": ["kill", "pit_1"]}], ["tg_e4", "Swap something at the fruit stall", {"do": ["steal", "stall_fruit"]}], ["tg_e5", "Do three odd jobs", {"do": ["port", "oddjob"], "n": 3}], ["tg_e6", "Make ten batches of candles", {"do": ["craft", "candle"], "n": 10}]], "rewards": {"items": [["advice_1", 2], ["coins", 1000]], "text": ["One more wax seal from every odd job"]}},
			"medium": {"tasks": [["tg_m1", "Light all 24 lamps in one round", {"do": ["light", "lamp_round"]}], ["tg_m2", "Serve 50 dishes at Crumb's", {"do": ["cook", "order"], "n": 50}], ["tg_m3", "Duel His Excellency, for sport", {"do": ["kill", "excellency"]}], ["tg_m4", "Beat Mister Pleasant in the Pit", {"do": ["kill", "pit_5"]}], ["tg_m5", "Defeat ten gutter slimes", {"do": ["kill", "gutter_slime"], "n": 10}], ["tg_m6", "Do ten odd jobs", {"do": ["port", "oddjob"], "n": 10}]], "rewards": {"items": [["advice_2", 1], ["coins", 5000]], "text": ["Double coins for the lamp round"]}},
			"hard": {"tasks": [["tg_h1", "Beat The Accountant in the Pit", {"do": ["kill", "pit_8"]}], ["tg_h2", "Serve 400 dishes at Crumb's", {"do": ["cook", "order"], "n": 400}], ["tg_h3", "Finish ten lamp rounds", {"do": ["light", "lamp_round"], "n": 10}], ["tg_h4", "Defeat 50 candle wraiths", {"do": ["kill", "candle_wraith"], "n": 50}], ["tg_h5", "Do 50 odd jobs", {"do": ["port", "oddjob"], "n": 50}]], "rewards": {"items": [["advice_2", 3], ["coins", 20000]], "text": ["Double marks in the Pit"]}}}}},
		"SLAYER_TASKS": [["gutter_slime", 1, 24, "low_road"], ["tallow_golem", 1, 46, "low_road"], ["candle_wraith", 1, 50, "low_road"]],
		"SHOPS": {
			"jory": {"name": "Jory's Cart", "stock": [["candle", 100], ["thread", 200], ["tallow", 30], ["tinderbox", 10]]},
			"crumb": {"name": "Crumb's Pantry", "stock": [["flour", 50], ["egg", 50], ["bucket_milk", 50], ["onion", 50], ["potato", 50], ["raw_trout", 20], ["pot", 20]]},
			"loam": {"name": "Loam's Enchantments", "stock": [["staff_air", 1], ["staff_water", 1], ["staff_earth", 1], ["staff_fire", 1], ["nature_rune", 100], ["law_rune", 100], ["chaos_rune", 250], ["gold_ring", 5]]},
			"wick": {"name": "Wick and Daughters", "stock": [["candle", 200], ["tallow", 50], ["thread", 500]]},
			"fruit": {"name": "Greengrocer", "stock": [["strawberry", 30], ["cabbage", 30], ["onion", 30], ["potato", 30], ["honey", 10], ["strawberry_seed", 20]]}},
		"QUESTS": {
			"low_road": {"giver": "guide", "name": "The Low Road", "points": 1, "region": "The Low Road", "level": "Easy", "length": "Medium", "start": "Talk to Warden Tobin in Hearthmoor square. You need 2 favours.", "needs": {"points": 2}, "icon": "leather_boots",
				"stages": {1: "A causeway runs south from Pincer Beach to the mainland, and it floods. The warden at the far end has stopped writing. Old Pike at the docks knows the tides. I should ask him.", 2: "First bell, wet boots. Second bell, dry road. Third bell, run. The road starts at the beach in the south-west. There's a bell to ring at each end and one on the rock half way. I need to find Warden Hale.", 3: "Hale gave me his word for the north gate of Tallowgate. Every visitor must bring one candle. Lumps of fat from cows melt into tallow on a fire, and tallow and thread make candles. There's also a boy who sells them."},
				"rewards": {"xp": {"agility": 500, "crafting": 300}, "text": ["The tide no longer catches you", "The carrier's cart"]}},
			"night": {"giver": "jory", "name": "The Night Shift", "points": 1, "region": "Tallowgate", "level": "Easy", "length": "Short", "start": "Talk to Lamplighter Jory, north of the square in Tallowgate.", "needs": {"quests": ["low_road"], "skills": {"firemaking": 15}}, "icon": "candle",
				"stages": {1: "Jory lights the lamps every night on two bad knees. Tonight I do. He wants six candles first.", 2: "I must light the six lamps of Chandlers' Row, in the south of the city. There are eight streets between them and a lamplighter walks each one once, and never twice. The lamps: Dip, Wick and Snuff along the top, Drip, Crossing and Soap along the bottom. Streets: Dip-Wick, Wick-Snuff, Drip-Crossing, Crossing-Soap, Dip-Drip, Wick-Crossing, Snuff-Soap, and the covered passage from Dip to Crossing.", 3: "Every lamp went out behind me. Somebody in soft shoes is standing by the Crossing lamp.", 4: "It was only the Evening Staff, practising in the dark. I should tell Jory something."},
				"rewards": {"xp": {"firemaking": 1400, "crafting": 500}, "text": ["Lamplighting: the round of 24 lamps, for Kindling XP"]}},
			"rats": {"giver": "moll", "name": "The Rat Ambassador", "points": 2, "region": "Tallowgate", "level": "Medium", "length": "Medium", "start": "Talk to Ratcatcher Moll by the manhole in Tallowgate.", "needs": {"quests": ["low_road"], "combat": 25}, "icon": "tiny_crown",
				"stages": {1: "The rats have sent the city a letter, with a letterhead. I should take it to Provost Crisp in the Moot.", 2: "The Provost will sign a treaty if: they don't get all the cheese; the cats stay in the city; nobody with a tail has a vote; and they get cheese or a chair on the council, not both. His Excellency holds court in the middle of the Underwick. The manhole is east of the square.", 3: "It's settled. I should tell Provost Crisp."},
				"rewards": {"xp": {"attack": 1500, "thieving": 1500}, "text": ["Two short cuts through the Underwick", "His Excellency will duel you, for sport"]}},
			"crumb": {"giver": "crumb", "name": "An Evening at Crumb's", "points": 2, "region": "Tallowgate", "level": "Medium", "length": "Medium", "start": "Talk to Perpetua Crumb at her restaurant in the west of Tallowgate.", "needs": {"quests": ["low_road"], "skills": {"cooking": 35}}, "icon": "cake",
				"stages": {1: "The critic is coming tonight and the staff left at lunch. Crumb needs a cooked trout, an onion and three strawberries for the signature dish.", 2: "I must work the evening: eight orders, and no more than two mistakes. Nobody here says what they want.", 3: "Only the critic is left. I should speak to Crumb."},
				"rewards": {"xp": {"cooking": 4000}, "text": ["Shifts at Crumb's, for Cookery XP", "Oven mitts, one pair at a time"]}},
			"notches": {"giver": "thackle", "name": "A Stick with Notches", "points": 2, "region": "Tallowgate", "level": "Medium", "length": "Short", "start": "Talk to Ambrose Thackle in the museum in Tallowgate.", "needs": {"quests": ["ledger", "low_road"]}, "icon": "notched_stick",
				"stages": {1: "Somebody left half a tally stick on the museum step. The width of each notch is a number. I should read it.", 2: "Three notches as wide as a palm (100 each), two as wide as a thumb (20), one finger (5) and four barleycorns (1). The drawers at the back of the museum are in order of number.", 3: "The drawer holds the other half. The name on it is Osmund. A Mr. Quill is waiting in the museum, and he's very sorry to bother me.", 4: "That's done, one way or another. Provost Crisp likes people who can read small print. She's in the Moot."},
				"rewards": {"xp": {"crafting": 1500, "magic": 1500}, "text": ["Road to Tallowgate", "The odd-jobs board"]}}}}
	preload("heist.gd").tables(all)
	return all
