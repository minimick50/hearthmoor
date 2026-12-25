extends "res://tests/run_tests.gd"
## What is in every house, barest first.
func run() -> void:
	w = main.world; var m := w.map; var rows: Array = []
	for q: Dictionary in m.roofs:
		var r := Rect2i(int(q.x), int(q.z), int(q.w), int(q.h))
		if r.position.y >= MapData.SURFACE_H: continue
		var n := 0; var ids := {}
		for key: int in m.chunks: for model: String in m.chunks[key]:
			if model.contains("wall") or model.begins_with("roof") or model.contains("window") or model.contains("sconce"): continue
			var a: PackedFloat32Array = m.chunks[key][model]
			for k in range(0, a.size(), 5): if r.has_point(Vector2i(floori(a[k]), floori(a[k + 2]))): n += 1; ids[model] = ids.get(model, 0) + 1
		var o := w.objects.filter(func(g: WorldObject) -> bool: return r.has_point(g.tile)).map(func(g: WorldObject) -> String: return g.id)
		var c := w.npcs.filter(func(g: Npc) -> bool: return r.has_point(g.spawn)).map(func(g: Npc) -> String: return g.id)
		rows.append([(n + o.size()) * 10.0 / r.get_area(), r, n + o.size(), ids.keys(), o, c])
	rows.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	print("IN %d buildings" % rows.size())
	for x: Array in rows.slice(0, 30): print("IN %.1f %s things %d %s %s %s" % [x[0], x[1], x[2], x[3], x[4], x[5]])
	get_tree().quit()
