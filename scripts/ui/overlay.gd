class_name Overlay
extends Control
## Draws things that float over the world: hitsplats, health bars, speech, XP drops and click markers.

var main: Node3D
var splats: Array = []
var drops: Array = []
var marks: Array = []
var action: Array = []
## What is under the mouse in the interface, such as an item in the bag. Shown instead of `action`.
var action_ui: Array = []

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Game.xp_gained.connect(func(s: String, a: float) -> void: drops.append([s, a, 0.0 - drops.size() * 0.18]))

func hitsplat(e: Mover, n: int) -> void: splats.append([e, n, 0.0, randf_range(-8, 8)])
func click_marker(p: Vector3, col := Color.YELLOW) -> void: marks = [[p, 0.0, col]]

func _process(delta: float) -> void:
	for s: Array in splats: s[2] += delta
	for d: Array in drops: d[2] += delta
	for m: Array in marks: m[1] += delta
	splats = splats.filter(func(s: Array) -> bool: return s[2] < 1.1 and is_instance_valid(s[0]))
	drops = drops.filter(func(d: Array) -> bool: return d[2] < 2.2)
	marks = marks.filter(func(m: Array) -> bool: return m[1] < 0.45)
	queue_redraw()

func text(p: Vector2, s: String, col: Color, sz := 18, center := true) -> void:
	var w := Ui.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x if center else 0.0
	draw_string(Ui.font, p + Vector2(1 - w / 2.0, 1), s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, Color.BLACK)
	draw_string(Ui.font, p + Vector2(-w / 2.0, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, col)

func _draw() -> void:
	if main == null or not main.playing: return
	var cam: Camera3D = main.cam
	var movers: Array = [Game.player]
	movers.append_array(Game.world.npcs)
	for e: Mover in movers:
		var recent: bool = Game.ticks - e.last_hit_tick < 9
		if (e.overhead == "" and not recent) or not e.is_visible_in_tree(): continue
		var top := e.position + Vector3(0, e.pick_height + 0.25 if e.kind == "npc" else 2.1, 0)
		if cam.is_position_behind(top) or e.position.distance_to(Game.player.position) > 25: continue
		var p := cam.unproject_position(top)
		if recent:
			var f := clampf(float(Game.hp) / Game.max_hp() if e == Game.player else float((e as Npc).hp) / (e as Npc).max_hp, 0, 1)
			var w := 40.0 if e.size.x < 2 else 70.0
			draw_rect(Rect2(p.x - w / 2, p.y - 6, w, 6), Color("#c00000"))
			draw_rect(Rect2(p.x - w / 2, p.y - 6, w * f, 6), Color("#00c000"))
		if e.overhead != "": text(p - Vector2(0, 12), e.overhead, Color.YELLOW, 20)
	if not Game.active_prayers.is_empty():
		for id: String in Game.active_prayers:
			if DB.prayer(id).has("ward"):
				var p := cam.unproject_position(Game.player.position + Vector3(0, 2.5, 0))
				draw_texture_rect(DB.icon(DB.prayer(id).icon), Rect2(p - Vector2(16, 40), Vector2(32, 32)), false)
	for s: Array in splats:
		var e: Mover = s[0]
		var c := e.position + Vector3(0, (e.pick_height if e.kind == "npc" else 1.8) * 0.5, 0)
		if cam.is_position_behind(c): continue
		var p := cam.unproject_position(c) + Vector2(s[3], 0)
		var col := Color("#b01010") if s[1] > 0 else Color("#2a5fc0")
		var pts := PackedVector2Array()
		for i in 12: pts.append(p + Vector2.from_angle(i * TAU / 12.0) * (15.0 if i % 2 == 0 else 10.0))
		draw_colored_polygon(pts, col)
		pts.append(pts[0])
		draw_polyline(pts, col.darkened(0.6), 1.0)
		text(p + Vector2(0, 6), str(s[1]), Color.WHITE, 18)
	for m: Array in marks:
		if cam.is_position_behind(m[0]): continue
		var p := cam.unproject_position(m[0])
		var r: float = 9.0 * (1.0 - m[1] / 0.45) + 2.0
		draw_line(p + Vector2(-r, -r), p + Vector2(r, r), m[2], 3.0)
		draw_line(p + Vector2(r, -r), p + Vector2(-r, r), m[2], 3.0)
	for d: Array in drops:
		if d[2] < 0.0: continue
		var y: float = 210.0 - d[2] * 62.0
		var x := size.x - 330.0
		draw_texture_rect(Game.hud.skill_icon(d[0]), Rect2(x - 26, y - 17, 22, 22), false, Color(1, 1, 1, clampf(2.2 - d[2], 0, 1)))
		var t := ("%.1f" % d[1]).trim_suffix(".0")
		draw_string(Ui.font, Vector2(x + 1, y + 1), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(0, 0, 0, clampf(2.2 - d[2], 0, 1)))
		draw_string(Ui.font, Vector2(x, y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1, 1, 1, clampf(2.2 - d[2], 0, 1)))
	var top: Array = action_ui if not action_ui.is_empty() else action
	if not top.is_empty():
		var a: Dictionary = top[0]
		text(Vector2(10, 22), a.verb, Color.WHITE, 20, false)
		var w := Ui.font.get_string_size(a.verb + " ", HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
		var tail: String = a.get("target", "")
		if tail != "": text(Vector2(10 + w, 22), tail, Color(a.col), 20, false)
		if top.size() > 1:
			var w2 := Ui.font.get_string_size(tail + " ", HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x if tail != "" else 0.0
			text(Vector2(10 + w + w2, 22), "/ %d more options" % (top.size() - 1), Color.WHITE, 20, false)
