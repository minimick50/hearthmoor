class_name Packs
extends RefCounted
## All content packs, and the places where the rest of the game asks them for something.

const LIST: Array[Script] = [preload("res://scripts/content/finale/finale.gd"), preload("res://scripts/content/thing/thing.gd"), preload("res://scripts/content/loose/loose.gd"), preload("res://scripts/content/vale/vale.gd"), preload("res://scripts/content/tallowgate/tallowgate.gd"), preload("res://scripts/content/fen/fen.gd"), preload("res://scripts/content/north/north.gd"), preload("res://scripts/content/kettle/kettle.gd"), preload("res://scripts/content/glass/glass.gd"), preload("res://scripts/content/sands/sands.gd"), preload("res://scripts/content/jungle/jungle.gd"), preload("res://scripts/content/seas/seas.gd"), preload("res://scripts/content/peaks/peaks.gd"), preload("res://scripts/content/ocean/ocean.gd"), preload("res://scripts/content/mastery/mastery.gd"), preload("res://scripts/content/stair/stair.gd"), preload("res://scripts/content/contracts/contracts.gd"), preload("res://scripts/content/tales/tales.gd"), preload("res://scripts/content/delves/delves.gd"), preload("res://scripts/content/trades/trades.gd"), preload("res://scripts/content/laurels/laurels.gd"), preload("res://scripts/content/frost/frost.gd"), preload("res://scripts/content/beasts/beasts.gd"), preload("res://scripts/content/giants/giants.gd"), preload("res://scripts/content/night/night.gd"), preload("res://scripts/content/hedge/hedge.gd"), preload("res://scripts/content/viaduct/viaduct.gd"), preload("res://scripts/content/embers/embers.gd"), preload("res://scripts/content/hearth/hearth.gd"), preload("res://scripts/content/moths/moths.gd"), preload("res://scripts/content/extras/extras.gd"), preload("res://scripts/content/runaway/runaway.gd"), preload("res://scripts/content/corners/corners.gd"), preload("res://scripts/content/notice/notice.gd")]

static var all: Array[Pack] = []

static func load_all() -> void:
	if not all.is_empty(): return
	for s: Script in LIST: all.append(s.new())

## One pack by its id, or null.
static func named(id: String) -> Pack:
	for p in all: if p.id == id: return p
	return null

static func act(o: WorldObject, opt: String) -> bool:
	for p in all: if p.act(o, opt): return true
	return false

static func sea_act(e: Entity, opt: String) -> bool:
	for p in all: if p.sea_act(e, opt): return true
	return false
static func npc_act(n: Npc, opt: String) -> bool:
	for p in all: if p.npc_act(n, opt): return true
	return false

static func item_act(item: String, slot: int, opt: String) -> bool:
	for p in all: if p.item_act(item, slot, opt): return true
	return false

static func item_options(item: String) -> Array:
	var out: Array = []
	for p in all: out.append_array(p.item_options(item))
	return out

static func use_on(e: Entity, item: String, slot: int) -> bool:
	for p in all: if p.use_on(e, item, slot): return true
	return false

static func use_items(a: String, b: String, slot_a: int, slot_b: int) -> bool:
	for p in all: if p.use_items(a, b, slot_a, slot_b) or p.use_items(b, a, slot_b, slot_a): return true
	return false

static func talk(t: Talk, who: String, opt: String) -> bool:
	for p in all: if await p.talk(t, who, opt): return true
	return false

static func killed(n: Npc) -> void: for p in all: p.killed(n)
static func noted(kind: String, what: String, n: int) -> void: for p in all: p.noted(kind, what, n)
static func looked(kind: String, what: String) -> void:
	Field.looked(kind, what)
	for p in all: p.looked(kind, what)
static func rescued() -> bool:
	for p in all: if p.rescued(): return true
	return false

static func entered(area: String) -> void: for p in all: p.entered(area)
static func started() -> void: for p in all: p.started()
static func tick() -> void: for p in all: p.tick()
