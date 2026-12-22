# bugs_core: working notes

Scope: real bugs in the older parts (game, actions, combat, exchange, farming, talk, npc, player, mover, world, hud, windows, panels, context_menu, item_slot, main).
All files were read in full. Every line below was run in my own copy (copy_bugs_core, copy_bugs_core_b). Nothing in /home/user/hearthmoor was changed.

Probe scripts: out/bugs_core_probes/ (head.gd + bN.gd = one tests/probe.gd). Pictures: out/bugs_core_pics/.
To repeat one: cat head.gd bN.gd > <copy>/tests/probe.gd, then probe.sh <copy>.

## Proved

| No. | What | Where | Result of the probe | Script |
|---|---|---|---|---|
| 1 | Walking off on the last line of a quest talk loses the step | talk.gd:164-166, 174-178, 191-192, 198-202, 226-229, 243-244 | see table below. Same with Escape, minimap, map key | p1, b9, b12, b16, pictures quest_1..3 |
| 2 | give() drops what does not fit, no message, gone after 200 ticks | game.gd:194-200, exchange.gd:43 | Collect: 33,577 coins on the floor, 0 messages, 0 left after 201 ticks. Cancel: 50,000 coins on the floor. King quest with a full bag: cape and 5,000 coins on the floor, gone after 2 min, priest then only says "Bless you, champion." | b6, b7, b11, b18 |
| 3 | Items left at death are not in the save | game.gd:350 | Before quit 6 piles (100,000 coins, cobalt shield, ...). After Save and quit + Continue: 0 ground items | p1, b11 |
| 4 | Monsters pulled away never go home, past wander+11 they freeze | npc.gd:87, 108 | level 10 player beside a level 25 wolf 200 ticks: 0 attacks, then kills it, own hp 10/10. 11 of 16 kinds can be frozen by walking away. After one run through the goblin camp 3 of 8 goblins had not moved an hour later. Guard 14 tiles from home after an hour | b4, b5, b10, b17, picture stranded_goblin |
| 5 | Exchange window is drawn once | windows.gd:181-207 | offer 20/20, window says 0/20, Collect greyed out, chat says finished | b6, b7, picture exchange_open |
| 6 | Protect Item has no effect | actions.gd:494, player.gd:188 | kept items identical with it on and off (3). No other use of protect_item in the code | p1, b12 |
| 7 | Exchange money loop | exchange.gd:29-35, windows.gd:261 | 1,000 coins to 1,062,604 in 2 h, 10,000 to 1,595,702 in 2 h with the -5% and +5% buttons. 100,000 coal fills in 27 ticks, 10 coal in 24 | b8, b16 |
| 8 | Monsters never heal | npc.gd:149 is the only place | King left at 5/130, one hour later 5. Level 40 in steel, no food: dead on visit 4 (90, 59, 27 left). Healed between visits: still alive after 40 visits | b4, b15 |
| 9 | Quit while dying = no death | game.gd:352, 372, main.gd:63 | real buttons: hp 1, same place, all items kept | p1, b11 |
| 10 | Windows keep working after a teleport or death | actions.gd:724, 485 | withdrew 5 sharks at the mine; smelted 10 bars in the town square with the free Home Teleport; Deposit bag while dying saved everything | b2, b15, picture bank_at_the_mine (real clicks) |
| 11 | Exchange stands still while closed | game.gd:374 | one day away: crop ready, offers 0/100 and 0/100 at 1.5 times the guide price | b6 |
| 12 | Sound settings | panels.gd:251-258, game.gd:376-378 | real volume 0 and 0.1, sliders 0.35 and 0.7; title screen plays at 0.35 | b7, picture sound_sliders |
| 13 | Logs lost when lighting is interrupted | actions.gd:266 | level 1, walked off after 2 ticks: 25 of 40 logs gone with no fire. Hit by a goblin: log gone | b2 |
| 14 | Cooking goes on without the fire | actions.gd:205 | fire out at tick 12 with 3 cooked, 27 of 27 cooked. Window opened at a fire that is gone: 10 cooked. 14% of fresh fires (100 to 180 ticks) end before a bag of 27 (111 ticks) | b3, b17 |
| 15 | Slayer count in the Quests tab | combat.gd:162, panels.gd:30 | tab says 5 x Cow, real 2 | b9 |
| 16 | Ledger stage 2 is never set | talk.gd:195, db.gd:223 | log still says kill goblins with the ledger in the bag | b9 |
| 17 | Shears used on a shorn sheep | actions.gd:665, 678 | 1 wool, then 10 more in 20 ticks from the same sheep, menu has no Shear | b2 |
| 18 | Autocast stays on after death | actions.gd:485-514 | no staff worn, 30 ticks on a chicken: hp 3/3, "not enough mind runes". No style lit in the combat tab. With runes in the bag it casts bare handed | b2, b14 |
| 19 | Shop stock is not saved | game.gd:350 | nature runes 0 left, after Continue 100 | b6 |
| 20 | Trap message wiped | hud.gd:373-375 | message sent, chat box only shows Welcome | b7 |
| 21 | Bag stays in bank or shop mode under a guide or quest log | windows.gd:28-36 | window guide, first option on a shark is Deposit-1; selling still works and then throws a script error in _fill_shop | b7, b14, monkey |
| 22 | Two stacks of one arrow | game.gd:252 | bag [bronze_arrow x5, bronze_arrow x10] | b6 |
| 23 | Compost at the wrong time | actions.gd:307-315 | untouched patch: weeds gone with no rake. Half raked: compost lost. Growing crop: "less likely to die", but 0 of 20 doomed crops were saved | b6, b7, b19 |
| 24 | Seed list shows 5 | hud.gd:254 | 6 herb seeds carried, Frostbloom missing | b6 |
| 25 | Combat style resets | game.gd:256 | Aggressive, wield a steel sword, now Accurate | b11 |
| 26 | Deposit bag rebuilds the bank 28 times | game.gd:302-307, windows.gd:20 | 100 kinds 130 ms, 200 kinds 260 ms, 340 kinds 500 ms (shared machine) | b14 |
| 27 | Bank worth | windows.gd:77 | empty bank, Kingsblade in the bag: "0 items, worth about 120,000 coins" | b9 |
| 28 | a / an | game.gd:115, hud.gd:184, actions.gd:7 | "advanced a Attack level", "a Agility level" | b11 |
| 30 | Ordering one at a time is faster | actions.gd:221 | 20 bronze daggers: 98 ticks in one order, 60 ticks as 20 orders of one | b19 |
| 29 | All in the making window is 28 | windows.gd:299 | 1,500 shafts and feathers: 420 made, 1,080 left | b6 |

### Finding 1, every line where walking off loses something

| Talk | Line on screen when you leave | What you are left with |
|---|---|---|
| Marla, start | after choosing (Start quest): "An egg, a bucket of milk and a pot of flour..." and "Odile sells buckets and pots..." | quest not started |
| Marla, hand-in | "You've saved the day! Use my ranges whenever you like." | egg, milk and flour gone, quest not finished, no XP, no coins |
| Odile, start | "Would you? Their camp is north-west of town..." | quest not started. 12 goblins killed, no ledger |
| Odile, hand-in | "It is! A bit chewed, but I can read it. Here, you've earned this." | ledger gone, quest not finished, no reward |
| Maelis | "... Bring me 5 grave dust ..." | step not noted |
| Aldous, end | "At last he can rest... Wear this cape with pride." | crown gone, no cape yet (talking again does finish it) |
| Merrin | "Then take this raft... she's tied up at the end of the dock." | no raft |

### Finding 4, dragged by walking along a normal route

Frozen: farmer, spider, goblin, goblin brute, ogre (38), skeleton, wolf, smuggler (41), frost wolf (52), crawler, shade (48). All killed with 0 hits back.
Not frozen on that route: guard and villager (route too short), bandit and acolyte (they stand and shoot), golem, drake, Hollow King (rooms too small).

## Checked and fine

- Controlled style gives 1.33 XP per damage to all three skills (8 hp cow: +10.64 each).
- 4,000 random gear swaps with a full bag: nothing lost or made.
- 6,000 random bank, drop, take, wear, offer, cancel and death moves: totals never changed.
- High alchemy pays the right amount for every item.
- Every option on every item (other than Use, Examine and Drop), person and monster, and on 32 kinds of object: no script error.
- Every item used on range, anvil, furnace, patch, altar, well and tree: no script error.
- Save and load gives back identical data (compared as text), including 987,654,321,012 coins.
- Signals are not doubled after three reloads.
- One hour in the goblin camp, 819 kills: no growth in nodes, timers or objects.
- Bank list keeps its scroll position after a withdrawal.
- Agility: repeating one obstacle from its far side gives at most 15,000 XP an hour, the full course 21,100. Not worth using.
- Random play (17,479 steps, seeds 3, 4, 5 and 11, 109 deaths; two earlier runs did not count because my script was wrong): the only errors were clicks on ground items or bag items that had already gone. Nothing happens and there is no message.

## Seen, not reported

- Autocast with no runes left: the player stands and is hit, 15 messages in 60 ticks. OSRS also keeps the spell selected, so I cannot call it wrong.
- A guard only notices a theft if he is not already chasing you: 12 cakes and breads in 60 ticks with him attacking.

## Web facts used (general OSRS words only)

- Monsters recover hitpoints slowly: https://oldschool.runescape.wiki/w/Monsters
- Monsters retreat when the attacker leaves their range: https://oldschool.runescape.wiki/w/Monster
- Buy limits every 4 hours, 2% tax, offers run while logged out for up to about a week: https://oldschool.runescape.wiki/w/Grand_Exchange
