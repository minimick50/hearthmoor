class_name Hud
extends CanvasLayer
## The whole interface. Tabs are built in panels.gd and pop-up windows in windows.gd.

const TABS := [["combat", "Combat"], ["stats", "Skills"], ["quests", "Quests and tasks"], ["inv", "Inventory"], ["worn", "Worn equipment"], ["prayer", "Prayer"], ["magic", "Magic"], ["settings", "Settings"]]
const LOOK_OPTIONS := {"skin": ["#f0c8a0", "#d9a679", "#b8805a", "#8a5a3a", "#5f3d28"], "style": ["hair", "hair_crop", "hair_side", "hair_long", "hair_tail", "hair_bun", "hair_curly", "beard", "bald"], "hair": ["#1f1814", "#4a3018", "#7a4a22", "#c8963a", "#a83a1f", "#c8c4bc", "#5a3a8a"], "shirt": ["#3f6a8a", "#8a3a30", "#4a7a3a", "#6a4a8a", "#b08a3a", "#3a3a42", "#d8d0b8"], "legs": ["#3a3a42", "#5a4a36", "#3f5a3a", "#5a3a3a", "#7a7060"], "feet": ["#4a3520", "#1f1a18", "#7a5a30"]}
const SIDE_W := 236.0
const SIDE_H := 330.0

var main: Node3D
var root: Control
var overlay: Overlay
var menu: ContextMenu
var side: Panel
var panels: Panels
var windows: Windows
var tab_buttons: Dictionary = {}
var tab := "inv"
var chat: Panel
var chat_text: RichTextLabel
var chat_over: Panel
var minimap: Minimap
var mini_root: Control
var orbs: Dictionary = {}
var coords: Label
var fader: ColorRect
var sea_panel: SeaPanel
## Tests set this to answer pop-up questions without a player.
var auto_choose := -1
var title: Control
var mode := ""
var sel_item := -1
var sel_spell := ""
var cur_talk: Talk
var talk_state := ""
var talk_options: Array = []
var auto_talk := Callable()

func _ready() -> void:
	Ui.setup()
	root = Control.new()
	root.theme = Ui.theme
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

func setup(m: Node3D) -> void:
	main = m
	overlay = Overlay.new()
	overlay.main = m
	root.add_child(overlay)
	_build_chat()
	_build_side()
	_build_minimap()
	sea_panel = SeaPanel.new()
	root.add_child(sea_panel)
	sea_panel.setup(self)
	windows = Windows.new()
	windows.hud = self
	root.add_child(windows)
	windows.setup()
	fader = ColorRect.new()
	fader.color = Color(0, 0, 0, 0)
	fader.set_anchors_preset(Control.PRESET_FULL_RECT)
	fader.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(fader)
	menu = ContextMenu.new()
	root.add_child(menu)
	Game.message.connect(_on_message)
	Game.leveled.connect(_on_level)
	Game.stats_changed.connect(update_orbs)
	root.resized.connect(_layout)
	_layout()
	show_game_ui(false)

func _layout() -> void:
	var v := root.get_viewport_rect().size
	chat.position = Vector2(0, v.y - chat.size.y)
	side.position = v - side.size
	mini_root.position = Vector2(v.x - 240, 0)
	windows.layout(v)
	sea_panel.position = Vector2(8, 34)

func show_game_ui(on: bool) -> void: for c: Control in [chat, side, mini_root, overlay]: c.visible = on

func skill_icon(s: String) -> Texture2D: return load("res://assets/ui/heart.png") if s == "hitpoints" else DB.icon(DB.SKILL_ICON[s])

func typing() -> bool: return get_viewport().gui_get_focus_owner() is LineEdit

func mouse_over_ui(m: Vector2) -> bool:
	for c: Control in [chat, side, sea_panel]: if c.visible and c.get_global_rect().has_point(m): return true
	if mini_root.visible and Rect2(mini_root.position, Vector2(240, 180)).has_point(m): return true
	return windows.covers(m) or title != null

func menu_open() -> bool: return menu.visible
func open_menu(at: Vector2, list: Array) -> void: if not list.is_empty(): menu.open(at, list)

func set_action_text(list: Array, from_ui := false) -> void:
	if from_ui: overlay.action_ui = list
	else: overlay.action = list

func clear_selection() -> void:
	if sel_item < 0 and sel_spell == "": return
	sel_item = -1
	sel_spell = ""
	panels.refresh_inv()
	panels.refresh_magic()

func fade() -> void:
	fader.color.a = 1.0
	fader.create_tween().tween_property(fader, "color:a", 0.0, 0.7)

## Hides the interface while a scene plays. The chat box stays for conversations.
func scene_mode(on: bool) -> void:
	for c: Control in [side, mini_root]: c.visible = not on
	if on: menu.visible = false

## A short notice at the top of the screen.
func toast(head: String, text: String) -> void:
	if DisplayServer.get_name() == "headless": return
	var v := root.get_viewport_rect().size
	var p := Ui.panel(root, Rect2((v.x - SIDE_W) / 2 - 150, -64, 300, 56), "dark")
	Ui.label(p, head, Vector2(0, 5), Ui.ORANGE, 19, 300, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.label(p, text, Vector2(8, 28), Color("#e0d4b8"), 16, 284, HORIZONTAL_ALIGNMENT_CENTER)
	var tw := p.create_tween()
	tw.tween_property(p, "position:y", 34.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(3.2)
	tw.tween_property(p, "modulate:a", 0.0, 0.5)
	tw.tween_callback(p.queue_free)

func _process(_d: float) -> void:
	if main == null or not main.playing: return
	update_orbs()
	coords.text = Game.world.region_name()
	sea_panel.visible = Game.aboard

func _unhandled_key_input(ev: InputEvent) -> void:
	if main == null or not main.playing or not ev is InputEventKey or not ev.pressed or ev.echo: return
	match ev.keycode:
		KEY_ESCAPE:
			if windows.any_open(): close_windows()
			else: clear_selection()
		KEY_F1: show_tab("combat")
		KEY_F2: show_tab("stats")
		KEY_F3: show_tab("quests")
		KEY_F4, KEY_I: show_tab("inv")
		KEY_F5: show_tab("worn")
		KEY_F6: show_tab("prayer")
		KEY_F7: show_tab("magic")
		KEY_F8: show_tab("settings")
		KEY_M: windows.toggle_map()
		KEY_R: toggle_run()
		KEY_X: Combat.arm()
		KEY_SPACE:
			if talk_state == "say": advance(0)
			elif chat_over.visible and talk_state == "": close_over()
			elif Game.aboard: Game.world.boat.trim()
		KEY_1, KEY_2, KEY_3, KEY_4, KEY_5:
			var i: int = ev.keycode - KEY_1
			if talk_state == "choose" and i < talk_options.size(): advance(i)

func toggle_run() -> void:
	Game.running = not Game.running and Game.energy >= 1.0
	update_orbs()

# ---------------------------------------------------------------- chat box
func _build_chat() -> void:
	chat = Ui.panel(root, Rect2(0, 0, 540, 168), "parchment")
	chat_text = RichTextLabel.new()
	chat_text.position = Vector2(12, 8)
	chat_text.size = Vector2(518, 152)
	chat_text.scroll_following = true
	chat_text.bbcode_enabled = true
	chat_text.add_theme_font_size_override("normal_font_size", 18)
	chat_text.add_theme_font_override("normal_font", Ui.font)
	chat_text.add_theme_color_override("default_color", Color.BLACK)
	chat.add_child(chat_text)
	chat_over = Ui.panel(chat, Rect2(0, 0, 540, 168), "parchment")
	chat_over.visible = false

func _on_message(t: String, col: Color) -> void:
	chat_text.append_text(("\n" if chat_text.get_parsed_text() != "" else "") + "[color=#%s]%s[/color]" % [col.to_html(false), t.replace("[", "[lb]")])
	if chat_text.get_paragraph_count() > 120: chat_text.remove_paragraph(0)

func _open_over() -> void:
	Ui.clear(chat_over)
	var b := ReferenceRect.new()
	b.set_script(load("res://scripts/ui/bevel.gd"))
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.set_anchors_preset(Control.PRESET_FULL_RECT)
	chat_over.add_child(b)
	chat_over.visible = true

func close_over() -> void:
	chat_over.visible = false
	talk_state = ""
	cur_talk = null

func _on_level(skill: String, level: int) -> void:
	Sfx.jingle("level_99" if level >= 99 else "level_%s%s" % [skill, "_new" if not Windows.unlocks_at(skill, level).is_empty() else ""])
	if Game.world and DisplayServer.get_name() != "headless": Fx.column(Game.world.effects, Game.player.position, Color(DB.SKILL_COL[skill]).lightened(0.3)); Game.world.burst(Game.player.position + Vector3(0, 2.2, 0), Color(DB.SKILL_COL[skill]).lightened(0.3), 40)
	if Game.player and not main.playing: return
	if talk_state != "": return
	_open_over()
	Ui.icon(chat_over, skill_icon(skill), Vector2(30, 50), 64)
	Ui.label(chat_over, "%s %d!" % [skill.capitalize(), level], Vector2(110, 34), Color("#000080"), 20, 410, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.label(chat_over, "All that practice is paying off.", Vector2(110, 76), Color.BLACK, 20, 410, HORIZONTAL_ALIGNMENT_CENTER)
	var new := Windows.unlocks_at(skill, level)
	if not new.is_empty(): Ui.label(chat_over, "Unlocked: " + ", ".join(new), Vector2(110, 100), Color("#5a2a10"), 17, 410, HORIZONTAL_ALIGNMENT_CENTER)
	_continue()

func _continue() -> void:
	var b := Button.new()
	b.flat = true
	b.text = "Go on"
	b.add_theme_color_override("font_color", Color("#0000c0"))
	b.add_theme_color_override("font_hover_color", Color("#c00000"))
	b.position = Vector2(170, 136)
	b.size = Vector2(200, 26)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(func() -> void: advance(0) if talk_state == "say" else close_over())
	chat_over.add_child(b)

# ---------------------------------------------------------------- conversations
func begin_talk(c: Talk) -> void:
	close_windows()
	cur_talk = c

## Somebody speaks. face: the row in DB.NPCS of whoever is speaking, if it is not the person the talk is with.
func show_talk(who: String, text: String, me := false, picture := "", face := "") -> void:
	if cur_talk == null: return
	talk_state = "say"
	_open_over()
	var left := 40.0
	var wide := 460.0
	var n: Npc = cur_talk.who
	var look: Dictionary = {}
	if face != "": look = DB.LOOKS.get(DB.NPCS[face].get("look", ""), {})
	elif not me and who != "" and n != null and n.def.has("look"): look = n.wearing if not n.wearing.is_empty() else DB.LOOKS[n.def.look]
	if picture != "":
		Ui.icon(chat_over, DB.icon(picture), Vector2(24, 44), 56)
		left = 92.0; wide = 408.0
	elif DisplayServer.get_name() == "headless": pass
	elif me:
		Chathead.make(chat_over, Vector2(420, 14), Vector2(112, 124), true, func(m: CharModel) -> void: m.wear(Game.equip, Game.look))
		left = 24.0; wide = 392.0
	elif not look.is_empty():
		Chathead.make(chat_over, Vector2(8, 14), Vector2(112, 124), false, func(m: CharModel) -> void: m.apply_look(look))
		left = 124.0; wide = 392.0
	if who != "": Ui.label(chat_over, who, Vector2(left, 14), Color("#7f0000"), 22, wide, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.label(chat_over, text, Vector2(left, 48), Color.BLACK, 20, wide, HORIZONTAL_ALIGNMENT_CENTER)
	_continue()
	if auto_talk.is_valid(): advance.call_deferred(0)

func show_choices(head: String, options: Array) -> void:
	talk_state = "choose"
	talk_options = options
	_open_over()
	Ui.label(chat_over, head, Vector2(20, 10), Color("#7f0000"), 20, 500, HORIZONTAL_ALIGNMENT_CENTER)
	# Six answers fit as well, a little closer together.
	var gap := mini(28, 124 / maxi(1, options.size()))
	for i in options.size():
		var b := Button.new()
		b.flat = true
		b.text = options[i]
		b.add_theme_color_override("font_color", Color.BLACK)
		b.add_theme_color_override("font_hover_color", Color("#c00000"))
		b.position = Vector2(30, (34 if options.size() < 6 else 30) + i * gap)
		b.size = Vector2(480, mini(24, gap))
		if gap < 22: for st: String in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(func() -> void: advance(i))
		chat_over.add_child(b)
	if auto_talk.is_valid():
		var pick: int = auto_talk.call(options)
		advance.call_deferred(pick)

func advance(i: int) -> void:
	if talk_state == "": return
	talk_state = ""
	if cur_talk != null: cur_talk.next.emit(i)

func end_talk(c: Talk) -> void: if cur_talk == c: close_over()

## A one-off question that is not part of a conversation.
func choose(head: String, options: Array, cb: Callable) -> void:
	# There is room for five. Longer lists are shown a few at a time, so nothing is left out.
	if options.size() > 5: pick(head, options, cb); return
	close_windows()
	if auto_choose >= 0:
		cb.call(randi() % options.size() if auto_choose == 100 else mini(auto_choose, options.size() - 1))
		return
	var c := Talk.new()
	cur_talk = c
	c.next.connect(func(i: int) -> void:
		close_over()
		cb.call(i), CONNECT_ONE_SHOT)
	show_choices(head, options)

## The same for any number of options, a few at a time.
func pick(head: String, options: Array, cb: Callable, from := 0) -> void:
	var part := options.slice(from, from + 5) if options.size() - from <= 5 else options.slice(from, from + 4)
	var more := from + part.size() < options.size()
	choose(head, part + (["More..."] if more else []), func(i: int) -> void:
		if more and i == part.size(): pick(head, options, cb, from + part.size())
		else: cb.call(from + i))

# ---------------------------------------------------------------- side tabs
func _build_side() -> void:
	side = Ui.panel(root, Rect2(0, 0, SIDE_W + 8, SIDE_H + 44))
	var icons := {"combat": DB.icon("steel_sword"), "stats": load("res://assets/ui/stats.png"), "quests": DB.icon("stolen_ledger"), "inv": load("res://assets/ui/bag.png"), "worn": DB.icon("steel_helm"), "prayer": load("res://assets/ui/pray.png"), "magic": DB.icon("staff_water"), "settings": load("res://assets/ui/gear.png")}
	for i in TABS.size():
		var id: String = TABS[i][0]
		var b := Button.new()
		b.position = Vector2(5 + i * 29.2, 6)
		b.size = Vector2(29, 32)
		b.focus_mode = Control.FOCUS_NONE
		b.tooltip_text = "%s (F%d)" % [TABS[i][1], i + 1]
		b.pressed.connect(func() -> void: Sfx.play("click", 0.4); show_tab(id))
		side.add_child(b)
		Ui.icon(b, icons[id], Vector2(3, 5), 23)
		tab_buttons[id] = b
	panels = Panels.new()
	panels.hud = self
	panels.position = Vector2(4, 40)
	panels.size = Vector2(SIDE_W, SIDE_H)
	side.add_child(panels)
	panels.setup()
	show_tab("inv")

func show_tab(id: String) -> void:
	tab = id
	panels.show_tab(id)
	for t: String in tab_buttons:
		tab_buttons[t].add_theme_stylebox_override("normal", Ui.button_box(Color("#8a2f1f") if t == id else Color("#4d4335")))

# ---------------------------------------------------------------- minimap and orbs
func _build_minimap() -> void:
	mini_root = Control.new()
	mini_root.size = Vector2(240, 200)
	mini_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(mini_root)
	minimap = Minimap.new()
	minimap.position = Vector2(78, 8)
	mini_root.add_child(minimap)
	minimap.setup(main)
	var defs := [["hp", "heart", "#a02018", 34], ["prayer", "pray", "#2a8a9a", 68], ["run", "boot", "#b09020", 102]]
	for d: Array in defs:
		var o := Orb.new()
		o.position = Vector2(8 + (12 if d[0] == "run" else 0), d[3])
		o.tex = load("res://assets/ui/%s.png" % d[1])
		o.col = Color(d[2])
		mini_root.add_child(o)
		orbs[d[0]] = o
	orbs.run.click = toggle_run
	orbs.run.tooltip_text = "Run (R)"
	orbs.prayer.click = func() -> void: show_tab("prayer")
	orbs.prayer.tooltip_text = "Prayer points"
	orbs.hp.tooltip_text = "Hitpoints"
	Ui.button(mini_root, "World Map", Rect2(4, 140, 82, 24), func() -> void: windows.toggle_map(), 16)
	coords = Ui.label(mini_root, "", Vector2(78, 164), Color.WHITE, 17, 156, HORIZONTAL_ALIGNMENT_CENTER)

func update_orbs() -> void:
	if orbs.is_empty(): return
	orbs.hp.show_value(Game.hp, float(Game.hp) / Game.max_hp())
	orbs.prayer.show_value(ceili(Game.prayer_points), Game.prayer_points / Game.lvl("prayer"), not Game.active_prayers.is_empty())
	orbs.run.show_value(int(Game.energy), Game.energy / 100.0, Game.running)

# ---------------------------------------------------------------- windows
func close_windows() -> void:
	windows.close_all()
	set_mode("")
	if chat_over.visible: close_over()

func set_mode(m: String) -> void:
	if mode == m: return
	mode = m
	panels.refresh_inv()

func open_bank() -> void: close_windows(); Charms.bank_all(); windows.open_bank()
func open_shop(id: String) -> void: close_windows(); windows.open_shop(id)
func open_exchange() -> void: close_windows(); windows.open_exchange()
func open_make(list: Array[Dictionary], at: WorldObject) -> void: close_windows(); windows.open_make(list, at)
func open_build(o: WorldObject) -> void: close_windows(); windows.open_build(o)
func open_shipyard() -> void: close_windows(); windows.open_shipyard()
func open_port(port: String) -> void: close_windows(); windows.open_port(port)
func open_wardrobe() -> void: close_windows(); windows.open_wardrobe()
func show_quest_complete(id: String) -> void: windows.quest_complete(id)

# ---------------------------------------------------------------- title screen
func show_title() -> void:
	show_game_ui(false)
	title = Control.new()
	title.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(title)
	var v := root.get_viewport_rect().size
	Sfx.music("town")
	var box := Ui.panel(title, Rect2(v.x / 2 - 230, 96, 460, 500))
	box.set_anchors_preset(Control.PRESET_CENTER, true)
	box.position = Vector2(v.x / 2 - 230, maxf(20, v.y / 2 - 265))
	Ui.label(box, "HEARTHMOOR", Vector2(0, 16), Color("#ffcf4a"), 72, 460, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.label(box, "Twenty-four skills. Two continents. Watch the rocks.", Vector2(0, 92), Color("#e0d4b8"), 20, 460, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.label(box, "Name", Vector2(60, 134))
	var nm := LineEdit.new()
	nm.position = Vector2(130, 130)
	nm.size = Vector2(270, 30)
	nm.max_length = 14
	nm.placeholder_text = "Adventurer"
	box.add_child(nm)
	look_editor(box, 172.0, false)
	var go := func(load_it: bool) -> void:
		if load_it:
			if not Game.load_game():
				Ui.label(box, "This save file could not be read.", Vector2(0, 474), Color("#ff6040"), 18, 460, HORIZONTAL_ALIGNMENT_CENTER)
				return
		else:
			var l: Dictionary = Game.look
			# The old character is kept beside the new one, in case that was a mistake.
			if Game.has_save(): DirAccess.copy_absolute(Game.SAVE_PATH, Game.SAVE_PATH + ".old")
			Game.new_game()
			Game.look = l
			Game.player_name = nm.text.strip_edges() if nm.text.strip_edges() != "" else "Adventurer"
		nm.release_focus()
		title.queue_free()
		title = null
		show_game_ui(true)
		chat_text.clear()
		main.begin()
		Game.save_game()
		Game.say("Welcome to Hearthmoor, %s." % Game.player_name)
		if not load_it: Game.say("Talk to Warden Tobin, just south of you, to learn the basics. %s" % ("Tap to act, press and hold for more options. Drag to look round." if Fingers.used else "Left-click to act, right-click for more options."), Color("#000080"))
	if Game.has_save():
		Ui.button(box, "Continue", Rect2(60, 386, 340, 40), func() -> void: go.call(true), 24)
		var nb := [null, false]
		nb[0] = Ui.button(box, "New game", Rect2(60, 436, 340, 36), func() -> void:
			if nb[1]: go.call(false)
			else: nb[1] = true; nb[0].text = "Click again to replace your saved game", 20)
	else: Ui.button(box, "Play", Rect2(60, 396, 340, 48), func() -> void: go.call(false), 26)

## Hair, skin and clothes, with a preview. Used on the title screen and at the wardrobe.
func look_editor(box: Panel, top: float, current: bool) -> void:
	var preview := SubViewportContainer.new()
	preview.position = Vector2(286, top)
	preview.size = Vector2(130, 196)
	box.add_child(preview)
	var sv := SubViewport.new()
	sv.size = Vector2i(130, 196)
	sv.own_world_3d = true
	sv.transparent_bg = true
	preview.add_child(sv)
	var cm := CharModel.new()
	sv.add_child(cm)
	cm.setup("human")
	cm.rotation.y = 0.45
	var pc := Camera3D.new()
	sv.add_child(pc)
	pc.position = Vector3(0, 1.05, 3.1)
	pc.fov = 38
	var li := DirectionalLight3D.new()
	li.rotation_degrees = Vector3(-35, 25, 0)
	sv.add_child(li)
	var en := WorldEnvironment.new()
	en.environment = Environment.new()
	en.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	en.environment.ambient_light_color = Color("#9aa4b4")
	sv.add_child(en)
	var look: Dictionary = {"skin": 1, "style": 0, "hair": 2, "shirt": 0, "legs": 1, "feet": 0}
	if current:
		for k: String in LOOK_OPTIONS:
			var v: String = "beard" if k == "style" and Game.look.get("beard", false) else Game.look[k]
			look[k] = maxi(0, LOOK_OPTIONS[k].find(v))
	var apply := func() -> void:
		var l := {}
		for k: String in LOOK_OPTIONS: l[k] = LOOK_OPTIONS[k][look[k]]
		l["beard"] = l.style == "beard"
		if l.style == "beard": l.style = "hair"
		Game.look = l
		cm.wear({}, l)
	var names := {"skin": "Skin", "style": "Hair style", "hair": "Hair colour", "shirt": "Top", "legs": "Legs", "feet": "Boots"}
	var y := top + 4.0
	for k: String in LOOK_OPTIONS:
		Ui.label(box, names[k], Vector2(60, y + 3))
		Ui.button(box, "<", Rect2(166, y, 34, 27), func() -> void: look[k] = posmod(look[k] - 1, LOOK_OPTIONS[k].size()); apply.call())
		Ui.button(box, ">", Rect2(206, y, 34, 27), func() -> void: look[k] = (look[k] + 1) % LOOK_OPTIONS[k].size(); apply.call())
		y += 32
	apply.call()
