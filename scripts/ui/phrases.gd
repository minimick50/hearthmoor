class_name Phrases
extends RefCounted
## What a click will do, said as one sentence beside the mouse: "Draw motes from Thought well". The cards that a right-click opens have the name at
## the top already, so they use Ui.deed. Anything that isn't here is the deed and then the name.

const THINGS := {
	"Admire": "Admire %s", "Audit": "Go through the books at %s", "Bait": "Fish with bait in %s", "Balance-on": "Balance on %s", "Bank": "Leave things at %s", "Bathe": "Bathe in %s", "Best-times": "See the best times on %s",
	"Board": "Take a boat from %s", "Boss-log": "See your record on %s", "Bosses": "See who you've beaten, on %s", "Browse": "Look round %s", "Burn-interest": "Burn interest in %s", "Cage": "Fish with a pot in %s",
	"Carve": "Carve stone at %s", "Cast-line": "Cast a line into %s", "Churn": "Churn butter in %s", "Climb-in": "Climb into %s", "Climb-out": "Climb out by %s", "Collection": "See your keepsakes on %s", "Combine": "Mix motes at %s",
	"Contract": "Take a card from %s", "Cook": "Cook at %s", "Cook-five": "Cook five in %s", "Craft-rune": "Draw motes from %s", "Dangle-line": "Dangle a line in %s", "Dip-net": "Dip a net in %s", "Donations": "See the donations in %s",
	"Doze": "Doze by %s", "Draw-water": "Draw water from %s", "Drink-tea": "Drink tea from %s", "Eat": "Eat from %s", "Enchant": "Enchant something at %s", "Exchange": "Look at %s", "Exit": "Go out by %s", "Fill": "Fill something at %s",
	"Fill-buckets": "Fill buckets from %s", "Fill-can": "Fill the can at %s", "Fire-clay": "Fire clay in %s", "Fly-cast": "Cast a fly on %s", "Follow-lights": "Follow the lights from %s", "Force-lock": "Force the lock of %s",
	"Gaff": "Gaff something in %s", "Go-in": "Go into %s", "Go-out": "Go out by %s", "Grind": "Grind something at %s", "Hand-in": "Hand things in at %s", "Hang-birdhouse": "Hang a birdhouse on %s", "Harpoon": "Fish with a fish spear in %s",
	"Hold-up-canary": "Hold the canary up to %s", "Hold-up-candle": "Hold a candle up to %s", "Jab": "Jab at %s", "Jig": "Jig in %s", "Knit": "Knit at %s", "Knock": "Knock at %s", "Lay-bones": "Lay bones in %s", "Lay-table": "Lay %s",
	"Lay-to-rest": "Lay somebody to rest in %s", "Leave": "Go out by %s", "Leave-something": "Leave something in %s", "Light-candle": "Light a candle at %s", "Light-one": "Light one in %s", "Listen": "Listen to %s",
	"Long-hand": "Move the long hand of %s", "Short-hand": "Move the short hand of %s", "Look-at-the-plans": "Look at %s", "Look-out": "Look out from %s", "Look-up": "Look up at %s", "Lower-anchor": "Lower the anchor into %s",
	"Lure": "Fish with a fly in %s", "Make-tea": "Make tea with %s", "Match": "Match the halves on %s", "Net": "Fish with a net in %s", "Noon-line": "Cast a noon line on %s", "Offer-up": "Leave something on %s", "Open-coffer": "Open %s",
	"Open-lid": "Open %s", "Orders": "See the orders on %s", "Pay-the-door": "Pay the door at %s", "Pay-toll": "Pay the toll at %s", "Pick-dates": "Pick dates from %s", "Pick-lock": "Pick the lock of %s", "Port-tasks": "See the errands on %s",
	"Post-items": "Post things in %s", "Pour": "Pour glass on %s", "Pour-in-the-five": "Pour the five into %s", "Pour-into-five": "Pour into the five from %s", "Pour-into-three": "Pour into the three from %s", "Present-fly": "Offer a fly to %s",
	"Rake-salt": "Rake salt from %s", "Read-camel": "Read the camel on %s", "Read-clock": "Read %s", "Read-labels": "Read the labels on %s", "Read-marker": "Read the marker on %s", "Read-names": "Read the names on %s",
	"Read-note": "Read the note on %s", "Read-scratches": "Read the scratches on %s", "Rest": "Rest on %s", "Saw": "Saw logs at %s", "Scrape-boots": "Scrape your boots on %s", "Shape": "Shape wood on %s", "Sit": "Sit on %s", "Sit-down": "Sit down on %s",
	"Slide": "Slide down %s", "Smelt": "Smelt at %s", "Smith": "Work metal at %s", "Smoke-fish": "Smoke fish on %s", "Spear": "Spear something in %s", "Spend-seals": "Spend seals at %s", "Spend-stamps": "Spend stamps at %s", "Spin": "Spin at %s",
	"Start-race": "Start the race at %s", "Step-up": "Step up to %s", "Swap": "Swap something on %s", "Swap-candles": "Swap candles in %s", "Take-a-number": "Take a number from %s", "Take-cutting": "Take a cutting from %s",
	"Take-egg": "Take an egg from %s", "Take-honey": "Take honey from %s", "Take-wax": "Take wax from %s", "Tan": "Tan hides on %s", "Throw-clay": "Throw a pot on %s", "Tie-a-flag": "Tie a flag to %s", "Tie-a-ribbon": "Tie a ribbon to %s", "Track": "Follow %s",
	"Trade": "Buy something at %s", "Trap-eels": "Set a trap for eels in %s", "Travel": "Travel by %s", "Troll": "Trail a line through %s", "Try-door": "Try the door in %s", "Turn-dials": "Turn the dials of %s", "Turn-pipes": "Turn the pipes on %s",
	"Turn-wheel": "Turn the wheel of %s", "Use-mirrors": "Use the mirrors of %s", "Wait": "Wait by %s", "Warm-hands": "Warm your hands at %s", "Wash": "Wash something in %s", "Weave": "Weave at %s", "Weigh": "Weigh something on %s"}
## The ones that need words of their own.
const ONES := {"Eat|The Long Table": "Sit down to eat at %s", "Fill|Compost bin": "Fill %s", "Burn|Lime kiln": "Burn lime in %s", "Cook|Brenna Clinker": "Cook with %s", "Sail|Ship's bell": "Ring %s and set sail", "Ride|Caravan post": "Ride from %s", "Pick|Coconut palm": "Pick something from %s",
	"Pick|Black apple tree": "Pick something from %s", "Pick|Knucklefruit tree": "Pick something from %s"}
const PEOPLE := {
	"Talk-to": "Talk to %s", "Trade": "Buy something from %s", "Bank": "Leave things with %s", "Exchange": "Buy and sell with %s", "Assignment": "Ask %s for a job", "Pickpocket": "Pick the pocket of %s", "Best-times": "Ask %s for the best times",
	"Big-ones": "Ask %s about the Big Ones", "Cape": "Ask %s about a cape", "Cook": "Cook with %s", "Dolly": "Ask %s about Dolly", "Drill": "Drill with %s", "Duel": "Duel with %s", "Dungeons": "Ask %s about dungeons", "Go-in": "Ask %s to let you in",
	"I-spy": "Play I spy with %s", "Jar": "Put %s in a jar", "Job": "Ask %s for work", "Look-up": "Look up %s in the monster book", "Orders": "Ask %s for an order", "Race": "Ask %s about racing", "Ropes": "Ask %s for a rope", "Sail": "Sail with %s",
	"Shipyard": "Ask %s about boats", "Spar": "Spar with %s", "Spend-rosettes": "Spend rosettes with %s", "Swap-tokens": "Swap tokens with %s", "Team up": "Team up with %s", "Travel": "Travel with %s", "Give": "Give something to %s", "Give-in": "Give in to %s", "Catch-up": "Catch up with %s", "Add friend": "Make friends with %s", "Remove friend": "Stop being friends with %s"}
const ANY := {"Examine": "Look closely at %s"}
## Things in the satchel, on the shelves and in the pages.
const KEPT := {"Drink": "Have a sip of %s", "Value": "Ask the price of %s"}

## The sentence for one entry of a menu, with %s where the name goes.
static func of(a: Dictionary) -> String:
	var v: String = a.verb
	if v.ends_with("->"):
		v = v.trim_suffix("->").strip_edges()
		var at: String = {"Use": "on", "Cast": "at"}.get(v.get_slice(" ", 0), "to")
		return "%s %s %%s" % [v if not v.begins_with("Use ") else "Use the " + v.substr(4).to_lower(), at]
	if ANY.has(v): return ANY[v]
	match a.get("who", ""):
		"person": if PEOPLE.has(v): return PEOPLE[v]
		"thing":
			var one := "%s|%s" % [v, a.get("target", "")]
			if ONES.has(one): return ONES[one]
			if THINGS.has(v): return THINGS[v]
		_: if KEPT.has(v): return KEPT[v]
	return Ui.deed(v) + " %s"

## How dangerous somebody is only matters to a fight.
static func named(a: Dictionary) -> String: return a.plain if a.has("plain") and a.verb != "Attack" else a.get("target", "")
