extends GutTest
## el-repunte end to end with exactly 1 player, offline (specs/audio "The tide is heard", "The new
## cues never change the simulation"): a solo run started from the shell as a player starts it, with
## the WorldSounds the shell attaches and the island's own TideKeeper. The day's tide is turned by
## its clock, as every peer turns it; the king tide, the last tide's steps and the hurricane's surge
## are set on the keeper by hand, so each check reads exactly what this peer would be shown. The
## checks read what the reader asked its audio for, never an audio device.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const TIDE_IDS: Array[StringName] = [&"tide_flood", &"tide_ebb", &"tide_surge"]


## Stands in for AudioManager: keeps each request with its level.
class Ears:
	extends Node
	## Each request: [id, db_offset, pan, placed].
	var heard: Array[Array] = []

	func play_sfx(id: StringName, db_offset: float = 0.0) -> void:
		heard.append([id, db_offset, 0.0, false])

	func play_sfx_at(id: StringName, db_offset: float = 0.0, pan: float = 0.0, _pitch: float = 1.0, _take: int = -1) -> void:
		heard.append([id, db_offset, pan, true])

	func ids() -> Array[StringName]:
		var found: Array[StringName] = []
		for entry: Array in heard:
			found.append(entry[0])
		return found


var settings_path: String = UserTmp.path("test_el_repunte_solo.cfg")
var shell: GameShell
var sounds: WorldSounds
var keeper: TideKeeper
var body: PlayerBody
var ears: Ears


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	AudioManager.stop_loops()
	AudioManager.reset_guard()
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
	keeper = TideKeeper.of(shell.session)
	if sounds != null:
		sounds.set_process(false)
		ears = Ears.new()
		add_child_autofree(ears)
		sounds.audio = ears
		sounds.step()
		ears.heard.clear()


func after_each() -> void:
	AudioManager.stop_loops()
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


# The day's tide turns once on this peer's clock.
func _turn() -> void:
	shell.session.climate.time_of_day_s = keeper.time_s() + keeper.next_turn_in_s() + 1.0
	keeper.step()
	sounds.step()


# Turns the tide until it is `low`.
func _turn_to(low: bool) -> void:
	if keeper.low != low:
		_turn()
	ears.heard.clear()


func test_the_shell_island_has_a_tide_and_the_reader() -> void:
	assert_not_null(sounds, "the shell puts WorldSounds on the HUD")
	assert_not_null(keeper, "the island has its tide")
	assert_false(WorldSounds.tidal_cells(keeper).is_empty(), "the sandbar has tidal ground")


func test_the_tide_sounds_are_one_shots_in_the_bank() -> void:
	var tuning: CreatureSoundTuning = CreatureSoundTuning.standard()
	for id: StringName in [tuning.tide_flood_id, tuning.tide_ebb_id, tuning.tide_surge_id, tuning.tide_caught_id]:
		var entry: SoundData = AudioManager.bank.entry(id)
		assert_not_null(entry, "%s is in the bank" % id)
		if entry != null:
			assert_false(entry.loop, "%s is a one-shot" % id)
	for id: StringName in TIDE_IDS:
		assert_true(AudioManager.bank.entry(id).generated, "%s is generated (own work)" % id)


func test_solo_a_settled_tide_is_silent() -> void:
	for i: int in range(5):
		sounds.step()
	assert_eq(ears.heard.size(), 0, "nothing plays until the tide does something")


func test_solo_the_tide_comes_in_and_goes_out_from_the_nearest_tidal_ground() -> void:
	var cells: Array[Vector2i] = WorldSounds.tidal_cells(keeper)
	body.global_position = IslandLayout.cell_center(cells[0]) + Vector2(-48.0, 0.0)
	_turn_to(true)
	_turn()
	assert_false(keeper.low, "the tide came in")
	assert_eq(ears.ids(), [&"tide_flood"] as Array[StringName], "it is heard coming in")
	assert_true(bool(ears.heard[0][3]), "from the ground it covers")
	assert_gt(float(ears.heard[0][2]), -0.01, "not from the far side")
	ears.heard.clear()
	_turn()
	assert_true(keeper.low, "the tide went out")
	assert_eq(ears.ids(), [&"tide_ebb"] as Array[StringName], "it is heard going out")


func test_solo_a_turn_far_from_any_tidal_ground_is_not_heard() -> void:
	_turn_to(true)
	var cells: Array[Vector2i] = WorldSounds.tidal_cells(keeper)
	var far_tiles: float = CreatureSoundTuning.standard().hear_tiles + 5.0
	body.global_position = IslandLayout.cell_center(cells[0]) + Vector2(0.0, 100000.0)
	assert_gt(body.global_position.distance_to(IslandLayout.cell_center(cells[0])) / 16.0, far_tiles)
	_turn()
	assert_eq(ears.heard.size(), 0, "beyond hearing, nothing")


func test_solo_standing_in_the_chamber_as_it_floods_splashes() -> void:
	_turn_to(true)
	keeper.chamber.append(body.cell())
	_turn()
	assert_has(ears.ids(), &"tide_flood", "the tide comes in")
	assert_has(ears.ids(), &"big_splash", "and the player in the chamber is caught by it")
	ears.heard.clear()
	_turn()
	assert_does_not_have(ears.ids(), &"big_splash", "going out does not splash")


func test_solo_the_king_tide_surges_in_and_ebbs_out() -> void:
	keeper.flood = [body.cell()] as Array[Vector2i]
	keeper.king = true
	sounds.step()
	assert_eq(ears.ids(), [&"tide_surge"] as Array[StringName], "the king tide rushes in")
	assert_true(bool(ears.heard[0][3]), "from the flooded sand")
	ears.heard.clear()
	keeper.king = false
	sounds.step()
	assert_eq(ears.ids(), [&"tide_ebb"] as Array[StringName], "and drains away")


func test_solo_each_step_of_the_last_tide_surges_and_the_last_is_louder() -> void:
	keeper.bar_floods = true
	keeper.set_physics_process(false)
	var steps: int = keeper.bar_steps()
	assert_gt(steps, 1, "the last tide climbs in steps")
	keeper.bar_step = 1
	sounds.step()
	assert_eq(ears.ids(), [&"tide_surge"] as Array[StringName], "a step is heard")
	assert_almost_eq(float(ears.heard[0][1]), 0.0, 0.001, "at its bank level")
	assert_false(bool(ears.heard[0][3]), "the sea all round, not placed")
	ears.heard.clear()
	keeper.bar_step = steps
	sounds.step()
	assert_eq(ears.ids(), [&"tide_surge"] as Array[StringName], "the last step is heard")
	assert_almost_eq(float(ears.heard[0][1]), CreatureSoundTuning.standard().tide_last_db, 0.001, "louder")


func test_solo_the_hurricane_surge_rises_and_ebbs() -> void:
	keeper.surge_level = 1
	sounds.step()
	keeper.surge_level = 2
	sounds.step()
	assert_eq(ears.ids(), [&"tide_surge", &"tide_surge"] as Array[StringName], "each rise is heard")
	ears.heard.clear()
	keeper.surge_level = 1
	sounds.step()
	assert_eq(ears.heard.size(), 0, "falling back a ring is not")
	keeper.surge_level = 0
	sounds.step()
	assert_eq(ears.ids(), [&"tide_ebb"] as Array[StringName], "the sea going back is")


func test_solo_a_new_island_only_seeds() -> void:
	keeper.king = true
	keeper.bar_step = 2
	keeper.surge_level = 3
	var fresh := TideKeeper.new()
	keeper.name = &"OldTide"
	fresh.name = TideKeeper.NAME
	shell.session.add_child(fresh)
	fresh.setup(shell.session, shell.island.built, 7)
	fresh.king = true
	fresh.bar_step = 2
	fresh.surge_level = 3
	fresh.low = not keeper.low
	sounds.step()
	assert_eq(ears.heard.size(), 0, "a tide first seen is not heard")


func test_solo_hearing_the_tide_changes_nothing() -> void:
	_turn_to(true)
	var revision: int = keeper.live.revision
	var low: bool = keeper.low
	_turn()
	revision = keeper.live.revision
	low = keeper.low
	var health: float = body.meters.value(DataEnums.Meter.HEALTH)
	var thirst: float = body.meters.value(DataEnums.Meter.THIRST)
	for i: int in range(3):
		sounds.step()
	assert_eq(keeper.live.revision, revision, "the ground is the keeper's alone")
	assert_eq(keeper.low, low, "the tide is the clock's alone")
	assert_eq(body.meters.value(DataEnums.Meter.HEALTH), health, "the reader takes no health")
	assert_eq(body.meters.value(DataEnums.Meter.THIRST), thirst, "nor thirst")
