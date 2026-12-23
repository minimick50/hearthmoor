extends RefCounted
## The eighteen Unders, one for every five combat levels from 15 to 100. Each row is a whole dungeon.
## at: where the way in is. mouth: its model. plan: which of PLANS it uses, and how it is turned. trick: the puzzle in front of the boss.

const T := MapData.T
const W := 44
const H := 34

const ALL: Array[Dictionary] = [
	{"lv": 15, "name": "The Wax Cellar", "where": "Hearthmoor, in the corner by the town oven", "at": [71, 54], "just": true, "left": true, "mouth": ["dm_wax", "Cellar hatch"], "plan": [0, false, false], "round": false, "floor": T.COBBLE, "hall": T.STONE, "wall": "cavewall", "climate": "cave", "track": "under",
		"props": ["candle_ring", "barrel", "crate"], "small": ["candle_stand", "pebbles"], "trick": "candles", "skill": "firemaking", "item": "dl_snuffer", "boss": "dl_b15",
		"hint": "The candle under the town chandler's has been burning for two hundred years. Nobody has told it to stop. Each candle there has opinions about its neighbours."},
	{"lv": 20, "name": "The Snib Drains", "where": "Snib Camp", "at": [30, 29], "left": true, "mouth": ["dm_drains", "Snib manhole"], "plan": [1, false, false], "round": false, "floor": T.MUD, "hall": T.STONE, "wall": "cavewall", "climate": "rootdark", "track": "under",
		"props": ["barrel_group", "pipe_riser", "junk_heap"], "small": ["mushrooms", "bone_bits"], "trick": "barrels", "skill": "strength", "item": "dl_manhole", "boss": "dl_b20",
		"hint": "Snibs have discovered plumbing. The door is held by two plates, and there are two barrels. A snib worked that out, so you can."},
	{"lv": 25, "name": "The Honey Vaults", "where": "Greyoak Forest", "at": [35, 70], "mouth": ["dl_burrow", "Humming burrow"], "plan": [2, false, false], "round": true, "floor": T.DIRT, "hall": T.CLAY, "wall": "cavewall", "climate": "dl_honey", "track": "under",
		"props": ["beehive", "big_root", "stump_big"], "small": ["mushrooms", "hung_roots"], "trick": "dance", "skill": "farming", "item": "dl_signet", "boss": "dl_b25",
		"hint": "The bees dance the way across. Watch it, remember it, and put your feet where they put theirs. They sting for spelling mistakes."},
	{"lv": 30, "name": "The Brothers' Barrow", "where": "The Ogre Hills", "at": [112, 52], "mouth": ["dm_barrow", "Barrow door"], "plan": [3, false, false], "round": false, "floor": T.STONE, "hall": T.CAVE, "wall": "cavewall", "climate": "cave", "track": "under",
		"props": ["coffin", "tombstone", "pillar"], "small": ["bone_bits", "small_headstone"], "trick": "graves", "skill": "prayer", "item": "dl_brothers_cloak", "boss": "dl_b30",
		"hint": "Three brothers who never agreed about anything. Give each the thing that he was buried without. Then you will have to fight them all at once."},
	{"lv": 35, "name": "The Counterfeit Mint", "where": "Tallowgate", "at": [92, 200], "mouth": ["dm_mint", "Coal hatch"], "plan": [4, false, false], "round": false, "floor": T.SLATE, "hall": T.COBBLE, "wall": "cavewall", "climate": "vaultdark", "track": "under",
		"props": ["furnace", "strongbox", "crate_stack"], "small": ["ledger_stack", "candle_stand"], "trick": "coins", "skill": "thieving", "item": "dl_penny", "boss": "dl_b35",
		"hint": "One coin in eight is light, and you only get two goes on the scales. The man who makes them also makes copies of himself."},
	{"lv": 40, "name": "The Drowned Choir", "where": "The Sallowfen", "at": [54, 320], "mouth": ["dm_choir", "Sunken vestry"], "plan": [0, true, false], "round": true, "floor": T.SLATE, "hall": T.BOG, "wall": "cavewall", "climate": "dl_choir", "track": "under",
		"props": ["bench", "candle_ring", "ruin_column"], "small": ["reeds", "candle_stand"], "trick": "bells", "skill": "crafting", "item": "dl_choir_hood", "boss": "dl_b40",
		"hint": "They kept singing when the water came in. Listen to the hymn, then ring it back. When she calls a colour, go and stand in it."},
	{"lv": 45, "name": "The Runaway", "where": "Ironback Mine", "at": [109, 30], "mouth": ["dl_heading", "Closed heading"], "plan": [1, true, false], "round": false, "floor": T.GRAVEL, "hall": T.ROCKY, "wall": "cavewall", "climate": "minedark", "track": "under",
		"props": ["pit_prop", "ore_heap", "ore_cart"], "small": ["pebbles", "canary_post"], "trick": "points", "skill": "mining", "item": "dl_gauntlets", "boss": "dl_b45",
		"hint": "There is a cart down there that has been going round since the mine shut. Throw the points when it reaches them. The Foreman's armour has never met that cart."},
	{"lv": 50, "name": "The Sunken Baths", "where": "The Geyser Field, Kettle Hills", "at": [232, 214], "mouth": ["dm_baths", "Bathhouse steps"], "plan": [2, true, false], "round": false, "floor": T.TILES, "hall": T.MARBLE, "wall": "cavewall", "climate": "works", "track": "under",
		"props": ["bathtub", "boiler", "copper_pipe"], "small": ["towels", "basket"], "trick": "jugs", "skill": "cooking", "item": "dl_back_brush", "boss": "dl_b50",
		"hint": "The boiler wants exactly four pints. You have a jug for five and a jug for three. The attendant will tell you which half of the bath is hot. Believe him."},
	{"lv": 55, "name": "The Lens House", "where": "The Glassmoor", "at": [180, 320], "mouth": ["dm_lens", "Glass hatch"], "plan": [3, true, false], "round": true, "floor": T.MARBLE, "hall": T.DESERT, "wall": "cavewall", "climate": "glass_dark", "track": "under_deep",
		"props": ["glass_mirror", "glass_shards_big", "glass_podium"], "small": ["glass_shards", "glass_lantern"], "trick": "mirrors", "skill": "magic", "item": "dl_prism", "boss": "dl_b55",
		"hint": "Turn the mirrors until the light gets to the far end. Then you will meet something that does the same thing, faster, and at you."},
	{"lv": 60, "name": "The Under-Secretary's Tomb", "where": "The Long Halt, the Long Dry", "at": [424, 107], "mouth": ["dl_sandmouth", "Office door"], "plan": [4, true, false], "round": false, "floor": T.DESERT, "hall": T.SAND, "wall": "cavewall", "climate": "waiting", "track": "under_deep",
		"props": ["sands_sarcophagus", "sands_jar", "sands_ledgers"], "small": ["sands_bones", "sands_pebbles"], "trick": "weights", "skill": "runecraft", "item": "dl_refusal", "boss": "dl_b60",
		"hint": "His heart is on the scales. Balance it with the four stones. You may put them on either side, which he would like you to know is irregular."},
	{"lv": 65, "name": "The Sleeping Garden", "where": "The Verge", "at": [440, 260], "mouth": ["dm_garden", "Root arch"], "plan": [0, false, true], "round": true, "floor": T.MOSS, "hall": T.JUNGLE, "wall": "cavewall", "climate": "undergrowth", "track": "under_deep",
		"props": ["j_heartvine", "j_pitchers", "j_fan"], "small": ["j_flower_red", "j_lily", "fern"], "trick": "sleepers", "skill": "agility", "item": "dl_stamen", "boss": "dl_b65",
		"hint": "The flowers sleep, and then they look. Walk when they sleep. Stand very still when they look. Afterwards, tread on anything she plants."},
	{"lv": 70, "name": "The Still Glacier", "where": "Frostholm, by boat", "at": [228, 40], "mouth": ["dm_glacier", "Blue crack"], "plan": [1, false, true], "round": true, "floor": T.SNOW, "hall": T.ICE, "wall": "icewall", "climate": "icecave", "track": "under_deep",
		"props": ["ice_pillar", "snow_drift", "ice_shard"], "small": ["snow_drift", "bone_bits"], "trick": "ice", "skill": "agility", "item": "dl_woollies", "boss": "dl_b70",
		"hint": "The floor is so smooth that you do not stop until something stops you. When Auntie breathes in, put a pillar between you and her."},
	{"lv": 75, "name": "The Cinder Kilns", "where": "Cinder Isle, by boat", "at": [170, 34], "mouth": ["dm_kilns", "Kiln stairs"], "plan": [2, false, true], "round": true, "floor": T.SCORCHED, "hall": T.ASH, "wall": "cavewall", "climate": "lava", "track": "under_deep",
		"props": ["kiln_lit", "slag_heap", "basalt"], "small": ["bone_bits", "pebbles"], "trick": "gauntlet", "skill": "smithing", "item": "dl_slag_boots", "boss": "dl_b75",
		"hint": "The floor heats up in stripes. Go through as they fade. What lives at the far end sends out rings, and a ring is mostly gap."},
	{"lv": 80, "name": "The Long Case", "where": "Eaveswick, the Roof", "at": [417, 379], "just": true, "mouth": ["dm_clock", "Clock door"], "plan": [3, false, true], "round": true, "floor": T.DARKWOOD, "hall": T.WOOD, "wall": "cavewall", "climate": "attic", "track": "under_deep",
		"props": ["big_gears", "bookshelf", "hall_post"], "small": ["cobweb", "pebbles"], "trick": "clock", "skill": "construction", "item": "dl_pendulum", "boss": "dl_b80",
		"hint": "You will be inside a clock that stopped. Somebody wrote down when. When he calls the hour, stand on it. Twelve is the one with the candle."},
	{"lv": 85, "name": "The Fallen Star", "where": "Starfall, the Glassmoor", "at": [221, 279], "mouth": ["dm_star", "Burnt hole"], "plan": [4, false, true], "round": true, "floor": T.SLATE, "hall": T.SCORCHED, "wall": "cavewall", "climate": "glass_tower", "track": "under_deep",
		"props": ["glass_shards_big", "star_stone", "rock_starstone"], "small": ["glass_shards", "pebbles"], "trick": "stars", "skill": "crafting", "item": "dl_sky", "boss": "dl_b85",
		"hint": "Light every tile and never step on one twice. The star at the bottom misses company, and will fetch you. Leave quickly when it does."},
	{"lv": 90, "name": "The Patient Margaret", "where": "Far Key, by boat", "at": [243, 108], "mouth": ["dm_hull", "Hole in a hull"], "plan": [0, true, true], "round": false, "floor": T.DARKWOOD, "hall": T.WOOD, "wall": "cavewall", "climate": "tide", "track": "under_deep",
		"props": ["barrel_group", "crate_stack", "ship_wheel"], "small": ["shells", "driftwood", "rum_pile"], "trick": "breath", "skill": "sailing", "item": "dl_purser_coat", "boss": "dl_b90",
		"hint": "Her hold is still full of water. There is air in it, but not all in one place. And she still rolls, so keep away from whichever side is down."},
	{"lv": 95, "name": "The Lower Court", "where": "Lot Row, the Forfeit", "at": [318, 308], "mouth": ["dm_court", "Court steps"], "plan": [1, true, true], "round": false, "floor": T.CARPET, "hall": T.MARBLE, "wall": "cavewall", "climate": "hall", "track": "under_deep",
		"props": ["file_shelf", "clerk_desk", "hall_post"], "small": ["ledger_stack", "candle_stand"], "trick": "witness", "skill": "slayer", "item": "dl_gavel", "boss": "dl_b95",
		"hint": "Three witnesses. One of them did it, and only one of them is telling the truth. When the Magistrate gives an order, do as you are told."},
	{"lv": 100, "name": "The Under-Hearth", "where": "Hearthmoor, behind the houses south of the square", "at": [57, 79], "just": true, "mouth": ["dm_hearth", "The door with eighteen lamps"], "plan": [4, true, true], "round": true, "floor": T.MARBLE, "hall": T.SLATE, "wall": "cavewall", "climate": "dl_hearth", "track": "under_deep",
		"props": ["ember_hearth", "pillar", "brazier"], "small": ["candle_stand", "candle_ring"], "trick": "lamps", "skill": "firemaking", "item": "dl_hearth_cape", "boss": "dl_b100",
		"hint": "It has been under the town the whole time. The door wants twelve of the other seventeen lamps lit. What is behind it has been to all of them."}]

## Rooms: in, one or two halls, the puzzle, the boss. ways: [points, width]. gate: the tile that is shut, and which way it faces. from: the side that you come into the puzzle by.
const PLANS: Array[Dictionary] = [
	{"in": [2, 23, 9, 8], "halls": [[2, 8, 11, 10]], "trick": [17, 4, 12, 10], "boss": [26, 18, 16, 13], "ways": [[[[6, 24], [6, 16]], 3], [[[11, 9], [18, 9]], 3], [[[27, 13], [27, 20]], 1]], "gate": [27, 15, 0], "from": 1},
	{"in": [2, 12, 8, 8], "halls": [[13, 3, 10, 9], [12, 21, 11, 10]], "trick": [27, 3, 12, 10], "boss": [26, 18, 16, 13], "ways": [[[[8, 14], [15, 8]], 3], [[[8, 18], [14, 24]], 3], [[[21, 7], [28, 7]], 3], [[[37, 12], [37, 20]], 1]], "gate": [37, 15, 0], "from": 1},
	{"in": [2, 12, 8, 8], "halls": [[14, 9, 13, 12]], "trick": [31, 2, 12, 10], "boss": [28, 17, 15, 15], "ways": [[[[8, 16], [15, 16]], 3], [[[25, 11], [32, 6]], 3], [[[41, 11], [41, 14], [38, 14], [38, 19]], 1]], "gate": [40, 14, 1], "from": 1},
	{"in": [18, 1, 8, 7], "halls": [[3, 8, 13, 9], [28, 8, 13, 10]], "trick": [2, 21, 12, 10], "boss": [20, 20, 18, 13], "ways": [[[[20, 5], [12, 11]], 3], [[[24, 5], [31, 11]], 3], [[[4, 15], [4, 22]], 2], [[[13, 26], [22, 26]], 1]], "gate": [16, 26, 1], "from": 1},
	{"in": [2, 2, 8, 8], "halls": [[14, 2, 14, 8], [33, 3, 9, 12]], "trick": [29, 21, 12, 10], "boss": [4, 15, 18, 15], "ways": [[[[8, 6], [15, 6]], 3], [[[26, 6], [34, 8]], 3], [[[39, 13], [39, 22]], 2], [[[29, 26], [18, 26]], 1]], "gate": [26, 26, 1], "from": -1}]

## [name, examine, model, how strong compared with the dungeon, more]. Two kinds live in each.
const MOBS := {
	15: [["Tallow rat", "It has been eating the candles, and now it burns quite well.", "rat", 0.55, {"tint": {"vc": "#e8d8a0"}, "scale": 1.3}], ["Wick lurker", "It hangs about waiting to be lit.", "human", 0.8, {"look": "dl_wick"}]],
	20: [["Drain snib", "He calls it the blue lagoon. It is not blue.", "human", 0.6, {"look": "dl_drain"}], ["Pipe slime", "It fits.", "hopper", 0.8, {"tint": {"body": "#5a8a5a"}, "scale": 1.4}]],
	25: [["Wax worker", "Busy. Busy. Busy.", "beetle", 0.6, {"tint": {"body": "#d8a030", "wing": "#f0dca0"}, "scale": 1.0}], ["Honey guard", "It would die for the hive, and would rather that you did.", "beetle", 0.85, {"tint": {"body": "#6a3a14", "wing": "#e8b030"}, "scale": 1.3}]],
	30: [["Barrow bones", "He was a cousin. Nobody remembers whose.", "human", 0.65, {"look": "dl_bones"}], ["Grave moth", "It has eaten three shrouds and a flag.", "bat", 0.8, {"tint": {"body": "#8a8478", "wing": "#b8b0a0", "glow": "#e8e0c0"}, "scale": 1.3}]],
	35: [["Coiner", "Every one of his pockets clinks.", "human", 0.65, {"look": "dl_coiner"}], ["Brass automaton", "Not real gold. It is sensitive about that.", "automaton", 0.85, {"tint": {"vc": "#e0b860"}, "scale": 0.9}]],
	40: [["Drowned chorister", "A tenor. You can tell by the look.", "human", 0.65, {"look": "dl_chorister"}], ["Hymn leech", "It hums.", "newt", 0.8, {"tint": {"body": "#28302e", "wing": "#4a7a70"}, "scale": 1.8}]],
	45: [["Overtime miner", "His shift ended eleven years ago. Nobody has told him.", "human", 0.65, {"look": "dl_miner"}], ["Coal crawler", "It looks like coal until it looks at you.", "sands_beetle", 0.85, {"tint": {"body": "#22222a", "wing": "#3a3a46"}, "scale": 1.2}]],
	50: [["Lost bather", "He only came in for a quick soak.", "human", 0.65, {"look": "dl_bather"}], ["Suds", "They have a life of their own, and a temper.", "hopper", 0.85, {"tint": {"body": "#dceef4"}, "scale": 1.6}]],
	55: [["Lens grinder", "Everything he sees is slightly too large.", "human", 0.65, {"look": "dl_grinder"}], ["Glare", "A piece of light that nobody is using.", "glass_wraith", 0.85, {"style": "magic", "range": 5, "tint": {"flame": "#fff0b0"}}]],
	60: [["Junior mummy", "He is wrapped in forms. All of them are filled in wrongly.", "human", 0.65, {"look": "dl_mummy"}], ["Paper scarab", "It files things. In itself.", "sands_beetle", 0.85, {"tint": {"body": "#d8ccaa", "wing": "#b0a078"}, "scale": 1.2}]],
	65: [["Bramble cat", "It purrs, and leaves come out.", "lynx", 0.65, {"tint": {"body": "#4a6a32", "wing": "#7a9a48"}, "scale": 1.3}], ["Walking bulb", "It would like to be planted. In you.", "sporecap", 0.85, {"tint": {"vc": "#b8e0a0"}, "scale": 1.3}]],
	70: [["Rime wolf", "Its breath hangs in the air and growls by itself.", "wolf", 0.65, {"tint": {"body": "#cfe0ea"}, "scale": 1.15}], ["Frozen sentry", "He was told to wait there.", "human", 0.85, {"look": "dl_sentry"}]],
	75: [["Kiln imp", "It is very well done.", "ember", 0.65, {"scale": 1.2}], ["Clinker hound", "It fetches. You will not like what.", "wolf", 0.85, {"tint": {"body": "#3a2a26"}, "scale": 1.3}]],
	80: [["Tick", "There is another one.", "attic_spider", 0.65, {"scale": 1.0}], ["Escapement", "It lets time through a bit at a time.", "automaton", 0.85, {"tint": {"vc": "#c89a5a"}, "scale": 1.1}]],
	85: [["Stardust mite", "Each one was a wish.", "critter", 0.65, {"tint": {"body": "#c8b8ff", "wing": "#fff0b0"}, "scale": 1.6}], ["Night walker", "It is made of the bits between the stars.", "shade", 0.85, {"style": "magic", "range": 5, "float": true, "tint": {"vc": "#7068b0"}}]],
	90: [["Drowned deckhand", "He is still waiting for shore leave.", "human", 0.65, {"look": "dl_deckhand"}], ["Bilge crab", "It has taken over the officers' mess.", "crab", 0.85, {"tint": {"body": "#4a6a78"}, "scale": 1.3}]],
	95: [["Bailiff's ghost", "He has come about the furniture.", "human", 0.65, {"look": "dl_bailiff"}], ["Precedent", "It happened once, so it has to keep happening.", "gargoyle", 0.85, {"tint": {"glow": "#ffd080"}, "scale": 1.2}]],
	100: [["Hearth shade", "Somebody who once sat by the fire, and stayed.", "shade", 0.6, {"style": "magic", "range": 5, "float": true, "tint": {"vc": "#e0a070"}}], ["Ashen guard", "It has kept the door since before there was a door.", "human", 0.8, {"look": "dl_ashen"}]]}

## [id, name, examine, model, more]
const BOSSES := {
	15: ["The Big Wick", "Two hundred years of dripping, and a very bright idea.", "slump", {"size": 2, "tint": {"vc": "#fff0c0", "glow": "#ffb040"}, "scale": 1.1}],
	20: ["Grand Plumber Snotwell", "He has a plunger, and he has a dream.", "human", {"look": "dl_plumber", "scale": 1.3}],
	25: ["The Regent", "She is only looking after the throne. She has been looking after it for a while.", "beetle", {"size": 2, "hp": 58, "tint": {"body": "#c88a1a", "wing": "#fff0b8"}, "scale": 2.3}],
	30: ["Aldous the Elder", "The eldest. He will tell you so.", "human", {"look": "dl_aldous", "scale": 1.15}],
	35: ["The Mintmaster", "The real one. Probably.", "human", {"look": "dl_mint", "scale": 1.15}],
	40: ["Dame Oriole", "She holds the top note. She has been holding it since the flood.", "human", {"look": "dl_oriole", "hp": 102, "max": 3, "speed": 6, "scale": 1.25, "style": "magic", "range": 6}],
	45: ["The Foreman", "Under all that iron there is a man who has never once been wrong.", "golem", {"size": 2, "tint": {"vc": "#b0a8a0", "glow": "#ffb040"}, "scale": 1.1}],
	50: ["Mr. Suds", "He knows how you like your bath, and does not care.", "potman", {"size": 2, "scale": 1.2}],
	55: ["The Prism", "White light goes in. You do not want to know what comes out.", "glass_sentinel", {"size": 2, "tint": {"flame": "#ffffff"}, "scale": 1.3}],
	60: ["The Under-Secretary", "He died at his desk, and nobody noticed for three hundred years. Least of all him.", "human", {"look": "dl_secretary", "scale": 1.3}],
	65: ["The Corpse Lily", "It flowers once in a hundred years. It has been saving up.", "strangler", {"size": 2, "scale": 1.25}],
	70: ["Auntie Rime", "Wrap up warm, she says. She does not say what in.", "human", {"look": "dl_rime", "scale": 1.5, "style": "magic", "range": 7}],
	75: ["Slag", "It was thrown away. It has thought about that a lot.", "clinker", {"size": 2, "tint": {"hot": "#ff7020"}, "scale": 1.5}],
	80: ["Grandfather Longcase", "He has stood in the hall for ninety years, and now he has something to say.", "human", {"look": "dl_longcase", "scale": 1.6}],
	85: ["The Fallen Star", "Everybody wished on it. Nobody asked what it wanted.", "glass_wraith", {"size": 2, "tint": {"vc": "#a8b4ff", "flame": "#fff4c0"}, "scale": 1.7, "float": true}],
	90: ["The Drowned Purser", "The ship went down. The accounts did not.", "human", {"look": "dl_purser", "scale": 1.4}],
	95: ["The Magistrate", "He will hear your side of it afterwards.", "human", {"look": "dl_magistrate", "scale": 1.5}],
	100: ["The First Fire", "Every hearth in the town was lit from this one. It would like them back.", "ember", {"size": 2, "scale": 2.6}]}

const LOOKS := {
	"dl_wick": {"skin": "#e8dcb8", "hair": "#2a2420", "shirt": "#efe4c0", "legs": "#d8caa0", "feet": "#c8b888", "show": [], "parts": ["hood", "tunic", "sleeves", "trousers", "bare_feet"], "head": "#efe4c0"},
	"dl_drain": {"skin": "#9a88a4", "hair": "#4a344c", "shirt": "#5a7a8a", "legs": "#3f4a5a", "feet": "#2a2420", "socks": "#d8c86a", "trim": "#c8a868", "show": [], "weapon": "toasting_fork", "parts": ["snib_face", "plunger", "shirt", "apron", "snib_arms", "snib_legs", "boots"], "build": {"lean": 10, "legL": [1.0, 0.66, 1.0], "legR": [1.0, 0.66, 1.0], "shinL": [1.0, 0.62, 1.0], "shinR": [1.0, 0.62, 1.0], "torso": [1.10, 0.96, 1.22], "chest": [1.0, 0.94, 1.04], "head": [1.62, 1.5, 1.56], "handL": [1.45, 1.3, 1.45], "handR": [1.45, 1.3, 1.45], "footL": [1.5, 1.1, 1.45], "footR": [1.5, 1.1, 1.45]}},
	"dl_plumber": {"skin": "#8f7a98", "hair": "#4a344c", "shirt": "#a83a2a", "legs": "#2f4a7a", "feet": "#2a2420", "socks": "#efe6d8", "plate": "#e0b840", "trim": "#e0b840", "show": [], "parts": ["snib_face", "plunger", "shirt", "pan_lids", "sleeves_short", "snib_arms", "apron", "snib_legs", "boots"], "build": {"lean": 10, "legL": [1.0, 0.66, 1.0], "legR": [1.0, 0.66, 1.0], "shinL": [1.0, 0.62, 1.0], "shinR": [1.0, 0.62, 1.0], "torso": [1.10, 0.96, 1.22], "chest": [1.0, 0.94, 1.04], "head": [1.62, 1.5, 1.56], "handL": [1.45, 1.3, 1.45], "handR": [1.45, 1.3, 1.45], "footL": [1.5, 1.1, 1.45], "footR": [1.5, 1.1, 1.45]}},
	"dl_bones": {"skin": "#d8d0b8", "shirt": "#5a4a3a", "legs": "#4a3f34", "feet": "#3a322a", "bone": "#d8d0b8", "head": "#5a7a4a", "trim": "#d8c89a", "show": [], "weapon": "bedpost", "parts": ["skull_head", "ribs", "limb_bones", "night_hat", "slippers"]},
	"dl_aldous": {"skin": "#d8d0b8", "shirt": "#6a2a2a", "legs": "#4a3f34", "head": "#8a8e94", "plate": "#8a8e94", "feet": "#3a322a", "cape": "#6a1f1f", "show": [], "weapon": "steel_greatsword", "parts": ["skull_head", "ribs", "limb_bones", "helm_open", "pauldronL", "pauldronR", "cape"]},
	"dl_berrin": {"skin": "#d8d0b8", "shirt": "#2f5a3a", "legs": "#4a3f34", "head": "#2f5a3a", "feet": "#3a322a", "cape": "#2f5a3a", "show": [], "weapon": "willow_shortbow", "parts": ["skull_head", "ribs", "limb_bones", "hood", "cape"]},
	"dl_cuthwin": {"skin": "#d8d0b8", "shirt": "#2f3f7a", "legs": "#2f3f7a", "head": "#2f3f7a", "trim": "#c8a040", "feet": "#3a322a", "show": [], "weapon": "staff_water", "parts": ["skull_head", "ribs", "limb_bones", "wizhat", "skirt"]},
	"dl_coiner": {"skin": "#c89a70", "hair": "#4a3424", "shirt": "#6a5a3a", "legs": "#3a342c", "feet": "#2a231c", "trim": "#d8b040", "show": [], "weapon": "steel_dagger", "parts": ["hair_crop", "moust", "shirt", "vest", "sleeves", "apron", "trousers", "boots"]},
	"dl_mint": {"skin": "#d8a880", "hair": "#8a8a90", "shirt": "#3a2a4a", "legs": "#2a2430", "feet": "#1f1b18", "trim": "#f0c840", "head": "#3a2a4a", "show": [], "weapon": "cobalt_sword", "parts": ["hair_side", "goatee", "robe", "sleeves_wide", "necklace", "trousers", "shoes"]},
	"dl_chorister": {"skin": "#8aa8a0", "hair": "#2f3f3a", "shirt": "#d8e0dc", "legs": "#7a2f3a", "feet": "#2a231c", "show": [], "parts": ["hair_curly", "robe", "sleeves_wide", "skirt", "bare_feet"]},
	"dl_oriole": {"skin": "#9ab8b0", "hair": "#d8e4e0", "shirt": "#2a5a5a", "legs": "#2a5a5a", "feet": "#1f3a3a", "trim": "#e8d070", "show": [], "parts": ["hair_long", "bodice", "sleeves_wide", "skirt", "necklace", "shoes"]},
	"dl_miner": {"skin": "#a89888", "hair": "#2a2420", "shirt": "#5a5248", "legs": "#3a3630", "feet": "#1f1b18", "head": "#c8a030", "show": [], "weapon": "steel_pickaxe", "parts": ["helm_open", "beard", "shirt", "sleeves_short", "forearms", "trousers", "boots"]},
	"dl_bather": {"skin": "#d8a890", "hair": "#5a4030", "shirt": "#f0ece0", "legs": "#f0ece0", "feet": "#d8a890", "show": [], "parts": ["hair_bald", "moust", "skirt", "forearms", "bare_feet"]},
	"dl_grinder": {"skin": "#b88a68", "hair": "#e8e4dc", "shirt": "#a8c8d0", "legs": "#5a6a70", "feet": "#2a2a30", "show": [], "weapon": "steel_dagger", "parts": ["hair_side", "beard", "shirt", "apron", "sleeves", "trousers", "boots"]},
	"dl_mummy": {"skin": "#d8ccaa", "hair": "#d8ccaa", "shirt": "#d8ccaa", "legs": "#c8bc98", "feet": "#c8bc98", "head": "#d8ccaa", "show": [], "parts": ["coif", "shirt", "sleeves", "gauntlets", "trousers", "boots"], "hands": "#c8bc98"},
	"dl_secretary": {"skin": "#b8a888", "hair": "#d8ccaa", "shirt": "#2f6a6a", "legs": "#d8ccaa", "feet": "#c8a040", "head": "#e0b840", "trim": "#e0b840", "cape": "#2f6a6a", "show": [], "parts": ["crown", "goatee", "robe", "sleeves_wide", "skirt", "necklace", "cape", "shoes"]},
	"dl_sentry": {"skin": "#a8c8d8", "hair": "#e0ecf0", "shirt": "#5a7a98", "legs": "#4a5a70", "feet": "#3a4450", "plate": "#b8d0dc", "head": "#b8d0dc", "show": [], "weapon": "hoarsteel_sword", "shield": "hoarsteel_shield", "parts": ["helm", "plate", "pauldronL", "pauldronR", "sleeves", "gauntlets", "trousers", "boots"], "hands": "#b8d0dc"},
	"dl_rime": {"skin": "#c8dce8", "hair": "#f4f8fa", "shirt": "#7a9ac0", "legs": "#5a7aa0", "feet": "#4a5a70", "trim": "#f4f8fa", "cape": "#e8f0f4", "show": [], "parts": ["hair_bun", "bodice", "sleeves_wide", "skirt", "apron", "cape", "shoes"]},
	"dl_longcase": {"skin": "#c8a078", "hair": "#e0dcd0", "shirt": "#5a3420", "legs": "#4a2a1a", "feet": "#2a1a10", "trim": "#e0b840", "head": "#5a3420", "plate": "#e0c878", "show": [], "weapon": "stair_newel", "parts": ["hair_side", "beard_long", "plate", "robe", "sleeves", "trousers", "shoes", "necklace"]},
	"dl_deckhand": {"skin": "#88a898", "hair": "#2f3a34", "shirt": "#a8b0a8", "legs": "#3a4a5a", "feet": "#88a898", "show": [], "weapon": "caravan_sabre", "parts": ["hair_tail", "beard", "shirt", "sleeves_short", "forearms", "trousers", "bare_feet"]},
	"dl_purser": {"skin": "#d8d8c8", "shirt": "#24344a", "legs": "#24344a", "feet": "#1a1a1f", "bone": "#d8d8c8", "trim": "#e0b840", "head": "#24344a", "cape": "#24344a", "plate": "#e0b840", "show": [], "weapon": "nans_cutlass", "parts": ["skull_head", "ribs", "limb_bones", "robe", "pauldronL", "pauldronR", "cape", "boots"]},
	"dl_bailiff": {"skin": "#b8c0c8", "hair": "#3a3a44", "shirt": "#2a2a34", "legs": "#22222a", "feet": "#15151a", "head": "#2a2a34", "show": [], "weapon": "sunsteel_sword", "parts": ["hood", "jerkin", "sleeves", "gauntlets", "trousers", "boots", "cape"], "cape": "#1f1f28", "hands": "#22222a"},
	"dl_magistrate": {"skin": "#d8b8a0", "hair": "#f4f0e8", "shirt": "#8a1f28", "legs": "#8a1f28", "feet": "#1a1a1f", "trim": "#f4f0e8", "cape": "#8a1f28", "show": [], "weapon": "dl_gavel", "parts": ["hair_curly", "robe", "sleeves_wide", "skirt", "necklace", "cape", "shoes"]},
	"dl_ashen": {"skin": "#5a5450", "hair": "#3a3634", "shirt": "#4a4440", "legs": "#3f3a38", "feet": "#2a2624", "plate": "#6a625c", "head": "#6a625c", "cape": "#a8482a", "show": [], "weapon": "sunsteel_sword", "shield": "sunsteel_shield", "parts": ["helm", "plate", "plate_arms", "plate_legs", "pauldronL", "pauldronR", "gauntlets", "sabatons", "cape"], "hands": "#6a625c"},
	"dl_orla": {"skin": "#b87a50", "hair": "#8a2f1a", "shirt": "#6a4a2a", "legs": "#4a4438", "feet": "#2a231c", "trim": "#e0b040", "head": "#c8a030", "show": [], "parts": ["helm_open", "hair_tail", "shirt", "vest", "sleeves_short", "forearms", "trousers", "boots"]}}

## What a chest can hold: [up to this level, [[item, least, most, weight], ...]]
const LOOT := [
	[30, [["coins", 250, 900, 30], ["trout", 4, 8, 14], ["chaos_rune", 8, 24, 12], ["steel_bar", 2, 5, 12], ["cobalt_sword", 1, 1, 5], ["cobalt_helm", 1, 1, 5], ["strength_potion_2", 1, 2, 9], ["uncut_sapphire", 1, 3, 9], ["scrap_easy", 1, 1, 8]]],
	[50, [["coins", 1200, 4200, 30], ["tuna", 5, 10, 12], ["death_rune", 8, 24, 12], ["cobalt_bar", 2, 5, 12], ["verdite_sword", 1, 1, 5], ["verdite_platelegs", 1, 1, 5], ["prayer_potion_2", 1, 3, 10], ["uncut_emerald", 1, 4, 9], ["scrap_medium", 1, 1, 8]]],
	[75, [["coins", 5000, 14000, 30], ["swordfish", 6, 12, 12], ["death_rune", 20, 60, 12], ["verdite_bar", 3, 7, 12], ["sunsteel_sword", 1, 1, 5], ["sunsteel_helm", 1, 1, 6], ["prayer_potion_3", 2, 4, 10], ["uncut_ruby", 2, 5, 9], ["scrap_hard", 1, 1, 8]]],
	[999, [["coins", 16000, 42000, 30], ["shark", 7, 14, 12], ["death_rune", 60, 140, 12], ["sunsteel_bar", 3, 7, 12], ["sunsteel_platebody", 1, 1, 6], ["sunsteel_battleaxe", 1, 1, 6], ["prayer_potion_3", 3, 6, 10], ["uncut_diamond", 2, 5, 9], ["scrap_elite", 1, 1, 8]]]]

const SHOP := [["advice_1", 12], ["advice_2", 40], ["dl_lamp", 60], ["dl_hat", 80], ["dl_coat", 140], ["dl_trews", 110]]

# ---------------------------------------------------------------- numbers
static func mob_id(lv: int, k: int) -> String: return "dl_m%d%s" % [lv, "ab"[k]]

static func npcs(brain: Callable) -> Dictionary:
	var out := {"dl_orla": {"name": "Orla Tench", "examine": "She has a lamp on her hat and mud on everything else.", "model": "human", "look": "dl_orla", "options": ["Talk-to", "Dungeons", "Trade", "Ropes"]}}
	for d in ALL:
		var lv: int = d.lv
		for k in 2:
			var m: Array = MOBS[lv][k]
			var l := lv * float(m[3])
			var row := {"name": m[0], "examine": m[1], "model": m[2], "level": roundi(l), "hp": roundi(l * 1.05 + 3), "atk": roundi(l * 0.8), "def": roundi(l * 0.66), "max": maxi(1, roundi(l * 0.12)), "speed": 4, "acc": mini(0, int(l) - 22), "respawn": 60, "aggro": 3,
				"always": [["tr_old_bones" if lv >= 45 else "bones", 1, 1]], "drops": [["coins", int(l * 1.5), int(l * 7), 45], ["nothing", 1, 1, 30], [["chaos_rune", "death_rune"][int(lv > 45)], 1, 2 + lv / 12, 12], [food(lv), 1, 1, 13]]}
			row.merge(m[4], true)
			out[mob_id(lv, k)] = row
		var b: Array = BOSSES[lv]
		var boss := {"name": b[0], "examine": b[1], "model": b[2], "level": roundi(lv * 1.35), "hp": roundi(lv * 3.0), "atk": roundi(lv * 1.12), "def": roundi(lv * 0.74), "max": maxi(2, roundi(lv * (0.11 if b[3].get("style", "") == "magic" else 0.16))), "speed": 5, "acc": mini(0, lv - 26), "boss": true, "respawn": 40, "aggro": 7,
			"always": [["big_bones", 1, 1]], "drops": [["coins", lv * 6, lv * 24, 1]], "brain": brain}
		boss.merge(b[3], true)
		out["dl_b%d" % lv] = boss
	# The other two brothers, and the things that bosses bring.
	var one: Dictionary = out.dl_b30
	one.merge({"hp": 38, "atk": 22, "max": 3, "respawn": 100000}, true)
	var two := one.duplicate(); two.merge({"name": "Berrin the Middle", "examine": "He was going to say something, but somebody always talked over him.", "look": "dl_berrin", "style": "ranged", "range": 7, "hp": 28, "max": 2, "always": [["bones", 1, 1]], "drops": []}, true)
	var three := one.duplicate(); three.merge({"name": "Cuthwin the Least", "examine": "He was the clever one. They never forgave him.", "look": "dl_cuthwin", "style": "magic", "range": 7, "hp": 26, "max": 2, "always": [["bones", 1, 1]], "drops": []}, true)
	out["dl_b30b"] = two
	out["dl_b30c"] = three
	var fake: Dictionary = out.dl_b35.duplicate()
	fake.erase("brain")
	fake.merge({"examine": "The eyes are painted on.", "hp": 1, "max": 2, "always": [], "drops": [], "called": true, "boss": false}, true)
	out["dl_fake"] = fake
	out["dl_drone"] = {"name": "Royal jelly drone", "examine": "It has one job, and it is carrying it.", "model": "beetle", "tint": {"body": "#fff0b8", "wing": "#ffffff"}, "scale": 0.7, "level": 9, "hp": 3, "atk": 1, "def": 1, "max": 0, "speed": 9, "respawn": 4, "called": true, "always": [], "drops": []}
	out["dl_sprout"] = {"name": "Lily sprout", "examine": "It takes after its mother.", "model": "rootling", "level": 44, "hp": 18, "atk": 46, "def": 26, "max": 4, "speed": 4, "respawn": 4, "called": true, "always": [], "drops": []}
	return out

static func food(lv: int) -> String: return "trout" if lv < 30 else ("tuna" if lv < 50 else ("swordfish" if lv < 75 else "shark"))

# ---------------------------------------------------------------- places
static func spec(lv: int) -> Dictionary: return ALL[lv / 5 - 3]
static func plan(lv: int) -> Dictionary: return PLANS[spec(lv).plan[0]]

## A tile of the plan, turned the way that this dungeon has it.
static func turn(lv: int, x: int, z: int) -> Vector2i:
	var p: Array = spec(lv).plan
	return Vector2i(W - 1 - x if p[1] else x, H - 1 - z if p[2] else z)

static func box(lv: int, r: Array) -> Rect2i:
	var a := turn(lv, r[0], r[1])
	var b := turn(lv, r[0] + r[2] - 1, r[1] + r[3] - 1)
	return Rect2i(mini(a.x, b.x), mini(a.y, b.y), r[2], r[3])

## A tile of the puzzle room. c counts from the side that you come in by, r from one end.
static func pt(lv: int, c: int, r: int) -> Vector2i:
	var t: Array = plan(lv).trick
	return turn(lv, t[0] + c if plan(lv).from > 0 else t[0] + t[2] - 1 - c, t[1] + r)

static var _org: Dictionary = {}
## The corner of a dungeon on the real map.
static func org(lv: int) -> Vector2i:
	if _org.is_empty(): for z: Dictionary in Game.world.map.zones: _org[z.name] = z.rect.position
	return _org.get(spec(lv).name, Vector2i.ZERO)

static func at(lv: int, c: int, r: int) -> Vector2i: return org(lv) + pt(lv, c, r)
static func arena(lv: int) -> Rect2i:
	var b := box(lv, plan(lv).boss)
	return Rect2i(b.position + org(lv), b.size)
static func room(lv: int) -> Rect2i:
	var b := box(lv, plan(lv).trick)
	return Rect2i(b.position + org(lv), b.size)
static func gate(lv: int) -> Vector2i: return org(lv) + turn(lv, plan(lv).gate[0], plan(lv).gate[1])
static func middle(lv: int) -> Vector2i: return arena(lv).position + arena(lv).size / 2
## The hours of a clock laid out on the floor, with twelve to the north.
static func hour(lv: int, h: int) -> Vector2i: return middle(lv) + Vector2i(roundi(sin(h * PI / 6.0) * 5.0), roundi(-cos(h * PI / 6.0) * 5.0))
static func which(t: Vector2i) -> int:
	if t.y < MapData.SURFACE_H: return 0
	var n: String = Game.world.map.zone_at(t).get("name", "")
	for d in ALL: if d.name == n: return d.lv
	return 0

## How hard something in a dungeon hits: a share of what somebody of that level can take.
static func bite(lv: int, k: float) -> Vector2i: return Vector2i(maxi(1, roundi(lv * 0.09 * k)), maxi(2, roundi(lv * 0.17 * k)))

# ---------------------------------------------------------------- marks on the floor
static var _marks: Array[Dictionary] = []
## Colours a tile for some ticks, or until wipe() if ticks is 0. key: a name to take it away again by.
static func mark(t: Vector2i, col: String, ticks := 0, key := "") -> void:
	var m := {"t": t, "end": Game.ticks + ticks if ticks > 0 else 0, "key": key, "node": null}
	if DisplayServer.get_name() != "headless":
		var mi := MeshInstance3D.new()
		var q := PlaneMesh.new()
		q.size = Vector2(0.9, 0.9)
		mi.mesh = q
		mi.material_override = Models.see_through(Color(col), 0.6)
		Game.world.effects.add_child(mi)
		mi.position = Game.world.map.world_pos(t.x + 0.5, t.y + 0.5) + Vector3(0, 0.045, 0)
		m.node = mi
	_marks.append(m)

static func wipe(key := "", old := false) -> void:
	for m: Dictionary in _marks.duplicate():
		if old and (m.end == 0 or m.end > Game.ticks): continue
		if not old and key != "" and m.key != key: continue
		if is_instance_valid(m.node): m.node.queue_free()
		_marks.erase(m)
