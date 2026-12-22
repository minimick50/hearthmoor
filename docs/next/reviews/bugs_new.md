# Bugs in Construction, Hunter and Sailing: working notes

Copy used: /tmp/claude-0/s/547750575692/scratchpad/audit/copy_bugs_new  (probe sources in probes/, run with probes/run.sh <name>)
Pictures: /tmp/claude-0/s/547750575692/scratchpad/audit/out/bugs_new_pics

## Proven, in order of weight

| # | What | Probe | Output that proves it |
|---|---|---|---|
| 1 | Royal and Frozen salvage cost less on the Exchange than what is inside is worth. Sorting has no level check and takes no time | x1, x2, x3 | 20,000 coins became 730,045 in 67 minutes with real steps (28 slots, 4 offers, walking), 1,675 sorted, 2,673 clicks, Sailing 1 to 44, no boat owned |
| 2 | "Deliver" hands in all cargo for the port, the rows move up, and the next click lands on "Drop task", which has no question and no message | v1 | buttons Deliver at y 169, 205, 241 then Drop task at y 277, 313; after one press Drop task at y 169, 205; second press lost the clay pipes, chat empty |
| 3 | Wrecks: only 17 to 34 percent of what you see can be clicked, the rest is "Sail here" | c1, c2 | small 34, merchant 30, frozen 17, royal 27 percent; trees 44 to 74; rocks, furnace, booth 98 to 100 |
| 4 | Things you are given with a full bag fall on the floor without a word, including the trap you just checked with exactly the free space the game asked for | q1, q2, v2 | 3 free slots, chat only "You've caught a red finch!", snare on the ground, gone 205 ticks later |
| 5 | The tool stays in the hand (and the shield disappears) when a job is stopped by walking off | g1 | wielding steel_sword, 30 ticks after leaving: hammer in hand, no shield |
| 6 | Wardrobe changes are not shown on the character until gear changes | a1, picture sheet_wardrobe.png | look #4a7a3a, shown 3f6a8a |
| 7 | Arrows in the quiver add to thrown hoppers and are never used up | a2, e1 | max hit 11 to 17 at Ranged 60, 1.36 to 2.03 damage a tick, elder shortbow 1.60 |
| 8 | Moonwood portal (level 76) loses Trapper's Camp and Hearthmoor. Yew bookcase loses the first two books | a1 | list printed |
| 9 | Small wreck at 129,30 lies one tile inside the closed Cinder Sea | s3, s4 | level 20 and 54: "You need a Sailing level of 55"; closest open water 3.0 tiles |
| 10 | Building a cheaper piece over a better one asks nothing | a2 | Stone altar to Oak altar, no question |
| 11 | Duskwing jars heal with no wait | a2 | 5 jars in 0 ticks: 1 to 91 Hitpoints, 5 sharks: 1 to 21 |
| 12 | Message about traps being put in the bank is wiped when a save is loaded | l1, z1 | said while loading: yes; chat box after Continue: only the welcome line |
| 13 | A gust never passes while the boat stands still | y1 | 9 ticks left after 3,000 ticks; 51 of 200 trips end that way |
| 14 | "Your House" is shown under the minimap and on the map before you own it | n1 | 606 walkable tiles |
| 15 | Deadfall: Reset needs no new log | b3, d1 | 1 log, 388 stoats and 80 misses in an hour, log back at the end |
| 16 | Windows stay open through teleports and death | w1 | chair built from town, cargo accepted at Frostholm from town, bank used at the mine |
| 17 | Animals that get away outside their home area never move again | b5 | 2 of 17 ten-minute trips; bird on the same tile after 12,000 ticks |
| 18 | Continue puts you in town if you saved in one of the six doorways of your house; an old save from inside the plot is boarded in | l1 | 70,39 / 70,34 / 68,37 continue at 63,65 |
| 19 | Walking off during a Reset leaves an empty trap that still looks full | b3, picture | state down, model trap_snare_full |
| 20 | Price of the Cutter and Brig is partly under the Build button once you have the money | u1, r_shipyard.png | 12 to 34 pixels hidden |

## Small things left out of the findings

- Swapping a wielded hopper stack for another weapon leaves two stacks of the same hopper in the bag (a2: "red_hopper x5, red_hopper x40"). The same happens with arrows.
- The task board list can change between opening the window and pressing Accept, if ten minutes pass in between (n1: showed letters, loaded wine).
- Double click on Accept loads a second job you have not read (v2).
- You can bury bones aboard the boat (n1). Dropping, lighting and trapping are all refused there.
- Quitting to the title within three seconds of dying keeps every item (z1). Not only for the new skills.
- Only three deadfall or net sites per animal, so the 4th and 5th trap (levels 60 and 80) only help with snares and box traps (k1). Five box traps give 13 percent more than three.
- Tool rack: a butterfly net sells for 26 on the Exchange and the rack gives another as soon as you do not hold one. Slow money, not worth fixing on its own.
- Larder: 48 coins of food every five minutes. Garden: 40 + 4 x Farming level XP every five minutes. Both harmless.
- Frostholm Circuit: 135 laps an hour in the best boat, 202,500 coins and 156,000 XP, no limit on prize money.

## Checked and fine

- 20,000 random actions at level 99 and 13,500 with a new player: no script errors, no bad bag or bank slots, never too many traps or too much cargo, boat always at its berth when moored.
- Trap parts are never copied (27,000 random actions), apart from the deadfall log above.
- 700 random boat routes, sampled every tenth of a tile: never over land, never closer than 2.5 tiles to a rock. Closed seas stay closed apart from cutting a corner tile.
- Every port, chart spot, wreck, race and buoy can be reached at the lowest level it asks for, apart from the wreck above.
- Every tile where a trap can be laid near an animal can be reached by that animal.
- Save round trip of house, boat, cargo, offers, traps and furniture timers is exact.
- Quitting at sea in a race with cargo and a trap out, quitting while talking: both continue properly.
- Steering across the whole map takes 2 ms on average, 11 ms at worst.
- The house, hunter and sailing suites passed four times in a row (469 checks).

## Added after the table above

- Monsters and animals never walk home (same cause as row 17, but much bigger for monsters). Probes o1, o2. One walk from the square to the goblin camp and back: 6 of 8 goblins left at 36,32 and 38,36, all on the same tiles an hour of play later. The player's Hitpoints were topped up in the probe so the walk could finish. After eight staged chases each: 6 of 6 goblins, 6 of 6 wolves, 4 of 4 bandits, 3 of 4 smugglers.
- Open sea chart covers the Dock button completely and a third of the Chart button at 1280 x 720 (u2, r3_chart_open.png).
- The closed wreck with a level 20 skiff right beside it: r3_closed_wreck.png.
- Hammer left in hand after leaving a building job: r4_hand_after.png against r4_hand_should_be.png.
- Trying the wreck's model size as its click box in my copy raised the clickable share from 17-34 to 100 percent. Undone afterwards.
- r4_goblins.png is staged: the goblins were placed on the tiles measured in o2. It is not proof by itself.
- The money loop in x1 sells large lots in one go and tops up nothing else; x2 is the one that uses only real player steps.
