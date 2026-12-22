class_name Goals
extends RefCounted
## Watches what the player does and ticks off area tasks. The rows are in DB.DIARIES:
## {id: {name, giver (npc id), tiers: {"easy": {tasks: [[task id, text, check], ...], rewards: {xp, items, text}}, "medium": ..., "hard": ..., "elite": ...}}}
## check: {do: [kind, what], n: how many, in: place name}. what can be "" for anything, or a list. See Game.note for the kinds.

const TIERS := ["easy", "medium", "hard", "elite"]

static func note(kind: String, what: String, n: int) -> void:
	for d: String in DB.DIARIES:
		var tiers: Dictionary = DB.DIARIES[d].tiers
		for tier: String in tiers:
			for t: Array in tiers[tier].tasks:
				if is_done(t[0]): continue
				var c: Dictionary = t[2]
				if c.do[0] != kind or not _fits(c.do[1] if c.do.size() > 1 else "", what): continue
				if c.has("in") and not Game.world.is_in(c.in): continue
				var have := int(Game.goals.get(t[0], 0)) + n
				if have < int(c.get("n", 1)): Game.goals[t[0]] = have; continue
				Game.goals[t[0]] = -1
				Game.say("Area task complete: %s (%s, %s)" % [t[1], DB.DIARIES[d].name, tier], Color("#7f0000"))
				Sfx.jingle("task_done")
				if Game.hud: Game.hud.toast("Task complete", t[1])
				Game.quests_changed.emit()

static func _fits(want: Variant, what: String) -> bool:
	if want is Array: return what in want
	return want == "" or want == what

static func is_done(task: String) -> bool: return int(Game.goals.get(task, 0)) < 0
static func progress(task: Array) -> String:
	var n := int((task[2] as Dictionary).get("n", 1))
	return "" if n <= 1 or is_done(task[0]) else " (%d/%d)" % [Game.goals.get(task[0], 0), n]

static func tier_done(diary: String, tier: String) -> bool:
	for t: Array in DB.DIARIES[diary].tiers[tier].tasks: if not is_done(t[0]): return false
	return true

static func claimed(diary: String, tier: String) -> bool: return Game.goals.get("claim_%s_%s" % [diary, tier], false)

## Pays the reward of a finished tier once. Returns false if there is nothing to pay.
static func claim(diary: String, tier: String) -> bool:
	if claimed(diary, tier) or not tier_done(diary, tier): return false
	Game.goals["claim_%s_%s" % [diary, tier]] = true
	var r: Dictionary = DB.DIARIES[diary].tiers[tier].get("rewards", {})
	for s: String in r.get("xp", {}): Game.add_xp(s, float(r.xp[s]))
	for i: Array in r.get("items", []): Game.give(i[0], i[1])
	Game.note("diary", diary + "_" + tier)
	Game.say("You claim the %s reward for %s." % [tier, DB.DIARIES[diary].name], Color("#7f0000"))
	Sfx.jingle("treasure")
	Game.quests_changed.emit()
	return true
