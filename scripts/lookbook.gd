extends "res://tests/run_tests.gd"
## WHAT=people|props|places PART=0 PARTS=4 OUT=folder : every person, creature, thing and place, always in the same order, light and pose.
const COLS := 8
const ROWS := 4
func run() -> void:
	w = main.world; p = w.player
	if Game.hud.title: Game.hud.title.queue_free(); Game.hud.title = null
	Game.hud.show_game_ui(true); main.begin(); main.title_spin = false
	Crowd.clear(); Hours.held = 0.45; Weather.held = "fair"; Game.hud.root.visible = false
	var out := OS.get_environment("OUT"); var part := int(OS.get_environment("PART")); var parts := int(OS.get_environment("PARTS")); var what := OS.get_environment("WHAT")
	DirAccess.make_dir_recursive_absolute(out)
	if what == "places": await _places(out, part, parts); get_tree().quit(); return
	p.visible = false
	var ids: Array = []
	if what == "people":
		var seen := {}
		for id: String in DB.NPCS:
			var d: Dictionary = DB.NPCS[id]; var k := str([d.get("model"), d.get("look"), d.get("tint"), d.get("scale"), d.get("disguise")])
			if not seen.has(k): seen[k] = true; ids.append(id)
	else:
		for f in DirAccess.get_files_at("res://assets/models"): if f.ends_with(".glb"): ids.append(f.get_basename())
		ids.sort()
	var o := p.position + Vector3(0, 60, 0); var cam := Camera3D.new(); w.add_child(cam); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = ROWS * 1.12; cam.far = 60
	cam.position = o + Vector3(0, -(ROWS - 1) * 0.56 + 0.45, 12); cam.current = true
	var sky: Environment = w.get_world_3d().environment.duplicate(); sky.background_mode = Environment.BG_COLOR; sky.background_color = Color("#cdb893"); cam.environment = sky
	var n := COLS * ROWS; var sheets := ceili(ids.size() / float(n)); var names := FileAccess.open("%s/%s_%d.txt" % [out, what, part], FileAccess.WRITE)
	for s in sheets:
		if s % parts != part: continue
		var made: Array = []; var here: Array = ids.slice(s * n, (s + 1) * n)
		for i in here.size():
			seed(7); var c: Node3D
			if what == "people":
				var q := Npc.new(); q.id = here[i]; q.def = DB.NPCS[here[i]]; q.spawn = Vector2i(40, 40); q._dress(); c = q.model; q.remove_child(c); q.free()
			else: c = MeshInstance3D.new(); c.mesh = Models.prop(here[i])
			w.add_child(c); made.append(c); c.rotation = Vector3(0, 0.5, 0); c.position = o
			if what == "people": c.set_process(false); c._process(0.3)
			var box := AABB(); var first := true
			for v: Node in ([c] + c.find_children("*", "MeshInstance3D", true, false)):
				if v is MeshInstance3D and v.mesh and v.is_visible_in_tree():
					var b: AABB = o_inv(c) * (v.global_transform * v.get_aabb()); box = b if first else box.merge(b); first = false
			var k := minf(0.92 / maxf(box.size.y, 0.05), 1.0 / maxf(maxf(box.size.x, box.size.z), 0.05))
			c.scale *= k; c.position = o + Vector3((i % COLS - (COLS - 1) / 2.0) * 1.12 * 16.0 / 9.0 * ROWS / COLS, -(i / COLS) * 1.12, 0) - Vector3(box.get_center().x, box.position.y, box.get_center().z) * k
		names.store_line("%03d %s" % [s, ",".join(here)])
		for k in 4: await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s/%s_%03d.jpg" % [out, what, s], 0.9)
		for c: Node in made: c.queue_free()
		await get_tree().process_frame
	get_tree().quit()
func o_inv(c: Node3D) -> Transform3D: return Transform3D(Basis(), c.position).affine_inverse()
func _places(out: String, part: int, parts: int) -> void:
	var l: Array = w.map.zones; var i := -1
	for z: Dictionary in l:
		i += 1
		if i % parts != part: continue
		var c: Vector2i = z.rect.get_center(); var ok := not w.is_blocked(c)
		for r in range(1, 14): for y in range(-r, r + 1): for x in range(-r, r + 1): if not ok and maxi(absi(x), absi(y)) == r and not w.is_blocked(z.rect.get_center() + Vector2i(x, y)): c = z.rect.get_center() + Vector2i(x, y); ok = true
		# Nobody may be knocked out before the picture, and everything has to have been drawn.
		for n in w.npcs: n.target = null
		p.stop(); p.dying = false; p.stunned = 0; p.busy = 0
		for q: String in DB.SKILLS: Game.xp[q] = float(DB.xp_for(DB.TOP))
		Game.hp = 9999; p.teleport(c); main.yaw = 25; main.pitch = 32; main.zoom = 15
		await get_tree().process_frame
		w.finish_drawing(); Game.hp = 9999
		for k in 6: await get_tree().process_frame; w.finish_drawing(); Game.hp = 9999
		await get_tree().create_timer(0.4).timeout
		if p.tile != c: print("ERROR place %d is not where it should be: %s, at %s" % [i, z.name, p.tile])
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s/place_%03d.jpg" % [out, i], 0.9)
