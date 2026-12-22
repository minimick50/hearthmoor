class_name MapView
extends Control
## The full map with place names. Click to walk or sail there. The sea chart shows every island and the sea between them.

var off := Vector2(4, 4)
var sea := false
## The mainland south of the isle.
var south := false

func _ready() -> void:
	clip_contents = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _process(_d: float) -> void: queue_redraw()

func _depth() -> bool: return Game.player.tile.y >= MapData.SURFACE_H
func _k() -> float: return 2.0 if sea else 4.0
## The part of the world shown, in tiles.
func _area() -> Rect2:
	if sea: return Rect2(0, 0, 256, 128)
	if _depth(): return Rect2(Game.world.map.zone_at(Game.player.tile).get("rect", Rect2i(0, MapData.SURFACE_H, 128, 52)))
	return Rect2(14, 126, 130, 120) if south else Rect2(0, 0, 128, 120)
func spot(x: float, z: float) -> Vector2: return off + (Vector2(x, z) - _area().position) * _k()

func _name(text: String, x: float, z: float, col := Color("#ffe9a0"), sz := 18) -> void:
	var p := spot(x, z) - Vector2(Ui.font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x / 2, 0)
	draw_string(Ui.font, p + Vector2(1, 1), text, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, Color.BLACK)
	draw_string(Ui.font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, col)

func _draw() -> void:
	var a := _area()
	draw_texture_rect_region(Game.hud.minimap.tex, Rect2(off, a.size * _k()), Rect2(a.position * 4.0, a.size * 4.0))
	if sea: _draw_sea()
	elif not _depth():
		for l: Array in Game.world.map.labels: if a.has_point(Vector2(l[1], l[2])): _name(l[0], l[1], l[2])
		for o in Game.world.map.objects:
			if not a.has_point(Vector2(o.x, o.z)): continue
			if o.id == "rune_altar":
				draw_circle(spot(o.x + 1.5, o.z + 1.5), 6, Color.BLACK)
				draw_circle(spot(o.x + 1.5, o.z + 1.5), 4, Color(WorldObject.RUNE_COL[o.rune]))
			elif o.id == "bank_chest": draw_texture_rect(DB.icon("coins"), Rect2(spot(o.x, o.z) - Vector2(9, 9), Vector2(20, 20)), false)
	if Sailing.owned() and not Game.aboard and not _depth(): draw_texture_rect(DB.icon(Sailing.hull().model), Rect2(spot(Game.world.boat.at.x, Game.world.boat.at.y) - Vector2(11, 11), Vector2(22, 22)), false)
	var me := spot(Game.player.flat.x, Game.player.flat.y)
	draw_circle(me, 6, Color.BLACK)
	draw_circle(me, 4, Color.WHITE if fmod(Time.get_ticks_msec() / 400.0, 2.0) < 1.0 else Color.RED)

func _draw_sea() -> void:
	var lv := Game.lvl("sailing")
	for z: Array in Sea.ZONES:
		if z[1] == 1: continue
		var r := Rect2(spot(z[2][0], z[2][1]), Vector2(z[2][2], z[2][3]) * 2.0)
		if lv < int(z[1]): draw_rect(r, Color(0.05, 0.05, 0.12, 0.42))
		draw_rect(r, Color(1, 1, 1, 0.25), false, 1.0)
	_name("Cinder Sea (55)", 160, 57, Color("#ff9a70") if lv >= 55 else Color("#b0a8b0"), 16)
	_name("Frozen Reach (35)", 224, 69, Color("#cfeaff") if lv >= 35 else Color("#b0a8b0"), 16)
	_name("Palm Strait (15)", 226, 78, Color("#9aebc0") if lv >= 15 else Color("#b0a8b0"), 16)
	_name("Saltwhistle Sound", 152, 79, Color("#a8d0ff"), 16)
	_name("Hearthmoor", 63, 60)
	for q: String in Sea.PORTS:
		var p: Dictionary = Sea.PORTS[q]
		if q != "saltwhistle": _name(p.name, p.board[0], p.board[1] - 12)
		draw_circle(spot(p.berth[0], p.berth[1]), 4, Color.BLACK)
		draw_circle(spot(p.berth[0], p.berth[1]), 3, Color("#ff981f"))
	for c: Array in Sea.CHARTS:
		var done: bool = c[0] in Game.boat.chart
		if not done and lv < int(Sea.zone(c[1], c[2])[1]): continue
		draw_circle(spot(c[1], c[2]), 4, Color.BLACK)
		draw_circle(spot(c[1], c[2]), 3, Color("#50e070") if done else Color("#ffe04a"))
	for w: String in Sea.WRECKS:
		if lv >= int(Sea.WRECKS[w].level): for p: Array in Sea.WRECKS[w].spots: draw_line(spot(p[0], p[1]) - Vector2(4, 4), spot(p[0], p[1]) + Vector2(4, 4), Color("#ff6a50"), 2); draw_line(spot(p[0], p[1]) - Vector2(4, -4), spot(p[0], p[1]) + Vector2(4, -4), Color("#ff6a50"), 2)
	for r: String in Sea.RACES: draw_rect(Rect2(spot(Sea.RACES[r].start[0], Sea.RACES[r].start[1]) - Vector2(4, 4), Vector2(8, 8)), Color.WHITE); draw_rect(Rect2(spot(Sea.RACES[r].start[0], Sea.RACES[r].start[1]) - Vector2(4, 4), Vector2(4, 4)), Color.BLACK); draw_rect(Rect2(spot(Sea.RACES[r].start[0], Sea.RACES[r].start[1]), Vector2(4, 4)), Color.BLACK)

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		var t: Vector2 = (ev.position - off) / _k() + _area().position
		if _area().has_point(t): Game.player.walk_to(Vector2i(t.floor()))
		accept_event()
