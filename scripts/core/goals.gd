class_name Goals
extends RefCounted
## Quilts. Every place has one, and so do a few ways of life. Each patch is something to have done there. They can be sewn on in any order, and nothing says which is which:
## a quilt pays by how many patches it has. Game.note tells this what the player does. The rows are in DB.DIARIES:
## {id: {name, giver (npc id), tiers: {"easy": {tasks: [[task id, text, check], ...], rewards: {xp, items, text}}, "medium": ..., "hard": ..., "elite": ...}}}
## check: {do: [kind, what], n: how many, in: place name}. what can be "" for anything, or a list. See Game.note for the kinds.

## The rows come in heaps, by how hard they are. That is only how they are written down: a heap says how many more patches the next reward wants.
const TIERS := ["easy", "medium", "hard", "elite"]
const RED := Color("#7f0000")

static func note(kind: String, what: String, n: int) -> void:
	if _by_kind.is_empty(): _sort()
	for q: Array in _by_kind.get(kind, []):
		var t: Array = q[2]
		if is_done(t[0]): continue
		var c: Dictionary = t[2]
		if not _fits(c.do[1] if c.do.size() > 1 else "", what): continue
		if c.has("in") and not Game.world.is_in(c.in): continue
		var have := int(Game.goals.get(t[0], 0)) + n
		if have < int(c.get("n", 1)): Game.goals[t[0]] = have; continue
		Game.goals[t[0]] = -1
		Game.say("A patch for %s: %s. That's %d of %d." % [quilt(q[0]), t[1].left(1).to_lower() + t[1].substr(1), sewn(q[0]), patches(q[0]).size()], RED)
		Sfx.jingle("task_done")
		if Game.hud: Game.hud.toast("A patch sewn on", t[1])
		settle(q[0])
		Game.quests_changed.emit()

## Every patch by the kind of thing it waits for: {kind: [[area, tier, task], ...]}. There are hundreds, and most deeds only touch a few.
static var _by_kind: Dictionary = {}
static func _sort() -> void:
	for d: String in DB.DIARIES: for tier: String in DB.DIARIES[d].tiers: for t: Array in DB.DIARIES[d].tiers[tier].tasks:
		if not _by_kind.has(t[2].do[0]): _by_kind[t[2].do[0]] = []
		_by_kind[t[2].do[0]].append([d, tier, t])

static func _fits(want: Variant, what: String) -> bool:
	if want is Array: return what in want
	return want == "" or want == what

static func is_done(task: String) -> bool: return int(Game.goals.get(task, 0)) < 0
static func progress(task: Array) -> String:
	var n := int((task[2] as Dictionary).get("n", 1))
	return "" if n <= 1 or is_done(task[0]) else " (%d/%d)" % [Game.goals.get(task[0], 0), n]

static func quilt(d: String) -> String: return "the %s quilt" % String(DB.DIARIES[d].name).trim_prefix("The ")
static func patches(d: String) -> Array:
	var l: Array = []
	for tier: String in TIERS: if DB.DIARIES[d].tiers.has(tier): l.append_array(DB.DIARIES[d].tiers[tier].tasks)
	return l
## The ones that have been begun come first, and the ones that are finished last.
static func order() -> Array:
	var l: Array = ["vale"] + DB.DIARIES.keys().filter(func(d: String) -> bool: return d != "vale")
	return l.filter(func(d: String) -> bool: return sewn(d) > 0 and not whole(d)) + l.filter(func(d: String) -> bool: return sewn(d) == 0) + l.filter(whole)
static func sewn(d: String) -> int: return patches(d).filter(func(t: Array) -> bool: return is_done(t[0])).size()
static func whole(d: String) -> bool: return sewn(d) == patches(d).size()

## How many patches, any patches, a quilt must have before it pays this.
static func wants(d: String, tier: String) -> int:
	var n := 0
	for x: String in TIERS:
		if DB.DIARIES[d].tiers.has(x): n += DB.DIARIES[d].tiers[x].tasks.size()
		if x == tier: break
	return n

static func tier_done(d: String, tier: String) -> bool: return DB.DIARIES[d].tiers.has(tier) and sewn(d) >= wants(d, tier)
static func claimed(d: String, tier: String) -> bool: return Game.goals.get("claim_%s_%s" % [d, tier], false)

## How many patches short of its next reward a quilt is, or -1 if there are none left.
static func short(d: String) -> int:
	for tier: String in TIERS: if DB.DIARIES[d].tiers.has(tier) and not claimed(d, tier): return maxi(0, wants(d, tier) - sewn(d))
	return -1

## Pays whatever a quilt has earned. Nobody has to come and ask for it.
static func settle(d: String) -> void: for tier: String in TIERS: if DB.DIARIES[d].tiers.has(tier): claim(d, tier)
static func settle_all() -> void: for d: String in DB.DIARIES: settle(d)

static func claim(d: String, tier: String) -> bool:
	if claimed(d, tier) or not tier_done(d, tier): return false
	Game.goals["claim_%s_%s" % [d, tier]] = true
	var r: Dictionary = DB.DIARIES[d].tiers[tier].get("rewards", {})
	for s: String in r.get("xp", {}): Game.add_xp(s, float(r.xp[s]))
	for i: Array in r.get("items", []): Game.give(i[0], i[1])
	Game.note("diary", d + "_" + tier)
	var q := quilt(d)
	Game.say("%s. %s" % ["%s is finished" % (q.left(1).to_upper() + q.substr(1)) if whole(d) else "%d patches on %s" % [wants(d, tier), q], pay(d, tier)], RED)
	Sfx.jingle("treasure")
	Game.quests_changed.emit()
	return true

## What it pays, in words.
static func pay(d: String, tier: String) -> String:
	var r: Dictionary = DB.DIARIES[d].tiers[tier].get("rewards", {})
	var l: Array = []
	for i: Array in r.get("items", []): l.append(Count.items(i[0], int(i[1])) if int(i[1]) > 1 else Count.thing(i[0]))
	for s: String in r.get("xp", {}): l.append("%s %s XP" % [Ui.commas(int(r.xp[s])), DB.skill_name(s)])
	var out: String = ", ".join(l)
	out = out.left(1).to_upper() + out.substr(1) + ("." if out != "" else "")
	for t: String in r.get("text", []): out += (" " if out != "" else "") + t + "."
	return out

# ---------------------------------------------------------------- what a patch looks like
const PICTURE := {"kill": "steel_sword", "slay": "rhea_helm", "quest": "quest_done", "talk": "advice_1", "lap": "leather_boots", "travel": "ring_compass", "steal": "coins", "port": "pym_map", "search": "spade", "hunt": "bird_snare", "eat": "bread", "build": "hammer",
	"dig": "spade", "visit": "pym_map", "race": "racing_sledge", "chart": "pym_map", "salvage": "normal_plank", "flotsam": "bottle_something", "trawl": "net", "crew": "bicorne", "knack": "advice_1", "level": "advice_2", "cape": "cape_max", "mastery": "advice_2", "stair": "crypt_key",
	"contract": "steel_sword", "bossfast": "sunsteel_sword", "delve": "crypt_key", "open": "coins", "statue": "la_wreath", "giant": "big_bones", "light": "tinderbox", "jack": "jk_scarf", "birdhouse": "tr_house_oak", "shrine": "wax_candle", "shrines": "wax_candle", "rune": "rune_essence",
	"smith": "hammer", "cook": "trout", "fish": "fishing_rod", "harvest": "rake", "mine": "iron_pickaxe", "craft": "needle", "chop": "iron_axe", "brew": "vial_water", "gather": "nest", "buy": "coins", "drink": "needle", "bury": "bones",
	"order": "tilda_letter", "rungs": "advice_1", "charcoal": "tr_charcoal", "grow": "tr_acorn", "mend": "hammer", "launch": "tr_cathedral", "charm": "charm_kettle_tele", "box": "tr_box_0", "rest": "hand_lantern", "thaw": "tinderbox", "jackmend": "jk_mittens", "jackbig": "jk_globe",
	"feed": "bread", "giantbig": "big_bones", "giantof": "big_bones", "giantall": "big_bones", "n13far": "n13_keys", "n13work": "n13_poker", "n13": "n13_lamp", "n13clean": "n13_broom", "n13all": "n13_dinner", "n13fast": "n13_slippers", "read": "old_letter", "arch": "vd_beam",
	"vdblock": "vd_block", "vdmend": "vd_lime", "dolly": "ra_cosy", "stoke": "normal_logs", "dollyfine": "ra_cup_gold", "clearway": "ra_clogs", "dollyall": "ra_apron", "corner": "lantern", "firstlook": "uncut_starstone", "glint": "lantern_glass", "spied": "uncut_starstone", "curio": "hd_book"}
static func picture(t: Array) -> String:
	var do: Array = t[2].do
	var what: Variant = do[1] if do.size() > 1 else ""
	if what is Array: what = what[0] if not (what as Array).is_empty() else ""
	return what if DB.items.has(what) else PICTURE.get(do[0], "needle")
