extends RefCounted
## The Rungs and the drill floor: something lights up, and you have to get to it in time. Also repairs for people in the towns.
const R := preload("res://scripts/content/trades/rows.gd")

static var g: Dictionary = {}

static func playing() -> bool: return not g.is_empty()
static func marks(o: WorldObject) -> bool: return o.id == "tr_post" or o.id.begins_with("tr_drill_")
static func _posts() -> Array: return Game.world.objects.filter(func(o: WorldObject) -> bool: return (o.id == "tr_post") if g.mode == "rungs" else o.id.begins_with("tr_drill_"))

static func start(mode: String) -> void:
	stop()
	g = {"mode": mode, "lit": null, "streak": 0, "miss": 0, "done": 0, "until": 0, "xp": 0.0, "at": Game.ticks}
	g.posts = _posts()
	Game.say("Touch the post that lights up. Three misses and it is over." if mode == "rungs" else "\"HIT WHAT I TELL YOU TO, WHEN I TELL YOU TO!\"", Color("#7f0000"))
	_next()

static func _next() -> void:
	_light(false)
	var p: Player = Game.player
	var l: Array = g.posts.filter(func(o: WorldObject) -> bool: return o != g.lit and (g.mode == "drill" or o.dist(p.tile) >= 4))
	var o: WorldObject = (l if not l.is_empty() else g.posts).pick_random()
	g.lit = o
	# Time to run there, and a little less to spare as the streak goes on.
	g.until = Game.ticks + (o.dist(p.tile) + 1) / 2 + maxi(4, 8 - int(g.streak) / 12) + (2 if not Game.running else 0)
	_light(true)
	if g.mode == "drill":
		var k := int(o.id.trim_prefix("tr_drill_"))
		for n in Game.world.npcs: if n.id == "tr_serjeant" and n.awake: n.say(R.DRILLS[k][1], 2.0)
		Game.say(R.DRILLS[k][1], Color("#7f0000"))

static func _light(on: bool) -> void:
	if not is_instance_valid(g.get("lit")): return
	var o: WorldObject = g.lit
	if o.id == "tr_post": o.set_model("tr_post_on" if on else "tr_post_off")
	for m: Variant in g.get("glow", []): if is_instance_valid(m): m.queue_free()
	g.glow = []
	if not on or DisplayServer.get_name() == "headless": return
	for d: Vector2i in [Vector2i(0, 1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1)]:
		var mi := MeshInstance3D.new()
		var q := PlaneMesh.new()
		q.size = Vector2(0.9, 0.9)
		mi.mesh = q
		mi.material_override = Models.see_through(Color("#ffe060"), 0.6)
		Game.world.effects.add_child(mi)
		mi.position = Game.world.map.world_pos(o.tile.x + d.x + 0.5, o.tile.y + d.y + 0.5) + Vector3(0, 0.05, 0)
		g.glow.append(mi)

static func touch(o: WorldObject) -> void:
	var mode := "rungs" if o.id == "tr_post" else "drill"
	if not playing() or g.mode != mode: start(mode); return
	if o != g.lit: Game.say("Not that one."); return
	g.streak += 1
	g.done += 1
	var k := 1.0 + minf(int(g.streak), 50) * 0.008
	var p: Player = Game.player
	Sfx.play("bell" if mode == "rungs" else "hit", 0.5)
	if mode == "rungs":
		var xp := (2.0 + Game.lvl("agility") * 0.5) * k
		g.xp += xp
		Game.add_xp("agility", xp)
		Game.note("post")
		Game.energy = maxf(0.0, Game.energy - 0.3)
		if int(g.streak) in [10, 20, 40, 80]: Game.note("rungs", str(int(g.streak))); Game.say("%d in a row." % g.streak, Color("#7f0000"))
	else:
		var i := int(o.id.trim_prefix("tr_drill_"))
		var skill: String = R.DRILLS[i][0]
		var xp := (2.0 + Game.lvl(skill) * 0.34) * k
		g.xp += xp
		p.play(["stab", "slash", "block", "bow", "cast"][i], 0.6)
		Game.add_xp(skill, xp)
		Game.add_xp("hitpoints", xp * 0.33)
		Game.note("drill", skill)
	if int(g.streak) > int(Game.flags.get("tr_best_" + mode, 0)): Game.flags["tr_best_" + mode] = int(g.streak)
	_next()

static func tick(inside: bool) -> void:
	if not playing(): return
	if not inside: stop(); return
	if Game.ticks <= int(g.until): return
	g.miss += 1
	g.streak = 0
	if g.miss >= 3: Game.say("That is three. You touched %d, for %s XP. Touch any one to go again." % [g.done, Ui.commas(int(g.xp))] if g.mode == "rungs" else "\"FALL OUT!\" You hit %d, for %s XP." % [g.done, Ui.commas(int(g.xp))]); stop(); return
	Game.say("Too slow." if g.mode == "rungs" else "\"TOO SLOW! MY GRANDMOTHER IS QUICKER, AND SHE'S A STATUE!\"")
	_next()

static func stop() -> void:
	if playing(): _light(false)
	g = {}

# ---------------------------------------------------------------- repairs
static func job() -> Dictionary: return Game.flags.get("tr_job", {})
static func wood() -> String:
	var w := "normal_plank"
	for q: Array in R.WOODS: if Game.lvl("construction") >= int(q[0]): w = q[1]
	return w
static func planks() -> int: return 2 + Game.lvl("construction") / 40

static func refresh(o: WorldObject) -> void:
	var j := job()
	var b: Array = R.BROKEN[int(o.data.k)]
	var bad: bool = not j.is_empty() and int(j.town) == int(o.data.town) and int(o.data.k) in (j.left as Array).map(func(v: Variant) -> int: return int(v))
	o.set_model(b[1] if bad else b[0])
	o.def.name = ("Broken " if bad else "") + (b[2] if bad else String(b[2]).capitalize())
	var opts: Array = ["Mend", "Look-at"] if bad else ["Look-at"]
	if o.def.options != opts: o.def.options = opts

static func visited(town: String) -> bool: return town == "Hearthmoor" or Game.record.get("visit", {}).has(town)

static func new_job() -> void:
	var l := range(R.TOWNS.size()).filter(func(i: int) -> bool: return visited(R.TOWNS[i][0]) and i != int(Game.flags.get("tr_job_last", -1)))
	if l.is_empty(): l = [0]
	var i: int = l.pick_random()
	Game.flags["tr_job"] = {"town": i, "left": [0, 1, 2], "wood": wood(), "n": planks()}
	Game.flags["tr_job_last"] = i
	Game.say("Job: mend three things in %s. Each wants %d x %s and 4 nails. Bring a hammer and a saw." % [R.TOWNS[i][0], planks(), DB.item_name(wood()).to_lower()], Color("#7f0000"))
	refresh_all()

static func refresh_all() -> void: for o in Game.world.objects: if o.id == "tr_mend": refresh(o)

static func mend(o: WorldObject) -> void:
	var j := job()
	if j.is_empty(): return
	for q: String in ["hammer", "saw"]: if not Game.has_tool(q): Game.say("You need a %s for this." % q); return
	if not Game.has(j.wood, int(j.n)) or not Game.has("nails", 4): Game.say("You need %d x %s and 4 nails." % [j.n, DB.item_name(j.wood).to_lower()]); return
	var p: Player = Game.player
	p.face_target = o
	p.model.hold("hammer", "")
	p.start("smith", 5, func() -> bool:
		if not Game.has(j.wood, int(j.n)) or not Game.has("nails", 4) or job().is_empty(): return Actions._end_gather()
		if Knacks.lucky("construction"): Game.say("%s: you did not need the wood after all." % Knacks.ROWS.construction[0])
		else: Game.remove_item(j.wood, int(j.n)); Game.remove_item("nails", 4)
		j.left = (j.left as Array).filter(func(v: Variant) -> bool: return int(v) != int(o.data.k))
		Game.flags["tr_job"] = j
		Game.add_xp("construction", House.xp_of({j.wood: int(j.n)}) * 1.6 + 12.0)
		Game.note("mend", R.BROKEN[int(o.data.k)][2])
		Sfx.play("smith")
		refresh(o)
		if j.left.is_empty(): _paid(j)
		else: Game.say("As good as new. It was never very good when it was new. %d to go." % j.left.size())
		return Actions._end_gather())

static func _paid(j: Dictionary) -> void:
	Game.flags.erase("tr_job")
	Game.flags["tr_jobs"] = int(Game.flags.get("tr_jobs", 0)) + 1
	var lv := Game.lvl("construction")
	Game.add_xp("construction", House.xp_of({j.wood: int(j.n)}) * 1.5)
	Game.give("coins", 100 + lv * 60)
	Game.flags["tr_chits"] = int(Game.flags.get("tr_chits", 0)) + 2 + lv / 30
	Game.say("That is the job done. Somebody presses money on you, and tells you about the roof.", Color("#7f0000"))
	Sfx.jingle("task_done")
	Game.hud.choose("There is always another job.", ["Give me the next one.", "That will do for now."], func(i: int) -> void: if i == 0: new_job())
