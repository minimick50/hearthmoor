extends Panel
## What the rider sees: where everybody is, how cross the camel is, and two buttons.

const Race := preload("race.gd")
var _urge: Button
var _treat: Button
var _head: Label

func _ready() -> void:
	size = Vector2(420, 176)
	add_theme_stylebox_override("panel", Ui.stone("dark"))
	_head = Ui.label(self, "", Vector2(10, 6), Ui.ORANGE, 20, 400, HORIZONTAL_ALIGNMENT_CENTER)
	_urge = Ui.button(self, "", Rect2(16, 132, 246, 36), func() -> void: if Race.racing(): Race.now.urge = not Race.now.urge)
	_treat = Ui.button(self, "Give a treat", Rect2(272, 132, 132, 36), func() -> void: Race.treat())

func _process(_d: float) -> void:
	if not Race.racing(): return
	var n: Dictionary = Race.now
	var way: Array = n.lanes[0]
	var i := Race._index(0)
	var turn := Race.corner(way[i % way.size()], 0)
	var soon := false
	for k in 6: if Race.corner(way[(i + k) % way.size()], 0): soon = true
	if int(n.wait) > 0: _head.text = "Ready... %d" % int(n.wait)
	elif int(n.sit) > 0: _head.text = "She's sat down. She'll tell you when."
	else: _head.text = "Lap %d of 2.  %s" % [mini(2, 1 + int(float(n.at[0]) / 100.0)), "Corner! Let her breathe." if turn else ("Corner coming..." if soon else "Straight! Urge her on.")]
	_urge.text = Fingers.words("Urging (click to ease off)" if n.urge else "Easy (click to urge)")
	_treat.disabled = n.treat
	queue_redraw()

func _draw() -> void:
	if not Race.racing(): return
	var cols := ["#f2cf3d", "#a87a48", "#e0c090", "#8a6a50"]
	for k in 4:
		var y := 34.0 + k * 16.0
		draw_rect(Rect2(16, y, 388, 11), Color("#1a1612"))
		draw_rect(Rect2(16, y, 388.0 * clampf(float(Race.now.at[k]) / 200.0, 0.0, 1.0), 11), Color(cols[k]))
		draw_string(Ui.font, Vector2(20, y + 10), "You" if k == 0 else Race.RIVALS[k - 1], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#fff4d8"))
	var t := float(Race.now.temper) / 100.0
	draw_rect(Rect2(16, 104, 388, 18), Color("#1a1612"))
	draw_rect(Rect2(16, 104, 388.0 * t, 18), Color("#3f8a3a").lerp(Color("#d03a20"), t))
	draw_string(Ui.font, Vector2(20, 119), "Temper", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)
