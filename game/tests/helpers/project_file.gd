class_name ProjectFile
extends RefCounted
## What `project.godot` itself says. `ProjectSettings` answers with the lines this computer's last start of the
## game left over it (BootWindow), so a test of the project's own window or boot picture asks here.


static func value(setting: String) -> Variant:
	var project := ConfigFile.new()
	project.load("res://project.godot")
	return project.get_value(setting.get_slice("/", 0), setting.trim_prefix(setting.get_slice("/", 0) + "/"))
