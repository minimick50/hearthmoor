class_name NameCard
extends Panel
## Top left: who you are, and how you are.

const FACE := 66.0
var orbs: Dictionary = {}
var _name: Label
var _face: Chathead

func setup(hud: Hud) -> void:
	size = Vector2(250, 92)
	position = Vector2(12, 10)
	add_theme_stylebox_override("panel", Ui.stone("stone"))
	_name = Ui.label(self, "", Vector2(90, 9), Ui.CREAM, 19)
	_name.clip_text = true
	_name.size = Vector2(148, 24)
	for d: Array in [["hp", "", "#d4563a", "Health"], ["prayer", "candle", "#dba23c", "Vows. Click to see them"], ["run", "leather_boots", "#86a86a", "Breath. Click, or press R, to run or walk"]]:
		var o := Orb.new()
		o.position = Vector2(90, 31 + orbs.size() * 17)
		o.tex = DB.icon(d[1]) if d[1] != "" else load("res://assets/ui/heart.png")
		o.col = Color(d[2])
		o.tooltip_text = d[3]
		add_child(o)
		orbs[d[0]] = o
	orbs.run.click = hud.toggle_run
	orbs.prayer.click = func() -> void: hud.show_tab("prayer")
	Game.equip_changed.connect(dress)

func title(t: String) -> void: if _name.text != t: _name.text = t

## A new picture is only taken when the clothes change. It costs nothing the rest of the time.
func dress() -> void:
	if DisplayServer.get_name() == "headless": return
	if _face != null: _face.queue_free()
	_face = Chathead.make(self, Vector2(15, 11), Vector2(FACE, FACE), false, func(m: CharModel) -> void: m.wear(Game.equip, Game.look))
	_face.model.talking = false
	_face.show_behind_parent = false
	var v: SubViewport = _face.get_child(0)
	v.render_target_update_mode = SubViewport.UPDATE_ONCE
	_face.material = _round()
	move_child(_face, 0)
	queue_redraw()

static var _mat: ShaderMaterial
static func _round() -> ShaderMaterial:
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = Shader.new()
		_mat.shader.code = "shader_type canvas_item;\nvoid fragment() { float d = distance(UV, vec2(0.5)); COLOR = texture(TEXTURE, UV); COLOR.a *= smoothstep(0.5, 0.485, d); }"
	return _mat

func _draw() -> void:
	var c := Vector2(15, 11) + Vector2(FACE, FACE) / 2.0
	draw_circle(c, FACE / 2.0 + 3.5, Ui.ORANGE, true, -1, true)
	draw_circle(c, FACE / 2.0 + 0.5, Color("#5a4676"), true, -1, true)
