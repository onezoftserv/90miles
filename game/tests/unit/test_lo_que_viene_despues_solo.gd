extends GutTest
## mientras-duerme with exactly 1 player, offline, through the game shell: what an island knows of the one
## after it. The island ahead starts being made as soon as the party stands on the one before, and again
## when the heading turns, so no landing waits for it; and nobody follows the needle out of the last island.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const RUN_SEED: int = 3
var settings_path: String = UserTmp.path("test_lo_que_viene_despues_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	IslandSource.clear_cache()


func after_each() -> void:
	ShortJourney.restore()
	IslandSource.clear_cache()
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	return shell


# Whether the island the party sails to next is under way on a thread, or made already.
func _ahead(shell: GameShell) -> bool:
	var next: StringName = shell.travel.next_id()
	var index: int = shell.travel._next_index(next)
	if IslandSource.is_preparing(next, index, RUN_SEED):
		return true
	return IslandSource.prepare(next, index, RUN_SEED).is_empty()


func test_the_next_island_is_being_made_from_the_first_step_ashore() -> void:
	var shell := _shell()
	assert_true(_ahead(shell), "from the start of the run")
	shell.travel.travel(shell.travel.next_id())
	await wait_process_frames(2)
	assert_eq(shell.travel.history.current_index(), 2)
	assert_true(_ahead(shell), "and from every landing")


func test_a_turned_heading_starts_the_island_it_names() -> void:
	var shell := _shell()
	while shell.travel.next_offers().size() < 2 and not shell.travel.on_last_island():
		shell.travel.travel(shell.travel.next_id())
		await wait_process_frames(2)
	assert_gt(shell.travel.next_offers().size(), 1, "a fork ahead")
	var before: StringName = shell.travel.next_id()
	assert_true(shell.travel.turn_heading(1))
	assert_ne(shell.travel.next_id(), before)
	assert_true(_ahead(shell))


func test_the_needle_leads_out_of_any_island_but_the_last() -> void:
	ShortJourney.use()
	var shell := _shell()
	var tuning: SecretTuning = SecretTuning.standard()
	for id: StringName in [tuning.map_item_id, tuning.compass_item_id]:
		shell.session.body(1).inventory.add(id, 1)
	assert_true(shell.travel.needle_offered())
	shell.travel.travel(&"coast_cay")
	await wait_process_frames(2)
	assert_true(shell.travel.on_last_island())
	assert_false(shell.travel.needle_offered(), "from here there is only the Strait")
	assert_true(shell.travel.is_final_crossing())
