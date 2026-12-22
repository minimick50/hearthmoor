extends RefCounted
const Map := preload("map.gd")

static func _go(t: Node, x: int, z: int, yaw := 0.0, pitch := 42.0, zoom := 15.0) -> void: t.go(Map.AT.x + x, Map.AT.y + z, yaw, pitch, zoom)

static func zone(n: String) -> Vector2i:
	for z in Game.world.map.zones: if z.name == n: return z.rect.position
	return Vector2i.ZERO

static func run(_k: Pack, t: Node) -> void:
	for s in DB.SKILLS: Game.xp[s] = float(DB.xp_for(90))
	Game.hp = Game.max_hp()
	Game.quests["low_road"] = 100
	Game.world.refresh_conditions()
	await many(_k, t)

static func many(k: Pack, t: Node) -> void:
	for q in ["pressure", "suitor", "bell", "kettle"]: Game.quests[q] = 100
	Game.flags["brenna"] = 2
	Game.flags["tor_lift"] = 1
	k.started()
	Game.quests_changed.emit()
	_go(t, 51, 56, 0, 22, 24); await t.snap("0_south", 3.0)
	_go(t, 16, 52, -75, 24, 20); await t.snap("1_arrive", 2.5)
	_go(t, 37, 54, 0, 48, 13); await t.snap("2_baths", 2.0)
	_go(t, 73, 45, 30, 32, 18); await t.snap("3_east", 2.0)
	Game.inv.fill(null)
	Game.give("steel_bar", 10); Game.give("coal", 5)
	_go(t, 51, 35, 0, 40, 13); k.call("pour_metal", "steel"); await t.snap("4_pour", 6.0)
	k.call("shut_panel")
	t.go(72, 43, 0, 40, 10); await t.snap("5_home", 2.0)
	var u := zone("The Old Works")
	t.go(u.x + 40, u.y + 33, 0, 48, 16); await t.snap("6_deep", 2.0)
	for r in ["clinker_helm", "clinker_platebody", "clinker_platelegs", "clinker_shield", "clinker_maul", "spring_gloves", "stoker_hood", "hound_treads", "ring_slag", "sprocket", "clinker_core", "boiler_plate", "poached_perch", "stout", "bath_salts", "love_letters", "hops", "limestone", "slag_salt", "steel_boots", "cobalt_boots", "verdite_boots"]: Game.give(r)
	for r in ["clinker_helm", "clinker_platebody", "clinker_platelegs", "clinker_shield"]: Game.equip[DB.items[r].equip.slot] = {"id": r, "qty": 1}
	Game.equip["weapon"] = {"id": "tollhammer", "qty": 1}
	Game.equip_changed.emit()
	t.go(33 + Map.AT.x, 58 + Map.AT.y, 20, 25, 6)
	_go(t, 53, 38, 160, 20, 6); await t.snap("7_gear", 1.5)
