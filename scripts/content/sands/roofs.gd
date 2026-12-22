extends RefCounted
## Flat roofs for the houses of Tamarisk: a low wall all round, beam ends, and whatever people keep up there. Houses calls roof().
## In a building's look: "dome" (colour) puts a dome on it, "canopy" (colour) a sunshade.

static func roof(p: Houses.Pen, r: Dictionary, y: float, grow: float, k: Dictionary, o: Dictionary) -> void:
	var rng: RandomNumberGenerator = o.rng
	var wall := Color(o.wall if o.stone else o.plaster)
	var tex: Array = Houses.ASHLAR if o.stone else Houses.PLASTER
	var tint := Color(k.get("tint", "#b5403a"))
	var x0: float = r.x - grow - 0.10
	var z0: float = r.z - grow - 0.10
	var x1: float = r.x + r.w + grow + 0.10
	var z1: float = r.z + r.h + grow + 0.10
	p.at = Transform3D.IDENTITY
	_box(p, Vector3(x0, y - 0.10, z0), Vector3(x1, y + 0.05, z1), Color("#f0c98a").lerp(wall, 0.25), [19, 2.0], "b")
	var h := 0.46
	var t := 0.24
	for e: Array in [[x0, z0, x1, z0 + t], [x0, z1 - t, x1, z1], [x0, z0 + t, x0 + t, z1 - t], [x1 - t, z0 + t, x1, z1 - t]]:
		_box(p, Vector3(e[0], y, e[1]), Vector3(e[2], y + h, e[3]), wall, tex, "b")
		_box(p, Vector3(e[0] - 0.03, y + h, e[1] - 0.03), Vector3(e[2] + 0.03, y + h + 0.07, e[3] + 0.03), wall.lightened(0.14), Houses.FLAT, "b")
	for c: Array in [[x0, z0], [x1 - 0.36, z0], [x0, z1 - 0.36], [x1 - 0.36, z1 - 0.36]]:      # little towers on the corners
		_box(p, Vector3(c[0], y, c[1]), Vector3(c[0] + 0.36, y + h + 0.26, c[1] + 0.36), wall.lightened(0.05), tex, "b")
		_box(p, Vector3(c[0] - 0.05, y + h + 0.26, c[1] - 0.05), Vector3(c[0] + 0.41, y + h + 0.33, c[1] + 0.41), tint, Houses.FLAT, "")
	# A painted band and the ends of the roof beams.
	for s: float in [-1.0, 1.0]:
		var z := z0 - 0.02 if s < 0 else z1 + 0.02
		_box(p, Vector3(x0, y + 0.12, minf(z, z + 0.03 * -s)), Vector3(x1, y + 0.24, maxf(z, z + 0.03 * -s)), tint, Houses.FLAT, "")
		var x := x0 - 0.02 if s < 0 else x1 + 0.02
		_box(p, Vector3(minf(x, x + 0.03 * -s), y + 0.12, z0), Vector3(maxf(x, x + 0.03 * -s), y + 0.24, z1), tint, Houses.FLAT, "")
		for i in int(r.w): _box(p, Vector3(r.x + i + 0.44, y - 0.30, (z0 - 0.26) if s < 0 else (z1 - 0.05)), Vector3(r.x + i + 0.56, y - 0.18, (z0 + 0.05) if s < 0 else (z1 + 0.26)), Color("#6a4a2e"), Houses.GRAIN, "", true)
	if k.has("dome"): _dome(p, Vector3(r.x + r.w / 2.0, y, r.z + r.h / 2.0), minf(r.w, r.h) * 0.36, Color(k.dome), wall)
	elif k.has("canopy") or rng.randf() < 0.4: _canopy(p, Vector3(lerpf(x0 + 1.6, x1 - 1.6, rng.randf()), y, z0 + 1.7), Color(k.get("canopy", ["#b5403a", "#37508f", "#e0a236", "#2f8a84"][rng.randi() % 4])))
	for i in 2 + rng.randi() % 3:      # jars and bundles against the edge
		var q := Vector3(lerpf(x0 + 0.6, x1 - 0.6, rng.randf()), y, z1 - 0.62 if rng.randf() < 0.6 else z0 + 0.62)
		var w := rng.randf_range(0.14, 0.22)
		_box(p, q + Vector3(-w, 0, -w), q + Vector3(w, w * 2.6, w), Color(["#c07a4e", "#a8623c", "#8a6a45", "#e6d8b8"][rng.randi() % 4]), Houses.PLASTER, "b")
		if rng.randf() < 0.5: _box(p, q + Vector3(-w * 0.6, w * 2.6, -w * 0.6), q + Vector3(w * 0.6, w * 3.0, w * 0.6), Color("#5f4026"), Houses.FLAT, "b")

static func _canopy(p: Houses.Pen, c: Vector3, col: Color) -> void:
	for x: float in [-1.0, 1.0]: for z: float in [-0.8, 0.8]: _box(p, c + Vector3(x - 0.04, 0, z - 0.04), c + Vector3(x + 0.04, 1.45, z + 0.04), Color("#5f4026"), Houses.GRAIN, "b", true)
	for i in 6:
		var a := -1.1 + i * 0.37
		var s := col if i % 2 == 0 else Color("#f0e4c8")
		var y0 := 1.46 - 0.16 * sin(PI * i / 6.0)
		var y1 := 1.46 - 0.16 * sin(PI * (i + 1) / 6.0)
		_quad(p, c + Vector3(a, y0, 0.95), c + Vector3(a + 0.37, y1, 0.95), c + Vector3(a + 0.37, y1, -0.95), c + Vector3(a, y0, -0.95), s, Houses.FLAT, false, true)
		_quad(p, c + Vector3(a, y0 - 0.02, -0.95), c + Vector3(a + 0.37, y1 - 0.02, -0.95), c + Vector3(a + 0.37, y1 - 0.02, 0.95), c + Vector3(a, y0 - 0.02, 0.95), s.darkened(0.3), Houses.FLAT, false, true)
	_box(p, c + Vector3(-0.7, 0, -0.5), c + Vector3(0.7, 0.16, 0.5), col.darkened(0.2), Houses.FLAT, "b")

static func _dome(p: Houses.Pen, c: Vector3, r: float, col: Color, wall: Color) -> void:
	const N := 14
	var rows := [[1.06, 0.0, wall], [1.06, 0.34, wall.lightened(0.1)], [1.0, 0.36, col], [1.03, 0.62, col.lightened(0.06)], [0.93, 0.98, col], [0.72, 1.30, col.lightened(0.06)], [0.42, 1.54, col], [0.12, 1.68, col.lightened(0.1)], [0.05, 1.98, Color("#d9a83a")], [0.0, 2.1, Color("#d9a83a")]]
	for k in rows.size() - 1:
		for i in N:
			var a := TAU * i / N
			var b := TAU * (i + 1) / N
			var ra: float = rows[k][0] * r
			var rb: float = rows[k + 1][0] * r
			var ya: float = rows[k][1] if k < 2 else 0.36 + (float(rows[k][1]) - 0.36) * r * 0.72
			var yb: float = rows[k + 1][1] if k < 1 else 0.36 + (float(rows[k + 1][1]) - 0.36) * r * 0.72
			_quad(p, c + Vector3(cos(b) * ra, ya, sin(b) * ra), c + Vector3(cos(a) * ra, ya, sin(a) * ra), c + Vector3(cos(a) * rb, yb, sin(a) * rb), c + Vector3(cos(b) * rb, yb, sin(b) * rb), (rows[k][2] as Color).darkened(0.05 * (i % 2)), Houses.PLASTER if k < 2 else Houses.FLAT, false, true)

## Like Pen.quad and Pen.box, but with every face looking outwards, so that the sun reaches the top of a flat roof.
static func _quad(p: Houses.Pen, a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color, tex: Array, along := false, plain := false) -> void: p.quad(d, c, b, a, col, tex, along, plain)

static func _box(p: Houses.Pen, a: Vector3, h: Vector3, col: Color, tex: Array, skip := "b", along := false) -> void:
	_quad(p, Vector3(a.x, a.y, h.z), Vector3(h.x, a.y, h.z), Vector3(h.x, h.y, h.z), Vector3(a.x, h.y, h.z), col, tex, along)
	_quad(p, Vector3(h.x, a.y, a.z), Vector3(a.x, a.y, a.z), Vector3(a.x, h.y, a.z), Vector3(h.x, h.y, a.z), col, tex, along)
	_quad(p, Vector3(a.x, a.y, a.z), Vector3(a.x, a.y, h.z), Vector3(a.x, h.y, h.z), Vector3(a.x, h.y, a.z), col, tex, along)
	_quad(p, Vector3(h.x, a.y, h.z), Vector3(h.x, a.y, a.z), Vector3(h.x, h.y, a.z), Vector3(h.x, h.y, h.z), col, tex, along)
	_quad(p, Vector3(a.x, h.y, h.z), Vector3(h.x, h.y, h.z), Vector3(h.x, h.y, a.z), Vector3(a.x, h.y, a.z), col, tex, along)
	if not "b" in skip: _quad(p, Vector3(a.x, a.y, a.z), Vector3(h.x, a.y, a.z), Vector3(h.x, a.y, h.z), Vector3(a.x, a.y, h.z), col, tex, along)
