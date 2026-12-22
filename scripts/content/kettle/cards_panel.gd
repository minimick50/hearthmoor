class_name CardsPanel
extends Panel
## Model Nine's six punched cards. Click two to swap them, then shut the hatch.

const RIGHT := ["WAKE", "WASH", "WRITE", "WALK", "GIVE", "WAIT"]
const NOTES := "On the backs, in Nib's writing:  \"Nothing happens until it wakes.\"  \"It washes just before it writes.\"  \"It writes before it walks.\"  \"It gives after it walks.\"  \"It waits last. That is the hard part.\""
var cards: Array = ["WRITE", "GIVE", "WAIT", "WAKE", "WALK", "WASH"]
var picked := -1
var done := Callable()
var _buttons: Array[Button] = []
var _said: Label

## True if an order follows every note.
static func fits(o: Array) -> bool:
	return o.find("WAKE") == 0 and o.find("WASH") == o.find("WRITE") - 1 and o.find("WRITE") < o.find("WALK") and o.find("GIVE") > o.find("WALK") and o.find("WAIT") == 5

func start(cb: Callable) -> void:
	done = cb
	size = Vector2(560, 250)
	add_theme_stylebox_override("panel", Ui.stone("dark"))
	Ui.label(self, "Model Nine's cards run from left to right.", Vector2(12, 8), Ui.ORANGE, 22, 536, HORIZONTAL_ALIGNMENT_CENTER)
	for i in 6: _buttons.append(Ui.button(self, "", Rect2(20 + i * 88, 44, 80, 66), func() -> void: click(i), 20))
	Ui.label(self, NOTES, Vector2(20, 118), Color("#e8dcc0"), 17, 520)
	_said = Ui.label(self, "Click two cards to swap them.", Vector2(20, 184), Ui.YELLOW, 18, 520, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.button(self, "Shut the hatch", Rect2(100, 208, 170, 32), shut)
	Ui.button(self, "Leave it", Rect2(290, 208, 170, 32), func() -> void: _end(false))
	_paint()

func _paint() -> void:
	for i in _buttons.size():
		_buttons[i].text = cards[i]
		_buttons[i].add_theme_color_override("font_color", Color.WHITE if i == picked else Ui.ORANGE)

func click(i: int) -> void:
	if picked < 0: picked = i
	else:
		var c: String = cards[i]
		cards[i] = cards[picked]
		cards[picked] = c
		picked = -1
	_paint()

func shut() -> void:
	if cards == RIGHT: _end(true); return
	var why := "It does nothing at all. It is still asleep."
	if cards[0] == "WAKE":
		why = "It wakes up, thinks about it, and stops in the wrong place."
		if cards[5] != "WAIT": why = "It waits. You wait. It seems to have started waiting much too early."
		elif cards.find("WASH") != cards.find("WRITE") - 1: why = "It writes a letter with dirty hands, looks at it, and is ashamed."
		elif cards.find("WALK") < cards.find("WRITE"): why = "It walks to the boiler with nothing in its hand, and comes back."
	_said.text = why
	Sfx.play("trap", 0.6)

func _end(won: bool) -> void:
	var cb := done
	done = Callable()
	queue_free()
	if cb.is_valid(): cb.call(won)
