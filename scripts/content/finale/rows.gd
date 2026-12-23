extends RefCounted
## People, monsters, things and quests of the Forfeit, and of the end of the story.
const Map := preload("map.gd")
const Rent := preload("arrears.gd")

static func _look(skin: String, hair: String, shirt: String, legs: String, trim: String, parts: Array, extra := {}) -> Dictionary:
	var d := {"skin": skin, "hair": hair, "shirt": shirt, "legs": legs, "trim": trim, "feet": "#1c1a1c", "show": [], "parts": parts}
	d.merge(extra, true)
	return d

## What the signs say.
const LOTS := {
	"line": "THE LINE. Beyond this stone, everything is his: the grass, the stones, and anything that you pick up. You owe for all of it.",
	"bridge": "LOT 1. BRIDGE, ONE. Collected. The river was sold separately.",
	"lighthouse": "LOT 212. LIGHTHOUSE, ONE. No sea view.",
	"ship": "LOT 88. SHIP. The captain insisted on going with it.",
	"tower": "LOT 56. TOWER. Top only. Bidders should ask what is holding it up.",
	"doors": "LOTS 11 TO 13. DOORS, THREE. Do not knock. It upsets them.",
	"yard": "SORTING YARD. If it is yours, it is not.",
	"row": "LOTS 417 TO 422. STREET, ONE. Sold with contents. The contents were asked to leave.",
	"dot": "LOT 420. OCCUPIED. Somebody has crossed out the word \"temporarily\" eleven times.",
	"orchard": "LOT 140. ORCHARD. The fruit is the property of the lender. So is the shade.",
	"pond": "LOT 305. POND, WITH CONTENTS. The contents may disagree.",
	"auction": "AUCTION, DAILY. All chairs have been checked. Some twice.",
	"hill": "LOT 77. HILL. Please do not take the hill away in small pieces.",
	"house": "THE COUNTING HOUSE. Callers by debt only. Please wipe your feet. We will know."}

static func tables(pack: Pack) -> Dictionary:
	var live := "the Forfeit, past the Last Straw"
	var npcs := {
		# ---- people
		"bettany": {"name": "Bettany Last", "examine": "She has one foot on the line.", "model": "human", "look": "bettany", "options": ["Talk-to", "Trade"], "shop": "last_straw"},
		"crispin": {"name": "Crispin Dole", "examine": "A large man, trying to take up less room.", "model": "human", "look": "crispin", "scale": 1.12, "options": ["Talk-to"]},
		"norris": {"name": "Norris", "examine": "He used to be a bailiff. He still walks on tiptoe.", "model": "human", "look": "norris", "scale": 1.06, "options": ["Talk-to"]},
		"straw_guest": {"name": "Guest", "examine": "Only staying the one night. That was in March.", "model": "human", "look": "villager", "options": ["Talk-to"]},
		"dot": {"name": "Dot Remain", "examine": "They took the street. She would not get up.", "model": "human", "look": "dot", "options": ["Talk-to", "Trade"], "shop": "dot"},
		"gideon": {"name": "Gideon Fall", "examine": "He could sell you your own shoes. He may have.", "model": "human", "look": "gideon", "options": ["Talk-to", "Trade"], "shop": "auction"},
		"quill_desk": {"name": "Mr. Quill", "examine": "The ink on his cuffs is older than the town.", "model": "human", "look": "quill", "options": ["Talk-to"], "if": func() -> bool: return Quest.stage("settle") < 5},
		"quill_bench": {"name": "Mr. Quill", "examine": "He is sitting down. It does not look as if he has had much practice.", "model": "human", "look": "quill", "options": ["Talk-to"], "if": pack.bench_quill},
		"waiting_39": {"name": "Number 39", "examine": "He has been very patient. He is still being patient.", "model": "human", "look": "waiting", "options": ["Look-at"]},
		"tallyman_seat": {"name": "The Tallyman", "examine": "He will wait.", "model": "human", "look": "tallyman", "scale": 1.25, "options": ["Talk-to"], "if": pack.seat_here},
		"tally_paper": {"name": "Carbon copy", "examine": "For his records. It has his hat, his manners and his right hand.", "model": "human", "look": "tally_copy", "scale": 1.25, "options": ["Talk-to", "Dispute"], "if": pack.copy_here},
		"reeve_face": {"name": "The Reeve", "examine": "He is forty. He has not slept for most of it.", "model": "human", "look": "reeve_face", "options": ["Talk-to"], "called": true},
		"reeve_out": {"name": "Reeve Orrin Pell", "examine": "He keeps looking at the sky as if somebody had just put it there.", "model": "human", "look": "reeve_face", "options": ["Talk-to"], "if": func() -> bool: return Quest.done("demand") and not Quest.done("letter")},
		"reeve_shop": {"name": "Reeve Orrin Pell", "examine": "He has flour on his nose. Nobody has told him.", "model": "human", "look": "reeve_apron", "options": ["Talk-to"], "if": func() -> bool: return Quest.done("letter")},
		"slipper_bailiff": {"name": "Bailiff", "examine": "He is on tiptoe. He weighs as much as a door.", "model": "human", "look": "bailiff_soft", "scale": 1.1, "options": [], "called": true},
		"tally_stall": {"name": "Mr. Tallis", "examine": "He gives exact change. He always did.", "model": "human", "look": "tally_stall", "scale": 1.12, "options": ["Talk-to", "Trade"], "shop": "tally_stall", "if": func() -> bool: return Quest.stage("settle") >= 100 and int(Game.flags.get("tally_end", 0)) == 2},
		# ---- monsters
		"bailiff": {"name": "Bailiff", "examine": "He is sorry for your loss. He is about to cause it.", "where": live, "model": "human", "look": "bailiff", "scale": 1.1, "level": 88, "hp": 100, "atk": 78, "def": 72, "max": 12, "speed": 4, "acc": 80, "respawn": 60, "aggro": 5, "always": [["bones", 1, 1]], "drops": [["coins", 250, 1100, 44], ["iron_bar", 3, 8, 8], ["verdite_helm", 1, 1, 4], ["nature_rune", 8, 24, 12], ["law_rune", 6, 18, 12], ["raw_shark", 1, 3, 12], ["bond_order", 1, 1, 8], ["nothing", 1, 1, 6]], "rare": [["soft_slippers", 180]]},
		"sitting_tenant": {"name": "Sitting tenant", "examine": "It was a chair. It has stopped pretending.", "where": "the auction ground in the Forfeit. They look like chairs until you stand next to them", "model": "tenant", "tint": {"body": "#7a2f3a"}, "scale": 1.1, "disguise": {"name": "Comfortable chair", "examine": "It looks very comfortable. It looks at you.", "model": "armchair", "tint": {"body": "#7a2f3a"}}, "level": 84, "hp": 92, "atk": 74, "def": 60, "max": 11, "speed": 4, "acc": 74, "element": "fire", "respawn": 55, "always": [], "drops": [["elder_plank", 1, 3, 20], ["coins", 220, 900, 40], ["cloth", 2, 5, 14], ["nails", 20, 80, 10], ["black_cutting", 1, 2, 10], ["nothing", 1, 1, 6]], "rare": [["good_cushion", 220]]},
		"final_reminder": {"name": "Final reminder", "examine": "It is printed in red, and it has found your address.", "where": live, "model": "reminder", "float": true, "scale": 1.25, "level": 90, "hp": 78, "atk": 82, "def": 58, "max": 10, "speed": 4, "style": "magic", "range": 6, "acc": 30, "element": "fire", "respawn": 55, "aggro": 5, "always": [], "drops": [["bond_order", 1, 2, 24], ["law_rune", 8, 20, 16], ["nature_rune", 10, 26, 16], ["bond_rune", 1, 4, 12], ["coins", 240, 980, 26], ["nothing", 1, 1, 6]]},
		"arrears_hound": {"name": "Arrears hound", "examine": "Three heads would have cost extra.", "where": live, "model": "wolf", "tint": {"body": "#25252e"}, "scale": 1.55, "level": 96, "hp": 104, "atk": 86, "def": 70, "max": 11, "speed": 3, "acc": 86, "respawn": 60, "aggro": 5, "always": [["big_bones", 1, 1]], "drops": [["coins", 260, 1150, 42], ["drake_bones", 1, 1, 8], ["greater_strength_potion_3", 1, 1, 8], ["verdite_platebody", 1, 1, 4], ["uncut_diamond", 1, 2, 10], ["nothing", 1, 1, 28]], "rare": [["hound_treads", 200]]},
		"debt_wraith": {"name": "Debt wraith", "examine": "It only wants what it is owed. So did you, once.", "where": "Lot Row, in the Forfeit", "model": "owed", "float": true, "scale": 1.3, "level": 104, "hp": 110, "atk": 92, "def": 78, "max": 12, "speed": 4, "style": "magic", "range": 7, "slayer": 80, "acc": 36, "respawn": 60, "aggro": 5, "always": [], "drops": [["bond_rune", 2, 8, 20], ["death_rune", 15, 40, 18], ["coins", 280, 1250, 34], ["prayer_potion_3", 1, 2, 14], ["grimy_frostbloom", 1, 2, 10], ["nothing", 1, 1, 6]], "rare": [["small_print", 260]]},
		"repossessor": {"name": "Repossessor", "examine": "It has come for the sofa. You are on the sofa.", "where": "the hill in the east of the Forfeit", "model": "human", "look": "repossessor", "scale": 1.7, "size": 2, "level": 112, "hp": 130, "atk": 96, "def": 92, "max": 15, "speed": 5, "acc": 104, "respawn": 60, "aggro": 5, "always": [["big_bones", 1, 1]], "drops": [["coins", 400, 1700, 44], ["bellmetal_bar", 1, 2, 12], ["sunsteel_bar", 1, 1, 10], ["uncut_starstone", 1, 1, 6], ["sunsteel_helm", 1, 1, 4], ["elder_plank", 2, 5, 12], ["nothing", 1, 1, 12]], "rare": [["ring_slag", 300]]},
		"iron_auditor": {"name": "Iron auditor", "examine": "It has found a discrepancy. It is you.", "where": "the Counting House and its yard", "model": "auditor", "scale": 1.5, "size": 2, "level": 124, "hp": 160, "atk": 102, "def": 112, "max": 17, "speed": 6, "slayer": 90, "element": "water", "acc": 116, "guard": {"melee": 1.2, "ranged": 1.0, "magic": 0.7}, "respawn": 60, "always": [["big_bones", 1, 1]], "drops": [["iron_ledger", 1, 1, 12], ["coins", 600, 2600, 44], ["sunsteel_bar", 1, 2, 14], ["bellmetal_platelegs", 1, 1, 3], ["uncut_starstone", 1, 1, 8], ["bond_rune", 6, 20, 16], ["nothing", 1, 1, 3]], "rare": [["bellmetal_platebody", 250]]},
		# ---- those who come for you
		"c_bailiff": {"name": "Collector", "examine": "He knows your name. He knows your mother's name.", "model": "human", "look": "bailiff", "scale": 1.1, "level": 88, "hp": 80, "atk": 78, "def": 66, "max": 11, "speed": 4, "acc": 80, "called": true, "aggro": 14, "respawn": 6, "always": [["coins", 200, 700]], "drops": []},
		"c_hound": {"name": "Collector's hound", "examine": "It has your scent, and your address.", "model": "wolf", "tint": {"body": "#25252e"}, "scale": 1.5, "level": 96, "hp": 70, "atk": 84, "def": 62, "max": 9, "speed": 3, "acc": 80, "called": true, "aggro": 14, "respawn": 6, "always": [["coins", 150, 600]], "drops": []},
		"c_repo": {"name": "Repossessor", "examine": "It has a list. You are most of it.", "model": "human", "look": "repossessor", "scale": 1.7, "size": 2, "level": 112, "hp": 110, "atk": 94, "def": 84, "max": 14, "speed": 5, "acc": 100, "called": true, "aggro": 14, "respawn": 6, "always": [["coins", 400, 1400]], "drops": []},
		"c_wraith": {"name": "Debt wraith", "examine": "It has been following the number, and the number is you.", "model": "owed", "float": true, "scale": 1.3, "level": 104, "hp": 80, "atk": 92, "def": 70, "max": 11, "speed": 4, "style": "magic", "range": 7, "acc": 36, "called": true, "aggro": 14, "respawn": 6, "always": [["bond_rune", 1, 4]], "drops": []},
		"c_auditor": {"name": "Iron auditor", "examine": "It would like to see your receipts. All of them.", "model": "auditor", "scale": 1.5, "size": 2, "level": 124, "hp": 130, "atk": 100, "def": 100, "max": 16, "speed": 6, "element": "water", "acc": 110, "guard": {"melee": 1.2, "ranged": 1.0, "magic": 0.7}, "called": true, "aggro": 14, "respawn": 6, "always": [["coins", 800, 2400]], "drops": [["iron_ledger", 1, 1, 1], ["nothing", 1, 1, 4]]},
		# ---- the night in Hearthmoor
		"town_bailiff": {"name": "Bailiff", "examine": "He has a warrant for the whole town. It is a long warrant.", "model": "human", "look": "bailiff", "scale": 1.1, "level": 82, "hp": 62, "atk": 72, "def": 58, "max": 9, "speed": 4, "acc": 62, "called": true, "aggro": 20, "respawn": 5, "always": [["coins", 60, 240]], "drops": []},
		"town_repo": {"name": "Head bailiff", "examine": "He has come for the fountain.", "model": "human", "look": "repossessor", "scale": 1.7, "size": 2, "level": 104, "hp": 140, "atk": 88, "def": 74, "max": 13, "speed": 5, "acc": 86, "boss": true, "called": true, "aggro": 20, "respawn": 5, "always": [["coins", 1500, 3000]], "drops": []},
		# ---- him
		"tallyman": {"name": "The Tallyman", "examine": "He has never once raised his voice.", "model": "human", "look": "tallyman", "scale": 1.7, "size": 2, "level": 176, "hp": 440, "atk": 122, "def": 108, "max": 16, "speed": 5, "style": "magic", "range": 16, "boss": true, "called": true, "acc": 112, "respawn": 9, "aggro": 20, "brain": pack.tally_brain, "guard": {"melee": 1.0, "ranged": 1.1, "magic": 0.9}, "always": [["bond_rune", 12, 36]], "drops": [["coins", 6000, 20000, 40], ["uncut_starstone", 2, 5, 16], ["sunsteel_platebody", 1, 1, 8], ["bellmetal_bar", 4, 10, 16], ["drake_bones", 5, 12, 16], ["iron_ledger", 1, 2, 10], ["sunsteel_bar", 3, 8, 14]], "rare": [["final_notice", 90], ["last_word", 90], ["quill", 90], ["ring_fortune", 40]]}}
	# The seven who come to dinner: what each of them borrowed, sitting up at the table.
	var guest := {"model": "human", "size": 2, "boss": true, "called": true, "respawn": 8, "aggro": 20, "brain": pack.guest_brain, "always": [], "drops": []}
	for g: Array in [
		["guest_1", "One Good Harvest", "It was a very good harvest. It is still going on.", {"look": "g_harvest", "scale": 1.5, "level": 98, "hp": 130, "atk": 84, "def": 66, "max": 11, "speed": 4, "acc": 78, "element": "fire"}],
		["guest_2", "A Bit of Peace and Quiet", "Shh.", {"look": "g_quiet", "scale": 1.6, "level": 106, "hp": 145, "atk": 90, "def": 76, "max": 14, "speed": 5, "acc": 84, "element": "fire"}],
		["guest_3", "Never to Be Forgotten", "You have heard it before. You will hear it again.", {"model": "maud", "scale": 1.9, "level": 110, "hp": 145, "atk": 92, "def": 74, "max": 13, "speed": 5, "acc": 80, "style": "magic", "range": 8, "element": "air"}],
		["guest_4", "A Fire That Never Goes Out", "It has gone through nine tablecloths.", {"model": "golem", "scale": 1.6, "level": 116, "hp": 155, "atk": 96, "def": 90, "max": 15, "speed": 6, "acc": 96, "element": "water", "guard": {"melee": 1.1, "ranged": 1.1, "magic": 0.7}}],
		["guest_5", "To See Everything", "She is looking at you, and at the back of you.", {"look": "g_seer", "scale": 1.4, "level": 122, "hp": 150, "atk": 102, "def": 80, "max": 14, "speed": 5, "acc": 60, "style": "magic", "range": 9}],
		["guest_6", "Never to Die", "He has asked for seconds for three hundred and forty-nine years.", {"look": "king", "scale": 1.6, "level": 128, "hp": 140, "atk": 104, "def": 84, "max": 15, "speed": 5, "acc": 96}],
		["guest_7", "The Host", "A copy of him, for evenings.", {"look": "tally_copy", "scale": 1.6, "level": 150, "hp": 220, "atk": 114, "def": 96, "max": 17, "speed": 5, "acc": 104, "style": "magic", "range": 12}]]:
		var row := guest.duplicate()
		row.merge(g[3], true)
		row["name"] = g[1]
		row["examine"] = g[2]
		if row.model != "human": row.erase("look")
		npcs[g[0]] = row
	var bond := {}
	for i in Map.STONES.size():
		for k in ([0, 1, 2] if i in Map.MOVED else [-1]):
			bond["bound_%d%s" % [i, "" if k < 0 else "_%d" % k]] = {"name": "Boundary stone", "model": "boundary_stone", "opt": ["Pace-out", "Push"], "ex": "One side says LAST. The other side does not say anything. It does not need to.", "h": 1.6, "gate": true, "if": (func() -> bool: return Rent.stone(i) == k) if k >= 0 else (func() -> bool: return true)}
	var objects := {
		"coach_stop": {"name": "Crispin's coach", "model": "coach", "opt": ["Travel"], "ex": "Dark green, very quiet, and paid for.", "size": [2, 2], "h": 1.9},
		"lot_sign": {"name": "Ticket", "model": "lot_sign", "opt": ["Read"], "ex": "Everything here has one.", "h": 1.2},
		"lot_lockers": {"name": "Unclaimed property", "model": "lockers", "opt": ["Crack"], "ex": "Twelve small doors. Behind each is something that somebody misses.", "size": [2, 1], "h": 1.9},
		"sold_door": {"name": "A door in a field", "model": "old_door", "opt": ["Knock"], "ex": "LOT 9. SOLD.", "h": 2.3},
		"fish_carp": {"name": "Something golden", "model": "", "opt": ["Tempt"], "ex": "It has a ticket on its fin, and it knows what it cost.", "far": 3, "h": 0.6, "icon": "fishing"},
		"black_tree": {"name": "Black apple tree", "model": "black_tree", "opt": ["Pick", "Take-cutting"], "ex": "The apples turn to watch you go past.", "h": 2.6, "stump": "tree_dead"},
		"refuge": {"name": "Refuge stone", "model": "refuge_stone", "opt": ["Touch"], "ex": "Older than him. Even he walks round it.", "h": 2.0},
		"garden_flowers": {"name": "Flowers", "model": "flowers", "opt": [], "ex": "They came up in a day, as if they had been waiting to be asked.", "free": true, "h": 0.3, "if": Rent.garden},
		"garden_bench": {"name": "Garden bench", "model": "bench", "opt": ["Sit"], "ex": "You can see the line from here. You can see it being further away.", "h": 0.9, "free": true, "if": Rent.garden},
		"new_grass": {"name": "Grass", "model": "new_grass", "opt": [], "ex": "New. It has not got a ticket.", "free": true, "h": 0.2, "scale": 1.7, "if": Rent.gone},
		"new_tree": {"name": "Young tree", "model": "new_tree", "opt": [], "ex": "It came up on a Tuesday. It has not been told whose it is.", "h": 1.8, "gate": true, "if": Rent.gone},
		"new_flowers": {"name": "Flowers", "model": "flowers", "opt": [], "ex": "Nobody planted them. Nobody owns them.", "free": true, "h": 0.3, "scale": 1.4, "if": Rent.gone},
		"counting_door": {"name": "The Counting House", "model": "", "opt": ["Enter"], "ex": "A very heavy door, with a ticket on it. Even the door owes something.", "size": [2, 1], "h": 3.2},
		"altar_gate": {"name": "Chained gate", "model": "yard_gate", "opt": ["Open"], "ex": "Behind it, something black hums a long sentence to itself.", "size": [2, 1], "h": 1.6, "gate": true, "if": func() -> bool: return not Quest.done("settle")},
		"counting_out": {"name": "Door", "model": "hall_gate", "opt": ["Go-through"], "ex": "Out. It says OUT in very small letters.", "size": [2, 1], "h": 2.4},
		"hall_gate_a": {"name": "Shut door", "model": "hall_gate", "opt": ["Open"], "ex": "A brass plate says: BY NUMBER ONLY.", "size": [2, 1], "h": 2.4, "gate": true, "if": func() -> bool: return Quest.stage("settle") < 2},
		"hall_gate_b": {"name": "Shut door", "model": "hall_gate", "opt": ["Open"], "ex": "A brass plate says: NOT WHILE ANYTHING IS OWING.", "size": [2, 1], "h": 2.4, "gate": true, "if": func() -> bool: return Quest.stage("settle") < 3},
		"office_door": {"name": "His door", "model": "hall_gate", "opt": ["Knock"], "ex": "There is a light under it. There always is.", "size": [2, 1], "h": 2.4},
		"office_out": {"name": "Door", "model": "hall_gate", "opt": ["Go-through"], "ex": "It is not locked. He has never needed to lock it.", "size": [2, 1], "h": 2.4},
		"table_door": {"name": "Dining room", "model": "hall_gate", "opt": ["Open"], "ex": "You can hear seven people not speaking.", "size": [2, 1], "h": 2.4},
		"table_out": {"name": "Door", "model": "hall_gate", "opt": ["Go-through"], "ex": "Leave the table.", "size": [2, 1], "h": 2.4},
		"number_post": {"name": "Number machine", "model": "number_post", "opt": ["Take-a-number"], "ex": "PLEASE TAKE ONE. There is a very faint \"or else\".", "h": 1.6},
		"clerk_window": {"name": "Clerk's desk", "model": "clerk_desk", "opt": ["Look-at"], "ex": "A card on it says NOW SERVING: 39.", "h": 1.3},
		"halves_table": {"name": "Table of halves", "model": "table", "opt": ["Match"], "ex": "Six half sticks, laid out on green cloth. His halves.", "h": 1.0},
		"great_grate": {"name": "Grate", "model": "great_grate", "opt": ["Warm-hands"], "ex": "It has never been allowed to go out. Nobody has asked what it burns.", "size": [2, 1], "h": 2.2},
		"page_desk": {"name": "Audit desk", "model": "clerk_desk", "opt": ["Audit"], "ex": "A clean desk, a sharp pencil and nobody in the chair. Nobody has ever checked.", "h": 1.3},
		"tally_desk": {"name": "His desk", "model": "tally_desk", "opt": ["Look-at"], "ex": "Everything on it is square to everything else.", "size": [4, 1], "h": 1.3},
		"office_grate": {"name": "Grate", "model": "great_grate", "opt": ["Burn-interest"], "ex": "Things that go in here stop being owed.", "size": [2, 1], "h": 2.2},
		"host_bell": {"name": "Dinner bell", "model": "tide_bell", "opt": ["Ring"], "ex": "Dinner is seven courses. They come to you.", "h": 2.1},
		"your_chair": {"name": "Your chair", "model": "named_chair", "opt": ["Sit"], "ex": "It has your name on it, on a small brass plate.", "h": 1.1, "gate": true, "if": func() -> bool: return int(Game.flags.get("table_wins", 0)) > 0},
		"statue_plinth": {"name": "Statue", "model": "plinth", "opt": ["Look-at"], "ex": "It is a very good likeness. They hate it.", "h": 2.6, "gate": true, "if": func() -> bool: return Game.flags.has("statue")},
		"quill_seat": {"name": "Bench by the river", "model": "bench", "opt": ["Sit"], "ex": "It looks at the water. From behind, you can smell the bread.", "h": 0.9, "free": true},
		"bench_slice": {"name": "Slice of cake", "model": "birthday_slice", "opt": ["Take"], "ex": "Somebody has left it here. It has one candle.", "h": 0.9, "free": true, "if": pack.slice_out},
		"change_stall": {"name": "Exact Change", "model": "stall_market", "opt": [], "ex": "A small stall. The prices are all odd numbers, and all true.", "size": [2, 1], "h": 2.2, "gate": true, "if": func() -> bool: return Quest.done("settle") and int(Game.flags.get("tally_end", 0)) == 2},
		"barricade": {"name": "Barricade", "model": "barricade", "opt": [], "ex": "Two tables, a barrel, and everything that Hearthmoor has got.", "h": 1.2, "gate": true, "size": [2, 1], "if": func() -> bool: return Quest.stage("demand") in [1, 2]}}
	objects.merge(bond)
	var shops := {
		"last_straw": {"name": "The Last Straw", "stock": [["shark", 30], ["prayer_potion_3", 10], ["energy_potion_3", 10], ["law_rune", 100], ["death_rune", 200], ["bread", 20], ["rope", 5]]},
		"dot": {"name": "What They Missed", "stock": [["black_cutting", 6], ["compost", 20], ["spade", 2], ["rake", 2], ["seed_dibber", 2], ["fishing_rod", 2], ["fishing_bait", 400], ["cake", 5], ["frostbloom_seed", 3]]},
		"auction": {"name": "Today's Lots", "stock": [["sunsteel_helm", 1], ["elder_plank", 30], ["nails", 500], ["cloth", 30], ["gold_bar", 10], ["uncut_diamond", 2], ["death_rune", 150]]},
		"tally_stall": {"name": "Exact Change", "stock": [["bond_rune", 60], ["death_rune", 300], ["nature_rune", 300], ["law_rune", 300], ["prayer_potion_3", 20], ["uncut_starstone", 2], ["black_cutting", 10]]}}
	return {"NPCS": npcs, "OBJECTS": objects, "SHOPS": shops, "LOOKS": _looks(),
	"CLIMATES": {"forfeit": ["#4b4e60", "#8d8a90", 26.0, 60.0, "#aeacbc", 0.66, "#efe0d0", 0.66], "hall": ["#0c0a10", "#17131a", 18.0, 46.0, "#b4a6ac", 0.80, "#ffe0b0", 0.52]},
	"GLOW": {"great_grate": [0.8, 6.0, 1.9, "#ff8a3a"], "office_grate": [0.8, 6.5, 2.0, "#ff8a3a"], "lit_window": [1.4, 5.0, 0.9, "#ffd088"], "long_table": [1.6, 8.0, 1.4, "#ffc878"], "tally_desk": [1.7, 7.0, 1.6, "#ffd088"], "coach_stop": [1.4, 4.0, 0.5, "#ffc870"], "refuge": [1.4, 4.0, 0.7, "#a8e8b8"]},
	"PROP_SHADE": {"lot_sign": 0.3, "bridge_stump": 1.4, "tally_rack": 0.8, "clerk_desk": 0.5, "ledger_stack": 0.4, "big_scales": 0.6, "hat_stand": 0.3, "gate_post": 0.5, "podium": 1.3, "throne": 0.7, "tower_top": 1.8, "finale_ticket": 0.0},
	"TREE_SHADE": _shade(),
	"TRACKS": {"forfeit": ["Arrears", "Land that was repossessed."], "counting": ["Ten Over", "The Counting House."], "notice": ["Final Notice", "His office."], "late": ["A Letter, Late", "A bench by a river."]},
	"FIGHT": {"arrears_hound": "growl", "c_hound": "growl"}, "VOICES": {"arrears_hound": ["growl", 24.0]},
	"FISHING": {"Tempt": {"tool": "fishing_rod", "bait": "fishing_bait", "catch": [["raw_carp", 82, 138.0]]}},
	"CROPS": {"black_cutting": {"level": 80, "plant": 150.0, "harvest": 170.0, "type": "orchard", "gives": "black_apple", "stage": 120, "n": 1}},
	"ALTARS": {"bond": [88, 18.0, 99]},
	"SPECIALS": {"served": {"name": "Served", "cost": 50, "acc": 1.15, "hits": 2, "text": "Two blows, one after the other. Both are in writing."}, "last_word": {"name": "Last Word", "cost": 60, "acc": 1.2, "dmg": 1.5, "text": "Half as much damage again. Nobody has ever answered it."}},
	"SPELLS": [{"id": "foreclose", "name": "Foreclose", "level": 88, "runes": {"bond_rune": 2, "death_rune": 2, "air_rune": 6}, "xp": 52.0, "type": "combat", "max": 32, "col": "#8a7ab0", "icon": "bond_rune", "quest": "settle"},
		{"id": "straw_tele", "name": "Last Straw Teleport", "level": 76, "runes": {"law_rune": 2, "earth_rune": 4, "death_rune": 1}, "xp": 92.0, "type": "teleport", "to": [Map.AT.x + 17, Map.AT.y + 41], "icon": "carpet_bag", "col": "#c8a13b", "desc": "Takes you to the Last Straw. Finish The Last Straw first.", "quest": "straw"}],
	"PRAYERS": [{"id": "open_account", "name": "Open Account", "level": 82, "drain": 20.0, "group": ["ward"], "icon": "page_seven", "desc": "A tenth of the damage that you deal comes back as candlelight. Finish Settling Up first."}],
	"TRAVEL": {"coach": {"verb": "ride the coach", "sfx": "coins", "stops": {
		"tallowgate": {"name": "Tallowgate square", "at": [Map.COACH.x + 1, Map.COACH.y + 3], "price": 400, "needs": {"quests": ["bell"]}},
		"straw": {"name": "The Last Straw", "at": [Map.AT.x + 14, Map.AT.y + 56], "price": 400, "needs": {"quests": ["bell"]}},
		"counting": {"name": "The Counting House", "at": [Map.AT.x + 86, Map.AT.y + 27], "price": 400, "needs": {"quests": ["settle"]}, "note": "The coach goes straight through the line without slowing down. Crispin does not look left or right. Your account is open."}}}},
	"SLAYER_TASKS": [["sitting_tenant", 1, 86, "straw"], ["bailiff", 1, 88, "straw"], ["final_reminder", 1, 90, "straw"], ["arrears_hound", 1, 92, "straw"], ["debt_wraith", 80, 96, "straw"], ["repossessor", 1, 99, "straw"], ["iron_auditor", 90, 104, "demand"]],
	"SITES": {"straw_elders": {"act": "chop", "what": "elder", "at": [Map.AT.x + 27, Map.AT.y + 91], "r": 9, "low": 78, "high": 99, "cap": 2, "bank": "straw", "quest": "straw"}, "straw_bailiffs": {"act": "fight", "what": "bailiff", "at": [Map.AT.x + 37, Map.AT.y + 46], "r": 6, "low": 88, "high": 126, "cap": 2, "bank": "straw", "quest": "straw"},
		"bank_straw": {"act": "bank", "at": [Map.AT.x + 6, Map.AT.y + 39], "r": 2}, "straw_yard": {"act": "rest", "say": "rumour", "at": [Map.AT.x + 9, Map.AT.y + 55], "r": 3, "cap": 4, "w": 2.0}},
	"RESTS": {"straw": ["straw_yard"]},
	"COLLECTION": {"The Tallyman": ["final_notice", "last_word", "quill", "ring_fortune", "tally_cape", "place_card"], "The Forfeit": ["carpet_bag", "soft_slippers", "good_cushion", "small_print", "hound_treads", "ring_slag", "ledger_shield", "iron_ledger", "bond_rune", "uncut_starstone", "starstone_amulet", "raw_carp", "black_apple"], "Keepsakes": ["old_letter", "birthday_slice"]},
	"DIARIES": _tasks(), "QUESTS": _quests()}

## Things that are only there at times have no shadow painted under them, because it would stay when they go.
static func _shade() -> Dictionary:
	var out := {"black_tree": 1.15}
	for id: String in ["new_grass", "new_flowers", "new_tree", "garden_flowers", "garden_bench", "statue_plinth", "barricade", "bench_slice", "your_chair", "hall_gate_a", "hall_gate_b", "altar_gate", "change_stall", "counting_door"]: out[id] = 0.01
	for i: int in Map.MOVED: for k in 3: out["bound_%d_%d" % [i, k]] = 0.01
	return out

const WOMAN := {"chest": [0.88, 1, 0.94], "head": [0.96, 0.97, 0.96]}
static func _looks() -> Dictionary: return {
	"bettany": _look("#8a5a3a", "#2a1a12", "#8a5a24", "#4a3a24", "#e8d8a8", ["hair_bun", "bodice", "apron", "sleeves_short", "forearms", "skirt", "boots"], {"build": {"torso": [1.08, 1, 1.12], "head": [0.97, 0.98, 0.97]}}),
	"crispin": _look("#d9a679", "#a8a4a0", "#2f3a2c", "#3a3a40", "#c8a13b", ["hair_side", "beard", "shirt", "vest", "sleeves", "gauntlets", "trousers", "boots"], {"hands": "#4a3a2a", "build": {"lean": 8, "torso": [1.2, 1, 1.24], "chest": [1.24, 1, 1.2]}}),
	"norris": _look("#d9a679", "#5a3a20", "#3f4c3a", "#3a3a40", "#c8a13b", ["hair_crop", "beard", "shirt", "vest", "sleeves", "trousers", "shoes"], {"feet": "#b04a5a", "build": {"torso": [1.14, 1, 1.18], "chest": [1.16, 1, 1.12]}}),
	"dot": _look("#e8c8a8", "#f0f0ec", "#7a4a6a", "#5a4a5a", "#f0e6cc", ["hair_bun", "bodice", "vest", "sleeves", "skirt", "shoes", "necklace"], {"neck": "#c8a13b", "gem": "#3a7a5a", "build": {"lean": 10, "head": [0.96, 0.97, 0.96]}}),
	"gideon": _look("#5f3d28", "#1a1210", "#8a2f3a", "#2a2a33", "#d8b45a", ["cook_hat", "under", "moust", "tunic", "vest", "sleeves", "trousers", "shoes"], {"head": "#2a2228", "weapon": "hammer"}),
	"quill": _look("#d8c8b8", "#3a3a40", "#3a3c44", "#2a2c32", "#8a8c94", ["hair_side", "tunic", "sleeves", "trousers", "shoes"]),
	"waiting": {"show": [], "bone": "#ded8c6", "hair": "#ded8c6", "head": "#4a4438", "parts": ["skull_head", "ribs", "limb_bones", "cook_hat"]},
	"tallyman": _look("#e2dacf", "#15151a", "#17171d", "#121217", "#7a1f24", ["cook_hat", "under", "moust", "robe", "sleeves_wide", "gauntlets", "skirt", "shoes", "cape"], {"head": "#121217", "hands": "#e8e4da", "cape": "#0f0f14", "weapon": "staff", "build": {"torso": [0.90, 1.06, 0.92], "chest": [0.94, 1.04, 0.92], "legL": [0.94, 1.12, 0.94], "legR": [0.94, 1.12, 0.94], "shinL": [0.94, 1.12, 0.94], "shinR": [0.94, 1.12, 0.94]}}),
	"tally_copy": _look("#f4f0e2", "#d8d2be", "#efe9d6", "#e8e0c8", "#3a3a5a", ["cook_hat", "under", "moust", "robe", "sleeves_wide", "gauntlets", "skirt", "shoes", "cape"], {"head": "#e6dfc8", "hands": "#f8f4e8", "cape": "#dcd4bc", "feet": "#d8d2be", "build": {"torso": [0.90, 1.06, 0.92], "chest": [0.94, 1.04, 0.92], "legL": [0.94, 1.12, 0.94], "legR": [0.94, 1.12, 0.94], "shinL": [0.94, 1.12, 0.94], "shinR": [0.94, 1.12, 0.94]}}),
	"tally_stall": _look("#e2dacf", "#15151a", "#e8e0c8", "#17171d", "#7a1f24", ["hair_side", "moust", "shirt", "apron", "sleeves", "trousers", "shoes"], {"build": {"torso": [0.90, 1.06, 0.92], "legL": [0.94, 1.1, 0.94], "legR": [0.94, 1.1, 0.94], "shinL": [0.94, 1.1, 0.94], "shinR": [0.94, 1.1, 0.94]}}),
	"reeve_face": _look("#e8d8c8", "#6a5a48", "#2a2a38", "#2a2a38", "#c8a13b", ["hair", "goatee", "tunic", "vest", "sleeves", "trousers", "shoes"], {"build": {"lean": 8}}),
	"reeve_apron": _look("#e8cdb4", "#6a5a48", "#3a5a7a", "#4a4a52", "#f4f0e6", ["hair", "goatee", "shirt", "apron", "sleeves_short", "forearms", "trousers", "shoes"]),
	"bailiff": _look("#d9a679", "#3a2a1f", "#2c2c36", "#24242c", "#8a8c94", ["cook_hat", "under", "moust", "tunic", "sleeves", "gauntlets", "trousers", "boots", "cape"], {"head": "#17171d", "hands": "#1a1a20", "cape": "#17171d", "weapon": "hammer", "build": {"torso": [1.14, 1, 1.2], "chest": [1.16, 1, 1.14]}}),
	"bailiff_soft": _look("#d9a679", "#3a2a1f", "#2c2c36", "#24242c", "#8a8c94", ["cook_hat", "under", "moust", "tunic", "sleeves", "trousers", "shoes"], {"head": "#17171d", "feet": "#b04a5a", "build": {"torso": [1.14, 1, 1.2], "chest": [1.16, 1, 1.14]}}),
	"repossessor": _look("#b8805a", "#3a2a1f", "#4a4a54", "#33333c", "#8a7a3a", ["helm_open", "plate", "plate_arms", "gauntlets", "trousers", "boots"], {"plate": "#4a4c58", "head": "#4a4c58", "hands": "#2a2a30", "weapon": "steel_battleaxe", "build": {"torso": [1.2, 1, 1.26], "chest": [1.26, 1, 1.2]}}),
	"g_harvest": _look("#d8b860", "#e8cc70", "#b8923a", "#8a6a2a", "#e8d890", ["strawhat", "under_long", "tunic", "sleeves", "trousers", "bare_feet"], {"head": "#d8b850", "weapon": "rake", "build": {"lean": 6}}),
	"g_quiet": _look("#b8ccd8", "#e8f0f4", "#4a6a84", "#3a5068", "#d8e8f0", ["hair_long", "beard_long", "jerkin", "sleeves", "gauntlets", "trousers", "boots", "cape"], {"hands": "#6a8298", "cape": "#dce8ee", "weapon": "cobalt_battleaxe", "build": {"torso": [1.16, 1, 1.2], "chest": [1.2, 1, 1.16]}}),
	"g_seer": _look("#d8d0e0", "#c8c8dc", "#2f3a7a", "#28306a", "#c8d8f0", ["hood", "robe", "sleeves_wide", "skirt", "shoes", "necklace"], {"head": "#2a3470", "neck": "#d8e8f8", "gem": "#a8e0e0", "weapon": "staff_water", "build": WOMAN})}

static func _tasks() -> Dictionary: return {"forfeit": {"name": "The Forfeit", "giver": "bettany", "tiers": {
	"easy": {"tasks": [["ff_e1", "Step over the line and step back", {"do": ["open", "forfeit_out"]}], ["ff_e2", "Bring home a haul worth 10,000", {"do": ["open", "forfeit_bag"]}], ["ff_e3", "Give five bailiffs their notice", {"do": ["kill", "bailiff"], "n": 5}], ["ff_e4", "Buy Crispin Dole a drink", {"do": ["open", "crispin_drink"]}], ["ff_e5", "Read ten tickets", {"do": ["open", "ticket"], "n": 10}]], "rewards": {"items": [["advice_2", 1], ["coins", 5000]], "text": ["Two refuge stones in the Forfeit, where nothing can touch you"]}},
	"medium": {"tasks": [["ff_m1", "Walk out with three notices", {"do": ["open", "arrears_3"]}], ["ff_m2", "Defeat 25 arrears hounds", {"do": ["kill", "arrears_hound"], "n": 25}], ["ff_m3", "Chop, mine and pick on one trip", {"do": ["open", "three_trades"]}], ["ff_m4", "Beat the Tallyman", {"do": ["kill", "tallyman"]}], ["ff_m5", "Sit on ten chairs that object", {"do": ["kill", "sitting_tenant"], "n": 10}]], "rewards": {"items": [["advice_2", 2], ["coins", 20000]], "text": ["The carpet bag keeps ten things safe, not six"]}},
	"hard": {"tasks": [["ff_h1", "Walk out with five notices", {"do": ["open", "arrears_5"]}], ["ff_h2", "Craft 100 bond motes", {"do": ["rune", "bond_rune"], "n": 100}], ["ff_h3", "Defeat ten iron auditors", {"do": ["kill", "iron_auditor"], "n": 10}], ["ff_h4", "Sit down at the Long Table and get up again", {"do": ["kill", "long_table"]}], ["ff_h5", "Smith a Paperweight", {"do": ["smith", "ledger_shield"]}]], "rewards": {"items": [["advice_2", 4], ["coins", 60000]], "text": ["Arrears rise a fifth slower"]}},
	"elite": {"tasks": [["ff_x1", "Beat the Tallyman 25 times", {"do": ["kill", "tallyman"], "n": 25}], ["ff_x2", "Finish the Long Table without eating", {"do": ["kill", "long_table_hungry"]}], ["ff_x3", "Beat the Tallyman without standing on a mark", {"do": ["kill", "tallyman_clean"]}], ["ff_x4", "Bring home a haul worth 150,000", {"do": ["open", "forfeit_fortune"]}]], "rewards": {"items": [["advice_2", 8], ["coins", 200000]], "text": ["Crispin's coach goes straight to the Counting House"]}}}}}

static func _quests() -> Dictionary: return {
	"straw": {"giver": "bettany", "name": "The Last Straw", "points": 3, "region": "The Forfeit", "level": "Hard", "length": "Short", "start": "Talk to Bettany Last at the Last Straw. Crispin Dole's coach leaves from the square in Tallowgate.", "needs": {"quests": ["bell"], "also": ["kettle", "pressure", "water"], "skills": {"strength": 60}, "combat": 75}, "icon": "carpet_bag",
		"stages": {1: "The Last Straw stands one foot outside the Forfeit. It used to stand forty paces outside. The deed says how far each of the seven boundary stones should be from the front door, from north to south: 40, 38, 41, 44, 40, 37 and 42. I should pace them out, and tell Bettany which ones have moved.", 2: "The second, the fourth and the seventh. Bettany wants to know who is doing it. I said that I would stay up and watch.", 3: "It was bailiffs, in slippers. Three stones have to go back: the second, the fourth and the seventh from the north. I can push them back to where the deed says, or a little further.", 4: "All seven are where they should be, or slightly better. I should tell Bettany."},
		"rewards": {"xp": {"strength": 12000, "mining": 5000}, "items": [["carpet_bag", 1]], "text": ["The way into the Forfeit", "Last Straw Teleport", "The carpet bag: it keeps your six best finds safe"]}},
	"demand": {"giver": "reeve_out", "name": "Final Demand", "points": 4, "region": "The Vale", "level": "Expert", "length": "Medium", "start": "Knock on the Reeve's door in Hearthmoor, east of the farm. It is not quite shut.", "needs": {"quests": ["cake", "straw", "bell", "king"], "also": ["oriel", "jarl", "kettle", "post"], "points": 55, "combat": 80}, "bring": ["shark", "prayer_potion_3"], "icon": "bond_order",
		"stages": {1: "The Reeve borrowed one good harvest when he was nineteen, and signed for it with the town. It falls due tonight. There are three ways in: the north road needs somebody strong, the farm road needs somebody loud, and the docks need somebody fast. I should knock on his door again and say who stands where, two at each.", 2: "Everybody is in place. The bailiffs come in three waves: first the north road, by the timber yard, then the farm road, south of the square, and last the docks. I have to be there each time. Food would be a good idea.", 3: "It is morning, and Hearthmoor is still here. I should knock on the Reeve's door."},
		"rewards": {"xp": {"hitpoints": 25000, "defence": 15000, "cooking": 10000}, "items": [["page_seven", 1]], "text": ["The Counting House is open", "A statue in the square"]}},
	"settle": {"name": "Settling Up", "points": 5, "region": "The Forfeit", "level": "Expert", "length": "Long", "start": "Go in at the front door of the Counting House, in the north-east of the Forfeit.", "needs": {"quests": ["demand", "notches"], "also": ["oriel", "jarl", "kettle"], "skills": {"firemaking": 70, "crafting": 65}, "combat": 90}, "bring": ["shark", "prayer_potion_3"], "icon": "quill",
		"stages": {1: "The Counting House. Nobody is seen without a number, and the card on the desk has said 39 for a very long time. Before I go further I need the six tally halves. Crispin Dole at the Last Straw might know where they went.", 2: "Hall of Halves. His half of every stick is on the table. If I match each one to its other half by the way it broke, they can burn together, and a debt that burns is closed.", 3: "All six are ash. Next is the Hall of Sums. Mr. Quill's page seven has twelve lines on it, and nobody has ever checked one. There is a desk for it.", 4: "12 times 13 is 156. The page says 166. He is ten over, and has been for three hundred years. His door is at the end of the hall. I should bring food, and the best things that I have.", 5: "He lost, and he keeps his word. By his own books, he owes me. I should speak to him."},
		"rewards": {"xp": {"attack": 20000, "strength": 20000, "defence": 20000, "hitpoints": 20000, "ranged": 20000, "magic": 20000, "smithing": 20000, "prayer": 20000}, "text": ["The Tallyman can be beaten again", "The Long Table, for dinner", "The bond altar", "Foreclose, a spell", "Open Account, a prayer"]}},
	"letter": {"giver": "quill_bench", "name": "A Letter, Late", "points": 1, "region": "The Vale", "level": "Easy", "length": "Short", "start": "Somebody is sitting on the bench by the river in Hearthmoor, behind the bakery.", "needs": {"quests": ["settle", "cake"]}, "icon": "old_letter",
		"stages": {1: "Mr. Quill asked the Tallyman for one more hour, to finish a letter. The hour is nearly up, and he does not have the last line. He wrote it to a baker called Edda, a very long time ago. He would like to know whether she waited. Marla's family has had the bakery for as long as anybody remembers. All I have from them is a recipe card."},
		"rewards": {"xp": {"cooking": 5000}, "items": [["old_letter", 1]]}}}
