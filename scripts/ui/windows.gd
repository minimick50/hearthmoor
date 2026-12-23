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
var ge_slot := -1
var ge := {"buy": true, "id": "", "qty": 1, "price": 1}
var make_qty := 28

func setup() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Game.bank_changed.connect(func() -> void: if win_name == "bank": _fill_bank())
	Game.inv_changed.connect(func() -> void: if win_name == "shop": _fill_shop())
	Game.offers_changed.connect(func() -> void: if win_name == "exchange": open_exchange())

func layout(v: Vector2) -> void: if win: win.position = _spot(v, win.size)
func _spot(v: Vector2, s: Vector2) -> Vector2: return Vector2(maxf(4, (v.x - Hud.SIDE_W - s.x) / 2), maxf(4, (v.y - 168 - s.y) / 2)).floor()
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
	Ui.label(win, title, Vector2(30, 8), Ui.ORANGE if tex != "parchment" else Color("#7f0000"), 26, s.x - 60, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.button(win, "X", Rect2(s.x - 36, 8, 28, 28), func() -> void: hud.close_windows())
	return win

func entry(verb: String, target: String, fn: Callable) -> Dictionary: return {"verb": verb, "target": target, "col": "#ff9040", "fn": fn, "ui": true}

# ---------------------------------------------------------------- bank
## 0 shows everything.
var bank_tab := 0
var _tab_bar: Control

func open_bank() -> void:
	open("bank", "Bank of Hearthmoor", Vector2(500, 520))
	hud.show_tab("inv")
	hud.set_mode("bank")
	bank_search = ""
	var s := LineEdit.new()
	s.placeholder_text = "Search"
	s.position = Vector2(14, 44)
	s.size = Vector2(150, 28)
	s.text_changed.connect(func(t: String) -> void: bank_search = t.to_lower(); _fill_bank())
	win.add_child(s)
	bank_info = Ui.label(win, "", Vector2(176, 48), Color("#e0d4b8"), 18)
	_tab_bar = Control.new()
	_tab_bar.position = Vector2(14, 78)
	win.add_child(_tab_bar)
	var v := Ui.scroll(win, Rect2(14, 112, 472, 354))
	bank_grid = GridContainer.new()
	bank_grid.columns = 9
	v.add_child(bank_grid)
	_amounts(win, Vector2(14, 480), [1, 5, 10, 1 << 30], hud.panels.bank_mode, func(n: int) -> void: hud.panels.bank_mode = n; hud.panels.refresh_inv())
	Ui.button(win, "Bank bag", Rect2(310, 476, 84, 30), func() -> void: Game.deposit_all(), 17)
	Ui.button(win, "Bank worn", Rect2(399, 476, 87, 30), func() -> void: Game.deposit_worn(), 17)
	Game.bank_tab = bank_tab
	_fill_bank()

## Buttons for how many, and a box to type any other number.
func _amounts(parent: Control, at: Vector2, list: Array, now: int, cb: Callable) -> void:
	Ui.label(parent, "Amount:", at)
	var btns: Array = []
	var x := LineEdit.new()
	var mark := func(n: int) -> void:
		for j in list.size(): btns[j].add_theme_stylebox_override("normal", Ui.button_box(Color("#8a2f1f") if list[j] == n else Color("#5d5040")))
	for i in list.size():
		var n: int = list[i]
		btns.append(Ui.button(parent, "All" if n > 1000 or (i == list.size() - 1 and n == 28) else str(n), Rect2(at.x + 66 + i * 40, at.y - 4, 37, 30), func() -> void: x.text = ""; mark.call(n); cb.call(n)))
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
	bank_info.text = "%d kinds, worth about %s coins" % [Game.bank.size(), Ui.commas(Game.bank_worth())]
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
		if bank_search != "" and not DB.item_name(b.id).to_lower().contains(bank_search): continue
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
			l.append(entry("Examine", DB.item_name(id), func() -> void: Game.say(DB.items[id].examine)))
			var at := int(b.get("tab", 0))
			for t in mini(last + 2, 10): if t != at: l.append(entry("Move to %s" % ("no tab" if t == 0 else ("a new tab" if t > last else "tab %d" % t)), DB.item_name(id), func() -> void: bank_move(id, t)))
			return l
		bank_grid.add_child(s)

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
	open("shop", DB.SHOPS[id].name, Vector2(480, 380))
	hud.show_tab("inv")
	hud.set_mode("shop")
	var v := Ui.scroll(win, Rect2(16, 50, 450, 280))
	shop_grid = GridContainer.new()
	shop_grid.columns = 7
	shop_grid.add_theme_constant_override("h_separation", 14)
	shop_grid.add_theme_constant_override("v_separation", 8)
	v.add_child(shop_grid)
	Ui.label(win, "%s for the price, %s to buy or sell. Amount:" % [Fingers.tap(), Fingers.hold()], Vector2(16, 344), Color("#e0d4b8"), 17)
	var x := LineEdit.new()
	x.placeholder_text = "X"
	x.position = Vector2(410, 338)
	x.size = Vector2(54, 30)
	x.max_length = 6
	x.text = str(shop_x) if shop_x > 0 else ""
	x.text_changed.connect(func(t: String) -> void: shop_x = maxi(0, t.to_int()))
	x.text_submitted.connect(func(_t: String) -> void: x.release_focus())
	win.add_child(x)
	_fill_shop()

## An amount typed in the shop, or 0.
var shop_x := 0
func _counts() -> Array:
	var l := [1, 5, 10, 50]
	if shop_x > 0 and not shop_x in l: l.push_front(shop_x)
	return l

func buy_price(id: String) -> int: return maxi(1, int(DB.items[id].value))
func sell_price(id: String) -> int: return int(DB.worth(id) * 0.4 * Knacks.more("crafting"))

func _fill_shop() -> void:
	Ui.clear(shop_grid)
	var st := stock(shop_id)
	for id: String in st:
		var s := ItemSlot.new()
		s.put(id, int(st[id]))
		s.dim = int(st[id]) <= 0
		s.entries = func() -> Array:
			var nm := DB.item_name(id)
			var l: Array = [entry("Value", "%s  (%s coins)" % [nm, Ui.commas(buy_price(id))], func() -> void: Game.say("%s: costs %s coins." % [nm, Ui.commas(buy_price(id))]))]
			for n: int in _counts(): l.append(entry("Buy %d" % n, nm, func() -> void: shop_buy(id, n)))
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
			if not Game.can_hold(id): Game.say("You don't have enough inventory space."); return
			Game.remove_item("coins", got * buy_price(id))
			Game.add_item(id, got)
	else:
		while got < most and Game.has("coins", buy_price(id)):
			Game.remove_item("coins", buy_price(id))
			if Game.free_slots() == 0:
				Game.add_item("coins", buy_price(id))
				Game.say("You don't have enough inventory space.")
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
func open_exchange() -> void:
	open("exchange", "Hearthmoor Exchange", Vector2(520, 430))
	hud.show_tab("inv")
	hud.set_mode("exchange")
	for i in 4:
		var r := Rect2(16 + (i % 2) * 248, 50 + (i / 2) * 160, 240, 150)
		var p := Ui.panel(win, r, "dark")
		var o = Game.offers[i]
		if o == null:
			Ui.label(p, "Empty slot", Vector2(0, 20), Color("#e0d4b8"), 20, 240, HORIZONTAL_ALIGNMENT_CENTER)
			Ui.button(p, "Buy", Rect2(24, 70, 90, 44), func() -> void: _search(i), 22)
			Ui.button(p, "Sell", Rect2(126, 70, 90, 44), func() -> void: ge_slot = i; Game.say("Click an item in your inventory to sell it."), 22)
		else:
			Ui.label(p, "%s %s" % ["Buying" if o.buy else "Selling", DB.item_name(o.id)], Vector2(8, 8), Ui.ORANGE, 18, 224, HORIZONTAL_ALIGNMENT_CENTER)
			Ui.icon(p, DB.icon(o.id), Vector2(14, 40), 44)
			Ui.label(p, "%d / %d at %s each" % [o.done, o.qty, Ui.commas(o.price)], Vector2(66, 40), Color.WHITE, 17)
			var bar := ColorRect.new()
			bar.color = Color("#1c1710"); bar.position = Vector2(66, 66); bar.size = Vector2(160, 14)
			p.add_child(bar)
			var f := ColorRect.new()
			f.color = Color("#2f9a2f") if int(o.done) >= int(o.qty) else Color("#c88a1e"); f.position = bar.position; f.size = Vector2(160.0 * int(o.done) / int(o.qty), 14)
			p.add_child(f)
			var have := int(o.gold) > 0 or int(o["items"]) > 0
			var cb := Ui.button(p, "Collect", Rect2(20, 104, 96, 32), func() -> void: Exchange.collect(i))
			cb.disabled = not have
			if int(o.done) < int(o.qty): Ui.button(p, "Cancel", Rect2(124, 104, 96, 32), func() -> void: Exchange.cancel(i))
	Ui.label(win, "Fair prices fill quickly. Offers carry on while you are away. Sales are taxed at 2%.", Vector2(16, 384), Color("#e0d4b8"), 18, 488, HORIZONTAL_ALIGNMENT_CENTER)

func _search(slot: int) -> void:
	ge_slot = slot
	open("ge_search", "What would you like to buy?", Vector2(440, 440))
	var s := LineEdit.new()
	s.placeholder_text = "Type an item name"
	s.position = Vector2(20, 50)
	s.size = Vector2(400, 32)
	win.add_child(s)
	var v := Ui.scroll(win, Rect2(20, 92, 404, 330))
	var fill := func(t: String) -> void:
		Ui.clear(v)
		var n := 0
		for id: String in DB.items:
			if n >= 40: break
			if not Exchange.tradeable(id) or (t != "" and not DB.item_name(id).to_lower().contains(t.to_lower())): continue
			n += 1
			var b := Button.new()
			b.text = "          %s   -   %s coins" % [DB.item_name(id), Ui.commas(Exchange.guide_price(id))]
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.custom_minimum_size.y = 40
			b.focus_mode = Control.FOCUS_NONE
			b.pressed.connect(func() -> void: ge = {"buy": true, "id": id, "qty": 1, "price": Exchange.guide_price(id)}; _offer())
			v.add_child(b)
			Ui.icon(b, DB.icon(id), Vector2(6, 2))
	s.text_changed.connect(fill)
	fill.call("")
	s.grab_focus()

func offer_sell(id: String) -> void:
	if not Exchange.tradeable(id): Game.say("You can't sell that here."); return
	if ge_slot < 0 or Game.offers[ge_slot] != null: ge_slot = Game.offers.find(null)
	if ge_slot < 0: Game.say("All four offer slots are in use."); return
	ge = {"buy": false, "id": id, "qty": Game.count(id), "price": Exchange.sell_price(id)}
	_offer()

func _offer() -> void:
	open("ge_offer", ("Buy: " if ge.buy else "Sell: ") + DB.item_name(ge.id), Vector2(420, 330))
	hud.set_mode("exchange")
	Ui.icon(win, DB.icon(ge.id), Vector2(188, 44), 48)
	var lq := Ui.label(win, "", Vector2(0, 100), Color.WHITE, 20, 420, HORIZONTAL_ALIGNMENT_CENTER)
	var lp := Ui.label(win, "", Vector2(0, 172), Color.WHITE, 20, 420, HORIZONTAL_ALIGNMENT_CENTER)
	var lt := Ui.label(win, "", Vector2(0, 236), Ui.YELLOW, 18, 420, HORIZONTAL_ALIGNMENT_CENTER)
	var g := Exchange.guide_price(ge.id) if ge.buy else Exchange.sell_price(ge.id)
	var up := func() -> void:
		var top := Game.count(ge.id) if not ge.buy else 100000
		ge.qty = clampi(ge.qty, 1, maxi(1, top))
		ge.price = maxi(1, ge.price)
		lq.text = "Quantity: %s" % Ui.commas(ge.qty)
		lp.text = "Price each: %s   (guide %s)" % [Ui.commas(ge.price), Ui.commas(g)]
		lt.text = "Total: %s coins\n%s" % [Ui.commas(ge.qty * ge.price), "You can buy %s more of these for now." % Ui.commas(Exchange.limit(ge.id) - Exchange.bought(ge.id)) if ge.buy else "After tax: %s" % Ui.commas(ge.qty * ge.price - Exchange.tax(ge.qty * ge.price))]
	var qs := [[-10, "-10"], [-1, "-1"], [1, "+1"], [10, "+10"], [100, "+100"]]
	for i in qs.size(): Ui.button(win, qs[i][1], Rect2(48 + i * 66, 130, 60, 30), func() -> void: ge.qty = (0 if ge.qty == 1 and qs[i][0] > 1 else ge.qty) + qs[i][0]; up.call())
	var ps := [["-5%", 0.95], ["Guide", 0.0], ["+5%", 1.05]]
	for i in ps.size(): Ui.button(win, ps[i][0], Rect2(108 + i * 70, 202, 64, 30), func() -> void:
		var old: int = ge.price
		ge.price = g if ps[i][1] == 0.0 else roundi(ge.price * ps[i][1])
		if ge.price == old and ps[i][1] != 0.0: ge.price += 1 if ps[i][1] > 1.0 else -1
		up.call())
	Ui.button(win, "Confirm offer", Rect2(110, 284, 200, 36), func() -> void: if Exchange.place(ge_slot, ge.buy, ge.id, ge.qty, ge.price): ge_slot = -1; open_exchange(), 20)
	up.call()

# ---------------------------------------------------------------- making things
func open_make(list: Array[Dictionary], at: WorldObject) -> void:
	list = list.duplicate()
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.level < b.level)
	var cols := mini(6, maxi(3, list.size()))
	var rows := ceili(list.size() / float(cols))
	var s := Vector2(cols * 84 + 44, minf(130 + rows * 94, 470))
	open("make", "What would you like to %s?" % ("make" if list.size() > 1 else String(list[0].verb).get_slice(" ", 0)), Vector2(maxf(s.x, 380), s.y))
	var v := Ui.scroll(win, Rect2(20, 46, win.size.x - 34, s.y - 104))
	var g := GridContainer.new()
	g.columns = cols
	v.add_child(g)
	for r in list:
		var b := Button.new()
		b.custom_minimum_size = Vector2(80, 88)
		b.focus_mode = Control.FOCUS_NONE
		var ok := Game.lvl(r.skill) >= int(r.level) and Actions.can_make(r)
		var needs := ""
		for i: String in r["in"]: needs += "\n%d x %s" % [r["in"][i], DB.item_name(i)]
		b.tooltip_text = "%s\n%s level %d, %s XP%s" % [DB.item_name(r.out), String(r.skill).capitalize(), r.level, str(r.xp).trim_suffix(".0"), needs]
		b.pressed.connect(func() -> void: var q := make_qty; hud.close_windows(); Actions.produce(r, q, at))
		g.add_child(b)
		var ic := Ui.icon(b, DB.icon(r.out), Vector2(20, 4), 40)
		if not ok: ic.modulate = Color(0.3, 0.3, 0.3)
		Ui.label(b, DB.item_name(r.out), Vector2(2, 44), Color.WHITE if ok else Color("#a09080"), 15, 76, HORIZONTAL_ALIGNMENT_CENTER)
		if r.qty > 1: Ui.label(b, "x%d" % r.qty, Vector2(4, 0), Ui.YELLOW, 15)
	_amounts(win, Vector2(24, win.size.y - 44), [1, 5, 10, 28], make_qty, func(n: int) -> void: make_qty = n)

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
		if it.has("equip") and it.equip.req.has(skill): l.append([it.equip.req[skill], ("Wield " if it.equip.slot in ["weapon", "shield"] else ("Fire " if it.equip.slot == "ammo" else "Wear ")) + it.name.to_lower(), id])
	for r in DB.recipes: if r.skill == skill and r.xp > 1.0: l.append([r.level, "%s: %s" % [String(r.verb).get_slice(" ", 0).capitalize(), DB.item_name(r.out)], r.out])
	match skill:
		"strength":
			var last := 0
			for n in range(1, 100):
				var hit := int(((n + 11) * 64 + 320) / 640.0)
				if hit > last: l.append([n, "Hit up to %d with bare hands" % hit, "strength_potion_3"])
				last = hit
		"woodcutting": for t: String in DB.TREES: l.append([DB.TREES[t].level, "Chop %s" % ("trees" if t == "tree" else t.trim_suffix("_tree").replace("_", " ") + " trees"), DB.TREES[t].log])
		"mining": for r: String in DB.ROCKS: l.append([DB.ROCKS[r].level, "Mine %s" % r, DB.ROCKS[r].ore if DB.ROCKS[r].ore != "" else "uncut_ruby"])
		"fishing": for f: String in DB.FISHING: for c: Array in DB.FISHING[f]["catch"]: l.append([c[1], "%s: %s" % [f, DB.item_name(c[0]).replace("Raw ", "")], c[0]])
		"firemaking": for g: String in DB.LOGS: l.append([DB.LOGS[g][0], "Burn " + DB.item_name(g).to_lower(), g])
		"runecraft":
			for a: String in DB.ALTARS: l.append([DB.ALTARS[a][0], "Craft %s runes" % a, a + "_rune"])
			for i in Charms.PAIRS.size(): l.append([6 + i * 4, "Combine: " + DB.item_name(Charms.PAIRS.keys()[i]).to_lower(), Charms.PAIRS.keys()[i]])
		"farming":
			for c: String in DB.CROPS: l.append([DB.CROPS[c].level, "Grow " + DB.item_name(DB.CROPS[c].gives).to_lower().replace("grimy ", ""), c])
			var trees := preload("res://scripts/content/trades/rows.gd")
			for c: String in trees.TIMBER: l.append([trees.TIMBER[c][1], "Grow your own " + trees.TIMBER[c][0], c])
			for c: String in trees.FRUIT: l.append([trees.FRUIT[c][1], "Grow a " + trees.FRUIT[c][0], c])
		"thieving":
			for p: String in DB.PICKPOCKET: l.append([DB.PICKPOCKET[p].level, "Pickpocket: " + DB.NPCS[p].name, "coins"])
			for s: String in DB.STALLS: l.append([DB.STALLS[s].level, "Steal from the %s" % WorldObject.DEFS[s].name.to_lower(), DB.STALLS[s].loot[0][0]])
			l.append([45, "Pick the lock on the old chest", "uncut_emerald"])
		"construction":
			for m: String in House.ROOMS: if m != "garden": l.append([House.ROOMS[m][0], "Room: " + m, "stone_brick"])
			for k: String in House.BUILDS: for i in House.BUILDS[k].size(): l.append([House.BUILDS[k][i][1], "Build: " + String(House.BUILDS[k][i][0]).to_lower(), House.model(k, i + 1)])
			for i in range(2, Sea.HULLS.size()): l.append([Sea.HULLS[i].build, "Boat: " + String(Sea.HULLS[i].name).to_lower(), Sea.HULLS[i].model])
		"hunter":
			for n: String in Hunter.PREY: l.append([Hunter.PREY[n].level, "%s: %s" % [{"snare": "Bird snare", "box": "Box trap", "log": "Deadfall", "net": "Net trap", "": "Butterfly net"}[Hunter.PREY[n].trap], DB.NPCS[n].name], {"finch": "feather", "heron": "feather", "wagtail": "raw_bird", "lynx": "lynx_fur"}.get(n, Hunter.PREY[n].loot[0][0])])
			for i in 4: l.append([[20, 40, 60, 80][i], "Set %d traps at once" % (i + 2), "box_trap"])
		"sailing":
			for q: Array in Sea.ZONES: l.append([q[1], "Sail the " + q[0], "boat_raft"])
			for i in range(2, Sea.HULLS.size()): l.append([Sea.HULLS[i].level, "Boat: " + String(Sea.HULLS[i].name).to_lower(), Sea.HULLS[i].model])
			for i in range(2, Sea.SAILS.size()): l.append([Sea.SAILS[i].level, "Fit: " + String(Sea.SAILS[i].name).to_lower(), "cloth"])
			for i in range(1, Sea.HOOKS.size()): l.append([Sea.HOOKS[i].level, "Fit: " + String(Sea.HOOKS[i].name).to_lower(), "boat_hook"])
			for w: String in Sea.WRECKS: l.append([Sea.WRECKS[w].level, "Salvage: %s wrecks" % w, w + "_salvage"])
			for q: String in Sea.RACES: l.append([Sea.RACES[q].level, "Race: " + Sea.RACES[q].name, "navigator_cape"])
		"agility": l.append([1, "Fenn's agility course", "leather_boots"]); l.append([15, "Stepping stones over the river", "leather_boots"])
		"slayer": for n: String in DB.NPCS: if DB.NPCS[n].has("slayer"): l.append([DB.NPCS[n].slayer, "Fight: " + DB.NPCS[n].name, "steel_sword"])
		"magic": for s: Dictionary in DB.SPELLS: l.append([s.level, "Cast " + s.name, "staff_fire"])
		"prayer": for p: Dictionary in DB.PRAYERS: l.append([p.level, p.name, p.icon])
		"herblore": for h: Array in [["mossleaf", 1], ["bitterwort", 5], ["silverthyme", 20], ["emberroot", 25], ["dreamcap", 40], ["frostbloom", 54]]: l.append([h[1], "Clean " + h[0], h[0]])
	l.append_array(PLACES.get(skill, []))
	l.sort_custom(func(a: Array, b: Array) -> bool: return int(a[0]) < int(b[0]))
	return l

static func unlocks_at(skill: String, level: int) -> Array:
	var o: Array = []
	for u: Array in unlocks(skill): if int(u[0]) == level and o.size() < 3: o.append(u[1])
	return o

const HOW := {"attack": "Fight with the Accurate style.", "strength": "Fight with the Aggressive style.", "defence": "Fight with the Defensive style.", "hitpoints": "Rises whenever you deal damage. Each level gives one more Hitpoint.", "ranged": "Fight with a bow and arrows.", "magic": "Cast spells with runes.", "prayer": "Bury bones. Recharge at the chapel altar.",
	"mining": "Mine rocks at the Ironback Mine.", "smithing": "Smelt ore in a furnace, then hammer bars at an anvil.", "fishing": "Fish at the docks, the river and Willow Pond.", "cooking": "Cook food on a range or a fire.", "woodcutting": "Chop trees with an axe.", "firemaking": "Use a tinderbox on logs.", "crafting": "Sew leather, spin wool, cut gems and make jewellery.", "fletching": "Use a knife on logs to make bows and arrows.",
	"runecraft": "Carry rune essence to a rune altar.", "agility": "Run the course east of the river.", "thieving": "Pickpocket people and steal from stalls.", "herblore": "Clean herbs and mix potions.", "farming": "Rake, plant and harvest patches at Millbrook Farm.", "slayer": "Get assignments from Captain Rhea, north-west of the square.",
	"construction": "Turn logs into planks at the Timber Yard, buy the house next door, then build furniture inside it.", "hunter": "Set traps near animals and check them, or net butterflies. Start at the Trapper's Camp.", "sailing": "Get a raft from Merrin at Saltwhistle Docks. Carry cargo, chart the sea, salvage wrecks and race the buoys."}

func open_guide(skill: String, ways := false) -> void:
	open("guide", skill.capitalize(), Vector2(440, 470), "parchment")
	Ui.label(win, HOW[skill], Vector2(24, 42), Color.BLACK, 18, 392, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.label(win, "Level %d%s    XP %s" % [Game.lvl(skill), "    Mastery %d" % Knacks.mastery(skill) if Knacks.mastery(skill) > 99 else "", Ui.commas(int(Game.xp[skill]))], Vector2(24, 84), Color("#000080"), 18, 262, HORIZONTAL_ALIGNMENT_CENTER)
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
		Ui.label(row, u[1], Vector2(86, 7), Color.BLACK if ok else Color("#6a5a40"), 18)

# ---------------------------------------------------------------- what next
func open_next() -> void:
	open("next", "What next?", Vector2(560, 480), "parchment")
	Ui.label(win, "What is waiting for you, what there is to do, and what could do with some practice.", Vector2(20, 42), Color("#5a4a30"), 16, 520, HORIZONTAL_ALIGNMENT_CENTER)
	var v := Ui.scroll(win, Rect2(14, 66, 532, 400))
	v.add_theme_constant_override("separation", 0)
	for q: Array in Advice.list():
		var row := Control.new()
		row.custom_minimum_size.y = 50
		v.add_child(row)
		Ui.icon(row, DB.icon(q[0]), Vector2(4, 7), 34)
		var wide := 380 if q[3].is_valid() else 462
		var f := Ui.font
		var cut := func(t: String, sz: int) -> String:
			if f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x <= wide: return t
			while t.length() > 4 and f.get_string_size(t + "...", HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x > wide: t = t.left(-1)
			return t.strip_edges() + "..."
		Ui.label(row, cut.call(q[1], 18), Vector2(48, 5), Color("#7f0000"), 18)
		Ui.label(row, cut.call(q[2], 16), Vector2(48, 26), Color("#3a3020"), 16)
		if q[3].is_valid(): Ui.button(row, "Show", Rect2(438, 9, 70, 30), q[3], 17)

# ---------------------------------------------------------------- the monster book
var _book_top := 0
func open_beasts(id := "") -> void:
	var xp := Beasts.settle()
	open("beasts", "The monster book", Vector2(640, 480), "parchment")
	var ink := Color("#4a3f2c")
	var next: Array = Beasts.GIFTS.filter(func(g: Array) -> bool: return Beasts.total() < int(g[0]))
	Ui.label(win, "Ranks: %d%s%s" % [Beasts.total(), "   Next present at %d" % next[0][0] if not next.is_empty() else "", "   Written up: %s Slayer XP" % Ui.commas(xp) if xp > 0 else ""], Vector2(20, 40), Color.BLACK, 17)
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
		b.add_theme_color_override("font_color", [Color("#8a7a5c"), Color.BLACK, Color("#005f00"), Color("#a05a00")][r] if g.name != now.name else Color.WHITE)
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
	var text := "Hitpoints %d, hits up to %d, attacks with %s%s.\nWeak to %s.%s" % [d.hp, d.get("max", 0), {"melee": "claws and blades", "ranged": "missiles", "magic": "magic"}[d.get("style", "melee")], " and magic" if d.get("alt", "") == "magic" else "", Beasts.weakness(d), " Shrugs off %s." % Beasts.strength(d) if Beasts.strength(d) != "" else ""]
	if d.has("where"): text += "\nLives in %s." % d.where
	if d.has("slayer"): text += " Needs level %d Slayer." % d.slayer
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
	Ui.label(win, "One for level 20, 40, 60, 80 and 99 in each skill, and for mastery 105, 110, 115 and 120.", Vector2(20, 64), Color.BLACK, 16)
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
	open("rankings", "Rankings: %s" % ("Overall" if skill == "" else skill.capitalize()), Vector2(500, 470), "parchment")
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
		b.tooltip_text = "Overall" if s == "" else s.capitalize()
		b.pressed.connect(func() -> void: open_rankings(s))
		win.add_child(b)
		Ui.icon(b, load("res://assets/ui/stats.png") if s == "" else hud.skill_icon(s), Vector2(3, 5), 25)

# ---------------------------------------------------------------- quests
func open_quest(q: String) -> void:
	var d: Dictionary = DB.QUESTS[q]
	open("quest", d.name, Vector2(460, 470), "parchment")
	var info: Array = []
	for k: String in ["level", "length", "region"]: if d.has(k): info.append(d[k])
	info.append("%d quest point%s" % [d.points, "" if int(d.points) == 1 else "s"])
	Ui.label(win, ",  ".join(info), Vector2(20, 42), Color("#5a4a30"), 17, 420, HORIZONTAL_ALIGNMENT_CENTER)
	var v := Ui.scroll(win, Rect2(26, 72, 416, 296))
	v.add_theme_constant_override("separation", 8)
	var line := func(t: String, col: Color) -> void:
		var l := Label.new()
		l.text = t
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 396
		l.add_theme_color_override("font_color", col)
		l.add_theme_font_size_override("font_size", 18)
		v.add_child(l)
	for e: Array in Quest.journal(q): line.call(e[0], Color("#8a7a5c") if e[1] else Color.BLACK)
	if Quest.done(q): line.call("Finished!", Color("#7f0000"))
	elif not Quest.started(q):
		var n := Quest.needs(q)
		if not n.is_empty(): line.call("You need:", Color("#7f0000"))
		for e: Array in n: line.call("%s  %s" % ["Yes" if e[1] else "No ", e[0]], Color("#005f00") if e[1] else Color("#7f0000"))
	Ui.label(win, "Reward: " + ", ".join(Quest.reward_lines(q)), Vector2(26, 376), Color("#000080"), 17, 410)

## The four stages of area tasks for one part of the world.
func open_tasks(id: String) -> void:
	var d: Dictionary = DB.DIARIES[id]
	open("tasks", "Tasks: " + d.name, Vector2(480, 500), "parchment")
	var v := Ui.scroll(win, Rect2(22, 46, 442, 438))
	v.add_theme_constant_override("separation", 3)
	var line := func(t: String, col: Color, sz := 18) -> void:
		var l := Label.new()
		l.text = t
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 420
		l.add_theme_color_override("font_color", col)
		l.add_theme_font_size_override("font_size", sz)
		v.add_child(l)
	for tier: String in Goals.TIERS:
		if not d.tiers.has(tier): continue
		var row: Dictionary = d.tiers[tier]
		line.call(tier.capitalize(), Color("#7f0000"), 22)
		for t: Array in row.tasks: line.call("%s %s%s" % ["+" if Goals.is_done(t[0]) else "-", t[1], Goals.progress(t)], Color("#005f00") if Goals.is_done(t[0]) else Color.BLACK)
		var pay: Array = []
		for i: Array in row.rewards.get("items", []): pay.append("%s x %s" % [Ui.commas(i[1]), DB.item_name(i[0]).to_lower()] if int(i[1]) > 1 else DB.item_name(i[0]))
		line.call("Reward: " + ", ".join(pay + row.rewards.get("text", [])), Color("#000080"), 17)
		if Goals.claimed(id, tier): line.call("Claimed.", Color("#8a7a5c"), 17)
		elif Goals.tier_done(id, tier):
			var b := Button.new()
			b.text = "Claim the %s reward" % tier
			b.custom_minimum_size.y = 32
			b.focus_mode = Control.FOCUS_NONE
			b.pressed.connect(func() -> void: Goals.claim(id, tier); open_tasks(id))
			v.add_child(b)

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
		s.entries = func() -> Array: return [entry("Examine", DB.item_name(id), func() -> void: Game.say(DB.items[id].examine if Game.found.has(id) else "%s. You have not found one yet." % DB.item_name(id)))]
		g.add_child(s)

## Every piece of music. Those that have been heard can be played at any time.
func open_music() -> void:
	open("music", "Music", Vector2(400, 400))
	for i in 3:
		var m: String = ["area", "shuffle", "single"][i]
		var b := Ui.button(win, ["Follow the place", "Shuffle", "One piece"][i], Rect2(18 + i * 124, 48, 118, 30), func() -> void: Sfx.mode = m; open_music(), 17)
		if Sfx.mode == m: b.add_theme_stylebox_override("normal", Ui.button_box(Color("#8a2f1f")))
	var v := Ui.scroll(win, Rect2(18, 92, 364, 260))
	for id: String in Sfx.TRACKS:
		var got: bool = Sfx.unlocked.has(id)
		var b := Button.new()
		b.text = "%s   (%s)" % [Sfx.TRACKS[id][0], Sfx.TRACKS[id][1].trim_suffix(".")] if got else "???   (%s)" % Sfx.TRACKS[id][1].trim_suffix(".")
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_mode = Control.FOCUS_NONE
		b.disabled = not got
		b.custom_minimum_size.y = 32
		b.add_theme_color_override("font_color", Color.GREEN if Sfx.track == id else Ui.YELLOW)
		b.pressed.connect(func() -> void: Sfx.choose(id); open_music())
		v.add_child(b)
	Ui.label(win, "Heard %d of %d" % [Sfx.unlocked.size(), Sfx.TRACKS.size()], Vector2(0, 364), Color("#e0d4b8"), 18, 400, HORIZONTAL_ALIGNMENT_CENTER)

func open_settings() -> void:
	open("settings", "Settings", Vector2(400, 480))
	# A list, because a function made here can only change what is inside something.
	var at := [52.0]
	var toggle := func(key: String, text: String, note: String) -> void:
		var b := CheckBox.new()
		b.text = text
		b.button_pressed = bool(Settings.read(key))
		b.position = Vector2(20, at[0])
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_color_override("font_color", Ui.YELLOW)
		b.toggled.connect(func(on: bool) -> void: Settings.write(key, on); Settings.apply())
		win.add_child(b)
		Ui.label(win, note, Vector2(48, at[0] + 26), Color("#e0d4b8"), 15, 330)
		at[0] += 50
	toggle.call("hide_roofs", "Always hide roofs", "Roofs are never drawn, so you can see into every house.")
	toggle.call("item_cards", "Item details", "Rest the mouse on an item to see what it does.")
	toggle.call("shift_drop", "Shift and click to drop", "Hold Shift and click an item in your bag.")
	toggle.call("danger_click", "%s attacks stronger monsters" % ("A tap" if Fingers.used else "Left-click"), "If off, you must %s a monster above your level." % Fingers.hold())
	toggle.call("far_view", "See further", "Draws more of the world. Turn it off if the game is slow.")
	var y: float = at[0]
	# The other adventurers: how many there are, and how much they say.
	for q: Array in [["Other adventurers:", "crowd_size", ["Off", "Few", "Normal", "Busy"]], ["Their chat:", "crowd_chat", ["All", "Quiet", "Off"]]]:
		Ui.label(win, q[0], Vector2(24, y + 6))
		Ui.button(win, Game.get(q[1]), Rect2(170, y + 2, 110, 30), func() -> void:
			Game.set(q[1], q[2][(q[2].find(Game.get(q[1])) + 1) % q[2].size()])
			if q[1] == "crowd_size": Crowd.start()
			open_settings())
		y += 36
	Ui.label(win, "Interface size:", Vector2(24, y + 6))
	var k := 0
	for n: int in [100, 125, 150]:
		var b := Ui.button(win, "%d%%" % n, Rect2(140 + k * 72, y + 2, 66, 30), func() -> void: Settings.write("ui_size", n); Settings.apply(); open_settings())
		if int(Settings.read("ui_size")) == n: b.add_theme_stylebox_override("normal", Ui.button_box(Color("#8a2f1f")))
		k += 1

func quest_complete(q: String) -> void:
	open("quest_done", "Quest finished", Vector2(420, 260), "parchment")
	Ui.label(win, "%s" % DB.QUESTS[q].name, Vector2(20, 54), Color.BLACK, 24, 380, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.icon(win, DB.icon(DB.QUESTS[q].get("icon", "coins")), Vector2(178, 118), 64)
	Ui.label(win, "You gain: " + ", ".join(Quest.reward_lines(q)), Vector2(30, 196), Color("#000080"), 18, 360, HORIZONTAL_ALIGNMENT_CENTER)

# ---------------------------------------------------------------- world map
func toggle_map() -> void:
	if win_name == "map": close_all(); return
	var t := Game.player.tile
	open_map("sea" if Game.aboard else "land")

func open_map(which: String) -> void:
	var sea := which == "sea"
	hud.close_windows()
	open("map", "Sea Chart" if sea else "World Map", Vector2(560, 384 if sea else 540), "dark")
	win.position.y = 4
	var m := MapView.new()
	m.sea = sea
	m.position = Vector2(20, 44)
	m.size = Vector2(520, 264 if sea else 480)
	win.add_child(m)
	if Game.player.tile.y < MapData.SURFACE_H: Ui.button(win, "World map" if sea else "Sea chart", Rect2(8, 8, 90, 28), func() -> void: open_map("land" if sea else "sea"), 16)
	Ui.button(win, "+", Rect2(404, 8, 30, 28), func() -> void: m.zoom_by(1.3))
	Ui.button(win, "-", Rect2(438, 8, 30, 28), func() -> void: m.zoom_by(1.0 / 1.3))
	Ui.button(win, "Me", Rect2(472, 8, 40, 28), func() -> void: m.middle = Game.player.flat)
	if sea:
		Ui.label(win, "Yellow: uncharted   Green: charted   Orange: port   Cross: wreck   Check: race", Vector2(16, 318), Color("#e0d4b8"), 16, 528, HORIZONTAL_ALIGNMENT_CENTER)
		Ui.label(win, "Charted %d of %d. %s" % [Game.boat.chart.size(), Sea.CHARTS.size(), "Click the sea to sail there." if Game.aboard else "Numbers show the Sailing level needed."], Vector2(16, 346), Ui.YELLOW, 18, 528, HORIZONTAL_ALIGNMENT_CENTER)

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

func open_build(o: WorldObject) -> void:
	var k: String = o.data.kind
	var list: Array = House.BUILDS[k]
	var now := House.tier(o.data.pid)
	open("build", "Build: %s" % House.spot_name(o).replace(" space", ""), Vector2(500, 92 + list.size() * 92))
	for i in list.size():
		var b: Array = list[i]
		var p := Ui.panel(win, Rect2(14, 46 + i * 92, 472, 86), "dark")
		var ok := Game.lvl("construction") >= int(b[1])
		var ic := Ui.icon(p, DB.icon(House.model(k, i + 1)), Vector2(8, 10), 64)
		if not ok: ic.modulate = Color(0.35, 0.35, 0.35)
		Ui.label(p, "%s  (level %d)" % [b[0], b[1]], Vector2(82, 5), Ui.ORANGE if ok else Color("#ff7050"), 19)
		Ui.label(p, b[3], Vector2(82, 27), Color("#e0d4b8"), 16)
		_needs(p, b[2], Vector2(82, 52))
		if now == i + 1: Ui.label(p, "Built", Vector2(384, 30), Ui.GREEN, 20, 76, HORIZONTAL_ALIGNMENT_CENTER)
		else:
			var bt := Ui.button(p, "Build", Rect2(388, 26, 72, 34), func() -> void: hud.close_windows(); House.build(o, i + 1), 20)
			bt.tooltip_text = "%s XP" % Ui.commas(int(House.xp_of(b[2])))
			bt.disabled = not ok
	Ui.label(win, "You need a hammer and a saw. Better materials give more XP.", Vector2(14, win.size.y - 36), Color("#e0d4b8"), 17, 472, HORIZONTAL_ALIGNMENT_CENTER)

func open_book(title: String, text: String) -> void:
	open("book", title, Vector2(400, 240), "parchment")
	Ui.label(win, text, Vector2(34, 64), Color.BLACK, 20, 332, HORIZONTAL_ALIGNMENT_CENTER)

func open_wardrobe() -> void:
	open("wardrobe", "Wardrobe", Vector2(460, 270))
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
		var what: String = {"hull": "%.1f knots, carries %d cargo" % [float(u.get("speed", 0)) * 4.0, u.get("cargo", 0)], "sail": "%.1f knots faster" % ((float(u.get("speed", 0)) - float(list[n].get("speed", 0))) * 4.0), "hook": "Hauls salvage from wrecks" if n == 0 else "Hauls salvage faster"}[kind]
		var ok: bool = Game.lvl("sailing") >= int(u.level) and Game.lvl("construction") >= int(u.get("build", 1))
		Ui.label(p, "%s.  Needs Sailing %d%s" % [what, u.level, ", Construction %d" % u.build if u.has("build") else ""], Vector2(84, 29), Color("#e0d4b8") if ok else Color("#ff7050"), 16)
		_needs(p, u.needs, Vector2(84, 56), u.coins)
		var bt := Ui.button(p, "Build", Rect2(416, 50, 66, 34), func() -> void: Sailing.upgrade(kind); open_shipyard(), 18)
		bt.disabled = not ok

func open_port(port: String) -> void:
	open("port", "%s: port tasks" % Sea.PORTS[port].name, Vector2(520, 424))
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
			Ui.label(p, "Wanted here: %d x %s" % [j.n, DB.item_name(j.item)], Vector2(64, 8), Ui.ORANGE, 19)
		Ui.label(p, "%s Sailing XP, %s coins" % [Ui.commas(int(j.xp)), Ui.commas(int(j.coins))], Vector2(64, 34), Color("#e0d4b8"), 17)
		Ui.button(p, "Accept" if j.kind == "courier" else "Hand in", Rect2(396, 15, 84, 34), func() -> void: Sailing.accept(port, i); open_port(port))
