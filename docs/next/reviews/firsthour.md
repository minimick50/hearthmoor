# First hour of a brand new player: working notes

Pictures: /tmp/claude-0/s/547750575692/scratchpad/audit/out/firsthour_pics
My copy: /tmp/claude-0/s/547750575692/scratchpad/audit/copy_firsthour (game scripts untouched, only tests/probe.gd and tests/screenshots.gd changed)
Second copy with trial fixes: /tmp/claude-0/s/547750575692/scratchpad/audit/copy_firsthour_fix
Numbers come from tests/probe.gd (no screen) or from a real window drawn by picture.sh. 6,000 ticks = 1 hour.

## 1. Starting position

- Starts at tile (63, 65), combat level 3, 10 hitpoints, 50 coins, 14 of 28 bag slots already full.
- Walks in steps (run is half the ticks): Tobin 1, Exchange 7, Hesk 9, Maelis 10, Garrick 12, Marla 13, Odile 13, bank 16, Yarrow 16, chapel 16, Wren 19, Rhea 21, nearest tree 20, Sable 22, patches 26, Bram 26, chickens 28, mine 49 to 51, docks 42 to 51.
- No tree is in view on the first screen (a2_first_view.png).

## 2. Experience drops never show

| Window | Screen in interface units | Overlay size | Drop drawn at x |
|---|---|---|---|
| 1280x720 (real window) | 1280x720 | 0x0 | -330 |
| 1024x600 (real window) | 1228x720 | 0x0 | -330 |
| 1920x1080 (real window) | 1280x720 | 0x0 | -330 |

- overlay.gd:13 calls set_anchors_preset inside _ready, after the layer is already in the tree. That keeps the size at 0. overlay.gd:76 then draws at size.x - 330.
- Resizing after start only adds the difference, so only a window made much wider than it started shows drops, and then on the left.
- Proof: x_xp_as_shipped.png against x_xp_with_fix.png (side by side in z_xp_compare.png). In both the drop list held one live drop, 0.4 s old. Only change: set_anchors_and_offsets_preset.
- Also missing in f_xp_drop.png, s_1024x600_xp.png, s_1920x1080_xp.png.

## 3. Item hover text is wiped

Real window, number of menu entries held by the hover text on the 8 frames after the mouse enters a slot:

| Slot | Frames |
|---|---|
| Bread in the bag | 4, 0, 0, 0, 0, 0, 0, 0 |
| Coins in the bag | 3, 0, 0, 0, 0, 0, 0, 0 |
| Item in Odile's shop | 6, 0, 0, 0, 0, 0, 0, 0 |
| Item in the bank | 5, 0, 0, 0, 0, 0, 0, 0 |

- item_slot.gd:55-57 sets it, main.gd:161-163 clears it on the next frame because the mouse is over the interface.
- Item slots have no tooltip either. The only ways to learn a name are the right-click menu or clicking.
- Pictures: c_hover_item.png, d_shop_hover.png, d_bank_hover.png, e_tinder_on_logs.png, s_1920x1080_shop.png.

## 4. Scroll bars

| Place | Bar shown | Bar size | Content | Window |
|---|---|---|---|---|
| Quest tab | yes | 0 x 290 | 917 px | 290 px |
| Smithing guide | yes | 0 x 344 | 2,720 px | 344 px |
| Bank with 110 kinds of item | yes | 0 x 366 | 620 px | 366 px |

- ui.gd:35 gives the track a margin of 0. With 5 the bar is 10 px wide.
- Quest tab shows 7 of 30 starter tasks and nothing but the "(0/30)" says there are more (c_tab_quests.png). Also j_bank_full.png and j_guide_smithing.png.

## 5. Early fights (new character, starting sword and shield)

One fight at a time, full health each time:

| Enemy | Level | Died | Mean time | Health lost when it won |
|---|---|---|---|---|
| Chicken | 1 | 0/100 | 10 s | 0.9 |
| Giant rat | 2 | 0/100 | 18 s | 1.9 |
| Cow | 2 | 0/100 | 30 s | 2.5 |
| Villager | 2 | 0/100 | 25 s | 2.2 |
| Goblin | 5 | 7/100 | 31 s | 4.1 |
| Farmer | 7 | 10/100 | 71 s | 5.6 |
| Giant spider | 8 | 91/100 | 56 s | 8.0 |
| Town guard | 21 | 200/200 | 20 s to die | - |

Fighting without a break:

| Enemy | Eats its three loaves | Died | Median time to death | Median kills |
|---|---|---|---|---|
| Chickens | no | 25/25 | 151 s | 13 |
| Chickens | yes | 25/25 | 350 s | 32 |
| Cows | no | 25/25 | 110 s | 3 |
| Rats in Greyoak Forest | no | 60/60 | mean 110 s | - |
| Rats in Greyoak Forest | yes | 60/60 | mean 223 s | 38 of 60 also met a giant spider |

- Chicken attack roll (1 + 9) x 64 = 640 against a new player's 639: hits half the time. 6.25 health a minute lost, 1 a minute regained. At Defence 10 still 3.1 a minute.
- combat.gd:134 gives every monster the same + 0 attack bonus. The OSRS wiki lists the chicken at max hit 0 and attack bonus -47.
- Guard: running south at under 7 health worked 200/200 times.
- After dying to the guard the bag holds shield, shortbow and sword, nothing is worn, 13 stacks are on the ground for 10 minutes (g_after_death.png).

The Lost Ledger from the road at (46, 30), nearest goblin first, eats at 5 health:

| Attack, Strength, Defence | Got the ledger | Died to |
|---|---|---|
| 1 | 15/40 | brute 19, goblin 4, wolf 2 |
| 5 | 20/40 | brute 13, goblin 5, wolf 2 |
| 10 | 35/40 | brute 4, goblin 1 |

Rune essence at the mine, filling the bag:

| Rock | Coming from | Attacked by the ogre | Died |
|---|---|---|---|
| (98, 34) | anywhere | 0/160 | 0 |
| (100, 36) | town, standing south of it | 38/60 | 38 |
| (100, 36) | the road | 14/40 | 13 |
| (100, 36) | the bank chest | 9/40 | 9 |
| (100, 36) | the furnace, standing north of it | 0/40 | 0 |

The rows above start with the ogre on its own spot. Repeated with the ogres wandering for a minute first and the player eating bread at 5 health:

| Rock | Coming from | Attacked by the ogre | Died | Mean time to the attack |
|---|---|---|---|---|
| (100, 36) | the road | 33/60 | 32 | 33 s |
| (100, 36) | the bank chest | 23/60 | 23 | 24 s |

Picture: j_ogre_essence.png (hit for 5 of 10 health).

Giant spiders: one spider against a new player who eats all three loaves well: died 6/60. 24 of the 50 ordinary trees in Greyoak Forest and the rat at (26, 44) are within reach of one.

Chopping in Greyoak Forest for 5 minutes from the road: attacked by a giant spider 17/60, died 15/60 with no reaction.

## 6. Finding your way

- World map: 13 main-island labels, one of the 13 buildings named (your house, before you own it). The town bank has no coin icon, but the three bank chests do (map_view.gd:39 looks for bank_chest only). Nine coloured altar dots have no key. "Trapper's Camp" is written across the forge. See c_map.png, z_map_town.png.
- Minimap: dots only (minimap.gd:57-75), see z_minimap.png.
- Nothing in the game or README says where Hesk, Yarrow, Wren or Old Pike are.
- The signposts are scenery (map_data.gd:233, 274) and cannot be clicked.
- Clicking the world map walks you there (52 steps to the mine), but nothing says so.

Place name under the minimap (world.gd:495-503, nearest label wins):

| Standing in | Shown |
|---|---|
| Forge | Trapper's Camp |
| Yarrow's | Trapper's Camp |
| Captain Rhea's | Timber Yard |
| Bank, by the booths | Timber Yard |
| Wren's | Your House |
| Farming patches | Hearthmoor Isle |

Pictures: h_forge.png, d_bank_inside.png, h_house.png.

## 7. Starter tasks

- Clicking any of the 30 rows prints only the skill, the same name and "Reward: 100 coins." (panels.gd:244). c_task_click.png.
- "Mix a potion" needs Herblore 3 (174 XP). The only XP before that is cleaning mossleaf at 2.5 each: 70 herbs. Yarrow stocks 5 at 10 coins. 70 on the Exchange cost about 770 coins.
- "Build some furniture in your house" is cut to "in your hou" (c_tasks_bottom.png).
- The rest can be done at level 1. First finch: 4 to 68 s. Agility lap with the walk: 28 s. A Cake for the Reeve: 88 to 257 ticks, mean 103 s, for someone who knows the way.

## 8. Comforts checked

| Comfort | State |
|---|---|
| Experience to next level | There, in the skill tooltip |
| Hover text in the world | There |
| Hover text on items | Broken, see 3 |
| Experience drops | Broken, see 2 |
| Bank search | There |
| Bank tabs, any amount (X), notes, moving items | Missing |
| Make any amount (X) | Missing: 1, 5, 10, All |
| Shift-click drop | Missing. Shift+click ate bread (3 to 2) and lit logs (2 to 1) |
| Run energy, run key | There |
| Minimap and map icons | Missing |
| Quest log | There. The Lost Ledger never moves to its second page: played through, ledger in the bag, stage still 1 (j_ledger_journal.png) |
| Hotkeys | F1 to F8, I, M, R, Space, Escape, 1 to 5. Cannot be changed |
| Space on the level-up box | Does nothing. Escape works |
| Compass resets the camera | No, the click walks you there |
| Sound, music, full screen | There, with faults below |
| Interface size, hiding panels | Missing. Interface covers 24.4% of the screen at every size with the same shape |

## 9. Settings

- Muted player, second launch: title screen music volume 0.35, only 0 after Continue.
- After Continue with music 0 and sounds 0.2 the sliders show 0.35 and 0.7 (panels.gd:258 reads them once, before the save is loaded).
- Full screen is not saved.

## 10. Small text faults

- "you just advanced a Attack level" (game.gd:115, hud.gd:184) and "You need a Attack level" or "a Agility level" (actions.gd:7). f_level_attack.png.
- Empty bank: "0 items, worth about 703 coins". It counts what you carry and wear (windows.gd:77, game.gd:342).
- Marla: "My ranges are yours to use". Anybody can use them from the start.
- Name box starts with "Adventurer" typed in: clicking it and typing bob gives "Adventurerbob".
- Locked rows in skill guides are brown on parchment with a black shadow (ui.gd:87): c_guide_woodcutting.png, z_guide.png.
- Dialogue, quest and level-up texts were all measured and fit their boxes.

## 11. Natural first tries that are refused

- Net used on a net fishing spot: "Nothing interesting happens."
- Pickaxe used on a rock: "Nothing interesting happens."
- Bucket used on any of the six cows in the cow field: "Nothing interesting happens." The one dairy cow is in the sheep pen at (59, 101). The journal does not say so.
- Anything used on a tree chops it, even bread.

## 12. Trial fixes that worked in the second copy

- overlay.gd:13 to set_anchors_and_offsets_preset: drops show (x_xp_with_fix.png).
- main.gd:163, leave the text alone when it came from an item slot: "Eat Bread / 3 more options" stays up, 4 entries on all 8 frames (k_hover_with_fix.png).
- ui.gd:35 margin 0 to 5: 10 px scroll bars (k_scrollbar_with_fix.png).
- One line in item_slot.gd: shift+click drops the bread.

## 13. README steps, played from a new save

- Steps 1 to 3 (talk, chop, light, net, cook): work. Fires last 60 to 108 s, the docks are 42 to 51 steps from the square, and there is a range 12 steps from the net fishing spots that nothing mentions.
- Step 4 from a fresh bag: mine, smelt and smith a dagger in 32 s, using the furnace and anvil at the mine itself.
- Step 5: mean 103 s for someone who knows the way.
- Doing steps 2 to 4 without banking fills the bag in under 4 minutes, because 14 of 28 slots start full.
