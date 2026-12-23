class_name PriceTag
extends ItemSlot
## A paper tag on a shop's counter: a picture, a name and a price. Clicking it buys as many as the buttons underneath say.

const INKY := Color("#2a1a2e")
var price := 0
var can_pay := true
var _over := false

func _init() -> void:
	custom_minimum_size = Vector2(226, 54)
	size = custom_minimum_size

func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_ENTER or what == NOTIFICATION_MOUSE_EXIT: _over = what == NOTIFICATION_MOUSE_ENTER; queue_redraw()

func _draw() -> void:
	var gone := qty <= 0
	var w := size.x - 4.0
	var h := size.y - 5.0
	var up := Vector2(0, -1 if _over and not gone else 1)
	var shape := PackedVector2Array([Vector2(13, 0), Vector2(w, 0), Vector2(w, h), Vector2(13, h), Vector2(1, h - 13), Vector2(1, 13)])
	draw_set_transform(Vector2(2, 4))
	draw_colored_polygon(shape, Color(0.06, 0.03, 0.10, 0.45))
	draw_set_transform(up)
	draw_colored_polygon(shape, Color("#a89a90") if gone else (Color("#fbf0d2") if _over else Color("#ecdcb8")))
	shape.append(shape[0])
	draw_polyline(shape, INKY, 2.0, true)
	draw_circle(Vector2(9, h / 2.0), 3.2, INKY, true, -1.0, true)
	draw_texture_rect(DB.icon(item), Rect2(17, (h - 42) / 2.0, 42, 42), false, Color(1, 1, 1, 0.4 if gone else 1.0))
	var nm := DB.item_name(item)
	var wide := w - 72.0
	var sz := 17
	while sz > 13 and Ui.font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x > wide: sz -= 1
	draw_string(Ui.font, Vector2(65, 20), nm, HORIZONTAL_ALIGNMENT_LEFT, wide, sz, INKY)
	if gone: draw_string(Ui.font, Vector2(65, 40), "Sold out", HORIZONTAL_ALIGNMENT_LEFT, wide, 16, Color("#5a4a50")); return
	draw_texture_rect(DB.icon("coins"), Rect2(63, 25, 19, 19), false)
	draw_string(Ui.font, Vector2(85, 40), Ui.commas(price), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#8a2f1f") if can_pay else Color("#8a7a78"))
	draw_string(Ui.font, Vector2(65, 40), "%s left" % Ui.qty_text(qty), HORIZONTAL_ALIGNMENT_RIGHT, wide, 14, Color("#6a5a54"))
