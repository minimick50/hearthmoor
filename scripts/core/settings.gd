class_name Settings
extends RefCounted
## Things the player sets once for every character: sound, screen and controls. Kept apart from the saved games.

const PATH := "user://hearthmoor_settings.json"
static var _all := {"music": 0.35, "sounds": 0.7, "fullscreen": false, "shift_drop": true, "danger_click": false, "hide_roofs": false, "item_cards": true, "pad_hints": true, "far_view": true, "ui_size": 100, "ink": true, "ink_asked": false, "day_turns": true, "little_map": false, "weather": true, "strokes": true, "grass": true, "flashes": true}
static var _loaded := false

## A small screen that's touched. Known before anybody has touched it.
static func thumbs() -> bool: return DisplayServer.is_touchscreen_available() and DisplayServer.window_get_size().y / maxf(1.0, DisplayServer.screen_get_scale()) < 520.0

## A Steam Deck. Steam says so when it starts the game, and the machine itself says what it's called.
static func deck() -> bool:
	if OS.get_environment("SteamDeck") == "1": return true
	var f := FileAccess.open("/sys/devices/virtual/dmi/id/product_name", FileAccess.READ) if OS.get_name() == "Linux" else null
	return f != null and f.get_line().strip_edges() in ["Jupiter", "Galileo"]

## Somebody has picked up a controller for the first time. On a small screen the writing gets bigger, unless they have already chosen how big it is.
static func met_pad() -> void:
	if read("pad_met", false): return
	write("pad_met", true)
	if DisplayServer.get_name() == "headless" or int(read("ui_size")) != 100 or DisplayServer.screen_get_size().y > 820: return
	write("ui_size", 125)
	apply()

static func _load() -> void:
	_loaded = true
	if DisplayServer.get_name() == "headless": return
	# On a phone the writing starts out bigger. Whatever the player picks later is kept.
	if thumbs() or deck(): _all["ui_size"] = 125
	if deck(): _all["fullscreen"] = true
	if not FileAccess.file_exists(PATH): return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if d is Dictionary: _all.merge(d, true)
	# Until version 5.3 the game put the ink and the grass away by itself when it was slow. They come back, and from now on it asks.
	if not _all.has("again_5_3"):
		_all["again_5_3"] = true
		if not _all.ink_asked: _all.ink = true; _all.grass = true

## The plainer picture, or the full one.
static func quick(on: bool) -> void:
	write("quick", on)
	write("ink", not on)
	write("grass", not on)
	apply()

## Puts the choices that change the picture into effect.
static func apply() -> void:
	if DisplayServer.get_name() == "headless" or Game.hud == null: return
	fit()
	if Game.hud.main and Game.hud.main.ink: Game.hud.main.ink.visible = read("ink")
	# The sheet with the ink on it smooths the edges as well, for much less. Without it, that is left to the slower way.
	Game.hud.get_window().msaa_3d = Viewport.MSAA_DISABLED if read("ink") or read("quick", false) else Viewport.MSAA_2X
	if Game.world: Game.world.view = World.VIEW if read("far_view") else World.VIEW - 1
	Game.hud.panels.refresh_inv()

## Makes everything as big as was asked for, or as big as there is room for.
static func fit() -> void:
	if DisplayServer.get_name() == "headless" or Game.hud == null: return
	var w := Game.hud.get_window()
	if w.size.x < 2 or w.size.y < 2: return    # a pane that is still sliding open
	var f := size_that_fits(w, float(read("ui_size")) / 100.0)
	if absf(w.content_scale_factor - f) > 0.001: w.content_scale_factor = f
	# The plainer picture has no more dots than an ordinary screen, however sharp the real one is. The writing keeps them all.
	var full: bool = not read("quick", false)
	if not full or _fewer: w.scaling_3d_scale = 1.0 if full else clampf(sqrt(ORDINARY / maxf(1.0, float(w.size.x * w.size.y))), 0.4, 1.0)
	_fewer = not full
static var _fewer := false
const ORDINARY := 1920.0 * 1080.0

## The name card, the compass, the pages and the belt need this much height and width, or they lie on top of each other.
const LEAST := Vector2(880, 560)
static func size_that_fits(w: Window, want: float) -> float:
	var seen := w.get_visible_rect().size * w.content_scale_factor
	return clampf(want, 1.0, maxf(1.0, minf(seen.x / LEAST.x, seen.y / LEAST.y)))

static func read(key: String, other: Variant = null) -> Variant:
	if not _loaded: _load()
	return _all.get(key, other)

## Goes up whenever something is changed.
static var edits := 0
static func write(key: String, value: Variant) -> void:
	if not _loaded: _load()
	if _all.get(key) == value: return
	_all[key] = value
	edits += 1
	if DisplayServer.get_name() == "headless": return
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(_all))
