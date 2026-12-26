class_name Wary
extends RefCounted
## A word of warning, before it's too late to be any use. When something that would go for you on sight is far above you, and near enough to matter, the game says so.
## Once for each kind of creature, until the next time the game is started.

const SIGHT := 7         # tiles, on top of how far off it notices people
const QUIET := 25        # ticks between one warning and the next

static var _told := {}
static var _last := -QUIET

static func reset() -> void: _told.clear(); _last = -QUIET; _sore = -999

## Six times in all, somebody whose fight is going badly is told what to do about it. After that they know.
const LESSONS := 6
static var _sore := -999
static func sore() -> void:
	if Game.hp <= 0 or Game.hp > Game.max_hp() * 0.4 or absi(Game.ticks - _sore) < 50 or int(Game.flags.get("sore", 0)) >= LESSONS: return
	_sore = Game.ticks
	Game.flags["sore"] = int(Game.flags.get("sore", 0)) + 1
	var food := ""
	for i: Variant in Game.inv: if i != null and DB.items[i.id].has("heal"): food = i.id; break
	if food != "": Game.say("You're badly hurt. Click the %s in your satchel to eat it." % Count.thing(food), Color("#7f0000"))
	else: Game.say("You're badly hurt, and there's nothing in your satchel to eat. Walk away. Nobody will say a word.", Color("#7f0000"))
	if Game.hud: Game.hud.overlay.shout(Game.player, "Eat something!" if food != "" else "Walk away!", Color("#ffb36a"))

## Whether somebody of this level would have no chance with it, and no say in the matter.
static func beyond(n: Npc, level: int) -> bool:
	return n.def.has("aggro") and not n.dead and not n.hiding and n.max_hp > 0 and not n.def.has("work") and int(n.def.get("level", 0)) > level * 1.5 + 4.0

static func tick() -> void:
	var p: Player = Game.player
	if Game.ticks % 2 != 0 or Game.ticks - _last < QUIET or p == null or p.dying or Game.aboard: return
	var cb := Game.combat_level()
	var worst: Npc = null
	for n: Npc in Game.world.about():
		if n is Adventurer or _told.has(n.id) or not beyond(n, cb): continue
		if n.dist(p.tile) > int(n.def.aggro) + SIGHT or (worst != null and int(worst.def.level) >= int(n.def.level)): continue
		if Game.world.clear_line(n.center_tile(), p.tile): worst = n
	if worst == null: return
	_told[worst.id] = true
	_last = Game.ticks
	Game.say("Careful. That's %s over there: level %d, to your %d. It won't wait to be asked." % [Count.beasts(worst.id, 1), worst.def.level, cb], Color("#7f0000"))
	Sfx.play("bell", 0.4)
	if Game.hud: Game.hud.overlay.shout(p, "Careful!", Color("#ffb36a"))
