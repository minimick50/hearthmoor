class_name Speech
extends Control
## Conversations. What somebody says is in a bubble over their head, out in the world, and your answers are patches along the bottom.

var hud: Hud
var bubble: Panel
var answers: Control
var _over: Mover
var _tail := PackedVector2Array()
var _mine := false
var _head := ""

func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false

func wipe() -> void:
	for c: Control in [bubble, answers]: if c != null: remove_child(c); c.queue_free()
	bubble = null
	answers = null
	_tail = PackedVector2Array()
	queue_redraw()

func covers(m: Vector2) -> bool:
	if not visible: return false
	if bubble != null and bubble.get_global_rect().has_point(m): return true
	return answers != null and answers.get_children().any(func(b: Control) -> bool: return b.get_global_rect().has_point(m))

## over: whoever is speaking, if they can be seen. look: how to draw their face when they cannot.
func say(who: String, text: String, over: Mover, look: Dictionary, me: bool, picture: String, on_next: Callable) -> void:
	wipe()
	visible = true
	_over = over
	_mine = me
	var face := over == null and not look.is_empty() and DisplayServer.get_name() != "headless"
	var left := 24.0 + (92.0 if face else (62.0 if picture != "" else 0.0))
	var wide := clampf(Ui.font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 6.0, 190.0, 380.0)
	bubble = Ui.panel(self, Rect2(0, 0, left + wide + 24.0, 100), "stone" if me else "parchment")
	var y := 18.0
	if who != "":
		var n := Ui.label(bubble, who, Vector2(left, 15), Ui.ORANGE if me else Color("#7f0000"), 21)
		n.add_theme_font_override("font", Ui.font_big)
		y = 42.0
	var l := Ui.label(bubble, text, Vector2(left, y), Ui.CREAM if me else Color.BLACK, 20, wide)
	l.add_theme_constant_override("line_spacing", 1)
	var tall := Ui.font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, wide, 20).y + 6.0
	var high := maxf(y + tall + 38.0, 118.0 if face else (92.0 if picture != "" else 0.0))
	bubble.size.y = high
	if picture != "": Ui.icon(bubble, DB.icon(picture), Vector2(22, (high - 46) / 2.0), 46)
	if face: Chathead.make(bubble, Vector2(14, (high - 104) / 2.0), Vector2(94, 100), false, func(m: CharModel) -> void: m.apply_look(look))
	var b := Ui.button(bubble, "Go on", Rect2(bubble.size.x - 88.0, high - 40.0, 70, 27), on_next, 16)
	b.add_theme_stylebox_override("normal", Ui.button_box(Color("#b9522f")))
	b.tooltip_text = Fingers.way("Space", "", "")
	_place()

func ask(head: String, options: Array, on_pick: Callable) -> void:
	if answers != null: remove_child(answers); answers.queue_free(); answers = null
	# The question that is being answered stays where it is. Anything else is asked by nobody in particular.
	if bubble != null and head in ["You say:", ""]:
		for b: Node in bubble.find_children("*", "Button", true, false): (b as Button).visible = false
	else:
		wipe()
		_over = null
		_mine = false
		var w := clampf(Ui.font.get_string_size(head, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 52.0, 200.0, 440.0)
		var h := Ui.font.get_multiline_string_size(head, HORIZONTAL_ALIGNMENT_CENTER, w - 48.0, 20).y
		bubble = Ui.panel(self, Rect2(0, 0, w, h + 36.0), "parchment")
		if head != "": Ui.label(bubble, head, Vector2(24, 15), Color.BLACK, 20, w - 48.0, HORIZONTAL_ALIGNMENT_CENTER)
		else: bubble.visible = false
	visible = true
	answers = Control.new()
	answers.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(answers)
	for i in options.size():
		var t: String = options[i]
		var w := Ui.font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x + 46.0
		var b := Ui.patch(answers, t, Rect2(0, 0, maxf(w, 84.0), 40), func() -> void: on_pick.call(i), "heather" if i > 0 else "ember", 19)
		b.tooltip_text = Fingers.way("Key %d" % (i + 1), "", "")
	_place()

func _process(_d: float) -> void: if visible: _place()

func _place() -> void:
	var v := get_viewport_rect().size
	var room := Rect2(12, 78, v.x - (Hud.RIGHT if hud != null and hud.side.visible else 60.0) - 24, v.y - 78 - 84)
	# The answers, in as many rows as they need, with the last row just over the belt.
	var top := room.end.y
	if answers != null:
		var rows: Array = [[]]
		var used := 0.0
		for b: Control in answers.get_children():
			if used > 0.0 and used + b.size.x > room.size.x: rows.append([]); used = 0.0
			rows[-1].append(b)
			used += b.size.x + 10.0
		top = room.end.y - rows.size() * 46.0
		for k in rows.size():
			var w := -10.0
			for b: Control in rows[k]: w += b.size.x + 10.0
			var x := room.position.x + (room.size.x - w) / 2.0
			for b: Control in rows[k]: b.position = Vector2(x, top + k * 46.0).floor(); x += b.size.x + 10.0
	_tail = PackedVector2Array()
	if bubble != null:
		var at := Vector2(room.get_center().x, top - 24.0)
		var seen := false
		if is_instance_valid(_over) and _over.is_inside_tree() and _over.is_visible_in_tree():
			var cam: Camera3D = hud.main.cam
			var p := _over.global_position + Vector3(0, (_over.pick_height if _over.kind == "npc" else 1.95) + 0.12, 0)
			if not cam.is_position_behind(p): at = cam.unproject_position(p); seen = Rect2(Vector2.ZERO, v).has_point(at)
		var spot := (at - Vector2(bubble.size.x * (0.62 if not _mine else 0.38), bubble.size.y + 26.0)).clamp(room.position, Vector2(maxf(room.position.x, room.end.x - bubble.size.x), maxf(room.position.y, top - bubble.size.y - 14.0)))
		bubble.position = spot.floor()
		if seen and at.y > bubble.position.y + bubble.size.y + 4.0:
			var x := clampf(at.x, bubble.position.x + 40.0, bubble.position.x + bubble.size.x - 40.0)
			var y := bubble.position.y + bubble.size.y - 3.0
			_tail = PackedVector2Array([Vector2(x - 12, y), Vector2(x + 14, y), Vector2(lerpf(x, at.x, 0.8), minf(at.y - 2.0, y + 26.0))])
	queue_redraw()

func _draw() -> void:
	if _tail.is_empty(): return
	var c := Color("#3f3054") if _mine else Color("#efe3cb")
	var low := PackedVector2Array(Array(_tail).map(func(p: Vector2) -> Vector2: return p + Vector2(0, 3)))
	draw_colored_polygon(low, c.darkened(0.3))
	draw_colored_polygon(_tail, c)
	draw_polyline(_tail + PackedVector2Array([_tail[0]]), c, 1.0, true)
