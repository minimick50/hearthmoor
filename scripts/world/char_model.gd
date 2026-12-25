class_name CharModel
extends Node3D
## A person, animal or monster.
## People are one dressed mesh on a skeleton (see people.gd) and move with the key poses in data/anims.json.
## Animals and the older monsters are jointed parts: body, head, leg0-7, tail, wingL/R, or torso, head, armL/R and so on.

const OPTIONAL := ["hair", "hair_long", "beard", "ears", "helm", "coif", "wizhat", "crown", "plate", "cape", "pauldronL", "pauldronR", "gloveL", "gloveR", "kneeL", "kneeR", "skirt"]
## How each kind of weapon is carried: stance, attacks in turn, turn of the weapon in the hand.
const CARRY := {
	"": ["none", ["punch", "punch", "kick"], 0.0], "sword": ["one", ["slash", "slash_back"], 78.0], "dagger": ["one", ["stab", "slash"], 78.0], "toasting_fork": ["one", ["stab", "stab", "slash"], 78.0], "bedpost": ["one", ["smash", "slash"], 80.0], "greatsword": ["two", ["two_slash", "two_smash"], 70.0], "battleaxe": ["two", ["two_smash", "two_slash"], 70.0],
	"carver": ["one", ["slash", "slash_back"], 78.0], "paring": ["one", ["stab", "slash"], 78.0], "cleaver": ["one", ["smash", "slash"], 80.0], "breadknife": ["two", ["two_slash", "two_slash"], 70.0], "skewer": ["one", ["throw"], 78.0],
	"axe": ["one", ["smash", "slash"], 80.0], "pickaxe": ["one", ["smash", "smash"], 80.0], "hammer": ["one", ["smash", "slash"], 80.0], "staff": ["staff", ["two_smash", "jab"], 90.0], "shortbow": ["bow", ["bow"], 0.0], "longbow": ["bow", ["bow"], 0.0],
	"harpoon": ["staff", ["jab"], 90.0], "rake": ["staff", ["two_smash"], 90.0], "spade": ["one", ["smash"], 20.0], "fishing_rod": ["one", ["smash"], 62.0], "bfnet": ["staff", ["smash"], 90.0], "hopper": ["one", ["throw"], 60.0], "saw": ["one", ["slash"], 60.0]}
## Work loops that look different with another tool in the hand.
const LOOPS := {"fish": {"net": "fish_net", "lobster_pot": "fish_net", "harpoon": "fish_harpoon"}, "smith": {"saw": "saw"}, "bend": {"": "plant"}, "rake": {"spade": "dig"}}
## The paint that an animal has when nobody says otherwise.
const PAINT := {"wool": "#b8483e", "hide": "#b5682f", "body": "#888888", "wing": "#888888"}
const FIDGETS := ["fidget_look", "fidget_look", "fidget_hips", "fidget_scratch", "fidget_stretch"]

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
var thrifty := false
var dead := false
var bow := false
var weapon_node: MeshInstance3D
## What is in the hands, how many movements have been played, and which was the last.
var held: Array = ["", ""]
var plays := 0
var played := ""
var shield_node: MeshInstance3D
var root: Node3D
# people only
var sk: Skeleton3D
## An animal is one mesh with a bone for each of its parts. frame holds the bones, and part_bone says which is which.
var frame: Skeleton3D
var part_bone: Dictionary = {}
static var _joined: Dictionary = {}
## How many of those who are not close by may be posed in one picture, and how many are left of them in this one.
const AT_ONCE := 14
static var _turns := 0
static var _turn_of := -1
var body: MeshInstance3D
var outfit: Array = []
var bone: Dictionary = {}
var now: Dictionary = {}
var weapon_kind := ""
var stance := "none"
var talking := false
var swing := 0
var fidget_in := randf_range(6.0, 24.0)
var lazy := 0.0
var grazes := false
var graze_t := randf_range(-20.0, 0.0)
var build: Dictionary = {}
var drop := 0.0
var rolled := 0.0
var boiling := 1.0

func setup(model: String) -> void:
	t = randf() * 10.0
	if model == "human":
		sk = People.skeleton()
		root = sk
		add_child(sk)
		for i in sk.get_bone_count(): bone[StringName(sk.get_bone_name(i))] = i
		body = MeshInstance3D.new()
		sk.add_child(body)
		body.skin = People.skin
		body.skeleton = NodePath("..")
		humanoid = true
		return
	if model != "person":
		_join(model)
		humanoid = part_bone.has("hips")
		if humanoid: People.ready()
		return
	root = Models.scene("res://assets/models/char_%s.glb" % model).instantiate()
	add_child(root)
	_index(root)
	humanoid = parts.has("hips")
	for o: String in OPTIONAL: if parts.has(o): parts[o].visible = false
	if humanoid: People.ready()

## The parts of an animal come as five to twenty small meshes. They are put together once for each kind, or each part would have to be drawn by itself.
func _join(model: String) -> void:
	if not _joined.has(model): _joined[model] = _plan(model)
	var made: Dictionary = _joined[model]
	frame = Skeleton3D.new()
	for i in made.names.size():
		frame.add_bone(made.names[i])
		if made.up[i] >= 0: frame.set_bone_parent(i, made.up[i])
		frame.set_bone_rest(i, made.rest[i])
		frame.set_bone_pose(i, made.rest[i])
		part_bone[made.names[i]] = i
		rest[made.names[i]] = made.rest[i]
	root = frame
	add_child(frame)
	body = MeshInstance3D.new()
	body.mesh = made.mesh
	body.skin = made.skin
	frame.add_child(body)
	body.skeleton = NodePath("..")
	for i in made.mats.size():
		var mn: String = made.mats[i]
		surfaces[mn] = [[body, i]]
		body.set_surface_override_material(i, Models.base_material() if mn == "vc" else (Models.tinted(Color.WHITE, true) if mn == "glow" else Models.tinted(Color(PAINT.get(mn, "#888888")))))

static func _plan(model: String) -> Dictionary:
	var top: Node = Models.scene("res://assets/models/char_%s.glb" % model).instantiate()
	var out := {"names": [], "up": [], "rest": [], "mats": [], "skin": Skin.new(), "mesh": ArrayMesh.new()}
	var heaps: Dictionary = {}
	_gather(top, -1, Transform3D.IDENTITY, out, heaps)
	for mn: String in heaps:
		var a := []; a.resize(Mesh.ARRAY_MAX)
		for k: int in heaps[mn]: a[k] = heaps[mn][k]
		out.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		out.mats.append(mn)
	top.free()
	return out

static func _gather(n: Node, up: int, at: Transform3D, out: Dictionary, heaps: Dictionary) -> void:
	for c: Node in n.get_children():
		if not c is Node3D: continue
		var i: int = out.names.size()
		var here: Transform3D = at * c.transform
		out.names.append(String(c.name)); out.up.append(up); out.rest.append(c.transform)
		out.skin.add_bind(i, here.affine_inverse())
		if c is MeshInstance3D: for s in c.mesh.get_surface_count():
			var m: Material = c.mesh.surface_get_material(s)
			var mn := m.resource_name if m else "vc"
			if not heaps.has(mn): heaps[mn] = {Mesh.ARRAY_VERTEX: PackedVector3Array(), Mesh.ARRAY_NORMAL: PackedVector3Array(), Mesh.ARRAY_COLOR: PackedColorArray(), Mesh.ARRAY_TEX_UV: PackedVector2Array(), Mesh.ARRAY_BONES: PackedInt32Array(), Mesh.ARRAY_WEIGHTS: PackedFloat32Array(), Mesh.ARRAY_INDEX: PackedInt32Array()}
			var h: Dictionary = heaps[mn]
			var a: Array = c.mesh.surface_get_arrays(s)
			var from: int = h[Mesh.ARRAY_VERTEX].size()
			var count: int = a[Mesh.ARRAY_VERTEX].size()
			var paint := PackedColorArray(); var uv := PackedVector2Array()
			if a[Mesh.ARRAY_COLOR] != null: paint = a[Mesh.ARRAY_COLOR]
			else: paint.resize(count); paint.fill(Color.WHITE)
			if a[Mesh.ARRAY_TEX_UV] != null: uv = a[Mesh.ARRAY_TEX_UV]
			else: uv.resize(count)
			var ix := PackedInt32Array(range(count)) if a[Mesh.ARRAY_INDEX] == null else (a[Mesh.ARRAY_INDEX] as PackedInt32Array).duplicate()
			for k in ix.size(): ix[k] += from
			var bones := PackedInt32Array(); bones.resize(count * 4)
			var weights := PackedFloat32Array(); weights.resize(count * 4)
			for k in count: bones[k * 4] = i; weights[k * 4] = 1.0
			h[Mesh.ARRAY_VERTEX] += here * (a[Mesh.ARRAY_VERTEX] as PackedVector3Array)
			h[Mesh.ARRAY_NORMAL] += Transform3D(here.basis.orthonormalized(), Vector3.ZERO) * (a[Mesh.ARRAY_NORMAL] as PackedVector3Array)
			h[Mesh.ARRAY_COLOR] += paint; h[Mesh.ARRAY_TEX_UV] += uv; h[Mesh.ARRAY_BONES] += bones; h[Mesh.ARRAY_WEIGHTS] += weights; h[Mesh.ARRAY_INDEX] += ix
		_gather(c, i, here, out, heaps)

## Turns one part of an animal away from how it was made.
func _turn(part: String, b: Basis) -> void:
	if frame != null: frame.set_bone_pose(part_bone[part], rest[part] * Transform3D(b, Vector3.ZERO))
	else: parts[part].transform = rest[part] * Transform3D(b, Vector3.ZERO)

func _has(part: String) -> bool: return part_bone.has(part) or parts.has(part)

func _index(n: Node) -> void:
	if n is Node3D and n != root:
		var key := String(n.name)
		parts[key] = n
		rest[key] = n.transform
		if n is MeshInstance3D:
			for i in n.mesh.get_surface_count():
				var m: Material = n.mesh.surface_get_material(i)
				var mn := m.resource_name if m else "vc"
				if not surfaces.has(mn): surfaces[mn] = []
				surfaces[mn].append([n, i])
				n.set_surface_override_material(i, Models.base_material() if mn == "vc" else (Models.tinted(Color.WHITE, true) if mn == "glow" else Models.tinted(Color(PAINT.get(mn, "#888888")))))
	for c in n.get_children(): _index(c)

func tint(mat: String, col: Color) -> void:
	colors[mat] = col.to_html(false)
	if sk != null: _dress(); return
	for s: Array in surfaces.get(mat, []): s[0].set_surface_override_material(s[1], Models.tinted(col, mat == "glow"))

func show_part(id: String, on := true) -> void: if parts.has(id): parts[id].visible = on

func _dress() -> void: if not outfit.is_empty(): body.mesh = People.compose(outfit, colors)

func apply_look(look: Dictionary) -> void:
	if look.has("variants"):
		var pick: Dictionary = look.variants[randi() % look.variants.size()]
		look = look.merged(pick, true)
	if sk != null:
		for k: String in look: if look[k] is String and String(look[k]).begins_with("#"): colors[k] = String(look[k]).trim_prefix("#")
		if not colors.has("trim"): colors["trim"] = Color(look.get("trim", Color(look.get("shirt", "#888888")).lightened(0.35).to_html(false))).to_html(false)
		outfit = People.outfit(look)
		shape(look.get("build", {}))
		_dress()
	else:
		for k: String in look: if look[k] is String and String(look[k]).begins_with("#"): tint(k, Color(look[k]))
		for s: String in look.get("show", []): show_part(s)
	hold(look.get("weapon", ""), look.get("shield", ""))

## Changes the build: {bone: [x, y, z]} makes that part bigger or smaller without changing what hangs from it. "lean" bends the back.
func shape(b: Dictionary) -> void:
	build = b
	if sk == null: return
	drop = 0.425 * (1.0 - float(b.get("legL", [1, 1, 1])[1])) + 0.395 * (1.0 - float(b.get("shinL", [1, 1, 1])[1]))
	for i in sk.get_bone_count():
		var up := sk.get_bone_parent(i)
		var mine: Array = b.get(sk.get_bone_name(i), [1, 1, 1])
		var par: Array = b.get(sk.get_bone_name(up), [1, 1, 1]) if up >= 0 else [1, 1, 1]
		sk.set_bone_pose_scale(i, Vector3(float(mine[0]) / float(par[0]), float(mine[1]) / float(par[1]), float(mine[2]) / float(par[2])))

func hold(weapon: String, shield: String) -> void:
	held = [weapon, shield]
	for n: Node in [weapon_node, shield_node]:
		if n: (n.get_parent() if sk != null or frame != null else n).queue_free()
	weapon_node = null
	shield_node = null
	bow = false
	weapon_kind = String(DB.items[weapon].model) if weapon != "" else ""
	stance = CARRY.get(weapon_kind, ["one"])[0]
	bow = weapon_kind.ends_with("bow")
	if weapon != "" and (sk != null or _has("handR")):
		weapon_node = MeshInstance3D.new()
		weapon_node.mesh = Models.item(weapon)
		_on_hand("handL" if bow else "handR").add_child(weapon_node)
		if sk != null:
			weapon_node.position = Vector3(-0.018 if bow else 0.018, -0.088, -0.010)
			weapon_node.basis = Basis(Vector3(0, -1, 0), Vector3(0, 0, 1), Vector3(-1, 0, 0)) if bow else Basis(Vector3.RIGHT, deg_to_rad(CARRY.get(weapon_kind, ["", [], 80.0])[2]))
		elif bow: weapon_node.transform.basis = Basis(Vector3(0, -1, 0), Vector3(0, 0, 1), Vector3(-1, 0, 0))
		else: weapon_node.rotation.x = deg_to_rad(CARRY.get(weapon_kind, ["", [], 80.0])[2])
	if shield != "" and (sk != null or _has("foreL")):
		shield_node = MeshInstance3D.new()
		shield_node.mesh = Models.item(shield)
		_on_hand("foreL").add_child(shield_node)
		if sk != null:
			# Upright and facing forward and to the left while the arm is in its carrying pose.
			var st: Dictionary = People.stances.shield
			var arm := Basis.from_euler((st.armL as Vector3) * (PI / 180.0)) * Basis.from_euler((st.foreL as Vector3) * (PI / 180.0))
			shield_node.basis = arm.inverse() * Basis(Vector3.UP, deg_to_rad(34))
			shield_node.position = Vector3(0, -0.15, 0) + arm.inverse() * Vector3(0.055, 0.02, 0.075)
		else:
			shield_node.position = Vector3(0.1, -0.16, 0.08)
			shield_node.rotation.y = deg_to_rad(55)

## Something in the left hand that is not a shield: over the head, or hanging down with a light in it. "" puts it away.
var carrying := ""
var _carried: Node3D
const ALOFT := {"over": {&"armL": Vector3(-34, 12, 10), &"foreL": Vector3(-104, 6, 0)}, "life_tray": {&"armL": Vector3(-158, 0, 16), &"foreL": Vector3(-26, 0, 14)}, "life_lantern": {&"armL": Vector3(-30, 4, 14), &"foreL": Vector3(-38, 0, 0)}}
func carry(what: String) -> void:
	if what == carrying or sk == null: return
	carrying = what
	if is_instance_valid(_carried): _carried.queue_free()
	_carried = null
	if what == "": return
	var a: Dictionary = ALOFT.get(what, ALOFT.over)
	var m := MeshInstance3D.new()
	m.mesh = Models.prop(what)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Straight up, whatever the arm is doing.
	m.basis = (Basis.from_euler((a[&"armL"] as Vector3) * (PI / 180.0)) * Basis.from_euler((a[&"foreL"] as Vector3) * (PI / 180.0))).inverse()
	# What is over the head leans in, so that it is over the head.
	if what != "life_lantern": m.basis = m.basis * Basis.from_euler(Vector3(-0.10, 0.0, 0.0 if what == "life_tray" else 0.30))
	else: m.scale = Vector3.ONE * 1.35
	m.position = Vector3(0, -0.088, 0)
	_carried = _on_hand("handL")
	_carried.add_child(m)
	if what == "life_lantern":
		var halo := Life.halo()
		halo.position = m.position + m.basis * Vector3(0, -0.17, 0)
		_carried.add_child(halo)

## A scarf, for the snow.
var wrapped := false
var lent := false
func wrap_up(on: bool, col: String) -> void:
	if on == wrapped or sk == null: return
	wrapped = on
	if on:
		# Somebody who already has something round their neck keeps it.
		if outfit.any(func(p: Variant) -> bool: return str(p) in ["scarf", "mantle", "hood", "plate"]): return
		outfit = outfit + ["scarf"]
		colors["scarf"] = col
		lent = true
	elif lent: outfit.pop_back(); lent = false
	_dress()

func _on_hand(at: String) -> Node3D:
	if sk == null and frame == null: return parts[at]
	var b := BoneAttachment3D.new()
	(sk if sk != null else frame).add_child(b)
	b.bone_name = at
	return b

## Shows the gear the player is wearing.
func wear(equip: Dictionary, look: Dictionary) -> void:
	var d := People.dressed(equip, look)
	outfit = d[0]
	colors = {}
	for k: String in d[1]: colors[k] = String(d[1][k]).trim_prefix("#")
	_dress()
	hold(equip.weapon.id if equip.has("weapon") else "", equip.shield.id if equip.has("shield") else "")

func play(anim: String, length := 0.6) -> void:
	plays += 1
	played = anim
	if humanoid:
		var c: Array = CARRY.get(weapon_kind, ["one", ["slash"], 80.0])
		if anim in ["slash", "stab", "attack"]:
			anim = c[1][swing % c[1].size()]
			swing += 1
		elif anim == "cast" and weapon_kind == "staff": anim = "staff_cast"
		elif anim == "block" and shield_node != null: anim = "block_shield"
		elif anim == "block" and weapon_kind == "": anim = "hurt"
		if People.anims.has(anim): length = maxf(length, People.anims[anim].len)
	shot = anim
	shot_t = 0.0
	shot_len = length

func _process(delta: float) -> void:
	if not is_visible_in_tree(): return
	# Whoever looks small moves in fewer steps, and whoever is out of the picture in fewer still. Nobody can see the difference, and it saves a lot of work in a browser.
	lazy += delta
	var step := _step()
	if lazy < step: return
	# When the computer is behind, everybody would be due in every picture, which would keep it behind. So only so many go at once, and the rest wait a little longer.
	if step > 0.0:
		var now_at := Engine.get_process_frames()
		if now_at != _turn_of: _turn_of = now_at; _turns = AT_ONCE
		if _turns <= 0 and lazy < step * 4.0: return
		_turns -= 1
	delta = lazy
	lazy = 0.0
	t += delta
	if shot != "":
		shot_t += delta
		if shot_t >= shot_len and shot != "death": shot = ""
	if humanoid: _pose_person(delta)
	else: _pose_animal(delta)

func _step() -> float:
	var cam: Camera3D = Game.hud.main.cam if Game.hud != null and Game.hud.main != null else null
	if cam == null or not cam.is_inside_tree() or Game.player == null or Game.player.model == self: return 0.0
	var d := global_position.distance_to(cam.global_position)
	if d > 6.0 and not cam.is_position_in_frustum(global_position + Vector3.UP * 0.8): return 0.2
	if shot != "": return 0.0 if d < 28.0 else 0.04
	return 0.0 if d < 15.0 else (0.03 if d < 21.0 else (0.045 if d < 30.0 else 0.11))

# ---------------------------------------------------------------- people
static func sample(anim: Dictionary, k: float) -> Dictionary:
	var ks: Array = anim.keys
	var i := 0
	while i < ks.size() - 2 and k > ks[i + 1][0]: i += 1
	var a: Array = ks[i]
	var b: Array = ks[i + 1]
	var f := clampf((k - a[0]) / maxf(0.0001, b[0] - a[0]), 0.0, 1.0)
	return {"a": a[1], "b": b[1], "f": f * f * (3.0 - 2.0 * f)}

func _pose_person(delta: float) -> void:
	var base: Dictionary = People.stances[stance]
	var name_ := ""
	var k := 0.0
	var quick := 14.0
	if shot != "" and People.anims.has(shot): name_ = shot; k = clampf(shot_t / shot_len, 0.0, 1.0); quick = 32.0
	elif moving:
		name_ = ("run_" if run else "walk_") + stance
		k = fposmod(t / float(People.anims[name_].len), 1.0)
		quick = 22.0
	elif loop_anim != "":
		name_ = LOOPS.get(loop_anim, {}).get(weapon_kind, loop_anim)
		if not People.anims.has(name_): name_ = "idle_none"
		k = fposmod(t / float(People.anims[name_].len), 1.0)
		quick = 26.0
	else:
		name_ = "idle_" + stance
		k = fposmod(t / float(People.anims[name_].len), 1.0)
		fidget_in -= delta
		if fidget_in <= 0.0 and stance in ["none", "one"]:
			fidget_in = randf_range(9.0, 30.0)
			play(FIDGETS.pick_random(), 2.0)
	if sk == null: _pose_loose(base, name_, k, quick, delta); return
	var shielded := shield_node != null and shot == "" and loop_anim == ""
	if name_ != _plan_of or stance != _plan_in or shielded != _plan_shield:
		_plan_of = name_; _plan_in = stance; _plan_shield = shielded
		_plan_now = _worked_out(name_, shielded)
	var times: PackedFloat32Array = _plan_now[0]
	var i := 0
	var last := times.size() - 2
	while i < last and k > times[i + 1]: i += 1
	var f := clampf((k - times[i]) / maxf(0.0001, times[i + 1] - times[i]), 0.0, 1.0)
	f = f * f * (3.0 - 2.0 * f)
	var from: PackedVector3Array = _plan_now[1][i]
	var to: PackedVector3Array = _plan_now[1][i + 1]
	var n := from.size() - 2
	var ease := 1.0 - exp(-delta * quick)
	var extra: bool = (carrying != "" and shot == "" and loop_anim == "") or talking or build.has("lean")
	if joints.is_empty():
		joints.resize(n)
		for b in n: joints[b] = _extra(b, from[b].lerp(to[b], f)) if extra else from[b].lerp(to[b], f)
	if extra:
		for b in n: joints[b] = joints[b].lerp(_extra(b, from[b].lerp(to[b], f)), ease)
	else: for b in n: joints[b] = joints[b].lerp(from[b].lerp(to[b], f), ease)
	for b in n: sk.set_bone_pose_rotation(b, Quaternion.from_euler(joints[b] * (PI / 180.0)))
	# The last two are where the hips are and how far the whole figure leans.
	var at := from[n].lerp(to[n], f)
	if floaty: at.y += 0.12 + sin(t * 2.2) * 0.07
	at.y -= drop
	root.position = root.position.lerp(at, ease)
	root.rotation.x = deg_to_rad(lerpf(from[n + 1].x, to[n + 1].x, f))

## Each joint's own angles, in the order that the skeleton has them.
var joints := PackedVector3Array()
var _plan_of := ""
var _plan_in := ""
var _plan_shield := false
var _plan_now: Array = []
static var _plans: Dictionary = {}
## A movement for a skeleton, with every joint filled in for every moment that it goes through: [the moments, the angles at each]. Looking joints
## up by name for every picture took more time than moving them.
func _worked_out(name_: String, shielded: bool) -> Array:
	var id := [name_, stance, shielded]
	if _plans.has(id): return _plans[id]
	var base: Dictionary = People.stances[stance]
	var keys: Array = People.anims[name_].keys
	var times := PackedFloat32Array()
	var angles: Array[PackedVector3Array] = []
	for key: Array in keys:
		times.append(key[0])
		var l := PackedVector3Array()
		for b in sk.get_bone_count():
			var at := StringName(sk.get_bone_name(b))
			var from: StringName = &"cloak" if at == &"cape" else at
			var z: Vector3 = base.get(from, Vector3.ZERO)
			var held_up: bool = shielded and People.stances.shield.has(at)
			if held_up: z = People.stances.shield[at]
			var v: Vector3 = key[1].get(from, z)
			l.append(z.lerp(v, 0.25) if held_up else v)
		l.append(key[1].get(&"at", Vector3.ZERO))
		l.append(key[1].get(&"tilt", Vector3.ZERO))
		angles.append(l)
	_plans[id] = [times, angles]
	return _plans[id]

## What somebody is carrying, saying, or bent with age comes on top of the movement.
func _extra(i: int, v: Vector3) -> Vector3:
	var b := StringName(sk.get_bone_name(i))
	if carrying != "" and shot == "" and loop_anim == "" and (b == &"armL" or b == &"foreL"): v = (ALOFT.get(carrying, ALOFT.over)[b] as Vector3).lerp(v, 0.06)
	elif talking and People.anims.talk.keys[0][1].has(b): v += _talk(b)
	if build.has("lean"):
		if b == &"torso": v.x += float(build.lean)
		elif b == &"head": v.x -= float(build.lean) * 0.8
	return v

## The same for a figure that is made of loose parts.
func _pose_loose(base: Dictionary, name_: String, k: float, quick: float, delta: float) -> void:
	var s := sample(People.anims[name_], k)
	var ease := 1.0 - exp(-delta * quick)
	var shielded := shield_node != null and shot == "" and loop_anim == ""
	for b: StringName in rest:
		var from: StringName = &"cloak" if b == &"cape" else b
		var z: Vector3 = base.get(from, Vector3.ZERO)
		if shielded and People.stances.shield.has(b): z = People.stances.shield[b]
		var v: Vector3 = (s.a.get(from, z) as Vector3).lerp(s.b.get(from, z), s.f)
		if shielded and People.stances.shield.has(b): v = z.lerp(v, 0.25)
		if carrying != "" and shot == "" and loop_anim == "" and (b == &"armL" or b == &"foreL"): v = (ALOFT.get(carrying, ALOFT.over)[b] as Vector3).lerp(v, 0.06)
		elif talking and People.anims.talk.keys[0][1].has(b): v += _talk(b)
		if build.has("lean"):
			if b == &"torso": v.x += float(build.lean)
			elif b == &"head": v.x -= float(build.lean) * 0.8
		v = (now.get(b, v) as Vector3).lerp(v, ease)
		now[b] = v
		_turn(String(b), Basis.from_euler(v * (PI / 180.0)))
	var at: Vector3 = (s.a.get(&"at", Vector3.ZERO) as Vector3).lerp(s.b.get(&"at", Vector3.ZERO), s.f)
	var tilt := lerpf((s.a.get(&"tilt", Vector3.ZERO) as Vector3).x, (s.b.get(&"tilt", Vector3.ZERO) as Vector3).x, s.f)
	if floaty: at.y += 0.12 + sin(t * 2.2) * 0.07
	at.y -= drop
	root.position = root.position.lerp(at, ease)
	root.rotation.x = deg_to_rad(tilt)

func _talk(b: StringName) -> Vector3:
	var s := sample(People.anims.talk, fposmod(t / 1.8, 1.0))
	return (s.a.get(b, Vector3.ZERO) as Vector3).lerp(s.b.get(b, Vector3.ZERO), s.f)

# ---------------------------------------------------------------- animals
## Everything that an animal can move, and where that is on this one: which bone it is, or which loose part, and how it was made. Looked up once.
const MOVES := ["leg0", "leg1", "leg2", "leg3", "leg4", "leg5", "leg6", "leg7", "knee0", "knee1", "knee2", "knee3", "wheel0", "wheel1", "wheel2", "wheel3", "lid", "body", "head", "jaw", "tail", "wingL", "wingR"]
enum {LEG = 0, KNEE = 8, WHEEL = 12, LID = 16, BODY, HEAD, JAW, TAIL, WING_L, WING_R}
var _where: Array = []
var _made: Array[Transform3D] = []
var _turned := PackedVector3Array()
func _find_parts() -> void:
	_where.resize(MOVES.size()); _made.resize(MOVES.size()); _turned.resize(MOVES.size())
	_turned.fill(Vector3.INF)
	for k in MOVES.size():
		var part: String = MOVES[k]
		_where[k] = (part_bone[part] if frame != null else parts[part]) if _has(part) else null
		if _where[k] != null: _made[k] = rest[part]

## Turns one part, in radians. One that is already like that is left alone.
func _set_turn(k: int, e: Vector3) -> void:
	var at: Variant = _where[k]
	if at == null or e == _turned[k]: return
	_turned[k] = e
	var to := _made[k] * Transform3D(Basis.from_euler(e), Vector3.ZERO)
	if frame != null: frame.set_bone_pose(at, to)
	else: (at as Node3D).transform = to
func _rot(k: int, x := 0.0, y := 0.0, z := 0.0) -> void: if _where[k] != null: _set_turn(k, Vector3(deg_to_rad(x), deg_to_rad(y), deg_to_rad(z)))

func _pose_animal(delta: float) -> void:
	var y := 0.0
	var beat := t * 8.5
	var sw := 26.0 if moving else 0.0
	if _where.is_empty(): _find_parts()
	if _where[LEG + 4] != null:
		var way := sin(t * 10.0) * sw
		for i in 8: var ph := 1.0 if (i % 2 == 0) == (i < 4) else -1.0; _rot(LEG + i, way * 0.38 * ph, way * 0.64 * ph, 0.0)
	else: for i in 4:
		var ph := beat + (0.0 if i == 0 or i == 3 else PI)
		_rot(LEG + i, sin(ph) * sw)
		_rot(KNEE + i, maxf(0.0, cos(ph)) * sw * 1.5)
	if moving: y = absf(sin(beat)) * 0.025
	# Something on wheels, with a lid that is not screwed down.
	if _where[WHEEL] != null:
		if moving: rolled += delta * 2.6
		for i in 4: _set_turn(WHEEL + i, Vector3(rolled, 0.0, 0.0))
	if _where[LID] != null: _set_turn(LID, Vector3(sin(t * 17.0) * 0.05, 0.0, sin(t * 13.0) * 0.06) * boiling)
	var hx := sin(t * 1.3) * 4.0 + (sin(beat * 2.0) * 3.0 if moving else 0.0)
	var hy := sin(t * 0.7) * 10.0
	var bx := 0.0
	var bite := 0.0
	var lunge := 0.0
	if grazes and shot == "":
		# Head down to the grass for a while, then up again to look round.
		graze_t = -randf_range(4.0, 14.0) if moving or graze_t > 9.0 else graze_t + delta
		if graze_t > 0.0:
			var k := smoothstep(0.0, 1.0, graze_t) * (1.0 - smoothstep(8.0, 9.0, graze_t))
			hx = lerpf(hx, 62.0 + sin(t * 5.0) * 4.0, k); hy = lerpf(hy, sin(t * 0.9) * 12.0, k); bx = 5.0 * k
	if shot != "" and shot != "death" and shot != "block":
		var q := clampf(shot_t / shot_len, 0.0, 1.0)
		var back := sin(clampf(q / 0.35, 0.0, 1.0) * PI) if q < 0.35 else 0.0      # rear back, then snap forward
		lunge = sin(clampf((q - 0.28) / 0.55, 0.0, 1.0) * PI)
		hx = 14.0 * back - 22.0 * lunge; bx = -7.0 * back + 4.0 * lunge; bite = 26.0 * maxf(back, 1.0 - absf(q - 0.45) * 5.0 if absf(q - 0.45) < 0.2 else 0.0)
		lunge -= back * 0.35
	elif shot == "block": hx = -16.0 * sin(clampf(shot_t / shot_len, 0.0, 1.0) * PI); lunge = -0.3 * sin(clampf(shot_t / shot_len, 0.0, 1.0) * PI)
	_rot(BODY, bx, 0, 0)
	_rot(HEAD, hx, hy, 0)
	_rot(JAW, bite, 0, 0)
	_rot(TAIL, 0, sin(t * (7.0 if moving else 2.4)) * 16.0, 0)
	var flap := sin(t * (9.0 if lunge > 0.05 else 2.0)) * 14.0
	if floaty: flap = 25.0 + sin(t * 15.0) * 50.0; y += sin(t * 1.7) * 0.18
	_rot(WING_L, 0, 0, flap); _rot(WING_R, 0, 0, -flap)
	root.position = Vector3(0, y, lunge * 0.25)
	root.rotation.z = deg_to_rad(90.0 * smoothstep(0.0, 0.8, shot_t / shot_len)) if shot == "death" else 0.0
