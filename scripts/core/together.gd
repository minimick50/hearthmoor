class_name Together
extends Node
## Playing with friends. Somebody makes a room and tells the others its code, and then they can see each other walk, work, wave and talk,
## and they share a world: see Company. Everybody's quests, levels and belongings stay their own.
## The rooms themselves are in service/. What is said here goes to the people in the room and is not kept.

## Where the rooms are. Empty means that there are none, and then nobody is offered any.
const WHERE := "wss://hearthmoor-rooms.hearthmoor-game.workers.dev"
const VERSION := 1
const LETTERS := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
const EMOTES := {"wave": "Wave", "cheer": "Cheer", "clap": "Clap", "bow_low": "Bow", "dance": "Dance", "sit": "Sit down", "nod": "Nod", "shake": "Shake no", "shrug": "Shrug", "think": "Think"}
const SLOTS := ["head", "body", "legs", "weapon", "shield", "cape", "feet", "hands", "neck", "ring", "ammo"]
## How long a thing can be said in one go, and the colour of everything that real people say.
const MOST := 90
const VOICE := Color("#0f7a5c")
const WHY := {4001: "There's nobody in that room. Check the code, or ask them to make a new one.", 4002: "That room is full. Eight is the most.", 4003: "", 4004: "Your game and theirs aren't the same version. Refresh the page, or get the newest download.",
	4005: "The room couldn't keep up with you.", 4006: "The room couldn't make sense of that.", 4007: "You came into the room from somewhere else."}
## How long to wait before trying a line that has gone dead again.
const AGAIN := [2.0, 4.0, 8.0, 15.0, 30.0, 30.0, 60.0, 60.0]

signal changed

static var one: Together

## off, calling, in, or again (the line has gone dead, and it is being tried once more).
var state := "off"
var code := ""
var trouble := ""
var friends: Dictionary = {}
var hushed: Dictionary = {}
var line: WebSocketPeer
var _how := "join"
var _key := ""
var _wait := 0.0
var _tries := 0
var _ping := 0.0
var _tile := Vector2i(-1, -1)
var _loop := ""
var _held: Array = ["", ""]
var _plays := 0
var _turn := 999
var _boat: Array = []
var _worn := ""
var _alone := -100.0
var _said: Array[float] = []

func _init() -> void: one = self
func _exit_tree() -> void: _drop()

static func where() -> String:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--rooms="): return a.trim_prefix("--rooms=")
	# Somebody who is working on the game has the rooms on the same computer.
	if OS.has_feature("web") and str(JavaScriptBridge.eval("location.hostname", true)) == "localhost": return "ws://127.0.0.1:8799"
	return WHERE

static func offered() -> bool: return where() != ""
func here() -> bool: return state == "in"

# ---------------------------------------------------------------- coming and going
static func tidy(text: String) -> String:
	var out := ""
	for c in text.to_upper(): if c in LETTERS: out += c
	return out.left(6)

func make() -> void:
	code = ""
	for i in 6: code += LETTERS[randi() % LETTERS.length()]
	_begin("new")

func join(which: String) -> void:
	code = tidy(which)
	if code.length() < 6: trouble = "A code is six letters and numbers."; changed.emit(); return
	_begin("join")

func _begin(how: String) -> void:
	_drop()
	trouble = ""
	_how = how
	_tries = 0
	_key = ""
	for i in 24: _key += "0123456789abcdef"[randi() % 16]
	_call()

func _call() -> void:
	line = WebSocketPeer.new()
	line.inbound_buffer_size = 1 << 18
	line.max_queued_packets = 4096
	state = "calling" if state != "again" else "again"
	if line.connect_to_url("%s/room/%s?v=%d&how=%s&key=%s&w=%s" % [where(), code, VERSION, _how, _key, world_print()]) != OK: _dead()
	_ping = 0.0
	changed.emit()

## Two games that have the same one agree about which creature is number 412.
static var _print := ""
static func world_print() -> String:
	if _print == "":
		var s := "1"
		for n: Dictionary in Game.world.map.npcs: s += "%s%d,%d" % [n.id, n.x, n.z]
		_print = "%x%x" % [absi(hash(s)), Game.world.map.objects.size()]
	return _print

func leave() -> void:
	var was := state
	_drop()
	state = "off"
	trouble = ""
	if was in ["in", "again"]: Game.say("You've left the room.")
	changed.emit()

func _drop() -> void:
	if line != null: line.close()
	line = null
	Company.end()
	for id: int in friends.keys(): _gone(id, true)

## The line has gone dead without anybody asking it to.
func _dead() -> void:
	line = null
	if state == "calling" or _tries >= AGAIN.size():
		if trouble == "": trouble = "The rooms can't be reached just now. Your own game carries on as usual."
		for id: int in friends.keys(): _gone(id, true)
		state = "off"
	else:
		state = "again"
		_how = "back"
		_wait = AGAIN[_tries]
		_tries += 1
	changed.emit()

func _process(delta: float) -> void:
	if state == "again" and line == null:
		_wait -= delta
		if _wait <= 0.0: _call()
	if line == null: return
	line.poll()
	match line.get_ready_state():
		WebSocketPeer.STATE_OPEN:
			if _ping == 0.0: _send(_hello())
			_ping += delta
			if _ping > 40.0: _ping = 0.001; line.send_text("ping")
			while line != null and line.get_available_packet_count() > 0:
				var p := line.get_packet()
				if line.was_string_packet() and p.size() < 20000: _open(p.get_string_from_utf8())
		WebSocketPeer.STATE_CLOSED: _shut(line.get_close_code())

func _shut(why: int) -> void:
	# The code was somebody else's already. That is one chance in a thousand million, so another is tried.
	if why == 4003 and _how == "new": make(); return
	if WHY.has(why):
		trouble = WHY[why]
		_drop()
		state = "off"
		Game.say(trouble)
		changed.emit()
		return
	_dead()

func _send(m: Dictionary) -> void:
	if line != null and line.get_ready_state() == WebSocketPeer.STATE_OPEN: line.send_text(JSON.stringify(m))

func _open(text: String) -> void:
	if text == "pong": return
	var m: Variant = JSON.parse_string(text)
	if m is Dictionary: hear(m)

# ---------------------------------------------------------------- what comes in
## Everything here was written by somebody else's game, so nothing is believed until it has been looked at.
func hear(m: Dictionary) -> void:
	match str(m.get("t", "")):
		"no": _shut(_int(m.get("why"), 4006))
		"you":
			var fresh := state != "again"
			state = "in"
			_tries = 0
			trouble = ""
			_forget()
			for id: int in friends.keys(): _gone(id, true)
			if m.get("who") is Array: for w: Variant in (m.who as Array).slice(0, 8): if w is Dictionary: _come(w, true)
			Company.begin(_int(m.get("id"), 1), m.get("co") != null)
			if fresh and not Company.on: Game.say("The rooms are still the old kind: you can see each other and talk, but not fight side by side yet.")
			if fresh: Game.say("You're in the room %s%s." % [code, "" if friends.is_empty() else ", with %s" % " and ".join(PackedStringArray(names()))], VOICE)
			changed.emit()
		"in": _come(m, false); changed.emit()
		"out": _gone(_int(m.get("id"), -1), false); changed.emit()
		var t:
			var f: Friend = friends.get(_int(m.get("id"), -1))
			if f == null: return
			match t:
				"s": f.hear(m)
				"gear": f.wear(clean_gear(m.get("gear")), clean_look(m.get("look")))
				"say":
					var s := clean_words(m.get("s"), MOST)
					if s == "" or hushed.has(f.called): return
					f.say(s, 3.0 + s.length() * 0.06)
					Game.say("%s: %s" % [f.called, s], VOICE)
					Sfx.play("click", 0.4)
				"emote": if EMOTES.has(m.get("a")): f.emote(m.a)
				"w": if m.get("e") is Array: Company.hear(f, m.e)

func names() -> Array: return friends.values().map(func(f: Friend) -> String: return f.called)

func _come(m: Dictionary, quiet: bool) -> void:
	var id := _int(m.get("id"), -1)
	var called := clean_words(m.get("name"), 14)
	var at := clean_tile(m.get("at"))
	if id < 0 or called == "" or friends.size() >= 8: return
	if friends.has(id): _gone(id, true)
	# Two people with one name are told apart.
	var n := 2
	var plain := called
	while called in names() or called == Game.player_name: called = "%s %d" % [plain, n]; n += 1
	var f := Friend.new()
	f.enter(id, called, clampi(_int(m.get("rank"), 1), 1, 200), at if at.x >= 0 else Vector2i(63, 66))
	f.wear(clean_gear(m.get("gear")), clean_look(m.get("look")))
	friends[id] = f
	Game.world.friends.append(f)
	f.hear(m)
	Company.came()
	if not quiet: Game.say("%s has come into the room." % called, VOICE); Sfx.play("bell", 0.5)

func _gone(id: int, quiet: bool) -> void:
	var f: Friend = friends.get(id)
	if f == null: return
	friends.erase(id)
	Game.world.friends.erase(f)
	if Game.player.trail == f: Game.player.trail = null
	Company.went(f)
	if not quiet: Game.say("%s has left the room." % f.called, VOICE)
	f.leave()

static func _int(v: Variant, other: int) -> int: return int(v) if (v is float or v is int) and absf(float(v)) < 1.0e6 else other

static func clean_words(v: Variant, most: int) -> String:
	if not v is String: return ""
	var out := ""
	for c in (v as String).left(400):
		var u := c.unicode_at(0)
		if u in [9, 10, 13]: c = " "; u = 32
		if u < 32 or u == 127 or (u >= 0x80 and u < 0xa0) or (u >= 0x200b and u <= 0x200f) or (u >= 0x2028 and u <= 0x202e) or (u >= 0x2060 and u <= 0x206f) or u == 0xfeff: continue
		if c == " " and out.ends_with(" "): continue
		out += c
	return out.strip_edges().left(most)

## A tile that is somewhere on the map, or (-1, -1).
static func clean_tile(v: Variant) -> Vector2i:
	if not v is Array or (v as Array).size() != 2: return Vector2i(-1, -1)
	var t := Vector2i(_int(v[0], -1), _int(v[1], -1))
	return t if Game.world.map.inside(t.x, t.y) else Vector2i(-1, -1)

static func clean_gear(v: Variant) -> Dictionary:
	var out := {}
	if not v is Dictionary: return out
	for s: String in SLOTS:
		var i: Variant = v.get(s)
		if i is String and DB.items.has(i) and DB.items[i].has("equip") and DB.items[i].equip.slot == s: out[s] = {"id": i, "qty": 1}
	return out

static func clean_look(v: Variant) -> Dictionary:
	var out: Dictionary = {"skin": "#d9a679", "hair": "#5a3a1f", "shirt": "#3f6a8a", "legs": "#5a4a36", "feet": "#4a3520", "style": "hair"}
	if not v is Dictionary: return out
	for k: String in ["skin", "hair", "shirt", "legs", "feet", "trim", "wool"]: if v.get(k) is String and (v[k] as String).length() == 7 and Color.html_is_valid(v[k]): out[k] = v[k]
	if v.get("style") in Hud.LOOK_OPTIONS.style: out["style"] = v.style
	if v.get("carry") in Hud.LOOK_OPTIONS.carry: out["carry"] = v.carry
	for k: String in ["beard", "tonsure"]: if v.get(k) is bool: out[k] = v[k]
	if v.get("bands") is String: out["bands"] = LongCape.read(v.bands)
	return out

# ---------------------------------------------------------------- what goes out
func _hello() -> Dictionary:
	_forget()
	var p: Player = Game.player
	_worn = JSON.stringify([_gear(), Game.look])
	return {"t": "hi", "name": Game.player_name, "rank": Game.combat_level(), "at": [p.tile.x, p.tile.y], "gear": _gear(), "look": _look()}

func _gear() -> Dictionary:
	var out := {}
	for s: String in Game.equip: out[s] = Game.equip[s].id
	return out

func _look() -> Dictionary:
	var out := {}
	for k: String in ["skin", "hair", "shirt", "legs", "feet", "trim", "wool", "style", "carry", "beard", "tonsure"]: if Game.look.has(k): out[k] = Game.look[k]
	if LongCape.worn() and not LongCape.sewn().is_empty(): out["bands"] = LongCape.letters()
	return out

## Whoever has just come in, or come back, has to be told everything again.
func _forget() -> void:
	_tile = Game.player.tile
	_loop = ""
	_held = ["", ""]
	_plays = Game.player.model.plays
	_turn = 999
	_boat = []

## Once for each tick of the world: friends take a step, and they are told what has changed about you.
func tick() -> void:
	for f: Friend in friends.values(): f.tick()
	if state != "in": return
	var m := news()
	if m.size() > 1: _send(m)
	var worn := JSON.stringify([_gear(), Game.look])
	if worn != _worn: _worn = worn; _send({"t": "gear", "gear": _gear(), "look": _look()})
	Company.tick()
	var rows := Company.post()
	if not rows.is_empty(): _send({"t": "w", "e": rows})

## What you have done since the last tick.
func news() -> Dictionary:
	var p: Player = Game.player
	var m := {"t": "s"}
	if Game.aboard:
		var b: Boat = Game.world.boat
		var now := [int(Game.boat.hull), int(Game.boat.sail), roundi(b.at.x * 10.0), roundi(b.at.y * 10.0), roundi(rad_to_deg(wrapf(b.turn, -PI, PI)))]
		if now != _boat: _boat = now; m["b"] = now
		_tile = p.tile
	else:
		if not _boat.is_empty(): _boat = []; m["b"] = []; _tile = Vector2i(-1, -1)
		if p.tile != _tile:
			# The tiles that were walked over, if it was a walk. Otherwise only where it ended.
			var steps: Array = []
			var last := _tile
			for q: Vector2 in p._points.slice(1):
				var t := Vector2i(q.floor())
				if last.x < 0 or maxi(absi(t.x - last.x), absi(t.y - last.y)) != 1: steps.clear(); break
				steps.append([t.x, t.y])
				last = t
			if not steps.is_empty() and steps.size() <= 4 and last == p.tile: m["m"] = steps
			else: m["at"] = [p.tile.x, p.tile.y]
			_tile = p.tile
	if p.model.loop_anim != _loop: _loop = p.model.loop_anim; m["l"] = _loop
	if p.model.plays != _plays:
		_plays = p.model.plays
		# Everybody shifts from foot to foot by themselves.
		if not p.model.played.begins_with("fidget"): m["a"] = p.model.played
	var held: Array = [p.model.held[0], p.model.held[1]]
	if held != _held: _held = held; m["w"] = held
	var turn := roundi(rad_to_deg(wrapf(p._facing, -PI, PI)))
	if not m.has("m") and not Game.aboard and absi(wrapi(turn - _turn, -180, 180)) > 12: _turn = turn; m["f"] = turn
	return m

## Says something to everybody in the room. Six things in ten seconds is plenty.
func speak(text: String) -> void:
	var s := clean_words(text, MOST)
	if s == "": return
	var now := Time.get_ticks_msec() / 1000.0
	_said = _said.filter(func(t: float) -> bool: return now - t < 10.0)
	if _said.size() >= 6: Game.say("Let somebody else get a word in."); return
	_said.append(now)
	Game.player.say(s, 3.0 + s.length() * 0.06)
	Game.say("%s: %s" % [Game.player_name, s], VOICE)
	if state == "in": _send({"t": "say", "s": s})
	if state == "in" and not friends.is_empty(): return
	# Nobody should think that they are being ignored, when there is nobody to hear.
	if now - _alone < 40.0: return
	_alone = now
	var how := Fingers.way("press G", "press Play with friends in the settings", "press Play with friends in the settings")
	if state in ["calling", "again"]: Game.say("The room can't hear you just now. It's being called again.")
	elif state == "in": Game.say("Nobody else is in the room yet. To send somebody the code, %s." % how)
	elif offered(): Game.say("Nobody is with you to hear that. To play with a friend, %s." % how)

func emote(a: String) -> void:
	var p: Player = Game.player
	if not EMOTES.has(a) or p.busy > 0 or p.dying or Game.aboard: return
	p.stop()
	if a == "sit": p.model.loop_anim = "sit"; return
	p.model.play(a, 2.4 if a == "dance" else 1.6)
	# It goes across by itself, like any other movement.

## What can be done about a friend.
func do(f: Friend, what: String) -> void:
	match what:
		"Give": FriendsView.open_give(f)
		"Feed": Company.feed(f, Company.food())
		"Spar": Spar.ask(f)
		"Attack": Game.player.interact(f, "Attack")
		"Give-in": Spar.stop()
		"Catch-up": Company.join(f)
		"Wave at":
			Game.player.face(f.position)
			emote("wave")
		"Follow":
			Game.player.stop()
			Game.player.trail = f
		"Hush": hushed[f.called] = true; f.overhead = ""; Game.say("You won't hear anything that %s says." % f.called)
		"Listen to": hushed.erase(f.called); Game.say("You can hear %s again." % f.called)

# ---------------------------------------------------------------- the link
## A link to this page with the code in it.
func link() -> String:
	if not OS.has_feature("web"): return ""
	return str(JavaScriptBridge.eval("location.origin + location.pathname", true)) + "?room=" + code

## The code in the address that somebody opened the game with, if there is one. It is only ever put in the box for them.
static func invited() -> String:
	if not OS.has_feature("web"): return ""
	var c := tidy(str(JavaScriptBridge.eval("new URLSearchParams(location.search).get('room') || ''", true)))
	return c if c.length() == 6 else ""
