class_name People
extends RefCounted
## Dresses people. The body, hair, clothes and armour are separate parts in char_person.glb that share one skeleton.
## This joins the chosen parts into a single dyed mesh, so a fully dressed person costs one draw call.

const FILE := "res://assets/models/char_person.glb"
## Body, always there unless something covers it.
const SKIN := ["face", "neck", "hands"]
const HAIR := ["hair", "hair_crop", "hair_side", "hair_long", "hair_tail", "hair_bun", "hair_curly", "hair_bald"]
const COVERS_HAIR := ["helm", "helm_open", "hood"]
const HATS := ["wizhat", "strawhat", "cook_hat", "crown", "widehat", "bicorne"]
## Armour is iron underneath, whatever it is called. The colour of the metal is strongest in the trim and in the quilting.
const IRON := Color("#94938f")
static func metal(col: String) -> String: return "#" + Color(col).lerp(IRON, 0.68).to_html(false)

static var bones: Array = []            # [name, parent index, rest transform]
static var skin: Skin
static var parts: Dictionary = {}       # part -> [[material name, surface arrays], ...]
static var made: Dictionary = {}        # finished meshes by outfit
static var anims: Dictionary = {}
static var stances: Dictionary = {}

static func ready() -> void:
	if not parts.is_empty(): return
	var f := FileAccess.open("res://data/anims.json", FileAccess.READ)
	var d: Dictionary = JSON.parse_string(f.get_as_text())
	stances = d.stance
	for s: String in stances: stances[s] = _pose(stances[s])
	for a: String in d.anims:
		var ks: Array = []
		for k: Array in d.anims[a].keys: ks.append([float(k[0]), _pose(k[1])])
		anims[a] = {"len": float(d.anims[a].len), "loop": bool(d.anims[a].loop), "keys": ks}
	var n: Node = (load(FILE) as PackedScene).instantiate()
	var sk: Skeleton3D = _find(n, "Skeleton3D")
	for i in sk.get_bone_count(): bones.append([sk.get_bone_name(i), sk.get_bone_parent(i), sk.get_bone_rest(i)])
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		if skin == null: skin = m.skin
		var list: Array = []
		for i in m.mesh.get_surface_count():
			var mat: Material = m.mesh.surface_get_material(i)
			list.append([String(mat.resource_name) if mat else "vc", Models.pack(m.mesh.surface_get_arrays(i))])
		parts[String(m.name)] = list
	n.free()

static func _pose(p: Dictionary) -> Dictionary:
	var out := {}
	for b: String in p: out[StringName(b)] = Vector3(p[b][0], p[b][1], p[b][2]) if p[b] is Array else Vector3(float(p[b]), 0, 0)
	return out

static func _find(n: Node, cls: String) -> Node:
	if n.is_class(cls): return n
	for c in n.get_children():
		var r := _find(c, cls)
		if r != null: return r
	return null

static func skeleton() -> Skeleton3D:
	ready()
	var s := Skeleton3D.new()
	for b: Array in bones: s.add_bone(b[0])
	for i in bones.size():
		s.set_bone_parent(i, bones[i][1])
		s.set_bone_rest(i, bones[i][2])
		s.set_bone_pose(i, bones[i][2])
	return s

## A piece of clothing in a colour. Most of a crowd has the same few colours on, so each is only mixed once.
static var _dyed: Dictionary = {}
static func _dye(part: String, n: int, a: Array, dye: Color) -> PackedColorArray:
	var k := [part, n, dye.to_rgba32()]
	if not _dyed.has(k):
		var pc: PackedColorArray = a[Mesh.ARRAY_COLOR].duplicate()
		for i in pc.size(): var q := pc[i]; pc[i] = Color(q.r * dye.r, q.g * dye.g, q.b * dye.b, q.a)
		_dyed[k] = pc
	return _dyed[k]

## One mesh out of many parts. cols maps a material name (skin, hair, shirt, trim...) to its dye.
static func compose(list: Array, cols: Dictionary) -> ArrayMesh:
	ready()
	var key := ",".join(list) + str(cols)
	if made.has(key): return made[key]
	var v := PackedVector3Array(); var nm := PackedVector3Array(); var c := PackedColorArray(); var uv := PackedVector2Array()
	var bn := PackedInt32Array(); var wt := PackedFloat32Array(); var ix := PackedInt32Array()
	for p: String in list:
		var pieces: Array = parts.get(p, [])
		for n in pieces.size():
			var s: Array = pieces[n]
			var a: Array = s[1]
			var from := v.size()
			var pc: PackedColorArray = _dye(p, n, a, Color(cols[s[0]])) if cols.has(s[0]) else a[Mesh.ARRAY_COLOR]
			v.append_array(a[Mesh.ARRAY_VERTEX]); nm.append_array(a[Mesh.ARRAY_NORMAL]); c.append_array(pc); uv.append_array(a[Mesh.ARRAY_TEX_UV])
			bn.append_array(a[Mesh.ARRAY_BONES]); wt.append_array(a[Mesh.ARRAY_WEIGHTS])
			var pi: PackedInt32Array = a[Mesh.ARRAY_INDEX].duplicate()
			for i in pi.size(): pi[i] += from
			ix.append_array(pi)
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = v; out[Mesh.ARRAY_NORMAL] = nm; out[Mesh.ARRAY_COLOR] = c; out[Mesh.ARRAY_TEX_UV] = uv; out[Mesh.ARRAY_BONES] = bn; out[Mesh.ARRAY_WEIGHTS] = wt; out[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	if not v.is_empty():
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out)
		m.surface_set_material(0, Models.base_material())
	made[key] = m
	return m

## What a townsperson from DB.LOOKS wears. "parts" lists them exactly. Without it they are worked out from the older "show" list.
static func outfit(look: Dictionary) -> Array:
	if look.has("parts"):
		var own: Array = SKIN + Array(look.parts)
		if "goblin_face" in own or look.get("empty", false): own.erase("face")
		return own
	var show: Array = look.get("show", [])
	var out: Array = SKIN.duplicate()
	var plate: bool = "plate" in show
	var gown: bool = "skirt" in show
	if look.has("bone"): return ["skull_head", "ribs", "limb_bones"] + Array(look.get("extra", []))
	if "ears" in show: out.erase("face"); out.append("goblin_face")
	var hat := ""
	for h: String in show: if h in ["helm", "wizhat", "crown"]: hat = h
	if "coif" in show: hat = "hood"
	if hat != "": out.append(hat)
	if not hat in COVERS_HAIR:
		var long := "hair_long" in show
		if hat in HATS and hat != "crown": out.append("under_long" if long else "under")
		elif long: out.append("hair_long")
		elif "hair" in show: out.append(["hair", "hair_side", "hair_crop"][absi(hash(look.get("shirt", ""))) % 3])
	if "beard" in show: out.append("beard")
	if plate: out.append_array(["plate", "plate_arms" if "pauldronR" in show else "sleeves"])
	elif gown: out.append_array(["robe", "sleeves_wide"])
	else: out.append_array(["tunic" if absi(hash(look.get("legs", ""))) % 2 else "shirt", "sleeves"])
	out.append("plate_legs" if "kneeL" in show else ("skirt" if gown else "trousers"))
	if "gloveR" in show: out.append("gauntlets")
	out.append("sabatons" if "kneeL" in show else ("shoes" if gown else "boots"))
	if "cape" in show: out.append("cape")
	return out

## What the player wears, from the equipment slots. Returns [parts, dyes].
static func dressed(equip: Dictionary, look: Dictionary) -> Array:
	var out: Array = SKIN.duplicate()
	var cols := {"skin": look.skin, "hair": look.hair, "shirt": look.shirt, "legs": look.legs, "feet": look.feet, "trim": look.get("trim", "#c9b27a")}
	var item := func(slot: String) -> Dictionary: return DB.items[equip[slot].id] if equip.has(slot) else {}
	var hat: Dictionary = item.call("head")
	var hair: String = look.get("style", "hair")
	if hair == "bald": hair = "hair_bald" if look.get("tonsure", false) else ""
	if not hat.is_empty():
		# Every kind of hat is worn as one of the shapes that people have.
		var kind: String = {"coif": "hood", "brimhat": "widehat", "cookhat": "cook_hat", "cap": "strawhat", "plume_hat": "strawhat", "society_hat": "strawhat", "woolly_hat": "coif", "nightcap": "coif", "s_nightcap": "coif", "la_wreath": "crown"}.get(hat.model, hat.model)
		if hat.has("wear"): kind = hat.wear
		out.append(kind)
		cols["head"] = metal(hat.col) if kind == "helm" else hat.col
		if kind == "helm": cols["trim"] = hat.get("trim", hat.col)
		hair = "" if kind in COVERS_HAIR else ("under_long" if hair in ["hair_long", "hair_tail"] else ("under" if hair != "" else ""))
	if hair != "": out.append(hair)
	if look.get("beard", false): out.append(look.get("beard_style", "beard"))
	var body: Dictionary = item.call("body")
	match body.get("model", ""):
		"platebody": out.append_array(["plate", "plate_arms"]); cols["plate"] = metal(body.col); cols["trim"] = body.get("trim", body.col)
		"robetop": out.append_array(["robe", "sleeves_wide"]); cols["shirt"] = body.col; cols["trim"] = body.get("trim", "#d8b84a")
		"leatherbody": out.append_array(["jerkin", "sleeves"]); cols["shirt"] = body.col; cols["trim"] = Color(body.col).darkened(0.4).to_html()
		_: out.append_array([look.get("top", "tunic"), "sleeves"])
	var legs: Dictionary = item.call("legs")
	match legs.get("model", ""):
		"platelegs": out.append("plate_legs"); cols["legs"] = metal(legs.col); if not cols.has("plate") and hat.is_empty(): cols["trim"] = legs.col
		"robeskirt": out.append("skirt"); cols["legs"] = legs.col
		"chaps": out.append("trousers"); cols["legs"] = legs.col
		_: out.append("trousers")
	if equip.has("hands"): out.append("gauntlets"); cols["hands"] = item.call("hands").col
	out.append("boots"); if equip.has("feet"): cols["feet"] = item.call("feet").col
	if equip.has("cape"):
		cols["cape"] = item.call("cape").col
		var bands: String = LongCape.read(look.get("bands", "")) if equip.cape.id == LongCape.ID else ""
		if equip.cape.id == LongCape.ID:
			# As long as it has got so far, in the colours of whatever has gone into it.
			out.append("clasp")
			for i in maxi(1, bands.length()):
				out.append("band_%d" % i)
				cols["band_%d" % i] = DB.SKILL_COL[DB.SKILLS[bands.unicode_at(i) - 97]] if i < bands.length() else cols["cape"]
		else: out.append("cape")
		if not "plate_arms" in out: out.append("mantle")
	# What somebody has on to cross a moor, where there is room for it.
	cols["scarf"] = look.get("scarf", look.get("wool", "#a8482a"))
	for k: String in look.get("kit", Array(String(look.get("carry", "")).split(" ", false))):
		if k == "scarf" and (out.has("mantle") or out.has("hood") or out.has("plate")): continue
		if k == "pack" and equip.has("cape"): continue
		if k == "widehat":
			if not hat.is_empty(): continue
			cols["head"] = look.get("hat", "#6a5238")
			for h: String in HAIR: if out.has(h): out[out.find(h)] = "under_long" if h in ["hair_long", "hair_tail"] else "under"
		out.append(k)
	if equip.has("neck"): out.append("necklace"); cols["neck"] = item.call("neck").col; cols["gem"] = item.call("neck").get("col2", "#ffffff")
	return [out, cols]
