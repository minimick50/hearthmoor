extends Node
## Takes pictures of any place without writing code. Needs a screen (or xvfb).
## Run: godot --path . -- --look <folder> "<shots>"
## Shots are separated by ";". Coordinates are map tiles, or tiles inside a named plot when they start with "@Plot name:".
##   name:x,z,yaw,pitch,zoom,secs   the view a player has (yaw, pitch, zoom and secs may be left out). secs: let the world run that long first
##   ui/name:x,z,...                the same with the interface showing
##   air/name:x,z,w,h               a whole area from high above, for checking the layout
## Example: "square:63,65;ui/dock:70,114,160,35,15;inn:@Millford:24,33,0,45,12;air/isle:0,0,128,128"

var main: Node3D
var out := ""

func _ready() -> void: run.call_deferred()

func snap(n: String, wait := 0.35) -> void:
	await get_tree().create_timer(wait).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, n])

func run() -> void:
	var a := OS.get_cmdline_user_args()
	var i := a.find("--look")
	out = a[i + 1]
	DirAccess.make_dir_recursive_absolute(out)
	Game.new_game()
	Game.hud.show_game_ui(true)
	main.begin()
	main.title_spin = false
	Game.auto_retaliate = false
	var w: World = main.world
	for shot: String in a[i + 2].split(";", false):
		shot = shot.strip_edges()
		var kind := ""
		if shot.begins_with("ui/") or shot.begins_with("air/"):
			kind = shot.get_slice("/", 0)
			shot = shot.substr(kind.length() + 1)
		var bits := shot.split(":")
		var origin := Vector2i.ZERO
		if bits.size() == 3:
			var place := bits[1].trim_prefix("@")
			if not w.map.plots.has(place): print("No plot called ", place, ". There are: ", w.map.plots.keys()); continue
			origin = Vector2i(w.map.plots[place][0], w.map.plots[place][1])
		var n := Array(bits[-1].split(",")).map(func(s: String) -> float: return float(s))
		Game.hp = Game.max_hp()
		if kind == "air": await _air(bits[0], Rect2i(origin.x + int(n[0]), origin.y + int(n[1]), int(n[2]), int(n[3])))
		else:
			for c: Control in [Game.hud.chat, Game.hud.side, Game.hud.mini_root, Game.hud.overlay]: c.visible = kind == "ui"
			w.player.teleport(origin + Vector2i(int(n[0]), int(n[1])))
			main.yaw = n[2] if n.size() > 2 else 0.0
			main.pitch = n[3] if n.size() > 3 else 42.0
			main.zoom = n[4] if n.size() > 4 else 14.0
			main.focus = w.player.position
			for k in 40:
				w.stream(true)
				if w._todo.is_empty() and w._wanted.all(func(key: int) -> bool: return w._live.has(key)): break
			Game.auto_retaliate = n.size() > 5
			await snap(bits[0], n[5] if n.size() > 5 else 0.35)
	print("LOOK DONE")
	get_tree().quit()

## Draws every chunk in the area and looks down on it from the south.
func _air(n: String, r: Rect2i) -> void:
	var w: World = main.world
	for c: Control in [Game.hud.chat, Game.hud.side, Game.hud.mini_root, Game.hud.overlay]: c.visible = false
	w.player.teleport(r.position + r.size / 2)
	w.set_process(false)
	var made: Array[int] = []
	for z in range(r.position.y, r.end.y + MapData.CHUNK, MapData.CHUNK): for x in range(r.position.x, r.end.x + MapData.CHUNK, MapData.CHUNK):
		var t := Vector2i(clampi(x, 0, MapData.W - 1), clampi(z, 0, MapData.H - 1))
		var key := w.map.chunk_of(t)
		if not w._live.has(key): w._show_chunk(key); made.append(key)
	while not w._todo.is_empty(): w.stream(true)
	w.env.fog_enabled = false
	var cam := Camera3D.new()
	add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	var view := get_viewport().get_visible_rect().size
	cam.size = maxf(r.size.y * 0.9, r.size.x * view.y / view.x) + 6.0
	cam.far = 400.0
	var mid := Vector3(r.position.x + r.size.x / 2.0, 0, r.position.y + r.size.y / 2.0) + w.map.lift(r.position + r.size / 2)
	cam.position = mid + Vector3(0, 130, 95)
	cam.look_at(mid)
	cam.make_current()
	for node: Node3D in w._live.values():
		for b: Dictionary in node.get_meta("buildings", []):
			b.roof.visible = true
			for f: Node3D in b.floors: f.visible = true
	await snap(n, 0.5)
	cam.queue_free()
	main.cam.make_current()
	w.env.fog_enabled = true
	for key in made: if w._live.has(key): w._drop_chunk(key)
	w.set_process(true)
