class_name Windows
extends Control
## Pop-up windows: bank, shops, exchange, making things, building, the shipyard, port tasks, skill guides, quest log and maps.

var hud: Hud
var win: Panel
var win_name := ""
var bank_grid: GridContainer
var bank_search := ""
var bank_info: Label
var shop_id := ""
var shop_grid: GridContainer
var make_qty := Game.INV_SIZE

func setup() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Game.bank_changed.connect(func() -> void:
		if win_name == "bank": _fill_bank()
		elif win_name == "exchange": market.changed())
	Game.inv_changed.connect(func() -> void:
		if win_name == "shop": _fill_shop()
		elif win_name == "exchange": market.changed())
	Game.offers_changed.connect(func() -> void: if win_name == "exchange": market.refresh())

func layout(v: Vector2) -> void: if win: win.position = _spot(v, win.size)
func _spot(v: Vector2, s: Vector2) -> Vector2: return Vector2(maxf(6, (v.x - Hud.RIGHT - s.x) / 2), clampf((v.y - 40 - s.y) / 2, 6, maxf(6, v.y - s.y - 6))).floor()
func any_open() -> bool: return win != null or hud.chat_over.visible
func covers(m: Vector2) -> bool: return win != null and win.get_global_rect().has_point(m)

func close_all() -> void:
	if win:
		win.queue_free()
		win = null
	win_name = ""
	hud.set_action_text([])

func open(id: String, title: String, s: Vector2, tex := "stone") -> Panel:
	close_all()
	# Only the bank, shops and the Exchange change what a click on the bag does. They turn it on after this.
	hud.set_mode("")
	win_name = id
	win = Ui.panel(self, Rect2(_spot(get_viewport_rect().size, s), s), tex)
	Ui.label(win, title, Vector2(44, 13), Ui.ORANGE if tex != "parchment" else Color("#7f0000"), 26, s.x - 88, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.patch(win, "X", Rect2(s.x - 40, 6, 34, 32), func() -> void: hud.close_windows(), "ember", 17)
	return win

func entry(verb: String, target: String, fn: Callable) -> Dictionary: return {"verb": verb, "target": target, "col": "#ff9040", "fn": fn, "ui": true}

# ---------------------------------------------------------------- bank
## 0 shows everything.
var bank_tab := 0
var _tab_bar: Control

func open_bank() -> void:
	open("bank", "Left Luggage", Vector2(530, 526))
	hud.show_tab("inv")
	hud.set_mode("bank")
	bank_search = ""
	var s := LineEdit.new()
	s.placeholder_text = "Search"
	s.position = Vector2(26, 46)
	s.size = Vector2(150, 28)
	s.text_changed.connect(func(t: String) -> void: bank_search = t.to_lower(); _fill_bank())
	win.add_child(s)
	bank_info = Ui.label(win, "", Vector2(186, 51), Color("#e0d4b8"), 16)
	_tab_bar = Control.new()
	_tab_bar.position = Vector2(26, 82)
	win.add_child(_tab_bar)
	var v := Ui.scroll(win, Rect2(28, 118, 476, 350))
	bank_grid = GridContainer.new()
	bank_grid.columns = 9
	v.add_child(bank_grid)
	_amounts(win, Vector2(26, 480), [1, 5, 10, 1 << 30], hud.panels.bank_mode, func(n: int) -> void: hud.panels.bank_mode = n; hud.panels.refresh_inv())
	Ui.button(win, "Put all in", Rect2(320, 476, 88, 30), func() -> void: Game.deposit_all(), 17)
	Ui.button(win, "Take off all", Rect2(412, 476, 92, 30), func() -> void: Game.deposit_worn(), 17)
	Game.bank_tab = bank_tab
	_fill_bank()

## Everything that has been said and done lately, newest at the bottom.
func open_day() -> void:
	open("day", "The Day So Far", Vector2(470, 420), "parchment")
	var v := Ui.scroll(win, Rect2(24, 50, 428, 346))
	if hud.chat.lines.is_empty(): Ui.label(v, "Nothing yet. It's early.", Vector2.ZERO, Color.BLACK, 18, 410)
	for l: Array in hud.chat.lines: Ui.label(v, l[0] if l[3] == 1 else "%s  (%d times)" % [l[0], l[3]], Vector2.ZERO, l[4], 18, 410)
	await get_tree().process_frame
	if win_name == "day" and is_instance_valid(v): (v.get_parent() as ScrollContainer).scroll_vertical = 1 << 20

## Buttons for how many, and a box to type any other number.
func _amounts(parent: Control, at: Vector2, list: Array, now: int, cb: Callable) -> void:
	Ui.label(parent, "Amount:", at)
	var btns: Array = []
	var x := LineEdit.new()
	var mark := func(n: int) -> void:
		for j in list.size(): btns[j].add_theme_stylebox_override("normal", Ui.button_box(Color("#8a2f1f") if list[j] == n else Color("#5d5040")))
	for i in list.size():
		var n: int = list[i]
		btns.append(Ui.button(parent, "All" if n > 1000 or (i == list.size() - 1 and n == Game.INV_SIZE) else str(n), Rect2(at.x + 66 + i * 40, at.y - 4, 37, 30), func() -> void: x.text = ""; mark.call(n); cb.call(n)))
	x.placeholder_text = "X"
	x.position = Vector2(at.x + 66 + list.size() * 40, at.y - 4)
	x.size = Vector2(54, 30)
	x.max_length = 7
	x.tooltip_text = "Type any other amount"
	if not now in list: x.text = str(now)
	x.text_changed.connect(func(t: String) -> void:
		var n := maxi(1, t.to_int())
		if t.to_int() > 0: mark.call(n); cb.call(n))
	x.text_submitted.connect(func(_t: String) -> void: x.release_focus())
	parent.add_child(x)
	mark.call(now)

func _fill_bank() -> void:
	Ui.clear(bank_grid)
	bank_info.text = "%d kind%s (there's no limit), worth %s coins" % [Game.bank.size(), "" if Game.bank.size() == 1 else "s", Ui.commas(Game.bank_worth())]
	# The tabs. Drag an item on to one, or right-click it.
	Ui.clear(_tab_bar)
	var last := 0
	for b: Dictionary in Game.bank: last = maxi(last, int(b.get("tab", 0)))
	for t in mini(last + 2, 10):
		var b := BankTab.new()
		b.tab = t
		b.position = Vector2(t * 47, 0)
		b.size = Vector2(45, 30)
		b.focus_mode = Control.FOCUS_NONE
		b.text = "All" if t == 0 else ("+" if t > last else "")
		b.tooltip_text = "Everything" if t == 0 else ("Drag an item here to start a new tab" if t > last else "Tab %d. Drag items here" % t)
		if t == bank_tab: b.add_theme_stylebox_override("normal", Ui.button_box(Color("#8a2f1f")))
		b.pressed.connect(func() -> void:
			if t > last: Game.say("Drag an item on to the + to start a new tab."); return
			bank_tab = t
			Game.bank_tab = t
			_fill_bank())
		_tab_bar.add_child(b)
		if t > 0 and t <= last:
			for e: Dictionary in Game.bank: if int(e.get("tab", 0)) == t: Ui.icon(b, DB.icon(e.id), Vector2(9, 1), 28); break
	if bank_tab > last: bank_tab = 0; Game.bank_tab = 0
	var list: Array = Game.bank.filter(func(b: Dictionary) -> bool: return bank_tab == 0 or bank_search != "" or int(b.get("tab", 0)) == bank_tab)
	if bank_tab == 0:
		var order: Array = []
		for t in range(1, last + 1): order.append_array(list.filter(func(b: Dictionary) -> bool: return int(b.get("tab", 0)) == t))
		order.append_array(list.filter(func(b: Dictionary) -> bool: return int(b.get("tab", 0)) == 0))
		list = order
	for b: Dictionary in list:
		if bank_search != "" and not Count.thing(b.id).contains(bank_search): continue
		var id: String = b.id
		var s := ItemSlot.new()
		s.custom_minimum_size = Vector2(48, 44)
		s.bank = id
		s.put(id, int(b.qty))
		s.entries = func() -> Array:
			var l: Array = []
			var order := [1, 5, 10, 1 << 30]
			order.erase(hud.panels.bank_mode)
			order.push_front(hud.panels.bank_mode)
			for n: int in order: l.append(entry("Withdraw-%s" % ("All" if n >= 1 << 30 else str(n)), DB.item_name(id), func() -> void: Game.withdraw(id, n)))
			l.append(entry("Examine", DB.item_name(id), func() -> void: Game.say(DB.items[id].examine); Packs.looked("item", id)))
			var at := int(b.get("tab", 0))
			for t in mini(last + 2, 10): if t != at: l.append(entry("Move to %s" % ("no tab" if t == 0 else ("a new tab" if t > last else "tab %d" % t)), DB.item_name(id), func() -> void: bank_move(id, t)))
			return l
		bank_grid.add_child(s)
	if bank_grid.get_child_count() > 0: return
	var l := Label.new()
	l.text = "Nothing in here is called that." if bank_search != "" else Fingers.words("Nothing yet. Click on something in your satchel, and it'll be looked after for as long as you like. You can ask for it at any Left Luggage, in any town.")
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 440
	l.add_theme_font_size_override("font_size", 18)
	l.add_theme_color_override("font_color", Color("#cdbfe0"))
	bank_grid.add_child(l)

func bank_move(id: String, to: int) -> void:
	var i := Game.bank_index(id)
	if i < 0: return
	Game.bank[i]["tab"] = to
	# Close the gap when a tab has become empty.
	for t in range(8, 0, -1):
		if Game.bank.any(func(b: Dictionary) -> bool: return int(b.get("tab", 0)) == t): continue
		for b: Dictionary in Game.bank: if int(b.get("tab", 0)) > t: b.tab = int(b.tab) - 1
	Game.bank_changed.emit()

## Puts one item before another in the bank.
func bank_sort(id: String, before: String) -> void:
	var a := Game.bank_index(id)
	if a < 0 or id == before: return
	var e: Dictionary = Game.bank.pop_at(a)
	var b := Game.bank_index(before)
	e["tab"] = int(Game.bank[b].get("tab", 0))
	Game.bank.insert(b, e)
	Game.bank_changed.emit()

# ---------------------------------------------------------------- shops
func stock(id: String) -> Dictionary:
	if not Game.shop_stock.has(id):
		Game.shop_stock[id] = {}
		for s: Array in DB.SHOPS[id].stock: Game.shop_stock[id][s[0]] = s[1]
	return Game.shop_stock[id]

func open_shop(id: String) -> void:
	shop_id = id
	open("shop", DB.SHOPS[id].name, Vector2(500, 424))
	hud.show_tab("inv")
	hud.set_mode("shop")
	shop_x = 1
	sold = []
	var v := Ui.scroll(win, Rect2(16, 52, 470, 286))
	shop_grid = GridContainer.new()
	shop_grid.columns = 2
	shop_grid.add_theme_constant_override("h_separation", 4)
	shop_grid.add_theme_constant_override("v_separation", 4)
	v.add_child(shop_grid)
	_amounts(win, Vector2(20, 354), [1, 5, 10, 50], shop_x, func(n: int) -> void: shop_x = n; _fill_shop())
	Ui.icon(win, DB.icon("coins"), Vector2(452, 348), 28)
	_purse = Ui.label(win, "", Vector2(330, 353), Color("#f2c14e"), 19, 118, HORIZONTAL_ALIGNMENT_RIGHT)
	Ui.label(win, "%s something in your satchel to sell it." % Fingers.tap(), Vector2(20, 390), Color("#e0d4b8"), 17)
	_back = Ui.button(win, "Take it back", Rect2(336, 384, 148, 28), take_back, 17)
	_fill_shop()

## How many are bought or sold with one click.
var shop_x := 1
## The last thing sold on this visit: [item, how many, what was paid for each].
var sold: Array = []
var _purse: Label
var _back: Button

func _counts() -> Array:
	var l := [1, 5, 10, 50]
	l.erase(shop_x)
	l.push_front(shop_x)
	return l

## It was a mistake. The shop does not mind.
func take_back() -> void:
	if sold.is_empty(): return
	var cost: int = int(sold[1]) * int(sold[2])
	var st := stock(shop_id)
	if Game.count("coins") < cost: Game.say("You've already spent some of what they gave you for that."); return
	if cost > 0: Game.remove_item("coins", cost)
	st[sold[0]] = maxi(0, int(st.get(sold[0], 0)) - int(sold[1]))
	Game.give(sold[0], sold[1])
	sold = []
	Sfx.play("coins", 0.6)
	_fill_shop()

func buy_price(id: String) -> int: return maxi(1, int(DB.items[id].value))
func sell_price(id: String) -> int: return int(DB.worth(id) * 0.4 * Knacks.more("crafting"))

func _fill_shop() -> void:
	Ui.clear(shop_grid)
	var st := stock(shop_id)
	_purse.text = Ui.commas(Game.count("coins"))
	_back.visible = not sold.is_empty()
	if not sold.is_empty(): _back.tooltip_text = "%s, for %s coins" % [Count.items(sold[0], int(sold[1])), Ui.commas(int(sold[1]) * int(sold[2]))]
	for id: String in st:
		var s := PriceTag.new()
		s.price = buy_price(id)
		s.can_pay = Game.has("coins", s.price)
		s.put(id, int(st[id]))
		s.entries = func() -> Array:
			var nm := DB.item_name(id)
			var l: Array = []
			for n: int in _counts(): l.append(entry("Buy %d" % n, "%s for %s coins" % [nm, Ui.commas(buy_price(id) * n)], func() -> void: shop_buy(id, n)))
			l.append(entry("Examine", nm, func() -> void: Game.say(DB.items[id].examine)))
			return l
		shop_grid.add_child(s)

func shop_buy(id: String, n: int) -> void:
	var st := stock(shop_id)
	var got := 0
	var most := mini(n, int(st.get(id, 0)))
	if most == 0: Game.say("The shop has run out of stock."); return
	if DB.stackable(id):
		got = mini(most, Game.count("coins") / buy_price(id))
		if got > 0:
			if not Game.can_hold(id): Game.no_room("There isn't enough room in your satchel."); return
			Game.remove_item("coins", got * buy_price(id))
			Game.add_item(id, got)
	else:
		while got < most and Game.has("coins", buy_price(id)):
			Game.remove_item("coins", buy_price(id))
			if Game.free_slots() == 0:
				Game.add_item("coins", buy_price(id))
				Game.no_room("There isn't enough room in your satchel.")
				break
			Game.add_item(id)
			got += 1
	if got == 0 and Game.count("coins") < buy_price(id): Game.say("You don't have enough coins.")
	st[id] = int(st[id]) - got
	if got > 0: Game.note("buy", id, got)
	if got > 0: Sfx.play("coins", 0.6)
	if win_name == "shop": _fill_shop()

func shop_sell(id: String, n: int) -> void:
	var st := stock(shop_id)
	if id == "coins" or DB.items[id].get("untradeable", false): Game.say("You can't sell that."); return
	if not DB.SHOPS[shop_id].get("buys_all", false) and not st.has(id): Game.say("This shop doesn't buy that. Try Odile's General Store."); return
	n = mini(n, Game.count(id))
	Game.remove_item(id, n)
	if sell_price(id) * n > 0: Game.give("coins", sell_price(id) * n)
	st[id] = int(st.get(id, 0)) + n
	if n > 0: Game.note("sell", id, n)
	if n > 0: sold = [id, n, sell_price(id)]
	Sfx.play("coins", 0.6)
	_fill_shop()

func restock() -> void:
	for sid: String in Game.shop_stock:
		var base: Dictionary = {}
		for s: Array in DB.SHOPS[sid].stock: base[s[0]] = s[1]
		var st: Dictionary = Game.shop_stock[sid]
		for id: String in st.keys():
			var b: int = base.get(id, 0)
			st[id] = move_toward(int(st[id]), b, maxi(1, b / 20))
			if int(st[id]) == 0 and b == 0: st.erase(id)
	if win_name == "shop": _fill_shop()

# ---------------------------------------------------------------- exchange
var market: ExchangeView

func open_exchange() -> void:
	# As tall as there is room for above the chat box.
	var high := clampf(get_viewport_rect().size.y - 176.0, 500.0, 640.0)
	open("exchange", "The Pegboard", Vector2(ExchangeView.WIDE, high))
	hud.show_tab("inv")
	hud.set_mode("exchange")
	market = ExchangeView.new()
	win.add_child(market)
	market.setup(hud, high)

## Something in the bag was clicked while the Exchange is open.
func offer_sell(id: String) -> void:
	if not Exchange.tradeable(id): Game.say("You can't sell that here."); return
	if win_name != "exchange": open_exchange()
	market.buying = false
	market.pick(id, Game.count(id))

# ---------------------------------------------------------------- making things
func open_make(list: Array[Dictionary], at: WorldObject) -> void:
	list = list.duplicate()
	# What can be made out of something that you have already comes first.
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.level < b.level if a.has("over") == b.has("over") else a.has("over"))
	var cols := mini(6, maxi(3, list.size()))
	var rows := ceili(list.size() / float(cols))
	var s := Vector2(cols * 84 + 44, minf(130 + rows * 94, 470))
	open("make", "What will you %s?" % ("make" if list.size() > 1 else String(list[0].verb).get_slice(" ", 0)), Vector2(maxf(s.x, 380), s.y))
	var v := Ui.scroll(win, Rect2(20, 46, win.size.x - 34, s.y - 104))
	var g := GridContainer.new()
	g.columns = cols
	v.add_child(g)
	for r in list:
		var b := Button.new()
		b.custom_minimum_size = Vector2(80, 88)
		b.focus_mode = Control.FOCUS_NONE
		var slow := Actions.slow(r)
		var ok := slow > 0.0 and Actions.can_make(r)
		var needs := ""
		for i: String in r["in"]: needs += "\n" + Count.items(i, int(r["in"][i]))
		b.tooltip_text = "%s\n%s level %d, %s XP%s%s" % [DB.item_name(r.out) + (", made over" if r.has("over") else ""), DB.skill_name(r.skill), r.level, str(r.xp).trim_suffix(".0"), needs, "" if slow <= 1.0 else "\nIt'll take you %.1f times as long" % slow]
		b.pressed.connect(func() -> void: var q := make_qty; hud.close_windows(); Actions.produce(r, q, at))
		g.add_child(b)
		var ic := Ui.icon(b, DB.icon(r.out), Vector2(20, 4), 40)
		if r.has("over"): b.add_theme_stylebox_override("normal", Ui.button_box(Color("#8a4a1f"))); Ui.icon(b, DB.icon(r["in"].keys()[0]), Vector2(2, 2), 22); Ui.label(b, ">", Vector2(20, 0), Ui.YELLOW, 15)
		if not ok: ic.modulate = Color(0.3, 0.3, 0.3)
		Ui.label(b, DB.item_name(r.out), Vector2(2, 44), Color.WHITE if ok else Color("#a09080"), 15, 76, HORIZONTAL_ALIGNMENT_CENTER)
		if r.qty > 1: Ui.label(b, "x%d" % r.qty, Vector2(4, 0), Ui.YELLOW, 15)
	_amounts(win, Vector2(24, win.size.y - 44), [1, 5, 10, Game.INV_SIZE], make_qty, func(n: int) -> void: make_qty = n)

# ---------------------------------------------------------------- a garden bed
## The three rows, who is in them and how they get on. A seed that is clicked goes to bed in the row that is picked out.
func open_bed(o: WorldObject, pick := -1) -> void:
	var pid: String = o.data.pid
	var b := Farming.bed(pid)
	open("bed", "Herb bed" if o.data.kind == "herb" else "Garden bed", Vector2(524, 470), "parchment")
	Ui.label(win, "Three to a bed. It matters who's next to whom.%s" % (" It's had its compost." if b.compost else ""), Vector2(20, 44), Color.BLACK, 17, 484, HORIZONTAL_ALIGNMENT_CENTER)
	if pick < 0 or not b.rows[pick].is_empty():
		pick = -1
		for i in Farming.ROWS: if pick < 0 and b.rows[i].is_empty(): pick = i
	var live: Array = []
	for i in Farming.ROWS:
		var r: Dictionary = b.rows[i]
		var c := Ui.panel(win, Rect2(20 + i * 166, 72, 152, 116), "dark")
		if i == pick: c.add_theme_stylebox_override("panel", Ui.box(Color("#4a3a62"), Ui.ORANGE, 3))
		c.mouse_filter = Control.MOUSE_FILTER_STOP
		c.gui_input.connect(func(e: InputEvent) -> void: if e is InputEventMouseButton and e.pressed and r.is_empty(): open_bed(o, i))
		if r.is_empty(): Ui.label(c, "Empty", Vector2(0, 46), Color("#b7a8cf"), 18, 152, HORIZONTAL_ALIGNMENT_CENTER); continue
		Ui.icon(c, DB.icon(String(DB.CROPS[r.s].gives).trim_prefix("grimy_")), Vector2(56, 6), 40)
		Ui.label(c, Farming.called(r.s), Vector2(0, 46), Ui.ORANGE, 18, 152, HORIZONTAL_ALIGNMENT_CENTER)
		var bar := ProgressBar.new()
		bar.show_percentage = false
		bar.position = Vector2(16, 74); bar.size = Vector2(120, 8); bar.max_value = 1.0
		bar.add_theme_stylebox_override("background", Ui.box(Color("#1c1328"), Color(0, 0, 0, 0), 0))
		bar.add_theme_stylebox_override("fill", Ui.box(Color("#8fbf6a"), Color(0, 0, 0, 0), 0))
		c.add_child(bar)
		var l := Ui.label(c, "", Vector2(0, 86), Color("#e0d4b8"), 16, 152, HORIZONTAL_ALIGNMENT_CENTER)
		live.append([r, bar, l])
	var tell := func() -> void:
		for q: Array in live: q[1].value = Farming.along(q[0]); q[2].text = "Ready" if Farming.ripe(q[0]) else Farming.wait(Farming.left(q[0]))
	tell.call()
	var clock := Timer.new()
	clock.wait_time = 1.0; clock.autostart = true
	clock.timeout.connect(tell)
	win.add_child(clock)
	for i in Farming.ROWS - 1:
		var m := Farming.between(b.rows[i].get("s", ""), b.rows[i + 1].get("s", ""))
		if m[0] == 0: continue
		Ui.label(win, m[1], Vector2(24 + i * 242, 194), Color("#2f6a2a") if m[0] > 0 else Color("#a02a1a"), 16, 234, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.label(win, "Who's next?" if pick >= 0 else "The bed's full.", Vector2(20, 240), Color("#7f0000"), 18, 484, HORIZONTAL_ALIGNMENT_CENTER)
	var v := Ui.scroll(win, Rect2(28, 266, 472, 98))
	var g := GridContainer.new()
	g.columns = 9
	v.add_child(g)
	var ids: Array = DB.CROPS.keys().filter(func(s: String) -> bool: return DB.CROPS[s].type == o.data.kind and Game.has(s))
	for s: String in ids:
		var q := ItemSlot.new()
		q.custom_minimum_size = Vector2(48, 46)
		q.put(s, Game.count(s))
		q.dim = pick < 0
		q.entries = func() -> Array: return [entry("Tuck in", DB.item_name(s), func() -> void:
			if pick < 0 or o.dist(Game.player.tile) > 2: return
			if Farming.sow(o, pick, s): open_bed(o)), entry("Fill the bed with", DB.item_name(s), func() -> void: if o.dist(Game.player.tile) <= 2 and Farming.fill(o, s) > 0: open_bed(o))]
		g.add_child(q)
	if ids.is_empty(): Ui.label(win, "You've no seeds for this kind of bed. Tansy has some, and so do birds.", Vector2(20, 292), Color.BLACK, 17, 484, HORIZONTAL_ALIGNMENT_CENTER)
	else:
		# What is known about whoever is already lying next to the empty place.
		var next_to: Array = []
		for k in [pick - 1, pick + 1]: if pick >= 0 and k >= 0 and k < Farming.ROWS and not b.rows[k].is_empty() and not b.rows[k].s in next_to: next_to.append(b.rows[k].s)
		var known: Array = next_to.map(func(s: String) -> String: return "%s: %s" % [Farming.called(s), Farming.notes(s).strip_edges()])
		Ui.label(win, "\n".join(known) if not known.is_empty() else (Fingers.way("Rest on a seed to see who it gets on with.", "Press and hold a seed to see who it gets on with.", "Stop on a seed to see who it gets on with.")), Vector2(20, 366), Color("#5a4a3a"), 16, 484, HORIZONTAL_ALIGNMENT_CENTER)
	var ripe: bool = b.rows.any(Farming.ripe)
	var x := 262.0 - (156.0 if ripe and Game.has("compost") and not b.compost else 75.0)
	if Game.has("compost") and not b.compost: Ui.patch(win, "Dig in compost", Rect2(x, 404, 150, 40), func() -> void: if Farming.compost(o): open_bed(o), "moss", 18); x += 162.0
	if ripe: Ui.patch(win, "Pick it all", Rect2(x, 404, 150, 40), func() -> void: close_all(); Game.player.interact(o, "Harvest"), "ember", 18)

# ---------------------------------------------------------------- a stall
## Theirs along the top, yours underneath, and what your chances are.
func open_swap(o: WorldObject, mine := "", pick := 0) -> void:
	open("swap", o.def.name, Vector2(440, 424), "parchment")
	Ui.label(win, "Take something, and leave something like it.", Vector2(20, 44), Color.BLACK, 18, 400, HORIZONTAL_ALIGNMENT_CENTER)
	var l := Swap.shelf(o)
	for i in l.size():
		var it: Dictionary = l[i]
		var sold: bool = int(it.back) > 0
		var s := ItemSlot.new()
		s.frame = true
		s.custom_minimum_size = Vector2(64, 60)
		s.position = Vector2(220 - l.size() * 41 + i * 82 + 9, 74)
		s.size = Vector2(64, 60)
		s.selected = i == pick and not sold
		s.dim = sold
		s.put(it.id, int(it.n))
		s.entries = func() -> Array: return [entry("Take", DB.item_name(it.id), func() -> void: open_swap(o, mine, i))]
		win.add_child(s)
		if sold: Ui.label(win, "yours", Vector2(s.position.x, 134), Color("#8a7a5c"), 15, 64, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.label(win, "What will you leave?", Vector2(20, 158), Color("#7f0000"), 18, 400, HORIZONTAL_ALIGNMENT_CENTER)
	var v := Ui.scroll(win, Rect2(24, 184, 396, 142))
	var g := GridContainer.new()
	g.columns = 8
	v.add_child(g)
	var ids: Array = []
	for e: Variant in Game.inv: if e != null and not e.id in ids and Swap.can_leave(e.id): ids.append(e.id)
	for id: String in ids:
		var s := ItemSlot.new()
		s.custom_minimum_size = Vector2(46, 44)
		s.put(id, Game.count(id))
		s.selected = id == mine
		s.entries = func() -> Array: return [entry("Leave", DB.item_name(id), func() -> void: open_swap(o, id, pick))]
		g.add_child(s)
	var free: bool = pick < l.size() and int(l[pick].back) == 0
	var c := Swap.chance(o, l[pick].id, mine) if free and mine in ids else 0.0
	var words := "You've nothing you could leave." if ids.is_empty() else ("They're watching you. Wait a bit." if Swap.watched(o) > 0 else ("Choose one of each." if c <= 0.0 else "%s (%d in 100)" % [Swap.say(c), roundi(c * 100.0)]))
	Ui.label(win, words, Vector2(20, 334), Color.BLACK, 18, 400, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.patch(win, "Swap them", Rect2(140, 366, 160, 40), func() -> void:
		if c <= 0.0: return
		if Game.player.busy > 0: return
		Swap.swap(o, pick, mine)
		if win_name == "swap": open_swap(o, mine if Game.has(mine) else "", pick if int(Swap.shelf(o)[pick].back) == 0 else (pick + 1) % Swap.SHELF), "ember", 19)

# ---------------------------------------------------------------- skill guides
## Things to do that are not in any table: courses, locks, altars and the like.
const PLACES := {
	"agility": [[75, "The Constitutional, the Laurels", "la_wreath"], [90, "The Constitutional, briskly", "la_wreath"], [30, "Sledge run, the Roof", "racing_sledge"], [45, "Ice tunnel, Frostholm", "mammoth_cloak"], [52, "Geyser steps, Kettle Hills", "steel_boots"], [52, "The Long Way Round, the Verge", "canopy_boots"]],
	"thieving": [[8, "Pick a small locked tin", "tr_box_0"], [30, "Pick a locked tin", "tr_box_1"], [54, "Pick a battered strongbox", "tr_box_2"], [77, "Pick a banded strongbox", "tr_box_3"], [38, "Rob Nan's vault, Bandit Hollow", "crypt_key"], [50, "Crack wall safes, Tallowgate", "coins"], [78, "Force the raiders' strongbox, Glassmoor", "shard_sabre"], [85, "Strongboxes in the Forfeit", "gold_bar"]],
	"hunter": [[6, "Birdhouse: plain", "tr_house_normal"], [18, "Birdhouse: oak", "tr_house_oak"], [31, "Birdhouse: willow", "tr_house_willow"], [45, "Birdhouse: maple", "tr_house_maple"], [60, "Birdhouse: yew", "tr_house_yew"], [74, "Birdhouse: elder", "tr_house_elder"], [87, "Birdhouse: kingswood", "tr_house_kingswood"], [17, "Follow fox trails, Greyoak", "scrap_easy"], [52, "Jar wisps, the Sallowfen", "wisp_jar"]],
	"farming": [[20, "Take honey from the hives", "honey"]],
	"firemaking": [[10, "Burn charcoal in a clamp", "tr_charcoal"], [20, "Light the lamps of Tallowgate", "candle"], [50, "Beacons and the ash altar, the Roof", "larch_logs"]],
	"prayer": [[1, "Tend the wayside shrines", "wax_candle"], [50, "Incense and the ash altar, the Roof", "holy_symbol"]]}

static func unlocks(skill: String) -> Array:
	var l: Array = []
	for id: String in DB.items:
		var it: Dictionary = DB.items[id]
		if it.has("equip") and it.equip.req.has(skill): l.append([it.equip.req[skill], ("Grown into: " if Fit.grows(it) else "Wear ") + it.name.to_lower(), id])
	for r in DB.recipes: if r.skill == skill and r.xp > 1.0 and not r.has("old"): l.append([r.level, "%s: %s" % [String(r.verb).get_slice(" ", 0).capitalize(), DB.item_name(r.out)], r.out])
	match skill:
		"strength":
			var last := 0
			for n in range(1, 100):
				var hit := int(((n + 11) * 64 + 320) / 640.0)
				if hit > last: l.append([n, "Hit up to %d with bare hands" % hit, "strength_potion_3"])
				last = hit
		"woodcutting": for t: String in DB.TREES: l.append([DB.TREES[t].level, "Fell %s" % ("trees" if t == "tree" else t.trim_suffix("_tree").replace("_", " ") + " trees"), DB.TREES[t].log])
		"mining": for r: String in DB.ROCKS: l.append([DB.ROCKS[r].level, "Split %s" % (r.replace("_", " ") + ("" if r in ["paydirt", "essence"] else " rocks")), DB.ROCKS[r].ore if DB.ROCKS[r].ore != "" else "uncut_ruby"])
		"fishing": for f: String in DB.FISHING: for c: Array in DB.FISHING[f]["catch"]: l.append([c[1], "%s: %s" % [f, DB.item_name(c[0]).replace("Raw ", "")], c[0]])
		"firemaking": for g: String in DB.LOGS: l.append([DB.LOGS[g][0], "Burn " + Count.thing(g), g])
		"runecraft":
			for a: String in DB.ALTARS: l.append([DB.ALTARS[a][0], "%s motes. The well runs high %s" % [DB.mote(a).capitalize(), Wells.HIGH.get(a, [[], 0, 0, "now and then"])[3]], a + "_rune"])
			for i in Charms.PAIRS.size(): l.append([6 + i * 4, "Combine: " + Count.thing(Charms.PAIRS.keys()[i]), Charms.PAIRS.keys()[i]])
		"farming":
			for c: String in DB.CROPS: l.append([DB.CROPS[c].level, "Grow " + Count.thing(DB.CROPS[c].gives).replace("muddy ", ""), c])
			var trees := preload("res://scripts/content/trades/rows.gd")
			for c: String in trees.TIMBER: l.append([trees.TIMBER[c][1], "Grow your own " + trees.TIMBER[c][0], c])
			for c: String in trees.FRUIT: l.append([trees.FRUIT[c][1], "Grow a " + trees.FRUIT[c][0], c])
		"thieving":
			for p: String in DB.PICKPOCKET: l.append([DB.PICKPOCKET[p].level, "Pickpocket: " + DB.NPCS[p].name, "coins"])
			for s: String in DB.STALLS: l.append([DB.STALLS[s].level, "Swap things at %s" % Swap.called(s), DB.STALLS[s].loot[0][0]])
			l.append([45, "Pick the lock on the old chest", "uncut_emerald"])
		"construction":
			for m: String in House.ROOMS: if m != "garden": l.append([House.ROOMS[m][0], "Room: " + m, "stone_brick"])
			for k: String in House.BUILDS: for i in House.BUILDS[k].size(): l.append([House.BUILDS[k][i][1], "Build: " + String(House.BUILDS[k][i][0]).to_lower(), House.model(k, i + 1)])
			for i in range(2, Sea.HULLS.size()): l.append([Sea.HULLS[i].build, "Boat: " + String(Sea.HULLS[i].name).to_lower(), Sea.HULLS[i].model])
		"hunter":
			for n: String in Hunter.PREY: l.append([Hunter.PREY[n].level, "%s: %s" % [{"snare": "Bird table", "box": "Hat box", "log": "Warm stove", "net": "Warm bath", "": "Flower on a stick"}[Hunter.PREY[n].trap], DB.NPCS[n].name], {"finch": "feather", "heron": "feather", "wagtail": "raw_bird", "lynx": "lynx_fur"}.get(n, Hunter.PREY[n].loot[0][0])])
			for i in 3: l.append([[25, 50, 75][i], "Keep an eye on %d things at once" % (i + 3), "box_trap"])
		"sailing":
			for q: Array in Sea.ZONES: l.append([q[1], "Sail the " + q[0], "boat_raft"])
			for i in range(2, Sea.HULLS.size()): l.append([Sea.HULLS[i].level, "Boat: " + String(Sea.HULLS[i].name).to_lower(), Sea.HULLS[i].model])
			for i in range(2, Sea.SAILS.size()): l.append([Sea.SAILS[i].level, "Fit: " + String(Sea.SAILS[i].name).to_lower(), "cloth"])
			for i in range(1, Sea.HOOKS.size()): l.append([Sea.HOOKS[i].level, "Fit: " + String(Sea.HOOKS[i].name).to_lower(), "boat_hook"])
			for w: String in Sea.WRECKS: l.append([Sea.WRECKS[w].level, "Haul up: %s wrecks" % w, w + "_salvage"])
			for q: String in Sea.RACES: l.append([Sea.RACES[q].level, "Race: " + Sea.RACES[q].name, "navigator_cape"])
		"noticing":
			var n := preload("res://scripts/content/notice/notice.gd")
			for q: Array in n.LEARN: l.append([q[0], q[1], "quiz_glass"])
			for q: Array in n.CURIOS: if int(q[0]) > 1: l.append([q[0], "Something lost: " + String(q[1]).to_lower(), "advice_1"])
		"agility": l.append([1, "Fenn's furniture", "leather_boots"]); l.append([15, "Stepping stones over the river", "leather_boots"])
		"slayer": for n: String in DB.NPCS: if DB.NPCS[n].has("slayer"): l.append([DB.NPCS[n].slayer, "Fight: " + DB.NPCS[n].name, "steel_sword"])
		"magic": for s: Dictionary in DB.SPELLS: l.append([s.level, "Cast " + s.name, "staff_fire"])
		"prayer": for p: Dictionary in DB.PRAYERS: l.append([p.level, p.name, p.icon])
		"herblore": for h: Array in [["mossleaf", 1], ["bitterwort", 4], ["silverthyme", 17], ["emberroot", 22], ["dreamcap", 37], ["frostbloom", 51]]: l.append([h[1], "Clean " + h[0], h[0]])
	l.append_array(PLACES.get(skill, []))
	l.sort_custom(func(a: Array, b: Array) -> bool: return int(a[0]) < int(b[0]))
	return l

static func unlocks_at(skill: String, level: int) -> Array:
	var o: Array = []
	for u: Array in unlocks(skill): if int(u[0]) == level and o.size() < 3: o.append(u[1])
	return o

const HOW := {"attack": "Land blows with something sharp. The lighter it is, the more it teaches.", "strength": "Hit things with something heavy: a cleaver, a bread knife, a bedpost.", "defence": "Keep a lid on your arm, and let things miss you.", "hitpoints": "Grows by itself when you hit things, and when things hit you.", "ranged": "Take a bow in hand, and put some arrows with it.", "magic": "Cast spells. They're made of motes.", "prayer": "Lay bones to rest. Keep a vow, and it helps you. A chapel lights your candle again, and so does a grave.",
	"mining": "Take a pickaxe to a rock until it splits. You can try any of them. Below its level it's slow going.", "smithing": "Melt ore, and skim the dirt off iron as the ring shuts. Beat bars on an anvil, or make old things over there.", "fishing": "Get something on the line, and bring it in. You can try for any of them. The stronger ones take longer, and get away.", "cooking": "Cook on a range, or on any fire. If something starts to catch, you can save it just as the ring shuts.", "woodcutting": "Take an axe to a tree until it comes down. You can try any of them. Below its level it's slow going.", "firemaking": "Put a tinderbox to some logs.", "crafting": "Sew leather, spin wool, cut stones and make jewellery.", "fletching": "Take a knife to logs, for bows and arrows.",
	"runecraft": "Carry raw motestone to a mote well.", "agility": "Run Fenn's Course, over the furniture, east of the river.", "thieving": "Put a hand in somebody's pocket, and take it out in time. Or swap things at the stalls.", "herblore": "Clean some herbs, and brew them over a fire, with water and something odd.", "farming": "Put three things to bed in a garden bed, and find out who gets on with whom. Good neighbours give more.", "slayer": "Captain Rhea, north-west of the square, wants to know about things. Go and find out, and write it up.",
	"construction": "Turn logs into planks at the Timber Yard, buy the house next door, then build furniture inside it.", "hunter": "Put out something that an animal likes, sit down close by, and be no bother. Start at Sable's Camp.", "sailing": "Get a raft from Merrin at Saltwhistle Docks. Run errands, chart the sea, haul up wrecks, race.", "noticing": "Look closely at things you've never looked at before. Then ask Iris Peep, on the south road, for a game of I spy."}

func open_guide(skill: String, ways := false) -> void:
	open("guide", DB.skill_name(skill), Vector2(440, 470), "parchment")
	Ui.label(win, HOW[skill], Vector2(24, 42), Color.BLACK, 18, 392, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.label(win, "Level %d%s    XP %s" % [Game.lvl(skill), "    Mastery %d" % (Knacks.mastery(skill) - DB.TOP) if Knacks.mastery(skill) > DB.TOP else "", Ui.commas(int(Game.xp[skill]))], Vector2(24, 84), Color("#000080"), 18, 262, HORIZONTAL_ALIGNMENT_CENTER)
	var v := Ui.scroll(win, Rect2(20, 110, 404, 344))
	v.add_theme_constant_override("separation", 0)
	Ui.button(win, "What it unlocks" if ways else "Where to train", Rect2(292, 80, 132, 26), func() -> void: open_guide(skill, not ways), 16)
	if skill == "slayer": Ui.button(win, "Monster book", Rect2(292, 50, 132, 26), func() -> void: open_beasts(), 16)
	if ways:
		for q: Array in preload("res://scripts/content/trades/rows.gd").WAYS[skill]:
			var line := Control.new()
			line.custom_minimum_size.y = 42
			v.add_child(line)
			var can := Game.lvl(skill) >= int(q[0])
			Ui.label(line, str(q[0]), Vector2(8, 4), Color("#005f00") if can else Color("#7f0000"), 19)
			Ui.label(line, q[1], Vector2(46, 2), Color.BLACK if can else Color("#6a5a40"), 18)
			Ui.label(line, q[2], Vector2(46, 20), Color("#4a3f2c"), 15)
		return
	for u: Array in unlocks(skill):
		var row := Control.new()
		row.custom_minimum_size.y = 34
		v.add_child(row)
		var ok := Game.lvl(skill) >= int(u[0])
		Ui.label(row, str(u[0]), Vector2(8, 7), Color("#005f00") if ok else Color("#7f0000"), 19)
		Ui.icon(row, DB.icon(u[2]), Vector2(42, 0), 34)
		var long := Ui.font.get_string_size(u[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x > 296.0
		var said := Ui.label(row, u[1], Vector2(86, 0 if long else 7), Color.BLACK if ok else Color("#6a5a40"), 15 if long else 18, 296 if long else 0)
		if long: said.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; said.add_theme_constant_override("line_spacing", -3); said.size.y = 34; said.custom_minimum_size.y = 34; said.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

# ---------------------------------------------------------------- what next
func open_next() -> void:
	open("next", "What next?", Vector2(560, 480), "parchment")
	Ui.label(win, "What is waiting for you, what there is to do, and what could do with some practice.", Vector2(20, 42), Color("#5a4a30"), 16, 520, HORIZONTAL_ALIGNMENT_CENTER)
	var v := Ui.scroll(win, Rect2(14, 66, 532, 400))
	v.add_theme_constant_override("separation", 0)
	for q: Array in Advice.list():
		var row := Control.new()
		v.add_child(row)
		var wide := 380 if q[3].is_valid() else 462
		# As many lines as it takes to say it.
		var head := Ui.font.get_multiline_string_size(q[1], HORIZONTAL_ALIGNMENT_LEFT, wide, 18).y
		var rest := Ui.font.get_multiline_string_size(q[2], HORIZONTAL_ALIGNMENT_LEFT, wide, 16).y
		row.custom_minimum_size.y = maxf(50.0, 7.0 + head + rest + 7.0)
		Ui.icon(row, DB.icon(q[0]), Vector2(4, 7), 34)
		Ui.label(row, q[1], Vector2(48, 5), Color("#7f0000"), 18, wide)
		Ui.label(row, q[2], Vector2(48, 7.0 + head), Color("#3a3020"), 16, wide)
		if q[3].is_valid(): Ui.button(row, "Show", Rect2(438, 9, 70, 30), q[3], 17)

# ---------------------------------------------------------------- who owes you what
func open_favours() -> void:
	var l := Favours.everybody()
	open("favours", "Who owes you a favour", Vector2(560, 480), "parchment")
	var able := l.filter(func(k: String) -> bool: return not Favours.asked(k)).size()
	Ui.label(win, "%s one of them, and ask. %d of %d can be asked today." % [Fingers.way("Right-click", "Press and hold", "Press X on"), able, l.size()] if not l.is_empty() else "Nobody, yet. Finish somebody's quest, and they won't forget it.", Vector2(20, 42), Color("#5a4a30"), 16, 520, HORIZONTAL_ALIGNMENT_CENTER)
	var v := Ui.scroll(win, Rect2(14, 66, 532, 400))
	v.add_theme_constant_override("separation", 0)
	for k: String in l:
		var row := Control.new()
		row.custom_minimum_size.y = 46
		v.add_child(row)
		var no := Favours.asked(k)
		var g := Favours.gift(k)
		var ic := Ui.icon(row, DB.icon(g[0][0]) if not g.is_empty() else load("res://assets/ui/heart.png"), Vector2(6, 7), 30)
		if no: ic.modulate.a = 0.4
		var n := Favours.owes(k)
		Ui.label(row, DB.NPCS[k].name if k != "hesper_frog" else DB.NPCS["hesper"].name, Vector2(48, 3), Color("#7f0000") if not no else Color("#8a7a5c"), 18)
		Ui.label(row, "%s. %s" % [Favours.where(k), "One favour" if n == 1 else "%d favours" % n], Vector2(48, 23), Color("#3a3020") if not no else Color("#8a7a5c"), 16)
		Ui.label(row, "Tomorrow" if no else "Can be asked", Vector2(380, 13), Color("#8a7a5c") if no else Color("#2f6a2a"), 16, 128, HORIZONTAL_ALIGNMENT_RIGHT)

# ---------------------------------------------------------------- the monster book
var _book_top := 0
func open_beasts(id := "") -> void:
	var xp := Beasts.settle()
	open("beasts", "The monster book", Vector2(640, 480), "parchment")
	var ink := Color("#4a3f2c")
	var next: Array = Beasts.GIFTS.filter(func(g: Array) -> bool: return Beasts.total() < int(g[0]))
	Ui.label(win, "Ranks: %d%s%s" % [Beasts.total(), "   Next present at %d" % next[0][0] if not next.is_empty() else "", "   Written up: %s Lore XP" % Ui.commas(xp) if xp > 0 else ""], Vector2(20, 40), Color.BLACK, 17)
	var v := Ui.scroll(win, Rect2(14, 66, 236, 400))
	v.add_theme_constant_override("separation", 0)
	var l := Beasts.list()
	var now := Beasts.page(id)
	if now.is_empty(): now = l[0]
	for g: Dictionary in l:
		var r := Beasts.rank(g)
		var b := Button.new()
		b.text = "%d  %s" % [g.level, g.name]
		b.flat = g.name != now.name
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_mode = Control.FOCUS_NONE
		b.clip_text = true
		b.custom_minimum_size.y = 24
		b.add_theme_font_size_override("font_size", 17)
		b.add_theme_color_override("font_color", Ui.ink([Color("#8a7a5c"), Color.BLACK, Color("#005f00"), Color("#a05a00")][r] if g.name != now.name else Color.WHITE))
		b.pressed.connect(func() -> void: _book_top = (v.get_parent() as ScrollContainer).scroll_vertical; open_beasts(g.main))
		v.add_child(b)
	var bar := v.get_parent() as ScrollContainer
	var at := l.find(now) * 24
	(func() -> void: if is_instance_valid(bar): bar.scroll_vertical = _book_top if at >= _book_top and at < _book_top + 380 else maxi(0, at - 100)).call_deferred()
	var d: Dictionary = DB.NPCS[now.main]
	var n := Beasts.kills(now)
	var k := Beasts.rank(now)
	Ui.label(win, now.name, Vector2(262, 62), Color("#7f0000"), 24, 220)
	Ui.label(win, "Level %d%s\n%s: %s beaten%s" % [now.level, ", boss" if now.boss else "", Beasts.RANKS[k], Ui.commas(n), "\nNext rank at %d" % Beasts.needs(now)[k] if k < 3 else ""], Vector2(262, 116), Color.BLACK, 17, 210)
	if DisplayServer.get_name() != "headless": Chathead.whole(win, Vector2(486, 62), Vector2(140, 150), d)
	if k == 0:
		Ui.label(win, "%s\n\nBeat %s to fill in this page." % [d.get("examine", ""), "it once" if now.boss else "%d of them" % Beasts.needs(now)[0]], Vector2(262, 222), ink, 17, 360)
		return
	var text := "Health %d, hits up to %d, attacks with %s%s.\nWeak to %s.%s" % [d.hp, d.get("max", 0), {"melee": "claws and blades", "ranged": "missiles", "magic": "magic"}[d.get("style", "melee")], " and magic" if d.get("alt", "") == "magic" else "", Beasts.weakness(d), " Shrugs off %s." % Beasts.strength(d) if Beasts.strength(d) != "" else ""]
	if d.has("where"): text += "\nLives in %s." % d.where
	if d.has("slayer"): text += " Needs level %d Lore." % d.slayer
	Ui.label(win, text, Vector2(262, 216), ink, 16, 364)
	var c := Ui.scroll(win, Rect2(260, 300, 368, 166))
	c.add_theme_constant_override("separation", 0)
	for q: Array in Beasts.loot(d):
		var row := Control.new()
		row.custom_minimum_size.y = 30
		c.add_child(row)
		Ui.icon(row, DB.icon(q[0]), Vector2(2, 1), 28)
		Ui.label(row, q[1], Vector2(38, 5), Color.BLACK, 16)
		Ui.label(row, q[2] if k >= 2 or q[2] == "always" else "?", Vector2(250, 5), Color("#7f0000") if q[2] != "always" else ink, 16, 90, HORIZONTAL_ALIGNMENT_RIGHT)

# ---------------------------------------------------------------- knacks
func open_knacks() -> void:
	hud.close_windows()
	open("knacks", "Knacks", Vector2(520, 500), "parchment")
	Ui.label(win, "Points to spend: %d" % Knacks.points(), Vector2(20, 42), Color("#a01818"), 20)
	Ui.label(win, "One for level 20, 40, 60, 80 and 100 in each skill, and for mastery 5, 10, 15 and 20.", Vector2(20, 64), Color.BLACK, 15)
	var v := Ui.scroll(win, Rect2(14, 88, 492, 362))
	v.add_theme_constant_override("separation", 2)
	for s: String in DB.SKILLS:
		var r := Knacks.bought(s)
		var row := Control.new()
		row.custom_minimum_size.y = 44
		v.add_child(row)
		Ui.icon(row, hud.skill_icon(s), Vector2(6, 8), 26)
		Ui.label(row, "%s  %s" % [Knacks.ROWS[s][0], "I".repeat(r) + (" +%d" % (Knacks.rank(s) - r) if Knacks.rank(s) > r else "")], Vector2(42, 3), Color("#005f00") if r > 0 else Color.BLACK, 19)
		Ui.label(row, Knacks.text(s, Knacks.rank(s)), Vector2(42, 23), Color("#4a3f2c"), 16)
		if r >= 3: Ui.label(row, "Learned", Vector2(396, 12), Color("#005f00"), 18); continue
		var why := Knacks.why_not(s)
		var b := Ui.button(row, "%s: %d" % ["Learn" if r == 0 else "Improve", Knacks.COST[r]], Rect2(376, 6, 96, 32), func() -> void: if Knacks.buy(s): open_knacks(), 17)
		b.disabled = why != ""
		b.tooltip_text = why if why != "" else "Next: " + Knacks.text(s, r + 1)
	Ui.button(win, "Forget them all (%s coins)" % Ui.commas(Knacks.RESET), Rect2(130, 458, 260, 30), func() -> void: if Knacks.forget(): open_knacks(), 17)

# ---------------------------------------------------------------- rankings
## Where the player stands among everybody, overall or in one skill.
func open_rankings(skill: String) -> void:
	hud.close_windows()
	open("rankings", "Who's Who" if skill == "" else "Who's Who: %s" % DB.skill_name(skill), Vector2(500, 470), "parchment")
	var l := Crowd.rankings(skill)
	var mine := 0
	for i in l.size(): if l[i][4]: mine = i
	var v := Ui.scroll(win, Rect2(14, 44, 330, 412))
	v.add_theme_constant_override("separation", 0)
	for i in l.size():
		if i >= 10 and absi(i - mine) > 4: continue
		var row := Control.new()
		row.custom_minimum_size.y = 25
		v.add_child(row)
		var col := Color("#a01818") if l[i][4] else Color.BLACK
		Ui.label(row, str(l[i][0]), Vector2(6, 3), col, 18)
		Ui.label(row, l[i][1], Vector2(44, 3), col, 18)
		Ui.label(row, str(l[i][2]), Vector2(176, 3), col, 18, 44, HORIZONTAL_ALIGNMENT_RIGHT)
		Ui.label(row, Ui.commas(int(l[i][3])), Vector2(222, 3), col, 18, 96, HORIZONTAL_ALIGNMENT_RIGHT)
	for i in DB.SKILLS.size() + 1:
		var s: String = "" if i == 0 else DB.SKILLS[i - 1]
		var b := Button.new()
		b.position = Vector2(356 + (i % 4) * 33, 50 + (i / 4) * 36)
		b.size = Vector2(31, 34)
		b.focus_mode = Control.FOCUS_NONE
		b.tooltip_text = "Overall" if s == "" else DB.skill_name(s)
		b.pressed.connect(func() -> void: open_rankings(s))
		win.add_child(b)
		Ui.icon(b, load("res://assets/ui/stats.png") if s == "" else hud.skill_icon(s), Vector2(3, 5), 25)

# ---------------------------------------------------------------- quests
func open_quest(q: String) -> void:
	var d: Dictionary = DB.QUESTS[q]
	open("quest", d.name, Vector2(460, 470), "parchment")
	var info: Array = []
	info.append({"Easy": "Easy going", "Medium": "Takes some doing", "Hard": "Hard going"}.get(d.get("level", ""), d.get("level", "")))
	info.append({"Short": "done before tea", "Medium": "done by dark", "Long": "bring a sandwich"}.get(d.get("length", ""), d.get("length", "")))
	if d.has("region"): info.append(d.region)
	info = info.filter(func(t: String) -> bool: return t != "")
	info.append("%d favour%s" % [d.points, "" if int(d.points) == 1 else "s"])
	Ui.label(win, ",  ".join(info), Vector2(20, 42), Color("#5a4a30"), 17, 420, HORIZONTAL_ALIGNMENT_CENTER)
	var v := Ui.scroll(win, Rect2(26, 72, 416, 296))
	v.add_theme_constant_override("separation", 8)
	var line := func(t: String, col: Color) -> void:
		var l := Label.new()
		l.text = t
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 396
		l.add_theme_color_override("font_color", Ui.ink(col))
		l.add_theme_font_size_override("font_size", 18)
		v.add_child(l)
	for e: Array in Quest.journal(q): line.call(e[0], Color("#8a7a5c") if e[1] else Color.BLACK)
	if Quest.done(q):
		line.call("Finished!", Color("#7f0000"))
		var owes := Favours.key(Favours.from(q))
		if owes != "": line.call("%s owes you %s. You can ask for one a day." % [DB.NPCS[owes].name, "a favour" if Favours.owes(owes) == 1 else "%d favours" % Favours.owes(owes)], Color("#2f6a2a"))
	elif not Quest.started(q):
		var n := Quest.needs(q)
		if not n.is_empty(): line.call("You need:", Color("#7f0000"))
		for e: Array in n: line.call("%s  %s" % ["Done:" if e[1] else "Still to do:", e[0]], Color("#005f00") if e[1] else Color("#7f0000"))
	Ui.label(win, "Reward: " + Quest.rewards_said(q), Vector2(26, 376), Color("#000080"), 17, 410)

## The four stages of area tasks for one part of the world.
func open_tasks(id: String) -> void:
	var d: Dictionary = DB.DIARIES[id]
	var all := Goals.patches(id)
	open("tasks", d.name, Vector2(660, 480), "parchment")
	Ui.label(win, "%d of %d patches. Sew them on in any order." % [Goals.sewn(id), all.size()], Vector2(24, 46), Ui.ink(Color("#5a3a7a")), 18, 612)
	var q := Quilt.new()
	q.show_quilt(id, Rect2(24, 78, 290, 226))
	win.add_child(q)
	# What it pays, and when.
	var pay := Ui.scroll(win, Rect2(24, 314, 296, 150))
	pay.add_theme_constant_override("separation", 5)
	var line := func(v: Control, t: String, col: Color, sz: int, w: float) -> Label:
		var l := Label.new()
		l.text = t
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = w
		l.add_theme_color_override("font_color", Ui.ink(col))
		l.add_theme_font_size_override("font_size", sz)
		v.add_child(l)
		return l
	for tier: String in Goals.TIERS:
		if not d.tiers.has(tier): continue
		var n := Goals.wants(id, tier)
		var got := Goals.claimed(id, tier)
		line.call(pay, "%s: %s" % ["The whole quilt" if n == all.size() else "%d patches" % n, Goals.pay(id, tier)], Color("#8a7a5c") if got else Color("#000080"), 16, 276.0)
	# Every patch in words. The ones still to do come first.
	var v := Ui.scroll(win, Rect2(330, 78, 312, 386))
	v.add_theme_constant_override("separation", 4)
	for done: bool in [false, true]:
		for i in all.size():
			var t: Array = all[i]
			if Goals.is_done(t[0]) != done: continue
			var l: Label = line.call(v, t[1] + Goals.progress(t), Color("#8a7a5c") if done else Color.BLACK, 17, 292.0)
			l.mouse_filter = Control.MOUSE_FILTER_PASS
			l.mouse_entered.connect(func() -> void: q.point(i))
			q.words[i] = l

## Everything worth finding, dark until it has been found once.
func open_log(section: String) -> void:
	var items: Array = DB.collection()[section]
	var have: int = items.filter(func(i: String) -> bool: return Game.found.has(i)).size()
	open("log", "%s  %d/%d" % [section, have, items.size()], Vector2(440, 430))
	var v := Ui.scroll(win, Rect2(18, 50, 408, 364))
	var g := GridContainer.new()
	g.columns = 8
	v.add_child(g)
	for id: String in items:
		var s := ItemSlot.new()
		s.custom_minimum_size = Vector2(48, 44)
		s.put(id, 1)
		s.unknown = not Game.found.has(id)
		s.entries = func() -> Array: return [entry("Examine", DB.item_name(id), func() -> void: Game.say(DB.items[id].examine if Game.found.has(id) else "%s. You haven't found one yet." % DB.item_name(id)))]
		g.add_child(s)

## Every piece of music. Those that have been heard can be played at any time.
func open_music() -> void:
	open("music", "Music", Vector2(480, 400))
	for i in 3:
		var m: String = ["area", "shuffle", "single"][i]
		var b := Ui.button(win, ["Follow the place", "Shuffle", "One piece"][i], Rect2(18 + i * 150, 48, 144, 30), func() -> void: Sfx.mode = m; open_music(), 17)
		if Sfx.mode == m: b.add_theme_stylebox_override("normal", Ui.button_box(Color("#8a2f1f")))
	var v := Ui.scroll(win, Rect2(18, 92, 444, 260))
	for id: String in Sfx.TRACKS:
		var got: bool = Sfx.unlocked.has(id)
		var b := Button.new()
		b.text = "%s   (%s)" % [Sfx.TRACKS[id][0], Sfx.TRACKS[id][1].trim_suffix(".")] if got else "Not heard yet   (%s)" % Sfx.TRACKS[id][1].trim_suffix(".")
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_mode = Control.FOCUS_NONE
		b.disabled = not got
		b.clip_text = true
		b.custom_minimum_size.y = 32
		b.add_theme_color_override("font_color", Ui.ink(Color.GREEN if Sfx.track == id else Ui.YELLOW))
		b.pressed.connect(func() -> void: Sfx.choose(id); open_music())
		v.add_child(b)
	Ui.label(win, "Heard %d of %d" % [Sfx.unlocked.size(), Sfx.TRACKS.size()], Vector2(0, 364), Color("#e0d4b8"), 18, 480, HORIZONTAL_ALIGNMENT_CENTER)

## The same pieces on records, for the gramophone at home.
func open_records() -> void:
	open("records", "What's on the shelf", Vector2(440, 420), "parchment")
	var on: String = Game.flags.get("gramophone", "")
	Ui.label(win, "Every tune you've heard. It plays while you're at home.", Vector2(20, 44), Color("#5a4a30"), 17, 400, HORIZONTAL_ALIGNMENT_CENTER)
	var v := Ui.scroll(win, Rect2(20, 72, 400, 284 if on != "" else 332))
	for id: String in Sfx.TRACKS:
		if not Sfx.unlocked.has(id): continue
		var b := Ui.button(v, Sfx.TRACKS[id][0], Rect2(0, 0, 384, 32), func() -> void: House.play(id); open_records(), 18)
		b.custom_minimum_size = Vector2(384, 32)
		if id == on: b.add_theme_stylebox_override("normal", Ui.button_box(Color("#8a2f1f")))
	if on != "": Ui.patch(win, "Take it off", Rect2(145, 364, 150, 40), func() -> void: House.play(""); open_records(), "ember", 18)

func open_settings() -> void:
	open("settings", "Settings", Vector2(560, 546))
	# A list, because a function made here can only change what is inside something.
	var at := [0]
	var toggle := func(key: String, text: String, note: String, then := Callable()) -> void:
		var p := Vector2(20 + (at[0] % 2) * 266, 46 + (at[0] / 2) * 55)
		var b := CheckBox.new()
		b.text = text
		b.button_pressed = bool(Settings.read(key))
		b.position = p
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_color_override("font_color", Ui.ink(Ui.YELLOW))
		b.toggled.connect(func(on: bool) -> void:
			Settings.write(key, on)
			Settings.apply()
			if then.is_valid(): then.call(on))
		win.add_child(b)
		Ui.label(win, note, p + Vector2(28, 25), Color("#e0d4b8"), 15, 232).add_theme_constant_override("line_spacing", -3)
		at[0] += 1
	toggle.call("ink", "Ink lines", "An outline round everything. Turn it off if the game is slow.", func(_on: bool) -> void: Settings.write("ink_asked", true))
	toggle.call("far_view", "See further", "Draws more of the world. This one costs time too.")
	toggle.call("grass", "Grass", "Real grass in the meadows near you. It costs a little time.")
	toggle.call("day_turns", "Day and night", "If off, it's always the middle of the afternoon.")
	toggle.call("weather", "Weather", "If off, it's always fair.")
	toggle.call("flashes", "Flashes and jolts", "Lightning, and a shake when something heavy lands.")
	toggle.call("little_map", "Little map", "A small map under your name.%s" % Fingers.way(" The key is N.", "", ""), func(on: bool) -> void: hud.little_map(on))
	toggle.call("hide_roofs", "Always hide roofs", "You can see into every house.")
	toggle.call("item_cards", "Item details", Fingers.way("Rest the mouse on an item to see what it does.", "Press and hold an item to see what it does.", "Stop on an item to see what it does."))
	toggle.call("strokes", "Rings while you work", "%s as one closes, for an extra go." % Fingers.way("Press Space", "Tap the patch", "Press A"))
	if Pad.on: toggle.call("pad_hints", "Button hints", "What the buttons do, in the corner.")
	elif not Fingers.used: toggle.call("shift_drop", "Shift and click to drop", "Hold Shift and click something in your satchel.")
	toggle.call("danger_click", "%s attacks stronger monsters" % Fingers.way("A click", "A tap", "A"), "If off, you must %s one that's above your level." % Fingers.hold())
	var y := 384.0
	# The other adventurers: how many there are, and how much they say.
	for q: Array in [["Other adventurers", "crowd_size", ["Off", "Few", "Normal", "Busy"]], ["What they say", "crowd_chat", ["All", "Quiet", "Off"]]]:
		Ui.label(win, q[0], Vector2(28, y + 5), Ui.CREAM)
		for k: int in q[2].size():
			var b := Ui.button(win, q[2][k], Rect2(200 + k * 82, y, 78, 30), func() -> void:
				Game.set(q[1], q[2][k])
				if q[1] == "crowd_size": Crowd.start()
				open_settings(), 17)
			if Game.get(q[1]) == q[2][k]: b.add_theme_stylebox_override("normal", Ui.button_box(Color("#8a2f1f")))
		y += 38
	Ui.label(win, "Size of the writing", Vector2(28, y + 5), Ui.CREAM)
	var k := 0
	for n: int in [100, 125, 150]:
		var b := Ui.button(win, "%d%%" % n, Rect2(200 + k * 82, y, 78, 30), func() -> void: Settings.write("ui_size", n); Settings.apply(); open_settings(), 17)
		if int(Settings.read("ui_size")) == n: b.add_theme_stylebox_override("normal", Ui.button_box(Color("#8a2f1f")))
		k += 1
	y += 38
	Ui.label(win, "Picture", Vector2(28, y + 5), Ui.CREAM)
	var plain: bool = Settings.read("quick", false)
	for q: Array in [["Full", 0, not plain, func() -> void: Settings.quick(false)], ["Quicker", 1, plain, func() -> void: Settings.quick(true)],
		["Speed", 2, hud.speed.visible, func() -> void: Settings.write("show_speed", not hud.speed.visible); hud.speed.set_shown(not hud.speed.visible)]]:
		var b := Ui.button(win, q[0], Rect2(200 + q[1] * 82, y, 78, 30), func() -> void: q[3].call(); open_settings(), 17)
		if q[2]: b.add_theme_stylebox_override("normal", Ui.button_box(Color("#8a2f1f")))
		if q[1] == 2: b.tooltip_text = "Shows how quickly the game is running, and on what"

func quest_complete(q: String) -> void:
	open("quest_done", "Quest finished", Vector2(420, 260), "parchment")
	Ui.label(win, "%s" % DB.QUESTS[q].name, Vector2(20, 54), Color.BLACK, 24, 380, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.icon(win, DB.icon(DB.QUESTS[q].get("icon", "coins")), Vector2(178, 118), 64)
	Ui.label(win, "You gain: " + Quest.rewards_said(q), Vector2(30, 196), Color("#000080"), 18, 360, HORIZONTAL_ALIGNMENT_CENTER)

# ---------------------------------------------------------------- world map
func toggle_map() -> void:
	if win_name == "map": close_all(); return
	var t := Game.player.tile
	open_map("sea" if Game.aboard else "land")

func open_map(which: String) -> void:
	var sea := which == "sea"
	hud.close_windows()
	# As big as there is room for.
	var v := get_viewport_rect().size
	var s := Vector2(clampf(v.x - Hud.RIGHT - 24.0, 540.0, 980.0), clampf(v.y - 96.0, 460.0, 780.0))
	open("map", "The Sea" if sea else "The Map", s, "dark")
	var m := MapView.new()
	m.sea = sea
	m.position = Vector2(20, 48)
	m.size = Vector2(s.x - 40, s.y - (126 if sea else 70))
	win.add_child(m)
	if Game.player.tile.y < MapData.SURFACE_H: Ui.button(win, "World map" if sea else "Sea chart", Rect2(18, 13, 90, 28), func() -> void: open_map("land" if sea else "sea"), 16)
	Ui.button(win, "+", Rect2(s.x - 164, 13, 30, 28), func() -> void: m.zoom_by(1.3))
	Ui.button(win, "-", Rect2(s.x - 130, 13, 30, 28), func() -> void: m.zoom_by(1.0 / 1.3))
	Ui.button(win, "Me", Rect2(s.x - 96, 13, 44, 28), func() -> void: m.middle = Game.player.flat)
	if sea:
		Ui.label(win, "Yellow: uncharted   Green: charted   Orange: port   Cross: wreck   Check: race", Vector2(16, s.y - 74), Color("#e0d4b8"), 16, s.x - 32, HORIZONTAL_ALIGNMENT_CENTER)
		Ui.label(win, "Charted %d of %d. %s" % [Game.boat.chart.size(), Sea.CHARTS.size(), "Click the sea to sail there." if Game.aboard else "Numbers show the Seafaring level needed."], Vector2(16, s.y - 48), Ui.YELLOW, 18, s.x - 32, HORIZONTAL_ALIGNMENT_CENTER)

# ---------------------------------------------------------------- building
## "3 / 5 Oak plank" for each material, green when you have enough.
func _needs(parent: Control, needs: Dictionary, pos: Vector2, coins := 0) -> void:
	var x := pos.x
	var all := needs.duplicate()
	if coins > 0: all["coins"] = coins
	for i: String in all:
		var have := Game.count(i)
		var ic := Ui.icon(parent, DB.icon(i), Vector2(x, pos.y), 26)
		ic.mouse_filter = Control.MOUSE_FILTER_STOP
		ic.tooltip_text = DB.item_name(i)
		var l := Ui.label(parent, "%s/%s" % [Ui.qty_text(have), Ui.qty_text(all[i])], Vector2(x + 27, pos.y + 4), Color("#60f060") if have >= int(all[i]) else Color("#ff7050"), 16)
		x += 34 + l.get_minimum_size().x + 6

## Everything that the house could have in it, and what goes with what.
func open_plans() -> void:
	open("plans", "Plans", Vector2(560, 500))
	Ui.label(win, "Make something, and put it wherever you like. You can move it later.", Vector2(20, 42), Color("#e0d4b8"), 17, 520, HORIZONTAL_ALIGNMENT_CENTER)
	var v := Ui.scroll(win, Rect2(18, 70, 528, 416))
	var g := GridContainer.new()
	g.columns = 6
	v.add_child(g)
	var pids: Array = House.SPOTS.keys()
	var level := func(p: String) -> int: var l: Array = House.BUILDS[House.SPOTS[p][0]]; return int(l[mini(House.tier(p), l.size() - 1)][1])
	pids.sort_custom(func(a: String, b: String) -> bool: return level.call(a) < level.call(b) or (level.call(a) == level.call(b) and a < b))
	for pid: String in pids:
		var list: Array = House.BUILDS[House.SPOTS[pid][0]]
		var t := House.tier(pid)
		var next: Array = list[mini(t, list.size() - 1)]
		var b := Button.new()
		b.custom_minimum_size = Vector2(83, 92)
		b.focus_mode = Control.FOCUS_NONE
		b.tooltip_text = "%s\n%s" % [next[0], "Finished" if t == list.size() else "Building level %d" % next[1]]
		b.pressed.connect(func() -> void: open_build(House.object(pid)))
		if t > 0: b.add_theme_stylebox_override("normal", Ui.button_box(Color("#5a3f1f") if t < list.size() else Color("#33552f")))
		g.add_child(b)
		var ic := Ui.icon(b, DB.icon(House.model(House.SPOTS[pid][0], maxi(1, t))), Vector2(18, 3), 46)
		if t == 0: ic.modulate = Color(0.45, 0.42, 0.55)
		Ui.label(b, House.named(pid), Vector2(2, 50), Color.WHITE if t > 0 else Color("#b7a8cf"), 14, 79, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.label(v, "Things that go together, within a step or two of each other:", Vector2.ZERO, Ui.ORANGE, 18, 508)
	for id: String in House.CORNERS:
		var c: Array = House.CORNERS[id]
		Ui.label(v, "%s: %s. %s" % [c[0], ", ".join(c[1].map(func(p: String) -> String: return {"stove": "range", "tools": "tool rack", "wheel": "spinning wheel", "lamp_1": "a lamp", "lamp_2": "and another"}.get(p, p))), c[2]], Vector2.ZERO, Ui.GREEN if House.corner(id) else Color("#e0d4b8"), 16, 508)
	var shut: Array = House.ROOMS.keys().filter(func(r: String) -> bool: return not House.owned(r))
	if not shut.is_empty(): Ui.label(v, "Still behind boards: %s." % ", ".join(shut.map(func(r: String) -> String: return "the %s (level %d)" % [r, House.ROOMS[r][0]])), Vector2.ZERO, Color("#c4b49a"), 16, 508)

func open_build(o: WorldObject) -> void:
	var k: String = o.data.kind
	var list: Array = House.BUILDS[k]
	var now := House.tier(o.data.pid)
	open("build", House.spot_name(o), Vector2(500, 92 + list.size() * 92))
	for i in list.size():
		var b: Array = list[i]
		var p := Ui.panel(win, Rect2(14, 46 + i * 92, 472, 86), "dark")
		var ok := House.slow(int(b[1])) > 0.0
		var ic := Ui.icon(p, DB.icon(House.model(k, i + 1)), Vector2(8, 10), 64)
		if not ok: ic.modulate = Color(0.35, 0.35, 0.35)
		Ui.label(p, "%s  (level %d)" % [b[0], b[1]], Vector2(82, 5), Ui.ORANGE if ok else Color("#ff7050"), 19)
		Ui.label(p, b[3], Vector2(82, 27), Color("#e0d4b8"), 16)
		_needs(p, b[2], Vector2(82, 52))
		if now == i + 1: Ui.label(p, "Yours", Vector2(384, 30), Ui.GREEN, 20, 76, HORIZONTAL_ALIGNMENT_CENTER)
		else:
			var bt := Ui.button(p, "Build" if now == 0 else "Do up", Rect2(388, 26, 72, 34), func() -> void: hud.close_windows(); House.build(o, i + 1), 20)
			bt.tooltip_text = "%s XP" % Ui.commas(int(House.xp_of(b[2])))
			bt.disabled = not ok
	Ui.label(win, "You need a hammer and a saw. Better materials give more XP.", Vector2(14, win.size.y - 36), Color("#e0d4b8"), 17, 472, HORIZONTAL_ALIGNMENT_CENTER)

func open_book(title: String, text: String) -> void:
	# A short note gets a small page. A long one is as tall as it needs to be, and can be scrolled if that is too tall.
	var high := Ui.font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, 372, 20).y + text.count("\n") * 2.0
	open("book", title, Vector2(440, clampf(high + 96.0, 220.0, 480.0)), "parchment")
	var v := Ui.scroll(win, Rect2(24, 56, 400, win.size.y - 76.0))
	Ui.label(v, text, Vector2.ZERO, Color.BLACK, 20, 372, HORIZONTAL_ALIGNMENT_CENTER)

func open_wardrobe() -> void:
	open("wardrobe", "Wardrobe", Vector2(460, 300))
	hud.look_editor(win, 52.0, true)

# ---------------------------------------------------------------- shipyard and port tasks
func open_shipyard() -> void:
	open("shipyard", "Merrin's Shipyard", Vector2(520, 372))
	var h := Sailing.hull()
	Ui.label(win, "Your %s: %.1f knots, %d cargo" % [String(h.name).to_lower(), Sailing.speed() * 4.0, h.cargo], Vector2(14, 42), Ui.YELLOW, 18, 492, HORIZONTAL_ALIGNMENT_CENTER)
	var y := 68.0
	for kind: String in ["hull", "sail", "hook"]:
		var list := Sailing.parts(kind)
		var n := int(Game.boat[kind])
		var p := Ui.panel(win, Rect2(14, y, 492, 92), "dark")
		y += 98
		var pic: String = {"hull": h.model, "sail": "cloth", "hook": "boat_hook"}[kind]
		if n + 1 >= list.size():
			Ui.icon(p, DB.icon(pic), Vector2(8, 14), 64)
			Ui.label(p, "%s: the best there is" % list[n].name, Vector2(84, 32), Ui.GREEN, 20)
			continue
		var u: Dictionary = list[n + 1]
		Ui.icon(p, DB.icon(u.get("model", pic)), Vector2(8, 14), 64)
		Ui.label(p, u.name, Vector2(84, 5), Ui.ORANGE, 20)
		var what: String = {"hull": "%.1f knots, carries %d cargo" % [float(u.get("speed", 0)) * 4.0, u.get("cargo", 0)], "sail": "%.1f knots faster" % ((float(u.get("speed", 0)) - float(list[n].get("speed", 0))) * 4.0), "hook": "Hauls things up from wrecks" if n == 0 else "Hauls faster"}[kind]
		var ok: bool = Game.lvl("sailing") >= int(u.level) and Game.lvl("construction") >= int(u.get("build", 1))
		Ui.label(p, "%s.  Needs Seafaring %d%s" % [what, u.level, ", Building %d" % u.build if u.has("build") else ""], Vector2(84, 29), Color("#e0d4b8") if ok else Color("#ff7050"), 16)
		_needs(p, u.needs, Vector2(84, 56), u.coins)
		var bt := Ui.button(p, "Build", Rect2(416, 50, 66, 34), func() -> void: Sailing.upgrade(kind); open_shipyard(), 18)
		bt.disabled = not ok

func open_port(port: String) -> void:
	open("port", "%s: errands" % Sea.PORTS[port].name, Vector2(520, 424))
	var here: Array = []
	for j: Dictionary in Game.boat.jobs: here.append(j)
	Ui.label(win, "On your boat (%d of %d)" % [here.size(), Sailing.hull().cargo if Sailing.owned() else 0], Vector2(18, 42), Ui.YELLOW, 18)
	var v := Ui.scroll(win, Rect2(14, 64, 492, 112))
	if here.is_empty(): Ui.label(v, "No cargo aboard." if Sailing.owned() else "You need a boat to carry cargo. Merrin at Saltwhistle Docks can help.", Vector2.ZERO, Color("#e0d4b8"), 17)
	for j: Dictionary in here:
		var row := Control.new()
		row.custom_minimum_size.y = 32
		v.add_child(row)
		var at: bool = j.to == port
		Ui.label(row, "%s for %s" % [String(j.goods).capitalize(), Sea.PORTS[j.to].name], Vector2(6, 6), Ui.GREEN if at else Color("#e0d4b8"), 18)
		if at: Ui.button(row, "Deliver", Rect2(382, 1, 90, 29), func() -> void: Sailing.deliver(port); open_port(port))
		else: Ui.button(row, "Drop task", Rect2(382, 1, 90, 29), func() -> void: Sailing.drop(j); open_port(port), 16)
	Ui.label(win, "On the board", Vector2(18, 182), Ui.YELLOW, 18)
	var l := Sailing.offers(port)
	for i in l.size():
		var j: Dictionary = l[i]
		var p := Ui.panel(win, Rect2(14, 206 + i * 70, 492, 64), "dark")
		if j.is_empty():
			Ui.label(p, "Nothing here for now. Check back later.", Vector2(12, 20), Color("#a09880"), 18)
			continue
		if j.kind == "courier":
			Ui.icon(p, DB.icon("small_salvage"), Vector2(8, 8), 46)
			Ui.label(p, "Carry %s to %s" % [j.goods, Sea.PORTS[j.to].name], Vector2(64, 8), Ui.ORANGE, 19)
		else:
			Ui.icon(p, DB.icon(j.item), Vector2(8, 8), 46)
			Ui.label(p, "Wanted here: %s" % Count.items(j.item, int(j.n)), Vector2(64, 8), Ui.ORANGE, 19)
		Ui.label(p, "%s Seafaring XP, %s coins" % [Ui.commas(int(j.xp)), Ui.commas(int(j.coins))], Vector2(64, 34), Color("#e0d4b8"), 17)
		Ui.button(p, "Accept" if j.kind == "courier" else "Hand in", Rect2(396, 15, 84, 34), func() -> void: Sailing.accept(port, i); open_port(port))
