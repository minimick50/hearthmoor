class_name Graves
extends RefCounted
## Bones go in one grave, all of a kind together, and it stays there for a while with a marker on it. They do better in company.
## Whoever is under it lends a bit of light: stand by a grave that you've dug, and your candle burns up again, until they have no more to give.
## Every name goes in the book. At an altar in your own house you can read them out, and that counts for something too.

const STAYS := 500       # ticks
const NEAR := 3
const EVERY := 3         # ticks for each bit of candle
const BOOK := 300        # names that fit
const SAYS := ["SOMEBODY'S AUNT. LIKED A SIT DOWN.", "NEVER DID FIND OUT WHAT THE NOISE WAS.", "HE SAID IT WAS PROBABLY FINE.", "ASLEEP. DO NOT RING BELL.", "SHE WAS RIGHT ABOUT THE LADDER.", "GONE TO SEE ABOUT IT.", "MUCH MISSED, MOSTLY AT MEALTIMES.",
	"HERE LIES SOMEBODY WHO ALWAYS RETURNED THINGS.", "BACK IN FIVE MINUTES.", "BIT PEOPLE. NEVER MEANT IT.", "HE LEFT HIS HAT TO EVERYBODY.", "NOT MY BEST SIDE.", "SHE COULD WHISTLE.", "TOOK UP LESS ROOM THAN YOU'D THINK."]

## The ones that are here now.
static var all: Array = []

static func light(id: String) -> int: return maxi(1, roundi(sqrt(float(DB.BONES[id])) * 0.55))
## What another one is worth, when there are so many in there already.
static func company(n: int) -> float: return 1.0 + 0.03 * mini(n, 7)

static func _tidy() -> void: all = all.filter(func(o: Variant) -> bool: return is_instance_valid(o) and (o as WorldObject).life > 0)

## Another game, another set of graves.
static func clear() -> void:
	_tidy()
	for o: WorldObject in all: Game.world.remove_object(o)
	all.clear()

static func near(t: Vector2i, r := NEAR) -> WorldObject:
	_tidy()
	for o: WorldObject in all: if maxi(absi(o.tile.x - t.x), absi(o.tile.y - t.y)) <= r: return o
	return null

static func _room() -> Vector2i:
	var w := Game.world
	var t := Game.player.tile
	for d: Vector2i in [Vector2i.ZERO, Vector2i(0, 1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]:
		if w.object_at(t + d) == null and (d == Vector2i.ZERO or not w.is_blocked(t + d)): return t + d
	return Vector2i(-1, -1)

static func dig(id: String) -> void:
	var p: Player = Game.player
	if p.busy > 0: return
	if Game.aboard: Game.say("Not at sea. They'd want to stay dry."); return
	if p.tile.y < MapData.SURFACE_H and Game.world.map.g(p.tile.x, p.tile.y) in MapData.FLOORS: Game.say("Not through somebody's floorboards. Take them outside."); return
	var g := near(p.tile)
	if g == null:
		var t := _room()
		if t.x < 0: Game.say("There's no room for a grave here. Try a bit further on."); return
		g = Game.world._add_object({"id": "little_grave", "x": t.x, "z": t.y, "rot": 0, "says": SAYS.pick_random(), "in": 0, "light": 0})
		g.life = STAYS
		g._watch()
		all.append(g)
		if all.size() > 6: Game.world.remove_object(all.pop_front())
		Game.say("You dig a hole, and put them in it as nicely as you can.")
	else: Game.say("There's room in there for a few more.")
	p.stop()
	p.face_target = g if g.tile != p.tile else null
	p.start("bend", 2, func() -> bool:
		if not is_instance_valid(g) or not Game.has(id): return false
		_lay(g, id)
		return Game.has(id), 1)

static func _lay(g: WorldObject, id: String) -> void:
	Game.remove_item(id)
	Sfx.play("spade")
	Game.add_xp("prayer", float(DB.BONES[id]) * company(int(g.data["in"])))
	g.data["in"] = int(g.data["in"]) + 1
	g.data["light"] = int(g.data["light"]) + light(id)
	g.life = STAYS
	if int(Game.flags.get("names", 0)) < BOOK:
		Game.flags["names"] = int(Game.flags.get("names", 0)) + 1
		Game.flags["names_xp"] = float(Game.flags.get("names_xp", 0.0)) + float(DB.BONES[id])
	Game.event("bury")
	Game.note("bury", id)

static func read(o: WorldObject) -> void:
	var n := int(o.data.get("in", 0))
	Game.say("\"%s\" %s" % [o.data.get("says", ""), "There's %s in there%s." % ["one of them" if n == 1 else "%d of them" % n, ", and a bit of light left" if int(o.data.get("light", 0)) > 0 else ""]])

static func tick() -> void:
	if all.is_empty() or Game.ticks % EVERY != 0 or Game.player == null or Game.player.dying: return
	if Game.prayer_points >= Game.lvl("prayer"): return
	_tidy()
	for o: WorldObject in all:
		if int(o.data.light) <= 0 or maxi(absi(o.tile.x - Game.player.tile.x), absi(o.tile.y - Game.player.tile.y)) > NEAR: continue
		o.data.light = int(o.data.light) - 1
		Game.restore_prayer(1)
		Game.world.burst(o.position + Vector3(0, 0.35, 0), Color("#ffe9b0"), 3)
		if int(Game.flags.get("graves_told", 0)) < 2 and not o.data.has("told"):
			o.data["told"] = true
			Game.flags["graves_told"] = int(Game.flags.get("graves_told", 0)) + 1
			Game.say("You stand by it for a bit. There's a little light in there, and your candle burns up again.")
		return

# ---------------------------------------------------------------- the book at home
static func names() -> int: return int(Game.flags.get("names", 0))

static func read_out() -> void:
	if names() == 0: Game.say("The book's empty. A name goes in it for everybody you lay to rest, wherever that was."); return
	Game.say("You open the book, and read the names out. You do the voices.")
	Game.player.start("pray", 3, func() -> bool:
		if names() == 0 or House.tier("altar") == 0: return false
		var n := mini(10, names())
		var x := float(Game.flags.get("names_xp", 0.0)) * n / names()
		Game.flags["names"] = names() - n
		Game.flags["names_xp"] = maxf(0.0, float(Game.flags.get("names_xp", 0.0)) - x)
		Game.add_xp("prayer", x * (House.altar_power() - 1.0))
		Sfx.play("prayer", 0.5)
		if names() == 0: Game.say("That's everybody."); return false
		return true, 1)
