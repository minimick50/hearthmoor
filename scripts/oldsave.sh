#!/bin/bash
# oldsave.sh commit name : has that version of the game write saves full of everything it knew, to $S/oldv/saves/name_*.json
S=@WORK@; D=$S/oldv/$2; rm -rf $D; mkdir -p $D $S/oldv/saves; cd /home/user/hearthmoor; git archive $1 -- $(git ls-tree --name-only $1 | grep -v "^play$\|^docs$\|^builds$\|^assets_src$") | tar -x -C $D
cat >> $D/tests/run_tests.gd <<'G'


func test_saveall() -> void:
	for part: String in ["house", "hunter", "sailing", "quests", "systems", "make"]:
		if not has_method("test_" + part): print("NOSUITE ", part); continue
		await call("test_" + part)
		for s: String in DB.SKILLS: Game.xp[s] = maxf(float(Game.xp[s]), 400000.0)
		for id: String in DB.items: Game.bank_add(id, 3)
		var i := 0
		for id: String in DB.items:
			if i < Game.inv.size(): Game.inv[i] = {"id": id, "qty": 1}
			i += 7 if i % 2 else 1
		for id: String in DB.items:
			var slot: String = str(DB.items[id].get("slot", ""))
			if slot != "" and slot != "<null>" and Game.equip.get(slot) == null: Game.equip[slot] = {"id": id, "qty": 1}
		i = 0
		for q: String in DB.QUESTS:
			i += 1
			if int(Game.quests.get(q, 0)) == 0 and i % 3: Game.quests[q] = i % 3
		var f := FileAccess.open(OS.get_environment("OUTS") + "_" + part + ".json", FileAccess.WRITE)
		f.store_string(JSON.stringify(Game.to_dict())); f.close()
		print("SAVED ", part)
G
cd $D; XDG_DATA_HOME=$S/home_old_$2 timeout 280 godot --headless --path . --import > $S/oldv/$2.log 2>&1
OUTS=$S/oldv/saves/$2 XDG_DATA_HOME=$S/home_old_$2 timeout 280 godot --headless --path . -- --test saveall >> $S/oldv/$2.log 2>&1
echo "$2: $(grep -a "^SAVED\|^NOSUITE" $S/oldv/$2.log | tr '\n' ' ') $(grep -a "Parse Error" $S/oldv/$2.log | head -1 | cut -c1-120)"; rm -rf $D
