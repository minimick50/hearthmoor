class_name Settings
extends RefCounted
## Things the player sets once for every character: sound, screen and controls. Kept apart from the saved games.

const PATH := "user://hearthmoor_settings.json"
static var _all := {"music": 0.35, "sounds": 0.7, "fullscreen": false, "shift_drop": true, "danger_click": false, "hide_roofs": false, "item_cards": true, "far_view": true, "ui_size": 100}
static var _loaded := false

static func _load() -> void:
	_loaded = true
	if DisplayServer.get_name() == "headless" or not FileAccess.file_exists(PATH): return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if d is Dictionary: _all.merge(d, true)

## Puts the choices that change the picture into effect.
static func apply() -> void:
	if DisplayServer.get_name() == "headless" or Game.hud == null: return
	Game.hud.get_window().content_scale_factor = clampf(float(read("ui_size")) / 100.0, 1.0, 1.5)
	if Game.world: Game.world.view = World.VIEW if read("far_view") else World.VIEW - 1
	Game.hud.panels.refresh_inv()

static func read(key: String, other: Variant = null) -> Variant:
	if not _loaded: _load()
	return _all.get(key, other)

static func write(key: String, value: Variant) -> void:
	if not _loaded: _load()
	if _all.get(key) == value: return
	_all[key] = value
	if DisplayServer.get_name() == "headless": return
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(_all))
