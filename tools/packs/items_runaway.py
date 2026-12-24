"""Writes data/items_runaway.json. Run: python3 tools/packs/items_runaway.py"""
import json, os
def eq(slot, req, **b): return dict(slot=slot, req=req, bonus=b)
u = dict(untradeable=True, value=0)
CUPS = [("daisy", "Daisy cup", "It matches Dolly. Dolly has noticed.", "#f6f1e2", "#2f7f86"), ("soot", "Sooty cup", "It will not come clean. It has been asked.", "#4a4650", "#8a8690"), ("rose", "Rose cup", "For best. Nobody can remember when best was.", "#f3d9dc", "#c8445a"),
        ("moor", "Moorland cup", "Heather, bog and drizzle, all the way round.", "#8a6a9a", "#5f7a3a"), ("sea", "Seaside cup", "Hold it to your ear and you can hear tea.", "#dfeef2", "#3a78b0"), ("sun", "Sunny side cup", "It is a little smug.", "#ffe28a", "#e08a2a"),
        ("crack", "Cracked cup", "It holds nearly all of a cup of tea.", "#e6ded0", "#6a5a4a"), ("gold", "The good cup", "You are not to use it. It is the good cup.", "#fff4d0", "#e0b04a")]
I = {"ra_chest": dict(name="Tea chest", examine="It says THIS WAY UP on every side.", model="tea_chest", col="#b98a54", col2="#4a4650", **u),
     "ra_cap": dict(name="Stoker's cap", examine="It has been on fire twice, and only one of those was your fault.", model="cap", col="#3b3d46", col2="#c8443a", equip=eq("head", {}, def_melee=4, def_ranged=4, def_magic=4), **u),
     "ra_apron": dict(name="Stoker's apron", examine="There is a spanner in the pocket. There is always a spanner in the pocket.", model="leatherbody", col="#6b4a32", col2="#e0b04a", equip=eq("body", {}, def_melee=14, def_ranged=16, def_magic=6), **u),
     "ra_mitts": dict(name="Stoker's mitts", examine="For picking up things that have only just stopped being fire.", model="mitts", col="#8a3a2a", col2="#e8c860", equip=eq("hands", {}, def_melee=3, def_ranged=3, def_magic=3), **u),
     "ra_clogs": dict(name="Stoker's clogs", examine="They are extremely loud, so that people know who saved them.", model="boots", col="#4a3524", col2="#8a8690", equip=eq("feet", {}, def_melee=4, def_ranged=4), **u),
     "ra_cosy": dict(name="Tea cosy cloak", examine="Knitted to fit something with a spout. The hole is useful in warm weather.", model="cape", col="#c8443a", col2="#f0e6cc", equip=eq("cape", {}, def_melee=9, def_ranged=9, def_magic=9, prayer=3), **u),
     "pet_dinky": dict(name="Dinky", examine="Dolly says that she is a niece. Nobody has asked how.", model="crate_box", col="#2f7f86", col2="#e0b04a", **u)}
for k, n, e, a, b in CUPS: I["ra_cup_"+k] = dict(name=n, examine=e, model="teacup", col=a, col2=b, **u)
json.dump(I, open(os.path.join(os.path.dirname(__file__), "../../data/items_runaway.json"), "w"), indent=1)
print(len(I))
