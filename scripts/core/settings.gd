class_name Settings
extends RefCounted
## Things the player sets once for every character: sound, screen and controls. Kept apart from the saved games.

const PATH := "user://hearthmoor_settings.json"
static var _all := {"music": 0.35, "sounds": 0.7, "fullscreen": false, "shift_drop": true, "danger_click": false, "hide_roofs": false, "item_cards": true, "far_view": true, "ui_size": 100, "ink": true, "ink_asked": false, "day_turns": true, "little_map": false, "weather": true, "strokes": true, "grass": true, "flashes": true}
static var _loaded := false

static func _load() -> void:
	_loaded = true
	if DisplayServer.get_name() == "headless": return
	# On a phone the writing starts out bigger. Whatever the player picks later is kept.
	if DisplayServer.is_touchscreen_available() and DisplayServer.window_get_size().y / maxf(1.0, DisplayServer.screen_get_scale()) < 520.0: _all["ui_size"] = 125
	if not FileAccess.file_exists(PATH): return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if d is Dictionary: _all.merge(d, true)

## Puts the choices that change the picture into effect.
static func apply() -> void:
	if DisplayServer.get_name() == "headless" or Game.hud == null: return
	fit()
	if Game.hud.main and Game.hud.main.ink: Game.hud.main.ink.visible = read("ink")
	if Game.world: Game.world.view = World.VIEW if read("far_view") else World.VIEW - 1
	Game.hud.panels.refresh_inv()

## Makes everything as big as was asked for, or as big as there is room for.
static func fit() -> void:
	if DisplayServer.get_name() == "headless" or Game.hud == null: return
	var w := Game.hud.get_window()
	var f := size_that_fits(w, float(read("ui_size")) / 100.0)
	if absf(w.content_scale_factor - f) > 0.001: w.content_scale_factor = f

## The name card, the compass, the pages and the belt need this much height and width, or they lie on top of each other.
const LEAST := Vector2(880, 560)
static func size_that_fits(w: Window, want: float) -> float:
	var seen := w.get_visible_rect().size * w.content_scale_factor
	return clampf(want, 1.0, maxf(1.0, minf(seen.x / LEAST.x, seen.y / LEAST.y)))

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
