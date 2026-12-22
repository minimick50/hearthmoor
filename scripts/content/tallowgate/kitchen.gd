extends RefCounted
## Crumb's restaurant. Customers never say what they want, only how they feel about it.

const DISHES := {
	"Baked trout": ["Something that used to swim and would rather not talk about it.", "I want to be looked at while I eat."],
	"Baked potato": ["Whatever is brown and hot and came out of the ground.", "It should have a jacket. I don't, and look at me."],
	"Cake": ["I am not hungry. I am sad.", "It's my birthday and nobody has said anything."],
	"Bread and butter": ["Whatever is cheapest, and then the bill.", "I'd like to hear a crust."],
	"Boiled egg": ["Something that was nearly somebody.", "I'll need a very small spoon."],
	"Onion soup": ["I would like to cry, but for a reason.", "Something with layers. In a bowl."],
	"Steak": ["It should have had a name.", "I want to hear it was told about me."],
	"Strawberries": ["Red, sweet, and wearing its seeds on the outside.", "Something I could eat on a lawn."],
	"Cabbage": ["My doctor chose it. I am being punished.", "Green. I'd like it to squeak."],
	"Lobster": ["Something expensive that puts up a fight.", "I'll need a hammer and a bib."],
	"Glass of milk": ["I'm not eating. I'm waiting for my teeth.", "White, cold, and no trouble to anyone."],
	"Roast chicken": ["A bird that has stopped arguing.", "Two of us want a leg and we've brought a third."]}
const MITTS := [50, 150, 400, 900, 2000]

## What the last customer said.
static var clue := ""

static func served() -> int: return int(Game.flags.get("dishes", 0))

## Eight orders. Returns how many were right.
static func shift(t: Talk) -> int:
	var names: Array = DISHES.keys()
	var todo: Array = names.duplicate()
	todo.shuffle()
	var right := 0
	for i in 8:
		var dish: String = todo[i]
		var pick: Array = [dish]
		while pick.size() < 4:
			var other: String = names.pick_random()
			if not other in pick: pick.append(other)
		pick.shuffle()
		clue = DISHES[dish].pick_random()
		await t.note("Table %d: \"%s\"" % [i + 1, clue])
		if pick[await t.ask(pick)] == dish:
			right += 1
			Game.flags["dishes"] = served() + 1
			Game.note("cook", "order")
			Sfx.play("cook", 0.6)
		else:
			Sfx.play("block", 0.6)
			await t.npc("It's back. They wanted %s. Obviously." % dish.to_lower())
	return right

static func _mitts(t: Talk) -> void:
	for i in MITTS.size():
		if served() < MITTS[i] or int(Game.flags.get("mitts", 0)) > i: continue
		Game.flags["mitts"] = i + 1
		Game.give("mitts_%d" % (i + 1))
		await t.item("mitts_%d" % (i + 1), "%d dishes. Crumb gives you a pair of oven mitts, without looking at you." % MITTS[i])

static func talk(t: Talk) -> void:
	match Quest.stage("crumb"):
		0:
			await t.npc("Taste it. No. TASTE it.")
			await t.me("It's very good.")
			await t.npc("It's a disaster. The critic comes tonight and my staff left at lunch. During lunch.")
			if await Quest.offer(t, "crumb", "I can cook."): await t.npc("Can you? Bring me a cooked trout, an onion and three strawberries. Don't ask what for. It's art.")
		1:
			if not await t.take([["trout", 1], ["onion", 1], ["strawberry", 3]]): await t.npc("One trout, cooked. One onion. Three strawberries. The greengrocer's on the square, and the fish are in the canal."); return
			await t.npc("Trout in an Embarrassing Sauce. It's red because it's embarrassed. Good. Now go and see what the tables want.")
			Quest.to("crumb", 2)
			await _evening(t)
		2: await _evening(t)
		3: await _critic(t)
		_:
			await t.npc("You again. Good. Table four says it's cold.")
			await t.me("It's a salad.")
			await t.npc("Then warm it up and call it something else.")
			while await t.ask(["I'll work a shift. (Eight orders)", "How am I doing?", "Goodbye."]) < 2:
				await t.note("You have served %s dishes. Mitts are given at 50, 150, 400, 900 and 2,000." % Ui.commas(served()))
				if await t.ask(["Start the shift.", "Not now."]) != 0: return
				var right := await shift(t)
				Game.add_xp("cooking", right * (12.0 + Game.lvl("cooking") * 1.2))
				Game.give("coins", right * 15)
				await t.npc("%d out of eight. %s" % [right, "Don't let it go to your head. There's a hat there." if right == 8 else ("They'll live." if right > 4 else "Table two has started writing a letter.")])
				await _mitts(t)

static func _evening(t: Talk) -> void:
	if await t.ask(["Open the doors.", "Give me a minute."]) != 0: return
	var right := await shift(t)
	if right < 6: await t.npc("%d out of eight. We'll say the kitchen caught fire, and start again." % right); return
	await t.npc("%d out of eight! I've had staff with legs who did worse. Only the critic left." % right)
	Quest.to("crumb", 3)
	await _critic(t)

static func _critic(t: Talk) -> void:
	await t.note("The critic is a very large man in a very small false moustache. He looks at the Trout in an Embarrassing Sauce for some time.")
	await t.note("\"It is red,\" he writes. \"It was sorry. So was I.\" He eats the plate as well.")
	await t.npc("He ate the plate. Nobody has ever eaten the plate. Come back whenever you want a shift. I'll shout, but I'll mean it nicely.")
	Quest.finish("crumb")
	await _mitts(t)
