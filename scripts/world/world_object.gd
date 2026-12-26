class_name WorldObject
extends Entity
## Trees, rocks, furnaces, altars and other scenery you can use.

## Every kind of object. Content packs add to this through their OBJECTS table.
## model, opt: options, ex: examine text, size, h: height for clicking, free: can be walked over, station: what can be made there,
## stump: model when used up, as: which tree it counts as, far: how close you must be, flicker, sea.
static var DEFS := {
	"tree": {"name": "Tree", "model": "tree_normal", "opt": ["Chop down"], "ex": "Someone has carved two initials in it, and crossed one out.", "stump": "stump_small"}, "oak": {"name": "Oak", "model": "tree_oak", "opt": ["Chop down"], "ex": "Older than the chapel, and in better repair.", "stump": "stump_big"},
	"willow": {"name": "Willow", "model": "tree_willow", "opt": ["Chop down"], "ex": "Its leaves hang like unspooled thread.", "stump": "stump_big"}, "maple": {"name": "Maple tree", "model": "tree_maple", "opt": ["Chop down"], "ex": "Red all year. Nobody can say why.", "stump": "stump_big"},
	"yew": {"name": "Yew", "model": "tree_yew", "opt": ["Chop down"], "ex": "Dark, slow and very patient.", "stump": "stump_big"}, "elder": {"name": "Elder tree", "model": "tree_elder", "opt": ["Chop down"], "ex": "It lights itself, a little, after dark.", "stump": "stump_big"},
	"dead_tree": {"name": "Dead tree", "model": "tree_dead", "opt": ["Chop down"], "ex": "The last storm finished it off.", "stump": "stump_small", "as": "tree"},
	"fish_net": {"name": "Ripples", "model": "", "opt": ["Net", "Bait"], "ex": "Something breaks the surface, then thinks better of it.", "far": 3, "h": 0.6}, "fish_river": {"name": "Quick water", "model": "", "opt": ["Lure", "Bait"], "ex": "Something breaks the surface, then thinks better of it.", "far": 3, "h": 0.6}, "fish_deep": {"name": "Deep water", "model": "", "opt": ["Cage", "Harpoon"], "ex": "Something large goes by underneath.", "far": 3, "h": 0.6},
	"bank_booth": {"name": "Left Luggage counter", "model": "bank_booth", "opt": ["Bank"], "ex": "Worn smooth by a thousand elbows.", "h": 1.2}, "bank_chest": {"name": "Left Luggage trunk", "model": "bank_chest", "opt": ["Bank"], "ex": "Connected to the Left Luggage in Hearthmoor, somehow.", "h": 0.9},
	"exchange": {"name": "The Pegboard", "model": "exchange_desk", "opt": ["Exchange"], "ex": "Notes, on pegs: what people want, and what they'd be glad to see the back of.", "size": [2, 1], "h": 1.2},
	"furnace": {"name": "Furnace", "model": "furnace", "opt": ["Smelt"], "ex": "It hasn't gone out in forty years.", "size": [2, 2], "h": 2.2, "station": "furnace"}, "anvil": {"name": "Anvil", "model": "anvil", "opt": ["Smith"], "ex": "It's been hit every day for sixty years, and it's never said a word.", "h": 0.8, "station": "anvil"}, "range": {"name": "Cooking range", "model": "range", "opt": ["Cook"], "ex": "Warm, black and always hungry.", "h": 1.3, "station": "range"},
	"campfire": {"name": "Campfire", "model": "fire", "opt": ["Cook", "Stoke"], "ex": "Somebody left it going. That's either kind or careless.", "h": 0.8, "station": "fire", "flicker": true}, "fire": {"name": "Fire", "model": "fire", "opt": ["Cook", "Stoke"], "ex": "Warm at the front, cold at the back, like all of them.", "h": 0.8, "station": "fire", "flicker": true, "free": true},
	"spinning_wheel": {"name": "Spinning wheel", "model": "spinning_wheel", "opt": ["Spin"], "ex": "Wool and flax go in as a muddle, and come out as thread.", "h": 1.2, "station": "spinning_wheel"}, "tanning_rack": {"name": "Tanning rack", "model": "tanning_rack", "opt": ["Tan"], "ex": "Hesk stretches the hides out on it. Stand on this side of the wind.", "h": 1.3}, "millstone": {"name": "Millstone", "model": "millstone", "opt": ["Grind"], "ex": "Wheat goes in at the top, and flour comes out at the bottom. Bring a pot.", "h": 0.9, "station": "millstone"},
	"little_grave": {"name": "Grave", "model": "little_grave", "opt": ["Read-marker"], "ex": "Somebody took some trouble over it.", "h": 0.6, "free": true},
	"altar": {"name": "Altar", "model": "altar", "opt": ["Pray-at"], "ex": "Candles, and somewhere to sit. Yours will burn again if you stay a minute.", "size": [2, 1], "h": 1.3}, "well": {"name": "Well", "model": "well", "opt": ["Fill"], "ex": "You drop a stone in, and you never do hear it land.", "h": 1.8}, "fountain": {"name": "Fountain", "model": "fountain", "opt": ["Fill"], "ex": "Cold, clear and full of other people's wishes.", "size": [3, 3], "h": 1.0},
	"wheat": {"name": "Wheat", "model": "wheat_plant", "opt": ["Pick"], "ex": "It's ready. It's been ready since Tuesday.", "h": 0.9, "free": true}, "flax": {"name": "Flax", "model": "flax_plant", "opt": ["Pick"], "ex": "Blue flowers on the outside, and string on the inside.", "h": 0.7, "free": true},
	"patch": {"name": "Garden bed", "model": "patch_weeds", "opt": ["Rake"], "ex": "It was a bed. Now it's a garden bed. Somebody is still very pleased with that.", "size": [2, 2], "h": 0.7, "scale": 2.0}, "compost_bin": {"name": "Compost bin", "model": "compost_bin", "opt": ["Fill"], "ex": "It's warm in there. Best not to put your hand in and find out why.", "h": 1.0},
	"stall_bakery": {"name": "Bread wagon", "model": "stall_bakery", "opt": ["Steal-from"], "ex": "The oven is on the back. It follows the smell, or the smell follows it.", "size": [2, 1], "h": 2.2}, "stall_silk": {"name": "Patch and Thread", "model": "stall_silk", "opt": ["Steal-from"], "ex": "Silk, wool, buttons, and the awning is for sale if you ask nicely.", "size": [2, 1], "h": 2.2}, "stall_gem": {"name": "Stones and Beads", "model": "stall_gem", "opt": ["Steal-from"], "ex": "Some of them are real. There's a lens, so that you can be sure.", "size": [2, 1], "h": 2.2},
	"rune_altar": {"name": "Mote well", "model": "rune_altar", "opt": ["Craft-rune", "Combine"], "ex": "Motes come up out of it, a few at a time, like something remembering.", "size": [3, 3], "h": 1.5}, "dummy": {"name": "Training dummy", "model": "dummy", "opt": ["Hit"], "ex": "It looks tired of being hit.", "h": 1.7},
	"crypt_stairs": {"name": "Crypt stairs", "model": "way_crypt", "opt": ["Climb-down"], "ex": "The air that comes up is cold, and it's been somewhere.", "h": 0.9}, "ladder_up": {"name": "Ladder", "model": "way_up", "opt": ["Climb-up"], "ex": "Daylight's at the top, if it's still day.", "h": 2.4}, "crypt_door": {"name": "Hollow Crypt", "model": "crypt_door", "opt": ["Open"], "ex": "There's a skull carved on it, in case you were in two minds.", "size": [1, 2], "h": 2.6}, "treasure_chest": {"name": "Old chest", "model": "bank_chest", "opt": ["Pick-lock"], "ex": "The lock looks tricky.", "h": 0.9},
	"sawmill": {"name": "Sawmill", "model": "sawmill", "opt": ["Saw"], "ex": "Turns logs into planks, and fingers into stories.", "size": [2, 1], "h": 1.2, "station": "sawmill"}, "loom": {"name": "Loom", "model": "loom", "opt": ["Weave"], "ex": "Four balls of wool go in, and one bolt of cloth comes out.", "h": 1.6, "station": "loom"},
	"house_door": {"name": "Boarded doorway", "model": "house_board", "opt": ["Open-up"], "ex": "Boarded up. It isn't boarded up very well.", "h": 2.0}, "house_spot": {"name": "Furniture", "model": "", "opt": [], "ex": "You made that.", "h": 1.0}, "house_plans": {"name": "Plans", "model": "house_plans", "opt": ["Look-at-the-plans"], "ex": "Everything that the house could have in it, and a drawing of a goose.", "h": 1.6, "free": true, "if": func() -> bool: return House.owned("parlour")},
	"my_satchel": {"name": "Your satchel", "model": "my_satchel", "opt": ["Pick-up"], "ex": "It's exactly as you left it. That's to say, in a hurry.", "h": 0.5, "free": true},
	"trap": {"name": "Bird table", "model": "trap_snare", "opt": [], "ex": "Now to be somebody who isn't waiting for anything.", "h": 0.9, "free": true}, "trap_log": {"name": "Little stove", "model": "trap_log", "opt": ["Make-ready"], "ex": "Nobody owns it. There's a rug, so somebody must have cared.", "h": 1.2}, "trap_net": {"name": "Tin bath", "model": "trap_net", "opt": ["Make-ready"], "ex": "It's out here by itself, with a cake of soap. The newts think it's theirs.", "h": 0.9},
	"palm": {"name": "Coconut palm", "model": "palm", "opt": ["Pick"], "ex": "Mind your head.", "h": 2.8}, "pine": {"name": "Snow pine", "model": "snow_pine", "opt": ["Chop down"], "ex": "There's snow on it even when it hasn't snowed.", "stump": "stump_big", "as": "maple"},
	"mooring": {"name": "Mooring", "model": "mooring", "opt": ["Board"], "ex": "This is where your boat goes.", "h": 0.9}, "port_board": {"name": "Errand board", "model": "port_board", "opt": ["Port-tasks"], "ex": "Things that want taking somewhere, and things that people want.", "h": 1.9},
	"chart_spot": {"name": "Uncharted spot", "model": "chart_new", "opt": ["Chart"], "ex": "Nobody has put this on a map yet.", "h": 0.9, "free": true, "sea": true}, "race_start": {"name": "Starting buoy", "model": "buoy_start", "opt": ["Start-race"], "ex": "Round all the buoys, in order, faster than whoever was here last.", "h": 2.8, "sea": true},
	"wreck_small": {"name": "Small wreck", "model": "wreck_small", "opt": ["Salvage"], "ex": "Somebody had a bad day.", "h": 1.8, "sea": true, "stump": "wreck_gone"}, "wreck_merchant": {"name": "Merchant wreck", "model": "wreck_merchant", "opt": ["Salvage"], "ex": "Her cargo never made it home.", "h": 2.0, "sea": true, "stump": "wreck_gone"}, "wreck_frozen": {"name": "Frozen wreck", "model": "wreck_frozen", "opt": ["Salvage"], "ex": "Held fast by the ice.", "h": 2.0, "sea": true, "stump": "wreck_gone"}, "wreck_royal": {"name": "Royal wreck", "model": "wreck_royal", "opt": ["Salvage"], "ex": "Still burning, after all these years.", "h": 2.2, "sea": true, "stump": "wreck_gone"},
	"stairs_up": {"name": "Stairs", "model": "stairs", "opt": ["Climb-up"], "ex": "Up you go.", "h": 1.6}, "stairs_down": {"name": "Stairs", "model": "stairs_down", "opt": ["Climb-down"], "ex": "Mind your step.", "h": 0.5},
	"ladder_up_up": {"name": "Ladder", "model": "ladder", "opt": ["Climb-up"], "ex": "It creaks, but it means it.", "h": 2.4}, "ladder_up_down": {"name": "Ladder", "model": "trapdoor", "opt": ["Climb-down"], "ex": "There's a floor down there. Probably.", "h": 0.4},
	"ag_log": {"name": "The long table", "model": "fc_chair", "opt": ["Walk-across"], "ex": "Ten places laid, over a pond. Mind the gravy.", "h": 1.2}, "ag_net": {"name": "The dresser", "model": "fc_dresser", "opt": ["Climb-over"], "ex": "Somebody has pulled the drawers out, like stairs. Don't touch the plates.", "h": 2.0}, "ag_hurdle": {"name": "A sofa", "model": "fc_sofa", "opt": ["Jump-over"], "ex": "It's been jumped over so often it ducks.", "h": 0.8}, "ag_rope": {"name": "The chandelier", "model": "fc_chandelier", "opt": ["Swing-on"], "ex": "It's lit. That is Fenn's idea of fun.", "h": 3.0}, "ag_pipe": {"name": "The rolled-up carpet", "model": "fc_carpet", "opt": ["Squeeze-through"], "ex": "It's dark in there, and it has a pattern.", "h": 1.0}, "ag_stones": {"name": "Stepping stones", "model": "stepping_stone", "opt": ["Cross"], "ex": "A shortcut across the river.", "h": 0.5}}
## What each kind of mote is called. The names in the code are older.
const WELL := {"air": "Breeze", "mind": "Thought", "water": "Rill", "earth": "Loam", "fire": "Ember", "chaos": "Tangle", "nature": "Moss", "law": "Oath", "death": "Hush"}
const RUNE_COL := {"air": "#dfe6ee", "mind": "#e8892c", "water": "#3465d6", "earth": "#a8743c", "fire": "#ff4a28", "chaos": "#e0c02a", "nature": "#3aa845", "law": "#4aa9e8", "death": "#f2f2f2", "dusk": "#e8a060"}

var data: Dictionary = {}
var mi: MeshInstance3D
var model_id := ""
## Its number, if it came with the map. It is the same for everybody.
var mark := -1
## Setting any of these asks the world to tick this object until it is done.
var depleted := false:
	set(v):
		depleted = v
		if v: _watch()
var respawn := 0
## How much of it has been cut away already, in logs or lumps (see Toil).
var work := 0.0
var life := -1
## Hunter traps: "" (not set), "set", "full" or "down".
var trap := "":
	set(v):
		trap = v
		if v != "": _watch()
var trap_life := 0
var prey := ""
var t := 0.0
## The chunk it is drawn with.
var chunk := 0
var _awake := false

func _watch() -> void: if Game.world: Game.world.watch(self)
func needs_tick() -> bool: return depleted or life > 0 or id == "patch" or trap != ""

static func row(oid: String) -> Dictionary:
	if oid.begins_with("rock_"):
		var r := oid.substr(5)
		return {"name": {"essence": "Raw motestone"}.get(r, DB.metal(r) + " seam"), "model": oid, "opt": ["Mine", "Prospect"], "ex": "Somebody's been at it with a pick already.", "h": 0.9}
	return DEFS[oid]

## The tiles an object covers, and whether people can walk over it: [size, free].
static func footprint(d: Dictionary) -> Array:
	var o := row(d.id)
	var sz: Array = o.get("size", [1, 1])
	if d.id == "house_spot": sz = House.SIZES.get(d.kind, [1, 1])
	var turned: bool = int(d.rot) % 2 == 1 and sz[0] != sz[1] and d.id != "crypt_door"
	return [Vector2i(sz[1], sz[0]) if turned else Vector2i(sz[0], sz[1]), o.get("free", false)]

func setup(d: Dictionary) -> void:
	kind = "object"
	data = d
	id = d.id
	var o := row(id)
	def = {"name": o.name, "examine": o.ex, "options": o.opt, "station": o.get("station", ""), "far": o.get("far", 1), "stump": o.get("stump", ""), "free": o.get("free", false), "flicker": o.get("flicker", false), "as": o.get("as", id), "sea": o.get("sea", false)}
	if id == "rune_altar": def.name = WELL.get(d.rune, String(d.rune).capitalize()) + " well"
	tile = Vector2i(d.x, d.z)
	if id == "trap": def.name = Hunter.TRAPS[d.trap].name
	if d.has("name"): def.name = d.name
	size = footprint(d)[0]
	pick_height = o.get("h", 2.6)
	rotation.y = int(d.rot) * PI / 2.0
	model_id = d.get("model", o.model)

## Godot starts this again whenever something with a _process is first put into the world, so it has to be stopped here and not before. Only fires and ripples move.
func _ready() -> void: set_process(def.flicker or id.begins_with("fish_"))

## Builds or removes what you see. Objects far from the player have no model.
func wake() -> void:
	if _awake: return
	_awake = true
	mi = MeshInstance3D.new()
	add_child(mi)
	mi.scale = Vector3.ONE * float(row(id).get("scale", 1.0))
	_show()
	if id.begins_with("fish_"): _ripples()
	if id == "patch": refresh_patch()

func is_awake() -> bool: return _awake and mi != null and mi.mesh != null

func sleep() -> void:
	if not _awake: return
	_awake = false
	_joined.clear()
	Ui.clear(self)
	mi = null

# ---------------------------------------------------------------- one mesh for everything that stands still
const NEVER := ["patch", "trap", "fire", "house_spot", "chart_spot", "mooring", "sun_mirror"]
## Where this object is in the mesh of its chunk: [mesh, surface, first corner, how many].
var _joined: Array = []

## Whether it can be drawn together with everything else in its chunk.
func still() -> bool:
	if not _awake or mi == null or mi.mesh == null or not visible or depleted or def.flicker or not _joined.is_empty(): return false
	if id in NEVER or id.begins_with("fish_") or trap != "" or row(id).has("if") or mi.get_child_count() > 0: return false
	for i in mi.mesh.get_surface_count():
		var m := mi.get_active_material(i)
		if not (m == Models.base_material() or m == Models.shaded("leaves") or m == Models.shaded("tuft") or m is StandardMaterial3D): return false
	return true

func join(places: Array) -> void:
	_joined = places
	mi.visible = false
	set_notify_local_transform(true)

## Back to being drawn by itself, because something about it is going to change. Its corners in the joined mesh are all put in one spot, where they cannot be seen.
func loosen() -> void:
	if _joined.is_empty(): return
	for p: Array in _joined:
		var none := PackedByteArray()
		none.resize(p[3] * 12)
		p[0].surface_update_vertex_region(p[1], p[2] * 12, none)
	_joined = []
	set_notify_local_transform(false)
	if mi: mi.visible = true

func _notification(what: int) -> void:
	if _joined.is_empty(): return
	if what == NOTIFICATION_LOCAL_TRANSFORM_CHANGED or (what == NOTIFICATION_VISIBILITY_CHANGED and not visible): loosen()

func set_model(m: String) -> void:
	if m == model_id: return
	loosen()
	model_id = m
	if mi: _show()

func _show() -> void:
	mi.mesh = Models.prop(model_id) if model_id != "" else null
	if mi.mesh == null: return
	for i in mi.mesh.get_surface_count():
		if mi.mesh.surface_get_material(i) != null and mi.mesh.surface_get_material(i).resource_name == "glow":
			mi.set_surface_override_material(i, Models.tinted(Color(RUNE_COL.get(data.get("rune", ""), "#a8d8e8")), true))

func _ripples() -> void:
	for i in 3:
		var r := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = 0.85; tm.outer_radius = 1.0; tm.rings = 10; tm.ring_segments = 3
		r.mesh = tm
		r.material_override = Models.tinted(Color("#cfe6f5"), true)
		add_child(r)
		r.position.y = 0.42

func examine() -> String: return def.get("examine", "") + (" " + Wells.words(data.rune) if id == "rune_altar" else "")
func options() -> Array:
	if depleted and id != "patch": return []
	if id == "house_spot": return House.options(self)
	if id == "trap" or id in ["trap_log", "trap_net"]: return Hunter.options(self)
	if id == "mooring": return ["Dock"] if Game.aboard else ["Board"]
	if id == "chart_spot" and data.chart in Game.boat.chart: return []
	if id == "patch":
		match Farming.state(data.pid):
			"weeds": return ["Rake"]
			"ready": return ["Harvest", "Look-over"]
		return ["Look-over"]
	return def.options

func display_name() -> String:
	if id == "patch":
		var who: Array = []
		for r: Dictionary in Farming.bed(data.pid).rows: if not r.is_empty() and not Farming.called(r.s) in who: who.append(Farming.called(r.s))
		if who.is_empty(): return {"herb": "Herb bed", "orchard": "Orchard bed"}.get(data.kind, "Garden bed")
		return " and ".join([", ".join(who.slice(0, -1)), who[-1]] if who.size() > 1 else who).replace(" And ", " and ")
	if id == "house_spot": return House.spot_name(self)
	if id == "chart_spot" and data.chart in Game.boat.chart: return "Charted spot"
	if id == "mooring": return "%s mooring" % Sea.PORTS[data.port].name
	return def.name

func active() -> bool: return visible and not (depleted and options().is_empty())

func refresh_chart() -> void: set_model("chart_done" if data.chart in Game.boat.chart else "chart_new")

func deplete(ticks: int) -> void:
	Company.emptied(self, ticks)
	depleted = true
	respawn = ticks
	if def.stump != "": set_model(def.stump)
	elif id.begins_with("rock_"): set_model("rock_empty")
	elif id in ["wheat", "flax", "beet"]: visible = false
	elif id == "palm": set_model("palm_bare")

func tick() -> void:
	if depleted:
		respawn -= 1
		if respawn <= 0:
			depleted = false
			work = 0.0
			visible = true
			set_model(row(id).model)
	if life > 0:
		life -= 1
		if life == 0: Game.world.remove_object(self)
	if id == "patch": refresh_patch()
	if trap != "": Hunter.tick(self)

## What the rows in a bed looked like when they were last put there.
var _rows := ""
func refresh_patch() -> void:
	var b := Farming.bed(data.pid)
	set_model("patch_weeds" if int(b.weeds) > 0 else "patch")
	if mi == null: _rows = ""; return
	var now := ""
	for r: Dictionary in b.rows: now += "-" if r.is_empty() else "%s%d" % [r.s, int(Farming.along(r) * 2.0)]
	if now == _rows and mi.get_child_count() > 0: return
	_rows = now
	Ui.clear(mi)
	if int(b.weeds) > 0: return
	for i in Farming.ROWS:
		var r: Dictionary = b.rows[i]
		if r.is_empty(): continue
		var k := int(Farming.along(r) * 2.0)
		_row("row_0" if k == 0 else "crop_%s_%d" % [plant(r.s), k], i)

## What a seed grows into, which is also what its picture is called. Muddy or clean, it's the same plant.
static func plant(seed_id: String) -> String: return String(DB.CROPS[seed_id].gives).trim_prefix("grimy_")

func _row(m: String, i: int) -> void:
	var c := MeshInstance3D.new()
	c.mesh = Models.prop(m)
	c.position = Vector3((i - 1) * 0.28, 0, 0)
	mi.add_child(c)

func _process(delta: float) -> void:
	if mi == null: return
	t += delta
	if def.flicker:
		mi.scale = Vector3(1.0 + sin(t * 13.0) * 0.05, 1.0 + sin(t * 9.0) * 0.12, 1.0 + cos(t * 11.0) * 0.05)
	else:
		for i in range(1, get_child_count()):
			var k := fposmod(t * 0.5 + i / 3.0, 1.0)
			(get_child(i) as Node3D).scale = Vector3(0.1 + k * 0.45, 0.02, 0.1 + k * 0.45)
			(get_child(i) as Node3D).visible = k < 0.85
