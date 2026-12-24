extends RefCounted
## The whole of Number Thirteen, played at each size by somebody who knows what they are doing, and then everything that can go wrong.
const R := preload("res://scripts/content/night/rows.gd")

static func run(t: Node, k: Pack) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	t.check(w.map.zones.any(func(z: Dictionary) -> bool: return z.name == R.ZONE), "the house is on the map, if you know where to look")
	var door: WorldObject = t.obj("n13_door")
	t.near(door)
	t.check(door.beside(p.tile), "somebody can stand on the step")
	var every := [["hallway", "pantry", "library", "cellar", "gallery"], ["twins", "boiler", "glasshouse", "hallway", "library"], ["cellar", "gallery", "twins", "pantry", "boiler"]]
	for size: int in 3:
		_dress(t, [42, 66, 92][size])
		var seen := {}
		k.enter(size, every[size])
		t.check(k.here() and k.r.team.size() == 3 and k.step == 0, "through the door, with three others")
		var way := w.find_path(p.tile, k.room(0) + Vector2i(3, 6))
		t.check(way.is_empty() or way[-1].x < k.org().x + 16, "the first door is shut")
		var began := Game.ticks
		var meals := 0
		var spent := {}
		for i in 3600:
			if k.r.is_empty() or k.r.won: break
			var kind: String = k.kind()
			if kind != "": spent[kind] = int(spent.get(kind, 0)) + 1
			if Game.hp < Game.max_hp() * 0.4: Game.hp = Game.max_hp(); meals += 1
			_play(t, k)
			t.ticks(1)
		t.check(not k.r.is_empty() and k.r.won, "%s: all the way through" % R.TIERS[size][0])
		if k.r.is_empty() or not k.r.won: print("      stuck in ", k.status(), " at ", p.tile - k.org(), " ", spent); k.leave(); continue
		print("    %-16s at combat %d: %s, %d points, %d falls, %d refills, %s" % [R.TIERS[size][0], Game.combat_level(), k.clock(int((Game.ticks - began) * 0.6)), k.r.points, k.r.falls, meals, spent])
		t.check(k.r.points > 500, "and %d points" % k.r.points)
		t.ticks(4)
		var chest: WorldObject = null
		for o: WorldObject in w.objects: if o.id == "n13_chest": chest = o
		t.check(chest != null and not w.path_to_entity(p.tile, chest).is_empty() or chest.beside(p.tile), "the lost property can be reached")
		k.act(chest, "Open")
		t.check(k.r.is_empty() and not k.here() and k.step == 99 and Game.record.has("n13"), "home again, with something under one arm")
		t.check(not w.npcs.any(func(n: Npc) -> bool: return n.id.begins_with("n13_") and n.id != "n13_pym") and not Game.has("n13_dinner") and not Game.has("n13_tray"), "and nothing of hers")
		t.check(not w.objects.any(func(o: WorldObject) -> bool: return o.id in ["n13_stove", "n13_plant", "n13_frame", "n13_word", "n13_chest", "n13_pipe"]), "the rooms are put away")
	# Falling over, three times and then a fourth
	_dress(t, 42)
	Game.give("coins", 500)
	k.enter(0, every[0])
	t.ticks(16)
	p.teleport(k.room(0) + Vector2i(2, 5))
	t.ticks(2)
	for i in 3:
		Game.hp = 1
		p.hurt(50)
		t.ticks(12)
		t.check(k.here() and Game.hp > 1 and not p.dying and Game.count("coins") == 500, "fall %d costs nothing but points" % (i + 1))
	Game.hp = 1
	p.hurt(50)
	t.ticks(12)
	t.check(not k.here() and k.r.is_empty() and Game.count("coins") == 500 and Game.hp > 1, "after four they carry you out")
	# Somebody lies down, and gets up for a biscuit
	k.enter(0, every[0])
	Game.give("bread", 2)
	k.r.team[0].down = 60
	k.npc_act(k.r.team[0].n, "Feed")
	t.check(int(k.r.team[0].down) == 0 and Game.count("bread") == 1, "a slice of bread, at the right moment")
	# Teleporting away ends it. Waking up inside, after a save, puts you on the step.
	p.teleport(Vector2i(63, 65))
	t.ticks(2)
	t.check(k.r.is_empty() and k.step == 99, "leaving any other way ends it as well")
	p.teleport(k.org() + Vector2i(6, 8))
	Game.give("n13_tray")
	k.started()
	t.check(not k.here() and not Game.has("n13_tray"), "nobody is left inside after a save")
	_friends(t, k)
	# The wrong word, the wrong plant, and making a noise
	k.enter(0, ["library", "glasshouse", "hallway", "boiler", "cellar"])
	t.ticks(16)
	p.teleport(k.room(0) + Vector2i(2, 5))
	t.ticks(2)
	Game.hp = Game.max_hp()
	k._say_word((int(k.r.order[0]) + 1) % 4)
	t.check(Game.hp <= Game.max_hp() and k.r.said.is_empty(), "the wrong word starts it again")
	k.leave()
	for i in 80: k.loot(2, 1200)
	t.check(R.KEEP.any(func(i: String) -> bool: return Game.owns(i)), "there are things worth keeping in there")
	await t.talk("n13_pym", {"What do we": 1})
	k.npc_act(t.npc("n13_pym"), "Best-times")
	t.check("small hours" in t.log_lines[-1], "Mr. Pym remembers")
	t.fresh()

static func _dress(t: Node, lv: int) -> void:
	t.fresh(lv)
	var tier: String = "cobalt" if lv < 60 else ("verdite" if lv < 80 else "sunsteel")
	for g: String in ["helm", "platebody", "platelegs", "shield", "sword"]:
		Game.add_item(tier + "_" + g)
		Actions.item_action(t.slot(tier + "_" + g), "Wield" if g in ["shield", "sword"] else "Wear")
	Game.add_item("steel_pickaxe")

static func _of(k: Pack, id: String) -> Array: return k.r.things.filter(func(o: Variant) -> bool: return is_instance_valid(o) and (o as WorldObject).id == id)

## One beat of somebody who has read the instructions.
static func _play(_t: Node, k: Pack) -> void:
	var p: Player = Game.player
	Game.energy = 100.0
	if p.dying or p.busy > 0 or p.stunned > 0: return
	var bad := {}
	for h: Dictionary in Hazard.live: for q: Vector2i in h.tiles: bad[q] = true
	if bad.has(p.tile):
		var best := p.tile
		var gap := 99
		for q in Hazard.around(p.tile, 5): if not bad.has(q) and maxi(absi(q.x - p.tile.x), absi(q.y - p.tile.y)) < gap and not Game.world.find_path(p.tile, q).is_empty(): best = q; gap = maxi(absi(q.x - p.tile.x), absi(q.y - p.tile.y))
		if best != p.tile: p.walk_to(best)
		return
	if k.kind() == "" or k.r.solved: return
	if not k.r.get("in", false):
		if p.path.is_empty(): p.walk_to(k.room(int(k.r.i)) + Vector2i(1, 5) if int(k.r.i) < 5 else k.org() + R.HALL.position + Vector2i(1, 6))
		return
	if not p.activity.is_null() or not p.path.is_empty() and p.target == null: return
	match k.kind():
		"hallway", "twins", "cellar", "lady":
			if int(k.r.quiet) > 0: p.stop(); return
			if p.target is Npc and not (p.target as Npc).dead and p.fighting: return
			var foe: Npc = null
			for m: Variant in k.r.mobs: if is_instance_valid(m) and (foe == null or m.dist(p.tile) < foe.dist(p.tile)): foe = m
			if foe != null and p.target != foe: p.interact(foe, "Attack")
		"pantry":
			if Game.count("n13_dish") >= 4 or Game.has("n13_dish") and not Game.has("n13_tray"): _go(p, _of(k, "n13_table")[0], "Serve")
			elif Game.has("n13_tray"): _go(p, _of(k, "n13_stove")[0], "Cook")
			else: _go(p, _of(k, "n13_larder")[0], "Take-trays")
		"boiler":
			var leak := _of(k, "n13_pipe").filter(func(o: WorldObject) -> bool: return o.data.get("burst", false))
			if leak.size() > 1 or not leak.is_empty() and not Game.has("n13_lump"): _go(p, leak[0], "Mend")
			elif Game.count("n13_lump") >= 6: _go(p, _of(k, "n13_boiler")[0], "Stoke")
			else: _go(p, _of(k, "n13_coal")[0], "Mine")
		"glasshouse":
			for o: WorldObject in _of(k, "n13_plant"): if int(o.data.need) >= 0: _go(p, o, ["Water", "Feed", "Prune"][int(o.data.need)]); return
		"gallery":
			var l := _of(k, "n13_frame")
			if not l.is_empty(): _go(p, l[0], "Lift")
		"library":
			var want := int(k.r.order[k.r.said.size()])
			for o: WorldObject in _of(k, "n13_word"): if int(o.data.k) == want: _go(p, o, "Say")
static func _go(p: Player, o: WorldObject, opt: String) -> void: if p.target != o: p.interact(o, opt)

static func shots(t: Node, k: Pack) -> void:
	var part := OS.get_environment("PART")
	Game.hp = 99
	for s: String in DB.SKILLS: Game.xp[s] = float(DB.xp_for(90))
	for i in Game.folk.size(): Game.folk[i].gear = Crowd.outfit(Game.folk[i])
	if part == "door":
		var h: Vector2i = k.home()
		t.go(h.x, h.y + 1, 0, 36, 10)
		await t.snap("n_door", 1.5)
	var kinds: Array = {"a": ["hallway", "pantry", "library", "cellar", "gallery"], "b": ["twins", "boiler", "glasshouse", "hallway", "library"], "c": ["glasshouse"]}.get(part, ["hallway", "pantry", "library", "cellar", "gallery"])
	k.enter(1, kinds)
	if part == "door": await t.snap("n_lobby", 4.0)
	for i in (kinds.size() if part != "door" else 0):
		k.r.i = i - 1
		k._next()
		var c: Vector2i = k.room(i)
		t.go(c.x + 5, c.y + 6, 0, 46, 15)
		await t.snap("n_" + kinds[i], 4.0)
	if part == "door":
		k.r.i = 4
		k._next()
		t.go(k.org().x + 104, k.org().y + 10, 0, 44, 15)
		await t.snap("n_lady", 7.0)


## The same house with somebody else in it. What the other game would say is said here for it.
static func _friends(t: Node, k: Pack) -> void:
	var one := Together.one
	var tell := func(m: Dictionary) -> void: one.hear(JSON.parse_string(JSON.stringify(m)))
	var says := func(what: String, v: Array, id := 2) -> void: tell.call({"t": "w", "id": id, "e": [["x", "night", what] + v + [0, 0, 0, 0].slice(v.size())]})
	var sent := func(what: String) -> Array: return Company._out.filter(func(e: Array) -> bool: return e[0] == "x" and e[2] == what).map(func(e: Array) -> Array: return e.slice(3))
	var p: Player = Game.player
	var was: bool = t.main.playing
	t.main.playing = true
	_dress(t, 66)
	one.state = "in"; one.code = "MVR234"
	var pal := {"id": 2, "name": "Tamsin", "rank": 60, "at": [63, 66]}
	tell.call({"t": "you", "id": 1, "co": 1, "who": [pal]})
	var f: Friend = Game.world.friends[0]
	# Yours, with them in it.
	Company._out.clear()
	k.enter(0, ["pantry", "library", "glasshouse", "hallway", "gallery"])
	t.check(k.ours() and sent.call("open").size() == 1 and int(k.r.wait) == 50 and k.r.team.size() == 3, "friends are asked, and have time to answer")
	t.check(k._unpack(int(sent.call("open")[0][1])) == k.r.rooms, "and know which rooms")
	says.call("join", [7]); t.check(k.r.party.is_empty(), "somebody else's party is not yours")
	says.call("join", [1]); t.check(k.r.party.has(2) and k.r.team.size() == 2, "a friend takes the place of one of the three")
	f.place(k.org() + Vector2i(6, 9))
	says.call("now", []); t.ticks(2); t.check(int(k.r.i) == 0, "and need not wait")
	f.place(k.room(0) + Vector2i(3, 5)); t.ticks(1); t.check(k.r["in"] and k.r.things.size() > 3, "whoever goes in first, the room is set out")
	Company._out.clear(); says.call("work", [30, 0]); t.check(k.r.work >= 3.0, "their dishes count (%s)" % k.r.work); says.call("work", [500, 4]); t.check(k.r.work < 10.0, "but not the ones for another room")
	says.call("work", [600, 0]); t.check(k.r.solved and sent.call("done").size() == 1 and Game.count("n13_dinner") == 3, "and between you it is done")
	t.ticks(8); f.place(k.room(1) + Vector2i(3, 5)); t.ticks(1); Company._out.clear(); k._tell_room(); t.check(sent.call("page").size() >= 1 and k._undigits(int(sent.call("page")[-1][0]), int(sent.call("page")[-1][1])) == k.r.order, "they know the words too")
	k._say_word(int(k.r.order[0])); says.call("word", [int(k.r.order[0]), 1]); t.check(k.r.said.size() == 1 or int(k.r.order[0]) == int(k.r.order[1]), "the same word from two people at once is one word")
	while not k.r.solved: Game.ticks += 9; says.call("word", [int(k.r.order[k.r.said.size()]), 1])
	t.ticks(8); f.place(k.room(2) + Vector2i(3, 5)); t.ticks(2); var plant: WorldObject = k._nth("n13_plant", 4); Company._out.clear(); says.call("plant", [4, 9, 2]); t.check(int(plant.data.need) == -1, "a plant that they have seen to is well")
	# They go home. The house is still yours.
	says.call("left", []); t.check(k.r.party.is_empty() and k.ours() and not k.r.is_empty(), "somebody going home does not end it")
	k.leave(); tell.call({"t": "out", "id": 2})
	# Theirs, with you in it.
	pal.id = 1; one._forget()
	tell.call({"t": "you", "id": 2, "co": 1, "who": [pal]}); f = Game.world.friends[0]
	says.call("open", [0, k._pack(["boiler", "gallery", "library", "twins", "cellar"]), 1], 1); t.check(not k._offered().is_empty(), "an invitation")
	Company._out.clear(); k.ask(); t.check(not k.r.is_empty() and not k.ours() and sent.call("join").size() == 1 and k.here(), "you go in with them")
	f.place(k.org() + Vector2i(6, 9)); says.call("at", [1, 200, 30, 0], 1); f.place(k.room(0) + Vector2i(3, 5)); t.ticks(2)
	t.check(int(k.r.i) == 0 and k.r["in"] and k._nth("n13_pipe", 1) != null and k.r.mobs.is_empty(), "their room is set out here as well")
	says.call("pipe", [1, 1, 0], 1); t.check(k._nth("n13_pipe", 1).data.burst, "the same pipe bursts"); Company._out.clear(); k._work(14.0); t.check(sent.call("work") == [[140, 0, 0, 0]], "your coal goes to them")
	var pts := int(k.r.points); says.call("done", [180, 0, 0], 1); t.check(k.r.solved and int(k.r.points) == pts + 180, "and you both get the points")
	says.call("at", [2, 0, 60, 0], 1); f.place(k.room(1) + Vector2i(3, 5)); t.ticks(2); var many := _of(k, "n13_frame").size(); says.call("frame", [0, 0, 1], 1); t.check(int(k.r.i) == 1 and _of(k, "n13_frame").size() == many - 1, "a picture they have lifted is off your wall")
	for v: Array in [["at", [9999, -5, -5, 99]], ["pipe", [77, 1, 1]], ["page", [-1, 99, 1]], ["said", [55, 9, 1]], ["with", [-3]], ["frame", [99, 0, 1]], ["work", [99999, 1]], ["nonsense", [1, 2, 3, 4]]]: says.call(v[0], v[1], 1)
	t.ticks(2); t.check(not k.r.is_empty() and int(k.r.i) <= 5, "nonsense does no harm")
	# They fall off the network, and it is yours.
	k.r.i = 1; k.r.solved = false; tell.call({"t": "out", "id": 1}); t.ticks(3)
	t.check(not k.r.is_empty() and k.ours() and k.r.party.is_empty(), "when they are gone it is your house")
	p.teleport(k.room(1) + Vector2i(3, 5)); t.ticks(2); t.check(k.r["in"] and _of(k, "n13_frame").size() > 0, "and the room begins again")
	k.leave()
	# They win while you are in it.
	tell.call({"t": "you", "id": 2, "co": 1, "who": [pal]}); f = Game.world.friends[0]; says.call("open", [1, 12345, 1], 1); k._join(); var wins := int(Game.flags.get("n13_wins", 0)); says.call("won", [400], 1)
	t.check(k.r.won and int(Game.flags.n13_wins) == wins + 1 and _of(k, "n13_chest").size() == 1, "their win is yours, and so is a chest"); t.ticks(2)
	says.call("left", [], 1); t.ticks(2); t.check(not k.r.is_empty() and k.here(), "and you can still open it when they have gone"); k.act(_of(k, "n13_chest")[0], "Open"); t.check(k.r.is_empty(), "and go home")
	tell.call({"t": "out", "id": 1}); one.state = "off"; one._drop(); t.main.playing = was
