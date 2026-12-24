class_name Metals
extends RefCounted
## What things are made of. A better metal is better, but each of them has something of its own as well, and three of them keep hours.

## metal: [what is said about it, whether that goes for armour too]
const OF := {
	"bronze": ["It rings. One blow in eight puts them off their next one.", false],
	"iron": ["Cold iron. Whatever ought to be dead, or never was alive, can't stand it.", false],
	"steel": ["It keeps its edge. A blow that lands is never a light one.", false],
	"cobalt": ["Made at dusk. It's at its best at dusk and at dawn.", true],
	"verdite": ["Made at night. It's at its best after dark, and under the ground.", true],
	"sunsteel": ["Made by daylight. It's at its best out of doors, by day.", true],
	"hoarsteel": ["It's never once been warm. It's at its best in the snow.", true],
	"bellmetal": ["It rings. One blow in five puts them off their next one.", false],
	"gloam": ["Made in the gloaming. It's at its best from dusk until dawn, and under the ground.", true]}
const BEST := {"cobalt": 1.20, "verdite": 1.17, "sunsteel": 1.05, "hoarsteel": 1.10, "gloam": 1.10}
const RINGS := {"bronze": 8, "bellmetal": 5}
const COLD := 1.25
## Whoever cold iron works on.
const UNEASY := ["skeleton", "acolyte", "shade", "golem", "hollow_king", "husk", "husk_out", "pot_gardener", "snowling", "dust_sheet", "gargoyle", "slump", "draught", "lodger", "sitting_tenant", "debt_wraith", "c_wraith", "tallow_golem", "candle_wraith", "rimeling",
	"ghoul", "bone_hound", "hollow_guard", "choir_acolyte", "choir_guard", "n13_sheet", "n13_chair", "n13_left", "n13_right", "n13_lady", "kettle_sprite", "dust_devil", "clay_servant", "waiting_courtier", "clay_captain", "queue_servant", "kings_temper",
	"glass_wraith", "glass_mirrorling", "paper_imp", "marsh_light", "drowned", "ringer", "maud_ringer", "wh_thing"]

## The metal in something's name, or "".
static func of(id: String) -> String:
	for w: String in id.split("_"): if OF.has(w): return w
	return ""

## What is doing the hitting: what is in your hand, or the arrow.
static func striking() -> String:
	if Game.weapon().has("range") and not Game.weapon().get("thrown", false): return of(Game.equip.ammo.id) if Game.equip.has("ammo") else ""
	return of(Game.equip.weapon.id) if Game.equip.has("weapon") else ""

static func under() -> bool: return Game.player != null and Game.player.tile.y >= MapData.SURFACE_H
static func gloaming() -> bool: return Hours.dawn() or Hours.real() >= 0.54 and Hours.real() < 0.70

## Is it this one's time of day?
static func awake(metal: String) -> bool:
	match metal:
		"cobalt": return gloaming() and not under()
		"verdite": return under() or Hours.night()
		"sunsteel": return not under() and Hours.real() >= 0.07 and Hours.real() < 0.58
		"hoarsteel": return Game.world != null and (Game.world.climate == "snow" or Weather.now() == "snow")
		"gloam": return under() or gloaming() or Hours.night()
	return false

## How much heavier and surer a blow is, for what it is made of and what it is aimed at.
static func more(n: Npc) -> float:
	var m := striking()
	if m == "iron" and n.id in UNEASY: return COLD
	return float(BEST[m]) if BEST.has(m) and awake(m) else 1.0

## The lightest that a blow can be, as a part of the heaviest.
static func least() -> float: return maxf(0.2 if striking() == "steel" else 0.0, 0.34 if Game.weapon().get("model", "") == "cleaver" else 0.0)

## It rings, and whoever was hit forgets what it was doing.
static func ring(n: Npc) -> void:
	var m := striking()
	if not RINGS.has(m) or randi() % int(RINGS[m]) != 0: return
	n.attack_cd += 1 if n.def.get("boss", false) else 3
	Game.hud.overlay.shout(n, ["Dong!", "Ding!", "Bong!"].pick_random(), Color("#ffd98a"))
	Sfx.play("bell", 0.35)

## Three parts in a hundred for each piece that is having its hour.
static func guard() -> float:
	var g := 1.0
	for s: String in ["head", "body", "legs", "shield", "feet"]: if Game.equip.has(s) and BEST.has(of(Game.equip[s].id)) and awake(of(Game.equip[s].id)): g += 0.03
	return g

## What to say about a thing, or "".
static func about(id: String) -> String:
	var it: Dictionary = DB.items.get(id, {})
	var m := of(id)
	if m == "" or not it.has("equip") or it.equip.slot != "weapon" and it.equip.slot != "ammo" and not OF[m][1]: return ""
	return OF[m][0]

static var _was := false
static func tick() -> void:
	if Game.ticks % 5 != 0: return
	var is_now := BEST.has(striking()) and awake(striking())
	if is_now and not _was and not Game.aboard: Game.say("%s wakes up. This is its time of day." % (DB.item_name(Game.equip.weapon.id) if not Game.weapon().has("range") or Game.weapon().get("thrown", false) else DB.item_name(Game.equip.ammo.id)), Color("#5a3a7a")); Game.stats_changed.emit()
	elif _was and not is_now: Game.stats_changed.emit()
	_was = is_now
