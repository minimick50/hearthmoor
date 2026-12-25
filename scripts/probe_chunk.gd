extends "res://tests/run_tests.gd"
## How long each part of putting a chunk on the screen takes, over the whole map. What takes long is felt as a jolt while walking.
func run() -> void:
	w = main.world; p = w.player
	var sums := {}; var worst := {}
	var names := ["land", "things", "shade", "house"]
	var t0 := Time.get_ticks_usec(); w._pools(); print("CH pools %.1f ms" % ((Time.get_ticks_usec() - t0) / 1000.0))
	t0 = Time.get_ticks_usec(); w.ground.shore(); print("CH shore %.1f ms" % ((Time.get_ticks_usec() - t0) / 1000.0))
	t0 = Time.get_ticks_usec(); w.ground.tints(); print("CH tints %.1f ms" % ((Time.get_ticks_usec() - t0) / 1000.0))
	t0 = Time.get_ticks_usec(); Ground.new(w.map); print("CH ground init %.1f ms" % ((Time.get_ticks_usec() - t0) / 1000.0))
	var C := MapData.CHUNK
	for cz in range(0, MapData.SURFACE_H / C): for cx in range(0, MapData.W / C):
		var key := (cz << 10) | cx
		if w._live.has(key): continue
		w._show_chunk(key); var k := 0
		while not w._todo.is_empty():
			var job: Array = w._todo.pop_front(); var a := Time.get_ticks_usec(); job[1].call(); var ms := (Time.get_ticks_usec() - a) / 1000.0
			var nm: String = names[mini(k, 3)]; k += 1
			if not sums.has(nm): sums[nm] = []; worst[nm] = [0.0, key]
			sums[nm].append(ms)
			if ms > worst[nm][0]: worst[nm] = [ms, Vector2i(cx, cz) * C]
		w._drop_chunk(key)
	for nm: String in sums:
		var l: Array = sums[nm]; l.sort(); var tot := 0.0; for x: float in l: tot += x
		print("CH %-7s n %4d  mean %5.2f  middle %5.2f  9 in 10 %5.2f  99%% %5.2f  worst %5.2f at %s" % [nm, l.size(), tot / l.size(), l[l.size() / 2], l[int(l.size() * 0.9)], l[int(l.size() * 0.99)], worst[nm][0], worst[nm][1]])
	get_tree().quit()
