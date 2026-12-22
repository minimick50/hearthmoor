extends SceneTree
## Writes LICENCES.txt: the engine's own licence, the parts it is built from, and the fonts.
func _init() -> void:
	var t := "Hearthmoor is made with Godot Engine.\n\n" + Engine.get_license_text() + "\n\n=== Parts of the engine ===\n"
	for c: Dictionary in Engine.get_copyright_info():
		t += "\n" + c.name + "\n"
		for p: Dictionary in c.parts: t += "  Copyright " + ", ".join(p.copyright) + "\n  Licence: " + p.license + "\n"
	var l := Engine.get_license_info()
	for k: String in l: t += "\n=== %s ===\n%s\n" % [k, l[k]]
	for f in DirAccess.get_files_at("res://assets/fonts"): if f.ends_with(".txt"): t += "\n=== Font: %s ===\n%s\n" % [f, FileAccess.get_file_as_string("res://assets/fonts/" + f)]
	FileAccess.open("res://LICENCES.txt", FileAccess.WRITE).store_string(t)
	quit()
