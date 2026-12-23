extends Pack
## The Forfeit, and the end of the story: The Last Straw, Final Demand, Settling Up, and A Letter, Late.
## This pack must stand first in Packs.LIST: people in Hearthmoor ask it first, because it has the newest things to say.
const Map := preload("map.gd")
const Rows := preload("rows.gd")
const Rent := preload("arrears.gd")
const Siege := preload("siege.gd")
const Settle := preload("settle.gd")
const Table := preload("table.gd")
const Folk := preload("folk.gd")

func _init() -> void: id = "finale"
func tables() -> Dictionary: return Rows.tables(self)
func build(m: MapData) -> void: Map.build(m)
func build_late(m: MapData) -> void: Map.build_late(m)
static func at(x: int, z: int) -> Vector2i: return Map.AT + Vector2i(x, z)
static func flag(k: String) -> int: return int(Game.flags.get(k, 0))
## The coach, and the halls behind doors that only open during Settling Up.
func arrivals() -> Array[Vector2i]:
	var h := Settle.zone("The Counting House").position
	return [at(14, 56), h + Vector2i(14, 34), h + Vector2i(14, 17), at(97, 13)]
func gifts() -> Array: return ["old_deed", "carpet_bag", "page_seven", "tally_bundle", "forfeit_crate", "old_letter", "tally_cape", "place_card", "black_apple", "black_cutting", "birthday_slice", "bond_rune", "iron_ledger", "bond_order"]
func gaffer() -> Array: return Folk.GAFFER

func recipes() -> void:
	var cook := {"ticks": 4, "event": "cook", "verb": "cook", "anim": "use", "sfx": "cook"}
	DB.recipe("cooking", 82, 205.0, {"raw_carp": 1}, "gilt_carp", 1, "cook", [], cook.merged({"burn": 98}))
	DB.recipe("cooking", 86, 230.0, {"black_apple": 2, "flour": 1, "sugar": 1}, "black_crumble", 1, "range", [], cook.merged({"burn": 99, "verb": "bake", "returns": ["pot"]}, true))
	DB.recipe("smithing", 95, 620.0, {"iron_ledger": 4, "sunsteel_bar": 2}, "ledger_shield", 1, "anvil", ["hammer"], {"ticks": 5, "event": "smith", "verb": "smith", "anim": "smith", "sfx": "smith", "quest": "settle"})
	# Final Demand asks for most of what there is to do, whatever that comes to by now.
	var all := 0
	for q: String in DB.QUESTS: if not q in ["demand", "settle", "letter"]: all += int(DB.QUESTS[q].points)
	DB.QUESTS.demand.needs["points"] = mini(55, all * 2 / 3)

# ---------------------------------------------------------------- the engine asks
func tally_brain(n: Npc) -> bool: return Settle.brain(n)
func guest_brain(n: Npc) -> bool: return Table.brain(n)
func seat_here() -> bool: return Settle.seated()
func copy_here() -> bool: return Quest.done("settle") and not Settle.fighting()
func bench_quill() -> bool: return Quest.done("settle") and (not Quest.done("letter") or Folk.leaving)
## One slice, for most of the day. When somebody takes it, another turns up in the end.
func slice_out() -> bool: return Quest.done("letter") and not Folk.leaving and Game.clock > float(Game.flags.get("slice_at", 0.0))

func started() -> void:
	Rent.started()
	Rent.weather()
	Siege.reset()
	Settle.started()
	Table.started()
	Folk.started()
	Game.world.refresh_conditions()

func tick() -> void:
	Settle.tick()
	Table.tick()
	Siege.tick()
	Rent.tick()
	Folk.tick()
	_account()

func noted(kind: String, what: String, _n: int) -> void:
	Rent.noted(kind, what)
	Table.noted(kind)

func killed(n: Npc) -> void:
	Rent.luck(n)
	if Settle.killed(n) or Table.killed(n): return

func rescued() -> bool:
	if Siege.rescued() or Table.rescued() or Settle.rescued(): return true
	if not Rent.open(): return false
	Settle.dismiss()
	Rent.death()
	return true

## Open Account: a tenth of the damage that you deal comes back as candlelight.
static var _foe: Npc
static var _foe_hp := 0
func _account() -> void:
	if not Game.active_prayers.has("open_account"): _foe = null; return
	if not Quest.done("settle"):
		Game.active_prayers.erase("open_account")
		Game.prayers_changed.emit()
		Game.say("There is no account in your name yet. Finish Settling Up first.")
		return
	var n: Npc = Game.player.target as Npc if Game.player.target is Npc else (_foe if is_instance_valid(_foe) else null)
	if n == null: _foe = null; return
	if n == _foe and n.hp < _foe_hp: Game.restore_prayer((_foe_hp - n.hp) * 0.1)
	_foe = n
	_foe_hp = n.hp

# ---------------------------------------------------------------- things to click
func act(o: WorldObject, opt: String) -> bool:
	if o.id.begins_with("bound_"): Folk.stone(int(o.id.get_slice("_", 1)), opt); return true
	match o.id:
		"reeve_door":
			if not Quest.started("demand") and not (Quest.done("straw") and Quest.done("bell") and Quest.done("cake")): return false
			Siege.knock()
		"coach_stop": _coach(o)
		"lot_sign":
			Game.say(Rows.LOTS[o.data.lot], Color("#5a3a1a"))
			Game.note("open", "ticket")
		"lot_lockers": _locker(o)
		"sold_door": Game.say("You knock. Nobody answers. Somebody has bought the echo as well." if not Rent.gone() else "You knock. A long way off, very politely, something knocks back.")
		"fish_carp": Actions.fish(o, opt)
		"black_tree": _apple(o, opt)
		"refuge": Game.say("It is warm. Nothing can touch you while you stand next to it." if Goals.claimed("forfeit", "easy") else "It hums, but not for you. Bettany says that it has to know you first. (Easy area tasks for the Forfeit)")
		"patch":
			var pid: String = o.data.pid
			if pid.begins_with("straw_bed") and not Rent.garden(): Game.say("Somebody has dug a flower bed on the wrong side of the line. It has a ticket on it: PENDING." if not Quest.done("straw") else "It is a good bed, but the line is still too close for anything to dare."); return true
			return false
		"garden_bench", "quill_seat", "your_chair": Folk.sit(o)
		"bench_slice":
			if not Game.can_hold("birthday_slice"): Game.say("You have no room for cake. That is a terrible thing to hear yourself think."); return true
			Game.give("birthday_slice")
			Game.flags["slice_at"] = Game.clock + 3600.0
			Game.world.refresh_conditions()
			Game.say("You take the slice. Somebody will leave another. Somebody always does.")
		"statue_plinth": Folk.plaque()
		"altar_gate": Game.say("It is chained shut. There is a contract on it, face down. Whoever holds the keys is in the office with the lit window.")
		"rune_altar":
			if o.data.rune != "bond": return false
			_sign(o)
		"counting_door": Settle.enter(o)
		"counting_out", "office_out", "table_out": Actions.travel(o, ""); Sfx.play("door")
		"hall_gate_a": Game.say("\"By number only,\" says somebody at the desk. \"Do take a number.\"")
		"hall_gate_b": Game.say("It will not open while anything is owing. The six halves on the table look at you.")
		"office_door": Settle.knock(o)
		"table_door": Table.door(o)
		"number_post": Settle.number()
		"clerk_window": Game.say("NOW SERVING: %s." % ("39" if Quest.stage("settle") < 2 else ("40" if not Quest.done("settle") else "NOBODY. It has been underlined, twice, by somebody in a very good mood")))
		"halves_table": Settle.match_halves()
		"great_grate": Game.say("It is warm, and it does not crackle. It would be rude." if Quest.stage("settle") < 3 else "It has six names in it now, and it burns much better.")
		"page_desk": Settle.audit()
		"tally_desk": Game.say("A pen, some ink, a pair of scales and a list. You are at the bottom of the list." if Quest.stage("settle") < 5 else "A pen, some ink and a pair of scales. The list has been turned over. He is drawing something on the back. It may be a boat.")
		"office_grate": Settle.burn(o)
		"host_bell": Table.ring()
		_: return false
	return true

func npc_act(n: Npc, opt: String) -> bool:
	match n.id:
		"waiting_39": Settle.thirty_nine()
		"tally_paper" when opt == "Dispute": Settle.fight()
		_: return false
	return true

func use_on(e: Entity, item: String, _slot: int) -> bool:
	if e is WorldObject and e.id == "rune_altar" and (e as WorldObject).data.rune == "bond": _sign(e as WorldObject); return true
	if e.id == "quill_bench" and item == "recipe_card" and Quest.at("letter", 1): Talk.start(e as Npc, "Talk-to"); return true
	if e.id == "page_desk" and item == "page_seven": Settle.audit(); return true
	if e.id == "halves_table" and item == "tally_bundle": Settle.match_halves(); return true
	return false

func item_options(item: String) -> Array:
	match item:
		"old_deed", "page_seven", "old_letter", "bond_order", "place_card": return ["Read"]
		"forfeit_crate": return ["Open"]
		"carpet_bag": return ["Look-in"]
	return []

func item_act(item: String, slot: int, opt: String) -> bool:
	match item:
		"old_deed" when opt == "Read": Game.say("Seven stones, from north to south, and how many paces each one stands from the front door: 40, 38, 41, 44, 40, 37 and 42.", Color("#5a3a1a"))
		"page_seven" when opt == "Read": Settle.read_page()
		"old_letter" when opt == "Read": for l: String in Folk.LETTER: Game.say(l, Color("#5a3a1a"))
		"place_card" when opt == "Read": Game.say("\"%s.\" And under it, in smaller writing: \"Please do not get up.\"" % Game.player_name, Color("#5a3a1a"))
		"forfeit_crate" when opt == "Open": Table.open_crate(slot)
		"bond_order" when opt == "Read":
			if not Rent.open(): Game.say("It is addressed to The Occupier. In the Forfeit, you could sign it with somebody else's name, and owe a little less."); return true
			Game.remove_at(slot)
			Game.flags.rent.n = maxf(0.0, Rent.arrears() - 60.0)
			Game.say("You sign it \"Mr. A. Nother\". Your arrears go down by 60.")
			Rent._sharpen()
		"carpet_bag" when opt == "Look-in": Game.say("Room for %d finds. If you fall in the Forfeit, the best %d things that you have picked up stay in here." % [Rent.slots(), Rent.slots()])
		_: return false
	return true

func _coach(o: WorldObject) -> void:
	var here: String = o.data.travel[1]
	if not Quest.done("bell"): Game.say("\"Not yet,\" says the driver. \"I only take people who've been to a drowned abbey and come back.\" (Finish Old Maud first)"); return
	var ids: Array = (["straw"] if here == "tallowgate" else ["tallowgate"]) + (["counting"] if Goals.claimed("forfeit", "elite") else [])
	Game.hud.pick("Where to?", ids.map(func(i: String) -> String: return "%s - 400 coins" % DB.TRAVEL.coach.stops[i].name), func(k: int) -> void: Travel.go("coach", ids[k]))

# ---------------------------------------------------------------- gathering
func _locker(o: WorldObject) -> void:
	if not Actions.need("thieving", 85, "open one of these"): return
	if Game.free_slots() == 0: Game.say("Your satchel is full."); return
	var p: Player = Game.player
	p.face_target = o
	Game.say("You put your ear to the smallest door.")
	p.start("use", 5, func() -> bool:
		if o.depleted: return false
		if randf() < clampf(0.62 + (Game.cur("thieving") - 85) * 0.02, 0.0, 0.92):
			var l: Array = [["coins", 350, 1200], ["coins", 350, 1200], ["uncut_ruby", 1, 2], ["uncut_diamond", 1, 1], ["bond_order", 1, 2], ["death_rune", 8, 24], ["black_cutting", 1, 2], ["cake", 1, 1]].pick_random()
			Game.give(l[0], randi_range(l[1], l[2]))
			Game.add_xp("thieving", 210.0)
			Game.note("steal", "lot_lockers")
			Sfx.play("steal")
			Game.say("It opens. Somebody's %s. You decide that it was going to be thrown away." % DB.item_name(l[0]).to_lower())
			o.deplete(55)
			return false
		if randf() < 0.35:
			Game.say("The locker coughs. It has a very loud cough.")
			o.deplete(25)
			var t := Rent.near(p.tile, 4, 8)
			if t != Vector2i.ZERO and Rent.collectors().size() < 3:
				var n := Game.world._add_npc("c_bailiff", t, 25)
				n.temp = true
				Game.world._wake()
				n.target = p
				n.say("Is that yours?")
			return false
		return true)

func _apple(o: WorldObject, opt: String) -> void:
	var cut := opt == "Take-cutting"
	if not Actions.need("farming", 80 if cut else 75, "take a cutting" if cut else "pick these without being looked at"): return
	var what := "black_cutting" if cut else "black_apple"
	if not Game.can_hold(what): Game.say("Your satchel is full."); return
	Game.player.model.play("use", 0.7)
	Game.player.busy = 2
	Sfx.play("pickup", 0.6)
	Game.give(what)
	Game.add_xp("farming", 40.0 if cut else 62.0)
	Game.note("harvest", what)
	Game.say("You take a cutting. The tree makes a note of it." if cut else "You pick one. The others all turn round to see who did it.")
	o.deplete(420 if cut else 190)

## The bond altar, which asks you to sign.
func _sign(o: WorldObject) -> void:
	if not Actions.need("runecraft", 88, "craft bond motes"): return
	var n := Game.count("rune_essence")
	if n == 0: Game.say("You need raw motestone. It can be mined at the Ironback Mine."); return
	if flag("bond_signed") == 0:
		Game.flags["bond_signed"] = 1
		Game.say("The altar holds out a contract. You read all of it, twice, and cross out the last line. The altar respects that.")
	Game.remove_item("rune_essence", n)
	Game.give("bond_rune", n)
	Game.add_xp("runecraft", n * 18.0)
	Game.player.model.play("pray", 1.0)
	Game.say("%d bond motes settle in your hands. They are a little heavier than they should be." % n)
	Game.event("essence")
	Game.note("rune", "bond_rune", n)
	Sfx.play("magic")
	Game.world.burst(o.center() + Vector3(0, 1.3, 0), Color("#8a7ab0"))

func talk(t: Talk, who: String, _opt: String) -> bool: return await Folk.talk(t, who, _opt)

func shots(t: Node) -> void: await load("res://scripts/content/finale/checks.gd").pictures(self, t)
func test(t: Node) -> void: await load("res://scripts/content/finale/checks.gd").run(self, t)
