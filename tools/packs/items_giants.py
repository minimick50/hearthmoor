"""Writes data/items_giants.json. Run: python3 tools/packs/items_giants.py"""
import json, os
def eq(slot, req, **b): return dict(slot=slot, req=req, bonus=b)
u = dict(untradeable=True, value=0)
I = {
 "gi_sack": dict(name="Share of the spoils", examine="It is tied up with string, and it is still a bit warm.", model="sack", col="#a88a5a", col2="#6b4a2b", **u),
 "gi_hat": dict(name="Goose hat", examine="It does not look like a goose. It looks like your head has been swallowed by one.", model="plume_hat", col="#f4f4f0", col2="#f0902a", equip=eq("head", {}, def_melee=6, def_ranged=6, def_magic=6, prayer=1), **u),
 "gi_shell": dict(name="Shellback shield", examine="The small tree has been moved to a better place.", model="shell_shield", col="#c86a3a", col2="#7a9a4a", equip=eq("shield", {"defence": 40}, def_melee=30, def_ranged=32, def_magic=12, str=1), **u),
 "gi_tusk": dict(name="Barrow tusk", examine="It has been a tooth, a landmark and a doorstop.", model="s_spear", col="#e8dcc0", col2="#6b4a2b", speed=4, equip=eq("weapon", {"attack": 60, "strength": 60}, atk_melee=48, str=50), **u),
 "gi_gloves": dict(name="Pressure gloves", examine="They squeeze. In an emergency, they whistle.", model="gloves", col="#b86a30", col2="#e8c860", equip=eq("hands", {"defence": 70}, atk_melee=9, atk_ranged=9, atk_magic=6, str=5, rstr=3, def_melee=9, def_ranged=9, def_magic=6), **u),
 "gi_sting": dict(name="Grandmother's sting", examine="Worn round the neck, pointing outwards. Do check.", model="amulet", col="#d8a030", col2="#3a2a1a", equip=eq("neck", {"slayer": 70}, atk_melee=13, atk_ranged=13, atk_magic=13, str=7, rstr=4, mdmg=2, prayer=2), **u),
 "gi_cloak": dict(name="White Weight cloak", examine="It is like being hugged by somebody who has not decided about you yet.", model="cape", col="#f0f4f8", col2="#a8c0d8", equip=eq("cape", {"defence": 80}, def_melee=16, def_ranged=16, def_magic=16, atk_melee=4, atk_ranged=4, atk_magic=4, str=4, rstr=2, mdmg=1, prayer=2), **u)}
json.dump(I, open(os.path.join(os.path.dirname(__file__), "../../data/items_giants.json"), "w"), indent=1)
print(len(I))
