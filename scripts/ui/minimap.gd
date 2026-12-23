class_name Minimap
extends Control
## The little map, for anybody who wants one. It is turned on with N. Click it to walk.

const R := 76.0
const PX := 4.0
var main: Node3D
var tex: ImageTexture
var img: Image
var rect: TextureRect

## The map is drawn in inks on paper, and not coloured in like the ground.
const PAPER := {MapData.T.GRASS: "#d3cb98", MapData.T.DARKGRASS: "#b9bd86", MapData.T.PATH: "#efe0b8", MapData.T.SAND: "#eddfb4", MapData.T.WATER: "#8fb2bb", MapData.T.DOCK: "#a98258", MapData.T.SNOW: "#eef0ee", MapData.T.VOID: "#2b2039", MapData.T.ROCKY: "#c6b79a", MapData.T.FARM: "#c2a273"}
const INK := Color("#46324e")
static func tone(t: int) -> Color: return Color(PAPER[t]) if PAPER.has(t) else Color(MapData.COLORS[t]).lerp(Color("#eadcb8"), 0.55)

static func paint(map: MapData, px: int) -> Image:
	var im := Image.create_empty(MapData.W * px, MapData.H * px, false, Image.FORMAT_RGB8)
	var wash := FastNoiseLite.new()
	wash.seed = 11
	wash.frequency = 0.045
	for z in MapData.H: for x in MapData.W:
		var t := map.g(x, z)
		var c := tone(t)
		if t != MapData.T.VOID: c = c.darkened(clampf(wash.get_noise_2d(x, z) * 0.16, 0.0, 0.12)).lightened(clampf(-wash.get_noise_2d(x, z) * 0.16, 0.0, 0.10))
		im.fill_rect(Rect2i(x * px, z * px, px, px), c)
	# The sea has an inked edge, and three fainter lines following it out, as it does on old charts.
	for z in range(4, MapData.SURFACE_H - 4): for x in range(4, MapData.W - 4):
		if map.g(x, z) != MapData.T.WATER: continue
		var near := 9
		for r in range(1, 4):
			for d: Vector2i in [Vector2i(r, 0), Vector2i(-r, 0), Vector2i(0, r), Vector2i(0, -r)]: if not map.g(x + d.x, z + d.y) in [MapData.T.WATER, MapData.T.DOCK]: near = mini(near, r)
			if near < 9: break
		if near == 1:
			for q: Array in [[1, 0, px - 1, 0, 1, px], [-1, 0, 0, 0, 1, px], [0, 1, 0, px - 1, px, 1], [0, -1, 0, 0, px, 1]]:
				if not map.g(x + q[0], z + q[1]) in [MapData.T.WATER, MapData.T.DOCK]: im.fill_rect(Rect2i(x * px + q[2], z * px + q[3], q[4], q[5]), INK)
		elif near == 3 and (x + z) % 3 != 0: im.set_pixel(x * px + 1, z * px + 2, Color("#6f94a2")); im.set_pixel(x * px + 2, z * px + 2, Color("#6f94a2"))
	for o in map.objects:
		var id: String = o.id
		if o.id == "trap": continue
		var at := Vector2i(o.x * px, o.z * px)
		if DB.TREES.has(WorldObject.row(id).get("as", id)) or id == "palm":
			# A little round tree with a shadow under it.
			im.fill_rect(Rect2i(at.x, at.y, px, px - 1), Color("#8c9a5c") if id != "maple" else Color("#c08a58"))
			im.fill_rect(Rect2i(at.x, at.y + px - 1, px, 1), Color("#5f6a44"))
			im.set_pixelv(at, tone(map.g(o.x, o.z)))
			im.set_pixelv(at + Vector2i(px - 1, 0), tone(map.g(o.x, o.z)))
			continue
		var c := Color("#8a7868")
		if id.begins_with("rock"): c = Color("#7a6656")
		if id.begins_with("fish"): c = Color("#c8dfe0")
		if id.begins_with("wreck_"): c = Color("#6a4438")
		if id == "chart_spot": c = Color("#6f94a2")
		im.fill_rect(Rect2i(at.x + 1, at.y + 1, px - 2, px - 2), c)
	for z in MapData.H: for x in MapData.W:
		var w := map.walls[map.idx(x, z)]
		if w & MapData.N: im.fill_rect(Rect2i(x * px, z * px, px, 1), INK)
		if w & MapData.WW: im.fill_rect(Rect2i(x * px, z * px, 1, px), INK)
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
	sm.set_shader_parameter("water", tone(MapData.T.WATER))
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
			if _in(q, 9.0): MapView.symbol(self, i[0], q, 6.5)
	for g in Game.world.ground_items: _dot(to_screen(Vector2(g.tile) + Vector2(0.5, 0.5)), Color("#ff2020"))
	for f in Game.world.friends: if f.visible: _dot(to_screen(f.flat), Color("#6ff0c8"))
	for n in Game.world.npcs: if n.awake and n.visible: _dot(to_screen(n.flat), Color.YELLOW if not n is Adventurer else (Color("#40ff40") if n.me.friend else Color.WHITE))
	if Game.aboard and Game.world.boat.race != "":
		var m := to_screen(Vector2(Game.world.boat.marker.position.x, Game.world.boat.marker.position.z))
		draw_circle(c + (m - c).limit_length(R - 8), 5, Color("#ffe04a"))
	draw_rect(Rect2(c - Vector2(2, 2), Vector2(4, 4)), Color.WHITE)
	var sail: Array[Vector2] = Game.world.boat.way if Game.aboard else ([] as Array[Vector2])
	if not Game.player.path.is_empty() or not sail.is_empty():
		var e := Vector2i(sail[-1]) if not sail.is_empty() else Game.player.path[-1]
		var s := to_screen(Vector2(e.x + 0.5, e.y + 0.5))
		if _in(s, 6.0): draw_line(s, s - Vector2(0, 9), Color("#c02020"), 2); draw_rect(Rect2(s - Vector2(0, 10), Vector2(6, 5)), Color("#ff3030"))
	var y := deg_to_rad(main.yaw)
	var n := c + Vector2(sin(y), -cos(y)) * (R - 10)
	Overlay.say(self, n + Vector2(-5, 6), "N", Ui.ORANGE, 18, Ui.font_big)

## It is a square patch, and nothing is drawn over its edge.
func _in(p: Vector2, edge: float) -> bool: return Rect2(Vector2.ZERO, size).grow(-edge).has_point(p)

func _dot(p: Vector2, col: Color) -> void:
	if _in(p, 4.0): draw_rect(Rect2(p - Vector2(1.5, 1.5), Vector2(3, 3)), col)

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		var d: Vector2 = (ev.position - Vector2(R, R)) / PX
		var y := deg_to_rad(main.yaw)
		# A click on the N turns the camera north.
		if (ev.position - Vector2(R, R) - Vector2(sin(y), -cos(y)) * (R - 10)).length() < 11.0: main.face_north(); accept_event(); return
		var w := Vector2(d.x * cos(y) + d.y * sin(y), -d.x * sin(y) + d.y * cos(y))
		Game.player.walk_to(Vector2i(int(Game.player.flat.x + w.x), int(Game.player.flat.y + w.y)))
		Game.hud.close_windows()
		accept_event()
