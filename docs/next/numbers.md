# OSRS by the numbers, and ours

## 1. The answer

**Our skills are at full size. Our world is about a tenth of the size it needs to be.**

- Skills, recipes, spells and prayers already match free-to-play OSRS. Adding more of those will not make it feel less like a demo.
- Land, buildings, people, quests, monsters, dungeons, music and long-term goals are 5 to 25 times too small.
- What is on screen is too bare and too repetitive. In free-to-play OSRS 6 of every 10 tiles on screen have something on them. In ours it is about 1 in 8.
- The grind is already as long as OSRS, or longer, with almost nothing new to find on the way.

Three numbers sum it up:

| | Ours | OSRS free-to-play |
|---|---|---|
| Run past every named place on the mainland | 1 min 57 s | 9 min 10 s |
| Different scenery shapes seen in the first 100 tiles you walk | 29 | 130 |
| Quests | 3, played through in 14 minutes | 25 |

## 2. How this was measured, and how far to trust it

**Ours.** I ran the game in my own copy.
- World, counts and screens: `(working copy)/research/numbers/probe_world.gd`
- A bot that trains each skill in the real game loop and plays the quests with real walking: `(working copy)/research/numbers/probe_bot.gd`, logs `bot_*.log` in the same folder
- 18 pictures from the default camera: `(working copy)/research/numbers/01_town_square.png` to `18_cinder_isle.png`

**OSRS.** The wiki cannot be opened from here, so I counted from public data where I could.

| Source | Used for | Date of data |
|---|---|---|
| [mejrs/data_osrs](https://github.com/mejrs/data_osrs) | All 5,019,330 placed objects and 24,110 character positions | 5 Nov 2026 |
| [Skretzo/shortest-path](https://github.com/Skretzo/shortest-path) | Which tiles can be walked on | Dec 2026 |
| [RuneLite](https://github.com/runelite/runelite) | Training actions, clue steps, courses, dungeons, bosses | 14 Dec 2026 |
| [osrs-dps-calc](https://github.com/weirdgloop/osrs-dps-calc) | Equipment, weapon classes, special attacks | 23 Nov 2026 |
| [osrsbox-db](https://github.com/osrsbox/osrsbox-db) | Items and monsters, with free or members flags | 30 Sep 2021 |
| [Wise Old Man](https://github.com/wise-old-man/wise-old-man) | Best XP rates, free and full | 21 Dec 2026 |
| Search summaries of the OSRS Wiki | Quests, diaries, collection log, music total | Late 2026 |

**A "screen"** is the same patch of ground in both games: our default camera (pitch 48, zoom 13, 1280 by 720) covers 585 tiles. I laid that shape over the OSRS map and averaged four directions. Things hidden under roofs are left out on both sides.

**Weak spots:**
- Free areas were cut out with rectangles, so a few members-only people and objects near the edges are included. Read those counts as "up to".
- Item and monster totals from osrsbox are from 2021. Today's are higher.
- Bot rates are for a simple player with no tricks. Allow 20% either way.
- Rates for Farming, Construction, Sailing and Firemaking were worked out from the code, not played.
- Targets are my own judgement, based on the ratios.

## 3. The main table

"First build" is where to be after the first big round. "Target" is where it stops feeling like a demo.

### World

| Thing | Ours now | OSRS free | OSRS full | First build | Target |
|---|---|---|---|---|---|
| Walkable surface tiles | 13,245 (main island 10,794) | about 120,000, plus 154,700 Wilderness | about 924,000 | 40,000 | **80,000** |
| Longest walk, running | 143 tiles, 43 s | 621 tiles, 3 min 6 s | 1,348 tiles, 6 min 44 s | 300 tiles | **450 tiles, 2 min 15 s** |
| Run past every named place | 389 tiles, 13 places | 1,833 tiles, 17 places | not measured | 900 tiles, 20 places | **1,500 tiles, 30 places** |
| Gap between neighbouring places | 26 tiles, 8 s | 91 tiles, 27 s | not measured | 60 tiles | **60 to 100 tiles, 18 to 30 s** |
| Towns and villages | 1 | 12 (my count) | not counted | 4 | **8** |
| Roofed buildings | 15 | 139 | 767 | 45 | **100** |
| Ladders and staircases | 2 | 373 | 2,285 | 25 | **80** |
| Doors that open and close | 0 | 390 | 1,806 | 40 | **100** |
| Dungeons | 1 | about 14 | 181 names | 3 | **8** |
| Dungeon floor tiles | 2,061 | about 18,000 | about 384,000 with instances | 6,000 | **14,000** |

### What is on screen (middle value over the whole mainland)

| Thing | Ours now | OSRS free | First build | Target |
|---|---|---|---|---|
| Pieces of scenery | 15 | 43 | 30 | **35 to 40** |
| Different scenery shapes | 6 | 17 | 10 | **12 to 14** |
| Small ground details | 11 | 266 | 140 | **150** |
| Tiles with anything on them | 12% | 60% | 40% | **45%** |
| Screens with five or fewer shapes | 44% | 5% | 15% | **under 8%** |
| Things you can use | 10 | 16 | 12 | **14** |
| People and creatures | 5 | 4 | 5 | **5** |

### Variety in the whole game

| Thing | Ours now | OSRS free | OSRS full | First build | Target |
|---|---|---|---|---|---|
| Scenery shapes | 106 | 1,590 (2,154 with Wilderness and dungeons) | 14,470 | 170 | **300** |
| Ground detail shapes | 9 | 369, but 10 of them make up 77% | 3,443 | 20 | **40** |
| Wall decoration shapes (signs, shutters, vines) | 1 | 294 | 952 | 12 | **30** |
| Things you can do to objects (verbs) | 64 | 146 | 594 | 80 | **110** |

### Life

| Thing | Ours now | OSRS free | OSRS full | First build | Target |
|---|---|---|---|---|---|
| Kinds of enemy | 21 | 139 (76 outside Wilderness and dungeons) | 554 | 45 | **80** |
| Characters placed | 188 | 3,828 (1,900 outside Wilderness and dungeons) | 24,110 | 550 | **1,200** |
| People you can talk to | 20 | up to 362 | up to 1,763 | 70 | **150** |
| Words of conversation | 1,700 | not found | not found | 18,000 | **48,000** |
| Shops | 14 | about 64 | about 279 | 20 | **36** |
| Repeatable bosses | 1 | [3](https://oldschool.runescape.wiki/w/Boss) | 72 on the high scores | 3 | **8** |
| Slayer-only monsters | 3 | members only | 105 (2021) | 8 | **20** |

### Story and goals

| Thing | Ours now | OSRS free | OSRS full | First build | Target |
|---|---|---|---|---|---|
| Quests | 3 | [25](https://oldschool.runescape.wiki/w/Quest_lookup) | [192](https://oldschool.runescape.wiki/w/Quest_lookup) | 10 | **24** |
| Quest points | 5 | 47 | 357 | 20 | **48** |
| Quest play time, skills already in place | 14 min | not found | [100 to 150 h](https://osrsmoneymaking.guide/news/how-long-does-it-take-to-get-quest-cape-in-osrs/) (guide site) | 4 h | **9 to 10 h** |
| Minigames | 0 | [4](https://oldschool.runescape.wiki/w/Minigames), all against other players | 49 on the map | 1 | **5** |
| Treasure clue steps | 0 | about 45 | about 1,000 | 40 | **150** |
| Region diary tasks | 0 (30 starter tasks) | members only | [492 in 12 areas](https://oldschool.runescape.wiki/w/Achievement_Diary) | 60 | **200 in 8 areas** |
| Combat tasks | 0 | not found | [655](https://oldschool.runescape.wiki/w/Combat_Achievements) | 20 | **80** |
| Collection log slots | 0 | part of the full log | [1,925](https://oldschool.runescape.wiki/w/Collection_log) | 120 | **350** |
| Random events | 0 | about 22 | about 22 | 3 | **8** |
| Pets | 0 | not found | [71 fit in the pet house](https://oldschool.runescape.wiki/w/Pet) | 5 | **20** |

### Character

| Thing | Ours now | OSRS free | OSRS full | First build | Target |
|---|---|---|---|---|---|
| Skills | 24 | [15](https://oldschool.runescape.wiki/w/Free-to-play) | 24 | 24 | **24, done** |
| Ways to earn XP | 327 | 282 | 1,577 | 350 | **450** |
| Items | 353 | 1,671 names, 800 tradeable (2021) | 8,303 names (2021) | 550 | **900** |
| Things to wear or wield | 119 | 910, many recoloured copies (2021) | 5,100 | 190 | **300** |
| Weapon classes with their own attack styles | 2 | 19 | 33 | 8 | **12** |
| Special attacks | 0 | not found | at least 53 | 8 | **20** |
| Spells | 19 | 31 | 182 | 30 | **45** |
| Prayers | 18 | 21 | 29 | 21 | **25** |
| Agility courses and shortcuts | 1 and 1 | members only | 21 and about 250 | 3 and 8 | **6 and 25** |
| Farming sites and patches | 1 and 4 | members only | 24 sites | 3 and 14 | **8 and 40** |
| Mining sites | 5 | 13 on the surface | 167 | 6 | **10** |

### Sound

| Thing | Ours now | OSRS free | OSRS full | First build | Target |
|---|---|---|---|---|---|
| Music tracks | 4, 32 to 40 s each | about 100 (my count) | [866](https://oldschool.runescape.wiki/w/Music) | 14 | **36, each 1:45 or longer** |
| Sound effects | 35 | not counted | not counted | 70 | **120** |

### Time

| Milestone | Ours now | OSRS free, best rates | OSRS full | Target |
|---|---|---|---|---|
| First level 99 | 24 h (Fletching) | 26 h (Cooking) | 15 h (Cooking, best rates) | **about 25 h, leave it** |
| Every skill at 99, one at a time | about 5,200 h | about 1,530 h for 13 skills | about 1,240 h at best rates. Record [771 h](https://gamesradar.com/this-mmo-is-the-only-place-youd-see-a-record-setting-771-hour-speedrun). Ordinary players [2,000 to 5,000 h](https://www.tonsofxp.com/blog/how-long-to-max-osrs-account) | **about 2,300 h** |
| All quests from a new character | about 4 h | not found | [150 to 400 h](https://osrsmoneymaking.guide/news/how-long-does-it-take-to-get-quest-cape-in-osrs/) (guide sites disagree) | **25 to 40 h** |

## 4. Density, place by place

Free-to-play OSRS and ours, mean of four camera directions. **Bold** marks the worst gaps.

| Place | Scenery pieces: ours, OSRS | Different shapes | Ground details | Usable things | People and creatures |
|---|---|---|---|---|---|
| Town | **9, 40** | **7, 22** | **1, 226** | 5, 15 | 6, 8 |
| Road | 15, 47 | 7, 12 | **9, 309** | 10, 29 | 5, 4 |
| Forest | 27, 36 | 5, 12 | 33, 324 | 25, 19 | 7, 3 |
| Mine | 23, 32 | 11, 10 | **3, 307** | 20, 20 | 1, 4 |
| Farm | 20, 66 | 7, 18 | 16, 231 | 15, 47 | 14, 18 |
| Docks | 18, 67 | 11, 22 | 8, 162 | 10, 14 | 4, 6 |
| Graveyard | 21, 69 | **4, 21** | 6, 218 | 5, 39 | 10, 8 |
| Monster camp | 14, 38 | 6, 14 | 22, 226 | 8, 17 | 7, 8 |
| Dungeon | **4, 157** | **2, 11** | **1, 113** | 1, 4 | 2, 10 |
| Islands | 15, 76 | 7, 15 | 12, 183 | 10, 13 | 6, 3 |

What this says:

1. **We are not short of people or things to click per screen.** We are short of things to look at, and of different things.
2. **The ground is the biggest gap.** Half of all walkable tiles in the free OSRS areas carry a small detail. In ours it is 2.7% (290 details on 10,794 tiles), and none at all in town.
3. **The dungeon is the barest place in the game:** 11 scenery shapes and 1.1 monsters per 100 tiles, against 1.9 to 4.5 in ordinary free-to-play dungeons.
4. **The open sea is allowed to be empty.** OSRS has 4 to 7 pieces per sea screen, and 30% of its sea screens hold nothing.

**Walking test.** Different scenery shapes seen so far on a walk through every place:

| Tiles walked | 1 | 50 | 100 | 200 | 300 | 381 | 1,076 |
|---|---|---|---|---|---|---|---|
| Ours | 9 | 28 | 29 | 39 | 50 | 63, end of the island | |
| OSRS free | 34 | 86 | 130 | 219 | 331 | about 370 | 650 |
| Kinds of creature, ours | 4 | 11 | 13 | 22 | 26 | 31 | |
| Kinds of creature, OSRS | 12 | 29 | 39 | 56 | 75 | about 86 | 158 |

### Screen budget to build to

This is also saved as `(working copy)/research/numbers/budget.json`. Scenery is close to OSRS. Ground detail is about 60% of OSRS, because our models are bolder.

| Place | Scenery | Shapes | Ground details | Ground shapes | Wall decorations | Usable kinds | People and creatures |
|---|---|---|---|---|---|---|---|
| City street | 40 | 20 | 100 | 6 | 25 | 7 | 8 |
| Village | 35 | 16 | 130 | 7 | 12 | 6 | 6 |
| Road | 35 | 12 | 180 | 7 | 0 | 3 | 4 |
| Forest | 45 | 12 | 200 | 8 | 0 | 4 | 4 |
| Mine | 32 | 12 | 140 | 6 | 0 | 6 | 3 |
| Farm | 45 | 15 | 150 | 7 | 4 | 6 | 12 |
| Docks | 45 | 18 | 80 | 6 | 5 | 6 | 6 |
| Ruins, graveyard | 50 | 15 | 150 | 7 | 10 | 4 | 7 |
| Monster camp | 35 | 13 | 150 | 7 | 4 | 4 | 8 |
| Dungeon | 30 | 10 | 80 | 4 | 8 | 2 | 5 |
| Island | 45 | 14 | 120 | 7 | 0 | 4 | 4 |
| Open sea | 5 | 3 | 0 | 0 | 0 | 1 | 0 |

**Make it a test.** Copy `View`, `look()` and `roofed()` from `probe_world.gd` into the test suite. Check a list of spots against the budget, plus every fourth walkable tile for the whole-map figures. The whole run takes about 30 seconds.

### Does the budget work? I tried it

I dressed six places to this budget with **only models we already have**.

- Pictures, today on the left, dressed on the right: `(working copy)/research/numbers/detail/now_vs_dressed_1.png` and `now_vs_dressed_2.png`
- Code: `(working copy)/research/numbers/trial_dressing.gd.txt`
- Cost: 16 more draw calls (247 to 263) and 37,000 more triangles (30,000 to 67,000). That can be cut with simpler pebbles.

What I learned:

1. **Size matters more than count.** A first try with 0.35 tiny details per tile hardly showed at normal zoom (`before_after_1.png`). Clumps must be half a tile to a full tile wide.
2. **Random scatter works in the countryside.** The road, farm and goblin camp look clearly better.
3. **Random scatter looks wrong in town.** Loose stones on paving read as a mistake. Towns need placed groups: barrels by a door, a bench under a tree, washing on a line.
4. **Repeating the same models cannot reach the shape count.** With today's models the town screen reached 63 pieces but only 13 shapes. New models are needed.

## 5. What to model: 300 scenery shapes

In the free OSRS areas the 300 commonest shapes make up 82% of all scenery placed. So 300 gets most of the effect of 1,590.

| Group | OSRS free shapes | Our target | Notes |
|---|---|---|---|
| Shelves, chests, cupboards | 172 | 28 | Full, half empty, broken |
| Seats and tables | 136 | 24 | Laid, bare, tipped over |
| Bushes, ferns, plants | 102 | 28 | By region |
| Rocks and rubble | 83 | 22 | Small, medium, large, mossy, icy, black |
| Barrels, crates, sacks, pots | 81 | 24 | Single, stacked, open, spilled |
| Trees | 61 | 26 | Three shapes for each common species |
| Stalls, carts, signs, banners | 55 | 20 | One hanging sign per trade |
| Statues, pillars, ruins, graves | 54 | 22 | |
| Beds and household | 52 | 18 | |
| Fires, stoves, lamps, candles | 49 | 14 | |
| Stairs, ladders, trapdoors | 45 | 8 | |
| Ships, docks, wells, water | 44 | 14 | |
| Fences, gates, defences | 26 | 12 | |
| Tools and trade machines | 22 | 16 | |
| Stumps, roots, logs | 13 | 8 | |
| Crops | 12 | 10 | |
| One-off landmarks | many | 6 or more | One per town, seen nowhere else |

Also 40 ground detail shapes (5 to 8 per ground type, at most 24 triangles each) and 30 wall decorations (shutters, window boxes, vines, lanterns, shop signs, brackets, cracks, notices).

Every piece needs a name and a line of examine text. Today 37 of our 106 kinds, such as signposts, bookshelves, crates, beds and tombstones, cannot be clicked at all. They are drawn from `put()` and never reach `pick()` in `scripts/main.gd:123-126`.

## 6. What a town and a dungeon should contain

Measured from OSRS, then scaled for us.

| | OSRS village (mean of 7) | OSRS city (mean of 2) | Our town now | Our village | Our city |
|---|---|---|---|---|---|
| Walkable tiles | 2,757 | 10,646 | 1,371 | 2,000 to 2,500 | 6,000 |
| Roofed buildings | 7 | 22 | 11 | 7 to 8 | 22 |
| Buildings with an upstairs | not counted | not counted | 0 | 2 | 8 |
| Ladders and stairs | 12 | 74 | 0 | 6 | 20 |
| Shops | 4 | 8 | 8 | 3 | 8 |
| Different people to talk to | 17 | 58 | 10 | 12 | 40 |
| All characters in and around it | 58 | 188 | 21 | 30 | 70 |
| Scenery shapes | 93 | 232 | 28 | 45 | 100 |
| Kinds of usable thing | 27 | 70 | 15 | 18 | 40 |

**Build 2 cities and 6 villages.** That gives about 100 buildings with a few lone houses, 150 people and 36 shops, and matches the targets above. In free-to-play OSRS more than a third of all walkable land is settlement.

Rules for each settlement:
- **Do not give every town every service.** Today bank, forge, range, chapel and every shop stand within 20 tiles of each other, so there is no reason to travel. Give a village three services out of ten.
- One landmark, one quest giver, one music track and one wall and roof style that appear nowhere else.
- One reason to come back: a shop with unique stock, a guild with a level gate, or the only good fishing spot.

**Dungeons:**

| | OSRS free | Ours now | Target |
|---|---|---|---|
| Size of each | 725 to 3,282 tiles | 2,061 | 2 small (800), 4 medium (1,800), 2 large (2,600) |
| Monsters per 100 tiles | 1.9 to 4.5. The four-floor training dungeon has 6 to 10 | 1.1 | 3 |
| Kinds of monster in each | 3 to 13 | 7 | 4 to 8 |
| Scenery shapes in each | 11 to 68 | 11 | 20 or more |

## 7. What a player notices, and when

### First hour

| What they notice | Ratio, OSRS to ours |
|---|---|
| Bare ground | town more than 200 to 1, roads 35 to 1, forest 10 to 1 |
| Few objects in town | 4.3 to 1 |
| The same shapes again and again | 4.5 to 1 in the first 100 tiles |
| The whole island crossed in 43 seconds | 4.3 to 1 |
| Two of the three quests done in 4 min 31 s of play | 25 quests against 3 |
| The same 37-second tune, about 97 times an hour | 25 to 1 |
| Four villagers sharing five lines | up to 362 talkers against 20 |

They will **not** notice the number of skills, recipes, spells or prayers, or the number of people per screen. Those are fine.

### First five hours

| What they notice | The numbers |
|---|---|
| The story is over | All three quests by about hour 4. The final boss dies to a level 30 fighter with about 15 lobsters: 6 wins out of 6 in the bot test, in about 200 seconds |
| No better gear | Attack and Defence 40, the top of the ordinary gear, arrive after 2.6 hours each. The last weapon, at Attack 50, after 5.2 |
| All melee weapons play the same | 2 sets of attack styles against 19 |
| One dungeon, one boss, 21 kinds of enemy | about 14, 3 and 139 |
| Nowhere new to go | 13 places. The islands beyond Gull Rock wait for Sailing 15, 35 and 55 |

### First twenty hours

| What they notice | The numbers |
|---|---|
| Nothing to collect or complete | No log, diaries, clues, combat tasks or pets |
| Levels stop bringing anything | See the last column of the next table |
| One place to train each skill | One agility course for all 99 levels |
| No surprises | No random events or minigames |

## 8. Hours to level 99, skill by skill

Ours, from the bot. OSRS figures use the Wise Old Man best-rate tables, so real players take longer.

| Skill | Ours | OSRS full | OSRS free | Last new unlock | Time left after it | Target |
|---|---|---|---|---|---|---|
| Slayer | **1,288 h** | 167 | none | 45 | 99% | 300 |
| Agility | **731 h** | 159 | none | 15 | 100% | 170 |
| Mining | **349 h** | 118 | 202 | 85 | 75% | 180 |
| Farming | **342 h** | 8 | none | 62 | 96% | 60 |
| Attack, Strength, Defence, each | 285 h | 31 to 61 | 145 to 162 | 40 to 50 | 98% | 130 |
| Ranged | 285 h | 46 | 164 | 55 | 98% | 120 |
| Runecraft | 173 h | 148 | 174 | 65 | 96% | 150 |
| Woodcutting | 169 h | 63 | 125 | 75 | 89% | 110 |
| Thieving | 147 h | 42 | none | 65 | 91% | 100 |
| Magic | 138 h | trained with others | trained with others | 59 | 95% | 110 |
| Fishing | 137 h | 100 | 166 | 76 | 85% | 130 |
| Smithing | 117 h | 28 | 48 | 95 | 32% | 70 |
| Hunter | 90 h | 49 | none | 80 | 75% | 90 |
| Sailing | 87 h | 69 | none | 70 | 89% | 87 |
| Prayer | 72 h | 7 | 82 | 43 | 98% | 60 |
| Cooking | 69 h | 15 | 26 | 80 | 79% | 45 |
| Herblore | 61 h | 23 | none | 62 | 97% | 61 |
| Crafting | 47 h | 30 | 44 | 70 | 94% | 47 |
| Construction | 32 h | 13 | none | 78 | 80% | 32 |
| Firemaking | 32 h | 17 | 45 | 75 | 84% | 32 |
| Fletching | 24 h | trained with others | none | 85 | 72% | 24 |

**The five that are out of line, and the fix:**

1. **Agility.** A lap pays 105 XP whatever your level (`scripts/core/actions.gd:456` and `:464`), so 99 takes about 124,000 laps of the same six obstacles. Add courses at levels 1, 20, 35, 50, 65 and 80, worth about 9,000, 18,000, 35,000, 55,000, 75,000 and 95,000 XP an hour. Add 25 shortcuts.
2. **Slayer.** The best task gives 12,700 XP an hour at level 90. Add 17 monsters that need Slayer 5 to 95, with 60 to 250 Hitpoints, in groups of 6 to 10. Aim for 25,000 XP an hour at 50 and 50,000 at 90.
3. **Mining.** Better ore is worse training: iron gives 37,000 XP an hour and sunsteel 1,000, because two rocks take 8 minutes to come back. Add a deep seam that never runs out at levels 30, 60 and 85, for 45,000, 70,000 and 85,000 XP an hour.
4. **Farming.** Four patches in the whole game. Go to 40 patches on 8 sites, with trees and bushes at higher levels.
5. **Fighting skills.** 49,000 XP an hour at level 90, because gear stops at 40. Add gear at 50, 60, 70 and 80, and enemies with 100 to 250 Hitpoints for those levels.

**Rule for every skill:** at least three new things after level 70, and no gap longer than 10 levels. Today 13 of the 24 skills have nothing at all after level 70. In OSRS only Prayer comes close to that.

## 9. Building list

### Quests: 24

| Type | How many | Stages each | Play time each | Words each |
|---|---|---|---|---|
| Short | 8 | 3 to 4 | 5 to 10 min | 800 |
| Medium | 9 | 5 to 7 | 15 to 25 min | 1,500 |
| Long | 5 | 8 to 10 | 30 to 45 min | 2,500 |
| Finale | 2 | 12 or more | 60 min | 4,000 |

- That is about 9 hours and 40,000 words. With 150 people at about 50 words each, the total is 48,000.
- At least 6 should unlock a place, 4 a new kind of transport and 4 a spell, prayer or piece of gear.
- Move the Hollow King to be the end of a chain of five quests, and make him a fight for level 60: about 250 Hitpoints, a max hit of 20 and a special move to avoid.

### Enemies: 80 kinds

| Level | OSRS free (names) | Ours now | Target |
|---|---|---|---|
| 1 to 5 | 30 | 5 | 12 |
| 6 to 15 | 17 | 3 | 12 |
| 16 to 30 | 25 | 5 | 16 |
| 31 to 50 | 20 | 4 | 16 |
| 51 to 80 | 4 | 2 | 12 |
| 81 to 130 | 8 | 2 | 8 |
| Over 130 | 2 | 0 | 4 |

- At least 40 body models. Colour changes can cover the rest.
- Place about 10 to 12 characters per 1,000 surface tiles. That is today's rate, and OSRS is about 16. Add 3 per 100 dungeon tiles.
- Drop tables are nearly long enough already: 7 rows in the middle, against 9 in free-to-play OSRS. Add a shared rare table and one unique drop per kind instead of longer lists.

### Music: 36 tracks

- 8 settlements, 10 regions, 8 dungeons, 4 seas, 3 bosses, 3 special. Each at least 1:45 with two or three sections.
- For scale, one well-known OSRS harbour track runs [2:08](https://oldschool.runescape.wiki/w/RuneScape:Original_Soundtrack_Classics).
- Give each its own area and an "unlocked" message, and list them in a music tab. That alone is a collection of 36.
- Size: about 160 KB a minute at today's quality, so 72 minutes is about 11.5 MB. For the browser build, load each track when it is first needed.

### Goals

| Part | Size | What it holds |
|---|---|---|
| Collection log | 350 slots | Unique drops, clue rewards, pets, minigame rewards, sets of gear |
| Region diaries | 200 tasks in 8 regions | Easy, medium, hard and elite in each, with a reward item per region |
| Clues | 150 steps in 4 tiers | Riddles, maps, "do this gesture here", digging spots, locked boxes |
| Combat tasks | 80 | Kill in a certain way, or within a time |
| Pets | 20 | One per boss, one per gathering skill |

### Combat

- 12 weapon classes, each with its own set of styles, and three damage types (stab, slash, crush) with matching armour strengths. Today `scripts/core/combat.gd:5-6` holds one melee list and one ranged list, and items have a single `atk_melee` and `def_melee`.
- 20 weapons with a special attack, sharing one energy bar.

## 10. Order of work

1. **Make every screen fuller.** Ground cover pass, 65 new models, names on every prop, wall decorations, placed groups in town. Smallest effort for the biggest visible change.
2. **Triple the land** to 40,000 tiles with 4 settlements, 3 dungeons, 45 enemies, 70 people and 10 quests. Do not grow the map ahead of what fills it: every 1,000 new tiles needs about 11 characters, 2 people to talk to, 1 building and 4 new shapes.
3. **Give it music and goals.** 14 tracks, collection log, 2 diaries, first clues.
4. **Fix the long game.** Agility courses, Slayer monsters, gear above 40, special attacks.
5. **Double again** to the target column.

**Do not spend time on** more recipes, spells, prayers or ordinary items before step 4. They are already at free-to-play size.

**How far apart to put things.** The Witcher 3 team worked to a rule of [something interesting every 40 seconds](https://uu.diva-portal.org/smash/get/diva2:1569059/FULLTEXT01.pdf). OSRS places are 27 seconds apart at a run. Ours are 8 seconds apart, which is why the island feels like a model village. Aim for 18 to 30 seconds, with something small in between.

## 11. Faults I found on the way

1. **Scatter places far less than it asks for.** `_scenery()` tries 900 times (`scripts/world/map_data.gd:385`), but only about 290 details end up on the main island. `used()` refuses any tile next to a path or on levelled ground, so the town gets none.
2. **The Frozen Reach has one iceberg.** `_sea()` tries 260 times for up to 34 pieces (`scripts/world/map_data.gd:473`) and places 12: eleven sea stacks and one iceberg.
3. **The surface leaks into the dungeon.** The sand round the docks (`scripts/world/map_data.gd:169`) spills past row 128. 70 sand tiles float beyond the dungeon wall and show on its minimap. See `14_dungeon_golems.png`.
4. **The final boss is too easy** for a finale, as shown in section 7.

## 12. Our measured XP rates

XP per hour at each level, best method found by the bot. Supplies were free, but bank trips were walked.

| Skill | 1 | 10 | 20 | 30 | 40 | 50 | 60 | 75 | 90 |
|---|---|---|---|---|---|---|---|---|---|
| Woodcutting | 13,800 | 16,800 | 25,800 | 45,100 | 52,900 | 59,600 | 70,700 | 75,600 | 80,000 |
| Mining | 11,300 | 13,600 | 22,100 | 31,500 | 35,800 | 37,400 | 37,100 | 37,100 | 37,000 |
| Fishing | 3,800 | 15,500 | 20,400 | 34,000 | 36,800 | 62,200 | 71,900 | 86,800 | 109,000 |
| Cooking | 27,200 | 31,700 | 64,400 | 77,500 | 88,500 | 110,400 | 130,900 | 169,400 | 224,700 |
| Smithing | 12,400 | 21,100 | 24,800 | 37,100 | 84,900 | 49,500 | 113,300 | 61,900 | 74,300 |
| Crafting | 25,000 | 25,000 | 130,000 | 175,500 | 221,000 | 279,500 | 279,500 | 277,100 | 277,100 |
| Fletching | 58,500 | 58,500 | 112,500 | 225,000 | 225,000 | 337,500 | 450,000 | 562,500 | 562,500 |
| Herblore | none | 42,000 | 84,000 | 126,000 | 147,000 | 184,800 | 198,200 | 218,400 | 218,400 |
| Agility | 17,800 | 17,800 | 17,800 | 17,800 | 17,800 | 17,800 | 17,800 | 17,800 | 17,800 |
| Thieving | 5,200 | 9,900 | 10,900 | 14,200 | 28,100 | 31,800 | 59,300 | 75,500 | 117,300 |
| Melee | 4,800 | 9,200 | 14,000 | 18,100 | 24,500 | 35,000 | 36,500 | 44,200 | 49,200 |
| Magic, fighting | 7,400 | 12,300 | 19,600 | 30,000 | 32,900 | not measured | 30,900 | 31,200 | 31,900 |

Slayer: 4,400 at 30, 5,900 at 40, 7,900 at 50, 7,200 at 60, 12,700 at 90. Hunter: 7,000 at 1, 45,900 at 30, 134,400 at 65, 183,600 at 90. Runecraft: 38,200 at 1, 56,000 at 5, 59,500 at 35, 75,600 at 44.

**The quest run**, from a new character, running, not counting reading time: guide met at 1 s, cake quest done at 1 min 50 s, ledger quest done at 4 min 31 s. The last quest, with level 40 fighting skills given to the bot, took another 9 min 29 s.

## 13. Other sources

- Free-to-play skills and quests: https://oldschool.runescape.wiki/w/Free-to-play. The wiki's own pages disagree on whether it is 24 or 25 free quests and 182 or 192 in all. I used the newest page, dated 25 November 2026.
- Free prayers, up to Mystic Might: https://oldschool.runescape.wiki/w/Prayer
- Clue lengths by tier: https://oldschool.runescape.wiki/w/Treasure_Trails
- The 40-second rule, second report: https://www.tweaktown.com/news/59420/witcher-3s-40-second-rule-kept-players-engaged/index.html
- One guide site guesses 500 to 800 hours to finish everything free players can do. It gives no source, so I did not use it: https://osrsguru.com/guides/osrs-members-vs-f2p-comparison-2026.html
