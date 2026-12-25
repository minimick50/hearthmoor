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
var _was_open := false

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
	# Only while a line is sliding in or fading away. The rest of the time it's the same picture.
	var any := open != _was_open
	_was_open = open
	for i in range(lines.size() - 1, maxi(-1, lines.size() - 9), -1):
		var age: float = lines[i][2]
		var stay := _stay(lines[i])
		if age < 0.25 or (age > stay - 0.1 and age < stay + 1.5): any = true
		lines[i][2] = age + delta
	if any: queue_redraw()

## A soft shade that runs out to the right, so that the words can be read over snow and cobbles.
static var _shade: GradientTexture2D
static func shade() -> Texture2D:
	if _shade == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.62, 1.0])
		g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.8), Color(1, 1, 1, 0)])
		_shade = GradientTexture2D.new()
		_shade.gradient = g
		_shade.width = 128
		_shade.height = 1
	return _shade

func _draw() -> void:
	var y := size.y
	var rows: Array = []
	for i in range(lines.size() - 1, maxi(-1, lines.size() - 8), -1):
		var l: Array = lines[i]
		var a := 1.0 if open else clampf(_stay(l) + 1.0 - l[2], 0.0, 1.0)
		if a <= 0.0: continue
		var t: String = l[0] if l[3] == 1 else "%s  (%d)" % [l[0], l[3]]
		var s := Ui.font.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, WIDE, 17)
		y -= s.y + 3.0
		if y < 0.0: break
		rows.append([Vector2(0, y + 14.0 + (1.0 - clampf(l[2] / 0.18, 0.0, 1.0)) * 8.0), t, l[1], a])
		draw_texture_rect(shade(), Rect2(-10, y - 1.5, s.x + 64.0, s.y + 3.0), false, Color(0.10, 0.06, 0.16, 0.55 * a))
	for r: Array in rows: draw_multiline_string_outline(Ui.font, r[0], r[1], HORIZONTAL_ALIGNMENT_LEFT, WIDE, 17, -1, 5, Color(0.10, 0.05, 0.16, 0.62 * r[3]))
	for r: Array in rows: draw_multiline_string(Ui.font, r[0], r[1], HORIZONTAL_ALIGNMENT_LEFT, WIDE, 17, -1, Color(r[2], r[3]))
