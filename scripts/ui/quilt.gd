class_name Quilt
extends Control
## A quilt, drawn: a square of cloth for everything that has been done, and a pencilled square for everything that hasn't. Rest on one to see which it is.

const CLOTH := ["#b8433a", "#3f7a8a", "#d08a3a", "#5a7a3a", "#7a4a8a", "#c8b06a", "#2f5a8a", "#a85a7a", "#4a8a6a", "#8a5a3a"]
var id := ""
var all: Array = []
var words := {}
var _cols := 1
var _cell := 40.0
var _off := Vector2.ZERO
var _at := -1

func show_quilt(d: String, r: Rect2) -> void:
	id = d
	all = Goals.patches(d)
	position = r.position
	size = r.size
	# As big as they can be and still all fit.
	_cell = 0.0
	for c in range(1, all.size() + 1):
		var side := minf(minf(r.size.x / c, r.size.y / ceili(all.size() / float(c))), 74.0)
		if side > _cell + 0.01: _cell = side; _cols = c
	_cell = floorf(_cell)
	_off = ((r.size - Vector2(_cols, ceili(all.size() / float(_cols))) * _cell) / 2.0).floor()
	mouse_exited.connect(func() -> void: point(-1))

## Where the patches are, for a controller.
func spots() -> Array: return range(all.size()).map(func(i: int) -> Rect2: return Rect2(_off + Vector2(i % _cols, i / _cols) * _cell, Vector2(_cell, _cell)))

func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouse): return
	var p: Vector2 = ((e as InputEventMouse).position - _off) / _cell
	var i := int(p.y) * _cols + int(p.x) if p.x >= 0 and p.y >= 0 and p.x < _cols else -1
	point(i if i < all.size() else -1)
	if e is InputEventMouseButton and e.pressed and words.has(_at):
		var s: Node = (words[_at] as Label).get_parent()
		while s != null and not s is ScrollContainer: s = s.get_parent()
		if s: (s as ScrollContainer).ensure_control_visible(words[_at])

func point(i: int) -> void:
	if i == _at: return
	if words.has(_at): (words[_at] as Label).remove_theme_stylebox_override("normal")
	_at = i
	if words.has(i): (words[i] as Label).add_theme_stylebox_override("normal", Ui.box(Color(0.96, 0.74, 0.33, 0.35), Color(0, 0, 0, 0), 0))
	tooltip_text = "" if i < 0 else all[i][1] + Goals.progress(all[i])
	queue_redraw()

func _draw() -> void:
	var rows := ceili(all.size() / float(_cols))
	draw_rect(Rect2(_off - Vector2(5, 5), Vector2(_cols, rows) * _cell + Vector2(10, 10)), Color("#4a3428"))
	for i in _cols * rows:
		var r := Rect2(_off + Vector2(i % _cols, i / _cols) * _cell, Vector2(_cell, _cell))
		var done: bool = i < all.size() and Goals.is_done(all[i][0])
		var c := Color(CLOTH[(i * 7 + i / _cols * 3 + absi(hash(id))) % CLOTH.size()])
		if i >= all.size():
			# Nothing goes here. It is only cloth.
			draw_rect(r.grow(-1), Color("#d8c8a4")); continue
		draw_rect(r.grow(-1), c if done else Color("#efe4c8"))
		if done:
			# A pattern in it: spots, stripes or checks.
			match (i + absi(hash(id))) % 4:
				0: for k in 3: for j in 3: draw_circle(r.position + Vector2(k + 0.5, j + 0.5) * _cell / 3.0, _cell * 0.05, c.lightened(0.25))
				1: for k in 4: draw_rect(Rect2(r.position + Vector2((k + 0.3) * _cell / 4.0, 1), Vector2(_cell * 0.09, _cell - 2)), c.lightened(0.16))
				2: for k in 2: draw_rect(Rect2(r.position + Vector2(k, k) * _cell / 2.0 + Vector2(1, 1), Vector2(_cell / 2.0 - 1, _cell / 2.0 - 1)), c.darkened(0.12))
		_stitch(r.grow(-4), Color("#fbf3dc") if done else Color("#a8987a"))
		var s := minf(40.0, _cell * 0.66)
		draw_texture_rect(DB.icon(Goals.picture(all[i])), Rect2(r.get_center() - Vector2(s, s) / 2.0, Vector2(s, s)), false, Color.WHITE if done else Color(0.45, 0.36, 0.30, 0.34))
		if i == _at: draw_rect(r.grow(-1), Color("#ffd98a"), false, 3.0)

func _stitch(r: Rect2, c: Color) -> void:
	var p := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	for k in 4: draw_dashed_line(p[k], p[(k + 1) % 4], c, 1.6, 4.0)
