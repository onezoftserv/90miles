extends GutTest
## el-almendron-hundido (escape-routes "Almendrón capture"; balsero-lore 9b.1): a capture after the
## car crossing sets `almendron_hundido`, and every chain row that offers the almendrón needs the flag
## unset (`extra_requirements`, FLAG_SET negated), so the island the party is sent back to offers no
## car and still offers the raft. With exactly 1 player, offline, through the shell.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CASERIO: IslandLayoutData = preload("res://resources/islands/variants/coast_cay_caserio.tres")
const SUNK: StringName = &"almendron_hundido"
const CAR: StringName = &"almendron"
const RAFT: StringName = &"raft"
const REEF: StringName = &"reef_traps"
const STORM: StringName = &"storm_family"
var settings_path: String = UserTmp.path("test_almendron_hundido_settings.cfg")

var shell: GameShell
var session: CoopSession
var body: PlayerBody


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	FixtureIslands.put_in()


func after_each() -> void:
	ShortJourney.restore()
	FixtureIslands.take_out()
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _start() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	session = shell.session
	body = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false


func _sunk_record() -> RunRecord:
	var record := RunRecord.new()
	record.set_flag(SUNK)
	return record


# Every row that offers the car carries the gate.
func test_every_almendron_row_needs_the_car_not_sunk() -> void:
	var rows: Array[ChainRouteEntryData] = []
	for id: StringName in GameState.content.list_ids(&"chains"):
		var chain := GameState.content.get_entry(&"chains", id) as ChainData
		if chain == null:
			continue
		rows.append_array(chain.routes)
		for variant: ChainVariantData in chain.variants:
			if variant != null:
				rows.append_array(variant.routes)
	rows.append_array(CASERIO.route_rows)
	var seen: int = 0
	for row: ChainRouteEntryData in rows:
		if row == null or row.route_id != CAR:
			continue
		seen += 1
		var gated: bool = false
		for condition: ConditionData in row.extra_requirements:
			if condition.kind == ConditionData.Kind.FLAG_SET and condition.ref_id == SUNK and condition.negate:
				gated = true
		assert_true(gated, "an almendrón row needs %s unset" % SUNK)
	assert_gte(seen, 3, "the reef, the resort and the fishing village offer the car")


func test_without_the_flag_no_row_is_shut() -> void:
	assert_eq(IslandRoutes.closed_by_run(RunRecord.new(), REEF), [] as Array[StringName])
	assert_eq(IslandRoutes.closed_by_run(RunRecord.new(), STORM), [] as Array[StringName])
	assert_eq(IslandRoutes.closed_by_run(RunRecord.new(), &"", CASERIO.route_rows), [] as Array[StringName])
	assert_eq(IslandRoutes.closed_by_run(null, REEF), [] as Array[StringName], "no run, nothing shut")


func test_a_sunk_car_shuts_the_car_rows_and_nothing_else() -> void:
	var record := _sunk_record()
	assert_eq(IslandRoutes.closed_by_run(record, REEF), [CAR] as Array[StringName], "the reef")
	assert_eq(IslandRoutes.closed_by_run(record, STORM), [CAR] as Array[StringName], "the resort's row")
	assert_eq(IslandRoutes.closed_by_run(record, &"", CASERIO.route_rows), [CAR] as Array[StringName], "the fishing village")
	assert_eq(IslandRoutes.closed_by_run(record, &"sandbar"), [] as Array[StringName], "a chain with no car")


# Spec scenario "Solo captured after using the car", 1 player, offline.
func test_solo_capture_after_the_car_sinks_it_and_the_island_offers_no_car() -> void:
	_start()
	var before := IslandRoutes.new()
	add_child_autofree(before)
	before.setup(session, [RAFT, CAR] as Array[StringName], REEF)
	assert_true(before.offered.any(func(route: RouteData) -> bool: return route.id == CAR), "the car is offered before")
	session.run_record.set_flag(&"almendron_a_bordo")
	var patrol: PatrolData = (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	var keeper := CaptureScene.of(session)
	CaptureRules.capture(body, body, patrol)
	keeper.on_captured(body, null)
	await wait_process_frames(2)
	var guard: int = 0
	while keeper.playing and guard < 40:
		keeper.skip()
		guard += 1
	await wait_process_frames(3)
	assert_true(session.run_record.has_flag(SUNK), "the capture sank the car")
	var after := IslandRoutes.new()
	add_child_autofree(after)
	after.setup(session, [RAFT, CAR] as Array[StringName], REEF)
	var ids: Array[StringName] = []
	for route: RouteData in after.offered:
		ids.append(route.id)
	assert_false(ids.has(CAR), "no almendrón once it went down")
	assert_true(ids.has(RAFT), "the raft is still offered")
