class_name FriendsView
extends RefCounted
## The page for playing with friends: making a room, coming into one, and who is there. The little strip over the belt is for while you are in one.

static var _code := ""

static func open() -> void:
	var win: Windows = Game.hud.windows
	var t := Together.one
	var in_room := t.state in ["in", "again"]
	win.open("friends", "Friends", Vector2(520, 470 if in_room else 440), "parchment")
	if in_room: _room(win.win, t)
	else: _door(win.win, t)

static func refresh() -> void:
	if Game.hud == null or not is_instance_valid(Game.hud): return
	Game.hud.strip.refresh()
	if Game.hud.windows.win_name == "friends" and Game.hud.windows.any_open(): open()

const RED := Color("#7f0000")
const INK := Color("#3a3020")

static func _door(w: Panel, t: Together) -> void:
	Ui.label(w, "Play with people you know. You fight the same monsters, and everybody who helps is rewarded. Heal each other, give each other things, and talk.", Vector2(28, 48), INK, 17, 464)
	Ui.label(w, "Make a room, and tell your friends the code", Vector2(28, 126), RED, 19)
	var make := Ui.patch(w, "Make a room", Rect2(28, 152, 200, 40), func() -> void: t.make(), "ember", 20)
	Ui.label(w, "Or go to one that somebody has made", Vector2(28, 208), RED, 19)
	var e := LineEdit.new()
	e.position = Vector2(28, 236)
	e.size = Vector2(200, 38)
	e.max_length = 9
	e.placeholder_text = "Their code"
	e.text = _code
	e.add_theme_font_size_override("font_size", 22)
	w.add_child(e)
	var go := func() -> void: _code = e.text; e.release_focus(); t.join(e.text)
	e.text_submitted.connect(func(_s: String) -> void: go.call())
	var join := Ui.patch(w, "Go in", Rect2(240, 236, 120, 38), func() -> void: go.call(), "ember", 20)
	var busy := t.state == "calling"
	for b: Button in [make, join]: b.disabled = busy
	if busy: Ui.label(w, "Knocking...", Vector2(28, 286), RED, 18, 464)
	elif t.trouble != "": Ui.label(w, t.trouble, Vector2(28, 286), RED, 17, 464)
	Ui.label(w, "They will know you as", Vector2(28, 344), RED, 18)
	var me := LineEdit.new()
	me.position = Vector2(222, 338)
	me.size = Vector2(200, 34)
	me.max_length = 14
	me.text = Game.player_name
	me.text_changed.connect(func(n: String) -> void:
		if Together.clean_words(n, 14) == "": return
		Game.player_name = Together.clean_words(n, 14)
		Game.player.def.name = Game.player_name
		Game.hud.card.title(Game.player_name))
	w.add_child(me)
	Ui.label(w, "They also see what you wear, where you are, and what you say. Nothing is kept afterwards. Only give a code to people you know.", Vector2(28, 382), Color("#5a4a30"), 15, 464)

static func _room(w: Panel, t: Together) -> void:
	Ui.label(w, "The code for this room", Vector2(28, 46), RED, 19)
	Ui.label(w, "%s %s" % [t.code.left(3), t.code.right(3)], Vector2(28, 66), INK, 40)
	Ui.button(w, "Copy the code", Rect2(230, 74, 124, 32), func() -> void: DisplayServer.clipboard_set(t.code); Game.say("The code is copied."), 16)
	if t.link() != "": Ui.button(w, "Copy a link", Rect2(362, 74, 124, 32), func() -> void: DisplayServer.clipboard_set(t.link()); Game.say("The link is copied. It opens the game with the code already in."), 16)
	if t.state == "again": Ui.label(w, "The line has gone dead. Trying again...", Vector2(28, 116), RED, 17, 464)
	else: Ui.label(w, "Here with you" if not t.friends.is_empty() else "Nobody else is here yet. Tell somebody the code.", Vector2(28, 116), RED, 18)
	var y := 142.0
	for f: Friend in t.friends.values():
		Ui.label(w, f.called, Vector2(40, y), INK, 18)
		Ui.label(w, place_of(f), Vector2(180, y + 2), Color("#5a4a30"), 15, 200)
		Ui.button(w, "Listen to" if t.hushed.has(f.called) else "Hush", Rect2(396, y - 2, 90, 24), func() -> void: t.do(f, "Listen to" if t.hushed.has(f.called) else "Hush"); refresh(), 14)
		y += 27
	y = 342.0
	var k := 0
	for a: String in Together.EMOTES:
		Ui.button(w, Together.EMOTES[a], Rect2(28 + (k % 5) * 93, y + (k / 5) * 34, 89, 30), func() -> void: Game.hud.close_windows(); t.emote(a), 14)
		k += 1
	Ui.patch(w, "Say something", Rect2(28, 418, 170, 36), func() -> void: Game.hud.close_windows(); Game.hud.line.talk(), "heather", 18)
	Ui.patch(w, "Leave the room", Rect2(322, 418, 164, 36), func() -> void: t.leave(), "ember", 18)

## What is in your satchel, to give to somebody.
static func open_give(f: Friend) -> void:
	var win: Windows = Game.hud.windows
	var things: Array = []
	for i in Game.INV_SIZE: if Game.inv[i] != null and Company.can_give(Game.inv[i].id): things.append(i)
	if things.is_empty(): Game.say("You have nothing with you that can be given away."); return
	win.open("give", "Give to %s" % f.called, Vector2(436, 104 + ceili(things.size() / 7.0) * 58), "parchment")
	Ui.label(win.win, "What would you like to give?", Vector2(28, 46), INK, 17)
	for k in things.size():
		var slot: int = things[k]
		var b := Ui.button(win.win, "", Rect2(24 + (k % 7) * 56, 76 + k / 7 * 58, 52, 52), func() -> void: how_many(f, slot))
		Ui.icon(b, DB.icon(Game.inv[slot].id), Vector2(6, 4), 40)
		b.tooltip_text = DB.item_name(Game.inv[slot].id)
		if int(Game.inv[slot].qty) > 1: Ui.label(b, Ui.qty_text(int(Game.inv[slot].qty)), Vector2(3, 32), Ui.CREAM, 14)

static func how_many(f: Friend, slot: int) -> void:
	if not is_instance_valid(f) or Game.inv[slot] == null: return
	Game.hud.clear_selection()
	var id: String = Game.inv[slot].id
	var have := Game.count(id)
	if have == 1: Game.hud.close_windows(); Company.give(f, slot, 1); return
	var some: Array = ([1, 5, 10] if have <= 100 else [1, 10, 100]).filter(func(n: int) -> bool: return n < have)
	Game.hud.choose("How many %s for %s?" % [DB.item_name(id).to_lower(), f.called], some.map(func(n: int) -> String: return str(n)) + ["All %d" % have, "None"], func(i: int) -> void:
		if i <= some.size() and is_instance_valid(f): Company.give(f, slot, some[i] if i < some.size() else have))

static func place_of(f: Friend) -> String:
	var m: MapData = Game.world.map
	var z := m.zone_at(f.tile)
	if not z.is_empty() and z.name != "": return z.name
	var best := "somewhere at sea" if f.aboard() else "out on the moor"
	var d := 14.0
	for l: Array in m.labels:
		var q := Vector2(l[1], l[2]).distance_to(Vector2(f.tile))
		if q < d: d = q; best = l[0]
	return best

## Sits over the belt while you are in a room: who is here, something to say, and a wave.
class Strip extends Control:
	var hud: Hud
	var _bar: Control
	func _init() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE; size = Vector2(300, 34)
	# Out of the way of a question and its answers.
	func _process(_d: float) -> void: modulate.a = 0.0 if hud.talk_state != "" else 1.0
	func refresh() -> void:
		if _bar != null: _bar.queue_free(); _bar = null
		var t := Together.one
		visible = t != null and t.state in ["in", "again"] and hud.belt.visible
		hud._layout()
		if not visible: return
		_bar = Control.new()
		_bar.size = size
		_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_bar)
		var n := t.friends.size()
		var who := Ui.button(_bar, "Trying again..." if t.state == "again" else ("%d friend%s here" % [n, "" if n == 1 else "s"] if n > 0 else "Room %s %s" % [t.code.left(3), t.code.right(3)]), Rect2(0, 0, 148, 32), FriendsView.open, 16)
		who.tooltip_text = "Who is here, and the code (G)"
		Ui.button(_bar, "Say", Rect2(154, 0, 66, 32), hud.line.talk, 16).tooltip_text = "Say something to everybody in the room (T)"
		Ui.button(_bar, "Wave", Rect2(226, 0, 74, 32), func() -> void: t.emote("wave"), 16)
