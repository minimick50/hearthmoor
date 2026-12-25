class_name Pack
extends RefCounted
## A piece of the game that plugs in by itself: its land, people, monsters, items, shops, quests and conversations.
## To add one, copy a file in scripts/content, change it, and add it to Packs.LIST. Every function here is optional.

## A short name. If data/items_<id>.json exists, its items are added to the game.
var id := ""

## Rows to add to the tables in DB, for example {"NPCS": {...}, "LOOKS": {...}, "SHOPS": {...}, "QUESTS": {...}, "OBJECTS": {...}}.
## Tables that are lists, such as SPELLS, are added to the end.
func tables() -> Dictionary: return {}

## Call DB.recipe(...) for each thing the player can make.
func recipes() -> void: pass

## Puts the land on the map. Take a piece with m.plot(...) and work in its own coordinates.
func build(_m: MapData) -> void: pass
## The same, after every pack has built its land. For things that stand in somebody else's.
func build_late(_m: MapData) -> void: pass
## The last of all, after everything has been scattered. A small thing that's added to a place that's already there goes here:
## anything put in earlier uses up luck, and then every bush and boulder in the world after it stands somewhere else.
func build_last(_m: MapData) -> void: pass

## Map tiles the player can get to in a way the map does not show, such as the far end of a ferry run by a person. Used by the tests.
func arrivals() -> Array[Vector2i]: return []

## Items the player gets from people and quests in this pack, not from a table. Used by the tests.
func gifts() -> Array: return []

## A conversation. Return true if this pack handled it. Use await t.npc("..."), await t.me("...") and await t.ask([...]).
func talk(_t: Talk, _who: String, _opt: String) -> bool: return false

## An option on an object, a person or an item. Return true if this pack handled it.
func act(_o: WorldObject, _opt: String) -> bool: return false
func npc_act(_n: Npc, _opt: String) -> bool: return false
## The same for anything the player clicks while sailing their own boat.
func sea_act(_e: Entity, _opt: String) -> bool: return false
func item_act(_item: String, _slot: int, _opt: String) -> bool: return false
## Extra options for an item in the bag, listed before "Use".
func item_options(_item: String) -> Array: return []
## An item from the bag used on something in the world, or on another item.
func use_on(_e: Entity, _item: String, _slot: int) -> bool: return false
func use_items(_a: String, _b: String, _slot_a: int, _slot_b: int) -> bool: return false

## Things that happen: a kill, a new area, a game that starts or loads, and every game tick.
func killed(_n: Npc) -> void: pass
## Anything the player does. See Game.note for the kinds.
func noted(_kind: String, _what: String, _n: int) -> void: pass
## Something was looked at closely: npc, object or item, and which one.
func looked(_kind: String, _what: String) -> void: pass
func entered(_area: String) -> void: pass
## The player has run out of Hitpoints. Return true if this pack picks them up again, so that nothing is lost.
func rescued() -> bool: return false
func started() -> void: pass
## Something that the same pack in a friend's game has said, with Company.tell. v is four whole numbers.
func heard(_f: Friend, _what: String, _v: Array) -> void: pass
func tick() -> void: pass

## Lines for Gaffer Bly in Hearthmoor, who always talks about the newest thing the player has done: [[quest id, "what he says"], ...].
func gaffer() -> Array: return []

## Pictures of this pack: godot --path . -- --shots <folder> pack:<id>. t is the node in tests/screenshots.gd:
## t.go(x, z, yaw, pitch, zoom) looks at a map tile, and await t.snap("name", seconds) takes the picture.
func shots(_t: Node) -> void: pass

## Checks for this pack. t is the node in tests/run_tests.gd. Play every quest from start to finish here.
func test(_t: Node) -> void: pass
