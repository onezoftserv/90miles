extends GutTest
## el-acta (guardacostas-stealth "Capture outcome", "The patrol stands off after a capture", "A second
## capture on one visit"), with exactly 1 player, offline, through the shell on the real sandbar and
## coast cay:
## - a capture that sends the player back lands them with the island's patrol in port for its
##   stand-off: no boat, no launch seen by day; then the boat comes back with its horizon warning;
## - a second capture on the visit the first one began sets the player down on that island's beach:
##   the same island as it was (its raft site untouched), the fire sources gone, the boat to port;
## - a crossing's landing closes the acta, so the next capture sends the player back again;
## - a good plea still releases onward, and the island it lands on starts with its patrol in port;
## - the scene's data: the outcome that stays has no travel, takes the fire sources and ranks between
##   the plea's release and the returns.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
var settings_path: String = UserTmp.path("test_el_acta_settings.cfg")
const COAST: StringName = &"coast_cay"
const SANDBAR: StringName = &"sandbar"
const BOAT: StringName = &"patrol_boat"

var shell: GameShell
var session: CoopSession
var body: PlayerBody
var keeper: CaptureScene
var patrol: PatrolData
var lines: Array[StringName] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	lines = []
	patrol = (GameState.content.get_entry(&"creatures", BOAT) as CreatureData).patrol


func after_each() -> void:
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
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
	WeatherManager.sky.weather.rolls_enabled = false
	keeper = CaptureScene.of(session)
	keeper.line_changed.connect(func() -> void: lines.append(keeper.current_line_id))
	await wait_physics_frames(3)


func _spawner() -> CreatureSpawner:
	return session.get_node_or_null(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner


func _boats() -> Array[Creature]:
	var spawner := _spawner()
	return spawner.creatures(BOAT) if spawner != null else [] as Array[Creature]


# A soldier's capture of the solo player: the whole party, so the scene begins.
func _capture() -> void:
	lines.clear()
	CaptureRules.capture(body, body, patrol)
	keeper.on_captured(body, null)
	await wait_process_frames(2)


# Plays the scene to its end, line by line, and lets the island that follows start its creatures.
func _play_out() -> void:
	var guard: int = 0
	while keeper.playing and guard < 40:
		keeper.skip()
		guard += 1
	await wait_physics_frames(3)


func _first_landing() -> Vector2:
	return IslandLayout.cell_center(shell.island.built.landing_cells()[0])


# --- the stand-off -----------------------------------------------------------------------------------

func test_the_patrol_boat_waits_300_s_in_port() -> void:
	assert_eq(patrol.capture_standoff_s, 300.0)


func test_a_restart_lands_with_the_patrol_in_port_until_its_standoff_ends() -> void:
	await _start()
	assert_false(_boats().is_empty(), "the sandbar has its boat at the start of the run")
	await _capture()
	await _play_out()
	# gente-con-memoria: caught on the first cay there is no cay before to name, and he goes once the act is read.
	assert_true(lines.has(&"captura_primer_cayo_singular"), "left on the cay it was caught on")
	assert_lt(lines.find(&"captura_return_acta"), lines.find(&"captura_puerto"), "after the act")
	assert_eq(lines.back(), &"captura_puerto", "Rodríguez says he is off to port")
	assert_eq(shell.island.layout.id, SANDBAR, "island 1 restarts island 1")
	assert_false(body.left_island, "in play")
	assert_true(session.run_record.has_flag(CaptureScene.ACTA_FLAG), "the visit has its acta")
	var spawner := _spawner()
	assert_true(_boats().is_empty(), "no boat while it is in port")
	assert_almost_eq(spawner.patrol_in_port_s(), patrol.capture_standoff_s, 0.5)
	# By day the guard sees every launch, but there is no boat to see this one.
	WeatherManager.sky.start_at(100.0)
	assert_eq(WeatherManager.phase(), DataEnums.DayPhase.DAY)
	assert_null(LaunchSight.seen_in(session, _first_landing()), "a launch now is not seen")
	spawner._tick_port(patrol.capture_standoff_s - 1.0)
	assert_true(_boats().is_empty(), "still in port a second before")
	spawner._tick_port(1.5)
	var boats := _boats()
	assert_eq(boats.size(), 1, "back from port")
	assert_eq(spawner.patrol_in_port_s(), 0.0)
	assert_eq(boats[0].state_id, PatrolRoute.State.HORIZON, "it comes back with its horizon warning")
	assert_not_null(LaunchSight.seen_in(session, _first_landing()), "and by day it sees a launch again")


# --- a second capture on one visit ------------------------------------------------------------------

func test_a_second_capture_on_the_visit_sets_the_player_down_on_the_same_beach() -> void:
	await _start()
	await _capture()
	await _play_out()
	assert_eq(shell.island.layout.id, SANDBAR)
	var island_before: SandbarIsland = shell.island
	var site := session.get_node_or_null(NodePath(SandbarIsland.RAFT_SITE_NAME)) as BuildSite
	assert_not_null(site, "the restarted sandbar has its raft site")
	site.deposited[&"driftwood"] = 2
	_spawner()._tick_port(patrol.capture_standoff_s + 1.0)
	assert_eq(_boats().size(), 1, "the boat is back")
	body.inventory.add(&"lighter", 1)
	body.inventory.add(&"rope", 3)
	body.global_position = _first_landing() + Vector2(64.0, 32.0)
	await _capture()
	assert_true(keeper.playing)
	await _play_out()
	assert_true(lines.has(&"captura_aqui_singular"), "Rodríguez won't write a second acta so soon")
	assert_false(lines.has(&"captura_aqui_plural"))
	assert_true(lines.has(&"captura_puerto"))
	assert_eq(lines.back(), &"captura_aqui_acta", "the act closes the scene")
	assert_false(_said("captura_return_"), "not sent back")
	assert_same(shell.island, island_before, "the same island, not a new one")
	assert_eq(shell.travel.history.current_index(), 1)
	assert_same(session.get_node_or_null(NodePath(SandbarIsland.RAFT_SITE_NAME)), site, "its raft site as it was")
	assert_eq(site.deposited.get(&"driftwood", 0), 2)
	assert_false(body.captive)
	assert_false(body.left_island, "in play again")
	assert_true(body.visible)
	assert_eq(body.global_position, _first_landing(), "on the first landing cell")
	assert_eq(body.inventory.count_id(&"lighter"), 0, "the fire sources go")
	assert_eq(body.inventory.count_id(&"rope"), 3, "the rest stays")
	assert_false(keeper.playing)
	assert_eq(shell.travel.check(), IslandTravel.Outcome.PLAYING, "nothing moves the party on")
	assert_true(_boats().is_empty(), "the boat went to port with its squad")
	assert_almost_eq(_spawner().patrol_in_port_s(), patrol.capture_standoff_s, 0.5)
	assert_true(session.run_record.has_flag(CaptureScene.ACTA_FLAG), "still the visit the acta began")
	await wait_physics_frames(3)
	assert_same(shell.island, island_before, "and no travel follows")
	assert_eq(shell.flow, GameShell.Flow.RUN)
	_spawner()._tick_port(patrol.capture_standoff_s + 1.0)
	assert_eq(_boats().size(), 1, "as many boats come back as left")


# Whether the scene said a line whose id begins with `prefix`, whichever of its ways (otra-planilla).
func _said(prefix: String) -> bool:
	return lines.any(func(id: StringName) -> bool: return String(id).begins_with(prefix))


func test_a_crossing_landing_closes_the_acta() -> void:
	await _start()
	await _capture()
	await _play_out()
	assert_true(session.run_record.has_flag(CaptureScene.ACTA_FLAG))
	shell.travel.travel(COAST)
	await wait_physics_frames(3)
	assert_eq(shell.island.layout.id, COAST)
	assert_false(session.run_record.has_flag(CaptureScene.ACTA_FLAG), "a crossing's landing is a fresh visit")
	assert_eq(_spawner().patrol_in_port_s(), 0.0, "and its patrol is out as on any other")
	await _capture()
	await _play_out()
	assert_true(_said("captura_return_singular"), "sent back again, in other words (otra-planilla)")
	assert_false(_said("captura_aqui_"))
	assert_eq(shell.island.layout.id, SANDBAR)


func test_a_good_plea_still_releases_onward_and_the_next_cay_starts_with_its_patrol_in_port() -> void:
	await _start()
	await _capture()
	await _play_out()
	assert_eq(shell.island.layout.id, SANDBAR)
	FixtureBackgrounds.give(body, &"medico")
	body.meters.morale = 65.0
	await _capture()
	await _play_out()
	assert_true(lines.has(&"captura_plea_medico_singular"))
	assert_true(lines.has(&"captura_release_singular_acta"), "the plea's release outranks staying")
	assert_false(_said("captura_aqui_"))
	assert_eq(shell.island.layout.id, COAST, "released on the next cay")
	assert_true(_boats().is_empty(), "its boats are in port too")
	assert_gt(_spawner().patrol_in_port_s(), 0.0)


# --- the data ---------------------------------------------------------------------------------------

func test_the_outcome_that_stays_has_no_travel_and_ranks_between_the_release_and_the_returns() -> void:
	var scene := GameState.content.get_entry(&"dialogue", &"beat_la_captura") as DialogueData
	var stays: DialogueStateData = null
	var release: DialogueStateData = null
	var returns: Array[DialogueStateData] = []
	for entry: DialogueStateData in scene.states:
		if entry.state != &"outcome":
			continue
		var flags: Array[StringName] = []
		for condition: ConditionData in entry.conditions:
			if condition.kind == ConditionData.Kind.FLAG_SET:
				flags.append(condition.ref_id)
		if flags.has(CaptureScene.ACTA_FLAG):
			stays = entry
		elif entry.on_enter_effects.any(func(e: EffectData) -> bool: return e.kind == EffectData.Kind.TRAVEL_NEXT_ISLAND):
			release = entry
		else:
			# otra-planilla: another way to say the same is the same outcome.
			if not returns.any(func(kept: DialogueStateData) -> bool: return kept.conditions == entry.conditions):
				returns.append(entry)
	assert_not_null(stays, "an outcome for a visit that already has its acta")
	assert_not_null(release)
	assert_eq(returns.size(), 3, "the car's return, the first cay's (gente-con-memoria) and the plain one")
	assert_false(CaptureScene.travels(stays), "it sends the party nowhere")
	assert_true(CaptureScene.travels(release))
	var takes_fire: bool = stays.on_enter_effects.any(func(e: EffectData) -> bool:
		return e.kind == EffectData.Kind.TAKE_ITEMS_WITH_CAPABILITY and e.capability == DataEnums.Capability.LIGHT_FIRE)
	assert_true(takes_fire, "the fire sources go")
	assert_gt(release.priority, stays.priority, "a good plea still wins")
	for entry: DialogueStateData in returns:
		assert_true(CaptureScene.travels(entry))
		assert_gt(stays.priority, entry.priority, "staying beats being sent back")
