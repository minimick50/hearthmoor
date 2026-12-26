class_name Belt
extends Control
## Eight loops along the bottom for whatever you want to hand: things from the satchel, spells, vows and your weapon's special move.
## Drag something on to a loop, or use its menu. Keys 1 to 8.

const LOOPS := 8
const STEP := 50.0
var hud: Hud
var loops: Array[Loop] = []
var _box: StyleBoxTexture
## The number on every loop, or the button for it while there's a controller.
var letters: Control

class Loop extends Control:
	var i := 0
	var belt: Belt
	var over := false
	var fill := Color("#4b3963")
	func _init() -> void:
		size = Vector2(46, 46)
		mouse_entered.connect(func() -> void: over = true; queue_redraw())
		mouse_exited.connect(func() -> void: over = false; queue_redraw(); Game.hud.set_action_text([], true))
	func what() -> PackedStringArray: return String(Game.belt[i]).split(":", true, 1) if i < Game.belt.size() and Game.belt[i] != "" else PackedStringArray()
	func _draw() -> void:
		var c := size / 2.0
		var w := what()
		var on := false
		var dim := false
		var tex: Texture2D
		var n := 0
		if w.size() == 2:
			match w[0]:
				"item": tex = DB.icon(w[1]); n = Game.count(w[1]); dim = n == 0 and not (Game.equip.values().any(func(e: Dictionary) -> bool: return e.id == w[1]))
				"spell": tex = DB.icon("charm_" + w[1]); on = belt.hud.sel_spell == w[1] or Game.autocast == w[1]; dim = not Actions.can_cast(w[1], true)
				"vow": tex = DB.icon(DB.prayer(w[1]).icon); on = Game.active_prayers.has(w[1]); dim = Game.lvl("prayer") < int(DB.prayer(w[1]).level)
				"move": tex = DB.icon(Game.equip.weapon.id) if Game.equip.has("weapon") else null; on = Game.special_on; dim = Combat.special().is_empty()
		# The round spots are drawn by the belt, and the numbers by the sheet over it, so that each kind is drawn all together.
		var shade := Color("#c98f2c") if on else (Color("#6b5488") if over else Color("#4b3963"))
		if shade != fill: fill = shade; belt.queue_redraw()
		if tex: draw_texture_rect(tex, Rect2(c - Vector2(15, 15), Vector2(30, 30)), false, Color(1, 1, 1, 0.35 if dim else 1.0))
		if w.size() == 2 and w[0] == "move": draw_arc(c, 20.5, -PI / 2.0, -PI / 2.0 + TAU * clampf(1.0 - float(Combat.windup()) / maxi(1, Combat.whole_wind(Game.weapon().special)) if Game.weapon().has("special") else 0.0, 0.0, 1.0), 32, Ui.ORANGE, 2.5, true)
		if n > 1: Overlay.say(self, Vector2(26, 42), Ui.qty_text(n), Ui.CREAM, 15)
	func _entries() -> Array:
		var w := what()
		if w.size() < 2: return []
		var e: Array = [belt.hud.windows.entry("Use", belt.title(i), func() -> void: belt.use(i))]
		e.append(belt.hud.windows.entry("Take off the belt", belt.title(i), func() -> void: belt.put(i, "")))
		return e
	func _gui_input(ev: InputEvent) -> void:
		if not ev is InputEventMouseButton: return
		if ev.button_index == MOUSE_BUTTON_LEFT and not ev.pressed and Rect2(Vector2.ZERO, size).has_point(ev.position): belt.use(i)
		elif ev.button_index == MOUSE_BUTTON_RIGHT and ev.pressed: belt.hud.open_menu(ev.global_position, _entries())
		if ev.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]: accept_event()
	func _get_tooltip(_p: Vector2) -> String: return belt.title(i) if what().size() == 2 else "Drag something here from your satchel"
	func _get_drag_data(_p: Vector2) -> Variant:
		if what().size() < 2: return null
		var t := Control.new()
		if what()[0] == "item": Ui.icon(t, DB.icon(what()[1]), Vector2(-20, -20), 40)
		set_drag_preview(t)
		return {"loop": i}
	func _can_drop_data(_p: Vector2, d: Variant) -> bool: return d is Dictionary and (d.has("loop") or d.has("belt") or (d.has("slot") and Game.inv[d.slot] != null))
	func _drop_data(_p: Vector2, d: Variant) -> void:
		if d.has("loop"):
			var was: String = Game.belt[i]
			belt.put(i, Game.belt[d.loop])
			belt.put(d.loop, was)
		else: belt.put(i, d.belt if d.has("belt") else "item:" + String(Game.inv[d.slot].id))

func setup(h: Hud) -> void:
	hud = h
	size = Vector2(LOOPS * STEP + 26, 62)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box = Ui.felt("patch_night")
	for i in LOOPS:
		var l := Loop.new()
		l.i = i
		l.belt = self
		l.position = Vector2(15 + i * STEP, 6)
		add_child(l)
		loops.append(l)
	letters = Control.new()
	letters.mouse_filter = Control.MOUSE_FILTER_IGNORE
	letters.draw.connect(func() -> void:
		for l in loops:
			if not Pad.on: Overlay.say(letters, l.position + Vector2(2, 12), str(l.i + 1), Color("#a894c4"), 13)
			elif Pad.one.belting: PadView.glyph(letters, l.position + Vector2(12.5, -2), Pad.LOOP_NAMES[l.i])
		if Pad.on and not Pad.one.belting: PadView.glyph(letters, Vector2(-26, 37), "L2"))
	add_child(letters)
	for s: Signal in [Game.inv_changed, Game.equip_changed, Game.prayers_changed, Game.stats_changed]: s.connect(refresh)

func refresh() -> void: for l in loops: l.queue_redraw()
func _draw() -> void:
	draw_style_box(_box, Rect2(Vector2.ZERO, Vector2(size.x, 56)))
	for l in loops: Ui.spot(self, l.position + l.size / 2.0, 21.0, Color("#1c1328")); Ui.spot(self, l.position + l.size / 2.0, 19.5, l.fill)

func title(i: int) -> String:
	var w := loops[i].what()
	if w.size() < 2: return ""
	match w[0]:
		"item": return DB.item_name(w[1])
		"spell": return DB.spell(w[1]).name
		"vow": return DB.prayer(w[1]).name
	return Combat.special().get("name", "Special move")

func put(i: int, what: String) -> void:
	while Game.belt.size() < LOOPS: Game.belt.append("")
	# Each thing is only on the belt once.
	if what != "": for k in Game.belt.size(): if Game.belt[k] == what: Game.belt[k] = ""
	Game.belt[i] = what
	refresh()

## The first free loop, or the last one when they are all taken.
func add(what: String) -> void:
	var i := Game.belt.find("")
	var was := title(LOOPS - 1) if i < 0 else ""
	put(i if i >= 0 else LOOPS - 1, what)
	Game.say("%s is on your belt, on %d.%s" % [title(Game.belt.find(what)), Game.belt.find(what) + 1, "" if i >= 0 else " There are only %d loops, so it's taken the place of %s." % [LOOPS, was.to_lower()]])

func use(i: int) -> void:
	var w := loops[i].what()
	if w.size() < 2: return
	Sfx.play("click", 0.3)
	match w[0]:
		"item":
			var at := -1
			for k in Game.INV_SIZE: if Game.inv[k] != null and Game.inv[k].id == w[1]: at = k; break
			if at < 0: Game.say("You have no %s with you." % Count.thing(w[1])); return
			var e := hud.panels.inv_entries(at)
			if not e.is_empty(): e[0].fn.call()
		"spell": hud.panels.spell_entries(DB.spell(w[1]))[0].fn.call()
		"vow": Actions.toggle_prayer(w[1])
		"move": Combat.arm()
	refresh()

## Something to start with, for anybody whose belt is empty.
static func fill() -> void:
	while Game.belt.size() < LOOPS: Game.belt.append("")
	if Game.belt.any(func(b: String) -> bool: return b != ""): return
	Game.belt[0] = "move:special"
	var food := ""
	var drink := ""
	for s: Variant in Game.inv:
		if s == null: continue
		if DB.items[s.id].has("heal") and (food == "" or int(DB.items[s.id].heal) > int(DB.items[food].heal)): food = s.id
		if DB.items[s.id].has("potion") and drink == "": drink = s.id
	if food != "": Game.belt[1] = "item:" + food
	if drink != "": Game.belt[2] = "item:" + drink
	if Game.has("tinderbox"): Game.belt[3] = "item:tinderbox"
