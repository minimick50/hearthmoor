extends RefCounted
## Conversations in the Vale, apart from the baker's cake.

static func flag(k: String) -> int: return int(Game.flags.get(k, 0))
## Remembers one of several things as a bit. Returns true when all `n` are done.
static func tick_off(k: String, bit: int, n: int) -> bool:
	Game.flags[k] = flag(k) | (1 << bit)
	return flag(k) == (1 << n) - 1
static func has_bit(k: String, bit: int) -> bool: return flag(k) & (1 << bit) != 0

static func rare(who: String, item: String, n: int) -> void:
	var d: Dictionary = DB.NPCS[who]
	d["rare"] = d.get("rare", []) + [[item, n]]

## name, what they say is missing, what they get, what they say then
const LOST := {
	"baker": ["My good spoon. The silver one. I've been stirring with a fork, like an animal.", "silver_spoon", "My spoon! Oh, it's been somewhere. I won't ask it where."],
	"smith": ["Small tongs. For small jobs. I've been using the big ones, and everything's coming out big.", "tiny_tongs", "There they are. Now I can stop making nails you could moor a boat with."],
	"priest": ["The hand bell. I have been clearing my throat instead. It lacks something.", "hand_bell", "Bless you. The congregation will be able to sleep again, and be woken."],
	"slayer_master": ["I'm not missing anything.", "bravery_medal", ""]}

static func talk(t: Talk, who: String, opt: String) -> bool:
	match who:
		"pip": await _pip(t); return true
		"gaffer": await _gaffer(t); return true
		"edna": await _edna(t); return true
		"gardener": return await _tansy(t)
		"wizard": return await preload("doors.gd").maelis(t)
	if who == "slayer_master" and opt == "Assignment": return false
	if LOST.has(who) and await _lost(t, who): return true
	if who == "archer" and Quest.at("goose", 2) and not has_bit("goose_facts", 2):
		await t.me("What do you know about geese?")
		await t.npc("They're vain. I put a mirror out once, to draw them off the targets. It's still out there. So are they.")
		_fact(2)
		return true
	if who in ["shipwright", "baker"] and Quest.at("pike", 1): return await _lure(t, who)
	if who == "fisher": return await _pike(t)
	return false

# ---------------------------------------------------------------- Duchess
static func _pip(t: Talk) -> void:
	match Quest.stage("magpie"):
		0:
			await t.npc("This is Duchess. She doesn't steal. She finds things early.")
			await t.me("Whose things?")
			await t.npc("That's what I need somebody to find out. If I ask, they'll know it was her.")
			if await Quest.offer(t, "magpie", "I'll ask around."): await t.npc("Ask Marla, and Garrick at the forge, and Father Aldous, and Captain Rhea. Be casual. Don't say \"magpie\".")
		1: await t.npc("Marla, Garrick, Father Aldous and Captain Rhea. Did you say \"magpie\"? You've got a face like you said \"magpie\".")
		2:
			await t.npc("A spoon, some tongs and a bell. And Rhea says nothing? She always says nothing. She says it very loudly.")
			await t.npc("Duchess doesn't tell me where she puts things. She leaves me scraps. Here, this one's a drawing. It's the well, and a cross five steps south.")
			if not Game.has_tool("spade"): Game.give("spade"); await t.item("spade", "Pip gives you a spade that is taller than Pip.")
			await t.npc("Stand on the spot and dig with the spade. It's in your satchel. She'll have left another scrap with it. She likes things done properly.")
			Quest.to("magpie", 3)
		3: await t.npc("Five steps south of the well. Then choose Dig on your spade. Your steps, not mine. Mine are smaller.")
		4: await t.npc("\"I turn all day and never travel. I eat wheat and never grow.\" I know this one! No. I don't.")
		5: await t.npc("If there's no writing, it's a warm one. She likes behind the timber yard. It's the shavings. North of the saw, right at the back.")
		6:
			var left: Array = []
			for w: String in LOST: if Game.has(LOST[w][1]): left.append(DB.item_name(LOST[w][1]).to_lower())
			if not left.is_empty(): await t.npc("You've still got %s! Take it back before somebody says \"magpie\"." % left[0]); return
			await t.npc("All of them? And nobody guessed? You're brilliant at this. Duchess thinks so too. That's her pleased face.")
			await t.npc("She does this all over, you know. Not just her, either. If something drops a shiny scrap, read it. There's always something at the end.")
			Quest.finish("magpie")
		_: await t.npc("She's got a new one. It's shiny and it ticks. I'm not asking yet.")

static func _lost(t: Talk, who: String) -> bool:
	var bit: int = LOST.keys().find(who)
	var row: Array = LOST[who]
	if Quest.at("magpie", 1) and not has_bit("magpie_asked", bit):
		await t.me("Is anything missing? I'm only being casual.")
		await t.npc(row[0])
		if tick_off("magpie_asked", bit, 4): Quest.to("magpie", 2)
		return true
	if not Quest.at("magpie", 6) or not Game.has(row[1]): return false
	if who != "slayer_master":
		Game.remove_item(row[1])
		await t.item(row[1], "You hand it back.")
		await t.npc(row[2])
		return true
	var ask := await t.ask(["It says \"Sergeant Peck, for valour\".", "You dropped this. (Say nothing else)"])
	Game.remove_item(row[1])
	Game.flags["peck_asked"] = 1 if ask == 0 else 0
	if ask == 0:
		await t.npc("...")
		await t.npc("Best soldier I ever served with. Give me that.")
	else:
		await t.npc("So I did.")
		await t.npc("...You looked at it, didn't you. And you said nothing. I'll remember that.")
	return true

# ---------------------------------------------------------------- the goose
static func _fact(bit: int) -> void:
	if tick_off("goose_facts", bit, 3): Quest.to("goose", 3)

static func _tansy(t: Talk) -> bool:
	match Quest.stage("goose"):
		0:
			if await t.ask(["Is everything all right on the farm?", "Something else."]) != 0: return false
			await t.npc("There's a goose. By the beehives, over at the mill. It came on Tuesday and it's got worse.")
			await t.npc("It's not an ordinary goose. It has a look.")
			await t.me("What sort of look?")
			await t.npc("Management.")
			if await Quest.offer(t, "goose", "I'll deal with a goose."): await t.npc("That's what the last one said, dear. He's a carpenter now. It's west of here, by the mill.")
			return true
		1: await t.npc("It's by the beehives, near the mill. Shoo it firmly. Don't let it see your knees."); return true
		2: await t.npc("It won, then? They do. Ask somebody who's lived: Gaffer Bly in the square, Old Pike, or Wren. Wren's shot at one."); return true
		3: await t.npc("Feathers from the hens, wool from the sheep, and a needle. And walk, dear. Pigeons walk. Geese process."); return true
	if flag("goose_thanks") == 0:
		Game.flags["goose_thanks"] = 1
		await t.npc("It came back! It's walking the rows. I saw it look at a slug, and the slug left.")
		await t.npc("Nothing you plant here will die now. It wouldn't dare. And you can have honey, if you bring a pot.")
		return true
	return false

# ---------------------------------------------------------------- Gaffer Bly
## One line for each quest, and he always says the newest.
const LINES := [["cake", "The Reeve had his cake, then. Twenty-one candles. I had a coat that age."], ["ledger", "I hear Odile's got her book back. I owe her for a rake. She'll have found that by now."], ["magpie", "There was a magpie in my day too. It took a horse."], ["goose", "That goose nodded at me this morning. I've been promoted, or sacked."], ["low_road", "So the Low Road's open. I walked it once. I came back for my hat."], ["night", "They tell me the lamps in Tallowgate went out. All six. You could hear the moths thinking."], ["rats", "A rat with a chair. My cousin never got a chair, and he was mayor."], ["crumb", "Somebody ate the plate, they say. In my day we licked it and gave it back."], ["notches", "Half a stick with notches in. My father had one of those. He burned it. He was cold for years after."], ["door", "That door used to have a house. Or the house used to have that door. Somebody left."], ["cupboard", "You opened it. Everybody opens it. I opened it in the year of the big wind. I was the big wind."], ["pike", "He talked to her? Forty years, and it took a fish."], ["king", "The Hollow King's down for good, is he? He was a nice enough lad."]]

static func _gaffer(t: Talk) -> void:
	if Quest.at("goose", 2) and not has_bit("goose_facts", 0):
		await t.me("What do you know about geese?")
		await t.npc("They follow the biggest goose. Always have. I followed one for a week once. I was younger, and it was very sure of itself.")
		_fact(0)
		return
	if Quest.at("pike", 1) and not has_bit("lure", 1): await _lure(t, "gaffer"); return
	var line := "I remember when that was a field. It's still a field. I remember it, though."
	for l: Array in LINES: if Quest.done(l[0]): line = l[1]
	for pk in Packs.all: for l: Array in pk.gaffer(): if Quest.done(l[0]): line = l[1]
	await t.npc(line)

# ---------------------------------------------------------------- the Duke
static func _lure(t: Talk, who: String) -> bool:
	var bit: int = ["shipwright", "gaffer", "baker"].find(who)
	if has_bit("lure", bit): return false
	await t.me("Old Pike says you nearly caught the Duke once.")
	match who:
		"shipwright": await t.npc("I dropped a spanner on him. He came right up to look. Something that shines, but not gold. He's not a snob. Silver would do it.")
		"gaffer": await t.npc("He likes a feather. Off a bird that can stand still. A hen will do. I've known some very calm hens.")
		"baker": await t.npc("He took a jam tart out of my hand. He's got a sweet tooth, that fish. Something red. A strawberry, say.")
	if tick_off("lure", bit, 3): Quest.to("pike", 2)
	return true

static func _pike(t: Talk) -> bool:
	if Quest.at("goose", 2) and not has_bit("goose_facts", 1):
		await t.me("What do you know about geese?")
		await t.npc("They don't run. If you see one running, it's being chased, and you should run as well. No, a goose walks. It's never late.")
		_fact(1)
		return true
	match Quest.stage("pike"):
		0:
			if await t.ask(["What's the biggest fish you ever caught?", "Something else."]) != 0: return false
			await t.npc("Caught? None worth saying. The biggest I ever met is the Duke. The Duke of Saltwhistle. Forty years I've been after him.")
			await t.npc("He's got a face like a tax man.")
			await t.me("You've seen his face?")
			await t.npc("He waited for me to see it.")
			if await Quest.offer(t, "pike", "Let me try."): await t.npc("Three people have nearly had him. Merrin, just along the dock. Gaffer Bly. And Marla, if you'll believe it. Ask what he took. Then make it.")
		1: await t.npc("Merrin, Gaffer Bly and Marla. Each of them had one thing right. Nobody's had all three.")
		2:
			if not Game.has("silver_lure"): await t.npc("Silver, a feather and a strawberry. Whittle it together with a knife. Then we'll see."); return true
			await t.npc("That's it. That's the one. He'll hate himself for it.")
			await t.npc("Keep the line between the marks. Pull when he swims at you. Let go when he turns. Forty-five seconds. I've never had more than nine.")
			if await t.ask(["Cast the line.", "Not yet."]) != 0: return true
			t.leave()
			preload("duke.gd").cast()
		3:
			await t.me("This was round his fin.")
			await t.item("wedding_ring", "Old Pike looks at the ring for a long time.")
			await t.npc("That's mine. I threw it in. We'd had a row. It was about gravy.")
			await t.me("When was this?")
			await t.npc("Thirty-nine years ago. I went out to look for it the next morning, and there he was. Wearing it.")
			await t.me("And your wife?")
			await t.npc("Round the back. She's always been round the back. I never knew how to ask.")
			Quest.to("pike", 4)
		4: await t.npc("You go. You're good at it. I'll be here. Looking at the sea. Like usual.")
		5:
			await t.me("She says yes. She says you could have asked on the Tuesday.")
			await t.npc("...")
			await t.npc("Mind the shop a minute, would you.")
			await t.npc("And put him on the board. Whatever you catch from now on, I'll weigh it. Beat my best and I'll pay you for it.")
			Quest.finish("pike")
		_: return false
	return true

static func _edna(t: Talk) -> void:
	if Quest.at("pike", 4):
		await t.me("I found this. In a fish.")
		Game.remove_item("wedding_ring")
		await t.item("wedding_ring", "You give Edna the ring. She turns it over once.")
		await t.npc("I heard it go in. I was at the window. I thought, he'll be back for that in ten minutes.")
		await t.me("He's been looking for it for thirty-nine years.")
		await t.npc("He could have come in and asked. It was very good gravy.")
		await t.npc("Tell him yes. Tell him the answer was yes on the Tuesday.")
		Quest.to("pike", 5)
	elif Quest.done("pike"): await t.npc("He came round the back. He'd combed his beard. We had gravy.")
	else: await t.npc("If you want fish, he's round the front. He's always round the front.")
