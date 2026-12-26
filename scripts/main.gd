extends Node3D
## Starts the game, runs the camera, and turns clicks into actions.

var world: World
var hud: Hud
var cam: Camera3D
var yaw := 0.0
var pitch := 34.0
var zoom := 11.5
var focus := Vector3(63.5, 1, 65.5)
var acc := 0.0
var playing := false
var dragging := false
var hover: Array = []
var title_spin := true
## Where the camera looks during a scene: {at, yaw, pitch, zoom}. Empty the rest of the time.
var scene_view: Dictionary = {}
const TESTS := {"--test": "res://tests/run_tests.gd", "--shots": "res://tests/screenshots.gd", "--clicks": "res://tests/click_tests.gd", "--probe": "res://tests/probe.gd", "--look": "res://tests/look.gd", "--portraits": "res://tests/portraits.gd"}

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	world = World.new()
	add_child(world)
	hud = Hud.new()
	add_child(hud)
	Game.hud = hud
	add_child(Together.new())
	world.build()
	hud.setup(self)
	Together.one.changed.connect(FriendsView.refresh)
	add_child(Fingers.new(self))
	add_child(Pad.new(self))
	cam = Camera3D.new()
	cam.fov = 46
	cam.near = 0.2
	cam.far = 90
	add_child(cam)
	_ink()
	_update_camera(1.0)
	get_tree().auto_accept_quit = false
	if Settings.read("fullscreen") and DisplayServer.get_name() != "headless": DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	for flag: String in TESTS:
		if flag in args and ResourceLoader.exists(TESTS[flag]) and not get_tree().root.has_node("Tests"):
			var t: Node = load(TESTS[flag]).new()
			t.name = "Tests"
			t.main = self
			get_tree().root.add_child.call_deferred(t)
			if flag != "--clicks": return
	Settings.fit()
	get_window().size_changed.connect(_fit)
	hud.show_title()

func _fit() -> void: Settings.fit()

## One sheet in front of the lens draws the ink lines, dyes the picture and smooths its edges.
var ink: MeshInstance3D
func _ink() -> void:
	if DisplayServer.get_name() == "headless": return
	ink = MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(2, 2)
	ink.mesh = q
	var m := ShaderMaterial.new()
	m.shader = load("res://scripts/world/ink.gdshader")
	m.render_priority = 100
	ink.material_override = m
	ink.extra_cull_margin = 16384.0
	ink.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ink.position.z = -1.0
	cam.add_child(ink)
	ink.visible = Settings.read("ink", true)

## The game never makes itself plainer without asking. Eight seconds in all under 28 pictures a second, and it asks once, when nothing is going on.
var _slow := 0.0
func _watch_speed(delta: float) -> void:
	if OS.has_feature("editor") or Settings.read("quick_asked", false): return
	_slow = _slow + minf(delta, 0.5) if delta > 1.0 / 28.0 and delta < 2.0 else maxf(0.0, _slow - delta)
	if _slow > 8.0 and not world.player.fighting and world.player.path.is_empty() and hud.talk_state == "" and not hud.windows.any_open() and not Scene.playing and not hud.typing(): ask_speed()

func ask_speed() -> void:
	Settings.write("quick_asked", true)
	hud.choose("This is running slowly here. A plainer picture, without the ink lines and the grass, would be quicker.", ["Make it quicker", "Leave it as it is"], func(i: int) -> void:
		if i == 0: Settings.quick(true)
		Game.say("You can change that whenever you like, under Picture in the settings."))

func begin() -> void:
	playing = true
	title_spin = false
	yaw = 0.0
	world.player.def.name = Game.player_name
	world.player.refresh_gear()
	world.player.place(Game.saved_tile if not world.is_blocked(Game.saved_tile) else Vector2i(63, 65))
	world.region_check(true)
	world.finish_drawing()
	focus = world.player.position
	for o in world.objects:
		if o.id == "patch": o.refresh_patch()
		elif o.id == "chart_spot": o.refresh_chart()
	House.refresh()
	world.boat.rebuild()
	world.boat.moor()
	Hunter.bring_home()
	Crowd.start()
	Packs.started()
	Goals.settle_all()
	Settings.apply()
	Belt.fill()
	hud.card.dress()
	hud.belt.refresh()
	hud.strip.refresh()
	for r: Array in Game.remains: world.drop_item(r[0], int(r[1]), Vector2i(int(r[2]), int(r[3])), int(r[4]), true)
	Game.remains = []
	Fallen.show()
	Game.inv_changed.emit(); Game.equip_changed.emit(); Game.stats_changed.emit(); Game.quests_changed.emit(); Game.prayers_changed.emit(); Game.bank_changed.emit()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		if playing: Game.save_game()
		get_tree().quit()
	elif what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT] and playing and not "--test" in OS.get_cmdline_user_args(): Game.save_game()

func _process(delta: float) -> void:
	if playing:
		acc += delta
		# Slow frames are caught up a few ticks at a time.
		var n := 0
		while acc >= DB.TICK and n < 3:
			acc -= DB.TICK
			n += 1
			world.tick(true)
		if n == 0: world.rest()
		if acc > DB.TICK: acc = 0.0
	_update_camera(delta)
	if ink != null and ink.visible: (ink.material_override as ShaderMaterial).set_shader_parameter("split", world.split)
	if playing: _hover(); _watch_speed(delta)

## Something heavy has landed.
var _jolt := 0.0
func jolt(how: float) -> void: if Settings.read("flashes"): _jolt = maxf(_jolt, how); Pad.bump(how)

func _update_camera(delta: float) -> void:
	if not scene_view.is_empty():
		_aim(scene_view.at, scene_view.yaw, scene_view.pitch, scene_view.zoom)
		return
	if title_spin:
		# Going slowly round the square, from low down.
		yaw += delta * 3.0
		_aim(Vector3(63.5, 2.6, 62.0), yaw, 15.0, 15.0)
		return
	elif not hud.typing():
		var k := delta * 110.0
		if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A): yaw -= k
		if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D): yaw += k
		if Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W): pitch += k * 0.6
		if Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S): pitch -= k * 0.6
	pitch = clampf(pitch, 15.0, 80.0)
	if not Game.aboard: zoom = minf(zoom, 24.0)
	var target := world.player.position + Vector3(0, 1.0, 0)
	focus = focus.lerp(target, minf(1.0, delta * 9.0)) if focus.distance_to(target) < 12.0 else target
	_aim(focus, yaw, pitch, zoom)

func _aim(at: Vector3, turn: float, tilt: float, far: float) -> void:
	var y := deg_to_rad(turn)
	var p := deg_to_rad(tilt)
	cam.position = at + Vector3(sin(y) * cos(p), sin(p), cos(y) * cos(p)) * far
	cam.position.y = maxf(cam.position.y, world.map.height(cam.position.x, cam.position.z) + 0.4)
	cam.look_at(at)
	if _jolt > 0.0:
		_jolt = maxf(0.0, _jolt - get_process_delta_time() * 1.1)
		var t := Time.get_ticks_msec() / 1000.0
		cam.position += (cam.basis.x * sin(t * 61.0) + cam.basis.y * cos(t * 47.0)) * _jolt * _jolt * far * 0.09
	world.update_roofs(cam.position)

# ---------------------------------------------------------------- picking
func _ground_hit(from: Vector3, dir: Vector3) -> Vector3:
	# Upstairs, the ray is moved to where that floor really is on the map.
	var up := world.map.lift(world.player.tile)
	from -= up
	var t := 0.0
	while t < 90.0:
		var p := from + dir * t
		var h := world.map.height(p.x, p.z)
		if p.y <= maxf(h, -0.32): return p + up
		t += maxf(0.08, (p.y - h) * 0.4)
	return Vector3.INF

## Everything under the mouse, nearest first.
func pick(mouse: Vector2) -> Dictionary:
	var from := cam.project_ray_origin(mouse)
	var dir := cam.project_ray_normal(mouse)
	var g := _ground_hit(from, dir)
	var limit := from.distance_to(g) + 1.2 if g != Vector3.INF else 90.0
	var hits: Array = []
	var test := func(e: Entity) -> void:
		# Most things are nowhere near the mouse, and that is quick to see.
		var off := e.position - from
		var wide := e.size.x + e.size.y + e.pick_height + 1.0
		if (off - dir * off.dot(dir)).length_squared() > wide * wide: return
		if not e.active() or e.position.distance_squared_to(world.player.position) > 1100.0: return
		var h = e.pick_box().intersects_ray(from, dir)
		if h != null and from.distance_to(h) <= limit:
			var pr := {"npc": 0.0, "item": 0.3, "object": 0.8, "boat": 1.0}.get(e.kind, 1.0) as float
			hits.append([from.distance_to(h) + pr, e])
	var here := world.player.tile
	for n in world.about(): if not n.dead and world.same_floor(n.tile, here): test.call(n)
	for f in world.friends: test.call(f)
	for i in world.ground_items: if world.same_floor(i.tile, here): test.call(i)
	for o in world.objects_along(from, dir): test.call(o)
	test.call(world.boat)
	hits.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var ents: Array = []
	for h: Array in hits: if ents.size() < 8: ents.append(h[1])
	return {"ents": ents, "ground": g}

func menu_for(mouse: Vector2) -> Array: return menu_of(pick(mouse))

## Everything that can be done to these things, best first. r: {ents: who and what, nearest first, ground: where the ground is, or INF}.
func menu_of(r: Dictionary) -> Array:
	var out: Array = []
	var p := world.player
	var spell := DB.spell(hud.sel_spell) if hud.sel_spell != "" else {}
	var risky: Array = []
	# Other adventurers never get in the way of a left-click: what they offer comes after "Walk here".
	var others: Array = []
	for e: Entity in r.ents:
		if e is Friend:
			if hud.sel_item >= 0 and Company.together() and Game.inv[hud.sel_item] != null:
				var sl: int = hud.sel_item
				var it: String = Game.inv[sl].id
				if DB.items[it].has("heal") and e.hp < e.max_hp: out.append({"verb": "Feed %s ->" % DB.item_name(it), "target": e.called, "col": "#8fe0c8", "fn": func() -> void: Company.feed(e, sl)})
				if Company.can_give(it): out.append({"verb": "Give %s ->" % DB.item_name(it), "target": e.called, "col": "#8fe0c8", "fn": func() -> void: FriendsView.how_many(e, sl)})
			if hud.sel_item < 0 and spell.is_empty(): for o: String in e.options(): (out if o == "Attack" else others).append({"verb": o, "target": e.display_name(), "who": "person", "col": "#8fe0c8", "fn": func() -> void: Together.one.do(e, o)})
			continue
		if e is Adventurer:
			var lv := Crowd.combat_level(e.me) - Game.combat_level()
			var c := "#ffff00" if lv == 0 else (Color("#ffff00").lerp(Color("#ff3020"), clampf(lv / 10.0, 0, 1)) if lv > 0 else Color("#ffff00").lerp(Color("#30ff30"), clampf(-lv / 10.0, 0, 1))).to_html(false)
			if hud.sel_item < 0 and spell.is_empty(): for o: String in e.options(): others.append({"verb": o, "target": e.display_name(), "plain": (e as Npc).plain_name(), "who": "person", "col": c, "fn": func() -> void: p.interact(e, o)})
			continue
		var col := "#ffff00" if e.kind == "npc" else ("#ff9040" if e.kind == "item" else "#00ffff")
		var nm := e.display_name()
		if e is GroundItem and e.qty > 1: nm += " (%d)" % e.qty
		if hud.sel_item >= 0:
			var s: int = hud.sel_item
			if Game.inv[s] != null and not e is GroundItem: out.append({"verb": "Use %s ->" % DB.item_name(Game.inv[s].id), "target": nm, "col": col, "fn": func() -> void: p.interact(e, "Use", s)})
			continue
		if not spell.is_empty():
			if e is Npc and e.attackable() and spell.type == "combat": out.append({"verb": "Cast %s ->" % spell.name, "target": nm, "col": col, "fn": func() -> void: p.interact(e, "Cast", -1, spell.id)})
			continue
		for o: String in e.options():
			var row := {"verb": o, "target": nm, "col": col, "who": "person" if e is Npc else "thing", "fn": func() -> void: p.interact(e, o)}
			if e is Npc: row["plain"] = (e as Npc).plain_name()
			# A stronger monster is not attacked by a plain click. The option is still there with a right click.
			if o == "Attack" and int(e.def.get("level", 0)) > Game.combat_level() and not Settings.read("danger_click"): risky.append(row)
			else: out.append(row)
		if e is Npc and e.attackable() and not Beasts.page(e.id).is_empty(): others.append({"verb": "Look-up", "target": nm, "plain": (e as Npc).plain_name(), "who": "person", "col": col, "fn": func() -> void: hud.windows.open_beasts(e.id)})
	if r.ground != Vector3.INF:
		var g: Vector3 = r.ground
		if hud.sel_item < 0 and spell.is_empty(): 
			var walk := {"verb": "Sail here" if Game.aboard else "Walk here", "target": "", "col": "#ffffff", "fn": func() -> void: p.walk_to(tile_at(g)), "walk": g}
			out.append(walk)
			if Company.together(): others.append({"verb": "Point here", "target": "", "col": "#8fe0c8", "fn": func() -> void: Company.point(g)})
	out.append_array(others)
	out.append_array(risky)
	for e: Entity in r.ents:
		var ex := e.examine()
		if ex != "": out.append({"verb": "Examine", "target": e.display_name(), "col": "#8fe0c8" if e is Friend else ("#ffff00" if e.kind == "npc" else ("#ff9040" if e.kind == "item" else "#00ffff")), "fn": func() -> void: Game.say(ex); Packs.looked(e.kind, e.id) if not e is Friend else null})
	return out

## Turns the camera north the short way round.
func face_north() -> void:
	yaw = wrapf(yaw, -180.0, 180.0)
	create_tween().tween_property(self, "yaw", 0.0, 0.35).set_trans(Tween.TRANS_SINE)

## The map tile under a point in the 3D world, on the floor the player is on.
func tile_at(p: Vector3) -> Vector2i:
	var up := world.map.lift(world.player.tile)
	return Vector2i(floori(p.x - up.x), floori(p.z - up.z))

var _hover_at := Vector2.INF
var _hover_in := 0
func _hover() -> void:
	# Somebody with a controller points with something else.
	if Pad.on:
		if not hover.is_empty(): hover = []; hud.set_action_text([])
		_hover_at = Vector2.INF
		return
	var m := get_viewport().get_mouse_position()
	# What is under a mouse that has not moved is only looked at again now and then.
	_hover_in -= 1
	if m == _hover_at and _hover_in > 0: return
	_hover_at = m
	_hover_in = 5
	if hud.mouse_over_ui(m) or hud.menu_open() or Scene.playing:
		hover = []
		if not hud.menu_open(): hud.set_action_text([])
		return
	hover = menu_for(m)
	hud.set_action_text(hover)

func _unhandled_input(ev: InputEvent) -> void:
	if Scene.playing and Scene.may_skip and ev.is_pressed() and not ev.is_echo(): Scene.hurry = true
	if not playing or Scene.playing: return
	if ev is InputEventMouseButton:
		if ev.button_index == MOUSE_BUTTON_MIDDLE: dragging = ev.pressed
		elif ev.button_index == MOUSE_BUTTON_WHEEL_UP and ev.pressed: zoom = maxf(5.0, zoom - 1.0)
		elif ev.button_index == MOUSE_BUTTON_WHEEL_DOWN and ev.pressed: zoom = minf(30.0 if Game.aboard else 24.0, zoom + 1.0)
		# On a phone the keyboard comes up in the middle of a tap on a box for typing, and the same tap then arrives here as well.
		elif ev.pressed and hud.mouse_over_ui(ev.position): return
		elif ev.pressed and Placing.on() and Placing.one.click(ev, tile_under(ev.position)): return
		elif ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			hud.line.leave()
			var list := menu_for(ev.position)
			if not list.is_empty():
				hud.close_windows()
				list[0].fn.call()
				if list[0].has("walk"): hud.overlay.click_marker(list[0].walk, Color.YELLOW)
				elif list[0].verb != "Examine": hud.overlay.click_marker(_ground_or(ev.position), Color.RED)
			hud.clear_selection()
		elif ev.pressed and ev.button_index == MOUSE_BUTTON_RIGHT:
			hud.open_menu(ev.position, menu_for(ev.position))
	elif ev is InputEventMouseMotion and dragging:
		yaw -= ev.relative.x * 0.4
		pitch += ev.relative.y * 0.3
	elif ev is InputEventMagnifyGesture: zoom = clampf(zoom / ev.factor, 5.0, 24.0)

## The tile that is under a place on the screen, or (-1, -1).
func tile_under(m: Vector2) -> Vector2i:
	var g := _ground_hit(cam.project_ray_origin(m), cam.project_ray_normal(m))
	return Vector2i(-1, -1) if g == Vector3.INF else Vector2i(floori(g.x), floori(g.z))

func _ground_or(m: Vector2) -> Vector3:
	var g := _ground_hit(cam.project_ray_origin(m), cam.project_ray_normal(m))
	return g if g != Vector3.INF else world.player.position
