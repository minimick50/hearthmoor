extends Node
## All game content that is not an item: skills, recipes, monsters, spells, prayers, shops and quests.
## Items live in data/items.json. Content packs in scripts/content add their own rows to every table here.

const TICK := 0.6
const SKILLS := ["attack", "hitpoints", "mining", "strength", "agility", "smithing", "defence", "herblore", "fishing",
	"ranged", "thieving", "cooking", "prayer", "crafting", "firemaking", "magic", "fletching", "woodcutting", "runecraft", "slayer", "farming",
	"construction", "hunter", "sailing", "noticing"]
var SKILL_COL := {"attack": "#9b2d1f", "hitpoints": "#c23b2e", "mining": "#6f8a93", "strength": "#2f8a56", "agility": "#3a47a0", "smithing": "#6d6d5a",
	"defence": "#6a82c4", "herblore": "#2c7a2c", "fishing": "#5a82a8", "ranged": "#4f7a1e", "thieving": "#7a4a78", "cooking": "#6e2f7a", "prayer": "#c9c4a0",
	"crafting": "#8a6540", "firemaking": "#d0741e", "magic": "#3f4fb8", "fletching": "#1f6a6a", "woodcutting": "#4a7a3a", "runecraft": "#b8aa5a", "slayer": "#4a4444", "farming": "#5a8a3a", "construction": "#a07a4a", "hunter": "#7a6a3a", "sailing": "#2f7fa8", "noticing": "#c65a86"}
var SKILL_ICON := {"attack": "steel_sword", "hitpoints": "", "mining": "iron_pickaxe", "strength": "steel_battleaxe", "agility": "leather_boots", "smithing": "hammer",
	"defence": "steel_shield", "herblore": "mossleaf", "fishing": "raw_trout", "ranged": "willow_shortbow", "thieving": "silk", "cooking": "bread", "prayer": "vow_mystic_lore",
	"crafting": "needle", "firemaking": "tinderbox", "magic": "charm_air_blast", "fletching": "iron_arrow", "woodcutting": "steel_axe", "runecraft": "nature_rune", "slayer": "hollow_crown", "farming": "rake", "construction": "saw", "hunter": "bird_snare", "sailing": "boat_skiff", "noticing": "quiz_glass"}
const TIERS := ["bronze", "iron", "steel", "cobalt", "verdite", "sunsteel"]
## Axes and pickaxes go one better than armour does.
const TOOLS := ["bronze", "iron", "steel", "cobalt", "verdite", "sunsteel", "gloam"]
const WOODS := ["normal", "oak", "willow", "maple", "yew", "elder"]

var items: Dictionary = {}
var icons: Dictionary = {}
var xp_table: Array[int] = [0, 0]
## What levels used to ask for, before version 3.1. Older saves are carried over with it.
var _old_table: Array[int] = [0, 0]
var recipes: Array[Dictionary] = []

var TREES := {
	"tree": {"level": 1, "xp": 26.0, "log": "normal_logs", "hard": 1.0, "logs": 2, "respawn": 60},
	"oak": {"level": 12, "xp": 40.0, "log": "oak_logs", "hard": 1.5, "logs": 5, "respawn": 15},
	"willow": {"level": 27, "xp": 70.0, "log": "willow_logs", "hard": 2.2, "logs": 5, "respawn": 15},
	"maple": {"level": 42, "xp": 104.0, "log": "maple_logs", "hard": 3.4, "logs": 5, "respawn": 40},
	"yew": {"level": 57, "xp": 182.0, "log": "yew_logs", "hard": 5.5, "logs": 5, "respawn": 65},
	"elder": {"level": 72, "xp": 293.0, "log": "elder_logs", "hard": 9.0, "logs": 5, "respawn": 130}}
var ROCKS := {
	"copper": {"level": 1, "xp": 18.0, "ore": "copper_ore", "hard": 1.0, "lumps": 3, "respawn": 10, "with": "tin_ore"}, "tin": {"level": 1, "xp": 18.0, "ore": "tin_ore", "hard": 1.0, "lumps": 3, "respawn": 10, "with": "copper_ore"},
	"essence": {"level": 1, "xp": 5.0, "ore": "rune_essence", "hard": 0.7, "respawn": 0}, "iron": {"level": 12, "xp": 36.0, "ore": "iron_ore", "hard": 1.6, "lumps": 3, "respawn": 22, "with": "coal"},
	"silver": {"level": 17, "xp": 42.0, "ore": "silver_ore", "hard": 2.2, "lumps": 2, "respawn": 170, "with": "copper_ore"}, "coal": {"level": 27, "xp": 52.0, "ore": "coal", "hard": 2.6, "lumps": 3, "respawn": 127, "with": "iron_ore"},
	"gold": {"level": 37, "xp": 68.0, "ore": "gold_ore", "hard": 3.0, "lumps": 2, "respawn": 170, "with": "silver_ore"}, "gem": {"level": 37, "xp": 68.0, "ore": "", "hard": 3.0, "lumps": 2, "respawn": 168},
	"cobalt": {"level": 52, "xp": 84.0, "ore": "cobalt_ore", "hard": 4.5, "lumps": 2, "respawn": 340, "with": "coal"}, "verdite": {"level": 67, "xp": 98.0, "ore": "verdite_ore", "hard": 7.0, "lumps": 2, "respawn": 680, "with": "cobalt_ore"},
	"sunsteel": {"level": 82, "xp": 130.0, "ore": "sunsteel_ore", "hard": 11.0, "lumps": 2, "respawn": 1360, "with": "gold_ore"}}
## Fishing options: each catch is [item, level, xp]. The best catch you have the level for is rolled first.
var FISHING := {
	"Net": {"tool": "net", "bait": "", "catch": [["raw_anchovies", 12, 42.0], ["raw_shrimp", 1, 10.0]]},
	"Bait": {"tool": "fishing_rod", "bait": "fishing_bait", "catch": [["raw_herring", 9, 32.0], ["raw_sardine", 4, 20.0]]},
	"Lure": {"tool": "fly_rod", "bait": "feather", "catch": [["raw_salmon", 27, 72.0], ["raw_trout", 17, 52.0]]},
	"Cage": {"tool": "lobster_pot", "bait": "", "catch": [["raw_lobster", 37, 118.0]]},
	"Harpoon": {"tool": "harpoon", "bait": "", "catch": [["raw_shark", 73, 114.0], ["raw_swordfish", 47, 104.0], ["raw_tuna", 32, 84.0]]}}
var LOGS := {"normal_logs": [1, 42.0], "oak_logs": [12, 62.0], "willow_logs": [27, 94.0], "maple_logs": [42, 140.0], "yew_logs": [57, 210.0], "elder_logs": [72, 316.0]}
var BONES := {"bones": 5.0, "big_bones": 16.0, "drake_bones": 74.0}
var ALTARS := {"air": [1, 5.0, 10], "mind": [2, 6.0, 15], "water": [4, 6.0, 21], "earth": [8, 7.0, 28], "fire": [13, 7.0, 36], "chaos": [32, 9.0, 70], "nature": [41, 9.0, 86], "law": [51, 10.0, 92], "death": [62, 10.0, 97]}
## Farming: level, plant xp, harvest xp, patch type, seconds per growth stage (3 stages)
var CROPS := {
	"potato_seed": {"level": 1, "plant": 8.0, "harvest": 9.0, "type": "allotment", "gives": "potato", "stage": 30, "n": 3},
	"onion_seed": {"level": 4, "plant": 10.0, "harvest": 11.0, "type": "allotment", "gives": "onion", "stage": 35, "n": 3},
	"cabbage_seed": {"level": 6, "plant": 10.0, "harvest": 12.0, "type": "allotment", "gives": "cabbage", "stage": 40, "n": 3},
	"strawberry_seed": {"level": 28, "plant": 28.0, "harvest": 30.0, "type": "allotment", "gives": "strawberry", "stage": 60, "n": 3},
	"mossleaf_seed": {"level": 8, "plant": 11.0, "harvest": 13.0, "type": "herb", "gives": "grimy_mossleaf", "stage": 45, "n": 1},
	"bitterwort_seed": {"level": 13, "plant": 14.0, "harvest": 16.0, "type": "herb", "gives": "grimy_bitterwort", "stage": 50, "n": 1},
	"silverthyme_seed": {"level": 23, "plant": 22.0, "harvest": 24.0, "type": "herb", "gives": "grimy_silverthyme", "stage": 55, "n": 1},
	"emberroot_seed": {"level": 35, "plant": 36.0, "harvest": 40.0, "type": "herb", "gives": "grimy_emberroot", "stage": 60, "n": 1},
	"dreamcap_seed": {"level": 47, "plant": 56.0, "harvest": 64.0, "type": "herb", "gives": "grimy_dreamcap", "stage": 70, "n": 1},
	"frostbloom_seed": {"level": 59, "plant": 92.0, "harvest": 102.0, "type": "herb", "gives": "grimy_frostbloom", "stage": 80, "n": 1}}
## Herbs from packs that can be cleaned, on top of the six that Actions knows: {herb: [level, xp]}.
var HERBS := {}
var PICKPOCKET := {"villager": {"level": 1, "xp": 10.0, "loot": [["coins", 3, 3]]}, "farmer": {"level": 9, "xp": 20.0, "loot": [["potato_seed", 1, 4], ["onion_seed", 1, 3], ["cabbage_seed", 1, 2], ["mossleaf_seed", 1, 1], ["bitterwort_seed", 1, 1], ["strawberry_seed", 1, 1], ["silverthyme_seed", 1, 1], ["coins", 9, 9]]},
	"guard": {"level": 37, "xp": 48.0, "loot": [["coins", 30, 30]]}, "bandit": {"level": 52, "xp": 88.0, "loot": [["coins", 50, 70], ["chaos_rune", 2, 2], ["emberroot_seed", 1, 1]]}}
var STALLS := {"stall_bakery": {"level": 4, "xp": 16.0, "loot": [["bread", 1, 1], ["bread", 1, 1], ["cake", 1, 1]], "respawn": 5}, "stall_silk": {"level": 17, "xp": 24.0, "loot": [["silk", 1, 1]], "respawn": 9},
	"stall_gem": {"level": 62, "xp": 56.0, "loot": [["uncut_sapphire", 1, 1], ["uncut_sapphire", 1, 1], ["uncut_emerald", 1, 1], ["uncut_ruby", 1, 1]], "respawn": 60}}

## name, level, runes, base xp, max hit or effect
var SPELLS := [
	{"id": "home", "name": "Homeward", "level": 1, "runes": {}, "xp": 0.0, "type": "teleport", "to": [63, 65], "icon": "", "col": "#d8c8a0", "desc": "Returns you to Hearthmoor. Free, but takes a while."},
	{"id": "air_strike", "name": "Puff", "level": 1, "runes": {"mind_rune": 1, "air_rune": 1}, "xp": 6.0, "type": "combat", "max": 3, "col": "#e8eef5"},
	{"id": "water_strike", "name": "Splash", "level": 3, "runes": {"mind_rune": 1, "water_rune": 1}, "xp": 8.0, "type": "combat", "max": 4, "col": "#3f78e8"},
	{"id": "earth_strike", "name": "Pebble", "level": 7, "runes": {"mind_rune": 1, "earth_rune": 1}, "xp": 10.0, "type": "combat", "max": 6, "col": "#8f6a32"},
	{"id": "fire_strike", "name": "Spark", "level": 11, "runes": {"mind_rune": 1, "fire_rune": 1}, "xp": 12.0, "type": "combat", "max": 7, "col": "#f0501e"},
	{"id": "air_bolt", "name": "Gust", "level": 13, "runes": {"chaos_rune": 1, "air_rune": 2}, "xp": 14.0, "type": "combat", "max": 9, "col": "#e8eef5"},
	{"id": "low_alch", "name": "Muddle", "level": 15, "runes": {"nature_rune": 1, "mind_rune": 2}, "xp": 28.0, "type": "item", "col": "#b07ac8", "desc": "Turns a thing into some other thing, worth a bit less. It doesn't say what."},
	{"id": "water_bolt", "name": "Jet", "level": 19, "runes": {"chaos_rune": 1, "water_rune": 2}, "xp": 18.0, "type": "combat", "max": 10, "col": "#3f78e8"},
	{"id": "mine_tele", "name": "Road to the Mine", "level": 22, "runes": {"law_rune": 1, "air_rune": 3, "earth_rune": 1}, "xp": 36.0, "type": "teleport", "to": [100, 28], "col": "#9a8a6a", "desc": "Takes you straight to the Ironback Mine."},
	{"id": "earth_bolt", "name": "Cobble", "level": 25, "runes": {"chaos_rune": 1, "earth_rune": 2}, "xp": 20.0, "type": "combat", "max": 11, "col": "#8f6a32"},
	{"id": "dock_tele", "name": "Road to the Docks", "level": 28, "runes": {"law_rune": 1, "air_rune": 3, "water_rune": 1}, "xp": 42.0, "type": "teleport", "to": [70, 107], "col": "#4f9ac8", "desc": "Takes you straight to Saltwhistle Docks."},
	{"id": "fire_bolt", "name": "Flare", "level": 31, "runes": {"chaos_rune": 1, "fire_rune": 2}, "xp": 24.0, "type": "combat", "max": 13, "col": "#f0501e"},
	{"id": "air_blast", "name": "Squall", "level": 37, "runes": {"death_rune": 1, "air_rune": 3}, "xp": 26.0, "type": "combat", "max": 15, "col": "#e8eef5"},
	{"id": "house_tele", "name": "Road to My Own Door", "level": 37, "runes": {"law_rune": 1, "air_rune": 1, "earth_rune": 1}, "xp": 32.0, "type": "teleport", "to": [70, 41], "house": true, "col": "#c99a5a", "desc": "Takes you straight to your own front garden."},
	{"id": "superheat", "name": "Kettle Breath", "level": 35, "runes": {"nature_rune": 1, "fire_rune": 2}, "xp": 48.0, "type": "item", "col": "#f07a1e", "desc": "Does what a fire does, wherever you are: smelts, cooks or brews one lot."},
	{"id": "water_blast", "name": "Breaker", "level": 43, "runes": {"death_rune": 1, "water_rune": 3}, "xp": 30.0, "type": "combat", "max": 17, "col": "#3f78e8"},
	{"id": "earth_blast", "name": "Boulder", "level": 49, "runes": {"death_rune": 1, "earth_rune": 3}, "xp": 32.0, "type": "combat", "max": 18, "col": "#8f6a32"},
	{"id": "high_alch", "name": "Great Muddle", "level": 50, "runes": {"nature_rune": 1, "mind_rune": 5}, "xp": 62.0, "type": "item", "col": "#d86ab0", "desc": "Turns a thing into some other thing, worth about as much. Or a bit more. Or a bit less."},
	{"id": "fire_blast", "name": "Blaze", "level": 55, "runes": {"death_rune": 1, "fire_rune": 3}, "xp": 36.0, "type": "combat", "max": 20, "col": "#f0501e"}]

## drain = prayer points lost per minute. group: only one prayer per group can be on.
## A vow is a promise, and what it does for you while you keep it. See vows.gd.
var PRAYERS := [
	{"id": "stone_skin", "name": "Vow of Bark", "level": 1, "drain": 4.0, "defence": 1.06, "promise": "hurry", "group": ["def"], "icon": "vow_stone_skin"},
	{"id": "burst_might", "name": "Vow of the Ox", "level": 3, "drain": 4.0, "strength": 1.06, "promise": "eat", "group": ["str"], "icon": "vow_burst_might"},
	{"id": "clear_mind", "name": "Vow of the Needle", "level": 6, "drain": 4.0, "attack": 1.06, "promise": "finish", "group": ["atk"], "icon": "vow_clear_mind"},
	{"id": "keen_eye", "name": "Vow of the Sparrow", "level": 9, "drain": 4.0, "ranged": 1.06, "promise": "light", "group": ["atk", "str"], "icon": "vow_keen_eye"},
	{"id": "mystic_will", "name": "Vow of the Ember", "level": 8, "drain": 4.0, "magic": 1.06, "promise": "clank", "group": ["atk", "str"], "icon": "vow_mystic_will"},
	{"id": "rock_skin", "name": "Vow of Stone", "level": 12, "drain": 8.0, "defence": 1.11, "promise": "hurry", "group": ["def"], "icon": "vow_rock_skin"},
	{"id": "greater_might", "name": "Vow of the Bear", "level": 15, "drain": 8.0, "strength": 1.11, "promise": "eat", "group": ["str"], "icon": "vow_greater_might"},
	{"id": "sharp_reflex", "name": "Vow of the Thorn", "level": 17, "drain": 8.0, "attack": 1.11, "promise": "finish", "group": ["atk"], "icon": "vow_sharp_reflex"},
	{"id": "rapid_heal", "name": "Mending Vow", "level": 19, "drain": 3.3, "heal": 4.0, "promise": "still", "group": ["heal"], "icon": "vow_rapid_heal"},
	{"id": "protect_item", "name": "Keeper's Vow", "level": 33, "drain": 3.3, "promise": "hands", "group": ["item"], "icon": "vow_protect_item"},
	{"id": "hawk_eye", "name": "Vow of the Kestrel", "level": 24, "drain": 8.0, "ranged": 1.11, "promise": "light", "group": ["atk", "str"], "icon": "vow_hawk_eye"},
	{"id": "mystic_lore", "name": "Vow of the Lantern", "level": 29, "drain": 8.0, "magic": 1.11, "promise": "clank", "group": ["atk", "str"], "icon": "vow_mystic_lore"},
	{"id": "steel_skin", "name": "Vow of Iron", "level": 30, "drain": 14.0, "defence": 1.17, "promise": "hurry", "group": ["def"], "icon": "vow_steel_skin"},
	{"id": "titan_might", "name": "Vow of the Giant", "level": 35, "drain": 14.0, "strength": 1.17, "promise": "eat", "group": ["str"], "icon": "vow_titan_might"},
	{"id": "perfect_reflex", "name": "Vow of the Adder", "level": 36, "drain": 14.0, "attack": 1.17, "promise": "finish", "group": ["atk"], "icon": "vow_perfect_reflex"},
	{"id": "ward_magic", "name": "Ward against Magic", "level": 39, "drain": 0.0, "ward": "magic", "group": ["ward"], "icon": "vow_ward_magic"},
	{"id": "ward_ranged", "name": "Ward against Arrows", "level": 42, "drain": 0.0, "ward": "ranged", "group": ["ward"], "icon": "vow_ward_ranged"},
	{"id": "ward_melee", "name": "Ward against Blades", "level": 45, "drain": 0.0, "ward": "melee", "group": ["ward"], "icon": "vow_ward_melee"}]

var POTIONS := {"attack": ["attack"], "strength": ["strength"], "defence": ["defence"], "ranging": ["ranged"], "magic": ["magic"], "hunting": ["hunter"], "seafaring": ["sailing"]}

## drops: [item, min, max, weight]. "nothing" is an empty roll. always: dropped every kill.
var NPCS := {
	"chicken": {"name": "Jumper hen", "examine": "It walks as if it owns the yard. Somebody has knitted for it.", "model": "chicken", "level": 1, "acc": -47, "hp": 4, "atk": 1, "def": 1, "max": 1, "speed": 4, "respawn": 25, "always": [["bones", 1, 1], ["raw_chicken", 1, 1], ["feather", 5, 15]], "drops": [["nothing", 1, 1, 3], ["egg", 1, 1, 1]]},
	"rat": {"name": "Belled rat", "examine": "The cat resigned. That's the cat's collar.", "model": "rat", "level": 2, "acc": -42, "hp": 6, "atk": 2, "def": 1, "max": 1, "speed": 4, "respawn": 25, "scale": 1.3, "always": [["bones", 1, 1]], "drops": [["nothing", 1, 1, 6], ["coins", 1, 5, 2]]},
	"cow": {"name": "Moor cow", "examine": "She's been chewing since Tuesday. She hasn't seen anything since her hair grew.", "model": "cow", "level": 3, "acc": -44, "hp": 10, "atk": 1, "def": 1, "max": 1, "speed": 4, "respawn": 30, "always": [["bones", 1, 1], ["raw_beef", 1, 1], ["cowhide", 1, 1]], "drops": []},
	"sheep": {"name": "Sheep", "examine": "It thinks in wool.", "model": "sheep", "options": ["Shear"]},
	"dairy_cow": {"name": "Dairy cow", "examine": "The only one in the field with a job.", "model": "cow", "options": ["Milk"]},
	"goblin": {"name": "Snib", "examine": "Small, the colour of heather, and wearing somebody's curtain.", "model": "human", "look": "goblin", "scale": 0.78, "acc": -26, "level": 4, "hp": 9, "atk": 4, "def": 3, "max": 1, "speed": 4, "respawn": 35, "aggro": 3, "always": [["bones", 1, 1]],
		"drops": [["coins", 5, 24, 40], ["bronze_sword", 1, 1, 4], ["toasting_fork", 1, 1, 6], ["bronze_shield", 1, 1, 4], ["goblin_tooth", 1, 1, 24], ["mind_rune", 3, 8, 10], ["water_rune", 4, 8, 8], ["bronze_arrow", 5, 12, 8], ["grimy_mossleaf", 1, 1, 10], ["potato_seed", 1, 4, 8], ["nothing", 1, 1, 20]]},
	"goblin_brute": {"name": "Snib brute", "examine": "Somebody fed this one. Then it ate the tray, nearly, and kept what was left.", "model": "human", "look": "brute", "scale": 1.0, "level": 14, "hp": 20, "atk": 12, "def": 9, "max": 3, "speed": 5, "respawn": 45, "aggro": 2, "always": [["bones", 1, 1]],
		"drops": [["coins", 15, 60, 40], ["iron_battleaxe", 1, 1, 5], ["bedpost", 1, 1, 3], ["iron_helm", 1, 1, 5], ["goblin_tooth", 1, 2, 24], ["chaos_rune", 1, 3, 8], ["grimy_bitterwort", 1, 1, 10], ["iron_arrow", 5, 15, 8], ["nothing", 1, 1, 15]]},
	"spider": {"name": "Pincushion spider", "examine": "It ate a sewing room, and it liked it. Eight legs too many.", "model": "spider", "level": 9, "hp": 13, "atk": 7, "def": 6, "max": 2, "speed": 4, "respawn": 30, "aggro": 4, "scale": 0.9, "always": [], "drops": [["spider_fang", 1, 1, 45], ["coins", 4, 20, 25], ["nothing", 1, 1, 30]]},
	"wolf": {"name": "Wolf", "examine": "It's been behind you for a while.", "model": "wolf", "tint": {"body": "#7b756e"}, "level": 26, "hp": 37, "atk": 20, "def": 18, "max": 4, "speed": 4, "respawn": 40, "aggro": 5, "always": [["bones", 1, 1], ["wolf_pelt", 1, 1]], "drops": [["wolf_claw", 1, 1, 45], ["nothing", 1, 1, 55]]},
	"guard": {"name": "Fireguard", "examine": "Here to stop sparks, and anybody who makes them. Paid by the hour, and it shows.", "model": "human", "look": "guard", "level": 24, "hp": 27, "atk": 19, "def": 14, "max": 4, "speed": 5, "respawn": 60, "options": ["Pickpocket"], "always": [["bones", 1, 1]], "drops": [["coins", 10, 45, 50], ["iron_bar", 1, 1, 8], ["steel_arrow", 2, 8, 12], ["nothing", 1, 1, 30]]},
	"villager": {"name": "Villager", "examine": "Somebody's neighbour.", "model": "human", "look": "villager", "acc": -42, "level": 3, "hp": 9, "atk": 1, "def": 1, "max": 1, "speed": 4, "respawn": 40, "options": ["Pickpocket", "Talk-to"], "always": [["bones", 1, 1]], "drops": [["coins", 3, 12, 50], ["bronze_arrow", 3, 7, 10], ["grimy_mossleaf", 1, 1, 10], ["nothing", 1, 1, 30]]},
	"farmer": {"name": "Farmer", "examine": "Boots first, manners later.", "model": "human", "look": "farmer", "acc": -24, "level": 8, "hp": 14, "atk": 3, "def": 8, "max": 1, "speed": 5, "respawn": 40, "options": ["Pickpocket", "Talk-to"], "always": [["bones", 1, 1]], "drops": [["coins", 3, 12, 40], ["potato_seed", 2, 6, 30], ["nothing", 1, 1, 30]]},
	"skeleton": {"name": "Skeleton", "examine": "Nobody told it to stay down.", "model": "human", "look": "skeleton", "level": 20, "hp": 31, "atk": 18, "def": 17, "max": 3, "speed": 4, "respawn": 40, "aggro": 4, "always": [["bones", 1, 1]],
		"drops": [["grave_dust", 1, 1, 30], ["coins", 10, 65, 30], ["iron_sword", 1, 1, 5], ["bedpost", 1, 1, 3], ["warming_pan", 1, 1, 3], ["steel_arrow", 3, 10, 10], ["grimy_silverthyme", 1, 1, 10], ["air_rune", 10, 25, 10], ["nothing", 1, 1, 20]]},
	"bandit": {"name": "Bandit archer", "examine": "He wants your purse. He has room for one more.", "model": "human", "look": "bandit", "level": 29, "hp": 33, "atk": 24, "def": 18, "max": 4, "speed": 4, "style": "ranged", "range": 6, "respawn": 50, "aggro": 6, "options": ["Pickpocket"], "always": [["bones", 1, 1]],
		"drops": [["coins", 20, 90, 40], ["steel_arrow", 5, 15, 20], ["willow_shortbow", 1, 1, 5], ["grimy_emberroot", 1, 1, 8], ["emberroot_seed", 1, 1, 6], ["uncut_sapphire", 1, 1, 5], ["steel_platebody", 1, 1, 2], ["nothing", 1, 1, 15]]},
	"acolyte": {"name": "Hollow acolyte", "examine": "A servant of the Hollow King. There's nobody in there.", "model": "human", "look": "acolyte", "level": 34, "hp": 35, "atk": 28, "def": 20, "max": 6, "speed": 5, "style": "magic", "range": 7, "respawn": 50, "aggro": 6, "always": [["bones", 1, 1]],
		"drops": [["chaos_rune", 4, 10, 20], ["death_rune", 1, 4, 10], ["nature_rune", 1, 4, 10], ["law_rune", 1, 3, 8], ["staff_air", 1, 1, 2], ["staff_fire", 1, 1, 2], ["grimy_dreamcap", 1, 1, 6], ["coins", 20, 120, 30], ["nothing", 1, 1, 15]]},
	"ogre": {"name": "Hill ogre", "examine": "The hill moved. It wasn't a hill. It has its napkin on.", "model": "human", "look": "ogre", "scale": 1.55, "size": 2, "level": 39, "hp": 58, "atk": 30, "def": 26, "max": 6, "speed": 6, "respawn": 50, "aggro": 4, "always": [["big_bones", 1, 1]],
		"drops": [["coins", 30, 150, 40], ["steel_battleaxe", 1, 1, 5], ["cobalt_helm", 1, 1, 2], ["grimy_emberroot", 1, 1, 10], ["uncut_emerald", 1, 1, 4], ["dreamcap_seed", 1, 1, 5], ["nature_rune", 2, 5, 10], ["nothing", 1, 1, 15]]},
	"crawler": {"name": "Hobnail", "examine": "More legs than it has uses for, and a boot on every one.", "model": "crawler", "level": 22, "hp": 24, "atk": 16, "def": 16, "max": 2, "speed": 4, "respawn": 30, "slayer": 10, "always": [], "drops": [["bitterwort_seed", 1, 2, 20], ["grimy_bitterwort", 1, 1, 20], ["cave_mushroom", 1, 2, 30], ["nature_rune", 1, 3, 10], ["nothing", 1, 1, 20]]},
	"shade": {"name": "Wailing shade", "examine": "It hung over a piano for years. It wants something. It's forgotten what.", "model": "shade", "level": 49, "hp": 47, "atk": 34, "def": 26, "max": 6, "speed": 4, "style": "magic", "range": 1, "respawn": 40, "slayer": 20, "float": true, "always": [], "drops": [["grave_dust", 1, 3, 30], ["death_rune", 2, 6, 14], ["grimy_dreamcap", 1, 1, 14], ["cobalt_sword", 1, 1, 4], ["mystic_hat", 1, 1, 1], ["coins", 50, 200, 25], ["nothing", 1, 1, 10]]},
	"golem": {"name": "Range golem", "examine": "The rock grew round a kitchen range, and then the range was lit. It has a molten heart, and room for two pies.", "model": "golem", "size": 2, "level": 74, "hp": 84, "atk": 60, "def": 62, "max": 9, "speed": 6, "respawn": 50, "slayer": 45, "scale": 1.15, "always": [], "drops": [["coal", 3, 8, 25], ["cobalt_ore", 1, 3, 20], ["verdite_ore", 1, 1, 8], ["uncut_ruby", 1, 1, 6], ["uncut_diamond", 1, 1, 3], ["verdite_battleaxe", 1, 1, 3], ["sunsteel_ore", 1, 1, 1], ["coins", 100, 400, 25]]},
	"drake": {"name": "Ember drake", "examine": "Those are chimneys, and the wings are bellows. It breathes fire. Mind your eyebrows.", "model": "drake", "size": 3, "level": 96, "hp": 112, "atk": 82, "def": 78, "max": 13, "speed": 5, "style": "melee", "alt": "magic", "range": 6, "respawn": 70, "aggro": 5, "scale": 1.35, "always": [["drake_bones", 1, 1], ["drake_hide_raw", 1, 1]],
		"drops": [["drake_scale", 1, 3, 30], ["coins", 200, 900, 30], ["verdite_platelegs", 1, 1, 4], ["verdite_helm", 1, 1, 5], ["sunsteel_sword", 1, 1, 1], ["sunsteel_bar", 1, 1, 2], ["frostbloom_seed", 1, 1, 6], ["fire_rune", 40, 120, 12], ["mystic_robe_top", 1, 1, 1]]},
	"hollow_king": {"name": "The Hollow King", "examine": "He's forgotten everything but hunger.", "model": "human", "look": "king", "size": 2, "level": 86, "hp": 138, "atk": 62, "def": 48, "max": 12, "speed": 5, "style": "melee", "alt": "magic", "range": 8, "respawn": 60, "aggro": 9, "scale": 1.7, "boss": true, "always": [["big_bones", 1, 1]],
		"drops": [["kingsblade", 1, 1, 3], ["coins", 600, 2500, 30], ["death_rune", 15, 40, 15], ["grave_dust", 4, 9, 12], ["verdite_platebody", 1, 1, 4], ["sunsteel_helm", 1, 1, 2], ["uncut_diamond", 1, 2, 8], ["mystic_robe_bottom", 1, 1, 3], ["prayer_potion_3", 1, 3, 12]]},
	"sawyer": {"name": "Bram", "examine": "He has all ten fingers, and he's proud of it.", "model": "human", "look": "sawyer", "options": ["Talk-to", "Trade"], "shop": "timber"},
	"trapper": {"name": "Sable", "examine": "You didn't hear them coming.", "model": "human", "look": "trapper", "options": ["Talk-to", "Trade"], "shop": "hunting"},
	"shipwright": {"name": "Merrin", "examine": "Tar on both hands and a pencil behind each ear.", "model": "human", "look": "shipwright", "options": ["Talk-to", "Shipyard"]},
	"keeper": {"name": "Brannick", "examine": "The lighthouse is his only neighbour.", "model": "human", "look": "keeper", "options": ["Talk-to", "Trade"], "shop": "chandlery"},
	"islander": {"name": "Teva", "examine": "She can climb a palm in four seconds.", "model": "human", "look": "islander", "options": ["Talk-to", "Trade"], "shop": "key"},
	"furrier": {"name": "Sigrun", "examine": "Wrapped in more furs than seems possible.", "model": "human", "look": "furrier", "options": ["Talk-to", "Trade"], "shop": "furs"},
	"hermit": {"name": "Old Cole", "examine": "He came here for the quiet.", "model": "human", "look": "hermit", "options": ["Talk-to"]},
	"smuggler": {"name": "Smuggler", "examine": "He says the crates were like that when he found them.", "model": "human", "look": "smuggler", "level": 42, "hp": 47, "atk": 34, "def": 28, "max": 6, "speed": 4, "respawn": 50, "aggro": 4, "always": [["bones", 1, 1]],
		"drops": [["coins", 30, 180, 40], ["silk", 1, 1, 10], ["rope", 1, 1, 10], ["cloth", 1, 1, 8], ["steel_sword", 1, 1, 5], ["cobalt_dagger", 1, 1, 3], ["grimy_dreamcap", 1, 1, 6], ["death_rune", 1, 4, 8], ["nothing", 1, 1, 15]]},
	"frost_wolf": {"name": "Frost wolf", "examine": "Its breath freezes as it falls.", "model": "wolf", "tint": {"body": "#dce6ee"}, "scale": 1.15, "level": 53, "hp": 62, "atk": 44, "def": 36, "max": 7, "speed": 4, "respawn": 45, "aggro": 5, "always": [["big_bones", 1, 1], ["wolf_pelt", 1, 2]], "drops": [["wolf_claw", 1, 3, 45], ["uncut_sapphire", 1, 1, 5], ["frostbloom_seed", 1, 1, 3], ["nothing", 1, 1, 47]]},
	"sand_crab": {"name": "Sand crab", "examine": "It was a sandcastle a moment ago.", "model": "crab_castle", "tint": {"body": "#cfa766"}, "disguise": {"name": "Sandcastle", "examine": "Somebody has gone to a lot of trouble. There's even a flag.", "model": "castle", "tint": {"body": "#c9ad78"}},
		"level": 15, "hp": 60, "atk": 1, "def": 1, "max": 1, "speed": 6, "respawn": 45, "pack": true, "always": [], "drops": [["nothing", 1, 1, 60], ["coins", 4, 36, 45], ["fishing_bait", 5, 15, 14], ["raw_shrimp", 1, 2, 10], ["raw_sardine", 1, 1, 8], ["rune_essence", 2, 6, 8], ["nails", 4, 12, 7], ["water_rune", 4, 12, 6], ["iron_arrow", 4, 10, 5], ["@gems", 1, 1, 1]]},
	"rock_crab": {"name": "Rock crab", "examine": "A very cross piece of coastline. Walkers have been putting stones on it.", "model": "crab_cairn", "tint": {"body": "#7f858c"}, "disguise": {"name": "Cairn", "examine": "You put a stone on it as you go by. It's polite.", "model": "cairn", "tint": {"body": "#7a7d80"}},
		"level": 13, "hp": 50, "atk": 1, "def": 1, "max": 1, "speed": 6, "respawn": 45, "pack": true, "always": [], "drops": [["nothing", 1, 1, 60], ["coins", 4, 30, 45], ["iron_ore", 1, 1, 10], ["coal", 1, 1, 7], ["tin_ore", 1, 2, 7], ["copper_ore", 1, 2, 7], ["fishing_bait", 4, 12, 10], ["bronze_arrow", 5, 15, 8], ["mind_rune", 4, 12, 6], ["@gems", 1, 1, 1]]},
	"finch": {"name": "Red finch", "examine": "Small, round and very fond of wheat.", "model": "bird", "tint": {"body": "#b8432f", "wing": "#7a2f22"}, "respawn": 25},
	"heron": {"name": "Reed heron", "examine": "It stands so still you could miss it.", "model": "heron", "tint": {"body": "#9aa6b0", "wing": "#5a6672"}, "respawn": 25},
	"wagtail": {"name": "Palm wagtail", "examine": "Bright, noisy and quick.", "model": "bird", "tint": {"body": "#2f9a8a", "wing": "#e0b030"}, "respawn": 25, "scale": 1.1},
	"emberwing": {"name": "Emberwing", "examine": "A butterfly the colour of hot coals.", "model": "butterfly", "tint": {"body": "#e0602a", "wing": "#ffd070"}, "respawn": 25, "float": true, "options": ["Catch"]},
	"azurewing": {"name": "Azurewing", "examine": "A butterfly the colour of a summer sky.", "model": "butterfly", "tint": {"body": "#3a7ae0", "wing": "#bfe0ff"}, "respawn": 25, "float": true, "options": ["Catch"]},
	"frostwing": {"name": "Frostwing", "examine": "A butterfly that never minds the cold.", "model": "butterfly", "tint": {"body": "#cfeaf6", "wing": "#7fb0d0"}, "respawn": 25, "float": true, "options": ["Catch"]},
	"duskwing": {"name": "Duskwing", "examine": "A butterfly that likes graveyards.", "model": "butterfly", "tint": {"body": "#5a3a7a", "wing": "#c890e0"}, "respawn": 25, "float": true, "options": ["Catch"]},
	"stoat": {"name": "Stoat", "examine": "Long, thin and up to something.", "model": "critter", "tint": {"body": "#a8703f", "wing": "#c99a6a"}, "respawn": 25, "scale": 0.9},
	"badger": {"name": "Striped badger", "examine": "It looks like a badger in a hurry.", "model": "critter", "tint": {"body": "#6f6f74", "wing": "#efeadb"}, "respawn": 25, "scale": 1.35},
	"ferret": {"name": "Ferret", "examine": "It would fit up a trouser leg.", "model": "critter", "tint": {"body": "#c8a878", "wing": "#6a5238"}, "respawn": 25, "scale": 0.85},
	"lynx": {"name": "Snow lynx", "examine": "It's already seen you.", "model": "lynx", "tint": {"body": "#d8d2c4", "wing": "#6a6458"}, "respawn": 25},
	"grey_hopper": {"name": "Grey sneezer", "examine": "Very fluffy. About to sneeze.", "model": "hopper", "tint": {"body": "#9a9a9c"}, "respawn": 25},
	"red_hopper": {"name": "Red sneezer", "examine": "Very fluffy. It's been holding that in since Tuesday.", "model": "hopper", "tint": {"body": "#c8402a"}, "respawn": 25},
	"marsh_newt": {"name": "Marsh newt", "examine": "Mostly slime.", "model": "newt", "tint": {"body": "#5f8a4a", "wing": "#c8d070"}, "respawn": 25, "scale": 1.2},
	"ember_newt": {"name": "Ember newt", "examine": "It sleeps in lava. Somehow.", "model": "newt", "tint": {"body": "#e05a24", "wing": "#ffd04a"}, "respawn": 25, "scale": 1.3},
	"guide": {"name": "Warden Tobin", "examine": "He helps newcomers find their feet.", "model": "human", "look": "guide", "options": ["Talk-to"]},
	"baker": {"name": "Baker Marla", "examine": "She smells faintly of cinnamon.", "model": "human", "look": "baker", "options": ["Talk-to"]},
	"trader": {"name": "Odile", "examine": "She sells a bit of everything, and she knows who hasn't paid for it.", "model": "human", "look": "trader", "options": ["Talk-to", "Trade"], "shop": "general"},
	"smith": {"name": "Garrick", "examine": "He makes the hinges, the latches and most of the noise.", "model": "human", "look": "smith", "options": ["Talk-to", "Trade"], "shop": "smithy"},
	"archer": {"name": "Wren", "examine": "She never misses.", "model": "human", "look": "archer", "options": ["Trade"], "shop": "bows"},
	"wizard": {"name": "Maelis", "examine": "There's ink on her nose, and a cupboard she won't discuss.", "model": "human", "look": "wizard", "options": ["Talk-to", "Trade"], "shop": "magic"},
	"priest": {"name": "Father Aldous", "examine": "He looks after the chapel. It looks after him, a bit.", "model": "human", "look": "priest", "options": ["Talk-to"]},
	"slayer_master": {"name": "Captain Rhea", "examine": "She has fought everything twice.", "model": "human", "look": "captain", "options": ["Talk-to", "Assignment"]},
	"tanner": {"name": "Hesk", "examine": "You can smell what he does for a living.", "model": "human", "look": "tanner", "options": ["Talk-to", "Trade"], "shop": "crafts"},
	"fisher": {"name": "Old Pike", "examine": "He has salt in his beard.", "model": "human", "look": "fisher", "options": ["Trade"], "shop": "fishing"},
	"gardener": {"name": "Tansy", "examine": "She has very green fingers.", "model": "human", "look": "gardener", "options": ["Talk-to", "Trade"], "shop": "farming"},
	"herbalist": {"name": "Yarrow", "examine": "Something is bubbling behind him. He's pretending it isn't.", "model": "human", "look": "herbalist", "options": ["Talk-to", "Trade"], "shop": "herbs"},
	"banker": {"name": "Porter", "examine": "She'll look after your things. She's looked after worse things.", "model": "human", "look": "banker", "options": ["Bank"]},
	"clerk": {"name": "Peg clerk", "examine": "He finds people who have too much, and introduces them to people who haven't enough.", "model": "human", "look": "clerk", "options": ["Exchange"]},
	"coach": {"name": "Fenn", "examine": "Always stretching.", "model": "human", "look": "coach", "options": ["Talk-to"]}}

## Colours for people. show: extra model parts to switch on.
## What some creatures would rather not meet. A spell of that kind hits them more often, and harder. A creature's own "element" comes first.
const WEAK := {
	"fire": ["spider", "spiderling", "weaver", "wolf", "frost_wolf", "roof_wolf", "snow_bear", "black_bear", "ibex", "shade", "debt_wraith", "ghoul", "fen_hag", "parade_ant", "reed_stalker", "night_cat", "dl_m15a", "dl_m15b", "dl_b15", "dl_m25a", "dl_m25b", "dl_b25", "dl_drone", "dl_sprout", "dl_m45b", "dl_m60b", "dl_m65a", "dl_m65b", "dl_b65", "dl_m70a", "dl_m70b", "dl_b70", "dl_m80a", "dl_m85b", "dust_sheet"],
	"water": ["golem", "drake", "la_boss", "la_kin", "pit_mole", "tor_giant", "goblin_shaman", "dl_m35b", "dl_b45", "dl_m75a", "dl_m75b", "dl_b75", "dl_m80b", "dl_m100a", "dl_m100b", "dl_b100", "dust_jackal", "pit_knocker"],
	"earth": ["skeleton", "bone_hound", "acolyte", "choir_acolyte", "hollow_king", "rafter_bat", "gull", "glass_viper", "glass_mirrorling", "dl_m30a", "dl_m30b", "dl_m55b", "dl_b55", "dl_m85a", "dl_b85", "dl_m95b", "howler"],
	"air": ["sand_crab", "rock_crab", "crawler", "bog_frog", "ogre", "la_ogre", "geyser_lizard", "nine_arm", "ninefingers", "rat", "sewer_rat", "dl_m20b", "dl_m40a", "dl_m40b", "dl_b40", "dl_m50b", "dl_b50", "dl_m90b", "goblin_brute", "boar"]}

var LOOKS := {
	"sawyer": {"skin": "#d9a679", "shirt": "#a8562f", "legs": "#4a4a5a", "hair": "#a8622a", "hands": "#5a4028", "feet": "#3a2a1a", "show": ["hair", "beard", "gloveL", "gloveR"], "weapon": "saw", "trim": "#6a4a2a", "parts": ["hair_crop", "beard", "shirt", "apron", "sleeves_short", "forearms", "gauntlets", "trousers", "boots"]}, "trapper": {"skin": "#8a5a3a", "shirt": "#5a5a38", "legs": "#4a3a28", "hair": "#1f1814", "cape": "#6a5238", "feet": "#2a2018", "show": ["hair_long", "cape"], "weapon": "butterfly_net", "head": "#5a5238", "trim": "#3a3020", "parts": ["hood", "jerkin", "sleeves", "trousers", "boots", "cape"]},
	"shipwright": {"skin": "#b8805a", "shirt": "#2f5f7a", "legs": "#5a4a36", "hair": "#8a3a1f", "feet": "#2a231c", "show": ["hair"], "weapon": "hammer", "trim": "#d8ccb0", "parts": ["hair_side", "moust", "shirt", "vest", "sleeves_short", "forearms", "trousers", "boots"]}, "keeper": {"skin": "#e0b088", "shirt": "#2a3f5a", "legs": "#2a2f3a", "hair": "#d8d4cc", "feet": "#1f1a18", "show": ["hair", "beard"], "trim": "#c9a23a", "parts": ["hair_bald", "beard_long", "tunic", "sleeves", "trousers", "boots"]},
	"islander": {"skin": "#8a5a3a", "shirt": "#e0a03a", "legs": "#c0502a", "hair": "#1a1412", "feet": "#8a5a3a", "show": ["hair_long", "skirt"], "trim": "#f0e0b0", "neck": "#f2cf3d", "gem": "#d0402a", "parts": ["hair_long", "bodice", "sleeves_short", "forearms", "skirt", "bare_feet", "necklace"], "build": {"chest": [0.88, 1, 0.94], "head": [0.96, 0.97, 0.96]}}, "furrier": {"skin": "#f0c8a0", "shirt": "#8a7a68", "legs": "#5a5048", "hair": "#e0c070", "head": "#d8d2c4", "cape": "#d8d2c4", "feet": "#4a3a2a", "show": ["hair_long", "cape", "coif"], "trim": "#efe8d8", "hands": "#6a5a48", "parts": ["hood", "under_long", "jerkin", "sleeves", "gauntlets", "trousers", "boots", "cape"], "build": {"chest": [0.88, 1, 0.94], "head": [0.96, 0.97, 0.96]}},
	"hermit": {"skin": "#c8935f", "shirt": "#4a4448", "legs": "#4a4448", "hair": "#a8a4a0", "feet": "#5a4a3a", "show": ["hair_long", "beard", "skirt"], "weapon": "staff", "trim": "#6a6058", "parts": ["hair_bald", "beard_long", "robe", "sleeves_wide", "skirt", "bare_feet"], "build": {"lean": 10}}, "smuggler": {"skin": "#c8935f", "shirt": "#7a2a2a", "legs": "#2f2a35", "hair": "#2a1f18", "head": "#1f1a18", "feet": "#1f1a18", "show": ["hair", "beard", "coif"], "weapon": "steel_sword", "trim": "#2a2a35", "parts": ["hair_tail", "goatee", "shirt", "vest", "sleeves", "trousers", "boots"]},
	"goblin": {"skin": "#a48aa0", "hair": "#5a3f58", "shirt": "#e8c86a", "trim": "#c8485a", "legs": "#5a5470", "feet": "#3a2a30", "head": "#5a8a9a", "socks": "#efe6d8", "weapon": "toasting_fork", "parts": ["snib_face", "snib_tuft", "curtain", "snib_arms", "snib_legs", "bare_feet"], "build": {"lean": 10, "legL": [1.0, 0.66, 1.0], "legR": [1.0, 0.66, 1.0], "shinL": [1.0, 0.62, 1.0], "shinR": [1.0, 0.62, 1.0], "torso": [1.10, 0.96, 1.22], "chest": [1.0, 0.94, 1.04], "head": [1.62, 1.5, 1.56], "handL": [1.45, 1.3, 1.45], "handR": [1.45, 1.3, 1.45], "footL": [1.5, 1.1, 1.45], "footR": [1.5, 1.1, 1.45]},
		"variants": [{"parts": ["snib_face", "basin", "curtain", "snib_arms", "snib_legs", "bare_feet"], "shirt": "#e8c86a"}, {"parts": ["snib_face", "colander", "curtain", "snib_arms", "snib_legs", "bare_feet"], "shirt": "#7fae9a", "trim": "#d88a3a", "skin": "#9a86ac"}, {"parts": ["snib_face", "flowerpot", "curtain", "snib_arms", "snib_legs", "bare_feet"], "shirt": "#c98aa0", "trim": "#5a7f4a", "skin": "#b0908e"},
			{"parts": ["snib_face", "cosy", "curtain", "snib_arms", "snib_legs", "bare_feet"], "shirt": "#8aa0c8", "head": "#c8584a", "trim": "#f0dca8"}, {"shirt": "#d89a5a", "trim": "#4f6fa0", "skin": "#8f7f9c"}, {"parts": ["snib_face", "cosy", "curtain", "snib_arms", "snib_legs", "bare_feet"], "shirt": "#efe2c0", "head": "#4f8a6a", "trim": "#e8b84a", "skin": "#ac8c9c"}]},
	"brute": {"skin": "#86708e", "hair": "#4a344c", "shirt": "#6a5a78", "trim": "#b8a070", "legs": "#4a4458", "feet": "#3a2a30", "plate": "#b8483a", "head": "#8a92a0", "socks": "#efe6d8", "weapon": "bedpost", "parts": ["snib_face", "colander", "shirt", "tea_tray", "pan_lids", "snib_arms", "snib_legs", "bare_feet"], "build": {"lean": 12, "legL": [1.25, 0.66, 1.25], "legR": [1.25, 0.66, 1.25], "shinL": [1.25, 0.62, 1.25], "shinR": [1.25, 0.62, 1.25], "torso": [1.34, 0.96, 1.5], "chest": [1.34, 1.0, 1.28], "head": [1.5, 1.4, 1.46], "armL": [1.35, 1.06, 1.35], "armR": [1.35, 1.06, 1.35], "foreL": [1.35, 1.06, 1.35], "foreR": [1.35, 1.06, 1.35], "handL": [1.7, 1.5, 1.7], "handR": [1.7, 1.5, 1.7], "footL": [1.7, 1.1, 1.6], "footR": [1.7, 1.1, 1.6]},
		"variants": [{}, {"plate": "#3f6a8a", "parts": ["snib_face", "basin", "shirt", "tea_tray", "pan_lids", "snib_arms", "snib_legs", "bare_feet"]}, {"plate": "#4a7a4a", "skin": "#9a7c86", "parts": ["snib_face", "snib_tuft", "shirt", "tea_tray", "pan_lids", "snib_arms", "snib_legs", "bare_feet"]}]},
	"guard": {"skin": "#d9a679", "hair": "#6a4a30", "shirt": "#4c4386", "legs": "#2f2a44", "feet": "#2a2028", "trim": "#e0b04a", "head": "#2c2440", "hands": "#8a5a30", "show": [], "weapon": "long_poker", "shield": "warming_pan", "parts": ["widehat", "moust", "tunic", "vest", "sleeves", "gauntlets", "trousers", "boots"],
		"variants": [{}, {"skin": "#8a5a3c", "hair": "#1f1a1c", "parts": ["widehat", "beard", "tunic", "vest", "sleeves", "gauntlets", "trousers", "boots"]}, {"skin": "#e8bf9c", "hair": "#b8683a", "parts": ["widehat", "hair_tail", "tunic", "vest", "sleeves", "gauntlets", "trousers", "boots"]}]},
	"villager": {"skin": "#d9a679", "shirt": "#5a7a9a", "legs": "#6a5638", "hair": "#4a3018", "feet": "#3a2f26", "show": ["hair"], "trim": "#c9b27a", "variants": [
		{"parts": ["hair", "tunic", "sleeves", "trousers", "boots"]}, {"skin": "#e0b088", "hair": "#a8622a", "shirt": "#7a4a5a", "trim": "#e0d0a8", "legs": "#4a5a3a", "parts": ["hair_long", "bodice", "vest", "sleeves_short", "forearms", "skirt", "shoes"], "build": {"chest": [0.88, 1, 0.94], "head": [0.96, 0.97, 0.96]}},
		{"skin": "#8a5a3a", "hair": "#1f1814", "shirt": "#a8803a", "legs": "#4a4238", "parts": ["hair_curly", "goatee", "shirt", "vest", "sleeves", "trousers", "shoes"], "trim": "#5a3a2a"}, {"skin": "#b8805a", "hair": "#2a1f18", "shirt": "#5a7a5a", "legs": "#6a4a3a", "trim": "#f0e6cc", "parts": ["hair_bun", "bodice", "apron", "sleeves", "skirt", "shoes"], "build": {"chest": [0.88, 1, 0.94], "head": [0.96, 0.97, 0.96]}},
		{"skin": "#e8bc94", "hair": "#c8c4bc", "shirt": "#8a4a3a", "legs": "#5a5448", "parts": ["hair_bald", "beard", "tunic", "sleeves", "trousers", "boots"], "build": {"lean": 6, "torso": [1.1, 1, 1.2], "chest": [1.05, 1, 1.12]}}, {"skin": "#d9a679", "hair": "#7a4a22", "shirt": "#d8ccb0", "legs": "#7a3a4a", "trim": "#7a3a4a", "parts": ["hair_tail", "bodice", "sleeves_short", "forearms", "skirt", "shoes"], "build": {"chest": [0.88, 1, 0.94], "head": [0.96, 0.97, 0.96]}}]}, "farmer": {"skin": "#c8935f", "shirt": "#b0563a", "legs": "#4a5a7a", "hair": "#7a5a30", "feet": "#4a3520", "show": ["hair", "beard"], "weapon": "rake", "head": "#d8bd62", "trim": "#4a5a7a", "parts": ["strawhat", "under", "beard", "shirt", "vest", "sleeves_short", "forearms", "trousers", "boots"]},
	"skeleton": {"show": [], "weapon": "bedpost", "shield": "warming_pan", "bone": "#e6e0cf", "shirt": "#b8c4d8", "head": "#8a4a5a", "trim": "#f0e6cc", "feet": "#7a5a8a", "extra": ["night_hat", "night_shirt", "slippers"],
		"variants": [{}, {"shirt": "#d8b8a8", "head": "#4a6a7a", "feet": "#a8584a"}, {"shirt": "#c8d0b0", "head": "#a8803a", "feet": "#4a6a5a", "shield": ""}, {"extra": ["night_hat", "slippers"], "head": "#5a7a4a", "feet": "#c88a4a"}]}, "king": {"cape": "#4a1a3a", "show": ["crown", "cape"], "weapon": "kingsblade", "bone": "#d8d2c0", "extra": ["crown", "cape"]},
	"bandit": {"skin": "#c8935f", "shirt": "#4a4238", "legs": "#3a342c", "head": "#4a3a30", "hair": "#2a1f18", "feet": "#2a231c", "show": ["coif"], "weapon": "willow_shortbow", "cape": "#4a2a26", "trim": "#2a241c", "scarf": "#a83a34", "parts": ["widehat", "under", "kerchief", "jerkin", "sleeves", "purses", "trousers", "boots"]},
	"acolyte": {"skin": "#e8e0cc", "shirt": "#5f6678", "legs": "#5f6678", "head": "#747c90", "feet": "#1a141f", "show": ["coif", "skirt"], "weapon": "lantern_staff", "trim": "#e8dcb8", "empty": true, "parts": ["hood", "nobody", "robe", "sleeves_wide", "skirt", "shoes"]},
	"ogre": {"skin": "#9a8a5a", "shirt": "#6f8a94", "legs": "#5a4028", "hair": "#2a1f18", "feet": "#8a7a50", "show": ["hair", "beard"], "weapon": "toasting_fork", "trim": "#4a3220", "parts": ["stewpot", "beard", "shirt", "bib", "forearms", "trousers", "bare_feet"], "build": {"lean": 10, "chest": [1.36, 1, 1.4], "torso": [1.30, 1, 1.42], "hips": [1.22, 1, 1.26], "head": [0.92, 0.9, 0.92], "armL": [1.42, 1.08, 1.42], "armR": [1.42, 1.08, 1.42], "foreL": [1.42, 1.08, 1.42], "foreR": [1.42, 1.08, 1.42], "handL": [1.5, 1.3, 1.5], "handR": [1.5, 1.3, 1.5], "legL": [1.32, 0.86, 1.32], "legR": [1.32, 0.86, 1.32], "shinL": [1.32, 0.86, 1.32], "shinR": [1.32, 0.86, 1.32], "footL": [1.4, 1.1, 1.3], "footR": [1.4, 1.1, 1.3]}},
	"guide": {"skin": "#d9a679", "shirt": "#2f6a4a", "legs": "#4a3a2a", "hair": "#d8d4cc", "cape": "#2f6a4a", "feet": "#3a2f26", "show": ["hair", "beard", "cape"], "weapon": "staff", "trim": "#d8c890", "parts": ["hair_long", "beard_long", "tunic", "sleeves", "trousers", "boots", "cape"]},
	"baker": {"skin": "#e0b088", "legs": "#b8a888", "hair": "#a85a2a", "feet": "#5a4028", "show": ["hair_long", "skirt"], "head": "#f4f0e6", "trim": "#f4f0e6", "parts": ["cook_hat", "under", "bodice", "apron", "sleeves_short", "forearms", "skirt", "shoes"], "shirt": "#b0563a", "build": {"chest": [0.88, 1, 0.94], "head": [0.96, 0.97, 0.96]}}, "trader": {"skin": "#9a6a42", "shirt": "#7a3a7a", "legs": "#4a2a4a", "hair": "#1f1814", "feet": "#3a2f26", "show": ["hair_long", "skirt"], "trim": "#e0b84a", "neck": "#f2cf3d", "gem": "#3aa85a", "parts": ["hair_bun", "bodice", "vest", "sleeves", "skirt", "shoes", "necklace"], "build": {"chest": [0.88, 1, 0.94], "head": [0.96, 0.97, 0.96]}},
	"smith": {"skin": "#b8805a", "shirt": "#5a4030", "legs": "#3a3530", "hair": "#2a1f18", "hands": "#4a3020", "feet": "#2a2018", "show": ["hair", "beard", "gloveL", "gloveR"], "weapon": "hammer", "trim": "#4a3528", "parts": ["hair_crop", "beard", "shirt", "apron", "sleeves_short", "forearms", "gauntlets", "trousers", "boots"], "build": {"chest": [1.14, 1, 1.12], "armL": [1.18, 1, 1.18], "armR": [1.18, 1, 1.18], "foreL": [1.18, 1, 1.18], "foreR": [1.18, 1, 1.18]}}, "archer": {"skin": "#d9a679", "shirt": "#4a6a2f", "legs": "#5a4a30", "hair": "#c8963a", "feet": "#4a3520", "cape": "#3a5a2a", "show": ["hair_long", "cape"], "weapon": "maple_longbow", "trim": "#3a4a24", "parts": ["hair_tail", "jerkin", "sleeves", "trousers", "boots", "cape"], "build": {"chest": [0.88, 1, 0.94], "head": [0.96, 0.97, 0.96]}},
	"wizard": {"skin": "#e0b088", "shirt": "#4a3a8a", "legs": "#4a3a8a", "hair": "#8a8a92", "head": "#4a3a8a", "feet": "#2a2040", "show": ["wizhat", "skirt", "hair_long"], "weapon": "staff_water", "trim": "#e0c050", "parts": ["wizhat", "under_long", "beard_long", "robe", "sleeves_wide", "skirt", "shoes"]}, "priest": {"skin": "#d9a679", "shirt": "#d8d0b8", "legs": "#d8d0b8", "hair": "#8a7a5a", "feet": "#5a4a30", "show": ["hair", "skirt"], "trim": "#c9a23a", "neck": "#f2cf3d", "gem": "#f2cf3d", "parts": ["hair_bald", "robe", "sleeves_wide", "skirt", "shoes", "necklace"]},
	"captain": {"skin": "#8a5a3a", "shirt": "#3a3a42", "legs": "#2a2a30", "hair": "#1a1412", "plate": "#4a4a55", "cape": "#7a1f1f", "feet": "#1f1a18", "show": ["hair", "plate", "cape", "pauldronL", "pauldronR"], "weapon": "cobalt_greatsword", "trim": "#b8a24a", "hands": "#4a4a55", "parts": ["hair_bun", "plate", "plate_arms", "gauntlets", "plate_legs", "boots", "cape"], "build": {"chest": [0.88, 1, 0.94], "head": [0.96, 0.97, 0.96]}}, "tanner": {"skin": "#c8935f", "shirt": "#8a5a30", "legs": "#5a4028", "hair": "#5a3a1f", "feet": "#3a2a1a", "show": ["hair", "beard"], "trim": "#5a3a22", "parts": ["hair_side", "moust", "shirt", "apron", "sleeves_short", "forearms", "trousers", "boots"]},
	"fisher": {"skin": "#c8935f", "shirt": "#3a5a7a", "legs": "#5a5a4a", "hair": "#c8c4bc", "feet": "#3a4a3a", "show": ["hair", "beard"], "weapon": "fishing_rod", "head": "#c8b070", "trim": "#d8ccb0", "parts": ["strawhat", "under", "beard_long", "shirt", "vest", "sleeves", "trousers", "boots"]}, "gardener": {"skin": "#e0b088", "shirt": "#6a9a4a", "legs": "#7a6a48", "hair": "#8a3a1f", "feet": "#4a3520", "show": ["hair_long"], "weapon": "spade", "head": "#e0c878", "trim": "#4a7a3a", "parts": ["strawhat", "under_long", "bodice", "apron", "sleeves_short", "forearms", "skirt", "boots"], "build": {"chest": [0.88, 1, 0.94], "head": [0.96, 0.97, 0.96]}},
	"herbalist": {"skin": "#b8805a", "shirt": "#3a6a5a", "legs": "#3a6a5a", "hair": "#3a2a1f", "feet": "#2a231c", "show": ["hair", "beard", "skirt"], "trim": "#c8d8a0", "parts": ["hair_side", "goatee", "robe", "sleeves_wide", "skirt", "shoes"]}, "banker": {"skin": "#d9a679", "shirt": "#3a3a4a", "legs": "#2a2a35", "hair": "#6a4a2a", "feet": "#1f1a18", "show": ["hair_long"], "trim": "#8a2a3a", "parts": ["hair_bun", "bodice", "vest", "sleeves", "skirt", "shoes"], "build": {"chest": [0.88, 1, 0.94], "head": [0.96, 0.97, 0.96]}},
	"clerk": {"skin": "#e0b088", "shirt": "#7a5a9a", "legs": "#4a3a5a", "hair": "#2a2018", "feet": "#1f1a18", "show": ["hair"], "trim": "#d8c890", "parts": ["hair_side", "moust", "shirt", "vest", "sleeves", "trousers", "shoes"]}, "coach": {"skin": "#8a5a3a", "shirt": "#d0803a", "legs": "#3a4a5a", "hair": "#1a1412", "feet": "#5a4028", "show": ["hair"], "trim": "#f0e0b0", "parts": ["hair_curly", "shirt", "sleeves_short", "forearms", "trousers", "shoes"]}}

## stock: [item, amount]
var SHOPS := {
	"timber": {"name": "Bram's Timber Yard", "stock": [["saw", 10], ["hammer", 10], ["nails", 1000], ["normal_plank", 40], ["oak_plank", 20], ["stone_brick", 200], ["cloth", 30], ["iron_bar", 10], ["steel_bar", 10], ["gold_bar", 5]]},
	"hunting": {"name": "Sable's Table", "stock": [["bird_snare", 10], ["butterfly_net", 5], ["butterfly_jar", 200], ["box_trap", 10], ["rope", 20], ["net", 10], ["knife", 5]]},
	"chandlery": {"name": "Brannick's Chandlery", "stock": [["rope", 30], ["cloth", 20], ["lobster_pot", 5], ["harpoon", 5], ["lobster", 10], ["bird_snare", 5], ["tinderbox", 5]]},
	"key": {"name": "Teva's Hut", "stock": [["coconut", 20], ["box_trap", 10], ["rope", 20], ["raw_lobster", 10], ["silk", 10], ["bucket", 10]]},
	"furs": {"name": "Sigrun's Furs", "stock": [["trapper_cap", 2], ["trapper_trousers", 2], ["trapper_coat", 2], ["stoat_fur", 10], ["badger_fur", 5], ["knife", 5], ["swordfish", 5], ["vial_water", 50]]},
	"general": {"name": "Odile's General Store", "buys_all": true, "stock": [["bucket", 10], ["pot", 10], ["tinderbox", 5], ["hammer", 5], ["knife", 5], ["chisel", 5], ["shears", 3], ["spade", 3], ["bronze_axe", 5], ["bronze_pickaxe", 5], ["net", 5], ["bread", 10], ["red_cape", 5], ["leather_boots", 5], ["rope", 10], ["butterfly_jar", 20]]},
	"smithy": {"name": "Garrick's Forge", "stock": [["bronze_pickaxe", 5], ["iron_pickaxe", 3], ["steel_pickaxe", 2], ["cobalt_pickaxe", 1], ["bronze_axe", 5], ["iron_axe", 3], ["steel_axe", 2], ["cobalt_axe", 1], ["bronze_sword", 5], ["iron_sword", 3], ["steel_sword", 2], ["bronze_helm", 3], ["bronze_platebody", 3], ["bronze_platelegs", 3], ["bronze_shield", 3], ["iron_helm", 2], ["iron_platebody", 2], ["iron_platelegs", 2], ["iron_shield", 2], ["hammer", 5]]},
	"bows": {"name": "Wren's Bows", "stock": [["normal_shortbow", 5], ["normal_longbow", 5], ["oak_shortbow", 3], ["willow_shortbow", 2], ["bronze_arrow", 500], ["iron_arrow", 300], ["steel_arrow", 150], ["bowstring", 50], ["feather", 500], ["bronze_arrowtips", 300], ["knife", 5]]},
	"magic": {"name": "Maelis' Curios", "stock": [["air_rune", 1000], ["mind_rune", 1000], ["water_rune", 1000], ["earth_rune", 1000], ["fire_rune", 1000], ["chaos_rune", 250], ["nature_rune", 100], ["law_rune", 100], ["death_rune", 100], ["staff", 5], ["staff_air", 1], ["staff_water", 1], ["staff_earth", 1], ["staff_fire", 1], ["apprentice_hat", 3], ["apprentice_robe_top", 3], ["apprentice_robe_bottom", 3]]},
	"crafts": {"name": "Hesk's Crafts", "stock": [["needle", 10], ["thread", 500], ["chisel", 5], ["shears", 5], ["leather", 5], ["leather_vambraces", 3], ["leather_coif", 3], ["leather_body", 3], ["leather_chaps", 3]]},
	"fishing": {"name": "Pike's Tackle", "stock": [["net", 5], ["fishing_rod", 5], ["fly_rod", 5], ["lobster_pot", 5], ["harpoon", 5], ["fishing_bait", 500], ["feather", 500], ["raw_shrimp", 5], ["raw_sardine", 5]]},
	"farming": {"name": "Tansy's Garden", "stock": [["rake", 5], ["spade", 5], ["seed_dibber", 5], ["compost", 50], ["potato_seed", 50], ["onion_seed", 40], ["cabbage_seed", 30], ["strawberry_seed", 10], ["mossleaf_seed", 10], ["bitterwort_seed", 5], ["bucket", 10]]},
	"herbs": {"name": "Yarrow's Apothecary", "stock": [["vial_water", 200], ["vial", 50], ["spider_fang", 20], ["goblin_tooth", 20], ["grimy_mossleaf", 5], ["energy_potion_3", 3]]}}

var QUESTS := {
	"cake": {"name": "A Cake for the Reeve", "points": 1, "start": "Talk to Baker Marla in the bakery, east of the town square.", "stages": {1: "Marla needs butter, sugar and two eggs.\n\n- Butter: fill a bucket at the dairy cow in the sheep pen, south of town, and use the churn beside the pen.\n- Sugar: pick two beets from the patch east of the farm and boil them on a range or a fire.\n- Eggs: the nest boxes in the hens' pen, south of town.", 2: "I must take the cake to the Reeve while it's warm. He lives in the shuttered house by the river, east of the farm."}, "rewards": {"xp": {"cooking": 300}, "items": [["coins", 200]], "text": ["Food burns far less on Marla's ranges"]}, "giver": "baker", "level": "Easy", "length": "Short", "icon": "reeve_cake"},
	"ledger": {"name": "The Lost Ledger", "points": 1, "start": "Talk to Odile in the general store. A renown of about 10 helps.", "stages": {1: "Snibs stole Odile's ledger. Kill snibs at their camp in the north-west until one drops it. The brutes at the back are much stronger than the rest.", 2: "I have the ledger. I should return it to Odile."}, "rewards": {"xp": {"attack": 250, "strength": 250, "defence": 250}, "items": [["coins", 500]]}, "giver": "trader", "level": "Easy", "length": "Short", "icon": "stolen_ledger"},
	"king": {"name": "The Hollow King", "points": 3, "start": "Talk to Father Aldous in the chapel. A renown of about 40 helps.", "stages": {1: "Father Aldous fears the Hollow King has woken. Maelis the wizard may know how to open the crypt.", 2: "Maelis needs 5 grave dust to make a key. Skeletons in the northern graveyard drop it.", 3: "I have the crypt key. The Hollow Crypt is deep in the dungeon under the graveyard. I should bring food and good armour.", 4: "The Hollow King is dead. I should take his crown to Father Aldous."}, "rewards": {"xp": {"hitpoints": 3000, "prayer": 3000}, "items": [["champion_cape", 1], ["coins", 5000]]}, "needs": {"quests": ["cake", "ledger"]}, "giver": "priest", "level": "Medium", "length": "Medium", "icon": "hollow_crown"}}

## Starter tasks teach every skill. Each is completed by an event the game sends.
var TASKS := [
	["chop", "Chop down a tree", "Woodcraft"], ["light", "Light a fire", "Kindling"], ["fish", "Catch a fish", "Angling"], ["cook", "Cook some food", "Cookery"], ["mine", "Mine some ore", "Delving"], ["smelt", "Smelt a bronze bar", "Forging"],
	["smith", "Smith something at an anvil", "Forging"], ["kill", "Defeat a monster", "Combat"], ["bury", "Lay some bones to rest", "Vows"], ["shoot", "Defeat a monster with a bow", "Archery"], ["cast", "Defeat a monster with magic", "Spellwork"], ["tan", "Get a hide tanned by Hesk", "Handcraft"],
	["craft", "Make something out of leather, clay or glass", "Handcraft"], ["fletch", "Whittle some arrow shafts, or a bow", "Whittling"], ["essence", "Craft some motes at a mote well", "Motecraft"], ["lap", "Finish a lap of Fenn's furniture", "Footwork"], ["steal", "Pickpocket a villager", "Sleight"], ["clean", "Clean a muddy herb", "Brewing"],
	["brew", "Brew a draught", "Brewing"], ["plant", "Plant a seed", "Growing"], ["harvest", "Harvest a crop", "Growing"], ["slay", "Take Captain Rhea a page about something", "Lore"], ["quest", "Complete a quest", "Quests"], ["trade", "Buy something off the Pegboard", "Trading"],
	["saw", "Saw some planks", "Building"], ["build", "Build furniture in your house", "Building"], ["trap", "Put something out for the animals", "Coaxing"], ["hunt", "Have an animal come to see you", "Coaxing"], ["sail", "Sail out to sea", "Seafaring"], ["port", "Run an errand by sea", "Seafaring"]]

## Lists of drops that several monsters share, by name: rows are [item, min, max, weight]. Use ["@name", 1, 1, weight] in a monster's drops.
var DROP_TABLES := {
	"gems": [["uncut_sapphire", 1, 1, 60], ["uncut_emerald", 1, 1, 28], ["uncut_ruby", 1, 1, 10], ["uncut_diamond", 1, 1, 2]],
	"herbs": [["grimy_mossleaf", 1, 1, 32], ["grimy_bitterwort", 1, 1, 26], ["grimy_silverthyme", 1, 1, 18], ["grimy_emberroot", 1, 1, 12], ["grimy_dreamcap", 1, 1, 8], ["grimy_frostbloom", 1, 1, 4]],
	"seeds": [["potato_seed", 2, 6, 30], ["onion_seed", 2, 5, 22], ["cabbage_seed", 2, 5, 18], ["strawberry_seed", 1, 3, 10], ["mossleaf_seed", 1, 1, 8], ["silverthyme_seed", 1, 1, 5], ["emberroot_seed", 1, 1, 4], ["dreamcap_seed", 1, 1, 2], ["frostbloom_seed", 1, 1, 1]]}
## Ferries and the like. See Travel for the shape of a row.
var TRAVEL := {}
## Special attacks. A weapon has one if its item has "special": id. cost is out of 100 energy.
## acc and dmg multiply accuracy and the biggest hit. hits: how many blows. sure: cannot miss. heal: share of the damage that heals you.
## stun: ticks (bosses get one). far: works from this many tiles away, and is an ordinary shot from closer. round: also hits everything within so many tiles.
var SPECIALS := {
	"hunger": {"name": "Hunger", "cost": 50, "acc": 1.25, "dmg": 1.1, "heal": 0.5, "text": "Heals you for half of what it takes."},
	"toll": {"name": "Toll", "cost": 50, "sure": true, "stun": 3, "text": "Can't miss, and leaves its target ringing for a moment."},
	"stoop": {"name": "Stoop", "cost": 55, "acc": 1.2, "dmg": 2.0, "far": 5, "text": "One arrow, twice the damage. Only from five paces or more."},
	"flurry": {"name": "Flurry", "cost": 25, "acc": 1.15, "hits": 2, "text": "Two stabs before anybody can object."},
	"reap": {"name": "Reap", "cost": 60, "acc": 1.1, "dmg": 1.1, "round": 1, "text": "One swing at everything next to you."},
	"drop_anchor": {"name": "Drop anchor", "cost": 55, "acc": 1.2, "dmg": 1.2, "stun": 4, "text": "Lands hard, and nobody goes anywhere for a moment."},
	"boil": {"name": "Boil Over", "cost": 60, "acc": 1.1, "dmg": 1.15, "round": 1, "text": "Hits everything next to you, and warms up the rest."},
	"order": {"name": "Order!", "cost": 50, "acc": 1.3, "dmg": 1.25, "stun": 2, "text": "Hits harder, and nobody speaks for a moment."},
	"sunburst": {"name": "Sunburst", "cost": 60, "dmg": 1.35, "acc": 1.1, "text": "A third more damage, and no apology."}}
## Area tasks. See Goals for the shape of a row.
var DIARIES := {}
## The collection log: {section: [items]}. Packs add sections and items. The rest is filled in from the other tables.
var COLLECTION := {}
var _collected: Dictionary = {}

func collection() -> Dictionary:
	if not _collected.is_empty(): return COLLECTION
	var add := func(section: String, id: String) -> void:
		if not items.has(id) or _collected.has(id): return
		if not COLLECTION.has(section): COLLECTION[section] = []
		if not id in COLLECTION[section]: COLLECTION[section].append(id)
		_collected[id] = true
	for s: String in COLLECTION: for id: String in COLLECTION[s]: _collected[id] = true
	for n: String in NPCS: for d: Array in NPCS[n].get("rare", []): add.call("Rare drops", d[0])
	for id: String in ["hollow_crown", "kingsblade", "champion_cape", "navigator_cape", "mystic_hat", "mystic_robe_top", "mystic_robe_bottom", "drake_scale", "lynx_cloak"]: add.call("Trophies", id)
	for f: String in FISHING: for c: Array in FISHING[f]["catch"]: add.call("Fish", c[0])
	for r: String in ROCKS: add.call("Ores and gems", ROCKS[r].ore)
	for id: String in ["uncut_sapphire", "uncut_emerald", "uncut_ruby", "uncut_diamond"]: add.call("Ores and gems", id)
	for l: String in LOGS: add.call("Logs", l)
	for c: String in CROPS: add.call("Crops and herbs", CROPS[c].gives)
	for p: String in Hunter.PREY: for l: Array in Hunter.PREY[p].loot: if not l[0] in ["bones", "feather", "raw_bird"]: add.call("Hunting", l[0])
	for k: String in Sea.SALVAGE: add.call("The sea", k + "_salvage")
	for a: String in ALTARS: add.call("Motes", a + "_rune")
	return COLLECTION

func is_collected(id: String) -> bool:
	if _collected.is_empty(): collection()
	return _collected.has(id)
var SLAYER_TASKS := [["rat", 1, 1], ["chicken", 1, 1], ["cow", 1, 1], ["goblin", 1, 1], ["spider", 1, 10], ["rock_crab", 1, 10], ["sand_crab", 1, 12], ["goblin_brute", 1, 15], ["skeleton", 1, 20], ["wolf", 1, 20], ["crawler", 10, 15], ["bandit", 1, 30], ["ogre", 1, 35], ["shade", 20, 35], ["golem", 45, 60], ["drake", 1, 75]]

func _ready() -> void:
	Packs.load_all()
	items = JSON.parse_string(FileAccess.get_file_as_string("res://data/items.json"))
	for p in Packs.all:
		var extra := "res://data/items_%s.json" % p.id
		if FileAccess.file_exists(extra): items.merge(JSON.parse_string(FileAccess.get_file_as_string(extra)))
		_merge(p)
	for id: String in items:
		var it: Dictionary = items[id]
		it["id"] = id
		for k in ["value", "speed", "range", "heal", "dose"]:
			if it.has(k): it[k] = int(it[k])
		# Whoever has a bow in hand is in a hurry.
		if it.has("range"): it.speed -= 1
		if it.has("equip"):
			for b: String in it.equip.bonus: it.equip.bonus[b] = int(it.equip.bonus[b])
			for r: String in it.equip.req: it.equip.req[r] = int(it.equip.req[r])
	# Each level asks for a little more than the last: about two minutes' work at level 20, ten at 50, half an hour at 80 and an hour at 100.
	var pts := 0.0
	var old := 0.0
	for lv in range(1, 127):
		pts += roundf(60.0 + 25.0 * lv + 9000.0 * pow(lv / 50.0, 4.26))
		xp_table.append(int(pts))
		old += floor(lv + 300.0 * pow(2.0, lv / 7.0))
		_old_table.append(int(floor(old / 4.0)))
	for e: String in WEAK: for i: String in WEAK[e]: if NPCS.has(i) and not NPCS[i].has("element"): NPCS[i]["element"] = e
	_build_recipes()
	for p in Packs.all: p.recipes()
	_over_the_fire()
	_price()

## Two packs that use one name for two different things: the first one gets it, and the other quietly goes missing. The tests want this empty.
var clashes: Array[String] = []
func _alone(p: Pack, table: String, mine: Dictionary, more: Dictionary) -> void:
	for id: Variant in more:
		if mine.has(id) and str(mine[id]) != str(more[id]) and table != "LOOKS": clashes.append("%s.%s (%s)" % [table, id, p.id])

## Adds a pack's rows to the tables. Tables that are not in DB belong to the class named here.
func _merge(p: Pack) -> void:
	var t := p.tables()
	for k: String in t:
		if t[k] is Dictionary and not k in ["TRAVEL", "SEA", "COLLECTION"]:
			var known: Variant = {"OBJECTS": WorldObject.DEFS, "PREY": Hunter.PREY, "SITES": Crowd.SITES}.get(k, get(k))
			if known is Dictionary: _alone(p, k, known, t[k])
		match k:
			"OBJECTS": WorldObject.DEFS.merge(t[k])
			"PREY": Hunter.PREY.merge(t[k])
			"SEA": Sea.add(t[k])
			"SITES": Crowd.SITES.merge(t[k])
			"RESTS": Crowd.RESTS.merge(t[k])
			"CLIMATES": World.CLIMATES.merge(t[k])
			"GLOW": World.GLOW.merge(t[k])
			"PROP_SHADE": World.PROP_SHADE.merge(t[k])
			"TREE_SHADE": World.TREE_SHADE.merge(t[k])
			"TRACKS": (Sfx.get_script() as GDScript).get("TRACKS").merge(t[k])
			"VOICES": (Sfx.get_script() as GDScript).get("VOICES").merge(t[k])
			"FIGHT": (Sfx.get_script() as GDScript).get("FIGHT").merge(t[k])
			"COLLECTION":
				# So can several packs add to one page of the log.
				for page: String in t[k]:
					if COLLECTION.has(page): (COLLECTION[page] as Array).append_array(t[k][page])
					else: COLLECTION[page] = t[k][page]
			"TRAVEL":
				# Several packs can add stops to the same network.
				for net: String in t[k]:
					if TRAVEL.has(net): (TRAVEL[net].stops as Dictionary).merge(t[k][net].stops)
					else: TRAVEL[net] = t[k][net]
			_:
				var mine: Variant = get(k)
				if mine is Dictionary: (mine as Dictionary).merge(t[k])
				elif mine is Array: (mine as Array).append_array(t[k])
				else: push_error("%s: DB has no table called %s" % [p.id, k])

## What people pay for something, which can be less than what they ask for it. Nobody gives more for a made thing than its
## materials cost, half as much again, and a wage that grows with the skill it took.
var worths: Dictionary = {}
func worth(id: String) -> int: return worths.get(id, int(items[id].value))

func _price() -> void:
	worths.clear()
	# Runes are made by the bagful, so what they fetch goes by the level of the altar.
	for r: String in ALTARS: if items.has(r + "_rune"): worths[r + "_rune"] = mini(int(items[r + "_rune"].value), 4 + int(int(ALTARS[r][0]) * int(ALTARS[r][0]) * 0.008))
	# A few passes, because some things are made of made things.
	for k in 4:
		for r in recipes:
			var pay := 60.0 + 0.04 * int(r.ticks) * int(r.level) * int(r.level)
			for i: String in r["in"]: pay += worth(i) * int(r["in"][i]) * 1.5
			var each := maxi(1, int(pay / int(r.qty)))
			if each < worth(r.out): worths[r.out] = each

func icon(id: String) -> Texture2D:
	if not icons.has(id): icons[id] = load("res://assets/icons/%s.png" % id)
	return icons[id]

func item_name(id: String) -> String: return items[id].name
## What a kind of mote is called: "air" is breeze.
func mote(r: String) -> String: return String(items[r + "_rune"].name).trim_suffix(" mote").to_lower()
## What a metal or a rock is called, by the name it has inside the game: "cobalt" is Dusksteel.
func metal(id: String) -> String:
	var ore := id + "_ore"
	return String(items[ore].name).trim_suffix(" ore") if items.has(ore) else (String(items[id + "_bar"].name).trim_suffix(" bar") if items.has(id + "_bar") else id.capitalize())
func stackable(id: String) -> bool: return items[id].get("stack", false)
## The highest level.
const TOP := 100
const SKILL_GROUPS := {"Holding your own": ["attack", "strength", "defence", "hitpoints", "ranged", "magic", "prayer", "slayer"], "Out and about": ["woodcutting", "mining", "fishing", "hunter", "farming"],
	"With your hands": ["smithing", "crafting", "fletching", "cooking", "herblore", "firemaking", "construction", "runecraft"], "On your feet": ["agility", "thieving", "sailing", "noticing"]}
## Things that are carried to be used and not used up. They go in the tool pocket.
const HAND_TOOLS := ["hammer", "knife", "saw", "chisel", "needle", "tinderbox", "net", "fishing_rod", "fly_rod", "hazel_rod", "lobster_pot", "harpoon", "rake", "spade", "seed_dibber", "shears", "butterfly_net", "trawl_net", "glass_pipe", "lantern", "bucket", "wcan", "bird_snare", "box_trap", "rope", "vd_level"]
## What a skill is called in the game.
const SKILL_NAMES := {"attack": "Swordplay", "strength": "Brawn", "defence": "Guard", "hitpoints": "Heart", "ranged": "Archery", "magic": "Spellwork", "prayer": "Vows", "slayer": "Lore", "woodcutting": "Woodcraft", "mining": "Delving", "fishing": "Angling", "hunter": "Coaxing", "farming": "Growing", "smithing": "Forging", "crafting": "Handcraft", "fletching": "Whittling", "cooking": "Cookery", "herblore": "Brewing", "firemaking": "Kindling", "construction": "Building", "runecraft": "Motecraft", "agility": "Footwork", "thieving": "Sleight", "sailing": "Seafaring", "noticing": "Noticing"}
func skill_name(s: String) -> String: return SKILL_NAMES.get(s, s.capitalize())
func xp_for(level: int) -> int: return xp_table[level]
func level_for(xp: float) -> int:
	# Halving finds it in seven steps.
	var lo := 1
	var hi := TOP
	while lo < hi:
		var mid := (lo + hi + 1) / 2
		if xp >= xp_table[mid]: lo = mid
		else: hi = mid - 1
	return lo
## What somebody knew under the old table, as the same level, and as far towards the next one, under this one. The old top level becomes the new one.
func carried(xp: float) -> float:
	var lv := 1
	while lv < 119 and xp >= _old_table[lv + 1]: lv += 1
	var f := clampf((xp - _old_table[lv]) / float(_old_table[lv + 1] - _old_table[lv]), 0.0, 0.999)
	var to := lv + 1 if lv >= 99 else lv
	return xp_table[to] + f * (xp_table[to + 1] - xp_table[to])
func spell(id: String) -> Dictionary:
	for s in SPELLS: if s.id == id: return s
	return {}
func prayer(id: String) -> Dictionary:
	for p in PRAYERS: if p.id == id: return p
	return {}

## Adds something the player can make. ins: items used up, station: where, tools: kept, extra: ticks, event, verb, anim, sfx, burn, fail, returns.
func recipe(skill: String, level: int, xp: float, ins: Dictionary, out: String, qty := 1, station := "", tools: Array = [], extra := {}) -> void: _r(skill, level, xp, ins, out, qty, station, tools, extra)

func _r(skill: String, level: int, xp: float, ins: Dictionary, out: String, qty := 1, station := "", tools: Array = [], extra := {}) -> void:
	var r := {"skill": skill, "level": level, "xp": xp, "in": ins, "out": out, "qty": qty, "station": station, "tools": tools, "ticks": 3, "event": "", "verb": "make", "anim": "craft", "sfx": "craft"}
	r.merge(extra, true)
	recipes.append(r)

func _build_recipes() -> void:
	# Smelting
	var smx := {"ticks": 5, "event": "smelt", "verb": "smelt", "anim": "use", "sfx": "fire"}
	_r("smithing", 1, 6.0, {"copper_ore": 1, "tin_ore": 1}, "bronze_bar", 1, "furnace", [], smx)
	_r("smithing", 12, 13.0, {"iron_ore": 1}, "iron_bar", 1, "furnace", [], smx.merged({"fail": 0.5}))
	_r("smithing", 17, 14.0, {"silver_ore": 1}, "silver_bar", 1, "furnace", [], smx)
	_r("smithing", 27, 18.0, {"iron_ore": 1, "coal": 2}, "steel_bar", 1, "furnace", [], smx)
	_r("smithing", 37, 24.0, {"gold_ore": 1}, "gold_bar", 1, "furnace", [], smx)
	_r("smithing", 47, 32.0, {"cobalt_ore": 1, "coal": 4}, "cobalt_bar", 1, "furnace", [], smx)
	_r("smithing", 67, 40.0, {"verdite_ore": 1, "coal": 6}, "verdite_bar", 1, "furnace", [], smx)
	_r("smithing", 82, 52.0, {"sunsteel_ore": 1, "coal": 8}, "sunsteel_bar", 1, "furnace", [], smx)
	# Smithing: item, level offset, bars
	var forge := [["dagger", 0, 1, 1], ["axe", 1, 1, 1], ["sword", 4, 1, 1], ["pickaxe", 5, 2, 1], ["arrowtips", 5, 1, 15], ["helm", 7, 2, 1], ["battleaxe", 10, 3, 1], ["shield", 12, 3, 1], ["greatsword", 14, 3, 1], ["platelegs", 16, 3, 1], ["platebody", 18, 5, 1]]
	for i in 6:
		var base: int = [1, 12, 27, 47, 67, 82][i]
		for f: Array in forge:
			_r("smithing", mini(99, base + f[1]), 13.0 * (i + 1) * f[2], {TIERS[i] + "_bar": f[2]}, TIERS[i] + "_" + f[0], f[3], "anvil", ["hammer"], {"ticks": 5, "event": "smith", "verb": "smith", "anim": "smith", "sfx": "smith"})
			if i == 0 or f[0] == "arrowtips": continue
			# What somebody has already can be made over into the next metal. It takes half the bars, and what comes off a small thing is theirs to keep.
			var bars := ceili(int(f[2]) / 2.0)
			_r("smithing", mini(99, base + f[1]), 13.0 * (i + 1) * bars, {TIERS[i - 1] + "_" + f[0]: 1, TIERS[i] + "_bar": bars}, TIERS[i] + "_" + f[0], 1, "anvil", ["hammer"], {"ticks": 5, "event": "smith", "verb": "make over", "anim": "smith", "sfx": "smith", "old": true, "over": true}.merged({"returns": [TIERS[i - 1] + "_bar"]} if int(f[2]) == 1 else {}))
		_r("smithing", mini(99, base + 3), 13.0 * (i + 1), {TIERS[i] + "_bar": 1}, "nails", [5, 10, 15, 25, 35, 50][i], "anvil", ["hammer"], {"ticks": 4, "event": "smith", "verb": "smith", "anim": "smith", "sfx": "smith"})
	# Planks: the fee is paid in coins
	for i in 6:
		_r("construction", 1, 0.0, {WOODS[i] + "_logs": 1, "coins": [6, 15, 30, 60, 140, 300][i]}, WOODS[i] + "_plank", 1, "sawmill", [], {"ticks": 2, "event": "saw", "verb": "saw", "anim": "use", "sfx": "saw"})
	_r("crafting", 9, 12.0, {"ball_of_wool": 4}, "cloth", 1, "loom", [], {"verb": "weave", "anim": "use"})
	# Hunter clothes
	for f: Array in [["trapper_cap", 19, 32.0, {"stoat_fur": 2}], ["trapper_trousers", 30, 64.0, {"badger_fur": 2}], ["trapper_coat", 33, 94.0, {"badger_fur": 3}], ["lynx_cloak", 48, 136.0, {"lynx_fur": 3}]]:
		_r("crafting", f[1], f[2], f[3].merged({"thread": 1}), f[0], 1, "", ["needle"], {"verb": "sew", "event": "craft", "ticks": 3})
	# Jewellery at a furnace
	_r("crafting", 4, 16.0, {"gold_bar": 1}, "gold_ring", 1, "furnace", [], {"verb": "craft", "anim": "use", "ticks": 3})
	_r("crafting", 7, 32.0, {"gold_bar": 1}, "gold_amulet", 1, "furnace", [], {"verb": "craft", "anim": "use", "ticks": 3})
	_r("crafting", 13, 52.0, {"silver_bar": 1, "ball_of_wool": 1}, "holy_symbol", 1, "furnace", [], {"verb": "craft", "anim": "use", "ticks": 3})
	var gems := [["sapphire", 17, 52.0, 21, 68.0], ["emerald", 24, 70.0, 28, 72.0], ["ruby", 31, 88.0, 47, 88.0], ["diamond", 40, 112.0, 67, 104.0]]
	for g: Array in gems:
		_r("crafting", g[1], g[2], {"uncut_" + g[0]: 1}, g[0], 1, "", ["chisel"], {"verb": "cut", "ticks": 2})
		_r("crafting", g[3], g[4], {"gold_bar": 1, g[0]: 1}, g[0] + "_amulet", 1, "furnace", [], {"verb": "craft", "anim": "use"})
	# Leather
	var lt := [["leather", 1, 14.0, "vambraces", 1], ["leather", 6, 16.0, "chaps", 1], ["leather", 8, 20.0, "coif", 1], ["leather", 13, 26.0, "body", 1],
		["wolfhide", 25, 36.0, "vambraces", 1], ["wolfhide", 30, 36.0, "coif", 1], ["wolfhide", 35, 72.0, "chaps", 2], ["wolfhide", 39, 110.0, "body", 3],
		["drakehide", 54, 64.0, "vambraces", 1], ["drakehide", 55, 64.0, "coif", 1], ["drakehide", 57, 128.0, "chaps", 2], ["drakehide", 60, 194.0, "body", 3]]
	for l: Array in lt: _r("crafting", l[1], l[2], {l[0]: l[4], "thread": 1}, l[0] + "_" + l[3], 1, "", ["needle"], {"verb": "sew", "event": "craft", "ticks": 3})
	_r("crafting", 1, 3.0, {"wool": 1}, "ball_of_wool", 1, "spinning_wheel", [], {"verb": "spin", "anim": "use"})
	_r("crafting", 9, 16.0, {"flax": 1}, "bowstring", 1, "spinning_wheel", [], {"verb": "spin", "anim": "use"})
	# Fletching
	_r("fletching", 1, 5.0, {"normal_logs": 1}, "arrow_shaft", 15, "", ["knife"], {"event": "fletch", "verb": "carve"})
	_r("fletching", 1, 16.0, {"arrow_shaft": 15, "feather": 15}, "headless_arrow", 15, "", [], {"ticks": 2, "verb": "attach feathers to"})
	for i in 6:
		var w: String = WOODS[i]; var sl: int = [4, 17, 32, 47, 62, 77][i]; var xs: float = [5.0, 17.0, 35.0, 52.0, 70.0, 87.0][i]; var xl: float = [10.0, 26.0, 43.0, 61.0, 78.0, 95.0][i]
		_r("fletching", sl, xs, {w + "_logs": 1}, w + "_shortbow_u", 1, "", ["knife"], {"verb": "carve"})
		_r("fletching", sl + 5, xl, {w + "_logs": 1}, w + "_longbow_u", 1, "", ["knife"], {"verb": "carve"})
		_r("fletching", sl, xs, {w + "_shortbow_u": 1, "bowstring": 1}, w + "_shortbow", 1, "", [], {"ticks": 2, "verb": "string"})
		_r("fletching", sl + 5, xl, {w + "_longbow_u": 1, "bowstring": 1}, w + "_longbow", 1, "", [], {"ticks": 2, "verb": "string"})
		_r("fletching", [1, 12, 27, 42, 57, 72][i], [20.0, 39.0, 78.0, 117.0, 156.0, 195.0][i], {"headless_arrow": 15, TIERS[i] + "_arrowtips": 15}, TIERS[i] + "_arrow", 15, "", [], {"ticks": 2, "verb": "attach tips to"})
	# Cooking: raw, level, xp, stop-burn level
	for c: Array in [["shrimp", 1, 32.0, 31], ["anchovies", 1, 32.0, 31], ["chicken", 1, 32.0, 31], ["beef", 1, 32.0, 31], ["bird", 10, 64.0, 41], ["sardine", 1, 42.0, 35], ["herring", 4, 52.0, 38], ["trout", 12, 72.0, 46], ["salmon", 22, 94.0, 55], ["tuna", 27, 104.0, 60], ["lobster", 37, 124.0, 71], ["swordfish", 42, 146.0, 83], ["shark", 77, 218.0, 96]]:
		_r("cooking", c[1], c[2], {"raw_" + c[0]: 1}, c[0], 1, "cook", [], {"ticks": 4, "event": "cook", "verb": "cook", "anim": "use", "sfx": "cook", "burn": c[3]})
	_r("cooking", 6, 16.0, {"potato": 1}, "baked_potato", 1, "cook", [], {"ticks": 4, "event": "cook", "verb": "bake", "anim": "use", "sfx": "cook", "burn": 40})
	_r("cooking", 1, 42.0, {"bread_dough": 1}, "bread", 1, "range", [], {"ticks": 4, "event": "cook", "verb": "bake", "anim": "use", "sfx": "cook", "burn": 38})
	_r("cooking", 37, 188.0, {"cake_mix": 1}, "cake", 1, "range", [], {"ticks": 4, "event": "cook", "verb": "bake", "anim": "use", "sfx": "cook", "burn": 74})
	_r("cooking", 1, 1.0, {"flour": 1, "bucket_water": 1}, "bread_dough", 1, "", [], {"ticks": 1, "returns": ["pot", "bucket"]})
	_r("cooking", 37, 1.0, {"flour": 1, "egg": 1, "bucket_milk": 1}, "cake_mix", 1, "", [], {"ticks": 1, "returns": ["pot", "bucket"]})
	_r("cooking", 1, 0.0, {"wheat": 1, "pot": 1}, "flour", 1, "millstone", [], {"ticks": 2, "verb": "grind", "anim": "use"})
	# Herblore: name, level, xp, herb, secondary
	for p: Array in [["attack", 2, 26.0, "mossleaf", "spider_fang"], ["strength", 11, 52.0, "bitterwort", "goblin_tooth"], ["energy", 23, 70.0, "silverthyme", "cave_mushroom"], ["defence", 27, 78.0, "bitterwort", "wolf_claw"], ["prayer", 35, 92.0, "silverthyme", "grave_dust"], ["hunting", 39, 98.0, "emberroot", "marsh_newt"], ["ranging", 47, 114.0, "dreamcap", "wolf_claw"], ["seafaring", 51, 122.0, "dreamcap", "coconut"], ["magic", 59, 136.0, "frostbloom", "drake_scale"]]:
		if p[0] in ["attack", "strength", "energy", "hunting", "ranging", "magic"]:
			_r("herblore", p[1], 1.0, {p[3]: 1, "vial_water": 1}, p[0] + "_unf", 1, "", [], {"ticks": 1, "verb": "mix", "sfx": "drink"})
		_r("herblore", p[1], p[2], {{"prayer": "energy", "defence": "strength", "seafaring": "ranging"}.get(p[0], p[0]) + "_unf": 1, p[4]: 1}, p[0] + "_potion_3", 1, "", [], {"ticks": 2, "event": "brew", "verb": "mix", "sfx": "drink"})

	_r("herblore", 59, 136.0, {"magic_unf": 1, "ember_newt": 1}, "magic_potion_3", 1, "", [], {"ticks": 2, "event": "brew", "verb": "mix", "sfx": "drink"})

## Draughts are brewed over a fire, water and herb and all, in one go. The half-made ones are left over from before version 6.3. Nobody makes them now, but
## whoever still has some can finish them by hand.
func _over_the_fire() -> void:
	var half := {}
	for r in recipes: if String(r.out).ends_with("_unf"): half[r.out] = r
	var out: Array[Dictionary] = []
	for r in recipes:
		if half.has(r.out): items[r.out]["untradeable"] = true; continue
		var by_half: bool = r["in"].keys().any(func(i: String) -> bool: return half.has(i))
		if r.skill != "herblore" or not (by_half or r["in"].has("vial_water")): out.append(r); continue
		var n := r.duplicate()
		n["in"] = {}
		for i: String in r["in"]:
			if half.has(i):
				n["in"].merge(half[i]["in"])
				if half[i].has("quest"): n["quest"] = half[i].quest
			else: n["in"][i] = r["in"][i]
		n.merge({"station": "cook", "verb": "brew", "anim": "use", "sfx": "cook", "ticks": 3}, true)
		out.append(n)
		if by_half: r["old"] = true; out.append(r)
	recipes = out

func recipes_for_items(a: String, b: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for r in recipes:
		if r.station != "": continue
		if (r["in"].has(a) or a in r.tools) and (r["in"].has(b) or b in r.tools): out.append(r)
	return out

func recipes_for_station(st: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for r in recipes:
		if r.station == st or (r.station == "cook" and st in ["range", "fire"]): out.append(r)
	return out
