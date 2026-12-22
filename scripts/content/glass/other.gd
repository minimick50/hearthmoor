extends RefCounted
## The Other You: it got out of the great lens. It is not evil. It is you, on a good day.
const YOUS := ["glass_double", "glass_double_2", "glass_double_3"]
const CLUES := ["trader", "herbalist", "tanner"]

static var _found: Array = []

static func reset() -> void: _found = []

## Makes the people who look like you look like you, down to the boots. The real one is the wrong way round.
static func tick() -> void:
	if Game.ticks % 3 != 0 or DisplayServer.get_name() == "headless" or not Quest.started("other"): return
	if _found.is_empty(): for n in Game.world.npcs: if n.id in YOUS: _found.append(n)
	for n: Variant in _found:
		if not is_instance_valid(n) or not n.awake or n.model == null: continue
		var worn := str(Game.equip.values().map(func(e: Dictionary) -> String: return e.id)) + str(Game.look)
		if n.model.get_meta("you", "") == worn: continue
		n.model.set_meta("you", worn)
		var gear: Dictionary = Game.equip.duplicate()
		if not gear.has("weapon"): gear["weapon"] = {"id": "bronze_sword", "qty": 1}
		if not gear.has("shield") and not DB.items[gear.weapon.id].get("two_handed", false): gear["shield"] = {"id": "bronze_shield", "qty": 1}
		n.model.wear(gear, Game.look)
		if n.id == "glass_double": n.model.scale = Vector3(-1, 1, 1)

static func _bits() -> int: return int(Game.flags.get("glass_other", 0))

static func talk(t: Talk, who: String) -> bool:
	if who in CLUES: return await _clue(t, CLUES.find(who))
	match who:
		"glass_helper": await _dorrit(t)
		"glass_double": await _double(t)
		"glass_double_2":
			await t.npc("Good morrow! It is I, yourself!")
			await t.me("You're an actor.")
			await t.npc("I am THE actor. Somebody from Tallowgate paid me to be you till noon. How's the walk? I based it on a duck.")
		"glass_double_3":
			await t.note("You walk round it. It is your second best shirt, on a scarecrow, holding things up with string.")
			await t.note("There is a note pinned to it, in a neat, left-handed hand: \"Aired your washing for you.\"")
		_: return false
	return true

static func _clue(t: Talk, i: int) -> bool:
	if not Quest.at("other", 1) or _bits() & (1 << i): return false
	match i:
		0:
			await t.npc("You again! No, no, put your purse away. You settled up yesterday. All of it. You even wrote in the book.")
			await t.me("Show me the book.")
			await t.npc("There. Lovely writing. All sloping the wrong way, like it was done with the other hand.")
		1:
			await t.npc("Yesterday you brought soup to everybody on the east side. I said, watch your shield, dear, you've got it on the wrong arm.")
			await t.npc("You said that you always wore it like that. And you smiled. I went and lay down.")
		2:
			await t.npc("I told you the one about the tanner and the bishop. Second time this week. You laughed, this time.")
			await t.me("I did?")
			await t.npc("Late. I'd gone back to work. Then behind me: ha. Ha. Ha. I've not told it since.")
	Game.flags["glass_other"] = _bits() | (1 << i)
	if _bits() == 7:
		Quest.to("other", 2)
		await t.note("The wrong hand, the wrong arm, and a moment late. There is a small crowd in the square, and it seems to be round you.")
	return true

static func _dorrit(t: Talk) -> void:
	match Quest.stage("other"):
		0:
			if not Quest.done("oriel"): await t.npc("I've known you since you could reach the door handle. You were nicer then, too."); return
			await t.npc("There you are. Oh. It's you. You were much nicer yesterday.")
			await t.me("I wasn't here yesterday.")
			await t.npc("You fixed my gate. You said good morning. You asked after my knee, and then you waited for the answer.")
			if await Quest.offer(t, "other", "That wasn't me."): await t.npc("Well, whoever it was, they've been busy. Ask at the general store, and the herbalist's, and the tanner's.")
		1: await t.npc("Did you ask Odile at the store? And Yarrow, for the herbs? And the tanner? I'd ask the other you, but you're never in the same place.")
		2: await t.npc("Three of you, in the square. I don't mind telling you that it's a lot. Which one has the shield on the wrong arm?")
		3: await t.npc("Well, go on. Ask yourself.")
		_: await t.npc("The other one brought me a cabbage. I'm not saying anything. I'm only saying: a cabbage." if int(Game.flags.get("glass_double", 0)) == 1 else "It's very quiet, without the other one. My gate's gone again.")

## Three questions about your own life. The double's answers are close.
static func questions() -> Array:
	var hens := int(Game.kills.get("chicken", 0))
	var top := ""
	for s: String in DB.SKILLS: if top == "" or Game.xp[s] > Game.xp[top]: top = s
	var low: Array = DB.SKILLS.filter(func(s: String) -> bool: return Game.lvl(s) < Game.lvl(top))
	low.sort_custom(func(a: String, b: String) -> bool: return Game.xp[a] > Game.xp[b])
	var done := 0
	for q: String in Game.quests: if int(Game.quests[q]) >= 100: done += 1
	var out: Array = [["How many chickens have you killed?", [str(hens), str(hens + 1), str(hens * 2 + 7)]]]
	if low.size() >= 2: out.append(["What are you best at?", [top.capitalize(), String(low[0]).capitalize(), String(low[1]).capitalize()]])
	else: out.append(["What is your combat level?", [str(Game.combat_level()), str(Game.combat_level() - 1), str(Game.combat_level() + 3)]])
	out.append(["How many quests have you finished?", [str(done), str(done + 1), str(maxi(0, done - 2))]])
	return out

static func _double(t: Talk) -> void:
	if Quest.done("other"): await _job(t); return
	if Quest.at("other", 2):
		await t.npc("Good morning! ...")
		await t.me("You're the one out of the mirror.")
		await t.npc("Ha! ... Ha. Yes. The big lens broke, a bit, while you two were busy. I got out. I hope you don't mind. I did your washing.")
		Quest.to("other", 3)
	await t.other("gaffer", "Hold on. Two of you. One of you owes me a pint, and I want the right one.")
	await t.other("gaffer", "Three questions. Your own life. The one who gets them right is you, and the other one's a mirror.")
	for q: Array in questions():
		var order: Array = [0, 1, 2]
		order.shuffle()
		var wrong: String = q[1][1]
		await t.other("gaffer", q[0])
		await t.npc("%s. ... I think." % wrong)
		var i := await t.ask(order.map(func(k: int) -> String: return "%s." % q[1][k]))
		if order[i] != 0:
			await t.other("gaffer", "Hm. That's not what I heard. It's all in your records, you know. Have a think, and we'll start again.")
			return
		await t.other("gaffer", ["That's right. Nobody'd make that up.", "That's the one. I'd have been embarrassed.", "And that's three."][randi() % 2 if q != questions()[2] else 2])
	await t.other("gaffer", "So you're you. Shame. That one said good morning.")
	await t.npc("I wasn't trying to be you. I was trying to be... tidy. You had so many jobs half done.")
	var k := await t.ask(["You could do them for me. One a day.", "Go and be somebody else. Somebody nice."])
	if k == 0:
		Game.flags["glass_double"] = 1
		await t.npc("Really? ... Ha! I'll be by the fountain. Every day. Do bring a list.")
	else:
		Game.flags["glass_double"] = 2
		await t.npc("Somebody else. ... Yes. I'd like that. I'll take the good shirt.")
		await t.note("It leaves three splinters of itself in your hand, so that you can write. If you ever want help, it says, wave one about in the square.")
		Game.give("mirror_shard", 3)
	Quest.finish("other")
	Game.world.refresh_conditions()

static func _today() -> String: return Time.get_date_string_from_system()
static func used() -> bool: return Game.flags.get("glass_double_day", "") == _today()

## The best thing of each kind that you could have gathered yourself.
static func errands() -> Array:
	var out: Array = []
	for r: Array in [["Fetch some logs.", "woodcutting", [["elder_logs", 75], ["yew_logs", 60], ["maple_logs", 45], ["willow_logs", 30], ["oak_logs", 15], ["normal_logs", 1]]], ["Fetch some ore.", "mining", [["verdite_ore", 70], ["cobalt_ore", 55], ["coal", 30], ["iron_ore", 15], ["copper_ore", 1]]], ["Fetch some fish.", "fishing", [["raw_shark", 76], ["raw_swordfish", 50], ["raw_lobster", 40], ["raw_trout", 20], ["raw_shrimp", 1]]]]:
		for i: Array in r[2]: if Game.lvl(r[1]) >= int(i[1]): out.append([r[0], i[0]]); break
	return out

static func _job(t: Talk) -> void:
	if used(): await t.npc("All done for today! ... I had a sit down. You should try it."); return
	await t.npc("Good morning! ... What's first?")
	var list := errands()
	var i := await t.ask(["See to my farming patches."] + list.map(func(e: Array) -> String: return e[0]) + ["Nothing today."])
	if i == list.size() + 1: return
	Game.flags["glass_double_day"] = _today()
	if i == 0: await t.npc("%s ... I sang to them." % farm())
	else:
		Game.bank_add(list[i - 1][1], 40)
		await t.npc("Back! ... Forty of them. I put them in your bank. The banker said that I'd lost weight.")

## Weeds out, sick crops cured, and everything that was planted is ready to pick.
static func farm() -> String:
	var n := 0
	for o in Game.world.objects:
		if o.id != "patch": continue
		var p: Dictionary = Game.patches.get(o.data.pid, {})
		if p.get("seed", "") != "":
			if Farming.state(p) in ["growing", "dead"]: n += 1
			p["at"] = Game.clock - float(DB.CROPS[p.seed].stage) * 3.0 - 1.0
			p["dies_at"] = -1
			Game.patches[o.data.pid] = p
		else: Game.patches[o.data.pid] = {"weeds": 0, "seed": "", "compost": p.get("compost", false)}
		o.refresh_patch()
	return "%d patch%s ready to pick, and the rest are weeded." % [n, "" if n == 1 else "es"]

## Somebody who let it go can change their mind.
static func wave() -> bool:
	if not Quest.done("other") or int(Game.flags.get("glass_double", 0)) != 2 or not Game.world.is_in("Hearthmoor"): return false
	Game.flags["glass_double"] = 1
	Game.world._wake()
	Game.say("The shard catches the light. A moment later somebody in the square says \"Good morning!\" ... in your voice.", Color("#7f0000"))
	return true
