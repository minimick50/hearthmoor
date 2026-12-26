class_name Placing
extends Control
## Carrying a piece of furniture about, and putting it down somewhere. A see-through one goes where the mouse is, green where there is room for it.
## On a phone, a tap moves it and a second tap on the same place puts it down.

static var one: Placing

var pid := ""
var at := Vector2i.ZERO
var rot := 0
var _show: Node3D
var _good: StandardMaterial3D
var _why: Label

static func on() -> bool: return is_instance_valid(one)

static func begin(p: String) -> void:
	stop()
	var q: Array = House.place_of(p)
	one = Placing.new()
	one.pid = p
	one.at = Vector2i(q[0], q[1])
	one.rot = q[2]
	Game.hud.root.add_child(one)
	Game.hud.close_windows()

static func stop() -> void:
	if on(): one.queue_free()
	one = null

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var w := Game.hud.root.size
	_why = Ui.label(self, "", Vector2(w.x / 2.0 - 260.0, w.y - 176.0), Ui.ORANGE, 19, 520, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.patch(self, "Turn it", Rect2(w.x / 2.0 - 216.0, w.y - 138.0, 136, 42), turn, "heather", 18)
	Ui.patch(self, "Put it here", Rect2(w.x / 2.0 - 68.0, w.y - 138.0, 136, 42), put, "ember", 18)
	Ui.patch(self, "Leave it be", Rect2(w.x / 2.0 + 80.0, w.y - 138.0, 136, 42), stop, "heather", 18)
	_good = StandardMaterial3D.new()
	_good.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_good.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_good.render_priority = Models.OVER_INK
	_good.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_ALWAYS
	var m := MeshInstance3D.new()
	m.mesh = Models.prop(House.model(House.SPOTS[pid][0], House.tier(pid)))
	m.material_override = _good
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_show = Node3D.new()
	_show.add_child(m)
	Game.world.effects.add_child(_show)
	_look()

func _exit_tree() -> void: if is_instance_valid(_show): _show.queue_free()

func _look() -> void:
	var sz := House.size_of(pid, rot)
	_show.position = Game.world.map.world_pos(at.x + sz.x / 2.0, at.y + sz.y / 2.0) + Vector3(0, 0.02, 0)
	_show.rotation.y = rot * PI / 2.0
	var no := House.fits(pid, at.x, at.y, rot)
	_good.albedo_color = Color(0.55, 1.0, 0.60, 0.62) if no == "" else Color(1.0, 0.45, 0.38, 0.62)
	_why.text = no if no != "" else "%s goes here." % House.named(pid)

func _process(_d: float) -> void:
	if House.room_at(Game.player.tile) == "" or Game.player.dying: stop(); return
	if not Fingers.used and not Pad.on and not Game.hud.mouse_over_ui(get_global_mouse_position()): move(Game.hud.main.tile_under(get_global_mouse_position()))

func move(t: Vector2i) -> void:
	if t.x < 0 or t == at: return
	at = t
	_look()

func turn() -> void:
	rot = (rot + 1) % 4
	Sfx.play("click", 0.5)
	_look()

func put() -> void:
	if House.put(pid, at.x, at.y, rot): stop()

## A click on the world. Returns true if it was meant for this.
func click(ev: InputEventMouseButton, t: Vector2i) -> bool:
	if ev.button_index == MOUSE_BUTTON_RIGHT: turn(); return true
	if ev.button_index != MOUSE_BUTTON_LEFT: return false
	if Fingers.used and t != at: move(t); return true
	move(t)
	put()
	return true

func _unhandled_key_input(ev: InputEvent) -> void:
	if not ev.pressed or ev.is_echo(): return
	match ev.keycode:
		KEY_ESCAPE: stop()
		KEY_R: turn()
		KEY_ENTER, KEY_SPACE: put()
		_: return
	get_viewport().set_input_as_handled()
