# Training the 24 skills, level 1 to 99: tables and working notes

All numbers come from playing the methods in a private copy of the game (audit/copy_progression) with scripts. Every script is in `/tmp/claude-0/s/547750575692/scratchpad/audit/out/progression_probes`, numbered in the order it was run.

## How it was measured

- The world was ticked with a bot doing real clicks through `Player.interact`, `Actions.produce` and so on. 6,000 ticks are one hour. Runs were 400 to 12,000 ticks long.
- The skill level was held still during a run (XP put back after every tick), so a rate belongs to exactly that level. All other skills were at the same level.
- Clicks are perfect: a new target is clicked at once, and a bank stop costs 3 extra ticks (1.8 s). Real players will be slower, more so for click-heavy methods (High Alchemy, Construction, Hunter, re-rolling cargo).
- Making skills take their materials from the bank. That means they were bought on the Exchange, which fills an order for 100,000 of anything in 9 to 45 seconds (script 21). Coins were not counted as a limit: a steel platebody (level 48) sells for 2.67 times its bars, a cut gem for twice the uncut one.
- Tools are the best the level allows (pickaxe and axe levels 1, 1, 6, 21, 31, 41). Combat gear is the best the level allows from the shops and Exchange, with a ruby amulet, no prayers or potions unless stated.
- Hours were added up level by level from the best rate at that level (`hours.py`).

## 1. Best XP per hour and hours to 99

| Skill | 1 | 20 | 40 | 60 | 80 | 99 | Hours 1-60 | Hours 1-99 | Best method at the end |
|---|---|---|---|---|---|---|---|---|---|
| Construction | 43,900 | 102,500 | 172,100 | 570,300 | 635,900 | 635,900 | 1.2 | 21 | Moonwood throne, built and removed, bank at home |
| Fletching | 58,400 | 112,300 | 224,600 | 449,300 | 561,600 | 561,600 | 1.0 | 24 | Sunsteel arrows, no bank trips |
| Firemaking | 37,600 | 77,000 | 146,200 | 355,000 | 532,700 | 543,000 | 1.5 | 26 | Elder logs by the docks bank |
| Prayer | 201,600 | 201,600 | 201,600 | 314,000 | 440,000 | 440,000 | 1.3 | 31 | Bought drake bones, gilded altar, two golden lamps |
| Herblore | 20,000 | 131,200 | 229,700 | 309,800 | 341,200 | 341,200 | 1.1 | 38 | Magic potions from bought parts |
| Crafting | 26,200 | 139,700 | 237,400 | 300,300 | 318,900 | 318,900 | 1.1 | 41 | Drakehide bodies, or cutting diamonds |
| Smithing | 14,600 | 64,600 | 129,000 | 193,700 | 258,300 | 387,500 | 1.8 | 45 | Platebodies from bought bars, mine anvil |
| Cooking | 30,400 | 50,300 | 125,000 | 202,000 | 250,300 | 306,200 | 1.9 | 50 | Cakes from 40, sharks from about 91 |
| Hunter | 8,600 | 42,800 | 105,800 | 180,000 | 255,200 | 273,500 | 2.5 | 51 | Red hoppers, 5 box traps |
| Sailing | 13,200 | 36,100 | 57,600 | 125,400 | 155,300 | 167,600 | 3.0 | 82 | Frostholm race. Re-rolled cargo: 197,200 at 99, 68 hours |
| Magic | 8,700 | 21,300 | 62,000 | 130,000 | 130,000 | 130,000 | 3.0 | 101 | High Alchemy, 2,000 casts an hour |
| Thieving | 4,700 | 19,100 | 29,900 | 60,200 | 91,000 | 147,400 | 7.6 | 120 | Bandit archers |
| Fishing | 3,100 | 19,000 | 45,000 | 69,200 | 98,600 | 112,700 | 5.2 | 128 | Harpoon at the docks |
| Woodcutting | 14,100 | 28,800 | 54,400 | 71,500 | 83,000 | 92,800 | 4.6 | 148 | Yews and elders together, or snow pines |
| Runecraft | 32,000 | 51,700 | 53,400 | 74,600 | 76,000 | 77,300 | 4.0 | 171 | Nature runes, forest bank chest |
| Ranged | 4,900 | 16,000 | 29,800 | 44,500 | 53,500 | 64,600 | 7.9 | 225 | Elder shortbow, frost wolves |
| Attack, Strength, Defence (each) | 4,800 | 14,200 | 25,300 | 33,500 | 42,800 | 51,900 | 9.8 | 282 | Sunsteel sword, frost wolves. Kingsblade, prayers and potions: 64,800 at 99 |
| Hitpoints | - | - | - | - | - | about 17,000 | - | free | Comes along with the four fighting skills (1.33 per damage against 4) |
| Mining | 9,400 | 22,100 | 35,400 | 38,600 | 40,000 | 42,300 | 7.8 | 318 | Iron, or every rock at the mine in turn |
| Farming | 6,700 | 12,100 | 21,900 | 31,200 | 32,900 | 33,800 | 10.7 | 394 | Four patches tended all day. With both home flower beds: 44,300 at 99, 307 hours |
| Agility | 20,900 | 21,700 | 21,700 | 21,700 | 21,700 | 21,700 | 12.6 | 601 | Fenn's course, 29 ticks and 105 XP a lap |
| Slayer | 7,300 | 7,000 | 11,800 | 17,000 | 17,600 | 19,400 | 19.7 | 709 | Assignments with all points spent on XP |

All of it together is about 4,100 to 4,200 hours. About nine tenths of those hours come after the last entry in that skill's own guide.

Rough OSRS figures for the slow ones (web search of guides and the OSRS wiki): Agility about 46,000 XP an hour at Seers (level 60) and 70,000 at Ardougne (90), 165 to 230 hours to 99. Slayer 200 to 550 hours. Mining 120 to 200 hours. The fast making skills here are close to OSRS.

| Skill | Hours to 20 | 40 | 60 | 80 | 99 | Last guide entry | Hours after it |
|---|---|---|---|---|---|---|---|
| Attack (same for Strength, Defence) | 0.5 | 2.0 | 9.8 | 54 | 282 | 50 (Defence 40, Strength none) | 278 |
| Ranged | 0.4 | 1.8 | 7.9 | 42 | 225 | 55 | 220 |
| Magic | 0.3 | 0.8 | 3.0 | 16 | 101 | 59 | 98 |
| Prayer | 0.0 | 0.2 | 1.3 | 6 | 31 | 43 | 31 |
| Mining | 0.3 | 1.4 | 7.8 | 51 | 318 | 85 | 235 |
| Smithing | 0.2 | 0.5 | 1.8 | 9 | 45 | 99 | 0 |
| Fishing | 0.4 | 1.3 | 5.2 | 26 | 128 | 76 | 109 |
| Cooking | 0.1 | 0.6 | 1.9 | 9 | 50 | 80 | 41 |
| Woodcutting | 0.2 | 1.0 | 4.6 | 26 | 148 | 75 | 132 |
| Firemaking | 0.1 | 0.4 | 1.5 | 6 | 26 | 75 | 22 |
| Crafting | 0.1 | 0.3 | 1.1 | 6 | 41 | 70 | 39 |
| Fletching | 0.1 | 0.2 | 1.0 | 4 | 24 | 85 | 17 |
| Runecraft | 0.1 | 0.7 | 4.0 | 27 | 171 | 65 | 164 |
| Agility | 0.2 | 1.7 | 12.6 | 92 | 601 | 15 | 601 |
| Thieving | 0.3 | 2.0 | 7.6 | 29 | 120 | 65 | 110 |
| Herblore | 0.1 | 0.2 | 1.1 | 6 | 38 | 62 | 37 |
| Farming | 0.4 | 2.2 | 10.7 | 63 | 394 | 62 | 381 |
| Slayer | 0.5 | 3.8 | 19.7 | 118 | 709 | 45 | 703 |
| Construction | 0.1 | 0.3 | 1.2 | 4 | 21 | 78 | 18 |
| Hunter | 0.4 | 0.8 | 2.5 | 10 | 51 | 80 | 42 |
| Sailing | 0.2 | 0.8 | 3.0 | 14 | 82 | 70 | 76 |

## 2. Everything each skill unlocks (the skill guides, printed by the game)

- Attack: **1** Wield iron pickaxe, Wield iron axe, Wield iron greatsword, Wield iron battleaxe, Wield iron sword, Wield iron dagger, Wield bronze pickaxe, Wield bronze axe, Wield bronze greatsword, Wield bronze battleaxe, Wield bronze sword, Wield bronze dagger; **5** Wield steel dagger, Wield steel sword, Wield steel battleaxe, Wield steel greatsword, Wield steel axe, Wield steel pickaxe; **20** Wield cobalt pickaxe, Wield cobalt axe, Wield cobalt greatsword, Wield cobalt battleaxe, Wield cobalt sword, Wield cobalt dagger; **30** Wield verdite dagger, Wield verdite sword, Wield verdite battleaxe, Wield verdite greatsword, Wield verdite axe, Wield verdite pickaxe; **40** Wield sunsteel dagger, Wield sunsteel sword, Wield sunsteel battleaxe, Wield sunsteel greatsword, Wield sunsteel axe, Wield sunsteel pickaxe; **50** Wield kingsblade
- Hitpoints: (empty)
- Mining: **1** Mine copper, Mine tin, Mine essence; **15** Mine iron; **20** Mine silver; **30** Mine coal; **40** Mine gold, Mine gem; **55** Mine cobalt; **70** Mine verdite; **85** Mine sunsteel
- Strength: **1** Hit up to 1 with bare hands; **4** Hit up to 2 with bare hands; **14** Hit up to 3 with bare hands; **24** Hit up to 4 with bare hands; **34** Hit up to 5 with bare hands; **44** Hit up to 6 with bare hands; **54** Hit up to 7 with bare hands; **64** Hit up to 8 with bare hands; **74** Hit up to 9 with bare hands; **84** Hit up to 10 with bare hands; **94** Hit up to 11 with bare hands
- Agility: **1** Fenn's agility course; **15** Stepping stones over the river
- Smithing: **1** Smelt: Bronze bar, Smith: Bronze dagger; **2** Smith: Bronze axe; **4** Smith: Nails; **5** Smith: Bronze sword; **6** Smith: Bronze pickaxe, Smith: Bronze arrowtips; **8** Smith: Bronze full helm; **11** Smith: Bronze battleaxe; **13** Smith: Bronze kiteshield; **15** Smith: Iron dagger, Smelt: Iron bar, Smith: Bronze greatsword; **16** Smith: Iron axe; **17** Smith: Bronze platelegs; **18** Smith: Nails; **19** Smith: Iron sword, Smith: Bronze platebody; **20** Smelt: Silver bar, Smith: Iron pickaxe, Smith: Iron arrowtips; **22** Smith: Iron full helm; **25** Smith: Iron battleaxe; **27** Smith: Iron kiteshield; **29** Smith: Iron greatsword; **30** Smith: Steel dagger, Smelt: Steel bar; **31** Smith: Steel axe, Smith: Iron platelegs; **33** Smith: Iron platebody, Smith: Nails; **34** Smith: Steel sword; **35** Smith: Steel pickaxe, Smith: Steel arrowtips; **37** Smith: Steel full helm; **40** Smith: Steel battleaxe, Smelt: Gold bar; **42** Smith: Steel kiteshield; **44** Smith: Steel greatsword; **46** Smith: Steel platelegs; **48** Smith: Steel platebody; **50** Smelt: Cobalt bar, Smith: Cobalt dagger; **51** Smith: Cobalt axe; **53** Smith: Nails; **54** Smith: Cobalt sword; **55** Smith: Cobalt pickaxe, Smith: Cobalt arrowtips; **57** Smith: Cobalt full helm; **60** Smith: Cobalt battleaxe; **62** Smith: Cobalt kiteshield; **64** Smith: Cobalt greatsword; **66** Smith: Cobalt platelegs; **68** Smith: Cobalt platebody; **70** Smith: Verdite dagger, Smelt: Verdite bar; **71** Smith: Verdite axe; **73** Smith: Nails; **74** Smith: Verdite sword; **75** Smith: Verdite pickaxe, Smith: Verdite arrowtips; **77** Smith: Verdite full helm; **80** Smith: Verdite battleaxe; **82** Smith: Verdite kiteshield; **84** Smith: Verdite greatsword; **85** Smith: Sunsteel dagger, Smelt: Sunsteel bar; **86** Smith: Verdite platelegs, Smith: Sunsteel axe; **88** Smith: Verdite platebody, Smith: Nails; **89** Smith: Sunsteel sword; **90** Smith: Sunsteel pickaxe, Smith: Sunsteel arrowtips; **92** Smith: Sunsteel full helm; **95** Smith: Sunsteel battleaxe; **97** Smith: Sunsteel kiteshield; **99** Smith: Sunsteel greatsword, Smith: Sunsteel platelegs, Smith: Sunsteel platebody
- Defence: **1** Wear bronze full helm, Wear bronze platebody, Wear bronze platelegs, Wield bronze kiteshield, Wear iron full helm, Wear iron platebody, Wear iron platelegs, Wield iron kiteshield; **5** Wield steel kiteshield, Wear steel platelegs, Wear steel platebody, Wear steel full helm; **20** Wear mystic robe bottom, Wear mystic robe top, Wear mystic hat, Wear wolfhide chaps, Wear wolfhide body, Wear wolfhide coif, Wield cobalt kiteshield, Wear cobalt platelegs, Wear cobalt platebody, Wear cobalt full helm; **30** Wear verdite platelegs, Wield verdite kiteshield, Wear verdite platebody, Wear verdite full helm; **40** Wear sunsteel full helm, Wear sunsteel platebody, Wear sunsteel platelegs, Wield sunsteel kiteshield, Wear drakehide coif, Wear drakehide body, Wear drakehide chaps
- Herblore: **1** Clean mossleaf; **3** Mix: Attack potion(3); **5** Clean bitterwort; **12** Mix: Strength potion(3); **20** Clean silverthyme; **25** Clean emberroot; **26** Mix: Energy potion(3); **30** Mix: Defence potion(3); **38** Mix: Prayer potion(3); **40** Clean dreamcap; **42** Mix: Hunting potion(3); **50** Mix: Ranging potion(3); **54** Mix: Seafaring potion(3), Clean frostbloom; **62** Mix: Magic potion(3), Mix: Magic potion(3)
- Fishing: **1** Net: shrimps; **5** Bait: sardine; **10** Bait: herring; **15** Net: anchovies; **20** Lure: trout; **30** Lure: salmon; **35** Harpoon: tuna; **40** Cage: lobster; **50** Harpoon: swordfish; **76** Harpoon: shark
- Ranged: **1** Wear leather vambraces, Wear leather coif, Wear leather body, Wear leather chaps, Wield oak longbow, Wield oak shortbow, Wield longbow, Wield shortbow, Fire iron arrow, Fire bronze arrow; **5** Wield willow shortbow, Wield willow longbow, Fire steel arrow; **20** Wear wolfhide coif, Wear wolfhide body, Wear wolfhide vambraces, Wear wolfhide chaps, Wield maple longbow, Wield maple shortbow, Fire cobalt arrow; **30** Wield yew longbow, Wield yew shortbow, Fire verdite arrow; **40** Wear drakehide coif, Wear drakehide body, Wear drakehide chaps, Wear drakehide vambraces, Wield elder longbow, Wield elder shortbow, Fire sunsteel arrow; **45** Wield grey hopper; **55** Wield red hopper
- Thieving: **1** Pickpocket: Villager; **5** Steal from the baker's stall; **10** Pickpocket: Farmer; **20** Steal from the silk stall; **40** Pickpocket: Guard; **45** Pick the lock on the old chest; **55** Pickpocket: Bandit archer; **65** Steal from the gem stall
- Cooking: **1** Cook: Shrimps, Cook: Anchovies, Cook: Cooked chicken, Cook: Cooked beef, Cook: Sardine, Bake: Bread; **5** Cook: Herring; **7** Bake: Baked potato; **11** Cook: Cooked bird; **15** Cook: Trout; **25** Cook: Salmon; **30** Cook: Tuna; **40** Cook: Lobster, Bake: Cake; **45** Cook: Swordfish; **80** Cook: Shark
- Prayer: **1** Stone Skin; **4** Burst of Might; **7** Clear Mind; **8** Keen Eye; **9** Mystic Will; **10** Rock Skin; **13** Greater Might; **16** Sharp Reflexes; **22** Rapid Heal; **25** Protect Item; **26** Hawk Eye; **27** Mystic Lore; **28** Steel Skin; **31** Titan's Might; **34** Perfect Reflexes; **37** Ward of Magic; **40** Ward of Missiles; **43** Ward of Melee
- Crafting: **1** Spin: Ball of wool, Sew: Leather vambraces; **5** Craft: Gold ring; **7** Sew: Leather chaps; **8** Craft: Gold amulet; **9** Sew: Leather coif; **10** Spin: Bowstring, Weave: Bolt of cloth; **14** Sew: Leather body; **16** Craft: Holy symbol; **20** Cut: Sapphire; **22** Sew: Trapper's cap; **24** Craft: Sapphire amulet; **27** Cut: Emerald; **28** Sew: Wolfhide vambraces; **31** Craft: Emerald amulet; **33** Sew: Trapper's trousers, Sew: Wolfhide coif; **34** Cut: Ruby; **36** Sew: Trapper's coat; **38** Sew: Wolfhide chaps; **42** Sew: Wolfhide body; **43** Cut: Diamond; **50** Craft: Ruby amulet; **51** Sew: Lynx cloak; **57** Sew: Drakehide vambraces; **58** Sew: Drakehide coif; **60** Sew: Drakehide chaps; **63** Sew: Drakehide body; **70** Craft: Diamond amulet
- Firemaking: **1** Burn logs; **15** Burn oak logs; **30** Burn willow logs; **45** Burn maple logs; **60** Burn yew logs; **75** Burn elder logs
- Magic: **1** Wear apprentice hat, Wear apprentice robe top, Wear apprentice robe bottom, Cast Home Teleport, Cast Air Strike; **5** Cast Water Strike; **9** Cast Earth Strike; **10** Wield staff of air, Wield staff of water, Wield staff of earth, Wield staff of fire; **13** Cast Fire Strike; **17** Cast Air Bolt; **21** Cast Low Alchemy; **23** Cast Water Bolt; **25** Cast Mine Teleport; **29** Cast Earth Bolt; **31** Cast Dock Teleport; **35** Cast Fire Bolt; **40** Cast House Teleport, Wear mystic hat, Wear mystic robe top, Wear mystic robe bottom; **41** Cast Air Blast; **43** Cast Superheat Ore; **47** Cast Water Blast; **53** Cast Earth Blast; **55** Cast High Alchemy; **59** Cast Fire Blast
- Fletching: **1** Carve: Arrow shaft, Attach: Headless arrow, Attach: Bronze arrow; **5** Carve: Shortbow (u), String: Shortbow; **10** Carve: Longbow (u), String: Longbow; **15** Attach: Iron arrow; **20** Carve: Oak shortbow (u), String: Oak shortbow; **25** Carve: Oak longbow (u), String: Oak longbow; **30** Attach: Steel arrow; **35** String: Willow shortbow, Carve: Willow shortbow (u); **40** Carve: Willow longbow (u), String: Willow longbow; **45** Attach: Cobalt arrow; **50** Carve: Maple shortbow (u), String: Maple shortbow; **55** Carve: Maple longbow (u), String: Maple longbow; **60** Attach: Verdite arrow; **65** String: Yew shortbow, Carve: Yew shortbow (u); **70** Carve: Yew longbow (u), String: Yew longbow; **75** Attach: Sunsteel arrow; **80** Carve: Elder shortbow (u), String: Elder shortbow; **85** Carve: Elder longbow (u), String: Elder longbow
- Woodcutting: **1** Chop trees; **15** Chop oak trees; **30** Chop willow trees; **45** Chop maple trees; **60** Chop yew trees; **75** Chop elder trees
- Runecraft: **1** Craft air runes; **2** Craft mind runes; **5** Craft water runes; **9** Craft earth runes; **14** Craft fire runes; **35** Craft chaos runes; **44** Craft nature runes; **54** Craft law runes; **65** Craft death runes
- Slayer: **10** Fight: Cave crawler; **20** Fight: Wailing shade; **45** Fight: Basalt golem
- Farming: **1** Grow potato; **5** Grow onion; **7** Grow cabbage; **9** Grow mossleaf; **14** Grow bitterwort; **26** Grow silverthyme; **31** Grow strawberry; **38** Grow emberroot; **50** Grow dreamcap; **62** Grow frostbloom
- Construction: **1** Room: parlour, Build: crude chair; **3** Build: stone fireplace; **4** Build: plain bookcase; **5** Room: kitchen, Build: firepit; **7** Build: pump and tub; **9** Build: wooden larder; **10** Boat: skiff, Build: flower bed; **14** Build: cushioned chair; **15** Room: workshop, Build: tool rack; **18** Build: spinning wheel; **20** Room: bedroom, Build: straw bed; **22** Build: oak wardrobe; **24** Build: stoat trophy; **26** Build: clay oven; **28** Build: oak larder; **29** Build: willow bookcase; **32** Build: stone sink; **33** Build: brick fireplace; **34** Build: oak bed; **35** Boat: cutter, Room: study, Build: home anvil; **36** Build: lily pond, Build: sea globe; **38** Build: rocking chair; **40** Build: full tool rack; **42** Build: badger trophy; **45** Room: chapel, Build: oak altar; **46** Build: steel range; **47** Build: steel lamp; **50** Build: strongbox, Build: maple portal; **55** Boat: brig; **58** Build: stone altar; **60** Build: yew bookcase; **62** Build: four-poster bed; **64** Build: lynx trophy; **66** Build: golden lamp; **70** Build: marble fountain; **75** Build: gilded altar; **76** Build: moonwood portal; **78** Build: moonwood throne
- Hunter: **1** Bird snare: Red finch; **9** Bird snare: Reed heron; **15** Butterfly net: Emberwing; **19** Bird snare: Palm wagtail; **20** Set 2 traps at once; **22** Wear trapper's cap; **23** Deadfall: Stoat; **25** Butterfly net: Azurewing; **27** Box trap: Ferret; **29** Net trap: Marsh newt; **33** Wear trapper's trousers, Deadfall: Striped badger; **35** Butterfly net: Frostwing; **36** Wear trapper's coat; **40** Set 3 traps at once; **45** Butterfly net: Duskwing; **51** Wear lynx cloak, Deadfall: Snow lynx; **53** Box trap: Grey hopper; **59** Net trap: Ember newt; **60** Set 4 traps at once; **63** Box trap: Red hopper; **80** Set 5 traps at once
- Sailing: **1** Sail the Saltwhistle Sound; **5** Race: Gull Rock Run; **15** Sail the Palm Strait, Boat: skiff, Fit: iron salvage hook, Salvage: small wrecks; **22** Fit: woven sail; **30** Salvage: merchant wrecks; **35** Sail the Frozen Reach; **38** Fit: steel salvage hook; **40** Boat: cutter; **45** Race: Frostholm Circuit; **50** Fit: silk sail, Salvage: frozen wrecks; **55** Sail the Cinder Sea; **62** Fit: cobalt salvage hook; **65** Boat: brig; **70** Salvage: royal wrecks

### Longest stretch with nothing new

| Skill | Longest | Others of 15 or more |
|---|---|---|
| Hitpoints | 1-99, the guide is empty | |
| Strength | 1-99: the guide only lists bare-hand hits, no item needs Strength | |
| Agility | 15-99 (84) | |
| Defence | 40-99 (59) | 5-20 |
| Prayer | 43-99 (56) | |
| Slayer | 45-99 (54) | 20-45 |
| Attack | 50-99 (49) | 5-20 |
| Ranged | 55-99 (44) | 5-20 |
| Magic | 59-99 (40) | |
| Herblore | 62-99 (37) | |
| Farming | 62-99 (37) | |
| Cooking | 45-80 (35) | 80-99 |
| Thieving | 65-99 (34) | 20-40 |
| Runecraft | 65-99 (34), but extra runes at 74, 91, 95, 99 are not listed | 14-35 |
| Crafting | 70-99 (29) | |
| Sailing | 70-99 (29) | |
| Fishing | 50-76 (26) | 76-99 |
| Woodcutting, Firemaking | 75-99 (24) | every tier is 15 levels apart |
| Construction | 78-99 (21) | |
| Hunter | 80-99 (19) | 63-80 |
| Mining | 40-55, 55-70, 70-85 (15 each) | |
| Fletching | 85-99 (14) | |
| Smithing | never more than 5 | |

Guide entries by level, without Strength: 203 at 1-20, 137 at 21-40, 73 at 41-60, 44 at 61-80, 20 at 81-99. Without Smithing and Fletching: 172, 114, 54, 24 and 1 (sunsteel rocks at Mining 85). Level 60 is 2.1% of the XP to 99, level 80 is 15.2%.

## 3. Measured rates, method by method (XP per hour)

**Agility** (02): lap 30.2 ticks at level 1, 29.0 from level 40. Walking only: 18,000. Stepping stones back and forth: 5,100.

**Mining** (03, 04): copper and tin 9,355 at 1, 15,600 at 20, 19,500 at 40+. Iron 21,600 at 15, 22,100 at 20, 35,400 at 40, 36,600 at 60, 37,000 at 80, 36,900 at 99. Essence 5,000 to 8,800. Coal only 18,400 at 40, 21,700 at 99 (waiting 54%). Silver only 4,800, gold only 7,400, gem rock only 3,900, cobalt only 7,200 at 60. Verdite on Cinder Isle 3,040 at 80 (32 ore an hour, waiting 93%). Sunsteel 1,000 at 99 (8 ore an hour, waiting 98%). Cobalt and coal on Frostholm 22,400 to 22,800. All rocks at the mine, best next rock each time: 33,200 at 40, 38,700 at 60, 40,000 at 80, 42,300 at 99, worth about 65,000 coins an hour. Rocks on the map: copper 3, tin 3, essence 2, iron 4, silver 2, coal 9, gold 2, gem 1, cobalt 8, verdite 4, sunsteel 2.

**Woodcutting** (05): trees 12,400 at 1, 17,600 at 20. Oak 27,200 at 15, 43,700 at 99. Willow 43,600 at 30, 65,600 at 60, 71,700 at 99. Maple 61,900 at 45, 69,400 at 60, 86,200 at 99. Snow pine (maple logs) 60,800 at 45, 71,500 at 60, 83,000 at 80, 89,800 at 99. Yew 63,700 at 60, 75,500 at 80, 73,700 at 99. Elder only 65,500 at 75, 60,000 at 80, 54,200 at 99 (two trees on the map). Yew and elder together 71,700 at 75, 89,200 at 85, 92,800 at 99.

**Fishing** (06): net 3,100 at 1, 16,300 at 15, 40,000 at 99. Bait 6,700 at 5, 15,500 at 10. Lure 16,000 at 20, 38,100 at 30, 45,000 at 40, 57,000 at 60, 71,000 at 99. Cage 28,600 at 40, 45,500 at 60, 80,400 at 99. Harpoon 28,300 at 40, 60,400 at 50, 69,200 at 60, 97,500 at 76, 112,700 at 99.

**Smithing** (07, bars from the bank, mine anvil): bronze dagger 14,550. Bronze battleaxe 41,300. Bronze platebody 64,600. Iron platebody 129,200. Steel platebody 193,700. Cobalt platebody 258,300. Verdite platebody 322,900. Sunsteel battleaxe 247,700. Sunsteel platebody 387,500. Smelting only: bronze 6,900, gold 25,900, steel 18,600, sunsteel 42,900.

**Firemaking** (08): normal 37,600 at 1. Oak 77,000 at 20. Willow 146,000 at 40. Maple 232,000 at 50. Yew 355,000 at 60. Elder 534,000 at 80 and 543,000 at 99 (1,787 logs an hour).

**Cooking** (09): sardine 30,400 at 1. Trout 50,300 at 20. Salmon 77,800 at 30. Lobster 100,000 at 40. Swordfish 142,900 at 60. Shark 146,600 at 80 (half burn), 247,200 at 90, 306,200 at 99. Cake 125,200 at 40, 202,000 at 60, 250,300 from 74.

**Crafting, Fletching, Herblore** (10): see the table above. Gems: sapphire 139,700, emerald 188,500, ruby 237,400, diamond 300,300. Drakehide body 318,900. Arrows 58,400, 112,300, 224,600, 337,000, 449,300, 561,600. Stringing elder longbows 240,200. Potions from 65,600 (attack) to 341,200 (magic).

**Prayer, Construction** (11): burying bones 12,600, big bones 42,000, drake bones 201,600. Home altar with drake bones: 188,700 at x1.5 (slower than burying), 314,500 at x2.5, 440,200 at x3.5. Killing the only drake on the map: 60 kills an hour, so about 15,000 XP an hour if you gather your own drake bones (16c). Construction: crude chair 43,900, plain bookcase 61,600, tool rack 102,500, willow bookcase 159,400, rocking chair 172,100 (299,500 with the strongbox at home), maple portal 330,400, yew bookcase 570,300, moonwood throne 635,900.

**Runecraft** (12, essence from the nearest bank): XP and coins an hour.

| Altar | Level | Walk from the nearest bank | XP/h at unlock | XP/h at 99 | Coins/h at unlock | Coins/h at 99 |
|---|---|---|---|---|---|---|
| Air | 1 | 17 | 32,000 | 38,400 | 25,600 | 307,000 |
| Mind | 2 | 19 | 30,700 | 36,300 | 22,300 | 211,000 |
| Water | 5 | 13 | 50,400 | 58,400 | 42,000 | 292,000 |
| Earth | 9 | 39 | 19,600 | 22,700 | 15,100 | 69,800 |
| Fire | 14 | 35 | 23,800 | 27,100 | 17,000 | 58,000 |
| Chaos | 35 | 20 | 49,000 | 53,600 | 403,800 | 883,000 |
| Nature | 44 | 15 | 71,600 | 77,300 | 954,700 | 2,060,000 |
| Law | 54 | 69 | 18,000 | 19,100 | 303,000 | 644,000 |
| Death | 65 | 34 | 37,200 | 38,600 | 706,600 | 1,469,000 |

One more rune per essence (not in the guide): air every 11 levels, mind every 14, water every 19, earth 26, 52, 78, fire 35, 70, chaos 74, nature 91, law 95, death 99.

**Thieving** (13): villagers 4,700 to 6,100. Farmers 8,700 at 10, 18,000 at 39. Guards 29,900 at 40, 38,300 at 54. Bandits 53,900 at 55, 75,500 at 70, 91,000 at 80, 115,900 at 90, 147,400 at 99. Baker's stall (level 5) 19,100 XP and 30,900 coins. Silk stall (20) 16,000 XP and 20,000 coins. Gem stall (65) 5,400 XP and 24,000 coins. Old chest (45) 6,000 XP.

**Hunter** (14): finch 8,600. Heron 12,400. Wagtail 42,800 at 20, 80,400 at 40. Stoat 54,500. Badger 105,800 at 40, 133,100 at 51. Marsh newt 84,600 at 40. Ferret 85,600 at 40. Lynx 139,300 at 51, 177,800 at 80. Grey hopper 147,300 at 53, 180,000 at 60. Ember newt 175,900 at 60, 208,900 at 80. Red hopper 205,100 at 63, 255,200 at 80, 273,500 at 99 (251,000 without the clothes). Butterflies 15,800, 22,400, 33,000 and 19,000 to 23,500.

**Sailing** (15, 26): cargo as offered 13,200 at 1, 36,100 at 20, 57,600 to 67,600 at 40, 110,000 at 65, 121,500 at 99. Cargo re-rolled with free drops, one tick allowed for each re-roll: 117,600 at 40, 188,200 at 65, 197,200 at 99. Salvage: small 15,000, merchant 33,000 to 53,000, frozen 80,000 to 85,500, royal 137,000 to 155,600. Gull Rock race 14,800 at 5, 77,500 at 99. Frostholm race 112,400 at 45, 167,600 at 99. Sailing back and forth and trimming: 2,500 at 1, 49,600 at 99.

**Fighting** (16, 17, 18): Strength: chickens 4,000 and cows 4,800 at 1. Cows 14,200, goblins 12,200, skeletons 11,200, wolves 11,400 at 20. Skeletons 25,400, bandits 24,800, wolves 22,200, ogres 21,900 at 40. 31,000 to 33,600 for anything at 60. Frost wolves 42,900 at 80 and 52,000 at 99, smugglers 50,400, ogres 48,100, golems 40,300. Kingsblade 56,500, with prayers and potion 64,800. Battleaxe 42,800, dagger 42,000. Ranged: 4,900 at 1, 16,100 at 20, 29,800 at 40, 44,100 to 44,500 at 60, 53,500 to 58,700 at 80, 64,600 at 99. Red hopper 39,700 at 60, 52,800 at 80, 63,200 at 99. Red hopper with sunsteel arrows in the quiver 54,100, 73,900 and 85,000. Magic: Air Strike 8,700 at 1, Fire Strike 21,300 at 20, Fire Bolt 39,200 at 40, Fire Blast 56,200 at 60 and 56,900 at 99. Low Alchemy 62,000, Superheat 100,100, High Alchemy 130,000, teleports 45,000 to 61,500.

**Slayer** (19): XP from kills and from points.

| All skills | Combat | Kills | Points | Total | Tasks/h | Strength XP/h alongside |
|---|---|---|---|---|---|---|
| 1 | 3 | 1,000 | 6,300 | 7,300 | 15.5 | 4,200 |
| 10 | 12 | 1,700 | 9,600 | 11,300 | 23.8 | 6,900 |
| 20 | 25 | 2,600 | 4,400 | 7,000 | 8.2 | 10,500 |
| 40 | 51 | 5,300 | 6,500 | 11,800 | 10.3 | 21,200 |
| 60 | 76 | 7,200 | 9,800 | 17,000 | 15.2 | 28,600 |
| 80 | 102 | 7,300 | 10,300 | 17,600 | 13.9 | 29,100 |
| 99 | 126 | 8,400 | 11,000 | 19,400 | 14.7 | 33,500 |

Assignments on offer: combat 3 rat, chicken, cow, goblin. Combat 126 ogre, shade, golem, drake.

**Farming** (20, 27): 6,700 at 1, 11,900 at 9, 21,900 at 40, 32,000 at 62, 33,800 at 99, hands busy 20% of the time. One visit with all four patches ripe: 2,379 XP at 62, 2,466 at 99, 50 seconds. Crops take 90 to 240 seconds. Both flower beds: 872 XP at 99 every five minutes.

## 4. Methods that are not worth using

- Law (54) and death (65) altars: less XP and fewer coins than nature (44) at every level. Earth (9) and fire (14): half the XP of water (5).
- Silk stall (20) and gem stall (65): less XP and fewer coins than the baker's stall (5).
- Every ore above iron, for XP. For coins only a round of all the rocks is better.
- Daggers, battleaxes and greatswords: with the game's own formulas the sword of the same metal is best in 4,008 of 4,024 cases (6 metals, every level, 8 defence values), and the other 16 are a bronze or iron battleaxe at level 2 exactly, 1% ahead. Longbows give 39% less damage than shortbows.
- Red hoppers (55) as sold: slower than the elder shortbow (40) at 60, 80 and 99, about 300 coins a throw, 2,000 throws an hour.
- Sharks from 80 to 90: half burn at 80, cakes (40) give 1.7 times the XP.
- Offering bones at the first home altar: same XP per hour as burying (it saves bones, not time).
- High Alchemy for money: it pays 60% of an item's value, the Exchange pays about 110%.
- Onions (5) and cabbages (7): no more XP per hour than potatoes (1), and no recipe uses them.

## 5. Materials against levels

Nothing is out of reach, because the shops or the Exchange sell everything. For players who gather their own:

- Smithing 70 and 85: 4 verdite and 2 sunsteel rocks on the whole map, one ore per rock every 4 and 8 minutes. Smithing 85 to 99 on self-mined sunsteel would need about 78,000 ore at 8 an hour.
- Prayer and Crafting: one drake on the map is the only source of drake bones, drake hide and (with the Slayer shop) drake scales. 60 kills an hour at best. Prayer 15,000 XP an hour against 440,000 with bought bones. Crafting 3,700 against 319,000 with bought hides.
- Arrows need tips from a Smithing level 5 to 15 higher (15/20, 30/35, 45/55, 60/75, 75/90).
- Gold ring and amulet (Crafting 5 and 8) need gold bars (Mining and Smithing 40), or Bram's five bars. Sapphires (20) need the gem rock (Mining 40). Cobalt bars (Smithing 50) need Mining 55.
- Herblore 1 to 3 is only possible by cleaning 70 mossleaf (2.5 XP each). Yarrow stocks 5 and gets one more every 18 seconds.

## 6. Skill guides (Windows.unlocks, scripts/ui/windows.gd:306)

- Hitpoints is blank. The tests skip it on purpose (tests/run_tests.gd:119).
- Strength lists bare-hand hits only.
- Woodcutting and Mining do not mention axes and pickaxes, which have hidden levels 6, 21, 31 and 41 (game.gd:223).
- Runecraft does not mention extra runes per essence (actions.gd:434).
- Smithing says "Smith: Nails" six times without the metal. Herblore says "Mix: Magic potion(3)" twice without the ingredients.
- No guide row names an ingredient. Only bronze and the Attack potion are explained by anybody in the game.
- Prayer does not mention the home altar (up to 3.5 times the XP).
- Slayer lists three monsters, not the fourteen assignments or the points.
- Sailing lists small wrecks at 15, but one of the three lies in the Cinder Sea (55).

## 7. Skills whose products or levels are no use elsewhere

- Firemaking: the level is used in two places only, both for lighting logs (actions.gd:261 and 269).
- Agility: run energy (player.gd:132) and one shortcut (map_data.gd:365).
- Slayer: three monsters. Rewards: 1,000 XP, five drake scales (825 coins on the Exchange), a mystic hat (3,300 coins).
- Items with no use but selling or eating: ferret (port tasks only), onion, cabbage, gold ring and gold amulet (no bonuses, and the ring is the only ring).

## 8. Pictures

In `/tmp/claude-0/s/547750575692/scratchpad/audit/out/progression_pics`: skill guides (`guide_*.png`), the axe message (`proof_axe.png`), the furnace message (`proof_furnace.png`) and the level 99 message (`proof_99.png`).
