"""Writes data/items_viaduct.json. Run: python3 tools/packs/items_viaduct.py"""
import json, os
u = dict(untradeable=True, value=0)
I = {
 "vd_block": dict(name="Cut block", examine="Square on five sides. The sixth is having a think.", model="cube", col="#c4bda9", col2="#8f8878", **u),
 "vd_lime": dict(name="Bag of mortar", examine="It is soft now, and will be hard later. It is the opposite of most things.", model="sack", col="#d8d2c4", col2="#8a7a5a", **u),
 "vd_beam": dict(name="Shaped beam", examine="It used to be a plank. It has been promoted.", model="plank", col="#8a6338", col2="#5f4226", **u),
 "vd_key": dict(name="Keystone", examine="Everything leans on it. It has not been told.", model="essence", col="#e8dcb0", col2="#7a6a3a", **u),
 "vd_level": dict(name="Edmund's spirit level", examine="The bubble has been slightly to one side for thirty-one years. With this in your bag you never slip on the scaffolding, and sometimes you save a piece.", model="plank", col="#c8a040", col2="#6fd8a0", **u)}
json.dump(I, open(os.path.join(os.path.dirname(__file__), "../../data/items_viaduct.json"), "w"), indent=1)
print(len(I))
