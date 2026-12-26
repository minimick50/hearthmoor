class_name PadKeys
extends Control
## A keyboard for somebody who has none: letters to go over with the stick. X rubs out, Y is a space, Start is Done.

const ROWS := ["1234567890", "qwertyuiop", "asdfghjkl'", "zxcvbnm,.?"]
var pad: Pad
var box: LineEdit
var big := false
var _panel: Panel
var _line: Label
var _letters: Array[Button] = []

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 40
	visible = false
	_panel = Ui.panel(self, Rect2(0, 0, 504, 268), "dark")
	_line = Ui.label(_panel, "", Vector2(26, 14), Ui.CREAM, 20, 452)
	_line.clip_text = true
	for y in ROWS.size(): for x in ROWS[y].length():
		var k: String = ROWS[y][x]
		var b := Ui.button(_panel, k, Rect2(24 + x * 46, 46 + y * 40, 42, 36), func() -> void: pass, 20)
		b.pressed.connect(func() -> void: type(b.text))
		_letters.append(b)
	Ui.button(_panel, "Capitals", Rect2(24, 208, 88, 38), shift, 17)
	Ui.button(_panel, "Space", Rect2(116, 208, 180, 38), func() -> void: type(" "), 17)
	Ui.button(_panel, "Rub out", Rect2(300, 208, 88, 38), rub, 17)
	Ui.button(_panel, "Done", Rect2(392, 208, 88, 38), done, 17).add_theme_stylebox_override("normal", Ui.button_box(Color("#b9522f")))

func open(b: LineEdit) -> void:
	box = b
	big = b.text == "" and b.max_length != 7
	visible = true
	var v := get_viewport_rect().size
	_panel.position = Vector2((v.x - _panel.size.x) / 2.0, v.y - _panel.size.y - 34.0).floor()
	_show()

func _show() -> void:
	if not is_instance_valid(box): shut(); return
	_line.text = box.text + "_" if box.text != "" else (box.placeholder_text if box != Game.hud.line.box else "Say something") + "..."
	_line.add_theme_color_override("font_color", Ui.CREAM if box.text != "" else Color("#a894c4"))
	for b in _letters: b.text = b.text.to_upper() if big else b.text.to_lower()

func _put(t: String) -> void:
	if not is_instance_valid(box): shut(); return
	if box.max_length > 0: t = t.left(box.max_length)
	box.text = t
	box.caret_column = t.length()
	box.text_changed.emit(t)
	_show()

func type(k: String) -> void:
	if not is_instance_valid(box): shut(); return
	_put(box.text + k)
	# A capital for the first letter, and then small ones.
	if big and k != " ": big = false; _show()

func rub() -> void: if is_instance_valid(box): _put(box.text.left(-1))
func shift() -> void: big = not big; _show()

func done() -> void:
	var b := box
	shut()
	if is_instance_valid(b): b.text_submitted.emit(b.text)

func shut() -> void:
	visible = false
	if is_instance_valid(box) and box == Game.hud.line.box: box.release_focus()
	box = null

func _process(_d: float) -> void:
	if visible and (not is_instance_valid(box) or not box.is_visible_in_tree() or not Pad.on): shut()
