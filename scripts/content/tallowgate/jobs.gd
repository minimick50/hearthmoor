extends RefCounted
## The odd-jobs board: things people in Tallowgate want done, for nearly every skill. One job at a time.
## Game.flags: job {row, left, n, big}, jobs_offer [rows], jobs_done.

## skill, what the game reports, which thing, level, XP for one, coins for one, words
const JOBS := [
	["woodcutting", "chop", "normal_logs", 1, 26.0, 4, "Chop %d logs"], ["woodcutting", "chop", "oak_logs", 12, 40.0, 20, "Chop %d oak logs"], ["woodcutting", "chop", "willow_logs", 27, 70.0, 40, "Chop %d willow logs"], ["woodcutting", "chop", "maple_logs", 42, 104.0, 80, "Chop %d maple logs"], ["woodcutting", "chop", "yew_logs", 57, 182.0, 160, "Chop %d yew logs"],
	["mining", "mine", "copper_ore", 1, 18.0, 5, "Mine %d copper ore"], ["mining", "mine", "iron_ore", 12, 36.0, 17, "Mine %d iron ore"], ["mining", "mine", "coal", 27, 52.0, 45, "Mine %d coal"], ["mining", "mine", "cobalt_ore", 52, 84.0, 160, "Mine %d dusksteel ore"],
	["fishing", "fish", "raw_shrimp", 1, 10.0, 5, "Catch %d mudlings"], ["fishing", "fish", "raw_trout", 17, 52.0, 20, "Catch %d trout"], ["fishing", "fish", "raw_lobster", 37, 94.0, 90, "Catch %d bellclaws"], ["fishing", "fish", "raw_swordfish", 47, 104.0, 140, "Catch %d needlenose"],
	["cooking", "cook", "bread", 1, 42.0, 14, "Bake %d loaves of bread"], ["cooking", "cook", "trout", 12, 72.0, 25, "Cook %d trout"], ["cooking", "cook", "salmon", 22, 94.0, 50, "Cook %d copperside"], ["cooking", "cook", "lobster", 37, 124.0, 100, "Cook %d bellclaws"],
	["firemaking", "light", "normal_logs", 1, 42.0, 4, "Burn %d logs"], ["firemaking", "light", "oak_logs", 12, 62.0, 20, "Burn %d oak logs"], ["firemaking", "light", "willow_logs", 27, 94.0, 40, "Burn %d willow logs"], ["firemaking", "light", "maple_logs", 42, 140.0, 80, "Burn %d maple logs"],
	["crafting", "craft", "candle", 5, 14.0, 28, "Dip %d batches of candles"], ["prayer", "bury", "bones", 1, 5.0, 10, "Lay %d sets of bones to rest"], ["smithing", "smelt", "bronze_bar", 1, 6.0, 15, "Smelt %d bronze bars"], ["smithing", "smelt", "iron_bar", 12, 13.0, 40, "Smelt %d iron bars"], ["smithing", "smelt", "steel_bar", 27, 18.0, 100, "Smelt %d steel bars"],
	["thieving", "steal", "villager", 1, 8.0, 6, "Pick %d villagers' pockets, for a survey"], ["thieving", "steal", "stall_fruit", 12, 19.0, 12, "Swap %d things at the fruit stall. The greengrocer wants to know if he'd notice"], ["thieving", "steal", "tg_clerk", 20, 28.0, 24, "Pick %d clerks' pockets. The Provost wants to know what they do all day"], ["agility", "lap", "fenn", 1, 120.0, 40, "Run %d laps of Fenn's Course"],
	["slayer", "kill", "sewer_rat", 1, 9.0, 12, "Deal with %d sewer rats who haven't read the treaty"], ["slayer", "kill", "gutter_slime", 20, 36.0, 45, "Clear %d gutter slimes"], ["slayer", "kill", "tallow_golem", 40, 56.0, 110, "Melt down %d tallow golems"]]
const GOODS := [["Luggage ticket", "bank_scroll", 1, 3], ["Bundle of 40 candles", "candle", 40, 4], ["Page of advice", "advice_1", 1, 6], ["Chapter of advice", "advice_2", 1, 25], ["Wickwright's hat", "wick_hat", 1, 150]]

static func now() -> Dictionary: return Game.flags.get("job", {})

static func text(j: Dictionary) -> String: return String(JOBS[int(j.row)][6]) % int(j.n)

## Three jobs the player can do, for three different skills.
static func offers() -> Array:
	var have: Array = Game.flags.get("jobs_offer", [])
	if not have.is_empty(): return have
	var fit := {}
	for i in JOBS.size():
		var r: Array = JOBS[i]
		var lv := Game.lvl(r[0])
		if lv < int(r[3]): continue
		if not fit.has(r[0]) or int(r[3]) >= int(JOBS[fit[r[0]]][3]) or randf() < 0.3: fit[r[0]] = i
	var skills: Array = fit.keys()
	skills.shuffle()
	var big := (int(Game.flags.get("jobs_done", 0)) + 1) % 10 == 0
	for s: String in skills.slice(0, 3):
		var n := randi_range(2, 4) if s == "agility" else randi_range(8, 16)
		have.append({"row": fit[s], "n": n * (3 if big else 1), "left": n * (3 if big else 1), "big": big})
	Game.flags["jobs_offer"] = have
	return have

static func board() -> void:
	var j := now()
	if not j.is_empty():
		if int(j.left) <= 0: pay(); return
		Game.hud.choose("%s. %d to go." % [text(j), int(j.left)], ["I'm on it.", "Give up this job."], func(i: int) -> void:
			if i == 1: Game.flags.erase("job"); Game.flags.erase("jobs_offer"); Game.say("You put the note back on the board, upside down."))
		return
	var list := offers()
	var names: Array = list.map(func(o: Dictionary) -> String: return "%s%s" % ["Big job: " if o.big else "", text(o)])
	Game.hud.choose("Three notes catch your eye.", names + ["None of these."], func(i: int) -> void:
		if i >= list.size(): return
		take(list[i]))

static func take(o: Dictionary) -> void:
	Game.flags["job"] = o
	Game.flags.erase("jobs_offer")
	Game.say("You take the note. %s, then come back to the board." % text(o))

static func noted(kind: String, what: String, n: int) -> void:
	var j := now()
	if j.is_empty() or int(j.left) <= 0: return
	var r: Array = JOBS[int(j.row)]
	if r[1] != kind or r[2] != what: return
	j.left = maxi(0, int(j.left) - n)
	if int(j.left) == 0:
		Game.say("That's the odd job done. The board in Tallowgate will pay you.", Color("#7f0000"))
		Sfx.jingle("task_done")

static func pay() -> void:
	var j := now()
	var r: Array = JOBS[int(j.row)]
	var seals := randi_range(2, 4) + int(r[3]) / 25
	if j.big: seals *= 4
	if Goals.claimed("tallowgate", "easy"): seals += 1
	Game.flags.erase("job")
	Game.flags["jobs_done"] = int(Game.flags.get("jobs_done", 0)) + 1
	Game.add_xp(r[0], float(r[4]) * int(j.n) * 0.4)
	Game.give("coins", int(int(r[5]) * int(j.n) * 1.3))
	Game.give("wax_seal", seals)
	Game.note("port", "oddjob")
	Game.say("Somebody has pinned your pay to the board: coins, and %d wax seals. Jobs done: %d." % [seals, int(Game.flags.jobs_done)], Color("#7f0000"))
	Sfx.play("coins")

static func shop() -> void:
	var names: Array = GOODS.map(func(g: Array) -> String: return "%s (%d seals)" % [g[0], g[3]])
	Game.hud.pick("You have %d wax seals." % Game.count("wax_seal"), names + ["Nothing."], func(i: int) -> void:
		if i >= GOODS.size(): return
		var g: Array = GOODS[i]
		if not Game.can_hold(g[1], g[2]): Game.no_room(); return
		if not Game.remove_item("wax_seal", g[3]): Game.say("You don't have enough seals for that."); return
		Game.give(g[1], g[2])
		Game.say("A hand comes out from behind the board, takes the seals and gives you the goods."))
