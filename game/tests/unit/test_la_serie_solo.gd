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
	assert_eq(card.keys(), ["serie"] + Array(PARTS))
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
