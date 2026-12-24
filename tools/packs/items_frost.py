"""Writes data/items_frost.json. Run: python3 tools/packs/items_frost.py"""
import json, os
def eq(slot, req, **b): return dict(slot=slot, req=req, bonus=b)
u = dict(untradeable=True)
I = {
 "jk_logs": dict(name="Ember wool", examine="Red all the way through, and still a bit warm from the sheep.", value=0, model="wool", col="#c8443a", col2="#6b4a2b", **u),
 "jk_kindling": dict(name="Gold wool", examine="It isn't gold. Don't tell the sheep.", value=0, model="wool", col="#e0b04a", col2="#6b4a2b", **u),
 "jk_moss": dict(name="Moss wool", examine="The green of the north side of everything.", value=0, model="wool", col="#6a9a5a", col2="#6b4a2b", **u),
 "jk_heather": dict(name="Heather wool", examine="The colour of the moor in August. The sheep has been lying in it.", value=0, model="wool", col="#8a6ac0", col2="#6b4a2b", **u),
 "jk_parcel": dict(name="Jack's parcel", examine="It is tied with ribbon. The ribbon is frozen.", value=0, model="crate_box", col="#a8c8e0", col2="#c83a3a", **u),
 "jk_globe": dict(name="Snow globe", examine="There is a very small Hearthmoor in it. It is always February.", value=0, model="glass_orb", col="#d8ecf8", col2="#7a5632", **u),
 "jk_skates": dict(name="Ice skates", examine="They work on grass as well, if you believe in yourself.", value=0, model="boots", col="#d8ecf8", col2="#8a8f96", equip=eq("feet", {"firemaking": 40}, def_melee=9, def_ranged=9, def_magic=6, str=1, rstr=1, prayer=1), **u),
 "jk_earmuffs": dict(name="Earmuffs", examine="Pardon?", value=0, model="woolly_hat", col="#c83a3a", col2="#f4f4f0", equip=eq("head", {"firemaking": 40}, def_melee=14, def_ranged=14, def_magic=14, prayer=3), **u),
 "jk_scarf": dict(name="Very long scarf", examine="Nan knits while she waits. She has done a lot of waiting.", value=0, model="scarf", col="#c83a3a", col2="#f4f4f0", equip=eq("neck", {"firemaking": 40}, def_melee=8, def_ranged=8, def_magic=8, atk_melee=4, atk_ranged=4, atk_magic=4, str=2), **u),
 "jk_mittens": dict(name="Fire mittens", examine="You can pick up a hot coal in them, and there is no reason to.", value=0, model="mitts", col="#e8702a", col2="#f4e0a0", equip=eq("hands", {"firemaking": 40}, def_melee=7, def_ranged=7, def_magic=7, atk_melee=3, atk_ranged=3, atk_magic=3, str=2), **u)}
json.dump(I, open(os.path.join(os.path.dirname(__file__), "../../data/items_frost.json"), "w"), indent=1)
print(len(I))
