extends GutTest
## los-que-se-quedan with exactly 1 player, offline, through the game shell: no hosting, no port, no
## second peer (island-generation "The chair on the family's porch"; endings-progression "Los que se
## quedan"). On the storm key the chair stands by the family's house and offers nothing until the hurricane
## has passed and the player has slept a day in the bed; then one hold ends the run there, though the island
## names a next one: no landing, the "Se quedaron" heading, the scene on the card, the level unmoved. A
## player who never sits sails on, and the resort has no chair.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CICLON := preload("res://tests/unit/test_el_ciclon_solo.gd")
const BOTE := preload("res://tests/unit/test_el_bote_amarrado_solo.gd")
const CHAIN: StringName = &"storm_family"
const HOUSE: StringName = &"casa_de_la_familia"
const SLEPT_FLAG: StringName = &"cama_familia_dormida"
const RUN_SEED: int = 1
const LAND_S: float = 20.0
const SUMMARY_S: float = 10.0
const LEVEL: int = 3
var settings_path: String = UserTmp.path("test_los_que_se_quedan_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(CICLON.storm_journey())
	# el-hotel: the family's storm key, whatever the run seed draws.
	ChainVariants.pin(CHAIN, &"")


func after_each() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo shell on the storm key with the sky's clock stopped (the test turns it), an empty bag and the
# rest keeper stepped by hand. Null when the travel did not land there.
func _on_the_key() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	assert_eq(shell.travel.next_id(), CHAIN)
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return CICLON.on_the_key(shell), LAND_S)
	if not CICLON.on_the_key(shell):
		return null
	WeatherManager.stop()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	return shell


static func _chair(shell: GameShell) -> StayChair:
	return shell.session.get_node_or_null(NodePath(StayChair.NAME_PREFIX + String(HOUSE))) as StayChair


func test_the_chair_waits_for_the_storm_and_the_bed_then_one_hold_ends_the_run() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell, "landed on the storm key")
	if shell == null:
		return
	LibretaKeeper.of(shell.session).perfil.experiencia_level = LEVEL
	var chair := _chair(shell)
	assert_not_null(chair, "the session holds Stay_casa_de_la_familia")
	if chair == null:
		return
	var me := shell.session.body(1)
	me.global_position = chair.global_position
	assert_false(chair.usable_by(me), "nothing offered while the hurricane is warned")
	chair.use(me)
	assert_eq(chair.said.size(), 0, "and a hold says nothing")
	CICLON._turn(shell, CICLON.WARNING_S + CICLON.STORM_S + 1.0)
	assert_false(chair.usable_by(me), "nor before a day in the bed")
	shell.session.run_record.set_flag(SLEPT_FLAG)
	assert_true(chair.usable_by(me), "offered now")
	assert_eq(chair.hold_time_for(me), 4.0, "a long hold: it ends the run")
	me.meters.downed = true
	assert_false(chair.usable_by(me), "not to one who is down")
	me.meters.downed = false
	assert_false(shell.travel.next_id().is_empty(), "the island names a next one")
	var talk: Array[StringName] = BOTE._talks(shell, 2)
	assert_has(talk, &"rosita_cama_quedense")
	assert_eq(talk.back(), &"rosita_silla", "Rosita says what the chair is")
	me.global_position = chair.global_position
	chair.use(me)
	assert_true(chair.ended, "a lone player is the whole party")
	assert_true(await wait_until(func() -> bool: return shell.flow == GameShell.Flow.SUMMARY, SUMMARY_S), "the summary shows")
	if shell.flow != GameShell.Flow.SUMMARY:
		return
	var screen := shell.screen as SummaryScreen
	var shown: RunSummary = screen.summary
	assert_eq(shown.ending_id, DataEnums.Ending.SE_QUEDARON)
	assert_true(shown.stayed)
	assert_false(shown.landed, "no landing")
	assert_eq(shown.experiencia_after, LEVEL, "and no loss: the level stays")
	assert_eq(screen.heading.text, SummaryScreen.STAYED_HEADING)
	assert_not_null(screen.ending, "the card plays")
	if screen.ending != null:
		assert_eq(screen.ending.texts()[0], "Los que se quedan.")
		screen.ending.set_process(false)
		screen.ending.advance(600.0)
	var perfil := LibretaKeeper.of(shell.session).perfil if shell.session != null else null
	if perfil != null:
		assert_eq(perfil.run_log[0]["end"], RecuerdosKeeper.STAYED_CAUSE)
		# Re-pinned 2026-12-22 (lo-ganado): a run whose ending was read goes by the ending's name in the log.
		assert_true(RecuerdosScreen.log_text(perfil).contains(Finales.title(&"ending_se_quedaron")), "the log says so")


func test_a_player_who_never_sits_goes_on() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell, "landed on the storm key")
	if shell == null:
		return
	CICLON._turn(shell, CICLON.WARNING_S + CICLON.STORM_S + 1.0)
	shell.session.run_record.set_flag(SLEPT_FLAG)
	var chair := _chair(shell)
	shell.session.body(1).global_position = chair.global_position
	await wait_physics_frames(5)
	assert_false(chair.ended, "standing by it says nothing")
	assert_false(shell.travel.stayed)
	assert_eq(shell.travel.check(), IslandTravel.Outcome.PLAYING)


func test_no_chair_at_the_resort() -> void:
	ChainVariants.pin(CHAIN, &"hotel")
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell, "landed on the storm key")
	if shell == null:
		return
	for node: Node in shell.session.get_children():
		assert_false(node is StayChair, "%s: no chair at the hotel" % node.name)
