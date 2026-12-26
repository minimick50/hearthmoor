# Hearthmoor: becoming its own game

Hearthmoor began as a skilling game in a well-worn style. It is being given its own look, its own names and numbers, and its own way of playing.
What stays: the quests, the people and the jokes, the places, the monsters, the Viaduct, Number Thirteen. Old saves always load, and nobody loses anything.

## 1. Its own look
- [x] Felt and stitching instead of stone, and two new typefaces
- [x] Name card, compass strip, ribbons, belt, notes that fade, speech bubbles, action card
- [x] The satchel's three pockets, skills as rings
- [x] Ink lines, a forty-minute day, lit windows, a lower camera
- [x] What You Wear with the character in the middle, the title screen, a drawn map
- [x] Every window looked at, touch, smallest screens, speed in a browser
- [x] Release 3.0

## 2. Its own names and numbers
- [x] Skills: new names and groups, one shared top level, its own learning curve, renown instead of a combat level
- [x] Metals, armour, weapons, potions, runes, prayers and spells under their own names
- [x] The satchel's size, and what a full one means
- [x] Old saves carried over, level for level
- [x] Release 3.1 (together with the first two parts of stage 3)

## 3. Its own way of playing
- [x] Fighting with a rhythm: read what is coming, and answer it
- [x] The Hearth: everything done feeds the town's fire, and the town grows with it
- [x] Release 3.2: weather, the hours, the Moth Market, grass

## After that, biggest gain first
- [x] More of the world that changes because of the player: other towns with hearths of their own (Carrying Coals)
- [x] Weather, and things that only happen at certain hours (moths, the Moth Market, dew, the evening round the Hearth)
- [x] Good strokes: the rhythm of a fight, in every skill
- [x] Walls under the ground that suit the place: dressed stone, brick, panelling, sandstone, roots, basalt
- [x] A painted sky, an opening scene, and travellers who talk like people
- [x] Who Ate the Fire?, and Home Fires joined up with the fires that the player has lit
- [x] Candles and lamplight indoors, and furniture in the bare shops
- [x] Clothes of the game's own: kettle hats, hearthplate with a coal in it, candle hats, round shields, and packs, scarves and lanterns for travellers
- [x] Every item picture redrawn, smooth and inked, in place of the 36 pixel ones
- [x] Shops as a counter of price tags, and a way to take back what was sold by mistake
- [x] The opening without a crowd in it
- [x] Heather and gorse on the open moor; the Pit has seats and a ring, the Drowned Abbey has water in it, and the Tor has its stones
- [x] People upstairs go out of sight with their floor
- [x] A proper way into the Under-Secretary's Tomb, and Orla's board with the level on it at all eighteen dungeons
- [x] The weakest-looking places, one by one, from pictures (32 of them, on 23 December)

## 4.0: nothing out of place, and nothing borrowed
- [x] Eighteen ways into eighteen dungeons, each one built for what is under it, and a lamp on the last door for each that has been beaten
- [x] Hills for the caves to go into, and nine doors that each still have a little of their house
- [x] Inside: Orla's rope in the daylight, a floor for every boss, and lights that belong there
- [x] Stalls, the Kettle, the furnace, the bank counter, the candle altar, the mote wells, garden beds that were beds, and Fenn's furniture in place of the usual log, net, rope and pipe
- [x] tests/odd_ones_out.gd lists whatever floats, is buried, or sticks into something else. Buildings stand level, trees go down into the slope, and loose things do not stand inside fixed ones
- [x] The frozen village dug out as far as the eaves

## 4.1: compared with its example again
- [x] Goblins are Snibs now: the colour of heather, with ears that hang, in other people's curtains, basins and tea-cosies
- [x] Everyday creatures with one idea each (tools/menagerie.py): hens in jumpers, a rat with the cat's bell, moor cows, pincushion spiders, lampshade shades, a golem round a kitchen range, drakes with chimneys and bellows, crabs under sandcastles and cairns, skeletons in their nightshirts
- [x] The last names that were the usual ones: fish, stones, staffs, robes, herbs, traps, and the roads that spells take
- [x] Vows are wax seals, spells are paper charms and tickets, and quests have a candle each instead of three colours
- [x] Coasts with headlands, where there were straight edges
- [x] Seventeen shapes of fish, where there was one in seventeen colours
- [x] Ogres with napkins and stew-pots, bandits hung with purses, acolytes with nobody inside, a Tor giant with a nest
- [x] The first advice in the game is about the Hearth, and not about logs, fire and fish in that order
- [ ] Look again at: ores and bars, the guards, and the first ten minutes as somebody new plays them

## 5.0: friends
- [x] Rooms with a code, up to eight people, on a small service of their own (service/)
- [x] Friends walk, work, wave, sail and talk in your world, and cannot change anything in it
- [x] Doing things together: dungeons, giants, the raid and the Runaway Kettle (6.1)

## Ideas for next, not started
- [ ] Try it on a real phone, and watch somebody new play the first ten minutes
- [ ] More for the Thing's old shapes to do in the world, and a second story about the Keepers

## 5.1: somewhere to talk

A line for talking is always at the bottom left, in a room or not. On a phone, a tap on any box for typing no longer lands on the ground behind it as well. Mist, storms and blown sand are measured from the player and not from the lens, so they no longer swallow the town when the camera is drawn back, and mist is no longer twice as likely at night.

## 5.2: quicker, above all from far away

With the lens drawn right back the browser was asked to draw about 1,200 things for each picture, and is now asked for about 600. Nothing is drawn twice (the depth prepass is off), an animal is one mesh and not up to twenty, nothing is drawn past the end of the mist, whoever looks small is posed less often, and the belt and the compass are drawn in a few goes. A screen with more dots than its computer can paint gets a softer world and keeps sharp writing. `tests` has a suite for it, `quick`.

## 5.3: the full picture, and quicker

5.2 made the world blurry by itself when it was slow, and older versions put the ink and the grass away. That is gone: the game asks once, and Picture in the settings goes back and forth. Edges are smoothed in the ink sheet and not by drawing everything twice as fine, which more than halves the cost of a picture on a computer without much of a graphics chip. Everything that stands still in a chunk is one mesh (`World._decor`, `WorldObject.join` and `loosen`). The browser's engine asks for less (`tools/engine/fewer_calls.patch`). Speed, next to Picture, shows how quickly the game runs and on what.

Measuring: compare two versions while both are running, because the speed of the machine drifts, and make sure that neither of them is allowed to leave anything out.

## 6.0: one world

Friends used to see each other and nothing else. Now everybody in a room shares its creatures, trees, fires, weather and time of day (`scripts/core/company.gd`). Each creature is looked after by one person's game, the lowest number of those close by, and the others send in their blows. Damage to a person is worked out by their own game, with their own armour and vows. Everybody who had a hand in a kill runs it as their own. Creatures that a script makes, such as a boss's helpers, are lent to the others for as long as they last. Not shared yet: puzzles, doors and levers, races, and the rooms of the raid.

The room service has to be the version of 6.0 for this (`service/`): it passes rows of numbers and names along without knowing what they mean, so it should not need to change again. A game that finds the old service falls back to seeing and talking.

## 6.1: better together

- The Runaway Kettle (`scripts/content/runaway/`), an event for one to eight people, on five roads out of Hearthmoor.
- Packs can talk to the same pack in a friend's game: `Company.tell` and `Pack.heard`. The Unders share their doors with it, and there is one Big One for a whole room.
- Ground that is about to be hit is marked for everybody close by.
- Number Thirteen with friends. One game keeps the house and the others say what they have done. If the keeper goes, the lowest number left takes over and the room begins again.
- Sparring, pointing, a cart to a friend, and friends on the map.
- Something big can be reached from any side of it, even next to a fence.
- Small life (`scripts/world/life.gd`): umbrellas, lanterns, scarves, puddles, footprints, butterflies, fireflies and sparrows. All of it is one draw more, and the plainer picture leaves it out.

6.1.1: notices come out below Dolly's panel and not on top of it.

## 6.2: said properly, and more of its own

- Bags: everything that holds things says how many, and says so again when it is full (`Charms.holds`, `Game.no_room`).
- Words: `Count` says amounts the way people do ("3 wolves", "a pinch of salt"). `tools/spoken.py` makes what is written sound like talk, and is run by `tools/words.py`; whoever is meant to be stiff is listed in `tools/formal.txt`. `tools/item_texts.py` has the lines, numbers and colours of the everyday items, as the last step, so making the lists again does not undo them.
- Everybody has their own first name (a test keeps it that way). Two packs must never use one id for two things: the first one gets it and the other goes missing without a word. That had happened to the camel races, Tibb's kiln and the salt seller on the Long Shoal. `DB.clashes` has to be empty.
- The map: the Green, odd corners (`scripts/content/corners/`), and nobody starts out inside a tree (`MapData._step_aside`). Something put on the map where a headland would have been takes the headland away: check that the ground is the same as before.
- Its own numbers for the first trees, rocks, fish, spells and recipes. Levels only went down, so nobody lost anything. Dusksteel and nightsteel are still "cobalt" and "verdite" inside the game: use `DB.metal(id)` to show them.
- The Pegboard was the Exchange (`Exchange` in the code). Falling over: `Fallen`.

## 6.3: things to do that are its own

- **Coaxing** instead of trapping (`Hunter` in the code, models in `tools/packs/coax.py`): put out what an animal likes, sit down close by, and greet it when it comes.
- **Noticing**, the 25th skill (`scripts/content/notice/`). The first close look at anything teaches something (`Packs.looked`), small things turn up in the grass as you walk, 36 of them are things that somebody lost (a bit each in `Game.flags.curios`, so new ones go at the end), and Iris Peep plays I spy with the lines that things are examined with. A new skill needs a row in `DB.SKILLS`, `SKILL_COL`, `SKILL_ICON`, `SKILL_NAMES`, `SKILL_GROUPS`, `Knacks.ROWS`, `WAYS` in trades and in stair, `SAYS` in hearth, `HOW` and `unlocks` in windows, a mantle in `items_mastery.json` and two jingles.
- **Old Jack's Yard**: the six of you knit him a cardigan. Ids are the old ones (`jk_fire` is a frame, `jk_roots` a sheep, `jk_logs` and `jk_kindling` two of the wools), so that tasks and saves go on working.
- **Vows are promises** (`scripts/core/vows.gd`). Four kinds can be broken, which puts the vow out and costs a tenth of the candle. Three only hold while something is so. Wards cost nothing until they stop a blow, and then by how heavy it was: anything that a ward can stop has to go through `Vows.warded`.
- **The bank is a Left Luggage**, with porters. `bank_booth`, `bank_chest` and `Game.bank` are still called that inside the game. Models in `tools/packs/suitcases.py`.
- **Draughts are brewed over a fire** in one go. `DB._over_the_fire` makes those recipes from the old ones. The old half-made draughts can still be finished by hand, and nobody can make new ones.
- **Mote wells** run high in their own weather and at their own hour (`Wells`).
- Own numbers for the first monsters, gems and logs. Errands and grapnels at sea, a dinghy, a smack and a packet, Who's Who for the rankings, and quests that say how long they take in words.

## 6.4: how you fight, and with what

- **No more styles** (`scripts/core/moods.gd`). What is learned goes by the model of the weapon (`Moods.BRAWN`: how much of it is Brawn), by a lid on the arm, and by what misses you. `Game.combat_style` is now a mood, 0 to 3, and it stays the same when you change weapon. A new kind of weapon needs a row in `BRAWN` and in `CharModel.CARRY`.
- **Fitting your hand**: blows landed, by the model of the weapon, in `Game.flags.handy`.
- **Sets** (`scripts/core/sets.gd`, since 6.4.1): head, body and legs that match: metals, and since 6.4.2 hides and robes. A new set is one row in `Sets.ALL`. Always on. Nothing that you wear or carry may go by the time of day or the weather: 6.4.0 tried that, and it only meant carrying three sets of everything.
- **Kitchen things** (`tools/packs/kitchen.py`): ids and recipes are the old ones (`steel_sword` is a carver). `KITCHEN` in `tools/item_texts.py` says what each looks like. Kingsblade and a few others with a name of their own are still swords.
- Bows are a tick faster than their numbers say (`DB._ready`), which is what the old Quick style did.
- The hardest blow is no longer rounded down: which way it goes is luck (`Combat.lucky`), so every point counts.

## 6.5: six more things made its own

- **Captain Rhea's pages** (`scripts/core/field.gd`), instead of so many of something. `Game.slayer` is still where it is kept: `npc`, `left` (more to beat), `of`, `points`, and now `page` and `offer`. Whatever kills, answers, misses or drops has to tell `Field`. `Game.flags.studied` says how much is known about each creature, and Rhea's helm goes by that.
- **Spells** (`Combat.CASTS`): each element has its own speed, weight and what it leaves behind. A spell belongs to an element by its colour, and hedge spells to none. The two gilding spells are Muddles now (ids `low_alch`, `high_alch`), and Forge Breath is Kettle Breath (`superheat`).
- **Flourishes** wind up by landing blows (`Combat.WIND`), and never by waiting.
- **Pockets** (`scripts/core/pockets.gd`): deeper for as long as you stay. Nothing is given until the hand comes out.
- **Birdhouses** are let to five families each (`Grow.LETS`), who pay and leave a review.
- **Duchess** (`scripts/content/vale/hunts.gd`): a scrap calls her, and she leads the way. `DIG` is where she sits now. Hunts from older saves turn into following her.

## 6.6: quilts, the Long Cape, and trees that come down

- **Quilts** (`scripts/core/goals.gd`, `scripts/ui/quilt.gd`), instead of area tasks from easy to elite. The rows in `DB.DIARIES` are written as they were. The heaps in them only say how many more patches the next reward wants, and any patches will do. A quilt pays by itself. `Goals.claimed(place, heap)` still says whether somebody has a reward.
- **The Long Cape** (`scripts/core/cape.gd`), instead of a cape for each skill. `Game.flags.cape` is the skills in it, from the top down, and `Game.look.bands` is the same as letters, for friends. Each band is a part of its own in `char_person.glb`. Old capes turn into bands when a save is opened.
- **Felling and splitting** (`scripts/core/toil.gd`). `level` in `DB.TREES` and `DB.ROCKS` is where it stops being hard work, not a lock: every eight levels short of it halves what a blow does, and past twelve minutes there is no starting. `logs` and `lumps` are what is in one. Experience comes with every blow, and what was done stays done (`WorldObject.work`). If a friend finishes it first, you still get your share.

## 6.7: fishing, graves and staves

- **Fishing** (`scripts/core/reel.gd`). `Reel.fish` is what is on the line and `Reel.line` is how far in it is. The level in `DB.FISHING` is where a fish stops being hard work. `Reel.BIGGER` says who eats whom. A test keeps what each kind of fishing teaches near to what it always did.
- **Graves** (`scripts/core/graves.gd`). They aren't saved, and they go after five minutes. `Game.flags.names` and `names_xp` are the book, which is read out at an altar at home instead of putting bones on it.
- **Staves** (`Actions.spend_runes`, `Combat._motes_home`). `infinite` on a staff is the kind of mote that it wants back. `Npc.motes` remembers what has been thrown.
- **The ring** can be asked for now: `Stroke.ask(word, what to do if it's caught)`.

## 6.8: courses, things to grow into, and stalls

- **Courses** (`scripts/core/rounds.gd`, `scripts/world/ghost.gd`). `Game.flags.rounds` keeps the best time for each course, and where somebody was at every tick of it, in hundredths. The geyser steps and the Constitutional still go in order, because of the ground and because of the manners.
- **Growing into things** (`scripts/core/fit.gd`). `req` on something for fighting isn't a lock any more. `Fit.part` says how much of it works, and a test makes sure that it's never more than the best thing of somebody's own level. A set does nothing until all of it fits. Clothes that go with a trade are still locked.
- **The forge** (`Actions.slow`) takes longer for metal that's too hard, up to 25 levels, and makes things over into the next metal (recipes with `over`).
- **Stalls** (`scripts/core/swap.gd`, `Windows.open_swap`). `DB.STALLS` is as it was. What somebody leaves is sold after a while, and that is what brings something new.

## 6.9: garden beds and the house

- **Garden beds** (`scripts/core/farming.gd`, `Windows.open_bed`). `Game.patches[bed]` is {weeds, compost, rows}, and each of the three rows has its own seed and its own time. `FRIENDS` and `QUARRELS` say who gets on. Every crop can be bred from something easier, and a test sees to that. `Farming.bed(id)` turns a bed from an older save into three rows of the same.
- **The house** (`scripts/core/house.gd`, `scripts/ui/placing.gd`). `House.SPOTS` is only where a thing goes to begin with. `Game.house.at` is where it has been put, `House.fits` says why it can't go somewhere (everything has to stay within reach), and `World.move_object` moves it. `CORNERS` are things that belong together. Rooms are knocked through with planks and bricks, and only the front door costs coins.


## 6.10: going over it as somebody new

- **Wary** (`scripts/core/wary.gd`) says so, once for each kind of creature, when something that attacks on sight and is far above the player comes near enough to matter. `Wary.beyond` is the rule.
- **Gathering is worth moving on for.** A better tree teaches more than a lesser one from a few levels after somebody can cut it, and so does water with only one kind of fish in it: what is known from other places counts there (`Reel.pull`). A fish that is too strong teaches up to twice its share (`Reel.lesson`), so nobody learns less for having gone up a level. `worth_going` in the tests holds it there.
- **Fingers** (`Fingers._tell`): press and hold shows the menu and, next to it, whatever a mouse would be told by resting there. It asks `get_tooltip` and `_make_custom_tooltip`, so anything with a tooltip works on a phone without more code.
- **Sounds** for felling, splitting, the line, a big fish, a spade, furniture and the ghost come from `tools/make_moments.py`, which builds them out of recordings that are already in the game.
- **Quality** (`tools/quality.py`, `tests/quality.json`): see `docs/progress.md`.

## 6.11: raising a tree, and favours

- **Trees** (`scripts/content/trades/grow.gd`). A plot keeps {s, at, fast, name, met}. While it grows, a tree wants something three times (`AT`, `WANTS`), and `Grow.want` works out what from its name and when it was planted, so nothing has to be saved. Each want that is seen to is written into `met`, takes a bit off the time, and leaves a thing standing round the trunk (`tr_care_*`, placed by `Grow.dress` with `GIRTH`). `tr_lines` keeps the family, so the next one of the same kind in the same plot is "the Second". Grown fruit trees go on wanting things, and that ripens all of it at once.
- **Favours** (`scripts/core/favours.gd`). Whoever gave a quest that is finished can be asked once in a Hearth day: "Ask a favour" on their menu, `Favours.ask` in the talk, `Windows.open_favours` for the list. `WHAT` has a row for everybody, and the tests want one for every new quest. `Game.flags.favours` is {who: the day they were last asked}. The number of favours is still what `needs: {points}` counts.
- **Objects** only run a `_process` if they flicker or ripple. Godot turns it on by itself when a node is first ready, so it's turned off in `_ready`.

## 6.12: something to build for after level 80

- **Clock, gramophone and telescope** (levels 82, 88 and 94) are ordinary rows in `House.BUILDS` and `House.SPOTS`. `House.tune` is asked by `World.region_check` before the place's own music, `Windows.open_records` is the shelf, and `House.look_through` puts together what is going on. `lit=True` in the Blender library keeps the baked shadow off a face, which a clock needs.
- **Speed.** `World.about()` is the list of everybody near enough to be drawn, and is only made again when somebody wakes, sleeps, comes or goes (`Npc.awake` tells it). Use it in anything that runs every picture or every tick, and never go through `World.npcs` or `World.objects` there. `World._wake` only looks at whoever could come close before long. `World.tick(true)`, which only the running game uses, leaves the adventurers and the upkeep for the next pictures (`World.rest`). In a browser, in the square, with drawing left out: pictures that took over 16 ms went from 30 to 9 in forty seconds.

## 6.13: places that look lived in

- **Stiltwick** stands over the marsh (`fen/map.gd _stilts`): water all round and up into the middle, boards round the edge, an inlet with a punt, and a jetty where the fog begins. `MapData.firm` keeps the ground under it level however close the water is.
- **Water with a colour of its own.** `Plot.tint_water` had not been read by anything for a long time. `Ground.tints` makes it into a small picture for `water.gdshader`: the jungle's pool, the glass lake, the Laurels' river, the Counting House's black water and the marsh.
- **What floats, floats** (`MapData.FLOATS`): lilies and rowing boats had been on the bottom.
- **The Long Drop** falls (`falls.gdshader`, material "fall" in a model): black in the model is what falls and white is the foam.
- **Homes** (`scripts/world/homes.gd`) fits out every small house that has fewer than one thing to six tiles, from a list for its kind (home, marsh, desert, bank, trade, fish, witch, candles, runes, shop, yard). It never blocks a door, a window or anything that has to be reached, and always does the same house the same way. To furnish one by hand, put more in it, with `Plot.furnish`.
- **Backs to the wall** (`MapData.BACKS`): two dozen bookshelves, wardrobes and pictures had been facing it.
- `tests/run_tests.gd rooms()` checks all of that.

## 6.14: hazel

`trades/hazel.gd`: a dozen poles from one stool, which grows back in under twenty seconds, for the levels between an oak (12) and a willow (27). Two copses, west of Saltwhistle Docks and outside Tallowgate's wall (`Hazel.SPOTS`). Poles burn, make 40 arrow shafts each, weave into hurdles, and make the hazel rod, which does for a worm rod and a fly rod and brings fish in 15% faster (`Reel.WHIPPY`). To add an item to a pack, put it in `tools/packs/items_*.py` and in `data/items_*.json` by hand: running the script writes over names that were changed since.

## 6.15: levels 10 to 40

- **Swinging** (`Combat.swing`): the part of a blow that doesn't come from the weapon grows with how long the weapon takes to swing, and fades out by level 90. Before, that part was the same for a dagger and a greatsword, and at low levels it's most of the damage, so everything big was a mistake until about level 50. `probe_weap.gd` measures every kind of weapon at six levels. Magic stays ahead from bolts upwards, because bolts cost about 100,000 coins an hour.
- **Sleight from 9 to 32** had two farmers and nothing else. Clerks from the Moot take their lunch in Tallowgate (`tg_clerk`, level 20), there are four farmers, and villagers and farmers teach a little more. Retired knights carried strongboxes worth 5,200 each, which made them seven times better paid than anybody else: now they're the best paid, and that's all.
- **Measured and left alone:** laps (23,000 an hour at Fenn's, 42,000 on the Verge, 59,000 at the Laurels) and Coaxing (14,000 at the start to 170,000 at 71), except that the Laurels had one badger to three stoves and one hare in reach. `probe_laps.gd`, `probe_quick.gd` (pockets and stalls), `probe_coax.gd` and `probe_loot.gd` (what a kill is worth) do it again.
- **Nothing waits for drawing programs any more.** Godot builds five programs for every kind of surface as soon as it's loaded, and asks after each one, which makes the browser stop until it's done. The game uses one or two of the five. On top of that, a puff of dust or a spell threw its program away when it had faded, and built it again the next time: 76 of them in 45 seconds of play. `tools/engine/no_waiting.patch` changes four things: a program is built when something is first drawn with it; all of them are started before any is asked after; in the main picture, something that has never been seen may turn up a moment late, but nothing that has been seen may blink; and finished programs are kept. It also keeps what small meshes were made of until they've been read once, because reading them back from the graphics card stops a browser as well (1,800 times on the way to the title). `web/shell.html` leaves the picture up until everything has been built.
- **Measured** with `webstart.js` and `webwalk.js`, with `slowgl.js` imitating a computer that needs 150 ms for each program (SLOW=150): 91 programs and 13.5 seconds of standing still before the title became 33 and 2.2. While walking, 0.9 seconds of standing still each time became none.
- **Land, scenery and houses are laid in small steps** (`Ground.Piece`, `World._decor`, `Houses.steps`). One lump of work was up to 35 ms on a desktop computer and is now about 2. `probe_same.gd` showed that they come out the same, corner for corner; `probe_chunk.gd` says how long each step takes.
- **6.15.1: no more lumps while walking.** `walk.sh` (three long walks with everything running) and `instr.sh` (the same with a stopwatch round each part) say which script made the longest pictures long. The sounds and the compass went through every object in the world twice a second, and the arrows on a course did it for every picture: `World.of(id)` is an index by kind, and anything that is done often should ask there. People who are far off, and adventurers who have only just come into the picture, are dressed one after another (`World.soon`), and each piece of clothing is dyed once for each colour. Packs have their tick in the picture after everybody else's. The worst picture went from 23 to 40 ms down to about 16 on this machine, and one in a hundred is over 10.5 where it was 13.8.
- **6.15.2: over a player's shoulder.** `tour.sh LEVEL` takes pictures of what somebody of that level does, with everything on the screen; `P=probe_tour2` and `P=probe_wins` do the middle levels and the windows. Lines of chat have a soft shade behind them, "What next?" finishes its sentences, several announcements of one kind are one, rewards with commas in them are kept apart, a stall doesn't put out three of the same, and an empty Left Luggage says what it's for.

### 6.16: what each picture costs

- **The browser no longer waits for the graphics card at the end of every picture.** Godot asks for a WebGL picture that it hands over itself (`explicitSwapControl`). To do that, everything is drawn aside and copied across, and the copying starts by asking the card a question, which makes the page stop until the card has done all it had been given. It was 5 of the 19 ms that a picture took, and on a real computer it can be far more. `no_waiting.patch` turns it off, and asks for the stronger card where there are two.
- `webprof.sh` exports the game with an engine that has kept its function names (`engine/prof.sh`) and says what the browser is busy with, function by function.
- **The interface** drew everything again for every picture, and the health bars and speech looked through all 1,300 people in the world twice each time. The compass and the chat are only drawn when something in them has changed, and `World.about()` has who is near.
- **People and animals** (`CharModel`): the angles of every joint at every moment of a movement are worked out once for each stance (`_worked_out`), instead of being looked up by name. 18 microseconds became 4, and 14 became 8 for animals, with the same angles.
- **What's under the mouse**: `World.objects_along` only looks in the chunks that the line goes through. 300 microseconds became 80.
- **Roofs** are only looked at when somebody has moved.
- **Never call a static thing `changed`**, or anything else that every script has already (`resource_path`, `duplicate`, `call`...). Another script that asks for it gets the signal or the function of the script itself, the compiler thinks it's a number, and memory is spoiled: the game went down somewhere else altogether. The `text` suite checks for it.

### 6.16: over the shoulder at level 70

- **`Phrases`** has the words beside the mouse: "Draw motes from Thought well" and not "Craft rune Thought well". Anything new with an odd verb goes in `THINGS`, `PEOPLE` or `ONES`. The cards that a right-click opens have the name at the top, and use `Ui.deed`.
- **`StatusLine`** is the one place for a line about what's going on (arrears, Number Thirteen, the vault's clock, Old Jack): it hangs under the compass, any number of them under one another, and announcements come below (`Hud.hang`). They used to lie on top of the compass and the health bar.
- The picture on the name card is drawn for a third of a second (`Chathead.settle`), because one drawing could come too soon and leave it empty.
- "What next?" names the hardest dungeon that you're ready for, and not the easiest one you've missed.

### 6.17: rooms, floors and animals looked at one by one

- **Round rooms are round.** `Plot.disc(x, z, r, floor)` carries a round floor on under its wall (`MapData.discs`, drawn by `Ground.Piece._rim`), because the squares stop short of it. Put the wall round the circle at even steps, as `Map._walls` does for the Inverted Tower, and not on the squares outside the floor.
- **Pools in a laid floor** have stone sides and a kerb (`Ground.Piece._kerb`). A wooden floor ends in a beam. Pools in rock and sand keep their soft banks.
- **Carpets** have a dark hem and a line of thread (`Ground.Piece._carpet`), on every side that doesn't meet a wall. Nothing has to be placed for it: any `T.CARPET` or `T.BLUECARPET` gets it.
- **Paving outdoors** is filled in along its slants like the paths are, and a track that ends has no square corners (`_round_off`).
- **The top of the lighthouse** looks out over its island, the sea and the sky (`World._outlook`, the `lamp` climate).
- **The heron, newt, moths, monkey, crocodile and mammoth** were made again in `menagerie.py`: they were older than the rest, and made of boxes. The heron has a float of its own, the moths kept the buttons, the monkey has the expedition's helmet and the crocodile is a log. Legs made by `build_beasts.legs` have shoulders now, and `bend` and `ease` in `blender_lib.py` make a smooth curve out of a few points (horns, tusks, tails).
- `rooms_pic.sh`, `lands2.sh` and `close.sh` in the toolbox take pictures of named rooms, of every named place above ground, and of any animal from three sides.
- **Statues are made of people.** `tools/statues.py` takes the parts that everybody in the game is dressed in, puts them in a pose and makes one still thing of one colour (`figure`), or does the same with an animal (`animal`). The glass people of the Glassmoor, the six in the Laurels, the two children in the ice and the scarecrow come from it. There are three glass people (`glass_statue_man`, `_2`, `_3`), and `Map._person` picks by the tile, as what's said about them does.

### 6.19: upstairs

- **`Homes` furnishes upper floors** as well (`_upstairs`, with the sets `loft`, `sands_loft` and `study`), up to 130 tiles, by the same rules as downstairs. The way in is wherever somebody can step off the stairs. Bigger floors, and the halls that people fight in, are done by hand, with everything against the walls.
- **Rugs upstairs were under the floor.** An upper floor is drawn 3 cm above the top of the walls below, and what stood on it wasn't. `World._building` lifts both now.
- **Nobody sits with their back to the table**: `MapData._turn_chairs` turns whatever chair faces the wrong way, and the `reach` suite checks.
- **Beds** have quilts, four of them (`bed`, `bed_b`, `bed_c`, `bed_d`), dealt out in turn by `MapData._sort_decor`. Everything else still says `bed`.
- **The goose, the parade ant, the glass beetle and the glass viper** were made again in `menagerie.py`. `insect_legs` makes six jointed legs.
- **Room in models**: `Mesh.share` gives corners where faces meet smoothly one shadow between them, and `jit = 0` one colour, so that they're stored once. It halves whatever is made of balls and tubes, and looks the same.
- **Tried and left alone**: an engine built for speed instead of size (`optimize=speed`) is 10 MB bigger and no faster in the browser. Godot reads every script twice when it starts, once for whoever refers to it and once for itself. That could be changed in the engine for about a tenth of the start, but it isn't worth the risk.

### 6.20: nothing burns by bad luck alone

- **Food that starts to catch can be saved**, and so can iron with dirt in it (`Actions.produce`). Whether something is going to go wrong is settled when it's begun (`_goes_wrong`), a ring opens round it with a word of its own ("It's catching!", "Skim it!"), and whoever catches the ring loses nothing. Whoever isn't looking loses about 4 in 10 at the lowest level for that food, instead of 5 in 10, and none at the highest. With the rings turned off in the settings, less goes wrong.
- **The snibs' toll** (`content/north/toll.gd`), beside the north road and not across it. Four toll snibs of level 6, who don't start fights, for everybody between the cows at 3 and the spiders at 9: until now the only snibs near town stood next to a shaman of 17 or a wolf of 26. It costs a coin, once a day of the game's, and the change is four coins. The first four tolls each buy one slab of a road.
- **Small additions no longer shuffle the world.** Everything that's scattered used to draw on one run of luck, so a new patch of dirt near town put a boulder where the ogres stand. `Pack.build_last` is for small things in places that are already there: it runs after everything has been scattered, and `MapData.build` gives the luck back. The heather has luck of its own for each square.

### 6.21: everybody shows, or the page says why not

- **Before the browser version starts, the page tries what people are made with** (`window.hearthmoorBones` in `web/shell.html`). The bones go to the graphics card as a picture (`glTexSubImage2D`), and the card writes the bent body down for later (transform feedback). Nothing else in the game does either, so where one of them fails everybody is invisible and the town looks fine. If only the first fails, the whole picture is sent instead, which is Godot's own way. If the second fails, the page says so and gives the address to paste into another browser.
- **`?check`** after the address shows what a browser can do, for somebody to send a picture of.
- **Nothing is left out of the picture** once the loading picture is gone (6.20.1): the engine is told that everything is ready, and waits for whatever isn't.
- `bones.js`, `badgl.js`, `sizes.js` and `clock.js` in the toolbox imitate browsers that go wrong in one way each, and `wk.py` runs the game in WebKit, which is what Safari and iPhones use (`apt-get install webkit2gtk-driver`).
- **Everything that people build for their own houses was designed again**, one piece at a time and to its name (`tools/packs/furniture.py`): a crude chair has a folded bit of paper under one foot, a straw bed leaks straw, a moonwood throne has a moon on it. The anvil, the range, the spinning wheel, the shop counter, the drawers, the cupboard, the bookshelf and the bench are the same ones that stand all over the world, so those changed as well. The altars have candles and the sign of the Hearth, where there used to be a cross.
- That file has the tools for it: `slab` (a board with its edges taken off), `turned` (a leg from a lathe), `panel` (a door), `cushion`, `cover` (bedclothes), `sheet` (cloth, with a back), `book` and `row`, `stone`, `candle`, `flower`. Thin things such as streams of water become nothing but outline in the game, because everything gets one: make a sheet of them.
- `build_props.py icons` makes the icons for the building window from the models. Do it after changing one that starts with `f_`.

### 6.22: what people walk past

- **Barrels, crates, sacks, lamps, fences, signposts, wells, carts, desks, shelves, hangings and gravestones** were designed again (`tools/packs/street.py`, with the tools from `furniture.py`). Gravestones have a candle where there was a cross.
- **No two in a row**: `MapData.MAKES` says of which things there's more than one make (beds, pictures, hangings, gravestones, bookshelves, rugs), and `_sort_decor` deals them out. Everything else still calls them by the plain name. Rugs go by the house, so that two in one room match.
- Hangings and banners are the same on both sides (`both` in `street.py`), because some are hung with their backs to the room.
- **`tools/squeeze.py`** packs the imported models again before every build (the release script runs it). Godot does it in pieces of 4 KB. As one piece they take a sixth less room, and they're the same to the last bit: 5 MB off every download, and off what the browser has to fetch.

### 6.23: the things people work at

- `tools/packs/workrooms.py`: loom, sawmill, workbench, piano, armchair, wall shelf, umbrella pot, hat stand, candle stand, torch, pillar and hedge, designed again. The piano that has plants in it is `j_piano`, and only the jungle has it. Gorse (`moor.py`) is made of leaves now.
- **The Quiet Hall** has walls of split logs (`log_wall`). It had a ring of pillars with the dark showing between them. `Plot.cave_walls` turns `log_wall` by quarters, because it's square.
- **Ore rocks** (`tools/ores.py`, all 22): each is cut out of a block by planes and has its edges worn (`stone`), the ore runs through it as a seam that swells and pinches out (`seam`), and comes out as nuggets, crystals, cubes, shards or fossils. A rock that's been split is in two halves.
- **No two packs may make the same model.** `build_props.py` stops and says so. A new wall was called `hall_wall`, which Number Thirteen already had, and it took that one's place. No test noticed. `placediff.py` did.

### 6.24: the first two hours, and things that stand about

- **Nest boxes** (`hen_house`, `vale.gd` `_nest`): three eggs, and then half a minute's peace. Hens still drop an egg one time in four.
- **Adventurers' manners** (`adventurer.gd`): `_wanted` is whatever the player has set out for. They let go of it, and leave half of a camp when the player is about.
- **`Wary.sore`** tells somebody who is badly hurt what to click, six times in a game and never more.
- **`Actions._article`** says what was made: some of it if it can't be counted, and without the word for what has just been done to it ("You cook a crab").
- `tools/packs/yards.py`: boat, luggage, doors, mill, troughs, postboxes, jars, birdhouses, shrines, mine carts and ore heaps, designed again.
- `tools/packs/rocks.py`: cave walls, boulders, basalt, sea stacks, ice, cairns and the mote doors, hewn with `ores.stone`.
- **Shores.** `Ground._shoal` draws the tiles that the waterline runs through three times finer, with the heights curved (Catmull-Rom), so a coast is a curve. It takes no longer to build. Water in caves has a bed now (`_deep`), and the floor doesn't stop in points. In `water.gdshader` shallow water is pale and clear, with torn lines of foam that run up to the land; it was solid white wherever it was shallow. The extra work is only done near land.
- `tools/packs/yonder.py`: stairs, stumps, ruins, cold camps, lamps, the snibs' stall, desert things, Grumbold's table and the card table.
- **Dolly's roads** (`runaway/rows.gd`) go round fences. Four of the five went through some. `probe_dolly.gd` in the toolbox finds a way that's three tiles wide wherever it can be.
- `tools/packs/zenith.py`: the lighthouse, both thrones, the stone kings (people, like the other statues), the crypt door, columns, cactus, anchor, flotsam, ladder, washing line, barricade and the cold mine cart.

## 6.25: nobody gets stuck
A robot walked the first quests from start to finish the way a new player would, and what it tripped over was put right.
- What you click while your hands are full (netting, climbing, stealing) is remembered and done afterwards (`Player._next`). Before, it was thrown away. Forgotten after 12 ticks, or if it's more than 40 paces off by then.
- `givers` suite: everybody whose quest is started by talking offers it in the first conversation. Orla Tench and Martha Rule didn't.
- "Down and Out" asks for Renown 25: it ends with three level 41 brothers. It used to ask for 15.
- The Low Road: no crabs where you wait for the tide, wet feet turn you round instead of hurting, and the bell says how long it's dry for.
- Red Nan says how handy you ought to be (about 40), and you can change your mind. The first cutthroat beaten for Colm has a hood.
- Every quest's fight was tried at the level it asks for, eight times each: Nan was the only one that couldn't be won.
- `tools/packs/oddments.py` (28 things) and `tools/packs/glassware.py` (33: the whole Glassmoor).

## 6.26: wrecks, treetops, desks
- `tools/packs/wrecks.py`: six different ships, ribs and all, instead of one boat in six colours. `tools/packs/treetops.py`: the jungle's course, roots, lilies, the other towns' hearthstones, salt pans, steam gate. `tools/packs/trappings.py`: desk, podium, number machine, notice boards, chests, target, crane, gong, washing, hammock, gates, heaps.
- The build packs the sounds tighter (`repack.py` in the toolbox): the same samples, each one played back and compared, 1.4 MB less in every download. The files in the project stay as they are.

## 6.27: from level 30 up, and grass
The robot went on with the quests from level 30 to the last one, this time with a character who has only what each one asks for (`least.sh` in the toolbox).
- **What quests ask for** was too low in eleven places: you could start and then not finish. The start says now what the end needs. The last one (`settle`) asks for Renown 90 and Vows 60, and was won six times out of six with that.
- **The way to Brother Lorn**: the wolf and the drake stood on the only road. They stand beside it.
- **Fingers.** `Fingers.words` turns "Click the..." into "Tap the..." for whoever plays with fingers, in every message and window. `Settings.thumbs` knows a small touch screen before it's been touched: making a character has eight big buttons there, and the settings page says what fingers can do. `phone3.js` in the toolbox plays the browser version on a pretend phone.
- **Grass has no ink on it.** It used to guess that the ground behind it was flat, so on every slope and bank, and wherever somebody had trodden, it came out in black scratches. `Ground.lie` is a small picture of how high the land is, and `land.gdshaderinc` finds the ground (or the water) behind a blade with it.
- **Small plants** (`m.soft()` when a model is finished, `tuft.gdshader`): heather, ferns, flowers, dry leaves and scrub sway with the grass and have no ink round them either.
- `nature.py`: ferns, dry leaves, twigs, shells and willows made again. `moor.py`: heather. `tools/packs/wayside.py`: the bazaar's tents, copper pipes, the charcoal clamp, the anglers' board, a float, bones and rubble.

## 6.28: things that look like themselves
A potato, an onion, a cabbage, a strawberry and an apple were one shape in five colours. So were 39 kinds of seed, 36 letters and all the herbs, and every crop grew as the same green cones.
- **`tools/greens.py`** draws whatever grows in a garden bed, half grown and ready, and what's picked from it. `tools/packs/crops.py` puts the plants in the beds (`crop_<name>_1` and `_2`, looked up by `WorldObject.plant`) and the pickings in the bag. A new crop needs a line in `PLANTS`, or the test in `skills` fails.
- **`tools/packs/belongings.py`**: about 230 things in the bag with a shape of their own. `items(F, g)` adds shapes under `"=" + id`, and `build_items.py` takes that before the kind in the data. To make only some of them: `build_items.py 0/1 potato,onion`. These share corners (`m.share`), which halves their size.
- **Pets** have portraits. `tests/portraits.gd` (`godot --path . -- --portraits folder`) photographs the living ones, and `tools/portraits.py folder` draws the ink round them. Put down, they're all in the same basket (`pet_basket`).
- **Every tree stands on roots** (`nature.rooted`), and willows have leaves of their own (`27_willow.png`).
- `tools/packs/yard_fires.py`: charcoal kilns of real turf, the potters' kiln, mushrooms.
- **Fingers**: a flick on a list runs on, and a finger can drag a scroll bar. `HANDS=fingers` makes `click_tests.gd` do everything with fingers on a screen the shape of a phone's (`hands.sh` in the toolbox), and it's part of the full run.
- The downloads are zipped with 7-Zip, which makes ordinary zips that are 0.7 MB smaller.
- **Faces in the same place.** 244 models had two faces lying in exactly the same place, which shimmer as the camera moves. `Mesh._apart` in `blender_lib.py` moves the smaller one out by 1.5 mm when a model is made, and keeps the order of layers that already lie over each other. `flicker.py assets/models` in the toolbox lists what's left: a dozen small ones, and the creatures, which are made with bones and haven't been done.

## 6.29: a controller
Asked for by the owner: better controls for a Steam Deck. There were none for a controller at all, and the smaller engine couldn't read one.
- **`tools/engine/build.sh`** keeps SDL for Windows and Linux: it's what reads controllers there. A browser does that by itself, so the web engine stays without. It costs 0.6 MB in Linux and 0.8 MB in Windows before zipping.
- **`Pad`** (`scripts/ui/pad.gd`) is on from the first button or push of a stick, and off again as soon as a mouse moves or a finger lands, so a Deck's trackpad and screen go on working. `Pad.where()` says what has the buttons just now: the letters, a menu, the title, a talk, something to steer, a scene, something to put down, a small game, a window, the pages, or the world.
- **Walking** with a stick goes along a line (`Pad.steps`): a small search of six steps that goes round a tree and comes back to the line. A first push brings the next tick forward, three seconds apart at the most, so that you're off at once.
- **What A does** is whatever has the ring round it: the closest thing in front of you, or whatever L1 and R1 have picked. What can be done to it comes from `main.menu_of`, which a mouse uses as well.
- **In windows** the stick goes from one thing to the next. `Pad.spots` finds everything that can be pressed: buttons, slots, boxes and sliders by themselves. Whatever draws its own parts (the Exchange list, the quilts, the mirrors, the pipes, the menu) has a `spots()` that says where they are. **Anything new that draws its own clickable parts needs one too.** A pretend mouse stands on whatever is framed, so cards and hovering work as they do for a mouse.
- **`PadKeys`** is a keyboard to go over with the stick, for every box that's typed into.
- **`PadView`** draws the ring, the frame and the button hints. *Button hints* in the settings puts the hints away. The pages are hidden until Y, because the screen is small.
- **`Fingers.way(mouse, finger, pad)`** says a thing three ways. `Fingers.words` turns "Click the..." into "Press A on the...".
- **A Steam Deck** (`Settings.deck`) starts with the whole screen and 125% writing. So does anybody with a small screen who picks up a controller.
- **Checks.** The suite `pad` goes through every page and window and makes sure that the cross gets to every single thing in it. `click_tests.gd` has `pad`, `padbag`, `padwindows`, `padfight` and `padsea`, played with real stick and button events at 1280x800 (`padtest.sh` in the toolbox). It has never been tried on a real Deck or with a real controller.
