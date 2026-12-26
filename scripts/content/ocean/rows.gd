extends RefCounted
## Everything in the Far Water that is a row in a table.

## Shoals: name, Sailing, Fishing, where the first one rises (x, z), how far it wanders from there, fish [id, chance], XP for a haul (fishing, sailing).
const SHOALS := {
	"silver": {"name": "Silver shoal", "sailing": 20, "fishing": 35, "home": [150, 88], "roam": 14, "fish": [["raw_herring", 0.45], ["raw_salmon", 0.35], ["raw_tuna", 0.2]], "xp": [48.0, 12.0], "hard": 1.0},
	"blue": {"name": "Bluefin shoal", "sailing": 40, "fishing": 58, "home": [282, 120], "roam": 14, "fish": [["raw_tuna", 0.25], ["raw_bluefin", 0.75]], "xp": [92.0, 26.0], "hard": 1.5},
	"sun": {"name": "Sunfish shoal", "sailing": 65, "fishing": 78, "home": [120, 408], "roam": 22, "fish": [["raw_bluefin", 0.3], ["raw_sunfish", 0.6], ["raw_shark", 0.1]], "xp": [150.0, 48.0], "hard": 2.1}}

## Crew: who they are, what it costs to take them on, the Sailing level they want to see, and what they do.
const CREW := {
	"posy": {"name": "Maisie Gannet", "level": 20, "coins": 1500, "job": "Trawler", "does": "One haul in three brings up an extra fish."},
	"tarry": {"name": "Jem Tarry", "level": 30, "coins": 3000, "job": "Bosun", "does": "Trims the sails for you when a gust comes. You get half the experience."},
	"wren": {"name": "Kit Coombe", "level": 40, "coins": 6000, "job": "Lookout", "does": "Spots flotsam twice as often, and finds a second bundle one time in five."},
	"dunmore": {"name": "Big Dunmore", "level": 55, "coins": 12000, "job": "Gunner", "does": "Loads the deck gun faster, and aims it better."}}

const ROPES := [["rope_a", 122, 106, "The end of the rope has been untied. Not cut, not chewed. Untied, and then coiled."], ["rope_b", 126, 58, "Another rope, another neat coil. This one has been finished off with a bow."], ["rope_c", 170, 94, "Untied again. There's a round mark on the buoy, like the kiss of a very large sink plunger."]]
const POOL := Vector2i(210, 405)

static func tables() -> Dictionary:
	var npcs := {
		"marrable": {"name": "Captain Marrable", "examine": "Forty years at sea and one good story, which nobody believes.", "model": "human", "look": "marrable", "options": ["Talk-to"]},
		"nine_arm": {"name": "Tentacle", "examine": "It's waving. It doesn't want you to wave back.", "model": "tentacle", "size": 1, "called": true, "level": 58, "hp": 40, "atk": 50, "def": 30, "max": 14, "speed": 5, "style": "melee", "respawn": 6, "float": false},
		"ninefingers": {"name": "Old Ninefingers", "examine": "You had been wondering what was on the other end.", "model": "ninefingers", "size": 3, "called": true, "level": 118, "hp": 260, "atk": 80, "def": 60, "max": 18, "speed": 5, "style": "melee", "boss": true, "respawn": 6, "float": false,
			"drops": [["coins", 900, 2600, 1.0], ["cannonball", 20, 60, 0.6], ["raw_sunfish", 3, 8, 0.5], ["raw_shark", 3, 8, 0.4], ["uncut_diamond", 1, 1, 0.12], ["verdite_bar", 1, 3, 0.25], ["death_rune", 20, 60, 0.3], ["elder_plank", 2, 5, 0.2], ["anchor_maul", 1, 1, 0.0125]]}}
	var spots := {"posy": "gull", "tarry": "saltwhistle", "wren": "coconut", "dunmore": "frost"}
	for c: String in CREW: npcs["crew_" + c] = {"name": CREW[c].name, "examine": "%s, and between ships." % CREW[c].job, "model": "human", "look": "crew_" + c, "options": ["Talk-to"], "if": func() -> bool: return not c in Game.flags.get("crew", [])}
	var objects := {
		"flotsam": {"name": "Flotsam", "model": "flotsam", "opt": ["Haul-in"], "ex": "Finders keepers. That's the actual law.", "h": 0.8, "free": true, "sea": true},
		"loose_rope": {"name": "Loose mooring", "model": "loose_rope", "opt": ["Haul-up"], "ex": "There should be an anchor on the other end of that.", "h": 1.0, "free": true, "sea": true},
		"whirlpool": {"name": "Whirlpool", "model": "whirlpool", "opt": ["Lower-anchor", "Look-at"], "ex": "The water is going somewhere. It would like company.", "h": 0.6, "free": true, "sea": true},
		"wreck_dhow": {"name": "Sunken dhow", "model": "wreck_dhow", "opt": ["Salvage"], "ex": "She was fast. The rock wasn't in a hurry.", "h": 2.0, "sea": true, "stump": "wreck_gone"},
		"wreck_galleon": {"name": "Treasure galleon", "model": "wreck_galleon", "opt": ["Salvage"], "ex": "Overloaded, by the look of it. Still is.", "h": 2.4, "sea": true, "stump": "wreck_gone"}}
	for s: String in SHOALS: objects["shoal_" + s] = {"name": SHOALS[s].name, "model": "shoal", "opt": ["Trawl", "Look-at"], "ex": "They're all going the same way. None of them knows why.", "h": 0.8, "free": true, "sea": true, "flicker": false}
	return {"NPCS": npcs, "OBJECTS": objects,
		"LOOKS": {
			"marrable": {"skin": "#c8935f", "hair": "#e8e4dc", "shirt": "#24405a", "legs": "#3a3a42", "trim": "#c9a23a", "feet": "#2a231c", "head": "#24405a", "show": [], "parts": ["hair_bald", "beard_long", "jerkin", "sleeves", "trousers", "shoes"], "build": {"lean": 6}},
			"crew_posy": {"skin": "#8a5a3a", "hair": "#2a1f18", "shirt": "#c8882a", "legs": "#4a4438", "trim": "#e8e0c8", "feet": "#2a231c", "show": [], "parts": ["hair_tail", "jerkin", "sleeves", "trousers", "shoes"], "build": {"chest": [0.9, 1, 0.94]}},
			"crew_tarry": {"skin": "#d8a87a", "hair": "#8a8a8a", "shirt": "#5a2f2a", "legs": "#2f3a4a", "trim": "#c8b484", "feet": "#2a231c", "show": [], "parts": ["hair_side", "moustache", "jerkin", "sleeves", "trousers", "shoes"], "build": {"torso": [1.12, 1, 1.14]}},
			"crew_wren": {"skin": "#5f3d28", "hair": "#15110f", "shirt": "#2f7a5a", "legs": "#5a4a36", "trim": "#e8d8a0", "feet": "#2a231c", "show": [], "parts": ["hair_side", "jerkin", "sleeves", "trousers", "shoes"], "build": {"chest": [0.86, 1, 0.9], "head": [0.95, 0.97, 0.95]}},
			"crew_dunmore": {"skin": "#e0b08a", "hair": "#a8481f", "shirt": "#6a6a72", "legs": "#2a2a30", "trim": "#a8481f", "feet": "#2a231c", "show": [], "parts": ["hair_bald", "beard_long", "jerkin", "sleeves", "trousers", "shoes"], "build": {"chest": [1.25, 1.05, 1.2], "torso": [1.2, 1.05, 1.2]}}},
		"SEA": {
			"ZONES": [["The Long Water", 25, [256, 0, 256, 160], [284, 90], "#ffd890"], ["The Green Channel", 40, [256, 160, 256, 134], [318, 214], "#9ae88a"], ["The Howling Strait", 50, [256, 294, 256, 72], [440, 330], "#d8e8ff"], ["The Southern Deep", 55, [0, 366, 512, 82], [160, 420], "#c8a0e8"]],
			"PORTS": {"tamarisk": {"name": "Tamarisk", "level": 25, "berth": [309, 80], "land": [311, 75], "moor": [312, 75], "board": [314, 74]}, "verge": {"name": "Damp Landing", "level": 40, "berth": [369, 239], "land": [374, 237], "moor": [375, 238], "board": [377, 236]}},
			"WANTS": {"tamarisk": [["bucket_water", 5], ["oak_plank", 6], ["raw_salmon", 6], ["rope", 4]], "verge": [["bread", 8], ["cloth", 3], ["steel_bar", 5], ["tuna", 6]]},
			"CHARTS": [["long_swell", 276, 24, "The waves here have come a very long way, and look tired."], ["flying_fish", 286, 64, "Flying fish. One of them lands on deck, apologises, and leaves."], ["sand_wind", 290, 108, "Warm wind, and grit in your teeth. There's a desert over there somewhere."], ["sleeping_whale", 274, 144, "A whale is asleep, standing up. You go round."], ["far_corner", 500, 8, "The corner of the chart. Somebody has written: AND THEN WHAT?"],
				["green_smell", 276, 168, "You smell the jungle a full day before you see it."], ["parrot_raft", 270, 216, "A log, with eleven parrots on it. They seem to have a captain."], ["amber_line", 366, 178, "The sea is green on one side of the boat and brown on the other."], ["river_mouth", 506, 200, "Fresh water, a mile out. A river hasn't noticed it's finished."],
				["howl", 366, 330, "The wind comes through the strait and says one long word."], ["ice_rafts", 366, 300, "Plates of ice go by, one behind another, like a very slow dinner."],
				["no_bottom", 60, 396, "You let out all the line you have. You're still letting it out."], ["lights_below", 150, 436, "Lights, far down. They go out one at a time, as if somebody is going to bed."], ["still_water", 270, 384, "No wind, no waves, no birds. You can hear your own hat."], ["old_song", 330, 436, "Something hums, too low to hear. The cups on the shelf hear it."], ["last_buoy", 440, 442, "One buoy, freshly painted. Nobody will say who paints it."]],
			"WRECKS": {"dhow": {"level": 45, "xp": 78.0, "hard": 2.0, "spots": [[272, 60], [294, 134], [268, 104]]}, "galleon": {"level": 85, "xp": 260.0, "hard": 4.2, "spots": [[96, 432], [250, 432], [330, 398]]}},
			"SALVAGE": {
				"dhow": [["coins", 120, 420, 30], ["silk", 1, 3, 18], ["maple_plank", 1, 2, 14], ["gold_bar", 1, 2, 12], ["raw_tuna", 2, 4, 10], ["uncut_emerald", 1, 1, 7], ["law_rune", 2, 6, 9]],
				"galleon": [["coins", 1200, 4200, 34], ["elder_plank", 1, 3, 12], ["verdite_bar", 1, 2, 14], ["gold_bar", 2, 6, 12], ["uncut_diamond", 1, 1, 9], ["cannonball", 15, 40, 12], ["sunsteel_bar", 1, 1, 4], ["mariner_hat", 1, 1, 2], ["mariner_coat", 1, 1, 1]]},
			"RACES": {"long": {"name": "The Long Way Round", "level": 60, "start": [278, 40], "buoys": [[290, 52], [272, 72], [292, 92], [270, 112], [290, 132], [276, 124], [284, 82], [280, 48]], "times": [40, 52, 74], "xp": [1500.0, 1150.0, 800.0], "coins": [3000, 1800, 1000]},
				"deep": {"name": "The Deep End", "level": 75, "start": [80, 412], "buoys": [[96, 420], [120, 426], [150, 414], [174, 428], [196, 432], [168, 440], [130, 440], [98, 410]], "times": [44, 58, 82], "xp": [2600.0, 2000.0, 1400.0], "coins": [5500, 3500, 2000]}}},
		"QUESTS": {"anchors": {"giver": "marrable", "name": "Something Underneath", "points": 3, "region": "The Far Water", "level": "Hard", "length": "Medium", "start": "Talk to Captain Marrable at the end of Saltwhistle Docks. He's the one looking at the water as if it owes him money.", "needs": {"skills": {"sailing": 55, "smithing": 45, "ranged": 40}, "combat": 55}, "bring": ["cannonball"], "icon": "great_anchor",
			"stages": {1: "Nine ships have come home without their anchors. The ships are fine. The crews are fine. Something only wants the anchors. I should look at three of the loose moorings: one west of Gull Rock, one far to the north of it, and one by the entrance to the Palm Strait.", 2: "Every rope had been untied, by something with a lot of patience and no thumbs. I should tell Captain Marrable.",
				3: "I need bait: a great anchor, made from eight steel bars at an anvil. I also need a deck gun, from six steel bars and two oak planks at an anvil, fitted to my boat. And about eighty cannonballs, in case it doesn't want to talk.", 4: "Captain Marrable has marked the whirlpool on my chart, in the middle of the Southern Deep. I should sail there and lower the anchor.", 5: "She wasn't collecting them. She was using them: nine anchors to hold a nest still, in a current that never stops. I should tell the captain."},
			"rewards": {"xp": {"sailing": 14000, "ranged": 5000, "smithing": 4000}, "text": ["Old Ninefingers will fight you again, for the exercise", "A one in eighty chance of the anchor she throws"]}}},
		"DIARIES": {"far": {"name": "The Far Water", "giver": "marrable", "tiers": {
			"easy": {"tasks": [["far_e1", "Haul in a piece of flotsam", {"do": ["flotsam", ""]}], ["far_e2", "Trawl a silver shoal", {"do": ["trawl", "silver"]}], ["far_e3", "Take on a member of crew", {"do": ["crew", ""]}], ["far_e4", "Chart 10 places", {"do": ["chart", ""], "n": 10}]], "rewards": {"items": [["advice_1", 2], ["coins", 2000]], "text": ["Shoals stay for longer before they move"]}},
			"medium": {"tasks": [["far_m1", "Trawl 100 hauls of bluefin", {"do": ["trawl", "blue"], "n": 100}], ["far_m2", "Haul something up from a sunken dhow", {"do": ["salvage", "dhow"]}], ["far_m3", "Finish Something Underneath", {"do": ["quest", "anchors"]}], ["far_m4", "Win a medal in The Long Way Round", {"do": ["race", "long"]}]], "rewards": {"items": [["advice_2", 1], ["coins", 10000]], "text": ["Your crew works for half the hiring fee"]}},
			"hard": {"tasks": [["far_h1", "Beat Old Ninefingers ten times", {"do": ["kill", "ninefingers"], "n": 10}], ["far_h2", "Trawl 200 hauls of sunfish", {"do": ["trawl", "sun"], "n": 200}], ["far_h3", "Haul something up from a treasure galleon 25 times", {"do": ["salvage", "galleon"], "n": 25}], ["far_h4", "Win a medal in The Deep End", {"do": ["race", "deep"]}]], "rewards": {"items": [["advice_2", 4], ["coins", 60000]], "text": ["Cannonballs come eight at a time from a bar"]}}}}},
		"COLLECTION": {"The Far Water": ["raw_bluefin", "raw_sunfish", "dhow_salvage", "galleon_salvage", "mariner_hat", "mariner_coat", "anchor_maul"]}}
