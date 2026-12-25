class_name StatusLine
extends Control
## A line about something that's going on (a game, a clock, what you owe), hung under the compass for as long as it lasts.
## Several of them hang under one another, and announcements come below them. Set text and col, and free it when it's over.

const SIZE := 18
var text := ""
var col := Color("#ffe8b0")
var _tall := 0.0

static func make() -> StatusLine:
	var l := StatusLine.new()
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.visible = false
	Game.hud.root.add_child(l)
	Game.hud.root.move_child(l, Game.hud.windows.get_index())
	return l

func _process(_d: float) -> void:
	var c: Compass = Game.hud.compass
	visible = text != "" and c.visible and not Scene.playing
	if not visible: return
	var mid := c.position.x + c.size.x / 2.0
	var room := 2.0 * minf(mid - 270.0, get_viewport_rect().size.x - Hud.RIGHT - mid) - 36.0
	var one := Ui.font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, SIZE).x + 2.0
	var wide := minf(one, maxf(room, 170.0))
	_tall = Ui.font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, wide, SIZE).y
	size = Vector2(wide + 36.0, _tall + 12.0)
	position = Vector2(mid - size.x / 2.0, Game.hud.hang(self, size.y + 6.0)).floor()
	queue_redraw()

func _draw() -> void:
	draw_style_box(Ui.box(Color("#241a31", 0.9), Color("#8a6fae"), 2, 6), Rect2(Vector2.ZERO, size))
	draw_multiline_string(Ui.font, Vector2(18, 6.0 + Ui.font.get_ascent(SIZE)), text, HORIZONTAL_ALIGNMENT_CENTER, size.x - 36.0, SIZE, -1, col)
