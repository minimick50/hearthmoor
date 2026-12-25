class_name Ghost
extends Node3D
## You, the best time you ever went round. It runs where you ran, jumps when you jumped, and doesn't stop to be spoken to.

var model: CharModel
var way: Array = []
var did: Dictionary = {}
var t := 0.0
var _played := -1

func begin(b: Dictionary) -> void:
	way = b.way
	did = b.get("did", {})
	model = CharModel.new()
	add_child(model)
	model.setup("human")
	model.wear(Game.equip, Game.look)
	model.hold("", "")
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.80, 0.97, 1.0, 0.62)
	m.render_priority = Models.OVER_INK
	m.cull_mode = BaseMaterial3D.CULL_BACK
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_ALWAYS
	model.body.material_override = m
	# A darker one behind it, a little bigger, so that it has an edge like everybody else.
	var edge := m.duplicate() as StandardMaterial3D
	edge.albedo_color = Color(0.16, 0.34, 0.52, 0.75)
	edge.grow = true
	edge.grow_amount = 0.022
	edge.cull_mode = BaseMaterial3D.CULL_FRONT
	edge.render_priority = Models.OVER_INK - 1
	m.next_pass = edge
	model.body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_put(0.0)

func _spot(i: int) -> Vector3:
	var k := clampi(i, 0, way.size() / 3 - 1) * 3
	return Vector3(float(way[k]), float(way[k + 1]), float(way[k + 2])) / 100.0

func _put(at: float) -> void:
	var i := int(at)
	var a := _spot(i)
	var b := _spot(i + 1)
	position = a.lerp(b, at - i)
	var d := b - a
	if Vector2(d.x, d.z).length() > 0.05: model.rotation.y = lerp_angle(model.rotation.y, atan2(d.x, d.z), 0.25)
	model.moving = Vector2(d.x, d.z).length() > 0.05
	model.run = Vector2(d.x, d.z).length() > 1.2

func _process(delta: float) -> void:
	if way.size() < 6: queue_free(); return
	t += delta / DB.TICK
	var i := int(t)
	if i != _played:
		_played = i
		if did.has(str(i)): model.play(did[str(i)], 1.2)
	_put(minf(t, way.size() / 3 - 1.0))
	if t > way.size() / 3 + 3.0: leave()

func leave() -> void:
	set_process(false)
	Game.world.burst(position + Vector3(0, 1.0, 0), Color("#cfeaff"), 10)
	queue_free()
