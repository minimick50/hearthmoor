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

- [ ] **Look.** Put the prototype in `look/` into the game: shaped people with elbows and knees, armour and robes, keyframed movement, textured walls, roofs, ground and trees, shadows. Check it in a browser.
- [ ] **First town and road.** The common items in `data/items_common.json` with models and icons, combat changes (design.md 7.1), then the Low Road and Tallowgate with their quests.
- [ ] **The Vale.** The quests and changes in Hearthmoor. Replace the first quest, which is too close to an Old School RuneScape one: butter, sugar and eggs for a cake the Reeve orders once a year without saying why.
- [ ] **Interface.** Map symbols, zoom, typed amounts, bank tabs, quest journal, area tasks, collection log, settings, talking heads.
- [ ] **Sound.** Longer music, footsteps, animal voices, from `audio/` and feel.md.
- [ ] **Sallowfen, Kettle Hills, Glassmoor, the Forfeit**, one at a time, each with its quests and boss.
- [ ] **Greyoak, East Bank, Ashfields, Four Seas** quests and bosses.
- [ ] **Simulated adventurers** from `adventurers/`.
- [ ] **Left over from the reviews** in `reviews/`: redrawing port tasks for pay, repeated race prizes, crafting that earns too much, more to unlock at high levels, save backups, touch controls.

## Done

- Bigger-world engine, upper floors, caves, content packs, sand and rock crabs, about 40 fixes.
