extends GutTest
## el-ultimo-en-llegar with exactly 1 player, offline, through the real game: the secret cay's sea
## starts calm, however long the reef before it kept the party; a heavy find that rode with the raft
## lies on whatever beach the raft reached, the cay's included; one that rode with a raft lost at sea is
## lost with it.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CAY: StringName = &"cayo_sin_norte"
const COAST: StringName = &"coast_cay"
const MOTOR: StringName = &"wreck_motor"

var settings_path: String = UserTmp.path("test_el_ultimo_en_llegar_solo.cfg")
var shell: GameShell


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The motor aboard, the raft's crossing over with `integrity` left, and the party on `island_id`.
func _sail_to(island_id: StringName, integrity: float, launched: float = 100.0) -> void:
	shell.session.set_meta(HeavyLoads.CARGO_META, {"items": [MOTOR] as Array[StringName]})
	var result := CrossingResult.new()
	result.route_id = &"raft"
	result.launched = launched
	result.maximum = 100.0
	result.integrity = integrity
	result.broken = integrity <= 0.0
	shell.travel._results.append(result)
	shell.travel.travel(island_id)
	await wait_process_frames(2)
	assert_eq(shell.travel.island.layout.id, island_id)


# The motors lying beside the raft site of the island the party is on.
func _motors_by_the_site() -> int:
	var keeper := HeavyLoads.of(shell.session)
	var site: Vector2 = IslandLayout.cell_center(shell.travel.island.built.raft_site)
	return keeper.loads_near(site, MOTOR, 24.0).size() if keeper != null else 0


func test_solo_the_secret_cay_starts_calm() -> void:
	shell.session.sky.set_norte(3)
	await _sail_to(CAY, 100.0)
	assert_eq(shell.session.sky.norte, 0)


func test_solo_a_heavy_find_reaches_the_secret_cay() -> void:
	await _sail_to(CAY, 100.0)
	assert_eq(_motors_by_the_site(), 1)


func test_solo_a_heavy_find_reaches_the_next_island_with_the_raft() -> void:
	await _sail_to(COAST, 100.0)
	assert_eq(_motors_by_the_site(), 1)


func test_solo_a_raft_lost_at_sea_takes_its_heavy_find() -> void:
	await _sail_to(COAST, 0.0)
	assert_eq(_motors_by_the_site(), 0)
	assert_false(shell.session.has_meta(HeavyLoads.CARGO_META), "it does not wait for a later raft")


func test_solo_a_raft_the_landing_breaks_still_gives_it_up() -> void:
	await _sail_to(COAST, 20.0, 50.0)
	assert_null(shell.session.get_node_or_null(^"Raft"), "the lashings gave out")
	assert_eq(_motors_by_the_site(), 1, "but it came ashore")
