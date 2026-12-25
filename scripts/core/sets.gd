class_name Sets
extends RefCounted
## Three things that match, on your head, your body and your legs, make a set, and a set does something extra. It does it all the time, wherever you are.
## What is in your hands does not matter, so any weapon goes with any set. Nothing here may ever go by the hour or the weather.

const SLOTS := ["head", "body", "legs"]
## How the three pieces of a set are called, after its own name.
const METAL := ["_helm", "_platebody", "_platelegs"]
const HIDE := ["_coif", "_body", "_chaps"]
const ROBE := ["_hat", "_robe_top", "_robe_bottom"]

## set: [what it does, {effect: how much}, its pieces, if they are not metal]. The effects:
##   mend    a Heart comes back every so many ticks          back    beating something gives back this part of your Heart
##   less    hits on you are this much lighter               spells  so are spells
##   dodge   the chance that a hit on you misses             burn    whoever hits you up close gets this much of it back
##   hard    you hit this much harder                        twice   the chance that a blow of yours lands twice
##   coins   this many more of them                          aim     you aim this much better
##   arrows  the chance that a shot uses nothing up          far     you shoot this many paces further
##   motes   the chance that a spell uses nothing up
const ALL := {
	"bronze": ["You mend faster: 1 Heart every 12 seconds.", {"mend": 20}],
	"iron": ["Everything that hits you hits 5% softer.", {"less": 0.05}],
	"steel": ["You hit 5% harder.", {"hard": 0.05}],
	"cobalt": ["1 hit in 10 misses you completely.", {"dodge": 0.10}],
	"verdite": ["1 blow in 10 lands twice.", {"twice": 0.10}],
	"sunsteel": ["Beating something gives you back 10% of your Heart.", {"back": 0.10}],
	"gilded": ["Whatever you beat drops 10% more coins.", {"coins": 0.10}],
	"hoarsteel": ["Everything that hits you hits 10% softer.", {"less": 0.10}],
	"sunbaked": ["Spells hurt you 25% less.", {"spells": 0.25}],
	"bellmetal": ["1 blow in 7 lands twice.", {"twice": 0.143}],
	"clinker": ["Whoever hits you up close gets 20% of it back.", {"burn": 0.20}],
	"kingdom": ["You hit 10% harder, and 1 hit in 10 misses you.", {"hard": 0.10, "dodge": 0.10}],
	"leather": ["1 shot in 5 uses nothing up.", {"arrows": 0.20}, HIDE],
	"tr_riveted": ["You aim 5% better.", {"aim": 0.05}, HIDE],
	"wolfhide": ["You shoot 2 paces further.", {"far": 2}, HIDE],
	"drakehide": ["1 hit in 10 misses you completely.", {"dodge": 0.10}, HIDE],
	"dapplehide": ["1 hit in 8 misses you completely.", {"dodge": 0.125}, HIDE],
	"ibex": ["You aim 10% better.", {"aim": 0.10}, ["_coif", "_coat", "_chaps"]],
	"skinkhide": ["You mend much faster: 1 Heart every 6 seconds.", {"mend": 10}, HIDE],
	"glasswing": ["1 hit in 7 misses you, and you shoot 2 paces further.", {"dodge": 0.143, "far": 2}, HIDE],
	"apprentice": ["1 spell in 5 uses no motes.", {"motes": 0.20}, ROBE],
	"silkweave": ["You hit 5% harder, spells too.", {"hard": 0.05}, ["_hood", "_top", "_skirt"]],
	"mystic": ["1 blow in 10 lands twice, spells too.", {"twice": 0.10}, ROBE],
	"duskweave": ["Everything that hits you hits 15% softer.", {"less": 0.15}, ["_hood", "_top", "_bottom"]],
	"stargazer": ["You hit 10% harder, and 1 spell in 5 uses no motes.", {"hard": 0.10, "motes": 0.20}, ROBE]}

static var _of := {}
## The three pieces of a set, in the order of SLOTS.
static func pieces(name: String) -> Array: return (ALL[name][2] if ALL[name].size() > 2 else METAL).map(func(p: String) -> String: return name + p)

## The set that a piece belongs to, or "".
static func of(id: String) -> String:
	if _of.is_empty(): for name: String in ALL: for p: String in pieces(name): _of[p] = name
	return _of.get(id, "")

## How many pieces of this one you have on.
static func count(name: String) -> int:
	var n := 0
	var p := pieces(name)
	for i in SLOTS.size(): if Game.equip.has(SLOTS[i]) and Game.equip[SLOTS[i]].id == p[i]: n += 1
	return n

## The set that you have all of, or "".
static func on() -> String:
	if not Game.equip.has("body"): return ""
	var m := of(Game.equip.body.id)
	if m == "" or count(m) != SLOTS.size(): return ""
	# Nor does it do anything until all three of them fit.
	return m if SLOTS.all(func(s: String) -> bool: return int(Fit.short(DB.items[Game.equip[s].id])[1]) <= 0) else ""

static func effect(what: String) -> float:
	var m := on()
	return float(ALL[m][1].get(what, 0.0)) if m != "" else 0.0

## Its name is what comes before "hood" or "kettle hat".
static func title(name: String) -> String:
	var t := DB.item_name(pieces(name)[0]).trim_suffix(" kettle hat")
	return t if name + METAL[0] == pieces(name)[0] else t.left(t.rfind(" "))

# ---------------------------------------------------------------- what they do
static func hard() -> float: return 1.0 + effect("hard")
static func aim() -> float: return 1.0 + effect("aim")
static func twice() -> bool: return randf() < effect("twice")
static func spares(what: String) -> bool: return randf() < effect(what)

## What is left of a hit on you.
static func softer(dmg: int) -> int:
	if dmg <= 0: return dmg
	if randf() < effect("dodge"): return 0
	return Combat.lucky(dmg * (1.0 - effect("less")))

## Whoever hit you, and is standing next to you, gets some of it back.
static func burn(dmg: int, from: Npc) -> void:
	var b := Combat.lucky(dmg * effect("burn"))
	if b > 0 and from.dist(Game.player.tile) <= 1 and not from.dead and not from.def.get("spar", false): Combat.land(Game.player, from, b, "melee", true)

static func beaten() -> void: if effect("back") > 0.0: Game.heal(ceili(Game.max_hp() * effect("back")))

static func tick() -> void:
	var every := int(effect("mend"))
	if every > 0 and Game.ticks % every == 0 and Game.hp < Game.max_hp() and not Game.player.dying: Game.heal(1)

## Says so when a set is finished.
static func dressed(slot: String) -> void:
	if slot in SLOTS and on() != "": Game.say("That's the whole %s set. %s" % [title(on()), ALL[on()][0]], Color("#5a3a7a"))
