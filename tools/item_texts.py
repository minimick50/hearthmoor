"""What the everyday things say when somebody looks at them. tools/words.py puts these in as its last step, so they are never lost when the lists are made again."""
METALS = {"bronze": "Copper and tin that have made up their minds.", "iron": "Half of it didn't survive the furnace. This half did.", "steel": "Iron, after the coal has had a word with it.",
    "cobalt": "Steel that was left out until the evening got into it.", "verdite": "Steel that stayed out all night. If you look into it for long enough, there are stars.", "sunsteel": "Steel that saw the sun come up. It's always warm.", "silver": "Too soft for swords. Just right for spoons.", "gold": "Heavier than it looks, like most good news."}
BY_ID = {
 "copper_ore": "Pink where it's been hit. It goes with tin.", "tin_ore": "Grey and modest. It goes with copper.", "iron_ore": "Rust with ambitions. Half of it crumbles in the furnace.", "silver_ore": "It's only dull until somebody rubs it.",
 "coal": "It was a forest once. Now it turns iron into steel.", "gold_ore": "A little bit of gold, and a great deal of rock.", "cobalt_ore": "The violet bits are the good bits. Bring plenty of coal.", "verdite_ore": "You could lose it in the dark. People do. Bring plenty of coal.",
 "sunsteel_ore": "It was in the dark for a thousand years, and it's still warm.", "rune_essence": "Blank stone. A mote well will wake it up.",
 "normal_logs": "It was a tree until very recently.", "oak_logs": "Heavier than it looks, and it looks heavy.", "willow_logs": "Still a bit bendy about it all.", "maple_logs": "Red on the inside as well.", "yew_logs": "Slow to grow, slow to burn, good at bows.",
 "elder_logs": "It hums if you put your ear to it. Nobody knows the tune.",
 "arrow_shaft": "A stick that's going places. It wants feathers next.", "headless_arrow": "All it needs now is a point.", "bowstring": "Twang, it says, if you let it. It wants a bow.", "flax": "Blue flowers on top, string underneath. Put it on a spinning wheel.",
 "feather": "Good for arrows, and for fooling trout. One hen is slightly cooler.",
 "raw_shrimp": "A handful of legs and bad temper.", "shrimp": "Six to a mouthful. Nobody has ever stopped at six.", "raw_anchovies": "Thin as a knife, and about as friendly.", "anchovies": "Salty. You'll want a drink.",
 "raw_sardine": "Round, shiny and sewn on to nothing.", "sardine": "It comes off the bone like a button off a coat.", "raw_herring": "It's still looking at you.", "herring": "Old Pike tells the tide by how long these take to fry.",
 "raw_trout": "It fell for a feather. It would rather that didn't get about.", "trout": "It deserves a better plate than yours.", "raw_salmon": "It shines like a new pan.", "salmon": "Done just right, for once.",
 "raw_tuna": "It's the shape of a barrel, and it fills one.", "tuna": "Two days of dinners, or one lunch.", "raw_lobster": "Its claws ring when it snaps them. Keep your fingers in.", "lobster": "It rang the whole time it was cooking.",
 "raw_swordfish": "It has sewn itself to the net.", "swordfish": "It comes with its own toothpick.", "raw_shark": "It's been smiling since you caught it. That's the worrying part.", "shark": "It's still smiling. So are you.",
 "raw_beef": "It wants a fire, and you want it to have one.", "beef": "Brown on the outside, and a bit surprised in the middle.", "raw_bird": "Left for you, on the tray. It's only polite to boil it.", "bird": "Four minutes, and not a second more.",
 "bread_dough": "It wants an oven, and ten minutes without being poked.", "cake": "Somebody's gone to some trouble over this.", "cake_mix": "You could just eat it like this. You shouldn't.", "wheat": "Bread, eventually. It needs grinding first.",
 "flour": "Most of it is down your front.", "pot": "There's room in it for flour, or for honey.", "egg": "It's still warm, and somebody's going to miss it.", "bucket": "It holds exactly one bucketful.", "butterfly_jar": "There are little holes in the lid, and half a leaf.", "raw_hare": "The hare left it. It's got one bite out of it, for manners.", "hare": "Sweet all the way down, and only a bit burnt.", "grey_hopper": "It's about to sneeze. Point it at somebody, and it'll walk home afterwards.", "red_hopper": "It's about to sneeze, and it's been saving it up. It'll walk home afterwards.", "bucket_water": "It's heavier on the way back.",
 "bucket_milk": "Still warm from the cow.", "potato": "You could eat it raw. People have. They don't talk about it.", "baked_potato": "Hot, fluffy and wearing its own coat.", "onion": "It hasn't done anything yet, and your eyes are already watering.",
 "strawberry": "It's never going to make it home.",
 "leather": "Soft enough to sew. You'll want a needle and thread.", "wolfhide": "It still knows where the moon is. You'll want a needle and thread.", "drakehide": "Fire runs straight off it. You'll want a needle and thread.",
 "cowhide": "Hesk will tan this for a coin.", "wolf_pelt": "Hesk wants fifteen coins to make something of this.", "drake_hide_raw": "Too tough to cut as it is. Hesk has a way, and it costs sixty coins.",
 "ball_of_wool": "A sheep, tidied up.", "thread": "It goes with a needle, and under every chair.", "needle": "There's always one fewer than you thought.", "chisel": "For letting gems out of their stones.",
 "net": "Mudlings swim into it, and then look surprised.", "fishing_rod": "You put a worm on one end and yourself on the other.", "fly_rod": "Trout think that the feather's a fly. Don't tell them.", "lobster_pot": "It's easy to get into. That's the whole trick.",
 "harpoon": "For fish that would laugh at a rod.", "rake": "Weeds first, seeds after.", "spade": "It's spent more time in the ground than most people have.", "seed_dibber": "A pointed stick with a proper name. It makes holes for seeds.",
 "shears": "Sheep go quiet when they see these.", "fishing_bait": "They were comfortable where they were.", "compost": "It's all somebody's old dinner. Plants love it.", "weeds": "They were doing very well without you. They make good compost.",
 "uncut_sapphire": "There's a sapphire in there. A chisel would let it out.", "sapphire": "A drop of deep water that stayed where it was.", "sapphire_amulet": "Spells come easier with it on.",
 "uncut_emerald": "There's an emerald in there. A chisel would let it out.", "emerald": "Greener than anything has a right to be.", "emerald_amulet": "Things tend to miss you, a little.",
 "uncut_ruby": "There's a ruby in there. A chisel would let it out.", "ruby": "It looks warm. It isn't.", "ruby_amulet": "It makes you want to hit something, and then it helps.",
 "uncut_diamond": "There's a diamond in there. A chisel would let it out.", "diamond": "It'll scratch anything, including your opinion of the others.", "diamond_amulet": "It makes you a bit better at everything, and it knows.",
 "gold_ring": "It goes round your finger, and there it stops.", "gold_amulet": "Very plain, very heavy and very yellow.", "holy_symbol": "Silver wire, tied in a knot that you can't find the end of. Your candle burns slower.",
 "air_rune": "It's trying to leave.", "mind_rune": "You forget what you were thinking, and then it tells you.", "water_rune": "It's never quite still.", "earth_rune": "It smells of rain on a garden.", "fire_rune": "Keep it away from the others.",
 "chaos_rune": "It's in a knot with itself.", "nature_rune": "It's growing, but only a bit.", "law_rune": "It makes you want to keep your word.", "death_rune": "It's very quiet, in your hand.",
 "staff_air": "There's always a breeze in it. Spells get their breeze motes for nothing.", "staff_water": "It drips. Spells get their rill motes for nothing.", "staff_earth": "There's soil in the grain. Spells get their loam motes for nothing.",
 "staff_fire": "The end glows. Spells get their ember motes for nothing.",
 "mossleaf": "It grows on the north side of everything. It goes with a spider fang.", "bitterwort": "You only taste it once.", "silverthyme": "It looks best by moonlight, and smells best at noon.", "emberroot": "It's warm to chew. Don't chew it.",
 "dreamcap": "You're sure that you've seen it somewhere before.", "frostbloom": "It flowers in the snow, to be awkward.",
 "vial": "A small bottle with big plans.", "vial_water": "Only water, so far. It wants a herb, something odd, and a fire.",
 "spider_fang": "It's still a bit cross. Good in a draught.", "goblin_tooth": "He had plenty. They don't brush.", "wolf_claw": "Somewhere there's a wolf with a limp. Good in a draught.", "cave_mushroom": "It glows a bit when it thinks that you're not looking. Good in a draught.",
 "grave_dust": "Don't breathe in. It's somebody.", "drake_scale": "As hard as a plate, and still warm underneath. Good in a draught.",
 "leather_boots": "They've been broken in. By somebody.", "red_cape": "It's red, and it flaps. What more do you want?", "champion_cape": "For whoever finally got the Hollow King to lie down.", "silk": "Cool, slippery and probably stolen.",
 "stolen_ledger": "What everybody owes Odile, with a bite out of M to P.", "crypt_key": "It's cold, and it stays cold. It opens the Hollow Crypt.", "hollow_crown": "Nobody should have had to wear it for this long.",
 "kingsblade": "It was his for three hundred and forty-nine years. It's glad of the change.",
 "normal_plank": "Straight, flat and smelling of Bram.", "oak_plank": "It'll still be here when the house isn't.", "willow_plank": "Light, pale and easily talked round.", "maple_plank": "Red, and it takes a polish.", "yew_plank": "Too good for a shelf. People use it for shelves.",
 "elder_plank": "It shines a little in the dark. Don't put it opposite the bed.", "nails": "Never throw away a bent one, says Bram. He throws them away.", "saw": "Forwards and backwards. It does the rest.", "stone_brick": "Square, grey and dependable.",
 "bird_snare": "A roof, a tray and a bit of seed. Put it down where there are birds, and then go and sit somewhere else.", "box_trap": "Nothing small has ever walked past one of these. Leave the lid a bit open.", "butterfly_net": "You hold it out, and you think about being a flower.",
 "rope": "It's always a yard too short.",
 "ember_wing": "Open the jar, and your Swordplay and Brawn go up for a while.", "azure_wing": "Open the jar, and your Guard goes up for a while.", "frost_wing": "Open the jar, and your Spellwork goes up for a while.", "dusk_wing": "Open the jar, and it mends some of what hurts.",
 "stoat_fur": "It came off on the brush. The stoat feels much better.", "badger_fur": "It came off on the brush. So did a twig, a button and most of a sandwich.", "lynx_fur": "It came off on the brush, in its own time.",
 "trapper_cap": "It smells of nothing, and it doesn't rustle. Animals look straight past you.", "trapper_coat": "It smells of nothing, and it doesn't rustle. Animals look straight past you.", "trapper_trousers": "They smell of nothing, and they don't rustle. Animals look straight past you.",
 "lynx_cloak": "In the snow, there's nobody there.", "marsh_newt": "Slippery, and good in a draught.", "ember_newt": "It's asleep. It's also very hot.", "ferret": "It's up your sleeve already. Somebody might buy it.",
 "small_salvage": "Somebody lost this. Sort through it, and see what it was.", "merchant_salvage": "Somebody was going to sell this. Sort through it, and see what it was.", "frozen_salvage": "It's been in the ice for years. Sort through it, and see what it was.",
 "royal_salvage": "It's got a crest on it. Sort through it, and see what it was.", "coconut": "It wants knocking on a rock.", "navigator_cape": "There's a map of the whole sea on the inside. You drew it.",
 "dhow_salvage": "It still smells of cinnamon. Sort through it, and see what it was.", "galleon_salvage": "It was far too much for one ship. Sort through it, and see what it was."}
for m, t in METALS.items(): BY_ID[m+"_bar"] = t
for m in ("bronze", "iron", "steel", "cobalt", "verdite", "sunsteel"):
    BY_ID[m+"_axe"] = "It's for trees. It has views about everything else, but mostly it's for trees."
    BY_ID[m+"_pickaxe"] = "Point it at a rock, and keep your other hand out of the way."
    BY_ID[m+"_arrowtips"] = "Small, sharp and no use by themselves. Put them on something with feathers."
    BY_ID[m+"_arrow"] = "It wants a bow behind it, and something in front of it."
# What smiths make, by what comes after the metal: [what it looks like, what is said about it].
KITCHEN = {"dagger": ("paring", "It's for peeling. It doesn't say what."), "sword": ("carver", "It was made for the Sunday roast, and it got ideas."), "battleaxe": ("cleaver", "It goes through a joint of beef, a door or an argument."),
    "greatsword": ("breadknife", "It wants both hands. It must have been a very big loaf."), "shield": ("potlid", "There's a pot somewhere that's boiling over."), "platelegs": ("platelegs", "They're warm and they're stiff, and they whistle when you run."), "dart": ("skewer", "Three to a set. Hold on to the end with the ring on it.")}
# A paring knife is quick, so it does not need to be heavy.
PARING = {"bronze": 2, "iron": 3, "steel": 4, "cobalt": 5, "verdite": 7, "sunsteel": 11}
SMITHED = ("bronze", "iron", "steel", "cobalt", "verdite", "sunsteel", "bellmetal", "hoarsteel", "clinker", "gilded", "kingdom", "sunbaked", "gloam")
def kitchen(id):
    """Which of them this is, or None."""
    a = id.split("_"); return KITCHEN.get(a[-1]) if len(a) > 1 and a[-2] in SMITHED and (len(a) == 2 or a[0] == "tr") else None
for m in ("bronze", "iron", "steel", "cobalt", "verdite", "sunsteel"):
    for k, (_, t) in KITCHEN.items(): BY_ID[("tr_" if k == "dart" else "") + m + "_" + k] = t
for w in ("normal", "oak", "willow", "maple", "yew", "elder"):
    BY_ID[w+"_shortbow"] = "Quick, light and made for things that run away."
    BY_ID[w+"_longbow"] = "Slower, and from much further off. That's the idea."
for h in ("mossleaf", "bitterwort", "silverthyme", "emberroot", "dreamcap", "frostbloom"): BY_ID[h+"_seed"] = "It wants a herb patch, and to be left alone."
for v in ("potato", "onion", "cabbage", "strawberry"): BY_ID[v+"_seed"] = "Three of these go in an allotment patch."
SIPS = {"attack": "Your sword arm wakes up for a while.", "strength": "You hit harder for a while.", "defence": "Things hurt less for a while.", "energy": "You get your breath back.", "prayer": "It lights your candle again.",
    "hunting": "Animals stop noticing you for a while.", "seafaring": "Your legs learn about boats for a while.", "ranging": "You see a bit further along an arrow for a while.", "magic": "The motes listen to you for a while."}
for p, t in SIPS.items():
    for d in (1, 2, 3): BY_ID[f"{p}_potion_{d}"] = f"{t} {d} sip{'s' if d > 1 else ''}."
# The same words on things from everywhere.
BY_TEXT = {"An unstrung bow. I need a bowstring for this.": "It's a bow with nothing to say yet. It wants a string.", "I need another ingredient.": "Half a draught. It still wants something odd in it.", "Sort through it to see what's inside.": "Somebody lost this. Sort through it, and see what it was."}
import re
def text(id, t):
    t = BY_ID.get(id, BY_TEXT.get(t, t))
    t = re.sub(r"\b(\d) doses\b", r"\1 sips", t); t = re.sub(r"\b1 dose\b", "1 sip", t)
    return t
# ---------------------------------------------------------------- numbers and colours of its own
NEEDS = {"steel": 4, "cobalt": 17, "verdite": 27, "sunsteel": 37, "willow": 4, "maple": 17, "yew": 27, "elder": 37, "wolfhide": 17, "drakehide": 37, "staff": 9}
ONE_OFF = {"mystic_hat": {"magic": 37, "defence": 17}, "mystic_robe_top": {"magic": 37, "defence": 17}, "mystic_robe_bottom": {"magic": 37, "defence": 17}, "kingsblade": {"attack": 47}, "trapper_cap": {"hunter": 19}, "trapper_coat": {"hunter": 33},
    "trapper_trousers": {"hunter": 30}, "lynx_cloak": {"hunter": 48}, "grey_hopper": {"ranged": 42}, "red_hopper": {"ranged": 52}}
HEALS = {"shrimp": 4, "anchovies": 3, "sardine": 5, "herring": 6, "trout": 8, "salmon": 10, "tuna": 11, "lobster": 13, "swordfish": 15, "shark": 21, "chicken": 4, "beef": 5, "bread": 6, "cake": 13, "onion": 2, "cabbage": 3}
WORTH = {"uncut_sapphire": 110, "uncut_emerald": 230, "uncut_ruby": 460, "uncut_diamond": 920, "sapphire": 230, "emerald": 470, "ruby": 940, "diamond": 1880, "sapphire_amulet": 380, "emerald_amulet": 760, "ruby_amulet": 1500, "diamond_amulet": 3000, "normal_logs": 5, "oak_logs": 17, "willow_logs": 33, "maple_logs": 66, "yew_logs": 170, "elder_logs": 520, "raw_lobster": 140, "lobster": 185, "raw_swordfish": 210, "swordfish": 275, "bones": 2, "flax": 7, "wool": 4, "cowhide": 7, "staff_air": 1350, "staff_water": 1350, "staff_earth": 1350, "staff_fire": 1350, "iron_ore": 16, "coal": 42, "silver_ore": 70, "gold_ore": 140, "cobalt_ore": 150, "verdite_ore": 380}
# Heavy plate is in the way of a spell more than of a bow. (kind: what it does to spells, what it does to arrows)
PLATE = {"helm": (-5, 0), "platebody": (-26, -12), "platelegs": (-18, -8), "shield": (-6, 0)}
# The last three metals are evening, night and morning.
METAL_COLOURS = {"cobalt": "#7c5cb4", "verdite": "#34344e"}
ORE_COLOURS = {"cobalt": "#8a6cc4", "verdite": "#3d3d60"}
# What things are called and look like, where that is not what the lists say. (name, model, colour, second colour)
LOOKS = {"bird_snare": ("Bird table", "birdtable", "#b98a54", "#7a5232"), "box_trap": ("Hat box", "hatbox", "#efe2cc", "#7c5cb4"), "butterfly_net": ("Flower on a stick", "flowerstick", "#f0c0d8", "#e88ab0"), "butterfly_jar": ("Jam jar", "jar", "#cfe3ea", "#cfe3ea"),
    "raw_bird": ("Speckled egg", "speckled", "#cfe0d4", "#7a6a5a"), "bird": ("Boiled egg", "eggcup", "#f2e2cc", "#7c5cb4"), "raw_hare": ("Frosty carrot", "carrot", "#e88a4a", "#7ab07a"), "hare": ("Roast carrot", "carrot", "#b8642a", "#6a7a3a"),
    "grey_hopper": ("Grey sneezer", "hopper", "#9a9a9c", "#6b4a2b"), "red_hopper": ("Red sneezer", "hopper", "#c8402a", "#6b4a2b"), "stoat_fur": ("Stoat fluff", "hide", "#a8703f", "#6b4a2b"), "badger_fur": ("Badger fluff", "hide", "#6f6f74", "#6b4a2b"), "lynx_fur": ("Lynx fluff", "hide", "#d8d2c4", "#6b4a2b"),
    "trapper_cap": ("Quiet cap", "coif", "#a8703f", "#6b4a2b"), "trapper_coat": ("Quiet coat", "leatherbody", "#6f6f74", "#6b4a2b"), "trapper_trousers": ("Quiet trousers", "chaps", "#6f6f74", "#6b4a2b")}
for d in (1, 2, 3): LOOKS[f"hunting_potion_{d}"] = ("Quiet draught" + (f", {d} sip{'s' if d > 1 else ''}" if d < 3 else ""), f"potion{d}", "#b8783a", "#6b4a2b"); LOOKS[f"greater_hunting_potion_{d}"] = ("Strong quiet draught" + (f", {d} sip{'s' if d > 1 else ''}" if d < 3 else ""), f"potion{d}", "#c8a83a", "#6b4a2b")
LOOKS["hunting_unf"] = ("Half-made quiet draught", "potion3", "#b8783a", "#6b4a2b"); LOOKS["cape_hunter"] = ("Coaxing mantle", "cape", "#7a6a3a", "#e8c860")
BASE = ("bronze", "iron", "steel", "cobalt", "verdite", "sunsteel", "normal", "oak", "willow", "maple", "yew", "elder", "leather", "wolfhide", "drakehide", "staff")
def own(id, v):
    """Changes one item in place. Doing it again changes nothing."""
    first, _, kind = id.partition("_")
    metal = next((m for m in METAL_COLOURS if m in id.split("_")), "")
    if metal and "col" in v: v["col"] = (ORE_COLOURS if kind == "ore" else METAL_COLOURS)[metal]
    if id in LOOKS: v["name"], v["model"], v["col"], v["col2"] = LOOKS[id]
    k = kitchen(id)
    if k: v["model"] = k[0]
    # A paring knife is quick, and that is what is good about it.
    if k and k[0] == "paring": v["speed"] = 3; v["equip"]["bonus"]["str"] = PARING[first]
    if id in HEALS and "heal" in v: v["heal"] = HEALS[id]
    if id in WORTH: v["value"] = WORTH[id]
    if "equip" not in v: return
    if id in ONE_OFF: v["equip"]["req"] = dict(ONE_OFF[id])
    elif first in NEEDS and kind != "boots": v["equip"]["req"] = {s: NEEDS[first] for s in v["equip"]["req"]}
    if first in BASE[:6] and kind in PLATE:
        b = v["equip"]["bonus"]; m, r = PLATE[kind]
        if "atk_magic" in b: b["atk_magic"] = m
        if r and "atk_ranged" in b: b["atk_ranged"] = r
