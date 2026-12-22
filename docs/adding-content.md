# Adding your own content

Most new content is a line of data. Copy a line that is close to what you want and change it.

| To add | Edit | Then |
|---|---|---|
| A tree, rock, fish or crop | The matching table in `scripts/core/db.gd` | Place it on the map in `scripts/world/map_data.gd` |
| A monster | `NPCS` in `db.gd` (level, hits, drops) and `LOOKS` for its appearance | Place it in `map_data.gd` |
| A recipe | A `_r(...)` line in `db.gd` | Nothing. It appears in the right window by itself |
| A shop item | `SHOPS` in `db.gd` | Nothing |
| Furniture | A line in `BUILDS` in `scripts/core/house.gd` | Add a model named `f_<kind>_<number>` in `tools/build_props.py` |
| A building space | `SPOTS` in `house.gd` | Nothing. It appears in the house by itself |
| An animal to hunt | `PREY` in `scripts/core/hunter.gd`, and `NPCS` in `db.gd` for its name and colours | Place it in `map_data.gd`, near a deadfall or net site if it needs one |
| A charting spot, wreck, race or port | The lists in `scripts/core/sea.gd` | Nothing. The tests check that a boat can reach it |
| A boat part | `HULLS`, `SAILS` or `HOOKS` in `sea.gd` | Add a model for a new hull |
| A quest | `QUESTS` in `db.gd` for the journal, `scripts/core/talk.gd` for the conversation | Set `Game.quests.your_quest` as it moves on |
| An item | An `add(...)` line in `tools/gen_items.py` | Run the item steps below |

## New items

```bash
python3 tools/gen_items.py
```

```bash
python3 tools/build_items.py
```

```bash
python3 tools/build_props.py icons
```

The second and third commands need Blender's Python module (`pip install bpy`). The second makes the 3D model and the inventory icon of each item. The third makes the icons for furniture and boats. Open the project in Godot afterwards so it imports them.

## New models

Change `tools/build_props.py` or `tools/build_characters.py` and run it the same way. You can also edit the files in `assets_src` in Blender and export over the matching `.glb` in `assets/models`. The game uses vertex colours, so export with colours included.

## Check your work

Run the tests in the README. They catch missing icons, monsters standing in walls, places you cannot reach, and items that cannot be obtained.
