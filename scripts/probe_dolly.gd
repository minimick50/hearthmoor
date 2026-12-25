extends "res://tests/run_tests.gd"
## Dolly's roads: does she go through anything, and a way round that keeps to open ground, three tiles wide.
func ok(t: Vector2i, d: Vector2i) -> bool:
	for j in range(-1, 2): for i in range(-1, 2):
		var q := t + Vector2i(i, j)
		if not w.map.inside(q.x, q.y) or w.is_blocked(q) or w.map.ground[w.map.idx(q.x, q.y)] == MapData.T.WATER or not w.can_step(q, d): return false
	return true
func run() -> void:
	w = main.world; w.refresh_conditions()
	var R: GDScript = Packs.named("runaway").R
	for i in R.WAYS.size():
		var a: Array[Vector2i] = R.tiles(i); var thin: Array = []; var wide := 0
		for k in a.size() - 1:
			if not w.can_step(a[k], a[k + 1] - a[k]): thin.append([a[k], a[k + 1]])
			if not ok(a[k], a[k + 1] - a[k]): wide += 1
		print("W %s from %s to %s, %d steps, through something: %s, with less than three tiles: %d" % [R.WAYS[i].to, a[0], a[-1], a.size(), thin, wide])
		# a better one
		var from: Vector2i = a[0]; var to: Vector2i = a[-1]; var cost := {from: 0.0}; var came := {}; var open: Array = [[0.0, from]]
		while not open.is_empty():
			var b := 0
			for k in open.size(): if open[k][0] < open[b][0]: b = k
			var c: Vector2i = open[b][1]; open.remove_at(b)
			if c == to: break
			for d: Vector2i in R.DIRS:
				var q := c + d
				if not w.can_step(c, d): continue
				var g: int = w.map.ground[w.map.idx(q.x, q.y)]
				var n: float = cost[c] + d.length() * (0.75 if g in [MapData.T.PATH, MapData.T.COBBLE, MapData.T.DIRT] else 1.0) + (0.0 if ok(c, d) else 4.0)
				if came.has(q) and came[q][1].x != 0 and false: pass
				if n < cost.get(q, 1e9) - 0.001: cost[q] = n; came[q] = [c, d]; open.append([n + (q - to).length() * 0.7, q])
		var way := ""; var t := to; var narrow := 0
		while t != from and came.has(t): way = str(R.DIRS.find(came[t][1])) + way; narrow += 0 if ok(came[t][0], came[t][1]) else 1; t = came[t][0]
		print("N %s %d steps, %d of them narrow: %s" % [R.WAYS[i].to, way.length(), narrow, way])
	get_tree().quit()
