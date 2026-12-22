extends Pack
## Shared things that every region pack uses: materials, food, potions, gear, spells, prayers and what they are made from.
## Generated from the design data. Build this pack first.

func _init() -> void: id = "common"

func tables() -> Dictionary: return {
	"LOGS": {
		"bog_oak_logs": [68, 262.0],
		"petrified_logs": [88, 350.0]},
	"ALTARS": {
		"star": [75, 14.0, 99],
		"bond": [88, 18.0, 99]},
	"CROPS": {
		"barley_seed": {"level": 28, "plant": 18.0, "harvest": 20.0, "type": "hops", "gives": "barley", "stage": 90, "n": 3},
		"hops_seed": {"level": 28, "plant": 20.0, "harvest": 22.0, "type": "hops", "gives": "hops", "stage": 100, "n": 3},
		"blackberry_seed": {"level": 12, "plant": 22.0, "harvest": 14.0, "type": "bush", "gives": "blackberry", "stage": 200, "n": 1},
		"cranberry_seed": {"level": 36, "plant": 60.0, "harvest": 36.0, "type": "bush", "gives": "cranberry", "stage": 320, "n": 1},
		"juniper_seed": {"level": 48, "plant": 95.0, "harvest": 55.0, "type": "bush", "gives": "juniper", "stage": 400, "n": 1},
		"ghostfern_seed": {"level": 72, "plant": 118.0, "harvest": 132.0, "type": "herb", "gives": "grimy_ghostfern", "stage": 90, "n": 1},
		"starwort_seed": {"level": 82, "plant": 150.0, "harvest": 168.0, "type": "herb", "gives": "grimy_starwort", "stage": 100, "n": 1},
		"apple_seed": {"level": 27, "plant": 20.0, "harvest": 12.0, "type": "fruit", "gives": "apple", "stage": 900, "n": 1, "check": 1200.0},
		"plum_seed": {"level": 42, "plant": 48.333333333333336, "harvest": 12.0, "type": "fruit", "gives": "plum", "stage": 1100, "n": 1, "check": 2900.0},
		"quince_seed": {"level": 57, "plant": 100.0, "harvest": 12.0, "type": "fruit", "gives": "quince", "stage": 1400, "n": 1, "check": 6000.0},
		"acorn": {"level": 15, "plant": 9.6, "harvest": 0.0, "type": "tree", "gives": "oak_logs", "stage": 600, "n": 1, "check": 480.0},
		"willow_seed": {"level": 30, "plant": 28.0, "harvest": 0.0, "type": "tree", "gives": "willow_logs", "stage": 800, "n": 1, "check": 1400.0},
		"maple_seed": {"level": 45, "plant": 64.0, "harvest": 0.0, "type": "tree", "gives": "maple_logs", "stage": 1100, "n": 1, "check": 3200.0},
		"yew_seed": {"level": 60, "plant": 128.0, "harvest": 0.0, "type": "tree", "gives": "yew_logs", "stage": 1500, "n": 1, "check": 6400.0},
		"elder_seed": {"level": 75, "plant": 220.0, "harvest": 0.0, "type": "tree", "gives": "elder_logs", "stage": 1800, "n": 1, "check": 11000.0}},
	"SPELLS": [
		{"id": "gale", "name": "Gale", "level": 62, "runes": {"star_rune": 1, "death_rune": 1, "air_rune": 5}, "xp": 37.0, "type": "combat", "max": 18, "col": "#e8eef5"},
		{"id": "torrent", "name": "Torrent", "level": 68, "runes": {"star_rune": 1, "death_rune": 1, "water_rune": 5, "air_rune": 5}, "xp": 40.0, "type": "combat", "max": 20, "col": "#3f78e8"},
		{"id": "landslip", "name": "Landslip", "level": 74, "runes": {"star_rune": 1, "death_rune": 1, "earth_rune": 6, "air_rune": 5}, "xp": 43.0, "type": "combat", "max": 22, "col": "#8f6a32"},
		{"id": "wildfire", "name": "Wildfire", "level": 80, "runes": {"star_rune": 1, "death_rune": 1, "fire_rune": 7, "air_rune": 5}, "xp": 46.0, "type": "combat", "max": 24, "col": "#f0501e"},
		{"id": "foreclose", "name": "Foreclose", "level": 88, "runes": {"bond_rune": 2, "star_rune": 2, "death_rune": 2}, "xp": 52.0, "type": "combat", "max": 28, "col": "#6a6a7a"}],
	"PRAYERS": [
		{"id": "steady_hand", "name": "Steady Hand", "level": 46, "drain": 6.0, "group": ["hand"], "icon": "chisel", "steady": 0.5},
		{"id": "second_wind", "name": "Second Wind", "level": 52, "drain": 6.0, "group": ["heal"], "icon": "ruby", "wind": 0.25},
		{"id": "stalwart", "name": "Stalwart", "level": 60, "drain": 26.0, "attack": 1.2, "strength": 1.2, "defence": 1.2, "group": ["atk", "str", "def"], "icon": "sunsteel_platebody"},
		{"id": "far_sight", "name": "Far Sight", "level": 64, "drain": 26.0, "ranged": 1.2, "defence": 1.2, "group": ["atk", "str", "def"], "icon": "elder_longbow"},
		{"id": "deep_lore", "name": "Deep Lore", "level": 68, "drain": 26.0, "magic": 1.2, "defence": 1.2, "spell": 1.04, "group": ["atk", "str", "def"], "icon": "mystic_hat"},
		{"id": "open_account", "name": "Open Account", "level": 82, "drain": 20.0, "refund": 0.1, "group": ["ward"], "icon": "stolen_ledger"}]}

func recipes() -> void:
	DB.recipe("smithing", 78, 55.0, {"copper_ore": 4, "tin_ore": 4, "bell_shard": 1}, "bellmetal_bar", 1, "furnace", [], {"ticks": 5, "event": "smelt", "verb": "smelt", "anim": "use", "sfx": "fire"})
	DB.recipe("smithing", 82, 87.5, {"bellmetal_bar": 1}, "bellmetal_sword", 1, "anvil", ["hammer"], {"ticks": 5, "event": "smith", "verb": "smith", "anim": "smith", "sfx": "smith"})
	DB.recipe("smithing", 81, 87.5, {"bellmetal_bar": 1}, "bellmetal_axe", 1, "anvil", ["hammer"], {"ticks": 5, "event": "smith", "verb": "smith", "anim": "smith", "sfx": "smith"})
	DB.recipe("smithing", 83, 175.0, {"bellmetal_bar": 2}, "bellmetal_pickaxe", 1, "anvil", ["hammer"], {"ticks": 5, "event": "smith", "verb": "smith", "anim": "smith", "sfx": "smith"})
	DB.recipe("smithing", 84, 175.0, {"bellmetal_bar": 2}, "bellmetal_helm", 1, "anvil", ["hammer"], {"ticks": 5, "event": "smith", "verb": "smith", "anim": "smith", "sfx": "smith"})
	DB.recipe("smithing", 84, 175.0, {"bellmetal_bar": 2}, "bellmetal_boots", 1, "anvil", ["hammer"], {"ticks": 5, "event": "smith", "verb": "smith", "anim": "smith", "sfx": "smith"})
	DB.recipe("smithing", 87, 262.5, {"bellmetal_bar": 3}, "bellmetal_shield", 1, "anvil", ["hammer"], {"ticks": 5, "event": "smith", "verb": "smith", "anim": "smith", "sfx": "smith"})
	DB.recipe("smithing", 89, 262.5, {"bellmetal_bar": 3}, "bellmetal_platelegs", 1, "anvil", ["hammer"], {"ticks": 5, "event": "smith", "verb": "smith", "anim": "smith", "sfx": "smith"})
	DB.recipe("smithing", 92, 437.5, {"bellmetal_bar": 5}, "bellmetal_platebody", 1, "anvil", ["hammer"], {"ticks": 5, "event": "smith", "verb": "smith", "anim": "smith", "sfx": "smith"})
	DB.recipe("smithing", 80, 87.5, {"bellmetal_bar": 1}, "bellmetal_arrowtips", 15, "anvil", ["hammer"], {"ticks": 5, "event": "smith", "verb": "smith", "anim": "smith", "sfx": "smith"})
	DB.recipe("smithing", 23, 50.0, {"iron_bar": 2}, "iron_boots", 1, "anvil", ["hammer"], {"ticks": 5, "event": "smith", "verb": "smith", "anim": "smith", "sfx": "smith"})
	DB.recipe("smithing", 38, 75.0, {"steel_bar": 2}, "steel_boots", 1, "anvil", ["hammer"], {"ticks": 5, "event": "smith", "verb": "smith", "anim": "smith", "sfx": "smith"})
	DB.recipe("smithing", 58, 100.0, {"cobalt_bar": 2}, "cobalt_boots", 1, "anvil", ["hammer"], {"ticks": 5, "event": "smith", "verb": "smith", "anim": "smith", "sfx": "smith"})
	DB.recipe("smithing", 78, 125.0, {"verdite_bar": 2}, "verdite_boots", 1, "anvil", ["hammer"], {"ticks": 5, "event": "smith", "verb": "smith", "anim": "smith", "sfx": "smith"})
	DB.recipe("smithing", 93, 150.0, {"sunsteel_bar": 2}, "sunsteel_boots", 1, "anvil", ["hammer"], {"ticks": 5, "event": "smith", "verb": "smith", "anim": "smith", "sfx": "smith"})
	DB.recipe("smithing", 90, 500.0, {"clinker_core": 1, "sunsteel_bar": 3}, "clinker_helm", 1, "anvil", ["hammer"], {"ticks": 5, "event": "smith", "verb": "smith", "anim": "smith", "sfx": "smith"})
	DB.recipe("smithing", 91, 500.0, {"clinker_core": 1, "sunsteel_bar": 3}, "clinker_shield", 1, "anvil", ["hammer"], {"ticks": 5, "event": "smith", "verb": "smith", "anim": "smith", "sfx": "smith"})
	DB.recipe("smithing", 92, 500.0, {"clinker_core": 1, "sunsteel_bar": 4}, "clinker_platelegs", 1, "anvil", ["hammer"], {"ticks": 5, "event": "smith", "verb": "smith", "anim": "smith", "sfx": "smith"})
	DB.recipe("smithing", 94, 1000.0, {"clinker_core": 2, "sunsteel_bar": 5}, "clinker_platebody", 1, "anvil", ["hammer"], {"ticks": 5, "event": "smith", "verb": "smith", "anim": "smith", "sfx": "smith"})
	DB.recipe("smithing", 30, 17.5, {"iron_ore": 1, "charcoal": 2}, "steel_bar", 1, "furnace", [], {"ticks": 5, "event": "smelt", "verb": "smelt", "anim": "use", "sfx": "fire"})
	DB.recipe("smithing", 50, 30.0, {"cobalt_ore": 1, "charcoal": 4}, "cobalt_bar", 1, "furnace", [], {"ticks": 5, "event": "smelt", "verb": "smelt", "anim": "use", "sfx": "fire"})
	DB.recipe("smithing", 70, 37.5, {"verdite_ore": 1, "charcoal": 6}, "verdite_bar", 1, "furnace", [], {"ticks": 5, "event": "smelt", "verb": "smelt", "anim": "use", "sfx": "fire"})
	DB.recipe("smithing", 85, 50.0, {"sunsteel_ore": 1, "charcoal": 8}, "sunsteel_bar", 1, "furnace", [], {"ticks": 5, "event": "smelt", "verb": "smelt", "anim": "use", "sfx": "fire"})
	DB.recipe("crafting", 5, 14.0, {"tallow": 1, "thread": 1}, "candle", 2, "", [], {"verb": "dip"})
	DB.recipe("crafting", 35, 42.0, {"beeswax": 1, "thread": 1}, "wax_candle", 2, "", [], {"verb": "dip"})
	DB.recipe("crafting", 52, 70.0, {"beeswax": 1, "wraith_wick": 1}, "grave_candle", 1, "", [], {"verb": "dip"})
	DB.recipe("crafting", 8, 12.0, {"clay": 1}, "pot", 1, "furnace", [], {"verb": "fire", "anim": "use", "ticks": 3})
	DB.recipe("crafting", 14, 18.0, {"clay": 1}, "pie_dish", 1, "furnace", [], {"verb": "fire", "anim": "use", "ticks": 3})
	DB.recipe("crafting", 12, 14.0, {"limestone": 1}, "stone_brick", 1, "", ["chisel"], {"verb": "cut", "ticks": 2})
	DB.recipe("crafting", 12, 20.0, {"sand": 1, "kelp": 1}, "molten_glass", 1, "furnace", [], {"verb": "melt", "returns": ["bucket"], "anim": "use", "ticks": 3})
	DB.recipe("crafting", 12, 15.0, {"molten_glass": 1}, "vial", 1, "", [], {"verb": "blow", "ticks": 2})
	DB.recipe("crafting", 20, 22.0, {"molten_glass": 1}, "butterfly_jar", 2, "", [], {"verb": "blow", "ticks": 2})
	DB.recipe("crafting", 49, 75.0, {"molten_glass": 1}, "lens", 1, "", [], {"verb": "blow", "ticks": 2})
	DB.recipe("crafting", 34, 50.0, {"molten_glass": 1, "iron_bar": 1, "candle": 1}, "lantern", 1, "", [], {"verb": "make"})
	DB.recipe("crafting", 40, 55.0, {"molten_glass": 1, "leather": 1}, "water_flask", 1, "", [], {"verb": "blow"})
	DB.recipe("crafting", 62, 95.0, {"molten_glass": 2}, "orb", 1, "", [], {"verb": "blow"})
	DB.recipe("crafting", 18, 16.0, {"reeds": 2}, "paper", 4, "", [], {"verb": "press"})
	DB.recipe("crafting", 45, 40.0, {"spidersilk": 1}, "silk_string", 1, "spinning_wheel", [], {"verb": "spin", "anim": "use"})
	DB.recipe("crafting", 22, 40.0, {"gold_bar": 1, "sapphire": 1}, "sapphire_ring", 1, "furnace", [], {"verb": "craft", "anim": "use"})
	DB.recipe("crafting", 29, 55.0, {"gold_bar": 1, "emerald": 1}, "emerald_ring", 1, "furnace", [], {"verb": "craft", "anim": "use"})
	DB.recipe("crafting", 40, 70.0, {"gold_bar": 1, "ruby": 1}, "ruby_ring", 1, "furnace", [], {"verb": "craft", "anim": "use"})
	DB.recipe("crafting", 55, 85.0, {"gold_bar": 1, "diamond": 1}, "diamond_ring", 1, "furnace", [], {"verb": "craft", "anim": "use"})
	DB.recipe("crafting", 80, 150.0, {"gold_bar": 1, "starstone": 1}, "starstone_ring", 1, "furnace", [], {"verb": "craft", "anim": "use"})
	DB.recipe("crafting", 76, 150.0, {"uncut_starstone": 1}, "starstone", 1, "", ["chisel"], {"verb": "cut", "ticks": 2})
	DB.recipe("crafting", 84, 170.0, {"gold_bar": 1, "starstone": 1}, "starstone_amulet", 1, "furnace", [], {"verb": "craft", "anim": "use"})
	DB.recipe("crafting", 62, 70.0, {"eel_skin": 1, "spidersilk": 1}, "eelskin_vambraces", 1, "", ["needle"], {"verb": "sew", "event": "craft"})
	DB.recipe("crafting", 63, 70.0, {"eel_skin": 1, "spidersilk": 1}, "eelskin_coif", 1, "", ["needle"], {"verb": "sew", "event": "craft"})
	DB.recipe("crafting", 66, 140.0, {"eel_skin": 2, "spidersilk": 1}, "eelskin_chaps", 1, "", ["needle"], {"verb": "sew", "event": "craft"})
	DB.recipe("crafting", 68, 210.0, {"eel_skin": 3, "spidersilk": 1}, "eelskin_body", 1, "", ["needle"], {"verb": "sew", "event": "craft"})
	DB.recipe("crafting", 64, 90.0, {"cloth": 2, "spidersilk": 1, "beeswax": 1}, "wick_hat", 1, "", ["needle"], {"verb": "sew", "event": "craft"})
	DB.recipe("crafting", 67, 180.0, {"cloth": 4, "spidersilk": 2, "beeswax": 2}, "wick_robe_bottom", 1, "", ["needle"], {"verb": "sew", "event": "craft"})
	DB.recipe("crafting", 70, 240.0, {"cloth": 5, "spidersilk": 3, "beeswax": 3}, "wick_robe_top", 1, "", ["needle"], {"verb": "sew", "event": "craft"})
	DB.recipe("crafting", 78, 110.0, {"beetle_plate": 1, "spidersilk": 1}, "glasswing_vambraces", 1, "", ["needle", "chisel"], {"verb": "fit", "event": "craft"})
	DB.recipe("crafting", 79, 110.0, {"beetle_plate": 1, "spidersilk": 1}, "glasswing_coif", 1, "", ["needle", "chisel"], {"verb": "fit", "event": "craft"})
	DB.recipe("crafting", 82, 220.0, {"beetle_plate": 2, "spidersilk": 1}, "glasswing_chaps", 1, "", ["needle", "chisel"], {"verb": "fit", "event": "craft"})
	DB.recipe("crafting", 84, 330.0, {"beetle_plate": 3, "spidersilk": 1}, "glasswing_body", 1, "", ["needle", "chisel"], {"verb": "fit", "event": "craft"})
	DB.recipe("crafting", 82, 120.0, {"mirror_shard": 1}, "shard_arrowtips", 25, "", ["chisel"], {"verb": "chip"})
	DB.recipe("crafting", 60, 180.0, {"carved_staff": 1, "orb": 1, "wisp_jar": 1}, "lantern_staff", 1, "", [], {"verb": "assemble"})
	DB.recipe("cooking", 1, 8.0, {"fat": 1}, "tallow", 1, "cook", [], {"ticks": 4, "event": "cook", "verb": "render", "anim": "use", "sfx": "cook"})
	DB.recipe("cooking", 18, 80.0, {"raw_boar": 1}, "boar", 1, "cook", [], {"burn": 50, "ticks": 4, "event": "cook", "verb": "cook", "anim": "use", "sfx": "cook"})
	DB.recipe("cooking", 22, 85.0, {"raw_crab": 1}, "crab", 1, "cook", [], {"burn": 54, "ticks": 4, "event": "cook", "verb": "cook", "anim": "use", "sfx": "cook"})
	DB.recipe("cooking", 27, 90.0, {"raw_rabbit": 1}, "rabbit", 1, "cook", [], {"burn": 58, "ticks": 4, "event": "cook", "verb": "cook", "anim": "use", "sfx": "cook"})
	DB.recipe("cooking", 48, 145.0, {"raw_eel": 1}, "eel", 1, "cook", [], {"burn": 84, "ticks": 4, "event": "cook", "verb": "cook", "anim": "use", "sfx": "cook"})
	DB.recipe("cooking", 58, 160.0, {"raw_pike": 1}, "pike", 1, "cook", [], {"burn": 92, "ticks": 4, "event": "cook", "verb": "cook", "anim": "use", "sfx": "cook"})
	DB.recipe("cooking", 68, 185.0, {"raw_sturgeon": 1}, "sturgeon", 1, "cook", [], {"burn": 97, "ticks": 4, "event": "cook", "verb": "cook", "anim": "use", "sfx": "cook"})
	DB.recipe("cooking", 90, 240.0, {"raw_moonfish": 1}, "moonfish", 1, "cook", [], {"burn": 104, "ticks": 4, "event": "cook", "verb": "cook", "anim": "use", "sfx": "cook"})
	DB.recipe("cooking", 24, 110.0, {"flour": 1, "raw_beef": 1, "potato": 1, "onion": 1}, "miners_pasty", 1, "range", [], {"burn": 60, "returns": ["pot"], "ticks": 4, "event": "cook", "verb": "bake", "anim": "use", "sfx": "cook"})
	DB.recipe("cooking", 28, 120.0, {"raw_rabbit": 1, "potato": 1, "onion": 1}, "trappers_stew", 1, "cook", [], {"burn": 62, "ticks": 4, "event": "cook", "verb": "cook", "anim": "use", "sfx": "cook"})
	DB.recipe("cooking", 34, 135.0, {"pie_dish": 1, "flour": 1, "cabbage": 1, "onion": 1, "potato": 1}, "gardeners_pie", 1, "range", [], {"burn": 66, "returns": ["pot"], "ticks": 4, "event": "cook", "verb": "bake", "anim": "use", "sfx": "cook"})
	DB.recipe("cooking", 36, 140.0, {"bread": 1, "egg": 1, "raw_boar": 1}, "builders_breakfast", 1, "cook", [], {"burn": 68, "ticks": 4, "event": "cook", "verb": "cook", "anim": "use", "sfx": "cook"})
	DB.recipe("cooking", 40, 110.0, {"barley": 1, "honey": 1}, "flapjack", 2, "range", [], {"burn": 70, "returns": ["pot"], "ticks": 4, "event": "cook", "verb": "bake", "anim": "use", "sfx": "cook"})
	DB.recipe("cooking", 45, 90.0, {"maple_sap": 4}, "syrup", 1, "cook", [], {"returns": ["bucket", "bucket", "bucket", "bucket"], "ticks": 4, "event": "cook", "verb": "boil", "anim": "use", "sfx": "cook"})
	DB.recipe("cooking", 46, 160.0, {"raw_herring": 2, "bucket_milk": 1, "potato": 1, "salt": 1}, "chowder", 2, "cook", [], {"burn": 78, "returns": ["bucket"], "ticks": 4, "event": "cook", "verb": "cook", "anim": "use", "sfx": "cook"})
	DB.recipe("cooking", 52, 170.0, {"pie_dish": 1, "flour": 1, "blackberry": 3}, "blackberry_tart", 1, "range", [], {"burn": 82, "returns": ["pot"], "ticks": 4, "event": "cook", "verb": "bake", "anim": "use", "sfx": "cook"})
	DB.recipe("cooking", 66, 210.0, {"cake_mix": 1, "syrup": 1, "plum": 1}, "thinking_cake", 1, "range", [], {"burn": 92, "ticks": 4, "event": "cook", "verb": "bake", "anim": "use", "sfx": "cook"})
	DB.recipe("cooking", 85, 480.0, {"raw_sturgeon": 1, "raw_boar": 1, "plum": 1, "syrup": 1, "bread": 1, "salt": 1}, "hearth_feast", 1, "range", [], {"burn": 99, "ticks": 4, "event": "cook", "verb": "bake", "anim": "use", "sfx": "cook"})
	DB.recipe("cooking", 30, 60.0, {"barley": 2, "hops": 1, "bucket_water": 1}, "ale", 2, "barrel", [], {"returns": ["bucket"], "verb": "brew", "ticks": 4, "sfx": "splash"})
	DB.recipe("cooking", 38, 85.0, {"apple": 4, "bucket_water": 1}, "cider", 2, "barrel", [], {"returns": ["bucket"], "verb": "brew", "ticks": 4, "sfx": "splash"})
	DB.recipe("cooking", 56, 140.0, {"barley": 3, "hops": 2, "syrup": 1, "bucket_water": 1}, "stout", 2, "barrel", [], {"returns": ["bucket"], "verb": "brew", "ticks": 4, "sfx": "splash"})
	DB.recipe("firemaking", 35, 45.0, {"salmon": 1, "charcoal": 1}, "smoked_salmon", 1, "smokehouse", [], {"ticks": 4, "event": "", "verb": "smoke", "anim": "use", "sfx": "fire"})
	DB.recipe("firemaking", 42, 55.0, {"tuna": 1, "charcoal": 1}, "smoked_tuna", 1, "smokehouse", [], {"ticks": 4, "event": "", "verb": "smoke", "anim": "use", "sfx": "fire"})
	DB.recipe("firemaking", 50, 70.0, {"eel": 1, "charcoal": 1}, "smoked_eel", 1, "smokehouse", [], {"ticks": 4, "event": "", "verb": "smoke", "anim": "use", "sfx": "fire"})
	DB.recipe("firemaking", 60, 85.0, {"pike": 1, "charcoal": 1}, "smoked_pike", 1, "smokehouse", [], {"ticks": 4, "event": "", "verb": "smoke", "anim": "use", "sfx": "fire"})
	DB.recipe("firemaking", 70, 100.0, {"sturgeon": 1, "charcoal": 1}, "smoked_sturgeon", 1, "smokehouse", [], {"ticks": 4, "event": "", "verb": "smoke", "anim": "use", "sfx": "fire"})
	DB.recipe("firemaking", 22, 20.0, {"normal_logs": 1}, "charcoal", 1, "kiln", [], {"ticks": 4, "event": "", "verb": "burn", "anim": "use", "sfx": "fire"})
	DB.recipe("firemaking", 22, 30.0, {"oak_logs": 1}, "charcoal", 1, "kiln", [], {"ticks": 4, "event": "", "verb": "burn", "anim": "use", "sfx": "fire"})
	DB.recipe("firemaking", 22, 45.0, {"willow_logs": 1}, "charcoal", 1, "kiln", [], {"ticks": 4, "event": "", "verb": "burn", "anim": "use", "sfx": "fire"})
	DB.recipe("firemaking", 22, 60.0, {"maple_logs": 1}, "charcoal", 1, "kiln", [], {"ticks": 4, "event": "", "verb": "burn", "anim": "use", "sfx": "fire"})
	DB.recipe("firemaking", 22, 85.0, {"yew_logs": 1}, "charcoal", 1, "kiln", [], {"ticks": 4, "event": "", "verb": "burn", "anim": "use", "sfx": "fire"})
	DB.recipe("firemaking", 22, 120.0, {"elder_logs": 1}, "charcoal", 1, "kiln", [], {"ticks": 4, "event": "", "verb": "burn", "anim": "use", "sfx": "fire"})
	DB.recipe("fletching", 14, 20.0, {"oak_logs": 1, "feather": 5}, "float", 10, "", ["knife"], {"verb": "carve"})
	DB.recipe("fletching", 26, 24.0, {"oak_logs": 1, "nails": 2}, "trap_trigger", 5, "", ["knife"], {"verb": "carve"})
	DB.recipe("fletching", 26, 24.0, {"willow_logs": 1}, "garden_stake", 8, "", ["knife"], {"verb": "carve"})
	DB.recipe("fletching", 33, 40.0, {"willow_logs": 2}, "willow_handle", 1, "", ["knife"], {"verb": "carve"})
	DB.recipe("fletching", 63, 110.0, {"yew_logs": 2}, "yew_handle", 1, "", ["knife"], {"verb": "carve"})
	DB.recipe("fletching", 60, 90.0, {"yew_logs": 1}, "carved_staff", 1, "", ["knife"], {"verb": "carve"})
	DB.recipe("fletching", 58, 120.0, {"yew_logs": 1, "steel_bar": 2, "bowstring": 1}, "yew_crossbow", 1, "", ["knife", "hammer"], {"verb": "build"})
	DB.recipe("fletching", 74, 210.0, {"bog_oak_logs": 1, "bellmetal_bar": 1, "silk_string": 1}, "bogoak_crossbow", 1, "", ["knife", "hammer"], {"verb": "build"})
	DB.recipe("fletching", 60, 300.0, {"yew_plank": 4, "sprocket": 3, "silk_string": 1, "cobalt_bar": 2}, "deck_crossbow", 1, "", ["hammer", "saw"], {"verb": "build"})
	DB.recipe("fletching", 39, 30.0, {"steel_arrowtips": 10, "arrow_shaft": 10, "feather": 10}, "steel_bolt", 10, "", [], {"verb": "make", "ticks": 2})
	DB.recipe("fletching", 54, 45.0, {"cobalt_arrowtips": 10, "arrow_shaft": 10, "feather": 10}, "cobalt_bolt", 10, "", [], {"verb": "make", "ticks": 2})
	DB.recipe("fletching", 66, 60.0, {"verdite_arrowtips": 10, "arrow_shaft": 10, "feather": 10}, "verdite_bolt", 10, "", [], {"verb": "make", "ticks": 2})
	DB.recipe("fletching", 76, 75.0, {"sunsteel_arrowtips": 10, "arrow_shaft": 10, "feather": 10}, "sunsteel_bolt", 10, "", [], {"verb": "make", "ticks": 2})
	DB.recipe("fletching", 82, 90.0, {"bellmetal_arrowtips": 10, "arrow_shaft": 10, "feather": 10}, "bellmetal_bolt", 10, "", [], {"verb": "make", "ticks": 2})
	DB.recipe("fletching", 88, 110.0, {"shard_arrowtips": 10, "arrow_shaft": 10, "feather": 10}, "shard_bolt", 10, "", [], {"verb": "make", "ticks": 2})
	DB.recipe("fletching", 80, 200.0, {"headless_arrow": 15, "bellmetal_arrowtips": 15}, "bellmetal_arrow", 15, "", [], {"verb": "attach tips to", "ticks": 2})
	DB.recipe("fletching", 90, 240.0, {"headless_arrow": 15, "shard_arrowtips": 15}, "shard_arrow", 15, "", [], {"verb": "attach tips to", "ticks": 2})
	DB.recipe("herblore", 78, 1.0, {"ghostfern": 1, "vial_water": 1}, "ghostfern_unf", 1, "", [], {"ticks": 1, "verb": "mix", "sfx": "drink"})
	DB.recipe("herblore", 86, 1.0, {"starwort": 1, "vial_water": 1}, "starwort_unf", 1, "", [], {"ticks": 1, "verb": "mix", "sfx": "drink"})
	DB.recipe("herblore", 22, 60.0, {"attack_unf": 1, "mole_claw": 1}, "mining_potion_3", 1, "", [], {"ticks": 2, "event": "brew", "verb": "mix", "sfx": "drink"})
	DB.recipe("herblore", 26, 66.0, {"strength_unf": 1, "frog_spit": 1}, "stinkbait_potion_3", 1, "", [], {"ticks": 2, "event": "brew", "verb": "mix", "sfx": "drink"})
	DB.recipe("herblore", 31, 74.0, {"energy_unf": 1, "charcoal": 1}, "tonic_potion_3", 1, "", [], {"ticks": 2, "event": "brew", "verb": "mix", "sfx": "drink"})
	DB.recipe("herblore", 34, 80.0, {"strength_unf": 1, "leech": 1}, "antidote_potion_3", 1, "", [], {"ticks": 2, "event": "brew", "verb": "mix", "sfx": "drink"})
	DB.recipe("herblore", 56, 122.0, {"hunting_unf": 1, "hag_hair": 1}, "greater_attack_potion_3", 1, "", [], {"ticks": 2, "event": "brew", "verb": "mix", "sfx": "drink"})
	DB.recipe("herblore", 58, 125.0, {"energy_unf": 1, "rime_dust": 1}, "cooling_potion_3", 1, "", [], {"ticks": 2, "event": "brew", "verb": "mix", "sfx": "drink"})
	DB.recipe("herblore", 64, 138.0, {"ranging_unf": 1, "slag_salt": 1}, "greater_strength_potion_3", 1, "", [], {"ticks": 2, "event": "brew", "verb": "mix", "sfx": "drink"})
	DB.recipe("herblore", 70, 150.0, {"magic_unf": 1, "beetle_ichor": 1}, "greater_defence_potion_3", 1, "", [], {"ticks": 2, "event": "brew", "verb": "mix", "sfx": "drink"})
	DB.recipe("herblore", 78, 175.0, {"ghostfern_unf": 1, "bell_dust": 1}, "bell_tonic_potion_3", 1, "", [], {"ticks": 2, "event": "brew", "verb": "mix", "sfx": "drink"})
	DB.recipe("herblore", 86, 200.0, {"starwort_unf": 1, "viper_venom": 1}, "night_eye_potion_3", 1, "", [], {"ticks": 2, "event": "brew", "verb": "mix", "sfx": "drink"})
	DB.recipe("construction", 1, 0.0, {"bog_oak_logs": 1, "coins": 220}, "bog_oak_plank", 1, "sawmill", [], {"ticks": 2, "event": "saw", "verb": "saw", "anim": "use", "sfx": "saw"})
	DB.recipe("crafting", 55, 250.0, {"steel_helm": 1, "spider_fang": 5, "wolf_claw": 5, "hag_hair": 1}, "rhea_helm", 1, "", ["hammer"], {"verb": "assemble"})
