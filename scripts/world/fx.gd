class_name Fx
extends Node3D
## Spell graphics in three stages: something gathers round the caster, something flies, something bursts on the target.
## Every effect is a few dozen flat, unlit triangles that turn, grow and fade. Nothing here uses particles or textures.

const LOOK := {"air": ["#f4f8fc", "#b9cfe0"], "water": ["#bfe6ff", "#2f78dc"], "earth": ["#c79a58", "#6e4a24"], "fire": ["#fff0a0", "#ff6a18"], "dark": ["#b8fff4", "#2a8f98"], "drake": ["#fff0a0", "#ff4a10"]}

static func kind_of(col: Color) -> String:
	var best := "dark"
	var bd := 9.0
	for k: Array in [["air", "#e8eef5"], ["water", "#3f78e8"], ["earth", "#8f6a32"], ["fire", "#f0501e"], ["dark", "#7fe0d8"], ["drake", "#ff6a28"]]:
		var q := Color(k[1])
		var d := absf(q.r - col.r) + absf(q.g - col.g) + absf(q.b - col.b)
		if d < bd: bd = d; best = k[0]
	return best

static func paint(glow := true) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.render_priority = Models.OVER_INK
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if glow: m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	return m

## Builds a mesh from [corner, corner, corner, colour at each] triangles.
static func tris(list: Array, glow := true) -> MeshInstance3D:
	var v := PackedVector3Array(); var c := PackedColorArray()
	for t: Array in list: for i in 3: v.append(t[i]); c.append(t[3 + i])
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_COLOR] = c
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	var mi := MeshInstance3D.new(); mi.mesh = m; mi.material_override = paint(glow); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

## A flat ring with spikes: r inner radius, w width, n points, tall how far the outer edge rises.
static func crown(r: float, w: float, n: int, tall: float, a: Color, b: Color, glow := true) -> MeshInstance3D:
	var l: Array = []
	for i in n:
		var p := i * TAU / n; var q := (i + 1) * TAU / n; var m := (p + q) / 2.0
		var clear := Color(b.r, b.g, b.b, 0.0)
		l.append([Vector3(cos(p) * r, 0, sin(p) * r), Vector3(cos(q) * r, 0, sin(q) * r), Vector3(cos(m) * (r + w), tall, sin(m) * (r + w)), a, a, clear])
	return tris(l, glow)

## A curved blade of wind or flame.
static func blade(l: float, w: float, turn: float, a: Color, b: Color) -> Array:
	var out: Array = []
	for i in 4:
		var t0 := i / 4.0; var t1 := (i + 1) / 4.0
		var p0 := Vector3(cos(t0 * turn) * l, 0, sin(t0 * turn) * l); var p1 := Vector3(cos(t1 * turn) * l, 0, sin(t1 * turn) * l)
		var w0 := w * sin(PI * minf(1.0, t0 + 0.05)); var w1 := w * sin(PI * t1)
		var q0 := p0 * (1.0 - w0 / l); var q1 := p1 * (1.0 - w1 / l)
		out.append([p0, p1, q0, a, a, Color(b.r, b.g, b.b, 0.25)]); out.append([p1, q1, q0, a, Color(b.r, b.g, b.b, 0.25), Color(b.r, b.g, b.b, 0.25)])
	return out

static func flame(h: float, r: float, n: int, a: Color, b: Color) -> Array:
	var out: Array = []
	for i in n:
		var p := i * TAU / n; var q := (i + 1) * TAU / n
		out.append([Vector3(cos(p) * r, 0, sin(p) * r), Vector3(cos(q) * r, 0, sin(q) * r), Vector3(0, h, 0), a, a, Color(b.r, b.g, b.b, 0.05)])
		out.append([Vector3(cos(p) * r, 0, sin(p) * r), Vector3(cos(q) * r, 0, sin(q) * r), Vector3(0, -r * 1.1, 0), a, a, a])
	return out

## Grows, spins and fades a node, then removes it.
static func run(host: Node3D, n: MeshInstance3D, at: Vector3, from: Vector3, to: Vector3, secs: float, spin := 0.0, rise := 0.0) -> void:
	host.add_child(n)
	n.position = at
	n.scale = from
	var t := n.create_tween().set_parallel()
	t.tween_property(n, "scale", to, secs).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if spin != 0.0: t.tween_property(n, "rotation:y", spin, secs)
	if rise != 0.0: t.tween_property(n, "position:y", at.y + rise, secs).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(n.material_override, "albedo_color:a", 0.0, secs * 0.6).set_delay(secs * 0.4)
	t.chain().tween_callback(n.queue_free)

## Stage one: light gathers at the caster's hands and a ring opens at the feet.
static func gather(host: Node3D, feet: Vector3, kind: String) -> void:
	var a := Color(LOOK[kind][0]); var b := Color(LOOK[kind][1])
	run(host, crown(0.55, 0.30, 14, 0.02, Color(b, 0.9), b), feet + Vector3(0, 0.07, 0), Vector3.ONE * 0.3, Vector3.ONE * 1.15, 0.55, 2.4)
	run(host, crown(0.42, 0.10, 7, 0.95, Color(a, 0.55), b), feet + Vector3(0, 0.05, 0), Vector3(0.7, 0.1, 0.7), Vector3(1.1, 1.2, 1.1), 0.6, -1.8)

## Stage two: what flies. It points along +Y.
static func missile(kind: String) -> Node3D:
	var n := Node3D.new()
	var a := Color(LOOK[kind][0]); var b := Color(LOOK[kind][1])
	match kind:
		"air":
			for i in 3: var m := tris(blade(0.42, 0.16, 2.0, Color(a, 0.95), b)); m.rotation = Vector3(0, i * TAU / 3.0, 0.35); n.add_child(m)
			for i in 2: var m := tris(blade(0.26, 0.10, 2.2, Color(a, 0.8), b)); m.rotation = Vector3(0, i * PI + 0.6, -0.3); m.position.y = -0.30; n.add_child(m)
		"water":
			n.add_child(tris(flame(-0.85, 0.19, 8, Color(b, 0.95), a), false)); var c := tris(flame(-0.5, 0.11, 6, Color(a, 0.9), a)); n.add_child(c)
			for i in 4: var d := tris(flame(-0.16, 0.05, 5, Color(a, 0.9), b)); d.position = Vector3(sin(i * 2.1) * 0.20, -0.35 - 0.16 * i, cos(i * 2.1) * 0.20); n.add_child(d)
		"earth":
			for i in 5:
				var r := 0.17 if i == 0 else 0.07
				var d := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = r; s.height = r * 1.7; s.radial_segments = 5; s.rings = 2; d.mesh = s; d.material_override = Models.tinted(b.lightened(0.10 * (i % 3)))
				d.position = Vector3.ZERO if i == 0 else Vector3(sin(i * 1.7) * 0.24, -0.12 * i, cos(i * 1.7) * 0.24); d.rotation = Vector3(i, i * 2, 0); n.add_child(d)
			n.add_child(tris(flame(-0.6, 0.16, 6, Color(a, 0.35), a), false))
		_:
			n.add_child(tris(flame(-1.0, 0.22, 7, Color(b, 0.9), b))); n.add_child(tris(flame(-0.62, 0.14, 6, Color(a, 0.95), b)))
			for i in 3: var m := tris(blade(0.26, 0.09, 1.5, Color(b, 0.9), b)); m.rotation = Vector3(0, i * TAU / 3.0, 0.7); m.position.y = -0.12; n.add_child(m)
	return n

## Stage three: the burst on the target.
static func impact(host: Node3D, at: Vector3, feet: Vector3, kind: String) -> void:
	var a := Color(LOOK[kind][0]); var b := Color(LOOK[kind][1])
	run(host, crown(0.22, 0.55, 11, 0.12, Color(a, 0.95), b), at, Vector3.ONE * 0.3, Vector3.ONE * 1.35, 0.38, 0.8)
	match kind:
		"air":
			for i in 3: var m := tris(blade(0.7, 0.2, 2.4, Color(a, 0.9), b)); m.rotation.y = i * 2.1; run(host, m, feet + Vector3(0, 0.3 + 0.4 * i, 0), Vector3.ONE * 0.5, Vector3.ONE * 1.1, 0.55, 5.0 + i, 0.35)
		"water": run(host, crown(0.40, 0.42, 12, 0.85, Color(b, 0.9), a, false), feet + Vector3(0, 0.05, 0), Vector3(0.4, 0.1, 0.4), Vector3(1.25, 1.1, 1.25), 0.6, 0.5)
		"earth":
			run(host, crown(0.35, 0.40, 9, 0.70, Color(b, 0.95), b.darkened(0.3), false), feet + Vector3(0, 0.02, 0), Vector3(0.6, 0.0, 0.6), Vector3(1.05, 1.1, 1.05), 0.6)
			run(host, crown(0.5, 0.5, 12, 0.05, Color(a, 0.5), a, false), feet + Vector3(0, 0.08, 0), Vector3.ONE * 0.5, Vector3.ONE * 1.8, 0.7)
		_:
			for i in 7: var m := tris(flame(0.9, 0.13, 5, Color(a if i % 2 else b, 0.95), b)); run(host, m, at + Vector3(cos(i * 0.9) * 0.32, -0.55, sin(i * 0.9) * 0.32), Vector3(0.6, 0.2, 0.6), Vector3(0.9, 1.1 + 0.3 * (i % 3), 0.9), 0.45 + 0.05 * i, 1.0, 0.25)
	var l := OmniLight3D.new()
	l.light_color = b; l.light_energy = 2.2; l.omni_range = 5.0; l.light_specular = 0.0
	host.add_child(l); l.position = at
	var t := l.create_tween(); t.tween_property(l, "light_energy", 0.0, 0.45); t.tween_callback(l.queue_free)

## Teleports, level-ups and quest rewards: a turning column of light.
static func column(host: Node3D, feet: Vector3, col: Color, tall := 2.6) -> void:
	for i in 3: run(host, crown(0.45 + 0.12 * i, 0.05, 10 + i * 3, tall * (1.0 - 0.2 * i), Color(col.lightened(0.2 * i), 0.7), col), feet + Vector3(0, 0.04, 0), Vector3(1.2, 0.05, 1.2), Vector3(0.85, 1.0, 0.85), 1.1 + 0.15 * i, 3.0 * (1 if i % 2 else -1))
	run(host, crown(0.7, 0.45, 16, 0.02, Color(col, 0.9), col), feet + Vector3(0, 0.06, 0), Vector3.ONE * 0.3, Vector3.ONE * 1.7, 0.9, 1.5)
