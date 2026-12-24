class_name Spar
extends RefCounted
## A friendly fight between two people who have both said yes. Nobody dies, nothing is lost, and afterwards both are as healthy as they were before.
## Each game decides what a blow does to its own player, with their armour and their vows, so neither has to believe the other about it.

## Number of the other one, or 0. asked: who has asked you, or whom you have asked, and when.
static var foe := 0
static var asked := 0
static var _when := -999
static var _hp := 0
static var _begun := 0

static func other() -> Friend: return Company.friends().get(foe)
static func busy() -> bool: return foe > 0

static func ask(f: Friend) -> void:
	if busy() or not _free() or not Company._reach(f): return
	asked = f.number
	_when = Game.ticks
	Company.send(["d", f.number, 1])
	Game.say("You ask %s to spar with you. Nothing is lost either way." % f.called, Company.GREEN)

static func _free() -> bool:
	var p: Player = Game.player
	if p.dying or Game.aboard or p.under_attack_by != null or not Packs.named("night").r.is_empty(): Game.say("Not in the middle of this."); return false
	return true

static func hear(f: Friend, what: int) -> void:
	match what:
		1:
			if busy() or Game.player.dying or Game.aboard or Game.player.under_attack_by != null or Scene.playing: Company.send(["d", f.number, 3]); return
			# If both have asked, that is a yes.
			if asked == f.number and Game.ticks - _when < 50: Company.send(["d", f.number, 2]); _begin(f); return
			asked = f.number; _when = Game.ticks
			Game.hud.choose("%s would like to spar with you. Nothing is lost, whoever wins." % f.called, ["Have at you!", "Not now."], func(i: int) -> void:
				if not is_instance_valid(f) or Game.ticks - _when > 60: return
				if i == 0 and _free(): Company.send(["d", f.number, 2]); _begin(f)
				else: Company.send(["d", f.number, 3]))
		2: if asked == f.number and not busy(): _begin(f)
		3: if asked == f.number and not busy(): asked = 0; Game.say("%s would rather not, just now." % f.called)
		4: if foe == f.number: _over(1)
		5: if foe == f.number: _over(0)

static func _begin(f: Friend) -> void:
	foe = f.number
	asked = 0
	_begun = Game.ticks
	_hp = Game.hp
	Game.hp = Game.max_hp()
	Game.player.stop()
	Game.stats_changed.emit()
	Game.hud.toast("Sparring", "with %s" % f.called)
	Game.say("Click %s to fight. Whoever runs out of health first has lost, and is none the worse for it." % f.called, Company.GREEN)
	Sfx.play("bell", 0.6)

## won: 1 you, -1 they, 0 nobody.
static func _over(won: int) -> void:
	var f := other()
	var name := f.called if f != null else "They"
	foe = 0
	Game.hp = maxi(1, _hp)
	Game.player.stop()
	Game.stats_changed.emit()
	if won == 0: Game.say("That is enough of that. Nobody won."); return
	var tally: Array = Game.flags.get("spars", [0, 0])
	tally[0 if won > 0 else 1] = int(tally[0 if won > 0 else 1]) + 1
	Game.flags["spars"] = tally
	if won > 0:
		Game.say("You have beaten %s! That is %d won and %d lost." % [name, int(tally[0]), int(tally[1])], Company.GREEN)
		Game.player.play("cheer", 1.4); Sfx.jingle("task_done")
	else:
		Game.say("%s has beaten you. That is %d won and %d lost." % [name, int(tally[0]), int(tally[1])], Company.GREEN)
		Game.player.play("bow_low", 1.4)
	Game.note("spar", "won" if won > 0 else "lost")

static func stop() -> void: if busy(): Company.send(["d", foe, 5]); _over(0)
static func gone(f: Friend) -> void:
	if foe == f.number: _over(0)
	if asked == f.number: asked = 0

## Too far apart, or something else has turned up: then it is off.
static func tick() -> void:
	if not busy(): return
	var f := other()
	if f == null: _over(0); return
	if Game.player.dying or Game.aboard or Game.ticks - _begun > 1000 or f.dist(Game.player.tile) > 24 or not Game.world.same_floor(f.tile, Game.player.tile): stop()

## A blow of yours, as good as you are. What it does is for their game to say.
static func strike(p: Player, f: Friend) -> bool:
	if foe != f.number: return false
	if p.attack_cd > 0: return true
	var kind := "magic" if Game.autocast != "" else Combat.style()
	p.attack_cd = 5 if kind == "magic" else int(Game.weapon().get("speed", 4)) - (1 if kind == "ranged" and Game.combat_style == 1 else 0)
	match kind:
		"magic": p.model.play("cast", 0.8); Sfx.play("magic", 0.7); Game.world.projectile(p, f, Color(DB.spell(Game.autocast).col), 1 + f.dist(p.tile) / 4, true)
		"ranged": p.model.play("bow" if not Game.weapon().get("thrown", false) else "slash", 0.7); Sfx.play("bow", 0.7); Game.world.projectile(p, f, Color("#b58a55"), 1 + f.dist(p.tile) / 6, false)
		_: p.model.play("stab" if Game.weapon().get("model", "") in ["dagger", "toasting_fork", ""] else "slash", 0.6); Sfx.play("hit", 0.5)
	Company.send(["i", f.number, Company.KINDS.find(kind), Combat.attack_roll(kind), maxi(1, Combat.max_hit(kind, Game.autocast))])
	return true

## A blow of theirs. Nobody can strike faster than a dagger, or harder than anybody can.
static var _last := -999
static func struck(f: Friend, kind: String, roll: int, top: int) -> void:
	var p: Player = Game.player
	if foe != f.number or p.dying or Game.ticks - _last < 2: return
	_last = Game.ticks
	var dmg := randi_range(1, clampi(top, 1, 70)) if randf() < Combat.hit_chance(clampf(roll, 0.0, 200000.0), Combat.defence_roll(kind)) else 0
	for a: String in Game.active_prayers: if DB.prayer(a).get("ward", "") == kind: dmg /= 2
	dmg = mini(dmg, Game.hp)
	Game.hp -= dmg
	p.last_hit_tick = Game.ticks
	Game.world.hitsplat(p, dmg)
	Sfx.play("hurt" if dmg > 0 else "block", 0.6)
	if p.target == null and p.path.is_empty() and Game.auto_retaliate: p.interact(f, "Attack")
	elif p.model.shot == "": p.model.play("block", 0.4)
	Game.stats_changed.emit()
	if Game.hp <= 0: Company.send(["d", foe, 4]); _over(-1)
