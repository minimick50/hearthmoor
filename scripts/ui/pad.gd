class_name Pad
extends Node
## A controller: a Steam Deck's own sticks and buttons, or any other that's plugged in.
## Out in the world the left stick walks and the right one looks round. Whatever is closest in front of you is picked out: A does it, X shows everything that can be done, L1 and R1 pick something else.
## In a window the left stick goes from one thing to the next, A presses it, X is its menu, B goes back and the right stick scrolls.
## A mouse, a trackpad and a touch screen go on working beside it. Whichever was used last decides what's shown.

const DEAD := 0.26
## Marks the pretend mouse, so that it isn't taken for a real one.
const MINE := 77
## How far off something can be and still be picked out by itself, and by hand.
const NEAR := 6.0
const FAR := 11
const FIRST := 0.34
const NEXT := 0.115
const LOOPS := [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_X, JOY_BUTTON_Y, JOY_BUTTON_B, JOY_BUTTON_A]
const LOOP_NAMES := ["left", "up", "right", "down", "X", "Y", "B", "A"]

## True while the controller is what's being used.
static var on := false
static var one: Pad
static var dev := 0

var main: Node3D
var hud: Hud
var view: PadView
var keys: PadKeys
## In the pages at the side.
var inside := false
## What A would be used on, and whether it was picked by hand.
var goal: Entity
var by_hand := false
## What the frame is round in a window: {c: control, i: which part of it, or -1}.
var spot := {}
var belting := false
var _r2 := false
var _known: Array = []
var _where := ""
var _place := Rect2()
var _last := {}
var _pointed := Vector2.INF
var _held := Vector2.ZERO
var _again := 0.0
var _down := false
var _mouse := 0.0
var _mouse_at := -10000
var _facing := Vector2(0, 1)
var _walking := false
var _ticked := -1
## The line that somebody is walking along: where it starts, which way it goes, and the tile it was last looked at from.
var _lane := Vector2.ZERO
var _lane_way := Vector2.ZERO
var _lane_at := Vector2i.ZERO
var _off_at := -10000
var _look := 0.0
var _stood := Vector2i(-1, -1)

func _init(m: Node3D) -> void:
	main = m
	one = self

func _ready() -> void:
	hud = main.hud
	view = PadView.new()
	view.pad = self
	hud.root.add_child(view)
	keys = PadKeys.new()
	keys.pad = self
	hud.root.add_child(keys)
	hud.root.move_child(view, -1)
	_known = hud.root.get_children()

# ---------------------------------------------------------------- the sticks and buttons
static func stick(right := false) -> Vector2:
	var v := Vector2(Input.get_joy_axis(dev, JOY_AXIS_RIGHT_X if right else JOY_AXIS_LEFT_X), Input.get_joy_axis(dev, JOY_AXIS_RIGHT_Y if right else JOY_AXIS_LEFT_Y))
	var l := v.length()
	return Vector2.ZERO if l < DEAD else v / l * minf(1.0, (l - DEAD) / (0.92 - DEAD))

## Left or right, for whatever is steered: the stick, or the cross.
static func lean() -> float:
	if one == null: return 0.0
	var x := stick().x
	if Input.is_joy_button_pressed(dev, JOY_BUTTON_DPAD_LEFT): x = -1.0
	if Input.is_joy_button_pressed(dev, JOY_BUTTON_DPAD_RIGHT): x = 1.0
	return x

func _wake(d: int) -> void:
	dev = d
	if on: return
	on = true
	Fingers.used = false
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	_pointed = Vector2.INF
	_where = ""
	Settings.met_pad()
	_told()

func _sleep() -> void:
	if not on: return
	on = false
	inside = false
	belting = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if main.playing and not Scene.playing: hud.side.visible = hud.tab != ""
	_told()

## Everything that names a key says it another way now.
func _told() -> void:
	hud.line._hint()
	hud.panels.tell_how()
	hud.belt.refresh()
	hud.belt.letters.queue_redraw()
	view.queue_redraw()

func _input(ev: InputEvent) -> void:
	if ev is InputEventJoypadButton:
		get_viewport().set_input_as_handled()
		if ev.pressed: _wake(ev.device)
		if ev.pressed: _press(ev.button_index)
		else: _release(ev.button_index)
	elif ev is InputEventJoypadMotion:
		get_viewport().set_input_as_handled()
		if absf(ev.axis_value) > 0.5 and Time.get_ticks_msec() - _mouse_at > 900: _wake(ev.device)
		if ev.device != dev: return
		if ev.axis == JOY_AXIS_TRIGGER_LEFT: _belt(ev.axis_value > (0.25 if belting else 0.45))
		elif ev.axis == JOY_AXIS_TRIGGER_RIGHT:
			var is_down: bool = ev.axis_value > (0.25 if _r2 else 0.45)
			if is_down and not _r2: _wake(ev.device); _trigger()
			_r2 = is_down
	elif ev is InputEventMouse and ev.device != MINE:
		# A thumb that only rests on a trackpad moves it a little.
		if ev is InputEventMouseMotion:
			if Time.get_ticks_msec() - _mouse_at > 400: _mouse = 0.0
			_mouse_at = Time.get_ticks_msec()
			_mouse += ev.relative.length()
			if _mouse > 14.0: _sleep()
		elif ev.pressed: _sleep()
	elif ev is InputEventScreenTouch: _sleep()

func _belt(b: bool) -> void:
	if b == belting: return
	if b: _wake(dev)
	belting = b and main.playing
	hud.belt.letters.queue_redraw()

func _trigger() -> void:
	match where():
		"world": Combat.arm()
		"window": if spot.get("c") is MapView: spot.c.zoom_by(1.4, spot.c.size / 2.0)

# ---------------------------------------------------------------- what the buttons are for just now
## Which part of the game has the controller: whatever lies on top.
func where() -> String:
	if keys.visible: return "keys"
	if hud.menu_open(): return "menu"
	if hud.title != null: return "title"
	if hud.chat_over.visible: return "talk"
	var e := extra()
	if e != null and "steer" in e: return "steer"
	if Scene.playing: return "scene"
	if not main.playing: return ""
	if Placing.on(): return "place"
	if e != null: return "game"
	if hud.windows.win != null: return "window"
	return "pages" if inside and hud.side.visible else "world"

## A small game or a question with a panel of its own, that isn't one of the windows.
func extra() -> Control:
	for c in hud.root.get_children():
		if c is Control and c.visible and not c in _known and not c is Placing and not c.is_queued_for_deletion() and ("steer" in c or not spots([c]).is_empty()): return c
	return null

func _press(b: JoyButton) -> void:
	var w := where()
	if w == "scene":
		if Scene.may_skip: Scene.hurry = true
		return
	if belting and w in ["world", "pages"]:
		if b in LOOPS: hud.belt.use(LOOPS.find(b)); return
	match b:
		JOY_BUTTON_START:
			if w == "keys": keys.done()
			elif w in ["world", "pages", "window"]:
				var was: bool = w == "pages" and hud.tab == "settings"
				hud.close_windows()
				inside = not was
				if inside: hud.show_tab("settings"); _where = ""
			return
		JOY_BUTTON_BACK:
			if w in ["world", "pages", "window"]: hud.windows.toggle_map()
			return
	match w:
		"world": _in_world(b)
		"place": _in_place(b)
		"steer", "": pass
		_: _in_window(b, w)

func _release(b: JoyButton) -> void:
	if b == JOY_BUTTON_A and _down:
		_down = false
		_button(MOUSE_BUTTON_LEFT, false)

func _process(delta: float) -> void:
	if not on and Input.get_connected_joypads().is_empty(): return
	_look = maxf(0.0, _look - delta)
	var w := where()
	if main.playing and not Scene.playing:
		if w in ["world", "place"]: _turn(delta)
		if w == "world": _walk()
		elif _walking: _walking = false
	if not on: return
	if w == "world":
		# The pages are only there while you're in them, so that there's more to see on a small screen.
		hud.side.visible = false
		_target()
		if spot.has("c"): spot = {}
		_where = w
	elif w in ["keys", "menu", "title", "talk", "game", "window", "pages"]:
		_settle(w)
		_stick_moves(delta, w)
	elif w == "place": _slide_it(delta)
	view.queue_redraw()

# ---------------------------------------------------------------- out in the world
func _turn(delta: float) -> void:
	var r := stick(true)
	main.yaw -= r.x * absf(r.x) * delta * 210.0 if absf(r.x) > 0.0 else 0.0
	main.pitch += r.y * absf(r.y) * delta * 110.0
	if belting or where() != "world": return
	var z := float(Input.is_joy_button_pressed(dev, JOY_BUTTON_DPAD_DOWN)) - float(Input.is_joy_button_pressed(dev, JOY_BUTTON_DPAD_UP))
	if z != 0.0: main.zoom = clampf(main.zoom + z * delta * 14.0, 5.0, 30.0 if Game.aboard else 24.0)

## Which way on the map a push of the stick is, as the lens stands now.
func _bearing(v: Vector2) -> Vector2: return v.rotated(-deg_to_rad(main.yaw))

func _walk() -> void:
	var p: Player = Game.player
	var v := stick()
	if v == Vector2.ZERO:
		# Let go, and you stop on the next tile.
		if _walking and p.target == null and not Game.aboard: p.path.clear()
		_walking = false
		return
	var d := _bearing(v).normalized()
	_facing = d
	if p.dying or p.busy > 0 or p.stunned > 0: return
	if Game.aboard:
		if _ticked != Game.ticks or not _walking: _ticked = Game.ticks; _walking = true; p.walk_to(p.tile + Vector2i((d * 9.0).round()))
		return
	var fresh: bool = not _walking or p.target != null or p.activity.is_valid() or p.trail != null
	if fresh:
		p.stop()
		_lane = Vector2(p.tile)
		# Off at once, and not at the next beat of the clock. Now and then only, or the world would hurry along with every push.
		if Time.get_ticks_msec() - _off_at > 3000 and p.under_attack_by == null: _off_at = Time.get_ticks_msec(); main.acc = maxf(main.acc, DB.TICK)
	elif _lane_way.dot(d) < 0.985 or absf((Vector2(p.tile) - _lane).cross(d)) > 2.6: _lane = Vector2(p.tile)
	elif p.tile == _lane_at and not p.path.is_empty(): return
	_walking = true
	_lane_way = d
	_lane_at = p.tile
	p.path = steps(p.tile, d, _lane)

## The way on from a tile, following a line that goes in direction d from lane: as far along it as six steps can get, round a tree or a barrel if there's one in the way.
static func steps(from: Vector2i, d: Vector2, lane: Vector2) -> Array[Vector2i]:
	var ways: Array = Paths.STEPS.duplicate()
	ways.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return Vector2(a).normalized().dot(d) > Vector2(b).normalized().dot(d))
	var came := {from: from}
	var ring: Array[Vector2i] = [from]
	var best := from
	var most := 0.45
	var off0 := absf((Vector2(from) - lane).cross(d))
	for n in range(1, 7):
		var next: Array[Vector2i] = []
		for t in ring: for s: Vector2i in ways:
			var to := t + s
			if came.has(to) or not Game.world.can_step(t, s): continue
			var on := (Vector2(to) - Vector2(from)).dot(d)
			# No more than three steps are ever spent on getting round something.
			if n - on > 3.6: continue
			came[to] = t
			next.append(to)
			var good := on - absf((Vector2(to) - lane).cross(d)) * 0.5 + off0 * 0.5 - (n - on) * 0.25
			if good > most + 0.001: most = good; best = to
		ring = next
	var out: Array[Vector2i] = []
	while best != from: out.push_front(best); best = came[best]
	return out

func _worth(e: Entity) -> bool: return e != null and is_instance_valid(e) and e.active() and not e is Adventurer and not (e is Npc and (e as Npc).dead) and not e.options().is_empty()

func _off(e: Entity) -> Vector2:
	var c := e.pick_box().get_center() - Game.player.position
	return Vector2(c.x, c.z)

## Picks out the thing that's closest in front of you, unless one was picked by hand and is still about.
func _target() -> void:
	var p: Player = Game.player
	if by_hand and _worth(goal) and goal.dist(p.tile) <= FAR + 3 and Game.world.same_floor(goal.tile, p.tile): return
	by_hand = false
	if _look > 0.0 and _worth(goal): return
	# It doesn't wander off to something else while you stand still.
	if not _walking and p.tile == _stood and _worth(goal) and goal.dist(p.tile) <= NEAR: return
	_stood = p.tile if not _walking and p.path.is_empty() else Vector2i(-1, -1)
	_look = 0.12
	if not _walking and p.target != null and _worth(p.target): goal = p.target; return
	if not _walking and p.model != null: var z := p.model.global_basis.z; _facing = Vector2(z.x, z.z).normalized() if Vector2(z.x, z.z).length() > 0.1 else _facing
	var best: Entity = null
	var least := 99.0
	var room := hud.root.get_viewport_rect().grow(-20)
	var reach := NEAR * (2.0 if Game.aboard else 1.0)
	for e: Entity in Game.world.close_by(p.tile, int(reach)):
		if not _worth(e) or (e == Game.world.boat and Game.aboard): continue
		var o := _off(e)
		var far := maxf(float(e.dist(p.tile)), 0.0) * 0.6 + o.length() * 0.4
		# Rather not something that's behind a page, or off the edge of the screen.
		var seen: Vector2 = main.cam.unproject_position(e.pick_box().get_center())
		var cost := (0.0 if room.has_point(seen) and not hud.mouse_over_ui(seen) else 4.0) + far + (1.0 - (o.normalized().dot(_facing) if o.length() > 0.3 else 1.0)) * 1.7 - (0.4 if e.kind == "item" else 0.0) - (0.7 if e == goal else 0.0)
		if far <= reach and cost < least: least = cost; best = e
	goal = best

## Another one, to the left or the right of this one as you see them.
func _other(way: int) -> void:
	var l: Array = []
	var room := hud.root.get_viewport_rect().grow(-20)
	for e: Entity in Game.world.close_by(Game.player.tile, FAR):
		var at := e.pick_box().get_center()
		if not _worth(e) or main.cam.is_position_behind(at): continue
		var s: Vector2 = main.cam.unproject_position(at)
		if room.has_point(s) and not hud.mouse_over_ui(s): l.append([s.x, e])
	if l.is_empty(): return
	l.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var i := l.map(func(a: Array) -> Entity: return a[1]).find(goal)
	goal = l[posmod(i + way, l.size()) if i >= 0 else (0 if way > 0 else l.size() - 1)][1]
	by_hand = true
	Sfx.play("click", 0.3)

## What can be done to what's picked out, best first, and whether A does the first of them straight away.
func deeds() -> Array: return main.menu_of({"ents": [goal], "ground": Vector3.INF}) if _worth(goal) else []
func ready_for(l: Array) -> bool: return not l.is_empty() and (hud.sel_item >= 0 or hud.sel_spell != "" or l[0].verb == goal.options()[0])

func _in_world(b: JoyButton) -> void:
	var p: Player = Game.player
	if Beat.coming() != null and b in [JOY_BUTTON_A, JOY_BUTTON_B, JOY_BUTTON_X]:
		Beat.answer({JOY_BUTTON_A: "strike", JOY_BUTTON_B: "step", JOY_BUTTON_X: "brace"}[b])
		return
	match b:
		JOY_BUTTON_A:
			if Stroke.left > 0.0 and Stroke.working(): Stroke.strike(); return
			if Game.aboard and Game.world.boat.gust > 0: Game.world.boat.trim(); return
			var l := deeds()
			if l.is_empty(): return
			if not ready_for(l): _all(); return
			hud.close_windows()
			_walking = false
			l[0].fn.call()
			hud.overlay.click_marker(goal.pick_box().get_center() * Vector3(1, 0, 1) + Vector3(0, goal.position.y, 0), Color.RED)
			hud.clear_selection()
		JOY_BUTTON_X: _all()
		JOY_BUTTON_B:
			if hud.sel_item >= 0 or hud.sel_spell != "": hud.clear_selection()
			else:
				p.stop()
				by_hand = false
				if Game.aboard: Game.world.boat.halt()
		JOY_BUTTON_Y:
			if hud.tab == "": hud.show_tab("inv")
			hud.side.visible = true
			inside = true
		JOY_BUTTON_LEFT_SHOULDER: _other(-1)
		JOY_BUTTON_RIGHT_SHOULDER: _other(1)
		JOY_BUTTON_LEFT_STICK: hud.toggle_run(); Game.say("You'll run." if Game.running else "You'll walk.")
		JOY_BUTTON_RIGHT_STICK: main.face_north()
		JOY_BUTTON_DPAD_LEFT: hud.windows.open_next()
		JOY_BUTTON_DPAD_RIGHT: hud.line.talk()

## Everything that can be done just there: with what's picked out, and with whoever stands beside it.
func _all() -> void:
	var p: Player = Game.player
	var here: Vector2i = goal.tile if _worth(goal) else p.tile
	var ents: Array = [goal] if _worth(goal) else []
	for e: Entity in Game.world.close_by(here, 1 if not ents.is_empty() else 2): if e != goal and e.active() and ents.size() < 6 and not (e is Npc and (e as Npc).dead): ents.append(e)
	var front := p.position + Vector3(_facing.x, 0, _facing.y) * 3.0
	var l: Array = main.menu_of({"ents": ents, "ground": front if Company.together() else Vector3.INF})
	if l.is_empty(): return
	var c: Vector3 = goal.pick_box().get_center() if _worth(goal) else p.position + Vector3(0, 1, 0)
	by_hand = _worth(goal)
	hud.open_menu(main.cam.unproject_position(c) + Vector2(0, 30), l)

## Somewhere to put a piece of furniture: the stick moves it a tile at a time.
func _in_place(b: JoyButton) -> void:
	match b:
		JOY_BUTTON_A: Placing.one.put()
		JOY_BUTTON_B: Placing.stop()
		JOY_BUTTON_X, JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER: Placing.one.turn()
		JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN: _shove(_cross(b))

func _shove(v: Vector2) -> void:
	var d := _bearing(v)
	Placing.one.move(Placing.one.at + (Vector2i(int(signf(d.x)), 0) if absf(d.x) > absf(d.y) else Vector2i(0, int(signf(d.y)))))

func _slide_it(delta: float) -> void:
	var v := _axis(stick())
	if _due(v, delta): _shove(v)

# ---------------------------------------------------------------- in a window
static func _cross(b: JoyButton) -> Vector2: return {JOY_BUTTON_DPAD_LEFT: Vector2.LEFT, JOY_BUTTON_DPAD_RIGHT: Vector2.RIGHT, JOY_BUTTON_DPAD_UP: Vector2.UP, JOY_BUTTON_DPAD_DOWN: Vector2.DOWN}.get(b, Vector2.ZERO)
static func _axis(v: Vector2) -> Vector2: return Vector2.ZERO if v.length() < 0.35 else (Vector2(signf(v.x), 0) if absf(v.x) > absf(v.y) else Vector2(0, signf(v.y)))

## Whether a direction that's being held counts again: at once, after a third of a second, and then quickly.
func _due(v: Vector2, delta: float) -> bool:
	if v != _held: _held = v; _again = FIRST; return v != Vector2.ZERO
	if v == Vector2.ZERO: return false
	_again -= delta
	if _again > 0.0: return false
	_again = NEXT
	return true

func _roots(w: String) -> Array:
	match w:
		"keys": return [keys]
		"menu": return [hud.menu]
		"title": return [hud.title]
		"talk": return [hud.chat_over]
		"game": return [extra()]
		"window": return [hud.windows.win] + ([hud.side] if hud.side.visible else [])
		# Everything else on the screen as well: who is with you, the bars on your card, the sails.
		"pages": return [hud.side, hud.strip, hud.party, hud.card, hud.day_button, hud.sea_panel]
	return []

## Everything that can be pressed in there: {c, i, r: where on the screen, list: the scrolling list that it's in, seen: whether it can be seen}.
static func spots(roots: Array) -> Array:
	var out: Array = []
	for r: Variant in roots: if r != null and is_instance_valid(r): _gather(r, null, out)
	return out

static func _gather(c: Control, list: ScrollContainer, out: Array) -> void:
	if not c.visible or c.is_queued_for_deletion(): return
	if c is ScrollContainer: list = c
	var add := func(r: Rect2, i: int) -> void:
		out.append({"c": c, "i": i, "r": r, "list": list, "seen": list == null or list.get_global_rect().grow(2.0).has_point(r.get_center())})
	if c.has_method("spots"):
		var l: Array = c.spots()
		for i in l.size(): if l[i] is Rect2: add.call(c.get_global_transform() * l[i], i)
	elif c is ItemSlot:
		if c.item != "" and c.entries.is_valid(): add.call(c.get_global_rect(), -1)
	elif c is BaseButton:
		if not c.disabled: add.call(c.get_global_rect(), -1)
	elif c is LineEdit or c is HSlider or (c.has_method("_gui_input") and c.mouse_filter == Control.MOUSE_FILTER_STOP): add.call(c.get_global_rect(), -1)
	for k in c.get_children(): if k is Control and not k is ScrollBar: _gather(k, list, out)

## Where the framed thing is now, or an empty rectangle if it's gone.
func frame() -> Rect2:
	var c: Variant = spot.get("c")
	if c == null or not is_instance_valid(c) or not c.is_visible_in_tree() or c.is_queued_for_deletion(): return Rect2()
	if spot.i < 0: return c.get_global_rect()
	var l: Array = c.spots()
	return c.get_global_transform() * (l[spot.i] as Rect2) if spot.i < l.size() and l[spot.i] is Rect2 else Rect2()

## Keeps the frame round something that's there: what it was round last time, whatever is closest to that, or the first thing.
func _settle(w: String) -> void:
	var id := w + ":" + (hud.windows.win_name if w == "window" else (hud.tab if w == "pages" else (str(hud.cur_talk) + hud.talk_state if w == "talk" else "")))
	var new := id != _where
	if new:
		if _where != "": _last[_where] = _place
		_where = id
		spot = {}
	var r := frame()
	if r.size == Vector2.ZERO:
		var l := spots(_roots(w))
		if l.is_empty(): spot = {}; return
		if new and _last.has(id) and not w in ["talk", "menu", "title"]: spot = _closest(l, _last[id].get_center())
		elif new: spot = _first(l, w)
		else: spot = _closest(l, _place.get_center())
		r = frame()
	_place = r
	_point(r.get_center())

func _closest(l: Array, at: Vector2) -> Dictionary:
	var best: Dictionary = l[0]
	for s: Dictionary in l: if s.seen and (not best.seen or s.r.get_center().distance_to(at) < best.r.get_center().distance_to(at)): best = s
	return best

## The first thing in a new window. Never the box for searching, or the X in the corner.
func _first(l: Array, w: String) -> Dictionary:
	var best: Dictionary = {}
	for s: Dictionary in l:
		if s.c is LineEdit or not s.seen or (s.c is Button and s.c.text == "X"): continue
		if w == "title":
			if best.is_empty() or s.r.get_area() > best.r.get_area(): best = s
		elif best.is_empty() or (w == "keys" and s.c is Button and s.c.text.to_lower() == "g"): best = s
	return best if not best.is_empty() else l[0]

## On to the next thing that way.
func _go(d: Vector2, w: String) -> void:
	var c: Variant = spot.get("c")
	if c is HSlider and d.x != 0.0: c.value += d.x * maxf(c.step, (c.max_value - c.min_value) / 20.0); return
	var best := beyond(spots(_roots(w)), {"c": c, "i": spot.get("i", -1), "r": frame(), "list": spot.get("list")}, d)
	if best.is_empty(): return
	spot = best
	_show(best)
	Sfx.play("click", 0.16)

## What a push that way gets to from here: the closest thing, and rather straight ahead than off to a side.
## Up and down in a list stay in the list for as long as it goes on that way.
static func beyond(l: Array, here: Dictionary, d: Vector2) -> Dictionary:
	if here.list != null and d.y != 0.0:
		var on := _beyond(l.filter(func(s: Dictionary) -> bool: return s.list == here.list), here, d)
		if not on.is_empty(): return on
	return _beyond(l, here, d)

static func _beyond(l: Array, here: Dictionary, d: Vector2) -> Dictionary:
	var from: Rect2 = here.r
	var best := {}
	var least := INF
	for s: Dictionary in l:
		if s.c == here.c and s.i == here.i: continue
		if not s.seen and (d.y == 0.0 or s.list != here.list): continue
		var r: Rect2 = s.r
		var v := r.get_center() - from.get_center()
		var along := v.dot(d)
		if along < 3.0: continue
		var gap: float = maxf(0.0, (r.position.x - from.end.x if d.x > 0 else from.position.x - r.end.x) if d.x != 0.0 else (r.position.y - from.end.y if d.y > 0 else from.position.y - r.end.y))
		var aside: float = maxf(0.0, maxf(r.position.y - from.end.y, from.position.y - r.end.y) if d.x != 0.0 else maxf(r.position.x - from.end.x, from.position.x - r.end.x))
		if aside > along * 2.6 + 30.0: continue
		var cost := gap + aside * 3.0 + absf(v.dot(d.orthogonal())) * 0.35 + along * 0.15
		if cost < least: least = cost; best = s
	return best

## Scrolls a list until the thing can be seen.
func _show(s: Dictionary) -> void:
	var l: ScrollContainer = s.list
	if l == null or not is_instance_valid(l): return
	var r := frame()
	var v := l.get_global_rect()
	if r.position.y < v.position.y + 4.0: l.scroll_vertical -= ceili(v.position.y + 4.0 - r.position.y)
	elif r.end.y > v.end.y - 4.0: l.scroll_vertical += ceili(r.end.y - v.end.y + 4.0)

func _stick_moves(delta: float, w: String) -> void:
	var c: Variant = spot.get("c")
	var v := stick()
	if c is MapView and is_instance_valid(c):
		if v != Vector2.ZERO: c.middle += v * delta * 460.0 / c.zoom; c._keep(); c.queue_redraw()
		if belting: c.zoom_by(1.0 - delta * 1.6, c.size / 2.0)
	elif _due(_axis(v), delta): _go(_axis(v), w)
	var r := stick(true)
	if absf(r.y) > 0.1:
		var l := _list(w)
		if l != null: l.scroll_vertical += roundi(r.y * delta * 900.0); _after_scroll(l, w)

func _list(w: String) -> ScrollContainer:
	var mine: Variant = spot.get("list")
	if mine != null and is_instance_valid(mine): return mine
	for r: Variant in _roots(w): if r != null: for l: ScrollContainer in r.find_children("*", "ScrollContainer", true, false): if l.is_visible_in_tree(): return l
	return null

## The frame stays on something that can be seen.
func _after_scroll(l: ScrollContainer, w: String) -> void:
	if l != spot.get("list") or l.get_global_rect().has_point(frame().get_center()): return
	var near := spots(_roots(w)).filter(func(s: Dictionary) -> bool: return s.list == l and s.seen)
	if not near.is_empty(): spot = _closest(near, frame().get_center().clamp(l.get_global_rect().position, l.get_global_rect().end))

func _in_window(b: JoyButton, w: String) -> void:
	if _cross(b) != Vector2.ZERO:
		_go(_cross(b), w)
		# Holding the cross goes on, as holding the stick does.
		return
	var c: Variant = spot.get("c")
	match b:
		JOY_BUTTON_A:
			if w == "menu": hud.menu.choose(int(spot.get("i", -1)))
			elif c is LineEdit: keys.open(c)
			elif c != null and is_instance_valid(c): _down = true; _point(frame().get_center()); _button(MOUSE_BUTTON_LEFT, true)
		JOY_BUTTON_X:
			if w == "keys": keys.rub()
			elif w in ["window", "pages"]: _point(frame().get_center()); _button(MOUSE_BUTTON_RIGHT, true); _button(MOUSE_BUTTON_RIGHT, false)
		JOY_BUTTON_Y:
			if w == "keys": keys.type(" ")
			elif w == "pages": inside = false
			elif w == "window":
				for s: Dictionary in spots([hud.windows.win]): if s.c is LineEdit: spot = s; keys.open(s.c); return
		JOY_BUTTON_B: _back(w)
		JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER: _flip(1 if b == JOY_BUTTON_RIGHT_SHOULDER else -1, w)

func _back(w: String) -> void:
	match w:
		"keys": keys.shut()
		"menu": hud.menu.visible = false
		"pages": inside = false
		"window", "talk": hud.close_windows()
		"title": for s: Dictionary in spots([hud.title]): if s.c is Button and s.c.text.begins_with("Back"): s.c.pressed.emit(); return
		"game": for s: Dictionary in spots([extra()]): if s.c is Button and (s.c.text == "X" or s.c.text.begins_with("Leave")): s.c.pressed.emit(); return

## In the pages, the next page. In a window that works together with the satchel, over to the other of the two.
func _flip(way: int, w: String) -> void:
	if w == "keys": keys.shift(); return
	if w == "pages":
		var ids: Array = Hud.TABS.map(func(t: Array) -> String: return t[0])
		hud.show_tab(ids[posmod(ids.find(hud.tab) + way, ids.size())])
		Sfx.play("click", 0.3)
	elif w == "window" and hud.side.visible:
		var over: bool = spot.has("c") and hud.side.is_ancestor_of(spot.c)
		var l := spots([hud.windows.win if over else hud.side])
		if not l.is_empty(): spot = _first(l, w)

# ---------------------------------------------------------------- the pretend mouse
func _point(p: Vector2) -> void:
	if p.distance_to(_pointed) < 0.6: return
	var e := InputEventMouseMotion.new()
	e.device = MINE
	e.position = hud.root.get_viewport().get_screen_transform() * p
	e.global_position = e.position
	e.relative = Vector2.ONE
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if _down else 0
	_pointed = p
	Input.parse_input_event(e)

func _button(b: MouseButton, is_down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.device = MINE
	e.position = hud.root.get_viewport().get_screen_transform() * _pointed
	e.global_position = e.position
	e.button_index = b
	e.pressed = is_down
	e.button_mask = (MOUSE_BUTTON_MASK_LEFT if b == MOUSE_BUTTON_LEFT else MOUSE_BUTTON_MASK_RIGHT) if is_down else 0
	Input.parse_input_event(e)

## A bump in the hands when something heavy lands.
static func bump(how: float) -> void: if on: Input.start_joy_vibration(dev, minf(0.5, how * 0.4), minf(0.8, how * 0.7), 0.16)
