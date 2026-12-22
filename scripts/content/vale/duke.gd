extends RefCounted
## The fight with the Duke of Saltwhistle, and the weights board that comes after it.

static var panel: LinePanel
static var _from := Vector2i.ZERO

static func cast() -> void:
	stop()
	panel = LinePanel.new()
	Game.hud.root.add_child(panel)
	panel.position = Vector2(maxf(8.0, (Game.hud.root.size.x - 380) / 2.0), 60)
	_from = Game.player.tile
	Game.player.model.hold("fishing_rod", "")
	Game.player.loop("fish")
	Sfx.play("splash")
	panel.start(func(won: bool) -> void:
		Game.player.loop("")
		Game.player.refresh_gear()
		if won: _landed()
		else: Game.say("The line goes quiet. Somewhere out there a fish is laughing. The lure floats back, at least. Speak to Old Pike to try again."))

static func stop() -> void:
	if is_instance_valid(panel): panel.done = Callable(); panel.queue_free()
	panel = null

static func tick() -> void:
	if is_instance_valid(panel) and panel.done.is_valid() and Game.player.tile != _from: panel._end(false)

static func _landed() -> void:
	Game.remove_item("silver_lure")
	Game.give("wedding_ring")
	Quest.to("pike", 3)
	Game.say("The Duke of Saltwhistle comes up out of the water and looks at you. He is the size of a dog. There is a ring round his fin.", Color("#7f0000"))
	Game.hud.choose("What will you do with the Duke?", ["Keep him.", "Let him go."], func(i: int) -> void:
		if i == 0: Game.give("duke"); Game.say("You keep the Duke. He seems disappointed, but not surprised.")
		else: Game.give("duke_hat"); Game.say("You let him go. He turns, tips his hat, and it comes off in your hand."))

# ---------------------------------------------------------------- weights
static func usual(fish: String) -> float:
	for f: String in DB.FISHING: for c: Array in DB.FISHING[f]["catch"]: if c[0] == fish: return maxf(0.1, float(c[2]) / 18.0)
	return 0.0
static func pikes_best(fish: String) -> float: return snappedf(usual(fish) * 2.6, 0.1)

static func weigh(fish: String) -> void:
	if not Quest.done("pike") or usual(fish) == 0.0: return
	var kg := snappedf(usual(fish) * (0.55 + randf() * 0.6 + pow(randf(), 12.0) * 2.0), 0.1)
	var best: Dictionary = Game.flags.get("weights", {})
	var old := float(best.get(fish, 0.0))
	if kg <= old: return
	best[fish] = kg
	Game.flags["weights"] = best
	if kg <= pikes_best(fish) or old > pikes_best(fish): return
	Game.note("fish", "record")
	var pay := int(DB.items[fish].value) * 25 + 100
	Game.give("coins", pay)
	Game.say("%.1f kg! That beats Old Pike's best. He pays you %d coins, and has to sit down." % [kg, pay], Color("#7f0000"))

static func board() -> void:
	if not Quest.done("pike"): Game.say("OLD PIKE, OLD PIKE, OLD PIKE, OLD PIKE. The last line says THE DUKE, and then nothing."); return
	Game.say("The weights board. Yours, and then Old Pike's best:", Color("#7f0000"))
	var best: Dictionary = Game.flags.get("weights", {})
	var seen: Array = []
	for f: String in DB.FISHING: for c: Array in DB.FISHING[f]["catch"]:
		if c[0] in seen: continue
		seen.append(c[0])
		if best.has(c[0]): Game.say("%s: %.1f kg  (%.1f kg)" % [DB.item_name(c[0]).replace("Raw ", "").capitalize(), float(best[c[0]]), pikes_best(c[0])])
	if best.is_empty(): Game.say("Nothing yet. Go and catch something.")
