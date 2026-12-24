class_name Sets
extends RefCounted
## A kettle hat, a hearthplate and stovepipes in the same metal make a set, and a set does something extra. It does it all the time, wherever you are.
## What is in your hands does not matter, so any weapon goes with any set. Nothing here may ever go by the hour or the weather.

const PARTS := {"head": "helm", "body": "platebody", "legs": "platelegs"}
## metal: [what it does, {effect: how much}]. The effects:
##   mend    a Heart comes back every so many ticks          back    beating something gives back this part of your Heart
##   less    hits on you are this much lighter               spells  so are spells
##   dodge   the chance that a hit on you misses             burn    whoever hits you up close gets this much of it back
##   hard    you hit this much harder                        twice   the chance that a blow of yours lands twice
##   coins   this many more of them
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
	"kingdom": ["You hit 10% harder, and 1 hit in 10 misses you.", {"hard": 0.10, "dodge": 0.10}]}

## The metal that a piece belongs to, or "" if it is not a piece of a set.
static func of(id: String) -> String:
	for p: String in PARTS.values(): if id.ends_with("_" + p) and ALL.has(id.trim_suffix("_" + p)): return id.trim_suffix("_" + p)
	return ""

## How many pieces of this one you have on.
static func count(metal: String) -> int:
	var n := 0
	for s: String in PARTS: if Game.equip.has(s) and Game.equip[s].id == metal + "_" + PARTS[s]: n += 1
	return n

## The set that you have all of, or "".
static func on() -> String:
	if not Game.equip.has("body"): return ""
	var m := of(Game.equip.body.id)
	return m if m != "" and count(m) == PARTS.size() else ""

static func effect(what: String) -> float:
	var m := on()
	return float(ALL[m][1].get(what, 0.0)) if m != "" else 0.0

static func title(metal: String) -> String: return DB.item_name(metal + "_helm").replace(" kettle hat", "")

# ---------------------------------------------------------------- what they do
static func hard() -> float: return 1.0 + effect("hard")
static func twice() -> bool: return randf() < effect("twice")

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
	if PARTS.has(slot) and on() != "": Game.say("That's the whole %s set. %s" % [title(on()), ALL[on()][0]], Color("#5a3a7a"))
