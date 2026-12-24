extends RefCounted
## The Old Doors, and what is in Maelis's cupboard.
const Rows := preload("rows.gd")
const Helpers := preload("helpers.gd")
## What each rule is, in the order of its bit in Game.flags.door_rules.
const RULES := ["It ends the way it starts.", "Never two shorts together.", "More longs than shorts.", "The second knock is the shy one."]
const WHERE := {"frame": 0, "small_headstone": 1, "museum_painting": 2, "note": 3}
const RIGHT := [1, 0, 1, 1]
const FREE := 3
static var _open: Dictionary = {}
static var _gone: Array = []

## Moss, Tangle, Oath: what the doors are called now.
static func _mote(r: String) -> String: return DB.item_name(r + "_rune").get_slice(" ", 0).to_lower()

static func reset() -> void:
	_gone.clear()
	_paint()

# ---------------------------------------------------------------- the quest
static func rule(from: String) -> void:
	var bit: int = WHERE[from]
	if not Quest.at("door", 2):
		Game.say({"small_headstone": "HERE LIES SOMEBODY VERY SHORT. Underneath is something about knocking.", "museum_painting": "Behind the painting is some writing about knocking. It makes no sense.", "note": "DO NOT OPEN THE CUPBOARD. It's underlined twice.", "frame": ""}.get(from, ""))
		return
	Game.flags["door_rules"] = Helpers.flag("door_rules") | (1 << bit)
	Game.say({"small_headstone": "Here lies a very short man. Under his name: ", "museum_painting": "On the back of the painting, in chalk: ", "note": "On the back of the note: ", "frame": "The water runs down the frame and leaves some words behind: "}[from] + "\"%s\"" % RULES[bit], Color("#5a3a1a"))
	if Helpers.flag("door_rules") == 15: Game.say("That's all four rules. Four knocks, each of them long or short.")
	Sfx.jingle("new_tune")

static func use_on_door(item: String) -> bool:
	if not Quest.at("door", 2): return false
	match item:
		"bucket_water":
			Game.remove_item(item)
			Game.give("bucket")
			rule("frame")
		"tallow":
			if Helpers.flag("door_oiled") == 1: Game.say("Any more and it would fall over."); return true
			Game.remove_item(item)
			Game.flags["door_oiled"] = 1
			Game.say("You work the tallow into the hinges. The door sighs.")
		_: return false
	return true

static func knock(o: WorldObject) -> void:
	Sfx.play("door", 0.6)
	if Quest.done("door"): _use(o); return
	if o.data.door != "vale": Game.say("You knock. It sounds like a door that would rather be asked properly. There's another like it by Willow Pond."); return
	match Quest.stage("door"):
		0:
			Game.say("You knock on the door. There's nothing behind it. You walk round to check.")
			if not Quest.can_start("door"): Game.say("Something nearly knocks back. You still need: %s." % ", ".join(Quest.missing("door")).to_lower()); return
			Quest.begin("door")
			Game.say("Then something knocks back.", Color("#7f0000"))
		1: Game.say("Knock, knock. Something knocks back, and waits. Maelis in Hearthmoor might know what to say to it.")
		2:
			if Helpers.flag("door_oiled") == 0: Game.say("It tries to open. The hinges are solid with rust. They want some tallow."); return
			_ask([])

static func _ask(so_far: Array) -> void:
	if so_far.size() == 4:
		if so_far == RIGHT: _opens()
		else: Game.say("You knock. A long silence. Then one slow knock back, which you feel means \"no\".")
		return
	var said := " ".join(so_far.map(func(k: int) -> String: return "LONG" if k == 1 else "short"))
	Game.hud.choose("Knock %d of 4.  %s" % [so_far.size() + 1, said], ["A long knock.", "A short knock.", "Stop."], func(i: int) -> void:
		if i == 2: return
		Sfx.play("door", 0.5)
		_ask(so_far + [1 if i == 0 else 0]))

static func _opens() -> void:
	var t := Talk.new()
	Game.hud.begin_talk(t)
	_meet(t)

static func _meet(t: Talk) -> void:
	Game.flags["doors"] = ["vale"]
	Quest.finish("door")
	await t.other("doorkeeper", "Who is it?")
	await t.me("You don't know me.")
	await t.other("doorkeeper", "Lovely. I'm tired of the ones I know.")
	await t.note("The door opens. Behind it are nine brooms, a bucket and the inside of Maelis's cupboard.")
	await t.other("doorkeeper", "Sorry. Out of practice. It's been a long time. Do people still wear hats?")
	await t.me("Some of them.")
	await t.other("doorkeeper", "Oh, good. There are nine of us, all over. Knock on each one once, so it knows your hand. Then I can take you between them.")
	await t.other("doorkeeper", "Three times a day for nothing. After that it's sixty coins. I'm saving up for a hat.")
	Game.hud.end_talk(t)

# ---------------------------------------------------------------- going through
static func known() -> Array: return Game.flags.get("doors", [])
static func _today() -> String: return Time.get_date_string_from_system()
static func used() -> int: return int(Game.flags.get("doors_used", 0)) if Game.flags.get("doors_day", "") == _today() else 0

static func _use(o: WorldObject) -> void:
	var here: String = o.data.door
	if not here in known():
		Game.flags["doors"] = known() + [here]
		Game.add_xp("magic", 250.0)
		Game.note("open", "old_door")
		Game.say("You find the right knock scratched on the frame, and the door learns your hand. Doors found: %d of %d." % [known().size(), Rows.DOORS.size()], Color("#7f0000"))
	var to: Array = Rows.DOORS.filter(func(d: Array) -> bool: return d[0] != here and d[0] in known())
	if to.is_empty(): Game.say("\"Where to?\" says the Doorkeeper. \"Oh. You only know this one. Find another.\""); return
	var free := FREE - used()
	Game.hud.pick("Where to? (%s)" % ("%d free today" % free if free > 0 else "60 coins"), to.map(func(d: Array) -> String: return d[1]) + ["Nowhere."], func(i: int) -> void: if i < to.size(): go(to[i][0]))

static func go(id: String) -> bool:
	if used() >= FREE and not Goals.claimed("vale", "medium") and not Game.remove_item("coins", 60): Game.say("\"Sixty coins,\" says the Doorkeeper. \"It's a very nice hat.\""); return false
	Game.flags["doors_used"] = used() + 1
	Game.flags["doors_day"] = _today()
	for o in Game.world.objects:
		if o.id == "old_door" and o.data.door == id:
			Game.hud.fade()
			Game.player.teleport(o.tile + Vector2i(0, 1))
			Game.note("travel", "door_" + id)
			Sfx.play("teleport")
			return true
	return false

# ---------------------------------------------------------------- the cupboard
static func cupboard(o: WorldObject, opt: String) -> void:
	if opt == "Read-note": rule("note"); return
	if not Quest.started("cupboard"):
		if not Quest.can_start("cupboard"): Game.say("You reach for the handle and think better of it. You still need: %s." % ", ".join(Quest.missing("cupboard")).to_lower()); return
		Quest.begin("cupboard")
	Actions.travel_fade(Vector2i(o.data.to[0], o.data.to[1]), "You open the cupboard. It's bigger than it was.")
	if Quest.at("cupboard", 1): _gone.clear(); _paint(); Game.say("Nine doors, all open. Paper is blowing about, and some of it has legs.")

static func _paint() -> void:
	if Game.world == null: return
	for o in Game.world.objects: if o.id == "rune_door": o.set_model("rune_door" if o.data.rune in _gone or Quest.at("cupboard", 2) or Quest.done("cupboard") else "rune_door_open")

static func rune_door(o: WorldObject) -> void:
	var r: String = o.data.rune
	if Quest.at("cupboard", 1):
		if r in _gone: Game.say("The %s door is shut." % _mote(r)); return
		if Rows.RUNES[_gone.size()] != r:
			_gone.clear()
			_paint()
			Game.say("You push the %s door. It swings back, and every other door swings open with it. Something that beats it has to be loose." % _mote(r))
			return
		_gone.append(r)
		_paint()
		Sfx.play("door")
		if _gone.size() < Rows.RUNES.size(): Game.say("The %s door shuts with a click." % _mote(r)); return
		_gone.clear()
		Quest.to("cupboard", 2)
		_paint()
		Game.say("The %s door shuts, and the room goes quiet. All nine." % _mote(r), Color("#7f0000"))
		return
	if not Quest.done("cupboard"): Game.say("It's shut. You worked quite hard for that."); return
	if not Actions.need("runecraft", DB.ALTARS[r][0], "use the %s door" % _mote(r)): return
	Game.note("open", "cupboard_door")
	Actions.travel_fade(Vector2i(o.data.to[0], o.data.to[1]), "You step through the %s door and out by the well." % _mote(r))

## Maelis talks about doors and cupboards. False if she has nothing to say about either.
static func maelis(t: Talk) -> bool:
	if Quest.at("cupboard", 2):
		await t.npc("It said don't open the cupboard.")
		await t.me("It did.")
		await t.npc("Good. You start on Monday.")
		await t.me("Start what?")
		await t.npc("I've been trying to find an assistant who doesn't follow instructions. Nineteen people read that note and walked away. One of them dusted it.")
		await t.npc("The doors go to the mote wells. Use them. Mind the paper.")
		Quest.finish("cupboard")
		_paint()
		return true
	if Quest.at("door", 1):
		await t.me("There's a door in a field. It knocked back.")
		await t.npc("An Old Door? A live one? My grandmother used those to get away from my grandfather.")
		await t.npc("Every Door has its own knock: four of them, long or short. The Doorkeeper leaves the rules lying about, in case it forgets.")
		await t.npc("One will be on the frame, under the dirt. One is on the smallest headstone in the Ashfields. One is behind a painting in Tallowgate. And one is on the back of my note.")
		await t.me("The note on the cupboard?")
		await t.npc("You may read the note. Oil the hinges, too. Tallow is best.")
		Quest.to("door", 2)
		return true
	if Quest.at("door", 2):
		var got: Array = []
		for i in 4: if Helpers.has_bit("door_rules", i): got.append(RULES[i])
		if got.size() < 4 and await t.ask(["What have I found so far?", "Something else."]) != 0: return false
		await t.npc("So far: %s" % " ".join(got) if not got.is_empty() else "Nothing yet. The frame, the smallest headstone, a painting in Tallowgate, and my note.")
		if got.size() == 4: await t.npc("Four knocks. Start at the end: if the second is short, what can't the first and third be?")
		return true
	return false
