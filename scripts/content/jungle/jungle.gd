extends Pack
## The Verge: Nearly There, Mind the Step, The King of Nearly Everything and Water Sparingly.
const Map := preload("map.gd")
const Rows := preload("rows.gd")
const Says := preload("talk.gd")
const Winnie := preload("winifred.gd")
const Board := preload("board.gd")

func _init() -> void: id = "jungle"
func tables() -> Dictionary: return Rows.tables(self)
func build(m: MapData) -> void: Map.build(m)
func build_late(m: MapData) -> void: Map.build_late(m)
static func at(x: int, z: int) -> Vector2i: return Map.AT + Vector2i(x, z)
static func flag(k: String) -> int: return int(Game.flags.get(k, 0))
## A tile in one of the closed places: Upstairs, The Under-temple or The Pot.
static func inside(place: String, x := 0, z := 0) -> Vector2i:
	var q: Array = Game.world.map.plots[place]
	return Vector2i(int(q[0]) + x, int(q[1]) + z)
static func find(id_: String) -> WorldObject:
	for o in Game.world.objects: if o.id == id_: return o
	return null

func arrivals() -> Array[Vector2i]: return [at(6, 80)]

func gifts() -> Array:
	var out: Array = ["canopy_boots", "society_stamp", "society_hat", "society_jacket", "society_shorts", "trowel", "pym_map", "label_rubbing", "watering_can", "four_cups"]
	for q in ["climbing", "felling", "greater_hunting"]: for d in 3: out.append("%s_potion_%d" % [q, d + 1])
	return out

func recipes() -> void:
	DB.recipe("cooking", 64, 176.0, {"raw_whiskerfish": 1}, "whiskerfish", 1, "cook", [], {"ticks": 4, "event": "cook", "verb": "cook", "anim": "use", "sfx": "cook", "burn": 94})
	var mix := {"ticks": 2, "event": "brew", "verb": "mix", "sfx": "drink"}
	DB.recipe("herblore", 57, 1.0, {"moonfern": 1, "vial_water": 1}, "moonfern_unf", 1, "", [], {"ticks": 1, "verb": "mix", "sfx": "drink", "quest": "verge_feet"})
	DB.recipe("herblore", 57, 126.0, {"moonfern_unf": 1, "knucklefruit": 1}, "climbing_potion_3", 1, "", [], mix)
	DB.recipe("herblore", 63, 139.0, {"moonfern_unf": 1, "bark_grub": 1}, "felling_potion_3", 1, "", [], mix)
	DB.recipe("herblore", 67, 148.0, {"hunting_potion_3": 1, "painted_newt": 1, "spore_dust": 1}, "greater_hunting_potion_3", 1, "", [], mix)
	DB.recipe("fletching", 56, 62.0, {"drumwood_logs": 1}, "drumwood_shortbow_u", 1, "", ["knife"], {"verb": "carve", "event": "fletch"})
	DB.recipe("fletching", 56, 62.0, {"drumwood_shortbow_u": 1, "bowstring": 1}, "drumwood_shortbow", 1, "", [], {"ticks": 2, "verb": "string", "event": "fletch"})
	DB.recipe("fletching", 62, 160.0, {"long_thorn": 2, "feather": 20}, "thorn_dart", 20, "", ["knife"], {"verb": "whittle", "event": "fletch", "quest": "verge_king"})
	var sew := {"verb": "sew", "event": "craft"}
	for r: Array in [["vambraces", 64, 1], ["coif", 65, 1], ["chaps", 67, 2], ["body", 69, 3]]: DB.recipe("crafting", r[1], 118.0 * r[2], {"dapple_fur": r[2], "thread": 1}, "dapplehide_" + r[0], 1, "", ["needle"], sew)
	DB.recipe("crafting", 58, 130.0, {"skulker_hide": 2, "thread": 1}, "skulker_boots", 1, "", ["needle"], sew)
	DB.recipe("crafting", 60, 120.0, {"bright_plume": 12, "leather": 1, "thread": 1}, "plume_hat", 1, "", ["needle"], sew)
	DB.recipe("crafting", 66, 210.0, {"heartvine": 3, "long_thorn": 12}, "briar_blade", 1, "", ["knife"], {"verb": "bind", "event": "craft", "quest": "verge_king"})
	DB.recipe("crafting", 70, 260.0, {"barkshell": 4, "heartvine": 2}, "barkshell_shield", 1, "", ["chisel"], {"verb": "bind", "event": "craft", "quest": "verge_king"})
	DB.recipe("crafting", 73, 240.0, {"glider_skin": 3, "thread": 1}, "glider_cape", 1, "", ["needle"], sew)

# ---------------------------------------------------------------- things to click
const SLABS := ["", "A lunchbox. The sandwich has been here for two years, and it is still better than Mrs. Potts's.", "Nothing. A worm looks at you as if you have come in without knocking.", "A second map. It is a map of where the first map is."]
const SIGNS := ["A broom. Everybody who goes in stops under it and brushes the leaves off. Nobody seems to know that they are doing it. Clean?", "A foot, with all its toes. It hangs by the ladder, over a row of muddy sandals. Feet, plainly.", "One roof inside another. A hand holds the door curtain open, and a voice says: \"Don't stand there. Inside.\"", "A drop. There is a barrel of rainwater under it. That one was easy.", "A hand, and a thick line. Lofty says it means \"HOLD ON\", and that people never ask twice."]

func act(o: WorldObject, opt: String) -> bool:
	if o.id.begins_with("verge_sign_"): _sign(int(o.id.right(1))); return true
	if o.id.begins_with("tree_") and o.data.has("step"): _obstacle(o); return true
	match o.id:
		"verge_slab": _dig(o)
		"temple_steps":
			if opt == "Look-at": Game.say("They go up to a door that has never been opened, because it is only carved on. The other door is at the bottom, on the left."); return true
			if Quest.stage("verge_feet") >= 6: Game.say("The door swings in without a sound. Somebody has kept the hinges oiled."); return false
			Game.say("There is a door here, and it is shut. It has the look of a door that is waiting for you to do something.")
		"temple_words": _words()
		"boot_scraper": _scrape(opt)
		"verge_can": Game.say("There is no tea. There is a note that says IOU ONE TEA, signed by everybody in the camp.")
		"verge_sluice": _wheel(opt)
		"plant_label": _label(opt)
		"rain_barrel": _barrel()
		"mural_words": Game.say("Five pictures: a seed, a drop of rain, a root, a leaf and a flower. Then an arrow back to the seed. It is how anything grows.")
		"pot_crack":
			if Quest.stage("verge_winifred") >= 3: return false
			Game.say("The roots are packed tight. When you put your hand on them, they shiver.")
		"pot_tap": Winnie.shut(o)
		"verge_short": _shortcut(o)
		"society_board":
			if opt == "Spend-stamps": Board.shop()
			else: Board.open()
		"winnie_pot": Game.say("She is about as big as a cabbage. She opens her mouth, thinks about it, and eats a fly instead.")
		"knuckle": _pick(o)
		"fish_whisker": Actions.fish(o, opt)
		_: return false
	return true

func use_on(e: Entity, _item: String, _slot: int) -> bool:
	if e is WorldObject and e.id == "knuckle": Game.say("They come off best by hand."); return true
	if e is WorldObject and e.id == "plant_label" and _item in ["watering_can", "four_cups"]: _label("Water"); return true
	if e is WorldObject and e.id == "rain_barrel" and _item == "watering_can": _barrel(); return true
	return false

func _pick(o: WorldObject) -> void:
	if not Game.can_hold("knucklefruit"): Game.say("Your satchel is full."); return
	var n := 2 if Goals.claimed("verge", "easy") and Game.free_slots() > 1 else 1
	Game.player.model.play("bend", 0.6)
	Sfx.play("pickup", 0.6)
	Game.give("knucklefruit", n)
	Game.note("pick", "knucklefruit", n)
	Game.say("You pick a knucklefruit. It lets go one finger at a time." if n == 1 else "You pick two knucklefruit. They were holding hands.")
	o.deplete(50)

func _dig(o: WorldObject) -> void:
	var q := Quest.stage("verge_nearly")
	if q < 2: Game.say("A loose slab. It would come up, if you had a reason."); return
	if q >= 3: Game.say("You have already looked under here." if int(o.data.n) == 0 else SLABS[int(o.data.n)]); return
	if not Game.has("trowel") and not Game.has("spade"): Game.say("You need something to lift it with. Dame Honoria handed out trowels."); return
	Game.player.model.play("bend", 0.9)
	Sfx.play("rake", 0.7)
	Game.note("dig", "verge_slab")
	if int(o.data.n) > 0: Game.say(SLABS[int(o.data.n)]); return
	Quest.to("verge_nearly", 3)
	Game.world.refresh_conditions()
	Sfx.play("bell", 0.6)
	Game.say("Under the slab is a rope with a handle on it. You pull. Far over your head a bell rings, and somebody says: \"Oh, for goodness' sake. Coming.\"", Color("#7f0000"))

# ---------------------------------------------------------------- the words at the temple
const READ := [["The broom is...", ["\"Scourge.\"", "\"Clean.\"", "\"Witch.\"", "\"Bad hair.\""], 1], ["The foot is...", ["\"The trampled.\"", "\"Twelve inches.\"", "\"Feet.\"", "\"Toast.\""], 2], ["The roof in a roof is...", ["\"Inside.\"", "\"Tomb-goer.\"", "\"Two hats.\"", "\"An arrow, for ants.\""], 0]]

func _words() -> void:
	match Quest.stage("verge_feet"):
		1:
			Quest.to("verge_feet", 2)
			Game.say("A broom. A foot. One small roof inside a big one. They are cut a hand deep, by somebody who was tired of saying it.")
		4: _read(0, true)
		5, 6, 100: Game.say("\"Clean feet, inside.\"")
		_: Game.say("A broom. A foot. One small roof inside a big one.")

func _read(i: int, right: bool) -> void:
	if i == READ.size():
		if not right: Game.say("You say it out loud. It would be a strange thing to write by a door. You had better think about what the signs are for Upstairs."); return
		Quest.to("verge_feet", 5)
		Game.say("\"Clean feet, inside.\" You read it again. You look at the stone bar by the door. You look at your boots.", Color("#7f0000"))
		return
	Game.hud.choose(READ[i][0], READ[i][1], func(k: int) -> void: _read(i + 1, right and k == READ[i][2]))

func _sign(n: int) -> void:
	Game.say(SIGNS[n])
	if not Quest.at("verge_feet", 3) or n > 2: return
	Game.flags["verge_signs"] = flag("verge_signs") | (1 << n)
	if flag("verge_signs") == 7: Quest.to("verge_feet", 4)

func _scrape(opt: String) -> void:
	if opt == "Look-at": Game.say("An iron bar between two stones, worn thin in the middle. There are three hundred years of old mud under it."); return
	Game.player.model.play("kick", 0.8)
	Sfx.play("rake", 0.6)
	match Quest.stage("verge_feet"):
		5:
			Quest.to("verge_feet", 6)
			Sfx.play("door")
			Game.say("Left boot. Right boot. Behind you there is a click, and the great door opens, just as wide as one tidy person.", Color("#7f0000"))
		6, 100: Game.say("You clean your boots. It is only polite.")
		_: Game.say("You clean your boots on it. Dr. Orme, if she is watching, has fainted.")

# ---------------------------------------------------------------- the tiled hall, and the long one
const ORDER := "srolf"
static var _step := 0
static var _last := Vector2i.ZERO

## Every stone has to be the next thing that happens to a plant. The stones sleep once somebody has got over them.
func _tiles() -> void:
	var p: Player = Game.player
	var o := inside("The Under-temple", 33, 14)
	var t := p.tile - o
	if t.x < -1 or t.x > 7 or t.y < -2 or t.y > 11 or Quest.stage("verge_king") >= 2: _step = 0; return
	if t.y >= 0: Game.running = false
	if t.y > 6 or p.dying: _step = 0; _last = Vector2i.ZERO; return
	if t.y < 0:
		if _step > 0 and Quest.at("verge_king", 1): Quest.to("verge_king", 2); Game.say("The last stone lets you go. Behind you there is a long sigh, and every tile in the hall goes to sleep.", Color("#7f0000"))
		return
	if p.tile == _last: return
	_last = p.tile
	var why := ""
	if not Quest.started("verge_king"): why = "A dart goes past your ear, and then another. You will want a very good reason to be in here."
	elif Map.PLATES[6 - t.y][t.x] != ORDER[_step % 5]: why = "%s The stone drops an inch, and something in the wall goes \"thup\"." % ("That is not where anything starts." if _step == 0 else "That is not what comes next.")
	if why == "": _step += 1; Sfx.play("craft", 0.5); return
	_step = 0
	_last = Vector2i.ZERO
	p.teleport(o + Vector2i(3, 8))
	p.hurt(mini(randi_range(6, 11), Game.hp - 1))
	Sfx.play("bow", 0.7)
	Game.say(why)

## In the long hall the floor bites in bands, two rows on and two rows off.
func _bands() -> void:
	var p: Player = Game.player
	var o := inside("The Under-temple", 9, 12)
	if not Rect2i(o, Vector2i(4, 16)).has_point(p.tile) or Game.ticks % 5 != 0 or p.dying: return
	var k := (Game.ticks / 5) % 2
	var list: Array = []
	for z in 16: for x in 4: if (z / 2 + k) % 2 == 0 and not Game.world.is_blocked(o + Vector2i(x, z)): list.append(o + Vector2i(x, z))
	Hazard.strike(list, 2, 6, 12, "#d8a040")

# ---------------------------------------------------------------- the dam, the label and the barrel
func _wheel(opt: String) -> void:
	var q := Quest.stage("verge_king")
	if q >= 5: Game.say("Shut. The pipe drips once, to show that it could."); return
	if opt == "Look-at" or q < 4: Game.say("A plate says: SOCIETY FOR GOING AND LOOKING. TEMPLE DUST SUPPRESSION. DO NOT TURN OFF. It has been running for four years."); return
	if not Game.has("drumwood_logs", 3): Game.say("The wheel is stuck fast. Three drumwood logs would make a good long lever."); return
	Game.remove_item("drumwood_logs", 3)
	Game.player.model.play("chop", 1.2)
	Sfx.play("saw", 0.8)
	Quest.to("verge_king", 5)
	Game.say("You lean on the logs. The wheel shrieks, turns and shuts. The water stops. A long way off, under the temple, something stops too, and listens.", Color("#7f0000"))

func _label(opt: String) -> void:
	var k := Quest.stage("verge_king")
	var w := Quest.stage("verge_winifred")
	if k < 2: Game.say("You cannot make it out from here."); return
	if opt == "Water": Winnie.water(); return
	if k == 2 or (k == 3 and not Game.owns("label_rubbing")):
		if not Game.owns("label_rubbing"): Game.give("label_rubbing")
		Quest.to("verge_king", 3)
		Game.say("It is wood, painted white, and it comes to a point. It says: \"WINIFRED. WATER SPARINGLY.\" You take a rubbing. You sit down for a moment.", Color("#7f0000"))
		return
	if w == 1:
		if Game.best_tool("axe", "woodcutting") < 0: Game.say("There is more on the back, under a heartvine as thick as your leg. You need an axe."); return
		Game.player.model.play("chop", 1.0)
		Sfx.play("chop")
		if Game.can_hold("heartvine"): Game.give("heartvine")
		Quest.to("verge_winifred", 2)
		Game.say("You cut the vine away. On the back it says: \"Four cups. Not three. Not five. And bones, if you have any. Say good morning.\"", Color("#7f0000"))
		return
	Game.say("\"WINIFRED. WATER SPARINGLY.\"%s" % (" And on the back: \"Four cups. Not three. Not five. And bones, if you have any. Say good morning.\"" if w >= 2 else ""))

## Two stone cups and a barrel: three and five have to make four. Each cup is filled if it is not full, and emptied if it is.
func _barrel() -> void:
	if Quest.stage("verge_winifred") < 2: Game.say("You see your own face in it, and behind that, something green that is not a reflection."); return
	if Game.has("four_cups"): Game.say("You already have four cups. Do not fiddle with it."); return
	if not Game.has("watering_can"): Game.say("You need something to carry it in. Auntie Perch has a can." if not Quest.done("verge_winifred") else "You need the watering can. Auntie Perch keeps the spare."); return
	if Quest.done("verge_winifred"): _fill(); return
	_pour(0, 0)

func _fill() -> void:
	Game.remove_item("watering_can")
	Game.give("four_cups")
	Sfx.play("splash", 0.6)
	Game.say("Four cups, exactly. You could do it in your sleep. You have.")

func _pour(three: int, five: int) -> void:
	var all := three + five
	Game.hud.choose("Three-cup: %d.  Five-cup: %d.  The label says four." % [three, five], ["Empty the three-cup." if three == 3 else "Fill the three-cup.", "Empty the five-cup." if five == 5 else "Fill the five-cup.", "Pour the three into the five.", "Pour the five into the three.", "Put it all in the can." if all > 0 else "Leave it."], func(i: int) -> void: _poured(i, three, five))

func _poured(i: int, three: int, five: int) -> void:
	var all := three + five
	if i == 4 and all == 0: return
	Sfx.play("splash", 0.4)
	match i:
		0: _pour(0 if three == 3 else 3, five)
		1: _pour(three, 0 if five == 5 else 5)
		2: _pour(maxi(0, all - 5), mini(5, all))
		3: _pour(mini(3, all), maxi(0, all - 3))
		_:
			if all != 4: Game.say("That is %d. The label was quite clear. You pour it back and start again." % all); return
			_fill()
			Quest.to("verge_winifred", 3)

# ---------------------------------------------------------------- up in the trees
## Level 52. Six ways to be over nothing, then a bonus for all six in order.
func _obstacle(o: WorldObject) -> void:
	if not Actions.need("agility", 52, "run the Long Way Round"): return
	var p: Player = Game.player
	var to := Vector2i(int(o.data.to[0]), int(o.data.to[1]))
	var s: int = o.data.step
	var secs := maxi(2, int(ceilf(Vector2(to - p.tile).length() / 2.0)))
	p.busy = secs
	p.model.loop_anim = ""
	var anim: String = ["balance", "jump", "balance", "climb", "jump", "jump"][s]
	p.model.play(anim, secs * DB.TICK)
	Sfx.play("jump", 0.6)
	Game.world.glide(p, to, secs, anim)
	var slip := randf() < clampf((70 - Game.cur("agility")) * 0.009, 0.0, 0.16)
	Game.world.later(secs, func() -> void:
		if slip:
			p.hurt(mini(randi_range(3, 6), Game.hp - 1))
			Game.say(["The rope goes left. You go right. Somebody hauls you up by the belt.", "Your foot finds nothing, and then finds it again.", "You land on your dignity."].pick_random())
		Game.add_xp("agility", 20.0 if not slip else 8.0)
		if s == 0: Game.flags["verge_step"] = 1
		elif flag("verge_step") == s: Game.flags["verge_step"] = s + 1
		if s != 5 or flag("verge_step") != 6: return
		Game.flags["verge_step"] = 0
		Game.flags["verge_laps"] = flag("verge_laps") + 1
		Game.add_xp("agility", 130.0 * (1.25 if Goals.claimed("verge", "medium") else 1.0))
		Game.say("Once round the Long Way Round. Laps so far: %d." % flag("verge_laps"), Color("#7f0000"))
		Game.event("lap")
		Game.note("lap", "verge")
		if flag("verge_laps") == 40: Game.say("Lofty has been counting. He has something for you.", Color("#7f0000")))

func _shortcut(o: WorldObject) -> void:
	if not Actions.need("agility", int(o.data.level), "swing on this"): return
	var p: Player = Game.player
	p.busy = 3
	p.model.play("jump", 3 * DB.TICK)
	Sfx.play("jump", 0.6)
	Game.world.glide(p, Vector2i(int(o.data.to[0]), int(o.data.to[1])), 3, "jump")
	Game.world.later(3, func() -> void: Game.add_xp("agility", 9.0))

# ---------------------------------------------------------------- items
func item_options(item: String) -> Array: return ["Read"] if item in ["pym_map", "label_rubbing"] else []

func item_act(item: String, slot: int, opt: String) -> bool:
	if item == "pym_map" and opt == "Read": Game.say("\"From the stone face: 14 paces NORTH, 9 paces WEST.\" It is very neat. Along the top edge, very small, somebody has written \"bottom\"."); return true
	if item == "label_rubbing" and opt == "Read": Game.say("\"WINIFRED. WATER SPARINGLY.\" Down the side, in pencil, you have written \"oh no\"."); return true
	if item == "lantern_wing" and opt == "Release":
		if Game.player.eat_cd > 0: return true
		Game.player.eat_cd = 3
		Game.inv[slot] = null
		Game.inv_changed.emit()
		Game.give("butterfly_jar")
		Game.energy = minf(100.0, Game.energy + 40.0)
		Game.boost("agility", 3 + Game.lvl("agility") / 12)
		Game.world.burst(Game.player.position + Vector3(0, 1.5, 0), Color("#f0d040"))
		Game.stats_changed.emit()
		Game.say("It lights up the inside of your head for a moment, and you feel as if you could run up a wall.")
		return true
	return false

# ---------------------------------------------------------------- every tick
func started() -> void:
	Winnie.clear()
	_place = ""
	_step = 0
	_last = Vector2i.ZERO
	_cut.clear()
	_tall.clear()
	if Game.world: for o in Game.world.objects: if CUT.has(o.id): _tall.append(o)

## The village and the ground under it share their place on the map, so the name of the place follows the player up and down.
static var _place := ""
func _name_place() -> void:
	var now := "Upstairs" if Game.player.tile.y >= MapData.SURFACE_H and not Game.world.in_depths else "Under the Village"
	if now == _place: return
	_place = now
	var areas: Array = Game.world.map.areas
	for i in areas.size():
		if areas[i].name in ["Upstairs", "Under the Village"] and areas[i].rect.position == Map.AT + Map.TOP.position:
			var d: Dictionary = areas[i].duplicate()
			d.name = now
			areas[i] = d

func tick() -> void:
	_name_place()
	Winnie.tick()
	if Game.player.tile.y >= MapData.SURFACE_H and Game.world.in_depths: _tiles(); _bands()
	if Game.equip.has("cape") and Game.equip.cape.id == "glider_cape" and not Game.player._ran: Game.energy = minf(100.0, Game.energy + 0.2)
	_clear_view()

func noted(kind: String, what: String, n: int) -> void: Board.noted(kind, what, n)
func killed(n: Npc) -> void: Winnie.killed(n)
func winifred_brain(n: Npc) -> bool: return Winnie.brain(n)
func talk(t: Talk, who: String, opt: String) -> bool: return await Says.run(self, t, who, opt)

## Tall things that would hide the player are drawn cut off, for as long as they are in the way: [cut model, reach across, height].
const CUT := {"tall_tree": ["j_tall_cut", 2.9, 8.6], "lean_tree": ["j_tall2_cut", 2.5, 7.4], "verge_temple": ["j_temple_cut", 9.6, 19.0]}
static var _tall: Array[WorldObject] = []
static var _cut: Dictionary = {}

func _clear_view() -> void:
	if DisplayServer.get_name() == "headless" or _tall.is_empty(): return
	var here := Game.world.map.below(Game.player.tile)
	if not Rect2i(Map.AT, Vector2i(128, 128)).grow(20).has_point(here) or Game.world.in_depths: return
	var cam := Game.world.get_viewport().get_camera_3d()
	if cam == null: return
	var eye := cam.global_position
	var me := Game.player.position + Vector3(0, 1.2, 0)
	for o in _tall:
		var far: float = CUT[o.id][1]
		var hide := o.position.distance_squared_to(me) < 1400.0 and AABB(o.position - Vector3(far, -1.5 if o.id == "verge_temple" else -2.2, far), Vector3(far * 2.0, CUT[o.id][2] - 2.0, far * 2.0)).intersects_segment(eye, me) != null
		if hide != _cut.has(o):
			if hide: _cut[o] = true
			else: _cut.erase(o)
			o.set_model(CUT[o.id][0] if hide else String(WorldObject.row(o.id).model))

func gaffer() -> Array: return [["verge_nearly", "Four years they were looking for them people. And they was upstairs! I lose my glasses the same way. They're upstairs too."], ["verge_feet", "Wipe your feet, it said. I been telling folk that for sixty year, and nobody ever built me a temple."], ["verge_king", "A flowerpot, that big! I had a marrow got out of hand once. I know how they feel."], ["verge_winifred", "Four cups, I heard. I do mine a drop on Sundays. It's never once ate a chair, so I must be doing it right."]]

func shots(t: Node) -> void: await load("res://scripts/content/jungle/shots.gd").run(self, t)
func test(t: Node) -> void: await load("res://scripts/content/jungle/checks.gd").run(self, t)
