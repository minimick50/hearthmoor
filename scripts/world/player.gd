class_name Player
extends Mover
## The player character: walking, using things, and repeating actions such as chopping.

var path: Array[Vector2i] = []
var target: Entity
var option := ""
var use_slot := -1
var spell := ""
var fighting := false
var activity := Callable()
var act_delay := 0
var act_timer := 0
var stunned := 0
var busy := 0
var eat_cd := 0
var _ran := false
## The adventurer or the friend that the player is following.
var trail: Mover

func setup() -> void:
	kind = "player"
	id = "player"
	def = {"name": Game.player_name}
	model = CharModel.new()
	add_child(model)
	model.setup("human")
	refresh_gear()
	Game.equip_changed.connect(refresh_gear)

func refresh_gear() -> void: model.wear(Game.equip, Game.look)
func center() -> Vector3: return position

# ------------------------------------------------------------ commands
func stop() -> void:
	target = null
	option = ""
	use_slot = -1
	spell = ""
	fighting = false
	face_target = null
	path.clear()
	trail = null
	stop_activity()

func stop_activity() -> void:
	activity = Callable()
	model.loop_anim = ""

## Where you asked to go, or what you asked to do, while your hands were full. It's done as soon as they aren't.
var _next: Array = []

func walk_to(t: Vector2i) -> void:
	if dying: return
	_next = [Game.ticks, t] if busy > 0 else []
	if busy > 0: return
	if Game.aboard: Sailing.sail_to(t); return
	stop()
	path = Game.world.find_path(tile, t)

func interact(e: Entity, opt: String, slot := -1, spell_id := "") -> void:
	if dying: return
	_next = [Game.ticks, e, opt, slot, spell_id, _in_slot(slot)] if busy > 0 else []
	if busy > 0: return
	if Game.aboard: Sailing.interact(e, opt, slot); return
	stop()
	target = e
	option = opt
	use_slot = slot
	spell = spell_id
	if in_reach(): path.clear()
	else: _repath()

func _in_slot(slot: int) -> String: return Game.inv[slot].id if slot >= 0 and slot < Game.inv.size() and Game.inv[slot] != null else ""

## What was asked a moment ago, unless it was long ago, or a long way away by now.
func _get_on() -> void:
	var a := _next
	_next = []
	if Game.ticks - int(a[0]) > 12: return
	if a.size() == 2:
		if maxi(absi(tile.x - a[1].x), absi(tile.y - a[1].y)) <= 40: walk_to(a[1])
	elif is_instance_valid(a[1]) and (a[1] as Entity).active() and a[1].dist(tile) <= 40 and _in_slot(a[3]) == a[5]: interact(a[1], a[2], a[3], a[4])

func _repath() -> void: path = Game.world.path_to_entity(tile, target, int(target.def.get("far", 1)))

## Repeats `fn` every `delay` ticks until it returns false.
func start(anim: String, delay: int, fn: Callable, first := -1) -> void:
	activity = fn
	act_delay = delay
	act_timer = delay if first < 0 else first
	model.loop_anim = anim

## A quick hop out of the way and back again. The tile stays the same.
func sidestep() -> void:
	if model == null or DisplayServer.get_name() == "headless": return
	var side := model.transform.basis.x.normalized() * (0.75 if randf() < 0.5 else -0.75)
	var tw := model.create_tween()
	tw.tween_property(model, "position", side + Vector3(0, 0.18, 0), 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(model, "position", side, 0.10)
	tw.tween_interval(0.25)
	tw.tween_property(model, "position", Vector3.ZERO, 0.22).set_trans(Tween.TRANS_SINE)

func attack_range() -> int:
	if spell != "" or Game.autocast != "": return 9
	var w := Game.weapon()
	if w.has("range"): return int(w.range) + int(Sets.effect("far"))
	return 1

func in_reach() -> bool:
	if target.kind == "item": return tile == target.tile or (target.beside(tile) and Game.world.is_blocked(target.tile))
	if option in ["Attack", "Cast"]:
		var r := attack_range()
		if target is Friend: return target.dist(tile) <= r and (r > 1 or target.dist(tile) == 0 or target.beside(tile)) and Game.world.clear_line(tile, target.tile)
		if r > 1: return target.dist(tile) <= r and target.dist(tile) > 0 and Game.world.clear_line(tile, (target as Npc).center_tile())
		return target.beside(tile) and not Game.world.wall_between(tile, target)
	if target.def.get("free", false) and target.dist(tile) == 0: return true
	var far: int = target.def.get("far", 1)
	if far > 1: return target.dist(tile) <= far
	if target is Npc: return target.dist(tile) <= 2 and target.dist(tile) > 0 and (Game.world.clear_line(tile, (target as Npc).center_tile()) or target.id in ["banker", "trader"] or (target.size.x > 1 and target.beside(tile) and not Game.world.wall_between(tile, target)))
	return target.beside(tile) and not Game.world.wall_between(tile, target)

# ------------------------------------------------------------ ticking
## Ticks in a row of doing nothing at all.
var idle_ticks := 0
func tick() -> void:
	_ran = false
	idle_ticks = idle_ticks + 1 if target == null and path.is_empty() and not activity.is_valid() and busy <= 0 and under_attack_by == null else 0
	# Waiting for somebody shy is done sitting down.
	if idle_ticks >= Hunter.STILL and idle_ticks % 3 == 2 and model.loop_anim == "" and Hunter.waiting(tile): model.loop_anim = "sit"
	if attack_cd > 0: attack_cd -= 1
	if eat_cd > 0: eat_cd -= 1
	if busy > 0: busy -= 1; return
	if dying: return
	if not _next.is_empty(): _get_on()
	if stunned > 0:
		stunned -= 1
		if stunned == 0: model.loop_anim = ""
		return
	if under_attack_by != null and (under_attack_by.dead or under_attack_by.target == null): under_attack_by = null
	if target != null and (not is_instance_valid(target) or not target.active() or (target is Npc and (target as Npc).dead)): stop()
	if target != null:
		if in_reach():
			path.clear()
			face_target = target
			_act()
			_regen()
			return
		if (target is Npc or target is Friend) and (path.is_empty() or Game.ticks % 2 == 0): _repath()
		if path.is_empty():
			Game.say("There's no way to that from here.")
			stop()
	if trail != null and path.is_empty():
		if not is_instance_valid(trail) or not trail.visible: trail = null
		elif trail.dist(tile) > 1: path = Game.world.find_path(tile, trail.tile)
		else: face_target = trail
	if not path.is_empty():
		_step()
		if target != null and is_instance_valid(target) and in_reach():
			path.clear()
			if fighting or option == "Attack": pass
	elif activity.is_valid():
		act_timer -= 1
		if act_timer <= 0:
			act_timer = act_delay
			var fn := activity
			if not fn.call() and activity == fn: stop_activity(); face_target = null
	_regen()

func _regen() -> void:
	if _ran: return
	Game.energy = minf(100.0, Game.energy + (0.25 + Game.lvl("agility") / 120.0) * (1.25 if Goals.claimed("vale", "easy") else 1.0) * Knacks.more("firemaking") * Weather.help("breath"))

func _step() -> void:
	var steps: Array[Vector2i] = []
	var n := 2 if Game.running and Game.energy >= 1.0 else 1
	while n > 0 and not path.is_empty():
		steps.append(path.pop_front())
		n -= 1
	travel(steps)
	_ran = steps.size() == 2
	if not steps.is_empty(): Vows.stepped(_ran)
	if _ran:
		if not (Hearth.has("lamps") and Hearth.in_town(tile)): Game.energy = maxf(0.0, Game.energy - 0.65 * Knacks.less("agility"))
		if Game.energy < 1.0: Game.running = false; Game.stats_changed.emit()

func _act() -> void:
	if option == "Attack" or option == "Cast":
		if target is Friend:
			if not Spar.strike(self, target): stop()
			return
		if attack_cd > 0: return
		fighting = true
		var n := target as Npc
		var once := spell
		if not Combat.player_attack(self, n, once): stop()
		elif once != "":
			spell = ""
			if Game.auto_retaliate and Game.autocast == "" and attack_range() > 1: option = "Attack"
			elif Game.autocast == "": stop()
		return
	var e := target
	var o := option
	var slot := use_slot
	target = null
	option = ""
	use_slot = -1
	if slot >= 0: Actions.use_on(e, slot)
	else: Actions.perform(e, o)

# ------------------------------------------------------------ damage
func hurt(n: int, from: Npc = null) -> void:
	if dying: return
	if from != null and n > 0 and Knacks.lucky("defence"): n = 0
	if from != null: n = Sets.softer(n)
	n = mini(n, Game.hp)
	Game.hp -= n
	last_hit_tick = Game.ticks
	Game.world.hitsplat(self, n)
	Sfx.play("hurt" if n > 0 else "block", 0.6)
	if from != null:
		under_attack_by = from
		Moods.hurt(n, from)
		Sets.burn(n, from)
		Wary.sore()
		if Game.auto_retaliate and target == null and path.is_empty() and not dying and busy == 0:
			stop_activity()
			target = from
			option = "Attack"
			attack_cd = maxi(attack_cd, 1)
	Game.stats_changed.emit()
	if Game.hp <= 0: die()

## Whether the Keeper's Vow was kept at the moment of falling.
var kept_extra := false

func die() -> void:
	dying = true
	_next = []
	kept_extra = Game.active_prayers.has("protect_item")
	stop()
	Game.hud.close_windows()
	Game.active_prayers.clear()
	Game.prayers_changed.emit()
	model.play("death", 1.2)
	Sfx.play("death")
	Game.say("Everything goes dark.")
	Game.world.later(5, func() -> void: Actions.player_death())

func teleport(t: Vector2i) -> void:
	Sailing.leave()
	stop()
	if not Scene.playing: Game.hud.close_windows()
	place(t)
	Game.world.region_check()
	Game.world.stream(true)
	Game.world._wake()
