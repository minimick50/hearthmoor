class_name Notes
extends Control
## What has just happened, in a few lines at the bottom left that fade away by themselves. All of it can be read again in the day book.

const STAY := 9.0
## What real people say stays for longer.
const TALK := 30.0
const KEEP := 150
const WIDE := 330.0
var lines: Array = []
var hud: Hud
## True while somebody is typing: then the last few lines all come back.
var open := false

func _init() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE

func _stay(l: Array) -> float: return TALK if l[4] == Together.VOICE else STAY

func add(t: String, col: Color) -> void:
	# The same thing twice in a row is one line with a number after it.
	if not lines.is_empty() and lines[-1][0] == t: lines[-1][3] += 1; lines[-1][2] = 0.0
	else: lines.append([t, Ui.bright(col), 0.0, 1, col])
	if lines.size() > KEEP: lines.pop_front()
	queue_redraw()

func clear() -> void: lines.clear(); queue_redraw()

func _process(delta: float) -> void:
	var any := false
	for i in range(lines.size() - 1, maxi(-1, lines.size() - 9), -1):
		if lines[i][2] < _stay(lines[i]) + 1.5: any = true
		lines[i][2] += delta
	if any: queue_redraw()

func _draw() -> void:
	var y := size.y
	for i in range(lines.size() - 1, maxi(-1, lines.size() - 8), -1):
		var l: Array = lines[i]
		var a := 1.0 if open else clampf(_stay(l) + 1.0 - l[2], 0.0, 1.0)
		if a <= 0.0: continue
		var t: String = l[0] if l[3] == 1 else "%s  (%d)" % [l[0], l[3]]
		var h := Ui.font.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, WIDE, 17).y
		y -= h + 3.0
		if y < 0.0: break
		var p := Vector2(0, y + 14.0 + (1.0 - clampf(l[2] / 0.18, 0.0, 1.0)) * 8.0)
		draw_multiline_string_outline(Ui.font, p, t, HORIZONTAL_ALIGNMENT_LEFT, WIDE, 17, -1, 5, Color(0.10, 0.05, 0.16, 0.62 * a))
		draw_multiline_string(Ui.font, p, t, HORIZONTAL_ALIGNMENT_LEFT, WIDE, 17, -1, Color(l[1], a))
