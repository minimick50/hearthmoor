class_name Exchange
extends RefCounted
## A single-player stand-in for a player market. Offers fill over time, faster when the price is generous.
## Each kind of item can only be bought in limited numbers every four hours, and sellers pay a small tax.
## Offer: {buy, id, qty, price, done, gold, items}

## Hours before a buying limit starts again, and the share of a sale that is kept as tax.
const LIMIT_HOURS := 4.0
const TAX := 0.02

static func guide_price(id: String) -> int:
	return maxi(1, int(round(int(DB.items[id].value) * 1.1 * _drift(id))))

## What buyers offer for it. The same as the asking price, except for things that cost much less to make.
static func sell_price(id: String) -> int:
	return maxi(1, int(round(DB.worth(id) * 1.1 * _drift(id))))

## Prices move a little each hour of play.
static func _drift(id: String) -> float: return 1.0 + sin(float(hash(id) % 1000) + int(Game.clock / 3600.0) * 0.7) * 0.06

static func tradeable(id: String) -> bool: return id != "coins" and not DB.items[id].get("untradeable", false)

## How many of an item can be bought every four hours. Dear things are scarce.
static func limit(id: String) -> int:
	var v := int(DB.items[id].value)
	if v <= 12: return 10000
	if v <= 60: return 3000
	if v <= 300: return 800
	if v <= 1500: return 150
	if v <= 8000: return 30
	return 6

static func bought(id: String) -> int:
	var b: Array = Game.bought.get(id, [0, 0.0])
	return 0 if Game.clock - float(b[1]) > LIMIT_HOURS * 3600.0 else int(b[0])

static func tax(gold: int) -> int: return int(gold * TAX)

static func place(slot: int, buy: bool, id: String, qty: int, price: int) -> bool:
	if Game.offers[slot] != null or qty <= 0 or price <= 0 or not tradeable(id): return false
	if buy:
		if not Game.remove_item("coins", qty * price): Game.say("You don't have enough coins."); return false
	elif not Game.remove_item(id, qty): Game.say("You don't have that many to sell."); return false
	Game.offers[slot] = {"buy": buy, "id": id, "qty": qty, "price": price, "done": 0, "gold": 0, "items": 0}
	Sfx.play("coins", 0.7)
	Game.offers_changed.emit()
	return true

static func tick() -> void:
	if Game.ticks % 3 == 0: for o in Game.offers: if o != null: _step(o, true)

## One chance for an offer to move on. Big orders take many steps.
static func _step(o: Dictionary, tell: bool) -> void:
	if int(o.done) >= int(o.qty): return
	var g := float(guide_price(o.id) if o.buy else sell_price(o.id))
	var good := (float(o.price) / g) if o.buy else (g / float(o.price))
	if good < 0.96 or randf() > clampf(0.25 + (good - 1.0) * 5.0, 0.03, 0.9): return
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
		o.gold += gold - tax(gold)
	if tell:
		Game.offers_changed.emit()
		if int(o.done) >= int(o.qty):
			Game.say("Exchange: finished %s %d x %s." % ["buying" if o.buy else "selling", o.qty, DB.item_name(o.id)], Color("#005f00"))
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
			Game.say("%s x %s went to your bank." % [Ui.commas(int(o["items"])), DB.item_name(o.id).to_lower()])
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
