"""Writes data/items_beasts.json. Run: python3 tools/packs/items_beasts.py"""
import json, os
def eq(req, **b): return dict(slot="shield", req=req, bonus=b)
u = dict(untradeable=True, model="book")
I = {
 "bk_notes": dict(name="Field notes", examine="Mostly teeth marks.", value=0, col="#6a7a4a", col2="#e8dcc0", equip=eq({"slayer": 20}, def_melee=9, def_ranged=9, def_magic=9, atk_melee=3, atk_ranged=3, atk_magic=3, str=1, rstr=1), **u),
 "bk_beasts": dict(name="Book of beasts", examine="It has a chapter on you. It is quite complimentary.", value=0, col="#7a3a2a", col2="#c8a040", equip=eq({"slayer": 50}, def_melee=20, def_ranged=20, def_magic=20, atk_melee=6, atk_ranged=6, atk_magic=6, str=3, rstr=2, mdmg=1, prayer=2), **u),
 "bk_beasts_gilt": dict(name="Gilded book of beasts", examine="Second edition. The monsters have asked for a third.", value=0, col="#c8982a", col2="#fff0b0", equip=eq({"slayer": 80}, def_melee=36, def_ranged=36, def_magic=34, atk_melee=10, atk_ranged=10, atk_magic=10, str=5, rstr=4, mdmg=2, prayer=4), **u)}
json.dump(I, open(os.path.join(os.path.dirname(__file__), "../../data/items_beasts.json"), "w"), indent=1)
print(len(I))
