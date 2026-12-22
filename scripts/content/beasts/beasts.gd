extends Pack
## The monster book: what it gives, and the checks for it. The book itself is scripts/core/beasts.gd.

func _init() -> void: id = "beasts"
func tables() -> Dictionary: return {
	"COLLECTION": {"The monster book": ["bk_notes", "bk_beasts", "bk_beasts_gilt"]}}
func gifts() -> Array: return ["bk_notes", "bk_beasts", "bk_beasts_gilt"]
func killed(n: Npc) -> void:
	var g := Beasts.page(n.id)
	if not g.is_empty() and Beasts.rank(g) > int(Game.flags.get("beasts", {}).get(g.name, 0)): Beasts.settle(g)

func shots(t: Node) -> void:
	for k: String in ["cow", "goblin", "wolf", "drake", "tallyman"]: Game.kills[k] = 160
	Game.kills["skeleton"] = 12
	Game.hud.windows.open_beasts("drake")
	await t.snap("book_drake", 1.0)
	Game.hud.windows.open_beasts("goblin")
	await t.snap("book_goblin", 1.0)
	Game.hud.windows.open_beasts("tallyman")
	await t.snap("book_tallyman", 1.0)
	Game.hud.windows.open_beasts("shade")
	await t.snap("book_shade", 1.0)
	Game.hud.windows.open_guide("slayer")
	await t.snap("book_guide", 1.0)

func test(t: Node) -> void:
	t.fresh(40)
	var l := Beasts.list()
	t.check(l.size() > 120, "%d creatures have a page" % l.size())
	for g: Dictionary in Beasts.pages().values():
		var d: Dictionary = DB.NPCS[g.main]
		for q: Array in Beasts.loot(d): t.check(DB.items.has(q[0]) and q[1] != "" and q[2] != "", "%s: %s is a real thing" % [g.name, q[0]])
		t.check(Beasts.weakness(d) != "" and DB.icon("tr_primer") != null, "%s has a weakness, or none" % g.name)
	for e: String in DB.WEAK: for i: String in DB.WEAK[e]: t.check(DB.NPCS.has(i) and DB.NPCS[i].has("element"), "%s is somebody, and weak to something" % i)
	var cow: Npc = t.npc("cow")
	t.check(Beasts.rank(Beasts.page("cow")) == 0 and Beasts.edge("cow") == 1.0, "nobody knows cows to begin with")
	var had := float(Game.xp.slayer)
	for i in 10: Game.kills["cow"] = int(Game.kills.get("cow", 0)) + 1; killed(cow)
	t.check(Beasts.rank(Beasts.page("cow")) == 1 and float(Game.xp.slayer) > had, "ten cows, and a page")
	had = float(Game.xp.slayer)
	killed(cow)
	t.check(float(Game.xp.slayer) == had, "a page is only paid for once")
	Game.kills["cow"] = 150
	killed(cow)
	t.check(Beasts.rank(Beasts.page("cow")) == 3 and Beasts.edge("cow") == 1.05 and Combat.hunting(cow) > 1.04, "a hundred and fifty, and it is understood")
	# An old save, full of kills that were never written up.
	t.fresh(70)
	for i: String in DB.NPCS: if DB.NPCS[i].has("hp"): Game.kills[i] = 500
	var xp := Beasts.settle()
	t.check(xp > 1000 and Beasts.settle() == 0, "an old save is paid once, with %d XP" % xp)
	for g: Array in Beasts.GIFTS: t.check(Game.owns(g[1]), "a present: %s" % g[1])
	t.check(Beasts.total() == Beasts.pages().size() * 3 and Beasts.total() >= int(Beasts.GIFTS[-1][0]), "%d ranks in all" % Beasts.total())
	Game.hud.windows.open_beasts("cow")
	t.check(Game.hud.windows.win_name == "beasts", "the book opens")
	Game.hud.close_windows()
	for lv: int in [1, 50, 99]:
		t.fresh(lv)
		t.check(Beasts.slayer_xp(100) >= 300.0 and Beasts.slayer_xp(100) < 1000.0, "slayer pays %d for a hundred Hitpoints at level %d" % [Beasts.slayer_xp(100), lv])
