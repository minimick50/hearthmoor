class_name Count
extends RefCounted
## How many there are of something, said the way that anybody would say it: "12 jumper hens", "3 wolves", "a pot of honey", "40 coal".

## These are the same for one and for many.
const SAME := ["trout", "herring", "pike", "carp", "perch", "copperside", "sturgeon", "squid", "sheep", "ibex", "coal", "ore", "wheat", "flax", "wool", "charcoal", "silk", "honey", "salt", "kelp", "sand", "clay", "bread", "beef",
	"dust", "spit", "hair", "motestone", "milk", "water", "stout", "leather", "ivy", "frost", "dirt", "ash", "butter", "sugar", "flour", "compost", "thread", "ichor", "venom", "spice", "velvet", "bristle", "amber", "limestone",
	"hoarstone", "spidersilk", "heartvine", "glass", "mossleaf", "bitterwort", "silverthyme", "emberroot", "dreamcap", "frostbloom", "moonfern", "incense", "syrup", "sap", "hops", "shortbread", "stew", "curry", "coffee", "cocoa", "kindling",
	"tallow", "fat", "beeswax", "mortar", "duskweave", "wolfhide", "drakehide", "skinkhide", "cardamom", "cheese", "thistledown", "food", "dough", "needlenose"]
## Animals can be counted. What is on a plate cannot.
const MEAT := ["raw", "cooked", "roast", "wild"]
const ODD := {"lens": "lenses", "wolf": "wolves", "leaf": "leaves", "loaf": "loaves", "knife": "knives", "staff": "staves", "tooth": "teeth", "mouse": "mice", "man": "men", "foot": "feet", "child": "children", "goose": "geese", "lich": "liches", "lynx": "lynxes", "potato": "potatoes", "scarf": "scarves", "half": "halves", "thief": "thieves", "matriarch": "matriarchs"}
## A name that begins with one of these is somebody's, and keeps its capital letter.
const PEOPLE := ["Pim", "Marla", "Garrick", "Tilda", "Winifred", "Edmund", "Grizelda", "Rhea", "Fenn", "Nan", "Gran", "Mr.", "Ma", "Dame", "Jack", "Ninefingers", "Pike", "Little", "Old", "Miss", "Grandfather", "Grandmother", "Captain", "Jarl", "Auntie", "Big", "Red", "One-Boot", "Sergeant", "Oriel", "His"]
## What comes before one of these is what there are many of: pots of honey, letters with a black seal.
const JOINS := [", ", " of ", " with ", " in ", " for ", " from ", " (", " that ", " at ", " to ", " marked ", " labelled "]

static func plural(name: String) -> String:
	if name.begins_with("a ") or name.begins_with("A "): return plural(name.substr(2))
	if name.begins_with("\""): return "copies of " + name
	for j: String in JOINS:
		var at := name.find(j)
		if at > 0: return plural(name.substr(0, at)) + name.substr(at)
	var cut := maxi(name.rfind(" "), name.rfind("-")) + 1
	var w := name.substr(cut)
	var low := w.to_lower()
	var out := w + "s"
	if name.get_slice(" ", 0).to_lower() in MEAT and low in ["boar", "hare", "chicken", "beef"]: out = w
	elif low in SAME or low.ends_with("fish") or low.ends_with("fin") or (low.ends_with("s") and not low.ends_with("ss") and not ODD.has(low)): out = w
	elif ODD.has(low): out = String(ODD[low]) if w == low else String(ODD[low]).capitalize()
	elif low.ends_with("man"): out = w.left(-2) + "en"
	elif low.ends_with("ss") or low.ends_with("x") or low.ends_with("ch") or low.ends_with("sh"): out = w + "es"
	elif low.ends_with("y") and low.length() > 2 and not low[-2] in "aeiou": out = w.left(-1) + "ies"
	return name.substr(0, cut) + out

## True if there can only be some of it, or if it is already more than one.
static func mass(name: String) -> bool: return plural(name) == name

static func many(n: int, name: String) -> String:
	if n == 1: return name if mass(name) or name.get_slice(" ", 0).to_lower() in ["the", "a", "half"] or name.left(1) != name.left(1).to_lower() or name.begins_with("\"") else ("an " if name.left(1).to_lower() in "aeiou" else "a ") + name
	return "%s %s" % [Ui.commas(n), plural(name)]

## A name as it stands in the middle of a sentence: "oak logs", but "Rhea's kettle hat".
static func low(name: String) -> String:
	var first := name.get_slice(" ", 0)
	var next := name.get_slice(" ", 1) if " " in name else ""
	# "Red Nan" and "Old Jack" are people. "Red finch" and "old boot" are not.
	if first in ["Red", "Big", "Old", "Little"] and next.left(1) == next.left(1).to_lower(): return name.left(1).to_lower() + name.substr(1)
	if first.trim_suffix("'s").trim_suffix("'") in PEOPLE: return name
	return name.left(1).to_lower() + name.substr(1)
static func thing(id: String) -> String: return DB.item_name(id) if id.begins_with("pet_") else low(DB.item_name(id))
static func beast(id: String) -> String: return low(String(DB.NPCS[id].name))

## The same for a thing, by its id.
static func items(id: String, n: int) -> String: return many(n, thing(id))
static func beasts(id: String, n: int) -> String: return many(n, beast(id))
