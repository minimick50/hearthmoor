extends RefCounted
## The specimen board at Camp Nearly: the Society for Going and Looking wants things looked at. One request at a time, paid in stamps.
## Game.flags: verge_job {row, left, n}, verge_offer [rows], verge_jobs (how many are done).

## skill, what the game reports, which thing, level, XP for one, fewest, most, words
const WANTS := [
	["hunter", "hunt", "parrot", 56, 196.0, 3, 6, "Catch %d shouting parrots. Muffle them"], ["hunter", "hunt", "lanternwing", 58, 68.0, 5, 9, "Net %d lanternwings, for reading by"], ["hunter", "hunt", "dapplecat", 64, 292.0, 3, 5, "Catch %d dapplecats. Dr. Orme says that they are the same one"], ["hunter", "hunt", "paint_newt", 67, 312.0, 3, 5, "Catch %d painted newts, for a colour chart"], ["hunter", "hunt", "glider", 71, 318.0, 3, 5, "Catch %d pocket gliders. Check your pockets"],
	["woodcutting", "chop", "drumwood_logs", 54, 142.0, 8, 14, "Cut %d drumwood logs. Mrs. Potts wants a table"], ["woodcutting", "chop", "heartvine", 66, 192.0, 6, 10, "Cut %d lengths of heartvine, warm"], ["fishing", "fish", "raw_whiskerfish", 62, 130.0, 8, 14, "Spear %d whiskerfish. Measure the whiskers"],
	["agility", "lap", "verge", 52, 250.0, 4, 8, "Go %d times round the Long Way Round, and say what you saw"], ["slayer", "kill", "parade_ant", 1, 44.0, 10, 16, "Count %d parade ants. They keep still once they are defeated"], ["slayer", "kill", "howler", 1, 48.0, 8, 14, "Ask %d howlers to stop it. Ask firmly"], ["slayer", "kill", "bark_beetle", 40, 74.0, 6, 10, "Bring down %d bark beetles"], ["slayer", "kill", "sporecap", 55, 88.0, 5, 9, "Pick %d sporecaps. Do not breathe in"]]
const GOODS := [["Page of advice", "advice_1", 1, 5], ["Five moonfern spores", "moonfern_seed", 5, 9], ["Chapter of advice", "advice_2", 1, 24], ["Explorer's hat", "society_hat", 1, 45], ["Explorer's shorts", "society_shorts", 1, 60], ["Explorer's jacket", "society_jacket", 1, 75]]

static func now() -> Dictionary: return Game.flags.get("verge_job", {})
static func text(j: Dictionary) -> String: return String(WANTS[int(j.row)][7]) % int(j.n)

## Three requests that the player can do, for three different skills.
static func offers() -> Array:
	var have: Array = Game.flags.get("verge_offer", [])
	if not have.is_empty(): return have
	var fit := {}
	for i in WANTS.size():
		var r: Array = WANTS[i]
		if Game.lvl(r[0]) < int(r[3]) or (r[2] == "sporecap" and not Quest.done("verge_feet")) or (r[1] == "lap" and not Quest.done("verge_nearly")): continue
		if not fit.has(r[0]) or randf() < 0.5: fit[r[0]] = i
	var skills: Array = fit.keys()
	skills.shuffle()
	for s: String in skills.slice(0, 3):
		var n := randi_range(WANTS[fit[s]][5], WANTS[fit[s]][6])
		have.append({"row": fit[s], "n": n, "left": n})
	Game.flags["verge_offer"] = have
	return have

static func open() -> void:
	var j := now()
	if not j.is_empty():
		if int(j.left) <= 0: pay(); return
		Game.hud.choose("%s. %d to go." % [text(j), int(j.left)], ["I'm on it.", "Give up this request."], func(i: int) -> void:
			if i == 1: Game.flags.erase("verge_job"); Game.flags.erase("verge_offer"); Game.say("You pin the card back up. Somebody has already drawn a moustache on it."))
		return
	var list := offers()
	if list.is_empty(): Game.say("Every card here wants something that you cannot do yet. It is a very optimistic board."); return
	Game.hud.choose("Three cards, in three kinds of handwriting." if list.size() == 3 else "The cards that you could manage:", list.map(func(o: Dictionary) -> String: return text(o)) + ["None of these."], func(i: int) -> void: if i < list.size(): take(list[i]))

static func take(o: Dictionary) -> void:
	Game.flags["verge_job"] = o
	Game.flags.erase("verge_offer")
	Game.say("You take the card. %s, then come back to the board." % text(o))

static func noted(kind: String, what: String, n: int) -> void:
	var j := now()
	if j.is_empty() or int(j.left) <= 0: return
	var r: Array = WANTS[int(j.row)]
	if r[1] != kind or r[2] != what: return
	j.left = maxi(0, int(j.left) - n)
	if int(j.left) == 0:
		Game.say("That is the last specimen. The board at Camp Nearly will pay you.", Color("#7f0000"))
		Sfx.jingle("task_done")

static func pay() -> void:
	var j := now()
	var r: Array = WANTS[int(j.row)]
	var stamps := randi_range(2, 4) + int(r[3]) / 25 + (1 if Goals.claimed("verge", "medium") else 0)
	Game.flags.erase("verge_job")
	Game.flags["verge_jobs"] = int(Game.flags.get("verge_jobs", 0)) + 1
	Game.add_xp(r[0], float(r[4]) * int(j.n) * 0.4)
	Game.give("coins", 300 + int(float(r[4]) * int(j.n) * 0.6))
	Game.give("society_stamp", stamps)
	Game.note("port", "specimen")
	Game.say("An envelope is pinned where the card was: coins, and %d society stamps. Specimens so far: %d." % [stamps, int(Game.flags.verge_jobs)], Color("#7f0000"))
	Sfx.play("coins")

static func shop() -> void:
	Game.hud.pick("You have %d society stamps." % Game.count("society_stamp"), GOODS.map(func(g: Array) -> String: return "%s (%d stamps)" % [g[0], g[3]]) + ["Nothing."], func(i: int) -> void:
		if i >= GOODS.size(): return
		var g: Array = GOODS[i]
		if not Game.can_hold(g[1], g[2]): Game.say("Your satchel is full."); return
		if not Game.remove_item("society_stamp", g[3]): Game.say("You don't have enough stamps for that."); return
		Game.give(g[1], g[2])
		Game.say("You lick the stamps, stick them to a form, and post the form through a slot. The goods come out of the slot. Nobody is behind it."))
