extends Pack
## The Sallowfen: Mind the Gap, The Witch Is Not In, and Old Maud.
const Map := preload("map.gd")
const Rows := preload("rows.gd")

func _init() -> void: id = "fen"
func tables() -> Dictionary: return Rows.tables(self)
func build(m: MapData) -> void: Map.build(m)
func build_late(m: MapData) -> void: Map.build_late(m)
static func at(x: int, z: int) -> Vector2i: return Map.AT + Vector2i(x, z)
## The south gate of Tallowgate, for the checks.
static func city_road() -> Vector2i: return Vector2i(92, 240)
static func flag(k: String) -> int: return int(Game.flags.get(k, 0))
func arrivals() -> Array[Vector2i]: return [at(48, 35)]

func gifts() -> Array:
	var out: Array = []
	for q in ["attack", "strength", "defence"]: for d in 3: out.append("greater_%s_potion_%d" % [q, d + 1])
	return out

func recipes() -> void:
	var cook := {"ticks": 4, "event": "cook", "verb": "cook", "anim": "use", "sfx": "cook"}
	DB.recipe("cooking", 46, 135.0, {"raw_eel": 1}, "eel", 1, "cook", [], cook.merged({"burn": 80}))
	DB.recipe("cooking", 58, 165.0, {"raw_pike": 1}, "pike", 1, "cook", [], cook.merged({"burn": 90}))
	DB.recipe("crafting", 60, 180.0, {"bog_oak_logs": 4, "nails": 20}, "bogoak_shield", 1, "", ["hammer", "chisel"], {"verb": "make", "event": "craft"})
	DB.recipe("smithing", 78, 65.0, {"copper_ore": 4, "tin_ore": 4, "bell_shard": 1}, "bellmetal_bar", 1, "furnace", [], {"ticks": 5, "event": "smelt", "verb": "smelt", "anim": "use", "sfx": "fire", "quest": "bell"})
	for r: Array in [["sword", 82, 1], ["helm", 84, 2], ["boots", 85, 2], ["shield", 87, 3], ["platelegs", 89, 3], ["platebody", 92, 5]]:
		DB.recipe("smithing", r[1], 100.0 * r[2], {"bellmetal_bar": r[2]}, "bellmetal_" + r[0], 1, "anvil", ["hammer"], {"ticks": 5, "event": "smith", "verb": "smith", "anim": "smith", "sfx": "smith"})
	for r: Array in [["attack", 56, "hag_hair"], ["strength", 62, "leech"], ["defence", 66, "frog_spit"]]:
		DB.recipe("herblore", r[1], 125.0 + (r[1] - 56) * 3.0, {r[0] + "_potion_3": 1, r[2]: 2}, "greater_%s_potion_3" % r[0], 1, "", [], {"ticks": 2, "event": "brew", "verb": "mix", "sfx": "drink", "quest": "witch"})

func act(o: WorldObject, opt: String) -> bool:
	match o.id:
		"gap_gate": _gap()
		"punt_stop":
			if not Quest.done("gap"): Game.say("The punts are all on this side for now. Corwin says so, in three words."); return true
			return false
		"hesper_jars": Game.say("Red: spider fang, cranberry, brick dust. Green: frog spit, cabbage, mossleaf. White: goose down, flour, wood ash." if not Quest.done("witch") else "Hesper has labelled them all now. They say MINE.")
		"fish_eel", "fish_pike": Actions.fish(o, opt)
		"patch":
			if String(o.data.pid).begins_with("fen_") and not Quest.done("witch"): Game.say("There is a sign: THESE ARE HESPER'S. The frog is watching you read it."); return true
			return false
		"diary_1", "diary_2", "diary_3": _diary(int(o.id.right(1)))
		"handbells": _bells()
		_: return false
	return true

func noted(kind: String, what: String, _n: int) -> void:
	if kind == "fish" and what == "raw_eel" and Goals.claimed("fen", "easy") and randf() < 0.2 and Game.can_hold("raw_eel"): Game.add_item("raw_eel"); Game.say("There were two of them, tied together.")
	if kind == "plant" and Goals.claimed("fen", "medium"): for pid: String in ["fen_herb_1", "fen_herb_2"]: if Game.patches.has(pid): Game.patches[pid]["dies_at"] = -1

# ---------------------------------------------------------------- the missing boards
const GROUND := [["cotton", "moss", "rushes"], ["rushes", "cotton", "cotton"], ["cotton", "moss", "rushes"], ["cotton", "cotton", "rushes"], ["moss", "cotton", "rushes"], ["rushes", "rushes", "cotton"]]
const WAY := [1, 0, 1, 2, 2, 1]
const SIDE := ["left", "middle", "right"]

func _gap() -> void:
	if not Quest.at("gap", 2): Game.say("Three yards of nothing, and then more boards. Corwin might know about it."); return
	_step(0)

## One row at a time. A board only reaches to the next row if it is next to the last one.
func _step(row: int) -> void:
	if row == GROUND.size():
		Quest.finish("gap")
		Game.world.refresh_conditions()
		Game.say("The last board goes down, and holds. Corwin nods. He nods twice, which is a speech.", Color("#7f0000"))
		return
	var g: Array = GROUND[row]
	Game.hud.choose("Row %d.  Left: %s.  Middle: %s.  Right: %s." % [row + 1, g[0], g[1], g[2]], ["Board on the left.", "Board in the middle.", "Board on the right.", "Go back."], func(i: int) -> void:
		if i == 3: return
		if i == WAY[row]: Sfx.play("craft"); _step(row + 1); return
		Game.player.hurt(mini(2, Game.hp - 1))
		Sfx.play("splash")
		var why := "too far from the last one, and tips you in" if row > 0 and absi(i - WAY[row - 1]) > 1 else ("laid on cotton, which is only water with hair" if g[i] == "cotton" else "on ground that holds, but it leads nowhere from there")
		Game.say("The board on the %s is %s. You climb out and start again." % [SIDE[i], why]))

# ---------------------------------------------------------------- the abbess and her bell
const PAGES := {1: "\"The river took four more houses. The Reeve's man says that we are not on his map. I asked him who will know that we were here. He wrote that down, too.\"", 2: "\"A Mr. Quill called. He had such clean hands. He said that he could see to it that we were never forgotten. I only had to have the names cut into the bell. I signed.\"", 3: "\"She rings, and they get up. All of them. They cannot be forgotten, and so they cannot go. If anybody reads this: she only comes for her wedding peal, and she only listens to it backwards.\""}

func _diary(n: int) -> void:
	Game.say(PAGES[n], Color("#5a3a1a"))
	if not Quest.at("bell", 2): return
	Game.flags["abbess"] = flag("abbess") | (1 << n)
	if flag("abbess") == 14: Quest.to("bell", 3)

const NAMES := ["Ann", "Tom", "Joan", "Maud"]
const PEAL := [3, 0, 2, 1, 0]
static var _maud: Npc
static var _touched := false
static var _called := 0

func _bells() -> void:
	if is_instance_valid(_maud) and not _maud.dead: Game.say("She can hear you perfectly well."); return
	if Quest.stage("bell") < 4: Game.say("Four bells: Ann, Tom, Joan and Maud. You ring one. Something a long way down holds its breath."); return
	if Quest.at("bell", 5): Game.say("She is quiet now. Granny Sedge ought to hear about it first."); return
	_ring([])

func _ring(so_far: Array) -> void:
	if so_far.size() == PEAL.size():
		if so_far == PEAL: _rise()
		else: Game.say("It is a nice tune. It is not the one she is waiting for. Little Ann, then Tom, then Joan. Ann again, then Maud alone. And then backwards.")
		return
	Game.hud.choose("Rung so far: %s" % (", ".join(so_far.map(func(i: int) -> String: return NAMES[i])) if not so_far.is_empty() else "nothing"), ["Ring Ann.", "Ring Tom.", "Ring Joan.", "Ring Maud.", "Stop."], func(i: int) -> void:
		if i == 4: return
		Sfx.play("bell", 0.5 + 0.12 * i)
		_ring(so_far + [i]))

func _pit() -> Rect2i:
	for z in Game.world.map.zones: if z.name == "The Bell Pit": return z.rect
	return Rect2i()

func _rise() -> void:
	var r := _pit()
	_maud = Game.world._add_npc("old_maud", r.position + Vector2i(13, 12), 3)
	_maud.temp = true
	_touched = false
	_called = 0
	Game.world._wake()
	_maud.target = Game.player
	_maud.attack_cd = 4
	_maud.say("WHO IS IT?", 4.0)
	Sfx.play("bell")
	Game.say("The water in the pit goes flat. Then Old Maud comes up out of it, all at once, and she is not happy to be woken.", Color("#7f0000"))

func started() -> void: _maud = null

## Leaving the pit, or dying in it, sends her back down.
func tick() -> void:
	if not is_instance_valid(_maud) or _maud.dead or _pit().has_point(Game.player.tile) and not Game.player.dying: return
	_dismiss()
	Game.say("Behind you the ringing stops, and the water closes.")

func _dismiss() -> void:
	Hazard.clear()
	for n in Game.world.npcs.duplicate(): if n.id == "maud_ringer" or n == _maud: Game.world.remove_npc(n)
	_maud = null

static func _circle(c: Vector2i, lo: float, hi: float) -> Array:
	var out: Array = []
	for z in range(-8, 9): for x in range(-8, 9): if Vector2(x, z).length() >= lo and Vector2(x, z).length() < hi and not Game.world.is_blocked(c + Vector2i(x, z)): out.append(c + Vector2i(x, z))
	return out

## Three things: a ring that spreads across the floor, a toll on the spot where you stand, and at two thirds and one third of her health she calls for help.
func maud_brain(n: Npc) -> bool:
	var c := n.tile + Vector2i(1, 1)
	var hit := func(h: bool) -> void: if h: _touched = true
	if n.hp < n.max_hp * (2 - _called) / 3 and _called < 2:
		_called += 1
		n.say("COME TO CHURCH.", 3.0)
		Sfx.play("bell")
		for d: Vector2i in [Vector2i(-5, 3), Vector2i(6, 3)]:
			var t := c + d
			if Game.world.is_blocked(t): t = Game.player.tile
			var r := Game.world._add_npc("maud_ringer", t, 6)
			r.temp = true
			r.target = Game.player
		Game.world._wake()
		return true
	if Game.ticks % 20 == 0:
		n.say("LISTEN.")
		n.play("attack", 1.0)
		Sfx.play("bell")
		for k in 3: Game.world.later(k * 2, func() -> void: if is_instance_valid(n) and not n.dead: Hazard.strike(_circle(c, 2.0 + k * 2.0, 4.0 + k * 2.0), 2, 8, 16, "#e8b850", hit))
		n.attack_cd = 6
		return true
	if Game.ticks % 20 == 10:
		n.say("AND AGAIN.")
		Hazard.strike(_circle(Game.player.tile, 0.0, 1.6), 3, 10, 18, "#60d0b0", hit)
		return true
	return false

func killed(n: Npc) -> void:
	if n != _maud: return
	Hazard.clear()
	for r in Game.world.npcs.duplicate(): if r.id == "maud_ringer": Game.world.remove_npc(r)
	if not _touched: Game.note("kill", "old_maud_clean"); Game.say("Not one ring touched you.", Color("#7f0000"))
	if Goals.claimed("fen", "hard"): Game.world.drop_item("bell_shard", 2, n.center_tile())
	if Quest.at("bell", 4):
		Quest.to("bell", 5)
		Game.say("Old Maud settles on the stones and is only a bell. There are names cut all the way round her. The ninth is SEDGE.", Color("#7f0000"))

# ---------------------------------------------------------------- conversations
func talk(t: Talk, who: String, _opt: String) -> bool:
	match who:
		"corwin": await _corwin(t)
		"sedge": await _sedge(t)
		"tam": await _tam(t)
		"hesper_frog": await _frog(t)
		"hesper":
			await t.npc("I'm in. I put up a new note. It says IN. I find that it saves time.")
			if await t.ask(["What's on the shelf?", "Goodbye."]) == 0: t.leave(); Game.hud.open_shop("hesper")
		"fen_folk": await t.npc(["You get used to the damp. Then you get used to being used to it.", "If you hear a bell tonight, no you didn't.", "The third plank from the end is only there for company.", "My house was over there. It's still over there. It's just lower."][randi() % 4])
		_: return false
	return true

func _corwin(t: Talk) -> void:
	match Quest.stage("gap"):
		0:
			await t.npc("Mind the gap.")
			await t.me("How long have you worked here?")
			await t.npc("Mind. The. Gap.")
			await t.me("Is there another way across?")
			await t.npc("No. Need planks.")
			if await Quest.offer(t, "gap", "I'll help you mend it."):
				await t.npc("Twelve. Oak. Nails.")
				await t.note("He holds up his fingers for the nails. It takes him three goes. It is twenty-four.")
		1:
			if not await t.take([["oak_plank", 12], ["nails", 24]]): await t.npc("Twelve oak. Twenty-four nails."); await t.me("That was four words."); await t.npc("Was it."); return
			await t.npc("Good planks, those.")
			await t.note("He takes a very old piece of paper out of his hat, reads it, and puts it back.")
			await t.npc("\"Rushes hold. Cotton drowns.")
			await t.npc("\"Moss holds, next to rushes.\" ...That's reading. It doesn't count.")
			Quest.to("gap", 2)
			await t.note("Lay the boards from the near side to the far side. Each one must be next to the last, or it will not reach.")
		2: await t.npc("Rushes, not cotton.")
		_:
			if flag("corwin_bet") == 0:
				Game.flags["corwin_bet"] = 1
				await t.npc("Seven years! Seven years to the day, three words at a time, I had a bet with my brother, and it ended this morning, and do you know what he owes me?")
				await t.me("What?")
				await t.npc("A duck! I don't even want a duck! I've been thinking about what I'd say first and I've got a list, it's about four hundred things, and the first is about ducks.")
				return
			await t.npc("The punts go to five landings, and I named them all myself, in my head, over seven years, and one of them's called Gerald. Click any punt. I'll tell you about Gerald on the way.")

func _frog(t: Talk) -> void:
	if Quest.stage("witch") == 0:
		await t.note("There is a note on the door. It says NOT IN. On the step is a frog in a very small hat.")
		await t.me("Are you Hesper?")
		await t.npc("Ribbit.")
		await t.me("Are you cross?")
		await t.npc("Ribbit ribbit.")
		await t.npc("...Ribbit.")
		if not await Quest.offer(t, "witch", "I'll turn you back."): return
		await t.note("One ribbit is yes, and two is no. There are nine jars on the shelf in her hut, and she needs one of each colour.")
	var left := 6
	var jars := {"red": [["spider fang", true, false], ["cranberry", false, true], ["brick dust", false, false]], "green": [["frog spit", true, false], ["cabbage", false, true], ["mossleaf", false, false]], "white": [["goose down", true, false], ["flour", false, true], ["wood ash", false, false]]}
	const NEED := {"red": 1, "green": 2, "white": 0}
	while left > 0:
		var i := await t.ask(["Ask about the red jar.", "Ask about the green jar.", "Ask about the white jar.", "I know which three. (%d questions left)" % left, "I'll come back."])
		if i == 4: return
		if i == 3: break
		var col: String = ["red", "green", "white"][i]
		var q := await t.ask(["Did it come from something with legs?", "Would you eat it?"])
		left -= 1
		await t.npc("Ribbit." if jars[col][NEED[col]][1 + q] else "Ribbit ribbit.")
	if left == 0: await t.note("The frog has shut its eyes. That was six questions. Time to choose.")
	var right := true
	for col: String in ["red", "green", "white"]:
		var k := await t.ask(jars[col].map(func(j: Array) -> String: return "%s: %s." % [col.capitalize(), j[0]]))
		if k != NEED[col]: right = false
	if not right: await t.note("You mix them. It goes grey. The frog looks at the jar, and then at you, for a long time. You had better start again."); return
	await t.note("You mix them. It goes the colour of a good idea. The frog looks at the jar, and then pushes it towards you with one foot.")
	await t.me("You want me to try it first?")
	await t.npc("Ribbit.")
	Quest.finish("witch")
	Sfx.play("teleport")
	await t.note("Everything gets very tall. For a minute you are a frog. You go under the hut, because it seems important, and come back with a pair of spectacles.")
	await t.other("hesper", "Thank you. I dropped those in March. I couldn't get under there, and I couldn't say why.")
	await t.me("You could have warned me.")
	await t.other("hesper", "I did. I said \"ribbit\". The two beds by the hut are yours to use, and I'll show you what hair and leeches do to a draught.")
	Game.world.refresh_conditions()

func _tam(t: Talk) -> void:
	if Quest.at("bell", 3):
		await t.me("What was Old Maud's wedding peal?")
		await t.npc("Who told you that name? We don't... My grandfather's grandfather made her. It's the only bell that we ever made that worked. We've still got the moulds. We've got the shame.")
		await t.npc("There's a rhyme. \"Little Ann, then Tom, then Joan. Ann again, then Maud alone.\" We skipped to it.")
		await t.me("I need to ring it backwards.")
		await t.npc("Then you need the handbells, in the pit. And you need to be somewhere else straight afterwards.")
		Quest.to("bell", 4)
	elif Quest.at("bell", 4): await t.npc("\"Little Ann, then Tom, then Joan. Ann again, then Maud alone.\" Now say it from the other end.")
	elif Quest.done("bell"): await t.npc("Bring copper, tin and a shard of her to any furnace. It's the family recipe. It's the first time in ninety years that I've wanted to use it.")
	else: await t.npc("Founder's the name. Bells were the trade. We don't make them. We don't talk about them. Could you stop swinging that?")

func _sedge(t: Talk) -> void:
	match Quest.stage("bell"):
		0:
			await t.npc("Sit down, dear. Not there, that's wet. Not there either. Well, stand.")
			await t.npc("There's a bell under the water. It rings at night, and somebody gets up and walks. We've lost a baker, two cousins and a very good dog.")
			if not await Quest.offer(t, "bell", "I'll stay the night."): return
			await t.npc("Stop your ears, then. Two candles, softened by the fire. I never bother. It doesn't seem to work on me.")
		1:
			if not await t.take([["candle", 2]]): await t.npc("Two candles, dear, for your ears. Tallowgate's full of them."); return
			await t.note("You push warm wax into your ears and sit by the fire. At midnight you do not hear a bell. You feel it, in your teeth.")
			await t.note("A door opens. A man walks past in his nightshirt, down off the boards and away to the south-west. Your own feet are pointing the same way. You tell them no.")
			await t.note("You follow him to a drowned abbey, turn him round and walk him home. He asks if you are the milkman.")
			Quest.to("bell", 2)
			await t.npc("The abbey? Abbess Ysolde's place. She kept a diary. She'd have kept a diary of the end of the world.")
		2: await t.npc("The abbey's in the south-west. There's a landing for the punts. Three bits of diary: she never could keep to one book.")
		3: await t.npc("A wedding peal? Ask Tam. That family made her. They don't like to be asked, so ask nicely.")
		4: await t.npc("Backwards, was it? Take something to eat, dear. And don't stand on the rings.")
		5:
			await t.npc("It's stopped. I can hear it not ringing.")
			await t.me("There are names on the bell. All the people who... The ninth one is yours.")
			await t.npc("That's my name.")
			await t.me("Yes.")
			await t.npc("Ninety years ago.")
			await t.me("...Yes.")
			await t.npc("I did wonder about the damp.")
			Game.flags["maud_hung"] = 1 if await t.ask(["We could hang her here, as an ordinary bell.", "We should sink her for good."]) == 0 else 0
			if flag("maud_hung") == 1: await t.npc("On the hour, and not before eight. Yes. I'd like to hear what time it is. It's been a while.")
			else: await t.npc("Deep, then. And I'll stay on, if nobody minds. I've got things to do. I've always got things to do.")
			Quest.finish("bell")
		_: await t.npc("I'm still here, dear. I asked around, and it turns out that you're allowed." if flag("maud_hung") == 0 else "She rang nine this morning. Everybody grumbled. It was lovely.")

func test(t: Node) -> void: await load("res://scripts/content/fen/checks.gd").run(self, t)
