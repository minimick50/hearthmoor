# What gives the game away as a demo

## 1. The answer

Hearthmoor has the machinery of a full game and the contents of a demo. Studios have names for these stages: alpha means every feature is in, beta means all the content is in [1]. By that measure this is a good alpha.

I wrote 131 yes or no questions from articles, talks, research and testing lists, then played the game and measured it against each one. **It passes 22, passes 15 in part, and fails 94.** The passes are nearly all about rules and safety: saving, odd input, window sizes, clear refusals. The failures are nearly all about what a player sees, hears and is told.

What gives it away, in the order a new player meets it:

1. **The first second.** Nothing has a shadow and the ground is one flat sheet. Four identical villagers stand in the square, and the ready-made player looks like a fifth. Everybody moonwalks: the knee bends on the wrong half of the step, so the foot on the ground slides forward faster than the body.
2. **The first minute.** Nothing in town moves except people taking random steps. With the people hidden, 0.01% of the picture changes in two seconds. There are no footsteps, no birds and no voices, and a 37-second tune starts again.
3. **The first ten minutes.** There is no opening. Fourteen unexplained things sit in the bag. Shops are nearly empty boxes: 51 things in 14 buildings.
4. **The first hour.** Every named place on the main island is a run of 17 seconds or less from the start. All the talk in the game is 1,532 words, about eight minutes of reading.
5. **The first week.** Attack stops giving anything new at level 50, which is 0.8% of the way to 99. The final boss falls to one click in about a minute. Then nothing.

If only one round of work is possible, do items 1, 2, 3, 4 and 7 of the next section. They change what everybody meets first, and I have already built and measured most of 1, 2, 3 and 4 in a copy of the game (section 6).

One thing is not about looks but matters more than its place in the list: **some lines, prayer names, spells and one quest match OSRS word for word or number for number** (item 17, section 5). The README says nothing is taken from RuneScape, and that is not true today. A similar game was taken down in September 2026 three days after it appeared [2]. Fix this before anyone outside sees the game.

### How this was checked

- I read the scripts, the map data and the art tools.
- I played with real mouse clicks from the title screen to the first tree, fire, level-up and death, and took about 190 pictures at six window sizes.
- I wrote small test scripts for everything that can be counted: density of scenery, walking times, spoken words, unlocks for each skill, foot sliding, a hidden player, boss fights, shared tiles, saving while dying.
- **Not checked:** I cannot hear, so sound is judged from the files and the code. I had no real graphics card, no browser and no touch screen. Pictures were drawn in software at 1 to 6 frames a second, so I judged motion from numbers, not by eye.
- "As far as I know" marks general knowledge I could not confirm from here.


## 2. The failed checks, strongest first

Each item lists the checks it fails (numbers refer to section 3), why it gives the game away, what finished games do, what ours does, and what to build. Impact runs from 1 to 5. Size counts everything, tests and models included: S under 100 lines, M up to 600, L up to 2,000, XL more.

| # | What gives it away | Impact | Size | Checks failed |
|---|---|---|---|---|
| 1 | Nothing touches the ground, and the ground is one flat sheet | 5 | M | 3 |
| 2 | Everyone in town is the same man, and so are you | 5 | M | 2 |
| 3 | Everybody moonwalks | 5 | S | 2 |
| 4 | Nothing moves and nobody works | 5 | M | 4 |
| 5 | Fifteen copies of one house, and nothing inside them | 5 | L | 4 |
| 6 | The world is silent and four short tunes repeat for ever | 5 | L | 9 |
| 7 | There is no beginning | 5 | L | 6 |
| 8 | Eight minutes of talk and three errands | 5 | XL | 5 |
| 9 | Skills stop giving anything after one hundredth of the climb | 5 | XL | 2 |
| 10 | The whole world is seventeen seconds wide | 5 | XL | 4 |
| 11 | The title screen is a form | 4 | M | 9 |
| 12 | Hits have no weight | 4 | M | 4 |
| 13 | Every monster has the same brain, and the last boss is one click | 4 | L | 4 |
| 14 | The game does not end, it stops | 4 | M | 4 |
| 15 | Two sliders and a fullscreen button | 4 | M | 12 |
| 16 | People have no faces when they talk, and never notice you | 4 | L | 3 |
| 17 | Some names, lines and one quest are copied from OSRS | 4 | M | 1 |
| 18 | Things do not react, and the camera loses you behind trees | 4 | M | 3 |
| 19 | Nothing found is special, and nothing unexpected happens | 4 | L | 5 |
| 20 | Nothing you do is written down | 4 | M | 3 |
| 21 | The dungeon is nine boxes on a black sheet | 4 | M | 2 |
| 22 | Things stand in rows, as if on a test bench | 3 | M | 2 |
| 23 | You cannot look at anything | 3 | M | 2 |
| 24 | A blue wall for a sky and a hard edge to the sea | 3 | M | 3 |
| 25 | Symbols are borrowed from the shop | 3 | M | 1 |
| 26 | Map, bank and progress stop at the first version | 3 | M | 3 |
| 27 | Small slips anyone can see | 3 | S | 3 |
| 28 | One save, no spare, and a way round death | 3 | S | 2 |
| 29 | A browser game that needs a mouse | 2 | M | 1 |

### 1. Nothing touches the ground, and the ground is one flat sheet

**Impact 5. Size M.** Checks failed: 3.1, 3.2, 3.3.

**Why it reads as a demo.** It is visible in the first second and in every second after. People, stalls, trees and houses look pasted on top of the picture. Flat green and tan with nothing underfoot is what every engine test scene looks like.

**What finished games do.** Low-poly guides name two things first: a dark patch where an object meets the ground, and light that falls at an angle [3]. A forum critique of a similar-looking game says the same: no soft shadow in the corners, poor contrast [4]. OSRS has very simple light too, and Jagex themselves called the old client "flat, dull" [5]. As far as I know it hides this by darkening the ground beside walls and trees and by texturing floors. I could not find a page that confirms the last point.

**What ours does.** The sun casts no shadow and nothing replaces it (`world.gd:52-73`). Every ground tile is one flat colour (`world.gd:75-80`). A block of 38 by 38 tiles around the square has no grass, flowers or stones at all, because `map_data.gd:194` marks it flat and `_scenery()` skips flat tiles. Outside it there is one grass tuft for every 36 grass tiles. Pictures: pics/v_town_low.png, pics/fix0_town_low.png.

**Build this.**

- **Shade baked into the ground.** `World._ground_shade()` gives each ground corner a number from 0 to 0.46 and `_terrain()` darkens the corner colour by it. Tested values: trees 0.46 over 2.4 tiles, moved 0.55 east and 0.42 south, away from the sun. Other objects 0.36 over 1.0 tile plus 0.6 for each tile of size. Loose props 0.32 over 1.7. Fences 0.18. Along the foot of a wall 0.44, one tile out on the south and east sides 0.30, indoors 0.10. It costs nothing while playing because it is worked out once.
- **A soft dark disc under everyone who moves.** `Mover.add_blob()`: 14 sides, black at 50% in the middle and clear at the rim, 0.42 tiles across for each tile of size, 0.05 above the ground. Use the same disc at 0.3 under items on the ground.
- **Grain on the ground.** `ground.gdshader` multiplies the tile colour by one 128 by 128 noise picture, read twice at two sizes. The result stays between 0.84 and 1.16 of the colour.
- **Plants and litter everywhere.** Split "flat" (height) from "bare" (no plants) in `MapData`. Only floors, paths and patches are bare. Aim for one small thing on every third grass tile. My copy went from 193 tufts to 2,068 and they share one draw call for each block. Add six more pieces so it is not all one tuft: clover, pebbles, fallen leaves, mushrooms, cart ruts, a worn flagstone.
- **Cut the corners off paths.** Where a tile has the same other kind of ground on two touching sides, give that corner's triangle the other colour. Do it for path, dirt, sand and farm. Square steps become 45 degree edges, about 40 lines in `_terrain()`.
- **Real sun shadows as an option.** `sun.shadow_enabled = true`, orthogonal, 40 tiles, opacity 0.7. The Compatibility renderer supports it [6]. Offer Off, Simple (the baked shade) and Full, with Simple as the browser's default.

**Check it worked.** In `test_rules`: a ground corner beside a wall is at least 25% darker than one four tiles away. At least 30% of grass tiles in the town block have a plant within one tile. Look at the same spots before and after.

### 2. Everyone in town is the same man, and so are you

**Impact 5. Size M.** Checks failed: 1.10, 3.7.

**Why it reads as a demo.** A new player sees four identical villagers and three identical guards at once, and the ready-made player character looks like a fifth. Nothing says "placeholder" faster than a crowd of clones.

**What finished games do.** Players forgive repeated strangers in a big crowd but complain loudly when the copies stand together or matter to the story [7]. A town this small has no crowd to hide in. A Short Hike, a one-person game, is praised for dozens of separate characters on a tiny island [8].

**What ours does.** All four villagers use one look (`db.gd:191`), and the player starts with the same brown hair, blue shirt and brown trousers (`hud.gd:413`). One box body serves 31 kinds of people. The hill ogre is that body at 1.55 size. Pictures: pics/fm_00.png, pics/cast_people.png.

**Build this.**

- **A maker of faces.** `Npc.townsperson(seed)` in my copy picks skin (6), hair (6), top (9), legs (6), hair or hat style (5), skirt and cape from one number, so a person always looks the same. 40 lines, tested.
- **Six bodies from one model.** Add `build` to `LOOKS` and scale the resting joints in `CharModel.setup()`: slim 0.90 wide, broad 1.12, stout 1.15 wide and 1.35 deep, tall 1.07 high, child 0.72 high with a head 1.3 times larger, old with the back bent 12 degrees.
- **Nine extra parts** in `tools/build_characters.py`: apron, straw hat, hood, headscarf, bun, ponytail, moustache, shawl, satchel. Give the ogre its own model with a belly, a jaw and long arms.
- **Fourteen townsfolk with names instead of four "Villager"s.** Pell Marrow lights the lamps. Dorrit Vane washes at the well. Hob Tarrow makes barrels. Sunniva Crake carries fish. Old Bettany feeds the birds. Jory and Linnet Pask are children who run everywhere. Corwin Thatch mends roofs. Maud Ellery sweeps the chapel steps. Tam Quill carries letters between farm, town and docks. Agna Birk sells pies from a tray. Brother Osk helps in the chapel. Wat Fenner leans on things. Isolde Marsh sells flowers. Each has a home, a place of work and lines of their own.
- **Guards that differ**: one with a beard, one a woman with her helmet under her arm, one old. Same colours, different builds.
- **Never start as a copy.** Open the character maker on a random look, and refuse one that matches a townsperson.

**Check it worked.** No two people within 20 tiles share skin, hair and shirt. The player's first look matches nobody.

### 3. Everybody moonwalks

**Impact 5. Size S.** Checks failed: 4.5, 4.6.

**Why it reads as a demo.** Every person in the game walks this way, from the first click to the last. Most players will not be able to say what is wrong. They will only feel that the figures float and glide like puppets.

**What finished games do.** An article on how small teams get their animation names two giveaways of cheap work: feet that slide as if on ice, and poses that snap from one to the next [9]. When a real walker's foot is down it stays where it is.

**What ours does.** The knee bends on the wrong half of the step. `char_model.gd:137` lifts the foot while the leg swings back and puts it down while the leg swings forward. Measured: the foot on the ground moves the right way only 34% of the time, and slides over the ground at 2.5 tiles a second while the body itself moves at 1.7. At a run it slides at 5.6. Poses are not blended either: stopping a run moves a leg by up to 42 degrees in one frame. Pictures: pics/compare_gait.png.

**Build this.**

- **A proper step.** `CharModel.leg_at()` in my copy, 8 lines. First half: the leg is straight and moves back at a steady speed. Second half: the thigh swings forward a little too far and settles back, while the knee bends by up to 55 degrees (95 at a run). The other leg is half a step behind, arms opposite at 80%.
- **Stride from ground covered.** One full step covers `4 * 0.74 * sin(27 degrees)` tiles at a walk and the same with 40 degrees at a run, so the legs always match the speed, whatever it is.
- **The body sinks** by `0.74 * (1 - cos(angle of the standing leg))`, which keeps the foot exactly on the ground and gives a natural bob.
- **Fade between poses.** When the pose changes (stand, walk, run, any action), blend from the last drawn angles to the new ones over 0.14 seconds.
- Tested: the standing foot now moves the right way 100% of the time and slides at 0.03 tiles a second walking and 0.09 running. The largest jump when stopping falls from 42 degrees to 2. About 35 lines in one file. Skeletons and goblins get it for free. Check the animals too: `_pose_animal()` swings straight legs, so give them the same two-part step.

**Check it worked.** Slide speed of the lowest foot is under 0.2 tiles a second at a walk and a run. No joint moves more than 15 degrees in one frame outside an attack.

### 4. Nothing moves and nobody works

**Impact 5. Size M.** Checks failed: 4.1, 4.2, 4.3, 7.9.

**Why it reads as a demo.** A still world looks like a level editor. Players feel it before they can name it.

**What finished games do.** Guides call standing animation the most important animation of townsfolk, and say to build it round a job: reading a notice, wiping a brow [10][11]. A devlog puts it well: people who only wait for the player feel like machines [11].

**What ours does.** With people hidden, 0.01% of the town picture and 0.0% of the farm picture changed in two seconds. The fountain does not run. Trees, flags and wheat never sway. None of the 188 people and animals has a working pose. Everyone takes a random step inside a small square (`npc.gd:84`). Measured with the `still` group in my copy.

**Build this.**

- **Wind.** `sway.gdshader` (18 lines, tested) bends trees, bushes, grass, reeds, wheat, flax and banners by height. Lean for each tile of height: tree 0.030, willow 0.040, palm 0.045, bush 0.05, wheat 0.14, grass 0.22.
- **Jobs.** Add `work` to `DB.NPCS`: `{"anim": "smith", "at": [49, 69], "face": 1, "tool": "hammer", "sfx": "smith", "every": 5}`. When nobody is talking to them, `Npc.tick()` walks them to `at`, sets `model.loop_anim` and plays the sound at their spot. The player's poses for smith, craft, rake, use, fish and pray already work on every person. Give a job to all 20 named people first.
- **Rounds.** Each townsperson has three places and walks between them every one to two minutes with `World.find_path()`. Tam walks farm to docks and back all day. People stop and face you when you talk.
- **Three standing poses** (weight on one leg, arms folded, hands behind back) and five small extras (scratch, stretch, look round, wave, yawn) at random gaps of 6 to 15 seconds.
- **Small things that move**: a running fountain, smoke from chimneys and the forge, flickering lamps, sparrows that scatter when you come within two tiles, three gulls circling the docks, a cat that sleeps in the bakery, falling leaves in the forest, drifting ash in the north. Only build effects within 30 tiles of the player.

**Check it worked.** Repeat the measurement with people hidden: at least 1% of the town picture and 2% of the farm picture change in two seconds. At least 20 people have a loop pose at any moment.

### 5. Fifteen copies of one house, and nothing inside them

**Impact 5. Size L.** Checks failed: 3.4, 3.5, 7.4, 7.5.

**Why it reads as a demo.** Shops are the first places a player goes in. Walking into an empty box says "we have not got to this yet".

**What finished games do.** Reviewers praise A Short Hike for being so dense that no space feels wasted [8]. Guides on hub towns say a place should look lived in and people should be seen at work [11].

**What ours does.** All 15 buildings have one storey, one wall height and one four-sided roof. Only the roof colour changes (`world.gd:176-230`; the `kind` saved with each roof is never read). The 14 finished ones hold 51 things on 564 floor tiles, one for every 11. The tackle shop has an oven. The herbalist has a table and a bookshelf. The wizard has a table and two bookshelves. No shop has a sign. Pictures: pics/sheet_in.png, pics/v_town_low.png.

**Build this.**

- **Six house shapes.** Make `building()` use its `roof_kind`: gable, hip, thatch, flat with battlements, lean-to and cone. Add `floors` (1 or 2), joined L plans, and a chimney. Aim for no two outlines alike within one screen.
- **Tell the trade from outside.** Twelve hanging signs (loaf, anvil, coin, fish, bow, hat with a star, needle, leaf, wheel, shield, scales, mug), awnings, window boxes, a bench, a woodpile, goods beside the door.
- **One thing for every four floor tiles, one rug and two wall pieces in every room.** Forge: bellows, quench trough, coal heap, grindstone, tool wall, rack of blades. Bakery: long dough table, bread rack, flour sacks, pies in the window, broom, a cat. Store: three shelves of mixed goods, scales, ropes on the wall, ladder, lanterns. Bank: two iron safes, ledger desk, queue rope, notice board, red runner. Chapel: six pews, aisle runner, candle stands, lectern, coloured window. Wizard: star chart, telescope, cauldron, chalk circle, jars, piles of books. Tanner: dye vats, hide stacks, stretching frames, thread on the wall. Herbalist: drying bunches, potion shelves, steaming pot, scales, plant pots. Bow shop: bows on the wall, arrow barrels, fletching bench. Captain Rhea: weapon rack, three trophies, map table with pins, armour stand. Mill: hopper, sack hoist, flour heap, cogs. Tackle shop: rods, hanging net, pots, fish barrels, model boat.
- **Six homes**, so townsfolk have beds. There are two beds in the world today.
- About 45 small models. The library already makes good ones: pics/props_town.png.

**Check it worked.** A test walks every building and fails if it holds fewer than one thing for each four tiles, or if two buildings within 25 tiles share size and roof.

### 6. The world is silent and four short tunes repeat for ever

**Impact 5. Size L.** Checks failed: 5.1, 5.2, 5.3, 5.4, 5.5, 5.6, 5.7, 5.8, 5.9.

**Why it reads as a demo.** Sound is half of the feeling of being somewhere. Walking without footsteps past a chicken that makes no noise, while a 37-second tune starts again, is a jam entry, not a game.

**What finished games do.** OSRS has 866 pieces of music [12] and a separate volume for area sounds, such as gulls and waves by the sea [13]. Course notes ask for at least six footsteps for each surface [14], others for two to five versions of any common sound [15]. Advice on loops: under 45 to 60 seconds is too short, 2:00 to 2:30 suits large areas [16].

**What ours does.** 35 sound files, one version of each, with the pitch moved by up to 5% (`sfx.gd:29`). No footsteps, no background sound, no animal or monster voices, no sound when a monster dies or attacks, when a quest starts or when talk moves on. All sounds play in the middle at one volume (`sfx.gd:13`). Music: 32, 34, 37 and 40 seconds, and it changes with a hard cut (`sfx.gd:33`). The final boss has no tune.

**Build this.**

- **Placement.** `Sfx.at(id, position)` with twelve `AudioStreamPlayer3D`, full volume within 3 tiles, silent at 18. Use it for everything that happens in the world. Buses: Master, Music, Sounds, Ambience.
- **Versions.** `Sfx` loads `sfx_chop_1` to `sfx_chop_4` when they exist and never plays the same one twice running. Four versions of chop, mine, hit, block, smith and splash. Five footsteps each for grass, stone, wood, sand and snow, played from the walk pose each time a foot lands.
- **Voices.** Twelve animal and monster families with an idle, a hurt and a death sound. Idle at random gaps of 8 to 30 seconds, only within 12 tiles.
- **Background beds** of 40 to 60 seconds that fade over 2 seconds: town murmur, farm, forest birds, sea, river, wind on high ground, ash waste, cave drips, inside a house. Add one-off sounds on top: a gull, a dog, a far hammer, a bell on the hour.
- **Music.** Sixteen tunes of 90 to 150 seconds: title, start cove, town, farm, forest, docks, mine, ash fields, cave, crypt, boss, open sea, and one for each island. Fade over 1.5 seconds. Leave 20 to 60 seconds of quiet between plays so the background sound is heard. Add a music page that lists tunes you have heard and hints where the others are, which turns music into something to collect.
- **Missing answers**: a low double note for a refusal, a page turn for talk, a rising phrase when a quest starts, a soft tick when an item moves, a creak for doors, a thump for a falling tree.

**Check it worked.** A test lists every `event` and window and fails if one has no sound. Another checks each tune is at least 90 seconds.

### 7. There is no beginning

**Impact 5. Size L.** Checks failed: 1.3, 1.4, 1.5, 1.6, 1.7, 1.9.

**Why it reads as a demo.** The first ten minutes decide whether the rest is ever seen. Being dropped in a square with fourteen unexplained things in your bag and a list of thirty chores is how a test build starts.

**What finished games do.** OSRS will not let you on to the mainland until you have finished its tutorial island, which hands you one tool and one idea at a time [17]. George Fan: blend the lesson into the game, let people learn by doing, use fewer words [18]. A study of 212 reviews found that small annoyances add up until people quit, and that players stay for hints of depth, not for one flashy moment [19].

**What ours does.** You appear at (63,65) with 14 stacks, including runes and arrows (`game.gd:87-88`). One line of chat names Warden Tobin. He has no marker and wanders. He explains by text and checks nothing: ten boxes averaging 21 words. Clicking "Chop down a tree" in the task list only repeats the words, while the nearest tree is 19 tiles away and off screen. Picture: pics/sheet_first.png shows the first eight steps.

**Build this.**

- **A place made for it.** A small cove, about 24 by 20 tiles, with a ferry hut, a jetty, a dead tree, a fishing spot and three shore crabs. Cliffs keep you in. You leave by ferry, so the first sight of the main island is a slow approach from the sea with a tall landmark on the hill.
- **One line on screen at a time**, at the top, twelve words at most, with a bobbing arrow over the thing to click and the same arrow on the minimap. The bag starts empty and each step gives what it needs.
- **The steps.** 1 Click the sand by the lantern to walk there. 2 Talk to Nell, the ferrywoman. 3 Hold the middle mouse button to look around. 4 Pick up the hatchet. 5 Click the dead tree to chop it. 6 Click the tinderbox, then the logs. 7 Net a fish where the water bubbles. 8 Click the fire to cook it. 9 A crab nips you: open your bag and eat. 10 Put on the sword and shield. 11 Fight the shore crab. 12 Pick up what it dropped. 13 Open your skills and see what grew. 14 Board the ferry when you are ready.
- **You cannot fail.** Hitpoints stop at 1 here. If the player is idle for 20 seconds the arrow bounces higher. "Skip the lesson" is always on screen and gives the same things.
- **Arrive with a purpose.** Tobin waits at the end of the dock, marked, with a letter that starts the main story. Fold the 30 tasks into chapters of five that open one after another.
- **Arrow code.** `World.guide(target)`: a yellow cone 0.5 high, 0.6 above the target, moving 0.15 up and down, drawn on the minimap as a flashing dot and pinned to the edge when far away. Quests use the same call.

**Check it worked.** A click test plays all 14 steps with real clicks in under six minutes and checks nothing can be missed. A second one presses Skip at each step.

### 8. Eight minutes of talk and three errands

**Impact 5. Size XL.** Checks failed: 6.3, 8.1, 8.2, 8.3, 8.4.

**Why it reads as a demo.** A role-playing game with three jobs to do is a sample. The player is done with the story in an evening, and most of that is walking.

**What finished games do.** OSRS had 182 quests in July 2026 [20], and many open a new area, a spell set or gear [21]. PC Gamer's piece on fetch quests blames thin execution, not the idea [22]. A common list has nine kinds of quest, and a good opening shows several of them [22].

**What ours does.** Three quests: bring three groceries, bring a book back, bring five dust and kill the king (`db.gd:221`). 1,532 spoken words in 104 boxes, about eight minutes at a normal reading speed. 53 answers in 21 menus, and none changes what happens later. The log shows only the current step (`windows.gd:377`).

**Build this.**

- **Make quests data first.** `QUESTS[id].steps = [{"log": ..., "goal": {"have": [...]} or {"talk": ...} or {"kill": ...} or {"at": [x, z]} or {"use": [item, object]}, "mark": target, "on": function}]`. One runner checks the goal, updates the log and moves the arrow. The log keeps finished steps struck through.
- **Twelve quests in the first round, no two of a kind next to each other.** Low Water (find out why the beacon is dark). Short Measure (follow a cart, then choose whom to tell; replaces the cake). Goblins Can't Read (get the ledger back by force, by trade or by teaching). Nine Stones (turn the altar stones in the right order; opens travel between altars). The Long Net (four skills to catch one huge pike). Under the Timber Yard (lead a lost apprentice out). Three Bells (steal the chapel bells back without being seen). Frost on the Glass (a haunted hut on Frostholm). Cole's Visitor (hold the vents through four waves). The Map That Wasn't (chart a coast that does not exist, then find that it does). What the King Forgot (find three memories; choose mercy or the sword). The Hollow King (the finale, see the item on the ending).
- **Every quest leaves a mark on the map**: a shop, a shortcut, a repaired bridge, a lit tower, bells on the hour, goblins who wave.
- **Length.** 600 to 1,200 words each, two to five places, at least one moment that is not a fetch or a kill. That alone takes the game from 1,500 words to about 12,000.

**Check it worked.** The test suite already plays each quest. Extend it to walk every branch, and to fail if a step has no log line or no marker.

### 9. Skills stop giving anything after one hundredth of the climb

**Impact 5. Size XL.** Checks failed: 8.14, 12.4.

**Why it reads as a demo.** The skill list promises 99 levels in 24 skills. A player who opens the Agility guide finds two lines on an empty page. That page is the clearest sign in the whole interface that the game is not finished.

**What finished games do.** OSRS keeps unlocking to the top. Attack weapons arrive at 70, 75, 78 and 80 and above [23]. Agility has nine rooftop courses from level 1 to 90 [24]. Every level 99 has a cape with its own emote [25]. Brighter Shores was criticised because its skills did not feed each other and its drops were recolours [26].

**What ours does.** Highest unlock by skill: Agility 15, Defence 40, Prayer 43, Slayer 45, Attack 50, Ranged 55, Magic 59, Farming and Herblore 62, Runecraft and Thieving 65. Half of the experience to 99 comes after level 92. Level 40, where the best armour is worn, is 0.3% of the way. Level 50, the best weapon, is 0.8%. In 20 of 24 skills nothing at all unlocks after level 80. Agility has 2 entries, Slayer 3, Woodcutting 6, Firemaking 6. Picture: pics/w_guide_agility.png.

**Build this.**

- **A rule the tests can check:** in every skill something new at least every five levels from 1 to 90, at least three things above 80, and something at 99.
- **Move gear up.** Wear levels become 1, 10, 20, 35, 50 and 65 for the six metals, then two new tiers at 75 and 85 that come only from bosses and long quests.
- **First additions, thinnest first.** Agility: five more courses (15 rooftops of the town, 30 forest canopy, 45 mine beams, 60 ship masts, 80 crater rim) and 20 shortcuts spread over the map. Slayer: ten more creatures between 5 and 90, each needing one trick. Prayer: ten more from 50 to 92. Magic: 14 more spells from 60 to 94, with freezing, binding and area spells. Defence: eight armour sets with a purpose. Firemaking: beacons to keep lit, a second way to train. Woodcutting: two more trees and a hollow tree to climb.
- **Two ways to train every skill**: one quick with attention, one slow and relaxed.
- **A cape for each 99**, worn, with its own animation and one small benefit.

**Check it worked.** A test reads `Windows.unlocks()` for each skill and fails on any gap over five levels below 90.

### 10. The whole world is seventeen seconds wide

**Impact 5. Size XL.** Checks failed: 7.2, 7.3, 7.6, 7.7.

**Why it reads as a demo.** Open the map once and the size of the game is plain: one square island with rounded corners and everything labelled. There is nothing left to wonder about.

**What finished games do.** A third-party guide gives two to three minutes on foot from Lumbridge to Varrock alone [27]. The "40 second rule" asks for something to notice every 30 to 40 seconds of travel [28]. Ours passes that easily, because it has no distance at all. Players call a world empty when it lacks detail and reward, not only size [29], so growing it must not thin it out.

**What ours does.** Running from the square to every named place takes 7 to 17 seconds. The longest trip between two places is 107 tiles, 32 seconds. The coast is a square with rounded corners (`map_data.gd:167`, power 5.0). The highest ground is 2 tiles, half the land is under 0.11, and there are no upper floors. Picture: pics/w_map.png.

**Build this.**

- Work on a bigger world has started, so these are targets for it. **Longest run between two places: at least three minutes. At least 40 named places.**
- **Coast from noise, not from a formula:** bays, two capes, a river mouth, cliffs on one side and beach on the other. No straight stretch longer than eight tiles.
- **Height.** Hills to eight tiles, cliffs you walk round, a pass, a waterfall. Upper floors in at least ten buildings, with ladders and stairs.
- **One landmark seen from everywhere:** a beacon tower, 14 tiles high, on a hill in the middle, dark until the first story quest lights it. Draw it past the fog as a flat shape.
- **A hidden edge.** Leave parts of the map blank until visited, and never label a secret.

**Check it worked.** The reach test already walks to everything. Add the longest path, the count of named places and the share of land above two tiles.

### 11. The title screen is a form

**Impact 4. Size M.** Checks failed: 1.2, 2.1, 2.2, 2.3, 2.4, 2.5, 2.7, 2.11, 2.12.

**Why it reads as a demo.** It is the first picture of the game. A name box, twelve arrow buttons and Play tell the player that the game is a tool being tested.

**What finished games do.** Title screens set the mood before anything else [30]. The OSRS one has burning torches at the sides, its own theme tune and a new picture for holidays and big updates [31]. Checklists for finished games put settings, credits and quit on the main menu [32][33][34].

**What ours does.** One panel over the town square: "HEARTHMOOR" in the ordinary game font, "Twenty-four skills. Five small islands.", the character maker and one button (`hud.gd:339-384`). No settings, credits, quit or version. One save. With a save present the same form shows a stranger in default clothes above the Continue button. Pictures: pics/fm_title.png, pics/size_800x600_title.png.

**Build this.**

- **A scene.** The camera looks from a headland at the town across the water at dusk, with the beacon on the hill, drifting smoke and gulls. It moves 2 degrees a second through 40 degrees and back. Render it from the real world so it costs no new art.
- **A drawn name.** One 640 by 200 picture made in `tools/`: heavy carved letters, gold on dark, with a flame in the O. Keep the pixel edges.
- **A line that promises something**, for example "The beacon is dark. Somebody should do something about that."
- **Menu, down the left side:** Continue (name, total level, place, hours played, a small picture of the character), New game, Load, Settings, Credits, Quit (not in the browser). Version in the corner. Arrow keys and Enter work.
- **Three save places.** `hearthmoor_1.json` to `_3.json`, with the old file moved to the first.
- **The character maker on its own page**: bigger figure that turns when dragged, the name of each choice between its two arrows, a dice button, three body builds, and Start.
- **Its own tune**, 90 seconds or more.

**Check it worked.** A click test opens every entry and comes back. A picture test at 800 by 600 and 1920 by 1080.

### 12. Hits have no weight

**Impact 4. Size M.** Checks failed: 4.4, 4.9, 9.2, 9.7.

**Why it reads as a demo.** Fighting is a third of the skills. When a battleaxe, a sword and a pickaxe all swing the same way and the target barely twitches, the fight looks like two dolls taking turns.

**What finished games do.** The best-known talk on this took a plain block-breaking game and changed how it felt with movement, particles and sound alone [35]. Another adds more shooting, bigger impacts and slow motion one step at a time [36].

**What ours does.** One slash for every bladed weapon (`combat.gd:96`) and one lunge for every animal (`char_model.gd:206`). A hit gives a number, a sound and a flinch (`combat.gd:107-115`). Low Hitpoints change the colour of one small number.

**Build this.**

- **Five swings:** thrust (dagger, spear), slash (sword), chop from the shoulder (axe, battleaxe), wide two-handed sweep (greatsword), punch. Each has a wind-up of 0.18 s, a strike of 0.10 s and a recovery of 0.32 s. Make the number, the sound and the flash land on the strike.
- **Four animal attacks:** bite, peck, claw, ram.
- **Impact.** Flash the target white for 0.08 s. Push it 0.15 tiles away from the blow and back within 0.2 s. Throw six bits coloured by what was hit: straw, bone, fur, stone. A maximum hit gets a bigger number, twelve bits and a camera nudge of 0.05 tiles for 0.12 s. Put the nudge behind a setting.
- **Danger.** Below 25% Hitpoints the edge of the screen pulses dark red and a heartbeat plays. Offer an off switch.
- **Leave and arrive.** A dead monster sinks and fades over 0.6 s. A new one grows from 0 to full size in 0.3 s with a puff of dust.

**Check it worked.** Each weapon family plays its own pose. The number, the sound and the flash come in the same frame.

### 13. Every monster has the same brain, and the last boss is one click

**Impact 4. Size L.** Checks failed: 4.10, 8.7, 8.8, 12.8.

**Why it reads as a demo.** After the first ten kills the player has seen every fight in the game. The finale is won by clicking once and waiting a minute.

**What finished games do.** OSRS bosses are read, not only out-levelled: watch the colour of the shot and change your protection before it lands [37]. Palette swaps are remembered as lazy design [38].

**What ours does.** `npc.gd:105` is the only brain: walk up, hit, repeat. 21 kinds can be fought. Frost wolf is wolf in white, red hopper is grey hopper in red. The Hollow King is the skeleton at 1.7 size and uses magic 35% of the time. Test: level 60 in every skill, best armour, no food, no prayer, one click. He lost at least 10 fights of 12 each time I ran it, in about a minute. Monsters also walk into one another: two stood on the same tile in 195 of 200 ticks (`world.gd:283`). Pictures: pics/cast_beasts.png, pics/zoom_death.png.

**Build this.**

- **Bodies take up room.** Keep `World.crowd[tile] = npc`, update it in `travel()`, `place()` and `die()`, and refuse a step on to a tile someone else holds. Let animals under size 1 share.
- **One habit for each kind**, chosen by a `habit` line in `DB.NPCS`: wolves call others within 8 tiles. Spiders web you, so you cannot run for 5 ticks. Goblin brutes knock you back one tile. Goblins run at a quarter health and come back with a friend. Skeletons get up once, unless the last blow came from a heavy weapon. Bandits step back to keep their distance. Acolytes heal each other. Ogres raise the club for two ticks, and stepping aside avoids it. Golems slow down and harden. Hoppers burst when they die. Shades vanish and appear behind you.
- **Warnings on the ground.** `World.warn(tiles, ticks, colour)` paints tiles red before a big blow. Everything dangerous uses it.
- **The Hollow King in three parts.** Until 66%: sword, and every fifth attack a line of falling stones shown two ticks ahead. Until 33%: he leaves the throne and the four coffins open. While a guard stands he takes no harm. To the end: the torches go out one by one. Relight them with a tinderbox or his magic hits twice as hard. Hits up to 22, 260 Hitpoints. Three or four minutes at level 60, and it can be lost.
- **Six more bosses** spread over the map from level 25 to 95, each teaching one idea. Give each its own shape.

**Check it worked.** A scripted player who stands still loses to every boss at the suggested level. One who follows the warnings wins 9 times in 10. No two living monsters share a tile over 500 ticks.

### 14. The game does not end, it stops

**Impact 4. Size M.** Checks failed: 9.4, 12.1, 12.2, 12.3.

**Why it reads as a demo.** A demo ends with silence. Finishing the last quest opens the same small box as delivering the cake.

**What finished games do.** A devlog on what separates a prototype from a game lists menus, progression, saves and real art [39]. Another lists "there's no ending" among the complaints about mislabelled demos [40]. Credits recognise the makers and give the player a pause to feel finished [41]. OSRS quests change what you can reach afterwards [21].

**What ours does.** After the king: a cape, 5,000 coins, a 420 by 260 box and two more lines from the priest (`talk.gd:225-237`, `windows.gd:385`). No credits anywhere. Nobody else in town says a word about it. The king returns after 36 seconds. Picture: pics/w_quest_done.png.

**Build this.**

- **A real last scene**, about 90 seconds, using what exists: fade out in the crypt, fade in at the square at dusk. The 14 townsfolk and 20 named people stand in a ring. The beacon is lit. Tobin speaks four lines that depend on what the player did (the choice in What the King Forgot, how many quests, how many deaths). `CharModel.play("cheer")` already exists.
- **Credits** over a slow flight along the coast, with the title tune: the maker, the tools, the two fonts and their licence, thanks. Any key skips. They can also be opened from the title.
- **A page of your story**: hours, distance walked, monsters, fish, deaths, best find, skills over 50.
- **The town after.** A statue of the player in the square with their own gear. New lines for everyone. A market day. Children who play at being you.
- **Something opens.** The sealed second gate in the crypt: the harder king, a long dungeon with random rooms, and a list of what is still undone.
- **Quest endings by size.** Small quests keep the parchment. Large ones get a full-width scroll, the name in the big font, the reward icons one at a time and their own tune.

**Check it worked.** A test plays the last quest and checks the scene, the credits and the changed lines. Skipping leaves the same state as watching.

### 15. Two sliders and a fullscreen button

**Impact 4. Size M.** Checks failed: 2.8, 2.9, 2.10, 5.11, 9.8, 10.7, 11.1, 11.2, 11.3, 11.4, 11.6, 11.7.

**Why it reads as a demo.** Settings are where players go when something bothers them. If there is nothing there, they know nobody expected them to stay.

**What finished games do.** OSRS has a full settings window with a search bar and categories, separate music, effects and area sound, and interface scaling from 100% to 300% [13]. Checklists ask for volume at the very least, then resolution and keys [33]. "No rebinding" is a common complaint in bad reviews [42]. Accessibility guidelines put remapping, separate volumes, text size and saved settings in their basic level [43].

**What ours does.** Music, Sounds, fullscreen, save, quit to title (`panels.gd:247-270`). Keys are fixed in the code (`hud.gd:117-140`). Escape only closes windows. Nothing pauses. Volume is stored inside the character's save (`game.gd:359`), so the title is loud again every time.

**Build this.**

- **Escape opens a menu** and stops the clock: Resume, Settings, Save, Save and quit to title, Quit. `main._process` already owns the tick, so pausing is one flag. Pause by itself when the window loses focus (on by default, can be turned off).
- **`user://settings.cfg`** through Godot's `ConfigFile`, loaded in `Sfx._ready()` before the title. Remove `volumes` from the save but keep reading it from old ones.
- **Sound:** master, music, sounds, background, mute when not in front.
- **Picture:** window or fullscreen, frame limit (30, 60, 120, none), smoothing (off, 2, 4), shadows (off, simple, full), view distance (30 to 80), brightness, interface size (80% to 200% through `root.content_scale_factor`).
- **Controls:** every key can be changed. Move them into the InputMap: turn left and right, tilt, eight tabs, map, run, menu, space. Camera speed, invert drag, reset. Say so when two actions share a key.
- **Game:** hold Shift and click to drop, single-click attack for stronger monsters (left or right), hide roofs always, show experience drops, show tile under the mouse, confirm before dropping something worth over 1,000, chat text size, shake on or off, colour-safe marks.
- **Say when it saves**: a small quill in the corner for one second.

**Check it worked.** Change every option, restart, check it stuck. Rebind a key by click test. While paused, 100 seconds pass and no tick runs.

### 16. People have no faces when they talk, and never notice you

**Impact 4. Size L.** Checks failed: 6.2, 8.5, 8.6.

**Why it reads as a demo.** Plain text in a wide empty box, then the same line for ever. The player learns within an hour that talking is pointless.

**What finished games do.** OSRS shows an animated head beside every line [44]. A 2026 dissertation on townsfolk finds that people who repeat themselves and ignore what the player did make players stop reading [45]. PC Gamer describes a merchant whose first line changes after you wipe out a group he knew [45].

**What ours does.** `hud.gd:207` shows a name and text. The guards, the bow seller, the tackle seller, the banker and the clerk cannot be talked to at all. Villagers share five lines and farmers three (`talk.gd:79-80`). After the king falls only the priest has a new line. Picture: pics/w_talk1.png.

**Build this.**

- **Talking heads.** One shared `SubViewport`, 104 by 120, at the left for others and at the right for the player. Put a `CharModel` in it with the speaker's look, camera at (0, 1.62, 0.95), field of view 30. `look_editor()` already does nearly all of this. While text appears, nod by 4 degrees and move a small jaw box. Four moods set by the script: calm, happy (brows up, head back 5), angry (brows down, head forward 8), sad (head down 12).
- **Text that appears** at 45 letters a second with a soft tick for each word. A click finishes the line, a second click goes on. Space and Enter too.
- **Lines as data.** `LINES[id] = [{"if": "king_done", "say": [...]}, {"if": "first", "say": [...]}, {"say": [...]}]`. Pick the first group that fits, then a line not heard lately. For each of 34 people: 3 lines for the first meeting, 5 ordinary ones, 2 after each large quest, 1 for a skill above 50, 1 for wearing something fine, 1 when you are badly hurt. About 500 lines, 6,000 words.
- **Talk above heads.** Every 20 to 40 seconds someone nearby says a short line to someone else. `Mover.say()` exists.
- **Everyone can be talked to**, the guards and shopkeepers first.

**Check it worked.** Every person has a line for each group. No person repeats a line within three visits. The heads fit at 800 by 600.

### 17. Some names, lines and one quest are copied from OSRS

**Impact 4. Size M.** Checks failed: 8.12.

**Why it reads as a demo.** Players who know OSRS will spot them in minutes, and then the whole game reads as a copy with the labels changed. It also makes our README untrue: it says nothing here is taken from RuneScape.

**What finished games do.** In September 2026 an AI-built browser game that looked like OSRS and used its place names was taken down three days after it appeared, after a notice from Jagex [2]. Ideas such as skills, ticks and a tile grid are widely used. Names and sentences are different.

**What ours does.** **Checked against the wiki [46]:** the examine lines of the goblin, cow and wolf are word for word, and the chicken's differs by a comma. "Oh dear, you are dead!" is OSRS's own death message. Rock Skin, Steel Skin, Hawk Eye and Mystic Lore have the same names and the same levels (10, 28, 26, 27). Low Alchemy, High Alchemy and Superheat have the same levels, rune costs and experience (21, 55, 43). A Cake for the Reeve is the cook's quest: an egg, a bucket of milk and a pot of flour for a lord's birthday cake. **Also the same as far as I know, but not confirmed from here:** the skeleton, tree, oak, willow, maple, yew, altar and bank booth lines, "Nothing interesting happens", the chopping, mining, fire, pickpocket and rune messages, the level-up text, "Click here to continue", Mystic Will, Rapid Heal and Protect Item.

**Build this.**

- Replace all of them. The table in section 5 of the report gives a new line for each. Change levels, costs and experience with the names, so the numbers do not match either.
- Replace the cake quest with Short Measure (see the item on stories).
- Rename prayers as vows: Vow of Bark, Stone and Iron for defence. Boar, Bull and Bear for strength. Fox, Hound and Falcon for attack. Wren and Kestrel for ranged. Ember and Lantern for magic. Mending Vow. Keeper's Vow. Ward of Storms, of Arrows, of Blades.
- Read every string once more with this question in mind, and correct the README.

**Check it worked.** Keep a list of forbidden lines in `tests/` and fail if any appears in `scripts` or `data`.

### 18. Things do not react, and the camera loses you behind trees

**Impact 4. Size M.** Checks failed: 1.11, 4.7, 4.8.

**Why it reads as a demo.** The very first task is to chop a tree. The character vanishes behind it, nothing shakes, and the tree turns into a stump between two frames.

**What finished games do.** Feedback on every action, however small, is the whole argument of the best-known talk on game feel [35]. The handout of the other adds permanence: leave signs that something happened [36].

**What ours does.** From the starting camera the player is completely hidden while chopping at 24 of the 130 trees on the main island, and the tree nearest the start is one of them. `WorldObject.deplete()` swaps the model at once (`world_object.gd:121`). Doors always stand open. Stalls never look robbed. In the first fight the player stands in front of the hen and hides it, and both hit numbers land on the player's back. Pictures: pics/play_00_chop_a.png, pics/play_03_got_logs.png, pics/sheet_hen.png.

**Build this.**

- **Stand where the camera can see you.** `World._unseen(tile, target)` in my copy adds three steps to the cost of a tile that lies behind something tall or in front of something small, seen from the camera. `path_to_entity()` then picks another side. 12 lines, tested: the player is hidden at 0 of 130 trees instead of 24, and the average walk grows from 38.8 to 39.0 tiles. It also stops you covering the hen you are fighting, see pics/sheet_hen.png.
- **See through what is still in the way.** `World.see_through()`, 14 lines, called beside `update_roofs()`: a tree whose box crosses the line from camera to player is drawn with three pixels in four left out. No sorting trouble, and it needs nothing the browser lacks. See pics/zoom_seethrough.png.
- **Trees.** Each blow tilts the tree 2 degrees and back and drops three leaves. The last one tips it over 85 degrees in 0.8 s, with a creak and a thump, then shows the stump and leaves chips for a minute.
- **Rocks** spark, and a lump hops out. **Fishing** bobs the float and pulls the line. **Fires** leave ash for two minutes. **Chests** open their lids. **Stalls** show empty trays until they refill. **Wheat** parts as you walk through.
- **Doors.** Split the leaf from the frame in `wall_door`. It swings 95 degrees when anyone comes within one tile and closes three seconds later, with a sound.
- **Items fly.** What you gather hops from the spot into the bag slot in 0.3 s.

**Check it worked.** Repeat the hidden-player probe: no tree hides the player. Every object with an action has a reaction, checked from a table.

### 19. Nothing found is special, and nothing unexpected happens

**Impact 4. Size L.** Checks failed: 7.13, 8.9, 8.10, 8.13, 9.5.

**Why it reads as a demo.** Rare finds and small surprises are what people tell each other about. Without them each hour is the same hour.

**What finished games do.** Diablo announces a special drop with a loud clang, a beam of light and a star on the map [47]. Brighter Shores was criticised because nearly every drop was a resized or recoloured version of something else [26]. OSRS breaks up long work with random events [48].

**What ours does.** Four wearable things come only from monsters: the king's sword and three mystic robes. There is one ring, one pair of boots and three pairs of gloves. 66 of the 353 items are eleven shapes in six metals. The best sword lands on the ground exactly like a bone (`combat.gd:159`). No random events exist. One chest is the only thing to find on foot.

**Build this.**

- **A moment for a rare drop** (small, do it first). Mark drops of 1 in 40 or rarer as rare. When one falls: a bell, a gold beam 4 tiles high for 20 seconds, a star on the minimap, the item's name above it, gold text in the chat, and it stays three times as long.
- **Forty things with a purpose**, not better numbers: boots that keep you dry on stepping stones, a ring that warns of ambush, a lantern that shows hidden doors, a net that catches two, a cloak that makes guards slow to notice. Each has its own model and comes from one place.
- **A shared rare table** for every monster over level 20.
- **Twelve small events** while you work, about one each 20 to 40 minutes, never in a fight: a gull steals an item and you chase it. A runaway barrel. A pedlar with one odd thing. A falling star to mine. A lantern to follow at the edge of the wood. A stray dog that digs. A lost child who wants to go home. A rhyme that hides a place.
- **Thirty things to find on foot:** a loose stone behind the chapel, a tin under the jetty, a ring in the pond at level 30, a carving that names the king.

**Check it worked.** Force each rare drop and each event from a test. Over 10,000 simulated kills the rates are within 10% of the table.

### 20. Nothing you do is written down

**Impact 4. Size M.** Checks failed: 12.5, 12.6, 12.7.

**Why it reads as a demo.** A long game needs a reason for the next hour. After 30 starter tasks there is no list of anything left to do.

**What finished games do.** OSRS has a collection log with 1,925 places to fill [49], 492 diary tasks over 12 regions, each tier with a reward you use [50], a summary page with levels, finds and time played [51], and a cape with its own emote for every level 99 [25].

**What ours does.** Kills are counted and saved (`combat.gd:155`), then used for one quest check and shown nowhere. No play time, no list of finds. At 99 a tooltip reads "Max level" (`panels.gd:109`).

**Build this.**

- **A Book of Deeds**, opened from the quest tab: Creatures (kills, first met, what they drop, blanks for what you have not seen fall), Finds (every special item as a dark shape until found), Places (visited out of all), Dishes and crafts made, Fish and animals caught, Tunes heard, and Your story (hours, steps, deaths, richest moment).
- **Data:** `Game.found`, `Game.seen`, `Game.made`, `Game.visited`, `Game.time_played`, filled in from `add_item()`, `Combat.kill()`, `Actions.produce()` and `region_check()`. Add them to `SAVED`.
- **Deeds by region.** Eight regions, four tiers, five deeds in each: 160. Every tier pays something used in that region, such as a shortcut, a bank box or cheaper planks.
- **Pages reward you** at 25, 50, 75 and 100%.
- **Capes for 99** from a master for each skill.

**Check it worked.** A test does one of everything and checks every page moved. Old saves load with empty pages.

### 21. The dungeon is nine boxes on a black sheet

**Impact 4. Size M.** Checks failed: 3.13, 7.10.

**Why it reads as a demo.** The final area is where the game should look its best. Straight brown rectangles, one kind of wall and torches that light nothing look like a level made in an hour.

**What finished games do.** Light that changes with the place is a basic part of mood in every art critique I read [4]. Players call a place empty when it lacks detail and reward [29].

**What ours does.** `_dungeon()` draws nine rectangles joined by corridors two tiles wide. One wall model is repeated 670 times. Twenty torches have no light. Eight pieces of cobweb, mushroom and stalagmite in the whole dungeon. The throne room holds a throne, four coffins and four torches. Outside the walls is pure black. Picture: pics/sheet_dungeon.png.

**Build this.**

- **Light baked in**, like the shade in item 1: each torch, fire, lava pool and glowing mushroom warms the ground corners and the wall pieces within 5 tiles. Wall pieces can take a colour each (`MultiMesh.use_colors`). Let the torches flicker by moving one number in the shader.
- **Shape.** Rooms from `blob()`, not `rect()`. Floors on three levels with steps and ledges, a chasm with a rope bridge, a flooded room, a collapsed corridor to climb round.
- **Four parts that look different:** natural cave near the ladder, old mine works with rails and props, burial halls with paved floor, pillars and wall niches, and the throne hall, 26 by 18, with a carpet, eight pillars, broken banners and a ceiling lost in the dark.
- **Things to find:** an inscription in each part, a locked side room, a lever, a shortcut back to the ladder that opens from the far side.
- **A roof edge**: draw the top of the rock in dark grey for four tiles before it goes black.

**Check it worked.** Reach test as now. Ground within 3 tiles of a torch is at least 40% brighter than ground 8 tiles away.

### 22. Things stand in rows, as if on a test bench

**Impact 3. Size M.** Checks failed: 3.6, 7.12.

**Why it reads as a demo.** A mine with no hill, where ores wait in a line beside a lone furnace on open ground, looks like a sheet for checking models.

**What finished games do.** Critics of stock-looking games point at pieces put down untouched and unmixed [52]. The first hour study warns that sameness tells players they have already seen everything [19].

**What ours does.** Ironback Mine is flat bare ground with 24 rocks set out at even gaps, one furnace and one anvil under the open sky. The agility course is six props on a lawn with two square ponds. Eighteen identical graves stand in a grid of 3 by 6. The nine rune altars are one model with a different coloured stone. Trees are one size, turned in four directions (`world_object.gd` setup). Pictures: pics/v_mine.png, pics/v_east.png, pics/v_ash.png.

**Build this.**

- **Vary every copy.** Trees, rocks, bushes and graves get a scale from 0.85 to 1.2, any angle, and a tint of up to 6% from their tile number. Three shapes for the ordinary tree, two for the oak, five for graves. `WorldObject.setup()`, about ten lines, plus eight models.
- **Give each place a reason.** The mine goes into a hillside: a quarry face four tiles high, a cave mouth with props and rails, ore in seams along the face, carts, a spoil heap, a hut round the furnace. The agility course runs through trees, over a stream and along a broken wall. Graves lean, sink and crowd towards the chapel ruin.
- **Clump the plants.** Pick 60 centres and scatter around them with a normal spread, instead of one even sprinkle in `scatter()`. Leave clearings. Put bushes and dead wood under trees.
- **One small story for each place:** a boot by the pond, a broken cart on the hill road, a rope down a well.

**Check it worked.** No two neighbouring trees share scale and angle. No three rocks in the mine stand in a straight line at equal gaps.

### 23. You cannot look at anything

**Impact 3. Size M.** Checks failed: 7.8, 8.11.

**Why it reads as a demo.** Players click what catches their eye. When a signpost, a bed, a banner and a cart all answer "Walk here", the world turns into wallpaper.

**What finished games do.** "Almost anything in Gielinor can be examined", scenery included [53]. The jokes in those lines are a large part of the game's voice.

**What ours does.** 585 props cannot be clicked at all, both signposts among them. They live in `map.decor`, which `main.menu_for()` never looks at. Items do have lines, but 353 items share 170 of them and twelve bows have the same one.

**Build this.**

- **Find the prop.** While building decor, also fill `map.look[tile] = model`. In `main.menu_for()`, after the objects, look up the ground tile that was clicked and add Examine. About 25 lines.
- **`PROPS` table:** a name and two or three lines for each of the 56 kinds, chosen by tile so neighbours differ. For example, barrel: "It sloshes." / "Empty, and it wants you to know." / "Someone has written KEEP OUT on the lid, on the inside."
- **Signposts can be read**: a small board with arrows and distances to the nearest places in each direction, worked out from `map.labels`.
- **Books, notices, graves and paintings carry the story.** Twenty graves with a name and one line each. A notice board in the square that changes after quests.
- **One line of its own for every item.** 183 new lines.

**Check it worked.** Every decor model has an entry in `PROPS`. No two items share a description.

### 24. A blue wall for a sky and a hard edge to the sea

**Impact 3. Size M.** Checks failed: 3.10, 3.11, 3.12.

**Why it reads as a demo.** Tilt the camera and half of the picture is one flat colour. It is the default look of an empty project.

**What finished games do.** Critiques of flat-looking games ask for contrast, light with direction and a vision of the mood [4]. OSRS too has a plain sky in many places, so this matters less than the ground.

**What ours does.** Background colour #8fb4cf everywhere above ground (`world.gd:55`). The beach is a saw-toothed strip that stops at the water with no foam. The four islands, the town and the ash fields share one light. Pictures: pics/v_docks.png, pics/v_meadow_b.png.

**Build this.**

- **Sky:** a half-sphere mesh that follows the camera, coloured from a pale horizon to a deeper top, with two slow layers of flat clouds from the noise picture used for the ground. One unshaded shader, about 25 lines. Set the fog to the horizon colour.
- **Shore:** store distance to land for each water tile, write it to a small picture and let `water.gdshader` draw two moving bands of foam within 0.8 tiles and lighter water within three. About 20 lines.
- **Mood by region.** A table of sky top, horizon, fog start and end, sun colour and strength, and background light for each region, blended over three seconds in `region_check()`. Ash fields: brown, close fog. Frostholm: white, long shadows. Forest: green and dim. Docks: bright and hazy.
- **Weather** (later): rain in some regions every 20 to 40 minutes, for three to six minutes.

**Check it worked.** Pictures of each region next to each other can be told apart with the interface hidden.

### 25. Symbols are borrowed from the shop

**Impact 3. Size M.** Checks failed: 3.15.

**Why it reads as a demo.** A prayer drawn as a dark battleaxe and a skill drawn as a loaf look like stand-ins waiting for an artist.

**What finished games do.** My judgement: a symbol must be readable at once and mean one thing. In OSRS every skill, prayer and spell has its own drawing, as far as I know.

**What ours does.** `DB.SKILL_ICON` and the `icon` of every prayer point at item pictures (`db.gd:12`, `db.gd:89`). Spells are coloured dots, and four teleports share one ring. Only six symbols were drawn for the interface. Picture: pics/sheet_tabs.png.

**Build this.**

- **61 symbols in one style:** 24 skills, 18 prayers, 19 spells. Make them in `tools/build_items.py icons` from simple models with the same outline as the items, at 32 by 32, two colours and one highlight. One idea for each: agility a running figure, thieving a hand and coin, slayer a crossed claw, farming a sprout in soil.
- **Show state by shape as well as colour:** a prayer that is on gets a bright ring, one that is locked gets a small padlock.
- **Tabs** use the same set at 24 by 24.

**Check it worked.** No skill, prayer or spell shares a picture with an item or with another.

### 26. Map, bank and progress stop at the first version

**Impact 3. Size M.** Checks failed: 6.4, 6.5, 6.10.

**Why it reads as a demo.** These are the windows a long-time player opens a thousand times. Each does the least it can.

**What finished games do.** The OSRS map has a key: click an entry and its icons flash. It zooms, and icons explain themselves on hover [54].

**What ours does.** The map marks banks and altars only, cannot zoom or move, and writes place names over buildings (`map_view.gd`). The bank has search but no order, tabs or dragging (`windows.gd:46`). Progress to the next level is a number in a tooltip (`panels.gd:109`). Pictures: pics/w_map.png, pics/w_bank.png.

**Build this.**

- **Map:** three zoom steps, drag to move, icons for shops by trade, quest starts, fishing, mines, altars, boats and shortcuts, a key that makes icons flash, your own pins (up to 20), and places drawn as blank parchment until you have been there.
- **Bank:** drag to arrange, eight tabs with the first item as the label, sort by kind or worth, keep a shadow of an item you have run out of, remember the last amount, type any amount.
- **Progress:** a thin bar under each skill in the tab, and a small tracker under the minimap for the skill in use: experience for the hour, how many more actions, minutes to go. Click a skill to pin it.
- **Skill guide:** a filter for "what can I do now", and a short line on where to do it.

**Check it worked.** Click tests for each. A bank with 353 different items opens in under 100 ms.

### 27. Small slips anyone can see

**Impact 3. Size S.** Checks failed: 3.9, 6.1, 11.5.

**Why it reads as a demo.** Each is tiny. Together they say nobody has looked closely. The study of first hours found exactly this: small annoyances are shrugged off one at a time and end the session when they pile up [19].

**What finished games do.** An interface art director's list of beginner mistakes covers hard-to-read text and loose alignment [55]. A guide to avoiding the stock look warns about default parts left untouched [52].

**What ours does.** Locked lines in every skill guide are smeared, because `Ui.label()` puts a black shadow under brown text on parchment (`ui.gd:87`; pics/zoom_guide_map.png). "Build some furniture in your house" is cut off in the task list. The volume sliders and tooltips are Godot's own grey ones. Quests are told apart by red, yellow and green only. The chat box covers 42% of the screen's width and 23% of its height even when it is empty.

**Build this.**

- `Ui.label()` (`ui.gd:87`): raise the limit from 0.2 to 0.45, so only light text gets a shadow. In `open_guide()` darken the locked colour from #6a5a40 to #4a3e2a (contrast on parchment goes from 3.2 to 5.0) and the green numbers from #005f00 to #004f00.
- Shorten the task to "Build something in your house".
- Theme `HSlider` (track, filled part, square brass grabber from the scrollbar colours) and `TooltipPanel` and `TooltipLabel` (the stone panel, 16 point). Eight lines in `Ui.setup()`.
- Put a mark before each quest name: an open circle, a half circle, a tick.
- Let the chat box fold to its last two lines, half see-through, after 15 quiet seconds, and open on hover or on a new message.
- Space "Your Woodcutting level is now 2" away from the line above it when the heading takes two lines (`hud.gd:184`).

**Check it worked.** `Ui` test: every label on parchment has contrast 4.5 or more. No button in the game has text wider than itself.

### 28. One save, no spare, and a way round death

**Impact 3. Size S.** Checks failed: 10.2, 10.3.

**Why it reads as a demo.** Losing a character ends the game for good. Cheating death by closing the window makes dying meaningless.

**What finished games do.** Testing lists for small games name these cases: a save cut off half way, a damaged file, a full bag, quitting at a bad moment [56].

**What ours does.** Good: the save is written to a second file and renamed (`game.gd:388`). Missing: no older copy to go back to. And a hole: quit in the three seconds between "Oh dear, you are dead!" and waking up, and you come back alive with 1 Hitpoint and every item. Tested: saved with hp 0 and 5,000 coins, loaded with hp 1 and 5,000 coins.

**Build this.**

- In `Game.to_dict()`: if `player.dying`, save `"dying": true`. In `main.begin()`: if set, run `Actions.player_death()` at once.
- Keep the last three saves (`.1`, `.2`, `.3`), one for each play session. When the newest cannot be read, offer the one before it, with its date.
- In the browser also save when the page is hidden: `document.addEventListener('visibilitychange', ...)` in `web/shell.html`, calling into the game.
- Export and import a save as a file from the settings, so a browser player can move to the desktop version.

**Check it worked.** Kill the player, save, load, and check the death happened. Damage the newest file and check the older one is offered.

### 29. A browser game that needs a mouse

**Impact 2. Size M.** Checks failed: 11.8.

**Why it reads as a demo.** Anyone who gets a link will open it on whatever is in their hand. If the first right-click is impossible, so is the game.

**What finished games do.** OSRS has a mobile version, and its settings page lists options made for it [13].

**What ours does.** No touch or gamepad code. The layout itself survives a tall phone shape (pics/sheet_tall.png), but there is no way to open the right-click menu, turn the camera or zoom without a mouse and keys.

**Build this.**

- Long press of 0.4 seconds opens the menu. Two fingers turn and zoom. The menu rows grow to 34 pixels. A round button opens and closes the side tabs. Interface size starts at 140% on a touch screen.
- Gamepad (later): left stick walks, right stick turns, a cursor jumps between nearby things.

**Check it worked.** The click tests run a second time through touch events.


## 3. The checklist

131 questions. **Yes** is good. 22 pass, 15 pass in part, 94 fail. The last column points to the item in section 2 that fixes it. Pictures are in the `pics` folder beside this report.

| Group | Pass | In part | Fail |
|---|---|---|---|
| First minute | 2 | 3 | 6 |
| Title screen and menus | 2 | 1 | 10 |
| Art and light | 2 | 2 | 11 |
| Movement and animation | 1 | 1 | 9 |
| Sound | 1 | 1 | 9 |
| Interface | 4 | 2 | 4 |
| World | 1 | 1 | 11 |
| Variety | 0 | 0 | 14 |
| Feedback | 3 | 2 | 3 |
| Rough edges | 5 | 2 | 1 |
| Settings and comfort | 0 | 0 | 8 |
| Ending and long game | 1 | 0 | 8 |

### 1. First minute

| # | Question | Source | Ours | Evidence | Fix |
|---|---|---|---|---|---|
| 1.1 | Is the player in control within three clicks of starting? | [57] | Yes | One click on Play. `hud.gd:384`, pics/fm_title.png |  |
| 1.2 | Does the first screen show something only this game has? | [30] [52] | **No** | It is a form: name box, twelve arrow buttons, one Play button, in the ordinary game font over the town square. pics/fm_title.png | 11 |
| 1.3 | Does play begin in a place made for beginning? | [17] [18] | **No** | You appear in the middle of the main town square at (63,65). `game.gd:87`, pics/fm_00.png | 7 |
| 1.4 | Is there one clear first goal, marked in the world? | [19] [18] | In part | One line of chat says to talk to Warden Tobin. No arrow, no marker over his head, nothing on the minimap, and he wanders about. pics/fm_02.png | 7 |
| 1.5 | Is each idea taught by doing it, one at a time? | [18] [17] | **No** | Tobin explains everything in text and checks nothing. The rest is a list of 30 tasks in no order. `talk.gd:140-157`, `db.gd:227` | 7 |
| 1.6 | Are teaching texts short? | [18] | In part | Tobin's ten boxes average 21 words and the longest is 30. "Where is everything?" is four boxes naming eleven places at once | 7 |
| 1.7 | Is a new player's bag free of things nobody has explained? | [17] | **No** | 14 stacks, among them runes, arrows and a tinderbox. `game.gd:88`, pics/fm_00.png | 7 |
| 1.8 | Is there a reward within the first few minutes? | [19] | Yes | The first tree pays 100 coins and Woodcutting reaches level 2 after four logs. pics/play_03_got_logs.png |  |
| 1.9 | Does the first session show a glimpse of something much bigger? | [19] | In part | Only one villager line out of five mentions the crypt. Nothing can be seen from the square | 7 |
| 1.10 | Can you tell the player from the townsfolk? | [7] | **No** | The ready-made player and all four villagers look like the same man: brown hair, blue shirt, brown trousers. `hud.gd:413`, `db.gd:191`, pics/fm_00.png | 2 |
| 1.11 | Can you always see your own character? | [19] | **No** | Behind the first tree a new player chops, the character is completely hidden. True of 24 of the 130 trees on the main island, measured from the starting camera. In the first fight you hide the hen. pics/play_00_chop_a.png, pics/sheet_hen.png | 18 |

### 2. Title screen and menus

| # | Question | Source | Ours | Evidence | Fix |
|---|---|---|---|---|---|
| 2.1 | Can settings be reached from the title? | [32] [33] | **No** | The title has no settings. Music starts before you can turn it down. `hud.gd:339-384` | 11 |
| 2.2 | Are there credits? | [32] [34] [41] [58] | **No** | The word does not appear in the code | 11 |
| 2.3 | Is there a quit button? | [32] [33] [58] | **No** | Only the window's own cross. In fullscreen there is no button at all. `main.gd:62` | 11 |
| 2.4 | Can more than one character be kept? | my judgement | **No** | One save file, one name. `game.gd:14` | 11 |
| 2.5 | Does Continue say what you are continuing? | my judgement | **No** | A bare button. The form above it still shows a stranger in default clothes. pics/size_800x600_title.png | 11 |
| 2.6 | Does erasing something ask first? | my judgement | Yes | "Click again to replace your saved game". `hud.gd:383` |  |
| 2.7 | Is a version number shown? | [58] | **No** | project.godot says 0.1.0 and the player never sees it | 11 |
| 2.8 | Does Escape open a menu with resume, settings and quit? | [33] [59] | **No** | Escape only closes windows. `hud.gd:120` | 15 |
| 2.9 | Can a single-player game be paused? | [33] [59] | **No** | Nothing in the code pauses. Monsters keep hitting while you read the settings | 15 |
| 2.10 | Do the menus work from the keyboard? | [43] | **No** | Every button is told not to take focus. `ui.gd:101` | 15 |
| 2.11 | Does the title move and have its own music? | [30] [31] | In part | The camera circles the square. The music is the same 37-second town loop. `hud.gd:344` | 11 |
| 2.12 | Does the title sell the world and not the parts list? | [30] | **No** | "Twenty-four skills. Five small islands." `hud.gd:350` | 11 |
| 2.13 | Does loading look like part of the game? | my judgement | Yes | The browser page shows the splash picture, a bar and megabytes. web/shell.html |  |

### 3. Art and light

| # | Question | Source | Ours | Evidence | Fix |
|---|---|---|---|---|---|
| 3.1 | Do things touch the ground with a shadow? | [3] [4] | **No** | No shadow of any kind: no sun shadows, no dark patch under feet, no darker ground beside walls. `world.gd:52-73`, pics/v_town_low.png | 1 |
| 3.2 | Does the ground have detail at the size of a person? | [29] | **No** | Every tile is one flat colour. The town, a block of 38 by 38 tiles, has no tufts at all, because `map_data.gd:194` marks it flat. Outside it there is one grass tuft for every 36 grass tiles | 1 |
| 3.3 | Are the edges between kinds of ground handled one way? | [52] | **No** | Paths have hard square steps, dirt fades like a smear, the beach is saw-toothed. pics/v_docks.png, pics/v_goblins.png | 1 |
| 3.4 | Do buildings have different shapes? | [52] | **No** | 15 buildings: one storey, one wall height, one four-sided roof, two wall styles. Only the roof colour changes. `world.gd:176`, pics/v_town_low.png | 5 |
| 3.5 | Can you tell a shop from outside? | my judgement | **No** | No signs, chimneys, awnings or goods outside any shop. pics/v_town_low_e.png | 5 |
| 3.6 | Do trees, rocks and graves vary? | my judgement | **No** | One model for each kind. 93 ordinary trees are the same tree at the same size in four directions. 18 identical graves. pics/props_trees.png, pics/v_ash.png | 22 |
| 3.7 | Do people have different bodies? | [7] | **No** | One box body for 31 kinds of people. The ogre is that body at 1.55 size. pics/cast_people.png | 2 |
| 3.8 | Do all models look like one artist made them? | [3] [52] | Yes | Same shapes, same flat shading, one colour method for all 208 models. pics/props_town.png |  |
| 3.9 | Is the screen free of default engine parts? | [52] | In part | Fonts, panels and buttons are custom. The volume sliders and the tooltips are Godot's own grey ones. `panels.gd:253`, pics/tab_settings.png, pics/tip_stats.png | 27 |
| 3.10 | Is there anything in the sky? | my judgement | **No** | One flat blue, #8fb4cf. `world.gd:55`, pics/v_meadow_b.png | 24 |
| 3.11 | Does the water meet the land believably? | my judgement | **No** | No foam, no wet sand, no shallows. pics/v_docks.png | 24 |
| 3.12 | Does the light change the mood from place to place? | [4] | In part | The dungeon has its own light. Every place above ground shares one. `world.gd:469-482` | 24 |
| 3.13 | Do lamps, torches and fires light what is near them? | my judgement | **No** | Twenty torches in the dungeon and four lamp posts in town light nothing. pics/sheet_dungeon.png | 21 |
| 3.14 | Do far things fade out instead of popping? | my judgement | Yes | Fog from 30 to 58 tiles hides the far edge. `world.gd:62` |  |
| 3.15 | Does every skill, prayer and spell have its own symbol? | my judgement | **No** | Prayers are darkened pictures of axes and shields. Four teleports share one ring in four colours. Cooking is a loaf from the shop. `db.gd:12`, `db.gd:89`, pics/sheet_tabs.png | 25 |

### 4. Movement and animation

| # | Question | Source | Ours | Evidence | Fix |
|---|---|---|---|---|---|
| 4.1 | Does the scenery move? | [11] [10] | **No** | With people hidden, 0.01% of the town picture and 0.0% of the farm picture changed in two seconds. The fountain is still. Only sea, fire and fishing rings move | 4 |
| 4.2 | Do people work at something? | [11] [10] | **No** | Not one of the 188 people and animals has a working pose. The smith never hammers | 4 |
| 4.3 | Do people stand in different ways? | [10] | **No** | One standing pose for everyone. `char_model.gd:141-143` | 4 |
| 4.4 | Does each kind of weapon have its own swing? | my judgement | **No** | Sword, axe, battleaxe and greatsword share one slash. All animals share one lunge. `combat.gd:96`, `char_model.gd:206` | 12 |
| 4.5 | Do poses blend into each other? | [9] | **No** | Stopping a run moves a leg by up to 42 degrees in one frame. Nothing is blended. `char_model.gd:128` | 3 |
| 4.6 | Do feet stay put on the ground? | [9] | **No** | The knee bends on the wrong half of the step, so the foot on the ground slides forward at 2.5 tiles a second under a body moving at 1.7. At a run, 5.6. `char_model.gd:137`, pics/compare_gait.png | 3 |
| 4.7 | Do things react when you use them? | [35] [36] | **No** | A tree becomes a stump in one frame. No shake, no chips, no fall. pics/play_03_got_logs.png | 18 |
| 4.8 | Do doors open and close? | my judgement | **No** | Every door stands open for ever. pics/sheet_in.png | 18 |
| 4.9 | Is dying and coming back shown? | my judgement | In part | Monsters fall over, then vanish after 1.8 seconds and later pop back in. `npc.gd:66`, `npc.gd:146` | 12 |
| 4.10 | Do bodies keep out of each other? | my judgement | **No** | Monsters walk into the same tile. In the goblin camp two stood inside each other in 195 of 200 ticks. `world.gd:283`, pics/zoom_death.png | 13 |
| 4.11 | Does your gear show on your body? | my judgement | Yes | Helmet, armour, cape, gloves, boots, weapon and shield all change. `char_model.gd:85` |  |

### 5. Sound

| # | Question | Source | Ours | Evidence | Fix |
|---|---|---|---|---|---|
| 5.1 | Does every action make a sound? | [60] [35] | **No** | Silent: walking, a monster dying, a monster attacking, doors, starting a quest, turning a page of talk, moving items, opening most windows, a refused action | 6 |
| 5.2 | Do common sounds have several versions? | [14] [15] | **No** | One recording each, with the pitch moved by 5%. `sfx.gd:29` | 6 |
| 5.3 | Does each place have its own background sound? | [13] [61] | **No** | None anywhere. No birds, wind, sea, crowd or drips | 6 |
| 5.4 | Are there footsteps? | [14] | **No** | None. The course notes ask for at least six for each surface | 6 |
| 5.5 | Do sounds come from where they happen? | [13] | **No** | All sounds play at the same volume in the middle. Everything is one channel at 22 kHz. `sfx.gd:13` | 6 |
| 5.6 | Are the tunes longer than a minute? | [16] | **No** | 32, 34, 37 and 40 seconds | 6 |
| 5.7 | Do different places have different tunes? | [12] | **No** | Four tunes for the whole game. The four islands and the final boss have none of their own. `world.gd:483-486` | 6 |
| 5.8 | Do tunes fade into each other? | my judgement | **No** | Hard cut the moment you cross a line. `sfx.gd:33` | 6 |
| 5.9 | Do animals and monsters have voices? | my judgement | **No** | There is no animal or monster sound among the 35 sound files | 6 |
| 5.10 | Are there jingles for a level and a quest? | [62] | Yes | One of each |  |
| 5.11 | Are there separate volumes? | [43] [33] | In part | Music and sounds. No master, no ambience. `panels.gd:252` | 15 |

### 6. Interface

| # | Question | Source | Ours | Evidence | Fix |
|---|---|---|---|---|---|
| 6.1 | Is all text whole and clear? | [55] | **No** | Locked lines in every skill guide are smeared by a black shadow. One of the 30 task names is cut off. pics/zoom_guide_map.png, `ui.gd:87` | 27 |
| 6.2 | Do conversations show who is speaking? | [44] | **No** | A name and plain text. No face. pics/w_talk1.png | 16 |
| 6.3 | Does the quest log keep the story so far? | my judgement | **No** | It shows only the current step. Old steps vanish. `windows.gd:377` | 8 |
| 6.4 | Does the map have icons, a key and zoom? | [54] | **No** | Coins for banks and dots for altars. No shops, no quest starts, no key, no zoom. pics/w_map.png | 26 |
| 6.5 | Can you see progress to the next level without hunting for it? | my judgement | In part | Numbers in a tooltip on the skills tab. No bar anywhere. `panels.gd:109` | 26 |
| 6.6 | Are there tooltips? | [63] | Yes | Tabs, skills, prayers, spells and recipes have them, though they cover what they explain. pics/tip_stats.png |  |
| 6.7 | Does the interface fit small and large windows? | [56] [64] | Yes | Clean at 800 by 600 and 1920 by 1080. pics/sheet_800.png |  |
| 6.8 | Are there two fonts or fewer? | [65] | Yes | Two sizes of one family |  |
| 6.9 | Is the screen free of leftover test text? | [1] | Yes | None found |  |
| 6.10 | Can the bank be tidied? | my judgement | In part | Search only. No tabs, no sorting, no dragging. pics/w_bank.png | 26 |

### 7. World

| # | Question | Source | Ours | Evidence | Fix |
|---|---|---|---|---|---|
| 7.1 | Is there something to see every few seconds? | [28] | Yes | Named places are 7 to 17 seconds apart at a run |  |
| 7.2 | Is the world bigger than a stroll? | my judgement | **No** | Every named place is within 17 seconds of the start. The longest trip between two of them is 32 seconds | 10 |
| 7.3 | Does the coast look natural? | my judgement | **No** | The island is a square with rounded corners. `map_data.gd:167`, pics/w_map.png | 10 |
| 7.4 | Are rooms furnished? | [11] [8] | **No** | The 14 finished buildings hold 51 things on 564 floor tiles, one for every 11. The tackle shop holds one oven. The herbalist has a table and a bookshelf. pics/sheet_in.png | 5 |
| 7.5 | Do people have homes? | my judgement | **No** | Two beds in the world for 31 kinds of people | 5 |
| 7.6 | Are there hills, cliffs or upstairs rooms? | my judgement | **No** | Highest ground is 2 tiles. Half of all land is under 0.11. No upper floors | 10 |
| 7.7 | Is there a landmark you can steer by? | my judgement | **No** | Nothing on the main island is taller than a roof. The lighthouse is on another island | 10 |
| 7.8 | Can you look at things? | [53] | **No** | 585 props cannot be clicked at all, among them both signposts, every bed, banner, cart and grave | 23 |
| 7.9 | Do townspeople go somewhere? | [11] | **No** | They step in a random direction inside a small square. `npc.gd:84` | 4 |
| 7.10 | Is the dungeon a place, not a set of boxes? | [29] | **No** | Nine bare rectangles on a black background. The last boss sits in one with four coffins and a chair. `map_data.gd` _dungeon(), pics/sheet_dungeon.png | 21 |
| 7.11 | Do regions look different? | my judgement | In part | Snow, ash, sand and wood do. Most of the main island is one green |  |
| 7.12 | Are things placed the way people or nature would? | [52] [19] | **No** | Rocks stand in rows on open ground beside a lone furnace. Graves stand on a grid. pics/v_mine.png, pics/v_ash.png | 22 |
| 7.13 | Does wandering off pay? | [8] [29] | **No** | One locked chest in the whole game. `map_data.gd`, treasure_chest | 19 |

### 8. Variety

| # | Question | Source | Ours | Evidence | Fix |
|---|---|---|---|---|---|
| 8.1 | Are there enough stories to call it a role-playing game? | [20] | **No** | Three. Two are "bring me this". The third is "bring me this, then kill him" | 8 |
| 8.2 | Do quests come in several types? | [22] | **No** | Fetch, fetch, fetch and kill | 8 |
| 8.3 | Does any answer you give change anything? | [22] | **No** | 53 answers in 21 menus. None changes what happens later | 8 |
| 8.4 | Is there more than ten minutes of talk? | my judgement | **No** | 1,532 spoken words in 104 boxes, about eight minutes of reading for the whole game | 8 |
| 8.5 | Do people have something new to say later? | [45] | **No** | Fixed lines. Villagers have five between them and farmers three. `talk.gd:79` | 16 |
| 8.6 | Do people notice what you did? | [45] | **No** | After you kill the king, only the priest says anything new. `talk.gd:237` | 16 |
| 8.7 | Do monsters behave differently from each other? | [19] [38] | **No** | One brain for all 21 that fight: walk up and hit. No special attack. `npc.gd:105` | 13 |
| 8.8 | Does the boss teach you something? | [37] | **No** | A large skeleton with 35% magic attacks. At level 60 in the best armour, one click and no food wins at least 10 fights in 12, in about a minute | 13 |
| 8.9 | Is some loot special? | [26] [47] | **No** | Four wearable things in the game come only from monsters. One ring, one pair of boots | 19 |
| 8.10 | Are items more than recolours? | [38] [26] | **No** | 353 items use 96 shapes. 66 are eleven shapes in six metals | 19 |
| 8.11 | Do descriptions vary? | [53] | **No** | 353 items share 170 descriptions. Twelve bows have the same one | 23 |
| 8.12 | Is all the writing the game's own? | [46] [2] | **No** | Several lines, prayer names, spells and one whole quest match OSRS. See the item on copied lines | 17 |
| 8.13 | Do surprises happen? | [48] | **No** | No random events of any kind | 19 |
| 8.14 | Do skills change as you climb? | [24] | **No** | Agility has one course and one shortcut, both by level 15. pics/w_guide_agility.png | 9 |

### 9. Feedback

| # | Question | Source | Ours | Evidence | Fix |
|---|---|---|---|---|---|
| 9.1 | Does every click answer at once? | [35] | Yes | A cross at the spot, and the action is written at the top left. `overlay.gd` |  |
| 9.2 | Do hits feel like hits? | [35] [36] | In part | A number, a sound and a flinch. No flash, no push, no bits flying. `combat.gd:107-115` | 12 |
| 9.3 | Is a level-up a moment? | [62] | Yes | Jingle, sparks, and a panel with what you unlocked. `hud.gd:177`, pics/play_05_level_up.png |  |
| 9.4 | Is finishing a quest bigger than finishing a cake? | [62] | **No** | The last quest ends in the same small box as the first. pics/tip_ending.png | 14 |
| 9.5 | Is a rare drop a moment? | [47] | **No** | The best sword in the game lands as quietly as a bone. `combat.gd:159`, pics/tip_raredrop.png | 19 |
| 9.6 | Do refusals say why? | my judgement | Yes | "You also need: 1 x bowstring", "You need a Mining level of 15" |  |
| 9.7 | Does the game warn you before you die? | my judgement | **No** | Only a small number changes colour | 12 |
| 9.8 | Does the game say when it saves? | my judgement | In part | Silent. The settings tab mentions 30 seconds | 15 |

### 10. Rough edges

| # | Question | Source | Ours | Evidence | Fix |
|---|---|---|---|---|---|
| 10.1 | Is the save written safely? | [56] | Yes | Written to a second file, then renamed. `game.gd:388` |  |
| 10.2 | Is a broken save survivable? | [56] | In part | It says the file could not be read. There is no older copy to go back to | 28 |
| 10.3 | Does death still count if you quit at that moment? | my judgement | **No** | Quit while the character is falling and you return with 1 Hitpoint and every item. Tested | 28 |
| 10.4 | Is a full bag handled? | [56] | Yes | Rewards drop at your feet or go to the bank. `game.gd` give() |  |
| 10.5 | Does closing the window save? | [56] [58] | Yes | `main.gd:62` |  |
| 10.6 | Does a click on nowhere behave? | my judgement | Yes | You walk to the nearest reachable tile, or are told "I can't reach that!" |  |
| 10.7 | Does switching away behave? | [40] [56] | In part | It saves, but the game and the music run on. `main.gd:65` | 15 |
| 10.8 | Are odd names safe? | my judgement | Yes | Brackets and accents work. Letters the font lacks, such as Japanese or Greek, depend on the system |  |

### 11. Settings and comfort

| # | Question | Source | Ours | Evidence | Fix |
|---|---|---|---|---|---|
| 11.1 | Can keys be changed? | [42] [43] | **No** | Keys are fixed in the code. `hud.gd:117-140` | 15 |
| 11.2 | Are there picture options? | [33] [64] | **No** | One fullscreen button. No frame limit, smoothing, shadows, view distance or brightness | 15 |
| 11.3 | Can text and buttons be made larger? | [43] [13] | **No** | They only follow the window size | 15 |
| 11.4 | Can the camera be tuned? | my judgement | **No** | No speed, no invert, no reset | 15 |
| 11.5 | Is colour never the only signal? | [43] | **No** | Quests are red, yellow or green and nothing else. `panels.gd:239` | 27 |
| 11.6 | Are settings kept apart from the save? | [43] | **No** | Volume lives in the character's save, so the title always starts loud again. `game.gd:359` | 15 |
| 11.7 | Are there time-savers for repeated work? | my judgement | **No** | No shift-click to drop. Emptying a bag of ore is 28 right-clicks and 28 choices | 15 |
| 11.8 | Can it be played on a tablet or with a pad? | my judgement | **No** | Browser build has no long-press for the right-click menu. No pad support | 29 |

### 12. Ending and long game

| # | Question | Source | Ours | Evidence | Fix |
|---|---|---|---|---|---|
| 12.1 | Is there a real ending? | [40] | **No** | A cape, a box and two lines from the priest. `talk.gd:225-236` | 14 |
| 12.2 | Is there anything after the ending? | [21] | **No** | One sentence: his old sword might drop. A 3 in 89 chance | 14 |
| 12.3 | Does the world change after big quests? | [45] [21] | **No** | Nothing on the map changes | 14 |
| 12.4 | Does every skill give something new to the top? | [23] [24] | **No** | Attack stops at 50, Defence 40, Prayer 43, Slayer 45, Ranged 55, Agility 15. In 20 of 24 skills nothing unlocks after level 80 | 9 |
| 12.5 | Is there a long list of goals? | [49] [50] | **No** | 30 starter tasks | 20 |
| 12.6 | Is what you did written down somewhere? | [51] | **No** | Kills are counted and saved but never shown. No play time. `combat.gd:155` | 20 |
| 12.7 | Is mastering a skill rewarded? | [25] | **No** | The tooltip says "Max level" | 20 |
| 12.8 | Is there a hard thing to do again and again? | [37] | **No** | The king comes back after 36 seconds, unchanged | 13 |
| 12.9 | Is there a reason to come back tomorrow? | my judgement | Yes | Crops grow while the game is closed |  |

## 4. What already works and should be kept

- One hand made everything. All 208 models share the same shapes, flat shading and colour method. New models should come from the same library.
- Worn gear shows on the body, piece by piece.
- Clicks answer at once, and refusals say what is missing.
- Level-ups have a jingle, sparks and a list of what opened.
- The interface fits every window tried: 720 by 1280, 800 by 600, 1024 by 600, 1280 by 720, 1920 by 1080 and 2560 by 1080.
- Saving is careful, and rewards never vanish when the bag is full.
- Crops grow while the game is closed.
- The tests are thorough. Every item in section 2 ends with a test so that this stays true.

## 5. Lines, names and one quest to replace

New lines are written for this game. "Yes" in the last column means a search of the OSRS wiki confirmed the match. The others match as far as I know, but I could not open the wiki to prove it. Replace them all.


| Where | Now | Instead | Found in OSRS |
|---|---|---|---|
| db.gd goblin | An ugly green creature. | Small, green, and wearing somebody's curtain. | yes |
| db.gd cow | Converts grass to beef. | She has been chewing since Tuesday. | yes |
| db.gd wolf | Not man's best friend. | It has been behind you for a while. | yes |
| db.gd chicken | Yep, definitely a chicken. | It walks as if it owns the yard. | yes, but for a comma |
| db.gd skeleton | Could do with gaining a few pounds. | Nobody told it to stay down. | not confirmed from here |
| db.gd villager | One of Hearthmoor's many citizens. | One line for each named person. | same pattern |
| world_object.gd tree | One of the most popular trees in Hearthmoor. | Someone has carved two initials in it, and crossed one out. | not confirmed from here |
| world_object.gd dead_tree | A commonly found tree, but dead. | The last storm finished it off. | not confirmed from here |
| world_object.gd oak | A beautiful old oak. | Older than the chapel, and in better repair. | not confirmed from here |
| world_object.gd willow | These trees are found near water. | Its leaves hang like unspooled thread. | not confirmed from here |
| world_object.gd maple | I bet this makes good syrup! | Red all year. Nobody can say why. | not confirmed from here |
| world_object.gd yew | A splendid yew tree. | Dark, slow and very patient. | not confirmed from here |
| world_object.gd rune_altar | A mysterious power emanates from this shrine. | The stone hums when you lean on it. | not confirmed from here |
| world_object.gd bank_booth | The bank teller will serve you from here. | Worn smooth by a thousand elbows. | not confirmed from here |
| world_object.gd furnace | A red hot furnace. | It has not gone out in forty years. | not confirmed from here |
| world_object.gd fish_* | I can see fish swimming in the water. | Something breaks the surface, then thinks better of it. | not confirmed from here |
| player.gd die() | Oh dear, you are dead! | Everything goes dark. | yes |
| actions.gd, several | Nothing interesting happens. | That does nothing. | not confirmed from here |
| player.gd tick() | I can't reach that! | There's no way to that from here. | not confirmed from here |
| actions.gd chop() | You swing your axe at the tree. | You set to work on the tree. | not confirmed from here |
| actions.gd chop() | You get some logs. | You stack a length of wood in your bag. | not confirmed from here |
| actions.gd chop() | Your inventory is too full to hold any more logs. | Your bag won't take another log. | not confirmed from here |
| actions.gd mine() | You swing your pick at the rock. | You start on the rock. | not confirmed from here |
| actions.gd mine() | You manage to mine some copper ore. | A lump of copper ore comes loose. | not confirmed from here |
| actions.gd mine() | You just found a gem! | Something bright rolls out of the rubble! | not confirmed from here |
| actions.gd light() | You attempt to light the logs. | You strike a spark. | not confirmed from here |
| actions.gd light() | The fire catches and the logs begin to burn. | The wood takes. Mind your boots. | not confirmed from here |
| actions.gd produce() | You accidentally burn the food. | Burnt. The gulls will have it. | not confirmed from here |
| actions.gd produce() | The ore is too impure and you fail to refine it. | The iron crumbles. Too much dirt in it. | not confirmed from here |
| actions.gd runecraft() | You bind the temple's power into 27 air runes. | 27 air runes settle in your hands, still warm. | not confirmed from here |
| actions.gd pickpocket() | You attempt to pick the villager's pocket. / You pick the villager's pocket. | You drift a little too close. / Your fingers come away with something. | not confirmed from here |
| actions.gd pickpocket() | What do you think you're doing? / You've been stunned! | One of: "Hands off!", "Thief! Over here!", "I felt that." / Your head rings. | not confirmed from here |
| actions.gd Pray-at | You recharge your Prayer points. | The quiet does you good. Prayer restored. | not confirmed from here |
| actions.gd eat | You eat the bread. It heals some health. | You eat the bread. +5 Hitpoints. | not confirmed from here |
| combat.gd | There is no ammo left in your quiver. | You reach for an arrow and find none. | not confirmed from here |
| game.gd add_xp() | Congratulations, you just advanced a Mining level. You are now level 5. | Mining is now level 5. | not confirmed from here |
| hud.gd _on_level() | Congratulations, you just advanced a Mining level! / Your Mining level is now 5. | MINING 5, in the big font, with what it opens underneath. | not confirmed from here |
| hud.gd _continue() | Click here to continue | A small arrow that bobs, and the words Go on. | not confirmed from here |
| talk.gd ask() | Select an option | The speaker's name. | not confirmed from here |
| context_menu.gd | Choose Option | The name of the thing you clicked. | not confirmed from here |
| db.gd PRAYERS | Rock Skin 10, Steel Skin 28, Hawk Eye 26, Mystic Lore 27 | Vow of Stone 12, Vow of Iron 30, Vow of the Kestrel 24, Vow of the Lantern 29 | yes, names and levels |
| db.gd PRAYERS | Mystic Will 9, Rapid Heal 22, Protect Item 25 | Vow of the Ember 8, Mending Vow 19, Keeper's Vow 33 | names |
| db.gd SPELLS | Low Alchemy 21, High Alchemy 55, Superheat Ore 43, with the same runes and XP | Lesser Gilding 18 (2 fire, 1 nature, 26 XP), Greater Gilding 52 (4 fire, 1 nature, 60 XP), Forge Breath 38 (3 fire, 1 nature, 46 XP) | yes, levels, runes and XP |
| db.gd QUESTS, talk.gd baker() | A Cake for the Reeve: egg, bucket of milk, pot of flour, a lord's birthday cake | Short Measure: Marla's flour weighs less than she pays for. Follow the cart from the mill, look in three sheds, then decide whom to tell | yes, the same quest |

## 6. What I tried, and what it did

I built the cheapest parts of items 1, 2, 3, 4 and 18 in my own copy, behind one switch, so both versions can be compared at the same spots. **Look at `pics/compare_1.png`, `compare_2.png`, `compare_3.png` and `compare_gait.png` first.** About 220 lines of game code change the first impression more than any new feature would.

- Everything is in `demo_signs.patch` beside this report. It applies to the version of 21 December. Set the environment variable `HM_FIX=1` to switch it on, or `HM_FIX=2` to add real sun shadows. When building it for good, remove the switch.
- `demo_signs_probe.gd` measures everything in this report that can be counted. Copy it to `tests/probe.gd` in a copy of the game and run the probe script. Use it again after each round.
- With the changes on, the existing `rules`, `reach`, `combat` and `skills` tests still pass (2,470 checks).

| Measured | Before | After |
|---|---|---|
| Different villagers in the square | 1 of 4 | 4 of 4 |
| Grass tufts in the world | 193 | 2,068 |
| Town picture that changes in 2 s, people hidden | 0.01% | 0.38% |
| Farm picture that changes in 2 s, people hidden | 0.0% | 1.93% |
| Draw calls, town square | 344 | 366 |
| Draw calls, farm, the busiest view | 1,044 | 1,110 |
| Triangles, farm | 95,569 | 115,799 |
| Extra start-up time | | 45 ms, once |
| Trees that hide the player while chopping | 24 of 130 | 0 of 130 |
| Average walk to a tree, in tiles | 38.8 | 39.0 |
| Player walking behind a tree | hidden | seen through a dotted tree, 0.05 ms a frame |
| Foot on the ground moves the right way, walking | 34% of the time | 100% |
| Foot slides over the ground, walking (body 1.67) | 2.48 tiles a second | 0.03 |
| Foot slides over the ground, running (body 3.33) | 5.63 tiles a second | 0.09 |
| Largest jump of a leg in one frame when a run stops | 42 degrees | 2 degrees |

**Real sun shadows** (`HM_FIX=2`) work in the Compatibility renderer and look good, see `pics/compare_4.png`. They also brighten everything, as the Godot manual warns [6], so lower the sun from 0.75 to about 0.55 when they are on. They cost draw calls: 366 becomes 1,129 in the square and 1,110 becomes 1,809 on the farm. Offer them as the "Full" setting, not as the default in a browser. I could not measure a real graphics card or a browser.


What is still wrong after this step: paths still have square corners, the sky is still one colour, houses are still copies, and only plants and flags move.

### Code worth lifting

**Ground shade.** Called at the start of `_terrain()`. Each corner of each ground tile then uses `color.darkened(shade[corner])`.

```gdscript
var shade := PackedFloat32Array()

## Darkens the ground beside walls, trees and anything solid.
func _ground_shade() -> void:
	var vw := MapData.W + 1
	shade.resize(vw * (MapData.H + 1))
	shade.fill(0.0)
	var sun_xz := Vector2(0.55, 0.42)  # points away from the sun
	var add := func(px: float, pz: float, r: float, k: float) -> void:
		for j in range(maxi(0, int(pz - r)), mini(MapData.H, int(pz + r) + 1) + 1):
			for i in range(maxi(0, int(px - r)), mini(MapData.W, int(px + r) + 1) + 1):
				var d := Vector2(i - px, j - pz).length() / r
				if d < 1.0: shade[j * vw + i] = maxf(shade[j * vw + i], k * (1.0 - d * d))
	for o in map.objects:
		var id: String = o.id
		if id.begins_with("fish") or id in ["wheat", "flax", "patch", "chart_spot", "trap", "house_spot"]: continue
		var sz: Array = WorldObject.DEFS.get(id, {}).get("size", [1, 1])
		var c := Vector2(o.x + sz[0] / 2.0, o.z + sz[1] / 2.0)
		if DB.TREES.has(id) or id in ["palm", "pine"]: add.call(c.x + sun_xz.x, c.y + sun_xz.y, 2.4, 0.46)
		else: add.call(c.x + sun_xz.x * 0.4, c.y + sun_xz.y * 0.4, 1.0 + maxi(sz[0], sz[1]) * 0.6, 0.36)
	# Then the same for loose props (radius 1.7, strength 0.32; bushes and fences 1.0),
	# and for each roof: 0.44 on the wall line, 0.30 one tile out to the south and east, 0.10 inside.
```

**Grain on the ground** (`ground.gdshader`). `grain` is a 128 by 128 picture from `FastNoiseLite` (frequency 0.09, 4 octaves), blended at its edges so it repeats.

```glsl
shader_type spatial;
render_mode vertex_lighting, cull_disabled, specular_disabled;
uniform sampler2D grain : filter_nearest, repeat_enable;
varying vec3 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float small = texture(grain, w.xz * 0.125).r;
	float big = texture(grain, w.xz * 0.017 + 0.37).r;
	ALBEDO = COLOR.rgb * (0.84 + small * 0.18 + big * 0.14);
}
```

**Wind, and seeing through trees** (`sway.gdshader`). One material for each kind of plant holds its `amount`. A second copy with `faded` on is swapped in while the plant stands between the camera and the player.

```glsl
shader_type spatial;
render_mode vertex_lighting, cull_disabled, specular_disabled;
uniform float amount = 0.05;
uniform float speed = 1.0;
uniform bool faded = false;
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float h = max(0.0, VERTEX.y);
	float t = TIME * speed;
	float gust = 0.6 + 0.4 * sin(t * 0.23 + w.x * 0.05);
	VERTEX.x += sin(t * 1.3 + w.x * 0.7 + w.z * 0.4) * amount * h * gust;
	VERTEX.z += cos(t * 1.1 + w.z * 0.6) * amount * 0.6 * h * gust;
}
void fragment() {
	if (faded && (mod(floor(FRAGCOORD.x), 2.0) > 0.5 || mod(floor(FRAGCOORD.y), 2.0) > 0.5)) discard;
	ALBEDO = COLOR.rgb;
}
```

**Standing where you can be seen**, used as an extra cost in `World.path_to_entity()`:

```gdscript
func _unseen(t: Vector2i, e: Entity) -> float:
	var y := deg_to_rad(Game.hud.main.yaw)
	var side := (Vector2(t) + Vector2(0.5, 0.5) - Vector2(e.tile) - Vector2(e.size) / 2.0).normalized().dot(Vector2(sin(y), cos(y)))
	if e is WorldObject and e.pick_height > 1.5 and side < -0.6: return 3.0  # a tree between camera and player
	if e is Npc and e.pick_height < 1.3 and side > 0.6: return 3.0           # the player would cover a small animal
	return 0.0
```

**The step** in `CharModel`. It replaces the `if moving:` block of `_pose_human()`.

```gdscript
const LEG := 0.74

## One leg at phase 0 to 1. First half: on the ground, moving back at a steady speed. Second half: knee bent, swinging forward.
static func leg_at(ph: float, amp: float, lift: float) -> Vector2:
	ph = fposmod(ph, 1.0)
	if ph < 0.5: return Vector2(rad_to_deg(asin(lerpf(-1.0, 1.0, ph * 2.0) * sin(deg_to_rad(amp)))), 0.0)
	var k := (ph - 0.5) * 2.0
	# The thigh reaches a little too far, then settles back as the foot lands.
	var thigh := lerpf(amp, -1.2 * amp, smoothstep(0.0, 0.75, k)) if k < 0.75 else lerpf(-1.2 * amp, -amp, smoothstep(0.75, 1.0, k))
	return Vector2(thigh, sin(PI * pow(minf(1.0, k / 0.9), 0.8)) * lift)

	# in _pose_human(), when moving:
	var amp := 40.0 if run else 27.0
	var lift := 95.0 if run else 55.0
	var speed := (2.0 if run else 1.0) / DB.TICK
	var ph := t * speed / (4.0 * LEG * sin(deg_to_rad(amp)))
	var l := leg_at(ph, amp, lift)
	var r := leg_at(ph + 0.5, amp, lift)
	a.legL[0] = l.x; a.shinL[0] = l.y; a.legR[0] = r.x; a.shinR[0] = r.y
	a.armL[0] = -l.x * 0.8; a.armR[0] = -r.x * 0.8
	var down: float = l.x if l.y == 0.0 else r.x
	y = -LEG * (1.0 - cos(deg_to_rad(down)))
```

**Fading between poses**, just before the angles are applied:

```gdscript
var key := "%s %s %s" % [moving, run, anim]
if key != _pose:
	_pose = key
	_from = _now.duplicate()
	_mix = 0.0 if not _from.is_empty() else 1.0
_mix = minf(1.0, _mix + _dt / 0.14)
for p: String in a:
	var to := Vector3(a[p][0], a[p][1], a[p][2])
	_now[p] = (_from[p] as Vector3).lerp(to, smoothstep(0.0, 1.0, _mix)) if _mix < 1.0 else to
	a[p] = [_now[p].x, _now[p].y, _now[p].z]
```

The maker of townsfolk is `Npc.townsperson(seed)` in the patch, and the disc under feet is `Mover.blob_mesh()`.

## 7. An order that shows results early

Each round ends with something the owner can see or play.

| Round | What | Items | Why here |
|---|---|---|---|
| 1 | First sight | 1, 2, 3, 4 (wind, jobs), 18 (camera), 27 | Mostly built and measured already. Changes every picture of the game |
| 2 | First ten minutes | 7, 11, 15, 28, 6 (footsteps, background, versions), 17 | The part everyone plays. Copied lines go before anyone outside looks |
| 3 | Places worth entering | 5, 22, 23, 21, 24 | Uses the bigger world as it is filled |
| 4 | Fights and finds | 12, 13, 19, 20 | Makes the hours between levels worth having |
| 5 | People and stories | 8, 16, 14 | Needs the quest runner and the places from round 3 |
| 6 | The long climb | 9, 10, 25, 26, 29 | Largest, and easiest to add to for ever |

Two rules to keep while building. **Never add a place, person or item without its sound, its line, its shadow and its picture**, because half-dressed additions are what made this list so long. And when choosing between a new system and more of an old one, choose more: the systems are already enough.

Quick generation has its own trap: keeping the first plausible idea is what makes games feel generic [66]. For each new place ask what only this island would have.


## 8. Sources

Only the Microsoft Research paper on the first hour could be opened and read in full. For the rest I had search summaries with short quotes, because most sites are blocked from this machine. I tried bugnet.io, unity.com, gamejuice.pages.dev, gamedeveloper.com and learn.microsoft.com, then stopped. They and oldschool.runescape.wiki would have to be allowed in the session's network settings to be read directly. Check a page before quoting it in public.

1. Alpha means every feature is in, beta means all the content is in. <https://rikukat.github.io/game-dev-foundry/StagesOfGameDevelopment.html> <https://www.gamesbrief.com/2019/04/words-to-ban-3-alpha-and-beta/>
2. An AI-built OSRS clone taken down in September 2026, three days after it appeared. <https://www.pcgamer.com/software/ai/openai-employee-takes-down-chatgpt-coded-runescape-clone-following-jagex-cease-and-desist/> <https://www.dexerto.com/gaming/viral-ai-made-runescape-clone-shut-down-after-jagex-demands-takedown-3408509/>
3. Low-poly style: make it look intentional (contact shadow "grounds objects where they touch", one shading method, small palette). <https://vi3w.in/guides/low-poly-game-art-style>
4. Forum critique: "My game doesn't look good, what do I do wrong?" (no ambient occlusion, poor contrast, longer shadows). <https://gamedev.net/forums/topic/685893-my-game-doesn39t-look-good-what-do-i-do-wrong/>
5. Jagex on why their old client looked "flat, dull". <https://secure.runescape.com/m=news/dev-blog--nxt---gielinor-in-a-new-light>
6. Godot 4.8 manual on shadows in the Compatibility renderer. <https://docs.godotengine.org/en/4.8/tutorials/3d/lights_and_shadows.html>
7. Players on cloned townsfolk. <https://forums.cdprojektred.com/index.php?threads%2Fkill-the-clones.52586%2F=> <https://gamerant.com/cyberpunk-2077-update-1-3-npc-clones/>
8. Reviews of A Short Hike: a tiny island, dense enough that no space feels wasted. <https://www.gamegrin.com/reviews/a-short-hike-review/> <https://opencritic.com/game/8025/a-short-hike>
9. How indie games get their animation (cheap animation snaps between poses, feet slide). <https://theportablegamer.com/2026/08/25/how-indie-games-get-character-animation/>
10. Idle animation and crowd guides (weight shift over 4 to 8 seconds, idles built round a job). <https://mocaponline.com/blogs/mocap-news/idle-animation-game-dev-guide> <https://mocaponline.com/blogs/mocap-news/crowd-npc-animation-guide>
11. Making people and hubs feel alive (people with their own aims, a smith who stops to wipe his brow). <https://anv.itch.io/the-year-after/devlog/176557/how-to-make-npcs-feel-alive> <https://mygamedesign.com/what-makes-hub-worlds-feel-alive-and-worth-revisiting/>
12. OSRS music: 866 tracks, unlocked by place. <https://oldschool.runescape.wiki/w/Music>
13. OSRS settings: separate music, effect and area sound volumes, search bar, categories, interface scaling. <https://oldschool.runescape.wiki/w/Settings>
14. Sound design course notes, UC Irvine (many versions of each sound, six or more footsteps for each surface). <https://frost.ics.uci.edu/ics62/BasicsofSoundDesignforVideoGames-MichaelCullen.pdf>
15. Game sound tips (two to five versions of each sound). <https://soundi.si/en/guide/sfx-design-tips.html>
16. How long a music loop should be (under 45 to 60 seconds is too short, 2:00 to 2:30 for large areas) and Winifred Phillips (five minutes). <https://www.purezc.net/forums/index.php?showtopic=70024> <https://1library.net/article/linear-loop-composer-guide-game-music-winifred-phillips.y988oplz>
17. OSRS tutorial island, required before the mainland. <https://oldschool.runescape.wiki/w/Learning_the_Ropes>
18. George Fan's tutorial tips from GDC 2012. <https://www.gamedeveloper.com/design/gdc-2012-10-tutorial-tips-from-i-plants-vs-zombies-i-creator-george-fan>
19. The First Hour Experience, Microsoft Research and University of Washington (212 player reviews, 35 minute-by-minute first hours, 6 interviews). Read in full. <https://microsoft.com/en-us/research/wp-content/uploads/2016/02/First20Hour20-20CHIPlay20201420-20preprint2.pdf>
20. OSRS quests: 182 in July 2026. <https://oldschool.runescape.wiki/w/Quests>
21. OSRS quest unlocks. <https://oldschool.runescape.wiki/w/Quests/Unlocks>
22. Fetch quests and the nine kinds of quest. <https://www.pcgamer.com/games/rpg/why-wont-fetch-quests-die-the-horrible-truth-is-we-need-them/> <https://newgames.uk/tim-cain-s-9-quest-types-build-your-ultimate-rpg-quest-list->
23. OSRS Attack unlocks: weapons at 70, 75, 78, 80 and above. <https://oldschool.runescape.wiki/w/Transcript:Attack>
24. OSRS rooftop courses: nine, from level 1 to 90. <https://oldschool.runescape.wiki/w/Rooftop_Agility_Courses>
25. OSRS capes for level 99, each with its own emote. <https://oldschool.runescape.wiki/w/Skillcape>
26. Player criticism of Brighter Shores: nearly every drop is a resized or recoloured version of something else. <https://steamcommunity.com/app/2791440/discussions/0/598524451529750929> <https://steamcommunity.com/app/2791440/reviews/?browsefilter=toprated>
27. A third-party OSRS travel guide: two to three minutes on foot from Lumbridge to Varrock (its other figures disagree with each other). <https://osrsguru.com/guides/osrs-maps-travel-guide-2026.html>
28. The "40 second rule" for open worlds (often repeated, origin not proven). <https://game8.co/articles/featured/how-dragons-dogma-2-gets-the-open-world-genre-right>
29. Players on what makes a world feel empty. <https://www.resetera.com/threads/what-makes-an-open-world-empty-barren-what-makes-them-not.396688/>
30. GamesRadar on main menus: "the initial taste" of what is to come. <https://gamesradar.com/the-hidden-value-of-video-game-main-menus-and-the-design-secrets-that-compel-you-to-hit-play>
31. OSRS main menu: burning torches, its own theme, redrawn for holidays and big updates. <https://oldschool.runescape.wiki/w/Main_menu>
32. Starcom: Nexus developer, everything a game needs besides the game. <https://www.starcomnexus.com/what-goes-into-making-a-game-besides-the-game/>
33. Checklist for a first game (volume, resolution, keys, pause menu). <https://jazudu.com/blog/game-dev-checklist-first-game/>
34. 30 questions before releasing a game (credits, saving, settings). <https://mysterygamedev.substack.com/p/30-questions-to-ask-yourself-before>
35. Juice It or Lose It, GDC 2012, and a write-up of its lessons. <https://gdcvault.com/play/1016487> <https://gamejuice.pages.dev/articles/juice-it-or-lose-it-lessons>
36. The Art of Screenshake, course handout with its steps. <https://medienwissenschaft.uni-bayreuth.de/wp-content/uploads/GxD-10-Game-Feel.pdf>
37. OSRS bosses you learn by watching. <https://oldschool.runescape.wiki/w/Zulrah/Strategies> <https://oldschool.runescape.wiki/w/TzHaar_Fight_Cave/Strategies>
38. Palette swaps as lazy design. <https://giantbomb.com/wiki/Concepts/Palette_Swap>
39. A boss game devlog on what a prototype lacks: menus, progression, saves, real art. <https://zerionstudio.itch.io/folklore-boss-rush/devlog/1843483/the-prototype-is-finished-three-bosses-sound-and-a-polish-pass>
40. Demo or vertical slice? ("there's no ending", "runs fine until alt-tab"). <https://gamineai.com/blog/your-steam-demo-is-not-a-vertical-slice-stop-mislabeling-builds-2026>
41. Credits as recognition and closure. <https://champicky.com/2022/04/21/a-little-about-the-credits-screen/> <https://gamerant.com/video-game-end-credit-theme-song-best/>
42. Key rebinding: why players expect it. <https://bugnet.io/blog/key-rebinding-why-players-expect-it>
43. Game Accessibility Guidelines, basic level. <https://gameaccessibilityguidelines.com/> <https://kotaku.com/gaming-accessibility-project-hopes-to-help-more-develop-5940281>
44. OSRS talking heads and their animations. <https://runelibris.github.io/RuneLibris/Info/Dialogue>
45. People in games who notice what you did. <https://www.pcgamer.com/the-future-of-dialogue-in-games> <https://gradex.staffs.ac.uk/wp-content/uploads/2026/05/5820_Jemina_Banu_DissertationReactiveNPCs.pdf>
46. OSRS lines and names that ours repeats: goblin, cow, wolf, chicken, death message, prayers, spells, the cook's quest. <https://oldschool.runescape.wiki/w/Goblin> <https://runescape.wiki/w/Player_examine> <https://oldschool.runescape.wiki/w/Wolf> <https://oldschool.runescape.wiki/w/Chicken> <https://oldschool.runescape.wiki/w/Die> <https://oldschool.runescape.wiki/w/Mystic_Lore> <https://oldschool.runescape.wiki/w/Superheat_item> <https://oldschool.runescape.wiki/w/Cook%27s_Assistant>
47. Diablo's special drops: a clang, a beam of light and a star on the map. <https://di.diablowiki.net/Legendary> <https://pcgamer.com/diablo-3-1>
48. OSRS random events. <https://oldschool.runescape.wiki/w/Random_events>
49. OSRS collection log: 1,925 slots. <https://oldschool.runescape.wiki/w/Collection_log>
50. OSRS achievement diaries: 12 regions, four tiers, 492 tasks. <https://oldschool.runescape.wiki/w/Achievement_Diary> <https://osrstoolkit.com/tools/achievement-diary/>
51. OSRS character summary: levels, collections logged, time played. <https://oldschool.runescape.wiki/w/Character_Summary>
52. How to avoid the asset store look (inconsistency and untouched stock pieces), and a developer whose stock look cost sales. <https://bugnet.io/blog/how-to-avoid-the-asset-store-look> <https://www.wayline.io/blog/asset-flip-flop-freebies-killed-revenue>
53. OSRS examine: "Almost anything in Gielinor can be examined". <https://oldschool.runescape.wiki/w/Examined>
54. OSRS world map: icons, a key that makes them flash, zoom. <https://oldschool.runescape.wiki/w/World_Map>
55. Seven beginner mistakes in game interfaces, by an interface art director. <https://thewingless.com/index.php/2021/05/12/7-obvious-beginner-mistakes-in-your-video-games-hud-from-a-ui-ux-art-director/>
56. Testing checklists: alt-tab, window size, broken saves, full bags. <https://bugnet.io/blog/qa-testing-checklist-for-indie-game-releases> <https://snoopgame.com/blog/top-7-pitfalls-in-pc-game-qa-and-how-to-avoid-them/>
57. GameAnalytics on game openings: let people press start and get going. <https://www.gameanalytics.com/blog/create-immersive-game-intros>
58. A small game's own list of release polish: version, crash log, credits, save on close. <https://github.com/Earlyflash/TheWeightOfOfficeGame/pull/239>
59. Game menus and pause menus. <https://www.abratabia.com/game-ui-design/game-menus.php>
60. Common game audio mistakes (repeated sounds make a world feel static). <https://sfxengine.com/blog/common-game-audio-mistakes>
61. Stardew Valley leaning on background sound. <https://finalboss.io/stardew-valleys-music-quietly-ruined-other-cozy-games>
62. OSRS level jingles: two for most skills, one ordinary and one for new unlocks. <https://oldschool.runescape.wiki/w/Level_up_jingles>
63. Unity's first-time experience tips (tooltips carry the lesson past the tutorial). <https://unity.com/how-to/10-first-time-user-experience-tips-games>
64. Game making checklist (windowed and fullscreen, choose your keys). <http://earok.net/sections/articles/game-dev/theory/game-making-checklist>
65. Choosing fonts for game interfaces (two fonts at most, one for titles). <https://www.mozatype.com/how-to-choose-fonts-for-game-ui-7-common-mistakes-and-how-to-fix-them/>