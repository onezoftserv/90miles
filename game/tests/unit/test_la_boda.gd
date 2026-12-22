extends GutTest
## la-boda with exactly 1 player, offline, through the game shell (island-generation "The wedding",
## endings-progression "The couple in the credits"): the village with set piece 15 pinned in. Two
## balseros are marrying on the beach. The lone player stays for it, half a day of the clock later, or
## brings a bottle of rum and it is now: 30 Ánimo either way, and the couple in the credits of every
## ending. Or they wish them well and go, for 5. Whoever robbed the other balseros is not invited.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const COAST: StringName = &"coast_cay"
const VILLAGE: StringName = &"caserio"
const PIECE: StringName = &"the_wedding"
const SITE: NodePath = ^"SetPiece_the_wedding"
const ROBBED: StringName = &"balseros_robados"
const WED: StringName = &"boda_en_el_cayo"
const RUM: StringName = &"rum"
const TILE: float = 16.0

var settings_path: String = UserTmp.path("test_la_boda_settings.cfg")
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


# A solo run as `background` in the village, the lone player beside the couple, their input off.
func _at_the_wedding(background: StringName = &"pescador") -> PlayerBody:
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
	body.global_position = _site().global_position + Vector2(0.0, TILE)
	return body


func _site() -> SetPieceSite:
	return shell.session.get_node_or_null(SITE) as SetPieceSite


func _elapse(seconds: float) -> void:
	WeatherManager.sky.advance(seconds)
	_site().step()


func _credits(ending: int = DataEnums.Ending.SOLO) -> Array[Dictionary]:
	return EndingScene.pages(ending, GameState.content, "es", {}, EndingScene.NO_VESSEL, 0, shell.session.run_record.flags)


static func _names_the_couple(pages: Array[Dictionary]) -> bool:
	return pages.any(func(page: Dictionary) -> bool: return String(page["text"]).contains("Los novios del cayo"))


func test_solo_staying_takes_half_a_day_and_puts_them_in_the_credits() -> void:
	var body: PlayerBody = await _at_the_wedding()
	var site := _site()
	assert_eq((site.look as SetPiecePeople).figures.size(), 5, "the couple, who marries them and two guests")
	for locale: String in ["es", "en"]:
		assert_true(SetPieceRows.fits(site.piece, locale), "its words fit the panel (%s)" % locale)
	assert_false(_names_the_couple(_credits()))
	site.send_ask(&"quedarse")
	assert_almost_eq(site.wait_left_s(), 360.0, 0.5)
	body.global_position += Vector2(0.0, 12.0 * TILE)
	_elapse(361.0)
	assert_true(site.is_open(), "not without the guest")
	body.global_position = site.global_position + Vector2(0.0, TILE)
	body.meters.morale = 50.0
	site.step()
	assert_eq(site.choice_id, &"quedarse")
	assert_almost_eq(body.meters.morale, 80.0, 0.5)
	assert_true(shell.session.run_record.has_flag(WED))
	assert_true(_names_the_couple(_credits()), "in the credits")
	assert_true(_names_the_couple(_credits(DataEnums.Ending.SE_QUEDARON)), "and for who stays on the storm key")
	assert_true((site.look as SetPiecePeople).visible, "the party goes on")


func test_solo_a_bottle_of_rum_marries_them_now() -> void:
	var body: PlayerBody = await _at_the_wedding()
	var site := _site()
	site.send_ask(&"brindar")
	assert_true(site.is_open(), "not without the rum")
	body.inventory.add(RUM, 1)
	site.send_ask(&"brindar")
	assert_eq(site.choice_id, &"brindar")
	assert_eq(body.inventory.count_id(RUM), 0, "the bottle is theirs")
	assert_almost_eq(body.meters.morale, 80.0, 0.5)
	assert_true(_names_the_couple(_credits()))


func test_solo_wishing_them_well_costs_no_time() -> void:
	var body: PlayerBody = await _at_the_wedding()
	_site().send_ask(&"felicitarlos")
	assert_eq(_site().choice_id, &"felicitarlos")
	assert_almost_eq(body.meters.morale, 55.0, 0.5)
	assert_false(_names_the_couple(_credits()), "who did not stay is not told of")


func test_solo_whoever_robbed_the_balseros_is_not_invited() -> void:
	var body: PlayerBody = await _at_the_wedding()
	shell.session.run_record.set_flag(ROBBED)
	body.inventory.add(RUM, 1)
	for id: StringName in [&"quedarse", &"brindar"]:
		_site().send_ask(id)
		assert_true(_site().is_open())
		assert_eq(_site().waiting_id, &"")
	_site().send_ask(&"felicitarlos")
	assert_false(_site().is_open())
