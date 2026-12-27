extends GutTest
## primero-lo-que-pasa over ENet on localhost, a host and a guest: the press that gets the guest up reaches the host by
## one way and what their hands do by another, and it still does nothing else, also when it left before the guest knew
## that they lay down; no bubble is drawn over the guest's closed eyes, theirs or the host's; and the storm ends what the
## guest was saying on the guest's own screen, as that screen hears of it.

const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const BENCH_SCENE: PackedScene = preload("res://scenes/structures/workbench.tscn")
const FADE_SCENE: PackedScene = preload("res://scenes/shell/screen_fade.tscn")
const SPAWNS: Array[Vector2] = [Vector2(328.0, 184.0), Vector2(376.0, 184.0), Vector2(424.0, 184.0), Vector2(472.0, 184.0)]
const TIMEOUT_S: float = 6.0
const WOOD: StringName = &"driftwood"
const LINE: String = "Este sol raja las piedras."
const S := RestKeeper.State

var net: NetHarness
var host: CoopSession
var client: CoopSession
var mine: PlayerBody
var copy: PlayerBody
var hud: RunHud
var fade: ScreenFade


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	_key(KEY_E, false)
	for action: StringName in PlayerInput.WAKING_ACTIONS:
		PlayerInput.held(action)
	Engine.time_scale = 1.0
	# Before the session it reads.
	if is_instance_valid(hud):
		hud.free()
	hud = null
	net.teardown()
	WeatherManager.stop()


func _setup(session: CoopSession) -> void:
	var ground := GridTerrain.new()
	ground.set_shaded(Rect2i(18, 10, 14, 3))
	session.terrain = ground
	session.spawn_points = SPAWNS.duplicate()
	session.climate = ClimateState.new()
	session.climate.phase = DataEnums.DayPhase.DAY
	session.climate.time_of_day_s = 200.0
	session.climate.midday = true
	var keeper := RestKeeper.new()
	keeper.name = RestKeeper.NODE_NAME
	keeper.rate_sink = func(_rate: float) -> void: pass
	keeper.threat_source = func() -> bool: return false
	session.add_child(keeper)
	keeper.setup(session)


# A host and a guest in the shade at siesta time, the guest's HUD, and the fade that closes the guest's eyes.
func _pair() -> bool:
	host = net.add_host(_setup)
	client = await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return false
	assert_true(await net.settle())
	net.silence_input()
	mine = net.own_body(client)
	copy = host.body(net.peer_id(client))
	for session: CoopSession in [host, client] as Array[CoopSession]:
		for peer: int in session.peer_ids():
			session.body(peer).meters.energy = 40.0
	fade = FADE_SCENE.instantiate() as ScreenFade
	client.get_parent().add_child(fade)
	hud = HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	hud.bind(client, net.peer_id(client), false)
	return true


func _rest(session: CoopSession) -> RestKeeper:
	return session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper


func _key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _both(state: S) -> bool:
	return copy.rest_state == state and mine.rest_state == state


func _woods() -> int:
	return copy.inventory.count_id(WOOD)


func test_the_press_that_wakes_a_guest_does_nothing_else_on_the_host() -> void:
	if not await _pair():
		return
	mine.player_input.enabled = true
	host.spawn_pickup(WOOD, 1, copy.position + Vector2(0.0, 6.0))
	_rest(client).ask_rest()
	assert_true(await wait_until(func() -> bool: return _both(S.SIESTA), TIMEOUT_S), "the guest lies down")
	_key(KEY_E, true)
	assert_true(await wait_until(func() -> bool: return _both(S.AWAKE), TIMEOUT_S), "their key gets them up")
	await wait_physics_frames(20)
	assert_eq(_woods(), 0, "and takes nothing while it is held")
	_key(KEY_E, false)
	await wait_physics_frames(10)
	assert_eq(_woods(), 0)
	_key(KEY_E, true)
	assert_true(await wait_until(func() -> bool: return _woods() == 1, TIMEOUT_S), "the next one does")


## The press left the guest's hands before their screen knew that they lay down: it comes as any other press, in the
## stream of what they do, and the host spends it.
func test_a_press_already_on_its_way_is_spent_by_the_host() -> void:
	if not await _pair():
		return
	host.spawn_pickup(WOOD, 1, copy.position + Vector2(0.0, 6.0))
	assert_eq(_rest(host).rest_for(net.peer_id(client)), RestKeeper.Note.NONE)
	mine.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	client.request_attack.rpc_id(CoopSession.HOST_ID)
	await wait_until(func() -> bool: return copy.intent.interact_held, TIMEOUT_S)
	assert_true(await wait_until(func() -> bool: return _both(S.AWAKE), TIMEOUT_S), "it gets them up")
	await wait_physics_frames(20)
	assert_eq(_woods(), 0, "spent")
	mine.intent = MoveIntent.new()
	assert_true(await wait_until(func() -> bool: return not copy.intent.interact_held, TIMEOUT_S))
	mine.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	assert_true(await wait_until(func() -> bool: return _woods() == 1, TIMEOUT_S))


## The bench's list is the guest's own window and what it begins is the host's work: it closes as the host's word that they
## lie down comes, and the key that gets them up twists no rope.
func test_a_guest_who_lies_down_with_the_list_open_begins_nothing_with_the_press_that_wakes() -> void:
	if not await _pair():
		return
	mine.player_input.enabled = true
	var benches: Array[Workbench] = []
	for session: CoopSession in [host, client] as Array[CoopSession]:
		var bench := BENCH_SCENE.instantiate() as Workbench
		bench.name = "Mesa"
		session.add_child(bench)
		bench.position = copy.position
		benches.append(bench)
	var rope := GameState.content.get_entry(&"recipes", &"rope_twist") as RecipeData
	for id: StringName in rope.inputs:
		copy.inventory.add(id, rope.inputs[id])
	assert_true(await wait_until(func() -> bool: return mine.crafter.can_craft(rope), TIMEOUT_S))
	var list: CraftList = hud.craft_list
	list.open(benches[1])
	list.highlight(list._recipes.find(rope))
	await wait_process_frames(3)
	assert_true(list.is_open() and list._recipes[list.highlighted] == rope)
	_rest(client).ask_rest()
	assert_true(await wait_until(func() -> bool: return _both(S.SIESTA), TIMEOUT_S), "the guest lies down")
	await wait_process_frames(2)
	assert_false(list.is_open())
	_key(KEY_E, true)
	assert_true(await wait_until(func() -> bool: return _both(S.AWAKE), TIMEOUT_S), "their key gets them up")
	await wait_physics_frames(20)
	assert_false(copy.crafter.is_crafting(), "and the host twists nothing for them")


func _bubble(over: PlayerBody) -> SpeechBubble:
	return over.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble


func test_nothing_is_said_over_a_guests_closed_eyes() -> void:
	if not await _pair():
		return
	client.show_bubble(mine, LINE, null, 20.0)
	var friend: SpeechBubble = client.show_bubble(client.body(CoopSession.HOST_ID), "¡Vamo' arriba!", null, 20.0)
	var hosts: SpeechBubble = host.show_bubble(host.body(CoopSession.HOST_ID), "¡Vamo' arriba!", null, 20.0)
	await wait_process_frames(3)
	assert_true(friend.visible)
	_rest(client).ask_rest()
	assert_true(await wait_until(func() -> bool: return _both(S.SIESTA), TIMEOUT_S))
	await wait_process_frames(3)
	assert_true(_rest(client).waits_for_friends() and friend.visible and _bubble(mine) != null, "with one eye open they read and talk on")
	# The host's player lies down too: every eye on the island closes.
	var drawn_in_the_dark: Array[String] = []
	var look := func() -> void:
		if not is_instance_valid(fade) or fade.drawn_alpha() <= 0.0:
			return
		for over: PlayerBody in [mine, client.body(CoopSession.HOST_ID)] as Array[PlayerBody]:
			if _bubble(over) != null and _bubble(over).is_visible_in_tree():
				drawn_in_the_dark.append(_bubble(over).text)
	get_tree().process_frame.connect(look)
	_rest(host).ask_rest()
	assert_true(await wait_until(func() -> bool: return fade.is_opaque(), TIMEOUT_S), "the guest's eyes close")
	_rest(client).ask_wake()
	assert_true(await wait_until(func() -> bool: return mine.rest_state == S.AWAKE and not fade.is_busy(), TIMEOUT_S))
	await wait_process_frames(3)
	get_tree().process_frame.disconnect(look)
	assert_eq(drawn_in_the_dark, [] as Array[String])
	assert_true(friend.visible, "the friend's words, with the time they had left")
	assert_true(is_instance_valid(hosts) and hosts._age_s > 0.5, "and on the host's own screen too")


func test_the_storm_ends_a_guests_joke_on_the_guests_screen() -> void:
	if not await _pair():
		return
	hud.hurricane_watch.set_process(false)
	hud.hurricane_watch.session = null
	var watches: Array[HurricaneWatch] = []
	for session: CoopSession in [host, client] as Array[CoopSession]:
		var storm := HurricaneKeeper.new()
		storm.name = HurricaneKeeper.NAME
		session.add_child(storm)
		var watch := HurricaneWatch.new()
		add_child_autofree(watch)
		watch.set_process(false)
		watch.bind(session, net.peer_id(session), null)
		storm.setup(session, GameState.content.get_entry(&"weather", &"huracan") as WeatherData, WeatherManager.sky)
		watch.step()
		CoopSession.fall_silent(session.body(net.peer_id(session)))
		session.show_bubble(session.body(net.peer_id(session)), LINE, null, 8.0)
		watches.append(watch)
	# The guest's screen has the host's word that the storm is in.
	HurricaneKeeper.of(client).came = true
	for watch: HurricaneWatch in watches:
		watch.step()
	assert_eq(watches[1].told.back(), HurricaneWatch.STARTED)
	assert_eq(_bubble(mine).text, watches[1].last_line, "said at once, over the joke")
	assert_eq(_bubble(host.body(CoopSession.HOST_ID)).text, LINE, "a screen that has not heard of it goes on")
