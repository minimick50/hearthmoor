class_name Panels
extends Control
## What is on each of the eight pages at the side.

var hud: Hud
var tabs: Dictionary = {}
var slots: Array[ItemSlot] = []
var skill_cells: Dictionary = {}
var total_label: Label
var knack_button: Button
var worn_slots: Dictionary = {}
var prayer_cells: Dictionary = {}
var spell_cells: Dictionary = {}
var info: Label
var bank_mode := 1

func setup() -> void:
	for t: Array in Hud.TABS:
		var c := Control.new()
		c.size = size
		c.mouse_filter = Control.MOUSE_FILTER_PASS
		add_child(c)
		tabs[t[0]] = c
	_inv(); _stats(); _worn(); _prayer(); _magic(); _settings()
	# Only the tab that is open is redrawn. The others catch up when they are opened.
	Game.inv_changed.connect(func() -> void: _redraw(["inv", "magic"]))
	Game.stats_changed.connect(func() -> void: _redraw(["stats", "magic", "worn", "prayer", "combat"]))
	Game.equip_changed.connect(func() -> void: _redraw(["worn", "combat", "magic"]))
	Game.prayers_changed.connect(func() -> void: _redraw(["prayer"]))
	Game.quests_changed.connect(refresh_quests)

func _redraw(which: Array) -> void:
	if not hud.tab in which: return
	match hud.tab:
		"inv": refresh_inv()
		"stats": refresh_stats()
		"worn": refresh_worn()
		"prayer": refresh_prayer()
		"magic": refresh_magic()
		"combat": refresh_combat()

func show_tab(id: String) -> void:
	for t: String in tabs: tabs[t].visible = t == id
	if id == "quests": refresh_quests()
	else: _redraw([id])

# ---------------------------------------------------------------- the satchel
## It has three pockets, and everything goes into the right one by itself. slots[i] is always the i-th thing carried, wherever it is shown.
const POCKETS := {"Tools": "patch_heather", "Larder": "patch_moss", "Finds": "patch_ember"}
const ACROSS := 5
var _pockets: Dictionary = {}

static func pocket(id: String) -> String:
	var it: Dictionary = DB.items[id]
	if it.has("heal") or it.has("potion"): return "Larder"
	if it.has("equip") or id in DB.HAND_TOOLS or DB.stackable(id) and id.ends_with("_arrow"): return "Tools"
	return "Finds"

func _inv() -> void:
	var c: Control = tabs["inv"]
	for k: String in POCKETS:
		var p := Panel.new()
		p.add_theme_stylebox_override("panel", Ui.felt(POCKETS[k]))
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.add_child(p)
		_pockets[k] = [p, Ui.label(p, k, Vector2(14, 7), Ui.CREAM, 16)]
	for i in Game.INV_SIZE:
		var s := ItemSlot.new()
		s.index = i
		s.size = Vector2(41, 38)
		s.entries = func() -> Array: return inv_entries(i)
		c.add_child(s)
		slots.append(s)

func refresh_inv() -> void:
	var held := {"Tools": [], "Larder": [], "Finds": []}
	for i in Game.INV_SIZE:
		var it: Variant = Game.inv[i]
		slots[i].visible = it != null
		slots[i].selected = hud.sel_item == i
		slots[i].put(it.id if it != null else "", int(it.qty) if it != null else 0)
		if it != null: held[pocket(it.id)].append(i)
	# Each pocket is as deep as what is in it, and the last one takes whatever room is left.
	var y := 2.0
	for k: String in held:
		var rows := maxi(1, ceili(held[k].size() / float(ACROSS)))
		var high := 30.0 + rows * 38.0
		if k == "Finds": high = maxf(high, Hud.SIDE_H - y - 8.0)
		var p: Panel = _pockets[k][0]
		p.position = Vector2(6, y)
		p.size = Vector2(224, high)
		for n: int in held[k].size(): slots[held[k][n]].position = Vector2(14 + (n % ACROSS) * 42, y + 23 + (n / ACROSS) * 38)
		y += high + 5.0
	var free := Game.free_slots()
	for k: String in held: _pockets[k][1].text = k if held[k].is_empty() else "%s: %d" % [k, held[k].size()]
	_pockets["Finds"][1].text += "" if free == Game.INV_SIZE else ("   No room for more" if free == 0 else "   Room for %d more" % free)
	hud.show_room(free)

func inv_entries(i: int) -> Array:
	var it = Game.inv[i]
	if it == null: return []
	var id: String = it.id
	var nm := DB.item_name(id)
	var e: Array = []
	var add := func(verb: String, fn: Callable) -> void: e.append({"verb": verb, "target": nm, "col": "#ff9040", "fn": fn, "ui": true})
	if hud.sel_item >= 0 and hud.sel_item != i and Game.inv[hud.sel_item] != null:
		var s := hud.sel_item
		add.call("Use %s ->" % DB.item_name(Game.inv[s].id), func() -> void: hud.clear_selection(); Actions.use_items(s, i))
		return e
	if hud.sel_spell != "" and DB.spell(hud.sel_spell).type == "item":
		var sp := hud.sel_spell
		add.call("Cast %s ->" % DB.spell(sp).name, func() -> void: hud.clear_selection(); Actions.cast_item(sp, i))
		return e
	match hud.mode:
		"bank":
			var list := [["Deposit-1", 1], ["Deposit-5", 5], ["Deposit-10", 10], ["Deposit-All", 1 << 30]]
			var first: int = {1: 0, 5: 1, 10: 2}.get(bank_mode, 3)
			list.push_front(list.pop_at(first))
			for l: Array in list: add.call(l[0], func() -> void: Game.deposit(id, l[1]))
		"shop":
			for n: int in hud.windows._counts(): e.append({"verb": "Sell %d" % n, "target": "%s for %s coins" % [nm, Ui.commas(hud.windows.sell_price(id) * mini(n, Game.count(id)))], "col": "#ff9040", "fn": func() -> void: hud.windows.shop_sell(id, n), "ui": true})
		"exchange": add.call("Offer", func() -> void: hud.windows.offer_sell(id))
		_:
			var on_belt := "item:" + id in Game.belt
			for o: String in Actions.item_options(id):
				if o == "Use": add.call("Use", func() -> void:
					hud.sel_spell = ""
					hud.sel_item = i if hud.sel_item != i else -1
					refresh_inv())
				else: add.call(o, func() -> void: hud.sel_item = -1; refresh_inv(); Actions.item_action(i, o))
			if not on_belt: add.call("Hang on belt", func() -> void: hud.belt.add("item:" + id))
	if hud.mode != "": add.call("Examine", func() -> void: Game.say(DB.items[id].examine); Packs.looked("item", id))
	return e

# ---------------------------------------------------------------- skills
## A skill is a ring that closes as the next level comes nearer.
class Ring extends Control:
	var skill := ""
	var over := false
	func _init() -> void:
		size = Vector2(44, 49)
		mouse_entered.connect(func() -> void: over = true; queue_redraw())
		mouse_exited.connect(func() -> void: over = false; queue_redraw())
	func _draw() -> void:
		var c := Vector2(22, 19)
		var lv := Game.lvl(skill)
		var m := Knacks.mastery(skill)
		var a := float(DB.xp_for(mini(lv, DB.TOP)))
		var b := float(DB.xp_for(lv + 1)) if lv < DB.TOP else a
		var f := clampf((Game.xp[skill] - a) / maxf(1.0, b - a), 0.0, 1.0) if lv < DB.TOP else 1.0
		draw_circle(c, 17.5, Color("#574271") if over else Color("#33264a"), true, -1, true)
		draw_arc(c, 17.5, 0, TAU, 40, Color("#1c1328"), 3.5, true)
		if f > 0.01: draw_arc(c, 17.5, -PI / 2.0, -PI / 2.0 + TAU * f, 40, Ui.ORANGE if lv < DB.TOP else Color("#ff8a50"), 3.5, true)
		draw_texture_rect(Game.hud.skill_icon(skill), Rect2(c - Vector2(12, 12), Vector2(24, 24)), false)
		var t := "+%d" % (m - DB.TOP) if m > DB.TOP else str(lv)
		var now := Game.cur(skill)
		if now != lv and m <= DB.TOP: t = str(now)
		var w := Ui.font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
		Overlay.say(self, Vector2(c.x - w / 2.0, 47), t, Ui.CREAM if now == lv else (Ui.GREEN if now > lv else Color("#ff9a78")), 17)
	func _gui_input(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT: Sfx.play("click", 0.4); Game.hud.windows.open_guide(skill); accept_event()

func _stats() -> void:
	var c: Control = tabs["stats"]
	var y := 0.0
	for g: String in DB.SKILL_GROUPS:
		Ui.label(c, g, Vector2(10, y), Color("#c9b6e0"), 16)
		var list: Array = DB.SKILL_GROUPS[g]
		for i in list.size():
			var b := Ring.new()
			b.skill = list[i]
			b.position = Vector2(8 + (i % 5) * 45, y + 17 + (i / 5) * 47)
			c.add_child(b)
			skill_cells[list[i]] = [b]
		y += 17 + ceili(list.size() / 5.0) * 47
	total_label = Ui.label(c, "", Vector2(10, 362), Ui.YELLOW, 17)
	knack_button = Ui.button(c, "Knacks", Rect2(77, 358, 70, 27), func() -> void: hud.windows.open_knacks(), 17)
	Ui.button(c, "Who's Who", Rect2(150, 358, 78, 27), func() -> void: hud.windows.open_rankings(""), 15)
	refresh_stats()

func refresh_stats() -> void:
	for s: String in skill_cells:
		var lv := Game.lvl(s)
		var m := Knacks.mastery(s)
		var next := ("Mastered" if m >= Knacks.TOP else "Mastery %d at %s" % [m + 1 - DB.TOP, Ui.commas(DB.xp_for(m + 1))]) if lv >= DB.TOP else "%s more for level %d" % [Ui.commas(DB.xp_for(lv + 1) - int(Game.xp[s])), lv + 1]
		skill_cells[s][0].tooltip_text = "%s %d%s\n%s so far\n%s" % [DB.skill_name(s), lv, "" if Game.cur(s) == lv else " (%d just now)" % Game.cur(s), Ui.commas(int(Game.xp[s])), next]
		skill_cells[s][0].queue_redraw()
	total_label.text = "All: %d" % Game.total_level()
	var pts := Knacks.points()
	knack_button.text = "Knacks" if pts <= 0 else "Knacks %d" % pts
	if pts > 0: knack_button.add_theme_stylebox_override("normal", Ui.button_box(Color("#c98f2c")))
	else: knack_button.remove_theme_stylebox_override("normal")
	knack_button.tooltip_text = "Things you have simply got better at. Points to spend: %d" % pts

# ---------------------------------------------------------------- combat
func refresh_combat() -> void:
	var c: Control = tabs["combat"]
	Ui.clear(c)
	var w := Game.weapon()
	var kind := Combat.style()
	if Game.equip.has("weapon"): Ui.icon(c, DB.icon(Game.equip.weapon.id), Vector2(8, 0), 46)
	var x := 60 if Game.equip.has("weapon") else 10
	Ui.label(c, w.get("name", "Your own two hands"), Vector2(x, -1), Ui.CREAM, 19, 230 - x)
	var most := ceili(Combat.heft(kind, Game.autocast) * (0.55 if w.get("model", "") == "breadknife" else 1.0) - 0.01)
	Ui.label(c, "Hits up to %d%s   Renown %d" % [most, " + %d" % most if w.get("model", "") == "breadknife" else "", Game.combat_level()], Vector2(x, 23), Ui.YELLOW, 16, 230 - x)
	_line(c, Moods.lesson(), 50, Color("#e0d4b8"))
	# How well it fits, with a thread that gets longer.
	Ui.label(c, Moods.USED[Moods.rank()][1], Vector2(10, 86), Color("#c9b6e0"), 15, 218)
	_thread(c, Rect2(10, 106, 216, 5), Moods.along())
	var m := Sets.on()
	if m != "": _line(c, "%s set: %s" % [Sets.title(m), Sets.ALL[m][0]], 114, Color("#ffd98a"))
	else: _line(c, "No set bonus. Match what's on your head, body and legs.", 114, Color("#a894c4"))
	Ui.label(c, "How are you feeling?", Vector2(0, 152), Ui.CREAM, 18, 236, HORIZONTAL_ALIGNMENT_CENTER)
	for i in Moods.ALL.size():
		var b := Ui.button(c, Moods.ALL[i][0], Rect2(10 + (i % 2) * 110, 178 + (i / 2) * 34, 106, 31), func() -> void: Game.combat_style = i; refresh_combat(), 16)
		b.tooltip_text = Moods.ALL[i][1]
		if Moods.now() == i: b.add_theme_stylebox_override("normal", Ui.button_box(Color("#8a2f1f")))
	_line(c, Moods.ALL[Moods.now()][1], 247, Color("#e0d4b8"))
	var y := 284
	if w.get("magic_staff", false):
		var ac := Ui.button(c, "Always cast: %s" % (DB.spell(Game.autocast).name if Game.autocast != "" else "choose a spell"), Rect2(10, y, 216, 30), func() -> void:
			if Game.autocast != "": Game.autocast = ""; refresh_combat()
			else: hud.show_tab("magic"); Game.say("%s a fighting spell and choose Always cast." % (Fingers.way("Right-click", "Press and hold", "Press X on"))), 16)
		if Game.autocast != "": ac.add_theme_stylebox_override("normal", Ui.button_box(Color("#2a3f8a")))
		y += 33
	var sp := Combat.special()
	if not sp.is_empty():
		var b := Ui.button(c, "%s: %s" % [sp.name, "now!" if Game.special_on else ("ready" if Combat.windup() == 0 else Count.many(Combat.windup(), "more blow"))], Rect2(10, y, 216, 30), func() -> void: Combat.arm(); refresh_combat(), 16)
		b.tooltip_text = "%s\nKey: X" % sp.text
		if Game.special_on: b.add_theme_stylebox_override("normal", Ui.button_box(Color("#a87a1f")))
	var shrug: bool = Game.flags.get("shrug", false)
	var h := Ui.button(c, "Heavy blows: %s" % ("shrug" if shrug else "answer"), Rect2(92, 352, 134, 30), func() -> void:
		if shrug: Game.flags.erase("shrug")
		else: Game.flags["shrug"] = true
		refresh_combat(), 15)
	h.tooltip_text = "When a ring closes round something, a heavy blow is coming.\n%s: best against blades. Just in time, it takes nothing.\n%s: best against arrows and spells. It costs breath.\n%s: a gamble that may spoil it.\nGood answers make your own blows heavier. Shrugging them off takes a little out of all of them." % ["Brace (Q)", "Step aside (E)", "Strike first (F)"]
	var back := Ui.button(c, "Hit back: %s" % ("yes" if Game.auto_retaliate else "no"), Rect2(10, 352, 79, 30), func() -> void: Game.auto_retaliate = not Game.auto_retaliate; refresh_combat(), 14)
	back.tooltip_text = "Whether you hit back by yourself when something hits you"

## Up to two lines of small writing across the page.
func _line(c: Control, text: String, y: float, col: Color) -> Label:
	var l := Ui.label(c, text, Vector2(10, y), col, 15, 218)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_constant_override("line_spacing", -3)
	return l

## A thread that gets longer.
func _thread(c: Control, r: Rect2, part: float) -> void:
	for q: Array in [[r.size.x, "#1c1328"], [maxf(3.0, r.size.x * part), "#e0a040"]]:
		var b := ColorRect.new()
		b.color = Color(q[1])
		b.position = r.position
		b.size = Vector2(q[0], r.size.y)
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.add_child(b)

# ---------------------------------------------------------------- worn things
## You, in the middle, with a loop for everything you can put on down both sides.
const WORN := {"head": [0, 0], "neck": [0, 1], "body": [0, 2], "hands": [0, 3], "legs": [0, 4], "feet": [0, 5], "cape": [1, 0], "ring": [1, 1], "weapon": [1, 2], "shield": [1, 3], "ammo": [1, 4]}
const GHOSTS := {"head": "iron_helm", "cape": "red_cape", "neck": "gold_amulet", "ammo": "iron_arrow", "weapon": "iron_sword", "body": "iron_platebody", "shield": "iron_shield", "legs": "iron_platelegs", "hands": "leather_vambraces", "feet": "leather_boots", "ring": "gold_ring"}
var _figure: SubViewportContainer
var _turn := -0.45

func _worn() -> void:
	var c: Control = tabs["worn"]
	for s: String in WORN:
		var sl := ItemSlot.new()
		sl.frame = true
		sl.back = GHOSTS[s] if DB.items.has(GHOSTS[s]) else ""
		sl.position = Vector2(12 if WORN[s][0] == 0 else 178, 4 + WORN[s][1] * 44)
		sl.entries = func() -> Array:
			if not Game.equip.has(s): return []
			var id: String = Game.equip[s].id
			var e: Array = [hud.windows.entry("Take off", DB.item_name(id), func() -> void: Game.unequip(s)), hud.windows.entry("Examine", DB.item_name(id), func() -> void: Game.say(DB.items[id].examine); Packs.looked("item", id))]
			return e
		c.add_child(sl)
		worn_slots[s] = sl
	Ui.button(c, "<", Rect2(64, 236, 32, 27), func() -> void: _turn -= 0.8; _dress())
	Ui.button(c, ">", Rect2(140, 236, 32, 27), func() -> void: _turn += 0.8; _dress())
	for k in 3: _sums.append([Ui.label(c, ["Up close", "From afar", "By magic"][k], Vector2(12, 294 + k * 21), Color("#e0d4b8"), 16), Ui.label(c, "", Vector2(100, 294 + k * 21), Ui.CREAM, 16), Ui.label(c, "", Vector2(166, 294 + k * 21), Ui.CREAM, 16)])
	Ui.label(c, "Hitting", Vector2(94, 274), Color("#e0d4b8"), 15)
	Ui.label(c, "Guarding", Vector2(156, 274), Color("#e0d4b8"), 15)
	for x: int in [12, 104, 164]: _besides.append(Ui.label(c, "", Vector2(x, 360), Ui.CREAM, 15))
	refresh_worn()

var _sums: Array = []
var _besides: Array = []

## A new picture of the player, only when something has changed.
func _dress() -> void:
	if DisplayServer.get_name() == "headless": return
	if _figure != null: _figure.queue_free()
	var c := SubViewportContainer.new()
	c.position = Vector2(60, 0)
	c.size = Vector2(116, 236)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tabs["worn"].add_child(c)
	tabs["worn"].move_child(c, 0)
	_figure = c
	var v := SubViewport.new()
	v.size = Vector2i(232, 472)
	v.own_world_3d = true
	v.transparent_bg = true
	v.msaa_3d = Viewport.MSAA_4X
	c.stretch = true
	c.add_child(v)
	var m := CharModel.new()
	v.add_child(m)
	m.setup("human")
	m.wear(Game.equip, Game.look)
	m.rotation.y = _turn
	var cam := Camera3D.new()
	v.add_child(cam)
	cam.fov = 26
	cam.look_at_from_position(Vector3(0, 1.25, 5.0), Vector3(0, 1.0, 0))
	var l := DirectionalLight3D.new()
	l.rotation_degrees = Vector3(-34, 34, 0)
	l.light_color = Color("#ffdcb0")
	v.add_child(l)
	var e := WorldEnvironment.new()
	e.environment = Environment.new()
	e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.environment.ambient_light_color = Color("#b4a4d8")
	e.environment.ambient_light_energy = 0.8
	v.add_child(e)
	Chathead.settle(v)

func refresh_worn() -> void:
	for s: String in worn_slots:
		if Game.equip.has(s): worn_slots[s].put(Game.equip[s].id, int(Game.equip[s].qty))
		else: worn_slots[s].put("", 0)
	for k in 3:
		_sums[k][1].text = "%+d" % Game.bonus(["atk_melee", "atk_ranged", "atk_magic"][k])
		_sums[k][2].text = "%+d" % Game.bonus(["def_melee", "def_ranged", "def_magic"][k])
	for k in 3: _besides[k].text = ["Strength %+d", "Bow %+d", "Vows %+d"][k] % Game.bonus(["str", "rstr", "prayer"][k])
	_dress()

# ---------------------------------------------------------------- prayer
func _prayer() -> void:
	var all := DB.PRAYERS.duplicate()
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.level) < int(b.level))
	# A row for each promise, with everything that it is good for, and the wards at the end.
	var rows: Array = Vows.PROMISES.keys() + [""]
	var used := {}
	for r in rows.size():
		var t := Ui.label(tabs["prayer"], "%s" % Vows.PROMISES[rows[r]][2] if rows[r] != "" else "Wards ask for nothing", Vector2(9, 2 + r * 43), Color("#c9b6e0"), 15, 75)
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t.add_theme_constant_override("line_spacing", -3)
		t.size.y = 40
		t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	for i in all.size():
		var p: Dictionary = all[i]
		var b := Button.new()
		var row := rows.find(p.get("promise", ""))
		b.position = Vector2(84 + int(used.get(row, 0)) * 37, 2 + row * 43)
		used[row] = int(used.get(row, 0)) + 1
		b.size = Vector2(36, 40)
		b.focus_mode = Control.FOCUS_NONE
		var what: Array = []
		var up: Array = []
		for k in ["attack", "strength", "defence", "ranged", "magic"]: if p.has(k): up.append("%s by %d%%" % [DB.skill_name(k), roundi((p[k] - 1.0) * 100)])
		if not up.is_empty(): what.append("Raises %s." % ", ".join(up))
		if p.has("ward"): what.append("Stops %s, for as long as the candle lasts. Each blow burns some of it, and a heavy one burns more." % {"magic": "spells", "ranged": "arrows", "melee": "blades, teeth and claws"}[p.ward])
		if p.id == "rapid_heal": what.append("Your Heart comes back four times as fast.")
		if p.id == "protect_item": what.append("If you fall, your satchel comes home with you.")
		if p.has("desc"): what.append(p.desc)
		if p.has("promise"): what.append("You promise: \"%s\"" % Vows.promise(p.id))
		b.tooltip_text = "%s (level %d)\n%s" % [p.name, p.level, "\n".join(what)]
		b.pressed.connect(func() -> void: Actions.toggle_prayer(p.id))
		b.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_RIGHT:
				hud.open_menu(ev.global_position, [hud.windows.entry("Keep" if not Game.active_prayers.has(p.id) else "Let go of", p.name, func() -> void: Actions.toggle_prayer(p.id)), hud.windows.entry("Hang on belt", p.name, func() -> void: hud.belt.add("vow:" + p.id))]))
		tabs["prayer"].add_child(b)
		var lit := Ui.icon(b, DB.icon("vow_flame"), Vector2(20, -7), 20)
		lit.visible = false
		prayer_cells[p.id] = [b, Ui.icon(b, DB.icon(p.icon), Vector2(1, 3), 34), lit]
		b.move_child(lit, -1)
	info = Ui.label(tabs["prayer"], "", Vector2(0, 352), Ui.YELLOW, 19, 236, HORIZONTAL_ALIGNMENT_CENTER)
	refresh_prayer()

func refresh_prayer() -> void:
	for p: Dictionary in DB.PRAYERS:
		var on := Game.active_prayers.has(p.id)
		var ok := Game.lvl("prayer") >= int(p.level)
		prayer_cells[p.id][0].add_theme_stylebox_override("normal", Ui.button_box(Color("#d8a848") if on else Color("#4d4335")))
		prayer_cells[p.id][2].visible = on
		prayer_cells[p.id][2].modulate = Color.WHITE if not on or Vows.holds(p.id) else Color(0.35, 0.35, 0.45)
		prayer_cells[p.id][1].modulate = Color.WHITE if ok else Color(0.42, 0.38, 0.5, 0.7)
	info.text = "Candlelight: %d of %d" % [ceili(Game.prayer_points), Game.lvl("prayer")]

# ---------------------------------------------------------------- magic
## The book has a section for each use, so that every spell can be seen at once.
const PAGES := ["Fight", "Hedge", "Travel", "Useful"]
var magic_page := 0
var _pages: Array[Button] = []
static func page_of(s: Dictionary) -> int: return 1 if s.get("hedge", false) else {"combat": 0, "teleport": 2}.get(s.type, 3)

func _magic() -> void:
	var c: Control = tabs["magic"]
	for k in PAGES.size():
		_pages.append(Ui.button(c, PAGES[k], Rect2(6 + k * 56, 6, 54, 26), func() -> void: magic_page = k; refresh_magic(), 16))
	var all: Array = DB.SPELLS.duplicate()
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.level) < int(b.level))
	var n := [0, 0, 0, 0]
	for s: Dictionary in all:
		var k := page_of(s)
		var cell := SpellCell.new()
		cell.spell = s
		cell.panels = self
		cell.position = Vector2(8 + (n[k] % 5) * 44, 40 + (n[k] / 5) * 44)
		n[k] += 1
		c.add_child(cell)
		spell_cells[s.id] = cell
	refresh_magic()

func refresh_magic() -> void:
	for k in _pages.size():
		if k == magic_page: _pages[k].add_theme_stylebox_override("normal", Ui.button_box(Color("#8a2f1f")))
		else: _pages[k].remove_theme_stylebox_override("normal")
	for s: String in spell_cells:
		spell_cells[s].visible = page_of(spell_cells[s].spell) == magic_page
		spell_cells[s].refresh()

func spell_entries(s: Dictionary) -> Array:
	var e: Array = []
	var add := func(v: String, fn: Callable) -> void: e.append({"verb": v, "target": s.name, "col": "#00ff80", "fn": fn, "ui": true})
	if s.type == "teleport": add.call("Cast", func() -> void: Actions.cast_self(s.id))
	else: add.call("Cast", func() -> void:
		if hud.sel_spell == s.id: hud.clear_selection(); return
		if not Actions.can_cast(s.id): return
		hud.clear_selection()
		hud.sel_spell = s.id
		refresh_magic()
		if s.type == "item": hud.show_tab("inv"))
	if not "spell:" + s.id in Game.belt: add.call("Hang on belt", func() -> void: hud.belt.add("spell:" + s.id))
	if s.type == "combat": add.call("Autocast", func() -> void:
		if not Game.weapon().get("magic_staff", false): Game.say("You need a staff in your hands for that."); return
		if Game.lvl("magic") < int(s.level): Game.say("That spell is still beyond you."); return
		Game.autocast = s.id
		Game.say("You'll cast %s every time now, until you pick something else." % s.name)
		hud.show_tab("combat"))
	return e

# ---------------------------------------------------------------- quests and tasks
## Which list the journal shows: "quests", "tasks" (the quilts, and the first things to do) or "log".
var journal := "quests"

## What is finished, and what has been begun.
const DONE := Color("#9fd0b4")
const SOME := Color("#ffd98a")
func refresh_quests() -> void:
	var c: Control = tabs["quests"]
	if not c.visible: return
	Ui.clear(c)
	for i in 3:
		var id: String = ["quests", "tasks", "log"][i]
		var b := Ui.button(c, ["Quests", "Quilts", "Log"][i], Rect2(8 + i * 75, 6, 72, 28), func() -> void: journal = id; refresh_quests(), 17)
		if id == journal: b.add_theme_stylebox_override("normal", Ui.button_box(Color("#8a2f1f")))
	var head := Ui.label(c, "", Vector2(0, 38), Ui.ORANGE, 18, 236, HORIZONTAL_ALIGNMENT_CENTER)
	var v := Ui.scroll(c, Rect2(8, 62, 222, 262))
	v.add_theme_constant_override("separation", 0)
	var last := [null]
	var row := func(t: String, col: Color, fn: Callable) -> void:
		var b := Button.new()
		b.text = t
		b.flat = true
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_mode = Control.FOCUS_NONE
		b.clip_text = true
		b.custom_minimum_size.y = 24
		b.add_theme_color_override("font_color", Ui.ink(col))
		if fn.is_valid(): b.pressed.connect(fn)
		else: b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(b)
		last[0] = b
	match journal:
		"quests":
			var done := 0
			var groups := [[], [], [], []]
			for q: String in DB.QUESTS:
				if Quest.done(q): groups[3].append(q); done += 1
				elif Quest.started(q): groups[0].append(q)
				elif Quest.can_start(q): groups[1].append(q)
				else: groups[2].append(q)
			for g: Array in groups: g.sort_custom(func(a: String, b: String) -> bool: return Quest.weight(a) < Quest.weight(b))
			head.text = "%d of %d done, %d favours" % [done, DB.QUESTS.size(), Game.quest_points()]
			row.call("What next?", Color("#ffe060"), func() -> void: hud.windows.open_next())
			row.call("The Hearth: %s" % (Hearth.title().to_lower() if Hearth.lit() else "out"), Color("#ffb050"), HearthView.open)
			var owed := Favours.everybody()
			if not owed.is_empty(): row.call("%d %s you a favour" % [owed.size(), "person owes" if owed.size() == 1 else "people owe"], Color("#b8e0a0"), func() -> void: hud.windows.open_favours())
			if Field.on(): row.call("%s: %d of %d" % [DB.NPCS[Field.npc()].name, Field.answered(), Field.ASK.size()], Color("#ffb0a0"), Field.open)
			for k in 4:
				if groups[k].is_empty(): continue
				row.call(["- In progress -", "- Ready to start -", "- Not ready yet -", "- Finished -"][k], Ui.ORANGE, Callable())
				for q: String in groups[k]:
					row.call(DB.QUESTS[q].name, [Color("#ffd98a"), Color("#f6ecd6"), Color("#a497c4"), Color("#c4b49a")][k], func() -> void: hud.windows.open_quest(q))
					(last[0] as Button).icon = DB.icon(["quest_now", "quest_ready", "quest_wait", "quest_done"][k])
					(last[0] as Button).add_theme_constant_override("icon_max_width", 15)
					(last[0] as Button).tooltip_text = ", ".join(["level", "length", "region"].filter(func(f: String) -> bool: return DB.QUESTS[q].has(f)).map(func(f: String) -> String: return DB.QUESTS[q][f]))
		"tasks":
			var sewn := 0
			var of := 0
			for d: String in Goals.order():
				var n := Goals.sewn(d)
				var all := Goals.patches(d).size()
				sewn += n
				of += all
				row.call("%s  %d/%d" % [DB.DIARIES[d].name, n, all], DONE if n == all else (SOME if n > 0 else Color("#e0d4b8")), func() -> void: hud.windows.open_tasks(d))
			head.text = "%d of %d patches" % [sewn, of]
			row.call("- First things: %d of %d -" % [Game.tasks.size(), DB.TASKS.size()], Ui.ORANGE, Callable())
			for t: Array in DB.TASKS:
				var ok: bool = Game.tasks.has(t[0])
				row.call("%s" % t[1], DONE if ok else Color("#e0d4b8"), func() -> void: Game.say("%s: %s%s" % [t[2], t[1], " (done)" if ok else ". Reward: 100 coins."]))
		"log":
			row.call("The monster book  %d" % Beasts.total(), Color("#ffb0a0"), func() -> void: hud.windows.open_beasts())
			var all := 0
			var have := 0
			for s: String in DB.collection():
				var list: Array = DB.COLLECTION[s]
				var n: int = list.filter(func(i: String) -> bool: return Game.found.has(i)).size()
				all += list.size()
				have += n
				row.call("%s  %d/%d" % [s, n, list.size()], DONE if n == list.size() else (SOME if n > 0 else Color("#e0d4b8")), func() -> void: hud.windows.open_log(s))
			head.text = "Found %d of %d" % [have, all]

# ---------------------------------------------------------------- settings
func _settings() -> void:
	var c: Control = tabs["settings"]
	var y := 12.0
	for d: Array in [["Music", func() -> float: return Sfx.music_volume, func(v: float) -> void: Sfx.set_music_volume(v)], ["Sounds", func() -> float: return Sfx.sfx_volume, func(v: float) -> void: Sfx.set_sfx_volume(v)]]:
		Ui.label(c, d[0], Vector2(14, y))
		var s := HSlider.new()
		s.position = Vector2(82, y + 2)
		s.size = Vector2(140, 20)
		s.max_value = 1.0
		s.step = 0.05
		s.value = d[1].call()
		s.focus_mode = Control.FOCUS_NONE
		s.value_changed.connect(d[2])
		c.add_child(s)
		y += 30
	Ui.button(c, "Toggle fullscreen", Rect2(14, y + 2, 208, 30), func() -> void:
		var full := DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if full else DisplayServer.WINDOW_MODE_WINDOWED)
		Settings.write("fullscreen", full))
	Ui.button(c, "Save game", Rect2(14, y + 36, 208, 30), func() -> void: Game.say("Game saved." if Game.save_game() else "The game couldn't be saved."))
	Ui.button(c, "Save and quit to title", Rect2(14, y + 70, 208, 30), func() -> void:
		if Game.save_game(): get_tree().reload_current_scene()
		else: Game.say("The game couldn't be saved, so you haven't been logged out."))
	Ui.button(c, "More settings", Rect2(14, y + 104, 122, 30), func() -> void: hud.windows.open_settings())
	Ui.button(c, "Music", Rect2(140, y + 104, 82, 30), func() -> void: hud.windows.open_music())
	if Together.offered(): Ui.patch(c, "Play with friends", Rect2(14, y + 146, 208, 38), FriendsView.open, "ember", 19)
	_how = Ui.label(c, "", Vector2(6, y + (194 if Together.offered() else 140)), Color("#e0d4b8"), 16, 224, HORIZONTAL_ALIGNMENT_CENTER)
	tell_how()

var _how: Label
## Which keys, fingers or buttons do what, for whatever is being used.
func tell_how() -> void:
	var how := "Look round: arrow keys or WASD\nMap: M    Little map: N    Run: R\nPages: F1 to F8    Belt: 1 to 8\nTalk: Enter    Friends: G"
	if Pad.on: how = "Walk and look: the sticks\nBelt: hold L2    Special move: R2\nRun: press the left stick\nMap: View    Zoom: D-pad\nWhat next: D-pad left"
	elif Settings.thumbs() or Fingers.used: how = "Look round: drag\nNearer and further: two fingers\nMore to choose from: press and hold\nSprint: tap the lowest bar on your card"
	_how.text = how + "\nSaves itself every 30 seconds"
