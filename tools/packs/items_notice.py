"""Writes data/items_notice.json. Run: python3 tools/packs/items_notice.py"""
import json, os
I = {"quiz_glass": dict(name="Quizzing glass", examine="Everything looks bigger through it, and slightly surprised.", value=600, model="quizglass", col="#d8a848", col2="#bfe4f0")}
json.dump(I, open(os.path.join(os.path.dirname(__file__), "../../data/items_notice.json"), "w"), indent=1)
