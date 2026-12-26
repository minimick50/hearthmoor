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
	Game.xp_gained.connect(_learned)

## Several blows at once stand next to each other, and not on top of each other.
func hitsplat(e: Mover, n: int) -> void:
	var near: Array = splats.filter(func(s: Array) -> bool: return is_same(s[0], e) and s[2] < 0.55)
	var x := randf_range(-5.0, 5.0)
	for side: float in [0.0, 30.0, -30.0, 60.0, -60.0, 90.0]:
		if near.all(func(s: Array) -> bool: return absf(float(s[3]) - side) > 19.0): x += side; break
	splats.append([e, n, 0.0, x])
## A word that jumps up over somebody's head.
func shout(e: Mover, what: String, col: Color) -> void: splats.append([e, 0, 0.0, 0.0, what, col])
## Somebody has pointed at a place: [who, where, how long ago].
var pings: Array = []
func ping(who: String, at: Vector3) -> void:
	pings = pings.filter(func(p: Array) -> bool: return p[0] != who) + [[who, at, 0.0]]
	Sfx.play("bell", 0.35)
func click_marker(p: Vector3, col := Color.YELLOW) -> void: marks = [[p, 0.0, col]]

## A line for each skill, for as long as more of it keeps coming.
func _learned(skill: String, amount: float) -> void:
	for d: Array in drops:
		if d[0] != skill: continue
		d[1] += amount
		d[2] = minf(d[2], 0.25)
		return
	var row := 0
	while drops.any(func(d: Array) -> bool: return d[3] == row): row += 1
	drops.append([skill, amount, 0.0, row])

func _process(delta: float) -> void:
	for s: Array in splats: s[2] += delta
	for d: Array in drops: d[2] += delta
	for m: Array in marks: m[1] += delta
	for m: Array in pings: m[2] += delta
	pings = pings.filter(func(m: Array) -> bool: return m[2] < 10.0)
	splats = splats.filter(func(s: Array) -> bool: return s[2] < 1.1 and is_instance_valid(s[0]))
	drops = drops.filter(func(d: Array) -> bool: return d[2] < 2.2)
	marks = marks.filter(func(m: Array) -> bool: return m[1] < 0.45)
	queue_redraw()

## Writing that can be read over anything.
static func say(on: CanvasItem, p: Vector2, t: String, col: Color, sz := 18, f: Font = null) -> void:
	if f == null: f = Ui.font
	on.draw_string_outline(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, 5, Color(0.10, 0.05, 0.16, 0.72 * col.a))
	on.draw_string(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, col)
static func _mid(on: CanvasItem, p: Vector2, t: String, col: Color, sz := 18, f: Font = null) -> void:
	say(on, p - Vector2((f if f != null else Ui.font).get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x / 2.0, 0), t, col, sz, f)

func _bar(p: Vector2, w: float, f: float) -> void:
	draw_style_box(_trough, Rect2(p.x - w / 2.0 - 2.0, p.y - 8.0, w + 4.0, 9.0))
	if f > 0.0: _wool.bg_color = Color("#d4563a").lerp(Color("#8fbf6a"), clampf(f * 1.4 - 0.2, 0.0, 1.0)); draw_style_box(_wool, Rect2(p.x - w / 2.0, p.y - 6.0, maxf(4.0, w * f), 5.0))

static var _pulled := 0.0
static var _what := ""
func _rounds(p: Vector2, n: int, done: float, col: Color) -> void:
	for i in n:
		var c := p + Vector2((i - (n - 1) / 2.0) * 17.0, 0)
		draw_circle(c, 8.0, Color("#1c1328"), true, -1, true)
		draw_circle(c, 6.0, Color("#4a3c5e"), true, -1, true)
		var f := clampf(done - i, 0.0, 1.0)
		if f >= 1.0: draw_circle(c, 6.0, col, true, -1, true); draw_circle(c, 2.4, col.darkened(0.25), true, -1, true)
		elif f > 0.02: draw_arc(c, 3.2, -PI / 2.0, -PI / 2.0 + TAU * f, 20, col, 5.0, true)

func _hoop(cam: Camera3D, at: Vector3, r: float, col: Color, w: float) -> void:
	var pts := PackedVector2Array()
	for i in 33:
		var q := at + Vector3(cos(i * TAU / 32.0) * r, 0.06, sin(i * TAU / 32.0) * r)
		if cam.is_position_behind(q): return
		pts.append(cam.unproject_position(q))
	draw_polyline(pts, col, w, true)

func _tall(t: String) -> float: return Ui.font.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_CENTER, minf(Ui.font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x, 210.0) + 1.0, 16).y

## What somebody in the world says in passing, in a small bubble of its own.
func _bubble(p: Vector2, t: String) -> void:
	var w := minf(Ui.font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x, 210.0)
	var h := Ui.font.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_CENTER, w + 1.0, 16).y
	var r := Rect2(p.x - w / 2.0 - 10.0, p.y - h - 16.0, w + 20.0, h + 10.0)
	draw_style_box(_paper, r)
	draw_colored_polygon(PackedVector2Array([Vector2(p.x - 5, r.end.y - 1), Vector2(p.x + 6, r.end.y - 1), Vector2(p.x, r.end.y + 7)]), _paper.bg_color)
	draw_multiline_string(Ui.font, r.position + Vector2(10, 17), t, HORIZONTAL_ALIGNMENT_CENTER, w + 1.0, 16, -1, Ui.INK)

static var _trough := _flat(Color("#1c1328"), 5)
static var _wool := _flat(Color.WHITE, 3)
static var _paper := _flat(Color("#f1e6cf"), 9)
static var _tag := _flat(Color(0.13, 0.09, 0.19, 0.82), 8)
static func _flat(c: Color, round_ := 6) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = c
	b.set_corner_radius_all(round_)
	return b

func _draw() -> void:
	if main == null or not main.playing: return
	var cam: Camera3D = main.cam
	var movers: Array = [Game.player]
	movers.append_array(Game.world.friends)
	movers.append_array(Game.world.about())
	var seen := get_viewport_rect().grow(400.0)
	for e: Mover in movers:
		var recent: bool = Game.ticks - e.last_hit_tick < 9
		if (e.overhead == "" and not recent and not e is Friend) or not e.is_visible_in_tree(): continue
		var top := e.position + Vector3(0, e.pick_height + 0.25 if e.kind == "npc" else (2.1 if not e is Friend or not (e as Friend).aboard() else 3.1), 0)
		if cam.is_position_behind(top) or e.position.distance_to(Game.player.position) > 25: continue
		var p := cam.unproject_position(top)
		# Somebody right beside the lens is a million dots outside the picture, and nothing can be drawn there.
		if not seen.has_point(p): continue
		# Somebody very tall says it under the compass, and not behind it.
		if p.y < 150.0 and cam.unproject_position(e.position).y > 150.0: p.y = maxf(p.y, 82.0 if e.overhead == "" else 98.0 + _tall(e.overhead))
		if recent: _bar(p, 44.0 if e.size.x < 2 else 76.0, clampf(float(Game.hp) / Game.max_hp() if e == Game.player else float(e.hp) / maxi(1, e.max_hp), 0, 1))
		if e is Friend: _mid(self, p + Vector2(0, 4), (e as Friend).called, Color("#a8f0d8"), 17)
		if e.overhead != "": _bubble(p - Vector2(0, 8 if recent else (16 if e is Friend else 0)), e.overhead)
	# A ward is a small flame that goes round and round you. It flares when it stops something.
	Vows.flare = maxf(0.0, Vows.flare - 0.05)
	for id: String in Game.active_prayers:
		if not DB.prayer(id).has("ward"): continue
		var a := Time.get_ticks_msec() / 520.0
		var q := cam.unproject_position(Game.player.position + Vector3(cos(a) * 0.75, 1.15 + sin(a * 1.7) * 0.12, sin(a) * 0.75))
		var r := 13.0 + 17.0 * Vows.flare
		draw_texture_rect(DB.icon("vow_flame"), Rect2(q - Vector2(r, r), Vector2(r, r) * 2.0), false, {"magic": Color("#d9a8ff"), "ranged": Color("#b8ffa0"), "melee": Color("#ffc0a0")}[DB.prayer(id).ward])
	# Going round a course: how it's going, and what is left to go over.
	if Rounds.running():
		_mid(self, Vector2(size.x / 2.0, size.y - 128.0), Rounds.line(), Color("#ffe39a"), 19, Ui.font_big)
		for o: WorldObject in Rounds.things:
			if not is_instance_valid(o) or not Rounds.left(o) or not o.is_awake() or o.position.distance_to(Game.player.position) > 40.0: continue
			var top := o.position + Vector3(0, 1.9 + 0.12 * sin(Time.get_ticks_msec() / 260.0), 0)
			if cam.is_position_behind(top): continue
			var c := cam.unproject_position(top)
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -10), c + Vector2(9, 0), c + Vector2(0, 10), c + Vector2(-9, 0)]), Color("#1c1328"))
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -7), c + Vector2(6, 0), c + Vector2(0, 7), c + Vector2(-6, 0)]), Color("#ffd060"))
	# How much of a tree or a rock has gone: one round for each log or lump in it.
	var job: Entity = Game.player.face_target if is_instance_valid(Game.player.face_target) else null
	if job is WorldObject and (job as WorldObject).work > 0.0 and not (job as WorldObject).depleted and Game.player.activity.is_valid():
		var o := job as WorldObject
		var wood: bool = o.def["as"] in DB.TREES or o.id.begins_with("tr_plot")
		var of := int(DB.TREES[o.def["as"]].logs) if o.def["as"] in DB.TREES else int((DB.ROCKS.get(o.id.trim_prefix("rock_"), {}) as Dictionary).get("lumps", 0))
		var at := o.position + Vector3(0, 2.3 if wood else 1.35, 0)
		if of > 0 and not cam.is_position_behind(at): _rounds(cam.unproject_position(at), of, o.work, Color("#e0b06a") if wood else Color("#b9c4d6"))
	# The line, and whatever is on the end of it.
	if job is WorldObject and Reel.on(job) and Game.player.activity.is_valid():
		var from: Vector3 = job.position
		var way := (from - Game.player.position) * Vector3(1, 0, 1)
		var rod: bool = "rod" in Game.player.model.held[0]
		var hand := Game.player.position + way.normalized() * (0.42 if rod else 0.35) + way.normalized().cross(Vector3.UP) * (0.22 if rod else 0.0) + Vector3(0, 2.28 if rod else 1.0, 0)
		from.y = maxf(from.y, Game.player.position.y - 0.35)
		var near := Game.player.position + (from - Game.player.position).normalized() * 0.75
		near.y = from.y
		_pulled = lerpf(_pulled if Reel.fish[0] == _what else 0.0, Reel.line, 0.12)
		_what = Reel.fish[0]
		var at := from.lerp(near, _pulled * 0.9) + Vector3(sin(Time.get_ticks_msec() / 210.0) * 0.16, 0, cos(Time.get_ticks_msec() / 260.0) * 0.12)
		if not cam.is_position_behind(at) and not cam.is_position_behind(hand):
			var a := cam.unproject_position(hand)
			var b := cam.unproject_position(at)
			var pts := PackedVector2Array()
			for i in 13: var f := i / 12.0; pts.append(a.lerp(b, f) + Vector2(0, sin(f * PI) * 16.0))
			draw_polyline(pts, Color("#1c1328"), 4.0, true)
			draw_polyline(pts, Color("#f4ecd8"), 1.8, true)
			_hoop(cam, at, 0.30 + 0.05 * sin(Time.get_ticks_msec() / 160.0), Color(1, 1, 1, 0.65), 2.0)
			var r := 21.0 + 9.0 * _pulled
			draw_texture_rect(DB.icon(Reel.fish[0]), Rect2(b - Vector2(r, r + 6.0), Vector2(r, r) * 2.0), false, Color.WHITE.lerp(Color("#33506a"), 0.65 * (1.0 - _pulled)))
	else: _pulled = 0.0
	# A good moment to swing.
	if Stroke.left > 0.0 and Stroke.working():
		var e: Entity = Game.player.face_target if is_instance_valid(Game.player.face_target) else Game.player
		var at: Vector3 = e.position if e != Game.player else Game.player.position
		var f := Stroke.left / Stroke.OPEN
		var ripe := Stroke.left <= Stroke.SWEET + Beat.coat()
		var r := 0.8 if not e is WorldObject else maxf(0.8, (e as WorldObject).size.x * 0.6)
		_hoop(cam, at, r, Color("#1c1328"), 7.0)
		_hoop(cam, at, r, Color("#ffe39a") if ripe else Color("#9ccf6a"), 4.0)
		_hoop(cam, at, r + 1.6 * f, Color(Color("#c8f0a0"), 0.35 + 0.65 * (1.0 - f)), 3.0)
	# A heavy blow on its way: a ring on the ground that closes on the one inside it. When they touch, it lands.
	for n in Game.world.about():
		if not n.dead and n.open >= Game.ticks and n.tell.is_empty(): _mid(self, cam.unproject_position(n.position + Vector3(0, n.pick_height + 0.7, 0)), "open", Ui.ORANGE, 19, Ui.font_big)
		if n.tell.is_empty() or n.dead or cam.is_position_behind(n.position): continue
		var secs: float = int(n.tell.of) * DB.TICK
		var f := clampf(Beat.left(n) / secs, 0.0, 1.0)
		var base := maxf(0.62, n.size.x * 0.62)
		var col: Color = {"melee": Color("#ff7a45"), "ranged": Color("#a9d06a"), "magic": Color("#c39bff")}[n.tell.kind]
		if n.tell.answer != "": col = col.lerp(Color("#8a7c9c"), 0.6)
		var just: bool = Beat.left(n) <= Beat.late()
		_hoop(cam, n.position, base, Color("#1c1328"), 7.0)
		_hoop(cam, n.position, base, Color("#ffe39a") if just else col, 4.0)
		_hoop(cam, n.position, base + 1.7 * f, Color(col, 0.35 + 0.65 * (1.0 - f)), 3.0)
		var p := cam.unproject_position(n.position + Vector3(0, n.pick_height + 0.55, 0))
		draw_circle(p, 17.0, Color("#1c1328"), true, -1, true)
		draw_circle(p, 15.0, col, true, -1, true)
		draw_arc(p, 16.0, -PI / 2.0, -PI / 2.0 + TAU * (1.0 - f), 30, Color("#ffe39a"), 3.0, true)
		draw_texture_rect(DB.icon({"melee": "steel_sword", "ranged": "steel_arrow", "magic": "staff_water"}[n.tell.kind]), Rect2(p - Vector2(11, 11), Vector2(22, 22)), false)
	# Blows: a figure that jumps up and shrinks away. A miss is only a word.
	for s: Array in splats:
		var e: Mover = s[0]
		var c := e.position + Vector3(0, (e.pick_height if e.kind == "npc" else 1.8) * 0.62, 0)
		if cam.is_position_behind(c): continue
		var t: float = s[2] / 1.1
		var p := cam.unproject_position(c) + Vector2(s[3] * (1.0 + t * 1.6), -34.0 * (1.0 - pow(1.0 - t, 2.0)))
		var a := clampf((1.0 - t) * 3.0, 0.0, 1.0)
		if s.size() > 4: _mid(self, p + Vector2(0, -26), s[4], Color(s[5], a), int(lerpf(30.0, 21.0, minf(1.0, t * 3.0))), Ui.font_big)
		elif s[1] > 0:
			var sz := int(lerpf(34.0 if s[1] >= 10 else 29.0, 22.0, minf(1.0, t * 2.2)))
			_mid(self, p, str(s[1]), Color(Color("#ffd9a0") if e != Game.player else Color("#ff8a6a"), a), sz, Ui.font_big)
		else: _mid(self, p, "miss", Color(0.86, 0.80, 0.94, a), 17)
	# Where you have asked to go: a ring that spreads on the ground, like a drop in a puddle.
	for m: Array in pings:
		var head: Vector3 = m[1] + Vector3(0, 2.4 + absf(sin(m[2] * 3.0)) * 0.35, 0)
		if cam.is_position_behind(m[1]) or cam.is_position_behind(head): continue
		var a := clampf(10.0 - m[2], 0.0, 1.0)
		for k in 2: _hoop(cam, m[1], 0.35 + fposmod(m[2] * 0.7 + k * 0.5, 1.0) * 1.1, Color(Color("#6ff0c8"), a * (1.0 - fposmod(m[2] * 0.7 + k * 0.5, 1.0))), 4.0)
		var q := cam.unproject_position(head)
		if not seen.has_point(q): continue
		draw_colored_polygon(PackedVector2Array([q + Vector2(-13, -16), q + Vector2(13, -16), q + Vector2(0, 6)]), Color(Color("#1a1024"), a))
		draw_colored_polygon(PackedVector2Array([q + Vector2(-9, -13), q + Vector2(9, -13), q + Vector2(0, 2)]), Color(Color("#6ff0c8"), a))
		_mid(self, q - Vector2(0, 22), m[0], Color(Color("#a8f0d8"), a), 17)
	for m: Array in marks:
		if cam.is_position_behind(m[0]): continue
		var t: float = m[1] / 0.45
		var pts := PackedVector2Array()
		for i in 21: pts.append(cam.unproject_position(m[0] + Vector3(cos(i * TAU / 20.0), 0.0, sin(i * TAU / 20.0)) * (0.12 + 0.34 * t)))
		draw_polyline(pts, Color(Color("#ff8a50") if m[2] == Color.RED else Color("#ffe39a"), 1.0 - t * t), 3.0, true)
	# What you have just learned, under the name card.
	for d: Array in drops:
		var a := clampf(2.2 - d[2], 0.0, 1.0)
		var y: float = (Game.hud.party.position.y + Game.hud.party.size.y + 16.0 if Game.hud.party.visible else 124.0) + minf(1.0, d[2] / 0.25) * 6.0 + d[3] * 23.0
		draw_texture_rect(Game.hud.skill_icon(d[0]), Rect2(30, y - 16, 21, 21), false, Color(1, 1, 1, a))
		say(self, Vector2(56, y), "+" + ("%.1f" % d[1]).trim_suffix(".0"), Color(Color("#ffe39a"), a), 18)
	var top: Array = action_ui if not action_ui.is_empty() else action
	if Pad.on and Pad.one.where() == "world": Pad.one.view.aim(self); return
	if top.is_empty() or Fingers.used or Game.hud.menu_open(): return
	var a: Dictionary = top[0]
	var name := Phrases.named(a)
	var said := PackedStringArray([Ui.deed(a.verb), ""]) if name == "" else Phrases.of(a).split("%s")
	var words := said[0] + name + said[1]
	# Nothing is said about bare ground. Over the pages and windows it is written just above the belt, out of the way of the item's own card.
	if action_ui.is_empty() and a.has("walk") and top.size() < 2: return
	var w := Ui.font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
	var more := " +%d" % (top.size() - 1) if top.size() > 1 else ""
	var w2 := Ui.font.get_string_size(more, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
	var at := get_local_mouse_position() + Vector2(18, 26)
	if not action_ui.is_empty(): at = Vector2((size.x - w - w2) / 2.0, size.y - 78.0)
	at = at.clamp(Vector2(10, 24), size - Vector2(w + w2 + 14, 12)).floor()
	draw_style_box(_tag, Rect2(at - Vector2(9, 17), Vector2(w + w2 + 18, 24)))
	var wide := func(t: String) -> float: return Ui.font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
	draw_string(Ui.font, at, said[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Ui.CREAM)
	if said[1] != "": draw_string(Ui.font, at + Vector2(wide.call(said[0] + name), 0), said[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Ui.CREAM)
	if name != "": draw_string(Ui.font, at + Vector2(wide.call(said[0]), 0), name, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Ui.bright(Color(a.get("col", "#ffffff"))))
	if more != "": draw_string(Ui.font, at + Vector2(w, 0), more, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#a894c4"))
