class_name Orb
extends Control
## A small round gauge for Hitpoints, Prayer or run energy.

var tex: Texture2D
var col := Color.RED
var value := 0
var frac := 1.0
var lit := false
var click := Callable()

func _init() -> void:
	size = Vector2(62, 30)

func show_value(v: int, f: float, on := false) -> void:
	if v == value and is_equal_approx(f, frac) and on == lit: return
	value = v
	frac = f
	lit = on
	queue_redraw()

func _draw() -> void:
	draw_style_box(Ui.box(Color("#3a3227"), Color("#17130d"), 2), Rect2(0, 3, 40, 24))
	var c := Vector2(46, 15)
	draw_circle(c, 15, Color("#17130d"))
	draw_circle(c, 13, Color("#2a231a"))
	var pts := PackedVector2Array()
	var h := 13.0 - 26.0 * clampf(frac, 0, 1)
	for i in 33:
		var a := i * TAU / 32.0
		var p := Vector2(cos(a), sin(a)) * 13.0
		pts.append(c + Vector2(p.x, maxf(p.y, h)))
	if frac > 0.02 and Geometry2D.triangulate_polygon(pts).size() > 0: draw_colored_polygon(pts, col.lightened(0.25) if lit else col)
	if tex: draw_texture_rect(tex, Rect2(c - Vector2(9, 9), Vector2(18, 18)), false)
	var t := str(value)
	var w := Ui.font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
	var tc := Color("#ff3020").lerp(Color.YELLOW, minf(1, frac * 2)).lerp(Color.GREEN, maxf(0, frac * 2 - 1))
	draw_string(Ui.font, Vector2(17 - w / 2, 21), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, tc)

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and click.is_valid(): click.call()
