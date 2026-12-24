class_name Exchange
extends RefCounted
## The Pegboard. You write on a note what you want or what you have, hang it on one of four pegs, and somebody comes along. Sooner, if the price is kind.
## There is only so much of anything about between one sunrise and the next, and the clerk keeps one coin in fifty, for pegs.
## Offer: {buy, id, qty, price, done, gold, items}

const PEGS := 0.02

static func guide_price(id: String) -> int:
	return maxi(1, int(round(int(DB.items[id].value) * 1.1 * _drift(id))))

## What buyers offer for it. The same as the asking price, except for things that cost much less to make.
static func sell_price(id: String) -> int:
	return maxi(1, int(round(DB.worth(id) * 1.1 * _drift(id))))

## Prices move a little each hour of play.
static func _drift(id: String) -> float: return 1.0 + sin(float(hash(id) % 1000) + int(Game.clock / 3600.0) * 0.7) * 0.06

static func tradeable(id: String) -> bool: return id != "coins" and not DB.items[id].get("untradeable", false)

## How many of a thing there are to be had in a day. Dear things are scarce.
static func limit(id: String) -> int:
	var v := int(DB.items[id].value)
	if v <= 12: return 2000
	if v <= 60: return 600
	if v <= 300: return 160
	if v <= 1500: return 30
	if v <= 8000: return 6
	return 2

static func bought(id: String) -> int:
	var b: Array = Game.bought.get(id, [0, 0.0])
	return 0 if _day(float(b[1])) != _day(Game.clock) else int(b[0])
## Which day it is. A new one starts when the sun comes up.
static func _day(clock: float) -> int: return int(Hours.BEGIN + clock / Hours.LONG)

static func pegs(gold: int) -> int: return int(gold * PEGS)

static func place(slot: int, buy: bool, id: String, qty: int, price: int) -> bool:
	if slot < 0 or Game.offers[slot] != null or qty <= 0 or price <= 0 or not tradeable(id): return false
	if buy:
		if not Game.take("coins", qty * price): Game.say("You don't have enough coins."); return false
	elif not Game.take(id, qty): Game.say("You don't have that many to sell."); return false
	Game.offers[slot] = {"buy": buy, "id": id, "qty": qty, "price": price, "done": 0, "gold": 0, "items": 0}
	Sfx.play("coins", 0.7)
	Game.offers_changed.emit()
	return true

static func tick() -> void:
	if Game.ticks % 3 == 0: for o in Game.offers: if o != null: _step(o, true)

## How likely an offer is to move on each time it is looked at. Nobody takes one that is far from the guide price.
static func chance(id: String, buy: bool, price: int) -> float:
	var g := float(guide_price(id) if buy else sell_price(id))
	var good := (float(price) / g) if buy else (g / float(maxi(1, price)))
	return 0.0 if good < 0.96 else clampf(0.25 + (good - 1.0) * 5.0, 0.03, 0.9)

static func speed(id: String, buy: bool, price: int) -> String:
	var c := chance(id, buy, price)
	if c <= 0.0: return "Nobody will %s at that price." % ("sell" if buy else "buy")
	return "That should be slow." if c < 0.15 else ("That should go steadily." if c < 0.45 else "That should be quick.")

# ---------------------------------------------------------------- finding things
const KINDS := ["All", "Weapons", "Armour", "Motes", "Food", "Draughts", "Seeds", "Materials", "Other"]
## Other words that people use for things.
const ALSO := {"armor": "armour", "helmet": "helm", "necklace": "amulet", "jewelry": "jewellery", "xbow": "crossbow", "breastplate": "platebody", "kiteshield": "shield", "runes": "motes", "potions": "draughts"}
## What is known about each item for searching: {id: [name, words in the name, other words for it, kind, what to sort it by]}.
static var _known: Dictionary = {}
static var _words: Dictionary = {}

static func _plain(t: String) -> String:
	var out := ""
	for c in t.to_lower():
		if c == "'": continue
		out += c if (c >= "a" and c <= "z") or (c >= "0" and c <= "9") else " "
	return out

static func _learn() -> void:
	if not _known.is_empty(): return
	var used := {}
	var cooked := {}
	for r in DB.recipes:
		for i: String in r["in"]: used[i] = true; if r.skill == "cooking": cooked[i] = true
		used[r.out] = true
		if r.skill == "cooking": cooked[r.out] = true
	for id: String in DB.items:
		if not tradeable(id): continue
		var it: Dictionary = DB.items[id]
		var model := String(it.get("model", ""))
		var more: Array = Array(_plain(model).split(" ", false)) + Array(_plain(id).split(" ", false))
		var k := "Other"
		if it.has("equip"):
			k = "Weapons" if it.equip.slot in ["weapon", "ammo"] else "Armour"
			more.append(it.equip.slot)
			for s: String in it.equip.req: more.append(s)
			if it.equip.slot in ["neck", "ring"]: more.append("jewellery")
		elif id == "cannonball": k = "Weapons"
		elif id.ends_with("_rune") or id.ends_with("essence"): k = "Motes"
		elif it.has("potion") or model == "herb" or id.ends_with("_unf") or id.begins_with("vial") or id.ends_with("_drops"): k = "Draughts"
		elif id.ends_with("_seed") or model == "seeds" and ["_pip", "_stone", "_acorn", "_cutting"].any(func(e: String) -> bool: return id.ends_with(e)): k = "Seeds"
		elif it.has("heal") or id.begins_with("raw_") or cooked.has(id): k = "Food"
		elif used.has(id) or model in ["hide", "bone", "bigbone"]: k = "Materials"
		if model in ["gem", "uncut"]: more.append_array(["gem", "jewel"])
		more.append(k.to_lower())
		var words := Array(_plain(it.name).split(" ", false))
		# In alphabetical order, a full potion comes before one with less in it.
		var name := " ".join(words)
		var by := name
		if it.has("dose"): by = by.left(-1) + str(9 - int(it.dose))
		_known[id] = [name, words, more, k, by]
		for q: String in words + more: if q.length() > 2: _words[q] = true

static func kind(id: String) -> String: _learn(); return _known[id][3] if _known.has(id) else "Other"

## How well one typed word fits an item: 0 is a whole word of its name, and -1 is not at all.
static func _fit(w: String, row: Array) -> int:
	var best := 99
	for q: String in row[1]:
		if q == w: return 0
		if q.begins_with(w): best = mini(best, 1)
		elif w.length() > 1 and q.contains(w): best = mini(best, 3)
	if best == 99 and w.length() > 2: for q: String in row[2]: if q.begins_with(w): best = 6
	return -1 if best == 99 else best

static func _word(w: String, row: Array) -> int:
	var n := _fit(w, row)
	if n < 0 and ALSO.has(w): n = _fit(ALSO[w], row)
	if n < 0 and w.length() > 3 and w.ends_with("s"): n = _word(w.left(-1), row)
	return n

## How many letters have to be changed, added, taken out or swapped to make one word into the other.
static func _apart(a: String, b: String) -> int:
	var before: Array = []
	var last: Array = range(b.length() + 1)
	for i in range(1, a.length() + 1):
		var now: Array = [i]
		for j in range(1, b.length() + 1):
			var n: int = mini(mini(now[j - 1], last[j]) + 1, last[j - 1] + (0 if a[i - 1] == b[j - 1] else 1))
			if i > 1 and j > 1 and a[i - 1] == b[j - 2] and a[i - 2] == b[j - 1]: n = mini(n, before[j - 2] + 1)
			now.append(n)
		before = last
		last = now
	return last[-1]

static func _match(words: Array, of_kind: String, pool: Array) -> Array:
	var got: Array = []
	var asked := " ".join(words)
	for id: String in pool:
		var row: Array = _known[id]
		if of_kind != "All" and row[3] != of_kind: continue
		var total := 0
		for w: String in words:
			var n := _word(w, row)
			if n < 0: total = -1; break
			total += n * 2
		if total >= 0: got.append([total - (1 if words.size() > 0 and String(row[0]).begins_with(asked) else 0), row[4], id])
	return got

## Everything that fits: {ids, meant}. The words can be in any order, and only part of each is needed.
## When nothing fits, words that look misspelled are read as the nearest real one, and meant says what that made.
static func search(text: String, of_kind := "All", buy := true) -> Dictionary:
	_learn()
	var pool: Array = _known.keys()
	if not buy:
		var mine := {}
		for s: Variant in Game.inv + Game.bank: if s != null and int(s.qty) > 0 and _known.has(s.id): mine[s.id] = true
		pool = mine.keys()
	var words := Array(_plain(text).split(" ", false))
	var got := _match(words, of_kind, pool)
	var meant := ""
	if got.is_empty() and not words.is_empty() and _match(words, "All", _known.keys()).is_empty():
		var tried: Array = []
		for w: String in words:
			var best := w
			var by := 1 if w.length() < 5 else 2
			if w.length() > 2 and _match([w], "All", _known.keys()).is_empty():
				for q: String in _words:
					if absi(q.length() - w.length()) > by: continue
					var d := _apart(w, q)
					if d < by or (d == by and best == w): by = d; best = q
			tried.append(best)
		if tried != words: got = _match(tried, of_kind, pool)
		if not got.is_empty(): meant = " ".join(tried)
	got.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0] if a[0] != b[0] else String(a[1]).naturalnocasecmp_to(b[1]) < 0)
	return {"ids": got.map(func(g: Array) -> String: return g[2]), "meant": meant}

## A typed number. "2k" is two thousand, and "1.5m" is a million and a half.
static func number(t: String) -> int:
	var s := t.to_lower().replace(",", "").replace(" ", "")
	var by := 1.0
	if s.ends_with("k"): by = 1000.0
	elif s.ends_with("m"): by = 1000000.0
	return clampi(int(s.trim_suffix("k").trim_suffix("m").to_float() * by), 0, 1000000000)

## One chance for an offer to move on. Big orders take many steps.
static func _step(o: Dictionary, tell: bool) -> void:
	if int(o.done) >= int(o.qty): return
	var g := float(guide_price(o.id) if o.buy else sell_price(o.id))
	if randf() >= chance(o.id, o.buy, int(o.price)): return
	var n := mini(int(o.qty) - int(o.done), maxi(1, int(randf_range(0.2, 0.6) * minf(float(o.qty), limit(o.id) / 12.0 + 1.0))))
	if o.buy:
		n = mini(n, limit(o.id) - bought(o.id))
		if n <= 0: return
		var b: Array = Game.bought.get(o.id, [0, 0.0])
		Game.bought[o.id] = [bought(o.id) + n, Game.clock if bought(o.id) == 0 else b[1]]
	o.done += n
	if o.buy:
		o.items += n
		o.gold += n * maxi(0, int(o.price) - int(minf(g, o.price)))
	else:
		var gold := n * maxi(int(o.price), int(g * 0.98) if o.price < g else int(o.price))
		o.gold += gold - pegs(gold)
	if tell:
		Game.offers_changed.emit()
		if int(o.done) >= int(o.qty):
			Game.say("Somebody took your note down from the Pegboard. You've finished %s %s." % ["buying" if o.buy else "selling", Count.items(o.id, int(o.qty))], Color("#005f00"))
			Sfx.play("coins", 0.5)

## Offers keep going while the game is closed.
static func catch_up(secs: float) -> void:
	for k in mini(600, int(secs / 1.8)): for o in Game.offers: if o != null: _step(o, false)

static func collect(slot: int) -> void:
	var o = Game.offers[slot]
	if o == null: return
	if int(o.gold) > 0: Game.give("coins", o.gold); o.gold = 0
	if int(o["items"]) > 0:
		if Game.can_hold(o.id, int(o["items"])): Game.give(o.id, int(o["items"]))
		else:
			Game.bank_add(o.id, int(o["items"]))
			Game.say("To Left Luggage: %s." % Count.items(o.id, int(o["items"])))
		o["items"] = 0
		if o.buy: Game.event("trade"); Game.note("buy", o.id)
	if int(o.done) >= int(o.qty): Game.offers[slot] = null
	Game.offers_changed.emit()

static func cancel(slot: int) -> void:
	var o = Game.offers[slot]
	if o == null: return
	var left := int(o.qty) - int(o.done)
	if o.buy: o.gold += left * int(o.price)
	elif left > 0: o["items"] += left
	o.done = o.qty
	collect(slot)
