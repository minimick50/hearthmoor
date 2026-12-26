class_name PadView
extends Control
## What somebody with a controller is shown: a name over the thing that A would be used on, a frame in the windows, and what the buttons do just now.

var pad: Pad
var _tag: StyleBoxFlat
var _frame: StyleBoxFlat

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 60
	_tag = Ui.box(Color("#241a31", 0.92), Color("#8a6fae"), 2, 9)
	_frame = Ui.box(Color(1, 0.82, 0.45, 0.10), Color("#ffd98a"), 3, 9)

## How wide a button's picture is.
static func wide(b: String) -> float: return 21.0 if b.length() == 1 or b in ["left", "right", "up", "down", "cross"] else 15.0 + b.length() * 8.5

## A button, drawn: a round one with its letter, one of the shoulders, or a way on the cross.
static func glyph(on: CanvasItem, at: Vector2, b: String, lit := true) -> void:
	var c := Color("#efe3cb") if lit else Color("#8a7a9a")
	var ink := Color("#241a31")
	var w := wide(b)
	var m := at + Vector2(w / 2.0, -5.5)
	if b in ["left", "right", "up", "down", "cross"]:
		for r: Rect2 in [Rect2(m - Vector2(9.5, 3.4), Vector2(19, 6.8)), Rect2(m - Vector2(3.4, 9.5), Vector2(6.8, 19))]: on.draw_rect(r.grow(1.5), ink)
		for r: Rect2 in [Rect2(m - Vector2(9.5, 3.4), Vector2(19, 6.8)), Rect2(m - Vector2(3.4, 9.5), Vector2(6.8, 19))]: on.draw_rect(r, c if b == "cross" else Color("#8a7a9a"))
		if b != "cross": var d: Vector2 = {"left": Vector2.LEFT, "right": Vector2.RIGHT, "up": Vector2.UP, "down": Vector2.DOWN}[b]; on.draw_circle(m + d * 6.4, 4.3, Color("#ffd98a") if lit else c)
		return
	if b.length() == 1:
		on.draw_circle(m, 11.5, ink, true, -1, true)
		on.draw_circle(m, 10.0, c, true, -1, true)
	else:
		on.draw_style_box(Ui.box(c, ink, 1, 6), Rect2(at.x, at.y - 15.0, w, 19.0))
	var sz := 16 if b.length() == 1 else 14
	on.draw_string(Ui.font, m + Vector2(-Ui.font.get_string_size(b, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x / 2.0, 5.5), b, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, ink)

func _long(t: String, sz := 17) -> float: return Ui.font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x

## Buttons with words beside them, in a row on a dark strip. at is where the row begins, or ends if back is true.
func _row(l: Array, at: Vector2, back := false) -> void:
	var w := -10.0
	for q: Array in l: w += wide(q[0]) + 5.0 + _long(q[1]) + 14.0
	var x := at.x - w if back else at.x
	draw_style_box(_tag, Rect2(x - 9.0, at.y - 19.0, w + 14.0, 27.0))
	for q: Array in l:
		glyph(self, Vector2(x, at.y), q[0])
		x += wide(q[0]) + 5.0
		draw_string(Ui.font, Vector2(x, at.y), q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Ui.CREAM)
		x += _long(q[1]) + 14.0

func _draw() -> void:
	if not Pad.on: return
	var w := pad.where()
	if w not in ["", "world", "steer", "place", "scene"]:
		var r := pad.frame()
		if r.size != Vector2.ZERO: draw_style_box(_frame, r.grow(4.0))
	if not Settings.read("pad_hints", true): return
	var v := size
	var rows := hints(w)
	for i in rows.size(): _row(rows[i], Vector2(v.x - 14.0, v.y - 14.0 - 30.0 * (rows.size() - 1 - i)), true)

## What the buttons do just now, in one row or two.
func hints(w: String) -> Array:
	var hud: Hud = Game.hud
	match w:
		"world":
			if pad.belting: return [[["L2", "Let go to put the belt away"]]]
			if hud.sel_item >= 0 or hud.sel_spell != "": return [[["B", "Put it away"]]]
			return [[["L1", "Pick another"], ["X", "More"]], [["Y", "Satchel"], ["L2", "Belt"], ["cross", "Zoom"]]]
		"pages": return [[["L1", ""], ["R1", "Turn the page"]], [["A", "Choose"], ["X", "More"], ["B", "Back"]]]
		"window":
			if pad.spot.get("c") is MapView: return [[["L2", ""], ["R2", "Zoom"]], [["A", "Walk there"], ["B", "Back"]]]
			var l: Array = [["A", "Choose"], ["X", "More"], ["B", "Back"]]
			var top: Array = []
			if hud.mode != "": top.append(["R1", "To the satchel and back"])
			return [top, l] if not top.is_empty() else [l]
		"talk": return [[["A", "Choose" if hud.talk_state == "choose" else "Go on"], ["B", "Leave"]]]
		"menu", "game": return [[["A", "Choose"], ["B", "Leave"]]]
		"title": return [[["A", "Choose"]]]
		"keys": return [[["X", "Rub out"], ["Y", "Space"]], [["A", "Type"], ["Menu", "Done"], ["B", "Close"]]]
		"place": return [[["X", "Turn it"]], [["A", "Put it here"], ["B", "Leave it be"]]]
		"steer": return [[["cross", "Steer"]]]
	return []

## A ring at the foot of whatever is picked out, and what A would do to it. on: what it's drawn on, which lies under the pages and windows.
func aim(on: CanvasItem) -> void:
	var e: Entity = pad.goal
	if not pad._worth(e) or Beat.coming() != null: return
	var cam: Camera3D = pad.main.cam
	var box := e.pick_box()
	var mid := box.get_center()
	var foot := Vector3(mid.x, box.position.y + 0.06, mid.z)
	var top := Vector3(mid.x, box.end.y + 0.12, mid.z)
	if cam.is_position_behind(foot) or cam.is_position_behind(top): return
	var pts := PackedVector2Array()
	var r := clampf(minf(box.size.x, box.size.z) * 0.56, 0.45, 2.6)
	for i in 29: pts.append(cam.unproject_position(foot + Vector3(cos(i * TAU / 28.0), 0, sin(i * TAU / 28.0)) * r))
	on.draw_polyline(pts, Color("#1c1328", 0.8), 6.0, true)
	on.draw_polyline(pts, Color("#ffd98a"), 2.6, true)
	var l := pad.deeds()
	if l.is_empty(): return
	var a: Dictionary = l[0]
	var name := Phrases.named(a)
	var said := PackedStringArray([Ui.deed(a.verb), ""]) if name == "" else Phrases.of(a).split("%s")
	var words := said[0] + name + said[1]
	if not pad.ready_for(l): words = e.display_name()
	var w := 27.0 + _long(words)
	var at := cam.unproject_position(top) - Vector2(w / 2.0, 14.0)
	at = at.clamp(Vector2(14, 150), size - Vector2(w + (Hud.RIGHT if Game.hud.side.visible else 60.0) + 14.0, 110)).floor()
	on.draw_style_box(_tag, Rect2(at - Vector2(8, 19), Vector2(w + 16.0, 27)))
	glyph(on, at, "A")
	on.draw_string(Ui.font, at + Vector2(27, 0), words, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Ui.CREAM)
