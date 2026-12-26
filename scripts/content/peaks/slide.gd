extends Control
## The Long Slide: a sledge run down the mountain. Steer through the gates, miss everything else. It plays in the world itself.
const Map := preload("map.gd")
const Rows := preload("rows.gd")

## item to have, name, top speed (tiles a second), how well it steers
const SLEDGES := [["racing_sledge", "racing sledge", 6.6, 4.2], ["larch_sledge", "larch sledge", 5.8, 3.8], ["", "borrowed tea tray", 5.0, 3.3]]
## Seconds, after half a second is taken off for each gate.
const MEDALS := [["gold", 7.9], ["silver", 9.7], ["bronze", 12.8]]
const GATES := 10
const GATE_WORTH := 0.5
const WIDE := 2.05
const PRIZES := [["Page of advice", "advice_1", 1, 8], ["Chapter of advice", "advice_2", 1, 36], ["Ten larch planks", "larch_plank", 10, 12], ["Three pots of melted cheese", "cheese_pot", 3, 6], ["Slider's hat", "sliders_hat", 1, 60]]

static func flag(k: String) -> int: return int(Game.flags.get(k, 0))
static func best() -> float: return float(Game.flags.get("slide_best", 0.0))
static func sledge() -> Array:
	for s: Array in SLEDGES: if s[0] == "" or Game.owns(s[0]): return s
	return SLEDGES[-1]

static func track() -> Curve2D:
	var c := Curve2D.new()
	var pts: Array = Map.SLIDE
	for i in pts.size():
		var here := Vector2(pts[i][0], pts[i][1]) + Vector2(0.5, 0.5)
		var a := Vector2(pts[maxi(i - 1, 0)][0], pts[maxi(i - 1, 0)][1])
		var b := Vector2(pts[mini(i + 1, pts.size() - 1)][0], pts[mini(i + 1, pts.size() - 1)][1])
		var way := (b - a) / 6.0
		c.add_point(Vector2(Map.AT) + here, -way, way)
	return c

# ---------------------------------------------------------------- one run
var course: Curve2D
var long := 0.0
var s := 0.0
var u := 0.0
var v := 0.0
var steer := 0.0
var time := 0.0
var ready_in := 2.4
var stunned := 0.0
var hop := 0.0
var passed := 0
var bumps := 0
var gates: Array = []
var things: Array = []
var over := Callable()
var ride: Array = SLEDGES[-1]
var _bits: Array[Node3D] = []
var _sled: MeshInstance3D
var _text: Label
var _big: Label
var _yaw := 0.0
var _hold := 0

func start(cb: Callable, rng_seed := -1) -> void:
	over = cb
	ride = sledge()
	course = track()
	long = course.get_baked_length()
	var r := RandomNumberGenerator.new()
	if rng_seed >= 0: r.seed = rng_seed
	else: r.randomize()
	var last := 0.0
	for i in GATES:
		var at := 9.0 + (long - 15.0) * i / (GATES - 1)
		# Never further across than a sledge can steer in time.
		last = clampf(last + r.randf_range(0.7, 1.9) * (-1.0 if last > 0.0 or (last == 0.0 and r.randf() < 0.5) else 1.0) * (1.0 if r.randf() < 0.8 else 0.3), -1.4, 1.4)
		gates.append({"s": at, "u": last, "done": false})
	for i in GATES - 1:
		var a: Dictionary = gates[i]
		var b: Dictionary = gates[i + 1]
		for k in (1 if i < 3 else 2):
			var at := lerpf(a.s, b.s, r.randf_range(0.4, 0.62))
			var clear := lerpf(a.u, b.u, 0.5)
			var side := r.randf_range(-1.9, 1.9)
			if absf(side - clear) < 1.15: side = clear + (1.35 if clear < 0.0 else -1.35) * (1.0 if k == 0 else 1.25)
			things.append({"s": at, "u": clampf(side, -2.0, 2.0), "hit": false, "model": ["snowman", "slide_rock", "stump_big", "snow_drift"][r.randi() % 4]})
	Scene.playing = true
	Game.player.stop()
	Game.hud.close_windows()
	Game.hud.scene_mode(true)
	_draw_world()
	_draw_buttons()
	_place()

func spot(at: float, across: float) -> Vector2:
	var q := course.sample_baked(clampf(at, 0.0, long), true)
	var w := way(at)
	return q + Vector2(-w.y, w.x) * across
func way(at: float) -> Vector2: return (course.sample_baked(clampf(at + 0.6, 0.0, long), true) - course.sample_baked(clampf(at - 0.6, 0.0, long), true)).normalized()

func _none() -> bool: return DisplayServer.get_name() == "headless"

func _bit(model: String, at: float, across: float, scale_by := 1.0) -> Node3D:
	var mi := MeshInstance3D.new()
	mi.mesh = Models.prop(model)
	Game.world.effects.add_child(mi)
	var q := spot(at, across)
	mi.position = Game.world.map.world_pos(q.x, q.y)
	var w := way(at)
	mi.rotation.y = atan2(-w.x, -w.y)
	mi.scale = Vector3.ONE * scale_by
	_bits.append(mi)
	return mi

func _draw_world() -> void:
	if _none(): return
	for g: Dictionary in gates: g["node"] = _bit("slide_gate", g.s, g.u, 1.0)
	for t: Dictionary in things: t["node"] = _bit(t.model, t.s, t.u, {"snow_drift": 0.6, "stump_big": 0.9, "snowman": 0.85}.get(t.model, 0.9))
	_sled = _bit("sledge", 0, 0, 1.1)
	_yaw = rad_to_deg(atan2(-way(0).x, -way(0).y))

func _draw_buttons() -> void:
	if _none(): return
	Game.hud.root.add_child(self)
	Game.hud.chat.visible = false
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var view := get_viewport_rect().size
	_text = Ui.label(self, "", Vector2(0, 14), Color("#ffe9b0"), 24, view.x, HORIZONTAL_ALIGNMENT_CENTER)
	_big = Ui.label(self, "", Vector2(0, view.y * 0.24), Color.WHITE, 54, view.x, HORIZONTAL_ALIGNMENT_CENTER)
	for side: int in [-1, 1]:
		var b := Button.new()
		b.text = "<  Left" if side < 0 else "Right  >"
		b.position = Vector2(24 if side < 0 else view.x - 184, view.y - 124)
		b.size = Vector2(160, 96)
		b.modulate.a = 0.75
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 26)
		b.button_down.connect(func() -> void: _hold = side)
		b.button_up.connect(func() -> void: _hold = 0)
		add_child(b)

func _process(d: float) -> void:
	if not over.is_valid(): return
	var k := float(_hold) if _hold != 0 else Pad.lean()
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A): k = -1.0
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D): k = 1.0
	steer = k
	step(minf(d, 0.1))

## One moment of the run. steer is -1 (left) to 1 (right).
func step(d: float) -> void:
	if not over.is_valid(): return
	if ready_in > 0.0:
		ready_in -= d
		if _big: _big.text = str(ceili(ready_in / 0.8)) if ready_in > 0.0 else "GO!"
		if ready_in <= 0.0: Sfx.play("wind")
		_place()
		return
	time += d
	hop = maxf(0.0, hop - d)
	if stunned > 0.0: stunned -= d
	else: v = minf(float(ride[2]), v + 3.0 * d)
	u = clampf(u + steer * float(ride[3]) * d * clampf(v / 3.0, 0.3, 1.0), -WIDE, WIDE)
	if absf(u) >= WIDE - 0.02: v = maxf(2.2, v - 4.0 * d)
	var before := s
	s += v * d
	for g: Dictionary in gates:
		if g.done or s < g.s or before > g.s: continue
		g.done = true
		if absf(u - float(g.u)) < 0.95:
			passed += 1
			Sfx.play("coins", 0.6)
			_flash("Gate %d!" % passed)
			if g.has("node"): _gone(g.node)
		else: _flash("Missed")
	for t: Dictionary in things:
		if t.hit or absf(s - float(t.s)) > 0.6 or absf(u - float(t.u)) > (0.62 if t.model != "snow_drift" else 0.5): continue
		t.hit = true
		if t.model == "snow_drift": v *= 0.7; Sfx.play("step_snow"); _flash("Poof"); continue
		bumps += 1
		v = 1.2
		stunned = 0.45
		hop = 0.35
		Sfx.play("hit", 0.8)
		_flash({"snowman": "Sorry!", "slide_rock": "Rock!", "stump_big": "Stump!"}.get(t.model, "Ow!"))
		if t.has("node"): _gone(t.node)
	if _text: _text.text = "%.1f s      Gates %d of %d      %s" % [time, passed, GATES, "Best %.1f" % best() if best() > 0.0 else "First run"]
	if _big and time > 0.8 and _big.text == "GO!": _big.text = ""
	_place()
	if s >= long - 0.5: finish()

func _gone(n: Node3D) -> void:
	if not is_instance_valid(n): return
	Game.world.burst(n.position + Vector3(0, 0.8, 0), Color("#f4fbff"), 12)
	n.visible = false

func _flash(text: String) -> void:
	if _big == null: return
	_big.text = text
	_big.modulate.a = 1.0
	var tw := _big.create_tween()
	tw.tween_interval(0.35)
	tw.tween_property(_big, "modulate:a", 0.0, 0.3)
	tw.tween_callback(func() -> void: _big.text = ""; _big.modulate.a = 1.0)

func _place() -> void:
	var p: Player = Game.player
	var q := spot(s, u)
	p.tile = Vector2i(q)
	p.busy = 3
	p.flat = q
	p.position = Game.world.map.world_pos(q.x, q.y) + Vector3(0, 0.28 + sin(hop / 0.35 * PI) * 0.6, 0)
	if _none(): return
	var w := way(s).rotated(steer * 0.22)
	p._facing = atan2(w.x, w.y)
	p.model.loop_anim = "sit"
	_sled.position = p.position - Vector3(0, 0.26, 0)
	_sled.rotation.y = atan2(-w.x, -w.y)
	_sled.rotation.z = -steer * 0.10
	var ahead := way(s + 1.5)
	var want := rad_to_deg(atan2(-ahead.x, -ahead.y))
	_yaw = rad_to_deg(lerp_angle(deg_to_rad(_yaw), deg_to_rad(want), 0.10))
	Game.hud.main.scene_view = {"at": p.position + Vector3(ahead.x, 0.9, ahead.y), "yaw": _yaw, "pitch": 37.0, "zoom": 10.5}

## Time with the gates taken off, and the medal it earns.
func score() -> float: return time - passed * GATE_WORTH
static func medal(t: float) -> String:
	for m: Array in MEDALS: if t <= float(m[1]): return m[0]
	return ""

func finish() -> void:
	var cb := over
	over = Callable()
	for b in _bits: if is_instance_valid(b): b.queue_free()
	Game.hud.main.scene_view = {}
	Game.hud.scene_mode(false)
	Game.hud.chat.visible = true
	Scene.playing = false
	var p: Player = Game.player
	p.model.loop_anim = "" if p.model else ""
	p.busy = 0
	var t := score()
	var m := medal(t)
	if is_inside_tree(): queue_free()
	else: call_deferred("free")
	pay(t, m)
	cb.call(t, m)

static func pay(t: float, m: String) -> void:
	var place := ["", "bronze", "silver", "gold"].find(m)
	var tokens := 1 + place + (1 if Goals.claimed("roof", "easy") else 0)
	Game.add_xp("agility", (40.0 + Game.lvl("agility") * 2.2) * (1.0 + 0.25 * place))
	Game.give("slide_token", tokens)
	Game.flags["slides"] = flag("slides") + 1
	var first := best() == 0.0 or t < best()
	if first: Game.flags["slide_best"] = snappedf(t, 0.01)
	Game.note("race", "long_slide" + ("_" + m if m != "" else ""))
	if m != "": Game.note("race", "long_slide")
	Game.say("%.1f seconds with the gates taken off%s. You get %d slide token%s.%s" % [t, ": a %s time" % m if m != "" else "", tokens, "" if tokens == 1 else "s", " It's your best yet." if first else ""], Color("#7f0000"))
	Sfx.jingle("task_done")

# ---------------------------------------------------------------- Perrin's side of it
static func ask() -> void:
	if not Actions.need("agility", 30, "stay on a sledge"): return
	var r: Array = sledge()
	Game.hud.choose("You have a %s. Steer with A and D, the arrows or the buttons. Each gate takes half a second off." % r[1], ["Go!", "Not today."], func(i: int) -> void: if i == 0: go())

static func go() -> void: (load("res://scripts/content/peaks/slide.gd").new() as Control).call("start", _again)

static func _again(_t: float, _m: String) -> void:
	Game.player.place(Map.AT + Vector2i(Map.SLIDE[-1][0], Map.SLIDE[-1][1]))
	Game.hud.choose("Perrin's rope can pull you back up.", ["Again!", "To the top, and stop there.", "I'll stay down here."], func(i: int) -> void:
		if i == 2: return
		Game.hud.fade()
		Game.player.teleport(top())
		if i == 0: go())
static func top() -> Vector2i: return Map.AT + Vector2i(108, 77)

static func times() -> void: Game.say("Your best is %s. Gold is %.1f, silver %.1f and bronze %.1f. You've been down %d time%s." % ["%.1f seconds" % best() if best() > 0.0 else "still to come", MEDALS[0][1], MEDALS[1][1], MEDALS[2][1], flag("slides"), "" if flag("slides") == 1 else "s"])

static func swap() -> void:
	Game.hud.pick("You have %d slide tokens." % Game.count("slide_token"), PRIZES.map(func(g: Array) -> String: return "%s (%d tokens)" % [g[0], g[3]]) + ["Nothing."], func(i: int) -> void:
		if i >= PRIZES.size(): return
		buy(i))
static func buy(i: int) -> bool:
	var g: Array = PRIZES[i]
	if not Game.can_hold(g[1], g[2]): Game.say("You have nowhere to put it."); return false
	if not Game.remove_item("slide_token", g[3]): Game.say("Perrin counts your tokens, twice, and shakes his head."); return false
	Game.give(g[1], g[2])
	Game.say("Perrin hands it over as if it was his idea.")
	return true
