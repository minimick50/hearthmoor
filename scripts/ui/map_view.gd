class_name MapView
extends Control
## The full map with place names. Click to walk or sail there. The sea chart shows every island and the sea between them.

var off := Vector2(4, 4)
var sea := false
## Both can be dragged and zoomed. `middle` is the tile in the centre and `zoom` is the size of a tile on screen.
var middle := Vector2.ZERO
var zoom := 4.0
var _held := false
var _moved := 0.0

## Which item's picture stands for each kind of place.
const SYMBOLS := {"bank": "carpet_bag", "exchange": "gold_bar", "furnace": "steel_bar", "anvil": "hammer", "range": "bread", "altar": "holy_symbol", "runes": "nature_rune", "wheel": "ball_of_wool", "loom": "cloth", "tanner": "leather", "sawmill": "saw", "mill": "flour",
	"farming": "potato", "boat": "boat_raft", "agility": "leather_boots", "dungeon": "crypt_key", "house": "normal_plank", "fishing": "raw_trout", "stalls": "silk", "water": "bucket_water", "hunter": "bird_snare", "tasks": "rat_letter", "mining": "bronze_pickaxe", "shop": "bucket", "door": "law_rune", "lamps": "candle", "fight": "steel_sword"}
const NAMES := {"bank": "Left Luggage", "exchange": "The Pegboard", "furnace": "Furnace", "anvil": "Anvil", "range": "Range", "altar": "Altar", "runes": "Mote well", "wheel": "Spinning wheel", "loom": "Loom", "tanner": "Tanning", "sawmill": "Sawmill", "mill": "Millstone", "farming": "Farming patches", "boat": "Mooring", "agility": "Footwork course", "dungeon": "Way down", "house": "Your house", "fishing": "Fishing", "stalls": "Market stall", "water": "Water", "hunter": "Hunting", "tasks": "Errands by sea", "mining": "Mining", "shop": "Shop", "door": "Old Door", "lamps": "Lamps", "fight": "Arena"}

static func symbol(on: CanvasItem, kind: String, p: Vector2, r := 8.0) -> void:
	if kind == "quest":
		on.draw_circle(p, r, Color("#46324e"), true, -1, true)
		on.draw_circle(p, r - 1.5, Color("#c98f2c"), true, -1, true)
		on.draw_string(Ui.font, p + Vector2(-2.5, 5.5), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)
		return
	# Somewhere a Big One has turned up. Nobody is supposed to miss this.
	if kind == "giant":
		on.draw_circle(p, r + 3.0, Color("#3a0a06"))
		on.draw_circle(p, r + 1.5, Color("#e03020"))
		on.draw_string(Ui.font, p + Vector2(-2.5, 5.5), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#fff0c0"))
		return
	# Where the satchel is, if somebody has fallen over.
	if kind == "satchel":
		on.draw_circle(p, r + 2.5, Color("#3a2010"), true, -1, true)
		on.draw_circle(p, r + 1.0, Color("#f0c890"), true, -1, true)
		on.draw_rect(Rect2(p + Vector2(-r * 0.6, -r * 0.35), Vector2(r * 1.2, r * 0.95)), Color("#8a4a24"))
		on.draw_rect(Rect2(p + Vector2(-r * 0.6, -r * 0.35), Vector2(r * 1.2, r * 0.4)), Color("#5e2f18"))
		return
	# Dolly, from above: a kettle with a spout.
	if kind == "kettle":
		on.draw_circle(p, r + 3.0, Color("#123a40"), true, -1, true)
		on.draw_line(p, p + Vector2(r + 3.5, -r * 0.7), Color("#e0b04a"), 3.5, true)
		on.draw_circle(p, r + 1.2, Color("#3aa0a8"), true, -1, true)
		on.draw_circle(p, r * 0.32, Color("#c8443a"), true, -1, true)
		return
	if not SYMBOLS.has(kind): return
	on.draw_circle(p, r, Color("#46324e"), true, -1, true)
	on.draw_circle(p, r - 1.2, Color("#f3e8cd"), true, -1, true)
	on.draw_texture_rect(DB.icon(SYMBOLS[kind]), Rect2(p - Vector2(r, r) * 0.9, Vector2(r, r) * 1.8), false)

## Quests somebody can give that have not been started.
static func wanted(i: Array) -> bool: return i[0] != "quest" or (Quest.stage(i[3]) == 0)

func _ready() -> void:
	clip_contents = true
	middle = Game.player.flat
	if sea:
		zoom = 2.0
		middle = Vector2(Game.world.boat.tile)
		if middle.x < 256 and middle.y < 128: middle = Vector2(128, 64)
	elif _depth():
		var r := Game.world.map.zone_at(Game.player.tile)
		if not r.is_empty(): middle = Vector2(r.rect.get_center()); zoom = clampf(minf(size.x / r.rect.size.x, size.y / r.rect.size.y), 2.0, 8.0)

func _process(_d: float) -> void: queue_redraw()

func _depth() -> bool: return not sea and Game.player.tile.y >= MapData.SURFACE_H
func _k() -> float: return zoom
## The part of the world shown, in tiles.
func _area() -> Rect2:
	return Rect2(middle - (size - off * 2.0) / zoom / 2.0, (size - off * 2.0) / zoom)
func spot(x: float, z: float) -> Vector2: return off + (Vector2(x, z) - _area().position) * _k()

func zoom_by(k: float, at := Vector2(-1, -1)) -> void:
	if at.x < 0: at = size / 2.0
	var under := (at - off) / zoom + _area().position
	zoom = clampf(zoom * k, 1.2, 10.0)
	middle += under - ((at - off) / zoom + _area().position)
	_keep()

func _keep() -> void:
	middle = middle.clamp(Vector2.ZERO, Vector2(MapData.W, MapData.H if _depth() and not sea else MapData.SURFACE_H))

func _name(text: String, x: float, z: float, col := Color("#ffe9a0"), sz := 18) -> void:
	var p := spot(x, z) - Vector2(Ui.font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x / 2, 0)
	# Names are written in ink, with the paper left bare round them.
	if _depth(): Overlay.say(self, p, text, col, sz); return
	draw_string_outline(Ui.font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, 6, Color(0.95, 0.90, 0.78, 0.85))
	draw_string(Ui.font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, col if col.get_luminance() < 0.5 else Minimap.INK)

func _draw() -> void:
	var a := _area()
	draw_rect(Rect2(Vector2.ZERO, size), Minimap.tone(MapData.T.WATER) if not _depth() else Color("#2b2039"))
	var whole := Rect2(Vector2.ZERO, Vector2(MapData.W, MapData.SURFACE_H))
	if _depth(): whole = Rect2(Game.world.map.zone_at(Game.player.tile).get("rect", Rect2i(0, MapData.SURFACE_H, 128, 52)))
	var part := a.intersection(whole)
	draw_texture_rect_region(Game.hud.minimap.tex, Rect2(spot(part.position.x, part.position.y), part.size * _k()), Rect2(part.position * 4.0, part.size * 4.0))
	if not sea and not _depth(): for i: Array in Game.world.map.icons: if i[0] in ["giant", "kettle"] and a.has_point(Vector2(i[1], i[2])): symbol(self, i[0], spot(i[1] + 0.5, i[2] + 0.5), 9.0)
	var fell := Fallen.row()
	if not fell.is_empty() and a.has_point(Vector2(int(fell.x), int(fell.z))): symbol(self, "satchel", spot(int(fell.x) + 0.5, int(fell.z) + 0.5), 8.0)
	if sea: _draw_sea()
	elif not _depth():
		if zoom >= 2.2:
			for i: Array in Game.world.map.icons:
				if a.has_point(Vector2(i[1], i[2])) and wanted(i) and i[0] != "quest": symbol(self, i[0], spot(i[1] + 0.5, i[2] + 0.5), 8.0 if zoom >= 3.5 else 6.5)
			for i: Array in Game.world.map.icons: if i[0] == "quest" and a.has_point(Vector2(i[1], i[2])) and wanted(i): symbol(self, "quest", spot(i[1] + 0.5, i[2] - 1.5))
		# Names never lie on top of each other. If two are too close, the later one moves down a line, or waits until you zoom in.
		var sz := 18 if zoom >= 2.2 else 15
		var used: Array[Rect2] = []
		for l: Array in Game.world.map.labels:
			if not a.has_point(Vector2(l[1], l[2])): continue
			var w := Ui.font.get_string_size(l[0], HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
			for down: float in [0.0, sz * 0.9, -sz * 0.9]:
				var box := Rect2(spot(l[1], l[2]) + Vector2(-w / 2.0, down - sz * 0.75), Vector2(w, sz * 0.85))
				if used.any(func(u: Rect2) -> bool: return u.intersects(box)): continue
				used.append(box)
				_name(l[0], l[1], l[2] + down / zoom, Color("#ffe9a0"), sz)
				break
	if Sailing.owned() and not Game.aboard and not _depth(): draw_texture_rect(DB.icon(Sailing.hull().model), Rect2(spot(Game.world.boat.at.x, Game.world.boat.at.y) - Vector2(11, 11), Vector2(22, 22)), false)
	for f in Game.world.friends:
		if (f.tile.y >= MapData.SURFACE_H) != _depth(): continue
		var q := spot(f.flat.x, f.flat.y)
		draw_circle(q, 6, Color("#1a1024")); draw_circle(q, 4.2, Color("#6ff0c8"))
		Overlay._mid(self, q - Vector2(0, 9), f.called, Color("#a8f0d8"), 15)
	var me := spot(Game.player.flat.x, Game.player.flat.y)
	draw_circle(me, 6, Color.BLACK)
	draw_circle(me, 4, Color.WHITE if fmod(Time.get_ticks_msec() / 400.0, 2.0) < 1.0 else Color.RED)
	_hint()

## The name of the symbol under the mouse.
func _hint() -> void:
	if sea or _depth(): return
	var m := get_local_mouse_position()
	if not Rect2(Vector2.ZERO, size).has_point(m): return
	for i: Array in Game.world.map.icons:
		if not wanted(i) or spot(i[1] + 0.5, i[2] + (-1.5 if i[0] == "quest" else 0.5)).distance_to(m) > 8.0: continue
		var t: String = "Quest: " + DB.QUESTS[i[3]].name if i[0] == "quest" else NAMES.get(i[0], "")
		var w := Ui.font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
		var p := (m + Vector2(12, -8)).clamp(Vector2(4, 20), size - Vector2(w + 12, 8))
		draw_rect(Rect2(p - Vector2(4, 16), Vector2(w + 8, 21)), Color("#46324e"))
		draw_string(Ui.font, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Ui.CREAM)
		return

func _draw_sea() -> void:
	var lv := Game.lvl("sailing")
	for z: Array in Sea.ZONES:
		if z[1] == 1: continue
		var r := Rect2(spot(z[2][0], z[2][1]), Vector2(z[2][2], z[2][3]) * _k())
		if lv < int(z[1]): draw_rect(r, Color(0.05, 0.05, 0.12, 0.42))
		draw_rect(r, Color(1, 1, 1, 0.25), false, 1.0)
	for z: Array in Sea.ZONES: _name(z[0] if z[1] == 1 else "%s (%d)" % [z[0], z[1]], z[3][0], z[3][1], Color(z[4]) if lv >= int(z[1]) else Color("#b0a8b0"), 16)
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
	if ev is InputEventMouseMotion and _held:
		_moved += ev.relative.length()
		middle -= ev.relative / zoom
		_keep()
		accept_event()
	if not ev is InputEventMouseButton: return
	match ev.button_index:
		MOUSE_BUTTON_WHEEL_UP: if ev.pressed: zoom_by(1.2, ev.position)
		MOUSE_BUTTON_WHEEL_DOWN: if ev.pressed: zoom_by(1.0 / 1.2, ev.position)
		MOUSE_BUTTON_LEFT:
			if ev.pressed: _held = true; _moved = 0.0
			elif _held:
				_held = false
				# A drag moves the map. A click walks there.
				var t: Vector2 = (ev.position - off) / _k() + _area().position
				if _moved < 5.0 and _area().has_point(t): Game.player.walk_to(Vector2i(t.floor()))
	accept_event()
