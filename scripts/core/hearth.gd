class_name Hearth
extends RefCounted
## The town's fire. It burns on what people have been doing, so everything the player does feeds it, and it likes something different better than
## more of the same. As it grows the town makes things, and the player says which. The objects and the people are in scripts/content/hearth.

const QUEST := "keeping"
## Warmth needed for each step of the fire. Every step is one thing the town can make.
const STEPS := [30, 110, 240, 420, 660, 960, 1330, 1780, 2320, 2960, 3700, 4550]
const NAMES := ["Cold ashes", "A spark", "A small fire", "A fair fire", "A good fire", "A very good fire", "A bright fire", "A bold fire", "A roaring fire", "A fire you can see from the farms", "A fire you can see from the hills", "A fire you can see from the sea", "The Great Fire of Hearthmoor"]
## After the last one, every so much more warmth is a present from the town.
const PRESENT := 800.0
const SKIP := ["hitpoints"]

## What the town can make: its name, what it is good for, and what goes into it. They are offered in this order, three at a time.
const MAKE := {
	"table": {"name": "The Long Table", "good": "A good meal once a day. It puts back your health, breath and candlelight.", "needs": {"plank": 8, "food": 10}},
	"lamps": {"name": "Lanterns over the square", "good": "Nobody trips in the dark. Running costs no breath anywhere in town.", "needs": {"bar": 5, "log": 15}},
	"beds": {"name": "Flower beds, and bees", "good": "Pick a bunch once a day: seeds and herbs that suit your Growing.", "needs": {"log": 10, "bone": 12}},
	"oven": {"name": "The town oven", "good": "Nothing burns in it. Nobody knows why, and nobody is going to ask.", "needs": {"bar": 6, "food": 15}},
	"swap": {"name": "The swap shelf", "good": "Leave something, take something, once a day. It tends to come out in your favour.", "needs": {"plank": 12, "bar": 3}},
	"ring": {"name": "The practice ring", "good": "Straw Ned swings heavy blows that do not hurt. Wherever you fight, just in time comes a little sooner.", "needs": {"log": 25, "hide": 8}},
	"band": {"name": "The bandstand", "good": "There is music in the evenings. You keep time better too: the swing of a fight lasts twice as long.", "needs": {"plank": 20, "bar": 8}},
	"tree": {"name": "The wishing tree", "good": "Tie a ribbon once a day. The next great creature you bring down gives up its rare things twice as easily.", "needs": {"bone": 25, "rune": 120}},
	"bench": {"name": "The Old Hands' bench", "good": "The fire's favour names four skills and not three, and there is somebody to ask about them.", "needs": {"plank": 15, "hide": 12}},
	"arch": {"name": "The west gate", "good": "Word gets about. A pedlar calls each day, with something from a long way off.", "needs": {"bar": 15, "rune": 150, "plank": 10}},
	"clock": {"name": "The clock tower", "good": "It is right once a day. You can wait in its porch until whatever hour you like.", "needs": {"bar": 25, "plank": 25, "gem": 3}},
	"hood": {"name": "The great copper hood", "good": "The Hearth gets a roof, and its favour is worth a third more XP and not a quarter.", "needs": {"bar": 40, "rune": 250, "food": 40}}}
## Things that go into a making: what they are called, for one and for many, and what it costs to send for one.
const STUFF := {"log": ["log", "logs", 40], "plank": ["plank", "planks", 160], "bar": ["bar of metal", "bars of metal", 160], "food": ["thing to eat", "things to eat", 60], "bone": ["bone", "bones", 60], "hide": ["hide", "hides", 90], "rune": ["mote", "motes", 14], "gem": ["cut gem", "cut gems", 900]}

static func all() -> Dictionary:
	if not Game.flags.has("hearth"): Game.flags["hearth"] = {"warm": 0.0, "step": 0, "made": [], "site": "", "got": {}, "day": {}, "deeds": 0.0, "date": today(), "last": {}, "favour": [], "until": 0.0, "sat": -1, "once": {}, "news": [], "gifts": 0}
	return Game.flags.hearth

static func today() -> int: return int(Game.clock / Hours.LONG)
static func lit() -> bool: return Quest.done(QUEST)
static func step() -> int: return int(all().step)
static func warmth() -> float: return float(all().warm)
static func title() -> String: return NAMES[clampi(step(), 0, NAMES.size() - 1)]
static func has(id: String) -> bool: return Game.flags.has("hearth") and id in Game.flags.hearth.made
static func in_town(t: Vector2i) -> bool: return t.x >= 44 and t.x < 82 and t.y >= 44 and t.y < 82
static func beside() -> bool: return Game.player != null and Game.player.tile.x in range(50, 76) and Game.player.tile.y in range(50, 74)

# ---------------------------------------------------------------- what feeds it
static func _new_day(h: Dictionary) -> void:
	if int(h.date) == today(): return
	h.date = today()
	h.day = {}
	h.deeds = 0.0
	h.news = []

## Called for everything that teaches somebody something. The first of a kind counts for most, and it is less and less impressed.
static func fed(skill: String) -> void:
	if skill in SKIP or Game.clock <= 0.0 and Game.player == null: return
	var h := all()
	_new_day(h)
	var n := int(h.day.get(skill, 0))
	h.day[skill] = n + 1
	h.last[skill] = Game.clock
	# Until it is lit, it keeps count for as long as it takes.
	if not lit():
		if not h.has("ever"): h["ever"] = h.day.duplicate()
		else: h.ever[skill] = int(h.ever.get(skill, 0)) + 1
	if lit(): warm(1.0 / (1.0 + n / 30.0))

## Larger things: a quest, a great creature, a new level.
static func told(news: String, worth: float) -> void:
	var h := all()
	_new_day(h)
	if news != "" and not news in h.news: h.news.append(news)
	if h.news.size() > 6: h.news.pop_front()
	if lit(): warm(worth)

## A small thing that it liked.
static func pleased(by: float) -> void: if lit(): warm(by)

static func warm(by: float) -> void:
	var h := all()
	h.warm = float(h.warm) + by
	h.deeds = float(h.deeds) + by
	while int(h.step) < STEPS.size() and float(h.warm) >= STEPS[int(h.step)]:
		h.step = int(h.step) + 1
		_grew()
	while int(h.step) >= STEPS.size() and float(h.warm) >= STEPS[-1] + PRESENT * (int(h.gifts) + 1):
		h.gifts = int(h.gifts) + 1
		Game.give("advice_2")
		Game.give("coins", 5000)
		Game.say("The town has left something for you by the fire: a chapter of advice, and 5,000 coins with a ribbon round them.", Color("#7f0000"))

static func _grew() -> void:
	Game.say("The fire in Hearthmoor has grown: %s. The town would like to make something." % title().to_lower(), Color("#7f0000"))
	Sfx.jingle("new_place")
	changed()

## The pack looks after what stands where.
static func changed() -> void:
	var k := Packs.named("hearth")
	if k != null: k.call("dress")

static func next_at() -> float: return float(STEPS[step()]) if step() < STEPS.size() else STEPS[-1] + PRESENT * (int(all().gifts) + 1)
static func last_at() -> float: return 0.0 if step() == 0 else (float(STEPS[step() - 1]) if step() < STEPS.size() else STEPS[-1] + PRESENT * int(all().gifts))

# ---------------------------------------------------------------- making things
static func site() -> String: return all().site
## How many things may be begun.
static func owed() -> int: return maxi(0, step() - all().made.size() - (1 if site() != "" else 0)) if lit() else 0
static func offers() -> Array: return MAKE.keys().filter(func(m: String) -> bool: return not has(m) and site() != m).slice(0, 3)

static func begin(id: String) -> bool:
	if owed() <= 0 or site() != "" or not id in offers(): return false
	all().site = id
	all().got = {}
	Game.say("They have started on it already: %s. It wants %s." % [MAKE[id].name.to_lower() if not MAKE[id].name.begins_with("The ") else "t" + MAKE[id].name.substr(1), wanted()], Color("#7f0000"))
	Sfx.play("smith", 0.6)
	changed()
	return true

static func short(what: String) -> int: return maxi(0, int(MAKE[site()].needs.get(what, 0)) - int(all().got.get(what, 0))) if site() != "" else 0
static func wanted() -> String:
	var l: Array = []
	if site() != "": for s: String in MAKE[site()].needs: if short(s) > 0: l.append("%d %s" % [short(s), STUFF[s][0 if short(s) == 1 else 1]])
	return ", ".join(l)
static func price() -> int:
	var c := 0
	if site() != "": for s: String in MAKE[site()].needs: c += short(s) * int(STUFF[s][2])
	return c

static func is_a(item: String, what: String) -> bool:
	var d: Dictionary = DB.items.get(item, {})
	if d.is_empty() or d.get("untradeable", false): return false
	match what:
		"log": return DB.LOGS.has(item)
		"plank": return item.ends_with("_plank")
		"bar": return item.ends_with("_bar")
		"food": return int(d.get("heal", 0)) > 0
		"bone": return DB.BONES.has(item)
		"hide": return not d.has("equip") and ("hide" in item or "leather" == item or item.ends_with("_pelt"))
		"rune": return item.ends_with("_rune")
		"gem": return item in ["sapphire", "emerald", "ruby", "diamond", "starstone"]
	return false

## Hands over whatever the player is carrying that is wanted, the cheapest first. Returns how many things went.
static func give() -> int:
	if site() == "": return 0
	var gone := 0
	for s: String in MAKE[site()].needs:
		var l: Array = []
		for i in Game.inv: if i != null and is_a(i.id, s) and not i.id in l: l.append(i.id)
		l.sort_custom(func(a: String, b: String) -> bool: return DB.worth(a) < DB.worth(b))
		for id: String in l:
			var n := mini(short(s), Game.count(id))
			if n <= 0: continue
			Game.remove_item(id, n)
			all().got[s] = int(all().got.get(s, 0)) + n
			gone += n
	if gone > 0: Sfx.play("smith", 0.6)
	if wanted() == "": finish()
	return gone

static func pay() -> bool:
	var c := price()
	if site() == "" or c <= 0 or not Game.take("coins", c): return false
	finish()
	return true

static func finish() -> void:
	var h := all()
	var id := site()
	if id == "": return
	h.made.append(id)
	h.site = ""
	h.got = {}
	Game.say("%s: finished. %s" % [MAKE[id].name, MAKE[id].good], Color("#7f0000"))
	Game.note("making", id)
	Sfx.jingle("task_done")
	changed()
	var k := Packs.named("hearth")
	if k != null: k.call("unveil", id)

# ---------------------------------------------------------------- once a day, and the fire's favour
static func used(what: String) -> bool: return int(all().once.get(what, -1)) == today()
static func use(what: String) -> void: all().once[what] = today()

static func favour(skill: String) -> float:
	if not Game.flags.has("hearth"): return 1.0
	var h: Dictionary = Game.flags.hearth
	return (1.33 if "hood" in h.made else 1.25) if skill in h.favour and Game.clock < float(h.until) else 1.0
static func favoured() -> Array: return all().favour if Game.clock < float(all().until) else []

## Sitting down by the fire. It picks the skills that have gone longest without any attention, though never the same ones twice running.
static func sit() -> bool:
	var h := all()
	_new_day(h)
	if not lit() or int(h.sat) == today(): return false
	h.sat = today()
	var l: Array = DB.SKILLS.filter(func(s: String) -> bool: return not s in SKIP and not s in h.favour and Game.lvl(s) < DB.TOP)
	l.shuffle()
	l.sort_custom(func(a: String, b: String) -> bool: return float(h.last.get(a, -1.0)) < float(h.last.get(b, -1.0)))
	h.favour = l.slice(0, 4 if has("bench") else 3)
	h.until = Game.clock + Hours.LONG
	warm(6.0 + mini(h.day.size(), 8) * 2.0)
	Game.note("telling")
	Game.stats_changed.emit()
	return true

## Somebody who has already done a great deal does not start from nothing.
static func start_from() -> float:
	var q := 0
	for id: String in Game.quests: if int(Game.quests[id]) >= 100: q += 1
	return clampf(32.0 + 20.0 * (q - 1) + 0.9 * (Game.total_level() - 45), 32.0, 2400.0)
