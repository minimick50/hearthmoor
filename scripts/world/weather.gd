class_name Weather
extends RefCounted
## The weather. It changes every five minutes or so, by itself, and each kind is good for something. What falls depends on where the player is:
## rain on the moor, snow in the cold places, dust in the desert, and nothing at all under the ground.

const SPELL := 300.0
const WET := ["mild", "wood", "sea", "fen", "springs", "laurels", "jungle"]
const COLD := ["snow"]
const DRY := ["desert", "longdry", "tamarisk"]
## How likely each kind is, out of a hundred.
const ODDS := {"wet": [["fair", 42], ["haze", 13], ["rain", 21], ["mist", 14], ["storm", 10]], "cold": [["fair", 50], ["snow", 50]], "dry": [["fair", 62], ["haze", 14], ["dust", 24]]}
## [its name, what is said when it begins, what it is good for]
const KINDS := {
	"fair": ["Fair", "It clears up.", "Nothing in particular, and everything a bit."],
	"haze": ["Golden haze", "The air goes thick and gold.", "Your breath comes back faster."],
	"rain": ["Rain", "It starts to rain.", "Fish bite better, and crops grow faster."],
	"mist": ["Mist", "Mist comes up off the ground.", "Animals walk into traps, and nobody sees your hands."],
	"storm": ["Storm", "The sky goes a bad colour, and there is a rumble.", "Spells hit harder. So does the sky."],
	"snow": ["Snow", "It begins to snow.", "Lighting fires teaches you more. You mean it."],
	"dust": ["Blown sand", "The wind picks up, and the desert comes with it.", "It scours the rocks clean. They are easier to dig."]}
## What each kind does, by the thing it does it to.
const HELP := {"rain": {"fish": 1.25}, "storm": {"fish": 1.1, "spell": 1.12}, "mist": {"trap": 1.25, "steal": 1.35}, "haze": {"breath": 1.8}, "snow": {"kindle": 1.25}, "dust": {"dig": 1.2}, "fair": {}}

## Tests and pictures can hold it to one kind.
static var held := ""
static var shown := "fair"
static var much := 0.0
static var flash := 0.0
static var _bolt := 8.0
static var _falling: MeshInstance3D
static var _drops: MultiMeshInstance3D
static var _said := ""

static func land() -> String:
	if Game.world == null or Game.world.in_depths: return ""
	var c: String = Game.world.climate
	return "wet" if c in WET else ("cold" if c in COLD else ("dry" if c in DRY else ""))

## What it is doing where the player is, or nothing if there is no sky.
static func now() -> String:
	var l := land()
	if l == "" or not Settings.read("weather"): return ""
	if held != "": return held
	return _at(l, Game.clock)

## What it is going to be in the next few spells, for people who can tell.
static func ahead(n: int) -> Array: return range(1, n + 1).map(func(i: int) -> String: return _at(land(), Game.clock + i * SPELL)) if land() != "" else []

static func _at(l: String, clock: float) -> String:
	if clock < 720.0: return "fair"
	var roll := absi(hash("sky%d" % int(clock / SPELL))) % 100
	# Mist belongs to the early morning and the night.
	for k: Array in ODDS[l]:
		roll -= int(k[1])
		if roll < 0: return k[0] if k[0] != "haze" or Hours.dark() < 0.5 else ("mist" if l == "wet" else "fair")
	return "fair"

static func help(what: String) -> float: return float(HELP.get(now(), {}).get(what, 1.0))
static func title() -> String: return KINDS[now()][0] if now() != "" else ""
static func roofed() -> bool: return Game.world.map.g(Game.player.tile.x, Game.player.tile.y) in MapData.FLOORS

## Every tick: what it does, and a word when it changes.
static func tick() -> void:
	var k := now()
	if k != "" and k != _said:
		if _said != "" and Game.hud != null and Game.hud.main.playing: Game.say("%s %s" % [KINDS[k][1], KINDS[k][2] if k != "fair" else ""], Color("#2050a0"))
		_said = k
	if k == "rain" and Game.ticks % 10 == 0:
		for pid: String in Game.patches:
			var p: Dictionary = Game.patches[pid]
			if p.get("seed", "") != "": p.at = float(p.at) - 3.0

# ---------------------------------------------------------------- what it looks like
## Lays the weather over the light that a place has at this hour. want is the list that World._light works with.
static func tint(want: Array) -> void:
	if much <= 0.0 or shown == "fair": return
	var sky := Color("#6a6684")
	var row: Array = {
		"rain": [sky, 0.62, 0.72, 0.80, 0.72], "storm": [Color("#4a4468"), 0.85, 0.42, 0.62, 0.60], "mist": [Color("#b4b0c4"), 0.66, 0.60, 0.16, 0.42], "haze": [Color("#f0c890"), 0.55, 1.12, 0.55, 0.80],
		"snow": [Color("#b8c4dc"), 0.60, 0.70, 0.60, 0.72], "dust": [Color("#d8a870"), 0.72, 0.80, 0.30, 0.55]}[shown]
	var dim := Color(1, 1, 1).lerp(Color("#5a5480"), Hours.dark() * 0.75)
	var c: Color = row[0] * dim
	var k: float = row[1] * much
	want[0] = want[0].lerp(c, k)
	want[1] = want[1].lerp(c.lightened(0.12), k)
	want[2] = want[2] * lerpf(1.0, row[3], much)
	want[3] = want[3] * lerpf(1.0, row[4], much)
	want[7] = want[7] * lerpf(1.0, row[2], much)

static func frame(delta: float) -> void:
	var k := now()
	if k == "": much = maxf(0.0, much - delta * 2.0)
	elif k != shown:
		much -= delta * 0.12
		if much <= 0.0 or held != "": much = 0.0; shown = k
	else: much = minf(1.0, much + delta * (0.10 if held == "" else 5.0))
	flash = maxf(0.0, flash - delta * 2.6)
	if shown == "storm" and much > 0.7 and k == "storm":
		_bolt -= delta
		if _bolt <= 0.0:
			_bolt = randf_range(9.0, 26.0)
			if Settings.read("flashes"): flash = 0.75
			Game.world.get_tree().create_timer(randf_range(0.4, 1.8)).timeout.connect(func() -> void: Sfx.play("thunder", 0.4 if roofed() else 0.8))
	if not is_instance_valid(_falling): _build()
	var falls := shown in ["rain", "storm", "snow", "dust"] and much > 0.02 and not roofed() and not Game.world.in_depths
	_falling.visible = falls
	_drops.visible = falls and shown in ["rain", "storm"]
	if not falls: return
	var m := _falling.material_override as ShaderMaterial
	var row: Array = {"rain": [Vector3(1.6, -15.0, 0.8), Color("#dfe2ff"), 0.021, 0.62, 0.0, 0.62], "storm": [Vector3(6.0, -18.0, 2.0), Color("#d4d8ff"), 0.024, 0.9, 0.0, 1.0],
		"snow": [Vector3(0.7, -1.5, 0.4), Color("#d2d4f4"), 0.085, 0.085, 0.5, 0.9], "dust": [Vector3(11.0, -0.8, 3.0), Color("#f0c48a"), 0.035, 0.9, 0.3, 0.7]}[shown]
	m.set_shader_parameter("at", Game.hud.main.focus)
	m.set_shader_parameter("blow", row[0]); m.set_shader_parameter("colour", Vector3(row[1].r, row[1].g, row[1].b)); m.set_shader_parameter("thick", row[2]); m.set_shader_parameter("tall", row[3]); m.set_shader_parameter("sway", row[4])
	m.set_shader_parameter("how_much", much * float(row[5]))
	(_drops.material_override as ShaderMaterial).set_shader_parameter("how_much", much * (0.6 if shown == "rain" else 1.0))
	if _drops.visible: _scatter()

static func _build() -> void:
	var n := 1500
	var r := RandomNumberGenerator.new()
	r.seed = 5
	var v := PackedVector3Array(); var u := PackedVector2Array(); var u2 := PackedVector2Array(); var c := PackedColorArray(); var ix := PackedInt32Array()
	for i in n:
		var a := Vector2(r.randf(), r.randf())
		var q := Color(r.randf(), r.randf(), r.randf())
		for k in 4: v.append(Vector3.ZERO); u.append(Vector2(k % 2, k / 2)); u2.append(a); c.append(q)
		for k: int in [0, 1, 2, 1, 3, 2]: ix.append(i * 4 + k)
	var arr := []; arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_TEX_UV] = u; arr[Mesh.ARRAY_TEX_UV2] = u2; arr[Mesh.ARRAY_COLOR] = c; arr[Mesh.ARRAY_INDEX] = ix
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	mesh.custom_aabb = AABB(Vector3(-9999, -999, -9999), Vector3(19998, 1998, 19998))
	_falling = MeshInstance3D.new()
	_falling.mesh = mesh
	_falling.material_override = _paint("rain")
	_falling.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Game.world.effects.add_child(_falling)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	var pm := PlaneMesh.new(); pm.size = Vector2(0.34, 0.34)
	mm.mesh = pm
	mm.instance_count = 90
	for i in 90: mm.set_instance_custom_data(i, Color(r.randf(), i / 90.0, 0, 0))
	_drops = MultiMeshInstance3D.new()
	_drops.multimesh = mm
	_drops.custom_aabb = AABB(Vector3(-9999, -999, -9999), Vector3(19998, 1998, 19998))
	_drops.material_override = _paint("drops")
	_drops.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Game.world.effects.add_child(_drops)
	_ages.resize(90); _ages.fill(9.0)

static func _paint(shader: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://scripts/world/%s.gdshader" % shader)
	m.render_priority = Models.OVER_INK + 5
	return m

static var _ages := PackedFloat32Array()
## Every ring gets a new place when it has gone. A few at a time, on the ground or the water, and never indoors.
static func _scatter() -> void:
	var t := Time.get_ticks_msec() / 1000.0 * 1.5
	var mm := _drops.multimesh
	var f: Vector3 = Game.hud.main.focus
	for i in 90:
		var age := fposmod(t + mm.get_instance_custom_data(i).r, 1.0) if _ages[i] >= 0.0 else 0.0
		if age >= _ages[i]: _ages[i] = age; continue
		_ages[i] = age
		var x := f.x + randf_range(-9.0, 9.0)
		var z := f.z + randf_range(-9.0, 7.0)
		var g: int = Game.world.map.g(int(x), int(z))
		var y: float = Game.world.map.world_pos(x, z).y + 0.10 if g != MapData.T.WATER else -0.27
		mm.set_instance_transform(i, Transform3D(Basis(), Vector3(x, y if not g in MapData.FLOORS else -300.0, z)))

## How loud the rain and the wind are.
static func sound(what: String) -> float:
	if much <= 0.0 or land() == "": return 0.0
	var v: float = {"rain": {"loop_rain": 0.8}, "storm": {"loop_rain": 1.0, "loop_wind": 0.8}, "dust": {"loop_wind": 0.8}, "snow": {"loop_wind": 0.35}}.get(shown, {}).get(what, 0.0)
	return v * much * (0.5 if roofed() else 1.0)
