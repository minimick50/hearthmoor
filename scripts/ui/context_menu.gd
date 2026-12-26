class_name ContextMenu
extends Control
## Everything that can be done just there: a card with each thing's name, and a patch for each thing you can do to it.

const PATCH := 28.0
const GAP := 6.0
const WIDE := 236.0
var _w := WIDE
var list: Array = []
var hot := -1
var _spots: Array[Rect2] = []
var _heads: Array = []
var _box: StyleBoxTexture

func _ready() -> void:
	visible = false
	z_index = 50
	_box = Ui.stone("dark")

static func _wide(t: String) -> float: return Ui.font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x + 22.0

func open(at: Vector2, entries: Array) -> void:
	var all: Array = entries.duplicate()
	# Things that belong to the same name are kept together, in the order that the names came up.
	var names: Array = []
	for e: Dictionary in all: if not e.get("target", "") in names: names.append(e.get("target", ""))
	var order: Array = []
	for n: String in names: order.append_array(all.filter(func(e: Dictionary) -> bool: return e.get("target", "") == n))
	var room := get_viewport_rect().size.y - 40.0
	var fit := _lay(order)
	if size.y > room:
		# In a crowd the card can be taller than the screen. What does not fit is one more click away.
		var n := order.size()
		while n > 1 and size.y > room - PATCH - 12.0: n -= 1; _lay(order.slice(0, n))
		var rest := order.slice(n)
		fit = _lay(order.slice(0, n) + [{"verb": "And %d more..." % rest.size(), "target": "", "more": true, "ui": true, "fn": func() -> void: open.call_deferred(at, rest)}])
	list = fit
	var v := get_viewport_rect().size
	position = Vector2(clampf(at.x - size.x / 2.0, 4, v.x - size.x - 4), clampf(at.y - 24, 4, v.y - size.y - 4)).floor()
	hot = -1
	visible = true
	queue_redraw()

## Works out where everything goes, and how big the card is.
func _lay(rows: Array) -> Array:
	_spots.clear()
	_heads.clear()
	# Only as wide as it needs to be.
	var most := 0.0
	var row := 0.0
	for i in rows.size():
		var e: Dictionary = rows[i]
		row = _wide(Ui.deed(e.verb)) if i == 0 or rows[i - 1].get("target", "") != e.get("target", "") else row + GAP + _wide(Ui.deed(e.verb))
		most = maxf(most, maxf(row, _wide(e.get("target", "")) - 14.0))
	_w = clampf(most + 28.0, 110.0, WIDE)
	var y := 14.0
	var x := 14.0
	var last: Variant = null
	for i in rows.size():
		var e: Dictionary = rows[i]
		var n: String = e.get("target", "")
		var w := _wide(Ui.deed(e.verb))
		if last == null or n != last:
			if last != null: y += PATCH + 8.0
			x = 14.0
			if n != "": _heads.append([n, e.get("col", "#ffffff"), y + 14.0]); y += 20.0
			last = n
		elif x + w > _w - 13.0: x = 14.0; y += PATCH + 4.0
		_spots.append(Rect2(x, y, minf(w, _w - 28.0), PATCH))
		x += w + GAP
	size = Vector2(_w, y + PATCH + 18.0)
	return rows

## Where each patch is, for a controller.
func spots() -> Array: return _spots.slice(0, list.size())

## The middle of an entry's patch, on the screen.
func spot(i: int) -> Vector2: return global_position + _spots[i].get_center()

func _at(m: Vector2) -> int:
	for i in _spots.size(): if _spots[i].grow(2.0).has_point(m): return i
	return -1

func _process(_d: float) -> void:
	# A finger does not hover. The card stays until something on it, or beside it, is tapped.
	if not visible or Fingers.used: return
	if Pad.on:
		var i := int(Pad.one.spot.get("i", -1)) if Pad.one.spot.get("c") == self else -1
		if i != hot: hot = i; queue_redraw()
		return
	var m := get_local_mouse_position()
	if not Rect2(Vector2.ZERO, size).grow(26).has_point(m): visible = false; return
	var h := _at(m)
	if h != hot: hot = h; queue_redraw()

func _draw() -> void:
	draw_style_box(_box, Rect2(Vector2.ZERO, size))
	for h: Array in _heads:
		var c := Ui.bright(Color(h[1]))
		draw_string(Ui.font, Vector2(16, h[2]), h[0], HORIZONTAL_ALIGNMENT_LEFT, _w - 30.0, 17, c)
	for i in list.size():
		var r := _spots[i]
		draw_style_box(Ui.button_box(Color("#c98f2c") if i == hot else (Color("#b9522f") if i == 0 else Color("#574271"))), r)
		draw_string(Ui.font, r.position + Vector2(11, 18), Ui.deed(list[i].verb), HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 16.0, 17, Color.WHITE if i in [hot, 0] else Ui.CREAM)

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed:
		accept_event()
		if ev.button_index != MOUSE_BUTTON_LEFT: visible = false; return
		choose(_at(ev.position))

func choose(h: int) -> void:
	if h < 0 or h >= list.size(): return
	visible = false
	var e: Dictionary = list[h]
	var world_action: bool = not e.get("ui", false)
	if world_action and e.verb != "Examine": Game.hud.close_windows()
	e.fn.call()
	if world_action: Game.hud.clear_selection()
