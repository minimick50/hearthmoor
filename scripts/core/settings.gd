class_name Settings
extends RefCounted
## Things the player sets once for every character: sound, screen and controls. Kept apart from the saved games.

const PATH := "user://hearthmoor_settings.json"
static var _all := {"music": 0.35, "sounds": 0.7, "fullscreen": false, "shift_drop": true, "danger_click": false}
static var _loaded := false

static func _load() -> void:
	_loaded = true
	if DisplayServer.get_name() == "headless" or not FileAccess.file_exists(PATH): return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if d is Dictionary: _all.merge(d, true)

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
