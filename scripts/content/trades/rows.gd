extends RefCounted
## Everything in the trades pack that is a table: jobs, trees, places, prices and how to train.
const S := "smithing"

# ---------------------------------------------------------------- orders
## skill: [what Game.note calls it, how the job is worded]
const JOBS := {"woodcutting": ["chop", "Chop %s"], "mining": ["mine", "Mine %s"], "fishing": ["fish", "Catch %s"], "smithing": ["smith", "Smith %s"], "crafting": ["craft", "Make %s"], "fletching": ["fletch", "Fletch %s"],
	"cooking": ["cook", "Cook %s"], "herblore": ["brew", "Brew %s"], "farming": ["harvest", "Harvest %s"], "firemaking": ["light", "Burn %s"], "runecraft": ["rune", "Craft %s"], "thieving": ["steal", "Swap %d things at: %s"],
	"hunter": ["hunt", "Have a visit from %s"], "prayer": ["bury", "Lay %s to rest"], "agility": ["lap", "Finish %d laps of any course"], "construction": ["mend", "Mend %d broken things"]}
const SHOP := [["tr_log_carrier", 25], ["tr_creel", 25], ["tr_satchel", 30], ["tr_barrow", 35], ["Bag of tree seeds", 6], ["tr_box_2", 8], ["advice_1", 14], ["advice_2", 42], ["tr_guild_gloves", 40], ["tr_guild_boots", 40], ["tr_guild_hat", 55], ["tr_guild_apron", 80]]
const BOARDS := [["Hearthmoor", 53, 60], ["Tallowgate", 88, 197], ["Kettlebeck", 207, 197], ["Tamarisk", 362, 80], ["Eaveswick", 409, 385], ["Stiltwick", 59, 291], ["The Laurels", 325, 214]]

# ---------------------------------------------------------------- trees that you plant
## seed: [what it grows into, Farming level, seconds to grow, XP when it is grown, model, what it gives, XP for each]
const TIMBER := {"tr_acorn": ["oak", 15, 600, 420.0, "tree_oak", "oak_logs", 37.5], "tr_willow_seed": ["willow", 30, 840, 1150.0, "tree_willow", "willow_logs", 67.5], "tr_maple_seed": ["maple", 45, 1080, 2500.0, "tree_maple", "maple_logs", 100.0],
	"tr_yew_seed": ["yew", 60, 1320, 4600.0, "tree_yew", "yew_logs", 175.0], "tr_elder_seed": ["elder", 75, 1560, 7800.0, "tree_elder", "elder_logs", 250.0], "tr_kingswood_seed": ["kingswood", 88, 1800, 12500.0, "la_kingswood", "kingswood_logs", 285.0]}
const FRUIT := {"tr_apple_pip": ["apple tree", 22, 660, 760.0, "tr_fruit_0", "apple", 12.0], "tr_pear_pip": ["pear tree", 37, 840, 1650.0, "tr_fruit_1", "pear", 20.0], "tr_quince_pip": ["quince tree", 51, 1020, 3000.0, "tr_fruit_2", "quince", 30.0],
	"tr_cherry_stone": ["cherry tree", 65, 1200, 4900.0, "tr_fruit_3", "cherries", 42.0], "tr_lemon_pip": ["lemon tree", 80, 1440, 8200.0, "tr_fruit_4", "lemon", 58.0]}
## Saves remember these by number, so new ones go at the end.
const PLOTS := [["timber", 31, 67, "Greyoak Forest"], ["timber", 64, 98, "Millbrook Farm"], ["timber", 101, 187, "Tallowgate"], ["timber", 209, 191, "Kettlebeck"], ["timber", 437, 247, "The Verge"],
	["fruit", 40, 101, "Millbrook Farm"], ["fruit", 61, 284, "Stiltwick"], ["fruit", 373, 88, "Tamarisk"], ["fruit", 397, 238, "Damp Landing"], ["fruit", 301, 206, "The Laurels"], ["timber", 296, 216, "The Laurels"]]
const FRUITS := 6
const REGROW := 90.0

# ---------------------------------------------------------------- birdhouses
## item: [Hunter level, XP, seeds that may be left behind]
const HOUSES := {"tr_house_normal": [6, 80.0, ["tr_acorn", "tr_apple_pip"]], "tr_house_oak": [18, 180.0, ["tr_acorn", "tr_apple_pip", "tr_willow_seed"]], "tr_house_willow": [31, 310.0, ["tr_willow_seed", "tr_pear_pip"]],
	"tr_house_maple": [45, 470.0, ["tr_maple_seed", "tr_quince_pip", "tr_pear_pip"]], "tr_house_yew": [60, 690.0, ["tr_yew_seed", "tr_cherry_stone", "tr_maple_seed"]], "tr_house_elder": [74, 950.0, ["tr_elder_seed", "tr_lemon_pip", "tr_yew_seed"]], "tr_house_kingswood": [87, 1250.0, ["tr_kingswood_seed", "tr_elder_seed", "tr_lemon_pip"]]}
const PERCHES := [[20, 50, "Greyoak Forest"], [38, 86, "Millbrook Farm"], [98, 66, "Fenn's Course"], [46, 34, "the Timber Yard"], [80, 172, "Tallowgate"], [60, 306, "the Sallowfen"], [173, 181, "the Coldwood"], [427, 262, "the Verge"]]
const NESTING := 600.0

# ---------------------------------------------------------------- shrines
const SHRINES := [[86, 58, "the Bridge Road"], [15, 66, "Greyoak"], [37, 141, "the Low Road"], [41, 305, "the Sallowfen"], [198, 209, "the Kettle Hills"], [147, 298, "Lantern Wells"], [401, 92, "the Long Dry"], [447, 266, "the Verge"]]
## What can be left at one, best first, and how much it is worth.
const OFFERINGS := {"ash_incense": 2.6, "honey": 1.8, "wax_candle": 1.5, "cherries": 1.5, "candle": 1.0, "apple": 1.0}
const TENDED := 480.0

# ---------------------------------------------------------------- repairs
## Places with three things that break. Each: [model when mended, model when broken, name]
const BROKEN := [["bench", "tr_bench_broken", "bench"], ["cart", "tr_cart_broken", "cart"], ["signpost", "tr_sign_broken", "signpost"]]
const TOWNS := [["Hearthmoor", [[53, 58], [77, 60], [64, 76]]], ["Tallowgate", [[80, 196], [94, 188], [76, 206]]], ["Kettlebeck", [[200, 192], [212, 200], [198, 204]]], ["Stiltwick", [[52, 284], [64, 294], [50, 296]]], ["Tamarisk", [[356, 82], [370, 74], [376, 80]]], ["Eaveswick", [[405, 388], [414, 379], [420, 384]]], ["The Laurels", [[312, 212], [334, 216], [318, 228]]]]
## [Construction level, plank]
const WOODS := [[1, "normal_plank"], [18, "oak_plank"], [32, "willow_plank"], [47, "maple_plank"], [62, "yew_plank"], [77, "elder_plank"], [90, "kingswood_plank"]]

# ---------------------------------------------------------------- fire
const CLAMPS := [[58, 34, "the Timber Yard"], [161, 167, "the Coldwood"], [411, 233, "the Verge"]]
const CLAMP_HOLDS := 24
## firework: [Firemaking level to light it, XP, colours]
const FIREWORKS := {"tr_popper": [12, 34.0, ["#ffd860"]], "tr_fizzer": [34, 90.0, ["#d8e8ff", "#80c0ff"]], "tr_comet": [56, 190.0, ["#40a0ff", "#ff60c0", "#ffffff"]], "tr_cathedral": [78, 340.0, ["#ffd040", "#ff5030", "#60ff90", "#a080ff"]]}

# ---------------------------------------------------------------- boxes, seams, fish
## item: [Thieving level, XP, coins at most, [[item, least, most, weight], ...]]
const BOXES := {"tr_box_0": [8, 60.0, 160, [["bronze_bar", 1, 3, 10], ["uncut_sapphire", 1, 1, 8], ["tr_acorn", 1, 2, 10], ["feather", 10, 40, 10], ["mind_rune", 10, 30, 10]]],
	"tr_box_1": [30, 260.0, 900, [["steel_bar", 2, 5, 10], ["uncut_emerald", 1, 2, 10], ["tr_willow_seed", 1, 2, 10], ["tr_pear_pip", 1, 2, 8], ["chaos_rune", 10, 30, 10], ["scrap_medium", 1, 1, 4]]],
	"tr_box_2": [54, 700.0, 4200, [["cobalt_bar", 3, 6, 10], ["uncut_ruby", 1, 3, 10], ["tr_maple_seed", 1, 2, 10], ["tr_quince_pip", 1, 2, 8], ["death_rune", 10, 40, 10], ["scrap_hard", 1, 1, 4]]],
	"tr_box_3": [77, 1500.0, 15000, [["sunsteel_bar", 2, 4, 10], ["uncut_diamond", 2, 4, 10], ["tr_elder_seed", 1, 2, 9], ["tr_lemon_pip", 1, 2, 8], ["death_rune", 40, 90, 10], ["scrap_elite", 1, 1, 4]]]}
## What the pay seam washes out as: [Mining level, ore, weight]
const WASH := [[1, "coal", 30], [15, "iron_ore", 26], [20, "silver_ore", 16], [40, "gold_ore", 18], [55, "cobalt_ore", 12], [70, "verdite_ore", 8], [85, "sunsteel_ore", 5]]
const SEAMS := [[99, 21], [217, 159]]
## Usual weight of a big one, in tenths of a pound.
const WEIGHTS := {"raw_shrimp": 4, "raw_anchovies": 3, "raw_sardine": 8, "raw_herring": 14, "raw_trout": 62, "raw_salmon": 180, "raw_tuna": 900, "raw_lobster": 95, "raw_swordfish": 1900, "raw_shark": 5200}

# ---------------------------------------------------------------- how to train
## skill: [[level, what to do, where], ...]. Shown in the skill guide.
const WAYS := {
	"attack": [[1, "Fight with something light", "anywhere"], [1, "The Big Ones, with a crowd", "Hattie Bellows, Hearthmoor"], [1, "Hit the training dummies", "Hearthmoor"], [2, "Toll snibs, who don't start it", "off the north road, Hearthmoor"], [1, "The drill floor", "Trades Cellar"], [15, "The Unders, one every five levels", "Orla Tench"], [20, "Sand crabs and rock crabs", "Pincer Beach"], [35, "The Pit", "Tallowgate"], [40, "The rooms that want a fight, in Number Thirteen", "Chandlers' Row, Tallowgate"]],
	"strength": [[1, "The Big Ones, with a crowd", "Hattie Bellows, Hearthmoor"], [1, "Fight with something heavy", "anywhere"], [1, "The drill floor", "Trades Cellar"], [20, "Sand crabs and rock crabs", "Pincer Beach"], [15, "The Unders", "Orla Tench"], [40, "The rooms that want a fight, in Number Thirteen", "Chandlers' Row, Tallowgate"]],
	"defence": [[1, "Fight with a lid on your arm", "anywhere"], [1, "The drill floor", "Trades Cellar"], [20, "Sand crabs and rock crabs", "Pincer Beach"]],
	"hitpoints": [[1, "The Big Ones, with a crowd", "Hattie Bellows, Hearthmoor"], [1, "Any fighting, and the drill floor", "Trades Cellar"], [30, "The Long Stair", "under Hearthmoor"]],
	"ranged": [[1, "The Big Ones, with a crowd", "Hattie Bellows, Hearthmoor"], [1, "Darts, made from bars and feathers", "anvil"], [1, "The drill floor", "Trades Cellar"], [20, "Crabs, from a distance", "Pincer Beach"], [70, "The deck gun, at sea", "your own boat"]],
	"magic": [[1, "Puff, Splash, Pebble and Spark", "anywhere"], [1, "The drill floor", "Trades Cellar"], [15, "Loafcraft: bones into bread", "anywhere"], [22, "Charms at the charm bench", "Trades Cellar"], [35, "Forge Breath", "with ore in your satchel"], [43, "Straighten: logs into planks", "anywhere"], [50, "Greater Gilding", "anywhere"], [45, "Hedge magic, from the other book", "Mother Quickset, Millbrook Farm"], [40, "The Library, in Number Thirteen", "Chandlers' Row, Tallowgate"]],
	"slayer": [[1, "Pages for Captain Rhea", "Hearthmoor"], [1, "The monster book: get to know every creature", "the Log, or this page"], [15, "The Unders", "Orla Tench"], [40, "Contracts", "Hearthmoor"]],
	"prayer": [[1, "Lay bones to rest", "anywhere"], [1, "Tend the wayside shrines", "eight roads"], [20, "Scatter grave dust", "anywhere"], [40, "Read the names out at your own altar", "your house"], [45, "Old bones", "the Unders, level 45 and up"], [50, "The ash altar and incense", "the Roof"], [50, "Bless an arch", "the Viaduct, Kettle Hills"]],
	"mining": [[1, "Copper, tin and raw motestone", "Ironback Mine"], [12, "Iron", "Ironback Mine"], [25, "The pay seam. It gets better as you do", "Ironback and the Slag Heaps"], [20, "Ironback Deep", "the Pithead"], [40, "Fine motestone and gems", "Ironback Deep"], [62, "Hoarstone", "the Roof"], [78, "Starstone", "Starfall"], [92, "Gloam ore", "the Laurels"], [40, "The Boiler Room, in Number Thirteen", "Chandlers' Row, Tallowgate"], [52, "Dusksteel", "Ironback Mine and Frostholm"], [60, "Stone for the Viaduct", "the Viaduct, Kettle Hills"], [67, "Nightsteel and amber", "Cinder Isle and Ironback Deep"]],
	"smithing": [[1, "Dart points, arrowheads and nails", "any anvil"], [1, "Orders", "any orders board"], [27, "Steel, with coal or charcoal", "any furnace"], [40, "The casting shop", "Kettlebeck"], [22, "Wear a ring of the forge", "charm bench"], [47, "Dusksteel", "any anvil"], [66, "Hoarsteel", "any anvil"], [67, "Nightsteel", "any anvil"], [78, "Bellmetal", "any anvil"], [82, "Sunsteel", "any anvil"]],
	"fishing": [[1, "Nets and bait", "Saltwhistle Docks"], [17, "Trout and copperside", "the river"], [37, "Bellclaw, needlenose and grinner", "deep water"], [48, "Perch, sand carp and eel", "warmer places"], [30, "Trawling", "your own boat"], [1, "Whoppers: weigh your biggest", "the anglers' board"], [86, "Dozers and regal copperside", "the Laurels"], [58, "Pike", "the Sallowfen"], [62, "Whiskerfish", "the Verge"], [66, "Sturgeon", "Frostholm"], [80, "Mirror carp", "the Looking Pool, Glassmoor"]],
	"cooking": [[1, "Whatever you catch", "any fire"], [24, "Fruit pies from your own trees", "any range"], [20, "The kitchen", "Tallowgate"], [35, "The Critic", "Snibtown"], [60, "Curries and tagines", "Tamarisk"], [89, "Dozers and champions' stew", "the Laurels"], [40, "The Pantry, in Number Thirteen", "Chandlers' Row, Tallowgate"]],
	"crafting": [[1, "Knit in Old Jack's Yard", "north-east Hearthmoor"], [1, "Leather and wool", "anywhere"], [4, "Gold jewellery, for charms", "furnace"], [17, "Gems", "with a chisel"], [18, "Hurdles, out of hazel poles", "anywhere"], [36, "Pots", "Tamarisk"], [20, "Glass", "the Glassmoor"], [32, "Silkweave", "Greyoak"], [10, "Rivets in leather", "anywhere"], [56, "Duskweave robes", "a loom"], [57, "Hides from hotter and colder places", "anywhere"], [72, "Glass orbs, and glasswing armour", "the Glassmoor"], [80, "Starstones", "with a chisel"]],
	"fletching": [[1, "Needles in Old Jack's Yard", "north-east Hearthmoor"], [1, "Arrows", "anywhere"], [4, "Bows", "anywhere"], [8, "Birdhouses", "anywhere"], [10, "Darts", "anywhere"], [22, "A hazel rod, to fish with. It does the work of two", "anywhere"], [24, "Staffs with a gem in the end", "anywhere"], [62, "Thorn darts", "the Verge"], [88, "Kingswood bows", "the Laurels"], [52, "Dusksteel skewers and arrows", "anywhere"], [62, "Yew bows", "anywhere"], [77, "Elder bows", "anywhere"]],
	"woodcutting": [[1, "Trees", "everywhere"], [15, "Trees you raised yourself", "six timber plots"], [18, "Hazel, for poles", "west of Saltwhistle Docks, and outside Tallowgate"], [27, "Willows", "Willow Pond"], [50, "Larch", "the Roof"], [57, "Yews", "Greyoak"], [82, "Kingswood", "the Laurels"], [88, "Petrified trees", "the Stone Orchard"], [94, "Great laurels", "the Laurels"], [66, "Heartvines", "the Great Temple, on the Verge"], [68, "Bog oaks", "Stiltwick, in the Sallowfen"], [72, "Elders", "Snibtown and the Elder Hollow"]],
	"firemaking": [[1, "Light logs", "anywhere"], [1, "Stoke a fire that's already lit", "any fire"], [10, "Burn charcoal", "three charcoal clamps"], [12, "Make and launch fireworks", "anywhere"], [20, "Light the street lamps", "Tallowgate"], [50, "Beacons and the ash altar", "the Roof"], [40, "The Boiler Room, in Number Thirteen", "Chandlers' Row, Tallowgate"], [60, "The lime kiln", "the Viaduct, Kettle Hills"]],
	"farming": [[1, "Shear the sheep in Old Jack's Yard", "north-east Hearthmoor"], [1, "Vegetables and herbs", "every farm"], [15, "Raise a timber tree, and look in on it", "six plots"], [22, "Raise a fruit tree", "five plots"], [20, "Honey", "Greyoak"], [80, "The Black Orchard", "the Forfeit"], [85, "Golden onions and evenbells", "the Laurels"], [40, "The Glasshouse, in Number Thirteen", "Chandlers' Row, Tallowgate"], [58, "Moonfern and frostbloom", "every farm"], [65, "Cherry trees", "four plots"]],
	"herblore": [[1, "Clean herbs", "anywhere"], [2, "Draughts", "any fire or range"], [17, "Angler's draught, and one for sneaking", "any fire or range"], [45, "Workshop draught", "any fire or range"], [56, "Greater draughts", "anywhere"], [88, "Battle draught", "anywhere"], [91, "Laurel cordial and evening draught", "anywhere"], [40, "The Glasshouse, in Number Thirteen", "Chandlers' Row, Tallowgate"]],
	"runecraft": [[1, "Breeze motes, and four more kinds by level 13", "the mote wells"], [6, "Motes that are two kinds at once", "the mote wells"], [22, "Charms", "charm bench, Trades Cellar"], [40, "Fine motestone", "Ironback Deep"], [75, "Star motes", "the Inverted Tower"], [82, "Dusk motes", "the Laurels"], [88, "Bond motes", "the Forfeit"], [40, "The Library, in Number Thirteen", "Chandlers' Row, Tallowgate"], [50, "Keystones", "the Viaduct, Kettle Hills"], [62, "Hush motes", "the altars"]],
	"agility": [[1, "Fenn's course", "over the river"], [1, "The Rungs: touch the lit post", "Trades Cellar"], [30, "The sledge run", "the Roof"], [30, "Rooftops and races", "Tamarisk"], [45, "The ice tunnel", "Frostholm"], [52, "The Long Way Round", "the Verge"], [52, "Geyser steps", "the Kettle Hills"], [75, "The Constitutional, faster from 90", "the Laurels"], [40, "The Long Gallery, in Number Thirteen", "Chandlers' Row, Tallowgate"], [60, "Work on the scaffolding", "the Viaduct, Kettle Hills"]],
	"thieving": [[1, "Pockets and stalls", "every town"], [8, "Locked tins", "found while working"], [20, "Clerks on their lunch", "Tallowgate"], [38, "Nan's vault", "Bandit Hollow"], [50, "Wall safes", "Tallowgate"], [78, "Strongboxes", "the Glassmoor and the Forfeit"], [82, "Retired knights, and Fingers Mabel at 93", "the Laurels"], [40, "The Long Gallery, in Number Thirteen", "Chandlers' Row, Tallowgate"], [62, "The gem stall", "Hearthmoor and Tallowgate"], [68, "Courtiers", "the Waiting City"], [70, "Foundry inspectors", "Kettlebeck"]],
	"hunter": [[1, "Bird tables, hat boxes, stoves and baths", "every region"], [5, "Moths, after dark", "the moor, by night"], [6, "Birdhouses to let", "eight perches"], [17, "Fox trails", "Greyoak"], [52, "Wisps", "the Sallowfen"], [83, "Velvet hares and gentleman badgers", "the Laurels"], [60, "Red sneezers", "Cinder Isle"], [67, "Painted newts and pocket gliders", "the Verge"], [74, "Small glass beetles", "the Looking Pool, Glassmoor"]],
	"construction": [[1, "Repairs for people", "Hob, in the Trades Cellar"], [1, "Rooms and furniture", "your house"], [30, "Better boats", "Saltwhistle Docks"], [50, "The lift", "the Kettle Hills"], [80, "Six statues for the avenue", "the Laurels"], [40, "The Boiler Room, in Number Thirteen", "Chandlers' Row, Tallowgate"], [60, "Build a bridge, and then keep it up", "the Viaduct, Kettle Hills"]],
	"noticing": [[1, "Look closely at anything for the first time", "everywhere"], [1, "I spy, with Iris Peep", "the south road, Hearthmoor"], [1, "Small things that somebody dropped", "anywhere you walk"], [1, "The first visit to a new place", "everywhere"], [1, "The odd corners", "27 of them, all round the moor"], [10, "Under your foot, while you fell, dig or fish", "anywhere"]],
	"sailing": [[1, "Errands and charts", "any port"], [1, "Flotsam, hauled in with a boat hook", "at sea"], [15, "Wrecks and races", "at sea"], [20, "Trawl the shoals. It needs level 35 Angling too", "west of Coconut Key"], [20, "A crew, who all help with something", "the ports"], [55, "The Southern Deep", "with a deck gun"]]}

# ---------------------------------------------------------------- looks and rows
const LOOKS := {
	"tr_bettany": {"skin": "#8a5a3c", "hair": "#2a1c14", "shirt": "#2f5a4a", "legs": "#3a3a34", "feet": "#241c16", "trim": "#d8b050", "show": [], "parts": ["hair_bun", "bodice", "sleeves", "apron", "skirt", "necklace", "shoes"]},
	"tr_hob": {"skin": "#d8a880", "hair": "#b8602a", "shirt": "#8a6a3a", "legs": "#4a4a54", "feet": "#2a231c", "show": [], "weapon": "bronze_axe", "parts": ["hair_crop", "beard_long", "shirt", "sleeves_short", "forearms", "apron", "trousers", "boots"]},
	"tr_serjeant": {"skin": "#c89070", "hair": "#8a8a90", "shirt": "#7a2a2a", "legs": "#3a3a44", "feet": "#1f1b18", "plate": "#9aa0a6", "head": "#9aa0a6", "show": [], "weapon": "steel_sword", "parts": ["hair_crop", "moust", "plate", "sleeves", "gauntlets", "trousers", "boots"], "hands": "#6a4a2a"}}
const NPCS := {
	"tr_bettany": {"name": "Martha Rule", "examine": "Clerk to the guild. She knows what everybody is supposed to be doing.", "model": "human", "look": "tr_bettany", "options": ["Talk-to", "Orders", "Trade"]},
	"tr_hob": {"name": "Hob Dovetail", "examine": "He's never once put a hammer down where he could find it.", "model": "human", "look": "tr_hob", "options": ["Talk-to", "Job"]},
	"tr_serjeant": {"name": "Serjeant Pell", "examine": "She shouts because the last army she was in was very deaf.", "model": "human", "look": "tr_serjeant", "options": ["Talk-to", "Drill"]}}
const OBJECTS := {
	"hazel": {"name": "Hazel", "model": "hazel", "opt": ["Chop down"], "ex": "One root and a dozen poles. Cut it, and it's back before you've sat down.", "stump": "hazel_cut", "h": 2.3},
	"tr_door": {"name": "Trades Cellar", "model": "stairs_down", "opt": ["Climb-down"], "ex": "ALL TRADES. MIND YOUR HEAD. MIND YOUR MANNERS.", "h": 1.4},
	"tr_board": {"name": "Orders board", "model": "tr_board", "opt": ["Orders", "Trade", "Look-at"], "ex": "Everybody wants something, and most of them want it by Thursday.", "size": [2, 1], "h": 2.2},
	"tr_plot_timber": {"name": "Timber plot", "model": "patch", "opt": ["Look-at"], "ex": "A good deep bed for a tree.", "size": [2, 2], "h": 1.6, "scale": 1.0},
	"tr_plot_fruit": {"name": "Fruit plot", "model": "patch", "opt": ["Look-at"], "ex": "Somebody has already argued about where the shade will fall.", "size": [2, 2], "h": 1.6, "scale": 1.0},
	"tr_perch": {"name": "Perch", "model": "tr_perch", "opt": ["Hang-birdhouse", "Look-at"], "ex": "A post with a hook. The birds are watching it, and pretending not to.", "h": 2.2},
	"tr_shrine": {"name": "Wayside shrine", "model": "tr_shrine", "opt": ["Tend", "Look-at"], "ex": "Whoever it was for, they liked candles.", "h": 1.8},
	"tr_mend": {"name": "Bench", "model": "bench", "opt": ["Look-at"], "ex": "Holding together, for now.", "h": 1.4},
	"tr_clamp": {"name": "Charcoal clamp", "model": "tr_clamp", "opt": ["Load", "Look-at"], "ex": "You burn wood in it very slowly, and it never forgives you for looking away.", "size": [2, 2], "h": 1.6},
	"tr_trough": {"name": "Washing trough", "model": "sluice", "opt": ["Wash"], "ex": "Put mud in, and hope.", "h": 1.2},
	"tr_bench": {"name": "Charm bench", "model": "tr_bench", "opt": ["Enchant"], "ex": "The top is scorched in the shape of somebody's elbows.", "size": [2, 1], "h": 1.3, "station": "runebench"},
	"tr_post": {"name": "Post", "model": "tr_post_off", "opt": ["Touch", "Look-at"], "ex": "When it lights, touch it. That's the whole thing.", "h": 2.0},
	"tr_drill_0": {"name": "Sword dummy", "model": "tr_drill_0", "opt": ["Strike"], "ex": "THRUST!", "h": 1.8}, "tr_drill_1": {"name": "Log on a rope", "model": "tr_drill_1", "opt": ["Strike"], "ex": "HEAVE!", "h": 1.8},
	"tr_drill_2": {"name": "Swinging sack", "model": "tr_drill_2", "opt": ["Strike"], "ex": "BLOCK!", "h": 1.8}, "tr_drill_3": {"name": "Butt", "model": "tr_drill_3", "opt": ["Strike"], "ex": "LOOSE!", "h": 1.8},
	"tr_drill_4": {"name": "Humming stone", "model": "tr_drill_4", "opt": ["Strike"], "ex": "CAST!", "h": 1.8},
	"tr_anglers": {"name": "Anglers' board", "model": "tr_anglers", "opt": ["Read"], "ex": "It's about fish. It's mostly about how big they were.", "h": 2.0}}
const DRILLS := [["attack", "THRUST!"], ["strength", "HEAVE!"], ["defence", "BLOCK!"], ["ranged", "LOOSE!"], ["magic", "CAST!"]]

const DIARY := {"name": "The Trades", "giver": "tr_bettany", "tiers": {
	"easy": {"tasks": [["tr_e1", "Finish an order", {"do": ["order", ""]}], ["tr_e2", "Get a streak of 10 on the Rungs", {"do": ["rungs", "10"]}], ["tr_e3", "Tend 3 shrines", {"do": ["shrine", ""], "n": 3}], ["tr_e4", "Collect the rent on a birdhouse", {"do": ["birdhouse", ""]}], ["tr_e5", "Make some charcoal", {"do": ["charcoal", ""]}]], "rewards": {"items": [["advice_1", 2], ["tr_acorn", 3], ["coins", 3000]]}},
	"medium": {"tasks": [["tr_m1", "Finish 15 orders", {"do": ["order", ""], "n": 15}], ["tr_m2", "Grow a willow", {"do": ["grow", "willow"]}], ["tr_m3", "Mend 12 things for people", {"do": ["mend", ""], "n": 12}], ["tr_m4", "Launch a fizzer", {"do": ["launch", "tr_fizzer"]}], ["tr_m5", "Make a charm", {"do": ["charm", ""]}]], "rewards": {"items": [["advice_2", 2], ["tr_box_2", 2], ["coins", 25000]]}},
	"hard": {"tasks": [["tr_h1", "Finish 50 orders", {"do": ["order", ""], "n": 50}], ["tr_h2", "Grow a cherry tree", {"do": ["grow", "cherry tree"]}], ["tr_h3", "Pick 10 battered strongboxes", {"do": ["box", "tr_box_2"], "n": 10}], ["tr_h4", "Get a streak of 40 on the Rungs", {"do": ["rungs", "40"]}], ["tr_h5", "Finish all eight shrines in one round", {"do": ["shrines", ""]}]], "rewards": {"items": [["advice_2", 8], ["coins", 150000]]}},
	"elite": {"tasks": [["tr_x1", "Finish 150 orders", {"do": ["order", ""], "n": 150}], ["tr_x2", "Grow an elder", {"do": ["grow", "elder"]}], ["tr_x3", "Launch 25 cathedrals", {"do": ["launch", "tr_cathedral"], "n": 25}], ["tr_x4", "Mix a battle draught", {"do": ["brew", "greater_battle_potion_3"]}]], "rewards": {"items": [["advice_2", 20], ["coins", 1000000]]}}}}
