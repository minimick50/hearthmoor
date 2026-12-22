class_name PourPanel
extends Panel
## The pouring floor: keep the heat between the two marks until the moulds are full. Coal pushes it up, water pulls it down, and both take a moment.

const NEED := 30.0
const LOW := 0.42
const HIGH := 0.66
const CRACK := 9.0
## Out of the marks for less than this is a casting with no waste.
const CLEAN := 2.0
var heat := 0.5
var push := 0.0
var drift := -0.02
var turn_in := 3.0
var held := 0.0
var slack := 0.0
var ready_in := 3.0
var metal := ""
## Called with "perfect", "good" or "crack".
var done := Callable()
var _head: Label

func start(what: String, cb: Callable) -> void:
	metal = what
	done = cb
	size = Vector2(400, 166)
	add_theme_stylebox_override("panel", Ui.stone("dark"))
	_head = Ui.label(self, "", Vector2(12, 8), Ui.ORANGE, 20, 376, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.button(self, "Add coal", Rect2(24, 114, 168, 38), coal)
	Ui.button(self, "Throw water", Rect2(208, 114, 168, 38), water)

func coal() -> void: push += 0.17; Sfx.play("fire", 0.5)
func water() -> void: push -= 0.17; Sfx.play("splashspell", 0.4)

func _process(d: float) -> void: step(d)

func step(d: float) -> void:
	if not done.is_valid(): return
	if ready_in > 0.0:
		ready_in -= d
		_head.text = "Keep the heat between the marks. Pouring in %d..." % ceili(ready_in)
		queue_redraw()
		return
	turn_in -= d
	# Now and then the Kettle breathes in, or out.
	if turn_in <= 0.0:
		drift = randf_range(0.035, 0.085) * (1.0 if randf() < 0.45 else -1.0)
		turn_in = randf_range(2.2, 4.5)
	var part := push * minf(1.0, d * 2.4)
	push -= part
	heat = clampf(heat + part + drift * d, 0.0, 1.0)
	if heat >= LOW and heat <= HIGH: held += d
	else: slack += d
	_head.text = "Too cold! It is going lumpy." if heat < LOW else ("Too hot! It is spitting." if heat > HIGH else ("The Kettle breathes out." if drift > 0.0 else "The Kettle breathes in."))
	queue_redraw()
	if held >= NEED: _end("perfect" if slack < CLEAN else "good")
	elif slack >= CRACK: _end("crack")

func _end(how: String) -> void:
	var cb := done
	done = Callable()
	queue_free()
	cb.call(how)

func _draw() -> void:
	var r := Rect2(20, 42, 360, 28)
	draw_rect(r, Color("#1a1612"))
	for i in 36:
		var k := i / 36.0
		draw_rect(Rect2(r.position.x + r.size.x * k, r.position.y + 4, r.size.x / 36.0, r.size.y - 8), Color("#2a3a5a").lerp(Color("#c8401a"), k) if k < 0.7 else Color("#c8401a").lerp(Color("#ffe080"), (k - 0.7) / 0.3))
	for k: float in [LOW, HIGH]: draw_rect(Rect2(r.position.x + r.size.x * k - 1.5, r.position.y - 4, 3, r.size.y + 8), Color("#7ad060"))
	draw_rect(Rect2(r.position.x + r.size.x * LOW, r.position.y + r.size.y - 4, r.size.x * (HIGH - LOW), 4), Color("#7ad060"))
	var x := r.position.x + r.size.x * heat
	draw_rect(Rect2(x - 4, r.position.y - 6, 8, r.size.y + 12), Color("#f4e8c0"))
	draw_rect(Rect2(20, 82, 360, 9), Color("#1a1612"))
	draw_rect(Rect2(20, 82, 360 * held / NEED, 9), Color("#e8b030"))
	draw_rect(Rect2(20, 95, 360, 6), Color("#1a1612"))
	draw_rect(Rect2(20, 95, 360 * minf(1.0, slack / CRACK), 6), Color("#b03020"))
