extends GutTest
## lo-que-dice-la-regla with exactly 1 player, offline, but for the cases that need a friend, which put a second player
## in the same session: what the older rules promise and the game did not do, one test each.

const CAY: StringName = &"cayo_sin_norte"
const TOWING: StringName = &"wreck_repair"
const YUNI: int = 1
const PAPO: int = 7
const TILE: float = 16.0
const K := CrossingBeat.Kind
const M := DataEnums.Meter

var rig: PeopleRig = PeopleRig.new(self, "test_lo_que_dice_la_regla_solo")
var secret: SecretTuning = SecretTuning.standard()


func before_each() -> void:
	rig.before()


func after_each() -> void:
	rig.after()


func _body(shell: GameShell) -> PlayerBody:
	return shell.session.body(YUNI)


# A friend beside the player, with no network.
func _friend(session: CoopSession) -> PlayerBody:
	session._add_player(PAPO)
	session.roster[PAPO] = "Papo"
	var papo := session.body(PAPO)
	papo.player_input.enabled = false
	papo.auto_advance = false
	papo.global_position = session.body(YUNI).global_position + Vector2(TILE, 0.0)
	return papo


func _lying(session: CoopSession, item_id: StringName) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == item_id and not item.is_queued_for_deletion():
			found.append(item)
	return found


# --- friends -----------------------------------------------------------------------------------------

func test_nothing_is_handed_or_thrown_to_somebody_whose_game_was_cut_off() -> void:
	var shell := rig.shell()
	var session := shell.session
	var me := _body(shell)
	var papo := _friend(session)
	me.inventory.add(&"coco", 1)
	papo.meters.thirst = 5.0
	assert_eq(HandOver.receiver(me, session), papo, "a friend on their feet takes it")
	session._keep_body(PAPO, 90.0)
	assert_false(papo.meters.downed, "their own meters know nothing of it")
	assert_null(HandOver.receiver(me, session), "nobody is there to take it")
	assert_eq(session.give_for(YUNI, 0, PAPO), HandOver.Reason.NO_RECEIVER)
	papo.global_position = me.global_position + Vector2(3.0 * TILE, 0.0)
	assert_null(Toss.target(me, 0, session, Vector2.RIGHT, TossTuning.standard()), "nor to catch it")
	assert_eq(session.toss_for(YUNI, 0, PAPO), HandOver.Reason.NO_RECEIVER)
	assert_eq(me.inventory.count_id(&"coco"), 1)
	assert_eq(papo.inventory.count_id(&"coco"), 0)
	var drink: ItemUseData = (GameState.content.get_entry(&"items", &"rain_cup") as ItemData).uses[0]
	me.meters.thirst = 100.0
	assert_null(HandOver.needier(me, drink, session, PartyTuning.standard()), "and nobody is told that they need it more")


func test_a_release_to_the_secret_cay_brings_a_dead_friend_back_and_a_restart_does_not() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, 3)
	var papo := _friend(shell.session)
	papo.meters._die(DeathCause.THIRST)
	assert_true(papo.meters.dead)
	_body(shell).inventory.add(secret.map_item_id, 1)
	_body(shell).inventory.add(secret.compass_item_id, 1)
	assert_eq(shell.travel.next_id(), CAY)
	shell.travel.release()
	await wait_process_frames(2)
	assert_eq(shell.travel.history.current_id(), CAY)
	assert_eq(shell.travel.history.current_index(), 3, "it keeps the number of the island before")
	assert_false(shell.session.body(PAPO).meters.dead, "it is the next island all the same")
	assert_almost_eq(shell.session.body(PAPO).meters.health, PartyTuning.standard().return_health, 0.01)


# --- at sea ------------------------------------------------------------------------------------------

func test_solo_tight_ropes_take_their_share_of_what_floats_against_the_raft() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [CrossingBeat.create(20.0, K.DEBRIS, 0)] as Array[RefCounted])
	crossing.ropes.pulled.fill(1.0)
	var beat := crossing.plan.events[0] as CrossingBeat
	crossing.hole_vessel(beat)
	var share: float = 1.0 - 4.0 * crossing.ropes.tuning.hold_share
	assert_almost_eq(crossing.integrity.value, 100.0 - crossing.tuning.debris_hit * share, 0.01, "four ropes, four shares")
	assert_eq(crossing.ropes.tight_count(), 0, "and they are slack again")
	assert_eq(crossing.ropes.held, 1, "the row says that they held")
	assert_eq(crossing.leaks.list.size(), 1, "the hole is there all the same")


func _papo_aboard(shell: GameShell) -> CompanionKeeper.Member:
	var keeper := CompanionKeeper.of(shell.session)
	keeper.call(&"_join", &"papo", _body(shell).global_position + Vector2(TILE, 0.0))
	keeper.set_physics_process(false)
	var member: CompanionKeeper.Member = keeper.members[&"papo"]
	member.where = CompanionKeeper.Where.ABOARD
	member.riders = [YUNI] as Array[int]
	return member


func test_solo_papo_begins_anew_with_every_leak() -> void:
	var shell := rig.shell()
	await wait_process_frames(2)
	var wait_s: float = _papo_aboard(shell).npc.companion.plugs_leak_s
	var crossing := CrossingRig.launch_on(shell.session, &"raft", [YUNI] as Array[int], 100.0, 60.0)
	crossing.leaks.open(0, true, crossing.tuning.max_leaks)
	CrossingRig.run(crossing, wait_s - 1.0)
	assert_eq(crossing.leaks.list.size(), 1, "he is at it")
	crossing.leaks.plug(crossing.leaks.list[0]["id"])
	CrossingRig.run(crossing, 5.0)
	crossing.leaks.open(0, true, crossing.tuning.max_leaks)
	CrossingRig.run(crossing, 2.0)
	assert_eq(crossing.leaks.list.size(), 1, "the next one is not half done")
	CrossingRig.run(crossing, wait_s - 1.5)
	assert_eq(crossing.leaks.list.size(), 0, "and takes him his whole time")
	# Two at once, and the player plugs the one he was at: he begins with the other.
	crossing.leaks.open(0, true, crossing.tuning.max_leaks)
	crossing.leaks.open(0, true, crossing.tuning.max_leaks)
	CrossingRig.run(crossing, wait_s - 1.0)
	assert_eq(crossing.leaks.list.size(), 2)
	crossing.leaks.plug(crossing.leaks.list[0]["id"])
	CrossingRig.run(crossing, 2.0)
	assert_eq(crossing.leaks.list.size(), 1, "the second is not half done either")
	CrossingRig.run(crossing, wait_s - 1.5)
	assert_eq(crossing.leaks.list.size(), 0)


func test_solo_papo_beaches_the_raft_that_came_in_tow_with_less_harm() -> void:
	var shell := rig.shell()
	shell.session.travel_to("sandbar", 1, "", {YUNI: {"health": 100.0, "energy": 100.0}}, 90.0)
	await wait_process_frames(2)
	assert_not_null(RaftTow.raft_of(shell.session), "a finished raft on the beach")
	var member := _papo_aboard(shell)
	var boat := CrossingResult.new()
	boat.route_id = TOWING
	boat.integrity = 80.0
	boat.launched = 80.0
	boat.maximum = 100.0
	boat.riders = {YUNI: {"health": 100.0, "energy": 100.0, "aboard": true, "dead": false}}
	shell.travel._results = [boat] as Array[CrossingResult]
	assert_true(RaftTow.brings(boat))
	shell.travel._tow_raft()
	assert_almost_eq(shell.travel.arrival_integrity(), 90.0 - 30.0 * member.npc.companion.landing_wear_factor, 0.001, "he sat in the boat that brought it")
	member.where = CompanionKeeper.Where.ISLAND
	assert_almost_eq(shell.travel.arrival_integrity(), 60.0, 0.001, "without him, the landing's whole wear")


# --- things in the bag --------------------------------------------------------------------------------

func test_solo_the_charger_finds_no_sun_under_a_norte() -> void:
	var shell := rig.shell()
	var me := _body(shell)
	PeopleRig.hold(me, &"cargador_solar")
	me.climate.phase = DataEnums.DayPhase.DAY
	me.climate.weather_id = &"calm"
	me.meters.morale = 50.0
	var level: int = NorteTuning.standard().cloud_from_level
	shell.session.sky.norte = level
	assert_eq(ItemUser.check(me, me.held_slot, 0), ItemUser.Reason.CONDITION, "the sky is grey, though the weather is calm")
	assert_eq(shell.hud.strip.refusal_line(ItemUser.Reason.CONDITION, me.held_slot, 0), HudText.load_default().refusal(&"need_sun", "es"))
	assert_false(ItemUser.use(me, me.held_slot, 0))
	assert_eq(me.meters.morale, 50.0)
	shell.session.sky.norte = level - 1
	assert_true(ItemUser.use(me, me.held_slot, 0), "a day before, it still charges")
	assert_eq(me.meters.morale, 56.0)


func test_grapefruit_is_fruit_to_the_pot() -> void:
	var pot := CalderoTable.standard()
	var items: Callable = func(id: StringName) -> ItemData: return GameState.content.get_entry(&"items", id) as ItemData
	for mix: Array in [[&"toronja", &"toronja"], [&"toronja", &"coco"], [&"mango", &"toronja"]]:
		var ids: Array[StringName] = []
		ids.assign(mix)
		assert_eq(pot.dish_for(ids, false, items), &"compota", "%s" % [mix])
	assert_eq(pot.dish_for([&"toronja", &"fish_raw"] as Array[StringName], false, items), pot.bad_dish_id, "and no more a friend of the fish than the rest")


func test_solo_a_capture_makes_no_second_map() -> void:
	var run_seed: int = 0
	for each: int in range(1, 2000):
		if SecretRun.piece_at(each, 3, secret) == secret.map_item_id:
			run_seed = each
			break
	assert_gt(run_seed, 0)
	var shell := rig.shell(run_seed)
	await rig.go_to(shell, 3)
	assert_eq(_lying(shell.session, secret.map_item_id).size(), 1, "the map lies on this island")
	await rig.go_to(shell, 4)
	shell.travel.restart()
	await wait_process_frames(2)
	assert_eq(shell.travel.history.current_index(), 3)
	var lying := _lying(shell.session, secret.map_item_id)
	assert_eq(lying.size(), 1, "nobody had found it: it lies there still")
	lying[0].interactable.interacted.emit(_body(shell))
	assert_eq(_body(shell).inventory.count_id(secret.map_item_id), 1)
	await rig.go_to(shell, 4)
	shell.travel.restart()
	await wait_process_frames(2)
	assert_eq(_lying(shell.session, secret.map_item_id).size(), 0, "and now there is only theirs")
	assert_eq(_body(shell).inventory.count_id(secret.map_item_id), 1)


# --- the body -----------------------------------------------------------------------------------------

func test_solo_the_familys_bed_minds_the_manias_thirst_and_hunger_too() -> void:
	var shell := rig.shell()
	var me := _body(shell)
	for case: Array in [[&"mecanico", M.THIRST], [&"maestro", M.HUNGER]]:
		me.background_id = case[0]
		var meter: DataEnums.Meter = case[1]
		assert_gt(me.crafter.oficio.wear_per_s().get(meter, 0.0), 0.0, "%s's manía wears it" % case[0])
		me.rest_state = PlayerBody.REST_BED
		var before: float = me.meters.value(meter)
		me.crafter.oficio.tick(600.0)
		assert_eq(me.meters.value(meter), before, "the house sees to it")
		assert_eq(me.crafter.oficio.wear_per_s().get(meter, 0.0), 0.0, "and the forecast of the night says so")
		me.rest_state = 0
		me.crafter.oficio.tick(60.0)
		assert_lt(me.meters.value(meter), before, "up again, it is theirs again")


# --- animals and guards -------------------------------------------------------------------------------

func test_solo_a_crab_calls_its_pack_once_and_who_was_called_calls_nobody() -> void:
	var beach := CreatureRig.make(self)
	var body := beach.player(Vector2i(3, 15))
	body.meters.health = 100.0
	var crabs: Array[Creature] = [beach.creature(&"land_crab", Vector2i(3, 14))]
	for cell: Vector2i in [Vector2i(1, 12), Vector2i(4, 11), Vector2i(1, 11), Vector2i(2, 10), Vector2i(5, 11)]:
		crabs.append(beach.creature(&"land_crab", cell))
	var most: int = 0
	for step: int in 40:
		beach.run(CreatureRig.STEP_S)
		most = maxi(most, crabs.filter(func(crab: Creature) -> bool: return crab.brain.chase_target == body).size())
	assert_lt(body.meters.health, 95.0, "pinched more than once")
	assert_eq(most, 1 + crabs[0].data.pack_call_max, "the one that pinched and the two that it called")


func test_solo_a_crab_that_had_enough_leaves_its_place_in_the_call() -> void:
	var beach := CreatureRig.make(self)
	var body := beach.player(Vector2i(3, 15))
	var still := (GameState.content.get_entry(&"creatures", &"land_crab") as CreatureData).duplicate() as CreatureData
	still.speed_tiles_s = 0.0
	beach.creature(&"land_crab", Vector2i(3, 14), still)
	for cell: Vector2i in [Vector2i(3, 12), Vector2i(4, 12)]:
		(beach.creature(&"land_crab", cell, still).brain as NightThief).bites = beach.world.threat.thief_bites
	var fresh := beach.creature(&"land_crab", Vector2i(3, 11), still)
	beach.run(1.1)
	assert_eq(fresh.brain.chase_target, body, "the call goes past the two that want no more of them")


func test_solo_a_crab_that_had_enough_still_calls_its_kind_when_struck() -> void:
	var beach := CreatureRig.make(self)
	var body := beach.player(Vector2i(3, 15))
	var struck := beach.creature(&"land_crab", Vector2i(3, 13))
	(struck.brain as NightThief).bites = beach.world.threat.thief_bites
	var mate := beach.creature(&"land_crab", Vector2i(4, 13))
	struck.brain.on_struck(struck, beach.world, body)
	assert_eq(mate.brain.chase_target, body)


func test_the_guards_own_words_say_how_long_he_has_to_hold() -> void:
	var soldier := GameState.content.get_entry(&"creatures", &"shore_soldier") as CreatureData
	var touch_s: float = (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol.capture_touch_s
	assert_eq(touch_s, 1.0)
	assert_true(soldier.description_es.contains("un segundo"), soldier.description_es)
	assert_true(soldier.description_en.contains("one second"), soldier.description_en)


# --- the secret cay -----------------------------------------------------------------------------------

func test_the_cays_raft_asks_a_party_for_no_more_than_the_cay_holds() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, 3)
	_friend(shell.session)
	shell.travel.travel(CAY)
	await wait_process_frames(2)
	assert_true(shell.island.layout.off_graph)
	var site := shell.session.get_node(NodePath(SandbarIsland.RAFT_SITE_NAME)) as BuildSite
	assert_eq(site.party, 1, "two are there, and it is the raft of one")
	var asks: Dictionary[StringName, int] = site.recipe.inputs
	assert_eq(asks, (GameState.content.get_entry(&"recipes", &"raft") as RecipeData).inputs)
	for id: StringName in asks:
		var there: int = 0
		for item: WorldItem in _lying(shell.session, id):
			there += item.count
		assert_gte(there, asks[id], "%s: all of it lies on the cay" % id)
	# With all of it at the raft, a friend who goes takes nothing that it lacks: the sea lays nothing again.
	for id: StringName in asks:
		site.deposited[id] = asks[id]
		for item: WorldItem in _lying(shell.session, id):
			item.free()
	shell.island._bring_back("Papo", {&"driftwood": 2, &"rope": 1} as Dictionary[StringName, int])
	for id: StringName in asks:
		assert_eq(_lying(shell.session, id).size(), 0, "%s" % id)


# The note says that the pole stands on the next island: with the needle followed that is the cay, where none does.
func test_solo_no_bottle_on_the_way_to_the_cay() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, 3)
	var tuning: SecretTuning = SecretTuning.standard()
	var body := shell.session.body(1)
	assert_true(shell.travel.sand_ahead(), "the journey's own next island has sand")
	body.inventory.add(tuning.map_item_id)
	body.inventory.add(tuning.compass_item_id)
	assert_eq(shell.travel.next_id(), CAY, "the needle is followed")
	assert_false(shell.travel.sand_ahead())
	shell.travel.needle_declined[shell.travel.history.current_index()] = true
	assert_true(shell.travel.sand_ahead(), "turned away from it")


func test_solo_the_bottles_wreck_waits_for_the_island_after_the_cay() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, 3)
	var keeper := BotellaKeeper.of(shell.session)
	keeper.owed = true
	shell.travel.travel(CAY)
	await wait_process_frames(3)
	assert_eq(shell.travel.history.current_id(), CAY)
	assert_true(keeper.owed, "nobody was lost here")
	assert_null(keeper.marker())
	shell.travel.travel(shell.travel.next_id())
	await wait_process_frames(3)
	assert_false(keeper.owed, "and there it is, on the next")
	assert_not_null(keeper.marker())
