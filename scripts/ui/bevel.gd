extends ReferenceRect

func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, Color("#17130d"), false, 2)
	draw_rect(r.grow(-2), Color("#8a7a62"), false, 1)
	draw_rect(r.grow(-3), Color("#6a5c48"), false, 1)
	draw_rect(r.grow(-4), Color("#221c14"), false, 1)
