extends Node
## The player's saved state (skills, items, quests) and the rules for changing it.

signal inv_changed
signal equip_changed
signal bank_changed
signal stats_changed
signal quests_changed
signal message(text: String, color: Color)
signal xp_gained(skill: String, amount: float)
signal leveled(skill: String, level: int)
signal prayers_changed
signal offers_changed

const SAVE_PATH := "user://hearthmoor_save.json"
const INV_SIZE := 30

var world: World
var hud: Hud
var player: Player

var player_name := "Adventurer"
var look := {"skin": "#d9a679", "hair": "#5a3a1f", "shirt": "#3f6a8a", "legs": "#5a4a36", "feet": "#4a3520", "style": "hair"}
var xp: Dictionary = {}
var boosts: Dictionary = {}
var hp := 10
var prayer_points := 1.0
var energy := 100.0
var running := true
var inv: Array = []
var equip: Dictionary = {}
var bank: Array = []
## The bank tab that is open. New kinds of item go there.
var bank_tab := 0
## Everything in the collection log that has been found: {item: true}.
var found: Dictionary = {}
var quests: Dictionary = {}
var tasks: Dictionary = {}
var slayer := {"npc": "", "left": 0, "points": 0, "streak": 0}
var patches: Dictionary = {}
## The player's house: rooms bought, furniture built and when things were last used.
var house: Dictionary = {}
## The player's boat: parts, port, cargo, charted spots and medals.
var boat: Dictionary = {}
## Hunter traps left out, so they can be returned after a restart.
var traps: Array = []
var aboard := false
## Anything a content pack wants to remember. Saved with the game.
var flags: Dictionary = {}
## Progress on area tasks: a count, or -1 when done. Reward claims are kept here too.
var goals: Dictionary = {}
## Everything the player has ever done, for the records: {kind: {what: how many}}.
var record: Dictionary = {}
var offers: Array = []
## What was bought on the Exchange lately, for its limits: {item: [how many, when the first was bought]}.
var bought: Dictionary = {}
var combat_style := 0
var autocast := ""
var auto_retaliate := true
## 0 to 100. A special attack spends some, and it comes back by itself.
var special_energy := 60.0
## What hangs on the belt: "item:shark", "spell:air_strike", "vow:...", "move:special", or nothing.
var belt: Array = []
var special_on := false
var active_prayers: Dictionary = {}
var kills: Dictionary = {}
var laps := 0
var ticks := 0
var clock := 0.0
var shop_stock: Dictionary = {}
## The simulated adventurers: names, looks, XP and gear. See crowd.gd.
var folk: Array = []
## How many of them are out, and how much they say. Kept with the player's other settings.
var crowd_size: String:
	get: return Settings.read("people", "Normal")
	set(v): Settings.write("people", v)
var crowd_chat: String:
	get: return Settings.read("chat", "All")
	set(v): Settings.write("chat", v)
## When the player last beat the boss. The town talks about it when they come home.
var big_news := -1
var saved_tile := Vector2i(63, 65)
## Knack: rank. See knacks.gd.
var knacks: Dictionary = {}
## The layout of the caves when the game was saved. See MapData.layout.
var saved_layout := 0
## Items from a death that were still on the ground when the game was saved: [id, amount, x, z, ticks left].
var remains: Array = []
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.randomize()
	new_game()

func new_game() -> void:
	found = {}
	bank_tab = 0
	Sfx.from_dict({})
	xp.clear(); boosts.clear(); bank.clear(); quests.clear(); tasks.clear(); patches.clear(); active_prayers.clear(); kills.clear(); shop_stock.clear()
	for s: String in DB.SKILLS:
		xp[s] = 0.0
		boosts[s] = 0
	xp["hitpoints"] = float(DB.xp_for(10))
	hp = 10
	prayer_points = 1.0
	energy = 100.0
	running = true
	inv = []
	inv.resize(INV_SIZE)
	equip = {}
	offers = [null, null, null, null]
	bought = {}
	house = House.fresh()
	boat = Sailing.fresh()
	traps = []
	folk = []
	aboard = false
	flags = {}
	goals = {}
	record = {}
	slayer = {"npc": "", "left": 0, "points": 0, "streak": 0}
	for q: String in DB.QUESTS: quests[q] = 0
	combat_style = 0
	autocast = ""
	auto_retaliate = true
	special_energy = 60.0
	special_on = false
	Beat.reset()
	Stroke.reset()
	LongCape.fit()
	Graves.clear()
	Reel.fish = []
	belt = []
	Rounds.reset()
	Wary.reset()
	laps = 0
	clock = 0.0
	saved_tile = Vector2i(63, 65)
	remains = []
	knacks = {}
	for it: Array in [["bronze_axe", 1], ["tinderbox", 1], ["net", 1], ["bronze_pickaxe", 1], ["hammer", 1], ["knife", 1], ["bread", 3], ["normal_shortbow", 1], ["bronze_arrow", 50], ["air_rune", 40], ["mind_rune", 30], ["coins", 50]]:
		add_item(it[0], it[1])
	equip["weapon"] = {"id": "bronze_sword", "qty": 1}
	equip["shield"] = {"id": "bronze_shield", "qty": 1}

# ---------------------------------------------------------------- messages
func say(text: String, color := Color.BLACK) -> void: message.emit(Fingers.words(text), color)

# ---------------------------------------------------------------- skills
func lvl(skill: String) -> int: return DB.level_for(xp[skill])

func cur(skill: String) -> int:
	if skill == "hitpoints": return hp
	if skill == "prayer": return ceili(prayer_points)
	return maxi(0, lvl(skill) + int(boosts[skill]))

func max_hp() -> int: return lvl("hitpoints")

func add_xp(skill: String, amount: float) -> void:
	if amount <= 0.0: return
	amount *= Charms.lesson(skill) * Hearth.favour(skill) * Charms.moonlit() * Embers.bonus() * Company.help()
	if skill == "noticing" and House.corner("lookout"): amount *= 1.1
	var before := lvl(skill)
	var past := Knacks.mastery(skill) if before >= DB.TOP else DB.TOP
	xp[skill] = minf(200000000.0, xp[skill] + amount)
	var after := lvl(skill)
	xp_gained.emit(skill, amount)
	Hearth.fed(skill)
	Embers.fed(skill)
	if after > before:
		if skill == "hitpoints": hp += after - before
		if skill == "prayer": prayer_points += after - before
		say("%s is now level %d." % [DB.skill_name(skill), after], Color("#000080"))
		leveled.emit(skill, after)
		note("level", skill, after - before)
		for m: int in Knacks.MARKS: if before < m and after >= m: say("You have a knack point to spend. It's on the page of what you know."); break
	if after >= DB.TOP: Knacks.went_up(skill, past, Knacks.mastery(skill))
	stats_changed.emit()

func total_level() -> int:
	var t := 0
	for s: String in DB.SKILLS: t += lvl(s)
	return t

## Renown: how much of a fighter somebody is, from 3 to 120. Whatever they fight with best counts for half of it, and staying upright for the other half.
static func renown(l: Callable) -> int:
	return maxi(1, int(0.3 * (l.call("defence") + l.call("hitpoints")) + 0.3 * maxf(l.call("attack") + l.call("strength"), 2.0 * maxf(l.call("ranged"), l.call("magic")))))
func combat_level() -> int: return renown(lvl)

func boost(skill: String, amount: int) -> void:
	boosts[skill] = maxi(int(boosts[skill]), amount) if amount > 0 else int(boosts[skill]) + amount
	stats_changed.emit()

func heal(n: int) -> void:
	hp = mini(maxi(hp, max_hp()), hp + n)
	stats_changed.emit()

func restore_prayer(n: float) -> void:
	prayer_points = minf(lvl("prayer"), prayer_points + n)
	stats_changed.emit()

func bonus(id: String) -> int:
	var t := 0
	for s: String in equip:
		var n := int(DB.items[equip[s].id].equip.bonus.get(id, 0))
		t += n if n <= 0 else int(n * Fit.part(equip[s].id))
	return t

func quest_points() -> int:
	var t := 0
	for q: String in quests: if quests[q] >= 100: t += int(DB.QUESTS[q].points)
	return t

# ---------------------------------------------------------------- inventory
func count(id: String) -> int:
	var t := 0
	for s in inv: if s != null and s.id == id: t += int(s.qty)
	return t

func has(id: String, n := 1) -> bool: return count(id) >= n
func has_tool(id: String) -> bool: return count(id) > 0 or (equip.has("weapon") and equip.weapon.id == id)

func free_slots() -> int:
	var t := 0
	for s in inv: if s == null: t += 1
	return t

## Says that there is no room, and how full the satchel is. why is the first half, if there is something better to say than the usual.
func no_room(why := "Your satchel is full.") -> void: say("%s (%d of %d)" % [why, INV_SIZE - free_slots(), INV_SIZE])

func can_hold(id: String, n := 1) -> bool:
	if DB.stackable(id): return count(id) > 0 or free_slots() > 0
	return free_slots() >= n

## Adds items and returns how many did not fit.
func add_item(id: String, n := 1) -> int:
	if n <= 0: return 0
	find(id)
	if DB.stackable(id):
		for s in inv:
			if s != null and s.id == id:
				s.qty = int(s.qty) + n
				inv_changed.emit()
				return 0
		var f := inv.find(null)
		if f < 0: return n
		inv[f] = {"id": id, "qty": n}
		inv_changed.emit()
		return 0
	while n > 0:
		var f := inv.find(null)
		if f < 0: break
		inv[f] = {"id": id, "qty": 1}
		n -= 1
	inv_changed.emit()
	return n

## Something that has just been gathered goes into its carrier if there is one, and otherwise into the bag.
func gather(id: String) -> void: if not Charms.stow(id): add_item(id)
func room_for(id: String) -> bool: return can_hold(id) or Charms.room(id)

## Adds items. Anything that does not fit goes to the bank, so nothing the player has earned is ever lost.
func give(id: String, n := 1) -> void:
	var left := add_item(id, n)
	if left <= 0: return
	bank_add(id, left)
	say("Your satchel is full (%d of %d), so %s went to Left Luggage." % [INV_SIZE, INV_SIZE, Count.items(id, left) if left > 1 else "the " + Count.thing(id).trim_prefix("the ")], Color("#7f0000"))

## Writes an item in the collection log the first time the player gets one.
func find(id: String) -> void:
	if found.has(id) or not DB.is_collected(id): return
	found[id] = true
	if player == null or hud == null or hud.main == null or not hud.main.playing: return
	say("New in your keepsake book: %s." % Count.thing(id), Color("#7f0000"))
	note("log", id)
	hud.toast("Keepsake book", DB.item_name(id))
	Sfx.jingle("log_entry")

## True if the player has one anywhere: in the bag, worn or in the bank.
func owns(id: String) -> bool:
	for s: String in equip: if equip[s].id == id: return true
	return has(id) or bank_index(id) >= 0

func remove_item(id: String, n := 1) -> bool:
	if count(id) < n: return false
	for i in range(INV_SIZE):
		if n <= 0: break
		if inv[i] != null and inv[i].id == id:
			var k := mini(n, int(inv[i].qty))
			inv[i].qty = int(inv[i].qty) - k
			n -= k
			if inv[i].qty <= 0: inv[i] = null
	inv_changed.emit()
	return true

func remove_at(slot: int, n := 1) -> void:
	if inv[slot] == null: return
	inv[slot].qty = int(inv[slot].qty) - n
	if inv[slot].qty <= 0: inv[slot] = null
	inv_changed.emit()

func best_tool(kind: String, skill: String) -> int:
	var can := 0
	for i in 7: if lvl(skill) >= [1, 1, 6, 21, 31, 41, 90][i]: can = i
	return mini(can, owned_tool(kind))
## The best one that there is to hand, whoever it was made for. It works as well as one of your own level would.
func owned_tool(kind: String) -> int:
	for i in range(6, -1, -1): if has_tool(DB.TOOLS[i] + "_" + kind): return i
	return -1

# ---------------------------------------------------------------- equipment
func equip_slot(i: int) -> void:
	special_on = false
	var s = inv[i]
	if s == null: return
	var it: Dictionary = DB.items[s.id]
	if not it.has("equip"): return
	if not Fit.grows(it): for r: String in it.equip.req:
		if lvl(r) < int(it.equip.req[r]):
			say("You need level %d %s to use that." % [it.equip.req[r], DB.skill_name(r)])
			return
	var heavy := Fit.words(s.id)
	if heavy != "": say(heavy)
	var slot: String = it.equip.slot
	var off: Array = []
	var same: bool = equip.has(slot) and equip[slot].id == s.id and it.get("stack", false)
	if equip.has(slot) and not same: off.append(slot)
	if it.get("two_handed", false) and equip.has("shield"): off.append("shield")
	if slot == "shield" and equip.has("weapon") and DB.items[equip.weapon.id].get("two_handed", false): off.append("weapon")
	if off.size() > free_slots() + 1:
		no_room("There's no room in your satchel for that.")
		return
	inv[i] = null
	if same:
		equip[slot].qty = int(equip[slot].qty) + int(s.qty)
	else:
		for o: String in off:
			var e: Dictionary = equip[o]
			equip.erase(o)
			if inv[i] == null and not (DB.stackable(e.id) and has(e.id)): inv[i] = e
			else: add_item(e.id, e.qty)
		equip[slot] = s
	if slot == "weapon":
		if not it.get("magic_staff", false): autocast = ""
	Sfx.play("click")
	note("equip", s.id)
	Sets.dressed(slot)
	inv_changed.emit()
	equip_changed.emit()
	stats_changed.emit()

func unequip(slot: String) -> void:
	if not equip.has(slot): return
	var e: Dictionary = equip[slot]
	if not can_hold(e.id, 1):
		no_room("There's no room in your satchel for that.")
		return
	equip.erase(slot)
	add_item(e.id, e.qty)
	if slot == "weapon": autocast = ""
	equip_changed.emit()
	stats_changed.emit()

func weapon() -> Dictionary: return DB.items[equip.weapon.id] if equip.has("weapon") else {}

# ---------------------------------------------------------------- bank
func bank_index(id: String) -> int:
	for i in bank.size(): if bank[i].id == id: return i
	return -1

## How many there are in the bag and the bank together, and taking some of them, from the bag first.
func owned(id: String) -> int:
	var i := bank_index(id)
	return count(id) + (int(bank[i].qty) if i >= 0 else 0)

func take(id: String, n: int) -> bool:
	if n < 0 or owned(id) < n: return false
	var here := mini(n, count(id))
	if here > 0: remove_item(id, here)
	if n > here:
		var i := bank_index(id)
		bank[i].qty = int(bank[i].qty) - (n - here)
		if bank[i].qty <= 0: bank.remove_at(i)
		bank_changed.emit()
	return true

func bank_add(id: String, n: int) -> void:
	find(id)
	var i := bank_index(id)
	if i >= 0: bank[i].qty = int(bank[i].qty) + n
	else: bank.append({"id": id, "qty": n, "tab": bank_tab})
	bank_changed.emit()

func deposit(id: String, n: int) -> void:
	n = mini(n, count(id))
	if n > 0 and remove_item(id, n): bank_add(id, n)

func withdraw(id: String, n: int) -> void:
	var i := bank_index(id)
	if i < 0: return
	n = mini(n, int(bank[i].qty))
	var left := add_item(id, n)
	if left > 0: no_room()
	bank[i].qty = int(bank[i].qty) - (n - left)
	if bank[i].qty <= 0: bank.remove_at(i)
	bank_changed.emit()

func deposit_all() -> void:
	var where := {}
	for i in bank.size(): where[bank[i].id] = i
	for i in INV_SIZE:
		if inv[i] == null: continue
		var id: String = inv[i].id
		if where.has(id): bank[where[id]].qty = int(bank[where[id]].qty) + int(inv[i].qty)
		else:
			where[id] = bank.size()
			bank.append({"id": id, "qty": int(inv[i].qty), "tab": bank_tab})
		inv[i] = null
	inv_changed.emit()
	bank_changed.emit()

func deposit_worn() -> void:
	for s: String in equip.keys():
		bank_add(equip[s].id, int(equip[s].qty))
	equip.clear()
	autocast = ""
	equip_changed.emit()
	stats_changed.emit()

# ---------------------------------------------------------------- progress
## Marks a starter task as done. Called with short names such as "chop" or "smelt".
func event(id: String) -> void:
	if tasks.has(id): return
	for t: Array in DB.TASKS:
		if t[0] == id:
			tasks[id] = true
			give("coins", 100)
			say("One of the first things: %s. That's 100 coins, and %d of %d." % [t[1], tasks.size(), DB.TASKS.size()], Color("#7f0000"))
			Sfx.play("coins")
			if tasks.size() == DB.TASKS.size():
				give("coins", 5000)
				say("That's every one of the first things done. Here's 5,000 coins. The rest is up to you.", Color("#7f0000"))
			quests_changed.emit()

## Tells the rest of the game that the player did something. kind and what:
## kill (monster), chop (log), mine (ore), fish (raw fish), cook (food), smelt (bar), smith, craft, fletch, brew, saw, weave (item made),
## light (log), bury (bones), plant (seed), harvest (crop), steal (person or stall), rune (rune), lap (course), build (furniture), room,
## trap (kind), hunt (animal), sail, chart (spot), salvage, race, port (task), cast (spell), teleport (spell), alch (item), eat, drink,
## equip, buy, sell, talk (person), visit (place), quest, level (skill), dig, search, open, emote, diary, slay (assignment).
func note(kind: String, what := "", n := 1) -> void:
	if not record.has(kind): record[kind] = {}
	record[kind][what] = int(record[kind].get(what, 0)) + n
	Goals.note(kind, what, n)
	Knacks.noted(kind, what)
	Vows.noted(kind)
	Packs.noted(kind, what, n)

func set_quest(id: String, stage: int) -> void:
	quests[id] = stage
	quests_changed.emit()

func bank_worth() -> int:
	var t := 0
	for b in bank: t += DB.worth(b.id) * int(b.qty)
	return t

# ---------------------------------------------------------------- saving
const SAVED := ["player_name", "knacks", "look", "xp", "boosts", "hp", "prayer_points", "energy", "running", "inv", "equip", "bank", "quests", "tasks", "slayer", "patches", "offers", "bought", "house", "boat", "traps", "flags", "goals", "record", "combat_style", "autocast", "auto_retaliate", "kills", "shop_stock", "lap_step", "laps", "clock", "found", "special_energy", "belt"]

## The caves have moved since this game was saved: somebody underground wakes up in town, and what they had dropped down there is in their bank.
func caves_moved() -> void:
	if saved_tile.y >= MapData.SURFACE_H: saved_tile = Vector2i(63, 65)
	for r: Array in remains.duplicate():
		if int(r[3]) < MapData.SURFACE_H: continue
		remains.erase(r)
		bank_add(r[0], int(r[1]))

func to_dict() -> Dictionary:
	var d := {"version": 1, "time": Time.get_unix_time_from_system(), "sound": Sfx.to_dict()}
	d["rules"] = 2
	for k: String in SAVED: d[k] = get(k)
	d["folk"] = Crowd.pack()
	if player != null:
		# At sea, the save puts you back at the last port.
		var at := Sailing.land(boat.port) if aboard else player.tile
		d["tile"] = [at.x, at.y]
		d["layout"] = world.map.layout() if world != null else saved_layout
	# Things lying where the player died, with the time they have left.
	d["remains"] = []
	if world != null: for g in world.ground_items: if g.mine: d.remains.append([g.id, g.qty, g.tile.x, g.tile.y, g.life])
	return d

func from_dict(d: Dictionary) -> void:
	new_game()
	for k: String in SAVED:
		if d.has(k): set(k, _ints(d[k]) if not k in ["xp", "prayer_points", "energy", "clock", "special_energy"] else d[k])
	# Before version 3.1 a level asked for something else. Everybody keeps the levels that they had.
	if int(d.get("rules", 1)) < 2: for s: String in xp: xp[s] = DB.carried(float(xp[s]))
	inv.resize(INV_SIZE)
	for s: String in DB.SKILLS:
		if not xp.has(s): xp[s] = 0.0
		if not boosts.has(s): boosts[s] = 0
	for q: String in DB.QUESTS: if not quests.has(q): quests[q] = 0
	house.merge(House.fresh())
	boat.merge(Sailing.fresh())
	folk = Crowd.unpack(d.get("folk", []))
	if int(d.get("rules", 1)) < 2: for m: Dictionary in folk: for s: String in m.xp: m.xp[s] = DB.carried(float(m.xp[s]))
	if not folk.is_empty(): Crowd.catch_up(Time.get_unix_time_from_system() - float(d.get("time", 0)))
	hp = maxi(1, int(hp))
	# Crops keep growing while the game is closed.
	var away := clampf(Time.get_unix_time_from_system() - float(d.get("time", 0)), 0.0, 86400.0 * 7)
	clock += away
	Exchange.catch_up(away)
	# Older saves have no log. Everything the player owns counts.
	for e in inv + bank + equip.values(): if e != null and DB.is_collected(e.id): found[e.id] = true
	remains = d.get("remains", [])
	LongCape.convert()
	Sfx.from_dict(d.get("sound", {}))
	if d.has("tile"): saved_tile = Vector2i(int(d.tile[0]), int(d.tile[1]))
	saved_layout = int(d.get("layout", 0))

func _ints(v: Variant) -> Variant:
	if v is float and v == floorf(v): return int(v)
	if v is Array:
		for i in v.size(): v[i] = _ints(v[i])
	elif v is Dictionary:
		for k in v: v[k] = _ints(v[k])
	return v

func save_game() -> bool:
	# Closing the game does not undo a death.
	if player != null and player.dying: Actions.player_death()
	# Written to a second file first, so a crash half way never spoils the last good save.
	var f := FileAccess.open(SAVE_PATH + ".new", FileAccess.WRITE)
	if f == null: return false
	var ok := f.store_string(JSON.stringify(to_dict()))
	f.close()
	if not ok: return false
	# The save from the start of this visit is kept too, in case something goes wrong with the new one.
	if not _backed_up and has_save(): _backed_up = DirAccess.copy_absolute(SAVE_PATH, SAVE_PATH + ".old") == OK
	return DirAccess.rename_absolute(SAVE_PATH + ".new", SAVE_PATH) == OK
var _backed_up := false

func has_save() -> bool: return FileAccess.file_exists(SAVE_PATH)

func load_game() -> bool:
	if not has_save(): return false
	for path: String in [SAVE_PATH, SAVE_PATH + ".old"]:
		if not FileAccess.file_exists(path): continue
		var j := JSON.new()
		if j.parse(FileAccess.get_file_as_string(path)) != OK or not j.data is Dictionary: continue
		from_dict(j.data)
		return true
	return false
