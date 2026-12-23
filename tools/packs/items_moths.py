"""Writes data/items_moths.json. Run: python3 tools/packs/items_moths.py"""
import json, os
N = "#3b3568"; T = "#ffd98a"
def silk(name, ex, value, model, slot, m, extra): return dict(name=name, examine=ex, value=value, model=model, col=N, col2=T, equip=dict(slot=slot, req={}, bonus=dict(def_magic=m, atk_magic=max(1, m // 2), trap=extra)))
I = {
 "moth_dust": dict(name="Moth dust", examine="It comes off on everything. In the Moth Market it is money, and everywhere else it is a nuisance.", value=9, stack=True, model="moth_heap", col="#efe4b0", col2="#8a7ac0"),
 "moon_hood": silk("Moonsilk hood", "It is easier to see out of than into. Worn at night, it teaches you a little more of everything.", 700, "coif", "head", 4, 2),
 "moon_shirt": silk("Moonsilk shirt", "Woven by something with six legs and strong opinions. Worn at night, it teaches you a little more of everything.", 1300, "robetop", "body", 9, 3),
 "moon_skirt": silk("Moonsilk skirts", "They do not rustle. They sigh. Worn at night, they teach you a little more of everything.", 1100, "robeskirt", "legs", 7, 2),
 "moon_slippers": silk("Moonsilk slippers", "They have never been indoors. Worn at night, they teach you a little more of everything.", 600, "boots", "feet", 3, 1),
 "moth_cloak": dict(name="Moth cloak", examine="Two very large wings, freely given. Worn at night, it teaches you a little more of everything.", value=1800, model="cape", col="#8a7ac0", col2="#efe4b0", equip=dict(slot="cape", req={}, bonus=dict(def_magic=4, def_ranged=4, trap=3))),
 "hand_lantern": dict(name="Hand lantern", examine="Some of somebody's lamplight, with a handle. Hold it, and it lights the way.", value=900, model="lantern", col="#5a5c60", col2="#ffd070", equip=dict(slot="shield", req={}, bonus=dict(def_magic=2, def_melee=2, def_ranged=2))),
 "morning_dew": dict(name="Vial of morning dew", examine="Drink it for your breath and your candle, or pour it over something that is growing.", value=60, model="potion3", col="#d8f4ff", col2="#6b4a2b"),
 "star_bun": dict(name="Star bun", examine="It has a star on it, in icing. It is warm, and it is very late at night, and it is the best thing you have ever eaten.", value=26, model="cake", col="#d8a050", col2="#fff0d8", heal=11),
 "moth_jar": dict(name="Lamplight in a jar", examine="It belongs on a post in Hearthmoor. It is humming.", value=0, model="jar", col="#ffe39a", col2="#ffb050", untradeable=True),
 "pet_moth": dict(name="Bombazine", examine="A moth the size of a cat. She thinks that you are a lamp.", value=0, model="feather", col="#8a7ac0", col2="#efe4b0", untradeable=True)}
p = os.path.join(os.path.dirname(__file__), "../../data/items_moths.json")
json.dump(I, open(p, "w"), indent=1); print(len(I))
