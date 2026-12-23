extends "res://tests/manual/la_pausa.gd"
## Throwaway: la_pausa, and on picking a run up it compares all the run holds with what its file says.

var _due: Dictionary = {}
var _told: bool = false


func _main() -> void:
	var save := RunSave.new(Perfil.path_beside(_path))
	var kept: Dictionary = save.read()
	if not kept.is_empty():
		_due = save.worst(kept)
	await super._main()


func _process(delta: float) -> void:
	super._process(delta)
	if _told or _due.is_empty() or shell == null or shell.session == null or shell.travel == null:
		return
	var keeper := RunSaveKeeper.of(shell.session)
	if keeper == null or keeper._arrival.is_empty() or keeper._arrival["landing"].is_empty() != _due["landing"].is_empty():
		return
	_told = true
	var due_state: Dictionary = RunSnapshot._under_new_key(_due["state"], _due["state"][&"key"], shell.session.body(1).get_instance_id())
	due_state.erase(&"key")
	var now: Dictionary = keeper._arrival.duplicate(true)
	now["state"].erase(&"key")
	var due: Dictionary = {"state": due_state, "bag": _due["bag"], "landing": _due["landing"], "seed": _due["seed"], "experiencia": _due["experiencia"], "pinta": _due["pinta"], "island": _due["island"], "day": _due["day"]}
	print("HONDO island=%s day=%s" % [_due["island"], _due["day"]])
	_diff("", due, now)


func _diff(at: String, a: Variant, b: Variant) -> void:
	if a is Dictionary and b is Dictionary:
		for key: Variant in a:
			if not b.has(key):
				print("HONDO - %s/%s was %s" % [at, key, str(a[key]).left(160)])
			else:
				_diff("%s/%s" % [at, key], a[key], b[key])
		for key: Variant in b:
			if not a.has(key):
				print("HONDO + %s/%s is %s" % [at, key, str(b[key]).left(160)])
	elif a is Array and b is Array:
		if a.size() != b.size():
			print("HONDO # %s %d -> %d: %s | %s" % [at, a.size(), b.size(), str(a).left(160), str(b).left(160)])
		else:
			for i: int in a.size():
				_diff("%s[%d]" % [at, i], a[i], b[i])
	elif (a is float or a is int) and (b is float or b is int):
		if absf(float(a) - float(b)) > 0.01 and not (is_inf(a) and is_inf(b)):
			print("HONDO ~ %s %s -> %s" % [at, a, b])
	elif str(a) != str(b):
		print("HONDO ~ %s %s -> %s" % [at, str(a).left(160), str(b).left(160)])
