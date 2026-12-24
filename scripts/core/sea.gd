class_name Sea
extends RefCounted
## Everything on the water: sea zones, ports, charting spots, wrecks, races and boat parts.
## Edit the lists to add more, or give a pack a "SEA" table with the same names. MapData puts the objects in the world from here.

## name, Sailing level, area (x, z, width, height), where its name goes on the chart, colour of the name. The first area that fits is used, and the last one is everywhere else.
static var ZONES := [["Cinder Sea", 55, [128, 0, 64, 72], [160, 57], "#ff9a70"], ["Frozen Reach", 35, [192, 0, 64, 72], [224, 69], "#cfeaff"], ["Palm Strait", 15, [172, 72, 84, 56], [226, 78], "#9aebc0"], ["Saltwhistle Sound", 1, [0, 0, 256, 128], [152, 79], "#a8d0ff"]]

## berth: where the boat waits. land: where you step off. moor and board: the mooring post and the task board.
static var PORTS := {
	"saltwhistle": {"name": "Saltwhistle Docks", "level": 1, "berth": [75, 117], "land": [70, 116], "moor": [71, 117], "board": [67, 109]},
	"gull": {"name": "Gull Rock", "level": 1, "berth": [128, 104], "land": [133, 104], "moor": [132, 105], "board": [143, 102]},
	"coconut": {"name": "Coconut Key", "level": 15, "berth": [173, 108], "land": [178, 108], "moor": [177, 109], "board": [187, 106]},
	"frost": {"name": "Frostholm", "level": 35, "berth": [221, 59], "land": [221, 54], "moor": [222, 55], "board": [223, 45]},
	"cinder": {"name": "Cinder Isle", "level": 55, "berth": [164, 51], "land": [164, 46], "moor": [165, 47], "board": [166, 37]}}

## Goods each port asks for: item, amount.
static var WANTS := {
	"saltwhistle": [["coconut", 6], ["lobster", 5], ["rope", 2], ["badger_fur", 2], ["ferret", 2]],
	"gull": [["normal_plank", 5], ["shrimp", 8], ["bread", 5], ["nails", 25], ["normal_logs", 8]],
	"coconut": [["oak_plank", 5], ["cloth", 2], ["trout", 8], ["iron_bar", 4], ["bird_snare", 3]],
	"frost": [["willow_logs", 10], ["coal", 10], ["bread", 10], ["tuna", 8], ["willow_plank", 5]],
	"cinder": [["bucket_water", 8], ["maple_plank", 5], ["lobster", 8], ["steel_bar", 5], ["coconut", 10]]}

## Charting spots: id, x, z, what you find.
static var CHARTS := [
	["channel", 112, 122, "You sound the channel. It's deep enough for any ship."], ["kelp", 131, 113, "A forest of kelp sways far below."], ["dolphins", 146, 122, "Dolphins! They play around your bow."], ["bell_reef", 126, 82, "A reef rings like a bell when the swell passes over it."], ["whale_road", 124, 44, "A whale's back rolls slowly out of the water."], ["west_bank", 34, 123, "A sandbank, right where nobody would expect one."], ["singing_stack", 158, 82, "The wind sings through a hole in the rock."],
	["blue_hole", 181, 88, "The sea turns from green to deepest blue."], ["turtle_bay", 200, 124, "Turtles come here to doze in the sun."], ["glass_shallows", 226, 98, "You can count every shell on the bottom."], ["old_anchor", 246, 80, "A giant anchor stands upright in the sand."], ["pearl_beds", 244, 118, "Oysters as far as you can see."],
	["ice_gate", 200, 64, "Two bergs lean together to make a gate."], ["narwhals", 249, 60, "Horns break the surface, then sink away."], ["lost_beacon", 246, 12, "A beacon stands on the ice. Its lamp is still warm."], ["north_star", 204, 8, "The compass needle spins, then settles."],
	["boiling_patch", 182, 64, "The water here is hot enough to cook with."], ["glass_beach", 146, 40, "Black glass glitters under the waves."], ["smoke_vents", 184, 26, "Smoke bubbles up from the sea bed."], ["edge_of_map", 152, 6, "Here the old maps say only: TURN BACK."]]

## Wrecks: level, XP and speed. spots are x, z.
static var WRECKS := {
	"small": {"level": 15, "xp": 18.0, "hard": 1.0, "spots": [[140, 80], [127, 66], [129, 30]]},
	"merchant": {"level": 30, "xp": 50.0, "hard": 1.6, "spots": [[186, 80], [216, 86], [232, 122]]},
	"frozen": {"level": 50, "xp": 100.0, "hard": 2.4, "spots": [[198, 24], [247, 48], [236, 8]]},
	"royal": {"level": 70, "xp": 170.0, "hard": 3.4, "spots": [[138, 22], [186, 12], [180, 50]]}}

## Buoy races. times are gold, silver and bronze, in seconds.
static var RACES := {
	"sound": {"name": "Gull Rock Run", "level": 5, "start": [129, 118], "buoys": [[140, 121], [154, 119], [167, 110], [167, 96], [152, 88], [136, 90], [127, 98], [129, 114]], "times": [38, 52, 75], "xp": [150.0, 110.0, 75.0], "coins": [250, 150, 75]},
	"ice": {"name": "Frostholm Circuit", "level": 45, "start": [199, 44], "buoys": [[201, 28], [210, 15], [226, 13], [243, 20], [247, 38], [240, 56], [224, 64], [207, 58], [199, 48]], "times": [34, 44, 62], "xp": [800.0, 600.0, 420.0], "coins": [1500, 900, 500]}}

## Boat parts. speed is tiles per tick. build is the Construction level needed.
const HULLS := [{},
	{"name": "Raft", "model": "boat_raft", "level": 1, "build": 1, "speed": 1.5, "cargo": 1, "deck": 0.36, "at": 0.55, "mast": 0.0, "hook": [-0.8, 0.4], "needs": {}, "coins": 0},
	{"name": "Skiff", "model": "boat_skiff", "level": 15, "build": 10, "speed": 1.9, "cargo": 2, "deck": 0.36, "at": 0.95, "hook": [-0.6, 0.3], "needs": {"oak_plank": 8, "nails": 20, "cloth": 2, "rope": 2}, "coins": 500},
	{"name": "Cutter", "model": "boat_cutter", "level": 40, "build": 35, "speed": 2.3, "cargo": 3, "deck": 0.47, "at": 2.15, "hook": [-0.8, 0.3], "needs": {"maple_plank": 12, "nails": 60, "cloth": 4, "steel_bar": 4}, "coins": 5000},
	{"name": "Brig", "model": "boat_brig", "level": 65, "build": 55, "speed": 2.8, "cargo": 5, "deck": 0.6, "at": 2.35, "hook": [-1.05, 0.9], "needs": {"yew_plank": 16, "nails": 120, "cloth": 4, "cobalt_bar": 5}, "coins": 25000}]
const SAILS := [{}, {"name": "Canvas sail", "level": 1, "col": "#e9dfc4", "speed": 0.0, "needs": {}, "coins": 0},
	{"name": "Woven sail", "level": 22, "col": "#4f8fc0", "speed": 0.3, "needs": {"cloth": 4, "rope": 2}, "coins": 750},
	{"name": "Silk sail", "level": 50, "col": "#b03a3a", "speed": 0.6, "needs": {"cloth": 4, "silk": 8, "rope": 4}, "coins": 6000}]
const HOOKS := [{}, {"name": "Iron salvage hook", "level": 15, "power": 0, "needs": {"iron_bar": 2, "oak_plank": 1, "rope": 1}, "coins": 100},
	{"name": "Steel salvage hook", "level": 38, "power": 14, "needs": {"steel_bar": 4, "maple_plank": 1, "rope": 2}, "coins": 1000},
	{"name": "Dusksteel salvage hook", "level": 62, "power": 30, "needs": {"cobalt_bar": 4, "yew_plank": 1, "rope": 3}, "coins": 6000}]

## What is inside salvage: item, min, max, weight.
static var SALVAGE := {
	"small": [["coins", 10, 60, 30], ["nails", 5, 20, 20], ["normal_plank", 1, 2, 18], ["rope", 1, 1, 10], ["bronze_bar", 1, 1, 8], ["raw_sardine", 1, 3, 10], ["cloth", 1, 1, 4]],
	"merchant": [["coins", 60, 240, 30], ["oak_plank", 1, 3, 16], ["silk", 1, 1, 12], ["cloth", 1, 1, 12], ["iron_bar", 1, 2, 12], ["nails", 15, 40, 12], ["uncut_sapphire", 1, 1, 5], ["law_rune", 1, 3, 5]],
	"frozen": [["coins", 150, 600, 30], ["maple_plank", 1, 3, 16], ["steel_bar", 1, 3, 14], ["raw_tuna", 2, 5, 12], ["uncut_emerald", 1, 1, 6], ["death_rune", 2, 6, 10], ["cobalt_bar", 1, 1, 6], ["frostbloom_seed", 1, 1, 4]],
	"royal": [["coins", 500, 1800, 30], ["yew_plank", 1, 3, 14], ["cobalt_bar", 1, 2, 14], ["uncut_ruby", 1, 1, 9], ["uncut_diamond", 1, 1, 5], ["verdite_bar", 1, 1, 6], ["elder_plank", 1, 2, 8], ["sunsteel_bar", 1, 1, 1], ["verdite_helm", 1, 1, 2]]}

## Adds a pack's ports, seas, charts, wrecks and races.
static func add(t: Dictionary) -> void:
	ZONES = t.get("ZONES", []) + ZONES
	CHARTS.append_array(t.get("CHARTS", []))
	PORTS.merge(t.get("PORTS", {}))
	WANTS.merge(t.get("WANTS", {}))
	WRECKS.merge(t.get("WRECKS", {}))
	RACES.merge(t.get("RACES", {}))
	SALVAGE.merge(t.get("SALVAGE", {}))

static func zone(x: int, z: int) -> Array:
	for q: Array in ZONES: if x >= q[2][0] and z >= q[2][1] and x < q[2][0] + q[2][2] and z < q[2][1] + q[2][3]: return q
	return ZONES[-1]

static func chart_xp(level: int) -> float: return 70.0 + level * 14.0
static func distance(a: String, b: String) -> float: return Vector2(PORTS[a].berth[0], PORTS[a].berth[1]).distance_to(Vector2(PORTS[b].berth[0], PORTS[b].berth[1]))
