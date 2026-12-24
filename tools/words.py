"""Hearthmoor's own words. Goes through the items and everything that is said or written in the scripts, and puts the game's own names for things
in place of the usual ones. Running it again changes nothing. Run it after making items: python3 tools/words.py   (--dry only counts and shows)"""
import json, glob, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from spoken import spoken
import item_texts
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..") + "/"
DRY = "--dry" in sys.argv
SKILLS = {"Attack": "Swordplay", "Strength": "Brawn", "Defence": "Guard", "Hitpoints": "Heart", "Ranged": "Archery", "Magic": "Spellwork", "Prayer": "Vows", "Slayer": "Lore",
    "Woodcutting": "Woodcraft", "Mining": "Delving", "Fishing": "Angling", "Hunter": "Coaxing", "Farming": "Growing", "Smithing": "Forging", "Crafting": "Handcraft", "Fletching": "Whittling",
    "Cooking": "Cookery", "Herblore": "Brewing", "Firemaking": "Kindling", "Construction": "Building", "Runecraft": "Motecraft", "Agility": "Footwork", "Thieving": "Sleight", "Sailing": "Seafaring"}
# These are only ever the skill. The others are ordinary words as well, and are only changed where the sentence is about a skill.
SURE = ["Slayer", "Woodcutting", "Smithing", "Fletching", "Herblore", "Firemaking", "Runecraft", "Thieving", "Agility", "Ranged"]
MOTES = {"air": "breeze", "mind": "thought", "water": "rill", "earth": "loam", "fire": "ember", "chaos": "tangle", "nature": "moss", "law": "oath", "death": "hush"}
def like(new, old): return new[0].upper() + new[1:] if old[:1].isupper() else new
def word(old, new): return (re.compile(r"(?<![\w-])%s(?![\w])" % old, re.I), lambda m, n=new: like(n, m.group(0)))
FORGED = "bronze|iron|steel|dusksteel|nightsteel|sunsteel|bellmetal|hoarsteel|gloamsteel|clinker"
PLAIN = [
    (re.compile(r"\b(%s) (rune)(s?)\b" % "|".join(MOTES), re.I), lambda m: like(MOTES[m.group(1).lower()], m.group(1)) + " mote" + m.group(3)),
    word("cobalt", "dusksteel"), word("verdite", "nightsteel"), word("rune essence", "raw motestone"), word("fine essence", "fine motestone"), 
    word("rune bench", "charm bench"), word("runes", "motes"), word("rune", "mote"), word("runecrafting", "motecraft"),
    word("platebody", "hearthplate"), word("platebodies", "hearthplates"), word("breastplate", "hearthplate"), word("breastplates", "hearthplates"), word("platelegs", "stovepipes"), word("greaves", "stovepipes"), word("full helm", "kettle hat"), word("full helms", "kettle hats"),
    *[word(a, b) for a, b in (("kiteshield", "pot lid"), ("kiteshields", "pot lids"), ("tall shield", "pot lid"), ("tall shields", "pot lids"), ("round shield", "pot lid"), ("round shields", "pot lids"), ("battleaxe", "cleaver"), ("battleaxes", "cleavers"), ("war axe", "cleaver"), ("war axes", "cleavers"),
        ("greatsword", "bread knife"), ("greatswords", "bread knives"), ("longblade", "bread knife"), ("longblades", "bread knives"))],
    # Nobody here ever made a sword, but plenty of people have heard of one. It's only the ones made of something that are really a carver.
    *[(re.compile(r"\b(%s) %s\b" % (FORGED, a), re.I), lambda m, b=b: m.group(1) + " " + b) for a, b in (("daggers", "paring knives"), ("dagger", "paring knife"), ("swords", "carvers"), ("sword", "carver"), ("darts", "skewers"), ("dart", "skewer"))],
    word("shortbow", "hunting bow"), word("shortbows", "hunting bows"), word("longbow", "war bow"), word("longbows", "war bows"), word("vambraces", "bracers"), word("chaps", "leggings"), word("coif", "hood"),
    *[word(a + " potion", b + " potion") for a, b in (("attack", "swordplay"), ("strength", "brawn"), ("defence", "guard"), ("magic", "spellwork"), ("prayer", "candle"), ("ranging", "archer's"), ("hunting", "trapper's"), ("climbing", "climber's"), ("seafaring", "sailor's"), ("felling", "feller's"))],
    *[word(a + " potions", b + " potions") for a, b in (("attack", "swordplay"), ("strength", "brawn"), ("defence", "guard"), ("magic", "spellwork"), ("prayer", "candle"), ("ranging", "archer's"))],
    word("arrowtips", "arrowheads"), word("dart tips", "dart points"), word("potion", "draught"), word("potions", "draughts"),
    word("prayer points", "candlelight"), word("quest points", "favours"), word("quest point", "favour"), word("combat level", "renown"), word("combat levels", "renown"),
    # The river and the sea have their own fish. Trout, herring and pike stay: there are jokes about them.
    *[word(a, b) for a, b in (("shrimps", "mudlings"), ("shrimp", "mudling"), ("anchovies", "slivers"), ("sardines", "buttonfish"), ("sardine", "buttonfish"), ("salmon", "copperside"), ("tuna", "barrelfish"), ("lobster pots", "bellclaw pots"), ("lobster pot", "bellclaw pot"), ("lobsters", "bellclaws"), ("lobster", "bellclaw"),
        ("swordfish", "needlenose"), ("sharks", "grinners"), ("shark", "grinner"), ("harpoons", "fish spears"), ("harpoon", "fish spear"), ("small fishing nets", "hand nets"), ("small fishing net", "hand net"), ("fly fishing rod", "feather rod"), ("fishing rod", "worm rod"), ("fishing bait", "worms"),
        ("bird snares", "twig snares"), ("bird snare", "twig snare"), ("box traps", "crate traps"), ("box trap", "crate trap"), ("big bones", "long bones"), ("cowhides", "shaggy hides"), ("cowhide", "shaggy hide"), ("pay dirt", "lucky dirt"), ("seed dibber", "dibber"), ("headless arrow", "pointless arrow"), ("headless arrows", "pointless arrows"),
        ("grimy", "muddy"), ("holy symbol", "promise knot"), ("robe top", "robe"), ("robe bottom", "skirts"))],
    (re.compile(r"\b(Mine|Dock|House|Ashfields|Bandit Hollow|Last Straw|Laurels|Lighthouse|Wells|Verge) Teleport\b"), lambda m: "Road to " + {"Mine": "the Mine", "Dock": "the Docks", "House": "My Own Door", "Ashfields": "the Ashfields", "Last Straw": "the Last Straw", "Laurels": "the Laurels", "Lighthouse": "the Lighthouse", "Wells": "the Wells", "Verge": "the Verge"}.get(m.group(1), m.group(1))),
    (re.compile(r"\b([A-Z][a-z]+) Teleport\b"), lambda m: "Road to " + m.group(1)), (re.compile(r"\bTeleports you\b"), lambda m: "Takes you straight"),
    *[word(a, b) for a, b in (("basalt golems", "range golems"), ("basalt golem", "range golem"), ("giant rats", "belled rats"), ("giant rat", "belled rat"), ("giant spiders", "pincushion spiders"), ("giant spider", "pincushion spider"), ("cave crawlers", "hobnails"), ("cave crawler", "hobnail"))],
    (re.compile(r"\bGOBLIN\b"), lambda m: "SNIB"), word("goblins", "snibs"), word("goblin", "snib"), word("goblins'", "snibs'"),
    word("inventory", "satchel"), (re.compile(r"\byour bag\b"), lambda m: "your satchel"), (re.compile(r"\bYour bag\b"), lambda m: "Your satchel"),
    word("special attack", "flourish"), word("special attacks", "flourishes"), word("collection log", "keepsake book"), word("trapping mantle", "coaxing mantle"), *[word(a, b) for a, b in (("trapping", "coaxing"), ("twig snares", "bird tables"), ("twig snare", "bird table"), ("crate traps", "hat boxes"), ("crate trap", "hat box"), ("deadfalls", "warm stoves"), ("deadfall", "warm stove"), ("net traps", "warm baths"), ("net trap", "warm bath"),
        ("trapper's draught", "quiet draught"), ("trapper's draughts", "quiet draughts"), ("trapper's camp", "Sable's Camp"), ("trapper's cap", "quiet cap"), ("trapper's coat", "quiet coat"), ("trapper's trousers", "quiet trousers"), ("trapper clothes", "quiet clothes"), ("butterfly nets", "flowers on sticks"), ("butterfly net", "flower on a stick"), ("butterfly jars", "jam jars"), ("butterfly jar", "jam jar"),
        ("raw bird", "speckled egg"), ("raw birds", "speckled eggs"), ("cooked bird", "boiled egg"), ("raw hare", "frosty carrot"), ("roast hare", "roast carrot"), ("grey hoppers", "grey sneezers"), ("grey hopper", "grey sneezer"), ("red hoppers", "red sneezers"), ("red hopper", "red sneezer"))], word("skillcape", "mantle"), word("cape of mastery", "mantle"), word("auto retaliate", "fight back")]
S = "|".join(k for k in SKILLS if k not in ("Hitpoints", "Prayer"))
# How well somebody is, and how long their vows will burn, are not skills, unless a level is being asked for.
FEW = [(re.compile(r"(?<=[Ll]evel )(\d+ |%d |of \d+ )?Hitpoints\b"), lambda m: (m.group(1) or "") + "Heart"), (re.compile(r"\bHitpoints(?= (?:level|XP|experience|skill))"), lambda m: "Heart"),
    (re.compile(r"(?<=your )Prayer\b(?! (?:level|XP|skill))"), lambda m: "candlelight"), (re.compile(r"(?<=\d )Prayer\b"), lambda m: "Vows"), (re.compile(r"(?<=%d )Prayer\b"), lambda m: "Vows"), (re.compile(r"\bPrayer(?= (?:level|XP|experience|skill|%d|\d|and [A-Z]))"), lambda m: "Vows")]
NEAR = [re.compile(p) for p in (r"\b(%s)(?= (?:level|XP|experience|skill|guide|and [A-Z]|or [A-Z]))" % S, r"(?<=\d )(%s)\b" % S, r"(?<=\d%% )(%s)\b" % S, r"(?<=level )(%s)\b" % S, r"\b(%s)(?=,? \d)" % S,
    r"(?<=%%d )(%s)\b" % S, r"\b(%s)(?= %%d)" % S, r"(?<=your )(%s)\b" % S, r"(?<=my )(%s)\b" % S)]
AGAIN = re.compile(r"\b(%s)(?:,| and| or) (%s)\b" % ("|".join(SKILLS.values()), "|".join(SKILLS))); AGAIN2 = re.compile(r"\b(%s)(,| and| or) (%s)\b" % ("|".join(SKILLS), "|".join(SKILLS.values())))
def prose(t):
    o = t
    for r, f in PLAIN: t = r.sub(f, t)
    for k in SURE: t = re.sub(r"\b%s\b" % k, SKILLS[k], t)
    for r, f in FEW: t = r.sub(f, t)
    for r in NEAR: t = r.sub(lambda m: SKILLS[m.group(1)], t)
    for _ in range(4):
        t = AGAIN.sub(lambda m: m.group(0)[: -len(m.group(2))] + SKILLS[m.group(2)], t); t = AGAIN2.sub(lambda m: SKILLS[m.group(1)] + m.group(2) + " " + m.group(3), t)
    # What is left of "Hitpoints" is how well somebody is, and not how good they are at it.
    t = re.sub(r"\bHitpoints\b", "Health", t); t = re.sub(r"\bhitpoints\b(?= )", "health", t)
    return t
# What things look like now: helmets are pots with a brim, armour has a grate over the heart, and magicians read by the candles on their hats.
NOW = {"Good against swords, bad for conversation.": "It was a pot first, and it can be again.", "It turns a blade and holds a dent.": "There is a little grate over the heart, to put a coal in. It is cold on the moor.",
    "Stand behind it.": "Painted in quarters, with a flame on the boss. Stand behind it.", "The point is the point.": "You can read by it. Do not nod off."}
LEFT = {2: ", 2 sips", 1: ", 1 sip"}
# Only ever the name of a thing.
THING = [(re.compile(r"^Uncut "), "Rough "), (re.compile(r"^Mystic "), "Owlfeather "), (re.compile(r"^Staff of air$"), "Breeze staff"), (re.compile(r"^Staff of water$"), "Rill staff"), (re.compile(r"^Staff of earth$"), "Loam staff"), (re.compile(r"^Staff of fire$"), "Ember staff")]
def name(t):
    for r, n in THING: t = r.sub(n, t)
    m = re.match(r"^(.*?)\s*\((\d)\)$", t)
    dose = ""
    if m: t = m.group(1); dose = LEFT.get(int(m.group(2)), "")
    m = re.match(r"^(.*?)\s*\((u|unf)\)$", t)
    if m: t = ("Unstrung " if m.group(2) == "u" else "Half-made ") + m.group(1)[0].lower() + m.group(1)[1:]
    m = re.match(r"^(%s) cape$" % "|".join(SKILLS), t)
    if m: return SKILLS[m.group(1)] + " mantle"
    m = re.match(r"^Greater (.*potion)$", t)
    if m: t = "Strong " + m.group(1)
    for k, v in (("Ranging", "Archer's"), ("Attack", "Swordplay"), ("Strength", "Brawn"), ("Defence", "Guard"), ("Magic", "Spellwork"), ("Prayer", "Candle"), ("Hunting", "Trapper's"), ("Climbing", "Climber's"), ("Mining", "Delver's"), ("Seafaring", "Sailor's"), ("Felling", "Feller's")):
        t = re.sub(r"\b%s potion\b" % k, v + " potion", t); t = re.sub(r"\b%s potion\b" % k.lower(), v[0].lower() + v[1:] + " potion", t)
    return prose(t) + dose
STR = re.compile(r'"((?:[^"\\]|\\.)*)"')
def script(line):
    if "create_from_string" in line: return line      # the test that looks for the old words has to know them
    # One word on its own is mostly an id. These are names.
    line = re.sub(r'("(?:name|title)": ")(Goblins?)(")', lambda m: m.group(1) + prose(m.group(2)) + m.group(3), line)
    # Comments are for whoever reads the code. Only what is in quotes changes, and only if it is words and not the name of something.
    def one(m):
        t = m.group(1)
        if " " not in t or "shader_type" in t or t.startswith("res://"): return m.group(0)
        return '"' + spoken(prose(t)) + '"'
    return STR.sub(one, line)
shown = {}
def note(a, b):
    if a != b: shown.setdefault(b[:0] + a, b)
n = 0
for f in sorted(glob.glob(R + "data/items*.json")):
    d = json.load(open(f)); was = json.dumps(d)
    for id, v in d.items():
        a = v["name"]; v["name"] = name(a) if v.get("model") != "helm" else re.sub(r"\b(helmet|helm)$", "kettle hat", name(a)); note(a, v["name"]); v["examine"] = item_texts.text(id, spoken(NOW.get(v["examine"], prose(v["examine"]))))
        item_texts.own(id, v)
    if json.dumps(d) != was:
        n += 1
        if not DRY: json.dump(d, open(f, "w"), indent=1)
files = [R + "data/adventurers.json", R + "tools/make_adventurers.py"] + sorted(glob.glob(R + "scripts/**/*.gd", recursive=True)) + sorted(glob.glob(R + "tests/*_test*.gd")) + [R + "tests/run_tests.gd"]
for f in dict.fromkeys(files):
    s = open(f).read(); out = "\n".join(script(l) if not l.lstrip().startswith("#") else l for l in s.split("\n"))
    if out != s:
        n += 1
        if DRY:
            for a, b in zip(s.split("\n"), out.split("\n")):
                if a != b:
                    for x, y in zip(STR.findall(a), STR.findall(b)): note(x, y)
        else: open(f, "w").write(out)
print(n, "files,", len(shown), "different texts")
if DRY and os.environ.get("REST"):
    old = re.compile(r"\b(%s)\b" % "|".join(SKILLS)); seen = set()
    for f in dict.fromkeys(files):
        for l in open(f).read().split("\n"):
            if l.lstrip().startswith("#"): continue
            for x in STR.findall(script(l)):
                if " " in x and old.search(x) and x not in seen: seen.add(x); m = old.search(x); print("*", os.path.basename(f), "|", x[max(0, m.start() - 45): m.end() + 45])
elif DRY:
    import random
    random.seed(int(os.environ.get("SEED", 1))); L = list(shown.items()); w = os.environ.get("FIND")
    if w: L = [x for x in L if re.search(w, x[0]) or re.search(w, x[1])]
    for a, b in random.sample(L, min(len(L), int(os.environ.get("SHOW", 60)))): print("-", a[:150]); print("+", b[:170])
