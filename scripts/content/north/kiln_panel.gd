class_name KilnPanel
extends Panel
## Burning charcoal: keep the heat in the green. It drifts down by itself, the wind drives it up, a log heats it and turf cools it.

const NEED := 34.0
const LOW := 0.40
const HIGH := 0.70
var heat := 0.55
var wind := false
var turn_in := 5.0
var held := 0.0
var bad := 0.0
## A moment to look at the panel first.
var ready_in := 3.0
var done := Callable()
var _head: Label

func start(cb: Callable) -> void:
	done = cb
	size = Vector2(380, 156)
	add_theme_stylebox_override("panel", Ui.stone("dark"))
	_head = Ui.label(self, "", Vector2(12, 8), Ui.ORANGE, 20, 356, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.button(self, "Add a log (hotter)", Rect2(20, 108, 164, 38), log_on)
	Ui.button(self, "Add turf (cooler)", Rect2(196, 108, 164, 38), turf_on)

func log_on() -> void: heat = clampf(heat + 0.12, 0.0, 1.0); Sfx.play("fire", 0.5)
func turf_on() -> void: heat = clampf(heat - 0.09, 0.0, 1.0); Sfx.play("rake", 0.5)
func _process(d: float) -> void: step(d)

func step(d: float) -> void:
	if not done.is_valid(): return
	if ready_in > 0.0:
		ready_in -= d
		_head.text = "Keep the heat in the green. Lighting it in %d..." % ceili(ready_in)
		return
	turn_in -= d
	if turn_in <= 0.0: wind = not wind; turn_in = randf_range(2.5, 4.5) if wind else randf_range(5.0, 9.0)
	heat = clampf(heat + (0.050 if wind else -0.040) * d, 0.0, 1.0)
	if heat >= LOW and heat <= HIGH: held += d; bad = maxf(0.0, bad - d * 0.5)
	else: bad += d
	_head.text = "The wind is getting in! Add turf." if wind and heat > 0.58 else ("It is sulking. Add a log." if heat < 0.47 else ("The wind is getting in." if wind else "It is burning quietly."))
	queue_redraw()
	if held >= NEED: _end(true)
	elif bad >= 7.0: _end(false)

func _end(won: bool) -> void:
	var cb := done
	done = Callable()
	queue_free()
	cb.call(won)

func _draw() -> void:
	var r := Rect2(20, 42, 340, 26)
	draw_rect(r, Color("#1a1612"))
	draw_rect(Rect2(r.position.x, r.position.y, r.size.x * LOW, r.size.y), Color("#2f4a6a"))
	draw_rect(Rect2(r.position.x + r.size.x * LOW, r.position.y, r.size.x * (HIGH - LOW), r.size.y), Color("#3f7a3a"))
	draw_rect(Rect2(r.position.x + r.size.x * HIGH, r.position.y, r.size.x * (1.0 - HIGH), r.size.y), Color("#8a3a22"))
	draw_rect(Rect2(r.position.x + r.size.x * heat - 4, r.position.y - 5, 8, r.size.y + 10), Color("#f4e8c0"))
	draw_rect(Rect2(20, 82, 340, 10), Color("#1a1612"))
	draw_rect(Rect2(20, 82, 340 * clampf(held / NEED, 0.0, 1.0), 10), Color("#e8b030"))
