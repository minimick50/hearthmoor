class_name Beat
extends RefCounted
## The rhythm of a fight. Every so often something draws back for a heavy blow, and a ring closes round it. There is time for one answer:
##   Brace          best against blades and claws. Done late, it takes nothing at all, and leaves them open.
##   Step aside     best against arrows and spells. It costs breath.
##   Strike first   a gamble: a quick blow of your own that may spoil theirs.
## Good answers put you in the swing of it, and that makes your own blows heavier. Somebody who answers nothing has a fight that is
## as hard as if there were no heavy blows at all, because the ones in between are lighter.

const KEYS := {"brace": "Q", "step": "E", "strike": "F"}
const PADS := {"brace": "X", "step": "B", "strike": "A"}
const NAMES := {"brace": "Brace", "step": "Step aside", "strike": "Strike first"}
## Which blow is heavy, how much heavier, and how much lighter that makes the rest.
const EVERY := 4
const HEAVY := 1.5
const LIGHT := 0.85
const LATE := 0.42       # seconds before it lands in which an answer is just right, and a little more for somebody who has practised
const BREATH := 9.0
const FULL := 5
## How far into the swing of it the player is, from 0 to 5, and when that last changed.
static var swing := 0
static var _since := 0
static var _taught := 0

static func late() -> float: return LATE + Moods.calm() + (0.09 if Hearth.has("ring") else 0.0) + coat()
## The Keeper's coat: a little longer to get it right.
static func coat() -> float: return 0.07 if Game.equip.has("body") and Game.equip.body.id == "keeper_coat" else 0.0

static func reset() -> void: swing = 0; _since = 0

## Whether this creature is enough of a fighter to have a heavy blow.
static func fights(n: Npc) -> bool: return int(n.def.get("level", 0)) >= 5 and int(n.def.get("max", 0)) >= 2

## Counts its blows, and says whether this is the heavy one.
static func due(n: Npc) -> bool:
	if not fights(n): return false
	n.blows += 1
	return n.blows % int(n.def.get("every", EVERY)) == 0

static func wind(n: Npc, p: Player, kind: String) -> void:
	var t := 3 if n.def.get("boss", false) and int(n.def.speed) >= 5 else 2
	n.tell = {"kind": kind, "lands": Game.ticks + t, "of": t, "answer": "", "good": 0.0}
	n.face_target = p
	n.play("cast" if kind == "magic" else ("bow" if kind == "ranged" else ("slash" if n.def.get("look", "") != "" else "attack")), 0.6)
	Sfx.play("wind", 0.35)
	_gather(n, t * DB.TICK)
	if Game.flags.get("shrug", false): n.tell.answer = "shrug"
	elif int(Game.flags.get("beats", 0)) < 3:
		Game.flags["beats"] = int(Game.flags.get("beats", 0)) + 1
		Game.say("%s draws back for a heavy blow. %s" % [n.def.name, Fingers.way("Q to brace, E to step aside, F to strike first.", "Tap an answer before the ring closes.", "X to brace, B to step aside, A to strike first.")], Color("#7f0000"))
	Game.world.later(t, func() -> void: if is_instance_valid(n): lands(n, p))

## It sinks back, and then comes up on its toes.
static func _gather(n: Npc, secs: float) -> void:
	if n.model == null or DisplayServer.get_name() == "headless": return
	var full := Vector3.ONE * float(n.def.get("scale", 1.0))
	var tw := n.model.create_tween()
	tw.tween_property(n.model, "scale", full * Vector3(1.09, 0.86, 1.09), secs * 0.72).set_trans(Tween.TRANS_SINE)
	tw.tween_property(n.model, "scale", full * Vector3(0.93, 1.17, 0.93), secs * 0.20).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(n.model, "scale", full, 0.22)

static func _word(e: Mover, what: String, col := Color("#ffe39a")) -> void: Game.hud.overlay.shout(e, what, col)

## Seconds until it lands.
static func left(n: Npc) -> float:
	if n.tell.is_empty(): return 0.0
	return maxf(0.0, (int(n.tell.lands) - Game.ticks) * DB.TICK - Game.hud.main.acc)

## The heavy blow that will land first, or null.
static func coming() -> Npc:
	var best: Npc = null
	for n in Game.world.about():
		if n.tell.is_empty() or n.dead: continue
		if best == null or int(n.tell.lands) < int(best.tell.lands): best = n
	return best

static func answer(how: String) -> void:
	var n := coming()
	var p: Player = Game.player
	if n == null or n.tell.answer != "" or p.dying or p.stunned > 0: return
	if how == "step" and Game.energy < BREATH: Game.say("You're too out of breath to step anywhere."); return
	n.tell.answer = how
	n.tell.good = 1.0 if left(n) <= late() else 0.0
	match how:
		"brace":
			p.model.play("block", 0.6)
			Sfx.play("block", 0.5)
		"step":
			Game.energy -= BREATH * (0.5 if n.tell.good > 0.0 else 1.0)
			p.sidestep()
			Sfx.play("jump", 0.6)
		"strike":
			n.tell["spoiled"] = randf() < 0.42 + 0.004 * Game.lvl("strength") + (0.25 if n.tell.good > 0.0 else 0.0) - (0.15 if n.def.get("boss", false) else 0.0)
			var kind := Combat.style()
			var top := maxi(1, Combat.max_hit(kind, Game.autocast))
			p.model.play("cast" if kind == "magic" else ("bow" if kind == "ranged" else "slash"), 0.45)
			if n.dist(p.tile) <= p.attack_range(): Combat.land(p, n, maxi(1, roundi(randf_range(0.4, 0.9) * top)) if n.tell.spoiled else 0, kind, n.tell.spoiled)
	Game.stats_changed.emit()

static func lands(n: Npc, p: Player) -> void:
	var t := n.tell
	n.tell = {}
	if t.is_empty() or n.dead or p.dying or Game.aboard or n.stun > 0: return
	var kind: String = t.kind
	# Whoever has walked away is not there to be hit.
	if kind == "melee" and n.dist(p.tile) > 1: Game.say("%s hits the place where you were." % n.def.name); _go(1); return
	var takes := 1.0
	var just: bool = t.good > 0.0
	match t.answer:
		"brace": takes = {"melee": 0.3, "ranged": 0.5, "magic": 0.8}[kind] * (0.0 if just and kind == "melee" else (0.6 if just else 1.0)) / (1.25 if Game.equip.has("shield") else 1.0)
		"step": takes = {"melee": 0.35, "ranged": 0.0, "magic": 0.0}[kind] * (0.0 if just else 1.0)
		"strike": takes = 0.0 if t.get("spoiled", false) else 1.0
		"shrug": takes = 0.8
	var well: bool = t.answer in ["brace", "step"] and takes <= 0.3 or t.answer == "strike" and takes == 0.0
	takes *= Moods.dent()
	if well:
		Moods.turned(n, 1.6)
		Field.blow(n)
	if takes > 0.0:
		Combat.npc_attack(n, p, kind, HEAVY * takes)
		if t.answer in ["", "strike"]: Game.hud.main.jolt(0.8 if n.def.get("boss", false) else 0.55)
	else: n.last_hit_tick = Game.ticks
	match t.answer:
		"brace": _word(p, "Just in time!" if just and takes == 0.0 else "Braced")
		"step": _word(p, "Just in time!" if just else ("Gone!" if takes == 0.0 else "Nearly"))
		"strike": if takes == 0.0: _word(n, "Spoiled!")
	if well:
		_go(2 if just else 1)
		if just or t.answer == "strike":
			n.open = Game.ticks + 6
			n.say(["!", "?!", "Oof."].pick_random(), 1.2) if n.def.has("look") else null
			Game.world.burst(n.position + Vector3(0, n.pick_height * 0.7, 0), Color("#ffe39a"), 10)
	elif t.answer in ["", "strike"]: _go(-2)

static func _go(by: int) -> void:
	var was := swing
	swing = clampi(swing + Moods.beads(by), 0, FULL)
	_since = Game.ticks
	if swing == FULL and was < FULL: Sfx.play("prayer", 0.4); Game.note("swing")

static func tick() -> void:
	# It fades when nothing is happening.
	if swing > 0 and Game.ticks - _since > (28 if Hearth.has("band") else 14): swing -= 1; _since = Game.ticks

## What the swing of it, and an opening, are worth to the player's next blow: [how much heavier, whether it cannot miss]. Both are used up by it.
static func reward(n: Npc) -> Array:
	var more := 1.0 + 0.04 * swing
	var sure := false
	if n.open >= Game.ticks: more *= 1.3; sure = true; n.open = -1
	if swing >= FULL:
		more *= 1.35
		_word(Game.player, "Now!", Color("#ffb050"))
		Game.hud.main.jolt(0.35)
		sure = true
		swing = 2
		Game.world.burst(Game.player.position + Vector3(0, 1.3, 0), Color("#ffb050"), 12)
	return [more, sure]
