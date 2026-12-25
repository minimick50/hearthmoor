class_name Beasts
extends RefCounted
## The monster book. Every creature that can be fought has a page, and the page fills in as more of them are beaten.
## Kills have always been counted (Game.kills), so an old save has most of its book already.

const RANKS := ["Not met", "Met", "Known", "Understood"]
const NEEDS := [10, 40, 150]
const BOSS_NEEDS := [1, 10, 40]
## Slayer XP for each new rank, for every Hitpoint that the creature has.
const PAY := [4.0, 12.0, 40.0]
## What a rank adds to the damage done to that creature.
const EDGE := [1.0, 1.0, 1.02, 1.05]
## Presents for ranks in all, added up over the whole book: [ranks, item, how many].
const GIFTS := [[10, "advice_1", 2], [30, "advice_1", 5], [60, "bk_notes", 1], [100, "advice_2", 3], [160, "bk_beasts", 1], [240, "advice_2", 8], [340, "bk_beasts_gilt", 1]]
const TABLES := {"@gems": ["uncut_sapphire", "An uncut gem"], "@herbs": ["grimy_mossleaf", "A herb"], "@seeds": ["potato_seed", "Seeds"]}

static var _pages: Dictionary = {}
static var _page_of: Dictionary = {}

## name: {ids, level, boss, hidden}. Creatures with the same name share a page.
static func pages() -> Dictionary:
	if _pages.is_empty():
		for id: String in DB.NPCS:
			var d: Dictionary = DB.NPCS[id]
			if not d.has("hp") or int(d.hp) <= 0: continue
			if not _pages.has(d.name): _pages[d.name] = {"name": d.name, "ids": [], "level": int(d.level), "boss": false, "hidden": true, "main": id}
			var g: Dictionary = _pages[d.name]
			g.ids.append(id)
			g.boss = g.boss or d.get("boss", false)
			g.hidden = g.hidden and d.get("called", false)
			if not d.get("drops", []).is_empty() and DB.NPCS[g.main].get("drops", []).is_empty(): g.main = id
			_page_of[id] = d.name
	return _pages

static func page(id: String) -> Dictionary: return pages().get(_page_of.get(id, ""), {})
static func kills(g: Dictionary) -> int:
	var n := 0
	for i: String in g.ids: n += int(Game.kills.get(i, 0))
	return n
static func needs(g: Dictionary) -> Array: return BOSS_NEEDS if g.boss else NEEDS
static func rank(g: Dictionary) -> int:
	if g.is_empty(): return 0
	var n := kills(g)
	var r := 0
	for q: int in needs(g): if n >= q: r += 1
	return r

static func edge(id: String) -> float: return EDGE[rank(page(id))]

## Pages in order of level. What only appears when it is called is left out until it has been beaten.
static func list() -> Array:
	var l: Array = pages().values().filter(func(g: Dictionary) -> bool: return not g.hidden or kills(g) > 0)
	l.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.level < b.level if a.level != b.level else a.name < b.name)
	return l
static func total() -> int:
	var n := 0
	for g: Dictionary in pages().values(): n += rank(g)
	return n

## Pays for every rank that has been reached and not been paid for. Returns the XP.
static func settle(only := {}) -> int:
	var paid: Dictionary = Game.flags.get("beasts", {})
	var sum := 0.0
	for g: Dictionary in ([only] if not only.is_empty() else pages().values()):
		var r := rank(g)
		var was := int(paid.get(g.name, 0))
		if r <= was: continue
		for k in range(was, r): sum += PAY[k] * int(DB.NPCS[g.main].hp)
		paid[g.name] = r
		if not only.is_empty(): Game.say(["", "A new page in your monster book: %s. It shows what you can win.", "Your monster book: %s, known. You do 2%% more damage from now on, and the page has the odds of everything.", "Your monster book: %s, understood. You do 5%% more damage from now on."][r] % g.name, Color("#7f0000"))
	if sum <= 0.0: return 0
	Game.flags["beasts"] = paid
	Game.add_xp("slayer", sum)
	Game.note("page")
	var had := int(Game.flags.get("beast_gifts", 0))
	while had < GIFTS.size() and total() >= int(GIFTS[had][0]):
		Game.give(GIFTS[had][1], GIFTS[had][2])
		Game.say("%d ranks in the monster book. Captain Rhea sends you a present: %s." % [GIFTS[had][0], Count.thing(GIFTS[had][1])], Color("#7f0000"))
		had += 1
	Game.flags["beast_gifts"] = had
	return int(sum)

## Slayer XP for one creature that was asked for. Hitpoints alone would take a lifetime.
static func slayer_xp(hp: int) -> float: return hp * (3.0 + Game.lvl("slayer") * 0.06)

static func weakness(d: Dictionary) -> String:
	var out: Array = []
	if d.has("element"): out.append("%s spells" % d.element)
	var g: Dictionary = d.get("guard", {})
	for k: String in g: if float(g[k]) < 0.9: out.append({"melee": "blades", "ranged": "arrows", "magic": "magic"}[k])
	return " and ".join(out) if not out.is_empty() else "nothing in particular"
static func strength(d: Dictionary) -> String:
	var g: Dictionary = d.get("guard", {})
	var out: Array = g.keys().filter(func(k: String) -> bool: return float(g[k]) > 1.15).map(func(k: String) -> String: return {"melee": "blades", "ranged": "arrows", "magic": "magic"}[k])
	return " and ".join(out)

## Everything it can leave behind: [item, words, how often].
static func loot(d: Dictionary) -> Array:
	var out: Array = []
	for a: Array in d.get("always", []): out.append([a[0], _amount(a), "always"])
	for r: Array in d.get("rare", []): out.append([r[0], DB.item_name(r[0]), "1 in %s" % Ui.commas(int(r[1]))])
	var sum := 0.0
	for q: Array in d.get("drops", []): sum += float(q[3])
	# A few creatures of the sea roll for each thing by itself, with a chance of one or less.
	var apart: bool = d.get("drops", []).all(func(q: Array) -> bool: return float(q[3]) <= 1.0)
	var l: Array = d.get("drops", []).duplicate()
	l.sort_custom(func(a: Array, b: Array) -> bool: return float(a[3]) < float(b[3]))
	for q: Array in l:
		if q[0] == "nothing": continue
		var odds := (1.0 if apart else sum) / maxf(0.001, float(q[3]))
		var often := "always" if odds <= 1.01 else "1 in %s" % (str(roundi(odds)) if odds >= 9.5 or absf(odds - roundf(odds)) < 0.05 else "%.1f" % odds)
		if TABLES.has(q[0]): out.append([TABLES[q[0]][0], TABLES[q[0]][1], often])
		elif DB.items.has(q[0]): out.append([q[0], _amount(q), often])
	return out
static func _amount(q: Array) -> String: return DB.item_name(q[0]) + ("" if int(q[2]) <= 1 else (" (%d)" % int(q[1]) if int(q[1]) == int(q[2]) else " (%d to %d)" % [int(q[1]), int(q[2])]))
