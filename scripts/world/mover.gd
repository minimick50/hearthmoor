class_name Mover
extends Entity
## Something that walks. It moves tile by tick, and slides smoothly between tiles on screen.

## Null while it is too far away to be drawn.
var model: CharModel
var hp := 10
var max_hp := 10
var attack_cd := 0
var last_hit_tick := -100
var overhead := ""
var overhead_t := 0.0
## Where it is on the map, in tiles. `position` is the same place in the 3D world, which differs on upper floors.
var flat := Vector2.ZERO
## The shadow underneath, and where it was worked out for.
var shade: Transform3D
var shade_at := Vector2.INF
var shade_wide := 0.0
var _points: PackedVector2Array = []
var _p := 1.0
var _facing := 0.0
var face_target: Entity
var glide := false
## How many ticks one move takes, for things that are slower than people.
var pace := 1.0
var dying := false
var under_attack_by: Npc

func spot(t: Vector2i) -> Vector2: return Vector2(t.x + size.x / 2.0, t.y + size.y / 2.0)
func world_spot(t: Vector2i) -> Vector3:
	var s := spot(t)
	return Game.world.map.world_pos(s.x, s.y)

func place(t: Vector2i) -> void:
	tile = t
	flat = spot(t)
	_foot = 0
	position = Game.world.map.world_pos(flat.x, flat.y)
	_points = [flat]
	_p = 1.0
	glide = false

## How many footsteps of this move have been heard.
var _foot := 0

## Called with the tiles walked this tick.
func travel(steps: Array[Vector2i]) -> void:
	_points = [flat]
	for s in steps: _points.append(spot(s))
	tile = steps[-1]
	_p = 0.0
	_foot = 0
	if model:
		model.moving = true
		model.run = steps.size() > 1

func say(text: String, secs := 3.0) -> void:
	overhead = text
	overhead_t = secs

## Plays a movement once, or repeats one until told to stop. Does nothing while it is not drawn.
func play(anim: String, length := 0.6) -> void: if model: model.play(anim, length)
func loop(anim: String) -> void: if model: model.loop_anim = anim

func face(p: Vector3) -> void:
	var d := p - position
	if Vector2(d.x, d.z).length() > 0.05: _facing = atan2(d.x, d.z)

func _process(delta: float) -> void:
	if overhead_t > 0.0:
		overhead_t -= delta
		if overhead_t <= 0.0: overhead = ""
	if _p < 1.0 and _points.size() > 1:
		_p = minf(1.0, _p + delta / (DB.TICK * pace))
		var f := _p * (_points.size() - 1)
		var i := mini(int(f), _points.size() - 2)
		var way := _points[i + 1] - _points[i]
		if way.length() > 0.05: _facing = atan2(way.x, way.y)
		flat = _points[i].lerp(_points[i + 1], f - i)
		# One foot for each half tile, which is about the length of a stride.
		if self == Game.player and not glide and int(f * 2.0) >= _foot and _foot < (_points.size() - 1) * 2:
			_foot += 1
			Sfx.step(Game.world.map.g(int(flat.x), int(flat.y)), _points.size() > 2)
		if not glide: position = Game.world.map.world_pos(flat.x, flat.y)
	elif model:
		model.moving = false
		if is_instance_valid(face_target) and face_target.visible: face(face_target.center())
	if model: model.rotation.y = lerp_angle(model.rotation.y, _facing, minf(1.0, delta * 12.0))
