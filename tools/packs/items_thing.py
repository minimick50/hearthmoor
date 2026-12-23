"""Writes data/items_thing.json. Run: python3 tools/packs/items_thing.py"""
import json, os
I = {
 "torn_page": dict(name="Scorched page", examine="It was under the hearth for eighty years. It is in Gran Tallow's handwriting, and there is soup on it.", value=0, model="letter", col="#e8dcc0", col2="#8a5a34", untradeable=True),
 "keeper_coat": dict(name="Keeper's coat", examine="KEEPER OF THE FIRE, it says on the back. It has finally been near one. Wearing it, the right moment lasts a little longer, in a fight and at work.", value=0, model="leatherbody", col="#7a3a2a", col2="#e0c070", untradeable=True,
   equip=dict(slot="body", req={}, bonus=dict(def_melee=34, def_ranged=30, def_magic=30, atk_melee=4, atk_ranged=4, atk_magic=4))),
 "gran_ladle": dict(name="Gran Tallow's ladle", examine="It was a very big pot, and it needed a very big ladle.", value=9000, model="ladle", col="#8a9aa8", col2="#66462a",
   equip=dict(slot="weapon", req=dict(attack=45), bonus=dict(atk_melee=42, str=46)), speed=4)}
json.dump(I, open(os.path.join(os.path.dirname(__file__), "../../data/items_thing.json"), "w"), indent=1); print(len(I))
