extends RefCounted
## The Inverted Tower: nine floors down, a puzzle on each, and a race to the bottom for people who know the way.
const Map := preload("map.gd")
const Panels := preload("panels.gd")
const Boss := preload("boss.gd")

const PULLS := ["Kitchen", "Cloakroom", "Front door"]
const ORDER := [0, 1, 2]
## The third floor. Only one of the three labels is true.
const LABELS := ["Red says: THE TEA IS IN HERE.", "Blue says: THE TEA IS NOT IN HERE.", "Green says: THE TEA IS NOT IN THE RED ONE."]
const TEA := 1
## The floor of the sixth floor that is really there: columns from the west in the order you walk them, row by row from the near side.
const WAY := [[4], [4, 5], [5], [5, 6, 7], [7], [7, 6, 5, 4, 3], [3], [3, 2, 1], [1]]
const HOURS := [0, 3, -5, 7]
const SLIDE := 65

static var _pulled: Array = []
static var _run := -1
static var _began := 0
static var _shown := -1
static var _was := 0

static func floor_at(t: Vector2i) -> int:
	var n: String = Game.world.map.zone_at(t).get("name", "")
	for i in range(1, 10): if n == Map.floor_name(i): return i
	return 0

static func solved(n: int) -> bool: return Quest.done("oriel") or int(Game.flags.get("glass_floors", 0)) & (1 << n) != 0

static func solve(n: int) -> void:
	if solved(n): return
	Game.flags["glass_floors"] = int(Game.flags.get("glass_floors", 0)) | (1 << n)
	Game.say("The stairs unlock. That is the %s floor." % Map.FLOORS[n - 1], Color("#7f0000"))
	Sfx.jingle("new_place")
	Game.add_xp("magic", 150.0 * n)

static func reset() -> void:
	_pulled = []
	_run = -1
	_shown = -1
	_was = 0

static func act(o: WorldObject, opt: String) -> bool:
	match o.id:
		"glass_telescope": _telescope()
		"glass_stairs_in":
			if not Quest.started("oriel"): Game.say("The door is open, but a card on it says BY INVITATION. Whoever lives down there might be visible through the telescope."); return true
			_run = 0
			_began = Game.ticks
			return false
		"glass_stairs_down": return _down(o, opt)
		"glass_lift", "glass_lift_top":
			if Quest.stage("oriel") < 2 and o.id == "glass_lift_top": Game.say("You pull the rope. Nine floors down, somebody ties a knot in it."); return true
			Actions.travel_fade(Vector2i(o.data.to[0], o.data.to[1]), "You fold yourself in with the tea things. There is a bump at the end.")
		"glass_plaque": Game.say("\"ROOD TNORF NEHT ,MOORKAOLC NEHT ,NEHCTIK :STNAVRES EHT ROF GNIR\"", Color("#5a3a1a")); if not solved(1): Game.say("You try it standing on your head. It does not help much.")
		"glass_chain": _pull(int(o.data.pull))
		"glass_light_table": _table(int(o.data.floor))
		"glass_tins": _tins()
		"glass_star_lamp": _press(int(o.data.lamp))
		"glass_novel": _novel()
		"glass_rod": _lightning()
		"glass_clock": _clock(int(o.data.clock), opt)
		"glass_musicbox":
			Sfx.play("bell", 2.0)
			Game.say("The dancer goes round. The tune comes to its last note, and somebody has bent that pin flat, so that it never plays.")
			_clue(2)
		"glass_lens": _lens()
		"glass_tea": Game.say("There are two cups. One has a small card against it, with your name on." if not Quest.done("oriel") else "There are two cups. Yours has a chip in it now. She says that she knew it would.")
		_: return false
	return true

static func _telescope() -> void:
	if Quest.started("oriel"): Game.say("Nine floors down there is a lit window. Somebody in it is waving, at exactly the right moment."); return
	if not Quest.can_start("oriel"): Game.say("Nine floors down there is a lit window, and somebody in it is shaking their head. You still need: %s." % ", ".join(Quest.missing("oriel")).to_lower()); return
	Game.hud.choose("Nine floors down, somebody has put the kettle on. There are two cups.", ["Go and see who the other one is for. (Start quest)", "Not right now."], func(i: int) -> void: if i == 0: Quest.begin("oriel"))

static func _down(o: WorldObject, opt: String) -> bool:
	var n := floor_at(o.tile)
	if not solved(n):
		Game.say(["", "The stairs have a gate across them. Three bell pulls hang on the wall, and there is a notice.", "The gate has a lock with no keyhole, only a round glass eye. There is a light table by the wall.", "The gate says: NOBODY COMES DOWN WITHOUT TEA.", "The gate is shut. Nine star lamps are looking at you, and not all of them are awake.", "Another glass eye, another light table. This one looks harder.", "You will have to get across the floor first. If there is one.", "This gate is painted on. The real way on must be through one of the clocks.", "A third glass eye. It looks tired."][n])
		return true
	if opt == "Climb-down": _run = -1; return false
	if not Actions.need("agility", SLIDE, "slide down the banister and stay on it"): return true
	Actions.travel_fade(Vector2i(o.data.to[0], o.data.to[1]), "")
	Game.add_xp("agility", 40.0)
	Sfx.play("jump", 0.6)
	if _run == n - 1: _run = n
	else: _run = -1
	if n == 8 and _run == 8:
		_run = -1
		var secs := int((Game.ticks - _began) * DB.TICK)
		var best := int(Game.flags.get("glass_run_best", 0))
		if best == 0 or secs < best: Game.flags["glass_run_best"] = secs
		Game.flags["glass_runs"] = int(Game.flags.get("glass_runs", 0)) + 1
		Game.add_xp("agility", 420.0)
		Game.give("star_dust", 3)
		Game.note("lap", "glass_tower")
		Game.say("All the way down in %d seconds. Your best is %d. Runs so far: %d. The dumb waiter goes back up." % [secs, int(Game.flags.glass_run_best), int(Game.flags.glass_runs)], Color("#7f0000"))
	return true

# ---------------------------------------------------------------- floor by floor
static func _pull(i: int) -> void:
	Sfx.play("bell", 1.2 + i * 0.2)
	if solved(1): Game.say("%s. A long way down, a bell rings, and nobody comes." % PULLS[i]); return
	_pulled.append(i)
	if _pulled == ORDER.slice(0, _pulled.size()):
		if _pulled.size() == ORDER.size(): _pulled = []; Game.say("Kitchen, cloakroom, front door."); solve(1)
		else: Game.say("%s. A bell rings, and something in the wall goes click." % PULLS[i])
		return
	_pulled = [i] if i == ORDER[0] else []
	Game.say("%s. A bell rings, and something in the wall goes clunk. That was not the order." % PULLS[i])

static func _table(n: int) -> void:
	if solved(n): Game.say("The light is still on the lock. You leave the handles alone, like a grown-up."); return
	Panels.new().mirrors(n, func() -> void: solve(n))

static func _tins() -> void:
	if solved(3) and (Quest.done("oriel") or Game.has("glass_tea_leaves") or Game.flags.get("glass_tea_given", false)): Game.say("Pepper, tea and more pepper."); return
	for l: String in LABELS: Game.say(l, Color("#5a3a1a"))
	Game.hud.choose("A card says: ONE OF THESE LABELS IS TRUE. JUST THE ONE.", ["Open the red tin.", "Open the blue tin.", "Open the green tin.", "Read the labels again.", "Leave them."], func(i: int) -> void:
		if i == 3: _tins(); return
		if i == 4: return
		if i != TEA:
			Game.player.hurt(mini(4, Game.hp - 1))
			Game.say("Pepper! You sneeze so hard that you see the fourth floor.")
			return
		if not Game.owns("glass_tea_leaves"): Game.give("glass_tea_leaves")
		Game.say("Tea. You take the tin. Somebody down there has put the kettle on, after all.")
		solve(3))

## Pressing a lamp changes it and the lamps next to it. All nine must be awake.
static func lamps() -> int: return int(Game.flags.get("glass_lamps", 0b010101101))
static func pressed(now: int, i: int) -> int:
	for d: Vector2i in [Vector2i.ZERO, Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var q := Vector2i(i % 3, i / 3) + d
		if q.x >= 0 and q.y >= 0 and q.x < 3 and q.y < 3: now ^= 1 << (q.y * 3 + q.x)
	return now
static func show_lamps() -> void:
	var now := 511 if solved(4) else lamps()
	for o in Game.world.objects: if o.id == "glass_star_lamp": o.set_model("glass_star_on" if now & (1 << int(o.data.lamp)) else "glass_star_off")
static func _press(i: int) -> void:
	if solved(4): Game.say("It winks at you. All nine are awake, and staying up late."); return
	Game.flags["glass_lamps"] = pressed(lamps(), i)
	Sfx.play("click")
	if lamps() == 511: solve(4)
	show_lamps()

static func _novel() -> void:
	match Quest.stage("oriel"):
		3:
			Game.give("glass_last_page")
			Quest.to("oriel", 4)
			Game.say("You cut the last page of \"The Heiress of Marl\", fold it without looking, and put it away.", Color("#7f0000"))
		4:
			if not Game.owns("glass_last_page"): Game.give("glass_last_page"); Game.say("The page has found its own way back into the book. It does that. You take it again.")
			else: Game.say("The book is two hundred years old and one page short.")
		100: Game.say("The last page is back, with a tea ring on it. She has written in the margin: \"Well!\"")
		_:
			Game.say("There is a bookmark in it, one page from the end. The last page has never been cut open.")
			Game.say("You look at the next book. And the next. They are all like that.")
			_clue(1)

static func _clue(bit: int) -> void:
	if not Quest.at("oriel", 2) or int(Game.flags.get("glass_clues", 0)) & bit: return
	Game.flags["glass_clues"] = int(Game.flags.get("glass_clues", 0)) | bit
	Game.say("That is worth thinking about." if int(Game.flags.glass_clues) != 3 else "You think you know what she has never seen. She is on the ninth floor.", Color("#7f0000"))

## The sixth floor: tiles that are really there, as map tiles.
static func _dark(x: int, z: int) -> Vector2i:
	for q in Game.world.map.zones: if q.name == Map.floor_name(6): return q.rect.position + Vector2i(x, z)
	return Vector2i.ZERO
static func way() -> Array:
	var out: Array = []
	for r in WAY.size(): for c: int in WAY[r]: out.append(_dark(8 + c, 16 - r))
	return out
static func _lightning() -> void:
	if solved(6): Game.say("The floor has given up pretending. You can see all of it now."); return
	Boss.mark(way(), "#d8e4ff")
	_shown = Game.ticks + 9
	Sfx.play("magic")
	Game.say("Lightning, a long way up. For a moment, you can see which parts of the floor are really there.")

static func _clock(i: int, opt: String) -> void:
	if solved(7): Game.say("They all show the right time now. They seem embarrassed."); return
	if not Game.flags.has("glass_clock"): Game.flags["glass_clock"] = randi() % 4
	var off: int = HOURS[(i - int(Game.flags.glass_clock) + 4) % 4]
	if opt == "Read-clock":
		var t := Time.get_time_dict_from_system()
		var h := (int(t.hour) + off + 24) % 12
		Game.say("This clock says %d:%02d." % [12 if h == 0 else h, int(t.minute)])
		if not Game.flags.get("glass_clock_hint", false): Game.flags["glass_clock_hint"] = true; Game.say("Under it is a card: ONE OF US IS HONEST. You could ask what the time is where you are.")
		return
	if off == 0: Game.say("It is exactly that time. The door in the clock opens, and so does the one by the stairs."); solve(7); return
	Game.flags["glass_clock"] = (int(Game.flags.glass_clock) + 1 + randi() % 3) % 4
	Game.player.hurt(mini(randi_range(6, 10), Game.hp - 1))
	Sfx.play("bell", 0.8)
	Game.say("A wooden bird comes out, at speed. Then all four clocks change their minds.")

static func _lens() -> void:
	if Boss.fighting(): return
	if not Quest.done("oriel"): Game.say("It is as wide as a barn door. You have the feeling that it blinked first, and is cross about it."); return
	if Game.world.is_in(Map.floor_name(9)): Game.hud.choose("The lens would like another look at you.", ["Look into it. (Fight)", "Look at your boots."], func(i: int) -> void: if i == 0: Boss.rise())

## Walking over floor that is not there, and lighting the lamps when somebody comes in.
static func tick() -> void:
	if _shown >= 0 and Game.ticks >= _shown: _shown = -1; Boss.unmark()
	var p: Player = Game.player
	if p.tile.y < MapData.SURFACE_H: _was = 0; return
	var n := floor_at(p.tile)
	if n != _was:
		_was = n
		if n == 4: show_lamps()
	if n == 0: _run = -1
	if n != 6 or solved(6) or p.dying: return
	# Nobody is walked off an invisible floor because something hit them.
	if p.target is Npc and p.path.size() > 0 and Game.auto_retaliate and p.under_attack_by == p.target: p.stop()
	var t := p.tile - _dark(8, 8)
	if t.y < 0: solve(6); return
	if t.y > 8 or t.x < 0 or t.x > 8: return
	if t.x in WAY[8 - t.y]: return
	p.hurt(mini(randi_range(5, 9), Game.hp - 1))
	p.teleport(_dark(12, 17))
	Sfx.play("stun")
	Game.say("There was no floor there. You land on the ledge you started from, which is below it. Do not think about that.")
