"""Writes data/items_night.json. Run: python3 tools/packs/items_night.py"""
import json, os
def eq(slot, req, **b): return dict(slot=slot, req=req, bonus=b)
u = dict(untradeable=True, value=0)
I = {
 "n13_tray": dict(name="Uncooked supper", examine="It is grey. It has been grey for some time.", model="pie", col="#c8b898", col2="#8a8a84", **u),
 "n13_dish": dict(name="Hot supper", examine="It is brown. This is an improvement.", model="pie", col="#c88a3a", col2="#8a5a2a", **u),
 "n13_dinner": dict(name="Leftover dinner", examine="Better the second time.", model="mug", col="#b8783a", col2="#e8dcc0", heal=24, **u),
 "n13_lump": dict(name="House coal", examine="The rats have left you the good bits.", model="ore", col="#26221f", col2="#4a4440", **u),
 "n13_slippers": dict(name="Guest slippers", examine="One size. It is never your size.", model="slippers", col="#7a3a5a", col2="#e8d8c0", equip=eq("feet", {"defence": 40}, def_melee=11, def_ranged=11, def_magic=6, atk_melee=2, atk_ranged=2, atk_magic=2, str=2, rstr=1, prayer=1), **u),
 "n13_lamp": dict(name="Landing light", examine="It has been left on for you. It has been left on for somebody.", model="warm_lantern", col="#5a4a6a", col2="#ffe0a0", equip=eq("shield", {"prayer": 60}, def_melee=22, def_ranged=22, def_magic=30, atk_magic=12, atk_ranged=6, atk_melee=6, mdmg=2, prayer=9), **u),
 "n13_keys": dict(name="The Landlady's keys", examine="There are thirteen. You have counted twelve, twice.", model="amulet", col="#c8a040", col2="#5a4a3a", equip=eq("neck", {"hitpoints": 75}, atk_melee=17, atk_ranged=17, atk_magic=17, str=10, rstr=6, mdmg=3, def_melee=8, def_ranged=8, def_magic=8, prayer=3), **u),
 "n13_poker": dict(name="Drawing-room poker", examine="Colonel, drawing room. It says so on the label.", model="s_spear", col="#3a3a42", col2="#c8a040", speed=4, equip=eq("weapon", {"attack": 82, "strength": 82}, atk_melee=98, str=98), **u),
 "n13_broom": dict(name="Landing broom", examine="She did not fly on it. She was very firm about that.", model="staff", col="#6b4a2b", col2="#d8b060", speed=5, magic_staff=True, equip=eq("weapon", {"magic": 82}, atk_magic=40, atk_melee=20, str=18, mdmg=14), **u),
 "n13_bell_bow": dict(name="Doorbell bow", examine="Ding, says the string. Dong, says whatever is in front of it.", model="shortbow", col="#5a3a4a", col2="#c8a040", speed=4, range=8, two_handed=True, equip=eq("weapon", {"ranged": 82}, atk_ranged=118, rstr=20), **u)}
json.dump(I, open(os.path.join(os.path.dirname(__file__), "../../data/items_night.json"), "w"), indent=1)
print(len(I))
