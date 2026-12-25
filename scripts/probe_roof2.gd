extends "res://tests/run_tests.gd"
## The quicker way of hiding roofs against the plain one, with the camera all over the place.
func plain(cam: Vector3) -> Dictionary:
	var pp := p.position + Vector3(0, 1.0, 0); var here := w.map.zone_at(p.tile); var out := {}
	for node: Node3D in w._live.values():
		if not node.has_meta("buildings"): continue
		for b: Dictionary in node.get_meta("buildings"):
			var q: Rect2i = b.rect; var show := 99
			if b.open: continue
			if q.has_point(p.tile): show = 1
			elif not here.is_empty() and here.kind == "up" and here.base == q: show = int(here.level) + 1
			elif b.shut: show = 99
			elif AABB(Vector3(q.position.x - 0.3, 0.6, q.position.y - 0.3), Vector3(q.size.x + 0.6, b.high + 1.2, q.size.y + 0.6)).intersects_segment(cam, pp) != null: show = 1
			out[b.rect] = [b.floors.size() + 1 < show, b.floors.map(func(f: Node3D) -> bool: return b.floors.find(f) + 1 < show)]
	return out
func run() -> void:
	w = main.world; p = w.player; main.set_process(false); seed(9)
	if Game.hud.title: Game.hud.title.queue_free(); Game.hud.title = null
	Game.hud.show_game_ui(true); main.begin(); main.title_spin = false; fresh(60)
	var places: Array = []; for r in 40: places.append(Vector2i(randi_range(20, 420), randi_range(20, 380)))
	for z: Dictionary in w.map.zones: if z.kind == "up": places.append(z.rect.get_center())
	var bad := 0; var n := 0; var t := 0; var us := 0
	for at: Vector2i in places:
		var c := at; for r in 9: for q: Vector2i in [Vector2i(r, 0), Vector2i(0, r), Vector2i(-r, 0), Vector2i(0, -r)]: if w.is_blocked(c): c = at + q
		p.teleport(c); w.finish_drawing()
		for k in 10:
			var cam := p.position + Vector3(randf_range(-14, 14), randf_range(3, 16), randf_range(-14, 14)); if k % 4 == 3: w.tick()
			var a := Time.get_ticks_usec(); w.update_roofs(cam); us += Time.get_ticks_usec() - a; t += 1
			var want := plain(cam)
			for h: Array in w._houses: if not h[1].open: n += 1; if [h[1].roof.visible, h[1].floors.map(func(f: Node3D) -> bool: return f.visible)] != want.get(h[1].rect): bad += 1
			if want.size() != w._houses.filter(func(h: Array) -> bool: return not h[1].open).size(): bad += 1; printerr("ROOF count at ", c)
	print("ROOF %d places, %d buildings looked at, %d wrong, %.0f us each time" % [places.size(), n, bad, float(us) / t]); get_tree().quit()
