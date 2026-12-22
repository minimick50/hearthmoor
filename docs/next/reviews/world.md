# The world and the long game: full notes

How the numbers were made: bots played private copies of the game tick by tick (6,000 ticks are one hour). They fought with free healing that was counted, wore the best gear for their level in one style, and kept their levels fixed while being measured. Scripts are in `world_work/scripts` (`bot.gd` holds the bots, `verify_probe.gd` repeats the main checks in ten seconds: copy both into `tests/` of a copy, name the second one `probe.gd`, run `probe.sh`). Bots do not rest, get lost or bank, so real players are slower. Anything marked *estimate* was worked out, not played.

## 1. Every area

| Area | What there is to do | Levels | Who lives there |
|---|---|---|---|
| Hearthmoor (town) | Bank, Exchange, 6 shops, forge, bakery ranges, chapel altar, spinning wheel, loom, tanning, 3 stalls, pickpocketing | Thieving 1 to 65, all making skills | Tobin, Marla, Odile, Garrick, Aldous, Maelis, Hesk, Yarrow, Wren, Rhea, 2 bankers, clerk, 3 guards (21), 4 villagers (2) |
| Timber Yard and Your House | Sawmill, house with 7 areas and 20 building spaces, ferrets, 1 yew | Construction 1 to 78, Hunter 27 | Bram |
| Trapper's Camp | Red finches, hunting shop | Hunter 1 | Sable |
| Millbrook Farm | Chickens, cows, sheep, milk, wheat, mill, 4 farming patches, flax | Combat 1 to 5, Farming 1 to 62 | Tansy, 2 farmers (7) |
| Greyoak Forest | Trees up to maple, yew and elder, 4 rats, 4 spiders, stoats, bank chest | Woodcutting 1 to 75, combat 2 to 12, Hunter 23 | nobody |
| Goblin Camp | 6 goblins, 2 brutes | Combat 5 to 20, the ledger quest | nobody |
| Willow Pond | Willows, fishing, herons, marsh newts | Fishing 1 to 30, Hunter 9 and 29 | nobody |
| Saltwhistle Docks | Fishing, range, bank, shipyard, port board | Fishing 1 to 76, Sailing | Merrin, Old Pike |
| Fenn's Course | The only agility course, azurewings, river fishing | Agility 1 to 99 (same six obstacles) | Fenn |
| Ironback Mine | 22 ore rocks and rune essence, furnace, anvil, bank; 3 ogres to the south | Mining 1 to 55, combat 30 to 60 | nobody |
| Bandit Hollow and badger wood | 4 bandit archers, badgers, law altar | Combat 25 to 45, Thieving 55, Hunter 33 | nobody |
| The Ashfields | 7 skeletons, 6 wolves, dungeon stairs, duskwings | Combat 20 to 40 | nobody |
| Rune altars | 9, spread over the island | Runecraft 1 to 65 | nobody |
| The Hollow Depths (dungeon) | Spiders, crawlers, acolytes, shades, 2 golems with rare rocks, 1 drake, a locked chest, the crypt | Combat 8 to 126, Slayer 10, 20, 45, Thieving 45, Mining 55 to 85 | the Hollow King |
| Gull Rock (Sailing 1) | Wagtails, 3 willows, range beside a bank, race | Hunter 19 | Brannick |
| Coconut Key (Sailing 15) | 4 smugglers, grey hoppers, coconuts | Combat 35 to 55, Hunter 53 | Teva |
| Frostholm (Sailing 35) | 5 frost wolves, lynx, cobalt and coal, pines, race nearby | Combat 45 up, Hunter 35 and 51 | Sigrun |
| Cinder Isle (Sailing 55) | Red hoppers, ember newts, 2 verdite rocks, 1 sunsteel rock | Hunter 59 and 63, Mining 70 and 85 | Old Cole (no shop, no job) |
| The sea | 20 charting spots, 12 wrecks, 2 races, 5 port boards | Sailing 1 to 70 | nobody |

Walking times from the town square, running: Timber Yard 8 s, docks 14 s, goblins 16 s, mine 17 s, bandits 16 s, graveyard 16 s. Corner to corner of the main island: 37 s. The main island has 11,387 land tiles, the four islands together 2,570. Only 14% of the main island is more than 6 tiles from something to do (the coast), so it is small rather than empty.

## 2. Every monster

XP per kill is what a melee or ranged player gets in total (5.33 a hitpoint). Value per kill is the average worth of the drops at item value.

| Monster | Level | HP | Attack | Defence | Max hit | Slayer | In the world | Back after | XP a kill | Value a kill | Where | Drops |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Chicken | 1 | 3 | 1 | 1 | 1 | - | 6 | 15 s | 16 | 25 | Millbrook Farm | always bones, raw chicken, feather; egg 25% |
| Cow | 2 | 8 | 1 | 1 | 1 | - | 6 | 18 s | 43 | 11 | Millbrook Farm | always bones, raw beef, cowhide;  |
| Giant rat | 2 | 5 | 2 | 1 | 1 | - | 4 | 15 s | 27 | 2 | Greyoak Forest | always bones; coins 25% |
| Villager | 2 | 7 | 1 | 1 | 1 | - | 4 | 24 s | 37 | 7 | Hearthmoor | always bones; coins 50%, bronze arrow 10%, grimy mossleaf 10% |
| Goblin | 5 | 8 | 4 | 3 | 1 | - | 6 | 21 s | 43 | 15 | Goblin Camp | always bones; coins 29%, bronze sword 4%, bronze kiteshield 3%, goblin tooth 17%, mind rune 7%, water rune 6%, bronze arrow 6%, grimy mossleaf 7%, potato seed 6% |
| Farmer | 7 | 12 | 3 | 8 | 1 | - | 2 | 24 s | 64 | 5 | Millbrook Farm | always bones; coins 40%, potato seed 30% |
| Giant spider | 8 | 12 | 7 | 6 | 2 | - | 8 | 18 s | 64 | 5 | Greyoak Forest (4), dungeon (4) | spider fang 45%, coins 25% |
| Goblin brute | 13 | 18 | 12 | 9 | 3 | - | 2 | 27 s | 96 | 44 | Goblin Camp | always bones; coins 35%, iron battleaxe 4%, iron full helm 4%, goblin tooth 21%, chaos rune 7%, grimy bitterwort 9%, iron arrow 7% |
| Guard | 21 | 22 | 19 | 14 | 4 | - | 3 | 36 s | 117 | 24 | Hearthmoor | always bones; coins 50%, iron bar 8%, steel arrow 12% |
| Skeleton | 22 | 29 | 18 | 17 | 3 | - | 7 | 24 s | 155 | 44 | Graveyard in the Ashfields | always bones; grave dust 26%, coins 26%, iron sword 4%, steel arrow 9%, grimy silverthyme 9%, air rune 9% |
| Cave crawler | 23 | 22 | 16 | 16 | 2 | 10 | 5 | 18 s | 117 | 43 | Dungeon | bitterwort seed 20%, grimy bitterwort 20%, cave mushroom 30%, nature rune 10% |
| Wolf | 25 | 34 | 20 | 18 | 4 | - | 6 | 24 s | 181 | 45 | The Ashfields | always bones, wolf pelt; wolf claw 45% |
| Bandit archer | 28 | 30 | 24 | 18 | 4 | - | 4 | 30 s | 160 | 87 | Bandit Hollow | always bones; coins 40%, steel arrow 20%, willow shortbow 5%, grimy emberroot 8%, emberroot seed 6%, uncut sapphire 5%, steel platebody 2% |
| Hollow acolyte | 33 | 32 | 28 | 20 | 6 | - | 5 | 30 s | 171 | 280 | Dungeon (3 + 2 by the chest) | always bones; chaos rune 19%, death rune 10%, nature rune 10%, law rune 8%, staff of air 2%, staff of fire 2%, grimy dreamcap 6%, coins 29% |
| Hill ogre | 38 | 55 | 30 | 26 | 6 | - | 3 | 30 s | 293 | 209 | South of the Ironback Mine | always big bones; coins 44%, steel battleaxe 5%, cobalt full helm 2%, grimy emberroot 11%, uncut emerald 4%, dreamcap seed 5%, nature rune 11% |
| Smuggler | 41 | 44 | 34 | 28 | 6 | - | 4 | 30 s | 235 | 106 | Coconut Key (Sailing 15) | always bones; coins 38%, silk 10%, rope 10%, bolt of cloth 8%, steel sword 5%, cobalt dagger 3%, grimy dreamcap 6%, death rune 8% |
| Wailing shade | 48 | 44 | 34 | 26 | 6 | 20 | 4 | 24 s | 235 | 244 | Dungeon | grave dust 31%, death rune 14%, grimy dreamcap 14%, cobalt sword 4%, mystic hat 1.0%, coins 26% |
| Frost wolf | 52 | 58 | 44 | 36 | 7 | - | 5 | 27 s | 309 | 139 | Frostholm (Sailing 35) | always big bones, wolf pelt; wolf claw 45%, uncut sapphire 5%, frostbloom seed 3% |
| Basalt golem | 76 | 80 | 60 | 62 | 9 | 45 | 2 | 30 s | 426 | 428 | Dungeon | coal 27%, cobalt ore 22%, verdite ore 9%, uncut ruby 7%, uncut diamond 3%, verdite battleaxe 3%, sunsteel ore 1.1%, coins 27% |
| The Hollow King | 86 | 130 | 62 | 48 | 12 | - | 1 | 36 s | 693 | 6,695 | Hollow Crypt (last quest) | always big bones; kingsblade 3%, coins 34%, death rune 17%, grave dust 13%, verdite platebody 4%, sunsteel full helm 2%, uncut diamond 9%, mystic robe bottom 3%, prayer potion(3) 13% |
| Ember drake | 95 | 105 | 82 | 78 | 13 | - | 1 | 42 s | 560 | 2,316 | Dungeon | always drake bones, raw drake hide; drake scale 33%, coins 33%, verdite platelegs 4%, verdite full helm 5%, sunsteel sword 1.1%, sunsteel bar 2%, frostbloom seed 7%, fire rune 13%, mystic robe top 1.1% |

No monster sits between level 52 and 76, or above 95. Four single monsters in the whole world are above level 52 (two golems, one drake, the king). On the main island without Slayer levels the step is from the ogre (38) to the king (86).

Every monster has one defence number that is used against melee, ranged and magic alike (`combat.gd:45`), so no monster is weak or strong against a style.

## 3. XP an hour by monster (1.5 hour runs, equal-tier gear)

| Monster (level) | melee level 60 | melee level 80 | melee level 99 | ranged level 60 | ranged level 99 |
|---|---|---|---|---|---|
| skeleton (22) | 43,489 XP, 281 kills, waiting 0% | 55,219 XP, 357 kills, waiting 0% | 61,725 XP, 399 kills, waiting 0% | 57,493 XP, 371 kills, waiting 0% | 86,328 XP, 558 kills, waiting 0% |
| ogre (38) | 45,081 XP, 153 kills, waiting 0% | 56,285 XP, 192 kills, waiting 1% | 62,947 XP, 215 kills, waiting 4% | 59,213 XP, 201 kills, waiting 1% | 76,489 XP, 261 kills, waiting 21% |
| shade (48) | 42,512 XP, 181 kills, waiting 0% | 57,130 XP, 243 kills, waiting 0% | 66,621 XP, 284 kills, waiting 0% | 57,379 XP, 245 kills, waiting 0% | 86,929 XP, 371 kills, waiting 1% |
| frost wolf (52) | 42,786 XP, 138 kills, waiting 0% | 55,638 XP, 179 kills, waiting 0% | 64,703 XP, 209 kills, waiting 0% | 57,816 XP, 187 kills, waiting 0% | 88,826 XP, 287 kills, waiting 0% |
| golem (76) | 36,852 XP, 86 kills, waiting 0% | 49,747 XP, 117 kills, waiting 8% | 54,473 XP, 127 kills, waiting 13% | 52,522 XP, 123 kills, waiting 8% | 66,483 XP, 155 kills, waiting 29% |
| drake (95) | 20,520 XP, 37 kills, waiting 42% | 24,497 XP, 43 kills, waiting 50% | 27,236 XP, 49 kills, waiting 56% | 25,744 XP, 46 kills, waiting 52% | 32,097 XP, 57 kills, waiting 66% |
| hollow king (86) | 26,412 XP, 38 kills, waiting 37% | 32,069 XP, 46 kills, waiting 45% | 35,562 XP, 51 kills, waiting 50% | 31,763 XP, 45 kills, waiting 45% | 41,112 XP, 59 kills, waiting 58% |

The level 22 skeletons near town are as good as anything else for XP from level 40 to 99, and hurt least. The three strongest monsters are the worst, mostly because the player waits for them to come back.

## 4. Melee, ranged and magic against the same monsters

Kills an hour, averaged over every monster that all three styles were tested on at that level (golem, drake and king left out because of waiting).

| All combat skills at | Kinds | Melee | Ranged | Magic | Magic as a share of Ranged | Damage taken an hour (melee, ranged, magic) |
|---|---|---|---|---|---|---|
| 1 | 4 | 136 | 222 | 178 | 80% | 539, 592, 688 |
| 10 | 6 | 97 | 117 | 151 | 129% | 752, 1151, 1385 |
| 20 | 11 | 106 | 141 | 141 | 100% | 1447, 1281, 1976 |
| 30 | 11 | 127 | 166 | 147 | 89% | 1077, 1012, 1709 |
| 40 | 10 | 163 | 211 | 171 | 81% | 728, 540, 1105 |
| 50 | 10 | 192 | 248 | 194 | 78% | 624, 447, 799 |
| 60 | 9 | 217 | 291 | 214 | 73% | 471, 367, 692 |
| 70 | 7 | 217 | 281 | 195 | 69% | 466, 322, 687 |
| 80 | 5 | 208 | 274 | 173 | 63% | 560, 354, 701 |
| 90 | 5 | 234 | 286 | 172 | 60% | 506, 251, 572 |
| 99 | 4 | 246 | 324 | 172 | 53% | 356, 248, 546 |

One-hour runs with costs:

```
magic L60 ogre kills/h 149 runes { "air": 0, "fire": 6000, "death": 1200 } value 258000
ranged L60 ogre kills/h 197 arrows shot 1994, a quarter lost 498 worth 100596 sunsteel or 30876 verdite
melee L60 ogre kills/h 150
magic L60 frost_wolf kills/h 133 runes { "air": 0, "fire": 6000, "death": 1200 } value 258000
ranged L60 frost_wolf kills/h 191 arrows shot 1999, a quarter lost 499 worth 100798 sunsteel or 30938 verdite
melee L60 frost_wolf kills/h 136
magic L99 ogre kills/h 158 runes { "air": 0, "fire": 6000, "death": 1200 } value 258000
ranged L99 ogre kills/h 260 arrows shot 1645, a quarter lost 411 worth 83022 sunsteel or 25482 verdite
melee L99 ogre kills/h 214
magic L99 frost_wolf kills/h 143 runes { "air": 0, "fire": 6000, "death": 1200 } value 258000
ranged L99 frost_wolf kills/h 282 arrows shot 1971, a quarter lost 492 worth 99384 sunsteel or 30504 verdite
melee L99 frost_wolf kills/h 205
PROBE DONE
```

Magic: the last combat spell is Fire Blast at 59 (max hit 16), max hit comes from the spell alone (`combat.gd:36`), and no staff is better than the level 10 ones. Ranged is ahead of melee by about a third at every level. Magic earns the best XP up to level 60 because each cast pays XP.

## 5. Every piece of gear and where it comes from

| Slot | Item | Needs | Bonuses | Value | Where from (everything tradeable is also on the Exchange) |
|---|---|---|---|---|---|
| weapon | Staff | - | att magic +4 att melee +2 str +3 | 15 | shop: Maelis' Curios |
| weapon | Bronze axe | Attack 1 | att melee +4 str +4 | 16 | shop: Odile's General Store; shop: Garrick's Forge; Smithing 2 |
| weapon | Bronze battleaxe | Attack 1 | att melee +8 str +10 | 52 | Smithing 11 |
| weapon | Bronze dagger | Attack 1 | att melee +4 str +4 | 10 | Smithing 1 |
| weapon | Bronze greatsword | Attack 1 | att melee +10 str +10 | 80 | Smithing 15 |
| weapon | Bronze pickaxe | Attack 1 | att melee +3 str +4 | 20 | shop: Odile's General Store; shop: Garrick's Forge; Smithing 6 |
| weapon | Bronze sword | Attack 1 | att melee +7 str +6 | 26 | shop: Garrick's Forge; Smithing 5; Goblin 4.3% |
| weapon | Iron axe | Attack 1 | att melee +6 str +7 | 48 | shop: Garrick's Forge; Smithing 16 |
| weapon | Iron battleaxe | Attack 1 | att melee +11 str +15 | 156 | Smithing 25; Goblin brute 4.3% |
| weapon | Iron dagger | Attack 1 | att melee +7 str +6 | 30 | Smithing 15 |
| weapon | Iron greatsword | Attack 1 | att melee +14 str +15 | 240 | Smithing 29 |
| weapon | Iron pickaxe | Attack 1 | att melee +5 str +6 | 60 | shop: Garrick's Forge; Smithing 20 |
| weapon | Iron sword | Attack 1 | att melee +10 str +9 | 78 | shop: Garrick's Forge; Smithing 19; Skeleton 4.3% |
| weapon | Longbow | Ranged 1 | att ranged +10 | 36 | shop: Wren's Bows; Fletching 10 |
| weapon | Oak longbow | Ranged 1 | att ranged +18 | 80 | Fletching 25 |
| weapon | Oak shortbow | Ranged 1 | att ranged +14 | 80 | shop: Wren's Bows; Fletching 20 |
| weapon | Shortbow | Ranged 1 | att ranged +8 | 36 | shop: Wren's Bows; Fletching 5 |
| weapon | Steel axe | Attack 5 | att melee +9 str +10 | 128 | shop: Garrick's Forge; Smithing 31 |
| weapon | Steel battleaxe | Attack 5 | att melee +17 str +22 | 416 | Smithing 40; Hill ogre 5.5% |
| weapon | Steel dagger | Attack 5 | att melee +10 str +9 | 80 | Smithing 30 |
| weapon | Steel greatsword | Attack 5 | att melee +21 str +23 | 640 | Smithing 44 |
| weapon | Steel pickaxe | Attack 5 | att melee +8 str +9 | 160 | shop: Garrick's Forge; Smithing 35 |
| weapon | Steel sword | Attack 5 | att melee +15 str +14 | 208 | shop: Garrick's Forge; Smithing 34; Smuggler 4.8% |
| weapon | Willow longbow | Ranged 5 | att ranged +26 | 140 | Fletching 40 |
| weapon | Willow shortbow | Ranged 5 | att ranged +20 | 140 | shop: Wren's Bows; Fletching 35; Bandit archer 5.0% |
| weapon | Staff of air | Magic 10 | att magic +10 att melee +4 str +5 | 1,500 | shop: Maelis' Curios; Hollow acolyte 1.9% |
| weapon | Staff of earth | Magic 10 | att magic +10 att melee +4 str +5 | 1,500 | shop: Maelis' Curios |
| weapon | Staff of fire | Magic 10 | att magic +10 att melee +4 str +5 | 1,500 | shop: Maelis' Curios; Hollow acolyte 1.9% |
| weapon | Staff of water | Magic 10 | att magic +10 att melee +4 str +5 | 1,500 | shop: Maelis' Curios |
| weapon | Cobalt axe | Attack 20 | att melee +12 str +14 | 352 | shop: Garrick's Forge; Smithing 51 |
| weapon | Cobalt battleaxe | Attack 20 | att melee +24 str +31 | 1,144 | Smithing 60 |
| weapon | Cobalt dagger | Attack 20 | att melee +14 str +13 | 220 | Smithing 50; Smuggler 2.9% |
| weapon | Cobalt greatsword | Attack 20 | att melee +30 str +32 | 1,760 | Smithing 64 |
| weapon | Cobalt pickaxe | Attack 20 | att melee +11 str +12 | 440 | shop: Garrick's Forge; Smithing 55 |
| weapon | Cobalt sword | Attack 20 | att melee +21 str +20 | 572 | Smithing 54; Wailing shade 4.1% |
| weapon | Maple longbow | Ranged 20 | att ranged +37 | 260 | Fletching 55 |
| weapon | Maple shortbow | Ranged 20 | att ranged +29 | 260 | Fletching 50 |
| weapon | Verdite axe | Attack 30 | att melee +17 str +20 | 960 | Smithing 71 |
| weapon | Verdite battleaxe | Attack 30 | att melee +33 str +43 | 3,120 | Smithing 80; Basalt golem 3.3% |
| weapon | Verdite dagger | Attack 30 | att melee +20 str +18 | 600 | Smithing 70 |
| weapon | Verdite greatsword | Attack 30 | att melee +42 str +44 | 4,800 | Smithing 84 |
| weapon | Verdite pickaxe | Attack 30 | att melee +15 str +17 | 1,200 | Smithing 75 |
| weapon | Verdite sword | Attack 30 | att melee +29 str +28 | 1,560 | Smithing 74 |
| weapon | Yew longbow | Ranged 30 | att ranged +61 | 660 | Fletching 70 |
| weapon | Yew shortbow | Ranged 30 | att ranged +47 | 660 | Fletching 65 |
| weapon | Elder longbow | Ranged 40 | att ranged +89 | 2,020 | Fletching 85 |
| weapon | Elder shortbow | Ranged 40 | att ranged +69 | 2,020 | Fletching 80 |
| weapon | Sunsteel axe | Attack 40 | att melee +27 str +31 | 3,200 | Smithing 86 |
| weapon | Sunsteel battleaxe | Attack 40 | att melee +51 str +67 | 10,400 | Smithing 95 |
| weapon | Sunsteel dagger | Attack 40 | att melee +31 str +29 | 2,000 | Smithing 85 |
| weapon | Sunsteel greatsword | Attack 40 | att melee +65 str +69 | 16,000 | Smithing 99 |
| weapon | Sunsteel pickaxe | Attack 40 | att melee +24 str +27 | 4,000 | Smithing 90 |
| weapon | Sunsteel sword | Attack 40 | att melee +45 str +44 | 5,200 | Smithing 89; Ember drake 1.1% |
| weapon | Grey hopper | Ranged 45 | att ranged +30 rstr +28 | 130 | Hunter 53 |
| weapon | Kingsblade | Attack 50 | att melee +60 str +58 | 120,000 | The Hollow King 3.4% |
| weapon | Red hopper | Ranged 55 | att ranged +48 rstr +42 | 280 | Hunter 63 |
| head | Apprentice hat | Magic 1 | att magic +3 def magic +3 | 15 | shop: Maelis' Curios |
| head | Bronze full helm | Defence 1 | def melee +4 def ranged +4 def magic -1 att magic -6 | 44 | shop: Garrick's Forge; Smithing 8 |
| head | Iron full helm | Defence 1 | def melee +6 def ranged +6 def magic -1 att magic -6 | 132 | shop: Garrick's Forge; Smithing 22; Goblin brute 4.3% |
| head | Leather coif | Ranged 1 | att ranged +2 def melee +4 def ranged +4 def magic +4 | 20 | shop: Hesk's Crafts; Crafting 9 |
| head | Steel full helm | Defence 5 | def melee +9 def ranged +9 def magic -1 att magic -6 | 352 | Smithing 37 |
| head | Cobalt full helm | Defence 20 | def melee +13 def ranged +13 def magic -1 att magic -6 | 968 | Smithing 57; Hill ogre 2.2% |
| head | Wolfhide coif | Ranged 20, Defence 20 | att ranged +8 def melee +10 def ranged +10 def magic +10 | 120 | Crafting 33 |
| head | Trapper's cap | Hunter 22 | trap +4 def melee +2 def ranged +2 def magic +2 | 80 | shop: Sigrun's Furs; Crafting 22 |
| head | Verdite full helm | Defence 30 | def melee +18 def ranged +18 def magic -1 att magic -6 | 2,640 | Smithing 77; Ember drake 5.5%; royal salvage 2.2% |
| head | Drakehide coif | Ranged 40, Defence 40 | att ranged +11 def melee +16 def ranged +16 def magic +16 | 520 | Crafting 58 |
| head | Mystic hat | Magic 40, Defence 20 | att magic +6 def magic +6 | 3,000 | Wailing shade 1.0%; 60 Slayer points |
| head | Sunsteel full helm | Defence 40 | def melee +30 def ranged +30 def magic -1 att magic -6 | 8,800 | Smithing 92; The Hollow King 2.2% |
| body | Apprentice robe top | Magic 1 | att magic +5 def magic +5 | 60 | shop: Maelis' Curios |
| body | Bronze platebody | Defence 1 | def melee +15 def ranged +15 def magic -6 att magic -30 att ranged -10 | 160 | shop: Garrick's Forge; Smithing 19 |
| body | Iron platebody | Defence 1 | def melee +21 def ranged +21 def magic -6 att magic -30 att ranged -10 | 480 | shop: Garrick's Forge; Smithing 33 |
| body | Leather body | Ranged 1 | att ranged +6 def melee +8 def ranged +8 def magic +8 | 50 | shop: Hesk's Crafts; Crafting 14 |
| body | Steel platebody | Defence 5 | def melee +32 def ranged +32 def magic -6 att magic -30 att ranged -10 | 1,280 | Smithing 48; Bandit archer 2.0% |
| body | Cobalt platebody | Defence 20 | def melee +46 def ranged +46 def magic -6 att magic -30 att ranged -10 | 3,520 | Smithing 68 |
| body | Wolfhide body | Ranged 20, Defence 20 | att ranged +14 def melee +20 def ranged +20 def magic +20 | 300 | Crafting 42 |
| body | Verdite platebody | Defence 30 | def melee +65 def ranged +65 def magic -6 att magic -30 att ranged -10 | 9,600 | Smithing 88; The Hollow King 4.5% |
| body | Trapper's coat | Hunter 36 | trap +5 def melee +8 def ranged +8 def magic +5 | 260 | shop: Sigrun's Furs; Crafting 36 |
| body | Drakehide body | Ranged 40, Defence 40 | att ranged +24 def melee +33 def ranged +33 def magic +33 | 1,300 | Crafting 63 |
| body | Mystic robe top | Magic 40, Defence 20 | att magic +20 def magic +20 | 12,000 | Ember drake 1.1% |
| body | Sunsteel platebody | Defence 40 | def melee +82 def ranged +82 def magic -6 att magic -30 att ranged -10 | 32,000 | Smithing 99 |
| legs | Apprentice robe bottom | Magic 1 | att magic +4 def magic +4 | 45 | shop: Maelis' Curios |
| legs | Bronze platelegs | Defence 1 | def melee +8 def ranged +8 def magic -4 att magic -21 att ranged -7 | 80 | shop: Garrick's Forge; Smithing 17 |
| legs | Iron platelegs | Defence 1 | def melee +11 def ranged +11 def magic -4 att magic -21 att ranged -7 | 240 | shop: Garrick's Forge; Smithing 31 |
| legs | Leather chaps | Ranged 1 | att ranged +4 def melee +6 def ranged +6 def magic +6 | 40 | shop: Hesk's Crafts; Crafting 7 |
| legs | Steel platelegs | Defence 5 | def melee +17 def ranged +17 def magic -4 att magic -21 att ranged -7 | 640 | Smithing 46 |
| legs | Cobalt platelegs | Defence 20 | def melee +24 def ranged +24 def magic -4 att magic -21 att ranged -7 | 1,760 | Smithing 66 |
| legs | Wolfhide chaps | Ranged 20, Defence 20 | att ranged +10 def melee +14 def ranged +14 def magic +14 | 240 | Crafting 38 |
| legs | Verdite platelegs | Defence 30 | def melee +33 def ranged +33 def magic -4 att magic -21 att ranged -7 | 4,800 | Smithing 86; Ember drake 4.4% |
| legs | Trapper's trousers | Hunter 33 | trap +4 def melee +5 def ranged +5 def magic +3 | 190 | shop: Sigrun's Furs; Crafting 33 |
| legs | Drakehide chaps | Ranged 40, Defence 40 | att ranged +16 def melee +24 def ranged +24 def magic +24 | 1,040 | Crafting 60 |
| legs | Mystic robe bottom | Magic 40, Defence 20 | att magic +15 def magic +15 | 9,000 | The Hollow King 3.4% |
| legs | Sunsteel platelegs | Defence 40 | def melee +51 def ranged +51 def magic -4 att magic -21 att ranged -7 | 16,000 | Smithing 99 |
| shield | Bronze kiteshield | Defence 1 | def melee +7 def ranged +7 def magic -1 att magic -8 | 68 | shop: Garrick's Forge; Smithing 13; Goblin 2.9% |
| shield | Iron kiteshield | Defence 1 | def melee +10 def ranged +10 def magic -1 att magic -8 | 204 | shop: Garrick's Forge; Smithing 27 |
| shield | Steel kiteshield | Defence 5 | def melee +15 def ranged +15 def magic -1 att magic -8 | 544 | Smithing 42 |
| shield | Cobalt kiteshield | Defence 20 | def melee +22 def ranged +22 def magic -1 att magic -8 | 1,496 | Smithing 62 |
| shield | Verdite kiteshield | Defence 30 | def melee +31 def ranged +31 def magic -1 att magic -8 | 4,080 | Smithing 82 |
| shield | Sunsteel kiteshield | Defence 40 | def melee +50 def ranged +50 def magic -1 att magic -8 | 13,600 | Smithing 97 |
| ammo | Bronze arrow | Ranged 1 | rstr +7 | 3 | shop: Wren's Bows; Fletching 1; Goblin 5.8%; Villager 10.0% |
| ammo | Iron arrow | Ranged 1 | rstr +10 | 5 | shop: Wren's Bows; Fletching 15; Goblin brute 7.0% |
| ammo | Steel arrow | Ranged 5 | rstr +16 | 10 | shop: Wren's Bows; Fletching 30; Bandit archer 19.8%; Guard 12.0%; Skeleton 8.7% |
| ammo | Cobalt arrow | Ranged 20 | rstr +22 | 24 | Fletching 45 |
| ammo | Verdite arrow | Ranged 30 | rstr +31 | 62 | Fletching 60 |
| ammo | Sunsteel arrow | Ranged 40 | rstr +49 | 202 | Fletching 75 |
| hands | Leather vambraces | Ranged 1 | att ranged +2 def melee +2 def ranged +2 def magic +2 | 20 | shop: Hesk's Crafts; Crafting 1 |
| hands | Wolfhide vambraces | Ranged 20 | att ranged +8 def melee +8 def ranged +8 def magic +8 | 120 | Crafting 28 |
| hands | Drakehide vambraces | Ranged 40 | att ranged +11 def melee +11 def ranged +11 def magic +11 | 520 | Crafting 57 |
| feet | Leather boots | - | def melee +1 def ranged +1 | 12 | shop: Odile's General Store |
| neck | Diamond amulet | - | att melee +10 att ranged +10 att magic +10 str +6 def melee +6 def ranged +6 def magic +6 | 3,200 | Crafting 70 |
| neck | Emerald amulet | - | def melee +7 def ranged +7 def magic +7 | 800 | Crafting 31 |
| neck | Gold amulet | - |  | 350 | Crafting 8 |
| neck | Holy symbol | - | prayer +8 def magic +2 | 300 | Crafting 16 |
| neck | Ruby amulet | - | str +10 att melee +3 | 1,600 | Crafting 50 |
| neck | Sapphire amulet | - | att magic +10 def magic +6 | 400 | Crafting 24 |
| ring | Gold ring | - |  | 350 | Crafting 5 |
| cape | Champion's cape | - | def melee +6 def ranged +6 def magic +6 str +2 prayer +2 | 5,000 | quest: The Hollow King |
| cape | Navigator's cape | - | def melee +6 def ranged +6 def magic +6 rstr +2 prayer +2 | 5,000 | chart all 20 spots |
| cape | Red cape | - | def melee +1 def ranged +1 | 20 | shop: Odile's General Store |
| cape | Lynx cloak | Hunter 51 | trap +6 def melee +3 def ranged +3 def magic +3 | 560 | Crafting 51 |


Only Grey hopper (45), Kingsblade (50) and Red hopper (55) need a combat level above 40. The Lynx cloak needs Hunter 51 and is for hunting. The ring slot has one item with no effect, the feet slot has one item (+1), gloves exist only for ranged. A bot training Attack, Strength and Defence evenly from a new character reached 10/10/10 after 0.7 h, 20s after 2.0 h, 30s after 4.3 h, 35s after 6.1 h, 40s after 8.7 h and 45s after 12.0 h.

## 6. Quests

| Quest | Steps | Time for a bot that walks for real and "reads" 2 s a line | Reward | Unlocks |
|---|---|---|---|---|
| A Cake for the Reeve | Bring egg, milk, flour | 1.6 to 2.0 min | 300 Cooking XP, 200 coins | Nothing. Marla promises her ranges, but they already work for everyone |
| The Lost Ledger | Kill goblins until one drops it | 0.9 min at level 35, 4.7 min at level 1 with free healing | 250 Attack, Strength, Defence XP, 500 coins | Nothing, but it is needed for the last quest |
| The Hollow King | 5 grave dust from skeletons, then the boss | 8.7 min at level 35 | Champion's cape, 3,000 Hitpoints and Prayer XP, 5,000 coins | The crypt, so the king can be fought again |

Boss fights with real food, 12 tries each (his health was set to full first):

| Attack, Strength, Defence, Hitpoints all at | Gear | 26 trout | 26 lobsters |
|---|---|---|---|
| 25 | steel, melee | 0 of 12 | 0 of 12 |
| 30 | steel, melee | 0 of 12 | 10 of 12 |
| 30 | steel arrows, ranged | 2 of 12 | 12 of 12 |
| 35 | cobalt, melee | 6 of 12 | 12 of 12 |
| 35 | cobalt arrows, ranged | 12 of 12 | 12 of 12 |
| 40 | cobalt, melee | 12 of 12 (175 s) | 12 of 12 (165 s) |
| 40 | sunsteel, melee | 12 of 12 (112 s) | 12 of 12 (108 s) |
| 50 | sunsteel, melee | 12 of 12 (83 s) | 12 of 12 (93 s) |
| 50 | sunsteel arrows, ranged | 12 of 12 (53 s) | 12 of 12 (55 s) |

Monsters never heal, so weaker players can also wear him down: level 15 in steel with 27 trout a trip needed 12 and 15 trips, level 20 needed 5 and 6 and never died.

A brand new character who walks from the square straight to the goblin camp died 10 times out of 12 with the starting gear, 6 of 12 in full iron, 1 of 12 after training to 10/10/10 in iron, 0 of 12 at 20/20/20 in steel. The quest log gives no suggested level.

Quest points: 5 in total, shown on the quest tab, used for nothing. The whole game has about 1,500 words of conversation.

## 7. What is left at combat 40, 70 and 100

| Combat | Reached after (melee bot) | Monsters worth fighting (half your level or more) | New gear still ahead | Story still ahead | New combat unlocks still ahead |
|---|---|---|---|---|---|
| 40 | 6 h | guard, skeleton, crawler, wolf, bandit, acolyte, ogre, smuggler, shade, frost wolf | Sunsteel, drakehide, mystic, elder bow at 40, Kingsblade at 50 | The final boss is beatable now | Spells to 59, prayers to 43, Slayer 45 |
| 70 | about 33 h (*estimate* from measured rates) | ogre, smuggler, shade, frost wolf, 2 golems (Slayer 45), 1 king, 1 drake | none | none | none |
| 100 | about 300 h (*estimate*) | frost wolf, 2 golems, 1 king, 1 drake | none | none | none |

After the last quest: only Marla, Odile and Aldous say something new. Tobin still sends the player to Marla. The king comes back every 36 s and drops the Kingsblade 3.4% of the time, about 30 kills or 36 minutes at level 99.

## 8. The four islands after the first visit

| Island | Only here | Is it better than the main island? |
|---|---|---|
| Gull Rock | Palm wagtails, a race | Wagtails are the best trapping only from Hunter 19 to about 30 (44,000 XP/h at 23 against 41,000 for stoats and 25,000 for herons; at 33 badgers give 65,000 against 53,000). Its range is 6 steps from a bank, handy for cooks (docks 10, bakery 28). Everything in the shop is sold somewhere on the main island except cooked lobster |
| Coconut Key | Smugglers (41), grey hoppers, coconuts, silk in a shop | Grey hoppers 143,000 Hunter XP/h at 65 against 134,000 for badgers |
| Frostholm | Frost wolves (52), lynx, a race | Lynx 91,000 XP/h at Hunter 52 against 97,000 for badgers. Frost wolves are the strongest monster that needs no Slayer apart from the drake and the king. Cobalt and coal 23,000 Mining XP/h against 41,000 for iron near town |
| Cinder Isle | Red hoppers, ember newts | Red hoppers 236,000 Hunter XP/h at 90 against 151,000 for badgers: the best reason to sail this far. Its 3 rocks give 3,800 Mining XP/h, about 38 ores an hour |

Sailing by carrying cargo (real walking to the boards, sails trimmed): 13,500 XP/h at level 1, 33,000 at 15, 53,000 at 35, 73,500 at 55, 101,000 at 65, 115,000 at 99. That is Sailing 35 after about 0.6 h, 45 after 1.2 h, 55 after 2.7 h, so every place in the game can be seen within about three hours of sailing.

Races, repeated without a limit:

```
PORT sailing 35 hull 2 sail 2: xp/h 53123 coins/h 36914 tasks/h 187 trips/h 132
PORT sailing 40 hull 3 sail 2: xp/h 67257 coins/h 48505 tasks/h 252 trips/h 152
PORT sailing 55 hull 3 sail 3: xp/h 73517 coins/h 54321 tasks/h 247 trips/h 167
PORT sailing 65 hull 4 sail 3: xp/h 101357 coins/h 80148 tasks/h 343 trips/h 183
PORT sailing 99 hull 4 sail 3: xp/h 115487 coins/h 83952 tasks/h 364 trips/h 183
PROBE DONE
RACE sound sailing 5 hull 1 sail 1: 102 races/h avg 33.3 s, xp/h 27332 coins/h 25616 medals { "Gold medal": 52 }
RACE sound sailing 25 hull 2 sail 2: 150 races/h avg 22.8 s, xp/h 38770 coins/h 37400 medals { "Gold medal": 75 }
RACE ice sailing 45 hull 3 sail 2: 133 races/h avg 26.5 s, xp/h 131527 coins/h 199076 medals { "Gold medal": 67 }
RACE ice sailing 55 hull 3 sail 3: 146 races/h avg 24.1 s, xp/h 145421 coins/h 218708 medals { "Gold medal": 73 }
RACE ice sailing 65 hull 4 sail 3: 172 races/h avg 20.7 s, xp/h 170994 coins/h 257485 medals { "Gold medal": 86 }
RACE ice sailing 99 hull 4 sail 3: 172 races/h avg 20.6 s, xp/h 187569 coins/h 257571 medals { "Gold medal": 86 }
PROBE DONE
HUMAN RACE sailing 45 hull 2 sail 2, pause 0 ticks a buoy, 0 between races: 83 races/h avg 42.6 s, xp/h 50000 coins/h 75000 { "Silver medal": 42 }
HUMAN RACE sailing 45 hull 3 sail 2, pause 0 ticks a buoy, 0 between races: 98 races/h avg 35.8 s, xp/h 58722 coins/h 88083 { "Silver medal": 49 }
HUMAN RACE sailing 45 hull 3 sail 2, pause 2 ticks a buoy, 8 between races: 72 races/h avg 44.9 s, xp/h 30763 coins/h 36986 { "Silver medal": 1, "Bronze medal": 36 }
HUMAN RACE sailing 65 hull 4 sail 3, pause 2 ticks a buoy, 8 between races: 83 races/h avg 38.3 s, xp/h 50066 coins/h 75099 { "Silver medal": 42 }
PROBE DONE
```

The bank and task board on Frostholm are inside the reach of the frost wolves: a sailor with 20 hitpoints was attacked in 16 of 20 two-minute stops at the bank and 10 of 20 at the board. The other harbours are safe.

## 9. Money

Rooms 59,500 coins, every piece of furniture 44,873, the whole boat 57,283, best melee armour 79,200 and Kingsblade 132,000, ranged set 5,940 (plus 222,200 for 1,000 of the best arrows), magic set 31,570, best axe and pickaxe 7,920. Total 418,000 coins, or 640,000 with the arrows.

Average drops an hour at level 80 melee: king 308,000, drake 102,000, shades 59,000, acolytes 56,000, golems 49,000, ogres 38,000, frost wolves 25,000. Six tenths of the king's value is the Kingsblade.

## 10. How many hours of varied play?

The skill guides list 488 things to unlock. By level band:

| Skill | All | 1-10 | 11-20 | 21-30 | 31-40 | 41-50 | 51-60 | 61-70 | 71-80 | 81-90 | 91-99 | Last new thing |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Agility | 2 | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 15 |
| Attack | 37 | 18 | 6 | 6 | 6 | 1 | 0 | 0 | 0 | 0 | 0 | 50 |
| Construction | 48 | 10 | 6 | 5 | 10 | 7 | 3 | 4 | 3 | 0 | 0 | 78 |
| Cooking | 16 | 8 | 2 | 2 | 2 | 1 | 0 | 0 | 1 | 0 | 0 | 80 |
| Crafting | 30 | 8 | 3 | 4 | 6 | 3 | 4 | 2 | 0 | 0 | 0 | 70 |
| Defence | 33 | 12 | 10 | 4 | 7 | 0 | 0 | 0 | 0 | 0 | 0 | 40 |
| Farming | 10 | 4 | 1 | 1 | 2 | 1 | 0 | 1 | 0 | 0 | 0 | 62 |
| Firemaking | 6 | 1 | 1 | 1 | 0 | 1 | 1 | 0 | 1 | 0 | 0 | 75 |
| Fishing | 10 | 3 | 2 | 1 | 2 | 1 | 0 | 0 | 1 | 0 | 0 | 76 |
| Fletching | 32 | 7 | 3 | 3 | 4 | 3 | 3 | 4 | 3 | 2 | 0 | 85 |
| Herblore | 16 | 3 | 2 | 3 | 2 | 2 | 2 | 2 | 0 | 0 | 0 | 62 |
| Hitpoints | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | - |
| Hunter | 23 | 2 | 3 | 5 | 5 | 1 | 5 | 1 | 1 | 0 | 0 | 80 |
| Magic | 29 | 11 | 2 | 4 | 6 | 3 | 3 | 0 | 0 | 0 | 0 | 59 |
| Mining | 11 | 3 | 2 | 1 | 2 | 0 | 1 | 1 | 0 | 1 | 0 | 85 |
| Prayer | 18 | 6 | 2 | 5 | 4 | 1 | 0 | 0 | 0 | 0 | 0 | 43 |
| Ranged | 32 | 13 | 7 | 3 | 7 | 1 | 1 | 0 | 0 | 0 | 0 | 55 |
| Runecraft | 9 | 4 | 1 | 0 | 1 | 1 | 1 | 1 | 0 | 0 | 0 | 65 |
| Sailing | 18 | 2 | 4 | 2 | 3 | 3 | 1 | 3 | 0 | 0 | 0 | 70 |
| Slayer | 3 | 1 | 1 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | 45 |
| Smithing | 80 | 8 | 13 | 6 | 10 | 6 | 7 | 6 | 7 | 11 | 6 | 99 |
| Strength | 11 | 2 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 94 |
| Thieving | 8 | 3 | 1 | 0 | 1 | 1 | 1 | 1 | 0 | 0 | 0 | 65 |
| Woodcutting | 6 | 1 | 1 | 1 | 0 | 1 | 1 | 0 | 1 | 0 | 0 | 75 |
| **All** | 488 | 131 | 75 | 58 | 81 | 40 | 35 | 27 | 19 | 15 | 7 | |

345 of 488 (71%) come by level 40. 41 come after 70, and 24 of those are Smithing. Levels 70 to 99 hold 94% of the XP.

*Estimate* of the hours, always taking the nearest unlock next. Combat, Slayer, woodcutting, mining, fishing, thieving, agility, hunter and sailing use measured rates; the making skills use ticks per action with goods already bought; prayer, farming, runecraft and construction are rough. A real player needs clearly longer.

```
hours to the last unlock and to 99, by skill
  agility       last new thing at 15 after    0.1 h   level 99 after    725 h
  attack        last new thing at 50 after    4.7 h   level 99 after    284 h
  construction  last new thing at 78 after   11.2 h   level 99 after     78 h
  cooking       last new thing at 80 after    9.3 h   level 99 after     53 h
  crafting      last new thing at 70 after    2.9 h   level 99 after     49 h
  defence       last new thing at 40 after    2.3 h   level 99 after    284 h
  farming       last new thing at 62 after   20.8 h   level 99 after    598 h
  firemaking    last new thing at 75 after    3.5 h   level 99 after     28 h
  fishing       last new thing at 76 after   16.5 h   level 99 after    120 h
  fletching     last new thing at 85 after    7.9 h   level 99 after     29 h
  herblore      last new thing at 62 after    1.6 h   level 99 after     48 h
  hunter        last new thing at 80 after   13.0 h   level 99 after     61 h
  magic         last new thing at 59 after    5.5 h   level 99 after    224 h
  mining        last new thing at 85 after   80.3 h   level 99 after    319 h
  prayer        last new thing at 43 after    1.4 h   level 99 after    362 h
  ranged        last new thing at 55 after    5.3 h   level 99 after    212 h
  runecraft     last new thing at 65 after   28.4 h   level 99 after    777 h
  sailing       last new thing at 70 after    5.3 h   level 99 after     72 h
  slayer        last new thing at 45 after   12.9 h   level 99 after   1889 h
  smithing      last new thing at 99 after   55.9 h   level 99 after     56 h
  strength      last new thing at 40 after    2.3 h   level 99 after    284 h
  thieving      last new thing at 65 after   10.8 h   level 99 after    119 h
  woodcutting   last new thing at 75 after   15.6 h   level 99 after    149 h
  all 99s about 6822 h
   50% of 477 unlocks after 4 h (last: crafting 43)
   60% of 477 unlocks after 8 h (last: firemaking 30)
   70% of 477 unlocks after 14 h (last: cooking 45)
   80% of 477 unlocks after 24 h (last: crafting 60)
   90% of 477 unlocks after 56 h (last: crafting 70)
   95% of 477 unlocks after 97 h (last: woodcutting 60)
   98% of 477 unlocks after 162 h (last: smithing 99)
  100% of 477 unlocks after 315 h (last: mining 85)
  by hour   5: 255 unlocks (53%)
  by hour  10: 304 unlocks (64%)
  by hour  20: 367 unlocks (77%)
  by hour  30: 396 unlocks (83%)
  by hour  40: 413 unlocks (87%)
  by hour  60: 432 unlocks (91%)
  by hour  80: 442 unlocks (93%)
  by hour 100: 455 unlocks (95%)
  by hour 150: 465 unlocks (97%)
  by hour 200: 472 unlocks (99%)
  by hour 300: 476 unlocks (100%)
  by hour 400: 477 unlocks (100%)
```

Reading: the hand-made part (3 quests, 30 starter tasks, every place, every boat, most of the house, all combat gear) is roughly 25 to 60 hours. After that the game is levels.

## 11. Goals that pull a player on

Good ones: the starter task list, the skill guides, the house, the boat, charting 20 spots for the Navigator's cape, Slayer points up to 45. Missing ones: anything after the 30 starter tasks, a log of kills, race medals and rare drops (kills, medals and the Slayer streak are saved but no screen shows them), a reward at level 99, a use for quest points, a second boss.

## 12. What people say

Before and after finishing everything (from a run of every conversation):

```
== guide Warden Tobin  SAME
   before: Welcome to Hearthmoor, Adventurer! I'm Tobin. I help new folk find their feet. / [What should I do first? | Where is everything? | How do I fight? | Any quests about? | Goodbye.] / Open the Quests tab and look at the starter tasks. There's one for every skill, and each pays 100 coins. / You already have an axe, a pickaxe, a net and a tinderbox. Chop a tree, light the logs, catch some shrimps and cook them! / [What should I do first? | Where is everything? | How do I fight? | Any quests about? | Goodbye.] / Marla the baker needs a hand, and Odile has lost something. After that, speak to Father Aldous. He's been worried lately. / [What should I do first? | Where is everything? | How do I fight? | Any quests about? | Goodbye.]
== baker Baker Marla  DIFFERENT
   before: Oh, what a disaster! It's the Reeve's birthday and I have nothing to bake his cake with! / [What do you need? (Start quest) | Sorry, I'm busy.]
   after:  The Reeve ate the whole cake himself! My ranges are yours to use.
== trader Odile  DIFFERENT
   before: Goblins! They ran off with my ledger. I can't tell who owes me what! / [I'll get it back. (Start quest) | What are you selling? | Bad luck.]
   after:  My favourite customer! What can I get you? / [Let me see. | Nothing today.]
== priest Father Aldous  DIFFERENT
   before: Blessings, traveller. Bury the bones of the fallen, and pray at the altar when you are weary. / Something troubles me, but I need someone the town trusts. Help Marla and Odile first, then come back.
   after:  Bless you, champion.
== wizard Maelis  SAME
   before: Runes are power, you know. Mine essence at the Ironback Mine, then carry it to a rune altar. / The air altar is south-west, near the coast. The mind altar is in the trees north-west of town. / [Can I see your wares? | Thanks.]
== slayer_master Captain Rhea  SAME
   before: I'm Captain Rhea. I pay in experience. You kill what I tell you to kill. / [I need an assignment. | Slayer rewards | Goodbye.]
== tanner Hesk  SAME
   before: Hides, is it? One coin for cowhide, fifteen for wolf pelt, sixty for drake hide. / [Tan my hides. | Can I see your wares? | Goodbye.]
== smith Garrick  SAME
   before: Welcome to my forge. Smelt your ore in the furnace, then hammer the bars on an anvil. / Copper and tin make bronze. You'll find both at the Ironback Mine, north-east over the river. / [Can I see your wares? | Thanks.]
== gardener Tansy  SAME
   before: Hello, dear! These patches are free for anyone to use. / Rake the weeds, plant a seed with a dibber, then come back when it has grown. Vegetables need a spade to dig up. / Compost keeps crops from dying. The bin over there turns weeds into compost. / [Can I see your wares? | Thanks.]
== herbalist Yarrow  SAME
   before: Potions, is it? Clean a herb, put it in a vial of water, then add a second ingredient. / Mossleaf and spider fang make an Attack potion. Spiders live in Greyoak Forest. / [Can I see your wares? | Thanks.]
== sawyer Bram  DIFFERENT
   before: Bram's the name, planks are the game. Bring me logs and a few coins, and the sawmill does the rest. / [How do I build things? | Tell me about the house. | What do you sell? | Goodbye.]
   after:  Bram's the name, planks are the game. Bring me logs and a few coins, and the sawmill does the rest. / [How do I build things? | What should I build next? | What do you sell? | Goodbye.]
== trapper Sable  SAME
   before: Shh. You walk like a cow in boots. Want to learn to hunt? / [Yes, teach me. | Where are the animals? | What do you sell? | Goodbye.]
== shipwright Merrin  DIFFERENT
   before: You there! You look like someone who needs a boat. Everybody does. Most of them just don't know it. / [I'd love a boat. | I get seasick.]
   after:  How's she handling? / [Show me the shipyard. | How do I train Sailing? | Goodbye.]
== keeper Brannick  SAME
   before: Welcome to Gull Rock! It's mostly gulls and rock. The palm wagtails are worth a snare, if you have the patience. / Buoys start just off the harbour mouth. Sail the Gull Rock Run fast enough and there's prize money in it. / [What do you sell? | Goodbye.]
== islander Teva  SAME
   before: You made it through the Strait! Help yourself to coconuts. Just don't stand under them. / Grey hoppers live in the long grass. Box traps work best. The smugglers on the far beach are less friendly. / [What do you sell? | Goodbye.]
== furrier Sigrun  SAME
   before: Close the door, you're letting the cold in! Oh, there is no door. That explains a lot. / Snow lynx hunt west of here. Their fur makes the finest cloak there is. Mind the wolves to the east. / [What do you sell? | Goodbye.]
== hermit Old Cole  SAME
   before: I moved to a volcano to get away from visitors. And yet, here you are. / Newts to the west, red hoppers to the east, and rocks nobody else is mad enough to mine. Take what you like. Quietly.
== coach Fenn  SAME
   before: Six obstacles, one lap. Start with the log, then follow the course round. Finish a full lap for a big bonus! / Better agility brings your run energy back faster. There's a shortcut over the river to the south, too, at level 15.
== archer Wren  SAME
   before: (no Talk-to: options are ["Trade"])
== fisher Old Pike  SAME
   before: (no Talk-to: options are ["Trade"])
== banker Banker  SAME
   before: (no Talk-to: options are ["Bank"])
== clerk Exchange clerk  SAME
   before: (no Talk-to: options are ["Exchange"])
== guard Guard  SAME
   before: (no Talk-to: options are ["Attack", "Pickpocket"])
PROBE DONE
```

## 13. Slayer runs

```
lv 40, Slayer 1 to 37, melee: 4,708 Slayer XP/h, 12.7 tasks/h, 185 points/h
lv 60, Slayer 45, melee: 5,849 XP/h, 219 points/h    ranged: 7,181    magic: 5,680
lv 80, Slayer 60, melee: 6,500 XP/h, 213 points/h    tasks: ogre, golem, drake, bandit, shade
lv 99, Slayer 80, melee: 7,424 XP/h, 244 points/h    tasks: ogre, golem, drake, shade
Best use of points is always 1,000 XP for 25 points: 244 points/h is another 9,760 XP/h.
```

## 14. Trapping, gathering and other rates

```
HUNT 5 traps 1 ["finch 8432 (248 caught)"]
HUNT 20 traps 2 ["finch 20808 (612 caught)", "heron 26596 (436 caught)", "wagtail 45600 (480 caught)"]
HUNT 30 traps 2 ["wagtail 49400 (520 caught)", "stoat 51200 (400 caught)", "ferret 49220 (428 caught)", "marsh_newt 46816 (308 caught)"]
HUNT 52 traps 3 ["badger 96768 (576 caught)", "lynx 91200 (380 caught)", "marsh_newt 80864 (532 caught)"]
HUNT 65 traps 4 ["badger 133728 (796 caught)", "marsh_newt 99104 (652 caught)", "lynx 126720 (528 caught)", "grey_hopper 142560 (720 caught)", "ember_newt 0 (0 caught)", "red_hopper 147340 (556 caught)"]
HUNT 90 traps 5 ["marsh_newt 113696 (748 caught)", "badger 151200 (900 caught)", "lynx 178560 (744 caught)", "grey_hopper 192456 (972 caught)", "ember_newt 0 (0 caught)", "red_hopper 236380 (892 caught)"]
PROBE DONE
HUNT 23 traps 2 ["heron 24888 (408 caught)", "wagtail 44270 (466 caught)", "stoat 40960 (320 caught)"]
HUNT 33 traps 2 ["wagtail 53390 (562 caught)", "badger 64848 (386 caught)"]
HUNT 65 traps 4 ["ember_newt 139808 (514 caught)"]
HUNT 90 traps 5 ["ember_newt 194752 (716 caught)"]
WC 1 ["tree 14000"]
WC 15 ["tree 18400", "oak 25500"]
WC 30 ["tree 20000", "oak 36450", "willow 49680"]
WC 45 ["tree 20100", "oak 40350", "willow 65610", "maple 70800"]
WC 60 ["oak 40650", "willow 75330", "maple 72800", "yew 65100"]
WC 75 ["willow 82350", "maple 85200", "yew 70700", "elder 58000"]
WC 90 ["maple 85600", "yew 75600", "elder 78000"]
WC 99 ["yew 94500", "elder 76000"]
MI 1 ["rock_copper 10080"]
MI 15 ["rock_copper 15050", "rock_iron 21140"]
MI 30 ["rock_copper 20160", "rock_iron 33600", "rock_coal 20000"]
MI 45 ["rock_copper 20230", "rock_iron 40460", "rock_coal 21200", "rock_gold 7280", "rock_gem 3900"]
MI 55 ["iron 40320", "cobalt mainland mine 7040", "frostholm cobalt+coal 22520"]
MI 70 ["iron 41370", "cobalt mainland mine 7040", "frostholm cobalt+coal 23240", "cinder verdite 2850", "golem room all ore 17220"]
MI 85 ["iron 40950", "cobalt mainland mine 7680", "frostholm cobalt+coal 23040", "cinder verdite+sunsteel 3788", "golem room all ore 17730"]
MI 99 ["iron 40950", "cobalt mainland mine 7680", "frostholm cobalt+coal 23040", "cinder verdite+sunsteel 3788", "golem room all ore 18420"]
PROBE DONE
FI 1 ["Net 3960"]
FI 20 ["Net 20760", "Lure 19200"]
FI 35 ["Net 23580", "Lure 50280", "Harpoon 25440"]
FI 50 ["Net 32520", "Lure 58320", "Cage 42660", "Harpoon 63000"]
FI 76 ["Net 39540", "Lure 72900", "Cage 66960", "Harpoon 99960"]
FI 99 ["Net 43320", "Lure 77520", "Cage 83160", "Harpoon 120300"]
AG 1 xp/h, laps/h [17976.011994003, 170.914542728636]
AG 40 xp/h, laps/h [17976.011994003, 170.914542728636]
AG 99 xp/h, laps/h [17976.011994003, 170.914542728636]
TH [1, "villager"] 5024
TH [20, "farmer"] 11194
TH [40, "farmer"] 19256
TH [40, "guard"] 26957
TH [55, "guard"] 39125
TH [60, "bandit"] 62382
TH [99, "bandit"] 136903
TH [99, "guard"] 78624
PROBE DONE
```

## 15. Pictures

In `world_pics`: `dun_acolyte_north.png`, `dun_corridor_north.png`, `dun_golem_north.png` (beach and sea inside the dungeon), `quests_all_done.png`, `level99.png`, `guide_agility.png`, `guide_slayer.png`, `rhea3.png`, the four islands (`i_*.png`), island corners and `town_wide.png`. Maps drawn from the data: `world_work/map_main.png`, `map_sea.png`, `map_dungeon.png`.
