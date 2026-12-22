class_name Sailing
extends RefCounted
## Sailing: owning a boat, port tasks, charting, salvage, races and the shipyard. The boat itself moves in world/boat.gd.

const GOODS := ["candles", "salted fish", "lamp oil", "clay pipes", "letters", "seed grain", "wine", "blankets", "roof slates", "honey", "tea", "books", "rope", "medicine"]
const REFRESH := 600.0

static func fresh() -> Dictionary: return {"hull": 0, "sail": 1, "hook": 0, "port": "saltwhistle", "jobs": [], "chart": [], "offers": {}, "medals": {}}
static func owned() -> bool: return int(Game.boat.hull) > 0
static func hull() -> Dictionary: return Sea.HULLS[maxi(1, int(Game.boat.hull))]
static func speed() -> float: return (float(hull().speed) + float(Sea.SAILS[int(Game.boat.sail)].speed)) * Knacks.more("sailing")
static func land(port: String) -> Vector2i: return Vector2i(Sea.PORTS[port].land[0], Sea.PORTS[port].land[1])
static func berth(port: String) -> Vector2i: return Vector2i(Sea.PORTS[port].berth[0], Sea.PORTS[port].berth[1])

# ---------------------------------------------------------------- boarding and docking
static func board(port := "") -> void:
	if Game.aboard: return
	if not owned(): Game.say("You don't own a boat yet. Talk to Merrin the shipwright at Saltwhistle Docks."); return
	if port != "" and port != Game.boat.port:
		Game.hud.choose("Your boat is at %s. Have it brought here for 250 coins?" % Sea.PORTS[Game.boat.port].name, ["Yes, please.", "No, thanks."], func(i: int) -> void:
			if i != 0: return
			if not Game.boat.jobs.is_empty(): Game.say("Not with cargo aboard. Deliver or drop your port tasks first."); return
			if not Game.remove_item("coins", 250): Game.say("You need 250 coins for that."); return
			Game.boat.port = port
			Game.world.boat.moor()
			Game.say("A crew sails your boat round to %s." % Sea.PORTS[port].name))
		return
	var p: Player = Game.player
	p.stop()
	Game.aboard = true
	Game.world.boat.launch()
	Game.world.boat.carry()
	Sfx.play("bell")
	Game.say("You climb aboard. Click the water to set a course.")
	Game.world.region_check()

static func dock(port: String) -> void:
	if not Game.aboard: return
	Game.player.stop()
	Game.boat.port = port
	Game.aboard = false
	Game.world.boat.moor()
	Game.player.place(land(port))
	Game.world.region_check()
	Sfx.play("bell")
	Game.say("You tie up at %s." % Sea.PORTS[port].name)
	for j: Dictionary in Game.boat.jobs: if j.to == port: Game.say("You have cargo for this port. Hand it in at the task board.", Color("#000080")); break

## Used when the player teleports or dies at sea: the crew takes the boat back to the last port.
static func leave() -> void:
	if not Game.aboard: return
	Game.aboard = false
	Game.world.boat.moor()

static func near_port(reach := 9.0) -> String:
	for q: String in Sea.PORTS: if Vector2(berth(q)).distance_to(Vector2(Game.world.boat.tile)) <= reach: return q
	return ""

# ---------------------------------------------------------------- steering
static func locked(t: Vector2i) -> bool:
	var z := Sea.zone(t.x, t.y)
	if Game.lvl("sailing") >= int(z[1]): return false
	Game.say("You need a Sailing level of %d to enter the %s." % [z[1], z[0]])
	return true

static func sail_to(t: Vector2i) -> void:
	Game.player.stop()
	locked(t)
	Game.world.boat.course(t)

static func interact(e: Entity, opt: String, slot := -1) -> void:
	var b: Boat = Game.world.boat
	Game.player.stop()
	if slot < 0 and Packs.sea_act(e, opt): return
	if slot >= 0 or not e is WorldObject or not (e.id == "mooring" or e.def.get("sea", false)): Game.say("You can't reach that from the boat."); return
	if locked(e.tile): return
	if e.id == "mooring":
		b.course(berth(e.data.port), 1.5, func() -> void: dock(e.data.port))
		return
	b.course(e.tile, 5.5 if e.id.begins_with("wreck_") else 4.0, func() -> void:
		if is_instance_valid(e) and e.active(): _reached(e))

static func _reached(o: WorldObject) -> void:
	match o.id:
		"chart_spot": chart(o)
		"race_start": Game.world.boat.start_race(o.data.race)
		_:
			if o.id.begins_with("wreck_"): salvage(o)
			else: Packs.act(o, o.def.options[0])

# ---------------------------------------------------------------- charting and salvage
static func chart(o: WorldObject) -> void:
	var id: String = o.data.chart
	if id in Game.boat.chart: return
	var lv: int = Sea.zone(o.tile.x, o.tile.y)[1]
	Game.boat.chart.append(id)
	Game.note("chart", id)
	o.refresh_chart()
	Game.player.model.play("cheer", 1.5)
	Sfx.play("quest", 0.5)
	for c: Array in Sea.CHARTS: if c[0] == id: Game.say(c[3])
	Game.add_xp("sailing", Sea.chart_xp(lv))
	Game.say("Charted: %d of %d." % [Game.boat.chart.size(), Sea.CHARTS.size()], Color("#000080"))
	if Game.boat.chart.size() == Sea.CHARTS.size() and not Game.owns("navigator_cape"):
		Game.give("navigator_cape")
		Game.say("You have charted every sea! You are given a Navigator's cape.", Color("#7f0000"))

static func salvage(o: WorldObject) -> void:
	var kind := o.id.trim_prefix("wreck_")
	var w: Dictionary = Sea.WRECKS[kind]
	if int(Game.boat.hook) == 0: Game.say("You need a salvage hook on your boat. Merrin can fit one at the shipyard."); return
	if not Actions.need("sailing", w.level, "salvage this wreck"): return
	if Game.free_slots() == 0: Game.say("Your inventory is too full to hold any more salvage."); return
	Game.say("You swing out the hook and start hauling.")
	var item := kind + "_salvage"
	var p: Player = Game.player
	p.start("fish", 4, func() -> bool:
		if o.depleted or not Game.aboard: return false
		Sfx.play("splash", 0.5)
		if randf() < clampf((Game.cur("sailing") + float(Sea.HOOKS[int(Game.boat.hook)].power) + 25.0) / (75.0 * float(w.hard)), 0.05, 0.9):
			Game.add_item(item)
			Game.note("salvage", kind)
			Game.add_xp("sailing", w.xp)
			Game.say("You haul up some %s." % DB.item_name(item).to_lower())
			if randf() < 0.1:
				o.deplete(70)
				Game.say("The wreck slips under. There is nothing more to pull up here for now.")
				return false
			if Game.free_slots() == 0: Game.say("Your inventory is too full to hold any more salvage."); return false
		return true)

static func sort(slot: int, id: String) -> void:
	var kind := id.trim_suffix("_salvage")
	Game.remove_at(slot)
	var tot := 0
	for l: Array in Sea.SALVAGE[kind]: tot += int(l[3])
	var roll := randi_range(1, tot)
	for l: Array in Sea.SALVAGE[kind]:
		roll -= int(l[3])
		if roll <= 0:
			var n := randi_range(l[1], l[2])
			Game.give(l[0], n)
			Game.say("You sort through the salvage and find %s%s." % ["%s x " % Ui.commas(n) if n > 1 else "", DB.item_name(l[0]).to_lower()])
			break
	Game.add_xp("sailing", float(Sea.WRECKS[kind].xp) * 0.2)
	Sfx.play("pickup")

# ---------------------------------------------------------------- port tasks
static func pay(from: String, to: String) -> Array:
	var lv := maxi(int(Sea.PORTS[to].level), int(Sea.PORTS[from].level))
	var d := Sea.distance(from, to)
	return [snappedf(d * (1.6 + lv * 0.03), 0.1), int(d * (0.8 + lv * 0.05))]

static func _job(port: String, supply: bool) -> Dictionary:
	if supply:
		var w: Array = Sea.WANTS[port].pick_random()
		return {"kind": "supply", "to": port, "item": w[0], "n": w[1], "xp": 40.0 + int(Sea.PORTS[port].level) * 9.0, "coins": 40 + int(int(DB.items[w[0]].value) * int(w[1]) * 1.5)}
	var to: Array = []
	for q: String in Sea.PORTS: if q != port and Game.lvl("sailing") >= int(Sea.PORTS[q].level): to.append(q)
	var dest: String = to.pick_random()
	var r := pay(port, dest)
	return {"kind": "courier", "from": port, "to": dest, "goods": GOODS.pick_random(), "xp": r[0], "coins": r[1]}

static func offers(port: String) -> Array:
	var all: Dictionary = Game.boat.offers
	if not all.has(port) or Game.clock - float(all[port].at) > REFRESH: all[port] = {"at": Game.clock, "list": [_job(port, false), _job(port, false), _job(port, true)]}
	return all[port].list

static func accept(port: String, i: int) -> void:
	var l := offers(port)
	var j: Dictionary = l[i]
	if j.is_empty(): return
	if j.kind == "supply":
		if not Game.has(j.item, j.n): Game.say("They need %d x %s." % [j.n, DB.item_name(j.item)]); return
		Game.remove_item(j.item, j.n)
		l[i] = {}
		_reward(j)
		return
	if not owned(): Game.say("You need a boat first. Talk to Merrin the shipwright at Saltwhistle Docks."); return
	if Game.boat.port != port: Game.say("Your boat isn't here. The cargo has nowhere to go."); return
	if Game.boat.jobs.size() >= int(hull().cargo): Game.say("Your %s can only carry %d cargo at once." % [String(hull().name).to_lower(), hull().cargo]); return
	Game.boat.jobs.append(j)
	l[i] = _job(port, false)
	Sfx.play("pickup")
	Game.say("A crate of %s is loaded for %s." % [j.goods, Sea.PORTS[j.to].name])

## Cargo that is not going anywhere has to be paid for, so nobody can go through the board until every crate is a good one.
static func drop(j: Dictionary) -> void:
	var fee := int(int(j.coins) * 0.3)
	if fee > 0 and not Game.remove_item("coins", fee): Game.say("The harbour wants %d coins to take that crate back." % fee); return
	Game.boat.jobs.erase(j)
	Game.say("The harbour takes the crate back, and %d coins for its trouble." % fee)

static func deliver(port: String) -> void:
	if Game.boat.port != port: Game.say("Your cargo is still on your boat, and your boat isn't here."); return
	for j: Dictionary in Game.boat.jobs.duplicate():
		if j.to == port:
			Game.boat.jobs.erase(j)
			_reward(j)

static func _reward(j: Dictionary) -> void:
	Game.add_xp("sailing", float(j.xp))
	Game.give("coins", int(j.coins))
	Sfx.play("coins")
	Game.say("Port task complete: %s. You are paid %s coins." % ["%s for %s" % [String(j.goods).capitalize(), Sea.PORTS[j.to].name] if j.kind == "courier" else "supplies for " + Sea.PORTS[j.to].name, Ui.commas(int(j.coins))], Color("#7f0000"))
	Game.event("port")
	Game.note("port", j.to)

# ---------------------------------------------------------------- shipyard
static func parts(kind: String) -> Array: return {"hull": Sea.HULLS, "sail": Sea.SAILS, "hook": Sea.HOOKS}[kind]

static func upgrade(kind: String) -> void:
	var list := parts(kind)
	var n := int(Game.boat[kind]) + 1
	if n >= list.size(): return
	var u: Dictionary = list[n]
	if Game.boat.port != "saltwhistle": Game.say("Your boat needs to be here at the docks for that."); return
	if not Actions.need("sailing", u.level, "have a %s" % String(u.name).to_lower()): return
	if u.has("build") and not Actions.need("construction", u.build, "build a %s" % String(u.name).to_lower()): return
	var miss := House.missing(u.needs)
	if not Game.has("coins", u.coins): miss.append("%s coins" % Ui.commas(u.coins))
	if not miss.is_empty(): Game.say("Merrin still needs: %s." % ", ".join(miss)); return
	for i: String in u.needs: Game.remove_item(i, u.needs[i])
	if int(u.coins) > 0: Game.remove_item("coins", u.coins)
	Game.boat[kind] = n
	Game.note("build", "boat_%s_%d" % [kind, n])
	Game.add_xp("construction", House.xp_of(u.needs))
	Game.world.boat.rebuild()
	Sfx.play("saw")
	Game.say("You and Merrin fit out your boat: %s." % String(u.name).to_lower(), Color("#7f0000"))

static func give_raft() -> void:
	if owned(): return
	Game.boat.hull = 1
	Game.boat.port = "saltwhistle"
	Game.world.boat.rebuild()
	Game.world.boat.moor()
