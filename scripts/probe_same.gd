extends "res://tests/run_tests.gd"
## The new way of making land and houses against the old one, corner by corner.
func near_enough(a: Mesh, b: Mesh) -> String:
	if a == null or b == null: return "" if a == b else "one missing"
	if a.get_surface_count() != b.get_surface_count(): return "surfaces"
	for i in a.get_surface_count():
		var x := a.surface_get_arrays(i); var y := b.surface_get_arrays(i)
		for k in x.size():
			if x[k] == null and y[k] == null: continue
			if x[k] == null or y[k] == null or x[k].size() != y[k].size(): return "size of %d" % k
			if x[k] == y[k]: continue
			for q in x[k].size():
				if x[k] is PackedColorArray and absf(x[k][q].r - y[k][q].r) + absf(x[k][q].g - y[k][q].g) + absf(x[k][q].b - y[k][q].b) < 0.013: continue
				if not x[k][q] is Color and x[k][q].is_equal_approx(y[k][q]): continue
				return "part %d at %d: %s, %s" % [k, q, x[k][q], y[k][q]]
	return ""
func run() -> void:
	w = main.world
	var old: RefCounted = load("res://tests/old_ground.gd").new(w.map); var bad := 0; var n := 0; var C := MapData.CHUNK
	for cz in 1: for cx in MapData.W / C:
		if (cx + cz) % 3 != 0: continue
		var box := Rect2i(cx * C, cz * C, C, C); var why := near_enough(old.piece(box), w.ground.piece(box)); n += 1
		if why != "": bad += 1; if bad < 6: print("SAME land %s: %s" % [box.position, why])
	print("SAME land: %d looked at, %d different" % [n, bad])
	bad = 0; n = 0; var oh: GDScript = load("res://tests/old_houses.gd")
	for r: Dictionary in w.map.roofs:
		var a: Dictionary = oh.build(r); var b := Houses.build(r); n += 1
		var why := near_enough(a.walls, b.walls) + near_enough(a.top, b.top) + ("" if a.rooms.size() == b.rooms.size() and absf(a.height - b.height) < 0.001 and str(a.sign) == str(b.sign) else "rooms, height or sign")
		for i in a.rooms.size(): why += near_enough(a.rooms[i], b.rooms[i])
		if why != "": bad += 1; if bad < 6: print("SAME house %d %d: %s" % [r.x, r.z, why])
	print("SAME houses: %d looked at, %d different" % [n, bad])
	get_tree().quit()
