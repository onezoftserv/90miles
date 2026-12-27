extends GutTest
## la-que-no-salio with exactly 1 player, offline (island-generation "Something left far inland"; ui-shell
## "A red rag inland"): through the game shell on a journey whose third island is a rocky key. The rag waves
## on the side it lies and the player says which way; they walk up, choose one thing of three, and it lies
## before it while the rest closes. And the rag on a bare session: gone once seen, hidden with the smoke.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const SITE_SCENE: PackedScene = preload("res://scenes/structures/set_piece_site.tscn")
const CHAIN: StringName = &"rock_colony"
const RAFT: StringName = &"la_que_no_salio"
const CAPSULE: StringName = &"la_capsula"
const RUN_SEED: int = 3
const LAND_S: float = 20.0
const TILE: float = 16.0
const HOME: Vector2 = Vector2(400.0, 400.0)

var settings_path: String = UserTmp.path("test_la_que_no_salio_solo_settings.cfg")
var shell: GameShell
var tuning: InlandPiecesTuning = InlandPiecesTuning.standard()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(100.0)
	_weather(&"calm")


func after_each() -> void:
	SetPieceSites.hold_off()
	Journey.use(null)
	_weather(&"calm")
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _weather(id: StringName) -> void:
	WeatherManager.sky.weather.current = GameState.content.get_entry(&"weather", id) as WeatherData


# Two sandbars, then the rocky key: the third island of a line.
static func key_journey() -> JourneyData:
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", &"sandbar", CHAIN, &"reef_traps"] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 10, 35, 50])
	journey.act_starts = PackedInt32Array([1])
	journey.stops = [] as Array[JourneyStopData]
	return journey


# The lone player on the rocky key with `piece` standing, or null.
func _on_the_key(piece: StringName) -> PlayerBody:
	Journey.use(key_journey())
	SetPieceSites.pin(piece, true)
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	for index: int in [2, 3]:
		shell.session.body(1).player_input.enabled = false
		shell.island.with_creatures = false
		assert_null(_site(piece), "nothing on island %d" % (index - 1))
		shell.travel.travel(shell.travel.next_id())
		var id: StringName = shell.travel.history.current_id()
		await wait_until(func() -> bool: return shell.travel.history.current_index() == index and is_instance_valid(shell.island) and shell.island.journey_index == index, LAND_S, "from %s" % id)
	if shell.travel.history.current_id() != CHAIN:
		return null
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	return body


func _site(piece: StringName) -> SetPieceSite:
	return shell.session.get_node_or_null(NodePath(SetPieceSite.NAME_FORMAT % piece)) as SetPieceSite


func _lying_by(site: SetPieceSite, id: StringName) -> int:
	var units: int = 0
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == id and item.global_position.distance_to(site.global_position) <= 3.0 * TILE:
			units += item.count
	return units


func test_solo_the_walk_pays_once() -> void:
	var body: PlayerBody = await _on_the_key(RAFT)
	assert_not_null(body, "the lone player lands on the rocky key")
	if body == null:
		return
	var site := _site(RAFT)
	assert_not_null(site, "the raft stands")
	if site == null:
		return
	assert_eq(shell.session.peer_ids().size(), 1, "one offline player")
	assert_eq(site.cell, shell.island.built.inland_cell())
	assert_eq(shell.hud.rag.site(), site, "the rag is the raft's")
	assert_false(site.decide(CoopSession.HOST_ID, &"vela"), "not from the landing")
	body.global_position = site.global_position + Vector2(0.0, TILE)
	assert_eq(site.prompt_target(body, "es"), "la balsa en bloques")
	var panel := shell.hud.get_node_or_null(^"SetPiecePanel") as SetPiecePanel
	assert_true(panel.show_for(site), "a press opens the panel")
	assert_eq(panel.choice_count(), 3)
	assert_true(panel.choose(0), "the sail")
	await wait_process_frames(2)
	assert_eq(_lying_by(site, &"tarp"), 1, "the tarp lies before it")
	assert_eq(_lying_by(site, &"rope"), 1)
	assert_eq(_lying_by(site, &"coco"), 2, "with the pole's coconuts")
	assert_eq(_lying_by(site, &"nails") + _lying_by(site, &"inner_tube"), 0, "and nothing else")
	assert_false(site.is_open())
	assert_eq((site.look as SetPieceProp).frame, 1, "in pieces, without its sail")
	assert_false(site.decide(CoopSession.HOST_ID, &"clavos"), "one thing and no more")
	assert_null(shell.hud.rag.site(), "and no rag")
	assert_true(shell.session.run_record.has_flag(SetPieceSites.flag_of(RAFT, &"vela")), "kept with the run")


func test_solo_the_letters_lift_who_reads_them() -> void:
	var body: PlayerBody = await _on_the_key(CAPSULE)
	assert_not_null(body)
	if body == null or _site(CAPSULE) == null:
		return
	var site := _site(CAPSULE)
	body.global_position = site.global_position + Vector2(0.0, TILE)
	body.meters.set_value(DataEnums.Meter.MORALE, 40.0)
	assert_true(site.decide(CoopSession.HOST_ID, &"cartas"))
	assert_almost_eq(body.meters.value(DataEnums.Meter.MORALE), 55.0, 0.6, "+15")
	assert_eq((site.look as SetPieceProp).frame, 3)


# --- the rag, on a bare session ------------------------------------------------------------------

var session: CoopSession
var player: PlayerBody
var rag: InlandSign


func _bare(at_tiles: Vector2) -> SetPieceSite:
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = GridTerrain.new()
	add_child_autofree(session)
	session.start()
	await wait_process_frames(2)
	player = session.body(1)
	player.player_input.enabled = false
	player.set_physics_process(false)
	player.global_position = HOME
	rag = InlandSign.new()
	rag.session = session
	# The view is centered on its player, as the camera has it.
	var view: Transform2D = player.get_global_transform_with_canvas() * player.global_transform.affine_inverse()
	rag.to_hud = func(point: Vector2) -> Vector2: return view.affine_inverse() * point - player.global_position + SiteArrow.CENTRE
	add_child_autofree(rag)
	var site := SITE_SCENE.instantiate() as SetPieceSite
	site.setup(GameState.content.get_entry(&"set_pieces", &"la_maleta") as SetPieceData, CreatureNav.cell_of(HOME + at_tiles * TILE), null)
	session.add_child(site)
	return site


func test_solo_the_rag_points_until_it_has_been_seen_up_close() -> void:
	var site: SetPieceSite = await _bare(Vector2(0.0, -50.0))
	rag.tick(0.1)
	assert_true(rag.shown())
	assert_almost_eq(rag.rag_rect().position.y, EdgeSign.FRAME.position.y, 1.0, "at the top edge")
	assert_true(EdgeSign.FRAME.encloses(rag.rag_rect()))
	assert_false(player.has_node(NodePath(CoopSession.BUBBLE_NAME)), "nothing said on landing")
	rag.tick(tuning.line_delay_s)
	assert_true(player.has_node(NodePath(CoopSession.BUBBLE_NAME)), "then the player says it")
	# In view and far: no rag needed, and it is still to be seen.
	player.global_position = site.global_position + Vector2(15.0, 0.0) * TILE
	rag.tick(0.1)
	assert_false(rag.shown())
	player.global_position = HOME
	rag.tick(0.1)
	assert_true(rag.shown(), "it only passed by")
	player.global_position = site.global_position + Vector2(3.0, 0.0) * TILE
	rag.tick(0.1)
	player.global_position = HOME
	rag.tick(0.1)
	assert_false(rag.shown(), "been there: it does not come back")


func _bubble() -> String:
	var bubble := player.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	return bubble.text if bubble != null else ""


# la-ultima-lectura: it stands on two islands of a run: the second time in other words, and all name the way.
func test_solo_the_next_rag_is_told_in_other_words() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.hud.set_process(false)
	player = shell.session.body(1)
	player.player_input.enabled = false
	player.set_physics_process(false)
	CoopSession.fall_silent(player)
	rag = shell.hud.rag
	var site := SITE_SCENE.instantiate() as SetPieceSite
	site.setup(GameState.content.get_entry(&"set_pieces", &"la_maleta") as SetPieceData, CreatureNav.cell_of(player.global_position + Vector2(0.0, -50.0) * TILE), null)
	shell.session.add_child(site)
	var told: Array[String] = []
	for _island: int in 3:
		rag.tick(0.1)
		rag._said_here = false
		rag._stood_s = 0.0
		rag.tick(tuning.line_delay_s)
		told.append(_bubble())
		assert_string_contains(told[-1], "norte")
		assert_false(told[-1].contains(VariantWatch.HEADING), told[-1])
		CoopSession.fall_silent(player)
	assert_ne(told[0], told[1], str(told))
	assert_ne(told[1], told[2], str(told))


# The letter of a bottle sends them to a pole with a rag, and on that same cay this one is another.
func test_solo_the_rag_is_not_taken_for_the_one_in_the_letter() -> void:
	await _bare(Vector2(0.0, -50.0))
	var travel := Node.new()
	travel.name = "Travel"
	session.add_child(travel)
	var bottle := WreckHere.new()
	bottle.name = "Botella"
	travel.add_child(bottle)
	rag.tick(0.1)
	rag.tick(tuning.line_delay_s)
	assert_eq(_bubble(), HudText.load_default().line(InlandSign.OTHER_KEY, "es").replace(VariantWatch.HEADING, "norte"))


# la-tropa-entera: whoever has the pole only from their libreta says that there are two, and nothing of a letter.
func test_a_friend_of_whoever_read_the_letter_says_there_are_two() -> void:
	await _bare(Vector2(0.0, -50.0))
	var travel := Node.new()
	travel.name = "Travel"
	session.add_child(travel)
	var bottle := WreckHere.new()
	bottle.name = "Botella"
	bottle.read = false
	travel.add_child(bottle)
	rag.tick(0.1)
	rag.tick(tuning.line_delay_s)
	assert_eq(_bubble(), HudText.load_default().line(InlandSign.SECOND_KEY, "es").replace(VariantWatch.HEADING, "norte"))
	assert_false(_bubble().contains("botella"))


class WreckHere:
	extends Node

	var read: bool = true

	func on_wreck_island() -> bool:
		return true

	func knows_of_wreck() -> bool:
		return read


func test_solo_what_hides_the_smoke_hides_the_rag() -> void:
	var site: SetPieceSite = await _bare(Vector2(50.0, 0.0))
	for id: StringName in [&"squall", &"neblina"]:
		_weather(id)
		rag.tick(0.1)
		assert_false(rag.shown(), String(id))
	_weather(&"calm")
	rag.held = true
	rag.tick(0.1)
	assert_false(rag.shown(), "a screen is up")
	rag.held = false
	rag.tick(0.1)
	assert_true(rag.shown())
	var free: Rect2 = rag.rag_rect()
	rag.avoid = func() -> Array[Rect2]: return [free] as Array[Rect2]
	rag.tick(0.1)
	assert_true(rag.shown() and not rag.rag_rect().intersects(free), "beside the smoke, not over it")
	site._close(&"suero")
	rag.tick(0.1)
	assert_false(rag.shown(), "somebody took something")


func test_solo_the_line_fits_and_names_every_way() -> void:
	var words := HudText.load_default()
	for key: StringName in [InlandSign.LINE_KEY, InlandSign.OTHER_KEY, InlandSign.SECOND_KEY]:
		for locale: String in ["es", "en"]:
			var line: String = words.line(key, locale)
			assert_string_contains(line, VariantWatch.HEADING)
			for way: String in ["north", "northeast", "southwest"]:
				assert_lt(line.replace(VariantWatch.HEADING, words.line(StringName("heading_%s" % way), locale)).length(), 100)
