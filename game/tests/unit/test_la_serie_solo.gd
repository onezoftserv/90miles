extends GutTest
## la-serie (build-verification "The series", "The card") with exactly 1 player, offline (no hosting, no port, no
## second peer): the card a copy makes of what it deals is the same every time, whatever was played before it and
## however the game is set, and another run number reads otherwise in every part. tools/build/serie_card.gd is the
## tool's own script, loaded from beside the project; its `_ready` never runs here.

const SHELL: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SEED: int = 7
const PARTS: PackedStringArray = ["land", "lies", "pieces", "people", "weather", "seas", "loose"]
const PLAYED_S: int = 120

var _card: GDScript
var _shell: GameShell
var _path: String


func before_all() -> void:
	_card = load(ProjectSettings.globalize_path("res://").path_join("../tools/build/serie_card.gd").simplify_path())


func before_each() -> void:
	# The suite holds set pieces, people and three drawings still (tests/hooks/pre_run.gd): the tool is not a test.
	SetPieceSites.unpin_all()
	NpcPlacement.unpin_all()
	ChainVariants.unpin_all()
	_path = UserTmp.path("test_la_serie_solo.cfg")


func after_each() -> void:
	_close()
	NetManager.leave()
	Habla.locale = "es"


func _close() -> void:
	if is_instance_valid(_shell):
		_shell._end_run()
		_shell.free()
	_shell = null


# The card over `land` and `rest` run numbers, as {part: "<how many> <hash>"} with the series.
func _made(land: Array = [1], rest: Array = [1, 2, 3]) -> Dictionary:
	var maker: Node = _card.new()
	var lines: PackedStringArray = await maker.call(&"make", land, rest)
	maker.free()
	var card: Dictionary = {}
	for line: String in lines:
		card[line.get_slice(" ", 0)] = line.substr(line.find(" ") + 1)
	return card


func test_the_card_names_the_series_and_every_part() -> void:
	var card: Dictionary = await _made()
	assert_eq(card.get("serie"), str(Serie.NUMBER))
	# la-clave: "words" is the list every clave is said with: it is on the card and no number decides it.
	assert_eq(card.keys(), ["serie"] + Array(PARTS) + ["words"])
	assert_gt(Serie.SINCE, 20261229, "a date")


func test_another_number_reads_otherwise_in_every_part() -> void:
	var one: Dictionary = await _made([1], [1])
	var two: Dictionary = await _made([2], [2])
	for part: String in PARTS:
		assert_ne(one.get(part), two.get(part), "'%s' deals with the number" % part)


func test_the_same_card_after_a_run_and_with_other_settings() -> void:
	var first: Dictionary = await _made()
	assert_eq(await _made(), first, "twice")
	_shell = SHELL.instantiate() as GameShell
	_shell.settings_path = _path
	_shell.seed_source = func() -> int: return SEED
	add_child(_shell)
	_shell.start_solo()
	assert_eq(_shell.session.peer_ids().size(), 1, "one offline player")
	for frame: int in PLAYED_S:
		await get_tree().process_frame
	assert_eq(await _made(), first, "with a run under way")
	_close()
	Habla.locale = "en"
	var volume: float = AudioServer.get_bus_volume_db(0)
	var scale: float = Engine.time_scale
	AudioServer.set_bus_volume_db(0, -30.0)
	Engine.time_scale = 4.0
	assert_eq(await _made(), first, "after a run, in English and set otherwise")
	Engine.time_scale = scale
	AudioServer.set_bus_volume_db(0, volume)


func test_each_island_of_a_number_has_the_weather_of_its_own_dice() -> void:
	var maker: Node = _card.new()
	maker.call(&"_weather", SEED)
	var read: PackedStringArray = maker.get(&"_values")
	maker.free()
	var sky: WorldSky = WorldSky.from_catalog(GameState.content)
	sky.weather.seed_rolls(SEED)
	var at: int = 0
	# Every island: on the first ones only the calm may fall, whose dice cannot be told apart.
	for index: int in range(1, Journey.island_count() + 1):
		var id: StringName = Journey.island_id(index)
		var chain := GameState.content.get_entry(&"chains", id) as ChainData if GameState.content.has_entry(&"chains", id) else null
		var family: int = chain.family if chain != null else WeatherCycle.NO_FAMILY
		sky.weather.family_source = func() -> int: return family
		sky.weather.islands_source = func() -> int: return index
		for day: int in range(1, 5):
			for phase: int in DataEnums.DayPhase.values():
				sky.weather.apply(WeatherCycle.DEFAULT_ID, 0.0, &"", -1.0)
				sky.weather.on_phase_started(phase as DataEnums.DayPhase, day)
				var fell: WeatherData = sky.weather.pending if sky.weather.pending != null else sky.weather.current
				assert_eq(read[at], "%d %s" % [WeatherCycle.roll_seed(SEED, day, phase as DataEnums.DayPhase, index), fell.id],
						"island %d, day %d, phase %d" % [index, day, phase])
				at += 1


func test_the_card_reads_every_act_the_code_passes() -> void:
	var maker: Node = _card.new()
	var listed: Array = maker.call(&"acts")
	maker.free()
	var passed: Dictionary[String, String] = _acts_passed()
	assert_gt(passed.size(), 10, "the code was read")
	for act: String in passed:
		assert_has(listed, act, "%s passes the act '%s': add it to acts() in tools/build/serie_card.gd" % [passed[act], act])


# Every act the game passes to RunDice.next, next_of_nobody and step_of, as {act: the file that passes it}. An act
# that names a thing has "x" for the thing. What cannot be read fails the test.
func _acts_passed() -> Dictionary[String, String]:
	var passed: Dictionary[String, String] = {}
	var call := RegEx.create_from_string("RunDice\\.(?:next|next_of_nobody|step_of)\\(.*")
	for path: String in _scripts("res://scripts") + _scripts("res://scenes"):
		var source: String = FileAccess.get_file_as_string(path)
		if call.search(source) == null:
			continue
		var owner: GDScript = load(path)
		for found: RegExMatch in call.search_all(source):
			var line: String = found.get_string()
			var named: Array[String] = _act_names(line, owner)
			if named.is_empty():
				# The act is handed in: read what every caller of this function hands it.
				var before: String = source.substr(0, found.get_start())
				var function: String = before.substr(before.rfind("\nfunc ") + 6).get_slice("(", 0)
				for caller: RegExMatch in RegEx.create_from_string("(?<!func )\\b%s\\(.*" % function).search_all(source):
					var handed: Array[String] = _act_names(caller.get_string(), owner)
					if handed.is_empty():
						fail_test("%s: no act can be read in '%s'" % [path, caller.get_string()])
					named.append_array(handed)
			if named.is_empty():
				fail_test("%s: no act can be read in '%s'" % [path, line])
			for act: String in named:
				passed[act] = path
	return passed


# The acts written in `line`: constants of `owner` whose names end in _ACT, and literals.
func _act_names(line: String, owner: GDScript) -> Array[String]:
	var names: Array[String] = []
	var constants: Dictionary = owner.get_script_constant_map()
	for found: RegExMatch in RegEx.create_from_string("\\b\\w+_ACT\\b|&\"([^\"]+)\"").search_all(line):
		var act: String = found.get_string(1)
		if act.is_empty():
			if not constants.has(found.get_string()):
				continue
			act = str(constants[found.get_string()])
		names.append(act.replace("%s", "x"))
	return names


func _scripts(folder: String) -> PackedStringArray:
	var found := PackedStringArray()
	for file: String in DirAccess.get_files_at(folder):
		if file.ends_with(".gd"):
			found.append(folder.path_join(file))
	for inner: String in DirAccess.get_directories_at(folder):
		found.append_array(_scripts(folder.path_join(inner)))
	return found


func test_the_logs_first_line_names_the_series() -> void:
	var lines: PackedStringArray = []
	_shell = SHELL.instantiate() as GameShell
	_shell.settings_path = _path
	add_child(_shell)
	var trail := RunTrail.new()
	trail.shell = _shell
	trail.write = func(line: String) -> void: lines.append(line)
	RunTrail.enabled = true
	add_child_autofree(trail)
	RunTrail.enabled = false
	assert_string_contains(lines[0], " series %d " % Serie.NUMBER)
