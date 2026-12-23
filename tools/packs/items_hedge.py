"""Writes data/items_hedge.json. Run: python3 tools/packs/items_hedge.py"""
import json, os
u = dict(untradeable=True, value=0)
I = {
 "hd_nettle": dict(name="Nettles", examine="They are looking for a way through the bag.", model="herb", col="#7a9a2a", col2="#4a6a1a", **u),
 "hd_frost": dict(name="Unmelted frost", examine="It is nice and cool in there. It says so.", model="icicles", col="#d8f0fa", col2="#a8d8ec", **u),
 "hd_down": dict(name="Thistledown", examine="It weighs nothing, and it is thinking about leaving.", model="feather", col="#f0e4f4", col2="#c8a8d0", **u),
 "hd_ivy": dict(name="Old ivy", examine="It has hold of the strap. Leave it, it is happy.", model="herb", col="#2f5a34", col2="#1f3a24", **u),
 "hd_book": dict(name="The other book", examine="It falls open at whatever you were thinking about. Try not to think about nettles.", model="book", col="#3f5a2a", col2="#c8a868",
   equip=dict(slot="shield", req={"magic": 45}, bonus=dict(atk_magic=11, def_magic=13, def_melee=5, def_ranged=5, mdmg=2, prayer=2)), **u)}
json.dump(I, open(os.path.join(os.path.dirname(__file__), "../../data/items_hedge.json"), "w"), indent=1)
print(len(I))
