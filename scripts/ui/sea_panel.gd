class_name SeaPanel
extends Panel
## Shown while sailing: speed, wind, cargo and the race clock.

var hud: Hud
var zone: Label
var info: Label
var trim: Button
var stop: Button
var dock: Button
var crew: Button

func setup(h: Hud) -> void:
	hud = h
	size = Vector2(404, 116)
	add_theme_stylebox_override("panel", Ui.stone("dark"))
	zone = Ui.label(self, "", Vector2(16, 10), Ui.ORANGE, 20)
	info = Ui.label(self, "", Vector2(16, 36), Color("#e0d4b8"), 17)
	trim = Ui.button(self, "Trim sails", Rect2(14, 67, 118, 34), func() -> void: Game.world.boat.trim())
	stop = Ui.button(self, "Stop", Rect2(138, 67, 54, 34), func() -> void: Game.player.stop(); Game.world.boat.halt())
	Ui.button(self, "Chart", Rect2(198, 67, 58, 34), func() -> void: hud.windows.open_map("sea"))
	dock = Ui.button(self, "Dock", Rect2(262, 67, 62, 34), func() -> void: _dock())
	crew = Ui.button(self, "Crew", Rect2(330, 67, 60, 34), func() -> void: Packs.named("ocean").call("send_ashore"))
	trim.tooltip_text = Fingers.way("Space. ", "", "") + "Works when a gust is blowing."
	visible = false

func _dock() -> void:
	var port := Sailing.near_port()
	if port == "": Game.say("You need to be closer to a port."); return
	Game.world.boat.course(Sailing.berth(port), 1.5, func() -> void: Sailing.dock(port))

func _process(_d: float) -> void:
	if not visible: return
	var b: Boat = Game.world.boat
	zone.text = Sea.zone(b.tile.x, b.tile.y)[0]
	if b.race != "":
		var r: Dictionary = Sea.RACES[b.race]
		zone.text = "%s   %.1fs" % [r.name, b.race_time()]
		info.text = "Buoy %d of %d.  Gold %ds, silver %ds, bronze %ds" % [b.race_next + 1, r.buoys.size(), r.times[0], r.times[1], r.times[2]]
	else: info.text = "%s, %.1f knots.  Cargo %d/%d.  Charted %d/%d" % [b.display_name(), b.speed() * 4.0 if not b.way.is_empty() else 0.0, Game.boat.jobs.size(), Sailing.hull().cargo, Game.boat.chart.size(), Sea.CHARTS.size()]
	var blow := b.gust > 0
	trim.text = "Trim sails!" if blow else ("Flying along" if b.boost > 0 else "Trim sails")
	trim.disabled = not blow
	if blow: trim.modulate = Color(1.0, 1.0, 1.0) if fmod(Time.get_ticks_msec() / 250.0, 2.0) < 1.0 else Color(1.7, 1.5, 0.8)
	else: trim.modulate = Color.WHITE
	crew.disabled = Game.flags.get("crew", []).is_empty()
	dock.disabled = Sailing.near_port() == ""
