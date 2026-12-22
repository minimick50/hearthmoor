class_name LockPanel
extends Panel
## The lock on Red Nan's vault: three numbered wheels.

var digits := [0, 0, 0]
var done := Callable()
var _shown: Array = []

func start(cb: Callable) -> void:
	done = cb
	size = Vector2(300, 220)
	add_theme_stylebox_override("panel", Ui.stone("dark"))
	Ui.label(self, "The vault door", Vector2(0, 8), Ui.ORANGE, 22, 300, HORIZONTAL_ALIGNMENT_CENTER)
	for i in 3:
		var x := 45.0 + i * 75
		Ui.button(self, "+", Rect2(x, 42, 60, 28), turn.bind(i, 1))
		var b := Ui.panel(self, Rect2(x, 74, 60, 52), "parchment")
		_shown.append(Ui.label(b, "0", Vector2(0, 8), Color.BLACK, 32, 60, HORIZONTAL_ALIGNMENT_CENTER))
		Ui.button(self, "-", Rect2(x, 130, 60, 28), turn.bind(i, -1))
	Ui.button(self, "Turn the wheel", Rect2(30, 172, 150, 36), func() -> void: _end(true))
	Ui.button(self, "Leave it", Rect2(190, 172, 80, 36), func() -> void: _end(false))

func turn(i: int, by: int) -> void:
	digits[i] = posmod(digits[i] + by, 10)
	Sfx.play("click")
	(_shown[i] as Label).text = str(digits[i])

func _end(tried: bool) -> void:
	var cb := done
	done = Callable()
	queue_free()
	if cb.is_valid() and tried: cb.call(digits)
