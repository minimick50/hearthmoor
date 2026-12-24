class_name Knacks
extends RefCounted
## Things the player has simply got better at. Every skill has one knack with three ranks, bought with points that come from levels.
## Also mastery: twenty steps past level 100, which are kept here as levels 101 to 120, and the skill capes, which raise a knack while they are worn.

## A point for each of these levels, in every skill. The last five are mastery levels.
const MARKS := [20, 40, 60, 80, 100, 105, 110, 115, 120]
const COST := [1, 2, 4]
## The level in its own skill that each rank asks for.
const NEEDS := [10, 40, 70]
const TOP := 120
const RESET := 25000

## skill: [name, what it does with %s for the number, how much each rank adds]
const ROWS := {
	"attack": ["Steady Arm", "Melee attacks are %s%% more accurate.", 3], "hitpoints": ["Hearty", "Food heals %s%% more.", 5], "mining": ["Second Seam", "%s%% chance of a second piece of ore.", 4],
	"strength": ["Follow Through", "Your biggest melee hit is %s%% bigger.", 2], "agility": ["Light Step", "Running takes %s%% less out of you.", 7], "smithing": ["Waste Not", "%s%% chance to keep the metal when you smelt or smith.", 3],
	"defence": ["Thick Skin", "%s%% chance that a monster's hit does nothing.", 2], "herblore": ["Small Sips", "%s%% chance that a swig leaves the bottle as full as it was.", 6], "fishing": ["Patient Hook", "%s%% chance of a second fish.", 4],
	"ranged": ["Frugal Quiver", "%s%% chance that a shot doesn't use anything up.", 7], "thieving": ["Light Fingers", "Pockets are %s%% easier to pick.", 2], "cooking": ["Steady Flame", "You burn food %s%% less often.", 12],
	"prayer": ["Quiet Mind", "Vows burn your candle %s%% slower.", 6], "crafting": ["Good Eye", "Shops pay you %s%% more.", 5], "firemaking": ["Warm Boots", "You get your breath back %s%% faster.", 9],
	"magic": ["Loose Change", "%s%% chance that a spell costs no motes.", 5], "fletching": ["Straight Grain", "%s%% chance to keep the materials when you fletch.", 4], "woodcutting": ["Clean Cut", "%s%% chance of a second log.", 4],
	"runecraft": ["Full Measure", "%s%% more motes from every well.", 5], "slayer": ["Paperwork", "%s extra Lore points for every page.", 1], "farming": ["Green Thumb", "%s%% chance of a second crop each time you pick.", 6],
	"construction": ["Measure Twice", "%s%% chance to keep the materials when you build.", 5], "hunter": ["Soft Tread", "Animals are %s%% more likely to stay.", 2], "sailing": ["Sea Legs", "Your boat is %s%% faster.", 3], "noticing": ["Sharp Eye", "Small things turn up %s%% more often.", 8]}

static func mastery(skill: String) -> int:
	var lv := Game.lvl(skill)
	while lv >= DB.TOP and lv < TOP and float(Game.xp[skill]) >= float(DB.xp_table[lv + 1]): lv += 1
	return lv

static func earned() -> int:
	var n := 0
	for s: String in DB.SKILLS:
		var lv := mastery(s)
		for m: int in MARKS: if lv >= m: n += 1
	return n + int(Game.flags.get("spare_knacks", 0))

static func spent() -> int:
	var n := 0
	for k: String in Game.knacks: for i in int(Game.knacks[k]): n += COST[i]
	return n

static func points() -> int: return earned() - spent()
static func bought(skill: String) -> int: return int(Game.knacks.get(skill, 0))

## The rank in use, with the cape that is being worn: a skill's own cape gives two more, and the Long Cape gives one more to all of them.
static func rank(skill: String) -> int:
	var c: String = Game.equip.cape.id if Game.equip.has("cape") else ""
	return bought(skill) + (2 if c == "cape_" + skill else (1 if c == "cape_max" else 0))

static func percent(skill: String) -> int: return rank(skill) * int(ROWS[skill][2])
static func more(skill: String) -> float: return 1.0 + percent(skill) / 100.0
static func less(skill: String) -> float: return maxf(0.1, 1.0 - percent(skill) / 100.0)
static func lucky(skill: String) -> bool:
	var p := percent(skill)
	return p > 0 and randf() * 100.0 < p

static func text(skill: String, r := -1) -> String: return String(ROWS[skill][1]) % (maxi(1, rank(skill) if r < 0 else r) * int(ROWS[skill][2]))

static func why_not(skill: String) -> String:
	var r := bought(skill)
	if r >= 3: return "Nothing more to learn"
	if Game.lvl(skill) < NEEDS[r]: return "Needs level %d %s" % [NEEDS[r], DB.skill_name(skill)]
	if points() < COST[r]: return "Needs %d points" % COST[r] if COST[r] > 1 else "Needs a point"
	return ""

static func buy(skill: String) -> bool:
	if why_not(skill) != "": return false
	Game.knacks[skill] = bought(skill) + 1
	Game.note("knack", skill)
	Game.say("%s: %s" % [ROWS[skill][0], text(skill, bought(skill))], Color("#7f0000"))
	Sfx.jingle("task_done")
	Game.stats_changed.emit()
	return true

static func forget() -> bool:
	if Game.knacks.is_empty(): return false
	if not Game.remove_item("coins", RESET): Game.say("It costs %s coins to forget. Remembering is dearer, but it takes years." % Ui.commas(RESET)); return false
	Game.knacks.clear()
	Game.say("You stop doing all of that, and sit down. You have %d points to spend." % points())
	Game.stats_changed.emit()
	return true

const GATHER := {"chop": "woodcutting", "mine": "mining", "fish": "fishing", "harvest": "farming"}
## Something was gathered: perhaps there is another one.
static func noted(kind: String, what: String) -> void:
	if not GATHER.has(kind) or not DB.items.has(what) or Game.aboard or not lucky(GATHER[kind]) or not Game.can_hold(what): return
	Game.add_item(what)
	Game.say("%s: you get a second one." % ROWS[GATHER[kind]][0])

## A skill has gone up past the top level.
static func went_up(skill: String, from: int, to: int) -> void:
	if to <= from: return
	Game.say("%s mastery: %d of %d." % [DB.skill_name(skill), to - DB.TOP, TOP - DB.TOP], Color("#7f0000"))
	Game.note("mastery", skill)
	Sfx.jingle("level_99" if to == TOP else "rare_drop")
	if to == TOP: Game.say("There's nothing left for %s to teach you. It would like some tips." % DB.skill_name(skill), Color("#7f0000"))
