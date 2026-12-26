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
	var big := Vector2.ONE * clampf(minf(size.x, size.y), 36.0, 40.0)
	var p := ((size - big) / 2.0).floor()
	if item == "":
		if back != "": draw_texture_rect(DB.icon(back), Rect2(p, big), false, Color(0, 0, 0, 0.35))
		return
	if selected:
		var ring := Ui.box(Color(0.96, 0.74, 0.33, 0.25), Ui.ORANGE, 2)
		draw_style_box(ring, Rect2(Vector2.ONE, size - Vector2(2, 2)))
	draw_texture_rect(DB.icon(item), Rect2(p, big), false, Color(0, 0, 0, 0.55) if unknown else Color(1, 1, 1, 0.35 if dim else 1.0))
	# Something that holds things says how full it is.
	var within := Charms.holds(item) if index >= 0 else []
	if not within.is_empty():
		var m := "%d/%d" % within
		Overlay.say(self, Vector2(size.x - Ui.font.get_string_size(m, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x - 1.0, size.y - 2.0), m, Color("#ff9a78") if within[0] >= within[1] and item != "water_flask" else Ui.YELLOW, 14)
	elif DB.stackable(item) or qty != 1:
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
			if not e.is_empty(): Game.hud.open_menu(ev.global_position, e)
		accept_event()

func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_ENTER and Game.hud and entries.is_valid():
		var e: Array = entries.call()
		if not e.is_empty(): Game.hud.set_action_text(e, true)
	elif what == NOTIFICATION_MOUSE_EXIT and Game.hud: Game.hud.set_action_text([], true)

func _get_drag_data(_at: Vector2) -> Variant:
	if item == "" or (bank == "" and (index < 0 or Game.hud.mode != "")): return null
	_down = false
	var c := Control.new()
	Ui.icon(c, DB.icon(item), Vector2(-20, -20), 40).modulate.a = 0.8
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

const STATS := [["atk_melee", "Blows find their mark"], ["atk_ranged", "Arrows find their mark"], ["atk_magic", "Spells find their mark"], ["def_melee", "Turns blows"], ["def_ranged", "Turns arrows"], ["def_magic", "Turns spells"], ["str", "Heavier blows"], ["rstr", "Heavier arrows"], ["mdmg", "Heavier spells %"], ["prayer", "Slower candle"]]

## What an item does, one line each: [text, colour].
static func details(id: String) -> Array:
	var it: Dictionary = DB.items[id]
	var out: Array = [[it.name, Color("#7f0000")]]
	if it.has("equip"):
		var soft := Fit.grows(it)
		for s: String in it.equip.req: if int(it.equip.req[s]) > 1: out.append([("Made for %s %d" if soft else "Needs %s %d") % [DB.skill_name(s), it.equip.req[s]], Color("#005f00") if Game.lvl(s) >= int(it.equip.req[s]) else Color("#a00000")])
		if soft and int(Fit.short(it)[1]) > 0: out.append(["Too heavy for you yet: %d%% of all this" % roundi(Fit.part(id) * 100.0), Color("#a00000")])
		var on: Dictionary = DB.items[Game.equip[it.equip.slot].id].equip.bonus if Game.equip.has(it.equip.slot) else {}
		for r: Array in STATS:
			var n := int(it.equip.bonus.get(r[0], 0))
			var was := int(on.get(r[0], 0))
			if n == 0 and was == 0: continue
			var d := n - was
			out.append(["%s  %+d%s" % [r[1], n, "" if d == 0 or (Game.equip.has(it.equip.slot) and Game.equip[it.equip.slot].id == id) else "  (%+d)" % d], Color.BLACK if d == 0 else (Color("#005f00") if d > 0 else Color("#a00000"))])
		if it.equip.slot == "weapon": out.append(["Speed  %d%s" % [it.get("speed", 4), ", needs both hands" if it.get("two_handed", false) else ""], Color.BLACK])
	var whole := Sets.of(id)
	if whole != "":
		out.append(["Set of 3: %s" % Sets.ALL[whole][0], Color("#5a3a7a")])
		out.append(["You have %d of 3 on" % Sets.count(whole), Color("#005f00") if Sets.on() == whole else Color("#6a5a40")])
	if it.has("infinite"):
		var motes := Count.items(it.infinite, 2).substr(2)
		out.append(["%s come back when what you threw them at goes down. Other spells take none" % (motes.left(1).to_upper() + motes.substr(1)), Color("#7a4a00")])
	if DB.CROPS.has(id): out.append([Farming.notes(id), Color("#7a4a00")])
	if id == LongCape.ID:
		out.append(["%d of %d bands" % [LongCape.sewn().size(), DB.SKILLS.size()], Color("#5a3a7a")])
		out.append(["While worn: the knack of every skill in it is two ranks better", Color("#7a4a00")])
	if it.has("special"): out.append(["%s, after %d blows: %s" % [DB.SPECIALS[it.special].name, Combat.whole_wind(it.special), DB.SPECIALS[it.special].text], Color("#7a4a00")])
	if it.has("heal"): out.append(["Heals %d" % it.heal, Color("#005f00")])
	var within := Charms.holds(id)
	if not within.is_empty(): out.append(["Holds %d %s. There %s %d in it" % [within[1], Charms.CARRIERS.get(id, Charms.OF.get(id, "")), "is" if within[0] == 1 or id == "coal_sack" else "are", within[0]], Color("#7a4a00")])
	var makes: Array = []
	for r in DB.recipes: if r["in"].has(id) and not r.out in makes and makes.size() < 4: makes.append(r.out)
	if not makes.is_empty(): out.append(["Used for: " + ", ".join(makes.map(func(m: String) -> String: return Count.thing(m))), Color("#4a4030")])
	var pays := DB.worth(id)
	out.append(["Can't be sold" if it.get("untradeable", false) else ("Worth %s coin%s" % [Ui.commas(pays), "" if pays == 1 else "s"] if pays * 5 >= int(it.value) * 4 else "Sells for about %s coins, costs %s" % [Ui.commas(pays), Ui.commas(int(it.value))]), Color("#4a4030")])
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
