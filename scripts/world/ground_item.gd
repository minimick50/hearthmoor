class_name GroundItem
extends Entity
## An item lying on the ground.

var qty := 1
var life := 200
## Left behind by the player's own death. These are kept in the save.
var mine := false

func setup(item: String, n: int, t: Vector2i, ticks: int) -> void:
	kind = "item"
	id = item
	qty = n
	tile = t
	life = ticks
	def = {"name": DB.item_name(item), "examine": DB.items[item].examine}
	pick_height = 0.45
	var mi := MeshInstance3D.new()
	mi.mesh = Models.item(item)
	add_child(mi)
	mi.scale = Vector3.ONE * 0.62
	var bb := mi.mesh.get_aabb()
	if bb.size.y > 0.7: 
		mi.rotation.x = PI / 2.0
		mi.position.y = 0.06
	else: mi.position.y = -bb.position.y * 0.62 + 0.02
	mi.rotation.y = randf() * TAU

func options() -> Array: return ["Take"]
