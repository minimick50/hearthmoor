class_name Favours
extends RefCounted
## Anybody whose quest you've finished owes you a favour, and means it. Once a day (the Hearth's day) you can ask, and they do whatever they'd be good at.
## Whoever you've helped more, or with something harder, does more: see `worth`.

## Who else the same person is, before or after their quest.
const ALSO := {"reeve_shop": "reeve_out", "hesper": "hesper_frog", "wilf_town": "wilf_road", "glass_eamon": "glass_eamon_gate", "lorn_home": "lorn", "tl_perkin_down": "tl_perkin"}
## Mr. Quill goes away when he's had his letter. The Reeve is the one who's grateful for it.
const FOR := {"quill_bench": "reeve_out"}
## giver: [what you say, what they say, [[what they give, how many], ...], what else it does, the skill that decides which]
## With a skill, only the last thing on the list that the player is ready for is given: [level, item, how many].
## What else: "mend" fills Health, "candle" lights the Vows candle, "breath" gives you your breath back, and a skill and a number lift it for a while.
const WHAT := {
	"baker": ["Is there anything going spare?", "There's always one that comes out funny. It's the same inside. Take it, before I put icing on it.", [[1, "bread", 4], [15, "apple_pie", 2], [30, "cake", 3], [50, "honey_cake", 3], [70, "cherry_cake", 3]], [], "cooking"],
	"trader": ["Could you put something by for me?", "It's in the book. I've put it under breakages.", [["feather", 40], ["nails", 25], ["vial_water", 5]], []],
	"priest": ["Would you put in a word for me?", "I've put in several. Sit down a minute. You look as if you've been running.", [], ["mend", "candle"]],
	"bettany": ["Is there anything on your side of the line?", "These were somebody's. Then they were his. Now they're on my doorstep, so they're yours.", [["bond_rune", 12]], []],
	"reeve_out": ["Could the town help out?", "I've signed something. I'm not sure what it was. It says to give you this.", [["coins", 1200]], []],
	"ha_wilf": ["Got anything for the fire?", "I'm only supposed to put things IN. But it was you that lit it, so I'll look the other way.", [[1, "oak_logs", 8], [30, "willow_logs", 8], [45, "maple_logs", 8], [60, "yew_logs", 6], [75, "elder_logs", 5]], [], "firemaking"],
	"adelaide": ["What have you found in the walls?", "One finds all sorts, when one can put one's arm through. This was behind the skirting. I believe it was the skirting.", [[1, "oak_plank", 5], [45, "maple_plank", 4], [60, "yew_plank", 4], [75, "elder_plank", 3]], [], "construction"],
	"slayer_master": ["Is there anything I'm doing wrong?", "You drop your left. Hold still. ...There. That'll do you for a while, if you don't think about it.", [], ["attack", 5, "strength", 5, "defence", 5]],
	"tam": ["What have you been casting?", "Little ones. They don't ring. I checked each of them twice, from the next room.", [[1, "bronze_bar", 6], [15, "iron_bar", 6], [30, "steel_bar", 5], [50, "cobalt_bar", 3], [70, "verdite_bar", 2]], [], "smithing"],
	"pip": ["What's in your pockets, Pip?", "Nothing. ...All right, this. It isn't stolen. It's just early.", [["tr_box_1", 1]], []],
	"gardener": ["Any seeds going?", "I always order too many, dear. Put them next to somebody nice.", [[1, "potato_seed", 6], [10, "mossleaf_seed", 4], [20, "silverthyme_seed", 3], [35, "emberroot_seed", 3], [45, "dreamcap_seed", 2], [58, "frostbloom_seed", 2]], [], "farming"],
	"wizard": ["Have you got any motes you're not using?", "They've been in the cupboard. They're probably fine. If they hum, hum back.", [[1, "mind_rune", 40], [20, "chaos_rune", 25], [45, "nature_rune", 20], [60, "law_rune", 15], [75, "death_rune", 15]], [], "magic"],
	"fisher": ["Did you catch anything?", "This one. He put up a fight. I let him think he'd won.", [[1, "herring", 4], [30, "salmon", 4], [50, "swordfish", 3], [75, "shark", 2]], [], "fishing"],
	"guide": ["Could you see me on my way?", "That's what I'm for. Good boots, that's the secret. And leaving.", [["energy_potion_3", 1]], ["breath"]],
	"jory": ["Are there any lamps left over?", "Lamps, no. But the wick men sent these by mistake, and I'm not allowed them near the wax.", [[1, "tr_popper", 4], [40, "tr_fizzer", 3], [60, "tr_comet", 2], [80, "tr_cathedral", 1]], [], "firemaking"],
	"moll": ["What do the rats say?", "They say ta. They found this in the drains, and they've washed it. Mostly.", [[1, "uncut_sapphire", 1], [40, "uncut_emerald", 1], [65, "uncut_ruby", 1], [85, "uncut_diamond", 1]], [], "crafting"],
	"crumb": ["Is there anything left over?", "Nothing is ever left over. Some of it is merely waiting.", [[1, "pickett_pie", 3], [35, "honey_cake", 3], [60, "royal_tagine", 2], [80, "captains_curry", 3]], [], "cooking"],
	"thackle": ["What have you been making?", "Eleven hundred notches, that stick had. I thought I'd see what else a knife can do. It passes the time, now that I've got some.", [[1, "bronze_arrow", 60], [15, "iron_arrow", 50], [30, "steel_arrow", 40], [50, "cobalt_arrow", 30], [70, "verdite_arrow", 25]], [], "ranged"],
	"harriet": ["Has anything fallen into your sleeve?", "Things do. Hold yours open. ...There. Now it's fallen into yours.", [[1, "tr_box_1", 1], [40, "tr_box_2", 1], [75, "tr_box_3", 1]], [], "thieving"],
	"corwin": ["Corwin?", "(He nods, and puts something in your hand. It's warm. He's been holding it since you came round the bend.)", [["eel", 3]], []],
	"hesper_frog": ["Is there anything in the red jar?", "Never the red jar. This is out of the green one. If you turn into something, it wears off by supper.", [[1, "attack_potion_3", 1], [25, "strength_potion_3", 1], [40, "prayer_potion_3", 1], [65, "greater_strength_potion_3", 1], [85, "greater_battle_potion_3", 1]], [], "herblore"],
	"sedge": ["Has Maud been ringing?", "She hums, when it's damp. It's always damp. She says to give you these, and to wipe your feet.", [["water_rune", 60], ["tr_mist_rune", 20]], []],
	"banker": ["Has anybody not come back for something?", "Sixty years, one of them. After sixty years it's only polite to let it out.", [[1, "tr_box_1", 1], [50, "tr_box_2", 1]], [], "noticing"],
	"nettie": ["Is there any charcoal?", "Is there any charcoal. Look at me.", [["charcoal", 15]], []],
	"wendel": ["How's the oak?", "He's come round. He says you can have these. They were only falling off.", [[1, "tr_acorn", 2], [30, "tr_willow_seed", 1], [45, "tr_maple_seed", 1], [60, "tr_yew_seed", 1], [75, "tr_elder_seed", 1]], [], "farming"],
	"tilda": ["Did anything come up today?", "Ore. It's a mine. I've written it down as gravel, so mind how you carry it.", [[1, "iron_ore", 12], [30, "coal", 20], [40, "gold_ore", 8], [55, "cobalt_ore", 6], [70, "verdite_ore", 4], [85, "sunsteel_ore", 2]], [], "mining"],
	"colm": ["Quietly, then. Is there anything?", "Mind the ribbon. It's evidence.", [["silk", 6]], []],
	"grumbold": ["What's cooking?", "GRUMBOLD MAKE TOO MUCH. GRUMBOLD ALWAYS MAKE TOO MUCH. SMALL PERSON EAT, THEN BE LESS SMALL.", [["mountain_stew", 3]], ["strength", 6]],
	"wilf_road": ["How's the pressure?", "Low! It's wonderful. Have a towel. Well, it isn't a towel. I've run out of towels. It's what was under them.", [["tr_steam_rune", 30]], []],
	"nib": ["What's that ticking?", "Only me. I'm early. Here, these were left over. There's always some left over. I try not to think what from.", [["nails", 40], ["bellmetal_bar", 1]], []],
	"gerda": ["Have you any heat to spare?", "I've got nothing else. Hold out your hands. No, further away than that.", [["fire_rune", 80]], ["smithing", 5]],
	"glass_eamon_gate": ["Is it safe to ask?", "Nothing's safe. But it's wrapped. I've wrapped the wrapping, too.", [["glass_orb", 2]], []],
	"glass_moth": ["Have you got a light?", "I've several. These have been asking after you.", [["star_rune", 12]], []],
	"glass_helper": ["Morning, Dorrit.", "Morning! I said it first, you know. The first time. I made these, in case you said it back.", [["flapjack", 4]], ["breath"]],
	"dosh": ["Is there any supper?", "There was always supper. What there wasn't was anybody. Do sit. Or stand, and take it with you.", [["royal_tagine", 2]], []],
	"regent": ["Would the city oblige?", "The city would. The city has been very dull since you left. Somebody find a purse.", [["coins", 2000], ["dates", 6]], []],
	"sprake": ["Have you found anything?", "Sand. And under the sand, this. And under this, more sand. I've never been so happy.", [["teaspoon", 1], ["gold_ore", 6]], []],
	"blunt": ["Where would you go next?", "Anywhere that I've only nearly been. Take my second-best climbing draught. The best one's gone. I was nearly there.", [["climbing_potion_3", 1]], ["breath"]],
	"orme": ["Would you read me something?", "It says \"Do not read this\". They all say that. It's how you can tell which ones are good.", [[1, "advice_1", 1], [70, "advice_2", 1]], [], "noticing"],
	"perch": ["Has anything dropped off the tree?", "Nothing drops, up here. It gets thrown.", [["knucklefruit", 5], ["coconut", 3]], []],
	"mabry": ["How are they all?", "Quiet. They think a lot of you. This was on the step, and nobody's owned up to it.", [["grave_dust", 10]], ["candle"]],
	"lorn": ["Have you changed your mind about anything?", "Twice, since breakfast. I've decided that you should have this. Take it quickly.", [["death_rune", 12]], ["candle"]],
	"keeper": ["Has anything washed up?", "Planks, mostly. One of them still had a door on it.", [[1, "normal_plank", 8], [25, "oak_plank", 6], [50, "maple_plank", 4]], [], "sailing"],
	"islander": ["Are there any coconuts?", "Mind your head. ...You can open your eyes.", [["coconut", 6], ["feather", 30]], []],
	"furrier": ["Have you got anything warm?", "You don't know what warm is. Hold this. Now you do.", [["hot_cocoa", 4], ["ball_of_wool", 5]], []],
	"hermit": ["I'll be quick.", "Good. There. Don't thank me. It takes too long.", [[1, "coal", 15], [70, "verdite_ore", 3]], [], "mining"],
	"roof_nettie": ["Did anything come off the lift?", "Only what was meant to. Nearly. You'll find a use for them. I couldn't find where they went.", [["nails", 40], ["steel_bar", 3]], []],
	"ottilie": ["Is there anything in the grate?", "Dame Grate, if you please. And yes. One keeps the good coal for people that one likes.", [["coal", 25]], []],
	"damper": ["How's the chimney, Prior?", "Clear. You sit under it for a while, and then you are too. Try it.", [], ["mend", "candle", "breath"]],
	"marrable": ["Is there anything good on the chart?", "Here, and here, and the whole of there. I'd have a drink first.", [["seafaring_potion_3", 1], ["cannonball", 15]], []],
	"tr_bettany": ["Is there anything off the books?", "Nothing is off the books. This is in them, under your name, in very small writing.", [["workshop_potion_3", 1], ["normal_plank", 6]], []],
	"dl_orla": ["What's at the bottom?", "More bottom. Take something to eat, and come up if it goes quiet.", [["miners_pasty", 5]], ["hitpoints", 4]],
	"tl_perkin": ["Have you seen any stairs?", "They were here a minute ago. Take some string. It doesn't help, but you feel better.", [["bowstring", 6], ["law_rune", 8]], []],
	"la_matron": ["Could I have a lie down?", "You may. And you'll take your boots off. And you'll drink all of that.", [["hot_cocoa", 1]], ["mend", "candle", "breath"]],
	"hd_quickset": ["Is anything growing, Mother?", "Everything's growing. Some of it's looking at you. Take these, before they take to you.", [[1, "mossleaf", 8], [20, "silverthyme", 6], [37, "dreamcap", 4], [51, "frostbloom", 3], [65, "moonfern", 3]], [], "herblore"],
	"vd_isolde": ["Have you got a spare pencil?", "I've got three, and I can't find any of them. Have some stone. I know where that is.", [["limestone", 10]], []],
	"mo_jory": ["Are there any moths about?", "Hundreds! They left you these. They're very tidy, for moths.", [["honey", 3], ["beeswax", 6]], []]}

## The row in WHAT for somebody, or "" if they aren't in it.
static func key(id: String) -> String:
	var k: String = ALSO.get(id, id)
	return k if WHAT.has(k) else ""

## Who owes something for a quest.
static func from(q: String) -> String:
	var g: String = DB.QUESTS[q].get("giver", "")
	return FOR.get(g, g)

## How many favours somebody owes: what all their finished quests were worth.
static func owes(k: String) -> int:
	var n := 0
	for q: String in DB.QUESTS: if from(q) == k and Quest.done(q): n += int(DB.QUESTS[q].points)
	return n
static func asked(k: String) -> bool: return int(Game.flags.get("favours", {}).get(k, -1)) == Hearth.today()
static func ready(id: String) -> bool:
	var k := key(id)
	return k != "" and not asked(k) and owes(k) > 0
## Everybody who owes something, by their row, with the ones who can be asked today first.
static func everybody() -> Array:
	var l: Array = WHAT.keys().filter(func(k: String) -> bool: return owes(k) > 0)
	return l.filter(func(k: String) -> bool: return not asked(k)) + l.filter(asked)

## A quarter more for each favour after the first.
static func worth(k: String) -> float: return 1.0 + 0.25 * (owes(k) - 1)

## What they'd give now: [[item, how many], ...].
static func gift(k: String) -> Array:
	var r: Array = WHAT[k]
	var l: Array = r[2]
	if r.size() > 4:
		var best: Array = l[0]
		for q: Array in l: if Game.lvl(r[4]) >= int(q[0]): best = q
		l = [[best[1], best[2]]]
	return l.map(func(q: Array) -> Array: return [q[0], maxi(1, roundi(int(q[1]) * worth(k))) if int(q[1]) > 1 else 1])

static func ask(t: Talk) -> void:
	var k := key(t.who.id)
	if k == "" or owes(k) <= 0: return
	var r: Array = WHAT[k]
	await t.me(r[0])
	if asked(k): await t.npc("You've had today's. Come back tomorrow, and I'll have thought of something."); return
	if not Game.flags.has("favours"): Game.flags["favours"] = {}
	Game.flags.favours[k] = Hearth.today()
	if String(r[1]).begins_with("("): await t.note(String(r[1]).trim_prefix("(").trim_suffix(")"))
	else: await t.npc(r[1])
	var got: Array = []
	for g: Array in gift(k):
		Game.give(g[0], g[1])
		got.append(Count.items(g[0], g[1]))
	var also: Array = r[3]
	var i := 0
	while i < also.size():
		match also[i]:
			"mend": Game.heal(Game.max_hp()); got.append("a mended Heart")
			"candle": Game.prayer_points = maxf(Game.prayer_points, Game.lvl("prayer")); Game.stats_changed.emit(); got.append("a tall candle")
			"breath": Game.energy = 100.0; got.append("your breath back")
			_:
				Game.boost(also[i], roundi(int(also[i + 1]) * worth(k)))
				got.append("%d more %s for a while" % [roundi(int(also[i + 1]) * worth(k)), DB.skill_name(also[i])])
				i += 1
		i += 1
	Game.say("%s: %s." % [t.who.def.name, ", ".join(got)], Color("#2f6a2a"))
	Game.note("favour", k)
	Sfx.play("pickup")
	Game.quests_changed.emit()

## Where to find them, and which of them it is just now.
static func where(k: String) -> String:
	if k == "banker": return "Any Left Luggage"
	var there: Npc = null
	for n: Npc in Game.world.npcs: if key(n.id) == k and (there == null or n.present()): there = n
	if there == null: return ""
	# Down below, a cave or a cellar has a name of its own.
	var z := Game.world.map.zone_at(there.tile)
	if not z.is_empty() and z.kind != "up" and String(z.name) != "": return z.name
	return Advice._place(Game.world.map.below(there.tile))
