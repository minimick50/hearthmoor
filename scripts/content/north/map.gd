extends RefCounted
## Additions to Greyoak, Snibtown, Ironback, the ogre hills and Bandit Hollow, and four places under them:
## the Rootcellar, Ironback Deep (three levels), Nan's vault and her back room.
const T := MapData.T

## Where the twelve goblin postboxes stand.
const POSTBOXES := [[56, 59], [50, 88], [28, 29], [97, 21], [117, 50], [66, 23], [143, 105], [192, 108], [219, 45], [166, 36], [55, 184], [54, 288]]
const RINGS := [[9, 47], [11, 58], [19, 86], [9, 83], [28, 35]]
const FOX := [[33, 70], [24, 88], [12, 84], [37, 85], [10, 74], [31, 80], [18, 81], [36, 73]]
const CAMPS := [[13, 45], [31, 67], [12, 87]]
const CARVED := [[95, 43], [101, 50], [110, 52], [117, 44], [105, 38]]
const STARS := [[109, 54], [108, 52], [109, 50], [116, 55], [115, 57], [117, 53], [107, 50], [107, 54], [113, 56], [111, 56], [118, 51], [109, 56]]
## The hollow tree covers four by four tiles from here.
const HOLLOW := Vector2i(26, 40)
const LIFT := Vector2i(97, 12)
const TOLL := Vector2i(49, 29)
const SLABS := [[50, 30], [50, 28], [50, 31], [50, 27]]
const TABLE := Vector2i(112, 52)

# Inside the Rootcellar, counted from its corner.
const WEB_WALLS := [[32, 9], [13, 25], [13, 37]]
const GREAT_WEB := Rect2i(31, 39, 5, 7)
const LAIR := Rect2i(23, 22, 21, 18)
# Inside level 1 of the mine: the tunnels with bad air.
const BAD := [Rect2i(18, 4, 20, 13), Rect2i(29, 33, 20, 7), Rect2i(44, 18, 14, 14)]
# Inside the vault: four rooms in a row, and the hall in front of the door.
const ROOM_W := 12
static func room(n: int) -> Rect2i: return Rect2i(11 + n * (ROOM_W + 1), 2, ROOM_W, 11)

static func cave_at(name: String) -> Rect2i:
	for z in Game.world.map.zones: if z.name == name: return z.rect
	return Rect2i()

## A clear box of w by h tiles near a place, with one free tile all round it.
static func clear(m: MapData, x: int, z: int, w := 1, h := 1) -> Vector2i:
	for r in 14:
		for j in range(-r, r + 1): for i in range(-r, r + 1):
			if maxi(absi(i), absi(j)) != r: continue
			var ok := true
			for b in range(-1, h + 1): for a in range(-1, w + 1):
				var u := Vector2i(x + i + a, z + j + b)
				if not ok or not m.inside(u.x, u.y): ok = false; break
				var k := m.idx(u.x, u.y)
				if m.taken[k] or m.blocked[k] or m.walls[k] or m.ground[k] in MapData.NO_WALK or m.ground[k] in [T.DOCK, T.WOOD, T.STONE, T.MARBLE, T.FARM, T.PATH]: ok = false
			if ok: return Vector2i(x + i, z + j)
	push_error("no room near %d,%d" % [x, z])
	return Vector2i(x, z)

static func _obj(m: MapData, id: String, x: int, z: int, extra := {}, w := 1, h := 1) -> void:
	var c := clear(m, x, z, w, h)
	m.obj(id, c.x, c.y, 0, extra)
	for j in h: for i in w: m.taken[m.idx(c.x + i, c.y + j)] = 1

static func _house(b: Building, tint: String, roof: String, trim: String, plaster: String, sign := "", floors := 1) -> void:
	b.roof["look"] = {"tint": tint, "floors": floors, "roof": roof, "trim": trim, "plaster": plaster}
	if sign != "": b.roof.look["sign"] = sign

static func _put(p: Plot, list: Array) -> void: for a: Array in list: p.put(a[0], a[1], a[2], a[3] if a.size() > 3 else 0.0, a[4] if a.size() > 4 else 1.0, 0.0, a[5] if a.size() > 5 else true)

## The snibs' toll, as near the north road as they could agree on.
static func build_last(m: MapData) -> void:
	m.blob(50.5, 29.5, 4.2, 3.4, T.DIRT, 0.22)
	m.obj("snib_toll", TOLL.x, TOLL.y, 0, {})
	for i in SLABS.size(): m.obj("snib_slab", SLABS[i][0], SLABS[i][1], 0, {"slab": i})
	for q: Array in [[48, 31], [53, 31], [51, 26], [47, 28]]: m.npc("toll_snib", q[0], q[1], 2)

static func build_late(m: MapData) -> void:
	var p := m.plot("The north and east", 0, 0, 128, 128)
	_greyoak(m, p)
	_snibtown(m, p)
	_pithead(m, p)
	_hills(m, p)
	_hollow(m, p)
	_rootcellar(m)
	_deep(m)
	_vault(m)
	# Colm's stall in Tallowgate, if he gets that far.
	var c := clear(m, 77, 194, 3, 2)
	m.obj("lock_stall", c.x, c.y, 0, {})
	m.npc("colm_free", c.x + 1, c.y + 1, 0)
	for i in 2: m.taken[m.idx(c.x + i, c.y)] = 1
	# The first one stands on the paving outside the bank.
	m.obj("goblin_postbox", POSTBOXES[0][0], POSTBOXES[0][1], 0, {"box": 0})
	for i in range(1, POSTBOXES.size()): _obj(m, "goblin_postbox", POSTBOXES[i][0], POSTBOXES[i][1], {"box": i})

# ---------------------------------------------------------------- Greyoak
static func _greyoak(m: MapData, p: Plot) -> void:
	for h: Array in [[12, 64, 10, 9, 2.0], [35, 84, 9, 8, 1.7], [20, 33, 11, 6, 1.6], [12, 47, 9, 8, 1.8]]: p.hill(h[0], h[1], h[2], h[3], h[4])
	p.path([[26, 61], [27, 56], [29, 51], [28, 45]], 2, T.DIRT)
	p.path([[30, 38], [31, 33], [30, 29]], 2, T.DIRT)
	p.path([[24, 63], [22, 68], [21, 73]], 2, T.DIRT)
	p.path([[20, 72], [14, 69]], 2, T.DIRT)
	p.blob(21.5, 73.5, 5.5, 3.6, T.DIRT, 0.12)
	p.blob(28, 46, 4.5, 2.6, T.DIRT, 0.15)
	# The hollow tree, and the forester who is cross with it
	p.obj("elder_hollow", HOLLOW.x, HOLLOW.y, 0, {})
	for j in 4: for i in 4: m.taken[m.idx(HOLLOW.x + i, HOLLOW.y + j)] = 1
	p.npc("wendel", 30, 46, 1)
	_put(p, [["big_root", 24.4, 45.4, 200], ["big_root", 31.4, 42.6, -40], ["woodpile", 31.6, 48.4, 90]])
	var w := p.building(33, 52, 5, 5, [[35, 56, MapData.S]], "wall", T.WOOD, "#4f6a3a")
	_house(w, "#57703e", "thatch", "#3a4a2a", "#c8bfa0", "steel_axe")
	_put(p, [["bed", 33.5, 53.5], ["table", 36.5, 52.6], ["chair", 35.5, 52.6, 90], ["wall_shelf", 37.88, 54.5, -90, 1.0, false], ["rug", 35.5, 54.6, 0, 1.0, false], ["barrel", 37.4, 55.4], ["bench", 37.6, 57.5]])
	p.npc("pim_home", 38, 58, 1)
	# Nettie's clearing
	var n := p.building(9, 66, 5, 5, [[13, 68, MapData.E]], "wall", T.DARKWOOD, "#3a3632")
	_house(n, "#4a4440", "thatch", "#2a2622", "#a89c88", "charcoal")
	_put(p, [["bed", 9.5, 67.5], ["table", 12.5, 66.6], ["cauldron", 9.6, 70.4], ["wall_shelf", 11.5, 70.88, 180, 1.0, false], ["barrel", 12.5, 70.4]])
	p.npc("nettie", 21, 71, 2)
	p.obj("kiln", 18, 73, 0, {"kiln": 0}); p.obj("kiln", 23, 73, 0, {"kiln": 1})
	_put(p, [["woodpile", 17.5, 71.4], ["woodpile", 26.4, 72.5, 90], ["turf_pile", 25.5, 71.4], ["wheelbarrow", 20.6, 76.4, 40], ["ore_heap", 16.4, 75.4, 0, 0.7], ["basket", 21.5, 75.6]])
	for j in 2: for i in 2: m.taken[m.idx(18 + i, 73 + j)] = 1; m.taken[m.idx(23 + i, 73 + j)] = 1
	p.reserve(14, 68, 17, 15); p.reserve(7, 64, 13, 12); p.reserve(23, 37, 12, 17); p.reserve(30, 50, 12, 13); p.reserve(14, 10, 24, 24)
	for c: Array in CAMPS: _obj(m, "cold_camp", c[0], c[1], {"camp": CAMPS.find(c)})
	for i in RINGS.size(): _obj(m, "mushroom_ring", RINGS[i][0], RINGS[i][1], {"ring": i}, 3, 3)
	for i in FOX.size(): _obj(m, "fox_marks", FOX[i][0], FOX[i][1], {"spot": i})
	_obj(m, "fox_start", 28, 74, {})
	# The wood itself: thicker, with clearings, and thickest in the west
	p.scatter("oak", 7, 42, 34, 46, 16, 3, [T.DARKGRASS]); p.scatter("tree", 6, 32, 38, 58, 56, 3, [T.DARKGRASS])
	p.scatter("maple", 8, 44, 14, 20, 3, 3, [T.DARKGRASS]); p.scatter("yew", 7, 74, 16, 14, 2, 3, [T.DARKGRASS]); p.scatter("dead_tree", 20, 33, 16, 8, 4, 3, [T.DARKGRASS])
	p.dress(["fern", "fern", "mushrooms", "fern", "leaf_litter", "twig", "bush"], 5, 32, 38, 60, 230, [T.DARKGRASS], false, 0.8, 1.3)
	p.dress(["boulder", "stump_big", "stump_small", "boulder"], 7, 34, 34, 54, 22, [T.DARKGRASS], true, 0.45, 0.8)
	for a: Array in [["boar", 32, 77, 4], ["boar", 14, 80, 4], ["boar", 28, 86, 4], ["boar", 20, 90, 3], ["boar", 38, 88, 3], ["boar", 11, 90, 3], ["black_bear", 12, 54, 4], ["black_bear", 18, 44, 4], ["black_bear", 36, 47, 3], ["black_bear", 10, 36, 4], ["fox", 26, 82, 6], ["fox", 14, 76, 6]]: p.npc(a[0], a[1], a[2], a[3])
	p.put("signpost", 25.5, 59.5, 0, 1, 0, true)
	p.label("The Elder Hollow", 28, 42); p.label("Nettie's Clearing", 20, 73)
	p.area("The Elder Hollow", 22, 36, 12, 13); p.area("Nettie's Clearing", 8, 65, 20, 13)

# ---------------------------------------------------------------- Snibtown
static func _snibtown(m: MapData, p: Plot) -> void:
	var s := p.building(31, 20, 5, 5, [[31, 22, MapData.WW]], "wall", T.DARKWOOD, "#8a4a30")
	_house(s, "#8a5a3a", "thatch", "#b8352c", "#b8a878", "mail_pike")
	_put(p, [["wall_shelf", 34.0, 20.12, 0, 1.0, false], ["sacks", 35.4, 20.6], ["sacks", 35.4, 21.6, 30], ["table", 33.6, 24.4], ["basket", 35.5, 24.4]])
	p.npc("grubble", 33, 22, 1)
	p.npc("snib", 25, 21, 0)
	p.put("snib_throne", 25.5, 20.3, 0, 1, 0, true)
	p.obj("snib_totem", 27, 28, 0, {})
	p.npc("goblin_shaman", 20, 24, 3); p.npc("goblin_shaman", 29, 15, 2)
	p.obj("goblin_stall", 21, 29, 0, {}); m.taken[m.idx(22, 29)] = 1
	p.obj("framed_threat", 23, 20, 0, {})
	for l: Array in [[22, 19], [27, 18], [21, 27]]: _obj(m, "letterbox", l[0], l[1])
	_put(p, [["crate_stack", 30.5, 26.4], ["barrel_group", 18.4, 22.5], ["sacks", 24.5, 17.5], ["bench", 23.5, 24.6, 180], ["signpost", 32.5, 29.5, 20], ["cart", 33.5, 25.9, 10], ["cauldron", 21.5, 23.4]])
	m.block(33, 25, 1, 1)
	p.dress(["bone_bits", "pebbles", "twig", "bone_bits"], 16, 14, 18, 16, 40, [T.DIRT])
	p.label("Snibtown", 25, 27)
	p.area("Snibtown", 15, 13, 21, 19, "snib")

# ---------------------------------------------------------------- the pithead at Ironback
static func _pithead(m: MapData, p: Plot) -> void:
	p.path([[95, 30], [94, 24], [96, 18], [98, 16]], 2, T.DIRT); p.path([[94, 12], [98, 16], [103, 15]], 2, T.DIRT)
	p.blob(98, 15.5, 7, 4.2, T.DIRT, 0.12, T.ASH); p.blob(98, 15.5, 7, 4.2, T.DIRT, 0.12, T.ROCKY)
	p.obj("pithead_lift", LIFT.x, LIFT.y, 0, {})
	for j in 3: for i in 3: m.taken[m.idx(LIFT.x + i, LIFT.y + j)] = 1
	var o := p.building(90, 16, 5, 5, [[94, 18, MapData.E]], "stonewall", T.STONE, "#5a5a66")
	_house(o, "#6a6a72", "slate", "#c8982a", "#c8c0b0", "steel_pickaxe")
	_put(p, [["table", 91.6, 17.4], ["chair", 90.5, 17.5, -90], ["bookshelf", 93.5, 16.3], ["crate_stack", 90.5, 20.4], ["barrel", 91.6, 20.4], ["weapon_rack", 91.6, 16.12, 180, 1.0, false], ["rug", 92.6, 18.8, 90, 1.0, false]])
	p.npc("tilda", 92, 18, 1)
	var b := p.building(102, 10, 6, 5, [[103, 14, MapData.S]], "wall", T.WOOD, "#6a4a30")
	_house(b, "#7a5a3a", "thatch", "#4a3a2a", "#b8ac90")
	_put(p, [["bed", 104.5, 11.0], ["bed", 105.5, 11.0], ["bed", 106.5, 11.0], ["f_strongbox_1", 107.4, 13.4], ["table", 102.6, 10.6], ["rug", 104.5, 13.2, 0, 1.0, false]])
	var h := p.building(90, 10, 4, 4, [[93, 12, MapData.E]], "wall", T.WOOD, "#4a6a5a")
	_house(h, "#4f7060", "thatch", "#2f4a3a", "#c8bfa4", "tea_tin")
	_put(p, [["counter", 90.6, 11.5, 90], ["bench", 91.6, 13.4], ["barrel", 90.5, 10.6]])
	p.obj("tea_urn", 91, 10, 0, {})
	p.npc("miner_top", 95, 14, 3)
	for z in range(15, 21): p.put("mine_track", 98.5, z + 0.5)
	_put(p, [["mine_cart", 98.5, 17.6], ["ore_heap", 100.6, 19.5], ["ore_heap", 96.4, 20.4, 60, 0.8], ["lumber_pile", 101.0, 8.6 + 7.9, 0, 0.9, false], ["crate_stack", 95.6, 15.5], ["lamp_post", 95.5, 11.5], ["lamp_post", 101.4, 15.4], ["wheelbarrow", 94.5, 21.5, 30], ["barrel_group", 101.4, 13.4]])
	m.block(100, 16, 2, 1)
	for r: Array in [[93, 38], [95, 36], [92, 40], [94, 41], [97, 39]]: _obj(m, "rock_limestone", r[0], r[1])
	p.dress(["pebbles", "pebbles", "grass_tuft"], 88, 9, 20, 14, 40, [T.ASH, T.ROCKY, T.DIRT])
	p.label("The Pithead", 98, 13)
	p.area("The Pithead", 88, 7, 22, 15, "ironback")
	p.area("", 94, 10, 30, 30, "ironback")

# ---------------------------------------------------------------- the ogre hills
static func _hills(m: MapData, p: Plot) -> void:
	for h: Array in [[107, 45, 11, 7, 2.2], [115, 40, 7, 7, 1.8], [98, 46, 8, 7, 1.4]]: p.hill(h[0], h[1], h[2], h[3], h[4])
	for i in CARVED.size(): _obj(m, "carved_rock", CARVED[i][0], CARVED[i][1], {"rock": i})
	p.blob(113, 53, 6, 4, T.DIRT, 0.15, T.GRASS)
	p.obj("ogre_table", TABLE.x, TABLE.y, 0, {})
	for j in 2: for i in 3: m.taken[m.idx(TABLE.x + i, TABLE.y + j)] = 1
	p.npc("grumbold", 113, 51, 0)
	_obj(m, "grumbolds_pot", 116, 50, {}, 2, 2)
	_put(p, [["boulder", 113.5, 54.6, 0, 0.55], ["ore_heap", 110.5, 50.5, 0, 0.6], ["bone_bits", 111.0, 54.8, 30, 1.6, false], ["bone_bits", 115.6, 54.0, 90, 1.4, false]])
	for i in STARS.size(): _obj(m, "star_stone", STARS[i][0], STARS[i][1], {"star": i})
	p.dress(["boulder", "boulder", "standing_stone"], 96, 38, 22, 14, 12, [T.GRASS, T.ROCKY], true, 0.5, 0.9)
	p.obj("pie_cart", 96, 54, 0, {}); m.taken[m.idx(97, 54)] = 1
	p.npc("pickett", 96, 55, 1)
	p.put("bench", 99.5, 54.6, 0, 1, 0, true)
	_obj(m, "haulage_door", 90, 41, {"to": [0, 0], "end": 0}, 3, 1)
	_obj(m, "haulage_door", 94, 86, {"to": [0, 0], "end": 1}, 3, 1)
	var ends := m.objects.filter(func(o: Dictionary) -> bool: return o.id == "haulage_door")
	for i in 2: ends[i]["to"] = [ends[1 - i].x + 1, ends[1 - i].z + 1]
	p.label("The Ogre Hills", 108, 46)
	p.area("The Ogre Hills", 95, 38, 24, 14); p.area("Grumbold's Table", 106, 48, 13, 10)

# ---------------------------------------------------------------- Bandit Hollow
static func _hollow(m: MapData, p: Plot) -> void:
	var b := p.building(111, 86, 5, 5, [[111, 88, MapData.WW]], "wall", T.DARKWOOD, "#5a1f1f")
	_house(b, "#6a2a28", "thatch", "#8a1f1f", "#a89880", "vault_token")
	_put(p, [["table", 113.5, 86.6], ["chair", 114.5, 86.6, 90], ["barrel_group", 115.4, 87.6], ["rug", 113.0, 88.6, 90, 1.0, false], ["hat_pile", 112.5, 90.4], ["candle_stand", 111.5, 86.5]])
	p.npc("nan", 113, 88, 1)
	p.npc("colm", 111, 93, 0)
	p.put("washing_line", 112.0, 97.5, 0); m.block(110, 97, 1, 1); m.block(113, 97, 1, 1)
	_put(p, [["crate_stack", 100.5, 94.5], ["sacks", 105.5, 90.6], ["barrel_group", 101.4, 88.4], ["hat_pile", 110.4, 92.6], ["bench", 104.5, 95.4, 0], ["cart", 99.6, 97.2, 60], ["archery_target", 97.6, 91.5, 90], ["weapon_rack", 106.6, 99.4]])
	for a: Array in [[98, 88, 3], [109, 95, 3], [100, 99, 2], [106, 86, 3], [112, 100, 3], [97, 94, 3]]: p.npc("cutthroat", a[0], a[1], a[2])
	p.scatter("tree", 92, 82, 26, 5, 5, 3, [T.GRASS]); p.dress(["bush", "grass_tuft", "flowers"], 92, 82, 26, 26, 40, [T.GRASS])
	p.area("", 94, 84, 24, 22, "ironback")

# ---------------------------------------------------------------- the Rootcellar
static func _rootcellar(m: MapData) -> void:
	var c := m.cave("The Rootcellar", 66, 62, "roots", "rootdark")
	c.blob(33, 31, 31, 29, T.CAVE, 0.05); c.blob(33, 31, 26, 24, T.VOID, 0.03)
	c.blob(33, 31, 22, 20, T.CAVE, 0.05); c.blob(33, 31, 17, 15, T.VOID, 0.03)
	c.rect(32, 5, 3, 9, T.CAVE)
	c.rect(48, 28, 9, 6, T.VOID)
	for z: int in [24, 36]: c.rect(9, z, 4, 3, T.VOID); c.rect(16, z, 4, 3, T.VOID); c.rect(13, z, 3, 3, T.CAVE)
	c.blob(33, 31, 9.4, 8.3, T.CAVE, 0.03)
	c.rect(31, 38, 5, 9, T.CAVE)
	c.rect(28, 17, 10, 4, T.WOOD); c.rect(32, 21, 3, 3, T.CAVE)
	for b: Array in [[20, 53, 5, 2], [48, 9, 5, 2], [8, 22, 2, 5], [57, 40, 2, 5], [44, 46, 4, 2], [21, 14, 4, 2]]: c.blob(b[0], b[1], b[2], b[3], T.MOSS, 0.2, T.CAVE)
	for z in range(39, 46): for x in range(31, 36): c.obj("web_strand", x, z, 0, {"row": 45 - z, "col": x - 31})
	c.cave_walls("cavewall")
	m.obj("hollow_out", c.x0 + 33, c.z0 + 58, 0, {"to": [HOLLOW.x + 1, HOLLOW.y + 4]})
	for o in m.objects: if o.id == "elder_hollow": o["to"] = c.to(33, 57)
	for i in WEB_WALLS.size(): c.obj("web_wall_%d" % (i + 1), WEB_WALLS[i][0], WEB_WALLS[i][1])
	for b: Array in [[13, 31, 0], [23, 46, 0], [29, 48, 0], [42, 47, 0], [48, 40, 0], [15, 20, 0], [47, 19, 0], [51, 24, 0]]: c.obj("bundle", b[0], b[1], 0, {})
	c.obj("brood_nest", 33, 25, 0, {})
	c.npc("pim", 33, 19, 1); c.npc("pim_shop", 36, 56, 0)
	_put(c, [["bed", 28.6, 18.0], ["table", 36.5, 17.6], ["chair", 35.5, 17.6, 90], ["loom", 30.5, 17.5], ["rug", 33.0, 19.3, 90, 1.2, false], ["candle_stand", 37.4, 20.4], ["candle_stand", 28.5, 20.4], ["basket", 31.6, 17.5]])
	for a: Array in [[33, 54.6, 0], [10, 18.5, 60], [56.5, 20.5, -60], [8.5, 41.5, 130], [57.5, 41.5, 50], [33.5, 8.0, 0]]: c.put("root_arch", a[0], a[1], a[2])
	for a: Array in [[25.5, 57.4, 10], [43.5, 57.0, -10], [14.5, 50.5, 40], [51.5, 50.5, -40], [20.5, 7.4, 170], [45.5, 6.6, 190], [22.5, 24.5, 60], [43.6, 25.5, -60], [40.5, 49.6, 0]]: c.put("big_root", a[0], a[1], a[2])
	for a: Array in [[30.5, 58.4], [36.5, 58.6], [21.5, 55.4], [45.5, 54.6], [6.5, 47.0], [4.5, 31.5], [60.5, 30.5], [8.0, 15.5], [57.5, 15.0], [24.5, 5.4], [41.5, 5.4], [30.4, 12.5], [18.5, 14.5], [12.5, 30.4], [19.5, 45.5], [30.0, 49.6], [37.5, 47.4], [48.5, 43.5], [44.5, 14.0], [54.0, 23.5], [26.4, 27.0], [39.6, 27.0], [26.4, 35.0], [39.6, 35.0]]: c.put("glow_shroom", a[0], a[1], a[0] * 40, 1.0, 0.0, true)
	c.dress(["cobweb", "bone_bits", "cobweb", "mushrooms", "twig"], 1, 1, 64, 60, 90, [T.CAVE, T.MOSS])
	for a: Array in [["spiderling", 25, 56, 4], ["spiderling", 42, 56, 4], ["spiderling", 17, 53, 3], ["spiderling", 50, 53, 3], ["spider", 9, 45, 3], ["spider", 58, 44, 3], ["spider", 5, 33, 2], ["spider", 60, 32, 2], ["spiderling", 7, 24, 3], ["spiderling", 59, 22, 3], ["weaver", 12, 14, 3], ["weaver", 54, 13, 3], ["weaver", 27, 5, 3], ["weaver", 40, 5, 3],
		["weaver", 25, 13, 3], ["weaver", 41, 13, 3], ["weaver", 50, 20, 2], ["weaver", 14, 32, 2], ["husk", 14, 29, 2], ["husk", 21, 45, 2], ["husk", 27, 48, 2], ["husk", 41, 48, 2], ["husk", 47, 43, 2], ["husk", 52, 37, 2]]: c.npc(a[0], a[1], a[2], a[3])

# ---------------------------------------------------------------- Ironback Deep
static func _deep(m: MapData) -> void:
	var a := m.cave("Ironback Deep, level 1", 60, 42, "ironback", "minedark")
	a.blob(9, 20, 7, 6, T.CAVE, 0.06)
	for w: Array in [[[14, 20], [20, 20]], [[20, 20], [20, 11], [30, 11]], [[20, 20], [20, 29], [31, 29]], [[31, 29], [31, 21], [40, 21]], [[31, 29], [31, 36], [42, 36]], [[40, 21], [40, 11], [48, 11]], [[40, 21], [52, 21], [52, 27]]]: a.path(w, 3, T.CAVE)
	a.blob(31, 9, 5.5, 4, T.CAVE, 0.08); a.blob(43, 36, 5, 3.4, T.CAVE, 0.08); a.blob(52, 28, 4.6, 3.6, T.CAVE, 0.08); a.blob(51, 9, 6, 6, T.CAVE, 0.05)
	a.cave_walls()
	var b := m.cave("Ironback Deep, level 2", 52, 42, "ironback", "minedark")
	b.blob(9, 21, 7, 6, T.CAVE, 0.06); b.path([[14, 21], [22, 21]], 4, T.CAVE); b.blob(32, 21, 15, 14, T.CAVE, 0.07); b.blob(31, 20, 3.4, 3, T.VOID, 0.15); b.blob(41, 28, 2.4, 2.2, T.VOID, 0.1); b.blob(24, 29, 2, 1.6, T.VOID, 0.1); b.blob(38, 12, 3.4, 2.6, T.WATER, 0.12)
	b.cave_walls()
	var d := m.cave("Ironback Deep, level 3", 50, 40, "ironback", "minedark")
	d.blob(9, 20, 7, 6, T.CAVE, 0.06); d.path([[14, 20], [20, 20]], 4, T.CAVE); d.blob(29, 13, 13, 9, T.CAVE, 0.07); d.blob(33, 27, 13, 9, T.CAVE, 0.07); d.blob(33, 21, 9, 3.4, T.WATER, 0.1); d.rect(18, 18, 6, 6, T.CAVE); d.rect(40, 17, 3, 9, T.CAVE)
	d.cave_walls()
	var all := [a, b, d]
	for i in 3:
		var q: Plot = all[i]
		var z := 19 if i != 1 else 20
		q.obj("deep_lift", 4, z, 0, {"level": i + 1, "to": (all[i + 1] as Plot).to(5, 23 if i + 1 != 1 else 24) if i < 2 else [LIFT.x + 1, LIFT.y + 3]})
		q.put("mine_prop", 14.5, z + 1.5, 90); q.put("mine_cart", 10.5, z - 2.5, 40, 1, 0, true); q.put("crate_stack", 8.5, z + 5.0, 0, 1, 0, true)
		for x in range(8, 14): q.put("mine_track", x + 0.5, z + 1.5, 90)
		for t: Array in [[6.5, z - 3.5], [12.5, z + 5.0]]: q.put("torch", t[0], t[1], 0, 1, 0, true)
	for o in m.objects: if o.id == "pithead_lift": o["to"] = a.to(5, 23)
	# Level 1: three forks, and the club at the end
	for f: Array in [[19, 17, 0, 0, "n"], [19, 23, 0, 0, "s"], [30, 26, 0, 1, "n"], [30, 32, 0, 1, "s"], [39, 18, 0, 2, "n"], [43, 20, 1, 2, "e"]]: a.obj("tunnel_mouth", f[0], f[1], f[2], {"fork": f[3], "side": f[4]})
	for r: Array in [["copper", 4, 16], ["copper", 6, 15], ["tin", 12, 15], ["tin", 13, 25], ["iron", 24, 27], ["iron", 27, 31], ["iron", 35, 19], ["iron", 36, 23], ["coal", 27, 6], ["coal", 30, 5], ["coal", 34, 6], ["coal", 36, 10], ["silver", 33, 13], ["silver", 28, 13], ["iron", 40, 33], ["iron", 44, 33], ["coal", 47, 35], ["coal", 46, 39], ["gold", 49, 25], ["gold", 56, 28], ["coal", 53, 31], ["coal", 49, 30], ["silver", 56, 25]]: _rock(a, r)
	a.obj("card_table", 51, 9)
	a.npc("miner_1", 50, 8, 0); a.npc("miner_2", 53, 9, 0); a.npc("miner_3", 51, 11, 0)
	a.obj("canary_post", 54, 28)
	_put(a, [["bed", 47.5, 6.5], ["bed", 55.5, 12.5], ["barrel_group", 54.5, 5.5], ["bench", 48.5, 12.5, 90], ["sacks", 56.0, 8.0], ["torch", 51.5, 4.4], ["torch", 45.6, 12.6], ["torch", 18.6, 21.5], ["torch", 32.6, 27.6], ["torch", 38.6, 22.6], ["torch", 31.5, 5.0], ["torch", 42.5, 38.4]])
	for x in [24, 36]: a.put("mine_prop", x + 0.5, 29.5 if x == 24 else 21.5, 90)
	for n: Array in [[20, 13], [26, 10], [24, 29], [34, 21], [36, 36], [43, 35], [40, 14], [51, 22], [52, 27]]: a.npc("pit_mole", n[0], n[1], 3)
	# Level 2
	for r: Array in [["cobalt", 20, 13], ["cobalt", 24, 9], ["cobalt", 44, 16], ["cobalt", 45, 24], ["gem", 31, 7], ["gem", 42, 33], ["gem", 21, 30], ["coal", 28, 16], ["coal", 35, 24], ["coal", 28, 25], ["coal", 36, 33], ["coal", 30, 34], ["coal", 19, 25], ["gold", 34, 17], ["gold", 46, 20]]: _rock(b, r)
	for r: Array in [[25, 33], [27, 34], [24, 35 - 3], [39, 31]]: _rock(b, ["fine", r[0], r[1]], {"name": "Fine raw motestone"})
	_put(b, [["torch", 23.5, 18.4], ["torch", 32.5, 24.4], ["torch", 44.5, 29.4], ["torch", 28.5, 8.5], ["mine_cart", 26.5, 22.5, 60], ["ore_heap", 35.5, 28.5], ["glow_shroom", 34.4, 12.4], ["glow_shroom", 41.6, 9.6], ["stalagmite", 26.5, 12.5], ["stalagmite", 40.5, 19.5], ["stalagmite", 33.5, 31.5]])
	for n: Array in [[24, 16], [34, 9], [40, 22], [36, 28], [28, 30], [21, 21]]: b.npc("rock_biter", n[0], n[1], 3)
	b.npc("miner_top", 11, 24, 2)
	# Level 3
	for r: Array in [["verdite", 21, 8], ["verdite", 36, 6], ["verdite", 44, 30], ["verdite", 27, 34], ["cobalt", 30, 5], ["cobalt", 40, 34], ["cobalt", 25, 31], ["amber", 40, 11], ["amber", 34, 34], ["amber", 21, 14], ["coal", 25, 7], ["coal", 45, 26], ["coal", 22, 27], ["coal", 38, 8]]: _rock(d, r)
	_put(d, [["torch", 22.5, 17.5], ["torch", 32.5, 6.5], ["torch", 42.4, 21.5], ["torch", 30.5, 33.4], ["glow_shroom", 27.4, 17.4], ["glow_shroom", 37.6, 17.6], ["glow_shroom", 25.6, 24.4], ["glow_shroom", 38.4, 25.4], ["stalagmite", 33.5, 12.5], ["stalagmite", 36.5, 29.5], ["ore_heap", 20.5, 22.5]])
	for n: Array in [[27, 11], [36, 11], [30, 29], [39, 29]]: d.npc("rock_biter", n[0], n[1], 3)
	d.npc("golem", 32, 9, 3); d.npc("golem", 34, 30, 3)

static func _rock(p: Plot, r: Array, extra := {}) -> void:
	# Rocks stand in the nearest open spot beside a wall.
	for s in 6:
		for j in range(-s, s + 1): for i in range(-s, s + 1):
			var x: int = r[1] + i
			var z: int = r[2] + j
			if maxi(absi(i), absi(j)) != s or p.g(x, z) != T.CAVE: continue
			var k := p.m.idx(p.x0 + x, p.z0 + z)
			if p.m.taken[k] or p.m.blocked[k] or p.g(x, z + 1) == T.VOID and p.g(x + 1, z) == T.VOID: continue
			p.obj("rock_" + r[0], x, z, (x + z) % 4, extra)
			return

# ---------------------------------------------------------------- the vault
static func _vault(m: MapData) -> void:
	var v := m.cave("Red Nan's Vault", 11 + 4 * (ROOM_W + 1) + 1, 16, "ironback", "vaultdark")
	v.rect(1, 3, 8, 9, T.SLATE)
	for n in 4:
		var r := room(n)
		v.rect(r.position.x, r.position.y, r.size.x, r.size.y, [T.STONE, T.SLATE, T.DARKWOOD, T.BLUECARPET][n])
		if n > 0: v.rect(r.position.x - 1, 3 if n % 2 == 0 else 10, 1, 2, T.STONE)
	v.rect(9, 6, 2, 3, T.STONE)
	v.cave_walls("cavewall")
	v.obj("vault_door", 9, 6, 3, {})
	v.obj("vault_out", 2, 4, 0, {"to": [114, 88]})
	m.obj("vault_stairs", 114, 89, 0, {"to": v.to(2, 5)})
	m.taken[m.idx(114, 89)] = 1
	for t: Array in [[1.5, 11.4], [7.5, 3.5]]: v.put("torch", t[0], t[1], 0, 1, 0, true)
	_put(v, [["barrel_group", 1.6, 8.5], ["hat_pile", 6.4, 11.4], ["table", 5.5, 3.6]])
	for n in 4:
		var r := room(n)
		var x := r.position.x
		v.obj("strongbox", x + ROOM_W / 2, 2, 0, {"room": n})
		v.obj("rope_out", x + ROOM_W - 2, 2 if n % 2 == 0 else 12, 0, {"room": n})
		for c: Array in [[0.5, 2.5], [ROOM_W - 0.5, 12.5]]: v.put("torch", x + c[0], c[1], 0, 1, 0, true)
		for c: Array in [["crate_stack", 3, 5], ["barrel_group", 8, 9], ["crate_stack", 8, 5], ["barrel_group", 3, 9]]: v.put(c[0], x + c[1] + 0.5, c[2] + 0.5, 0, 1, 0, true)
	var b := m.cave("Nan's Back Room", 22, 20, "ironback", "vaultdark")
	b.rect(3, 3, 16, 14, T.DARKWOOD)
	b.rect(8, 7, 6, 6, T.CARPET)
	b.cave_walls("cavewall")
	b.obj("back_out", 3, 12, 1, {"to": v.to(4, 8)})
	for t: Array in [[3.5, 3.5], [18.5, 3.5], [3.5, 16.5], [18.5, 16.5]]: b.put("torch", t[0], t[1], 0, 1, 0, true)
	_put(b, [["hat_pile", 6.4, 3.5], ["throne", 11.0, 3.8, 0, 1.0], ["barrel_group", 15.5, 3.5], ["bed", 17.5, 4.2], ["table", 13.4, 3.5], ["chair", 14.4, 3.6, 90], ["crate_stack", 18.4, 10.5], ["bookshelf", 18.5, 7.5, -90], ["strongbox_open", 3.6, 8.5, 90], ["strongbox", 3.6, 9.6, 90], ["candle_stand", 8.6, 3.5], ["archery_target", 18.4, 13.5, -90],
		["weapon_rack", 9.6, 3.12, 180, 1.0, false], ["tapestry", 7.4, 3.12, 180, 1.0, false], ["painting", 14.0, 3.12, 0, 1.0, false], ["rug", 5.5, 12.5, 0, 1.0, false], ["washing_line", 14.5, 16.4, 0, 0.8]])
