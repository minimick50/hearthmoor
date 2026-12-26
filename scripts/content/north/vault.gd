extends RefCounted
## Honour Among Thieves, Mostly: the lock, the robbery you can repeat, and the fight with Red Nan.
## Game.flags: colm_free (1 Colm left, 0 he cooks), vault_best (most boxes in one go), vault_runs.
const North := preload("north.gd")
const Map := preload("map.gd")
const CODE := [4, 1, 7]
const SCRATCHES := ["504: one number right, but in the wrong place.", "741: all three right, and all in the wrong place.", "360: nothing right at all.", "651: one number right, but in the wrong place."]
const DOORSTEP := Vector2i(109, 88)

static func flag(k: String) -> int: return North.flag(k)
static func box() -> Rect2i: return Map.cave_at("Red Nan's Vault")
static func den() -> Rect2i: return Map.cave_at("Nan's Back Room")
static func hall() -> Vector2i: return box().position + Vector2i(5, 8)
static func staff() -> bool: return Quest.done("thieves") or Quest.stage("thieves") >= 4 or (Game.equip.has("head") and Game.equip.head.id == "bandit_coif")

static func reset() -> void:
	_lights.clear()
	_job.clear()
	_nan = null
	_kegs.clear()
	if is_instance_valid(panel): panel.queue_free()
	panel = null
	_lamps(true)

# ---------------------------------------------------------------- things to click
static func act(o: Entity, opt: String) -> bool:
	match o.id:
		"vault_stairs":
			if staff(): return false
			Game.say("Nan looks up. \"Staff only, love.\" She goes on looking up until you've gone away from it." if not Quest.active("thieves") else "Nan looks up. Without the hood, you're not staff.")
		"vault_door":
			if opt == "Open": _door(); return true
			for s: String in SCRATCHES: Game.say(s, Color("#5a3a1a"))
		"strongbox": _crack(o as WorldObject)
		"rope_out": _leave()
		"back_out": return false
		"nan_keg": _kick(o as WorldObject)
	return true

static func _door() -> void:
	match Quest.stage("thieves"):
		0, 1: Game.say("It's shut, and it looks good at it.")
		2: _lock()
		3: Game.say("Forty receipts' worth of nothing. Nan ought to see them.")
		4, 6: Game.say("The vault is empty. It echoes. There's a smaller door at the back, with a light under it.")
		5: Game.hud.choose("Nan is waiting in the back room.", ["Go in.", "Not yet."], func(i: int) -> void: if i == 0: fight())
		_: Game.hud.choose("Nan's vault. (Best so far: %d of 4 boxes)" % flag("vault_best"), ["Rob it. (Level 38 Sleight)", "Fight Red Nan. (One vault token)", "How does this work?", "Leave it."], _picked)

static func _picked(i: int) -> void:
	match i:
		0: rob()
		1:
			if Game.remove_item("vault_token"): fight()
			else: Game.say("You need a vault token. Cutthroats carry them, and there are some in the vault.")
		2:
			Game.say("Four rooms, three minutes. The night watch carry lights. Don't stand in the light.", Color("#5a3a1a"))
			Game.say("Crack the strongbox, then take the rope out or go on to the next room. If you're caught, you lose the bag.", Color("#5a3a1a"))

static var panel: LockPanel
static func _lock() -> void:
	if is_instance_valid(panel): return
	panel = LockPanel.new()
	Game.hud.root.add_child(panel)
	panel.position = Vector2(maxf(8.0, (Game.hud.root.size.x - 300) / 2.0), 60)
	panel.start(try_code)

static func try_code(d: Array) -> void:
	if not Quest.at("thieves", 2): return
	if d != CODE: Sfx.play("block"); Game.say("%d, %d, %d. The wheel turns half way and stops. The scratches on the door might help." % d); return
	Sfx.play("door")
	Game.give("receipts")
	Quest.to("thieves", 3)
	Game.say("Four, one, seven. The door swings open without a sound. The vault is empty, and somebody has swept it.", Color("#7f0000"))
	Game.say("In the middle of the floor is a neat pile of receipts. \"Received with thanks.\"")

# ---------------------------------------------------------------- the robbery
const TIME := 300
## Where the watch walk in each room, counted from its corner: they go from point to point, for ever.
const ROUNDS := [[[[2, 1], [10, 1], [10, 9], [2, 9]]], [[[10, 9], [2, 9], [2, 1], [10, 1]], [[5, 5], [5, 1], [6, 1], [6, 9], [5, 9]]], [[[2, 1], [10, 1], [10, 9], [2, 9]], [[10, 9], [2, 9], [2, 1], [10, 1]]], [[[2, 1], [10, 1], [10, 9], [2, 9]], [[10, 9], [2, 9], [2, 1], [10, 1]], [[5, 5], [5, 1], [6, 1], [6, 9], [5, 9]]]]
const SHARE := [0.15, 0.20, 0.28, 0.37]
static var _job: Dictionary = {}
static var _lights: Array = []

static func robbing() -> bool: return not _job.is_empty()

static func rob() -> void:
	if robbing() or fighting(): return
	if not Actions.need("thieving", 38, "rob this vault"): return
	var b := box()
	for o in North.things("strongbox"): o.set_model("strongbox")
	_job = {"until": Game.ticks + TIME, "open": [], "watch": []}
	for n in 4:
		var r := Map.room(n)
		for w: Array in ROUNDS[n]:
			var at: Vector2i = b.position + r.position + Vector2i(w[0][0], w[0][1])
			var g := Game.world._add_npc("vault_guard", at, 0)
			g.temp = true
			g.scripted = true
			_job.watch.append({"npc": g, "way": w.map(func(p: Array) -> Vector2i: return b.position + r.position + Vector2i(p[0], p[1])), "to": 1, "dir": Vector2i(1, 0), "light": []})
	Game.hud.fade()
	Game.player.teleport(b.position + Map.room(0).position + Vector2i(0, 5))
	Game.world._wake()
	for g: Dictionary in _job.watch: _look(g)
	Game.say("The door shuts behind you. Three minutes. Keep out of the lights.", Color("#7f0000"))

## The time left and the boxes so far, at the top of the screen.
static var _clock: StatusLine
static func _show_clock() -> void:
	if DisplayServer.get_name() == "headless": return
	if not is_instance_valid(_clock):
		_clock = StatusLine.make()
	var left := maxi(0, int((int(_job.until) - Game.ticks) * DB.TICK))
	_clock.text = "%d:%02d     Boxes: %d of 4" % [left / 60, left % 60, _job.open.size()]

static func _reach() -> int: return 2 if Game.equip.has("hands") and Game.equip.hands.id == "burglar_gloves" else 3

## Works out which tiles somebody on watch can see, and draws the light.
static func _look(g: Dictionary) -> void:
	var out: Array = [g.npc.tile]
	var d: Vector2i = g.dir
	for k in range(1, _reach() + 1): for s in range(-1, 2):
		var t: Vector2i = g.npc.tile + d * k + Vector2i(d.y, d.x) * s
		if not Game.world.is_blocked(t): out.append(t)
	g.light = out
	if DisplayServer.get_name() == "headless": return
	if not g.has("glow"):
		var mi := MeshInstance3D.new()
		var q := PlaneMesh.new()
		q.size = Vector2(1, 1)
		mi.mesh = q
		mi.material_override = Models.see_through(Color("#ffe070"), 0.42)
		Game.world.effects.add_child(mi)
		g["glow"] = mi
	var mid: Vector2 = Vector2(g.npc.tile) + Vector2(0.5, 0.5) + Vector2(d) * (_reach() + 1) / 2.0
	var m: MeshInstance3D = g.glow
	m.scale = Vector3(3 if d.y != 0 else _reach(), 1, 3 if d.x != 0 else _reach())
	var to := Game.world.map.world_pos(mid.x, mid.y) + Vector3(0, 0.06, 0)
	if m.position.distance_to(to) > 3.0: m.position = to
	else: m.create_tween().tween_property(m, "position", to, DB.TICK * 1.6)

static func _patrol() -> void:
	for g: Dictionary in _job.watch:
		var n: Npc = g.npc
		var to: Vector2i = g.way[g.to]
		if n.tile == to: g.to = (g.to + 1) % g.way.size(); to = g.way[g.to]
		g.dir = Vector2i(signi(to.x - n.tile.x), 0) if to.x != n.tile.x else Vector2i(0, signi(to.y - n.tile.y))
		n.travel([n.tile + g.dir] as Array[Vector2i])
		_look(g)

static func _watch() -> void:
	var p: Player = Game.player
	if p.dying or not box().has_point(p.tile): _stop_job(); return
	var left := int(_job.until) - Game.ticks
	_show_clock()
	if left in [100, 50, 17]: Game.say("%d seconds left." % int(left * DB.TICK), Color("#7f0000"))
	if left <= 0: _caught("The door opens. It is Nan, with a candle and a list. \"Time,\" she says. She takes the bag."); return
	if Game.ticks % 2 == 0: _patrol()
	for g: Dictionary in _job.watch: if p.tile in g.light: (g.npc as Npc).say("Oi!"); _caught("The light stops on you. The night watch take the bag, turn you round, and see you out."); return

static func _caught(words: String) -> void:
	_stop_job()
	Game.hud.fade()
	Game.player.teleport(hall())
	Game.player.hurt(mini(2, Game.hp - 1))
	Sfx.play("stun")
	Game.say(words)

static func _stop_job() -> void:
	for g: Dictionary in _job.get("watch", []):
		if is_instance_valid(g.npc): Game.world.remove_npc(g.npc)
		if g.has("glow") and is_instance_valid(g.glow): (g.glow as Node).queue_free()
	_job.clear()
	if is_instance_valid(_clock): _clock.queue_free()
	_clock = null

static func _crack(o: WorldObject) -> void:
	if not robbing(): Game.say("Not like this. If you're going to rob her, do it properly: from the vault door."); return
	var n := int(o.data.room)
	if n in _job.open: Game.say("You've had this one. The rope is over there, or there's the next room."); return
	var p: Player = Game.player
	p.face_target = o
	Game.say("You put your ear to the lock.")
	p.start("use", 2, func() -> bool:
		if not robbing(): return false
		Sfx.play("click")
		if randf() > clampf(0.26 + (Game.cur("thieving") - 38) * 0.008 - n * 0.02, 0.18, 0.85): return true
		_job.open.append(n)
		o.set_model("strongbox_open")
		Sfx.play("steal")
		var lv := Game.lvl("thieving")
		Game.add_xp("thieving", (300.0 + lv * lv * 0.5) * SHARE[n])
		Game.say("Click. Into the bag. That's %d. %s" % [_job.open.size(), "Take the rope, or try the next room." if n < 3 else "That's the last one. Take the rope!"], Color("#7f0000"))
		return false)

static func _leave() -> void:
	if not robbing(): Actions.travel_fade(hall(), "You climb up, along a pipe, and down again. You're back in front of the vault door."); return
	var n: int = _job.open.size()
	if n == 0: Game.say("You leave with nothing, which is what you came with.")
	_stop_job()
	Actions.travel_fade(DOORSTEP, "")
	if n == 0: return
	var lv := Game.lvl("thieving")
	var coins := 0
	for k in n: coins += int(randi_range(70, 140) * (k + 1) * (0.7 + lv / 80.0))
	Game.give("coins", coins)
	var also: Array = []
	if n >= 2 and randf() < 0.5: also.append([["uncut_sapphire", 1], ["uncut_emerald", 1], ["silk", 2]].pick_random())
	if n >= 3: also.append([["chaos_rune", 12], ["nature_rune", 6], ["law_rune", 4], ["steel_bar", 3]].pick_random())
	if n >= 4: also.append([["vault_token", 1], ["uncut_ruby", 1], ["cobalt_bar", 1], ["death_rune", 8]].pick_random())
	if n >= 4 and randf() < (0.2 if not Game.owns("burglar_gloves") and flag("vault_runs") >= 12 else 0.05): also.append(["burglar_gloves", 1])
	for a: Array in also: Game.give(a[0], a[1])
	Game.flags["vault_best"] = maxi(flag("vault_best"), n)
	if n == 4: Game.flags["vault_runs"] = flag("vault_runs") + 1
	Game.event("steal")
	Game.note("steal", "vault_%d" % n)
	Sfx.play("coins")
	Game.say("You're out. %d coins%s." % [coins, "" if also.is_empty() else ", and " + ", ".join(also.map(func(a: Array) -> String: return "%s%s" % ["%d x " % a[1] if a[1] > 1 else "", Count.thing(a[0])]))], Color("#7f0000"))

# ---------------------------------------------------------------- Red Nan
static var _nan: Npc
static var _hit := false
static var _dark_until := 0
static var _was_dark := false
## Kegs with a lit fuse: {obj, h}.
static var _kegs: Array = []

static func fighting() -> bool: return is_instance_valid(_nan)

static func fight() -> void:
	if fighting() or robbing(): return
	var d := den().position
	Game.hud.fade()
	Game.player.teleport(d + Vector2i(10, 14))
	_nan = Game.world._add_npc("red_nan", d + Vector2i(10, 6), 6)
	_nan.temp = true
	_nan.def = _nan.def.duplicate()
	_nan.target = Game.player
	_nan.attack_cd = 5
	_hit = false
	_was_dark = false
	Game.world._wake()
	_nan.say("Mind the furniture.", 4.0)
	Game.say("Red Nan takes off her coat, folds it, and puts it on a chair. If you fall here, she'll have you carried out.", Color("#7f0000"))
	var tip := Game.count("coins") / 100
	if tip > 0: Game.remove_item("coins", tip); Game.say("While you were looking at the coat, she took %s coins off you." % Ui.commas(tip))

static func brain(n: Npc) -> bool:
	var p: Player = Game.player
	if n.hp < n.max_hp * 0.4 and not _was_dark:
		_was_dark = true
		_dark_until = Game.ticks + 14
		_lamps(false)
		n.def["acc"] = 16 if North.lit() else 160
		n.say("Lights out, boys.", 3.0)
		Game.say("The lamps go out. " + ("Your lantern doesn't." if North.lit() else "You can't see her. She can see you."))
	if Game.ticks % 17 != 0: return false
	n.say("Catch!")
	n.play("slash", 0.7)
	var at := p.tile
	var o := Game.world._add_object({"id": "nan_keg", "x": at.x, "z": at.y, "rot": 0})
	Hazard.strike(Hazard.around(at, 1), 5, 9, 16, "#ff7a20", func(h: bool) -> void: _boom(o, h))
	_kegs.append({"obj": o, "h": Hazard.live[-1]})
	n.attack_cd = 3
	return true

static func _boom(o: WorldObject, h: bool) -> void:
	if h: _hit = true
	Sfx.play("trap")
	_clear_keg(o)

static func _clear_keg(o: WorldObject) -> void:
	for k: Dictionary in _kegs.duplicate(): if k.obj == o: _kegs.erase(k)
	if not is_instance_valid(o): return
	if DisplayServer.get_name() != "headless": Game.world.burst(o.position + Vector3(0, 0.5, 0), Color("#ff9a30"), 24)
	Game.world.remove_object(o)

static func _kick(o: WorldObject) -> void:
	if not Actions.need("strength", 40, "kick a keg that far"): return
	for k: Dictionary in _kegs.duplicate():
		if k.obj != o: continue
		Hazard._end(k.h)
		_clear_keg(o)
		Game.player.model.play("slash", 0.5)
		Sfx.play("hit")
		if not fighting() or _nan.dead: return
		var dmg := mini(20, _nan.hp)
		_nan.hp -= dmg
		Game.world.hitsplat(_nan, dmg)
		_nan.say("That was MINE.")
		Game.say("You kick it back. It goes off under her chair.")
		if _nan.hp <= 0: Combat.kill(Game.player, _nan, "melee")
		else: Game.player.interact(_nan, "Attack")

static func _lamps(on: bool) -> void:
	var r: Array = World.CLIMATES.vaultdark
	r[5] = 0.62 if on else 0.16
	r[7] = 0.34 if on else 0.05

static func tick() -> void:
	if is_instance_valid(panel) and Game.player.tile.distance_to(hall()) > 7.0: panel.queue_free(); panel = null
	if robbing(): _watch()
	if not fighting():
		_nan = null
		return
	if _was_dark and Game.ticks >= _dark_until and _dark_until > 0:
		_dark_until = 0
		_lamps(true)
		_nan.def["acc"] = DB.NPCS.red_nan.acc
		Game.say("Somebody lights the lamps again.")
	if _nan.dead: return
	if not den().has_point(Game.player.tile): _stop_fight(); Game.say("\"Come back when you've finished running,\" says Nan. \"It's another token.\"" if Quest.done("thieves") else "\"I'll be here,\" says Nan.")
	elif _nan.target == null and not Game.player.dying: _nan.target = Game.player

static func _stop_fight() -> void:
	Hazard.clear()
	for k: Dictionary in _kegs.duplicate(): _clear_keg(k.obj)
	_kegs.clear()
	_lamps(true)
	if is_instance_valid(_nan) and not _nan.dead: Game.world.remove_npc(_nan)
	_nan = null

static func killed(n: Npc) -> void:
	if not fighting() or n != _nan: return
	_stop_fight()
	if not _hit: Game.note("kill", "red_nan_clean"); Game.say("Not one keg caught you.", Color("#7f0000"))
	if Quest.at("thieves", 5):
		Game.flags["colm_free"] = 1
		Quest.to("thieves", 6)
		Game.say("Nan sits down on the floor. \"Fine,\" she says. \"Take him. He was only here for the hats.\"", Color("#7f0000"))
	else: Game.say("\"Again next week?\" says Nan, from the floor.")

## Nobody loses anything in Nan's back room.
static func rescued() -> bool:
	if not fighting(): return false
	var p: Player = Game.player
	_stop_fight()
	Game.hp = Game.max_hp()
	p.dying = false
	p.model.shot = ""
	Game.hud.fade()
	p.teleport(DOORSTEP)
	Game.say("You wake up outside Nan's front door, with your hat on straight. You still have everything. She counted it.")
	Game.stats_changed.emit()
	return true

# ---------------------------------------------------------------- conversations
static func talk(t: Talk, who: String) -> void:
	if who == "nan": await _nan_talk(t)
	else: await _colm(t, who)

static func _colm(t: Talk, who: String) -> void:
	match Quest.stage("thieves"):
		0:
			await t.npc("I'm not here. Keep talking. Look at the washing.")
			await t.me("Why?")
			await t.npc("I only joined for the hats. Everyone has the same hat.")
			await t.npc("I want to leave, but my share's in Nan's vault. She keeps it there so that nobody leaves.")
			if await Quest.offer(t, "thieves", "I'll get your share."): await t.npc("You'll need a hat. If you've got the hood on, they'll take you for new staff. The cutthroats all have one. Ask one. Firmly.")
		1: await t.npc("Get a hood and put it on. Any cutthroat has one. They'll nod at you. You nod back. That's the whole interview.")
		2: await t.npc("The trapdoor's in her house. Don't run. Nobody on the staff runs. The lock takes three numbers. There are guesses scratched on the door.")
		3: await t.npc("Empty? What do you mean, empty? ...Does SHE know?")
		4: await t.npc("You showed her? What did she say? Did she say my name? Did she say it slowly?")
		5: await t.npc("You're going to fight Nan? For me? I'd have settled for a reference.")
		6:
			if flag("colm_free") == 1:
				await t.me("You can go. There's no share. There never was.")
				await t.npc("I can go? Just like that?")
				await t.npc("I know a lot about locks. I've been standing next to one for six years. I could... sell them. To people. On purpose.")
			else:
				await t.me("Nan says you can stay. You're the new camp cook.")
				await t.npc("I can't cook.")
				await t.me("She knows.")
				await t.npc("...Do I get a different hat?")
			Quest.finish("thieves")
			North.calm()
			Game.world.refresh_conditions()
		_:
			if who == "colm_free":
				await t.npc(["Locks, coifs and lanterns. I'm respectable now. I've got a receipt book.", "Nan came by. She bought a padlock. I was so proud."].pick_random())
				if await t.ask(["Show me the shop.", "Goodbye."]) == 0: t.leave(); Game.hud.open_shop("colm")
			else: await t.npc(["It's stew. It's always stew. Don't look at it, it knows.", "I do get a different hat. It's got a bobble."].pick_random())

static func _nan_talk(t: Talk) -> void:
	match Quest.stage("thieves"):
		0, 1: await t.npc("It's not stealing if they weren't using it properly. Were you using that properly?")
		2:
			if staff(): await t.npc("New, are you? Vault's down there. Dust it. Don't open it. If it's open, you didn't do it.")
			else: await t.npc("You're not staff. You haven't got the hat.")
		3:
			if not Game.has("receipts"): Game.give("receipts"); await t.note("You go down and pick the receipts up again. They were in a neat pile. They always are.")
			await t.me("The vault's empty. There's only this.")
			await t.item("receipts", "Nan reads the first one. Then she reads all of the others. It takes some time.")
			await t.npc("Four hundred thousand coins. He even left the box tidy.")
			await t.me("Who did?")
			await t.npc("I don't know. A thin man. He was very polite about it. He asked if I'd like to be remembered. I said no. He looked so sorry.")
			await t.npc("The lads mustn't know. If they find out that there's no share, there's no gang. So. What were you doing in my vault?")
			Quest.to("thieves", 4)
			await _side(t)
		4: await _side(t)
		5:
			await t.npc("Through the vault, in the back. I'll be along. I'm only doing my hair.")
			if await t.ask(["I'm on my way.", "I've thought again. You can keep him."]) == 1: await _keep(t)
		6: await t.npc("Go and tell him, then. Tell him to wash his hands first." if flag("colm_free") == 0 else "He can go. Don't make me say it twice. It hurt the first time.")
		_:
			await t.npc(["We're filling it up again. Rob it if you like. It keeps the watch awake.", "If you find that polite man, don't hurt him. Bring him here. I'll hurt him.", "You fight like somebody who pays for things."].pick_random())
			if await t.ask(["How do I get another fight?", "Goodbye."]) == 0: await t.npc("One vault token, at the vault door. It's for the furniture. Bring a lantern. If you see a keg, kick it, or be somewhere else.")

static func _side(t: Talk) -> void:
	var i := await t.ask(["I came for Colm. He wants to leave, and I'm taking him.", "Colm sent me. He wants out. I thought you should know.", "Give me a minute."])
	if i == 2: await t.npc("One minute. I'm counting. I'm good at it. I haven't got anything else to count."); return
	if i == 0:
		await t.npc("Are you. Well. Nobody leaves for nothing. Back room, through the vault. We'll settle it like thieves.")
		await t.npc("I throw kegs. Kick them back, if you can, or be somewhere else. I'm telling you because it's more fun.")
		if Game.combat_level() < FAIR: await t.npc("What are you, a %d? I've had forties run out of here without their hats. Eat first. Or come and tell me I can keep him." % Game.combat_level())
		Quest.to("thieves", 5)
		return
	await _keep(t)

## About what somebody has to be to beat Nan, if they keep off the kegs.
const FAIR := 40

static func _keep(t: Talk) -> void:
	await t.npc("Colm? Quiet Colm? He's been here for six years, and I thought he was a coat stand.")
	await t.npc("He can't leave. He knows it's empty. But I won't hurt him. I'll make him cook. That way it hurts everyone.")
	Game.flags["colm_free"] = 0
	Quest.to("thieves", 6)
