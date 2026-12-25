extends "res://tests/run_tests.gd"
func run() -> void:
	w = main.world; var m: MapData = w.map; var l: Array = []
	for o in w.objects: l.append("O %s %s" % [o.id, o.tile])
	for k: Variant in m.chunks:
		for id: Variant in m.chunks[k]:
			var a: PackedFloat32Array = m.chunks[k][id]
			for i in a.size() / 5: l.append("D %s %.2f %.2f %.2f" % [id, a[i * 5], a[i * 5 + 2], a[i * 5 + 4]])
	l.sort(); var f := FileAccess.open(OS.get_environment("OUT"), FileAccess.WRITE); f.store_string("\n".join(l)); f.close()
	get_tree().quit()
