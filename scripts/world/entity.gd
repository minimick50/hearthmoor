class_name Entity
extends Node3D
## Anything on the map that can be clicked.

var kind := ""
var id := ""
var tile := Vector2i.ZERO
var size := Vector2i.ONE
var def: Dictionary = {}
var pick_height := 1.6

func display_name() -> String: return def.get("name", id)
func options() -> Array: return []
func examine() -> String: return def.get("examine", "")
func active() -> bool: return visible
func pick_box() -> AABB: return AABB(Vector3(position.x - size.x / 2.0 + 0.05, position.y - 0.1, position.z - size.y / 2.0 + 0.05), Vector3(size.x - 0.1, pick_height, size.y - 0.1))
func center() -> Vector3: return position

## Distance in tiles from a tile to this entity's nearest edge. Diagonals count as 1.
func dist(t: Vector2i) -> int:
	var dx := maxi(0, maxi(tile.x - t.x, t.x - (tile.x + size.x - 1)))
	var dz := maxi(0, maxi(tile.y - t.y, t.y - (tile.y + size.y - 1)))
	return maxi(dx, dz)

func beside(t: Vector2i) -> bool:
	var dx := maxi(0, maxi(tile.x - t.x, t.x - (tile.x + size.x - 1)))
	var dz := maxi(0, maxi(tile.y - t.y, t.y - (tile.y + size.y - 1)))
	return dx + dz == 1
