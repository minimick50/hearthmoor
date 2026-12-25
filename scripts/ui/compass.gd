class_name Compass
extends Control
## The strip along the top. It shows which way you are facing and what lies that way, and names whatever is straight ahead.

const SIGHT := 75.0     # degrees to each side
const NEAR := {"quest": 90.0, "giant": 500.0, "kettle": 400.0, "bank": 60.0, "boat": 80.0, "dungeon": 45.0}
var hud: Hud
var _box: StyleBoxTexture
var _marks: Array = []
var _next := 0.0
var _drip := 0.0
var _drawn := Vector3.INF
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
	var fell := Fallen.row()
	if not fell.is_empty() and int(fell.z) < MapData.SURFACE_H:
		var where := Vector2(int(fell.x) + 0.5, int(fell.z) + 0.5)
		_marks.append([where.distance_to(Game.player.flat), "satchel", where, null])
	var kinds := {}
	for i: Array in Game.world.map.icons:
		if not NEAR.has(i[0]): continue
		var at := Vector2(i[1] + 0.5, i[2] + 0.5)
		var d := at.distance_to(Game.player.flat)
		if d > NEAR[i[0]] or not MapView.wanted(i): continue
		if i[0] == "quest" and not Quest.can_start(i[3]): continue
		if not kinds.has(i[0]): kinds[i[0]] = []
		kinds[i[0]].append([d, i[0], at, i])
	for k: String in kinds:
		kinds[k].sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		_marks.append_array(kinds[k].slice(0, 4 if k == "quest" else 1))
	if Game.lvl("noticing") >= 25: for o: WorldObject in Game.world.of("glint"): var at := Vector2(o.tile) + Vector2(0.5, 0.5); _marks.append([at.distance_to(Game.player.flat), "glint", at, null])
	var her: Npc = preload("res://scripts/content/vale/hunts.gd").bird
	if is_instance_valid(her) and her.def.name == "Duchess": _marks.append([her.flat.distance_to(Game.player.flat), "duchess", her.flat, null])
	for f in Game.world.friends: if f.tile.y < MapData.SURFACE_H and Game.player.tile.y < MapData.SURFACE_H: _marks.append([f.flat.distance_to(Game.player.flat), "friend", f.flat, f])

func _pointed() -> Array: return hud.overlay.pings.map(func(m: Array) -> Array: return [Vector2(m[1].x, m[1].z).distance_to(Vector2(Game.player.position.x, Game.player.position.z)), "ping", Vector2(m[1].x, m[1].z), m[0]])

func _process(delta: float) -> void:
	if not is_visible_in_tree() or hud.main == null: return
	_next -= delta
	_drip -= delta
	var now := Vector3(hud.main.yaw, Game.player.flat.x, Game.player.flat.y)
	# It's the same picture until somebody turns or takes a step, apart from the rain on the dial.
	if _next <= 0.0: _next = 0.5; _look()
	elif now.distance_squared_to(_drawn) < 0.0004 and not hud.overlay.pings.size() > 0 and (_drip > 0.0 or Weather.shown == "fair"): return
	_drawn = now
	_drip = 0.05
	queue_redraw()

func _title(m: Array) -> String:
	var paces := "%d paces" % maxi(5, roundi(m[0] / 5.0) * 5)
	match m[1]:
		"quest":
			var q: Dictionary = DB.QUESTS[m[3][3]]
			var who: String = DB.NPCS[q.giver].name if DB.NPCS.has(q.get("giver", "")) else q.name
			return "%s, %s" % [who, paces]
		"satchel": return "Your satchel, %s" % paces
		"giant": return "Something enormous, %s" % paces
		"kettle": return "Dolly, %s" % paces
		"boat": return "A mooring, %s" % paces
		"glint": return "Something small, %s" % paces
		"duchess": return "Duchess, %s" % paces
		"ping": return "%s is pointing here, %s" % [m[3], paces]
		"friend": return "%s, %s" % [m[3].called if is_instance_valid(m[3]) else "A friend", paces]
		_: return "%s, %s" % [MapView.NAMES.get(m[1], ""), paces]

func _draw() -> void:
	if hud == null or Game.player == null: return
	draw_style_box(_box, Rect2(0, 0, size.x, 34))
	# All the notches, then all the small letters, then the big ones, so that each kind is drawn in one go.
	for k: int in [1, 3, 5, 7, 9, 11, 13, 15, 2, 6, 10, 14, 0, 4, 8, 12]:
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
	for m: Array in _marks + _pointed():
		var rel := _bearing(m[2])
		var x := _x(clampf(rel, -SIGHT, SIGHT))
		var gone := absf(rel) > SIGHT
		if gone and not m[1] in ["satchel", "giant", "kettle", "friend", "ping", "duchess"]: continue
		var r := lerpf(6.5, 4.0, clampf(m[0] / 70.0, 0.0, 1.0))
		if m[1] in ["satchel", "quest", "giant", "kettle", "friend", "ping", "glint", "duchess"]:
			var c: Color = {"satchel": Color("#f0c890"), "giant": Color("#ff7a50"), "kettle": Color("#5fd0d8"), "friend": Color("#6ff0c8"), "ping": Color("#ffffff"), "glint": Color("#ffe680"), "duchess": Color("#f4f4ff")}.get(m[1], Ui.ORANGE)
			var p := Vector2(x, 32)
			draw_colored_polygon(PackedVector2Array([p + Vector2(0, -r - 1.5), p + Vector2(r + 1.5, 0), p + Vector2(0, r + 1.5), p + Vector2(-r - 1.5, 0)]), Color("#1a1024"))
			draw_colored_polygon(PackedVector2Array([p + Vector2(0, -r), p + Vector2(r, 0), p + Vector2(0, r), p + Vector2(-r, 0)]), c)
		else: MapView.symbol(self, m[1], Vector2(x, 32), r + 2.0)
		if absf(rel) < best: best = absf(rel); ahead = _title(m)
	_dial(Vector2(12, 17))
	var place: String = ahead if ahead != "" else Game.world.region_name()
	var w := Ui.font.get_string_size(place, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
	Overlay.say(self, Vector2(size.x / 2.0 - w / 2.0, 57), place, Ui.CREAM, 17)

## The sky, pinned to the end of the strip: where the sun or the moon is, and what is coming down.
func _dial(c: Vector2) -> void:
	Ui.spot(self, c, 17.0, Color("#1c1328"))
	if Game.world.in_depths:
		Ui.spot(self, c, 14.5, Color("#2c2038"))
		for i in 3: draw_colored_polygon(PackedVector2Array([c + Vector2(-8 + i * 6, -11 + absf(i - 1.0) * 2.0), c + Vector2(-3 + i * 6, -11 + absf(i - 1.0) * 2.0), c + Vector2(-5.5 + i * 6, -3 + (i % 2) * 5)]), Color("#6b5a80"))
		return
	var light := Hours.light()
	var k := Weather.shown
	var m := Weather.much
	Ui.spot(self, c, 14.5, Color(light[0]).lerp(Color("#5d5878"), 0.6 * m if k in ["rain", "storm", "mist"] else 0.0))
	# The day runs from the first light at 0 to the edge of night at 0.7, and the moon has the rest.
	var t := Hours.now()
	var sun: bool = t < 0.70
	var f := t / 0.70 if sun else (t - 0.70) / 0.30
	var at := c + Vector2(lerpf(-9.0, 9.0, f), 5.0 - sin(f * PI) * 11.0)
	if sun: Ui.spot(self, at, 5.0, Color("#ffd27a").lerp(Color("#ff9a5a"), absf(f - 0.45) * 1.6))
	else: Ui.spot(self, at, 4.6, Color("#efe8ff")); Ui.spot(self, at + Vector2(2.2, -1.2), 3.8, light[0])
	if k != "fair" and m > 0.4:
		var tm := Time.get_ticks_msec() / 1000.0
		match k:
			"rain", "storm":
				for i in 4: var y := fposmod(tm * 14.0 + i * 5.3, 14.0) - 5.0; draw_line(c + Vector2(-7 + i * 4.6, y), c + Vector2(-8.4 + i * 4.6, y + 5.0), Color("#dfe4ff"), 1.6, true)
				if k == "storm": draw_polyline(PackedVector2Array([c + Vector2(2, -9), c + Vector2(-2, 0), c + Vector2(2, 0), c + Vector2(-2, 9)]), Color("#ffe39a"), 2.2, true)
			"mist": for i in 3: draw_line(c + Vector2(-9 + sin(tm + i) * 2.0, -2 + i * 5), c + Vector2(8 + sin(tm + i) * 2.0, -2 + i * 5), Color(0.95, 0.94, 1.0, 0.75), 2.4, true)
			"snow": for i in 5: Ui.spot(self, c + Vector2(-8 + i * 4, fposmod(tm * 5.0 + i * 6.1, 18.0) - 8.0), 1.5, Color.WHITE)
			"dust": for i in 4: var x := fposmod(tm * 22.0 + i * 7.0, 20.0) - 11.0; draw_line(c + Vector2(x, -6 + i * 4), c + Vector2(x + 5, -7 + i * 4), Color("#ffd9a0"), 1.6, true)
			"haze": draw_arc(at, 8.0, 0, TAU, 20, Color("#ffe0a0", 0.8), 1.6, true)
	tooltip_text = "%s. %s\nClick to face north. Press M for the map" % [Hours.title(), "%s: %s" % [Weather.title(), Weather.KINDS[Weather.now()][2].left(1).to_lower() + Weather.KINDS[Weather.now()][2].substr(1)] if Weather.now() != "" else ""]

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT: hud.main.face_north(); accept_event()
