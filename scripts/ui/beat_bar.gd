class_name BeatBar
extends Control
## The three answers to a heavy blow, just over the belt, and the thread that shows how far into the swing of it you are.

var hud: Hud
var _patches: Dictionary = {}
var _work: Button
var _best := ""

func setup(h: Hud) -> void:
	hud = h
	size = Vector2(420, 74)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var x := 0.0
	for k: String in Beat.KEYS:
		var b := Ui.patch(self, "", Rect2(x, 22, 134, 44), func() -> void: Beat.answer(k), "heather", 18)
		b.button_down.connect(func() -> void: Beat.answer(k))
		_patches[k] = b
		x += 143.0
	_work = Ui.patch(self, "", Rect2(size.x / 2.0 - 100, 22, 200, 44), func() -> void: Stroke.strike(), "moss", 18)
	_work.button_down.connect(func() -> void: Stroke.strike())

func covers(m: Vector2) -> bool: return _work.is_visible_in_tree() and _work.get_global_rect().has_point(m) or _patches.brace.is_visible_in_tree() and _patches.values().any(func(b: Button) -> bool: return b.get_global_rect().has_point(m))

func _process(d: float) -> void:
	var n := Beat.coming()
	var on := n != null
	Stroke.frame(d)
	_work.visible = not on and Stroke.left > 0.0
	if _work.visible: _work.text = Fingers.way("Space  %s", "%s", "A  %s") % Stroke.cue()
	for k: String in _patches:
		var b: Button = _patches[k]
		b.visible = on
		if not on: continue
		b.text = Fingers.way("%s  %s" % [Beat.KEYS[k], Beat.NAMES[k]], Beat.NAMES[k], "%s  %s" % [Beat.PADS[k], Beat.NAMES[k]])
		b.disabled = n.tell.answer != ""
	# The one that suits what is coming is the warm one.
	var best := ("brace" if n.tell.kind == "melee" else "step") if on else ""
	if best != _best and best != "":
		_best = best
		for k: String in _patches: _patches[k].add_theme_stylebox_override("normal", Ui.felt("chip_ember" if k == best else "chip_heather"))
	queue_redraw()

func _draw() -> void:
	var fight := Beat.swing > 0 or Beat.coming() != null
	if not fight and Stroke.row <= 0 and Stroke.left <= 0.0: return
	var c := size.x / 2.0
	draw_line(Vector2(c - 74, 10), Vector2(c + 74, 10), Color("#1c1328"), 5.0, true)
	draw_line(Vector2(c - 74, 10), Vector2(c + 74, 10), Color("#a894c4"), 2.0, true)
	for i in Beat.FULL:
		var p := Vector2(c - 60 + i * 30, 10)
		var on := i < (Beat.swing if fight else Stroke.row)
		draw_circle(p, 7.5, Color("#1c1328"), true, -1, true)
		draw_circle(p, 5.5, ((Color("#ff8a50") if Beat.swing >= Beat.FULL else Ui.ORANGE) if fight else Color("#b4dc86")) if on else Color("#4b3963"), true, -1, true)
