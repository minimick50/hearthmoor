# Building on from version 0.2

Read this first. Tick things off here as they are finished, so the next work period knows where to start.

## How to work

0. Each release adds about 130 MB to the repository, because of the three zips in `play/`. Finish several pieces before each release. Option names that the game uses itself (Attack, Cast, Use, Talk-to) cannot be used for something else on an object.

1. If the tools are missing: Godot 4.8-stable and its export templates come from the godotengine/godot releases on GitHub. Blender is the Python module `bpy` 5.3.1 with numpy and Pillow, in a virtual environment.
2. Work on the branch `next`. Commit and push after every finished piece, so nothing is lost if the work stops suddenly.
3. When a piece is finished and every test passes, merge it into `main`, rebuild the three zips in `play/`, and put the new browser build on `gh-pages`. Never leave `main` or the playable versions broken.
4. Old saves must keep loading.
5. All names and writing must be original. Do not copy text from RuneScape.
6. `helpers/` holds the scripts used for tests, pictures and builds. Change the folder at the top of each one first.

## Order

- [x] **Look.** Shaped people, armour, robes, keyframed movement, textured houses, ground and trees, shadows, firelight, new water, talking heads. (22 December)
- [x] **First town and road.** The Low Road and Tallowgate: `scripts/content/tallowgate/`. Quests: The Low Road, The Night Shift, The Rat Ambassador, An Evening at Crumb's, A Stick with Notches. To repeat: lamp round, Crumb's shifts, the Pit, odd jobs. `guard` and `element` in combat. (22 December)
- [ ] **Still to do in Tallowgate:** the rooftop course, endless waves in the Pit, special attacks, crossbows. Add the rest of `data/items_common.json` only when something in the game gives or uses the item.
- [x] **The Vale.** `scripts/content/vale/`. Quests: A Cake for the Reeve (new), Duchess and the Shinies, The Goose Problem, A Door in a Field, Do Not Open the Cupboard, The One That Got Away. Systems: treasure hunts (easy and medium), nine Old Doors, cupboard short cuts, beehives, weights board, Gaffer Bly's lines, a message for rare drops. (22 December)
- [ ] **Still to do in the Vale:** Good Bones (needs the house upstairs), Rhea's Last Contract, the inn, hard and elite treasure hunts. Final Demand and A Letter, Late come last, after every other region.
- [x] **Interface.** One world map with symbols, zoom and dragging; symbols on the minimap; typed amounts; bank tabs; quest journal with needs; area tasks for the Vale and Tallowgate (`DIARIES` in each pack); collection log (`COLLECTION`); item details; more settings; interface size. (22 December)
- [ ] **Interface, later:** music, emotes and summary tabs, answering with keys 6 to 9, search on the map, more settings from feel.md 5.8.
- [x] **Sound.** `tools/audio/`: six long pieces (town, farm, open country, Tallowgate, depths, sea), 60 reward tunes, footsteps on seven kinds of ground, animal and monster voices, fires you can hear. Music fades between places, is unlocked as you go, and has a list. Nobody has listened to it by ear yet. (22 December)
- [ ] **Sound, later:** the other 30 pieces and about 250 effects listed in feel.md 8 and 9.
- [x] **Sallowfen.** `scripts/content/fen/`. Quests: Mind the Gap, The Witch Is Not In, Old Maud (first new boss). Bellmetal, greater potions, eels, pike, bog oak, punts, area tasks, its own music. (22 December)
- [ ] **Still to do in the Sallowfen:** Will and the Wisp (needs Smoke Without Fire in Greyoak), eelskin gear, pets.
- [x] **Kettle Hills** (`kettle`), **Glassmoor** (`glass`), and two new places: **the Long Dry** (`sands`) and **the Verge** (`jungle`). Also **the Far Water** (`ocean`). (22 December)
- [ ] **The Forfeit** and the end of the story (`finale`): half built, saved on the branch `wip-regions`.
- [x] **Greyoak and the East Bank** (`north`). (22 December)
- [ ] **Ashfields and Four Seas** (`seas`) and **the southern mountains** (`peaks`): half built, saved on the branch `wip-regions`. Each builder's copy started from commit b695c45.
- [x] **Simulated adventurers.** `scripts/core/crowd.gd`, `scripts/world/adventurer.gd`. Packs add places for them through `SITES` and `RESTS`. Also pets (`scripts/content/extras/`) and special attacks (`DB.SPECIALS`, `"special"` on a weapon). (22 December)
- [ ] **Left over from the reviews** in `reviews/`: redrawing port tasks for pay, repeated race prizes, crafting that earns too much, more to unlock at high levels, save backups, touch controls.

## Done

- Bigger-world engine, upper floors, caves, content packs, sand and rock crabs, about 40 fixes.
