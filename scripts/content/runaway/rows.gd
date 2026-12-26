extends RefCounted
## The Runaway Kettle: her roads, the people and the things in them, and what is in a tea chest.

const DIRS := [Vector2i(0, -1), Vector2i(1, -1), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1), Vector2i(-1, 1), Vector2i(-1, 0), Vector2i(-1, -1)]
const FROM := Vector2i(63, 73)
## Where she goes: what it is called, the way as one direction for each step, what is in the road, and what she thinks of it.
const WAYS := [
	{"to": "Saltwhistle Docks", "way": "44444444444444444444444444543342322443244", "why": "She's heard there's a boat."},
	{"to": "Pincer Beach", "way": "444444455666666666666766766666444444555544434454444455655554555545", "why": "She'd like to put her wheels in the sea."},
	{"to": "Greyoak Forest", "way": "00101000666666667766666666666666666666677667665456600070", "why": "Somebody told her about birds."},
	{"to": "the Ashfields", "way": "00101001000011100001100007777666700000070000077000000110000000", "why": "It's warm there. She's asked."},
	{"to": "Ironback Mine", "way": "00101001022222222222222221122222221000000001111001122211122200100006600070000000", "why": "It's full of coal, and she can smell it."}]
const JOBS := {"Stoke": "firemaking", "Mend": "smithing", "Push": "strength", "Break-up": "mining", "Chop-up": "woodcutting", "Fill-in": "construction"}
const BLOCKS := {"ra_rock": ["Break-up", "mine", "A boulder has got into the road ahead."], "ra_log": ["Chop-up", "chop", "There's a tree across the road ahead."], "ra_mud": ["Fill-in", "smith", "The road ahead has gone soft."]}
const CUPS := ["ra_cup_daisy", "ra_cup_soot", "ra_cup_rose", "ra_cup_moor", "ra_cup_sea", "ra_cup_sun", "ra_cup_crack", "ra_cup_gold"]
const SET := ["ra_cap", "ra_apron", "ra_mitts", "ra_clogs"]
const SAYS := ["Toot!", "Is it far?", "I can see a cow!", "Mind your toes!", "I am NOT lost.", "Somebody's humming. Is it me?", "I've never been so far from a table.", "Faster!", "What's that? ...What's THAT?", "I boil when I'm excited."]
const COLD := ["I'm going off the boil...", "Is there any more coal?", "My lid's stopped rattling.", "Just a sit down. Just a small one."]
const HURT := ["OW! My enamel!", "That was a DENT!", "Get OFF my daisies!", "Not the spout!"]
const SNIBS := ["Hot dinner! HOT DINNER!", "It's a pot! It's OUR pot!", "Get the wheels!", "Soup! Soup! Soup!", "I bagsy the lid!"]

static func tiles(k: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = [FROM]
	for c in String(WAYS[k].way): out.append(out[-1] + DIRS[int(c)])
	return out

static func tables() -> Dictionary:
	var job := {"work": true, "called": true, "respawn": 999999, "size": 3, "atk": 0, "def": 0, "max": 0, "speed": 9, "level": 1}
	var npcs := {
		"ra_dolly": {"name": "Dolly", "examine": "A kettle the size of a shed, on wheels. She's having the time of her life.", "model": "dolly", "scale": 1.12, "hp": 100, "options": ["Stoke", "Mend", "Push"]},
		"ra_rock": {"name": "Boulder in the road", "examine": "It wasn't there yesterday. It looks as if it had always been there.", "model": "ra_rock", "scale": 1.25, "hp": 40, "options": ["Break-up"]},
		"ra_log": {"name": "Tree in the road", "examine": "It waited two hundred years, and then it picked today.", "model": "ra_log", "scale": 1.15, "hp": 40, "options": ["Chop-up"]},
		"ra_mud": {"name": "Bad bit of road", "examine": "The sign says: ROAD. Somebody has added a question mark.", "model": "ra_mud", "scale": 1.35, "hp": 40, "options": ["Fill-in"]}}
	for k: String in npcs: npcs[k].merge(job)
	npcs["ra_snib"] = {"name": "Kettle snib", "examine": "It has brought a spoon.", "model": "human", "look": "ra_snib", "scale": 0.8, "called": true, "where": "wherever Dolly is", "level": 10, "hp": 14, "atk": 10, "def": 8, "max": 2, "speed": 4, "respawn": 999999, "pack": true, "always": [["normal_logs", 1, 1]], "drops": [["coins", 5, 40, 6], ["nothing", 0, 0, 4]]}
	npcs["ra_bart"] = {"name": "Bartleby Spout", "examine": "He's holding one end of a rope. The other end isn't holding anything.", "model": "human", "look": "ra_bart", "options": ["Talk-to", "Dolly"]}
	return {"NPCS": npcs,
		"LOOKS": {"ra_snib": {"skin": "#a48aa0", "hair": "#5a3f58", "shirt": "#c8443a", "trim": "#f0e6cc", "legs": "#5a5470", "feet": "#3a2a30", "head": "#2f7f86", "socks": "#efe6d8", "weapon": "toasting_fork", "parts": ["snib_face", "snib_tuft", "curtain", "snib_arms", "snib_legs", "bare_feet"], "build": {"lean": 10, "legL": [1.0, 0.66, 1.0], "legR": [1.0, 0.66, 1.0], "shinL": [1.0, 0.62, 1.0], "shinR": [1.0, 0.62, 1.0], "torso": [1.05, 0.9, 1.05]}},
			"ra_bart": {"skin": "#e0b090", "hair": "#8a8690", "shirt": "#2f7f86", "legs": "#3a3438", "feet": "#241c18", "trim": "#e0b04a", "show": ["beard"], "parts": ["hair_side", "beard", "jerkin", "sleeves", "trousers", "boots"]}},
		"COLLECTION": {"The Runaway Kettle": CUPS + SET + ["ra_cosy", "pet_dinky"]},
		"DIARIES": {"runaway": {"name": "The Runaway Kettle", "giver": "ra_bart", "tiers": {
			"easy": {"tasks": [["ra_e1", "See Dolly to the end of a road", {"do": ["dolly", ""]}], ["ra_e2", "Put 10 logs in her", {"do": ["stoke", ""], "n": 10}]], "rewards": {"items": [["advice_1", 2], ["coins", 2500]]}},
			"medium": {"tasks": [["ra_m1", "See her to the end of 5 roads", {"do": ["dolly", ""], "n": 5}], ["ra_m2", "Get her there with hardly a dent", {"do": ["dollyfine", ""]}], ["ra_m3", "Clear 10 things out of her way", {"do": ["clearway", ""], "n": 10}]], "rewards": {"items": [["advice_1", 5], ["coins", 9000]]}},
			"hard": {"tasks": [["ra_h1", "Take her down every road there is", {"do": ["dollyall", ""]}], ["ra_h2", "See her to the end of 25 roads", {"do": ["dolly", ""], "n": 25}]], "rewards": {"items": [["advice_2", 8], ["coins", 25000]]}}}}}}
