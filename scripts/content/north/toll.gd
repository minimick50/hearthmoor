extends RefCounted
## The snibs' toll. They put it up beside the road, not across it. Anybody who pays gets change, because that's what they've seen people do,
## and every toll buys one more slab of a road of their own.
## Game.flags: toll_days (how many days it has been paid on), toll_last (the last of them, as Hearth.today() + 1).
const North := preload("north.gd")
const SLABS := 4
const CHANGE := 4

static func days() -> int: return North.flag("toll_days")
static func paid() -> bool: return North.flag("toll_last") == Hearth.today() + 1

static func paint() -> void:
	for o: WorldObject in Game.world.of("snib_slab"): o.visible = int(o.data.slab) < days()

static func act(o: WorldObject, opt: String) -> void:
	if o.id == "snib_slab": Game.say("SLAB NUMBER %d, it says, in chalk. PLEASE WALK ON IT." % (int(o.data.slab) + 1)); return
	if opt == "Look-at": Game.say("TOLE. ONE COIN. The road goes past about eight steps away. A lot of thought has gone into where to stand.", Color("#5a3a1a")); return
	pay()

## True if they took it.
static func pay() -> bool:
	if paid(): Game.say("You've paid today. They wave you through. You weren't going through, but you go through."); return false
	if not Game.has("coins"): Game.say("You haven't got a coin. They look sorrier about it than you do."); return false
	Game.remove_item("coins", 1)
	Game.flags["toll_last"] = Hearth.today() + 1
	Game.flags["toll_days"] = days() + 1
	Game.note("toll", "snib_toll")
	Sfx.play("coins")
	Game.give("coins", CHANGE)
	Game.say("Nobody has ever got this far with them before. There's a meeting." if days() == 1 else "You pay your coin. It goes in the jar, and everybody looks at it.")
	Game.say("They give you your change. It's %d coins." % CHANGE)
	if days() < SLABS: Game.say("They've bought some road with it. It's one slab long." if days() == 1 else "Another slab goes down. That's %d." % days())
	elif days() == SLABS: Game.say("The last slab goes down. It's a road. It doesn't go anywhere, and it's theirs.", Color("#7f0000")); Game.add_xp("noticing", 120.0)
	paint()
	var near: Array = Game.world.npcs.filter(func(n: Npc) -> bool: return n.id == "toll_snib" and not n.dead)
	if not near.is_empty(): (near.pick_random() as Npc).say(["You may go PAST!", "Mind the road!", "Next, please!"].pick_random())
	return true

static func talk(t: Talk) -> void:
	if paid(): await t.npc(["You has paid. You may go past. Go on. Go PAST.", "You is our best customer. You is also the others.", "The jar is heavy now. We takes turns holding it."].pick_random()); return
	if days() >= SLABS: await t.npc(["You see our road? It has a start AND an end.", "Somebody walked on it Tuesday. It was us. It was lovely."].pick_random())
	elif days() > 0: await t.npc("You come back! We has %d slab%s. A road needs four. We measured the other one." % [days(), "" if days() == 1 else "s"])
	else:
		await t.npc("Stop! This is a toll. One coin.")
		await t.me("What's it a toll on?")
		await t.npc("The road.")
		await t.me("The road's over there.")
		await t.npc("We has noticed. Everybody goes over there. It's very rude.")
	match await t.ask(["Here's a coin.", "Couldn't you move the toll?", "Goodbye."]):
		0:
			if not pay() and not Game.has("coins"): await t.npc("No coin? Then you isn't allowed past. You can go round.")
			else: await t.npc("A customer. GRUBBLE WILL NOT BELIEVE IT.")
		1:
			await t.npc("It took all day to put up. The road can move.")
