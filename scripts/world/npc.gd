class_name Npc
extends Mover
## Shopkeepers, animals and monsters.

var spawn := Vector2i.ZERO
var wander := 4
## You, or a friend who shares your world.
var target: Mover
## The adventurer it is fighting, when it is not fighting the player.
var foe: Adventurer
var dead := false
var hidden_ticks := 0
var shorn := 0
var temp := false
var stun := 0
## The trap this animal is walking to.
var lure: WorldObject
var lure_left := 0
## Only people close to the player are drawn. shift is how far their floor is from its place in the world, realm their cave.
var awake := false:
	set(v):
		awake = v
		if Game.world != null: Game.world.stir()
var shift := Vector2i.ZERO
var realm := 0
## The exact outfit this person has on, when their look has several.
var wearing: Dictionary = {}
## Moved by a scene, so it does nothing by itself.
var scripted := false
## Crabs look like something harmless until somebody steps next to them. Their row has "disguise": {name, examine, model, tint}.
var hiding := false
var _idle := 0
## For people who share a world (see Company): its number, which is the same in every game, whose game has asked for it, when it was last heard of,
## how much of the damage was yours and what did it, and whether it is only here because it is in somebody else's game.
var mark := -1
var kept := 0
var idle_kept := 0
var seen := -999
var mine := 0
var how := "melee"
## The same, of the last time that it fell.
var did := 0
var borrowed := false
var struck_at := -999
## Until when it stands still, drawing back for a heavy blow at a friend.
var hold := -1
## Walking home after a chase. It still hits back at anybody next to it.
var retreat := false
var _rest := 0

func setup(npc_id: String, t: Vector2i, wander_r: int) -> void:
	kind = "npc"
	id = npc_id
	def = DB.NPCS[id]
	var s: int = def.get("size", 1)
	size = Vector2i(s, s)
	spawn = t
	wander = wander_r
	max_hp = def.get("hp", 0)
	hp = max_hp
	hiding = def.has("disguise")
	shift = Game.world.map.below(t) - t
	realm = Game.world._realm(t)
	pick_height = {"chicken": 0.65, "goose": 1.1, "rat": 0.6, "sheep": 1.0, "cow": 1.4, "spider": 0.9, "crawler": 0.7, "wolf": 1.0, "drake": 2.0, "bird": 0.7, "heron": 1.4, "butterfly": 1.4, "critter": 0.6, "lynx": 1.0, "hopper": 0.8, "newt": 0.4, "crab": 0.75, "crab_castle": 1.05, "crab_cairn": 1.05, "castle": 0.8, "cairn": 0.9, "frog": 0.55, "slime": 0.5, "mole": 0.55, "boar": 1.0, "barrow_hog": 1.35, "bear": 1.65, "snow_bear": 1.3, "attic_spider": 0.9, "ridge_drake": 2.0, "mammoth": 2.7, "auditor": 2.4, "waxman": 2.4, "bat": 1.3, "monkey": 1.1}.get(def.model, 1.85) * float(def.get("scale", 1.0))
	place(t)
	_facing = randf() * TAU
	if wander == 0: _facing = {"banker": PI / 2, "trader": PI / 2, "clerk": 0.0}.get(id, 0.0)

## Puts the person in the world. Far away, only the rules for them exist.
func wake(parent: Node3D) -> void:
	awake = true
	parent.add_child(self)
	# Nobody was here to see it walk home and rest.
	if target == null and not dead and not scripted and max_hp > 0 and Game.ticks - seen > 60: hp = max_hp; tile = spawn; retreat = false
	place(tile)
	# Somebody who is still a long way off is dressed as soon as there's a moment. Ten of them at once would be felt.
	if Game.world.far_off(self): Game.world.soon(self, func() -> void: if awake and model == null: _dress())
	else: _dress()

## Some people are only here at certain times. Their row has "if": a function that returns true.
func present() -> bool: return not def.has("if") or def["if"].call()

func sleep() -> void:
	awake = false
	if model: model.queue_free(); model = null
	if get_parent(): get_parent().remove_child(self)

## No two are knitted the same, and cows come in four colours.
const COATS := {"chicken": {"wool": ["#b8483e", "#3f6f9a", "#d8a03a", "#5a8a5a", "#8a5a94", "#d87a8a", "#3f8a8a"]}, "cow": {"hide": ["#b5682f", "#c88444", "#4a3a36", "#e2cfa4", "#8a4a2a"]}}
func _dress() -> void:
	model = CharModel.new()
	add_child(model)
	var shown: Dictionary = def.disguise if hiding else def
	model.setup(shown.model if shorn == 0 else "sheep_shorn")
	model.scale = Vector3.ONE * float(def.get("scale", 1.0))
	model.floaty = def.get("float", false)
	for k: String in COATS.get(shown.model, {}): model.tint(k, Color(COATS[shown.model][k][absi(spawn.x * 7 + spawn.y * 13) % COATS[shown.model][k].size()]))
	for k: String in shown.get("tint", {}): model.tint(k, Color(shown.tint[k]))
	model.grazes = id in ["cow", "dairy_cow", "sheep"]
	if def.has("look") and not hiding:
		wearing = DB.LOOKS[def.look].duplicate()
		if wearing.has("variants"):
			wearing.merge(wearing.variants[absi(spawn.x * 7 + spawn.y * 13) % wearing.variants.size()], true)
			wearing.erase("variants")
		model.apply_look(wearing)
	model.rotation.y = _facing

func pick_box() -> AABB: return AABB(position - Vector3(size.x * 0.45, 0.05, size.y * 0.45), Vector3(size.x * 0.9, pick_height, size.y * 0.9))
func center() -> Vector3: return position
## The heavy blow it is drawing back for, how many blows it has struck, and until when it is open to a good one.
var tell: Dictionary = {}
var blows := 1
var open := -1
## The tick until which it is too wet to hit properly.
var soaked := -1
## The motes that a staff will want back: {mote: how many}.
var motes: Dictionary = {}
## Something with "work" in its row is not fought: people work on it, and its hitpoints are how much is left to do.
func attackable() -> bool: return max_hp > 0 and not hiding and not def.has("work")
func examine() -> String: return def.disguise.examine if hiding else def.get("examine", "")

func options() -> Array:
	var o: Array = []
	if hiding: return o
	if attackable(): o.append("Attack")
	for x: String in def.get("options", []):
		if x == "Shear" and shorn > 0: continue
		o.append(x)
	if id in ["villager", "farmer"]:
		o.erase("Attack")
		o.insert(o.size() - 1, "Attack")
		o.erase("Talk-to")
		o.insert(0, "Talk-to")
	if "Talk-to" in o and Favours.ready(id): o.insert(o.find("Talk-to") + 1, "Ask-a-favour")
	return o

func display_name() -> String: return plain_name() + (", " + measure() if attackable() and not hiding else "")
func plain_name() -> String: return def.disguise.name if hiding else def.name
## How it looks to somebody like you. The figures are in the monster book.
func measure() -> String:
	var lv := int(def.level)
	var d := lv - Game.combat_level()
	if lv <= 3: return "harmless"
	if d <= -40: return "beneath you"
	if d <= -12: return "easy going"
	if d <= 8: return "a fair match"
	if d <= 25: return "a hard fight"
	return "well beyond you" if d <= 60 else "not to be trifled with"

## People do something about the weather, and about the dark. Not all of them do the same thing.
func _mind_the_weather() -> void:
	if model == null or model.sk == null or max_hp > 0 or model.held[1] != "" or model.stance in ["two", "staff", "bow"]: return
	var seat := absi(hash(id)) + spawn.x * 5 + spawn.y * 3
	var want := Life.wants(tile, seat)
	if want != model.carrying:
		model.carry(want)
		if want != "" and seat % 5 == Game.ticks % 5 and dist(Game.player.tile) < 10: say(Life.says(want), 3.0)
	model.wrap_up(Weather.now() == "snow", ["c8443a", "3f6f9a", "e0a83a", "5a8a5a", "8a5a94"][seat % 5])

func tick() -> void:
	if attack_cd > 0: attack_cd -= 1
	if awake and (Game.ticks + spawn.x) % 8 == 0: _mind_the_weather()
	if shorn > 0:
		shorn -= 1
		if shorn == 0: refresh()
	if not scripted and not Company.ours(self): Company.follow(self); return
	if dead:
		hidden_ticks += 1
		if hidden_ticks == 3: visible = false
		if hidden_ticks >= int(def.get("respawn", 50)):
			if temp: Game.world.remove_npc(self); return
			_respawn()
		return
	if scripted: return
	if stun > 0: stun -= 1; return
	if hiding:
		if dist(Game.player.tile) <= 1 and not Game.player.dying and not Game.aboard and present():
			if Game.world.settled(): Game.world.shrug()
			else: reveal(Game.player)
		else:
			var by := Company.beside(self, 1)
			if not by.is_empty() and present(): reveal(by[0])
		return
	if def.has("disguise") and target == null:
		_idle += 1
		if _idle > 10: hide_again(); return
	if lure != null or lure_left > 0:
		_follow_lure()
		return
	if target != null:
		_rest = 0
		_fight()
		return
	if foe != null:
		_spar()
		return
	face_target = null
	_recover()
	if _go_home(): return
	var p: Player = Game.player
	if def.has("aggro") and not p.dying and not Game.aboard and dist(p.tile) <= int(def.aggro) and (def.get("boss", false) or (Game.combat_level() <= int(def.level) * 2 and not Game.world.settled())) and Game.world.clear_line(center_tile(), p.tile):
		if p.under_attack_by == null or p.under_attack_by == self or p.tile.y >= MapData.SURFACE_H or def.get("pack", false):
			target = p
			return
	if def.has("aggro") and Company.wants(self): return
	if wander > 0 and not Pockets.busy_with(self) and randf() < 0.14:
		var d := Vector2i(randi_range(-1, 1), randi_range(-1, 1))
		var n := tile + d
		if d != Vector2i.ZERO and absi(n.x - spawn.x) <= wander and absi(n.y - spawn.y) <= wander and Game.world.npc_can_step(self, d): travel([n])

## The rock turns out to be a crab, and attacks.
func reveal(who: Mover = Game.player) -> void:
	hiding = false
	_idle = 0
	refresh()
	target = who
	attack_cd = 2
	play("attack", 0.5)
	Sfx.play("rake", 0.5)
	if awake: Game.world.burst(position + Vector3(0, 0.3, 0), Color(def.disguise.get("tint", {}).get("body", "#b8a888")), 10)

func hide_again() -> void:
	hiding = true
	_idle = 0
	hp = max_hp
	place(spawn)
	refresh()

func _follow_lure() -> void:
	lure_left -= 1
	if not is_instance_valid(lure) or lure.trap != "set" or lure_left <= 0:
		lure = null
		lure_left = 0
		return
	if dist(lure.tile) <= (0 if lure.def.free else 1):
		lure_left = 0
		Hunter.arrive(self, lure)
		return
	var path := Game.world.path_to_entity(tile, lure)
	if path.is_empty(): lure_left = 1
	else: travel([path[0]])

func _away() -> int: return maxi(absi(tile.x - spawn.x), absi(tile.y - spawn.y))

## Out of a fight, monsters get their Hitpoints back. Bosses do so quickly, so they cannot be worn down over several visits.
func _recover() -> void:
	if hp >= max_hp or max_hp <= 0: return
	_rest += 1
	if _rest > 10 and _rest % (2 if def.get("boss", false) else 10) == 0: hp = mini(max_hp, hp + maxi(1, max_hp / (25 if def.get("boss", false) else 60)))
	if hp >= max_hp: mine = 0

## Walks back after a chase. Returns true while it is still on the way.
func _go_home() -> bool:
	if _away() <= wander: retreat = false; return false
	if not retreat and wander == 0 and max_hp <= 0: return false
	var p: Player = Game.player
	if retreat and attack_cd <= 0 and beside(p.tile) and not p.dying and p.target == self:
		attack_cd = def.get("speed", 4)
		Combat.npc_attack(self, p, "melee")
	var way := Game.world.find_path(tile, spawn)
	if way.is_empty(): place(spawn); return false
	var d := way[0] - tile
	if size == Vector2i.ONE or Game.world.npc_can_step(self, d): travel([tile + d])
	elif Game.ticks % 20 == 0: place(spawn)
	return true

func center_tile() -> Vector2i: return tile + size / 2

func _fight() -> void:
	var p := target
	if not is_instance_valid(p): target = null; return
	face_target = p
	if p.dying or (Game.aboard if p == Game.player else (p as Friend).aboard()) or _away() > wander + 11 or dist(p.tile) > 14:
		retreat = _away() > wander
		target = null
		face_target = null
		if p.under_attack_by == self: p.under_attack_by = null
		return
	# A boss can have a "brain": a function that is asked every tick and returns true if it did something instead of a normal attack.
	if def.has("brain") and def.brain.call(self): return
	# Drawing back for a heavy blow, it stands its ground.
	if not tell.is_empty() or Game.ticks < hold: return
	var style: String = def.get("style", "melee")
	var melee_ok: bool = beside(p.tile) and Game.world.clear_line(center_tile(), p.tile)
	var rng_ok: bool = (style != "melee" or def.has("alt")) and dist(p.tile) <= int(def.get("range", 1)) and dist(p.tile) > 0 and Game.world.clear_line(center_tile(), p.tile)
	if melee_ok or rng_ok:
		if attack_cd <= 0:
			var use := style
			if def.has("alt"): use = def.alt if (not melee_ok or randf() < 0.35) else "melee"
			attack_cd = def.speed
			# With company, a boss turns on one of the others about a third of the time.
			var mate := Crowd.mate(self) if def.get("boss", false) and randf() < 0.35 else null
			var pals := Company.beside(self, 1 if use == "melee" else int(def.get("range", 1))) if def.get("boss", false) and p == Game.player else []
			if mate != null:
				play("slash", 0.6)
				mate.wounded(randi_range(0, int(def.max)))
			elif not pals.is_empty() and randf() < 0.4: Company.strike(self, pals.pick_random(), use, 1.0, Beat.due(self))
			elif p is Friend:
				var heavy := Beat.due(self)
				if heavy: hold = Game.ticks + 2
				Company.strike(self, p, use, Beat.LIGHT if Beat.fights(self) else 1.0, heavy)
			elif Beat.due(self): Beat.wind(self, p, use); Company.struck(self, use)
			else: Combat.npc_attack(self, p, use, Beat.LIGHT if Beat.fights(self) else 1.0); Company.struck(self, use)
		if melee_ok or style != "melee": return
	if not def.get("spar", false): _chase(p.tile)

## Fighting an adventurer. The player always comes first: hit the monster and it turns on you instead.
func _spar() -> void:
	if not is_instance_valid(foe) or foe.aim != self or not foe.awake or foe.dist(tile) > 10 or maxi(absi(tile.x - spawn.x), absi(tile.y - spawn.y)) > wander + 8:
		foe = null
		face_target = null
		return
	face_target = foe
	var far: bool = def.get("style", "melee") != "melee"
	if beside(foe.tile) or (far and dist(foe.tile) <= int(def.get("range", 1))):
		if attack_cd > 0: return
		attack_cd = def.speed
		var dfn := (Crowd.lvl(foe.me, "defence") + 9) * (64 + foe.armour())
		var dmg := randi_range(0, int(def.max)) if randf() < Combat.hit_chance((int(def.atk) + 9) * 64, dfn) else 0
		if far:
			play("cast" if def.style == "magic" else "bow", 0.7)
			Game.world.projectile(self, foe, Color("#7fe0d8") if def.style == "magic" else Color("#b58a55"), 1, def.style == "magic")
		else: play("slash" if def.get("look", "") != "" else "attack", 0.6)
		foe.wounded(dmg)
		return
	_chase(foe.tile)

## Walks straight towards somebody. Monsters can get stuck behind scenery, just like the old days.
func _chase(goal: Vector2i) -> void:
	var c := tile
	var d := Vector2i(signi(goal.x - c.x) if goal.x < c.x or goal.x > c.x + size.x - 1 else 0, signi(goal.y - c.y) if goal.y < c.y or goal.y > c.y + size.y - 1 else 0)
	if dist(goal) == 0: d = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)].pick_random()
	elif dist(goal) == 1 and d.x != 0 and d.y != 0: d.y = 0
	for o: Vector2i in [d, Vector2i(d.x, 0), Vector2i(0, d.y)]:
		if o != Vector2i.ZERO and Game.world.npc_can_step(self, o):
			travel([tile + o])
			return

## Draws the person again after a change, such as a shorn sheep.
func refresh() -> void:
	if not awake or model == null: return
	model.queue_free()
	_dress()

func die() -> void:
	dead = true
	foe = null
	hidden_ticks = 0
	target = null
	did = mine
	mine = 0
	play("death", 0.9)

func _respawn() -> void:
	dead = false
	tell = {}
	blows = 1
	open = -1
	mine = 0
	visible = true
	hp = max_hp
	if def.has("disguise"): hiding = true; _idle = 0; refresh()
	if model: model.shot = ""
	place(spawn)
