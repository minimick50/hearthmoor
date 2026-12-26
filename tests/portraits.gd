extends Node
## The pictures of pets in the bag are taken of the pets themselves. Needs a screen (or xvfb).
## Run: godot --path . -- --portraits <folder> [pet,...]   and then tools/portraits.py <folder>, which draws the ink round them and puts them with the other pictures.
const SIZE := 576

var main: Node3D

func _ready() -> void: run.call_deferred()

func run() -> void:
	var a := OS.get_cmdline_user_args()
	var i := a.find("--portraits")
	var out := a[i + 1]
	DirAccess.make_dir_recursive_absolute(out)
	Game.new_game()
	main.begin()
	main.title_spin = false
	main.world.visible = false
	Game.hud.root.visible = false
	var pets: Array = Array(a[i + 2].split(",")) if a.size() > i + 2 else DB.items.keys().filter(func(k: String) -> bool: return k.begins_with("pet_"))
	var room := SubViewport.new()
	room.size = Vector2i(SIZE, SIZE)
	room.own_world_3d = true
	room.transparent_bg = true
	room.msaa_3d = Viewport.MSAA_4X
	room.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(room)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, 28, 0)
	sun.light_energy = 1.1
	room.add_child(sun)
	var air := WorldEnvironment.new()
	air.environment = Environment.new()
	air.environment.background_mode = Environment.BG_COLOR
	air.environment.background_color = Color(0, 0, 0, 0)
	air.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.environment.ambient_light_color = Color.WHITE
	air.environment.ambient_light_energy = 0.62
	room.add_child(air)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	room.add_child(cam)
	for id: String in pets:
		var n: Npc = main.world._add_npc(id, Game.player.tile + Vector2i(1, 1), 0)
		main.world._wake()
		for k in 60:
			if n.model != null and n.model.sk != null: break
			await get_tree().process_frame
		if n.model == null: print("NOBODY CAME ", id); continue
		n.model.reparent(room, false)
		n.model.position = Vector3.ZERO
		n.model.rotation_degrees = Vector3(0, 30 if n.def.get("model", "") in ["human", "butterfly"] else 52, 0)
		cam.position = Vector3(0, 4.6, 10)
		cam.look_at(Vector3(0, 0.4, 0))
		cam.size = 6.0
		for k in 8: await get_tree().process_frame
		# First from far enough off to see all of it, then close.
		for pass_ in 2:
			await RenderingServer.frame_post_draw
			var im := room.get_texture().get_image()
			var r := im.get_used_rect()
			if pass_ == 1: im.save_png("%s/%s.png" % [out, id]); print("PET ", id, " ", r.size); break
			var per := cam.size / SIZE
			var c := Vector2(r.get_center()) - Vector2.ONE * SIZE / 2.0
			cam.position += cam.basis.x * c.x * per - cam.basis.y * c.y * per
			cam.size = maxf(r.size.x, r.size.y) * per * 1.06
			for k in 3: await get_tree().process_frame
		n.model.queue_free()
		main.world.remove_npc(n)
		await get_tree().process_frame
	print("PORTRAITS DONE")
	get_tree().quit()
