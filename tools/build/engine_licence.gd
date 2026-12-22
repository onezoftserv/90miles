extends SceneTree
## el-paquete: writes the engine's licence and those of the libraries in it to the file named after `--`.
## Every copy of a game made with Godot must carry them.


func _init() -> void:
	var lines: PackedStringArray = ["90 Millas uses Godot Engine.", "", Engine.get_license_text(), "", "Godot Engine includes these libraries:", ""]
	for part: Dictionary in Engine.get_copyright_info():
		lines.append("- %s" % part["name"])
		for piece: Dictionary in part["parts"]:
			for owner: String in piece["copyright"]:
				lines.append("    (c) %s" % owner)
			lines.append("    Licence: %s" % piece["license"])
	var licences: Dictionary = Engine.get_license_info()
	for title: String in licences:
		lines.append_array(["", "== %s ==" % title, "", String(licences[title])])
	var file := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	file.store_string("\n".join(lines) + "\n")
	file.close()
	quit()
