class_name Models
extends RefCounted
## Loads the Blender models and gives them the game's materials.

## Anything see-through is drawn after the ink (see main.gd), or the ink would paint it out.
const OVER_INK := 110
const TEXTURES := ["flat", "plaster", "planks", "grain", "ashlar", "rubble", "brick", "rooftile", "slate", "thatch", "bark", "leaves", "metal", "cloth", "mail", "rock", "grass", "dirt", "cobble", "sand", "snow", "boards", "flags", "fur", "scales", "straw", "track", "willow"]
static var _meshes: Dictionary = {}
static var _scenes: Dictionary = {}
static var _mats: Dictionary = {}
static var layers: Texture2DArray

## All surface textures in one array, so everything in the world can share a material.
static func textures() -> Texture2DArray:
	if layers == null:
		var list: Array[Image] = []
		for i in TEXTURES.size():
			var im: Image = (load("res://assets/tex/%02d_%s.png" % [i, TEXTURES[i]]) as Texture2D).get_image()
			if im.is_compressed(): im.decompress()
			im.convert(Image.FORMAT_RGBA8)
			im.generate_mipmaps()
			list.append(im)
		layers = Texture2DArray.new()
		layers.create_from_images(list)
	return layers

static func shaded(file: String) -> ShaderMaterial:
	if not _mats.has(file):
		var m := ShaderMaterial.new()
		m.shader = load("res://scripts/world/%s.gdshader" % file)
		m.set_shader_parameter("layers", textures())
		_mats[file] = m
	return _mats[file]

static func base_material() -> ShaderMaterial: return shaded("surface")

static func tinted(col: Color, glow := false) -> Material:
	var k := "%s%s" % [col.to_html(), glow]
	if not _mats.has(k):
		if glow:
			var g := StandardMaterial3D.new()
			g.vertex_color_use_as_albedo = true
			g.cull_mode = BaseMaterial3D.CULL_DISABLED
			g.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			g.albedo_color = col
			_mats[k] = g
		else:
			var m := base_material().duplicate() as ShaderMaterial
			m.set_shader_parameter("tint", Vector3(col.r, col.g, col.b))
			_mats[k] = m
	return _mats[k]

## One material does every window there is, so they can all be told at once how dark it is.
static func pane() -> ShaderMaterial:
	if not _mats.has("pane"):
		var g := ShaderMaterial.new()
		g.shader = load("res://scripts/world/pane.gdshader")
		_mats["pane"] = g
	return _mats["pane"]
static func windows(dark: float) -> void: pane().set_shader_parameter("dark", dark)

static func see_through(col: Color, a: float) -> StandardMaterial3D:
	var k := "%s~%.2f" % [col.to_html(), a]
	if not _mats.has(k):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(col, a)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.render_priority = OVER_INK
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_mats[k] = m
	return _mats[k]

static func scene(path: String) -> PackedScene:
	if not _scenes.has(path): _scenes[path] = load(path)
	return _scenes[path]

static func mesh(path: String) -> Mesh:
	if not _meshes.has(path):
		var n: Node = scene(path).instantiate()
		var mi := _find(n)
		var m := mi.mesh
		for i in m.get_surface_count():
			var mn: String = m.surface_get_material(i).resource_name if m.surface_get_material(i) != null else ""
			if mn == "leaf": m.surface_set_material(i, shaded("leaves"))
			elif mn == "tuft": m.surface_set_material(i, shaded("tuft"))
			elif mn == "fall": m.surface_set_material(i, shaded("falls"))
			elif mn == "fire": m.surface_set_material(i, shaded("fire"))
			elif mn == "beam":
				m.surface_set_material(i, shaded("beam"))
				shaded("beam").render_priority = OVER_INK
			elif mn == "flame": m.surface_set_material(i, tinted(Color("#ffffff"), true))
			elif not mn in ["glow", "sail"]: m.surface_set_material(i, base_material())
		_meshes[path] = m
		n.free()
	return _meshes[path]

## Every surface of a mesh as [material, corners, normals, colours, places on the texture], one corner after another without an index,
## which is what it takes to join many of them quickly.
static var _loose: Dictionary = {}
static func loose(m: Mesh) -> Array:
	if _loose.has(m): return _loose[m]
	var out: Array = []
	for i in m.get_surface_count():
		var a := m.surface_get_arrays(i)
		var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(a[Mesh.ARRAY_VERTEX].size()))
		var v := PackedVector3Array(); var n := PackedVector3Array(); var c := PackedColorArray(); var u := PackedVector2Array()
		v.resize(ix.size()); n.resize(ix.size()); c.resize(ix.size()); u.resize(ix.size())
		var av: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var an: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
		for k in ix.size(): v[k] = av[ix[k]]; n[k] = an[ix[k]]
		if a[Mesh.ARRAY_COLOR] != null: var ac: PackedColorArray = a[Mesh.ARRAY_COLOR]; for k in ix.size(): c[k] = ac[ix[k]]
		else: c.fill(Color.WHITE)
		if a[Mesh.ARRAY_TEX_UV] != null: var au: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]; for k in ix.size(): u[k] = au[ix[k]]
		out.append([m.surface_get_material(i), v, n, c, u])
	_loose[m] = out
	return out

## For people, whose parts are joined while the game runs. Every other model is done when it is imported, by tools/import_model.gd.
## glTF stores linear vertex colours, but the Compatibility renderer wants them as sRGB. The texture's layer number, which
## Blender wrote in the second UV map, moves into the alpha of the colour.
static func pack(a: Array) -> Array:
	var c: PackedColorArray = a[Mesh.ARRAY_COLOR]
	var u2 = a[Mesh.ARRAY_TEX_UV2]
	for k in c.size():
		var q := c[k].linear_to_srgb()
		q.a = floorf(u2[k].x * 32.0) * 8.0 / 255.0 if u2 != null else 0.0
		c[k] = q
	a[Mesh.ARRAY_COLOR] = c
	a[Mesh.ARRAY_TEX_UV2] = null
	a[Mesh.ARRAY_TANGENT] = null
	return a

static func prop(id: String) -> Mesh: return mesh("res://assets/models/%s.glb" % id)
## All pets are put down in the same basket.
static func item(id: String) -> Mesh: return mesh("res://assets/items/%s.glb" % ("pet_basket" if id.begins_with("pet_") else id))

static func _find(n: Node) -> MeshInstance3D:
	if n is MeshInstance3D: return n
	for c in n.get_children():
		var r := _find(c)
		if r != null: return r
	return null
