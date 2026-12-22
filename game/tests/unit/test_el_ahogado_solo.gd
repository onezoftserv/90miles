extends GutTest
## el-ahogado with exactly 1 player, offline, through the game shell on a journey whose second stop is the
## shipwreck reef (island-generation "The drowned man"): he lies on the shore by the bow; a lone player
## covers him with stones, which takes a while and strength, and gets his letters and some peace; or takes
## the packet at once and is ashamed of it; too tired, the stones are refused; Yunior's uncle's watch is on
## him while Yunior travels, once a run; the letters read page by page on the card.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CARGUERO_SOLO: GDScript = preload("res://tests/unit/test_el_carguero_solo.gd")
const CHAIN: StringName = &"wreck_freighter"
const PIECE: StringName = &"el_ahogado"
const SITE: NodePath = ^"SetPiece_el_ahogado"
const LETTERS: StringName = &"cartas_de_la_yuma"
const WATCH: StringName = &"reloj_del_tio"
const YUNIOR: StringName = &"companion_yunior_alive"
const RUN_SEED: int = 3
const LAND_S: float = 20.0

var settings_path: String = UserTmp.path("test_el_ahogado_solo_settings.cfg")
var shell: GameShell


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	Journey.use(CARGUERO_SOLO._carguero_journey())
	SetPieceSites.pin(PIECE, true)


func after_each() -> void:
	SetPieceSites.hold_off()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The lone player on the reef, standing by him; null when it was not reached.
func _by_him() -> PlayerBody:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN), LAND_S)
	if shell.travel.history.current_id() != CHAIN:
		return null
	WeatherManager.stop()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	body.set_physics_process(false)
	if _site() == null:
		return null
	body.global_position = _site().global_position
	body.meters.energy = 90.0
	body.meters.morale = 50.0
	return body


func _site() -> SetPieceSite:
	return shell.session.get_node_or_null(SITE) as SetPieceSite


func _frame_shown() -> int:
	return (_site().look as SetPieceProp).frame


func test_solo_covers_him_with_stones() -> void:
	var body: PlayerBody = await _by_him()
	assert_not_null(body, "the lone player by the drowned man")
	if body == null:
		return
	assert_eq(_frame_shown(), 0, "as the sea left him")
	var panel := shell.hud.set_piece_panel
	assert_true(panel.show_for(_site()), "a press opens the panel")
	assert_eq(_site().shown_choices(body).size(), 2)
	body.meters.energy = 10.0
	assert_false(_site().decide(CoopSession.HOST_ID, &"enterrar"), "too tired for stones")
	body.meters.energy = 90.0
	assert_true(_site().decide(CoopSession.HOST_ID, &"enterrar"))
	assert_true(_site().is_open(), "stones take a while")
	assert_almost_eq(_site().wait_left_s(), 45.0, 0.5)
	assert_eq(body.inventory.count_id(LETTERS), 0)
	WeatherManager.sky.advance(46.0)
	_site().step()
	assert_false(_site().is_open(), "the last stone")
	assert_eq(_frame_shown(), 1, "a grave with a cross")
	assert_eq(body.inventory.count_id(LETTERS), 1, "his letters go with them")
	assert_almost_eq(body.meters.energy, 70.0, 0.01)
	assert_almost_eq(body.meters.morale, 62.0, 0.01, "and some peace")
	assert_eq(body.inventory.count_id(WATCH), 0, "no watch: Yunior is not with them")
	assert_true(shell.session.run_record.has_flag(SetPieceSites.flag_of(PIECE, &"enterrar")))


func test_solo_takes_the_packet_and_goes() -> void:
	var body: PlayerBody = await _by_him()
	assert_not_null(body)
	if body == null:
		return
	shell.session.run_record.set_flag(YUNIOR)
	assert_true(_site().decide(CoopSession.HOST_ID, &"registrar"))
	assert_false(_site().is_open(), "at once")
	assert_eq(_frame_shown(), 2, "still there, his pocket empty")
	assert_eq(body.inventory.count_id(LETTERS), 1)
	assert_eq(body.inventory.count_id(WATCH), 1, "and the Russian watch, for Yunior")
	assert_true(shell.session.run_record.has_flag(FoundPages.flag_of(WATCH)), "given out for this run")
	assert_almost_eq(body.meters.morale, 42.0, 0.01, "nobody is proud of it")


func test_solo_a_watch_already_found_is_not_on_him() -> void:
	var body: PlayerBody = await _by_him()
	assert_not_null(body)
	if body == null:
		return
	shell.session.run_record.set_flag(YUNIOR)
	shell.session.run_record.set_flag(FoundPages.flag_of(WATCH))
	assert_true(_site().decide(CoopSession.HOST_ID, &"registrar"))
	assert_eq(body.inventory.count_id(LETTERS), 1)
	assert_eq(body.inventory.count_id(WATCH), 0, "an empty raft had it before")


func test_solo_one_watch_a_run_from_a_page_or_from_him() -> void:
	var body: PlayerBody = await _by_him()
	assert_not_null(body)
	if body == null:
		return
	var pages := FoundPages.of(shell.session)
	var page := FoundPage.new()
	page.item_id = WATCH
	page.poi_id = &"balsa_del_hijo"
	page.from_island = 1
	page.islands_per_run = 1
	page.scaled_by_finds = false
	pages.table = FoundPageTable.new()
	pages.table.pages = [page] as Array[FoundPage]
	shell.session.run_record.set_flag(FoundPages.flag_of(WATCH))
	assert_eq(pages.lay().size(), 0, "he gave it: no raft lays a second one")
	shell.session.run_record.clear_flag(FoundPages.flag_of(WATCH))
	assert_eq(pages.lay().size(), 1, "nobody gave it: it lies by the raft")
	assert_true(shell.session.run_record.has_flag(FoundPages.flag_of(WATCH)), "and he no longer has it")
	assert_eq(pages.lay().size(), 1, "the same island loaded again lays it again")


func test_solo_reads_the_letters() -> void:
	var body: PlayerBody = await _by_him()
	assert_not_null(body)
	if body == null:
		return
	assert_true(_site().decide(CoopSession.HOST_ID, &"registrar"))
	var slot: int = -1
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == LETTERS:
			slot = i
	assert_gte(slot, 0)
	if slot < 0:
		return
	var before: float = body.meters.morale
	assert_eq(ItemUser.check(body, slot, 0), ItemUser.Reason.OK)
	assert_true(ItemUser.use(body, slot, 0))
	assert_almost_eq(body.meters.morale, before + 10.0, 0.01, "somebody had a bed for him")
	assert_eq(body.inventory.count_id(LETTERS), 1, "kept")
	ItemUser.use(body, slot, 0)
	assert_almost_eq(body.meters.morale, before + 10.0, 0.01, "once")
