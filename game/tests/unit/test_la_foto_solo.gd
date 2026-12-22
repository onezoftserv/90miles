extends GutTest
## la-foto with exactly 1 player, offline (no hosting, no port, no second peer), through the real
## shell, on a journey of four islands (restored after each test): the photo lies beside the empty
## raft of island 4 and on no island before it; Ramón waits on island 4, the last, three or more
## cells from the landing; the lone player who picks the photo up and meets him hears his photo
## greeting and his ask, and a second talk hands it over: the photo goes, a drum comes, the run's
## flags are set, the hand-over opens with the spec's line, and Ramón joins the party. Joined, he
## talks his own companion lines and takes water in his flask; the final crossing takes him; landed,
## the ending is Todos with his line on the beach, and the knot opens in the player's profile. On
## the first reef, talks alone never take him.

const RAMON: StringName = &"ramon"
const PHOTO: StringName = &"foto_del_hijo"
const KNOT: StringName = &"nudo_pescador"
const RUN_SEED: int = 7
const FIRST_LINE_ES: String = "Rolandito. Mira cómo se ríe, el muy sinvergüenza. Nunca se quiso retratar serio."
const BEACH_ES: String = "Ramón se queda en la orilla con los pies en el agua y la foto en la mano. Al rato ya le preguntó a tres carros, a un cartero y a un perro."

var rig: PeopleRig = PeopleRig.new(self, "test_la_foto_solo")


func before_each() -> void:
	rig.before()
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", &"coast_cay", &"reef_traps", &"reef_traps"] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 6, 20, 40])
	journey.act_starts = PackedInt32Array([1])
	Journey.use(journey)


func after_each() -> void:
	Journey.use(null)
	rig.after()


func _photos(shell: GameShell) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion() and item.item_id == PHOTO:
			found.append(item)
	return found


func test_solo_finds_the_photo_hands_it_over_and_lands_with_ramon() -> void:
	var shell := rig.shell(RUN_SEED)
	var body := shell.session.body(1)
	assert_eq(_photos(shell).size(), 0, "none on the sandbar")
	await rig.go_to(shell, 2)
	assert_eq(_photos(shell).size(), 0, "none on the coast cay")
	await rig.go_to(shell, 3)
	assert_eq(_photos(shell).size(), 0, "none on the first reef, though its empty raft has the recipe")
	await rig.go_to(shell, 4)
	assert_true(shell.travel.on_last_island(), "island 4 is this journey's last")
	# The photo, beside the empty raft.
	var photos := _photos(shell)
	assert_eq(photos.size(), 1, "the photo lies on island 4")
	if photos.size() != 1:
		return
	var chain := GameState.content.get_entry(&"chains", &"reef_traps") as ChainData
	var island: GeneratedIsland = IslandSource.generated_island(chain, 4, RUN_SEED, GameState.content)
	var anchor: Vector2i = NpcPlacement.anchor_of(island.pois, &"balsa_vacia")
	assert_lte(photos[0].position.distance_to(IslandLayout.cell_center(anchor)), 6.0 * IslandLayout.TILE, "beside the empty raft")
	# Ramón waits on the last island, three or more cells from the landing.
	var keeper := NpcKeeper.of(shell.session)
	var standing := keeper.body_of(RAMON)
	assert_not_null(standing, "Ramón waits on the last island")
	if standing == null:
		return
	var spot: Vector2 = standing.position
	var landing: Vector2i = shell.island.built.landing_cells()[0]
	assert_gte(Vector2(CreatureNav.cell_of(spot) - landing).length(), 3.0, "three or more cells from the landing")
	# The lone player picks the photo up and meets him: he sees it and asks for it.
	body.global_position = photos[0].global_position
	photos[0].interactable.use(body)
	assert_eq(body.inventory.count_id(PHOTO), 1, "in the bag")
	var met: Array[StringName] = PeopleRig.talk(shell, RAMON)
	assert_eq(met, [&"ramon_greet_photo_1", &"ramon_greet_photo_2", &"ramon_la_foto_offer_1"] as Array[StringName], "his photo greeting, then his ask")
	assert_eq(body.inventory.count_id(PHOTO), 1, "a first talk takes nothing")
	assert_eq(keeper.prompt_for(RAMON, body, "es"), "Darle la foto a Ramón")
	# The hand-over.
	var handed: Array[StringName] = PeopleRig.talk(shell, RAMON)
	assert_false(handed.is_empty())
	if handed.is_empty():
		return
	assert_eq(handed[0], &"ramon_la_foto_done_1")
	assert_eq(keeper.talk_of(RAMON).line(handed[0]).text_es, FIRST_LINE_ES)
	assert_eq(body.inventory.count_id(PHOTO), 0, "the photo is his now")
	assert_eq(body.inventory.count_id(&"bidon"), 1, "a drum for the last crossing")
	for flag: StringName in [&"ramon_photo", &"keepsake_nudo_pescador", &"ramon_la_foto_done"]:
		assert_true(shell.session.run_record.has_flag(flag), String(flag))
	assert_false(shell.session.run_record.has_flag(&"ramon_la_nasa_done"), "the nasa was not done")
	await wait_process_frames(2)
	var companions := CompanionKeeper.of(shell.session)
	assert_true(companions.has_joined(RAMON), "he joins")
	assert_null(keeper.body_of(RAMON), "his standing figure is gone")
	var walking := companions.body_of(RAMON)
	assert_not_null(walking, "he walks with the party")
	if walking == null:
		return
	assert_lte(walking.global_position.distance_to(spot), 2.0 * PlayerBody.TILE_SIZE, "from his spot")
	assert_true(shell.session.run_record.has_flag(&"companion_ramon_alive"))
	# Joined, he talks his own companion lines.
	body.held_slot = -1
	body.global_position = walking.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	keeper.last_heard = []
	walking.interactable.use(body)
	assert_eq(keeper.last_heard.size(), 1, "one line")
	if keeper.last_heard.size() == 1:
		assert_string_starts_with(String(keeper.last_heard[0]), "ramon_chat_companion_", "his companion chat, never his reef chat")
	keeper.panel.close()
	# His flask takes water.
	var member: CompanionKeeper.Member = companions.members[RAMON]
	member.flask = 50.0
	companions._physics_process(1.0 / 60.0)
	PeopleRig.hold(body, &"rain_cup")
	assert_eq(companions.prompt_for(walking, body, "es"), "Llenarle el pomo a Ramón")
	keeper.last_heard = []
	walking.interactable.use(body)
	assert_gt(member.flask, 90.0, "a cup of rain fills it")
	assert_eq(keeper.last_heard, [&"ramon_flask_filled_1"] as Array[StringName])
	keeper.panel.close()
	# The final crossing takes him; landed, it is Todos with his line on the beach.
	var raft := GameState.content.get_entry(&"routes", &"raft") as RouteData
	companions.board(raft, walking.global_position, [body] as Array[PlayerBody])
	assert_eq(member.where, CompanionKeeper.Where.ABOARD, "aboard the last crossing")
	shell.travel.landed = true
	var made := RunSummary.collect(shell.session, 4, 1, 60.0, shell.death_lines, GameState.content, shell.arrival_lines)
	assert_eq(made.companion_fates, {RAMON: EndingRoleData.NpcEndState.ARRIVED} as Dictionary[StringName, int])
	made.landed = true
	EndingScene.fill(made, false, GameState.content, "es")
	assert_eq(made.ending_id, DataEnums.Ending.TODOS, "a lone player who lands with Ramón gets Todos")
	var texts: Array[String] = []
	for page: Dictionary in made.ending_pages:
		texts.append(String(page["text"]))
	assert_true(texts.has(BEACH_ES), "his line on the beach")
	# The knot opens in the lone player's profile.
	var recuerdos := RecuerdosKeeper.of(shell.session)
	assert_not_null(recuerdos)
	if recuerdos != null:
		assert_false(recuerdos.perfil.has_keepsake(KNOT), "not before the run ends")
		recuerdos.close_run(made)
		assert_true(made.prize_names(RunPrize.Kind.KEEPSAKE).has("Nudo del pescador"), "the summary names it")
		assert_true(Perfil.load_from(Perfil.path_beside(rig.settings_path)).has_keepsake(KNOT), "for good")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_on_the_first_reef_talks_never_take_him() -> void:
	var shell := rig.shell(RUN_SEED)
	await rig.go_to(shell, 3)
	var keeper := NpcKeeper.of(shell.session)
	assert_not_null(keeper.body_of(RAMON), "Ramón by his traps")
	if keeper.body_of(RAMON) == null:
		return
	var first: Array[StringName] = PeopleRig.talk(shell, RAMON)
	assert_eq(first[0], &"ramon_greet_1", "his own greeting: no photo in hand")
	var second: Array[StringName] = PeopleRig.talk(shell, RAMON)
	assert_false(second.is_empty())
	await wait_process_frames(2)
	assert_false(CompanionKeeper.of(shell.session).has_joined(RAMON), "a talk does not take him")
	assert_not_null(keeper.body_of(RAMON), "he still stands by his traps")
	assert_false(shell.session.run_record.has_flag(&"companion_ramon_alive"))
