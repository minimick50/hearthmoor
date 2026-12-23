extends RefCounted
## Second-Class Post: the goblins, their letters, the twelve postboxes, the market and Big Snib's dice.
## Game.flags: mail_done (bits), mail_asked (bits), reeve_mail (1 opened, 2 delivered).
const North := preload("north.gd")
## Who each letter is for, and what they say when they get it.
const MAIL := {
	"fisher": ["mail_pike", "It's from my cousin. She's moved to the sea. I live at the sea. We've been neighbours since March."],
	"baker": ["mail_marla", "An order for forty buns, for the first of last month. Well. That explains the shouting outside."],
	"sawyer": ["mail_bram", "A glove company. They want to know if I'm satisfied. I've got ten good reasons to be."],
	"archer": ["mail_wren", "Somebody wants lessons. They say that they keep hitting the wrong target. They don't say what it was."],
	"coach": ["mail_fenn", "I won a race! Four weeks ago. I should go and be pleased about it. I'll jog."],
	"slayer_master": ["mail_rhea", "Hm. An old friend. Says he's well. ...I'm not smiling. It's the light."]}
const ASK := {"baker": 0, "priest": 1, "slayer_master": 2}
const REPLY := {"baker": "reply_marla", "priest": "reply_aldous", "slayer_master": "reply_rhea"}
const ODD := ["energy_potion_3", "postal_cap", "chef_hat", "law_rune", "uncut_ruby", "cobalt_pickaxe", "straw_boater", "bear_cloak", "fox_scarf", "hunting_potion_3", "syrup", "steel_platebody", "red_cape", "cake"]

static func flag(k: String) -> int: return North.flag(k)

# ---------------------------------------------------------------- people who get and write letters
## True if this person has something to do with the post right now.
static func wants(who: String) -> bool:
	if Quest.at("post", 3) and MAIL.has(who) and not North.has_bit("mail_done", MAIL.keys().find(who)): return Array(MAIL.values()).any(func(r: Array) -> bool: return Game.has(r[0]))
	return ASK.has(who) and (Quest.at("post", 4) or Quest.at("post", 5)) and not Game.has(REPLY[who])

static func meet(t: Talk, who: String) -> void:
	if Quest.at("post", 3):
		var held: Array = MAIL.values().map(func(r: Array) -> String: return r[0]).filter(func(i: String) -> bool: return Game.has(i))
		await t.me("I have some post. I think that one of these is yours.")
		var i := await North.choose(t, held.map(func(m: String) -> String: return DB.items[m].examine) + ["None of them, sorry."])
		if i < held.size(): await hand_over(t, who, held[i])
		return
	await write(t, who)

static func hand_over(t: Talk, who: String, item: String) -> void:
	if not MAIL.has(who) or MAIL[who][0] != item:
		await t.npc("\"%s\" That isn't me. Is it? No." % DB.items[item].examine)
		return
	Game.remove_item(item)
	var all := North.tick_off("mail_done", MAIL.keys().find(who), 6)
	if all: Quest.to("post", 4)
	await t.item(item, "You hand over the letter. It is only slightly chewed.")
	await t.npc(MAIL[who][1])
	if all: await t.note("That is all six. Now the goblins need some post of their own. Marla, Father Aldous and Captain Rhea could each write to them.")

static func write(t: Talk, who: String) -> void:
	var again := North.has_bit("mail_asked", ASK[who])
	await t.me("Would you write a letter to the goblins? They never get any." if not again else "I've lost the letter that you wrote to the goblins.")
	match who:
		"baker":
			await t.npc("To the goblins? What would I say? ...Can they cook?" if not again else "Lost it? In your pocket, or in a goblin?")
			await t.npc("I'll send them a recipe. Bread. Everybody should have bread. I'll start with washing.")
		"priest":
			await t.npc("They took my hand bell once. And my hat. And the smaller pew." if not again else "Then I shall write it again, with fewer adjectives.")
			await t.npc("I shall send them a blessing. It costs nothing, and it may annoy them.")
		"slayer_master":
			await t.npc("I'll write them a letter." if not again else "Again? Fine. It isn't long.")
			await t.note("She writes for about four seconds, and underlines something.")
	Game.give(REPLY[who])
	if North.tick_off("mail_asked", ASK[who], 3): Quest.to("post", 5)
	await t.item(REPLY[who], DB.items[REPLY[who]].name + ".")
	if Quest.at("post", 5) and not again: await t.note("That is all three. Big Snib is waiting by his fire.")

# ---------------------------------------------------------------- the goblins
static func talk(t: Talk, who: String) -> void:
	match who:
		"banker": await _banker(t)
		"snib": await _snib(t)
		"grubble": await _grubble(t)

static func _banker(t: Talk) -> void:
	match Quest.stage("post"):
		0:
			await t.npc("Welcome to the bank. Your things are safe with us. Your letters, less so.")
			match await t.ask(["What's wrong with the letters?", "I'd like to use the bank.", "Goodbye."]):
				0:
					await t.npc("Nobody's had one for a month. The mail cart goes past the goblin camp. The mail doesn't.")
					await t.npc("I'd write and complain, but you see the difficulty.")
					if await Quest.offer(t, "post", "I'll get the mail back."): await t.npc("Ask for Big Snib. He's the large one by the fire. You can't miss him. He's wearing our mailbag.")
				1: t.leave(); Game.hud.open_bank()
		1, 2: await t.npc("Any news of the mail? I've started writing to myself, to keep my hand in.")
		3: await t.npc("You have letters! Who are they for? ...\"The man with salt in his beard.\" Hm. Try the docks.")
		4, 5: await t.npc("The post is moving! I got a bill this morning. I nearly cried.")
		_:
			await t.npc("The post's never been better. It's a bit damp, and it smells of goblin, but it's all there.")
			if await t.ask(["I'd like to use the bank.", "Goodbye."]) == 0: t.leave(); Game.hud.open_bank()

static func _snib(t: Talk) -> void:
	match Quest.stage("post"):
		0: await t.npc(["You is not post. Go away.", "Snib is biggest. Snib was measured. It was close.", "Nice purse. Snib is only looking."].pick_random())
		1:
			await t.npc("We is not thieves. We is collectors.")
			await t.me("You collected everybody's letters.")
			await t.npc("We steal post because nobody sends us none. It is a protest.")
			await t.me("Did you try writing to someone?")
			await t.npc("...")
			Quest.to("post", 2)
			await t.npc("GRUBBLE. GET THE PEN.")
			await t.npc("Go see Grubble in the shed. He has letters he cannot read. He cannot read any of them. But these ones he is sorry about.")
		2: await t.npc("Grubble is in the shed. East side. He smells them first. Let him finish.")
		3: await t.npc("You take the six letters to the six people. Then maybe they is so happy that they write back. Maybe to a goblin.")
		4: await t.npc("Did anybody write to a goblin yet? Snib is not waiting. Snib is only standing where the post comes.")
		5:
			if flag("reeve_mail") == 0 and (Game.has("mail_reeve") or Game.bank_index("mail_reeve") >= 0): await t.npc("You still has the black one. Grubble says it hums. Get it out of our post. Use it on his door, or open it. Snib will not look."); return
			for r: String in REPLY.values():
				if not Game.has(r): await t.npc("Snib counts... two letters, or one. You said three. Whose is missing? Go ask them again."); return
			for r: String in REPLY.values(): Game.remove_item(r)
			Quest.finish("post")
			North.calm()
			Game.world.refresh_conditions()
			await t.item("reply_marla", "Big Snib reads Marla's recipe out loud. Several goblins go away and look at their hands.")
			await t.item("reply_aldous", "He reads the blessing. A goblin at the back asks what a blessing is. Nobody knows. Everybody has one now.")
			await t.item("reply_rhea", "He reads Rhea's letter. It takes no time at all. There is a long silence.")
			await t.npc("She wrote to us HERSELF.")
			await t.npc("Frame it. FRAME IT. Put it where everybody can see it.")
			await t.npc("We does post now. Twelve boxes, all over. You put a thing in, it goes to your bank. Mostly the same thing.")
			await t.npc("And there is a market. And nobody bites you. Snib has told them. Twice, with the axe.")
		_:
			await t.npc(["Snib got a letter. It was from Grubble. He sits over there. It was still nice.", "The post must get through. Through what, nobody told us.", "Did you see the letter from Captain Rhea? Everybody has seen it. See it again."].pick_random())
			while true:
				match await t.ask(["Let's play dice.", "How does the post work?", "Goodbye."]):
					0: await _dice(t)
					1: await t.npc("Red box. Put things in. Fifty coins. Goblins run very fast with it. If it is food, they run faster. Do not ask why.")
					_: return

## Snib's dice: keep rolling and add it up, but a one loses the lot. The best total under nothing wins. Fifty coins each.
static func _dice(t: Talk) -> void:
	await t.npc("Fifty coins each. You roll, you add. You stop when you like. But if you roll a one, it is all gone. That is called \"Snib\".")
	if await t.ask(["Put down fifty coins.", "Not today."]) != 0: return
	if not Game.remove_item("coins", 50): await t.npc("You has not got fifty. Snib can smell fifty."); return
	var mine := 0
	while true:
		var d := randi_range(1, 6)
		Sfx.play("click")
		if d == 1: mine = 0; await t.note("You roll a one. That is a Snib. You have nothing."); break
		mine += d
		if await t.ask(["Roll again. (You have %d)" % mine, "Stop at %d." % mine]) == 1: break
	var his := 0
	while his < 14 and (mine > 0 or his == 0):
		var d := randi_range(1, 6)
		if d == 1: his = 0; break
		his += d
	await t.note("Big Snib rolls, sticks out his tongue, and gets %s." % ("a Snib" if his == 0 else str(his)))
	if mine > his:
		Game.give("coins", 100)
		Game.note("talk", "snib_dice")
		await t.npc("You cheats! How does you cheat? Show Snib. ...A hundred coins. Snib is a good loser. Snib has had practice.")
	elif mine == his: Game.give("coins", 50); await t.npc("Same. Everybody gets their own coins back. Boring.")
	else: await t.npc("Snib wins! Write that down. Somebody write that down.")

static func _grubble(t: Talk) -> void:
	match Quest.stage("post"):
		0, 1: await t.npc("This one is bills. Bills smell sad. Go away, you smell of coins.")
		2:
			await t.npc("This one is bills. Bills smell sad. This one is love. Smells of soap.")
			await t.npc("These six Grubble cannot do. The outside has words. Words do not smell of anything.")
			give()
			Quest.to("post", 3)
			await t.item("mail_marla", "Grubble gives you six muddy letters. Read them in your satchel. Each says who it is for, in a way.")
			await t.npc("And this one. Grubble does not like this one. It came by itself. Nobody carried it.")
			await t.item("mail_reeve", "It has a black seal and perfect handwriting. It is for the Reeve, in the shuttered house by the farm.")
			await t.npc("Give it to him, or open it. Grubble will not have it in the shed. It makes the other letters go quiet.")
		3, 4, 5:
			if give(): await t.npc("You dropped some! Grubble found them. Grubble finds everything. It is the nose.")
			else: await t.npc("Ask who smells of cinnamon. Ask who has salt in the beard. See? It is all smelling.")
		_:
			await t.npc("Grubble is Postmaster now. There is a cap. Do you like the cap? Do not touch the cap.")
			match await t.ask(["What's odd today?", "Show me the market.", "Goodbye."]):
				0: await t.npc("One odd thing a day. Today it is: %s. Grubble does not know where it came from. Grubble does not say \"from\"." % DB.item_name(odd_thing()).to_lower())
				1: t.leave(); Game.hud.open_shop("goblin_market")

## Hands over every letter that has not been delivered and that the player does not have. True if there were any.
static func give() -> bool:
	var any := false
	for who: String in MAIL:
		if not North.has_bit("mail_done", MAIL.keys().find(who)) and not Game.owns(MAIL[who][0]): Game.give(MAIL[who][0]); any = true
	if flag("reeve_mail") == 0 and not Game.owns("mail_reeve"): Game.give("mail_reeve"); any = true
	return any

# ---------------------------------------------------------------- the letter with the black seal
static func reeve() -> void:
	Game.remove_item("mail_reeve")
	Game.flags["reeve_mail"] = 2
	Sfx.play("door", 0.6)
	Game.say("You push the letter under the door. For a while nothing happens. Then something on the other side picks it up, and sits down.", Color("#5a3a1a"))

static func open_reeve() -> void:
	Game.hud.choose("It is not addressed to you.", ["Break the seal.", "Leave it alone."], func(i: int) -> void:
		if i != 0 or not Game.remove_item("mail_reeve"): return
		Game.flags["reeve_mail"] = 1
		Game.say("It says: \"FINAL REMINDER (FIRST).\" There is nothing else on the page.", Color("#15110f"))
		Game.say("Then it folds itself up, very neatly, and is not in your hand any more.", Color("#5a3a1a")))

# ---------------------------------------------------------------- the postboxes
static func price() -> int: return 25 if Goals.claimed("greyoak", "easy") else 50
const TOOLS := ["_axe", "_pickaxe", "tinderbox", "knife", "hammer", "chisel", "needle", "saw", "net", "_rod", "lobster_pot", "harpoon", "rake", "spade", "seed_dibber", "shears", "lantern"]

static func act(o: WorldObject, opt: String) -> void:
	match o.id:
		"goblin_postbox":
			if opt == "Look-at": Game.say("GOBLIN POST. PUT THING IN. THING GOES TO BANK. %d COINS. NO BEES." % price() if Quest.done("post") else "It says GOBLIN POST. Something inside is breathing. A banker in Hearthmoor might know more."); return
			if not Quest.done("post"): Game.say("You hold a letter near the slot. A small green hand comes out and feels about for it. Better not, for now."); return
			if Game.free_slots() == Game.INV_SIZE: Game.say("You have nothing to post."); return
			Game.hud.choose("Goblin post, %d coins a trip." % price(), ["Post everything but tools, food and coins.", "Post everything but coins.", "Nothing."], func(i: int) -> void: if i < 2: send(i == 0))
		"goblin_stall": odd_thing(); Game.hud.open_shop("goblin_market")
		"framed_threat": Game.say("\"Behave. Or else. Rhea.\" Somebody has drawn a small heart in the corner of the frame.", Color("#5a3a1a"))
		"letterbox": Game.say(["A letter that says HELLO. It is from the next tent.", "A bill for one goat. Somebody has written NO across it.", "A drawing of a horse, or a table.", "Nothing yet. There is a cushion to sit on while you wait.", "A letter to the goblin who lives here, from himself. He seems well.", "\"DEAR SNIB. YOU IS STANDING ON MY FOOT. YOURS, GROT.\"" ].pick_random(), Color("#5a3a1a"))
		"snib_totem": Game.say("THE GREAT POST. Six boxes, for six kinds of letter: bills, love, sad, long, wet, and Snib's.")

static func send(keep: bool) -> bool:
	var list: Array = []
	for s: Variant in Game.inv:
		if s == null or s.id == "coins" or String(s.id).begins_with("mail_"): continue
		if keep and (DB.items[s.id].has("heal") or DB.items[s.id].has("potion") or TOOLS.any(func(k: String) -> bool: return String(s.id).ends_with(k))): continue
		if not s.id in list: list.append(s.id)
	return _ship(list)

static func send_one(item: String) -> void:
	if not Quest.done("post"): Game.say("Something in the box sniffs it, and gives it back."); return
	if item == "coins": Game.say("\"We is not that sort of post,\" says the box."); return
	_ship([item])

static func _ship(list: Array) -> bool:
	if list.is_empty(): Game.say("There is nothing in your satchel that you would want to post."); return false
	if not Game.remove_item("coins", price()): Game.say("It is %d coins. The hand comes out and waits." % price()); return false
	var n := 0
	for id: String in list:
		var k := Game.count(id)
		n += k
		Game.remove_item(id, k)
		Game.bank_add(id, k)
	Sfx.play("door", 0.5)
	Game.note("open", "postbox")
	Game.say("You post %s thing%s. There is a sound of small feet, going away very fast." % [Ui.commas(n), "" if n == 1 else "s"])
	if randf() < 0.05: Game.say(["A note comes out of the slot. It says: \"HEAVY.\"", "A note comes out of the slot. It says: \"NICE HAT IN BANK. NOT YOURS. JUST SAYING.\"", "A note comes out of the slot. It says: \"WE ONLY LICKED ONE.\""].pick_random(), Color("#5a3a1a"))
	return true

## The odd thing on the market stall changes every day.
static func odd_thing() -> String:
	var id: String = ODD[North.day() % ODD.size()]
	var stock: Array = DB.SHOPS.goblin_market.stock
	while stock.size() > 6: stock.pop_back()
	stock.append([id, 1])
	var now: Dictionary = Game.shop_stock.get("goblin_market", {})
	if not now.is_empty() and not now.has(id): now[id] = 1
	return id
