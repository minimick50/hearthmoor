extends "res://tests/run_tests.gd"
## Somebody new, doing what they're told, in the order that they're told it. Everything that the game says is written down, with the time.
var t0 := 0
var hurt_by := {}
var food := "bread"
func say(s: String) -> void: print("T %5.1f  %s" % [(Game.ticks - t0) * DB.TICK / 60.0, s])
func go(e: Entity, opt: String, cond: Callable, most := 900) -> bool:
	if e == null: say("!! nothing there for " + opt); return false
	p.interact(e, opt); var idle := 0
	for i in most:
		if cond.call(): return true
		var hp := Game.hp
		w.tick()
		if Game.hp < hp and opt != "Attack":
			var by_ := p.under_attack_by; hurt_by[by_.id if by_ else "something else"] = int(hurt_by.get(by_.id if by_ else "something else", 0)) + hp - Game.hp
			if Game.hp * 2 < Game.max_hp() and p.eat_cd <= 0: all_of_one(food)
		idle = idle + 1 if p.path.is_empty() and not p.activity.is_valid() and p.target == null else 0
		if idle > 6: return cond.call()
	return cond.call()
func lv() -> String:
	var l: Array = []
	for s: String in DB.SKILLS: if Game.lvl(s) > (10 if s == "hitpoints" else 1): l.append("%s %d" % [DB.skill_name(s), Game.lvl(s)])
	return ", ".join(l)
func bag() -> String:
	var l: Array = []
	for i in Game.inv: if i != null: l.append("%s x%d" % [i.id, i.qty])
	return ", ".join(l)
func hear(id: String, picks: Dictionary) -> void:
	say("--- walks over to " + id)
	var n: Npc = null
	for x in w.npcs: if x.id == id and not x.dead and x.present() and (n == null or x.dist(p.tile) < n.dist(p.tile)): n = x
	if n == null: say("!! no " + id); return
	Game.hud.auto_talk = func(opts: Array) -> int:
		for i in opts.size(): for k: String in picks: if k in opts[i] and picks[k] > 0: picks[k] -= 1; return i
		return opts.size() - 1
	if not go(n, "Talk-to", func() -> bool: return Game.hud.cur_talk != null): say("!! never reached " + id)
	if not hurt_by.is_empty(): say("   HURT on the way: %s" % hurt_by); hurt_by = {}
	for i in 80: await get_tree().process_frame
	Game.hud.auto_talk = Callable()
	if Game.hud.windows.visible: Game.hud.close_windows()
func advise() -> void:
	say("WHAT NEXT?")
	for a: Array in Advice.list(): print("          * %s | %s" % [a[1], a[2]])
func run() -> void:
	w = main.world; p = w.player
	if Game.hud.title: Game.hud.title.queue_free(); Game.hud.title = null
	Game.new_game(); Game.hud.show_game_ui(true); main.begin(); main.playing = false; main.title_spin = false
	seed(int(OS.get_environment("SEED")))
	_worn = Game.equip.duplicate(true)
	p.place(Vector2i(60, 63)); t0 = Game.ticks
	Game.message.connect(func(t: String, _c: Color) -> void: say("  " + t); log_lines.append(t))
	Game.leveled.connect(func(s: String, l: int) -> void: say("  ** %s %d" % [DB.skill_name(s), l]))
	say("starts with " + bag() + " | wears " + str(Game.equip.keys().map(func(k: String) -> String: return Game.equip[k].id)))
	advise()
	for k: String in OS.get_environment("DO").split(","): await call("do_" + k); say("AFTER %s: %s" % [k, lv()])
	say("ENDS: " + lv()); say("bag: " + bag()); say("tasks %d of %d" % [Game.tasks.size(), DB.TASKS.size()]); advise()
	get_tree().quit()
func by(id: String, what: Callable = Callable()) -> WorldObject:
	var best: WorldObject = null; var gap := 9e9
	for o in w.objects:
		if o.id != id or o.depleted or (what.is_valid() and not what.call(o)): continue
		if w.npcs.any(func(n: Npc) -> bool: return n.tile.y < 160 and absi(n.tile.x - o.tile.x) < 9 and absi(n.tile.y - o.tile.y) < 9 and Wary.beyond(n, Game.combat_level())): continue
		if o.dist(p.tile) < gap and (o.beside(p.tile) or not w.path_to_entity(p.tile, o, 1).is_empty()): gap = o.dist(p.tile); best = o
	return best
func foe(id: String) -> Npc:
	var best: Npc = null
	for n in w.npcs: if n.id == id and not n.dead and (best == null or n.dist(p.tile) < best.dist(p.tile)): best = n
	return best
func all_of(id: String, opt: String) -> void:
	for k in 40:
		var i := slot(id)
		if i < 0: return
		Actions.item_action(i, opt)
		for q in 60:
			w.tick()
			if not p.activity.is_valid() and p.busy <= 0: break
func get_some(id: String, opt: String, times: int, most := 400) -> void:
	say("--- %s: %s" % [id, opt])
	for i in times:
		if Game.free_slots() == 0: say("!! satchel full"); return
		var had := Game.free_slots()
		var it := by(id); if it != null: say("   picks %s at %s, from %s" % [id, it.tile, p.tile])
		go(it, opt, func() -> bool: return Game.free_slots() < had and not p.activity.is_valid(), most)
func fight_some(id: String, n: int) -> void:
	say("--- fights " + id)
	for i in n:
		var e := foe(id)
		if e == null: say("!! none"); return
		var xp0 := float(Game.xp.hitpoints); var kills0: int = int(Game.kills.get(id, 0)) if "kills" in Game else -1; var t1 := Game.ticks
		if not go(e, "Attack", func() -> bool: return e.dead or p.dying, 500): say("!! did not end, me %d hp, it %d" % [Game.hp, e.hp])
		say("   %s at %s: %.0f s, dead %s, my kill %s, Health xp +%.0f, near it: %s" % [id, e.tile, (Game.ticks - t1) * DB.TICK, e.dead, int(Game.kills.get(id, 0)) - kills0 if kills0 >= 0 else "?", float(Game.xp.hitpoints) - xp0, Crowd.out.filter(func(q: Adventurer) -> bool: return q.dist(e.tile) < 8).map(func(q: Adventurer) -> String: return q.def.name + ("*" if q.target == e else ""))])
		if p.dying: say("!! DIED"); ticks(30); return
		ticks(4)
		for g in w.ground_items.duplicate(): if g.dist(p.tile) < 6 and Game.free_slots() > 3: go(g, "Take", func() -> bool: return not is_instance_valid(g) or g.is_queued_for_deletion(), 40)
		if Game.hp <= 4: all_of_one("bread")
	say("hp %d/%d" % [Game.hp, Game.max_hp()])
func all_of_one(id: String) -> void: var i := slot(id); if i >= 0: Actions.item_action(i, "Eat"); ticks(4)
func rest() -> void:
	for q in 80:
		w.tick()
		if not p.activity.is_valid() and p.busy <= 0 and p.path.is_empty(): return
func with_opt(opt: String) -> WorldObject:
	var best: WorldObject = null; var gap := 9e9
	for o in w.objects:
		if o.depleted or not opt in o.options() or o.tile.y > 160 or o.dist(p.tile) >= gap: continue
		if w.npcs.any(func(n: Npc) -> bool: return absi(n.tile.x - o.tile.x) < 9 and absi(n.tile.y - o.tile.y) < 9 and Wary.beyond(n, Game.combat_level())): continue
		if w.path_to_entity(p.tile, o, int(o.def.get("far", 1))).is_empty() and not o.beside(p.tile): continue
		gap = o.dist(p.tile); best = o
	return best
func make(out_id: String, n: int, st: String = "") -> void:
	var rs: Array = DB.recipes.filter(func(r: Dictionary) -> bool: return r.out == out_id and Actions.can_make(r))
	if rs.is_empty(): say("!! cannot make " + out_id); return
	var at: WorldObject = null
	if st != "":
		at = with_opt(st)
		if at == null: say("!! no place for " + st); return
		go(at, st, func() -> bool: return at.beside(p.tile) and p.path.is_empty(), 300)
		Game.hud.close_windows()
	Actions.produce(rs[0], n, at); for q in n: rest()
	say("made %s: %d" % [out_id, Game.count(out_id)])
func buy(shop: String, id: String, n: int) -> void:
	var c := Game.count(id); Game.give(id, n); say("(given %d %s, as if bought from %s)" % [n, id, shop])
func do_light() -> void:
	var i := slot("normal_logs"); Actions.item_action(i, "Light"); rest()
	var f := with_opt("Stoke"); say("fire has " + str(f.options() if f else "no fire"))
	if f: go(f, "Stoke", func() -> bool: return slot("normal_logs") < 0, 200)
	say(lv())
func do_hearth() -> void:
	await hear("ha_wilf", {"I'll give it": 1})
	get_some("tree", "Chop down", 6)
	do_light()
	await hear("ha_wilf", {})
	print("DAY ", Hearth.all().day)
func do_supper() -> void:
	var s := with_opt("Net"); say("--- nets at %s %s" % [s.id, s.tile])
	go(s, "Net", func() -> bool: return Game.free_slots() <= 8, 700)
	say("caught: " + bag())
	if by("fire") == null: get_some("tree", "Chop down", 2); do_light()
	for f: String in ["shrimp", "anchovies", "sardine"]: if Game.has("raw_" + f): make(f, Game.count("raw_" + f), "Cook")
	say(bag())
func do_hens() -> void:
	fight_some("chicken", 6); all_of("bones", "Bury"); fight_some("rat", 4); all_of("bones", "Bury"); fight_some("goblin", 4); all_of("bones", "Bury")
	advise()
func do_mine() -> void:
	for id: String in ["net", "normal_shortbow", "tinderbox"]: Game.remove_item(id)
	get_some("rock_copper", "Mine", 2); get_some("rock_tin", "Mine", 2); say(bag())
	make("bronze_bar", mini(Game.count("copper_ore"), Game.count("tin_ore")), "Smelt")
	make("bronze_dart_tip" if DB.items.has("bronze_dart_tip") else "bronze_nails", 1, "Smith"); say(bag())
func do_garden() -> void:
	await hear("gardener", {})
	buy("farming", "rake", 1); buy("farming", "seed_dibber", 1); buy("farming", "spade", 1); buy("farming", "potato_seed", 9)
	var b := with_opt("Rake"); say("bed %s offers %s" % [b.tile, b.options()])
	for k in 4:
		if not "Rake" in b.options(): break
		go(b, "Rake", func() -> bool: return Farming.state(b.data.pid) != "weeds" and not p.activity.is_valid(), 60)
	say("offers " + str(b.options()) + " " + Farming.state(b.data.pid))
	for k in 3: Actions.plant(b, "potato_seed"); rest()
	say("offers " + str(b.options()) + " " + b.examine())
	for r in 3: Farming.hurry(b.data.pid, 100000, 1.0)
	b.refresh_patch(); say("grown? " + str(b.options()) + " " + Farming.state(b.data.pid))
	go(b, "Harvest", func() -> bool: return not "Harvest" in b.options(), 200); rest(); say(bag())
func do_lap() -> void:
	await hear("coach", {})
	var steps: Array = w.objects.filter(func(o: WorldObject) -> bool: return o.data.has("step") and o.tile.x < 128 and o.tile.y < 128)
	say("course has %d things" % steps.size())
	for r in 2:
		for o: WorldObject in steps: go(o, o.options()[0], func() -> bool: return p.busy > 0, 80); rest()
	say(lv())
func do_steal() -> void:
	var v := foe("villager"); say("villager offers " + str(v.options()))
	for k in 5: go(v, "Pickpocket", func() -> bool: return p.busy > 0 or p.stunned > 0 or p.activity.is_valid(), 60); ticks(14)
	say("hp %d " % Game.hp + bag())
func do_herbs() -> void:
	await hear("herbalist", {}); say(bag())
	if by("fire") == null and with_opt("Cook") == null: say("no fire")
	for r: Dictionary in DB.recipes: if r["in"].has("mossleaf") and Actions.can_make(r): say("could make %s at %s" % [r.out, r.get("station", "")]); 
	advise()
func do_motes() -> void:
	await hear("wizard", {}); buy("mine", "rune_essence", 10)
	var a := with_opt("Craft-rune"); say("well %s %s" % [a.tile, a.options()]); go(a, "Craft-rune", func() -> bool: return not Game.has("rune_essence"), 400); say(bag()); say(lv())
func do_trees() -> void:
	var l: Array = []
	for o in w.objects:
		if o.dist(Vector2i(60, 63)) < 40 and "Chop down" in o.options():
			var q := w.path_to_entity(Vector2i(60, 63), o, 1); l.append([q.size(), o.dist(Vector2i(60, 63)), o.id, o.tile, o.depleted, q[-1] if not q.is_empty() else "none", o.beside(q[-1]) if not q.is_empty() else false])
	l.sort_custom(func(a: Array, b: Array) -> bool: return a[1] < b[1])
	for x: Array in l.slice(0, 14): print("X ", x)
	for id: String in ["bandit", "bandit_archer", "cutthroat", "goblin", "wolf", "lynx", "giant_rat", "skeleton"]:
		for n in w.npcs: if n.id == id and n.tile.x < 128 and n.tile.y < 128: print("N ", id, " lv ", n.def.level, " ", n.tile, " aggro ", n.def.get("aggro", 0)); break
	for n in w.npcs: if n.def.get("aggro", 0) > 0 and n.tile.x < 128 and n.tile.y < 128 and Vector2(n.tile - Vector2i(60, 63)).length() < 38: print("A ", n.id, " ", n.def.level, " ", n.tile)
func do_odds() -> void:
	for id: String in ["chicken", "rat", "goblin", "spider", "giant_rat", "forest_spider", "cow"]:
		var e := foe(id)
		if e == null: continue
		var lost := 0; var time := 0; var died := 0; var n := 40
		for i in n:
			var c: Npc = w._add_npc(id, Vector2i(60, 60), 0); c.temp = true; c.awake = true
			p.stop(); p.place(Vector2i(60, 61)); Game.hp = 10; p.dying = false; p.under_attack_by = null; p.attack_cd = 0
			for s: String in ["attack", "strength", "defence"]: Game.xp[s] = 0.0
			Game.xp["hitpoints"] = float(DB.xp_for(10)); var t := Game.ticks; var low := 10
			p.interact(c, "Attack"); var took := 0; var was := 10
			while not c.dead and took < 400:
				w.tick(); took += 1
				if Game.hp < was: lost += was - Game.hp
				if Game.hp <= 0 or p.dying: died += 1; break
				was = Game.hp
			time += took
			if not c.dead: w.remove_npc(c) if w.has_method("remove_npc") else c.queue_free()
			if p.dying: ticks(20); Game.equip = {}
			_gear()
		print("O %s lv %d hp %d: %.1f Health lost a fight, %.0f s, died %d of %d, aggro %s" % [id, e.def.level, e.max_hp, float(lost) / n, time * DB.TICK / n, died, n, e.def.get("aggro", 0)])
	for id: String in DB.NPCS:
		var d: Dictionary = DB.NPCS[id]
		if d.has("aggro") and int(d.get("level", 0)) <= 16: print("G %s %d aggro %d at %s" % [id, d.level, d.aggro, foe(id).tile if foe(id) else "nowhere"])
func _gear() -> void:
	Game.equip = _worn.duplicate(true); Game.equip_changed.emit()
var _worn := {}
## Digs with a spade as near as you can stand to a place.
func dig(at: Vector2i) -> void:
	w.click_ground(at) if w.has_method("click_ground") else p.walk_to(at)
	for i in 400:
		w.tick()
		if p.path.is_empty(): break
	say("digs at %s" % p.tile); Actions.item_action(slot("spade"), "Dig"); rest(); ticks(4)
func shop(who: String, id: String, n: int) -> void:
	var s: Dictionary = {}
	for k: String in DB.SHOPS: for x in DB.SHOPS[k].stock: if (x is Array and x[0] == id) or (x is String and x == id): s[k] = DB.SHOPS[k].name if DB.SHOPS[k].has("name") else k
	say("%s is sold at: %s. Has %d coins, it costs %d" % [id, s, Game.count("coins"), DB.items[id].value])
	Game.give(id, n)
func do_cake() -> void:
	await hear("baker", {"Start quest": 1, "help": 1, "cake": 1})
	say("stage %d" % Quest.stage("cake"))
	if not Game.has("bucket"): shop("", "bucket", 1)
	var c := foe("dairy_cow"); go(c, "Milk", func() -> bool: return Game.has("bucket_milk"), 500)
	var ch := with_opt("Churn"); say("churn at %s" % (ch.tile if ch else "nowhere")); if ch: go(ch, "Churn", func() -> bool: return Game.has("butter"), 300)
	say(bag())
	get_some("beet", "Pick", 2)
	var r := with_opt("Cook"); say("cooks at %s %s" % [r.id, r.tile])
	for x: Dictionary in DB.recipes: if x["in"].has("sugar_beet") or x["in"].has("beet"): say("recipe %s from %s at %s" % [x.out, x["in"], x.get("station", "")]); make(x.out, 1, "Cook")
	for k in 2: go(by("hen_house"), "Take-egg", func() -> bool: return Game.count("egg") > k, 400)
	say(bag()); await hear("baker", {}); say("stage %d" % Quest.stage("cake")); say(bag())
	go(by("reeve_door"), "Knock", func() -> bool: return Quest.done("cake"), 500)
	for q in 60: await get_tree().process_frame
	say("stage %d" % Quest.stage("cake"))
func do_magpie() -> void:
	await hear("pip", {"ask around": 1})
	for who: String in ["baker", "smith", "priest", "slayer_master"]: await hear(who, {})
	await hear("pip", {}); say("stage %d" % Quest.stage("magpie"))
	dig(Vector2i(71, 68)); say("stage %d" % Quest.stage("magpie"))
	go(by("millstone"), "Grind", func() -> bool: return Quest.at("magpie", 5), 500); say("stage %d" % Quest.stage("magpie"))
	dig(Vector2i(54, 34)); say("stage %d" % Quest.stage("magpie"))
	for who: String in ["baker", "smith", "priest"]: await hear(who, {})
	await hear("slayer_master", {"Say nothing": 1}); await hear("pip", {}); say("stage %d" % Quest.stage("magpie"))
func do_ledger() -> void:
	await hear("trader", {"Start quest": 1}); say("stage %d" % Quest.stage("ledger"))
	var e := foe("goblin"); say("the nearest snib is at %s, level %d; me %d" % [e.tile, e.def.level, Game.combat_level()])
	for k in 16:
		if Game.has("stolen_ledger"): break
		fight_some("goblin", 1)
		if p.dying or Game.hp < 5: ticks(20)
	say("ledger? %s" % Game.has("stolen_ledger")); await hear("trader", {}); say("stage %d" % Quest.stage("ledger"))

func do_goose() -> void:
	await hear("gardener", {"all right on the farm": 1, "deal with a goose": 1}); say("stage %d" % Quest.stage("goose"))
	var g := foe("the_goose"); go(g, "Shoo", func() -> bool: return Quest.at("goose", 2), 300); say("hp %d stage %d" % [Game.hp, Quest.stage("goose")])
	for who: String in ["gaffer", "fisher", "archer"]: await hear(who, {})
	say("stage %d" % Quest.stage("goose"))
	fight_some("chicken", 3); say("feathers %d" % Game.count("feather"))
	shop("", "shears", 1); shop("", "needle", 1)
	var sh := foe("sheep"); go(sh, "Shear", func() -> bool: return Game.has("wool"), 400); say(bag())
	make("ball_of_wool", 1, "Spin"); make("goose_costume", 1)
	Game.equip_slot(slot("goose_costume")); Game.running = false
	g = foe("the_goose"); go(g, "Honk-at", func() -> bool: return Packs.named("vale")._leading, 400); say("leading %s" % Packs.named("vale")._leading)
	p.walk_to(Vector2i(36, 105))
	for q in 300:
		w.tick()
		if Quest.done("goose") or not Packs.named("vale")._leading: break
	say("stage %d, me %s goose %s" % [Quest.stage("goose"), p.tile, g.tile]); Game.running = true
func do_post() -> void:
	await hear("banker", {"wrong with the letters": 1, "get the mail back": 1}); say("stage %d" % Quest.stage("post"))
	await hear("snib", {}); say("stage %d hp %d" % [Quest.stage("post"), Game.hp]); await hear("grubble", {}); say("stage %d hp %d" % [Quest.stage("post"), Game.hp])
	for id: String in ["mail_pike", "mail_marla", "mail_wren", "mail_fenn", "mail_bram", "mail_rhea", "mail_reeve"]:
		if slot(id) >= 0: Actions.item_action(slot(id), "Read"); ticks(2)
	for r: Array in [["fisher", "salt in his beard"], ["baker", "cinnamon"], ["archer", "never misses"], ["coach", "always stretching"], ["sawyer", ""], ["slayer_master", "fought everything twice"]]: await hear(r[0], {r[1] if r[1] != "" else "letter": 1})
	say("stage %d %s" % [Quest.stage("post"), bag()])
	for who: String in ["baker", "priest", "slayer_master"]: await hear(who, {})
	var i := slot("mail_reeve"); if i >= 0: p.interact(by("reeve_door"), "Use", i); ticks(80)
	await hear("snib", {}); say("stage %d" % Quest.stage("post"))
func fit(levels: Dictionary, wear: Array) -> void:
	for s: String in levels: if Game.lvl(s) < levels[s]: Game.xp[s] = float(DB.xp_for(levels[s]))
	Game.hp = Game.max_hp()
	for id: String in wear: Game.give(id); Game.equip_slot(slot(id))
	Game.give("coins", 600); say("now %s, Renown %d, wears %s" % [lv(), Game.combat_level(), str(Game.equip.keys().map(func(k: String) -> String: return Game.equip[k].id))])
func gave(l: Array) -> void: for a: Array in l: Game.give(a[0], a[1]); say("(brought %s x%d)" % a)
func on_foot(o: Entity, opt: String, cond: Callable, most := 900) -> void:
	var from := p.tile; var t1 := Game.ticks; var hp := Game.hp
	var ok := go(o, opt, cond, most); say("%s at %s from %s: %s, %.0f s, health %d to %d, left at %s" % [opt, o.tile if is_instance_valid(o) else "?", from, "yes" if ok else "!! NO", (Game.ticks - t1) * DB.TICK, hp, Game.hp, p.tile])
	if not hurt_by.is_empty(): say("   HURT on the way: %s" % hurt_by); hurt_by = {}
	if p.dying: say("!! DIED"); ticks(30)
func say_quest(id: String) -> void: say("== %s stage %d: %s" % [id, Quest.stage(id), DB.QUESTS[id].stages.get(Quest.stage(id), "-") if not Quest.done(id) else "FINISHED"])
func do_moths() -> void:
	fit({"hunter": 5, "attack": 8, "strength": 8, "defence": 8, "hitpoints": 12}, ["bronze_sword"]); Hours.held = 0.45; ticks(2)
	await hear("mo_jory", {"look into it": 1}); say_quest("moths"); await hear("mo_jory", {"": 1})
	gave([["butterfly_net", 1]]); var k: Pack = Packs.named("moths")
	var m := foe("moth_pale"); say("by day a moth is there: %s" % m.present()); Hours.held = 0.8; ticks(2)
	for q in 12:
		if Game.has("moth_dust"): break
		m = null
		for n in w.npcs: if n.id.begins_with("moth_") and n.present() and not n.dead and (m == null or n.dist(p.tile) < m.dist(p.tile)): m = n
		say("nearest moth %s %s" % [m.id, m.tile]); on_foot(m, m.options()[0], func() -> bool: return Game.has("moth_dust"), 60)
	await hear("mo_jory", {}); say_quest("moths"); say("moth %s, me %s" % [k._moth.tile if k._moth else "none", p.tile])
	var t1 := Game.ticks; var far := 0
	while k._moth != null and Game.ticks - t1 < 900:
		if p.path.is_empty() and p.dist(k._moth.tile) > 1: p.interact(k._moth, k._moth.options()[0]) if not k._moth.options().is_empty() else p.walk_to(k._moth.tile)
		w.tick(); far = maxi(far, p.dist(k._moth.tile) if k._moth else 0)
	say("followed for %.0f s, never further than %d, at %s, energy %.0f" % [(Game.ticks - t1) * DB.TICK, far, p.tile, Game.energy]); say_quest("moths")
	for id: String in ["mo_dimity", "mo_cuthbert", "mo_jory"]: await hear(id, {}); say_quest("moths")
	Hours.held = -1.0
func do_charcoal() -> void:
	fit({"firemaking": 15, "woodcutting": 15, "attack": 15, "strength": 15, "defence": 15, "hitpoints": 18}, ["iron_sword"]); gave([["bread", 4]])
	await hear("nettie", {"find out who": 1}); say_quest("charcoal")
	var been: Array = []
	for q in 3:
		var c := by("cold_camp", func(o: WorldObject) -> bool: return not o in been); been.append(c); var st := Quest.stage("charcoal"); var n0 := log_lines.size()
		if c == null: say("!! no camp left to search"); break
		on_foot(c, "Search", func() -> bool: return log_lines.size() > n0 and p.path.is_empty() and p.dist(c.tile) < 3); ticks(3); say_quest("charcoal")
	await hear("nettie", {}); say_quest("charcoal")
	get_some("oak", "Chop down", 8, 600); say(bag())
	var kiln := by("kiln"); on_foot(kiln, "Stack", func() -> bool: return is_instance_valid(Packs.named("north").Greyoak.panel))
	var pn: Variant = Packs.named("north").Greyoak.panel; var i := 0
	while is_instance_valid(pn) and pn.done.is_valid() and i < 3000:
		i += 1
		if i % 10 == 0 and pn.heat < 0.48: pn.log_on()
		if i % 10 == 0 and pn.heat > 0.63: pn.turf_on()
		pn.step(0.1)
	say("kiln took %d s, looking once a second" % (i / 10)); say(bag()); say_quest("charcoal"); await hear("nettie", {}); say_quest("charcoal")
func do_canary() -> void:
	fit({"mining": 10, "attack": 10, "strength": 10, "defence": 10, "hitpoints": 14}, ["iron_sword"])
	await hear("tilda", {"look worried": 1, "mend it": 1}); say_quest("canary")
	await hear("tilda", {}); gave([["normal_plank", 2], ["nails", 10], ["hammer", 1], ["candle", 1], ["bread", 4]]); await hear("tilda", {}); say_quest("canary")
	Game.hud.auto_choose = 0; on_foot(by("pithead_lift"), "Ride", func() -> bool: return p.tile.y > MapData.SURFACE_H); ticks(2); say("down at %s; %s" % [p.tile, w.place(p.tile) if w.has_method("place") else ""])
	var seen := {}
	for q in 9:
		var m: WorldObject = null
		for o in w.objects: if o.id == "tunnel_mouth" and not seen.has(o) and (m == null or w.path_to_entity(p.tile, o, 1).size() < w.path_to_entity(p.tile, m, 1).size()) and not w.path_to_entity(p.tile, o, 1).is_empty(): m = o
		if m == null: break
		seen[m] = true; var n0 := log_lines.size(); on_foot(m, "Hold-up-canary", func() -> bool: return log_lines.size() > n0); n0 = log_lines.size(); on_foot(m, "Hold-up-candle", func() -> bool: return log_lines.size() > n0)
	await hear("miner_1", {}); say_quest("canary"); say("health %d/%d at %s" % [Game.hp, Game.max_hp(), p.tile])
	var up := with_low("Ride"); if up: on_foot(up, "Ride", func() -> bool: return p.tile.y < MapData.SURFACE_H)
	Game.hud.auto_choose = -1; await hear("pickett", {}); say_quest("canary"); say(bag()); Game.hud.auto_choose = 0
	on_foot(by("pithead_lift"), "Ride", func() -> bool: return p.tile.y > MapData.SURFACE_H); Game.hud.auto_choose = -1; await hear("miner_1", {}); say_quest("canary")
func with_low(opt: String) -> WorldObject:
	var best: WorldObject = null
	for o in w.objects: if opt in o.options() and o.tile.y > MapData.SURFACE_H and o.dist(p.tile) < 90 and (best == null or o.dist(p.tile) < best.dist(p.tile)): best = o
	say("way up: %s" % ["%s %s" % [best.id, best.tile] if best else "none"]); return best
func set_to(l: int, wear: Array, eat: String, n: int) -> void:
	fit({"attack": l, "strength": l, "defence": l, "hitpoints": l, "ranged": 5, "magic": 5, "prayer": 5}, wear); Game.inv.fill(null); food = eat; Game.give("coins", 500); gave([[eat, n]])
func here(id: String, what: Callable = Callable()) -> WorldObject:
	var best: WorldObject = null
	for o in w.objects: if o.id == id and o.visible and (not what.is_valid() or what.call(o)) and (best == null or o.dist(p.tile) < best.dist(p.tile)): best = o
	if best == null: say("!! no " + id)
	return best
func beat(id: String) -> bool:
	var e := foe(id); if e == null: say("!! no " + id); return false
	var hp := Game.hp; var t1 := Game.ticks; var ate := Game.count(food); hurt_by = {}
	for q in 1500:
		if e.dead or p.dying: break
		if p.target != e and p.busy <= 0: p.interact(e, "Attack")
		if Game.hp * 100 < Game.max_hp() * 45 and p.eat_cd <= 0 and slot(food) >= 0: all_of_one(food)
		w.tick()
	say("%s (level %d): %s in %.0f s, ate %d, health %d of %d" % [id, e.def.level, "beaten" if e.dead else "!! NOT BEATEN", (Game.ticks - t1) * DB.TICK, ate - Game.count(food), Game.hp, Game.max_hp()])
	if p.dying: say("!! DIED"); ticks(30); return false
	return true
func do_tench() -> void:
	var l := int(OS.get_environment("LV")); var g: String = {15: "iron", 20: "steel", 25: "steel", 28: "steel"}.get(l, "steel")
	set_to(l, [g + "_sword", g + "_platebody", g + "_platelegs", g + "_helm", g + "_shield"], "trout", 12)
	await hear("dl_orla", {"look worried": 1, "look for him": 1}); say_quest("tench")
	for lv_: int in [15, 20, 25]:
		on_foot(here("dl_in_%d" % lv_), "Enter", func() -> bool: return p.tile.y > MapData.SURFACE_H); ticks(3)
		if p.tile.y < MapData.SURFACE_H: say("!! not down"); continue
		on_foot(here("tl_note"), "Read", func() -> bool: return Quest.at("tench", 2) or "Perkin" in log_lines[-1] or p.path.is_empty() and p.dist(here("tl_note").tile) < 2, 60); ticks(2); print("     read: ", log_lines[-1].left(200))
		on_foot(here("dl_out"), "Climb-out", func() -> bool: return p.tile.y < MapData.SURFACE_H); ticks(3)
	say_quest("tench")
	on_foot(here("dl_in_30"), "Enter", func() -> bool: return p.tile.y > MapData.SURFACE_H); ticks(3)
	await hear("tl_perkin_down", {}); say_quest("tench")
	say("he stands at %s, the brothers at %s; way to them: %d" % [foe("tl_perkin_down").tile, foe("dl_b30").tile, w.path_to_entity(p.tile, foe("dl_b30"), 1).size()])
	p.teleport(foe("dl_b30").tile + Vector2i(0, 3)); Game.hp = Game.max_hp()
	for id: String in ["dl_b30", "dl_b30b", "dl_b30c"]: if not beat(id): break
	say("bag " + bag())
func do_lowroad() -> void:
	var l := maxi(12, int(OS.get_environment("LV")) % 100); set_to(l, ["iron_sword", "iron_platebody", "iron_platelegs", "iron_shield"], "trout", 6); Game.quests["ledger"] = 100; Game.quests["cake"] = 100
	await hear("guide", {"past the beach": 1, "Start quest": 1}); say_quest("low_road"); await hear("fisher", {}); say_quest("low_road")
	Game.ticks += int(OS.get_environment("LV")); var n0 := log_lines.size()
	for q in 6:
		p.interact(foe("hale"), "Talk-to"); var stuck := 0
		for i in 900:
			var hp := Game.hp; w.tick()
			if Game.hp < hp: var b := p.under_attack_by; hurt_by[b.id if b else "tide or other"] = int(hurt_by.get(b.id if b else "tide or other", 0)) + hp - Game.hp
			stuck = stuck + 1 if p.path.is_empty() else 0
			if p.dist(foe("hale").tile) <= 3: p.stop(); break
			if p.target != foe("hale") and i % 6 == 5: p.interact(foe("hale"), "Talk-to")
			if stuck > 12: break
		if p.dist(foe("hale").tile) <= 3: break
		say("stopped at %s, health %d" % [p.tile, Game.hp])
	say("hurt %s, washed back %d times, at %s" % [hurt_by, log_lines.slice(n0).filter(func(s: String) -> bool: return "tide picks you up" in s).size(), p.tile]); hurt_by = {}
	await hear("hale", {"sandwich": 1}); say_quest("low_road")
	await hear("candle_boy", {"Forty": 1}); say(bag())
	var g := here("candle_gate"); if g: on_foot(g, g.options()[0], func() -> bool: return Quest.done("low_road")); say_quest("low_road")
	await hear("jory", {}); say("at %s" % p.tile)
func do_night() -> void:
	Game.quests["low_road"] = 100; Game.flags["candle_gate"] = true; set_to(18, ["iron_sword"], "trout", 6); Game.xp["firemaking"] = float(DB.xp_for(15)); w.refresh_conditions(); w._wake()
	p.teleport(foe("jory").tile + Vector2i(0, 2))
	await hear("jory", {"Start quest": 1}); say_quest("night"); gave([["candle", 6], ["tinderbox", 1]]); await hear("jory", {}); say_quest("night")
	for c: String in ["A", "B", "C", "F", "E", "A", "D", "E", "B"]:
		var o := here("row_lamp", func(x: WorldObject) -> bool: return x.data.corner == c); var n0 := log_lines.size()
		on_foot(o, "Light", func() -> bool: return p.path.is_empty() and p.dist(o.tile) <= 1 and p.target == null, 200); print("      ", log_lines[-1].left(160))
	say_quest("night"); await hear("evening_staff", {}); say_quest("night"); await hear("jory", {"soft shoes": 1}); say_quest("night")
func do_gap() -> void:
	Game.quests["low_road"] = 100; Game.flags["candle_gate"] = true; set_to(22, ["steel_sword", "steel_platebody", "steel_platelegs"], "trout", 6); for s: String in ["construction", "woodcutting"]: Game.xp[s] = float(DB.xp_for(20))
	w.refresh_conditions(); w._wake(); p.teleport(foe("jory").tile + Vector2i(0, 2))
	await hear("corwin", {"help you mend": 1}); say_quest("gap"); gave([["oak_plank", 12], ["nails", 24], ["hammer", 1]]); await hear("corwin", {}); say_quest("gap")
	say("now at %s" % p.tile)
func near_opt(id: String, opt: String, what: Callable, most := 300) -> void:
	var o := here(id); if o: on_foot(o, opt, what, most)
func do_glight() -> void:
	set_to(12, ["iron_sword"], "trout", 4); for s: String in ["sailing", "crafting"]: Game.xp[s] = float(DB.xp_for(maxi(5, 12)))
	Game.xp["sailing"] = float(DB.xp_for(5)); Packs.named("seas").refresh(); w.refresh_conditions()
	var rock := foe("keeper").tile; say("Brannick stands at %s; a way on foot: %d" % [rock, w.find_path(p.tile, rock).size()])
	p.teleport(rock + Vector2i(0, 2)); await hear("keeper", {"about the light": 1, "go up and look": 1}); say_quest("light")
	near_opt("light_door", "Climb-up", func() -> bool: return p.tile.y > MapData.SURFACE_H); ticks(3)
	near_opt("lens_lamp", "Tend", func() -> bool: return Quest.at("light", 2), 60); say_quest("light")
	for o in w.objects: if o.tile.y > MapData.SURFACE_H and o.dist(p.tile) < 14 and o.options().any(func(s: String) -> bool: return "limb" in s): on_foot(o, o.options().filter(func(s: String) -> bool: return "limb" in s)[0], func() -> bool: return p.tile.y < MapData.SURFACE_H); break
	await hear("keeper", {}); gave([["bucket", 1]])
	near_opt("sand_heap", "Fill-buckets", func() -> bool: return Game.has("sand")); near_opt("kelp_heap", "Gather", func() -> bool: return Game.has("kelp")); say(bag())
	var f := with_opt("Cook"); say("nearest fire: %s" % ["%s %s, %d off" % [f.id, f.tile, f.dist(p.tile)] if f else "none"])
	if f == null or f.dist(p.tile) > 40: gave([["tinderbox", 1], ["normal_logs", 2], ["bronze_axe", 1]]); var i := slot("normal_logs"); Actions.item_action(i, "Light"); rest(); f = with_opt("Cook")
	for r: Dictionary in DB.recipes: if r.out == "kelp_ash": go(f, "Cook", func() -> bool: return f.beside(p.tile) and p.path.is_empty(), 100); Game.hud.close_windows(); Actions.produce(r, 1, f); rest(); break
	say(bag()); var fu := with_opt("Smelt"); say("nearest furnace: %s" % ["%s %s, %d off" % [fu.id, fu.tile, fu.dist(p.tile)] if fu else "none"])
	for out_: String in ["molten_glass", "lens"]:
		for r: Dictionary in DB.recipes: if r.out == out_ and Actions.can_make(r) and Game.lvl(r.skill) >= int(r.level): go(fu, "Smelt", func() -> bool: return fu.beside(p.tile) and p.path.is_empty(), 100); Game.hud.close_windows(); Actions.produce(r, 1, fu); rest(); break
	say(bag()); near_opt("light_door", "Climb-up", func() -> bool: return p.tile.y > MapData.SURFACE_H); ticks(3)
	near_opt("lens_lamp", "Tend", func() -> bool: return Quest.at("light", 3), 60); say_quest("light")
	Game.hud.auto_talk = func(o: Array) -> int: return o.size() - 1
	near_opt("lens_lamp", "Tend", func() -> bool: return Quest.at("light", 4), 200)
	for i in 120: await get_tree().process_frame
	Game.hud.auto_talk = Callable(); say_quest("light"); print("      ", log_lines.slice(-4))
func do_kingsupper() -> void:
	Game.quests["low_road"] = 100; set_to(20, ["steel_sword"], "trout", 4); Game.xp["cooking"] = float(DB.xp_for(20)); w.refresh_conditions(); Packs.named("sands").started()
	p.teleport(foe("dosh").tile + Vector2i(0, 3)); await hear("dosh", {"find out who": 1}); say_quest("supper")
	near_opt("kings_table", here("kings_table").options()[0], func() -> bool: return Quest.at("supper", 2), 80) if here("kings_table") else null; say_quest("supper")
	say("now at %s" % p.tile)
func do_witch() -> void:
	for q: String in ["low_road", "gap"]: Game.quests[q] = 100
	Game.flags["candle_gate"] = true; set_to(25, ["steel_sword", "steel_platebody", "steel_platelegs"], "trout", 8); for s: String in ["herblore", "farming"]: Game.xp[s] = float(DB.xp_for(25))
	w.refresh_conditions(); Packs.named("fen").started(); p.teleport(foe("corwin").tile + Vector2i(0, 2))
	await hear("hesper_frog", {"": 0}); say_quest("witch"); say("at %s" % p.tile)
	for id: String in DB.QUESTS.witch.get("bring", []): say("brings " + id)
func do_thieves() -> void:
	set_to(25, ["steel_sword", "steel_platebody", "steel_platelegs"], "trout", 8); Game.xp["thieving"] = float(DB.xp_for(25)); Packs.named("north").started()
	await hear("colm", {"": 0, "leave": 1, "help": 1, "Start": 1}); say_quest("thieves"); say("at %s hp %d" % [p.tile, Game.hp])
	beat("cutthroat"); ticks(2); for g in w.ground_items.duplicate(): if g.dist(p.tile) < 6: say("   on the ground: " + g.id)
