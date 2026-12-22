# Motion, sound, feedback and interface: why ours feels like a demo, and what to build

Everything here was checked by reading the code, running the game in a private copy, or measuring files. Claims about other games carry a link. Where something is only my judgement it says so. All paths starting with `feel_` are inside `(working copy)/research/`.

Effort: **S** under 100 lines, **M** up to 600, **L** up to 2,000, **XL** more. Impact: 5 is among the first things that make it feel like a demo.

## 1. The short answer

OSRS answers almost everything you do with something you can see **and** hear, and different things answer differently. Ours mostly answers with a line of text. The gap in plain numbers:

| | OSRS | Ours | Where the number comes from |
|---|---|---|---|
| Music tracks | 866 | 4 | [wiki, 18 November 2026](https://oldschool.runescape.wiki/w/Music) |
| Length of four well-known tracks | 2:07 to 3:39 | 0:32 to 0:40, all four of ours | [Steam track list](https://store.steampowered.com/app/1397370) |
| Sound effects | 12,096 | 35 files, one never played | [wiki, 12 August 2026](https://oldschool.runescape.wiki/w/Audio) |
| Level-up tunes | Two for most skills: ordinary, and "you unlocked something" | One for everything | [wiki](https://oldschool.runescape.wiki/w/Level_up_jingles) |
| Named animations | 15,312, of which 1,521 are for the human body | 20 poses for people. All animals share one walk, one lunge and one fall | [RuneLite's list](https://github.com/runelite/runelite/blob/master/runelite-api/src/main/java/net/runelite/api/gameval/AnimationID.java), which I counted. Ours: `scripts/world/char_model.gd:147-217` |
| Spell, impact and similar graphics | 4,478 | 2: a coloured ball and a puff of cubes | [RuneLite's list](https://github.com/runelite/runelite/blob/master/runelite-api/src/main/java/net/runelite/api/gameval/SpotanimID.java). Ours: `scripts/world/world.gd:532`, `:557` |
| Emotes | 55 | 0 | [wiki](https://oldschool.runescape.wiki/w/Emote) |
| Collection log | 1,925 slots | none | [wiki](https://oldschool.runescape.wiki/w/Collection_log) |
| Pets that follow you | 71 | 0 | [wiki](https://oldschool.runescape.wiki/w/Boss_Pet) |

We do not need those totals. OSRS has had decades. What a player notices in the first ten minutes is **zero** where there should be **some**: no footsteps, no animal noises, no faces when people talk, nobody working, no birdsong, one swing for every weapon. In my own list of 166 kinds of sound a game like this needs, **122 are completely silent today**, 22 exist as one weak recording, and I made prototypes for 22.

### Build these first

1. **Make XP drops visible.** They have been drawn off the left edge of the screen since they were written. One word (section 2.1). S
2. **Replace the music.** Held notes in all four tracks slide badly out of tune, and there is almost nothing above 1,100 Hz. Two-minute replacements for the town and the dungeon are made. S to stop the sliding, L for the rest
3. **Give the world a voice.** Several takes of each sound, footsteps, creatures, ambience, distance. The engine and 68 files are made. L
4. **Talking heads.** Made and tested. M
5. **People who work, animals that graze, neighbours who speak.** Made and tested. M
6. **A swing for each kind of weapon and each combat style, and a way of carrying it.** Made and tested. M
7. **Rewards worth having:** a tune per skill (made), rockets, a proper quest scroll. M
8. **Reword the examine lines and stock messages that match OSRS**, because the README promises they are original (section 2.3). 150 new lines are written. M
9. **The missing side tabs:** summary, collection log, music, emotes. L
10. **A real world map, journal, settings and title screen.** L

![before and after](feel_pics/after/sheet_talk.png)

Pictures: `feel_pics/after/sheet_talk.png` (talking heads, hit splats, boss bar), `feel_pics/final/faces.png` (moods), `feel_pics/final/sheet_poses.png` (swings, stances, jobs), `feel_pics/final/sheet_emotes.png`, `feel_pics/after4/sheet_fire.png` (rockets), `feel_pics/after3/sheet_work.png` (people at work), `feel_audio/after/effects_compare.png` (old and new effects side by side), `feel_audio/before/depths_zoom.png` (the sliding music).

## 2. Faults found while measuring. Fix these before adding anything

### 2.1 No player has ever seen an XP drop. Impact 5, effort S
- **What happens:** `scripts/ui/overlay.gd:13` calls `set_anchors_preset(PRESET_FULL_RECT)` after the node is in the tree. In Godot 4 that keeps the old size, which is zero. Line 76 then draws at `size.x - 330`, which is **-330**.
- **Proof:** a probe printed `overlay size (0.0, 0.0) ... XP drops are drawn at x = -330`. The picture taken at the moment of a kill (`feel_pics/before/fight_1.png`) shows the hit splat and no XP.
- **Fix:** `set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)`. With only that change they appear (`feel_pics/fix/sheet.png`). `windows.gd:18` has the same slip. It does no harm today, but fix it too.
- **Then a second fault shows:** drops start 0.18 s apart and rise 62 pixels a second, so they are 11 pixels apart with 22-pixel icons and lie on top of each other. The prototype joins everything gained in one moment into one drop with several icons, as [OSRS can](https://oldschool.runescape.wiki/w/Update:XP_Drops,_Jad_Pet_%26_Slayer).
- **Test to add:** `check(Game.hud.overlay.size == root.size)`.

### 2.2 Held notes in every music track slide out of tune like a siren. Impact 5, effort S
- **What happens:** `tools/make_audio.py:32` multiplies time by a wobble (`f*t(d)*v`) instead of adding the wobble to the pitch and summing. The wobble therefore grows for as long as the note lasts.
- **How far:** by the end of the longest note the pitch swings from -424 to +340 cents in the town track, -761 to +527 in the wilds, -464 to +365 at sea, and **-1,188 to +698 in the depths**, a whole octave down. 100 cents is one semitone.
- **Proof:** the widening cones in `feel_audio/before/depths_zoom.png` and `town_zoom.png`.
- **Fix today:** `phase = 2*np.pi*np.cumsum(f*(1+.004*np.sin(2*np.pi*5*t(d))))/SR`. Better: replace the tracks.

### 2.3 Some "original" text is word for word from OSRS. Impact 4, effort M
- `README.md:3` says the text is original and "nothing in here is taken from RuneScape". That is not true at the moment.
- **Confirmed the same:** the cow ([wiki](https://oldschool.runescape.wiki/w/Moo), ours `db.gd:115`), the oak ([wiki](https://oldschool.runescape.wiki/w/Oak_tree)) and maple ([wiki](https://oldschool.runescape.wiki/w/Maple_tree), ours `world_object.gd:6-7`), and platelegs ([wiki](https://oldschool.runescape.wiki/w/Rune_platelegs), ours `tools/gen_items.py:34`). The [chicken](https://oldschool.runescape.wiki/w/Chicken) differs only in punctuation.
- **Likely the same, as far as I know:** many of the other lines for trees, rocks, altars, booths, furnaces, armour, weapons, goblins, skeletons and wolves, and stock messages such as the ones for dying, chopping, mining, being stunned and using two things that do not go together. Treat every line written before Construction, Hunter and Sailing as suspect.
- **Fix:** `feel_data/examine_new.json` holds 150 new lines: 21 for creatures, 51 for objects, 6 for each of 10 kinds of metal gear, 9 for ore and food, and 9 messages. Until they are in, change the README sentence.
- **Also:** 353 items share only 170 lines. Twelve bows say the same thing.

### 2.4 Music is cut dead at an invisible line and starts again from the top. Impact 4, effort S
- `scripts/core/sfx.gd:33-40` swaps the track in one frame with no fade. `scripts/world/world.gd:483-486` picks "town" inside one rectangle (x 40 to 86, z 40 to 120) and "wilds" everywhere else, so the farm and docks sound like the town and all four islands sound like a field. Step over the line and back and the tune restarts twice.
- **Fix:** made, in `feel_audio/sfx_new.gd`. A new place must last three seconds, then the tracks cross over 1.6 s. The probe walked over the border and back and the tune did not restart.

### 2.5 In the browser, long music freezes the game when it starts. Impact 3, effort S
- Godot's browser build plays sound as "samples" unless told otherwise, and a [Godot maintainer confirms](https://github.com/godotengine/godot/issues/115331) this decodes the whole file at once.
- **Measured here** with this project's own browser build in Chrome: our 37 s mono track froze it for 70 ms, my 122 s stereo track for **517 ms**, and the same track in stream mode for **1 ms**. In sample mode that track would also take about 43 MB of memory (by arithmetic, not measured).
- **Fix:** `player.playback_type = AudioServer.PLAYBACK_TYPE_STREAM` for music and long loops only. Keep effects as samples, because they start faster. If music crackles on slow machines, raise the web audio latency: one [Godot report](https://github.com/godotengine/godot/issues/87329) says going from 50 to 90 ms cured nearly all of it.
- Sample mode has [no reverb or other bus effects](https://godotengine.org/article/progress-report-web-export-in-4-3/) and [ignores loop offsets](https://github.com/godotengine/godot/issues/100955). So echo must be baked into the files, and a loop must repeat as a whole.

### 2.6 Smaller faults
- Nobody but the player ever plays a working animation. `loop_anim` is only set in `player.gd` and `actions.gd`, never in `npc.gd`. All 25 kinds of townsfolk just stand. S
- `sfx_arrow.ogg` is made and shipped but never played. S
- Two hits close together land on the same spot, moved by at most 8 pixels (`overlay.gd:16`), so one hides the other. S
- 2,046 of the 2,352 possible level-ups (87%) unlock nothing at all, by the game's own list. The tune and rockets are the only reward for those, which makes them matter more. Filling the gaps is for whoever plans content.
- A finished quest shows only "You have finished this quest!" (`windows.gd:377`). The story is thrown away. S

## 3. Item by item

"Made" means a working version is in `feel_proto/` (code) or `feel_audio/` (sound). Links are in section 14 when they are not in the row.

### 3.1 Clicking, hitting and earning

| Item | OSRS | Ours | Gap | Change wanted | Effort | Impact |
|---|---|---|---|---|---|---|
| Click marker | A small cross at the mouse: yellow to walk, red to use something (as far as I know) | The same, drawn on the ground, gone in 0.45 s. `overlay.gd:67-72` | Almost none | Draw it at the mouse, and show the yellow one on the minimap too | S | 1 |
| Text of the action under the mouse | Top left, with the monster's level coloured by danger, [green to red over 10 levels](https://runescape.wiki/w/Combat_level) | The same, but every level is yellow. `overlay.gd:81-89` | You cannot see danger | Colour the level. **Made** (`level_color`). Do the same in the right-click menu | S | 3 |
| XP drops | Rise beside the minimap with skill icons, joined if gained together. Position, size, speed and colour can be set | Never visible (2.1) | Total | **Made** | S | 5 |
| XP counter and goal bar | Total XP, a bar to your goal, shown always or for a while | None | Total | **Made:** the last skill, its XP and a bar to the next level, 8 s after each gain. Add a setting to keep it on | S | 4 |
| Hit splats | Colour by kind: damage, miss, poison, disease, heal and more, with a brighter one for [your highest hit](https://oldschool.runescape.wiki/w/Update:Maximum_Hitsplats_&_Clan_Hall_Changes). Several can show at once | Red star or blue star, on top of each other. `overlay.gd:55-66` | Hard to read, no excitement for a big hit | **Made:** five kinds, four places around the target, a gold rim for your best hit, a small pop when it lands | S | 4 |
| Health bars | Over the target, larger for larger monsters | 40 or 70 pixels wide. Fine. `overlay.gd:44-48` | Small | Show over anything you are fighting, not only after a hit | S | 2 |
| Boss health | [A health overlay for bosses](https://oldschool.runescape.wiki/w/Settings), with an optional name and compact size | None | The final boss looks like a rat with more health | **Made** (`_boss`) | S | 4 |
| Level up | Rockets, a tune for that skill, a box, and [an invitation to the skill guide](https://oldschool.runescape.wiki/w/Update:Cow_Boss_and_Skill_Guide_&_Level-Up_Changes) with what you unlocked. [A grander show at 99](https://oldschool.runescape.wiki/w/Skill_mastery) | A puff of 40 cubes, one tune, a box. `hud.gd:177-188` | Feels like a system message | Rockets and 48 tunes **made**. Add a "See what is new" button that opens the guide at that level, and glow the skill's cell until it is opened | S | 5 |
| Rare finds | [A chat message above a value you choose, and a beam of light](https://oldschool.runescape.wiki/w/Loot_beam) in four colours | The item's small model on the ground and a red dot on the minimap | You can walk past a 1 in 300 drop | Name over any ground item worth over 1,000 coins, a beam over 10,000, the `rare_drop` tune, a red chat line | S | 4 |
| Doing nothing useful | A stock line of text | The same line, word for word | Copied | Three new lines, picked at random | S | 2 |
| Your own special attack | A fourth orb and a bar | None | Fighting is one click | For the combat plan. The bar and orb belong here once it exists | M | 3 |

### 3.2 Movement

| Item | OSRS | Ours | Gap | Change wanted | Effort | Impact |
|---|---|---|---|---|---|---|
| A swing per weapon | Swords stab, slash, lunge and guard. Axes chop, hack and smash. Two-handed swords have six moves. Staffs have three, and fists have a punch and a kick (names in [RuneLite's list](https://github.com/runelite/runelite/blob/master/runelite-api/src/main/java/net/runelite/api/gameval/AnimationID.java)) | Dagger and fists stab. **Everything else shares one slash**, including staffs and two-handed swords. `combat.gd:96` | Total | **Made:** 7 new swings, chosen by weapon and combat style (`Combat.SWINGS`) | S | 5 |
| Carrying a weapon | Own standing, walking and running pose for two-handed swords, staffs, halberds and more | One stance. A huge sword hangs from one hand | Large | **Made:** `stance` for two-handed, staff and bow | S | 4 |
| A movement per tool | Chopping and mining have one for every metal. Net, cage, harpoon, rod and bare hands each differ | One chop, one swing shared by pickaxe, hammer and rake, one fishing pose. Net fishing is done with **empty hands**. `actions.gd:150` | Large | **Made:** net and harpoon. Still to do: pot, sewing, gem cutting, carving, stringing a bow, spinning, lighting a fire, cooking, digging, planting. One line of pose each (section 4) | M | 4 |
| People at work | Traders, smiths and guards have their own idle movements | All 25 kinds stand and breathe | Total | **Made:** 15 kinds have a job (`Npc.IDLE`). Each must stand still at its own anvil, oven or bench and face it: `wander` 0 and a facing in the map | S | 5 |
| Animals at rest | The cow alone has walk, attack, block, ready, death, graze and chew | Sway only. `char_model.gd:197-217` | Large | **Made:** cows and sheep graze, chickens peck. Add: wolf lifts its head to howl, birds hop, spider rubs its legs, cat-like stretch for the lynx | S | 4 |
| Dying | Own fall for each creature | People fall back, animals tip sideways like toys | Large | Four falls: crumple (people), fold legs then roll (four legs), curl up (spiders), break apart (skeleton, golem) | M | 3 |
| Being hit | A flinch for each weapon held | One flinch. Fine for now | Small | Use the shield arm only if there is a shield | S | 1 |
| Emotes | [55](https://oldschool.runescape.wiki/w/Emote), some earned by quests or events | None | Total | **Made:** 24 poses. Needs the tab (5.3). Let a few be earned: the lute after a quest, the salute from the guards, one cheer for each level 99 | M | 3 |
| Turning, stopping, starting | Smooth | Smooth. `mover.gd:62` | None | Leave | | |

### 3.3 Sound

| Item | OSRS | Ours | Gap | Change wanted | Effort | Impact |
|---|---|---|---|---|---|---|
| Music for each place | 866 tracks. [Area mode follows the map](https://oldschool.runescape.wiki/w/Update:Music_System_Improvements_&_Deadman_Tweaks), with borders along walls and cliffs | 4 loops of 32 to 40 s | Total | 36 tracks, 63 minutes (section 8). Seven first | L | 5 |
| Music tab, unlocking | Every track named, red until found, [with a hint for each](https://oldschool.runescape.wiki/w/Music_Player), a counter, a cape for finding all | None | Total | Engine **made** (unlock, choose, shuffle, save). Needs the tab (5.2) | M | 4 |
| Reward tunes | Skill tunes, [three quest tunes by difficulty](https://oldschool.runescape.wiki/w/Quests), others | 2 | Large | 62 **made** | S | 4 |
| A sound for each action | Doors, anvil, tinder, tree falling, each prayer, each exchange button ([RuneLite's list](https://github.com/runelite/runelite/blob/master/runelite-api/src/main/java/net/runelite/api/SoundEffectID.java)) | 34 sounds shared by everything. Opening a window, digging, eating a cake and catching a shark have none or a borrowed one | Total | Section 9 | L | 5 |
| Several takes of each | At least for the anvil, which has two ([RuneLite's list](https://github.com/runelite/runelite/blob/master/runelite-api/src/main/java/net/runelite/api/SoundEffectID.java)). I could not find out how common it is | Always the same file, bent by up to 5% | A tree is chopped 25 times a minute with one sound | 3 or 4 takes for anything heard more than once a minute. **Made** for 20 | in the row above | 5 |
| Creatures | [Attack, hit and death sounds](https://oldschool.runescape.wiki/w/RuneScape:SFX) for each | None. Every monster dies in silence | Total | 21 families, 104 files. Goblin and cow **made** | M | 5 |
| Footsteps | As far as I know, OSRS has almost none for the player | None | Not a gap with OSRS | Worth adding quietly: 7 grounds, 28 files **made**. Give it its own switch | S | 3 |
| Sounds of a place | [Area sounds with their own volume](https://oldschool.runescape.wiki/w/Audio), such as gulls and surf by the sea | None at all | Total | Fires, fountain, furnace, mills, altars and 14 beds. Engine, fire and shore **made** | M | 5 |
| Distance | Area sounds fade as you walk away, as far as I know | Everything is at one volume | Large | `Sfx.at(id, position)`. **Made** | S | 4 |

### 3.4 People and words

| Item | OSRS | Ours | Gap | Change wanted | Effort | Impact |
|---|---|---|---|---|---|---|
| Talking heads | [An animated face](https://oldschool.runescape.wiki/w/Chathead) for every line, with moods | A name and text. `hud.gd:207-214` | The single biggest visual gap in conversations | **Made:** the speaker's real model, moving mouth and eyebrows, 7 moods picked from the words, so none of the existing conversations need editing | S | 5 |
| Words over heads | People say things [by themselves](https://oldschool.runescape.wiki/w/Template:Overhead), some use your name | Two lines in the whole game, both when you steal. `actions.gd:386`, `:403` | The town is silent | **Made:** 17 kinds of people, 49 lines. 23 lines were heard in three minutes in the square, never two neighbours at once | S | 5 |
| Examine | [Almost everything](https://oldschool.runescape.wiki/w/Examined), often with a joke | People, items and usable objects. 2,066 pieces of scenery of 56 kinds have none. 353 items share 170 lines | Large | New lines (2.3). Let bushes, fences, barrels, signs, statues, banners and beds be examined | M | 4 |
| Visitors | [Strangers who find you](https://oldschool.runescape.wiki/w/Random_events), leave after a minute, and give a small reward | None | The world never comes to you | Six visitors, one every 30 to 60 minutes: a lost courier, a card player, a bee-keeper chasing bees, a painter who wants you to stand still, a child with a riddle, a very old knight. Off switch in settings | L | 3 |
| Followers | 71 pets | None | | Ten small followers: one for each boss and for some skills, using existing models at 0.35 size | M | 3 |

### 3.5 Panels and windows

| Item | OSRS | Ours | Gap | Change wanted | Effort | Impact |
|---|---|---|---|---|---|---|
| Side tabs | 14, in two rows (as far as I know): combat, skills, summary and quests, bag, worn, prayer, magic, then chat channel, friends, account, log out, settings, emotes, music | 8 in one row. `hud.gd:5` | It looks small | 14 tabs (5.1) | M | 4 |
| Skill guides | Lists by section, showing what you can already do | One list per skill. 24 skills, up to 80 lines each, but **Hitpoints is empty and Agility has 2**. `windows.gd:361` | Medium | Sections down the left (Trees, Axes, Extras), a green tick for done, a bar to the next unlock, open at your level | S | 3 |
| Quest list | [Red, yellow and green](https://oldschool.runescape.wiki/w/Quest_List), with a filter button | The same colours, 3 quests, mixed with 30 tasks. `panels.gd:220` | Fine for 3, not for 30 | Sort and filter: ready, in progress, done, by length | S | 3 |
| Quest journal | [What you did and what you earned](https://oldschool.runescape.wiki/w/Quest_List). As far as I know, finished steps are struck through | Only the current step | Large | Every step kept, older ones struck through, items ticked as you get them, a "Show on map" button (5.4) | M | 4 |
| Quest finished | A scroll with the reward list, and a tune | A small box, one line of reward | Medium | A wide scroll that unrolls in 0.4 s, the reward item turning in 3D, each reward on its own line, quest points total, tune by size | S | 4 |
| Summary | [Levels, goals, achievements at a glance](https://oldschool.runescape.wiki/w/Character_Summary) | None | Large | 5.5 | S | 3 |
| Collection log | 1,925 slots in groups, with ranks | None | Large | 207 slots from drops and catches we already have (5.6) | M | 4 |
| Item details | Weapon and armour numbers in an equipment screen | **Nothing in the game shows an item's own numbers.** You must wear it and compare the totals. `item_slot.gd` has no tooltip | Large | A card on hover: name, what it needs, its numbers, and green or red arrows against what you wear (5.7) | S | 5 |
| Shop prices | Shown when you ask | The same: one click per item, answer in the chat box | Dated on purpose | Print the price under each item, red if you cannot afford it | S | 3 |
| Bank | [Tabs, placeholders, any amount, search](https://oldschool.runescape.wiki/w/Bank) | One list, search, 1, 5, 10, all. `windows.gd:46-99` | Fine until about 80 kinds of item | Drag to reorder, 8 tabs, "X" amount, "all but one", placeholder | M | 3 |
| Chat box | Tabs that filter: all, game, and people | One endless box, no filter, 120 lines. `hud.gd:145-161` | The most looked-at panel is empty | Tabs: All, Game, People, Loot, Rewards. Times on or off. Keep 500 lines. Join repeats: "You get some logs. (12)" | S | 3 |
| Settings | [Search, groups, dozens of choices](https://oldschool.runescape.wiki/w/Settings), key bindings | Two sliders and three buttons. `panels.gd:247-270` | Reads as unfinished | 34 settings in 6 groups (5.8) | M | 4 |
| Keys | Tabs on function keys you choose, [Shift-click to drop](https://oldschool.runescape.wiki/w/Settings), Ctrl-click to run, numbers for amounts | F1 to F8, M, R, I, Space, 1 to 5 | Medium | 5.9 | S | 4 |
| World map | [Icons with a key that flashes them, search, zoom, overview](https://oldschool.runescape.wiki/w/World_Map), dungeon links | One fixed view, place names, coloured dots for altars, a coin for bank chests. `map_view.gd:28-43` | Large | 5.10 | M | 4 |
| Minimap | [Icons for shops, banks, water](https://oldschool.runescape.wiki/w/Mini-map) and quest starts. Clicking the compass faces north | Dots only. The N is a letter, not a button. `minimap.gd:64-83` | Large | 27 icons shared with the map, compass button, wheel to zoom | S | 4 |
| Status orbs | Health, prayer, run, special | Three. `hud.gd:295` | Small | Pulse health red under 25% with a soft heartbeat. Show time left on potions as small icons under the orbs | S | 3 |
| Title screen | [Its own theme tune, moving flames, art that changes for big updates](https://oldschool.runescape.wiki/w/Main_menu) | A form over the town square with the words **"Five small islands"** (`hud.gd:350`) and the town tune | It tells the player it is small | 5.11 | M | 4 |
| Loading | A short message when the area changes | Browser: a good bar. Desktop: a picture, then a pause | Small | One tip per load, 30 tips, written for our game | S | 2 |

## 4. Motion: what to build

All movement is poses worked out in code (`char_model.gd`), so a new one costs a line or two and no modelling. Numbers are degrees in the order x, y, z. For arms, a negative x lifts forward (-90 is straight ahead, -170 is overhead). To bring a hand to the middle, the right arm takes a **positive** y and the left arm a **negative** one. The game's own `eat`, `pray` and `craft` have this the wrong way round, so the hands drift apart. The patch corrects them.

### 4.1 Which swing for which weapon (made: `Combat.SWINGS`)

| Weapon | Accurate | Aggressive | Defensive |
|---|---|---|---|
| Fists | punch | kick | punch |
| Dagger, sword | stab | slash | guard (a short cut from behind the shield) |
| Battleaxe, axe | slash | hack (over the shoulder, body behind it) | guard |
| Pickaxe | stab | hack | guard |
| Greatsword | cleave (side to side, both hands) | hack | cleave |
| Staff | stab | pound (two hands, straight down) | pound |
| Bow | bow | bow | bow |
| Thrown | throw | throw | throw |

**Still to do:** show the arrow on the string and move the right hand back as it is drawn, so that letting go is visible. Give each spell strength its own cast: one hand for the weakest, two hands for the middle, both arms overhead for the strongest.

### 4.2 Making things: one pose each, not yet made

| Pose | For | Pose |
|---|---|---|
| `light` | Lighting a fire | Kneel: legs -70 and -20, shins 95 and 80, y -0.42. Arms -48 with y 30 and -30, hands together. Right forearm strikes at 5 a second |
| `sew` | Leather, furs | Sit if there is a seat, otherwise stand. Left arm holds still at -46, right forearm draws out sideways 0 to 45 once a second |
| `carve` | Bows, shafts | Left arm -40 holding the wood, right forearm pushes away from -95 to -40 twice a second |
| `string` | Stringing a bow | Both hands at the belt, then right arm from -20 to -150 over 0.9 s |
| `chisel` | Gems | Both forearms -88, head 26, right hand taps at 4 a second |
| `spin` | Wheel, loom | Left arm -52 still, right hand circles (y ±14, x ±10) at 1.4 a second, right foot taps |
| `cook` | Range, fire | Right arm -56, forearm shakes ±8 at 3 a second, lean 10, step back half a tile when food burns |
| `dig` | Spade | Both hands on the tool, torso 22, push down with the right leg from -50 to 0, lift |
| `sow` | Seeds | Walk half a step, right arm sweeps y -40 to 40 |
| `pot` | Lobster pot | Both arms -70, throw to -20 with torso 28, wait, haul back in three pulls |
| `offer` | Bones on an altar | Kneel, both arms rise from -30 to -110 over 1.2 s |

### 4.3 Falls
- `crumple` (people, goblins): knees go first (shins 0 to 100 in the first 40%), then roll to the side by 80 degrees.
- `roll` (cow, wolf, sheep, lynx): legs fold to 60, then the body turns 90 over 0.5 s and settles with one small bounce.
- `curl` (spider, crawler): all legs to 80 inward, flip over in 0.35 s.
- `fall_apart` (skeleton, golem): hide the joints' parents, let each part fall with its own spin for 0.9 s. Eight parts at most.
- Leave the body for 3 ticks as now, then sink it 0.4 into the ground instead of blinking out.

### 4.4 Faces (made)
- `tools/build_characters.py` now gives people a separate `mouth`, `browL` and `browR`. The new `char_human.glb` is in `feel_proto/assets/models/`.
- `_face()` moves them. Moods: talk, happy, angry, sad, think, laugh, shock, or none for listening.
- `Hud._mood()` picks a mood from words such as "disaster", "thank" or "hmm". A writer can force one by starting a line with `[sad]` (add that check when the conversations are reworked).
- **Still to do:** blink every 3 to 6 s (scale the eyes to 0.1 for 0.1 s, which needs the eyes as separate parts), and give animals and monsters a head shot by setting the camera height from their `pick_height`.

### 4.5 Putting a hand exactly where it belongs
Do not guess angles. `feel_proto/tests/find_pose.gd` tries every angle of one arm and reports the best one for any point on the body or weapon. Results, as arm x, arm y, forearm x:

| Hand to | Right arm | Left arm |
|---|---|---|
| Chin | -56, 54, -100 | mirror y |
| Mouth | -72, 54, -90 | mirror y |
| Brow (salute) | -112, 45, -80 | mirror y |
| Eyes | -96, 54, -80 | -96, -54, -80 |
| Greatsword at rest | -26, 18, -62 | -56, -45, 0 |
| Greatsword held out to the side | -80, 20, -14 | -72, -27, -10 |
| Greatsword raised | -150, 16, -24 | -128, -63, -10 |
| Staff raised, two hands | -150, 16, -24 | -104, -90, -10 |
| Staff brought down | -58, 14, -24 | -80, -72, -10 |

## 5. The interface: what to build

Measurements are in the 800 by 720 base view the game already uses. Keep the stone, parchment and bevel looks. They are good.

### 5.1 Fourteen tabs
- Panel stays 236 wide. Tabs become two rows of seven, each tab 33 by 34: one row above the panel, one below. Total height grows by 36.
- **Top:** Combat, Skills, Journal, Bag, Worn, Prayer, Magic. **Bottom:** Summary, Collection, Followers, Music, Emotes, Settings, Leave.
- A tab with news glows until opened: a new track, a new log entry, a level with something new.
- Clicking the open tab again hides the panel. That is standard in OSRS as far as I know, and gives the browser player more room.
- Code: `Hud.TABS`, `_build_side()`, one `_music()`, `_emotes()`, `_summary()`, `_log()` in `panels.gd`. Icons 23 by 23 in `assets/ui`, made the same way as the present ones.

### 5.2 Music tab
- Top line: the name of the track now playing, scrolling if it is long. Under it three buttons 72 wide: Area, Shuffle, One track. Then a slider for volume.
- A list, 20 pixels a row: green for the one playing, white for found, red for not found. Click to play. Right-click a red one for its hint ("Somewhere near still water").
- Bottom line: "12 of 36 found".
- Finding all of them earns a cape and the lute emote.
- Data: `Sfx.TRACKS`. Save: `Sfx.to_dict()` and `from_dict()` are written. Call them in `Game.to_dict()` and `from_dict()`.

### 5.3 Emotes tab
- A grid of 4 by 6 cells, 54 by 50, each with a small figure in the pose. Render the icons once with `studio()` in `feel_proto/tests/screenshots.gd`, 48 by 48.
- Ones not earned are dark, with a tooltip that says how to earn them.
- Click plays it for 3 s, stops if you walk. Nearby people answer: wave back within 5 tiles, clap when you dance. That one touch makes a lonely town friendly, and costs about 20 lines.

### 5.4 Journal
- Quest list: a filter button for Ready, In progress, Done, and a sort by name, length or level. Colours as now.
- Quest page: replace `stages: {1: "..."}` with `log: [[1, "Marla needs an egg, milk and flour."], [2, "..."]]`. Draw every entry up to the current one. Older ones get a line through them: `RichTextLabel` has `[s]`.
- Item lines tick themselves: "- An egg" turns grey and struck through when `Game.has("egg")` or once handed over.
- Buttons at the bottom: Show on map (flashes a ring there), and Read again for finished quests.

### 5.5 Summary
Name and picture, combat level, total level, quest points, time played, coins earned, monsters defeated, deaths, tracks, log entries, achievements, laps, best race times. Each line is a button to its page. Needs `Game.played` and six counters.

### 5.6 Collection log
- Groups down the left: Bosses, Monsters, Trees and rocks, Fish, Traps, Crops, Sea, Quests, Shops, Oddities. Entries in the middle. Item grid on the right, dark until found, with a count.
- Fill it from data that exists: `DB.NPCS[...].drops`, `DB.ROCKS`, `DB.FISHING`, `Hunter.PREY`, `Sea.SALVAGE`. I counted 207 slots there already: 112 from monsters, 28 from salvage, 24 from traps, 11 from rocks, 10 each from fish and crops, 6 each from trees and stalls.
- First time: a parchment strip slides down from the top for 3 s with the item's picture, the `log_entry` tune plays, and the Collection tab glows.
- Ranks at 40, 80, 120, 160 and all, each with a small reward.

### 5.7 Item card
Shown after 0.35 s of hovering over any item in the bag, bank, shop, exchange or worn tab. 170 wide. Never off screen.
```
Steel sword
Needs Attack 5
Attack   +15   (green arrow, +8)
Strength +14   (green arrow, +8)
Speed    4
Shop 208    Exchange 237
```
Those are the sword's real numbers, against a bronze one.
Food shows how much it heals. Potions show what they do and for how long. Ingredients show what they are used in (up to three, from `DB.recipes`). Setting: Item cards on, off, or only with Shift held.

### 5.8 Settings: 34 choices in a window with a search box
- **Sound:** all, music, effects, place, footsteps, reward tunes, quiet when the window is not in front.
- **Picture:** full screen, interface size (100, 125, 150, 200), roofs (hide near, always hide), view distance, shadows, smoothing, frame limit.
- **Controls:** camera speed, turn the wheel round, middle-mouse drag, Shift to drop, Ctrl to run once, key for each tab, one-button mouse.
- **Feedback:** XP drops on or off, their size and side, counter (always, fade, off), hit splats (all, mine), item cards, names on ground items above a value you type.
- **Game:** warn before dropping something worth over a value, warn before entering danger, visitors on or off, 24-hour clock in chat.
- **Help:** show tips again, reset this page.
Save them apart from the character, in `user://settings.json`, so a new game keeps them.

### 5.9 Keys

| Key | Does | Now |
|---|---|---|
| F1 to F7, then your choice | Tabs | F1 to F8 |
| Space | Carry on talking, or make the first thing in the list | Talking only |
| 1 to 9 | Choose an answer, or the thing to make | 1 to 5, answers only |
| Shift and click | Drop | none |
| Ctrl and click | Run there once | none |
| Alt | Show the names of everything on the ground | none |
| Enter | Search, in the bank and exchange | none |
| Esc | Close the window, then the panel | window only |
| Tab | Back to the last tab | none |
| Home, or the compass | Face north | none |

In the browser, check by hand that F1, F5, F11 and F12 reach the game and not the browser. I could not test that.

### 5.10 World map and minimap icons
- One picture of 27 icons, 16 by 16, drawn once: bank, general shop, weapon shop, armour, bows, magic, food, fishing shop, farming shop, herbs, furs, builder, sawmill, furnace, anvil, range, water, altar, rune altar, tree (rare), mine, fishing spot, quest, slayer, dungeon, harbour, races.
- Generate positions from the map: `map.objects` and `map.npcs` already hold them. Group identical icons within 4 tiles.
- **Map window:** drag to move, wheel for 4 zoom steps (2, 4, 6, 8 pixels a tile), a key on the left that flashes that icon in yellow rings when clicked, a search box that lists places, shops and people, a button for each floor and island, and your own pin with a line on the minimap.
- **Minimap:** the same icons at 12 by 12, clipped to the circle, plus a compass you can click and the wheel to zoom from 3 to 6 pixels a tile.
- Quest starts show as a small star until taken. Once taken, the next step's place pulses.

### 5.11 Title, loading and leaving
- Drop the line "Five small islands". Say nothing about size.
- **Title:** a slow flight over four real places (docks at dawn, forest, crypt gate, open sea), 12 s each with a fade, behind a large name drawn in `font_big` with a lit edge. Two torches with the fire from `world_object.gd` stand either side. Music `title` (track 1). Buttons: Continue (with name, level, place and time played under it), New game, Settings, Credits.
- **New character** becomes its own screen after New game, with a turning model, not a form on the front page.
- Three save slots.
- **Leave tab:** Save and leave, a line that says when it last saved, and a tip.
- **Every fade** (stairs, teleports, boats) shows the place name in the middle for 1.2 s the first time you go there, with the `new_place` tune.

### 5.12 Small touches that cost almost nothing
- Buttons sink by one pixel when pressed and make a soft wooden tick.
- Items in the bag give a small jump (2 pixels, 0.1 s) when they arrive.
- The bag tab flashes red once when something does not fit.
- The mouse pointer changes over people (speech), monsters (sword), trees (axe), rocks (pick), water (rod). Setting: on by default. Draw seven 24 by 24 pictures.
- A soft white outline on what is under the mouse. In this renderer: draw the mesh again, grown by 0.02 with front faces hidden, unshaded.
- A destination square on the ground, 1 tile, 35% white, until you arrive.

## 6. Our sound, measured

Made with ffmpeg and `feel_audio/tools/analyse.py`. Raw numbers: `feel_audio/before/measured.txt`.

| | Town, wilds, sea, depths today | My town prototype | What it means |
|---|---|---|---|
| Length | 37, 34, 40, 32 s | 122 s | Ours repeats 97 times an hour in town. Mine 29 |
| Channels, rate | Mono, 22,050 Hz | Stereo, 44,100 Hz | Mono music sits inside your head |
| 95% of the energy lies below | 678, 603, 721, 334 Hz | 2,067 Hz | Ours has a melody and nothing to hang on it |
| 99% below | 1,044, 883, 1,109, 506 Hz | 3,402 Hz | |
| Energy above 2,000 Hz | 0.00% in all four | 5.3% | No attack, no breath, no air |
| Loud seconds against quiet ones | 1.8, 1.8, 1.6, 2.0 dB | 5.7 dB (about 10 dB between the introduction and the last tune) | Ours never gets louder or softer |
| Separate tones sounding together (both measured at 22,050 Hz) | 14, 13, 14, 8 | 73 | Thin against full |
| Parts | 2 (a sine "flute" and one plucked pattern) | 16 | All four tracks use the same two instruments and **the same eight-note pattern in every bar** (`make_audio.py:44`) |
| Tuning | Slides by up to an octave on held notes | Within 2 cents for plucked and wind notes | 2.2 |

**Effects.** All 35 are mono at 22,050 Hz and 0.05 to 2.5 s long, with one take each. Six are little more than one gliding tone (`hurt`, `death`, `bow`, `jump`, `pickup`, `splashspell`). In `effects_compare.png` you can see that each is one flat block that stops dead. A real blow has three parts: a sharp start, a body that rings and fades, and a tail with debris and echo. The files also differ by 14 dB in loudness with no plan behind it: the bell reaches -14.9 LUFS and chopping, one of the sounds you hear most, only -28.4 (figures from the platform review, `audit/out/platform_work/audio2.txt`).

**What I could not do:** listen. Everything here is judged by measuring, by looking at spectrograms, and by checking the notes against their chords. Someone must listen before it ships, above all to the choir, the horns and the goblin.

## 7. How to make far better sound with Python and numpy

`feel_audio/synth.py` (299 lines, needs only numpy and ffmpeg) is the instrument set. Every instrument is `name(note, seconds, strength, seed)` and takes 15 to 250 ms a note to make.

### 7.1 The one trick that makes this fast
Pure Python loops over samples are far too slow, and scipy is not installed. So every filter is written as a **frequency response** and applied with one FFT (`fx()`). The responses are those of real analogue filters, so nothing sounds before the hit. The same trick solves a whole vibrating string at once: the [Karplus-Strong loop](https://ccrma.stanford.edu/~jos/pasp/Extended_Karplus_Strong_Algorithm.html) becomes one division, which allows any delay length, so the string is exactly in tune.

### 7.2 The instruments

| Instrument | How it works | The numbers that matter |
|---|---|---|
| Lute, harp, bass, dulcimer | String loop: a short pluck, a comb for where it is plucked, a loss that grows with pitch, a little stiffness, then a wooden body made of 4 to 7 resonances | Pluck point 0.09 (dulcimer) to 0.32 (harp). Ring 2.2 to 4.2 s. Loss starts at 620 Hz (bass) to 4,200 (dulcimer). The lute has two strings a note, 1.5 to 4 cents apart |
| Flute | Six harmonics, breath noise around the note, a puff at the start, starts 1% flat for 20 ms | Vibrato 5.2 a second, 0.4%, fades in after 0.2 s |
| Horn | Up to 26 harmonics through a cut-off that **follows the loudness**. That is what makes brass sound like brass | Cut-off 330 Hz soft to 1,830 Hz loud |
| Fiddle, cello, section | A clean sawtooth for each player, own tuning, own vibrato, own start time, then body resonances at 275, 460, 560, 1,000 and 2,500 Hz | 6 players, 4.5 cents spread, up to 22 ms late |
| Reed (shawm) | Two sawtooths apart, giving a narrow pulse, through resonances at 520, 1,050 and 2,900 Hz | |
| Organ | One set of pipes per stop, each with 6 harmonics and its own puff of air. Low pipes speak slower | Stops at 0.5, 1, 2, 3, 4 times the note |
| Choir | 8 sawtooth voices, each drifting and wavering differently, through the resonances of a mouth saying "a", "o" or "u" | Mouth resonances from [published tables](https://www.scribd.com/document/944284019/Formant-Table), high and low voices apart |
| Drums, timpani | 9 ringing modes of a skin (1, 1.59, 2.14, 2.30, 2.65 ...), a pitch that drops in the first 28 ms, a slap of noise | War drum 58 Hz, tabor 150 Hz, tap 310 Hz |
| Tambourine, shaker, cymbal roll, glockenspiel, tower bell | Lists of modes or filtered noise | The bell's hum is an octave under its name |

### 7.3 Space
`space()` builds an echo pattern: 14 early bounces, then noise that dies away, with high notes dying first in seven bands. Modelling a room's tail as [decaying noise](https://arxiv.org/html/2403.20090v1) goes back to Moorer in 1979. Six rooms are ready: town 1.25 s, hall 2.2, chapel 3.6, cave 3.0, outdoors 0.7, wood 0.5. Bake it into the files, because the browser cannot add it.

### 7.4 Why the loop has no seam
A song is mixed on a circle. A note or an echo that runs past the end comes back in at the start, and the echo itself is a circular FFT. The step at the join measures 0.001.

### 7.5 Dynamics and human hands
- Every note is nudged by about 7 ms and 4.5% in strength, and picks one of three takes.
- Every phrase swells to its middle (`rise`), notes on the beat are 5% stronger, repeated patterns stress the first and fifth note.
- Each section has its own strength (`LOUD` in `track_town.py`), and instruments get brighter as they get louder.

### 7.6 Mixing without ears
`Part` measures how loud each player is while playing, using a short version of the broadcast loudness rule, and sets it to a level you name. **Tune 0, second tune -5, lute -8, bass -7, held strings and drums -11, harp -10, bells -13, tambourine -17.** Those worked out sensibly on the meters. Keep them as the starting point.

### 7.7 Writing a track
1. Pick a place, a mood and a **mode**, not just major or minor. The town uses G major with an F chord, which is what gives it an old sound.
2. Write an eight-bar tune with one idea that comes back (town: three notes falling, then three rising) and one surprise.
3. Write chords in one line. Write a second tune under it in thirds and sixths, and answers in the gaps.
4. Plan at least four sections with different players, a quiet start, one peak at about three quarters, and an ending that leads back.
5. Run `tools/check_harmony.py`. It lists long notes that are outside their chord and places where two tunes rub. In the town theme it found one, and that one is wanted.
6. Make it, then compare with these targets.

**Targets for every track:** 60 s or more (most 90 to 140), 5 parts or more, 4 sections or more, 5 dB or more between loud and quiet seconds, 3% or more of the energy above 2 kHz (less is fine underground), sides 4 to 14 dB under the middle, -19 LUFS give or take 1, peak under -1.5 dB, join under 0.01.

One track is 50 to 115 lines and took 46 to 103 s to make on this busy machine. Two are there to copy from: `track_town.py` for lively pieces, `track_depths.py` for sparse ones (12 parts, 200 notes, 137 s, 11 dB from quiet to loud). Compose the other 34 by hand in this form. Do not generate tunes at random: a random tune is what makes music sound like a demo.

### 7.8 Making effects
`feel_audio/effects.py` models the event, not the sound:
- **Something hits something:** a crack (noise, 3 to 8 ms), the ringing of what was hit (a list of modes), the weight behind it (a falling thump), then what falls off (random ticks, more early than late), then a little of the room.
- **Water:** a slap, spray, then a crowd of bubbles. One bubble is a fading tone at 3,000 Hz divided by its radius in millimetres that rises slightly in pitch ([van den Doel's model](https://repository.gatech.edu/entities/publication/dcc121b6-5fdb-42db-b758-971522f01c70)). 150 of them make a splash.
- **Voices:** a buzz sliding in pitch through a mouth, with growl. Goblins sit at 230 to 520 Hz, cows at 96 to 140.
- **Swings:** noise handed from a low band to a high one and back.
- **Fire:** low flutter, hiss, and crackles that come in flurries.

**Takes.** Each function has a take number that changes sizes, strengths and timing. Make 3 or 4 for anything heard more than once a minute, 2 for the rest, 1 for rewards. One guide describes [five takes of each of three layers](https://bugnet.io/blog/how-to-implement-footstep-variation-to-avoid-repetition) for footsteps. Never play the same take twice running.

**Loudness.** `save(loud=...)` levels each file by its loudest 0.4 s, checked with ffmpeg. Most takes land within 0.5 dB. The worst is 2.6 dB quiet, because its peak reached the limit: steps -31, gulls -27, beds and loops -28, cow -24, doors -23, coins and water -22, tools -21, creatures -20, blows -19.5. Reward tunes average -17, music -19.

### 7.9 Size

| | Files | Size |
|---|---|---|
| 36 tracks, 63 minutes, 32 kHz, quality 0 (50 kbit/s, measured) | 36 | about 24 MB |
| 383 effects at 12.6 KB each (measured average) | 383 | about 4.8 MB |
| 62 tunes at quality 1 (4.8 MB at quality 3) | 62 | about 3.5 MB |

The browser build is 36 MB today. Put the seven first tracks, the effects and the tunes in the main file (about 14 MB more). Fetch the other tracks when a player first gets near, with `HTTPRequest` and [`AudioStreamOggVorbis.load_from_buffer`](https://docs.godotengine.org/en/latest/classes/class_audiostreamoggvorbis.html), and keep them in `user://`. I did not test the fetching. OSRS itself [plays its music at 22,050 Hz](https://oldschool.runescape.wiki/w/Soundbank), so 32,000 is generous.

## 8. Every piece of music the game needs

36 tracks, 63 minutes. The number on the left is the order: **1** first (7 tracks), **2** next (11), **3** last (18). All names and tunes are my own. I have not compared the names with OSRS's 866 titles, so check them on the wiki before shipping. The same list as data: `feel_data/music_list.json`. If the map grows, give each new named place its own line here.

| | Id | Name | Where | Metre, tempo | Key | Tune | Under it | Beat | Shape and mood | Room | Seconds |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | `title` | Lanterns Lit | Title screen | 4/4, 72 | D major to B minor | horns, then choir 'a' | harp, strings, organ pedal | timpani, one cymbal swell | starts with one bell and a harp, opens out at bar 9 | chapel | 130 |
| 1 | `town` | Market Morning | Hearthmoor town | 3/4, 112 | G with an F chord (Mixolydian) | flute, fiddle, horns | lute, harp, bass, strings | tabor, tambourine | MADE: see the prototype | town | 122 |
| 1 | `forest` | Under Grey Oaks | Greyoak Forest | 4/4, 76 | E Dorian | flute (low) | harp, strings held | none, a shaker late on | tune answers itself across the stereo | outdoors | 135 |
| 1 | `wilds` | Off the Path | Open country | 4/4, 96 | D Mixolydian | horn, then fiddle | lute, strings, bass | tabor in the second half | a walking tune with a view at the top | outdoors | 140 |
| 1 | `depths` | Under the Hill | Hollow Depths, upper | 4/4, 56 | E Phrygian | choir 'u', then 'a' | cello and bass drone | big drum every 4 bars | MADE: see the second prototype | cave | 140 |
| 1 | `boss_king` | He Is Awake | The Hollow King | 4/4, 138 | C minor | horns | strings in eighths, organ, choir 'a' | big drum, timpani, swells | four parts of 16 bars, the third in half time | chapel | 110 |
| 1 | `sea` | Fair Wind | Saltwhistle Sound, aboard | 6/8, 104 | D major | fiddle, then horns | lute, bass, strings | tabor | rolls: every phrase leans on beat 4 | outdoors | 135 |
| 2 | `house` | Own Front Door | Your house and the Timber Yard | 4/4, 100 | C major | lute | second lute, glockenspiel | hammer taps on 2 and 4 | neat, pleased with itself | wood | 95 |
| 2 | `farm` | Wheat to the Waist | Millbrook Farm | 6/8, 96 | D major | flute, reed answers | lute, bass | tabor | lazy jig, stops for two bars as if to look up | outdoors | 115 |
| 2 | `docks` | Tar and Rope | Saltwhistle Docks | 4/4, 108 | A Dorian | fiddle | dulcimer, bass | stamped tabor | verse and chorus, chorus doubled by voices on 'o' | outdoors | 120 |
| 2 | `goblins` | Pots and Bones | Goblin Camp | 5/4, 126 | A Phrygian | reed | bass, dulcimer | pots, bones and big drum | crooked, rude, stops dead twice | outdoors | 80 |
| 2 | `mine` | Ironback | Ironback Mine | 4/4, 92 | D minor | horn | dulcimer, low strings | anvil on 3, tabor | work song: call by one horn, answer by two | cave | 110 |
| 2 | `ashfields` | Cold Embers | The Ashfields | 4/4, 58 | C# minor | cello | choir 'u', harp in single notes | distant big drum | almost nothing happens, on purpose | cave | 125 |
| 2 | `wilds_2` | Long Grass | Open country, second track | 6/8, 80 | F major | flute | harp, cello | none | soft, for the third hour | outdoors | 130 |
| 2 | `boss_drake` | Scales and Smoke | The Ember Drake | 7/8, 132 | D Phrygian dominant | reed and horn | low strings, dulcimer | war drums | lurching, never the same foot twice | cave | 95 |
| 2 | `strait` | Green Water | Palm Strait and Coconut Key | 4/4, 98 | F Lydian | glockenspiel and flute | harp, bass | shaker, hand drums | sunny, off the beat | outdoors | 115 |
| 2 | `ice` | White Breath | Frozen Reach | 4/4, 62 | B minor | choir 'u', solo voice | strings high and held | none | very wide, very thin | chapel | 125 |
| 2 | `cinder` | Red Sky, Black Sand | Cinder Sea and Cinder Isle | 4/4, 88 | E Phrygian | horn low | cello, big drum roll | slow war drums | heat: chords that swell and never arrive | cave | 120 |
| 3 | `town_dusk` | Shutters Down | Hearthmoor, second track | 3/4, 84 | G major | solo fiddle | harp, low strings | none | the town tune, slower, half its notes, a cadence that waits | town | 110 |
| 3 | `chapel` | Small Bells | Chapel and chapel green | free, 60 | F Lydian | choir 'o' | organ (8 and 4 foot) | tower bell every 8 bars | long notes, much space | chapel | 105 |
| 3 | `graves` | Crooked Stones | Graveyard | 3/4, 70 | G minor | glockenspiel | strings held, organ | none | a slow waltz with one wrong note in every phrase | chapel | 100 |
| 3 | `course` | Quick Feet | Fenn's Course | 4/4, 148 | G major | fiddle | lute, bass | tabor, shaker | reel in two parts, eight bars each | town | 75 |
| 3 | `bandits` | Nothing in the Sack | Bandit Hollow | 4/4, 104 | E minor | reed and bass in unison | lute off the beat | brushed drum | tiptoe, a loud chord, tiptoe | outdoors | 95 |
| 3 | `pond` | Heron's Patience | Willow Pond | 3/4, 66 | B flat major | harp | flute far away, strings | none | rings widen: each phrase one bar longer | outdoors | 120 |
| 3 | `traps` | String and Moss | Trapper's Camp | 6/8, 88 | D Dorian | flute | lute, bass | hand drum | listens as often as it plays | outdoors | 100 |
| 3 | `stones` | Standing Stones | Rune altars | free, 54 | whole tones over D | glockenspiel, choir 'u' | organ pedal, dulcimer | none | one chord a bar, never settles | chapel | 90 |
| 3 | `depths_deep` | The Weight Above | Hollow Depths, lower | 4/4, 50 | F# diminished | bowed low strings | organ 16 foot, bell | heartbeat on the big drum | louder, then suddenly empty | cave | 130 |
| 3 | `fight` | Backs to the Wall | Any tough or special monster | 4/4, 144 | A minor | fiddle | bass, strings | tabor, big drum | short and restless | outdoors | 70 |
| 3 | `gull` | Keeper's Lamp | Gull Rock | 3/4, 90 | G major | reed (soft) | lute, bass | none | two old friends talking | town | 90 |
| 3 | `frost` | Furs by the Fire | Frostholm | 4/4, 92 | A minor to C major | fiddle | lute, dulcimer, cello | stamps and claps | cold outside, warm inside: the key change | wood | 105 |
| 3 | `race` | Round the Buoys | Boat races | 4/4, 156 | D major | fiddle and flute together | lute, bass | tabor at a gallop | one minute, key goes up at half way | outdoors | 60 |
| 3 | `quest_comic` | Flour Everywhere | Light quests | 2/4, 120 | C major | reed | bass, dulcimer | tabor | trips over itself | town | 60 |
| 3 | `quest_dark` | What the Priest Knows | Serious quests | 4/4, 64 | G minor | cello | organ, choir 'o' | none | questions, no answers | chapel | 100 |
| 3 | `quest_end` | Bitter Crown | After the Hollow King falls | 3/4, 60 | C minor to C major | choir 'a' | strings, harp | one bell at the end | the king's tune, forgiven | chapel | 95 |
| 3 | `event` | A Stranger Calls | Random visitors | swing 4/4, 112 | B flat major | reed and glockenspiel | bass, lute | brushed drum | odd but friendly | town | 45 |
| 3 | `arena` | First Past the Post | Any timed activity | 4/4, 150 | E Dorian | dulcimer | bass, strings | tabor, big drum | builds one part every 8 bars | town | 80 |
**How music behaves in the game** (made in `sfx_new.gd`): the place asks for its track; the place must last 3 s before anything changes; tracks cross over 1.6 s; when a track ends there are 25 s with only the sounds of the place; a reward tune dips the music to a quarter; the first time a track plays, chat says you found it.

## 9. Every sound effect the game needs

166 kinds, 383 files: 22 kinds have a prototype, 22 exist as one weak take, **122 are silent today**. The same list as data: `feel_data/effects_list.json`. Names in brackets are functions in `effects.py`. "voice() 110 to 160 Hz" means: call that function with those pitches.

**Gathering: 19 kinds, 45 files**

| Effect | Takes | How to make it | Now |
|---|---|---|---|
| `chop` | 4 | chop() | prototype made |
| `tree_fall` | 2 | creak 1.2 s rising, crack, heavy thump, leaves | silent |
| `mine` | 4 | mine() | prototype made |
| `rock_empty` | 2 | mine() plus 30 pebbles over 0.6 s | silent |
| `gem` | 1 | mine() soft plus three glock notes | silent |
| `net_cast` | 2 | whoosh() low, splash(0.4) | silent |
| `net_haul` | 2 | water dripping: 40 bubbles over 0.9 s | silent |
| `rod_cast` | 2 | thin whoosh(), tiny plop: one bubble of 5 mm | silent |
| `fish_bite` | 2 | 3 bubbles, line zip: noise band 2 to 5 kHz rising | silent |
| `harpoon` | 2 | whoosh(), splash(0.7), thump | silent |
| `splash` | 3 | splash() | prototype made |
| `rake` | 3 | noise combed at 40 Hz, 700 to 3000 Hz, plus ticks | one weak take |
| `dig` | 3 | thump 120 Hz, gravel ticks 12, grit noise | silent |
| `plant` | 2 | soft dig, pat: thump 160 Hz | silent |
| `pick` | 3 | snap: 4 ms noise at 2.5 kHz, leaves | silent |
| `shear` | 2 | two scissor noises 0.09 s apart, 3 to 9 kHz | silent |
| `milk` | 2 | noise jet 0.25 s through bp(900) into bubbles | silent |
| `trap_set` | 2 | rope creak, wood knock | one weak take |
| `trap_go` | 2 | whip whoosh(), wood knock, rattle | silent |

**Making: 19 kinds, 35 files**

| Effect | Takes | How to make it | Now |
|---|---|---|---|
| `tinder` | 3 | scrape: noise 3 to 8 kHz in 3 strokes, 8 sparks (ticks) | silent |
| `fire_catch` | 1 | lp noise swelling 0.6 s, crackles | one weak take |
| `smelt` | 2 | fire() short, roar lp(300), hiss at the end | silent |
| `smith` | 3 | hammer() | prototype made |
| `quench` | 1 | hiss hp(2500) falling 1.2 s, bubbles | silent |
| `cook` | 2 | sizzle: 200 ticks a second 3 to 9 kHz, 1.2 s | one weak take |
| `burn` | 1 | cook() duller, pop, low sigh | silent |
| `grind` | 2 | noise bp(400) turning at 3 Hz | silent |
| `saw` | 2 | 12 teeth noises per stroke, 4 strokes | one weak take |
| `spin` | 1 | wheel: click every 0.11 s, wood creak | silent |
| `loom` | 2 | two wood knocks and a swish | silent |
| `sew` | 2 | thread pull: noise 2 to 6 kHz, 0.3 s | one weak take |
| `gem_cut` | 2 | modes at 4 kHz, tiny chisel tick | silent |
| `carve` | 3 | wood scrape bp(1800), 0.18 s | silent |
| `string_bow` | 1 | string() at 150 Hz, stretch creak | silent |
| `potion_mix` | 2 | 10 bubbles, glass modes 2.4 kHz | silent |
| `rune_make` | 1 | choir 'u' 0.8 s, glock run, low hum | silent |
| `build` | 3 | three wood knocks, nail pings | silent |
| `build_done` | 1 | build(), then two dulcimer notes | silent |

**Fighting: 33 kinds, 70 files**

| Effect | Takes | How to make it | Now |
|---|---|---|---|
| `swing_light` | 3 | whoosh(top 2600) | silent |
| `swing_sword` | 3 | whoosh() | silent |
| `swing_heavy` | 3 | whoosh(top 1000, 0.24 s) | silent |
| `hit` | 4 | hit() | prototype made |
| `hit_heavy` | 3 | hit(heavy=1) | silent |
| `punch` | 3 | hit(metal=0) shorter | silent |
| `hit_bone` | 2 | hit() with dry wood modes at 700 Hz | silent |
| `hit_stone` | 2 | mine() darker, no ping | silent |
| `block` | 3 | clang() | prototype made |
| `miss` | 2 | whoosh(), cloth | silent |
| `bow` | 3 | string() at 90 Hz damped, whoosh() | one weak take |
| `arrow_hit` | 3 | thock: wood modes 300 Hz, 60 ms | silent |
| `throw` | 2 | whoosh() fluttering at 14 Hz | silent |
| `hurt` | 4 | voice(): 'uh' 180 to 120 Hz, two people | one weak take |
| `death_player` | 2 | voice() falling 0.8 s, thump | one weak take |
| `air_cast` | 2 | whoosh() up, breathy | silent |
| `air_hit` | 2 | whoosh() burst, high shimmer | silent |
| `water_cast` | 2 | bubbles rising 0.5 s | silent |
| `water_hit` | 2 | splash(0.8) | silent |
| `earth_cast` | 2 | rumble lp(120), ticks | silent |
| `earth_hit` | 2 | rubble: 25 pebbles, thump | silent |
| `fire_cast` | 2 | fire roar rising 0.4 s | silent |
| `fire_hit` | 2 | whoomp: thump 70 Hz, lp noise 0.6 s | silent |
| `spell_fail` | 2 | cast played backwards, fizz | one weak take |
| `alchemy` | 2 | glock run down, coins() | silent |
| `teleport_out` | 1 | choir glide up, whoosh(), 1.4 s | one weak take |
| `teleport_in` | 1 | the same, reversed | silent |
| `prayer_attack` | 1 | horn fifth 0.5 s | one weak take |
| `prayer_ward` | 1 | organ chord 0.7 s, glock | silent |
| `prayer_heal` | 1 | harp up a third | silent |
| `prayer_off` | 1 | organ falling a tone | one weak take |
| `low_health` | 1 | two soft heart thumps | silent |
| `poison` | 1 | sour reed note, bubble | silent |

**Creatures (own voice for attack, hurt and death, some with an idle call): 21 kinds, 104 files**

| Effect | Takes | How to make it | Now |
|---|---|---|---|
| `chicken` | 5 | voice() 700 to 1100 Hz, clucks 60 ms | silent |
| `cow` | 5 | cow() | prototype made |
| `sheep` | 4 | voice() 320 Hz, wobble 9 Hz | silent |
| `rat` | 4 | voice() 1800 Hz squeak 80 ms | silent |
| `wolf` | 6 | voice() rough 0.9; howl 300 to 620 to 280 Hz | silent |
| `goblin` | 7 | goblin() | prototype made |
| `brute` | 5 | goblin() a fifth lower | silent |
| `ogre` | 5 | voice() 70 to 95 Hz, slow | silent |
| `man` | 6 | voice() 110 to 160 Hz, three words of nonsense | silent |
| `woman` | 6 | voice() 190 to 260 Hz | silent |
| `skeleton` | 4 | rattle: 12 wood modes 500 to 1500 Hz | silent |
| `spider` | 4 | hiss hp(3000), leg ticks | silent |
| `crawler` | 4 | chitter: 30 clicks a second | silent |
| `shade` | 4 | choir 'u', one voice, sliding down | silent |
| `golem` | 4 | rubble, rumble lp(90) | silent |
| `drake` | 6 | voice() 55 Hz rough 1, fire breath | silent |
| `hollow_king` | 7 | voice() 60 Hz through two bodies, bell under it | silent |
| `lynx` | 4 | voice() rough 0.8, 420 to 260 Hz, hiss | silent |
| `small_beasts` | 4 | squeaks by size | silent |
| `birds` | 8 | gull() shape, 2 to 5 kHz, four kinds | prototype made |
| `newt` | 2 | wet clicks, bubble | silent |

**Movement: 18 kinds, 49 files**

| Effect | Takes | How to make it | Now |
|---|---|---|---|
| `step_grass` | 4 | footstep() | prototype made |
| `step_path` | 4 | footstep() | prototype made |
| `step_stone` | 4 | footstep() | prototype made |
| `step_wood` | 4 | footstep() | prototype made |
| `step_sand` | 4 | footstep() | prototype made |
| `step_snow` | 4 | footstep() | prototype made |
| `step_shallows` | 4 | footstep() | prototype made |
| `jump` | 2 | cloth, small voice | one weak take |
| `land` | 2 | two footsteps together, thump | silent |
| `climb` | 3 | rope creak, hand slap | silent |
| `ladder` | 3 | wood knock every 0.3 s | silent |
| `balance` | 2 | wood creak | silent |
| `rope_swing` | 1 | creak, whoosh() | silent |
| `pipe` | 2 | cloth on metal, hollow modes | silent |
| `door_open` | 2 | door() first half | prototype made |
| `door_close` | 2 | door() second half | prototype made |
| `chest_open` | 1 | latch, creak, coins far off | silent |
| `stone_door` | 1 | noise lp(200) 1.6 s, thump | silent |

**Bag, bank and interface: 21 kinds, 35 files**

| Effect | Takes | How to make it | Now |
|---|---|---|---|
| `pickup` | 2 | cloth, small tap | one weak take |
| `drop` | 2 | tap on the ground, by weight | silent |
| `coins` | 3 | coins() | prototype made |
| `equip_metal` | 2 | plate modes, strap | silent |
| `equip_leather` | 2 | creak, buckle | silent |
| `equip_weapon` | 2 | steel slide 2 to 6 kHz rising | silent |
| `equip_cloth` | 1 | cloth noise | silent |
| `eat` | 3 | two bites: noise 700 to 2500 Hz, 60 ms | one weak take |
| `drink` | 2 | 4 gulps: bubbles 350 Hz rising | one weak take |
| `bury` | 2 | dig, pat | one weak take |
| `clean_herb` | 2 | leaves, shake | silent |
| `ui_tab` | 1 | wood tick at 900 Hz, 18 ms | one weak take |
| `ui_button` | 1 | wood tick at 700 Hz | one weak take |
| `ui_open` | 1 | page or lid, 0.15 s | silent |
| `ui_close` | 1 | the same, falling | silent |
| `ui_no` | 1 | dull double knock | silent |
| `bank_open` | 1 | key, heavy lid | silent |
| `bank_in` | 2 | soft drop into cloth | silent |
| `bank_out` | 2 | the same, rising | silent |
| `trade_sold` | 1 | coins(), one glock note | silent |
| `bag_full` | 1 | dull thump and cloth | silent |

**Sea: 10 kinds, 20 files**

| Effect | Takes | How to make it | Now |
|---|---|---|---|
| `sail_flap` | 2 | cloth noise at 6 Hz | silent |
| `gust` | 2 | noise bp(500) swelling 1.6 s | one weak take |
| `trim` | 2 | rope creak, sail snap | silent |
| `ship_bell` | 2 | bell(880) | one weak take |
| `dock_bump` | 2 | wood thump, rope creak | silent |
| `cargo` | 2 | crate: wood knock, thump | silent |
| `winch` | 2 | 12 ratchet clicks, water | silent |
| `chart_found` | 1 | glock and gulls | silent |
| `whale` | 2 | cello glide 60 to 140 Hz under water lp(500) | silent |
| `gull` | 3 | gull() | prototype made |

**Loops that sit on an object: 11 kinds, 11 files**

| Effect | Takes | How to make it | Now |
|---|---|---|---|
| `loop_fire` | 1 | fire() | prototype made |
| `loop_furnace` | 1 | fire() lower, bellows every 2.4 s | silent |
| `loop_fountain` | 1 | 300 bubbles a second, small | silent |
| `loop_river` | 1 | noise bp(500) and bubbles, slow swells | silent |
| `loop_mill` | 1 | grind and creak, 1.6 s a turn | silent |
| `loop_saw` | 1 | saw far off, stops and starts | silent |
| `loop_hum` | 1 | organ fifth, choir 'u', beating | silent |
| `loop_market` | 1 | 24 murmuring voices, coins, a laugh | silent |
| `loop_lava` | 1 | slow bubbles 80 to 200 Hz | silent |
| `loop_hull` | 1 | wood creaks and lapping | silent |
| `loop_wake` | 1 | noise bp(900), louder with speed | silent |

**Beds for a whole place (30 to 60 s each): 14 kinds, 14 files**

| Effect | Takes | How to make it | Now |
|---|---|---|---|
| `bed_town` | 1 | far voices, sparrows, a cart | silent |
| `bed_fields` | 1 | wind in grass, larks, a cow | silent |
| `bed_forest` | 1 | leaves, four birds, a woodpecker | silent |
| `bed_night` | 1 | crickets, one owl | silent |
| `shore` | 1 | shore() | prototype made |
| `bed_mine` | 1 | drips, far picks, low air | silent |
| `bed_ash` | 1 | thin wind, nothing alive | silent |
| `bed_depths` | 1 | drips in a cave, rumble | silent |
| `bed_crypt` | 1 | air through a crack, stone | silent |
| `bed_sea` | 1 | swell, wind, ropes | silent |
| `bed_jungle` | 1 | cicadas, waves, odd bird | silent |
| `bed_ice` | 1 | wind with a whistle, ice cracking | silent |
| `bed_volcano` | 1 | rumble, hiss, falling grit | silent |
| `bed_inside` | 1 | the bed outside through a wall lp(500) | silent |

### 9.1 Where to call them

| When | Where in the code | Call |
|---|---|---|
| The player swings | `combat.gd:94-97` | `Sfx.play("swing_" + weight)` as the arm comes down, 0.2 s after the pose starts |
| A blow lands | `combat.gd:113-114` | `hit`, `hit_heavy` (over 15 damage), `hit_bone`, `hit_stone` or `punch`, by target and weapon |
| A creature attacks, is hurt, dies | `npc_attack()` and `land()` in `combat.gd`, `die()` in `npc.gd` | `Sfx.at(voice + "_attack" / "_hurt" / "_death", position)`. Give each entry in `DB.NPCS` a `voice` |
| A creature calls | nowhere yet | `Sfx.VOICES`. **Made** |
| A spell | `combat.gd:84-86`, `world.gd:553` | `<element>_cast`, then `<element>_hit` when it arrives |
| A step | `mover.gd:51-58` | When `_points` moves on a tile: `step_` + ground, from `map.g(tile)`. Player only, or others within 5 tiles at 40% |
| A tree falls, a rock empties | `world_object.gd:121-127` | `tree_fall`, `rock_empty` |
| Making things | `actions.gd:207` | `r.sfx` for each recipe family in `db.gd`: carve, sew, gem_cut, string_bow, quench |
| Doors, chests, ladders | `travel_fade()`, `crypt_door()` and `treasure()` in `actions.gd` | `door_open`, `chest_open`, `ladder`, `stone_door` |
| Windows and tabs | `open()` and `close_all()` in `windows.gd`, `hud.gd:267` | `ui_open`, `ui_close`, `ui_tab` |
| Bag | `equip_slot()` (`game.gd:258`) and `unequip()`, `actions.gd:576-581` | `equip_` + material, `drop`, `bag_full` |
| Bank and shops | `windows.gd` deposits, withdrawals, buy, sell; `exchange.gd:20`, `:38` | `bank_in`, `bank_out`, `coins`, `trade_sold` |
| Levels | `hud.gd:178` | `Sfx.jingle("level_" + skill + "_new")` if something unlocked. **Made** |
| Quests | `game.gd:339` | `quest_small`, `quest_medium` or `quest_grand` by quest points |
| Other rewards | tasks, slayer, treasure, drops, boss, house, new place, log | `task_done`, `slayer_done`, `treasure`, `rare_drop`, `boss_down`, `house`, `new_place`, `log_entry`. **Made** |
| Places | `region_check` | the bed for the place, on its own player, cross-faded like music |

## 10. The prototypes

### 10.1 What there is

| File | What it is | Tested how |
|---|---|---|
| `feel_audio/synth.py` | Instruments, filters, rooms, mixer, file writer | 31 notes on 13 instruments checked for pitch: plucked, blown and organ within 2 cents. Small string and choir groups up to 17 off by design. No bad samples |
| `feel_audio/track_town.py` and `proto/music_town.ogg` | "Market Morning", 122 s, 1,359 notes, 16 parts | Section 6. -19.1 LUFS, peak -6.9 dB, join step 0.001 |
| `feel_audio/track_depths.py` and `proto/music_depths.ogg` | "Under the Hill", 137 s, 200 notes, 12 parts: choir, organ, cello, tower bell, a slow heartbeat, water drips | -20.0 LUFS, peak -8.3 dB. All long choir notes belong to their chords |
| `feel_audio/effects.py` and `proto/sfx_*.ogg`, `proto/loop_*.ogg` | 20 effects with 66 takes, and 2 loops | Loudness and spectrum, old against new, in `after/effects.txt` and `after/effects_compare.png` |
| `feel_audio/jingles.py` and `proto/jingles/` | 62 reward tunes: short (3.3 to 6.6 s) and long (5.2 to 9.3 s) for all 24 skills, and 14 others | Notes against chords |
| `feel_audio/sfx_new.gd` | Replaces `scripts/core/sfx.gd`. Same calls still work | Run in the game: fades, borders, takes, fire by distance, dipping, unlocking, saving all behave |
| `feel_proto/feel.patch` | 9 files, about 530 lines added (use `patch -p1` in the project folder; it applies cleanly to the version I copied): talking heads, XP drops and counter, hit splats, boss bar, level colours, swings, stances, jobs, grazing, chatter, 24 emotes, rockets | Six of the game's own test suites (rules, combat, quests, skills, hunter, systems): 2,002 checks pass, none fail. Every pose checked to move something |
| `feel_data/examine_new.json` | 150 new lines of text | Read through |
| `feel_audio/tools/` | `analyse.py`, `check_instruments.py`, `check_harmony.py` | |

**Five of the effects, against what they replace** (centre of the sound and length):

| Effect | Now | Prototype |
|---|---|---|
| Chop | 0.17 s, one take, mostly under 431 Hz, no start or tail | 0.9 s with echo, 4 takes: crack, trunk knock, thump, splinters, leaves |
| Mine | 0.24 s, three pure tones and a click | 1.0 s, 4 takes: steel ping, rock crack, rubble |
| Sword hit | 0.17 s, a gliding tone under dull noise | 0.6 s, 4 takes: swing, blow, cloth, a little steel |
| Splash | 0.45 s of plain noise | 1.2 s, 3 takes: slap, spray, 150 bubbles across the stereo |
| Goblin | silent | attack (3), hurt (3), death (1) |

### 10.2 How to put them in
1. Copy `synth.py`, `effects.py`, `jingles.py` and both track files to `tools/audio/`. Copy the `.ogg` files to `assets/audio/`. Delete the old `sfx_chop.ogg` and others that now have takes.
2. Copy `sfx_new.gd` over `scripts/core/sfx.gd`. Add `"sound": Sfx.to_dict()` to `Game.to_dict()` and the matching line in `from_dict()`. Clear `unlocked` in `new_game()`.
3. Apply `feel.patch`, or copy pieces by hand from `feel_proto/scripts/` if the engine has moved on. Copy `char_human.glb`.
4. Fill `Sfx.PLACES` from `music_list.json`.
5. Open the project once so Godot imports the files.

### 10.3 Things I learned that will save time
- A one-shot `CPUParticles3D` with `explosiveness` at exactly 1.0 never fires when you set `emitting = true`. Call `restart()`. (Seen in this Godot version, with five variants side by side in `feel_pics/spark/sheet.png`.)
- `set_anchors_preset` inside `_ready` leaves a control at zero size. Use `set_anchors_and_offsets_preset`.
- Godot picks the browser's sound mode by itself. Set it by hand for music (2.5).
- Talking heads are a small `SubViewport` with its own world. They work in the Compatibility renderer. I did not measure their cost in a browser.
- Tests must not rely on sound: `Sfx` stays silent without a screen unless a test sets `Sfx.always`.

## 11. The order I would build in

| Round | Work | Effort |
|---|---|---|
| 1 | The faults in section 2. Put in `sfx_new.gd`, the effects, the tunes, the town track. Apply the patch: heads, XP, splats, swings, jobs, chatter, rockets | M (mostly made) |
| 2 | The other five first-wave tracks: title, wilds, forest, Hollow King, sea. Creature voices for all 21 families. Swings, spells and doors. Beds for town, fields, forest, sea, depths | L |
| 3 | Fourteen tabs: music, emotes, summary, collection log. Item cards, settings, keys, chat tabs | L |
| 4 | World map, minimap icons, journal, quest scroll, title and character screens, fades with place names | L |
| 5 | Second-wave music, remaining effects, making poses, falls, visitors, followers, mouse pointers | L |
| 6 | Third-wave music. Then **a person plays for an hour with headphones** and lists every sound that annoys | M |

## 12. Tests to add
- The overlay is as big as the screen. After `add_xp`, a drop exists with x between 0 and the width.
- Every id passed to `Sfx.play`, `at` and `jingle` in the code has a file. Every file is used somewhere.
- Every skill has two tunes. Every creature that can be fought has attack, hurt and death sounds.
- Every named place has a track, and every track has a file, a name and a hint.
- Every pose named in a table moves at least one part (`feel_proto/tests/probe_poses.gd` does this).
- No examine line is used by more than 6 things, and none is on a list of lines known to be from another game.
- Every track meets the targets in 7.7. Run `analyse.py` as part of the build.
- The settings file survives a new game.

## 13. What I could not check
- **I cannot hear.** See section 6.
- The OSRS and Godot documentation sites could not be opened from here, so facts about them come from search summaries. Rows marked "as far as I know" had no source I could find.
- Speed and crackling in a real browser on an ordinary computer. My freeze times come from a busy shared machine with no graphics card, so expect smaller ones at home. The ratio between them should hold.
- Whether F1, F5, F11 and F12 reach the game in a browser.
- The patch is made against the code as it was when I copied it. Another job is rebuilding the engine for a larger world, so line numbers may have moved.

## 14. Sources
OSRS: [music](https://oldschool.runescape.wiki/w/Music), [music player](https://oldschool.runescape.wiki/w/Music_Player), [music update of February 2026](https://oldschool.runescape.wiki/w/Update:Music_System_Improvements_&_Deadman_Tweaks), [soundbank](https://oldschool.runescape.wiki/w/Soundbank), [audio](https://oldschool.runescape.wiki/w/Audio), [sound list guide](https://oldschool.runescape.wiki/w/RuneScape:SFX), [level-up jingles](https://oldschool.runescape.wiki/w/Level_up_jingles), [quests](https://oldschool.runescape.wiki/w/Quests), [skill mastery](https://oldschool.runescape.wiki/w/Skill_mastery), [skill guide update of March 2026](https://oldschool.runescape.wiki/w/Update:Cow_Boss_and_Skill_Guide_&_Level-Up_Changes), [XP drops](https://oldschool.runescape.wiki/w/Update:XP_Drops,_Jad_Pet_%26_Slayer), [hitsplats](https://oldschool.runescape.wiki/w/Hitsplats), [emotes](https://oldschool.runescape.wiki/w/Emote), [chatheads](https://oldschool.runescape.wiki/w/Chathead), [overhead text](https://oldschool.runescape.wiki/w/Template:Overhead), [examine](https://oldschool.runescape.wiki/w/Examined), [quest list](https://oldschool.runescape.wiki/w/Quest_List), [character summary](https://oldschool.runescape.wiki/w/Character_Summary), [collection log](https://oldschool.runescape.wiki/w/Collection_log), [world map](https://oldschool.runescape.wiki/w/World_Map), [minimap](https://oldschool.runescape.wiki/w/Mini-map), [settings](https://oldschool.runescape.wiki/w/Settings), [chat interface](https://oldschool.runescape.wiki/w/Chat_Interface), [bank](https://oldschool.runescape.wiki/w/Bank), [main menu](https://oldschool.runescape.wiki/w/Main_menu), [random events](https://oldschool.runescape.wiki/w/Random_events), [loot beam](https://oldschool.runescape.wiki/w/Loot_beam), [pets](https://oldschool.runescape.wiki/w/Boss_Pet). RuneLite's public lists: [animations](https://github.com/runelite/runelite/blob/master/runelite-api/src/main/java/net/runelite/api/gameval/AnimationID.java), [graphics](https://github.com/runelite/runelite/blob/master/runelite-api/src/main/java/net/runelite/api/gameval/SpotanimID.java), [sounds](https://github.com/runelite/runelite/blob/master/runelite-api/src/main/java/net/runelite/api/SoundEffectID.java).

Sound and engine: [string model](https://ccrma.stanford.edu/~jos/pasp/Extended_Karplus_Strong_Algorithm.html), [echo as decaying noise](https://arxiv.org/html/2403.20090v1), [bubbles](https://repository.gatech.edu/entities/publication/dcc121b6-5fdb-42db-b758-971522f01c70) and [Sounding Liquids](https://gamma.cs.unc.edu/SoundingLiquids/soundingliquids.pdf), [vowel tables](https://www.scribd.com/document/944284019/Formant-Table), [footstep takes](https://bugnet.io/blog/how-to-implement-footstep-variation-to-avoid-repetition), [game feel](https://www.wikipedia.org/wiki/Game_feel) and [a survey of it](https://arxiv.org/abs/2011.09201), Godot [web sound](https://godotengine.org/article/progress-report-web-export-in-4-3/), [freeze report](https://github.com/godotengine/godot/issues/115331), [loop offsets](https://github.com/godotengine/godot/issues/100955), [crackling](https://github.com/godotengine/godot/issues/87329).
