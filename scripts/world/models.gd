class_name Models
extends RefCounted
## Loads the Blender models and gives them the game's simple vertex-coloured materials.

static var _meshes: Dictionary = {}
static var _scenes: Dictionary = {}
static var _mats: Dictionary = {}
static var _keep: Array = []
static var vertex_mat: StandardMaterial3D

static func base_material() -> StandardMaterial3D:
	if vertex_mat == null:
		vertex_mat = StandardMaterial3D.new()
		vertex_mat.vertex_color_use_as_albedo = true
		vertex_mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
		vertex_mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
		vertex_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	return vertex_mat

static func tinted(col: Color, glow := false) -> StandardMaterial3D:
	var k := "%s%s" % [col.to_html(), glow]
	if not _mats.has(k):
		var m := base_material().duplicate() as StandardMaterial3D
		m.albedo_color = col
		if glow: m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_mats[k] = m
	return _mats[k]

static func see_through(col: Color, a: float) -> StandardMaterial3D:
	var k := "%s~%.2f" % [col.to_html(), a]
	if not _mats.has(k):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(col, a)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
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
		var m := display_mesh(mi.mesh)
		for i in m.get_surface_count(): 
			if m.surface_get_material(i) == null or not m.surface_get_material(i).resource_name in ["glow", "sail"]: m.surface_set_material(i, base_material())
		_meshes[path] = m
		n.free()
	return _meshes[path]

## glTF stores linear vertex colours, but the Compatibility renderer wants them as sRGB.
static func display_mesh(src: Mesh) -> ArrayMesh:
	var key := "conv%d" % src.get_instance_id()
	if _meshes.has(key): return _meshes[key]
	var out := ArrayMesh.new()
	for i in src.get_surface_count():
		var a := src.surface_get_arrays(i)
		var c: PackedColorArray = a[Mesh.ARRAY_COLOR]
		for k in c.size(): c[k] = c[k].linear_to_srgb()
		a[Mesh.ARRAY_COLOR] = c
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		out.surface_set_material(i, src.surface_get_material(i))
	_meshes[key] = out
	_keep.append(src)
	return out

static func prop(id: String) -> Mesh: return mesh("res://assets/models/%s.glb" % id)
static func item(id: String) -> Mesh: return mesh("res://assets/items/%s.glb" % id)

static func _find(n: Node) -> MeshInstance3D:
	if n is MeshInstance3D: return n
	for c in n.get_children():
		var r := _find(c)
		if r != null: return r
	return null
