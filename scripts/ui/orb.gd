class_name Orb
extends Control
## One of the three threads on the name card: health, vows or breath. It gets shorter as it is used up.

var tex: Texture2D
var col := Color.RED
var value := 0
var frac := 1.0
var lit := false
var click := Callable()

func _init() -> void:
	size = Vector2(150, 20)

func show_value(v: int, f: float, on := false) -> void:
	if v == value and is_equal_approx(f, frac) and on == lit: return
	value = v
	frac = f
	lit = on
	queue_redraw()

func _draw() -> void:
	var bar := Rect2(20, 4, size.x - 54, 12)
	if tex: draw_texture_rect(tex, Rect2(0, 1, 17, 17), false, Color.WHITE if frac > 0.0 else Color(1, 1, 1, 0.4))
	var back := StyleBoxFlat.new()
	back.bg_color = Color("#1c1328")
	back.set_corner_radius_all(6)
	draw_style_box(back, bar)
	var full := bar.grow(-1.5)
	full.size.x *= clampf(frac, 0.0, 1.0)
	if full.size.x > 2.0:
		var front := StyleBoxFlat.new()
		front.bg_color = col.lightened(0.25) if lit else col
		front.set_corner_radius_all(5)
		draw_style_box(front, full)
		# It is spun from wool, so it has a twist in it.
		var x := full.position.x + 3.0
		while x < full.end.x - 4.0:
			draw_line(Vector2(x, full.end.y - 1.5), Vector2(x + 3.0, full.position.y + 1.5), front.bg_color.lightened(0.28), 1.0, true)
			x += 5.0
	draw_string(Ui.font, Vector2(size.x - 30, 15), str(value), HORIZONTAL_ALIGNMENT_LEFT, 32, 17, Color("#ff9a78") if frac < 0.3 else Ui.CREAM)

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and click.is_valid(): click.call(); accept_event()
