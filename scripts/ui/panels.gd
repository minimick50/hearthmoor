class_name Panels
extends Control
## Contents of the eight side tabs.

var hud: Hud
var tabs: Dictionary = {}
var slots: Array[ItemSlot] = []
var skill_cells: Dictionary = {}
var total_label: Label
var knack_button: Button
var worn_slots: Dictionary = {}
var worn_label: Label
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

# ---------------------------------------------------------------- inventory
func _inv() -> void:
	for i in 28:
		var s := ItemSlot.new()
		s.index = i
		s.position = Vector2(18 + (i % 4) * 51, 12 + (i / 4) * 44)
		s.entries = func() -> Array: return inv_entries(i)
		tabs["inv"].add_child(s)
		slots.append(s)

func refresh_inv() -> void:
	for i in 28:
		var it = Game.inv[i]
		slots[i].selected = hud.sel_item == i
		slots[i].put(it.id if it != null else "", int(it.qty) if it != null else 0)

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
			add.call("Value", func() -> void: Game.say("%s: the shop will pay %s coins." % [nm, Ui.commas(hud.windows.sell_price(id))]))
			for n: int in [1, 5, 10, 50]: add.call("Sell %d" % n, func() -> void: hud.windows.shop_sell(id, n))
		"exchange": add.call("Offer", func() -> void: hud.windows.offer_sell(id))
		_:
			for o: String in Actions.item_options(id):
				if o == "Use": add.call("Use", func() -> void:
					hud.sel_spell = ""
					hud.sel_item = i if hud.sel_item != i else -1
					refresh_inv())
				else: add.call(o, func() -> void: hud.sel_item = -1; refresh_inv(); Actions.item_action(i, o))
	if hud.mode != "": add.call("Examine", func() -> void: Game.say(DB.items[id].examine))
	return e

# ---------------------------------------------------------------- skills
func _stats() -> void:
	for i in DB.SKILLS.size():
		var s: String = DB.SKILLS[i]
		var b := Button.new()
		b.position = Vector2(6 + (i % 3) * 75, 8 + (i / 3) * 35)
		b.size = Vector2(73, 33)
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(func() -> void: hud.windows.open_guide(s))
		tabs["stats"].add_child(b)
		Ui.icon(b, hud.skill_icon(s), Vector2(5, 4), 25)
		var l := Ui.label(b, "", Vector2(30, 6), Ui.YELLOW, 18, 40, HORIZONTAL_ALIGNMENT_CENTER)
		skill_cells[s] = [b, l]
	total_label = Ui.label(tabs["stats"], "", Vector2(4, 296), Ui.YELLOW, 17, 74, HORIZONTAL_ALIGNMENT_CENTER)
	knack_button = Ui.button(tabs["stats"], "Knacks", Rect2(78, 292, 74, 28), func() -> void: hud.windows.open_knacks(), 17)
	Ui.button(tabs["stats"], "Rankings", Rect2(155, 292, 76, 28), func() -> void: hud.windows.open_rankings(""), 16)
	refresh_stats()

func refresh_stats() -> void:
	for s: String in skill_cells:
		var lv := Game.lvl(s)
		var m := Knacks.mastery(s)
		skill_cells[s][1].text = "%d/%d" % [Game.cur(s), lv] if m <= 99 else str(m)
		skill_cells[s][1].add_theme_color_override("font_color", Ui.YELLOW if m <= 99 else Color("#ffb040"))
		var next := ("Mastered" if m >= Knacks.TOP else "Mastery %d at: %s" % [m + 1, Ui.commas(DB.xp_for(m + 1))]) if lv >= 99 else "Next level at: %s\nRemaining: %s" % [Ui.commas(DB.xp_for(lv + 1)), Ui.commas(DB.xp_for(lv + 1) - int(Game.xp[s]))]
		skill_cells[s][0].tooltip_text = "%s\nXP: %s\n%s\nClick for the skill guide." % [s.capitalize(), Ui.commas(int(Game.xp[s])), next]
	total_label.text = "Total: %d" % Game.total_level()
	var pts := Knacks.points()
	knack_button.text = "Knacks" if pts <= 0 else "Knacks %d" % pts
	knack_button.modulate = Color.WHITE if pts <= 0 else Color(1.35, 1.25, 0.8)
	knack_button.tooltip_text = "Things you have simply got better at. Points to spend: %d" % pts

# ---------------------------------------------------------------- combat
func refresh_combat() -> void:
	var c: Control = tabs["combat"]
	Ui.clear(c)
	Ui.label(c, Game.weapon().get("name", "Unarmed"), Vector2(0, 10), Ui.ORANGE, 24, 236, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.label(c, "Combat level: %d" % Game.combat_level(), Vector2(0, 40), Ui.YELLOW, 18, 236, HORIZONTAL_ALIGNMENT_CENTER)
	var st := Combat.styles()
	for i in st.size():
		var trains: String = {"shared": "Shared XP"}.get(st[i][1], String(st[i][1]).capitalize() + " XP")
		var b := Ui.button(c, "%s\n%s" % [st[i][0], trains], Rect2(12 + (i % 2) * 108, 66 + (i / 2) * 58, 102, 52), func() -> void: Game.combat_style = i; Game.autocast = ""; refresh_combat(), 17)
		if Game.combat_style == i and Game.autocast == "": b.add_theme_stylebox_override("normal", Ui.button_box(Color("#8a2f1f")))
	if Game.weapon().get("magic_staff", false):
		var ac := Ui.button(c, "Autocast: %s" % (DB.spell(Game.autocast).name if Game.autocast != "" else "choose a spell"), Rect2(12, 184, 212, 32), func() -> void:
			if Game.autocast != "": Game.autocast = ""; refresh_combat()
			else: hud.show_tab("magic"); Game.say("%s a combat spell and choose Autocast." % ("Press and hold" if Fingers.used else "Right-click")), 17)
		if Game.autocast != "": ac.add_theme_stylebox_override("normal", Ui.button_box(Color("#2a3f8a")))
	var kind := Combat.style()
	Ui.label(c, "Max hit: %d" % Combat.max_hit(kind, Game.autocast), Vector2(0, 218), Color("#e0d4b8"), 18, 236, HORIZONTAL_ALIGNMENT_CENTER)
	var sp := Combat.special()
	if not sp.is_empty():
		var b := Ui.button(c, "%s   %d%% / %d%%" % [sp.name, sp.cost, int(Game.special_energy)], Rect2(12, 284, 212, 34), func() -> void: Combat.arm(); refresh_combat())
		b.tooltip_text = "Special attack. %s\nKey: X" % sp.text
		if Game.special_on: b.add_theme_stylebox_override("normal", Ui.button_box(Color("#a87a1f")))
	Ui.button(c, "Auto retaliate: %s" % ("On" if Game.auto_retaliate else "Off"), Rect2(12, 246, 212, 32), func() -> void: Game.auto_retaliate = not Game.auto_retaliate; refresh_combat())

# ---------------------------------------------------------------- worn equipment
func _worn() -> void:
	var pos := {"head": [1, 0], "cape": [0, 1], "neck": [1, 1], "ammo": [2, 1], "weapon": [0, 2], "body": [1, 2], "shield": [2, 2], "legs": [1, 3], "hands": [0, 4], "feet": [1, 4], "ring": [2, 4]}
	var ghost := {"head": "iron_helm", "cape": "red_cape", "neck": "gold_amulet", "ammo": "iron_arrow", "weapon": "iron_sword", "body": "iron_platebody", "shield": "iron_shield", "legs": "iron_platelegs", "hands": "leather_vambraces", "feet": "leather_boots", "ring": "gold_ring"}
	for s: String in pos:
		var sl := ItemSlot.new()
		sl.frame = true
		sl.back = ghost[s]
		sl.position = Vector2(36 + pos[s][0] * 58, 8 + pos[s][1] * 44)
		sl.entries = func() -> Array:
			if not Game.equip.has(s): return []
			var id: String = Game.equip[s].id
			return [{"verb": "Remove", "target": DB.item_name(id), "col": "#ff9040", "ui": true, "fn": func() -> void: Game.unequip(s)}, {"verb": "Examine", "target": DB.item_name(id), "col": "#ff9040", "ui": true, "fn": func() -> void: Game.say(DB.items[id].examine)}]
		tabs["worn"].add_child(sl)
		worn_slots[s] = sl
	worn_label = Ui.label(tabs["worn"], "", Vector2(8, 232), Color("#e8dcc0"), 16, 222, HORIZONTAL_ALIGNMENT_CENTER)
	refresh_worn()

func refresh_worn() -> void:
	for s: String in worn_slots:
		if Game.equip.has(s): worn_slots[s].put(Game.equip[s].id, int(Game.equip[s].qty))
		else: worn_slots[s].put("", 0)
	var b := func(k: String) -> String: return "%+d" % Game.bonus(k)
	worn_label.text = "            Melee / Ranged / Magic\nAttack:  %s / %s / %s\nDefence:  %s / %s / %s\nStrength %s   Arrows %s   Prayer %s" % [b.call("atk_melee"), b.call("atk_ranged"), b.call("atk_magic"), b.call("def_melee"), b.call("def_ranged"), b.call("def_magic"), b.call("str"), b.call("rstr"), b.call("prayer")]

# ---------------------------------------------------------------- prayer
func _prayer() -> void:
	var all := DB.PRAYERS.duplicate()
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.level) < int(b.level))
	for i in all.size():
		var p: Dictionary = all[i]
		var b := Button.new()
		b.position = Vector2(10 + (i % 4) * 54, 8 + (i / 4) * 45)
		b.size = Vector2(50, 42)
		b.focus_mode = Control.FOCUS_NONE
		var what: Array = []
		var up: Array = []
		for k in ["attack", "strength", "defence", "ranged", "magic"]: if p.has(k): up.append("%s by %d%%" % [k.capitalize(), roundi((p[k] - 1.0) * 100)])
		if not up.is_empty(): what.append("Raises %s." % ", ".join(up))
		if p.has("ward"): what.append("Blocks %s attacks from monsters." % p.ward)
		if p.id == "rapid_heal": what.append("Hitpoints come back twice as fast.")
		if p.id == "protect_item": what.append("Keep one extra item if you die.")
		if p.has("desc"): what.append(p.desc)
		b.tooltip_text = "%s (level %d)\n%s" % [p.name, p.level, "\n".join(what)]
		b.pressed.connect(func() -> void: Actions.toggle_prayer(p.id))
		tabs["prayer"].add_child(b)
		prayer_cells[p.id] = [b, Ui.icon(b, DB.icon(p.icon), Vector2(8, 4), 34)]
	info = Ui.label(tabs["prayer"], "", Vector2(0, 282), Ui.YELLOW, 19, 236, HORIZONTAL_ALIGNMENT_CENTER)
	refresh_prayer()

func refresh_prayer() -> void:
	for p: Dictionary in DB.PRAYERS:
		var on := Game.active_prayers.has(p.id)
		var ok := Game.lvl("prayer") >= int(p.level)
		prayer_cells[p.id][0].add_theme_stylebox_override("normal", Ui.button_box(Color("#d8c078") if on else Color("#4d4335")))
		prayer_cells[p.id][1].modulate = Color.WHITE if ok else Color(0.25, 0.25, 0.25)
	info.text = "Prayer points: %d / %d" % [ceili(Game.prayer_points), Game.lvl("prayer")]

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
	if s.type == "combat": add.call("Autocast", func() -> void:
		if not Game.weapon().get("magic_staff", false): Game.say("You need to wield a staff to autocast."); return
		if Game.lvl("magic") < int(s.level): Game.say("That spell is still beyond you."); return
		Game.autocast = s.id
		Game.say("Autocast set to %s." % s.name)
		hud.show_tab("combat"))
	return e

# ---------------------------------------------------------------- quests and tasks
## Which list the journal shows: "quests", "tasks" or "log".
var journal := "quests"

func refresh_quests() -> void:
	var c: Control = tabs["quests"]
	if not c.visible: return
	Ui.clear(c)
	for i in 3:
		var id: String = ["quests", "tasks", "log"][i]
		var b := Ui.button(c, ["Quests", "Tasks", "Log"][i], Rect2(8 + i * 75, 6, 72, 28), func() -> void: journal = id; refresh_quests(), 17)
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
		b.add_theme_color_override("font_color", col)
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
			head.text = "%d of %d done, %d points" % [done, DB.QUESTS.size(), Game.quest_points()]
			row.call("What next?", Color("#ffe060"), func() -> void: hud.windows.open_next())
			if Game.slayer.left > 0: row.call("Slayer: %d x %s" % [Game.slayer.left, DB.NPCS[Game.slayer.npc].name], Color("#ffb0a0"), Callable())
			for k in 4:
				if groups[k].is_empty(): continue
				row.call(["- In progress -", "- Ready to start -", "- Not ready yet -", "- Finished -"][k], Ui.ORANGE, Callable())
				for q: String in groups[k]:
					row.call(DB.QUESTS[q].name, [Color.YELLOW, Color("#ff5040"), Color("#b06a60"), Color.GREEN][k], func() -> void: hud.windows.open_quest(q))
					(last[0] as Button).tooltip_text = ", ".join(["level", "length", "region"].filter(func(f: String) -> bool: return DB.QUESTS[q].has(f)).map(func(f: String) -> String: return DB.QUESTS[q][f]))
		"tasks":
			head.text = "Starter tasks: %d of %d" % [Game.tasks.size(), DB.TASKS.size()]
			for d: String in DB.DIARIES:
				row.call("- %s -" % DB.DIARIES[d].name, Ui.ORANGE, func() -> void: hud.windows.open_tasks(d))
				for tier: String in Goals.TIERS:
					if not DB.DIARIES[d].tiers.has(tier): continue
					var list: Array = DB.DIARIES[d].tiers[tier].tasks
					var n: int = list.filter(func(t: Array) -> bool: return Goals.is_done(t[0])).size()
					var waiting: bool = n == list.size() and not Goals.claimed(d, tier)
					row.call("%s  %d/%d%s" % [tier.capitalize(), n, list.size(), "  Claim!" if waiting else ""], Color.GREEN if n == list.size() else (Color.YELLOW if n > 0 else Color("#e0d4b8")), func() -> void: hud.windows.open_tasks(d))
			row.call("- Starter tasks -", Ui.ORANGE, Callable())
			for t: Array in DB.TASKS:
				var ok: bool = Game.tasks.has(t[0])
				row.call("%s" % t[1], Color.GREEN if ok else Color("#e0d4b8"), func() -> void: Game.say("%s: %s%s" % [t[2], t[1], " (done)" if ok else ". Reward: 100 coins."]))
		"log":
			row.call("The monster book  %d" % Beasts.total(), Color("#ffb0a0"), func() -> void: hud.windows.open_beasts())
			var all := 0
			var have := 0
			for s: String in DB.collection():
				var list: Array = DB.COLLECTION[s]
				var n: int = list.filter(func(i: String) -> bool: return Game.found.has(i)).size()
				all += list.size()
				have += n
				row.call("%s  %d/%d" % [s, n, list.size()], Color.GREEN if n == list.size() else (Color.YELLOW if n > 0 else Color("#e0d4b8")), func() -> void: hud.windows.open_log(s))
			head.text = "Found %d of %d" % [have, all]

# ---------------------------------------------------------------- settings
func _settings() -> void:
	var c: Control = tabs["settings"]
	Ui.label(c, "Settings", Vector2(0, 8), Ui.ORANGE, 24, 236, HORIZONTAL_ALIGNMENT_CENTER)
	var y := 44.0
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
	Ui.button(c, "Save game", Rect2(14, y + 36, 208, 30), func() -> void: Game.say("Game saved." if Game.save_game() else "The game could not be saved."))
	Ui.button(c, "Save and quit to title", Rect2(14, y + 70, 208, 30), func() -> void:
		if Game.save_game(): get_tree().reload_current_scene()
		else: Game.say("The game could not be saved, so you have not been logged out."))
	Ui.button(c, "More settings", Rect2(14, y + 104, 122, 30), func() -> void: hud.windows.open_settings())
	Ui.button(c, "Music", Rect2(140, y + 104, 82, 30), func() -> void: hud.windows.open_music())
	Ui.label(c, "Camera: arrow keys or WASD\nMap: M    Run: R    Tabs: F1-F8\nSaves itself every 30 seconds", Vector2(6, y + 140), Color("#e0d4b8"), 16, 224, HORIZONTAL_ALIGNMENT_CENTER)
