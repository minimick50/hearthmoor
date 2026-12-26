# Progress

What is being worked on, so that a session that stops half way can be picked up by the next one. `docs/plan.md` says how things are built. This says where they have got to.

## State

**working** · 26 December, asked for by the owner: controls for a Steam Deck (6.29.0). 6.28.0 is out and untouched. Written: `scripts/ui/pad.gd`, `pad_keys.gd`, `pad_view.gd`, the parts `pad`, `padwindows` and `padfight` of `click_tests.gd` (`padtest.sh`). `tools/engine/build.sh` keeps SDL for Windows and Linux, because without it they can't read a controller: both have to be built again before a release. Next: every window by pad, pictures, all the tests, release.

(While something is being worked on, this says **working**, what on, what is already committed, and the next step.)

## Quality comes first

This is not up for trading against anything: not size, not speed, not time, not a usage limit that is about to run out. The game must look, sound and play at least as well after every session as it did at 6.9.0 (commit 68784033). A person stays a person.

- **Nothing loses detail.** `python3 tools/quality.py` has the figures for every model, picture and sound, and for how the game is drawn. `release.sh` and `push.sh` stop if anything has gone down. New things go in with `record`. `redone` is only for something redesigned on purpose, after looking at the old one and the new one side by side, and only if the new one is at least as good.
- **Everything gets looked at before every release.** `lookbook.sh look_new` takes a picture of every person, creature, thing and place, and `lookdiff.py look690 look_new` puts whatever has changed beside how it was. `placediff.py` says which places differ most. Open every one of those pictures. (Trees and fires always show up, because they move, and so do creatures.) If `look690` has gone, check 68784033 out in another folder and run `PROJ=that/folder lookbook.sh look690`.
- **Look at the finished builds too**, in the pictures that `verify.sh` and `win/go.sh` take, not only at the game in the editor.
- **New things match the best of what is there**, not the plainest. Half-finished things stay on `next`.
- **If in doubt, don't publish.** The version that is up is a good one.

## Every session

1. **Look at the last one first.** Read the state above. `git status`, `git log origin/next -5`, and whether `main` and the live page are the same version. If the state says *working*, or something is uncommitted, that session was cut off: run `ck.sh` on what it touched, mend what is broken, and finish that before anything new.
2. **If the workshop has gone** (no work folder, no `godot`), fetch the `toolbox` branch and run its `setup.sh`. Its README lists the scripts.
3. **Set the state to working**, commit it and push it to `next`.
4. **Choose what needs it most.** Take the top of the list below, or something worse that has turned up. One thing at a time, small enough to finish.
5. **For each thing:** make it, look at it in a picture, write a check for it, run the suites that it touches, commit, push to `next`, tick it off here. Nothing stays uncommitted for long.
6. **Publish** when there is something worth having: bump the version, `full.sh`, mouse tests, two games in a room, the picture check under *Quality comes first*, `release.sh`, `verify.sh`, `win/go.sh`, `push.sh`, and compare the live page with the build. Only what has passed goes to `main`. Leave time for it.
7. **Space.** There is no limit on how big the game may be, and nothing good gets left out or cut down to save room. Just don't waste any: no dead files, no copies, nothing stored bigger than it needs to be for how it looks and sounds. GitHub refuses any single file over 100 MB, so if a download gets that far, put it up another way.
8. **Finish:** state back to finished, what is next, push.

## Rules that have been settled

- Nothing worn or carried goes by the time of day or the weather, and nobody should ever need several sets of anything.
- Simple and fun beats clever. Keep the quests, the people, the jokes, the places and the names.
- It must not turn back into a copy of the game that it was modelled on.
- The picture in the browser is not made plainer to make it faster. Speed has to come from somewhere else.
- `main` and the published game always work.
- No names, addresses or keys of real people anywhere in here.

## What needs it most

Worst first. Tick things off, and add what turns up.

- [x] **Play it from the start as somebody new.** Done in session 1 (`probe_new.gd` in the toolbox does it: `new.sh "1 hearth,supper"`). Levels 15 and 40 were looked at in pictures in session 2 (`tour.sh`).
- [x] **Every line of help and speech** against how things work now. Searched by subject in session 1, and a dozen were put right.
- [x] **Money and experience after so much change.** Recipes, swapping, seeds, trees, rocks and fish in session 1. Fighting, pockets, laps and Coaxing in session 2 (`probe_weap.gd`, `probe_quick.gd`, `probe_laps.gd`, `probe_coax.gd`). Garden beds were only looked over on paper.
- [x] **The new windows on a small screen and with fingers.** Session 1.
- [x] **Sounds for new things.** Session 1. Nobody has listened to them yet, only looked at them.
- [x] **Faults that only show over time.** Session 1: 48 full saves from eight old versions open and play on (`oldsave.sh`, `probe_old.gd`), 37 hours of play in three games with nothing piling up (`probe_soak.gd`), and two games in one room for five minutes, round ten lands, in step throughout (`pairlong.sh`). Do it again after big changes.
- [x] **Timber and fruit plots.** A tree is raised now. Session 1.
- [x] **The quest list.** A favour is something that a person really owes. Session 1.
- [x] **Look at every town and land again**, by day and by night. Session 1, with `lands.sh`, `ats.sh` and `ups.sh` in the toolbox: Stiltwick, the waterfall, coloured water, four floors by hand and thirty houses by `homes.gd`. The big halls (`Homes.BIG`) came after, in 6.14.
- [x] **Middle levels.** Measured in session 1: there's always a quest ready from 12 to 80, and nothing goes more than a few levels without something new, except Woodcraft from 12 to 27 (hazel, at 18, fills that) and Footwork from 60 to 75. Building had nothing after 80, and does now.
- [ ] **People invisible in the Claude app's browser.** Session 5 found what it looks like (`bones.js nosub` and `nofeed` in the toolbox give the same picture) and made the page try it out first. Not known: which of the two steps fails there. `https://minimick50.github.io/hearthmoor/?check` says, so if the player sends what it shows, go on from there. If it says "yes" and they're still invisible, put Godot's own way of sending the bones back (`fewer_calls.patch`).
- [x] **The furniture next to the new beds.** Session 5: all of it, `tools/packs/furniture.py`.
- [x] **The rest of a new player's first two hours.** Session 6. The robot (`probe_new.gd`) played the first five quests on foot. Eggs came only from killing hens, one time in four: there are nest boxes in the pen now. Adventurers took the snibs that you were walking up to: they give way now, and leave half the camp. A shaman stood among the beginners' snibs: the strong ones are at the back. Nobody told a hurt beginner to eat: now it's said. The road to every easy quest is safe at level 8 (`probe_roads.gd`), and from level 4 to 20 there's always something fair to fight (`probe_ladder.gd`).
- [x] **Quests from level 30 up.** Session 7. `least.sh` in the toolbox plays every pack with somebody who has only what each quest asks for. Eleven quests asked for too little, and two animals stood on the only road to Brother Lorn.
- [x] **On a phone.** Session 7. Every click test can be done with fingers on a screen the shape of a phone's (`hands.sh` in the toolbox, part of `full.sh`), and all of them pass. Nobody has held a real phone yet.
- [ ] **Things in the bag that still share a shape.** Session 7 gave 230 of them their own (`belongings.py`). Left, worst first: staves (16, all a stick with a ball), amulets with a stone, bones, robes and hats for mages, planks and logs, raw and cooked meat of birds, stews. Armour sets may share a shape, that's how you know a set. `icons.py out.jpg id,id` in the toolbox puts pictures side by side.
- [ ] **Creatures whose faces lie in the same place** and shimmer (`flicker.py assets/models` lists them: auditor, crawler, golem, jack_0 to 5, winifred, spiders, snapper and more). `Mesh._apart` cures it for things, and is left out for whatever has bones. Try it on them, not on `person` (its parts lie over each other on purpose), and compare every one.
- [ ] **Things that still look plain**: nearly done (`plain.py` in the toolbox). Left: plant_label, my_satchel, some life_ things.
- [ ] **Leaves close up.** The ink draws round every gap in a tree's leaves, which is a lot of black when the lens is right beside one. Willows have leaves of their own since 6.28 and are better for it. At the usual distance it looks fine.
- [ ] **The Windows download** is 103.0 MB in 6.28.0, and GitHub takes no file over 104.8. **Do something about it before anything that adds much.** Models, sounds and the zip are packed as tight as they go (`squeeze.py`, `repack.py`, 7-Zip). 40 MB is music, 28 is models, 11 is the engine. Never make anything look or sound worse for it. What's left: look for things in the pack that nobody uses, two parts instead of one, or GitHub's releases page (files of up to 2 GB, but a new address, so ask the player first).
- [x] **Speed.** Sessions 1 to 4 took a picture in the browser from about 27 ms to 12 (`webprof.sh`, `webprofstart.js`, `webstart.js`, `webwalk.js`, `slowgl.js`, `walk.sh`, `stand.sh` and `instr.sh` in the toolbox measure it). What's left is Godot itself: `docs/plan.md`, 6.19, says what was tried.
- [x] **Rooms with little in them.** Session 4: `Homes._upstairs`, and the Tallyman's halls and Miss Finch's rooms by hand.
- [x] **Animals that are fine but plain.** Session 4.
- [x] **Things that nobody would find.** Session 2: `mentions.py` and `about.py` look for whatever can be used in the world and is never spoken of. Everything has somebody, a quest, a quilt or the guide pointing at it.

## Log

Newest first: the session, what was done, what was published.

- **Session 7, later. 6.28.0.** Every crop grows as itself (they were all the same green cones), and what's picked from it looks like it. 230 things in the bag have a shape of their own, and pets have portraits of the real animal. Every tree stands on roots, and willows have willow leaves. 200 models had faces in the same place that shimmered. The whole game can be played with fingers, and is tested that way.
- **Session 7, 26 December. 6.27.0.** The quests from level 30 to the last, played with somebody who has only what each one asks for: eleven asked for too little, and the road to Brother Lorn was blocked by a wolf and a drake. The game speaks to fingers as well as to a mouse. Grass no longer comes out in black scratches on slopes and underfoot. Heather, ferns, flowers, willows, the bazaar's tents, copper pipes and more were made again.
- **Session 6, last part, 26 December. 6.26.0.** Six different wrecks instead of one boat in six colours, the treetop course, the other towns' hearthstones, desks, chests, boards, targets, gongs, gates and heaps designed again. The build now packs the sounds tighter without changing a sample.
- **Session 6 again, 26 December. 6.25.0.** A robot walked the first dozen quests from the first word to the last. Put right: clicks were lost while your hands were full; Orla and Martha kept their quests back until you'd talked to them twice (a test now checks every giver); Down and Out sent you to three level 41 brothers at 15; crabs bit you where you wait for the Low Road's tide; nobody said how strong Red Nan is. Every quest's fight was tried at its own level. The whole Glassmoor and about thirty other plain things were designed again.
- **Session 6, 26 December. 6.24.0.** A robot played a new player's first two hours, and what it fell over was put right: nest boxes for eggs, adventurers who leave your fights to you, the strong snibs at the back of the camp, and a word when you're badly hurt. Shores are curves, with waves that run up them. Cave walls, boulders, ice, and about eighty more things that stand about were designed again, from postboxes to the lighthouse. Dolly doesn't roll through fences any more: four of her five roads did.
- **Session 5, last. 6.23.0.** All 22 ore rocks, the loom, sawmill, workbench, piano, armchair, torches, pillars, hedges and gorse designed again. The Quiet Hall has walls. Models are packed tighter (`tools/squeeze.py`), so every download is 4 to 5 MB smaller than it would have been. Two packs can no longer make the same model by accident.
- **Session 5, later. 6.22.0.** Barrels, crates, sacks, lamps, fences, wells, carts, desks, shelves, hangings and gravestones designed again. Six pictures, five rugs, four bookshelves and four gravestones are dealt out in turn, where there used to be one of each.
- **Session 5, 26 December. 6.21.0.** Where a browser can't do one of the two steps that people are drawn with, everybody is invisible and the town looks fine: that's exactly what the player saw. The page tries both before it starts, goes round the first by itself, and says so if it's the second. Everything that can be built for a house was designed again, and with it the anvils, ranges, wheels, counters and benches of the world. (One walk in the browser version noted an error in the console and eight more didn't. `webwalk.js` prints what it says now.)
- **26 December, just after midnight. 6.20.1.** The player wrote that everyone in the game was invisible. It was in the browser that's built into the Claude app; in Chrome it worked. One fault of that kind was found and put right: the engine leaves out whatever the graphics card is still getting ready, and in a browser that never says it's ready, the sky and a hundred other things never came. Now that's only allowed under the loading picture (`web/shell.html`; `badgl.js` in the toolbox imitates such browsers). It isn't known whether that was what hid the people.
- **Session 4, later. 6.20.0.** Food that catches on the fire can be saved, and so can iron with dirt in it (seven of a new player's first eight fish used to burn). The snibs have a toll beside the north road, for fighters between level 3 and 9, who had nobody safe to fight. Small additions no longer shuffle every bush and boulder in the world (`Pack.build_last`).
- **Session 4, 25 December. 6.19.0.** The upper floors of inns and houses are furnished, and eight rugs that had been under the floor since they were laid can be seen. Beds have quilts, chairs and tables were made again, and 25 chairs that had their backs to the table were turned round. The goose, the parade ant, the glass beetle and the glass viper were made again. The start in the browser is a quarter of a second shorter; two bigger ideas for it were tried and left (`docs/plan.md`, 6.19).
- **Session 3, 25 December. 6.18.0.** All 1,063 things and 541 people and animals were looked at. The statues were the weakest: they're made of the game's own people now, and so are the glass travellers, the two children in the ice and the scarecrow (`tools/statues.py`). The training dummies were made again.
- **Session 3, 25 December. 6.17.0.** Every named place was looked at, and what was weakest was put right: round rooms are round, pools have kerbs, carpets have borders, paving has smooth edges, and the lighthouse looks out over the sea. Six animals that were older than the rest were made again, and everything on four legs has shoulders. Level 97, the bosses and the boat were gone over: fights are timed once, and tall monsters talk under the compass.
- **Session 3, 25 December. 6.16.0.** The browser no longer waits for the graphics card at the end of every picture, and people, animals, the interface, the roofs and the mouse take a fraction of what they did: a picture went from about 22 ms of the browser's time to 13. Looked over the shoulder at level 70 and on a small screen: what a click will do is said as a sentence, one place for the lines under the compass (they covered the health bar), a name card that always has a face, blows side by side, and dungeons suggested by level.
- **Session 2, 25 December. 6.15.2.** Looked over the shoulder of players at levels 15 and 40 (`tour.sh`). Chat can be read over anything, "What next?" finishes its sentences, several announcements of a kind are one, and the bank is tidier and says what it's for when it's empty.
- **Session 2, 25 December. 6.15.1.** No more lumps while walking: objects are looked up by kind instead of going through all of them for every sound and compass mark, people are dressed one after another, and packs have their turn in a picture of their own. The browser's worst picture in a minute of walking went from up to 900 ms to 45 on the same test.
- **Session 2, 25 December. 6.15.0.** The browser version no longer stops to build drawing programs: 33 instead of 91 before the title, none waited for while playing. Land and houses are laid in small steps. Big weapons are worth carrying from level 10, clerks to pick the pockets of at 20, retired knights no longer carry strongboxes, and the Laurels' badgers have company. Losing to the Tallyman with a found potion no longer goes wrong.
- **Session 1, 25 December. 6.14.0.** Hazel, at Woodcraft 18: poles that grow back in seconds, hurdles, and a hazel rod that fishes for two. The big halls are furnished.
- **Session 1, 25 December. 6.13.0.** Stiltwick stands over the marsh, water has its own colour in every land, the jungle has a real waterfall, lilies and boats float, furniture no longer faces the wall, and every bare house is furnished.
- **Session 1, 25 December. 6.12.0.** A clock, a gramophone and a telescope to build at levels 82, 88 and 94, and a corner for them. The scripts do less than half of what they did for every picture and tick.
- **Session 1, 25 December. 6.11.0.** Trees are raised instead of planted and left: they have names and families, and want things. Favours: everybody who has been helped can be asked for something once a day (57 people). Objects stopped running a routine every frame that only fires and ripples need (524 of them down to 13).
- **Session 1, 25 December. 6.10.0.** Played as somebody new. A warning before things that are far too strong, because the nearest trees led past level 24 bandits. A dozen lines of speech that described old ways. Elder, kingswood and great laurel now teach more than yew, and faraway fish more than the docks. Press and hold on a phone shows what a mouse would be told. The roof opens while furniture is being put down. Ten new sounds. The quality checks.
