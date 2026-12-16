extends GutTest
## el-generador-suena with exactly 1 player, offline (specs/audio "The generator's hum and cough"): a
## solo run started from the shell as a player starts it, with the WorldSounds the shell attaches, and
## the resort's generator stood beside the player as PoiFittings stands it. The generator is started
## with a jug poured in and run dry by its own code; the checks read what AudioManager was asked for
## (the hum's loop level and side, the cough placed), never an audio device.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SHED: StringName = &"planta_electrica"
const BUOY: StringName = &"mastil_de_la_boya"
const HUM: StringName = &"generator_hum"
const COUGH: StringName = &"generator_cough"
const FUEL: StringName = &"bidon"
const TILE: float = 16.0

var settings_path: String = UserTmp.path("test_el_generador_suena.cfg")
var shell: GameShell
var sounds: WorldSounds
var body: PlayerBody
# Each placed sound: its id.
var placed: Array[StringName] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	AudioManager.stop_loops()
	AudioManager.reset_guard()
	placed.clear()
	AudioManager.sfx_placed.connect(_on_placed)
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	WeatherManager.stop()
	body = shell.session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.auto_advance = false
	shell.island.with_creatures = false
	await wait_physics_frames(2)
	body.set_physics_process(false)
	sounds = shell.hud.get_node_or_null(^"WorldSounds") as WorldSounds
	sounds.set_process(false)
	_step()
	placed.clear()


func after_each() -> void:
	if AudioManager.sfx_placed.is_connected(_on_placed):
		AudioManager.sfx_placed.disconnect(_on_placed)
	AudioManager.stop_loops()
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _on_placed(id: StringName, _db_offset: float, _pan: float, _pitch: float) -> void:
	placed.append(id)


func _step() -> void:
	AudioManager.reset_guard()
	sounds.step()


func _poi(id: StringName) -> PoiData:
	return GameState.content.get_entry(&"pois", id) as PoiData


# The resort's generator stood `tiles` east of the player, its frames off (the test steps it).
func _generator(tiles: float) -> Generator:
	var generator := Generator.new()
	generator.name = Generator.NAME_PREFIX + String(SHED)
	generator.position = body.global_position + Vector2(tiles * TILE, 0.0)
	shell.session.add_child(generator)
	generator.setup(shell.session, _poi(SHED))
	generator.set_physics_process(false)
	return generator


func test_the_sounds_are_data() -> void:
	var shed: GeneratorData = _poi(SHED).generator
	assert_eq(shed.hum_id, HUM, "the resort's generator hums")
	assert_eq(shed.cough_id, COUGH, "and coughs")
	assert_true(AudioManager.bank.entry(HUM).loop, "the hum is a loop")
	assert_false(AudioManager.bank.entry(COUGH).loop, "the cough is a one-shot")
	var lamp: GeneratorData = _poi(BUOY).generator
	assert_true(lamp.hum_id.is_empty() and lamp.cough_id.is_empty(), "the buoy's lamp is silent")
	var bad := _poi(SHED).duplicate(true) as PoiData
	bad.generator.hum_id = &"no_such_sound"
	var problems: PackedStringArray = ContentValidator._check_generator(GameState.content, "pois/bad", bad)
	assert_eq(problems.size(), 1, "a sound not in the bank is reported")
	assert_string_contains(problems[0], "no_such_sound")


func test_solo_the_generator_coughs_hums_near_and_dies_with_a_cough() -> void:
	var generator := _generator(4.0)
	_step()
	assert_eq(placed, [] as Array[StringName], "found dry: nothing")
	assert_eq(AudioManager.loop_target(HUM), 0.0, "no hum")
	body.inventory.add(FUEL, 1)
	generator.use(body)
	assert_eq(generator.state, Generator.State.RUNNING, "a jug poured in starts it")
	_step()
	assert_eq(placed, [COUGH] as Array[StringName], "it coughs as it catches")
	var near: float = AudioManager.loop_target(HUM)
	assert_gt(near, 0.0, "and hums")
	assert_gt(AudioManager.loop_pan(HUM), 0.0, "from the right, where it stands")
	placed.clear()
	body.global_position += Vector2(-(sounds.tuning.hear_tiles + 6.0) * TILE, 0.0)
	_step()
	assert_eq(AudioManager.loop_target(HUM), 0.0, "out of earshot the hum is silent")
	body.global_position = generator.global_position + Vector2(-12.0 * TILE, 0.0)
	_step()
	var far: float = AudioManager.loop_target(HUM)
	assert_gt(far, 0.0, "heard again on the way back")
	assert_lt(far, near, "but softer farther off")
	generator.advance(generator.fuel_s + 1.0)
	assert_eq(generator.state, Generator.State.OFF, "run dry")
	_step()
	assert_eq(placed, [COUGH] as Array[StringName], "it coughs as it dies")
	assert_eq(AudioManager.loop_target(HUM), 0.0, "and the hum stops")
	_step()
	assert_eq(placed, [COUGH] as Array[StringName], "once")


func test_solo_the_sounds_never_change_the_generator() -> void:
	var generator := _generator(2.0)
	body.inventory.add(FUEL, 1)
	generator.use(body)
	var fuel: float = generator.fuel_s
	for i: int in 5:
		_step()
	assert_eq(generator.state, Generator.State.RUNNING, "still running")
	assert_eq(generator.fuel_s, fuel, "with the fuel it had")
