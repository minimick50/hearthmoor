class_name ContextMenu
extends Control
## The right-click "What now?" menu.

var list: Array = []
var hot := -1
const ROW := 20

func _ready() -> void:
	visible = false
	z_index = 50

func open(at: Vector2, entries: Array) -> void:
	list = entries.duplicate()
	# In a crowd the list can be taller than the screen. What does not fit is one more click away.
	var room := int((get_viewport_rect().size.y - 32) / ROW) - 1
	if list.size() > room:
		var rest := list.slice(room - 1)
		list = list.slice(0, room - 1)
		list.append({"verb": "More...", "target": "(%d)" % rest.size(), "col": "#c0c0c0", "ui": true, "fn": func() -> void: open.call_deferred(at, rest)})
	list.append({"verb": "Cancel", "target": "", "col": "#ffffff", "fn": func() -> void: pass})
	var w := 130.0
	for e: Dictionary in list: w = maxf(w, Ui.font.get_string_size(e.verb + " " + e.get("target", ""), HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + 18)
	size = Vector2(w, 24 + list.size() * ROW)
	var v := get_viewport_rect().size
	position = Vector2(clampf(at.x - w / 2, 0, v.x - w), clampf(at.y - 6, 0, v.y - size.y))
	hot = -1
	visible = true
	queue_redraw()

func _process(_d: float) -> void:
	if not visible: return
	var m := get_local_mouse_position()
	if not Rect2(Vector2.ZERO, size).grow(14).has_point(m): visible = false; return
	var h := int((m.y - 22) / ROW) if m.y >= 22 and m.x > 0 and m.x < size.x else -1
	if h != hot: hot = h; queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#5d5447"))
	draw_rect(Rect2(Vector2.ZERO, size), Color.BLACK, false, 1)
	draw_rect(Rect2(2, 2, size.x - 4, 18), Color.BLACK)
	draw_string(Ui.font, Vector2(6, 16), "What now?", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#5d5447").lightened(0.35))
	draw_rect(Rect2(2, 21, size.x - 4, size.y - 23), Color.BLACK, false, 1)
	for i in list.size():
		var e: Dictionary = list[i]
		var y := 37 + i * ROW
		draw_string(Ui.font, Vector2(7, y + 1), e.verb, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.BLACK)
		draw_string(Ui.font, Vector2(6, y), e.verb, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.YELLOW if i == hot else Color.WHITE)
		var w := Ui.font.get_string_size(e.verb + " ", HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
		draw_string(Ui.font, Vector2(6 + w, y), e.get("target", ""), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(e.get("col", "#ffffff")))

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed:
		accept_event()
		if ev.button_index != MOUSE_BUTTON_LEFT: visible = false; return
		var h := int((ev.position.y - 22) / ROW)
		visible = false
		if ev.position.y >= 22 and h < list.size():
			var e: Dictionary = list[h]
			var world_action: bool = not e.get("ui", false) and e.verb != "Cancel"
			if world_action and e.verb != "Examine": Game.hud.close_windows()
			e.fn.call()
			if world_action: Game.hud.clear_selection()
