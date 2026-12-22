extends RefCounted
## Pictures of the Long Dry.
const NOW := "a"
const SETS := {
	"a": [["harbour", 24, 72, -60, 30, 22], ["gnomon", 24, 50, 10, 24, 22], ["westgate", 37, 72, 90, 30, 20], ["oasis", 66, 62, 0, 38, 20], ["bazaar", 55, 72, 60, 36, 16], ["palace", 66, 62, 180, 26, 18], ["north_street", 50, 54, -40, 42, 18], ["south_street", 66, 90, 0, 34, 18]],
	"b": [["throat", 82, 28, 60, 34, 20], ["arch", 100, 18, -80, 24, 16], ["dunes", 127, 54, 30, 26, 22], ["camp", 114, 86, 0, 40, 18], ["salt", 152, 104, -60, 32, 20], ["court", 166, 52, 0, 40, 18], ["dig", 162, 65, -30, 40, 18], ["colossus", 176, 78, 0, 30, 18]],
	"c": [["ring", 45, 109, 180, 36, 22], ["farm", 86, 118, 20, 40, 18], ["southroad", 130, 130, 180, 30, 22], ["sinks", 166, 26, 0, 34, 20], ["raiders", 63, 16, 60, 40, 16], ["haze", 146, 57, -90, 30, 16], ["pool", 172, 79, 180, 36, 16], ["eastgate", 101, 73, 90, 30, 20]],
	"d": [["queue", 0, 41, 0, 44, 18, "q"], ["square", 11, 21, 0, 40, 20, "q"], ["front", 11, 11, 0, 38, 18, "q"], ["potters", -20, 24, 0, 44, 18, "q"], ["gallery", 40, 24, 0, 44, 18, "q"], ["spring", 36, 42, 0, 44, 16, "q"], ["pale", 68, 124, 180, 36, 20], ["drift", 146, 57, -90, 30, 16]],
	"e": [["kitchen", 59, 49, 0, 48, 12], ["inn", 40, 81, 0, 50, 13], ["bank", 41, 49, 0, 48, 13], ["hours", 50, 47, 0, 50, 12], ["throne", 66, 51, 0, 44, 14], ["temple", 91, 48, 0, 48, 13], ["roofs", 66, 86, 30, 32, 26], ["potter", 84, 79, 0, 50, 12]]}

static func run(k: Pack, t: Node) -> void:
	if NOW == "x": await _special(k, t); return
	for a: Array in SETS.get(NOW, []):
		var p: Vector2i = k.at(a[1], a[2]) if a.size() < 7 else k.Temper.hall().position + Vector2i(a[1], a[2])
		t.go(p.x, p.y, a[3], a[4], a[5])
		await t.snap(a[0], 0.8)

static func _special(k: Pack, t: Node) -> void:
	for s: String in DB.SKILLS: Game.xp[s] = float(DB.xp_for(75))
	Game.hp = 75
	Game.quests["low_road"] = 100
	Game.quests["supper"] = 100
	Game.give("coins", 5000)
	Game.auto_retaliate = false
	var p: Vector2i = k.at(63, 111)
	t.go(p.x, p.y, 60, 20, 7)
	k.Race.begin(0)
	await t.snap("rider", 5.0)
	k.Race._stop()
	p = k.Temper.hall().position + Vector2i(11, 12)
	t.go(p.x, p.y, 0, 16, 9)
	k.Temper.rise()
	await t.snap("temper", 1.5)
	k.Temper.dismiss()
	for a: Array in [["regent", 66, 51], ["sool", 114, 85], ["sprake", 161, 65], ["noon", 92, 50], ["maw", 166, 27], ["devil", 138, 32]]:
		p = k.at(a[1], a[2])
		t.go(p.x, p.y, 0, 22, 6)
		await t.snap(a[0], 0.8)
