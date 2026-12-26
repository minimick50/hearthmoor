class_name Party
extends Control
## Who is with you and how they are, under your own name. A click on somebody gives you what can be done for them.

const ROW := 25.0
var hud: Hud
var _over := -1

func _init() -> void:
	size = Vector2(250, 0)
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_exited.connect(func() -> void: _over = -1; queue_redraw())

func who() -> Array: return Together.one.friends.values() if Together.one != null else []

func _process(_d: float) -> void:
	var n := who().size()
	visible = n > 0 and hud.card.visible
	if not visible: return
	size.y = n * ROW
	var y := 108.0
	for c: Control in [hud.mini_root, hud.sea_panel]: if c.visible: y = maxf(y, c.position.y + c.size.y + 8.0)
	position = Vector2(12, y)
	queue_redraw()

func _draw() -> void:
	var l := who()
	for i in l.size():
		var f: Friend = l[i]
		var r := Rect2(0, i * ROW, size.x, ROW - 3.0)
		draw_style_box(Ui.box(Color("#33264a") if i == _over else Color("#241a31", 0.88), Color("#8a6fae") if i == _over else Color("#5a4676"), 1, 4), r)
		draw_string(Ui.font, r.position + Vector2(8, 16), f.called, HORIZONTAL_ALIGNMENT_LEFT, 118, 16, Color("#a8f0d8") if f.hp > 0 or not f.told_hp else Color("#c08a8a"))
		if not f.told_hp: continue
		var at := Rect2(r.position + Vector2(130, 6), Vector2(82, 10))
		var k := clampf(float(f.hp) / maxi(1, f.max_hp), 0.0, 1.0)
		draw_rect(at.grow(1.5), Color("#1c1328"))
		if k > 0.0: draw_rect(Rect2(at.position, Vector2(at.size.x * k, at.size.y)), Color("#d4563a").lerp(Color("#8fbf6a"), clampf(k * 1.4 - 0.2, 0.0, 1.0)))
		draw_string(Ui.font, r.position + Vector2(218, 16), str(f.hp), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Ui.CREAM)

## Where everybody is, for a controller.
func spots() -> Array: return range(who().size()).map(func(i: int) -> Rect2: return Rect2(0, i * ROW, size.x, ROW - 3.0))

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseMotion:
		var i := int(ev.position.y / ROW)
		if i != _over: _over = i; queue_redraw()
	elif ev is InputEventMouseButton and ev.pressed and ev.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		var l := who(); var i := int(ev.position.y / ROW)
		if i >= 0 and i < l.size():
			var f: Friend = l[i]
			hud.open_menu(ev.global_position, f.options().map(func(o: String) -> Dictionary: return {"verb": o, "target": f.called, "col": "#8fe0c8", "fn": func() -> void: if is_instance_valid(f): Together.one.do(f, o)}))
		accept_event()
