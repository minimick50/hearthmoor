extends "res://tests/run_tests.gd"
func run() -> void:
	var out := OS.get_environment("OUT"); var root := SubViewport.new(); root.size = Vector2i(640, 500); root.own_world_3d = true; root.render_target_update_mode = SubViewport.UPDATE_ALWAYS; main.get_tree().root.add_child(root)
	var cam := Camera3D.new(); root.add_child(cam); var env := WorldEnvironment.new(); env.environment = Environment.new(); env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color("#8a93a0"); env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.environment.ambient_light_color = Color("#c6d6ea"); env.environment.ambient_light_energy = 0.74; root.add_child(env)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-52, -38, 0); sun.light_energy = 0.8; root.add_child(sun)
	var n := 0
	var seen := {}; var part := int(OS.get_environment("PART")); var who: Array = []
	for id: String in DB.NPCS: if DB.NPCS[id].get("model", "human") != "human" and not seen.has(DB.NPCS[id].model): seen[DB.NPCS[id].model] = 1; who.append(id)
	for k in who.size():
		if k % 4 != part: continue
		var id: String = who[k]; n = k
		var d: Dictionary = DB.NPCS[id]; var m := CharModel.new(); root.add_child(m); m.setup(String(d.model))
		for i in 5: await get_tree().process_frame
		var box := AABB(); var first := true
		for c in m.find_children("*", "MeshInstance3D", true, false):
			var b: AABB = c.global_transform * c.get_aabb(); box = b if first else box.merge(b); first = false
		var r := box.size.length(); cam.position = box.get_center() + Vector3(0.75, 0.6, 1.0).normalized() * r * 1.15; cam.look_at(box.get_center()); cam.fov = 45
		for i in 4: await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/c_%03d_%s.png" % [out, n, id]); n += 1; print("BIG ", id, " ", box.size); m.queue_free(); await get_tree().process_frame
	get_tree().quit()
