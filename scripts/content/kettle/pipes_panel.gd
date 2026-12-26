class_name PipesPanel
extends Panel
## The pipe board: 25 pieces. Turn them to join the spring on the left to the Kettle on the right before the water gets there.

const N := 5
const START_IN := 40.0
const EACH := 3.0
const DIR: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
## Openings of each kind of piece before it is turned: up, right, down, left are bits 1, 2, 4 and 8.
const SHAPES := {"straight": 5, "bend": 3, "tee": 7}
const CELL := 52.0
const AT := Vector2(74, 48)
const COPPER := Color("#c8803c")
const COLD := Color("#6ac0f0")
var kind: Array = []
var turned: Array = []
## The way that was used to make the board, for the checks.
var way: Array = []
var from_row := 2
var to_row := 2
var wait_for := START_IN
var next_in := 0.0
var wet: Array = []
var done := Callable()
var _head: Label

static func spin(bits: int, times: int) -> int:
	for i in times: bits = ((bits << 1) & 15) | (bits >> 3)
	return bits

func bits(c: Vector2i) -> int: return spin(SHAPES[kind[c.y * N + c.x]], turned[c.y * N + c.x])

func start(cb: Callable) -> void:
	done = cb
	size = Vector2(408, 376)
	add_theme_stylebox_override("panel", Ui.stone("dark"))
	_head = Ui.label(self, "", Vector2(10, 8), Ui.ORANGE, 20, 388, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.label(self, "Cold\nspring", Vector2(10, 156), COLD, 17)
	Ui.label(self, "The\nKettle", Vector2(346, 156), Color("#ff9a4a"), 17)
	Ui.button(self, "Let it in now", Rect2(46, 330, 150, 32), func() -> void: wait_for = 0.0)
	Ui.button(self, "Leave it", Rect2(212, 330, 150, 32), func() -> void: _end("left"))
	make()

## Lays a winding way across the board, fills in the rest, and turns everything at random.
func make() -> void:
	wet = []
	wait_for = START_IN
	next_in = 0.0
	way = []
	for tries in 200:
		way = _walk(Vector2i(0, from_row), [Vector2i(0, from_row)])
		if way.size() >= 8: break
	kind = []
	turned = []
	for i in N * N:
		kind.append(["straight", "bend", "bend", "tee"].pick_random())
		turned.append(randi() % 4)
	for i in way.size():
		var c: Vector2i = way[i]
		var a: Vector2i = way[i - 1] - c if i > 0 else Vector2i(-1, 0)
		var b: Vector2i = way[i + 1] - c if i < way.size() - 1 else Vector2i(1, 0)
		kind[c.y * N + c.x] = "straight" if a == -b else "bend"
	queue_redraw()

func _walk(c: Vector2i, so_far: Array) -> Array:
	if c == Vector2i(N - 1, to_row) and so_far.size() >= 7: return so_far
	var ways: Array = DIR.duplicate()
	ways.shuffle()
	for d: Vector2i in ways:
		var n := c + d
		if n.x < 0 or n.y < 0 or n.x >= N or n.y >= N or n in so_far: continue
		var r := _walk(n, so_far + [n])
		if not r.is_empty(): return r
	return []

func turn(c: Vector2i) -> void:
	if c in wet: return
	turned[c.y * N + c.x] = (int(turned[c.y * N + c.x]) + 1) % 4
	Sfx.play("trap", 0.4)
	queue_redraw()

## Turns every piece of the way to where it should be. For the checks.
func solve() -> void:
	for i in way.size():
		var c: Vector2i = way[i]
		var a := DIR.find(way[i - 1] - c if i > 0 else Vector2i(-1, 0))
		var b := DIR.find(way[i + 1] - c if i < way.size() - 1 else Vector2i(1, 0))
		for k in 4: if spin(SHAPES[kind[c.y * N + c.x]], k) == (1 << a | 1 << b): turned[c.y * N + c.x] = k

## Where the pieces are, for a controller.
func spots() -> Array: return range(N * N).map(func(i: int) -> Rect2: return Rect2(AT + Vector2(i % N, i / N) * CELL, Vector2(CELL, CELL)))

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed:
		var q: Vector2 = (((e as InputEventMouseButton).position - AT) / CELL).floor()
		if q.x >= 0 and q.y >= 0 and q.x < N and q.y < N: turn(Vector2i(q)); accept_event()

func _process(d: float) -> void: step(d)

func step(d: float) -> void:
	if not done.is_valid(): return
	if wait_for > 0.0:
		wait_for -= d
		_head.text = Fingers.words("Click a piece to turn it. Water in %d." % ceili(maxf(0.0, wait_for)))
		return
	_head.text = "Here it comes."
	next_in -= d
	if next_in > 0.0: return
	next_in = EACH
	_flow()
	queue_redraw()

## The water moves on by one piece. At a tee it goes the first way that leads anywhere new.
func _flow() -> void:
	if wet.is_empty():
		if bits(Vector2i(0, from_row)) & 8: wet.append(Vector2i(0, from_row))
		else: _spill()
		return
	var c: Vector2i = wet[-1]
	if c == Vector2i(N - 1, to_row) and bits(c) & 2: _end("won"); return
	for i in 4:
		var n := c + DIR[i]
		if not bits(c) & (1 << i) or n in wet or n.x < 0 or n.y < 0 or n.x >= N or n.y >= N: continue
		if bits(n) & (1 << (i + 2) % 4): wet.append(n); Sfx.play("splash", 0.4); return
	_spill()

func _spill() -> void:
	Sfx.play("splashspell")
	_end("spilt")

func _end(how: String) -> void:
	var cb := done
	done = Callable()
	queue_free()
	if cb.is_valid(): cb.call(how)

func _draw() -> void:
	draw_rect(Rect2(AT - Vector2(6, 6), Vector2(N, N) * CELL + Vector2(12, 12)), Color("#1a1c20"))
	var mid := func(c: Vector2i) -> Vector2: return AT + (Vector2(c) + Vector2(0.5, 0.5)) * CELL
	var pipe := func(a: Vector2, b: Vector2, col: Color) -> void:
		draw_line(a, b, col.darkened(0.45), 17.0)
		draw_line(a, b, col, 11.0)
	pipe.call(mid.call(Vector2i(0, from_row)) - Vector2(CELL * 0.9, 0), mid.call(Vector2i(0, from_row)) - Vector2(CELL * 0.5, 0), COLD)
	pipe.call(mid.call(Vector2i(N - 1, to_row)) + Vector2(CELL * 0.5, 0), mid.call(Vector2i(N - 1, to_row)) + Vector2(CELL * 0.9, 0), Color("#e07030"))
	for y in N: for x in N:
		var c := Vector2i(x, y)
		draw_rect(Rect2(AT + Vector2(c) * CELL + Vector2(1, 1), Vector2(CELL - 2, CELL - 2)), Color("#4a4e55") if (x + y) % 2 == 0 else Color("#444850"))
		if kind.is_empty(): continue
		var col: Color = COLD if c in wet else COPPER
		var o: Vector2 = mid.call(c)
		for i in 4: if bits(c) & (1 << i): pipe.call(o, o + Vector2(DIR[i]) * CELL * 0.5, col)
		draw_circle(o, 9.0, col.darkened(0.2))
