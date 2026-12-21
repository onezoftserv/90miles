extends GutTest
## playtest-fixes-1 (the owner's played run, 2026-12-11), each with exactly one player offline:
## the uncovered tide band is the island's own ground art; the prompt steps under its target while
## the player's hands are on it; a spoken line is the HUD's font on a plate and stays to be read.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const STEP_S: float = 1.0 / 60.0
const HIGH_S: float = 10.0
const LOW_S: float = 100.0

var island: SandbarIsland
var session: CoopSession
var hud: RunHud


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(HIGH_S)


func after_each() -> void:
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()


func _run() -> PlayerBody:
	island = ISLAND_SCENE.instantiate() as SandbarIsland
	add_child_autofree(island)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(true)
	add_child_autofree(session)
	island.with_creatures = false
	island.furnish(session)
	session.start()
	island.place_pickups(session)
	var body := session.body(1)
	body.player_input.enabled = false
	hud = HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, 1, true)
	return body


func _sand_tile(cell: Vector2i) -> bool:
	var view := island.get_node("Terrain") as Node
	var sand := view.get_node(NodePath(TerrainArt.SAND)) as TileMapLayer
	return sand.get_cell_source_id(cell) != -1


# The tide turned and its ground is drawn: a worker thread works it out (el-suelo-sin-tirones).
func _ground_drawn() -> void:
	await wait_process_frames(3)
	var view := island.get_node("Terrain") as TerrainView
	assert_true(await wait_until(func() -> bool: return not view.is_working(), 5.0), "the ground is drawn")


func test_one_player_sees_the_uncovered_band_as_the_islands_own_sand() -> void:
	_run()
	var keeper := TideKeeper.of(session)
	assert_gt(keeper.band.size(), 0, "the sandbar has a tide band")
	await wait_process_frames(2)
	var before: int = keeper.live.revision
	var dry_at_high: int = 0
	for cell: Vector2i in keeper.band:
		if _sand_tile(cell):
			dry_at_high += 1
	WeatherManager.sky.start_at(LOW_S)
	await _ground_drawn()
	assert_true(keeper.low, "the tide is out")
	assert_gt(keeper.live.revision, before, "the turn says the ground was rewritten")
	var dry_at_low: int = 0
	for cell: Vector2i in keeper.band:
		if _sand_tile(cell):
			dry_at_low += 1
	assert_eq(dry_at_low, keeper.band.size(), "every band cell is drawn as sand by the terrain view at low tide")
	assert_lt(dry_at_high, keeper.band.size(), "and was not all sand at high tide")
	WeatherManager.sky.start_at(HIGH_S)
	await _ground_drawn()
	var again: int = 0
	for cell: Vector2i in keeper.band:
		if _sand_tile(cell):
			again += 1
	assert_eq(again, dry_at_high, "the flood draws the band as it was")


func test_one_players_prompt_steps_under_the_palm_while_they_climb() -> void:
	var body := _run()
	var palm := island.get_node("Palms").get_child(0) as Palm
	# The camera a played run has: the palm in the middle of the HUD.
	var shift: Vector2 = Vector2(320.0, 180.0) - palm.interactable.get_global_transform_with_canvas().origin
	hud.prompt.to_hud = func(point: Vector2) -> Vector2: return point + shift
	assert_not_null(palm)
	body.global_position = palm.global_position
	hud.prompt.tick(STEP_S)
	assert_true(hud.prompt.visible, "the climb is offered")
	var anchor_y: float = 180.0
	assert_lte(hud.prompt.prompt_rect().end.y, anchor_y, "at rest the prompt sits over its target")
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	hud.prompt.tick(STEP_S)
	hud.prompt.tick(STEP_S)
	assert_true(hud.prompt.visible, "the hold shows its ring")
	assert_gte(hud.prompt.prompt_rect().position.y, anchor_y, "with the hands on it, the prompt is under its target")
	assert_eq(hud.prompt.lines().size(), 1, "and is one line")
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, false)
	hud.prompt.tick(STEP_S)
	assert_lte(hud.prompt.prompt_rect().end.y, anchor_y, "letting go puts it back over the target")


func test_one_players_spoken_line_is_on_a_plate_and_stays_to_be_read() -> void:
	var body := _run()
	var line: String = "Asere, esta sed me va a matar antes que el mar."
	var bubble: SpeechBubble = session.show_bubble(body, line)
	await wait_process_frames(1)
	assert_null(bubble.label.label_settings, "the HUD's own font, not the small outlined one")
	assert_eq(bubble.label.get_theme_color(&"font_color"), HudStyle.CREAM, "cream words")
	assert_almost_eq(SpeechBubble.PLATE.a, 0.92, 0.01, "on a dark plate")
	assert_lte(bubble.label.size.x, SpeechBubble.WRAP_PX, "wrapped at the plate's width")
	assert_gt(bubble.label.get_line_count(), 1, "a long line takes more rows")
	assert_gt(bubble._left_s, SpeechBubble.SHOW_S, "a long line stays longer than the short phrase's time")
	var short: SpeechBubble = session.show_bubble(body, "¡Dale!")
	await wait_process_frames(1)
	assert_almost_eq(short._left_s, SpeechBubble.SHOW_S, 0.1, "a short one keeps its time")
