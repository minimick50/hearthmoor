class_name Chathead
extends SubViewportContainer
## The talking head in the chat box. It is the same dressed model as in the world, seen close up, with a moving jaw.

## feeling: how the head is held while it talks. Angles are added to the talking movement.
const FEELINGS := {"": Vector3.ZERO, "sad": Vector3(16, -8, 4), "angry": Vector3(8, 0, 0), "happy": Vector3(-8, 0, -4), "shocked": Vector3(-14, 0, 0), "quizzical": Vector3(2, 10, 12)}
var model := CharModel.new()

static func make(parent: Control, at: Vector2, size_: Vector2, right: bool, dress: Callable, feeling := "") -> Chathead:
	var c := Chathead.new()
	c.position = at
	c.size = size_
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(c)
	var v := SubViewport.new()
	v.size = Vector2i(size_)
	v.own_world_3d = true
	v.transparent_bg = true
	v.msaa_3d = Viewport.MSAA_4X
	c.add_child(v)
	v.add_child(c.model)
	c.model.setup("human")
	dress.call(c.model)
	c.model.hold("", "")
	c.model.talking = true
	c.model.fidget_in = 999.0
	c.model.rotation.y = deg_to_rad(-28.0 if right else 28.0)
	var cam := Camera3D.new()
	v.add_child(cam)
	cam.fov = 26
	cam.position = Vector3(0, 1.70, 1.62)
	cam.look_at_from_position(cam.position, Vector3(0, 1.655, 0))
	var l := DirectionalLight3D.new()
	l.rotation_degrees = Vector3(-32, 30, 0)
	l.light_energy = 1.0
	l.light_color = Color("#fff2dc")
	v.add_child(l)
	var e := WorldEnvironment.new()
	e.environment = Environment.new()
	e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.environment.ambient_light_color = Color("#b8c0cc")
	e.environment.ambient_light_energy = 0.7
	v.add_child(e)
	return c
