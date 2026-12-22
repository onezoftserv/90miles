extends GutTest
## patrol-sounds end to end with exactly 1 player, offline (specs/patrol-cues "Stepped landing
## warning", "The landing warning is drawn on the horizon band", "Pisadas", "The cues never change the
## simulation"): a solo run started from the shell as a player starts it, with the PatrolCues the
## shell attaches. The boat and the body are held still and their synced state is set by hand, so
## each check reads exactly what this peer would be shown. The checks read what AudioManager was
## asked for (sfx_placed), never an audio device; its repeat guard reads the wall clock, so it is
## forgotten before each step.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const TILE: float = 16.0
const Move := MovementStep.Move

var settings_path: String = UserTmp.path("test_patrol_sounds_solo.cfg")
var shell: GameShell
var cues: PatrolCues
var body: PlayerBody
var boat: Creature
var tuning: PatrolCueTuning
var bank: SoundBank
# Each placed sound: [id, db_offset, pan, pitch].
var placed: Array[Array] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	AudioManager.stop_loops()
	AudioManager.reset_guard()
	placed.clear()
	AudioManager.sfx_placed.connect(_on_placed)
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	WeatherManager.stop()
	body = shell.session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	await wait_physics_frames(3)
	WeatherManager.stop()
	body.auto_advance = false
	body.set_physics_process(false)
	cues = shell.hud.get_node_or_null(^"PatrolCues") as PatrolCues
	cues.set_process(false)
	tuning = cues.tuning
	bank = load(SoundBank.STANDARD_PATH) as SoundBank
	var spawner := shell.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	spawner.apply_phase(WeatherManager.phase())
	spawner.set_physics_process(false)
	boat = spawner.creatures(&"patrol_boat")[0]
	boat.set_physics_process(false)
	cues.step(0.0)
	placed.clear()


func after_each() -> void:
	if AudioManager.sfx_placed.is_connected(_on_placed):
		AudioManager.sfx_placed.disconnect(_on_placed)
	AudioManager.stop_loops()
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _on_placed(id: StringName, db_offset: float, pan: float, pitch: float) -> void:
	placed.append([id, db_offset, pan, pitch])


# The boat's squad rows in to a landing `tiles_east` of the player, `row` of the way there.
func _row_in(tiles_east: float, row: float) -> void:
	var at: Vector2 = body.global_position / TILE + Vector2(tiles_east, 0.0)
	boat.state_id = PatrolRoute.State.DOCKED
	boat.squad_state = PatrolRoute.Squad.ROWING_IN
	boat.landing = Vector2i(floori(at.x), floori(at.y))
	boat.dinghy_t = row
	AudioManager.reset_guard()
	cues.step(0.1)
	shell.hud.patrol_horizon.tick()


# Moves the held body `tiles` east as `movement`, in 0.1-tile frames.
func _move(movement: Move, tiles: float) -> void:
	body.movement_state = movement
	for i: int in roundi(tiles * 10.0):
		body.global_position += Vector2(TILE / 10.0, 0.0)
		AudioManager.reset_guard()
		cues.step(1.0 / 60.0)


func _ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for row: Array in placed:
		ids.append(row[0])
	return ids


# --- the rig ----------------------------------------------------------------------------------------

func test_a_solo_run_has_one_patrol_cues_with_a_ring_at_the_players_feet() -> void:
	assert_eq(shell.session.peer_ids().size(), 1, "one offline player")
	assert_true(shell.session.multiplayer.multiplayer_peer is OfflineMultiplayerPeer, "no hosting, no port")
	assert_not_null(cues, "the shell attaches PatrolCues to the HUD")
	assert_eq(cues.local_peer, CoopSession.HOST_ID)
	assert_not_null(cues.ring)
	assert_eq(cues.ring.get_parent(), body, "the ripple follows the player")
	assert_not_null(boat, "the sandbar has its patrol boat")
	assert_eq(tuning.problems(), PackedStringArray())


# --- the stepped landing warning --------------------------------------------------------------------

func test_a_solo_player_hears_the_squad_close_in_step_by_step_from_its_landing_side() -> void:
	_row_in(8.0, 0.0)
	assert_eq(placed.size(), 1, "the first step as the dinghy sets out")
	for row: float in [0.2, 0.4, 0.5, 0.7, 0.8, 0.9, 1.0]:
		_row_in(8.0, row)
	assert_eq(placed.size(), tuning.step_count(), "one sound per step, and none in between")
	for i: int in placed.size():
		assert_eq(placed[i][0], tuning.step_cue(i))
		assert_almost_eq(placed[i][1] as float, tuning.step_level_db(i), 0.0001)
		assert_gt(placed[i][2] as float, 0.0, "a landing to the east sounds from the right")
		if i > 0:
			assert_gt(placed[i][1] as float, placed[i - 1][1] as float, "step %d is louder" % i)
			assert_true((placed[i][3] as float) >= (placed[i - 1][3] as float), "and no lower")
	# The dinghy beaches: the warning is over.
	boat.squad_state = PatrolRoute.Squad.ASHORE
	AudioManager.reset_guard()
	cues.step(0.1)
	assert_eq(placed.size(), tuning.step_count(), "nothing more once the squad is ashore")


func test_a_landing_to_the_west_sounds_from_the_left() -> void:
	_row_in(-8.0, 0.0)
	assert_eq(placed.size(), 1)
	assert_lt(placed[0][2] as float, 0.0)


func test_the_steps_follow_the_hosts_row_however_long_it_is() -> void:
	# The cue holds no clock: a row that jumps (a short row, a late frame) plays only the step reached.
	_row_in(8.0, 0.0)
	_row_in(8.0, 0.95)
	assert_eq(placed.size(), 2)
	assert_eq(placed[1][1] as float, tuning.step_level_db(tuning.step_count() - 1), "the last, loudest step")


func test_the_band_shows_the_landing_side_and_one_more_pip_each_step() -> void:
	var horizon: PatrolHorizon = shell.hud.patrol_horizon
	boat.state_id = PatrolRoute.State.LAP
	horizon.tick()
	var before: int = horizon.mark_count()
	_row_in(8.0, 0.0)
	assert_eq(horizon.mark_count(), before + 1, "the same band gains the landing's chip")
	var mark: int = horizon.mark_count() - 1
	assert_true(horizon.is_landing(mark))
	assert_true(horizon.is_lit(mark), "it does not blink")
	assert_eq(horizon.mark_rect(mark).size, PatrolHorizon.CHIP_SIZE, "the kit's boat chip")
	assert_gt(horizon.mark_rect(mark).get_center().x, PatrolHorizon.BAND_WIDTH / 2.0, "east of the viewer: the band's right half")
	assert_eq(horizon.pip_count(), tuning.step_count())
	assert_eq(horizon.lit_pips(mark), 1)
	var lit: Array[int] = []
	for row: float in [0.36, 0.66, 0.9]:
		_row_in(8.0, row)
		lit.append(horizon.lit_pips(horizon.mark_count() - 1))
	assert_eq(lit, [2, 3, 4] as Array[int])
	var first: Rect2 = horizon.pip_rect(mark, 0)
	var last: Rect2 = horizon.pip_rect(mark, horizon.pip_count() - 1)
	assert_gt(first.position.y, horizon.mark_rect(mark).end.y, "the pips sit under the chip")
	assert_gt(last.position.x, first.position.x)
	assert_true(last.end.x <= PatrolHorizon.BAND_WIDTH and first.position.x >= 0.0, "inside the band")
	_row_in(-8.0, 0.9)
	assert_lt(horizon.mark_rect(horizon.mark_count() - 1).get_center().x, PatrolHorizon.BAND_WIDTH / 2.0, "west: the left half")
	boat.squad_state = PatrolRoute.Squad.ASHORE
	horizon.tick()
	assert_eq(horizon.mark_count(), before, "gone when the squad is ashore")
	horizon.screen_shown = true
	boat.squad_state = PatrolRoute.Squad.ROWING_IN
	horizon.tick()
	assert_eq(horizon.mark_count(), 0, "nothing under a screen")


func test_a_boat_first_seen_mid_row_only_seeds() -> void:
	boat.state_id = PatrolRoute.State.DOCKED
	boat.squad_state = PatrolRoute.Squad.ROWING_IN
	boat.landing = Vector2i(floori(body.global_position.x / TILE) + 8, floori(body.global_position.y / TILE))
	boat.dinghy_t = 0.5
	var late := PatrolCues.new()
	shell.hud.add_child(late)
	late.set_process(false)
	late.bind(shell.session, CoopSession.HOST_ID)
	late.step(0.1)
	assert_eq(placed.size(), 0, "nothing old is played")
	boat.dinghy_t = 0.7
	AudioManager.reset_guard()
	late.step(0.1)
	assert_eq(placed.size(), 1, "the next step is")
	late.free()


# --- pisadas ----------------------------------------------------------------------------------------

func test_steps_on_land_draw_no_ring_because_the_patrol_does_not_hear_them() -> void:
	for movement: Move in [Move.WALK, Move.RUN, Move.CROUCH]:
		placed.clear()
		_move(movement, 2.0)
		assert_eq(placed.size(), int(2.0 / tuning.stride_tiles), "one step per stride (move %d)" % movement)
		for row: Array in placed:
			assert_eq(row[0], tuning.land_cue_id)
			assert_lt(row[1] as float, tuning.loud_db, "under a noise the patrol answers")
			assert_eq(row[2], 0.0, "your own feet are in the middle")
	assert_eq(cues.ring.pulse_count(), 0)


func test_a_stroke_is_as_loud_as_the_boats_water_rule_makes_it_and_the_ring_is_its_radius() -> void:
	var patrol: PatrolData = boat.data.patrol
	_move(Move.SWIM, 2.5)
	assert_eq(placed.size(), int(2.5 / tuning.stroke_tiles))
	assert_eq(placed[0][0], tuning.water_cue_id)
	var loudness: float = patrol.water_spot_radius_tiles / patrol.noise_alert_min_radius_tiles
	assert_almost_eq(placed[0][1] as float, lerpf(tuning.quiet_db, tuning.loud_db, loudness), 0.0001)
	assert_gt(placed[0][1] as float, tuning.run_db, "louder than any step on land")
	assert_eq(cues.ring.pulse_count(), placed.size(), "a ripple per stroke")
	assert_almost_eq(cues.ring.pulse_reach(0), patrol.water_spot_radius_tiles * TILE, 0.001, "out to the boat's own radius")
	assert_eq(cues.heard_now().reach_tiles, patrol.water_spot_radius_tiles)


func test_a_dive_is_quiet_and_rippleless_and_so_is_a_swim_in_fog() -> void:
	_move(Move.DIVE, 2.5)
	assert_gt(placed.size(), 0)
	assert_almost_eq(placed[0][1] as float, tuning.quiet_db, 0.0001, "under the water nobody picks you up")
	assert_eq(cues.ring.pulse_count(), 0)
	placed.clear()
	cues.senses_source = func() -> Array[DataEnums.Sense]: return [DataEnums.Sense.SIGHT] as Array[DataEnums.Sense]
	_move(Move.SWIM, 2.5)
	assert_almost_eq(placed[0][1] as float, tuning.quiet_db, 0.0001, "fog blinds the water rule")
	assert_eq(cues.ring.pulse_count(), 0)


func test_floating_still_ripples_now_and_then_and_standing_still_on_land_does_not() -> void:
	body.movement_state = Move.FLOAT
	cues.step(tuning.still_ripple_s * 0.6)
	assert_eq(placed.size(), 0)
	cues.step(tuning.still_ripple_s * 0.6)
	assert_eq(_ids(), [tuning.water_cue_id] as Array[StringName])
	assert_eq(cues.ring.pulse_count(), 1)
	placed.clear()
	body.movement_state = Move.WALK
	cues.step(tuning.still_ripple_s * 3.0)
	assert_eq(placed.size(), 0)


func test_a_downed_or_captive_or_dragged_player_makes_no_step() -> void:
	body.downed = true
	_move(Move.WALK, 2.0)
	body.downed = false
	body.captive = true
	_move(Move.SWIM, 2.5)
	body.captive = false
	_move(Move.DRAGGED, 2.0)
	assert_eq(placed.size(), 0)
	assert_eq(cues.ring.pulse_count(), 0)


# --- no simulation change ---------------------------------------------------------------------------

func test_the_cues_write_nothing_to_the_boat_or_the_body() -> void:
	_row_in(8.0, 0.4)
	var boat_before: Array = [boat.state_id, boat.squad_state, boat.landing, boat.dinghy_t, boat.position, boat.alert_serial, boat.squad_serial]
	_move(Move.SWIM, 2.5)
	var at: Vector2 = body.global_position
	var body_before: Array = [body.movement_state, body.stealth_state, body.spot_meter.seconds if &"seconds" in body.spot_meter else 0.0, body.meters.energy, body.meters.health]
	for i: int in 30:
		AudioManager.reset_guard()
		cues.step(0.1)
		shell.hud.patrol_horizon.tick()
	assert_eq([boat.state_id, boat.squad_state, boat.landing, boat.dinghy_t, boat.position, boat.alert_serial, boat.squad_serial], boat_before)
	assert_eq([body.movement_state, body.stealth_state, body.spot_meter.seconds if &"seconds" in body.spot_meter else 0.0, body.meters.energy, body.meters.health], body_before)
	assert_eq(body.global_position, at)
	assert_eq(shell.session.world_events.noise_count if &"world_events" in shell.session else 0, 0, "no noise is raised on the bus")
	cues.free()
	assert_false(is_instance_valid(body.get_node_or_null(^"NoiseRing")) and not body.get_node(^"NoiseRing").is_queued_for_deletion(), "the ring goes with the cues")
