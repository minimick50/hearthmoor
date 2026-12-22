class_name ItemSlot
extends Control
## One square that shows an item. `entries` returns its menu; the first entry is the left-click action.

var item := ""
var qty := 0
var entries := Callable()
var index := -1
var selected := false
var back := ""
var dim := false
var frame := false
var hud: Node
var _down := false

func _init() -> void:
	custom_minimum_size = Vector2(46, 40)
	size = custom_minimum_size

func put(id: String, n: int) -> void:
	item = id
	qty = n
	queue_redraw()

func _draw() -> void:
	if frame: draw_style_box(Ui.box(Color("#3a3227"), Color("#1c1710"), 1), Rect2(Vector2.ZERO, size))
	var p := ((size - Vector2(36, 36)) / 2.0).floor()
	if item == "":
		if back != "": draw_texture_rect(DB.icon(back), Rect2(p, Vector2(36, 36)), false, Color(0, 0, 0, 0.35))
		return
	if selected: draw_rect(Rect2(Vector2.ONE, size - Vector2(2, 2)), Color.WHITE, false, 1)
	draw_texture_rect(DB.icon(item), Rect2(p, Vector2(36, 36)), false, Color(1, 1, 1, 0.35 if dim else 1.0))
	if DB.stackable(item) or qty != 1:
		var t := Ui.qty_text(qty)
		draw_string(Ui.font, Vector2(2, 12), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.BLACK)
		draw_string(Ui.font, Vector2(1, 11), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Ui.qty_color(qty))

func _gui_input(ev: InputEvent) -> void:
	if not ev is InputEventMouseButton: return
	if ev.button_index == MOUSE_BUTTON_LEFT:
		if ev.pressed: _down = true
		elif _down:
			_down = false
			if Rect2(Vector2.ZERO, size).has_point(ev.position) and entries.is_valid():
				var e: Array = entries.call()
				if ev.shift_pressed and Settings.read("shift_drop"):
					for d: Dictionary in e: if d.verb == "Drop": d.fn.call(); accept_event(); return
				if not e.is_empty(): e[0].fn.call()
		accept_event()
	elif ev.button_index == MOUSE_BUTTON_RIGHT and ev.pressed:
		if entries.is_valid():
			var e: Array = entries.call()
			if not e.is_empty(): Game.hud.open_menu(get_global_mouse_position(), e)
		accept_event()

func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_ENTER and Game.hud and entries.is_valid():
		var e: Array = entries.call()
		if not e.is_empty(): Game.hud.set_action_text(e, true)
	elif what == NOTIFICATION_MOUSE_EXIT and Game.hud: Game.hud.set_action_text([], true)

func _get_drag_data(_at: Vector2) -> Variant:
	if index < 0 or item == "" or Game.hud.mode != "": return null
	_down = false
	var t := TextureRect.new()
	t.texture = DB.icon(item)
	t.modulate.a = 0.8
	t.position = Vector2(-18, -18)
	var c := Control.new()
	c.add_child(t)
	set_drag_preview(c)
	return {"slot": index}

func _can_drop_data(_at: Vector2, d: Variant) -> bool: return index >= 0 and d is Dictionary and d.has("slot")

func _drop_data(_at: Vector2, d: Variant) -> void:
	var a: int = d.slot
	var t = Game.inv[a]
	Game.inv[a] = Game.inv[index]
	Game.inv[index] = t
	Game.inv_changed.emit()
