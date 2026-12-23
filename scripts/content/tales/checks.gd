extends RefCounted
## Plays the four tales from start to finish.
const D := preload("res://scripts/content/delves/rows.gd")

static func objs(id: String) -> Array: return Game.world.objects.filter(func(o: WorldObject) -> bool: return o.id == id)

static func run(t: Node, k: Pack) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	t.check(objs("tl_note").size() == 3 and objs("tl_crack").size() == 3, "notes and cracks are in place")

	# ------------------------------------------------ One Signature Too Many
	t.fresh(10)
	await t.talk("tr_bettany", {"Goodbye": 1})
	await t.talk("tr_bettany", {"join the guild": 1, "get them signed": 1})
	t.check(Quest.at("ropes", 1), "a form")
	Game.note("order", "mining"); Game.note("mend", "bench")
	for i in 10: Game.note("post"); Game.note("drill", "attack")
	t.check(k._signed(), "four signatures")
	await t.talk("tr_bettany", {})
	t.check(Quest.at("ropes", 2), "and a fifth")
	await t.talk("tr_bettany", {"know who": 1, "In your sleep": 1})
	t.check(Quest.at("ropes", 2), "no accusing people without asking round first")
	await t.talk("tr_hob", {})
	await t.talk("tr_serjeant", {})
	var bench: WorldObject = objs("tr_bench")[0]
	t.near(bench)
	p.interact(bench, "Enchant")
	t.ticks(3)
	Game.hud.close_windows()
	p.stop()
	t.check(k.flag("tl_clues") == 7, "three clues: %d" % k.flag("tl_clues"))
	await t.talk("tr_bettany", {"know who": 1, "A mouse": 1})
	t.check(not Quest.done("ropes"), "it was not a mouse")
	await t.talk("tr_bettany", {"know who": 1, "In your sleep": 1})
	t.check(Quest.done("ropes") and Game.has("tr_guild_hat") and int(Game.flags.tr_chits) == 20, "in the guild, twice")

	# ------------------------------------------------ Down and Out
	t.fresh(28)
	await t.talk("dl_orla", {"Goodbye": 1})
	t.check(not t.npc("tl_perkin").present(), "Perkin is missing")
	await t.talk("dl_orla", {"look worried": 1, "look for him": 1})
	t.check(Quest.at("tench", 1), "Orla's brother is missing")
	for o: WorldObject in objs("tl_note"):
		t.check(o.visible, "there is a note in %d" % int(o.data.lv))
		t.near(o)
		k.act(o, "Read")
	t.check(Quest.at("tench", 2), "his notes lead to the barrow")
	var down: Npc = t.npc("tl_perkin_down")
	t.check(down.present() and D.which(down.tile) == 30, "he is in the barrow")
	await t.talk("tl_perkin_down", {})
	t.check(Quest.at("tench", 3), "behind a coffin")
	await t.talk("tl_perkin_down", {})
	t.check(Quest.at("tench", 3), "he can still hear them")
	for id: String in ["dl_b30", "dl_b30b", "dl_b30c"]: var n: Npc = t.npc(id); n.dead = true; Packs.killed(n)
	t.check(k.flag("tl_peace") == 1, "and then he cannot")
	await t.talk("tl_perkin_down", {})
	t.check(Quest.at("tench", 4) and not down.present(), "he goes home")
	await t.talk("dl_orla", {})
	t.check(Quest.done("tench") and Game.has("dl_lamp") and t.npc("tl_perkin").present(), "Orla has him back")

	# ------------------------------------------------ Somebody Is Moving the Stairs
	t.fresh(60)
	Game.quests.tench = 100
	await t.talk("tl_perkin", {"What has moved": 1})
	t.check(Quest.at("stairs", 1) and Game.has("tl_plumb"), "a plumb line")
	for o: WorldObject in objs("tl_crack"): t.near(o); k.use_on(o, "tl_plumb", 0)
	t.check(Quest.at("stairs", 2), "three cracks measured")
	await t.talk("tl_perkin", {"in the sea": 1})
	t.check(Quest.at("stairs", 2), "not in the sea")
	await t.talk("tl_perkin", {"middle of Hearthmoor": 1})
	t.check(Quest.at("stairs", 3), "under the fountain")
	var f: WorldObject = t.obj("fountain")
	t.near(f)
	Actions.perform(f, "Fill")
	t.check(Quest.at("stairs", 4), "something is cold")
	Game.give("rope", 6); Game.give("yew_plank", 4)
	await t.talk("tl_perkin", {})
	t.check(Quest.done("stairs") and not Game.has("rope") and not Game.has("tl_plumb"), "the ropes are joined up")
	Game.flags["dl_15"] = 1
	Game.hud.auto_choose = 0
	Packs.npc_act(t.npc("dl_orla"), "Ropes")
	Game.hud.auto_choose = -1
	t.check(D.which(p.tile) == 15, "Orla lowers you into the Wax Cellar")
	Packs.named("delves").leave()

	# ------------------------------------------------ Home Fires
	t.fresh(92)
	Game.quests.tench = 100; Game.quests.stairs = 100
	await t.talk("tl_perkin", {})
	t.check(not Quest.started("embers"), "not until the First Fire is out")
	Game.flags["dl_100"] = 1
	await t.talk("tl_perkin", {"something left": 1})
	t.check(Quest.at("embers", 1) and Game.has("tl_ember"), "one ember")
	Embers.all()["tallow"] = 700.0
	k.started()
	for h: Array in k.HEARTHS:
		var o: WorldObject = Packs.named("hearth").call("hearth") if h[0] == "home" else Packs.named("embers").call("stone", h[0])
		t.check(k.cold(h[0]) and o.options()[0] == "Light" and o.model_id in ["ha_cold", "em_cold"], "%s has gone out" % h[0])
		t.near(o)
		(Packs.named("hearth") if h[0] == "home" else Packs.named("embers")).act(o, "Light")
		t.check(not k.cold(h[0]) and o.options()[0] == "Sit-by" and not o.model_id in ["ha_cold", "em_cold"], "and is lit again")
	t.check(Hearth.lit() and Embers.proud("tallow") and Embers.count() == 4, "nothing that had grown is lost, and what was never lit is lit now")
	t.check(Quest.at("embers", 2), "all five are burning")
	await t.talk("tl_perkin", {"First Fire again": 1})
	t.check(Quest.done("embers") and Game.has("tl_lantern") and not Game.has("tl_ember") and k.flag("tl_lit") == 1, "home fires")
	await t.talk("tl_perkin", {})
