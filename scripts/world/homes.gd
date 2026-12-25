class_name Homes
## Fits out the rooms that nobody has furnished. Backs go to the wall, nothing tall goes in front of a window, the way in from every door
## stays open, and every tile and every thing in the room can still be walked to. A house is always furnished the same way.

## What there is for each kind of room, most wanted first. Whatever is after the "|" is picked from at random.
const SETS := {
	"home": ["f_fireplace_1", "bed", "table", "rug", "|", "cupboard", "bookshelf", "fc_dresser", "f_wardrobe_1", "f_larder_1", "f_clock_1", "spinning_wheel", "basket", "la_armchair", "churn", "barrel", "loom", "painting", "sacks", "f_chair_1", "drawers", "hat_stand", "bucket_stand"],
	"fen": ["stove_lit", "bed", "table", "|", "barrel", "basket", "spinning_wheel", "f_larder_1", "cupboard", "sacks", "bucket_stand", "churn", "loom", "crate", "drawers", "umbrella_stand"],
	"sands": ["bed", "sands_lowtable", "sands_rug", "|", "sands_potshelf", "sands_jar", "sands_divan", "sands_pots", "sands_rugs", "sands_screen", "sands_jar", "basket", "sands_ledgers", "sacks"],
	"bank": ["strongbox", "lockers", "clerk_desk", "ledger_stack", "|", "strongbox", "file_shelf", "painting", "candle_stand", "ledger_stack", "f_clock_1"],
	"trade": ["clerk_desk", "file_shelf", "ledger_stack", "lockers", "|", "crate", "sacks", "painting", "f_clock_1", "umbrella_stand", "barrel"],
	"fish": ["barrel", "crate", "basket", "stove_lit", "|", "barrel", "table", "sacks", "bucket_stand", "f_sink_1", "cupboard"],
	"witch": ["rm_herbs", "jar_shelf", "bed", "table", "|", "bookshelf", "f_lamp_1", "basket", "cupboard", "candle_stand", "sacks"],
	"candles": ["votive_rack", "workbench", "crate", "barrel", "|", "jar_shelf", "sacks", "great_candle", "basket", "candle_stand"],
	"runes": ["bookshelf", "f_lamp_1", "drawers", "table", "|", "bookshelf", "candle_stand", "f_globe_1", "painting", "crate", "ledger_stack"],
	"shop": ["drawers", "jar_shelf", "crate", "barrel", "|", "sacks", "basket", "cupboard", "umbrella_stand", "candle_stand", "painting"],
	"yard": ["weapon_rack", "barrel", "crate", "|", "table", "f_tools_1", "sacks", "basket", "cupboard"],
	# Upstairs, where the beds were put by hand and nothing else was.
	"loft": ["rug", "drawers", "candle_stand", "|", "f_wardrobe_1", "luggage", "basket", "painting", "f_chair_1", "bucket_stand", "bookshelf", "f_clock_1", "hat_stand", "planter", "cupboard", "umbrella_stand", "la_armchair", "strongbox"],
	"sands_loft": ["sands_jar", "sands_rug", "|", "sands_divan", "sands_potshelf", "sands_pots", "basket", "sands_ledgers", "sands_screen", "candle_stand", "sands_rugs"],
	"study": ["bookshelf", "candle_stand", "|", "drawers", "ledger_stack", "file_shelf", "painting", "la_armchair", "f_clock_1", "f_lamp_1", "cupboard", "planter", "rug", "f_chair_1"],
	# Big rooms, which have something in the middle already.
	"hall": ["f_fireplace_1", "bench", "file_shelf", "bench", "painting", "f_clock_1", "umbrella_stand", "bench", "hat_stand", "|", "ledger_stack", "painting", "drawers"],
	"baths": ["bench", "bucket_stand", "cupboard", "planter", "f_sink_1", "bench", "towels", "bucket_stand", "|", "planter", "basket", "hat_stand"],
	"kitchen": ["f_larder_1", "sacks", "fc_dresser", "barrel", "f_sink_1", "basket", "jar_shelf", "sacks", "|", "churn", "cupboard", "crate"],
	"club": ["f_fireplace_1", "painting", "piano", "f_clock_1", "hat_stand", "painting", "drawers", "umbrella_stand", "|", "f_globe_1", "bookshelf", "candle_stand"],
	"chapter": ["bookshelf", "votive_rack", "bookshelf", "candle_stand", "cupboard", "bench", "candle_stand", "|", "barrel", "clerk_desk", "tapestry"],
	"works": ["f_tools_1", "barrel", "sacks", "crate", "bucket_stand", "workbench", "ledger_stack", "|", "barrel", "crate", "umbrella_stand"]}
const BIG := {"hall": 9, "baths": 8, "kitchen": 8, "club": 8, "chapter": 7, "works": 7}
const SIGNS := {"candle": "candles", "staff_fire": "runes", "exchange": "trade"}
## What tells you what a room is for, before its sign does.
const TELLS := {"exchange": "trade", "bank_chest": "bank", "hesper_jars": "witch", "bath_pool": "baths", "long_fire": "chapter"}
const PEOPLE := {"fisher": "fish", "archer": "yard", "crisp": "hall", "crumb": "kitchen", "la_steward": "club", "gerda": "works"}
const HANGS := ["painting", "tapestry"]
const FLAT := ["rug", "sands_rug"]
## Things to a tile, in a room that looks lived in.
const FULL := 0.165
## Your own house is your own business.
const YOURS := Rect2i(64, 29, 14, 15)

static func fill(m: MapData) -> void:
	var by_tile := {}
	for o in m.objects: by_tile[Vector2i(o.x, o.z)] = o.id
	var people := {}
	for n in m.npcs: people[Vector2i(n.x, n.z)] = n.id
	var put_down := {}
	for model: String in m.decor:
		if model.contains("wall") or model.contains("sconce") or model.begins_with("roof"): continue
		for d: Array in m.decor[model]:
			var t := Vector2i(floori(d[0]), floori(d[1]))
			if not put_down.has(t): put_down[t] = []
			put_down[t].append(model)
	for r: Dictionary in m.roofs:
		var box := Rect2i(int(r.x), int(r.z), int(r.w), int(r.h))
		if box.position.y >= MapData.SURFACE_H or r.kind == "none" or r.doors.is_empty() or box.get_area() > 200 or box.size.x < 5 or box.size.y < 5 or box.intersects(YOURS): continue
		var room := {"m": m, "box": box, "doors": r.doors, "has": {}, "things": [], "people": people, "ways": []}
		var n := 0
		var kind: String = SIGNS.get(r.get("look", {}).get("sign", ""), "")
		for z in range(box.position.y, box.end.y): for x in range(box.position.x, box.end.x):
			var t := Vector2i(x, z)
			for model: String in put_down.get(t, []): room.has[model] = true; n += 1
			if by_tile.has(t): room.things.append(t); n += 1; kind = TELLS.get(by_tile[t], kind)
			if people.has(t): kind = PEOPLE.get(people[t], kind)
		if (box.get_area() > 80) != BIG.has(kind): continue
		for d: Array in r.doors: room.ways.append(Vector2i(int(d[0]), int(d[1])))
		# A corner that somebody has already shut off with a cupboard is no use to anybody.
		var seen := _seen(room)
		for z in range(box.position.y, box.end.y): for x in range(box.position.x, box.end.x): if not seen.has(Vector2i(x, z)): m.blocked[m.idx(x, z)] = 1
		var want := ceili(box.get_area() * FULL)
		if BIG.has(kind): _furnish(room, kind, BIG[kind]); continue
		if n >= want - 1: continue
		if kind == "": kind = _place(m, box, room)
		_furnish(room, kind, want - n)
	for q: Dictionary in m.zones: if q.kind == "up" and q.rect.get_area() <= 130 and mini(q.rect.size.x, q.rect.size.y) >= 6: _upstairs(m, q, by_tile, people, put_down)

## An upper floor. It has no doors: the way in is wherever somebody can step off the stairs.
static func _upstairs(m: MapData, q: Dictionary, by_tile: Dictionary, people: Dictionary, put_down: Dictionary) -> void:
	var box: Rect2i = q.rect
	var room := {"m": m, "box": box, "doors": [], "has": {}, "things": [], "people": people, "ways": []}
	var n := 0
	for z in range(box.position.y, box.end.y): for x in range(box.position.x, box.end.x):
		var t := Vector2i(x, z)
		for model: String in put_down.get(t, []): room.has[model] = true; n += 1
		if not by_tile.has(t): continue
		room.things.append(t); n += 1
		if not String(by_tile[t]).contains("stairs"): continue
		for d: Vector2i in [Vector2i(0, 1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1)]: if box.has_point(t + d) and m.blocked[m.idx(x + d.x, z + d.y)] == 0: room.ways.append(t + d)
	var want := ceili(box.get_area() * FULL)
	if room.ways.is_empty() or n >= want - 1: return
	var at: Rect2i = q.base
	var sandy := Rect2i(m.plots["The Long Dry"][0], m.plots["The Long Dry"][1], m.plots["The Long Dry"][2], m.plots["The Long Dry"][3]).has_point(at.position)
	_furnish(room, "sands_loft" if sandy else ("loft" if room.has.has("bed") else "study"), want - n)

static func _place(m: MapData, box: Rect2i, room: Dictionary) -> String:
	for p: Array in [["The Long Dry", "sands"], ["The Sallowfen", "fen"]]:
		var a: Array = m.plots[p[0]]
		if Rect2i(a[0], a[1], a[2], a[3]).has_point(box.position): return p[1]
	return "home" if room.has.has("bed") or room.has.is_empty() else "shop"

static func _furnish(room: Dictionary, kind: String, n: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = room.box.position.x * 977 + room.box.position.y * 131
	for d: Array in room.doors:
		var t := Vector2i(int(d[0]), int(d[1]))
		var into: Vector2i = {MapData.N: Vector2i(0, 1), MapData.S: Vector2i(0, -1), MapData.E: Vector2i(-1, 0), MapData.WW: Vector2i(1, 0)}[int(d[2])]
		room.ways.append_array([t, t + into])
	var list: Array = SETS[kind].slice(0, SETS[kind].find("|"))
	var rest: Array = SETS[kind].slice(SETS[kind].find("|") + 1)
	for i in range(rest.size() - 1, 0, -1): var k := rng.randi_range(0, i); var was: String = rest[i]; rest[i] = rest[k]; rest[k] = was
	for model: String in list + rest:
		if n <= 0: return
		if (room.has.has(model) and not BIG.has(kind)) or (model.contains("table") and room.has.keys().any(func(h: String) -> bool: return h.contains("table"))) or (model == "f_fireplace_1" and (room.has.has("stove_lit") or room.has.has("f_stove_1"))) or (model.contains("rug") and room.has.keys().any(func(h: String) -> bool: return h.contains("rug"))): continue
		if _stand(room, model, rng): n -= 1

static func _free(room: Dictionary, t: Vector2i) -> bool:
	var m: MapData = room.m
	return room.box.has_point(t) and m.blocked[m.idx(t.x, t.y)] == 0 and not t in room.things and not t in room.ways and not room.people.has(t)

static func _seen(room: Dictionary) -> Dictionary:
	var m: MapData = room.m; var box: Rect2i = room.box
	var seen := {}; var todo: Array[Vector2i] = [room.ways[0]]; seen[room.ways[0]] = true
	while not todo.is_empty():
		var t: Vector2i = todo.pop_back()
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var q := t + d
			if box.has_point(q) and not seen.has(q) and m.blocked[m.idx(q.x, q.y)] == 0: seen[q] = true; todo.append(q)
	return seen

## Every tile that was open can still be got to from the door, and so can something beside each thing in the room.
static func _open(room: Dictionary) -> bool:
	var m: MapData = room.m; var box: Rect2i = room.box
	var seen := _seen(room)
	for z in range(box.position.y, box.end.y): for x in range(box.position.x, box.end.x):
		var t := Vector2i(x, z)
		if m.blocked[m.idx(x, z)] == 0 and not seen.has(t): return false
	for t: Vector2i in room.things:
		if not [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)].any(func(d: Vector2i) -> bool: return seen.has(t + d)): return false
	return true

## The same sum that houses.gd does for its windows. i counts along the wall.
static func _window(room: Dictionary, side: int, t: Vector2i) -> bool:
	var box: Rect2i = room.box
	var along := side in [MapData.N, MapData.S]
	var n: int = box.size.x if along else box.size.y
	var i: int = t.x - box.position.x if along else t.y - box.position.y
	if i == 0 or i == n - 1: return false
	for d: Array in room.doors: if int(d[2]) == side and absi((int(d[0]) if along else int(d[1])) - (t.x if along else t.y)) <= 1: return false
	return i % 2 == 1 if n % 2 == 1 else (i % 2 == 1 if i < n / 2 else i % 2 == 0)

static func _stand(room: Dictionary, model: String, rng: RandomNumberGenerator) -> bool:
	var m: MapData = room.m; var box: Rect2i = room.box
	var real := model
	if model == "sands_rug": real = ["sands_rug_a", "sands_rug_b", "sands_rug_c"][rng.randi_range(0, 2)]
	var size := Models.prop(real).get_aabb()
	if model in FLAT or model.contains("table"):
		# In the middle of the floor, with a chair or two at a table.
		var spots: Array[Vector2i] = []
		for z in range(box.position.y + 1, box.end.y - 1): for x in range(box.position.x + 1, box.end.x - 1): if _free(room, Vector2i(x, z)): spots.append(Vector2i(x, z))
		spots.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return (Vector2(a) + Vector2(0.5, 0.5) - Rect2(box).get_center()).length() + 0.01 * a.x < (Vector2(b) + Vector2(0.5, 0.5) - Rect2(box).get_center()).length() + 0.01 * b.x)
		if spots.is_empty(): return false
		if model in FLAT: m.put(real, spots[0].x + 0.5, spots[0].y + 0.5, 0); room.has[model] = true; return true
		for t: Vector2i in spots:
			if not _take(room, [t]): continue
			m.put(real, t.x + 0.5, t.y + 0.5, 0)
			room.has[model] = true
			if model == "table": for d: Vector2i in [Vector2i(-1, 0), Vector2i(1, 0)]:
				if _free(room, t + d) and rng.randf() < 0.75 and _take(room, [t + d]): m.put("chair", t.x + d.x * 0.82 + 0.5, t.y + 0.5, 90 if d.x < 0 else -90)
			return true
		return false
	if model == "bed":
		for c: int in [box.position.x, box.end.x - 1, box.position.x + 1, box.end.x - 2]:
			if _take(room, [Vector2i(c, box.position.y), Vector2i(c, box.position.y + 1)]): m.put("bed", c + 0.5, box.position.y + 0.2 + size.size.z / 2.0, 0); room.has[model] = true; return true
		return false
	var hangs := model in HANGS
	var tall := size.end.y > 1.15
	var wide := maxi(1, ceili(size.size.x - 0.2))
	var runs: Array = []
	for side: int in [MapData.N, MapData.WW, MapData.E, MapData.S]:
		var along := side in [MapData.N, MapData.S]
		for k in range(0, (box.size.x if along else box.size.y) - wide + 1):
			var run: Array[Vector2i] = []
			for q in wide: run.append(Vector2i(box.position.x + k + q, box.position.y if side == MapData.N else box.end.y - 1) if along else Vector2i(box.position.x if side == MapData.WW else box.end.x - 1, box.position.y + k + q))
			if run.all(func(t: Vector2i) -> bool: return _free(room, t) and not (tall and _window(room, side, t))): runs.append([side, run, rng.randf() + (0.35 if side == MapData.S else 0.0)])
	runs.sort_custom(func(a: Array, b: Array) -> bool: return a[2] < b[2])
	for u: Array in runs:
		if not hangs and not _take(room, u[1]): continue
		var mid := (Vector2(u[1][0]) + Vector2(u[1][-1])) / 2.0 + Vector2(0.5, 0.5)
		var gap := 0.10 if hangs else 0.17 - size.position.z
		match int(u[0]):
			MapData.N: m.put(real, mid.x, box.position.y + gap, 0)
			MapData.S: m.put(real, mid.x, box.end.y - gap, 180)
			MapData.WW: m.put(real, box.position.x + gap, mid.y, 90)
			MapData.E: m.put(real, box.end.x - gap, mid.y, -90)
		room.has[model] = true
		if hangs: room.ways.append_array(u[1])
		return true
	return false

## Puts something on these tiles, unless that would shut a part of the room off.
static func _take(room: Dictionary, tiles: Array) -> bool:
	var m: MapData = room.m
	for t: Vector2i in tiles: if not _free(room, t): return false
	for t: Vector2i in tiles: m.blocked[m.idx(t.x, t.y)] = 1
	if _open(room): return true
	for t: Vector2i in tiles: m.blocked[m.idx(t.x, t.y)] = 0
	return false
