extends RefCounted
## Contraband from the Cove: double pay, and a customs boat that sets out after you.
## Game.flags.contraband = {to, coins, xp}.

static var _node: MeshInstance3D
static var _at := Vector2.ZERO
static var _way: Array[Vector2i] = []
static var _wait := 0

static func cargo() -> Dictionary: return Game.flags.get("contraband", {})
static func chased() -> bool: return _node != null
static func reset() -> void: _gone(); _wait = 0

static func offer(t: Talk) -> void:
	if not cargo().is_empty(): await t.npc("You've still got the last lot. It's for %s. It isn't getting any more legal." % Sea.PORTS[cargo().to].name); return
	if not Sailing.owned() or Game.boat.port != "coconut": await t.npc("You'll want your boat tied up at Coconut Key first. I'm not carrying it."); return
	var to: Array = Sea.PORTS.keys().filter(func(q: String) -> bool: return q != "coconut" and Game.lvl("sailing") >= int(Sea.PORTS[q].level))
	var dest: String = to.pick_random()
	var pay := Sailing.pay("coconut", dest)
	var k := 2.5 if int(Game.flags.get("bess_friend", 0)) == 1 else 2.0
	await t.npc("A crate for %s. %s coins. It's heavy, and it isn't cheese. If a customs boat comes, don't stop to chat." % [Sea.PORTS[dest].name, Ui.commas(int(pay[1] * k))])
	if await t.ask(["Load it up.", "What cheese?"]) != 0: return
	Game.flags["contraband"] = {"to": dest, "coins": int(pay[1] * k), "xp": pay[0] * 1.5}
	Sfx.play("pickup")
	Game.say("The crate goes under a blanket on your boat. Sail straight to %s. If you dawdle, they will catch you." % Sea.PORTS[dest].name, Color("#7f0000"))

static func tick() -> void:
	var c := cargo()
	if c.is_empty():
		if _node != null: _gone()
		return
	if not Game.aboard:
		_gone()
		_wait = 0
		if Game.boat.port == c.to: _paid(c)
		return
	var b: Boat = Game.world.boat
	if _node == null:
		_wait += 1
		if _wait < 8 or b.at.distance_to(Vector2(Sailing.berth(Game.boat.port))) < 14.0 or b.way.is_empty(): return
		var back := (b.at - b.way[0]).normalized() * 17.0
		_spawn(Vector2(Game.world._open_near(Vector2i(b.at + back))) + Vector2(0.5, 0.5))
		return
	# A little slower than you at full sail, so only somebody who stops or turns back is caught.
	if Game.ticks % 3 == 0 or _way.is_empty(): _way = Game.world.sea_path(Vector2i(_at.floor()), b.tile)
	var left := Sailing.speed() * 0.94
	while left > 0.0 and not _way.is_empty():
		var to := Vector2(_way[0]) + Vector2(0.5, 0.5)
		var d := minf(_at.distance_to(to), left)
		if _at.distance_to(to) > 0.01: _node.rotation.y = atan2(to.x - _at.x, to.y - _at.y)
		_at = _at.move_toward(to, d)
		left -= maxf(d, 0.001)
		if _at.distance_to(to) < 0.01: _way.pop_front()
	_move()
	var gap := _at.distance_to(b.at)
	if gap < 2.4: _caught(c)
	elif Game.ticks % 14 == 0 and gap < 9.0: Game.say(["\"Heave to! We only want to look at it!\"", "\"Is that cheese?\"", "\"There is a form!\""].pick_random())

static func _spawn(at: Vector2) -> void:
	_at = at
	_way.clear()
	_node = MeshInstance3D.new()
	_node.mesh = Models.prop("boat_cutter")
	for i in _node.mesh.get_surface_count():
		var m := _node.mesh.surface_get_material(i)
		if m != null and m.resource_name == "sail": _node.set_surface_override_material(i, Models.tinted(Color("#2a3f7a")))
	Game.world.surface.add_child(_node)
	_node.position = Vector3(at.x, -0.42, at.y)
	Sfx.play("bell")
	Game.say("A blue sail comes up behind you. Customs! Do not stop, and trim your sails when the wind blows.", Color("#7f0000"))

static func _move() -> void:
	var to := Vector3(_at.x, -0.42, _at.y)
	if DisplayServer.get_name() == "headless": _node.position = to; return
	_node.create_tween().tween_property(_node, "position", to, DB.TICK)

static func _caught(c: Dictionary) -> void:
	Game.flags.erase("contraband")
	var fine := mini(Game.count("coins"), int(c.coins) / 4)
	if fine > 0: Game.remove_item("coins", fine)
	Game.world.boat.halt()
	_gone()
	Game.say("The customs boat comes alongside. They take the crate, and a fine of %s coins. They were quite nice about it." % Ui.commas(fine), Color("#7f0000"))

static func _paid(c: Dictionary) -> void:
	Game.flags.erase("contraband")
	Game.give("coins", int(c.coins))
	Game.add_xp("sailing", float(c.xp))
	Game.event("port")
	Game.note("port", "contraband")
	Sfx.play("coins")
	Game.say("Somebody you do not see takes the crate off your boat, and leaves %s coins in its place." % Ui.commas(int(c.coins)), Color("#7f0000"))

static func _gone() -> void:
	if is_instance_valid(_node): _node.queue_free()
	_node = null
	_way.clear()
