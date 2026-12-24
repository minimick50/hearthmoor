class_name Boat
extends Entity
## The player's boat. It steers in straight lines over open water, moving a little every tick.

var at := Vector2.ZERO
var was := Vector2.ZERO
var way: Array[Vector2] = []
var heading := 0.0
var turn := 0.0
var step_t := 1.0
var reach := 0.0
var goal := Callable()
var goal_at := Vector2.ZERO
var gust_in := 12
var gust := 0
var boost := 0
var trip := 0.0
var race := ""
var race_next := 0
var race_ticks := 0
var t := 0.0
var hull_mi := MeshInstance3D.new()
var hook_mi := MeshInstance3D.new()
var marker := MeshInstance3D.new()

func setup() -> void:
	kind = "boat"
	id = "boat"
	def = {"name": "Your boat", "examine": "She's yours, every splinter.", "far": 5}
	pick_height = 2.6
	add_child(hull_mi)
	add_child(hook_mi)
	hook_mi.mesh = Models.prop("boat_hook")
	var sm := TorusMesh.new()
	sm.inner_radius = 1.0; sm.outer_radius = 1.4; sm.rings = 12; sm.ring_segments = 4
	marker.mesh = sm
	marker.material_override = Models.tinted(Color("#ffe04a"), true)
	marker.visible = false
	rebuild()
	moor()

func display_name() -> String: return String(Sailing.hull().name)
func options() -> Array: return ["Board"] if not Game.aboard else []
func active() -> bool: return visible and not Game.aboard
func pick_box() -> AABB: return AABB(position - Vector3(1.2, 0.2, 1.8), Vector3(2.4, pick_height, 3.6))
func center() -> Vector3: return position

## Shows the hull, sail and hook the player owns.
func rebuild() -> void:
	var h := Sailing.hull()
	hull_mi.mesh = Models.prop(h.model)
	for i in hull_mi.mesh.get_surface_count():
		var m := hull_mi.mesh.surface_get_material(i)
		if m != null and m.resource_name == "sail": hull_mi.set_surface_override_material(i, Models.tinted(Color(Sea.SAILS[int(Game.boat.sail)].col)))
	hook_mi.visible = int(Game.boat.hook) > 0
	hook_mi.position = Vector3(h.hook[0], h.deck, -float(h.hook[1]))
	hook_mi.rotation.y = PI

## Puts the boat at its port and clears everything it was doing.
func moor() -> void:
	visible = Sailing.owned()
	end_race("")
	way.clear()
	goal = Callable()
	gust = 0
	boost = 0
	trip = 0.0
	tile = Sailing.berth(Game.boat.port)
	at = Vector2(tile) + Vector2(0.5, 0.5)
	was = at
	step_t = 1.0
	heading = PI
	turn = PI
	_place(1.0)

func launch() -> void:
	gust_in = randi_range(8, 16)
	Game.world.open_sea()

# ---------------------------------------------------------------- setting a course
func course(to: Vector2i, within := 0.0, then := Callable()) -> void:
	way.clear()
	goal = then
	reach = within
	goal_at = Vector2(to) + Vector2(0.5, 0.5)
	if goal.is_valid() and at.distance_to(goal_at) <= reach: _arrive(); return
	var pts := Game.world.sea_path(tile, to)
	if pts.is_empty(): goal = Callable(); return
	# Skip every point that can be passed in a straight line.
	var from := at
	var i := 0
	while i < pts.size():
		var j := pts.size() - 1
		while j > i and not Game.world.sea_clear(from, Vector2(pts[j]) + Vector2(0.5, 0.5)): j -= 1
		from = Vector2(pts[j]) + Vector2(0.5, 0.5)
		way.append(from)
		i = j + 1

func halt() -> void:
	way.clear()
	goal = Callable()

func _arrive() -> void:
	var fn := goal
	halt()
	if fn.is_valid(): fn.call()

func speed() -> float: return Sailing.speed() * (1.5 if boost > 0 else 1.0)

func tick() -> void:
	was = at
	step_t = 0.0
	if not way.is_empty():
		var left := speed()
		while left > 0.0 and not way.is_empty():
			var d := at.distance_to(way[0])
			if d > 0.01: turn = atan2(way[0].x - at.x, way[0].y - at.y)
			var s := minf(d, left)
			at = at.move_toward(way[0], s)
			left -= s
			trip += s
			if d <= s + 0.001: way.pop_front()
			if goal.is_valid() and at.distance_to(goal_at) <= reach: break
		if trip > 15.0: Game.event("sail")
		_wind()
	tile = Vector2i(at.floor())
	Game.player.tile = tile
	if boost > 0: boost -= 1
	if race != "": _race()
	if goal.is_valid() and at.distance_to(goal_at) <= reach: _arrive()
	elif way.is_empty() and goal.is_valid():
		halt()
		Game.say("You can't get any closer.")
	if DisplayServer.get_name() == "headless": _place(1.0)

func _wind() -> void:
	if gust > 0:
		gust -= 1
		if gust == 0: gust_in = randi_range(14, 26)
	else:
		gust_in -= 1
		if gust_in <= 0:
			gust = 9
			Sfx.play("wind", 0.7)

## Trims the sails while a gust is blowing: bonus XP and a burst of speed.
func trim() -> void:
	if gust <= 0: Game.say("There's no wind to catch yet. Wait for a gust."); return
	gust = 0
	gust_in = randi_range(14, 26)
	boost = 15
	Game.player.model.play("climb", 0.8)
	Sfx.play("jump", 0.6)
	Game.add_xp("sailing", 7.0 + Game.lvl("sailing") * 1.6)
	Game.say("You trim the sails and catch the wind.")

# ---------------------------------------------------------------- races
func start_race(id_: String) -> void:
	var r: Dictionary = Sea.RACES[id_]
	if not Actions.need("sailing", r.level, "race here"): return
	race = id_
	race_next = 0
	race_ticks = 0
	_mark()
	Sfx.play("bell")
	Game.say("%s! Pass close to each of the %d buoys in order. The ring shows the next one." % [r.name, r.buoys.size()], Color("#000080"))

func _mark() -> void:
	var b: Array = Sea.RACES[race].buoys[race_next]
	marker.position = Vector3(b[0] + 0.5, 1.9, b[1] + 0.5)
	marker.visible = true

func race_time() -> float: return race_ticks * DB.TICK

func _race() -> void:
	race_ticks += 1
	var r: Dictionary = Sea.RACES[race]
	var b: Array = r.buoys[race_next]
	# Check the whole stretch sailed this tick, so a fast boat cannot skip past.
	var p := Geometry2D.get_closest_point_to_segment(Vector2(b[0] + 0.5, b[1] + 0.5), was, at)
	if p.distance_to(Vector2(b[0] + 0.5, b[1] + 0.5)) <= 5.0:
		race_next += 1
		Sfx.play("bell", 0.6)
		if race_next < r.buoys.size(): _mark(); return
		var medal := 3
		for i in 3: if race_time() <= float(r.times[i]): medal = i; break
		var id_ := race
		var secs := race_time()
		end_race("")
		if medal == 3:
			Game.add_xp("sailing", float(r.xp[2]) * 0.5)
			Game.say("You finish in %.1f seconds. You need %d for a bronze medal." % [secs, r.times[2]], Color("#7f0000"))
			return
		Game.note("race", id_)
		# The full prize once for each medal, and a fifth of it after that.
		var pay: int = int(r.coins[medal]) if medal < int(Game.boat.medals.get(id_, 9)) else int(r.coins[medal]) / 5
		Game.boat.medals[id_] = mini(medal, int(Game.boat.medals.get(id_, 9)))
		Game.add_xp("sailing", r.xp[medal])
		Game.bank_add("coins", pay)
		Sfx.play("quest", 0.6)
		Game.say("%s medal! You finish in %.1f seconds. %s coins have been put in Left Luggage." % [["Gold", "Silver", "Bronze"][medal], secs, Ui.commas(pay)], Color("#7f0000"))
	elif race_time() > float(r.times[2]) * 3.0: end_race("The race is over. You ran out of time.")

func end_race(msg: String) -> void:
	race = ""
	marker.visible = false
	if msg != "": Game.say(msg)

# ---------------------------------------------------------------- drawing
func _place(k: float) -> void:
	var p := was.lerp(at, k)
	position = Vector3(p.x, -0.42 + sin(t * 1.3) * 0.05, p.y)
	if Game.aboard: carry()

## Keeps the player standing at the helm.
func carry() -> void:
	var h := Sailing.hull()
	var pl: Player = Game.player
	pl.tile = tile
	pl.flat = at
	pl._p = 1.0
	pl.model.moving = false
	pl.position = position + Vector3(0, h.deck, 0) + Vector3(sin(heading), 0, cos(heading)) * -float(h.at)
	pl._facing = heading

func _process(delta: float) -> void:
	if not visible: return
	t += delta
	step_t = minf(1.0, step_t + delta / DB.TICK)
	heading = lerp_angle(heading, turn, minf(1.0, delta * 2.6))
	rotation = Vector3(sin(t * 0.9) * 0.018, heading, sin(t * 1.1) * 0.03 + clampf(angle_difference(heading, turn), -0.5, 0.5) * 0.16)
	marker.rotation.y += delta
	_place(step_t)
