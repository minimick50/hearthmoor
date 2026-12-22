extends RefCounted
## Pictures of the Verge for checking how it looks.

static func run(k: Pack, t: Node) -> void:
	for s: String in Game.xp: Game.xp[s] = float(DB.xp_for(80))
	Game.hp = 80
	for q in ["low_road", "verge_nearly", "verge_feet", "verge_king"]: Game.quests[q] = 100
	Game.quests_changed.emit()
	Game.world.refresh_conditions()
	var list := FileAccess.get_file_as_string("user://verge_shots.txt") if FileAccess.file_exists("user://verge_shots.txt") else ""
	for line: String in (list if list != "" else "harbour 14 81 -70 34 20;camp 30 60 20 38 16;top @Upstairs 28 24 30 40 20;falls 94 34 0 26 20;temple 100 98 0 22 24;bridge 61 60 60 32 18;hall !The_Under-temple 36 30 20 40 16;boss").split(";", false):
		var a := line.split(" ", false)
		if a[0] == "boss": await _boss(k, t); continue
		if a[0].begins_with("zoo"): await _zoo(k, t, a); continue
		if a[0] == "talk":
			t.go(k.at(30, 58).x, k.at(30, 58).y, 0, 42, 12)
			Game.quests["verge_king"] = 3
			Game.give("label_rubbing")
			Talk.start(t.main.world.npcs.filter(func(n: Npc) -> bool: return n.id == "orme")[0], "Talk-to")
			Game.hud.advance(0)
			await t.snap("talk", 0.6)
			Game.hud.close_windows()
			Game.hud.windows.open_quest("verge_king")
			await t.snap("journal", 0.4)
			Game.hud.close_windows()
			Game.quests["verge_king"] = 100
			k._pour(0, 5)
			await t.snap("cups", 0.4)
			Game.hud.close_windows()
			continue
		if a[0] == "map": Game.hud.windows.open_map("land"); await t.snap("map", 0.6); Game.hud.close_windows(); continue
		if a[0] == "air": await _air(k, t, a); continue
		var q := 1
		var at := Vector2i.ZERO
		if a[1] == "@world": at = Vector2i(int(a[2]), int(a[3])); q = 4
		elif a[1].begins_with("@") or a[1].begins_with("!"): at = k.inside(a[1].substr(1).replace("_", " "), int(a[2]), int(a[3])); q = 4
		else: at = k.at(int(a[1]), int(a[2])); q = 3
		t.go(at.x, at.y, float(a[q]), float(a[q + 1]), float(a[q + 2]))
		Game.world.finish_drawing()
		await t.snap(a[0], 1.0 if a.size() < q + 4 else float(a[q + 3]))
		print("SHOTS DONE with ", a[0], ": ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " draws, ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " triangles")

## A whole area from high up: air name x z w h
static func _air(k: Pack, t: Node, a: PackedStringArray) -> void:
	var w: World = Game.world
	var r := Rect2i(k.at(int(a[2]), int(a[3])), Vector2i(int(a[4]), int(a[5])))
	w.player.teleport(r.position + r.size / 2)
	w.set_process(false)
	for z in range(r.position.y, r.end.y + 16, 16): for x in range(r.position.x, r.end.x + 16, 16):
		var key := w.map.chunk_of(Vector2i(mini(x, 511), z))
		if not w._live.has(key): w._show_chunk(key)
	while not w._todo.is_empty(): w.stream(true)
	w.env.fog_enabled = false
	var cam := Camera3D.new()
	t.add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = maxf(r.size.y * 0.9, r.size.x * 0.5625) + 4.0
	cam.far = 400.0
	var mid := Vector3(r.position.x + r.size.x / 2.0, 0, r.position.y + r.size.y / 2.0)
	cam.position = mid + Vector3(0, 130, 95)
	cam.look_at(mid)
	cam.make_current()
	for c: Control in [Game.hud.chat, Game.hud.side, Game.hud.mini_root, Game.hud.overlay]: c.visible = false
	for node: Node3D in w._live.values():
		for b: Dictionary in node.get_meta("buildings", []):
			b.roof.visible = true
			for f: Node3D in b.floors: f.visible = true
	await t.snap(a[1], 0.5)
	cam.queue_free()
	t.main.cam.make_current()
	w.env.fog_enabled = true
	w.set_process(true)
	for c: Control in [Game.hud.chat, Game.hud.side, Game.hud.mini_root, Game.hud.overlay]: c.visible = true

## Monsters in a row on the temple square: zoo name name ...
static func _zoo(k: Pack, t: Node, a: PackedStringArray) -> void:
	var made: Array = []
	for i in range(1, a.size()):
		var n: Npc = Game.world._add_npc(a[i], k.inside("Upstairs", 28 + int((i - a.size() / 2.0) * 2.6), 23), 0)
		n.temp = true
		n.scripted = true
		n._facing = 0.35
		made.append(n)
	t.go(k.inside("Upstairs", 27, 25).x, k.inside("Upstairs", 27, 25).y, 0, 26, 10)
	Game.world._wake()
	await t.snap(a[0], 1.0)
	for n: Npc in made: Game.world.remove_npc(n)

static func _boss(k: Pack, t: Node) -> void:
	Game.quests["verge_winifred"] = 3
	Game.flags["verge_wet"] = 1
	Game.equip = {"weapon": {"id": "briar_blade", "qty": 1}, "body": {"id": "dapplehide_body", "qty": 1}, "legs": {"id": "dapplehide_chaps", "qty": 1}, "head": {"id": "plume_hat", "qty": 1}, "shield": {"id": "barkshell_shield", "qty": 1}, "cape": {"id": "glider_cape", "qty": 1}}
	Game.equip_changed.emit()
	var at: Vector2i = k.inside("The Pot", 15, 21)
	t.go(at.x, at.y, 0, 34, 16)
	Game.world.finish_drawing()
	for i in 60:
		Game.hp = 80
		await t.get_tree().create_timer(0.25).timeout
		if not Hazard.live.is_empty(): break
	await t.snap("boss", 0.3)
