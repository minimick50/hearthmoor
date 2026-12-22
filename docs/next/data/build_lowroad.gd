extends RefCounted
## Grey box of The Low Road: ground, buildings, people, monsters and the way down. Generated from the design. Change anything.
const T := MapData.T

static func build(m: MapData) -> void:
	var p := m.plot("The Low Road", 14, 114, 62, 42)
	var way0: Array = [[14, 0], [10, 13], [20, 23], [31, 29], [38, 43]]
	for i in way0.size() - 1:
		for k in 41:
			var c := Vector2(way0[i][0], way0[i][1]).lerp(Vector2(way0[i + 1][0], way0[i + 1][1]), k / 40.0)
			p.rect(int(c.x) - 1, int(c.y) - 1, 3, 3, T.SAND)
	var way5: Array = [[14, 0], [10, 13], [20, 23], [31, 29], [38, 43]]
	for i in way5.size() - 1:
		for k in 41:
			var c := Vector2(way5[i][0], way5[i][1]).lerp(Vector2(way5[i + 1][0], way5[i + 1][1]), k / 40.0)
			p.rect(int(c.x) - 0, int(c.y) - 0, 1, 1, T.GRAVEL)
	p.blob(20, 23, 5, 4, T.ROCKY, 0.1)
	p.put("chair", 21.5, 21.5, 150, 1, 0, true)
	p.put("boulder", 17.5, 25.5, 20, 1, 0, true)
	p.npc("hale", 21, 23, 0)
	p.obj("bell_post", 13, 4, 0)
	p.obj("bell_post", 18, 21, 0)
	p.obj("bell_post", 37, 39, 0)
	p.label("The Low Road", 22, 18)
	p.area("The Low Road", 0, 0, 62, 42, "wilds", "mild")
