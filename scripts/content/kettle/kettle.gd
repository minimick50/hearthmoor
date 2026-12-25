extends Pack
## The Kettle Hills: Under Pressure, The Clockwork Suitor and A Watched Kettle. The rest is in the other files here:
## map, rows, folk (conversations), clinker (the fight), steam, and three panels (pour, cards, pipes).
const Map := preload("map.gd")
const Rows := preload("rows.gd")
const Folk := preload("folk.gd")
const Clinker := preload("clinker.gd")
const Steam := preload("steam.gd")

func _init() -> void: id = "kettle"
func tables() -> Dictionary: return Rows.tables(self)
func build(m: MapData) -> void: Map.build(m)
func build_late(m: MapData) -> void: Map.build_late(m)
static func at(x: int, z: int) -> Vector2i: return Map.AT + Vector2i(x, z)
static func flag(k: String) -> int: return int(Game.flags.get(k, 0))
## Inside the east gate of Tallowgate, for the checks.
static func city_gate() -> Vector2i: return Vector2i(120, 202)
static func object(id_: String) -> WorldObject:
	for o in Game.world.objects: if o.id == id_: return o
	return null

func arrivals() -> Array[Vector2i]: return [at(49, 45)]
func gifts() -> Array: return ["love_letters"]
func clinker_brain(n: Npc) -> bool: return Clinker.brain(n)

func recipes() -> void:
	var forge := {"ticks": 5, "event": "smith", "verb": "smith", "anim": "smith", "sfx": "smith"}
	DB.recipe("smithing", 40, 37.5, {"steel_bar": 1}, "boiler_plate", 1, "anvil", ["hammer"], forge)
	for b: Array in [["steel", 38, 75.0], ["cobalt", 58, 100.0], ["verdite", 78, 125.0], ["sunsteel", 93, 150.0]]: DB.recipe("smithing", b[1], b[2], {b[0] + "_bar": 2}, b[0] + "_boots", 1, "anvil", ["hammer"], forge.merged({"quest": "pressure"}))
	for b: Array in [["helm", 90, 2], ["shield", 91, 3], ["platelegs", 92, 3], ["platebody", 94, 5]]: DB.recipe("smithing", b[1], 110.0 * b[2], {"sunsteel_bar": b[2], "clinker_core": 1}, "clinker_" + b[0], 1, "anvil", ["hammer"], forge.merged({"quest": "kettle"}))
	DB.recipe("crafting", 12, 9.0, {"limestone": 1}, "stone_brick", 1, "", ["chisel"], {"verb": "cut", "event": "craft"})
	DB.recipe("crafting", 60, 210.0, {"sprocket": 8, "cobalt_bar": 2, "wolfhide": 1}, "spring_gloves", 1, "", ["hammer", "needle"], {"verb": "build", "event": "craft", "quest": "suitor"})
	DB.recipe("herblore", 48, 92.0, {"slag_salt": 1, "silverthyme": 1}, "bath_salts", 1, "", [], {"ticks": 2, "event": "brew", "verb": "mix", "sfx": "craft"})
	DB.recipe("cooking", 34, 88.0, {"hops": 2, "wheat": 1, "bucket_water": 1}, "stout", 2, "range", [], {"ticks": 4, "event": "cook", "verb": "brew", "anim": "use", "sfx": "cook", "returns": ["bucket"]})

func gaffer() -> Array: return [
	["pressure", "Heard you turned five taps and flooded a road with nothing at all. My wife's cousin had a bath there once. Still talks about it."],
	["suitor", "Four hundred letters! I wrote my wife one. She corrected it. Forty years, we've been."],
	["kettle", "They say the big fire's gone small, and it says please. I've met people who never managed that."]]

# ---------------------------------------------------------------- things to click
func act(o: WorldObject, opt: String) -> bool:
	match o.id:
		"valve_red", "valve_green", "valve_brass", "valve_black", "valve_blue": _valve(o.id.substr(6))
		"gauge_post": Game.say(_gauge())
		"split_pipe":
			if Quest.at("pressure", 1) and Game.has("boiler_plate", 2): _mend()
			elif Quest.at("pressure", 1): Game.say("Two boiler plates would hold it. Any anvil will do: one steel bar makes one plate.")
			else: Game.say("It's split from end to end, and it's shouting." if Quest.stage("pressure") < 2 else "Your plates are holding. You feel quite proud of them.")
		"steam_gate": Game.say("You put one hand in, and take it out again quickly. Rafe Carraway, by the road, has been here longer than you.")
		"bath_pool", "hot_spring": bathe(o)
		"casting": pour()
		"kettle_door": Game.say("LIT BY B. CLINKER, IN THE YEAR 1. PLEASE DO NOT LEAN." if not Quest.done("kettle") else "LIT BY B. CLINKER, IN THE YEAR 1. Under it, newer: LIT AGAIN BY STIG, WITH COAL. PLEASE DO NOT LEAN.")
		"steam_clock":
			Sfx.play("wind", 0.6)
			Game.say("It whistles. Everybody in the square stops, checks something, and starts again.")
		"archive_shelf": _archive(o.data.book)
		"letter_boiler": _letters()
		"boiler_door": Game.say(["You listen. Somebody inside is humming. They stop when you do.", "It's a door in a boiler. There's no way in from the boiler, either.", "A voice says, very quietly, \"Nobody in here but us boilers.\""][randi() % 3])
		"tor_lift": _lift(o)
		"town_sign": Game.say("KETTLEBECK. BATHS. Somebody has added: ASK FIRST.")
		"south_sign": Game.say("THE GLASSMOOR, SOUTH. BRING WATER. THE FORFEIT, SOUTH-EAST. BRING NOTHING THAT YOU WOULD MISS." if o.tile.x < at(80, 0).x else "THE FORFEIT. NO REFUNDS.")
		"cold_spring": _spring()
		"founder_stone": Game.say("...CAPPED IN THE YEAR 9, BY ORDER, AS IT KEPT PUTTING PEOPLE OFF. The rest is moss.")
		"tor_view": Game.say("You can see the whole town steaming, the sea on two sides, and Tallowgate's candle a long way off. It looks like a match.")
		"geyser_step": _hop(o)
		"geyser_board": Game.say("THE GEYSER STEPS. Eight jumps, level 52 Footwork. Go when it is quiet. Laps done: %d." % int(Game.record.get("lap", {}).get("geyser", 0)))
		"fish_poach": Actions.fish(o, opt)
		"pipe_board": _pipes()
		"coffee": _coffee()
		"shift_board": Game.say("NIGHT SHIFT: Alder, Tib, Big Tib, Marrow, Joss. DAY SHIFT: and then nothing. Nobody was ever told to stop.")
		"fire_door":
			if Quest.stage("kettle") < 4: Game.say("The wheel is too hot to touch. Something on the other side turns over in its sleep.")
			else: Actions.travel(o, opt)
		"coal_hopper": _stoke()
		"cold_tap":
			if Game.has("bucket") or Game.has("vial"): Actions.fill_all()
			elif Game.can_hold("bucket_water"): Game.give("bucket_water"); Sfx.play("splash"); Game.say("There's a bucket under the tap. You take it, full.")
			else: Game.no_room()
		"ember_bath", "ember_hearth":
			if opt == "Cook": _cook(o)
			else: Folk.brenna(o.id == "ember_bath")
		_: return false
	return true

func npc_act(n: Npc, opt: String) -> bool:
	if opt != "Hire": return false
	hire()
	return true

func use_on(e: Entity, item: String, _slot: int) -> bool:
	if e is Npc: return item == "bucket_water" and Clinker.douse(e)
	match e.id:
		"split_pipe":
			if item != "boiler_plate": return false
			if Quest.at("pressure", 1): _mend()
			else: Game.say("It has all the plates it needs." if Quest.stage("pressure") > 1 else "Rafe ought to know what you are doing to his pipe first.")
		"bath_pool", "hot_spring":
			if item == "bath_salts": _salts(e)
			elif item in ["bucket", "vial"]: Game.say("People have been in that.")
			else: return false
		"casting":
			if not item.ends_with("_bar"): return false
			pour()
		"cold_tap":
			if not item in ["bucket", "vial"]: return false
			Actions.fill_all()
		"coal_hopper":
			if item != "coal": return false
			_stoke()
		"ember_bath", "ember_hearth":
			if not item.begins_with("raw_") and not item in ["potato", "fat"]: return false
			_cook(e)
		_: return false
	return true

func item_options(item: String) -> Array:
	match item:
		"love_letters": return ["Read"]
		"stout": return ["Sup"]
	return []

func item_act(item: String, slot: int, opt: String) -> bool:
	if item == "love_letters" and opt == "Read":
		Game.say(["DEAR GERDA. YOUR ELBOWS ARE LOAD-BEARING.", "DEAR GERDA. I HAVE THOUGHT ABOUT YOU ELEVEN TIMES. THAT IS THE MOST I GO UP TO.", "DEAR GERDA. IF YOU WERE A BOILER I WOULD NOT INSPECT YOU WITHOUT ASKING.", "DEAR GERDA. YOU ARE A GOOD TEMPERATURE."][randi() % 4], Color("#5a3a1a"))
		return true
	if item == "stout" and opt == "Sup":
		if Game.player.eat_cd > 0 or Game.player.stunned > 0: return true
		Game.player.eat_cd = 3
		Game.remove_at(slot)
		Game.heal(4)
		Game.boost("strength", 3 + Game.lvl("strength") / 12)
		Game.boost("smithing", 4)
		Game.boost("attack", -2)
		Game.player.model.play("eat", 0.6)
		Sfx.play("drink")
		Game.note("drink", "stout")
		Game.say("You sup the stout. You feel stronger, handier, and slightly less sure where things are.")
		return true
	return false

func talk(t: Talk, who: String, _opt: String) -> bool: return await Folk.talk(t, who)

# ---------------------------------------------------------------- the old main
const VALVES := {"red": 15, "green": -10, "brass": 0, "black": 25, "blue": -35}
static var _turned: Array = []

static func pressure(order: Array) -> int:
	var g := 20
	for v: String in order:
		g = g * 2 if v == "brass" else g + int(VALVES[v])
		if g > 90 or g < 0: return -1
	return g

func _gauge() -> String:
	if Quest.stage("pressure") >= 3: return "It says 60. Then it says 61. You didn't touch anything."
	if Quest.stage("pressure") < 2: return "The needle is lying at the bottom, as if it had fainted."
	return "The gauge says %d. The mark is at 60. Turned so far: %s." % [pressure(_turned), ", ".join(_turned) if not _turned.is_empty() else "none"]

func _mend() -> void:
	if not Game.has("hammer"): Game.say("You need a hammer to rivet them on."); return
	if not Game.remove_item("boiler_plate", 2): Game.say("It'll take two boiler plates."); return
	Game.player.model.hold("hammer", "")
	Game.player.model.play("smash", 0.8)
	Game.world.later(3, func() -> void: Game.player.refresh_gear())
	Sfx.play("smith")
	Quest.to("pressure", 2)
	_dress()
	Game.say("Two plates, sixteen rivets and some language. The pipe is one pipe again. Now for the pressure.", Color("#7f0000"))

func _valve(v: String) -> void:
	if Quest.stage("pressure") >= 3: Game.say("It's exactly where it should be. Leave it."); return
	if Quest.stage("pressure") < 2: Game.say("It spins freely. There's nothing in the main to turn on or off until the split is mended."); return
	if v in _turned: Game.say("That one is already open. They only turn once."); return
	Sfx.play("trap")
	Game.player.model.play("use", 0.6)
	_turned.append(v)
	var g := pressure(_turned)
	if g < 0:
		Game.player.hurt(mini(3, Game.hp - 1))
		Sfx.play("wind")
		Game.world.burst(Game.player.position + Vector3(0, 1.0, 0), Color("#f0f8f8"), 24)
		_turned.clear()
		Game.say("The gauge goes past the end and comes off its pin. Everything lets go at once. All five valves drop shut, and the gauge says 20 again.")
		return
	if _turned.size() < 5: Game.say("The %s valve groans. The gauge says %d." % [v, g]); return
	if g != 60:
		_turned.clear()
		Game.say("All five are open, and the gauge says %d. The mark is at 60. They all drop shut again. It says 20." % g)
		return
	_turned.clear()
	Quest.to("pressure", 3)
	Game.world.refresh_conditions()
	Sfx.jingle("treasure")
	Game.note("open", "kettle_road")
	Game.say("Sixty, exactly. The steam across the road thins, coughs, and stops. You can see hills. The road to Kettlebeck is open.", Color("#7f0000"))

# ---------------------------------------------------------------- baths
func bathe(o: WorldObject) -> void:
	if not Quest.done("pressure"):
		Game.say("You put a toe in. It's stone cold. Somebody behind you says, \"Yes. ISN'T it.\"" if o.id == "bath_pool" else "It's lukewarm, and it looks embarrassed. Basil at the bath-house might know why.")
		return
	if Game.player.under_attack_by != null: Game.say("Not while something is trying to join you."); return
	Game.hud.fade()
	var extra := 10 if Goals.claimed("kettle", "easy") else 0
	Game.hp = maxi(Game.hp, Game.max_hp() + extra)
	Game.energy = 100.0
	var words := "You get in. You get out. In between, everything stopped hurting."
	if flag("brenna") == 1:
		Game.prayer_points = maxf(Game.prayer_points, Game.lvl("prayer"))
		words = "You get in. The water says good morning. You come out mended, rested, and strangely at peace."
	Game.stats_changed.emit()
	Sfx.play("splash")
	Game.note("open", "hot_spring")
	Game.say(words)

func _salts(o: WorldObject) -> void:
	if not Quest.done("pressure"): bathe(o); return
	if Game.player.under_attack_by != null: Game.say("Not while something is trying to join you."); return
	Game.remove_item("bath_salts")
	bathe(o)
	for s: String in ["attack", "strength", "defence"]: Game.boost(s, 4 + int(Game.lvl(s) * 0.12))
	Game.say("The water goes green and fizzes. So do you. Swordplay, Brawn and Guard are all well up.")

# ---------------------------------------------------------------- the pouring floor
## metal, level, whether it needs the fire to have been dealt with
const METALS := [["steel", 40, false], ["cobalt", 55, false], ["verdite", 75, true], ["sunsteel", 90, true]]
const BARS := 10
const COAL := 5
static var panel: Panel
static var _stood := Vector2i.ZERO

static func shut_panel() -> void:
	if is_instance_valid(panel): panel.set("done", Callable()); panel.queue_free()
	panel = null

func _open_panel(p: Panel, w: float) -> void:
	shut_panel()
	panel = p
	Game.hud.root.add_child(p)
	p.position = Vector2(maxf(8.0, (Game.hud.root.size.x - w) / 2.0), 56)
	_stood = Game.player.tile

func pour() -> void:
	if not Quest.done("pressure"): Game.say("\"Baths first,\" says somebody. \"Basil's not speaking to any of us.\""); return
	if is_instance_valid(panel): return
	var names: Array = METALS.map(func(m: Array) -> String: return "%s: %d bars and %d coal (level %d%s)" % [DB.metal(m[0]), BARS, COAL, m[1], ", after A Watched Kettle" if m[2] and not Quest.done("kettle") else ""])
	Game.hud.choose("Two hearthplates to a casting. What will you pour?", names + ["Nothing."], func(i: int) -> void:
		if i >= METALS.size(): return
		pour_metal(METALS[i][0]))

func pour_metal(metal: String) -> void:
	var m: Array = METALS.filter(func(q: Array) -> bool: return q[0] == metal)[0]
	if m[2] and not Quest.done("kettle"): Game.say("Gerda shakes her head. The fire does as it likes with anything hotter than dusksteel. Somebody would have to have a word with it."); return
	if not Actions.need("smithing", m[1], "pour %s" % metal): return
	if not Game.has(metal + "_bar", BARS) or not Game.has("coal", COAL): Game.say("You need %d %s bars and %d coal." % [BARS, metal, COAL]); return
	var q := PourPanel.new()
	_open_panel(q, 400)
	Game.player.face_target = object("casting")
	q.start(metal, func(how: String) -> void: poured(metal, how))

func poured(metal: String, how: String) -> void:
	panel = null
	Game.player.face_target = null
	if not Game.has(metal + "_bar", BARS) or not Game.has("coal", COAL): Game.say("The bars have gone somewhere else. So has the moment."); return
	var tier := DB.TIERS.find(metal)
	var xp := 12.5 * (tier + 1) * BARS * 1.25
	Game.remove_item("coal", COAL)
	if how == "crack":
		Game.remove_item(metal + "_bar", BARS / 2)
		Game.add_xp("smithing", xp * 0.2)
		Sfx.play("block")
		Game.say("There's a sound like a plate being dropped in church. The casting has cracked. You save half the metal.")
		return
	Game.remove_item(metal + "_bar", BARS)
	Game.give(metal + "_platebody", 2)
	var back := (1 if how == "perfect" else 0) + (1 if Goals.claimed("kettle", "medium") else 0)
	if back > 0: Game.give(metal + "_bar", back)
	Game.add_xp("smithing", xp)
	Game.event("smith")
	Game.note("smith", "casting")
	if how == "perfect": Game.note("smith", "casting_perfect"); Game.note("smith", "casting_perfect_" + metal)
	Sfx.play("smith")
	Game.say("Two %s hearthplates, with no waste at all. Gerda nods. It's a small nod, and it's yours." % metal if how == "perfect" else "Two %s hearthplates come out of the mould, only slightly lumpy." % metal)
	if back > 0: Game.say("%s left over." % ("One bar is" if back == 1 else "Two bars are"))

# ---------------------------------------------------------------- the geyser steps
const PERIOD := 9
const BLOWS := 3
static var _lap := 0
static func erupting(i: int) -> bool: return (Game.ticks + i * 4) % PERIOD < BLOWS

func _hop(o: WorldObject) -> void:
	var i := int(o.data.step)
	var from := Vector2i(o.data.from[0], o.data.from[1])
	var p: Player = Game.player
	if maxi(absi(p.tile.x - from.x), absi(p.tile.y - from.y)) > 2: Game.say("Not from here. The first jump is on the west shore, and they go round with the clock."); return
	if not Actions.need("agility", 52, "hop over the geysers"): return
	if erupting(i):
		p.hurt(mini(randi_range(3, 6), Game.hp - 1))
		p.stunned = 3
		Sfx.play("splashspell")
		Game.say("It goes off just as you go over. You come down where you started, but cleaner.")
		return
	var to := Vector2i(o.data.to[0], o.data.to[1])
	var secs := 3
	p.busy = secs
	p.model.loop_anim = ""
	p.model.play("jump", secs * DB.TICK)
	Sfx.play("jump", 0.6)
	Game.world.glide(p, to, secs, "jump")
	if i == 0: Rounds.reset()
	Rounds.over("geyser", "The geyser steps", i, Map.STEPS.size() - 1, "jump")
	Game.world.later(secs, func() -> void:
		Game.add_xp("agility", 24.0)
		var worth := Rounds.done(i)
		if i == 0: _lap = 1
		elif _lap == i: _lap = i + 1
		if i < Map.STEPS.size() - 2 or _lap != Map.STEPS.size() - 1: return
		_lap = 0
		Game.add_xp("agility", (242.0 if Goals.claimed("kettle", "hard") else 220.0) * maxf(1.0, worth))
		Game.event("lap")
		Game.note("lap", "geyser")
		Game.say("A whole lap, and still dry on the inside. Laps of the geyser steps: %d." % int(Game.record.get("lap", {}).get("geyser", 0)), Color("#7f0000")))

# ---------------------------------------------------------------- the Tor lift
const LIFT := [["boiler_plate", 6], ["sprocket", 4], ["rope", 2]]

func _lift(o: WorldObject) -> void:
	if flag("tor_lift") == 1:
		Sfx.play("trap")
		Actions.travel_fade(Vector2i(o.data.to[0], o.data.to[1]), "The wheel turns, the platform thinks about it, and up you go." if o.data.end == "low" else "Down is faster. Down has always been faster.")
		Game.note("travel", "tor_lift")
		return
	Game.hud.choose("The lift has been broken since spring. It wants 6 boiler plates, 4 sprockets and 2 ropes.", ["Mend it. (Level 50 Building)", "Leave it."], func(i: int) -> void: if i == 0: mend_lift())

func mend_lift() -> void:
	if not Actions.need("construction", 50, "mend the lift"): return
	if not Game.has("hammer"): Game.say("You need a hammer."); return
	for i: Array in LIFT: if not Game.has(i[0], i[1]): Game.say("You still need %s." % Count.items(i[0], int(i[1]) - Game.count(i[0]))); return
	for i: Array in LIFT: Game.remove_item(i[0], i[1])
	Game.flags["tor_lift"] = 1
	_dress()
	Sfx.play("smith")
	Game.add_xp("construction", 2500.0)
	Game.note("build", "tor_lift")
	Game.say("The wheel turns. Something at the top of the Tor squeaks in answer. The lift works, both ways, for nothing.", Color("#7f0000"))

## Things that look different once they have been mended.
func _dress() -> void:
	for o in Game.world.objects:
		if o.id == "tor_lift": o.set_model("lift" if flag("tor_lift") == 1 else "lift_broken")
		elif o.id == "split_pipe": o.set_model("mended_pipe" if Quest.stage("pressure") >= 2 else "split_pipe")

# ---------------------------------------------------------------- Model Nine
func _letters() -> void:
	if Quest.at("suitor", 1):
		if not Game.can_hold("love_letters"): Game.say("There's a great deal of paper in here. You'll need a space in your satchel."); return
		Game.give("love_letters")
		Quest.to("suitor", 2)
		Game.say("You open the hatch and are hit by four hundred letters. They all begin DEAR GERDA. None of them says who from.", Color("#7f0000"))
	elif Quest.at("suitor", 2) and not Game.has("love_letters"): Game.give("love_letters"); Game.say("There are more of them. You take those, too.")
	elif Quest.stage("suitor") == 0: Game.say("It's full of paper. A boiler shouldn't rustle.")
	else: Game.say("Empty, and a little sad about it.")

func open_hatch() -> void:
	var c := CardsPanel.new()
	_open_panel(c, 560)
	c.start(func(won: bool) -> void:
		panel = null
		if not won: Game.say("You shut the hatch and leave the cards as they are. It clicks at you."); return
		Quest.to("suitor", 3)
		Sfx.jingle("new_tune")
		Folk.wakes())

const MILL := [6, 15, 30, 60, 140, 300]
const WAGE_SAW := 10
const WAGE_COOK := 20
const WAGE_BANK := 100

func hire() -> void:
	if not Quest.done("suitor"): return
	Game.hud.choose("\"I AM READY TO BE USEFUL. PLEASE CHOOSE A USE.\"", ["Fetch my things from Left Luggage. (%d coins)" % WAGE_BANK, "Saw my logs. (mill price, and %d each)" % WAGE_SAW, "Cook my food. (%d each, never burnt, no XP)" % WAGE_COOK, "Nothing today."], func(i: int) -> void:
		if i == 0: nine_bank()
		elif i == 1: nine_saw()
		elif i == 2: nine_cook())

func _paid() -> void:
	Sfx.play("coins")
	Game.note("talk", "nine_hired")

func nine_bank() -> void:
	if not Game.remove_item("coins", WAGE_BANK): Game.say("\"MY WAGE IS ONE HUNDRED COINS. I AM SAVING FOR A HAT WITH A SMALLER HAT ON IT.\""); return
	_paid()
	Game.hud.open_bank()

func nine_saw() -> void:
	var made := 0
	var short := false
	for i in DB.WOODS.size():
		var log_: String = DB.WOODS[i] + "_logs"
		while Game.has(log_):
			if not Game.has("coins", MILL[i] + WAGE_SAW): short = true; break
			Game.remove_item("coins", MILL[i] + WAGE_SAW)
			Game.remove_item(log_)
			Game.give(DB.WOODS[i] + "_plank")
			made += 1
	if made == 0: Game.say("\"YOU HAVE NO COINS FOR THE MILL. I CANNOT SAW ON CREDIT. I TRIED IT ONCE.\"" if short else "\"THERE ARE NO LOGS IN YOUR BAG. I LOOKED TWICE. IT WAS NICE IN THERE.\""); return
	_paid()
	Sfx.play("saw")
	Game.note("saw", "plank", made)
	Game.say("There's a short, loud noise. %d plank%s. \"I HAVE COUNTED MY FINGERS. GOOD NEWS.\"" % [made, "" if made == 1 else "s"])

func nine_cook() -> void:
	var made := 0
	var short := false
	var hard := false
	for r in DB.recipes:
		if r.skill != "cooking" or r.station != "cook" or r["in"].size() != 1 or not r.has("burn"): continue
		var raw: String = r["in"].keys()[0]
		if not Game.has(raw): continue
		if Game.lvl("cooking") < int(r.level): hard = true; continue
		while Game.has(raw):
			if not Game.remove_item("coins", WAGE_COOK): short = true; break
			Game.remove_item(raw)
			Game.give(r.out)
			made += 1
	if made == 0: Game.say("\"I NEED TWENTY COINS FOR EACH ONE. IT IS FOR THE HAT.\"" if short else ("\"YOU DO NOT KNOW HOW TO COOK THAT. SO I DO NOT, EITHER. I ONLY COPY.\"" if hard else "\"THERE IS NOTHING RAW IN YOUR BAG. I ASKED IT ALL.\"")); return
	_paid()
	Sfx.play("cook")
	Game.say("%d thing%s cooked, and none of them burnt. \"THEY ARE ALL A GOOD TEMPERATURE.\"" % [made, "" if made == 1 else "s"])

# ---------------------------------------------------------------- the founder, the spring and the pipes
const BOOKS := {
	"births": "Births. In the year 1: a daughter, a son, a son, and one FIRE. The clerk has crossed out \"weight\" and written \"yes\".",
	"complaints": "Complaints. Year 2: the fire is too hot. Year 3: the fire is hotter. Year 4: \"I know. I'm sorry. I did ask for it. B. Clinker, smith.\"",
	"debts": "Debts. \"To Brenna Clinker, smith: one fire, that never goes out. Lent by a gentleman, very polite. She signed. He broke a stick in half.\"",
	"weather": "Weather. \"Year 9: the cold spring in the wood is capped. It kept putting people off. The fire has been much happier since.\""}

func _archive(book: String) -> void:
	Game.say(BOOKS[book], Color("#5a3a1a"))
	if not Quest.at("kettle", 1): return
	if book == "debts": Game.flags["kettle_books"] = flag("kettle_books") | 1
	elif book == "weather": Game.flags["kettle_books"] = flag("kettle_books") | 2
	else: Game.say("Interesting, but it doesn't say who lit the fire, or what kept it cool."); return
	if flag("kettle_books") != 3: Game.say("That's half of it. %s" % ("Now, what used to keep it cool?" if book == "debts" else "Now, who asked for it in the first place?")); return
	Quest.to("kettle", 2)
	Game.say("A fire that was asked for, and a spring that was shut. Gerda ought to hear this.", Color("#7f0000"))

func _spring() -> void:
	if flag("spring_open") == 1: Game.say("You can hear it running away under your feet, towards the town. It sounds pleased."); return
	if not Quest.at("kettle", 3): Game.say("A wheel on an iron lid. It's ice cold, and it hasn't moved for a very long time."); return
	Game.flags["spring_open"] = 1
	Game.player.model.play("use", 1.0)
	Sfx.play("splash")
	Game.say("The wheel turns on the third try. Far below, something cold wakes up and starts to run downhill.", Color("#7f0000"))
	_joined()

func _pipes() -> void:
	if Quest.stage("kettle") < 3: Game.say("Twenty-five pieces of pipe in a frame. COLD on one side, KETTLE on the other. Nothing joins up. It looks deliberate."); return
	if flag("pipes_done") == 1: Game.say("Cold water is going through it, and the frame has frost on it. Best not to touch."); return
	if flag("spring_open") == 0: Game.say("The board is dry. There's no point in joining the pipes until the capped spring in the Coldwood is open."); return
	if is_instance_valid(panel): return
	var q := PipesPanel.new()
	_open_panel(q, 408)
	q.start(piped)

func piped(how: String) -> void:
	panel = null
	match how:
		"spilt": Game.say("The water comes out of the wrong end of something, and into your boots. The pipes spin round again. It's colder than you expected.")
		"won":
			Game.flags["pipes_done"] = 1
			Sfx.jingle("treasure")
			_joined()

func _joined() -> void:
	if flag("spring_open") == 0 or flag("pipes_done") == 0: return
	Quest.to("kettle", 4)
	Game.say("The water goes in. There's a very long hiss. Then, from behind the round door in the south, somebody says: \"WHO DID THAT?\"", Color("#7f0000"))

func _coffee() -> void:
	if flag("coffee_day") == int(Game.ticks / 1500) + 1: Game.say("You're still awake from the last one. You may always be."); return
	Game.flags["coffee_day"] = int(Game.ticks / 1500) + 1
	Game.energy = minf(100.0, Game.energy + 50.0)
	Game.player.hurt(mini(1, Game.hp - 1))
	Game.stats_changed.emit()
	Sfx.play("drink")
	Game.say("You bite off a sip. It's older than most countries. Your legs would like to go somewhere, now.")

func _stoke() -> void:
	if Clinker.awake(): Game.say("She's quite warm enough."); return
	if Quest.at("kettle", 5): Game.say("There's only one small flame in here. It's looking at the shovel."); return
	if not Quest.done("kettle"): Game.say("The hopper is empty. The fire hasn't needed any help."); return
	if not Game.has("coal", 20): Game.say("It takes 20 coal to wake what is left in the walls. You have %d." % Game.count("coal")); return
	Game.hud.choose("Shovel in 20 coal? Something will get up.", ["Yes. Wake her.", "No."], func(i: int) -> void:
		if i != 0 or not Game.remove_item("coal", 20): return
		Clinker.rise("old_clinker"))

## Cooks on Brenna. Nothing burns, because she is paying attention.
func _cook(o: WorldObject) -> void:
	var list: Array[Dictionary] = []
	for r in DB.recipes_for_station("fire"):
		if not Actions.can_make(r): continue
		var q := r.duplicate()
		q.erase("burn")
		list.append(q)
	if list.is_empty(): Game.say("\"You haven't brought anything,\" says Brenna. \"I'm not hinting.\""); return
	Game.hud.open_make(list, o)

# ---------------------------------------------------------------- what happens by itself
func started() -> void:
	Clinker.reset()
	Steam.clear()
	shut_panel()
	_turned.clear()
	_lap = 0
	_dress()

func tick() -> void:
	Steam.tick()
	Clinker.tick()
	if is_instance_valid(panel) and Game.player.tile != _stood:
		if panel is PourPanel: (panel as PourPanel)._end("crack")
		elif panel is CardsPanel: (panel as CardsPanel)._end(false)
		elif panel is PipesPanel: (panel as PipesPanel)._end("left")
	if DisplayServer.get_name() != "headless" and Rect2i(at(58, 50), Vector2i(62, 52)).has_point(Game.player.tile):
		for i in Map.STEPS.size() - 1: if (Game.ticks + i * 4) % PERIOD == 0: Steam.jet(i)

func entered(area: String) -> void: if area == "The Firebox" and Quest.at("kettle", 4): Game.world.later(3, Clinker.first)
func noted(kind: String, what: String, n: int) -> void: if kind == "mine" and what == "sunsteel_ore" and Game.world.is_in("The Old Works"): Game.note("mine", "works_sunsteel", n)
func killed(n: Npc) -> void: Clinker.killed(n)

func test(t: Node) -> void: await load("res://scripts/content/kettle/checks.gd").run(self, t)

func shots(t: Node) -> void: await load("res://scripts/content/kettle/shots.gd").run(self, t)
