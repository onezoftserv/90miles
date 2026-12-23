extends GutTest
## el-chapuzon with exactly 1 player, offline, through the game shell: no hosting, no port, no second peer
## (island-generation "The patrol that stops", "Robbing the anchored boat", "The anchor ends at dusk";
## guardacostas-stealth "A boat at anchor", "The crew in the water sees"). The run starts on the sandbar;
## with the piece pinned to stand, the lone player crosses to the coast cay (island 2), where its keeper
## stands. On a morning lap the boat anchors and the player reads it. They dive to the stern, unseen under
## the water, surface when no swimmer is near, hold 2 s on «Registrar la lancha de la guardia» and come away
## with the flare and the life vest; the boat stays at anchor, and at dusk they read that Rodríguez is
## missing a vest. Surfacing beside a swimmer instead brings the shout and the boat after them. Nothing
## needs a teammate.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const PIECE: StringName = &"patrol_stops"
const ROBBED: StringName = &"set_piece:patrol_stops:robada"
const COAST: StringName = &"coast_cay"
const RUN_SEED: int = 3
const LAND_S: float = 20.0
const STEP_S: float = 0.1
const TILE: float = 16.0
## Ten in the morning and three in the afternoon (DayClock: 06:00 at 0 s, 30 s an hour): the run crosses
## in the afternoon, so no boat anchors before the test holds everything still.
const MORNING_S: float = 120.0
const AFTERNOON_S: float = 270.0
## How long the stern must stay unwatched for a surfacing and the 2 s hold.
const WINDOW_S: float = 3.5

var settings_path: String = UserTmp.path("test_el_chapuzon_solo_settings.cfg")
var words: HudText = HudText.load_default()
var shell: GameShell
var session: CoopSession
var body: PlayerBody
var keeper: Chapuzon
var boat: Creature
var brain: PatrolRoute


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(AFTERNOON_S)
	ChainVariants.pin(COAST, &"")


func after_each() -> void:
	SetPieceSites.hold_off()
	ChainVariants.unpin_all()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.sky.set_norte(0)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo shell landed on the coast cay in the afternoon, the piece pinned to stand from the crossing on;
# then the keeper's frames off (the test steps it), the sky's clock standing at 10:00, the lone player's
# input and frames off and the island's boats held still, away. False when it did not land there or no
# keeper stands.
func _on_the_coast_cay() -> bool:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	session = shell.session
	session.body(1).player_input.enabled = false
	assert_null(Chapuzon.of(session), "nothing on the sandbar: the pin comes with the crossing")
	SetPieceSites.pin(PIECE, true)
	assert_eq(shell.travel.next_id(), COAST)
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return _on_the_coast_now(), LAND_S)
	if not _on_the_coast_now():
		return false
	keeper = Chapuzon.of(session)
	assert_not_null(keeper, "the keeper stands on the coast cay")
	if keeper == null:
		return false
	keeper.set_physics_process(false)
	assert_false(keeper.was_anchored(), "nothing anchored in the afternoon")
	WeatherManager.stop()
	WeatherManager.sky.start_at(MORNING_S)
	body = session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	await wait_physics_frames(3)
	body.set_physics_process(false)
	for each: Creature in LaunchSight.boats_of(session):
		each.set_physics_process(false)
		(each.brain as PatrolRoute).enter(PatrolRoute.State.AWAY)
	var boats: Array[Creature] = LaunchSight.boats_of(session)
	assert_false(boats.is_empty(), "the coast cay's patrol")
	if boats.is_empty():
		return false
	boat = boats[0]
	brain = boat.brain as PatrolRoute
	return true


func _on_the_coast_now() -> bool:
	return shell.travel != null and shell.travel.history.current_index() == 2 and is_instance_valid(shell.island) and shell.island.layout.chain_family == DataEnums.ChainFamily.COAST and shell.session.body(1) != null


# The boat on its lap and the keeper anchoring it.
func _anchor() -> void:
	brain.set_clock(boat.data.patrol.horizon_warning_s + 10.0)
	boat.advance(0.0)
	assert_eq(boat.state_name(), &"LAP", "on its lap")
	keeper.step(STEP_S)


# One step of STEP_S for the lone player, the sky's clock, the keeper and the prompt.
func _step() -> void:
	body.advance(STEP_S)
	WeatherManager.sky.advance(STEP_S)
	keeper.step(STEP_S)
	shell.hud.prompt.tick(STEP_S)


# The first island-clock second from now when no swimmer comes within sight of `at_px` for WINDOW_S, or -1.
func _unwatched_from(at_px: Vector2) -> float:
	var now: float = keeper.island_clock_s()
	var clear_since: float = -1.0
	var t: float = now
	while t < now + 600.0:
		var watched: bool = false
		for i: int in keeper.radii.size():
			if keeper.swimmer_px(i, t).distance_to(at_px) <= (keeper.tuning.crew_sight_tiles + 0.3) * TILE:
				watched = true
		if watched:
			clear_since = -1.0
		elif clear_since < 0.0:
			clear_since = t
		elif t - clear_since >= WINDOW_S:
			return clear_since
		t += 0.05
	return -1.0


# The centre of the land cell farthest from `from_px`.
func _far_land_px(from_px: Vector2) -> Vector2:
	var from: Vector2i = CreatureNav.cell_of(from_px)
	var best := Vector2i(-1, -1)
	var best_d: float = -1.0
	var size: Vector2i = shell.island.built.size
	for y: int in size.y:
		for x: int in size.x:
			var cell := Vector2i(x, y)
			if TerrainQuery.is_water(session.terrain.terrain_at(cell)):
				continue
			var d: float = Vector2(cell - from).length()
			if d > best_d:
				best_d = d
				best = cell
	return IslandLayout.cell_center(best)


func test_the_lone_player_robs_the_anchored_boat_unseen_and_hears_of_it_at_dusk() -> void:
	var landed: bool = await _on_the_coast_cay()
	assert_true(landed, "the lone player lands on the coast cay")
	if not landed:
		return
	# Out of the crew's sight on the far side of the cay while the boat anchors.
	body.global_position = _far_land_px(boat.global_position)
	_anchor()
	assert_true(keeper.was_anchored(), "a morning lap: the boat anchors")
	assert_true(brain.anchored())
	assert_eq(keeper.said, [Chapuzon.ANCHOR_LINE] as Array[StringName])
	assert_eq(shell.hud.note_label.shown_text(), words.line(Chapuzon.ANCHOR_LINE, "es"), "on their note label")
	keeper.view._process(0.0)
	assert_true(keeper.view.visible, "the crew is drawn in the water")
	var stern: Vector2 = keeper.stern_px
	assert_eq(session.terrain.terrain_at(CreatureNav.cell_of(stern)), DataEnums.Terrain.DEEP, "the stern lies over deep water")
	# Under the water at the stern, whatever the crew does.
	body.global_position = stern
	body.intent = MoveIntent.create(Vector2.ZERO, false, true, false)
	for i: int in 20:
		_step()
	assert_eq(body.movement_state, MovementStep.Move.DIVE, "diving")
	assert_eq(body.stealth_state, MovementStep.Stealth.SUBMERGED)
	assert_false(keeper.over, "unseen under the water")
	# Up when no swimmer is near, and the 2 s hold.
	var clear: float = _unwatched_from(stern)
	assert_gt(clear, 0.0, "the crew leaves the stern unwatched now and then")
	if clear < 0.0:
		return
	WeatherManager.sky.advance(clear - keeper.island_clock_s())
	body.global_position = stern
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, false)
	_step()
	assert_eq(body.movement_state, MovementStep.Move.SWIM, "at the surface")
	assert_false(keeper.over, "nobody near")
	assert_same(shell.hud.prompt.target, keeper.point, "the prompt offers the stern")
	assert_eq(" ".join(InteractPrompt.head_parts(keeper.point, body, "E", words, "es")), "[E] Registrar la lancha de la guardia")
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	for i: int in 30:
		_step()
		if keeper.robbed:
			break
	body.intent = MoveIntent.new()
	assert_true(keeper.robbed, "robbed in 2 s")
	assert_eq(body.inventory.count_id(&"flare"), 1, "a flare")
	assert_eq(body.inventory.count_id(&"life_vest"), 1, "a life vest")
	assert_true(session.run_record.has_flag(ROBBED))
	assert_eq(shell.hud.note_label.shown_text(), words.line(Chapuzon.TAKEN_LINE, "es"))
	assert_false(keeper.over, "unseen: the boat stays at anchor")
	assert_true(brain.anchored())
	# Ashore far off, then dusk.
	body.global_position = _far_land_px(boat.global_position)
	_step()
	var to_dusk: float = DayClock.DUSK_START_S - session.climate.time_of_day_s
	WeatherManager.sky.advance(to_dusk)
	keeper.step(STEP_S)
	assert_true(keeper.over)
	assert_eq(keeper.ending, Chapuzon.ENDED_DUSK)
	assert_eq(keeper.said.back(), Chapuzon.MISSING_LINE, "Rodríguez counts the vests")
	assert_eq(shell.hud.note_label.shown_text(), words.line(Chapuzon.MISSING_LINE, "es"))
	assert_false(brain.anchored(), "the crew aboard, the anchor up")
	keeper.view._process(0.0)
	assert_false(keeper.view.visible, "nobody left in the water")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_surfacing_beside_a_swimmer_brings_the_shout_and_the_boat() -> void:
	var landed: bool = await _on_the_coast_cay()
	assert_true(landed, "the lone player lands on the coast cay")
	if not landed:
		return
	body.global_position = _far_land_px(boat.global_position)
	_anchor()
	assert_true(keeper.was_anchored())
	var swimmer: Vector2 = keeper.swimmer_px(0, keeper.island_clock_s())
	body.global_position = swimmer + (swimmer - keeper.anchor_px).normalized() * TILE
	body.intent = MoveIntent.new()
	_step()
	assert_eq(body.stealth_state, MovementStep.Stealth.VISIBLE, "at the surface, in plain sight")
	assert_true(keeper.over, "seen")
	assert_eq(keeper.ending, Chapuzon.ENDED_CREW)
	assert_eq(shell.hud.note_label.shown_text(), words.line(Chapuzon.SEEN_LINE, "es"), "the swimmer's shout")
	assert_false(brain.anchored(), "the boat weighs anchor")
	assert_true(brain.alerting(), "and comes for them")
	assert_true(brain.chased == body or brain.locked == body, "after the lone player")
	assert_false(keeper.point.enabled, "nothing left to rob")


# cada-cosa-con-su-tiempo: nobody lies on the prow to sunbathe in a fog.
func test_in_a_fog_the_boat_goes_by_and_it_stops_for_the_lone_player_when_it_clears() -> void:
	var landed: bool = await _on_the_coast_cay()
	assert_true(landed, "the lone player lands on the coast cay")
	if not landed:
		return
	body.global_position = _far_land_px(boat.global_position)
	WeatherManager.sky.weather.start_weather(&"neblina")
	assert_false(session.climate.direct_sun, "no sun gets through")
	_anchor()
	assert_false(keeper.was_anchored(), "the boat goes by")
	assert_eq(keeper.said, [] as Array[StringName], "and nothing is said of the sun")
	WeatherManager.sky.weather.start_weather(&"calm")
	keeper.step(STEP_S)
	assert_true(keeper.was_anchored(), "the sun is out: it stops")
	assert_eq(keeper.said, [Chapuzon.ANCHOR_LINE] as Array[StringName])


# cada-cosa-con-su-tiempo: nor under a norte that has closed the sky over, though the weather is calm.
func test_under_a_nortes_grey_sky_the_boat_goes_by_too() -> void:
	var landed: bool = await _on_the_coast_cay()
	assert_true(landed, "the lone player lands on the coast cay")
	if not landed:
		return
	body.global_position = _far_land_px(boat.global_position)
	WeatherManager.sky.weather.start_weather(&"calm")
	session.sky.set_norte(2)
	assert_true(session.climate.direct_sun, "the weather alone says sun")
	_anchor()
	assert_false(keeper.was_anchored(), "the boat goes by")
	assert_eq(keeper.said, [] as Array[StringName], "and nothing is said of the sun")
	session.sky.set_norte(1)
	keeper.step(STEP_S)
	assert_true(keeper.was_anchored(), "a first wind closes no sky")
