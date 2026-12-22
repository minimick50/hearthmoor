extends Pack
## Captain Rhea's contracts: go and beat a boss again, on her terms. Also the boss log, with how often and how quickly each one has been beaten.
func _init() -> void: id = "contracts"

## npc id: [name, where, level, a good time in seconds]. In order of level.
const BOSSES := {
	"excellency": ["His Excellency", "Under Tallowgate", 40, 90], "broodmother": ["The Broodmother", "The Rootcellar", 48, 100], "red_nan": ["Red Nan", "Nan's back room, Bandit Hollow", 54, 100], "bess_boss": ["One-Boot Bess", "The Cove, Coconut Key", 68, 120],
	"hollow_king": ["The Hollow King", "The Hollow Depths", 86, 120], "old_maud": ["Old Maud", "The Drowned Abbey, Sallowfen", 102, 150], "kings_temper": ["The King's Temper", "The Waiting City, the Long Dry", 110, 150], "jarl": ["Jarl Hroald", "The Quiet Hall, Frostholm", 114, 150],
	"ninefingers": ["Old Ninefingers", "The Southern Deep, by boat", 118, 200], "lodger": ["The Lodger", "The Top Room, the Roof", 122, 170], "winifred": ["Winifred", "The Pot, under the Great Temple", 124, 170], "old_clinker": ["Old Clinker", "The Firebox, Kettlebeck", 130, 190],
	"matriarch": ["The Ember Matriarch", "Cinder Isle", 134, 190], "glass_oriel_boss": ["Oriel Vane", "The Inverted Tower, ninth floor", 146, 200], "tallyman": ["The Tallyman", "The Counting House", 176, 210]}
## What Rhea can ask for. tail: how the contract ends.
const TERMS := {"plain": "beat %s", "twice": "beat %s twice", "quick": "beat %s in under %s", "hungry": "beat %s without eating"}
const LUCK := 6
const STOCK := [["Lucky coin", LUCK], ["advice_1", 4], ["advice_2", 14], ["scrap_hard", 8], ["scrap_elite", 16], ["bounty_cloak", 60]]

static func flag(k: String) -> int: return int(Game.flags.get(k, 0))
static func beaten(b: String) -> int: return int(Game.record.get("kill", {}).get(b, 0))
static func best(b: String) -> int: return int(Game.flags.get("boss_best", {}).get(b, 0))
static func clock(s: int) -> String: return "%d:%02d" % [s / 60, s % 60]

func tables() -> Dictionary: return {
	"OBJECTS": {"contract_board": {"name": "Contract board", "model": "notice_board", "opt": ["Contract", "Boss-log", "Trade"], "ex": "Wanted: the usual. Preferred: quietly.", "size": [2, 1], "h": 2.0}},
	"DIARIES": {"bosses": {"name": "Contracts", "giver": "slayer_master", "tiers": {
		"easy": {"tasks": [["bc_e1", "Finish a contract", {"do": ["contract", ""]}], ["bc_e2", "Beat His Excellency in under 90 seconds", {"do": ["bossfast", "excellency"]}]], "rewards": {"items": [["advice_1", 2], ["coins", 5000]]}},
		"medium": {"tasks": [["bc_m1", "Finish 10 contracts", {"do": ["contract", ""], "n": 10}], ["bc_m2", "Beat the Hollow King in under two minutes", {"do": ["bossfast", "hollow_king"]}], ["bc_m3", "Finish a contract without eating", {"do": ["contract", "hungry"]}]], "rewards": {"items": [["advice_2", 2], ["coins", 40000]]}},
		"hard": {"tasks": [["bc_h1", "Finish 50 contracts", {"do": ["contract", ""], "n": 50}], ["bc_h2", "Beat Old Clinker in 3:10", {"do": ["bossfast", "old_clinker"]}], ["bc_h3", "Beat Oriel Vane in 3:20", {"do": ["bossfast", "glass_oriel_boss"]}]], "rewards": {"items": [["advice_2", 10], ["coins", 400000]]}},
		"elite": {"tasks": [["bc_x1", "Finish 150 contracts", {"do": ["contract", ""], "n": 150}], ["bc_x2", "Beat the Tallyman in 3:30", {"do": ["bossfast", "tallyman"]}]], "rewards": {"items": [["advice_2", 25], ["coins", 1500000]]}}}}},
	"COLLECTION": {"Contracts": ["bounty_cloak"]}}

func gifts() -> Array: return ["bounty_cloak"]

func build_late(m: MapData) -> void:
	var at: Vector2i = preload("res://scripts/content/vale/rows.gd").clear(m, 54, 50)
	m.obj("contract_board", at.x, at.y)

func act(o: WorldObject, opt: String) -> bool:
	if o.id != "contract_board": return false
	match opt:
		"Boss-log": log_window()
		"Trade": _trade()
		_: _board()
	return true

# ---------------------------------------------------------------- contracts
static func now() -> Dictionary: return Game.flags.get("contract", {})

static func words(c: Dictionary) -> String:
	var b: Array = BOSSES[c.boss]
	return String(TERMS[c.term]) % ([b[0], clock(int(c.time))] if c.term == "quick" else [b[0]])

static func known() -> Array: return BOSSES.keys().filter(func(b: String) -> bool: return DB.NPCS.has(b) and beaten(b) > 0)

static func fresh() -> Dictionary:
	var l := known()
	if l.is_empty(): return {}
	if l.size() > 1: l.erase(Game.flags.get("contract_last", ""))
	var b: String = l.pick_random()
	var term: String = TERMS.keys().pick_random()
	if term == "hungry" and int(BOSSES[b][2]) > 125: term = "twice"
	# A quick one is a little better than the player has done before, but never quicker than a good time.
	var secs := maxi(int(BOSSES[b][3]), int(best(b) * 0.92)) if best(b) > 0 else int(int(BOSSES[b][3]) * 1.4)
	return {"boss": b, "term": term, "left": 2 if term == "twice" else 1, "time": secs}

static func pay(c: Dictionary) -> Array:
	var k: float = {"plain": 1.0, "twice": 2.0, "quick": 1.6, "hungry": 1.8}[c.term]
	var lv := int(BOSSES[c.boss][2])
	return [int(lv * 90 * k), int((4 + lv / 12) * k), maxi(1, int(lv / 40.0 * k))]

func _board() -> void:
	var c := now()
	if c.is_empty():
		c = fresh()
		if c.is_empty(): Game.say("Every card on it says the same thing: COME BACK WHEN YOU HAVE BEATEN SOMEBODY."); return
		var p := pay(c)
		Game.hud.choose("Contract: %s." % words(c), ["I'll do it. (%s coins, %d Slayer points, seals: %d)" % [Ui.commas(p[0]), p[1], p[2]], "Show me another.", "Not today."], func(i: int) -> void:
			if i == 0:
				Game.flags["contract"] = c
				Game.say("Contract: %s. They are at: %s." % [words(c), BOSSES[c.boss][1]], Color("#7f0000"))
			elif i == 1:
				Game.flags["contract_last"] = c.boss
				_board())
		return
	Game.hud.choose("Your contract: %s." % words(c), ["I'm on my way. (%s)" % BOSSES[c.boss][1], "Tear it up. (3 Slayer points)"], func(i: int) -> void:
		if i != 1: return
		if Game.slayer.points < 3: Game.say("You need 3 Slayer points for that. She counts paper."); return
		Game.slayer.points -= 3
		Game.flags.erase("contract")
		Game.say("You tear it up. Somewhere, Captain Rhea looks round."))

# ---------------------------------------------------------------- timing every fight
var _foe: Npc
var _began := 0
var _ate := false

func started() -> void: _foe = null

func tick() -> void:
	if is_instance_valid(_foe) and not _foe.dead and _foe.hp < _foe.max_hp: return
	if is_instance_valid(_foe) and not _foe.dead and _foe.hp == _foe.max_hp and _foe.target != null: return
	_foe = null
	# Only somebody the player is fighting, or who is fighting the player, can be the one.
	for e: Variant in [Game.player.target, Game.player.under_attack_by]:
		if not is_instance_valid(e) or not e is Npc: continue
		var n := e as Npc
		if not n.dead and _who(n.id) != "" and (n.hp < n.max_hp or n.target == Game.player): _foe = n; _began = Game.ticks; _ate = false; return

static func _who(n: String) -> String: return "old_clinker" if n == "clinker_first" else (n if BOSSES.has(n) else "")

func noted(kind: String, what: String, _n: int) -> void:
	if kind == "eat": _ate = true
	if kind != "kill" or _who(what) == "" or what == "clinker_first": return
	var b := _who(what)
	var secs := maxi(1, roundi((Game.ticks - _began) * DB.TICK)) if _foe != null and is_instance_valid(_foe) and _who(_foe.id) == b else 0
	if secs > 0:
		var l: Dictionary = Game.flags.get("boss_best", {})
		if best(b) == 0 or secs < best(b):
			l[b] = secs
			Game.flags["boss_best"] = l
			Game.say("%s: %s. That is your best time." % [BOSSES[b][0], clock(secs)], Color("#000080"))
		else: Game.say("%s: %s. Your best is %s." % [BOSSES[b][0], clock(secs), clock(best(b))], Color("#000080"))
		if secs <= int(BOSSES[b][3]): Game.note("bossfast", b)
	_foe = null
	var c := now()
	if c.is_empty() or c.boss != b: return
	if c.term == "quick" and (secs == 0 or secs > int(c.time)): Game.say("Too slow for the contract. It wants %s." % clock(int(c.time))); return
	if c.term == "hungry" and _ate: Game.say("You had something to eat. The contract was clear about that."); return
	c["left"] = int(c.left) - 1
	if int(c.left) > 0: Game.flags["contract"] = c; Game.say("Once more, for the contract."); return
	var p := pay(c)
	Game.flags.erase("contract")
	Game.flags["contract_last"] = b
	Game.give("coins", p[0])
	Game.slayer.points += p[1]
	Game.flags["seals"] = flag("seals") + p[2]
	Game.flags["contracts"] = flag("contracts") + 1
	Game.note("contract", c.term)
	Sfx.jingle("slayer_done")
	Game.say("Contract finished: %s coins, %d Slayer points and %d seals. That makes %d." % [Ui.commas(p[0]), p[1], p[2], flag("contracts")], Color("#7f0000"))

# ---------------------------------------------------------------- seals
func _trade() -> void:
	Game.hud.pick("You have %d seals." % flag("seals"), STOCK.map(func(s: Array) -> String: return "%s: %d seals" % [s[0] if s[0] == "Lucky coin" else DB.item_name(s[0]), s[1]]), func(i: int) -> void: buy(i))

func buy(i: int) -> bool:
	var s: Array = STOCK[i]
	if s[0] == "Lucky coin" and flag("lucky") > 0: Game.say("You have one up your sleeve already."); return false
	if flag("seals") < int(s[1]): Game.say("You need %d seals for that." % s[1]); return false
	Game.flags["seals"] = flag("seals") - int(s[1])
	if s[0] == "Lucky coin": Game.flags["lucky"] = 1; Game.say("You put the coin up your sleeve. The next boss gets two chances to drop something rare.", Color("#7f0000"))
	else: Game.give(s[0])
	Sfx.jingle("task_done")
	return true

# ---------------------------------------------------------------- the log
func log_window() -> void:
	var ws: Control = Game.hud.windows
	Game.hud.close_windows()
	var win: Panel = ws.open("bosslog", "Boss log", Vector2(560, 480), "parchment")
	Ui.label(win, "Contracts finished: %d    Seals: %d" % [flag("contracts"), flag("seals")], Vector2(0, 42), Color("#000080"), 18, 560, HORIZONTAL_ALIGNMENT_CENTER)
	for q: Array in [["Boss", 20], ["Level", 226], ["Beaten", 280], ["Best", 344], ["Where", 396]]: Ui.label(win, q[0], Vector2(q[1], 66), Color("#7f0000"), 17)
	var v := Ui.scroll(win, Rect2(14, 88, 532, 380))
	v.add_theme_constant_override("separation", 0)
	for b: String in BOSSES:
		var n := beaten(b)
		var row := Control.new()
		row.custom_minimum_size.y = 34
		v.add_child(row)
		var col := Color("#005f00") if n > 0 else Color("#6a5a40")
		Ui.label(row, BOSSES[b][0], Vector2(6, 7), col, 19)
		Ui.label(row, str(BOSSES[b][2]), Vector2(216, 7), Color.BLACK, 18)
		Ui.label(row, str(n), Vector2(272, 7), Color.BLACK, 18)
		Ui.label(row, clock(best(b)) if best(b) > 0 else "-", Vector2(330, 7), Color("#a01818") if best(b) > 0 and best(b) <= int(BOSSES[b][3]) else Color.BLACK, 18)
		var w := Ui.label(row, BOSSES[b][1], Vector2(382, 0), Color("#4a3f2c"), 14, 140)
		w.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		w.size.y = 34
		w.custom_minimum_size.y = 34
		w.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

func shots(t: Node) -> void:
	Game.record["kill"] = {"excellency": 3, "hollow_king": 7, "old_maud": 1, "winifred": 2}
	Game.flags["boss_best"] = {"excellency": 71, "hollow_king": 142, "winifred": 190}
	Game.flags["seals"] = 12
	var o: WorldObject = null
	for q in Game.world.objects: if q.id == "contract_board": o = q
	t.go(o.tile.x, o.tile.y + 2, 0, 40, 9)
	await t.snap("board", 1.5)
	log_window()
	await t.snap("log", 0.4)
	Game.hud.close_windows()
	_board()
	await t.snap("contract", 0.4)

func test(t: Node) -> void:
	t.fresh(99)
	Game.record.erase("kill")
	var o: WorldObject = t.obj("contract_board")
	t.near(o)
	t.check(o.dist(t.p.tile) <= 1, "the contract board can be reached")
	for b: String in BOSSES: t.check(DB.NPCS.has(b) and DB.NPCS[b].get("boss", false) and int(DB.NPCS[b].level) == int(BOSSES[b][2]), "%s is a boss of level %d" % [b, BOSSES[b][2]])
	t.check(fresh().is_empty(), "no contracts for somebody who has beaten nobody")
	Game.record["kill"] = {"excellency": 1, "hollow_king": 1, "tallyman": 1}
	for i in 60:
		var c := fresh()
		t.check(c.boss in ["excellency", "hollow_king", "tallyman"] and words(c).length() > 8 and pay(c)[2] > 0, "a contract that makes sense: " + words(c))
	for term: String in TERMS:
		Game.flags["contract"] = {"boss": "excellency", "term": term, "left": 2 if term == "twice" else 1, "time": 100}
		var had := flag("contracts")
		for k in (2 if term == "twice" else 1):
			var n := Game.world._add_npc("excellency", t.p.tile + Vector2i(1, 0), 0)
			n.temp = true; n.scripted = true; n.awake = true
			n.hp -= 5
			t.p.target = n
			tick()
			t.p.target = null
			t.check(_foe == n, "the fight is being timed")
			_began = Game.ticks - 40
			Game.note("kill", "excellency")
			Game.world.remove_npc(n)
		t.check(now().is_empty() and flag("contracts") == had + 1, "contract done: " + term)
	t.check(best("excellency") == 24, "the best time is kept: %d" % best("excellency"))
	Game.flags["contract"] = {"boss": "excellency", "term": "hungry", "left": 1, "time": 0}
	_ate = false
	noted("eat", "shark", 1)
	_foe = null
	Game.note("kill", "excellency")
	t.check(not now().is_empty(), "eating spoils a hungry one")
	Game.flags.erase("contract")
	Game.flags["seals"] = 100
	t.check(buy(0) and not buy(0) and flag("lucky") == 1, "one lucky coin at a time")
	var def := {"boss": true, "rare": [["bones", 2]]}
	Game.flags["lucky"] = 1
	Combat.roll_drops(def)
	t.check(flag("lucky") == 0, "a boss uses it up")
	t.check(buy(5) and Game.has("bounty_cloak"), "the cloak")
	log_window()
	t.check(Game.hud.windows.win_name == "bosslog", "the log opens")
	Game.hud.close_windows()
	Game.flags.erase("boss_best")
