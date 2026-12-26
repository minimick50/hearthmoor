class_name ExchangeView
extends Control
## The Exchange, all in one window. Your four offers are along the top. Under them is everything that can be bought, or everything you have to sell,
## and picking something from it turns that part of the window into the offer.

const WIDE := 548.0
const COLS := 2
const CELL := Vector2(253, 42)
const ORDERS := ["A to Z", "Cheapest", "Dearest"]

var hud: Hud
var buying := true
var query := ""
var kind := "All"
var order := "A to Z"
var found: Array[String] = []
## The offer being written: {id, qty, price}. Empty while looking at the list.
var offer := {}

var _cards: Array[Dictionary] = []
var _all: Button
var _browse: Control
var _write: Control
var _box: LineEdit
var _scroll: ScrollContainer
var _cells: Cells
var _foot: Label
var _sides: Array[Button] = []
var _kinds: Dictionary = {}
var _order: Button
var _parts: Dictionary = {}

## The list. It is one long control that only draws the rows that can be seen, so it can hold everything there is.
class Cells extends Control:
	var view: ExchangeView
	var over := -1
	var down := -1

	func at(p: Vector2) -> int:
		if p.x < 0.0 or p.y < 0.0 or p.x >= CELL.x * COLS: return -1
		var i := int(p.y / CELL.y) * COLS + int(p.x / CELL.x)
		return i if i < view.found.size() else -1

	## A long name is written a little smaller.
	static func size_for(t: String) -> int: return 17 if Ui.font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x <= CELL.x - 50 else 15

	## For a controller: where the rows are that can be seen, and one more above and below. The rest are left empty.
	func spots() -> Array:
		var out: Array = []
		out.resize(view.found.size())
		var first := maxi(0, int(view._scroll.scroll_vertical / CELL.y) - 1) * COLS
		for i in range(first, mini(out.size(), first + (ceili(view._scroll.size.y / CELL.y) + 3) * COLS)): out[i] = spot(i)
		return out

	func spot(i: int) -> Rect2: return Rect2(Vector2(i % COLS, i / COLS) * CELL, CELL - Vector2(3, 3))

	func _draw() -> void:
		var first := int(view._scroll.scroll_vertical / CELL.y) * COLS
		for i in range(first, mini(view.found.size(), first + (ceili(view._scroll.size.y / CELL.y) + 1) * COLS)):
			var r := spot(i)
			var id: String = view.found[i]
			draw_style_box(Ui.button_box(Color("#75654f") if i == over else Color("#4d4335")), r)
			draw_texture_rect(DB.icon(id), Rect2(r.position + Vector2(3, 3), Vector2(34, 34)), false)
			var x := r.position.x + 42.0
			draw_string(Ui.font, Vector2(x, r.position.y + 16), DB.item_name(id), HORIZONTAL_ALIGNMENT_LEFT, CELL.x - 48, size_for(DB.item_name(id)), Color.WHITE if i == over else Ui.ORANGE)
			draw_string(Ui.font, Vector2(x, r.position.y + 33), "%s coins" % Ui.commas(view.price_of(id)), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Ui.YELLOW)
			var have := Game.owned(id)
			if have > 0: draw_string(Ui.font, Vector2(x, r.position.y + 33), "have %s" % Ui.qty_text(have), HORIZONTAL_ALIGNMENT_RIGHT, CELL.x - 54, 16, Color("#c8bca0"))

	func _entries(id: String) -> Array:
		var w := Game.hud.windows
		return [w.entry("Buy" if view.buying else "Sell", DB.item_name(id), func() -> void: view.pick(id)), w.entry("Examine", DB.item_name(id), func() -> void: Game.say(DB.items[id].examine))]

	func _gui_input(ev: InputEvent) -> void:
		if ev is InputEventMouseMotion:
			var i := at(ev.position)
			if i != over:
				over = i
				queue_redraw()
				Game.hud.set_action_text(_entries(view.found[i]) if i >= 0 else [], true)
			return
		if not ev is InputEventMouseButton: return
		if ev.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			# Three rows at a time: there are hundreds of them.
			if ev.pressed: view._scroll.scroll_vertical += int(CELL.y) * (3 if ev.button_index == MOUSE_BUTTON_WHEEL_DOWN else -3)
			accept_event()
			return
		var i := at(ev.position)
		if ev.button_index == MOUSE_BUTTON_LEFT:
			if ev.pressed: down = i
			elif i >= 0 and i == down: down = -1; Sfx.play("click", 0.5); view.pick(view.found[i])
			accept_event()
		elif ev.button_index == MOUSE_BUTTON_RIGHT and ev.pressed:
			if i >= 0: Game.hud.open_menu(ev.global_position, _entries(view.found[i]))
			accept_event()

	func _notification(what: int) -> void:
		if what == NOTIFICATION_MOUSE_EXIT and Game.hud: over = -1; queue_redraw(); Game.hud.set_action_text([], true)

	func _get_tooltip(p: Vector2) -> String:
		var i := at(p)
		return view.found[i] if i >= 0 and Settings.read("item_cards") else ""
	func _make_custom_tooltip(id: String) -> Object: return ItemSlot.card(id) if DB.items.has(id) else null

func setup(h: Hud, high: float) -> void:
	hud = h
	size = Vector2(WIDE, high)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_all = Ui.button(self, "Take all", Rect2(16, 13, 92, 28), func() -> void: for i in 4: Exchange.collect(i), 17)
	for i in 4: _cards.append(_card(i))
	_make_browse(high)
	_make_write()
	refresh()
	show_list()

# ---------------------------------------------------------------- the four offers
func _card(i: int) -> Dictionary:
	var p := Ui.panel(self, Rect2(14 + i * 131, 46, 127, 98), "well")
	var c := {"empty": Ui.label(p, "A free peg", Vector2(0, 36), Color("#a89c80"), 18, 127, HORIZONTAL_ALIGNMENT_CENTER)}
	var on := Control.new()
	on.set_anchors_preset(Control.PRESET_FULL_RECT)
	on.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(on)
	c.on = on
	c.icon = Ui.icon(on, null, Vector2(7, 6), 30)
	c.verb = Ui.label(on, "", Vector2(42, 3), Ui.ORANGE, 16)
	c.count = Ui.label(on, "", Vector2(42, 19), Color.WHITE, 16)
	c.name = Ui.label(on, "", Vector2(7, 36), Color("#e0d4b8"), 16)
	c.name.clip_text = true
	c.name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	c.name.size = Vector2(114, 20)
	var back := ColorRect.new()
	back.color = Color("#1c1710"); back.position = Vector2(7, 58); back.size = Vector2(113, 7)
	on.add_child(back)
	c.bar = ColorRect.new()
	c.bar.position = back.position
	on.add_child(c.bar)
	# The peg that holds it up.
	var peg := ColorRect.new()
	peg.color = Color("#d8a468"); peg.position = Vector2(104, -7); peg.size = Vector2(9, 16)
	peg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	on.add_child(peg)
	c.collect = Ui.button(on, "Take it", Rect2(6, 69, 60, 24), func() -> void: Exchange.collect(i), 16)
	c.cancel = Ui.button(on, "Unpeg", Rect2(68, 69, 53, 24), func() -> void: Exchange.cancel(i), 16)
	return c

## Brings the offers up to date. The buttons stay the same ones, so a click is never lost because something sold at that moment.
func refresh() -> void:
	var any := false
	for i in 4:
		var c := _cards[i]
		var o: Variant = Game.offers[i]
		c.empty.visible = o == null
		c.on.visible = o != null
		if o == null: continue
		var full: bool = int(o.done) >= int(o.qty)
		var have: bool = int(o.gold) > 0 or int(o["items"]) > 0
		any = any or have
		c.icon.texture = DB.icon(o.id)
		c.verb.text = ("Bought" if o.buy else "Sold") if full else ("Buying" if o.buy else "Selling")
		c.count.text = "%s/%s" % [Ui.qty_text(int(o.done)), Ui.qty_text(int(o.qty))]
		c.name.text = DB.item_name(o.id)
		c.bar.size = Vector2(113.0 * int(o.done) / maxi(1, int(o.qty)), 7)
		c.bar.color = Color("#2f9a2f") if full else Color("#c88a1e")
		c.collect.disabled = not have
		c.cancel.visible = not full
		c.collect.size.x = 115.0 if full else 60.0
	_all.disabled = not any
	changed()

# ---------------------------------------------------------------- the list
func _make_browse(high: float) -> void:
	_browse = Control.new()
	_browse.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_browse.size = size
	add_child(_browse)
	for k in 2: _sides.append(Ui.button(_browse, ["Buy", "Sell"][k], Rect2(14 + k * 62, 150, 58, 30), func() -> void: side(k == 0), 20))
	_box = LineEdit.new()
	_box.position = Vector2(142, 150)
	_box.size = Vector2(252, 30)
	_box.clear_button_enabled = true
	_box.text_changed.connect(func(t: String) -> void: query = t; fill())
	_box.text_submitted.connect(func(_t: String) -> void: if not found.is_empty() and query != "": pick(found[0]))
	_browse.add_child(_box)
	_order = Ui.button(_browse, order, Rect2(402, 150, 132, 30), func() -> void: order = ORDERS[(ORDERS.find(order) + 1) % ORDERS.size()]; fill(), 17)
	var x := 14.0
	for k: String in Exchange.KINDS:
		var wide := Ui.font.get_string_size(k, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 15.0
		_kinds[k] = Ui.button(_browse, k, Rect2(x, 186, wide, 24), func() -> void: kind = k; fill(), 16)
		x += wide + 2.0
	var v := Ui.scroll(_browse, Rect2(14, 216, 520, high - 216 - 36))
	_scroll = v.get_parent()
	_cells = Cells.new()
	_cells.view = self
	v.add_child(_cells)
	_scroll.get_v_scroll_bar().value_changed.connect(func(_n: float) -> void: _cells.queue_redraw())
	_foot = Ui.label(_browse, "", Vector2(14, high - 30), Color("#e0d4b8"), 17)

func side(buy: bool) -> void:
	buying = buy
	kind = "All"
	fill()

func price_of(id: String) -> int: return Exchange.guide_price(id) if buying else Exchange.sell_price(id)

func _light(b: Button, on: bool) -> void:
	if on: b.add_theme_stylebox_override("normal", Ui.button_box(Color("#8a2f1f")))
	else: b.remove_theme_stylebox_override("normal")

## Works out what belongs in the list. keep leaves it scrolled to where it was.
func fill(keep := false) -> void:
	var r := Exchange.search(query, kind, buying)
	found.assign(r.ids)
	if order != "A to Z": found.sort_custom(func(a: String, b: String) -> bool: return price_of(a) < price_of(b) if order == "Cheapest" else price_of(a) > price_of(b))
	_cells.custom_minimum_size = Vector2(CELL.x * COLS, ceili(found.size() / float(COLS)) * CELL.y)
	_cells.over = -1
	_cells.queue_redraw()
	if not keep: _scroll.scroll_vertical = 0
	for k in 2: _light(_sides[k], buying == (k == 0))
	for k: String in _kinds: _light(_kinds[k], k == kind)
	_order.text = "Best match first" if order == "A to Z" and query.strip_edges() != "" else order
	_box.placeholder_text = "Search everything" if buying else "Search what you have"
	var n := found.size()
	if n == 0: _foot.text = ("You have nothing to sell." if not buying and query == "" and kind == "All" else "Nothing here matches that.%s" % (" Try All." if kind != "All" else ""))
	elif r.meant != "": _foot.text = "Nothing is called that. Showing \"%s\" instead: %d found." % [r.meant, n]
	else: _foot.text = "%s %s. %s" % [Ui.commas(n), "item" if n == 1 else "items", Fingers.words("Click one to buy it.") if buying else "From your satchel and Left Luggage. Sales are taxed at 2%."]

func show_list() -> void:
	offer = {}
	_write.visible = false
	_browse.visible = true
	fill(true)
	# On a phone the keyboard would cover the list, so it waits to be asked for.
	if not Fingers.used and not Pad.on: _box.grab_focus()

## Something in the bag or the bank has changed.
func changed() -> void:
	if _write == null: return
	if not offer.is_empty(): _count()
	elif not buying: fill(true)
	else: _cells.queue_redraw()

# ---------------------------------------------------------------- one offer
func pick(id: String, qty := 0) -> void:
	offer = {"id": id, "qty": qty if qty > 0 else (1 if buying else Game.owned(id)), "price": price_of(id)}
	_browse.visible = false
	_write.visible = true
	_parts.icon.texture = DB.icon(id)
	_parts.name.text = ("Buy: " if buying else "Sell: ") + DB.item_name(id)
	_parts.about.text = DB.items[id].examine
	_parts.most.text = "Max" if buying else "All"
	_say_numbers()
	_count()
	if not Fingers.used and not Pad.on: _parts.qty.grab_focus()

func _make_write() -> void:
	_write = Control.new()
	_write.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_write.size = size
	add_child(_write)
	Ui.button(_write, "Back to the list", Rect2(14, 150, 130, 28), show_list, 17)
	_parts.icon = Ui.icon(_write, null, Vector2(20, 186), 48)
	_parts.name = Ui.label(_write, "", Vector2(80, 184), Ui.ORANGE, 22)
	_parts.about = Ui.label(_write, "", Vector2(80, 208), Color("#e0d4b8"), 16, 450)
	Ui.label(_write, "How many", Vector2(20, 262), Color.WHITE, 18)
	Ui.label(_write, "Price each", Vector2(20, 302), Color.WHITE, 18)
	for q: Array in [["qty", 256], ["price", 296]]:
		var e := LineEdit.new()
		e.position = Vector2(108, q[1])
		e.size = Vector2(118, 32)
		e.alignment = HORIZONTAL_ALIGNMENT_RIGHT
		e.select_all_on_focus = true
		e.text_changed.connect(func(t: String) -> void: offer[q[0]] = Exchange.number(t); _count())
		e.text_submitted.connect(func(_t: String) -> void: _say_numbers(); e.release_focus())
		e.focus_exited.connect(func() -> void: if not offer.is_empty(): _say_numbers())
		_write.add_child(e)
		_parts[q[0]] = e
	var steps := [["-10", -10], ["-1", -1], ["+1", 1], ["+10", 10], ["+100", 100]]
	for i in steps.size(): Ui.button(_write, steps[i][0], Rect2(232 + i * 51, 256, 48, 32), func() -> void: _more(steps[i][1]), 17)
	_parts.most = Ui.button(_write, "", Rect2(487, 256, 47, 32), func() -> void: offer.qty = most(); _say_numbers(); _count(), 17)
	for i in 3: Ui.button(_write, ["Less", "The going rate", "More"][i], Rect2([232, 300, 438][i], 296, [64, 134, 96][i], 32), func() -> void: _dearer(i - 1), 17)
	_parts.speed = Ui.label(_write, "", Vector2(20, 336), Color("#e0d4b8"), 17)
	_parts.total = Ui.label(_write, "", Vector2(20, 366), Ui.YELLOW, 22)
	_parts.note = Ui.label(_write, "", Vector2(20, 394), Color("#e0d4b8"), 17, 510)
	_parts.go = Ui.button(_write, "", Rect2(114, 446, 320, 40), _confirm, 20)

## The most that can be bought with the coins there are, or sold.
func most() -> int:
	if not buying: return maxi(1, Game.owned(offer.id))
	return clampi(Game.owned("coins") / maxi(1, int(offer.price)), 1, maxi(1, Exchange.limit(offer.id) - Exchange.bought(offer.id)))

func _more(n: int) -> void:
	# From 1, "+10" makes 10 and not 11.
	offer.qty = maxi(1, (0 if int(offer.qty) == 1 and n > 1 else int(offer.qty)) + n)
	if not buying: offer.qty = mini(int(offer.qty), maxi(1, Game.owned(offer.id)))
	_say_numbers()
	_count()

func _dearer(way: int) -> void:
	var was := int(offer.price)
	offer.price = price_of(offer.id) if way == 0 else maxi(1, roundi(was * (1.0 + way * 0.05)))
	if way != 0 and int(offer.price) == was: offer.price = maxi(1, was + way)
	_say_numbers()
	_count()

func _say_numbers() -> void:
	_parts.qty.text = Ui.commas(int(offer.qty))
	_parts.price.text = Ui.commas(int(offer.price))

## Adds it up, says how long it is likely to take, and why it cannot be placed if it cannot.
func _count() -> void:
	var n := int(offer.qty)
	var each := int(offer.price)
	var guide := price_of(offer.id)
	var total := n * each
	var left := Exchange.limit(offer.id) - Exchange.bought(offer.id)
	_parts.speed.text = "The going rate is %s. %s" % [Ui.commas(guide), Exchange.speed(offer.id, buying, each)]
	_parts.total.text = "Total: %s coins" % Ui.commas(total)
	if buying: _parts.note.text = "You have %s coins, counting Left Luggage. There are %s more to be had before sunrise." % [Ui.commas(Game.owned("coins")), Ui.commas(maxi(0, left))]
	else: _parts.note.text = "You get %s coins. The clerk keeps one in fifty, for pegs. You have %s of these, counting Left Luggage." % [Ui.commas(total - Exchange.pegs(total)), Ui.commas(Game.owned(offer.id))]
	var stop := ""
	if Game.offers.find(null) < 0: stop = "All four pegs are in use"
	elif n < 1: stop = "Type how many"
	elif each < 1: stop = "Type a price"
	elif buying and total > Game.owned("coins"): stop = "%s coins short" % Ui.commas(total - Game.owned("coins"))
	elif not buying and n > Game.owned(offer.id): stop = "You only have %s" % Ui.commas(Game.owned(offer.id))
	_parts.go.disabled = stop != ""
	_parts.go.text = stop if stop != "" else ("%s %s for %s coins" % ["Buy" if buying else "Sell", Ui.commas(n), Ui.commas(total)])

func _confirm() -> void:
	if Exchange.place(Game.offers.find(null), buying, offer.id, int(offer.qty), int(offer.price)): show_list()
