extends RefCounted
## The places under the ground: the King's Road, the Undertow, the Cove, the Quiet Hall, the ice, the lava tubes, and the lamp room of the lighthouse.
const T := MapData.T
## Where the floor of the Quiet Hall has frost on it, from row 7. Boards with frost creak.
const FROST := ["#####..############", "#####..############", "#####........######", "###########..######", "##...........######", "##..###############", "##..##......#######", "##..........##..###", "########..#####.###", "########..#####.###"]
const HALL := Vector2i(3, 7)

## A tile in one of these places, once build() has run.
static func at(m: MapData, name: String, x: int, z: int) -> Array: return [int(m.plots[name][0]) + x, int(m.plots[name][1]) + z]

static func build(m: MapData) -> void:
	_kings_road(m.cave("The King's Road", 74, 38, "ash", "cave"))
	_undertow(m.cave("The Undertow", 48, 36, "gull", "tide"))
	_cove(m.cave("The Smugglers' Cove", 36, 30, "gull", "tide"))
	_hall(m.cave("The Quiet Hall", 25, 23, "frost", "hall"))
	_ice(m.cave("Under the Ice", 46, 20, "frost", "icecave"))
	_tubes(m.cave("The Lava Tubes", 58, 48, "ember", "lava"))
	_lamp(m.cave("The Gull Rock Light", 17, 15, "gull", "lamp"))

## The ways back up, which need to know where things stand on the surface.
static func link(m: MapData) -> void:
	for f: Array in [[32, 9], [36, 7], [39, 10]]: var w := at(m, "The Undertow", f[0], f[1]); m.obj("fish_squid", w[0], w[1])
	m.obj("king_stairs", 100, 488 + MapData.SURFACE_H - 448, 0, {"to": at(m, "The King's Road", 5, 15)})
	for l: Array in [["The King's Road", "ladder_up", 5, 13, "king_stairs", 1, 2], ["The Undertow", "ladder_up", 5, 29, "undertow", 0, 1], ["The Undertow", "ladder_up", 42, 28, "shoal_ladder", 0, 1], ["The Smugglers' Cove", "ladder_up", 5, 23, "cove_mouth", 0, 1], ["Under the Ice", "ladder_up", 4, 8, "ice_mouth", 0, 1], ["Under the Ice", "ladder_up", 41, 8, "ice_exit", 0, 1], ["The Lava Tubes", "ladder_up", 26, 43, "tube_mouth", 0, 1], ["The Lava Tubes", "ladder_up", 49, 32, "clinker_ladder", 0, 1], ["The Gull Rock Light", "crypt_stairs", 8, 11, "light_door", 0, 1], ["The Quiet Hall", "hall_out", 12, 19, "hall_door", 0, 1]]:
		var o: Dictionary = m.objects.filter(func(q: Dictionary) -> bool: return q.id == l[4])[0]
		var a := at(m, l[0], l[2], l[3])
		m.obj(l[1], a[0], a[1], 2 if l[1] == "hall_out" else 0, {"to": [o.x + l[5], o.z + l[6]]})

static func _solid(p: Plot, list: Array) -> void: for a: Array in list: p.put(a[0], a[1], a[2], a[3] if a.size() > 3 else 0, a[4] if a.size() > 4 else 1.0, 0, true)

## The lower crypt, and past its gate a long road with six side chapels and a hall at the end.
static func _kings_road(p: Plot) -> void:
	p.rect(3, 12, 17, 15, T.SLATE)
	p.rect(20, 18, 5, 3, T.SLATE)
	p.rect(24, 16, 40, 7, T.SLATE); p.rect(20, 19, 44, 1, T.CARPET)
	for r: Array in [[27, 5, 9, 9], [40, 4, 10, 10], [54, 5, 9, 9], [27, 25, 9, 9], [40, 25, 10, 10], [54, 25, 9, 9]]: p.rect(r[0], r[1], r[2], r[3], T.CAVE)
	for d: Array in [[30, 14], [44, 14], [57, 14], [30, 23], [44, 23], [57, 23]]: p.rect(d[0], d[1], 2, 2, T.SLATE)
	p.rect(63, 10, 9, 19, T.SLATE); p.rect(63, 19, 5, 1, T.CARPET)
	p.rect(8, 15, 9, 9, T.MARBLE)
	p.obj("candle_ring", 11, 18)
	p.npc("precentor", 12, 21, 0)
	for a: Array in [[8, 17], [8, 21], [16, 17], [16, 21], [12, 15]]: p.npc("singer", a[0], a[1], 0)
	_solid(p, [["brazier", 7.5, 14.5], ["brazier", 17.5, 14.5], ["brazier", 7.5, 24.5], ["brazier", 17.5, 24.5], ["stone_king", 10.5, 12.5], ["stone_king", 14.5, 12.5], ["bench", 9.5, 25.5], ["bench", 12.5, 25.5], ["bench", 15.5, 25.5], ["coffin", 4.5, 24.5, 90], ["coffin", 4.5, 21.5, 90]])
	p.obj("road_gate", 21, 18, 1)
	for i in 6: for z: float in [16.5, 22.5]: _solid(p, [["stone_king" if i % 2 == 0 else "brazier", 26.5 + i * 7.0, z, 0 if z < 18 else 180]])
	for i in KING.size(): p.obj("king_tablet", [23, 38, 52, 62, 70][i], [17, 17, 21, 21, 14][i], 0, {"n": i})
	_solid(p, [["coffin", 28.5, 6.5, 90], ["coffin", 28.5, 9.5, 90], ["coffin", 34.5, 6.5, 90], ["tombstone", 31.5, 5.6], ["torch", 27.5, 12.5], ["torch", 35.5, 12.5], ["candle_stand", 41.5, 5.5], ["candle_stand", 48.5, 5.5], ["bench", 42.5, 10.5], ["bench", 47.5, 10.5], ["torch", 54.5, 6.5], ["torch", 62.5, 6.5], ["coffin", 56.5, 5.8], ["coffin", 60.5, 5.8],
		["coffin", 28.5, 32.5, 90], ["coffin", 34.5, 32.5, 90], ["torch", 27.5, 26.5], ["torch", 35.5, 26.5], ["torch", 40.5, 34.0], ["torch", 49.5, 34.0], ["crate_stack", 48.5, 26.5], ["torch", 54.5, 32.5], ["torch", 62.5, 32.5], ["coffin", 56.5, 32.8], ["coffin", 60.5, 32.8], ["brazier", 64.5, 11.5], ["brazier", 64.5, 27.5], ["brazier", 70.5, 11.5], ["brazier", 70.5, 27.5], ["stone_king", 70.5, 16.5, -90], ["stone_king", 70.5, 22.5, -90]])
	p.obj("altar", 44, 5)
	p.obj("toll_chest", 69, 18, 3)
	for a: Array in [["ghoul", 30, 8], ["ghoul", 32, 11], ["ghoul", 33, 7], ["bone_hound", 43, 28], ["bone_hound", 46, 31], ["bone_hound", 47, 28], ["bone_hound", 58, 9], ["bone_hound", 60, 11], ["ghoul", 30, 29], ["ghoul", 33, 30], ["ghoul", 31, 27], ["hollow_guard", 57, 29], ["hollow_guard", 60, 28], ["hollow_guard", 36, 19], ["hollow_guard", 48, 18], ["hollow_guard", 58, 20], ["hollow_guard", 66, 15], ["hollow_guard", 66, 23], ["hollow_guard", 43, 12]]: p.npc(a[0], a[1], a[2], 3)
	p.dress(["bone_bits", "pebbles", "cobweb", "bone_bits"], 3, 3, 69, 32, 90, [T.SLATE, T.CAVE])
	p.cave_walls()

const KING := ["OSMUND, called the Careful. He paid for the bridges out of his own pocket.", "In the ninth year the wells failed. He borrowed water. It was not clear from whom.", "In the tenth year the water came, and so did a man in soft shoes with a stick for him to sign.", "In the eleventh year he sent back every coin. The stick said that it had never been about coins.", "OSMUND, King. He paid. Whoever reads this, tell them that he paid."]

## Tidal caves. The narrow way in the middle fills with water every so often: there are three holes in the wall to stand in.
static func _undertow(p: Plot) -> void:
	p.blob(8, 29, 6.4, 5, T.CAVE, 0.08)
	p.path([[10, 27], [17, 24]], 3, T.CAVE)
	p.blob(20, 23, 6.4, 5, T.CAVE, 0.08); p.blob(21, 24, 2.6, 1.8, T.WATER, 0.05)
	p.rect(19, 5, 3, 15, T.GRAVEL)
	for n: Array in NICHES: p.rect(n[0], n[1], 1, 1, T.CAVE)
	p.blob(35, 9, 10.4, 6.8, T.CAVE, 0.06); p.blob(36, 9, 5.6, 3.2, T.WATER, 0.04)
	p.path([[20, 6], [27, 7]], 3, T.CAVE)
	p.path([[39, 14], [41, 21], [41, 27]], 3, T.CAVE)
	p.blob(41, 28, 5, 4.6, T.CAVE, 0.08)
	p.obj("drowned_chest", 30, 4); p.obj("drowned_chest", 43, 7)
	p.obj("kelp_heap", 12, 32); p.obj("kelp_heap", 23, 20); p.obj("kelp_heap", 27, 10)
	for a: Array in [[13, 28], [17, 21], [24, 24], [18, 26], [29, 7], [28, 11], [35, 4], [41, 13], [33, 14], [43, 10], [39, 26]]: p.npc("reef_crab", a[0], a[1], 3)
	_solid(p, [["torch", 4.5, 26.5], ["torch", 11.5, 33.0], ["torch", 15.5, 20.5], ["torch", 26.5, 20.5], ["torch", 22.5, 5.5], ["torch", 38.5, 3.6], ["torch", 43.5, 24.5], ["torch", 38.5, 31.5], ["crate_stack", 3.5, 29.5], ["barrel_group", 29.5, 13.6], ["crate", 43.5, 31.5], ["barrel", 33.5, 3.4]])
	p.dress(["shells", "driftwood", "pebbles", "shells"], 2, 2, 44, 32, 90, [T.CAVE, T.GRAVEL])
	p.cave_walls()
const NICHES := [[18, 16], [22, 13], [18, 10]]
const THROAT := Rect2i(19, 6, 3, 13)

## A ship that never quite left, in a cave behind Far Key.
static func _cove(p: Plot) -> void:
	p.blob(11, 20, 9.4, 7.4, T.SAND, 0.06)
	p.blob(20, 11, 13, 8.4, T.WATER, 0.05, T.VOID); p.blob(27, 20, 6, 6, T.WATER, 0.05, T.VOID)
	p.rect(14, 7, 16, 10, T.DARKWOOD); p.rect(30, 9, 1, 6, T.DARKWOOD); p.rect(31, 10, 1, 4, T.DARKWOOD)
	p.rect(14, 16, 3, 4, T.DARKWOOD)
	for x in range(14, 30): p.wall(x, 7, MapData.N); p.put("ship_rail", x + 0.5, 7.0)
	for x in range(17, 30): p.wall(x, 16, MapData.S); p.put("ship_rail", x + 0.5, 17.0)
	for z in range(7, 16): p.wall(14, z, MapData.WW); p.put("ship_rail", 14.0, z + 0.5, 90)
	_solid(p, [["crate_stack", 29.5, 7.5], ["barrel_group", 29.5, 16.5], ["torch", 14.5, 7.5], ["torch", 31.5, 11.5], ["ship_mast", 21.5, 7.5], ["ship_wheel", 31.5, 12.5, 90], ["rum_pile", 17.5, 7.6], ["crate", 25.5, 7.5, 15], ["candle_stand", 26.5, 16.5], ["candle_stand", 18.5, 16.5]])
	p.put("rug", 26.4, 11.5, 0); p.put("rug", 26.4, 12.8, 0)
	p.obj("range", 6, 15)
	_solid(p, [["f_chair_3", 9.5, 15.5, 20], ["table", 7.5, 17.5], ["hammock", 4.5, 19.5, 90], ["hammock", 4.5, 21.5, 90], ["torch", 9.5, 25.5], ["torch", 17.5, 24.5], ["rum_pile", 14.5, 24.5], ["crate_stack", 11.5, 26.0], ["crate", 18.5, 21.5]])
	p.block(3, 19, 3, 1); p.block(3, 21, 3, 1)
	p.npc("cove_cook", 8, 16, 1); p.npc("mate", 13, 21, 1); p.npc("bess", 26, 12, 1); p.npc("biscuit", 22, 10, 3)
	p.dress(["shells", "pebbles", "driftwood"], 2, 12, 20, 16, 40, [T.SAND])
	p.cave_walls()

## Hroald's hall. Two ways in at the south end, the throne at the north end, and a floor that talks.
static func _hall(p: Plot) -> void:
	p.rect(3, 3, 19, 17, T.WOOD)
	for j in FROST.size(): for i in FROST[j].length(): if FROST[j][i] == "#": p.put("frost_patch", HALL.x + i + 0.5, HALL.y + j + 0.5)
	p.obj("jarl_throne", 11, 3)
	p.npc("jarl_asleep", 12, 5, 0)
	p.obj("hall_gong", 17, 4)
	p.obj("frost_child", 9, 19, 2); p.obj("frost_child_b", 15, 19, 2)
	_solid(p, [["pillar", 6.5, 5.5], ["pillar", 18.5, 5.5], ["brazier", 8.5, 3.5], ["brazier", 15.5, 3.5], ["sea_window", 3.5, 3.4], ["sea_window", 20.5, 3.4], ["candle_stand", 3.5, 17.5], ["candle_stand", 21.5, 17.5]])
	for x in range(3, 22): if x % 4 == 1: p.put("tapestry", x + 0.5, 3.1, 180)
	p.cave_walls("hall_wall", 1.0, 1.0)

static func _ice(p: Plot) -> void:
	p.blob(7, 10, 5, 4.4, T.ICE, 0.05)
	p.path([[8, 10], [16, 13], [23, 8], [31, 12], [39, 9]], 4, T.ICE)
	p.blob(20, 11, 7, 5, T.ICE, 0.08); p.blob(32, 10, 6, 5.4, T.ICE, 0.08); p.blob(40, 10, 4.4, 4.2, T.ICE, 0.05)
	p.blob(20, 12, 2.4, 1.6, T.WATER, 0.05)
	for a: Array in [[14, 10], [18, 8], [24, 12], [29, 8], [33, 13], [36, 8], [31, 11]]: p.npc("rimeling", a[0], a[1], 4)
	_solid(p, [["ice_shard", 6.5, 13.5], ["ice_shard", 16.5, 6.8], ["ice_shard", 26.5, 14.0], ["ice_shard", 33.5, 5.6], ["ice_shard", 42.5, 12.5], ["torch", 9.5, 6.5], ["torch", 38.5, 6.5], ["boulder_snow", 22.5, 15.0]])
	p.cave_walls("icewall")

## The way down is three channels of lava, one after another. Then her nest to the west, and hounds to the east.
static func _tubes(p: Plot) -> void:
	p.blob(28, 42, 6.4, 5, T.CAVE, 0.06)
	p.rect(26, 15, 5, 24, T.CAVE)
	for x: int in [26, 30]: for z in range(24, 38): p.rect(x, z, 1, 1, T.VOID)
	p.obj("lava_a", 27, 35); p.obj("lava_b", 27, 29); p.obj("lava_c", 27, 24)
	p.obj("step_a", 27, 35); p.obj("step_b", 27, 29); p.obj("step_c", 27, 24)
	p.obj("block_1", 24, 40); p.obj("block_2", 31, 39); p.obj("block_3", 33, 42)
	p.blob(28, 16, 8.4, 5.6, T.CAVE, 0.06)
	p.path([[21, 16], [15, 15]], 3, T.CAVE)
	p.blob(11, 14, 9.6, 10, T.SCORCHED, 0.04)
	for b: Array in [[4.5, 7.5, 1.6], [17.5, 7.5, 1.4], [5.5, 21.5, 1.5], [16.5, 21.5, 1.3], [2.5, 17.5, 1.0], [8.5, 23.0, 0.9], [19.0, 11.5, 0.9]]: p.put("lava_pool", b[0], b[1], b[0] * 40, b[2], 0.02, true)
	p.obj("ember_nest", 10, 5)
	p.npc("matriarch_song", 9, 9, 0)
	p.path([[35, 16], [42, 17]], 3, T.CAVE)
	p.blob(47, 17, 9, 10, T.CAVE, 0.05)
	p.path([[48, 25], [49, 32]], 3, T.CAVE); p.blob(49, 34, 4.4, 4, T.CAVE, 0.06)
	for r: Array in [["rock_sunsteel", 53, 12], ["rock_sunsteel", 42, 10], ["rock_sunsteel", 54, 18], ["rock_verdite", 47, 8], ["rock_coal", 41, 23], ["rock_coal", 43, 25]]: p.obj(r[0], r[1], r[2], r[1] % 4)
	for a: Array in [[44, 18], [49, 14], [51, 18], [45, 22], [48, 20], [50, 10], [30, 14]]: p.npc("ember_hound", a[0], a[1], 3)
	_solid(p, [["torch", 24.5, 45.0], ["torch", 32.5, 45.0], ["torch", 24.5, 20.0], ["torch", 32.5, 20.0], ["black_glass", 22.5, 13.5], ["black_glass", 34.5, 12.5], ["black_glass", 52.5, 33.5], ["lava_pool", 46.5, 36.5], ["lava_pool", 46.5, 13.5, 0, 1.6], ["lava_pool", 52.5, 21.5, 60, 1.4], ["lava_pool", 42.5, 13.5, 20, 1.0], ["lava_pool", 24.5, 41.5, 0, 0.8], ["black_glass", 40.5, 14.5], ["black_glass", 2.5, 14.5], ["black_glass", 19.5, 17.5]])
	p.cave_walls()

## The top of the lighthouse. The sky goes all the way round.
static func _lamp(p: Plot) -> void:
	p.blob(8.5, 7.5, 5.2, 5.2, T.WOOD, 0.0)
	p.disc(8.5, 7.5, 5.95, T.WOOD)
	p.obj("lens_lamp", 7, 6)
	for k in 32:
		var a := k * TAU / 32.0
		p.put("sea_window", 8.5 + cos(a) * 5.95, 7.5 + sin(a) * 5.95, 90 - rad_to_deg(a), 1.12)
	_solid(p, [["f_chair_1", 5.5, 9.5, 30], ["barrel", 11.5, 5.5], ["table", 11.5, 9.5]])
	p.put("rug", 8.5, 10.0, 90)
