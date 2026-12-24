class_name Moods
extends RefCounted
## How somebody fights. There are no lessons to choose from: you get better at whatever you are doing. Something light teaches Swordplay, something heavy
## teaches Brawn, a lid on your arm teaches Guard, and so does everything that misses you. Being hit teaches Heart.
## What there is to choose is how you feel about it. And a thing that you have used for long enough begins to fit your hand.

## Game.combat_style is a place in this list: [its name, what it does].
const ALL := [["Level-headed", "You aim a little better, and you've longer to answer a heavy blow."], ["Cross", "You hit a tenth harder, and you forget to look after yourself."],
	["Stubborn", "Things bounce off you, heavy blows too. You don't hit as hard."], ["Showing off", "The beads fill twice as fast. Get one answer wrong, and they all go."]]
const LEVEL := 0
const CROSS := 1
const STUBBORN := 2
const SHOWY := 3

static func now() -> int: return clampi(Game.combat_style, 0, ALL.size() - 1)
static func aim() -> float: return 1.06 if now() == LEVEL else 1.0
static func weight() -> float: return [1.0, 1.10, 0.90, 1.0][now()]
static func guard() -> float: return [1.0, 0.85, 1.18, 0.97][now()]
## The part of a heavy blow that gets through, and the seconds more that there are to answer it.
static func dent() -> float: return 0.8 if now() == STUBBORN else 1.0
static func calm() -> float: return 0.08 if now() == LEVEL else 0.0
## What an answer does to the beads over the belt.
static func beads(by: int) -> int: return by if now() != SHOWY else (by * 2 if by > 0 else -Beat.FULL)

# ---------------------------------------------------------------- what it teaches
## How much of what is learned with a kind of weapon is Brawn. The rest is Swordplay. By the model of the thing.
const BRAWN := {"": 0.6, "paring": 0.0, "dagger": 0.0, "toasting_fork": 0.0, "spoon": 0.0, "icicles": 0.2, "bigquill": 0.2, "carver": 0.4, "sword": 0.4, "axe": 0.5, "pickaxe": 0.5, "staff": 0.5, "longhand": 0.5, "big_key": 0.7,
	"cleaver": 0.8, "battleaxe": 0.8, "breadknife": 0.8, "greatsword": 0.8, "bedpost": 0.8, "glass_maul": 0.9, "maul": 0.9, "anchor_maul": 0.9}
const EACH := 4.0

static func brawn() -> float: return float(BRAWN.get(String(Game.weapon().get("model", "")), 0.4))
## Something on the other arm that is there to be hit, and not to be read or to give light.
static func lid() -> bool: return Game.equip.has("shield") and int(DB.items[Game.equip.shield.id].equip.bonus.get("def_melee", 0)) >= 7

## A blow of yours has landed.
static func teach(dmg: int, kind: String) -> void:
	if dmg <= 0: return
	Game.add_xp("hitpoints", dmg * 1.0)
	var left := dmg * (2.0 if kind == "magic" else EACH)
	if lid():
		Game.add_xp("defence", left / 3.0)
		left *= 2.0 / 3.0
	match kind:
		"magic", "ranged": Game.add_xp(kind, left)
		_:
			var b := brawn()
			if b < 1.0: Game.add_xp("attack", left * (1.0 - b))
			if b > 0.0: Game.add_xp("strength", left * b)

## Something came at you, and nothing came of it. It only counts while you are in the fight yourself.
static func turned(n: Npc, much := 1.2) -> void:
	var p: Player = Game.player
	if n.def.get("spar", false) or p.target == null or not p.fighting: return
	Game.add_xp("defence", int(n.def.get("max", 0)) * much)

## Something came at you, and something did come of it.
static func hurt(dmg: int, from: Npc) -> void:
	if dmg > 0 and not from.def.get("spar", false): Game.add_xp("hitpoints", dmg * 1.2)

static func lesson() -> String:
	var kind := Combat.style()
	var b := brawn()
	var t: String = DB.skill_name(kind) if kind != "melee" else ("Swordplay" if b <= 0.0 else ("Swordplay and some Brawn" if b < 0.5 else ("Swordplay and Brawn" if b == 0.5 else "Brawn and some Swordplay")))
	if lid(): t = t.replace(" and ", ", ") + " and Guard"
	return "It teaches %s." % t

# ---------------------------------------------------------------- getting used to it
## Blows landed with a kind of thing: how many, what it is called, how much better you aim, and what is said about it.
const USED := [[0, "New to your hand", 1.0, ""], [100, "Getting used to it", 1.01, "You're getting used to it."], [500, "It fits your hand", 1.02, "It's started to fit your hand."],
	[2000, "Comfortable", 1.03, "You've stopped thinking about it. It goes where you look."], [6000, "An old friend", 1.05, "It's an old friend by now. You'd know it in the dark."]]

static func grip() -> String: return String(Game.weapon().get("model", "hands"))
static func blows() -> int: return int(Game.flags.get("handy", {}).get(grip(), 0))
static func rank() -> int:
	var n := blows()
	var r := 0
	for i in USED.size(): if n >= int(USED[i][0]): r = i
	return r
static func handy() -> float: return USED[rank()][2]
## How far it is to the next one, from 0 to 1.
static func along() -> float:
	var r := rank()
	return 1.0 if r == USED.size() - 1 else float(blows() - int(USED[r][0])) / (int(USED[r + 1][0]) - int(USED[r][0]))

static func used() -> void:
	if not Game.flags.has("handy"): Game.flags["handy"] = {}
	var was := rank()
	Game.flags.handy[grip()] = blows() + 1
	if rank() == was: return
	Game.say("%s. %s" % [Game.weapon().get("name", "Your own two hands"), USED[rank()][3]], Color("#7f0000"))
	Game.note("handy", grip())
	Sfx.jingle("log_entry")
