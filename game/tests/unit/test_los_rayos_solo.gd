extends GutTest
## los-rayos with exactly 1 player, offline, through the game shell (weather-daynight "Lightning comes
## with the storm key's storms", "A strike seeks the tallest point near a player out in the storm",
## "A strike is marked before it falls", "Stay low", "A strike that falls close is said once";
## survival-meters "The lightning's harm"): on a line of the sandbar, the storm key and the final bar,
## the lone player lands on the storm key with the hurricane warned. Nothing strikes until the last half
## minute of the warning; then a strike is marked at the player standing in the open and, a moment and a
## half later, takes 20 health with the cause `lightning`, and the player says the line once. Crouched,
## nothing touches them; two tiles from the casuarinas the bolt goes to the grove; under the family's
## roof nobody is struck all storm and the bolts go to the grove; a bolt that leaves the player in a
## last stand puts the line on the notice row.

const CICLON_SOLO := preload("res://tests/unit/test_el_ciclon_solo.gd")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const T := DataEnums.Terrain
const CHAIN: StringName = &"storm_family"
const RUN_SEED: int = 1
const LAND_S: float = 20.0
const STEP_S: float = 0.1
const TILE: float = 16.0
const GROVE: StringName = &"casuarinas"
## Seconds of the hurricane's storm (weather/huracan.tres), the lightning's lead (lightning_tuning.tres),
## its mark (weather/rayos.tres) and the longest gap between strikes (12 s and a quarter).
const STORM_S: float = 240.0
const LEAD_S: float = 30.0
const TELL_S: float = 1.5
const GAP_MAX_S: float = 15.0
const HARM: float = 20.0
const LINE_ES: String = "¡Ñó, cayó cerquita! Pa'l piso, pa'l piso."
var settings_path: String = UserTmp.path("test_los_rayos_solo_settings.cfg")
## Each mark heard: {t, point, strike}, on the test's own clock.
var marks: Array[Dictionary] = []
var _clock_s: float = 0.0


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	Journey.use(CICLON_SOLO.storm_journey())
	# el-hotel: the family's storm key, whatever the run seed draws (one in three is the resort).
	ChainVariants.pin(&"storm_family", &"")
	LightningKeeper.enabled = true
	marks.clear()
	_clock_s = 0.0


func after_each() -> void:
	get_tree().paused = false
	Journey.use(null)
	ChainVariants.unpin_all()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()
	LightningKeeper.enabled = true
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo shell on the storm key, the lone player's input off and no creatures, with the sky's clock and
# the lightning stopped (the test turns them) and every mark heard. Null when the travel did not land
# there.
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
	await wait_until(func() -> bool: return CICLON_SOLO.on_the_key(shell), LAND_S)
	if not CICLON_SOLO.on_the_key(shell):
		return null
	WeatherManager.stop()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	var keeper := LightningKeeper.of(shell.session)
	if keeper != null:
		keeper.set_process(false)
		keeper.view.set_process(false)
		keeper.marked.connect(func(point: Vector2, strike: int) -> void:
			marks.append({"t": _clock_s, "point": point, "strike": strike}))
	shell.hud.lightning_watch.step()
	return shell


# Seconds left of the hurricane's warning when the test takes the clock.
static func _warned_s(shell: GameShell) -> float:
	var cycle: WeatherCycle = CICLON_SOLO.sky_of(shell).weather
	return cycle.pending_in_s if cycle.pending != null else 0.0


# `seconds` of the storm key's sky and its lightning, a tenth at a time: the sky turns, the keeper marks
# and drops its strikes, the view draws them.
func _storm(shell: GameShell, keeper: LightningKeeper, seconds: float) -> void:
	var sky: WorldSky = CICLON_SOLO.sky_of(shell)
	for i: int in roundi(seconds / STEP_S):
		sky.advance(STEP_S)
		_clock_s += STEP_S
		keeper.step(STEP_S)
		keeper.view.step(STEP_S)


# Turns the storm until one more strike is marked (at most the longest gap and a bit).
func _until_marked(shell: GameShell, keeper: LightningKeeper) -> void:
	var before: int = marks.size()
	var waited: float = 0.0
	while marks.size() == before and waited < GAP_MAX_S + 1.0:
		_storm(shell, keeper, STEP_S)
		waited += STEP_S


# The grove's point as the keeper reads it, checked against where the island lays the grove.
func _grove(shell: GameShell, keeper: LightningKeeper) -> Vector2:
	assert_eq(keeper.rods.size(), 1, "one thing on the key draws lightning: the grove")
	var laid: Vector2i = shell.island.built.poi_cells.get(GROVE, Vector2i(-1, -1))
	assert_gte(laid.x, 0, "the casuarinas stand on the key")
	if keeper.rods.is_empty():
		return Vector2.INF
	assert_eq(keeper.rods[0], IslandLayout.cell_center(laid), "the bolt seeks the grove where it is drawn")
	return keeper.rods[0]


static func _is_open_land(terrain: TerrainQuery, cell: Vector2i) -> bool:
	return [T.BEACH, T.DUNE, T.SCRUB, T.CASUARINA].has(terrain.terrain_at(cell)) and not terrain.is_sheltered(cell)


# An open land cell at least `tiles` from `grove`, or (-1, -1).
static func _open_far_from(shell: GameShell, grove: Vector2, tiles: float) -> Vector2i:
	var terrain: TerrainQuery = shell.session.terrain
	return CICLON_SOLO._find(shell, func(cell: Vector2i) -> bool:
		return _is_open_land(terrain, cell) and IslandLayout.cell_center(cell).distance_to(grove) >= tiles * TILE)


# An open land cell exactly two tiles from the grove along a row or a column, or (-1, -1).
static func _two_from(shell: GameShell, grove: Vector2) -> Vector2i:
	var terrain: TerrainQuery = shell.session.terrain
	var at: Vector2i = Vector2i(floori(grove.x / TILE), floori(grove.y / TILE))
	for step: Vector2i in [Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, 2), Vector2i(0, -2)]:
		if _is_open_land(terrain, at + step):
			return at + step
	return Vector2i(-1, -1)


func test_nothing_until_the_last_half_minute_then_the_bolt_finds_the_player_standing() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell, "the lone player lands on the storm key")
	if shell == null:
		return
	var keeper := LightningKeeper.of(shell.session)
	assert_not_null(keeper, "the storm key's lightning")
	if keeper == null:
		return
	var body := shell.session.body(1)
	var grove: Vector2 = _grove(shell, keeper)
	var open: Vector2i = _open_far_from(shell, grove, 8.0)
	assert_gte(open.x, 0, "open ground far from the grove")
	body.position = IslandLayout.cell_center(open)
	var warned: float = _warned_s(shell)
	assert_gt(warned, LEAD_S + 1.0, "the hurricane is warned at the landing")
	var health: float = body.meters.health
	_storm(shell, keeper, warned - LEAD_S - 1.0)
	assert_eq(marks.size(), 0, "nothing marked before the last half minute of the warning")
	assert_false(keeper.is_active())
	_until_marked(shell, keeper)
	assert_eq(marks.size(), 1, "a strike marked in the last half minute")
	if marks.is_empty():
		return
	assert_gte(float(marks[0]["t"]), warned - LEAD_S, "not before the lead")
	assert_eq(marks[0]["point"], body.position, "the player standing in the open is the tallest thing")
	assert_eq(body.meters.health, health, "the mark harms nobody")
	_storm(shell, keeper, TELL_S)
	assert_almost_eq(body.meters.health, health - HARM, 0.01, "standing under it costs 20")
	assert_eq(body.meters._last_harm, DeathCause.LIGHTNING, "the lightning is what harms")
	# The player says it over their head, once.
	var watch: LightningWatch = shell.hud.lightning_watch
	assert_eq(watch.said, 1, "the line")
	var bubble := body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	assert_not_null(bubble, "over the player's head")
	if bubble != null:
		assert_eq(bubble.text, LINE_ES)
	# Standing on through the next strike: struck again, said no more.
	health = body.meters.health
	_until_marked(shell, keeper)
	_storm(shell, keeper, TELL_S)
	assert_eq(marks.size(), 2)
	assert_almost_eq(body.meters.health, health - HARM, 0.01, "struck again")
	assert_eq(watch.said, 1, "said once on the island")


func test_crouched_in_the_open_nothing_touches_the_player() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	var keeper := LightningKeeper.of(shell.session)
	var body := shell.session.body(1)
	var grove: Vector2 = _grove(shell, keeper)
	var open: Vector2i = _open_far_from(shell, grove, 8.0)
	assert_gte(open.x, 0)
	body.position = IslandLayout.cell_center(open)
	body.intent = MoveIntent.new()
	body.intent.crouch = true
	var health: float = body.meters.health
	# Through the warning's last half minute and a minute of the storm.
	_storm(shell, keeper, _warned_s(shell) + 60.0)
	assert_true(HurricaneKeeper.of(shell.session).is_blowing(), "the hurricane blows")
	assert_gte(marks.size(), 5, "it strikes all the same")
	for mark: Dictionary in marks:
		assert_eq(mark["point"], grove, "with nobody standing, the bolt goes to the grove")
	assert_eq(body.meters.health, health, "crouched, never struck")
	assert_eq(keeper.hits, 0)


func test_two_tiles_from_the_casuarinas_the_bolt_goes_to_the_grove() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	var keeper := LightningKeeper.of(shell.session)
	var body := shell.session.body(1)
	var grove: Vector2 = _grove(shell, keeper)
	var near: Vector2i = _two_from(shell, grove)
	assert_gte(near.x, 0, "open ground two tiles from the grove")
	body.position = IslandLayout.cell_center(near)
	var health: float = body.meters.health
	_storm(shell, keeper, _warned_s(shell) - LEAD_S)
	_until_marked(shell, keeper)
	_storm(shell, keeper, TELL_S)
	assert_eq(marks.size(), 1, "a strike aimed at the player")
	if marks.is_empty():
		return
	assert_eq(marks[0]["point"], grove, "the casuarinas within three tiles take the bolt")
	assert_eq(body.meters.health, health, "two tiles off, the grove takes it")
	assert_eq(LightningKeeper.of(shell.session).hits, 0)


func test_under_the_familys_roof_nobody_is_struck_all_storm() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	var keeper := LightningKeeper.of(shell.session)
	var body := shell.session.body(1)
	var grove: Vector2 = _grove(shell, keeper)
	var roof: Vector2i = CICLON_SOLO._roofed_cell(shell)
	assert_gte(roof.x, 0, "a roofed cell by the family's house")
	body.position = IslandLayout.cell_center(roof)
	var health: float = body.meters.health
	# The warning, the whole storm and a few seconds more: no error, nobody struck.
	_storm(shell, keeper, _warned_s(shell) + STORM_S + 5.0)
	assert_false(HurricaneKeeper.of(shell.session).is_blowing(), "the hurricane has passed")
	var least: int = floori((LEAD_S + STORM_S) / GAP_MAX_S) - 1
	assert_gte(marks.size(), least, "it struck all storm long")
	for mark: Dictionary in marks:
		assert_eq(mark["point"], grove, "every bolt to the grove")
	assert_eq(body.meters.health, health, "nobody struck under the roof")
	assert_eq(keeper.hits, 0)
	assert_eq(shell.hud.lightning_watch.said, 0, "nothing fell close to the house")


func test_a_bolt_that_leaves_the_player_in_a_last_stand_tells_it_on_the_notice_row() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	var keeper := LightningKeeper.of(shell.session)
	var body := shell.session.body(1)
	var grove: Vector2 = _grove(shell, keeper)
	var open: Vector2i = _open_far_from(shell, grove, 8.0)
	assert_gte(open.x, 0)
	body.position = IslandLayout.cell_center(open)
	# A run of one, as the body's own meter tick reads it, with no revive or promise to stand it up.
	body.meters.solo = true
	body.meters.free_revives = 0
	body.meters.promise = SurvivalMeters.Promise.NONE
	body.meters.health = HARM - 5.0
	_storm(shell, keeper, _warned_s(shell) - LEAD_S)
	_until_marked(shell, keeper)
	_storm(shell, keeper, TELL_S)
	assert_true(body.meters.last_stand, "the bolt leaves the lone player in a last stand")
	assert_eq(body.meters._last_harm, DeathCause.LIGHTNING)
	assert_false(ConditionCheck.can_speak(body))
	assert_eq(shell.hud.lightning_watch.said, 1)
	assert_eq(shell.hud.notice.shown_text(), LINE_ES, "the line on the notice row")
	var bubble := body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	assert_true(bubble == null or bubble.text != LINE_ES, "and not in a bubble")
	body.meters.last_stand = false
