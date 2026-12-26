class_name Plot
extends RefCounted
## A piece of the map with its own coordinates: (0, 0) is its north-west corner, x grows east and z grows south.
## Ground outside the plot is never changed, so plots cannot spoil each other.

const T := MapData.T
const N := MapData.N
const E := MapData.E
const S := MapData.S
const WW := MapData.WW

var m: MapData
var x0 := 0
var z0 := 0
var w := 0
var h := 0
## Number of the cave or upper floor this plot belongs to, or -1 on the surface.
var zone := -1
var rng := RandomNumberGenerator.new()

## Turns a place in this plot into a map tile.
func at(x: int, z: int) -> Vector2i: return Vector2i(x0 + x, z0 + z)
## The same as a list, for {"to": p.to(3, 4)}.
func to(x: int, z: int) -> Array: return [x0 + x, z0 + z]
func box() -> Rect2i: return Rect2i(x0, z0, w, h)

func _on() -> void:
	m.clip = box()
	_was = m.rng
	m.rng = rng
func _off() -> void:
	m.clip = Rect2i(0, 0, MapData.W, MapData.H)
	m.rng = _was
var _was: RandomNumberGenerator

# ---------------------------------------------------------------- ground
func g(x: int, z: int) -> int: return m.g(x0 + x, z0 + z)
func rect(x: int, z: int, rw: int, rh: int, t: int) -> void: _on(); m.rect(x0 + x, z0 + z, rw, rh, t); _off()
func blob(cx: float, cz: float, rx: float, rz: float, t: int, rough := 0.15, only := -1, power := 2.0) -> void: _on(); m.blob(x0 + cx, z0 + cz, rx, rz, t, rough, only, power); _off()
func path(pts: Array, width: int, t: int) -> void:
	_on()
	m.path(pts.map(func(p: Array) -> Array: return [x0 + p[0], z0 + p[1]]), width, t)
	_off()
## Puts rock round the edge of everything dug out of a cave.
func cave_walls(model := "cavewall", lo := 1.0, hi := 1.25) -> void:
	for z in h: for x in w: if g(x, z) == T.CAVE and not m.blocked[m.idx(x0 + x, z0 + z)] and rng.randf() < 0.12: put(MapData.LITTER[rng.randi() % MapData.LITTER.size()], x + rng.randf_range(0.2, 0.8), z + rng.randf_range(0.2, 0.8), rng.randf_range(0, 360), rng.randf_range(0.7, 1.2))
	for z in range(-1, h + 1): for x in range(-1, w + 1):
		if g(x, z) != T.VOID: continue
		for d: Vector2i in Paths.STEPS:
			if not g(x + d.x, z + d.y) in [T.VOID, T.WATER]:
				var turn := rng.randf_range(0, 360)
				var big := rng.randf_range(lo, hi)
				if model != "cavewall": put(model, x + 0.5, z + 0.5, snappedf(turn, 90.0) if model == "hall_wall" else turn, big); break
				# What people have built is square and stands in line. Rock lies as it likes.
				var kind := _wall_for(x, z)
				var pick := absi(hash(Vector2i(x0 + x, z0 + z)))
				if kind == "": put(["cavewall", "cavewall", "cavewall_2", "cavewall_2", "cavewall_3"][pick % 5], x + 0.5, z + 0.5, turn, big)
				elif kind in ["root", "slag"]: put("cw_%s_%d" % [kind, 1 + pick % 3], x + 0.5, z + 0.5, turn, big * 0.95)
				elif kind == "panel": put("cw_panel_%d" % (1 + absi(hash(Vector2i(x0, z0))) % 3), x + 0.5, z + 0.5, (pick / 7 % 4) * 90.0)
				else: put("cw_%s_%d" % [kind, [1, 1, 1, 2, 3][pick % 5]], x + 0.5, z + 0.5, (pick / 7 % 4) * 90.0)
				break
## The kind of wall that goes with the floor beside it.
const WALLS := {T.STONE: "ashlar", T.MARBLE: "ashlar", T.SLATE: "ashlar", T.PATH: "ashlar", T.COBBLE: "brick", T.TILES: "brick", T.CLAY: "brick", T.WOOD: "panel", T.DARKWOOD: "panel", T.CARPET: "panel", T.BLUECARPET: "panel",
	T.SAND: "sand", T.DESERT: "sand", T.JUNGLE: "root", T.MOSS: "root", T.GRASS: "root", T.DARKGRASS: "root", T.MUD: "root", T.BOG: "root", T.SCORCHED: "slag", T.LAVA: "slag"}
func _wall_for(x: int, z: int) -> String:
	var votes := {}
	for j in range(-1, 2): for i in range(-1, 2):
		var t := g(x + i, z + j)
		if t in [T.VOID, T.WATER]: continue
		var k: String = WALLS.get(t, "")
		votes[k] = int(votes.get(k, 0)) + 1
	var best := ""
	for k: String in votes: if votes[k] > int(votes.get(best, 0)): best = k
	return best

## Fills the whole plot.
func fill(t: int) -> void: rect(0, 0, w, h, t)
func hill(cx: float, cz: float, rx: float, rz: float, by: float) -> void: m.hill(x0 + cx, z0 + cz, rx, rz, by)
## Keeps an area level, for squares and camps.
func level(x: int, z: int, rw: int, rh: int) -> void: for j in rh: for i in rw: if m.inside(x0 + x + i, z0 + z + j): m.flat[m.idx(x0 + x + i, z0 + z + j)] = 1
func dock(x: int, z: int, rot := 0) -> void: m.dock(x0 + x, z0 + z, rot)
## A round floor: see MapData.discs.
func disc(x: float, z: float, r: float, t: int, waist := 0.0) -> void: m.discs.append([x0 + x, z0 + z, r, t, zone, waist])
func tint_water(x: float, z: float, r: float, col: String) -> void: m.water_tints.append([x0 + x, z0 + z, r, col])

# ---------------------------------------------------------------- things
func put(model: String, x: float, z: float, rot := 0.0, scale := 1.0, y := 0.0, block := false) -> void: m.put(model, x0 + x, z0 + z, rot, scale, y, block)
## Marks tiles nobody can walk on, for large scenery.
## A room at a time: [model, x, z, turn], and a fifth thing, true, for whatever can be walked over or past.
func furnish(rows: Array) -> void: for a: Array in rows: put(a[0], a[1], a[2], a[3], 1.0, 0.0, a.size() < 5)
func block(x: int, z: int, bw := 1, bh := 1) -> void: m.block(x0 + x, z0 + z, bw, bh)
func obj(id: String, x: int, z: int, rot := 0, extra := {}) -> void: m.obj(id, x0 + x, z0 + z, rot, extra)
func npc(id: String, x: int, z: int, wander := 4) -> void: m.npc(id, x0 + x, z0 + z, wander)
func scatter(id: String, x: int, z: int, sw: int, sh: int, n: int, gap := 2, on := [T.GRASS, T.DARKGRASS, T.DIRT, T.ASH]) -> void: _on(); m.scatter(id, x0 + x, z0 + z, sw, sh, n, gap, on); _off()
func dress(list: Array, x: int, z: int, dw: int, dh: int, n: int, on: Array, solid := false, lo := 0.7, hi := 1.15) -> void: _on(); m.dress(list, x0 + x, z0 + z, dw, dh, n, on, solid, lo, hi); _off()
## Keeps random trees and scenery out of an area.
func reserve(x: int, z: int, rw: int, rh: int) -> void: m.reserved.append(Rect2i(x0 + x, z0 + z, rw, rh))

# ---------------------------------------------------------------- buildings
## doors: [[x, z, side], ...] in plot coordinates, side is N, E, S or WW.
func building(x: int, z: int, bw: int, bh: int, doors: Array, style := "wall", floor_t := T.WOOD, roof := "#8a3b2e", roof_kind := "gable") -> Building:
	return m.building(x0 + x, z0 + z, bw, bh, doors.map(func(d: Array) -> Array: return [x0 + d[0], z0 + d[1], d[2]]), style, floor_t, roof, roof_kind)
func fence(x: int, z: int, fw: int, fh: int, gates: Array, model := "fence") -> void: m.fence(x0 + x, z0 + z, fw, fh, gates.map(func(d: Array) -> Array: return [x0 + d[0], z0 + d[1]]), model)
func wall(x: int, z: int, side: int) -> void: m.wall(x0 + x, z0 + z, side)
func wall_piece(model: String, x: int, z: int, side: int, y := 0.0) -> void: m.wall_piece(model, x0 + x, z0 + z, side, y)

# ---------------------------------------------------------------- names and links
## A name on the world map.
func label(text: String, x: int, z: int) -> void: m.labels.append([text, x0 + x, z0 + z])
## A named place with its own music and weather. climate is a key of World.CLIMATES.
func area(name: String, x: int, z: int, aw: int, ah: int, track := "", climate := "") -> void: m.areas.append({"rect": Rect2i(x0 + x, z0 + z, aw, ah), "name": name, "track": track, "climate": climate})
## A way down or in, and the way back. Both ends are {plot, x, z, rot}. You arrive one tile south of each end, or at "land" if given.
func link(id: String, x: int, z: int, rot: int, other: Plot, back_id: String, ox: int, oz: int, orot := 0, land := [0, 1], other_land := [0, 1]) -> void:
	obj(id, x, z, rot, {"to": other.to(ox + other_land[0], oz + other_land[1])})
	other.obj(back_id, ox, oz, orot, {"to": to(x + land[0], z + land[1])})
