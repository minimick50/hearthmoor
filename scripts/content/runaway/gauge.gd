extends Control
## How Dolly is: her steam, her shape, and how far along the road she has got. It is only there while she is close by.

const W := 340.0
var pack: Pack

func _init() -> void:
	size = Vector2(W, 62)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(_d: float) -> void:
	var d: Npc = pack.dolly() if pack.on() else null
	visible = d != null and d.dist(Game.player.tile) < 40 and d.awake and Game.hud.talk_state == ""
	Game.hud.hung = 96.0 if visible else 0.0
	if not visible: return
	position = Vector2((get_viewport_rect().size.x - W) / 2.0, 82).floor()
	queue_redraw()

func _exit_tree() -> void: if Game.hud != null: Game.hud.hung = 0.0

func _bar(at: Vector2, w: float, k: float, col: Color, name: String) -> void:
	draw_string(Ui.font, at + Vector2(0, 11), name, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Ui.CREAM)
	var b := Rect2(at + Vector2(52, 1), Vector2(w, 11))
	draw_rect(b.grow(2.0), Color("#1c1328"))
	if k > 0.0: draw_rect(Rect2(b.position, Vector2(w * clampf(k, 0.0, 1.0), 11)), col)

func _draw() -> void:
	if not pack.on(): return
	var r: Dictionary = pack.r
	var d: Npc = pack.dolly()
	if d == null: return
	draw_style_box(Ui.box(Color("#241a31", 0.9), Color("#8a6fae"), 2, 6), Rect2(Vector2.ZERO, size))
	var steam: float = r.steam / 100.0
	_bar(Vector2(12, 8), 96.0, steam, Color("#6fb6d8").lerp(Color("#ff8a3a"), smoothstep(0.2, 0.7, steam)), "Steam")
	var shape := float(d.hp) / maxi(1, d.max_hp)
	_bar(Vector2(180, 8), 96.0, shape, Color("#d4563a").lerp(Color("#8fbf6a"), clampf(shape * 1.4 - 0.2, 0.0, 1.0)), "Shape")
	# The road, with whatever is still lying in it.
	var last: int = r.tiles.size() - 1
	var a := Vector2(16, 44); var b := Vector2(W - 16, 44)
	draw_line(a, b, Color("#1c1328"), 7.0); draw_line(a, b, Color("#8a6a4a"), 3.0)
	for n: Npc in Game.world.npcs:
		if not pack.R.BLOCKS.has(n.id) or n.dead: continue
		var k: int = r.tiles.find(n.center_tile())
		if k >= 0: var q := a.lerp(b, float(k) / last); draw_colored_polygon(PackedVector2Array([q + Vector2(0, -8), q + Vector2(7, 5), q + Vector2(-7, 5)]), Color("#e8a040"))
	var at := a.lerp(b, float(r.i) / last)
	Ui.spot(self, at, 9.0, Color("#1c1328")); Ui.spot(self, at, 7.0, Color("#3aa0a8")); Ui.spot(self, at + Vector2(0, -8), 2.5, Color("#c8443a"))
	draw_circle(b, 4.0, Color("#ffe39a"))
	var word: String = "Leaving for %s in %d" % [pack.R.WAYS[r.k].to, ceili(int(r.wait) * DB.TICK)] if int(r.wait) > 0 and r.over == "" else ("" if r.over != "" else ("She has gone cold! Stoke her, or push" if r.steam <= 0.0 else ""))
	if word != "": Overlay._mid(self, Vector2(W / 2.0, 78), word, Color("#ffe39a"), 17)
