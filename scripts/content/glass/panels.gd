extends Panel
## Two puzzles that are easier to look at than to read about: Idris's jugs, and the light tables in the tower.

## a and b are mirrors that do not turn: a leans like /, b like \. m turns. # is stone, F is the lock. The light comes in at the top.
const BOARDS := {
	2: {"rows": ["m.....m", "...#...", "maF...a", ".......", ".##...."], "in": 1},
	5: {"rows": [".#......", "m...m...", "...b.a..", "...#....", ".#..F..b", "m.m#...."], "in": 2},
	8: {"rows": ["......#..", "m....m#a.", "..#.a.#..", "b.m..m..F", "..mm.....", ".....a#.."], "in": 3}}
const CELL := 42.0

static var open: Panel
static var _from := Vector2i.ZERO

var kind := ""
var board := 0
## Which way each turning mirror leans, in reading order: true is /.
var turns: Array = []
var eight := 0
var five := 0
var won := Callable()
var _text: Label

static func shut() -> void:
	if is_instance_valid(open): open.queue_free()
	open = null

## Walking away puts it down.
static func tick() -> void: if is_instance_valid(open) and (Game.player.tile != _from or Game.player.dying): shut()

func _begin(k: String, w: float, h: float, title: String, done: Callable) -> void:
	shut()
	Game.hud.close_windows()
	open = self
	kind = k
	won = done
	_from = Game.player.tile
	size = Vector2(w, h)
	add_theme_stylebox_override("panel", Ui.stone("dark"))
	Game.hud.root.add_child(self)
	position = Vector2(maxf(8.0, (Game.hud.root.size.x - w) / 2.0 - 60.0), 44)
	Ui.label(self, title, Vector2(12, 10), Ui.ORANGE, 22, w - 24, HORIZONTAL_ALIGNMENT_CENTER)
	_text = Ui.label(self, "", Vector2(12, h - 74), Color("#e0d4b8"), 18, w - 24, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.button(self, "Leave it", Rect2(w / 2.0 - 60, h - 44, 120, 32), shut)

# ---------------------------------------------------------------- the jugs
func jugs(done: Callable) -> void:
	_begin("jugs", 430, 372, "Six cups, exactly, in the big jug", done)
	var list := [["Fill the 8", "fill8"], ["Empty the 8", "empty8"], ["Pour 8 into 5", "8to5"], ["Fill the 5", "fill5"], ["Empty the 5", "empty5"], ["Pour 5 into 8", "5to8"]]
	for i in 6: Ui.button(self, list[i][0], Rect2(20 + (i % 3) * 132, 220 + (i / 3) * 38, 126, 32), jug.bind(list[i][1]), 17)
	_say()

func jug(what: String) -> void:
	match what:
		"fill8": eight = 8
		"fill5": five = 5
		"empty8": eight = 0
		"empty5": five = 0
		"8to5": var n := mini(eight, 5 - five); eight -= n; five += n
		"5to8": var n := mini(five, 8 - eight); five -= n; eight += n
	Sfx.play("splash", 0.4)
	_say()
	if eight == 6: _win()

func _say() -> void:
	_text.text = "The big jug holds %d of 8. The small one holds %d of 5." % [eight, five]
	queue_redraw()

func _win() -> void:
	var cb := won
	won = Callable()
	shut()
	if cb.is_valid(): cb.call()

# ---------------------------------------------------------------- the light
func mirrors(n: int, done: Callable) -> void:
	board = n
	var r: Array = BOARDS[n].rows
	_begin("mirrors", String(r[0]).length() * CELL + 60, r.size() * CELL + 150, "Bring the light to the lock", done)
	for c: String in "".join(r): if c == "m": turns.append(false)
	_text.text = Fingers.words("Click a bright mirror to turn it.")
	queue_redraw()

static func _lean(b: int, t: Array, x: int, z: int) -> int:
	var r: Array = BOARDS[b].rows
	var c: String = r[z][x]
	if c == "a": return 1
	if c == "b": return -1
	if c != "m": return 0
	var i := 0
	for j in r.size(): for k in String(r[j]).length():
		if j == z and k == x: return 1 if t[i] else -1
		if r[j][k] == "m": i += 1
	return 0

## Follows the light. Returns the squares it crosses, and whether it reaches the lock.
static func trace(b: int, t: Array) -> Array:
	var r: Array = BOARDS[b].rows
	var at := Vector2i(BOARDS[b]["in"], 0)
	var d := Vector2i(0, 1)
	var way: Array = []
	for i in 200:
		if at.x < 0 or at.y < 0 or at.y >= r.size() or at.x >= String(r[0]).length(): return [way, false]
		way.append(at)
		if r[at.y][at.x] == "F": return [way, true]
		if r[at.y][at.x] == "#": return [way, false]
		var k := _lean(b, t, at.x, at.y)
		if k != 0: d = Vector2i(-d.y, -d.x) if k == 1 else Vector2i(d.y, d.x)
		at += d
	return [way, false]

func turn(i: int) -> void:
	turns[i] = not turns[i]
	Sfx.play("click")
	queue_redraw()
	if trace(board, turns)[1] and won.is_valid():
		_text.text = "Somewhere in the wall, a lock changes its mind."
		var cb := won
		won = Callable()
		if DisplayServer.get_name() != "headless": await get_tree().create_timer(1.1).timeout
		if is_instance_valid(self): shut()
		cb.call()

## Where the bright mirrors are, for a controller.
func spots() -> Array:
	var out: Array = []
	if kind == "mirrors":
		var r: Array = BOARDS[board].rows
		for j in r.size(): for k in String(r[j]).length(): if r[j][k] == "m": out.append(Rect2(Vector2(30, 56) + Vector2(k, j) * CELL, Vector2(CELL, CELL)))
	return out

func _gui_input(e: InputEvent) -> void:
	if kind != "mirrors" or not won.is_valid() or not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT): return
	var c := Vector2i(((e.position - Vector2(30, 56)) / CELL).floor())
	var i := 0
	var r: Array = BOARDS[board].rows
	for j in r.size(): for k in String(r[j]).length():
		if r[j][k] != "m": continue
		if Vector2i(k, j) == c: turn(i); accept_event(); return
		i += 1

func _draw() -> void:
	if kind == "jugs": _draw_jug(Vector2(92, 60), 8, eight, 1.0); _draw_jug(Vector2(268, 60), 5, five, 0.86); return
	var o := Vector2(30, 56)
	var r: Array = BOARDS[board].rows
	draw_rect(Rect2(o - Vector2(6, 6), Vector2(String(r[0]).length(), r.size()) * CELL + Vector2(12, 12)), Color("#8a6a2a"))
	for j in r.size(): for k in String(r[j]).length():
		var q := Rect2(o + Vector2(k, j) * CELL, Vector2(CELL, CELL))
		draw_rect(q, Color("#141a30") if (j + k) % 2 else Color("#1a2240"))
		if r[j][k] == "#": draw_rect(q.grow(-3), Color("#6b7382"))
	var way: Array = trace(board, turns)
	var pts := PackedVector2Array([o + Vector2(BOARDS[board]["in"] + 0.5, -0.1) * CELL])
	for a: Vector2i in way[0]: pts.append(o + (Vector2(a) + Vector2(0.5, 0.5)) * CELL)
	if pts.size() > 1: draw_polyline(pts, Color(1, 0.86, 0.4, 0.35), 11.0); draw_polyline(pts, Color("#fff4b8"), 3.0)
	for j in r.size(): for k in String(r[j]).length():
		var m := o + (Vector2(k, j) + Vector2(0.5, 0.5)) * CELL
		if r[j][k] == "F": draw_circle(m, 13, Color("#c9a23a")); draw_circle(m, 7, Color("#fff4b8") if way[1] else Color("#1a1612"))
		var l := _lean(board, turns, k, j)
		if l == 0: continue
		var a := Vector2(-14, 14 * l)
		if r[j][k] == "m": draw_rect(Rect2(m - Vector2(19, 19), Vector2(38, 38)), Color("#8ad8e8"), false, 2.0)
		draw_line(m + a, m - a, Color("#d8f4fc") if r[j][k] == "m" else Color("#7a8498"), 5.0)

func _draw_jug(at: Vector2, holds: int, has: int, s: float) -> void:
	var w := 78.0 * s
	var h := 15.0 * holds
	at.y += 135.0 - h
	draw_arc(at + Vector2(w + 4, h * 0.45), h * 0.24, -PI / 2.0, PI / 2.0, 14, Color("#b0764a"), 7.0)
	draw_rect(Rect2(at - Vector2(5, 0), Vector2(w + 10, h + 6)), Color("#b0764a"))
	draw_rect(Rect2(at, Vector2(w, h)), Color("#2a1c14"))
	draw_rect(Rect2(at + Vector2(0, h - 15.0 * has), Vector2(w, 15.0 * has)), Color("#4f9ac8"))
	for i in range(1, holds): draw_line(at + Vector2(0, h - 15.0 * i), at + Vector2(w * 0.22, h - 15.0 * i), Color("#e8dcc0"), 1.5)
