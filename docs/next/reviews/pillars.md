# What OSRS offers its players, compared with Hearthmoor

Facts about Hearthmoor come from reading the code or from runs in a private copy (`audit/copy_pillars`, `tests/probe.gd`).
Facts about OSRS come from web search summaries; the pages themselves could not be opened, so exact figures should be checked there.
How much each thing is worth, and the ranking, are judgement.

## Short version

Hearthmoor has nearly every system OSRS starts with. What it lacks is what comes after the first few hours: goals, stories, fights worth repeating and loot worth chasing.
Three quests take under 10 minutes, one boss gives up his only special drop in about 40 minutes, gear stops at level 50 and Slayer at 45.

## Measurements

### Quests, played back to back
Level 60 character in cobalt armour, walking everywhere, no teleports. Talking was skipped and Hitpoints were topped up, so real play is longer.

| Point reached | Minutes of walking and doing |
|---|---|
| A Cake for the Reeve done | 1.0 |
| The Lost Ledger done | 1.9 |
| The Hollow King done (all three, 5 quest points) | 9.6 |

- Marla's reward line "Use my ranges whenever you like" gives nothing. The same range cooked 3 trout with the quest at stage 0.
- Quest points are shown (`panels.gd:224`) but nothing in the game reads them.
- The only thing a quest opens is the crypt (`actions.gd:482`).

### Last unlock in each skill (from the game's own skill guides)

| Skill | Last new thing | XP to 99 that comes after it |
|---|---|---|
| Agility | 15 | 99.98% |
| Defence | 40 | 99.7% |
| Prayer | 43 | 99.6% |
| Slayer | 45 | 99.5% |
| Attack | 50 | 99.2% |
| Ranged | 55 | 98.7% |
| Magic | 59 | 98.1% |
| Herblore, Farming | 62 | 97.4% |
| Thieving, Runecraft | 65 | 96.6% |
| Crafting, Sailing | 70 | 94.3% |
| Firemaking, Woodcutting | 75 | 90.7% |
| Fishing | 76 | 89.7% |
| Construction | 78 | 87.5% |
| Cooking, Hunter | 80 | 84.8% |
| Mining, Fletching | 85 | 75.0% |
| Strength | 94 (only "hit up to 11 with bare hands") | 39.0% |
| Smithing | 99 | 0% |

Average over these 23 skills: 86%. (Hitpoints has no unlock list.) Of 488 guide entries, 27 are at level 80 or higher, and 18 of those are Smithing.

Agility: one lap takes 18 seconds at level 1, 50 and 90 alike, 21,500 XP an hour, 605 hours to 99.

### The boss and the drake, one hour each (drake half an hour)

| Fight | Kills an hour | Seconds fighting | Damage taken per kill |
|---|---|---|---|
| Hollow King, level 50, steel, no ward | 23 | 121 | 110 |
| Hollow King, level 50, verdite, Ward of Melee | 30 | 85 | 36 |
| Hollow King, level 60, sunsteel, Ward of Melee | 38 | 59 | 22 |
| Hollow King, level 70, sunsteel, no ward | 42 | 50 | 22 |
| Hollow King, level 70, sunsteel, Ward of Melee | 44 | 47 | 16 |
| Hollow King, level 99, best gear, Ward of Melee | 54 | 31 | 9 |
| Ember drake, level 70, sunsteel, Ward of Melee | 40 | 49 | 20 |

"Level" means all combat skills at that level. The Kingsblade is 3 in 89: about 30 kills, or 40 minutes at level 70.

### Rarest rolls in the whole game

| Drop | From | Chance | Can be bought for |
|---|---|---|---|
| Mystic hat | Wailing shade | 1 in 98 | 3,290 |
| Mystic robe top | Ember drake | 1 in 91 | 12,420 |
| Sunsteel sword | Ember drake | 1 in 91 | 6,012 |
| Sunsteel ore | Basalt golem | 1 in 91 | 2,526 |

Only four wearable items come from monsters and nowhere else (three mystic pieces and the Kingsblade), and all four are on the Exchange.

### Slayer, with no travel time (best case)

| Player | Slayer XP an hour | Points an hour | Possible assignments |
|---|---|---|---|
| Level 70, sunsteel | 7,110 | 246 | bandit, ogre, shade, golem, drake |
| Level 99, best gear | 8,840 | 277 | ogre, shade, golem, drake |

Level 45 (last unlock) to 99 needs 12.97 million XP: 1,825 hours at the level 70 rate, or about 765 hours if every point is traded for "1,000 XP for 25 points".

### Damage per second by weapon type, better of Accurate and Aggressive

| Level and target | Dagger | Sword | Battleaxe | Greatsword | Kingsblade |
|---|---|---|---|---|---|
| 40, cobalt, ogre | 1.05 | **1.21** | 0.92 | 0.81 | |
| 60, verdite, golem | 1.29 | **1.50** | 1.18 | 1.06 | |
| 70, sunsteel, Hollow King | 2.04 | 2.45 | 1.99 | 1.75 | **2.73** |
| 70, sunsteel, drake | 1.69 | 2.10 | 1.72 | 1.55 | **2.41** |
| 99, sunsteel, drake | 2.60 | 3.17 | 2.58 | 2.28 | **3.62** |

### Buying the boss drop

- Quest not started, 0 boss kills: one Kingsblade bought at the guide price for 129,023 coins, filled in 5.4 seconds.
- A character with Crafting 10 who never fights earned 53,363 coins in 1.02 hours by picking flax, spinning bowstring and selling it on the Exchange. That is 2.4 hours for a Kingsblade.

### World size and travel

| Place | Walkable tiles |
|---|---|
| Main island | 10,794 |
| Four small islands | 2,451 |
| Dungeon | 2,131 |

- Farthest reachable point of the main island from the square: about 81 tiles, 49 seconds walking, 24 running.
- A full energy bar runs 320 tiles at Agility 1 and 340 at Agility 99, so energy hardly ever matters on the main island.
- Sailing from the docks: raft 0.4 to 1.1 minutes, brig 0.2 to 0.5 minutes.

### Bank order
Bank holds shark, coal, iron ore, law rune, oak logs. Take out all the coal, put it back: coal is now last.

## Every pillar side by side

| Pillar | OSRS | Hearthmoor | Worth to a lone player | Builds on | Size |
|---|---|---|---|---|---|
| Quests and what they unlock | [182 quests](https://oldschool.runescape.wiki/w/Quests); [a page of unlocks](https://oldschool.runescape.wiki/w/Quests/Unlocks) | Thin: 3 | Very high | `talk.gd`, `DB.QUESTS` | M |
| Achievement diaries | [492 tasks, 12 regions, 4 tiers, item and perks per tier](https://oldschool.runescape.wiki/w/Achievement_Diary); [655 combat tasks](https://oldschool.runescape.wiki/w/Combat_Achievements) | Thin: 30 starter tasks, none above level 3 | Very high | `DB.TASKS`, `Game.event()`, `Game.kills`, `Game.laps` | M |
| Clue scrolls | [6 tiers, 638 unique rewards](https://oldschool.runescape.wiki/w/Treasure_Trails) | None | High | Spade, 17 named places, talking characters, boat | M |
| Minigames | [Full list](https://oldschool.runescape.wiki/w/Minigames); [Wintertodt](https://oldschool.runescape.wiki/w/Wintertodt) and [Tempoross](https://oldschool.runescape.wiki/w/Tempoross) can be done alone | Thin: 2 buoy races, medals never shown again | Medium | Race code in `boat.gd` | M |
| Bosses and raids | [Long boss list](https://oldschool.runescape.wiki/w/Boss); [bossing picked by 76.6% of 138,342 voters](https://oldschool.runescape.com/polls/2023/1655) | Thin: 1 boss, no mechanics, no raids | Very high | `npc.gd`, `Mover.say`, `World.later`, unused `temp` flag | L |
| Special attacks | [Energy refills 10% every 30 seconds](https://oldschool.runescape.wiki/w/Special_attacks) | None | Medium to high | `Combat.player_attack` | M |
| Gear upgrades | [Whip 70](https://oldschool.runescape.wiki/w/Abyssal_whip), [Torva 80](https://oldschool.runescape.wiki/w/Torva_armour), [Osmumten's fang 82](https://oldschool.runescape.wiki/w/Osmumten's_fang) | Thin: ends at 50 Attack, 40 Defence, 40 Magic, 55 Ranged | High | One line per item in `gen_items.py` | M |
| Slayer | [Abyssal demons 85](https://oldschool.runescape.wiki/w/Abyssal_demons_slayer_task), [Alchemical Hydra 95](https://oldschool.runescape.wiki/w/Alchemical_Hydra), [15,510 points to buy every unlock once](https://oldschool.runescape.wiki/w/Slayer_Rewards) | Thin: 3 gated monsters, last at 45; 3 rewards | High | `DB.NPCS`, `SLAYER_TASKS`, `Talk.rewards()` | M |
| Collection log | [1,925 slots](https://oldschool.runescape.wiki/w/Collection_log) | None. Kill counts are saved but never shown | High, and cheap | `Game.kills`, `ItemSlot.dim` | S |
| Pets | [71 in the log](https://oldschool.runescape.wiki/w/Pets/Collection_log) | None | Medium | Animal models with tint and scale | S to M |
| Rare drops | [One Bandos piece 1 in 381](https://oldschool.runescape.wiki/w/General_Graardor) | Thin: rarest is 1 in 98, no message when one lands | Medium | `Combat.roll_drops` | S, with new gear |
| Random events | [Every 1 to 2 hours, optional, outfits](https://oldschool.runescape.wiki/w/Random_events) | None | Low | `World._add_npc`, `Talk` | S to M |
| Transport and teleports | [Fairy rings, spirit trees, gliders, jewellery](https://oldschool.runescape.wiki/w/Transportation) | Thin but enough: home, 3 teleports, house portal, 1 shortcut | Low until the map grows | `DB.SPELLS`, `House.portal` | S |
| Bank comforts | [Tabs, custom amount](https://oldschool.runescape.wiki/w/Bank), [placeholders](https://oldschool.runescape.wiki/w/Update:Bank_Placeholders_&_PID) | Thin: search, 1/5/10/All, deposit all | Medium, on every trip | `windows.gd`, `Game.withdraw` | S |
| Experience counters | [Counter, goals, progress bars](https://oldschool.runescape.wiki/w/Update:XP_Drops,_Jad_Pet_%26_Slayer) | Thin: XP drops and a "remaining" tooltip | Medium | `Game.xp_gained` | S |
| Music unlocks | [866 tracks](https://oldschool.runescape.wiki/w/Music) | None: 4 tracks, no player | Low | `Sfx.music` | M or L |
| Self-sufficient play | [Ironman Mode since 2014](https://oldschool.runescape.wiki/w/Ironman_Mode) | None. The Exchange sells 347 of 353 items | Medium, very cheap | `Exchange.tradeable`, title screen | S |
| Repeatable timed goals | [Bird houses every 50 minutes](https://oldschool.runescape.wiki/w/Bird_house_trapping) | Thin: port boards renew every 10 minutes, larder and flowers every 5 | Low to medium | `House.wait_left`, `Sailing.offers` | S to M |
| World size | [Several kingdoms and an island chain](https://oldschool.runescape.wiki/w/Gielinor) | Thin: 1 town, 24 seconds to the farthest corner | Medium, high once filled | `map_data.gd` | L |
| Level 99 capes | [A cape with a perk per skill](https://oldschool.runescape.wiki/w/Skillcape); [max cape at 2,376 total](https://oldschool.runescape.wiki/w/Max_cape) | None. Level 99 shows the same message as any level | Low to medium, hundreds of hours away | Cape model recolours | S to M |

## Ranked list, and why each beats the next

1. **Tiered task list.** One line per task gives a reason to use everything already built, and every later item adds lines to it. A quest is played once and costs about 35 lines.
2. **Quests that unlock things.** Players meet these in the first hour, and quests open the doors (higher prayers and spells, a new cave) that Slayer, gear and bosses need.
3. **Slayer from 45 to 99.** The place new gear comes from. Each monster is one data line plus map spots.
4. **Gear for 50 to 80 with special attacks.** Bosses need something worth dropping and something for the player to press.
5. **Bosses with real mechanics.** The best liked activity in OSRS, but the most work of the first seven.
6. **Collection log.** Cheap, but most useful once 3 to 5 give it rare things to record.
7. **Clue scrolls.** New play that sends players everywhere. The bank only removes a nuisance.
8. **Bank comforts.** Used on every trip by everybody. The next one is a choice only some make.
9. **Self-sufficient mode.** The smallest job, and it protects the value of every drop above. A bigger map is the biggest job.
10. **A second region.** Only as good as what fills it. If the map is being enlarged anyway, put 2, 3 and 5 there.

Items 6, 8 and 9 are small and could be done first as quick wins.

## Left out of the ten, and why

- **Pets**: good second step after the collection log.
- **Experience counter with goals**: about 80 lines, pleasant, changes little.
- **Solo skilling event** in the style of Wintertodt: first reserve. All 24 skills are "click and wait" today, but it needs new models and rules.
- **Level 99 capes**: cheap to make, but almost nobody will see one for a very long time.
- **Timed goals**: folded into the task list.
- **More teleports**: nothing on the main island is more than 24 seconds away.
- **Random events and music unlocks**: little gain for a lone player.

## Seen on the way (outside this area)

- **Protect Item prayer does nothing.** Died twice with the same five items, once with the prayer on: the same three were kept both times. `actions.gd:494` always keeps 3, and `player.gd:188` clears prayers before that code runs.
- **Collecting Exchange coins with a full bag drops them on the ground** with no message (`exchange.gd:43`, `Game.give` in `game.gd`). They vanish after 200 ticks (2 minutes). Found when a probe lost its earnings this way.
- **The first potion needs 70 cleaned mossleaf.** Mixing starts at Herblore 3 (174 XP) and cleaning gives 2.5 each. In OSRS the [Druidic Ritual](https://oldschool.runescape.wiki/w/Druidic_Ritual) quest gives 250 XP, straight to level 3.

## Notes on sources

- The 90% "eager to discover a new area" figure in finding 10 is from [RuneScape's 2025 player survey](https://secure.runescape.com/m=news/2025-player-survey). That is the sister game, not OSRS.
- The record of 157,445 players in November 2020 came during a [task-list event played on self-sufficient accounts](https://www.pcgamer.com/uk/old-school-runescape-player-numbers). It has since been passed.
- No source was found for the share of players who use Ironman, or for the size of the OSRS map in tiles, so neither is claimed.

## Pictures
`out/pillars_pics/`: `p_quests_done.png` (everything finished), `p_bank.png` (147 stacks), `p_combat.png` (no special attack bar), `p_stats.png`.
