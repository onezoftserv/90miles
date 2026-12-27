extends GutTest
## hasta-aqui (survival-meters "Nothing left to wait for"): with the whole party on the ground and nothing to
## drink, the wait for the timer was up to 90 s of an empty screen. A player holds interact and theirs is over.
## Nobody who could still be helped may, and one press from before the fall ends nothing. With exactly 1 player,
## offline, who gets a 12 s last stand and no such wait, and with two in one session.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const ME: int = CoopSession.HOST_ID
const PAPO: int = 7
const STEP_S: float = 0.1

var session: CoopSession


func before_each() -> void:
	NetManager.start_solo()


func after_each() -> void:
	NetManager.leave()


func _party(extra: Array[int]) -> void:
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	for peer: int in extra:
		session._add_player(peer)
	for peer: int in session.peer_ids():
		var body := session.body(peer)
		body.player_input.enabled = false
		body.meters.solo = session.peer_ids().size() == 1


func _fall(peer: int) -> void:
	var meters := session.body(peer).meters
	meters.add(DataEnums.Meter.HEALTH, -meters.health)


func _hold(peer: int, held: bool, seconds: float) -> void:
	var body := session.body(peer)
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, held)
	for step: int in roundi(seconds / STEP_S):
		body.player_input.count_let_go(body, STEP_S)


func _gone(peer: int) -> bool:
	return session.body(peer).meters.downed_time_left_s <= 0.0


func test_two_down_and_dry_each_ends_their_own_wait() -> void:
	_party([PAPO])
	_fall(ME)
	_fall(PAPO)
	_hold(ME, false, 0.1)
	_hold(ME, true, 1.0)
	assert_false(_gone(ME), "a short press ends nothing")
	_hold(ME, true, 0.7)
	assert_true(_gone(ME))
	assert_false(_gone(PAPO), "a friend's wait is their own")
	session.body(ME).meters.tick(STEP_S, MeterContext.new())
	assert_true(session.body(ME).meters.dead)
	assert_true(UsePlan.may_let_go(session.body(PAPO), session), "the last one too")


func test_the_press_from_before_the_fall_does_not_count() -> void:
	_party([PAPO])
	_fall(ME)
	_fall(PAPO)
	_hold(ME, true, 5.0)
	assert_false(_gone(ME))


func test_with_a_friend_standing_or_a_drink_there_is_something_to_wait_for() -> void:
	_party([PAPO])
	_fall(ME)
	_hold(ME, false, 0.1)
	_hold(ME, true, 3.0)
	assert_false(_gone(ME), "Papo may still come")
	assert_false(session.let_go_for(ME), "and the host says so too")
	_fall(PAPO)
	session.body(ME).inventory.add(&"rain_cup", 1)
	assert_false(UsePlan.may_let_go(session.body(ME), session), "their own cup stands them up")


func test_solo_the_last_stand_runs_its_twelve_seconds() -> void:
	_party([])
	_fall(ME)
	assert_true(session.body(ME).meters.last_stand)
	_hold(ME, false, 0.1)
	_hold(ME, true, 3.0)
	assert_almost_eq(session.body(ME).meters.downed_time_left_s, 12.0, 0.01)


func test_a_guest_asks_the_host() -> void:
	var net := NetHarness.new(self)
	var host := net.add_host()
	var client := await net.join()
	assert_not_null(client)
	if client == null:
		return
	net.silence_input()
	var peer: int = net.peer_id(client)
	for id: int in [ME, peer]:
		host.body(id).meters.add(DataEnums.Meter.HEALTH, -100.0)
	await wait_until(func() -> bool: return UsePlan.may_let_go(client.body(peer), client), 3.0)
	client.let_go()
	assert_true(await wait_until(func() -> bool: return host.body(peer).meters.dead, 3.0))
	assert_false(host.body(ME).meters.dead)
	net.teardown()


func test_on_a_crossing_nobody_calls_it_a_day() -> void:
	_party([PAPO])
	_fall(ME)
	_fall(PAPO)
	for peer: int in [ME, PAPO]:
		session.body(peer).left_island = true
		assert_false(UsePlan.may_let_go(session.body(peer), session), "the sea ends by itself")
		assert_false(session.let_go_for(peer))
	assert_eq(_keeper().hint_text(), "")


func test_a_promise_still_owed_is_what_letting_go_brings() -> void:
	_party([PAPO])
	_fall(ME)
	_fall(PAPO)
	var keeper := _keeper()
	assert_eq(keeper.hint_text(), "Mantén [E] y hasta aquí llegaste")
	var meters := session.body(ME).meters
	meters.promise = SurvivalMeters.Promise.OWED
	meters.promise_health = 15.0
	assert_eq(keeper.hint_text(), "Mantén [E] y la promesa te levanta")
	assert_true(session.let_go_for(ME))
	meters.tick(STEP_S, MeterContext.new())
	assert_false(meters.downed or meters.dead)
	assert_almost_eq(meters.health, 15.0, 0.5, "the promise stood them up")


func test_one_press_instead_of_a_hold_ends_nobody_s_wait() -> void:
	_party([PAPO])
	_fall(ME)
	_fall(PAPO)
	PlayerInput.one_press = true
	var body := session.body(ME)
	Input.action_press(&"interact")
	var held: bool = body.player_input._interact_wanted(body)
	Input.action_release(&"interact")
	var after: bool = body.player_input._interact_wanted(body)
	PlayerInput.one_press = false
	assert_true(held)
	assert_false(after, "the tap does not stay held on the ground")
	_hold(ME, false, 0.1)
	_hold(ME, true, 1.7)
	assert_true(_gone(ME), "a real hold does it")


func _keeper() -> RestKeeper:
	var keeper := RestKeeper.new()
	keeper.name = RestKeeper.NODE_NAME
	keeper.rate_sink = func(_rate: float) -> void: pass
	session.add_child(keeper)
	keeper.set_physics_process(false)
	keeper.setup(session, [])
	return keeper
