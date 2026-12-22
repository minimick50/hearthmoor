# Building on from version 0.2

Read this first. Tick things off here as they are finished, so the next work period knows where to start.

## How to work

1. If the tools are missing: Godot 4.8-stable and its export templates come from the godotengine/godot releases on GitHub. Blender is the Python module `bpy` 5.3.1 with numpy and Pillow, in a virtual environment.
2. Work on the branch `next`. Commit and push after every finished piece, so nothing is lost if the work stops suddenly.
3. When a piece is finished and every test passes, merge it into `main`, rebuild the three zips in `play/`, and put the new browser build on `gh-pages`. Never leave `main` or the playable versions broken.
4. Old saves must keep loading.
5. All names and writing must be original. Do not copy text from RuneScape.
6. `helpers/` holds the scripts used for tests, pictures and builds. Change the folder at the top of each one first.

## Order

- [x] **Look.** Shaped people, armour, robes, keyframed movement, textured houses, ground and trees, shadows, firelight, new water, talking heads. (22 December)
- [x] **First town and road.** The Low Road and Tallowgate: `scripts/content/tallowgate/`. Quests: The Low Road, The Night Shift, The Rat Ambassador, An Evening at Crumb's, A Stick with Notches. To repeat: lamp round, Crumb's shifts, the Pit, odd jobs. `guard` and `element` in combat. (22 December)
- [ ] **Still to do in Tallowgate:** One Careful Owner (the heist) with the museum cases and night market, area tasks for the city (there is no window for area tasks yet), the rooftop course, endless waves in the Pit, special attacks, crossbows. Add the rest of `data/items_common.json` only when something in the game gives or uses the item.
- [ ] **The Vale.** `scripts/content/vale/`. Done: the first quest is new (butter, sugar, eggs, the Reeve's door). Next: the other quests of design.md region 1 that start in Hearthmoor. Duchess and the Shinies, The Goose Problem and A Door in a Field are the easy ones.
- [ ] **Interface.** Map symbols, zoom, typed amounts, bank tabs, quest journal, area tasks, collection log, settings, talking heads.
- [ ] **Sound.** Longer music, footsteps, animal voices, from `audio/` and feel.md.
- [ ] **Sallowfen, Kettle Hills, Glassmoor, the Forfeit**, one at a time, each with its quests and boss.
- [ ] **Greyoak, East Bank, Ashfields, Four Seas** quests and bosses.
- [ ] **Simulated adventurers** from `adventurers/`.
- [ ] **Left over from the reviews** in `reviews/`: redrawing port tasks for pay, repeated race prizes, crafting that earns too much, more to unlock at high levels, save backups, touch controls.

## Done

- Bigger-world engine, upper floors, caves, content packs, sand and rock crabs, about 40 fixes.
