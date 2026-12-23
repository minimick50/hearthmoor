"""Writes data/items_embers.json. Run: python3 tools/packs/items_embers.py"""
import json, os
I = {"ember_pot": dict(name="Pot of embers", examine="A piece of Hearthmoor's fire, asleep in its own ash. It will not last. It does not like the rain, and it does not hold with teleporting.", value=0, model="pot", col="#7a3f2c", col2="#ff8a3a", untradeable=True)}
json.dump(I, open(os.path.join(os.path.dirname(__file__), "../../data/items_embers.json"), "w"), indent=1); print(len(I))
