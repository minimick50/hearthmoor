extends RefCounted
## Who Ate the Fire?, at three strengths, and somebody who loses.

static func run(t: Node, k: Pack) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	var hearth: Pack = Packs.named("hearth")
	for lv: int in [36, 60, 95]:
		t.fresh(lv)
		k.stop()
		Game.quests["keeping"] = 100
		Hearth.all().step = 5
		Hearth.all().made = ["table", "lamps", "beds", "oven", "swap"]
		hearth.call("dress")
		await t.talk("ha_wilf", {"What did it look like": 1})
		t.check(Quest.at("ate", 1), "level %d: something has been walking about" % lv)
		for who: String in k.SEEN: await t.talk(who, {})
		t.check(Quest.at("ate", 2) and k.told().size() == 4, "four witnesses, and four monsters")
		await t.talk("ha_wilf", {})
		t.check(Quest.at("ate", 3) and "Look-underneath" in hearth.call("hearth").options(), "a loose stone")
		t.near(hearth.call("hearth"))
		k.act(hearth.call("hearth"), "Look-underneath"); t.ticks(6)
		t.check(Quest.at("ate", 4) and Game.has("torn_page"), "a page")
		Game.hud.windows.close_all()
		await t.talk("ha_wilf", {})
		Hours.held = 0.4
		k.act(hearth.call("hearth"), "Read-it-out"); t.ticks(8)
		t.check(not k.out(), "not by day")
		Hours.held = 0.8
		Game.hud.auto_choose = 0
		p.teleport(Vector2i(63, 65)); w.region_check(true)
		k.act(hearth.call("hearth"), "Read-it-out"); t.ticks(8)
		Game.hud.auto_choose = -1
		t.check(k.out() and k._foe.max_hp == 50 + clampi(Game.combat_level(), 30, 110) * 4, "it does not like that")
		# Losing is not the end of it.
		if lv == 60:
			Game.hp = 1
			Game.player.hurt(5, k._foe); t.ticks(10)
			t.check(not k.out() and not p.dying and Game.hp == Game.max_hp() and Quest.at("ate", 4), "nobody dies of a story")
			k.begin()
			p.teleport(Vector2i(63, 90)); t.ticks(2)
			t.check(not k.out(), "and it can be walked away from")
			k.begin(); p.teleport(Vector2i(63, 65))
		# Somebody who answers most of the heavy blows, in the gear for their level, with bread.
		var metal: String = "steel" if lv < 50 else ("verdite" if lv < 80 else "sunsteel")
		for g: Array in [["weapon", "sword"], ["body", "platebody"], ["legs", "platelegs"], ["head", "helm"], ["shield", "shield"]]:
			if DB.items.has(metal + "_" + g[1]): Game.equip[g[0]] = {"id": metal + "_" + g[1], "qty": 1}
		Game.hp = Game.max_hp()
		var shapes := {}
		var ate := 0
		var n: Npc = k._foe
		p.interact(n, "Attack")
		var turns := 0
		while k.out() and turns < 1500 and not p.dying:
			turns += 1
			t.ticks(1)
			if not k.out(): break
			shapes[k._form] = true
			if not n.tell.is_empty() and n.tell.answer == "" and randf() < 0.8: Beat.answer("brace" if n.tell.kind == "melee" else "step")
			if Game.hp < Game.max_hp() * 0.45: Game.hp += 12 + lv / 6; ate += 1
			if p.target == null: p.interact(n, "Attack")
		t.check(Quest.at("ate", 5) and shapes.size() == 4, "level %d beats it, in all four shapes: %d ticks, %d things eaten" % [lv, turns, ate])
		t.check(ate < 40 and turns < 700, "and it is a fair fight")
		await t.talk("ha_wilf", {})
		t.check(Quest.done("ate") and Game.has("keeper_coat") and Game.has("gran_ladle") and not Game.has("torn_page"), "it was soup")
	var was := Beat.late()
	Game.equip["body"] = {"id": "keeper_coat", "qty": 1}
	t.check(Beat.late() > was, "the coat is good for something")
	for i in 6: await t.talk("wh_fib", {})
	Hours.held = -1.0
	hearth.call("dress")
	t.fresh()
