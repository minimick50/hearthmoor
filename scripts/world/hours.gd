class_name Hours
extends RefCounted
## The time of day. A day lasts forty minutes, and spends most of them in the hours that look best: late afternoon, dusk and lamplight.

const LONG := 2400.0
## when in the day it starts, its name, sky, horizon, soft light and how much of it, sunlight and how much of it, how much of all this is laid over
## the place's own colours, how dark it is, how high the sun stands, and how far bright things lean to firelight and dim ones to heather.
const KEYS := [
	[0.00, "First light", "#5a5690", "#e0a49c", "#b8a4d4", 1.12, "#ffc0a0", 0.80, 0.80, 0.50, -18.0, 0.55],
	[0.07, "Morning", "#8aa0c4", "#ead0b4", "#c8c0dc", 1.08, "#ffe2b4", 1.00, 0.60, 0.10, -34.0, 0.30],
	[0.16, "Forenoon", "#84acc8", "#d8dccc", "#cccfdd", 1.08, "#fff0d0", 1.05, 0.35, 0.0, -52.0, 0.10],
	[0.32, "Afternoon", "#8aa6c0", "#e6d4b0", "#ccc2d4", 1.08, "#ffe2ac", 1.08, 0.50, 0.05, -44.0, 0.30],
	[0.45, "Late afternoon", "#7f78a4", "#f2b482", "#bca6d0", 1.08, "#ffc084", 1.12, 0.78, 0.30, -30.0, 0.65],
	[0.58, "Dusk", "#4c4176", "#c47c88", "#a68ccc", 1.10, "#ffb094", 0.82, 0.92, 0.78, -20.0, 0.95],
	[0.68, "Lamplight", "#332b58", "#7a5684", "#9480c4", 1.12, "#c0a0ec", 0.56, 0.95, 1.0, -30.0, 1.0],
	[0.80, "Night", "#1d193a", "#3e3464", "#8078c0", 1.12, "#98a0ec", 0.52, 0.96, 1.0, -48.0, 0.80],
	[0.93, "Before dawn", "#2c2852", "#7a5678", "#8c7cc0", 1.12, "#c0a0dc", 0.52, 0.95, 0.95, -22.0, 0.80],
	[1.00, "First light", "#5a5690", "#e0a49c", "#b8a4d4", 1.12, "#ffc0a0", 0.80, 0.80, 0.50, -18.0, 0.55]]
## A new game begins in the late afternoon.
const BEGIN := 0.47
## Tests and pictures can hold the clock still.
static var held := -1.0

## The hour that it really is, for whatever only happens at certain times. It goes round even for somebody who has turned the dark off.
static func real() -> float: return held if held >= 0.0 else fposmod(BEGIN + Game.clock / LONG + float(Game.flags.get("waited", 0.0)) + Company.hour_off, 1.0)
## The hour that it looks like.
static func now() -> float: return real() if held >= 0.0 or Settings.read("day_turns") else 0.38
static func night() -> bool: return real() >= 0.65 and real() < 0.95
static func dawn() -> bool: return real() >= 0.95 or real() < 0.10

static func title() -> String:
	var t := now()
	var out: String = KEYS[0][1]
	for k: Array in KEYS: if t >= k[0]: out = k[1]
	return out

## Everything between the two rows of the table that the time falls between: [sky, horizon, soft, how much, sun, how much, cover, dark, height, lean].
static func light() -> Array:
	var t := now()
	var i := 0
	while i < KEYS.size() - 2 and t >= KEYS[i + 1][0]: i += 1
	var a: Array = KEYS[i]
	var b: Array = KEYS[i + 1]
	var f := smoothstep(0.0, 1.0, (t - a[0]) / (b[0] - a[0]))
	var out: Array = []
	for k in range(2, a.size()): out.append(Color(a[k]).lerp(Color(b[k]), f) if a[k] is String else lerpf(a[k], b[k], f))
	return out

static func dark() -> float: return light()[7]
