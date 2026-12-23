extends GutTest
## con-algo-en-la-mano with exactly 1 player, offline, on the coast cay (npcs-dialogue "A camp answers at any
## of its people"): whoever of a camp the lone player walks up to, the button is the talk, over that one, and
## the talk, its trade and its panel go on from there; not at the empty place of one who is off gathering.

const CAMP: StringName = &"otros_balseros"
const PIECE: StringName = &"balseros_camp"
const TILE: float = 16.0
const STEP_S: float = 0.1

var rig: PeopleRig
var shell: GameShell
var body: PlayerBody
var keeper: NpcKeeper
var lead: NpcBody


func before_each() -> void:
	rig = PeopleRig.new(self, "test_cualquiera_contesta_solo")
	rig.before()


func after_each() -> void:
	SetPieceSites.hold_off()
	rig.after()


func _land() -> void:
	SetPieceSites.pin(PIECE, true)
	shell = rig.shell()
	body = shell.session.body(1)
	keeper = NpcKeeper.of(shell.session)
	keeper.balseros.set_physics_process(false)
	await rig.go_to(shell, 2)
	body.set_physics_process(false)
	WeatherManager.sky.start_at(120.0)
	WeatherManager.stop()
	lead = keeper.body_of(CAMP)


func _mates() -> Array[BalseroMate]:
	var found: Array[BalseroMate] = []
	for at: int in keeper.balseros.camp_of(CAMP).looks.size():
		found.append(keeper.balseros.mate_of(CAMP, at))
	return found


func _picked(at: Vector2) -> Interactable:
	var near: Array[Interactable] = []
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		if shell.is_ancestor_of(node) and not node.is_queued_for_deletion():
			near.append(node as Interactable)
	return InteractionPicker.pick(at, near, body)


# The far side of `mate` from the one who talks: at arm's length of the mate alone.
func _beyond(mate: BalseroMate) -> Vector2:
	return mate.global_position + lead.global_position.direction_to(mate.global_position) * 12.0


func test_solo_any_of_them_talks() -> void:
	await _land()
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_gt(_mates().size(), 0)
	for mate: BalseroMate in _mates():
		for step: Vector2 in [Vector2.ZERO, Vector2.UP, Vector2.DOWN]:
			var at: Vector2 = mate.global_position + step * TILE * 0.75
			body.global_position = at
			assert_same(_picked(at), lead.interactable, "%s, %s of them" % [mate.name, step])
			assert_eq(lead.interactable.spot_for(at), mate.global_position, "and it is over that one")
	assert_eq(lead.interactable.spot_for(lead.global_position), lead.global_position, "at the one who talks, over them")


func test_solo_the_talk_and_the_trade_go_on_from_there() -> void:
	await _land()
	for mate: BalseroMate in _mates():
		body.global_position = _beyond(mate)
		lead.interactable.use(body)
		assert_true(keeper.panel.is_open(), "%s: they talk" % mate.name)
		keeper.panel._process(STEP_S)
		assert_true(keeper.panel.is_open(), "and go on talking: %.0f px from the one who does" % body.global_position.distance_to(lead.global_position))
		keeper.panel.close()
		PeopleRig.empty_hands(body)
		PeopleRig.hold(body, &"rope", 1)
		keeper.trade.advance(10.0)
		assert_ne(keeper.trade._decide(1, CAMP, 0, &"rope"), TradeRules.Answer.NOT_NOW, "and swap")


func test_solo_what_does_not_fit_lies_by_the_one_they_swap_with() -> void:
	await _land()
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	var far: BalseroMate = _mates()[-1]
	body.global_position = _beyond(far)
	lead.interactable.use(body)
	keeper.panel.close()
	PeopleRig.empty_hands(body)
	PeopleRig.hold(body, &"rope", 10)
	body.inventory.tuning = body.inventory.tuning.duplicate()
	body.inventory.tuning.weight_limit = 1.0
	keeper.trade.advance(10.0)
	assert_eq(keeper.trade._decide(1, CAMP, 0, &"rope"), TradeRules.Answer.OK)
	assert_eq(body.inventory.count_id(&"inner_tube"), 0, "no room for it")
	var lying: Array[WorldItem] = []
	for node: Node in shell.session.find_children("*", "WorldItem", true, false):
		var item := node as WorldItem
		if item.item_id == &"inner_tube" and item.global_position.distance_to(far.global_position) < TILE:
			lying.append(item)
	assert_eq(lying.size(), 1, "it is at the feet of the one they swapped with")


# Talking holds the button only for the greeting: while it does, the hands and the eyes are on that one.
func test_solo_the_player_faces_the_one_they_talk_to() -> void:
	await _land()
	for mate: BalseroMate in _mates():
		body.global_position = _beyond(mate)
		body.interaction_hold.target = lead.interactable
		body.interaction_hold.completed = false
		body.interaction_hold.progress_s = 0.1
		lead.interactable.hold_time_s = 1.0
		assert_eq(BodyTask.of(body).at, mate.global_position, "%s" % mate.name)
		assert_eq(WorkShown.to_net(body.interaction_hold, body)[1], mate.global_position, "and on everyone's screen")


func test_solo_nobody_walks_off_from_who_talks_to_them() -> void:
	await _land()
	var camp := keeper.balseros.camp_of(CAMP)
	var mate: BalseroMate = _mates()[0]
	body.global_position = _beyond(mate)
	camp.wait_s = 0.0
	for step: int in 20:
		keeper.balseros.step(STEP_S)
	assert_null(camp.trip, "somebody is beside them")
	body.global_position = lead.global_position + Vector2(-2000.0, -2000.0)
	keeper.balseros.step(STEP_S)
	assert_not_null(camp.trip, "and off they go once alone")
	assert_true(mate.is_walking())
	for step: int in 10:
		mate.step(STEP_S)
	var way: PackedVector2Array = mate.way_left()
	assert_eq(way[0], mate.position, "what is left of it, from where they are")
	assert_eq(way[-1] + lead.position, camp.trip.path[-1])


func test_solo_the_next_one_goes_while_a_player_is_beside_the_first() -> void:
	await _land()
	var data := keeper.balseros.balseros_of(CAMP)
	var camp := BalserosKeeper.Camp.new()
	var here: Vector2 = body.position
	var away: Vector2 = here + Vector2(500.0, 0.0)
	camp.looks = [&"a", &"b"]
	camp.spots = [away, away]
	assert_eq(keeper.balseros._next_out(camp, data), 0, "one after another")
	camp.taken[&"coco"] = 1
	assert_eq(keeper.balseros._next_out(camp, data), 1)
	camp.spots = [away, here]
	assert_eq(keeper.balseros._next_out(camp, data), 0, "the second one is talking: the first goes again")
	camp.spots = [here, here]
	assert_eq(keeper.balseros._next_out(camp, data), BalserosKeeper.NOBODY)


func test_solo_nobody_talks_where_nobody_stands() -> void:
	await _land()
	var checked: int = 0
	for mate: BalseroMate in _mates():
		var place: Vector2 = _beyond(mate)
		var far: bool = place.distance_to(lead.global_position) > InteractionPicker.REACH_PX
		if not far:
			continue
		checked += 1
		mate.position += Vector2(200.0, 0.0)
		assert_gt(lead.interactable.distance_from(place), InteractionPicker.REACH_PX, "off gathering: nobody there")
		assert_gt(lead.interactable.distance_from(mate.global_position), InteractionPicker.REACH_PX, "nor where they went")
		mate.position -= Vector2(200.0, 0.0)
		assert_lt(lead.interactable.distance_from(place), InteractionPicker.REACH_PX, "back again")
	assert_gt(checked, 0, "one of them stands out of the reach of who talks")


func test_solo_who_stands_alone_answers_from_their_own_spot() -> void:
	await _land()
	var others: int = 0
	for node: Node in get_tree().get_nodes_in_group(NpcBody.GROUP):
		var npc := node as NpcBody
		if npc == null or not shell.is_ancestor_of(npc) or npc.find_children("*", "BalseroMate", false, false).size() > 0:
			continue
		others += 1
		var from: Vector2 = npc.global_position + Vector2(13.0, 5.0)
		assert_almost_eq(npc.interactable.distance_from(from), from.distance_to(npc.global_position), 0.001, "%s" % npc.name)
	assert_gt(others, 0)
