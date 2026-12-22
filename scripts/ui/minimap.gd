class_name Minimap
extends Control
## Round map in the corner. Click it to walk.

const R := 76.0
const PX := 4.0
var main: Node3D
var tex: ImageTexture
var img: Image
var rect: TextureRect

static func paint(map: MapData, px: int) -> Image:
	var im := Image.create_empty(MapData.W * px, MapData.H * px, false, Image.FORMAT_RGB8)
	for z in MapData.H: for x in MapData.W:
		var c := Color(MapData.COLORS[map.g(x, z)])
		if map.g(x, z) == MapData.T.DOCK: c = Color("#7d5a35")
		im.fill_rect(Rect2i(x * px, z * px, px, px), c)
	for o in map.objects:
		var id: String = o.id
		var c := Color("#2c4d1c") if DB.TREES.has(WorldObject.row(id).get("as", id)) or id == "palm" else (Color("#4a3a2a") if id.begins_with("rock") else Color("#d8d0b8"))
		if id.begins_with("fish"): c = Color("#a8d8ff")
		if o.id == "trap": continue
		if id.begins_with("wreck_"): c = Color("#6a3a20")
		if id == "chart_spot": c = Color("#5f8fc0")
		im.fill_rect(Rect2i(o.x * px, o.z * px, px - 1, px - 1), c)
	for z in MapData.H: for x in MapData.W:
		var w := map.walls[map.idx(x, z)]
		if w & MapData.N: im.fill_rect(Rect2i(x * px, z * px, px, 1), Color("#e8e4da"))
		if w & MapData.WW: im.fill_rect(Rect2i(x * px, z * px, 1, px), Color("#e8e4da"))
	return im

func setup(m: Node3D) -> void:
	main = m
	size = Vector2(R * 2, R * 2)
	img = Image.new()
	if not FileAccess.file_exists(MapData.PICTURE) or img.load_png_from_buffer(FileAccess.get_file_as_bytes(MapData.PICTURE)) != OK: img = paint(Game.world.map, 4)
	tex = ImageTexture.create_from_image(img)
	rect = TextureRect.new()
	rect.texture = tex
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.size = size
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.show_behind_parent = true
	var sm := ShaderMaterial.new()
	sm.shader = load("res://scripts/ui/minimap.gdshader")
	sm.set_shader_parameter("coast", float(MapData.SURFACE_H) / MapData.H)
	sm.set_shader_parameter("water", Color(MapData.COLORS[MapData.T.WATER]))
	rect.material = sm
	add_child(rect)

## Where a place on the map is on the round map.
func to_screen(p: Vector2) -> Vector2:
	var y := deg_to_rad(main.yaw)
	var d := p - Game.player.flat
	return Vector2(R, R) + Vector2(d.x * cos(y) - d.y * sin(y), d.x * sin(y) + d.y * cos(y)) * PX

func _process(_d: float) -> void:
	if main == null or not is_visible_in_tree(): return
	var sm := rect.material as ShaderMaterial
	sm.set_shader_parameter("center", Vector2(Game.player.flat.x / MapData.W, Game.player.flat.y / MapData.H))
	sm.set_shader_parameter("span", Vector2(R / PX / MapData.W, R / PX / MapData.H))
	sm.set_shader_parameter("yaw", deg_to_rad(main.yaw))
	sm.set_shader_parameter("surface", Game.player.flat.y < MapData.SURFACE_H)
	queue_redraw()

func _draw() -> void:
	if main == null: return
	var c := Vector2(R, R)
	if Game.player.tile.y < MapData.SURFACE_H:
		for i: Array in Game.world.map.icons:
			if absf(i[1] - Game.player.flat.x) > 20.0 or absf(i[2] - Game.player.flat.y) > 20.0 or not MapView.wanted(i): continue
			var q := to_screen(Vector2(i[1] + 0.5, i[2] + (-1.0 if i[0] == "quest" else 0.5)))
			if q.distance_to(c) < R - 9: MapView.symbol(self, i[0], q, 6.5)
	for g in Game.world.ground_items: _dot(to_screen(Vector2(g.tile) + Vector2(0.5, 0.5)), Color("#ff2020"))
	for n in Game.world.npcs: if n.awake and n.visible: _dot(to_screen(n.flat), Color.YELLOW if not n is Adventurer else (Color("#40ff40") if n.me.friend else Color.WHITE))
	if Game.aboard and Game.world.boat.race != "":
		var m := to_screen(Vector2(Game.world.boat.marker.position.x, Game.world.boat.marker.position.z))
		draw_circle(c + (m - c).limit_length(R - 8), 5, Color("#ffe04a"))
	draw_rect(Rect2(c - Vector2(2, 2), Vector2(4, 4)), Color.WHITE)
	var sail: Array[Vector2] = Game.world.boat.way if Game.aboard else ([] as Array[Vector2])
	if not Game.player.path.is_empty() or not sail.is_empty():
		var e := Vector2i(sail[-1]) if not sail.is_empty() else Game.player.path[-1]
		var s := to_screen(Vector2(e.x + 0.5, e.y + 0.5))
		if s.distance_to(c) < R - 6: draw_line(s, s - Vector2(0, 9), Color("#c02020"), 2); draw_rect(Rect2(s - Vector2(0, 10), Vector2(6, 5)), Color("#ff3030"))
	draw_arc(c, R + 1, 0, TAU, 48, Color("#17130d"), 6)
	draw_arc(c, R + 1, 0, TAU, 48, Color("#8a7a62"), 2)
	var y := deg_to_rad(main.yaw)
	var n := c + Vector2(sin(y), -cos(y)) * (R - 10) * Vector2(1, 1)
	n = c + Vector2(sin(y), -cos(y)) * (R - 10)
	draw_string(Ui.font, n + Vector2(-4, 6), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)

func _dot(p: Vector2, col: Color) -> void:
	if p.distance_to(Vector2(R, R)) < R - 4: draw_rect(Rect2(p - Vector2(1.5, 1.5), Vector2(3, 3)), col)

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		var d: Vector2 = (ev.position - Vector2(R, R)) / PX
		if d.length() > R / PX: return
		var y := deg_to_rad(main.yaw)
		# A click on the N turns the camera north.
		if (ev.position - Vector2(R, R) - Vector2(sin(y), -cos(y)) * (R - 10)).length() < 11.0: main.face_north(); accept_event(); return
		var w := Vector2(d.x * cos(y) + d.y * sin(y), -d.x * sin(y) + d.y * cos(y))
		Game.player.walk_to(Vector2i(int(Game.player.flat.x + w.x), int(Game.player.flat.y + w.y)))
		Game.hud.close_windows()
		accept_event()
