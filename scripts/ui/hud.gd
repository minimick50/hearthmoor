class_name Hud
extends CanvasLayer
## The whole interface. Tabs are built in panels.gd and pop-up windows in windows.gd.

const TABS := [["inv", "The Satchel"], ["quests", "The Journal"], ["stats", "What You Know"], ["worn", "What You Wear"], ["combat", "How You Fight"], ["prayer", "Vows"], ["magic", "Spells"], ["settings", "Settings"]]
## The patch and the picture on each ribbon.
const RIBBONS := {"inv": ["ember", "carpet_bag"], "quests": ["heather", "stolen_ledger"], "stats": ["moss", "knots_book"], "worn": ["heather", "steel_helm"], "combat": ["ember", "steel_sword"], "prayer": ["gorse", "vow_mystic_lore"], "magic": ["heather", "charm_fire_blast"], "settings": ["night", ""]}
const LOOK_OPTIONS := {"skin": ["#f0c8a0", "#d9a679", "#b8805a", "#8a5a3a", "#5f3d28"], "style": ["hair", "hair_crop", "hair_side", "hair_long", "hair_tail", "hair_bun", "hair_curly", "beard", "bald"], "hair": ["#1f1814", "#4a3018", "#7a4a22", "#c8963a", "#a83a1f", "#c8c4bc", "#5a3a8a"], "shirt": ["#3f6a8a", "#8a3a30", "#4a7a3a", "#6a4a8a", "#b08a3a", "#3a3a42", "#d8d0b8"], "legs": ["#3a3a42", "#5a4a36", "#3f5a3a", "#5a3a3a", "#7a7060"], "feet": ["#4a3520", "#1f1a18", "#7a5a30"],
	# What is carried. The words are parts of a person: see People.dressed().
	"carry": ["", "scarf", "scarf lamp", "scarf pack", "scarf pack lamp", "pack", "lamp", "widehat", "widehat scarf", "widehat pack lamp"], "wool": ["#a8482a", "#3f7a5a", "#c8902a", "#5a4a8a", "#8a3a4a", "#d8c8a0", "#3a5a7a"]}
## The room inside the open pages at the side, and how much of the screen they and the ribbons take up.
const SIDE_W := 236.0
const SIDE_H := 396.0
const RIGHT := 308.0

var main: Node3D
var root: Control
var overlay: Overlay
var menu: ContextMenu
var side: Panel
var panels: Panels
var windows: Windows
var tab_buttons: Dictionary = {}
var tab := "inv"
var side_title: Label
## How full the satchel is: on its page, and on its ribbon once it is nearly full.
var side_count: Label
var _room: Label
var ribbons: Control
var chat: Notes
var chat_over: Speech
var card: NameCard
var compass: Compass
var belt: Belt
var beat: BeatBar
var strip: FriendsView.Strip
var line: ChatLine
var speed: Speed
var party: Party
var minimap: Minimap
var mini_root: Control
var orbs: Dictionary = {}
var day_button: Button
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
	_build_notes()
	_build_side()
	_build_top()
	sea_panel = SeaPanel.new()
	root.add_child(sea_panel)
	sea_panel.setup(self)
	windows = Windows.new()
	windows.hud = self
	root.add_child(windows)
	windows.setup()
	chat_over = Speech.new()
	chat_over.hud = self
	root.add_child(chat_over)
	fader = ColorRect.new()
	fader.color = Color(0, 0, 0, 0)
	fader.set_anchors_preset(Control.PRESET_FULL_RECT)
	fader.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(fader)
	strip = FriendsView.Strip.new()
	strip.hud = self
	root.add_child(strip)
	strip.visible = false
	speed = Speed.new()
	speed.hud = self
	root.add_child(speed)
	root.move_child(speed, chat.get_index() + 1)
	party = Party.new()
	party.hud = self
	root.add_child(party)
	root.move_child(party, chat.get_index() + 1)
	line = ChatLine.new()
	line.hud = self
	root.add_child(line)
	# Under the windows, like the notes.
	root.move_child(line, chat.get_index() + 1)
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
	belt.position = Vector2((v.x - belt.size.x) / 2.0, v.y - 64).floor()
	strip.position = Vector2((v.x - strip.size.x) / 2.0, belt.position.y - 40).floor()
	beat.position = Vector2((v.x - beat.size.x) / 2.0, belt.position.y - (76 if not strip.visible else 116)).floor()
	# On a wide screen the notes sit beside the belt, on a narrow one above it, and on a tall one above the answers to a heavy blow as well.
	var beside := belt.position.x > Notes.WIDE + 60.0
	var low := 10.0
	if not beside: low = 72.0 if beat.position.x > 18.0 + Notes.WIDE and (not strip.visible or strip.position.x > 18.0 + Notes.WIDE) else (188.0 if strip.visible else 148.0)
	var left := 52.0 if beside else 16.0
	line.home(Vector2(left, v.y - low - line.size.y).floor())
	chat.size = Vector2(Notes.WIDE, clampf(v.y - low - line.size.y - 126.0, 90.0, 210.0))
	chat.position = Vector2(left + 2.0, v.y - low - line.size.y - 6.0 - chat.size.y).floor()
	day_button.position = Vector2(10, v.y - 44)
	side.position = Vector2(v.x - 52 - side.size.x, 12)
	ribbons.position = Vector2(v.x - 44, 14)
	compass.layout(v)
	map_button.position = Vector2(compass.position.x + compass.size.x + 4, 6)
	mini_root.position = Vector2(12, 112)
	windows.layout(v)
	sea_panel.position = Vector2(12, 110)

func show_game_ui(on: bool) -> void:
	for c: Control in [chat, line, ribbons, card, compass, map_button, belt, beat, day_button, overlay]: c.visible = on
	side.visible = on and tab != ""
	if Together.one != null: strip.refresh()
	mini_root.visible = on and Settings.read("little_map", false)

func skill_icon(s: String) -> Texture2D: return load("res://assets/ui/heart.png") if s == "hitpoints" else DB.icon(DB.SKILL_ICON[s])

func typing() -> bool: return get_viewport().gui_get_focus_owner() is LineEdit

func mouse_over_ui(m: Vector2) -> bool:
	for c: Control in [side, card, compass, map_button, belt, strip, line, party, day_button, sea_panel, mini_root]: if c.visible and c.get_global_rect().has_point(m): return true
	if ribbons.visible: for b: Control in ribbons.get_children(): if b.get_global_rect().has_point(m): return true
	return windows.covers(m) or chat_over.covers(m) or beat.covers(m) or title != null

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
	for c: Control in [ribbons, card, compass, map_button, belt, beat, day_button, chat]: c.visible = not on
	side.visible = not on and tab != ""
	mini_root.visible = not on and Settings.read("little_map", false)
	if on: menu.visible = false

## A short notice at the top of the screen. If there are several, each waits for the one before it.
var _notices: Array = []
var _notice: Panel
## How much room something that hangs under the strip at the top is taking up, so that notices come out below it.
## What hangs under the compass, one thing under another: [control, how tall].
var _hanging: Array = []
var hung: float:
	get:
		var y := 0.0
		for h: Array in _hanging: if is_instance_valid(h[0]) and h[0].visible: y += float(h[1])
		return y

## Where something that hangs under the compass goes.
func hang(c: Control, tall: float) -> float:
	_hanging = _hanging.filter(func(h: Array) -> bool: return is_instance_valid(h[0]) and not h[0].is_queued_for_deletion())
	var y := 76.0
	for h: Array in _hanging:
		if h[0] == c: h[1] = tall; return y
		if h[0].visible: y += float(h[1])
	_hanging.append([c, tall])
	return y
func toast(head: String, text: String) -> void: _announce(head, text, "", "dark", 3.2)

func _announce(head: String, text: String, picture: String, cloth: String, secs: float) -> void:
	if DisplayServer.get_name() == "headless": return
	# Several of one kind at the same time are one announcement, and not a queue of them.
	for q: Array in _notices:
		if q[0] != head or q[2] != picture or text == "": continue
		q[5].append(text)
		q[1] = ", ".join(q[5]) if q[5].size() < 5 else "%s and %d more" % [", ".join(q[5].slice(0, 3)), q[5].size() - 3]
		return
	_notices.append([head, text, picture, cloth, secs, [text]])
	if _notice == null: _next_notice()

func _next_notice() -> void:
	_notice = null
	if _notices.is_empty(): return
	var n: Array = _notices.pop_front()
	var v := root.get_viewport_rect().size
	var left := 74.0 if n[2] != "" else 26.0
	var w := clampf(maxf(Ui.font_big.get_string_size(n[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x, minf(Ui.font.get_string_size(n[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x, 340.0)) + 4.0, 180.0, 400.0)
	var tall := Ui.font.get_multiline_string_size(n[1], HORIZONTAL_ALIGNMENT_LEFT, w, 17).y if n[1] != "" else 0.0
	var p := Ui.panel(root, Rect2(clampf((v.x - left - w - 26) / 2.0, 12, v.x), -120, left + w + 26, tall + 54.0), n[3])
	root.move_child(p, windows.get_index())
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if n[2] != "": Ui.icon(p, skill_icon(n[2]) if n[2] in DB.SKILLS else DB.icon(n[2]), Vector2(22, (p.size.y - 44) / 2.0), 42)
	Ui.label(p, n[0], Vector2(left, 11), Color.WHITE if n[3] == "ember" else Ui.ORANGE, 26)
	if n[1] != "": Ui.label(p, n[1], Vector2(left, 39), Ui.CREAM, 17, w)
	_notice = p
	var tw := p.create_tween()
	tw.tween_property(p, "position:y", 76.0 + hung, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(n[4])
	tw.tween_property(p, "modulate:a", 0.0, 0.4)
	tw.tween_callback(func() -> void: p.queue_free(); _next_notice())

func _process(_d: float) -> void:
	if main == null or not main.playing: return
	update_orbs()
	card.title(Game.player_name)
	sea_panel.visible = Game.aboard

func _unhandled_key_input(ev: InputEvent) -> void:
	if main == null or not main.playing or not ev is InputEventKey or not ev.pressed or ev.echo: return
	match ev.keycode:
		KEY_ESCAPE:
			if windows.any_open(): close_windows()
			else: clear_selection()
		KEY_F1, KEY_F2, KEY_F3, KEY_F4, KEY_F5, KEY_F6, KEY_F7, KEY_F8: turn_to(TABS[ev.keycode - KEY_F1][0])
		KEY_I: turn_to("inv")
		KEY_J: turn_to("quests")
		KEY_M: windows.toggle_map()
		KEY_R: toggle_run()
		KEY_X: Combat.arm()
		KEY_SPACE:
			if talk_state == "say": advance(0)
			elif Game.aboard: Game.world.boat.trim()
			else: Stroke.strike()
		KEY_Q: Beat.answer("brace")
		KEY_E: Beat.answer("step")
		KEY_F: Beat.answer("strike")
		KEY_G: if Together.offered(): FriendsView.open()
		KEY_T, KEY_ENTER, KEY_KP_ENTER: if not windows.any_open() and talk_state == "": line.talk(); get_viewport().set_input_as_handled()
		KEY_N: little_map(not mini_root.visible)
		KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8:
			var i: int = ev.keycode - KEY_1
			if talk_state == "": belt.use(i)
			elif talk_state == "choose" and i < talk_options.size(): advance(i)

func little_map(on: bool) -> void:
	Settings.write("little_map", on)
	mini_root.visible = on and main.playing

func toggle_run() -> void:
	Game.running = not Game.running and Game.energy >= 1.0
	update_orbs()

# ---------------------------------------------------------------- notes
func _build_notes() -> void:
	chat = Notes.new()
	chat.hud = self
	root.add_child(chat)
	day_button = Ui.patch(root, "", Rect2(0, 0, 36, 34), func() -> void: windows.open_day(), "night")
	Ui.icon(day_button, DB.icon("paper"), Vector2(7, 5), 22)
	day_button.tooltip_text = "Everything that has happened lately"

func _on_message(t: String, col: Color) -> void: chat.add(t, col)

func close_over() -> void:
	chat_over.visible = false
	chat_over.wipe()
	talk_state = ""
	cur_talk = null

func _on_level(skill: String, level: int) -> void:
	Sfx.jingle("level_99" if level >= DB.TOP else "level_%s%s" % [skill, "_new" if not Windows.unlocks_at(skill, level).is_empty() else ""])
	if Game.world and DisplayServer.get_name() != "headless": Fx.column(Game.world.effects, Game.player.position, Color(DB.SKILL_COL[skill]).lightened(0.3)); Game.world.burst(Game.player.position + Vector3(0, 2.2, 0), Color(DB.SKILL_COL[skill]).lightened(0.3), 40)
	if Game.player and not main.playing: return
	var new := Windows.unlocks_at(skill, level)
	_announce("%s has grown to %d" % [DB.skill_name(skill), level], "Now you can: " + ", ".join(new) if not new.is_empty() else "", skill, "ember", 3.4 if new.is_empty() else 5.5)

# ---------------------------------------------------------------- conversations
func begin_talk(c: Talk) -> void:
	close_windows()
	cur_talk = c

## Somebody speaks. face: the row in DB.NPCS of whoever is speaking, if it is not the person the talk is with.
func show_talk(who: String, text: String, me := false, picture := "", face := "") -> void:
	if cur_talk == null: return
	text = Fingers.words(text)
	talk_state = "say"
	var n: Npc = cur_talk.who
	var over: Mover = null
	var look: Dictionary = {}
	if me: over = Game.player; look = {}
	elif face != "":
		look = DB.LOOKS.get(DB.NPCS[face].get("look", ""), {})
		for q in Game.world.npcs: if q.id == face and q.awake and q.is_visible_in_tree() and q.dist(Game.player.tile) < 12: over = q; break
	elif who != "" and is_instance_valid(n):
		over = n
		if n.def.has("look"): look = n.wearing if not n.wearing.is_empty() else DB.LOOKS[n.def.look]
	if over != null and DisplayServer.get_name() != "headless" and not get_viewport_rect_grown().has_point(main.cam.unproject_position(over.global_position + Vector3(0, 1.8, 0))): over = null
	chat_over.say(who, text, over, look, me, picture, func() -> void: if talk_state == "say": advance(0))
	if auto_talk.is_valid(): advance.call_deferred(0)

func get_viewport_rect_grown() -> Rect2: return root.get_viewport_rect().grow(-10)

func show_choices(head: String, options: Array) -> void:
	talk_state = "choose"
	talk_options = options
	chat_over.ask(head, options, advance)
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

# ---------------------------------------------------------------- the pages at the side
func _build_side() -> void:
	side = Ui.panel(root, Rect2(0, 0, SIDE_W + 8, SIDE_H + 44))
	side_title = Ui.label(side, "", Vector2(0, 12), Ui.ORANGE, 27, SIDE_W + 8, HORIZONTAL_ALIGNMENT_CENTER)
	side_count = Ui.label(side, "", Vector2(0, 19), Ui.CREAM, 17, SIDE_W - 4, HORIZONTAL_ALIGNMENT_RIGHT)
	ribbons = Control.new()
	ribbons.size = Vector2(60, 8 * 46)
	ribbons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(ribbons)
	for i in TABS.size():
		var id: String = TABS[i][0]
		var b := Ui.patch(ribbons, "", Rect2(0, i * 45, 66, 40), func() -> void: turn_to(id), RIBBONS[id][0])
		b.tooltip_text = "%s (F%d)" % [TABS[i][1], i + 1]
		Ui.icon(b, DB.icon(RIBBONS[id][1]) if RIBBONS[id][1] != "" else load("res://assets/ui/gear.png"), Vector2(8, 5), 28)
		tab_buttons[id] = b
		if id == "inv": _room = Ui.label(b, "", Vector2(4, 21), Ui.YELLOW, 16, 38, HORIZONTAL_ALIGNMENT_RIGHT)
	panels = Panels.new()
	panels.hud = self
	panels.position = Vector2(4, 42)
	panels.size = Vector2(SIDE_W, SIDE_H)
	side.add_child(panels)
	panels.setup()
	show_tab("inv")

func show_tab(id: String) -> void:
	tab = id
	panels.show_tab(id)
	for t: Array in TABS: if t[0] == id: side_title.text = t[1]
	side_count.visible = id == "inv"
	if main != null and main.playing: side.visible = true
	for t: String in tab_buttons: tab_buttons[t].position.x = -9.0 if t == id else 0.0

func show_room(free: int) -> void:
	if side_count == null: return
	var most := Game.INV_SIZE
	var warn := Ui.CREAM if free > 5 else (Ui.YELLOW if free > 0 else Color("#ff9a78"))
	side_count.text = "%d/%d" % [most - free, most]
	side_count.add_theme_color_override("font_color", warn)
	_room.text = "" if free > 5 else ("Full" if free == 0 else "%d left" % free)
	_room.add_theme_color_override("font_color", warn)
	tab_buttons["inv"].tooltip_text = "The Satchel (F1): %d of %d, %s" % [most - free, most, "and it's full" if free == 0 else "room for %d more" % free]

## A ribbon: opens its page, or shuts it if it is the one that is open.
func turn_to(id: String) -> void:
	if tab == id and side.visible:
		tab = ""
		side.visible = false
		tab_buttons[id].position.x = 0.0
	else: show_tab(id)

# ---------------------------------------------------------------- along the top, and the belt
var map_button: Button
func _build_top() -> void:
	card = NameCard.new()
	root.add_child(card)
	card.setup(self)
	orbs = card.orbs
	compass = Compass.new()
	root.add_child(compass)
	compass.setup(self)
	map_button = Ui.patch(root, "", Rect2(0, 0, 40, 38), func() -> void: windows.toggle_map(), "heather")
	map_button.tooltip_text = "Map (M)"
	Ui.icon(map_button, DB.icon("bank_scroll"), Vector2(8, 5), 25)
	mini_root = Ui.panel(root, Rect2(0, 0, 176, 176), "dark")
	minimap = Minimap.new()
	minimap.position = Vector2(12, 11)
	mini_root.add_child(minimap)
	minimap.setup(main)
	belt = Belt.new()
	root.add_child(belt)
	belt.setup(self)
	beat = BeatBar.new()
	root.add_child(beat)
	beat.setup(self)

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
	Sfx.music("town")
	Hours.held = 0.60
	var low := root.get_viewport_rect().size.y < 640.0
	var top := 14.0 if low else 40.0
	# The name of the place, as big as it will go, and one patch of felt with everything on it.
	var big := Ui.label(title, "Hearthmoor", Vector2(44, top), Ui.ORANGE, 84 if low else 104)
	big.add_theme_color_override("font_outline_color", Color("#1c1328"))
	big.add_theme_constant_override("outline_size", 14)
	var under := Ui.label(title, "A small town on a wide moor. Somebody has to keep the fire in.", Vector2(52, top + (82 if low else 104)), Ui.CREAM, 22)
	under.add_theme_color_override("font_outline_color", Color("#1c1328"))
	under.add_theme_constant_override("outline_size", 8)
	var at := Rect2(44, top + (118 if low else 148), 452, 416)
	if Game.has_save(): _title_home(at)
	else: _title_maker(at)

var _title_box: Panel
func _title_page(at: Rect2) -> Panel:
	if _title_box != null and is_instance_valid(_title_box): title.remove_child(_title_box); _title_box.queue_free()
	_title_box = Ui.panel(title, at)
	return _title_box

## For somebody who has played before: the character that they left, as they left them.
func _title_home(at: Rect2) -> void:
	var box := _title_page(at)
	var fine := Game.load_game()
	if fine:
		var cm := _figure(box, Rect2(22, 22, 186, 268))
		cm.wear(Game.equip, Game.look)
		Ui.label(box, "Welcome back", Vector2(220, 40), Ui.CREAM, 18)
		var nm := Ui.label(box, Game.player_name, Vector2(220, 60), Ui.ORANGE, 34)
		nm.add_theme_font_override("font", Ui.font_big)
		while nm.get_theme_font_size("font_size") > 18 and Ui.font_big.get_string_size(Game.player_name, HORIZONTAL_ALIGNMENT_LEFT, -1, nm.get_theme_font_size("font_size")).x > 208.0: nm.add_theme_font_size_override("font_size", nm.get_theme_font_size("font_size") - 2)
		var done: int = DB.QUESTS.keys().filter(func(q: String) -> bool: return Quest.done(q)).size()
		var y := 112.0
		for l: String in ["Renown %d" % Game.combat_level(), "All levels: %s" % Ui.commas(Game.total_level()), "%d of %d quests done" % [done, DB.QUESTS.size()], "The Hearth is %s" % ("lit" if Hearth.lit() else "cold")]:
			Ui.label(box, l, Vector2(220, y), Ui.CREAM, 18, 216)
			y += 26.0
	else: Ui.label(box, "This save file couldn't be read.", Vector2(20, 120), Color("#ff8a60"), 20, 412, HORIZONTAL_ALIGNMENT_CENTER)
	var room := Together.invited() if Together.offered() else ""
	if room != "": Ui.label(box, "Somebody has asked you to room %s %s. You can go there once you're in." % [room.left(3), room.right(3)], Vector2(220, 226), Color("#a8f0d8"), 16, 212)
	Ui.patch(box, "Continue", Rect2(24, 300, 404, 60), func() -> void:
		if not Game.load_game(): _title_home(at); return
		_enter(true), "ember", 30)
	Ui.button(box, "New game", Rect2(136, 370, 180, 30), func() -> void: _title_maker(at), 18)

## For somebody new, or for starting again.
func _title_maker(at: Rect2) -> void:
	var box := _title_page(at)
	var old := Game.player_name if Game.has_save() else ""
	Ui.label(box, "Your name", Vector2(28, 26), Ui.CREAM)
	var nm := LineEdit.new()
	nm.position = Vector2(132, 21)
	nm.size = Vector2(292, 32)
	nm.max_length = 14
	nm.placeholder_text = "Adventurer"
	box.add_child(nm)
	look_editor(box, 66.0, false)
	var go := func() -> void:
		var l: Dictionary = Game.look
		# The old character is kept beside the new one, in case that was a mistake.
		if Game.has_save(): DirAccess.copy_absolute(Game.SAVE_PATH, Game.SAVE_PATH + ".old")
		Game.new_game()
		Game.look = l
		Game.player_name = nm.text.strip_edges() if nm.text.strip_edges() != "" else "Adventurer"
		nm.release_focus()
		_enter(false)
	if old == "": Ui.patch(box, "Play", Rect2(24, 318, 404, 64), go, "ember", 30); return
	var asked := [false]
	var b := [null]
	b[0] = Ui.patch(box, "Play", Rect2(24, 308, 404, 52), func() -> void:
		if asked[0]: go.call(); return
		asked[0] = true
		b[0].text = Fingers.words("Click again to replace %s" % old), "ember", 24)
	Ui.button(box, "Back to %s" % old, Rect2(116, 370, 220, 30), func() -> void: _title_home(at), 18)

func _enter(before: bool) -> void:
	title.queue_free()
	title = null
	Hours.held = -1.0
	show_game_ui(true)
	chat.clear()
	main.begin()
	Game.save_game()
	# The tests press Play as well, and have no time for stories.
	if not before and OS.get_cmdline_user_args().is_empty(): await Packs.named("hearth").call("arrive")
	Game.say(("Welcome back, %s." if before else "Welcome to Hearthmoor, %s.") % Game.player_name)
	if not before: Game.say("Talk to Warden Tobin, just south of you, to learn the basics. %s" % Fingers.way("Left-click to act, right-click for more options.", "Tap to act, press and hold for more options. Drag to look round.", "Walk up to things and press A to act, or X for more options."), Color("#000080"))
	# Somebody sent them a link. Nobody is taken anywhere without being asked.
	if Together.offered() and Together.invited() != "" and Together.one.state == "off": FriendsView._code = Together.invited(); FriendsView.open()

## Somebody to look at, in a window of their own.
func _figure(box: Panel, at: Rect2) -> CharModel:
	var preview := SubViewportContainer.new()
	preview.position = at.position
	preview.size = at.size
	box.add_child(preview)
	var sv := SubViewport.new()
	sv.size = Vector2i(at.size)
	sv.msaa_3d = Viewport.MSAA_4X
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
	en.environment.ambient_light_color = Color("#a89ac4")
	sv.add_child(en)
	return cm

## Hair, skin and clothes, with a preview. Used on the title screen and at the wardrobe.
func look_editor(box: Panel, top: float, current: bool) -> void:
	var cm := _figure(box, Rect2(286, top, 136, 204))
	var look: Dictionary = {"skin": 1, "style": 0, "hair": 2, "shirt": 0, "legs": 1, "feet": 0, "carry": 3, "wool": 0}
	if current:
		for k: String in LOOK_OPTIONS:
			var v: String = "beard" if k == "style" and Game.look.get("beard", false) else Game.look.get(k, "")
			look[k] = maxi(0, LOOK_OPTIONS[k].find(v))
	var apply := func() -> void:
		var l := {}
		for k: String in LOOK_OPTIONS: l[k] = LOOK_OPTIONS[k][look[k]]
		l["beard"] = l.style == "beard"
		if l.style == "beard": l.style = "hair"
		Game.look = l
		cm.wear({}, l)
	var names := {"skin": "Skin", "style": "Hair style", "hair": "Hair colour", "shirt": "Top", "legs": "Legs", "feet": "Boots", "carry": "To travel in", "wool": "Wool"}
	var y := top + 4.0
	# Two small arrows a row are no good for a thumb. One big button for each thing, that goes on to the next.
	if Settings.thumbs() or Fingers.used or Pad.on:
		var keys: Array = LOOK_OPTIONS.keys()
		for i in keys.size():
			var k: String = keys[i]
			Ui.button(box, names[k], Rect2(24 + 128 * (i % 2), y + 58 * (i / 2), 122, 52), func() -> void: look[k] = (look[k] + 1) % LOOK_OPTIONS[k].size(); apply.call(), 17)
		apply.call()
		return
	for k: String in LOOK_OPTIONS:
		Ui.label(box, names[k], Vector2(28, y + 1), Ui.CREAM)
		Ui.button(box, "<", Rect2(150, y, 40, 25), func() -> void: look[k] = posmod(look[k] - 1, LOOK_OPTIONS[k].size()); apply.call())
		Ui.button(box, ">", Rect2(196, y, 40, 25), func() -> void: look[k] = (look[k] + 1) % LOOK_OPTIONS[k].size(); apply.call())
		y += 28
	apply.call()
