# Content packs: adding land, people, monsters and quests

A content pack is one folder in `scripts/content` that plugs into the game by itself. A pack can add ground, towns, caves, people, monsters, items, shops, recipes, quests, area tasks and music. Packs never edit the core files, so several can be made at the same time.

```
scripts/content/<id>/<id>.gd        the pack itself, "extends Pack"
scripts/content/<id>/*.gd           more scripts, if it gets long (map, talk, bosses)
data/items_<id>.json                its items (made by tools/packs/items_<id>.py)
tools/packs/props_<id>.py           its models, made in Blender
```

Add the pack to `LIST` in `scripts/core/packs.gd`. Every function a pack can have is described in `scripts/core/pack.gd`.

## The tables

`tables()` returns rows to add to the tables in `DB`: `NPCS`, `LOOKS`, `SHOPS`, `QUESTS`, `DIARIES`, `TREES`, `ROCKS`, `FISHING`, `CROPS`, `PICKPOCKET`, `STALLS`, `SPELLS`, `BONES`, `LOGS`, `ALTARS`, `DROP_TABLES`, `SLAYER_TASKS`, and `OBJECTS` (things in the world, see `WorldObject.DEFS`) and `PREY` (animals to hunt). Look at a row in `db.gd` and copy its shape. Ids must be new, so start them with something of your own.

A monster row can also have:

| Key | Meaning |
|---|---|
| `drops` | `[item, min, max, weight]`. One is rolled each kill. `"@gems"`, `"@herbs"` and `"@seeds"` roll on a shared list |
| `rare` | `[item, n]`. A one in n chance on every kill, on top of the normal drop |
| `if` | A function. The person is only there while it returns true |
| `brain` | A function `(n: Npc) -> bool`, asked every tick in a fight. Return true if it did something instead of a normal attack |
| `boss` | True for bosses: they fight whatever the player's level |
| `acc` | Added to how well it hits. Weak monsters have a minus |
| `guard` | `{"melee": 1.0, "ranged": 1.4, "magic": 0.6}` makes it harder or easier to hit with each kind of attack |
| `element` | `air`, `water`, `earth` or `fire`: spells of that kind hit it more often and harder |
| `where` | A few words for its page in the monster book, for example `the woods and slopes of the Roof` |
| `called` | True if it only appears when something in the pack brings it, so the tests do not look for it |

An object row can have `if` as well, and `"gate": true` to block the way while it stands there.

## The map

`build(m)` gets the map. Take a plot and work in its own coordinates, where (0, 0) is the north-west corner, x grows east and z grows south. Your ground can never spill over the edge of the plot.

```gdscript
var p := m.plot("Millford", 200, 180, 90, 80)
p.fill(MapData.T.GRASS)
p.hill(60, 20, 18, 14, 7.0)                          # centre, radius, height
p.path([[0, 40], [45, 40], [89, 52]], 3, MapData.T.COBBLE)
var inn := p.building(20, 24, 10, 8, [[24, 31, MapData.S]], "wall", MapData.T.DARKWOOD, "#7a3a2a")
var rooms := inn.up()                                 # another storey, also a plot
inn.stairs(1, 2)                                      # joins storey 0 and 1, after up()
rooms.put("bed", 2.5, 1.5); rooms.npc("millford_guest", 5, 4, 2)
p.npc("millford_innkeeper", 25, 27, 1)
p.obj("oak", 50, 50); p.scatter("tree", 55, 45, 30, 30, 25)
p.area("Millford", 0, 0, 90, 80, "millford", "mild")  # name, box, music, climate
p.label("Millford", 45, 40)
var cellar := m.cave("Inn cellar", 24, 18)            # its own place under the ground
cellar.blob(12, 9, 9, 6, MapData.T.CAVE)
p.link("crypt_stairs", 30, 26, 0, cellar, "ladder_up", 12, 5)
```

- `put` places scenery that does nothing. `obj` places something from `OBJECTS`. `npc` places a person or monster and how far it wanders.
- `building` returns a `Building`. Doors are `[x, z, side]`.
- Leave a way to walk to everything. The tests check that every object and person can be reached.
- Things people hand over in conversations go in `gifts()`, so the tests know where they come from.
- If the player arrives by a ferry or anything else the map does not show, return that tile from `arrivals()`.

## Conversations

`talk(t, who, opt)` is asked first when the player talks to anybody. Return true if the pack handled it.

```gdscript
func talk(t: Talk, who: String, _opt: String) -> bool:
	if who != "millford_innkeeper": return false
	await t.npc("Mind the third step. Everyone finds it eventually.")
	match await t.ask(["Got any work?", "What do you sell?", "Goodbye."]):
		0: await Quest.offer(t, "third_step")
		1: t.leave(); Game.hud.open_shop("millford_inn")
	return true
```

Also: `t.me(text)`, `t.other(npc_id, text)`, `t.note(text)`, `t.item(item_id, text)` and `t.take([[item, n], ...])`, which returns false if the player does not have everything.

## Quests

A quest is a row in `QUESTS` plus the places that move it on. See the top of `scripts/core/quest.gd` for the row. Use `Quest.stage`, `at`, `done`, `offer`, `begin`, `to` and `finish`. Move a quest on from `talk`, `act` (an option on an object), `use_on` (an item used on something), `killed`, `noted` or `entered`. `Quest.finish` pays the rewards from the row.

Use `Scene` for short scenes and `Hazard` for boss attacks that mark the ground first. `Game.flags` is a dictionary a pack may use to remember anything. It is saved with the game.

## With friends

A pack that does something only one game should decide, such as an event, keeps it in one player's game. `Company.tell("millford", "bell", 3)` says something to the same pack in everybody else's game, with up to four whole numbers, and `heard(f, what, v)` hears it. `Company.lead()` is true for one of the players in a room, and for anybody who is alone. Monsters that the pack makes are shared without doing anything. Check what you hear: it may come from an older game, or twice. `scripts/content/runaway/runaway.gd` shows the whole of it.

A row in `NPCS` with `"work": true` is not fought. People work on it with `Company.work(n, amount)`, and its hitpoints are how much is left to do.

## Area tasks

A row in `DIARIES` holds tasks in four tiers. Each task waits for something in the list above `Game.note`, for example `{"do": ["kill", "millford_rat"], "n": 10, "in": "Millford"}`.

## Checks

`test(t)` in the pack plays every quest from start to finish without a screen. `t` is the node in `tests/run_tests.gd`, with helpers such as `t.fresh(level)`, `await t.talk(npc_id, {"part of an option": times})`, `t.near(entity)`, `t.fight(npc_id)`, `t.ticks(n)`, `t.until(function, ticks)` and `t.check(ok, text)`.

```bash
godot --headless --path . -- --test packs,reach,rules
```

The suite `fuzz` clicks on anything, anywhere, and looks for errors. `FUZZ="7,4"` picks the player and how many lives they get.

A quest can change the light for a while: set `Game.world.mood` to a key of `World.CLIMATES` (`"night"` is there for this), and back to `""` afterwards.

The sea: a `"SEA"` table can add `ZONES`, `PORTS`, `WANTS`, `CHARTS`, `WRECKS`, `RACES` and `SALVAGE` (see `scripts/core/sea.gd` for the shape of each, and `scripts/content/ocean/rows.gd` for an example). `sea_act(entity, option)` is called for anything clicked from a boat.

## More that a pack can do

- Other tables: `PRAYERS`, `POTIONS`, `HERBS`, `TRAVEL` (rows on a ship's list), `SITES` and `RESTS` (where the simulated adventurers train and sit), `CLIMATES` (light and fog), `TRACKS` (names of music), `FIGHT` and `COLLECTION`.
- `build_late(m)` runs after every pack has built its land, for things that go in somebody else's. `started()` runs each time a game begins.
- Packs are asked in the order of `LIST`, and the first to return true wins. A pack with a quest for somebody who already has lines goes before the pack that owns them.
- Music: put the piece in `tools/packs/<id>_music.py`, make it with `tools/audio/tracks.py`, and save it as `assets/audio/music_<name>.ogg`.
- **Saves remember** plots, perches, shrines, boards and towns by their place in the list (`scripts/content/trades/rows.gd`). Add new ones at the end.
- The world is kept in `data/world.bin` and `data/world_map.bin`. Delete both after changing a map. The next start makes them again.
- Do not fill a table from inside `build()`: it does not run when the kept world is used.
- In GDScript, `if a: x(); if b: y()` on one line followed by `else:` belongs to the second `if`. Give it its own lines.
- What a made thing sells for follows from its materials and the level of its recipe (`DB.worth`). Its `value` is what it costs to buy.
