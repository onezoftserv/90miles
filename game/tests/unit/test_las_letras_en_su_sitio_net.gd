extends GutTest
## las-letras-en-su-sitio over ENet on localhost: the "+1" of a thing thrown is written on both screens when it lands,
## not when it leaves, and a guest's idle thoughts wait while something hunts them, from the state the host already
## sends; a guest's hold ends with its finish and its words go with the host's answer; and a guest reads what they can
## do aboard beside the host's stern line and off the host who swims there.

const SPAWNS: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(96.0, 48.0), Vector2(64.0, 48.0), Vector2(80.0, 48.0)]
const TIMEOUT_S: float = 6.0
const PLUS: String = "+1 Coco"
const THOUGHT: String = "Esa gaviota tiene más hambre que yo."
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")

var net: NetHarness
var huds: Array[RunHud] = []


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	# Before the sessions they read.
	for hud: RunHud in huds:
		hud.free()
	huds.clear()
	net.teardown()


func _pair() -> Array[CoopSession]:
	var flat := func(session: CoopSession) -> void: session.spawn_points = SPAWNS.duplicate()
	var host := net.add_host(flat)
	var client := await net.join(flat)
	assert_not_null(client)
	if client == null:
		return []
	assert_true(await net.settle())
	net.silence_input()
	return [host, client]


func _floats_on(session: CoopSession) -> ChangeFloats:
	var floats := ChangeFloats.new()
	add_child_autofree(floats)
	floats.bind(session)
	return floats


# What flies to `catcher` on the screen of `session`, or null.
func _in_the_air(session: CoopSession, catcher: PlayerBody) -> TakeFly:
	for node: Node in session.get_children():
		var fly := node as TakeFly
		if fly != null and fly.target == catcher and not fly.is_queued_for_deletion():
			return fly
	return null


# How much of its way `fly` has done, 0 to 1: 1 once it has landed and is gone.
func _done(fly: Variant) -> float:
	return (fly as TakeFly).progress() if is_instance_valid(fly) and not (fly as TakeFly).is_queued_for_deletion() else 1.0


func test_the_plus_of_a_throw_is_written_as_it_lands_on_both_screens() -> void:
	var pair := await _pair()
	if pair.is_empty():
		return
	var host := pair[0]
	var client := pair[1]
	var cid: int = net.peer_id(client)
	var screens: Array[ChangeFloats] = [_floats_on(host), _floats_on(client)]
	var catchers: Array[PlayerBody] = [host.body(CoopSession.HOST_ID), client.body(CoopSession.HOST_ID)]
	# On each screen: the picture of the throw, and how much of its way it had done when "+1" was seen.
	var flies: Array[TakeFly] = [null, null]
	var flew: Array[bool] = [false, false]
	var done: Array[float] = [-1.0, -1.0]
	for screen: int in 2:
		var on: CoopSession = pair[screen]
		on.item_tossed.connect(func(_from: int, _to: int, _item: StringName, _caught: bool) -> void:
			flies[screen] = _in_the_air(on, catchers[screen])
			flew[screen] = flies[screen] != null)
	host.body(cid).inventory.add(&"coco", 1)
	client.toss_item(0, CoopSession.HOST_ID)
	var watch := func() -> bool:
		for screen: int in 2:
			if done[screen] < 0.0 and screens[screen].texts_over(catchers[screen]).has(PLUS):
				done[screen] = _done(flies[screen])
		return done[0] >= 0.0 and done[1] >= 0.0
	assert_true(await wait_until(watch, TIMEOUT_S), "written on both: %s" % [done])
	for screen: int in 2:
		assert_true(flew[screen], "its picture flew")
		assert_gte(done[screen], 0.9, "not while it is still in the air")
	assert_eq(catchers[0].inventory.count_id(&"coco"), 1)


func test_a_guests_thought_waits_while_something_hunts_them() -> void:
	var pair := await _pair()
	if pair.is_empty():
		return
	var host := pair[0]
	var client := pair[1]
	var own: PlayerBody = net.own_body(client)
	var dog: Creature = host.spawn_creature(GameState.content.get_entry(&"creatures", &"perro_jibaro") as CreatureData, host.body(net.peer_id(client)).position + Vector2(48.0, 0.0))
	dog.set_physics_process(false)
	dog.state_id = PackHunt.State.STALK
	assert_true(await wait_until(func() -> bool: return Hunt.after(own), TIMEOUT_S), "the guest's screen knows from the synced state")
	client.say_in_turn(own, THOUGHT)
	assert_null(own.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)), "not a word")
	dog.state_id = PackHunt.State.DEN
	var said := func() -> bool:
		var bubble := own.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
		return bubble != null and bubble.text == THOUGHT
	assert_true(await wait_until(said, TIMEOUT_S), "said once it is over")
	assert_null(host.body(net.peer_id(client)).get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)), "a thought is this screen's own, as before")


func _hud(session: CoopSession) -> RunHud:
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	huds.append(hud)
	hud.bind(session, net.peer_id(session), false)
	return hud


func _finishes(prompt: InteractPrompt) -> int:
	return get_signal_emit_count(prompt, "hold_finished")


func test_two_traps_laid_at_once_end_with_a_finish_on_each_screen() -> void:
	var pair := await _pair()
	if pair.is_empty():
		return
	var host := pair[0]
	var client := pair[1]
	var cid: int = net.peer_id(client)
	var own: Array[PlayerBody] = [host.body(CoopSession.HOST_ID), client.body(cid)]
	var prompts: Array[InteractPrompt] = [_hud(host).prompt, _hud(client).prompt]
	host.body(cid).global_position += Vector2(0.0, 96.0)
	own[1].global_position = host.body(cid).global_position
	for session: CoopSession in pair:
		for peer: int in session.peer_ids():
			for slot: InventorySlot in session.body(peer).inventory.slots:
				slot.clear()
	for peer: int in host.peer_ids():
		host.body(peer).inventory.add(&"snare", 1)
	assert_true(await wait_until(func() -> bool: return own[1].inventory.slots[0].item_id == &"snare", TIMEOUT_S))
	for screen: int in 2:
		own[screen].held_slot = 0
		pair[screen].hold_slot(0)
		watch_signals(prompts[screen])
	var offered := func() -> bool:
		return prompts.all(func(prompt: InteractPrompt) -> bool: return prompt.target is HandWork) and host.body(cid).held_slot == 0
	assert_true(await wait_until(offered, TIMEOUT_S), "%s, %s" % [prompts[0].lines(), prompts[1].lines()])
	for body: PlayerBody in own:
		body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	var laid := func() -> bool: return own[0].inventory.count_id(&"snare") == 0 and own[1].inventory.count_id(&"snare") == 0
	assert_true(await wait_until(laid, TIMEOUT_S), "both are laid")
	await wait_physics_frames(3)
	for prompt: InteractPrompt in prompts:
		assert_eq(_finishes(prompt), 1, "seen through, once")
		assert_false(prompt.visible, "with the key still down there is nothing more to say: %s" % [prompt.lines()])


func test_a_guest_reads_beside_the_hosts_line_and_off_the_host_in_the_water() -> void:
	var pair := await _pair()
	if pair.is_empty():
		return
	var route := GameState.content.get_entry(&"routes", &"raft") as RouteData
	var peers: Array[int] = [CoopSession.HOST_ID, net.peer_id(pair[1])]
	var rng := RandomNumberGenerator.new()
	var theirs: Crossing = Crossing.launch(pair[1], route, peers, 100.0, DataEnums.DistanceBand.COAST, rng)
	var ours: Crossing = Crossing.launch(pair[0], route, peers, 100.0, DataEnums.DistanceBand.COAST, rng)
	ours.plan = CrossingPlan.create(600.0)
	assert_true(await wait_until(func() -> bool: return theirs.plan != null, TIMEOUT_S))
	var prompt: InteractPrompt = _hud(pair[1]).prompt
	var reads := func() -> bool: return prompt.visible and prompt._hull_rect().has_area()
	assert_true(await wait_until(reads, TIMEOUT_S), "something is offered them aboard")
	assert_almost_eq(prompt.prompt_rect().get_center().x, prompt._hull_rect().get_center().x, 1.0)
	ours.troll.state = CrossingTroll.State.OUT
	ours.touch()
	assert_true(await wait_until(func() -> bool: return theirs.troll.is_out(), TIMEOUT_S))
	await wait_physics_frames(2)
	assert_true(reads.call())
	var line_x: float = (prompt.to_hud.call(theirs.troll.point.get_global_transform_with_canvas().origin) as Vector2).x
	assert_lte(prompt.prompt_rect().end.x, line_x - 12.0, "beside the line the host pays out")
	var swimmer: PlayerBody = theirs.body_of(CoopSession.HOST_ID)
	var astern := Vector2(ours.deck_center().x - 24.0, ours.deck_rect().end.y + 16.0)
	ours.body_of(CoopSession.HOST_ID).global_position = astern
	var there := func() -> bool: return theirs.rider_state(CoopSession.HOST_ID) == Crossing.Rider.IN_WATER and swimmer.global_position.distance_to(astern) < 12.0
	assert_true(await wait_until(there, TIMEOUT_S), "over the side on the guest's screen too")
	var read: int = 0
	for _step: int in 20:
		await wait_physics_frames(1)
		# Where the figure is drawn may have changed since the HUD's own step.
		prompt.tick(0.0)
		if prompt.visible and prompt.over_player() == null:
			assert_false(prompt.prompt_rect().intersects(prompt._drawn_rect(swimmer)), "%s on the host at %s" % [prompt.prompt_rect(), prompt._drawn_rect(swimmer)])
			read += 1
	assert_gt(read, 10)
