extends GutTest
## la-cola with exactly 1 player, offline, through the game shell (island-generation "The queue at the
## well", "A choice that takes time"; content-data "A choice that takes time"): the village with set
## piece 7 pinned in. Three balseros stand in line at the rusted well and nobody drinks there. The lone
## player asks who is last and waits 150 s of the island's clock, wherever they like: when it is due they
## are called, and by the well they get their two cups. Or they cut in, now, for 15 Salud and 10 Ánimo,
## or, a Maestro, organize it for three cups and 10 Ánimo. Every way the queue goes and the well is free.
## Nothing here needs a teammate.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const COAST: StringName = &"coast_cay"
const VILLAGE: StringName = &"caserio"
const PIECE: StringName = &"la_cola"
const SITE: NodePath = ^"SetPiece_la_cola"
const CUP: StringName = &"well_cup"
const TILE: float = 16.0

var settings_path: String = UserTmp.path("test_la_cola_settings.cfg")
var shell: GameShell = null


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S)
	ChainVariants.pin(COAST, VILLAGE)
	SetPieceSites.pin(PIECE, true)


func after_each() -> void:
	shell = null
	ChainVariants.unpin_all()
	SetPieceSites.hold_off()
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo run as `background` in the village, the lone player beside the queue, their input off.
func _at_the_well(background: StringName = &"pescador") -> PlayerBody:
	var saved := GameSettings.new(settings_path)
	saved.name_asked = true
	saved.background_id = background
	saved.save()
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	await wait_process_frames(2)
	shell.island.with_creatures = false
	shell.travel.travel(COAST)
	await wait_process_frames(2)
	WeatherManager.stop()
	var body := shell.session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.meters.morale = 50.0
	body.global_position = _site().global_position + Vector2(-TILE, 0.0)
	return body


func _site() -> SetPieceSite:
	return shell.session.get_node_or_null(SITE) as SetPieceSite


func _cups() -> int:
	var units: int = 0
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == CUP and not item.is_queued_for_deletion():
			units += item.count
	return units


# The well's drinking spot, the nearest to the site.
func _well() -> DrinkSpot:
	for node: Node in shell.session.get_children():
		var spot := node as DrinkSpot
		if spot != null and spot.global_position.distance_to(_site().global_position) <= 2.0 * TILE:
			return spot
	return null


func _elapse(seconds: float) -> void:
	WeatherManager.sky.advance(seconds)
	_site().step()


func test_solo_the_queue_stands_at_the_well_and_holds_its_water() -> void:
	var body: PlayerBody = await _at_the_well()
	var site := _site()
	var people := site.look as SetPiecePeople
	assert_eq(people.figures.size(), 3, "three in line")
	assert_true(people.visible)
	assert_not_null(_well())
	assert_false(_well().enabled, "nobody drinks past the queue")
	assert_eq(InteractPrompt.head_parts(site.interactable, body, "E", HudText.load_default(), "es")[1], "la cola del pozo")
	for locale: String in ["es", "en"]:
		assert_true(SetPieceRows.fits(site.piece, locale), "its words fit the panel (%s)" % locale)
	assert_true(shell.hud.set_piece_panel.show_for(site))
	assert_eq(shell.hud.set_piece_panel.choice_count(), 3)


func test_solo_asking_who_is_last_waits_on_the_clock_and_pays_at_the_well() -> void:
	var body: PlayerBody = await _at_the_well()
	var site := _site()
	site.send_ask(&"pedir_el_ultimo")
	assert_true(site.is_open(), "the queue still stands")
	assert_eq(site.waiting_id, &"pedir_el_ultimo")
	assert_almost_eq(site.wait_left_s(), 150.0, 0.5)
	# con-quien-hablas: in the hours of the clock beside it, no longer in seconds.
	assert_string_contains(site.prompt_target(body, "es"), "la cola del pozo (faltan 5 h)")
	assert_eq(site.shown_choices(body).size(), 2, "they may still lose their patience")
	assert_eq(_cups(), 0)
	# Off about their own business when their turn comes: it is kept.
	body.global_position = site.global_position + Vector2(-20.0 * TILE, 0.0)
	_elapse(149.0)
	assert_true(site.is_open())
	_elapse(2.0)
	assert_true(site.is_open(), "nobody there to take it")
	assert_string_contains(site.prompt_target(body, "es"), "(¡ya es hora!)")
	body.global_position = site.global_position + Vector2(-TILE, 0.0)
	site.step()
	assert_eq(site.choice_id, &"pedir_el_ultimo")
	assert_eq(_cups(), 2)
	assert_almost_eq(body.meters.morale, 50.0, 1.0, "waiting costs nothing but the time")
	# la-gente-tambien: they walk off with their jugs, one after the other, before one's eyes.
	var people := site.look as SetPiecePeople
	assert_true(people.visible, "on their way")
	assert_gte(people.leaving_s, 0.0)
	for i: int in 80:
		people.step(0.1)
		for figure: BalseroMate in people.figures:
			figure.step(0.1)
	assert_false(people.visible, "the queue went")
	assert_true(_well().enabled, "and the well is free")
	assert_true(shell.session.run_record.has_flag(&"set_piece:la_cola:pedir_el_ultimo"))


func test_solo_the_wait_runs_over_midnight() -> void:
	await _at_the_well()
	WeatherManager.sky.start_at(DayClock.DAY_S - 50.0)
	var site := _site()
	site.send_ask(&"pedir_el_ultimo")
	_elapse(100.0)
	assert_true(site.is_open())
	assert_almost_eq(site.wait_left_s(), 50.0, 0.5)
	_elapse(51.0)
	assert_false(site.is_open())


func test_solo_cutting_in_is_now_and_costs_health_and_animo() -> void:
	var body: PlayerBody = await _at_the_well()
	var site := _site()
	body.meters.health = 24.0
	site.send_ask(&"colarse")
	assert_true(site.is_open(), "not with that little health")
	body.meters.health = 80.0
	# Tired of waiting.
	site.send_ask(&"pedir_el_ultimo")
	site.send_ask(&"colarse")
	assert_eq(site.choice_id, &"colarse")
	assert_eq(site.waiting_id, &"", "the wait is off")
	assert_almost_eq(body.meters.health, 65.0, 0.5)
	assert_almost_eq(body.meters.morale, 40.0, 0.5)
	assert_eq(_cups(), 2)
	_elapse(200.0)
	assert_eq(_cups(), 2, "no turn after that")
	assert_true(_well().enabled)


func test_solo_only_a_maestro_organizes_it() -> void:
	await _at_the_well()
	_site().send_ask(&"organizarla")
	assert_true(_site().is_open(), "nobody listens to a fisherman")


func test_solo_a_lone_maestro_organizes_it() -> void:
	var body: PlayerBody = await _at_the_well(&"maestro")
	_site().send_ask(&"organizarla")
	assert_eq(_site().choice_id, &"organizarla")
	assert_almost_eq(body.meters.morale, 60.0, 0.5)
	assert_eq(_cups(), 3)


# la-gente-tambien: whoever joins after the queue has gone never sees it walk off.
func test_solo_a_queue_that_went_before_you_came_is_not_there() -> void:
	await _at_the_well()
	var site := _site()
	var people := site.look as SetPiecePeople
	site._apply_state(site.choice(&"pedir_el_ultimo"), false, false, 0)
	assert_eq(site.choice_id, &"pedir_el_ultimo")
	assert_false(people.visible)
	assert_lt(people.leaving_s, 0.0)
