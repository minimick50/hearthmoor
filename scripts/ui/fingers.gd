class_name Fingers
extends Node
## Fingers on a phone or tablet, turned into the mouse that the rest of the game knows about.
## Tap: a click. Press and hold: the right-click menu, and whatever a mouse would be told if it rested there. Drag on the world: turn the camera. Two fingers: zoom.
## Drag on a window or an item: the same as dragging it with the mouse. Drag a list: it goes with the finger, and after a flick it runs on for a while.

const HOLD := 420      # thousandths of a second
## A hold also has to last this many frames. On a slow phone the first movement of a drag can arrive late.
const FRAMES := 7
const SLIP := 12.0

var main: Node3D
## True once somebody has touched the screen. Laptops can have a touch screen that nobody uses.
static var used := false
## The word for each kind of click, for the hand that is doing it.
static func tap() -> String: return way("Left-click", "Tap", "Press A on")
static func hold() -> String: return way("right-click", "press and hold", "press X on")
## One way of saying it for a mouse and keys, one for fingers and one for a controller.
static func way(mouse: String, finger: String, pad: String) -> String: return pad if Pad.on else (finger if used else mouse)

## Whatever is said about clicking, for somebody who has nothing to click with. A lock that shuts with a click still does.
static var _click: RegEx
static func words(s: String) -> String:
	if not (used or Pad.on) or not "lick" in s: return s
	if _click == null: _click = RegEx.create_from_string("\\b(Left-c|left-c|C|c)lick (?=(the|any|them|on|to|it|her|him|a|an|two|one|again|something|somebody|anywhere|your|that|this|and)\\b)")
	if Pad.on:
		s = s.replace("Right-click", "Press X on").replace("right-click", "press X on")
		for m in _click.search_all(s): s = s.replace(m.get_string(), ("Press A " if m.get_string(1) in ["C", "Left-c"] else "press A ") + ("" if m.get_string(2) in ["on", "to", "again", "anywhere"] else "on "))
		return s
	s = s.replace("Right-click", "Press and hold").replace("right-click", "press and hold")
	for m in _click.search_all(s): s = s.replace(m.get_string(), "Tap " if m.get_string(1) in ["C", "Left-c"] else "tap ")
	return s

var _at: Dictionary = {}
var _start := Vector2.ZERO
var _since := 0
var _frames := 0
## "" nothing, "down" not decided yet, "turn" the camera, "scroll" a list, "drag" something on a panel, "done" waiting for the finger to lift.
var _mode := ""
var _gap := 0.0
var _list: ScrollContainer
## How fast the list is going, in dots a second, and where it has got to. The list itself only knows whole dots.
var _speed := 0.0
var _reel := 0.0
var _moved := 0
var _seen := 0
var _tip: PanelContainer

func _init(m: Node3D) -> void: main = m
func _ready() -> void: Input.emulate_mouse_from_touch = false

func _input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch:
		if not used:
			used = true
			if Game.hud and Game.hud.line: Game.hud.line._hint()
		get_viewport().set_input_as_handled()
		if ev.pressed: _down(ev.index, ev.position)
		else: _up(ev.index, ev.position)
	elif ev is InputEventScreenDrag:
		get_viewport().set_input_as_handled()
		_move(ev.index, ev.position, ev.position - _at.get(ev.index, ev.position))

func _down(i: int, p: Vector2) -> void:
	if is_instance_valid(_tip): _tip.queue_free()
	_at[i] = p
	# A finger on a list that's still running stops it, and presses nothing.
	var running := absf(_speed) > 0.0
	_speed = 0.0
	if _at.size() == 1:
		_start = p
		_since = Time.get_ticks_msec()
		_frames = 0
		_mode = "down"
		# A tap beside an open menu puts it away, and does nothing else.
		if Game.hud and Game.hud.menu_open() and not Game.hud.menu.get_global_rect().grow(6).has_point(p): Game.hud.menu.visible = false; _mode = "done"
		else:
			_point(p)
			if running and is_instance_valid(_list) and _list.is_visible_in_tree() and _list.get_global_rect().has_point(p): _mode = "held"
	elif _at.size() == 2:
		if _mode == "drag": _button(MOUSE_BUTTON_LEFT, false, _start)
		_mode = "pinch"
		_gap = _spread()

func _spread() -> float:
	var l: Array = _at.values()
	return maxf(20.0, (l[0] as Vector2).distance_to(l[1]))

func _move(i: int, p: Vector2, by: Vector2) -> void:
	_at[i] = p
	match _mode:
		"down":
			if p.distance_to(_start) < SLIP: return
			if main.playing and not Scene.playing and not Game.hud.mouse_over_ui(_start) and not Game.hud.menu_open(): _mode = "turn"; return
			# Up or down over a list scrolls it, wherever the finger is. Sideways picks up what is under it, to move it to a tab of the bank.
			_list = _list_at() if absf(p.y - _start.y) > absf(p.x - _start.x) else null
			if _list != null: _begin_scroll(p.y - _start.y); return
			_mode = "drag"
			_button(MOUSE_BUTTON_LEFT, true, _start)
			_point(p, p - _start, MOUSE_BUTTON_MASK_LEFT)
		"turn":
			main.yaw -= by.x * 0.35
			main.pitch += by.y * 0.25
		"held": if p.distance_to(_start) >= SLIP: _begin_scroll(p.y - _start.y)
		"scroll": _scroll(by.y)
		"drag": _point(p, by, MOUSE_BUTTON_MASK_LEFT)
		"pinch":
			if _at.size() < 2: return
			var g := _spread()
			if absf(g - _gap) < 2.0: return
			var mid: Vector2 = ((_at.values()[0] as Vector2) + _at.values()[1]) / 2.0
			if Game.hud.mouse_over_ui(mid):
				# Over a map or a list, two fingers are the mouse wheel.
				if absf(g / _gap - 1.0) < 0.12: return
				var w := MOUSE_BUTTON_WHEEL_UP if g > _gap else MOUSE_BUTTON_WHEEL_DOWN
				_button(w, true, mid)
				_button(w, false, mid)
			else: main.zoom = clampf(main.zoom * _gap / g, 5.0, 30.0 if Game.aboard else 24.0)
			_gap = g

func _begin_scroll(by: float) -> void:
	_mode = "scroll"
	_reel = _list.scroll_vertical
	_speed = 0.0
	_moved = Time.get_ticks_usec()
	_scroll(by)

func _scroll(by: float) -> void:
	if not is_instance_valid(_list): return
	var now := Time.get_ticks_usec()
	var t := clampf((now - _moved) / 1000000.0, 0.004, 0.1)
	_moved = now
	_seen = Engine.get_process_frames()
	_speed = lerpf(_speed, -by / t, 0.45)
	_reel = clampf(_reel - by, 0.0, _end())
	_list.scroll_vertical = roundi(_reel)

func _end() -> float: return maxf(0.0, _list.get_v_scroll_bar().max_value - _list.get_v_scroll_bar().page)

## The list after a flick: it runs on, slower and slower, until it stops or comes to its end.
func _run_on(delta: float) -> void:
	if not is_instance_valid(_list) or not _list.is_visible_in_tree(): _speed = 0.0; return
	_reel += _speed * delta
	_speed *= exp(-delta * 2.4)
	if _reel <= 0.0 or _reel >= _end() or absf(_speed) < 24.0: _speed = 0.0
	_reel = clampf(_reel, 0.0, _end())
	_list.scroll_vertical = roundi(_reel)

## The list under the finger, if it is longer than the space it has. A finger on its scroll bar drags the bar.
func _list_at() -> ScrollContainer:
	var c: Node = get_viewport().gui_get_hovered_control()
	if c is ScrollBar: return null
	while c != null and not c is ScrollContainer: c = c.get_parent()
	var l := c as ScrollContainer
	return l if l != null and l.get_v_scroll_bar().max_value > l.get_v_scroll_bar().page + 1.0 else null

func _up(i: int, p: Vector2) -> void:
	_at.erase(i)
	match _mode:
		"down":
			_button(MOUSE_BUTTON_LEFT, true, p)
			_button(MOUSE_BUTTON_LEFT, false, p)
		"drag": if _at.is_empty(): _button(MOUSE_BUTTON_LEFT, false, p)
		# A finger that rested before it was lifted didn't flick. On a slow phone one picture can take as long as a rest.
		"scroll": if (Time.get_ticks_usec() - _moved > 90000 and Engine.get_process_frames() - _seen > 2) or absf(_speed) < 160.0: _speed = 0.0
	_mode = "" if _at.is_empty() else "done"

func _process(delta: float) -> void:
	if _speed != 0.0 and _mode != "scroll": _run_on(delta)
	if _mode != "down": return
	_frames += 1
	if _frames < FRAMES or Time.get_ticks_msec() - _since < HOLD: return
	_mode = "done"
	_button(MOUSE_BUTTON_RIGHT, true, _start)
	_button(MOUSE_BUTTON_RIGHT, false, _start)
	Input.vibrate_handheld(25)
	_tell(_start)

## The card that a mouse gets by resting on something. A finger gets it by holding, next to the menu if there is one, and it stays until the next touch.
func _tell(p: Vector2) -> void:
	var c: Control = get_viewport().gui_get_hovered_control()
	var t := ""
	while c != null:
		t = c.get_tooltip(c.get_global_transform_with_canvas().affine_inverse() * p)
		if t != "": break
		c = c.get_parent() as Control
	if t == "": return
	var inside: Control = c.call("_make_custom_tooltip", t) if c.has_method("_make_custom_tooltip") else null
	if inside == null:
		var l := Label.new()
		l.text = t
		l.add_theme_font_override("font", Ui.font)
		l.add_theme_font_size_override("font_size", 17)
		l.add_theme_color_override("font_color", Color("#2a1f14"))
		if t.length() > 34: l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = 240
		inside = l
	# The menu opens a moment later.
	for i in 2: await get_tree().process_frame
	var hud: Hud = Game.hud
	if hud == null: inside.queue_free(); return
	_tip = PanelContainer.new()
	_tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tip.z_index = 51
	_tip.add_theme_stylebox_override("panel", Ui.box(Color("#efe3cb"), Color("#8a6248"), 2, 9))
	_tip.add_child(inside)
	hud.root.add_child(_tip)
	await get_tree().process_frame
	if not is_instance_valid(_tip): return
	var by := hud.menu.get_global_rect() if hud.menu_open() else Rect2(p - Vector2(30, 30), Vector2(60, 60))
	var room := hud.root.get_viewport_rect().size
	var s := _tip.get_combined_minimum_size()
	_tip.size = s
	var at := Vector2(by.position.x - s.x - 6.0, by.position.y)
	if at.x < 4.0: at.x = by.end.x + 6.0
	if at.x + s.x > room.x - 4.0: at = Vector2(by.get_center().x - s.x / 2.0, by.position.y - s.y - 6.0)
	_tip.position = Vector2(clampf(at.x, 4.0, maxf(4.0, room.x - s.x - 4.0)), clampf(at.y, 4.0, maxf(4.0, room.y - s.y - 4.0))).floor()

# ---------------------------------------------------------------- the pretend mouse
## Events go in at the window, before the picture is stretched to fit it.
func _place(e: InputEventMouse, p: Vector2) -> void:
	e.position = get_viewport().get_screen_transform() * p
	e.global_position = e.position

func _point(p: Vector2, by := Vector2.ZERO, mask := 0) -> void:
	var e := InputEventMouseMotion.new()
	_place(e, p)
	e.relative = get_viewport().get_screen_transform().basis_xform(by)
	e.button_mask = mask
	Input.parse_input_event(e)

func _button(b: int, on: bool, p: Vector2) -> void:
	var e := InputEventMouseButton.new()
	_place(e, p)
	e.button_index = b as MouseButton
	e.pressed = on
	e.button_mask = (MOUSE_BUTTON_MASK_LEFT if b == MOUSE_BUTTON_LEFT else (MOUSE_BUTTON_MASK_RIGHT if b == MOUSE_BUTTON_RIGHT else 0)) if on else 0
	Input.parse_input_event(e)
