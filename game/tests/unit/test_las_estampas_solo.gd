extends GutTest
## las-estampas with exactly 1 player, offline (no hosting, no port, no second peer), through the real
## shell on the two-island journey (ShortJourney: leaving the coast cay is the final crossing): a lone
## balsero who lands sees Solo's picture behind the card, the long beach with the pay phone and their
## own walk up from the water, drawn in the look they picked; the scene is the caption's, then the
## libreta goes on the card over the shaded picture, and the picture goes with the card. A lone
## balsero who lands with a companion whose NPC names El Niño (El Chino in the test's cache, standing
## in for Yunior) sees him at the waterline in front, and one taken in the cutter's last beam crouches on
## its deck under the guards. Nothing of the picture leaves the machine.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const RUN_SEED: int = 1
const COAST: StringName = &"coast_cay"
const CHINO: StringName = &"el_chino"
const PINTA: String = "body_woman:2:hair_1"

var settings_path: String = UserTmp.path("test_las_estampas_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)
	ShortJourney.use()


func after_each() -> void:
	get_tree().paused = false
	ShortJourney.restore()
	WeatherManager.stop()
	NetManager.leave()
	GameState.content._cache.erase("npcs/%s" % CHINO)
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _shell(run_seed: int = RUN_SEED) -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.session.world_state["run_seed"] = run_seed
	shell.island.with_creatures = false
	return shell


func _to_the_coast(shell: GameShell) -> void:
	shell.travel.travel(COAST)
	await wait_process_frames(2)
	shell.island.with_creatures = false
	assert_true(shell.travel.is_final_crossing(), "leaving the coast cay ends this journey")


# Builds the raft at its site and launches it, the companions beside it: the final crossing.
func _launch(shell: GameShell) -> Crossing:
	var body := shell.session.body(1)
	var site := shell.session.get_node("RaftSite") as BuildSite
	body.global_position = site.global_position
	for id: StringName in site.recipe.inputs:
		body.inventory.add(id, site.recipe.inputs[id])
	site.deposit(body)
	site.work(1.0)
	var raft := shell.session.get_node_or_null("Raft") as Raft
	assert_not_null(raft)
	if raft == null:
		return null
	body.global_position = raft.global_position
	var companions := CompanionKeeper.of(shell.session)
	if companions != null:
		for id: StringName in companions.members:
			var standing := companions.body_of(id)
			if standing != null:
				standing.global_position = raft.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	assert_true(shell.session.start_route_for(CoopSession.HOST_ID, &"raft"), "the raft launches")
	return shell.crossings[0] as Crossing if not shell.crossings.is_empty() else null


func _land(shell: GameShell, crossing: Crossing) -> SummaryScreen:
	crossing.plan = CrossingPlan.create(60.0)
	crossing.tie(1)
	while not crossing.finished:
		CrossingRig.run(crossing, CrossingRig.STEP_S)
	for i: int in 12:
		await wait_process_frames(1)
		if shell.flow == GameShell.Flow.SUMMARY:
			break
	assert_eq(shell.flow, GameShell.Flow.SUMMARY, "the run is over")
	return shell.screen as SummaryScreen


func _press(card: LibretaEnding) -> void:
	card.advance(LibretaEnding.ACCEPT_DELAY_S)
	card.skip()


func test_solo_lands_and_sees_the_phone_at_the_end_of_their_walk() -> void:
	var shell := _shell()
	shell.session.body(1).pinta = PINTA
	await _to_the_coast(shell)
	var crossing := await _launch(shell)
	if crossing == null:
		return
	var summary := await _land(shell, crossing)
	assert_eq(summary.summary.ending_id, DataEnums.Ending.SOLO, "one survivor: Solo")
	assert_eq(summary.summary.looks.get(1), {"slot": 0, "pinta": PINTA}, "the summary keeps the look they picked")
	var card: LibretaEnding = summary.ending
	assert_not_null(card, "the card plays")
	if card == null:
		return
	card.set_process(false)
	var picture: EndingPicture = card.picture
	assert_not_null(picture, "over the ending's picture")
	if picture == null:
		return
	assert_eq(picture.art, EndingArtData.of(DataEnums.Ending.SOLO))
	assert_eq(picture.people, [{"kind": EndingPicture.Kind.PLAYER, "slot": 0, "pinta": PINTA}] as Array[Dictionary], "the lone balsero, in their look")
	assert_eq(picture.figures().size(), 1)
	var still: Texture2D = (picture.figures()[0].get_node(^"Sprite") as Sprite2D).texture
	var plain: Texture2D = EndingPicture.player_still(0, "", picture.art.pose)
	assert_ne(still.get_image().get_data(), plain.get_image().get_data(), "drawn in the pinta, not the slot's own look")
	var phone: bool = false
	for prop: EndingPropData in picture.shown_props:
		phone = phone or prop.texture.resource_path.ends_with("telefono.png")
	assert_true(phone, "the pay phone")
	assert_not_null(picture.get_node(NodePath(EndingPicture.FLAT_NAME)).get_node_or_null(^"Trail"), "their walk up the beach")
	var scene_size: int = summary.summary.ending_pages.size()
	assert_eq(card.scene_count, scene_size, "the scene is the caption's")
	assert_true(card.in_scene())
	assert_eq(card.caption_texts()[0], "Sola.", "under its title, a woman's in this look")
	for index: int in scene_size:
		_press(card)
	assert_false(card.in_scene(), "then the libreta goes on the card")
	assert_false(card.card_texts().is_empty())
	card.advance(LibretaEnding.SHADE_S)
	assert_almost_eq(card.shade.color.a, LibretaEnding.SHADE_ALPHA, 0.001, "over the shaded picture")
	card.advance(600.0)
	await wait_process_frames(2)
	assert_null(summary.ending, "the card ended")
	assert_false(is_instance_valid(picture), "and the picture went with it")
	assert_true(summary.panel.visible)
	assert_eq(shell.session.run_flags_sent, 0, "nothing was sent")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


# The first run seed whose companion lot stands El Chino on the coast cay.
func _seed_with_chino() -> int:
	for run_seed: int in range(1, 200):
		if CompanionLot.plan_for(run_seed, GameState.content).has(CHINO):
			return run_seed
	return 0


func test_solo_lands_with_the_kid_and_he_stands_at_the_waterline() -> void:
	var npc := (GameState.content.get_entry(&"npcs", CHINO) as NpcData).duplicate(true) as NpcData
	npc.arrival_ending = DataEnums.Ending.EL_NINO
	GameState.content._cache["npcs/%s" % CHINO] = npc
	var run_seed: int = _seed_with_chino()
	assert_gt(run_seed, 0, "a seed stands him on the coast cay")
	var shell := _shell(run_seed)
	await _to_the_coast(shell)
	var body := shell.session.body(1)
	var standing := NpcKeeper.of(shell.session).body_of(CHINO)
	assert_not_null(standing, "the lot stood him on the coast cay")
	if standing == null:
		return
	body.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(body)
	assert_true(PeopleRig.say_yes(body, standing), "he asks, and the lone player says yes")
	await wait_process_frames(2)
	assert_true(CompanionKeeper.of(shell.session).has_joined(CHINO), "one talk and he joins")
	var crossing := await _launch(shell)
	if crossing == null:
		return
	var summary := await _land(shell, crossing)
	assert_eq(summary.summary.ending_id, DataEnums.Ending.EL_NINO, "the kid came ashore: El Niño")
	var card: LibretaEnding = summary.ending
	assert_not_null(card)
	if card == null:
		return
	card.set_process(false)
	var picture: EndingPicture = card.picture
	assert_not_null(picture)
	if picture == null:
		return
	assert_eq(picture.people.size(), 2, "the balsero and the kid")
	assert_eq(picture.people[1].get("npc"), CHINO)
	assert_true(picture.people[1].get("lead", false), "he leads")
	assert_eq(picture.places[1], picture.art.lead_at.round(), "at the waterline in front")
	assert_lt(picture.places[0].y, picture.places[1].y, "the balsero behind him")
	assert_eq(card.caption_texts()[0], "El Niño.")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


# What the launch rolled is the Strait; then the plan is written short around the same set piece (as
# test_el_estrecho_solo does).
func _the_strait(crossing: Crossing) -> CrossingPlan:
	assert_true(crossing.in_strait, "the final crossing rides the Strait")
	var beats: Array[RefCounted] = []
	for at: float in [8.0, 16.0, 24.0, 32.0, 40.0, 48.0, 56.0, 64.0, 72.0]:
		beats.append(CrossingBeat.create(at, CrossingBeat.Kind.FLOTSAM, 3, 1))
	beats.append(CrossingBeat.create(86.0, CrossingBeat.Kind.ROCK, -5))
	beats.append(CrossingBeat.create(86.0, CrossingBeat.Kind.ROCK, 5))
	var short := EstrechoPass.applied(CrossingPlan.create(90.0, beats), true, crossing.tuning)
	crossing.plan = short
	return short


func test_solo_returned_crouches_on_the_cutters_deck() -> void:
	WeatherManager.sky.start_at(0.0)
	var shell := _shell()
	await _to_the_coast(shell)
	var crossing := await _launch(shell)
	if crossing == null:
		return
	var strait := _the_strait(crossing)
	CrossingRig.run(crossing, strait.squall_hit_s() - 1.0)
	crossing.tie(1)
	CrossingRig.run(crossing, crossing.tuning.squall_blow_s + 2.0)
	crossing.untie(1)
	while not crossing.finished:
		for index: int in crossing.fins:
			crossing.shoo_shark(index)
		CrossingRig.run(crossing, CrossingRig.STEP_S)
	assert_true(crossing.result.caught, "standing in the last beam: taken")
	var summary: SummaryScreen = null
	for i: int in 12:
		await wait_process_frames(1)
		if shell.flow == GameShell.Flow.SUMMARY:
			summary = shell.screen as SummaryScreen
			break
	assert_not_null(summary, "the run is over")
	if summary == null:
		return
	assert_eq(summary.summary.ending_id, DataEnums.Ending.DEVUELTO)
	var card: LibretaEnding = summary.ending
	assert_not_null(card, "the card plays the scene alone")
	if card == null:
		return
	card.set_process(false)
	var picture: EndingPicture = card.picture
	assert_not_null(picture, "over the cutter's deck at night")
	if picture == null:
		return
	assert_eq(picture.art, EndingArtData.of(DataEnums.Ending.DEVUELTO))
	assert_eq(picture.art.pose, &"crouch_down", "crouched")
	assert_eq(picture.people.size(), 1, "the balsero")
	assert_eq(picture.figures().size(), 1 + picture.art.guards.size(), "under the guards")
	assert_eq(card.caption_texts()[0], "Devuelto.")
	card.advance(600.0)
	await wait_process_frames(2)
	assert_null(summary.ending, "the scene was the whole card")
	assert_eq(summary.heading.text, Habla.t(SummaryScreen.RETURNED_HEADING))
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")
