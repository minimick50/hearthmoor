class_name Chathead
extends SubViewportContainer
## The talking head in the chat box. It is the same dressed model as in the world, seen close up, with a moving jaw.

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

## For a picture that stays as it is: it's drawn for a moment, until everything in it is in its place, and then left alone. One drawing can come too soon and be empty.
static func settle(v: SubViewport) -> void:
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var t := Timer.new()
	t.one_shot = true
	t.wait_time = 0.35
	t.autostart = true
	t.timeout.connect(v.set_update_mode.bind(SubViewport.UPDATE_DISABLED))
	v.add_child(t)

## Any creature, seen whole, for the monster book.
static func whole(parent: Control, at: Vector2, size_: Vector2, def: Dictionary) -> SubViewportContainer:
	var c := SubViewportContainer.new()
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
	var m := CharModel.new()
	v.add_child(m)
	m.setup(def.model)
	for k: String in def.get("tint", {}): m.tint(k, Color(def.tint[k]))
	if def.has("look"):
		var look: Dictionary = DB.LOOKS[def.look].duplicate()
		if look.has("variants"): look.merge(look.variants[0], true); look.erase("variants")
		m.apply_look(look)
	m.rotation.y = deg_to_rad(-32.0)
	# Step back until all of it fits.
	var box := AABB(Vector3(-0.3, 0, -0.3), Vector3(0.6, 0.6, 0.6))
	for i: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
		if not i.visible or i.mesh == null: continue
		var t := Transform3D()
		var q: Node = i
		while q != v and q is Node3D: t = (q as Node3D).transform * t; q = q.get_parent()
		box = box.merge(t * i.get_aabb())
	var far := maxf(box.size.y, maxf(box.size.x, box.size.z) * size_.y / size_.x)
	var cam := Camera3D.new()
	v.add_child(cam)
	cam.fov = 30
	cam.look_at_from_position(box.get_center() + Vector3(0, far * 0.35, far * 2.05), box.get_center())
	var l := DirectionalLight3D.new()
	l.rotation_degrees = Vector3(-36, 30, 0)
	l.light_color = Color("#fff2dc")
	v.add_child(l)
	var e := WorldEnvironment.new()
	e.environment = Environment.new()
	e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.environment.ambient_light_color = Color("#b8c0cc")
	e.environment.ambient_light_energy = 0.7
	v.add_child(e)
	return c
