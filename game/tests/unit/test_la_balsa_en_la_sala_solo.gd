extends GutTest
## la-balsa-en-la-sala with exactly 1 player, offline, through the game shell (island-generation "Set
## pieces on a drawn island", "The living-room raft"; ui-shell "The set-piece panel"; escape-routes "A
## vessel laid whole by a set piece"; guardacostas-stealth "A set piece that reports the party"). The lone
## player crosses to the coast cay, pinned to the village with the living-room raft pinned in: the middle
## house shows the raft jammed in its door, the prompt at its door reads "Mirar adentro de la casa", and a
## press opens the set-piece panel with the three choices. Alone, the window shows dimmed and asking it
## shows its refusal and sends nothing; a lone Mecánico may take it. Taking the raft apart lays 3 tubes,
## 2 ropes and 2 driftwood on the floor and leaves the house as drawn; knocking the wall down lays the
## raft whole at the raft site, 115 of 115 with the padding fitted and the driftwood already given lying
## back beside it, makes a 20-tile noise and draws the wall knocked in; when the report rolls, the patrol
## comes to its horizon at once. With a raft already built the wall strips the second for parts. Once
## taken it stands closed for the run, the restarted island included. Nothing needs a teammate: the
## window's lone way is the Mecánico, and the other two never ask for one.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const COAST: StringName = &"coast_cay"
const VILLAGE: StringName = &"caserio"
const PIECE: StringName = &"balsa_en_la_sala"
const SITE: NodePath = ^"SetPiece_balsa_en_la_sala"
const CELL: Vector2i = Vector2i(61, 30)
const MIDDLE_HOUSE: NodePath = ^"Shelter2"
const BALSA_ART: String = "res://assets/art/structures/casa_pescador_balsa.png"
const TUMBADA_ART: String = "res://assets/art/structures/casa_pescador_tumbada.png"
const HOUSE_ART: String = "res://assets/art/structures/casa_pescador.png"
const TILE: float = 16.0
## How far from the site the choice's things lie, at most.
const LAID_TILES: float = 2.5

var settings_path: String = UserTmp.path("test_la_balsa_en_la_sala_solo_settings.cfg")
var shell: GameShell = null


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	ChainVariants.pin(COAST, VILLAGE)
	SetPieceSites.pin(PIECE, true)


func after_each() -> void:
	_key(KEY_E, false)
	shell = null
	EffectApplier.roll = Callable()
	ChainVariants.unpin_all()
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo run as `background` standing in the village (island 2), the lone player's input off, creatures
# only when asked, the player at the site's door with morale at 50.
func _in_the_village(background: StringName = &"pescador", creatures: bool = false) -> PlayerBody:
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
	shell.island.with_creatures = creatures
	shell.travel.travel(COAST)
	await wait_process_frames(2)
	var body := shell.session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.meters.morale = 50.0
	var site := _site()
	if site != null:
		# Nearer the site than the bicycle tube on the floor below it or the slogan beside it.
		body.global_position = site.global_position + Vector2(0.0, -4.0)
	return body


func _site() -> SetPieceSite:
	return shell.session.get_node_or_null(SITE) as SetPieceSite


func _house() -> Sprite2D:
	return shell.island.get_node_or_null(MIDDLE_HOUSE) as Sprite2D


func _raft_site() -> BuildSite:
	return shell.session.get_node_or_null(NodePath(SandbarIsland.RAFT_SITE_NAME)) as BuildSite


func _raft() -> Raft:
	return shell.session.get_node_or_null(NodePath(SandbarIsland.RAFT_NAME)) as Raft


# Units of `item_id` lying within `tiles` of `at`.
func _lying(item_id: StringName, at: Vector2, tiles: float) -> int:
	var units: int = 0
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == item_id and not item.is_queued_for_deletion() and item.global_position.distance_to(at) <= tiles * TILE:
			units += item.count
	return units


func _frame() -> void:
	var body := shell.session.body(CoopSession.HOST_ID)
	body.intent = body.player_input.build_intent()
	body.advance(0.1)
	shell.hud.prompt.tick(0.1)
	shell.hud.set_piece_panel.step(0.1)


func _key(keycode: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	event.keycode = keycode
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _choice_index(id: StringName) -> int:
	var panel := shell.hud.set_piece_panel
	for index: int in panel.shown.size():
		if panel.shown[index].id == id:
			return index
	return -1


func test_solo_the_middle_house_shows_the_raft_and_a_press_opens_the_panel() -> void:
	var body: PlayerBody = await _in_the_village()
	var site := _site()
	assert_not_null(site, "the site stands on the village")
	if site == null:
		return
	assert_eq(Vector2i((site.global_position / TILE).floor()), CELL, "on the middle house's floor")
	assert_same(site.house, _house(), "under the middle house")
	assert_eq(_house().texture.resource_path, BALSA_ART, "the raft jammed in its door")
	assert_true(site.is_open())
	var words := InteractPrompt.head_parts(site.interactable, body, "E", HudText.load_default(), "es")
	assert_eq(words[1], "adentro de la casa", "the prompt does not give it away")
	assert_string_contains(words[0], "Mirar")
	_frame()
	assert_same(shell.hud.prompt.target, site.interactable, "the site is the candidate at its door")
	_key(KEY_E, true)
	_frame()
	_key(KEY_E, false)
	_frame()
	var panel := shell.hud.set_piece_panel
	assert_true(panel.is_open(), "E opens the set-piece panel")
	assert_eq(panel.choice_count(), 3)
	var rows := panel.row_texts()
	assert_eq(rows[0], "La balsa en la sala")
	assert_true(panel.is_dimmed(_choice_index(&"por_la_ventana")), "alone, the window is dimmed")
	assert_false(panel.is_dimmed(_choice_index(&"desarmarla")))
	assert_false(panel.is_dimmed(_choice_index(&"tumbar_la_pared")))
	# Asking the window alone shows why and sends nothing.
	assert_false(panel.choose(_choice_index(&"por_la_ventana")))
	assert_true(shell.hud.notice.has_line(SetPieceRows.refusal_of(site.choice(&"por_la_ventana"), "es")), "its refusal on the notice row")
	assert_true(panel.is_open(), "the panel stays")
	assert_true(site.is_open(), "and nothing happened")
	assert_false(site.decide(CoopSession.HOST_ID, &"por_la_ventana"), "the host refuses it too")
	# Walking off closes the panel.
	body.global_position += Vector2(6.0 * TILE, 0.0)
	_frame()
	assert_false(panel.is_open(), "out of reach, it closes")


func test_solo_taking_it_apart_lays_its_parts_on_the_floor_and_the_house_is_as_drawn() -> void:
	await _in_the_village()
	var site := _site()
	assert_not_null(site)
	if site == null:
		return
	var at: Vector2 = site.global_position
	var before: Dictionary[StringName, int] = {}
	for id: StringName in [&"inner_tube", &"rope", &"driftwood"]:
		before[id] = _lying(id, at, LAID_TILES)
	assert_true(shell.hud.set_piece_panel.show_for(site))
	shell.hud.set_piece_panel.choose(_choice_index(&"desarmarla"))
	await wait_process_frames(2)
	assert_false(site.is_open(), "closed")
	assert_eq(_lying(&"inner_tube", at, LAID_TILES) - before[&"inner_tube"], 3, "three tubes")
	assert_eq(_lying(&"rope", at, LAID_TILES) - before[&"rope"], 2, "two ropes")
	assert_eq(_lying(&"driftwood", at, LAID_TILES) - before[&"driftwood"], 2, "two pieces of driftwood")
	assert_eq(_house().texture.resource_path, HOUSE_ART, "the house as drawn")
	assert_true(shell.session.run_record.has_flag(&"set_piece:balsa_en_la_sala:desarmarla"), "the run remembers")
	assert_not_null(_raft_site(), "the raft site is untouched")
	assert_null(_raft())
	assert_string_contains(shell.hud.note_label.shown_text(), site.choice(&"desarmarla").outcome_es)
	assert_false(site.decide(CoopSession.HOST_ID, &"tumbar_la_pared"), "nothing more from it")
	assert_false(shell.hud.set_piece_panel.show_for(site), "and no panel")


func test_solo_the_wall_lays_the_raft_whole_with_the_given_wood_beside_it() -> void:
	await _in_the_village()
	var site := _site()
	var raft_site := _raft_site()
	assert_not_null(site)
	assert_not_null(raft_site)
	if site == null or raft_site == null:
		return
	raft_site.deposited[&"driftwood"] = 2
	var heard: Array[float] = []
	shell.session.events.noise_made.connect(func(_at: Vector2, radius: float, _source: StringName) -> void: heard.append(radius))
	EffectApplier.roll = func() -> float: return 0.99
	assert_true(site.decide(CoopSession.HOST_ID, &"tumbar_la_pared"))
	await wait_process_frames(2)
	var raft := _raft()
	assert_not_null(raft, "the raft stands at the raft site, whole")
	if raft == null:
		return
	assert_null(_raft_site(), "no site left to build")
	assert_eq(raft.fittings, [&"raft_relleno"] as Array[StringName], "with its padding")
	assert_almost_eq(raft.max_integrity, 115.0, 0.01)
	assert_almost_eq(raft.integrity, 115.0, 0.01, "115 of 115")
	assert_eq(site.last_vessel, VesselLay.Result.WHOLE)
	assert_false(site.last_reported, "the report did not roll")
	var back: Vector2 = raft.global_position + raft.work_offset() * VesselLay.DEPOSITS_OFF
	assert_eq(_lying(&"driftwood", back, 1.5), 2, "the driftwood already given lies back beside it")
	assert_true(heard.has(20.0), "the crash is a 20-tile noise")
	assert_eq(_house().texture.resource_path, TUMBADA_ART, "the front wall knocked in")
	var line := shell.hud.note_label.shown_text()
	assert_string_contains(line, site.choice(&"tumbar_la_pared").outcome_es)
	assert_string_contains(line, HudText.load_default().line(&"set_piece_vessel_laid", "es"))
	assert_false(line.contains(HudText.load_default().line(&"set_piece_reported", "es")), "no report")


func test_solo_the_report_brings_the_patrol_now() -> void:
	await _in_the_village(&"pescador", true)
	await wait_physics_frames(3)
	var site := _site()
	assert_not_null(site)
	if site == null:
		return
	var patrol: PatrolData = (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	for boat: Creature in InformerKeeper.boats_of(shell.session):
		(boat.brain as PatrolRoute).set_clock(patrol.horizon_warning_s + patrol.route_lap_s + 2.0)
	await wait_physics_frames(2)
	EffectApplier.roll = func() -> float: return 0.1
	assert_true(site.decide(CoopSession.HOST_ID, &"tumbar_la_pared"))
	assert_true(site.last_reported, "someone saw the mess")
	var boats: Array[Creature] = InformerKeeper.boats_of(shell.session)
	assert_gt(boats.size(), 0, "a patrol boat is on its way, whatever the island rolled")
	for boat: Creature in boats:
		assert_lt((boat.brain as PatrolRoute).clock_s, 1.0, "its own loop starts over: its horizon, then its lap")
	await wait_process_frames(2)
	assert_string_contains(shell.hud.note_label.shown_text(), HudText.load_default().line(&"set_piece_reported", "es"))


func test_solo_a_lone_mecanico_takes_it_out_the_window() -> void:
	var body: PlayerBody = await _in_the_village(&"mecanico")
	var site := _site()
	assert_not_null(site)
	if site == null:
		return
	assert_true(shell.hud.set_piece_panel.show_for(site))
	assert_false(shell.hud.set_piece_panel.is_dimmed(_choice_index(&"por_la_ventana")), "a Mecánico turns it on edge")
	assert_true(shell.hud.set_piece_panel.choose(_choice_index(&"por_la_ventana")))
	await wait_process_frames(2)
	assert_false(site.is_open())
	assert_not_null(_raft(), "the raft whole at the raft site")
	assert_almost_eq(body.meters.morale, 55.0, 0.01, "and the morale of having done it clean")
	assert_eq(_house().texture.resource_path, HOUSE_ART, "not a scratch on the house")


func test_solo_with_a_raft_already_built_the_wall_strips_the_second_for_parts() -> void:
	await _in_the_village()
	var site := _site()
	var raft_site := _raft_site()
	assert_not_null(site)
	assert_not_null(raft_site)
	if site == null or raft_site == null:
		return
	raft_site.finish_whole()
	await wait_process_frames(1)
	var raft := _raft()
	assert_not_null(raft)
	var integrity: float = raft.integrity if raft != null else 0.0
	var at: Vector2 = site.global_position
	var before: Dictionary[StringName, int] = {}
	for id: StringName in [&"inner_tube", &"rope", &"driftwood"]:
		before[id] = _lying(id, at, LAID_TILES)
	EffectApplier.roll = func() -> float: return 0.99
	assert_true(site.decide(CoopSession.HOST_ID, &"tumbar_la_pared"))
	await wait_process_frames(2)
	assert_eq(site.last_vessel, VesselLay.Result.PARTS)
	assert_eq(_lying(&"driftwood", at, LAID_TILES) - before[&"driftwood"], 6)
	assert_eq(_lying(&"inner_tube", at, LAID_TILES) - before[&"inner_tube"], 3)
	assert_eq(_lying(&"rope", at, LAID_TILES) - before[&"rope"], 4)
	assert_same(_raft(), raft, "the raft built stays as it was")
	assert_almost_eq(_raft().integrity, integrity, 0.01)
	assert_string_contains(shell.hud.note_label.shown_text(), HudText.load_default().line(&"set_piece_vessel_parts", "es"))


func test_solo_once_taken_it_stands_closed_on_the_restarted_island() -> void:
	await _in_the_village()
	var site := _site()
	assert_not_null(site)
	if site == null:
		return
	EffectApplier.roll = func() -> float: return 0.99
	assert_true(site.decide(CoopSession.HOST_ID, &"tumbar_la_pared"))
	await wait_process_frames(2)
	shell.travel.travel(&"sandbar")
	await wait_process_frames(2)
	assert_null(_site(), "gone with the village")
	shell.travel.restart()
	await wait_process_frames(3)
	assert_eq(shell.travel.history.current_id(), COAST, "back on the coast cay")
	var again := _site()
	assert_not_null(again, "it stands where it stood")
	if again == null:
		return
	assert_false(again.is_open(), "closed by the run's flag")
	assert_eq(again.choice_id, &"tumbar_la_pared")
	assert_eq(_house().texture.resource_path, TUMBADA_ART, "the wall still down")
	assert_false(again.decide(CoopSession.HOST_ID, &"desarmarla"), "nothing more from it")
