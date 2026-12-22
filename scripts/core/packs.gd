class_name Packs
extends RefCounted
## All content packs, and the places where the rest of the game asks them for something.

const LIST: Array[Script] = [preload("res://scripts/content/vale/vale.gd"), preload("res://scripts/content/tallowgate/tallowgate.gd"), preload("res://scripts/content/fen/fen.gd"), preload("res://scripts/content/extras/extras.gd")]

static var all: Array[Pack] = []

static func load_all() -> void:
	if not all.is_empty(): return
	for s: Script in LIST: all.append(s.new())

static func act(o: WorldObject, opt: String) -> bool:
	for p in all: if p.act(o, opt): return true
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
static func rescued() -> bool:
	for p in all: if p.rescued(): return true
	return false

static func entered(area: String) -> void: for p in all: p.entered(area)
static func started() -> void: for p in all: p.started()
static func tick() -> void: for p in all: p.tick()
