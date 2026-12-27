extends GutTest
## el-fardo with exactly 1 player, offline (no hosting, no port, no second peer), through the game
## shell: the raft launched from the sandbar meets the bale (the piece pinned), the lone rider takes it
## from the deck and reads its lines; on the coast cay the bale's owners stand hidden by day and come
## ashore by night with their notice; on a deal night the bale buys the tow, only the bale goes, and
## they leave for good. In a second run the player hides all night and they come looking on the next
## island, where the robbery takes the bale with the rest; after that they never stand again.

const PIECE: StringName = &"the_bale"
const OWNERS: StringName = &"lancheros_del_fardo"
const KEEPSAKE: StringName = &"llave_almendron"
const RUN_SEED: int = 7
const LAND_S: float = 20.0
## By day the guard watches the whole sea and refuses every launch: the raft launches at night, the
## island's boats sent away.
const NIGHT_S: float = DayClock.NIGHT_START_S + 10.0

var rig: PeopleRig
var tuning: FardoTuning
var _deal_chance: float = 0.5


func before_each() -> void:
	rig = PeopleRig.new(self, "test_el_fardo_solo")
	rig.before()
	tuning = FardoTuning.standard()
	_deal_chance = SmugglersData.of(OWNERS).deal_chance
	SetPieceSites.pin(PIECE, true)


func after_each() -> void:
	SmugglersData.of(OWNERS).deal_chance = _deal_chance
	SetPieceSites.hold_off()
	rig.after()


func _sky(shell: GameShell) -> WorldSky:
	return shell.session.sky if shell.session.sky != null else WeatherManager.sky


func _set_time(shell: GameShell, at_s: float, next_day: bool = false) -> void:
	var clock: DayClock = _sky(shell).clock
	clock.set_time(at_s, clock.day + (1 if next_day else 0))


# The lone player builds the sandbar's raft and launches it at night, the island's patrol boats sent
# away (a boat in sight refuses the launch); the crossing, or null.
func _launch_raft(shell: GameShell) -> Crossing:
	WeatherManager.stop()
	_sky(shell).start_at(NIGHT_S)
	for boat: Creature in LaunchSight.boats_of(shell.session):
		boat.set_physics_process(false)
		(boat.brain as PatrolRoute).enter(PatrolRoute.State.AWAY)
		boat.state_id = PatrolRoute.State.AWAY
	var body := shell.session.body(1)
	var site := shell.session.get_node_or_null("RaftSite") as BuildSite
	assert_not_null(site, "the sandbar has a raft site")
	if site == null:
		return null
	body.global_position = site.global_position
	for id: StringName in site.recipe.inputs:
		body.inventory.add(id, site.recipe.inputs[id])
	site.deposit(body)
	site.work(1.0)
	PeopleRig.empty_hands(body)
	var raft := shell.session.get_node_or_null("Raft") as Raft
	assert_not_null(raft, "the raft is built")
	if raft == null:
		return null
	body.global_position = raft.global_position
	assert_true(shell.session.start_route_for(CoopSession.HOST_ID, &"raft"), "the raft launches")
	return shell.crossings[0] as Crossing if not shell.crossings.is_empty() else null


func _carry(body: PlayerBody) -> void:
	body.inventory.add(&"coco", 3)
	body.inventory.add(KEEPSAKE, 1)


func test_solo_the_bale_is_taken_at_sea_and_traded_for_the_tow() -> void:
	SmugglersData.of(OWNERS).deal_chance = 1.0
	var shell := rig.shell(RUN_SEED)
	await wait_process_frames(2)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	var crossing := _launch_raft(shell)
	if crossing == null:
		return
	var bale: int = CrossingFardo.piece(crossing.tuning)
	assert_gte(crossing.plan.find_piece(bale), 0, "the launch's plan carries the bale (the piece pinned)")
	assert_true(shell.session.run_record.has_flag(tuning.adrift_flag), "the run met it")
	# The plan written bare after the launch, the bale alone in it, so nothing else touches the raft.
	crossing.plan = CrossingPlan.create(60.0, [CrossingBeat.create(30.0, CrossingBeat.Kind.FLOTSAM, 3, bale)] as Array[RefCounted])
	var body := shell.session.body(1)
	var hud := crossing.get_node("Hud") as CrossingHud
	CrossingRig.run(crossing, 30.0 - crossing.tuning.hazard_lead_s + 0.2)
	assert_eq(hud.current_line("es"), tuning.sight_line[0], "it comes on the sea, and everyone reads that it has an owner")
	var deck := crossing.deck_rect()
	body.global_position = Vector2(deck.end.x - 1.0, deck.get_center().y)
	CrossingRig.run(crossing, 29.8 - crossing.elapsed_s)
	CrossingRig.hold(crossing, body, crossing.tuning.grab_hold_s + 0.2)
	CrossingRig.release(crossing, body)
	assert_eq(body.inventory.count_id(tuning.item_id), 1, "the lone rider hauled it aboard")
	assert_eq(hud.current_line("es"), tuning.taken_line[0], "and reads that someone will come for it")
	assert_true(shell.session.run_record.has_flag(tuning.taken_flag))
	# The rest of the crossing by day, so the owners are out at sea when the party lands.
	_set_time(shell, DayClock.MIDDAY_START_S + 10.0)
	CrossingRig.run(crossing, 60.5 - crossing.elapsed_s)
	assert_true(crossing.finished)
	await wait_until(func() -> bool: return shell.travel.history.current_index() == 2 and is_instance_valid(shell.island), LAND_S)
	assert_eq(shell.travel.history.current_index(), 2, "on the coast cay")
	await wait_process_frames(2)
	LibretaKeeper.of(shell.session).card.clear()
	var keeper := NpcKeeper.of(shell.session)
	var smugglers := keeper.smugglers
	smugglers.landed_for_s = 60.0
	var crew := keeper.body_of(OWNERS)
	assert_not_null(crew, "the bale's owners stand on the next island")
	if crew == null:
		return
	assert_null(keeper.body_of(&"lancheros"), "not the run's own smugglers")
	# By day nobody stands there.
	_set_time(shell, DayClock.MIDDAY_START_S + 10.0)
	smugglers.step(0.1)
	assert_false(smugglers.is_ashore(OWNERS))
	assert_false(crew.visible, "by day their boat is out at sea")
	assert_eq(smugglers.arrival_notice, "", "nothing told by day")
	# By night their boat runs up on the beach and everyone is told.
	body.stealth_state = MovementStep.Stealth.HIDDEN
	_set_time(shell, NIGHT_S)
	smugglers.step(0.1)
	assert_true(smugglers.is_ashore(OWNERS))
	assert_true(crew.visible)
	var arrive: String = NpcTalk.create(GameState.content.get_entry(&"npcs", OWNERS) as NpcData, GameState.content).form_text(SmugglersKeeper.ARRIVE_NOTICE, "es")
	assert_eq(smugglers.arrival_notice, arrive, "«Vienen por su fardo.»")
	assert_eq(shell.hud.notice.shown_text(), arrive, "on the HUD")
	smugglers.arrival_notice = ""
	smugglers.step(0.1)
	assert_eq(smugglers.arrival_notice, "", "told once a night")
	# Seen: tonight the deal.
	_carry(body)
	body.stealth_state = MovementStep.Stealth.VISIBLE
	body.global_position = crew.global_position + Vector2(3.0 * IslandLayout.TILE, 0.0)
	smugglers.step(0.1)
	assert_eq(smugglers.mood_of(OWNERS), SmugglersKeeper.Mood.DEAL)
	assert_true(String(keeper.last_call).begins_with("lancheros_del_fardo_call_deal"), "they call for it")
	assert_eq(PeopleRig.talk(shell, OWNERS)[0], &"lancheros_del_fardo_offer_1", "the offer: the bale for a tow")
	assert_eq(keeper.prompt_for(OWNERS, body, "es"), "Dar el fardo")
	assert_eq(PeopleRig.talk(shell, OWNERS)[0], &"lancheros_del_fardo_deal_done_1")
	assert_eq(body.inventory.count_id(tuning.item_id), 0, "the bale goes")
	assert_eq(body.inventory.count_id(&"coco"), 3, "and nothing else")
	assert_eq(body.inventory.count_id(KEEPSAKE), 1)
	assert_eq(smugglers.paid_units, 1)
	var data := SmugglersData.of(OWNERS)
	assert_true(shell.session.run_record.has_flag(data.tow_flag), "the tow is the party's")
	watch_signals(smugglers)
	smugglers.step(0.1)
	assert_signal_emitted_with_parameters(smugglers, "left", [OWNERS, true])
	assert_true(shell.session.run_record.has_flag(data.met_flag), "met: they come no more")
	await wait_process_frames(2)
	assert_null(keeper.body_of(OWNERS), "they shove off")
	# A raft crossing the host really rolls off each island they can come to: the bale drifts by from
	# the first crossing on, so from the second island to the last (lo-que-dice-la-mar).
	for left: int in range(2, Journey.island_count() + 1):
		shell.session.run_record.set_flag(data.tow_flag)
		var rolled := CrossingRig.rolled(&"raft", left, 7)
		var towed := LancheroTow.applied(rolled, shell.session, CrossingTuning.standard())
		assert_almost_eq(towed.length_s, maxf(rolled.length_s * (1.0 - data.tow_cut), data.tow_min_left_s), 0.001, "island %d: the next crossing is towed" % left)
		assert_false(shell.session.run_record.has_flag(data.tow_flag), "once")


func test_solo_hidden_all_night_they_come_looking_on_the_next_island() -> void:
	SmugglersData.of(OWNERS).deal_chance = 0.0
	var shell := rig.shell(RUN_SEED)
	var body := shell.session.body(1)
	var keeper := NpcKeeper.of(shell.session)
	assert_null(keeper.body_of(OWNERS), "nobody comes for a bale nobody took")
	# The bale taken on the crossing (as the first test does at sea).
	shell.session.run_record.set_flag(tuning.taken_flag)
	body.inventory.add(tuning.item_id, 1)
	_carry(body)
	await rig.go_to(shell, 2)
	var smugglers := keeper.smugglers
	smugglers.landed_for_s = 60.0
	assert_not_null(keeper.body_of(OWNERS), "on the coast cay")
	if keeper.body_of(OWNERS) == null:
		return
	# Hidden all night: never seen.
	body.stealth_state = MovementStep.Stealth.HIDDEN
	_set_time(shell, NIGHT_S)
	for tick: int in 60:
		smugglers.step(0.1)
	assert_true(smugglers.is_ashore(OWNERS))
	assert_eq(smugglers.mood_of(OWNERS), SmugglersKeeper.Mood.UNSEEN, "hidden, they never see you")
	_set_time(shell, DayClock.DAY_START_S - 10.0, true)
	smugglers.step(0.1)
	assert_false(smugglers.is_ashore(OWNERS), "at dawn their boat is out at sea again")
	assert_false(shell.session.run_record.has_flag(SmugglersData.of(OWNERS).met_flag), "they have not met the party")
	# The next island: they come looking.
	await rig.go_to(shell, 3)
	var crew := keeper.body_of(OWNERS)
	assert_not_null(crew, "they stand on the next island too")
	if crew == null:
		return
	# Seen on a robbery night: the bale goes with everything but the keepsake.
	body.stealth_state = MovementStep.Stealth.VISIBLE
	smugglers.landed_for_s = 60.0
	_set_time(shell, NIGHT_S)
	body.global_position = crew.global_position + Vector2(3.0 * IslandLayout.TILE, 0.0)
	smugglers.step(0.1)
	assert_eq(smugglers.mood_of(OWNERS), SmugglersKeeper.Mood.ROB)
	assert_eq(PeopleRig.talk(shell, OWNERS)[0], &"lancheros_del_fardo_rob_talk_1", "no talking them out of it")
	body.global_position = crew.global_position + Vector2(3.0 * IslandLayout.TILE, 0.0)
	smugglers.step(SmugglersData.of(OWNERS).rob_s)
	assert_eq(body.inventory.count_id(tuning.item_id), 0, "the robbery takes the bale")
	assert_eq(body.inventory.count_id(&"coco"), 0, "and the rest")
	assert_eq(body.inventory.count_id(KEEPSAKE), 1, "never a keepsake")
	assert_true(shell.session.run_record.has_flag(SmugglersData.of(OWNERS).met_flag), "met")
	assert_false(shell.session.run_record.has_flag(SmugglersData.of(OWNERS).tow_flag), "no tow from a robbery")
	await wait_process_frames(2)
	assert_null(keeper.body_of(OWNERS), "they shove off")
	# They never stand again.
	await rig.go_to(shell, 4)
	assert_null(keeper.body_of(OWNERS), "met once, they come no more")


func test_solo_without_the_bale_there_is_no_deal() -> void:
	SmugglersData.of(OWNERS).deal_chance = 1.0
	var shell := rig.shell(RUN_SEED)
	var body := shell.session.body(1)
	shell.session.run_record.set_flag(tuning.taken_flag)
	await rig.go_to(shell, 2)
	var keeper := NpcKeeper.of(shell.session)
	var smugglers := keeper.smugglers
	smugglers.landed_for_s = 60.0
	var crew := keeper.body_of(OWNERS)
	assert_not_null(crew)
	if crew == null:
		return
	_carry(body)
	_set_time(shell, NIGHT_S)
	body.stealth_state = MovementStep.Stealth.VISIBLE
	body.global_position = crew.global_position + Vector2(3.0 * IslandLayout.TILE, 0.0)
	smugglers.step(0.1)
	assert_eq(smugglers.mood_of(OWNERS), SmugglersKeeper.Mood.DEAL)
	assert_eq(PeopleRig.talk(shell, OWNERS)[0], &"lancheros_del_fardo_offer_empty_1", "lost the bale: no bale, no deal")
	assert_ne(keeper.prompt_for(OWNERS, body, "es"), "Dar el fardo", "nothing to hand over")
	assert_eq(PeopleRig.talk(shell, OWNERS)[0], &"lancheros_del_fardo_offer_empty_1")
	assert_eq(body.inventory.count_id(&"coco"), 3, "they take nothing else")
	assert_false(shell.session.run_record.has_flag(SmugglersData.of(OWNERS).tow_flag))
	# A Músico gets the deal on a robbery night too, as with the smugglers.
	SmugglersData.of(OWNERS).deal_chance = 0.0
	body.background_id = &"musico"
	assert_true(smugglers.party_deals(OWNERS))
