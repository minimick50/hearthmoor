class_name Charms
extends RefCounted
## Things that help with skills while they are carried or worn: charms with charges, carriers that hold what is gathered,
## runes that count as two kinds, and the guild outfit. The rest of the game asks here, so each rule is in one place.

## Charms: how many times each one helps before it crumbles.
const LASTS := {"tr_ring_forge": 200, "tr_amulet_harvest": 160, "tr_ring_magpie": 120, "tr_amulet_hush": 60, "tr_ring_guild": 12}
const CARRIERS := {"tr_log_carrier": "logs", "tr_creel": "raw fish", "tr_satchel": "herbs", "tr_barrow": "ores"}
const HOLDS := 28
## A rune made of two: it pays for either, or for one of each at once.
const PAIRS := {"tr_mist_rune": ["air_rune", "water_rune"], "tr_dust_rune": ["air_rune", "earth_rune"], "tr_mud_rune": ["water_rune", "earth_rune"], "tr_smoke_rune": ["air_rune", "fire_rune"], "tr_steam_rune": ["water_rune", "fire_rune"], "tr_lava_rune": ["earth_rune", "fire_rune"]}
const OUTFIT := ["tr_guild_hat", "tr_guild_apron", "tr_guild_gloves", "tr_guild_boots"]
const FIGHTING := ["attack", "strength", "defence", "hitpoints", "ranged", "magic", "slayer"]

# ---------------------------------------------------------------- charms
static func worn(id: String) -> bool:
	for s: String in Game.equip: if Game.equip[s].id == id: return true
	return false

static func left(id: String) -> int: return int(Game.flags.get("charm_" + id, LASTS[id]))

## Uses one charge of a charm that is being worn. Returns false if it is not worn.
static func use(id: String) -> bool:
	if not worn(id): return false
	var n := left(id) - 1
	if n > 0: Game.flags["charm_" + id] = n; return true
	Game.flags.erase("charm_" + id)
	for s: String in Game.equip.keys(): if Game.equip[s].id == id: Game.equip.erase(s)
	Game.say("Your %s has done all that it can, and crumbles." % Count.thing(id), Color("#7f0000"))
	Game.equip_changed.emit()
	return true

## The guild's working clothes: a little more experience in every skill that is not fighting.
const MOONSILK := ["moon_hood", "moon_shirt", "moon_skirt", "moon_slippers", "moth_cloak"]
## Moonsilk, worn at night: a little more of everything for each piece.
static func moonlit() -> float:
	if not Hours.night(): return 1.0
	var n := 0
	for i: String in MOONSILK: if worn(i): n += 1
	return 1.0 + n * 0.02

static func lesson(skill: String) -> float:
	if skill in FIGHTING: return 1.0
	var n := 0
	for i: String in OUTFIT: if worn(i): n += 1
	return 1.0 + n * 0.005 + (0.005 if n == OUTFIT.size() else 0.0)

## A blessing from the wayside shrines makes prayers last longer for a while.
static func calm() -> float: return 0.75 if Game.clock < float(Game.flags.get("tr_calm", -1.0)) else 1.0

# ---------------------------------------------------------------- carriers
static func belongs(id: String, carrier: String) -> bool:
	match carrier:
		"tr_log_carrier": return DB.LOGS.has(id) or id in ["petrified_logs", "heartvine"]
		"tr_creel": return id.begins_with("raw_") and _fish().has(id)
		"tr_satchel": return id.begins_with("grimy_")
		"tr_barrow": return id.ends_with("_ore") or id in ["paydirt", "limestone", "hoarstone", "fine_clay", "desert_salt", "amber"]
	return false

static var _caught: Dictionary = {}
static func _fish() -> Dictionary:
	if _caught.is_empty(): for f: String in DB.FISHING: for c: Array in DB.FISHING[f]["catch"]: _caught[c[0]] = true
	return _caught

static func inside(carrier: String) -> Dictionary: return Game.flags.get("in_" + carrier, {})
static func full(carrier: String) -> int:
	var n := 0
	for i: String in inside(carrier): n += int(inside(carrier)[i])
	return n

## How much there is in something that holds things, and how much it takes: [now, most]. Nothing for everything else.
static func holds(id: String) -> Array:
	if CARRIERS.has(id): return [full(id), HOLDS]
	match id:
		"coal_sack": return [int(Game.flags.get("coal_sack", 0)), Packs.named("north").sack_size()]
		"water_flask": return [int(Game.flags.get("glass_sips", 0)), Packs.named("glass").Water.full()]
	return []
const OF := {"coal_sack": "coal", "water_flask": "sips"}

static func _for(id: String) -> String:
	for c: String in CARRIERS: if belongs(id, c) and Game.has(c) and full(c) < HOLDS: return c
	return ""

static func room(id: String) -> bool: return _for(id) != ""

## Puts something that has just been gathered into its carrier. Returns false if there is none, or it is full.
static func stow(id: String) -> bool:
	var c := _for(id)
	if c == "": return false
	var d := inside(c)
	d[id] = int(d.get(id, 0)) + 1
	Game.flags["in_" + c] = d
	return true

## Tips every carrier out into the bank.
static func bank_all() -> void:
	for c: String in CARRIERS:
		if not Game.has(c) or full(c) == 0: continue
		Game.say("You tip out your %s: %d %s." % [Count.thing(c), full(c), CARRIERS[c]])
		for i: String in inside(c): Game.bank_add(i, int(inside(c)[i]))
		Game.flags.erase("in_" + c)

## Takes things out into the bag, as many as fit.
static func empty(c: String) -> void:
	var d := inside(c)
	for i: String in d.keys():
		while int(d[i]) > 0 and Game.can_hold(i): Game.add_item(i); d[i] = int(d[i]) - 1
		if int(d[i]) <= 0: d.erase(i)
	Game.flags["in_" + c] = d

# ---------------------------------------------------------------- runes
## Pays for a spell, using runes made of two where they help. dry: only look whether it can be paid. Returns the first rune that is short, or "".
static func pay(cost: Dictionary, dry := false) -> String:
	var need := {}
	for r: String in cost: if not Actions.rune_free(r): need[r] = int(cost[r])
	var take := {}
	# First where one rune does the work of two, then the plain ones, then whatever is left over.
	for twice: bool in [true, false]:
		if not twice:
			for r: String in need:
				var n := mini(int(need[r]), Game.count(r))
				take[r] = n
				need[r] = int(need[r]) - n
		for p: String in PAIRS:
			var have := Game.count(p) - int(take.get(p, 0))
			if have <= 0: continue
			var a: String = PAIRS[p][0]
			var b: String = PAIRS[p][1]
			var n := mini(int(need.get(a, 0)), int(need.get(b, 0))) if twice else maxi(int(need.get(a, 0)), int(need.get(b, 0)))
			n = mini(n, have)
			if n <= 0: continue
			take[p] = int(take.get(p, 0)) + n
			for r: String in [a, b]: if need.has(r): need[r] = maxi(0, int(need[r]) - n)
	for r: String in need: if int(need[r]) > 0: return r
	if not dry: for r: String in take: if int(take[r]) > 0: Game.remove_item(r, int(take[r]))
	return ""
