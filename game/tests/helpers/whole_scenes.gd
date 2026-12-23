class_name WholeScenes
extends RefCounted
## se-ve-que-abre: scripts that preload scenes whose scripts name them back are read in a ring, and a scene in it can
## come out empty when the ring is entered at an unlucky place. Nothing says so until somebody makes one.

const ROOTS: Array[String] = ["res://scripts", "res://scenes"]


static func scripts() -> PackedStringArray:
	var found: PackedStringArray = []
	var folders: Array[String] = ROOTS.duplicate()
	while not folders.is_empty():
		var folder: String = folders.pop_back()
		for inside: String in DirAccess.get_directories_at(folder):
			folders.append(folder.path_join(inside))
		for file: String in DirAccess.get_files_at(folder):
			if file.ends_with(".gd"):
				found.append(folder.path_join(file))
	found.sort()
	return found


## Every scene that a script of the game holds in a constant: "<script> <constant>", and whether it has anything in it.
static func held() -> Dictionary[String, bool]:
	var found: Dictionary[String, bool] = {}
	for path: String in scripts():
		var constants: Dictionary = (load(path) as GDScript).get_script_constant_map()
		for key: StringName in constants:
			var value: Variant = constants[key]
			for one: Variant in (value if value is Array else value.values() if value is Dictionary else [value]):
				if one is PackedScene:
					found["%s %s" % [path, key]] = (one as PackedScene).get_state().get_node_count() > 0
	return found


static func empty() -> PackedStringArray:
	var found: PackedStringArray = []
	var whole: Dictionary[String, bool] = held()
	for name_: String in whole:
		if not whole[name_]:
			found.append(name_)
	return found
