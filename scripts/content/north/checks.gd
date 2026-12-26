extends RefCounted
## Plays the six quests from start to finish, both sides of every choice, and everything that can be repeated.
const Map := preload("map.gd")
const KIT := {"weapon": "verdite_sword", "body": "verdite_platebody", "legs": "verdite_platelegs", "head": "verdite_helm", "shield": "verdite_shield"}

static func _obj(id: String, key := "", val: Variant = null) -> WorldObject:
	for o: WorldObject in Game.world.of(id): if (key == "" or o.data[key] == val): return o
	return null

static func _wear(kit: Dictionary) -> void:
	Game.equip.clear()
	for s: String in kit: Game.equip[s] = {"id": kit[s], "qty": 1}

static func _frames(t: Node, n := 60) -> void: for i in n: await t.get_tree().process_frame

## Fights something that was called up, as somebody who does or does not step off the marks. Returns [Hitpoints lost, seconds, beaten].
static func _duel(t: Node, who: Callable, dodge: bool, kick := false, most := 900) -> Array:
	var w: World = Game.world
	var p: Player = Game.player
	var lost := [0]
	var n := [0]
	var n0: Npc = who.call()
	var won := [false]
	t.until(func() -> bool:
		n[0] += 1
		lost[0] += Game.max_hp() - Game.hp
		Game.hp = Game.max_hp()
		var m: Npc = who.call()
		if m == null or not is_instance_valid(m) or m.dead: won[0] = not is_instance_valid(n0) or n0.dead; return true
		var bad := {}
		for h: Dictionary in Hazard.live: for q: Vector2i in h.tiles: bad[q] = true
		if kick and p.stunned == 0:
			for o: WorldObject in w.of("nan_keg"): if o.dist(p.tile) <= 1: p.interact(o, "Kick"); return false
		if dodge and bad.has(p.tile):
			var best := p.tile
			for z in range(-4, 5): for x in range(-4, 5):
				var q := p.tile + Vector2i(x, z)
				if not bad.has(q) and not w.is_blocked(q) and (best == p.tile or Vector2(q - p.tile).length() < Vector2(best - p.tile).length()): best = q
			if best != p.tile: p.walk_to(best)
		elif p.target == null and p.path.is_empty():
			var y: Npc = null
			for q in w.npcs: if q.id == "brood_young" and not q.dead and (y == null or q.dist(p.tile) < y.dist(p.tile)): y = q
			p.interact(y if y != null and not m.visible else m, "Attack")
		return false, most)
	return [lost[0], int(n[0] * DB.TICK), won[0]]

static func run(k: Pack, t: Node) -> void:
	await _greyoak(k, t)
	await _spiders(k, t)
	await _eastbank(k, t)
	await _vault(k, t)
	_extras(k, t)

# ---------------------------------------------------------------- the post and the kilns
static func _greyoak(k: Pack, t: Node) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	t.fresh(20)
	k.started()
	t.check(DB.NPCS.goblin.has("aggro"), "snibs are fierce at first")
	# The toll beside the road: a coin a day, four coins change, and a slab for each of the first four days.
	var Toll := preload("toll.gd")
	t.check(not DB.NPCS.toll_snib.has("aggro") and w.of("snib_slab").size() == 4, "the snibs at the toll leave people alone")
	t.check(w.of("snib_slab").all(func(o: WorldObject) -> bool: return not o.visible), "there's no road to start with")
	Game.remove_item("coins", Game.count("coins"))
	k.act(_obj("snib_toll"), "Pay-toll")
	t.check(Toll.days() == 0, "nobody pays without a coin")
	Game.add_item("coins", 10)
	await t.talk("toll_snib", {"Here's a coin": 1})
	t.check(Toll.days() == 1 and Game.count("coins") == 13 and w.of("snib_slab").filter(func(o: WorldObject) -> bool: return o.visible).size() == 1, "one coin, four back, and one slab")
	k.act(_obj("snib_toll"), "Pay-toll")
	t.check(Toll.days() == 1 and Game.count("coins") == 13, "once a day is enough")
	var clock_was := Game.clock
	for i in 4:
		Game.clock += Hours.LONG
		k.act(_obj("snib_toll"), "Pay-toll")
	t.check(Toll.days() == 5 and w.of("snib_slab").all(func(o: WorldObject) -> bool: return o.visible), "after four days there's a road")
	Game.clock = clock_was
	Game.remove_item("coins", Game.count("coins"))
	for big: Npc in w.npcs:
		if not big.id in ["goblin_brute", "goblin_shaman"] or big.spawn.x > 60 or big.spawn.y > 60: continue
		for n: Npc in w.npcs:
			if n.id != "goblin" or n.spawn.x > 60 or n.spawn.y > 60: continue
			var gap := maxi(absi(n.spawn.x - big.spawn.x), absi(n.spawn.y - big.spawn.y)) - 6
			t.check(gap >= int(k.FIERCE[big.id]), "a beginner can fight the snib at %s without the %s at %s joining in" % [n.spawn, big.id, big.spawn])
	await t.talk("banker", {"wrong with the letters": 1, "get the mail back": 1})
	t.check(not Quest.started("post"), "the ledger comes first")
	Game.quests["ledger"] = 100
	k.act(_obj("goblin_postbox"), "Post-items")
	t.check(not w.object_at(_obj("goblin_stall").tile) == null and not _obj("goblin_stall").visible, "no market before the quest")
	await t.talk("banker", {"wrong with the letters": 1, "get the mail back": 1})
	t.check(Quest.at("post", 1), "a porter starts Second-Class Post")
	await t.talk("snib", {})
	t.check(Quest.at("post", 2), "Big Snib explains")
	await t.talk("grubble", {})
	t.check(Quest.at("post", 3) and Game.has("mail_reeve") and Game.free_slots() == Game.INV_SIZE - 7, "Grubble hands over seven letters")
	Game.remove_item("mail_wren")
	await t.talk("grubble", {})
	t.check(Game.has("mail_wren"), "a lost letter can be fetched again")
	await t.talk("fisher", {"smells of cinnamon": 1})
	t.check(Game.has("mail_marla") and Game.has("mail_pike"), "the wrong person doesn't take a letter")
	for r: Array in [["fisher", "salt in his beard"], ["baker", "cinnamon"], ["archer", "never misses"], ["coach", "always stretching"]]:
		await t.talk(r[0], {r[1]: 1, "Something else": 1} if r[1] != "salt in his beard" else {r[1]: 1})
	t.check(not Game.has("mail_pike") and not Game.has("mail_marla") and not Game.has("mail_wren") and not Game.has("mail_fenn"), "four letters find the right people")
	var bram: Npc = t.npc("sawyer")
	k.use_on(bram, "mail_bram", 0)
	Game.hud.auto_talk = func(_o: Array) -> int: return 0
	Game.hud.advance(0)
	await _frames(t)
	Game.hud.auto_talk = Callable()
	t.check(not Game.has("mail_bram") and Quest.at("post", 3), "a letter can be used on somebody")
	await t.talk("slayer_master", {"fought everything twice": 1})
	t.check(Quest.at("post", 4), "six letters delivered")
	for who: String in ["baker", "priest", "slayer_master"]: await t.talk(who, {})
	t.check(Quest.at("post", 5) and Game.has("reply_rhea"), "three people write to the snibs")
	Game.remove_item("reply_aldous")
	await t.talk("snib", {})
	t.check(Quest.at("post", 5), "Snib wants the seventh letter dealt with")
	k.use_on(_obj("reeve_door"), "mail_reeve", 0)
	t.check(k.flag("reeve_mail") == 2 and not Game.has("mail_reeve"), "the Reeve gets his letter")
	await t.talk("snib", {})
	t.check(Quest.at("post", 5), "and all three replies")
	await t.talk("priest", {})
	await t.talk("snib", {})
	t.check(Quest.done("post") and _obj("goblin_stall").visible and not DB.NPCS.goblin.has("aggro") and not DB.NPCS.goblin_shaman.has("aggro"), "Second-Class Post is finished, and the snibs are calm")
	Game.give("mail_reeve")
	Game.hud.auto_choose = 0
	k.item_act("mail_reeve", t.slot("mail_reeve"), "Open")
	t.check(k.flag("reeve_mail") == 1 and not Game.has("mail_reeve"), "the letter with the black seal can be opened instead")
	Game.inv.fill(null)
	for i: Array in [["coins", 60], ["oak_logs", 3], ["bread", 2], ["bronze_axe", 1], ["iron_arrow", 40]]: Game.give(i[0], i[1])
	k.act(_obj("goblin_postbox"), "Post-items")
	t.check(Game.count("coins") == 10 and Game.has("bread", 2) and Game.has("bronze_axe") and not Game.has("oak_logs") and int(Game.bank[Game.bank_index("iron_arrow")].qty) == 40, "the snib post takes everything but tools, food and coins")
	Game.hud.auto_choose = -1
	t.check(k.things("goblin_postbox").size() == 12, "there are twelve postboxes")
	Game.give("coins", 50)
	await t.talk("snib", {"dice": 1, "fifty": 1, "Roll again": 2})
	k.act(_obj("goblin_stall"), "Browse")
	t.check(DB.SHOPS.goblin_market.stock.size() == 7 and Game.shop_stock.goblin_market.size() >= 7, "the market has one odd thing: %s" % DB.SHOPS.goblin_market.stock[-1][0])
	Game.hud.close_windows()
	# Smoke Without Fire
	t.fresh(14); k.started()
	await t.talk("nettie", {"find out who": 1})
	t.check(not Quest.started("charcoal"), "Nettie wants level 15")
	t.fresh(20); k.started()
	await t.talk("nettie", {"find out who": 1})
	t.check(Quest.at("charcoal", 1), "Nettie asks about the blue smoke")
	k.paint()
	t.check(_obj("cold_camp").model_id == "cold_camp_blue", "the camps smoke")
	for c in k.things("cold_camp"): t.near(c); p.interact(c, "Search"); t.ticks(3)
	t.check(Quest.at("charcoal", 2) and _obj("cold_camp").model_id == "cold_camp", "three cold camps")
	await t.talk("nettie", {})
	t.check(Quest.at("charcoal", 3), "Nettie explains kilns")
	Game.give("willow_logs", 8)
	k.act(_obj("kiln"), "Stack")
	t.check(not is_instance_valid(k.Greyoak.panel), "only oak will do for the lesson")
	Game.give("oak_logs", 8)
	k.act(_obj("kiln"), "Stack")
	t.check(is_instance_valid(k.Greyoak.panel) and not Game.has("oak_logs"), "the kiln is stacked")
	for i in 600: if is_instance_valid(k.Greyoak.panel) and k.Greyoak.panel.done.is_valid(): k.Greyoak.panel.step(0.1)
	t.check(Quest.at("charcoal", 3) and Game.has("oak_logs", 8), "a sulking kiln goes out, and Nettie gives more logs")
	await _frames(t, 3)
	k.act(_obj("kiln"), "Stack")
	var secs := _tend(k)
	t.check(Quest.at("charcoal", 4) and Game.count("charcoal") >= 8, "somebody who looks twice a second makes charcoal in %d seconds" % secs)
	await t.talk("nettie", {})
	t.check(Quest.done("charcoal") and Game.has("wisp_lantern") and t.npc("lost_light") == null, "the marsh light comes in from the cold")
	await _frames(t, 3)
	Game.inv.fill(null)
	Game.xp["firemaking"] = float(DB.xp_for(30))
	Game.give("willow_logs", 8)
	var x: float = Game.xp.firemaking
	k.act(_obj("kiln"), "Stack")
	_tend(k)
	t.check(Game.has("charcoal", 8) and Game.xp.firemaking > x, "and again whenever you like: %d Kindling XP" % int(Game.xp.firemaking - x))
	# Away from the forest first: something there may pick a fight in the middle of the smelting.
	t.p.teleport(Vector2i(63, 65))
	Game.give("iron_ore")
	Game.xp["smithing"] = float(DB.xp_for(30))
	Actions.produce(DB.recipes.filter(func(r: Dictionary) -> bool: return r.out == "steel_bar" and r["in"].has("charcoal"))[0], 1)
	t.ticks(8)
	t.check(Game.has("steel_bar") and Game.count("charcoal") == 6, "charcoal does the work of coal")

## Somebody who looks at the gauge twice a second. Returns how long it took.
static func _tend(k: Pack) -> int:
	var pn: KilnPanel = k.Greyoak.panel
	var i := 0
	while is_instance_valid(pn) and pn.done.is_valid() and i < 2000:
		i += 1
		if i % 5 == 0 and pn.heat < 0.48: pn.log_on()
		if i % 5 == 0 and pn.heat > 0.63: pn.turf_on()
		pn.step(0.1)
	return i / 10

# ---------------------------------------------------------------- the Rootcellar
static func _spiders(k: Pack, t: Node) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	var B: GDScript = k.Brood
	var cellar: Vector2i = B.box().position
	t.fresh(45); k.started()
	Game.quests["charcoal"] = 100
	t.near(_obj("elder_hollow"))
	p.interact(_obj("elder_hollow"), "Enter"); t.ticks(3)
	t.check(p.tile.y < MapData.SURFACE_H, "nobody goes down before talking to Wendel")
	await t.talk("wendel", {"big dead one": 1, "go down and look": 1})
	t.check(Quest.at("spiders", 1), "Wendel has started to worry")
	p.interact(_obj("elder_hollow"), "Enter"); t.ticks(3)
	t.check(p.tile.y < MapData.SURFACE_H, "it's too dark without a lantern")
	Game.give("lantern")
	t.near(_obj("elder_hollow"))
	p.interact(_obj("elder_hollow"), "Enter"); t.ticks(3)
	t.check(B.box().has_point(p.tile), "down the hollow tree with a lantern")
	w.refresh_conditions()
	var way: Array = w.find_path(p.tile, cellar + Vector2i(33, 14))
	t.check(way.is_empty() or way.back() != cellar + Vector2i(33, 14), "the first web is in the way")
	k.act(_obj("web_wall_1"), "Burn")
	t.check(_obj("web_wall_1").visible, "a web needs a candle")
	Game.give("candle"); Game.give("tinderbox")
	for i in [1, 2, 3]:
		var o := _obj("web_wall_%d" % i)
		var from := p.tile
		var path: Array = w.path_to_entity(from, o)
		t.check(not path.is_empty(), "you can walk to web %d" % i)
		if not path.is_empty(): p.teleport(path.back())
		p.interact(o, "Burn"); t.ticks(3)
	t.check(Quest.at("spiders", 2), "three walls of web")
	var n := 0
	Game.hud.auto_talk = func(_o: Array) -> int: return 0
	for b in k.things("bundle").slice(0, 5):
		n += 1
		p.teleport(b.tile + Vector2i(0, 1) if not w.is_blocked(b.tile + Vector2i(0, 1)) else b.tile + Vector2i(1, 0))
		k.act(b, "Cut-down")
		await _frames(t, 20)
		t.ticks(2)
	Game.hud.auto_talk = Callable()
	t.check(Quest.at("spiders", 3) and Game.has("pims_boot") and Game.has("policy"), "five bundles: husks, a salesman and a boot")
	t.check(w.npcs.filter(func(q: Npc) -> bool: return q.id == "husk_out").size() == 3, "three of them were cross")
	for q in w.npcs.duplicate(): if q.id == "husk_out": w.remove_npc(q)
	# The great web
	Game.hp = Game.max_hp()
	# Husks near by would draw somebody who hits back off the strand.
	Game.auto_retaliate = false
	var web: Rect2i = B.web_box()
	path_check(t, w, p.tile, Vector2i(web.position.x + 2, web.end.y + 1), "the great web can be reached")
	p.teleport(Vector2i(web.position.x + 2, web.end.y + 1))
	t.ticks(1)
	t.check(B._shown >= 0, "the strands tremble when you come near")
	var lit := {}
	for i in 24:
		t.ticks(1)
		for s in k.things("web_strand"): if s.model_id == "web_strand_lit": lit[int(s.data.row)] = int(s.data.col)
	t.check(lit.size() == 7, "seven safe strands show, %d" % lit.size())
	for r: int in lit: t.check(lit[r] == B.way()[r], "row %d shows the right strand" % r)
	for i in 6: t.check(absi(int(B.way()[i]) - int(B.way()[i + 1])) <= 1, "each safe strand is next to the last")
	p.stop()
	p.place(Vector2i(web.position.x + posmod(int(B.way()[0]) + 2, 5), web.end.y - 1))
	t.ticks(1)
	t.check(p.tile.y == web.end.y + 1 and w.npcs.any(func(q: Npc) -> bool: return q.id == "brood_young"), "the wrong strand throws you back, and she sends her young")
	for q in w.npcs.duplicate(): if q.id == "brood_young": w.remove_npc(q)
	p.walk_to(Vector2i(web.position.x + int(B.way()[0]), web.end.y - 1))
	t.until(func() -> bool: return p.path.is_empty(), 10)
	for r in range(1, 7): p.walk_to(Vector2i(web.position.x + int(B.way()[r]), web.end.y - 1 - r)); t.until(func() -> bool: return p.path.is_empty(), 6)
	p.walk_to(Vector2i(web.position.x + 2, web.position.y - 2)); t.until(func() -> bool: return p.path.is_empty(), 10)
	t.check(Quest.at("spiders", 4), "step by step over the great web, at %s" % (p.tile - cellar))
	Game.auto_retaliate = true
	# The Broodmother, at level 45 in verdite
	for dodge: bool in [true, false]:
		Game.quests["spiders"] = 4
		_wear(KIT)
		Game.hp = Game.max_hp()
		p.teleport(cellar + Vector2i(33, 30))
		k.act(_obj("brood_nest"), "Shake")
		t.check(is_instance_valid(B._mother), "she wakes up")
		var r := _duel(t, func() -> Npc: return B._mother, dodge)
		print("    The Broodmother, level 45, %s the thread: %d damage in %d seconds" % ["stepping off" if dodge else "standing in", r[0], r[1]])
		t.check(r[2] and Quest.at("spiders", 5), "the Broodmother can be beaten")
		t.ticks(12)
	# The least anybody can bring: level 32, in cobalt.
	t.fresh(32); k.started()
	Game.quests["spiders"] = 100
	_wear({"weapon": "cobalt_sword", "body": "cobalt_platebody", "legs": "cobalt_platelegs", "head": "cobalt_helm", "shield": "cobalt_shield"})
	p.teleport(cellar + Vector2i(33, 30))
	k.act(_obj("brood_nest"), "Shake")
	var low := _duel(t, func() -> Npc: return B._mother, true, false, 1500)
	print("    The Broodmother, level 32 in dusksteel, stepping off the thread: %d damage in %d seconds" % [low[0], low[1]])
	t.check(low[2] and low[0] < 200, "she's fair at the level the quest asks for")
	t.ticks(12)
	k.act(_obj("brood_nest"), "Shake")
	t.ticks(3)
	p.teleport(cellar + Vector2i(33, 56)); t.ticks(2)
	t.check(not is_instance_valid(B._mother), "leaving sends her back up")
	Game.give("pims_boot")
	for home in [0, 1]:
		Game.quests["spiders"] = 5
		await t.talk("pim", {"Stay, if you like": 1} if home == 0 else {"Come home": 1})
		t.check(Quest.at("spiders", 6) and k.flag("pim_home") == home, "Pim decides, %d" % home)
		await t.talk("wendel", {})
		t.check(Quest.done("spiders") and t.npc("pim_home" if home == 1 else "pim_shop").present() and not t.npc("pim_shop" if home == 1 else "pim_home").present(), "What the Spiders Kept is finished, and Pim is where he said he would be")
		await t.talk("pim_home" if home == 1 else "pim_shop", {"make with it": 1})
	Game.inv.fill(null)
	Game.give("spidersilk", 20); Game.give("needle"); Game.give("thread", 3); Game.give("maple_longbow_u")
	Game.xp["crafting"] = float(DB.xp_for(40)); Game.xp["fletching"] = float(DB.xp_for(60))
	for out: String in ["silk_string", "silkweave_hood", "silkweave_skirt", "silkweave_top", "maple_longbow"]:
		Actions.produce(DB.recipes.filter(func(r: Dictionary) -> bool: return r.out == out and (out != "maple_longbow" or r["in"].has("silk_string")))[0], 1)
		t.ticks(7)
		t.check(Game.has(out), "spidersilk makes a %s" % out)

static func path_check(t: Node, w: World, a: Vector2i, b: Vector2i, what: String) -> void:
	var path: Array = w.find_path(a, b)
	t.check(not path.is_empty() and path.back() == b, what)

# ---------------------------------------------------------------- Ironback and the ogre
static func _eastbank(k: Pack, t: Node) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	var E: GDScript = k.Eastbank
	t.fresh(12); k.started()
	k.act(_obj("pithead_lift"), "Ride")
	t.check(p.tile.y < MapData.SURFACE_H, "the lift is broken")
	await t.talk("tilda", {"look worried": 1, "mend it": 1})
	t.check(Quest.at("canary", 1), "Tilda has lost three miners")
	await t.talk("tilda", {})
	t.check(Quest.at("canary", 1), "she wants planks")
	Game.give("normal_plank", 2); Game.give("nails", 10); Game.give("hammer")
	await t.talk("tilda", {})
	t.check(Quest.at("canary", 2) and Game.has("canary_cage") and not Game.has("normal_plank") and Game.has("hammer"), "the lift is mended")
	t.check(not E.ride(2) and not E.ride(3) and E.ride(1), "only level 1 is open")
	var l1: Vector2i = Map.cave_at(E.L1).position
	t.check(Map.cave_at(E.L1).has_point(p.tile), "down to level 1")
	# Every fork can be told apart, and the canary is wrong once.
	Game.give("candle"); Game.give("tinderbox")
	for m in k.things("tunnel_mouth"):
		var bad: bool = E.bad(m.data.fork, m.data.side)
		k.act(m, "Hold-up-canary")
		var sings: bool = "sings" in t.log_lines[-1]
		k.act(m, "Hold-up-candle")
		t.check(("tall" in t.log_lines[-1]) == not bad, "the candle tells the truth at fork %d %s" % [m.data.fork, m.data.side])
		t.check(sings == (not bad or int(m.data.fork) == 2), "the canary at fork %d %s" % [m.data.fork, m.data.side])
		var inside: Vector2i = m.tile + {"n": Vector2i(1, -2), "s": Vector2i(1, 2), "e": Vector2i(2, 1)}[m.data.side]
		t.check(Map.BAD.any(func(r: Rect2i) -> bool: return r.has_point(inside - l1)) == bad, "the air past fork %d %s is what it should be" % [m.data.fork, m.data.side])
	p.teleport(l1 + Vector2i(20, 12))
	var hp := Game.hp
	t.ticks(6)
	t.check(Game.hp <= hp - 2, "bad air hurts, %d" % (hp - Game.hp))
	t.ticks(60)
	t.check(Game.hp > 0 and not p.dying and p.tile != l1 + Vector2i(20, 12), "but it doesn't kill")
	Game.hp = Game.max_hp()
	var lost := Game.hp
	p.walk_to(l1 + Vector2i(51, 12))
	t.until(func() -> bool: return p.path.is_empty(), 200)
	t.check(p.tile == l1 + Vector2i(51, 12) and Game.hp == lost, "the good tunnels lead to the miners, unhurt")
	for sacked in [false, true]:
		Game.quests["canary"] = 2
		if not Game.has("canary_cage"): Game.give("canary_cage")
		await t.talk("miner_2", {})
		t.check(Quest.at("canary", 3), "the miners have a club")
		if sacked: await t.talk("tilda", {"should I tell them": 1})
		else: await t.talk("pickett", {})
		t.check(Quest.at("canary", 4) and Game.has("tilda_letter" if sacked else "tea_tin"), "something to bring them")
		await t.talk("miner_1", {})
		t.check(Quest.done("canary") and k.flag("tea") == (2 if sacked else 1) and not Game.has("canary_cage"), "The Canary Club is finished")
		Game.give("coins", 3); Game.energy = 10.0; Game.flags["tea_at"] = 0
		k.act(_obj("tea_urn"), "Drink-tea")
		t.check(Game.energy >= 60.0 and int(Game.boosts.mining) == 2 and Game.has("coins") == not sacked, "tea at the pithead")
		Game.inv.fill(null)
	p.teleport(l1 + Vector2i(20, 12)); hp = Game.hp; t.ticks(6)
	t.check(Game.hp >= hp, "the air is good now")
	t.check(E.ride(2) and not E.ride(3), "level 2 is open, and level 3 wants level 60")
	t.fresh(75); k.started(); Game.quests["canary"] = 100
	t.check(E.ride(3) and Map.cave_at("Ironback Deep, level 3").has_point(p.tile), "down to level 3")
	for q: Array in [["rock_limestone", "limestone"], ["rock_fine", "fine_essence"], ["rock_amber", "amber"]]:
		Game.inv.fill(null); Game.give("sunsteel_pickaxe")
		var o := _obj(q[0])
		for d: Vector2i in [Vector2i(0, 1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1)]: if not w.is_blocked(o.tile + d): p.teleport(o.tile + d); break
		p.interact(o, "Mine")
		t.until(func() -> bool: return Game.has(q[1]), 400)
		t.check(Game.has(q[1]), "%s gives %s" % q)
	p.stop()
	# The coal sack, and fine essence
	Game.inv.fill(null)
	Game.give("coal_sack"); Game.give("sunsteel_pickaxe")
	Game.add_item("coal"); Game.note("mine", "coal")
	t.check(not Game.has("coal") and k.flag("coal_sack") == 1, "coal goes into the sack")
	Game.give("coal", 25)
	k.item_act("coal_sack", 0, "Fill")
	t.check(k.flag("coal_sack") == 24 and Game.count("coal") == 2, "the sack holds 24")
	k.use_on(_obj("bank_chest"), "coal_sack", 0)
	t.check(k.flag("coal_sack") == 0 and Game.bank_index("coal") >= 0, "and tips out at Left Luggage")
	Game.inv.fill(null)
	Game.give("fine_essence", 10); Game.give("rune_essence", 2)
	var alt := _obj("rune_altar", "rune", "air")
	t.near(alt); p.interact(alt, "Craft-rune"); t.ticks(3)
	t.check(not Game.has("fine_essence") and not Game.has("rune_essence") and Game.has("air_rune", 12), "both kinds of motestone make motes")
	# Dinner for One Ogre
	t.fresh(35); k.started()
	t.check(DB.NPCS.ogre.has("aggro"), "ogres are fierce at first")
	var rock := _obj("carved_rock")
	t.near(rock)
	Game.hud.auto_talk = func(_o: Array) -> int: return 0
	p.interact(rock, "Read"); t.ticks(3)
	await _frames(t)
	Game.hud.auto_talk = Callable()
	t.check(Quest.at("ogre", 1) and not DB.NPCS.ogre.has("aggro"), "the rocks are reviews")
	await t.talk("grumbold", {})
	t.check(Quest.at("ogre", 2), "Grumbold describes three courses")
	Game.give("baked_potato", 2); Game.give("lobster", 2); Game.give("candle")
	k.act(_obj("ogre_table"), "Lay-table")
	t.check(Quest.at("ogre", 2) and Game.has("lobster", 2) and "two of the three" in t.log_lines[-1], "two courses aren't enough")
	Game.give("cake", 2)
	k.act(_obj("ogre_table"), "Lay-table")
	t.check(Quest.at("ogre", 3) and Game.free_slots() == Game.INV_SIZE, "the table is laid")
	await t.talk("grumbold", {})
	t.check(Quest.done("ogre"), "Dinner for One Ogre is finished")
	var cooked := 0
	for id: String in DB.items:
		if not DB.items[id].has("heal"): continue
		Game.inv.fill(null)
		Game.give(id, 2)
		k.use_on(t.npc("grumbold"), id, 0); k.use_on(t.npc("grumbold"), id, 0)
		if Game.count(id) == 1: cooked += 1
	t.check(cooked == k.Critic.dishes().size() and cooked >= 30 and Game.found.has("tasting_spoon") and Game.found.has("star_hat"), "Grumbold reviews %d dishes, each of them once" % cooked)
	t.check(_obj("star_stone").visible, "and carves them on stones")
	k.act(_obj("star_stone"), "Read")
	Game.inv.fill(null)
	Game.xp["cooking"] = float(DB.xp_for(45))
	Game.give("raw_trout", 12)
	k.act(_obj("grumbolds_pot"), "Cook-five")
	t.ticks(6)
	t.check(Game.count("trout") == 5, "the pot cooks five at once, %d" % Game.count("trout"))
	t.ticks(30)
	t.check(Game.count("trout") == 12, "and carries on until everything is done")
	Game.inv.fill(null)
	Game.give(k.Critic.todays())
	await t.talk("grumbold", {"fancy today": 1, "Here you are": 1})
	t.check(Game.count("coins") >= 150 and not Game.has(k.Critic.todays()), "the dish of the day pays once")
	var door := _obj("haulage_door", "end", 0)
	t.near(door); p.interact(door, "Go-in"); t.ticks(3)
	t.check(p.tile.distance_to(_obj("haulage_door", "end", 1).tile) < 4.0, "the old haulage way comes out by Bandit Hollow")
	# Fenn's ribbons
	t.fresh(35); k.started()
	for i in 5: Game.note("lap", "fenn"); Game.ticks += 60
	t.check(Game.count("ribbon") == 15, "five laps at level 35 give %d ribbons" % Game.count("ribbon"))
	Game.give("ribbon", 400)
	for i in 6: await t.talk("coach", {"Spend ribbons": 1, "Runner's": 1})
	t.check(E.RIBBONS.all(func(r: Array) -> bool: return Game.has(r[0])), "the whole runner's outfit")
	for r: Array in E.RIBBONS: Game.equip_slot(t.slot(r[0]))
	Game.running = true
	var used := []
	for on in [true, false]:
		if not on: Game.equip.clear()
		p.teleport(Vector2i(63, 75)); Game.energy = 100.0
		p.walk_to(Vector2i(63, 95)); t.until(func() -> bool: return p.path.is_empty(), 40)
		used.append(100.0 - Game.energy)
	t.check(used[0] < used[1] * 0.75, "running costs %.1f in the outfit, and %.1f without" % used)

# ---------------------------------------------------------------- Bandit Hollow
## How many numbers of a guess are right and in place, and right but elsewhere.
static func _score(code: Array, guess: Array) -> Array:
	var there := 0
	var near := 0
	for i in 3:
		if code[i] == guess[i]: there += 1
		elif guess[i] in code: near += 1
	return [there, near]

static func _vault(k: Pack, t: Node) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	var V: GDScript = k.Vault
	t.fresh(46); k.started()
	await t.talk("colm", {"get your share": 1})
	t.check(Quest.at("thieves", 1), "Colm wants to leave")
	var down := _obj("vault_stairs")
	t.near(down); p.interact(down, "Climb-down"); t.ticks(3)
	t.check(p.tile.y < MapData.SURFACE_H, "staff only")
	var hoods := func() -> int: return w.ground_items.filter(func(g: GroundItem) -> bool: return g.id == "bandit_coif").size()
	var had: int = hoods.call()
	for i in 3: k.killed(t.npc("cutthroat"))
	t.check(hoods.call() == maxi(had, 1), "the first cutthroat hands it over, and only the first")
	Game.give("bandit_coif"); Game.equip_slot(t.slot("bandit_coif")); t.ticks(6)
	t.check(Quest.at("thieves", 2) and not DB.NPCS.bandit.has("aggro") and not DB.NPCS.cutthroat.has("aggro"), "the hood is the interview")
	t.near(down); p.interact(down, "Climb-down"); t.ticks(3)
	t.check(V.box().has_point(p.tile), "down to the vault")
	path_check(t, w, p.tile, V.hall(), "the vault door can be reached")
	# The scratches allow one answer.
	var fits := []
	for n in 1000:
		var a := [n / 100, n / 10 % 10, n % 10]
		if _score(a, [5, 0, 4]) == [0, 1] and _score(a, [7, 4, 1]) == [0, 3] and _score(a, [3, 6, 0]) == [0, 0] and _score(a, [6, 5, 1]) == [0, 1]: fits.append(a)
	t.check(fits == [V.CODE], "the scratches fit one number: %s" % [fits])
	k.act(_obj("vault_door"), "Open")
	t.check(is_instance_valid(V.panel), "the lock")
	V.panel._end(false)
	V.try_code([1, 7, 4])
	t.check(Quest.at("thieves", 2), "a wrong number does nothing")
	V.try_code([4, 1, 7])
	t.check(Quest.at("thieves", 3) and Game.has("receipts"), "the vault is open, and empty")
	for side in [1, 0]:
		Game.quests["thieves"] = 3
		_wear({})
		await t.talk("nan", {"I came for Colm": 1} if side == 1 else {"Colm sent me": 1})
		if side == 1:
			t.check(Quest.at("thieves", 5), "Nan will settle it like thieves")
			for style in [0, 1, 2]:
				Game.quests["thieves"] = 5
				_wear(KIT)
				Game.hp = Game.max_hp()
				p.teleport(V.hall())
				Game.hud.auto_choose = 0
				k.act(_obj("vault_door"), "Open")
				Game.hud.auto_choose = -1
				t.check(is_instance_valid(V._nan) and V.den().has_point(p.tile), "into the back room")
				if style == 2: Game.give("lantern")
				var r := _duel(t, func() -> Npc: return V._nan, style > 0, style == 2)
				print("    Red Nan, level 46, %s: %d damage in %d seconds" % [["standing on the kegs", "stepping away from the kegs", "kicking the kegs, with a lantern"][style], r[0], r[1]])
				t.check(r[2] and Quest.at("thieves", 6), "Red Nan can be beaten")
				t.ticks(12)
				t.check(not w.objects.any(func(o: WorldObject) -> bool: return o.id == "nan_keg") and w.CLIMATES.vaultdark[5] > 0.5, "the room is tidy afterwards")
		else:
			t.check(Quest.at("thieves", 6) and k.flag("colm_free") == 0, "no fight, if you side with Nan")
			Game.quests["thieves"] = 5; Game.flags["colm_free"] = 1
			await t.talk("nan", {"keep him": 1})
			t.check(Quest.at("thieves", 6) and k.flag("colm_free") == 0, "and somebody who thinks again can still do that")
		await t.talk("colm", {})
		t.check(Quest.done("thieves") and t.npc("colm_free" if side == 1 else "colm").present() and not t.npc("colm" if side == 1 else "colm_free").present(), "Honour Among Thieves is finished")
	t.check(not DB.NPCS.bandit.has("aggro"), "bandits leave you alone, even without the hat")
	# Losing to Nan costs nothing.
	Game.inv.fill(null)
	Game.give("vault_token"); Game.give("coins", 1000); Game.give("sunsteel_sword")
	p.teleport(V.hall())
	Game.hud.auto_choose = 1
	k.act(_obj("vault_door"), "Open")
	Game.hud.auto_choose = -1
	t.check(is_instance_valid(V._nan) and not Game.has("vault_token") and Game.count("coins") == 990, "another fight for a token, and she takes one coin in a hundred")
	p.hurt(999); t.ticks(8)
	t.check(not p.dying and Game.hp > 0 and Game.has("sunsteel_sword") and p.tile == V.DOORSTEP and not is_instance_valid(V._nan), "you wake up on the doorstep with everything")
	# The robbery: caught, then done properly by somebody who walks and looks where the lights are going.
	V.rob()
	t.check(V.robbing() and w.npcs.filter(func(n: Npc) -> bool: return n.id == "vault_guard").size() == 8, "eight on watch")
	p.place(V._job.watch[0].light[-1]); t.ticks(1)
	t.check(not V.robbing() and p.tile == V.hall() and not w.npcs.any(func(n: Npc) -> bool: return n.id == "vault_guard"), "the light catches you")
	for lv: int in [40, 60]:
		var got := []
		for go in 3:
			t.fresh(lv); k.started(); Game.quests["thieves"] = 100
			seed(go + lv)
			var x: float = Game.xp.thieving
			V.rob()
			var secs := _sneak(k, t)
			got.append("%d boxes in %ds, %d XP, %d coins" % [k.flag("vault_best"), secs, int(Game.xp.thieving - x), Game.count("coins")])
			if go == 0: t.check(k.flag("vault_best") == 4, "all four boxes at level %d, %s" % [lv, got[-1]])
		print("    Nan's vault, level %d: %s" % [lv, "; ".join(got)])

## Plays the robbery at walking pace. Looks ahead at where the lights will be. Returns the seconds it took.
static func _sneak(k: Pack, t: Node) -> int:
	var w: World = Game.world
	var p: Player = Game.player
	var V: GDScript = k.Vault
	var from := Game.ticks
	const AHEAD := 36
	while V.robbing() and Game.ticks - from < 310:
		var room := -1
		for n in 4: if not n in V._job.open: room = n; break
		var goal: Array = []
		var base: Vector2i = V.box().position
		if room < 0: var r := Map.room(3).position; goal = [base + Vector2i(r.x + 10, 11), base + Vector2i(r.x + 9, 12)]
		else: var r := Map.room(room).position; goal = [base + Vector2i(r.x + 6, 3), base + Vector2i(r.x + 5, 2), base + Vector2i(r.x + 7, 2)]
		if p.tile in goal and room < 0: k.act(_obj("rope_out", "room", 3), "Leave"); break
		# Where the lights will be: the watch take one step every other tick.
		var lights: Array = []
		var sim: Array = V._job.watch.map(func(g: Dictionary) -> Dictionary: return {"at": g.npc.tile, "to": g.to, "way": g.way, "dir": g.dir})
		for i in range(1, AHEAD + 1):
			var lit := {}
			for g: Dictionary in sim:
				if (Game.ticks + i) % 2 == 0:
					if g.at == g.way[g.to]: g.to = (g.to + 1) % g.way.size()
					var to: Vector2i = g.way[g.to]
					g.dir = Vector2i(signi(to.x - g.at.x), 0) if to.x != g.at.x else Vector2i(0, signi(to.y - g.at.y))
					g.at += g.dir
				lit[g.at] = true
				for a in range(1, 4): for s in range(-1, 2): lit[g.at + g.dir * a + Vector2i(g.dir.y, g.dir.x) * s] = true
			lights.append(lit)
		# The first step of the way that gets to the goal soonest and stays out of the light.
		var here := {p.tile: []}
		var best: Array = []
		var plan: Array = []
		for i in AHEAD:
			var next := {}
			for q: Vector2i in here:
				for d: Vector2i in [Vector2i.ZERO, Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var u := q + d
					if next.has(u) or lights[i].has(u) or (d != Vector2i.ZERO and not w.can_step(q, d)): continue
					if i == 0 and not _safe(w, u, lights.slice(1)): continue
					next[u] = here[q] + [u]
			if next.is_empty(): break
			here = next
			for g: Vector2i in goal: if plan.is_empty() and here.has(g): plan = here[g]
			best = here.values()[0]
		if p.tile in goal and room >= 0 and not lights[0].has(p.tile) and _safe(w, p.tile, lights.slice(1)):
			if not p.activity.is_valid(): k.act(_obj("strongbox", "room", room), "Crack")
			w.tick()
			continue
		if plan.is_empty(): plan = best
		p.stop()
		if plan.is_empty(): w.tick(); continue
		p.place(plan[0])
		w.tick()
	return int((Game.ticks - from) * DB.TICK)

## Whether somebody who stands here can still get out of the way of every light that is coming.
static func _safe(w: World, at: Vector2i, lights: Array) -> bool:
	var here := {at: true}
	for i in lights.size():
		var next := {}
		for q: Vector2i in here:
			for d: Vector2i in [Vector2i.ZERO, Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if not next.has(q + d) and not lights[i].has(q + d) and (d == Vector2i.ZERO or w.can_step(q, d)): next[q + d] = true
		if next.is_empty(): return false
		here = next
	return true

# ---------------------------------------------------------------- the rest
static func _extras(k: Pack, t: Node) -> void:
	var w: World = Game.world
	var p: Player = Game.player
	t.fresh(70); k.started()
	# Foxes
	k.act(_obj("fox_start"), "Track")
	t.check(k.Greyoak._trail.size() == 4 and "paces" in t.log_lines[-1], "a fox trail: %s" % t.log_lines[-1])
	k.act(_obj("fox_marks", "spot", int(k.Greyoak._trail[2])), "Search")
	t.check(k.Greyoak._trail.size() == 4, "the wrong spot doesn't help")
	while not k.Greyoak._trail.is_empty(): k.act(_obj("fox_marks", "spot", int(k.Greyoak._trail[0])), "Search")
	t.check(Game.has("fox_fur") and Game.xp.hunter > float(DB.xp_for(70)), "the fox at the end of it")
	# Mushrooms, sap and nests
	k.paint()
	var rings: Array = k.things("mushroom_ring").filter(func(o: WorldObject) -> bool: return o.visible)
	t.check(rings.size() == 1, "one ring of mushrooms today")
	t.near(rings[0]); p.interact(rings[0], "Gather"); t.ticks(4)
	t.check(Game.has("cave_mushroom") and not rings[0].visible, "and it's gone until tomorrow")
	Game.inv.fill(null)
	Game.give("bucket", 2)
	var tree := _obj("maple")
	t.near(tree); p.interact(tree, "Tap"); t.ticks(3)
	t.check(Game.has("maple_sap"), "tap a maple")
	k.act(tree, "Tap")
	t.check(Game.count("maple_sap") == 1, "a maple takes its time")
	for i in 60: Game.inv[5] = {"id": "nest", "qty": 1}; k.item_act("nest", 5, "Search"); for j in 28: if j != 5 and j > 2: Game.inv[j] = null
	t.check(int(Game.record.search.nest) == 60, "nests can be searched")
	seed(3)
	p.teleport(Vector2i(29, 47))
	for i in 600: Game.note("chop", "oak_logs")
	t.check(Goals.is_done("greyoak_e1"), "logs chopped in Greyoak count")
	p.teleport(Vector2i(100, 29))
	for i in 25: Game.note("mine", "iron_ore")
	t.check(Goals.is_done("eastbank_e1"), "ore mined at Ironback counts")
	t.check(w.ground_items.any(func(g: GroundItem) -> bool: return g.id == "nest"), "nests fall out of trees")
	for g in w.ground_items.duplicate(): w.remove_ground(g)
	# Everything new can be made.
	for q in ["spiders", "charcoal"]: Game.quests[q] = 100
	for r in DB.recipes:
		if not DB.items.has(r.out): continue
		var mine: bool = r.out in ["boar", "miners_pasty", "boar_pie", "syrup", "flapjack", "fox_scarf", "bear_cloak", "amber_amulet", "mining_potion_3"] or r["in"].has("limestone") or r["in"].has("charcoal")
		if not mine: continue
		Game.inv.fill(null)
		for s: String in ["cooking", "crafting", "herblore", "smithing"]: Game.xp[s] = float(DB.xp_for(75))
		for i: String in r["in"]: Game.give(i, r["in"][i])
		for i: String in r.tools: Game.give(i)
		var tries := 0
		while not Game.has(r.out) and tries < 6:
			tries += 1
			for i: String in r["in"]: if not Game.has(i, r["in"][i]): Game.give(i, r["in"][i])
			Actions.produce(r, 1); t.ticks(9)
		t.check(Game.has(r.out, r.qty), "make %s" % r.out)
	# Food that does more than fill you
	for f: Array in [["miners_pasty", "mining", 3], ["flapjack", "agility", 3]]:
		Game.inv.fill(null); Game.give(f[0]); Game.boosts[f[1]] = 0; p.eat_cd = 0
		Actions.item_action(0, "Eat")
		t.check(int(Game.boosts[f[1]]) == f[2], "a %s lifts %s" % [f[0], f[1]])
	Game.inv.fill(null); Game.give("pickett_pie"); p.eat_cd = 0; Actions.item_action(0, "Eat")
	# A bundle at random, and the perks
	for b in 30:
		var o: WorldObject = k.things("bundle")[b % 8]
		o.depleted = false
		k.act(o, "Cut-down")
	t.check(Game.has("spidersilk"), "bundles are worth cutting down again")
	for n in w.npcs.duplicate(): if n.id == "husk_out": w.remove_npc(n)
	for id: String in ["greyoak", "eastbank"]: for tier: String in DB.DIARIES[id].tiers: Game.goals["claim_%s_%s" % [id, tier]] = true
	t.check(k.Post.price() == 25 and k.sack_size() == 36, "area task perks work")
	Game.inv.fill(null)
	Game.give("coins", 100)
	Game.hud.open_shop("pickett"); Game.hud.windows.shop_buy("pickett_pie", 2); Game.hud.close_windows()
	t.check(Game.has("pickett_pie", 2) and Game.count("coins") == 100 - 90 + 44, "half-price pies, %d coins left" % Game.count("coins"))
	for id: String in ["snib_tele", "hollow_tele"]: t.check(not DB.spell(id).is_empty() and not w.is_blocked(Vector2i(DB.spell(id).to[0], DB.spell(id).to[1])), "%s lands well" % id)
	Game.goals.clear()
	Game.equip.clear()
	t.fresh(1); k.started()
