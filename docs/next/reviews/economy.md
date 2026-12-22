# Economy review: working notes

All numbers come from bots that play through the game's own functions (walking, banking, offers, ticks) in a private copy.
Bots: `audit/copy_economy/tests/probe.gd`, run with `CASE=<name> audit/probe.sh audit/copy_economy`. Data tables: `audit/out/economy_work/`. Pictures: `audit/out/economy_pics/`.

How to read them
- 6,000 ticks = 1 hour. Every window a person has to click through adds 3 ticks (1.8 s) unless stated.
- "Quick sale" = what the Exchange pays at once: 98% of the guide price. Guide = 1.1 x item value, drifting up to 6% either way.
- Shops charge 100% of value and pay 40%. Low Alchemy 40%, High Alchemy 60%.
- Bots play well and never rest. A person is slower, so the plain crafter test was repeated at 6 s and 12 s per window.

## 1. Where coins come from and go

IN: selling at the Exchange (no limit) | selling to shops (40%) | Low and High Alchemy | monster drops | pickpocketing | old chest (200-600) | port tasks | races | salvage | agility laps (25 each) | 30 starter tasks (100 each, plus 5,000 for all) | quests (200, 500, 5,000)

OUT: shops | Exchange purchases | sawmill fee (6 to 300 a plank) | tanning (1, 15, 60) | house rooms (59,500 in total, once) | boat parts (44,350 in total, once) | moving the boat (250)

There is no Exchange tax, no death or gravestone fee, no repairs and no other repeating cost.

## 2. What everything costs

| Group | Exchange price |
|---|---|
| Best melee set with Kingsblade | 213,545 |
| Same with a sunsteel sword | 87,265 |
| Best ranged set, both elder bows | 11,682 |
| Mystic set and four staffs | 33,000 |
| Hunter set | 1,199 |
| Best axe and pickaxe, holy symbol, ring | 8,635 |
| House rooms | 59,500 |
| Best furniture in all 20 places | 35,607 |
| All boat parts with materials | 57,284 |
| **All of it, once** | **about 451,000 (319,000 without the Kingsblade)** |

Highest level any wearable item asks for: 55 (red hopper). Attack 50 (Kingsblade), Defence 40, Magic 40, Ranged 55, Hunter 51.
After that, coins only buy training materials (planks, bones, runes).

## 3. Honest income, coins an hour (measured)

| Work | Level | Exchange | Odile (40%) | XP/h |
|---|---|---|---|---|
| Chop trees | 1 | 2,187 | 620 | 15,500 |
| Mine copper, tin | 1 | 1,018 | 572 | 10,010 |
| Net shrimps | 1 | 3,624 | 1,485 | 10,966 |
| Pick flax | 1 | 5,679 | 3,010 | - |
| Pickpocket villagers | 1 | 2,611 | | 6,696 |
| Agility laps | 1 | 4,375 | | 17,955 |
| Chickens | 1 | 4,116 | | |
| Cows | 1 | 1,125 | | |
| Red finches | 5 | 5,899 | | 8,636 |
| Gull Rock Run race, raft | 5 | 16,224 | | 25,475 |
| Goblins | 10 | 3,744 | | |
| Chop oaks | 15 | 11,187 | 5,333 | 33,336 |
| Mine iron | 15 | 11,136 | 4,030 | 22,925 |
| Skeletons | 25 | 4,465 | | |
| Wolves | 30 | 4,003 | | |
| Cave crawlers | 30 | 5,642 | | |
| Trout, salmon | 30 | 23,972 | 10,640 | 41,800 |
| Willows | 30 | 18,145 | 8,040 | 45,225 |
| Merchant salvage | 38 | 63,685 | | 39,394 |
| Lobsters | 40 | 56,790 | 23,220 | 34,830 |
| Bandit archers | 40 | 8,375 | | |
| Port tasks as they come, cutter | 40 | 40,295 | | 59,235 |
| Mine coal | 41 | 16,220 | 6,546 | 19,050 |
| **Nature runes (essence bought)** | 44 | **634,040** | | 43,459 |
| Maples | 45 | 37,656 | 15,096 | 62,900 |
| Mine gold, coal, silver, gems | 45 | 38,291 | 16,168 | 26,305 |
| Pickpocket guards | 45 | 23,380 | | 36,316 |
| Frostholm race, cutter | 45 | 162,300 | | 113,887 |
| Duskwing butterflies | 45 | 53,602 | | 11,988 |
| Tuna, swordfish | 50 | 101,505 | 41,936 | 59,780 |
| Hill ogres | 50 | 25,753 | | |
| Acolytes | 50 | 49,532 | | |
| Smugglers | 50 | 15,898 | | |
| Frozen salvage | 55 | 177,649 | | 65,736 |
| Yews | 60 | 61,076 | 25,088 | 68,600 |
| Frost wolves | 60 | 15,110 | | |
| Shades | 60 | 34,069 | | |
| Pickpocket bandits | 60 | 60,223 | | 63,224 |
| Grey hoppers | 60 | 94,364 | | 140,184 |
| Frostholm race, brig | 65 | 214,178 | | 148,078 |
| Port tasks as they come, brig | 70 | 65,183 | | 90,042 |
| Old chest | 70 | 37,267 | | 6,000 |
| Elder trees | 75 | 127,601 | 48,200 | 60,250 |
| Golems | 75 | 41,145 | | |
| Ember drake | 75 | 93,494 | | |
| Royal salvage | 75 | 513,801 | | 118,179 |
| The Hollow King | 75 | 303,674 (3 Kingsblades in 2 h) | | |
| Sharks (swordfish, tuna) | 80 | 308,546 | 143,112 | 98,680 |
| Red hoppers, 5 traps | 80 | 260,408 | | 221,010 |
| **Mine sunsteel and verdite, Cinder Isle** | 85 | **32,101** | 11,940 | **3,850** |
| Mine gold, gems, cobalt, Ironback | 85 | 45,655 | 18,956 | 21,725 |
| Mine iron | 85 | 17,387 | 6,832 | 36,645 |
| Sharks | 99 | 399,079 | 189,640 | 111,040 |
| Pickpocket bandits | 99 | 138,489 | | 146,513 |

Monster rows are before food. Goods are priced at a quick sale, with 35 ticks added for every 27 items carried to the desk.

Honest fisher from a new character, selling everything: 59,500 at 2.7 h, 116,783 at 3.75 h, 319,220 at 5.9 h, 437,913 at 7.0 h (Fishing 59).

## 4. Making things: buy materials at the Exchange, craft, sell at the Exchange

144 of 183 recipes sell for more than their materials cost (burnt food ignored). 93 return 1.5 times or more, 59 about double or more.

| Loop | Level | Profit an hour | XP/h |
|---|---|---|---|
| Arrow shafts | Fletching 1 | 18,136 | 9,015 |
| Gold rings | Crafting 5 | 192,631 | 15,178 |
| Bowstring | Crafting 10 | 57,926 | 15,057 |
| Leather bodies | Crafting 14 | 55,515 | 31,548 |
| Bronze platebodies | Smithing 19 | 45,704 | 24,975 |
| Cut sapphires | Crafting 20 | 205,294 | 82,568 |
| Cut emeralds | Crafting 27 | 439,971 | 111,523 |
| Iron platebodies | Smithing 33 | 155,043 | 61,629 |
| Cut rubies | Crafting 34 | 955,261 | 142,288 |
| Chaos runes | Runecraft 35 | 239,880 | 29,690 |
| Prayer potions | Herblore 38 | 301,987 | 142,192 |
| Cut diamonds | Crafting 43 | 2,003,814 | 180,544 |
| Nature runes | Runecraft 44 | 634,040 | 43,459 |
| Steel platebodies | Smithing 48 | 450,248 | 92,736 |
| Ranging potions | Herblore 50 | 304,128 | 180,125 |
| Law runes | Runecraft 54 | 149,447 | 8,361 |
| Drakehide chaps | Crafting 60 | 702,604 | 155,830 |
| Yew shortbows (u) | Fletching 65 | 252,675 | 88,370 |
| Death runes | Runecraft 65 | 411,883 | 21,879 |
| Cobalt platebodies | Smithing 68 | 1,241,068 | 123,941 |
| Elder shortbows (u) | Fletching 80 | 594,183 | 109,095 |
| String elder bows | Fletching 80 | 1,536,915 | 134,181 |
| Verdite platebodies | Smithing 88 | 3,046,821 | 153,477 |
| Nature runes, two each | Runecraft 91 | 1,313,890 | 44,233 |
| Sunsteel platebodies | Smithing 99 | 9,434,371 | 185,570 |
| Cook sharks | Cooking 80 | -190,536 (half burn) | 83,710 |

**Plain crafter, new save, no trick.** Sells the starting kit (538 coins), sews vambraces, then gold rings and amulets, then cuts whatever gem the level allows.

| Pace per window | 10,000 | 100,000 | 319,220 | 451,220 | Crafting level |
|---|---|---|---|---|---|
| 1.8 s | 7 min | 21 min | 31 min | **35 min** | 46 |
| 6 s | 9 min | 26 min | 39 min | 45 min | 46 |
| 12 s | 12 min | 34 min | 51 min | 58 min | 46 |

## 5. Loops, proved by running them

| Loop | Needs | Result |
|---|---|---|
| Buy at -5%, sell at +5% (nature, law or death runes) | nothing | 15 one-hour runs from 1,000 coins: 16,112 lowest, 36,960 highest, never a loss. Re-list an offer that stalls for 4 minutes, because the guide price moves once an hour. Three-hour runs reach 10 to 18 million on paper, but offers that big need hundreds of presses of +100. Also done once with the real buttons: 7 runes bought at 132, sold at 146 |
| Buy royal salvage, sort it, sell the contents | 700 coins, no boat | 20,000 -> 553,020 in 1 h, and Sailing 1 -> 42. Listed at 528, contents average 933 |
| Same with frozen salvage | no boat | 20,000 -> 91,610 in 1 h, Sailing 32 |
| Same with merchant or small salvage | | loses a little money, still gives free Sailing XP |
| New save using the salvage trick only | combat level 3 | 451,220 coins after 34 and 36 minutes (two runs) |
| Staffs: Maelis (1,500) -> Exchange (about 1,617) | 12,000 coins | 113,110 an hour. Each staff refills every 18 s |
| Chaos, nature, law, death runes: Maelis -> Exchange | 200,000 coins | 55,796 an hour |
| Empty buckets -> fountain -> water | 50 coins | 13,725 an hour from the first minute |
| Port tasks: accept, drop, accept until all cargo goes to the best port | Sailing 70, brig | 65,183 -> 188,168 an hour (3 clicks a tick) or 133,843 (1 click a tick). At Sailing 40: 40,295 -> 107,270 |
| Frostholm race again and again | Sailing 45 | 162,300 an hour, full prize every time |
| Full tool rack: take a butterfly net, drop, repeat | Construction 40 | 24,178 an hour, very click-heavy. Harmless |

Checked and safe
- Shop to shop: every shop charges 100% and pays 40%.
- Shop -> craft -> shop: best is steel platebodies (+32 each, Smithing 48). Bram's bars refill at 200 an hour, so about 1,300 an hour.
- Shop -> High Alchemy: never pays by itself. Steel platebodies from Bram's bars gain 168 each, about 6,700 an hour.
- Sawmill: planks are worth exactly logs plus fee.
- Larder: 48 coins of food every 5 minutes. Supply tasks: 50 to 670 coins profit, once per port per 10 minutes.
- Starter tasks and quests: once only (8,000 and 5,700 coins).
- Dying: no copies made in the cases tried. It costs nothing if you walk back within 10 minutes.

## 6. High Alchemy and shops against the Exchange

For all 347 tradeable items the quick Exchange price is at least the High Alchemy price, before the 120 coin rune. Example: verdite platebody 5,760 by alchemy, 10,348 at the desk. Shops pay 40%.

## 7. Prices that make no sense

- Stringing a normal bow: 12 (unstrung) + 60 (string) = 72 -> bow worth 36. Oak: 94 -> 80.
- Smelting cobalt: 322 of ore and coal -> bar worth 264. Sunsteel: 2,520 -> 2,400. Steel: 97 -> 96.
- Daggers and pickaxes are worth less than their bars in every metal.
- One sunsteel bar (2,400) -> 50 nails (100 coins).
- Gems double when cut. Gold bar 200 -> ring 350 at Crafting 5. Platebody = 2.7 times its five bars.
- Bones cost 1 coin; big bones 60; drake bones 1,200. Coins per XP at the best altar: 0.06, 1.26, 5.24.
- Duskwing jar 246 heals 18 with no wait; a shark 987 heals 20 with a 3 tick wait.
- 20 cheap items sell to shops for 0 coins because each unit is rounded down. 1,000 feathers -> 0 coins.

## 8. Items with little or no use

Nothing at all: burnt food. Worn with no bonus: gold ring (the only ring in the game), gold amulet. Ferret: only wanted now and then at Saltwhistle.
Onion heals 1, cabbage heals 2; neither is in a recipe. Feet slot: only leather boots (+1). Silk: only the silk sail.
Weeds: 3 from each of 4 patches, once, then never again. So the rake and the compost bin stop mattering after 4 buckets of compost.

## 9. Other things seen while measuring

- Protect Item: the same three items are kept with it on or off. Only mentioned in db.gd:99 and a tooltip in panels.gd:170.
- Exchange offers do not move while the game is closed (0 of 100 coal after 8 hours); crops do.
- Collect: 30 coal with 27 free slots all went to the bank, with no message.
- Selling 890 oak logs (1 h of chopping) from the bank: 33 trips, 15.5 minutes, 14,240 coins. There are no bank notes and no bank at the desk.
- Offer window: quantity by -10, -1, +1, +10, +100 only; price by 5% steps only. No typing.
- Shop stock is not saved: empty shelf, save, load, full shelf.
- Frostholm task board: attacked by frost wolves (level 52) in 7 of 20 one-minute waits, 19 damage a minute on average. The other four boards: never.

## 10. Comparison facts looked up (search summaries, pages not opened)

- Old School RuneScape limits how many of each item can be bought every 4 hours, and has taxed Exchange sales since December 2021, now 2%. The tax also removes items from the game.
- Most items can be taken out of its bank as stackable notes.
- There, cutting a diamond loses roughly 760 coins for 107.5 XP. Here it gains about 1,056 for the same XP.
- Its High Alchemy acts as a floor under item prices. Here the Exchange price is always above it.

Sources: https://oldschool.runescape.wiki/w/Grand_Exchange_tax , https://oldschool.runescape.wiki/w/Update:Grand_Exchange_Tax_&_Item_Sink , https://oldschool.runescape.wiki/w/Bank_note , https://oldschool.runescape.wiki/w/Uncut_diamond , https://oldschool.runescape.wiki/w/RuneScape:Grand_Exchange_Market_Watch/Alchemy

## 11. A mistake I made and fixed

The first flipping test counted only cash and never re-listed stalled offers, so one run looked like a loss (1,000 -> 128 coins) while the bag was full of unsold runes. The 15 runs above count everything at the quick sale price.

## 12. Not measured

- Real people. The bots do not misclick, chat or get lost.
- Farming income was worked out, not run: two frostbloom herb patches give about 36,000 an hour at Farming 62.
- The boss at level 99 (the run was cut short).
