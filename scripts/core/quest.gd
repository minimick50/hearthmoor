class_name Quest
extends RefCounted
## Quests: what each one needs, how far the player is, and what it pays. The rows are in DB.QUESTS:
## name, points, region, level ("Easy", "Medium", "Hard", "Expert"), length ("Short", "Medium", "Long"), start (how to begin),
## needs: {quests: [ids], skills: {skill: level}, points: n, combat: n}, bring: [items worth bringing],
## stages: {1: "journal text", ...}, rewards: {xp: {skill: amount}, items: [[id, amount]], text: ["Other things"]}, icon.
## Stage 0 is not started and 100 is finished.

static func stage(id: String) -> int: return int(Game.quests.get(id, 0))
static func at(id: String, n: int) -> bool: return stage(id) == n
static func started(id: String) -> bool: return stage(id) > 0
static func active(id: String) -> bool: return stage(id) > 0 and stage(id) < 100
static func done(id: String) -> bool: return stage(id) >= 100

## Each thing the quest asks for, and whether the player has it: [[text, met], ...].
static func needs(id: String) -> Array:
	var out: Array = []
	var n: Dictionary = DB.QUESTS[id].get("needs", {})
	for q: String in n.get("quests", []): out.append(["Finish %s" % DB.QUESTS[q].name, done(q)])
	# "also": quests from other packs. They only count once they are in the game.
	for q: String in n.get("also", []): if DB.QUESTS.has(q): out.append(["Finish %s" % DB.QUESTS[q].name, done(q)])
	for s: String in n.get("skills", {}): out.append(["Level %d %s" % [n.skills[s], DB.skill_name(s)], Game.lvl(s) >= int(n.skills[s])])
	if n.has("points"): out.append(["%d favours" % n.points, Game.quest_points() >= int(n.points)])
	if n.has("combat"): out.append(["Renown %d" % n.combat, Game.combat_level() >= int(n.combat)])
	return out

static func can_start(id: String) -> bool: return needs(id).all(func(r: Array) -> bool: return r[1])

static func missing(id: String) -> Array: return needs(id).filter(func(r: Array) -> bool: return not r[1]).map(func(r: Array) -> String: return r[0])

static func begin(id: String) -> void:
	if started(id): return
	Game.set_quest(id, 1)
	Game.say("You've started a quest: %s." % DB.QUESTS[id].name, Color("#7f0000"))
	Sfx.jingle("new_place")

## Moves the quest on. Never goes backwards, so a step cannot be repeated.
static func to(id: String, n: int) -> void:
	if stage(id) >= n or not started(id): return
	Game.set_quest(id, n)
	Game.say("Your quest journal has been updated.", Color("#7f0000"))
	Sfx.jingle("new_tune")

static func finish(id: String) -> void:
	if done(id): return
	var r: Dictionary = DB.QUESTS[id].get("rewards", {})
	Game.set_quest(id, 100)
	for s: String in r.get("xp", {}): Game.add_xp(s, float(r.xp[s]))
	for i: Array in r.get("items", []): Game.give(i[0], i[1])
	Game.event("quest")
	Game.note("quest", id)
	Crowd.react("you_quest")
	Sfx.jingle("quest_grand" if int(DB.QUESTS[id].points) >= 3 else ("quest_medium" if int(DB.QUESTS[id].points) == 2 else "quest_small"))
	if Game.hud: Game.hud.show_quest_complete(id)

const LEVELS := ["Easy", "Medium", "Hard", "Expert"]
## How hard a quest is, for putting them in order: its label first, then the levels it asks for.
static func weight(id: String) -> int:
	var d: Dictionary = DB.QUESTS[id]
	var n: Dictionary = d.get("needs", {})
	var most := int(n.get("combat", 0))
	for s: String in n.get("skills", {}): most = maxi(most, int(n.skills[s]))
	return maxi(0, LEVELS.find(d.get("level", "Easy"))) * 1000 + most

## A quest worth doing next: the easiest one that is ready to start, or "" if there is none.
static func suggested() -> String:
	# The fire comes first. Everything else that anybody does goes into it.
	if DB.QUESTS.has("keeping") and not started("keeping"): return "keeping"
	var l: Array = DB.QUESTS.keys().filter(func(q: String) -> bool: return not started(q) and can_start(q))
	l.sort_custom(func(a: String, b: String) -> bool: return weight(a) < weight(b))
	return l[0] if not l.is_empty() else ""

## What the quest pays, one line for each thing.
static func reward_lines(id: String) -> Array:
	var d: Dictionary = DB.QUESTS[id]
	if d.has("reward"): return Array(String(d.reward).split(", "))
	var r: Dictionary = d.get("rewards", {})
	var from := Favours.from(id)
	var out: Array = ["%d favour%s%s" % [d.points, "" if int(d.points) == 1 else "s", " from %s" % DB.NPCS[from].name if Favours.key(from) != "" else ""]]
	for s: String in r.get("xp", {}): out.append("%s %s XP" % [Ui.commas(int(r.xp[s])), DB.skill_name(s)])
	for i: Array in r.get("items", []): out.append(Count.items(i[0], int(i[1])) if int(i[1]) > 1 else DB.item_name(i[0]))
	out.append_array(r.get("text", []))
	return out

## All of it in one sentence. Some of them have commas of their own.
static func rewards_said(id: String) -> String:
	var l := reward_lines(id)
	return ("; " if l.any(func(t: String) -> bool: return "," in t.replace(",0", "").replace(",5", "") and not t.ends_with(" XP")) else ", ").join(l)

## The journal: every step so far, oldest first, as [text, finished].
static func journal(id: String) -> Array:
	var d: Dictionary = DB.QUESTS[id]
	var now := stage(id)
	if now == 0: return [[d.start, false]]
	var out: Array = []
	var keys: Array = d.stages.keys()
	keys.sort()
	for k: int in keys: if k <= now: out.append([d.stages[k], k < now or now >= 100])
	return out

## Offers the quest in a conversation. Explains what is missing if the player is not ready. Returns true if it was started.
static func offer(t: Talk, id: String, yes := "I'll help you.", no := "Not right now.") -> bool:
	if not can_start(id):
		await t.note("You're not ready for this quest yet. You still need: %s." % ", ".join(missing(id)).to_lower())
		return false
	if await t.ask([yes + " (Start quest)", no]) != 0: return false
	begin(id)
	return true
