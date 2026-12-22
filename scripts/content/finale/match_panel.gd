class_name MatchPanel
extends Panel
## The Hall of Halves: six of his half sticks above, six of yours below. Two halves belong together if the break fits and the grain runs on.

const NAMES := ["osmund", "ysolde", "brenna", "hroald", "oriel", "reeve"]
## How each stick broke, from left to right, and where its three lines of grain run. Some breaks are alike. The grain never is.
const BREAK := [[2, 9, 4, 12, 6], [8, 3, 11, 5, 9], [2, 9, 4, 12, 6], [12, 7, 3, 7, 11], [8, 3, 11, 5, 9], [4, 4, 12, 10, 2]]
const GRAIN := [[0.18, 0.50, 0.84], [0.30, 0.44, 0.76], [0.26, 0.66, 0.78], [0.14, 0.36, 0.62], [0.14, 0.58, 0.88], [0.40, 0.56, 0.70]]
const WOOD := ["#8a6a42", "#7d6244", "#94703e", "#86683f", "#7a5f3e", "#8f6c46"]
const W := 44.0
const L := 74.0
## Where yours lie on the table, as numbers of the stick.
var mine: Array = [3, 0, 5, 1, 4, 2]
var now := 0
var gone: Array = []
var done := Callable()
var said := Callable()
var _head: Label

func start(cb: Callable, talk: Callable) -> void:
	done = cb
	said = talk
	size = Vector2(420, 316)
	add_theme_stylebox_override("panel", Ui.stone("dark"))
	_head = Ui.label(self, "", Vector2(14, 8), Ui.ORANGE, 19, 392, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.label(self, "Yours", Vector2(14, 168), Color("#e0d4b8"), 16)
	Ui.button(self, "Leave them", Rect2(150, 278, 120, 30), func() -> void: queue_free())
	for i in 6:
		var b := Button.new()
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.position = Vector2(_x(i) - 8, 186)
		b.size = Vector2(W + 16, L + 18)
		b.pressed.connect(func() -> void: choose(i))
		add_child(b)
	_name()

func _x(i: int) -> float: return 34.0 + i * 61.0

func _name() -> void:
	_head.text = "Which of yours fits the bright one?"
	queue_redraw()

## Tries one of yours against his. Returns true if it fits.
func choose(i: int) -> bool:
	if mine[i] in gone: return false
	if mine[i] != now:
		Sfx.play("block", 0.6)
		_head.text = "The break fits. The grain does not run on." if BREAK[mine[i]] == BREAK[now] else "No. It does not even break in the same way."
		return false
	gone.append(now)
	Sfx.play("fire", 0.7)
	said.call(now)
	now += 1
	if now >= 6:
		var cb := done
		done = Callable()
		queue_free()
		cb.call()
		return true
	_name()
	return true

func _draw() -> void:
	draw_rect(Rect2(12, 36, 396, 128), Color("#26402f"))
	draw_rect(Rect2(12, 184, 396, 90), Color("#26402f"))
	for i in 6:
		if not i in gone: _stick(i, Vector2(_x(i), 44), false, i == now)
		if not mine[i] in gone: _stick(mine[i], Vector2(_x(i), 190), true, false)

## Half a stick. His halves have the break at the bottom, yours at the top.
func _stick(k: int, at: Vector2, low: bool, lit: bool) -> void:
	var pts := PackedVector2Array()
	var col := Color(WOOD[k])
	var edge := func(f: float) -> float:
		var q := f * 4.0
		var a := mini(int(q), 3)
		return lerpf(BREAK[k][a], BREAK[k][a + 1], q - a)
	if low:
		for i in 5: pts.append(at + Vector2(W * i / 4.0, 2.0 + BREAK[k][i]))
		pts.append(at + Vector2(W, L)); pts.append(at + Vector2(0, L))
	else:
		pts.append(at); pts.append(at + Vector2(W, 0))
		for i in range(4, -1, -1): pts.append(at + Vector2(W * i / 4.0, L + BREAK[k][i]))
	draw_colored_polygon(pts, col.lightened(0.22) if lit else col)
	pts.append(pts[0])
	draw_polyline(pts, Color("#f4e8c0") if lit else Color("#2a1c10"), 2.0)
	for g: float in GRAIN[k]:
		var y0: float = 2.0 + edge.call(g) if low else 1.0
		var y1: float = L - 1.0 if low else L + edge.call(g)
		draw_line(at + Vector2(W * g, y0), at + Vector2(W * g, y1), Color("#3a2614"), 2.5)
	# the notches that say how much
	for i in 3: draw_rect(Rect2(at.x - 1, at.y + (L - 20 - i * 14 if low else 12.0 + i * 14), 7 + (k * 5 + i * 3) % 9, 5), Color("#2a1c10"))
