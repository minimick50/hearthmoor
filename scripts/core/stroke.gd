class_name Stroke
extends RefCounted
## The rhythm of work. Every so often, while somebody is chopping, digging, forging and so on, a ring closes round what they are doing.
## Space, just as it closes, and they get an extra go at once. Nobody has to: missing one costs nothing at all.

const OPEN := 1.6        # how long the ring takes to close
const SWEET := 0.40      # and the last part of it, which is the right moment
const APART := [9.0, 15.0]
const ROW := 5
## What it looks like when somebody is at it, what they are told, and what is said when they get it right.
const WORK := {
	"chop": ["Swing!", ["Clean through!", "Lovely!", "Timber!"]], "mine": ["There!", ["Good crack!", "Right on the seam!", "That's shifted it!"]], "fish": ["A bite!", ["Got it!", "And another!", "In the net!"]],
	"fish_net": ["A bite!", ["Got it!"]], "smith": ["While it's hot!", ["Ringing!", "True as a bell!", "Good heat!"]], "craft": ["Steady...", ["Neat!", "Not a crease!", "Very nice!"]], "fletch": ["Steady...", ["Straight!", "One long curl!"]],
	"cook": ["Turn it!", ["Golden!", "Perfect!", "Just right!"]], "mix": ["Now stir!", ["It's gone clear!", "Good colour!"]], "saw": ["Pull!", ["Straight as a rule!", "Good cut!"]], "bend": ["Now!", ["Nicely!", "Got it!"]],
	"rake": ["Now!", ["Good tilth!"]], "dig": ["Heave!", ["Something there!", "Good spit!"]], "use": ["Now!", ["Neatly done!", "Got it!"]], "light": ["Blow!", ["It's caught!"]], "sweep": ["Now!", ["Spotless!"]]}

static var left := 0.0
static var row := 0
static var _next := 6.0
static var _taught := 0
static var _word := ""
static var _then := Callable()

static func reset() -> void: left = 0.0; row = 0; _next = 6.0; _forget()

static func working() -> bool:
	var p: Player = Game.player
	return p != null and p.activity.is_valid() and p.model != null and WORK.has(p.model.loop_anim) and not p.dying and not Game.aboard and Settings.read("strokes")

static func cue() -> String: return "" if left <= 0.0 or not working() else (_word if _word != "" else String(WORK[Game.player.model.loop_anim][0]))

## The one that counts: opens the ring now, with a word of its own, and does something if it's caught.
static func ask(word: String, fn: Callable) -> void:
	left = OPEN
	_word = word
	_then = fn
static func _forget() -> void: _word = ""; _then = Callable()

## Every frame.
static func frame(delta: float) -> void:
	if not working():
		left = 0.0
		_next = maxf(_next, 5.0)
		return
	if left > 0.0:
		left -= delta
		if left <= 0.0: left = 0.0; _forget(); row = maxi(0, row - 1)
		return
	_next -= delta
	if _next > 0.0: return
	_next = randf_range(APART[0], APART[1])
	left = OPEN
	_forget()
	Sfx.play("click", 0.5)
	if int(Game.flags.get("strokes", 0)) < 2:
		Game.flags["strokes"] = int(Game.flags.get("strokes", 0)) + 1
		Game.say("A ring closes round your work. %s just as it shuts, and you get an extra go." % Fingers.way("Press Space", "Tap the patch", "Press A"), Color("#7f0000"))

static func strike() -> bool:
	if left <= 0.0 or not working(): return false
	var good := left <= SWEET + Beat.coat()
	left = 0.0
	if not good:
		row = 0
		_forget()
		Game.hud.overlay.shout(Game.player, "Too soon", Color("#c9b6e0"))
		return false
	if _then.is_valid(): _then.call()
	_forget()
	row += 1
	var full := row >= ROW
	Game.hud.overlay.shout(Game.player, (WORK[Game.player.model.loop_anim][1] as Array).pick_random() if not full else "Five in a row!", Color("#c8f0a0") if not full else Color("#ffe39a"))
	Sfx.play("pickup", 0.7)
	Game.world.burst(Game.player.position + Vector3(0, 1.1, 0), Color("#d8f0a0") if not full else Color("#ffd060"), 8 if not full else 22)
	Hearth.pleased(0.4)
	Game.note("stroke")
	# An extra go, or three for five in a row.
	for i in (3 if full else 1):
		var fn: Callable = Game.player.activity
		if not fn.is_valid(): break
		if not fn.call():
			if Game.player.activity == fn: Game.player.stop_activity()
			break
	if full: row = 0
	return true
