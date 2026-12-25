extends "res://tests/run_tests.gd"
func run() -> void:
	var out := OS.get_environment("OUT"); var root := SubViewport.new(); root.size = Vector2i(640, 500); root.own_world_3d = true; root.render_target_update_mode = SubViewport.UPDATE_ALWAYS; main.get_tree().root.add_child(root)
	var cam := Camera3D.new(); root.add_child(cam); var env := WorldEnvironment.new(); env.environment = Environment.new(); env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color("#8a93a0"); env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.environment.ambient_light_color = Color("#c6d6ea"); env.environment.ambient_light_energy = 0.74; root.add_child(env)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-52, -38, 0); sun.light_energy = 0.8; root.add_child(sun)
	var n := 0
	var seen := {}; var part := int(OS.get_environment("PART")); var who: Array = []
	for id: String in OS.get_environment("WHO").split(","): who.append(id)
	for k in who.size():
		
		var id: String = who[k]; n = k
		var m := Node3D.new(); root.add_child(m); var mi := MeshInstance3D.new(); mi.mesh = Models.prop(id); m.add_child(mi)
		for i in 5: await get_tree().process_frame
		var box := AABB(); var first := true
		for c in m.find_children("*", "MeshInstance3D", true, false):
			var b: AABB = c.global_transform * c.get_aabb(); box = b if first else box.merge(b); first = false
		var r := box.size.length()
		for v: Array in [[0.5, 0.25, 1.0], [-1.0, 0.25, 0.4]]:
			cam.fov = 45; cam.position = box.get_center() + Vector3(v[0], v[1], v[2]).normalized() * r * 1.2; cam.look_at(box.get_center())
			for i in 4: await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s/m_%02d.png" % [out, n]); n += 1
		m.queue_free(); await get_tree().process_frame
	get_tree().quit()
