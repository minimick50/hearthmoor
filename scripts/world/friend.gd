class_name Friend
extends Mover
## Somebody else who is really playing, in the same room as you. They are drawn where their own game says that they are. They fight the same creatures as
## you (see Company), do not stand in anybody's way, and cannot touch anything of yours.

var number := 0
var called := ""
## Which version of the game they are playing, as one number. 0 is one from before they said.
var version := 0
var rank := 1
## True once they have said how healthy they are.
var told_hp := false
var gear: Dictionary = {}
var look: Dictionary = {}
## Walks that have come in and have not been walked yet, one for each tick.
var todo: Array = []
var held: Array = ["", ""]
var doing := ""
var boat: Array = []
var hull: MeshInstance3D
var _from := Vector2.ZERO
var _to := Vector2.ZERO
var _heading := 0.0
var _k := 1.0
var _t := 0.0

func enter(n: int, name_: String, renown: int, at: Vector2i) -> void:
	number = n
	kind = "friend"
	id = "friend"
	called = name_
	rank = renown
	def = {"name": name_}
	pick_height = 1.85
	visible = false
	Game.world.surface.add_child(self)
	_put(at)

func leave() -> void: queue_free()
func display_name() -> String: return called
func options() -> Array:
	var o: Array = []
	if Company.together():
		if hp < max_hp and Company.food() >= 0: o.append("Feed")
		if Spar.foe == number: return ["Attack", "Give-in"]
		o.append("Give")
		if Company.far(self): o.append("Catch-up")
		elif dist(Game.player.tile) <= 8: o.append("Spar")
	return o + ["Follow", "Wave at", "Listen to" if Together.one.hushed.has(called) else "Hush"]
func examine() -> String: return "%s, renown %d. That's a real person." % [called, rank]
func aboard() -> bool: return not boat.is_empty()

func _put(t: Vector2i) -> void:
	var l: Node3D = Game.world.depths if Game.world._realm(t) else Game.world.surface
	if get_parent() != l: reparent(l, false)
	place(t)

func wear(g: Dictionary, l: Dictionary) -> void:
	gear = g
	look = l
	_dress()

func _dress() -> void:
	if model == null: return
	model.wear(gear, look)
	model.hold(held[0], held[1])

## News of them. The parts have been through the service, and are looked at again here.
func hear(m: Dictionary) -> void:
	if m.get("b") is Array: _sail(m.b)
	var at := Together.clean_tile(m.get("at"))
	if at.x >= 0 and not aboard(): todo = [[at]]
	if m.get("m") is Array:
		var steps: Array[Vector2i] = []
		for q: Variant in (m.m as Array).slice(0, 4):
			var t := Together.clean_tile(q)
			if t.x >= 0: steps.append(t)
		if not steps.is_empty(): todo.append(steps)
	if m.get("w") is Array and (m.w as Array).size() == 2:
		held = (m.w as Array).map(func(w: Variant) -> String: return w if w is String and DB.items.has(w) else "")
		if model != null: model.hold(held[0], held[1])
	if m.get("l") is String and (m.l == "" or People.anims.has(m.l)):
		doing = m.l
		if model != null: model.loop_anim = doing
	if m.get("a") is String and model != null: model.play(m.a if m.a == "attack" or People.anims.has(m.a) else "use")
	if m.has("f"): _facing = deg_to_rad(Together._int(m.f, 0))

func emote(a: String) -> void: if model != null: model.play(a, 2.4 if a == "dance" else 1.6)

func tick() -> void:
	if not aboard() and not todo.is_empty():
		# Usually one walk for each tick. If they have piled up, some of the way is skipped.
		if todo.size() > 4: _put(todo[-2][-1]); todo = [todo[-1]]
		var s: Array = todo.pop_front()
		var by: Vector2i = (s[0] as Vector2i) - tile
		if maxi(absi(by.x), absi(by.y)) == 1 and Game.world._realm(s[-1]) == Game.world._realm(tile):
			var steps: Array[Vector2i] = []
			steps.assign(s)
			travel(steps)
		elif s[-1] != tile: _put(s[-1])
	var w: World = Game.world
	var near := Vector2(tile).distance_to(Vector2(Game.player.tile)) < 45.0 and w._realm(tile) == w._realm(Game.player.tile)
	visible = near and (aboard() or w.same_floor(tile, Game.player.tile) or w.map.lift(tile) == Vector3.ZERO)
	if near and model == null:
		model = CharModel.new()
		add_child(model)
		model.setup("human")
		_dress()
		model.loop_anim = doing
	elif not near and model != null: model.queue_free(); model = null

# ---------------------------------------------------------------- at sea
func _sail(b: Array) -> void:
	if b.size() != 5:
		boat = []
		if hull != null: hull.queue_free(); hull = null
		if model != null: model.position = Vector3.ZERO; model.rotation = Vector3.ZERO
		return
	var kind_ := clampi(Together._int(b[0], 1), 1, Sea.HULLS.size() - 1)
	var sail := clampi(Together._int(b[1], 1), 1, Sea.SAILS.size() - 1)
	var to := Vector2(clampf(Together._int(b[2], 0) / 10.0, 1.0, MapData.W - 1.0), clampf(Together._int(b[3], 0) / 10.0, 1.0, MapData.SURFACE_H - 1.0))
	var new_ := boat.is_empty()
	if new_ or boat[0] != kind_ or boat[1] != sail:
		if hull == null: hull = MeshInstance3D.new(); add_child(hull)
		hull.mesh = Models.prop(Sea.HULLS[kind_].model)
		for i in hull.mesh.get_surface_count():
			var mt := hull.mesh.surface_get_material(i)
			if mt != null and mt.resource_name == "sail": hull.set_surface_override_material(i, Models.tinted(Color(Sea.SAILS[sail].col)))
	if new_: _put(Vector2i(to)); _heading = deg_to_rad(Together._int(b[4], 0))
	_from = to if new_ or to.distance_to(_to) > 12.0 else _from.lerp(_to, _k)
	_to = to
	_k = 0.0
	tile = Vector2i(to)
	todo.clear()
	boat = [kind_, sail, deg_to_rad(Together._int(b[4], 0))]

func _process(delta: float) -> void:
	if not aboard(): super(delta); return
	if overhead_t > 0.0:
		overhead_t -= delta
		if overhead_t <= 0.0: overhead = ""
	_t += delta
	_k = minf(1.0, _k + delta / DB.TICK)
	_heading = lerp_angle(_heading, boat[2], minf(1.0, delta * 2.6))
	flat = _from.lerp(_to, _k)
	position = Vector3(flat.x, -0.42 + sin(_t * 1.3) * 0.05, flat.y)
	hull.rotation = Vector3(sin(_t * 0.9) * 0.018, _heading, sin(_t * 1.1) * 0.03)
	if model == null: return
	var h: Dictionary = Sea.HULLS[boat[0]]
	model.moving = false
	model.position = Vector3(0, h.deck, 0) + Vector3(sin(_heading), 0, cos(_heading)) * -float(h.at)
	model.rotation.y = _heading
