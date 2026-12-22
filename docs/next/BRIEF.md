# Building a region as a content pack

Hearthmoor is a single-player, old-school style RPG in Godot 4.8 (GDScript, typed, Compatibility renderer, must run in a browser). You build one region as a pack that plugs in by itself. Several people build at the same time, so **stay in your own files**.

## Your files (in your own copy of the project)

- `scripts/content/<id>/`: `<id>.gd` (extends Pack), `map.gd`, `rows.gd`, `checks.gd`, more if it gets long
- `data/items_<id>.json`: your items
- `tools/packs/<id>.py`: your models (see `tools/packs/example.txt`). `tools/packs/<id>_music.py`: your music
- models, icons and music that the tools make in `assets/`
- one line in `scripts/core/packs.gd` LIST

Do not change any other file unless the pack cannot work without it. If you must, make it small and general, and list the exact edit in your report. Do not touch git.

## Read first, in this order

1. `docs/content-packs.md` (how packs work), `scripts/core/pack.gd`, `scripts/core/quest.gd`, `scripts/core/talk.gd`, `scripts/core/hazard.gd`, `scripts/world/plot.gd`, `scripts/world/building.gd`
2. **`scripts/content/fen/` is the pattern to copy**: map, rows, quests, boss, gathering, recipes, area tasks, collection log, checks. `scripts/content/tallowgate/` shows a city, shops, repeatable activities. `scripts/content/vale/` shows small quests, a minigame panel and treasure hunts.
3. The part of `docs/next/design.md` for your region if there is one, plus parts 4 (rules), 9 (gear and monster numbers). The matching `docs/next/data/rows_*.gd` and `build_*.gd` are ready-made starting points. `docs/next/data/items_common.json` has numbers for many designed items: take only what your pack gives or uses.

Grep `scripts/core/db.gd` for the shape of any table. Do not read whole large files that you do not need.

## What a finished region has

- Its land: varied ground, hills, water, a landmark you can see from far away, a town or camp with a bank chest, houses that are furnished and have a `roof["look"]` (tint, floors, roof, trim, plaster, sign), dressing everywhere (`p.dress`, `p.put`), something to do or look at every 15 tiles. At least one cave or dungeon.
- People with something dry to say, 5 to 10 kinds of monster for the levels, gathering spots, a shop or two, new gear or food with a use.
- Its quests, each with a puzzle, a twist or a choice, and each opening something lasting (a place, travel, gear, a way to train). A reward text must be true: whatever it promises has to work.
- One boss with attacks that are marked on the floor first (`Hazard`), fair for its level.
- Something worth repeating. Area tasks (`DIARIES`, 3 tiers, each with a perk that really works), `COLLECTION`, `SLAYER_TASKS` with your opening quest as the fourth value, a `"where"` on each new monster (used in "You'll find them in %s."), a teleport spell unlocked by the main quest, map labels, `area()` with your music track and a climate, `gaffer()` lines, `"giver"` on every quest.
- A weapon worth having can have a special attack: `"special": id` on the item, and a row in `SPECIALS` (see `DB.SPECIALS`). A boss can have a pet: ask in your report, and say what model it should use.
- Places for the simulated adventurers: `SITES` and `RESTS` in tables(), as in `scripts/content/tallowgate/rows.gd`, with `"quest"` set to the quest that opens the region. The `crowd` test checks them.
- Its own piece of music (add to `TRACKS` through tables()).

## Writing

Short, dry, friendly. Simple words. No line over 140 characters. Two lines, then the player does something. Nobody is stupid, everybody is slightly wrong about one thing. **All names and text must be original. Never copy names, places, lines or quests from RuneScape or any other game.** Examine lines are one short dry sentence.

## Things that went wrong before

- `OBJECTS` options that the game uses itself (Attack, Cast, Use, Talk-to, Examine, Drop) cannot mean anything else. Recipes need every key as in `DB.recipe`.
- An object that needs `if` and `gate` must be refreshed with `Game.world.refresh_conditions()` after the change. `Quest.finish` and `Quest.to` already do that.
- Quest progress must move on **before** the last words of a talk, so walking away loses nothing. Give lost quest items again.
- `needs` may only name quests that exist in your copy. Quests from other packs go in `needs.also`: they count once they are in the game.
- Packs' `build()` does not run when the saved map is used, so never keep something from it in a variable. Look things up in `Game.world.objects`, `npcs` or `map.zones` when needed.
- Lambdas copy local variables. To change one from inside, put it in an array.
- `Game.flags` is saved as JSON: read numbers with `int()`.
- Bosses and others that are spawned by code: `"called": true` in the row, `n.temp = true`, and removed when the player leaves or dies. Set `started()` to clear static variables.
- Everything must be reachable on foot from an `arrivals()` tile. Keep doors and stairs clear. Leave one free tile in front of every object. Do not put scenery with `block` on paths.
- Steep hills look bad. Keep them under about 1 in 3. Buildings need level ground (`p.level`).
- A model must be wide enough for its `size`. Check every new model in a picture.
- Items that people hand over go in `gifts()`, or the rules test says that there is no way to get them.
- Fog: a climate whose fog starts under 20 hides everything. Water in caves works.
- Do not make things that give the same reward again and again for nothing. XP an hour should be close to other ways at that level (about 20k at level 30, 45k at 60, 70k at 80).

## Tools (S=/tmp/claude-0/s/547750575692/scratchpad; your copy is $S/w/<id>)

- `$S/a_chk.sh <id>`: script errors. Silent means fine. Run it after every change.
- `$S/a_test.sh <id> packs:<id> reach rules`: tests, side by side. When you are done also: `skills make combat ui sound quests`.
- `$S/a_pic.sh <id>`: runs `shots()` in your pack and makes `$S/w/pics_<id>/sheet.png`. **Look at it with the Read tool** and fix what looks wrong. 6 to 8 pictures at a time.
- `$S/a_art.sh <id> props a,b | items | chars x | music name`: makes art. `items` makes every icon that is missing.
- After changing the map, delete `data/world.bin` and `data/world_map.bin` in your copy.

The machine has 4 cores shared by everybody, and those scripts take turns. Never run godot or blender in any other way, never run a test in a loop, and never start a command that lasts over 3 minutes. Stop only what you started.

## Work in this order

1. Read. 2. Map and looks, then pictures. 3. People, monsters, items, shops, gathering. 4. Quests and talk. 5. Boss, repeatable things, area tasks, log, music. 6. `checks.gd`: plays every quest from start to finish, every new gathering spot and recipe, the boss with a player who steps off the marks. 7. All tests pass, pictures look good, then report.

## Report (your final message, under 350 words)

What is in the region (places, quests with ids, monsters, gear, activities), edits outside your files with the exact text, quests you put in `also`, anything unfinished or untested, and the test totals.
