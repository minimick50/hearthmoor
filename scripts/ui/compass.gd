class_name Compass
extends Control
## The strip along the top. It shows which way you are facing and what lies that way, and names whatever is straight ahead.

const SIGHT := 75.0     # degrees to each side
const NEAR := {"quest": 90.0, "giant": 500.0, "bank": 60.0, "boat": 80.0, "dungeon": 45.0}
var hud: Hud
var _box: StyleBoxTexture
var _marks: Array = []
var _next := 0.0
var ahead := ""

func setup(h: Hud) -> void:
	hud = h
	_box = Ui.felt("patch_night")
	size = Vector2(400, 44)
	tooltip_text = "Click to face north. Press M for the map"

func layout(v: Vector2) -> void:
	var left := 272.0
	var room := v.x - Hud.RIGHT - left - 60.0
	size.x = clampf(room, 180.0, 460.0)
	position = Vector2(clampf((v.x - size.x) / 2.0, left, left + maxf(0.0, room - size.x)), 8).floor()

func _bearing(at: Vector2) -> float:
	var d := at - Game.player.flat
	return wrapf(rad_to_deg(atan2(d.x, -d.y)) + hud.main.yaw, -180.0, 180.0)
func _x(rel: float) -> float: return size.x / 2.0 + rel / SIGHT * (size.x / 2.0 - 14.0)

## What is worth a mark: the nearest few people with something to ask, the nearest bank and boat, and anything enormous.
func _look() -> void:
	_marks.clear()
	if Game.player.tile.y >= MapData.SURFACE_H: return
	var kinds := {}
	for i: Array in Game.world.map.icons:
		if not NEAR.has(i[0]) or not MapView.wanted(i): continue
		if i[0] == "quest" and not Quest.can_start(i[3]): continue
		var at := Vector2(i[1] + 0.5, i[2] + 0.5)
		var d := at.distance_to(Game.player.flat)
		if d > NEAR[i[0]]: continue
		if not kinds.has(i[0]): kinds[i[0]] = []
		kinds[i[0]].append([d, i[0], at, i])
	for k: String in kinds:
		kinds[k].sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		_marks.append_array(kinds[k].slice(0, 4 if k == "quest" else 1))

func _process(delta: float) -> void:
	if not is_visible_in_tree() or hud.main == null: return
	_next -= delta
	if _next <= 0.0: _next = 0.5; _look()
	queue_redraw()

func _title(m: Array) -> String:
	var paces := "%d paces" % maxi(5, roundi(m[0] / 5.0) * 5)
	match m[1]:
		"quest":
			var q: Dictionary = DB.QUESTS[m[3][3]]
			var who: String = DB.NPCS[q.giver].name if DB.NPCS.has(q.get("giver", "")) else q.name
			return "%s, %s" % [who, paces]
		"giant": return "Something enormous, %s" % paces
		"boat": return "A mooring, %s" % paces
		_: return "%s, %s" % [MapView.NAMES.get(m[1], ""), paces]

func _draw() -> void:
	if hud == null or Game.player == null: return
	draw_style_box(_box, Rect2(0, 0, size.x, 34))
	for k in 16:
		var rel := wrapf(k * 22.5 + hud.main.yaw, -180.0, 180.0)
		if absf(rel) > SIGHT: continue
		var x := _x(rel)
		var a := clampf((SIGHT - absf(rel)) / 18.0, 0.0, 1.0)
		if k % 2 == 1: draw_line(Vector2(x, 14), Vector2(x, 20), Color(0.95, 0.9, 0.85, 0.35 * a), 1.5); continue
		var t: String = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"][k / 2]
		var big := t.length() == 1
		var sz := 21 if big else 15
		var f: Font = Ui.font_big if big else Ui.font
		var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
		draw_string(f, Vector2(x - w / 2.0, 24 if big else 22), t, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, Color(Ui.ORANGE if t == "N" else (Ui.CREAM if big else Color("#a894c4")), a))
	var best := 9.0
	ahead = ""
	for m: Array in _marks:
		var rel := _bearing(m[2])
		var x := _x(clampf(rel, -SIGHT, SIGHT))
		var gone := absf(rel) > SIGHT
		if gone and m[1] != "giant": continue
		var r := lerpf(6.5, 4.0, clampf(m[0] / 70.0, 0.0, 1.0))
		if m[1] in ["quest", "giant"]:
			var c := Color("#ff7a50") if m[1] == "giant" else Ui.ORANGE
			var p := Vector2(x, 32)
			draw_colored_polygon(PackedVector2Array([p + Vector2(0, -r - 1.5), p + Vector2(r + 1.5, 0), p + Vector2(0, r + 1.5), p + Vector2(-r - 1.5, 0)]), Color("#1a1024"))
			draw_colored_polygon(PackedVector2Array([p + Vector2(0, -r), p + Vector2(r, 0), p + Vector2(0, r), p + Vector2(-r, 0)]), c)
		else: MapView.symbol(self, m[1], Vector2(x, 32), r + 2.0)
		if absf(rel) < best: best = absf(rel); ahead = _title(m)
	var place: String = ahead if ahead != "" else Game.world.region_name()
	var w := Ui.font.get_string_size(place, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
	Overlay.say(self, Vector2(size.x / 2.0 - w / 2.0, 57), place, Ui.CREAM, 17)

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT: hud.main.face_north(); accept_event()
