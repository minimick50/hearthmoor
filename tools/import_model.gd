@tool
extends EditorScenePostImport
## Runs when Godot imports a model. Turns each mesh into exactly what the game draws, once, so the game does not have to do it
## every time it starts, and does not carry data that it never uses. People (char_person) are joined together later, so they stay as they are.

func _post_import(scene: Node) -> Object:
	if scene.find_children("*", "Skeleton3D", true, false).is_empty(): _fix(scene)
	return scene

func _fix(n: Node) -> void:
	if n is MeshInstance3D and n.mesh is ArrayMesh:
		var out := ArrayMesh.new()
		for i in n.mesh.get_surface_count():
			out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, pack(n.mesh.surface_get_arrays(i)), [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
			var m: Material = n.mesh.surface_get_material(i)
			if m != null:
				# Only its name matters: the game has its own materials.
				if not m.resource_name in ["glow", "sail"]:
					var plain := StandardMaterial3D.new()
					plain.resource_name = m.resource_name
					m = plain
				out.surface_set_material(i, m)
		out.resource_name = "ready"
		n.mesh = out
	for c in n.get_children(): _fix(c)

## The same as Models.pack: linear colours become sRGB, and the texture's layer number moves into their alpha.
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
