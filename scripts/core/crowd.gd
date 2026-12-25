class_name Crowd
extends RefCounted
## Simulated adventurers: people who train, bank, trade, level up and chat the way other players would.
## This file has the places, the rules and the talking. world/adventurer.gd is one person.
## Names and chat lines are in data/adventurers.json.

## How many people exist in a saved game, and how many are out at once.
const ROSTER := 64
const SIZES := {"Off": 0, "Few": 16, "Normal": 28, "Busy": 40}
## Closer than NEAR tiles they walk and work for real. Further away only their progress is worked out.
const NEAR := 38
## How far chat carries, in tiles.
const EARSHOT := 14
## Paths found and people drawn per tick, so a busy moment never makes the game stutter.
const PATHS := 3
const WAKES := 3
const FULL := 28

## Where they go. act: what they do there. what: tree, rock, fishing method or monster. at: the middle of the place, r: how far round it.
## low and high: levels it suits. cap: most people at once. bank: where a full bag goes. sea: port to sail to. deep: in the old dungeon.
## Content packs add their own places through the SITES and RESTS tables, so new land has people in it from the start.
static var SITES := {
	"trees_farm": {"act": "chop", "what": "tree", "at": [76, 92], "r": 12, "low": 1, "high": 35, "cap": 4, "bank": "docks"},
	"trees_yard": {"act": "chop", "what": "tree", "at": [44, 39], "r": 6, "low": 1, "high": 30, "cap": 3, "bank": "town"},
	"greyoak": {"act": "chop", "what": "tree", "at": [22, 61], "r": 12, "low": 1, "high": 35, "cap": 4, "bank": "forest"},
	"oaks": {"act": "chop", "what": "oak", "at": [34, 58], "r": 13, "low": 15, "high": 55, "cap": 4, "bank": "forest"},
	"willows": {"act": "chop", "what": "willow", "at": [27, 103], "r": 14, "low": 30, "high": 75, "cap": 5, "bank": "forest"},
	"maples": {"act": "chop", "what": "maple", "at": [15, 54], "r": 8, "low": 45, "high": 99, "cap": 3, "bank": "forest"},
	"yew_yard": {"act": "chop", "what": "yew", "at": [54, 42], "r": 3, "low": 60, "high": 99, "cap": 2, "bank": "town"},
	"yews": {"act": "chop", "what": "yew", "at": [15, 75], "r": 5, "low": 60, "high": 99, "cap": 2, "bank": "forest"},
	"elders": {"act": "chop", "what": "elder", "at": [18, 38], "r": 5, "low": 75, "high": 99, "cap": 2, "bank": "forest"},
	"copper": {"act": "mine", "what": "copper", "at": [100, 23], "r": 4, "low": 1, "high": 30, "cap": 3, "bank": "mine"},
	"tin": {"act": "mine", "what": "tin", "at": [99, 26], "r": 6, "low": 1, "high": 30, "cap": 3, "bank": "mine"},
	"iron": {"act": "mine", "what": "iron", "at": [107, 22], "r": 5, "low": 15, "high": 65, "cap": 4, "bank": "mine"},
	"silver": {"act": "mine", "what": "silver", "at": [103, 34], "r": 3, "low": 20, "high": 50, "cap": 1, "bank": "mine"},
	"coal": {"act": "mine", "what": "coal", "at": [110, 31], "r": 5, "low": 30, "high": 99, "cap": 3, "bank": "mine"},
	"gold": {"act": "mine", "what": "gold", "at": [113, 26], "r": 3, "low": 40, "high": 99, "cap": 2, "bank": "mine"},
	"cobalt": {"act": "mine", "what": "cobalt", "at": [107, 17], "r": 5, "low": 55, "high": 99, "cap": 3, "bank": "mine"},
	"essence": {"act": "mine", "what": "essence", "at": [99, 35], "r": 3, "low": 1, "high": 99, "cap": 2, "bank": "mine", "w": 0.6},
	"net_docks": {"act": "fish", "what": "Net", "at": [70, 112], "r": 4, "low": 1, "high": 40, "cap": 4, "bank": "docks"},
	"deep_docks": {"act": "fish", "what": "Cage", "at": [70, 116], "r": 4, "low": 40, "high": 75, "cap": 3, "bank": "docks"},
	"harpoon_docks": {"act": "fish", "what": "Harpoon", "at": [70, 116], "r": 4, "low": 35, "high": 99, "cap": 3, "bank": "docks"},
	"river": {"act": "fish", "what": "Lure", "at": [83, 64], "r": 9, "low": 20, "high": 60, "cap": 3, "bank": "town"},
	"pond": {"act": "fish", "what": "Net", "at": [27, 91], "r": 5, "low": 1, "high": 30, "cap": 2, "bank": "forest"},
	"range_docks": {"act": "cook", "what": "range", "at": [77, 105], "r": 3, "low": 1, "high": 99, "cap": 2, "bank": "docks"},
	"range_town": {"act": "cook", "what": "range", "at": [78, 55], "r": 3, "low": 1, "high": 99, "cap": 2, "bank": "town"},
	"anvils": {"act": "smith", "what": "anvil", "at": [50, 69], "r": 4, "low": 1, "high": 99, "cap": 3, "bank": "town"},
	"furnace": {"act": "smelt", "what": "furnace", "at": [49, 67], "r": 4, "low": 1, "high": 99, "cap": 2, "bank": "town"},
	"fires": {"act": "burn", "what": "", "at": [60, 66], "r": 2, "low": 1, "high": 99, "cap": 1, "bank": "town"},
	"course": {"act": "lap", "what": "", "at": [101, 58], "r": 3, "low": 1, "high": 99, "cap": 3, "bank": "", "w": 1.4},
	"air_altar": {"act": "rune", "what": "air", "at": [47, 109], "r": 4, "low": 1, "high": 40, "cap": 1, "bank": "docks", "w": 0.6},
	"earth_altar": {"act": "rune", "what": "earth", "at": [95, 71], "r": 4, "low": 9, "high": 60, "cap": 1, "bank": "town", "w": 0.6},
	"fire_altar": {"act": "rune", "what": "fire", "at": [115, 67], "r": 4, "low": 14, "high": 99, "cap": 1, "bank": "town", "w": 0.6},
	"chickens": {"act": "fight", "what": "chicken", "at": [57, 89], "r": 6, "low": 3, "high": 10, "cap": 2, "bank": "town"},
	"cows": {"act": "fight", "what": "cow", "at": [44, 97], "r": 7, "low": 3, "high": 22, "cap": 3, "bank": "town"},
	"goblins": {"act": "fight", "what": "goblin", "at": [25, 24], "r": 8, "low": 8, "high": 30, "cap": 2, "bank": "forest"},
	"graves": {"act": "fight", "what": "skeleton", "at": [62, 15], "r": 10, "low": 22, "high": 60, "cap": 3, "bank": "town"},
	"wolves": {"act": "fight", "what": "wolf", "at": [40, 15], "r": 7, "low": 25, "high": 60, "cap": 2, "bank": "town"},
	"bandits": {"act": "fight", "what": "bandit", "at": [108, 98], "r": 8, "low": 32, "high": 70, "cap": 2, "bank": "town"},
	"ogres": {"act": "fight", "what": "ogre", "at": [107, 42], "r": 9, "low": 42, "high": 99, "cap": 2, "bank": "mine"},
	"shades": {"act": "fight", "what": "shade", "at": [58, 161], "r": 8, "low": 55, "high": 99, "cap": 2, "bank": "town", "deep": true},
	"golems": {"act": "fight", "what": "golem", "at": [81, 142], "r": 7, "low": 75, "high": 126, "cap": 1, "bank": "town", "deep": true},
	"gull_nets": {"act": "fish", "what": "Net", "at": [150, 113], "r": 5, "low": 1, "high": 40, "cap": 2, "bank": "gull", "sea": "gull", "w": 0.7},
	"gull_willows": {"act": "chop", "what": "willow", "at": [147, 104], "r": 10, "low": 30, "high": 80, "cap": 2, "bank": "gull", "sea": "gull", "w": 0.6},
	"smugglers": {"act": "fight", "what": "smuggler", "at": [206, 107], "r": 7, "low": 45, "high": 99, "cap": 2, "bank": "coconut", "sea": "coconut", "w": 0.8},
	"frost_pines": {"act": "chop", "what": "pine", "at": [223, 31], "r": 9, "low": 45, "high": 99, "cap": 2, "bank": "frost", "sea": "frost", "w": 0.8},
	"frost_cobalt": {"act": "mine", "what": "cobalt", "at": [230, 30], "r": 5, "low": 55, "high": 99, "cap": 2, "bank": "frost", "sea": "frost", "w": 0.8},
	"cinder_ore": {"act": "mine", "what": "verdite", "at": [160, 26], "r": 5, "low": 70, "high": 99, "cap": 2, "bank": "cinder", "sea": "cinder"},
	# Banks
	"bank_town": {"act": "bank", "at": [50, 54], "r": 3}, "bank_docks": {"act": "bank", "at": [66, 109], "r": 3}, "bank_forest": {"act": "bank", "at": [27, 64], "r": 3}, "bank_mine": {"act": "bank", "at": [97, 32], "r": 3},
	"bank_gull": {"act": "bank", "at": [145, 104], "r": 3}, "bank_coconut": {"act": "bank", "at": [188, 105], "r": 3}, "bank_frost": {"act": "bank", "at": [224, 43], "r": 3}, "bank_cinder": {"act": "bank", "at": [162, 37], "r": 3},
	# Places to stand about
	"square": {"act": "rest", "say": "square", "at": [63, 63], "r": 6, "cap": 9, "w": 5.0}, "bank_floor": {"act": "rest", "say": "bank", "at": [51, 55], "r": 2, "cap": 5, "w": 4.0}, "bank_door": {"act": "rest", "say": "bank", "at": [56, 57], "r": 2, "cap": 4, "w": 2.0},
	"market": {"act": "rest", "say": "market", "at": [67, 60], "r": 2, "cap": 5, "w": 4.0}, "chapel": {"act": "rest", "say": "pray", "at": [62, 49], "r": 2, "cap": 2, "w": 1.0}, "well": {"act": "rest", "say": "square", "at": [71, 65], "r": 1, "cap": 2, "w": 1.0},
	"rest_docks": {"act": "rest", "say": "square", "at": [70, 108], "r": 2, "cap": 3, "w": 1.0}, "rest_mine": {"act": "rest", "say": "mine", "at": [98, 31], "r": 1, "cap": 2, "w": 1.0}, "rest_forest": {"act": "rest", "say": "chop", "at": [28, 65], "r": 2, "cap": 2, "w": 1.0},
	"rest_gull": {"act": "rest", "say": "gull", "at": [146, 105], "r": 2, "cap": 2, "w": 1.0}, "rest_coconut": {"act": "rest", "say": "coconut", "at": [189, 106], "r": 2, "cap": 2, "w": 1.0}, "rest_frost": {"act": "rest", "say": "frost", "at": [222, 44], "r": 2, "cap": 2, "w": 1.0}, "rest_cinder": {"act": "rest", "say": "cinder", "at": [163, 38], "r": 2, "cap": 2, "w": 1.0}}
static var RESTS := {"town": ["square", "bank_floor", "bank_door", "market", "chapel", "well"], "docks": ["rest_docks"], "mine": ["rest_mine"], "forest": ["rest_forest"], "gull": ["rest_gull"], "coconut": ["rest_coconut"], "frost": ["rest_frost"], "cinder": ["rest_cinder"]}
const SKILL := {"chop": "woodcutting", "mine": "mining", "fish": "fishing", "cook": "cooking", "smith": "smithing", "smelt": "smithing", "burn": "firemaking", "lap": "agility", "rune": "runecraft"}
const ANIM := {"chop": "chop", "mine": "mine", "fish": "fish", "cook": "use", "smith": "smith", "smelt": "use", "burn": "craft"}
const KINDS := {"fighter": 34, "archer": 13, "mage": 13, "gatherer": 24, "maker": 16}
const LIKES := {"fighter": ["fight"], "archer": ["fight"], "mage": ["fight", "rune"], "gatherer": ["chop", "mine", "fish"], "maker": ["smith", "smelt", "cook", "burn", "rune"]}
## Clothes and hair. Wider than the player's own choices, so a crowd never looks like copies of one person.
const SHIRTS := ["#3f6a8a", "#8a3a30", "#4a7a3a", "#6a4a8a", "#b08a3a", "#3a3a42", "#d8d0b8", "#a85a2a", "#2f6a6a", "#7a2a4a", "#5a6a2a", "#9a9a9a", "#c0702a", "#284a7a", "#7a5a3a", "#b05a7a"]
const LEGS := ["#3a3a42", "#5a4a36", "#3f5a3a", "#5a3a3a", "#7a7060", "#2f3f5a", "#6a5238", "#4a2a4a", "#8a8070", "#26262a"]
const HAIR := ["#1f1814", "#4a3018", "#7a4a22", "#c8963a", "#a83a1f", "#c8c4bc", "#5a3a8a", "#2a2a2e", "#8a6a4a", "#e0d0a0"]
const SCARVES := ["#a8482a", "#3f7a5a", "#c8902a", "#5a4a8a", "#8a3a4a", "#d8c8a0", "#3a5a7a", "#6a6a3a"]
const FELT := ["#6a5238", "#4a4038", "#3f4a3a", "#7a4a32", "#50485a", "#8a7a5a"]
const CAPES := ["#b52a2a", "#2a4ab5", "#2a7a3a", "#26262a", "#d8d0b8", "#7a3a9a", "#c8902a", "#2a8a8a"]

static var data: Dictionary = {}
static var out: Array[Adventurer] = []
static var paths := 0
static var queue: Array = []
static var heard: Dictionary = {}
static var next_talk := 0
static var next_greet := 0
static var next_cheer := 0
static var still := 0
static var race: Dictionary = {}
static var _spots: Dictionary = {}
static var _course: Array = []
static var _wired := false

# ---------------------------------------------------------------- starting and stopping
static func clear() -> void:
	for a in out:
		if is_instance_valid(a):
			if Game.world != null and is_instance_valid(Game.world): Game.world.npcs.erase(a); Game.world.stir()
			a.queue_free()
	out.clear(); queue.clear(); race = {}

## Called when a game begins or the setting changes. Makes the people if this is a new world, then sends some of them out.
static func start() -> void:
	clear()
	_spots.clear(); _course.clear(); _links.clear()
	if data.is_empty(): data = JSON.parse_string(FileAccess.get_file_as_string("res://data/adventurers.json"))
	if Game.folk.is_empty(): Game.folk = people(ROSTER)
	if not _wired:
		_wired = true
		Game.leveled.connect(_cheer)
		Game.equip_changed.connect(_admire)
	for sl: String in Game.equip: _admired[Game.equip[sl].id] = true
	next_talk = Game.ticks + 12
	# With real people about, the made-up ones stay at home.
	if Company.together(): return
	var who: Array = Game.folk.duplicate()
	who.shuffle()
	who.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return bool(a.friend) and not bool(b.friend))
	for m: Dictionary in who.slice(0, int(SIZES.get(Game.crowd_size, 28))): join(m)

## The world moves on while the game is closed: everybody trains for part of the time, up to eight hours of it.
static func catch_up(secs: float) -> void:
	var h := minf(secs, 8.0 * 3600.0)
	if h < 600.0: return
	for m: Dictionary in Game.folk:
		var l: Array = SITES.keys().filter(func(id: String) -> bool: return fits(m, id))
		l.shuffle()
		for id: String in l.slice(0, 3):
			var ticks := h / DB.TICK * randf_range(0.02, 0.1)
			if SITES[id].act == "fight": m.xp[style(m)] += ticks * combat_level(m) * 0.12 * float(m.pace)
			else:
				var r := rate_at(m, id)
				m.xp[r.skill] = minf(200000000.0, float(m.xp[r.skill]) + ticks * float(r.chance) / float(r.ticks) * float(r.xp) * float(m.pace))
			m.coins = int(m.coins) + int(ticks * 0.5)
		for i in 3: shop(m)

## Brings somebody into the world, already in the middle of something.
static func join(m: Dictionary, fresh := false) -> Adventurer:
	var a := Adventurer.new()
	Game.world.surface.add_child(a)
	a.enter(m, Vector2i(63, 65))
	a.turn = out.size()
	a.leaves = Game.ticks + randi_range(1500, 6000)
	out.append(a)
	Game.world.npcs.append(a)
	Game.world.stir()
	a.job = choose(a)
	var id := a.job
	var ph := "work"
	if randf() < 0.42 or fresh:
		id = pick_rest("town")
		ph = "rest"
	var q := spot(id, a)
	a.site = id
	a.appear(q[0])
	a.aim = q[1]
	a.phase = ph
	if ph == "work": a.bag = 0 if fresh else randi_range(0, 20)
	begin(a)
	return a

static func remove(a: Adventurer) -> void:
	out.erase(a)
	Game.world.npcs.erase(a)
	Game.world.stir()
	if race.get("who") == a: race = {}
	if Game.player.target == a: Game.player.stop()
	if Game.player.trail == a: Game.player.trail = null
	queue = queue.filter(func(q: Array) -> bool: return q[1] != a)
	a.queue_free()

# ---------------------------------------------------------------- making people
static func people(n: int) -> Array:
	var names: Array = data.names.duplicate()
	names.shuffle()
	var l: Array = []
	for i in n: l.append(person(names[i], pow(float(i) / maxi(1, n - 1), 1.5)))
	return l

## grade: 0 for somebody who started today, 1 for a veteran.
static func person(nm: String, grade: float) -> Dictionary:
	var kind := _weighted(KINDS)
	var m := {"name": nm, "kind": kind, "xp": {}, "coins": int(40 + grade * grade * 90000 * randf_range(0.2, 1.0)), "gear": {}, "goods": {"id": "", "n": 0}, "friend": false, "kin": 0, "voice": [0, 0, 0, 1, 1, 2, 3].pick_random(), "pace": randf_range(0.8, 1.3) if grade > 0.35 else randf_range(1.6, 2.6), "traded": -9999.0}
	m["look"] = {"skin": Hud.LOOK_OPTIONS.skin.pick_random(), "hair": HAIR.pick_random(), "shirt": SHIRTS.pick_random(), "legs": LEGS.pick_random(), "feet": Hud.LOOK_OPTIONS.feet.pick_random(), "style": ["hair", "hair", "hair_long", "hair_long", "bald"].pick_random(), "beard": randf() < 0.25, "cape": CAPES.pick_random() if randf() < 0.3 else ""}
	m.look.merge(kit(nm))
	var base := 2.0 + grade * 86.0
	for s: String in DB.SKILLS:
		var f := randf_range(0.15, 0.6)
		if s in ["attack", "strength", "defence"]: f = randf_range(0.85, 1.05) if kind == "fighter" else randf_range(0.3, 0.6)
		if s == "defence" and kind in ["archer", "mage"]: f = randf_range(0.6, 0.8)
		if s == "ranged": f = randf_range(0.9, 1.1) if kind == "archer" else f
		if s == "magic": f = randf_range(0.9, 1.1) if kind == "mage" else f
		if s == "hitpoints": f = 0.9 if kind in ["fighter", "archer", "mage"] else 0.45
		if s in ["woodcutting", "mining", "fishing"]: f = randf_range(0.8, 1.1) if kind == "gatherer" else randf_range(0.3, 0.8)
		if s in ["smithing", "cooking", "firemaking", "crafting"]: f = randf_range(0.8, 1.1) if kind == "maker" else randf_range(0.25, 0.7)
		var lv := clampi(int(base * f + randf_range(-2.0, 2.0)), 10 if s == "hitpoints" else 1, 99)
		m.xp[s] = float(DB.xp_for(lv)) + (0.0 if lv >= DB.TOP else randf() * (DB.xp_for(lv + 1) - DB.xp_for(lv)) * 0.9)
	for sl: String in outfit(m): if randf() < 0.45 + grade * 0.5 or sl == "weapon": m.gear[sl] = outfit(m)[sl]
	return m

## What somebody carries across a moor. It comes from their name, so it is always the same, and nobody has to save it.
static func kit(nm: String) -> Dictionary:
	var h := absi(hash(nm + " kit"))
	var l: Array = []
	if h % 20 < 10: l.append("scarf")
	if h / 20 % 20 < 9: l.append("pack")
	if h / 400 % 20 < 11: l.append("lamp")
	if h / 8000 % 20 < 9: l.append("widehat")
	return {"kit": l, "scarf": SCARVES[h / 160000 % SCARVES.size()], "hat": FELT[h / 1280000 % FELT.size()]}

## The saved form is a short list for each person, about a fifth of the size of the full record.
static func pack() -> Array:
	var l: Array = []
	for m: Dictionary in Game.folk:
		var k: Dictionary = m.look
		var x: Array = []
		for s: String in DB.SKILLS: x.append(int(m.xp[s]))
		l.append([m.name, m.kind, [k.skin, k.hair, k.shirt, k.legs, k.feet, k.style, int(k.beard), k.cape], x, int(m.coins), m.gear, [m.goods.id, int(m.goods.n)], int(m.friend), int(m.kin), int(m.voice), snappedf(m.pace, 0.01), int(m.traded)])
	return l

## People who used to go by something else, for games that were saved then.
const NOW_CALLED := {"Jory": "Jowan", "Pim": "Padrig", "Quill": "Quent", "Kestrel": "Kestra", "Salt n Soot": "Peg Hollis", "Ore Else": "Bartle Stoop", "Ore Not": "Agnes Rook", "Oresome Dan": "Tam Quarrel", "Vein Glory": "Wat Sallow", "Pick Me": "Old Mabbit", "Axe Politely": "Hester Lum", "Log Jammer": "Dob Fallow", "Tree Fella": "Jenny Wether", "Would Cutter": "Crispin Ley", "Leaf Me Be": "Ada Thrup", "Knot Today": "Hal Bracken", "Oakley Dokey": "Ma Teasel", "Yew Again": "Ned Furlong", "Yew n Me": "Isa Whin", "Maple Syd": "Col Barley", "Fish n Chops": "Sukey Marl", "Eel Be Back": "Gib Harrier", "Reel Deal": "Fen Alder", "Net Prophet": "Dorcas Pell", "Bait n Wait": "Rafe Sedge", "Sofishticate": "Lame Watkin", "Lobstar": "Bess Yarrow", "Trout Pout": "Olly Drake", "Herring Aid": "Kit Hawthorn", "Whelk Come": "Ambry Coil", "Clam Jam": "Tib Larkin", "Kelp Wanted": "Joss Heath", "Oar Else": "Nan Culver", "Not A Sailor": "Abel Stile", "Mast Appeal": "Merry Coot", "Gull Able": "Simon Ditch", "Hob42": "Hob Lantern", "Tamsyn88": "Tamsyn Rye", "Jorvik7": "Jorvik Kell", "Moss99": "Moss Ferrier", "Fenrat12": "Perkin Fold", "Kip2001": "Kip Dunnock", "Nell 64": "Nell Tarn", "Dax 3": "Dax Ember", "Old Ned 1": "Noll Ridley", "Bex404": "Bex Harrow", "Wulf77": "Wulf Garth", "Pip300": "Pippa Loam", "Grub5": "Grub Hodge", "Zed Ninety": "Zeb Orchard", "xBramblex": "Bram Tansley", "xXThornXx": "Thorn Avery", "iTinker": "Tinker Jess", "iFish4Fun": "Ferry Moll", "NotAGoblin": "Odo Thatch", "DefNotLost": "Ivy Lost", "AlmostMaxed": "Gil Farthing", "LvlThree": "Mungo Reed", "SwordLater": "Tilda Bray", "NoQuiver": "Cuddy Nock", "OutOfRunes": "Una Motley", "SoldMyAxe": "Hew Coppice", "ForgotFood": "Sal Crockett", "AteMyBait": "Dickon Vole", "WhereIsBank": "Wynn Tarry", "LostAgain": "Lob Hollow", "BrbKettle": "Ketty Sands", "TeaFirst": "Elias Fogg", "JustOneMore": "Mabel Tew", "NapTime": "Rufus Bell", "LateForWork": "Wren Attwood", "MumsLaptop": "Rob Dawdle", "DadSwings": "Phoebe Knapp", "BigSisBea": "Jem Lockett", "Gran Smash": "Gaffer Low", "Nan Of Steel": "Bea Strand", "Twin One": "Gran Oakes", "Twin Two": "Nan Ferrous", "Team Wilf": "Will Pease", "Mild Peril": "Watt Pease", "Minor Injury": "Tess Collier", "Shield Maid": "Mild Percy", "Quiverin": "Ellis Bruise", "Arrow Dynamo": "Maid Marrow", "Fletch Harp": "Quin Arrowby", "Hat Trick": "Fletch Reeve", "Robe Warrior": "Harp Annis", "Staff Room": "Trudy Hatch", "Spell Check": "Robin Weft", "Hex Appeal": "Staffa Lowe", "Vial Habits": "Bella Scrive", "Chive Turkey": "Hex Mallory", "Weed Killer": "Violet Phial", "Beet Boxer": "Chivers Tun", "Ram Raid": "Will Docken", "Ewe Turn": "Beetie Clamp", "Shear Luck": "Rab Tupper", "Moo Point": "Ewan Shaw", "Pie Rat": "Shep Lucken", "Cake Or Dirt": "Marigold Bo", "Scone Alone": "Pie Hannah", "Nail Polish": "Magnus Cake", "Saw Point": "Scone Annie", "Door Jam": "Polly Nayler"}

static func unpack(l: Array) -> Array:
	var o: Array = []
	for q: Array in l:
		var m := {"name": NOW_CALLED.get(q[0], q[0]), "kind": q[1], "look": {"skin": q[2][0], "hair": q[2][1], "shirt": q[2][2], "legs": q[2][3], "feet": q[2][4], "style": q[2][5], "beard": int(q[2][6]) == 1, "cape": q[2][7]}, "xp": {}, "coins": int(q[4]), "gear": q[5], "goods": {"id": q[6][0], "n": int(q[6][1])}, "friend": int(q[7]) == 1, "kin": int(q[8]), "voice": int(q[9]), "pace": float(q[10]), "traded": float(q[11])}
		m.look.merge(kit(m.name))
		for i in DB.SKILLS.size(): m.xp[DB.SKILLS[i]] = float(q[3][i]) if i < q[3].size() else m.xp["thieving"] * 0.6
		o.append(m)
	return o

static func _weighted(d: Dictionary) -> String:
	var t := 0.0
	for k: String in d: t += float(d[k])
	var r := randf() * t
	for k: String in d:
		r -= float(d[k])
		if r <= 0.0: return k
	return d.keys()[-1]

static func lvl(m: Dictionary, s: String) -> int: return DB.level_for(float(m.xp.get(s, 0.0)))

static func combat_level(m: Dictionary) -> int: return Game.renown(func(s: String) -> int: return lvl(m, s))

static func total_level(m: Dictionary) -> int:
	var t := 0
	for s: String in DB.SKILLS: t += lvl(m, s)
	return t

## The best clothes and weapon this person has the levels for: slot to item.
static func outfit(m: Dictionary) -> Dictionary:
	var sets: Array = []
	match m.kind:
		"fighter": for t: String in DB.TIERS: sets.append({"weapon": t + "_sword", "shield": t + "_shield", "head": t + "_helm", "body": t + "_platebody", "legs": t + "_platelegs"})
		"archer":
			for i in 6:
				var h: String = ["leather", "leather", "leather", "wolfhide", "wolfhide", "drakehide"][i]
				sets.append({"weapon": DB.WOODS[i] + "_shortbow", "head": h + "_coif", "body": h + "_body", "legs": h + "_chaps", "hands": h + "_vambraces"})
		"mage": sets = [{"weapon": "staff", "head": "apprentice_hat", "body": "apprentice_robe_top", "legs": "apprentice_robe_bottom"}, {"weapon": "staff_fire", "head": "mystic_hat", "body": "mystic_robe_top", "legs": "mystic_robe_bottom"}]
		_: sets = [{"feet": "leather_boots", "hands": "leather_vambraces"}]
	var best: Dictionary = {}
	for q: Dictionary in sets: for sl: String in q: if _can_wear(m, q[sl]): best[sl] = q[sl]
	return best

static func _can_wear(m: Dictionary, id: String) -> bool:
	for r: String in DB.items[id].equip.req: if lvl(m, r) < int(DB.items[id].equip.req[r]): return false
	return true

## Buys one better piece if they can afford it. Returns what was bought, or "".
static func shop(m: Dictionary) -> String:
	var w := outfit(m)
	for sl: String in w:
		var id: String = w[sl]
		var cost := int(int(DB.items[id].value) * 1.1)
		if m.gear.get(sl, "") != id and int(m.coins) >= cost and (not m.gear.has(sl) or int(DB.items[id].value) > int(DB.items[m.gear[sl]].value)):
			m.coins = int(m.coins) - cost
			m.gear[sl] = id
			return id
	return ""

# ---------------------------------------------------------------- places
## Everywhere somebody can stand to use a place: [tile, object]. Worked out once for each place.
static func spots(id: String) -> Array:
	if _spots.has(id): return _spots[id]
	var s: Dictionary = SITES[id]
	var w: World = Game.world
	var c := at(id)
	var l: Array = []
	var ids: Array = {"chop": [s.get("what", "")], "mine": ["rock_" + s.get("what", "")], "fish": [{"Net": "fish_net", "Lure": "fish_river"}.get(s.get("what", ""), "fish_deep")], "cook": ["range"], "smith": ["anvil"], "smelt": ["furnace"], "bank": ["bank_booth", "bank_chest"], "rune": ["rune_altar"]}.get(s.act, [])
	if ids.is_empty():
		for z in range(c.y - int(s.r), c.y + int(s.r) + 1): for x in range(c.x - int(s.r), c.x + int(s.r) + 1):
			var t := Vector2i(x, z)
			if not w.is_blocked(t) and w.object_at(t) == null and _reach(c, t): l.append([t, null])
	var here: Array = []
	for i: String in ids: here.append_array(w.of(i))
	for o: WorldObject in here:
		if o.dist(c) > int(s.r): continue
		var far := int(o.def.far)
		var near_by: Array = []
		for z in range(o.tile.y - far, o.tile.y + o.size.y + far): for x in range(o.tile.x - far, o.tile.x + o.size.x + far):
			var t := Vector2i(x, z)
			if w.is_blocked(t) or o.dist(t) == 0 or (far == 1 and (not o.beside(t) or w.wall_between(t, o))) or not _reach(c, t): continue
			near_by.append([o.dist(t), t])
		near_by.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		for q: Array in near_by: if q[0] == near_by[0][0]: l.append([q[1], o])
	_spots[id] = l
	return l

static func _reach(a: Vector2i, b: Vector2i) -> bool: return Game.world.paths.same_area(a, b)

## A free place to stand at a site: [tile, object or null].
static func spot(id: String, a: Adventurer) -> Array:
	var used: Dictionary = {}
	for b in out: if b != a: used[b.dest if b.phase == "go" else b.tile] = true
	used[Game.player.tile] = true
	var ok: Array = []
	for q: Array in spots(id):
		if used.has(q[0]) or (q[1] != null and (not is_instance_valid(q[1]) or q[1].depleted)): continue
		ok.append(q)
	if ok.is_empty(): return [at(id), null]
	return ok.pick_random()

## The middle of a place.
static func at(id: String) -> Vector2i: return MapData.deep(SITES[id].at[0], SITES[id].at[1]) if SITES[id].get("deep", false) else Vector2i(SITES[id].at[0], SITES[id].at[1])

## What kind of place a tile is in, for deciding what people say: "deep", the name of an island port, or "isle".
static func region(t: Vector2i) -> String:
	if Game.world._realm(t) > 0: return "deep"
	for q: String in Sea.PORTS: if q != "saltwhistle" and Game.world.paths.same_area(t, Sailing.land(q)): return q
	return "isle"

## Every way between two pieces of land that cannot be walked: [stand here, ticks out of sight, come out here].
## Stairs, ladders and cave mouths come from the map. Ships and coaches come from Sea.PORTS and DB.TRAVEL.
static var _links: Array = []
static func links() -> Array:
	if not _links.is_empty(): return _links
	var w: World = Game.world
	for o: WorldObject in w.objects:
		if not o.data.has("to") or o.data.has("step") or o.data.get("locked", false): continue
		if o.def.options.is_empty() or not o.def.options[0] in ["Climb-up", "Climb-down", "Enter", "Exit", "Go-through"] or o.id in ["cupboard_out", "ladder_shut", "manhole_shut"]: continue
		for d in Paths.STEPS:
			var t := o.tile + d
			if not w.is_blocked(t) and o.beside(t):
				_links.append([t, 1, Vector2i(o.data.to[0], o.data.to[1])])
				break
	for q: String in Sea.PORTS:
		if q == "saltwhistle": continue
		_links.append([Sailing.land("saltwhistle"), 70, Sailing.land(q)])
		_links.append([Sailing.land(q), 70, Sailing.land("saltwhistle")])
	for net: String in DB.TRAVEL:
		var stops: Array = DB.TRAVEL[net].stops.values()
		for a: Dictionary in stops: for b: Dictionary in stops: if a != b: _links.append([Vector2i(a.at[0], a.at[1]), 40, Vector2i(b.at[0], b.at[1])])
	return _links

## The stairs and ships on the way from one tile to another, fewest changes first.
static func legs(a: Vector2i, b: Vector2i) -> Array:
	var ps: Paths = Game.world.paths
	if ps.same_area(a, b): return []
	var goal := ps.area_at(b)
	var seen := {ps.area_at(a): []}
	var open: Array = [ps.area_at(a)]
	while not open.is_empty():
		var c: int = open.pop_front()
		if c == goal: return seen[c].duplicate(true)
		for l: Array in links():
			if ps.area_at(l[0]) != c or seen.has(ps.area_at(l[2])): continue
			seen[ps.area_at(l[2])] = seen[c] + [l]
			open.append(ps.area_at(l[2]))
	return []

static func users(id: String, but: Adventurer = null) -> int:
	var n := 0
	for a in out: if a != but and (a.job == id or a.site == id): n += 1
	return n

static func around(t: Vector2i, r: int) -> int:
	var n := 0
	for a in out: if a.dist(t) <= r: n += 1
	return n

## How many people the player should find close by: about as many as there are things to do there. Fewer when the setting is lower.
static func wanted(t: Vector2i) -> int:
	var n := 0
	for id: String in SITES: if SITES[id].act != "bank" and Vector2(at(id)).distance_to(t) < 28.0: n += 1
	return ceili(clampi(n, 2, 12) * out.size() / 40.0)

static func suits(a: Adventurer, id: String) -> bool: return fits(a.me, id) and users(id, a) < int(SITES[id].cap)

## Has the right levels for a place.
static func fits(m: Dictionary, id: String) -> bool:
	var s: Dictionary = SITES[id]
	if not s.has("low"): return false
	# Places the player has not opened yet stay empty until then.
	if s.has("quest") and not Quest.done(s.quest): return false
	var lv := combat_level(m) if s.act == "fight" else lvl(m, SKILL[s.act])
	return lv >= int(s.low) and lv <= int(s.high) and (not s.has("sea") or lvl(m, "sailing") >= int(Sea.PORTS[s.sea].level))

## Moves somebody nobody can see to a place just out of the player's sight, so nowhere the player walks feels deserted.
static func _fill_up() -> void:
	var pt: Vector2i = Game.player.tile
	if around(pt, 34) >= wanted(pt): return
	var places: Array = []
	for id: String in SITES:
		var s: Dictionary = SITES[id]
		var d := Vector2(at(id)).distance_to(pt)
		if s.has("low") and d > 17.0 and d < 36.0 and region(at(id)) == region(pt): places.append(id)
	places.shuffle()
	var free: Array[Adventurer] = []
	for a in out: if not a.awake and a.phase in ["work", "rest", "go"] and a.dist(pt) > NEAR + 10: free.append(a)
	free.shuffle()
	# On a small island everywhere is in sight, so people arrive by ship and walk up from the jetty.
	var isle := region(pt)
	if not isle in ["isle", "deep"]:
		if randf() < 0.7 or Sailing.land(isle).distance_to(pt) < 5.0: return
		for a in free: for id: String in SITES:
			if SITES[id].get("sea", "") != isle or not suits(a, id): continue
			a.job = id
			a.trips = 0
			a.appear(Sailing.land(isle))
			send(a, id, "work")
			return
		return
	for id: String in places.slice(0, 3): for a in free.slice(0, 8):
		if not suits(a, id): continue
		var q := spot(id, a)
		if Vector2(q[0]).distance_to(pt) < 17.0: break
		a.job = id
		a.site = id
		a.appear(q[0])
		a.aim = q[1]
		a.phase = "work"
		a.bag = randi_range(0, 18)
		begin(a)
		return

## Picks a training place that suits them, and leans towards or away from the player's part of the world to keep it lively but not packed.
static func choose(a: Adventurer) -> String:
	var m := a.me
	var pt: Vector2i = Game.player.tile
	var here := around(pt, 26)
	var want := wanted(pt)
	var pool: Dictionary = {}
	for id: String in SITES:
		if not suits(a, id): continue
		var s: Dictionary = SITES[id]
		var w := float(s.get("w", 1.0)) * (6.0 if s.act in LIKES[m.kind] else 0.7) * pow(0.6, users(id, a))
		if id == a.job: w *= 0.25
		if Vector2(at(id)).distance_to(pt) < 26.0: w *= 3.0 if here < want else (0.3 if here > want + 4 else 1.0)
		pool[id] = w
	return _weighted(pool) if not pool.is_empty() else "course"

static func pick_rest(bank: String) -> String:
	var pool: Dictionary = {}
	for id: String in RESTS.get(bank, []): if users(id) < int(SITES[id].cap): pool[id] = float(SITES[id].w)
	return _weighted(pool) if not pool.is_empty() else "square"

## A little faster in company: one level for each person doing the same work within a few tiles, up to five.
static func company(act: String) -> int:
	var n := 0
	for a in out: if a.awake and a.phase == "work" and SITES[a.site].act == act and a.dist(Game.player.tile) <= 5: n += 1
	return mini(5, n)

# ---------------------------------------------------------------- what they get done
static func tier(level: int) -> int:
	var t := 0
	for i in 6: if level >= [1, 1, 6, 21, 31, 41][i]: t = i
	return t

## How training goes here at their level: skill, XP each time, chance each try, ticks per try and the item made.
static func rate(a: Adventurer) -> Dictionary: return rate_at(a.me, a.site)

static func rate_at(m: Dictionary, id: String) -> Dictionary:
	var s: Dictionary = SITES[id]
	var lv := lvl(m, SKILL.get(s.act, "attack"))
	match s.act:
		"chop":
			var t: Dictionary = DB.TREES[{"pine": "maple", "dead_tree": "tree"}.get(s.what, s.what)]
			return {"skill": "woodcutting", "xp": t.xp, "chance": clampf((lv + tier(lv) * 8 + 25) / (70.0 * float(t.hard)), 0.03, 0.95), "ticks": 4, "item": t.log}
		"mine":
			var r: Dictionary = DB.ROCKS[s.what]
			return {"skill": "mining", "xp": r.xp, "chance": clampf((lv + tier(lv) * 8 + 25) / (70.0 * float(r.hard)), 0.03, 0.95), "ticks": [5, 4, 4, 3, 3, 3][tier(lv)], "item": r.ore}
		"fish":
			for c: Array in DB.FISHING[s.what]["catch"]: if lv >= int(c[1]): return {"skill": "fishing", "xp": c[2], "chance": clampf(0.28 + (lv - int(c[1])) * 0.009, 0.05, 0.85), "ticks": 5, "item": c[0]}
		"cook":
			var best := ["shrimp", 30.0]
			for c: Array in [["trout", 15, 70.0], ["salmon", 25, 90.0], ["tuna", 30, 100.0], ["lobster", 40, 120.0], ["swordfish", 45, 140.0], ["shark", 80, 210.0]]: if lv >= int(c[1]): best = [c[0], c[2]]
			return {"skill": "cooking", "xp": best[1], "chance": clampf(0.6 + lv * 0.006, 0.0, 1.0), "ticks": 4, "item": best[0]}
		"smith", "smelt":
			var t := 0
			for i in 6: if lv >= [1, 15, 30, 50, 70, 85][i]: t = i
			return {"skill": "smithing", "xp": 13.0 * (t + 1) if s.act == "smith" else [6.0, 13.0, 18.0, 32.0, 40.0, 52.0][t], "chance": 1.0, "ticks": 5, "item": DB.TIERS[t] + ("_dagger" if s.act == "smith" else "_bar")}
		"burn":
			var x := 40.0
			for g: String in DB.LOGS: if lv >= int(DB.LOGS[g][0]): x = float(DB.LOGS[g][1])
			return {"skill": "firemaking", "xp": x, "chance": 0.7, "ticks": 5, "item": ""}
		"rune": return {"skill": "runecraft", "xp": float(DB.ALTARS[s.what][1]) * FULL, "chance": 1.0, "ticks": 4, "item": s.what + "_rune"}
		"lap": return {"skill": "agility", "xp": 105.0, "chance": 1.0, "ticks": 60, "item": ""}
	return {"skill": style(m), "xp": 0.0, "chance": 0.0, "ticks": 4, "item": "bones"}

## The combat skill they are training. Fighters keep attack, strength and defence level.
static func style(m: Dictionary) -> String:
	if m.kind == "archer": return "ranged"
	if m.kind == "mage": return "magic"
	var best := "strength"
	for s: String in ["attack", "defence"]: if float(m.xp[s]) < float(m.xp[best]): best = s
	return best

## One hit against something with this defence: 0 is a miss.
static func hit(m: Dictionary, dfn: int) -> int:
	var st := style(m)
	var acc := st if st in ["ranged", "magic"] else "attack"
	var add := 0
	var pow_add := 0
	for sl: String in m.gear:
		var b: Dictionary = DB.items[m.gear[sl]].equip.bonus
		add += int(b.get({"ranged": "atk_ranged", "magic": "atk_magic"}.get(acc, "atk_melee"), 0))
		pow_add += int(b.get("str", 0))
	if randf() > Combat.hit_chance((lvl(m, acc) + 9) * (add + 64), (dfn + 9) * 64): return 0
	var top := int(((lvl(m, "strength" if acc == "attack" else acc) + 9) * ((pow_add if acc == "attack" else add) + 64) + 320) / 640.0)
	return randi_range(1, maxi(1, top))

static func gain(a: Adventurer, s: String, x: float) -> void:
	var m := a.me
	var was := lvl(m, s)
	m.xp[s] = minf(200000000.0, float(m.xp.get(s, 0.0)) + x * float(m.pace))
	var now := lvl(m, s)
	if now <= was: return
	if not a.awake: return
	Game.world.burst(a.position + Vector3(0, 2.2, 0), Color(DB.SKILL_COL[s]).lightened(0.3), 30)
	var v := {"skill": s, "level": now}
	if a.dist(Game.player.tile) <= EARSHOT and (now % 5 == 0 or randf() < 0.45):
		speak(a, "level", v)
		_reply(a, "grats", {"name": a.me.name}, 2)

## Success at work, n times over.
static func got(a: Adventurer, n: int) -> void:
	if n <= 0: return
	var r := rate(a)
	gain(a, r.skill, float(r.xp) * n)
	a.bag = mini(FULL, a.bag + n)

## Progress for somebody nobody can see.
static func progress(a: Adventurer, ticks: int) -> void:
	var s: Dictionary = SITES[a.site]
	if s.act == "fight":
		var d: Dictionary = DB.NPCS[s.what]
		var dmg := 0
		if a.dist(Game.player.tile) > NEAR: for i in int(ticks / 4.0 + randf()): dmg += hit(a.me, int(d.def))
		a.fight_xp(dmg)
		a.damage += dmg
		while a.damage >= int(d.hp): a.damage -= int(d.hp); a.bag = mini(FULL, a.bag + 1)
		return
	var r := rate(a)
	got(a, int(ticks * float(r.chance) / float(r.ticks) + randf()))

## Sells the bag, and perhaps buys something better to wear.
static func banked(a: Adventurer) -> void:
	var m := a.me
	var s: Dictionary = SITES.get(a.job, {})
	if a.bag > 0 and s.has("low"):
		var was := a.site
		a.site = a.job
		var r := rate(a)
		a.site = was
		if r.item != "" and r.item != "bones":
			m.goods = {"id": r.item, "n": mini(60, a.bag + (int(m.goods.n) if m.goods.id == r.item else 0))}
			m.coins = int(m.coins) + int(a.bag * int(DB.items[r.item].value) * (0.7 if s.act in ["chop", "mine", "fish"] else 0.25))
		elif s.act == "fight": m.coins = int(m.coins) + a.bag * int(DB.NPCS[s.what].level) * 2
	a.bag = 0
	var id := shop(m)
	if id != "":
		a.dress()
		if a.awake and int(DB.items[id].value) >= 200: later(randi_range(2, 5), a, func() -> void: speak(a, "gear", {"item": Count.thing(id)}))

# ---------------------------------------------------------------- deciding what to do
static func begin(a: Adventurer) -> void:
	var now := Game.ticks
	match a.phase:
		"work":
			var act: String = SITES[a.site].act
			a.until = now + {"lap": randi_range(200, 420), "rune": 12, "burn": 80}.get(act, randi_range(260, 640))
			if act in ["cook", "smith", "smelt"]: a.bag = 0
			a.stage = 0
		"bank": a.until = now + randi_range(5, 14)
		"rest": a.until = now + randi_range(50, 260)
	a.settle()

## Finished here: off to the bank with a full bag, or straight on to the next thing.
static func leave(a: Adventurer) -> void:
	var s: Dictionary = SITES[a.site]
	a.trips += 1
	if s.get("bank", "") == "" or a.bag == 0: decide(a); return
	if a.awake and randf() < 0.35: speak(a, "full")
	send(a, "bank_" + s.bank, "bank")

static func decide(a: Adventurer) -> void:
	var was := a.phase
	if was == "bank": banked(a)
	var near_player: bool = a.awake and a.dist(Game.player.tile) <= EARSHOT
	# Time to log off. Friends never do while the player is about, and nobody vanishes in the middle of anything.
	if Game.ticks > a.leaves and was in ["rest", "bank"] and not a.me.friend and Game.folk.size() > out.size():
		if near_player: speak(a, "bye" if randf() < 0.6 else "bye_real")
		a.phase = "off"
		a.until = Game.ticks + (6 if near_player else 0)
		return
	var bank: String = String(a.site).trim_prefix("bank_") if was == "bank" else ""
	if bank != "" and RESTS.has(bank) and randf() < (0.55 if bank == "town" else 0.3):
		send(a, pick_rest(bank), "rest")
		return
	if a.job == "" or a.trips >= a.stay:
		a.job = choose(a)
		a.trips = 0
		a.stay = randi_range(1, 4)
	send(a, a.job, "work")

static func send(a: Adventurer, id: String, ph: String) -> void:
	var q := spot(id, a)
	a.site = id
	a.aim = q[1]
	a.set_out(q[0], ph)

# ---------------------------------------------------------------- every tick
static func tick() -> void:
	if out.is_empty(): return
	var here: Vector2i = Game.player.tile
	paths = PATHS
	var wakes := WAKES
	for a: Adventurer in out.duplicate():
		if a.phase == "off":
			if Game.ticks >= a.until: _swap(a)
			continue
		var d := a.dist(here)
		if a.awake and d > NEAR + 5 and a.phase != "team": a.sleep()
		elif not a.awake and d <= NEAR and wakes > 0 and a.phase != "hop":
			wakes -= 1
			a.wake()
		if a.awake: a.tick()
		elif (Game.ticks + a.turn) % 5 == 0: a.far(5)
	if Game.ticks % 12 == 0: _fill_up()
	_talk()
	if not race.is_empty(): _race()

## Somebody goes home and somebody else turns up, so the faces change.
static func _swap(a: Adventurer) -> void:
	var busy: Dictionary = {}
	for b in out: busy[b.me.name] = true
	remove(a)
	var free: Array = Game.folk.filter(func(m: Dictionary) -> bool: return not busy.has(m.name))
	if not free.is_empty(): join(free.pick_random(), true)

## Does something for somebody in a few ticks. Forgotten if they leave first.
static func later(n: int, who: Adventurer, fn: Callable) -> void: queue.append([Game.ticks + n, who, fn])

# ---------------------------------------------------------------- talking
## Fills in a line. The lines heard longest ago are used first, so nothing repeats for a long while.
static func text(a: Adventurer, topic: String, v := {}) -> String:
	var l: Array = data.lines[topic].duplicate()
	l.shuffle()
	l.sort_custom(func(x: String, y: String) -> bool: return int(heard.get(x, -1)) < int(heard.get(y, -1)))
	var s: String = l[randi() % maxi(1, l.size() / 3)]
	heard[s] = Game.ticks
	return _fill(a, s, v)

static func _fill(a: Adventurer, s: String, v: Dictionary) -> String:
	var m := a.me
	# People talk differently: plainly, trailing off, after a think, or loudly.
	match int(m.voice):
		1: s = s.trim_suffix(".") + ("..." if s.ends_with(".") else "")
		2: s = "Mm. " + s if s.length() < 60 and s.ends_with(".") else s
		3: s = s.trim_suffix(".") + ("!" if not s[-1] in ["!", "?"] else "")
	var sk: String = v.get("skill", SKILL.get(SITES.get(a.job, {}).get("act", ""), style(m)))
	var lv := int(v.get("level", lvl(m, sk)))
	var goal := mini(DB.TOP, (lv / 10 + 1) * 10)
	var all := {"you": Game.player_name, "skill": sk, "level": lv, "goal": goal, "left": "one level" if goal - lv == 1 else "%d levels" % (goal - lv)}
	all.merge(v, true)
	all.skill = DB.skill_name(String(all.skill).to_lower()).to_lower()
	for k: String in all: s = s.replace("{%s}" % k, str(all[k]))
	return s[0].to_upper() + s.substr(1)

static func speak(a: Adventurer, topic: String, v := {}) -> void: utter(a, text(a, topic, v))

static func utter(a: Adventurer, s: String) -> void:
	if not is_instance_valid(a) or not a.awake or Game.crowd_chat == "Off": return
	a.say(s, 2.6 + s.length() * 0.045)
	a.said = Game.ticks
	# With real people in the room, only they are written down. The rest still talk out loud.
	if a.dist(Game.player.tile) <= EARSHOT and Game.world.friends.is_empty(): Game.say("%s: %s" % [a.me.name, s], Color("#1c1ca8"))

## People close enough to be heard, who have not spoken for a while.
static func hearers(gap := 45) -> Array[Adventurer]:
	var l: Array[Adventurer] = []
	for a in out: if a.awake and a.visible and Game.ticks - a.said > gap and a.dist(Game.player.tile) <= EARSHOT: l.append(a)
	return l

static func _reply(to: Adventurer, topic: String, v: Dictionary, most: int) -> void:
	var l := hearers(12)
	l.erase(to)
	l.shuffle()
	for i in mini(l.size(), randi_range(0, most)):
		var b := l[i]
		later(randi_range(2, 4) + i * 3, b, func() -> void: speak(b, topic, v))

## People nearby notice something the player did.
static func react(topic: String, v := {}, most := 3) -> void:
	if out.is_empty(): return
	var l := hearers(6)
	l.shuffle()
	for i in mini(l.size(), randi_range(1, most)):
		var b := l[i]
		later(randi_range(2, 4) + i * 3, b, func() -> void: speak(b, topic, v))

## A new player gains levels all the time, so only every tenth level is always noticed.
static func _cheer(s: String, l: int) -> void:
	if l < 5 or (l % 10 != 0 and Game.ticks < next_cheer): return
	next_cheer = Game.ticks + 250
	react("you_level", {"skill": s, "level": l})

static var _admired: Dictionary = {}
static func _admire() -> void:
	for sl: String in Game.equip:
		var id: String = Game.equip[sl].id
		if int(DB.items[id].value) >= 1000 and not _admired.has(id):
			_admired[id] = true
			react("you_gear", {"item": Count.thing(id)}, 2)
			return

static func topic_for(a: Adventurer) -> String:
	if a.phase in ["go", "hop", "off", "team", "race"]: return ""
	var r := region(a.tile)
	if r != "isle" and randf() < 0.5: return {"deep": "depths"}.get(r, r)
	if a.phase == "bank": return "bank"
	var s: Dictionary = SITES[a.site]
	if a.phase == "rest":
		if s.say == "square" and randf() < 0.3: return "rumour"
		return s.say
	return {"smelt": "smith"}.get(s.act, s.act)

static func _talk() -> void:
	var now := Game.ticks
	for q: Array in queue.duplicate():
		if q[0] > now: continue
		queue.erase(q)
		q[2].call()
	var p: Player = Game.player
	if Game.big_news >= 0 and now > Game.big_news + 40 and hearers(0).size() >= 3:
		Game.big_news = -1
		react("you_boss")
	still = still + 1 if p.path.is_empty() and p.target == null and not p.activity.is_valid() else 0
	if Game.crowd_chat == "Off" or now < next_talk: return
	var l := hearers()
	next_talk = now + randi_range(12, 26) + (24 if l.size() < 3 else 0) + (40 if Game.crowd_chat == "Quiet" else 0)
	if l.is_empty(): return
	var a: Adventurer = l.pick_random()
	# Somebody the player has not met for a while may say hello, but never a chorus of them.
	if now > next_greet and a.dist(p.tile) <= 5 and now - a.met > 4000 and (a.me.friend or randf() < 0.3):
		next_greet = now + 150
		a.met = now
		a.glance(p)
		speak(a, "greet_friend" if a.me.friend else "greet")
		return
	if still > 220 and a.dist(p.tile) <= 6:
		still = -1500
		speak(a, "you_idle")
		return
	var t := topic_for(a)
	if t == "": return
	# Two people standing close together may have a chat.
	if a.phase in ["rest", "bank"] and randf() < 0.45:
		for b in l:
			if b != a and b.phase in ["rest", "bank"] and b.dist(a.tile) <= 5:
				chat(a, b)
				return
	var v: Dictionary = {}
	if t == "market":
		var g := goods(a)
		v = {"item": Count.thing(g.id), "price": Exchange.guide_price(g.id)}
	speak(a, t, v)

## A short conversation between two adventurers.
static func chat(a: Adventurer, b: Adventurer) -> void:
	var l: Array = data.pairs.duplicate()
	l.shuffle()
	l.sort_custom(func(x: Array, y: Array) -> bool: return int(heard.get(x[0], -1)) < int(heard.get(y[0], -1)))
	var c: Array = l[randi() % (l.size() / 3)]
	heard[c[0]] = Game.ticks
	a.glance(b)
	b.glance(a)
	var t := 0
	for i in c.size():
		var who := a if i % 2 == 0 else b
		if i == 0: utter(a, _fill(a, c[0], {}))
		else: later(t, who, func() -> void: if who.phase in ["rest", "bank"]: utter(who, _fill(who, c[i], {})))
		t += 4 + String(c[i]).length() / 12
	next_talk = maxi(next_talk, Game.ticks + t + 10)

# ---------------------------------------------------------------- helping the player
## Where to train: a real place that suits the player's level.
static func tip(skill: String) -> String:
	var l: Array = data.tips.get({"strength": "attack", "defence": "attack", "hitpoints": "attack"}.get(skill, skill), [])
	var s := ""
	for q: Array in l: if Game.lvl(skill) >= int(q[0]): s = q[1]
	return s

## What somebody has to sell. New arrivals carry a little of what they usually gather.
static func goods(a: Adventurer) -> Dictionary:
	var g: Dictionary = a.me.goods
	if g.id != "" and int(g.n) > 0: return g
	return {"id": {"fighter": "bones", "archer": "feather", "mage": "air_rune", "gatherer": "normal_logs", "maker": "bronze_bar"}[a.me.kind], "n": 0}

## An offer to the player: sells what they gathered a little under the guide price, or buys what they need a little over it.
static func offer(a: Adventurer) -> Dictionary:
	var m := a.me
	if Game.clock - float(m.traded) < 480.0: return {}
	var g: Dictionary = m.goods
	var needs: Array = {"fighter": ["bread", "trout", "lobster"], "archer": ["feather", "normal_logs", "iron_arrow"], "mage": ["rune_essence", "mind_rune", "chaos_rune"], "gatherer": ["bread", "shrimp", "rope"], "maker": ["iron_ore", "coal", "oak_logs", "raw_trout"]}[m.kind]
	for id: String in needs:
		var n := mini(Game.count(id), mini(28 if not DB.stackable(id) else 100, int(m.coins) / maxi(1, Exchange.guide_price(id))))
		if n > 0: return {"buy": true, "id": id, "n": n, "price": maxi(1, ceili(Exchange.sell_price(id) * 1.06))}
	if g.id != "" and int(g.n) >= 3: return {"buy": false, "id": g.id, "n": mini(28, int(g.n)), "price": maxi(1, int(Exchange.guide_price(g.id) * 0.94))}
	return {}

## Carries out an offer. n may be smaller than was offered.
static func deal(a: Adventurer, o: Dictionary, n: int) -> bool:
	var m := a.me
	n = mini(n, int(o.n))
	if n <= 0: return false
	if o.buy:
		if not Game.remove_item(o.id, n): return false
		Game.give("coins", n * int(o.price))
		m.coins = maxi(0, int(m.coins) - n * int(o.price))
	else:
		if not Game.can_hold(o.id, n if not DB.stackable(o.id) else 1): Game.no_room("There isn't enough room in your satchel."); return false
		if not Game.remove_item("coins", n * int(o.price)): Game.say("You don't have enough coins."); return false
		Game.give(o.id, n)
		m.coins = int(m.coins) + n * int(o.price)
		m.goods = {"id": o.id, "n": int(m.goods.n) - n}
	m.traded = Game.clock
	m.kin = int(m.kin) + 1
	Sfx.play("coins", 0.6)
	return true

static func team() -> Array[Adventurer]:
	var l: Array[Adventurer] = []
	for a in out: if a.phase == "team": l.append(a)
	return l

## A team mate standing close enough for a boss to turn on.
static func mate(n: Npc) -> Adventurer:
	for a in out: if a.phase == "team" and a.dist(n.tile) <= 3: return a
	return null

static func can_team(a: Adventurer) -> bool:
	return team().size() < 2 and combat_level(a.me) >= Game.combat_level() * 0.55 and a.phase != "race" and (a.me.kind in ["fighter", "archer", "mage"] or a.me.friend)

# ---------------------------------------------------------------- racing
const STAKE := 100

static func course() -> Array:
	if _course.is_empty():
		_course = Game.world.objects.filter(func(o: WorldObject) -> bool: return o.id.begins_with("ag_") and o.data.has("step"))
		_course.sort_custom(func(a: WorldObject, b: WorldObject) -> bool: return int(a.data.step) < int(b.data.step))
	return _course

static func challenge(a: Adventurer) -> void:
	race = {"who": a, "state": "meet", "t": Game.ticks + 200, "laps": 0}
	a.job = "course"
	a.site = "course"
	a.aim = null
	a.set_out(Vector2i(101, 58), "race")

static func _race() -> void:
	var a: Adventurer = race.who
	var now := Game.ticks
	match race.state:
		"meet":
			if a.phase == "race" and course()[0].dist(Game.player.tile) <= 3:
				race.state = "count"
				race.t = now
				a.glance(Game.player)
			elif now > int(race.t): end_race("Your race with %s is off. Nobody was at the start." % a.me.name)
		"count":
			var k := now - int(race.t)
			if k % 2 == 0 and k < 8: utter(a, ["Three...", "Two...", "One...", "Go!"][k / 2])
			if k == 6:
				race.state = "run"
				race.laps = Game.laps
				Rounds.reset()
				a.stage = 0
				a.cool = 2
				Game.say("One full lap, in any order you like. Go!", Color("#7f0000"))
		"run":
			if Game.laps > int(race.laps):
				Game.give("coins", STAKE)
				Game.add_xp("agility", 60.0)
				a.me.coins = maxi(0, int(a.me.coins) - STAKE)
				a.me.kin = int(a.me.kin) + 1
				speak(a, "race_lost")
				end_race("You win the race! You're paid %d coins." % STAKE)
			elif a.stage >= 6:
				Game.remove_item("coins", mini(STAKE, Game.count("coins")))
				a.me.coins = int(a.me.coins) + STAKE
				speak(a, "race_won")
				end_race("%s wins the race. You pay up." % a.me.name)
			elif now - int(race.t) > 400: end_race("You both lose interest in the race.")

static func end_race(msg: String) -> void:
	var a: Adventurer = race.get("who")
	race = {}
	Game.say(msg, Color("#7f0000"))
	if is_instance_valid(a) and a.phase == "race":
		a.phase = "work"
		begin(a)

# ---------------------------------------------------------------- rankings
## Everybody in order, the player included: [place, name, level, xp, is the player].
static func rankings(skill: String) -> Array:
	var l: Array = []
	for m: Dictionary in Game.folk: l.append([m.name, total_level(m) if skill == "" else lvl(m, skill), _xp_of(m.xp, skill), false])
	l.append([Game.player_name, Game.total_level() if skill == "" else Game.lvl(skill), _xp_of(Game.xp, skill), true])
	l.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1] if a[1] != b[1] else a[2] > b[2])
	for i in l.size(): l[i].push_front(i + 1)
	return l

static func _xp_of(x: Dictionary, skill: String) -> float:
	if skill != "": return float(x.get(skill, 0.0))
	var t := 0.0
	for s: String in x: t += float(x[s])
	return t
