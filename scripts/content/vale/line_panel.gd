class_name LinePanel
extends Panel
## The fight with the Duke: keep the line between the two marks. Pull when he swims at you, let go when he turns.

const NEED := 45.0
const LOW := 0.34
const HIGH := 0.68
var tight := 0.5
var pulling := false
var towards := true
var turn_in := 3.0
var held := 0.0
var slack := 0.0
## A moment to look at the panel before the fish does anything.
var ready_in := 4.0
var done := Callable()
var _head: Label
var _btn: Button

func start(cb: Callable) -> void:
	done = cb
	size = Vector2(380, 150)
	add_theme_stylebox_override("panel", Ui.stone("dark"))
	_head = Ui.label(self, "", Vector2(12, 8), Ui.ORANGE, 20, 356, HORIZONTAL_ALIGNMENT_CENTER)
	_btn = Ui.button(self, "", Rect2(60, 102, 260, 38), func() -> void: pulling = not pulling)

func _process(d: float) -> void: step(d)

func step(d: float) -> void:
	if not done.is_valid(): return
	if ready_in > 0.0:
		ready_in -= d
		_head.text = "Keep the line in the green. He bites in %d..." % ceili(ready_in)
		_btn.text = "Pull"
		return
	turn_in -= d
	if turn_in <= 0.0: towards = not towards; turn_in = randf_range(2.5, 5.0)
	# He takes line when he turns and gives it back when he comes.
	tight = clampf(tight + ((0.16 if pulling else -0.16) + (-0.11 if towards else 0.11)) * d, 0.0, 1.0)
	if tight >= LOW and tight <= HIGH: held += d; slack = maxf(0.0, slack - d * 0.5)
	else: slack += d
	_head.text = "He's swimming at you!" if towards else "He's turned!"
	_btn.text = Fingers.words("Pulling (click to let go)" if pulling else "Letting go (click to pull)")
	queue_redraw()
	if held >= NEED: _end(true)
	elif slack >= 6.0: _end(false)

func _end(won: bool) -> void:
	var cb := done
	done = Callable()
	queue_free()
	cb.call(won)

func _draw() -> void:
	var r := Rect2(20, 40, 340, 26)
	draw_rect(r, Color("#1a1612"))
	draw_rect(Rect2(r.position.x + r.size.x * LOW, r.position.y, r.size.x * (HIGH - LOW), r.size.y), Color("#3f7a3a"))
	var x := r.position.x + r.size.x * tight
	draw_rect(Rect2(x - 4, r.position.y - 5, 8, r.size.y + 10), Color("#f4e8c0"))
	draw_rect(Rect2(20, 78, 340, 10), Color("#1a1612"))
	draw_rect(Rect2(20, 78, 340 * held / NEED, 10), Color("#e8b030"))
