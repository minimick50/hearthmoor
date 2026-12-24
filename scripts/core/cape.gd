class_name LongCape
extends RefCounted
## One cape, for life. It starts as a collar, and Madame Selvedge sews a band on to it for every skill that is finished, in that skill's colour,
## in the order that they were finished in. By the last one it is down to the floor. Nobody ever has to choose which one to put on.

const ID := "cape_max"
const PRICE := 60000
const SHORT := {"def_melee": 9, "def_ranged": 9, "def_magic": 9, "prayer": 4}
const WHOLE := {"def_melee": 12, "def_ranged": 12, "def_magic": 12, "prayer": 5, "str": 4, "rstr": 2, "atk_melee": 4, "atk_ranged": 4, "atk_magic": 4}

## The skills that are in it, from the top down.
static func sewn() -> Array: return Game.flags.get("cape", [])
static func has(skill: String) -> bool: return skill in sewn()
static func whole() -> bool: return sewn().size() >= DB.SKILLS.size()
static func worn() -> bool: return Game.equip.has("cape") and Game.equip.cape.id == ID

## Finished, and not in it yet.
static func waiting() -> Array: return DB.SKILLS.filter(func(s: String) -> bool: return Game.lvl(s) >= DB.TOP and not has(s))

## Sews on as many as there are coins for. Returns how many.
static func sew() -> int:
	var n := 0
	for s: String in waiting():
		if not Game.remove_item("coins", PRICE): break
		add(s)
		n += 1
	if n > 0 and not Game.owns(ID): Game.give(ID)
	if n > 0: fit()
	return n

static func add(skill: String) -> void:
	if has(skill) or not skill in DB.SKILLS: return
	Game.flags["cape"] = sewn() + [skill]
	Game.note("cape", skill)
	if whole(): Game.note("cape", ID)

## What it does goes by how long it is.
static func fit() -> void:
	var f := clampf((sewn().size() - 1) / float(DB.SKILLS.size() - 1), 0.0, 1.0)
	var b := {}
	for k: String in WHOLE:
		var n := roundi(lerpf(float(SHORT.get(k, 0)), float(WHOLE[k]), f))
		if n != 0: b[k] = n
	DB.items[ID].equip["bonus"] = b
	Game.look["bands"] = letters()
	if Game.player != null and Game.player.model != null: Game.player.refresh_gear()

## The bands as letters, so that friends can be told what it looks like.
static func letters() -> String: return "".join(sewn().map(func(s: String) -> String: return char(97 + DB.SKILLS.find(s))))
static func read(v: Variant) -> String:
	var out := ""
	if v is String: for c: String in (v as String).left(DB.SKILLS.size()): if c.unicode_at(0) >= 97 and c.unicode_at(0) < 97 + DB.SKILLS.size() and not c in out: out += c
	return out

## Before version 6.6 there was a cape for each skill, and one for all of them. Each of the old ones is a band now, and nobody pays twice.
static func convert() -> void:
	var old := func(e: Variant) -> bool: return e is Dictionary and String(e.get("id", "")).begins_with("cape_")
	var places: Array = Game.inv + Game.bank + Game.equip.values()
	var all: bool = not Game.flags.has("cape") and places.any(func(e: Variant) -> bool: return e is Dictionary and e.get("id", "") == ID)
	for id: String in Game.found.keys(): if id.begins_with("cape_") and id != ID: Game.found.erase(id)
	if not all and not places.any(func(e: Variant) -> bool: return old.call(e) and e.id != ID) and not Game.remains.any(func(r: Array) -> bool: return String(r[0]).begins_with("cape_") and r[0] != ID): fit(); return
	var on := false
	var skills: Array = []
	var see := func(id: String) -> void: if id != ID and not id.substr(5) in skills: skills.append(id.substr(5))
	if old.call(Game.equip.get("cape")): see.call(Game.equip.cape.id); on = true; Game.equip.erase("cape")
	for i in Game.inv.size(): if old.call(Game.inv[i]): see.call(Game.inv[i].id); Game.inv[i] = null
	for i in range(Game.bank.size() - 1, -1, -1): if old.call(Game.bank[i]): see.call(Game.bank[i].id); Game.bank.remove_at(i)
	for r: Array in Game.remains.duplicate(): if String(r[0]).begins_with("cape_"): see.call(String(r[0])); Game.remains.erase(r)
	if all: skills = DB.SKILLS.duplicate()
	var l := sewn().duplicate()
	for s: String in skills: if s in DB.SKILLS and not s in l: l.append(s)
	if not l.is_empty(): Game.flags["cape"] = l
	if on: Game.equip["cape"] = {"id": ID, "qty": 1}
	else: Game.give(ID)
	fit()
