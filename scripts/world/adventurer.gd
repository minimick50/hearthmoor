class_name Adventurer
extends Npc
## One simulated adventurer. Near the player it walks, works and fights like anybody else. Far away only its progress is worked out.
## `me` is the part that is saved. The rules, the places and the talking are in core/crowd.gd.

var me: Dictionary = {}
## go, hop (out of sight on the stairs or a ship), work, bank, rest, team, race, down or off.
var phase := "rest"
var then := ""
var site := "square"
## The training place it keeps going back to.
var job := ""
## The tree, rock, station or monster in use.
var aim: Entity
var dest := Vector2i.ZERO
var from := Vector2i.ZERO
var way: Array = []
var path: Array[Vector2i] = []
var set_off := 0
var until := 0
var cool := 0
var stage := 0
var bag := 0
var food := 10
var trips := 0
var stay := 1
var damage := 0
var stamina := 100.0
var winded := false
var turn := 0
var leaves := 0
var said := -999
var met := -9999
var polite := 0
var looking := 0
var lost := 0
var lane := Vector2i.ZERO
var _holding := "-"

func enter(m: Dictionary, t: Vector2i) -> void:
	kind = "npc"
	id = "adventurer"
	me = m
	def = {"name": m.name}
	pick_height = 1.85
	lane = Vector2i(randi_range(-1, 1), randi_range(-1, 1))
	stamina = randf_range(20.0, 100.0)
	max_hp = maxi(10, Crowd.lvl(m, "hitpoints"))
	hp = max_hp
	visible = false
	set_process(false)
	appear(t)

func attackable() -> bool: return false
func display_name() -> String: return "%s, renown %d" % [me.name, Crowd.combat_level(me)]
func plain_name() -> String: return me.name

func options() -> Array:
	var o := ["Talk-to", "Trade with", "Follow"]
	if phase == "team": o.append("Dismiss")
	elif Crowd.can_team(self): o.append("Team up")
	o.append("Remove friend" if me.friend else "Add friend")
	return o

func examine() -> String:
	var best := "attack"
	for s: String in DB.SKILLS: if s != "hitpoints" and float(me.xp[s]) > float(me.xp[best]): best = s
	return "%s: total level %s, best at %s (%d). %s" % [me.name, Ui.commas(Crowd.total_level(me)), best, Crowd.lvl(me, best), "Carrying %d of %d." % [bag, Crowd.FULL] if bag > 0 else "Travelling light."]

## Puts them on a tile, above or below ground.
func appear(t: Vector2i) -> void:
	var l: Node3D = Game.world.depths if Game.world._realm(t) else Game.world.surface
	if is_inside_tree() and get_parent() != l: reparent(l, false)
	place(t)
	dest = t

# ---------------------------------------------------------------- clothes
func _tool() -> String:
	if phase != "work": return ""
	var s: Dictionary = Crowd.SITES[site]
	match s.act:
		"chop": return DB.TIERS[Crowd.tier(Crowd.lvl(me, "woodcutting"))] + "_axe"
		"mine": return DB.TIERS[Crowd.tier(Crowd.lvl(me, "mining"))] + "_pickaxe"
		"fish": return {"Lure": "fly_rod", "Harpoon": "harpoon"}.get(s.what, "none")
		"smith": return "hammer"
		"cook", "smelt", "burn", "rune", "lap": return "none"
		"rest", "bank": return "rest"
	return ""

func dress() -> void:
	if model == null: return
	var e: Dictionary = {}
	for sl: String in me.gear: e[sl] = {"id": me.gear[sl], "qty": 1}
	var t := _tool()
	if t != "": e.erase("shield"); e.erase("weapon")
	# Nobody stands about in a town with a sword out, and most of them would rather not wear the pot.
	if t == "rest" and absi(hash(me.name)) % 3 > 0 and String(e.get("head", {}).get("id", "")).ends_with("_helm"): e.erase("head")
	if not t in ["", "none", "rest"]: e["weapon"] = {"id": t, "qty": 1}
	_holding = t
	model.wear(e, me.look)

# ---------------------------------------------------------------- near and far
func wake(_parent: Node3D = null) -> void:
	awake = true
	visible = phase != "hop"
	set_process(true)
	if model == null:
		model = CharModel.new()
		add_child(model)
		model.setup("human")
		model.thrifty = true
		_holding = "-"
	if phase == "go":
		# They have been walking all this time, so work out how far they have got.
		var k := (Game.ticks - set_off) * 2
		path = Game.world.find_path(from, dest)
		if path.is_empty() or k >= path.size(): path.clear(); place(dest)
		elif k > 0: place(path[k - 1]); path = path.slice(k)
		else: place(from)
	else: place(tile)
	_facing = randf() * TAU
	settle()

func sleep() -> void:
	awake = false
	visible = false
	set_process(false)
	_let_go()
	path.clear()
	if phase == "go": _leg()

func _let_go() -> void:
	if aim is Npc and is_instance_valid(aim) and (aim as Npc).foe == self: (aim as Npc).foe = null

## Called when a new phase starts.
func settle() -> void:
	if phase in ["bank", "rest"]: hp = max_hp
	if phase == "work": food = randi_range(5, 12)
	if not awake: return
	path.clear()
	model.loop_anim = ""
	face_target = aim if phase == "bank" else null
	# Somebody who has only just come into the picture is dressed when there's a moment, one person after another.
	if _holding == "-" and DisplayServer.get_name() != "headless": Game.world.soon(self, func() -> void: if awake and _holding == "-": dress())
	elif _holding == "-" or _tool() != _holding: dress()
	if phase == "rest": _look_about()

func far(n: int) -> void:
	var now := Game.ticks
	match phase:
		"go":
			if now >= until: place(dest); _arrive()
			else: tile = Vector2i(Vector2(from).lerp(Vector2(dest), float(now - set_off) / maxi(1, until - set_off)))
		"hop": if now >= until: _emerge()
		"work":
			Crowd.progress(self, n)
			if bag >= Crowd.FULL or now >= until: Crowd.leave(self)
		"team", "race", "down":
			phase = "rest"
			until = now
		_: if now >= until: Crowd.decide(self)

# ---------------------------------------------------------------- getting about
func set_out(to: Vector2i, after: String) -> void:
	_let_go()
	way = Crowd.legs(tile, to)
	way.append([to])
	then = after
	_leg()

func _leg() -> void:
	phase = "go"
	from = tile
	dest = way[0][0] if not way.is_empty() else dest
	set_off = Game.ticks
	until = Game.ticks + 2 + int(Vector2(dest - from).length() * 0.62)
	lost = 0
	path.clear()
	if not awake: return
	face_target = null
	model.loop_anim = ""
	if _holding != "": dress()

func _arrive() -> void:
	var l: Array = way.pop_front() if not way.is_empty() else [dest]
	if l.size() > 1:
		phase = "hop"
		until = Game.ticks + int(l[1])
		from = l[2]
		visible = false
		return
	phase = then
	Crowd.begin(self)

func _emerge() -> void:
	appear(from)
	visible = awake
	_leg()

## Takes the next one or two tiles of the path.
func _step() -> void:
	var steps: Array[Vector2i] = []
	if stamina <= 0.0: winded = true
	elif stamina > 40.0: winded = false
	var n := 1 if winded else 2
	while n > 0 and not path.is_empty():
		steps.append(path.pop_front())
		n -= 1
	if steps.is_empty(): return
	stamina = clampf(stamina - (0.65 if steps.size() > 1 else -0.5), 0.0, 100.0)
	travel(steps)

func _find(to: Vector2i) -> bool:
	if Crowd.paths <= 0: return false
	Crowd.paths -= 1
	path = Game.world.find_path(tile, to)
	return true

func _walk() -> void:
	if path.is_empty():
		if tile == dest: _arrive(); return
		if not _find(dest): return
		lost += 1
		if path.is_empty() or lost > 3: place(dest); _arrive(); return
		_spread()
	_step()

## Keeps to one side of the road, so people do not all walk in a line.
func _spread() -> void:
	if lane == Vector2i.ZERO or path.size() < 8: return
	var w: World = Game.world
	var l: Array[Vector2i] = []
	var at := tile
	for i in path.size():
		var ok := false
		for q: Vector2i in [path[i] + (lane if i > 1 and i < path.size() - 3 else Vector2i.ZERO), path[i]]:
			var d := q - at
			if maxi(absi(d.x), absi(d.y)) > 1 or (d != Vector2i.ZERO and not w.can_step(at, d)): continue
			if d != Vector2i.ZERO: l.append(q)
			at = q
			ok = true
			break
		if not ok: return
	path = l

# ---------------------------------------------------------------- every tick, near the player
func tick() -> void:
	var p: Player = Game.player
	if cool > 0: cool -= 1
	if looking > 0:
		looking -= 1
		if looking == 0 and phase == "rest": _look_about()
	# Wait politely for somebody who is coming over to talk.
	if (p.target == self and p.option != "Follow" and dist(p.tile) < 12) or (Game.hud.cur_talk != null and Game.hud.cur_talk.who == self): polite = 3
	if polite > 0 and not phase in ["race", "team", "down", "hop"]:
		polite -= 1
		face_target = p
		model.loop_anim = ""
		return
	match phase:
		"go": _walk()
		"hop": if Game.ticks >= until: _emerge()
		"work": _work()
		"rest": _linger()
		"team": _team()
		"race": _run_race()
		"down":
			if Game.ticks >= until:
				model.shot = ""
				hp = max_hp
				bag = 0
				appear(Vector2i(63 + randi_range(-2, 2), 64))
				Crowd.speak(self, "died")
				phase = "rest"
				site = "square"
				until = Game.ticks + 30
		_: if Game.ticks >= until: Crowd.decide(self)

func glance(e: Entity) -> void:
	face_target = e
	looking = 14

func _look_about() -> void:
	face_target = null
	var best: Entity = null
	for a in Crowd.out: if a != self and a.awake and a.phase in ["rest", "bank"] and a.dist(tile) <= 4 and (best == null or randf() < 0.4): best = a
	if best != null: face_target = best
	else: _facing = randf() * TAU

func _linger() -> void:
	if Game.ticks >= until: Crowd.decide(self); return
	if not path.is_empty(): _step(); return
	if randf() < 0.012: _look_about()
	if randf() < 0.006:
		var q := Crowd.spot(site, self)
		if q[0] != tile and _find(q[0]): face_target = null; dest = q[0]
	elif randf() < 0.002: model.play("cheer", 1.2)

func _sound(sfx: String) -> void:
	var d := dist(Game.player.tile)
	if d <= 10: Sfx.play(sfx, 0.4 * (1.0 - d / 12.0))

# ---------------------------------------------------------------- training
func _work() -> void:
	var act: String = Crowd.SITES[site].act
	if Game.ticks >= until and cool <= 0: Crowd.leave(self); return
	match act:
		"chop", "mine", "fish": _gather(act)
		"cook", "smith", "smelt": _craft(act)
		"rune": _rune()
		"burn": _burn()
		"lap": _lap()
		"fight": _hunt()

func _gather(act: String) -> void:
	if not path.is_empty(): _step(); return
	var o := aim as WorldObject
	if o == null or not is_instance_valid(o) or o.depleted:
		model.loop_anim = ""
		var q := Crowd.spot(site, self)
		if q[1] == null: return
		if q[0] != tile and not _find(q[0]): return
		aim = q[1]
		face_target = null
		return
	face_target = o
	model.loop_anim = Crowd.ANIM[act]
	if cool > 0: return
	var r := Crowd.rate(self)
	cool = int(r.ticks)
	_sound({"chop": "chop", "mine": "mine", "fish": "splash"}[act])
	if randf() >= float(r.chance): return
	Crowd.got(self, 1)
	if act == "chop":
		var t: Dictionary = DB.TREES[o.def["as"]]
		if randf() * float(t.logs) < 1.0 and _may_empty(o): o.deplete(int(t.respawn))
	elif act == "mine":
		var r2: Dictionary = DB.ROCKS[Crowd.SITES[site].what]
		var respawn := int(r2.respawn)
		if respawn > 0 and randf() * float(r2.lumps) < 1.0:
			if _may_empty(o): o.deplete(respawn)
			aim = null
	if bag >= Crowd.FULL: Crowd.leave(self)

## They never use up what the player is working on, and always leave at least half of a place for the player.
func _may_empty(o: WorldObject) -> bool:
	var p: Player = Game.player
	if p.target == o or p.face_target == o: return false
	var all: Dictionary = {}
	for q: Array in Crowd.spots(site): if is_instance_valid(q[1]): all[q[1]] = not q[1].depleted
	return all.values().count(true) - 1 >= ceili(all.size() / 2.0) or all.size() == 1

func _craft(act: String) -> void:
	if aim == null: Crowd.leave(self); return
	face_target = aim
	model.loop_anim = Crowd.ANIM[act]
	if cool > 0: return
	var r := Crowd.rate(self)
	cool = int(r.ticks)
	_sound({"cook": "cook", "smith": "smith", "smelt": "fire"}[act])
	Crowd.got(self, 1)
	if bag >= Crowd.FULL: Crowd.leave(self)

func _rune() -> void:
	face_target = aim
	if stage == 0:
		stage = 1
		cool = 5
		model.play("pray", 1.6)
		_sound("magic")
		if aim != null: Game.world.burst(aim.center() + Vector3(0, 1.3, 0), Color(WorldObject.RUNE_COL[Crowd.SITES[site].what]))
		Crowd.got(self, 1)
	elif cool <= 0: Crowd.leave(self)

## A line of fires, one step west each time. Anybody can cook on them.
func _burn() -> void:
	model.loop_anim = "craft"
	face_target = null
	if cool > 0: return
	cool = 5
	if stage >= 10: Crowd.leave(self); return
	stage += 1
	if Game.world.object_at(tile) == null:
		Game.world.spawn_fire(tile, 60 + randi_range(0, 30))
		_sound("fire")
		Crowd.got(self, 1)
	if Game.world.can_step(tile, Vector2i(-1, 0)): travel([tile + Vector2i(-1, 0)])
	else: Crowd.leave(self)

func _lap(quick := false) -> void:
	if cool > 0: return
	var o: WorldObject = Crowd.course()[stage % 6]
	if o.dist(tile) > 1 or not o.beside(tile):
		if path.is_empty():
			if Crowd.paths <= 0: return
			Crowd.paths -= 1
			path = Game.world.path_to_entity(tile, o)
			if path.is_empty(): place(dest); return
		_step()
		return
	path.clear()
	face_target = null
	var to := Vector2i(o.data.to[0], o.data.to[1])
	var anim: String = {"ag_log": "balance", "ag_net": "climb", "ag_hurdle": "jump", "ag_rope": "jump", "ag_pipe": "crawl"}[o.id]
	var t := maxi(2, ceili(Vector2(to - tile).length() / 2.0))
	model.play(anim, t * DB.TICK)
	Game.world.glide(self, to, t, anim)
	# Better runners waste less time between obstacles.
	cool = t + (randi_range(1, 2) if quick else randi_range(1, 5 - mini(3, Crowd.lvl(me, "agility") / 25)))
	stage += 1
	if stage % 6 == 0: Crowd.gain(self, "agility", 105.0)

func _run_race() -> void:
	if Crowd.race.get("who") != self: Crowd.decide(self); return
	if Crowd.race.state == "run": _lap(Crowd.lvl(me, "agility") > 40)
	else: face_target = Game.player if dist(Game.player.tile) < 9 else null

# ---------------------------------------------------------------- fighting
func fight_xp(dmg: int) -> void:
	if dmg <= 0: return
	Crowd.gain(self, Crowd.style(me), dmg * 4.0)
	Crowd.gain(self, "hitpoints", dmg * 1.33)

## The nearest free monster. When the player is there too, half of them are always left alone, and so is whatever the player is going for.
func _prey(s: Dictionary) -> Npc:
	var c := Crowd.at(site)
	var best: Npc = null
	var free := 0
	var all := 0
	for n: Npc in Game.world.npcs:
		if n.id != s.what or n.dead or n.dist(c) > int(s.r) + 3: continue
		all += 1
		if n.target != null or n.foe != null or _wanted(n): continue
		free += 1
		if best == null or n.dist(tile) < best.dist(tile): best = n
	return null if free <= ceili(all / 2.0) and Game.player.tile.distance_to(c) < 20.0 else best

## True if the player has picked this one, even from the other end of the camp.
func _wanted(n: Npc) -> bool: return Game.player.target == n and Game.player.option in ["Attack", "Cast"]

func _hunt() -> void:
	var n := aim as Npc
	if n == null or not is_instance_valid(n) or n.dead or n.target != null or n.foe != self:
		aim = null
		face_target = null
		model.loop_anim = ""
		if not path.is_empty(): _step(); return
		if randf() < 0.4: return
		n = _prey(Crowd.SITES[site])
		if n == null: return
		n.foe = self
		aim = n
		path.clear()
	if _wanted(n):
		_let_go()
		aim = null
		face_target = Game.player
		cool = 4
		if randf() < 0.5: Crowd.speak(self, "after_you")
		return
	if not _close_in(n): return
	if cool <= 0: _swing(n)

## Walks into range. Returns true when close enough to attack.
func _close_in(n: Npc) -> bool:
	var w: World = Game.world
	var reach := 6 if me.kind in ["archer", "mage"] else 1
	var d := n.dist(tile)
	if (n.beside(tile) and not w.wall_between(tile, n)) if reach == 1 else (d > 0 and d <= reach and w.clear_line(tile, n.center_tile())):
		path.clear()
		face_target = n
		return true
	if path.is_empty() or Game.ticks % 3 == turn % 3:
		if Crowd.paths > 0:
			Crowd.paths -= 1
			path = w.path_to_entity(tile, n)
			if path.is_empty():
				_let_go()
				aim = null
				return false
	_step()
	return false

func _swing(n: Npc) -> void:
	var wp: String = me.gear.get("weapon", "")
	cool = int(DB.items[wp].get("speed", 4)) if wp != "" else 4
	var dmg := Crowd.hit(me, int(n.def.def))
	# Help against a boss, not a way to skip it.
	if n.def.get("boss", false): dmg = ceili(dmg * 0.6)
	match me.kind:
		"archer":
			model.play("bow", 0.7)
			_sound("bow")
			Game.world.projectile(self, n, Color("#b58a55"), 1, false)
		"mage":
			model.play("cast", 0.8)
			_sound("magic")
			Game.world.projectile(self, n, Color("#f0501e"), 1, true)
		_: model.play("slash", 0.6)
	Crowd.later(1, self, func() -> void: if is_instance_valid(n): _land(n, dmg))

func _land(n: Npc, dmg: int) -> void:
	if n.dead or (phase != "team" and n.foe != self): return
	dmg = mini(dmg, n.hp)
	fight_xp(dmg)
	n.hp -= dmg
	n.last_hit_tick = Game.ticks
	Game.world.hitsplat(n, dmg)
	n.play("block", 0.4)
	if dmg > 0: _sound("hit")
	if n.hp > 0: return
	# A team mate's last blow still counts as the player's kill, with the player's drops.
	if phase == "team":
		Combat.kill(Game.player, n, "melee")
		if n.def.get("boss", false): Crowd.speak(self, "team_win")
		return
	_let_go()
	aim = null
	n.die()
	bag = mini(Crowd.FULL, bag + 1)
	if randf() < 0.2: Game.world.drop_item("bones", 1, n.center_tile(), 60)
	if bag >= Crowd.FULL: Crowd.leave(self)

func armour() -> int:
	var t := 0
	for sl: String in me.gear: t += int(DB.items[me.gear[sl]].equip.bonus.get("def_melee", 0))
	return t

## Hit by a monster.
func wounded(dmg: int) -> void:
	hp -= dmg
	last_hit_tick = Game.ticks
	Game.world.hitsplat(self, dmg)
	if hp <= 0:
		hp = 0
		_let_go()
		aim = null
		path.clear()
		phase = "down"
		until = Game.ticks + 6
		model.play("death", 1.2)
	elif hp < max_hp * 0.45 and food > 0:
		food -= 1
		hp = mini(max_hp, hp + 5 + max_hp / 6)
		cool += 3
		model.play("eat", 0.6)
		if randf() < 0.12: Crowd.speak(self, "hurt")
	elif hp < max_hp * 0.3 and phase == "work": Crowd.leave(self)

# ---------------------------------------------------------------- with the player
func join_team() -> void:
	_let_go()
	path.clear()
	phase = "team"
	aim = null
	face_target = null
	model.loop_anim = ""
	until = Game.ticks + 1500
	leaves = maxi(leaves, until + 500)
	food = 14
	dress()

func leave_team(quiet := false) -> void:
	if not quiet: Crowd.speak(self, "team_end")
	_let_go()
	Crowd.decide(self)

func _team() -> void:
	var p: Player = Game.player
	var w: World = Game.world
	if p.dying or Game.aboard or Game.ticks >= until: leave_team(p.dying); return
	if dist(p.tile) > 16 or not Game.world.same_floor(tile, p.tile):
		# Keeps up through doors, stairs and teleports.
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, -1)]:
			if w.can_step(p.tile, d) and not w.is_blocked(p.tile + d): appear(p.tile + d); break
		path.clear()
		return
	var n: Npc = p.target as Npc if p.target is Npc and p.option in ["Attack", "Cast"] else p.under_attack_by
	if n != null and is_instance_valid(n) and not n.dead and n.attackable() and (n.last_hit_tick > Game.ticks - 30 or n.target == p):
		if _close_in(n) and cool <= 0:
			_swing(n)
			if randf() < 0.05: Crowd.speak(self, "team")
		return
	if dist(p.tile) <= 2 and dist(p.tile) > 0:
		path.clear()
		face_target = p
		return
	face_target = null
	if (path.is_empty() or Game.ticks % 2 == 0) and _find(p.tile): path.resize(maxi(0, path.size() - 1))
	_step()
