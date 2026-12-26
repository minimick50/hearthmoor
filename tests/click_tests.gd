extends Node
## Plays the game with real mouse and keyboard events, the way a person would. Needs a screen.
## Run: godot --path . -- --clicks [part,...]   Parts: walk, items, people, fight, save, build, hunt, sail, ui, touch, market, talk, pad, padbag, padwindows, padfight, padsea

var main: Node3D
var passed := 0
var failed := 0
var said: Array[String] = []
## With HANDS=fingers the same things are done on a phone: every click is a tap, every right click a press and hold, and nothing rests anywhere.
var fingers := OS.get_environment("HANDS") == "fingers"

func _ready() -> void: run.call_deferred()

func check(ok: bool, what: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		print("  FAIL: ", what, "   | last messages: ", said.slice(-3))

func frames(n := 2) -> void: for i in n: await get_tree().process_frame

func until(cond: Callable, secs := 20.0) -> bool:
	var end := Time.get_ticks_msec() + int(secs * 1000)
	while Time.get_ticks_msec() < end:
		if cond.call(): return true
		await get_tree().process_frame
	return cond.call()

## Where that is on the glass itself: everything is drawn bigger on a screen that's taller than 720.
func glass(at: Vector2) -> Vector2: return get_viewport().get_screen_transform() * at

func move(at: Vector2) -> void:
	if fingers: return
	at = glass(at)
	var m := InputEventMouseMotion.new()
	m.position = at
	m.global_position = at
	Input.warp_mouse(at)
	Input.parse_input_event(m)
	await frames(3)

func press(at: Vector2, button := MOUSE_BUTTON_LEFT, down := true) -> void:
	if fingers and button == MOUSE_BUTTON_LEFT: await finger(0, at, down); return
	at = glass(at)
	var e := InputEventMouseButton.new()
	e.position = at
	e.global_position = at
	e.button_index = button
	e.pressed = down
	e.button_mask = (1 << (button - 1)) if down else 0
	Input.parse_input_event(e)
	await frames(2)

func click(at: Vector2, button := MOUSE_BUTTON_LEFT) -> void:
	if fingers and button == MOUSE_BUTTON_RIGHT: await hold(at); return
	await move(at)
	await press(at, button)
	await press(at, button, false)

func key(code: Key, ch := 0) -> void:
	for down in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.unicode = ch if down else 0
		e.pressed = down
		Input.parse_input_event(e)
		await frames(2)

func mid(c: Control) -> Vector2: return c.get_global_rect().get_center()

func button(text: String) -> Button:
	for b: Button in main.hud.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and b.text == text and not b.is_queued_for_deletion(): return b
	return null

func press_button(text: String) -> bool:
	var b := button(text)
	check(b != null, "button is on screen: " + text)
	if b == null: return false
	await click(mid(b))
	return true

func slot_of(id: String, root: Node = null) -> ItemSlot:
	for s in (main.hud.panels.slots if root == null else root.find_children("*", "ItemSlot", true, false)):
		if s.item == id and s.is_visible_in_tree(): return s
	return null

func menu_pick(verb: String) -> bool:
	var m: ContextMenu = main.hud.menu
	for i in m.list.size():
		if m.visible and String(m.list[i].verb) == verb:
			await click(m.spot(i))
			return true
	check(false, "right-click menu has '%s', it has %s" % [verb, m.list.map(func(e: Dictionary) -> String: return e.verb)])
	m.visible = false
	return false

## Finds a point on screen where a left click would do `verb` to `e`.
func aim(e: Entity, verb: String) -> Vector2:
	var c: Vector2 = main.cam.unproject_position(e.pick_box().get_center())
	for r in range(0, 60, 5): for a in range(0, 360, 45):
		var at := c + Vector2.from_angle(deg_to_rad(a)) * r
		if main.hud.mouse_over_ui(at): continue
		var l: Array = main.menu_for(at)
		if not l.is_empty() and l[0].verb == verb and l[0].target.begins_with(e.display_name().get_slice(" (", 0)): return at
	return Vector2.INF

func click_entity(e: Entity, verb: String, button_index := MOUSE_BUTTON_LEFT) -> bool:
	await frames(4)
	var at := aim(e, verb)
	check(at != Vector2.INF, "%s can be clicked on %s" % [verb, e.id])
	if at == Vector2.INF: return false
	await click(at, button_index)
	return true

func jump(t: Vector2i) -> void:
	Game.player.teleport(t)
	Game.player.busy = 0
	await until(func() -> bool: return main.focus.distance_to(Game.player.position) < 1.3, 3.0)

func closest(id: String) -> Entity:
	var best: Entity = null
	for e: Entity in main.world.objects + main.world.npcs:
		if e.id == id and e.active() and (best == null or e.dist(Game.player.tile) < best.dist(Game.player.tile)): best = e
	return best

func beside(e: Entity) -> Vector2i:
	var p: Array[Vector2i] = main.world.path_to_entity(Vector2i(63, 65), e, int(e.def.get("far", 1)))
	return p[-1] if not p.is_empty() else Vector2i(63, 65)

func run() -> void:
	Game.message.connect(func(t: String, _c: Color) -> void: said.append(t))
	get_tree().create_timer(150.0, true, false, true).timeout.connect(func() -> void: print("TOTAL %d passed, %d failed, TIMED OUT" % [passed, failed]); get_tree().quit(2))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Game.SAVE_PATH))
	get_tree().reload_current_scene()
	await frames(10)
	main = get_tree().current_scene
	Engine.time_scale = 2.0
	# The 3D picture is not checked here, so it is drawn small to keep the test quick.
	get_tree().root.scaling_3d_scale = 0.25
	get_tree().root.msaa_3d = Viewport.MSAA_DISABLED
	var a := OS.get_cmdline_user_args()
	var i := a.find("--clicks")
	var parts: PackedStringArray = a[i + 1].split(",") if a.size() > i + 1 else PackedStringArray(["walk", "items", "people", "fight", "save", "build", "hunt", "sail", "ui", "touch", "market", "talk", "still"])
	await title()
	if fingers:
		Settings.write("ui_size", 125)
		Settings.apply()
		await frames(8)
	for part in parts: await call(part)
	print("TOTAL %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)

func title() -> void:
	check(button("Continue") == null, "no Continue button without a save")
	var name_box: LineEdit = main.hud.title.find_children("*", "LineEdit", true, false)[0]
	await click(mid(name_box))
	for i in 14: await key(KEY_BACKSPACE)
	for i in 14: await key(KEY_DELETE)
	for ch in "Wanda": await key(OS.find_keycode_from_string(ch.to_upper()), ch.unicode_at(0))
	var skin: String = Game.look.skin
	await press_button(">")
	check(Game.look.skin != skin, "the look buttons change the character")
	await press_button("Play")
	check(main.playing and Game.player_name == "Wanda", "Play starts the game with the typed name, got '%s'" % Game.player_name)

func walk() -> void:
	var p: Player = Game.player
	var t := p.tile + Vector2i(-3, 1)
	await until(func() -> bool: return main.focus.distance_to(p.position) < 1.3, 3.0)
	# Somebody can step into the way just as the click lands.
	for go in 3:
		# Or somebody can have lit a fire on it.
		for o: WorldObject in main.world.objects.duplicate(): if o.id == "fire" and o.dist(t) <= 1: main.world.remove_object(o)
		await click(main.cam.unproject_position(Vector3(t.x + 0.5, main.world.map.height(t.x + 0.5, t.y + 0.5), t.y + 0.5)))
		if await until(func() -> bool: return p.tile == t, 5.0): break
	check(p.tile == t, "click the ground to walk, at %s not %s" % [p.tile, t])
	var yaw: float = main.yaw
	Input.action_release("ui_left")
	var e := InputEventKey.new(); e.keycode = KEY_LEFT; e.pressed = true
	Input.parse_input_event(e); await frames(12)
	e = e.duplicate(); e.pressed = false; Input.parse_input_event(e); await frames(2)
	check(main.yaw != yaw, "arrow keys turn the camera")
	var z: float = main.zoom
	await press(Vector2(400, 300), MOUSE_BUTTON_WHEEL_UP)
	check(main.zoom < z, "mouse wheel zooms")
	await press(Vector2(400, 300), MOUSE_BUTTON_MIDDLE)
	var m := InputEventMouseMotion.new(); m.position = Vector2(440, 300); m.relative = Vector2(40, 0); yaw = main.yaw
	Input.parse_input_event(m); await frames(3)
	await press(Vector2(440, 300), MOUSE_BUTTON_MIDDLE, false)
	check(main.yaw != yaw and not main.dragging, "middle mouse drags the camera")
	main.yaw = 0.0; main.zoom = 13.0
	var from := p.tile
	await key(KEY_N)
	check(main.hud.mini_root.visible, "N brings out the little map")
	await click(mid(main.hud.minimap) + Vector2(18, 6))
	check(await until(func() -> bool: return p.tile != from, 5.0), "click the little map to walk")
	await key(KEY_N)
	check(not main.hud.mini_root.visible, "and puts it away")
	main.yaw = 60.0
	await click(mid(main.hud.compass))
	check(await until(func() -> bool: return absf(wrapf(main.yaw, -180.0, 180.0)) < 1.0, 3.0), "click the compass to face north")
	await click(mid(main.hud.map_button))
	check(main.hud.windows.win_name == "map", "the map button opens the map")
	await key(KEY_ESCAPE)
	p.stop()
	var was: bool = Game.running
	await click(mid(main.hud.orbs.run))
	check(Game.running != was, "click the breath on the name card to run or walk")
	await key(KEY_R)
	check(Game.running == was, "R toggles run")

func items() -> void:
	# Nobody else about: this is about things, and a passer-by would be in the way of the clicks.
	var folk := Game.crowd_size
	Game.crowd_size = "Off"
	Crowd.start()
	var tree := closest("tree")
	await jump(beside(tree))
	await click_entity(tree, "Chop down")
	check(await until(func() -> bool: return Game.has("normal_logs"), 40.0), "click a tree to chop it")
	Game.player.stop()
	await until(func() -> bool: return tree.active(), 30.0)
	if await click_entity(tree, "Chop down", MOUSE_BUTTON_RIGHT):
		check(main.hud.menu.visible, "right-click opens a menu")
		await menu_pick("Examine")
		check(said[-1] == tree.examine(), "Examine describes the tree")
	await jump(Vector2i(63, 80))
	await click(mid(slot_of("tinderbox")))
	check(main.hud.sel_item >= 0, "click an item to select it")
	await click(mid(slot_of("normal_logs")))
	check(await until(func() -> bool: return closest("fire") != null and closest("fire").dist(Game.player.tile) < 3, 30.0), "tinderbox on logs lights a fire")
	Game.player.stop()
	# Drag, drop and pick up.
	var slots := main.hud.panels.slots.filter(func(q: ItemSlot) -> bool: return q.is_visible_in_tree() and Panels.pocket(q.item) == "Tools") as Array
	var a: ItemSlot = slots[0]
	var b: ItemSlot = slots[2]
	var id := a.item
	var other := b.item
	await drag(mid(a), mid(b))
	check(b.item == id and a.item == other, "drag one thing on to another to change them round")
	await drag(mid(b), mid(main.hud.belt.loops[6]))
	check(Game.belt[6] == "item:" + id, "drag something on to the belt, got %s" % [Game.belt])
	await click(mid(main.hud.belt.loops[6]), MOUSE_BUTTON_RIGHT)
	await menu_pick("Take off the belt")
	check(Game.belt[6] == "", "and take it off again")
	await jump(Vector2i(63, 84))
	await click(mid(slot_of(id)), MOUSE_BUTTON_RIGHT)
	await menu_pick("Drop")
	check(await until(func() -> bool: return main.world.ground_items.any(func(g: GroundItem) -> bool: return g.id == id), 3.0) and not Game.has(id), "drop an item")
	Game.player.walk_to(Vector2i(65, 84))
	await until(func() -> bool: return Game.player.tile == Vector2i(65, 84) and main.focus.distance_to(Game.player.position) < 1.3, 6.0)
	await click_entity(main.world.ground_items.filter(func(g: GroundItem) -> bool: return g.id == id)[0], "Take")
	check(await until(func() -> bool: return Game.has(id), 8.0), "click a dropped item to take it")
	Game.hp = 3
	await click(mid(slot_of("bread")))
	check(await until(func() -> bool: return Game.hp > 3, 3.0), "click bread to eat it")
	if not Game.has("bread"): Game.add_item("bread")
	main.hud.belt.put(1, "item:bread")
	Game.hp = 3
	await until(func() -> bool: return Game.player.eat_cd <= 0, 4.0)
	await key(KEY_2)
	check(await until(func() -> bool: return Game.hp > 3, 3.0), "2 eats the bread that hangs on the belt: %s" % [[Game.belt, Game.count("bread"), main.hud.talk_state, main.hud.sel_item, Game.player.eat_cd, main.hud.mode, said.slice(-2)]])
	Game.hp = Game.max_hp()
	Game.crowd_size = folk
	Crowd.start()

func people() -> void:
	var hud: Hud = main.hud
	hud.show_tab("settings")
	for i in Hud.TABS.size():
		await click(mid(hud.tab_buttons[Hud.TABS[i][0]]))
		check(hud.tab == Hud.TABS[i][0] and hud.side.visible, "the ribbon for " + Hud.TABS[i][0])
	await click(mid(hud.tab_buttons["settings"]))
	check(not hud.side.visible, "the same ribbon again shuts the page")
	await key(KEY_F3)
	check(hud.tab == "stats" and hud.side.visible, "F3 opens what you know")
	await click(mid(hud.panels.skill_cells["mining"][0]))
	check(hud.windows.win_name == "guide", "click a skill for its guide")
	await press_button("X")
	check(not hud.windows.any_open(), "X closes a window")
	await key(KEY_M)
	check(hud.windows.win_name == "map", "M opens the map")
	await key(KEY_ESCAPE)
	check(not hud.windows.any_open(), "Escape closes it")
	# Talk
	var g := closest("guide")
	await jump(beside(g))
	var spoke := false
	for go in 3:
		await click_entity(g, "Talk-to")
		spoke = await until(func() -> bool: return hud.talk_state != "", 4.0)
		if spoke: break
	check(spoke, "click a person to talk")
	var steps := 0
	while hud.talk_state != "" and steps < 40:
		steps += 1
		if hud.talk_state == "say": await press_button("Go on")
		else: await click(mid(button(hud.talk_options[-1])))
		await frames(4)
	check(steps > 1 and steps < 40 and not hud.chat_over.visible, "click through a whole conversation, %d steps" % steps)
	# Bank
	var booth := closest("bank_booth")
	await jump(beside(booth))
	await click_entity(booth, "Bank")
	check(await until(func() -> bool: return hud.windows.win_name == "bank", 6.0), "click a bank booth")
	var n := Game.count("bread")
	await click(mid(slot_of("bread")))
	check(Game.count("bread") < n and Game.bank_index("bread") >= 0, "click to deposit")
	n = Game.count("bread")
	await frames(3)
	await click(mid(slot_of("bread", hud.windows.win)), MOUSE_BUTTON_RIGHT)
	await menu_pick("Withdraw-1")
	check(Game.count("bread") == n + 1 and hud.windows.win_name == "bank", "right-click to withdraw one, and the bank stays open")
	await press_button("X")
	# Shop
	var tr := closest("trader")
	await jump(beside(tr))
	if await click_entity(tr, "Talk-to", MOUSE_BUTTON_RIGHT):
		await menu_pick("Trade")
		check(await until(func() -> bool: return hud.windows.win_name == "shop", 6.0), "right-click a trader to trade")
		Game.add_item("coins", 500)
		await frames(3)
		var it: ItemSlot = hud.windows.win.find_children("*", "ItemSlot", true, false)[0]
		var bought := it.item
		n = Game.count(bought)
		await click(mid(it), MOUSE_BUTTON_RIGHT)
		await menu_pick("Buy 1")
		check(Game.count(bought) == n + 1, "buy one from the shop")
		await press_button("X")
	# Smithing window
	Game.add_item("bronze_bar", 3)
	var an := closest("anvil")
	await jump(beside(an))
	await click_entity(an, "Smith")
	check(await until(func() -> bool: return hud.windows.win_name == "make", 6.0), "click an anvil")
	if hud.windows.win_name == "make":
		await press_button("1")
		var first: Button = hud.windows.win.find_children("*", "GridContainer", true, false)[0].get_child(0)
		await click(mid(first))
		check(await until(func() -> bool: return Game.has("bronze_dagger"), 10.0), "click an item to smith it")

func fight() -> void:
	var c := closest("chicken")
	await jump(beside(c))
	# The hen walks about and the camera is still settling, so a click can miss. Try again like a person would.
	var hit := false
	for go in 3:
		await click_entity(c, "Attack")
		hit = await until(func() -> bool: return Game.player.fighting or c.dead, 4.0)
		if hit: break
	check(hit, "click a chicken to fight it")
	check(await until(func() -> bool:
		if Game.player.target == null and not c.dead: Game.player.interact(c, "Attack")
		return c.dead, 60.0), "the chicken loses")
	main.hud.show_tab("inv")
	await key(KEY_F5)
	var style := Game.combat_style
	for b: Button in main.hud.panels.tabs["combat"].find_children("*", "Button", true, false):
		if b.text == "Cross": await click(mid(b)); break
	check(Game.combat_style == 1 and style == 0, "click a mood")
	await key(KEY_F7)
	Game.add_item("air_rune", 20); Game.add_item("mind_rune", 20)
	c = closest("cow")
	await jump(beside(c) + Vector2i(0, 0))
	await click(mid(main.hud.panels.tabs["magic"].find_children("*", "SpellCell", true, false).filter(func(q: SpellCell) -> bool: return q.spell.id == "air_strike")[0]))
	if main.hud.sel_spell == "": main.hud.sel_spell = "air_strike"; check(false, "click a spell to pick it")
	var runes := Game.count("mind_rune")
	for go in 3:
		await frames(4)
		if main.hud.sel_spell == "": await click(mid(main.hud.panels.tabs["magic"].find_children("*", "SpellCell", true, false).filter(func(q: SpellCell) -> bool: return q.spell.id == "air_strike")[0]))
		await click(main.cam.unproject_position(c.pick_box().get_center()))
		if await until(func() -> bool: return Game.count("mind_rune") < runes, 6.0): break
	check(Game.count("mind_rune") < runes, "click a spell, then a monster, to cast it")
	Game.player.stop()

func save() -> void:
	await jump(Vector2i(63, 65))
	Game.hud.close_windows()
	var xp: float = Game.xp.woodcutting
	var bread := Game.count("bread")
	main.hud.show_tab("inv")
	await key(KEY_F8)
	await press_button("Save and quit to title")
	await frames(12)
	main = get_tree().current_scene
	check(main.hud.title != null and not main.playing, "quit to the title screen")
	check(main.hud.title.find_children("*", "LineEdit", true, false).is_empty() and button(">") == null, "somebody who has a character isn't asked to make one")
	check(main.hud.title.find_children("*", "Label", true, false).any(func(l: Label) -> bool: return l.text == "Wanda"), "they're shown the one they have")
	await press_button("Continue")
	check(main.playing and Game.player_name == "Wanda" and Game.xp.woodcutting == xp and Game.count("bread") == bread, "Continue brings everything back")
	check(Game.message.get_connections().size() == 2 and Game.xp_gained.get_connections().size() == 1, "no left-over listeners from the last session")
	await click(mid(slot_of("bread") if slot_of("bread") else main.hud.compass))
	await until(func() -> bool: return main.focus.distance_to(Game.player.position) < 1.3, 3.0)
	# Somebody may be standing on the tile, or step on to it just as the click lands, and then it would talk to them.
	var went := false
	for step: Vector2i in [Vector2i(2, 1), Vector2i(-2, 1), Vector2i(2, -1), Vector2i(-2, -1), Vector2i(0, 2)]:
		await until(func() -> bool: return main.focus.distance_to(Game.player.position) < 0.6, 3.0)
		var t: Vector2i = Game.player.tile + step
		var at: Vector2 = main.cam.unproject_position(Vector3(t.x + 0.5, main.world.map.height(t.x + 0.5, t.y + 0.5), t.y + 0.5))
		if main.menu_for(at)[0].verb != "Walk here": continue
		await click(at)
		if await until(func() -> bool: return Game.player.tile == t, 5.0): went = true; break
	check(went, "walking still works after loading")
	main.hud.show_tab("inv")
	await key(KEY_F8)
	await press_button("Save and quit to title")
	await frames(12)
	main = get_tree().current_scene
	await press_button("New game")
	check(not main.playing and button("Back to Wanda") != null, "New game makes somebody new, and there's a way back")
	await press_button("Back to Wanda")
	check(button("Continue") != null, "the way back works")
	await press_button("New game")
	await press_button("Play")
	check(not main.playing, "New game asks first when there is a save")
	await press_button(Fingers.words("Click again to replace Wanda"))
	check(main.playing and Game.xp.woodcutting == 0.0, "New game starts over")
	# A damaged save must not crash or wipe anything.
	main.playing = false
	var f := FileAccess.open(Game.SAVE_PATH, FileAccess.WRITE); f.store_string("{broken"); f.close()
	# There is a second copy, from the start of the visit. Without that one too, the game has to say no.
	check(Game.load_game(), "a damaged save is put right from the older copy")
	DirAccess.remove_absolute(Game.SAVE_PATH + ".old")
	get_tree().reload_current_scene()
	await frames(12)
	main = get_tree().current_scene
	await press_button("Continue")
	check(not main.playing and main.hud.title != null, "a damaged save is refused with a message")

func spot(pid: String) -> WorldObject: return main.world.objects.filter(func(o: WorldObject) -> bool: return o.id == "house_spot" and o.data.pid == pid)[0]

## Buys the house, builds a chair and sits in it, using only the mouse.
func build() -> void:
	var hud: Hud = main.hud
	Game.inv.fill(null)
	for i: Array in [["coins", 1200], ["hammer", 1], ["saw", 1], ["nails", 10], ["normal_logs", 3]]: Game.add_item(i[0], i[1])
	var mill := closest("sawmill")
	await jump(beside(mill))
	await click_entity(mill, "Saw")
	check(await until(func() -> bool: return hud.windows.win_name == "make", 6.0), "click the sawmill")
	if hud.windows.win_name == "make":
		await click(mid(hud.windows.win.find_children("*", "GridContainer", true, false)[0].get_child(0)))
		check(await until(func() -> bool: return Game.has("normal_plank"), 10.0), "saw a plank")
	Game.player.stop()
	hud.close_windows()
	Game.add_item("normal_plank", 3)
	await jump(Vector2i(70, 42))
	await click_entity(closest("house_door"), "Open-up")
	check(await until(func() -> bool: return hud.talk_state == "choose", 6.0), "the notice asks if you want to buy")
	await press_button("Yes.")
	check(House.owned("parlour"), "buy the house with a click")
	await jump(Vector2i(70, 37))
	await jump(Vector2i(70, 42))
	await click_entity(closest("house_plans"), "Look-at-the-plans")
	check(await until(func() -> bool: return hud.windows.win_name == "plans", 6.0), "click the plans")
	var card: Button = null
	for b: Button in hud.windows.win.find_children("*", "Button", true, false): if card == null and "Crude chair" in b.tooltip_text: card = b
	check(card != null, "a chair is one of them")
	if card: await click(mid(card))
	check(await until(func() -> bool: return hud.windows.win_name == "build", 6.0), "click the chair")
	await jump(Vector2i(70, 37))
	hud.windows.open_build(spot("chair"))
	await press_button("Build")
	check(await until(func() -> bool: return House.tier("chair") == 1, 8.0), "press Build to make a chair")
	check(await until(func() -> bool: return Placing.on(), 4.0), "and it wants to know where")
	var goes := Vector2i(71, 38)
	await click(ground(goes))
	# The first tap shows how it would stand there, and the second puts it down.
	if fingers: check(Placing.on() and Placing.one.at == goes, "a tap shows where it would stand"); await click(ground(goes))
	check(await until(func() -> bool: return not Placing.on(), 4.0) and House.place_of("chair")[0] == goes.x and House.place_of("chair")[1] == goes.y, "a click puts it down: %s" % [House.place_of("chair")])
	if await click_entity(spot("chair"), "Sit-in", MOUSE_BUTTON_RIGHT): await menu_pick("Move")
	check(await until(func() -> bool: return Placing.on(), 4.0), "it can be picked up again")
	await press_button("Turn it"); check(Placing.on() and Placing.one.rot != House.place_of("chair")[2], "and turned round")
	await key(KEY_ESCAPE); check(not Placing.on() and House.place_of("chair")[0] == goes.x, "and left where it was")
	Game.energy = 20.0
	await click_entity(spot("chair"), "Sit-in")
	check(await until(func() -> bool: return Game.energy > 26.0, 8.0), "click the chair to sit in it")
	Game.player.stop()
	if await click_entity(spot("chair"), "Sit-in", MOUSE_BUTTON_RIGHT): await menu_pick("Upgrade")
	check(await until(func() -> bool: return hud.windows.win_name == "build", 6.0), "right-click to upgrade")
	hud.close_windows()

## Lays a snare from the bag, then checks it, and nets a butterfly.
## Talking: with the keyboard, with the mouse, and with a finger.
func talk() -> void:
	var p: Player = Game.player
	var l: ChatLine = main.hud.line
	check(l.is_visible_in_tree() and not l.busy() and l.box.placeholder_text == ("Tap here to talk" if fingers else "Press Enter to talk"), "there's somewhere to talk")
	await key(KEY_ENTER); check(l.busy() and main.hud.typing() and l.box.text == "", "Enter begins")
	var yaw: float = main.yaw; await write("wad g 12")
	check(l.box.text == "wad g 12" and main.yaw == yaw and not main.hud.windows.any_open(), "letters are only letters: '%s'" % l.box.text)
	await key(KEY_ENTER); check(p.overhead == "wad g 12" and not l.busy() and l.box.text == "", "Enter says it, and gives the keys back")
	await key(KEY_T); check(l.busy() and l.box.text == "", "T begins as well")
	await write("no"); await key(KEY_ESCAPE); check(not l.busy() and l.box.text == "" and p.overhead != "no", "Escape thinks better of it")
	await click(mid(l)); check(l.busy() and l._send.visible, "a click begins")
	await write("by mouse"); await click(mid(l._send)); check(p.overhead == "by mouse" and not l.busy(), "Send says it: %s" % p.overhead)
	await click(mid(l)); await write("half"); var from := p.tile; await click(ground(p.tile + Vector2i(-3, 1)))
	check(not l.busy() and await until(func() -> bool: return p.tile != from, 4.0), "a click on the world gives the keys back, and walks")
	p.stop(); l.box.clear()
	# A room with somebody in it, without a line to anywhere.
	var t := Together.one
	t.state = "in"; t.code = "MVR234"
	t.hear({"t": "you", "id": 1, "who": [{"id": 2, "name": "Tamsin", "at": [p.tile.x + 1, p.tile.y], "look": {}, "gear": {}}]})
	await frames(4); check(main.hud.strip.visible and not main.hud.strip.get_global_rect().intersects(l.get_global_rect()), "the friends' buttons and the talking line are beside each other")
	FriendsView.open(); await frames(3); await press_button("Say something"); check(l.busy() and not main.hud.windows.any_open(), "the talking line doesn't lie on top of a page"); await key(KEY_ESCAPE)
	await press_button("Say"); check(l.busy(), "the Say button begins"); await write("hi tamsin"); await key(KEY_ENTER)
	check(p.overhead == "hi tamsin" and not main.hud.chat.lines.any(func(x: Array) -> bool: return "Nobody" in x[0] and x[2] < 1.0), "and is heard")
	var n: int = main.hud.chat.lines.size(); t.hear({"t": "say", "id": 2, "s": "Hello"}); check(main.hud.chat.lines[-1][0] == "Tamsin: Hello" and main.hud.chat.lines.size() == n + 1, "what a friend says is in the notes")
	t.leave(); await frames(4)
	await tap(mid(l)); check(l.busy() and l.global_position.y < 120.0, "on a phone it goes to the top, out from under the keyboard: %s" % l.global_position)
	await write("thumbs"); await tap(mid(l._send)); await frames(3); check(p.overhead == "thumbs" and not l.busy() and l.global_position.y > 400.0, "and comes back: %s" % l.global_position)
	# The keyboard of a phone makes a tap on a box arrive twice: once in the box, and once in the world behind it.
	p.stop(); await frames(3); from = p.tile
	var twice := func(at: Vector2) -> void:
		var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = true; e.position = at; main._unhandled_input(e)
	await tap(mid(l)); twice.call(mid(l)); await frames(20); check(l.busy() and p.path.is_empty() and p.tile == from, "a tap on the talking line doesn't walk"); l.leave(); await frames(3)
	FriendsView.open(); await frames(3)
	var code: LineEdit = main.hud.windows.find_children("*", "LineEdit", true, false)[0]
	await tap(mid(code)); twice.call(mid(code)); await frames(3); check(main.hud.windows.any_open() and code.has_focus(), "a tap on the box for the code doesn't shut the page")
	main.hud.close_windows(); Fingers.used = false

## Everything that stands still is drawn as one, and whatever changes comes out of it again.
func still() -> void:
	var w: World = main.world
	await jump(Vector2i(60, 66)); w.finish_drawing(); await frames(10)
	var near: Array = w.objects.filter(func(o: WorldObject) -> bool: return o.is_inside_tree() and o.dist(Game.player.tile) < 40)
	var joined: Array = near.filter(func(o: WorldObject) -> bool: return not o._joined.is_empty())
	check(joined.size() > near.size() * 0.7 and joined.all(func(o: WorldObject) -> bool: return not o.mi.visible), "%d of %d objects are drawn together" % [joined.size(), near.size()])
	check(near.all(func(o: WorldObject) -> bool: return not o._joined.is_empty() or o.mi.visible), "and none is left out")
	var corners := func(q: Array) -> PackedVector3Array: return (q[0].surface_get_arrays(q[1])[Mesh.ARRAY_VERTEX] as PackedVector3Array).slice(q[2], q[2] + q[3])
	var tree: WorldObject = joined.filter(func(o: WorldObject) -> bool: return o.def.stump != "")[0]
	var other: WorldObject = joined.filter(func(o: WorldObject) -> bool: return o != tree and o.chunk == tree.chunk)[0]
	var was: Array = tree._joined.duplicate(); var beside: PackedVector3Array = corners.call(other._joined[0])
	var box := AABB(corners.call(was[0])[0], Vector3.ZERO); for v: Vector3 in corners.call(was[0]): box = box.expand(v)
	check(box.size.y > 0.5 and box.grow(1.2).has_point(tree.position - Vector3(tree.tile.x / 16 * 16, 0, tree.tile.y / 16 * 16) + Vector3.UP * 0.5), "a tree is where it should be: %s, %s" % [box, tree.position])
	tree.deplete(5); await frames(3)
	check(tree.mi.visible and tree._joined.is_empty() and was.all(func(q: Array) -> bool: return Array(corners.call(q)).all(func(v: Vector3) -> bool: return v == Vector3.ZERO)), "a tree that's cut down is gone, and its stump is there")
	check(corners.call(other._joined[0]) == beside, "and nothing else has moved")
	var bench: WorldObject = joined.filter(func(o: WorldObject) -> bool: return o != tree and o != other)[0]
	was = bench._joined.duplicate(); bench.visible = false; await frames(2)
	check(bench._joined.is_empty() and corners.call(was[0])[0] == Vector3.ZERO, "something that's hidden is hidden"); bench.visible = true

func hunt() -> void:
	Game.inv.fill(null)
	Game.add_item("bird_snare"); Game.add_item("butterfly_net"); Game.add_item("butterfly_jar", 9)
	Game.xp.hunter = float(DB.xp_for(60))
	main.hud.show_tab("inv")
	await jump(Vector2i(39, 78))
	await click(mid(slot_of("bird_snare")))
	check(await until(func() -> bool: return Hunter.active_traps().size() == 1, 8.0), "click a bird table in the satchel to set it out")
	if Hunter.active_traps().is_empty(): return
	var o := Hunter.active_traps()[0]
	check(await until(func() -> bool:
		if o.trap == "down": Hunter.arm(o)
		return o.trap == "full", 45.0), "somebody comes")
	Game.player.stop()
	await until(func() -> bool: return main.focus.distance_to(Game.player.position) < 1.3, 3.0)
	await click_entity(o, "Greet")
	check(await until(func() -> bool: return Game.has("raw_bird"), 8.0), "click it to say hello")
	var b := closest("emberwing")
	for i in 12:
		if Game.has("ember_wing"): break
		b = closest("emberwing")
		await jump(b.tile + Vector2i(0, 1) if not main.world.is_blocked(b.tile + Vector2i(0, 1)) else b.tile)
		await click(main.cam.unproject_position(b.pick_box().get_center()))
		await until(func() -> bool: return Game.has("ember_wing"), 2.5)
	check(Game.has("ember_wing"), "click a butterfly to catch it")

## Boards the raft, steers it with clicks, and docks again.
func sail() -> void:
	var hud: Hud = main.hud
	var b: Boat = main.world.boat
	Sailing.give_raft()
	await jump(Vector2i(70, 115))
	main.yaw = 0.0; main.zoom = 14.0
	await click_entity(closest("mooring"), "Board")
	check(await until(func() -> bool: return Game.aboard, 8.0), "click the mooring to board")
	check(hud.sea_panel.visible, "the sailing panel appears")
	await until(func() -> bool: return main.focus.distance_to(Game.player.position) < 1.5, 3.0)
	var from := b.at
	await click(main.cam.unproject_position(Vector3(b.at.x + 5, -0.3, b.at.y + 4)))
	check(await until(func() -> bool: return b.at.distance_to(from) > 4.0, 10.0), "click the water to sail, at %s from %s" % [b.at, from])
	await press_button("Stop")
	check(b.way.is_empty(), "the Stop button works")
	await press_button("Chart")
	check(hud.windows.win_name == "map", "the Chart button opens the sea chart")
	var mv: MapView = hud.windows.win.find_children("*", "MapView", true, false)[0]
	await click(mv.global_position + mv.spot(110, 122))
	check(not b.way.is_empty() and b.way[-1].distance_to(Vector2(110, 122)) < 4.0, "click the chart to set a course")
	await press_button("X")
	check(await until(func() -> bool: return b.gust > 0, 25.0), "a gust blows")
	var xp: float = Game.xp.sailing
	await press_button("Trim sails!")
	check(Game.xp.sailing > xp and b.boost > 0, "press Trim sails to catch the wind")
	p_course(Sailing.berth("gull"))
	check(await until(func() -> bool: return Sailing.near_port() == "gull", 40.0), "reach Gull Rock")
	await press_button("Dock")
	check(await until(func() -> bool: return not Game.aboard, 8.0) and Game.player.tile == Sailing.land("gull") and not hud.sea_panel.visible, "press Dock to go ashore")
	await until(func() -> bool: return main.focus.distance_to(Game.player.position) < 1.5, 3.0)
	await click_entity(b, "Board")
	check(await until(func() -> bool: return Game.aboard, 6.0), "click the boat itself to board")

func p_course(t: Vector2i) -> void: Game.player.walk_to(t)

## Bank tabs by dragging, a typed amount, the map with the wheel, and the game at a bigger interface size.
func ui() -> void:
	var hud: Hud = main.hud
	Game.bank_add("shark", 20)
	Game.bank_add("coins", 500)
	var booth := closest("bank_booth")
	await jump(beside(booth))
	await click_entity(booth, "Bank")
	await until(func() -> bool: return hud.windows.win_name == "bank", 6.0)
	var from := mid(hud.windows.bank_grid.get_child(0))
	var to: Vector2 = mid(hud.windows._tab_bar.get_child(1))
	await drag(from, to)
	check(int(Game.bank[Game.bank_index("shark")].get("tab", 0)) == 1, "drag an item on to a new tab")
	var x: LineEdit = null
	for l: LineEdit in hud.windows.win.find_children("*", "LineEdit", true, false): if l.placeholder_text == "X": x = l
	await click(mid(x))
	await key(KEY_7, 55)
	check(hud.panels.bank_mode == 7, "type an amount, got %d" % hud.panels.bank_mode)
	await click(mid(hud.windows.bank_grid.get_child(0)))
	check(Game.count("shark") == 7, "take out that many, got %d" % Game.count("shark"))
	await key(KEY_ESCAPE); await key(KEY_ESCAPE)
	hud.close_windows()
	await key(KEY_M)
	var m: MapView = hud.windows.win.find_children("*", "MapView", true, false)[0]
	var z := m.zoom
	await click(mid(m), MOUSE_BUTTON_WHEEL_UP)
	check(m.zoom > z, "the wheel zooms the map")
	var was := m.middle
	await drag(mid(m), mid(m) + Vector2(60, 40))
	check(m.middle.distance_to(was) > 3.0 and Game.player.path.is_empty(), "dragging moves the map and not the player")
	await key(KEY_ESCAPE)
	hud.show_tab("inv")
	await click(mid(hud.tab_buttons["quests"]))
	for t: String in ["Quilts", "Log", "Quests"]: await press_button(t)
	check(hud.panels.journal == "quests", "the journal's three lists")
	await press_button("What next?")
	check(hud.windows.win_name == "next", "the list of what to do next opens")
	await press_button("Show")
	check(hud.windows.win_name != "next", "and shows more about something")
	hud.close_windows()
	Settings.write("ui_size", 125)
	Settings.apply()
	await frames(6)
	hud.show_tab("stats")
	await click(mid(hud.tab_buttons["inv"]) * (1.0 if fingers else 1.25))
	check(hud.tab == "inv", "tabs work at 125%")
	await jump(Vector2i(63, 70))
	var t := Game.player.tile + Vector2i(1, 2)
	await click(main.cam.unproject_position(Vector3(t.x + 0.5, main.world.map.height(t.x + 0.5, t.y + 0.5), t.y + 0.5)) * 1.25)
	check(await until(func() -> bool: return Game.player.tile == t, 5.0), "walking works at 125%%, ended at %s, not %s" % [Game.player.tile, t])
	Settings.write("ui_size", 100)
	Settings.apply()

# ---------------------------------------------------------------- fingers
func finger(i: int, at: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = get_viewport().get_screen_transform() * at
	e.pressed = down
	Input.parse_input_event(e)
	await frames(1 if down else 4)

func slide(i: int, a: Vector2, b: Vector2, steps := 8) -> void:
	for k in steps:
		var e := InputEventScreenDrag.new()
		e.index = i
		e.position = get_viewport().get_screen_transform() * a.lerp(b, (k + 1) / float(steps))
		e.relative = get_viewport().get_screen_transform().basis_xform((b - a) / steps)
		Input.parse_input_event(e)
		await frames(1)

func tap(at: Vector2) -> void: await finger(0, at, true); await finger(0, at, false)
func hold(at: Vector2) -> void: await finger(0, at, true); await until(func() -> bool: return main.hud.menu_open(), 3.0); await finger(0, at, false)
func ground(t: Vector2i) -> Vector2: return main.cam.unproject_position(Vector3(t.x + 0.5, main.world.map.height(t.x + 0.5, t.y + 0.5), t.y + 0.5))

func touch() -> void:
	var p: Player = Game.player
	var hud: Hud = main.hud
	for scale: int in [100, 125]:
		Settings.write("ui_size", scale)
		Settings.apply()
		await frames(8)
		await jump(Vector2i(65, 68))
		var t := p.tile
		for go in 5:
			# People wander about here, and a tap on one of them is a word with them and not a walk.
			hud.close_windows()
			for d: Vector2i in [Vector2i(-2, 1), Vector2i(2, 1), Vector2i(-1, 2), Vector2i(1, 2), Vector2i(0, 2)]:
				t = p.tile + d
				var l: Array = main.menu_for(ground(t))
				if not l.is_empty() and l[0].verb == "Walk here" and not main.world.is_blocked(t): break
			await tap(ground(t))
			if await until(func() -> bool: return p.tile == t, 4.0): break
		check(p.tile == t, "a tap walks, at %d%%: %s not %s" % [scale, p.tile, t])
		p.stop()
		var yaw: float = main.yaw
		var from := p.tile
		await finger(0, Vector2(300, 260), true)
		await slide(0, Vector2(300, 260), Vector2(420, 260))
		await finger(0, Vector2(420, 260), false)
		check(absf(main.yaw - yaw) > 10.0 and p.tile == from and p.path.is_empty(), "a drag turns the camera and nobody walks, at %d%%" % scale)
		main.yaw = 0.0
		main.zoom = 13.0
		await finger(0, Vector2(300, 260), true)
		await finger(1, Vector2(400, 260), true)
		await slide(1, Vector2(400, 260), Vector2(560, 260))
		await finger(1, Vector2(560, 260), false)
		await finger(0, Vector2(300, 260), false)
		check(main.zoom < 10.0 and p.path.is_empty(), "two fingers zoom, to %.1f, at %d%%" % [main.zoom, scale])
		main.zoom = 13.0
		await frames(20)
		await hold(ground(p.tile + Vector2i(1, 1)))
		check(hud.menu_open(), "press and hold opens the menu, at %d%%" % scale)
		await tap(Vector2(hud.menu.position.x - 70, hud.menu.position.y + 10))
		check(not hud.menu_open() and p.path.is_empty(), "a tap beside it only puts it away, at %d%%" % scale)
		hud.show_tab("stats")
		await tap(mid(hud.tab_buttons["inv"]))
		check(hud.tab == "inv", "tabs can be tapped, at %d%%" % scale)
	Settings.write("ui_size", 100)
	Settings.apply()
	await frames(8)
	# The bag: hold for the menu and pick from it, and drag one thing on to another square.
	Game.inv.fill(null)
	Game.add_item("bread")
	Game.inv_changed.emit()
	await frames(4)
	await hold(mid(slot_of("bread")))
	check(hud.menu_open(), "hold on an item for its menu")
	for i in hud.menu.list.size():
		if hud.menu.list[i].verb == "Drop": await tap(hud.menu.spot(i)); break
	check(await until(func() -> bool: return not Game.has("bread"), 3.0), "and pick Drop from it")
	Game.add_item("bread")
	Game.inv_changed.emit()
	await frames(4)
	var a := mid(slot_of("bread"))
	await finger(0, a, true)
	await slide(0, a, mid(hud.belt.loops[7]))
	await finger(0, mid(hud.belt.loops[7]), false)
	check(Game.belt[7] == "item:bread" and Game.has("bread"), "drag something on to the belt with a finger: %s" % [Game.belt])
	# The map: one finger moves it.
	hud.windows.open_map("world")
	await frames(4)
	var m: MapView = hud.windows.win.find_children("*", "MapView", true, false)[0]
	var was := m.middle
	await finger(0, mid(m), true)
	await slide(0, mid(m), mid(m) + Vector2(70, 40))
	await finger(0, mid(m) + Vector2(70, 40), false)
	check(m.middle.distance_to(was) > 3.0 and p.path.is_empty(), "one finger moves the map")
	var z := m.zoom
	await finger(0, mid(m) - Vector2(30, 0), true)
	await finger(1, mid(m) + Vector2(30, 0), true)
	await slide(1, mid(m) + Vector2(30, 0), mid(m) + Vector2(120, 0))
	await finger(1, mid(m) + Vector2(120, 0), false)
	await finger(0, mid(m) - Vector2(30, 0), false)
	check(m.zoom > z, "and two zoom it")
	hud.close_windows()
	# Holding on something shows what can be done with it, and what a mouse would be told by resting on it.
	hud.show_tab("inv")
	Game.inv.fill(null)
	Game.add_item("bronze_platebody")
	await frames(6)
	var fg: Fingers = main.get_children().filter(func(n: Node) -> bool: return n is Fingers)[0]
	await hold(mid(slot_of("bronze_platebody")))
	check(await until(func() -> bool: return hud.menu_open() and is_instance_valid(fg._tip) and fg._tip.size.y > 60.0, 3.0), "holding an item opens its menu, and the card about it")
	if is_instance_valid(fg._tip): check(not fg._tip.get_global_rect().intersects(hud.menu.get_global_rect()) and get_viewport().get_visible_rect().encloses(fg._tip.get_global_rect()), "side by side, and both on the screen: %s %s" % [fg._tip.get_global_rect(), hud.menu.get_global_rect()])
	check(hud.menu.get_global_rect().grow(40).has_point(mid(slot_of("bronze_platebody"))), "the menu is where the finger is")
	await tap(ground(p.tile + Vector2i(-3, 0)))
	check(await until(func() -> bool: return not hud.menu_open() and not is_instance_valid(fg._tip), 2.0), "and a tap beside them puts both away")
	# A list of buttons scrolls under a finger, and nothing in it is pressed.
	hud.show_tab("inv")
	await tap(mid(hud.tab_buttons["quests"]))
	await frames(6)
	var list: ScrollContainer = hud.panels.tabs["quests"].find_children("*", "ScrollContainer", true, false)[0]
	var c := mid(list)
	await finger(0, c + Vector2(-20, 60), true)
	await frames(2)
	await slide(0, c + Vector2(-20, 60), c + Vector2(-20, -70))
	await finger(0, c + Vector2(-20, -70), false)
	check(list.scroll_vertical > 60 and hud.windows.win == null, "a finger scrolls a list, by %d" % list.scroll_vertical)
	# A flick runs on. The next touch stops it, and presses nothing. A finger that rests first doesn't flick.
	hud.windows.open_exchange()
	await frames(10)
	var many: ScrollContainer = null
	for l: ScrollContainer in hud.windows.win.find_children("*", "ScrollContainer", true, false):
		if many == null or l.get_v_scroll_bar().max_value > many.get_v_scroll_bar().max_value: many = l
	c = mid(many)
	await finger(0, c + Vector2(0, 60), true)
	await slide(0, c + Vector2(0, 60), c + Vector2(0, -60), 5)
	await finger(0, c + Vector2(0, -60), false)
	var gone := many.scroll_vertical
	check(await until(func() -> bool: return many.scroll_vertical > gone + 20, 2.0), "a flick runs on, from %d to %d" % [gone, many.scroll_vertical])
	var picked: int = hud.windows.win.get_instance_id()
	await finger(0, c, true)
	gone = many.scroll_vertical
	await finger(0, c, false)
	await frames(8)
	check(many.scroll_vertical == gone and hud.windows.win != null and hud.windows.win.get_instance_id() == picked, "a touch stops it, at %d, and presses nothing" % gone)
	hud.close_windows()

func drag(a: Vector2, b: Vector2) -> void:
	if fingers:
		await finger(0, a, true)
		await slide(0, a, b)
		await finger(0, b, false)
		return
	await move(a)
	await press(a)
	for i in 8:
		var e := InputEventMouseMotion.new()
		e.position = a.lerp(b, (i + 1) / 8.0)
		e.global_position = e.position
		e.relative = (b - a) / 8.0
		e.button_mask = MOUSE_BUTTON_MASK_LEFT
		Input.parse_input_event(e)
		await frames(2)
	await press(b, MOUSE_BUTTON_LEFT, false)
	await frames(3)

func write(t: String) -> void: for ch in t: await key(OS.find_keycode_from_string(ch.to_upper()) if ch != " " else KEY_SPACE, ch.unicode_at(0))

## The Exchange, with a real mouse, a real keyboard, and then a finger.
func market() -> void:
	var hud: Hud = main.hud
	Game.offers.fill(null)
	for i in Game.INV_SIZE: Game.inv[i] = null
	Game.add_item("coins", 500)
	Game.add_item("shark", 4)
	Game.bank_add("coins", 900000)
	Game.bank_add("coal", 77)
	hud.open_exchange()
	await frames(6)
	var m: ExchangeView = hud.windows.market
	var cell := func(i: int) -> Vector2: return m._cells.global_position + m._cells.spot(i).get_center()
	check(m.found.size() > 800, "everything is there: %d" % m.found.size())
	# The wheel, then the scroll bar to the very bottom, and the last thing in the list.
	for k in 4: await press(mid(m._scroll), MOUSE_BUTTON_WHEEL_DOWN); await press(mid(m._scroll), MOUSE_BUTTON_WHEEL_DOWN, false)
	check(m._scroll.scroll_vertical >= 500, "four turns of the wheel are a dozen rows: %d" % m._scroll.scroll_vertical)
	m._scroll.scroll_vertical = 0
	await frames(2)
	var bar := m._scroll.get_v_scroll_bar().get_global_rect()
	await drag(bar.position + Vector2(bar.size.x / 2.0, 6), bar.position + Vector2(bar.size.x / 2.0, bar.size.y + 20))
	check(m._scroll.scroll_vertical + m._scroll.size.y >= m._cells.size.y - 1.0, "the scroll bar goes to the end: %d of %d" % [m._scroll.scroll_vertical, m._cells.size.y])
	var last: String = m.found[-1]
	await click(cell.call(m.found.size() - 1))
	check(m.offer.get("id", "") == last, "the last of them can be clicked: %s, got %s" % [last, m.offer.get("id", "nothing")])
	await press_button("Back to the list")
	check(m.offer.is_empty() and m._browse.visible, "and back")
	# Typing, clicking the first, typing how many.
	await click(mid(m._box))
	var yaw: float = main.yaw
	await write("logs yew")
	check(m._box.text == "logs yew" and m.found.size() > 0 and m.found[0] == "yew_logs", "typing finds it: \"%s\" %s" % [m._box.text, m.found.slice(0, 3)])
	check(absf(main.yaw - yaw) < 0.01, "and doesn't turn the camera")
	await click(cell.call(0))
	check(m.offer.get("id", "") == "yew_logs", "a click picks it")
	# Nobody wants the keyboard of a phone to jump up by itself, so there you tap the box first.
	if fingers: await click(mid(m._parts.qty))
	await write("250")
	check(int(m.offer.get("qty", 0)) == 250, "how many can be typed straight away: %d" % m.offer.get("qty", 0))
	await click(mid(m._parts.go))
	check(Game.offers[0] != null and Game.offers[0].id == "yew_logs" and int(Game.offers[0].qty) == 250, "one click places it")
	check(m._browse.visible and m._box.text == "logs yew", "and the list is back as it was")
	# Enter takes the best match.
	await click(mid(m._box))
	for k in 12: await key(KEY_BACKSPACE)
	await write("shrak")
	await key(KEY_ENTER)
	check(m.offer.get("id", "") == "shark", "Enter takes the best match, spelled badly: %s" % m.offer.get("id", "nothing"))
	await press_button("Back to the list")
	if fingers: await click(mid(m._box))
	for k in 12: await key(KEY_BACKSPACE)
	# Selling, out of the bank.
	await press_button("Sell")
	check(m.found.has("coal") and m.found.has("shark") and m.found.size() == 2, "what you have is listed: %s" % [m.found])
	await click(cell.call(m.found.find("coal")))
	check(int(m.offer.qty) == 77, "all of it to begin with")
	await click(mid(m._parts.go))
	check(Game.offers[1] != null and Game.offers[1].id == "coal" and Game.owned("coal") == 0, "coal sold out of the bank")
	# Clicking something in the bag.
	var at := -1
	for i in Game.INV_SIZE: if Game.inv[i] != null and Game.inv[i].id == "shark": at = i; break
	await click(mid(hud.panels.tabs["inv"].find_children("*", "ItemSlot", true, false).filter(func(s: ItemSlot) -> bool: return s.index == at)[0]))
	check(m.offer.get("id", "") == "shark" and not m.buying and int(m.offer.qty) == 4, "a click in the bag offers it")
	await press_button("-1")
	await click(mid(m._parts.go))
	check(Game.offers[2] != null and int(Game.offers[2].qty) == 3 and Game.count("shark") == 1, "three of four grinners")
	# Collecting, while things are being sold.
	check(await until(func() -> bool: return not m._all.disabled, 20.0), "something sells")
	await press_button("Take all")
	check(Game.offers.all(func(o: Variant) -> bool: return o == null or (int(o.gold) == 0 and int(o["items"]) == 0) or int(o.done) < int(o.qty)), "and is collected")
	# By touch.
	await press_button("Buy")
	m.query = ""
	m._box.text = ""
	m.fill()
	await frames(3)
	var c := mid(m._scroll)
	await finger(0, c + Vector2(0, 80), true)
	await frames(2)
	await slide(0, c + Vector2(0, 80), c + Vector2(0, -80))
	await finger(0, c + Vector2(0, -80), false)
	check(m._scroll.scroll_vertical > 80 and m.offer.is_empty(), "a finger scrolls the list and picks nothing: %d" % m._scroll.scroll_vertical)
	var row := int(m._scroll.scroll_vertical / ExchangeView.CELL.y) * 2 + 4
	var want: String = m.found[row]
	await tap(cell.call(row))
	check(m.offer.get("id", "") == want, "and a tap picks one: %s, got %s" % [want, m.offer.get("id", "nothing")])
	hud.close_windows()
	Fingers.used = false

# ---------------------------------------------------------------- a controller
func hit(b: JoyButton, held := 2) -> void:
	for down in [true, false]:
		var e := InputEventJoypadButton.new()
		e.button_index = b
		e.pressed = down
		Input.parse_input_event(e)
		await frames(held if down else 3)

func push(v: Vector2, right := false) -> void:
	for k in 2:
		var e := InputEventJoypadMotion.new()
		e.axis = [JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y][k] if right else [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y][k]
		e.axis_value = v[k]
		Input.parse_input_event(e)
	await frames(1)

func squeeze(v: float, right := false) -> void:
	var e := InputEventJoypadMotion.new()
	e.axis = JOY_AXIS_TRIGGER_RIGHT if right else JOY_AXIS_TRIGGER_LEFT
	e.axis_value = v
	Input.parse_input_event(e)
	await frames(3)

## Goes from thing to thing with the cross until the frame is round one that suits, as a person would.
func go_to(suits: Callable, most := 40, part := -1) -> bool:
	for i in most:
		if Pad.one.spot.has("c") and is_instance_valid(Pad.one.spot.c) and suits.call(Pad.one.spot.c) and (part < 0 or Pad.one.spot.i == part): return true
		var from := Pad.one.frame().get_center()
		var to := Vector2.INF
		for q: Dictionary in Pad.spots(Pad.one._roots(Pad.one.where())): if suits.call(q.c) and (part < 0 or q.i == part) and (to == Vector2.INF or q.r.get_center().distance_to(from) < to.distance_to(from)): to = q.r.get_center()
		if to == Vector2.INF: return false
		var d := to - from
		var was := Pad.one._place
		var way := [JOY_BUTTON_DPAD_RIGHT if d.x > 0 else JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_DOWN if d.y > 0 else JOY_BUTTON_DPAD_UP]
		if absf(d.y) > absf(d.x): way.reverse()
		for b: JoyButton in way:
			await hit(b)
			if Pad.one._place != was: break
	return false

func pad() -> void:
	var p: Player = Game.player
	var hud: Hud = main.hud
	var pd := Pad.one
	hud.close_windows()
	await jump(Vector2i(65, 68))
	main.yaw = 0.0
	# Walking: the stick, and letting go of it.
	var from := p.tile
	await push(Vector2(1, 0))
	check(Pad.on, "a push of the stick wakes the controller")
	check(await until(func() -> bool: return p.tile.x >= from.x + 4, 8.0), "the stick walks, from %s to %s" % [from, p.tile])
	await push(Vector2.ZERO)
	await frames(6)
	var at := p.tile
	await get_tree().create_timer(1.6).timeout
	check(p.tile == at and p.path.is_empty(), "and letting go stops")
	main.yaw = 90.0
	from = p.tile
	await push(Vector2(0, -1))
	check(await until(func() -> bool: return p.tile.x <= from.x - 3, 8.0), "up is away from the lens, whichever way it looks: %s to %s" % [from, p.tile])
	await push(Vector2.ZERO)
	# Looking round, and nearer and further.
	var yaw: float = main.yaw
	await push(Vector2(1, 0), true)
	await until(func() -> bool: return absf(main.yaw - yaw) > 25.0, 4.0)
	await push(Vector2.ZERO, true)
	check(absf(main.yaw - yaw) > 25.0, "the other stick looks round: %.0f" % (main.yaw - yaw))
	var zoom: float = main.zoom
	await hit(JOY_BUTTON_DPAD_UP, 12)
	check(main.zoom < zoom, "the cross comes nearer: %.1f to %.1f" % [zoom, main.zoom])
	main.zoom = 11.5
	main.yaw = 0.0
	# Whoever is in front of you is picked out, and A talks to them.
	var tobin := closest("guide")
	await jump(beside(tobin))
	p.model.look_at(p.position + (p.position - tobin.position), Vector3.UP)
	check(await until(func() -> bool: return pd.goal != null, 3.0), "something is picked out: %s" % (pd.goal.id if pd.goal else "nothing"))
	for i in 24:
		if pd.goal == tobin: break
		await hit(JOY_BUTTON_RIGHT_SHOULDER)
	check(pd.goal == tobin, "R1 picks out somebody else, in the end Tobin")
	await hit(JOY_BUTTON_X)
	check(hud.menu_open() and pd.where() == "menu", "X shows everything that can be done")
	await hit(JOY_BUTTON_B)
	check(not hud.menu_open(), "and B puts it away")
	await hit(JOY_BUTTON_A)
	check(await until(func() -> bool: return hud.chat_over.visible, 8.0), "A talks to him")
	var n := 0
	while hud.chat_over.visible and n < 40:
		# The last answer is always the one that ends it.
		if hud.talk_state == "choose": await go_to(func(c: Control) -> bool: return c is Button and c.text == "Goodbye.")
		await hit(JOY_BUTTON_A)
		await frames(4)
		n += 1
	check(not hud.chat_over.visible, "and A goes through what he says, in %d" % n)
	hud.close_windows()

func padbag() -> void:
	var hud: Hud = main.hud
	var pd := Pad.one
	get_tree().root.disable_3d = true
	hud.close_windows()
	await hit(JOY_BUTTON_B)
	# The satchel.
	Game.inv.fill(null)
	Game.add_item("bread")
	Game.add_item("bones", 2)
	Game.hp = 2
	Game.inv_changed.emit()
	await hit(JOY_BUTTON_Y)
	check(pd.where() == "pages", "Y goes to the pages")
	hud.show_tab("inv")
	await frames(4)
	check(await go_to(func(c: Control) -> bool: return c is ItemSlot and c.item == "bread"), "the cross finds the bread")
	await hit(JOY_BUTTON_A)
	check(await until(func() -> bool: return not Game.has("bread") and Game.hp > 2, 3.0), "and A eats it")
	check(await go_to(func(c: Control) -> bool: return c is ItemSlot and c.item == "bones"), "the cross finds the bones")
	await hit(JOY_BUTTON_X)
	check(hud.menu_open(), "X on something is its menu")
	await go_to(func(c: Control) -> bool: return c == hud.menu, 8, hud.menu.list.find_custom(func(e: Dictionary) -> bool: return e.verb == "Drop"))
	check(hud.menu.hot >= 0 and hud.menu.list[hud.menu.hot].verb == "Drop", "the cross gets to Drop, it's on %s of %s" % [hud.menu.hot, hud.menu.list.map(func(e: Dictionary) -> String: return e.verb)])
	await hit(JOY_BUTTON_A)
	check(await until(func() -> bool: return Game.count("bones") < 2, 3.0), "and A drops them")
	await hit(JOY_BUTTON_RIGHT_SHOULDER)
	check(hud.tab == "quests", "R1 turns the page: %s" % hud.tab)
	for t in Hud.TABS.size():
		await frames(4)
		check(pd.frame().size != Vector2.ZERO, "there's something to frame on the page %s" % hud.tab)
		await hit(JOY_BUTTON_RIGHT_SHOULDER)
	await hit(JOY_BUTTON_B)
	check(pd.where() == "world", "and B goes back out")
	# The belt.
	Game.add_item("bread")
	hud.belt.put(1, "item:bread")
	Game.hp = 2
	await squeeze(1.0)
	check(pd.belting, "L2 takes hold of the belt")
	await hit(JOY_BUTTON_DPAD_UP)
	check(await until(func() -> bool: return Game.hp > 2, 3.0), "and the cross uses what's on it")
	await squeeze(0.0)
	check(not pd.belting, "and lets go of it")

func padwindows() -> void:
	var p: Player = Game.player
	var hud: Hud = main.hud
	var pd := Pad.one
	hud.close_windows()
	# Only the windows are looked at here, so the world behind them isn't drawn at all.
	get_tree().root.disable_3d = true
	Game.inv.fill(null)
	await hit(JOY_BUTTON_B)
	# A window with a list, a box to type in, and the satchel beside it.
	Game.bank.clear()
	Game.bank_add("coal", 5)
	for id: String in ["iron_ore", "copper_ore", "tin_ore", "oak_logs", "bronze_axe", "bones"]: Game.bank_add(id, 3)
	hud.open_bank()
	await frames(8)
	check(pd.where() == "window" and pd.frame().size != Vector2.ZERO, "the bank has something to frame")
	check(await go_to(func(c: Control) -> bool: return c is ItemSlot and c.item == "oak_logs" and c.bank != ""), "the cross finds the logs")
	await hit(JOY_BUTTON_A)
	check(await until(func() -> bool: return Game.has("oak_logs"), 3.0), "and A takes them out")
	await hit(JOY_BUTTON_RIGHT_SHOULDER)
	check(hud.side.is_ancestor_of(pd.spot.c), "R1 goes over to the satchel")
	check(await go_to(func(c: Control) -> bool: return c is ItemSlot and c.item == "oak_logs" and c.bank == ""), "where the logs are")
	await hit(JOY_BUTTON_A)
	check(await until(func() -> bool: return not Game.has("oak_logs"), 3.0), "and A puts them back")
	await hit(JOY_BUTTON_Y)
	check(pd.where() == "keys", "Y brings the letters for searching, not %s %s" % [pd.where(), pd.extra()])
	for k in "coal":
		check(await go_to(func(c: Control) -> bool: return c is Button and c.text.to_lower() == k), "the letter %s" % k)
		await hit(JOY_BUTTON_A)
	check(hud.windows.bank_search == "coal", "it searches while you type: '%s'" % hud.windows.bank_search)
	await hit(JOY_BUTTON_X)
	check(hud.windows.bank_search == "coa", "X rubs out")
	await hit(JOY_BUTTON_START)
	check(pd.where() == "window" and hud.windows.bank_grid.get_child_count() >= 1, "Menu is Done")
	await hit(JOY_BUTTON_B)
	check(hud.windows.win == null, "B shuts the window")
	# The Exchange: a list that draws itself.
	hud.open_exchange()
	await frames(8)
	var m: ExchangeView = hud.windows.market
	check(await go_to(func(c: Control) -> bool: return c == m._cells), "the cross gets into the long list")
	for i in 14: await hit(JOY_BUTTON_DPAD_DOWN)
	check(m._scroll.scroll_vertical > 100 and m._scroll.get_global_rect().grow(4).has_point(pd.frame().get_center()), "and the list follows it, to %d" % m._scroll.scroll_vertical)
	var want: String = m.found[pd.spot.i]
	await hit(JOY_BUTTON_A)
	check(m.offer.get("id", "") == want, "A picks what's framed: %s, got %s" % [want, m.offer.get("id", "nothing")])
	await hit(JOY_BUTTON_B)
	# The map.
	await hit(JOY_BUTTON_BACK)
	await frames(6)
	check(hud.windows.win_name == "map" or hud.windows.win != null, "View opens the map")
	check(await go_to(func(c: Control) -> bool: return c is MapView), "the map itself can be framed")
	var mv: MapView = pd.spot.c
	var mid0 := mv.middle
	await push(Vector2(1, 0))
	await until(func() -> bool: return mv.middle.distance_to(mid0) > 3.0, 3.0)
	await push(Vector2.ZERO)
	check(mv.middle.distance_to(mid0) > 3.0, "and the stick moves it")
	await hit(JOY_BUTTON_B)

func padfight() -> void:
	var p: Player = Game.player
	var pd := Pad.one
	await hit(JOY_BUTTON_B)
	# A real mouse takes over at once, and the controller takes it back.
	fingers = false
	for i in 4:
		var e := InputEventMouseMotion.new()
		e.position = Vector2(300 + i * 20, 300)
		e.relative = Vector2(20, 0)
		Input.parse_input_event(e)
		await frames(1)
	check(not Pad.on and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE, "a mouse takes over")
	await hit(JOY_BUTTON_B)
	check(Pad.on and Input.mouse_mode == Input.MOUSE_MODE_HIDDEN, "and a button takes it back")
	# Somebody to fight.
	var foe := closest("chicken") if closest("chicken") != null else closest("rat")
	await jump(beside(foe))
	Game.hp = Game.max_hp()
	for i in 24:
		if pd.goal != null and pd.goal.id == foe.id: break
		await hit(JOY_BUTTON_LEFT_SHOULDER)
	check(pd.goal != null and pd.goal.id == foe.id, "L1 picks out a %s" % foe.id)
	await hit(JOY_BUTTON_A)
	check(await until(func() -> bool: return p.fighting, 8.0), "and A goes for it")
	await push(Vector2(0, 1))
	check(await until(func() -> bool: return not p.fighting and p.target == null, 3.0), "walking off leaves it")
	await push(Vector2.ZERO)

## The stick at sea, with a chair, and on a sledge.
func padsea() -> void:
	var hud: Hud = main.hud
	var p: Player = Game.player
	var pd := Pad.one
	var b: Boat = main.world.boat
	Sailing.give_raft()
	await jump(Vector2i(70, 115))
	main.yaw = 0.0
	await hit(JOY_BUTTON_LEFT_SHOULDER)
	for i in 24:
		if pd.goal != null and pd.goal.id == "mooring": break
		await hit(JOY_BUTTON_RIGHT_SHOULDER)
	await hit(JOY_BUTTON_A)
	check(await until(func() -> bool: return Game.aboard, 8.0), "A on the mooring boards the raft")
	var from := b.at
	await push(Vector2(0.6, 0.8))
	check(await until(func() -> bool: return b.at.distance_to(from) > 5.0, 12.0) and b.at.y > from.y, "the stick sails, from %s to %s" % [from, b.at])
	await push(Vector2.ZERO)
	await hit(JOY_BUTTON_B)
	check(b.way.is_empty(), "and B stops")
	b.gust = 8
	b.boost = 0
	await hit(JOY_BUTTON_A)
	check(b.boost > 0, "A trims the sails in a gust")
	await hit(JOY_BUTTON_Y)
	check(await go_to(func(c: Control) -> bool: return c is Button and c.text == "Chart"), "the sailing panel can be got to")
	await hit(JOY_BUTTON_A)
	check(hud.windows.win_name == "map", "and its chart opens")
	await hit(JOY_BUTTON_B)
	p.walk_to(Sailing.berth("gull"))
	Engine.time_scale = 6.0
	check(await until(func() -> bool: return Sailing.near_port() == "gull", 30.0), "it gets to Gull Rock")
	Engine.time_scale = 2.0
	await hit(JOY_BUTTON_B)
	for i in 24:
		if pd.goal != null and pd.goal.id == "mooring": break
		await hit(JOY_BUTTON_RIGHT_SHOULDER)
	await hit(JOY_BUTTON_A)
	check(await until(func() -> bool: return not Game.aboard, 8.0), "A on the mooring goes ashore")
	# Something to put down.
	if not "parlour" in Game.house.rooms: Game.house.rooms.append("parlour")
	Game.house.built["chair"] = 1
	await jump(Vector2i(70, 37))
	Placing.begin("chair")
	await frames(6)
	check(pd.where() == "place", "putting something down has its own buttons: %s" % pd.where())
	var at := Placing.one.at
	var rot: int = Placing.one.rot
	await hit(JOY_BUTTON_DPAD_RIGHT)
	check(Placing.on() and Placing.one.at != at, "the cross moves it")
	await hit(JOY_BUTTON_X)
	check(Placing.on() and Placing.one.rot != rot, "X turns it")
	await hit(JOY_BUTTON_B)
	check(not Placing.on(), "and B leaves it be")
	# Down the mountain.
	var sl: Control = load("res://scripts/content/peaks/slide.gd").new()
	sl.start(func(_a: Variant = null, _b: Variant = null, _c: Variant = null) -> void: pass, 3)
	await frames(6)
	check(pd.where() == "steer", "a sledge is steered: %s" % pd.where())
	await push(Vector2(1, 0))
	await until(func() -> bool: return not is_instance_valid(sl) or sl.steer > 0.9, 3.0)
	check(is_instance_valid(sl) and sl.steer > 0.9, "with the stick")
	await push(Vector2.ZERO)
	if is_instance_valid(sl): sl.queue_free()
