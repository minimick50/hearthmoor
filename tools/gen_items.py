"""Generates data/items.json, the single list of every item in the game.

Run:  python3 tools/gen_items.py
The Blender script reads this file to know which models and icons to make,
and the game reads it for names, prices, stats and requirements.
"""
import json, os
OUT = os.path.join(os.path.dirname(__file__), "..", "data", "items.json")
items = {}

def add(id, name, examine, value, model, col="#999999", col2="#6b4a2b", **kw):
    assert id not in items, id
    items[id] = dict(name=name, examine=examine, value=value, model=model, col=col, col2=col2, **kw)

def gear(slot, req=None, **bonus):
    return dict(slot=slot, req=req or {}, bonus=bonus)

# ---- metals: id, name, equip level, colour, value multiplier
TIERS = [
    ("bronze", "Bronze", 1, "#a8703a", 1), ("iron", "Iron", 1, "#8d8986", 3),
    ("steel", "Steel", 5, "#c3c8cc", 8), ("cobalt", "Cobalt", 20, "#4a62c4", 22),
    ("verdite", "Verdite", 30, "#4f9a5c", 60), ("sunsteel", "Sunsteel", 40, "#e8a33a", 200)]
ATK = [7, 10, 15, 21, 29, 45]
HELM = [4, 6, 9, 13, 18, 30]; BODY = [15, 21, 32, 46, 65, 82]
LEGS = [8, 11, 17, 24, 33, 51]; SHLD = [7, 10, 15, 22, 31, 50]; ARR = [7, 10, 16, 22, 31, 49]
for i, (t, T, lv, c, m) in enumerate(TIERS):
    a = ATK[i]; rq = {"attack": lv}; dq = {"defence": lv}
    add(f"{t}_dagger", f"{T} dagger", "For arguments at close range.", 10*m, "dagger", c, equip=gear("weapon", rq, atk_melee=int(a*.7), str=int(a*.65)), speed=4)
    add(f"{t}_sword", f"{T} sword", "Pointed end first.", 26*m, "sword", c, equip=gear("weapon", rq, atk_melee=a, str=a-1), speed=4)
    add(f"{t}_battleaxe", f"{T} battleaxe", "It was never meant for trees.", 52*m, "battleaxe", c, equip=gear("weapon", rq, atk_melee=int(a*1.15), str=int(a*1.5)), speed=6)
    add(f"{t}_greatsword", f"{T} greatsword", "It needs both hands and some room.", 80*m, "greatsword", c, equip=gear("weapon", rq, atk_melee=int(a*1.45), str=int(a*1.55)), speed=7, two_handed=True)
    add(f"{t}_helm", f"{T} full helm", "Good against swords, bad for conversation.", 44*m, "helm", c, equip=gear("head", dq, def_melee=HELM[i], def_ranged=HELM[i], def_magic=-1, atk_magic=-6))
    add(f"{t}_platebody", f"{T} platebody", "It turns a blade and holds a dent.", 160*m, "platebody", c, equip=gear("body", dq, def_melee=BODY[i], def_ranged=BODY[i], def_magic=-6, atk_magic=-30, atk_ranged=-10))
    add(f"{t}_platelegs", f"{T} platelegs", "You will hear yourself coming.", 80*m, "platelegs", c, equip=gear("legs", dq, def_melee=LEGS[i], def_ranged=LEGS[i], def_magic=-4, atk_magic=-21, atk_ranged=-7))
    add(f"{t}_shield", f"{T} kiteshield", "Stand behind it.", 68*m, "shield", c, equip=gear("shield", dq, def_melee=SHLD[i], def_ranged=SHLD[i], def_magic=-1, atk_magic=-8))
    add(f"{t}_axe", f"{T} axe", "A woodcutter's axe.", 16*m, "axe", c, equip=gear("weapon", rq, atk_melee=int(a*.6), str=int(a*.7)), speed=5)
    add(f"{t}_pickaxe", f"{T} pickaxe", "Used for mining.", 20*m, "pickaxe", c, equip=gear("weapon", rq, atk_melee=int(a*.55), str=int(a*.6)), speed=5)
    add(f"{t}_arrowtips", f"{T} arrowtips", "I can make some arrows with these.", 1+m, "arrowtips", c, stack=True)
    add(f"{t}_arrow", f"{T} arrow", f"Arrows with {t} heads.", 2+m, "arrow", c, stack=True, equip=gear("ammo", {"ranged": [1,1,5,20,30,40][i]}, rstr=ARR[i]))
    add(f"{t}_bar", f"{T} bar", f"It's a bar of {t}.", 12*m, "bar", c)
add("silver_bar", "Silver bar", "It's a bar of silver.", 100, "bar", "#dfe3ea")
add("gold_bar", "Gold bar", "It's a bar of gold.", 200, "bar", "#f2cf3d")

for id, n, c, v in [("copper_ore","Copper ore","#b8683a",3),("tin_ore","Tin ore","#a9a7a4",3),("iron_ore","Iron ore","#7a3b2a",17),
    ("silver_ore","Silver ore","#d9dde6",50),("coal","Coal","#26262b",40),("gold_ore","Gold ore","#e8c22e",110),
    ("cobalt_ore","Cobalt ore","#3d56b8",162),("verdite_ore","Verdite ore","#458a52",400),("sunsteel_ore","Sunsteel ore","#e79a2d",2200)]:
    add(id, n, "There is metal in there somewhere.", v, "ore", c, "#6d665e")
add("rune_essence", "Rune essence", "Uncharged stone for making runes.", 4, "essence", "#c9ccd6")

# ---- woods
WOODS = [("normal","Logs","","#8a5f35",4,1),("oak","Oak logs","Oak ","#a87a45",15,1),("willow","Willow logs","Willow ","#7d7a48",30,5),
    ("maple","Maple logs","Maple ","#a5522e",60,20),("yew","Yew logs","Yew ","#6e3a26",160,30),("elder","Elder logs","Elder ","#4c6f86",500,40)]
RATK = [8, 14, 20, 29, 47, 69]
for i, (w, logn, pre, c, v, lv) in enumerate(WOODS):
    add(f"{w}_logs", logn, "Logs cut from a tree.", v, "logs", c)
    for k, kn, sp, rng, mul in [("shortbow","shortbow",4,7,1.0),("longbow","longbow",6,10,1.3)]:
        nm = (pre+kn).capitalize()
        add(f"{w}_{k}_u", nm+" (u)", "An unstrung bow. I need a bowstring for this.", v*2+4, k+"_u", c)
        add(f"{w}_{k}", nm, "A bow made for shooting arrows.", v*4+20, k, c, equip=gear("weapon", {"ranged": lv}, atk_ranged=int(RATK[i]*mul)), speed=sp, two_handed=True, range=rng)
add("arrow_shaft","Arrow shaft","A wooden arrow shaft.",1,"shaft","#b58a55",stack=True)
add("headless_arrow","Headless arrow","A wooden arrow shaft with flights attached.",2,"headless","#b58a55",stack=True)
add("bowstring","Bowstring","I need a bow stave to attach this to.",60,"string","#e6dcc0")
add("flax","Flax","I should use this with a spinning wheel.",6,"flax","#7d9ad6")
add("feather","Feather","Used for fly-fishing and making arrows.",2,"feather","#f0eee6",stack=True)

# ---- fish and food
FISH = [("shrimp","Shrimps",3,5,"#e38d74"),("anchovies","Anchovies",2,12,"#8ea6bf"),("sardine","Sardine",4,10,"#93a9b5"),("herring","Herring",5,15,"#6d8fb0"),
    ("trout","Trout",7,25,"#9a9563"),("salmon","Salmon",9,50,"#d9836a"),("tuna","Tuna",10,100,"#50698f"),("lobster","Lobster",12,150,"#b5423a"),
    ("swordfish","Swordfish",14,220,"#6a62a0"),("shark","Shark",20,700,"#7c8794")]
for f, n, heal, v, c in FISH:
    mdl = {"shrimp":"shrimp","lobster":"lobster","swordfish":"swordfish"}.get(f, "fish")
    add("raw_"+f, "Raw "+n.lower(), "It is still looking at you.", v, mdl, c)
    add(f, n, "Done just right, for once.", int(v*1.3)+1, mdl, "#c07a3c", heal=heal)
for f, n, heal, v, c, mdl in [("chicken","chicken",3,3,"#e9b7a2","drumstick"),("beef","beef",4,4,"#b9483f","steak"),("bird","bird",6,14,"#d9a58a","drumstick")]:
    add("raw_"+f, "Raw "+n, "Not like that, you won't.", v, mdl, c); add(f, "Cooked "+n, "Smells better than it looks.", v+3, mdl, "#94562a", heal=heal)
add("burnt_food","Burnt food","Nobody has to know.",1,"steak","#1d1a18")
add("bread","Bread","The crust fights back.",14,"bread","#c98d48",heal=5)
add("bread_dough","Bread dough","Some uncooked dough.",4,"bread","#e9dcb8")
add("cake","Cake","A plain cake.",50,"cake","#d9a55c",heal=12)
add("cake_mix","Uncooked cake","Now all I need to do is cook it.",20,"cake","#efe3c0")
add("wheat","Wheat","Some wheat heads.",3,"flax","#d9b84a")
add("flour","Pot of flour","There is flour in this pot.",10,"pot","#f3efe2")
add("pot","Pot","This pot is empty.",2,"pot","#4a3326")
add("egg","Egg","A nice fresh egg.",4,"egg","#efe2cc")
add("bucket","Bucket","It's a wooden bucket.",2,"bucket","#5a4631")
add("bucket_water","Bucket of water","It's a bucket of water.",6,"bucket","#4f86c9")
add("bucket_milk","Bucket of milk","It's a bucket of milk.",6,"bucket","#f7f7f2")
add("potato","Potato","This would taste better cooked.",4,"round","#b08a50",heal=1); add("baked_potato","Baked potato","A hot, fluffy potato.",12,"round","#8a5c2a",heal=6)
add("onion","Onion","A strong smelling onion.",5,"round","#d7b36a",heal=1)
add("cabbage","Cabbage","It has an opinion about being eaten.",6,"round","#6fae4b",heal=2)
add("strawberry","Strawberry","A freshly picked strawberry.",24,"round","#cf3040",heal=6)

# ---- hides and ranged armour
for h, H, lv, c, v, b in [("leather","Leather",1,"#a87540",10,(2,8,6,4)),("wolfhide","Wolfhide",20,"#77716b",60,(8,20,14,10)),("drakehide","Drakehide",40,"#a03a34",260,(11,33,24,16))]:
    add(h, "Tanned "+h if h!="leather" else "Leather", "A piece of prepared hide.", v, "hide", c)
    rq = {"ranged": lv}; 
    if lv > 1: rq = {"ranged": lv, "defence": lv}
    add(h+"_vambraces", H+" vambraces", "It creaks when you bend.", v*2, "gloves", c, equip=gear("hands", {"ranged": lv}, atk_ranged=b[0], def_melee=b[0], def_ranged=b[0], def_magic=b[0]))
    add(h+"_coif", H+" coif", "Keeps the rain off, and most arrows.", v*2, "coif", c, equip=gear("head", rq, atk_ranged=b[0], def_melee=b[3], def_ranged=b[3], def_magic=b[3]))
    add(h+"_body", H+" body", "It creaks when you bend.", v*5, "leatherbody", c, equip=gear("body", rq, atk_ranged=b[2], def_melee=b[1], def_ranged=b[1], def_magic=b[1]))
    add(h+"_chaps", H+" chaps", "It creaks when you bend.", v*4, "chaps", c, equip=gear("legs", rq, atk_ranged=b[3], def_melee=b[2], def_ranged=b[2], def_magic=b[2]))
add("cowhide","Cowhide","I should take this to the tannery.",6,"hide","#d8cfc2"); add("wolf_pelt","Wolf pelt","I should take this to the tannery.",35,"hide","#5f5a56")
add("drake_hide_raw","Raw drake hide","The scaly rough hide of a drake.",180,"hide","#7c2420")
add("wool","Wool","A sheep is colder because of you.",3,"wool","#ece8df"); add("ball_of_wool","Ball of wool","Spun from sheep's wool.",5,"wool","#d8cfae")
add("thread","Thread","Use with a needle to craft hides.",1,"string","#eee8d5",stack=True)

# ---- tools
for id, n, e, v, c in [("needle","Needle","Used with thread to make clothes.",2,"#d5d8dc"),("knife","Knife","Somebody has kept it sharp.",6,"#c3c8cc"),("hammer","Hammer","Every problem looks smaller with one of these.",2,"#8d8986"),
    ("tinderbox","Tinderbox","Flint, steel and patience.",2,"#9b6b3a"),("chisel","Chisel","Good for detailed crafting.",2,"#b9bec4"),("net","Small fishing net","Useful for catching small fish.",5,"#cbbf98"),
    ("fishing_rod","Fishing rod","Useful for catching sardine or herring.",5,"#8a5f35"),("fly_rod","Fly fishing rod","Useful for catching salmon or trout.",5,"#5f7a3c"),
    ("lobster_pot","Lobster pot","Useful for catching lobsters.",20,"#9c7b4a"),("harpoon","Harpoon","Useful for catching really big fish.",25,"#aab0b6"),("rake","Rake","Use this to clear weeds.",6,"#8d8986"),
    ("spade","Spade","A slightly muddy spade.",3,"#8d8986"),("seed_dibber","Seed dibber","Use this to plant seeds with.",6,"#a8703a"),("shears","Shears","For shearing sheep.",2,"#b9bec4")]:
    add(id, n, e, v, id, c)
add("fishing_bait","Fishing bait","For use with a fishing rod.",3,"seeds","#a86a5a",stack=True)
add("compost","Compost","Good for plants, helps them grow.",20,"bucket","#3b2a1a"); add("weeds","Weeds","A handful of weeds.",1,"herb","#7a8a3a")

# ---- jewellery
for g, G, c, v, b in [("sapphire","Sapphire","#2f57d6",250,dict(atk_magic=10,def_magic=6)),("emerald","Emerald","#24a34b",500,dict(def_melee=7,def_ranged=7,def_magic=7)),
    ("ruby","Ruby","#d0233a",1000,dict(str=10,atk_melee=3)),("diamond","Diamond","#e2f2fb",2000,dict(atk_melee=10,atk_ranged=10,atk_magic=10,str=6,def_melee=6,def_ranged=6,def_magic=6))]:
    add("uncut_"+g, "Uncut "+g, "An uncut gem.", v//2, "uncut", c); add(g, G, "This looks valuable.", v, "gem", c)
    add(g+"_amulet", G+" amulet", "It hums with a faint power.", int(v*1.6), "amulet", "#f2cf3d", c, equip=gear("neck", {}, **b))
add("gold_ring","Gold ring","A valuable ring.",350,"ring","#f2cf3d",equip=gear("ring")); add("gold_amulet","Gold amulet","A plain gold amulet.",350,"amulet","#f2cf3d","#d9b32c",equip=gear("neck"))
add("holy_symbol","Holy symbol","A blessed silver symbol.",300,"amulet","#dfe3ea","#ffffff",equip=gear("neck",{},prayer=8,def_magic=2))

# ---- magic
RUNES = [("air","Air","#dfe6ee",4),("mind","Mind","#e8892c",4),("water","Water","#3465d6",5),("earth","Earth","#8a5a2c",5),("fire","Fire","#d8321f",5),
    ("chaos","Chaos","#e0c02a",70),("nature","Nature","#3aa845",120),("law","Law","#4aa9e8",160),("death","Death","#e9e9e9",190)]
for r, R, c, v in RUNES: add(r+"_rune", R+" rune", "It buzzes faintly in your palm.", v, "rune", "#8f8c86", c, stack=True)
add("staff","Staff","A stick with ambitions.",15,"staff","#7a5230","#b7b2a6",equip=gear("weapon",{},atk_magic=4,atk_melee=2,str=3),speed=5,magic_staff=True)
for r, c in [("air","#dfe6ee"),("water","#3465d6"),("earth","#8a5a2c"),("fire","#e0402a")]:
    add(f"staff_{r}", f"Staff of {r}", f"Supplies endless {r} runes.", 1500, "staff", "#7a5230", c, equip=gear("weapon",{"magic":10},atk_magic=10,atk_melee=4,str=5),speed=5,magic_staff=True,infinite=r+"_rune")
for s, S, lv, c, v, b in [("apprentice","Apprentice",1,"#3c55a8",15,(3,5,4)),("mystic","Mystic",40,"#5a3a86",3000,(6,20,15))]:
    q = {"magic": lv} if lv == 1 else {"magic": lv, "defence": 20}
    add(s+"_hat",S+" hat","The point is the point.",v,"wizhat",c,equip=gear("head",q,atk_magic=b[0],def_magic=b[0]))
    add(s+"_robe_top",S+" robe top","The sleeves are full of static.",v*4,"robetop",c,equip=gear("body",q,atk_magic=b[1],def_magic=b[1]))
    add(s+"_robe_bottom",S+" robe bottom","The sleeves are full of static.",v*3,"robeskirt",c,equip=gear("legs",q,atk_magic=b[2],def_magic=b[2]))

# ---- prayer
add("bones","Bones","They should be put back in the ground.",1,"bone","#e6e0cf"); add("big_bones","Big bones","Whoever owned these was no dancer.",60,"bigbone","#e6e0cf"); add("drake_bones","Drake bones","Still warm in the middle.",1200,"bigbone","#c9a08a")

# ---- herblore
HERBS = [("mossleaf","Mossleaf","#5f8a3a",10),("bitterwort","Bitterwort","#7c9a2e",14),("silverthyme","Silverthyme","#8fb0a0",30),("emberroot","Emberroot","#b5633a",50),("dreamcap","Dreamcap","#8a6ab0",90),("frostbloom","Frostbloom","#7ab8d8",160)]
for h, H, c, v in HERBS:
    add("grimy_"+h,"Grimy "+h,"Mostly mud, so far.",v,"herb","#4b4a2c"); add(h,H,"A useful herb.",v+4,"herb",c)
    add(h+"_seed",H+" seed","Plant in a herb patch.",v//2+2,"seeds",c,stack=True)
for s, n, c, v in [("potato_seed","Potato seed","#c9a86a",1),("onion_seed","Onion seed","#3a3230",2),("cabbage_seed","Cabbage seed","#5f8a3a",3),("strawberry_seed","Strawberry seed","#cf6070",15)]:
    add(s,n,"Plant in an allotment patch.",v,"seeds",c,stack=True)
add("vial","Vial","An empty glass vial.",2,"vial","#cfe3ea"); add("vial_water","Vial of water","A glass vial containing water.",3,"potion3","#7fb4e0")
for id, n, c, v in [("spider_fang","Spider fang","#d9d4c0",5),("goblin_tooth","Goblin tooth","#d9c98a",8),("wolf_claw","Wolf claw","#4a4540",20),("cave_mushroom","Cave mushroom","#9a7ac0",30),("grave_dust","Grave dust","#a8a89a",60),("drake_scale","Drake scale","#b0403a",150)]:
    add(id,n,"An ingredient for potions.",v,{"cave_mushroom":"mushroom","grave_dust":"seeds"}.get(id,"fang"),c)
for p, P, c, v in [("attack","Attack potion","#38b8c8",40),("strength","Strength potion","#d8c23a",60),("defence","Defence potion","#48a84a",90),("energy","Energy potion","#c86ab8",90),("prayer","Prayer potion","#3ac8a0",250),("hunting","Hunting potion","#b8783a",110),("seafaring","Seafaring potion","#3a78c8",220),("ranging","Ranging potion","#58a0e8",300),("magic","Magic potion","#e8b0a0",320)]:
    if p not in ("defence","prayer","seafaring"): add(p+"_unf",P.split()[0]+" potion (unf)","I need another ingredient.",v//3,"potion3",c)
    for d in (3,2,1): add(f"{p}_potion_{d}",f"{P}({d})",f"{d} dose{'s' if d>1 else ''} of {P.lower()}.",v*d//3,f"potion{d}",c,potion=p,dose=d)

# ---- misc and quest
add("coins","Coins","They go further than you think, then they are gone.",1,"coins","#f2cf3d",stack=True)
add("leather_boots","Leather boots","Comfortable leather boots.",12,"boots","#6b4526",equip=gear("feet",{},def_melee=1,def_ranged=1))
add("red_cape","Red cape","A bright red cape.",20,"cape","#b52a2a",equip=gear("cape",{},def_melee=1,def_ranged=1))
add("champion_cape","Champion's cape","Worn by the hero of Hearthmoor.",5000,"cape","#5a2a8a",equip=gear("cape",{},def_melee=6,def_ranged=6,def_magic=6,str=2,prayer=2),untradeable=True)
add("silk","Silk","It's a sheet of silk.",30,"hide","#c84aa8")
add("stolen_ledger","Stolen ledger","The merchant's accounts, a little chewed.",0,"book","#7a2a2a",untradeable=True)
add("crypt_key","Crypt key","A cold iron key. It opens the Hollow Crypt.",0,"key","#7a7f86",untradeable=True)
add("hollow_crown","Hollow crown","The crown of the Hollow King.",0,"crown","#b8a24a",untradeable=True)
add("kingsblade","Kingsblade","The Hollow King's blade, its curse lifted.",120000,"sword","#7fe0d8","#3a2a4a",equip=gear("weapon",{"attack":50},atk_melee=60,str=58),speed=4,untradeable=True)

# ---- construction
FEE = [6, 15, 30, 60, 140, 300]; PLANK_COL = ["#b98d58", "#c99a5a", "#a9a266", "#c4703f", "#8f4f33", "#6f93ab"]
for i, (w, logn, pre, c, v, lv) in enumerate(WOODS):
    add(f"{w}_plank", (pre+"plank").capitalize(), "Sawn and ready for building.", v+FEE[i], "plank", PLANK_COL[i])
add("nails","Nails","Good for holding planks together.",2,"nails","#b9bec4",stack=True)
add("saw","Saw","Good for cutting wood.",10,"saw","#c3c8cc")
add("cloth","Bolt of cloth","Enough for a cushion, a curtain or a sail.",40,"cloth","#c9b98a")
add("stone_brick","Stone brick","A well-cut block of stone.",20,"bar","#a5a199")

# ---- hunter
add("bird_snare","Bird snare","Lay this on the ground to catch birds.",8,"snare","#cbbf98"); add("box_trap","Box trap","Lay this on the ground to catch small animals.",40,"boxtrap","#8a6038")
add("butterfly_net","Butterfly net","Good for catching butterflies.",24,"bfnet","#efe8d0"); add("butterfly_jar","Butterfly jar","It has little holes in the lid.",2,"jar","#cfe3ea","#cfe3ea",stack=True)
add("rope","Rope","A coil of rope.",18,"rope","#c8b484")
for b, B, c, v, what in [("ember","Ember","#e0602a",40,"Attack and Strength"),("azure","Azure","#3a7ae0",80,"Defence"),("frost","Frost","#d8f0fa",140,"Magic"),("dusk","Dusk","#5a3a7a",220,"Hitpoints")]:
    add(f"{b}_wing",f"{B}wing (jar)",f"Release it to lift your {what}." if b!="dusk" else "Release it to heal your wounds.",v,"jar","#cfe3ea",c)
add("stoat_fur","Stoat fur","A small, soft fur.",25,"hide","#a8703f"); add("badger_fur","Badger fur","Thick, striped fur.",70,"hide","#6f6f74"); add("lynx_fur","Lynx fur","A fine spotted winter coat.",160,"hide","#d8d2c4")
add("trapper_cap","Trapper's cap","Animals pay you less attention in this.",80,"coif","#a8703f",equip=gear("head",{"hunter":22},trap=4,def_melee=2,def_ranged=2,def_magic=2))
add("trapper_coat","Trapper's coat","Animals pay you less attention in this.",260,"leatherbody","#6f6f74",equip=gear("body",{"hunter":36},trap=5,def_melee=8,def_ranged=8,def_magic=5))
add("trapper_trousers","Trapper's trousers","Animals pay you less attention in these.",190,"chaps","#6f6f74",equip=gear("legs",{"hunter":33},trap=4,def_melee=5,def_ranged=5,def_magic=3))
add("lynx_cloak","Lynx cloak","You are nearly invisible in the snow.",560,"cape","#d8d2c4",equip=gear("cape",{"hunter":51},trap=6,def_melee=3,def_ranged=3,def_magic=3))
add("marsh_newt","Marsh newt","Slippery, and useful in potions.",45,"newt","#5f8a4a"); add("ember_newt","Ember newt","Warm to the touch.",160,"newt","#e05a24")
add("ferret","Ferret","Bitey, but worth a few coins.",90,"critter","#b08a5a")
add("grey_hopper","Grey hopper","It goes off with a bang if you throw it.",130,"hopper","#9a9a9c",stack=True,equip=gear("weapon",{"ranged":45},atk_ranged=30,rstr=28),speed=4,range=7,thrown=True)
add("red_hopper","Red hopper","It goes off with a very big bang if you throw it.",280,"hopper","#c8402a",stack=True,equip=gear("weapon",{"ranged":55},atk_ranged=48,rstr=42),speed=4,range=8,thrown=True)

# ---- sailing
for s, S, c, v in [("small","Small","#8a6a45",30),("merchant","Merchant","#9a5a30",90),("frozen","Frozen","#8fc0d8",220),("royal","Royal","#c9a23a",480)]:
    add(f"{s}_salvage",f"{S} salvage","Sort through it to see what's inside.",v,"salvage",c,untradeable=True)
add("coconut","Coconut","It takes a knock on a rock to open.",18,"coconut","#6a4526",heal=7)
add("navigator_cape","Navigator's cape","Worn by those who have charted every sea.",5000,"cape","#1f5a8a",equip=gear("cape",{},def_melee=6,def_ranged=6,def_magic=6,rstr=2,prayer=2),untradeable=True)

if __name__ == "__main__":
    json.dump(items, open(OUT, "w"), indent=1)
    print(len(items), "items,", len({i["model"] for i in items.values()}), "item model types")
