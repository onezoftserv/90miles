extends GutTest
## bota-algo (crafting-inventory "Setting a stack down", crossing "What the sea takes") with exactly 1 player,
## offline, unless a test says two riders: the bag filled up on the island, a coconut drifted by and nothing told
## its rider why their hands stayed shut, nor could they make room at sea. The give button now throws the stack in
## hand over the side, where it floats as what falls in does, and the prompt says there is no room.

const K := CrossingBeat.Kind
const R := SetDown.Reason
const HOST: int = CoopSession.HOST_ID

var words: HudText = HudText.load_default()
var tuning: CrossingTuning = CrossingTuning.standard()
var rig: PeopleRig


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	NetManager.start_solo()


func after_each() -> void:
	Input.action_release(InventoryStrip.GIVE_ACTION)
	WeatherManager.stop()
	if rig != null:
		rig.after()
		rig = null
	NetManager.leave()


# Every slot taken: a machete in each, and `id` in the first, in hand.
func _fill(body: PlayerBody, id: StringName, count: int, uses: int = -1) -> void:
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
		slot.item_id = &"machete"
		slot.count = 1
		slot.uses_left = 5
	body.inventory.slots[0].item_id = id
	body.inventory.slots[0].count = count
	body.inventory.slots[0].uses_left = uses
	body.held_slot = 0


# A raft that meets one drifting `piece` at 3 s, with its first rider at the rail beside it.
func _beside(piece: StringName, players: int = 1, lane: int = 0) -> Crossing:
	var beats: Array[RefCounted] = [CrossingBeat.create(3.0, K.FLOTSAM, lane, tuning.flotsam_items.find(piece))]
	var crossing := CrossingRig.make(self, &"raft", players, 100.0, 60.0, beats)
	var deck := crossing.deck_rect()
	crossing.body_of(1).global_position = Vector2(deck.get_center().x, deck.position.y + 2.0)
	CrossingRig.run(crossing, 2.6)
	return crossing


func _grab_point(crossing: Crossing) -> RescuePoint:
	for node: Node in crossing.get_children():
		if node is RescuePoint and (node as RescuePoint).kind == RescuePoint.Kind.GRAB:
			return node as RescuePoint
	return null


# The HUD of the first rider of `crossing`, bound as the shell binds it, with everybody aboard counted as gone
# from the island.
func _hud(crossing: Crossing) -> RunHud:
	var session := crossing.session()
	if session.get_node_or_null(^"Routes") == null:
		var routes := IslandRoutes.new()
		routes.name = "Routes"
		for peer: int in crossing.peers():
			routes.departed[peer] = &"raft"
		session.add_child(routes)
	var hud := (load("res://scenes/ui/run_hud.tscn") as PackedScene).instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, HOST, true)
	return hud


# What the interact prompt says now, one line for each row.
func _prompt(hud: RunHud) -> String:
	hud.prompt.tick(0.0)
	return " ".join(hud.prompt.lines())


func _adrift_point(crossing: Crossing) -> AdriftPoint:
	for node: Node in crossing.get_children():
		if node is AdriftPoint and not node.is_queued_for_deletion():
			return node as AdriftPoint
	return null


func test_solo_the_prompt_says_there_is_no_room_for_what_drifts_by() -> void:
	var crossing := _beside(&"coco")
	var body := crossing.body_of(1)
	var hud := _hud(crossing)
	assert_string_contains(_prompt(hud), "Coco")
	assert_same(hud.prompt.target, _grab_point(crossing))
	assert_false(_prompt(hud).contains("No te cabe") or _prompt(hud).contains("no te cabe"), "with room it says nothing new")
	_fill(body, &"rope", 1)
	assert_string_contains(_prompt(hud), "Coco: no te cabe. Suelta algo con [G].")
	assert_true(hud.prompt.target is RescuePoint and hud.prompt.target != _grab_point(crossing), "the press is for a job aboard, not for nothing")
	crossing.session().set_down_for(HOST, 0)
	assert_same(_pick(hud), _grab_point(crossing), "with room it has the press again")


# The row is there while the coconut is, also under a paddle held for seconds, and goes with it.
func test_solo_paddling_reads_it_while_the_coconut_is_in_reach() -> void:
	var crossing := _beside(&"coco", 1, 1)
	var body := crossing.body_of(1)
	body.global_position = crossing.deck_center() + Vector2(25.0, 0.0)
	_fill(body, &"rope", 1)
	var hud := _hud(crossing)
	_prompt(hud)
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	assert_string_contains(_prompt(hud), "Coco: no te cabe. Suelta algo con [G].")
	assert_eq((hud.prompt.target as RescuePoint).kind, RescuePoint.Kind.PADDLE)
	CrossingRig.run(crossing, 1.4)
	assert_true(_grab_point(crossing).enabled, "still on the sea")
	assert_false(_prompt(hud).contains("Coco"), "and out of reach: nothing to make room for")
	assert_eq((hud.prompt.target as RescuePoint).kind, RescuePoint.Kind.PADDLE, "the paddle's own words stay")


func test_solo_reads_too_what_weighs_too_much() -> void:
	var crossing := _beside(&"coco")
	var body := crossing.body_of(1)
	var hud := _hud(crossing)
	body.inventory.tuning = body.inventory.tuning.duplicate()
	body.inventory.tuning.weight_limit = body.inventory.weight() + 0.1
	assert_string_contains(_prompt(hud), "Coco: pesa mucho. Suelta algo con [G].")


# Ashore a thing with no room gives the press up without a word, as before (crafting-inventory "A full bag says
# so"): the row is the sea's.
func test_solo_ashore_the_row_does_not_show() -> void:
	var session := CrossingRig.make_session(self, 1)
	var body := session.body(HOST)
	_fill(body, &"driftwood", 2)
	var spot := Interactable.new()
	spot.prompt_id = &"grab"
	spot.priority = -1
	var palm := (load("res://scenes/levels/palm.tscn") as PackedScene).instantiate() as Palm
	for node: Node2D in [spot, palm]:
		session.add_child(node)
		node.global_position = body.global_position + Vector2(4.0, 0.0)
	var hud := (load("res://scenes/ui/run_hud.tscn") as PackedScene).instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, HOST, true)
	palm.coconuts = 2
	assert_eq(palm.interactable.bag_item(body), &"coco")
	assert_same(_pick(hud), spot, "the palm has no room to give its coconut")
	assert_false(_prompt(hud).contains("cabe"), _prompt(hud))


func test_what_goes_in_no_bag_says_nothing_of_room() -> void:
	for piece: StringName in [CrossingTuning.PLANK_ID, BottleTuning.PIECE_ID, &"naufrago"]:
		var crossing := _beside(piece)
		_fill(crossing.body_of(1), &"rope", 1)
		assert_eq(_grab_point(crossing).bag_item(crossing.body_of(1)), &"", "%s goes in no bag" % piece)
		assert_false(_prompt(_hud(crossing)).contains("cabe"), "%s" % piece)


func _pick(hud: RunHud) -> Interactable:
	hud.prompt.tick(0.0)
	return hud.prompt.target


func test_solo_throws_a_stack_over_and_takes_what_drifts_by() -> void:
	var crossing := _beside(&"coco")
	var session := crossing.session()
	var body := crossing.body_of(1)
	_fill(body, &"nails", 3)
	assert_null(session.set_down_for(HOST, 0), "nothing lies on a deck")
	assert_true(session.pickups.get_children().is_empty())
	assert_eq(body.inventory.count_id(&"nails"), 0)
	assert_eq(crossing.overboard.adrift.size(), 1)
	assert_eq(crossing.overboard.adrift[0]["count"], 3, "the whole stack")
	assert_eq(crossing.overboard.line_for(crossing, 1, "es"), "", "they did it themselves: nobody fell in")
	assert_true(crossing.take_flotsam(_grab_point(crossing).target_id, 1), "and the coconut fits")
	assert_eq(body.inventory.count_id(&"coco"), 1)


func test_solo_the_press_is_for_the_coconut_and_not_for_the_rope_just_thrown() -> void:
	var crossing := _beside(&"coco")
	var body := _at_the_stern(crossing, 1, &"rope")
	# On down the deck's side: it goes by the stern, where the rope floats.
	CrossingRig.run(crossing, 0.8)
	crossing.session().set_down_for(HOST, 0)
	CrossingRig.run(crossing, 0.1)
	var hud := _hud(crossing)
	assert_lte(_adrift_point(crossing).distance_from(body.global_position), InteractionPicker.REACH_PX)
	assert_lte(_grab_point(crossing).distance_from(body.global_position), InteractionPicker.REACH_PX)
	assert_same(_pick(hud), _grab_point(crossing))
	CrossingRig.hold(crossing, body, tuning.grab_hold_s + 0.1)
	CrossingRig.release(crossing, body)
	assert_eq(body.inventory.count_id(&"coco"), 1)
	assert_eq(body.inventory.count_id(&"rope"), 0)


func test_solo_an_unknown_plant_keeps_its_look_on_the_water() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	var body := _at_the_stern(crossing, 1, &"noni")
	var plant := body.inventory.item_for(&"noni")
	assert_ne(PlantLooks.shown_name(plant, body, "es"), plant.get_display_name("es"), "nobody knows it yet")
	crossing.session().set_down_for(HOST, 0)
	CrossingRig.run(crossing, 0.1)
	assert_eq(_adrift_point(crossing).prompt_target(body, "es"), PlantLooks.shown_name(plant, body, "es"))


# At the stern rail, in the lane of the deck's middle, and `id` in hand.
func _at_the_stern(crossing: Crossing, peer: int, id: StringName, uses: int = -1) -> PlayerBody:
	var body := crossing.body_of(peer)
	var deck := crossing.deck_rect()
	body.global_position = Vector2(deck.get_center().x, deck.end.y - 1.0)
	_fill(body, id, 1, uses)
	return body


func test_solo_changes_their_mind_in_time() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	var over: OverboardTuning = crossing.overboard.tuning
	var body := _at_the_stern(crossing, 1, &"pliers", 4)
	crossing.session().set_down_for(HOST, 0)
	CrossingRig.run(crossing, 2.0)
	assert_same(_pick(_hud(crossing)), _adrift_point(crossing), "before the lashing and the paddles, always in reach")
	CrossingRig.hold(crossing, body, over.grab_hold_s + 0.2)
	CrossingRig.release(crossing, body)
	assert_eq(body.inventory.slots[0].item_id, &"pliers")
	assert_eq(body.inventory.slots[0].uses_left, 4, "as it was")
	assert_true(crossing.overboard.adrift.is_empty())
	assert_eq(crossing.rider_state(1), Crossing.Rider.ABOARD, "the press tied nobody down")


func test_solo_lets_the_sea_keep_it() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	var body := _at_the_stern(crossing, 1, &"pliers", 4)
	crossing.session().set_down_for(HOST, 0)
	CrossingRig.run(crossing, crossing.overboard.tuning.float_s + 0.1)
	assert_true(crossing.overboard.adrift.is_empty(), "sunk")
	assert_eq(body.inventory.count_id(&"pliers"), 0)


func test_what_was_thrown_gives_way_to_what_the_sea_brings() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	var over: OverboardTuning = crossing.overboard.tuning
	assert_lt(over.thrown_priority, tuning.grab_priority, "the coconut the room was made for")
	assert_gt(over.thrown_priority, 0, "over the lashing and the paddles")
	var body := _at_the_stern(crossing, 1, &"rope")
	crossing.session().set_down_for(HOST, 0)
	CrossingRig.run(crossing, 0.1)
	var point := _adrift_point(crossing)
	assert_true(point.usable_by(body))
	crossing.leaks.list.append({"id": 9, "x": 0.0, "y": 0.75})
	assert_false(point.usable_by(body), "a leak in reach goes first")
	crossing.leaks.list.clear()
	crossing.troll.state = CrossingTroll.State.BITE
	assert_true(point.usable_by(body), "no line in the bag: the fish is not theirs to take")
	body.inventory.slots[1].item_id = &"fishing_line"
	CrossingRig.run(crossing, 0.1)
	assert_true(crossing.troll.fish_in_reach(body))
	assert_false(point.usable_by(body), "nor does it take the press from a fish on the line")
	crossing.troll.state = CrossingTroll.State.OUT
	assert_true(point.usable_by(body))
	_fill(body, &"pliers", 1)
	assert_false(point.usable_by(body), "and full again, it says nothing of what they threw themselves")
	# Every peer: a client reads it from the play state, and one that fell in still comes first.
	var other := CrossingOverboard.new()
	other.read(crossing.play_state()["adrift"], crossing)
	assert_true(other.adrift[0]["thrown"])
	crossing.throw_in(1)
	other.read(crossing.play_state()["adrift"], crossing)
	assert_eq(other.adrift.map(func(entry: Dictionary) -> bool: return entry["thrown"]), [true, false])


func test_what_never_leaves_the_hand_and_who_has_no_deck() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	var body := crossing.body_of(1)
	_fill(body, &"knife", 1)
	assert_eq(SetDown.check(body, 0, true), R.AT_SEA, "the knife stays, as when they fall in")
	assert_eq(SetDown.check(body, 1, true), R.OK)
	body.inventory.slots[1].worn = true
	assert_eq(SetDown.check(body, 1, true), R.WORN)
	crossing.tie(1)
	assert_eq(SetDown.check(body, 2, true), R.AT_SEA, "tied down, both hands hold on")
	crossing.untie(1)
	assert_eq(SetDown.check(body, 2, true), R.OK)
	crossing.throw_in(1)
	assert_eq(SetDown.check(body, 2, true), R.AT_SEA, "in the water both hands swim")


# Through the real shell: the raft launched from the coast, the strip's own row and the button held.
func test_solo_holds_the_button_on_the_raft() -> void:
	rig = PeopleRig.new(self, "test_bota_algo_solo")
	rig.before()
	var shell: GameShell = rig.shell()
	await rig.go_to(shell, 2)
	shell.island.with_creatures = false
	var body := shell.session.body(HOST)
	var site := shell.session.get_node("RaftSite") as BuildSite
	body.global_position = site.global_position
	for id: StringName in site.recipe.inputs:
		body.inventory.add(id, site.recipe.inputs[id])
	site.deposit(body)
	site.work(1.0)
	assert_true(shell.session.start_route_for(HOST, &"raft"), "the raft launches")
	var crossing := shell.crossings[0] as Crossing
	_fill(body, &"nails", 2)
	var strip := shell.hud.strip
	strip.refresh()
	assert_true(strip.at_sea())
	assert_string_ends_with(strip.item_line.text, "[G] Al agua")
	Input.action_press(InventoryStrip.GIVE_ACTION)
	await wait_seconds(0.8)
	Input.action_release(InventoryStrip.GIVE_ACTION)
	assert_eq(body.inventory.count_id(&"nails"), 0)
	assert_eq(crossing.overboard.adrift.size(), 1, "one press, one stack")


func test_two_riders_a_mate_beside_them_is_no_bar() -> void:
	var crossing := CrossingRig.make(self, &"raft", 2, 100.0, 60.0)
	var one := _at_the_stern(crossing, 1, &"rope")
	var mate := crossing.body_of(2)
	mate.global_position = one.global_position + Vector2(-4.0, 0.0)
	var hud := _hud(crossing)
	assert_same(hud.strip.give_receiver(), mate, "in reach, and nothing is given at sea")
	hud.strip.refresh()
	assert_string_ends_with(hud.strip.item_line.text, "[G] Al agua")
	watch_signals(hud.strip)
	Input.action_press(InventoryStrip.GIVE_ACTION)
	await wait_seconds(0.8)
	Input.action_release(InventoryStrip.GIVE_ACTION)
	assert_signal_emit_count(hud.strip, "set_down_sent", 1)
	assert_signal_emit_count(hud.strip, "give_sent", 0)
	assert_eq(one.inventory.count_id(&"rope"), 0)
	assert_eq(crossing.overboard.adrift.size(), 1)


func test_two_riders_the_mate_fishes_it_out() -> void:
	var crossing := CrossingRig.make(self, &"raft", 2, 100.0, 60.0)
	_at_the_stern(crossing, 1, &"rope")
	var mate := _at_the_stern(crossing, 2, &"nails")
	mate.inventory.slots[1].clear()
	assert_null(crossing.session().set_down_for(1, 0))
	CrossingRig.run(crossing, 1.5)
	CrossingRig.hold(crossing, mate, crossing.overboard.tuning.grab_hold_s + 0.2)
	CrossingRig.release(crossing, mate)
	assert_eq(mate.inventory.count_id(&"rope"), 1)
