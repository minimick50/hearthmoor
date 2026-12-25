extends "res://tests/run_tests.gd"
## Furniture that has a front, and stands with it against a wall.
const FRONT := ["bookshelf", "file_shelf", "drawers", "cupboard", "f_wardrobe_1", "painting", "fc_dresser", "jar_shelf", "lockers", "tally_rack", "sands_potshelf", "sands_ledgers", "rm_goods", "rm_herbs", "rm_hides", "f_bookcase_1", "f_larder_1", "f_fireplace_1", "f_fireplace_2", "f_bookcase_2", "f_larder_2", "boot_case", "stove_lit", "stove_cold", "f_stove_1", "votive_rack", "clerk_desk", "wall_shelf", "f_clock_1", "la_armchair", "fc_sofa", "sands_divan", "range", "hat_pile", "weapon_rack", "f_sink_1", "f_strongbox_1", "ll_rack", "name_shelf", "pit_rack", "f_tools_1", "piano", "tapestry", "banner", "notice_board"]
func run() -> void:
	w = main.world; var m := w.map; var bad := {}; var all := {}
	for model: String in ["ab_column", "ruin_head", "junk_heap", "file_shelf", "painting", "jar_shelf"]: print("SIZE %s %s" % [model, Models.prop(model).get_aabb()])
	for key: int in m.chunks: for model: String in m.chunks[key]:
		if not model in FRONT: continue
		var a: PackedFloat32Array = m.chunks[key][model]
		for i in range(0, a.size(), 5):
			var t := Vector2i(floori(a[i]), floori(a[i + 2])); var f := Vector3(0, 0, 1).rotated(Vector3.UP, a[i + 3])
			var d := Vector2i(roundi(f.x), roundi(f.z)); if d.x != 0 and d.y != 0: continue
			var side := func(v: Vector2i) -> bool: return m.inside(t.x, t.y) and (m.walls[m.idx(t.x, t.y)] & {Vector2i(0, -1): MapData.N, Vector2i(0, 1): MapData.S, Vector2i(1, 0): MapData.E, Vector2i(-1, 0): MapData.WW}[v]) != 0
			all[model] = all.get(model, 0) + 1
			if side.call(d) and not side.call(-d):
				if not bad.has(model): bad[model] = []
				bad[model].append([snappedf(a[i], 0.1), snappedf(a[i + 2], 0.1), roundi(rad_to_deg(a[i + 3]))])
	for k: String in bad: print("BAD %s %d of %d: %s" % [k, bad[k].size(), all[k], bad[k]])
	for k: String in all: if not bad.has(k): print("FINE %s %d" % [k, all[k]])
	# Things downstairs that are taller than the room, and come up through the floor above.
	for z: Dictionary in m.zones:
		if z.kind != "up" or z.level != 1: continue
		for key: int in m.chunks: for model: String in m.chunks[key]:
			if model.begins_with("wall") or model.begins_with("roof") or model in ["tower_top"]: continue
			var a: PackedFloat32Array = m.chunks[key][model]
			for i in range(0, a.size(), 5):
				if not Rect2(z.base).grow(-0.3).has_point(Vector2(a[i], a[i + 2])): continue
				var top := a[i + 1] + Models.prop(model).get_aabb().end.y * a[i + 4] - m.height(z.base.get_center().x, z.base.get_center().y)
				if top > MapData.STOREY + 0.03: print("TALL %s %.2f at (%.1f, %.1f) %s" % [model, top, a[i], a[i + 2], z.base])
	get_tree().quit()
