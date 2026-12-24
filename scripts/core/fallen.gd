class_name Fallen
extends RefCounted
## What happens to somebody who runs out of Health. They wake up by the Hearth in everything they had on. Their satchel stays where it fell,
## buckled, for a quarter of an hour. After that somebody kind hands it in at the bank, and the bank takes a little for the string.
## Nothing is ever lost. It is kept in Game.flags.fallen: {x, z, until, items: [[id, how many], ...]}.

const WAIT := 900.0
const STRING := 0.05

static func row() -> Dictionary: return Game.flags.get("fallen", {})
static func object() -> WorldObject:
	for o: WorldObject in Game.world.objects: if o.id == "my_satchel": return o
	return null

## Leaves the satchel on this tile. What cannot be sold stays with whoever it belongs to, and so does all of it under a Keeper's Vow.
static func drop(t: Vector2i, vow: bool) -> void:
	hand_in()
	if vow: Game.say("You wake up by the Hearth, with your satchel under your head. The vow held."); return
	var items: Array = []
	for i in Game.INV_SIZE:
		var s: Variant = Game.inv[i]
		if s == null or DB.items[s.id].get("untradeable", false): continue
		items.append([s.id, int(s.qty)])
		Game.inv[i] = null
	if items.is_empty(): Game.say("You wake up by the Hearth, in everything you had on. There wasn't much in your satchel."); return
	Game.flags["fallen"] = {"x": t.x, "z": t.y, "until": Game.clock + WAIT, "items": items}
	Game.inv_changed.emit()
	# Nobody can walk back to the bottom of the sea.
	if Game.world.map.g(t.x, t.y) in MapData.NO_WALK: Game.say("You wake up by the Hearth, in everything you had on."); hand_in(); return
	show()
	Game.say("You wake up by the Hearth, in everything you had on. Your satchel is where you fell. If you don't fetch it in %d minutes, somebody kind will hand it in at Left Luggage." % int(WAIT / 60.0))

## Puts it back in the world, after a death or when the game starts.
static func show() -> void:
	var o := object()
	if o != null: Game.world.remove_object(o)
	if row().is_empty(): return
	Game.world._add_object({"id": "my_satchel", "x": int(row().x), "z": int(row().z), "rot": 0})

static func pick_up() -> void:
	var left: Array = []
	for q: Array in row().get("items", []):
		var over := Game.add_item(q[0], int(q[1]))
		if over > 0: left.append([q[0], over])
	Sfx.play("pickup")
	Game.player.model.play("bend", 0.7)
	if left.is_empty(): _done(); Game.say("You buckle it back on. It's all there."); return
	Game.flags.fallen.items = left
	Game.no_room("That's all you can carry. The rest will wait.")

## Somebody kind takes it to the bank.
static func hand_in() -> void:
	if row().is_empty(): return
	var worth := 0
	for q: Array in row().items:
		Game.bank_add(q[0], int(q[1]))
		if q[0] != "coins": worth += DB.worth(q[0]) * int(q[1])
	var fee := mini(ceili(worth * STRING), Game.owned("coins"))
	if fee > 0: Game.take("coins", fee)
	_done()
	Game.say("Somebody kind has handed your satchel in at Left Luggage. %s" % ("Left Luggage has charged you %s coins, for string." % Ui.commas(fee) if fee > 0 else "They wouldn't take anything for it."), Color("#2050a0"))

static func _done() -> void:
	Game.flags.erase("fallen")
	var o := object()
	if o != null: Game.world.remove_object(o)

static func tick() -> void:
	if Game.ticks % 10 == 0 and not row().is_empty() and Game.clock > float(row().until): hand_in()
