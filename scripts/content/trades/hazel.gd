class_name Hazel
## Hazel: a dozen poles from one root, back again a few seconds after it's been cut. For the levels between an oak and a willow.

## Where it grows: the middle, how far out, and how many.
const SPOTS := [[55, 107, 6, 6], [112, 244, 9, 6]]
const RODS := ["fishing_rod", "fly_rod"]

static func plant(m: MapData) -> void:
	for s: Array in SPOTS:
		var here: Array[Vector2i] = []
		for r in range(0, int(s[2]) + 1): for j in range(-r, r + 1): for i in range(-r, r + 1):
			var t := Vector2i(int(s[0]) + i, int(s[1]) + j)
			if here.size() >= int(s[3]) or maxi(absi(i), absi(j)) != r or not m.g(t.x, t.y) in [MapData.T.GRASS, MapData.T.DARKGRASS, MapData.T.HEATH, MapData.T.MOSS] or m.used(t.x, t.y, 2): continue
			if here.any(func(q: Vector2i) -> bool: return absi(q.x - t.x) + absi(q.y - t.y) < 4): continue
			here.append(t); m.obj("hazel", t.x, t.y, (t.x * 3 + t.y) % 4)

## A hazel rod does for either of the other two.
static func has(tool: String) -> bool: return Game.has(tool) or bent(tool)
static func bent(tool: String) -> bool: return tool in RODS and Game.has("hazel_rod")
