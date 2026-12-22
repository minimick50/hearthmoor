extends RefCounted
## What the Spiders Kept: the Rootcellar, its webs and bundles, the great web, and the Broodmother.
## Game.flags: webs (bits of burned walls), bundles (cut in the quest), pim_home (1 went home, 0 opened a shop).
const North := preload("north.gd")
const Map := preload("map.gd")

static func flag(k: String) -> int: return North.flag(k)
static func box() -> Rect2i: return Map.cave_at("The Rootcellar")
static func web_box() -> Rect2i: return Rect2i(box().position + Map.GREAT_WEB.position, Map.GREAT_WEB.size)
static func lair_box() -> Rect2i: return Rect2i(box().position + Map.LAIR.position, Map.LAIR.size)

static func reset() -> void:
	_mother = null
	_up = false
	_way.clear()
	_shown = -100

static func act(o: Entity, opt: String) -> bool:
	match o.id:
		"elder_hollow":
			if opt == "Look-up": Game.say("The crown broke off long ago. There is a boot in one of the branches. There is no way to know whose."); return true
			if not Quest.started("spiders"): Game.say("A stair goes down between the roots. The dark at the bottom of it moves. Old Wendel, over there, is shaking his head."); return true
			if not North.lit(): Game.say("It is as dark as the inside of a boot. You want a lantern. Nettie's marsh light would do, or the one they sell at the pithead."); return true
			return false
		"web_wall_1", "web_wall_2", "web_wall_3":
			if opt == "Look-at": Game.say("It is thicker than your arm in places. A lit candle would do it. You need a tinderbox, too."); return true
			_burn(o as WorldObject)
		"bundle": _cut(o as WorldObject)
		"web_strand":
			if Quest.stage("spiders") > 3: Game.say("Cut, and quite safe. It still hums a little."); return true
			show_way()
		"brood_nest": _shake()
	return true

# ---------------------------------------------------------------- walls of web, and what hangs behind them
static func _burn(o: WorldObject) -> void:
	if not Game.has("candle"): Game.say("You need a candle. Pull it with your hands and you would be here for a very long time."); return
	if not Game.has("tinderbox"): Game.say("You need a tinderbox to light the candle."); return
	var n := int(o.id.right(1)) - 1
	Game.flags["webs"] = flag("webs") | (1 << n)
	Game.player.model.play("use", 0.8)
	Sfx.play("fire")
	if DisplayServer.get_name() != "headless": for i in 3: Game.world.burst(o.position + Vector3(i - 1, 1.2, 0), Color("#ffa040"), 16)
	Game.world.refresh_conditions()
	Game.say(["The web goes up like paper. Behind it, a great many small feet decide to be somewhere else.", "It burns in a ring, from the middle out. A dozen buttons drop on the floor.", "The hem goes last. It was very neat work, and you feel bad about it."][n])
	if flag("webs") & 7 == 7 and Quest.at("spiders", 1): Quest.to("spiders", 2)

static func _cut(o: WorldObject) -> void:
	if o.depleted: return
	Game.player.model.play("slash", 0.6)
	Sfx.play("hit", 0.6)
	o.deplete(90)
	Game.note("search", "bundle")
	if Quest.at("spiders", 2):
		Game.flags["bundles"] = flag("bundles") + 1
		match flag("bundles"):
			3: North.chat(null, _salesman)
			5:
				Game.give("pims_boot")
				Quest.to("spiders", 3)
				Game.say("There is nobody in this one. There is a boot. It is a left boot, and somebody has polished it this week.", Color("#7f0000"))
			_: _wake_husk(o); Game.say("The bundle opens its eyes. It is not Pim, and it is cross about it.")
		return
	var r := randf()
	if r < 0.30: _wake_husk(o); Game.say("Somebody was asleep in there.")
	elif r < 0.75: var n := randi_range(1, 2); Game.give("spidersilk", n); Game.say("Empty. You wind up %s of good silk." % ("one length" if n == 1 else "two lengths"))
	elif r < 0.97: Game.give("coins", randi_range(40, 260)); Game.say("No one you know. They had some coins, and no more use for them.")
	else: Game.give("scrap_medium" if randf() < 0.3 else "scrap_easy"); Game.say("There is a scrap of paper pinned to the inside.")

static func _wake_husk(o: WorldObject) -> void:
	var n := Game.world._add_npc("husk_out", o.tile + Vector2i(0, 1), 5)
	n.temp = true
	n.target = Game.player
	n.attack_cd = 3
	Game.world._wake()

static func _salesman(t: Talk) -> void:
	await t.note("The bundle splits. A man in a good suit falls out of it, stands up, and holds out his hand.")
	await t.other("salesman", "Tidmarsh, of Tidmarsh and Daughters. Have you thought about what would happen if something happened?")
	await t.me("How long have you been in there?")
	await t.other("salesman", "Since Thursday. It gave me time to think. Mostly about travel insurance.")
	Game.give("policy")
	await t.item("policy", "He gives you a policy. It covers everything except spiders. Then he leaves, quite quickly.")
	await t.other("salesman", "First year's free! Mind the second bundle on your left. He bit me.")

# ---------------------------------------------------------------- the great web
## The safe strand in each of the seven rows, counted from the south.
static var _way: Array = []
static var _shown := -100

static func way() -> Array:
	if _way.is_empty():
		var c := randi_range(1, 3)
		for i in 7:
			_way.append(c)
			c = clampi(c + [-1, 0, 1, 1, -1].pick_random(), 0, 4)
	return _way

static func _strand(row: int, col: int) -> WorldObject: return Game.world.object_at(web_box().position + Vector2i(col, 6 - row))

## The safe strands tremble one after the other.
static func show_way() -> void:
	if Game.ticks - _shown < 16: return
	_shown = Game.ticks
	Sfx.play("magic", 0.5)
	var list := way()
	for r in 7:
		Game.world.later(1 + r * 2, func() -> void: var s := _strand(r, list[r]); if s: s.set_model("web_strand_lit"))
		Game.world.later(4 + r * 2, func() -> void: var s := _strand(r, list[r]); if s: s.set_model("web_strand"))

static func _on_web() -> void:
	var p: Player = Game.player
	var b := web_box()
	if p.dying: return
	# Close enough to see it for the first time.
	if Quest.at("spiders", 3) and p.tile.y >= b.end.y and p.tile.y < b.end.y + 3 and absi(p.tile.x - b.position.x - 2) < 5 and _shown < 0:
		Game.say("The great web. As you come near, some of the strands tremble, one after the other. Watch. Then step on the same ones.", Color("#5a3a1a"))
		show_way()
	if lair_box().has_point(p.tile) and Quest.at("spiders", 3):
		Quest.to("spiders", 4)
		Game.say("You are across. Nothing woke up. Above you, something the size of a hay cart breathes in, and out.")
	if not b.has_point(p.tile) or Quest.stage("spiders") > 3: return
	var row := b.end.y - 1 - p.tile.y
	if way()[row] == p.tile.x - b.position.x: return
	p.teleport(Vector2i(b.position.x + 2, b.end.y + 1))
	p.hurt(mini(2, Game.hp - 1))
	Sfx.play("trap")
	Game.say("The strand twangs. Every other strand in the room answers it. You are flung back, and small feet come running.")
	for i in 2:
		var n := Game.world._add_npc("brood_young", p.tile + Vector2i(i * 2 - 1, 1), 5)
		n.temp = true
		n.target = p
	Game.world._wake()
	_shown = -100
	Game.world.later(3, show_way)

# ---------------------------------------------------------------- the Broodmother
static var _mother: Npc
static var _touched := false
static var _climbs := 0
static var _up := false
static var _up_since := 0

static func _shake() -> void:
	if is_instance_valid(_mother) and not _mother.dead: Game.say("You have her attention."); return
	if Quest.stage("spiders") == 5 or Quest.stage("spiders") == 6: Game.say("It is quiet. Somebody is humming in the room behind."); return
	if Quest.stage("spiders") < 4: Game.say("Best not. You have not even crossed her web properly."); return
	_mother = Game.world._add_npc("broodmother", lair_box().position + Vector2i(9, 7), 5)
	_mother.temp = true
	_touched = false
	_climbs = 0
	_up = false
	_mother.target = Game.player
	_mother.attack_cd = 4
	Game.world._wake()
	Sfx.play("trap")
	Game.say("You shake the nest. The roof lets go of something, and it lands on all eight feet.", Color("#7f0000"))

static func brain(n: Npc) -> bool:
	var hit := func(h: bool) -> void:
		if not h: return
		_touched = true
		Game.player.stop()
		Game.player.stunned = 3
		Game.say("The thread wraps round your legs. You are stuck.")
	if n.hp < n.max_hp * (2 - _climbs) / 3.0 and _climbs < 2:
		_climbs += 1
		_up = true
		_up_since = Game.ticks
		n.scripted = true
		n.visible = false
		n.face_target = null
		if Game.player.target == n: Game.player.stop()
		Sfx.play("trap")
		Game.say("She goes straight up into the roof. Then it starts to rain spiderlings.")
		for d: Vector2i in [Vector2i(-3, 0), Vector2i(3, 0), Vector2i(0, 3), Vector2i(1, -3)]:
			var t := Game.player.tile + d
			if Game.world.is_blocked(t) or not lair_box().has_point(t): t = Game.player.tile + Vector2i(0, 1)
			var y := Game.world._add_npc("brood_young", t, 8)
			y.temp = true
			y.target = Game.player
		Game.world._wake()
		return true
	if Game.ticks % 18 == 0:
		n.play("attack", 0.8)
		n.say("Hsss.")
		Hazard.strike(Hazard.line(n.center_tile(), Game.player.tile, 9, 3), 3, 4, 9, "#e8e8f8", hit)
		n.attack_cd = 5
		return true
	return false

static func _young() -> Array: return Game.world.npcs.filter(func(n: Npc) -> bool: return n.id == "brood_young" and not n.dead)

static func tick() -> void:
	if not Game.world.in_depths: return
	if not box().has_point(Game.player.tile):
		if is_instance_valid(_mother): _dismiss()
		return
	_on_web()
	if not is_instance_valid(_mother): return
	if not lair_box().grow(1).has_point(Game.player.tile) or Game.player.dying: _dismiss(); Game.say("Behind you, something heavy goes back up into the roof."); return
	if _up and (_young().is_empty() or Game.ticks - _up_since > 60):
		_up = false
		_mother.visible = true
		_mother.scripted = false
		_mother.target = Game.player
		_mother.attack_cd = 3
		Game.say("She drops back down. She has counted them.")

static func _dismiss() -> void:
	Hazard.clear()
	for n in Game.world.npcs.duplicate(): if n == _mother or n.id == "brood_young": Game.world.remove_npc(n)
	_mother = null
	_up = false

static func killed(n: Npc) -> void:
	if not is_instance_valid(_mother) or n != _mother: return
	Hazard.clear()
	for y in _young(): Game.world.remove_npc(y)
	_mother = null
	if not _touched: Game.note("kill", "broodmother_clean"); Game.say("Not one thread touched you.", Color("#7f0000"))
	if Quest.at("spiders", 4):
		Quest.to("spiders", 5)
		Game.say("She folds up, one leg at a time. In the quiet, somebody behind the back wall stops humming, and starts again.", Color("#7f0000"))

# ---------------------------------------------------------------- the brothers
static func talk(t: Talk, who: String) -> void:
	if who == "wendel": await _wendel(t)
	elif Quest.done("spiders"): await _shop(t, who)
	else: await _pim(t)

static func _wendel(t: Talk) -> void:
	match Quest.stage("spiders"):
		0:
			await t.npc("That one drops branches on purpose. I've seen it look down first.")
			match await t.ask(["What about this big dead one?", "Goodbye."]):
				0:
					await t.npc("The Hollow. My brother Pim went down there for firewood. It's dry, down there. He's been a while.")
					await t.me("How long is a while?")
					await t.npc("Forty years. I've started to worry.")
					if await Quest.offer(t, "spiders", "I'll go down and look."): await t.npc("Take a lantern, and a candle for the webs. And if you see him, tell him the kettle's boiled dry.")
		1: await t.npc("A lantern to see by. A candle and a tinderbox for the webs. And don't let that tree catch you looking worried.")
		2: await t.npc("Wrapped up, are they? He never liked a tight collar. Cut them down gently.")
		3:
			await t.me("I found a boot.")
			await t.npc("Left foot. That's Pim's. He always polished the left one. He said that people come at you from the left.")
		4, 5: await t.npc("There was a noise, just now. The oaks all pretended that it wasn't them.")
		6:
			if flag("pim_home") == 1:
				await t.npc("You're late.")
				await t.other("pim_home", "I stopped to talk to someone.")
				await t.npc("Did you get the firewood?")
				await t.other("pim_home", "...No.")
				await t.npc("Typical.")
				await t.note("They stand there for some time, not quite looking at each other. Then Old Wendel goes in and puts the kettle on.")
			else:
				await t.me("He's fine. He's opened a shop. He sells silk.")
				await t.npc("A shop. Down there. He never asked me. ...Does he do socks?")
				await t.note("He goes to the top of the stair and shouts down it. After a while, somebody shouts back.")
			Quest.finish("spiders")
			Game.world.refresh_conditions()
			await t.npc("I'm obliged to you. Go up and down as you like. The tree won't stop you. I've had a word with it.")
		_: await t.npc(["Forty years, and he still won't admit that he forgot the firewood.", "That birch is copying me.", "I told the oak about Pim. It said nothing. It's jealous."].pick_random())

static func _pim(t: Talk) -> void:
	if Quest.stage("spiders") < 5: await t.npc("Shh. She's asleep. Come back when she's... when it's quieter."); return
	if Quest.at("spiders", 6): await t.npc("You go on ahead and tell him. I'll just finish this row."); return
	await t.npc("Oh. Hello. Did you see her? She was here a minute ago.")
	await t.me("She was going to eat me.")
	await t.npc("She was a very good listener.")
	await t.me("Are you Pim? Your brother is worried about you.")
	await t.npc("Is he? I only came down for some firewood. Is it still raining?")
	await t.me("That was forty years ago.")
	await t.npc("So it might have stopped.")
	var i := await t.ask(["Come home. Your brother has the kettle on.", "Stay, if you like. People would pay for that silk."])
	Game.flags["pim_home"] = 1 if i == 0 else 0
	Quest.to("spiders", 6)
	if i == 0:
		await t.npc("Home. Yes. I'll need my boots. I've only got the one. ...You've got the other one!")
		Game.remove_item("pims_boot")
		await t.npc("I'll bring my wool. It isn't wool. You go and tell him. I need a minute to think of what to say.")
	else:
		await t.npc("Pay? For this? I've got eleven rooms of it. I've got a door made of it.")
		await t.npc("I'll put a table out at the bottom of the stairs. Tell Wendel that I'm not lost. I'm in trade.")

static func _shop(t: Talk, who: String) -> void:
	await t.npc((["It did stop raining, then. I'd got used to thinking of it.", "Wendel talks to the trees. I used to talk to a spider. We're a quiet family, really."] if who == "pim_home" else ["Best silk there is. I collect it in the mornings, before they're up.", "Mind the third step. She never liked the third step."]).pick_random())
	match await t.ask(["Show me the silk.", "What can I make with it?", "Goodbye."]):
		0: t.leave(); Game.hud.open_shop("pim")
		1: await t.npc("Twist it with a needle and it makes a bowstring that never minds the damp. Weave it, and it's a robe: hood, top and skirt.")
