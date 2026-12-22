# Hearthmoor: what makes OSRS a whole game, and a design to get there

Written 22 December 2026. This is the design researcher's report. It has two halves: what the research says (parts 1 to 3), and a design that a builder can follow (parts 4 to 13).

## How to use this

**If you are building one region**, read part 4 (rules), part 7 (shared systems) and your region in part 8. Nothing else is needed.

**Ready-made files.** Everything in the tables here also exists as files that load in the new engine (the one with content packs). They are in `docs/next/data/`:

| File | What it holds | Where it goes |
|---|---|---|
| `items_common.json` | 295 new items (materials, food, potions, gear, pets, quest things) in the shape of `items.json` | `data/items_common.json` |
| `common.gd` | A pack: 121 recipes, 5 spells, 6 prayers, 15 crops, 2 logs, 2 altars | `scripts/content/common/` |
| `rows_<region>.gd` | Ten files. People and monsters with drops and colours, shops, quests, area tasks, Slayer rows | in the region's pack: `func tables(): return preload("rows_fen.gd").tables()` |
| `build_<region>.gd`, `objects_greybox.gd` | Grey boxes: ground, roads, buildings, people, monsters and one cave for each of the five new regions, plus the causeway | call from the pack's `build(m)` |
| `maps/*.png`, `shots/*.png` | A plan of each new region, and pictures of the grey boxes in the game | to look at |

**What was tested**, in a private copy of the new engine:
- All files load together: 648 items, 304 recipes, 162 kinds of people and monsters, 42 quests, 10 task lists. No row points at something that does not exist.
- All 42 quests can be finished in some order starting from nothing, for 90 quest points.
- The grey boxes pass the engine's own reach test: 2,375 checks, none failed. You can walk from Hearthmoor square to every person, monster and object.
- 16 of the 59 new monsters were fought 12 times each in the engine. Times and damage matched the design's calculator closely.
- Every logic puzzle was solved by brute force. Each has exactly one answer, except where the text says otherwise.

**What was not tested or not made:** the quest scripts and boss brains (only their rows and rules exist), 3D models and icons for the new items, how a browser copes with the bigger world, and the long-run balance of money.

All names, writing and maps here are original as far as I know. I did not search the web for the names, because searches may not contain project text. Check the ones you decide to keep.

---

## 1. The short answer

A set of systems lets you raise 24 numbers. A game gives you reasons to care which one goes up next.

In OSRS almost everything you finish opens something else. A quest needs a fish, a nail and a spell. The reward is the right to wear a piece of armour, or a road to a place you could not go. That place has an ore, a monster and another quest. A popular guide tells players to keep three goals going at once: one unlock, one level to reach and one thing they simply enjoy ([guide](https://cfnboost.com/blog/old-school-runescape/guides/osrs-progression-guide-cfnboost)).

Hearthmoor has the numbers and very little of the web. I measured it:

| | OSRS | Hearthmoor today | This design |
|---|---|---|---|
| Quests | 192, of which 25 are free ([list, November 2026](https://oldschoolrunescape.org/quests/)) | 3 | 42 |
| Quests whose reward unlocks something | most of them, by a new player's account ([TechRadar](https://www.techradar.com/gaming/old-school-runescape-has-officially-taken-over-my-life-and-i-deeply-regret-not-trying-it-out-sooner)) | 1 of 3 (the crypt door). The cake quest promises "use my ranges", but they were never locked | 42 of 42 |
| Links from one skill's product to another skill | - | 38. Thirteen skills make nothing any other skill wants (not counting a fire to cook on, or a potion's boost) | 171. None left out |
| Highest new combat unlock | - | gear at 50 (thrown hoppers at 55), spells at 59 | gear at 85, spells at 88 |
| Hardest fight | - | One boss. At level 60 in the best gear I beat him 25 times out of 25 without eating. Level 60 is 2% of the XP to 99 | 11 bosses, the last meant for level 95 |
| Bosses on the free game alone | 3 ([OSRS Wiki](https://oldschool.runescape.wiki/w/Free-to-play)) | 1 | 11 |
| Collection log | 1,925 slots ([OSRS Wiki](https://oldschool.runescape.wiki/w/Collection_log)) | none | about 300 |
| Treasure hunts | 638 unique rewards ([OSRS Wiki](https://oldschool.runescape.wiki/w/Treasure_Trails)) | none | 4 tiers, 48 steps written here, 64 rewards |
| Area tasks | 4 tiers in every region ([OSRS Wiki](https://oldschool.runescape.wiki/w/Achievement_Diary)) | 30 starter tasks | 194 tasks in 10 areas |
| Land you can walk on | - | about 14,000 tiles. The farthest named place on the main island is a 17 second run from the square | about 71,000 tiles, 105 seconds |
| Places to do one thing | - | 39 of the 66 kinds of object exist in one place only. All ores from copper to cobalt are in one field | nearly everything in at least two |
| Everything anybody says | - | 87 written lines, 1,433 words, and 8 one-liners for villagers | 42 quests with their own voices |

The closest warning is a modern game. *Brighter Shores*, by RuneScape's original creator, launched with many professions. PC Gamer's review was titled "lots of professions and little wonder" and said it was too closed off into separate boxes, with every unlock announced in advance ([PC Gamer](https://www.pcgamer.com/games/mmo/brighter-shores-is-a-runescape-successor-with-lots-of-professions-and-little-wonder/)). Steam reviewers said that, unlike RuneScape, the skills do not interact, and that cooking only exists to make money ([Steam reviews](https://steamcommunity.com/app/2791440/reviews/?browsefilter=toprated)). That is a fair description of Hearthmoor today.

---

## 2. What the research says

I could not open web pages from this machine, so quotes come from search results that quoted the pages. Check a page before quoting it in public.

**1. Finishing something opens something.** A first-time player at TechRadar wrote that most quests "feel like they unlock something substantial upon completion" ([TechRadar](https://www.techradar.com/gaming/old-school-runescape-has-officially-taken-over-my-life-and-i-deeply-regret-not-trying-it-out-sooner)). The wiki lists new areas, spells, equipment and travel as quest rewards ([OSRS Wiki](https://oldschool.runescape.wiki/w/Quests)). One quest opens a whole region with its own quests, Slayer tasks and dungeons ([guide](https://tonsofxp.com/blog/osrs-members-starting-quests)).
*Here:* every quest below unlocks a place, a spell, gear, travel or a way to train. XP is the garnish.

**2. Skills feed each other.** This is the thing players missed most in Brighter Shores (above). Reviewers of the single-player RuneScape-like Melvor Idle praise the opposite: the skills are "all interconnected" ([review](https://reviewsbysupersven.com/melvor-idle/)). So it works with nobody else online.
*Here:* candles, glass, stone, silk and cooked dishes each pass through three or more skills (part 10).

**3. Small, medium and long goals overlap.** Jagex tells new players that every log, rock and swing is moving them towards "some goal or another", and that they will plan the next grind while working on the current one ([Jagex guide](https://secure.runescape.com/m=news/new-player-guide-what-do-i-do-in-old-school-runescape?oldschool=1)).
*Here:* part 11 shows what is on offer at 5 minutes, an hour, an evening, a week and a season.

**4. Nothing you did is thrown away.** The developers call it permanent progression: achievements and gear are not made useless by the next update ([NME](https://www.nme.com/features/gaming-features/runescape-interview-25-years-old-school-rebirth-3927966), [The Escapist](https://www.escapistmagazine.com/news-old-school-runescape-jagex-interview/), [CGMagazine](https://www.cgmagonline.com/interviews/runefest-2026-old-school-runescape/)). World of Warcraft players who moved over said the same thing in their own words: no fear of missing out, "and your progress matters" ([GamesRadar](https://www.gamesradar.com/games/mmo/there-isnt-fomo-and-your-progress-matters-an-mmo-migration-turns-to-revelation-for-some-with-a-world-of-warcraft-horde-becoming-a-wave-of-runescape-enjoyers/)).
*Here:* copper and tin come back at Smithing 78 for bellmetal. New gear leaves the Kingsblade, hoppers and drake hide with a job.

**5. Quests are short stories with a puzzle in them.** PC Gamer says the world is built through quests that work like short stories, and picks out a quest where every person you help sends you to somebody else ([PC Gamer review](https://www.pcgamer.com/old-school-runescape-review/)). Another piece describes hundreds of self-contained vignettes, not one main plot ([PC Gamer tour](https://www.pcgamer.com/touring-old-school-runescape-where-2007-never-ended/)). A developer describes the quests as puzzles with good writing ([The Escapist](https://www.escapistmagazine.com/news-old-school-runescape-jagex-interview/)). Mod Ash was proudest that players told each other to read his dialogue and not skip it ([interview](https://thegamenarrative.com/2025/09/13/interview-mod-ash/)).
*Here:* ten quests carry one story. The other 32 stand alone. Each has one puzzle, choice or twist, and is funny in under 60 words of dialogue.

**6. Leave something to find.** PC Gamer's complaint about Brighter Shores was that every unlock is announced, so there is no room for discovery (above).
*Here:* there is a door standing alone in a field from the first minute, a recipe card that hides the last line of the last quest, and a rule that skill guides leave out nests, secret steps and pets.

**7. Being able to lose something makes choices matter.** Jagex changed death to bring back a sense of danger while going easy on learners ([OSRS Wiki, update notes](https://oldschool.runescape.wiki/w/Update%3ADeath_Changes)). The TechRadar writer said the risk made them think about what to carry.
*Here:* the Forfeit, where you choose how much to risk and only today's haul is at stake (part 7).

**8. Rare things, and somewhere to put them.** The collection log has ranks at 100 slots and up, so there is always a next step ([OSRS Wiki](https://oldschool.runescape.wiki/w/Collection_log)). Pets are pure luck and pure show, and a house can display up to 71 ([OSRS Wiki](https://oldschool.runescape.wiki/w/Pet)). A drop roll does not remember the last one, except for a few with bad luck protection ([OSRS Wiki](https://oldschool.runescape.wiki/w/Drop_rate)).
*Here:* a museum whose empty cases fill with what you find.

**9. The free part stands alone because it has a summit.** Dragon Slayer asks for 32 quest points out of the free game's 46, wants things made with half a dozen skills (a bowl, nails, planks, a lobster pot, silk, a spell) and pays with the right to wear the best free armour ([guide](https://www.highgroundgaming.com/osrs-dragon-slayer-quest-guide/), [guide](https://osrstoolkit.com/quests/dragon-slayer-i/), [quest list](https://oldschool.runescape.wiki/w/Free-to-play_Quests)). Two thirds of everything else leads up to one fight.
*Here:* the Hollow King is the first summit, Old Maud the second and the Tallyman the last.

**10. It works alone.** Many of the World of Warcraft newcomers chose Ironman accounts, which cannot trade ([GamesRadar](https://www.gamesradar.com/games/mmo/there-isnt-fomo-and-your-progress-matters-an-mmo-migration-turns-to-revelation-for-some-with-a-world-of-warcraft-horde-becoming-a-wave-of-runescape-enjoyers/)). The TechRadar writer played one and called it one of the most fun experiences in years.
*Here:* nothing needs another player. The Exchange stays, but rare things cannot be bought on it.

**My own judgement, not from a source:** the order of importance above, the claim that the web of unlocks matters more than any single feature, and all numbers in the design.

---

## 3. What is wrong today, in one paragraph each

**Quests do not gate anything.** Outside the conversations, the code asks about quest progress in four places, and all but one are bookkeeping. The one real gate is the crypt.

**The top half of the game is empty.** Nothing new to wield after 55, to cast after 59 or to fight after the drake at 95. Monsters have no accuracy bonus, so for a level 99 player in sunsteel plate the drake's claws miss about nine times in ten.

**Every place is a showroom.** Copper to cobalt in one field, next to a furnace, an anvil and a bank chest. There is no journey in it.

**Some skills are one activity for ever.** Agility is one course that gives 21,900 XP an hour at level 1 and at level 98. That is 595 hours of the same six obstacles.

**Nothing rare is noticed.** The Kingsblade and a few mystic robes are rare, but nothing tells you so when one drops and nothing remembers that you found it.

---

## 4. Rules for every pack

1. Every quest unlocks a place, travel, gear, a spell or a way to train. If the only reward is XP, it is not finished.
2. Every new material is wanted by at least two skills. Every region gives something to at least five.
3. Every quest has one puzzle, one choice or one twist. Say what the puzzle is in one sentence. It must be solvable from what is on screen or in the bag.
4. Every person has one dry examine line, one thing they want and one thing they get wrong.
5. People remember. After a quest, at least two people elsewhere have a new line about it. Gaffer Bly always has one.
6. Something in every region is visible long before it can be used, and does not explain itself.
7. Every region has one landmark you can steer by from its edge.
8. Every region has a reason to come back every day, every week and once in a while.
9. Every monster drops one thing nothing else drops, or drops it twice as often.
10. Never take away. New gear leaves the old gear a job.
11. Talk is short. No line over 140 characters. Two lines, then the player does something.
12. Do not list secrets. Nests, pets, secret steps and the last treasure tier stay out of the skill guides.

---

## 5. The world

The old island keeps its coordinates. The new land lies straight to the south, joined by a causeway that starts on the beach west of the docks, so every sea route that works today still works.

| Plot | Map position (x, z) | Size | Joined to |
|---|---|---|---|
| The Low Road | 14, 114 | 62 x 42 | Hearthmoor beach at (28,116), Tallowgate |
| Tallowgate | 40, 156 | 112 x 96 | Low Road, Kettle Hills (east gate), Fen and Glassmoor (south) |
| Sallowfen | 8, 252 | 96 x 112 | Tallowgate south road |
| Kettle Hills | 152, 150 | 112 x 102 | Tallowgate east gate, Glassmoor (south pass), Forfeit |
| Glassmoor | 104, 252 | 128 x 112 | Kettle Hills, Fen, Forfeit |
| The Forfeit | 232, 252 | 128 x 112 | Glassmoor, Kettle Hills |

Real walking distances in the grey boxes, at two tiles a tick running:

| From | To | Tiles | Run | Walk |
|---|---|---|---|---|
| Hearthmoor square | Tallowgate square | 155 | 47 s | 93 s |
| Tallowgate | Stiltwick | 94 | 28 s | 56 s |
| Tallowgate | Kettlebeck | 115 | 35 s | 69 s |
| Kettlebeck | Lantern Wells | 95 | 29 s | 57 s |
| Lantern Wells | The Last Straw | 109 | 33 s | 65 s |
| Hearthmoor square | The Counting House | 351 | 105 s | 211 s |

Towns are 28 to 47 seconds apart. That is long enough to be a journey and short enough to do for one errand. Aim for something to do or look at every 15 tiles.

**How the player gets faster**, in the order it is earned: run energy (Agility), the carrier's cart (The Low Road), teleports from each region's main quest, the Old Doors, the Underwick, the punts, the Cupboard, short cuts, the ring of recall, the house portal, Crispin's coach.

**The first hour:** Hearthmoor is unchanged for the first twenty minutes. The Low Road needs two quest points, so a new player sees Tallowgate in their first evening. Fen, Kettle Hills, Glassmoor and Forfeit are each shut by one quest.

**Moving things that exist today:**
- Ironback: leave copper, tin, iron, silver, four coal and two gold on the surface. Move cobalt, gems and the rest of the coal and gold into the Deep. Keep essence outside.
- Put the furnace and bank chest at the pithead camp, 12 tiles from the nearest ore, not in the middle of it.
- The four islands grow from about 600 tiles to about 2,000 each. Leave every port, chart spot, wreck and buoy where it is.

---

## 6. The story in one page

There is a gentleman called **the Tallyman**. He lends people what they want most. He is polite, he never lies, and he always collects. When he lends, the sum is cut as notches in a stick, the stick is split, and each side keeps half.

Six people borrowed from him:

| Who | Wanted | Got | Now |
|---|---|---|---|
| King Osmund | never to die | it, and the hunger | the Hollow King |
| Abbess Ysolde | her village never to be forgotten | nobody who hears the bell can forget | in the bell, Old Maud |
| Brenna Clinker | a fire that never goes out | a fire that never stops | the fire, Old Clinker |
| Jarl Hroald | a bit of peace and quiet | 140 years of snow | asleep, mid-yawn |
| Oriel Vane | to see everything | whatever she looks at turns to glass | blindfolded, at the bottom of a tower |
| Reeve Orrin Pell | one good harvest, in a hungry year | the harvest | the town of Hearthmoor falls due |

**Mr. Quill** is his clerk. He asked for one more hour to finish a letter. It has been a very long hour. Three hundred years ago he added a sum up wrong on purpose, on page seven, and has been waiting ever since for somebody to check.

**How it is told.** The first three quests, which exist, become the opening: the Reeve who takes his cake through a crack in the door, the ledger that was not the Ledger, the king who says "I paid". The player is not told there is a story until A Stick with Notches. Each main quest gives one tally half. The last quest gives the last line of a letter, and it has been in the player's bag since the first ten minutes.

**Main quests, in order:** A Cake for the Reeve, The Lost Ledger, The Hollow King, A Stick with Notches, Old Maud, A Watched Kettle, Peace and Quiet, The Lady Who Looked, Final Demand, Settling Up, and A Letter, Late.

**Tone.** Short, dry, friendly. Bad things are described politely. Nobody is stupid. Everybody is slightly wrong about one thing. The villain never raises his voice.

---

## 7. Shared systems

Build these before the regions. Each says what the new engine already has and what is missing.

### 7.1 Combat changes (small, and everything else depends on them)

All four are new keys on a monster row or an item. The first three are tested in my copy.

| Key | Where | What it does | Change in `combat.gd` |
|---|---|---|---|
| `acc` | monster | Accuracy bonus. Today it is always 0, so armour makes high monsters harmless | `var roll := (int(n.def.atk) + 9) * (64 + int(n.def.get("acc", 0)))` |
| `guard` | monster | `{"melee": 1.0, "ranged": 1.4, "magic": 0.6}` multiplies its defence for each style. Makes a second set of gear worth owning | pass the style to `npc_def_roll` and multiply |
| `mdmg` | item bonus | Adds a percentage to spell damage | in `max_hit`: `int(spell.max * (1.0 + Game.bonus("mdmg") / 100.0))` |
| `element` | monster | Spells of that element roll 30% better and hit 20% harder | match on the spell: air (Gale), water (Torrent), earth (Landslip), fire (Wildfire) |

**Give today's high monsters an `acc`:** ogre 8, smuggler 10, frost wolf 16, golem 44, Hollow King 45, drake 66. Effect in the calculator, at a sensible level in gear you can make: the King goes from 30 damage a fight to 46 (at level 56), the drake from 16 to 29 (at level 70).

**Crossbows.** Items with `bolts: true` need ammunition whose id ends in `_bolt`; bows need `_arrow`. They leave the shield slot free.

**Special attacks.** A second orb: 100 energy, 10 back every 30 seconds.

| Weapon | Name | Cost | Effect |
|---|---|---|---|
| Kingsblade | Hunger | 50 | Heals you for half the damage of this hit |
| Tollhammer | Toll | 50 | Cannot miss. Stuns for 3 ticks (bosses 1) |
| Shard sabre | Splinter | 25 | Two quick hits; each that lands bleeds 2 a tick for 5 ticks |
| Clinker maul | Quench | 60 | +25% damage; lowers its Defence by a fifth for the fight |
| Final Notice | Served | 50 | Two hits, both with +15% accuracy |
| Heron bow | Stoop | 55 | One arrow, double damage, needs 5 tiles of distance |
| Glass bow | Refract | 50 | Goes through the target and hits everything within 2 tiles behind it |
| The Last Word | Last Word | 60 | 40% more damage if the target is under a quarter health |

**Three conditions:** poison (3 damage every 15 ticks, 6 times; antidote), burning (2 a tick for 4 ticks; step into water or drink a cooling draught) and cold (run energy drains twice as fast; scarf, fire or stew).

### 7.2 Unlocks

Use `Quest.done(id)` for anything a quest opens. For anything opened another way, set `Game.flags["unlock_<key>"]`. The keys used in this design are listed with each quest. Two rules: the closed thing is always visible, and clicking it says in one line what it needs.

### 7.3 Rare drops

The engine has `rare: [[item, n]]`. Add:
- a message in the chat box and a sound the player will learn: "You find something rare: a tollhammer."
- the item goes into the collection log, with the number of kills it took.
- a small mercy: once you are past three times the rate without it, each kill counts double. Say so nowhere.
- monsters with a `rare` list show "Kills: 143" when examined.

### 7.4 The collection log, and the museum

A log that fills itself from what the player has ever held (`Game.record` can carry this). Pages, with about 300 slots:

| Page | Slots | What |
|---|---|---|
| Eleven bosses | 35 | 24 unique drops and 11 pets |
| Rare drops from ordinary monsters | 18 | quills, plates, rings, shields |
| Treasure hunts | 64 | 16 for each tier |
| Skilling pets | 16 | one for each skill that is not combat |
| Relics | 30 | six sets of five, from the Glassmoor digs |
| Fish worth weighing | 12 | the heaviest of each kind; slot fills at a target weight |
| Grumbold's stars | 25 | a dish counts when he gives it four or more |
| Sets | 42 | runner's 6, quiet 5, trapper's 4, eelskin 4, glasswing 4, wickwright 3, stargazer 3, bellmetal 5, clinker 4, boots 4 |
| Oven mitts, Pit ranks, thunderstone pieces | 20 | 5, 10 and 5 |
| Every knock | 13 | one Old Door each |
| Letters, notes and signs | 25 | things to read, one or two in each region |

After One Careful Owner the log is also a place. Thackle's museum has a case for every page. Each thing you find appears in its case with a card: what it is, when you found it, and one dry line. Every item in the building is a fake except yours.

Ranks at 25, 60, 110, 170, 230 and 280 slots: a coloured sash, a line in the visitors' book, and at 280 Thackle gives you the key.

### 7.5 Treasure hunts

Opened by Duchess and the Shinies. A **scrap** drops from monsters (rates are in the rows), nests, nest boxes, skilling (about 1 in 400 actions) and bottles at sea. One scrap of each tier at a time. Solve a step and Duchess brings the next.

| Tier | Steps | Typical level | Reward rolls |
|---|---|---|---|
| Shiny | 2 to 3 | 1 to 25 | 2 |
| Shinier | 3 to 4 | 20 to 45 | 3 |
| Shiniest | 4 to 5 | 45 to 70 | 4 |
| Unreasonably shiny | 5 to 7 | 65 up | 5 |

Step kinds: **riddle** (search a thing), **quote** (an examine line; talk to its owner), **drawing** (a sketch; dig), **compass** (cold, warm, hot; dig), **dress up** (wear these, do this emote), **errand** (bring it), **knock** (a code for an Old Door), **sum**, **guard** (something is sitting on it), **slide** (a puzzle picture) and **bottle** (by boat).

Each reward roll is 1 in 12 for something from that tier's 16 unique things, else supplies worth about 400, 1,500, 6,000 or 20,000 coins. The 16 in each tier: a full armour set in new colours (4 pieces, looks only), six hats or masks, three toys (things to wave, blow or drop), two ornaments for the house, and one useful thing. The useful ones: a **nice stick** (Shiny: points at the next step), **striped scarf** (Shinier: no cold), **folding stool** (Shiniest: sit anywhere, energy comes back twice as fast) and **Duchess's whistle** (Unreasonably shiny: she carries 28 items to your bank, five times a day).

Forty-eight steps are written in part 11.

### 7.6 Odd jobs (the daily loop)

A board in the Moot at Tallowgate, later one in every town. Opened by A Stick with Notches. It works like port tasks, for every skill.

- Three jobs at a time. Never two for the same skill. One in three is for a skill you have not used in the last hour of play.
- A job asks for 8 to 20 of something you can make, gather or kill, picked from the 25 levels under yours. One job in four also has to be carried to somebody in another town.
- Pay: 40% of the XP that work gave you, again; 1.3 times the value of the goods; and 2 to 6 **wax seals**.
- Every tenth job is a big one: three times the size, four times the seals, and somebody new to meet.

What seals buy: bank scroll 3, coal sack 60, essence satchels 40, 90 and 160, seed box 80, herb pouch 80, a fifth Exchange offer 120, a second house key (three houses use one bank) 150, a signpost with your name on it 400.

### 7.7 The Pit

Sergeant Holt's arena, Tallowgate. No quest needed. Ten ranked fighters, one at a time, levels 12, 20, 28, 37, 46, 56, 67, 79, 92 and 108. No food for ranks 1 to 4. Each has one trick, called out by name before it happens. After rank ten: endless waves with a score. Pays **pit marks** for gloves, practice blades and special-attack refills.

*Hold the gate* is the other event: three doors, five minutes, bash them shut and prop them with planks. Defence XP without killing anything.

### 7.8 The Old Doors

A door standing alone in every region (four on the islands). Opened by A Door in a Field. To use one you must have found it and learned its knock, four beats of long and short, which is scratched somewhere in that region. Sixteen patterns are possible and thirteen are used. The other three get a reply. Three trips a day are free, then 60 coins.

The Doorkeeper is a voice, always polite, a little lonely. It remarks on what you are wearing.

### 7.9 Goblin postboxes

Opened by Second-Class Post. Twelve red boxes: two in the Vale and one in each other region, with two in the Glassmoor. Put anything in and it goes to your bank. 50 coins for up to 28 items. One letter in a hundred comes back with a comment.

### 7.10 Risk: arrears

The Forfeit is this game's dangerous place. It is built for one player: you choose how long to stay.

- Crossing the line starts an account. **Arrears** go up by 1 every 10 ticks and by 1 for each 1,000 coins of anything you pick up, chop, mine or are given there.
- At 100, 250, 450, 700 and 1,000 you get a **notice**. For each notice: 10% more from every tree, rock and patch, 8% better odds on rare drops, and the monsters there hit 5% more often.
- Collectors come for you: one bailiff every 52 seconds at one notice, two hounds every 44 at two, a repossessor every 36 at three, two debt wraiths every 28 at four, an iron auditor every 20 at five.
- Teleports stop working above two notices. "You cannot leave with the account open." You have to walk out, past any of the seven stones.
- Outside, you settle: a fee of 3% of the haul for each notice. At three or more you also get a crate.
- If you die there, everything picked up since you crossed is taken. Your own things follow the normal rules, and what you did not keep waits an hour in Bettany's back room for 5% of its value.
- The carpet bag keeps 6 slots safe (10 after the medium area reward).

So the stake is today's haul, never the account.

### 7.11 Pets

They follow you, can be talked to (each has three lines), and live in the menagerie upstairs. No bonuses.

- **Boss pets**, 1 in 500 to 1 in 900 (in the rows).
- **Skilling pets**: the chance on each action is 1 in (base - 25 x level), with a base of 60,000 for quick actions, 25,000 for slow ones and 3,000 for laps, voyages and trees.

### 7.12 Capes

| Cape | For | What it does |
|---|---|---|
| Skill cape, 24 of them | level 99 | One small daily perk each: Cooking never burns, Agility refills energy twice a day, Runecraft goes straight to any altar you know, Slayer picks from two assignments, Farming has an extra compost charge |
| Storyteller's cape | all 42 quests | Teleports to any quest giver |
| Neighbour's cape | all 194 area tasks | Every area perk works everywhere it makes sense |
| Hearth cape | all quests, every hard area reward, every boss once, 200 log slots, every skill at 80 | The best cape. Changes colour with where you are. Marla puts one in the bakery window |

### 7.13 The house gets an upstairs

Opened by Good Bones. Trophy hall (30), attic workshop (42), menagerie (48), greenhouse with two patches (52), cellar with four ale barrels (57), observatory for scrolls and star charts (74). Miss Finch advises. After The Clockwork Suitor, Model Nine fetches from the bank, saws planks and cooks: 250 coins for ten trips.

### 7.14 What packs must send themselves

Area tasks listen to `Game.note(kind, what)`. The engine sends the ordinary ones. Packs send 94 special ones, such as `kill:old_maud_bare` for beating a boss in a certain way. They are listed under each region's tasks.

---

## 8. The ten regions

Each region is one content pack. Quests are listed where they start. Titles are followed by difficulty, quest points and the quest's id. "Wave" is the order to build them in.

| # | Region | Skill levels | Combat | Boss | Quests | Area tasks |
|---|---|---|---|---|---|---|
| 1 | The Vale (Hearthmoor, Millbrook, Saltwhistle) | 1-20 | 3-20 | - | 12 | 23 |
| 2 | Greyoak and Snibtown | 5-45 | 5-45 | The Broodmother | 3 | 20 |
| 3 | The East Bank (Ironback, the Ogre Hills, Bandit Hollow) | 10-55 | 15-55 | Red Nan | 3 | 20 |
| 4 | The Ashfields and the Hollow Depths | 20-90 | 20-95 | The Hollow King | 3 | 19 |
| 5 | The Four Seas (Gull Rock, Coconut Key, Frostholm, Cinder Isle) | 10-90 | 5-110 | One-Boot Bess, Jarl Hroald, The Ember Matriarch | 4 | 20 |
| 6 | Tallowgate | 10-60 | 7-50 | His Excellency | 5 | 20 |
| 7 | The Sallowfen | 20-75 | 24-75 | Old Maud | 4 | 20 |
| 8 | The Kettle Hills | 38-90 | 40-100 | Old Clinker | 3 | 19 |
| 9 | The Glassmoor | 55-99 | 58-110 | Oriel Vane | 3 | 18 |
| 10 | The Forfeit | 75-99 | 88-126 | The Tallyman | 2 | 15 |

---

### Region 1. The Vale (Hearthmoor, Millbrook, Saltwhistle)

*Home. A small town that has let itself go a little. Everybody is friendly and everybody owes somebody something.*

- **Levels:** skills 1-20, combat 3-20
- **Size:** today: x 44-82, z 28-119
- **Town or camp:** Hearthmoor. New buildings: the Reeve's Hall (8x7, west of the bank at about 34,52), the Sleeping Reeve inn (7x6 with an upstairs, about 75,74), a goblin postbox by the bank, an upstairs on the chapel and the mill.
- **Landmark:** The Reeve's Hall: the only door in town that never opens. Until it does.
- **Dungeon:** The Reeve's cellar (opens in Final Demand): four rooms, one very long list.
- **Old Door:** Standing alone in the grass south-east of Willow Pond, about (36,106). Visible from minute one. No house attached.
- **Reason to come back:** Bank, Exchange, your house, disease-free patches once the goose is hired, Slayer tasks, Mr. Quill on his bench. After every big quest somebody here says something new.
- **Music:** Hearthmoor (exists), Millbrook Morning, Saltwhistle Shanty

**People** (ids and colours are in the rows file)

| Who | What they are | How they sound |
|---|---|---|
| Reeve Orrin Pell | in the Hall. A voice through a door until Final Demand | "Is it Tuesday? Tell them I said it was Tuesday." |
| Mr. Quill | travelling clerk on the fountain bench. Ink on every finger. His watch has stopped | "No appointment necessary. No appointment possible." |
| Pip Marrow | nine, owns a magpie called Duchess | "She doesn't steal. She finds things early." |
| Dorrie Larch | landlady of the inn. Runs the rumour board | "Two rooms, one ghost, no refunds." |
| Gaffer Bly | oldest man in town. His one line changes with every quest you finish | "I remember when that was a field. It's still a field. I remember it, though." |
| Miller Joss Tull | the mill at Millbrook | "Grinds slow, grinds fine, grinds my back." |

**What you can gather or make**

| What | Level | Where |
|---|---|---|
| Clay | Mining 1 | three clay banks on the river east of the farm |
| Rabbit warrens | Hunter 27, with a ferret | north field, by the Timber Yard |
| Beehives | Farming 20, after The Goose Problem | Millbrook |
| Bush patch and fruit-tree patch | Farming 12 and 27 | Millbrook |
| Sand and kelp | bucket, bare hands | the beach west of the docks |
| Oak and willow planting plots | Farming 15 and 30 | Willow Pond |

**Monsters.** New: Goose (4), Shore crab (9), Strawman (12). Already here: chicken, rat, cow, villager, farmer, guard.

#### Quests that start here

#### A Cake for the Reeve
*Easy, 1 point. Id `cake`, wave 1, size S.*

**Starts:** Baker Marla (exists). **Needs:** nothing.

1. As today: an egg, a bucket of milk and a pot of flour for Marla.
2. New: Marla hands you her family recipe card at the start. It can be read. (Its seven first letters spell I WAITED. Nobody mentions this until the last quest in the game.)
3. New: she bakes it and you carry it to the Reeve's Hall yourself. The door opens a hand's width. A hand takes the cake.

**Twist.** The Reeve counts the candles under his breath and shuts the door quickly.

> **Marla:** It's the recipe my gran used, and hers. Butter, sugar, patience.  
> **The Reeve:** Twenty-one candles. Is that… no. No, that can't be right. Thank you. Good night.  
> **You:** It's ten in the morning.  
> **The Reeve:** Good night.  

**Reward.** 300 Cooking XP; 200 coins; Recipe card. The two ranges in the bakery stop working for strangers and start working for you: 5 levels less to stop burning. Today the quest promises "use my ranges whenever you like", but they were never locked.

**Opens:** `marlas_ovens`

#### The Lost Ledger
*Easy, 1 point. Id `ledger`, wave 1, size S.*

**Starts:** Odile (exists). **Needs:** nothing.

1. As today: get the ledger back from the goblin camp.
2. New: the goblin also drops half a stick with notches cut in it. Odile has never seen it before.
3. New: read the ledger before you hand it back. One page has a name scratched out so hard that the paper has torn.

**Twist.** The goblins did not want Odile's ledger. Somebody paid them to steal "the Ledger", and they are not detail people.

> **Odile:** A bit chewed, but I can read it. What's this stick?  
> **You:** I thought it was yours.  
> **Odile:** I sell sticks. That is not one of my sticks.  

**Reward.** 250 Attack, 250 Strength, 250 Defence XP; 500 coins; Notched stick. Odile buys at 50% of value for you instead of 40%.

**Opens:** `odile_fair_price`

#### Duchess and the Shinies
*Easy, 1 point. Id `magpie`, wave 1, size M.*

**Starts:** Pip Marrow, by the fountain. **Needs:** nothing.

1. Pip's magpie, Duchess, has been borrowing. Four people in town are missing something: ask Marla, Garrick, Father Aldous and Captain Rhea. Rhea says nothing is missing.
2. Duchess has left three scraps of torn paper. Each is a treasure hunt step. Scrap 1 is a drawing: the well, with a cross five tiles south. Dig there with a spade.
3. Scrap 2 is a riddle: "I turn all day and never travel. I eat wheat and never grow." Search the millstone.
4. Scrap 3 is a compass that says colder, warmer, hot. It leads to the hollow stump behind the Timber Yard.
5. Take the four things back.

**Puzzle.** The three scraps teach the three kinds of treasure step used everywhere later.

**Twist.** The fourth thing is a bravery medal. It was awarded to a chicken.

**Choice.** Ask Rhea about the medal, or say nothing. If you say nothing she remembers it in Rhea's Last Contract.

> **Captain Rhea:** I'm not missing anything.  
> **You:** It says "Sergeant Peck, for valour".  
> **Captain Rhea:** ...  
> **Captain Rhea:** Best soldier I ever served with. Give me that.  

**Reward.** 200 Thieving, 200 Hunter XP; Spade, one easy scrap. 

**Opens:** `treasure_hunts`

#### The Goose Problem
*Easy, 1 point. Id `goose`, wave 1, size S.*

**Starts:** Tansy, at Millbrook Farm. **Needs:** nothing.

1. A goose has taken over the corner of the farm where the beehives are. Tansy would like it back.
2. Fight it: it wins. (It cannot be killed in this quest. You lose 1 Hitpoint and the respect of two cows.) Bribe it with bread: it eats the bread and stays.
3. Ask Gaffer Bly, Old Pike and Wren about geese. Each gives one true fact: geese follow the biggest goose; geese do not run, they are chased; geese are vain.
4. Make a goose costume: 15 feathers and a ball of wool. Wear it. Lead the goose from the farm to Willow Pond.

**Puzzle.** Walk, do not run. If run is on, or you get more than 4 tiles ahead, the goose stops and goes home. 38 tiles.

**Twist.** At the pond it looks at the water, looks at you, and follows you back. It has decided it works at the farm now.

> **Tansy:** It's not an ordinary goose. It has a look.  
> **You:** What sort of look?  
> **Tansy:** Management.  

**Reward.** 400 Farming, 200 Hunter XP; Goose costume (keep it). Crops at Millbrook can no longer die: the goose sees to it. Beehives open at Farming 20.

**Opens:** `beehives`, `goose_guard`

#### The Low Road
*Easy, 1 point. Id `low_road`, wave 1, size M.*

**Starts:** Warden Tobin. **Needs:** 2 quest points.

1. South of the docks a causeway runs to the mainland. It floods. Tobin wants to know why the warden at the far end has stopped writing.
2. Learn the tide from Old Pike: "First bell, wet boots. Second bell, dry road. Third bell, run."
3. Cross. The road is 56 tiles long and dry for 25 seconds in every 75. A bell post at each end and one in the middle tell you how long is left when you ring them. If you are caught you are washed back and lose a little pride and 3 Hitpoints.
4. Half way there is a rock with a chair on it. In the chair is Warden Hale. He has been waiting to be relieved since spring.
5. At the north gate of Tallowgate every visitor must bring one candle. Make one (tallow and thread, Crafting 5) or buy one from a boy who is charging forty coins and knows it.

**Puzzle.** Timing. Running takes 17 seconds, so a runner can cross in one go. Walking takes 34, so a walker has to sit out one tide on the rock in the middle, which is where Hale is. After the quest the road stays open.

**Twist.** Hale was not forgotten by accident. The relief order is on Tobin's desk, under a sandwich.

**Choice.** Tell Hale the truth, or cover for Tobin. Hale is colder or warmer to you from then on, and Tobin owes you a favour in Final Demand.

> **Hale:** Are you the relief?  
> **You:** I'm just passing.  
> **Hale:** Everyone's just passing. That's what a road is.  

**Reward.** 500 Agility, 300 Crafting XP. Opens the mainland. After the quest the carrier's cart runs between Hearthmoor and Tallowgate for 25 coins.

**Opens:** `road_tallowgate`, `carrier_cart`

#### A Door in a Field
*Medium, 2 points. Id `door`, wave 1, size M.*

**Starts:** Knock on the lone door by Willow Pond. **Needs:** A Stick with Notches; Magic 15.

1. Knock. Something knocks back.
2. Maelis is delighted. Her grandmother used the Old Doors to avoid her grandfather. Each Door answers to its own four knocks, short or long.
3. Find the four rules for this one: scratched on the frame (clean it with a bucket of water), on the smallest headstone in the Ashfields, on the back of a painting in the museum, and on Maelis's own cupboard.
4. Oil the hinges with a pat of tallow. Knock.

**Puzzle.** Rules: it ends the way it starts; never two shorts together; more longs than shorts; the second knock is the shy one. Only answer: long, short, long, long.

**Twist.** The first time it opens on Maelis's broom cupboard. The voice behind the Doors is called the Doorkeeper. It has been alone for some time and would like to know if hats are still worn.

> **Doorkeeper:** Who is it?  
> **You:** You don't know me.  
> **Doorkeeper:** Lovely. I'm tired of the ones I know.  

**Reward.** 1,500 Magic, 800 Crafting XP. Fast travel. There are 13 Doors (one per region, four on the islands). You must find each one and learn its knock, scratched somewhere in that region, before you can use it. Three uses are free each day, then 60 coins.

**Opens:** `old_doors`

#### The One That Got Away
*Medium, 2 points. Id `pike`, wave 2, size M.*

**Starts:** Old Pike. **Needs:** Fishing 35, Fletching 15.

1. Old Pike has been after the same fish for forty years. He calls it the Duke of Saltwhistle.
2. Make the lure. Three people have nearly caught the Duke, and each knows one part of it.
3. Row out and hook him. Keep the line tension between the two marks for 45 seconds: pull when he swims towards you, let go when he turns.
4. Look at what is round his fin.

**Puzzle.** The lure: Merrin says "something that shines, but not gold, he's not a snob" (silver bar), Teva or Gaffer Bly says "a feather off a bird that can stand still" (heron, from a reed heron), Marla says "he's got a sweet tooth" (honey or a strawberry).

**Twist.** It is Pike's wedding ring. He threw it in after a row about gravy, thirty-nine years ago. His wife lives upstairs over the tackle shop. She has been there the whole time. "He never asked."

**Choice.** Keep the Duke (he goes on your wall) or let him go (he turns up again in deep water, and tips his hat).

> **Old Pike:** He's got a face like a tax man.  
> **You:** You've seen his face?  
> **Old Pike:** He waited for me to see it.  

**Reward.** 4,000 Fishing, 1,500 Fletching XP. 

**Opens:** `trawling`, `record_catches`

#### Good Bones
*Medium, 2 points. Id `bones`, wave 2, size M.*

**Starts:** Sleep in your own bed once. **Needs:** Construction 30; the house.

1. Your house has a ghost. Miss Adelaide Finch built it and never finished it. She has opinions about your shelving.
2. Job one: level the shelf in the parlour. Job two: find the stair she boarded up. Job three: hang the portrait straight.

**Puzzle.** The shelf is 4 thumbs low on one side. Wedges come in 1, 2, 5 and 8. Use one under each side: 5 and 1. The hidden stair is behind the only bookcase that has never needed dusting.

**Twist.** You offer to help her move on. She is not interested. She wants a lodger who can hold a hammer.

> **Miss Finch:** Who put this up?  
> **You:** I did.  
> **Miss Finch:** With what? A grudge?  

**Reward.** 3,500 Construction XP. Opens the upstairs: trophy hall, attic and guest room. Miss Finch tells you the cheapest thing you can build next.

**Opens:** `house_upstairs`, `finch_adviser`

#### Do Not Open the Cupboard
*Medium, 2 points. Id `cupboard`, wave 2, size M.*

**Starts:** Maelis's cupboard, which has a note on it. **Needs:** Runecraft 15, Magic 20.

1. The only option is "Open the cupboard". You open the cupboard.
2. Inside is a round room with nine doors, one for each rune altar, all of them open and all of them leaking.
3. Small paper imps (level 12) are carrying things out. Close the doors in the right order.

**Puzzle.** A door only shuts while the thing that beats it is still loose. The note on the inside reads: "Water puts out fire. Earth soaks up water. Nature eats earth. Chaos upsets nature. Law settles chaos. The mind gets round the law. Death empties the mind. And it all ends in air." Order: fire, water, earth, nature, chaos, law, mind, death, air.

**Twist.** Maelis put the note there on purpose. She has been trying to find an assistant who does not follow instructions.

> **Maelis:** It said do not open the cupboard.  
> **You:** It did.  
> **Maelis:** Good. You start on Monday.  

**Reward.** 2,500 Runecraft, 1,200 Magic XP. The cupboard becomes a short cut to any rune altar you have the level for. The imps still throw paper at you.

**Opens:** `cupboard`

#### Rhea's Last Contract
*Hard, 3 points. Id `rhea`, wave 3, size M.*

**Starts:** Captain Rhea. **Needs:** Duchess and the Shinies; Slayer 35; combat 55.

1. Rhea has hunted one creature all her life: the Beast of Greyoak. Her knee has gone. It is your job now.
2. Follow the tracks: Greyoak, the ogre hills, the Ashfields, back to Greyoak. At each stop inspect the ground.
3. Set the right bait and wait up a tree.
4. The Beast comes. It is three metres tall. It is a chicken.

**Puzzle.** Each track gives one fact: it scratches backwards, it is up before the sun, it left a loaf and ate the seeds off the crust. The bait is wheat, laid at dawn (the first two minutes after you use the bedroll).

**Twist.** It is Sergeant Peck. She ate something at Cinder Isle and never stopped growing. Rhea has been hunting her best friend for twenty years and never got close enough to know.

**Choice.** Rhea cannot do it. Lead Peck to the ogre hills, where there is room, or to Millbrook, where there is a goose.

> **Captain Rhea:** Is it dead?  
> **You:** She outranks me.  
> **Captain Rhea:** ...Peck?  

**Reward.** 7,000 Slayer, 3,000 Hunter XP. Rhea's helm: +15% accuracy and damage against your current assignment (Crafting 55 to assemble). Boss assignments and two block slots.

**Opens:** `rhea_helm`, `boss_tasks`, `slayer_blocks`

#### Final Demand
*Expert, 4 points. Id `demand`, wave 3, size M.*

**Starts:** The Reeve's Hall. The door is open. **Needs:** The Lady Who Looked, Peace and Quiet, A Watched Kettle, Old Maud, Second-Class Post, The Last Straw; 55 quest points; combat 80.

1. Everybody in Hearthmoor wakes up with a ticket pinned to them. Marla is LOT 4: BAKER, ONE, WITH OVENS.
2. Talk to the Reeve. Face to face, for the first time. He is forty, and he has not slept.
3. In the hungry year, when he was nineteen, he asked for one good harvest. He signed with the only thing he had authority over. The debt is due tonight.
4. Hold the town until dawn: three gates, three waves of bailiffs, and everyone you have ever helped.
5. At dawn Mr. Quill hands you a sheet of paper by accident. It is page seven.

**Puzzle.** Place friends at three gates, two each. The north gate needs strong, the farm gate loud, the docks fast. Always there: Sigrun and Gerda (strong), Snib with Grubble and Tam Founder (loud), Hale and Crispin Dole (fast). Friends from side quests count double: Grumbold and Bess (strong), His Excellency and Brother Lorn (loud), Red Nan or Colm and Sergeant Peck (fast). Each point at a gate means one bailiff fewer for you to fight there.

**Twist.** He ate the whole cake himself because he thought it was his last one. He has done that every year for twenty-one years.

> **The Reeve:** I never came out because I couldn't look at them.  
> **You:** You got them through the winter.  
> **The Reeve:** I got them a year. I sold the rest.  

**Reward.** 25,000 Hitpoints, 15,000 Defence, 10,000 Cooking XP; Page seven, tally half (the Reeve). Opens the way through the Forfeit to the Counting House. The square gets a statue of whoever held the gate you were not at.

**Opens:** `counting_house`, `town_statue`

#### A Letter, Late
*Easy, 1 point. Id `letter`, wave 3, size S.*

**Starts:** Mr. Quill, on his bench. His watch is running. **Needs:** Settling Up.

1. He asked the Tallyman for one more hour, to finish a letter. It has been a very long hour. Now it is nearly up, and he still does not have the last line.
2. He wrote it to a baker called Edda. He never posted it. He would like to know if she waited.
3. Look at Marla's recipe card again. You have had it since your first ten minutes.

**Puzzle.** Read down the first letters of the recipe: In a warm bowl, soften the butter. Whisk in the sugar until it is pale. Add the eggs, one at a time. In goes the flour, slowly. Turn it into a tin. Every oven is different, so sit with it. Do not open the door until it is done.

**Twist.** I WAITED.

> **Mr. Quill:** What does it say?  
> **You:** Read down the side.  
> **Mr. Quill:** ...  
> **Mr. Quill:** Oh.  
> **Mr. Quill:** Well. That's the last line, then.  

**Reward.** 5,000 Cooking XP; A very old letter (goes in the museum). No fight. The bench stays empty, and on the Reeve's birthday somebody leaves a slice of cake on it.

**Opens:** `hearth_cape_step`, `quills_bench`

#### Area tasks: The Vale

Claim from Wilf the clerk.

- **Easy.** Bake a loaf of bread; Take a clay pot from kiln to bank; Lose an argument with a goose; Net ten shrimps at the docks; Talk to Gaffer Bly on two different days; Fill a bucket at the well; Send something through a goblin postbox; Pick five blackberries. *Perk: the fountain refills your run energy three times a day.*
- **Medium.** Grow and eat a plate of your own potatoes; Set light to the Hearthmoor beacon; Catch a rabbit with a ferret; Take honey from your own hive; Finish five odd jobs for people in Hearthmoor; Finish six Slayer assignments for Captain Rhea; Build a cushioned chair and sit in it. *Perk: the carrier's cart and the Hearthmoor Door are free.*
- **Hard.** Catch something for the weights board that beats Old Pike; Finish 20 rounds of Wren's challenge; Go through all nine doors in Maelis's cupboard; Grow a yew at Willow Pond; Mount three trophies in your hall. *Perk: home Teleport takes 2 seconds instead of 6.*
- **Elite.** Serve a Hearth feast at the Sleeping Reeve; Light every beacon in one go; Reach level 90 in any five skills. *Perk: one more vegetable or herb from every patch at Millbrook.*

Notes this pack must send itself: `talk:gaffer`, `open:well`, `open:postbox`, `light:beacon_vale`, `port:oddjob_vale`, `build:chair`, `fish:record`, `shoot:wren`, `open:cupboard_door`, `harvest:yew_tree`, `build:trophy`, `light:beacon_chain`, `open:five_at_90`.

---

### Region 2. Greyoak and Snibtown

*An old forest with a grudge, and a goblin camp with a postal problem.*

- **Levels:** skills 5-45, combat 5-45
- **Size:** today: x 10-46, z 14-90
- **Town or camp:** Snibtown, the goblin camp. After Second-Class Post the goblins stop attacking, a sorting shed and a market stall go up, and every tent gets a letterbox.
- **Landmark:** The Elder Hollow: a dead elder tree wide enough to walk inside, with a stair going down.
- **Dungeon:** The Rootcellar, under the Elder Hollow: three rings of tunnel, web walls you burn through, lantern needed.
- **Old Door:** Grown into the trunk of the oldest yew, about (13,72).
- **Reason to come back:** Elder trees, magpie nests, charcoal kilns, spidersilk for high-level bowstrings, and a goblin market that sells one odd thing a day.
- **Music:** Greyoak (reuse wilds), Snib's March, Under the Roots

**People** (ids and colours are in the rows file)

| Who | What they are | How they sound |
|---|---|---|
| Big Snib | goblin chief. Wears a mailbag as a hat | "We is not thieves. We is collectors." |
| Grubble | goblin postmaster. Sorts by smell | "This one is bills. Bills smell sad." |
| Nettie Thorn | charcoal burner | "If it's not smoking, it's sulking." |
| Old Wendel | forester. Talks to trees, mostly to complain | "That one drops branches on purpose." |
| Pim Wendel | his brother, in the Rootcellar, knitting | "She was a very good listener." |

**What you can gather or make**

| What | Level | Where |
|---|---|---|
| Oak, willow, maple, yew, elder | Woodcutting 15 to 75 | exists |
| Maple sap | Woodcutting 45, bucket | the four maples. The examine text finally comes true |
| Hollow stumps with nests | Woodcutting 1+, chance while chopping | whole forest |
| Charcoal kilns | Firemaking 22 | Nettie's clearing, about (24,70) |
| Ring mushrooms | pick, one ring moves each day | west side |
| Fox trails | Hunter 17, tracking | south half |

**Monsters.** New: Spiderling (3), Wild boar (14), Goblin shaman (17), Black bear (19), Weaver (27), Wrapped husk (34), The Broodmother (48). Already here: goblin, spider, goblin brute.

#### Quests that start here

#### Second-Class Post
*Easy, 1 point. Id `post`, wave 1, size M.*

**Starts:** Any banker in Hearthmoor. **Needs:** The Lost Ledger.

1. Nobody has had a letter for a month. The goblins have the mailbags.
2. Big Snib explains. Goblins never get post. So they took everybody else's.
3. Grubble has six letters he cannot read. Work out who each one is for.
4. Deliver them. Then ask three people in town to write to the goblins: Marla sends a recipe, Father Aldous sends a blessing, and Captain Rhea sends a threat. The goblins frame the threat.

**Puzzle.** The six addresses are the examine text of six people you already know: "To the man with salt in his beard" (Old Pike), "To her who smells of cinnamon" (Marla), "To the one with all ten fingers" (Bram), "To the lady who never misses" (Wren), "To the one who is always stretching" (Fenn), "To whoever has fought everything twice" (Captain Rhea).

**Twist.** A seventh letter has a black seal and perfect handwriting. It is for the Reeve. It says: FINAL REMINDER (FIRST).

**Choice.** Open the Reeve's letter, or deliver it sealed.

> **Big Snib:** We steal post because nobody sends us none. It is a protest.  
> **You:** Did you try writing to someone?  
> **Big Snib:** ...  
> **Big Snib:** GRUBBLE. GET THE PEN.  

**Reward.** 200 Magic, 300 Thieving XP. Twelve goblin postboxes appear across the world. Put items in and they go to your bank: 28 items for 50 coins. Goblins at Snibtown stop attacking you. The market sells one odd item a day.

**Opens:** `goblin_post`, `goblin_market`, `goblins_calm`

#### Smoke Without Fire
*Easy, 1 point. Id `charcoal`, wave 2, size S.*

**Starts:** Nettie Thorn, in Greyoak. **Needs:** Firemaking 15, Woodcutting 15.

1. Somebody is lighting fires in Nettie's wood. They give smoke but no heat. She takes this personally.
2. Follow the blue smoke to three cold camps. Something small and bright leaves each one as you arrive.
3. Nettie teaches you to build a kiln: 8 oak logs, stacked, covered with turf. Keep it between too cool and too hot for 60 seconds: add a log to heat it, add turf to cool it.
4. Leave the kiln glowing at night and see who comes to get warm.

**Puzzle.** The heat gauge drifts down 1 a tick. A log is +12, turf is -9. Stay between 40 and 70. (The same gauge comes back, bigger, at the Great Kettle.)

**Twist.** It is a marsh light, a long way from home. Its fires are cold because it is trying to signal, not to burn. It gets into your lantern and stays there.

> **Nettie:** Smoke with no fire. That's just showing off.  
> **Marsh light:** (It dims, politely.)  

**Reward.** 1,200 Firemaking, 600 Woodcutting XP; Lantern. Charcoal: 2 logs of any kind make 2 charcoal, which replaces coal in smelting. The lantern lights dark places.

**Opens:** `kilns`, `lantern`

#### What the Spiders Kept
*Medium, 2 points. Id `spiders`, wave 2, size M.*

**Starts:** Old Wendel, by the Elder Hollow. **Needs:** Smoke Without Fire; Woodcutting 25; combat 30.

1. Forty years ago Wendel's brother Pim went down the Hollow to fetch firewood. Wendel has started to worry.
2. Go down with a lantern. Burn through three web walls with a lit candle.
3. Cut down the five wrapped bundles. Three are husks and are cross about it. One is a travelling insurance salesman, alive, who offers you a policy. One is Pim's boot.
4. Cross the great web without waking her. Then wake her.

**Puzzle.** The great web is 5 strands wide and 7 long. The safe strands tremble once, in order, when you arrive. Step on the wrong one and spiderlings come. She trembles them again each time.

**Twist.** Pim is fine. He lives in the back, knitting with spidersilk. "She was a very good listener."

**Choice.** Bring Pim home, or leave him and he opens a silk shop at the bottom of the stairs.

> **Pim:** Is it still raining?  
> **You:** That was forty years ago.  
> **Pim:** So it might have stopped.  

**Reward.** 2,500 Woodcutting, 2,500 Defence XP. Opens the Rootcellar and the Broodmother. Spidersilk replaces flax for high-level bowstrings and is needed for eelskin and wickwright gear.

**Opens:** `rootcellar`, `spidersilk`

#### Area tasks: Greyoak and Snibtown

Claim from Nettie Thorn.

- **Easy.** Chop 25 oak logs in Greyoak; Shake down a magpie nest; Buy something at the goblin market; Chase off five boars; Render a lump of fat into tallow; Follow a fox trail to the end. *Perk: goblin postboxes cost half.*
- **Medium.** Burn 40 charcoal in a kiln; Tap a maple and boil the syrup; Cut down 20 wrapped bundles; Beat the Broodmother; String a bow with spidersilk; Find the ring of mushrooms on three days. *Perk: nests fall a tenth more often.*
- **Hard.** Chop 100 yew logs; Beat the Broodmother without being poisoned; Win a game of dice with Big Snib; Set five traps at once in Greyoak; Get a letter from a goblin framed in your parlour. *Perk: elder trees grow back in half the time.*
- **Elite.** Chop 60 elder logs without leaving the forest; Beat the Broodmother in under 40 seconds; Own all three spider trophies. *Perk: the goblin market has two odd things a day.*

Notes this pack must send itself: `hunt:fox`, `search:bundle`, `kill:broodmother_clean`, `talk:snib_dice`, `build:goblin_letter`, `kill:broodmother_fast`, `build:trophy_spider`.

---

### Region 3. The East Bank (Ironback, the Ogre Hills, Bandit Hollow)

*Honest work, and people who avoid it.*

- **Levels:** skills 10-55, combat 15-55
- **Size:** today: x 90-118, z 12-104
- **Town or camp:** The pithead camp at Ironback: bunkhouse, Tilda's office, a tea hut. Take the cobalt and gem rocks off the surface and put them underground, so the mine has somewhere to go.
- **Landmark:** The Ironback pithead: a timber winding tower you can see from the bridge.
- **Dungeon:** Ironback Deep: three levels joined by a lift. Dark, so bring a lantern. Level 3 floods and drains every ten minutes.
- **Old Door:** Behind the bandits' washing line, about (110,98).
- **Reason to come back:** Three levels of mine under the open one, the vault, Fenn's ribbons, and an ogre who reviews everything you cook.
- **Music:** Ironback Hammers, Hollow Laughter

**People** (ids and colours are in the rows file)

| Who | What they are | How they sound |
|---|---|---|
| Foreman Tilda Crake | runs the mine | "Nobody has died this week. Don't spoil it." |
| Red Nan | bandit chief | "It's not stealing if they weren't using it properly." |
| Quiet Colm | a bandit who would like to stop | "I came for the hats." |
| Grumbold | ogre and critic. Carves reviews on rocks | "TOO SMALL. TWO STAR." |
| Ma Pickett | sells pies at Fenn's Course | "Meat pie. Don't ask which." |

**What you can gather or make**

| What | Level | Where |
|---|---|---|
| Copper, tin, iron, coal, silver, gold | Mining 1 to 40 | surface and Deep 1 |
| Limestone | Mining 12 | new face, south of the mine |
| Cobalt, gem rocks, fine essence | Mining 40 to 55 | Deep 2 |
| Verdite, amber | Mining 34, 70 | Deep 3 |
| Badgers, azurewings | Hunter | exists |

**Monsters.** New: Pit mole (16), Cutthroat (24), Rock biter (31), Red Nan (54). Already here: bandit, ogre.

#### Quests that start here

#### The Canary Club
*Easy, 1 point. Id `canary`, wave 1, size M.*

**Starts:** Foreman Tilda Crake, at the pithead. **Needs:** Mining 10.

1. Three miners went down the new shaft and did not come up. The canary came back alone and will not discuss it.
2. Mend the lift: 2 planks, 10 nails, a hammer.
3. Carry the canary. At each of three forks it sings if the air is good and goes quiet if it is not. The wrong tunnel costs 2 Hitpoints a tick.
4. Find the miners. They are playing cards. They have formed a club.

**Puzzle.** At the third fork the canary sings at both tunnels, because there is another canary down one of them. Look at your candle instead: it burns low in bad air.

**Twist.** They are not lost. They are on strike. Tilda replaced the tea with "hot water, brown".

**Choice.** Fetch real tea, or read them Tilda's letter (she sacks them and they start a rival tea stall).

> **Miner:** We've got rules, minutes and a treasurer.  
> **You:** What do you want?  
> **Miner:** Tea.  
> **Miner:** And a second canary. For company.  

**Reward.** 600 Mining, 300 Construction XP. Opens Ironback Deep, levels 1 and 2. Level 3 opens at Mining 60.

**Opens:** `ironback_deep`

#### Honour Among Thieves, Mostly
*Medium, 2 points. Id `honour`, wave 2, size M.*

**Starts:** Quiet Colm, behind a tent in Bandit Hollow. **Needs:** Thieving 25; combat 25.

1. Colm wants to leave the gang, with his share. His share is in Red Nan's vault.
2. Get a bandit's coif (any cutthroat drops one). While you wear it they take you for new staff.
3. The vault has a three-number lock. Four people have tried it before and scratched their guesses on the door.
4. Open it.

**Puzzle.** Scratched on the door: 504 (one number right, wrong place), 741 (three right, all in the wrong place), 360 (nothing right), 651 (one right, wrong place). The only answer is 417.

**Twist.** The vault is empty except for a neat pile of receipts. "Received with thanks." The signature is a row of notches.

**Choice.** Side with Colm: fight Nan, and Colm opens a locksmith's in Tallowgate. Side with Nan: no fight, and Colm is made camp cook, which is worse for everyone.

> **Red Nan:** Four hundred thousand coins. He even left the box tidy.  
> **You:** Who did?  
> **Red Nan:** I don't know. He was very polite about it.  

**Reward.** 3,000 Thieving, 1,500 Attack XP. The vault becomes a solo heist you can repeat (Thieving 38 to 85). Red Nan can be fought again with a vault token.

**Opens:** `vault_heist`, `bandits_calm`

#### Dinner for One Ogre
*Medium, 2 points. Id `ogre`, wave 2, size S.*

**Starts:** Read any of the carved rocks in the ogre hills. **Needs:** Cooking 30.

1. The rocks say things like TRAVELLER. STRINGY. ONE STAR. Grumbold is a critic. He eats people because nobody has offered him anything better.
2. Offer him dinner. He wants three courses and will only describe them.
3. Bring five of each. Then lay the table, light a candle, and serve.

**Puzzle.** First: "It was never born, but it wears a coat." (baked potato) Second: "A king with his bones on the outside." (lobster) Third: "Round, with a fire on top. It was for somebody else." (cake)

**Twist.** He eats it all, carves nothing, and does not leave. He was not hungry. He does not like eating alone.

> **Grumbold:** FOOD WAS GOOD.  
> **You:** How many stars?  
> **Grumbold:** SIT DOWN. THEN STARS.  

**Reward.** 3,500 Cooking, 1,500 Strength XP. Ogres let you through, so the short path from Ironback to Bandit Hollow opens. Grumbold's pot cooks five of a food at once. He carves a star rating for every new dish you bring him: a cooking log you can walk round.

**Opens:** `ogres_calm`, `grumbolds_pot`, `star_ratings`

#### Area tasks: The East Bank

Claim from Tilda Crake.

- **Easy.** Mine 25 iron ore; Ride the lift; Run three laps of Fenn's Course; Eat one of Ma Pickett's pies and ask what is in it; Turn limestone into a brick; Pick a cutthroat's pocket. *Perk: Ma Pickett's pies are half price and heal 2 more.*
- **Medium.** Get out of Nan's vault with the second room's bag; Serve Grumbold four new dishes; Mine 60 coal without a trip to the bank; Beat Red Nan; Smelt a cobalt bar at the pithead; Shove the boulder off the old path (Strength 38). *Perk: one rock in ten at Ironback gives a second ore.*
- **Hard.** Empty all four rooms of the vault in one go; Win the tug of war; Mine 30 verdite in Deep 3; Buy the whole runner's set; Beat Red Nan with a frying pan. *Perk: the coal sack holds 36.*
- **Elite.** Chip the last layer off a thunderstone; Get five stars from Grumbold for a dish he has never had; Run Fenn's Course ten times without a fall. *Perk: deep 3 stays dry for you.*

Notes this pack must send itself: `open:lift`, `eat:pie_mystery`, `steal:vault_2`, `cook:grumbold`, `open:boulder_east`, `steal:vault_4`, `open:tug_of_war`, `kill:red_nan_pan`, `mine:thunderstone_core`, `cook:grumbold_five`, `lap:fenn_clean`.

---

### Region 4. The Ashfields and the Hollow Depths

*The dead are not angry. They have been filed incorrectly.*

- **Levels:** skills 20-90, combat 20-95
- **Size:** today: x 30-82, z 2-28 and the dungeon
- **Town or camp:** Mabry's lodge: a warm hut, a kettle, a shelf of spare name plates.
- **Landmark:** The bone gate: two ribs of something enormous, over the path in.
- **Dungeon:** The Hollow Depths (exists) and a second floor, the King's Road: a long processional with side chapels.
- **Old Door:** In the graveyard, among the headstones, with a very small epitaph.
- **Reason to come back:** The Hollow King, drakes, the ossuary (best Prayer training outside your house) and the King's Road for Slayer tasks.
- **Music:** The Ashfields, Down Below (exists), The King's Road

**People** (ids and colours are in the rows file)

| Who | What they are | How they sound |
|---|---|---|
| Sexton Mabry | gravekeeper | "They stay down if you're polite." |
| Brother Lorn | an acolyte having second thoughts | "It was mostly the robes, if I'm honest." |
| Osmund | the Hollow King, once | "I paid. Tell him I paid." |

**What you can gather or make**

| What | Level | Where |
|---|---|---|
| Death and chaos altars | Runecraft 35, 65 | exists |
| Coal, cobalt, verdite, sunsteel | Mining 30 to 85 | dungeon, exists |
| Cave mushrooms | pick | dungeon |
| Duskwings | Hunter 45 | exists |

**Monsters.** New: Ghoul (29), Bone hound (44), Hollow guard (64). Already here: wolf, skeleton, spider, crawler, acolyte, shade, golem, drake.

#### Quests that start here

#### Rest in Pieces
*Medium, 2 points. Id `rest`, wave 2, size S.*

**Starts:** Sexton Mabry. **Needs:** Prayer 15; combat 20.

1. The skeletons get up because they are in the wrong graves. In some cases they are in several.
2. Collect four sets of remains. Each drops from skeletons and has one odd feature.
3. Match them to the four empty graves and bury them. Say a few words: kind, true or brief.

**Puzzle.** "Hamish Low, who never met a door he could fit under" (very long leg bones). "Nell Tanner, 94, and all her own teeth" (a full set of teeth). "Corporal Finch, left-handed to the last" (a worn left hand). "Tom Dray. It was a good horse." (a hoof-shaped dent).

**Twist.** A fifth coffin has nobody in it. Inside is half a tally stick with a date: twenty-one years ago, Hearthmoor.

> **Mabry:** They're not angry, you know. They've been misfiled.  
> **You:** By whom?  
> **Mabry:** I inherited the filing.  

**Reward.** 3,000 Prayer XP. The ossuary: bones laid there give 3 times the XP of burying them, but it stands among level 22 to 48 dead. Also the prayer Steady Hand (level 46): halves failed pickpockets, burnt food and spoiled bars.

**Opens:** `ossuary`, `prayer_steady_hand`

#### The Hollow King
*Hard, 3 points. Id `king`, wave 1, size S.*

**Starts:** Father Aldous (exists). **Needs:** A Cake for the Reeve, The Lost Ledger; 8 quest points.

1. As today: Father Aldous, then Maelis and 5 grave dust for the key.
2. New: the key needs a handle. Bring Maelis a silver bar, or make it yourself at Smithing 20.
3. New: past the crypt door are four tombs. Only one is his. The wrong one holds two skeletons who were asleep.
4. As today: beat him. New: at a third of his health he stops fighting and speaks. Then he goes on.
5. Take the crown to Father Aldous.

**Puzzle.** North stone: "He is in the east tomb or the south." East: "He is not here." South: "He is in the west tomb." West: "He is not in the north tomb." The mason was paid for one true line, and only one is true. He is in the north tomb.

**Twist.** He is not a monster who wanted power. He is a man who signed something.

> **The Hollow King:** I paid. I paid. Tell him I paid.  
> **You:** Tell who?  
> **The Hollow King:** (He raises the sword as if somebody else had asked him to.)  

**Reward.** 3,000 Hitpoints, 3,000 Prayer XP; 5,000 coins; Champion's cape, tally half (Osmund). Recommended combat 50, with food. Today it can be started with two quest points; asking for 8 makes it the first real summit. Saves that have already started it keep going.

**Opens:** `crypt`, `hollow_king_rematch`

#### Brother Lorn Changes His Mind
*Hard, 3 points. Id `lorn`, wave 3, size M.*

**Starts:** A note dropped by a Hollow acolyte. **Needs:** The Hollow King; Prayer 35; combat 50.

1. The note says: HELP. ALSO DO YOU HAVE ANY SOCKS. It is from an acolyte who wants to leave.
2. Get into the lower crypt in borrowed robes. Listen to the evening service and learn the answers.
3. Take your place in the ritual and get the answers right. Then swap the last two candles and stand well back.
4. Fight the choir: two acolytes and a Hollow guard.

**Puzzle.** The leader says a line and you choose the reply. The replies are always the last two words of the line, backwards: "The king sleeps deep" gives "deep sleeps". Four lines, no mistakes.

**Twist.** The acolytes were not trying to wake the king. They were keeping him asleep. "So somebody woke him?" "Somebody did." "...Right."

> **Brother Lorn:** I joined for the singing.  
> **You:** And now?  
> **Brother Lorn:** It's the one song.  

**Reward.** 8,000 Prayer, 3,000 Herblore XP. Opens the King's Road under the crypt (Hollow guards, bone hounds). Prayer Second Wind (level 52): heals 25% of your Hitpoints if you drop under a tenth, once every ten minutes.

**Opens:** `kings_road`, `ashfields_teleport`, `prayer_second_wind`

#### Area tasks: The Ashfields

Claim from Sexton Mabry.

- **Easy.** Bury 20 bones in the Ashfields; Lay 10 skeletons to rest; Catch a duskwing; Light a votive candle; Go down into the Hollow Depths; Make tea at Mabry's. *Perk: bones you make walk into your bag by themselves.*
- **Medium.** Give three stones their names back; Craft 100 death or chaos runes; Kill 40 crawlers or shades; Beat the Hollow King; Pick the lock on the old chest five times. *Perk: the ossuary pays 3.25 times.*
- **Hard.** Beat the Hollow King ten times; Bring 50 big bones to the ossuary; Take down three drakes in one trip; Clear the King's Road from end to end; Kill a Hollow guard with magic. *Perk: the ordinary dead leave you alone.*
- **Elite.** Beat the Hollow King using only bronze; Name every grave in the yard; Wield the Kingsblade in front of him. *Perk: The King's rare drops are a tenth less rare.*

Notes this pack must send itself: `open:mabry_kettle`, `search:grave_name`, `open:old_chest`, `open:kings_road_end`, `kill:hollow_guard_magic`, `kill:hollow_king_bronze`.

---

### Region 5. The Four Seas (Gull Rock, Coconut Key, Frostholm, Cinder Isle)

*Four islands, each run by one person who came for a rest.*

- **Levels:** skills 10-90, combat 5-110
- **Size:** today: x 128-250. Each island grows from about 600 tiles to about 2,000
- **Town or camp:** Frostholm village (thaws after Peace and Quiet: hall, smokehouse, three houses), Teva's beach, the Smugglers' Cove, Old Cole's one chair.
- **Landmark:** The Gull Rock lighthouse, which you can climb.
- **Dungeon:** The Undertow (Gull Rock), the Cove, the Quiet Hall (Frostholm), the lava tubes (Cinder).
- **Old Door:** Four Doors, one on each island. The Frostholm one is snowed in.
- **Reason to come back:** Best fish, best fur, smugglers' prices, two bosses, and the only place that is actually cold.
- **Music:** At Sea (exists), Gull Rock, Peace and Quiet, Ember and Ash

**People** (ids and colours are in the rows file)

| Who | What they are | How they sound |
|---|---|---|
| Brannick | lighthouse keeper, exists | "The light's fine. It's the gull." |
| Teva | exists | "They took my goat. For customs duty." |
| One-Boot Bess | smuggler captain. Throws boots. Ran out | "Don't look at it." |
| Sigrun | exists | "Laugh quietly." |
| Jarl Hroald | asked for a bit of peace and quiet, 140 years ago | "...finally." |
| Old Cole | exists | "It only knows the one tune." |

**What you can gather or make**

| What | Level | Where |
|---|---|---|
| Salt pans | Mining 26 | Coconut Key |
| Squid | Fishing 52, at the lighthouse foot | Gull Rock |
| Sturgeon | Fishing 66 | Frostholm |
| Moonfish | Fishing 88 | Cinder Sea, from a boat |
| Cobalt, coal, verdite, sunsteel | Mining | exists |
| Snow pine | Woodcutting 45 | exists |

**Monsters.** New: Hungry gull (6), Reef crab (28), One-Boot Bess (68), Rimeling (57), Snow ogre (61), Ember hound (66), Jarl Hroald (114), The Ember Matriarch (134). Already here: smuggler, frost wolf.

#### Quests that start here

#### Keeping the Light
*Easy, 1 point. Id `light`, wave 2, size M.*

**Starts:** Brannick, at Gull Rock. **Needs:** Sailing 5, Crafting 12.

1. The lighthouse goes out every night at about the same time. Boats notice this at about the same time.
2. Climb the tower. The lens is cracked. Make a new one: a bucket of sand and a clump of kelp ash make molten glass in a furnace; blow it into a lens.
3. Stay the night and see who puts the lamp out.
4. Fix that too.

**Puzzle.** Watch the lamp for one minute without moving. If you move, the culprit flies off and you start again.

**Twist.** It is a gull called Admiral. It is not sabotage. The wicks are tallow, and he is having his supper. Bring a beeswax candle: he hates those.

> **Brannick:** The light's fine. It's the gull.  
> **You:** Can't you shut the window?  
> **Brannick:** He's got a key.  

**Reward.** 1,000 Crafting, 700 Sailing XP. Glassblowing at any furnace: vials, jars, lantern glass, lenses. Sea recall: once clear of port you can have the light bring you home to the last port for free. The Undertow cave opens under the tower.

**Opens:** `glassblowing`, `sea_recall`, `undertow`

#### Fair Trade
*Medium, 2 points. Id `trade`, wave 2, size M.*

**Starts:** Teva, at Coconut Key. **Needs:** Keeping the Light; Sailing 15.

1. Smugglers have taken Teva's goat as customs duty. They will give it back in exchange for something of equal value, and they are the ones who decide.
2. Follow the chain. The lookout wants a rope. Brannick will swap a rope for a coconut. The cook wants a badger fur for his chair. The mate wants a love letter written (Grubble will do it). Captain Bess wants her other boot.
3. Find the boot. It has been in Old Pike's shop window for years, with a label.

**Puzzle.** The boot's label says "Caught 40 fathoms down. Put up quite a fight. NOT FOR SALE." Pike will part with it for a raw shark, or for nothing if you have finished The One That Got Away.

**Twist.** The goat does not want to go home. It has been promoted.

**Choice.** Hand over the boot (she becomes a contact, and gives a better price) or fight her for the goat (boss, level 68).

> **One-Boot Bess:** Don't look at it.  
> **You:** Which one?  
> **One-Boot Bess:** The one that isn't there.  

**Reward.** 3,000 Sailing, 1,500 Thieving XP. The Cove shop sells silk, salt and spice. Contraband runs: double pay for cargo, but customs boats give chase.

**Opens:** `smugglers_cove`, `contraband_runs`

#### Peace and Quiet
*Hard, 3 points. Id `jarl`, wave 3, size M.*

**Starts:** Sigrun, at Frostholm. **Needs:** Old Maud, A Stick with Notches; Sailing 35; combat 65.

1. Frostholm had a village once. It is still there, under the snow. It snows more whenever anyone laughs.
2. Get into the hall: down the chimney (Agility 45) or dig out the door (Mining 50).
3. The Jarl is on his throne, frozen half way through a yawn. Cross the hall without a sound.
4. He wakes anyway. You have brought either a weapon or a book.

**Puzzle.** Walk, do not run. Eleven of the floorboards creak; frost has formed on the ones nobody steps on, so walk where there is no frost. Three creaks and the hall wakes.

**Twist.** He never wanted silence. He wanted his two children to stop arguing. They are the statues by the door, and they are still arguing, at about one word every ten years.

**Choice.** Fight him, or read him "Knots and Snares" with a mug of warm milk until he falls asleep properly. Both finish the quest. The fight stays open either way.

> **Jarl Hroald:** I asked for a bit of peace and quiet.  
> **You:** How is it?  
> **Jarl Hroald:** Loud. You can hear everything.  

**Reward.** 10,000 Defence, 6,000 Agility XP; Tally half (Hroald). Frostholm thaws: three houses, a hall, a smokehouse, a sturgeon pool. Snow ogres come down from the ridge.

**Opens:** `frost_village`, `rime_staff`, `jarl_rematch`

#### Old Cole's Noisy Neighbour
*Hard, 3 points. Id `cole`, wave 3, size M.*

**Starts:** Old Cole, at Cinder Isle. **Needs:** Fair Trade; Sailing 55, Herblore 40; combat 60.

1. The volcano hums. All night. The same tune. Cole would like it to stop, or to learn another one.
2. Drink a cooling draught (Hesper sells one if you cannot brew it) and go down the lava tubes.
3. Cross three lava channels by pushing basalt blocks into them.
4. Find who is humming, and why it is the same tune.

**Puzzle.** The channels are 1, 3 and 2 tiles wide, in that order. The blocks are 1, 2 and 3 long and all start on the first bank. Too short and it sinks, too long and it jams (both come back after 20 seconds). So: push the 1, then the 3, then the 2.

**Twist.** It is a lullaby. The Ember Matriarch is singing to an egg, and the egg is not there. Cole has been using it as a stool.

**Choice.** Give the egg back (the humming changes, and Cole complains about that instead) or sell it to the museum for 50,000 coins (the Matriarch hits 10% harder, for ever).

> **Old Cole:** It only knows the one tune.  
> **You:** What are you sitting on?  
> **Old Cole:** A rock.  
> **You:** It's warm.  
> **Old Cole:** It's a volcano.  

**Reward.** 6,000 Sailing, 6,000 Mining XP. The lava tubes: three sunsteel rocks and ember hounds. The Matriarch can be fought at Slayer 70.

**Opens:** `lava_tubes`, `matriarch`

#### Area tasks: The Four Seas

Claim from Task keeper.

- **Easy.** Sail to Gull Rock; Climb the lighthouse; Blow a glass vial; Shake down five coconuts; Kill 10 reef crabs; Chart five spots. *Perk: your boat is fetched for nothing.*
- **Medium.** Trade Bess her boot, or beat her for the goat; Outrun the customs boat; Win a silver on the Gull Rock Run; Rake 40 salt; Catch three snow lynx; Smoke 20 fish. *Perk: smokehouses never burn a fish.*
- **Hard.** Read the Jarl to sleep, or knock him out; Salvage a royal wreck; Catch 20 sturgeon; Chart every sea; Ride out a sea beast. *Perk: one catch in ten in the isles is two.*
- **Elite.** Beat the Ember Matriarch; Catch a moonfish; Take gold in both races on the same day. *Perk: every sail is a little faster.*

Notes this pack must send itself: `port:contraband`, `cook:smoked`, `sail:beast`, `race:both_gold`.

---

### Region 6. Tallowgate

*The candle city. It never gets dark here, and it never stops smelling of candles.*

**Plan:** `maps/map_tallowgate.png`. **Pictures of the grey box:** `shots/`. **Code:** `build_tallowgate.gd`.

- **Levels:** skills 10-60, combat 7-50
- **Size:** 112 x 96 tiles
- **Town or camp:** A walled city with four gates, a canal with three bridges and about 24 buildings.
- **Landmark:** The Great Candle: fourteen metres tall, in the middle of the square, lit three hundred years ago. It is half gone.
- **Dungeon:** The Underwick: sewers under the whole city with five manholes. Also the quick way to the harbour and the Fen.
- **Old Door:** Painted on a wall in the Snuff. It is a real door. People keep hanging pictures on it.
- **Reason to come back:** Second bank and Exchange, odd jobs, the Pit, the museum that fills with what you find, enchanting, Crumb's kitchen, the night market.
- **Music:** Tallowgate, Chandlers' Row, The Pit, After Dark

**People** (ids and colours are in the rows file)

| Who | What they are | How they sound |
|---|---|---|
| Provost Imelda Crisp | runs the city and the odd-jobs board | "I have eleven minutes. You've used one." |
| Ambrose Thackle | curator of the Museum of Mislaid Things | "Everything here is priceless. Please don't have it valued." |
| Lamplighter Jory | lights 24 lamps on two bad knees | "Up the ladder, down the ladder. That's the whole job." |
| Perpetua Crumb | chef | "Taste it. No. TASTE it." |
| Silk Harriet | head of the thieves, who prefer "the Evening Staff" | "We don't break in. We arrive." |
| Ratcatcher Moll | has stopped catching rats, for diplomatic reasons | "They've got a letterhead." |
| Phineas Loam | enchanter | "It glows now. That's forty coins." |
| Sergeant Bruna Holt | runs the Pit, second Slayer master | "Bleed on the sand, not the steps." |
| Tobias Wick | master chandler | "Tallow for Tuesday, beeswax for best." |
| Hale | the warden at the far end of the Low Road | "Is it spring? Which spring?" |

**What you can gather or make**

| What | Level | Where |
|---|---|---|
| Clay pit and limestone | Mining 1, 12 | outside the West Gate |
| Fruit-tree, bush, hops and allotment patches | Farming | orchard outside the South Gate |
| 24 lamps | Firemaking 20 | the streets |
| Fishing: canal | Fishing 5 to 30 | three spots |
| Wall safes | Thieving 50 | eight houses, after One Careful Owner |

**Monsters.** New: Sewer rat (7), Gutter slime (22), Wick thief (27), Watchman (35), Tallow golem (42), Candle wraith (47), His Excellency (40). Stats are in part 9.6.

#### Quests that start here

#### A Stick with Notches
*Medium, 2 points. Id `notches`, wave 1, size S.*

**Starts:** Use the notched stick on anyone clever, or talk to Ambrose Thackle. **Needs:** The Lost Ledger, The Low Road.

1. It is half of a tally stick. When you borrowed money, the sum was cut across the stick and the stick was split. You kept one half. The lender kept the other.
2. Read the notches and find its name in the museum's drawers.
3. A clerk called Mr. Quill has come to the museum on the same day, about the same stick. He is very sorry to bother you.
4. He asks you to sign the visitors' book.

**Puzzle.** A notch as wide as a palm is 100, a thumb is 20, a finger is 5, a barleycorn is 1. The stick has 3 palms, 2 thumbs, 1 finger and 4 barleycorns: 349. The drawers are labelled 349, 394, 439 and 934.

**Twist.** 349 is not coins. It is years. The name in the drawer is Osmund.

**Choice.** Give him the stick, keep it, or give him a copy (Crafting 15). Sign the book, or draw a chicken in it. He remembers in Settling Up.

> **Mr. Quill:** I only need it for my records.  
> **You:** Whose records?  
> **Mr. Quill:** That is a very good question. Would you sign for it?  

**Reward.** 1,500 Crafting, 1,500 Magic XP. Provost Crisp hears you can read small print and puts you on the odd-jobs board. Odd jobs are the main repeatable task for every skill.

**Opens:** `tallowgate_teleport`, `odd_jobs`

#### The Night Shift
*Easy, 1 point. Id `night`, wave 1, size S.*

**Starts:** Lamplighter Jory. **Needs:** The Low Road; Firemaking 15.

1. Jory lights twenty-four lamps every night on two bad knees. Tonight, you do.
2. Make six candles: tallow and thread.
3. Light the six lamps of Chandlers' Row.
4. Somebody behind you is putting them out. Catch them at it.

**Puzzle.** Lamplighters never walk the same street twice in one night. Six lamps, eight streets: top row A-B-C, bottom row D-E-F, with streets A-B, B-C, D-E, E-F, A-D, B-E, C-F and the alley A-E. Start at A or B, the only corners where three streets meet. One route: A B C F E A D E B.

**Twist.** The culprits are three people in soft shoes practising in the dark. They are very embarrassed. They ask whether you are free on Thursday.

> **Jory:** Never the same street twice. It's bad luck.  
> **You:** Is it?  
> **Jory:** It's bad knees.  

**Reward.** 1,400 Firemaking, 500 Crafting XP. Lamplighting: a round of all 24 lamps, any time. The best Firemaking training from 20 to 60, and it feeds Crafting (candles) and Agility (ladders).

**Opens:** `lamplighting`

#### The Rat Ambassador
*Medium, 2 points. Id `rats`, wave 1, size M.*

**Starts:** Ratcatcher Moll. **Needs:** The Low Road; combat 25.

1. The rats have sent the city a letter. It has a letterhead.
2. Go down into the Underwick, past the slimes, to the court of His Excellency. He is a very large rat in a very small crown.
3. Carry terms between him and the Provost until you find a treaty both will sign. Or tear up the letter.

**Puzzle.** Three points: cheese (none, a wheel a week, all of it), cats (as now, bells on, gone), a seat on the council (none, a chair, a chair and a vote). The Provost: not all the cheese; the cats stay; nobody with a tail gets a vote; cheese or a chair, not both. The rats: the cats cannot go on as they are; we leave with cheese or a chair; no cheese without a chair, because a rat who has only been fed is a pet. Only answer: no cheese, bells on the cats, a chair with no vote.

**Twist.** The rats never wanted the cheese. "We have cheese. We wanted to be asked."

**Choice.** Sign the treaty (sewer rats leave you alone and His Excellency will duel you "for sport") or fight him and take the crown.

> **His Excellency:** You will address me as Your Excellency.  
> **You:** You're a rat.  
> **His Excellency:** And you are standing in a sewer. Shall we begin?  

**Reward.** 1,500 Attack, 1,500 Thieving XP. The Underwick tunnels: quick routes under the city to the harbour, the Fen road and the orchard.

**Opens:** `underwick`, `excellency_rematch`

#### One Careful Owner
*Medium, 2 points. Id `heist`, wave 2, size M.*

**Starts:** Silk Harriet, in the Snuff, after dark. **Needs:** The Night Shift; Thieving 38, Agility 25, Crafting 20.

1. The Evening Staff want the First Candle: three hundred years old, never lit, on the museum's top floor.
2. By day: learn where the two guards walk. Bartram says his round takes twelve breaths. Osgood says eight, easily. Osgood is boasting: it is sixteen. Watch them.
3. By night: get to the top floor without crossing a guard's line of sight, open the case, and swap the candle for one you made yourself.
4. Harriet scratches the First Candle with a thumbnail. She laughs for some time.

**Puzzle.** Guards walk a fixed loop of tiles and see 5 tiles ahead. There are three curtains to stand behind. Being seen sends you back to the door, not to jail.

**Twist.** It is a fake. So is everything else in the museum. Thackle sold the lot years ago to keep the roof on, and he would very much like it back, or at least like something real on the shelves.

**Choice.** Tell the Provost, or keep his secret. Either way he asks you to fill the cases.

> **Thackle:** Please don't tell anyone.  
> **You:** Is any of it real?  
> **Thackle:** The dust.  

**Reward.** 5,000 Thieving, 2,500 Agility XP. The collection log becomes a place: every unique thing you find appears in a case in the museum with your name on the card. The Snuff opens: night market, lockpicks, wall safes.

**Opens:** `the_snuff`, `wall_safes`, `museum_cases`

#### An Evening at Crumb's
*Medium, 2 points. Id `crumb`, wave 2, size M.*

**Starts:** Perpetua Crumb. **Needs:** The Low Road; Cooking 35.

1. The critic is coming tonight. The staff left at lunch.
2. Fetch three things for the signature dish: raw boar from Greyoak, salt, and honey or blackberries.
3. Work the evening: eight orders in two minutes. Each customer describes what they want and the pantry has twelve things in it.
4. Serve the critic.

**Puzzle.** Orders sound like: "Something that used to swim and would rather not talk about it" (any fish), "Whatever is brown and hot" (baked potato), "I am not hungry, I am sad" (cake).

**Twist.** The critic is Grumbold. If you have met him he pretends not to know you, very badly.

> **Crumb:** Table four says it's cold.  
> **You:** It's a salad.  
> **Crumb:** Then warm it up and call it something else.  

**Reward.** 4,000 Cooking XP. Crumb's kitchen: repeatable orders for Cooking XP. Total dishes served (50, 150, 400, 900, 2,000) earn five pairs of oven mitts. The last pair are the best gloves in the game for every combat style.

**Opens:** `crumbs_kitchen`, `oven_mitts`

#### Area tasks: Tallowgate

Claim from Provost Imelda Crisp.

- **Easy.** Bring a candle to the gate; Do three odd jobs; Light the Row without repeating a street; Win your first bout in the Pit; Steal from the fruit stall; Have something enchanted. *Perk: no candle needed at the gate, and the guards say your name.*
- **Medium.** Light all 24 lamps in one round; Serve 50 dishes at Crumb's; Run the rooftops five times; Put ten things in the museum; Duel His Excellency, for sport; Finish three assignments for Sergeant Holt. *Perk: a deposit box in the Underwick.*
- **Hard.** Crack a wall safe on the first try; Reach rank eight in the Pit; Serve 400 dishes at Crumb's; Wear a full set of quiet clothes; Put fifty things in the museum. *Perk: a tenth more seals from odd jobs.*
- **Elite.** Win the Pit; Finish 100 odd jobs; Put 150 things in the museum. *Perk: two more Exchange offers.*

Notes this pack must send itself: `open:candle_gate`, `port:oddjob`, `light:lamp_row`, `kill:pit_1`, `steal:stall_fruit`, `cast:enchant_1`, `light:lamp_round`, `cook:order`, `lap:rooftops`, `open:museum`, `slay:holt`, `steal:safe_clean`, `kill:pit_8`, `kill:pit_10`.

---

### Region 7. The Sallowfen

*A marsh that swallowed a village politely, one house at a time.*

**Plan:** `maps/map_fen.png`. **Pictures of the grey box:** `shots/`. **Code:** `build_fen.gd`.

- **Levels:** skills 20-75, combat 24-75
- **Size:** 96 x 112 tiles
- **Town or camp:** Stiltwick: 14 huts on stilts joined by walkways. A bank chest on a raft. Everything is slightly damp.
- **Landmark:** The drowned abbey: one tower and half a roof, sticking out of black water.
- **Dungeon:** The drowned abbey: nave, crypt, belfry. Walkable for four minutes in every ten, when the water drops.
- **Old Door:** Half sunk in the south pools. You knock on the lintel.
- **Reason to come back:** Herbs, eels, bog oak, bell shards, wisps in jars, and a bell you should not ring.
- **Music:** Fog on the Sallow, Stiltwick, Old Maud

**People** (ids and colours are in the rows file)

| Who | What they are | How they sound |
|---|---|---|
| Granny Sedge | eldest in Stiltwick. Always wet, nobody mentions it | "I did wonder about the damp." |
| Corwin Punt | ferryman. Never more than three words, until he wins his bet | "Mind the gap." |
| Hesper Quag | herb witch. Currently a frog | "Ribbit." |
| Tam Founder | last of the bell-founders. Has never made a bell | "We've got the moulds. We've got the shame." |
| Will | a boy who is not lost | "I'm not lost. I'm not at practice, that's all." |
| Abbess Ysolde | in the bell | "I only asked that we be remembered." |

**What you can gather or make**

| What | Level | Where |
|---|---|---|
| Eel pools | Fishing 46 | six spots |
| Pike water | Fishing 56 | west mere |
| Bog oak | Woodcutting 68 | dug out, then sawn |
| Peat | spade, Mining 20 | north-east cuttings |
| Reeds | pick | everywhere |
| Fen garden: 2 herb patches, cranberry bush | Farming 36, 72 | Hesper's hut, after The Witch Is Not In |
| Wisps in jars | Hunter 52 | at the fog edge |

**Monsters.** New: Bog frog (24), Fen leech (30), Marsh light (38), Drowned villager (45), Fen hag (52), Reed stalker (60), Drowned ringer (70), Old Maud (102). Stats are in part 9.6.

#### Quests that start here

#### Mind the Gap
*Medium, 2 points. Id `gap`, wave 2, size M.*

**Starts:** Corwin Punt, at the end of the boards. **Needs:** The Low Road; Construction 20, Woodcutting 20.

1. The walkway to Stiltwick has gone. It has not broken. It has been borrowed, one plank at a time.
2. Corwin will help. He has never been heard to say more than three words.
3. Bring 12 oak planks and 24 nails. Work out where the ground will hold and lay the path.

**Puzzle.** Six rows of three. "Rushes hold. Cotton drowns. Moss holds, next to rushes." Near bank to far: cotton-moss-rush, rush-cotton-cotton, cotton-moss-rush, cotton-cotton-rush, moss-cotton-rush, rush-rush-cotton. One dry way: middle, left, middle, right, right, middle.

**Twist.** Corwin is not shy. He has a bet with his brother that he could go seven years on three words at a time. It ends tomorrow. After that he does not stop.

> **Corwin:** Mind the gap.  
> **You:** How long have you worked here?  
> **Corwin:** Mind. The. Gap.  

**Reward.** 3,000 Construction XP. Opens the Sallowfen and Stiltwick. Corwin's punts link five landings in the fen.

**Opens:** `stiltwick`, `punts`

#### The Witch Is Not In
*Medium, 2 points. Id `witch`, wave 2, size M.*

**Starts:** The note on Hesper's door. **Needs:** Mind the Gap; Herblore 25, Farming 20.

1. The note says NOT IN. There is a frog on the step in a very small hat.
2. It answers questions: one ribbit for yes, two for no. Find out which three jars it needs.
3. Fetch them, mix them, and serve one drop on a fly.
4. It works on the second try. On the first try, it works on you.

**Puzzle.** Nine jars, one needed of each colour. Red: spider fang, cranberry, brick dust. Green: frog spit, cabbage, mossleaf. White: goose down, flour, wood ash. You may ask six questions, and two settle a colour: "Did it come from something with legs?" and "Would you eat it?" (fang, spit and down: yes, no; cranberry, cabbage and flour: no, yes; brick dust, mossleaf and ash: no, no). Answer: cranberry, mossleaf, goose down.

**Twist.** For sixty seconds you are a frog. It is the only way to get under the hut and fetch her spectacles, which is why she did not warn you.

> **You:** Are you Hesper?  
> **Frog:** Ribbit.  
> **You:** Are you cross?  
> **Frog:** Ribbit ribbit.  
> **Frog:** ...Ribbit.  

**Reward.** 4,500 Herblore, 2,000 Farming XP. Two herb patches and a cranberry bush at her hut, ghostfern seeds, and the recipes for greater potions. As a frog you can also reach the frogs' landing, which matters for one hard treasure scrap.

**Opens:** `fen_garden`, `greater_potions`

#### Will and the Wisp
*Medium, 2 points. Id `wisp`, wave 3, size M.*

**Starts:** Tam Founder, or your own lantern if you light it at night in the fen. **Needs:** Smoke Without Fire, Mind the Gap; Magic 42.

1. A boy called Will has been lost in the fog for four days. The light in your lantern gets excited whenever you say his name.
2. Let it out. Two of its friends join it. Follow them.
3. At each of four forks the three lights disagree.
4. Find Will. He has a tent, a week's biscuits and no intention of being found.

**Puzzle.** Blue is wrong every time. Green is right, wrong, right, wrong. Gold is right three times and wrong at the last fork. A wrong turn brings you back to the start. The trick is that a light that is always wrong is as good as a map: do the opposite of blue.

**Twist.** Will is not lost. He is hiding from bell practice. The one that is lost is the light: it wants to go home, and home is the lamp at the top of the abbey, which has been out for 300 years.

> **Will:** I'm not lost. I'm not at practice, that's all.  
> **You:** Your aunt is worried.  
> **Will:** My aunt is the one with the bell.  

**Reward.** 7,000 Magic, 3,000 Agility XP. Wisps can be caught in jars (Hunter 52). Spells Beckon (pull an item or lever to you) and Rootsnare (hold a monster still). The lantern staff can be made.

**Opens:** `wisp_catching`, `spell_beckon`, `spell_rootsnare`, `lantern_staff`

#### Old Maud
*Hard, 3 points. Id `bell`, wave 2, size M.*

**Starts:** Granny Sedge, in Stiltwick. **Needs:** The Hollow King, Mind the Gap, A Stick with Notches; 20 quest points; combat 50.

1. Every night a bell rings under the water, and somebody in Stiltwick gets out of bed and walks towards it.
2. Stay the night. When it rings your own feet start walking. Stop your ears with beeswax and it lets go.
3. Follow the sleepwalker to the drowned abbey. It can only be reached when the water drops, four minutes in every ten.
4. Read what is left of the abbess's diary: three pages, one on each floor.
5. The bell will only come up for its own wedding peal, rung backwards. Then you have to deal with it.

**Puzzle.** Tam Founder knows the peal from his grandfather, as a rhyme: "Little Ann, then Tom, then Joan. Ann again, then Maud alone." Ring it backwards on the handbells: Maud, Ann, Joan, Tom, Ann.

**Twist.** Abbess Ysolde asked that her village would never be forgotten. Now it cannot forget. The names of the drowned are cut into the bell. Granny Sedge's is the ninth.

**Choice.** Sink the bell for good, or hang it in Stiltwick as an ordinary one. If you hang it, it rings the hour and everybody grumbles.

> **Granny Sedge:** That's my name.  
> **You:** Yes.  
> **Granny Sedge:** Ninety years ago.  
> **You:** ...Yes.  
> **Granny Sedge:** I did wonder about the damp.  

**Reward.** 10,000 Prayer, 6,000 Defence XP; Tally half (Ysolde). Granny Sedge stays on. She has things to do. Unlocks bellmetal: copper, tin and bell shards, so the first ores you ever mined matter again at Smithing 78.

**Opens:** `bellmetal`, `stiltwick_teleport`, `old_maud_rematch`, `prayer_stalwart`

#### Area tasks: The Sallowfen

Claim from Granny Sedge.

- **Easy.** Ride a punt; Catch ten eels; Cut some peat; Squash 15 leeches; Make an antidote; Get paper out of reeds. *Perk: bog no longer slows you.*
- **Medium.** Put a wisp in a jar; Dig out and saw a bog oak; Beat Old Maud; Grow cranberries at Hesper's; Ring handbells with Tam; Kill 10 fen hags. *Perk: one eel in ten is two.*
- **Hard.** Forge something out of bellmetal; Beat Old Maud ten times; Sew a full set of eelskin; Get a quill from a reed stalker; Beat Old Maud without wearing ear plugs. *Perk: the abbey stays dry six minutes in ten.*
- **Elite.** Harvest ghostfern in the fen; Beat Old Maud before the water comes back; Have the heron bow. *Perk: one more herb from every patch in the fen.*

Notes this pack must send itself: `travel:fen_landing_2`, `open:handbells`, `kill:old_maud_bare`, `kill:old_maud_fast`.

---

### Region 8. The Kettle Hills

*Hot springs, steam, and a town that runs on both.*

**Plan:** `maps/map_kettle.png`. **Pictures of the grey box:** `shots/`. **Code:** `build_kettle.gd`.

- **Levels:** skills 38-90, combat 40-100
- **Size:** 112 x 96 tiles
- **Town or camp:** Kettlebeck: stone houses, copper pipes on every wall, a bath-house, a foundry.
- **Landmark:** The Great Kettle: a furnace the size of a church, with a plume you can see from Tallowgate.
- **Dungeon:** The Old Works: three floors under the foundry. Valves, conveyor belts, very old coffee.
- **Old Door:** Set into a boiler. It is warm.
- **Reason to come back:** The Great Kettle foundry, hot springs, the geyser course, Tor giants, and a fire with opinions.
- **Music:** Kettlebeck, The Great Kettle, Old Clinker

**People** (ids and colours are in the rows file)

| Who | What they are | How they sound |
|---|---|---|
| Gerda Brazen | foundry mistress | "Loud is fine. It's when it goes quiet you run." |
| Umber Soames | bath-house attendant | "Towels are extra. So is dignity." |
| Nib Copperthwaite | inventor. Eight prototypes, one success | "It isn't broken. It's expressing itself." |
| Model Nine | his automaton | "DEAR GERDA. YOU ARE A GOOD TEMPERATURE." |
| Stig Hollin | quarryman | "That's a rock. That's a better rock." |
| Brenna Clinker | founder of the town. Now the fire | "I asked for one that never goes out. I should have asked for one that stops." |

**What you can gather or make**

| What | Level | Where |
|---|---|---|
| Coal, cobalt, verdite | Mining 30 to 70 | the Tor |
| Sunsteel | Mining 85 | three rocks, Old Works |
| Hot spring | heals and restores energy | bath-house and two pools |
| Hill plots: hops and trees | Farming | south slope |

**Monsters.** New: Kettle sprite (40), Geyser lizard (53), Slag hound (65), Loose automaton (74), Tor giant (82), Old Clinker (130). Stats are in part 9.6.

#### Quests that start here

#### Under Pressure
*Medium, 2 points. Id `pressure`, wave 3, size M.*

**Starts:** The steam across the road at Tallowgate's East Gate. **Needs:** The Low Road; Smithing 40, Mining 40.

1. The road to Kettlebeck has been closed for a month, by steam.
2. Forge two steel plates and patch the split pipe.
3. Five valves on the old main. Set the gauge to 60 and the road clears.
4. Walk into Kettlebeck as a hero. The bath-house has gone cold. They know exactly who did it.

**Puzzle.** The gauge starts at 20. Every valve must be turned once: red +15, green -10, brass doubles it, black +25, blue -35. Over 90 or under 0 and it blows and resets. Three orders work: black, brass, green, blue, red; black, brass, blue, red, green; black, brass, blue, green, red.

**Twist.** There was nothing wrong with the main. The pressure is going up because something under the town is getting hotter.

> **Umber Soames:** Who turned off my baths?  
> **You:** I opened the road.  
> **Umber Soames:** Nobody comes here for the ROAD.  

**Reward.** 5,000 Smithing, 3,000 Mining XP. Opens the Kettle Hills. Hot springs heal you and refill run energy, free, for ever, once you have apologised to Umber.

**Opens:** `kettlebeck`, `hot_springs`

#### The Clockwork Suitor
*Medium, 2 points. Id `suitor`, wave 3, size S.*

**Starts:** Nib Copperthwaite. **Needs:** Under Pressure; Crafting 40.

1. Nib's automaton, Model Nine, has written four hundred love letters and posted them all to a boiler.
2. Open it up. Six punched cards tell it what to do, and they have been put back in the wrong order.
3. Put them right and see who the letters are really for.

**Puzzle.** Notes on the backs: nothing happens until it wakes; it washes just before it writes; it writes before it walks; it gives after it walks; it waits last, because that is the hard part. Only order: WAKE, WASH, WRITE, WALK, GIVE, WAIT.

**Twist.** Model Nine only copies what it hears. It has been listening to Nib practise. The letters are for Gerda.

**Choice.** Deliver one letter, deliver all four hundred, or tell Nib to do it himself.

> **Model Nine:** DEAR GERDA. YOU ARE A GOOD TEMPERATURE.  
> **Nib:** It isn't broken. It's... expressing itself.  
> **You:** Is it?  
> **Nib:** It's expressing me.  

**Reward.** 5,000 Crafting, 2,000 Smithing XP. Model Nine becomes your house servant. It fetches things from the bank, saws planks and cooks, for wages.

**Opens:** `model_nine`

#### A Watched Kettle
*Hard, 3 points. Id `kettle`, wave 3, size M.*

**Starts:** Gerda Brazen, foundry mistress. **Needs:** Under Pressure, Old Maud; Smithing 50; combat 60.

1. The Great Kettle has not gone out in three hundred years. It has also not stopped growing. Gerda has done the sums: next winter it will want the hills.
2. Search the archive. The town was founded by a smith called Brenna Clinker, who asked for a fire that never goes out.
3. Go down into the Old Works and bring the cold spring up through the pipes.
4. The fire notices. It is large, it is made of slag, and it has a face.
5. When it is over there is one small flame left. It asks you, politely, not to.

**Puzzle.** A 5 by 5 board of pipe pieces. Turn them to join the spring to the Kettle. Water starts moving after 40 seconds, one piece every 3 seconds.

**Twist.** Brenna is not in the fire. Brenna is the fire.

**Choice.** Give Brenna the bath-house boiler (free hot springs in every region with a bath) or take her home and put her in your own fireplace, where she comments on your cooking (food never burns there).

> **Brenna:** I asked for one that never goes out.  
> **You:** What went wrong?  
> **Brenna:** Nothing. That's the trouble. It never goes out.  

**Reward.** 14,000 Smithing, 9,000 Firemaking XP; Tally half (Brenna). Opens the full foundry, clinker gear and Old Clinker.

**Opens:** `great_kettle`, `clinker_gear`, `kettlebeck_teleport`, `old_clinker_rematch`

#### Area tasks: The Kettle Hills

Claim from Gerda Brazen.

- **Easy.** Have a bath; Pour your first casting; Kill 10 kettle sprites; Quarry 20 limestone; Do a lap of the geyser steps. *Perk: a soak leaves you 10 Hitpoints over your maximum.*
- **Medium.** Pour 20 castings without a crack; Give Model Nine a wage and a job; Beat 15 slag hounds; Do 25 laps of the geyser steps; Pick a foundry inspector's pocket; Mend the Tor lift. *Perk: one bar in ten is not used up.*
- **Hard.** Beat Old Clinker; Pour a verdite casting with no waste; Kill 20 Tor giants; Mine sunsteel in the Old Works; Make a deck crossbow. *Perk: a tenth more XP on the geyser steps.*
- **Elite.** Forge a piece of clinker plate; Beat Old Clinker with nothing but water and patience; Beat Old Clinker 25 times. *Perk: Old Clinker's core is a little less rare.*

Notes this pack must send itself: `open:hot_spring`, `smith:casting`, `lap:geyser`, `talk:model_nine`, `steal:inspector`, `build:tor_lift`, `smith:casting_perfect`, `kill:old_clinker_water`.

---

### Region 9. The Glassmoor

*A moor that somebody looked at too hard. It turned to glass.*

**Plan:** `maps/map_glassmoor.png`. **Pictures of the grey box:** `shots/`. **Code:** `build_glassmoor.gd`.

- **Levels:** skills 55-99, combat 58-110
- **Size:** 128 x 112 tiles
- **Town or camp:** Lantern Wells: tents round three wells, lit all night so people can find them.
- **Landmark:** The Inverted Tower: a round pit with a tower built down into it. The weathervane is at the bottom.
- **Dungeon:** The Inverted Tower: nine floors down. Each floor is one puzzle and one fight.
- **Old Door:** Made of glass. You can see that there is nothing behind it.
- **Reason to come back:** Relic digs for the museum, shard gear, the star altar, glass beetles, and the tower that goes down.
- **Music:** The Glassmoor, Lantern Wells, Downstairs

**People** (ids and colours are in the rows file)

| Who | What they are | How they sound |
|---|---|---|
| Idris Fell | sells water by the cup | "Prices reflect demand. You look demanding." |
| Professor Winifred Stroud | digs | "This is either a sacred comb or my lunch." |
| Eamon the Careful | guide. Walks backwards | "Don't look at that. Or that." |
| Oriel Vane | astronomer royal, blindfolded | "Your tea's gone cold. I was early." |

**What you can gather or make**

| What | Level | Where |
|---|---|---|
| Sand | bucket | everywhere |
| Relic digs | Mining 60 | dig site, after Water, Water |
| Petrified trees | Woodcutting 88, with a pickaxe | south-west grove |
| Starstone rocks | Mining 78 | east dunes |
| Glass beetles | Hunter 74 | hollows |
| Star altar | Runecraft 75 | south-east corner |

**Monsters.** New: Glass beetle (60), Sunblind raider (68), Dust wraith (76), Glass viper (84), Lens sentinel (93), Mirrorling (100), Oriel Vane (146). Stats are in part 9.6.

#### Quests that start here

#### Water, Water
*Hard, 3 points. Id `water`, wave 3, size M.*

**Starts:** Idris Fell, at Lantern Wells. **Needs:** Under Pressure; Agility 45, Crafting 40.

1. Lantern Wells has three wells and sells water at forty coins a cup, because two of them are dry.
2. Blow a water flask. On the moor you lose 2 Hitpoints every ten seconds in the glare unless you have a sip left in it.
3. Climb down the dry wells. Something has blocked the spring: a nest of glass beetles.
4. Clear it. The next morning the wells are dry again.

**Puzzle.** Idris will only talk to somebody who can measure exactly 6 cups with an 8-cup jug and a 5-cup jug. Fill the 8; pour into the 5; empty the 5; pour the rest in; fill the 8; top up the 5. Six are left.

**Twist.** Idris goes out every night and pours it back. If the wells are full nobody will need him.

**Choice.** Expose him, or give him a new job: guide. (He turns out to be an excellent guide.)

> **Idris:** Prices reflect demand.  
> **You:** You're pouring it back.  
> **Idris:** And that reflects me. Not very well, I grant you.  

**Reward.** 8,000 Agility, 5,000 Crafting XP. Makes the Glassmoor liveable: flasks refill at any well, and a sip lasts two minutes. Professor Stroud's relic digs open.

**Opens:** `glassmoor`, `relic_digs`

#### The Lady Who Looked
*Expert, 4 points. Id `oriel`, wave 3, size M.*

**Starts:** The lit window at the bottom of the pit. **Needs:** Water, Water, A Watched Kettle, Peace and Quiet; Magic 60; combat 75.

1. Somebody at the bottom of the Inverted Tower has put the kettle on. There are two cups.
2. Nine floors down. Each floor has one puzzle and one thing that would rather you left.
3. Oriel Vane, astronomer royal, asked to see everything. Now whatever she looks at turns to glass, so she wears a blindfold and pours tea by ear.
4. She has seen everything except one thing. Find out what, and bring it to her.
5. The great lens does not agree.

**Puzzle.** Floors 2, 5 and 8 are light puzzles: turn mirrors (each quarter turn) to bring the beam from the shaft to the lock. 3, 4 and 5 mirrors. Floor 6 is dark: a safe path is shown once by lightning. Floor 7 has four doors and four clocks; the right one shows the time it actually is.

**Twist.** She has never seen an ending, because she always looks away before one. She knew you were coming. She made the tea an hour ago. It has gone cold; she was early.

> **Oriel:** You'll say "I'm sorry", and I'll say "Don't be".  
> **You:** I'm sorry.  
> **Oriel:** Don't be. I've been looking forward to it. In a manner of speaking.  

**Reward.** 25,000 Magic, 10,000 Runecraft XP; Tally half (Oriel). The star altar, the four great spells (62 to 80), the lens staff and stargazer robes.

**Opens:** `star_altar`, `great_spells`, `stargazer_gear`, `wells_teleport`, `oriel_rematch`

#### The Other You
*Expert, 3 points. Id `mirror`, wave 3, size M.*

**Starts:** Anybody in Hearthmoor, who says you were much nicer yesterday. **Needs:** The Lady Who Looked; combat 80.

1. Somebody who looks like you has been paying your debts, visiting the sick and finishing your odd jobs.
2. Ask round. It writes with the wrong hand, wears its shield on the wrong arm and laughs a moment late.
3. Find it. Prove which of you is which, in front of the whole town.

**Puzzle.** Gaffer Bly asks both of you three questions about your own life, taken from your real records: how many chickens you have killed, your highest skill, the last boss you beat. The double answers each one with a number that is close.

**Twist.** It got out of the great lens when it broke. It is not evil. It is you, on a good day.

**Choice.** Let it go, or give it a job.

> **Gaffer Bly:** That one said good morning.  
> **You:** So?  
> **Gaffer Bly:** So it's not you.  

**Reward.** 12,000 Hitpoints, 8,000 Thieving XP. The double stands in for you: once a day it tends your farm patches or finishes one odd job while you are out.

**Opens:** `the_double`, `mirrorlings`

#### Area tasks: The Glassmoor

Claim from Eamon the Careful.

- **Easy.** Blow a water flask and fill it; Find a relic; Break 10 glass beetles; Drink at all three wells; Walk backwards with Eamon. *Perk: a flask holds six sips.*
- **Medium.** Finish a relic set for the museum; Reach the fourth floor down; Catch a glass beetle; Kill 15 dust wraiths; Mend the awnings. *Perk: digs go a tenth faster.*
- **Hard.** Craft 200 star runes; Chop a petrified tree; Make a piece of glasswing armour; Beat Oriel Vane; Run down the up tower ten times. *Perk: no glare after sunset.*
- **Elite.** Beat a mirrorling with its own weapon; Beat Oriel Vane without looking at her once; Finish all six relic sets. *Perk: one star rune in ten is two.*

Notes this pack must send itself: `dig:relic`, `open:well_glass`, `talk:eamon`, `open:relic_set`, `build:awnings`, `rune:star`, `lap:tower`, `kill:mirrorling_same`, `kill:oriel_blind`.

---

### Region 10. The Forfeit

*Land that was repossessed. Everything here has a ticket on it.*

**Plan:** `maps/map_forfeit.png`. **Pictures of the grey box:** `shots/`. **Code:** `build_forfeit.gd`.

- **Levels:** skills 75-99, combat 88-126
- **Size:** 128 x 112 tiles
- **Town or camp:** The Last Straw: an inn that is, technically, not in the Forfeit.
- **Landmark:** The Counting House: a grey building with one window lit. It is always the same window.
- **Dungeon:** The Counting House: four halls, then his office.
- **Old Door:** Has a ticket on it: LOT 9. SOLD.
- **Reason to come back:** Best loot in the game, at a risk you choose. The last boss. The Long Table.
- **Music:** The Forfeit, Arrears, Final Notice

**People** (ids and colours are in the rows file)

| Who | What they are | How they sound |
|---|---|---|
| Bettany Last | landlady | "One foot that way and it's his. So mind your feet." |
| Crispin Dole | retired bailiff | "I took a man's shadow once. He was very decent about it." |
| The Tallyman | lends people what they want most | "I have never once raised my voice." |

**What you can gather or make**

| What | Level | Where |
|---|---|---|
| Forfeit goods: elder, bog oak, verdite, sunsteel, starstone | all at double yield while your arrears are rising | whole region |
| Bond altar | Runecraft 88 | Counting House yard |
| Black orchard | Farming 80 cuttings | west |

**Monsters.** New: Bailiff (88), Arrears hound (96), Debt wraith (104), Repossessor (112), Iron auditor (124), The Tallyman (176). Stats are in part 9.6.

#### Quests that start here

#### The Last Straw
*Hard, 3 points. Id `straw`, wave 3, size S.*

**Starts:** Bettany Last, at the inn. **Needs:** A Watched Kettle; Strength 60; combat 75.

1. The Last Straw stands one foot outside the Forfeit. It used to stand forty feet outside. The boundary moves at night.
2. Seven boundary stones, and a deed that says how many paces each should be from the front door. Pace them out.
3. Stay up and watch. Bailiffs, in slippers, carrying a stone.
4. Put the stones back where they belong. Or a little further.

**Puzzle.** The deed says 40, 38, 41, 44, 40, 37, 42. Pacing them gives 40, 31, 41, 36, 40, 37, 33. Stones 2, 4 and 7 have been moved. You can push each one with Strength 60.

**Twist.** If you push them further than the deed says, the inn gets a garden, and the bailiffs have to respect it. They hate that.

> **Bettany:** One foot that way and it's his. So mind your feet.  
> **You:** What happens if I step over?  
> **Bettany:** You owe him for the grass.  

**Reward.** 12,000 Strength, 5,000 Mining XP. Entry to the Forfeit and the arrears rules (see Risk). The Carpet Bag keeps 6 slots safe there.

**Opens:** `forfeit_access`, `carpet_bag`

#### Settling Up
*Expert, 5 points. Id `settle`, wave 3, size M.*

**Starts:** The Counting House. **Needs:** Final Demand; Firemaking 70, Crafting 65; combat 90.

1. Bring the tally halves: Osmund, Ysolde, Brenna, Hroald, Oriel and the Reeve.
2. The Hall of Halves: match each to its other half by the grain of the wood. Matched halves burn together, and a debt is closed.
3. The Hall of Sums: audit page seven.
4. His office. He offers you a seat. He asks what you would like most. He means it.
5. Say no. Then fight him.
6. He is a man of his word, and by his own books he now owes you.

**Puzzle.** Page seven has twelve lines of multiplication. Eleven are right. 12 x 13 = 166 is not: it should be 156. He has overcharged by ten.

**Twist.** Mr. Quill made the mistake on purpose, three hundred years ago, and has been waiting for somebody to check. "He never looks at my sums. In three hundred years he has never once looked at my sums."

**Choice.** Call in his debt: he leaves, and the Forfeit starts to grow grass. Forgive it: he retires and runs a very honest stall in Tallowgate. Keep the ledger: you get a black cape, and everyone is slightly more polite to you.

> **The Tallyman:** I have never once raised my voice.  
> **You:** You're ten over on page seven.  
> **The Tallyman:** ...  
> **The Tallyman:** (quietly) Mr. Quill.  

**Reward.** 20,000 in each combat skill, 20,000 Smithing, 20,000 Prayer XP. Everything at the top of the ladder opens here.

**Opens:** `tallyman_rematch`, `bond_altar`, `spell_foreclose`, `prayer_open_account`, `long_table`

#### Area tasks: The Forfeit

Claim from Bettany Last.

- **Easy.** Step over the line and step back; Bring home a bag worth 10,000; Give five bailiffs their notice; Buy Crispin Dole a drink. *Perk: two refuge stones where nothing can touch you.*
- **Medium.** Walk out with your arrears at three; Kill 25 arrears hounds; Chop, mine and pick on one trip; Beat the Tallyman. *Perk: the carpet bag holds four more.*
- **Hard.** Walk out with your arrears at five; Craft bond runes, and read them first; Kill 10 iron auditors; Sit down at the Long Table and get up again. *Perk: arrears rise a tenth slower.*
- **Elite.** Beat the Tallyman 25 times; Finish the Long Table without eating; Bring home a bag worth a million. *Perk: Crispin's coach goes straight to the Counting House.*

Notes this pack must send itself: `open:forfeit_out`, `open:forfeit_bag`, `talk:crispin`, `open:arrears_3`, `open:three_trades`, `open:arrears_5`, `rune:bond`, `kill:long_table`, `kill:long_table_hungry`, `open:forfeit_million`.

---

## 9. The ladders

Everything here was run through a calculator that copies the game's own combat formulas, then checked with real fights in the engine. "Meant for" is the level of all your combat skills, in gear you can make or buy at that level.

### 9.1 Damage per second, by level

Against a monster whose defence equals the level. No prayers or potions. The number in brackets is the maximum hit.

| Level | Melee, made | Ranged, made | Magic, made | Melee, best | Ranged, best | Magic, best |
|---|---|---|---|---|---|---|
| 1 | 0.37 (2) | 0.37 (1) | 0.29 (2) | 0.40 (2) | 0.48 (2) | 0.32 (2) |
| 10 | 0.57 (3) | 0.62 (3) | 0.74 (6) | 0.61 (3) | 0.64 (3) | 0.79 (6) |
| 20 | 0.83 (5) | 1.08 (4) | 1.07 (9) | 0.92 (5) | 1.09 (4) | 1.14 (9) |
| 30 | 1.15 (7) | 1.56 (6) | 1.29 (11) | 1.24 (7) | 1.57 (6) | 1.37 (11) |
| 40 | 1.56 (9) | 2.34 (9) | 1.58 (12) | 1.90 (11) | 2.35 (9) | 1.64 (12) |
| 50 | 1.87 (11) | 2.81 (11) | 1.88 (14) | 2.45 (14) | 2.82 (11) | 1.93 (14) |
| 60 | 2.76 (16) | 3.33 (13) | 2.24 (16) | 3.15 (18) | 3.59 (14) | 2.42 (17) |
| 70 | 3.09 (18) | 3.81 (15) | 2.95 (21) | 3.67 (21) | 4.07 (16) | 3.17 (22) |
| 75 | 3.25 (19) | 4.82 (19) | 3.22 (23) | 4.49 (25) | 5.68 (22) | 3.96 (27) |
| 80 | 3.44 (20) | 5.06 (20) | 3.49 (25) | 4.80 (27) | 5.93 (23) | 4.24 (29) |
| 85 | 3.61 (21) | 5.30 (21) | 3.49 (25) | 5.77 (32) | 6.17 (24) | 4.41 (30) |
| 90 | 3.77 (22) | 5.78 (23) | 4.03 (29) | 5.94 (33) | 6.67 (26) | 5.12 (35) |
| 99 | 4.09 (24) | 6.27 (25) | 4.03 (29) | 6.47 (36) | 7.16 (28) | 5.12 (35) |

Today the "gear you can make" columns stop improving at level 40 except for the skill levels themselves. Prayers above 60 add about 12% more.

### 9.2 Gear: melee

New items are in **bold**. Attack and strength are the item's bonuses; speed is in ticks.

| Level | Weapon | Attack | Strength | Speed | From |
|---|---|---|---|---|---|
| 5 | Steel sword | 15 | 14 | 4 | Smithing, shops, drops |
| 20 | Cobalt sword | 21 | 20 | 4 | Smithing, shops, drops |
| 30 | Verdite sword | 29 | 28 | 4 | Smithing, shops, drops |
| 40 | Sunsteel sword | 45 | 44 | 4 | Smithing, shops, drops |
| 40 | Sunsteel battleaxe | 51 | 67 | 6 | Smithing, shops, drops |
| 40 | Sunsteel greatsword (two hands) | 65 | 69 | 7 | Smithing, shops, drops |
| 45 | **Nan's cutlass** | 51 | 49 | 4 | Red Nan, 1 in 40 |
| 50 | Kingsblade | 60 | 58 | 4 | the Hollow King, about 1 in 30 |
| 60 | **Bellmetal sword** | 69 | 67 | 4 | Smithing 82 |
| 60 | **Tollhammer** (two hands) | 84 | 100 | 6 | Old Maud, 1 in 60 |
| 75 | **Shard sabre** | 88 | 84 | 4 | Oriel Vane, 1 in 70 |
| 75 | **Clinker maul** (two hands) | 104 | 138 | 7 | Old Clinker, 1 in 100 |
| 85 | **Final Notice** | 107 | 105 | 4 | The Tallyman, 1 in 90 |

Armour, as the total defence against melee and ranged of helm, body, legs and shield:

| Level | Set | Defence | Extra | From |
|---|---|---|---|---|
| 1 | Bronze, iron | 34, 48 | | shops, Smithing 1 to 33 |
| 5 | Steel | 73 | | Smithing 37 to 48 |
| 20 | Cobalt | 105 | | Smithing 57 to 68 |
| 30 | Verdite | 147 | | Smithing 77 to 88 |
| 40 | Sunsteel | 213 | | Smithing 92 to 99, drops |
| 60 | **Bellmetal** | 248 | Prayer +4 | Old Maud's quest, Smithing 84 to 92 |
| 75 | **Clinker** | 295 | Strength +9 | Old Clinker's cores, Smithing 90 to 94 |

Boots now exist for every metal (defence 2, 4, 6, 9, 13, 16). Hound treads (level 60) swap a little defence for strength 4.

### 9.3 Gear: ranged

| Level | Weapon or ammunition | Accuracy | Strength | Speed | Range | From |
|---|---|---|---|---|---|---|
| 5 | Willow shortbow | 20 |  | 4 | 7 | exists |
| 20 | Maple shortbow | 29 |  | 4 | 7 | exists |
| 30 | Yew shortbow | 47 |  | 4 | 7 | exists |
| 40 | Elder shortbow | 69 |  | 4 | 7 | exists |
| 40 | Elder longbow | 89 |  | 6 | 10 | exists |
| 40 | **Yew crossbow** (one hand) | 62 |  | 5 | 8 | Fletching 58 |
| 45 | Grey hopper (thrown) | 30 | 28 | 4 | 7 | exists |
| 55 | Red hopper (thrown) | 48 | 42 | 4 | 8 | exists |
| 60 | **Bog oak crossbow** (one hand) | 88 |  | 5 | 8 | Fletching 74 |
| 65 | **Heron bow** | 94 | 14 | 5 | 10 | Reed stalker, 1 in 256 |
| 75 | **Glass bow** | 106 | 16 | 4 | 8 | Oriel Vane, 1 in 70 |
| 85 | **The Last Word** (one hand) | 124 | 8 | 5 | 9 | The Tallyman, 1 in 90 |

**Arrows** (strength): bronze 7, iron 10, steel 16, cobalt 22, verdite 31, sunsteel 49, **bellmetal 60**, **shard 74**. **Bolts:** **steel 30** (level 20), **cobalt 42** (level 30), **verdite 56** (level 40), **sunsteel 74** (level 50), **bellmetal 92** (level 60), **shard 116** (level 75).

Armour: leather (1), wolfhide (20), drakehide (40), **eelskin** (60 Ranged, 40 Defence: accuracy 79, defence 111, Crafting 62 to 68), **glasswing** (75 Ranged, 60 Defence: accuracy 97, strength 6, defence 144, Crafting 78 to 84).

### 9.4 Gear: magic

| Level | Staff | Magic attack | Spell damage | Free rune | From |
|---|---|---|---|---|---|
| 10 | Elemental staves | 10 | - | one element | shop, drops |
| 50 | **Rime staff** | 20 | +3% | water | Jarl Hroald, 1 in 30 |
| 60 | **Lantern staff** | 26 | +6% | fire | Crafting 60 |
| 75 | **Lens staff** | 34 | +11% | air | Oriel Vane, 1 in 70 |
| 85 | **The Quill** | 42 | +16% | none | The Tallyman, 1 in 90 |

Robes: apprentice (1), mystic (40), **wickwright's** (60 Magic: magic attack 58, Crafting 64 to 70), **stargazer's** (75 Magic: magic attack 76, spell damage 8%, from Oriel).

Spells after Fire Blast (59, hits 16):

| Level | Spell | Hits up to | Runes |
|---|---|---|---|
| 62 | Gale | 18 | 1 star, 1 death, 5 air |
| 68 | Torrent | 20 | 1 star, 1 death, 5 water, 5 air |
| 74 | Landslip | 22 | 1 star, 1 death, 6 earth, 5 air |
| 80 | Wildfire | 24 | 1 star, 1 death, 7 fire, 5 air |
| 88 | Foreclose | 28 | 2 bond, 2 star, 2 death |

### 9.5 Rings, gloves and necks

| Item | From | What |
|---|---|---|
| Ring of recall, thrift, thorns, last chances, fortune | sapphire to starstone rings, enchanted | see the item text; each is a decision, none is best |
| Tiny crown | His Excellency, 1 in 25 | strength 3, a little defence |
| Osier ring | Bess, 1 in 50 | ranged 6, arrow strength 3 |
| Lens ring | lens sentinels, 1 in 320 | magic 8, spell damage 2% |
| Slag ring | Clinker, Matriarch, repossessors | strength 7, attack 3 |
| Oven mitts, 5 pairs | 50, 150, 400, 900 and 2,000 dishes at Crumb's | from +2 to +9 to everything, strength 1 to 8. Best gloves in the game, earned by Cooking |
| Abbess's beads | Old Maud, 1 in 45 | prayer 14 |
| Starstone amulet | Crafting 84 | +14 to all attack, strength 9 |

### 9.6 Every new monster

Speed is in ticks. "Weak to" is an element (30% better, 20% harder) or a style its guard is low against.

| Monster | Region | Level | Meant for | Hits | Atk | Def | Max | Speed | acc | Style | Weak to | Slayer | Best drops |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Spiderling | 2 | 3 | 4 | 4 | 3 | 1 | 1 | 3 | 0 | melee | - | - | - |
| Goose | 1 | 4 | 4 | 6 | 5 | 2 | 1 | 3 | 0 | melee | - | - | - |
| Hungry gull | 5 | 6 | 6 | 5 | 8 | 4 | 1 | 3 | 0 | melee | - | - | - |
| Sewer rat | 6 | 7 | 7 | 9 | 7 | 4 | 1 | 4 | 0 | melee | - | - | Candle |
| Shore crab | 1 | 9 | 8 | 20 | 3 | 12 | 1 | 4 | 0 | melee | magic | - | Kelp, Crab shell |
| Strawman | 1 | 12 | 10 | 16 | 9 | 4 | 3 | 4 | 0 | melee | fire | - | - |
| Wild boar | 2 | 14 | 14 | 20 | 11 | 9 | 2 | 4 | 0 | melee | - | - | Lump of fat |
| Pit mole | 3 | 16 | 16 | 22 | 12 | 12 | 3 | 4 | 0 | melee | - | - | Mole claw |
| Goblin shaman | 2 | 17 | 16 | 18 | 13 | 8 | 4 | 5 | 0 | magic | - | - | - |
| Black bear | 2 | 19 | 20 | 27 | 15 | 12 | 3 | 4 | 0 | melee | - | - | Bear pelt, Lump of fat |
| Gutter slime | 6 | 22 | 22 | 36 | 14 | 10 | 3 | 5 | 0 | melee | fire, magic | - | Lump of fat |
| Cutthroat | 3 | 24 | 25 | 26 | 21 | 15 | 4 | 3 | 0 | melee | - | - | Vault token |
| Bog frog | 7 | 24 | 24 | 30 | 19 | 14 | 3 | 4 | 0 | melee | - | - | Frog spit |
| Weaver | 2 | 27 | 26 | 30 | 22 | 19 | 4 | 4 | 0 | melee | fire | - | Spidersilk |
| Wick thief | 6 | 27 | 28 | 28 | 25 | 17 | 4 | 3 | 0 | melee | - | - | Candle, Vault token |
| Reef crab | 5 | 28 | 35 | 44 | 10 | 34 | 2 | 4 | 0 | melee | magic | - | Kelp, Crab shell |
| Ghoul | 4 | 29 | 28 | 38 | 25 | 18 | 4 | 4 | 0 | melee | - | - | Lump of fat |
| Fen leech | 7 | 30 | 30 | 30 | 26 | 14 | 3 | 3 | 0 | melee | fire | - | Leech |
| Rock biter | 3 | 31 | 32 | 34 | 24 | 30 | 4 | 4 | 0 | melee | water, magic | - | Uncut diamond |
| Wrapped husk | 2 | 34 | 32 | 40 | 28 | 22 | 5 | 5 | 0 | melee | fire | - | Spidersilk |
| Watchman | 6 | 35 | 36 | 38 | 31 | 30 | 5 | 4 | 4 | melee | - | - | Candle |
| Marsh light | 7 | 38 | 38 | 34 | 34 | 26 | 5 | 4 | 0 | magic | air | - | Wisp in a jar |
| Kettle sprite | 8 | 40 | 42 | 30 | 38 | 24 | 5 | 4 | 0 | magic | water | - | - |
| Tallow golem | 6 | 42 | 42 | 56 | 35 | 30 | 6 | 5 | 14 | melee | fire, magic | - | Candle, Tallow |
| Bone hound | 4 | 44 | 44 | 46 | 38 | 30 | 6 | 4 | 12 | melee | - | - | - |
| Drowned villager | 7 | 45 | 45 | 52 | 40 | 32 | 7 | 5 | 16 | melee | air | - | Bell shard, Handbell |
| Candle wraith | 6 | 47 | 46 | 42 | 40 | 28 | 6 | 4 | 0 | magic | water | - | Wraith wick, Wickwright's hat |
| Fen hag | 7 | 52 | 50 | 50 | 46 | 34 | 7 | 4 | 6 | magic | - | 30 | Hag hair, Ghostfern seed |
| Geyser lizard | 8 | 53 | 52 | 62 | 44 | 42 | 8 | 4 | 26 | ranged | - | - | - |
| Rimeling | 5 | 57 | 55 | 50 | 48 | 40 | 7 | 4 | 10 | magic | fire | - | Rime dust |
| Reed stalker | 7 | 60 | 58 | 64 | 52 | 40 | 9 | 4 | 36 | melee | - | 50 | Stalker quill, Heron bow |
| Glass beetle | 9 | 60 | 60 | 60 | 48 | 58 | 8 | 4 | 36 | melee | melee | - | Beetle ichor, Bucket of sand |
| Snow ogre | 5 | 61 | 58 | 78 | 52 | 44 | 11 | 6 | 34 | melee | fire | - | Rime dust |
| Hollow guard | 4 | 64 | 60 | 72 | 54 | 50 | 9 | 4 | 40 | melee | magic | - | Verdite platebody |
| Slag hound | 8 | 65 | 62 | 74 | 56 | 48 | 9 | 4 | 42 | melee | water | - | Slag salt, Hound treads |
| Ember hound | 5 | 66 | 62 | 70 | 56 | 46 | 8 | 3 | 40 | melee | water | - | Slag salt, Hound treads |
| Sunblind raider | 9 | 68 | 66 | 72 | 60 | 48 | 10 | 4 | 46 | melee and ranged | - | - | Water flask, Yew crossbow |
| Drowned ringer | 7 | 70 | 66 | 80 | 60 | 52 | 10 | 4 | 52 | melee | air | - | Bell shard, Bell dust, Handbell |
| Loose automaton | 8 | 74 | 70 | 84 | 62 | 64 | 10 | 4 | 62 | melee | water, magic | - | Sprocket, Sunsteel boots |
| Dust wraith | 9 | 76 | 74 | 78 | 66 | 54 | 9 | 4 | 12 | magic | water | 55 | Star dust, Starwort seed |
| Tor giant | 8 | 82 | 74 | 110 | 68 | 58 | 14 | 6 | 70 | melee | - | - | Limestone, Sunsteel kiteshield |
| Glass viper | 9 | 84 | 78 | 80 | 76 | 60 | 10 | 3 | 76 | melee | - | 62 | Viper venom, Grimy ghostfern |
| Bailiff | 10 | 88 | 80 | 100 | 78 | 72 | 12 | 4 | 80 | melee | - | - | - |
| Lens sentinel | 9 | 93 | 84 | 110 | 80 | 84 | 11 | 5 | 24 | magic | earth, ranged | 72 | Lens, Star rune, Lens ring |
| Arrears hound | 10 | 96 | 84 | 104 | 86 | 70 | 11 | 3 | 86 | melee | - | - | Greater strength potion(3), Hound treads |
| Mirrorling | 9 | 100 | 88 | 100 | 86 | 76 | 12 | 4 | 90 | melee | - | 78 | Mirror shard, Star rune, Mirror shield |
| Debt wraith | 10 | 104 | 88 | 110 | 92 | 78 | 12 | 4 | 36 | magic | - | 80 | Bond rune, Grimy starwort, Wickwright's robe top |
| Repossessor | 10 | 112 | 90 | 130 | 96 | 92 | 15 | 5 | 104 | melee | - | - | Bellmetal bar, Uncut starstone, Slag ring |
| Iron auditor | 10 | 124 | 95 | 160 | 102 | 112 | 17 | 6 | 116 | melee | water, magic | 90 | Iron ledger, Uncut starstone, Bellmetal platebody |

### 9.7 The boss ladder

Eleven bosses. Each has a way in, two or three moves that mark the ground first (use `Hazard`), and a reason to go back. The personal best time and kill count are shown on the way out.

| Boss | Level | Meant for | Hits | Atk | Def | Max | Speed | acc | Style | Unique drops |
|---|---|---|---|---|---|---|---|---|---|---|
| His Excellency | 40 | 34 | 100 | 34 | 26 | 6 | 4 | 6 | melee | Tiny crown 1 in 25, Squeak 1 in 900 |
| The Broodmother | 48 | 42 | 130 | 44 | 32 | 7 | 4 | 14 | melee | Cobalt platebody 1 in 12, Dot 1 in 900 |
| Red Nan | 54 | 46 | 130 | 48 | 38 | 8 | 4 | 22 | melee | Nan's cutlass 1 in 40, Baron 1 in 900 |
| One-Boot Bess | 68 | 55 | 170 | 58 | 46 | 10 | 4 | 36 | melee and ranged | Osier ring 1 in 50, Left 1 in 800 |
| The Hollow King | 86 | 56 | 130 | 62 | 48 | 12 | 5 | 45 | melee and magic | Kingsblade 1 in 30, Ozzy 1 in 700 |
| Old Maud | 102 | 66 | 240 | 76 | 70 | 13 | 5 | 66 | melee and magic | Tollhammer 1 in 60, Abbess's beads 1 in 45, Ding 1 in 700 |
| Jarl Hroald | 114 | 72 | 260 | 86 | 80 | 15 | 5 | 80 | melee and ranged | Rime staff 1 in 30, Sunsteel platebody 1 in 60, Little Yawn 1 in 700 |
| Old Clinker | 130 | 80 | 340 | 100 | 100 | 19 | 6 | 104 | melee | Clinker core 1 in 22, Clinker maul 1 in 100, Slag ring 1 in 80, Pilot 1 in 650 |
| The Ember Matriarch | 134 | 82 | 320 | 98 | 96 | 18 | 5 | 100 | melee and magic | Sunsteel platebody 1 in 35, Slag ring 1 in 90, Cinder 1 in 650 |
| Oriel Vane | 146 | 88 | 360 | 112 | 108 | 19 | 5 | 60 | magic and ranged | Lens staff 1 in 70, Glass bow 1 in 70, Shard sabre 1 in 70, Stargazer's hat 1 in 45, Stargazer's robe top 1 in 45, Stargazer's robe bottom 1 in 45, Twinkle 1 in 600 |
| The Tallyman | 176 | 95 | 520 | 126 | 122 | 21 | 5 | 128 | melee and magic | Final Notice 1 in 90, The Last Word 1 in 90, The Quill 1 in 90, Ring of fortune 1 in 40, Blot 1 in 500 |

**His Excellency.** The court, the Underwick (12 x 10). *Way in:* Free after The Rat Ambassador. The page announces you.
- Bite every 4 ticks.
- Every 20 ticks he calls for the guard: 2 sewer rats come out of the pipes.
- At half health: "This is most irregular!" He runs to a random corner and throws cheese: Hazard.random(you, 3, 5), 3 ticks, 4 to 8.
- *How to win:* Kill the rats when they come. Stand still for the cheese only if you are hungry: a wheel that misses can be eaten (heals 6).

**The Broodmother.** The great web, the Rootcellar (16 x 14). *Way in:* Free after What the Spiders Kept.
- Bite every 4 ticks, one in four poisons (3 a hit, every 15 ticks, 6 hits).
- Every 25 ticks: web shot. Hazard.line towards you, 8 long, 3 wide, 2 ticks. If it hits you are stuck for 4 ticks.
- At 66% and 33% she climbs up and 4 spiderlings drop. She comes back when they are dead.
- *How to win:* Step sideways when the line shows. Fire spells hit her 30% harder. Bring an antidote.

**Red Nan.** The back room of the vault. *Way in:* One vault token.
- Cutlass every 4 ticks.
- Every 18 ticks she throws a lit powder keg: a 3 x 3 square, 4 ticks, 10 to 18. You can kick it back (Strength 40) for 25 damage to her.
- At 40% she puts the lamps out: 10 ticks of dark in which she always hits unless you carry a lantern.
- *How to win:* Kick the kegs. Bring a lantern. Do not bring money: she steals 1% of what you carry.

**One-Boot Bess.** The Cove, or the deck of her ship. *Way in:* A bottle of something from the Cove shop (900 coins).
- Sword up close, thrown boots at range (she has a sack of them).
- Every 20 ticks a wave crosses the deck: a full column of tiles 3 wide, 4 ticks, 8 to 16. The columns go left, middle, right, left.
- Under 30% she drinks: heals 20 unless you hit her within 3 ticks.
- *How to win:* Learn the wave order. Save a special for the drink.

**The Hollow King.** His crypt (18 x 18, exists). *Way in:* Free after the quest.
- As today: sword, and spells one time in three.
- New: every 24 ticks "Kneel." A ring at distance 2 to 3 round him, 3 ticks, 14 to 22. Stand next to him or well away.
- New: at a third he stops and speaks (once a fight, 6 ticks, nobody attacks), then swings every 4 ticks instead of 5.
- New: accuracy bonus 45. Today his blade misses plate 5 times in 6.
- *How to win:* Ward of Melee up close, step in or out for the ring.

**Old Maud.** The belfry, the drowned abbey (14 x 14). *Way in:* One handbell. Low water only: 4 minutes.
- Swings every 5 ticks: melee next to her, magic at range.
- TOLL every 22 ticks: a ring that starts at her feet and moves out one tile a tick to 6. 12 to 20 for every ring you stand in. Walk through it towards her and you are hit once at most.
- At 70% and 35% two drowned ringers climb the stairs. While they are ringing she takes half damage.
- Without ear plugs your prayers drain three times as fast.
- *How to win:* Kill the ringers first. Walk in, not out. The water comes back at four minutes whether you have finished or not.

**Jarl Hroald.** The Quiet Hall, Frostholm (20 x 12). *Way in:* Bang the gong. He hates the gong.
- Axe every 5 ticks; icicles at range.
- He hates noise. Every special attack, spell or eaten meal adds to a noise bar; at the top he roars: every tile without a pillar between you and him, 3 ticks, 20 to 30.
- Snow drifts (Hazard.pool, 10 ticks, no damage) stop you running.
- At 50% the two children join in, arguing. Each says one word every 10 ticks. If both speak on the same tick, both hit you for 12.
- *How to win:* Hit quietly, eat behind a pillar, and use a cooling draught on the gong if you want it to last longer.

**Old Clinker.** The firebox, the Old Works (16 x 16). *Way in:* Shovel 20 coal in. She wakes up.
- Slam every 6 ticks, 2 x 2 tiles wide.
- Heat: she starts cool. Every 10 ticks she gets one step hotter and hits 10% harder. Empty a bucket of water on her (she has to be next to a drain) to cool her two steps and crack her: she takes 25% more damage for 8 ticks.
- Every 30 ticks slag runs down two of four channels in the floor: 6 ticks of warning, then 5 a tick.
- At 15%: "I am tired." If you stop attacking for 10 ticks she gives up and you get the kill. If you do not, she explodes for 40.
- *How to win:* Six buckets of water, water spells, and manners.

**The Ember Matriarch.** The nest, Cinder Isle (18 x 18). *Way in:* Slayer 70. On assignment, or with an ember egg shell (1 in 80 from ember hounds).
- Claw every 5 ticks; fire breath one time in three, up to 45 without a cooling draught, up to 18 with one.
- Every 26 ticks: eruption. Hazard.random(you, 5, 12), 3 ticks, then the marks stay as pools for 12 ticks, 3 a tick.
- She guards the egg. Stand between her and it and she hits 50% harder.
- Once, at 25%, the hatchling runs out. If you hit it, she heals 60.
- *How to win:* Fight from the west side, keep moving, leave the baby alone.

**Oriel Vane.** The bottom of the Inverted Tower (20 x 20). *Way in:* Bring a fresh pot of tea (a mug, leaves from Lantern Wells, hot water).
- Star bolts every 5 ticks: magic, or glass arrows if you are using a magic ward.
- THE LOOK every 20 ticks: the lens turns. Everything in front of it in a quarter circle, 4 ticks, 35 to 50. Four mirrors stand in the room: be behind one and it goes back at her for 40.
- At 60% the lights go out: you see only what the lens sees.
- At 30% two mirrorlings of you step out. They use your weapon.
- *How to win:* Watch which way the lens turns. Use the mirrors in order: each one breaks after two looks.

**The Tallyman.** The office, the Counting House (20 x 20). *Way in:* Clear the hall outside, or claim the elite area reward.
- Phase 1, Terms (100% to 65%). He sits. Ink bolts every 5 ticks. Twelve clauses are written on the floor; every 15 ticks he reads one out and those tiles strike, 3 ticks, 15 to 25.
- Phase 2, Interest (65% to 30%). He stands up. Every hit he lands adds 1 to his maximum hit. Burn a tally half in the grate (two in the room) to wipe it.
- Phase 3, Final Notice (below 30%). A clock starts: 90 ticks. Swings every 4 ticks and swaps between blade and ink every third hit, so you must swap wards. If the clock runs out he hits for everything you have, politely.
- He never moves unless you cannot reach him.
- *How to win:* Save the grate for phase 2, keep Prayer for phase 3. Best in slot kills him in about two minutes; a level 90 in made gear needs three and most of a bag of food.

**The Long Table** (after Settling Up): seven bosses in a row, one bag of supplies, no bank. Order: Broodmother, Red Nan, the Hollow King, Bess, Old Maud, Old Clinker, the Tallyman. Between fights you sit down and choose one of two courses: a meal, or a handicap that makes the reward better. First clear: a chair with your name on it.

**Combat feats:** six for each boss, 66 in all. Beat it once; ten times; under a set time; without being hit by its big move; with a style it guards against; and one silly one (Red Nan with a frying pan, the King in bronze, Old Maud without ear plugs, Old Clinker with only water, Oriel without looking at her).

---

## 10. Twenty-four skills, and how they feed each other

114 new things. "Feeds" lists the skills that want what this makes. Before: 38 links between skills. After: 171. Before: thirteen skills fed nothing. After: none.

**The chains that hold it together:**

- **Candles.** Cow, boar or bear fat (combat, Hunter) → tallow (Cooking) → candle (Crafting) → lamps, lanterns, beacons (Firemaking) → the dark places: Rootcellar, Ironback Deep, the Fen (Mining, Slayer) and chapels (Prayer).
- **Glass.** Sand and kelp (Fishing, beaches) → molten glass → vials (Herblore), jars (Hunter), lanterns (Firemaking), flasks (the Glassmoor), lenses and orbs (Magic).
- **Bellmetal.** The first two ores in the game, and shards from the drowned (Slayer) → bars (Smithing 78) → armour, tools (Woodcutting, Mining), arrows (Fletching), the barque (Sailing).
- **Silk.** Weavers (Slayer) → string (Crafting) → crossbows (Fletching), eelskin and wickwright gear (Ranged, Magic).
- **Supper.** Farming, Fishing, Hunter, Woodcutting and Mining → pies, stews and cakes (Cooking) → a boost for ten other skills.
- **The Hearth feast.** Sturgeon, boar, plum, syrup, bread and salt. Six skills in one dish, and the best food for the last three bosses.

**Level gaps.** The longest stretch with nothing new, before and after:

| Skill | Today | With this |
|---|---|---|
| Agility | 84 levels (after 15) | 14 |
| Defence | 59 (after 40) | 24 |
| Prayer | 56 (after 43) | 17 |
| Slayer | 54 (after 45) | 10 |
| Attack | 49 (after 50) | 15 |
| Ranged | 44 (after 55) | 15 |
| Magic | 40 (after 59) | 11 |
| Herblore, Farming | 37 (after 62) | 13, 17 |
| Cooking | 35 (after 45) | 12 |
| Runecraft, Thieving | 34 (after 65) | 13, 14 |

**Rates.** New methods were set against today's rates, worked out from the formulas in `actions.gd` without banking time. For reference: yew logs 85k to 112k XP an hour, iron 26k to 67k, coal 43k to 90k, sharks 112k to 120k, bandit pockets 63k to 206k, Agility 21.9k at every level.


### Attack

| Level | New thing | Where | How | Feeds |
|---|---|---|---|---|
| 20 | **The Pit** (after The Low Road) | Tallowgate | Ten ranked fighters, one at a time, then waves. Pays in marks: gloves, training blades, the sergeant's respect. | Strength, Defence, Ranged, Magic |
| 45 | **Special attacks** | eight weapons | A second orb: 100 energy, 10 back every 30 s. Toll (stun), Splinter (bleed), Quench (heavy, slow), Served (two hits), Stoop, Refract, Last Word, and the Kingsblade gets Hunger (heals half the damage). | Strength, Ranged |
| 60 | **Bellmetal, shard and beyond** (after Old Maud) | made and dropped | Six melee weapons between 45 and 85. Today there is nothing after 50. | Smithing, Crafting |

### Hitpoints

| Level | New thing | Where | How | Feeds |
|---|---|---|---|---|
| 30 | **Poison, burns and cold** | from region 5 up | Reasons to carry an antidote, a cooling draught and a scarf. | Herblore, Crafting |
| 40 | **Hot springs** (after Under Pressure) | the Kettle Hills | Free healing, and 5 extra Hitpoints for 10 minutes. | Slayer |
| 85 | **The feast** | see Cooking | The best healing in the game takes six skills. | Cooking |

### Mining

| Level | New thing | Where | How | Feeds |
|---|---|---|---|---|
| 1 | **Clay and limestone** | river bank, East Bank, Tallowgate pit, Kettle quarry | Clay 1 (5 XP) for pots and dishes. Limestone 12 (26 XP): one block, one stone brick with a chisel. Both can only be bought today. | Crafting, Cooking, Construction |
| 10 | **Thunderstones** | one random rock in the world, every 45 to 75 minutes | A storm, a flash on the map, a hint from Gaffer Bly. Five layers, 40 to 200 XP a chip. Gives star dust to spend at Maelis. | Runecraft, Magic |
| 26 | **Salt pans** | Coconut Key | 34 XP. Salt preserves fish and meat. | Cooking |
| 40 | **Ironback Deep** (after The Canary Club) | under Ironback | Levels 1 to 3. Fine essence at 40 (1.6 times the Runecraft XP). The coal sack from Tilda holds 24 coal. | Runecraft, Smithing |
| 60 | **Relic digs** (after Water, Water) | the Glassmoor | 45 to 140 XP a scrape. Finds are cleaned with Crafting and given to the museum. | Crafting, Museum |
| 72 | **Bell shards** (after Old Maud) | the drowned abbey, at low water | 110 XP. Also dropped by the drowned. | Smithing |

### Strength

| Level | New thing | Where | How | Feeds |
|---|---|---|---|---|
| 25 | **Tug of war with an ogre** (after Dinner for One Ogre) | the ogre hills | Once a day. You lose until Strength 50. Grumbold keeps score. | Quests |
| 38 | **Boulders and gates** | 8 sites | Shove open a short cut: 38, 47, 60, 70. | Agility, Mining |
| 60 | **Heavy weapons that use Strength** | dropped | Tollhammer 60, clinker maul 75. | Attack |

### Agility

| Level | New thing | Where | How | Feeds |
|---|---|---|---|---|
| 1 | **Fenn's ribbons** | Fenn's Course | 1 to 3 a lap. Buys the runner's set: six pieces, each cuts run cost by 5%. | Quests |
| 10 | **Twenty short cuts** | everywhere | One in each region at about 12, 22, 34, 46, 58, 70 and 82. Some need the bridge mended first (Construction). | Construction, Slayer |
| 30 | **Tallowgate rooftops** (after The Low Road) | Tallowgate | 9 obstacles, 420 XP a lap, about 42 s: 36k XP an hour. Today every level from 1 to 99 is the same 21.9k course. | Thieving |
| 52 | **The geyser steps** (after Under Pressure) | the Kettle Hills | 8 obstacles timed to eruptions, 720 XP a lap, about 50 s: 52k XP an hour. | Mining |
| 72 | **The tide run** (after The Low Road) | the Low Road at spring tide | Hearthmoor to Tallowgate before the water, with letters. 1,300 XP a run, about 75 s, and a tip: 62k XP an hour. | Sailing |
| 85 | **Down the up tower** (after Water, Water) | the Inverted Tower | 12 obstacles, 1,500 XP a lap, about 70 s: 77k XP an hour. | Magic |

### Smithing

| Level | New thing | Where | How | Feeds |
|---|---|---|---|---|
| 22 | **Charcoal instead of coal** (after Smoke Without Fire) | anywhere you smelt | One charcoal counts as one coal. | Firemaking |
| 23 | **Boots for every metal** | any anvil | Iron 23, steel 38, cobalt 58, verdite 78, bellmetal 84, sunsteel 93. Two bars. Today the only boots in the game are leather. | Defence |
| 40 | **The Great Kettle** (after Under Pressure) | Kettlebeck | Keep the pour between two marks: heat with coal, cool with water. 28 bars take 70 s and give 1.5 times the anvil XP per bar: 81k an hour with steel, 135k with verdite. You keep the casting. | Mining, Firemaking |
| 78 | **Bellmetal** (after Old Maud) | the Great Kettle | 4 copper, 4 tin and 1 bell shard make a bar (55 XP). Bellmetal gear is levels 80 to 92 to forge and level 60 to wear. | Attack, Defence, Woodcutting, Mining |
| 90 | **Clinker plate** (after A Watched Kettle) | the Great Kettle | A clinker core from the boss plus 3 sunsteel bars. Level 75 to wear. | Defence, Strength |

### Defence

| Level | New thing | Where | How | Feeds |
|---|---|---|---|---|
| 30 | **Weak points** | every new monster | Monsters now have a style they hate and one they shrug off, so a second set of gear is worth owning. | Ranged, Magic |
| 40 | **Hold the gate** (after The Low Road) | the Pit | A 5-minute defence event: keep three doors shut. Defence XP without killing anything. | Construction |
| 60 | **Two more armour tiers** (after Old Maud) | forged | Bellmetal 60 and clinker 75, plus boots for every metal. | Smithing |

### Herblore

| Level | New thing | Where | How | Feeds |
|---|---|---|---|---|
| 22 | **Potions for other skills** | anywhere | Miner's draught 22 (mossleaf, mole claw: +3 and 10% Mining). Stinkbait 26 (bitterwort, frog spit: more rare catches). Plant tonic 31 (silverthyme, charcoal: cures a sick crop). | Mining, Fishing, Farming |
| 34 | **Antidote** | anywhere | Bitterwort and a leech. Needed from the Fen onwards. | Hitpoints |
| 56 | **Greater potions** (after The Witch Is Not In) | anywhere | Greater attack 56, strength 64, defence 70: +5 and 15%. Second ingredients: hag hair, slag salt, beetle ichor. | Attack, Strength, Defence |
| 58 | **Cooling draught** | anywhere | Silverthyme and rime dust. Halves fire and heat for three minutes. You will want it on Cinder Isle, in the Kettle and on the Glassmoor. | Defence |
| 78 | **Bell tonic** (after Old Maud) | anywhere | Ghostfern and bell dust. Heals 15% and lifts Defence, lowers Attack. | Defence, Hitpoints |
| 86 | **Night eye** (after The Lady Who Looked) | anywhere | Starwort and viper venom. +6 and 15% Ranged and Magic. | Ranged, Magic |

### Fishing

| Level | New thing | Where | How | Feeds |
|---|---|---|---|---|
| 42 | **Trawling** (after The One That Got Away) | from your boat | Two nets, a tide and a hold. 60 to 140 XP a haul for Fishing and half that for Sailing. | Cooking, Sailing, Crafting |
| 46 | **Eels** (after Mind the Gap) | the Sallowfen | 95 XP. Heals 13. The skin makes armour. | Cooking, Crafting |
| 52 | **Squid** (after Keeping the Light) | foot of the Gull Rock light, after sunset | 88 XP. Ink for scrolls and maps. | Magic, Crafting |
| 56 | **Fen pike** (after Mind the Gap) | the west mere | 105 XP. Heals 16. Old Pike says they are cousins. | Cooking |
| 66 | **Sturgeon** (after Peace and Quiet) | Frostholm | 115 XP. Heals 18. | Cooking |
| 88 | **Moonfish** (after The One That Got Away) | the Cinder Sea | 140 XP. Heals 24, the best single bite in the game. | Cooking |

### Ranged

| Level | New thing | Where | How | Feeds |
|---|---|---|---|---|
| 25 | **Wren's challenge** | Hearthmoor | Moving targets, 60 s, a score board with your name under hers. | Fletching |
| 40 | **Crossbows** | made | One-handed, slower, heavier. Yew 40, bog oak 60, the Last Word 85. | Fletching, Smithing |
| 60 | **Eelskin and glasswing** | made | Level 60 and 75 armour. | Crafting, Hunter |
| 65 | **Heron bow and glass bow** | dropped | Reed stalkers (1 in 256) and Oriel (1 in 40). | Slayer |

### Thieving

| Level | New thing | Where | How | Feeds |
|---|---|---|---|---|
| 28 | **Chests and locks** | every dungeon | Sewer 28, vault 45, Cove 55, Old Works 64, tower 76. Lockpicks help. | Crafting |
| 36 | **New pockets** | the mainland | Wick thief 32, watchman 50, Provost's clerk 62, foundry inspector 70, raider 76, bailiff 85. | Smithing, Farming |
| 38 | **Red Nan's vault** (after Honour Among Thieves, Mostly) | Bandit Hollow | A solo heist in four rooms, 3 minutes. The deeper you go before you leave, the better the bag. 70k XP an hour at 38, 210k at 85, about the same as bandit pockets but with loot. | Agility |
| 45 | **Quiet clothes** (after One Careful Owner) | the Snuff | Five pieces bought with heist tokens. Each adds 3% to success. A full set doubles pickpocket loot. | Quests |
| 50 | **Wall safes** (after One Careful Owner) | Tallowgate | Listen for the click: three numbers, higher or lower. Each house once every 10 minutes. | Crafting |

### Cooking

| Level | New thing | Where | How | Feeds |
|---|---|---|---|---|
| 24 | **Pasties, pies and stews that lift other skills** | any range | Miner's pasty 24 (+3 Mining), trapper's stew 28 (+3 Hunter), gardener's pie 34 (+3 Farming), builder's breakfast 36 (+3 Construction), flapjack 40 (+3 Agility), chowder 46 (+3 Sailing and Fishing), blackberry tart 52 (+4 Thieving), thinking cake 66 (+3 Runecraft). | Mining, Hunter, Farming, Construction, Agility, Sailing, Fishing, Thieving, Runecraft |
| 30 | **Brewing** | the inn cellar, your cellar | Ale 30, cider 38, smith's stout 56 (+4 Smithing, -2 Attack). Barrels take an hour. | Smithing, Strength |
| 35 | **Crumb's kitchen** (after An Evening at Crumb's) | Tallowgate | Two-minute order rushes, ingredients supplied. 70k to 130k XP an hour. Counts towards oven mitts. | Attack, Ranged, Magic |
| 48 | **New fish and meat** | any range | Boar 18, rabbit 27, eel 48, pike 58, sturgeon 68, moonfish 90. Closes the 35-level hole after swordfish. | Hitpoints |
| 85 | **Hearth feast** | any range | One dish from six skills: sturgeon, boar, plum, syrup, bread and salt. Four portions, each heals 22 and restores 10 Prayer. | Hitpoints, Prayer |

### Prayer

| Level | New thing | Where | How | Feeds |
|---|---|---|---|---|
| 5 | **Votive candles** | every chapel | Light one before you offer bones: +20% XP for 5 minutes. | Crafting, Firemaking |
| 15 | **The ossuary** (after Rest in Pieces) | the Ashfields | 3 times buried XP. You can be attacked on the way. | Slayer |
| 30 | **Names for the nameless** (after Rest in Pieces) | the Ashfields | Match a name plate to a headstone from three clues. 400 to 1,500 XP, one new grave every 20 minutes. | Quests |
| 46 | **Six new prayers** (after Old Maud) | learned from quests | Steady Hand 46, Second Wind 52, Stalwart 60 (+20% Attack, Strength, Defence), Far Sight 64 (+20% Ranged, Defence), Deep Lore 68 (+20% Magic, Defence, 4% spell damage), Open Account 82 (a tenth of the damage you deal comes back as Prayer). | Cooking, Thieving, Attack, Ranged, Magic |

### Crafting

| Level | New thing | Where | How | Feeds |
|---|---|---|---|---|
| 5 | **Candles** | any fire | Tallow (render fat on a range) and thread. Beeswax candles at 35, grave candles at 52. | Firemaking, Prayer, Mining, Quests |
| 8 | **Pottery** | Hesk's wheel, Tallowgate | Clay into pots (8), pie dishes (14), crocks (30). Fire them in a furnace. | Cooking |
| 12 | **Glassblowing** (after Keeping the Light) | any furnace | Sand and kelp ash. Vials 12, jars 20, lantern glass 34, flasks 40, lenses 49, orbs 62. | Herblore, Hunter, Firemaking, Magic |
| 24 | **Rings worth wearing** | any furnace | Sapphire to diamond rings, then starstone at 80. They do nothing until enchanted with Magic. | Magic |
| 62 | **Eelskin and wickwright gear** (after What the Spiders Kept) | anywhere | Eelskin 62 to 68 (level 60 Ranged). Wickwright robes 64 to 70 (cloth, spidersilk, beeswax; level 60 Magic). Glasswing 78 to 84. | Ranged, Magic |

### Firemaking

| Level | New thing | Where | How | Feeds |
|---|---|---|---|---|
| 20 | **Lamplighting** (after The Night Shift) | Tallowgate | 24 lamps, a ladder each, one candle each, about 150 s a round. 40 + 1.5 x level XP a lamp: 40k XP an hour at 20, 108k at 99, for candles instead of logs. | Agility, Crafting |
| 22 | **Charcoal kilns** (after Smoke Without Fire) | Greyoak, the Tor | 8 logs in, 8 charcoal out, 60 s of tending. | Smithing |
| 35 | **Smokehouse** | the docks, Frostholm | Smoked fish and meat heal 2 more and are eaten in 2 ticks instead of 3. | Cooking, Hitpoints |
| 45 | **The nine beacons** | one per region from the Vale to the Glassmoor | Climb up, lay 5 logs, light it, keep it fed. The next beacon must be lit before the last goes out. A full chain is 40,000 XP and lights the sky. | Agility, Woodcutting |
| 68 | **Bog oak and petrified logs** | anywhere | Bog oak 68 (262 XP), petrified 88 (350 XP). | Woodcutting |

### Magic

| Level | New thing | Where | How | Feeds |
|---|---|---|---|---|
| 7 | **Enchanting** (after A Stick with Notches) | anywhere | Sapphire 7, emerald 27, ruby 49, diamond 57, starstone 80. Turns plain jewellery into the kind that does something: recall, recoil, luck. | Crafting |
| 18 | **Household spells** | anywhere | Kindle 18 (light anything from 9 tiles), Fill 28 (fill every vessel you carry), Beckon 33, Rootsnare 36, Mend 58 (repairs shard gear with sand). | Firemaking, Herblore, Cooking |
| 37 | **Seven more teleports** (after A Stick with Notches) | anywhere | Tallowgate 37, Ashfields 42, Stiltwick 46, Frostholm 52, Kettlebeck 56, Lantern Wells 64, the Last Straw 72. Each comes from that region's main quest. | Quests |
| 45 | **Scrolls and tablets** (after Keeping the Light) | your study | Paper (reeds), ink (squid) and runes: put a teleport on a scroll for later. | Crafting, Fishing |
| 62 | **The great spells** (after The Lady Who Looked) | anywhere | Gale 62 (hits 18), Torrent 68 (20), Landslip 74 (22), Wildfire 80 (24), Foreclose 88 (28). Need star runes. Foreclose needs bond runes. | Runecraft, Slayer |

### Fletching

| Level | New thing | Where | How | Feeds |
|---|---|---|---|---|
| 14 | **Floats and handles** | anywhere | Fishing floats 14 (10% better catch, wear out), tool handles 33 and 63 (fit to an axe or pickaxe: 5% and 8% faster). | Fishing, Woodcutting, Mining |
| 26 | **Trap triggers and garden stakes** | anywhere | Triggers: traps last twice as long. Stakes: one more vegetable from every patch. | Hunter, Farming |
| 46 | **Crossbows and bolts** | anywhere | Yew crossbow 58, bog oak crossbow 74. Bolts from arrowtips, shafts and feathers: steel 39 up to shard 88. Leaves the shield hand free. | Ranged |
| 60 | **Staves** | anywhere | Carve the wood for every staff above level 30. | Magic |
| 80 | **Top arrows** (after Old Maud) | anywhere | Bellmetal arrows 80, shard arrows 90. | Ranged |

### Woodcutting

| Level | New thing | Where | How | Feeds |
|---|---|---|---|---|
| 1 | **Magpie nests** | every tree | 1 in 128 per log at level 1, 1 in 80 at 99. A nest holds a seed, a ring, or a treasure scrap. | Farming, Crafting, Treasure |
| 45 | **Tap maples for sap** | Greyoak, snow pines excepted | Bucket on a maple, 60 XP, ready again in 90 s. Four buckets boil down to a jar of syrup. | Cooking |
| 60 | **Bellmetal axe** | made | A seventh axe tier. 10% faster than sunsteel. | Smithing |
| 68 | **Bog oak** (after Mind the Gap) | Sallowfen | 210 XP a log. Dig the trunk out first with a spade (Mining 20), then 6 to 10 logs. Fills the gap between yew 60 and elder 75. | Construction, Fletching, Firemaking, Sailing |
| 88 | **Petrified trees** (after Water, Water) | the Glassmoor | 300 XP and 60 Mining XP each. Cut with a pickaxe in hand and an axe in the bag. | Fletching, Magic |

### Runecraft

| Level | New thing | Where | How | Feeds |
|---|---|---|---|---|
| 15 | **Maelis's cupboard** (after Do Not Open the Cupboard) | Hearthmoor | Nine doors, nine altars, no walking. Roughly triples early XP an hour. | Magic |
| 20 | **Essence satchels** | from Maelis, sewn with Crafting | Hold 6, 12 and 20 extra essence at levels 20, 45 and 70. | Crafting |
| 30 | **Paired runes** | at an altar, holding the other rune | Fog (air and water), silt (water and earth), ember (earth and fire), one item that counts as both. | Magic |
| 75 | **Star altar** (after The Lady Who Looked) | the Glassmoor | 14 XP each. Star runes for the great spells. | Magic |
| 88 | **Bond altar** (after Settling Up) | the Forfeit | 18 XP each. The only altar that asks you to sign for them. | Magic |

### Slayer

| Level | New thing | Where | How | Feeds |
|---|---|---|---|---|
| 25 | **Sergeant Holt** (after The Low Road) | Tallowgate | Second master: levels 25 to 80. Better points. Third master at the Last Straw from combat 90. | Attack, Ranged, Magic |
| 30 | **Eight new creatures that need Slayer** | five regions | Fen hag 30, reed stalker 50, dust wraith 55, glass viper 62, Ember Matriarch 70, lens sentinel 72, mirrorling 78, debt wraith 80, iron auditor 90. Each drops one thing nothing else does. | Herblore, Fletching, Crafting, Magic |
| 35 | **Rhea's helm and blocks** (after Rhea's Last Contract) | Captain Rhea | +15% on your assignment, two blocked creatures, longer assignments, boss assignments. | Crafting |
| 40 | **Trophies** | your house | 1 in 200 from each assigned creature. Mount them for a small bonus against that creature. | Construction |

### Farming

| Level | New thing | Where | How | Feeds |
|---|---|---|---|---|
| 12 | **Bushes** | 5 sites | Blackberry 12, cranberry 36, juniper 48. Pick, and they grow back. | Cooking, Herblore, Crafting |
| 15 | **Trees** | 6 sites | Oak 15, willow 30, maple 45, yew 60, elder 75. 30 to 90 minutes to grow; 480 to 11,000 XP in one go when you check them, then chop. | Woodcutting |
| 20 | **Beehives** (after The Goose Problem) | Millbrook, then 3 more | Honey and wax every 15 minutes. 180 XP. | Cooking, Crafting, Prayer |
| 27 | **Fruit trees** | 5 sites | Apple 27, plum 42, quince 57. 1,200 to 6,000 XP, then six fruit a day. | Cooking |
| 28 | **Hops and barley** | Tallowgate orchard, Kettle slope | For ale and stout. | Cooking |
| 72 | **Ghostfern and starwort** (after The Witch Is Not In) | any herb patch | Ghostfern 72, starwort 82. Two new herbs for the top potions. | Herblore |

### Construction

| Level | New thing | Where | How | Feeds |
|---|---|---|---|---|
| 12 | **Mend jobs** (after A Stick with Notches) | boards in five towns | Go to a house, mend 3 to 6 things with the right plank. Three times the XP per plank of building at home, and people remember your name. | Woodcutting |
| 20 | **Mend the world** | 9 fixed sites | Bridges, steps and walkways that stay mended: Stiltwick path 20, Fenn's bridge 28, Ashfields stair 44, the Tor lift 61, the Glassmoor awnings 72. Each is a short cut. | Agility |
| 30 | **Upstairs** (after Good Bones) | your house | Trophy hall 30 (shows your collection log), attic 42, menagerie 48 (pets walk about), greenhouse 52 (two patches), cellar 57 (barrels), observatory 74. | Farming, Cooking, Magic, Pets |
| 84 | **Bog oak and petrified furniture** (after Good Bones) | your house | The last tier: a feast table 84, a jewelled wardrobe 88 (worn sets, one click), a hearth 92 (Brenna's, if you asked her). | Cooking |

### Hunter

| Level | New thing | Where | How | Feeds |
|---|---|---|---|---|
| 17 | **Fox trails** | Greyoak | Follow 4 to 6 prints, choose the right bush. 90 XP. Fox brushes for the wardrobe and a hood. | Crafting |
| 27 | **Ferreting** | the warrens north of town | The ferret you can already catch goes down one hole and rabbits come out of another. 70 XP and a rabbit. | Cooking, Crafting |
| 36 | **Nest boxes** | six posts across the world | Build a box (plank), bait it with seed, come back in 20 minutes. 280 XP and nests. | Farming, Treasure |
| 52 | **Wisps in jars** (after Will and the Wisp) | the fog edge | 160 XP. A wisp lights a lantern for ever. | Firemaking, Magic, Crafting |
| 74 | **Glass beetles** (after Water, Water) | the Glassmoor | Box trap baited with sugar. 310 XP and plates for glasswing armour. | Crafting, Ranged |

### Sailing

| Level | New thing | Where | How | Feeds |
|---|---|---|---|---|
| 15 | **Contraband runs** (after Fair Trade) | the Cove | Double pay, half the time, and a customs boat behind you. | Thieving |
| 20 | **Three southern ports** (after The Low Road) | the Narrows | Tallowgate harbour 1, Stiltwick landing 25, the Last Straw jetty 70, with 12 new charting spots. | Farming, Cooking |
| 30 | **Bottles** (after Duchess and the Shinies) | floating anywhere | A treasure scrap that can only be followed by boat. | Treasure |
| 42 | **Trawling** (after The One That Got Away) | any sea | See Fishing. The crew sings if you fill the hold. | Fishing |
| 50 | **Sea beasts** (after Fair Trade) | four spots | Bring a deck crossbow (Fletching 60, Smithing 55). Reel, shoot, steer. Drops scales for greater defence potions. | Ranged, Herblore |
| 80 | **The barque** (after Old Maud) | Merrin | Fifth hull. Bog oak and bellmetal. Six cargo. | Construction, Smithing |

---

## 11. Goals beyond quests

### 11.1 What is on offer, by how long you have

| You have | You can |
|---|---|
| 5 minutes | light the Row, finish an odd job, check the hives and nest boxes, one bout in the Pit, one round of Wren's challenge, one treasure step |
| an hour | an easy quest, a Slayer assignment, a tier of easy area tasks, a run of the vault, ten kills of a boss you can beat, a new shortcut |
| an evening | a hard quest and the region behind it, a set of armour, a treasure hunt from scrap to reward, the full beacon chain |
| a week | hard area tasks for one region, a unique from a boss (1 in 25 to 1 in 100), 400 dishes for the third mitts, level 60 to 75 in something |
| a season | all 42 quests, 170 log slots, the Tallyman 25 times, the Neighbour's cape, the first few 99s, a pet |

At any moment at least three of these are half finished. That is the test of the design.

**Rough hours, my estimate:** quests about 20 hours of play once you have the levels; easy area tasks 5, medium 15, hard 40, elite 60; 200 log slots about 200; a 99 in most skills 100 to 200. Agility to 99 falls from 595 hours to about 184.

### 11.2 Area tasks

Ten areas, four tiers, 194 tasks, listed under each region. Talk to the person named to claim. A tier needs the one before it.

| Tier | Meant for | Pays |
|---|---|---|
| Easy | levels 1 to 35 | Good advice (1,000 XP in a skill you choose), 1,000 coins, a perk |
| Medium | 30 to 60 | Sound advice (5,000), 5,000 coins, a perk |
| Hard | 55 to 80 | Excellent advice (15,000), 20,000 coins, a perk |
| Elite | 80 and up | Advice you will actually take (50,000), 100,000 coins, a perk |

### 11.3 Forty-eight treasure steps


**Shiny**

| Kind | What it says | Answer |
|---|---|---|
| Riddle | I turn all day and never travel. I eat wheat and never grow. | Search the millstone, Millbrook |
| Riddle | Everybody hits me and I have never complained. | Search a training dummy, Hearthmoor |
| Quote | "She smells faintly of cinnamon." | Talk to Baker Marla |
| Quote | "He has all ten fingers, and he is proud of it." | Talk to Bram |
| Quote | "Always stretching." | Talk to Fenn |
| Drawing | A fountain with a cross to its north-east | Dig on the grass behind the Exchange desk |
| Drawing | Three tents round a fire, cross by the banner | Dig in Snibtown |
| Compass | Cold, warm, hot | Dig at one of eight spots in the Vale and Greyoak |
| Errand | Old Pike wants something he did not catch himself. | Bring him a cooked trout |
| Errand | The Reeve is hungry. Leave it on the step. | Put bread on the Hall doorstep |
| Dress up | Wear a red cape and bow to somebody with horns. | Bow to a cow, Millbrook |
| Dress up | Look like a wizard. Fail to impress one. | Apprentice hat and robes, wave at Maelis |

**Shinier**

| Kind | What it says | Answer |
|---|---|---|
| Riddle | I have a face at the top, a light in my head, and one friend, who eats wicks. | Search the lamp room, Gull Rock lighthouse |
| Riddle | I was born a tree, I died a boat, and I have been doing nothing about it since. | Search the hull at Saltwhistle Docks |
| Quote | "You did not hear them coming." | Talk to Sable |
| Quote | "Turns logs into planks, and fingers into stories." | Search the sawmill, Timber Yard |
| Knock | Long, short, long, long | Knock on the Vale Door. Take what is on the mat |
| Sum | Lamps on the Row, times stars on Grumbold's first rock, steps south of the Great Candle. | 6 x 1 = 6 steps south of the Candle. Dig |
| Compass | Cold, warm, hot | Dig at one of ten spots across Tallowgate, the East Bank and the Fen |
| Errand | Quiet Colm (or whoever cooks for Red Nan) needs a decent pie. | Gardener's pie |
| Dress up | Come as a spider's idea of a snack. | Wear nothing but silk (a silk cape), dance in the Rootcellar |
| Drawing | A bridge, a door in a wall, and a cat with a bell | Dig by the canal, Tallowgate |
| Errand | His Excellency requires a hat. | A tiny crown will do; so will a thimble (Crafting 30) |
| Bottle | A chart with one rock and a rude drawing of Bess | Sail to the Singing Stack and use the salvage hook |

**Shiniest**

| Kind | What it says | Answer |
|---|---|---|
| Riddle | I have been ringing for ninety years and nobody has answered. | Search the rope in the drowned abbey, low water |
| Riddle | You can see through me. That is not the same as opening me. | Knock on the glass Door, the Glassmoor |
| Quote | "It has a molten heart." | Kill a Basalt golem; it drops the next scrap |
| Guard | Dig where the Beast slept. | Greyoak, under the oldest oak. Two husks and a black bear are sitting on it |
| Knock | The knock Hesper scratched under her own step | Go under the hut as a frog, read it, then use it on the fen Door |
| Sum | Years on the notched stick, minus the Reeve's candles, minus the letters Model Nine posted, forget the minus sign. | 349 - 21 - 400 = -72. 72 steps east of Kettlebeck's west gate |
| Dress up | Dress for the Jarl's party. Make no sound at all. | Lynx cloak, no boots, "shh" emote in the Quiet Hall |
| Compass | Cold, warm, hot | Dig at one of twelve spots, any region up to the Glassmoor |
| Errand | Miss Finch would like a proper doorstop. | Bring her a stone brick you cut yourself |
| Slide | A picture cut in 24 squares and shuffled by a magpie | Solve the slide puzzle |
| Bottle | A star map of the Frozen Reach | Sail to the North Star chart spot at night |
| Riddle | Every day I hold up the whole sky. Every night I hold up the lights. Nobody has ever asked how my back is. | Search the Great Candle's bracket, Tallowgate |

**Unreasonably shiny**

| Kind | What it says | Answer |
|---|---|---|
| Riddle | He sat here for three hundred years, or an hour. | Search Mr. Quill's bench |
| Riddle | Everything in me is fake except what you gave me. | Search your own newest case in the museum |
| Quote | "He has forgotten everything but hunger." | Beat the Hollow King with an empty stomach: do not eat during the fight |
| Knock | Five knocks. The Doors only take four. | Knock four on any Door, wait for the Doorkeeper to say "And?", then knock once more |
| Guard | Dig on Lot 9. | The Forfeit. A repossessor is standing on it |
| Sum | Take the vault code. Take away page seven's mistake. Take away the ringers. | 417 - 10 - 2 = 405. Lot 405, the Forfeit |
| Dress up | Be the Hollow King, badly. | A crown of any kind, a cape and a bronze sword, "cry" emote in his crypt |
| Errand | Brenna would like something cold. | Rime dust, wherever you left her |
| Compass | Cold, warm, hot | Dig at one of sixteen spots, anywhere, including the sea bed from your boat |
| Slide | Two pictures, one frame | Solve the double slide puzzle |
| Bottle | A map with nothing on it but TURN BACK | Sail to the Edge of the Map and do not |
| Riddle | I was first and I was fake. | Search the empty case of the First Candle |

### 11.4 Pets

| Pet | From | What it is |
|---|---|---|
| Dot | The Broodmother, 1 in 900 | a very small Broodmother |
| Baron | Red Nan, 1 in 900 | a magpie who works for Nan |
| Ozzy | The Hollow King, 1 in 700 | a small hollow king with a paper crown |
| Left | One-Boot Bess, 1 in 800 | a boot. It follows you |
| Little Yawn | Jarl Hroald, 1 in 700 | a sleepy snowman |
| Cinder | The Ember Matriarch, 1 in 650 | an ember hatchling |
| Squeak | His Excellency, 1 in 900 | a page to His Excellency |
| Ding | Old Maud, 1 in 700 | a handbell on legs |
| Pilot | Old Clinker, 1 in 650 | the smallest flame Brenna would let go |
| Twinkle | Oriel Vane, 1 in 600 | a lens with an eyelid |
| Blot | The Tallyman, 1 in 500 | an ink spot with ambitions |
| Twig | Woodcutting | a stick insect that thinks it is a log |
| Pebble | Mining | a rock biter who has not learned to bite |
| Bubble | Fishing | a crab on a string |
| Bolt | Hunter | a rabbit with a very straight face |
| Management | Farming | a gosling. It has the look |
| Tink | Smithing | an anvil the size of a cat |
| Bobbin | Crafting | a ball of wool that rolls after you |
| Crumbs | Cooking | a pie with feet |
| Quiver | Fletching | a hedgehog |
| Ribbit | Herblore | not a witch, probably |
| Pocket | Runecraft | a paper imp from the cupboard |
| Glim | Firemaking | the marsh light, if it chooses to stay |
| Ribbon | Agility | a stoat |
| Alibi | Thieving | a ferret |
| Nail | Construction | a very small ghost of Miss Finch's cat |
| Admiral | Sailing | the gull |

---

## 12. Build order

Sizes: S under 100 lines, M up to 600, L up to 2,000, XL more, counting models, sounds and tests. The estimates for region packs assume the rows and grey boxes here are used.

**Round 0. The shared pieces** (one builder, first, L)
1. `common` pack from `common.gd` and `items_common.json`, with models and icons. Six new item shapes are needed (crossbow, bolt, maul, sabre, lantern, sack); the rest are today's shapes in new colours. M
2. Combat keys, crossbows, special attacks, conditions, ring effects, six prayers. M
3. Quest journal and quest-complete window for any quest (see part 13). S
4. Rare drop message, kill counts, collection log window. M
5. Treasure hunt steps, odd jobs board. M

**Round 1. The first evening** (three builders side by side)
- Vale: the Hall, the inn, Pip, the goose, beehives, the first three quests' new endings, Old Pike, the ghost upstairs, the cupboard. L
- Tallowgate and the Low Road: city, Underwick, Pit, lamps, museum, Crumb's, five quests and the road. XL
- Greyoak and the East Bank: Snibtown, postboxes, Rootcellar, Ironback Deep, the vault, six quests, two bosses. XL

After round 1 the player has all 12 quests of the first wave and nine of the 15 in the second. **This is the round that changes how the game feels.** If only one round is ever built, build this one.

**Round 2. The middle** (three builders)
- The Ashfields: ossuary, King's Road, King's new moves. M
- The Sallowfen: Stiltwick, abbey, Old Maud, bellmetal, herbs. XL
- The Four Seas: glass, lighthouse, Bess, Frostholm village, the Jarl, lava tubes, the Matriarch. XL

**Round 3. The top** (three builders)
- Kettle Hills: foundry, geyser steps, Old Clinker, Model Nine. XL
- Glassmoor: digs, tower, Oriel, star altar. XL
- The Forfeit: arrears, Counting House, Tallyman, Final Demand, Settling Up, A Letter, Late. XL

**Round 4. The finish** (one or two builders, L)
Pets, capes, combat feats, elite scraps, Long Table, beacons, thunderstones, everybody's new lines after every quest.

**Why Tallowgate first and not more of the old island:** the biggest single sign of a demo is that you can see the edge of it from the start. A second town that is 47 seconds away, bigger than the first and full of people with their own problems, answers that before any other system does.

**Check after each round:** every quest played from start to finish by the pack's `test()`; the reach test; every new item made, dropped or sold somewhere; and one person who has not seen it plays for an hour and says what they want to do next. If they cannot name three things, the web has a hole.

---

## 13. Things I found on the way

In the released game:
1. **Marla's reward is not real.** After A Cake for the Reeve she says to use her ranges, but they always worked. Fix in the cake quest's new version.
2. **Agility never improves.** 105 XP a lap, about 17 seconds, at every level.
3. **Gold rings do nothing**, and leather boots are the only boots.
4. **High monsters cannot hit armour.** See 7.1.
5. The maple's examine text says it would make good syrup. It should.

In the new engine (as it stood on 21 December, about 23:58):
6. **The quest windows only know the three old quests.** `windows.gd`, `quest_complete()` looks up the picture in a list of three and stops with an error for any other quest. `open_quest()` reads `d.reward`, which new rows do not have. Use `row.icon`, `Quest.reward_lines(id)`, `Quest.journal(id)` and `Quest.needs(id)`. I fixed my copy with three small edits and all 42 then finished cleanly.
7. **Empty ground on the surface shows the sea through it.** The hole for the Inverted Tower looks like a round pond. It needs its own pit model, or a dark floor under the opening.
8. `class_name` in a pack file is not found until the editor has scanned the project. Use `preload` in packs.
9. The check for "items with no way to get them" does not look at `rare` drops from monsters that are not on the map yet, so expect it to complain until all regions are in.

---

## 14. Sources and limits

**Outside sources used**, all read through search results because pages could not be opened from here: PC Gamer ([review](https://www.pcgamer.com/old-school-runescape-review/), [tour](https://www.pcgamer.com/touring-old-school-runescape-where-2007-never-ended/), [Brighter Shores](https://www.pcgamer.com/games/mmo/brighter-shores-is-a-runescape-successor-with-lots-of-professions-and-little-wonder/)), [TechRadar](https://www.techradar.com/gaming/old-school-runescape-has-officially-taken-over-my-life-and-i-deeply-regret-not-trying-it-out-sooner), [GamesRadar](https://www.gamesradar.com/games/mmo/there-isnt-fomo-and-your-progress-matters-an-mmo-migration-turns-to-revelation-for-some-with-a-world-of-warcraft-horde-becoming-a-wave-of-runescape-enjoyers/), [The Escapist](https://www.escapistmagazine.com/news-old-school-runescape-jagex-interview/), [NME](https://www.nme.com/features/gaming-features/runescape-interview-25-years-old-school-rebirth-3927966), [CGMagazine](https://www.cgmagonline.com/interviews/runefest-2026-old-school-runescape/), [TheGameNarrative](https://thegamenarrative.com/2025/09/13/interview-mod-ash/), Jagex ([new player guide](https://secure.runescape.com/m=news/new-player-guide-what-do-i-do-in-old-school-runescape?oldschool=1)), the OSRS Wiki pages linked above, [quest list](https://oldschoolrunescape.org/quests/), [Steam reviews of Brighter Shores](https://steamcommunity.com/app/2791440/reviews/?browsefilter=toprated), [Melvor Idle review](https://reviewsbysupersven.com/melvor-idle/).

**Where sources disagree:** the number of combat achievements (551 or 655 by different guides) and whether free quests number 24 or 25. I used the newest figure and said which.

**What I looked for and did not find:** a published study of why RuneScape players stay; a developer explaining drop rates in writing; the free map's size in tiles; the full text of the Mod Ash interview.

**Measured here:** everything about Hearthmoor. Fights were run 25 times each in the released version and 12 each in the new engine. XP rates are from the formulas and leave out banking and walking.

**My judgement:** every number, name and rule in the design, the ranking, the hours, and the build order.
