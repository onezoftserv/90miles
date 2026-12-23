extends GutTest
## lo-que-falta-por-decir ashore, through the shell with exactly 1 player, offline: what lies about the player
## while they are on the ground, and what else the hunt by hand found on an island.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const FRAME_S: float = 0.016

var settings_path: String = UserTmp.path("test_lo_que_falta_por_decir_settings.cfg")
var shell: GameShell
var hud: RunHud
var body: PlayerBody
var card: LibretaCard


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _run() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 3
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	WeatherManager.sky.weather.rolls_enabled = false
	hud = shell.hud
	body = shell.session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	hud.prompt.set_physics_process(false)
	hud.strip.set_process(false)
	card = LibretaKeeper.of(shell.session).card
	card.set_process(false)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")


func test_solo_on_the_ground_nothing_offers_to_hit_and_no_page_shows() -> void:
	_run()
	body.inventory.from_net([])
	body.inventory.add(&"machete", 1)
	hud.strip.select(0)
	hud.strip._process(FRAME_S)
	assert_string_contains(hud.strip.item_line.text, "Pegar")
	card.clear()
	card.show_page("Día 1", "Una página.", 5.0)
	card._process(FRAME_S)
	assert_true(card.visible)
	var left_s: float = card.time_left()
	body.set_downed(true)
	assert_true(hud.viewer_in_trouble())
	hud.strip._process(FRAME_S)
	assert_false(hud.strip.item_line.text.contains("Pegar"), hud.strip.item_line.text)
	card._process(1.0)
	assert_false(card.visible, "the page waits")
	body.set_downed(false)
	card._process(FRAME_S)
	assert_true(card.visible, "and comes back with its time")
	assert_almost_eq(card.time_left(), left_s, 0.1)


func test_solo_the_rafts_list_stays_open_all_along_it() -> void:
	_run()
	shell.island.beach_raft(100.0)
	var raft := shell.session.get_node("Raft") as Raft
	var span: Vector2 = raft.interactable.global_position - raft.work_point.global_position
	assert_false(span.is_zero_approx(), "the raft lies along the beach")
	for share: float in [0.0, 0.5, 1.0]:
		body.global_position = raft.work_point.global_position + span * share + Vector2(0.0, 12.0)
		hud.craft_list.open_raft(raft)
		hud.craft_list._process(FRAME_S)
		assert_true(hud.craft_list.is_open(), "%.1f of the way along it" % share)
		hud.craft_list.close()
	body.global_position = raft.work_point.global_position + Vector2(0.0, 80.0)
	hud.craft_list.open_raft(raft)
	hud.craft_list._process(FRAME_S)
	assert_false(hud.craft_list.is_open(), "walking off shuts it")
