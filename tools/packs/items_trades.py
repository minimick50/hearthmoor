"""Writes data/items_trades.json. Run: python3 tools/packs/items_trades.py"""
import json, os
I = {}
def it(id, name, ex, value, model, col, col2="#6b4a2b", **k): I[id] = dict(name=name, examine=ex, value=value, model=model, col=col, col2=col2, **k)
def eq(slot, req, **b): return dict(slot=slot, req=req, bonus=b)
# ---- seeds and fruit
for i, n, ex, v, c in (("tr_acorn", "Acorn", "Great things, eventually.", 40, "#8a6a3a"), ("tr_willow_seed", "Willow seed", "It is already drooping.", 120, "#8aa85a"), ("tr_maple_seed", "Maple seed", "It comes with its own wing.", 320, "#c8642a"),
    ("tr_yew_seed", "Yew seed", "Dark, slow and very small.", 800, "#7a2a2a"), ("tr_elder_seed", "Elder seed", "It is older than you are.", 1900, "#4a3a6a"), ("tr_kingswood_seed", "Kingswood seed", "It is standing to attention.", 4200, "#a8542a"), ("tr_apple_pip", "Apple pip", "You ate around it.", 50, "#5a3420"), ("tr_pear_pip", "Pear pip", "Like an apple pip, but with standards.", 140, "#3a2a1a"),
    ("tr_quince_pip", "Quince pip", "Nobody is quite sure what it wants to be.", 360, "#c8a02a"), ("tr_cherry_stone", "Cherry stone", "Tinker, tailor, soldier.", 850, "#d8b890"), ("tr_lemon_pip", "Lemon pip", "It has a hard life ahead, and it knows.", 2000, "#e8dc9a")):
    it(i, n, ex + " Plant it in a %s plot." % ("timber" if "seed" in i or i == "tr_acorn" else "fruit"), v, "seeds", c, stack=True)
for i, n, ex, v, c, h in (("apple", "Apple", "One a day, they say, and then do not say what happens.", 20, "#c8342a", 3), ("pear", "Pear", "Ripe for about eleven minutes.", 45, "#a8b83a", 4), ("quince", "Quince", "Do not eat it like that. You will want to eat it like that.", 90, "#e0b830", 5),
    ("cherries", "Cherries", "They come in twos, and they do not like to be parted.", 160, "#9a1a2e", 6), ("lemon", "Lemon", "It looks cheerful. It is not.", 260, "#f0dc3a", 4)): it(i, n, ex, v, "tr_fruit", c, "#4a7a2f", heal=h)
it("apple_pie", "Apple pie", "It is cooling on somebody's windowsill, and the windowsill is you.", 130, "pie", "#d8a050", "#c8342a", heal=10, lifts={"woodcutting": 2, "farming": 2})
it("pear_tart", "Pear tart", "Light on its feet. So are you, for a bit.", 260, "pie", "#e0c070", "#a8b83a", heal=12, lifts={"thieving": 3, "agility": 3})
it("quince_jelly", "Quince jelly", "It steadies the hand. It wobbles so that you do not have to.", 420, "jar", "#e07a2a", "#c8a02a", heal=13, lifts={"crafting": 4, "smithing": 4})
it("cherry_cake", "Cherry cake", "All the cherries have sunk. It is traditional.", 640, "cake", "#c8705a", "#9a1a2e", heal=17, lifts={"fishing": 5, "hunter": 5})
it("lemon_posset", "Lemon posset", "It clears the head, and then the nose.", 900, "bowl", "#f4ecb0", "#f0dc3a", heal=19, lifts={"herblore": 5, "runecraft": 5})
# ---- fire
it("tr_charcoal", "Charcoal", "It was a tree. It has thought about things.", 45, "ore", "#1c1b1f", "#34323a")
for i, n, ex, v, c, c2 in (("tr_popper", "Popper", "It pops.", 90, "#c8a030", "#a83a2a"), ("tr_fizzer", "Fizzer", "It fizzes, and then it pops.", 260, "#80b8e0", "#e8ecf0"), ("tr_comet", "Comet", "Stand back. No, further.", 700, "#4a60d8", "#ff60c0"), ("tr_cathedral", "Cathedral", "It takes up most of the sky, and all of the conversation.", 1500, "#a83a2a", "#ffd040")): it(i, n, ex, v, "tr_firework", c, c2)
# ---- darts
for t, n, c, v, rq, a, r in (("bronze", "Bronze", "#c08a4a", 2, 1, 6, 5), ("iron", "Iron", "#8f8a86", 5, 1, 9, 8), ("steel", "Steel", "#c0c4c8", 14, 5, 13, 13), ("cobalt", "Cobalt", "#7c5cb4", 40, 20, 19, 19), ("verdite", "Verdite", "#34344e", 90, 30, 27, 26), ("sunsteel", "Sunsteel", "#e8b04a", 220, 40, 37, 33)):
    it("tr_%s_tips" % t, n + " dart tips", "Sharp at one end, which is the point.", v, "arrowtips", c, stack=True)
    it("tr_%s_dart" % t, n + " dart", "Throw it. Do not run after it.", v + 3, "thorn_dart", c, "#e8e4d8", stack=True, thrown=True, speed=4, range=6, equip=eq("weapon", {"ranged": rq}, atk_ranged=a, rstr=r))
# ---- birdhouses
for t, n, c, v in (("normal", "Plain", "#a8804e", 20), ("oak", "Oak", "#9a7040", 50), ("willow", "Willow", "#b09a5a", 110), ("maple", "Maple", "#b8683a", 220), ("yew", "Yew", "#7a3f2a", 420), ("elder", "Elder", "#5a4a7a", 850), ("kingswood", "Kingswood", "#a8542a", 1500)): it("tr_house_" + t, n + " birdhouse", "One room, no stairs, good views.", v, "tr_birdhouse", c, "#4a2f1c")
# ---- potions
for p, n, c, v in (("angler", "Angler's potion", "#4aa0b8", 60), ("sneaking", "Sneaking potion", "#5a5a7a", 80), ("workshop", "Workshop potion", "#b87a3a", 160), ("greater_energy", "Greater energy potion", "#e8c040", 340), ("greater_prayer", "Greater prayer potion", "#60e0d0", 520), ("greater_battle", "Battle potion", "#c0302a", 1400)):
    for d in (3, 2, 1): it("%s_potion_%d" % (p, d), "%s(%d)" % (n, d), "%d dose%s. It smells like hard work." % (d, "" if d == 1 else "s"), v * d // 3 + 4, "potion%d" % d, c, potion=p, dose=d)
# ---- runes of two kinds
for p, n, c, c2 in (("mist", "Mist", "#a8c4d8", "#3465d6"), ("dust", "Dust", "#c8b48a", "#8a5a2c"), ("mud", "Mud", "#6a4a2e", "#3465d6"), ("smoke", "Smoke", "#6a6a72", "#d8321f"), ("steam", "Steam", "#d8dce4", "#d8321f"), ("lava", "Lava", "#8a3018", "#ff8030")): it("tr_%s_rune" % p, n + " rune", "Two runes that have agreed to share.", 11, "rune", c, c2, stack=True)
# ---- charms
ch = dict(untradeable=True)
it("tr_ring_forge", "Ring of the forge", "While you wear it, iron never crumbles, and one bar in ten comes out as two.", 900, "ring", "#e8882a", "#a8321a", equip=eq("ring", {}, def_melee=1), **ch)
it("tr_ring_guild", "Guild ring", "Rub it, and stand in front of any orders board that you have been near.", 1200, "ring", "#4aa9e8", "#d8b050", equip=eq("ring", {}, prayer=1), **ch)
it("tr_amulet_harvest", "Amulet of plenty", "One crop in five comes with a friend.", 1800, "amulet", "#5aa848", "#d8b050", equip=eq("neck", {}, def_melee=4, def_ranged=4, def_magic=4), **ch)
it("tr_ring_magpie", "Magpie ring", "It likes shiny things, and it can smell them through rock.", 2600, "ring", "#e8ecf0", "#1a1c24", equip=eq("ring", {}, str=1), **ch)
it("tr_amulet_hush", "Amulet of hush", "Most people look straight past you. It is not personal.", 4200, "amulet", "#3a3a52", "#a8a8c8", equip=eq("neck", {}, def_melee=6, def_ranged=6, def_magic=8), **ch)
# ---- carriers and clothes
it("tr_log_carrier", "Log carrier", "Logs go into it as you chop. It holds 28, and it tips itself out at a bank.", 0, "tr_basket", "#8a6238", "#c89a5a", **ch)
it("tr_creel", "Fish creel", "Fish go into it as you catch them. It holds 28. It will never smell of anything else.", 0, "tr_basket", "#b09a5a", "#6a8aa0", **ch)
it("tr_satchel", "Herb satchel", "Grimy herbs go into it as you pick them. It holds 28.", 0, "bag", "#4a6a3a", "#c8a860", **ch)
it("tr_barrow", "Ore barrow", "Ore and pay dirt go into it as you dig. It holds 28, and it squeaks. Coal has its own sack.", 0, "tr_basket", "#6a6a72", "#a8483a", **ch)
g = " Each piece of the guild's clothes helps you learn a little faster, in everything but fighting."
it("tr_guild_hat", "Guild hat", "It has a pencil behind its own ear." + g, 0, "cap", "#2f5a4a", "#d8b050", equip=eq("head", {}, def_melee=3, def_ranged=3, def_magic=3), **ch)
it("tr_guild_apron", "Guild apron", "Nineteen pockets, all full of string." + g, 0, "leatherbody", "#6a4a2a", "#2f5a4a", equip=eq("body", {}, def_melee=8, def_ranged=8, def_magic=6), **ch)
it("tr_guild_gloves", "Guild gloves", "The thumbs have been replaced." + g, 0, "gloves", "#8a6238", "#2f5a4a", equip=eq("hands", {}, def_melee=2, def_ranged=2, def_magic=2), **ch)
it("tr_guild_boots", "Guild boots", "Something heavy has been dropped on them, and lost." + g, 0, "boots", "#4a3424", "#d8b050", equip=eq("feet", {}, def_melee=3, def_ranged=3, def_magic=2), **ch)
# ---- for people who have outgrown an apprentice's hat
for t, n, wood, c, lv, m, d, v in (("sapphire", "Sapphire staff", "#9a7040", "#3f6ae0", 20, 14, 0, 900), ("emerald", "Emerald staff", "#b09a5a", "#3aa85a", 28, 17, 1, 1900), ("ruby", "Ruby staff", "#b8683a", "#d8323a", 36, 20, 2, 4200), ("diamond", "Diamond staff", "#7a3f2a", "#e8f0f4", 44, 23, 3, 8800), ("starstone", "Starstone staff", "#5a4a7a", "#7a8af0", 58, 28, 5, 22000)):
    it("tr_staff_" + t, n, "The stone does the thinking. The stick does the pointing.", v, "staff", wood, c, speed=5, magic_staff=True, equip=eq("weapon", {"magic": lv}, atk_magic=m, atk_melee=4 + lv // 12, str=5 + lv // 12, **({"mdmg": d} if d else {})))
it("tr_primer", "Primer of small spells", "Chapter one: doors. Chapter two: getting out from under doors.", 700, "book", "#3c55a8", "#e8dcc0", equip=eq("shield", {"magic": 20}, atk_magic=5, def_magic=7, def_melee=2, def_ranged=2))
it("tr_grimoire", "Middling grimoire", "It is trying to be ominous. It is doing its best.", 5200, "book", "#5a2a3a", "#c8a040", equip=eq("shield", {"magic": 42}, atk_magic=9, def_magic=12, def_melee=4, def_ranged=4, prayer=1))
# ---- between plain leather and wolfhide
for p, n, sl, mod, at, de, v in (("vambraces", "Riveted vambraces", "hands", "gloves", 5, 5, 60), ("coif", "Riveted coif", "head", "coif", 5, 7, 60), ("chaps", "Riveted chaps", "legs", "chaps", 7, 10, 110), ("body", "Riveted leather body", "body", "leatherbody", 10, 14, 150)):
    it("tr_riveted_" + p, n, "Leather, but with an opinion about arrows.", v, mod, "#7a4a28", "#c4c8cc", equip=eq(sl, {"ranged": 10, "defence": 10}, atk_ranged=at, def_melee=de, def_ranged=de, def_magic=de))
# ---- odds and ends
for k, n, ex, v, c, c2 in ((0, "Small locked tin", "It rattles.", 60, "#8a8f96", "#c08a4a"), (1, "Locked tin", "It rattles in a more expensive way.", 300, "#6a7a8a", "#c0c4c8"), (2, "Battered strongbox", "Somebody has tried to open it with a horse.", 1400, "#5a4a3a", "#4a6fc8"), (3, "Banded strongbox", "It does not rattle. It is too full.", 5200, "#3a3a44", "#e8b04a")): it("tr_box_%d" % k, n, ex, v, "tr_lockbox", c, c2)
it("hazel_pole", "Hazel pole", "Long, straight, and full of ideas about being something else.", 34, "tr_poles", "#8a6c4c", "#e6d3a0")
it("tr_hurdle", "Hazel hurdle", "A fence that you can carry. Sheep have been known to look at one and give up.", 240, "tr_hurdle", "#8a6c4c", "#a88a5c")
it("hazel_rod", "Hazel rod", "It does the work of a worm rod and a fly rod, and it bends where they'd snap. Fish come in faster on it.", 520, "fly_rod", "#a07a48", "#d8c25a")
it("paydirt", "Pay dirt", "Mud with prospects. Wash it in a trough.", 30, "ore", "#6a5236", "#c8a040")
it("tr_old_bones", "Old bones", "They have been down there long enough to have opinions.", 150, "bigbone", "#c8bc98")
json.dump(I, open(os.path.join(os.path.dirname(__file__), "../../data/items_trades.json"), "w"), indent=1)
print(len(I))
