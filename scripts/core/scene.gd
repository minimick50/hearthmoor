class_name Scene
extends RefCounted
## Short scenes for quests: the camera moves, people walk and speak, and the player only watches.
## Always call begin() first and finish() at the end. In tests there is no waiting.

static var playing := false
## A scene that may be skipped sets may_skip, and a click or a key then sets hurry: everything that is left happens at once.
static var may_skip := false
static var hurry := false
static var _words: Label

static func _quick() -> bool: return DisplayServer.get_name() == "headless" or Game.hud.auto_talk.is_valid()
static func _frame() -> void: await Game.hud.get_tree().process_frame

static func begin() -> void:
	playing = true
	Game.player.stop()
	Game.hud.scene_mode(true)

static func finish() -> void:
	hurry = false
	may_skip = false
	if is_instance_valid(_words): _words.queue_free()
	Game.hud.main.scene_view = {}
	Game.hud.scene_mode(false)
	playing = false

static func wait(secs: float) -> void:
	if _quick(): await _frame(); return
	await _ride(secs, func(_k: float) -> void: pass)

## Calls fn with 0 to 1 over so many seconds, or with 1 straight away if somebody is in a hurry.
static func _ride(secs: float, fn: Callable) -> void:
	var t := 0.0
	while t < secs and not hurry:
		fn.call(t / secs)
		await _frame()
		t += Game.hud.get_process_delta_time()
	fn.call(1.0)

## A line of the story along the bottom of the screen.
static func caption(text: String, secs := 3.4) -> void:
	if _quick(): await _frame(); return
	if not is_instance_valid(_words):
		_words = Ui.label(Game.hud.root, "", Vector2.ZERO, Ui.CREAM, 30, 700, HORIZONTAL_ALIGNMENT_CENTER)
		_words.add_theme_font_override("font", Ui.font_big)
		_words.add_theme_constant_override("outline_size", 9)
		_words.add_theme_color_override("font_outline_color", Color("#1c1328"))
	var v := Game.hud.get_viewport().get_visible_rect().size
	_words.text = text
	_words.position = Vector2((v.x - 700.0) / 2.0, v.y * 0.76)
	await _ride(secs, func(k: float) -> void: if is_instance_valid(_words): _words.modulate.a = clampf(minf(k * 6.0, (1.0 - k) * 6.0), 0.0, 1.0))

static func fade_out(secs := 0.5) -> void:
	if _quick(): await _frame(); return
	var was: float = Game.hud.fader.color.a
	await _ride(secs, func(k: float) -> void: Game.hud.fader.color.a = lerpf(was, 1.0, k))

static func fade_in(secs := 0.7) -> void:
	if _quick(): Game.hud.fader.color.a = 0.0; await _frame(); return
	var was: float = Game.hud.fader.color.a
	await _ride(secs, func(k: float) -> void: Game.hud.fader.color.a = lerpf(was, 0.0, k))

## Moves the camera to look at a map tile. yaw 0 looks north, pitch is how high the camera is, zoom how far away.
static func look(t: Vector2i, yaw := 0.0, pitch := 40.0, zoom := 11.0, secs := 1.5) -> void:
	var m: Node3D = Game.hud.main
	var to := {"at": Game.world.map.world_pos(t.x + 0.5, t.y + 0.5) + Vector3(0, 1, 0), "yaw": yaw, "pitch": pitch, "zoom": zoom}
	var from: Dictionary = m.scene_view if not m.scene_view.is_empty() else {"at": m.focus, "yaw": m.yaw, "pitch": m.pitch, "zoom": m.zoom}
	if _quick() or secs <= 0.0: m.scene_view = to; await _frame(); return
	await _ride(secs, func(q: float) -> void:
		var k := 0.5 - 0.5 * cos(q * PI)
		m.scene_view = {"at": from.at.lerp(to.at, k), "yaw": lerpf(from.yaw, to.yaw, k), "pitch": lerpf(from.pitch, to.pitch, k), "zoom": lerpf(from.zoom, to.zoom, k)})

## Somebody who is only here for the scene, or until gone() is called.
static func actor(id: String, t: Vector2i) -> Npc:
	var n := Game.world._add_npc(id, t, 0)
	n.temp = true
	n.scripted = true
	Game.world._wake()
	return n

static func gone(n: Npc) -> void: if is_instance_valid(n): Game.world.remove_npc(n)

## Walks somebody to a tile and waits until they are there.
static func walk(n: Mover, to: Vector2i, run := false) -> void:
	if _quick(): n.place(to); await _frame(); return
	var way := Game.world.find_path(n.tile, to)
	while not way.is_empty():
		var step: Array[Vector2i] = [way.pop_front()]
		if run and not way.is_empty(): step.append(way.pop_front())
		if hurry: n.place(to); return
		n.travel(step)
		await wait(DB.TICK)

## Words over somebody's head.
static func say(n: Mover, text: String, secs := 2.6) -> void:
	n.say(text, secs)
	await wait(secs)

static func face(n: Mover, to: Entity) -> void: n.face_target = to
