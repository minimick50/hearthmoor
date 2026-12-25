extends "res://tests/run_tests.gd"
## What a creature is worth, on average, and what that makes an hour of it at about its own level.
func run() -> void:
	w = main.world; p = w.player; fresh(80)
	var seen := {}; var rows: Array = []
	for n in w.npcs:
		if n is Adventurer or not n.attackable() or seen.has(n.id): continue
		seen[n.id] = true; var sum := 0.0; var coins := 0.0; var bigs := {}
		for i in 1500: for d: Array in Combat.roll_drops(n.def):
			var v := float(DB.items[d[0]].value) * int(d[1]); sum += v; bigs[d[0]] = bigs.get(d[0], 0.0) + v
			if d[0] == "coins": coins += int(d[1])
		var lv := int(n.def.level); var dpm := 18.0 + lv * 2.6; var perhour := 60.0 / (float(n.def.hp) / dpm + 0.12)
		var l: Array = bigs.keys(); l.sort_custom(func(a: String, b: String) -> bool: return bigs[a] > bigs[b])
		rows.append([lv, n.id, int(sum / 1500.0), int(sum / 1500.0 * perhour / 1000.0), ", ".join(l.slice(0, 3).map(func(a: String) -> String: return "%s %d%%" % [a, int(bigs[a] / maxf(1.0, sum) * 100)]))])
	rows.sort()
	for r: Array in rows: print("LOOT %3d %-18s %6d a kill, about %4dk an hour  %s" % r)
	get_tree().quit()
