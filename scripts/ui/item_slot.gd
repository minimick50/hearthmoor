class_name ItemSlot
extends Control
## One square that shows an item. `entries` returns its menu; the first entry is the left-click action.

var item := ""
var qty := 0
var entries := Callable()
var index := -1
var selected := false
var back := ""
var dim := false
var frame := false
## Not found yet: only its shape is shown.
var unknown := false
## The item's id if this square is in the bank. It can be dragged to another place or tab.
var bank := ""
var hud: Node
var _down := false

func _init() -> void:
	custom_minimum_size = Vector2(46, 40)
	size = custom_minimum_size

func put(id: String, n: int) -> void:
	item = id
	qty = n
	tooltip_text = id if Settings.read("item_cards") else ""
	queue_redraw()

func _draw() -> void:
	if frame: draw_style_box(Ui.box(Color("#33264a"), Color("#1c1328"), 2), Rect2(Vector2.ZERO, size))
	var p := ((size - Vector2(36, 36)) / 2.0).floor()
	if item == "":
		if back != "": draw_texture_rect(DB.icon(back), Rect2(p, Vector2(36, 36)), false, Color(0, 0, 0, 0.35))
		return
	if selected:
		var ring := Ui.box(Color(0.96, 0.74, 0.33, 0.25), Ui.ORANGE, 2)
		draw_style_box(ring, Rect2(Vector2.ONE, size - Vector2(2, 2)))
	draw_texture_rect(DB.icon(item), Rect2(p, Vector2(36, 36)), false, Color(0, 0, 0, 0.55) if unknown else Color(1, 1, 1, 0.35 if dim else 1.0))
	if DB.stackable(item) or qty != 1:
		var t := Ui.qty_text(qty)
		var w := Ui.font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
		Overlay.say(self, Vector2(size.x - w - 3.0, size.y - 3.0), t, Ui.qty_color(qty), 15)

func _gui_input(ev: InputEvent) -> void:
	if not ev is InputEventMouseButton: return
	if ev.button_index == MOUSE_BUTTON_LEFT:
		if ev.pressed: _down = true
		elif _down:
			_down = false
			if Rect2(Vector2.ZERO, size).has_point(ev.position) and entries.is_valid():
				var e: Array = entries.call()
				if ev.shift_pressed and Settings.read("shift_drop"):
					for d: Dictionary in e: if d.verb == "Drop": d.fn.call(); accept_event(); return
				if not e.is_empty(): e[0].fn.call()
		accept_event()
	elif ev.button_index == MOUSE_BUTTON_RIGHT and ev.pressed:
		if entries.is_valid():
			var e: Array = entries.call()
			if not e.is_empty(): Game.hud.open_menu(get_global_mouse_position(), e)
		accept_event()

func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_ENTER and Game.hud and entries.is_valid():
		var e: Array = entries.call()
		if not e.is_empty(): Game.hud.set_action_text(e, true)
	elif what == NOTIFICATION_MOUSE_EXIT and Game.hud: Game.hud.set_action_text([], true)

func _get_drag_data(_at: Vector2) -> Variant:
	if item == "" or (bank == "" and (index < 0 or Game.hud.mode != "")): return null
	_down = false
	var t := TextureRect.new()
	t.texture = DB.icon(item)
	t.modulate.a = 0.8
	t.position = Vector2(-18, -18)
	var c := Control.new()
	c.add_child(t)
	set_drag_preview(c)
	return {"bank": bank} if bank != "" else {"slot": index}

func _can_drop_data(_at: Vector2, d: Variant) -> bool:
	if not d is Dictionary: return false
	return (index >= 0 and d.has("slot")) or (bank != "" and d.has("bank"))

func _drop_data(_at: Vector2, d: Variant) -> void:
	if d.has("bank"): Game.hud.windows.bank_sort(d.bank, bank); return
	var a: int = d.slot
	var t = Game.inv[a]
	Game.inv[a] = Game.inv[index]
	Game.inv[index] = t
	Game.inv_changed.emit()

const STATS := [["atk_melee", "Melee attack"], ["atk_ranged", "Archery attack"], ["atk_magic", "Magic attack"], ["def_melee", "Melee defence"], ["def_ranged", "Archery defence"], ["def_magic", "Magic defence"], ["str", "Melee strength"], ["rstr", "Archery strength"], ["mdmg", "Spell damage %"], ["prayer", "Prayer"]]

## What an item does, one line each: [text, colour].
static func details(id: String) -> Array:
	var it: Dictionary = DB.items[id]
	var out: Array = [[it.name, Color("#7f0000")]]
	if it.has("equip"):
		for s: String in it.equip.req: if int(it.equip.req[s]) > 1: out.append(["Needs %s %d" % [DB.skill_name(s), it.equip.req[s]], Color("#005f00") if Game.lvl(s) >= int(it.equip.req[s]) else Color("#a00000")])
		var on: Dictionary = DB.items[Game.equip[it.equip.slot].id].equip.bonus if Game.equip.has(it.equip.slot) else {}
		for r: Array in STATS:
			var n := int(it.equip.bonus.get(r[0], 0))
			var was := int(on.get(r[0], 0))
			if n == 0 and was == 0: continue
			var d := n - was
			out.append(["%s  %+d%s" % [r[1], n, "" if d == 0 or (Game.equip.has(it.equip.slot) and Game.equip[it.equip.slot].id == id) else "  (%+d)" % d], Color.BLACK if d == 0 else (Color("#005f00") if d > 0 else Color("#a00000"))])
		if it.equip.slot == "weapon": out.append(["Speed  %d%s" % [it.get("speed", 4), ", needs both hands" if it.get("two_handed", false) else ""], Color.BLACK])
	if id.begins_with("cape_"): out.append(["While worn: %s" % ("every knack is a rank better" if id == "cape_max" else "%s is two ranks better" % Knacks.ROWS[id.substr(5)][0]), Color("#7a4a00")])
	if it.has("special"): out.append(["%s (%d%%): %s" % [DB.SPECIALS[it.special].name, DB.SPECIALS[it.special].cost, DB.SPECIALS[it.special].text], Color("#7a4a00")])
	if it.has("heal"): out.append(["Heals %d" % it.heal, Color("#005f00")])
	var makes: Array = []
	for r in DB.recipes: if r["in"].has(id) and not r.out in makes and makes.size() < 4: makes.append(r.out)
	if not makes.is_empty(): out.append(["Used for: " + ", ".join(makes.map(func(m: String) -> String: return DB.item_name(m).to_lower())), Color("#4a4030")])
	var pays := DB.worth(id)
	out.append(["Cannot be sold" if it.get("untradeable", false) else ("Worth %s coins" % Ui.commas(pays) if pays * 5 >= int(it.value) * 4 else "Sells for about %s coins, costs %s" % [Ui.commas(pays), Ui.commas(int(it.value))]), Color("#4a4030")])
	return out

func _make_custom_tooltip(_t: String) -> Object:
	return null if item == "" or unknown or not DB.items.has(item) else card(item)

## The yellow card with everything there is to know about an item.
static func card(id: String) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", -2)
	for l: Array in details(id):
		var b := Label.new()
		b.text = l[0]
		b.add_theme_color_override("font_color", Ui.ink(l[1]))
		b.add_theme_font_override("font", Ui.font)
		b.add_theme_font_size_override("font_size", 17)
		if l[0].length() > 34: b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; b.custom_minimum_size.x = 220
		v.add_child(b)
	return v
