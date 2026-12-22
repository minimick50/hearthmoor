class_name CharModel
extends Node3D
## A jointed character. Animations are poses worked out in code, so any new monster only needs named parts:
## people use torso, head, armL/R, foreL/R, legL/R, shinL/R. Animals use body, head, leg0-7, tail, wingL/R.

const OPTIONAL := ["hair", "hair_long", "beard", "ears", "helm", "coif", "wizhat", "crown", "plate", "cape", "pauldronL", "pauldronR", "gloveL", "gloveR", "kneeL", "kneeR", "skirt"]
var parts: Dictionary = {}
var rest: Dictionary = {}
var surfaces: Dictionary = {}
var colors: Dictionary = {}
var humanoid := false
var moving := false
var run := false
var loop_anim := ""
var shot := ""
var shot_t := 0.0
var shot_len := 0.6
var t := 0.0
var floaty := false
var dead := false
var bow := false
var weapon_node: MeshInstance3D
var shield_node: MeshInstance3D
var root: Node3D

func setup(model: String) -> void:
	root = Models.scene("res://assets/models/char_%s.glb" % model).instantiate()
	add_child(root)
	_index(root)
	humanoid = parts.has("hips")
	for o: String in OPTIONAL: if parts.has(o): parts[o].visible = false
	t = randf() * 10.0

func _index(n: Node) -> void:
	if n is Node3D and n != root:
		var key := String(n.name)
		parts[key] = n
		rest[key] = n.transform
		if n is MeshInstance3D:
			n.mesh = Models.display_mesh(n.mesh)
			for i in n.mesh.get_surface_count():
				var m: Material = n.mesh.surface_get_material(i)
				var mn := m.resource_name if m else "vc"
				if mn == "vc": n.set_surface_override_material(i, Models.base_material())
				else:
					if not surfaces.has(mn): surfaces[mn] = []
					surfaces[mn].append([n, i])
					n.set_surface_override_material(i, Models.tinted(Color("#888888")))
	for c in n.get_children(): _index(c)

func tint(mat: String, col: Color) -> void:
	colors[mat] = col
	for s: Array in surfaces.get(mat, []): s[0].set_surface_override_material(s[1], Models.tinted(col))

func show_part(id: String, on := true) -> void: if parts.has(id): parts[id].visible = on

func apply_look(look: Dictionary) -> void:
	for k: String in look:
		if look[k] is String and String(look[k]).begins_with("#"): tint(k, Color(look[k]))
	for s: String in look.get("show", []): show_part(s)
	hold(look.get("weapon", ""), look.get("shield", ""))

func hold(weapon: String, shield: String) -> void:
	if not parts.has("handR"): return
	if weapon_node: weapon_node.queue_free(); weapon_node = null
	if shield_node: shield_node.queue_free(); shield_node = null
	bow = false
	if weapon != "":
		weapon_node = MeshInstance3D.new()
		weapon_node.mesh = Models.item(weapon)
		bow = String(DB.items[weapon].model).ends_with("bow")
		if bow:
			parts["handL"].add_child(weapon_node)
			weapon_node.transform.basis = Basis(Vector3(0, -1, 0), Vector3(0, 0, 1), Vector3(-1, 0, 0))
		else:
			parts["handR"].add_child(weapon_node)
			weapon_node.rotation.x = deg_to_rad(55 if DB.items[weapon].model != "staff" else 15)
	if shield != "":
		shield_node = MeshInstance3D.new()
		shield_node.mesh = Models.item(shield)
		parts["foreL"].add_child(shield_node)
		shield_node.position = Vector3(0.1, -0.16, 0.08)
		shield_node.rotation.y = deg_to_rad(55)

## Shows the gear the player is wearing.
func wear(equip: Dictionary, look: Dictionary) -> void:
	for o: String in OPTIONAL: show_part(o, false)
	for k in ["skin", "hair", "shirt", "legs", "feet"]: tint(k, Color(look[k]))
	var hat: String = equip.head.id if equip.has("head") else ""
	if hat != "":
		var kind: String = DB.items[hat].model
		show_part(kind); tint("head", Color(DB.items[hat].col))
		if kind == "wizhat": show_part(look.style)
	else: show_part(look.style)
	if look.get("beard", false) and (hat == "" or DB.items[hat].model != "helm"): show_part("beard")
	if equip.has("body"):
		var b: Dictionary = DB.items[equip.body.id]
		tint("shirt", Color(b.col))
		if b.model == "platebody":
			tint("plate", Color(b.col)); show_part("plate"); show_part("pauldronL"); show_part("pauldronR")
	if equip.has("legs"):
		var l: Dictionary = DB.items[equip.legs.id]
		tint("legs", Color(l.col))
		if l.model == "platelegs": show_part("kneeL"); show_part("kneeR")
		if l.model == "robeskirt": show_part("skirt")
	if equip.has("hands"): tint("hands", Color(DB.items[equip.hands.id].col)); show_part("gloveL"); show_part("gloveR")
	if equip.has("feet"): tint("feet", Color(DB.items[equip.feet.id].col))
	if equip.has("cape"): tint("cape", Color(DB.items[equip.cape.id].col)); show_part("cape")
	hold(equip.weapon.id if equip.has("weapon") else "", equip.shield.id if equip.has("shield") else "")

func play(anim: String, length := 0.6) -> void:
	shot = anim
	shot_t = 0.0
	shot_len = length

func _rot(part: String, x := 0.0, y := 0.0, z := 0.0) -> void:
	if parts.has(part): parts[part].transform = rest[part] * Transform3D(Basis.from_euler(Vector3(deg_to_rad(x), deg_to_rad(y), deg_to_rad(z))), Vector3.ZERO)

func _process(delta: float) -> void:
	if not is_visible_in_tree(): return
	t += delta
	if shot != "":
		shot_t += delta
		if shot_t >= shot_len and shot != "death": shot = ""
	if humanoid: _pose_human()
	else: _pose_animal()

func _pose_human() -> void:
	var y := 0.0
	var tilt := 0.0
	var a := {"armL": [0.0, 0.0, 4.0], "armR": [0.0, 0.0, -4.0], "foreL": [-12.0, 0.0, 0.0], "foreR": [-12.0, 0.0, 0.0], "torso": [0.0, 0.0, 0.0], "head": [0.0, 0.0, 0.0], "legL": [0.0, 0.0, 0.0], "legR": [0.0, 0.0, 0.0], "shinL": [0.0, 0.0, 0.0], "shinR": [0.0, 0.0, 0.0], "cape": [6.0, 0.0, 0.0]}
	if moving:
		var sp := 11.0 if run else 7.0
		var amp := 42.0 if run else 27.0
		var s := sin(t * sp)
		a.legL[0] = s * amp; a.legR[0] = -s * amp
		a.shinL[0] = maxf(0.0, cos(t * sp)) * amp * 1.1; a.shinR[0] = maxf(0.0, -cos(t * sp)) * amp * 1.1
		a.armL[0] = -s * amp * 0.8; a.armR[0] = s * amp * 0.8
		if run: a.foreL[0] = -70.0; a.foreR[0] = -70.0; a.torso[0] = 8.0
		y = absf(cos(t * sp)) * 0.04
		a.cape[0] = 28.0 if run else 15.0
	else:
		a.torso[0] = sin(t * 1.6) * 1.2
		a.head[1] = sin(t * 0.5) * 8.0
	var anim := shot if shot != "" else ("" if moving else loop_anim)
	var k := shot_t / shot_len if shot != "" else fposmod(t, 1.2) / 1.2
	match anim:
		"slash":
			var q := sin(minf(k * 1.4, 1.0) * PI)
			a.armR = [lerpf(-150, -20, smoothstep(0.15, 0.6, k)), 0.0, -14.0]; a.foreR[0] = -20.0; a.torso[1] = lerpf(25, -30, smoothstep(0.1, 0.6, k)); a.legL[0] = -18.0 * q; a.legR[0] = 14.0 * q
		"stab":
			var q := sin(k * PI)
			a.armR = [-85.0 * q, 0.0, 0.0]; a.foreR[0] = -60.0 + 55.0 * q; a.torso[1] = -22.0 * q
		"bow":
			a.armL = [-90.0, 0.0, 0.0]; a.foreL[0] = 0.0; a.torso[1] = -35.0; a.armL[1] = 35.0; a.armR = [-88.0, -20.0, 0.0]; a.foreR[0] = -90.0 if k < 0.6 else -120.0; a.head[1] = 30.0
		"cast":
			var q := sin(k * PI)
			a.armR = [-150.0 * q, 0.0, 0.0]; a.armL = [-120.0 * q, 0.0, 10.0]; a.head[0] = -10.0 * q
		"chop":
			var q := smoothstep(0.35, 0.55, k) - smoothstep(0.7, 1.0, k)
			a.torso[1] = lerpf(48, -22, q); a.armR = [-72.0, -20.0, -20.0]; a.armL = [-70.0, -40.0, 0.0]; a.foreR[0] = -30.0; a.foreL[0] = -40.0; a.legL[0] = -10.0
		"mine", "smith", "rake":
			var q := smoothstep(0.35, 0.55, k) - smoothstep(0.7, 1.0, k)
			a.armR = [lerpf(-165, -45, q), 0.0, 0.0]; a.foreR[0] = -20.0; a.torso[0] = 14.0 * q
			if anim != "smith": a.armL = [lerpf(-160, -45, q), -12.0, 0.0]; a.foreL[0] = -25.0
		"fish":
			a.armR = [-62.0 + sin(t * 2.0) * 4.0, 0.0, 0.0]; a.armL = [-52.0, -16.0, 0.0]; a.foreL[0] = -40.0
		"craft":
			a.armR = [-42.0, -14.0 + sin(t * 9.0) * 8.0, 0.0]; a.armL = [-42.0, 14.0, 0.0]; a.foreR[0] = -62.0 + sin(t * 9.0) * 12.0; a.foreL[0] = -62.0; a.head[0] = 18.0
		"use":
			var q := sin(k * PI)
			a.armR = [-70.0 * q, 0.0, 0.0]; a.armL = [-70.0 * q, 0.0, 0.0]; a.torso[0] = 8.0 * q
		"bend":
			var q := sin(k * PI)
			a.torso[0] = 58.0 * q; a.armR[0] = -60.0 * q; a.armL[0] = -40.0 * q; a.legL[0] = -30.0 * q; a.shinL[0] = 40.0 * q; a.legR[0] = 8.0 * q; a.shinR[0] = 30.0 * q; y = -0.16 * q
		"pray":
			a.armR = [-60.0, -20.0, 0.0]; a.armL = [-60.0, 20.0, 0.0]; a.foreR[0] = -70.0; a.foreL[0] = -70.0; a.head[0] = 28.0
		"eat": a.armR = [-60.0, -20.0, 0.0]; a.foreR[0] = -115.0
		"block":
			var q := sin(k * PI)
			a.armL = [-60.0 * q, -20.0 * q, 0.0]; a.foreL[0] = -50.0; a.torso[0] = -10.0 * q
		"jump":
			y = sin(k * PI) * 0.7; a.legL[0] = -50.0; a.legR[0] = 25.0; a.armL[0] = -120.0; a.armR[0] = -120.0
		"climb":
			var s := sin(t * 9.0)
			a.armL[0] = -140.0 + s * 30.0; a.armR[0] = -140.0 - s * 30.0; a.legL[0] = -30.0 - s * 25.0; a.legR[0] = -30.0 + s * 25.0; a.shinL[0] = 40.0; a.shinR[0] = 40.0
		"crawl": tilt = 80.0; y = -0.45; a.armL[0] = -150.0 + sin(t * 8.0) * 25.0; a.armR[0] = -150.0 - sin(t * 8.0) * 25.0; a.head[0] = -50.0
		"balance": a.armL = [0.0, 0.0, 80.0 + sin(t * 4.0) * 10.0]; a.armR = [0.0, 0.0, -80.0 + sin(t * 4.0) * 10.0]
		"stun": a.torso[2] = sin(t * 14.0) * 10.0; a.head[2] = sin(t * 14.0 + 1.0) * 16.0; a.armL[0] = -70.0; a.armR[0] = -70.0; a.foreL[0] = -100.0; a.foreR[0] = -100.0
		"cheer": a.armL[0] = -165.0 + sin(t * 12.0) * 12.0; a.armR[0] = -165.0 - sin(t * 12.0) * 12.0; y = absf(sin(t * 8.0)) * 0.15
		"death": tilt = -90.0 * smoothstep(0.0, 0.8, k); y = -0.05 * k
	for p: String in a: _rot(p, a[p][0], a[p][1], a[p][2])
	if floaty: y += 0.12 + sin(t * 2.2) * 0.07
	root.position.y = y
	root.rotation.x = deg_to_rad(tilt)

func _pose_animal() -> void:
	var y := 0.0
	var s := sin(t * 10.0) * (28.0 if moving else 0.0)
	for i in 8:
		var ph := 1.0 if (i % 2 == 0) == (i < 4) else -1.0
		if parts.has("leg4"): _rot("leg%d" % i, s * 0.35 * ph, s * 0.6 * ph, 0.0)
		else: _rot("leg%d" % i, s * (1.0 if i in [0, 3] else -1.0))
	var hx := sin(t * 1.3) * 4.0
	var bx := 0.0
	var lunge := 0.0
	if shot != "" and shot != "death" and shot != "block":
		lunge = sin(clampf(shot_t / shot_len, 0, 1) * PI)
		hx = -26.0 * lunge; bx = -6.0 * lunge
	_rot("body", bx, 0, 0)
	_rot("head", hx, sin(t * 0.7) * 10.0, 0)
	_rot("tail", 0, sin(t * 3.0) * 18.0, 0)
	var flap := sin(t * (9.0 if lunge > 0 else 2.0)) * 14.0
	if floaty: flap = 25.0 + sin(t * 15.0) * 50.0; y = sin(t * 1.7) * 0.18
	_rot("wingL", 0, 0, flap); _rot("wingR", 0, 0, -flap)
	root.position = Vector3(0, y, lunge * 0.25)
	root.rotation.z = deg_to_rad(90.0 * smoothstep(0.0, 0.8, shot_t / shot_len)) if shot == "death" else 0.0
