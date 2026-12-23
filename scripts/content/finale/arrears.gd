extends RefCounted
## The boundary stones, and what you owe while you are on the wrong side of them.
## Game.flags.rent is the open account: n (arrears), base (what you brought in), v (worth of the haul), worst (most notices), did (trades, as bits).
const Map := preload("map.gd")

const NOTICES := [100, 250, 450, 700, 1000]
const GAP := [110, 95, 85, 75, 60]
const CROWD := [1, 2, 2, 3, 3]
const WHO := [["c_bailiff"], ["c_hound", "c_hound"], ["c_repo"], ["c_wraith", "c_wraith"], ["c_auditor"]]
const WORDS := ["Your account is overdue. Somebody has been told.", "A second notice. It has a picture of a dog on it.", "A third notice. The word \"sofa\" is underlined.", "A fourth notice. It is cold to the touch.", "FINAL, it says. It has been stamped by something heavy."]
const LOCAL := ["bailiff", "sitting_tenant", "final_reminder", "arrears_hound", "debt_wraith", "repossessor", "iron_auditor"]

static var _safe := Vector2i.ZERO
static var _last := Vector2i.ZERO
static var _next := 0
static var _acc: Dictionary = {}
static var _panel: Panel
static var _text: Label

static func local(x: int, z: int) -> Vector2i: return Map.AT + Vector2i(x, z)

# ---------------------------------------------------------------- the line
## Where a stone is: 0 moved in by the bailiffs, 1 where the deed says, 2 a little further out.
static func stone(i: int) -> int: return int(Game.flags.get("stone_%d" % i, 0)) if i in Map.MOVED else 1
static func garden() -> bool: return stone(3) == 2 and Quest.done("straw")
static func gone() -> bool: return Quest.done("settle") and int(Game.flags.get("tally_end", 0)) == 1
## The sky over the Forfeit, before and after he has gone.
static var _grey: Array = []
static func weather() -> void:
	if _grey.is_empty(): _grey = (World.CLIMATES.forfeit as Array).duplicate()
	World.CLIMATES["forfeit"] = ["#6f96b8", "#c2c8c0", 34.0, 64.0, "#bcc8cc", 0.68, "#fff0d2", 0.90] if gone() else (["#626a80", "#a4a2a2", 28.0, 62.0, "#b4b4c0", 0.67, "#f6e6d2", 0.76] if Quest.done("settle") else _grey.duplicate())

static func by_the_deed() -> bool: return Map.MOVED.all(func(i: int) -> bool: return stone(i) == 1)

## How far east the safe ground goes, at a row of the plot.
static func line(z: int) -> float:
	var at := func(i: int) -> float: return float(Map.STONES[i][1 + stone(i)])
	for i in Map.STONES.size() - 1:
		var a: int = Map.STONES[i][0]
		var b: int = Map.STONES[i + 1][0]
		if z <= a: return at.call(i)
		if z <= b: return lerpf(at.call(i), at.call(i + 1), float(z - a) / (b - a))
	return at.call(Map.STONES.size() - 1)

static func inside(t: Vector2i) -> bool:
	var q := t - Map.AT
	return q.x >= 0 and q.y >= 0 and q.x < 128 and q.y < 112 and q.x > line(q.y)

## In the Counting House the account stays open, but the clock stops.
static func indoors(t: Vector2i) -> bool: return Game.world.map.zone_at(t).get("name", "") in ["The Counting House", "The Tallyman's Office", "The Long Table"]

# ---------------------------------------------------------------- the account
static func open() -> bool: return Game.flags.has("rent")
static func arrears() -> float: return float(Game.flags.rent.n) if open() else 0.0
static func notices() -> int:
	var k := 0
	for n: int in NOTICES: if arrears() >= n: k += 1
	return k

## Doses of a potion count as one thing, so that drinking does not look like finding.
static func _key(id: String) -> String: return id.left(id.length() - 2) if "_potion_" in id else id
static func _worth(k: String) -> int: return int(DB.items[k if DB.items.has(k) else k + "_3"].value)

static func _holding() -> Dictionary:
	var out := {}
	for e in Game.inv + Game.equip.values(): if e != null: out[_key(e.id)] = int(out.get(_key(e.id), 0)) + int(e.qty)
	return out

## What has been picked up since the line was crossed: {item: how many}.
static func haul() -> Dictionary:
	if not open(): return {}
	var base: Dictionary = Game.flags.rent.base
	var now := _holding()
	for k: String in base.keys():
		if int(now.get(k, 0)) < int(base[k]): base[k] = int(now.get(k, 0))
		if int(base[k]) <= 0: base.erase(k)
	var out := {}
	for k: String in now: if int(now[k]) > int(base.get(k, 0)): out[k] = int(now[k]) - int(base.get(k, 0))
	return out

static func value(h: Dictionary) -> int:
	var v := 0
	for k: String in h: v += _worth(k) * int(h[k])
	return v

static func started() -> void:
	_safe = Vector2i.ZERO
	_last = Vector2i.ZERO
	_next = Game.ticks + 60
	_show()
	_sharpen()

## Everything here hits a little more often with every notice.
static func _sharpen() -> void:
	for id: String in LOCAL:
		if not _acc.has(id): _acc[id] = int(DB.NPCS[id].acc)
		DB.NPCS[id]["acc"] = _acc[id] + 5 * notices()

static func tick() -> void:
	var p: Player = Game.player
	if p.dying: return
	var out := inside(p.tile)
	var within := indoors(p.tile)
	if (out or within) and not Quest.done("straw"):
		# Only somebody who has just walked over the line can be put back over it.
		if _safe == Vector2i.ZERO or maxi(absi(p.tile.x - _safe.x), absi(p.tile.y - _safe.y)) > 4: return
		p.teleport(_safe)
		Game.say("A hand takes hold of your collar and puts you back over the line. \"No account, no entry,\" says somebody, politely.", Color("#7f0000"))
		return
	if not out and not within:
		_safe = p.tile if Rect2i(Map.AT, Vector2i(128, 112)).has_point(p.tile) else Vector2i.ZERO
		if open(): settle()
		return
	if not open():
		Game.flags["rent"] = {"n": 0.0, "base": _holding(), "v": 0, "worst": 0, "did": 0, "told": 0}
		_next = Game.ticks + 40
		if out: Game.say("You step over the line. You owe him for the grass.", Color("#7f0000"))
	_last = p.tile
	var r: Dictionary = Game.flags.rent
	var before := int(r.get("told", 0))
	var v := value(haul())
	# Only what is new counts, so that dropping something and picking it up again changes nothing.
	var top := int(r.get("top", 0))
	if v > top: r.n = float(r.n) + (v - top) / 1000.0; r["top"] = v
	r.v = v
	if out and not at_refuge(): r.n = float(r.n) + (0.08 if Goals.claimed("forfeit", "hard") else 0.1)
	var k := notices()
	r.worst = maxi(int(r.worst), k)
	r["told"] = k
	if k < before: _sharpen()
	if k > before:
		Game.say("Notice %d of 5. %s" % [k, WORDS[k - 1]], Color("#a00000"))
		Sfx.play("bell", 0.5)
		if k == 3: Game.say("You cannot leave by magic with the account like this. You will have to walk.", Color("#a00000"))
		_sharpen()
	if at_refuge(): _calm()
	elif out and k > 0 and Game.ticks >= _next: _collect(k)
	_show()

static func at_refuge() -> bool:
	if not Goals.claimed("forfeit", "easy"): return false
	for q: Vector2i in Map.REFUGES: if maxi(absi(Game.player.tile.x - local(q.x, q.y).x), absi(Game.player.tile.y - local(q.x, q.y).y)) <= 1: return true
	return false

static func _calm() -> void:
	for n in Game.world.npcs: if n.target == Game.player: n.target = null; n.retreat = true
	Game.player.under_attack_by = null

static func collectors() -> Array:
	return Game.world.npcs.filter(func(n: Npc) -> bool: return n.id.begins_with("c_") and not n.dead)

static func _collect(k: int) -> void:
	var slow: bool = Game.equip.has("feet") and Game.equip.feet.id == "soft_slippers"
	_next = Game.ticks + int(GAP[k - 1]) * (2 if slow else 1)
	var free: int = CROWD[k - 1] - collectors().size()
	for id: String in WHO[k - 1]:
		if free <= 0: return
		free -= 1
		var t := near(Game.player.tile, 7, 10)
		if t == Vector2i.ZERO: return
		var n := Game.world._add_npc(id, t, 30)
		n.temp = true
		Game.world._wake()
		n.target = Game.player
		n.say(["There you are.", "About the account.", "Sign here, please.", "This won't take long."].pick_random())

## An open tile some way off that can be walked to.
static func near(c: Vector2i, lo: int, hi: int) -> Vector2i:
	for i in 40:
		var t := c + Vector2i(randi_range(-hi, hi), randi_range(-hi, hi))
		if maxi(absi(t.x - c.x), absi(t.y - c.y)) < lo or Game.world.is_blocked(t) or Game.world.is_blocked(t + Vector2i.ONE) or Game.world.is_blocked(t + Vector2i(1, 0)) or Game.world.is_blocked(t + Vector2i(0, 1)): continue
		var way := Game.world.find_path(t, c)
		if not way.is_empty() and way.back() == c and way.size() < hi * 3: return t
	return Vector2i.ZERO

static func _dismiss() -> void:
	for n in Game.world.npcs.duplicate(): if n.id.begins_with("c_"): Game.world.remove_npc(n)

static func _close() -> void:
	Game.flags.erase("rent")
	_dismiss()
	_sharpen()
	_show()

## Takes coins from the bag, then the bank, and returns how much is still missing.
static func pay(n: int) -> int:
	var k := mini(n, Game.count("coins"))
	if k > 0: Game.remove_item("coins", k)
	n -= k
	var i := Game.bank_index("coins")
	if n > 0 and i >= 0:
		k = mini(n, int(Game.bank[i].qty))
		Game.bank[i].qty = int(Game.bank[i].qty) - k
		if Game.bank[i].qty <= 0: Game.bank.remove_at(i)
		Game.bank_changed.emit()
		n -= k
	return n

static func rate() -> float: return 0.02 if by_the_deed() else 0.03

## Back over the line: a fee for every notice, and what is left is yours.
static func settle() -> void:
	var r: Dictionary = Game.flags.rent
	var h := haul()
	var v := value(h)
	var k: int = r.worst
	var fee := ceili(v * rate() * k)
	var trades := int(r.did)
	_close()
	Game.note("open", "forfeit_out")
	if v >= 10000: Game.note("open", "forfeit_bag")
	if v >= 150000: Game.note("open", "forfeit_fortune")
	if k >= 3: Game.note("open", "arrears_3")
	if k >= 5: Game.note("open", "arrears_5")
	if trades == 7: Game.note("open", "three_trades")
	if v <= 0 and k == 0: Game.say("You step back over the line. He writes something down, and crosses it out again."); return
	Game.say("Account closed. Your haul is worth %s coins, and the fee is %s." % [Ui.commas(v), Ui.commas(fee) if fee > 0 else "nothing at all"], Color("#7f0000"))
	Sfx.play("coins")
	var short := pay(fee)
	if short > 0:
		var ids: Array = h.keys()
		ids.sort_custom(func(a: String, b: String) -> bool: return _worth(a) > _worth(b))
		for id: String in ids:
			while short > 0 and Game.has(id) and id != "coins":
				Game.remove_item(id)
				short -= maxi(1, _worth(id))
		Game.say("You could not cover it, so he took the rest out of the haul.")
	if k >= 3 and v >= 3000 * k:
		Game.give("forfeit_crate", k - 2)
		Game.say("Somebody has left %s by the line, marked PAID. He is very annoyed, and very fair." % ("a crate" if k == 3 else "%d crates" % (k - 2)), Color("#7f0000"))

# ---------------------------------------------------------------- things that happen in there
static func noted(kind: String, what: String) -> void:
	if not open(): return
	if kind == "teleport":
		if notices() > 2 and _last != Vector2i.ZERO:
			var back := _last
			Game.player.teleport(back)
			Game.say("Half way there, something takes hold of your collar. \"You cannot leave with the account open.\"", Color("#a00000"))
		return
	var bit: int = {"chop": 1, "mine": 2, "harvest": 4}.get(kind, 0)
	if bit > 0: Game.flags.rent.did = int(Game.flags.rent.did) | bit
	if (bit > 0 or kind == "fish") and notices() > 0 and randf() < notices() * 0.1 and Game.can_hold(what):
		Game.add_item(what)
		Game.say("You find a second one behind it. It has been put on your account.")

## Better odds on rare things: with every notice, and with a ring of fortune anywhere.
static func luck(n: Npc) -> void:
	var k := 0.0
	if open() and (n.id in LOCAL or n.id.begins_with("tally")): k += 0.08 * notices()
	if Game.equip.has("ring") and Game.equip.ring.id == "ring_fortune": k += 0.1
	if k > 0.0: rare(n, k)

static func rare(n: Npc, k: float) -> void:
	for d: Array in n.def.get("rare", []):
		if randf() * float(d[1]) >= k: continue
		Game.world.drop_item(d[0], 1, n.center_tile())
		Game.say("Something rare: %s. Kills so far: %d." % [DB.item_name(d[0]).to_lower(), int(Game.kills.get(n.id, 1))], Color("#7f0000"))
		Game.note("rare", d[0])
		Sfx.jingle("rare_drop")

# ---------------------------------------------------------------- death
static func slots() -> int: return 0 if not Game.has("carpet_bag") else (10 if Goals.claimed("forfeit", "medium") else 6)

## He keeps the haul, apart from what is in the carpet bag. Your own things wait in Bettany's back room.
static func death() -> void:
	var p: Player = Game.player
	var h := haul()
	var keep := slots()
	var lost := 0
	var ids: Array = h.keys()
	ids.sort_custom(func(a: String, b: String) -> bool: return _worth(a) * (int(h[a]) if DB.stackable(a) else 1) > _worth(b) * (int(h[b]) if DB.stackable(b) else 1))
	for k: String in ids:
		var id: String = k
		for i in Game.INV_SIZE: if Game.inv[i] != null and _key(Game.inv[i].id) == k: id = Game.inv[i].id
		if DB.items[id].get("untradeable", false): continue
		var n := int(h[k])
		if keep > 0:
			if DB.stackable(id): keep -= 1; continue
			var safe := mini(keep, n)
			keep -= safe
			n -= safe
		n = mini(n, Game.count(id))
		if n > 0: Game.remove_item(id, n); lost += n * int(DB.items[id].value)
	var mine: Array = []
	for i in Game.INV_SIZE: if Game.inv[i] != null: mine.append(Game.inv[i]); Game.inv[i] = null
	for s: String in Game.equip.keys(): mine.append(Game.equip[s])
	Game.equip.clear()
	mine.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(DB.items[a.id].value) > int(DB.items[b.id].value))
	var most := 4 if p.kept_extra else 3
	var room: Array = Game.flags.get("pawn", [])
	for e: Dictionary in mine:
		# What was safe in the carpet bag, and what cannot be sold, stays with you.
		if DB.items[e.id].get("untradeable", false) or int(h.get(_key(e.id), 0)) > 0: Game.give(e.id, int(e.qty)); continue
		if most > 0:
			most -= 1
			Game.give(e.id, 1)
			e.qty = int(e.qty) - 1
			if e.qty <= 0: continue
		room.append({"id": e.id, "qty": int(e.qty)})
	if not room.is_empty(): Game.flags["pawn"] = room
	_close()
	wake(local(12, 40))
	Game.say("You wake up on Bettany's floor. He has kept %s coins' worth of the haul.%s" % [Ui.commas(lost), " Your own things are in her back room." if not room.is_empty() else ""], Color("#7f0000"))

static func pawn_price() -> int:
	var v := 0
	for e: Dictionary in Game.flags.get("pawn", []): v += int(DB.items[e.id].value) * int(e.qty)
	return ceili(v * 0.05)

## Puts the player back on their feet somewhere.
static func wake(t: Vector2i) -> void:
	var p: Player = Game.player
	Game.autocast = ""
	Game.hp = Game.max_hp()
	Game.prayer_points = Game.lvl("prayer")
	Game.energy = 100.0
	for s: String in DB.SKILLS: Game.boosts[s] = 0
	p.dying = false
	p.under_attack_by = null
	p.model.shot = ""
	Hazard.clear()
	Game.hud.fade()
	p.teleport(t)
	Game.equip_changed.emit()
	Game.inv_changed.emit()
	Game.stats_changed.emit()

# ---------------------------------------------------------------- on the screen
static func _show() -> void:
	if DisplayServer.get_name() == "headless" or Game.hud == null or Game.hud.root == null: return
	if not is_instance_valid(_panel):
		_panel = Ui.panel(Game.hud.root, Rect2(8, 34, 196, 82), "parchment")
		_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_text = Ui.label(_panel, "", Vector2(12, 7), Color("#3a1a12"), 17, 176)
	_panel.visible = open() and not Scene.playing
	if not _panel.visible: return
	var k := notices()
	_text.text = "Arrears: %d%s\nNotices: %d of 5\nHaul: %s" % [int(arrears()), " / %d" % NOTICES[k] if k < 5 else "", k, Ui.commas(int(Game.flags.rent.v))]
	_text.add_theme_color_override("font_color", Ui.ink([Color("#3a2a1a"), Color("#5a3a12"), Color("#8a4a10"), Color("#a83a10"), Color("#b02010"), Color("#c00000")][k]))
