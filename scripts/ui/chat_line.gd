class_name ChatLine
extends Control
## The line that you talk on. It is always there, under the notes at the bottom left: Enter or a tap to begin, Enter or Send to say it.
## Whoever is in the room hears it. With nobody in the room it is only said out loud.

const SIZE := Vector2(Notes.WIDE, 34)
var hud: Hud
var box: LineEdit
var _send: Button
var _home := Vector2.ZERO

func _init() -> void:
	size = SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _ready() -> void:
	box = LineEdit.new()
	box.size = SIZE
	box.max_length = Together.MOST
	box.add_theme_font_size_override("font_size", 17)
	box.add_theme_stylebox_override("normal", Ui.box(Color("#241a31", 0.86), Color("#8a6fae"), 2, 7))
	box.add_theme_color_override("font_placeholder_color", Color("#e2d6ee"))
	box.context_menu_enabled = false
	add_child(box)
	_send = Ui.patch(self, "Send", Rect2(SIZE.x - 64, 0, 64, SIZE.y), func() -> void: say(box.text), "ember", 16)
	_send.visible = false
	box.text_submitted.connect(say)
	box.focus_entered.connect(_begin)
	box.focus_exited.connect(_end)
	box.gui_input.connect(func(ev: InputEvent) -> void: if ev is InputEventKey and ev.pressed and ev.keycode == KEY_ESCAPE: box.clear(); leave(); get_viewport().set_input_as_handled())
	visibility_changed.connect(_hint)
	_hint()

func busy() -> bool: return box.has_focus()

func talk() -> void:
	if Pad.on and is_visible_in_tree(): Pad.one.keys.open(box)
	elif is_visible_in_tree(): box.grab_focus()

func leave() -> void: if busy(): box.release_focus()

func say(s: String) -> void:
	box.clear()
	leave()
	Together.one.speak(s)

## Where it lives when nobody is typing.
func home(at: Vector2) -> void:
	_home = at
	_place()

## A phone puts its keyboard over the bottom half of the screen, so there the line goes up to the top while it is being used.
func _place() -> void: position = Vector2((hud.root.get_viewport_rect().size.x - SIZE.x) / 2.0, 74).floor() if busy() and Fingers.used else _home

func _hint() -> void: box.placeholder_text = "Say something" if busy() else Fingers.way("Press Enter to talk", "Tap here to talk", "D-pad right to talk")

func _begin() -> void:
	box.size.x = SIZE.x - 68
	_send.visible = true
	_hint()
	_place.call_deferred()
	hud.chat.open = true
	hud.chat.queue_redraw()

func _end() -> void:
	box.size.x = SIZE.x
	_send.visible = false
	_hint()
	_place.call_deferred()
	hud.chat.open = false
	hud.chat.queue_redraw()
