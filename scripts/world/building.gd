class_name Building
extends RefCounted
## What MapData.building() returns. Use up() to add another storey and stairs() to join two of them.

var m: MapData
var rect: Rect2i
var style := "wall"
var roof: Dictionary
## Upper floors, lowest first. Each is a Plot with (0, 0) in the building's north-west corner.
var floors: Array[Plot] = []

## Adds a storey on top. Its outer walls have windows. `floor_t` is the ground type of its floor.
func up(floor_t := MapData.T.WOOD) -> Plot:
	var r := m.allot(rect.size.x, rect.size.y)
	var level := floors.size() + 1
	var p := m.plot("%d,%d floor %d" % [rect.position.x, rect.position.y, level], r.position.x, r.position.y, rect.size.x, rect.size.y)
	var d := rect.position - r.position
	p.zone = m._add_zone({"rect": r, "off": Vector3(d.x, MapData.STOREY * level, d.y), "kind": "up", "base": rect, "level": level, "name": "", "track": "", "climate": ""})
	m.rect(r.position.x, r.position.y, r.size.x, r.size.y, floor_t)
	m.shell(r.position.x, r.position.y, r.size.x, r.size.y, [], style)
	floors.append(p)
	roof.storeys = level + 1
	roof.floors.append(p.zone)
	# A flat roof's battlements move up with it.
	if roof.kind == "flat":
		for k: String in ["battlement"]:
			for e: Array in m.decor.get(k, []):
				if Rect2(rect).grow(0.6).has_point(Vector2(e[0], e[1])): e[4] = float(e[4]) + MapData.STOREY
	return p

## Stairs from one storey to the next, at a tile inside the building. level 0 is the ground floor.
## rot turns them: 0 climbs north, 1 west, 2 south, 3 east.
func stairs(x: int, z: int, level := 0, rot := 0, model := "stairs") -> void:
	if level >= floors.size():
		push_error("Call up() before stairs(): this building has no storey %d yet." % (level + 1))
		return
	var a := spot(x, z, level)
	var b := spot(x, z, level + 1)
	var step: Vector2i = [Vector2i(0, 1), Vector2i(1, 0), Vector2i(0, -1), Vector2i(-1, 0)][rot % 4]
	m.obj(model + "_up", a.x, a.y, rot, {"to": [b.x + step.x, b.y + step.y]})
	m.obj(model + "_down", b.x, b.y, rot, {"to": [a.x + step.x, a.y + step.y]})

## The map tile of a place in the building on a given storey.
func spot(x: int, z: int, level := 0) -> Vector2i: return rect.position + Vector2i(x, z) if level == 0 else floors[level - 1].at(x, z)
