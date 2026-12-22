"""Writes data/items_tales.json. Run: python3 tools/packs/items_tales.py"""
import json, os
I = {
 "tl_plumb": dict(name="Plumb line", examine="It hangs straight down. That is its whole job, and it has started to have doubts.", value=0, model="rope", col="#d8ccaa", col2="#6a6a72", untradeable=True),
 "tl_ember": dict(name="The last ember", examine="It is no bigger than a walnut. It is a bit embarrassed about that.", value=0, model="tr_charcoal", col="#ff8030", col2="#ffd060", untradeable=True),
 "tl_lantern": dict(name="Home fire lantern", examine="There is a bit of every hearth in it, and they get on very well.", value=120000, model="warm_lantern", col="#8a5a2a", col2="#ffb040", untradeable=True, equip=dict(slot="shield", req={"firemaking": 75, "hitpoints": 75}, bonus=dict(def_melee=34, def_ranged=34, def_magic=30, atk_melee=6, atk_ranged=6, atk_magic=11, str=3, rstr=2, mdmg=2, prayer=8)))}
I["tl_ember"]["model"] = "ore"
json.dump(I, open(os.path.join(os.path.dirname(__file__), "../../data/items_tales.json"), "w"), indent=1)
print(len(I))
